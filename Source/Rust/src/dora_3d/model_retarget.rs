use super::{
	animation, node3d, Dora3DHandle, HashMap, HashSet, LoadedModel, Mat4, NodePose, Quaternion,
	Vec3,
};

const MIN_SCALE: f32 = 1e-6;

#[derive(Clone, Copy, Debug)]
struct RestNode {
	local: NodePose,
	global_rotation: Quaternion,
	parent_rotation: Quaternion,
	global_position: Vec3,
	parent_scale: f32,
}

#[derive(Default)]
pub(super) struct RestRig {
	nodes: HashMap<Dora3DHandle, RestNode>,
	names: HashMap<String, Dora3DHandle>,
	// Breadth-first, so a shared ancestor wins over joints deeper in the rig.
	joints: Vec<(String, Dora3DHandle)>,
}

impl RestRig {
	pub(super) fn from_model(model: &LoadedModel) -> Self {
		let mut joint_handles = HashSet::new();
		for &skeleton in &model.skeletons {
			animation::with_skeleton(skeleton, |data| {
				joint_handles.extend(data.joints.iter().copied());
			});
		}
		let mut rig = Self::default();
		let mut queue = super::VecDeque::from([(model.root, Mat4::IDENTITY, Quaternion::IDENTITY)]);
		// The definition tree is never animated or parented to scene nodes.
		while let Some((handle, parent_world, parent_rotation)) = queue.pop_front() {
			let Some(local) = node3d::local_poses([handle])[0] else {
				continue;
			};
			let global_rotation = (parent_rotation * local.rotation).normalize();
			let world = parent_world
				* Mat4::from_scale_rotation_translation(
					local.scale,
					local.rotation,
					local.position,
				);
			let parent_scale = (parent_world.x_axis.truncate().length()
				+ parent_world.y_axis.truncate().length()
				+ parent_world.z_axis.truncate().length())
				/ 3.0;
			rig.nodes.insert(
				handle,
				RestNode {
					local,
					global_rotation,
					parent_rotation,
					global_position: world.w_axis.truncate(),
					parent_scale,
				},
			);
			if let Some(name) = node3d::get_tag(handle).filter(|name| !name.is_empty()) {
				rig.names.entry(name.clone()).or_insert(handle);
				if joint_handles.contains(&handle) {
					rig.joints.push((name, handle));
				}
			}
			queue.extend(
				node3d::children(handle)
					.into_iter()
					.map(|child| (child, world, global_rotation)),
			);
		}
		rig
	}

	pub(super) fn align_to<'a>(&'a self, target: &'a Self) -> Option<RigAlignment<'a>> {
		let target_joints: HashMap<_, _> = target
			.joints
			.iter()
			.rev()
			.map(|(name, handle)| (name, *handle))
			.collect();
		let mut shared = self.joints.iter().filter_map(|(name, handle)| {
			Some((&self.nodes[handle], &target.nodes[target_joints.get(name)?]))
		});
		let (src, dst) = shared.next()?;
		let height_ratio = positive_ratio(dst.global_position.y.abs(), src.global_position.y.abs())
			.or_else(|| {
				let (mut dst_span, mut src_span) = (0.0, 0.0);
				for (a, b) in shared {
					let a = a.global_position.distance(src.global_position);
					let b = b.global_position.distance(dst.global_position);
					if positive_ratio(b, a).is_some() {
						src_span += a;
						dst_span += b;
					}
				}
				positive_ratio(dst_span, src_span)
			})
			.unwrap_or(1.0)
			.clamp(0.05, 20.0);
		Some(RigAlignment {
			source: self,
			target,
			facing: relative_rotation(dst.global_rotation, src.global_rotation),
			height_ratio,
		})
	}
}

fn positive_ratio(a: f32, b: f32) -> Option<f32> {
	if a > MIN_SCALE && b > MIN_SCALE {
		let ratio = a / b;
		ratio.is_finite().then_some(ratio)
	} else {
		None
	}
}

// Preserve an exact identity for separately imported but identical rigs.
fn relative_rotation(a: Quaternion, b: Quaternion) -> Quaternion {
	if a == b || a == -b {
		Quaternion::IDENTITY
	} else {
		(a * b.inverse()).normalize()
	}
}

