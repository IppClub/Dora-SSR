use super::animation::{
	AnimationClipData, ChannelProperty, Interpolation, Keyframe, KeyframeValue, SkeletonData,
};
use super::types::{Mat4, Quaternion, Vec3, Vec4};
use super::{mesh::Vertex, node3d, shader::MAX_JOINTS, Dora3DHandle};
use std::collections::HashMap;

fn normalized_time(clip: &AnimationClipData, time: f32) -> f32 {
	if clip.duration > 0.0 {
		time.clamp(0.0, clip.duration)
	} else {
		time.max(0.0)
	}
}

pub(super) fn sample_segment(keyframes: &[Keyframe], time: f32) -> Option<(&Keyframe, &Keyframe, f32)> {
	let first = keyframes.first()?;
	let last = keyframes.last()?;
	if time <= first.time {
		return Some((first, first, 0.0));
	}
	if time >= last.time {
		return Some((last, last, 0.0));
	}
	let index = keyframes.partition_point(|keyframe| keyframe.time <= time);
	if index == 0 || index == keyframes.len() {
		return Some((last, last, 0.0));
	}
	let current = &keyframes[index - 1];
	let next = &keyframes[index];
	let span = (next.time - current.time).max(f32::EPSILON);
	Some((
		current,
		next,
		((time - current.time) / span).clamp(0.0, 1.0),
	))
}

#[derive(Debug, Clone, Copy, Default)]
pub(super) struct SkinInfluences {
	pub joints: [u16; 8],
	pub weights: [f32; 8],
}

impl SkinInfluences {
	pub fn normalize(&mut self, joint_count: usize) {
		let mut sum = 0.0f64;
		for (&joint, weight) in self.joints.iter().zip(&mut self.weights) {
			if joint as usize >= joint_count || !weight.is_finite() || *weight <= 0.0 {
				*weight = 0.0;
			}
			sum += *weight as f64;
		}
		if sum > 0.0 {
			for weight in &mut self.weights {
				*weight = (*weight as f64 / sum) as f32;
			}
		}
	}
}

pub(super) fn skin_vertices_into(
	vertices: &[Vertex],
	influences: &[SkinInfluences],
	joint_matrices: &[Mat4],
	output: &mut Vec<Vertex>,
) {
	debug_assert_eq!(vertices.len(), influences.len());
	output.clear();
	output.extend(vertices.iter().zip(influences).map(|(&vertex, influence)| {
		let mut output = vertex;
		output.joint_indices = [0.0; 4];
		output.joint_weights = [0.0; 4];
		let position = Vec3::from_array(vertex.position);
		let normal = Vec3::from_array(vertex.normal);
		let tangent = Vec4::from_array(vertex.tangent).truncate();
		let mut position_sum = Vec3::ZERO;
		let mut normal_sum = Vec3::ZERO;
		let mut tangent_sum = Vec3::ZERO;
		let mut weighted = false;
		for (&joint, &weight) in influence.joints.iter().zip(&influence.weights) {
			if weight > 0.0 {
				weighted = true;
				let matrix = joint_matrices
					.get(joint as usize)
					.copied()
					.unwrap_or(Mat4::IDENTITY);
				position_sum += matrix.transform_point3(position) * weight;
				normal_sum += matrix.transform_vector3(normal) * weight;
				tangent_sum += matrix.transform_vector3(tangent) * weight;
			}
		}
		if weighted {
			output.position = position_sum.to_array();
			output.normal = normal_sum.normalize_or_zero().to_array();
			output.tangent = tangent_sum
				.normalize_or_zero()
				.extend(vertex.tangent[3])
				.to_array();
		}
		output
	}));
}

pub fn compute_gpu_joint_matrices(skeleton: &SkeletonData, mesh_world_inverse: Mat4) -> Vec<Mat4> {
	skeleton
		.joints
		.iter()
		.take(MAX_JOINTS)
		.enumerate()
		.map(|(index, &joint)| {
			joint_matrix(
				skeleton,
				index,
				mesh_world_inverse,
				node3d::world_matrix(joint),
			)
		})
		.collect()
}

fn joint_matrix(
	skeleton: &SkeletonData,
	index: usize,
	mesh_world_inverse: Mat4,
	world: Option<Mat4>,
) -> Mat4 {
	world.map_or(Mat4::IDENTITY, |world| {
		mesh_world_inverse
			* world * skeleton
			.inverse_bind_matrices
			.get(index)
			.copied()
			.unwrap_or(Mat4::IDENTITY)
	})
}

