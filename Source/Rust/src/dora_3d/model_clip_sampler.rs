use super::super::{retarget::Retarget, AnimationChannel, DeformInstanceData};
use super::{
	skinning, AnimationClipData, ChannelProperty, Dora3DHandle, HashMap, Layer, NodePose,
	Quaternion, TransformUpdate, Vec3,
};

#[derive(Debug, Clone, Default)]
pub(super) struct Binding {
	pub(super) time_slot: usize,
	pub(super) node: Option<usize>,
	pub(super) morphs: Vec<usize>,
	pub(super) retarget: Option<Retarget>,
}

#[derive(Debug, Clone, Default)]
pub(super) struct Frame {
	pub(super) poses: HashMap<usize, (NodePose, f32)>,
	pub(super) weights: HashMap<usize, (Vec<f32>, f32)>,
	free_weights: Vec<Vec<f32>>,
	segments: Vec<Option<skinning::Segment>>,
}

impl Frame {
	pub(super) fn mix(&mut self, other: &Frame, weight: f32) {
		if weight <= 0.0 {
			return;
		}
		for (&slot, &(pose, coverage)) in &other.poses {
			let weight = weight * coverage;
			if weight <= 0.0 {
				continue;
			}
			self.poses
				.entry(slot)
				.and_modify(|(out, sum)| {
					*sum += weight;
					*out = out.lerp(pose, weight / *sum);
				})
				.or_insert((pose, weight));
		}
		for (&slot, (values, coverage)) in &other.weights {
			let weight = weight * coverage;
			if weight <= 0.0 {
				continue;
			}
			let (out, sum) = self.weights_at(slot);
			*sum += weight;
			if *sum == weight {
				out.clone_from(values);
			} else {
				for (out, value) in out.iter_mut().zip(values) {
					*out += (*value - *out) * (weight / *sum);
				}
			}
		}
	}

	pub(super) fn weights_at(&mut self, slot: usize) -> &mut (Vec<f32>, f32) {
		self.weights
			.entry(slot)
			.or_insert_with(|| (self.free_weights.pop().unwrap_or_default(), 0.0))
	}

	pub(super) fn clear(&mut self) {
		self.poses.clear();
		self.segments.clear();
		self.free_weights
			.extend(self.weights.drain().map(|(_, (values, _))| values));
	}
}

pub(super) fn pose(entry: &TransformUpdate) -> NodePose {
	NodePose {
		position: entry.1.unwrap_or(Vec3::ZERO),
		rotation: entry.2.unwrap_or(Quaternion::IDENTITY),
		scale: entry.3.unwrap_or(Vec3::ONE),
	}
}

pub(super) fn write_pose(entry: &mut TransformUpdate, pose: NodePose) {
	(entry.1, entry.2, entry.3) = (Some(pose.position), Some(pose.rotation), Some(pose.scale));
}

fn sample_node(
	channel: &AnimationChannel,
	segment: skinning::Segment,
	pose: &mut NodePose,
	retarget: Option<&Retarget>,
) {
	match channel.property {
		ChannelProperty::Translation => {
			if let Some(value) = skinning::sample_vec3(channel, segment) {
				pose.position = retarget.map_or(value, |r| r.translation(value));
			}
		}
		ChannelProperty::Rotation => {
			if let Some(value) = skinning::sample_rotation(channel, segment) {
				pose.rotation = retarget.map_or(value, |r| r.rotation(value));
			}
		}
		ChannelProperty::Scale => {
			if let Some(value) = skinning::sample_vec3(channel, segment) {
				pose.scale = retarget.map_or(value, |r| r.scale(value));
			}
		}
		ChannelProperty::MorphWeights => {}
	}
}

pub(super) struct Sampler<'a> {
	pub(super) bindings: &'a HashMap<Dora3DHandle, Vec<Binding>>,
	pub(super) rest: &'a [TransformUpdate],
	pub(super) default_weights: &'a [DeformInstanceData],
}