pub(super) struct RigAlignment<'a> {
	source: &'a RestRig,
	target: &'a RestRig,
	facing: Quaternion,
	height_ratio: f32,
}

impl RigAlignment<'_> {
	pub(super) fn channel(
		&self,
		source_node: Dora3DHandle,
		target_node: Dora3DHandle,
		name: &str,
	) -> Option<Retarget> {
		let src = self.source.nodes.get(&source_node).or_else(|| {
			self.source
				.names
				.get(name)
				.and_then(|handle| self.source.nodes.get(handle))
		})?;
		let dst = self.target.nodes.get(&target_node)?;
		Retarget::new(src, dst, self.facing, self.height_ratio)
	}
}

#[derive(Clone, Copy, Debug)]
pub(super) struct Retarget {
	src: NodePose,
	dst: NodePose,
	src_local_rot_inv: Quaternion,
	axis_convert: Quaternion,
	axis_convert_inv: Quaternion,
	parent_convert: Quaternion,
	translation_scale: f32,
}

impl Retarget {
	fn new(src: &RestNode, dst: &RestNode, facing: Quaternion, height_ratio: f32) -> Option<Self> {
		let local_basis = |dst: Quaternion, aligned_src: Quaternion| {
			if dst == aligned_src || dst == -aligned_src {
				Quaternion::IDENTITY
			} else {
				(dst.inverse() * aligned_src).normalize()
			}
		};
		let axis_convert = local_basis(dst.global_rotation, facing * src.global_rotation);
		let parent_convert = local_basis(dst.parent_rotation, facing * src.parent_rotation);
		let translation_scale = (positive_ratio(src.parent_scale, dst.parent_scale).unwrap_or(1.0)
			* height_ratio)
			.clamp(MIN_SCALE, 1.0 / MIN_SCALE);
		if src.local.position == dst.local.position
			&& (src.local.rotation == dst.local.rotation
				|| src.local.rotation == -dst.local.rotation)
			&& src.local.scale == dst.local.scale
			&& axis_convert == Quaternion::IDENTITY
			&& parent_convert == Quaternion::IDENTITY
			&& translation_scale == 1.0
		{
			return None;
		}
		Some(Self {
			src: src.local,
			dst: dst.local,
			src_local_rot_inv: src.local.rotation.inverse(),
			axis_convert,
			axis_convert_inv: axis_convert.inverse(),
			parent_convert,
			translation_scale,
		})
	}

	pub(super) fn rotation(&self, sample: Quaternion) -> Quaternion {
		let delta = self.src_local_rot_inv * sample;
		(self.dst.rotation * (self.axis_convert * delta * self.axis_convert_inv)).normalize()
	}

	pub(super) fn translation(&self, sample: Vec3) -> Vec3 {
		self.dst.position
			+ self.parent_convert * (sample - self.src.position) * self.translation_scale
	}

