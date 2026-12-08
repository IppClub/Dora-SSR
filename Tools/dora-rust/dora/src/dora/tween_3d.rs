/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn tween3d_type() -> i32;
	fn tween3d_set_speed(slf: i64, val: f32);
	fn tween3d_get_speed(slf: i64) -> f32;
	fn tween3d_is_running(slf: i64) -> i32;
	fn tween3d_is_paused(slf: i64) -> i32;
	fn tween3d_delay(slf: i64, seconds: f32) -> i64;
	fn tween3d_to_position(slf: i64, target: i64, end_pos: i64, duration: f32, easing: i32) -> i64;
	fn tween3d_to_angles(slf: i64, target: i64, end_angles: i64, duration: f32, easing: i32) -> i64;
	fn tween3d_to_scale(slf: i64, target: i64, end_scale: i64, duration: f32, easing: i32) -> i64;
	fn tween3d_to_camera_look_at(slf: i64, camera: i64, end_pos: i64, end_target: i64, duration: f32, easing: i32) -> i64;
	fn tween3d_to_base_color(slf: i64, material: i64, end_color: i32, duration: f32, easing: i32) -> i64;
	fn tween3d_to_emissive(slf: i64, material: i64, end_color: i32, end_intensity: f32, duration: f32, easing: i32) -> i64;
	fn tween3d_to_morph_weight(slf: i64, model: i64, target_name: i64, end_weight: f32, duration: f32, easing: i32) -> i64;
	fn tween3d_to_number(slf: i64, start: f32, stop: f32, duration: f32, func0: i32, stack0: i64, easing: i32) -> i64;
	fn tween3d_call(slf: i64, func0: i32) -> i64;
	fn tween3d_parallel(slf: i64) -> i64;
	fn tween3d_chain(slf: i64) -> i64;
	fn tween3d_set_loops(slf: i64, count: i32) -> i64;
	fn tween3d_pause(slf: i64);
	fn tween3d_resume(slf: i64);
	fn tween3d_kill(slf: i64);
	fn tween3d_on_finished(slf: i64, func0: i32);
	fn tween3d_new() -> i64;
}
use crate::dora::IObject;
/// A composable sequence of scheduled 3D tweens and callbacks.
pub struct Tween3D { raw: i64 }
crate::dora_object!(Tween3D);
impl Tween3D {
	pub(crate) fn type_info() -> (i32, fn(i64) -> Option<Box<dyn IObject>>) {
		(unsafe { tween3d_type() }, |raw: i64| -> Option<Box<dyn IObject>> {
			match raw {
				0 => None,
				_ => Some(Box::new(Tween3D { raw: raw }))
			}
		})
	}
	/// Sets Playback speed, clamped to a nonnegative value.
	pub fn set_speed(&mut self, val: f32) {
		unsafe { tween3d_set_speed(self.raw(), val) };
	}
	/// Gets Playback speed, clamped to a nonnegative value.
	pub fn get_speed(&self) -> f32 {
		return unsafe { tween3d_get_speed(self.raw()) };
	}
	/// Gets Whether this tween is still scheduled.
	pub fn is_running(&self) -> bool {
		return unsafe { tween3d_is_running(self.raw()) != 0 };
	}
	/// Gets Whether this tween is paused.
	pub fn is_paused(&self) -> bool {
		return unsafe { tween3d_is_paused(self.raw()) != 0 };
	}
	/// Waits for the given time in seconds.
	pub fn delay(&mut self, seconds: f32) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_delay(self.raw(), seconds)).unwrap(); }
	}
	/// Tweens a node's local position.
	pub fn to_position(&mut self, target: &dyn crate::dora::INode3D, end_pos: &crate::dora::Vec3, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_position(self.raw(), target.raw(), end_pos.raw(), duration, easing as i32)).unwrap(); }
	}
	/// Tweens local Euler angles in degrees along the shortest arc on each axis.
	pub fn to_angles(&mut self, target: &dyn crate::dora::INode3D, end_angles: &crate::dora::Vec3, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_angles(self.raw(), target.raw(), end_angles.raw(), duration, easing as i32)).unwrap(); }
	}
	/// Tweens a node's local scale.
	pub fn to_scale(&mut self, target: &dyn crate::dora::INode3D, end_scale: &crate::dora::Vec3, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_scale(self.raw(), target.raw(), end_scale.raw(), duration, easing as i32)).unwrap(); }
	}
	/// Tweens a camera's eye and look-at target, preserving its up vector.
	pub fn to_camera_look_at(&mut self, camera: &crate::dora::Camera3D, end_pos: &crate::dora::Vec3, end_target: &crate::dora::Vec3, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_camera_look_at(self.raw(), camera.raw(), end_pos.raw(), end_target.raw(), duration, easing as i32)).unwrap(); }
	}
	/// Tweens a material's RGBA base color.
	pub fn to_base_color(&mut self, material: &crate::dora::Material3D, end_color: &crate::dora::Color, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_base_color(self.raw(), material.raw(), end_color.to_argb() as i32, duration, easing as i32)).unwrap(); }
	}
	/// Tweens a material's emissive color and intensity.
	pub fn to_emissive(&mut self, material: &crate::dora::Material3D, end_color: &crate::dora::Color3, end_intensity: f32, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_emissive(self.raw(), material.raw(), end_color.to_rgb() as i32, end_intensity, duration, easing as i32)).unwrap(); }
	}
	/// Tweens the weight of a named morph target.
	pub fn to_morph_weight(&mut self, model: &crate::dora::Model3D, target_name: &str, end_weight: f32, duration: f32, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_to_morph_weight(self.raw(), model.raw(), crate::dora::from_string(target_name), end_weight, duration, easing as i32)).unwrap(); }
	}
	/// Calls an updater with an eased value from start to stop.
	pub fn to_number(&mut self, start: f32, stop: f32, duration: f32, mut updater: Box<dyn FnMut(f32)>, easing: crate::dora::EaseType) -> crate::dora::Tween3D {
		let mut stack0 = crate::dora::CallStack::new();
		let stack_raw0 = stack0.raw();
		let func_id0 = crate::dora::push_function(Box::new(move || {
			updater(stack0.pop_f32().unwrap())
		}));
		unsafe { return crate::dora::Tween3D::from(tween3d_to_number(self.raw(), start, stop, duration, func_id0, stack_raw0, easing as i32)).unwrap(); }
	}
	/// Calls a function once when this step begins.
	pub fn call(&mut self, mut callback: Box<dyn FnMut()>) -> crate::dora::Tween3D {
		let func_id0 = crate::dora::push_function(Box::new(move || {
			callback()
		}));
		unsafe { return crate::dora::Tween3D::from(tween3d_call(self.raw(), func_id0)).unwrap(); }
	}
	/// Adds subsequent steps to the current group until chain is called.
	pub fn parallel(&mut self) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_parallel(self.raw())).unwrap(); }
	}
	/// Starts a new group with the next step and restores sequential appending.
	pub fn chain(&mut self) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_chain(self.raw())).unwrap(); }
	}
	/// Sets extra repeats. Zero plays once and negative repeats forever.
	pub fn set_loops(&mut self, count: i32) -> crate::dora::Tween3D {
		unsafe { return crate::dora::Tween3D::from(tween3d_set_loops(self.raw(), count)).unwrap(); }
	}
	/// Pauses this tween.
	pub fn pause(&mut self) {
		unsafe { tween3d_pause(self.raw()); }
	}
	/// Resumes this tween.
	pub fn resume(&mut self) {
		unsafe { tween3d_resume(self.raw()); }
	}
	/// Stops and releases this tween without firing finish handlers.
	pub fn kill(&mut self) {
		unsafe { tween3d_kill(self.raw()); }
	}
	/// Adds a handler to run after natural completion.
	pub fn on_finished(&mut self, mut handler: Box<dyn FnMut()>) {
		let func_id0 = crate::dora::push_function(Box::new(move || {
			handler()
		}));
		unsafe { tween3d_on_finished(self.raw(), func_id0); }
	}
	/// Creates a tween scheduled on the Director's scheduler.
	pub fn new() -> Tween3D {
		unsafe { return Tween3D { raw: tween3d_new() }; }
	}
}