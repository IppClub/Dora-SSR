use super::instance_playback::read_instance;
use super::*;

struct Rig {
	instance: Dora3DHandle,
	node: Dora3DHandle,
	idle_node: Dora3DHandle,
	clips: Vec<Dora3DHandle>,
}

impl Rig {
	fn new() -> Self {
		let node = node3d::create();
		let idle_node = node3d::create();
		node3d::set_position(node, Vec3::X);
		node3d::set_position(idle_node, Vec3::Y);
		let instance = next_handle();
		let mut state = ModelInstance::new(
			instance,
			0,
			node,
			vec![node, idle_node],
			HashMap::from([(node, node), (idle_node, idle_node)]),
		);
		let times: Arc<[f32]> = [0.0, 1.0].into();
		let channel = |target_node, values, property| AnimationChannel {
			target_node,
			target_node_name: "joint".to_owned(),
			property,
			interpolation: Interpolation::Linear,
			times: times.clone(),
			values,
		};
		let translation = |target, from: f32, to: f32| {
			channel(
				target,
				ChannelValues::Vectors([Vec3::X * from, Vec3::X * to].into()),
				ChannelProperty::Translation,
			)
		};
		let weights = |from, to| {
			channel(
				node,
				ChannelValues::Weights {
					width: 1,
					data: [from, to].into(),
				},
				ChannelProperty::MorphWeights,
			)
		};
		let clips = [
			(
				"Walk",
				vec![
					translation(node, 5.0, 9.0),
					translation(idle_node, 4.0, 4.0),
					weights(0.6, 1.0),
				],
			),
			("Run", vec![translation(node, 17.0, 21.0)]),
			(
				"Jump",
				vec![translation(node, 30.0, 34.0), weights(0.9, 0.9)],
			),
		]
		.into_iter()
		.map(|(name, channels)| {
			animation::create(AnimationData::Clip(AnimationClipData {
				handle: 0,
				name: name.to_owned(),
				duration: 1.0,
				channels,
			}))
		})
		.collect::<Vec<_>>();
		state.animations.clone_from(&clips);
		state.deform_instances.push(sample_morph(Vec::new()));
		state.morphs_by_node.insert(node, vec![0]);
		state.initialize_mixer();
		instance_registry().lock().unwrap().insert(instance, state);
		Self {
			instance,
			node,
			idle_node,
			clips,
		}
	}

	fn play(&self, name: &str, looping: bool, blend_time: f32) {
		assert_eq!(
			play_instance(self.instance, Some(name), looping, blend_time),
			Some(1.0)
		);
	}

	fn tick(&self, delta: f32) -> bool {
		update_instance(self.instance, delta)
	}

	fn pose(&self, x: f32, weight: f32) {
		assert!((node3d::get_position(self.node).unwrap().x - x).abs() < 1.0e-5);
		assert!(
			(read_instance(self.instance, |state| state.deform_instances[0].weights[0]).unwrap()
				- weight)
				.abs() < 1.0e-5
		);
	}
}

impl Drop for Rig {
	fn drop(&mut self) {
		instance_registry().lock().unwrap().remove(&self.instance);
		for clip in &self.clips {
			animation::destroy(*clip);
		}
		node3d::destroy(self.node);
		node3d::destroy(self.idle_node);
	}
}

fn sample_morph(cpu_influences: Vec<SkinInfluences>) -> DeformInstanceData {
	let data = Arc::new(DeformMeshData {
		base_vertices: vec![Vertex {
			position: [1.0, 0.0, 0.0],
			normal: [1.0, 0.0, 0.0],
			tangent: [0.0, 1.0, 0.0, -1.0],
			..Default::default()
		}],
		indices: vec![0],
		sub_meshes: Vec::new(),
		targets: vec![MorphTargetData {
			name: "Smile".into(),
			position_deltas: vec![[2.0, 0.0, 0.0]],
			normal_deltas: vec![[0.0; 3]],
			tangent_deltas: vec![[0.0; 3]],
		}],
		default_weights: vec![0.2],
		cpu_influences,
	});
	let mut vertices = Vec::new();
	apply_morph_targets(
		&data.base_vertices,
		&data.targets,
		&data.default_weights,
		&mut vertices,
	);
	DeformInstanceData {
		mesh: 0, // This rig has no bgfx context.
		built_weights: data.default_weights.clone(),
		weights: data.default_weights.clone(),
		data,
		vertices,
		cpu_skin: None,
	}
}

