/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn particle3d_type() -> i32;
	fn particle3d_get_orb() -> i32;
	fn particle3d_get_streak() -> i32;
	fn particle3d_get_ring() -> i32;
	fn particle3d_set_emitting(slf: i64, val: i32);
	fn particle3d_is_emitting(slf: i64) -> i32;
	fn particle3d_set_rate(slf: i64, val: f32);
	fn particle3d_get_rate(slf: i64) -> f32;
	fn particle3d_set_lifetime(slf: i64, val: f32);
	fn particle3d_get_lifetime(slf: i64) -> f32;
	fn particle3d_set_lifetime_variance(slf: i64, val: f32);
	fn particle3d_get_lifetime_variance(slf: i64) -> f32;
	fn particle3d_set_start_size(slf: i64, val: f32);
	fn particle3d_get_start_size(slf: i64) -> f32;
	fn particle3d_set_end_size(slf: i64, val: f32);
	fn particle3d_get_end_size(slf: i64) -> f32;
	fn particle3d_set_streak_length(slf: i64, val: f32);
	fn particle3d_get_streak_length(slf: i64) -> f32;
	fn particle3d_set_shape(slf: i64, val: i32);
	fn particle3d_get_shape(slf: i64) -> i32;
	fn particle3d_set_start_color(slf: i64, val: i32);
	fn particle3d_get_start_color(slf: i64) -> i32;
	fn particle3d_set_end_color(slf: i64, val: i32);
	fn particle3d_get_end_color(slf: i64) -> i32;
	fn particle3d_set_emissive_intensity(slf: i64, val: f32);
	fn particle3d_get_emissive_intensity(slf: i64) -> f32;
	fn particle3d_set_additive(slf: i64, val: i32);
	fn particle3d_is_additive(slf: i64) -> i32;
	fn particle3d_set_world_space(slf: i64, val: i32);
	fn particle3d_is_world_space(slf: i64) -> i32;
	fn particle3d_set_gravity(slf: i64, val: i64);
	fn particle3d_get_gravity(slf: i64) -> i64;
	fn particle3d_set_velocity(slf: i64, val: i64);
	fn particle3d_get_velocity(slf: i64) -> i64;
	fn particle3d_set_velocity_variance(slf: i64, val: i64);
	fn particle3d_get_velocity_variance(slf: i64) -> i64;
	fn particle3d_set_spawn_box(slf: i64, val: i64);
	fn particle3d_get_spawn_box(slf: i64) -> i64;
	fn particle3d_clear(slf: i64);
	fn particle3d_emit(slf: i64, count: i32);
	fn particle3d_emit_at(slf: i64, world_pos: i64, count: i32);
	fn particle3d_new(max_particles: i32) -> i64;
}
use crate::dora::IObject;
use crate::dora::INode3D;
impl INode3D for Particle3D { }
/// A batched 3D emitter with orb, streak and ring shapes.
pub struct Particle3D { raw: i64 }
crate::dora_object!(Particle3D);
impl Particle3D {
	pub(crate) fn type_info() -> (i32, fn(i64) -> Option<Box<dyn IObject>>) {
		(unsafe { particle3d_type() }, |raw: i64| -> Option<Box<dyn IObject>> {
			match raw {
				0 => None,
				_ => Some(Box::new(Particle3D { raw: raw }))
			}
		})
	}
	pub fn get_orb() -> i32 {
		return unsafe { particle3d_get_orb() };
	}
	pub fn get_streak() -> i32 {
		return unsafe { particle3d_get_streak() };
	}
	pub fn get_ring() -> i32 {
		return unsafe { particle3d_get_ring() };
	}
	/// Sets Enable continuous emission. Manual bursts work regardless.
	pub fn set_emitting(&mut self, val: bool) {
		unsafe { particle3d_set_emitting(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Enable continuous emission. Manual bursts work regardless.
	pub fn is_emitting(&self) -> bool {
		return unsafe { particle3d_is_emitting(self.raw()) != 0 };
	}
	/// Sets Particles emitted per second.
	pub fn set_rate(&mut self, val: f32) {
		unsafe { particle3d_set_rate(self.raw(), val) };
	}
	/// Gets Particles emitted per second.
	pub fn get_rate(&self) -> f32 {
		return unsafe { particle3d_get_rate(self.raw()) };
	}
	/// Sets Base lifetime in seconds for new particles.
	pub fn set_lifetime(&mut self, val: f32) {
		unsafe { particle3d_set_lifetime(self.raw(), val) };
	}
	/// Gets Base lifetime in seconds for new particles.
	pub fn get_lifetime(&self) -> f32 {
		return unsafe { particle3d_get_lifetime(self.raw()) };
	}
	/// Sets Maximum random lifetime offset in either direction.
	pub fn set_lifetime_variance(&mut self, val: f32) {
		unsafe { particle3d_set_lifetime_variance(self.raw(), val) };
	}
	/// Gets Maximum random lifetime offset in either direction.
	pub fn get_lifetime_variance(&self) -> f32 {
		return unsafe { particle3d_get_lifetime_variance(self.raw()) };
	}
	/// Sets Particle width or diameter at birth.
	pub fn set_start_size(&mut self, val: f32) {
		unsafe { particle3d_set_start_size(self.raw(), val) };
	}
	/// Gets Particle width or diameter at birth.
	pub fn get_start_size(&self) -> f32 {
		return unsafe { particle3d_get_start_size(self.raw()) };
	}
	/// Sets Particle width or diameter at expiry.
	pub fn set_end_size(&mut self, val: f32) {
		unsafe { particle3d_set_end_size(self.raw(), val) };
	}
	/// Gets Particle width or diameter at expiry.
	pub fn get_end_size(&self) -> f32 {
		return unsafe { particle3d_get_end_size(self.raw()) };
	}
	/// Sets Base length multiplier for velocity-aligned streaks.
	pub fn set_streak_length(&mut self, val: f32) {
		unsafe { particle3d_set_streak_length(self.raw(), val) };
	}
	/// Gets Base length multiplier for velocity-aligned streaks.
	pub fn get_streak_length(&self) -> f32 {
		return unsafe { particle3d_get_streak_length(self.raw()) };
	}
	/// Sets One of Orb, Streak, or Ring.
	pub fn set_shape(&mut self, val: i32) {
		unsafe { particle3d_set_shape(self.raw(), val) };
	}
	/// Gets One of Orb, Streak, or Ring.
	pub fn get_shape(&self) -> i32 {
		return unsafe { particle3d_get_shape(self.raw()) };
	}
	/// Sets Initial sRGB tint and opacity.
	pub fn set_start_color(&mut self, val: &crate::dora::Color) {
		unsafe { particle3d_set_start_color(self.raw(), val.to_argb() as i32) };
	}
	/// Gets Initial sRGB tint and opacity.
	pub fn get_start_color(&self) -> crate::dora::Color {
		return unsafe { crate::dora::Color::from(particle3d_get_start_color(self.raw())) };
	}
	/// Sets Final sRGB tint and opacity.
	pub fn set_end_color(&mut self, val: &crate::dora::Color) {
		unsafe { particle3d_set_end_color(self.raw(), val.to_argb() as i32) };
	}
	/// Gets Final sRGB tint and opacity.
	pub fn get_end_color(&self) -> crate::dora::Color {
		return unsafe { crate::dora::Color::from(particle3d_get_end_color(self.raw())) };
	}
	/// Sets Linear radiance multiplier.
	pub fn set_emissive_intensity(&mut self, val: f32) {
		unsafe { particle3d_set_emissive_intensity(self.raw(), val) };
	}
	/// Gets Linear radiance multiplier.
	pub fn get_emissive_intensity(&self) -> f32 {
		return unsafe { particle3d_get_emissive_intensity(self.raw()) };
	}
	/// Sets Use additive instead of alpha blending.
	pub fn set_additive(&mut self, val: bool) {
		unsafe { particle3d_set_additive(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Use additive instead of alpha blending.
	pub fn is_additive(&self) -> bool {
		return unsafe { particle3d_is_additive(self.raw()) != 0 };
	}
	/// Sets Keep particles in world space rather than carrying them with the emitter. Changing this clears the pool.
	pub fn set_world_space(&mut self, val: bool) {
		unsafe { particle3d_set_world_space(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Keep particles in world space rather than carrying them with the emitter. Changing this clears the pool.
	pub fn is_world_space(&self) -> bool {
		return unsafe { particle3d_is_world_space(self.raw()) != 0 };
	}
	/// Sets Acceleration in simulation space.
	pub fn set_gravity(&mut self, val: &crate::dora::Vec3) {
		unsafe { particle3d_set_gravity(self.raw(), val.raw()) };
	}
	/// Gets Acceleration in simulation space.
	pub fn get_gravity(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(particle3d_get_gravity(self.raw())) };
	}
	/// Sets Initial velocity in emitter-local coordinates.
	pub fn set_velocity(&mut self, val: &crate::dora::Vec3) {
		unsafe { particle3d_set_velocity(self.raw(), val.raw()) };
	}
	/// Gets Initial velocity in emitter-local coordinates.
	pub fn get_velocity(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(particle3d_get_velocity(self.raw())) };
	}
	/// Sets Maximum random velocity offset per emitter-local axis.
	pub fn set_velocity_variance(&mut self, val: &crate::dora::Vec3) {
		unsafe { particle3d_set_velocity_variance(self.raw(), val.raw()) };
	}
	/// Gets Maximum random velocity offset per emitter-local axis.
	pub fn get_velocity_variance(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(particle3d_get_velocity_variance(self.raw())) };
	}
	/// Sets Full dimensions of the emitter-local spawn box.
	pub fn set_spawn_box(&mut self, val: &crate::dora::Vec3) {
		unsafe { particle3d_set_spawn_box(self.raw(), val.raw()) };
	}
	/// Gets Full dimensions of the emitter-local spawn box.
	pub fn get_spawn_box(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(particle3d_get_spawn_box(self.raw())) };
	}
	pub fn clear(&mut self) {
		unsafe { particle3d_clear(self.raw()); }
	}
	pub fn emit(&mut self, count: i32) {
		unsafe { particle3d_emit(self.raw(), count); }
	}
	pub fn emit_at(&mut self, world_pos: &crate::dora::Vec3, count: i32) {
		unsafe { particle3d_emit_at(self.raw(), world_pos.raw(), count); }
	}
	/// Creates an emitter with fixed capacity. The native default is 256.
	pub fn new(max_particles: i32) -> Particle3D {
		unsafe { return Particle3D { raw: particle3d_new(max_particles) }; }
	}
}