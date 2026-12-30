use super::instance_controls::{edit, read};
use super::*;
use crate::dora_3d::c_api::model_controls::dora_3d_model_instance_load_animations;
use serde_json::json;
use std::f32::consts::{FRAC_PI_2, PI};

fn near(actual: f32, expected: f32) {
	assert!((actual - expected).abs() < 2e-4, "{actual} != {expected}");
}

fn near_vec(actual: Vec3, expected: Vec3) {
	assert!(
		actual.abs_diff_eq(expected, 2e-4),
		"{actual:?} != {expected:?}"
	);
}

struct Rig {
	parent: Dora3DHandle,
	model: Dora3DHandle,
	instance: Dora3DHandle,
	nodes: HashMap<String, Dora3DHandle>,
}

impl Rig {
	fn new() -> Self {
		let handle = next_handle();
		let root = node3d::create();
		let mut nodes = vec![root];
		for (name, parent, position) in [
			("Root", 0, Vec3::ZERO),
			("Mid", 1, Vec3::X),
			("End", 2, Vec3::X),
			("Other", 1, Vec3::Z),
		] {
			let child = node3d::create();
			assert!(node3d::add_child(nodes[parent], child, 0, Some(name)));
			assert!(node3d::set_position(child, position));
			nodes.push(child);
		}
		model_registry_insert(LoadedModel {
			handle,
			root,
			nodes,
			visuals: vec![],
			meshes: vec![],
			materials: vec![],
			textures: vec![],
			skeleton: None,
			skeletons: vec![],
			animations: vec![],
			animation_bytes: 0,
			visual_skins: HashMap::new(),
			skin_skeletons: HashMap::new(),
			visual_palettes: HashMap::new(),
			deform_meshes: HashMap::new(),
		});
		Self::instantiate(handle)
	}

	fn instantiate(model: Dora3DHandle) -> Self {
		Self::instantiate_with_morphs(model, None)
	}

	fn instantiate_with_morphs(model: Dora3DHandle, morph: Option<Arc<DeformMeshData>>) -> Self {
		let parent = node3d::create();
		let def = with_model(model, Clone::clone).unwrap();
		let (root, node_map, handles) = node3d::clone_subtree(def.root).unwrap();
		assert!(node3d::add_child(parent, root, 0, None));
		let nodes: HashMap<_, _> = handles
			.iter()
			.filter_map(|&node| Some((node3d::get_tag(node)?, node)))
			.collect();
		let instance = next_handle();
		let mut state = ModelInstance::new(instance, model, root, handles, node_map);
		state.animations = def.animations;
		if let Some(mesh) = morph {
			// Two primitives share the same morph names on the same node.
			for _ in 0..2 {
				state.deform_instances.push(DeformInstanceData {
					mesh: 0,
					data: mesh.clone(),
					weights: mesh.default_weights.clone(),
					built_weights: mesh.default_weights.clone(),
					vertices: mesh.base_vertices.clone(),
					cpu_skin: None,
				});
			}
			state.morphs_by_node.insert(nodes["Face"], vec![0, 1]);
		}
		state.initialize_mixer();
		instance_registry().lock().unwrap().insert(instance, state);
		Self {
			parent,
			model,
			instance,
			nodes,
		}
	}

	fn edit<R>(&self, f: impl FnOnce(&mut ModelInstance) -> R) -> R {
		edit(self.instance, f).unwrap()
	}

	fn read<R>(&self, f: impl FnOnce(&ModelInstance) -> R) -> R {
		read(self.instance, f).unwrap()
	}

	fn add_clip(
		&self,
		name: &str,
		duration: f32,
		tracks: &[(&str, ChannelProperty, ChannelValues)],
	) {
		let channels = tracks
			.iter()
			.map(|(node, property, values)| AnimationChannel {
				target_node: self.nodes[*node],
				target_node_name: (*node).to_owned(),
				property: *property,
				interpolation: Interpolation::Linear,
				times: [0.0, duration].into(),
				values: values.clone(),
			})
			.collect();
		let clip = animation::create(AnimationData::Clip(AnimationClipData {
			handle: 0,
			name: name.into(),
			duration,
			channels,
		}));
		self.edit(|m| m.animations.push(clip));
		registry()
			.lock()
			.unwrap()
			.get_mut(&self.model)
			.unwrap()
			.animations
			.push(clip);
	}

