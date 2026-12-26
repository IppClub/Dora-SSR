use super::types::{transform_aabb, Aabb, Mat4, Vec3};
use super::{next_handle, Dora3DHandle};
use crate::bgfx_rs::bgfx_sys;
use std::collections::HashMap;
use std::mem::MaybeUninit;
use std::sync::{Mutex, OnceLock};

#[repr(C)]
#[derive(Debug, Clone, Copy, Default)]
pub struct Vertex {
	pub position: [f32; 3],
	pub normal: [f32; 3],
	pub tangent: [f32; 4],
	pub uv0: [f32; 2],
	pub uv1: [f32; 2],
	pub color: u32,
	pub joint_indices: [f32; 4],
	pub joint_weights: [f32; 4],
}

#[derive(Debug, Clone)]
pub struct SubMesh {
	pub start_index: u32,
	pub index_count: u32,
	pub material_slot: u32,
}

#[derive(Debug)]
pub struct JointBounds {
	pub joint_index: usize,
	pub bounds: Aabb,
}

#[derive(Debug)]
pub struct MeshData {
	#[cfg(target_os = "android")]
	pub shadow_geometry: Option<ShadowGeometry>,
	pub handle: Dora3DHandle,
	pub vertex_count: u32,
	pub index_count: u32,
	pub resident_bytes: u64,
	pub joint_bounds: Vec<JointBounds>,
	joint_bounds_stale: bool,
	pub sub_meshes: Vec<SubMesh>,
	pub bounds: Aabb,
	pub vertex_layout: bgfx_sys::bgfx_vertex_layout_t,
	vertex_buffer: VertexBuffer,
	index_buffer: IndexBuffer,
}

#[derive(Debug, Clone, Copy)]
enum VertexBuffer {
	Static(bgfx_sys::bgfx_vertex_buffer_handle_t),
	Dynamic(bgfx_sys::bgfx_dynamic_vertex_buffer_handle_t),
}

#[derive(Debug, Clone, Copy)]
enum IndexBuffer {
	Static(bgfx_sys::bgfx_index_buffer_handle_t),
	Dynamic(bgfx_sys::bgfx_dynamic_index_buffer_handle_t),
}

#[cfg(target_os = "android")]
#[derive(Debug)]
pub struct ShadowGeometry {
	vertices: bgfx_sys::bgfx_vertex_buffer_handle_t,
	indices: bgfx_sys::bgfx_index_buffer_handle_t,
	count: u32,
}

// Rigid models have zero joint attributes. Keep every shading attribute at
// its original precision and encode the two zero vectors as bytes.
#[repr(C)]
#[derive(Clone, Copy)]
struct RigidVertex {
	position: [f32; 3],
	normal: [f32; 3],
	tangent: [f32; 4],
	uv0: [f32; 2],
	uv1: [f32; 2],
	color: u32,
	joints: [u8; 8],
}

fn rigid_vertices(vertices: &[Vertex]) -> bool {
	vertices
		.iter()
		.all(|v| v.joint_weights == [0.; 4] && v.joint_indices == [0.; 4])
}

fn short_indices(indices: &[u32]) -> bool {
	// Reserve the primitive restart index.
	indices.iter().all(|&i| i < u16::MAX as u32)
}

// Only the built-in opaque pass can ignore UV seams, colors and normals.
// Match position bits exactly and preserve index order and submesh ranges.
#[cfg(any(target_os = "android", test))]
fn shadow_positions(vertices: &[Vertex], indices: &[u32]) -> Option<(Vec<[f32; 3]>, Vec<u16>)> {
	let mut remap = HashMap::new();
	let mut positions = Vec::new();
	let mut compact = Vec::with_capacity(indices.len());
	for &i in indices {
		let pos = vertices.get(i as usize)?.position;
		let id = *remap.entry(pos.map(f32::to_bits)).or_insert_with(|| {
			positions.push(pos);
			positions.len() - 1
		});
		if id >= u16::MAX as usize {
			return None;
		}
		compact.push(id as u16);
	}
	Some((positions, compact))
}

