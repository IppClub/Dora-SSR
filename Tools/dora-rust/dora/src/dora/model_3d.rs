/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn model3d_type() -> i32;
	fn model3d_set_update_when_visible(slf: i64, val: i32);
	fn model3d_is_update_when_visible(slf: i64) -> i32;
	fn model3d_set_speed(slf: i64, val: f32);
	fn model3d_get_speed(slf: i64) -> f32;
	fn model3d_get_duration(slf: i64) -> f32;
	fn model3d_set_elapsed(slf: i64, val: f32);
	fn model3d_get_elapsed(slf: i64) -> f32;
	fn model3d_set_recovery(slf: i64, val: f32);
	fn model3d_get_recovery(slf: i64) -> f32;
	fn model3d_get_current(slf: i64) -> i64;
	fn model3d_get_last_completed(slf: i64) -> i64;
	fn model3d_is_playing(slf: i64) -> i32;
	fn model3d_is_paused(slf: i64) -> i32;
	fn model3d_get_animation_count(slf: i64) -> i32;
	fn model3d_get_material_count(slf: i64) -> i32;
	fn model3d_get_animation_name(slf: i64, index: i32) -> i64;
	fn model3d_get_animation_duration(slf: i64, name: i64) -> f32;
	fn model3d_has_node(slf: i64, name: i64) -> i32;
	fn model3d_attach_to_node(slf: i64, name: i64, child: i64) -> i32;
	fn model3d_get_local_bounds_min(slf: i64) -> i64;
	fn model3d_get_local_bounds_max(slf: i64) -> i64;
	fn model3d_get_world_bounds_min(slf: i64) -> i64;
	fn model3d_get_world_bounds_max(slf: i64) -> i64;
	fn model3d_get_material(slf: i64, index: i32) -> i64;
	fn model3d_play(slf: i64, name: i64, looped: i32, blend_time: f32) -> f32;
	fn model3d_stop(slf: i64, reset_pose: i32);
	fn model3d_pause(slf: i64);
	fn model3d_resume(slf: i64);
	fn model3d_add_animation_event(slf: i64, clip_name: i64, time: f32, event_name: i64) -> i32;
	fn model3d_clear_animation_events(slf: i64, clip_name: i64);
	fn model3d_on_animation_end(slf: i64, func0: i32, stack0: i64);
	fn model3d_on_animation_loop(slf: i64, func0: i32, stack0: i64);
	fn model3d_on_animation_event(slf: i64, func0: i32, stack0: i64);
	fn model3d_load_animations(slf: i64, path: i64) -> i32;
	fn model3d_play_layer(slf: i64, layer: i32, name: i64, looped: i32, blend_time: f32) -> f32;
	fn model3d_stop_layer(slf: i64, layer: i32, blend_time: f32);
	fn model3d_set_layer_weight(slf: i64, layer: i32, weight: f32);
	fn model3d_set_layer_additive(slf: i64, layer: i32, additive: i32);
	fn model3d_set_layer_mask(slf: i64, layer: i32, bone_name: i64, include_children: i32) -> i32;
	fn model3d_play_one_shot(slf: i64, name: i64, weight: f32, fade_in: f32, fade_out: f32, mask_bone: i64) -> f32;
	fn model3d_stop_one_shot(slf: i64, fade_out: f32);
	fn model3d_clear_blend_space1_d(slf: i64);
	fn model3d_add_blend_space1_d_point(slf: i64, clip_name: i64, position: f32) -> i32;
	fn model3d_set_blend_space1_d_position(slf: i64, position: f32);
	fn model3d_get_bone_world_position(slf: i64, name: i64) -> i64;
	fn model3d_get_bone_world_angles(slf: i64, name: i64) -> i64;
	fn model3d_get_morph_weight(slf: i64, name: i64) -> f32;
	fn model3d_set_morph_weight(slf: i64, name: i64, weight: f32) -> i32;
	fn model3d_clear_morph_weights(slf: i64);
	fn model3d_set_root_motion_bone(slf: i64, bone_name: i64, lock_x_z: i32, lock_y: i32, lock_rotation: i32) -> i32;
	fn model3d_get_root_motion_delta_position(slf: i64) -> i64;
	fn model3d_get_root_motion_delta_angles(slf: i64) -> i64;
	fn model3d_set_look_at(slf: i64, bone_name: i64, target_world_pos: i64, weight: f32, max_angle_deg: f32, forward_axis: i64) -> i32;
	fn model3d_clear_look_at(slf: i64, bone_name: i64);
	fn model3d_set_two_bone_i_k(slf: i64, end_bone_name: i64, target_world_pos: i64, pole_world_pos: i64, weight: f32) -> i32;
	fn model3d_clear_two_bone_i_k(slf: i64, end_bone_name: i64);
	fn model3d_add_spring_bone(slf: i64, bone_name: i64, stiffness: f32, damping: f32, gravity: i64, radius: f32) -> i32;
	fn model3d_add_spring_collider(slf: i64, bone_name: i64, offset: i64, radius: f32) -> i32;
	fn model3d_clear_spring_bones(slf: i64);
	fn model3d_new(path: i64) -> i64;
}
use crate::dora::IObject;
use crate::dora::INode3D;
impl INode3D for Model3D { }
/// A 3D model node loaded from a glTF/GLB file.
pub struct Model3D { raw: i64 }
crate::dora_object!(Model3D);
impl Model3D {
	pub(crate) fn type_info() -> (i32, fn(i64) -> Option<Box<dyn IObject>>) {
		(unsafe { model3d_type() }, |raw: i64| -> Option<Box<dyn IObject>> {
			match raw {
				0 => None,
				_ => Some(Box::new(Model3D { raw: raw }))
			}
		})
	}
	/// Sets Skips automatic pose and mesh updates when not visible, without stopping playback or events. Default false.
	pub fn set_update_when_visible(&mut self, val: bool) {
		unsafe { model3d_set_update_when_visible(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Skips automatic pose and mesh updates when not visible, without stopping playback or events. Default false.
	pub fn is_update_when_visible(&self) -> bool {
		return unsafe { model3d_is_update_when_visible(self.raw()) != 0 };
	}
	/// Sets Playback speed multiplier.
	pub fn set_speed(&mut self, val: f32) {
		unsafe { model3d_set_speed(self.raw(), val) };
	}
	/// Gets Playback speed multiplier.
	pub fn get_speed(&self) -> f32 {
		return unsafe { model3d_get_speed(self.raw()) };
	}
	/// Gets Duration of the current clip in seconds.
	pub fn get_duration(&self) -> f32 {
		return unsafe { model3d_get_duration(self.raw()) };
	}
	/// Sets Playback time in seconds. Assigning a value seeks to that time.
	pub fn set_elapsed(&mut self, val: f32) {
		unsafe { model3d_set_elapsed(self.raw(), val) };
	}
	/// Gets Playback time in seconds. Assigning a value seeks to that time.
	pub fn get_elapsed(&self) -> f32 {
		return unsafe { model3d_get_elapsed(self.raw()) };
	}
	/// Sets Default transition duration in seconds.
	pub fn set_recovery(&mut self, val: f32) {
		unsafe { model3d_set_recovery(self.raw(), val) };
	}
	/// Gets Default transition duration in seconds.
	pub fn get_recovery(&self) -> f32 {
		return unsafe { model3d_get_recovery(self.raw()) };
	}
	/// Gets Name of the current animation, or an empty string.
	pub fn get_current(&self) -> String {
		return unsafe { crate::dora::to_string(model3d_get_current(self.raw())) };
	}
	/// Gets Name of the last animation to finish, or an empty string.
	pub fn get_last_completed(&self) -> String {
		return unsafe { crate::dora::to_string(model3d_get_last_completed(self.raw())) };
	}
	/// Gets Whether an animation is playing.
	pub fn is_playing(&self) -> bool {
		return unsafe { model3d_is_playing(self.raw()) != 0 };
	}
	/// Gets Whether animation playback is paused.
	pub fn is_paused(&self) -> bool {
		return unsafe { model3d_is_paused(self.raw()) != 0 };
	}
	/// Gets Number of animation clips.
	pub fn get_animation_count(&self) -> i32 {
		return unsafe { model3d_get_animation_count(self.raw()) };
	}
	/// Gets Number of per-instance material slots.
	pub fn get_material_count(&self) -> i32 {
		return unsafe { model3d_get_material_count(self.raw()) };
	}
	/// Gets a clip name by zero-based index, or an empty string.
	pub fn get_animation_name(&mut self, index: i32) -> String {
		unsafe { return crate::dora::to_string(model3d_get_animation_name(self.raw(), index)); }
	}
	/// Gets the named clip duration in seconds, or zero if missing.
	pub fn get_animation_duration(&mut self, name: &str) -> f32 {
		unsafe { return model3d_get_animation_duration(self.raw(), crate::dora::from_string(name)); }
	}
	/// Checks whether an imported glTF node exists.
	pub fn has_node(&mut self, name: &str) -> bool {
		unsafe { return model3d_has_node(self.raw(), crate::dora::from_string(name)) != 0; }
	}
	/// Attaches a user-owned Node3D below an imported node.
	pub fn attach_to_node(&mut self, name: &str, child: &dyn crate::dora::INode3D) -> bool {
		unsafe { return model3d_attach_to_node(self.raw(), crate::dora::from_string(name), child.raw()) != 0; }
	}
	/// Gets the minimum corner of the model-space bounds.
	pub fn get_local_bounds_min(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_local_bounds_min(self.raw())); }
	}
	/// Gets the maximum corner of the model-space bounds.
	pub fn get_local_bounds_max(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_local_bounds_max(self.raw())); }
	}
	/// Gets the minimum corner of the world-space bounds.
	pub fn get_world_bounds_min(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_world_bounds_min(self.raw())); }
	}
	/// Gets the maximum corner of the world-space bounds.
	pub fn get_world_bounds_max(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_world_bounds_max(self.raw())); }
	}
	/// Gets a per-instance material by zero-based index.
	pub fn get_material(&mut self, index: i32) -> Option<crate::dora::Material3D> {
		unsafe { return crate::dora::Material3D::from(model3d_get_material(self.raw(), index)); }
	}
	/// Plays a clip by name, or the default clip for an empty name. A negative blend time uses recovery. Returns the duration or zero on failure.
	pub fn play(&mut self, name: &str, looped: bool, blend_time: f32) -> f32 {
		unsafe { return model3d_play(self.raw(), crate::dora::from_string(name), if looped { 1 } else { 0 }, blend_time); }
	}
	/// Stops playback. Pass true to restore the rest pose.
	pub fn stop(&mut self, reset_pose: bool) {
		unsafe { model3d_stop(self.raw(), if reset_pose { 1 } else { 0 }); }
	}
	/// Pauses animation playback.
	pub fn pause(&mut self) {
		unsafe { model3d_pause(self.raw()); }
	}
	/// Resumes animation playback.
	pub fn resume(&mut self) {
		unsafe { model3d_resume(self.raw()); }
	}
	/// Adds a named marker at a time in seconds within a clip.
	pub fn add_animation_event(&mut self, clip_name: &str, time: f32, event_name: &str) -> bool {
		unsafe { return model3d_add_animation_event(self.raw(), crate::dora::from_string(clip_name), time, crate::dora::from_string(event_name)) != 0; }
	}
	/// Clears all markers on the given clip.
	pub fn clear_animation_events(&mut self, clip_name: &str) {
		unsafe { model3d_clear_animation_events(self.raw(), crate::dora::from_string(clip_name)); }
	}
	/// Sets the completion callback, which receives the clip name.
	pub fn on_animation_end(&mut self, mut handler: Box<dyn FnMut(&str)>) {
		let mut stack0 = crate::dora::CallStack::new();
		let stack_raw0 = stack0.raw();
		let func_id0 = crate::dora::push_function(Box::new(move || {
			handler(stack0.pop_str().unwrap().as_str())
		}));
		unsafe { model3d_on_animation_end(self.raw(), func_id0, stack_raw0); }
	}
	/// Sets the loop callback, which receives the clip name.
	pub fn on_animation_loop(&mut self, mut handler: Box<dyn FnMut(&str)>) {
		let mut stack0 = crate::dora::CallStack::new();
		let stack_raw0 = stack0.raw();
		let func_id0 = crate::dora::push_function(Box::new(move || {
			handler(stack0.pop_str().unwrap().as_str())
		}));
		unsafe { model3d_on_animation_loop(self.raw(), func_id0, stack_raw0); }
	}
	/// Sets the marker callback, which receives the clip name followed by the event name.
	pub fn on_animation_event(&mut self, mut handler: Box<dyn FnMut(&str, &str)>) {
		let mut stack0 = crate::dora::CallStack::new();
		let stack_raw0 = stack0.raw();
		let func_id0 = crate::dora::push_function(Box::new(move || {
			handler(stack0.pop_str().unwrap().as_str(), stack0.pop_str().unwrap().as_str())
		}));
		unsafe { model3d_on_animation_event(self.raw(), func_id0, stack_raw0); }
	}
	/// Imports compatible clips from another glTF/GLB file and automatically retargets their rest poses.
	pub fn load_animations(&mut self, path: &str) -> i32 {
		unsafe { return model3d_load_animations(self.raw(), crate::dora::from_string(path)); }
	}
	/// Plays a clip on overlay layer 1–8 and returns its duration in seconds, or zero on failure.
	pub fn play_layer(&mut self, layer: i32, name: &str, looped: bool, blend_time: f32) -> f32 {
		unsafe { return model3d_play_layer(self.raw(), layer, crate::dora::from_string(name), if looped { 1 } else { 0 }, blend_time); }
	}
	/// Stops an overlay layer, optionally fading out over the given time in seconds.
	pub fn stop_layer(&mut self, layer: i32, blend_time: f32) {
		unsafe { model3d_stop_layer(self.raw(), layer, blend_time); }
	}
	/// Sets the blend weight of an overlay layer.
	pub fn set_layer_weight(&mut self, layer: i32, weight: f32) {
		unsafe { model3d_set_layer_weight(self.raw(), layer, weight); }
	}
	/// Sets whether an overlay layer blends additively.
	pub fn set_layer_additive(&mut self, layer: i32, additive: bool) {
		unsafe { model3d_set_layer_additive(self.raw(), layer, if additive { 1 } else { 0 }); }
	}
	/// Restricts an overlay layer to a named bone and optionally its descendants. Pass an empty name to clear the mask.
	pub fn set_layer_mask(&mut self, layer: i32, bone_name: &str, include_children: bool) -> bool {
		unsafe { return model3d_set_layer_mask(self.raw(), layer, crate::dora::from_string(bone_name), if include_children { 1 } else { 0 }) != 0; }
	}
	/// Plays a one-shot overlay, optionally limited to a bone and its descendants. Fade times are in seconds. Returns the duration, or zero on failure.
	pub fn play_one_shot(&mut self, name: &str, weight: f32, fade_in: f32, fade_out: f32, mask_bone: &str) -> f32 {
		unsafe { return model3d_play_one_shot(self.raw(), crate::dora::from_string(name), weight, fade_in, fade_out, crate::dora::from_string(mask_bone)); }
	}
	/// Stops the one-shot overlay with a fade time in seconds.
	pub fn stop_one_shot(&mut self, fade_out: f32) {
		unsafe { model3d_stop_one_shot(self.raw(), fade_out); }
	}
	/// Clears the base locomotion blend space.
	pub fn clear_blend_space1_d(&mut self) {
		unsafe { model3d_clear_blend_space1_d(self.raw()); }
	}
	/// Adds a clip at a point in the base 1D blend space. Samples share a normalized phase.
	pub fn add_blend_space1_d_point(&mut self, clip_name: &str, position: f32) -> bool {
		unsafe { return model3d_add_blend_space1_d_point(self.raw(), crate::dora::from_string(clip_name), position) != 0; }
	}
	/// Sets the sample position in the base 1D blend space.
	pub fn set_blend_space1_d_position(&mut self, position: f32) {
		unsafe { model3d_set_blend_space1_d_position(self.raw(), position); }
	}
	/// Gets the bone position in world space, or zero if missing.
	pub fn get_bone_world_position(&mut self, name: &str) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_bone_world_position(self.raw(), crate::dora::from_string(name))); }
	}
	/// Gets the bone’s world XYZ Euler angles in degrees, or zero if missing.
	pub fn get_bone_world_angles(&mut self, name: &str) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_bone_world_angles(self.raw(), crate::dora::from_string(name))); }
	}
	/// Gets the weight of a named morph target, or zero if missing.
	pub fn get_morph_weight(&mut self, name: &str) -> f32 {
		unsafe { return model3d_get_morph_weight(self.raw(), crate::dora::from_string(name)); }
	}
	/// Overrides a named morph target’s weight. Returns false if missing.
	pub fn set_morph_weight(&mut self, name: &str, weight: f32) -> bool {
		unsafe { return model3d_set_morph_weight(self.raw(), crate::dora::from_string(name), weight) != 0; }
	}
	/// Clears all morph weight overrides.
	pub fn clear_morph_weights(&mut self) {
		unsafe { model3d_clear_morph_weights(self.raw()); }
	}
	/// Extracts root motion from a bone. Locked channels are removed from its animated pose. Pass an empty name to disable extraction.
	pub fn set_root_motion_bone(&mut self, bone_name: &str, lock_x_z: bool, lock_y: bool, lock_rotation: bool) -> bool {
		unsafe { return model3d_set_root_motion_bone(self.raw(), crate::dora::from_string(bone_name), if lock_x_z { 1 } else { 0 }, if lock_y { 1 } else { 0 }, if lock_rotation { 1 } else { 0 }) != 0; }
	}
	/// Gets the last root motion translation delta in the configured bone’s parent space.
	pub fn get_root_motion_delta_position(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_root_motion_delta_position(self.raw())); }
	}
	/// Gets the last root motion rotation delta as XYZ Euler angles in degrees in the configured bone’s parent space.
	pub fn get_root_motion_delta_angles(&mut self) -> crate::dora::Vec3 {
		unsafe { return crate::dora::Vec3::from(model3d_get_root_motion_delta_angles(self.raw())); }
	}
	/// Aims a bone’s local forward axis at a world-space target, with a maximum turn in degrees.
	pub fn set_look_at(&mut self, bone_name: &str, target_world_pos: &crate::dora::Vec3, weight: f32, max_angle_deg: f32, forward_axis: &crate::dora::Vec3) -> bool {
		unsafe { return model3d_set_look_at(self.raw(), crate::dora::from_string(bone_name), target_world_pos.raw(), weight, max_angle_deg, forward_axis.raw()) != 0; }
	}
	/// Clears the look-at modifier on one bone, or all look-at modifiers for an empty name.
	pub fn clear_look_at(&mut self, bone_name: &str) {
		unsafe { model3d_clear_look_at(self.raw(), crate::dora::from_string(bone_name)); }
	}
	/// Solves a two-bone chain toward a target with a pole position, both in world space.
	pub fn set_two_bone_i_k(&mut self, end_bone_name: &str, target_world_pos: &crate::dora::Vec3, pole_world_pos: &crate::dora::Vec3, weight: f32) -> bool {
		unsafe { return model3d_set_two_bone_i_k(self.raw(), crate::dora::from_string(end_bone_name), target_world_pos.raw(), pole_world_pos.raw(), weight) != 0; }
	}
	/// Clears the IK modifier on one end bone, or all two-bone IK modifiers for an empty name.
	pub fn clear_two_bone_i_k(&mut self, end_bone_name: &str) {
		unsafe { model3d_clear_two_bone_i_k(self.raw(), crate::dora::from_string(end_bone_name)); }
	}
	/// Adds spring simulation to a bone. Gravity is in world space.
	pub fn add_spring_bone(&mut self, bone_name: &str, stiffness: f32, damping: f32, gravity: &crate::dora::Vec3, radius: f32) -> bool {
		unsafe { return model3d_add_spring_bone(self.raw(), crate::dora::from_string(bone_name), stiffness, damping, gravity.raw(), radius) != 0; }
	}
	/// Adds a spherical spring collider attached to a bone with a local offset.
	pub fn add_spring_collider(&mut self, bone_name: &str, offset: &crate::dora::Vec3, radius: f32) -> bool {
		unsafe { return model3d_add_spring_collider(self.raw(), crate::dora::from_string(bone_name), offset.raw(), radius) != 0; }
	}
	/// Clears all spring bones and spring colliders.
	pub fn clear_spring_bones(&mut self) {
		unsafe { model3d_clear_spring_bones(self.raw()); }
	}
	/// Creates a model from a glTF/GLB file.
	pub fn new(path: &str) -> Option<Model3D> {
		unsafe { return Model3D::from(model3d_new(crate::dora::from_string(path))); }
	}
}