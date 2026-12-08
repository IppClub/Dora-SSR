/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
using namespace Dora;
DORA_EXPORT int32_t model3d_type() {
	return DoraType<Model3D>();
}
DORA_EXPORT void model3d_set_update_when_visible(int64_t self, int32_t val) {
	r_cast<Model3D*>(self)->setUpdateWhenVisible(val != 0);
}
DORA_EXPORT int32_t model3d_is_update_when_visible(int64_t self) {
	return r_cast<Model3D*>(self)->isUpdateWhenVisible() ? 1 : 0;
}
DORA_EXPORT void model3d_set_speed(int64_t self, float val) {
	r_cast<Model3D*>(self)->setSpeed(val);
}
DORA_EXPORT float model3d_get_speed(int64_t self) {
	return r_cast<Model3D*>(self)->getSpeed();
}
DORA_EXPORT float model3d_get_duration(int64_t self) {
	return r_cast<Model3D*>(self)->getDuration();
}
DORA_EXPORT void model3d_set_elapsed(int64_t self, float val) {
	r_cast<Model3D*>(self)->setElapsed(val);
}
DORA_EXPORT float model3d_get_elapsed(int64_t self) {
	return r_cast<Model3D*>(self)->getElapsed();
}
DORA_EXPORT void model3d_set_recovery(int64_t self, float val) {
	r_cast<Model3D*>(self)->setRecovery(val);
}
DORA_EXPORT float model3d_get_recovery(int64_t self) {
	return r_cast<Model3D*>(self)->getRecovery();
}
DORA_EXPORT int64_t model3d_get_current(int64_t self) {
	return Str_Retain(r_cast<Model3D*>(self)->getCurrent());
}
DORA_EXPORT int64_t model3d_get_last_completed(int64_t self) {
	return Str_Retain(r_cast<Model3D*>(self)->getLastCompleted());
}
DORA_EXPORT int32_t model3d_is_playing(int64_t self) {
	return r_cast<Model3D*>(self)->isPlaying() ? 1 : 0;
}
DORA_EXPORT int32_t model3d_is_paused(int64_t self) {
	return r_cast<Model3D*>(self)->isPaused() ? 1 : 0;
}
DORA_EXPORT int32_t model3d_get_animation_count(int64_t self) {
	return s_cast<int32_t>(r_cast<Model3D*>(self)->getAnimationCount());
}
DORA_EXPORT int32_t model3d_get_material_count(int64_t self) {
	return s_cast<int32_t>(r_cast<Model3D*>(self)->getMaterialCount());
}
DORA_EXPORT int64_t model3d_get_animation_name(int64_t self, int32_t index) {
	return Str_Retain(r_cast<Model3D*>(self)->getAnimationName(s_cast<uint32_t>(index)));
}
DORA_EXPORT float model3d_get_animation_duration(int64_t self, int64_t name) {
	return r_cast<Model3D*>(self)->getAnimationDuration(*Str_From(name));
}
DORA_EXPORT int32_t model3d_has_node(int64_t self, int64_t name) {
	return r_cast<Model3D*>(self)->hasNode(*Str_From(name)) ? 1 : 0;
}
DORA_EXPORT int32_t model3d_attach_to_node(int64_t self, int64_t name, int64_t child) {
	return r_cast<Model3D*>(self)->attachToNode(*Str_From(name), r_cast<Node3D*>(child)) ? 1 : 0;
}
DORA_EXPORT int64_t model3d_get_local_bounds_min(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getLocalBoundsMin());
}
DORA_EXPORT int64_t model3d_get_local_bounds_max(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getLocalBoundsMax());
}
DORA_EXPORT int64_t model3d_get_world_bounds_min(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getWorldBoundsMin());
}
DORA_EXPORT int64_t model3d_get_world_bounds_max(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getWorldBoundsMax());
}
DORA_EXPORT int64_t model3d_get_material(int64_t self, int32_t index) {
	return Object_From(r_cast<Model3D*>(self)->getMaterial(s_cast<uint32_t>(index)));
}
DORA_EXPORT float model3d_play(int64_t self, int64_t name, int32_t looped, float blend_time) {
	return r_cast<Model3D*>(self)->play(*Str_From(name), looped != 0, blend_time);
}
DORA_EXPORT void model3d_stop(int64_t self, int32_t reset_pose) {
	r_cast<Model3D*>(self)->stop(reset_pose != 0);
}
DORA_EXPORT void model3d_pause(int64_t self) {
	r_cast<Model3D*>(self)->pause();
}
DORA_EXPORT void model3d_resume(int64_t self) {
	r_cast<Model3D*>(self)->resume();
}
DORA_EXPORT int32_t model3d_add_animation_event(int64_t self, int64_t clip_name, float time, int64_t event_name) {
	return r_cast<Model3D*>(self)->addAnimationEvent(*Str_From(clip_name), time, *Str_From(event_name)) ? 1 : 0;
}
DORA_EXPORT void model3d_clear_animation_events(int64_t self, int64_t clip_name) {
	r_cast<Model3D*>(self)->clearAnimationEvents(*Str_From(clip_name));
}
DORA_EXPORT void model3d_on_animation_end(int64_t self, int32_t func0, int64_t stack0) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	auto args0 = r_cast<CallStack*>(stack0);
	r_cast<Model3D*>(self)->onAnimationEnd([func0, args0, deref0](String clipName) {
		args0->clear();
		args0->push(clipName);
		SharedWasmRuntime.invoke(func0);
	});
}
DORA_EXPORT void model3d_on_animation_loop(int64_t self, int32_t func0, int64_t stack0) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	auto args0 = r_cast<CallStack*>(stack0);
	r_cast<Model3D*>(self)->onAnimationLoop([func0, args0, deref0](String clipName) {
		args0->clear();
		args0->push(clipName);
		SharedWasmRuntime.invoke(func0);
	});
}
DORA_EXPORT void model3d_on_animation_event(int64_t self, int32_t func0, int64_t stack0) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	auto args0 = r_cast<CallStack*>(stack0);
	r_cast<Model3D*>(self)->onAnimationEvent([func0, args0, deref0](String clipName, String eventName) {
		args0->clear();
		args0->push(clipName);
		args0->push(eventName);
		SharedWasmRuntime.invoke(func0);
	});
}
DORA_EXPORT int32_t model3d_load_animations(int64_t self, int64_t path) {
	return s_cast<int32_t>(r_cast<Model3D*>(self)->loadAnimations(*Str_From(path)));
}
DORA_EXPORT float model3d_play_layer(int64_t self, int32_t layer, int64_t name, int32_t looped, float blend_time) {
	return r_cast<Model3D*>(self)->playLayer(s_cast<uint32_t>(layer), *Str_From(name), looped != 0, blend_time);
}
DORA_EXPORT void model3d_stop_layer(int64_t self, int32_t layer, float blend_time) {
	r_cast<Model3D*>(self)->stopLayer(s_cast<uint32_t>(layer), blend_time);
}
DORA_EXPORT void model3d_set_layer_weight(int64_t self, int32_t layer, float weight) {
	r_cast<Model3D*>(self)->setLayerWeight(s_cast<uint32_t>(layer), weight);
}
DORA_EXPORT void model3d_set_layer_additive(int64_t self, int32_t layer, int32_t additive) {
	r_cast<Model3D*>(self)->setLayerAdditive(s_cast<uint32_t>(layer), additive != 0);
}
DORA_EXPORT int32_t model3d_set_layer_mask(int64_t self, int32_t layer, int64_t bone_name, int32_t include_children) {
	return r_cast<Model3D*>(self)->setLayerMask(s_cast<uint32_t>(layer), *Str_From(bone_name), include_children != 0) ? 1 : 0;
}
DORA_EXPORT float model3d_play_one_shot(int64_t self, int64_t name, float weight, float fade_in, float fade_out, int64_t mask_bone) {
	return r_cast<Model3D*>(self)->playOneShot(*Str_From(name), weight, fade_in, fade_out, *Str_From(mask_bone));
}
DORA_EXPORT void model3d_stop_one_shot(int64_t self, float fade_out) {
	r_cast<Model3D*>(self)->stopOneShot(fade_out);
}
DORA_EXPORT void model3d_clear_blend_space1_d(int64_t self) {
	r_cast<Model3D*>(self)->clearBlendSpace1D();
}
DORA_EXPORT int32_t model3d_add_blend_space1_d_point(int64_t self, int64_t clip_name, float position) {
	return r_cast<Model3D*>(self)->addBlendSpace1DPoint(*Str_From(clip_name), position) ? 1 : 0;
}
DORA_EXPORT void model3d_set_blend_space1_d_position(int64_t self, float position) {
	r_cast<Model3D*>(self)->setBlendSpace1DPosition(position);
}
DORA_EXPORT int64_t model3d_get_bone_world_position(int64_t self, int64_t name) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getBoneWorldPosition(*Str_From(name)));
}
DORA_EXPORT int64_t model3d_get_bone_world_angles(int64_t self, int64_t name) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getBoneWorldAngles(*Str_From(name)));
}
DORA_EXPORT float model3d_get_morph_weight(int64_t self, int64_t name) {
	return r_cast<Model3D*>(self)->getMorphWeight(*Str_From(name));
}
DORA_EXPORT int32_t model3d_set_morph_weight(int64_t self, int64_t name, float weight) {
	return r_cast<Model3D*>(self)->setMorphWeight(*Str_From(name), weight) ? 1 : 0;
}
DORA_EXPORT void model3d_clear_morph_weights(int64_t self) {
	r_cast<Model3D*>(self)->clearMorphWeights();
}
DORA_EXPORT int32_t model3d_set_root_motion_bone(int64_t self, int64_t bone_name, int32_t lock_x_z, int32_t lock_y, int32_t lock_rotation) {
	return r_cast<Model3D*>(self)->setRootMotionBone(*Str_From(bone_name), lock_x_z != 0, lock_y != 0, lock_rotation != 0) ? 1 : 0;
}
DORA_EXPORT int64_t model3d_get_root_motion_delta_position(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getRootMotionDeltaPosition());
}
DORA_EXPORT int64_t model3d_get_root_motion_delta_angles(int64_t self) {
	return Vec3_Retain(r_cast<Model3D*>(self)->getRootMotionDeltaAngles());
}
DORA_EXPORT int32_t model3d_set_look_at(int64_t self, int64_t bone_name, int64_t target_world_pos, float weight, float max_angle_deg, int64_t forward_axis) {
	return r_cast<Model3D*>(self)->setLookAt(*Str_From(bone_name), Vec3_From(target_world_pos), weight, max_angle_deg, Vec3_From(forward_axis)) ? 1 : 0;
}
DORA_EXPORT void model3d_clear_look_at(int64_t self, int64_t bone_name) {
	r_cast<Model3D*>(self)->clearLookAt(*Str_From(bone_name));
}
DORA_EXPORT int32_t model3d_set_two_bone_i_k(int64_t self, int64_t end_bone_name, int64_t target_world_pos, int64_t pole_world_pos, float weight) {
	return r_cast<Model3D*>(self)->setTwoBoneIK(*Str_From(end_bone_name), Vec3_From(target_world_pos), Vec3_From(pole_world_pos), weight) ? 1 : 0;
}
DORA_EXPORT void model3d_clear_two_bone_i_k(int64_t self, int64_t end_bone_name) {
	r_cast<Model3D*>(self)->clearTwoBoneIK(*Str_From(end_bone_name));
}
DORA_EXPORT int32_t model3d_add_spring_bone(int64_t self, int64_t bone_name, float stiffness, float damping, int64_t gravity, float radius) {
	return r_cast<Model3D*>(self)->addSpringBone(*Str_From(bone_name), stiffness, damping, Vec3_From(gravity), radius) ? 1 : 0;
}
DORA_EXPORT int32_t model3d_add_spring_collider(int64_t self, int64_t bone_name, int64_t offset, float radius) {
	return r_cast<Model3D*>(self)->addSpringCollider(*Str_From(bone_name), Vec3_From(offset), radius) ? 1 : 0;
}
DORA_EXPORT void model3d_clear_spring_bones(int64_t self) {
	r_cast<Model3D*>(self)->clearSpringBones();
}
DORA_EXPORT int64_t model3d_new(int64_t path) {
	return Object_From(Model3D::create(*Str_From(path)));
}
} // extern "C"

