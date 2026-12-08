use super::{opt_str, write_vec3, Dora3DHandle, Vec3};
use crate::dora_3d::model_loader::instance_controls::{edit, load_animations, read};
use crate::dora_3d::types::euler_deg_from_quaternion;
use std::os::raw::c_char;

#[no_mangle]
pub extern "C" fn dora_3d_model_play_layer(
	instance: Dora3DHandle,
	layer: u32,
	name: *const c_char,
	r#loop: i32,
	blend_time: f32,
) -> f32 {
	edit(instance, |model| {
		model.play_layer(layer, opt_str(name)?, r#loop != 0, blend_time)
	})
	.flatten()
	.unwrap_or(-1.0)
}

#[no_mangle]
pub extern "C" fn dora_3d_model_stop_layer(instance: Dora3DHandle, layer: u32, blend_time: f32) {
	edit(instance, |model| model.stop_layer(layer, blend_time));
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_layer_weight(instance: Dora3DHandle, layer: u32, weight: f32) {
	edit(instance, |model| model.set_layer_weight(layer, weight));
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_layer_additive(
	instance: Dora3DHandle,
	layer: u32,
	additive: i32,
) {
	edit(instance, |model| {
		model.set_layer_additive(layer, additive != 0)
	});
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_layer_mask(
	instance: Dora3DHandle,
	layer: u32,
	bone_name: *const c_char,
	include_children: i32,
) -> i32 {
	edit(instance, |model| {
		model.set_layer_mask(
			layer,
			opt_str(bone_name).unwrap_or_default(),
			include_children != 0,
		)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_play_one_shot(
	instance: Dora3DHandle,
	name: *const c_char,
	weight: f32,
	fade_in: f32,
	fade_out: f32,
	mask_bone: *const c_char,
) -> f32 {
	edit(instance, |model| {
		model.play_one_shot(
			opt_str(name)?,
			weight,
			fade_in,
			fade_out,
			opt_str(mask_bone),
		)
	})
	.flatten()
	.unwrap_or(-1.0)
}

#[no_mangle]
pub extern "C" fn dora_3d_model_stop_one_shot(instance: Dora3DHandle, fade_out: f32) {
	edit(instance, |model| model.stop_one_shot(fade_out));
}

#[no_mangle]
pub extern "C" fn dora_3d_model_clear_blend_space_1d(instance: Dora3DHandle) {
	edit(instance, |model| model.clear_blend_space());
}

#[no_mangle]
pub extern "C" fn dora_3d_model_add_blend_space_1d_point(
	instance: Dora3DHandle,
	clip_name: *const c_char,
	position: f32,
) -> i32 {
	edit(instance, |model| {
		model.add_blend_point(opt_str(clip_name).unwrap_or_default(), position)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_blend_space_1d_position(instance: Dora3DHandle, position: f32) {
	edit(instance, |model| model.set_blend_position(position));
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_bone_world_position(
	instance: Dora3DHandle,
	name: *const c_char,
	output: *mut f32,
) {
	if let Some(value) =
		read(instance, |model| model.bone_world_transform(opt_str(name)?)).flatten()
	{
		write_vec3(output, value.0);
	}
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_bone_world_angles(
	instance: Dora3DHandle,
	name: *const c_char,
	output: *mut f32,
) {
	let angles = read(instance, |model| model.bone_world_transform(opt_str(name)?))
		.flatten()
		.map_or(Vec3::ZERO, |(_, rotation)| {
			euler_deg_from_quaternion(rotation)
		});
	write_vec3(output, angles);
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_morph_weight(
	instance: Dora3DHandle,
	name: *const c_char,
) -> f32 {
	read(instance, |model| {
		model.morph_weight(opt_str(name).unwrap_or_default())
	})
	.unwrap_or(0.0)
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_morph_weight(
	instance: Dora3DHandle,
	name: *const c_char,
	weight: f32,
) -> i32 {
	edit(instance, |model| {
		model.set_morph_weight(opt_str(name).unwrap_or_default(), weight)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_clear_morph_weights(instance: Dora3DHandle) {
	edit(instance, |model| model.clear_morph_weights());
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_root_motion_bone(
	instance: Dora3DHandle,
	bone_name: *const c_char,
	lock_xz: i32,
	lock_y: i32,
	lock_rotation: i32,
) -> i32 {
	edit(instance, |model| {
		model.set_root_motion(
			opt_str(bone_name).unwrap_or_default(),
			lock_xz != 0,
			lock_y != 0,
			lock_rotation != 0,
		)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_root_motion_delta_position(
	instance: Dora3DHandle,
	output: *mut f32,
) {
	write_vec3(
		output,
		read(instance, |model| model.root_delta().0).unwrap_or(Vec3::ZERO),
	);
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_root_motion_delta_angles(
	instance: Dora3DHandle,
	output: *mut f32,
) {
	let angles = read(instance, |model| {
		euler_deg_from_quaternion(model.root_delta().1)
	})
	.unwrap_or(Vec3::ZERO);
	write_vec3(output, angles);
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_look_at(
	instance: Dora3DHandle,
	bone_name: *const c_char,
	target_world_pos_x: f32,
	target_world_pos_y: f32,
	target_world_pos_z: f32,
	weight: f32,
	max_angle_deg: f32,
	forward_axis_x: f32,
	forward_axis_y: f32,
	forward_axis_z: f32,
) -> i32 {
	let target_world_pos =
		Vec3::from_array([target_world_pos_x, target_world_pos_y, target_world_pos_z]);
	let forward_axis = Vec3::from_array([forward_axis_x, forward_axis_y, forward_axis_z]);
	edit(instance, |model| {
		model.set_look_at(
			opt_str(bone_name).unwrap_or_default(),
			target_world_pos,
			weight,
			max_angle_deg,
			forward_axis,
		)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_clear_look_at(instance: Dora3DHandle, bone_name: *const c_char) {
	edit(instance, |model| {
		model.clear_look_at(opt_str(bone_name).unwrap_or_default())
	});
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_two_bone_ik(
	instance: Dora3DHandle,
	end_bone_name: *const c_char,
	target_world_pos_x: f32,
	target_world_pos_y: f32,
	target_world_pos_z: f32,
	pole_world_pos_x: f32,
	pole_world_pos_y: f32,
	pole_world_pos_z: f32,
	weight: f32,
) -> i32 {
	let target_world_pos =
		Vec3::from_array([target_world_pos_x, target_world_pos_y, target_world_pos_z]);
	let pole_world_pos = Vec3::from_array([pole_world_pos_x, pole_world_pos_y, pole_world_pos_z]);
	edit(instance, |model| {
		model.set_ik(
			opt_str(end_bone_name).unwrap_or_default(),
			target_world_pos,
			pole_world_pos,
			weight,
		)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_clear_two_bone_ik(
	instance: Dora3DHandle,
	end_bone_name: *const c_char,
) {
	edit(instance, |model| {
		model.clear_ik(opt_str(end_bone_name).unwrap_or_default())
	});
}

#[no_mangle]
pub extern "C" fn dora_3d_model_add_spring_bone(
	instance: Dora3DHandle,
	bone_name: *const c_char,
	stiffness: f32,
	damping: f32,
	gravity_x: f32,
	gravity_y: f32,
	gravity_z: f32,
	radius: f32,
) -> i32 {
	let gravity = Vec3::from_array([gravity_x, gravity_y, gravity_z]);
	edit(instance, |model| {
		model.add_spring(
			opt_str(bone_name).unwrap_or_default(),
			stiffness,
			damping,
			gravity,
			radius,
		)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_add_spring_collider(
	instance: Dora3DHandle,
	bone_name: *const c_char,
	offset_x: f32,
	offset_y: f32,
	offset_z: f32,
	radius: f32,
) -> i32 {
	let offset = Vec3::from_array([offset_x, offset_y, offset_z]);
	edit(instance, |model| {
		model.add_spring_collider(opt_str(bone_name).unwrap_or_default(), offset, radius)
	})
	.unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_clear_spring_bones(instance: Dora3DHandle) {
	edit(instance, |model| model.clear_springs());
}

#[no_mangle]
pub extern "C" fn dora_3d_model_instance_load_animations(
	instance: Dora3DHandle,
	source: Dora3DHandle,
) -> u32 {
	load_animations(instance, source)
}

#[no_mangle]
pub extern "C" fn dora_3d_model_needs_update(instance: Dora3DHandle) -> i32 {
	read(instance, |model| model.needs_update()).unwrap_or(false) as i32
}

#[no_mangle]
pub extern "C" fn dora_3d_model_set_update_when_visible(
	instance: Dora3DHandle,
	when_visible: bool,
) {
	super::model_loader::set_update_when_visible(instance, when_visible);
}

#[no_mangle]
pub extern "C" fn dora_3d_model_get_update_when_visible(instance: Dora3DHandle) -> bool {
	super::model_loader::update_when_visible(instance)
}
