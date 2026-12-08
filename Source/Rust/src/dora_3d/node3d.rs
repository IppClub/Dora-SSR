use super::skinning::{normalize_rotation, NodePose, TransformUpdate};
use super::types::{euler_deg_from_quaternion, quaternion_from_euler_deg, Mat4, Quaternion, Vec3};
use super::{next_handle, Dora3DHandle, INVALID_HANDLE};
use std::collections::HashMap;
use std::sync::{Mutex, OnceLock};

#[derive(Debug, Clone)]
pub struct Node3DData {
	pub handle: Dora3DHandle,
	pub parent: Option<Dora3DHandle>,
	pub children: Vec<Dora3DHandle>,
	pub order: i32,
	pub tag: String,
	pub visible: bool,
	pub position: Vec3,
	pub scale: Vec3,
	pub euler_deg: Vec3,
	pub rotation: Quaternion,
	pub local_matrix: Mat4,
	pub world_matrix: Mat4,
	pub local_dirty: bool,
	pub world_dirty: bool,
}

impl Node3DData {
	fn new(handle: Dora3DHandle) -> Self {
		Self {
			handle,
			parent: None,
			children: Vec::new(),
			order: 0,
			tag: String::new(),
			visible: true,
			position: Vec3::ZERO,
			scale: Vec3::ONE,
			euler_deg: Vec3::ZERO,
			rotation: Quaternion::IDENTITY,
			local_matrix: Mat4::IDENTITY,
			world_matrix: Mat4::IDENTITY,
			local_dirty: true,
			world_dirty: true,
		}
	}

	fn rebuild_local_matrix(&mut self) {
		self.local_matrix =
			Mat4::from_scale_rotation_translation(self.scale, self.rotation, self.position);
		self.local_dirty = false;
	}
}

fn registry() -> &'static Mutex<HashMap<Dora3DHandle, Node3DData>> {
	static REGISTRY: OnceLock<Mutex<HashMap<Dora3DHandle, Node3DData>>> = OnceLock::new();
	REGISTRY.get_or_init(|| Mutex::new(HashMap::new()))
}

fn mark_subtree_world_dirty(nodes: &mut HashMap<Dora3DHandle, Node3DData>, handle: Dora3DHandle) {
	let children = match nodes.get_mut(&handle) {
		Some(node) => {
			node.world_dirty = true;
			node.children.clone()
		}
		None => return,
	};
	for child in children {
		mark_subtree_world_dirty(nodes, child);
	}
}

fn update_world_internal(
	nodes: &mut HashMap<Dora3DHandle, Node3DData>,
	handle: Dora3DHandle,
) -> Option<Mat4> {
	let (parent, local_dirty, world_dirty) = {
		let node = nodes.get(&handle)?;
		(node.parent, node.local_dirty, node.world_dirty)
	};
	if !local_dirty && !world_dirty {
		return nodes.get(&handle).map(|node| node.world_matrix);
	}
	let parent_world = if let Some(parent_handle) = parent {
		update_world_internal(nodes, parent_handle)?
	} else {
		Mat4::IDENTITY
	};
	let local = {
		let node = nodes.get_mut(&handle)?;
		if node.local_dirty {
			node.rebuild_local_matrix();
		}
		node.local_matrix
	};
	let world = parent_world * local;
	let node = nodes.get_mut(&handle)?;
	node.world_matrix = world;
	node.world_dirty = false;
	Some(world)
}

fn remove_child_link(
	nodes: &mut HashMap<Dora3DHandle, Node3DData>,
	parent: Dora3DHandle,
	child: Dora3DHandle,
) {
	if let Some(parent_node) = nodes.get_mut(&parent) {
		parent_node.children.retain(|candidate| *candidate != child);
	}
}

fn destroy_internal(nodes: &mut HashMap<Dora3DHandle, Node3DData>, handle: Dora3DHandle) {
	let (parent, children) = match nodes.remove(&handle) {
		Some(node) => (node.parent, node.children),
		None => return,
	};
	if let Some(parent_handle) = parent {
		remove_child_link(nodes, parent_handle, handle);
	}
	for child in children {
		if let Some(child_node) = nodes.get_mut(&child) {
			child_node.parent = None;
		}
		mark_subtree_world_dirty(nodes, child);
	}
}