impl Sampler<'_> {
	pub(super) fn clip(
		&self,
		clip: &AnimationClipData,
		time: f32,
		frame: &mut Frame,
		weights: &mut Vec<f32>,
	) {
		frame.clear();
		let Some(bindings) = self.bindings.get(&clip.handle) else {
			return;
		};
		for (channel, binding) in clip.channels.iter().zip(bindings) {
			// Shared timelines are searched once per clip evaluation. Never
			// reuse the previous frame's segment after a seek or a loop.
			if binding.time_slot == frame.segments.len() {
				frame
					.segments
					.push(skinning::sample_segment(&channel.times, time));
			}
			let Some(segment) = frame.segments[binding.time_slot] else {
				continue;
			};
			if channel.property != ChannelProperty::MorphWeights {
				if let Some(slot) = binding.node {
					let (output, _) = frame
						.poses
						.entry(slot)
						.or_insert_with(|| (pose(&self.rest[slot]), 1.0));
					sample_node(channel, segment, output, binding.retarget.as_ref());
				}
			} else if !binding.morphs.is_empty()
				&& skinning::sample_weights_into(channel, segment, weights)
			{
				for &slot in &binding.morphs {
					let (out, influence) = frame.weights_at(slot);
					out.clone_from(&self.default_weights[slot].data.default_weights);
					for (value, sample) in out.iter_mut().zip(weights.iter()) {
						*value = *sample;
					}
					*influence = 1.0;
				}
			}
		}
	}

	pub(super) fn root(
		&self,
		clip: &AnimationClipData,
		time: f32,
		slot: usize,
	) -> Option<NodePose> {
		let mut output = None;
		if let Some(bindings) = self.bindings.get(&clip.handle) {
			for (channel, binding) in clip.channels.iter().zip(bindings) {
				if binding.node == Some(slot) && channel.property != ChannelProperty::MorphWeights {
					let Some(segment) = skinning::sample_segment(&channel.times, time) else {
						continue;
					};
					sample_node(
						channel,
						segment,
						output.get_or_insert_with(|| pose(&self.rest[slot])),
						binding.retarget.as_ref(),
					);
				}
			}
		}
		output
	}

	// Sample only the root slot at a seam. Missing channels retain the same
	// coverage rules as normal pose mixing, including a layer's transition.
	pub(super) fn layer_root(
		&self,
		layer: &Layer,
		slot: usize,
		endpoint: Option<bool>,
	) -> Option<(NodePose, f32)> {
		let mut output: Option<(NodePose, f32)> = None;
		let mut mix = |target: NodePose, weight: f32| {
			if weight <= 0.0 {
				return;
			}
			if let Some((pose, coverage)) = &mut output {
				*coverage += weight;
				*pose = pose.lerp(target, weight / *coverage);
			} else {
				output = Some((target, weight));
			}
		};
		let alpha = if let Some((from, elapsed, duration)) = &layer.transition {
			let alpha = (elapsed / duration) as f32;
			if let Some(&(target, coverage)) = from.poses.get(&slot) {
				mix(target, coverage * (1.0 - alpha));
			}
			alpha
		} else {
			1.0
		};
		if let Some(clip) = &layer.clip {
			let time = match endpoint {
				Some(true) => clip.duration,
				Some(false) => 0.0,
				None => layer.timeline.elapsed(),
			};
			if let Some(sample) = self.root(clip, time, slot) {
				mix(sample, alpha);
			}
		}
		output
	}

	pub(super) fn layer(
		&self,
		layer: &Layer,
		scratch: &mut Frame,
		output: &mut Frame,
		weights: &mut Vec<f32>,
	) {
		if layer.transition.is_none() {
			if let Some(clip) = &layer.clip {
				self.clip(clip, layer.timeline.elapsed(), output, weights);
			} else {
				output.clear();
			}
			return;
		}
		output.clear();
		let alpha = if let Some((from, elapsed, duration)) = &layer.transition {
			let alpha = (*elapsed / *duration) as f32;
			output.mix(from, 1.0 - alpha);
			alpha
		} else {
			1.0
		};
		if let Some(clip) = &layer.clip {
			self.clip(clip, layer.timeline.elapsed(), scratch, weights);
			output.mix(scratch, alpha);
		}
	}
}