	fn play(&self, name: &str, looping: bool) {
		assert!(play_instance(self.instance, Some(name), looping, 0.0).is_some());
	}

	fn tick(&self, delta: f32) -> bool {
		update_instance(self.instance, delta)
	}
	fn pos(&self, name: &str) -> Vec3 {
		self.read(|m| {
			node3d::get_position(m.initial_node_transforms[m.bone_slot(name).unwrap()].0).unwrap()
		})
	}
	fn world(&self, name: &str) -> (Vec3, Quaternion) {
		self.read(|m| m.bone_world_transform(name).unwrap())
	}
}

impl Drop for Rig {
	fn drop(&mut self) {
		let instance = instance_registry()
			.lock()
			.unwrap()
			.remove(&self.instance)
			.unwrap();
		for node in instance.nodes {
			node3d::destroy(node);
		}
		drop_definition(self.model);
		node3d::destroy(self.parent);
	}
}

fn drop_definition(handle: Dora3DHandle) {
	let definition = registry().lock().unwrap().remove(&handle).unwrap();
	for clip in definition.animations {
		animation::destroy(clip);
	}
	for node in definition.nodes {
		node3d::destroy(node);
	}
}

fn model_registry_insert(model: LoadedModel) {
	registry().lock().unwrap().insert(model.handle, model);
}

fn translation(node: &str, from: Vec3, to: Vec3) -> (&str, ChannelProperty, ChannelValues) {
	(
		node,
		ChannelProperty::Translation,
		ChannelValues::Vectors([from, to].into()),
	)
}

fn movement_clips(rig: &Rig) {
	rig.add_clip("Base", 2.0, &[translation("Root", Vec3::X, Vec3::X)]);
	rig.add_clip(
		"Upper",
		2.0,
		&[
			translation("Root", Vec3::X * 4.0, Vec3::X * 4.0),
			translation("Mid", Vec3::X * 3.0, Vec3::X * 3.0),
			translation("End", Vec3::X * 5.0, Vec3::X * 5.0),
			translation("Other", Vec3::Z * 4.0, Vec3::Z * 4.0),
		],
	);
}

#[test]
fn layers_mask_descendants_blend_additively_and_stop_without_stopping_primary() {
	let rig = Rig::new();
	movement_clips(&rig);
	rig.play("Base", true);
	rig.edit(|m| {
		assert!(m.play_layer(0, "Upper", true, 0.0).is_none());
		assert!(m.play_layer(9, "Upper", true, 0.0).is_none());
		assert!(!m.set_layer_mask(1, "Missing", true));
		assert!(m.set_layer_mask(1, "Mid", false));
		m.set_layer_weight(1, 0.5);
		assert_eq!(m.play_layer(1, "Upper", true, 0.0), Some(2.0));
	});
	near_vec(rig.pos("Mid"), Vec3::X * 2.0);
	near_vec(rig.pos("End"), Vec3::X);
	rig.edit(|m| assert!(m.set_layer_mask(1, "Mid", true)));
	near_vec(rig.pos("End"), Vec3::X * 3.0);
	near_vec(rig.pos("Other"), Vec3::Z);
	near_vec(rig.pos("Root"), Vec3::X);
	rig.edit(|m| {
		assert!(m.set_layer_mask(1, "", true));
		m.set_layer_additive(1, true);
	});
	near_vec(rig.pos("Root"), Vec3::X * 3.0);
	rig.edit(|m| m.stop_layer(1, 0.4));
	assert!(rig.tick(0.2));
	near_vec(rig.pos("Root"), Vec3::X * 2.0);
	assert!(rig.tick(0.2));
	near_vec(rig.pos("Root"), Vec3::X);
	assert!(!rig.read(|m| m.mixer.layers[0].active()));
}

#[test]
fn higher_layer_transitions_interrupt_smoothly() {
	let rig = Rig::new();
	movement_clips(&rig);
	rig.add_clip(
		"Moving",
		1.0,
		&[translation("Root", Vec3::ZERO, Vec3::X * 8.0)],
	);
	rig.edit(|m| {
		assert_eq!(m.play_layer(2, "Upper", true, 0.0), Some(2.0));
		assert_eq!(m.play_layer(2, "Moving", true, 0.5), Some(1.0));
	});
	near_vec(rig.pos("Root"), Vec3::X * 4.0);
	assert!(rig.tick(0.125));
	near_vec(rig.pos("Root"), Vec3::X * 3.25);
	rig.edit(|m| assert_eq!(m.play_layer(2, "Upper", true, 0.5), Some(2.0)));
	near_vec(rig.pos("Root"), Vec3::X * 3.25);
}

