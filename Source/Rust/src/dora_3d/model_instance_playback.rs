use super::super::renderer3d;
use super::instance_mixer::count_wraps;
use super::{
	animation, apply_morph_targets, instance_registry, mesh, node3d, skinning, AnimationClipData,
	CrossFadeState, DeformInstanceData, Dora3DHandle, Marker, Mat4, ModelInstance, PlaybackEvent,
	Timeline, Vertex,
};
use std::collections::HashMap;
use std::sync::Arc;

impl ModelInstance {
	pub(super) fn new(
		handle: Dora3DHandle,
		model: Dora3DHandle,
		root: Dora3DHandle,
		nodes: Vec<Dora3DHandle>,
		node_map: HashMap<Dora3DHandle, Dora3DHandle>,
	) -> Self {
		let initial_node_transforms: Vec<_> = nodes
			.iter()
			.copied()
			.zip(node3d::local_poses(nodes.iter().copied()))
			.filter_map(|(node, pose)| {
				pose.map(|pose| {
					(
						node,
						Some(pose.position),
						Some(pose.rotation),
						Some(pose.scale),
					)
				})
			})
			.collect();
		let slots: HashMap<_, _> = initial_node_transforms
			.iter()
			.enumerate()
			.map(|(slot, update)| (update.0, slot))
			.collect();
		let node_slots = node_map
			.iter()
			.filter_map(|(&source, target)| slots.get(target).map(|&slot| (source, slot)))
			.collect();
		Self {
			handle,
			model,
			root,
			nodes,
			node_map,
			node_slots,
			sample_buffer: initial_node_transforms.clone(),
			initial_node_transforms,
			visuals: Vec::new(),
			skeletons: Vec::new(),
			animations: Vec::new(),
			material_slots: Vec::new(),
			playing: false,
			paused: false,
			timeline: Timeline::default(),
			speed: 1.0,
			current_clip: None,
			last_completed: None,
			recovery: 0.0,
			cross_fade: None,
			markers: HashMap::new(),
			fired_events: Vec::new(),
			node_slots_by_name: HashMap::new(),
			morphs_by_node_name: HashMap::new(),
			mixer: Default::default(),
			update_when_visible: false,
			pending_base_sample: false,
			pending_pose: false,
			owned_meshes: Vec::new(),
			deform_instances: Vec::new(),
			morphs_by_node: HashMap::new(),
		}
	}

	pub(super) fn find_clip(&self, name: Option<&str>) -> Option<Arc<AnimationClipData>> {
		self.animations
			.iter()
			.filter_map(|&handle| animation::clip(handle))
			.find(|clip| name.is_none_or(|name| name == clip.name))
	}

	fn play(&mut self, clip: Arc<AnimationClipData>, looping: bool, blend_time: f32) {
		let duration = if blend_time < 0.0 {
			self.recovery
		} else {
			blend_time
		};
		self.cross_fade = ((self.current_clip.is_some() || self.mixer.space.is_some())
			&& duration.is_finite()
			&& duration > 0.0)
			.then(|| {
				let live = self.base_is_visible();
				CrossFadeState {
					poses: if live {
						node3d::local_poses(self.sample_buffer.iter().map(|entry| entry.0))
					} else {
						self.sample_buffer
							.iter()
							.map(|entry| {
								Some(super::NodePose {
									position: entry.1.unwrap(),
									rotation: entry.2.unwrap(),
									scale: entry.3.unwrap(),
								})
							})
							.collect()
					},
					weights: if live {
						self.deform_instances
							.iter()
							.map(|mesh| mesh.weights.clone())
							.collect()
					} else {
						self.mixer.base_weights.clone()
					},
					elapsed: 0.0,
					duration: duration as f64,
				}
			});

		self.mixer.space = None;
		self.bind_clip(&clip);
		self.timeline.start(looping, clip.duration, self.speed);
		self.playing = true;
		self.paused = false;
		self.reset_root_baseline();
		self.current_clip = Some(clip);
		self.pending_base_sample = true;
		self.refresh_pose();
	}