	pub(super) fn scale(&self, sample: Vec3) -> Vec3 {
		let axis = |s: f32, d, v| if s.abs() > MIN_SCALE { d * (v / s) } else { d };
		Vec3::new(
			axis(self.src.scale.x, self.dst.scale.x, sample.x),
			axis(self.src.scale.y, self.dst.scale.y, sample.y),
			axis(self.src.scale.z, self.dst.scale.z, sample.z),
		)
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use std::f32::consts::FRAC_PI_2;

	fn rest(position: Vec3, rotation: Quaternion, parent: Quaternion, units: f32) -> RestNode {
		RestNode {
			local: NodePose {
				position,
				rotation,
				scale: Vec3::ONE,
			},
			global_rotation: (parent * rotation).normalize(),
			parent_rotation: parent,
			global_position: parent * position * units,
			parent_scale: units,
		}
	}

	fn near(a: Vec3, b: Vec3) {
		assert!(a.distance(b) < 1e-5, "{a:?} != {b:?}");
	}

	#[test]
	fn identical_rest_poses_bypass_arithmetic_exactly() {
		let q = Quaternion::from_euler(glam::EulerRot::XYZ, 0.3, 0.6, -0.2);
		let src = rest(Vec3::new(0.1, 90.0, 0.2), q, q, 0.01);
		let mut dst = src;
		dst.local.rotation = -dst.local.rotation;
		dst.global_rotation = -dst.global_rotation;
		let facing = relative_rotation(dst.global_rotation, src.global_rotation);
		assert!(Retarget::new(&src, &dst, facing, 1.0).is_none());
	}

	#[test]
	fn z_up_root_preserves_target_rest_and_maps_vertical_motion() {
		let identity = Quaternion::IDENTITY;
		let parent = Quaternion::from_rotation_x(-FRAC_PI_2);
		let src = rest(Vec3::Y * 100.0, identity, identity, 0.01);
		let dst = rest(Vec3::Z * 110.0, parent.inverse(), parent, 0.01);
		let facing = relative_rotation(dst.global_rotation, src.global_rotation);
		let retarget = Retarget::new(&src, &dst, facing, 1.1).unwrap();
		near(retarget.translation(src.local.position), dst.local.position);
		near(
			retarget.rotation(identity) * Vec3::Y,
			dst.local.rotation * Vec3::Y,
		);
		let moved = retarget.translation(src.local.position + Vec3::Y * 10.0);
		near(parent * (moved - dst.local.position) * 0.01, Vec3::Y * 0.11);
		let sample = Quaternion::from_rotation_x(0.35);
		near(
			parent * retarget.rotation(sample) * Vec3::Y,
			sample * Vec3::Y,
		);
	}

	#[test]
	fn bone_roll_maps_delta_in_the_aligned_facing_frame() {
		let facing = Quaternion::from_rotation_y(0.81);
		let src = rest(Vec3::Y, Quaternion::IDENTITY, Quaternion::IDENTITY, 1.0);
		let dst = rest(Vec3::Y, Quaternion::from_rotation_z(FRAC_PI_2), facing, 1.0);
		let retarget = Retarget::new(&src, &dst, facing, 1.0).unwrap();
		let sample = Quaternion::from_rotation_x(0.35);
		for axis in [Vec3::X, Vec3::Y, Vec3::Z] {
			near(
				dst.parent_rotation * retarget.rotation(sample) * axis,
				facing * sample * dst.local.rotation * axis,
			);
		}
	}

	#[test]
	fn translation_uses_parent_units_and_scale_preserves_target_proportions() {
		let q = Quaternion::IDENTITY;
		let mut src = rest(Vec3::Y * 100.0, q, q, 0.01);
		let mut dst = rest(Vec3::Y * 2.0, q, q, 1.0);
		src.local.scale = Vec3::new(0.0, 2.0, 4.0);
		dst.local.scale = Vec3::new(3.0, 4.0, 2.0);
		let retarget = Retarget::new(&src, &dst, q, 2.0).unwrap();
		near(
			retarget.translation(Vec3::new(10.0, 110.0, 0.0)),
			Vec3::new(0.2, 2.2, 0.0),
		);
		near(
			retarget.scale(Vec3::new(0.5, 4.0, 2.0)),
			Vec3::new(3.0, 8.0, 1.0),
		);

		dst.parent_scale = 0.0;
		let degenerate = Retarget::new(&src, &dst, q, 2.0).unwrap();
		assert!(degenerate.translation(Vec3::ONE).is_finite());
	}

	#[test]
	fn root_at_ground_uses_shared_bone_spans_and_bounds_the_ratio() {
		let rig = |id, span| {
			let q = Quaternion::IDENTITY;
			RestRig {
				nodes: HashMap::from([
					(id, rest(Vec3::ZERO, q, q, 1.0)),
					(id + 1, rest(Vec3::Y * span, q, q, 1.0)),
				]),
				joints: vec![("Hips".into(), id), ("Head".into(), id + 1)],
				..Default::default()
			}
		};
		let src = rig(1, 2.0);
		let dst = rig(3, 3.0);
		assert_eq!(src.align_to(&dst).unwrap().height_ratio, 1.5);
		assert_eq!(src.align_to(&rig(3, 100.0)).unwrap().height_ratio, 20.0);
		assert_eq!(src.align_to(&rig(3, 0.0)).unwrap().height_ratio, 1.0);
	}
}