#[test]
fn one_shot_envelope_mask_and_end_event_work_without_primary() {
	let rig = Rig::new();
	movement_clips(&rig);
	rig.edit(|m| {
		assert_eq!(
			m.play_one_shot("Upper", 0.75, 0.5, 0.5, Some("Mid")),
			Some(2.0)
		)
	});
	near_vec(rig.pos("Mid"), Vec3::X);
	assert!(rig.tick(0.25));
	near_vec(rig.pos("Mid"), Vec3::X * 1.75);
	assert!(rig.tick(0.25));
	near_vec(rig.pos("Mid"), Vec3::X * 2.5);
	near_vec(rig.pos("End"), Vec3::X * 4.0);
	near_vec(rig.pos("Root"), Vec3::ZERO);
	assert!(rig.tick(1.25));
	near_vec(rig.pos("Mid"), Vec3::X * 1.75);
	assert!(!rig.tick(0.25));
	near_vec(rig.pos("Mid"), Vec3::X);
	assert!(rig.read(|m| m.mixer.shot.is_none()));
	assert_eq!(
		drain_events_instance(rig.instance),
		vec![PlaybackEvent::End("Upper".into())]
	);
	rig.edit(|m| assert_eq!(m.play_one_shot("Upper", 1.0, 4.0, 4.0, None), Some(2.0)));
	assert!(rig.tick(1.0));
	near_vec(rig.pos("Root"), Vec3::X * 4.0);
	rig.edit(|m| m.stop_one_shot(0.5));
	assert!(rig.tick(0.25));
	near_vec(rig.pos("Root"), Vec3::X * 2.0);
	assert!(!rig.tick(0.25));
	near_vec(rig.pos("Root"), Vec3::ZERO);
}

fn blend_clips(rig: &Rig) {
	for (name, start, duration) in [("A", 0.0, 1.0), ("B", 4.0, 2.0), ("C", 8.0, 4.0)] {
		rig.add_clip(
			name,
			duration,
			&[translation(
				"Root",
				Vec3::X * start,
				Vec3::X * (start + 1.0),
			)],
		);
	}
}

#[test]
fn blend_space_1d_clamps_interpolates_and_keeps_shared_phase_through_changes() {
	let rig = Rig::new();
	blend_clips(&rig);
	rig.edit(|m| {
		assert!(m.add_blend_point("B", 1.0));
		assert!(m.add_blend_point("A", 0.0));
		assert!(!m.add_blend_point("missing", 0.0));
		m.set_blend_position(0.5);
	});
	near(rig.pos("Root").x, 2.0);
	assert!(rig.tick(0.5));
	near(rig.pos("Root").x, 2.375);
	rig.edit(|m| m.set_blend_position(9.0));
	near(rig.pos("Root").x, 4.375);
	assert!(pause_instance(rig.instance));
	assert!(rig.tick(1.0));
	near(rig.pos("Root").x, 4.375);
	assert!(resume_instance(rig.instance));
	assert!(rig.tick(1.5));
	near(rig.pos("Root").x, 4.125);
	rig.edit(|m| m.clear_blend_space());
	assert!(!rig.tick(0.0));
}

