/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
using namespace Dora;
DORA_EXPORT int32_t trail3d_type() {
	return DoraType<Trail3D>();
}
DORA_EXPORT void trail3d_set_width(int64_t self, float val) {
	r_cast<Trail3D*>(self)->setWidth(val);
}
DORA_EXPORT float trail3d_get_width(int64_t self) {
	return r_cast<Trail3D*>(self)->getWidth();
}
DORA_EXPORT void trail3d_set_end_width(int64_t self, float val) {
	r_cast<Trail3D*>(self)->setEndWidth(val);
}
DORA_EXPORT float trail3d_get_end_width(int64_t self) {
	return r_cast<Trail3D*>(self)->getEndWidth();
}
DORA_EXPORT void trail3d_set_lifetime(int64_t self, float val) {
	r_cast<Trail3D*>(self)->setLifetime(val);
}
DORA_EXPORT float trail3d_get_lifetime(int64_t self) {
	return r_cast<Trail3D*>(self)->getLifetime();
}
DORA_EXPORT void trail3d_set_min_distance(int64_t self, float val) {
	r_cast<Trail3D*>(self)->setMinDistance(val);
}
DORA_EXPORT float trail3d_get_min_distance(int64_t self) {
	return r_cast<Trail3D*>(self)->getMinDistance();
}
DORA_EXPORT void trail3d_set_color(int64_t self, int32_t val) {
	r_cast<Trail3D*>(self)->setColor(Color(s_cast<uint32_t>(val)));
}
DORA_EXPORT int32_t trail3d_get_color(int64_t self) {
	return r_cast<Trail3D*>(self)->getColor().toARGB();
}
DORA_EXPORT void trail3d_set_end_color(int64_t self, int32_t val) {
	r_cast<Trail3D*>(self)->setEndColor(Color(s_cast<uint32_t>(val)));
}
DORA_EXPORT int32_t trail3d_get_end_color(int64_t self) {
	return r_cast<Trail3D*>(self)->getEndColor().toARGB();
}
DORA_EXPORT void trail3d_set_emissive_intensity(int64_t self, float val) {
	r_cast<Trail3D*>(self)->setEmissiveIntensity(val);
}
DORA_EXPORT float trail3d_get_emissive_intensity(int64_t self) {
	return r_cast<Trail3D*>(self)->getEmissiveIntensity();
}
DORA_EXPORT void trail3d_set_emitting(int64_t self, int32_t val) {
	r_cast<Trail3D*>(self)->setEmitting(val != 0);
}
DORA_EXPORT int32_t trail3d_is_emitting(int64_t self) {
	return r_cast<Trail3D*>(self)->isEmitting() ? 1 : 0;
}
DORA_EXPORT void trail3d_set_additive(int64_t self, int32_t val) {
	r_cast<Trail3D*>(self)->setAdditive(val != 0);
}
DORA_EXPORT int32_t trail3d_is_additive(int64_t self) {
	return r_cast<Trail3D*>(self)->isAdditive() ? 1 : 0;
}
DORA_EXPORT void trail3d_clear(int64_t self) {
	r_cast<Trail3D*>(self)->clear();
}
DORA_EXPORT void trail3d_add_point(int64_t self, int64_t world_pos) {
	r_cast<Trail3D*>(self)->addPoint(Vec3_From(world_pos));
}
DORA_EXPORT int64_t trail3d_new(int32_t max_points) {
	return Object_From(Trail3D::create(s_cast<uint32_t>(max_points)));
}
} // extern "C"

static void linkTrail3D(wasm3::module3& mod) {
	mod.link_optional("*", "trail3d_type", trail3d_type);
	mod.link_optional("*", "trail3d_set_width", trail3d_set_width);
	mod.link_optional("*", "trail3d_get_width", trail3d_get_width);
	mod.link_optional("*", "trail3d_set_end_width", trail3d_set_end_width);
	mod.link_optional("*", "trail3d_get_end_width", trail3d_get_end_width);
	mod.link_optional("*", "trail3d_set_lifetime", trail3d_set_lifetime);
	mod.link_optional("*", "trail3d_get_lifetime", trail3d_get_lifetime);
	mod.link_optional("*", "trail3d_set_min_distance", trail3d_set_min_distance);
	mod.link_optional("*", "trail3d_get_min_distance", trail3d_get_min_distance);
	mod.link_optional("*", "trail3d_set_color", trail3d_set_color);
	mod.link_optional("*", "trail3d_get_color", trail3d_get_color);
	mod.link_optional("*", "trail3d_set_end_color", trail3d_set_end_color);
	mod.link_optional("*", "trail3d_get_end_color", trail3d_get_end_color);
	mod.link_optional("*", "trail3d_set_emissive_intensity", trail3d_set_emissive_intensity);
	mod.link_optional("*", "trail3d_get_emissive_intensity", trail3d_get_emissive_intensity);
	mod.link_optional("*", "trail3d_set_emitting", trail3d_set_emitting);
	mod.link_optional("*", "trail3d_is_emitting", trail3d_is_emitting);
	mod.link_optional("*", "trail3d_set_additive", trail3d_set_additive);
	mod.link_optional("*", "trail3d_is_additive", trail3d_is_additive);
	mod.link_optional("*", "trail3d_clear", trail3d_clear);
	mod.link_optional("*", "trail3d_add_point", trail3d_add_point);
	mod.link_optional("*", "trail3d_new", trail3d_new);
}