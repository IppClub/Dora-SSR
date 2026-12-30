use super::{
	animation, node3d, skinning, AnimationClipData, ChannelProperty, Dora3DHandle, HashMap,
	ModelInstance, NodePose, PlaybackEvent, Quaternion, Timeline, TransformUpdate, Vec3,
};
use crate::dora_3d::{blend_space::BlendSpace, modifiers::Modifiers};
#[path = "model_clip_sampler.rs"]
mod clip_sampler;
use clip_sampler::{pose, write_pose, Binding, Frame, Sampler};
use std::sync::Arc;

const LAYER_COUNT: usize = 8;
pub(super) type LayerWraps = [i64; LAYER_COUNT + 1];

#[derive(Debug, Clone, Default)]
pub(super) struct Mixer {
	bindings: HashMap<Dora3DHandle, Vec<Binding>>,
	morph_nodes: Vec<Option<usize>>,
	pub bone_slots: HashMap<String, usize>,
	pub space: Option<BlendSpace>,
	pub space_position: f32,
	pub parents: Vec<Option<usize>>,
	pub morph_indices: HashMap<String, usize>,
	pub morph_targets: Vec<Vec<(usize, usize)>>,
	pub manual_weights: Vec<Option<f32>>,
	pub root_motion: Option<RootMotion>,
	pub modifiers: Modifiers,
	pub layers: [Layer; LAYER_COUNT],
	pub shot: Option<OneShot>,
	pub base_weights: Vec<Vec<f32>>,
	rendered: Vec<TransformUpdate>,
	scratch: Frame,
	mixed: Frame,
	morph_output: Frame,
	weight_scratch: Vec<f32>,
}

#[derive(Debug, Clone)]
pub(super) struct RootMotion {
	pub slot: usize,
	pub lock_xz: bool,
	pub lock_y: bool,
	pub lock_rotation: bool,
	pub previous: Option<NodePose>,
	pub delta: (Vec3, Quaternion),
}

impl RootMotion {
	pub fn reset(&mut self) {
		self.previous = None;
		self.delta = (Vec3::ZERO, Quaternion::IDENTITY);
	}

	fn apply(
		&mut self,
		raw: NodePose,
		rest: NodePose,
		correction: Option<(Vec3, Quaternion)>,
	) -> NodePose {
		if let Some((translation, rotation)) = correction {
			self.delta = self
				.previous
				.map_or((Vec3::ZERO, Quaternion::IDENTITY), |prev| {
					(
						raw.position - prev.position + translation,
						skinning::normalize_rotation(
							raw.rotation * rotation * prev.rotation.conjugate(),
						),
					)
				});
		}
		// Non-ticking edits (including seek and configuration) never create a delta.
		// They do seed/rebase the raw pose so the following tick starts from it.
		self.previous = Some(raw);
		let mut locked = raw;
		if self.lock_xz {
			locked.position.x = rest.position.x;
			locked.position.z = rest.position.z;
		}
		if self.lock_y {
			locked.position.y = rest.position.y;
		}
		if self.lock_rotation {
			locked.rotation = rest.rotation;
		}
		locked
	}
}

fn rotation_power(mut rotation: Quaternion, mut exponent: u64) -> Quaternion {
	let mut result = Quaternion::IDENTITY;
	while exponent > 0 {
		if exponent & 1 != 0 {
			result = skinning::normalize_rotation(result * rotation);
		}
		rotation = skinning::normalize_rotation(rotation * rotation);
		exponent >>= 1;
	}
	result
}

#[derive(Debug, Clone)]
pub(super) struct Layer {
	pub clip: Option<Arc<AnimationClipData>>,
	pub timeline: Timeline,
	pub weight: f32,
	pub additive: bool,
	pub mask: Option<Vec<bool>>,
	ended: bool,
	pub fade_in: Option<(f64, f64)>,
	pub stopping: Option<(f64, f64, f32)>,
	transition: Option<(Frame, f64, f64)>,
}

impl Default for Layer {
	fn default() -> Self {
		Self {
			clip: None,
			timeline: Timeline::default(),
			weight: 1.0,
			additive: false,
			mask: None,
			ended: false,
			fade_in: None,
			stopping: None,
			transition: None,
		}
	}
}

impl Layer {
	pub fn active(&self) -> bool {
		self.clip.is_some()
	}