pub fn create() -> Dora3DHandle {
	let handle = next_handle();
	let mut nodes = registry().lock().unwrap();
	nodes.insert(handle, Node3DData::new(handle));
	handle
}

pub fn destroy(handle: Dora3DHandle) -> bool {
	let mut nodes = registry().lock().unwrap();
	if !nodes.contains_key(&handle) {
		return false;
	}
	destroy_internal(&mut nodes, handle);
	true
}

fn clone_subtree_internal(
	nodes: &mut HashMap<Dora3DHandle, Node3DData>,
	source: Dora3DHandle,
	parent: Option<Dora3DHandle>,
	map: &mut HashMap<Dora3DHandle, Dora3DHandle>,
	cloned_nodes: &mut Vec<Dora3DHandle>,
) -> Option<Dora3DHandle> {
	let source_node = nodes.get(&source)?.clone();
	let handle = next_handle();
	let mut cloned = Node3DData::new(handle);
	cloned.parent = parent;
	cloned.order = source_node.order;
	cloned.tag = source_node.tag;
	cloned.visible = source_node.visible;
	cloned.position = source_node.position;
	cloned.scale = source_node.scale;
	cloned.euler_deg = source_node.euler_deg;
	cloned.rotation = source_node.rotation;
	cloned.local_dirty = true;
	cloned.world_dirty = true;
	nodes.insert(handle, cloned);
	map.insert(source, handle);
	cloned_nodes.push(handle);

	let mut children = Vec::new();
	for child in source_node.children {
		if let Some(cloned_child) =
			clone_subtree_internal(nodes, child, Some(handle), map, cloned_nodes)
		{
			children.push(cloned_child);
		}
	}
	if let Some(cloned_node) = nodes.get_mut(&handle) {
		cloned_node.children = children;
	}
	Some(handle)
}

pub fn clone_subtree(
	source: Dora3DHandle,
) -> Option<(
	Dora3DHandle,
	HashMap<Dora3DHandle, Dora3DHandle>,
	Vec<Dora3DHandle>,
)> {
	let mut nodes = registry().lock().unwrap();
	if !nodes.contains_key(&source) {
		return None;
	}
	let mut map = HashMap::new();
	let mut cloned_nodes = Vec::new();
	let root = clone_subtree_internal(&mut nodes, source, None, &mut map, &mut cloned_nodes)?;
	Some((root, map, cloned_nodes))
}

pub fn exists(handle: Dora3DHandle) -> bool {
	registry().lock().unwrap().contains_key(&handle)
}

pub fn world_matrices(handles: &[Dora3DHandle]) -> HashMap<Dora3DHandle, Mat4> {
	let mut matrices = HashMap::with_capacity(handles.len());
	world_matrices_into(handles, &mut matrices);
	matrices
}

pub fn world_matrices_into(handles: &[Dora3DHandle], matrices: &mut HashMap<Dora3DHandle, Mat4>) {
	matrices.clear();
	matrices.reserve(handles.len());
	let mut nodes = registry().lock().unwrap();
	for handle in handles {
		if let Some(world) = update_world_internal(&mut nodes, *handle) {
			matrices.insert(*handle, world);
		}
	}
}

