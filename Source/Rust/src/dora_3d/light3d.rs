use super::node3d;
use super::types::{Aabb, Vec3};
use super::Dora3DHandle;
use std::collections::{HashMap, HashSet};
use std::sync::{Mutex, OnceLock};

const MAX_DIRECT_POINT_LIGHTS: usize = 4;
const MAX_DIRECT_SPOT_LIGHTS: usize = 2;
const SELECTION_HYSTERESIS: f32 = 1.1;
pub const DEFAULT_SHADOW_DISTANCE: f32 = 20.0;
pub const CASCADE_SHADOW_THRESHOLD: f32 = 30.0;

#[derive(Debug, Clone, Copy)]
struct DirectionalLightData {
	node: Dora3DHandle,
	color: Vec3,
	intensity: f32,
	cast_shadow: bool,
	shadow_bias: f32,
	shadow_normal_bias: f32,
	shadow_softness: f32,
	shadow_distance: f32,
}

#[derive(Debug, Clone, Copy)]
struct PointLightData {
	node: Dora3DHandle,
	color: Vec3,
	intensity: f32,
	range: f32,
}

#[derive(Debug, Clone, Copy)]
struct SpotLightData {
	node: Dora3DHandle,
	color: Vec3,
	intensity: f32,
	range: f32,
	inner_angle: f32,
	outer_angle: f32,
}

#[derive(Debug, Clone, Copy)]
pub struct DirectionalLight {
	pub handle: Dora3DHandle,
	pub direction: Vec3,
	pub radiance: Vec3,
	pub cast_shadow: bool,
	pub shadow_bias: f32,
	pub shadow_normal_bias: f32,
	pub shadow_softness: f32,
	pub shadow_distance: f32,
}

#[derive(Debug, Clone, Copy)]
pub struct PointLight {
	pub handle: Dora3DHandle,
	pub position: Vec3,
	pub radiance: Vec3,
	pub range: f32,
}

#[derive(Debug, Clone, Copy)]
pub struct SpotLight {
	pub handle: Dora3DHandle,
	pub position: Vec3,
	pub direction: Vec3,
	pub radiance: Vec3,
	pub range: f32,
	pub inner_cos: f32,
	pub outer_cos: f32,
}

#[derive(Debug, Clone, Default)]
pub struct SceneLights {
	pub directional: Option<DirectionalLight>,
	pub secondary_directional: Option<DirectionalLight>,
	pub points: Vec<PointLight>,
	pub spots: Vec<SpotLight>,
}

#[derive(Debug, Clone, Copy)]
pub struct DrawLights {
	pub directional_direction: [f32; 4],
	pub directional_color: [f32; 4],
	pub secondary_directional_direction: [f32; 4],
	pub secondary_directional_color: [f32; 4],
	pub point_position_range: [[f32; 4]; MAX_DIRECT_POINT_LIGHTS],
	pub point_color_intensity: [[f32; 4]; MAX_DIRECT_POINT_LIGHTS],
	pub spot_position_range: [[f32; 4]; MAX_DIRECT_SPOT_LIGHTS],
	pub spot_direction_inner: [[f32; 4]; MAX_DIRECT_SPOT_LIGHTS],
	pub spot_color_outer: [[f32; 4]; MAX_DIRECT_SPOT_LIGHTS],
	pub overflow_sh: [[f32; 4]; 4],
}

impl Default for DrawLights {
	fn default() -> Self {
		Self {
			directional_direction: [0.0; 4],
			directional_color: [0.0; 4],
			secondary_directional_direction: [0.0; 4],
			secondary_directional_color: [0.0; 4],
			point_position_range: [[0.0; 4]; MAX_DIRECT_POINT_LIGHTS],
			point_color_intensity: [[0.0; 4]; MAX_DIRECT_POINT_LIGHTS],
			spot_position_range: [[0.0; 4]; MAX_DIRECT_SPOT_LIGHTS],
			spot_direction_inner: [[0.0; 4]; MAX_DIRECT_SPOT_LIGHTS],
			spot_color_outer: [[0.0; 4]; MAX_DIRECT_SPOT_LIGHTS],
			overflow_sh: [[0.0; 4]; 4],
		}
	}
}

