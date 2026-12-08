use super::node3d;
use super::skinning::shortest_slerp;
use super::types::{Mat4, Quaternion, Vec3};
use super::Dora3DHandle;

#[derive(Debug, Clone)]
pub(super) struct LookAt {
	pub bone: Dora3DHandle,
	pub target: Vec3,
	pub axis: Vec3,
	pub weight: f32,
	pub max_angle: f32,
}

#[derive(Debug, Clone)]
pub(super) struct TwoBoneIk {
	pub chain: [Dora3DHandle; 3],
	pub target: Vec3,
	pub pole: Vec3,
	pub weight: f32,
}

#[derive(Debug, Clone)]
pub(super) struct SpringBone {
	pub bone: Dora3DHandle,
	pub tail: Option<Dora3DHandle>,
	pub stiffness: f32,
	pub damping: f32,
	pub gravity: Vec3,
	pub radius: f32,
	pub particle: Option<(Vec3, Vec3)>,
}

#[derive(Debug, Clone)]
pub(super) struct SpringCollider {
	pub bone: Dora3DHandle,
	pub offset: Vec3,
	pub radius: f32,
}

#[derive(Debug, Clone, Default)]
pub(super) struct Modifiers {
	pub look_ats: Vec<LookAt>,
	pub iks: Vec<TwoBoneIk>,
	pub springs: Vec<SpringBone>,
	pub colliders: Vec<SpringCollider>,
}

impl Modifiers {
	pub fn is_active(&self) -> bool {
		!self.look_ats.is_empty() || !self.iks.is_empty() || !self.springs.is_empty()
	}

	pub fn apply(&mut self, delta: f64) {
		for look in &self.look_ats {
			if let Some(world) = node3d::world_matrix(look.bone) {
				aim(
					look.bone,
					world.transform_vector3(look.axis),
					look.target - world.w_axis.truncate(),
					look.weight,
					look.max_angle,
				);
			}
		}
		for ik in &self.iks {
			solve_ik(ik);
		}
		for spring in &mut self.springs {
			spring.simulate(delta, &self.colliders);
		}
	}
}

fn aim(bone: Dora3DHandle, from_world: Vec3, to_world: Vec3, weight: f32, max_angle: f32) {
	if weight <= 0.0 {
		return;
	}
	let parent = node3d::parent(bone)
		.and_then(node3d::world_matrix)
		.unwrap_or(Mat4::IDENTITY);
	let det = parent.determinant();
	if !det.is_finite() || det.abs() <= f32::MIN_POSITIVE {
		return;
	}
	let inverse = parent.inverse();
	let Some(from) = inverse.transform_vector3(from_world).try_normalize() else {
		return;
	};
	let Some(to) = inverse.transform_vector3(to_world).try_normalize() else {
		return;
	};
	let correction = Quaternion::from_rotation_arc(from, to);
	let angle = from.dot(to).clamp(-1.0, 1.0).acos();
	if angle <= 1e-6 {
		return;
	}
	if let Some(local) = node3d::local_poses([bone])[0] {
		let correction = shortest_slerp(
			Quaternion::IDENTITY,
			correction,
			weight * (max_angle / angle).min(1.0),
		);
		node3d::set_rotation(bone, correction * local.rotation);
	}
}

fn position(bone: Dora3DHandle) -> Option<Vec3> {
	Some(node3d::world_matrix(bone)?.w_axis.truncate())
}

