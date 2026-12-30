use super::types::{Mat4, Vec3, Vec4};
use super::{next_handle, Dora3DHandle};
use std::collections::{HashMap, HashSet};
use std::mem::{size_of, size_of_val};
use std::sync::{Arc, Mutex, OnceLock};

#[derive(Debug, Clone)]
pub struct SkeletonData {
	pub handle: Dora3DHandle,
	pub joints: Vec<Dora3DHandle>,
	/// Original skin slots, when a primitive uses a compact GPU palette.
	pub joint_palette: Option<Vec<usize>>,
	pub inverse_bind_matrices: Vec<Mat4>,
}

impl SkeletonData {
	pub(super) fn remap(&self, palette: &[usize]) -> Self {
		Self {
			handle: 0,
			joints: palette.iter().map(|&joint| self.joints[joint]).collect(),
			inverse_bind_matrices: palette
				.iter()
				.map(|&joint| self.inverse_bind_matrices[joint])
				.collect(),
			joint_palette: Some(palette.to_vec()),
		}
	}
}

#[derive(Debug, Clone)]
pub struct AnimationClipData {
	pub handle: Dora3DHandle,
	pub name: String,
	pub duration: f32,
	pub channels: Vec<AnimationChannel>,
}

#[derive(Debug, Clone)]
pub struct AnimationChannel {
	pub target_node: Dora3DHandle,
	pub target_node_name: String,
	pub property: ChannelProperty,
	pub interpolation: Interpolation,
	pub times: Arc<[f32]>,
	pub values: ChannelValues,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Interpolation {
	Step,
	Linear,
	CubicSpline,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChannelProperty {
	Translation,
	Rotation,
	Scale,
	MorphWeights,
}

/// One typed buffer per glTF output accessor. Linear and step samples occupy a
/// single element each. Only spline channels carry [in tangent, value, out tangent]
/// triples. A morph element is a contiguous group of `width` scalar weights.
#[derive(Debug, Clone)]
pub enum ChannelValues {
	Vectors(Arc<[Vec3]>),
	Rotations(Arc<[Vec4]>),
	Weights { width: usize, data: Arc<[f32]> },
}

impl ChannelValues {
	pub(super) fn matches_count(&self, samples: usize, interpolation: Interpolation) -> bool {
		let stride = if interpolation == Interpolation::CubicSpline {
			3
		} else {
			1
		};
		let Some(count) = samples.checked_mul(stride) else {
			return false;
		};
		match self {
			Self::Vectors(data) => count == data.len(),
			Self::Rotations(data) => count == data.len(),
			Self::Weights { width, data } => {
				*width != 0 && count.checked_mul(*width) == Some(data.len())
			}
		}
	}
}

#[derive(Debug, Clone)]
pub enum AnimationData {
	Skeleton(SkeletonData),
	Clip(AnimationClipData),
}

#[derive(Debug, Clone)]
enum StoredAnimationData {
	Skeleton(Arc<SkeletonData>),
	Clip(Arc<AnimationClipData>),
}

fn registry() -> &'static Mutex<HashMap<Dora3DHandle, StoredAnimationData>> {
	static REGISTRY: OnceLock<Mutex<HashMap<Dora3DHandle, StoredAnimationData>>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(HashMap::new()))
}

pub fn create(mut data: AnimationData) -> Dora3DHandle {
	let handle = next_handle();
	match &mut data {
		AnimationData::Skeleton(skeleton) => skeleton.handle = handle,
		AnimationData::Clip(clip) => clip.handle = handle,
	}
	let data = match data {
		AnimationData::Skeleton(skeleton) => StoredAnimationData::Skeleton(Arc::new(skeleton)),
		AnimationData::Clip(clip) => StoredAnimationData::Clip(Arc::new(clip)),
	};
	registry().lock().unwrap().insert(handle, data);
	handle
}

pub fn destroy(handle: Dora3DHandle) -> bool {
	registry().lock().unwrap().remove(&handle).is_some()
}

pub fn with_skeleton<R>(handle: Dora3DHandle, f: impl FnOnce(&SkeletonData) -> R) -> Option<R> {
	let animations = registry().lock().unwrap();
	match animations.get(&handle) {
		Some(StoredAnimationData::Skeleton(skeleton)) => Some(f(skeleton)),
		_ => None,
	}
}

pub fn skeletons(handles: &[Dora3DHandle]) -> HashMap<Dora3DHandle, Arc<SkeletonData>> {
	let mut result = HashMap::with_capacity(handles.len());
	skeletons_into(handles, &mut result);
	result
}

pub fn skeletons_into(
	handles: &[Dora3DHandle],
	result: &mut HashMap<Dora3DHandle, Arc<SkeletonData>>,
) {
	result.clear();
	let animations = registry().lock().unwrap();
	for handle in handles {
		if let Some(StoredAnimationData::Skeleton(skeleton)) = animations.get(handle) {
			result.insert(*handle, Arc::clone(skeleton));
		}
	}
}