	pub fn gain(&self) -> f32 {
		if let Some((elapsed, duration, from)) = self.stopping {
			from * (1.0 - elapsed / duration).clamp(0.0, 1.0) as f32
		} else {
			self.fade_in.map_or(1.0, |(elapsed, duration)| {
				(elapsed / duration).clamp(0.0, 1.0) as f32
			})
		}
	}

	pub fn deactivate(&mut self) {
		self.clip = None;
		self.ended = false;
		self.fade_in = None;
		self.stopping = None;
		self.transition = None;
	}

	fn advance(&mut self, delta: f64, events: &mut Vec<PlaybackEvent>) -> i64 {
		if let Some((elapsed, duration, _)) = &mut self.stopping {
			*elapsed += delta;
			if *elapsed >= *duration {
				self.deactivate();
				return 0;
			}
		}
		if let Some((elapsed, duration)) = &mut self.fade_in {
			*elapsed += delta;
			if *elapsed >= *duration {
				self.fade_in = None;
			}
		}
		if let Some((_, elapsed, duration)) = &mut self.transition {
			*elapsed += delta;
			if *elapsed >= *duration {
				self.transition = None;
			}
		}
		if let Some(clip) = self.clip.as_ref().filter(|_| !self.ended) {
			let start = events.len();
			let done = self
				.timeline
				.advance(delta, 1.0, clip.duration, &clip.name, &[], events);
			if done.is_some() {
				events.push(PlaybackEvent::End(clip.name.clone()));
				if self.stopping.is_some() {
					self.ended = true;
				} else {
					self.deactivate();
				}
			} else if self.timeline.looping {
				return count_wraps(&events[start..], 1.0);
			}
		}
		0
	}
}

pub(super) fn count_wraps(events: &[PlaybackEvent], speed: f32) -> i64 {
	let count = events
		.iter()
		.filter(|event| matches!(event, PlaybackEvent::Loop(_)))
		.count() as i64;
	if speed < 0.0 {
		-count
	} else {
		count
	}
}

#[derive(Debug, Clone)]
pub(super) struct OneShot {
	pub clip: Arc<AnimationClipData>,
	pub time: f64,
	pub weight: f32,
	pub fade_in: f64,
	pub fade_out: f64,
	pub mask: Option<Vec<bool>>,
	pub stopping: Option<(f64, f64, f32)>,
}

impl OneShot {
	pub fn gain(&self) -> f32 {
		let duration = self.clip.duration as f64;
		let envelope = if self.fade_in > 0.0 && self.time < self.fade_in {
			self.time / self.fade_in
		} else if self.fade_out > 0.0 {
			((duration - self.time) / self.fade_out).clamp(0.0, 1.0)
		} else {
			1.0
		};
		envelope as f32 * self.weight
	}

	fn effective_gain(&self) -> f32 {
		self.stopping.map_or_else(
			|| self.gain(),
			|(elapsed, duration, from)| from * (1.0 - elapsed / duration).clamp(0.0, 1.0) as f32,
		)
	}

	pub fn stop(&mut self, duration: f64) {
		self.stopping = Some((0.0, duration.max(f64::EPSILON), self.effective_gain()));
	}

	fn advance(&mut self, delta: f64) -> bool {
		self.time += delta;
		if let Some((elapsed, duration, _)) = &mut self.stopping {
			*elapsed += delta;
			if *elapsed >= *duration {
				return true;
			}
		}
		self.time >= self.clip.duration as f64
	}
}