#[cfg(target_os = "android")]
impl ShadowGeometry {
	fn new(vertices: &[Vertex], indices: &[u32]) -> Option<Self> {
		let (positions, compact) = shadow_positions(vertices, indices)?;
		unsafe {
			let mut layout = MaybeUninit::zeroed();
			bgfx_sys::bgfx_vertex_layout_begin(
				layout.as_mut_ptr(),
				bgfx_sys::bgfx_get_renderer_type(),
			);
			bgfx_sys::bgfx_vertex_layout_add(
				layout.as_mut_ptr(),
				bgfx_sys::BGFX_ATTRIB_POSITION as _,
				3,
				bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
				false,
				false,
			);
			bgfx_sys::bgfx_vertex_layout_end(layout.as_mut_ptr());
			let v = bgfx_sys::bgfx_copy(
				positions.as_ptr() as _,
				std::mem::size_of_val(positions.as_slice()) as u32,
			);
			let vertices = bgfx_sys::bgfx_create_vertex_buffer(v, layout.as_ptr(), 0);
			if vertices.idx == u16::MAX {
				return None;
			}
			let i = bgfx_sys::bgfx_copy(compact.as_ptr() as _, (compact.len() * 2) as u32);
			let indices = bgfx_sys::bgfx_create_index_buffer(i, 0);
			if indices.idx == u16::MAX {
				bgfx_sys::bgfx_destroy_vertex_buffer(vertices);
				return None;
			}
			Some(Self {
				vertices,
				indices,
				count: positions.len() as u32,
			})
		}
	}

	pub fn bind(&self, start: u32, count: u32) {
		unsafe {
			bgfx_sys::bgfx_set_vertex_buffer(0, self.vertices, 0, self.count);
			bgfx_sys::bgfx_set_index_buffer(self.indices, start, count);
		}
	}
}

#[cfg(target_os = "android")]
impl Drop for ShadowGeometry {
	fn drop(&mut self) {
		unsafe {
			bgfx_sys::bgfx_destroy_vertex_buffer(self.vertices);
			bgfx_sys::bgfx_destroy_index_buffer(self.indices);
		}
	}
}

impl Drop for MeshData {
	fn drop(&mut self) {
		unsafe {
			match self.vertex_buffer {
				VertexBuffer::Static(handle) if handle.idx != u16::MAX => {
					bgfx_sys::bgfx_destroy_vertex_buffer(handle);
				}
				VertexBuffer::Dynamic(handle) if handle.idx != u16::MAX => {
					bgfx_sys::bgfx_destroy_dynamic_vertex_buffer(handle);
				}
				_ => {}
			}
			match self.index_buffer {
				IndexBuffer::Static(handle) if handle.idx != u16::MAX => {
					bgfx_sys::bgfx_destroy_index_buffer(handle);
				}
				IndexBuffer::Dynamic(handle) if handle.idx != u16::MAX => {
					bgfx_sys::bgfx_destroy_dynamic_index_buffer(handle);
				}
				_ => {}
			}
		}
	}
}

fn registry() -> &'static Mutex<HashMap<Dora3DHandle, MeshData>> {
	static REGISTRY: OnceLock<Mutex<HashMap<Dora3DHandle, MeshData>>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(HashMap::new()))
}

pub fn create_vertex_layout() -> bgfx_sys::bgfx_vertex_layout_t {
	vertex_layout(false)
}