fn solve_ik(ik: &TwoBoneIk) {
	let [root, mid, end] = ik.chain;
	let (Some(a), Some(b), Some(c)) = (position(root), position(mid), position(end)) else {
		return;
	};
	// Remove the ancestor's affine transform before solving lengths and the
	// pole plane. A non-uniform model scale otherwise skews the triangle.
	let space = node3d::parent(root)
		.and_then(node3d::world_matrix)
		.unwrap_or(Mat4::IDENTITY);
	let det = space.determinant();
	if !det.is_finite() || det.abs() <= f32::MIN_POSITIVE {
		return;
	}
	let inverse = space.inverse();
	let [a, b, c] = [a, b, c].map(|p| inverse.transform_point3(p));
	let target = inverse.transform_point3(ik.target);
	let pole = inverse.transform_point3(ik.pole);
	let l1 = a.distance(b);
	let l2 = b.distance(c);
	if l1.min(l2) <= 1e-6 {
		return;
	}
	let offset = target - a;
	let direction = offset
		.try_normalize()
		.or_else(|| (c - a).try_normalize())
		.unwrap_or(Vec3::X);
	let min = (l1 - l2).abs() + l1.min(l2) * 0.001;
	let max = (0.999 * (l1 + l2)).max(min);
	let distance = offset.length().clamp(min, max);
	let project = |v: Vec3| (v - direction * v.dot(direction)).try_normalize();
	let side = project(pole - a)
		.or_else(|| project(b - a))
		.unwrap_or_else(|| direction.any_orthonormal_vector());
	let along = (l1 * l1 - l2 * l2 + distance * distance) / (2.0 * distance);
	let height = (l1 * l1 - along * along).max(0.0).sqrt();
	let bend = a + direction * along + side * height;
	aim(
		root,
		space.transform_vector3(b - a),
		space.transform_vector3(bend - a),
		ik.weight,
		std::f32::consts::PI,
	);
	if let (Some(b), Some(c)) = (position(mid), position(end)) {
		aim(
			mid,
			c - b,
			space.transform_point3(a + direction * distance) - b,
			ik.weight,
			std::f32::consts::PI,
		);
	}
}

impl SpringBone {
	fn simulate(&mut self, delta: f64, colliders: &[SpringCollider]) {
		let Some(world) = node3d::world_matrix(self.bone) else {
			return;
		};
		let origin = world.w_axis.truncate();
		let rest = self
			.tail
			.and_then(position)
			.unwrap_or_else(|| world.transform_point3(Vec3::Y * 0.2));
		let length = rest.distance(origin);
		if length <= 1e-6 {
			return;
		}
		let (mut tail, mut velocity) = self.particle.unwrap_or((rest, Vec3::ZERO));
		// Bounded substeps keep large frame deltas and stiff springs stable.
		let dt = delta.clamp(0.0, 0.1) as f32;
		let steps = (dt * 120.0).ceil().max(1.0);
		let h = dt / steps;
		for _ in 0..steps as usize {
			let old = tail;
			if h > 0.0 {
				// Verlet displacement with time-normalized damping. Velocity is
				// retained across substep size changes rather than retaining dt.
				let retain = self.damping.powf(h * 60.0);
				// Scale gravity by bone length so equilibrium angular droop is
				// independent of rig scale (matching Godot's SpringBoneSimulator3D).
				let acceleration = (rest - tail) * self.stiffness + self.gravity * length;
				tail += velocity * (retain * h) + acceleration * (h * h);
			}
			let direction = (tail - origin)
				.try_normalize()
				.unwrap_or((rest - origin) / length);
			tail = origin + direction * length;
			for collider in colliders {
				if let Some(world) = node3d::world_matrix(collider.bone) {
					tail = push_out(
						origin,
						tail,
						length,
						world.transform_point3(collider.offset),
						self.radius + collider.radius,
					);
				}
			}
			if h > 0.0 {
				velocity = (tail - old) / h;
			}
		}
		self.particle = Some((tail, velocity));
		aim(
			self.bone,
			rest - origin,
			tail - origin,
			1.0,
			std::f32::consts::PI,
		);
	}
}

fn push_out(origin: Vec3, tail: Vec3, length: f32, center: Vec3, radius: f32) -> Vec3 {
	if tail.distance_squared(center) >= radius * radius {
		return tail;
	}
	let toward = center - origin;
	let distance = toward.length();
	if distance <= 1e-6 {
		return tail;
	}
	let axis = toward / distance;
	let direction = (tail - origin) / length;
	// Intersection of the length sphere and collider sphere. Moving along
	// this circle satisfies both constraints instead of shortening the bone.
	let cosine = ((length * length + distance * distance - radius * radius)
		/ (2.0 * length * distance))
		.clamp(-1.0, 1.0);
	let tangent = (direction - axis * direction.dot(axis))
		.try_normalize()
		.unwrap_or_else(|| axis.any_orthonormal_vector());
	origin + (axis * cosine + tangent * (1.0 - cosine * cosine).sqrt()) * length
}
