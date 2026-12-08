/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
using namespace Dora;
DORA_EXPORT int32_t camera3d_type() {
	return DoraType<Camera3D>();
}
DORA_EXPORT void camera3d_set_position(int64_t self, int64_t val) {
	r_cast<Camera3D*>(self)->setPosition(Vec3_From(val));
}
DORA_EXPORT int64_t camera3d_get_position(int64_t self) {
	return Vec3_Retain(r_cast<Camera3D*>(self)->getPosition());
}
DORA_EXPORT void camera3d_set_target(int64_t self, int64_t val) {
	r_cast<Camera3D*>(self)->setTarget(Vec3_From(val));
}
DORA_EXPORT int64_t camera3d_get_target(int64_t self) {
	return Vec3_Retain(r_cast<Camera3D*>(self)->getTarget());
}
DORA_EXPORT void camera3d_set_up(int64_t self, int64_t val) {
	r_cast<Camera3D*>(self)->setUp(Vec3_From(val));
}
DORA_EXPORT int64_t camera3d_get_up(int64_t self) {
	return Vec3_Retain(r_cast<Camera3D*>(self)->getUp());
}
DORA_EXPORT void camera3d_look_at(int64_t self, int64_t position, int64_t target, int64_t up) {
	r_cast<Camera3D*>(self)->lookAt(Vec3_From(position), Vec3_From(target), Vec3_From(up));
}
DORA_EXPORT int64_t camera3d_new(int64_t name) {
	return Object_From(Camera3D::create(*Str_From(name)));
}
} // extern "C"

static void linkCamera3D(wasm3::module3& mod) {
	mod.link_optional("*", "camera3d_type", camera3d_type);
	mod.link_optional("*", "camera3d_set_position", camera3d_set_position);
	mod.link_optional("*", "camera3d_get_position", camera3d_get_position);
	mod.link_optional("*", "camera3d_set_target", camera3d_set_target);
	mod.link_optional("*", "camera3d_get_target", camera3d_get_target);
	mod.link_optional("*", "camera3d_set_up", camera3d_set_up);
	mod.link_optional("*", "camera3d_get_up", camera3d_get_up);
	mod.link_optional("*", "camera3d_look_at", camera3d_look_at);
	mod.link_optional("*", "camera3d_new", camera3d_new);
}