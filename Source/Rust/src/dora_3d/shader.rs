use super::light3d::DrawLights;
use super::material::{self, MaterialType};
use super::mesh;
use super::profile3d;
use super::renderer3d::ViewRenderState;
use super::texture;
use super::types::{mat4_to_bgfx_array, Aabb, Mat4, Vec3, Vec4};
use super::{next_handle, Dora3DHandle};
use crate::bgfx_rs::bgfx_sys;
use crate::Content;
use image::GenericImageView;
use std::collections::{HashMap, VecDeque};
use std::f32::consts::PI;
use std::ffi::CString;
use std::os::raw::c_char;
use std::path::Path;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Mutex, OnceLock};
use std::time::Instant;
use std::{mem::MaybeUninit, ptr};

pub const MAX_JOINTS: usize = 64;
const DEFAULT_IRRADIANCE_SIZE: u16 = 8;
const DEFAULT_PREFILTER_SIZE: u16 = 32;
const DEFAULT_PREFILTER_MIPS: u8 = 5;
const UV_INVERSED: [f32; 4] = [0.0, 1.0, 0.0, 0.0];
const IRRADIANCE_SAMPLE_COUNT: u32 = 64;
const PREFILTER_SAMPLE_COUNT: u32 = 64;
#[repr(C)]
#[derive(Debug, Clone, Copy)]
struct JointUniforms {
	matrices: [f32; 16 * MAX_JOINTS],
}

#[derive(Debug, Clone, Copy)]
pub struct ShaderPrograms {
	pub unlit: bgfx_sys::bgfx_program_handle_t,
	pub lambert: bgfx_sys::bgfx_program_handle_t,
	pub simple_pbr: bgfx_sys::bgfx_program_handle_t,
	pub base_color_pbr: bgfx_sys::bgfx_program_handle_t,
	pub base_color_normal_pbr: bgfx_sys::bgfx_program_handle_t,
	pub base_color_mr_pbr: bgfx_sys::bgfx_program_handle_t,
	pub base_color_normal_mr_pbr: bgfx_sys::bgfx_program_handle_t,
	pub standard_pbr: bgfx_sys::bgfx_program_handle_t,
	pub sheen_roughness: bgfx_sys::bgfx_program_handle_t,
	pub thickness_sheen: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub single_mask: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub single_nmr: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub single_standard: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub mask_base: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub mask_shadow: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub opaque_nmr: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub rigid_shadow: bgfx_sys::bgfx_program_handle_t,
	#[cfg(target_os = "android")]
	pub opaque_shadow: bgfx_sys::bgfx_program_handle_t,
	pub shadow: bgfx_sys::bgfx_program_handle_t,
}

#[derive(Debug)]
struct ShaderState {
	programs: ShaderPrograms,
	u_camera_proj: bgfx_sys::bgfx_uniform_handle_t,
	u_model_inst: bgfx_sys::bgfx_uniform_handle_t,
	u_normal_model: bgfx_sys::bgfx_uniform_handle_t,
	u_uv: bgfx_sys::bgfx_uniform_handle_t,
	u_model_color: bgfx_sys::bgfx_uniform_handle_t,
	u_uv_inversed: bgfx_sys::bgfx_uniform_handle_t,
	u_view_pos: bgfx_sys::bgfx_uniform_handle_t,
	u_env_diffuse: bgfx_sys::bgfx_uniform_handle_t,
	u_env_specular: bgfx_sys::bgfx_uniform_handle_t,
	u_pbr_params: bgfx_sys::bgfx_uniform_handle_t,
	u_directional_light_direction: bgfx_sys::bgfx_uniform_handle_t,
	u_directional_light_color: bgfx_sys::bgfx_uniform_handle_t,
	u_directional_light2_direction: bgfx_sys::bgfx_uniform_handle_t,
	u_directional_light2_color: bgfx_sys::bgfx_uniform_handle_t,
	u_point_light_position_range: bgfx_sys::bgfx_uniform_handle_t,
	u_point_light_color_intensity: bgfx_sys::bgfx_uniform_handle_t,
	u_spot_light_position_range: bgfx_sys::bgfx_uniform_handle_t,
	u_spot_light_direction_inner: bgfx_sys::bgfx_uniform_handle_t,
	u_spot_light_color_outer: bgfx_sys::bgfx_uniform_handle_t,
	u_overflow_light_sh: bgfx_sys::bgfx_uniform_handle_t,
	u_shadow_matrix: bgfx_sys::bgfx_uniform_handle_t,
	u_shadow_matrix_far: bgfx_sys::bgfx_uniform_handle_t,
	u_shadow_params: bgfx_sys::bgfx_uniform_handle_t,
	u_shadow_params2: bgfx_sys::bgfx_uniform_handle_t,
	u_fog_color_density: bgfx_sys::bgfx_uniform_handle_t,
	u_fog_params: bgfx_sys::bgfx_uniform_handle_t,
	u_fog_sun_color: bgfx_sys::bgfx_uniform_handle_t,
	u_emissive_scaling: bgfx_sys::bgfx_uniform_handle_t,
	u_soft_particle_param: bgfx_sys::bgfx_uniform_handle_t,
	u_reconstruction_param1: bgfx_sys::bgfx_uniform_handle_t,
	u_reconstruction_param2: bgfx_sys::bgfx_uniform_handle_t,
	u_uv_inversed_back: bgfx_sys::bgfx_uniform_handle_t,
	u_misc_flags: bgfx_sys::bgfx_uniform_handle_t,
	s_base_color: bgfx_sys::bgfx_uniform_handle_t,
	s_metallic_roughness: bgfx_sys::bgfx_uniform_handle_t,
	s_normal: bgfx_sys::bgfx_uniform_handle_t,
	s_emissive: bgfx_sys::bgfx_uniform_handle_t,
	s_occlusion: bgfx_sys::bgfx_uniform_handle_t,
	s_clearcoat: bgfx_sys::bgfx_uniform_handle_t,
	s_clearcoat_roughness: bgfx_sys::bgfx_uniform_handle_t,
	s_clearcoat_normal: bgfx_sys::bgfx_uniform_handle_t,
	s_irradiance: bgfx_sys::bgfx_uniform_handle_t,
	s_prefilter: bgfx_sys::bgfx_uniform_handle_t,
	s_shadow_map: bgfx_sys::bgfx_uniform_handle_t,
	s_specular: bgfx_sys::bgfx_uniform_handle_t,
	s_specular_color: bgfx_sys::bgfx_uniform_handle_t,
	s_transmission: bgfx_sys::bgfx_uniform_handle_t,
	s_thickness: bgfx_sys::bgfx_uniform_handle_t,
	s_thickness_sheen: bgfx_sys::bgfx_uniform_handle_t,
	s_sheen_color: bgfx_sys::bgfx_uniform_handle_t,
	s_sheen_roughness: bgfx_sys::bgfx_uniform_handle_t,
	u_joints: bgfx_sys::bgfx_uniform_handle_t,
	_white_texture: Dora3DHandle,
	white_texture_bgfx: bgfx_sys::bgfx_texture_handle_t,
	_black_texture: Dora3DHandle,
	black_texture_bgfx: bgfx_sys::bgfx_texture_handle_t,
	_flat_normal_texture: Dora3DHandle,
	flat_normal_texture_bgfx: bgfx_sys::bgfx_texture_handle_t,
	_irradiance_texture: Dora3DHandle,
	irradiance_texture_bgfx: bgfx_sys::bgfx_texture_handle_t,
	_prefilter_texture: Dora3DHandle,
	prefilter_texture_bgfx: bgfx_sys::bgfx_texture_handle_t,
}

static SHADER_STATE: OnceLock<ShaderState> = OnceLock::new();
static SHADER_RESOURCES_CLEANED: AtomicBool = AtomicBool::new(false);

#[derive(Debug)]
struct EquirectEnvironment {
	width: u32,
	height: u32,
	pixels: Vec<Vec3>,
}

#[derive(Debug, Clone)]
struct CubeFaceMip {
	side: u8,
	mip: u8,
	size: u16,
	pixels: Vec<[f32; 4]>,
}

#[derive(Debug, Clone)]
struct GeneratedEnvironment {
	irradiance: Vec<CubeFaceMip>,
	prefilter: Vec<CubeFaceMip>,
}

#[derive(Debug)]
struct PreparedCubeFaceMip {
	side: u8,
	mip: u8,
	size: u16,
	rgba16f: Vec<u8>,
	rgba8: Vec<u8>,
}

#[derive(Debug)]
struct PreparedEnvironment {
	path: String,
	irradiance: VecDeque<PreparedCubeFaceMip>,
	prefilter: VecDeque<PreparedCubeFaceMip>,
}

#[derive(Debug, Clone, Copy)]
struct EnvironmentTextures {
	irradiance: Dora3DHandle,
	irradiance_texture: bgfx_sys::bgfx_texture_handle_t,
	prefilter: Dora3DHandle,
	prefilter_texture: bgfx_sys::bgfx_texture_handle_t,
}

#[derive(Debug)]
pub struct ShadowMap {
	native_depth: bool,
	cached: Option<super::renderer3d::ShadowSnapshot>,
	pub frame_buffer: bgfx_sys::bgfx_frame_buffer_handle_t,
	pub texture: bgfx_sys::bgfx_texture_handle_t,
	pub width: u16,
	pub height: u16,
}

#[derive(Debug, Clone, Copy)]
pub struct ShadowDrawState {
	pub native_depth: bool,
	pub matrix: Mat4,
	pub far_matrix: Mat4,
	pub texture: bgfx_sys::bgfx_texture_handle_t,
	pub bias: f32,
	pub normal_bias: f32,
	pub filter_step: f32,
	pub far_filter_step: f32,
	pub fade_start: f32,
	pub fade_end: f32,
	pub cascade_count: u8,
}

#[derive(Debug, Clone, Copy)]
pub struct ViewFogSettings {
	pub color: Vec3,
	pub density: f32,
	pub start: f32,
	pub height_falloff: f32,
	pub height_base: f32,
	pub sun_color: Vec3,
	pub sun_scattering: f32,
	pub max_opacity: f32,
}

impl Default for ViewFogSettings {
	fn default() -> Self {
		Self {
			color: Vec3::ZERO,
			density: 0.0,
			start: 0.0,
			height_falloff: 0.0,
			height_base: 0.0,
			sun_color: Vec3::ONE,
			sun_scattering: 0.0,
			max_opacity: 0.96,
		}
	}
}

#[derive(Debug, Clone, Copy, Default)]
struct ViewRenderOptions {
	hdr_output: bool,
	fog: ViewFogSettings,
}

fn view_render_options() -> &'static Mutex<HashMap<bgfx_sys::bgfx_view_id_t, ViewRenderOptions>> {
	static OPTIONS: OnceLock<Mutex<HashMap<bgfx_sys::bgfx_view_id_t, ViewRenderOptions>>> =
		OnceLock::new();
	OPTIONS.get_or_init(|| Mutex::new(HashMap::new()))
}

pub fn set_view_hdr_output(view_id: bgfx_sys::bgfx_view_id_t, enabled: bool) {
	let mut options = view_render_options().lock().unwrap();
	options.entry(view_id).or_default().hdr_output = enabled;
}

pub fn set_view_fog(view_id: bgfx_sys::bgfx_view_id_t, fog: ViewFogSettings) {
	let mut options = view_render_options().lock().unwrap();
	options.entry(view_id).or_default().fog = fog;
}

pub fn clear_view_fog(view_id: bgfx_sys::bgfx_view_id_t) {
	let mut options = view_render_options().lock().unwrap();
	options.entry(view_id).or_default().fog = ViewFogSettings::default();
}

fn render_options_for_view(view_id: bgfx_sys::bgfx_view_id_t) -> ViewRenderOptions {
	view_render_options()
		.lock()
		.unwrap()
		.get(&view_id)
		.copied()
		.unwrap_or_default()
}

impl Drop for ShadowMap {
	fn drop(&mut self) {
		if self.frame_buffer.idx != u16::MAX {
			unsafe { bgfx_sys::bgfx_destroy_frame_buffer(self.frame_buffer) };
		}
	}
}

fn shadow_maps() -> &'static Mutex<HashMap<Dora3DHandle, ShadowMap>> {
	static MAPS: OnceLock<Mutex<HashMap<Dora3DHandle, ShadowMap>>> = OnceLock::new();
	MAPS.get_or_init(|| Mutex::new(HashMap::new()))
}

