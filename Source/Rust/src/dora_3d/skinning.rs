use super::animation::{
	AnimationChannel, AnimationClipData, ChannelProperty, ChannelValues, Interpolation,
	SkeletonData,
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

pub(super) type Segment = (usize, usize, f32);

pub(super) fn sample_segment(times: &[f32], time: f32) -> Option<Segment> {
	let first = *times.first()?;
	if time <= first {
		return Some((0, 0, 0.0));
	}
	let last = times.len() - 1;
	if time >= times[last] {
		return Some((last, last, 0.0));
	}
	let index = times.partition_point(|&t| t <= time);
	if index == 0 || index == times.len() {
		return Some((last, last, 0.0));
	}
	let span = (times[index] - times[index - 1]).max(f32::EPSILON);
	Some((
		index - 1,
		index,
		((time - times[index - 1]) / span).clamp(0.0, 1.0),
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
		let Some(segment) = sample_segment(&channel.times, sample_time) else {
			continue;
		};
		match channel.property {
			ChannelProperty::Translation => {
				entry.1 = sample_vec3(channel, segment);
			}
			ChannelProperty::Rotation => {
				entry.2 = sample_rotation(channel, segment);
			}
			ChannelProperty::Scale => {
				entry.3 = sample_vec3(channel, segment);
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
		let Some(segment) = sample_segment(&channel.times, sample_time) else {
			continue;
		};
		if output_index == result.len() {
			result.push((node_handle, Vec::new()));
		} else {
			result[output_index].0 = node_handle;
		}
		if sample_weights_into(channel, segment, &mut result[output_index].1) {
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

pub(super) fn sample_vec3(channel: &AnimationChannel, (a, b, t): Segment) -> Option<Vec3> {
	let ChannelValues::Vectors(v) = &channel.values else {
		return None;
	};
	Some(match channel.interpolation {
		Interpolation::Step => v[a],
		Interpolation::Linear => v[a].lerp(v[b], t),
		Interpolation::CubicSpline => {
			let span = (channel.times[b] - channel.times[a]).max(0.0);
			hermite(
				v[3 * a + 1].extend(0.0),
				v[3 * a + 2].extend(0.0) * span,
				v[3 * b + 1].extend(0.0),
				v[3 * b].extend(0.0) * span,
				t,
			)
			.truncate()
		}
	})
}

pub(super) fn sample_rotation(
	channel: &AnimationChannel,
	(a, b, t): Segment,
) -> Option<Quaternion> {
	let ChannelValues::Rotations(v) = &channel.values else {
		return None;
	};
	let rotation = |value: Vec4| Quaternion::from_array(value.to_array());
	Some(match channel.interpolation {
		Interpolation::Step => rotation(v[a]),
		Interpolation::Linear => shortest_slerp(rotation(v[a]), rotation(v[b]), t),
		Interpolation::CubicSpline => {
			let span = (channel.times[b] - channel.times[a]).max(0.0);
			normalize_rotation(rotation(hermite(
				v[3 * a + 1],
				v[3 * a + 2] * span,
				v[3 * b + 1],
				v[3 * b] * span,
				t,
			)))
		}
	})
}

pub(super) fn sample_weights_into(
	channel: &AnimationChannel,
	(a, b, t): Segment,
	output: &mut Vec<f32>,
) -> bool {
	let ChannelValues::Weights { width, data } = &channel.values else {
		return false;
	};
	let weights = |i: usize| &data[i * width..(i + 1) * width];
	output.clear();
	output.reserve(*width);
	match channel.interpolation {
		Interpolation::Step => output.extend_from_slice(weights(a)),
		Interpolation::Linear => output.extend(
			weights(a)
				.iter()
				.zip(weights(b))
				.map(|(current, next)| current + (next - current) * t),
		),
		Interpolation::CubicSpline => {
			let span = (channel.times[b] - channel.times[a]).max(0.0);
			let t2 = t * t;
			let t3 = t2 * t;
			output.extend(
				weights(3 * a + 1)
					.iter()
					.zip(weights(3 * a + 2))
					.zip(weights(3 * b + 1).iter().zip(weights(3 * b)))
					.map(|((current, current_tangent), (next, next_tangent))| {
						current * (2.0 * t3 - 3.0 * t2 + 1.0)
							+ current_tangent * span * (t3 - 2.0 * t2 + t)
							+ next * (-2.0 * t3 + 3.0 * t2)
							+ next_tangent * span * (t3 - t2)
					}),
			);
		}
	}
	true
}

#[cfg(test)]
mod tests {
	use super::*;
	fn translation_clip(
		interpolation: Interpolation,
		times: &[f32],
		samples: &[f32],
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
				times: times.into(),
				values: ChannelValues::Vectors(samples.iter().map(|x| Vec3::X * *x).collect()),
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
		let times = [0.0, 0.0, 0.5, 0.5, 1.0, 1.0];
		let segment = |time| sample_segment(&times, time).unwrap();
		assert!(sample_segment(&[], 0.0).is_none());
		assert_eq!(sample_segment(&times[..1], 0.5), Some((0, 0, 0.0)));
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
		let clip = translation_clip(Interpolation::Step, &[0., 0.5, 1.], &[1., 2., 3.]);
		assert_eq!(sampled_x(&clip, 0.49), 1.0);
		assert_eq!(sampled_x(&clip, 0.5), 2.0);
		assert_eq!(sampled_x(&clip, 1.0), 3.0);
	}

	#[test]
	fn linear_samples_midpoint_and_preserves_last_frame() {
		let clip = translation_clip(Interpolation::Linear, &[0., 1.], &[0., 10.]);
		assert_eq!(sampled_x(&clip, 0.5), 5.0);
		assert_eq!(sampled_x(&clip, 1.0), 10.0);
	}

	#[test]
	fn cubic_spline_uses_scaled_tangents() {
		let clip = translation_clip(
			Interpolation::CubicSpline,
			&[0., 1.],
			&[0., 0., 4., 0., 1., 0.],
		);
		assert!((sampled_x(&clip, 0.5) - 1.0).abs() < 0.0001);
	}

	#[test]
	fn repeated_sampling_reuses_output_storage() {
		let clip = translation_clip(Interpolation::Linear, &[0., 1.], &[0., 1.]);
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
				times: [0.0, 1.0].into(),
				values: ChannelValues::Weights {
					width: 2,
					data: [0., 1., 1., 0.].into(),
				},
			}],
		};
		let mut result = Vec::new();
		evaluate_morph_weights_into(&linear, 0.25, &node_map, &mut result);
		assert_eq!(result, [(20, vec![0.25, 0.75])]);

		let mut cubic = linear.clone();
		cubic.channels[0].interpolation = Interpolation::CubicSpline;
		cubic.channels[0].values = ChannelValues::Weights {
			width: 2,
			data: [9., 8., 0., 1., 2., -2., 0., 0., 1., 0., 7., 6.].into(),
		};
		evaluate_morph_weights_into(&cubic, 0.5, &node_map, &mut result);
		assert_eq!(result[0].0, 20);
		assert!((result[0].1[0] - 0.75).abs() < 0.0001);
		assert!((result[0].1[1] - 0.25).abs() < 0.0001);
		evaluate_morph_weights_into(&cubic, 0.0, &node_map, &mut result);
		assert_eq!(result, [(20, vec![0.0, 1.0])]);
		evaluate_morph_weights_into(&cubic, 1.0, &node_map, &mut result);
		assert_eq!(result, [(20, vec![1.0, 0.0])]);
	}
}
