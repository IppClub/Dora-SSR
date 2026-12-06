/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn trail3d_type() -> i32;
	fn trail3d_set_width(slf: i64, val: f32);
	fn trail3d_get_width(slf: i64) -> f32;
	fn trail3d_set_end_width(slf: i64, val: f32);
	fn trail3d_get_end_width(slf: i64) -> f32;
	fn trail3d_set_lifetime(slf: i64, val: f32);
	fn trail3d_get_lifetime(slf: i64) -> f32;
	fn trail3d_set_min_distance(slf: i64, val: f32);
	fn trail3d_get_min_distance(slf: i64) -> f32;
	fn trail3d_set_color(slf: i64, val: i32);
	fn trail3d_get_color(slf: i64) -> i32;
	fn trail3d_set_end_color(slf: i64, val: i32);
	fn trail3d_get_end_color(slf: i64) -> i32;
	fn trail3d_set_emissive_intensity(slf: i64, val: f32);
	fn trail3d_get_emissive_intensity(slf: i64) -> f32;
	fn trail3d_set_emitting(slf: i64, val: i32);
	fn trail3d_is_emitting(slf: i64) -> i32;
	fn trail3d_set_additive(slf: i64, val: i32);
	fn trail3d_is_additive(slf: i64) -> i32;
	fn trail3d_clear(slf: i64);
	fn trail3d_add_point(slf: i64, world_pos: i64);
	fn trail3d_new(max_points: i32) -> i64;
}
use crate::dora::IObject;
use crate::dora::INode3D;
impl INode3D for Trail3D { }
/// A camera-facing ribbon sampled in world space.
pub struct Trail3D { raw: i64 }
crate::dora_object!(Trail3D);
impl Trail3D {
	pub(crate) fn type_info() -> (i32, fn(i64) -> Option<Box<dyn IObject>>) {
		(unsafe { trail3d_type() }, |raw: i64| -> Option<Box<dyn IObject>> {
			match raw {
				0 => None,
				_ => Some(Box::new(Trail3D { raw: raw }))
			}
		})
	}
	/// Sets Ribbon width at birth.
	pub fn set_width(&mut self, val: f32) {
		unsafe { trail3d_set_width(self.raw(), val) };
	}
	/// Gets Ribbon width at birth.
	pub fn get_width(&self) -> f32 {
		return unsafe { trail3d_get_width(self.raw()) };
	}
	/// Sets Ribbon width at expiry.
	pub fn set_end_width(&mut self, val: f32) {
		unsafe { trail3d_set_end_width(self.raw(), val) };
	}
	/// Gets Ribbon width at expiry.
	pub fn get_end_width(&self) -> f32 {
		return unsafe { trail3d_get_end_width(self.raw()) };
	}
	/// Sets Point lifetime in seconds.
	pub fn set_lifetime(&mut self, val: f32) {
		unsafe { trail3d_set_lifetime(self.raw(), val) };
	}
	/// Gets Point lifetime in seconds.
	pub fn get_lifetime(&self) -> f32 {
		return unsafe { trail3d_get_lifetime(self.raw()) };
	}
	/// Sets Distance between committed samples. The live head still follows the emitter.
	pub fn set_min_distance(&mut self, val: f32) {
		unsafe { trail3d_set_min_distance(self.raw(), val) };
	}
	/// Gets Distance between committed samples. The live head still follows the emitter.
	pub fn get_min_distance(&self) -> f32 {
		return unsafe { trail3d_get_min_distance(self.raw()) };
	}
	/// Sets Initial sRGB tint and opacity.
	pub fn set_color(&mut self, val: &crate::dora::Color) {
		unsafe { trail3d_set_color(self.raw(), val.to_argb() as i32) };
	}
	/// Gets Initial sRGB tint and opacity.
	pub fn get_color(&self) -> crate::dora::Color {
		return unsafe { crate::dora::Color::from(trail3d_get_color(self.raw())) };
	}
	/// Sets Final sRGB tint and opacity.
	pub fn set_end_color(&mut self, val: &crate::dora::Color) {
		unsafe { trail3d_set_end_color(self.raw(), val.to_argb() as i32) };
	}
	/// Gets Final sRGB tint and opacity.
	pub fn get_end_color(&self) -> crate::dora::Color {
		return unsafe { crate::dora::Color::from(trail3d_get_end_color(self.raw())) };
	}
	/// Sets Linear radiance multiplier.
	pub fn set_emissive_intensity(&mut self, val: f32) {
		unsafe { trail3d_set_emissive_intensity(self.raw(), val) };
	}
	/// Gets Linear radiance multiplier.
	pub fn get_emissive_intensity(&self) -> f32 {
		return unsafe { trail3d_get_emissive_intensity(self.raw()) };
	}
	/// Sets Whether to sample the node automatically.
	pub fn set_emitting(&mut self, val: bool) {
		unsafe { trail3d_set_emitting(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Whether to sample the node automatically.
	pub fn is_emitting(&self) -> bool {
		return unsafe { trail3d_is_emitting(self.raw()) != 0 };
	}
	/// Sets Use additive instead of alpha blending.
	pub fn set_additive(&mut self, val: bool) {
		unsafe { trail3d_set_additive(self.raw(), if val { 1 } else { 0 }) };
	}
	/// Gets Use additive instead of alpha blending.
	pub fn is_additive(&self) -> bool {
		return unsafe { trail3d_is_additive(self.raw()) != 0 };
	}
	pub fn clear(&mut self) {
		unsafe { trail3d_clear(self.raw()); }
	}
	pub fn add_point(&mut self, world_pos: &crate::dora::Vec3) {
		unsafe { trail3d_add_point(self.raw(), world_pos.raw()); }
	}
	/// Creates an emitter with fixed capacity. The native default is 64.
	pub fn new(max_points: i32) -> Trail3D {
		unsafe { return Trail3D { raw: trail3d_new(max_points) }; }
	}
}