fn ensure_shadow_map(
	root: Dora3DHandle,
	native_depth: bool,
	width: u16,
	height: u16,
) -> Option<(
	bgfx_sys::bgfx_frame_buffer_handle_t,
	bgfx_sys::bgfx_texture_handle_t,
	Option<super::renderer3d::ShadowSnapshot>,
)> {
	let mut maps = shadow_maps().lock().unwrap();
	let recreate = maps
		.get(&root)
		.map(|map| map.width != width || map.height != height || map.native_depth != native_depth)
		.unwrap_or(true);
	if recreate {
		maps.remove(&root);
		let flags = bgfx_sys::BGFX_TEXTURE_RT as u64
			| bgfx_sys::BGFX_SAMPLER_U_CLAMP as u64
			| bgfx_sys::BGFX_SAMPLER_V_CLAMP as u64
			| bgfx_sys::BGFX_SAMPLER_MIN_POINT as u64
			| bgfx_sys::BGFX_SAMPLER_MAG_POINT as u64;
		let create = |format, flags| unsafe {
			bgfx_sys::bgfx_create_texture_2d(
				width, height, false, 1, format, flags, std::ptr::null(),
			)
		};
		let depth_flags = if native_depth {
			flags | bgfx_sys::BGFX_SAMPLER_MIP_POINT as u64
		} else {
			bgfx_sys::BGFX_TEXTURE_RT as u64
		};
		let depth = create(bgfx_sys::BGFX_TEXTURE_FORMAT_D24S8, depth_flags);
		if depth.idx == u16::MAX {
			return None;
		}
		let sampled = if native_depth {
			depth
		} else {
			let color = create(bgfx_sys::BGFX_TEXTURE_FORMAT_RGBA8, flags);
			if color.idx == u16::MAX {
				unsafe { bgfx_sys::bgfx_destroy_texture(depth) };
				return None;
			}
			color
		};
		let handles = [sampled, depth];
		let attachments = if native_depth {
			&handles[..1]
		} else {
			&handles[..]
		};
		let frame_buffer = unsafe {
			bgfx_sys::bgfx_create_frame_buffer_from_handles(
				attachments.len() as u8,
				attachments.as_ptr(),
				true,
			)
		};
		if frame_buffer.idx == u16::MAX {
			unsafe {
				for &attachment in attachments {
					bgfx_sys::bgfx_destroy_texture(attachment);
				}
			}
			return None;
		}
		maps.insert(
			root,
			ShadowMap {
				cached: None,
				frame_buffer,
				native_depth,
				texture: sampled,
				width,
				height,
			},
		);
	}
	maps.get_mut(&root)
		.map(|map| (map.frame_buffer, map.texture, map.cached.take()))
}

pub fn store_shadow_snapshot(root: Dora3DHandle, snapshot: super::renderer3d::ShadowSnapshot) {
	if let Some(map) = shadow_maps().lock().unwrap().get_mut(&root) {
		map.cached = Some(snapshot);
	}
}

pub fn prepare_shadow_map(
	root: Dora3DHandle,
	native_depth: bool,
	view_id: bgfx_sys::bgfx_view_id_t,
	size: u16,
) -> Option<(
	bgfx_sys::bgfx_texture_handle_t,
	Option<super::renderer3d::ShadowSnapshot>,
)> {
	let (frame_buffer, texture, previous) = ensure_shadow_map(root, native_depth, size, size)?;
	let mut clear = bgfx_sys::BGFX_CLEAR_DEPTH | bgfx_sys::BGFX_CLEAR_STENCIL;
	if !native_depth {
		clear |= bgfx_sys::BGFX_CLEAR_COLOR;
	}
	unsafe {
		bgfx_sys::bgfx_set_view_rect(view_id, 0, 0, size, size);
		bgfx_sys::bgfx_set_view_frame_buffer(view_id, frame_buffer);
		bgfx_sys::bgfx_set_view_clear(
			view_id,
			clear as u16,
			0xffff_ffff,
			1.0,
			0,
		);
	}
	Some((texture, previous))
}

pub fn prepare_shadow_map_cascades(
	root: Dora3DHandle,
	clear_view_id: bgfx_sys::bgfx_view_id_t,
	near_view_id: bgfx_sys::bgfx_view_id_t,
	far_view_id: bgfx_sys::bgfx_view_id_t,
	size: u16,
) -> Option<(bgfx_sys::bgfx_texture_handle_t, u16, u16)> {
	let tile_size = size.min(2048);
	let width = tile_size * 2;
	let height = tile_size;
	let (frame_buffer, texture, _) = ensure_shadow_map(root, false, width, height)?;
	unsafe {
		bgfx_sys::bgfx_set_view_rect(clear_view_id, 0, 0, width, height);
		bgfx_sys::bgfx_set_view_frame_buffer(clear_view_id, frame_buffer);
		bgfx_sys::bgfx_set_view_clear(
			clear_view_id,
			(bgfx_sys::BGFX_CLEAR_COLOR | bgfx_sys::BGFX_CLEAR_DEPTH | bgfx_sys::BGFX_CLEAR_STENCIL)
				as u16,
			0xffff_ffff,
			1.0,
			0,
		);
		bgfx_sys::bgfx_touch(clear_view_id);

		bgfx_sys::bgfx_set_view_rect(near_view_id, 0, 0, tile_size, height);
		bgfx_sys::bgfx_set_view_frame_buffer(near_view_id, frame_buffer);
		bgfx_sys::bgfx_set_view_clear(near_view_id, bgfx_sys::BGFX_CLEAR_NONE as u16, 0, 1.0, 0);

		bgfx_sys::bgfx_set_view_rect(far_view_id, tile_size, 0, tile_size, height);
		bgfx_sys::bgfx_set_view_frame_buffer(far_view_id, frame_buffer);
		bgfx_sys::bgfx_set_view_clear(far_view_id, bgfx_sys::BGFX_CLEAR_NONE as u16, 0, 1.0, 0);
	}
	Some((texture, tile_size, height))
}

pub fn remove_shadow_map(root: Dora3DHandle) {
	shadow_maps().lock().unwrap().remove(&root);
}

pub fn clear_shadow_maps() {
	shadow_maps().lock().unwrap().clear();
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum EnvironmentUploadPhase {
	CreateIrradiance,
	UploadIrradiance,
	CreatePrefilter,
	UploadPrefilter,
	Finalize,
}

#[derive(Debug)]
struct EnvironmentUploadJob {
	prepared: PreparedEnvironment,
	phase: EnvironmentUploadPhase,
	irradiance: Option<(Dora3DHandle, bool)>,
	prefilter: Option<(Dora3DHandle, bool)>,
	face_x: u16,
	face_y: u16,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EnvironmentUploadStep {
	Pending,
	Complete,
	Failed,
}

#[derive(Debug, Clone)]
struct EnvironmentSettings {
	diffuse_intensity: f32,
	specular_intensity: f32,
	exposure: f32,
}

impl Default for EnvironmentSettings {
	fn default() -> Self {
		Self {
			diffuse_intensity: 1.0,
			specular_intensity: 1.0,
			exposure: 1.0,
		}
	}
}

#[derive(Debug, Clone)]
struct ViewEnvironment {
	settings: EnvironmentSettings,
	textures: EnvironmentTextures,
}

fn invalid_program() -> bgfx_sys::bgfx_program_handle_t {
	bgfx_sys::bgfx_program_handle_t { idx: u16::MAX }
}

fn invalid_uniform() -> bgfx_sys::bgfx_uniform_handle_t {
	bgfx_sys::bgfx_uniform_handle_t { idx: u16::MAX }
}

fn create_uniform(
	name: &str,
	uniform_type: bgfx_sys::bgfx_uniform_type_t,
	count: u16,
) -> bgfx_sys::bgfx_uniform_handle_t {
	let Ok(name) = CString::new(name) else {
		return invalid_uniform();
	};
	unsafe { bgfx_sys::bgfx_create_uniform(name.as_ptr(), uniform_type, count) }
}

extern "C" {
	fn dora_create_builtin_shader(name: *const c_char, renderer_type: u32) -> u16;
}

fn create_builtin_shader(name: &str) -> bgfx_sys::bgfx_shader_handle_t {
	let Ok(name) = CString::new(name) else {
		return bgfx_sys::bgfx_shader_handle_t { idx: u16::MAX };
	};
	let renderer = unsafe { bgfx_sys::bgfx_get_renderer_type() };
	let idx = unsafe { dora_create_builtin_shader(name.as_ptr(), renderer as u32) };
	bgfx_sys::bgfx_shader_handle_t { idx }
}

fn create_builtin_program(
	vertex_shader: &str,
	fragment_shader: &str,
) -> bgfx_sys::bgfx_program_handle_t {
	let vertex_shader = create_builtin_shader(vertex_shader);
	if vertex_shader.idx == u16::MAX {
		return invalid_program();
	}
	let fragment_shader = create_builtin_shader(fragment_shader);
	if fragment_shader.idx == u16::MAX {
		unsafe {
			bgfx_sys::bgfx_destroy_shader(vertex_shader);
		}
		return invalid_program();
	}
	unsafe { bgfx_sys::bgfx_create_program(vertex_shader, fragment_shader, true) }
}

fn create_white_texture() -> Dora3DHandle {
	texture::create_rgba8(
		1,
		1,
		&[255, 255, 255, 255],
		bgfx_sys::BGFX_SAMPLER_NONE as u64,
		Some("Dora3D White"),
	)
	.unwrap_or(0)
}

fn create_solid_texture(rgba: [u8; 4], name: &str) -> Dora3DHandle {
	texture::create_rgba8(1, 1, &rgba, bgfx_sys::BGFX_SAMPLER_NONE as u64, Some(name)).unwrap_or(0)
}

fn cube_direction(side: u8, x: u16, y: u16, size: u16) -> Vec3 {
	let s = (2.0 * (x as f32 + 0.5) / size as f32) - 1.0;
	let t = (2.0 * (y as f32 + 0.5) / size as f32) - 1.0;
	match side {
		0 => Vec3::new(1.0, -t, -s),
		1 => Vec3::new(-1.0, -t, s),
		2 => Vec3::new(s, 1.0, t),
		3 => Vec3::new(s, -1.0, -t),
		4 => Vec3::new(s, -t, 1.0),
		_ => Vec3::new(-s, -t, -1.0),
	}
	.normalize_or_zero()
}

fn linear_to_byte(value: f32) -> u8 {
	(value.clamp(0.0, 1.0) * 255.0).round() as u8
}

fn srgb_to_linear_component(value: f32) -> f32 {
	if value <= 0.04045 {
		value / 12.92
	} else {
		((value + 0.055) / 1.055).powf(2.4)
	}
}

fn soft_box(direction: Vec3, center: Vec3, half_width: f32, half_height: f32) -> f32 {
	let forward = center.normalize();
	let up_hint = if forward.y.abs() > 0.95 {
		Vec3::Z
	} else {
		Vec3::Y
	};
	let right = up_hint.cross(forward).normalize_or_zero();
	let up = forward.cross(right).normalize_or_zero();
	let projected = direction / direction.dot(forward).max(0.000_001);
	let x = projected.dot(right);
	let y = projected.dot(up);
	let edge_x = (1.0 - (x.abs() / half_width).powf(4.0)).clamp(0.0, 1.0);
	let edge_y = (1.0 - (y.abs() / half_height).powf(4.0)).clamp(0.0, 1.0);
	edge_x * edge_y
}

fn environment_color(direction: Vec3, roughness: f32) -> Vec3 {
	let sky = Vec3::new(0.55, 0.62, 0.72);
	let horizon = Vec3::new(0.78, 0.74, 0.68);
	let ground = Vec3::new(0.06, 0.055, 0.05);
	let y = direction.y.clamp(-1.0, 1.0);
	let mut color = if y >= 0.0 {
		sky.lerp(horizon, (1.0 - y).powf(2.0) * 0.35)
	} else {
		ground.lerp(horizon * 0.18, (1.0 + y).powf(2.0) * 0.25)
	};
	let sharpness = 1.0 - roughness * 0.65;
	color += Vec3::new(1.0, 0.96, 0.88)
		* soft_box(direction, Vec3::new(0.0, 0.02, 1.0), 0.72, 0.42)
		* 7.5 * sharpness;
	color += Vec3::new(1.0, 0.92, 0.78)
		* soft_box(direction, Vec3::new(-0.45, 0.35, 0.88), 0.18, 0.42)
		* 7.0 * sharpness;
	color += Vec3::new(0.55, 0.72, 1.0)
		* soft_box(direction, Vec3::new(0.62, 0.2, 0.76), 0.12, 0.32)
		* 5.0 * sharpness;
	color += Vec3::new(1.0, 0.96, 0.88)
		* soft_box(direction, Vec3::new(0.0, 0.9, 0.25), 0.55, 0.16)
		* 3.0 * sharpness;
	let sun_dir = Vec3::new(0.28, 0.68, 0.68).normalize();
	let sun = direction
		.dot(sun_dir)
		.max(0.0)
		.powf(256.0 / (1.0 + roughness * 48.0));
	color += Vec3::new(1.0, 0.86, 0.58) * sun * 8.0 * sharpness;
	let gray = Vec3::splat(color.dot(Vec3::new(0.2126, 0.7152, 0.0722)));
	color.lerp(gray, roughness * 0.45)
}

fn sample_environment(direction: Vec3) -> Vec3 {
	environment_color(direction.normalize_or_zero(), 0.0)
}

fn equirect_uv(direction: Vec3) -> (f32, f32) {
	let direction = direction.normalize_or_zero();
	let u = 0.5 + direction.z.atan2(direction.x) / (2.0 * PI);
	let v = 0.5 - direction.y.asin() / PI;
	(u.fract(), v.clamp(0.0, 1.0))
}

fn sample_equirect_environment(environment: &EquirectEnvironment, direction: Vec3) -> Vec3 {
	if environment.width == 0 || environment.height == 0 || environment.pixels.is_empty() {
		return sample_environment(direction);
	}
	let (u, v) = equirect_uv(direction);
	let x = u * environment.width as f32 - 0.5;
	let y = v * environment.height as f32 - 0.5;
	let x0 = x.floor() as i32;
	let y0 = y.floor() as i32;
	let tx = x - x0 as f32;
	let ty = y - y0 as f32;
	let fetch = |x: i32, y: i32| {
		let width = environment.width as i32;
		let height = environment.height as i32;
		let x = x.rem_euclid(width) as u32;
		let y = y.clamp(0, height - 1) as u32;
		environment.pixels[(y * environment.width + x) as usize]
	};
	let c00 = fetch(x0, y0);
	let c10 = fetch(x0 + 1, y0);
	let c01 = fetch(x0, y0 + 1);
	let c11 = fetch(x0 + 1, y0 + 1);
	c00.lerp(c10, tx).lerp(c01.lerp(c11, tx), ty)
}

fn environment_cache() -> &'static Mutex<HashMap<String, EnvironmentTextures>> {
	static CACHE: OnceLock<Mutex<HashMap<String, EnvironmentTextures>>> = OnceLock::new();
	CACHE.get_or_init(|| Mutex::new(HashMap::new()))
}

fn prepared_environment_registry() -> &'static Mutex<HashMap<Dora3DHandle, PreparedEnvironment>> {
	static REGISTRY: OnceLock<Mutex<HashMap<Dora3DHandle, PreparedEnvironment>>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(HashMap::new()))
}