impl ModelInstance {
	pub(super) fn initialize_mixer(&mut self) {
		let slots: HashMap<_, _> = self
			.initial_node_transforms
			.iter()
			.enumerate()
			.map(|(slot, entry)| (entry.0, slot))
			.collect();
		let names: Vec<_> = self
			.initial_node_transforms
			.iter()
			.map(|entry| node3d::get_tag(entry.0).unwrap_or_default())
			.collect();
		for (slot, name) in names
			.iter()
			.enumerate()
			.filter(|(_, name)| !name.is_empty())
		{
			self.node_slots_by_name.entry(name.clone()).or_insert(slot);
			if let Some(morphs) = self
				.morphs_by_node
				.get(&self.initial_node_transforms[slot].0)
			{
				self.morphs_by_node_name
					.entry(name.clone())
					.or_default()
					.extend(morphs);
			}
		}
		self.mixer.parents = self
			.initial_node_transforms
			.iter()
			.map(|entry| node3d::parent(entry.0).and_then(|p| slots.get(&p).copied()))
			.collect();
		// Prefer actual skin joints over other imported nodes with the same name.
		for &skeleton in &self.skeletons {
			animation::with_skeleton(skeleton, |skeleton| {
				for joint in &skeleton.joints {
					if let Some(&slot) = slots.get(joint) {
						let name = &names[slot];
						if !name.is_empty() {
							self.mixer.bone_slots.entry(name.clone()).or_insert(slot);
						}
					}
				}
			});
		}
		self.mixer
			.morph_nodes
			.resize(self.deform_instances.len(), None);
		for (node, morphs) in &self.morphs_by_node {
			for &morph in morphs {
				self.mixer.morph_nodes[morph] = slots.get(node).copied();
			}
		}
		for (mesh, deform) in self.deform_instances.iter().enumerate() {
			for (target, data) in deform.data.targets.iter().enumerate() {
				let index = *self
					.mixer
					.morph_indices
					.entry(data.name.clone())
					.or_insert_with(|| {
						self.mixer.morph_targets.push(Vec::new());
						self.mixer.manual_weights.push(None);
						self.mixer.morph_targets.len() - 1
					});
				self.mixer.morph_targets[index].push((mesh, target));
			}
		}
		self.mixer.base_weights = self
			.deform_instances
			.iter()
			.map(|m| m.weights.clone())
			.collect();
	}

	pub(super) fn bind_external_clip(
		&mut self,
		clip: &AnimationClipData,
		alignment: Option<&super::retarget::RigAlignment<'_>>,
		target_nodes: &HashMap<usize, Dora3DHandle>,
	) {
		self.bind_clip(clip);
		for (channel, binding) in clip
			.channels
			.iter()
			.zip(self.mixer.bindings.get_mut(&clip.handle).unwrap())
		{
			binding.retarget = alignment
				.filter(|_| channel.property != ChannelProperty::MorphWeights)
				.zip(binding.node.and_then(|slot| target_nodes.get(&slot)))
				.and_then(|(rig, &target)| {
					rig.channel(channel.target_node, target, &channel.target_node_name)
				});
		}
	}

	pub(super) fn bind_clip(&mut self, clip: &AnimationClipData) {
		self.mixer.bindings.entry(clip.handle).or_insert_with(|| {
			let mut time_slots = HashMap::new();
			clip.channels
				.iter()
				.map(|channel| {
					let node = self
						.node_slots
						.get(&channel.target_node)
						.copied()
						.or_else(|| {
							self.node_slots_by_name
								.get(&channel.target_node_name)
								.copied()
						});
					let morphs = if channel.property == ChannelProperty::MorphWeights {
						self.node_slots
							.get(&channel.target_node)
							.and_then(|&slot| {
								self.morphs_by_node
									.get(&self.initial_node_transforms[slot].0)
							})
							.or_else(|| {
								(!self.node_slots.contains_key(&channel.target_node))
									.then(|| {
										self.morphs_by_node_name.get(&channel.target_node_name)
									})
									.flatten()
							})
							.cloned()
							.unwrap_or_default()
					} else {
						Vec::new()
					};
					// Allocate a dense slot per distinct input accessor in channel order.
					let next = time_slots.len();
					let time_slot = *time_slots.entry(channel.times.as_ptr()).or_insert(next);
					Binding {
						time_slot,
						node,
						morphs,
						retarget: None,
					}
				})
				.collect()
		});
	}

	pub(super) fn make_mask(&self, name: &str, descendants: bool) -> Option<Vec<bool>> {
		let root = self.bone_slot(name)?;
		Some(
			(0..self.mixer.parents.len())
				.map(|mut slot| loop {
					if slot == root {
						return true;
					}
					if !descendants {
						return false;
					}
					let Some(parent) = self.mixer.parents[slot] else {
						return false;
					};
					slot = parent;
				})
				.collect(),
		)
	}

	pub(super) fn begin_layer(
		&mut self,
		index: usize,
		clip: Arc<AnimationClipData>,
		looping: bool,
		blend: f64,
	) {
		self.bind_clip(&clip);
		let layer = &mut self.mixer.layers[index];
		let was_active = layer.active();
		let gain = layer.gain();
		let transition = (was_active && blend > 0.0).then(|| {
			let mut from = Frame::default();
			Sampler {
				bindings: &self.mixer.bindings,
				rest: &self.initial_node_transforms,
				default_weights: &self.deform_instances,
			}
			.layer(
				layer,
				&mut self.mixer.scratch,
				&mut from,
				&mut self.mixer.weight_scratch,
			);
			from.poses.values_mut().for_each(|entry| entry.1 *= gain);
			from.weights.values_mut().for_each(|entry| entry.1 *= gain);
			(from, 0.0, blend)
		});
		layer.deactivate();
		layer.fade_in = (!was_active && blend > 0.0).then_some((0.0, blend));
		layer.transition = transition;
		layer.timeline.start(looping, clip.duration, 1.0);
		layer.clip = Some(clip);
		self.refresh_pose();
	}