fn vertex_layout(compact: bool) -> bgfx_sys::bgfx_vertex_layout_t {
	let mut layout = MaybeUninit::<bgfx_sys::bgfx_vertex_layout_t>::zeroed();
	unsafe {
		let layout_ptr = layout.as_mut_ptr();
		bgfx_sys::bgfx_vertex_layout_begin(layout_ptr, bgfx_sys::bgfx_get_renderer_type());
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_POSITION as _,
			3,
			bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_NORMAL as _,
			3,
			bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_TANGENT as _,
			4,
			bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_TEXCOORD0 as _,
			2,
			bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_TEXCOORD1 as _,
			2,
			bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_COLOR0 as _,
			4,
			bgfx_sys::BGFX_ATTRIB_TYPE_UINT8 as _,
			true,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_INDICES as _,
			4,
			if compact {
				bgfx_sys::BGFX_ATTRIB_TYPE_UINT8
			} else {
				bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT
			} as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_add(
			layout_ptr,
			bgfx_sys::BGFX_ATTRIB_WEIGHT as _,
			4,
			if compact {
				bgfx_sys::BGFX_ATTRIB_TYPE_UINT8
			} else {
				bgfx_sys::BGFX_ATTRIB_TYPE_FLOAT
			} as _,
			false,
			false,
		);
		bgfx_sys::bgfx_vertex_layout_end(layout_ptr);
		layout.assume_init()
	}
}

fn create_vertex_buffer<T>(
	vertices: &[T],
	layout: &bgfx_sys::bgfx_vertex_layout_t,
) -> bgfx_sys::bgfx_vertex_buffer_handle_t {
	unsafe {
		let memory = bgfx_sys::bgfx_copy(
			vertices.as_ptr() as *const _,
			std::mem::size_of_val(vertices) as u32,
		);
		bgfx_sys::bgfx_create_vertex_buffer(memory, layout, bgfx_sys::BGFX_BUFFER_NONE as u16)
	}
}

fn create_index_buffer(indices: &[u32], short: bool) -> bgfx_sys::bgfx_index_buffer_handle_t {
	if short {
		let small: Vec<_> = indices.iter().map(|&i| i as u16).collect();
		unsafe {
			let memory = bgfx_sys::bgfx_copy(small.as_ptr() as _, (small.len() * 2) as u32);
			return bgfx_sys::bgfx_create_index_buffer(memory, 0);
		}
	}
	unsafe {
		let memory = bgfx_sys::bgfx_copy(
			indices.as_ptr() as *const _,
			std::mem::size_of_val(indices) as u32,
		);
		bgfx_sys::bgfx_create_index_buffer(memory, bgfx_sys::BGFX_BUFFER_INDEX32 as u16)
	}
}

fn build_bounds(vertices: &[Vertex]) -> Aabb {
	let Some(first) = vertices.first() else {
		return Aabb::zero();
	};
	let mut min = Vec3::from_array(first.position);
	let mut max = min;
	for vertex in &vertices[1..] {
		let point = Vec3::from_array(vertex.position);
		min = min.min(point);
		max = max.max(point);
	}
	Aabb { min, max }
}

fn build_joint_bounds(vertices: &[Vertex]) -> Vec<JointBounds> {
	let mut bounds = HashMap::<usize, Aabb>::new();
	for vertex in vertices {
		let position = Vec3::from_array(vertex.position);
		for influence in 0..4 {
			if vertex.joint_weights[influence] <= f32::EPSILON {
				continue;
			}
			bounds
				.entry(vertex.joint_indices[influence] as usize)
				.or_insert_with(Aabb::empty)
				.include(position);
		}
	}
	let mut result: Vec<_> = bounds
		.into_iter()
		.map(|(joint_index, bounds)| JointBounds {
			joint_index,
			bounds,
		})
		.collect();
	result.sort_by_key(|bounds| bounds.joint_index);
	result
}

