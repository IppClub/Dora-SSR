use super::instance_mixer::{OneShot, RootMotion};
use super::instance_playback::{edit_instance, read_instance};
use super::retarget::RestRig;
use super::{animation, node3d, with_model, Dora3DHandle, ModelInstance, Quaternion, Vec3};
use crate::dora_3d::{
	blend_space::BlendSpace,
	modifiers::{LookAt, SpringBone, SpringCollider, TwoBoneIk},
};

pub(in crate::dora_3d) fn edit<R>(
	handle: Dora3DHandle,
	f: impl FnOnce(&mut ModelInstance) -> R,
) -> Option<R> {
	edit_instance(handle, f)
}

pub(in crate::dora_3d) fn read<R>(
	handle: Dora3DHandle,
	f: impl FnOnce(&ModelInstance) -> R,
) -> Option<R> {
	read_instance(handle, f)
}

pub(in crate::dora_3d) fn load_animations(handle: Dora3DHandle, source: Dora3DHandle) -> u32 {
	let Some(target) = read(handle, |instance| instance.model) else {
		return 0;
	};
	let convert = source != target;
	let Some((clips, source_rig)) = with_model(source, |model| {
		(
			model.animations.clone(),
			convert.then(|| RestRig::from_model(model)),
		)
	}) else {
		return 0;
	};
	let target_rig = convert
		.then(|| with_model(target, RestRig::from_model))
		.flatten();
	let alignment = source_rig
		.as_ref()
		.zip(target_rig.as_ref())
		.and_then(|(source, target)| source.align_to(target));
	edit(handle, |model| {
		let mut slots: super::HashMap<_, _> = model
			.animations
			.iter()
			.enumerate()
			.filter_map(|(index, &handle)| Some((animation::clip(handle)?.name.clone(), index)))
			.collect();
		let target_nodes = alignment
			.as_ref()
			.map(|_| {
				model
					.node_slots
					.iter()
					.map(|(&node, &slot)| (slot, node))
					.collect()
			})
			.unwrap_or_default();
		let mut count = 0;
		for clip in clips.into_iter().filter_map(animation::clip) {
			model.bind_external_clip(&clip, alignment.as_ref(), &target_nodes);
			if let Some(&slot) = slots.get(&clip.name) {
				model.animations[slot] = clip.handle;
			} else {
				slots.insert(clip.name.clone(), model.animations.len());
				model.animations.push(clip.handle);
			}
			if let Some(space) = &mut model.mixer.space {
				space.replace(&clip);
			}
			count += 1;
		}
		model.refresh_blend_space();
		count
	})
	.unwrap_or_default()
}

impl ModelInstance {
	pub(in crate::dora_3d) fn play_layer(
		&mut self,
		layer: u32,
		name: &str,
		looping: bool,
		blend: f32,
	) -> Option<f32> {
		let index = layer.checked_sub(1)? as usize;
		if index >= self.mixer.layers.len() || !blend.is_finite() {
			return None;
		}
		let clip = self.find_clip(Some(name))?;
		let duration = clip.duration;
		let blend = if blend < 0.0 { self.recovery } else { blend };
		self.begin_layer(index, clip, looping, blend as f64);
		Some(duration)
	}

	pub(in crate::dora_3d) fn stop_layer(&mut self, layer: u32, blend: f32) {
		if !blend.is_finite() {
			return;
		}
		if let Some(layer) = self.overlay_layer_mut(layer) {
			if layer.active() {
				if blend > 0.0 {
					layer.stopping = Some((0.0, blend as f64, layer.gain()));
				} else {
					layer.deactivate();
					self.refresh_pose();
				}
			}
		}
	}

	pub(in crate::dora_3d) fn set_layer_weight(&mut self, layer: u32, weight: f32) {
		if weight.is_finite() {
			self.edit_layer(layer, |layer| layer.weight = weight.clamp(0.0, 1.0));
		}
	}

	pub(in crate::dora_3d) fn set_layer_additive(&mut self, layer: u32, additive: bool) {
		self.edit_layer(layer, |layer| layer.additive = additive);
	}

	fn overlay_layer_mut(&mut self, layer: u32) -> Option<&mut super::instance_mixer::Layer> {
		self.mixer.layers.get_mut(layer.checked_sub(1)? as usize)
	}

	fn edit_layer(&mut self, layer: u32, edit: impl FnOnce(&mut super::instance_mixer::Layer)) {
		if let Some(layer) = self.overlay_layer_mut(layer) {
			edit(layer);
			if layer.active() {
				self.refresh_pose();
			}
		}
	}

	pub(in crate::dora_3d) fn set_layer_mask(
		&mut self,
		layer: u32,
		name: &str,
		descendants: bool,
	) -> bool {
		let mask = if name.is_empty() {
			None
		} else if let Some(mask) = self.make_mask(name, descendants) {
			Some(mask)
		} else {
			return false;
		};
		let Some(layer) = self.overlay_layer_mut(layer) else {
			return false;
		};
		layer.mask = mask;
		if layer.active() {
			self.refresh_pose();
		}
		true
	}