#[test]
fn root_motion_unwraps_translation_and_rotation_and_resets_on_seek_and_switch() {
	let rig = Rig::new();
	let rotation = |degrees: f32| {
		Vec4::from_array(Quaternion::from_rotation_y(degrees.to_radians()).to_array())
	};
	rig.add_clip(
		"Walk",
		1.0,
		&[
			translation("Root", Vec3::ZERO, Vec3::new(4.0, 2.0, 8.0)),
			(
				"Root",
				ChannelProperty::Rotation,
				ChannelValues::Rotations([rotation(0.0), rotation(90.0)].into()),
			),
		],
	);
	rig.add_clip(
		"Jump",
		1.0,
		&[translation("Root", Vec3::X * 100.0, Vec3::X * 200.0)],
	);
	rig.edit(|m| assert!(m.set_root_motion("Root", true, false, true)));
	rig.play("Walk", true);
	assert!(rig.tick(0.75));
	let (p, r) = rig.read(ModelInstance::root_delta);
	near_vec(p, Vec3::new(3.0, 1.5, 6.0));
	near_vec(
		r * Vec3::Z,
		Quaternion::from_rotation_y(0.75 * FRAC_PI_2) * Vec3::Z,
	);
	let mut angles = [0.0; 3];
	crate::dora_3d::c_api::model_controls::dora_3d_model_get_root_motion_delta_angles(
		rig.instance,
		angles.as_mut_ptr(),
	);
	near_vec(Vec3::from_array(angles), Vec3::Y * 67.5);
	near_vec(rig.pos("Root"), Vec3::Y * 1.5);
	near_vec(rig.world("Root").1 * Vec3::Z, Vec3::Z);
	assert!(rig.tick(0.5));
	let (p, r) = rig.read(ModelInstance::root_delta);
	near_vec(p, Vec3::new(2.0, 1.0, 4.0));
	near_vec(
		r * Vec3::Z,
		Quaternion::from_rotation_y(0.5 * FRAC_PI_2) * Vec3::Z,
	);
	set_speed_instance(rig.instance, -1.0);
	assert!(rig.tick(2.5)); // Three reverse wraps, including a multi-turn rotation.
	let (p, r) = rig.read(ModelInstance::root_delta);
	near_vec(p, Vec3::new(-10.0, -5.0, -20.0));
	near_vec(
		r * Vec3::Z,
		Quaternion::from_rotation_y(-2.5 * FRAC_PI_2) * Vec3::Z,
	);
	set_elapsed_instance(rig.instance, 0.5);
	near_vec(rig.read(ModelInstance::root_delta).0, Vec3::ZERO);
	rig.edit(|m| assert!(m.set_root_motion("Root", false, true, false)));
	near_vec(rig.pos("Root"), Vec3::new(2.0, 0.0, 4.0));
	set_speed_instance(rig.instance, 1.0);
	rig.play("Jump", true);
	near_vec(rig.read(ModelInstance::root_delta).0, Vec3::ZERO);
	assert!(rig.tick(0.125));
	near_vec(rig.read(ModelInstance::root_delta).0, Vec3::X * 12.5);
}

#[test]
fn look_at_follows_world_target_and_clamps_then_weights_local_correction() {
	let rig = Rig::new();
	node3d::set_rotation(rig.parent, Quaternion::from_rotation_y(FRAC_PI_2));
	let target = Vec3::Z * 10.0;
	rig.edit(|m| assert!(m.set_look_at("Root", target, 0.5, 60.0, Vec3::Z)));
	near_vec(
		rig.world("Root").1 * Vec3::Z,
		Vec3::new(3.0f32.sqrt() / 2.0, 0.0, 0.5),
	);
	rig.edit(|m| assert!(m.set_look_at("Root", target, 1.0, 180.0, Vec3::Z)));
	near_vec(rig.world("Root").1 * Vec3::Z, Vec3::Z);
	rig.edit(|m| m.clear_look_at("Root"));
	near_vec(rig.world("Root").1 * Vec3::Z, Vec3::X);
	rig.edit(|m| {
		assert!(m.set_look_at("Root", target, 1.0, 180.0, Vec3::Z));
		assert!(m.set_look_at("Mid", target, 1.0, 180.0, Vec3::Z));
		m.clear_look_at("");
		assert!(m.mixer.modifiers.look_ats.is_empty());
	});
	near_vec(rig.world("Root").1 * Vec3::Z, Vec3::X);
}