pub fn create(
	vertices: Vec<Vertex>,
	indices: Vec<u32>,
	sub_meshes: Option<Vec<SubMesh>>,
) -> Dora3DHandle {
	let handle = next_handle();
	let layout = create_vertex_layout();
	let rigid = cfg!(target_os = "android") && rigid_vertices(&vertices);
	let short = cfg!(target_os = "android") && short_indices(&indices);
	let vertex_buffer = if rigid {
		let packed: Vec<_> = vertices
			.iter()
			.map(|v| RigidVertex {
				position: v.position,
				normal: v.normal,
				tangent: v.tangent,
				uv0: v.uv0,
				uv1: v.uv1,
				color: v.color,
				joints: [0; 8],
			})
			.collect();
		create_vertex_buffer(&packed, &vertex_layout(true))
	} else {
		create_vertex_buffer(&vertices, &layout)
	};
	let index_buffer = create_index_buffer(&indices, short);
	let bounds = build_bounds(&vertices);
	let joint_bounds = build_joint_bounds(&vertices);
	let vertex_count = vertices.len() as u32;
	let index_count = indices.len() as u32;
	let stride = if rigid {
		std::mem::size_of::<RigidVertex>()
	} else {
		std::mem::size_of::<Vertex>()
	};
	let resident_bytes =
		vertex_count as u64 * stride as u64 + index_count as u64 * if short { 2 } else { 4 };
	// The two sets of 16-bit indices cost the same as the old 32-bit set.
	// Combined vertex storage is at most 68 + 12 bytes, down from 92.
	#[cfg(target_os = "android")]
	let shadow_geometry = if rigid && short && indices.len() >= 1024 {
		ShadowGeometry::new(&vertices, &indices)
	} else {
		None
	};
	#[cfg(target_os = "android")]
	let resident_bytes = resident_bytes
		+ shadow_geometry
			.as_ref()
			.map_or(0, |g| g.count as u64 * 12 + index_count as u64 * 2);
	let mesh = MeshData {
		#[cfg(target_os = "android")]
		shadow_geometry,
		handle,
		vertex_count,
		index_count,
		resident_bytes,
		joint_bounds,
		joint_bounds_stale: false,
		sub_meshes: sub_meshes.unwrap_or_else(|| {
			vec![SubMesh {
				start_index: 0,
				index_count: indices.len() as u32,
				material_slot: 0,
			}]
		}),
		bounds,
		vertex_layout: layout,
		vertex_buffer: VertexBuffer::Static(vertex_buffer),
		index_buffer: IndexBuffer::Static(index_buffer),
	};
	registry().lock().unwrap().insert(handle, mesh);
	handle
}

pub fn create_streaming(
	vertices: &[Vertex],
	indices: &[u32],
	sub_meshes: Option<Vec<SubMesh>>,
) -> Option<Dora3DHandle> {
	if vertices.is_empty() || indices.is_empty() {
		return None;
	}
	let layout = create_vertex_layout();
	let vertex_buffer = unsafe {
		bgfx_sys::bgfx_create_dynamic_vertex_buffer(
			vertices.len() as u32,
			&layout,
			bgfx_sys::BGFX_BUFFER_NONE as u16,
		)
	};
	if vertex_buffer.idx == u16::MAX {
		return None;
	}
	let index_buffer = unsafe {
		bgfx_sys::bgfx_create_dynamic_index_buffer(
			indices.len() as u32,
			bgfx_sys::BGFX_BUFFER_INDEX32 as u16,
		)
	};
	if index_buffer.idx == u16::MAX {
		unsafe { bgfx_sys::bgfx_destroy_dynamic_vertex_buffer(vertex_buffer) };
		return None;
	}
	let handle = next_handle();
	registry().lock().unwrap().insert(
		handle,
		MeshData {
			#[cfg(target_os = "android")]
			shadow_geometry: None,
			handle,
			vertex_count: vertices.len() as u32,
			index_count: indices.len() as u32,
			resident_bytes: std::mem::size_of_val(vertices) as u64
				+ std::mem::size_of_val(indices) as u64,
			joint_bounds: build_joint_bounds(vertices),
			joint_bounds_stale: false,
			sub_meshes: sub_meshes.unwrap_or_else(|| {
				vec![SubMesh {
					start_index: 0,
					index_count: indices.len() as u32,
					material_slot: 0,
				}]
			}),
			bounds: build_bounds(vertices),
			vertex_layout: layout,
			vertex_buffer: VertexBuffer::Dynamic(vertex_buffer),
			index_buffer: IndexBuffer::Dynamic(index_buffer),
		},
	);
	Some(handle)
}