	pub(in crate::dora_3d) fn play_one_shot(
		&mut self,
		name: &str,
		weight: f32,
		fade_in: f32,
		fade_out: f32,
		bone: Option<&str>,
	) -> Option<f32> {
		if ![weight, fade_in, fade_out].iter().all(|v| v.is_finite()) {
			return None;
		}
		let clip = self.find_clip(Some(name))?;
		let mask = match bone.filter(|name| !name.is_empty()) {
			Some(bone) => Some(self.make_mask(bone, true)?),
			None => None,
		};
		let duration = clip.duration;
		let (fade_in, fade_out) = (fade_in.max(0.0) as f64, fade_out.max(0.0) as f64);
		let scale = if fade_in + fade_out > 0.0 {
			(duration as f64 / (fade_in + fade_out)).min(1.0)
		} else {
			1.0
		};
		self.bind_clip(&clip);
		self.mixer.shot = Some(OneShot {
			clip,
			time: 0.0,
			weight: weight.clamp(0.0, 1.0),
			fade_in: fade_in * scale,
			fade_out: fade_out * scale,
			mask,
			stopping: None,
		});
		self.refresh_pose();
		Some(duration)
	}

	pub(in crate::dora_3d) fn stop_one_shot(&mut self, fade: f32) {
		if !fade.is_finite() {
			return;
		}
		if let Some(shot) = &mut self.mixer.shot {
			if fade > 0.0 {
				shot.stop((fade as f64).min((shot.clip.duration as f64 - shot.time).max(0.0)));
			} else {
				self.mixer.shot = None;
				self.refresh_pose();
			}
		}
	}

	pub(in crate::dora_3d) fn clear_blend_space(&mut self) {
		self.mixer.space_position = 0.0;
		if self.mixer.space.take().is_some() {
			self.paused = false;
			self.reset_root_baseline();
			self.sample_base(None);
			self.refresh_pose();
		}
	}

	pub(in crate::dora_3d) fn add_blend_point(&mut self, name: &str, point: f32) -> bool {
		if !point.is_finite() {
			return false;
		}
		let Some(clip) = self.find_clip(Some(name)) else {
			return false;
		};
		self.bind_clip(&clip);
		if self.mixer.space.is_none() {
			self.playing = false;
			self.paused = false;
			self.current_clip = None;
			self.cross_fade = None;
			self.reset_root_baseline();
			let mut space = BlendSpace::default();
			space.set_position(self.mixer.space_position);
			self.mixer.space = Some(space);
		}
		self.mixer.space.as_mut().unwrap().add(point, clip);
		self.refresh_blend_space();
		true
	}

	pub(in crate::dora_3d) fn set_blend_position(&mut self, position: f32) {
		if position.is_finite() {
			self.mixer.space_position = position;
			if let Some(space) = &mut self.mixer.space {
				space.set_position(position);
				self.refresh_blend_space();
			}
		}
	}

	fn refresh_blend_space(&mut self) {
		self.pending_base_sample |= self.mixer.space.is_some();
		self.refresh_pose();
	}

	pub(super) fn bone_slot(&self, name: &str) -> Option<usize> {
		self.mixer
			.bone_slots
			.get(name)
			.copied()
			.or_else(|| self.node_slots_by_name.get(name).copied())
	}

	fn node_handle(&self, name: &str) -> Option<Dora3DHandle> {
		Some(self.initial_node_transforms[self.bone_slot(name)?].0)
	}

	pub(in crate::dora_3d) fn bone_world_transform(
		&self,
		name: &str,
	) -> Option<(Vec3, Quaternion)> {
		node3d::world_position_rotation(self.node_handle(name)?)
	}

	pub(in crate::dora_3d) fn morph_weight(&self, name: &str) -> f32 {
		let Some(&index) = self.mixer.morph_indices.get(name) else {
			return 0.0;
		};
		self.mixer
			.morph_targets
			.get(index)
			.and_then(|slots| slots.first())
			.map_or(0.0, |&(mesh, target)| {
				self.deform_instances[mesh].weights[target]
			})
	}

	pub(in crate::dora_3d) fn set_morph_weight(&mut self, name: &str, weight: f32) -> bool {
		let Some(&index) = self.mixer.morph_indices.get(name) else {
			return false;
		};
		if let Some(slot) = self
			.mixer
			.manual_weights
			.get_mut(index)
			.filter(|_| weight.is_finite())
		{
			*slot = Some(weight);
			self.refresh_pose();
			true
		} else {
			false
		}
	}

	pub(in crate::dora_3d) fn clear_morph_weights(&mut self) {
		self.mixer.manual_weights.fill(None);
		self.refresh_pose();
	}