#[test]
fn two_bone_ik_reaches_target_follows_pole_and_handles_unreachable_targets() {
	let rig = Rig::new();
	rig.edit(|m| {
		assert!(!m.set_ik("Root", Vec3::Y, Vec3::Z, 1.0));
		assert!(m.set_ik("End", Vec3::X, Vec3::Y * 5.0, 1.0));
	});
	near_vec(rig.world("End").0, Vec3::X);
	assert!(rig.world("Mid").0.y > 0.8);
	rig.edit(|m| assert!(m.set_ik("End", Vec3::X, -Vec3::Y * 5.0, 1.0)));
	near_vec(rig.world("End").0, Vec3::X);
	assert!(rig.world("Mid").0.y < -0.8);
	rig.edit(|m| assert!(m.set_ik("End", Vec3::Z * 100.0, Vec3::Y, 1.0)));
	near_vec(rig.world("End").0, Vec3::Z * 1.998);
	rig.edit(|m| assert!(m.set_ik("End", Vec3::X, Vec3::Y, 0.5)));
	assert!(rig.world("End").0.distance(Vec3::X) < 1.0);
	node3d::set_scale(rig.parent, Vec3::new(2.0, 1.0, 0.5));
	rig.edit(|m| assert!(m.set_ik("End", Vec3::X * 2.0, Vec3::Y, 1.0)));
	near_vec(rig.world("End").0, Vec3::X * 2.0);
	node3d::set_scale(rig.parent, Vec3::ONE);
	rig.edit(|m| m.clear_ik(""));
	near_vec(rig.world("End").0, Vec3::X * 2.0);
}

#[test]
fn spring_responds_to_gravity_and_root_displacement_and_settles() {
	let rig = Rig::new();
	rig.edit(|m| assert!(m.add_spring("Mid", 18.0, 0.85, Vec3::NEG_Y * 9.8, 0.02)));
	for _ in 0..120 {
		assert!(rig.tick(1.0 / 60.0));
	}
	let tail = rig.world("End").0;
	assert!(tail.y < -0.2);
	node3d::set_position(rig.parent, Vec3::Z);
	assert!(rig.tick(1.0 / 60.0));
	let moved = rig.world("End").0;
	assert!(moved.z < 0.75);
	near(moved.distance(rig.world("Mid").0), 1.0);
	for _ in 0..500 {
		assert!(rig.tick(1.0 / 60.0));
	}
	let settled = rig.world("End").0;
	assert!(rig.tick(0.1));
	near_vec(rig.world("End").0, settled);
	near(settled.z, 1.0);
	rig.edit(ModelInstance::clear_springs);
	assert!(!rig.tick(0.1));
	near_vec(rig.world("End").0, Vec3::X * 2.0 + Vec3::Z);
}

#[test]
fn spring_collision_pushes_tail_to_sphere_boundary_without_shortening_bone() {
	let rig = Rig::new();
	rig.edit(|m| {
		assert!(m.add_spring_collider("Root", Vec3::X * 1.9, 0.25));
		assert!(m.add_spring("Mid", 8.0, 0.7, Vec3::ZERO, 0.05));
	});
	for _ in 0..60 {
		assert!(rig.tick(1.0 / 60.0));
		let tail = rig.world("End").0;
		assert!(tail.distance(Vec3::X * 1.9) >= 0.2998);
		near(tail.distance(rig.world("Mid").0), 1.0);
	}
	// A leaf has a finite default tail even though there is no child.
	rig.edit(|m| assert!(m.add_spring("Other", 20.0, 0.85, Vec3::X, 0.0)));
	assert!(rig.tick(0.1));
	assert!(rig.world("Other").1.is_finite());
	assert!(rig.world("Other").1.angle_between(Quaternion::IDENTITY) < PI);
	// Small leaf bones must not over-droop under default gravity relative to stiffness.
	rig.edit(ModelInstance::clear_springs);
	rig.edit(|m| assert!(m.add_spring("Other", 60.0, 0.85, Vec3::NEG_Y * 9.8, 0.0)));
	for _ in 0..120 {
		assert!(rig.tick(1.0 / 60.0));
	}
	assert!(rig.world("Other").1.angle_between(Quaternion::IDENTITY) < 0.35);
}