#[derive(Debug, Default)]
struct LightRegistry {
	directional: HashMap<Dora3DHandle, DirectionalLightData>,
	points: HashMap<Dora3DHandle, PointLightData>,
	spots: HashMap<Dora3DHandle, SpotLightData>,
	selected_by_visual: HashMap<Dora3DHandle, [Dora3DHandle; MAX_DIRECT_POINT_LIGHTS]>,
}

fn registry() -> &'static Mutex<LightRegistry> {
	static REGISTRY: OnceLock<Mutex<LightRegistry>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(LightRegistry::default()))
}

fn srgb_to_linear_component(value: f32) -> f32 {
	let value = value.clamp(0.0, 1.0);
	if value <= 0.04045 {
		value / 12.92
	} else {
		((value + 0.055) / 1.055).powf(2.4)
	}
}

fn linear_color(color: Vec3) -> Vec3 {
	Vec3::new(
		srgb_to_linear_component(color.x),
		srgb_to_linear_component(color.y),
		srgb_to_linear_component(color.z),
	)
}

fn luminance(color: Vec3) -> f32 {
	color.dot(Vec3::new(0.2126, 0.7152, 0.0722))
}

pub fn create_directional(node: Dora3DHandle) -> bool {
	if !node3d::exists(node) {
		return false;
	}
	registry().lock().unwrap().directional.insert(
		node,
		DirectionalLightData {
			node,
			color: Vec3::ONE,
			intensity: 1.0,
			cast_shadow: false,
			shadow_bias: 0.004,
			shadow_normal_bias: 0.02,
			shadow_softness: 1.5,
			shadow_distance: DEFAULT_SHADOW_DISTANCE,
		},
	);
	true
}

pub fn create_point(node: Dora3DHandle) -> bool {
	if !node3d::exists(node) {
		return false;
	}
	registry().lock().unwrap().points.insert(
		node,
		PointLightData {
			node,
			color: Vec3::ONE,
			intensity: 1.0,
			range: 10.0,
		},
	);
	true
}

pub fn create_spot(node: Dora3DHandle) -> bool {
	if !node3d::exists(node) {
		return false;
	}
	registry().lock().unwrap().spots.insert(
		node,
		SpotLightData {
			node,
			color: Vec3::ONE,
			intensity: 1.0,
			range: 20.0,
			inner_angle: 20.0,
			outer_angle: 35.0,
		},
	);
	true
}

pub fn destroy_node(node: Dora3DHandle) {
	let mut lights = registry().lock().unwrap();
	lights.directional.remove(&node);
	lights.points.remove(&node);
	lights.spots.remove(&node);
}

pub fn remove_visual_selection(visual: Dora3DHandle) {
	registry()
		.lock()
		.unwrap()
		.selected_by_visual
		.remove(&visual);
}

pub fn set_directional_color(node: Dora3DHandle, color: Vec3) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.color = color.clamp(Vec3::ZERO, Vec3::ONE);
	true
}

pub fn directional_color(node: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.color)
}

pub fn set_directional_intensity(node: Dora3DHandle, intensity: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.intensity = intensity.max(0.0);
	true
}

pub fn directional_intensity(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.intensity)
}

pub fn set_directional_cast_shadow(node: Dora3DHandle, enabled: bool) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.cast_shadow = enabled;
	true
}

pub fn directional_cast_shadow(node: Dora3DHandle) -> Option<bool> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.cast_shadow)
}

pub fn set_directional_shadow_bias(node: Dora3DHandle, bias: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.shadow_bias = bias.max(0.0);
	true
}

pub fn directional_shadow_bias(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.shadow_bias)
}

pub fn set_directional_shadow_normal_bias(node: Dora3DHandle, bias: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.shadow_normal_bias = bias.max(0.0);
	true
}

pub fn directional_shadow_normal_bias(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.shadow_normal_bias)
}

pub fn set_directional_shadow_softness(node: Dora3DHandle, softness: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.shadow_softness = softness.max(0.0);
	true
}

pub fn directional_shadow_softness(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.shadow_softness)
}

pub fn set_directional_shadow_distance(node: Dora3DHandle, distance: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.directional.get_mut(&node) else {
		return false;
	};
	light.shadow_distance = distance.clamp(2.0, 500.0);
	true
}

pub fn directional_shadow_distance(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.directional
		.get(&node)
		.map(|light| light.shadow_distance)
}