fn environment_upload_job_registry() -> &'static Mutex<HashMap<Dora3DHandle, EnvironmentUploadJob>>
{
	static REGISTRY: OnceLock<Mutex<HashMap<Dora3DHandle, EnvironmentUploadJob>>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(HashMap::new()))
}

fn view_environments() -> &'static Mutex<HashMap<bgfx_sys::bgfx_view_id_t, ViewEnvironment>> {
	static ENVIRONMENTS: OnceLock<Mutex<HashMap<bgfx_sys::bgfx_view_id_t, ViewEnvironment>>> =
		OnceLock::new();
	ENVIRONMENTS.get_or_init(|| Mutex::new(HashMap::new()))
}

fn resolve_content_path(path: &str) -> String {
	if Path::new(path).is_absolute() {
		return path.to_owned();
	}
	let full_path = Content::get_full_path(path);
	if full_path.is_empty() {
		path.to_owned()
	} else {
		full_path
	}
}

fn load_equirect_environment(path: &str) -> Option<EquirectEnvironment> {
	let image = image::open(path).ok()?;
	let (width, height) = image.dimensions();
	if width == 0 || height == 0 {
		return None;
	}
	let rgba = image.to_rgba32f();
	let mut pixels = Vec::with_capacity(width as usize * height as usize);
	for pixel in rgba.pixels() {
		pixels.push(Vec3::new(
			srgb_to_linear_component(pixel[0]),
			srgb_to_linear_component(pixel[1]),
			srgb_to_linear_component(pixel[2]),
		));
	}
	Some(EquirectEnvironment {
		width,
		height,
		pixels,
	})
}

pub fn prepare_environment_equirect(path: &str) -> bool {
	let resolved_path = resolve_content_path(path);
	if is_environment_cached(&resolved_path) {
		return true;
	}
	let Some(prepared) = prepare_environment_equirect_cpu(&resolved_path) else {
		return false;
	};
	let Some(job) = begin_environment_upload(prepared) else {
		return false;
	};
	loop {
		match step_environment_upload(job, u64::MAX).0 {
			EnvironmentUploadStep::Pending => continue,
			EnvironmentUploadStep::Complete => return true,
			EnvironmentUploadStep::Failed => return false,
		}
	}
}

pub fn is_environment_cached(path: &str) -> bool {
	environment_cache().lock().unwrap().contains_key(path)
}

pub fn prepare_environment_equirect_cpu(path: &str) -> Option<Dora3DHandle> {
	if path.trim().is_empty() || is_environment_cached(path) {
		return None;
	}
	let environment = load_equirect_environment(path)?;
	let generated = GeneratedEnvironment {
		irradiance: generate_cube_faces(
			DEFAULT_IRRADIANCE_SIZE,
			1,
			|side, x, y, mip_size, _roughness| {
				let direction = cube_direction(side, x, y, mip_size);
				convolve_irradiance_with(direction, |sample_direction| {
					sample_equirect_environment(&environment, sample_direction)
				})
			},
		),
		prefilter: generate_cube_faces(
			DEFAULT_PREFILTER_SIZE,
			DEFAULT_PREFILTER_MIPS,
			|side, x, y, mip_size, roughness| {
				let direction = cube_direction(side, x, y, mip_size);
				prefilter_environment_with(direction, roughness, |sample_direction| {
					sample_equirect_environment(&environment, sample_direction)
				})
			},
		),
	};
	let handle = next_handle();
	prepared_environment_registry().lock().unwrap().insert(
		handle,
		PreparedEnvironment {
			path: path.to_owned(),
			irradiance: prepare_environment_faces(generated.irradiance),
			prefilter: prepare_environment_faces(generated.prefilter),
		},
	);
	Some(handle)
}

pub fn begin_environment_upload(prepared: Dora3DHandle) -> Option<Dora3DHandle> {
	let prepared = prepared_environment_registry()
		.lock()
		.unwrap()
		.remove(&prepared)?;
	let handle = next_handle();
	environment_upload_job_registry().lock().unwrap().insert(
		handle,
		EnvironmentUploadJob {
			prepared,
			phase: EnvironmentUploadPhase::CreateIrradiance,
			irradiance: None,
			prefilter: None,
			face_x: 0,
			face_y: 0,
		},
	);
	Some(handle)
}

pub fn discard_prepared_environment(prepared: Dora3DHandle) -> bool {
	prepared_environment_registry()
		.lock()
		.unwrap()
		.remove(&prepared)
		.is_some()
}

pub fn step_environment_upload(job: Dora3DHandle, max_bytes: u64) -> (EnvironmentUploadStep, u64) {
	let Some(mut upload) = environment_upload_job_registry()
		.lock()
		.unwrap()
		.remove(&job)
	else {
		return (EnvironmentUploadStep::Failed, 0);
	};
	let phase = upload.phase as u8;
	let started = Instant::now();
	let (result, bytes) = step_environment_upload_job(&mut upload, max_bytes);
	profile3d::record_upload(1, phase, started.elapsed().as_micros() as u64, bytes);
	match result {
		EnvironmentUploadStep::Pending => {
			environment_upload_job_registry()
				.lock()
				.unwrap()
				.insert(job, upload);
			(EnvironmentUploadStep::Pending, bytes)
		}
		EnvironmentUploadStep::Complete => (EnvironmentUploadStep::Complete, bytes),
		EnvironmentUploadStep::Failed => {
			cleanup_environment_upload_job(upload);
			(EnvironmentUploadStep::Failed, 0)
		}
	}
}

pub fn cancel_environment_upload(job: Dora3DHandle) -> bool {
	let Some(upload) = environment_upload_job_registry()
		.lock()
		.unwrap()
		.remove(&job)
	else {
		return false;
	};
	cleanup_environment_upload_job(upload);
	true
}

fn environment_textures_for_path(path: &str) -> Option<EnvironmentTextures> {
	let trimmed = path.trim();
	if trimmed.is_empty() {
		let state = shader_state();
		return Some(EnvironmentTextures {
			irradiance: 0,
			irradiance_texture: state.irradiance_texture_bgfx,
			prefilter: 0,
			prefilter_texture: state.prefilter_texture_bgfx,
		});
	}
	let resolved_path = resolve_content_path(path);
	environment_cache()
		.lock()
		.unwrap()
		.get(&resolved_path)
		.copied()
}

pub fn set_view_environment(
	view_id: bgfx_sys::bgfx_view_id_t,
	path: &str,
	diffuse: f32,
	specular: f32,
	exposure: f32,
) -> bool {
	let Some(textures) = environment_textures_for_path(path) else {
		return false;
	};
	view_environments().lock().unwrap().insert(
		view_id,
		ViewEnvironment {
			settings: EnvironmentSettings {
				diffuse_intensity: diffuse.max(0.0),
				specular_intensity: specular.max(0.0),
				exposure: exposure.max(0.0),
			},
			textures,
		},
	);
	true
}

fn environment_for_view(view_id: bgfx_sys::bgfx_view_id_t) -> ViewEnvironment {
	let state = shader_state();
	view_environments()
		.lock()
		.unwrap()
		.get(&view_id)
		.cloned()
		.unwrap_or(ViewEnvironment {
			settings: EnvironmentSettings::default(),
			textures: EnvironmentTextures {
				irradiance: 0,
				irradiance_texture: state.irradiance_texture_bgfx,
				prefilter: 0,
				prefilter_texture: state.prefilter_texture_bgfx,
			},
		})
}

fn tangent_basis(normal: Vec3) -> (Vec3, Vec3) {
	let up = if normal.z.abs() < 0.999 {
		Vec3::Z
	} else {
		Vec3::X
	};
	let tangent = up.cross(normal).normalize_or_zero();
	let bitangent = normal.cross(tangent).normalize_or_zero();
	(tangent, bitangent)
}

fn sample_hemisphere(normal: Vec3, xi: [f32; 2]) -> Vec3 {
	let phi = 2.0 * PI * xi[0];
	let cos_theta = xi[1];
	let sin_theta = (1.0 - cos_theta * cos_theta).max(0.0).sqrt();
	let local = Vec3::new(phi.cos() * sin_theta, phi.sin() * sin_theta, cos_theta);
	let (tangent, bitangent) = tangent_basis(normal);
	(tangent * local.x + bitangent * local.y + normal * local.z).normalize_or_zero()
}

fn convolve_irradiance(normal: Vec3) -> Vec3 {
	convolve_irradiance_with(normal, sample_environment)
}

fn convolve_irradiance_with(normal: Vec3, mut sample: impl FnMut(Vec3) -> Vec3) -> Vec3 {
	let mut irradiance = Vec3::ZERO;
	for index in 0..IRRADIANCE_SAMPLE_COUNT {
		let light = sample_hemisphere(normal, hammersley(index, IRRADIANCE_SAMPLE_COUNT));
		let n_dot_l = normal.dot(light).max(0.0);
		irradiance += sample(light) * n_dot_l;
	}
	irradiance * (2.0 * PI / IRRADIANCE_SAMPLE_COUNT as f32)
}

fn prefilter_environment(reflection: Vec3, roughness: f32) -> Vec3 {
	prefilter_environment_with(reflection, roughness, sample_environment)
}