// Use the real parser and animation uploader for both definitions. The headless
// test supplies the prepared mesh to the instance without allocating a GPU mesh.
fn import_fixture(
	offset: f32,
	with_scene: bool,
	named: bool,
	clip: &str,
) -> (Dora3DHandle, Arc<DeformMeshData>) {
	let mut bin = Vec::new();
	let mut views = Vec::new();
	let mut add = |values: &[f32]| {
		let offset = bin.len();
		for value in values {
			bin.extend_from_slice(&value.to_le_bytes());
		}
		views.push(json!({"buffer":0, "byteOffset":offset, "byteLength": bin.len()-offset}));
	};
	add(&[0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0]);
	add(&[1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0]);
	add(&[0.0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0]);
	add(&[0.0, 1.0]);
	add(&[offset, 0.0, 0.0, offset + 10.0, 0.0, 0.0]);
	add(&[0.1, 0.3, 0.9, 0.7]);
	let mut doc = json!({
		"asset":{"version":"2.0"},
		"scenes":[{"nodes":[0]}],
		"nodes":[{"name":"Face","mesh":0}],
		"meshes":[{"weights":[0.2,0.4], "primitives":[{
			"attributes":{"POSITION":0}, "targets":[{"POSITION":1},{"POSITION":2}]
		}]}],
		"buffers":[{"uri":"mesh.bin","byteLength":bin.len()}], "bufferViews":views,
		"accessors":[
			{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
			{"bufferView":1,"componentType":5126,"count":3,"type":"VEC3"},
			{"bufferView":2,"componentType":5126,"count":3,"type":"VEC3"},
			{"bufferView":3,"componentType":5126,"count":2,"type":"SCALAR","min":[0],"max":[1]},
			{"bufferView":4,"componentType":5126,"count":2,"type":"VEC3"},
			{"bufferView":5,"componentType":5126,"count":4,"type":"SCALAR"}
		],
		"animations":[{"name":clip,"samplers":[{"input":3,"output":4},{"input":3,"output":5}],
			"channels":[{"sampler":0,"target":{"node":0,"path":"translation"}},
						{"sampler":1,"target":{"node":0,"path":"weights"}}]}]
	});
	if named {
		doc["meshes"][0]["extras"] = json!({"targetNames": ["Smile"]});
	}
	let prepared = parse_gltf_data("fixture.gltf", doc.to_string().as_bytes(), |_| {
		Some(bin.clone())
	})
	.unwrap();
	let mesh = {
		let mut registry = prepared_registry().lock().unwrap();
		let model = registry.get_mut(&prepared).unwrap();
		let mesh = model.primitives.pop().unwrap().mesh.unwrap();
		if !with_scene {
			model.nodes.clear();
		}
		Arc::new(DeformMeshData {
			base_vertices: mesh.vertices,
			indices: mesh.indices,
			sub_meshes: mesh.sub_meshes,
			targets: mesh.morph_targets,
			default_weights: mesh.default_weights,
			cpu_influences: mesh.cpu_influences,
		})
	};
	// Run the real CPU stages of model upload and skip GPU-only stages.
	let job = begin_upload_gltf(prepared).unwrap();
	let mut job = upload_job_registry().lock().unwrap().remove(&job).unwrap();
	assert_eq!(initialize_upload(&mut job), UploadStep::Pending);
	while job.phase == UploadPhase::Nodes {
		assert_eq!(step_upload_node(&mut job), UploadStep::Pending);
	}
	while job.phase != UploadPhase::Finalize {
		assert_eq!(step_upload_animation(&mut job), UploadStep::Pending);
	}
	let UploadStep::Complete(handle) = finalize_upload(&mut job) else {
		panic!("fixture upload did not finish");
	};
	(handle, mesh)
}

#[test]
fn uploaded_animation_shares_its_time_buffer_and_counts_it_once_across_seeks() {
	use std::mem::size_of;
	let (handle, mesh) = import_fixture(0.0, true, true, "Shared");
	let clip = with_model(handle, |m| animation::clip(m.animations[0]).unwrap()).unwrap();
	assert!(Arc::ptr_eq(
		&clip.channels[0].times,
		&clip.channels[1].times
	));
	let expected = size_of::<AnimationClipData>()
		+ clip.name.capacity()
		+ clip.channels.capacity() * size_of::<AnimationChannel>()
		+ clip
			.channels
			.iter()
			.map(|c| c.target_node_name.capacity())
			.sum::<usize>()
		+ 2 * size_of::<f32>()
		+ 2 * size_of::<Vec3>()
		+ 4 * size_of::<f32>();
	assert_eq!(resident_bytes(handle), expected as u64);
	let rig = Rig::instantiate_with_morphs(handle, Some(mesh));
	rig.play("Shared", true);
	for t in [0.75, 0.0, 1.0, 0.25] {
		set_elapsed_instance(rig.instance, t);
		near(rig.pos("Face").x, 10.0 * t);
		near(rig.read(|m| m.morph_weight("Smile")), 0.1 + 0.8 * t);
	}
	assert_eq!(resident_bytes(handle), expected as u64);
	drop(rig);
	assert_eq!(resident_bytes(handle), 0);
}

#[test]
fn shared_cubic_rotation_accessor_preserves_nonunit_derivatives() {
	let doc = json!({
		"asset":{"version":"2.0"},
		"nodes":[{},{}],
		"buffers":[{"byteLength":104}],
		"bufferViews":[{"buffer":0,"byteLength":8},{"buffer":0,"byteOffset":8,"byteLength":96}],
		"accessors":[
			{"bufferView":0,"componentType":5126,"count":2,"type":"SCALAR","min":[0],"max":[2]},
			{"bufferView":1,"componentType":5126,"count":6,"type":"VEC4"}
		],
		"animations":[{"samplers":[{"input":0,"output":1,"interpolation":"CUBICSPLINE"}],
			"channels":[{"sampler":0,"target":{"node":0,"path":"rotation"}},
						{"sampler":0,"target":{"node":1,"path":"rotation"}}]}]
	});
	let document = gltf::Gltf::from_slice(doc.to_string().as_bytes())
		.unwrap()
		.document;
	let data = [
		0.0f32, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
		0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0,
	];
	let clips = prepare_animation_clips(
		&document,
		&[BufferData(
			data.into_iter().flat_map(f32::to_le_bytes).collect(),
		)],
	);
	let channels = &clips[0].channels;
	let (ChannelValues::Rotations(a), ChannelValues::Rotations(b)) =
		(&channels[0].values, &channels[1].values)
	else {
		panic!("expected two rotations");
	};
	assert!(Arc::ptr_eq(a, b));
	let channel = AnimationChannel {
		target_node: 1,
		target_node_name: String::new(),
		property: channels[0].property,
		interpolation: channels[0].interpolation,
		times: channels[0].times.clone(),
		values: channels[0].values.clone(),
	};
	let segment = skinning::sample_segment(&channel.times, 1.0).unwrap();
	let rotation = skinning::sample_rotation(&channel, segment).unwrap();
	let expected = Quaternion::from_xyzw(0.5, 0.0, 0.0, 1.0).normalize();
	near(rotation.dot(expected), 1.0);
}

#[test]
fn external_gltf_replaces_named_clips_and_binds_trs_and_morphs_by_name() {
	let (target, mesh) = import_fixture(0.0, true, true, "Shared");
	let rig = Rig::instantiate_with_morphs(target, Some(mesh.clone()));
	let (source, unnamed) = import_fixture(20.0, true, false, "Shared");
	let (library, _) = import_fixture(40.0, false, true, "Library");
	assert_eq!(unnamed.targets[0].name, "morph_0");
	assert_eq!(mesh.targets[0].name, "Smile");
	assert_eq!(mesh.targets[1].name, "morph_1");

	assert_eq!(animation_count_instance(rig.instance), 1);
	rig.play("Shared", true);
	near(rig.pos("Face").x, 0.0);
	assert_eq!(
		dora_3d_model_instance_load_animations(rig.instance, source),
		1
	);
	assert_eq!(
		dora_3d_model_instance_load_animations(rig.instance, library),
		1
	);
	assert_eq!(animation_count_instance(rig.instance), 2);
	assert_eq!(
		animation_name_instance(rig.instance, 0).as_deref(),
		Some("Shared")
	);
	assert_eq!(
		animation_name_instance(rig.instance, 1).as_deref(),
		Some("Library")
	);
	rig.read(|m| {
		near(m.morph_weight("Smile"), 0.1);
	});
	rig.play("Shared", true);
	assert!(rig.tick(0.5));
	near(rig.pos("Face").x, 25.0);
	near(rig.read(|m| m.morph_weight("Smile")), 0.5);
	rig.play("Library", false);
	near(rig.pos("Face").x, 40.0);
	assert!(rig.tick(0.5));
	near(rig.pos("Face").x, 45.0);
	rig.edit(|m| {
		m.set_layer_weight(1, 0.5);
		assert_eq!(m.play_layer(1, "Shared", true, 0.0), Some(1.0));
		near(m.morph_weight("Smile"), 0.3);
		m.stop_layer(1, 0.0);
	});
	stop_instance(rig.instance, false);
	rig.edit(|m| {
		assert!(m.set_morph_weight("Smile", 1.25));
		assert!(!m.set_morph_weight("Missing", 1.0));
		for deform in &m.deform_instances {
			near(deform.weights[0], 1.25);
		}
		// Reuse the same upload path but capture the deformed vertices headlessly.
		m.deform_instances[0].refresh(|_, vertices, _| {
			near(vertices[0].position[0], 1.25);
			true
		});
		m.clear_morph_weights();
		near(m.morph_weight("Smile"), 0.5); // stopped with hold preserves sampled pose
	});
	stop_instance(rig.instance, true);
	near(rig.read(|m| m.morph_weight("Smile")), 0.2);
	drop(rig);
	drop_definition(source);
	drop_definition(library);
}

#[test]
fn root_motion_wrap_correction_respects_blend_space_phase_and_layer_weight() {
	let rig = Rig::new();
	blend_clips(&rig);
	movement_clips(&rig);
	rig.edit(|model| {
		assert!(model.set_root_motion("Root", true, false, true));
		// Set the parameter before adding points, as a script configuring a layer may do.
		model.set_blend_position(0.5);
		assert!(model.add_blend_point("A", 0.0));
		assert!(model.add_blend_point("B", 1.0));
		model.set_layer_weight(1, 0.5);
		assert_eq!(model.play_layer(1, "Upper", true, 0.0), Some(2.0));
	});
	near(get_duration_instance(rig.instance), 4.0 / 3.0);
	set_elapsed_instance(rig.instance, 1.0);
	near(
		get_elapsed_instance(rig.instance) / get_duration_instance(rig.instance),
		0.75,
	);
	near(get_elapsed_instance(rig.instance), 1.0);
	assert!(rig.tick(0.5));
	near(
		get_elapsed_instance(rig.instance) / get_duration_instance(rig.instance),
		0.125,
	);
	near(rig.read(ModelInstance::root_delta).0.x, 0.1875);
	near(rig.pos("Root").x, 0.0);

	stop_instance(rig.instance, true);
	rig.edit(|model| {
		model.stop_layer(1, 0.0);
		model.set_layer_weight(8, 0.5);
		model.set_layer_additive(8, true);
		assert_eq!(model.play_layer(8, "A", true, 0.0), Some(1.0));
	});
	assert!(rig.tick(0.75));
	near(rig.read(ModelInstance::root_delta).0.x, 0.375);
	assert!(rig.tick(0.5));
	near(rig.read(ModelInstance::root_delta).0.x, 0.25);
	near(rig.pos("Root").x, 0.0);
}

#[test]
fn name_based_controls_through_ffi_return_defaults_and_clear_modifiers() {
	use crate::dora_3d::c_api::model_controls::*;
	let rig = Rig::new();
	let root = c"Root".as_ptr();
	let missing = c"Missing".as_ptr();
	let empty = c"".as_ptr();
	let mut out = [0.0; 3];
	node3d::set_position(rig.parent, Vec3::Y);
	node3d::set_rotation(rig.parent, Quaternion::from_rotation_y(FRAC_PI_2));
	dora_3d_model_get_bone_world_position(rig.instance, root, out.as_mut_ptr());
	near_vec(Vec3::from_array(out), Vec3::Y);
	dora_3d_model_get_bone_world_angles(rig.instance, root, out.as_mut_ptr());
	near_vec(Vec3::from_array(out), Vec3::Y * 90.0);
	dora_3d_model_get_bone_world_angles(rig.instance, missing, out.as_mut_ptr());
	near_vec(Vec3::from_array(out), Vec3::ZERO);
	assert_eq!(dora_3d_model_get_morph_weight(rig.instance, missing), 0.0);
	assert_eq!(
		dora_3d_model_set_morph_weight(rig.instance, missing, 0.5),
		0
	);
	assert_eq!(dora_3d_model_set_layer_mask(rig.instance, 0, empty, 1), 0);
	assert_eq!(dora_3d_model_set_layer_mask(rig.instance, 8, empty, 1), 1);
	assert_eq!(dora_3d_model_set_layer_mask(rig.instance, 9, empty, 1), 0);
	assert_eq!(
		dora_3d_model_set_root_motion_bone(rig.instance, root, 1, 0, 1),
		1
	);
	assert_eq!(
		dora_3d_model_set_root_motion_bone(rig.instance, empty, 1, 0, 1),
		1
	);
	assert!(rig.read(|m| m.mixer.root_motion.is_none()));
}