	fn stop(&mut self, reset_pose: bool) {
		self.playing = false;
		self.paused = false;
		self.cross_fade = None;
		self.mixer.space = None;
		self.reset_root_baseline();
		self.pending_base_sample = false;
		self.pending_pose = false;
		if reset_pose {
			self.sample_base(None);
			self.refresh_pose();
		}
	}

	fn seek(&mut self, time: f32) {
		if !time.is_finite() {
			return;
		}
		if let Some(space) = &self.mixer.space {
			let duration = space.duration();
			self.seek_blend(if duration > 0.0 {
				time as f64 / duration
			} else {
				0.0
			});
		} else if let Some(clip) = self.current_clip.clone() {
			self.timeline.seek(time, clip.duration);
			self.cross_fade = None;
			self.reset_root_baseline();
			self.sample_base(Some(&clip));
			self.refresh_pose();
		}
	}

	fn seek_blend(&mut self, phase: f64) {
		if let Some(space) = &mut self.mixer.space {
			space.seek(phase);
			self.cross_fade = None;
			self.reset_root_baseline();
			self.sample_base(None);
			self.refresh_pose();
		}
	}

	pub(super) fn reset_root_baseline(&mut self) {
		if let Some(root) = &mut self.mixer.root_motion {
			root.reset();
		}
	}

	pub(super) fn refresh_dynamic_meshes(&mut self) {
		for morph in &mut self.deform_instances {
			morph.refresh(mesh::update_dynamic_vertices_with_bounds);
		}
	}

	pub(super) fn sample_pending_base(&mut self) {
		if std::mem::take(&mut self.pending_base_sample) {
			let clip = self.current_clip.clone();
			self.sample_base(clip.as_deref());
		}
	}

	pub(super) fn should_update_pose(&self) -> bool {
		!self.update_when_visible
			|| (node3d::is_visible_in_tree(self.root)
				&& (self.visuals.is_empty() || renderer3d::observed_instance_visibility(self.root)))
	}

	fn update(&mut self, delta: f64) -> bool {
		let had_auxiliary = self.mixer.space.is_some()
			|| self.mixer.layers.iter().any(|layer| layer.active())
			|| self.mixer.shot.is_some()
			|| self.mixer.modifiers.is_active();
		let update_pose = self.should_update_pose();
		let mut wraps = self.advance_mixer(delta);
		let primary_space = self.mixer.space.is_some();
		let track_root = self.mixer.root_motion.is_some();
		let mut changed = had_auxiliary || track_root;
		if primary_space && !self.paused {
			changed = true;
			self.advance_fade(delta);
			self.pending_base_sample = true;
		} else if !self.paused {
			if let Some(clip) = self.current_clip.clone() {
				if self.playing {
					let event_start = self.fired_events.len();
					let remaining = self.timeline.advance(
						delta,
						self.speed,
						clip.duration,
						&clip.name,
						self.markers.get(&clip.handle).map_or(&[], Vec::as_slice),
						&mut self.fired_events,
					);
					wraps[0] = if track_root && self.timeline.looping {
						count_wraps(&self.fired_events[event_start..], self.speed)
					} else {
						0
					};
					self.advance_fade(delta - remaining.unwrap_or(0.0));
					self.pending_base_sample = true;
					changed = true;
					if let Some(remaining) = remaining {
						self.fired_events
							.push(PlaybackEvent::End(clip.name.clone()));
						self.last_completed = Some(clip);
						self.playing = false;
						self.advance_fade(remaining);
					}
				} else if self.cross_fade.is_some() {
					self.advance_fade(delta);
					self.pending_base_sample = true;
					changed = true;
				}
			}
		}
		self.pending_pose |= changed;
		if update_pose {
			if std::mem::take(&mut self.pending_pose) {
				self.sample_pending_base();
				self.render_pose(delta, Some(wraps));
			} else {
				self.refresh_dynamic_meshes();
			}
		} else if track_root {
			// Root-motion deltas are consumed by gameplay each tick, even when
			// the resulting visual pose and deformed mesh are not written.
			self.advance_root_motion_without_pose(wraps);
		}
		self.needs_update()
	}