pub fn clip(handle: Dora3DHandle) -> Option<Arc<AnimationClipData>> {
	let animations = registry().lock().unwrap();
	match animations.get(&handle) {
		Some(StoredAnimationData::Clip(clip)) => Some(Arc::clone(clip)),
		_ => None,
	}
}

pub fn with_clip<R>(handle: Dora3DHandle, f: impl FnOnce(&AnimationClipData) -> R) -> Option<R> {
	let animations = registry().lock().unwrap();
	match animations.get(&handle) {
		Some(StoredAnimationData::Clip(clip)) => Some(f(clip)),
		_ => None,
	}
}

/// Account immutable model data once when upload finishes. Instances share
/// clip handles and a model's channels can reference the same input or output
/// accessor, including across clips. Count the backing allocations only once.
pub(super) fn resident_bytes(skeletons: &[Dora3DHandle], clips: &[Dora3DHandle]) -> u64 {
	fn shared<T>(seen: &mut HashSet<*const ()>, values: &[T]) -> usize {
		if seen.insert(values.as_ptr().cast()) {
			size_of_val(values)
		} else {
			0
		}
	}
	let animations = registry().lock().unwrap();
	let mut handles = HashSet::new();
	let mut buffers = HashSet::new();
	let mut bytes = 0;
	for &handle in skeletons.iter().chain(clips) {
		if !handles.insert(handle) {
			continue;
		}
		match animations.get(&handle) {
			Some(StoredAnimationData::Skeleton(skeleton)) => {
				bytes += size_of::<SkeletonData>()
					+ skeleton.joints.capacity() * size_of::<Dora3DHandle>()
					+ skeleton.inverse_bind_matrices.capacity() * size_of::<Mat4>()
					+ skeleton.joint_palette.as_ref().map_or(0, Vec::capacity) * size_of::<usize>();
			}
			Some(StoredAnimationData::Clip(clip)) => {
				bytes += size_of::<AnimationClipData>()
					+ clip.name.capacity()
					+ clip.channels.capacity() * size_of::<AnimationChannel>();
				for c in &clip.channels {
					bytes += c.target_node_name.capacity() + shared(&mut buffers, &c.times);
					bytes += match &c.values {
						ChannelValues::Vectors(v) => shared(&mut buffers, v),
						ChannelValues::Rotations(v) => shared(&mut buffers, v),
						ChannelValues::Weights { data, .. } => shared(&mut buffers, data),
					};
				}
			}
			None => {}
		}
	}
	bytes as u64
}

pub fn clear_registry() {
	registry().lock().unwrap().clear();
}

pub fn count() -> usize {
	registry().lock().unwrap().len()
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn resident_size_counts_shared_accessors_and_handles_once() {
		let skeleton = create(AnimationData::Skeleton(SkeletonData {
			handle: 0,
			joints: vec![11, 12],
			joint_palette: Some(vec![7, 10]),
			inverse_bind_matrices: vec![Mat4::IDENTITY; 2],
		}));
		let channel = AnimationChannel {
			target_node: 11,
			target_node_name: String::new(),
			property: ChannelProperty::MorphWeights,
			interpolation: Interpolation::CubicSpline,
			times: [0.0, 1.0].into(),
			values: ChannelValues::Weights {
				width: 2,
				data: [0.0; 12].into(),
			},
		};
		let make_clip = || {
			create(AnimationData::Clip(AnimationClipData {
				handle: 0,
				name: String::new(),
				duration: 1.0,
				channels: vec![channel.clone()],
			}))
		};
		let a = make_clip();
		let b = make_clip();
		let skin_bytes = size_of::<SkeletonData>()
			+ 2 * (size_of::<Dora3DHandle>() + size_of::<Mat4>() + size_of::<usize>());
		let clip_bytes = size_of::<AnimationClipData>() + size_of::<AnimationChannel>();
		assert_eq!(
			resident_bytes(&[skeleton, skeleton], &[a, b, a]) as usize,
			skin_bytes + 2 * clip_bytes + (2 + 12) * size_of::<f32>()
		);
		for handle in [skeleton, a, b] {
			assert!(destroy(handle));
		}
	}

	#[test]
	fn skeleton_snapshots_share_immutable_storage() {
		let handle = create(AnimationData::Skeleton(SkeletonData {
			handle: 0,
			joints: vec![11, 12],
			joint_palette: None,
			inverse_bind_matrices: vec![Mat4::IDENTITY, Mat4::IDENTITY],
		}));
		let first = skeletons(&[handle]).remove(&handle).unwrap();
		let second = skeletons(&[handle]).remove(&handle).unwrap();

		assert!(Arc::ptr_eq(&first, &second));
		assert_eq!(first.joints, [11, 12]);
		assert!(destroy(handle));
	}
}