pub fn update_streaming_vertices(handle: Dora3DHandle, start: u32, vertices: &[Vertex]) -> bool {
	if vertices.is_empty() {
		return true;
	}
	with_mesh(handle, |mesh| {
		let VertexBuffer::Dynamic(buffer) = mesh.vertex_buffer else {
			return false;
		};
		let memory = unsafe {
			bgfx_sys::bgfx_copy(
				vertices.as_ptr() as *const _,
				std::mem::size_of_val(vertices) as u32,
			)
		};
		unsafe { bgfx_sys::bgfx_update_dynamic_vertex_buffer(buffer, start, memory) };
		true
	})
	.unwrap_or(false)
}

pub fn update_streaming_indices(handle: Dora3DHandle, start: u32, indices: &[u32]) -> bool {
	if indices.is_empty() {
		return true;
	}
	with_mesh(handle, |mesh| {
		let IndexBuffer::Dynamic(buffer) = mesh.index_buffer else {
			return false;
		};
		let memory = unsafe {
			bgfx_sys::bgfx_copy(
				indices.as_ptr() as *const _,
				std::mem::size_of_val(indices) as u32,
			)
		};
		unsafe { bgfx_sys::bgfx_update_dynamic_index_buffer(buffer, start, memory) };
		true
	})
	.unwrap_or(false)
}

pub fn create_dynamic(
	vertices: &[Vertex],
	indices: &[u32],
	sub_meshes: Option<Vec<SubMesh>>,
) -> Option<Dora3DHandle> {
	let handle = create_streaming(vertices, indices, sub_meshes)?;
	if update_dynamic_vertices(handle, vertices) && update_streaming_indices(handle, 0, indices) {
		Some(handle)
	} else {
		let _ = destroy(handle);
		None
	}
}

pub fn update_dynamic_vertices(handle: Dora3DHandle, vertices: &[Vertex]) -> bool {
	update_dynamic_vertices_with_bounds(handle, vertices, true)
}

/// Updates the vertex buffer and its local AABB. Deformation that leaves
/// joint assignments unchanged can reuse the original list of active joints.
pub fn update_dynamic_vertices_with_bounds(
	handle: Dora3DHandle,
	vertices: &[Vertex],
	recompute_joint_bounds: bool,
) -> bool {
	let mut meshes = registry().lock().unwrap();
	let Some(mesh) = meshes.get_mut(&handle) else {
		return false;
	};
	if vertices.len() != mesh.vertex_count as usize {
		return false;
	}
	let VertexBuffer::Dynamic(buffer) = mesh.vertex_buffer else {
		return false;
	};
	let memory = unsafe {
		bgfx_sys::bgfx_copy(
			vertices.as_ptr() as *const _,
			std::mem::size_of_val(vertices) as u32,
		)
	};
	unsafe { bgfx_sys::bgfx_update_dynamic_vertex_buffer(buffer, 0, memory) };
	mesh.bounds = build_bounds(vertices);
	if recompute_joint_bounds {
		mesh.joint_bounds = build_joint_bounds(vertices);
	}
	mesh.joint_bounds_stale = !recompute_joint_bounds;
	true
}

impl MeshData {
	pub fn bind_vertex_buffer(&self) {
		unsafe {
			match self.vertex_buffer {
				VertexBuffer::Static(handle) => {
					bgfx_sys::bgfx_set_vertex_buffer(0, handle, 0, self.vertex_count)
				}
				VertexBuffer::Dynamic(handle) => {
					bgfx_sys::bgfx_set_dynamic_vertex_buffer(0, handle, 0, self.vertex_count)
				}
			}
		}
	}

	pub fn bind_index_buffer(&self, start: u32, count: u32) {
		unsafe {
			match self.index_buffer {
				IndexBuffer::Static(handle) => {
					bgfx_sys::bgfx_set_index_buffer(handle, start, count)
				}
				IndexBuffer::Dynamic(handle) => {
					bgfx_sys::bgfx_set_dynamic_index_buffer(handle, start, count)
				}
			}
		}
	}
}

pub fn destroy(handle: Dora3DHandle) -> bool {
	registry().lock().unwrap().remove(&handle).is_some()
}