	pub(super) fn sample_base(&mut self, clip: Option<&AnimationClipData>) {
		self.pending_base_sample = false;
		self.sample_buffer
			.clone_from_slice(&self.initial_node_transforms);
		for (weights, mesh) in self
			.mixer
			.base_weights
			.iter_mut()
			.zip(&self.deform_instances)
		{
			weights.clone_from(&mesh.data.default_weights);
		}
		let sampler = Sampler {
			bindings: &self.mixer.bindings,
			rest: &self.initial_node_transforms,
			default_weights: &self.deform_instances,
		};
		let output = &mut self.mixer.mixed;
		if let Some(space) = &self.mixer.space {
			output.clear();
			for (clip, time, weight) in space.samples() {
				sampler.clip(
					clip,
					time,
					&mut self.mixer.scratch,
					&mut self.mixer.weight_scratch,
				);
				output.mix(&self.mixer.scratch, weight);
			}
		} else if let Some(clip) = clip {
			sampler.clip(
				clip,
				self.timeline.elapsed(),
				output,
				&mut self.mixer.weight_scratch,
			);
		} else {
			output.clear();
		}
		for (&slot, &(target, coverage)) in &output.poses {
			let entry = &mut self.sample_buffer[slot];
			let blended = if coverage >= 1.0 {
				target
			} else {
				pose(entry).lerp(target, coverage)
			};
			write_pose(entry, blended);
		}
		for (&slot, (target, coverage)) in &output.weights {
			for (out, &value) in self.mixer.base_weights[slot].iter_mut().zip(target) {
				*out += (value - *out) * coverage;
			}
		}
		if let Some(fade) = &self.cross_fade {
			let alpha = (fade.elapsed / fade.duration).clamp(0.0, 1.0) as f32;
			for (entry, &from) in self.sample_buffer.iter_mut().zip(&fade.poses) {
				if let Some(from) = from {
					write_pose(
						entry,
						if alpha == 0.0 {
							from
						} else {
							from.lerp(pose(entry), alpha)
						},
					);
				}
			}
			for (weights, from) in self.mixer.base_weights.iter_mut().zip(&fade.weights) {
				for (weight, &old) in weights.iter_mut().zip(from) {
					*weight = old + (*weight - old) * alpha;
				}
			}
		}
	}

	pub(super) fn base_is_visible(&self) -> bool {
		self.mixer.shot.is_none()
			&& self.mixer.manual_weights.iter().all(Option::is_none)
			&& self.mixer.root_motion.is_none()
			&& self.mixer.layers.iter().all(|layer| !layer.active())
			&& !self.mixer.modifiers.is_active()
	}

	pub(super) fn refresh_pose(&mut self) {
		self.sample_pending_base();
		self.pending_pose = false;
		self.render_pose(0.0, None);
	}

	pub(in crate::dora_3d) fn needs_update(&self) -> bool {
		self.playing
			|| self.pending_pose
			|| self.paused
			|| self.cross_fade.is_some()
			|| self.mixer.shot.is_some()
			|| self.mixer.space.is_some()
			|| self.mixer.layers.iter().any(Layer::active)
			|| self.mixer.modifiers.is_active()
	}

	pub(super) fn advance_mixer(&mut self, delta: f64) -> LayerWraps {
		let mut wraps = LayerWraps::default();
		for (layer, count) in self.mixer.layers.iter_mut().zip(&mut wraps[1..]) {
			*count = layer.advance(delta, &mut self.fired_events);
		}
		if self
			.mixer
			.shot
			.as_mut()
			.is_some_and(|shot| shot.advance(delta))
		{
			if let Some(shot) = self.mixer.shot.take() {
				self.fired_events
					.push(PlaybackEvent::End(shot.clip.name.clone()));
			}
		}
		if !self.paused {
			if let Some(space) = &mut self.mixer.space {
				wraps[0] = space.advance(delta, self.speed);
			}
		}
		wraps
	}

