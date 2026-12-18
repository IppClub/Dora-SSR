/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
	fn application_get_system_theme() -> i64;
	fn application_get_device_form_factor() -> i64;
	fn application_get_frame() -> i32;
	fn application_get_buffer_size() -> i64;
	fn application_get_visual_size() -> i64;
	fn application_get_safe_area() -> i64;
	fn application_get_device_pixel_ratio() -> f32;
	fn application_is_reduced_motion() -> i32;
	fn application_get_platform() -> i64;
	fn application_get_version() -> i64;
	fn application_get_deps() -> i64;
	fn application_get_delta_time() -> f64;
	fn application_get_elapsed_time() -> f64;
	fn application_get_total_time() -> f64;
	fn application_get_running_time() -> f64;
	fn application_get_rand() -> i64;
	fn application_get_max_fps() -> i32;
	fn application_is_debugging() -> i32;
	fn application_set_locale(val: i64);
	fn application_get_locale() -> i64;
	fn application_set_theme_color(val: i32);
	fn application_get_theme_color() -> i32;
	fn application_set_seed(val: i32);
	fn application_get_seed() -> i32;
	fn application_set_target_fps(val: i32);
	fn application_get_target_fps() -> i32;
	fn application_set_win_size(val: i64);
	fn application_get_win_size() -> i64;
	fn application_set_win_position(val: i64);
	fn application_get_win_position() -> i64;
	fn application_set_fps_limited(val: i32);
	fn application_is_fps_limited() -> i32;
	fn application_set_idled(val: i32);
	fn application_is_idled() -> i32;
	fn application_set_full_screen(val: i32);
	fn application_is_full_screen() -> i32;
	fn application_set_always_on_top(val: i32);
	fn application_is_always_on_top() -> i32;
	fn application_vibrate(seconds: f64);
	fn application_set_clipboard_text(text: i64);
	fn application_get_clipboard_text() -> i64;
	fn application_save_screenshot(filename: i64) -> i64;
	fn application_shutdown();
}
/// A struct representing an application.
pub struct App { }
impl App {
	pub fn get_system_theme() -> String {
		return unsafe { crate::dora::to_string(application_get_system_theme()) };
	}
	pub fn get_device_form_factor() -> String {
		return unsafe { crate::dora::to_string(application_get_device_form_factor()) };
	}
	/// Gets the current passed frame number.
	pub fn get_frame() -> i32 {
		return unsafe { application_get_frame() };
	}
	/// Gets the size of the main frame buffer texture used for rendering.
	pub fn get_buffer_size() -> crate::dora::Size {
		return unsafe { crate::dora::Size::from(application_get_buffer_size()) };
	}
	/// Gets the logic visual size of the screen.
	/// The visual size only changes when application window size changes.
	/// And it won't be affacted by the view buffer scaling factor.
	pub fn get_visual_size() -> crate::dora::Size {
		return unsafe { crate::dora::Size::from(application_get_visual_size()) };
	}
	/// Gets the safe area in visual coordinates, excluding display cutouts and system gesture regions.
	pub fn get_safe_area() -> crate::dora::Rect {
		return unsafe { crate::dora::Rect::from(application_get_safe_area()) };
	}
	/// Gets the ratio of the pixel density displayed by the device
	/// Can be calculated as the size of the rendering buffer divided by the size of the application window.
	pub fn get_device_pixel_ratio() -> f32 {
		return unsafe { application_get_device_pixel_ratio() };
	}
	/// Gets whether the operating system requests reduced motion.
	pub fn is_reduced_motion() -> bool {
		return unsafe { application_is_reduced_motion() != 0 };
	}
	/// Gets the platform the game engine is running on.
	pub fn get_platform() -> String {
		return unsafe { crate::dora::to_string(application_get_platform()) };
	}
	/// Gets the version string of the game engine.
	/// Should be in format of "v0.0.0".
	pub fn get_version() -> String {
		return unsafe { crate::dora::to_string(application_get_version()) };
	}
	/// Gets the dependencies of the game engine.
	pub fn get_deps() -> String {
		return unsafe { crate::dora::to_string(application_get_deps()) };
	}
	/// Gets the time in seconds since the last frame update.
	pub fn get_delta_time() -> f64 {
		return unsafe { application_get_delta_time() };
	}
	/// Gets the elapsed time since current frame was started, in seconds.
	pub fn get_elapsed_time() -> f64 {
		return unsafe { application_get_elapsed_time() };
	}
	/// Gets the total time the game engine has been running until last frame ended, in seconds.
	/// Should be a contant number when invoked in a same frame for multiple times.
	pub fn get_total_time() -> f64 {
		return unsafe { application_get_total_time() };
	}
	/// Gets the total time the game engine has been running until this field being accessed, in seconds.
	/// Should be a increasing number when invoked in a same frame for multiple times.
	pub fn get_running_time() -> f64 {
		return unsafe { application_get_running_time() };
	}
	/// Gets a uniformly distributed 32-bit unsigned integer generated by the Mersenne Twister engine, in the inclusive range 0 to 4,294,967,295.
	/// This value is not normalized to [0, 1]. Divide it by 4,294,967,295 when a normalized random value is needed.
	/// The same seed produces the same sequence on every platform.
	pub fn get_rand() -> i64 {
		return unsafe { application_get_rand() };
	}
	/// Gets the maximum valid frames per second the game engine is allowed to run at.
	/// The max FPS is being inferred by the device screen max refresh rate.
	pub fn get_max_fps() -> i32 {
		return unsafe { application_get_max_fps() };
	}
	/// Gets whether the game engine is running in debug mode.
	pub fn is_debugging() -> bool {
		return unsafe { application_is_debugging() != 0 };
	}
	/// Sets the system locale string, in format like: `zh-Hans`, `en`.
	pub fn set_locale(val: &str) {
		unsafe { application_set_locale(crate::dora::from_string(val)) };
	}
	/// Gets the system locale string, in format like: `zh-Hans`, `en`.
	pub fn get_locale() -> String {
		return unsafe { crate::dora::to_string(application_get_locale()) };
	}
	/// Sets the theme color for Dora SSR.
	pub fn set_theme_color(val: &crate::dora::Color) {
		unsafe { application_set_theme_color(val.to_argb() as i32) };
	}
	/// Gets the theme color for Dora SSR.
	pub fn get_theme_color() -> crate::dora::Color {
		return unsafe { crate::dora::Color::from(application_get_theme_color()) };
	}
	/// Sets the random number seed.
	pub fn set_seed(val: i32) {
		unsafe { application_set_seed(val) };
	}
	/// Gets the random number seed.
	pub fn get_seed() -> i32 {
		return unsafe { application_get_seed() };
	}
	/// Sets the target frames per second the game engine is supposed to run at.
	/// Only works when `fpsLimited` is set to true.
	pub fn set_target_fps(val: i32) {
		unsafe { application_set_target_fps(val) };
	}
	/// Gets the target frames per second the game engine is supposed to run at.
	/// Only works when `fpsLimited` is set to true.
	pub fn get_target_fps() -> i32 {
		return unsafe { application_get_target_fps() };
	}
	/// Sets the application window size.
	/// May differ from visual size due to the different DPIs of display devices.
	/// It is not available to set this property on platform Android and iOS.
	pub fn set_win_size(val: &crate::dora::Size) {
		unsafe { application_set_win_size(val.into_i64()) };
	}
	/// Gets the application window size.
	/// May differ from visual size due to the different DPIs of display devices.
	/// It is not available to set this property on platform Android and iOS.
	pub fn get_win_size() -> crate::dora::Size {
		return unsafe { crate::dora::Size::from(application_get_win_size()) };
	}
	/// Sets the application window position.
	/// It is not available to set this property on platform Android and iOS.
	pub fn set_win_position(val: &crate::dora::Vec2) {
		unsafe { application_set_win_position(val.into_i64()) };
	}
	/// Gets the application window position.
	/// It is not available to set this property on platform Android and iOS.
	pub fn get_win_position() -> crate::dora::Vec2 {
		return unsafe { crate::dora::Vec2::from(application_get_win_position()) };
	}
	/// Sets whether the game engine is limiting the frames per second.
	/// Set `fpsLimited` to true, will make engine run in a busy loop to track the  precise frame time to switch to the next frame. And this behavior can lead to 100% CPU usage. This is usually common practice on Windows PCs for better CPU usage occupation. But it also results in extra heat and power consumption.
	pub fn set_fps_limited(val: bool) {
		unsafe { application_set_fps_limited(if val { 1 } else { 0 }) };
	}
	/// Gets whether the game engine is limiting the frames per second.
	/// Set `fpsLimited` to true, will make engine run in a busy loop to track the  precise frame time to switch to the next frame. And this behavior can lead to 100% CPU usage. This is usually common practice on Windows PCs for better CPU usage occupation. But it also results in extra heat and power consumption.
	pub fn is_fps_limited() -> bool {
		return unsafe { application_is_fps_limited() != 0 };
	}
	/// Sets whether the game engine is currently idled.
	/// Set `idled` to true, will make game logic thread use a sleep time and going idled for next frame to come. Due to the imprecision in sleep time. This idled state may cause game engine over slept for a few frames to lost.
	/// `idled` state can reduce some CPU usage.
	pub fn set_idled(val: bool) {
		unsafe { application_set_idled(if val { 1 } else { 0 }) };
	}
	/// Gets whether the game engine is currently idled.
	/// Set `idled` to true, will make game logic thread use a sleep time and going idled for next frame to come. Due to the imprecision in sleep time. This idled state may cause game engine over slept for a few frames to lost.
	/// `idled` state can reduce some CPU usage.
	pub fn is_idled() -> bool {
		return unsafe { application_is_idled() != 0 };
	}
	/// Sets whether the game engine is running in full screen mode.
	/// It is not available to set this property on platform Android and iOS.
	pub fn set_full_screen(val: bool) {
		unsafe { application_set_full_screen(if val { 1 } else { 0 }) };
	}
	/// Gets whether the game engine is running in full screen mode.
	/// It is not available to set this property on platform Android and iOS.
	pub fn is_full_screen() -> bool {
		return unsafe { application_is_full_screen() != 0 };
	}
	/// Sets whether the game engine window is always on top. Default is true.
	/// It is not available to set this property on platform Android and iOS.
	pub fn set_always_on_top(val: bool) {
		unsafe { application_set_always_on_top(if val { 1 } else { 0 }) };
	}
	/// Gets whether the game engine window is always on top. Default is true.
	/// It is not available to set this property on platform Android and iOS.
	pub fn is_always_on_top() -> bool {
		return unsafe { application_is_always_on_top() != 0 };
	}
	/// Vibrates the device for the requested duration when supported.
	pub fn vibrate(seconds: f64) {
		unsafe { application_vibrate(seconds); }
	}
	/// Copies text to the system clipboard.
	pub fn set_clipboard_text(text: &str) {
		unsafe { application_set_clipboard_text(crate::dora::from_string(text)); }
	}
	/// Returns the current system clipboard text, or an empty string when unavailable.
	pub fn get_clipboard_text() -> String {
		unsafe { return crate::dora::to_string(application_get_clipboard_text()); }
	}
	/// Requests a screenshot of the main backbuffer and returns the output TGA path.
	pub fn save_screenshot(filename: &str) -> String {
		unsafe { return crate::dora::to_string(application_save_screenshot(crate::dora::from_string(filename))); }
	}
	/// Shuts down and exits the game engine.
	/// When in `devMode`, the `shutdown` function will only emit a "AppEvent" global event with type "Shutdown", instead of shutting down the game engine.
	/// It is not working and acts as a dummy function for platform Android and iOS to follow the specification of how mobile platform applications should operate.
	pub fn shutdown() {
		unsafe { application_shutdown(); }
	}
}