fn prefilter_environment_with(
	reflection: Vec3,
	roughness: f32,
	mut sample: impl FnMut(Vec3) -> Vec3,
) -> Vec3 {
	let normal = reflection.normalize_or_zero();
	let view = normal;
	let mut color = Vec3::ZERO;
	let mut total_weight = 0.0;
	for index in 0..PREFILTER_SAMPLE_COUNT {
		let half =
			importance_sample_ggx(hammersley(index, PREFILTER_SAMPLE_COUNT), roughness, normal);
		let light = (half * (2.0 * view.dot(half)) - view).normalize_or_zero();
		let n_dot_l = normal.dot(light).max(0.0);
		if n_dot_l > 0.0 {
			color += sample(light) * n_dot_l;
			total_weight += n_dot_l;
		}
	}
	color / total_weight.max(0.000_001)
}

fn update_generated_cube(
	handle: Dora3DHandle,
	size: u16,
	mip_count: u8,
	mut sample: impl FnMut(u8, u16, u16, u16, f32) -> Vec3,
) -> bool {
	let faces = generate_cube_faces(size, mip_count, |side, x, y, mip_size, roughness| {
		sample(side, x, y, mip_size, roughness)
	});
	update_cube_faces(handle, &faces)
}

fn generate_cube_faces(
	size: u16,
	mip_count: u8,
	mut sample: impl FnMut(u8, u16, u16, u16, f32) -> Vec3,
) -> Vec<CubeFaceMip> {
	let mut faces = Vec::new();
	for mip in 0..mip_count {
		let mip_size = (size >> mip).max(1);
		let roughness = if mip_count <= 1 {
			0.85
		} else {
			mip as f32 / (mip_count - 1) as f32
		};
		for side in 0..6 {
			let mut pixels = Vec::with_capacity(mip_size as usize * mip_size as usize);
			for y in 0..mip_size {
				for x in 0..mip_size {
					let color = sample(side, x, y, mip_size, roughness);
					pixels.push([color.x, color.y, color.z, 1.0]);
				}
			}
			faces.push(CubeFaceMip {
				side,
				mip,
				size: mip_size,
				pixels,
			});
		}
	}
	faces
}

fn prepare_environment_faces(faces: Vec<CubeFaceMip>) -> VecDeque<PreparedCubeFaceMip> {
	faces
		.into_iter()
		.map(|face| {
			let rgba16f = texture::prepare_rgba16f(&face.pixels);
			let mut rgba8 = Vec::with_capacity(face.pixels.len() * 4);
			for pixel in &face.pixels {
				rgba8.extend_from_slice(&[
					linear_to_byte(pixel[0]),
					linear_to_byte(pixel[1]),
					linear_to_byte(pixel[2]),
					linear_to_byte(pixel[3]),
				]);
			}
			PreparedCubeFaceMip {
				side: face.side,
				mip: face.mip,
				size: face.size,
				rgba16f,
				rgba8,
			}
		})
		.collect()
}

fn create_empty_environment_cube(
	size: u16,
	mip_count: u8,
	name: &str,
) -> Option<(Dora3DHandle, bool)> {
	let flags = bgfx_sys::BGFX_SAMPLER_U_CLAMP as u64
		| bgfx_sys::BGFX_SAMPLER_V_CLAMP as u64
		| bgfx_sys::BGFX_SAMPLER_W_CLAMP as u64;
	if let Some(handle) = texture::create_cube_rgba16f(size, mip_count > 1, flags, Some(name)) {
		return Some((handle, true));
	}
	texture::create_cube_rgba8(size, mip_count > 1, flags, Some(name)).map(|handle| (handle, false))
}

fn upload_prepared_environment_face(
	texture: (Dora3DHandle, bool),
	face: &PreparedCubeFaceMip,
	x: u16,
	y: u16,
	max_bytes: u64,
) -> Option<(u64, u16, u16, bool)> {
	let (pixels, bytes_per_pixel) = if texture.1 {
		(face.rgba16f.as_slice(), 8usize)
	} else {
		(face.rgba8.as_slice(), 4usize)
	};
	let max_pixels = (max_bytes / bytes_per_pixel as u64).min(u32::MAX as u64) as usize;
	if max_pixels == 0 {
		return Some((0, x, y, false));
	}
	let (width, height) = texture::upload_region_size(face.size, face.size, x, y, max_pixels)?;
	let offset = (y as usize * face.size as usize + x as usize) * bytes_per_pixel;
	let bytes = width as usize * height as usize * bytes_per_pixel;
	let source = pixels.get(offset..offset.checked_add(bytes)?)?;
	if !texture::update_cube_bytes_region(
		texture.0,
		face.side,
		face.mip,
		x,
		y,
		width,
		height,
		source,
		bytes_per_pixel,
	) {
		return None;
	}
	let (next_x, next_y) = if height > 1 || width == face.size - x {
		(0, y + height)
	} else {
		(x + width, y)
	};
	Some((bytes as u64, next_x, next_y, next_y == face.size))
}

fn step_environment_upload_job(
	job: &mut EnvironmentUploadJob,
	max_bytes: u64,
) -> (EnvironmentUploadStep, u64) {
	match job.phase {
		EnvironmentUploadPhase::CreateIrradiance => {
			job.irradiance = create_empty_environment_cube(
				DEFAULT_IRRADIANCE_SIZE,
				1,
				&format!("Dora3D Irradiance {}", job.prepared.path),
			);
			if job.irradiance.is_none() {
				return (EnvironmentUploadStep::Failed, 0);
			}
			job.phase = EnvironmentUploadPhase::UploadIrradiance;
		}
		EnvironmentUploadPhase::UploadIrradiance => {
			let Some(face) = job.prepared.irradiance.front() else {
				job.phase = EnvironmentUploadPhase::CreatePrefilter;
				return (EnvironmentUploadStep::Pending, 0);
			};
			let Some((bytes, x, y, complete)) = upload_prepared_environment_face(
				job.irradiance.unwrap(),
				face,
				job.face_x,
				job.face_y,
				max_bytes,
			) else {
				return (EnvironmentUploadStep::Failed, 0);
			};
			job.face_x = x;
			job.face_y = y;
			if complete {
				job.prepared.irradiance.pop_front();
				job.face_x = 0;
				job.face_y = 0;
			}
			return (EnvironmentUploadStep::Pending, bytes);
		}
		EnvironmentUploadPhase::CreatePrefilter => {
			job.prefilter = create_empty_environment_cube(
				DEFAULT_PREFILTER_SIZE,
				DEFAULT_PREFILTER_MIPS,
				&format!("Dora3D Prefilter {}", job.prepared.path),
			);
			if job.prefilter.is_none() {
				return (EnvironmentUploadStep::Failed, 0);
			}
			job.phase = EnvironmentUploadPhase::UploadPrefilter;
		}
		EnvironmentUploadPhase::UploadPrefilter => {
			let Some(face) = job.prepared.prefilter.front() else {
				job.phase = EnvironmentUploadPhase::Finalize;
				return (EnvironmentUploadStep::Pending, 0);
			};
			let Some((bytes, x, y, complete)) = upload_prepared_environment_face(
				job.prefilter.unwrap(),
				face,
				job.face_x,
				job.face_y,
				max_bytes,
			) else {
				return (EnvironmentUploadStep::Failed, 0);
			};
			job.face_x = x;
			job.face_y = y;
			if complete {
				job.prepared.prefilter.pop_front();
				job.face_x = 0;
				job.face_y = 0;
			}
			return (EnvironmentUploadStep::Pending, bytes);
		}
		EnvironmentUploadPhase::Finalize => {
			let Some((irradiance, _)) = job.irradiance.take() else {
				return (EnvironmentUploadStep::Failed, 0);
			};
			let Some((prefilter, _)) = job.prefilter.take() else {
				let _ = texture::destroy(irradiance);
				return (EnvironmentUploadStep::Failed, 0);
			};
			let Some(irradiance_texture) = texture::texture_handle(irradiance) else {
				let _ = texture::destroy(irradiance);
				let _ = texture::destroy(prefilter);
				return (EnvironmentUploadStep::Failed, 0);
			};
			let Some(prefilter_texture) = texture::texture_handle(prefilter) else {
				let _ = texture::destroy(irradiance);
				let _ = texture::destroy(prefilter);
				return (EnvironmentUploadStep::Failed, 0);
			};
			environment_cache().lock().unwrap().insert(
				job.prepared.path.clone(),
				EnvironmentTextures {
					irradiance,
					irradiance_texture,
					prefilter,
					prefilter_texture,
				},
			);
			return (EnvironmentUploadStep::Complete, 0);
		}
	}
	(EnvironmentUploadStep::Pending, 0)
}

fn cleanup_environment_upload_job(mut job: EnvironmentUploadJob) {
	if let Some((handle, _)) = job.irradiance.take() {
		let _ = texture::destroy(handle);
	}
	if let Some((handle, _)) = job.prefilter.take() {
		let _ = texture::destroy(handle);
	}
}

fn update_cube_faces(handle: Dora3DHandle, faces: &[CubeFaceMip]) -> bool {
	for face in faces {
		if !texture::update_cube_rgba16f(handle, face.side, face.mip, face.size, &face.pixels) {
			return false;
		}
	}
	true
}

pub fn clear_environment_cache() {
	prepared_environment_registry().lock().unwrap().clear();
	let jobs: Vec<Dora3DHandle> = environment_upload_job_registry()
		.lock()
		.unwrap()
		.keys()
		.copied()
		.collect();
	for handle in jobs {
		let _ = cancel_environment_upload(handle);
	}
	let environments: Vec<EnvironmentTextures> = environment_cache()
		.lock()
		.unwrap()
		.drain()
		.map(|(_, textures)| textures)
		.collect();
	for environment in environments {
		if environment.irradiance != 0 {
			let _ = texture::destroy(environment.irradiance);
		}
		if environment.prefilter != 0 {
			let _ = texture::destroy(environment.prefilter);
		}
	}
	view_environments().lock().unwrap().clear();
}

pub fn environment_count() -> usize {
	environment_cache().lock().unwrap().len()
}

fn create_generated_cube(
	size: u16,
	mip_count: u8,
	name: &str,
	mut sample: impl FnMut(u8, u16, u16, u16, f32) -> Vec3,
) -> Dora3DHandle {
	let flags = bgfx_sys::BGFX_SAMPLER_U_CLAMP as u64
		| bgfx_sys::BGFX_SAMPLER_V_CLAMP as u64
		| bgfx_sys::BGFX_SAMPLER_W_CLAMP as u64;
	if let Some(handle) = texture::create_cube_rgba16f(size, mip_count > 1, flags, Some(name)) {
		let _ = update_generated_cube(handle, size, mip_count, sample);
		return handle;
	}
	let Some(handle) = texture::create_cube_rgba8(size, mip_count > 1, flags, Some(name)) else {
		return 0;
	};
	for mip in 0..mip_count {
		let mip_size = (size >> mip).max(1);
		let roughness = if mip_count <= 1 {
			0.85
		} else {
			mip as f32 / (mip_count - 1) as f32
		};
		for side in 0..6 {
			let mut pixels = Vec::with_capacity(mip_size as usize * mip_size as usize * 4);
			for y in 0..mip_size {
				for x in 0..mip_size {
					let color = sample(side, x, y, mip_size, roughness);
					pixels.extend_from_slice(&[
						linear_to_byte(color.x),
						linear_to_byte(color.y),
						linear_to_byte(color.z),
						255,
					]);
				}
			}
			let _ = texture::update_cube_rgba8(handle, side, mip, mip_size, &pixels);
		}
	}
	handle
}

fn create_irradiance_cube(size: u16, name: &str) -> Dora3DHandle {
	create_generated_cube(size, 1, name, |side, x, y, mip_size, _roughness| {
		convolve_irradiance(cube_direction(side, x, y, mip_size))
	})
}

fn create_prefilter_cube(size: u16, mip_count: u8, name: &str) -> Dora3DHandle {
	create_generated_cube(size, mip_count, name, |side, x, y, mip_size, roughness| {
		prefilter_environment(cube_direction(side, x, y, mip_size), roughness)
	})
}

fn radical_inverse_vdc(mut bits: u32) -> f32 {
	bits = (bits << 16) | (bits >> 16);
	bits = ((bits & 0x5555_5555) << 1) | ((bits & 0xaaaa_aaaa) >> 1);
	bits = ((bits & 0x3333_3333) << 2) | ((bits & 0xcccc_cccc) >> 2);
	bits = ((bits & 0x0f0f_0f0f) << 4) | ((bits & 0xf0f0_f0f0) >> 4);
	bits = ((bits & 0x00ff_00ff) << 8) | ((bits & 0xff00_ff00) >> 8);
	bits as f32 * 2.328_306_4e-10
}