pub fn add_child(parent: Dora3DHandle, child: Dora3DHandle, order: i32, tag: Option<&str>) -> bool {
	if parent == INVALID_HANDLE || child == INVALID_HANDLE || parent == child {
		return false;
	}
	let mut nodes = registry().lock().unwrap();
	if !nodes.contains_key(&parent) || !nodes.contains_key(&child) {
		return false;
	}
	let mut ancestor = Some(parent);
	while let Some(handle) = ancestor {
		if handle == child {
			return false;
		}
		ancestor = nodes.get(&handle).and_then(|node| node.parent);
	}
	let old_parent = nodes.get(&child).and_then(|node| node.parent);
	if let Some(old_parent_handle) = old_parent {
		remove_child_link(&mut nodes, old_parent_handle, child);
	}
	if let Some(child_node) = nodes.get_mut(&child) {
		child_node.parent = Some(parent);
		child_node.order = order;
		if let Some(tag_value) = tag {
			child_node.tag = tag_value.to_owned();
		}
		child_node.world_dirty = true;
	}
	let mut children = nodes
		.get(&parent)
		.map(|parent_node| parent_node.children.clone())
		.unwrap_or_default();
	children.retain(|candidate| *candidate != child);
	children.push(child);
	let mut ordered_children: Vec<(Dora3DHandle, i32)> = children
		.into_iter()
		.map(|candidate| {
			let order = nodes
				.get(&candidate)
				.map(|node| node.order)
				.unwrap_or_default();
			(candidate, order)
		})
		.collect();
	ordered_children.sort_by_key(|(_, order_value)| *order_value);
	if let Some(parent_node) = nodes.get_mut(&parent) {
		parent_node.children = ordered_children
			.into_iter()
			.map(|(candidate, _)| candidate)
			.collect();
	}
	mark_subtree_world_dirty(&mut nodes, child);
	true
}

pub fn remove_from_parent(child: Dora3DHandle) -> bool {
	let mut nodes = registry().lock().unwrap();
	let parent = match nodes.get(&child).and_then(|node| node.parent) {
		Some(parent) => parent,
		None => return false,
	};
	remove_child_link(&mut nodes, parent, child);
	if let Some(child_node) = nodes.get_mut(&child) {
		child_node.parent = None;
	}
	mark_subtree_world_dirty(&mut nodes, child);
	true
}

pub fn remove_child(parent: Dora3DHandle, child: Dora3DHandle) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(child_node) = nodes.get(&child) else {
		return false;
	};
	if child_node.parent != Some(parent) {
		return false;
	}
	remove_child_link(&mut nodes, parent, child);
	if let Some(child_node) = nodes.get_mut(&child) {
		child_node.parent = None;
	}
	mark_subtree_world_dirty(&mut nodes, child);
	true
}

pub fn local_pose(handle: Dora3DHandle) -> Option<NodePose> {
	let nodes = registry().lock().unwrap();
	nodes.get(&handle).map(|node| NodePose {
		position: node.position,
		rotation: node.rotation,
		scale: node.scale,
	})
}

pub fn local_poses(handles: impl IntoIterator<Item = Dora3DHandle>) -> Vec<Option<NodePose>> {
	let nodes = registry().lock().unwrap();
	handles
		.into_iter()
		.map(|handle| {
			nodes.get(&handle).map(|node| NodePose {
				position: node.position,
				rotation: node.rotation,
				scale: node.scale,
			})
		})
		.collect()
}

pub fn apply_transforms_batch(updates: &[TransformUpdate]) {
	let mut nodes = registry().lock().unwrap();
	let mut pending = Vec::new();
	for &(handle, position, rotation, scale) in updates {
		let Some(node) = nodes.get_mut(&handle) else {
			continue;
		};
		let mut changed = false;
		if let Some(position) = position.filter(|&position| node.position != position) {
			node.position = position;
			changed = true;
		}
		if let Some(rotation) = rotation.filter(|&rotation| node.rotation != rotation) {
			let rotation = normalize_rotation(rotation);
			if node.rotation != rotation {
				node.rotation = rotation;
				node.euler_deg = euler_deg_from_quaternion(rotation);
				changed = true;
			}
		}
		if let Some(scale) = scale.filter(|&scale| node.scale != scale) {
			node.scale = scale;
			changed = true;
		}
		if !changed {
			continue;
		}
		node.local_dirty = true;
		if !node.world_dirty {
			node.world_dirty = true;
			pending.extend(node.children.iter().copied());
		}
	}
	// A dirty node already has dirty descendants. Each clean descendant is visited once.
	while let Some(handle) = pending.pop() {
		if let Some(node) = nodes.get_mut(&handle) {
			if !node.world_dirty {
				node.world_dirty = true;
				pending.extend(node.children.iter().copied());
			}
		}
	}
}