#[test]
fn play_applies_frame_zero_and_resets_unanimated_channels_and_morphs() {
	let rig = Rig::new();
	rig.play("Walk", false, 0.0);
	rig.pose(5.0, 0.6);
	assert_eq!(node3d::get_position(rig.idle_node), Some(Vec3::X * 4.0));
	rig.play("Run", false, 0.0);
	rig.pose(17.0, 0.2);
	assert_eq!(node3d::get_position(rig.idle_node), Some(Vec3::Y));
	assert_eq!(get_animation_duration_instance(rig.instance, "Run"), 1.0);
	assert_eq!(
		get_animation_duration_instance(rig.instance, "missing"),
		0.0
	);
}

#[test]
fn cross_fade_blends_live_pose_defaults_and_interrupts_without_a_pop() {
	let rig = Rig::new();
	rig.play("Walk", true, 0.0);
	assert!(rig.tick(0.25));
	rig.pose(6.0, 0.7);
	set_recovery_instance(rig.instance, 0.5);
	rig.play("Run", true, -1.0);
	rig.pose(6.0, 0.7);
	assert!(rig.tick(0.25));
	rig.pose(12.0, 0.45);
	assert_eq!(
		node3d::get_position(rig.idle_node),
		Some(Vec3::new(2.0, 0.5, 0.0))
	);
	rig.play("Jump", true, 0.5);
	rig.pose(12.0, 0.45);
	assert!(rig.tick(0.25));
	rig.pose(21.5, 0.675);
	assert!(rig.tick(0.25));
	rig.pose(32.0, 0.9);
	assert!(read_instance(rig.instance, |state| state.cross_fade.is_none()).unwrap());
}

#[test]
fn reverse_once_elapsed_and_stop_apply_the_expected_pose() {
	let rig = Rig::new();
	set_speed_instance(rig.instance, -1.0);
	rig.play("Walk", false, 0.0);
	rig.pose(9.0, 1.0);
	assert!(rig.tick(0.25));
	rig.pose(8.0, 0.9);
	assert!(pause_instance(rig.instance));
	set_elapsed_instance(rig.instance, 0.5);
	rig.pose(7.0, 0.8);
	assert_eq!(get_elapsed_instance(rig.instance), 0.5);
	assert!(rig.tick(0.25));
	rig.pose(7.0, 0.8);
	assert!(resume_instance(rig.instance));
	assert!(!rig.tick(0.5));
	rig.pose(5.0, 0.6);
	assert_eq!(
		playback_clip_instance(rig.instance, true).unwrap().name,
		"Walk"
	);
	set_elapsed_instance(rig.instance, 99.0);
	rig.pose(9.0, 1.0);
	assert!(stop_instance(rig.instance, false));
	rig.pose(9.0, 1.0);
	assert!(stop_instance(rig.instance, true));
	rig.pose(1.0, 0.2);
	assert_eq!(node3d::get_position(rig.idle_node), Some(Vec3::Y));
}

#[test]
fn reverse_loop_elapsed_wraps_and_accepts_the_exact_endpoint() {
	let rig = Rig::new();
	set_speed_instance(rig.instance, -1.0);
	rig.play("Walk", true, 0.0);
	assert!(rig.tick(1.25));
	assert_eq!(get_elapsed_instance(rig.instance), 0.75);
	set_elapsed_instance(rig.instance, -0.25);
	rig.pose(8.0, 0.9);
	set_elapsed_instance(rig.instance, 1.0);
	rig.pose(9.0, 1.0);
	assert!(rig.tick(1.25));
	assert_eq!(get_elapsed_instance(rig.instance), 0.75);
	set_elapsed_instance(rig.instance, 1.75);
	rig.pose(8.0, 0.9);
}

