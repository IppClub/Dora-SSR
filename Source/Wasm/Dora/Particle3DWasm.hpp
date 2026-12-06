/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

extern "C" {
using namespace Dora;
DORA_EXPORT int32_t particle3d_type() {
	return DoraType<Particle3D>();
}
DORA_EXPORT int32_t particle3d_get_orb() {
	return s_cast<int32_t>(Particle3D::Orb);
}
DORA_EXPORT int32_t particle3d_get_streak() {
	return s_cast<int32_t>(Particle3D::Streak);
}
DORA_EXPORT int32_t particle3d_get_ring() {
	return s_cast<int32_t>(Particle3D::Ring);
}
DORA_EXPORT void particle3d_set_emitting(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setEmitting(val != 0);
}
DORA_EXPORT int32_t particle3d_is_emitting(int64_t self) {
	return r_cast<Particle3D*>(self)->isEmitting() ? 1 : 0;
}
DORA_EXPORT void particle3d_set_rate(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setRate(val);
}
DORA_EXPORT float particle3d_get_rate(int64_t self) {
	return r_cast<Particle3D*>(self)->getRate();
}
DORA_EXPORT void particle3d_set_lifetime(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setLifetime(val);
}
DORA_EXPORT float particle3d_get_lifetime(int64_t self) {
	return r_cast<Particle3D*>(self)->getLifetime();
}
DORA_EXPORT void particle3d_set_lifetime_variance(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setLifetimeVariance(val);
}
DORA_EXPORT float particle3d_get_lifetime_variance(int64_t self) {
	return r_cast<Particle3D*>(self)->getLifetimeVariance();
}
DORA_EXPORT void particle3d_set_start_size(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setStartSize(val);
}
DORA_EXPORT float particle3d_get_start_size(int64_t self) {
	return r_cast<Particle3D*>(self)->getStartSize();
}
DORA_EXPORT void particle3d_set_end_size(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setEndSize(val);
}
DORA_EXPORT float particle3d_get_end_size(int64_t self) {
	return r_cast<Particle3D*>(self)->getEndSize();
}
DORA_EXPORT void particle3d_set_streak_length(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setStreakLength(val);
}
DORA_EXPORT float particle3d_get_streak_length(int64_t self) {
	return r_cast<Particle3D*>(self)->getStreakLength();
}
DORA_EXPORT void particle3d_set_shape(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setShape(s_cast<uint8_t>(val));
}
DORA_EXPORT int32_t particle3d_get_shape(int64_t self) {
	return s_cast<int32_t>(r_cast<Particle3D*>(self)->getShape());
}
DORA_EXPORT void particle3d_set_start_color(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setStartColor(Color(s_cast<uint32_t>(val)));
}
DORA_EXPORT int32_t particle3d_get_start_color(int64_t self) {
	return r_cast<Particle3D*>(self)->getStartColor().toARGB();
}
DORA_EXPORT void particle3d_set_end_color(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setEndColor(Color(s_cast<uint32_t>(val)));
}
DORA_EXPORT int32_t particle3d_get_end_color(int64_t self) {
	return r_cast<Particle3D*>(self)->getEndColor().toARGB();
}
DORA_EXPORT void particle3d_set_emissive_intensity(int64_t self, float val) {
	r_cast<Particle3D*>(self)->setEmissiveIntensity(val);
}
DORA_EXPORT float particle3d_get_emissive_intensity(int64_t self) {
	return r_cast<Particle3D*>(self)->getEmissiveIntensity();
}
DORA_EXPORT void particle3d_set_additive(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setAdditive(val != 0);
}
DORA_EXPORT int32_t particle3d_is_additive(int64_t self) {
	return r_cast<Particle3D*>(self)->isAdditive() ? 1 : 0;
}
DORA_EXPORT void particle3d_set_world_space(int64_t self, int32_t val) {
	r_cast<Particle3D*>(self)->setWorldSpace(val != 0);
}
DORA_EXPORT int32_t particle3d_is_world_space(int64_t self) {
	return r_cast<Particle3D*>(self)->isWorldSpace() ? 1 : 0;
}
DORA_EXPORT void particle3d_set_gravity(int64_t self, int64_t val) {
	r_cast<Particle3D*>(self)->setGravity(Vec3_From(val));
}
DORA_EXPORT int64_t particle3d_get_gravity(int64_t self) {
	return Vec3_Retain(r_cast<Particle3D*>(self)->getGravity());
}
DORA_EXPORT void particle3d_set_velocity(int64_t self, int64_t val) {
	r_cast<Particle3D*>(self)->setVelocity(Vec3_From(val));
}
DORA_EXPORT int64_t particle3d_get_velocity(int64_t self) {
	return Vec3_Retain(r_cast<Particle3D*>(self)->getVelocity());
}
DORA_EXPORT void particle3d_set_velocity_variance(int64_t self, int64_t val) {
	r_cast<Particle3D*>(self)->setVelocityVariance(Vec3_From(val));
}
DORA_EXPORT int64_t particle3d_get_velocity_variance(int64_t self) {
	return Vec3_Retain(r_cast<Particle3D*>(self)->getVelocityVariance());
}
DORA_EXPORT void particle3d_set_spawn_box(int64_t self, int64_t val) {
	r_cast<Particle3D*>(self)->setSpawnBox(Vec3_From(val));
}
DORA_EXPORT int64_t particle3d_get_spawn_box(int64_t self) {
	return Vec3_Retain(r_cast<Particle3D*>(self)->getSpawnBox());
}
DORA_EXPORT void particle3d_clear(int64_t self) {
	r_cast<Particle3D*>(self)->clear();
}
DORA_EXPORT void particle3d_emit(int64_t self, int32_t count) {
	r_cast<Particle3D*>(self)->emit(s_cast<uint32_t>(count));
}
DORA_EXPORT void particle3d_emit_at(int64_t self, int64_t world_pos, int32_t count) {
	r_cast<Particle3D*>(self)->emitAt(Vec3_From(world_pos), s_cast<uint32_t>(count));
}
DORA_EXPORT int64_t particle3d_new(int32_t max_particles) {
	return Object_From(Particle3D::create(s_cast<uint32_t>(max_particles)));
}
} // extern "C"