	pub(super) fn render_pose(&mut self, delta: f64, wraps: Option<LayerWraps>) {
		let root_correction = wraps.and_then(|wraps| {
			let slot = self.mixer.root_motion.as_ref()?.slot;
			Some(self.root_wrap_correction(slot, pose(&self.sample_buffer[slot]), wraps))
		});
		let mixer = &mut self.mixer;
		mixer.rendered.clone_from(&self.sample_buffer);
		for (deform, weights) in self.deform_instances.iter_mut().zip(&mixer.base_weights) {
			deform.weights.clone_from(weights);
		}
		let morphs = &mut mixer.morph_output;
		let sampler = Sampler {
			bindings: &mixer.bindings,
			rest: &self.initial_node_transforms,
			default_weights: &self.deform_instances,
		};
		// Collect morph results separately so sampling can read default data.
		morphs.clear();
		for layer in mixer.layers.iter().filter(|layer| layer.active()) {
			let weight = layer.weight * layer.gain();
			if weight <= 0.0 {
				continue;
			}
			sampler.layer(
				layer,
				&mut mixer.scratch,
				&mut mixer.mixed,
				&mut mixer.weight_scratch,
			);
			composite(
				&mixer.mixed,
				weight,
				layer.mask.as_deref(),
				layer.additive,
				&sampler,
				&mixer.morph_nodes,
				&mut mixer.rendered,
				morphs,
			);
		}
		if let Some(shot) = &mixer.shot {
			sampler.clip(
				&shot.clip,
				shot.time.min(shot.clip.duration as f64) as f32,
				&mut mixer.mixed,
				&mut mixer.weight_scratch,
			);
			composite(
				&mixer.mixed,
				shot.effective_gain(),
				shot.mask.as_deref(),
				false,
				&sampler,
				&mixer.morph_nodes,
				&mut mixer.rendered,
				morphs,
			);
		}
		for (&slot, (values, _)) in &morphs.weights {
			self.deform_instances[slot].weights.clone_from(values);
		}
		for (weight, targets) in mixer.manual_weights.iter().zip(&mixer.morph_targets) {
			if let Some(weight) = weight {
				for &(mesh, target) in targets {
					self.deform_instances[mesh].weights[target] = *weight;
				}
			}
		}
		if let Some(root) = &mut mixer.root_motion {
			let entry = &mut mixer.rendered[root.slot];
			let rest = pose(&self.initial_node_transforms[root.slot]);
			let locked = root.apply(pose(entry), rest, root_correction);
			write_pose(entry, locked);
		}
		node3d::apply_transforms_batch(&mixer.rendered);
		mixer.modifiers.apply(delta);
		self.refresh_dynamic_meshes();
	}