#[test]
fn once_finishes_and_delivers_end_even_when_cross_fade_outlasts_the_clip() {
	let rig = Rig::new();
	rig.play("Walk", false, 0.0);
	rig.play("Run", false, 2.0);
	assert!(rig.tick(1.0));
	assert!(!is_playing_instance(rig.instance));
	rig.pose(13.0, 0.4);
	assert_eq!(
		drain_events_instance(rig.instance),
		vec![PlaybackEvent::End("Run".into())]
	);
	assert!(!rig.tick(1.0));
	rig.pose(21.0, 0.2);
	assert!(drain_events_instance(rig.instance).is_empty());
}

#[test]
fn morph_dirty_check_skips_rebuild_and_upload_until_accumulated_change_exceeds_epsilon() {
	let mut morph = sample_morph(Vec::new());
	morph.vertices[0].position[0] = 123.0;
	morph.weights[0] += 0.000_005;
	morph.refresh(|_, _, _| panic!("unchanged weights uploaded"));
	assert_eq!(
		morph.vertices[0].position[0], 123.0,
		"unchanged weights rebuilt vertices"
	);
	morph.weights[0] += 0.000_01;
	morph.refresh(|_, vertices, rebuild_joints| {
		assert!(!rebuild_joints);
		assert!((vertices[0].position[0] - (1.0 + 2.0 * (0.2 + 0.000_015))).abs() < 1.0e-6);
		true
	});
	morph.refresh(|_, _, _| panic!("same weights uploaded twice"));
}

fn import_skin_fixture(
	joint_count: usize,
	joints: &[[u8; 8]],
	use_second_set: bool,
) -> (PreparedModel, Vec<ImportDiagnostic>) {
	use serde_json::json;

	let count = joints.len();
	let mut buffer = vec![0u8; count * 12];
	let mut views = vec![json!({"buffer": 0, "byteOffset": 0, "byteLength": count * 12})];
	let mut accessors = vec![json!({
		"bufferView": 0, "componentType": 5126, "count": count, "type": "VEC3",
		"min":[0.0, 0.0, 0.0], "max":[0.0, 0.0, 0.0]
	})];
	let mut attributes = json!({"POSITION": 0});
	for set in 0..if use_second_set { 2 } else { 1 } {
		let base = set * 4;
		let joint_values = joints
			.iter()
			.flat_map(|row| row[base..base + 4].iter().copied());
		let weight = if use_second_set {
			[32; 4]
		} else {
			[255, 0, 0, 0]
		};
		for (semantic, normalized, values) in [
			(
				format!("JOINTS_{set}"),
				false,
				joint_values.collect::<Vec<_>>(),
			),
			(format!("WEIGHTS_{set}"), true, weight.repeat(count)),
		] {
			let index = accessors.len();
			attributes[semantic] = json!(index);
			accessors.push(json!({
				"bufferView": index, "componentType": 5121, "normalized": normalized,
				"count": count, "type": "VEC4"
			}));
			views
				.push(json!({"buffer": 0, "byteOffset": buffer.len(), "byteLength": values.len()}));
			buffer.extend(values);
		}
	}
	let joint_nodes: Vec<_> = (1..=joint_count).collect();
	let scene_nodes: Vec<_> = (0..=joint_count).collect();
	let mut nodes = vec![json!({"mesh": 0, "skin": 0})];
	nodes.extend((0..joint_count).map(|joint| json!({"name": format!("joint_{joint}")})));
	let source = json!({
		"asset": {"version": "2.0"},
		"scene": 0, "scenes": [{"nodes": scene_nodes}],
		"nodes": nodes, "skins": [{"joints": joint_nodes}],
		"meshes": [{"primitives": [{"attributes": attributes}]}],
		"buffers": [{"uri":"fixture.bin", "byteLength": buffer.len()}],
		"bufferViews": views, "accessors": accessors
	});
	let document = gltf::Gltf::from_slice(source.to_string().as_bytes())
		.unwrap()
		.document;
	let mut diagnostics = Vec::new();
	let handle = prepare_gltf_diagnosed(
		PathBuf::from("skin.gltf"),
		document,
		vec![BufferData(buffer)],
		Vec::new(),
		&mut diagnostics,
	)
	.unwrap();
	let prepared = prepared_registry().lock().unwrap().remove(&handle).unwrap();
	(prepared, diagnostics)
}