static void linkParticle3D(wasm3::module3& mod) {
	mod.link_optional("*", "particle3d_type", particle3d_type);
	mod.link_optional("*", "particle3d_get_orb", particle3d_get_orb);
	mod.link_optional("*", "particle3d_get_streak", particle3d_get_streak);
	mod.link_optional("*", "particle3d_get_ring", particle3d_get_ring);
	mod.link_optional("*", "particle3d_set_emitting", particle3d_set_emitting);
	mod.link_optional("*", "particle3d_is_emitting", particle3d_is_emitting);
	mod.link_optional("*", "particle3d_set_rate", particle3d_set_rate);
	mod.link_optional("*", "particle3d_get_rate", particle3d_get_rate);
	mod.link_optional("*", "particle3d_set_lifetime", particle3d_set_lifetime);
	mod.link_optional("*", "particle3d_get_lifetime", particle3d_get_lifetime);
	mod.link_optional("*", "particle3d_set_lifetime_variance", particle3d_set_lifetime_variance);
	mod.link_optional("*", "particle3d_get_lifetime_variance", particle3d_get_lifetime_variance);
	mod.link_optional("*", "particle3d_set_start_size", particle3d_set_start_size);
	mod.link_optional("*", "particle3d_get_start_size", particle3d_get_start_size);
	mod.link_optional("*", "particle3d_set_end_size", particle3d_set_end_size);
	mod.link_optional("*", "particle3d_get_end_size", particle3d_get_end_size);
	mod.link_optional("*", "particle3d_set_streak_length", particle3d_set_streak_length);
	mod.link_optional("*", "particle3d_get_streak_length", particle3d_get_streak_length);
	mod.link_optional("*", "particle3d_set_shape", particle3d_set_shape);
	mod.link_optional("*", "particle3d_get_shape", particle3d_get_shape);
	mod.link_optional("*", "particle3d_set_start_color", particle3d_set_start_color);
	mod.link_optional("*", "particle3d_get_start_color", particle3d_get_start_color);
	mod.link_optional("*", "particle3d_set_end_color", particle3d_set_end_color);
	mod.link_optional("*", "particle3d_get_end_color", particle3d_get_end_color);
	mod.link_optional("*", "particle3d_set_emissive_intensity", particle3d_set_emissive_intensity);
	mod.link_optional("*", "particle3d_get_emissive_intensity", particle3d_get_emissive_intensity);
	mod.link_optional("*", "particle3d_set_additive", particle3d_set_additive);
	mod.link_optional("*", "particle3d_is_additive", particle3d_is_additive);
	mod.link_optional("*", "particle3d_set_world_space", particle3d_set_world_space);
	mod.link_optional("*", "particle3d_is_world_space", particle3d_is_world_space);
	mod.link_optional("*", "particle3d_set_gravity", particle3d_set_gravity);
	mod.link_optional("*", "particle3d_get_gravity", particle3d_get_gravity);
	mod.link_optional("*", "particle3d_set_velocity", particle3d_set_velocity);
	mod.link_optional("*", "particle3d_get_velocity", particle3d_get_velocity);
	mod.link_optional("*", "particle3d_set_velocity_variance", particle3d_set_velocity_variance);
	mod.link_optional("*", "particle3d_get_velocity_variance", particle3d_get_velocity_variance);
	mod.link_optional("*", "particle3d_set_spawn_box", particle3d_set_spawn_box);
	mod.link_optional("*", "particle3d_get_spawn_box", particle3d_get_spawn_box);
	mod.link_optional("*", "particle3d_clear", particle3d_clear);
	mod.link_optional("*", "particle3d_emit", particle3d_emit);
	mod.link_optional("*", "particle3d_emit_at", particle3d_emit_at);
	mod.link_optional("*", "particle3d_new", particle3d_new);
}