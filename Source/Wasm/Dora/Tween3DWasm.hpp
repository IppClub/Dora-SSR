/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
using namespace Dora;
DORA_EXPORT int32_t tween3d_type() {
	return DoraType<Tween3D>();
}
DORA_EXPORT void tween3d_set_speed(int64_t self, float val) {
	r_cast<Tween3D*>(self)->setSpeed(val);
}
DORA_EXPORT float tween3d_get_speed(int64_t self) {
	return r_cast<Tween3D*>(self)->getSpeed();
}
DORA_EXPORT int32_t tween3d_is_running(int64_t self) {
	return r_cast<Tween3D*>(self)->isRunning() ? 1 : 0;
}
DORA_EXPORT int32_t tween3d_is_paused(int64_t self) {
	return r_cast<Tween3D*>(self)->isPaused() ? 1 : 0;
}
DORA_EXPORT int64_t tween3d_delay(int64_t self, float seconds) {
	return Object_From(r_cast<Tween3D*>(self)->delay(seconds));
}
DORA_EXPORT int64_t tween3d_to_position(int64_t self, int64_t target, int64_t end_pos, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toPosition(r_cast<Node3D*>(target), Vec3_From(end_pos), duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_angles(int64_t self, int64_t target, int64_t end_angles, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toAngles(r_cast<Node3D*>(target), Vec3_From(end_angles), duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_scale(int64_t self, int64_t target, int64_t end_scale, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toScale(r_cast<Node3D*>(target), Vec3_From(end_scale), duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_camera_look_at(int64_t self, int64_t camera, int64_t end_pos, int64_t end_target, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toCameraLookAt(r_cast<Camera3D*>(camera), Vec3_From(end_pos), Vec3_From(end_target), duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_base_color(int64_t self, int64_t material, int32_t end_color, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toBaseColor(r_cast<Material3D*>(material), Color(s_cast<uint32_t>(end_color)), duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_emissive(int64_t self, int64_t material, int32_t end_color, float end_intensity, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toEmissive(r_cast<Material3D*>(material), Color3(s_cast<uint32_t>(end_color)), end_intensity, duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_morph_weight(int64_t self, int64_t model, int64_t target_name, float end_weight, float duration, int32_t easing) {
	return Object_From(r_cast<Tween3D*>(self)->toMorphWeight(r_cast<Model3D*>(model), *Str_From(target_name), end_weight, duration, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_to_number(int64_t self, float start, float stop, float duration, int32_t func0, int64_t stack0, int32_t easing) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	auto args0 = r_cast<CallStack*>(stack0);
	return Object_From(r_cast<Tween3D*>(self)->toNumber(start, stop, duration, [func0, args0, deref0](float value) {
		args0->clear();
		args0->push(value);
		SharedWasmRuntime.invoke(func0);
	}, s_cast<Ease::Enum>(easing)));
}
DORA_EXPORT int64_t tween3d_call(int64_t self, int32_t func0) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	return Object_From(r_cast<Tween3D*>(self)->call([func0, deref0]() {
		SharedWasmRuntime.invoke(func0);
	}));
}
DORA_EXPORT int64_t tween3d_parallel(int64_t self) {
	return Object_From(r_cast<Tween3D*>(self)->parallel());
}
DORA_EXPORT int64_t tween3d_chain(int64_t self) {
	return Object_From(r_cast<Tween3D*>(self)->chain());
}
DORA_EXPORT int64_t tween3d_set_loops(int64_t self, int32_t count) {
	return Object_From(r_cast<Tween3D*>(self)->setLoops(count));
}
DORA_EXPORT void tween3d_pause(int64_t self) {
	r_cast<Tween3D*>(self)->pause();
}
DORA_EXPORT void tween3d_resume(int64_t self) {
	r_cast<Tween3D*>(self)->resume();
}
DORA_EXPORT void tween3d_kill(int64_t self) {
	r_cast<Tween3D*>(self)->kill();
}
DORA_EXPORT void tween3d_on_finished(int64_t self, int32_t func0) {
	std::shared_ptr<void> deref0(nullptr, [func0](auto) {
		SharedWasmRuntime.deref(func0);
	});
	r_cast<Tween3D*>(self)->onFinished([func0, deref0]() {
		SharedWasmRuntime.invoke(func0);
	});
}
DORA_EXPORT int64_t tween3d_new() {
	return Object_From(Tween3D::create());
}
} // extern "C"

static void linkTween3D(wasm3::module3& mod) {
	mod.link_optional("*", "tween3d_type", tween3d_type);
	mod.link_optional("*", "tween3d_set_speed", tween3d_set_speed);
	mod.link_optional("*", "tween3d_get_speed", tween3d_get_speed);
	mod.link_optional("*", "tween3d_is_running", tween3d_is_running);
	mod.link_optional("*", "tween3d_is_paused", tween3d_is_paused);
	mod.link_optional("*", "tween3d_delay", tween3d_delay);
	mod.link_optional("*", "tween3d_to_position", tween3d_to_position);
	mod.link_optional("*", "tween3d_to_angles", tween3d_to_angles);
	mod.link_optional("*", "tween3d_to_scale", tween3d_to_scale);
	mod.link_optional("*", "tween3d_to_camera_look_at", tween3d_to_camera_look_at);
	mod.link_optional("*", "tween3d_to_base_color", tween3d_to_base_color);
	mod.link_optional("*", "tween3d_to_emissive", tween3d_to_emissive);
	mod.link_optional("*", "tween3d_to_morph_weight", tween3d_to_morph_weight);
	mod.link_optional("*", "tween3d_to_number", tween3d_to_number);
	mod.link_optional("*", "tween3d_call", tween3d_call);
	mod.link_optional("*", "tween3d_parallel", tween3d_parallel);
	mod.link_optional("*", "tween3d_chain", tween3d_chain);
	mod.link_optional("*", "tween3d_set_loops", tween3d_set_loops);
	mod.link_optional("*", "tween3d_pause", tween3d_pause);
	mod.link_optional("*", "tween3d_resume", tween3d_resume);
	mod.link_optional("*", "tween3d_kill", tween3d_kill);
	mod.link_optional("*", "tween3d_on_finished", tween3d_on_finished);
	mod.link_optional("*", "tween3d_new", tween3d_new);
}