#[test]
fn gltf_70_joint_skin_remaps_only_the_referenced_palette_with_matching_inverse_binds() {
	let joints: Vec<_> = (50..70)
		.chain([69])
		.map(|joint| [joint, 0, 0, 0, 0, 0, 0, 0])
		.collect();
	let (prepared, diagnostics) = import_skin_fixture(70, &joints, false);
	assert!(diagnostics.is_empty());
	let primitive = &prepared.primitives[0];
	let palette = primitive.joint_palette.as_ref().unwrap();
	assert_eq!(palette, &(50..70).collect::<Vec<_>>());
	let mesh = primitive.mesh.as_ref().unwrap();
	assert!(mesh.cpu_influences.is_empty());
	assert!(mesh.vertices.iter().zip(joints).all(|(vertex, joints)| {
		vertex.joint_indices == [(joints[0] - 50) as f32, 0.0, 0.0, 0.0]
			&& vertex.joint_weights == [1.0, 0.0, 0.0, 0.0]
	}));
	let source = SkeletonData {
		handle: 0,
		joints: (100..170).collect(),
		joint_palette: None,
		inverse_bind_matrices: (0..70)
			.map(|joint| Mat4::from_translation(Vec3::X * joint as f32))
			.collect(),
	};
	let compact = source.remap(palette);
	assert_eq!(compact.joints, (150..170).collect::<Vec<_>>());
	assert_eq!(
		compact.inverse_bind_matrices,
		source.inverse_bind_matrices[50..70]
	);
	assert_eq!(compact.joint_palette.as_ref(), Some(palette));
}