pub fn scene_shadow_cascade_count(root: Dora3DHandle) -> i32 {
	let lights = registry().lock().unwrap();
	for light in lights.directional.values() {
		if !light.cast_shadow || light.intensity <= 0.0 {
			continue;
		}
		let mut node = Some(light.node);
		while let Some(handle) = node {
			if handle == root {
				return if light.shadow_distance > CASCADE_SHADOW_THRESHOLD {
					2
				} else {
					1
				};
			}
			node = node3d::parent(handle);
		}
	}
	0
}

pub fn scene_has_shadow_light(root: Dora3DHandle) -> bool {
	scene_shadow_cascade_count(root) > 0
}

pub fn set_point_color(node: Dora3DHandle, color: Vec3) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.points.get_mut(&node) else {
		return false;
	};
	light.color = color.clamp(Vec3::ZERO, Vec3::ONE);
	true
}

pub fn point_color(node: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.points
		.get(&node)
		.map(|light| light.color)
}

pub fn set_point_intensity(node: Dora3DHandle, intensity: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.points.get_mut(&node) else {
		return false;
	};
	light.intensity = intensity.max(0.0);
	true
}

pub fn point_intensity(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.points
		.get(&node)
		.map(|light| light.intensity)
}

pub fn set_point_range(node: Dora3DHandle, range: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.points.get_mut(&node) else {
		return false;
	};
	light.range = range.max(0.0);
	true
}

pub fn point_range(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.points
		.get(&node)
		.map(|light| light.range)
}

pub fn set_spot_color(node: Dora3DHandle, color: Vec3) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.spots.get_mut(&node) else {
		return false;
	};
	light.color = color.clamp(Vec3::ZERO, Vec3::ONE);
	true
}

pub fn spot_color(node: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.spots
		.get(&node)
		.map(|light| light.color)
}

pub fn set_spot_intensity(node: Dora3DHandle, intensity: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.spots.get_mut(&node) else {
		return false;
	};
	light.intensity = intensity.max(0.0);
	true
}

pub fn spot_intensity(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.spots
		.get(&node)
		.map(|light| light.intensity)
}

pub fn set_spot_range(node: Dora3DHandle, range: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.spots.get_mut(&node) else {
		return false;
	};
	light.range = range.max(0.0);
	true
}

pub fn spot_range(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.spots
		.get(&node)
		.map(|light| light.range)
}

pub fn set_spot_inner_angle(node: Dora3DHandle, degrees: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.spots.get_mut(&node) else {
		return false;
	};
	light.inner_angle = degrees.clamp(0.5, 89.0);
	if light.outer_angle < light.inner_angle {
		light.outer_angle = light.inner_angle;
	}
	true
}

pub fn spot_inner_angle(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.spots
		.get(&node)
		.map(|light| light.inner_angle)
}

pub fn set_spot_outer_angle(node: Dora3DHandle, degrees: f32) -> bool {
	let mut lights = registry().lock().unwrap();
	let Some(light) = lights.spots.get_mut(&node) else {
		return false;
	};
	light.outer_angle = degrees.clamp(0.5, 89.5);
	if light.inner_angle > light.outer_angle {
		light.inner_angle = light.outer_angle;
	}
	true
}

pub fn spot_outer_angle(node: Dora3DHandle) -> Option<f32> {
	registry()
		.lock()
		.unwrap()
		.spots
		.get(&node)
		.map(|light| light.outer_angle)
}