	fn root_sampler(&self) -> Sampler<'_> {
		Sampler {
			bindings: &self.mixer.bindings,
			rest: &self.initial_node_transforms,
			default_weights: &self.deform_instances,
		}
	}

	fn sample_primary_root(&self, slot: usize, endpoint: Option<bool>) -> NodePose {
		let rest = pose(&self.initial_node_transforms[slot]);
		let sampler = self.root_sampler();
		let target = if let Some(space) = &self.mixer.space {
			let mut result = rest;
			let mut coverage = 0.0;
			for (clip, time, weight) in space.samples() {
				let time = match endpoint {
					Some(true) => clip.duration,
					Some(false) => 0.0,
					None => time,
				};
				if let Some(sample) = sampler.root(clip, time, slot) {
					coverage += weight;
					result = result.lerp(sample, weight / coverage);
				}
			}
			rest.lerp(result, coverage)
		} else {
			self.current_clip
				.as_ref()
				.and_then(|clip| {
					let time = match endpoint {
						Some(true) => clip.duration,
						Some(false) => 0.0,
						None => self.timeline.elapsed(),
					};
					sampler.root(clip, time, slot)
				})
				.unwrap_or(rest)
		};
		self.cross_fade
			.as_ref()
			.and_then(|fade| {
				Some(fade.poses[slot]?.lerp(target, (fade.elapsed / fade.duration) as f32))
			})
			.unwrap_or(target)
	}

	fn mix_root(
		&self,
		slot: usize,
		mut mixed: NodePose,
		endpoint: Option<(usize, bool)>,
	) -> NodePose {
		let sampler = self.root_sampler();
		let rest = pose(&self.initial_node_transforms[slot]);
		for (index, layer) in self.mixer.layers.iter().enumerate() {
			if !layer.active() || layer.mask.as_ref().is_some_and(|mask| !mask[slot]) {
				continue;
			}
			let side = endpoint
				.filter(|&(layer, _)| index + 1 == layer)
				.map(|(_, end)| end);
			if let Some((target, coverage)) = sampler.layer_root(layer, slot, side) {
				mixed = blend_pose(
					mixed,
					target,
					rest,
					layer.weight * layer.gain() * coverage,
					layer.additive,
				);
			}
		}
		if let Some(shot) = &self.mixer.shot {
			if shot.mask.as_ref().is_none_or(|mask| mask[slot]) {
				if let Some(target) = sampler.root(
					&shot.clip,
					shot.time.min(shot.clip.duration as f64) as f32,
					slot,
				) {
					mixed = mixed.lerp(target, shot.effective_gain());
				}
			}
		}
		mixed
	}

	fn root_wrap_correction(
		&self,
		slot: usize,
		primary: NodePose,
		wraps: LayerWraps,
	) -> (Vec3, Quaternion) {
		let mut translation = Vec3::ZERO;
		let mut rotation = Quaternion::IDENTITY;
		for (index, count) in wraps
			.into_iter()
			.enumerate()
			.filter(|&(_, count)| count != 0)
		{
			let at = |end| {
				let primary = if index == 0 {
					self.sample_primary_root(slot, Some(end))
				} else {
					primary
				};
				self.mix_root(slot, primary, Some((index, end)))
			};
			let (from, to) = (at(count < 0), at(count > 0));
			translation += (to.position - from.position) * count.unsigned_abs() as f32;
			let cycle = to.rotation * from.rotation.conjugate();
			rotation = skinning::normalize_rotation(
				rotation
					* from.rotation.conjugate()
					* rotation_power(cycle, count.unsigned_abs() - 1)
					* to.rotation,
			);
		}
		(translation, rotation)
	}

	pub(super) fn advance_root_motion_without_pose(&mut self, wraps: LayerWraps) {
		let Some(slot) = self.mixer.root_motion.as_ref().map(|root| root.slot) else {
			return;
		};
		let primary = if self.pending_base_sample {
			self.sample_primary_root(slot, None)
		} else {
			pose(&self.sample_buffer[slot])
		};
		let mixed = self.mix_root(slot, primary, None);
		let rest = pose(&self.initial_node_transforms[slot]);
		let correction = self.root_wrap_correction(slot, primary, wraps);
		self.mixer
			.root_motion
			.as_mut()
			.unwrap()
			.apply(mixed, rest, Some(correction));
	}
}

fn blend_pose(
	current: NodePose,
	target: NodePose,
	rest: NodePose,
	weight: f32,
	additive: bool,
) -> NodePose {
	let weight = weight.clamp(0.0, 1.0);
	if additive {
		current.apply_additive(target.additive_delta(rest), weight)
	} else {
		current.lerp(target, weight)
	}
}

fn composite(
	frame: &Frame,
	weight: f32,
	mask: Option<&[bool]>,
	additive: bool,
	sampler: &Sampler<'_>,
	morph_nodes: &[Option<usize>],
	output: &mut [TransformUpdate],
	morphs: &mut Frame,
) {
	if weight <= 0.0 {
		return;
	}
	let includes =
		|slot: Option<usize>| mask.is_none_or(|mask| slot.is_some_and(|slot| mask[slot]));
	for (&slot, &(target, coverage)) in &frame.poses {
		if includes(Some(slot)) && coverage > 0.0 {
			let result = blend_pose(
				pose(&output[slot]),
				target,
				pose(&sampler.rest[slot]),
				weight * coverage,
				additive,
			);
			write_pose(&mut output[slot], result);
		}
	}
	for (&slot, (target, coverage)) in &frame.weights {
		if includes(morph_nodes[slot]) && *coverage > 0.0 {
			let w = weight * coverage.clamp(0.0, 1.0);
			let mesh = &sampler.default_weights[slot];
			let (values, initialized) = morphs.weights_at(slot);
			if *initialized == 0.0 {
				values.clone_from(&mesh.weights);
				*initialized = 1.0;
			}
			for ((out, &value), &rest) in values
				.iter_mut()
				.zip(target)
				.zip(&mesh.data.default_weights)
			{
				*out += (value - if additive { rest } else { *out }) * w;
			}
		}
	}
}