pub fn compute_joint_matrices_from_world(
	skeleton: &SkeletonData,
	mesh_world_inverse: Mat4,
	world_matrices: &HashMap<Dora3DHandle, Mat4>,
	max_joints: usize,
) -> Vec<Mat4> {
	let mut result = Vec::new();
	compute_joint_matrices_from_world_into(
		skeleton,
		mesh_world_inverse,
		world_matrices,
		max_joints,
		&mut result,
	);
	result
}

pub fn compute_joint_matrices_from_world_into(
	skeleton: &SkeletonData,
	mesh_world_inverse: Mat4,
	world_matrices: &HashMap<Dora3DHandle, Mat4>,
	max_joints: usize,
	result: &mut Vec<Mat4>,
) {
	result.clear();
	result.extend(
		skeleton
			.joints
			.iter()
			.take(max_joints)
			.enumerate()
			.map(|(index, joint)| {
				joint_matrix(
					skeleton,
					index,
					mesh_world_inverse,
					world_matrices.get(joint).copied(),
				)
			}),
	);
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct NodePose {
	pub position: Vec3,
	pub rotation: Quaternion,
	pub scale: Vec3,
}

impl NodePose {
	pub fn lerp(self, target: Self, alpha: f32) -> Self {
		Self {
			position: self.position.lerp(target.position, alpha),
			rotation: shortest_slerp(self.rotation, target.rotation, alpha),
			scale: self.scale.lerp(target.scale, alpha),
		}
	}

	/// Additive pose relative to a reference, with scale expressed as an offset.
	pub fn additive_delta(self, reference: Self) -> Self {
		Self {
			position: self.position - reference.position,
			rotation: normalize_rotation(reference.rotation).conjugate()
				* normalize_rotation(self.rotation),
			scale: self.scale - reference.scale,
		}
	}

	pub fn apply_additive(self, delta: Self, weight: f32) -> Self {
		Self {
			position: self.position + delta.position * weight,
			rotation: (normalize_rotation(self.rotation)
				* shortest_slerp(Quaternion::IDENTITY, delta.rotation, weight))
			.normalize(),
			scale: self.scale + delta.scale * weight,
		}
	}
}

pub fn shortest_slerp(from: Quaternion, to: Quaternion, alpha: f32) -> Quaternion {
	let from = normalize_rotation(from);
	let to = normalize_rotation(to);
	from.slerp(if from.dot(to) < 0.0 { -to } else { to }, alpha)
		.normalize()
}

pub(super) fn normalize_rotation(rotation: Quaternion) -> Quaternion {
	let length_squared = rotation.length_squared();
	if length_squared.is_finite() && length_squared > f32::EPSILON {
		rotation.normalize()
	} else {
		Quaternion::IDENTITY
	}
}

pub type TransformUpdate = (Dora3DHandle, Option<Vec3>, Option<Quaternion>, Option<Vec3>);

pub fn evaluate_animation_into(
	clip: &AnimationClipData,
	time: f32,
	node_slots: &HashMap<Dora3DHandle, usize>,
	result: &mut [TransformUpdate],
) {
	let sample_time = normalized_time(clip, time);
	for channel in &clip.channels {
		if channel.property == ChannelProperty::MorphWeights {
			continue;
		}
		let Some(entry) = node_slots
			.get(&channel.target_node)
			.and_then(|slot| result.get_mut(*slot))
		else {
			continue;
		};
		let Some((current, next, factor)) = sample_segment(&channel.keyframes, sample_time) else {
			continue;
		};
		match channel.property {
			ChannelProperty::Translation => {
				entry.1 = sample_vec3(current, next, factor, channel.interpolation, true);
			}
			ChannelProperty::Rotation => {
				entry.2 = sample_rotation(current, next, factor, channel.interpolation);
			}
			ChannelProperty::Scale => {
				entry.3 = sample_vec3(current, next, factor, channel.interpolation, false);
			}
			ChannelProperty::MorphWeights => {}
		}
	}
}

pub fn evaluate_morph_weights_into(
	clip: &AnimationClipData,
	time: f32,
	node_map: &HashMap<Dora3DHandle, Dora3DHandle>,
	result: &mut Vec<(Dora3DHandle, Vec<f32>)>,
) {
	let sample_time = normalized_time(clip, time);
	let mut output_index = 0;
	for channel in &clip.channels {
		if channel.property != ChannelProperty::MorphWeights {
			continue;
		}
		let Some(node_handle) = node_map.get(&channel.target_node).copied() else {
			continue;
		};
		let Some((current, next, factor)) = sample_segment(&channel.keyframes, sample_time) else {
			continue;
		};
		if output_index == result.len() {
			result.push((node_handle, Vec::new()));
		} else {
			result[output_index].0 = node_handle;
		}
		if sample_weights_into(
			current,
			next,
			factor,
			channel.interpolation,
			&mut result[output_index].1,
		) {
			output_index += 1;
		}
	}
	result.truncate(output_index);
}

fn hermite(current: Vec4, current_tangent: Vec4, next: Vec4, next_tangent: Vec4, t: f32) -> Vec4 {
	let t2 = t * t;
	let t3 = t2 * t;
	current * (2.0 * t3 - 3.0 * t2 + 1.0)
		+ current_tangent * (t3 - 2.0 * t2 + t)
		+ next * (-2.0 * t3 + 3.0 * t2)
		+ next_tangent * (t3 - t2)
}

pub(super) fn sample_vec3(
	current: &Keyframe,
	next: &Keyframe,
	factor: f32,
	interpolation: Interpolation,
	translation: bool,
) -> Option<Vec3> {
	let value = |keyframe: &Keyframe| match (&keyframe.value, translation) {
		(KeyframeValue::Translation(value), true) | (KeyframeValue::Scale(value), false) => {
			Some(*value)
		}
		_ => None,
	};
	let current_value = value(current)?;
	let next_value = value(next)?;
	match interpolation {
		Interpolation::Step => Some(current_value),
		Interpolation::Linear => Some(current_value.lerp(next_value, factor)),
		Interpolation::CubicSpline => {
			let span = (next.time - current.time).max(0.0);
			let current_tangent = current.out_tangent.unwrap_or(Vec4::ZERO) * span;
			let next_tangent = next.in_tangent.unwrap_or(Vec4::ZERO) * span;
			Some(
				hermite(
					current_value.extend(0.0),
					current_tangent,
					next_value.extend(0.0),
					next_tangent,
					factor,
				)
				.truncate(),
			)
		}
	}
}

pub(super) fn sample_rotation(
	current: &Keyframe,
	next: &Keyframe,
	factor: f32,
	interpolation: Interpolation,
) -> Option<Quaternion> {
	let KeyframeValue::Rotation(current_value) = current.value else {
		return None;
	};
	let KeyframeValue::Rotation(next_value) = next.value else {
		return None;
	};
	match interpolation {
		Interpolation::Step => Some(current_value),
		Interpolation::Linear => Some(shortest_slerp(current_value, next_value, factor)),
		Interpolation::CubicSpline => {
			let span = (next.time - current.time).max(0.0);
			let current_tangent = current.out_tangent.unwrap_or(Vec4::ZERO) * span;
			let next_tangent = next.in_tangent.unwrap_or(Vec4::ZERO) * span;
			let value = hermite(
				Vec4::from_array(current_value.to_array()),
				current_tangent,
				Vec4::from_array(next_value.to_array()),
				next_tangent,
				factor,
			);
			Some(normalize_rotation(Quaternion::from_array(value.to_array())))
		}
	}
}

pub(super) fn sample_weights_into(
	current: &Keyframe,
	next: &Keyframe,
	factor: f32,
	interpolation: Interpolation,
	output: &mut Vec<f32>,
) -> bool {
	let KeyframeValue::Weights(current_values) = &current.value else {
		return false;
	};
	let KeyframeValue::Weights(next_values) = &next.value else {
		return false;
	};
	if current_values.len() != next_values.len() {
		return false;
	}
	output.clear();
	output.reserve(current_values.len());
	match interpolation {
		Interpolation::Step => output.extend_from_slice(current_values),
		Interpolation::Linear => output.extend(
			current_values
				.iter()
				.zip(next_values)
				.map(|(current, next)| current + (next - current) * factor),
		),
		Interpolation::CubicSpline => {
			let span = (next.time - current.time).max(0.0);
			let Some(current_tangents) = current.out_weights_tangent.as_deref() else {
				return false;
			};
			let Some(next_tangents) = next.in_weights_tangent.as_deref() else {
				return false;
			};
			if current_tangents.len() != current_values.len()
				|| next_tangents.len() != current_values.len()
			{
				return false;
			}
			let t = factor;
			let t2 = t * t;
			let t3 = t2 * t;
			output.extend(
				current_values
					.iter()
					.zip(current_tangents)
					.zip(next_values.iter().zip(next_tangents))
					.map(|((current, current_tangent), (next, next_tangent))| {
						current * (2.0 * t3 - 3.0 * t2 + 1.0)
							+ current_tangent * span * (t3 - 2.0 * t2 + t)
							+ next * (-2.0 * t3 + 3.0 * t2)
							+ next_tangent * span * (t3 - t2)
					}),
			)
		}
	}
	true
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::dora_3d::animation::{AnimationChannel, AnimationClipData};

	fn translation_keyframe(
		time: f32,
		value: f32,
		in_tangent: Option<f32>,
		out_tangent: Option<f32>,
	) -> Keyframe {
		Keyframe {
			time,
			value: KeyframeValue::Translation(Vec3::new(value, 0.0, 0.0)),
			in_tangent: in_tangent.map(|value| Vec4::new(value, 0.0, 0.0, 0.0)),
			out_tangent: out_tangent.map(|value| Vec4::new(value, 0.0, 0.0, 0.0)),
			in_weights_tangent: None,
			out_weights_tangent: None,
		}
	}

	fn translation_clip(
		interpolation: Interpolation,
		keyframes: Vec<Keyframe>,
	) -> AnimationClipData {
		AnimationClipData {
			handle: 0,
			name: "test".to_owned(),
			duration: 1.0,
			channels: vec![AnimationChannel {
				target_node: 10,
				target_node_name: "test-node".to_owned(),
				property: ChannelProperty::Translation,
				interpolation,
				keyframes,
			}],
		}
	}

	fn sampled_x(clip: &AnimationClipData, time: f32) -> f32 {
		let node_slots = HashMap::from([(10, 0)]);
		let mut result = [(20, None, None, None)];
		evaluate_animation_into(clip, time, &node_slots, &mut result);
		assert_eq!(result[0].0, 20);
		result[0].1.unwrap().x
	}

	#[test]
	fn binary_segments_preserve_boundaries_and_duplicate_timestamps() {
		let frames: Vec<_> = [0.0, 0.0, 0.5, 0.5, 1.0, 1.0]
			.into_iter()
			.enumerate()
			.map(|(index, time)| translation_keyframe(time, index as f32, None, None))
			.collect();
		let segment = |time| {
			let (from, to, alpha) = sample_segment(&frames, time).unwrap();
			let index = |frame| {
				frames
					.iter()
					.position(|item| std::ptr::eq(item, frame))
					.unwrap()
			};
			(index(from), index(to), alpha)
		};
		assert!(sample_segment(&[], 0.0).is_none());
		assert!(std::ptr::eq(
			sample_segment(&frames[..1], 0.5).unwrap().0,
			&frames[0]
		));
		assert_eq!(segment(-1.0), (0, 0, 0.0));
		assert_eq!(segment(0.0), (0, 0, 0.0));
		assert_eq!(segment(0.25), (1, 2, 0.5));
		assert_eq!(segment(0.5), (3, 4, 0.0));
		assert_eq!(segment(0.75), (3, 4, 0.5));
		assert_eq!(segment(1.0), (5, 5, 0.0));
		assert_eq!(segment(2.0), (5, 5, 0.0));
	}

	#[test]
	fn pose_lerp_uses_shortest_rotation_and_additive_delta_round_trips() {
		let reference = NodePose {
			position: Vec3::X,
			rotation: Quaternion::from_rotation_y(0.4),
			scale: Vec3::ONE,
		};
		let target = NodePose {
			position: Vec3::new(3.0, 2.0, 1.0),
			rotation: -reference.rotation * Quaternion::from_rotation_x(1.0),
			scale: Vec3::splat(3.0),
		};
		let midpoint = reference.lerp(target, 0.5);
		assert_eq!(midpoint.position, Vec3::new(2.0, 1.0, 0.5));
		assert_eq!(midpoint.scale, Vec3::splat(2.0));
		assert!(
			midpoint
				.rotation
				.dot(reference.rotation * Quaternion::from_rotation_x(0.5))
				> 0.99999
		);
		let added = reference.apply_additive(target.additive_delta(reference), 1.0);
		assert_eq!(added.position, target.position);
		assert_eq!(added.scale, target.scale);
		assert!(added.rotation.dot(target.rotation).abs() > 0.99999);
	}

	#[test]
	fn step_switches_at_exact_keyframe() {
		let clip = translation_clip(
			Interpolation::Step,
			vec![
				translation_keyframe(0.0, 1.0, None, None),
				translation_keyframe(0.5, 2.0, None, None),
				translation_keyframe(1.0, 3.0, None, None),
			],
		);
		assert_eq!(sampled_x(&clip, 0.49), 1.0);
		assert_eq!(sampled_x(&clip, 0.5), 2.0);
		assert_eq!(sampled_x(&clip, 1.0), 3.0);
	}

	#[test]
	fn linear_samples_midpoint_and_preserves_last_frame() {
		let clip = translation_clip(
			Interpolation::Linear,
			vec![
				translation_keyframe(0.0, 0.0, None, None),
				translation_keyframe(1.0, 10.0, None, None),
			],
		);
		assert_eq!(sampled_x(&clip, 0.5), 5.0);
		assert_eq!(sampled_x(&clip, 1.0), 10.0);
	}

	#[test]
	fn cubic_spline_uses_scaled_tangents() {
		let clip = translation_clip(
			Interpolation::CubicSpline,
			vec![
				translation_keyframe(0.0, 0.0, None, Some(4.0)),
				translation_keyframe(1.0, 1.0, Some(0.0), None),
			],
		);
		assert!((sampled_x(&clip, 0.5) - 1.0).abs() < 0.0001);
	}

	#[test]
	fn repeated_sampling_reuses_output_storage() {
		let clip = translation_clip(
			Interpolation::Linear,
			vec![
				translation_keyframe(0.0, 0.0, None, None),
				translation_keyframe(1.0, 1.0, None, None),
			],
		);
		let node_map = HashMap::from([(10, 0)]);
		let mut result = vec![(20, None, None, None)];

		evaluate_animation_into(&clip, 0.25, &node_map, &mut result);
		let pointer = result.as_ptr();
		let capacity = result.capacity();
		evaluate_animation_into(&clip, 0.75, &node_map, &mut result);

		assert_eq!(result.as_ptr(), pointer);
		assert_eq!(result.capacity(), capacity);
		assert_eq!(result[0].1, Some(Vec3::new(0.75, 0.0, 0.0)));
	}

	#[test]
	fn morph_weights_sample_linear_and_cubic_spline() {
		let node_map = HashMap::from([(10, 20)]);
		let linear = AnimationClipData {
			handle: 0,
			name: "morph-linear".to_owned(),
			duration: 1.0,
			channels: vec![AnimationChannel {
				target_node: 10,
				target_node_name: "test-node".to_owned(),
				property: ChannelProperty::MorphWeights,
				interpolation: Interpolation::Linear,
				keyframes: vec![
					Keyframe {
						time: 0.0,
						value: KeyframeValue::Weights(vec![0.0, 1.0]),
						in_tangent: None,
						out_tangent: None,
						in_weights_tangent: None,
						out_weights_tangent: None,
					},
					Keyframe {
						time: 1.0,
						value: KeyframeValue::Weights(vec![1.0, 0.0]),
						in_tangent: None,
						out_tangent: None,
						in_weights_tangent: None,
						out_weights_tangent: None,
					},
				],
			}],
		};
		let mut result = Vec::new();
		evaluate_morph_weights_into(&linear, 0.25, &node_map, &mut result);
		assert_eq!(result, [(20, vec![0.25, 0.75])]);

		let mut cubic = linear.clone();
		cubic.channels[0].interpolation = Interpolation::CubicSpline;
		cubic.channels[0].keyframes[0].out_weights_tangent = Some(vec![2.0, -2.0]);
		cubic.channels[0].keyframes[1].in_weights_tangent = Some(vec![0.0, 0.0]);
		evaluate_morph_weights_into(&cubic, 0.5, &node_map, &mut result);
		assert_eq!(result[0].0, 20);
		assert!((result[0].1[0] - 0.75).abs() < 0.0001);
		assert!((result[0].1[1] - 0.25).abs() < 0.0001);
	}
}
