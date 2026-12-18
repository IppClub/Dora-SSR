/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn mouse_is_connected() -> i32;
	fn mouse_get_position() -> i64;
	fn mouse_get_delta() -> i64;
	fn mouse_is_relative_mode() -> i32;
	fn mouse_set_relative_mode(enabled: i32);
	fn mouse_is_left_button_pressed() -> i32;
	fn mouse_is_right_button_pressed() -> i32;
	fn mouse_is_middle_button_pressed() -> i32;
	fn mouse_get_wheel() -> i64;
}
/// An interface for handling mouse inputs.
pub struct Mouse { }
impl Mouse {
	pub fn is_connected() -> bool {
		unsafe { return mouse_is_connected() != 0; }
	}
	/// The position of the mouse in the visible window.
	/// You can use `Mouse::get_position() * App::get_device_pixel_ratio()` to get the coordinate in the game world.
	/// Then use `node.convertToNodeSpace()` to convert the world coordinate to the local coordinate of the node.
	///
	/// # Example
	///
	/// ```
	/// let worldPos = Mouse::get_position() * App::get_device_pixel_ratio();
	/// let nodePos = node.convert_to_node_space(&worldPos);
	/// ```
	pub fn get_position() -> crate::dora::Vec2 {
		unsafe { return crate::dora::Vec2::from(mouse_get_position()); }
	}
	/// The accumulated mouse movement since the previous frame.
	pub fn get_delta() -> crate::dora::Vec2 {
		unsafe { return crate::dora::Vec2::from(mouse_get_delta()); }
	}
	/// Whether relative mouse mode is enabled. Relative mode hides and captures the cursor.
	pub fn is_relative_mode() -> bool {
		unsafe { return mouse_is_relative_mode() != 0; }
	}
	pub fn set_relative_mode(enabled: bool) {
		unsafe { mouse_set_relative_mode(if enabled { 1 } else { 0 }); }
	}
	/// Whether the left mouse button is currently being pressed.
	pub fn is_left_button_pressed() -> bool {
		unsafe { return mouse_is_left_button_pressed() != 0; }
	}
	/// Whether the right mouse button is currently being pressed.
	pub fn is_right_button_pressed() -> bool {
		unsafe { return mouse_is_right_button_pressed() != 0; }
	}
	/// Whether the middle mouse button is currently being pressed.
	pub fn is_middle_button_pressed() -> bool {
		unsafe { return mouse_is_middle_button_pressed() != 0; }
	}
	/// Gets the mouse wheel value.
	pub fn get_wheel() -> crate::dora::Vec2 {
		unsafe { return crate::dora::Vec2::from(mouse_get_wheel()); }
	}
}