	fn advance_fade(&mut self, delta: f64) {
		if let Some(fade) = &mut self.cross_fade {
			fade.elapsed += delta;
			if fade.elapsed >= fade.duration {
				self.cross_fade = None;
			}
		}
	}
}

impl DeformInstanceData {
	pub(super) fn refresh(&mut self, upload: impl FnOnce(Dora3DHandle, &[Vertex], bool) -> bool) {
		let weights_changed = morph_weights_changed(&self.built_weights, &self.weights);
		if weights_changed {
			apply_morph_targets(
				&self.data.base_vertices,
				&self.data.targets,
				&self.weights,
				&mut self.vertices,
			);
		}
		let uploaded = if let Some(cpu) = &mut self.cpu_skin {
			let Some(world) = node3d::world_matrix(cpu.node) else {
				return;
			};
			let inverse = if world.determinant() != 0.0 {
				world.inverse()
			} else {
				Mat4::IDENTITY
			};
			let _ = animation::with_skeleton(cpu.skeleton, |skeleton| {
				node3d::world_matrices_into(&skeleton.joints, &mut cpu.joint_worlds);
				skinning::compute_joint_matrices_from_world_into(
					skeleton,
					inverse,
					&cpu.joint_worlds,
					skeleton.joints.len(),
					&mut cpu.matrices,
				);
			});
			if weights_changed || cpu.vertices.is_empty() || cpu.matrices != cpu.last_matrices {
				skinning::skin_vertices_into(
					&self.vertices,
					&self.data.cpu_influences,
					&cpu.matrices,
					&mut cpu.vertices,
				);
				let uploaded = upload(self.mesh, &cpu.vertices, false);
				if uploaded {
					std::mem::swap(&mut cpu.matrices, &mut cpu.last_matrices);
				} else {
					cpu.vertices.clear();
				}
				uploaded
			} else {
				false
			}
		} else {
			weights_changed && upload(self.mesh, &self.vertices, false)
		};
		if uploaded {
			self.built_weights.clone_from(&self.weights);
		} else if weights_changed {
			// Keep the scratch vertices and the last uploaded weights in sync on failure.
			apply_morph_targets(
				&self.data.base_vertices,
				&self.data.targets,
				&self.built_weights,
				&mut self.vertices,
			);
		}
	}
}

fn morph_weights_changed(previous: &[f32], current: &[f32]) -> bool {
	previous.len() != current.len()
		|| previous
			.iter()
			.zip(current)
			.any(|(old, new)| (old - new).abs() > 1.0e-5)
}

pub(super) fn edit_instance<R>(
	handle: Dora3DHandle,
	edit: impl FnOnce(&mut ModelInstance) -> R,
) -> Option<R> {
	instance_registry()
		.lock()
		.unwrap()
		.get_mut(&handle)
		.map(edit)
}

pub(super) fn read_instance<R>(
	handle: Dora3DHandle,
	read: impl FnOnce(&ModelInstance) -> R,
) -> Option<R> {
	instance_registry().lock().unwrap().get(&handle).map(read)
}

pub fn play_instance(
	handle: Dora3DHandle,
	name: Option<&str>,
	looping: bool,
	blend_time: f32,
) -> Option<f32> {
	edit_instance(handle, |instance| {
		let clip = instance.find_clip(name.filter(|name| !name.is_empty()))?;
		let duration = clip.duration;
		instance.play(clip, looping, blend_time);
		Some(duration)
	})?
}

pub fn stop_instance(handle: Dora3DHandle, reset_pose: bool) -> bool {
	edit_instance(handle, |instance| instance.stop(reset_pose)).is_some()
}

pub fn pause_instance(handle: Dora3DHandle) -> bool {
	edit_instance(handle, |instance| {
		instance.paused = instance.playing || instance.mixer.space.is_some()
	})
	.is_some()
}

pub fn resume_instance(handle: Dora3DHandle) -> bool {
	edit_instance(handle, |instance| instance.paused = false).is_some()
}

pub fn is_paused_instance(handle: Dora3DHandle) -> bool {
	read_instance(handle, |instance| instance.paused).unwrap_or(false)
}

pub fn is_playing_instance(handle: Dora3DHandle) -> bool {
	read_instance(handle, |instance| {
		instance.playing || instance.mixer.space.is_some()
	})
	.unwrap_or(false)
}