pub fn with_mesh<R>(handle: Dora3DHandle, f: impl FnOnce(&MeshData) -> R) -> Option<R> {
	let meshes = registry().lock().unwrap();
	meshes.get(&handle).map(f)
}

pub fn is_static(handle: Dora3DHandle) -> bool {
	with_mesh(handle, |m| {
		matches!(m.vertex_buffer, VertexBuffer::Static(_))
			&& matches!(m.index_buffer, IndexBuffer::Static(_))
	})
	.unwrap_or(false)
}

pub fn bounds(handle: Dora3DHandle) -> Option<Aabb> {
	with_mesh(handle, |mesh| mesh.bounds)
}

pub fn skinned_bounds(handle: Dora3DHandle, joint_matrices: &[Mat4]) -> Option<Aabb> {
	with_mesh(handle, |mesh| {
		if mesh.joint_bounds_stale {
			morph_skinned_bounds(mesh.bounds, &mesh.joint_bounds, joint_matrices)
		} else {
			merge_skinned_bounds(mesh.bounds, &mesh.joint_bounds, joint_matrices)
		}
	})
}

fn morph_skinned_bounds(
	base_bounds: Aabb,
	joint_bounds: &[JointBounds],
	joint_matrices: &[Mat4],
) -> Aabb {
	// Morphs can move vertices outside the original per-joint boxes. The live
	// mesh box transformed by each referenced joint conservatively encloses LBS.
	let mut bounds = base_bounds;
	for joint in joint_bounds {
		if let Some(matrix) = joint_matrices.get(joint.joint_index) {
			let transformed = transform_aabb(matrix, &base_bounds);
			bounds.include(transformed.min);
			bounds.include(transformed.max);
		}
	}
	bounds
}

fn merge_skinned_bounds(
	base_bounds: Aabb,
	joint_bounds: &[JointBounds],
	joint_matrices: &[Mat4],
) -> Aabb {
	let mut bounds = transform_joint_bounds(joint_bounds, joint_matrices).unwrap_or(base_bounds);
	bounds.include(base_bounds.min);
	bounds.include(base_bounds.max);
	bounds
}

fn transform_joint_bounds(joint_bounds: &[JointBounds], joint_matrices: &[Mat4]) -> Option<Aabb> {
	let mut bounds = Aabb::empty();
	for joint in joint_bounds {
		let Some(matrix) = joint_matrices.get(joint.joint_index) else {
			continue;
		};
		let transformed = transform_aabb(matrix, &joint.bounds);
		bounds.include(transformed.min);
		bounds.include(transformed.max);
	}
	bounds.is_valid().then_some(bounds)
}

pub fn submission_counts(handle: Dora3DHandle) -> Option<(u32, u64)> {
	with_mesh(handle, |mesh| {
		let draw_calls = mesh.sub_meshes.len() as u32;
		let triangles = mesh
			.sub_meshes
			.iter()
			.map(|sub_mesh| (sub_mesh.index_count / 3) as u64)
			.sum();
		(draw_calls, triangles)
	})
}

pub fn count() -> usize {
	registry().lock().unwrap().len()
}

pub fn buffer_counts() -> (usize, usize) {
	registry()
		.lock()
		.unwrap()
		.values()
		.fold((0, 0), |(static_count, dynamic_count), mesh| {
			match mesh.vertex_buffer {
				VertexBuffer::Static(_) => (static_count + 1, dynamic_count),
				VertexBuffer::Dynamic(_) => (static_count, dynamic_count + 1),
			}
		})
}

pub fn resident_bytes(handle: Dora3DHandle) -> u64 {
	with_mesh(handle, |mesh| mesh.resident_bytes).unwrap_or(0)
}

pub fn total_resident_bytes() -> u64 {
	registry()
		.lock()
		.unwrap()
		.values()
		.map(|mesh| mesh.resident_bytes)
		.sum()
}

