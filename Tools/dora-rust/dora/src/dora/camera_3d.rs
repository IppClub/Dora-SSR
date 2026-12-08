/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn camera3d_type() -> i32;
	fn camera3d_set_position(slf: i64, val: i64);
	fn camera3d_get_position(slf: i64) -> i64;
	fn camera3d_set_target(slf: i64, val: i64);
	fn camera3d_get_target(slf: i64) -> i64;
	fn camera3d_set_up(slf: i64, val: i64);
	fn camera3d_get_up(slf: i64) -> i64;
	fn camera3d_look_at(slf: i64, position: i64, target: i64, up: i64);
	fn camera3d_new(name: i64) -> i64;
}
use crate::dora::IObject;
use crate::dora::ICamera;
impl ICamera for Camera3D { }
/// A perspective camera with an editable eye and look-at target.
pub struct Camera3D { raw: i64 }
crate::dora_object!(Camera3D);
impl Camera3D {
	pub(crate) fn type_info() -> (i32, fn(i64) -> Option<Box<dyn IObject>>) {
		(unsafe { camera3d_type() }, |raw: i64| -> Option<Box<dyn IObject>> {
			match raw {
				0 => None,
				_ => Some(Box::new(Camera3D { raw: raw }))
			}
		})
	}
	/// Sets The camera eye position.
	pub fn set_position(&mut self, val: &crate::dora::Vec3) {
		unsafe { camera3d_set_position(self.raw(), val.raw()) };
	}
	/// Gets The camera eye position.
	pub fn get_position(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(camera3d_get_position(self.raw())) };
	}
	/// Sets The world-space look-at target.
	pub fn set_target(&mut self, val: &crate::dora::Vec3) {
		unsafe { camera3d_set_target(self.raw(), val.raw()) };
	}
	/// Gets The world-space look-at target.
	pub fn get_target(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(camera3d_get_target(self.raw())) };
	}
	/// Sets The camera up direction.
	pub fn set_up(&mut self, val: &crate::dora::Vec3) {
		unsafe { camera3d_set_up(self.raw(), val.raw()) };
	}
	/// Gets The camera up direction.
	pub fn get_up(&self) -> crate::dora::Vec3 {
		return unsafe { crate::dora::Vec3::from(camera3d_get_up(self.raw())) };
	}
	/// Sets the eye, look-at target and up direction together.
	pub fn look_at(&mut self, position: &crate::dora::Vec3, target: &crate::dora::Vec3, up: &crate::dora::Vec3) {
		unsafe { camera3d_look_at(self.raw(), position.raw(), target.raw(), up.raw()); }
	}
	/// Creates a 3D camera.
	pub fn new(name: &str) -> Camera3D {
		unsafe { return Camera3D { raw: camera3d_new(crate::dora::from_string(name)) }; }
	}
}