fn hammersley(index: u32, count: u32) -> [f32; 2] {
	[index as f32 / count as f32, radical_inverse_vdc(index)]
}

fn importance_sample_ggx(xi: [f32; 2], roughness: f32, normal: Vec3) -> Vec3 {
	let alpha = roughness * roughness;
	let phi = 2.0 * PI * xi[0];
	let cos_theta = ((1.0 - xi[1]) / (1.0 + (alpha * alpha - 1.0) * xi[1])).sqrt();
	let sin_theta = (1.0 - cos_theta * cos_theta).max(0.0).sqrt();
	let half = Vec3::new(phi.cos() * sin_theta, phi.sin() * sin_theta, cos_theta);
	let up = if normal.z.abs() < 0.999 {
		Vec3::Z
	} else {
		Vec3::X
	};
	let tangent = up.cross(normal).normalize_or_zero();
	let bitangent = normal.cross(tangent);
	(tangent * half.x + bitangent * half.y + normal * half.z).normalize_or_zero()
}

fn shader_state() -> &'static ShaderState {
	SHADER_STATE.get_or_init(|| {
		let unlit = create_builtin_program("vs_model3d", "fs_model3d");
		let simple_pbr = create_builtin_program("vs_model3d", "fs_model3d_simple");
		let base_color_pbr = create_builtin_program("vs_model3d", "fs_model3d_base_color");
		let base_color_normal_pbr = create_builtin_program("vs_model3d", "fs_model3d_base_color_normal");
		let base_color_mr_pbr = create_builtin_program("vs_model3d", "fs_model3d_base_color_mr");
		let base_color_normal_mr_pbr = create_builtin_program("vs_model3d", "fs_model3d_base_color_normal_mr");
		let standard_pbr = create_builtin_program("vs_model3d", "fs_model3d_standard");
		let sheen_roughness = create_builtin_program("vs_model3d", "fs_model3d_sheen");
		let thickness_sheen = create_builtin_program("vs_model3d", "fs_model3d_thickness_sheen");
		let shadow = create_builtin_program("vs_shadow_model3d", "fs_shadow_model3d");
		let white_texture = create_white_texture();
		let black_texture = create_solid_texture([0, 0, 0, 255], "Dora3D Black");
		let flat_normal_texture = create_solid_texture([128, 128, 255, 255], "Dora3D Flat Normal");
		let irradiance_texture =
			create_irradiance_cube(DEFAULT_IRRADIANCE_SIZE, "Dora3D Irradiance");
		let prefilter_texture = create_prefilter_cube(
			DEFAULT_PREFILTER_SIZE,
			DEFAULT_PREFILTER_MIPS,
			"Dora3D Prefilter",
		);
		ShaderState {
			programs: ShaderPrograms {
				unlit,
				lambert: unlit,
				#[cfg(target_os = "android")]
				single_mask: create_builtin_program("vs_model3d", "fs_model3d_single_mask"),
				#[cfg(target_os = "android")]
				single_nmr: create_builtin_program("vs_model3d", "fs_model3d_single_nmr"),
				#[cfg(target_os = "android")]
				single_standard: create_builtin_program("vs_model3d", "fs_model3d_single_standard"),
				#[cfg(target_os = "android")]
				mask_base: create_builtin_program("vs_model3d", "fs_model3d_mask_base"),
				#[cfg(target_os = "android")]
				mask_shadow: create_builtin_program("vs_shadow_model3d", "fs_model3d_mask_shadow"),
				#[cfg(target_os = "android")]
				opaque_nmr: create_builtin_program("vs_model3d", "fs_model3d_opaque_nmr"),
				#[cfg(target_os = "android")]
				rigid_shadow: create_builtin_program("vs_rigid_shadow", "fs_model3d_opaque_shadow"),
				#[cfg(target_os = "android")]
				opaque_shadow: create_builtin_program("vs_shadow_model3d", "fs_model3d_opaque_shadow"),
				simple_pbr,
				base_color_pbr,
				base_color_normal_pbr,
				base_color_mr_pbr,
				base_color_normal_mr_pbr,
				standard_pbr,
				sheen_roughness,
				thickness_sheen,
				shadow,
			},
			u_camera_proj: create_uniform("u_mCameraProj", bgfx_sys::BGFX_UNIFORM_TYPE_MAT4, 1),
			u_model_inst: create_uniform("u_mModel_Inst", bgfx_sys::BGFX_UNIFORM_TYPE_MAT4, 40),
			u_normal_model: create_uniform("u_mNormal", bgfx_sys::BGFX_UNIFORM_TYPE_MAT4, 40),
			u_uv: create_uniform("u_fUV", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 40),
			u_model_color: create_uniform("u_fModelColor", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 40),
			u_uv_inversed: create_uniform("u_mUVInversed", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_view_pos: create_uniform("u_viewPos", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_env_diffuse: create_uniform("u_envDiffuse", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_env_specular: create_uniform("u_envSpecular", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_pbr_params: create_uniform("u_pbrParams", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_directional_light_direction: create_uniform(
				"u_directionalLightDirection",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_directional_light_color: create_uniform(
				"u_directionalLightColor",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_directional_light2_direction: create_uniform(
				"u_directionalLight2Direction",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_directional_light2_color: create_uniform(
				"u_directionalLight2Color",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_point_light_position_range: create_uniform(
				"u_pointLightPositionRange",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				4,
			),
			u_point_light_color_intensity: create_uniform(
				"u_pointLightColorIntensity",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				4,
			),
			u_spot_light_position_range: create_uniform(
				"u_spotLightPositionRange",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				2,
			),
			u_spot_light_direction_inner: create_uniform(
				"u_spotLightDirectionInner",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				2,
			),
			u_spot_light_color_outer: create_uniform(
				"u_spotLightColorOuter",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				2,
			),
			u_overflow_light_sh: create_uniform(
				"u_overflowLightSH",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				4,
			),
			u_shadow_matrix: create_uniform("u_shadowMatrix", bgfx_sys::BGFX_UNIFORM_TYPE_MAT4, 1),
			u_shadow_matrix_far: create_uniform(
				"u_shadowMatrixFar",
				bgfx_sys::BGFX_UNIFORM_TYPE_MAT4,
				1,
			),
			u_shadow_params: create_uniform("u_shadowParams", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_shadow_params2: create_uniform("u_shadowParams2", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_fog_color_density: create_uniform(
				"u_fogColorDensity",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_fog_params: create_uniform("u_fogParams", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_fog_sun_color: create_uniform("u_fogSunColor", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			u_emissive_scaling: create_uniform(
				"u_fsfEmissiveScaling",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_soft_particle_param: create_uniform(
				"u_fssoftParticleParam",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_reconstruction_param1: create_uniform(
				"u_fsreconstructionParam1",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_reconstruction_param2: create_uniform(
				"u_fsreconstructionParam2",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_uv_inversed_back: create_uniform(
				"u_fsmUVInversedBack",
				bgfx_sys::BGFX_UNIFORM_TYPE_VEC4,
				1,
			),
			u_misc_flags: create_uniform("u_fsmiscFlags", bgfx_sys::BGFX_UNIFORM_TYPE_VEC4, 1),
			s_base_color: create_uniform("s_baseColor", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_metallic_roughness: create_uniform(
				"s_metallicRoughness",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_normal: create_uniform("s_normal", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_emissive: create_uniform("s_emissive", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_occlusion: create_uniform("s_occlusion", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_clearcoat: create_uniform("s_clearcoat", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_clearcoat_roughness: create_uniform(
				"s_clearcoatRoughness",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_clearcoat_normal: create_uniform(
				"s_clearcoatNormal",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_irradiance: create_uniform("s_irradiance", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_prefilter: create_uniform("s_prefilter", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_shadow_map: create_uniform("s_shadowMap", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_specular: create_uniform("s_specular", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_specular_color: create_uniform(
				"s_specularColor",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_transmission: create_uniform(
				"s_transmission",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_thickness: create_uniform("s_thickness", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_thickness_sheen: create_uniform(
				"s_thicknessSheen",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			s_sheen_color: create_uniform("s_sheenColor", bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER, 1),
			s_sheen_roughness: create_uniform(
				"s_sheenRoughness",
				bgfx_sys::BGFX_UNIFORM_TYPE_SAMPLER,
				1,
			),
			u_joints: create_uniform(
				"u_joints",
				bgfx_sys::BGFX_UNIFORM_TYPE_MAT4,
				MAX_JOINTS as u16,
			),
			_white_texture: white_texture,
			white_texture_bgfx: texture::texture_handle(white_texture)
				.unwrap_or_else(texture::invalid_handle),
			_black_texture: black_texture,
			black_texture_bgfx: texture::texture_handle(black_texture)
				.unwrap_or_else(texture::invalid_handle),
			_flat_normal_texture: flat_normal_texture,
			flat_normal_texture_bgfx: texture::texture_handle(flat_normal_texture)
				.unwrap_or_else(texture::invalid_handle),
			_irradiance_texture: irradiance_texture,
			irradiance_texture_bgfx: texture::texture_handle(irradiance_texture)
				.unwrap_or_else(texture::invalid_handle),
			_prefilter_texture: prefilter_texture,
			prefilter_texture_bgfx: texture::texture_handle(prefilter_texture)
				.unwrap_or_else(texture::invalid_handle),
		}
	})
}

pub fn clear_shader_resources() {
	let Some(state) = SHADER_STATE.get() else {
		return;
	};
	if SHADER_RESOURCES_CLEANED.swap(true, Ordering::AcqRel) {
		return;
	}
	let programs = [
		state.programs.unlit,
		state.programs.simple_pbr,
		state.programs.base_color_pbr,
		state.programs.base_color_normal_pbr,
		state.programs.base_color_mr_pbr,
		state.programs.base_color_normal_mr_pbr,
		state.programs.standard_pbr,
		state.programs.sheen_roughness,
		state.programs.thickness_sheen,
		#[cfg(target_os = "android")]
		state.programs.single_mask,
		#[cfg(target_os = "android")]
		state.programs.single_nmr,
		#[cfg(target_os = "android")]
		state.programs.single_standard,
		#[cfg(target_os = "android")]
		state.programs.mask_base,
		#[cfg(target_os = "android")]
		state.programs.mask_shadow,
		#[cfg(target_os = "android")]
		state.programs.opaque_nmr,
		#[cfg(target_os = "android")]
		state.programs.rigid_shadow,
		#[cfg(target_os = "android")]
		state.programs.opaque_shadow,
		state.programs.shadow,
	];
	let uniforms = [
		state.u_camera_proj,
		state.u_model_inst,
		state.u_normal_model,
		state.u_uv,
		state.u_model_color,
		state.u_uv_inversed,
		state.u_view_pos,
		state.u_env_diffuse,
		state.u_env_specular,
		state.u_pbr_params,
		state.u_directional_light_direction,
		state.u_directional_light_color,
		state.u_directional_light2_direction,
		state.u_directional_light2_color,
		state.u_point_light_position_range,
		state.u_point_light_color_intensity,
		state.u_spot_light_position_range,
		state.u_spot_light_direction_inner,
		state.u_spot_light_color_outer,
		state.u_overflow_light_sh,
		state.u_shadow_matrix,
		state.u_shadow_matrix_far,
		state.u_shadow_params,
		state.u_shadow_params2,
		state.u_fog_color_density,
		state.u_fog_params,
		state.u_fog_sun_color,
		state.u_emissive_scaling,
		state.u_soft_particle_param,
		state.u_reconstruction_param1,
		state.u_reconstruction_param2,
		state.u_uv_inversed_back,
		state.u_misc_flags,
		state.s_base_color,
		state.s_metallic_roughness,
		state.s_normal,
		state.s_emissive,
		state.s_occlusion,
		state.s_clearcoat,
		state.s_clearcoat_roughness,
		state.s_clearcoat_normal,
		state.s_irradiance,
		state.s_prefilter,
		state.s_shadow_map,
		state.s_specular,
		state.s_specular_color,
		state.s_transmission,
		state.s_thickness,
		state.s_thickness_sheen,
		state.s_sheen_color,
		state.s_sheen_roughness,
		state.u_joints,
	];
	unsafe {
		for program in programs {
			if program.idx != u16::MAX {
				bgfx_sys::bgfx_destroy_program(program);
			}
		}
		for uniform in uniforms {
			if uniform.idx != u16::MAX {
				bgfx_sys::bgfx_destroy_uniform(uniform);
			}
		}
	}
}

#[cfg(any(target_os = "android", test))]
fn single_shadow_lighting(lights: &DrawLights, shadow: &ShadowDrawState) -> bool {
	shadow.native_depth
		&& shadow.cascade_count == 1
		&& shadow.filter_step > 0.0
		&& lights.secondary_directional_direction[3] == 0.0
		&& lights.spot_position_range.iter().all(|slot| slot[3] == 0.0)
		&& lights.overflow_sh == [[0.0; 4]; 4]
}

fn choose_program(
	state: &ShaderState,
	material_handle: Dora3DHandle,
	_lighting: Option<(&DrawLights, &ShadowDrawState)>,
) -> bgfx_sys::bgfx_program_handle_t {
	material::with_material(material_handle, |material| {
		if let Some(program) = material.program {
			if program.idx != u16::MAX {
				return program;
			}
		}
		if let Some(variant) = material.pbr_variant() {
			use material::PbrVariant;
			#[cfg(target_os = "android")]
			if _lighting.is_some_and(|(lights, shadow)| single_shadow_lighting(lights, shadow))
				&& material.supports_single_shadow()
			{
				let fast = match variant {
					PbrVariant::BaseColor if material.mask_base() => state.programs.single_mask,
					PbrVariant::BaseColorNormalMetallicRoughness if material.opaque_without_cutout() => {
						state.programs.single_nmr
					}
					PbrVariant::Standard if material.opaque_without_cutout() => {
						state.programs.single_standard
					}
					_ => invalid_program(),
				};
				if fast.idx != u16::MAX {
					return fast;
				}
			}
			let program = match variant {
				PbrVariant::Untextured => state.programs.simple_pbr,
				#[cfg(target_os = "android")]
				PbrVariant::BaseColor
					if material.mask_base() && state.programs.mask_base.idx != u16::MAX =>
				{
					state.programs.mask_base
				}
				PbrVariant::BaseColor => state.programs.base_color_pbr,
				PbrVariant::BaseColorNormal => state.programs.base_color_normal_pbr,
				PbrVariant::BaseColorMetallicRoughness => state.programs.base_color_mr_pbr,
				#[cfg(target_os = "android")]
				PbrVariant::BaseColorNormalMetallicRoughness
					if material.opaque_without_cutout() && state.programs.opaque_nmr.idx != u16::MAX =>
				{
					state.programs.opaque_nmr
				}
				PbrVariant::BaseColorNormalMetallicRoughness => state.programs.base_color_normal_mr_pbr,
				PbrVariant::Standard => state.programs.standard_pbr,
			};
			if program.idx != u16::MAX {
				return program;
			}
		}
		match material.material_type {
			MaterialType::Unlit => state.programs.unlit,
			MaterialType::PbrMetallicRoughness
				if matches!(
					material
						.shader_params
						.get(material::default_thickness_sheen_slot()),
					Some(material::ShaderParam::Texture(_))
				) =>
			{
				state.programs.thickness_sheen
			}
			MaterialType::PbrMetallicRoughness
				if matches!(
					material
						.shader_params
						.get(material::default_sheen_roughness_slot()),
					Some(material::ShaderParam::Texture(_))
				) =>
			{
				state.programs.sheen_roughness
			}
			MaterialType::Lambert | MaterialType::PbrMetallicRoughness | MaterialType::Custom => {
				state.programs.lambert
			}
		}
	})
	.unwrap_or(state.programs.lambert)
}

fn apply_material_or_default(material_handle: Dora3DHandle, flip_winding: bool) {
	if material::apply(material_handle, flip_winding) {
		return;
	}
	let state = bgfx_sys::BGFX_STATE_WRITE_RGB as u64
		| bgfx_sys::BGFX_STATE_WRITE_A as u64
		| bgfx_sys::BGFX_STATE_WRITE_Z as u64
		| bgfx_sys::BGFX_STATE_DEPTH_TEST_LESS as u64
		| bgfx_sys::BGFX_STATE_MSAA as u64;
	unsafe {
		bgfx_sys::bgfx_set_state(state, 0);
	}
}

unsafe fn bind_texture_or_skip(
	stage: u8,
	uniform: bgfx_sys::bgfx_uniform_handle_t,
	texture: bgfx_sys::bgfx_texture_handle_t,
) {
	if uniform.idx == u16::MAX {
		return;
	}
	if texture.idx == u16::MAX {
		return;
	}
	bgfx_sys::bgfx_set_texture(stage, uniform, texture, u32::MAX);
}

unsafe fn set_default_textures(state: &ShaderState, environment: &EnvironmentTextures) {
	bind_texture_or_skip(0, state.s_base_color, state.white_texture_bgfx);
	bind_texture_or_skip(1, state.s_metallic_roughness, state.white_texture_bgfx);
	bind_texture_or_skip(2, state.s_normal, state.flat_normal_texture_bgfx);
	bind_texture_or_skip(3, state.s_emissive, state.black_texture_bgfx);
	bind_texture_or_skip(4, state.s_occlusion, state.white_texture_bgfx);
	bind_texture_or_skip(5, state.s_clearcoat, state.white_texture_bgfx);
	bind_texture_or_skip(6, state.s_clearcoat_roughness, state.white_texture_bgfx);
	bind_texture_or_skip(7, state.s_clearcoat_normal, state.flat_normal_texture_bgfx);
	bind_texture_or_skip(8, state.s_irradiance, environment.irradiance_texture);
	bind_texture_or_skip(9, state.s_prefilter, environment.prefilter_texture);
	bind_texture_or_skip(10, state.s_shadow_map, state.white_texture_bgfx);
	bind_texture_or_skip(11, state.s_specular, state.white_texture_bgfx);
	bind_texture_or_skip(12, state.s_specular_color, state.white_texture_bgfx);
	bind_texture_or_skip(13, state.s_transmission, state.white_texture_bgfx);
	bind_texture_or_skip(14, state.s_thickness, state.white_texture_bgfx);
	bind_texture_or_skip(14, state.s_thickness_sheen, state.white_texture_bgfx);
	bind_texture_or_skip(15, state.s_sheen_color, state.white_texture_bgfx);
	bind_texture_or_skip(14, state.s_sheen_roughness, state.white_texture_bgfx);
}

unsafe fn set_uniform<T>(uniform: bgfx_sys::bgfx_uniform_handle_t, value: &T, num: u16) {
	if uniform.idx == u16::MAX {
		return;
	}
	bgfx_sys::bgfx_set_uniform(uniform, value as *const T as *const _, num);
}

pub fn ensure_shaders() -> ShaderPrograms {
	shader_state().programs
}

pub fn program_index(material_handle: Dora3DHandle) -> u16 {
	choose_program(shader_state(), material_handle, None).idx
}

pub struct ViewDrawUniforms {
	flip_winding: bool,
	camera_proj: [f32; 16],
	uv_inversed: [f32; 4],
	view_pos: [f32; 4],
	env_diffuse: [f32; 4],
	env_specular: [f32; 4],
	pbr_params: [f32; 4],
	fog_color_density: [f32; 4],
	fog_params: [f32; 4],
	fog_sun_color: [f32; 4],
	emissive_scaling: [f32; 4],
	soft_particle_param: [f32; 4],
	reconstruction_param1: [f32; 4],
	reconstruction_param2: [f32; 4],
	uv_inversed_back: [f32; 4],
	misc_flags: [f32; 4],
	environment_textures: EnvironmentTextures,
}

impl ViewDrawUniforms {
	fn new(
		view_proj: &Mat4,
		view_pos: Vec3,
		environment: ViewEnvironment,
		render_options: ViewRenderOptions,
	) -> Self {
		let fog = render_options.fog;
		Self {
			flip_winding: false,
			camera_proj: mat4_to_bgfx_array(view_proj),
			uv_inversed: UV_INVERSED,
			view_pos: [view_pos.x, view_pos.y, view_pos.z, 0.0],
			env_diffuse: [1.0, 1.0, 1.0, environment.settings.diffuse_intensity],
			env_specular: [
				1.0,
				(DEFAULT_PREFILTER_MIPS - 1) as f32,
				0.0,
				environment.settings.specular_intensity,
			],
			pbr_params: [
				environment.settings.exposure,
				if render_options.hdr_output { 1.0 } else { 0.0 },
				0.0,
				0.0,
			],
			fog_color_density: [fog.color.x, fog.color.y, fog.color.z, fog.density],
			fog_params: [
				fog.start,
				fog.height_falloff,
				fog.height_base,
				fog.sun_scattering,
			],
			fog_sun_color: [
				fog.sun_color.x,
				fog.sun_color.y,
				fog.sun_color.z,
				fog.max_opacity,
			],
			emissive_scaling: [1.0, 0.0, 0.0, 0.0],
			soft_particle_param: [0.0; 4],
			reconstruction_param1: [0.0; 4],
			reconstruction_param2: [0.0; 4],
			uv_inversed_back: UV_INVERSED,
			misc_flags: [0.0; 4],
			environment_textures: environment.textures,
		}
	}
}

fn set_combined_view_transform(view_id: bgfx_sys::bgfx_view_id_t, camera_proj: &[f32; 16]) {
	let identity = Mat4::IDENTITY.to_cols_array();
	unsafe {
		// bgfx needs a view/proj pair, while model shaders consume u_mCameraProj.
		bgfx_sys::bgfx_set_view_transform(
			view_id,
			identity.as_ptr() as *const _,
			camera_proj.as_ptr() as *const _,
		);
	}
}

pub fn prepare_view_uniforms(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_state: &ViewRenderState,
) -> ViewDrawUniforms {
	let mut uniforms = ViewDrawUniforms::new(
		&view_state.view_proj,
		view_state.view_pos,
		environment_for_view(view_id),
		render_options_for_view(view_id),
	);
	uniforms.flip_winding = view_state.flip_winding;
	set_combined_view_transform(view_id, &uniforms.camera_proj);
	uniforms
}

unsafe fn apply_view_uniforms(state: &ShaderState, view_uniforms: &ViewDrawUniforms) {
	set_uniform(state.u_camera_proj, &view_uniforms.camera_proj, 1);
	set_uniform(state.u_uv_inversed, &view_uniforms.uv_inversed, 1);
	set_uniform(state.u_view_pos, &view_uniforms.view_pos, 1);
	set_uniform(state.u_env_diffuse, &view_uniforms.env_diffuse, 1);
	set_uniform(state.u_env_specular, &view_uniforms.env_specular, 1);
	set_uniform(state.u_pbr_params, &view_uniforms.pbr_params, 1);
	set_uniform(
		state.u_fog_color_density,
		&view_uniforms.fog_color_density,
		1,
	);
	set_uniform(state.u_fog_params, &view_uniforms.fog_params, 1);
	set_uniform(state.u_fog_sun_color, &view_uniforms.fog_sun_color, 1);
	set_uniform(state.u_emissive_scaling, &view_uniforms.emissive_scaling, 1);
	set_uniform(
		state.u_soft_particle_param,
		&view_uniforms.soft_particle_param,
		1,
	);
	set_uniform(
		state.u_reconstruction_param1,
		&view_uniforms.reconstruction_param1,
		1,
	);
	set_uniform(
		state.u_reconstruction_param2,
		&view_uniforms.reconstruction_param2,
		1,
	);
	set_uniform(state.u_uv_inversed_back, &view_uniforms.uv_inversed_back, 1);
	set_uniform(state.u_misc_flags, &view_uniforms.misc_flags, 1);
}

fn safe_normal_model_matrix(model_matrix: &Mat4) -> Mat4 {
	let inv = model_matrix.inverse();
	if inv.is_finite() {
		inv.transpose()
	} else {
		Mat4::IDENTITY
	}
}

// Shared by color and shadow draws, including alpha-tested and skinned meshes.
unsafe fn apply_model_uniforms(
	state: &ShaderState,
	model_matrix: &Mat4,
	joint_matrices: Option<&[Mat4]>,
) {
	let model = mat4_to_bgfx_array(model_matrix);
	let uv = [0.0f32, 0.0, 1.0, 1.0];
	let model_color = [1.0f32, 1.0, 1.0, 1.0];
	set_uniform(state.u_model_inst, &model, 1);
	set_uniform(state.u_uv, &uv, 1);
	set_uniform(state.u_model_color, &model_color, 1);
	if let Some(joint_matrices) = joint_matrices {
		let mut joints = JointUniforms {
			matrices: [0.0; 16 * MAX_JOINTS],
		};
		for joint_index in 0..MAX_JOINTS {
			let base = joint_index * 16;
			joints.matrices[base] = 1.0;
			joints.matrices[base + 5] = 1.0;
			joints.matrices[base + 10] = 1.0;
			joints.matrices[base + 15] = 1.0;
		}
		for (joint_index, matrix) in joint_matrices.iter().take(MAX_JOINTS).enumerate() {
			let packed = mat4_to_bgfx_array(matrix);
			let base = joint_index * 16;
			joints.matrices[base..base + 16].copy_from_slice(&packed);
		}
		set_uniform(state.u_joints, &joints.matrices, MAX_JOINTS as u16);
	}
}

unsafe fn apply_draw_uniforms(
	state: &ShaderState,
	model_matrix: &Mat4,
	joint_matrices: Option<&[Mat4]>,
	lights: &DrawLights,
	shadow: Option<&ShadowDrawState>,
) {
	apply_model_uniforms(state, model_matrix, joint_matrices);
	let normal_model = mat4_to_bgfx_array(&safe_normal_model_matrix(model_matrix));
	set_uniform(state.u_normal_model, &normal_model, 1);
	set_uniform(
		state.u_directional_light_direction,
		&lights.directional_direction,
		1,
	);
	set_uniform(
		state.u_directional_light_color,
		&lights.directional_color,
		1,
	);
	set_uniform(
		state.u_directional_light2_direction,
		&lights.secondary_directional_direction,
		1,
	);
	set_uniform(
		state.u_directional_light2_color,
		&lights.secondary_directional_color,
		1,
	);
	set_uniform(
		state.u_point_light_position_range,
		&lights.point_position_range,
		4,
	);
	set_uniform(
		state.u_point_light_color_intensity,
		&lights.point_color_intensity,
		4,
	);
	set_uniform(
		state.u_spot_light_position_range,
		&lights.spot_position_range,
		2,
	);
	set_uniform(
		state.u_spot_light_direction_inner,
		&lights.spot_direction_inner,
		2,
	);
	set_uniform(
		state.u_spot_light_color_outer,
		&lights.spot_color_outer,
		2,
	);
	set_uniform(state.u_overflow_light_sh, &lights.overflow_sh, 4);
	let (shadow_matrix, shadow_matrix_far, shadow_params, shadow_params2) =
		if let Some(shadow) = shadow {
			(
				mat4_to_bgfx_array(&shadow.matrix),
				mat4_to_bgfx_array(&shadow.far_matrix),
				// w = 0 disables shadows, 1 selects packed RGBA, 2 samples depth.
				[
					shadow.bias,
					shadow.normal_bias,
					shadow.filter_step,
					if shadow.native_depth { 2.0 } else { 1.0 },
				],
				[
					shadow.far_filter_step,
					shadow.fade_start,
					shadow.fade_end,
					shadow.cascade_count as f32,
				],
			)
		} else {
			(
				mat4_to_bgfx_array(&Mat4::IDENTITY),
				mat4_to_bgfx_array(&Mat4::IDENTITY),
				[0.0, 0.0, 0.0, 0.0],
				[0.0, 0.0, 0.0, 0.0],
			)
		};
	set_uniform(state.u_shadow_matrix, &shadow_matrix, 1);
	set_uniform(state.u_shadow_matrix_far, &shadow_matrix_far, 1);
	set_uniform(state.u_shadow_params, &shadow_params, 1);
	set_uniform(state.u_shadow_params2, &shadow_params2, 1);
}

pub fn submit_mesh(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	mesh_handle: Dora3DHandle,
	material_handle: Dora3DHandle,
	model_matrix: &Mat4,
	joint_matrices: Option<&[Mat4]>,
	lights: &DrawLights,
	shadow: Option<&ShadowDrawState>,
) -> bool {
	let state = shader_state();
	let program = choose_program(state, material_handle, shadow.map(|s| (lights, s)));
	if program.idx == u16::MAX {
		return false;
	}

	mesh::with_mesh(mesh_handle, |mesh_data| unsafe {
		let transform = mat4_to_bgfx_array(model_matrix);
		for sub_mesh in &mesh_data.sub_meshes {
			bgfx_sys::bgfx_set_transform(transform.as_ptr() as *const _, 1);
			apply_view_uniforms(state, view_uniforms);
			apply_draw_uniforms(state, model_matrix, joint_matrices, lights, shadow);
			set_default_textures(state, &view_uniforms.environment_textures);
			apply_material_or_default(material_handle, view_uniforms.flip_winding);
			if let Some(shadow) = shadow {
				bind_texture_or_skip(10, state.s_shadow_map, shadow.texture);
			}
			mesh_data.bind_vertex_buffer();
			mesh_data.bind_index_buffer(sub_mesh.start_index, sub_mesh.index_count);
			// Discard state to advance the encoder's uniform range after each draw.
			bgfx_sys::bgfx_submit(view_id, program, 0, bgfx_sys::BGFX_DISCARD_ALL as u8);
		}
	})
	.is_some()
}

pub struct ShadowViewUniforms {
	native_depth: bool,
	light_view_proj: [f32; 16],
	depth_params: [f32; 4],
	environment_textures: EnvironmentTextures,
}

pub fn prepare_shadow_view(
	view_id: bgfx_sys::bgfx_view_id_t,
	light_view_proj: &Mat4,
	homogeneous_depth: bool,
	native_depth: bool,
) -> ShadowViewUniforms {
	let light_view_proj = mat4_to_bgfx_array(light_view_proj);
	set_combined_view_transform(view_id, &light_view_proj);
	ShadowViewUniforms {
		native_depth,
		light_view_proj,
		depth_params: if homogeneous_depth {
			[0.5, 0.5, 0.0, 0.0]
		} else {
			[1.0, 0.0, 0.0, 0.0]
		},
		environment_textures: environment_for_view(view_id).textures,
	}
}

pub fn submit_shadow_mesh(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ShadowViewUniforms,
	mesh_handle: Dora3DHandle,
	material_handle: Dora3DHandle,
	model_matrix: &Mat4,
	joint_matrices: Option<&[Mat4]>,
) -> Option<(u32, u64)> {
	let state = shader_state();
	let (program, bind_material) = material::with_material(material_handle, |m| {
		if m.alpha_mode == material::AlphaMode::Blend {
			return None;
		}
		#[cfg(target_os = "android")]
		if state.programs.opaque_shadow.idx != u16::MAX && m.opaque_without_cutout() {
			// The opaque depth program reads no textures. Keep custom overrides
			// of vertex transforms and depth packing on the regular binding path.
			let custom = ["u_mCameraProj", "u_mModel_Inst", "u_joints", "u_shadowParams"]
				.iter()
				.any(|name| m.shader_params.contains_key(*name));
			return Some((state.programs.opaque_shadow, custom));
		}
		#[cfg(target_os = "android")]
		if m.mask_base()
			&& m.pbr_variant() == Some(material::PbrVariant::BaseColor)
			&& state.programs.mask_shadow.idx != u16::MAX
		{
			return Some((state.programs.mask_shadow, true));
		}
		Some((state.programs.shadow, true))
	})??;
	if program.idx == u16::MAX {
		return None;
	}
	mesh::with_mesh(mesh_handle, |mesh_data| unsafe {
		let transform = mat4_to_bgfx_array(model_matrix);
		let mut triangles = 0;
		for sub_mesh in &mesh_data.sub_meshes {
			bgfx_sys::bgfx_set_transform(transform.as_ptr() as *const _, 1);
			set_uniform(state.u_camera_proj, &view_uniforms.light_view_proj, 1);
			set_uniform(state.u_uv_inversed, &UV_INVERSED, 1);
			apply_model_uniforms(state, model_matrix, joint_matrices);
			set_uniform(state.u_shadow_params, &view_uniforms.depth_params, 1);
			if bind_material {
				set_default_textures(state, &view_uniforms.environment_textures);
				material::apply(material_handle, false);
			}
			material::apply_shadow_state(material_handle, view_uniforms.native_depth);
			#[cfg(target_os = "android")]
			if !bind_material && state.programs.rigid_shadow.idx != u16::MAX {
				if let Some(geometry) = &mesh_data.shadow_geometry {
					geometry.bind(sub_mesh.start_index, sub_mesh.index_count);
					bgfx_sys::bgfx_submit(
						view_id,
						state.programs.rigid_shadow,
						0,
						bgfx_sys::BGFX_DISCARD_ALL as u8,
					);
					triangles += (sub_mesh.index_count / 3) as u64;
					continue;
				}
			}
			mesh_data.bind_vertex_buffer();
			mesh_data.bind_index_buffer(sub_mesh.start_index, sub_mesh.index_count);
			bgfx_sys::bgfx_submit(view_id, program, 0, bgfx_sys::BGFX_DISCARD_ALL as u8);
			triangles += (sub_mesh.index_count / 3) as u64;
		}
		(mesh_data.sub_meshes.len() as u32, triangles)
	})
}

pub fn submit_debug_bounds(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	bounds: &Aabb,
	mesh_handle: Dora3DHandle,
	material_handle: Dora3DHandle,
) -> bool {
	let Some(layout) = mesh::with_mesh(mesh_handle, |mesh| mesh.vertex_layout) else {
		return false;
	};
	submit_debug_bounds_with_layout(view_id, view_uniforms, bounds, &layout, material_handle)
}

pub fn submit_debug_bounds_colored(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	bounds: &Aabb,
	color: Vec4,
	material_handle: Dora3DHandle,
) -> bool {
	material::set_base_color(material_handle, color);
	let layout = mesh::create_vertex_layout();
	submit_debug_bounds_with_layout(view_id, view_uniforms, bounds, &layout, material_handle)
}

pub fn submit_debug_shape_colored(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	kind: u8,
	size: Vec3,
	transform: Mat4,
	color: Vec4,
	material_handle: Dora3DHandle,
) -> bool {
	material::set_base_color(material_handle, color);
	let mut positions = Vec::new();
	let mut segment = |start: Vec3, end: Vec3| {
		positions.push(transform.transform_point3(start));
		positions.push(transform.transform_point3(end));
	};
	match kind {
		1 => {
			let half = size;
			let corners = [
				Vec3::new(-half.x, -half.y, -half.z),
				Vec3::new(half.x, -half.y, -half.z),
				Vec3::new(half.x, half.y, -half.z),
				Vec3::new(-half.x, half.y, -half.z),
				Vec3::new(-half.x, -half.y, half.z),
				Vec3::new(half.x, -half.y, half.z),
				Vec3::new(half.x, half.y, half.z),
				Vec3::new(-half.x, half.y, half.z),
			];
			for (start, end) in [
				(0, 1),
				(1, 2),
				(2, 3),
				(3, 0),
				(4, 5),
				(5, 6),
				(6, 7),
				(7, 4),
				(0, 4),
				(1, 5),
				(2, 6),
				(3, 7),
			] {
				segment(corners[start], corners[end]);
			}
		}
		2 => append_sphere_debug_lines(&mut segment, size.x.max(0.0)),
		3 => append_capsule_debug_lines(&mut segment, size.x.max(0.0), size.y.max(0.0)),
		_ => return false,
	}
	let layout = mesh::create_vertex_layout();
	submit_debug_line_positions(view_id, view_uniforms, &positions, &layout, material_handle)
}

fn append_sphere_debug_lines(segment: &mut impl FnMut(Vec3, Vec3), radius: f32) {
	const SEGMENTS: usize = 16;
	if radius <= 0.0 {
		return;
	}
	for plane in 0..3 {
		for index in 0..SEGMENTS {
			let angle = index as f32 * 2.0 * PI / SEGMENTS as f32;
			let next_angle = (index + 1) as f32 * 2.0 * PI / SEGMENTS as f32;
			let point = |angle: f32| match plane {
				0 => Vec3::new(angle.cos() * radius, angle.sin() * radius, 0.0),
				1 => Vec3::new(angle.cos() * radius, 0.0, angle.sin() * radius),
				_ => Vec3::new(0.0, angle.cos() * radius, angle.sin() * radius),
			};
			segment(point(angle), point(next_angle));
		}
	}
}

fn append_capsule_debug_lines(segment: &mut impl FnMut(Vec3, Vec3), half_height: f32, radius: f32) {
	const SEGMENTS: usize = 16;
	if radius <= 0.0 {
		return;
	}
	for y in [-half_height, half_height] {
		for index in 0..SEGMENTS {
			let angle = index as f32 * 2.0 * PI / SEGMENTS as f32;
			let next_angle = (index + 1) as f32 * 2.0 * PI / SEGMENTS as f32;
			segment(
				Vec3::new(angle.cos() * radius, y, angle.sin() * radius),
				Vec3::new(next_angle.cos() * radius, y, next_angle.sin() * radius),
			);
		}
	}
	for direction_angle in [0.0, PI * 0.5, PI, PI * 1.5] {
		let direction = Vec3::new(direction_angle.cos(), 0.0, direction_angle.sin());
		segment(
			direction * radius + Vec3::Y * half_height,
			direction * radius - Vec3::Y * half_height,
		);
		let mut top = Vec3::Y * (half_height + radius);
		let mut bottom = -Vec3::Y * (half_height + radius);
		for index in 1..=SEGMENTS / 2 {
			let angle = index as f32 * PI * 0.5 / (SEGMENTS / 2) as f32;
			let next_top =
				direction * (radius * angle.sin()) + Vec3::Y * (half_height + radius * angle.cos());
			let next_bottom =
				direction * (radius * angle.sin()) - Vec3::Y * (half_height + radius * angle.cos());
			segment(top, next_top);
			segment(bottom, next_bottom);
			top = next_top;
			bottom = next_bottom;
		}
	}
}

fn submit_debug_line_positions(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	positions: &[Vec3],
	layout: &bgfx_sys::bgfx_vertex_layout_t,
	material_handle: Dora3DHandle,
) -> bool {
	if positions.is_empty() {
		return false;
	}
	let _ = ensure_shaders();
	let state = shader_state();
	let program = choose_program(state, material_handle, None);
	if program.idx == u16::MAX {
		return false;
	}
	let vertices: Vec<_> = positions
		.iter()
		.map(|position| mesh::Vertex {
			position: position.to_array(),
			normal: [0.0, 1.0, 0.0],
			tangent: [1.0, 0.0, 0.0, 1.0],
			color: u32::MAX,
			..Default::default()
		})
		.collect();
	unsafe {
		let mut buffer = MaybeUninit::<bgfx_sys::bgfx_transient_vertex_buffer_t>::zeroed();
		bgfx_sys::bgfx_alloc_transient_vertex_buffer(
			buffer.as_mut_ptr(),
			vertices.len() as u32,
			layout,
		);
		let buffer = buffer.assume_init();
		if buffer.data.is_null() {
			return false;
		}
		ptr::copy_nonoverlapping(
			vertices.as_ptr(),
			buffer.data.cast::<mesh::Vertex>(),
			vertices.len(),
		);
		bgfx_sys::bgfx_discard(bgfx_sys::BGFX_DISCARD_ALL as u8);
		apply_view_uniforms(state, view_uniforms);
		let identity = Mat4::IDENTITY;
		let transform = mat4_to_bgfx_array(&identity);
		bgfx_sys::bgfx_set_transform(transform.as_ptr() as *const _, 1);
		apply_draw_uniforms(state, &identity, None, &DrawLights::default(), None);
		set_default_textures(state, &view_uniforms.environment_textures);
		material::apply(material_handle, false);
		let draw_state = bgfx_sys::BGFX_STATE_WRITE_RGB as u64
			| bgfx_sys::BGFX_STATE_WRITE_A as u64
			| bgfx_sys::BGFX_STATE_DEPTH_TEST_ALWAYS as u64
			| bgfx_sys::BGFX_STATE_PT_LINES as u64
			| bgfx_sys::BGFX_STATE_MSAA as u64;
		bgfx_sys::bgfx_set_state(draw_state, 0);
		bgfx_sys::bgfx_set_transient_vertex_buffer(0, &buffer, 0, vertices.len() as u32);
		bgfx_sys::bgfx_submit(view_id, program, 0, bgfx_sys::BGFX_DISCARD_ALL as u8);
	}
	true
}

fn submit_debug_bounds_with_layout(
	view_id: bgfx_sys::bgfx_view_id_t,
	view_uniforms: &ViewDrawUniforms,
	bounds: &Aabb,
	layout: &bgfx_sys::bgfx_vertex_layout_t,
	material_handle: Dora3DHandle,
) -> bool {
	let _ = ensure_shaders();
	let state = shader_state();
	let program = choose_program(state, material_handle, None);
	if program.idx == u16::MAX {
		return false;
	}
	let min = bounds.min;
	let max = bounds.max;
	let corners = [
		[min.x, min.y, min.z],
		[max.x, min.y, min.z],
		[max.x, max.y, min.z],
		[min.x, max.y, min.z],
		[min.x, min.y, max.z],
		[max.x, min.y, max.z],
		[max.x, max.y, max.z],
		[min.x, max.y, max.z],
	];
	let edges = [
		(0, 1),
		(1, 2),
		(2, 3),
		(3, 0),
		(4, 5),
		(5, 6),
		(6, 7),
		(7, 4),
		(0, 4),
		(1, 5),
		(2, 6),
		(3, 7),
	];
	let mut vertices = Vec::with_capacity(edges.len() * 2);
	for (start, end) in edges {
		for position in [corners[start], corners[end]] {
			vertices.push(mesh::Vertex {
				position,
				normal: [0.0, 1.0, 0.0],
				tangent: [1.0, 0.0, 0.0, 1.0],
				color: u32::MAX,
				..Default::default()
			});
		}
	}

	unsafe {
		let mut buffer = MaybeUninit::<bgfx_sys::bgfx_transient_vertex_buffer_t>::zeroed();
		bgfx_sys::bgfx_alloc_transient_vertex_buffer(
			buffer.as_mut_ptr(),
			vertices.len() as u32,
			layout,
		);
		let buffer = buffer.assume_init();
		if buffer.data.is_null() {
			return false;
		}
		ptr::copy_nonoverlapping(
			vertices.as_ptr(),
			buffer.data.cast::<mesh::Vertex>(),
			vertices.len(),
		);
		bgfx_sys::bgfx_discard(bgfx_sys::BGFX_DISCARD_ALL as u8);
		apply_view_uniforms(state, view_uniforms);
		let identity = Mat4::IDENTITY;
		let transform = mat4_to_bgfx_array(&identity);
		bgfx_sys::bgfx_set_transform(transform.as_ptr() as *const _, 1);
		apply_draw_uniforms(state, &identity, None, &DrawLights::default(), None);
		set_default_textures(state, &view_uniforms.environment_textures);
		material::apply(material_handle, false);
		let draw_state = bgfx_sys::BGFX_STATE_WRITE_RGB as u64
			| bgfx_sys::BGFX_STATE_WRITE_A as u64
			| bgfx_sys::BGFX_STATE_DEPTH_TEST_ALWAYS as u64
			| bgfx_sys::BGFX_STATE_PT_LINES as u64
			| bgfx_sys::BGFX_STATE_MSAA as u64;
		bgfx_sys::bgfx_set_state(draw_state, 0);
		bgfx_sys::bgfx_set_transient_vertex_buffer(0, &buffer, 0, vertices.len() as u32);
		bgfx_sys::bgfx_submit(view_id, program, 0, bgfx_sys::BGFX_DISCARD_ALL as u8);
	}
	true
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn single_shadow_requires_filtered_single_map_and_supported_lights() {
		let mut lights = DrawLights::default();
		lights.point_position_range = [[1.0; 4]; 4];
		let mut shadow = ShadowDrawState {
			native_depth: false,
			matrix: Mat4::IDENTITY,
			far_matrix: Mat4::IDENTITY,
			texture: texture::invalid_handle(),
			bias: 0.0,
			normal_bias: 0.0,
			filter_step: 1.0 / 2048.0,
			far_filter_step: 0.0,
			fade_start: 0.0,
			fade_end: 10.0,
			cascade_count: 1,
		};
		assert!(!single_shadow_lighting(&lights, &shadow));
		shadow.native_depth = true;
		assert!(single_shadow_lighting(&lights, &shadow));
		shadow.cascade_count = 2;
		assert!(!single_shadow_lighting(&lights, &shadow));
		shadow.cascade_count = 1;
		shadow.filter_step = 0.0;
		assert!(!single_shadow_lighting(&lights, &shadow));
		shadow.filter_step = 0.001;
		lights.spot_position_range[0][3] = 2.0;
		assert!(!single_shadow_lighting(&lights, &shadow));
		lights.spot_position_range[0][3] = 0.0;
		lights.secondary_directional_direction[3] = 1.0;
		assert!(!single_shadow_lighting(&lights, &shadow));
		lights.secondary_directional_direction[3] = 0.0;
		lights.overflow_sh[3][2] = 0.1;
		assert!(!single_shadow_lighting(&lights, &shadow));
	}

	#[test]
	fn normal_model_matrix_uses_inverse_transpose() {
		let scale = Mat4::from_scale(Vec3::new(2.0, 4.0, 8.0));
		let rotation = Mat4::from_rotation_z(0.7);
		let model = rotation * scale;
		let expected = rotation * Mat4::from_scale(Vec3::new(0.5, 0.25, 0.125));
		assert!(safe_normal_model_matrix(&model).abs_diff_eq(expected, 1e-6));
	}

	#[test]
	fn normal_model_matrix_falls_back_for_invalid_inverse() {
		for model in [
			Mat4::from_scale(Vec3::new(2.0, 0.0, 4.0)),
			Mat4::from_scale(Vec3::new(f32::NAN, 2.0, 4.0)),
		] {
			let normal_model = safe_normal_model_matrix(&model);
			assert!(normal_model.is_finite());
			assert_eq!(normal_model, Mat4::IDENTITY);
		}
	}

	#[test]
	fn view_draw_uniforms_pack_view_settings_and_textures() {
		let view_proj = Mat4::from_translation(Vec3::new(1.0, 2.0, 3.0));
		let environment = ViewEnvironment {
			settings: EnvironmentSettings {
				diffuse_intensity: 0.25,
				specular_intensity: 0.5,
				exposure: 2.0,
			},
			textures: EnvironmentTextures {
				irradiance: 11,
				irradiance_texture: bgfx_sys::bgfx_texture_handle_t { idx: 21 },
				prefilter: 12,
				prefilter_texture: bgfx_sys::bgfx_texture_handle_t { idx: 22 },
			},
		};
		let fog = ViewFogSettings {
			color: Vec3::new(0.1, 0.2, 0.3),
			density: 0.4,
			start: 5.0,
			height_falloff: 0.6,
			height_base: 7.0,
			sun_color: Vec3::new(0.8, 0.9, 1.0),
			sun_scattering: 0.11,
			max_opacity: 0.12,
		};
		let uniforms = ViewDrawUniforms::new(
			&view_proj,
			Vec3::new(4.0, 5.0, 6.0),
			environment,
			ViewRenderOptions {
				hdr_output: true,
				fog,
			},
		);

		assert_eq!(uniforms.camera_proj, view_proj.to_cols_array());
		assert_eq!(uniforms.view_pos, [4.0, 5.0, 6.0, 0.0]);
		assert_eq!(uniforms.env_diffuse, [1.0, 1.0, 1.0, 0.25]);
		assert_eq!(
			uniforms.env_specular,
			[1.0, (DEFAULT_PREFILTER_MIPS - 1) as f32, 0.0, 0.5]
		);
		assert_eq!(uniforms.pbr_params, [2.0, 1.0, 0.0, 0.0]);
		assert_eq!(uniforms.fog_color_density, [0.1, 0.2, 0.3, 0.4]);
		assert_eq!(uniforms.fog_params, [5.0, 0.6, 7.0, 0.11]);
		assert_eq!(uniforms.fog_sun_color, [0.8, 0.9, 1.0, 0.12]);
		assert_eq!(uniforms.uv_inversed, [0.0, 1.0, 0.0, 0.0]);
		assert_eq!(uniforms.uv_inversed_back, uniforms.uv_inversed);
		assert_eq!(uniforms.emissive_scaling, [1.0, 0.0, 0.0, 0.0]);
		assert_eq!(uniforms.soft_particle_param, [0.0; 4]);
		assert_eq!(uniforms.reconstruction_param1, [0.0; 4]);
		assert_eq!(uniforms.reconstruction_param2, [0.0; 4]);
		assert_eq!(uniforms.misc_flags, [0.0; 4]);
		assert_eq!(uniforms.environment_textures.irradiance, 11);
		assert_eq!(uniforms.environment_textures.irradiance_texture.idx, 21);
		assert_eq!(uniforms.environment_textures.prefilter, 12);
		assert_eq!(uniforms.environment_textures.prefilter_texture.idx, 22);
	}
}