#[test]
fn upload_reuses_compact_skeletons_only_for_the_same_source_and_ordered_palette() {
	let (mut prepared, _) = import_skin_fixture(70, &[[69, 0, 0, 0, 0, 0, 0, 0]; 3], false);
	let palette = prepared.primitives[0].joint_palette.take().unwrap();
	let other_bind = Mat4::from_translation(Vec3::X);
	prepared.skeletons.push(PreparedSkeleton {
		skin_index: 1,
		joint_source_indices: prepared.skeletons[0].joint_source_indices.clone(),
		inverse_bind_matrices: vec![other_bind; 70],
	});
	let id = next_handle();
	prepared_registry().lock().unwrap().insert(id, prepared);
	let id = begin_upload_gltf(id).unwrap();
	let mut job = upload_job_registry().lock().unwrap().remove(&id).unwrap();
	assert_eq!(initialize_upload(&mut job), UploadStep::Pending);
	while job.phase == UploadPhase::Nodes {
		assert_eq!(step_upload_node(&mut job), UploadStep::Pending);
	}
	// Skip the GPU stages and supply the per-primitive bindings directly.
	job.phase = UploadPhase::Skeletons;
	while job.phase == UploadPhase::Skeletons {
		assert_eq!(step_upload_skeleton(&mut job), UploadStep::Pending);
	}
	let loaded = job.loaded.as_mut().unwrap();
	for (skin, indices) in [
		(0, palette.clone()),
		(0, palette.clone()),
		(1, palette),
		(0, vec![68, 69]),
		(0, vec![69, 68]),
	] {
		let visual = visual3d::create(loaded.root, 0, 0);
		loaded.visuals.push(visual);
		loaded.visual_skins.insert(visual, skin);
		loaded.visual_palettes.insert(visual, indices);
	}
	let UploadStep::Complete(handle) = finalize_upload(&mut job) else {
		panic!("skin upload did not finish");
	};
	let model = registry().lock().unwrap().remove(&handle).unwrap();
	let remaps: Vec<_> = model
		.visuals
		.iter()
		.map(|&v| skeleton_for_visual(v).unwrap())
		.collect();
	assert_eq!(remaps[0], remaps[1]);
	assert_ne!(remaps[0], remaps[2]);
	assert_ne!(remaps[3], remaps[4]);
	assert_eq!(model.skeletons.len(), 2 + 4);
	let skins = animation::skeletons(&remaps);
	assert_eq!(skins[&remaps[2]].inverse_bind_matrices, [other_bind]);
	assert_eq!(skins[&remaps[3]].joints[0], skins[&remaps[4]].joints[1]);
	assert_eq!(
		model.animation_bytes,
		animation::resident_bytes(&model.skeletons, &[])
	);
	unregister_visual_skeletons(&model.visuals);
	for visual in model.visuals {
		visual3d::destroy(visual);
	}
	for skin in model.skeletons {
		assert!(animation::destroy(skin));
	}
	for node in model.nodes {
		node3d::destroy(node);
	}
}

#[test]
fn gltf_72_active_joints_emit_warning_and_preserve_all_cpu_influences() {
	let joints: Vec<_> = (0..72).map(|joint| [joint, 0, 0, 0, 0, 0, 0, 0]).collect();
	let (prepared, diagnostics) = import_skin_fixture(72, &joints, false);
	let mesh = prepared.primitives[0].mesh.as_ref().unwrap();
	assert!(prepared.primitives[0].joint_palette.is_none());
	assert_eq!(diagnostics.len(), 1);
	assert_eq!(diagnostics[0].code, "SKIN_CPU_FALLBACK");
	assert_eq!(diagnostics[0].severity, "warning");
	assert!(mesh
		.vertices
		.iter()
		.all(|vertex| vertex.joint_weights == [0.0; 4]));
	assert_eq!(mesh.cpu_influences[71].joints[0], 71);
	let mut output = Vec::new();
	let matrices: Vec<_> = (0..72)
		.map(|joint| Mat4::from_translation(Vec3::X * joint as f32))
		.collect();
	skinning::skin_vertices_into(&mesh.vertices, &mesh.cpu_influences, &matrices, &mut output);
	assert_eq!(output[71].position, [71.0, 0.0, 0.0]);
}