pub fn set_position(handle: Dora3DHandle, position: Vec3) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.position = position;
	node.local_dirty = true;
	mark_subtree_world_dirty(&mut nodes, handle);
	true
}

pub fn get_position(handle: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.position)
}

pub fn set_scale(handle: Dora3DHandle, scale: Vec3) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.scale = scale;
	node.local_dirty = true;
	mark_subtree_world_dirty(&mut nodes, handle);
	true
}

pub fn get_scale(handle: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.scale)
}

pub fn set_rotation(handle: Dora3DHandle, rotation: Quaternion) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	let rotation = normalize_rotation(rotation);
	node.rotation = rotation;
	node.euler_deg = euler_deg_from_quaternion(rotation);
	node.local_dirty = true;
	mark_subtree_world_dirty(&mut nodes, handle);
	true
}

pub fn set_euler_deg(handle: Dora3DHandle, euler_deg: Vec3) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.euler_deg = euler_deg;
	node.rotation = quaternion_from_euler_deg(euler_deg);
	node.local_dirty = true;
	mark_subtree_world_dirty(&mut nodes, handle);
	true
}

pub fn get_rotation(handle: Dora3DHandle) -> Option<Quaternion> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.rotation)
}

pub fn get_euler_deg(handle: Dora3DHandle) -> Option<Vec3> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.euler_deg)
}

pub fn set_tag(handle: Dora3DHandle, tag: &str) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.tag = tag.to_owned();
	true
}

pub fn get_tag(handle: Dora3DHandle) -> Option<String> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.tag.clone())
}

pub fn set_visible(handle: Dora3DHandle, visible: bool) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.visible = visible;
	true
}

pub fn is_visible_in_tree(mut handle: Dora3DHandle) -> bool {
	let nodes = registry().lock().unwrap();
	while let Some(node) = nodes.get(&handle) {
		if !node.visible {
			return false;
		}
		match node.parent {
			Some(parent) => handle = parent,
			None => return true,
		}
	}
	false
}

pub fn is_visible(handle: Dora3DHandle) -> bool {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.visible)
		.unwrap_or(false)
}

pub fn world_matrix(handle: Dora3DHandle) -> Option<Mat4> {
	let mut nodes = registry().lock().unwrap();
	update_world_internal(&mut nodes, handle)
}

pub fn world_position_rotation(handle: Dora3DHandle) -> Option<(Vec3, Quaternion)> {
	let mut nodes = registry().lock().unwrap();
	let world = update_world_internal(&mut nodes, handle)?;
	let (_, rotation, position) = world.to_scale_rotation_translation();
	Some((position, rotation.normalize()))
}

pub fn set_world_position_rotation(
	handle: Dora3DHandle,
	position: Vec3,
	rotation: Quaternion,
) -> bool {
	let mut nodes = registry().lock().unwrap();
	let Some(node) = nodes.get(&handle) else {
		return false;
	};
	let scale = node.scale;
	let parent = node.parent;
	let parent_world = match parent {
		Some(parent_handle) => match update_world_internal(&mut nodes, parent_handle) {
			Some(world) => world,
			None => return false,
		},
		None => Mat4::IDENTITY,
	};
	let (parent_scale, _, _) = parent_world.to_scale_rotation_translation();
	if (parent_scale - Vec3::ONE).abs().max_element() > 0.0001 {
		return false;
	}
	let world = Mat4::from_rotation_translation(rotation.normalize(), position);
	let local = parent_world.inverse() * world;
	let (_, local_rotation, local_position) = local.to_scale_rotation_translation();
	let Some(node) = nodes.get_mut(&handle) else {
		return false;
	};
	node.position = local_position;
	node.rotation = local_rotation.normalize();
	node.euler_deg = euler_deg_from_quaternion(node.rotation);
	node.scale = scale;
	node.local_dirty = true;
	mark_subtree_world_dirty(&mut nodes, handle);
	true
}