pub fn set_speed_instance(handle: Dora3DHandle, speed: f32) -> bool {
	speed.is_finite() && edit_instance(handle, |instance| instance.speed = speed).is_some()
}

pub fn get_speed_instance(handle: Dora3DHandle) -> f32 {
	read_instance(handle, |instance| instance.speed).unwrap_or(1.0)
}

pub fn get_elapsed_instance(handle: Dora3DHandle) -> f32 {
	read_instance(handle, |instance| {
		instance.mixer.space.as_ref().map_or_else(
			|| instance.timeline.elapsed(),
			|space| (space.phase() * space.duration()) as f32,
		)
	})
	.unwrap_or(0.0)
}

pub fn get_duration_instance(handle: Dora3DHandle) -> f32 {
	read_instance(handle, |instance| {
		if let Some(space) = &instance.mixer.space {
			space.duration().min(f32::MAX as f64) as f32
		} else {
			instance
				.current_clip
				.as_ref()
				.map_or(0.0, |clip| clip.duration)
		}
	})
	.unwrap_or(0.0)
}

pub fn get_animation_duration_instance(handle: Dora3DHandle, name: &str) -> f32 {
	read_instance(handle, |instance| {
		instance
			.find_clip(Some(name))
			.map_or(0.0, |clip| clip.duration)
	})
	.unwrap_or(0.0)
}

pub fn set_elapsed_instance(handle: Dora3DHandle, time: f32) {
	edit_instance(handle, |instance| instance.seek(time));
}

pub fn recovery_instance(handle: Dora3DHandle) -> f32 {
	read_instance(handle, |instance| instance.recovery).unwrap_or(0.0)
}

pub fn set_recovery_instance(handle: Dora3DHandle, recovery: f32) {
	if recovery.is_finite() {
		edit_instance(handle, |instance| instance.recovery = recovery.max(0.0));
	}
}

pub fn playback_clip_instance(
	handle: Dora3DHandle,
	last_completed: bool,
) -> Option<Arc<AnimationClipData>> {
	read_instance(handle, |instance| {
		if last_completed {
			&instance.last_completed
		} else {
			&instance.current_clip
		}
		.clone()
	})
	.flatten()
}

pub fn add_animation_event_instance(
	handle: Dora3DHandle,
	name: &str,
	time: f32,
	event: &str,
) -> bool {
	edit_instance(handle, |instance| {
		let Some(clip) = instance.find_clip(Some(name)) else {
			return false;
		};
		if !time.is_finite() || !(0.0..=clip.duration).contains(&time) {
			return false;
		}
		let markers = instance.markers.entry(clip.handle).or_default();
		let slot = markers.partition_point(|marker| marker.time <= time);
		markers.insert(
			slot,
			Marker {
				time,
				name: event.to_owned(),
			},
		);
		true
	})
	.unwrap_or(false)
}

pub fn clear_animation_events_instance(handle: Dora3DHandle, name: &str) {
	edit_instance(handle, |instance| {
		if let Some(clip) = instance.find_clip(Some(name)) {
			instance.markers.remove(&clip.handle);
		}
	});
}

pub fn drain_events_instance(handle: Dora3DHandle) -> Vec<PlaybackEvent> {
	edit_instance(handle, |instance| {
		std::mem::take(&mut instance.fired_events)
	})
	.unwrap_or_default()
}

pub fn update_instance(handle: Dora3DHandle, delta_time: f32) -> bool {
	let delta = if delta_time.is_finite() {
		delta_time.max(0.0) as f64
	} else {
		0.0
	};
	edit_instance(handle, |instance| instance.update(delta)).unwrap_or(false)
}

pub fn set_update_when_visible(handle: Dora3DHandle, when_visible: bool) {
	edit_instance(handle, |instance| {
		instance.update_when_visible = when_visible;
		renderer3d::track_instance_visibility(instance.root, &instance.visuals, when_visible);
	});
}

pub fn update_when_visible(handle: Dora3DHandle) -> bool {
	read_instance(handle, |instance| instance.update_when_visible).unwrap_or(false)
}