#[test]
fn gltf_eight_influences_are_normalized_and_cpu_skinning_composes_with_morphs() {
	let (prepared, diagnostics) = import_skin_fixture(8, &[[0, 1, 2, 3, 4, 5, 6, 7]; 3], true);
	assert_eq!(diagnostics[0].code, "SKIN_CPU_FALLBACK");
	let influence = prepared.primitives[0].mesh.as_ref().unwrap().cpu_influences[0];
	assert_eq!(influence.joints, [0, 1, 2, 3, 4, 5, 6, 7]);
	assert_eq!(influence.weights, [0.125; 8]);
	let (invalid, _) = import_skin_fixture(8, &[[0, 1, 2, 255, 4, 5, 6, 255]; 3], true);
	let sanitized = invalid.primitives[0].mesh.as_ref().unwrap().cpu_influences[0];
	assert_eq!(sanitized.weights[3], 0.0);
	assert_eq!(sanitized.weights[7], 0.0);
	assert!((sanitized.weights.iter().sum::<f32>() - 1.0).abs() < 1.0e-6);

	let node = node3d::create();
	let joints: Vec<_> = (0..8)
		.map(|index| {
			let joint = node3d::create();
			node3d::set_position(joint, Vec3::X * index as f32);
			node3d::set_rotation(
				joint,
				Quaternion::from_rotation_z(std::f32::consts::FRAC_PI_2),
			);
			joint
		})
		.collect();
	let skeleton = animation::create(AnimationData::Skeleton(SkeletonData {
		handle: 0,
		joints: joints.clone(),
		joint_palette: None,
		inverse_bind_matrices: vec![Mat4::IDENTITY; 8],
	}));
	let mut morph = sample_morph(vec![influence]);
	morph.cpu_skin = Some(CpuSkinInstance {
		node,
		skeleton,
		joint_worlds: HashMap::new(),
		last_matrices: Vec::new(),
		matrices: Vec::new(),
		vertices: Vec::new(),
	});
	morph.weights[0] = 0.5;
	let assert_upload =
		|expected_x: f32, vertices: &[Vertex], rebuild_joints: bool| {
			let vertex = vertices[0];
			assert!(!rebuild_joints);
			assert!(Vec3::from_array(vertex.position)
				.abs_diff_eq(Vec3::new(expected_x, 2.0, 0.0), 1.0e-6));
			assert!(Vec3::from_array(vertex.normal).abs_diff_eq(Vec3::Y, 1.0e-6));
			assert!(Vec4::from_array(vertex.tangent)
				.abs_diff_eq(Vec4::new(-1.0, 0.0, 0.0, -1.0), 1.0e-6));
			assert_eq!(vertex.joint_weights, [0.0; 4]);
			true
		};
	morph.refresh(|_, vertices, rebuild_joints| assert_upload(3.5, vertices, rebuild_joints));
	morph.refresh(|_, _, _| panic!("unchanged CPU skin and morph uploaded twice"));
	node3d::set_position(joints[7], Vec3::X * 15.0);
	morph.refresh(|_, vertices, rebuild_joints| assert_upload(4.5, vertices, rebuild_joints));
	animation::destroy(skeleton);
	for handle in joints.into_iter().chain([node]) {
		node3d::destroy(handle);
	}
}

// Cargo's standalone test executable does not link bgfx. The rig uses no GPU
// mesh, and deformation tests inject an uploader that inspects the CPU vertices.
mod headless_bgfx {
	use crate::bgfx_rs::bgfx_sys::{bgfx_dynamic_vertex_buffer_handle_t, bgfx_memory_t};
	use std::ffi::c_void;

	#[no_mangle]
	extern "C" fn bgfx_copy(_: *const c_void, _: u32) -> *const bgfx_memory_t {
		unreachable!("animation unit tests do not use a bgfx context")
	}

	#[no_mangle]
	extern "C" fn bgfx_update_dynamic_vertex_buffer(
		_: bgfx_dynamic_vertex_buffer_handle_t,
		_: u32,
		_: *const bgfx_memory_t,
	) {
		unreachable!("animation unit tests do not submit to bgfx")
	}
}