pub fn collect_scene(nodes: &[Dora3DHandle]) -> SceneLights {
	let node_set: HashSet<_> = nodes.iter().copied().collect();
	let lights = registry().lock().unwrap();
	let mut directionals = Vec::new();
	for light in lights.directional.values() {
		if !node_set.contains(&light.node) || light.intensity <= 0.0 {
			continue;
		}
		let Some(world) = node3d::world_matrix(light.node) else {
			continue;
		};
		let direction = world.transform_vector3(Vec3::Z).normalize_or_zero();
		let radiance = linear_color(light.color) * light.intensity;
		directionals.push(DirectionalLight {
			handle: light.node,
			direction,
			radiance,
			cast_shadow: light.cast_shadow,
			shadow_bias: light.shadow_bias,
			shadow_normal_bias: light.shadow_normal_bias,
			shadow_softness: light.shadow_softness,
			shadow_distance: light.shadow_distance,
		});
	}
	directionals.sort_by(|a, b| {
		b.cast_shadow
			.cmp(&a.cast_shadow)
			.then_with(|| luminance(b.radiance).total_cmp(&luminance(a.radiance)))
			.then_with(|| a.handle.cmp(&b.handle))
	});

	let mut points = Vec::new();
	for light in lights.points.values() {
		if !node_set.contains(&light.node) || light.intensity <= 0.0 || light.range <= 0.0 {
			continue;
		}
		let Some(world) = node3d::world_matrix(light.node) else {
			continue;
		};
		points.push(PointLight {
			handle: light.node,
			position: world.transform_point3(Vec3::ZERO),
			radiance: linear_color(light.color) * light.intensity,
			range: light.range,
		});
	}
	points.sort_by_key(|light| light.handle);

	let mut spots = Vec::new();
	for light in lights.spots.values() {
		if !node_set.contains(&light.node) || light.intensity <= 0.0 || light.range <= 0.0 {
			continue;
		}
		let Some(world) = node3d::world_matrix(light.node) else {
			continue;
		};
		let direction = world.transform_vector3(-Vec3::Z).normalize_or_zero();
		if direction.length_squared() <= f32::EPSILON {
			continue;
		}
		let inner = light.inner_angle.min(light.outer_angle).to_radians().cos();
		let outer = light.outer_angle.to_radians().cos();
		spots.push(SpotLight {
			handle: light.node,
			position: world.transform_point3(Vec3::ZERO),
			direction,
			radiance: linear_color(light.color) * light.intensity,
			range: light.range,
			inner_cos: inner,
			outer_cos: outer.min(inner - 1.0e-4),
		});
	}
	spots.sort_by_key(|light| light.handle);

	let mut dir_iter = directionals.into_iter();
	SceneLights {
		directional: dir_iter.next(),
		secondary_directional: dir_iter.next(),
		points,
		spots,
	}
}

fn distance_to_aabb(point: Vec3, bounds: &Aabb) -> f32 {
	(point - point.clamp(bounds.min, bounds.max)).length()
}

fn attenuation(distance: f32, range: f32) -> f32 {
	if range <= 0.0 || distance >= range {
		return 0.0;
	}
	let normalized = distance / range;
	let cutoff = (1.0 - normalized.powi(4)).clamp(0.0, 1.0);
	cutoff * cutoff / distance.powi(2).max(0.01)
}

pub fn prepare_draw(visual: Dora3DHandle, bounds: &Aabb, scene: &SceneLights) -> DrawLights {
	let mut draw = DrawLights::default();
	if let Some(light) = scene.directional {
		draw.directional_direction = [light.direction.x, light.direction.y, light.direction.z, 1.0];
		draw.directional_color = [light.radiance.x, light.radiance.y, light.radiance.z, 1.0];
	}
	if let Some(light) = scene.secondary_directional {
		draw.secondary_directional_direction =
			[light.direction.x, light.direction.y, light.direction.z, 1.0];
		draw.secondary_directional_color =
			[light.radiance.x, light.radiance.y, light.radiance.z, 1.0];
	}

	if !scene.spots.is_empty() {
		let mut spot_candidates: Vec<_> = scene
			.spots
			.iter()
			.filter_map(|light| {
				let distance = distance_to_aabb(light.position, bounds);
				let atten = attenuation(distance, light.range);
				if atten <= 0.0 {
					return None;
				}
				let score = luminance(light.radiance) * atten;
				Some((*light, score))
			})
			.collect();
		spot_candidates.sort_by(|(a, a_score), (b, b_score)| {
			b_score
				.total_cmp(a_score)
				.then_with(|| a.handle.cmp(&b.handle))
		});
		for (index, (light, _)) in spot_candidates.iter().take(MAX_DIRECT_SPOT_LIGHTS).enumerate() {
			draw.spot_position_range[index] = [
				light.position.x,
				light.position.y,
				light.position.z,
				light.range,
			];
			draw.spot_direction_inner[index] = [
				light.direction.x,
				light.direction.y,
				light.direction.z,
				light.inner_cos,
			];
			draw.spot_color_outer[index] = [
				light.radiance.x,
				light.radiance.y,
				light.radiance.z,
				light.outer_cos,
			];
		}
	}

	let previous = registry()
		.lock()
		.unwrap()
		.selected_by_visual
		.get(&visual)
		.copied()
		.unwrap_or([0; MAX_DIRECT_POINT_LIGHTS]);
	let previous: HashSet<_> = previous.into_iter().filter(|handle| *handle != 0).collect();
	let mut candidates: Vec<_> = scene
		.points
		.iter()
		.filter_map(|light| {
			let distance = distance_to_aabb(light.position, bounds);
			let attenuation = attenuation(distance, light.range);
			if attenuation <= 0.0 {
				return None;
			}
			let mut score = luminance(light.radiance) * attenuation;
			if previous.contains(&light.handle) {
				score *= SELECTION_HYSTERESIS;
			}
			Some((*light, score))
		})
		.collect();
	candidates.sort_by(|(a, a_score), (b, b_score)| {
		b_score
			.total_cmp(a_score)
			.then_with(|| a.handle.cmp(&b.handle))
	});

	let mut selected = [0; MAX_DIRECT_POINT_LIGHTS];
	for (index, (light, _)) in candidates.iter().take(MAX_DIRECT_POINT_LIGHTS).enumerate() {
		selected[index] = light.handle;
		draw.point_position_range[index] = [
			light.position.x,
			light.position.y,
			light.position.z,
			light.range,
		];
		draw.point_color_intensity[index] =
			[light.radiance.x, light.radiance.y, light.radiance.z, 1.0];
	}
	registry()
		.lock()
		.unwrap()
		.selected_by_visual
		.insert(visual, selected);

	let center = (bounds.min + bounds.max) * 0.5;
	for (light, _) in candidates.iter().skip(MAX_DIRECT_POINT_LIGHTS) {
		let offset = light.position - center;
		let distance = offset.length();
		let direction = offset.normalize_or_zero();
		let radiance = light.radiance * attenuation(distance, light.range);
		let coefficients = [
			0.25,
			0.5 * direction.x,
			0.5 * direction.y,
			0.5 * direction.z,
		];
		for (index, coefficient) in coefficients.into_iter().enumerate() {
			draw.overflow_sh[index][0] += radiance.x * coefficient;
			draw.overflow_sh[index][1] += radiance.y * coefficient;
			draw.overflow_sh[index][2] += radiance.z * coefficient;
		}
	}
	draw
}