	pub(in crate::dora_3d) fn set_root_motion(
		&mut self,
		name: &str,
		lock_xz: bool,
		lock_y: bool,
		lock_rotation: bool,
	) -> bool {
		if name.is_empty() {
			self.mixer.root_motion = None;
			self.refresh_pose();
			return true;
		}
		let Some(slot) = self.bone_slot(name) else {
			return false;
		};
		self.mixer.root_motion = Some(RootMotion {
			slot,
			lock_xz,
			lock_y,
			lock_rotation,
			previous: None,
			delta: (Vec3::ZERO, Quaternion::IDENTITY),
		});
		self.refresh_pose();
		true
	}

	pub(in crate::dora_3d) fn root_delta(&self) -> (Vec3, Quaternion) {
		self.mixer
			.root_motion
			.as_ref()
			.map_or((Vec3::ZERO, Quaternion::IDENTITY), |root| root.delta)
	}

	pub(in crate::dora_3d) fn set_look_at(
		&mut self,
		name: &str,
		target: Vec3,
		weight: f32,
		max_angle: f32,
		axis: Vec3,
	) -> bool {
		let (Some(bone), Some(axis)) = (self.node_handle(name), axis.try_normalize()) else {
			return false;
		};
		if !target.is_finite() || !weight.is_finite() || !max_angle.is_finite() {
			return false;
		}
		let value = LookAt {
			bone,
			target,
			axis,
			weight: weight.clamp(0.0, 1.0),
			max_angle: max_angle.clamp(0.0, 180.0).to_radians(),
		};
		let entries = &mut self.mixer.modifiers.look_ats;
		if let Some(entry) = entries.iter_mut().find(|look| look.bone == bone) {
			*entry = value;
		} else {
			entries.push(value);
		}
		self.refresh_pose();
		true
	}

	pub(in crate::dora_3d) fn clear_look_at(&mut self, name: &str) {
		if !name.is_empty() {
			if let Some(bone) = self.node_handle(name) {
				self.mixer
					.modifiers
					.look_ats
					.retain(|look| look.bone != bone);
			}
		} else {
			self.mixer.modifiers.look_ats.clear();
		}
		self.refresh_pose();
	}

	pub(in crate::dora_3d) fn set_ik(
		&mut self,
		name: &str,
		target: Vec3,
		pole: Vec3,
		weight: f32,
	) -> bool {
		if !target.is_finite() || !pole.is_finite() || !weight.is_finite() {
			return false;
		}
		let Some(end) = self.bone_slot(name) else {
			return false;
		};
		let Some(mid) = self.mixer.parents[end] else {
			return false;
		};
		let Some(root) = self.mixer.parents[mid] else {
			return false;
		};
		let chain = [root, mid, end].map(|slot| self.initial_node_transforms[slot].0);
		let value = TwoBoneIk {
			chain,
			target,
			pole,
			weight: weight.clamp(0.0, 1.0),
		};
		let entries = &mut self.mixer.modifiers.iks;
		if let Some(entry) = entries.iter_mut().find(|ik| ik.chain[2] == chain[2]) {
			*entry = value;
		} else {
			entries.push(value);
		}
		self.refresh_pose();
		true
	}

	pub(in crate::dora_3d) fn clear_ik(&mut self, name: &str) {
		if !name.is_empty() {
			if let Some(bone) = self.node_handle(name) {
				self.mixer.modifiers.iks.retain(|ik| ik.chain[2] != bone);
			}
		} else {
			self.mixer.modifiers.iks.clear();
		}
		self.refresh_pose();
	}

	pub(in crate::dora_3d) fn add_spring(
		&mut self,
		name: &str,
		stiffness: f32,
		damping: f32,
		gravity: Vec3,
		radius: f32,
	) -> bool {
		let Some(bone) = self.node_handle(name) else {
			return false;
		};
		if !gravity.is_finite() || ![stiffness, damping, radius].iter().all(|v| v.is_finite()) {
			return false;
		}
		let tail = node3d::children(bone).into_iter().next();
		let value = SpringBone {
			bone,
			tail,
			stiffness: stiffness.max(0.0),
			damping: damping.clamp(0.0, 1.0),
			gravity,
			radius: radius.max(0.0),
			particle: None,
		};
		let springs = &mut self.mixer.modifiers.springs;
		if let Some(spring) = springs.iter_mut().find(|spring| spring.bone == bone) {
			*spring = value;
		} else {
			springs.push(value);
		}
		self.refresh_pose();
		true
	}

	pub(in crate::dora_3d) fn add_spring_collider(
		&mut self,
		name: &str,
		offset: Vec3,
		radius: f32,
	) -> bool {
		let Some(bone) = self.node_handle(name) else {
			return false;
		};
		if !offset.is_finite() || !radius.is_finite() || radius <= 0.0 {
			return false;
		}
		self.mixer.modifiers.colliders.push(SpringCollider {
			bone,
			offset,
			radius,
		});
		self.refresh_pose();
		true
	}

	pub(in crate::dora_3d) fn clear_springs(&mut self) {
		self.mixer.modifiers.springs.clear();
		self.mixer.modifiers.colliders.clear();
		self.refresh_pose();
	}
}