#[test]
fn ffi_event_drain_is_ordered_length_aware_and_reentrant() {
	use crate::dora_3d::c_api::dora_3d_model_drain_events;
	use std::ffi::{c_char, c_void};

	struct Context {
		instance: Dora3DHandle,
		events: Vec<(u8, String, String)>,
	}
	extern "C" fn sink(
		context: *mut c_void,
		kind: u8,
		clip: *const c_char,
		clip_len: usize,
		marker: *const c_char,
		marker_len: usize,
	) {
		unsafe {
			let context = &mut *context.cast::<Context>();
			let read = |ptr: *const c_char, len| {
				String::from_utf8(std::slice::from_raw_parts(ptr.cast(), len).to_vec()).unwrap()
			};
			assert_eq!(get_elapsed_instance(context.instance), 1.0);
			context
				.events
				.push((kind, read(clip, clip_len), read(marker, marker_len)));
		}
	}
	let rig = Rig::new();
	assert!(add_animation_event_instance(
		rig.instance,
		"Walk",
		0.5,
		"cleared"
	));
	clear_animation_events_instance(rig.instance, "Walk");
	assert!(add_animation_event_instance(
		rig.instance,
		"Walk",
		1.0,
		"落地"
	));
	rig.play("Walk", false, 0.0);
	assert!(!rig.tick(1.0));
	let mut context = Context {
		instance: rig.instance,
		events: Vec::new(),
	};
	dora_3d_model_drain_events(
		rig.instance,
		(&mut context as *mut Context).cast(),
		Some(sink),
	);
	assert_eq!(
		context.events,
		[
			(2, "Walk".into(), "落地".into()),
			(0, "Walk".into(), String::new()),
		]
	);
	assert!(drain_events_instance(rig.instance).is_empty());
	assert!(!rig.tick(0.5));
	assert!(drain_events_instance(rig.instance).is_empty());
}

#[test]
fn offscreen_animation_keeps_events_and_applies_the_pending_final_pose_on_reentry() {
	use crate::dora_3d::renderer3d;
	let rig = Rig::new();
	let instance = rig.instance;
	super::instance_playback::edit_instance(instance, |m| m.visuals.push(rig.node));
	let record = |visible| renderer3d::test_record_instance_visibility(rig.node, visible);
	set_update_when_visible(instance, true);
	rig.play("Walk", false, 0.0);
	rig.pose(5.0, 0.6);
	assert!(update_when_visible(instance));
	assert!(add_animation_event_instance(
		instance, "Walk", 0.25, "footstep"
	));
	record(false);
	assert!(rig.tick(0.5));
	rig.pose(5.0, 0.6);
	assert_eq!(get_elapsed_instance(instance), 0.5);
	assert_eq!(
		drain_events_instance(instance),
		[PlaybackEvent::Marker("Walk".into(), "footstep".into()),]
	);
	assert!(
		rig.tick(0.5),
		"the last pose must remain pending even after Once completes"
	);
	rig.pose(5.0, 0.6);
	assert_eq!(
		drain_events_instance(instance),
		[PlaybackEvent::End("Walk".into())]
	);
	record(true);
	assert!(!rig.tick(0.0));
	rig.pose(9.0, 1.0);
	set_update_when_visible(instance, false);
	assert!(!update_when_visible(instance));
	renderer3d::track_instance_visibility(rig.node, &[rig.node], false);
}

#[test]
fn culled_root_motion_matches_full_rate_without_sampling_the_visual_pose() {
	use super::instance_playback::edit_instance;
	let regular = Rig::new();
	let hidden = Rig::new();
	for rig in [&regular, &hidden] {
		edit_instance(rig.instance, |m| {
			m.node_slots_by_name.insert("root".into(), 0);
			assert!(m.set_root_motion("root", true, false, false));
		});
		rig.play("Walk", true, 0.0);
	}
	set_update_when_visible(hidden.instance, true);
	node3d::set_visible(hidden.node, false);
	let delta = |rig: &Rig| {
		read_instance(rig.instance, |m| {
			m.mixer.root_motion.as_ref().unwrap().delta.0
		})
		.unwrap()
	};
	for step in [0.125, 0.25, 0.75, 1.125, 0.10] {
		regular.tick(step);
		hidden.tick(step);
		assert!(delta(&regular).abs_diff_eq(delta(&hidden), 1.0e-5));
		hidden.pose(1.0, 0.6);
	}
	node3d::set_visible(hidden.node, true);
	regular.tick(0.1);
	hidden.tick(0.1);
	assert!(delta(&regular).abs_diff_eq(delta(&hidden), 1.0e-5));
	let weight = read_instance(regular.instance, |state| {
		state.deform_instances[0].weights[0]
	})
	.unwrap();
	hidden.pose(1.0, weight);
}