pub fn local_matrix(handle: Dora3DHandle) -> Option<Mat4> {
	let mut nodes = registry().lock().unwrap();
	let node = nodes.get_mut(&handle)?;
	if node.local_dirty {
		node.rebuild_local_matrix();
	}
	Some(node.local_matrix)
}

pub fn convert_to_world_space(handle: Dora3DHandle, point: Vec3) -> Option<Vec3> {
	world_matrix(handle).map(|matrix| matrix.transform_point3(point))
}

pub fn convert_to_node_space(handle: Dora3DHandle, point: Vec3) -> Option<Vec3> {
	world_matrix(handle).map(|matrix| matrix.inverse().transform_point3(point))
}

pub fn traverse(root: Dora3DHandle) -> Vec<Dora3DHandle> {
	let mut ordered = Vec::new();
	let mut stack = Vec::new();
	traverse_into(root, &mut ordered, &mut stack);
	ordered
}

pub fn traverse_into(
	root: Dora3DHandle,
	ordered: &mut Vec<Dora3DHandle>,
	stack: &mut Vec<Dora3DHandle>,
) {
	ordered.clear();
	stack.clear();
	stack.push(root);
	let mut nodes = registry().lock().unwrap();
	while let Some(handle) = stack.pop() {
		if !nodes.get(&handle).map(|node| node.visible).unwrap_or(false) {
			continue;
		}
		if update_world_internal(&mut nodes, handle).is_none() {
			continue;
		}
		ordered.push(handle);
		if let Some(children) = nodes.get(&handle).map(|node| node.children.as_slice()) {
			stack.extend(children.iter().rev().copied());
		}
	}
}

pub fn children(handle: Dora3DHandle) -> Vec<Dora3DHandle> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.map(|node| node.children.clone())
		.unwrap_or_default()
}

pub fn parent(handle: Dora3DHandle) -> Option<Dora3DHandle> {
	registry()
		.lock()
		.unwrap()
		.get(&handle)
		.and_then(|node| node.parent)
}

pub fn count() -> usize {
	registry().lock().unwrap().len()
}