pub fn clear_registry() {
	registry().lock().unwrap().clear();
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn rigid_streams_require_lossless_attributes_and_indices() {
		let mut v = Vertex::default();
		assert!(rigid_vertices(&[v]));
		v.joint_indices[0] = 2.0;
		assert!(!rigid_vertices(&[v]));
		v.joint_indices[0] = 0.0;
		v.joint_weights[0] = f32::EPSILON;
		assert!(!rigid_vertices(&[v]));
		assert!(short_indices(&[0, 65534]));
		assert!(!short_indices(&[65535]));
		assert!(!short_indices(&[65536]));
		assert_eq!(std::mem::size_of::<RigidVertex>(), 68);
	}

	#[test]
	fn shadow_geometry_preserves_order_across_uv_seams() {
		let mut v = [Vertex::default(); 4];
		v[1].position[0] = 1.0;
		v[2].position[1] = 1.0;
		v[3].uv0[0] = 1.0;
		let (positions, indices) = shadow_positions(&v, &[0, 1, 2, 3, 2, 1]).unwrap();
		assert_eq!(positions.len(), 3);
		assert_eq!(indices, [0, 1, 2, 0, 2, 1]);
		v[3].position[0] = f32::EPSILON;
		assert_eq!(shadow_positions(&v, &[0, 3]).unwrap().0.len(), 2);
		assert!(shadow_positions(&v, &[4]).is_none());
	}

	#[test]
	fn morph_skinned_bounds_cover_displaced_vertices_without_rebuilding_joint_boxes() {
		let original = Aabb { min: Vec3::ZERO, max: Vec3::ONE };
		let morphed = Aabb { min: Vec3::ZERO, max: Vec3::new(3.0, 1.0, 1.0) };
		let joint_bounds = [JointBounds { joint_index: 1, bounds: original }];
		let matrices = [Mat4::IDENTITY, Mat4::from_translation(Vec3::X * 5.0)];
		let bounds = morph_skinned_bounds(morphed, &joint_bounds, &matrices);
		assert_eq!(bounds.min, Vec3::ZERO);
		assert_eq!(bounds.max, Vec3::new(8.0, 1.0, 1.0));
		assert_eq!(joint_bounds[0].bounds.max, Vec3::ONE);
	}

	#[test]
	fn skinned_bounds_follow_joint_motion() {
		let joint_bounds = vec![JointBounds {
			joint_index: 0,
			bounds: Aabb {
				min: Vec3::new(-1.0, -1.0, -1.0),
				max: Vec3::new(1.0, 1.0, 1.0),
			},
		}];
		let matrices = vec![Mat4::from_translation(Vec3::new(10.0, 0.0, 0.0))];
		let bounds = transform_joint_bounds(&joint_bounds, &matrices).unwrap();
		assert_eq!(bounds.min, Vec3::new(9.0, -1.0, -1.0));
		assert_eq!(bounds.max, Vec3::new(11.0, 1.0, 1.0));
	}

	#[test]
	fn skinned_bounds_cover_base_and_extreme_pose() {
		let base_bounds = Aabb {
			min: Vec3::new(-2.0, -1.0, -0.5),
			max: Vec3::new(2.0, 1.0, 0.5),
		};
		let joint_bounds = vec![
			JointBounds {
				joint_index: 0,
				bounds: Aabb {
					min: Vec3::new(-0.5, -0.25, -0.25),
					max: Vec3::new(0.5, 0.25, 0.25),
				},
			},
			JointBounds {
				joint_index: 1,
				bounds: Aabb {
					min: Vec3::new(-0.25, -1.0, -0.25),
					max: Vec3::new(0.25, 1.0, 0.25),
				},
			},
		];
		let matrices = vec![
			Mat4::from_translation(Vec3::new(100.0, 40.0, -20.0)),
			Mat4::from_translation(Vec3::new(-80.0, -30.0, 10.0))
				* Mat4::from_rotation_z(std::f32::consts::FRAC_PI_2),
		];

		let bounds = merge_skinned_bounds(base_bounds, &joint_bounds, &matrices);
		assert_eq!(bounds.min, Vec3::new(-81.0, -30.25, -20.25));
		assert_eq!(bounds.max, Vec3::new(100.5, 40.25, 10.25));
	}
}