static void linkModel3D(wasm3::module3& mod) {
	mod.link_optional("*", "model3d_type", model3d_type);
	mod.link_optional("*", "model3d_set_update_when_visible", model3d_set_update_when_visible);
	mod.link_optional("*", "model3d_is_update_when_visible", model3d_is_update_when_visible);
	mod.link_optional("*", "model3d_set_speed", model3d_set_speed);
	mod.link_optional("*", "model3d_get_speed", model3d_get_speed);
	mod.link_optional("*", "model3d_get_duration", model3d_get_duration);
	mod.link_optional("*", "model3d_set_elapsed", model3d_set_elapsed);
	mod.link_optional("*", "model3d_get_elapsed", model3d_get_elapsed);
	mod.link_optional("*", "model3d_set_recovery", model3d_set_recovery);
	mod.link_optional("*", "model3d_get_recovery", model3d_get_recovery);
	mod.link_optional("*", "model3d_get_current", model3d_get_current);
	mod.link_optional("*", "model3d_get_last_completed", model3d_get_last_completed);
	mod.link_optional("*", "model3d_is_playing", model3d_is_playing);
	mod.link_optional("*", "model3d_is_paused", model3d_is_paused);
	mod.link_optional("*", "model3d_get_animation_count", model3d_get_animation_count);
	mod.link_optional("*", "model3d_get_material_count", model3d_get_material_count);
	mod.link_optional("*", "model3d_get_animation_name", model3d_get_animation_name);
	mod.link_optional("*", "model3d_get_animation_duration", model3d_get_animation_duration);
	mod.link_optional("*", "model3d_has_node", model3d_has_node);
	mod.link_optional("*", "model3d_attach_to_node", model3d_attach_to_node);
	mod.link_optional("*", "model3d_get_local_bounds_min", model3d_get_local_bounds_min);
	mod.link_optional("*", "model3d_get_local_bounds_max", model3d_get_local_bounds_max);
	mod.link_optional("*", "model3d_get_world_bounds_min", model3d_get_world_bounds_min);
	mod.link_optional("*", "model3d_get_world_bounds_max", model3d_get_world_bounds_max);
	mod.link_optional("*", "model3d_get_material", model3d_get_material);
	mod.link_optional("*", "model3d_play", model3d_play);
	mod.link_optional("*", "model3d_stop", model3d_stop);
	mod.link_optional("*", "model3d_pause", model3d_pause);
	mod.link_optional("*", "model3d_resume", model3d_resume);
	mod.link_optional("*", "model3d_add_animation_event", model3d_add_animation_event);
	mod.link_optional("*", "model3d_clear_animation_events", model3d_clear_animation_events);
	mod.link_optional("*", "model3d_on_animation_end", model3d_on_animation_end);
	mod.link_optional("*", "model3d_on_animation_loop", model3d_on_animation_loop);
	mod.link_optional("*", "model3d_on_animation_event", model3d_on_animation_event);
	mod.link_optional("*", "model3d_load_animations", model3d_load_animations);
	mod.link_optional("*", "model3d_play_layer", model3d_play_layer);
	mod.link_optional("*", "model3d_stop_layer", model3d_stop_layer);
	mod.link_optional("*", "model3d_set_layer_weight", model3d_set_layer_weight);
	mod.link_optional("*", "model3d_set_layer_additive", model3d_set_layer_additive);
	mod.link_optional("*", "model3d_set_layer_mask", model3d_set_layer_mask);
	mod.link_optional("*", "model3d_play_one_shot", model3d_play_one_shot);
	mod.link_optional("*", "model3d_stop_one_shot", model3d_stop_one_shot);
	mod.link_optional("*", "model3d_clear_blend_space1_d", model3d_clear_blend_space1_d);
	mod.link_optional("*", "model3d_add_blend_space1_d_point", model3d_add_blend_space1_d_point);
	mod.link_optional("*", "model3d_set_blend_space1_d_position", model3d_set_blend_space1_d_position);
	mod.link_optional("*", "model3d_get_bone_world_position", model3d_get_bone_world_position);
	mod.link_optional("*", "model3d_get_bone_world_angles", model3d_get_bone_world_angles);
	mod.link_optional("*", "model3d_get_morph_weight", model3d_get_morph_weight);
	mod.link_optional("*", "model3d_set_morph_weight", model3d_set_morph_weight);
	mod.link_optional("*", "model3d_clear_morph_weights", model3d_clear_morph_weights);
	mod.link_optional("*", "model3d_set_root_motion_bone", model3d_set_root_motion_bone);
	mod.link_optional("*", "model3d_get_root_motion_delta_position", model3d_get_root_motion_delta_position);
	mod.link_optional("*", "model3d_get_root_motion_delta_angles", model3d_get_root_motion_delta_angles);
	mod.link_optional("*", "model3d_set_look_at", model3d_set_look_at);
	mod.link_optional("*", "model3d_clear_look_at", model3d_clear_look_at);
	mod.link_optional("*", "model3d_set_two_bone_i_k", model3d_set_two_bone_i_k);
	mod.link_optional("*", "model3d_clear_two_bone_i_k", model3d_clear_two_bone_i_k);
	mod.link_optional("*", "model3d_add_spring_bone", model3d_add_spring_bone);
	mod.link_optional("*", "model3d_add_spring_collider", model3d_add_spring_collider);
	mod.link_optional("*", "model3d_clear_spring_bones", model3d_clear_spring_bones);
	mod.link_optional("*", "model3d_new", model3d_new);
}