pub fn clear_registry() {
	registry().lock().unwrap().clear();
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn batch_updates_local_trs_and_invalidates_only_affected_world_subtrees() {
		let root = create();
		let child = create();
		let leaf = create();
		let untouched = create();
		assert!(add_child(root, child, 0, None));
		assert!(add_child(child, leaf, 0, None));
		assert!(add_child(root, untouched, 0, None));
		for handle in [root, child, leaf, untouched] {
			assert_eq!(world_matrix(handle), Some(Mat4::IDENTITY));
		}
		let rotation = Quaternion::from_rotation_z(0.5);
		apply_transforms_batch(&[
			(leaf, Some(Vec3::X), None, None),
			(
				child,
				Some(Vec3::Y),
				Some(rotation * 2.0),
				Some(Vec3::splat(2.0)),
			),
			(0, Some(Vec3::ONE), None, None),
		]);
		{
			let nodes = registry().lock().unwrap();
			assert!(nodes[&child].local_dirty && nodes[&child].world_dirty);
			assert!(nodes[&leaf].local_dirty && nodes[&leaf].world_dirty);
			assert!(!nodes[&root].world_dirty && !nodes[&untouched].world_dirty);
		}
		let expected = Vec3::Y + rotation * (Vec3::X * 2.0);
		assert!(world_matrix(leaf)
			.unwrap()
			.transform_point3(Vec3::ZERO)
			.abs_diff_eq(expected, 1.0e-6));
		assert!(get_rotation(child).unwrap().abs_diff_eq(rotation, 1.0e-6));
		assert!(get_euler_deg(child)
			.unwrap()
			.abs_diff_eq(euler_deg_from_quaternion(rotation), 1.0e-6));
		apply_transforms_batch(&[
			(root, Some(Vec3::Z), None, None),
			(child, None, None, Some(Vec3::ONE)),
		]);
		assert!(world_matrix(leaf)
			.unwrap()
			.transform_point3(Vec3::ZERO)
			.abs_diff_eq(Vec3::Z + Vec3::Y + rotation * Vec3::X, 1.0e-6));
		assert_eq!(get_position(child), Some(Vec3::Y));
		for handle in [leaf, child, untouched, root] {
			assert!(destroy(handle));
		}
	}

	#[test]
	fn traverse_skips_invisible_subtrees() {
		let root = create();
		let child = create();
		let grandchild = create();
		assert!(add_child(root, child, 0, None));
		assert!(add_child(child, grandchild, 0, None));
		assert!(set_visible(child, false));
		assert_eq!(traverse(root), vec![root]);
		let mut ordered = Vec::with_capacity(3);
		let mut stack = Vec::with_capacity(3);
		traverse_into(root, &mut ordered, &mut stack);
		assert_eq!(ordered, [root]);
		assert!(set_visible(child, true));
		assert_eq!(traverse(root), vec![root, child, grandchild]);
		traverse_into(root, &mut ordered, &mut stack);
		assert_eq!(ordered, [root, child, grandchild]);
		assert!(destroy(grandchild));
		assert!(destroy(child));
		assert!(destroy(root));
	}

	#[test]
	fn reparent_preserves_local_transform_and_rebuilds_world_transform() {
		let first_parent = create();
		let second_parent = create();
		let child = create();
		assert!(set_position(first_parent, Vec3::new(10.0, 0.0, 0.0)));
		assert!(set_position(second_parent, Vec3::new(-4.0, 0.0, 0.0)));
		assert!(set_position(child, Vec3::new(2.0, 3.0, 0.0)));
		assert!(add_child(first_parent, child, 0, None));
		assert_eq!(
			world_matrix(child).unwrap().transform_point3(Vec3::ZERO),
			Vec3::new(12.0, 3.0, 0.0)
		);

		assert!(add_child(second_parent, child, 0, None));
		assert_eq!(get_position(child), Some(Vec3::new(2.0, 3.0, 0.0)));
		assert_eq!(
			world_matrix(child).unwrap().transform_point3(Vec3::ZERO),
			Vec3::new(-2.0, 3.0, 0.0)
		);
		assert_eq!(parent(child), Some(second_parent));
		assert!(remove_from_parent(child));
		assert_eq!(
			world_matrix(child).unwrap().transform_point3(Vec3::ZERO),
			Vec3::new(2.0, 3.0, 0.0)
		);

		assert!(destroy(child));
		assert!(destroy(second_parent));
		assert!(destroy(first_parent));
	}

	#[test]
	fn rejects_cycles_and_normalizes_rotation() {
		let root = create();
		let child = create();
		assert!(add_child(root, child, 0, None));
		assert!(!add_child(child, root, 0, None));
		assert_eq!(parent(root), None);
		assert_eq!(parent(child), Some(root));

		assert!(set_rotation(
			child,
			Quaternion::from_xyzw(0.0, 2.0, 0.0, 2.0)
		));
		let rotation = get_rotation(child).unwrap();
		assert!((rotation.length() - 1.0).abs() < 0.0001);
		assert!(set_rotation(
			child,
			Quaternion::from_xyzw(0.0, 0.0, 0.0, 0.0)
		));
		assert_eq!(get_rotation(child), Some(Quaternion::IDENTITY));

		assert!(destroy(child));
		assert!(destroy(root));
	}

	#[test]
	fn destroy_detaches_both_sides_without_destroying_children() {
		let parent_node = create();
		let first_child = create();
		let second_child = create();
		assert!(add_child(parent_node, first_child, 0, None));
		assert!(add_child(parent_node, second_child, 1, None));

		assert!(destroy(first_child));
		assert!(!exists(first_child));
		assert_eq!(children(parent_node), [second_child]);
		assert_eq!(parent(second_child), Some(parent_node));

		assert!(destroy(parent_node));
		assert!(!exists(parent_node));
		assert!(exists(second_child));
		assert_eq!(parent(second_child), None);
		assert_eq!(world_matrix(second_child), Some(Mat4::IDENTITY));
		assert!(destroy(second_child));
	}
}