pub fn clear_registry() {
	*registry().lock().unwrap() = LightRegistry::default();
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn attenuation_is_zero_outside_range() {
		assert_eq!(attenuation(10.0, 10.0), 0.0);
		assert_eq!(attenuation(11.0, 10.0), 0.0);
		assert!(attenuation(1.0, 10.0) > attenuation(5.0, 10.0));
	}

	#[test]
	fn distance_to_bounds_uses_closest_point() {
		let bounds = Aabb {
			min: Vec3::splat(-1.0),
			max: Vec3::splat(1.0),
		};
		assert_eq!(distance_to_aabb(Vec3::ZERO, &bounds), 0.0);
		assert_eq!(distance_to_aabb(Vec3::new(3.0, 0.0, 0.0), &bounds), 2.0);
	}

	#[test]
	fn shadow_light_is_scoped_to_its_scene_root() {
		let root = node3d::create();
		let other_root = node3d::create();
		let light = node3d::create();
		assert!(node3d::add_child(root, light, 0, None));
		assert!(create_directional(light));
		assert!(!scene_has_shadow_light(root));
		assert!(set_directional_cast_shadow(light, true));
		assert!(scene_has_shadow_light(root));
		assert!(!scene_has_shadow_light(other_root));
		assert!(set_directional_shadow_bias(light, 0.006));
		assert!(set_directional_shadow_normal_bias(light, 0.03));
		assert_eq!(directional_shadow_bias(light), Some(0.006));
		assert_eq!(directional_shadow_normal_bias(light), Some(0.03));
		assert!(node3d::destroy(root));
		assert!(node3d::destroy(other_root));
		destroy_node(light);
		assert!(node3d::destroy(light));
	}

	#[test]
	fn spotlight_slots_use_nearest_equal_intensity_lights_and_local_negative_z() {
		let spots: Vec<_> = [1.0, 3.0, 2.0, 25.0]
			.into_iter()
			.map(|x| {
				let handle = node3d::create();
				assert!(create_spot(handle));
				assert!(node3d::set_position(handle, Vec3::new(x, 0.0, 0.0)));
				assert!(set_spot_range(handle, 10.0));
				assert!(set_spot_color(handle, Vec3::new(1.0, 0.0, 0.0)));
				assert!(set_spot_inner_angle(handle, 45.0));
				assert_eq!(spot_outer_angle(handle), Some(45.0));
				assert!(set_spot_outer_angle(handle, 30.0));
				assert_eq!(spot_inner_angle(handle), Some(30.0));
				assert!(set_spot_inner_angle(handle, 10.0));
				handle
			})
			.collect();
		assert!(node3d::set_rotation(
			spots[2],
			super::super::types::Quaternion::from_rotation_y(std::f32::consts::FRAC_PI_2),
		));
		let scene = collect_scene(&spots);
		let draw = prepare_draw(spots[0], &Aabb { min: Vec3::ZERO, max: Vec3::ZERO }, &scene);
		assert_eq!(draw.spot_position_range, [[1.0, 0.0, 0.0, 10.0], [2.0, 0.0, 0.0, 10.0]]);
		assert_eq!(draw.spot_direction_inner[0], [0.0, 0.0, -1.0, 10.0_f32.to_radians().cos()]);
		assert!((draw.spot_direction_inner[1][0] + 1.0).abs() < 1.0e-6);
		assert_eq!(draw.spot_color_outer[0], [1.0, 0.0, 0.0, 30.0_f32.to_radians().cos()]);
		remove_visual_selection(spots[0]);
		for handle in spots {
			destroy_node(handle);
			assert!(node3d::destroy(handle));
		}
	}

	#[test]
	fn shadow_caster_precedes_brighter_rim_and_only_two_directionals_are_packed() {
		let key = node3d::create();
		let rim = node3d::create();
		let fill = node3d::create();
		for handle in [key, rim, fill] {
			assert!(create_directional(handle));
		}
		assert!(set_directional_cast_shadow(key, true));
		assert!(set_directional_intensity(rim, 4.0));
		assert!(set_directional_intensity(fill, 2.0));
		let scene = collect_scene(&[fill, key, rim]);
		assert_eq!(scene.directional.unwrap().handle, key);
		assert_eq!(scene.secondary_directional.unwrap().handle, rim);
		let draw = prepare_draw(key, &Aabb { min: Vec3::ZERO, max: Vec3::ZERO }, &scene);
		assert_eq!(draw.directional_direction, [0.0, 0.0, 1.0, 1.0]);
		assert_eq!(draw.secondary_directional_color, [4.0, 4.0, 4.0, 1.0]);
		remove_visual_selection(key);
		for handle in [key, rim, fill] {
			destroy_node(handle);
			assert!(node3d::destroy(handle));
		}
	}

	#[test]
	fn shadow_distance_clamps_and_selects_cascades_above_threshold() {
		let root = node3d::create();
		let light = node3d::create();
		assert!(node3d::add_child(root, light, 0, None));
		assert!(create_directional(light));
		assert_eq!(directional_shadow_distance(light), Some(DEFAULT_SHADOW_DISTANCE));
		assert_eq!(scene_shadow_cascade_count(root), 0);
		assert!(set_directional_cast_shadow(light, true));
		for (value, distance, count) in [(0.0, 2.0, 1), (30.0, 30.0, 1), (30.1, 30.1, 2), (750.0, 500.0, 2)] {
			assert!(set_directional_shadow_distance(light, value));
			assert_eq!(directional_shadow_distance(light), Some(distance));
			assert_eq!(scene_shadow_cascade_count(root), count);
		}
		destroy_node(light);
		assert!(node3d::destroy(light));
		assert!(node3d::destroy(root));
	}

	#[test]
	fn six_candidates_fill_four_direct_slots_and_overflow_sh() {
		let scene = SceneLights {
			directional: None,
			secondary_directional: None,
			points: (1..=6)
				.map(|handle| PointLight {
					handle,
					position: Vec3::new(handle as f32 * 0.1, 0.0, 1.0),
					radiance: Vec3::ONE,
					range: 10.0,
				})
				.collect(),
			spots: Vec::new(),
		};
		let draw = prepare_draw(
			100,
			&Aabb {
				min: Vec3::splat(-0.5),
				max: Vec3::splat(0.5),
			},
			&scene,
		);
		assert_eq!(
			draw.point_position_range
				.iter()
				.filter(|light| light[3] > 0.0)
				.count(),
			4
		);
		assert!(draw
			.overflow_sh
			.iter()
			.flat_map(|coefficient| coefficient.iter().take(3))
			.any(|value| value.abs() > 0.0));
		remove_visual_selection(100);
	}
}
