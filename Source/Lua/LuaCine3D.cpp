/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of
the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO
THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. */
#include "Const/Header.h"
#include "Lua/LuaBinding.h"
#include "Lua/LuaEngine.h"
#include "Render/Cine3D.h"
#include "Render/CinePose.h"

NS_DORA_BEGIN
// Private Cine3D bridge. GLB channels stay in a shared immutable clip.
namespace {
using CineClip = std::vector<CinePose::Bone>;
constexpr const char* CineType = "Dora.CinePose";

double cineNumber(lua_State* L, int index) {
	if (lua_type(L, index) != LUA_TNUMBER || !std::isfinite(lua_tonumber(L, index)))
		luaL_error(L, "Expected finite animation value");
	return lua_tonumber(L, index);
}

double cineAt(lua_State* L, int table, int index, bool optional = false) {
	lua_geti(L, table, index);
	double value = optional && lua_isnil(L, -1) ? 0 : cineNumber(L, -1);
	lua_pop(L, 1);
	return value;
}

void readChannel(lua_State* L, const char* name, size_t width, CinePose::Channel& c) {
	lua_getfield(L, -1, name);
	if (!lua_isnil(L, -1)) {
		luaL_checktype(L, -1, LUA_TTABLE);
		lua_getfield(L, -1, "mode");
		const char* mode = luaL_checkstring(L, -1);
		if (!strcmp(mode, "CUBICSPLINE"))
			c.mode = CinePose::Channel::Cubic;
		else if (!strcmp(mode, "STEP"))
			c.mode = CinePose::Channel::Step;
		else if (strcmp(mode, "LINEAR"))
			luaL_error(L, "Invalid sampler mode");
		lua_pop(L, 1);
		lua_getfield(L, -1, "times");
		luaL_checktype(L, -1, LUA_TTABLE);
		const size_t count = lua_rawlen(L, -1);
		if (!count || count > 1000000) luaL_error(L, "Invalid sampler length");
		c.times.resize(count);
		for (size_t i = 0; i < count; ++i) {
			c.times[i] = cineAt(L, -1, int(i + 1));
			if (i && c.times[i] <= c.times[i - 1]) luaL_error(L, "Unordered sampler times");
		}
		lua_pop(L, 1);
		lua_getfield(L, -1, "v");
		luaL_checktype(L, -1, LUA_TTABLE);
		const size_t n = width * count * (c.mode == CinePose::Channel::Cubic ? 3 : 1);
		if (lua_rawlen(L, -1) != n) luaL_error(L, "Invalid sampler values");
		c.keys.resize(n);
		for (size_t i = 0; i < n; ++i)
			c.keys[i] = cineAt(L, -1, int(i + 1));
		lua_pop(L, 1);
	}
	lua_pop(L, 1);
}

int cineClip(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);
	const size_t n = lua_rawlen(L, 1);
	luaL_argcheck(L, n > 0 && n <= 4096, 1, "Invalid joint count");
	auto slot = static_cast<CineClip**>(lua_newuserdata(L, sizeof(CineClip*)));
	*slot = nullptr;
	if (luaL_newmetatable(L, CineType)) {
		lua_pushcfunction(L, [](lua_State* state) {
			auto p = static_cast<CineClip**>(luaL_checkudata(state, 1, CineType));
			delete *p;
			*p = nullptr;
			return 0;
		});
		lua_setfield(L, -2, "__gc");
		lua_pushboolean(L, 0);
		lua_setfield(L, -2, "__metatable");
	}
	lua_setmetatable(L, -2);
	// The userdata owns partial builds too, including on a Lua validation error.
	try {
		*slot = new CineClip(n);
		for (size_t i = 0; i < n; ++i) {
			auto& b = (**slot)[i];
			lua_rawgeti(L, 1, i + 1);
			luaL_checktype(L, -1, LUA_TTABLE);
			readChannel(L, "rotation", 4, b.rotation);
			readChannel(L, "translation", 3, b.translation);
			lua_getfield(L, -1, "bind");
			luaL_checktype(L, -1, LUA_TTABLE);
			for (int k = 0; k < 3; ++k)
				b.bind[k] = cineAt(L, -1, k + 1);
			lua_pop(L, 1);
			lua_getfield(L, -1, "locked");
			b.locked = lua_toboolean(L, -1);
			lua_pop(L, 2);
		}
		return 1;
	} catch (const std::bad_alloc&) {
	}
	return luaL_error(L, "Cannot allocate animation clip");
}

struct CineLayer {
	CineClip* clip;
	double weight, seconds;
	int pose, mask;
	bool protect;
};

int packMix(lua_State* L, int count, const CineLayer* layers, int n, double frame) {
	luaL_Buffer buf;
	char* bytes = luaL_buffinitsize(L, &buf, size_t(count) * 32);
	for (int j = 0; j < count; ++j) {
		CinePose::Mix mix;
		for (int i = 0; i < n; ++i) {
			const auto& s = layers[i];
			if (s.clip) {
				const auto& b = (*s.clip)[j];
				if (b.empty() || (b.locked && s.protect)) continue;
			} else {
				lua_geti(L, s.pose, j + 1);
				if (lua_isnil(L, -1)) {
					lua_pop(L, 1);
					continue;
				}
				luaL_checktype(L, -1, LUA_TTABLE);
			}
			double w = s.weight;
			if (s.mask) {
				lua_geti(L, s.mask, j + 1);
				if (lua_isfunction(L, -1)) {
					lua_pushnumber(L, frame);
					lua_call(L, 1, 1);
				}
				w *= lua_isnil(L, -1) ? 0 : std::clamp(cineNumber(L, -1), 0., 1.);
				lua_pop(L, 1);
			}
			if (w > 0) {
				CinePose::Pose v{0, 0, 0, 1, 0, 0, 0};
				if (s.clip) {
					(*s.clip)[j].sample(s.seconds, v);
				} else {
					for (int k = 0; k < 7; ++k)
						v[k] = cineAt(L, -1, k + 1, k >= 4);
				}
				if (!mix.add(v, w)) return luaL_error(L, "Invalid animation quaternion");
			}
			if (!s.clip) lua_pop(L, 1);
		}
		auto out = mix.finish();
#if BX_CPU_ENDIAN_BIG
		for (int k = 0; k < 8; ++k) {
			const auto* raw = reinterpret_cast<const char*>(&out[k]);
			std::reverse_copy(raw, raw + 4, bytes + 32 * j + 4 * k);
		}
#else
		std::memcpy(bytes + 32 * j, out.data(), 32);
#endif
	}
	luaL_pushresultsize(&buf, size_t(count) * 32);
	return 1;
}
int cineMix(lua_State* L) {
	const auto count = luaL_checkinteger(L, 1);
	luaL_checktype(L, 2, LUA_TTABLE);
	const auto n = luaL_checkinteger(L, 3);
	const double frame = cineNumber(L, 4);
	luaL_argcheck(L, count > 0 && count <= 4096, 1, "Invalid joint count");
	luaL_argcheck(L, n > 0 && n <= 65536, 3, "Invalid active layer count");
	luaL_checkstack(L, int(n * 2 + 12), "Too many active layers");
	CineLayer local[8];
	auto layers = n <= 8 ? local : static_cast<CineLayer*>(lua_newuserdata(L, n * sizeof(CineLayer)));
	// Pin the pose and mask for each active layer across weight callbacks.
	for (int i = 0; i < n; ++i) {
		auto& s = layers[i];
		lua_rawgeti(L, 2, i + 1);
		luaL_checktype(L, -1, LUA_TTABLE);
		lua_getfield(L, -1, "w");
		s.weight = cineNumber(L, -1);
		lua_pop(L, 1);
		lua_getfield(L, -1, "pose");
		s.pose = lua_gettop(L) - 1; // slot removed below, leaving pose and mask
		s.clip = nullptr;
		if (!lua_istable(L, -1)) {
			s.clip = *static_cast<CineClip**>(luaL_checkudata(L, -1, CineType));
			if (!s.clip || s.clip->size() != size_t(count)) return luaL_error(L, "Clip skeleton size mismatch");
			lua_getfield(L, -2, "seconds");
			s.seconds = cineNumber(L, -1);
			lua_pop(L, 1);
			lua_getfield(L, -2, "protect");
			s.protect = lua_toboolean(L, -1);
			lua_pop(L, 1);
		}
		lua_getfield(L, -2, "mask");
		if (!lua_isnil(L, -1)) luaL_checktype(L, -1, LUA_TTABLE);
		s.mask = lua_isnil(L, -1) ? 0 : s.pose + 1;
		lua_remove(L, s.pose);
	}
	return packMix(L, int(count), layers, int(n), frame);
}

// Private numeric primitives for the built-in Cine3D module.
int cineSegment(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);
	double t = cineNumber(L, 2);
	lua_Integer lo = 1, hi = luaL_len(L, 1);
	while (lo < hi) {
		auto mid = lo + (hi - lo + 1) / 2;
		lua_geti(L, 1, mid);
		double start = cineAt(L, -1, 1);
		lua_pop(L, 1);
		if (start <= t)
			lo = mid;
		else
			hi = mid - 1;
	}
	lua_pushinteger(L, lo);
	return 1;
}

int cineSample(lua_State* L) {
	// keys, time, output, interpolation mode
	luaL_checktype(L, 3, LUA_TTABLE);
	int mode = int(luaL_checkinteger(L, 4));
	cineSegment(L);
	auto i = lua_tointeger(L, -1);
	lua_geti(L, 1, i);
	lua_geti(L, 1, i + 1);
	const int b = lua_gettop(L), a = b - 1;
	double u = 0;
	if (mode && !lua_isnil(L, b)) {
		double start = cineAt(L, a, 1);
		u = std::max(0., (cineNumber(L, 2) - start) / (cineAt(L, b, 1) - start));
		if (mode == 2) u = Cine3D::smooth(u);
	}
	auto width = luaL_len(L, a);
	for (int k = 2; k <= width; ++k) {
		if (u == 0)
			lua_geti(L, a, k);
		else {
			double v = cineAt(L, a, k);
			lua_pushnumber(L, v + u * (cineAt(L, b, k) - v));
		}
		lua_seti(L, 3, k - 1);
	}
	lua_settop(L, 3);
	return 1;
}

int cineView(lua_State* L) {
	const double x = cineNumber(L, 1), y = cineNumber(L, 2), z = cineNumber(L, 3);

	Cine3D::View view;
	if (!Cine3D::lookAt(view, x, y, z, cineNumber(L, 4), cineNumber(L, 5), cineNumber(L, 6), luaL_optnumber(L, 7, 0)))
		return luaL_error(L, "camera and target coincide");
	if (lua_isnoneornil(L, 8))
		lua_createtable(L, 16, 0);
	else {
		luaL_checktype(L, 8, LUA_TTABLE);
		lua_settop(L, 8);
	}
	for (int a = 0; a < 16; ++a) {
		lua_pushnumber(L, view[a]);
		lua_seti(L, -2, a + 1);
	}
	return 1;
}

int cineDepth(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);
	lua_pushnumber(L, -cineAt(L, 1, 3) * cineNumber(L, 2) - cineAt(L, 1, 7) * cineNumber(L, 3) -
						  cineAt(L, 1, 11) * cineNumber(L, 4) - cineAt(L, 1, 15));
	return 1;
}

int cineApply(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);
	luaL_checktype(L, 2, LUA_TTABLE);
	auto slot = luaL_checkinteger(L, 3);
	auto mode = luaL_checkinteger(L, 4);
	auto width = luaL_len(L, 2);
	if (slot < 1 || width > luaL_len(L, 1) - slot + 1) return luaL_error(L, "uniform out of range");
	for (int k = 0; k < width; ++k) {
		double v = cineAt(L, 2, k + 1);
		if (mode == 1) v += cineAt(L, 1, int(slot + k));
		if (mode == 2) v *= cineAt(L, 1, int(slot + k));
		lua_pushnumber(L, v);
		lua_seti(L, 1, slot + k);
	}
	return 0;
}

int length(lua_State* L, int idx) {
	luaL_checktype(L, idx, LUA_TTABLE);
	auto n = luaL_len(L, idx);
	if (n < 0 || n > INT_MAX - 1) luaL_error(L, "invalid array length");
	return int(n);
}

double field(lua_State* L, int idx, const char* key, bool optional = false) {
	lua_getfield(L, idx, key);
	auto value = optional && lua_isnil(L, -1) ? 0 : cineNumber(L, -1);
	lua_pop(L, 1);
	return value;
}

void setNumber(lua_State* L, int idx, const char* key, double value) {
	idx = lua_absindex(L, idx);
	lua_pushnumber(L, value);
	lua_setfield(L, idx, key);
}

void emptyDefault(lua_State* L, int idx) {
	if (lua_isnil(L, idx)) {
		lua_newtable(L);
		lua_replace(L, idx);
	}
	luaL_checktype(L, idx, LUA_TTABLE);
}

int sampleTrack(lua_State* L) {
	lua_settop(L, 2);
	emptyDefault(L, 2);
	lua_pushvalue(L, lua_upvalueindex(1));
	lua_insert(L, 1);
	lua_pushvalue(L, lua_upvalueindex(2));
	return cineSample(L);
}

int track(lua_State* L) {
	static const char* const modes[] = {"step", "linear", "smooth", nullptr};
	int mode = luaL_checkoption(L, 2, "smooth", modes);
	int n = length(L, 1), width = 0;
	if (!n) return luaL_error(L, "empty track");
	double last = 0;
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 1, i);
		int size = length(L, -1);
		if (size < 2 || (i > 1 && size != width)) return luaL_error(L, "invalid track");
		width = size;
		double t = cineAt(L, -1, 1);
		if (i > 1 && t <= last) return luaL_error(L, "unordered track");
		last = t;
		for (int j = 2; j <= width; ++j)
			cineAt(L, -1, j);
		lua_pop(L, 1);
	}
	lua_settop(L, 1);
	lua_pushinteger(L, mode);
	lua_pushcclosure(L, sampleTrack, 2);
	return 1;
}

int shot(lua_State* L) {
	double frame = cineNumber(L, 1);
	lua_settop(L, 1);
	lua_pushvalue(L, lua_upvalueindex(2));
	lua_insert(L, 1);
	lua_geti(L, 1, 1);
	if (frame < cineAt(L, -1, 1)) {
		lua_pushnil(L);
		return 1;
	}
	lua_pop(L, 1);
	cineSegment(L);
	auto i = lua_tointeger(L, -1);
	lua_geti(L, lua_upvalueindex(1), i);
	lua_geti(L, 4, 1);
	lua_pushinteger(L, i);
	lua_pushnumber(L, frame / lua_tonumber(L, lua_upvalueindex(3)) - lua_tonumber(L, lua_upvalueindex(4)) - cineAt(L, 4, 2));
	lua_geti(L, 4, 3);
	return 4;
}

int timeline(lua_State* L) {
	int n = length(L, 1);
	double fps = cineNumber(L, 2), offset = luaL_optnumber(L, 3, 0);
	if (n < 1 || fps <= 0) return luaL_error(L, "invalid timeline");
	lua_settop(L, 1);
	lua_createtable(L, 0, 2);
	lua_createtable(L, n, 0); // marks
	lua_createtable(L, n, 0); // start frames
	double last = 0;
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 1, i);
		double first = std::ceil((cineAt(L, 5, 2) + offset) * fps);
		if (!std::isfinite(first) || first < -0x1p63 || first >= 0x1p63 || (i > 1 && first <= last) || cineAt(L, 5, 3) <= 0)
			return luaL_error(L, "invalid cut");
		last = first;
		lua_createtable(L, 0, 2);
		lua_geti(L, 5, 1);
		lua_setfield(L, 6, "id");
		lua_pushinteger(L, lua_Integer(first));
		lua_setfield(L, 6, "first");
		lua_seti(L, 3, i);
		lua_createtable(L, 1, 0);
		lua_pushnumber(L, first);
		lua_seti(L, 6, 1);
		lua_seti(L, 4, i);
		lua_pop(L, 1);
	}
	lua_pushvalue(L, 3);
	lua_setfield(L, 2, "marks");
	lua_pushvalue(L, 1);
	lua_pushvalue(L, 4);
	lua_pushnumber(L, fps);
	lua_pushnumber(L, offset);
	lua_pushcclosure(L, shot, 4);
	lua_setfield(L, 2, "shot");
	lua_settop(L, 2);
	return 1;
}

int sampleMaterial(lua_State* L) {
	lua_settop(L, 3);
	int n = length(L, 2);
	emptyDefault(L, 3);
	for (int j = 1; j <= n; ++j) {
		lua_geti(L, 2, j);
		lua_seti(L, 3, j);
	}
	for (int j = length(L, 3); j > n; --j) {
		lua_pushnil(L);
		lua_seti(L, 3, j);
	}
	int ops = lua_upvalueindex(1);
	int count = length(L, ops);
	for (int i = 1; i <= count; ++i) {
		lua_geti(L, ops, i);
		lua_pushcfunction(L, cineApply);
		lua_pushvalue(L, 3);
		lua_geti(L, 4, 1);
		lua_pushvalue(L, 1);
		lua_geti(L, 4, 2);
		lua_call(L, 2, 1);
		lua_geti(L, 4, 3);
		lua_geti(L, 4, 4);
		lua_call(L, 4, 0);
		lua_pop(L, 1);
	}
	return 1;
}

int material(lua_State* L) {
	static const char* const modes[] = {"set", "add", "multiply", nullptr};
	int n = length(L, 1);
	lua_settop(L, 1);
	lua_createtable(L, n, 0);
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 1, i);
		lua_createtable(L, 4, 0);
		lua_pushcfunction(L, track);
		lua_getfield(L, 3, "keys");
		lua_getfield(L, 3, "mode");
		lua_call(L, 2, 1);
		lua_seti(L, 4, 1);
		lua_newtable(L);
		lua_seti(L, 4, 2);
		lua_getfield(L, 3, "slot");
		if (luaL_checkinteger(L, -1) < 1) return luaL_error(L, "invalid uniform slot");
		lua_seti(L, 4, 3);
		lua_getfield(L, 3, "op");
		int mode = luaL_checkoption(L, -1, "set", modes);
		lua_pop(L, 1);
		lua_pushinteger(L, mode);
		lua_seti(L, 4, 4);
		lua_seti(L, 2, i);
		lua_pop(L, 1);
	}
	lua_pushcclosure(L, sampleMaterial, 1);
	return 1;
}

Cine3D::Camera camera(lua_State* L, int i, double seconds) {
	lua_geti(L, lua_upvalueindex(2), i);
	lua_pushnumber(L, seconds);
	lua_call(L, 1, 1);
	Cine3D::Camera v;
	for (int k = 0; k < 9; ++k)
		v[k] = cineAt(L, -1, k + 1);
	lua_pop(L, 1);
	return v;
}

int direct(lua_State* L) {
	double frame = cineNumber(L, 1);
	lua_settop(L, 1);
	lua_pushvalue(L, lua_upvalueindex(3));
	lua_pushvalue(L, 1);
	lua_call(L, 1, 4);
	if (lua_isnil(L, 2)) return 1;
	int i = int(lua_tointeger(L, 3));
	double t = cineNumber(L, 4);
	auto v = camera(L, i, t);
	lua_geti(L, lua_upvalueindex(1), i);
	double fade = field(L, 6, "blend", true);
	if (i > 1 && fade > 0 && t < fade) {
		lua_geti(L, lua_upvalueindex(1), i - 1);
		double prev = frame / lua_tonumber(L, lua_upvalueindex(4)) - lua_tonumber(L, lua_upvalueindex(5)) - field(L, 7, "start");
		Cine3D::blend(v, camera(L, i - 1, std::min(prev, field(L, 7, "duration"))), t / fade);
		lua_pop(L, 1);
	}
	lua_createtable(L, 0, 6);
	lua_pushvalue(L, 2);
	lua_setfield(L, 7, "id");
	lua_pushcfunction(L, cineView);
	for (int k = 0; k < 7; ++k)
		lua_pushnumber(L, v[k]);
	lua_call(L, 7, 1);
	lua_setfield(L, 7, "view");
	setNumber(L, 7, "seconds", t);
	setNumber(L, 7, "duration", cineNumber(L, 5));
	setNumber(L, 7, "fov", v[7]);
	setNumber(L, 7, "focus", v[8]);
	return 1;
}

int director(lua_State* L) {
	int n = length(L, 1);
	lua_settop(L, 3);
	lua_createtable(L, n, 0);
	lua_createtable(L, n, 0);
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 1, i);
		double fade = field(L, 6, "blend", true);
		if (fade < 0 || fade > field(L, 6, "duration")) return luaL_error(L, "invalid blend");
		lua_createtable(L, 3, 0);
		lua_getfield(L, 6, "id");
		lua_seti(L, 7, 1);
		lua_getfield(L, 6, "start");
		lua_seti(L, 7, 2);
		lua_getfield(L, 6, "duration");
		lua_seti(L, 7, 3);
		lua_seti(L, 4, i);
		lua_pushcfunction(L, track);
		lua_getfield(L, 6, "keys");
		int keys = length(L, 8);
		for (int j = 1; j <= keys; ++j) {
			lua_geti(L, 8, j);
			if (length(L, 9) != 10 || cineAt(L, 9, 9) <= 0 || cineAt(L, 9, 9) >= 180 || cineAt(L, 9, 10) <= 0)
				return luaL_error(L, "invalid camera");
			lua_pop(L, 1);
		}
		lua_getfield(L, 6, "mode");
		lua_call(L, 2, 1);
		lua_seti(L, 5, i);
		lua_pop(L, 1);
	}
	lua_pushcfunction(L, timeline);
	lua_pushvalue(L, 4);
	lua_pushvalue(L, 2);
	lua_pushvalue(L, 3);
	lua_call(L, 3, 1);
	lua_pushvalue(L, 1);
	lua_pushvalue(L, 5);
	lua_getfield(L, 6, "shot");
	lua_pushvalue(L, 2);
	lua_pushvalue(L, 3);
	lua_pushcclosure(L, direct, 5);
	return 1;
}

// Keep all state for a suspended invocation on its own Lua stack.
// Slots 1..4: time, layer storage, layer count, active count.
// Active pairs of mask and pose follow. Positive context resumes a weight,
// negative context resumes a sample.
int sampleLayers(lua_State* L, int, lua_KContext ctx) {
	const auto frame = cineNumber(L, 1);
	int count = int(lua_tointeger(L, lua_upvalueindex(1)));
	auto layers = static_cast<CineLayer*>(lua_touserdata(L, 2));
	int n = int(lua_tointeger(L, 3)), active = int(lua_tointeger(L, 4));
	for (int i = ctx ? int(std::abs(ctx)) : 1; i <= n; ++i, ctx = 0) {
		int layer = 5 + 2 * active;
		if (!ctx) {
			lua_geti(L, lua_upvalueindex(2), i);
			if (frame < field(L, layer, "first") || frame > field(L, layer, "last")) {
				lua_pop(L, 1);
				continue;
			}
			lua_getfield(L, layer, "weight");
			if (lua_isfunction(L, -1)) {
				lua_pushvalue(L, 1);
				lua_callk(L, 1, 1, i, sampleLayers);
			} else if (lua_isnil(L, -1)) {
				lua_pop(L, 1);
				lua_pushnumber(L, 1);
			}
		}
		auto& s = layers[active];
		if (ctx >= 0) {
			double age = frame - field(L, layer, "first");
			s.weight =
				Cine3D::layerWeight(cineNumber(L, -1), field(L, layer, "fade", true), age, field(L, layer, "last") - frame);
			lua_pop(L, 1);
			if (s.weight == 0) {
				lua_pop(L, 1);
				continue;
			}
			lua_getfield(L, layer, "mask");
			if (!lua_isnil(L, -1)) luaL_checktype(L, -1, LUA_TTABLE);
			s.mask = lua_isnil(L, -1) ? 0 : layer;
			lua_getfield(L, layer, "sample");
			lua_remove(L, layer);
			lua_pushnumber(L, age);
			lua_pushvalue(L, 1);
			lua_callk(L, 2, 3, -i, sampleLayers);
		}
		s.pose = layer + 1;
		s.clip = nullptr;
		if (!lua_istable(L, s.pose)) {
			s.clip = *static_cast<CineClip**>(luaL_checkudata(L, s.pose, CineType));
			if (!s.clip || s.clip->size() != size_t(count)) return luaL_error(L, "Clip skeleton size mismatch");
			s.seconds = cineNumber(L, -2);
			s.protect = lua_toboolean(L, -1);
		}
		lua_pop(L, 2);
		lua_pushinteger(L, ++active);
		lua_replace(L, 4);
	}
	if (!active) {
		lua_pushnil(L);
		return 1;
	}
	return packMix(L, count, layers, active, frame);
}

int runMixer(lua_State* L) {
	lua_settop(L, 1);
	int n = length(L, lua_upvalueindex(2));
	if (!n) {
		lua_pushnil(L);
		return 1;
	}
	if (n > 65536) return luaL_error(L, "too many animation layers");
	luaL_checkstack(L, n * 2 + 16, "too many animation layers");
	lua_newuserdata(L, n * sizeof(CineLayer));
	lua_pushinteger(L, n);
	lua_pushinteger(L, 0);
	return sampleLayers(L, LUA_OK, 0);
}

int mixer(lua_State* L) {
	auto count = luaL_checkinteger(L, 1);
	luaL_argcheck(L, count > 0 && count <= 4096, 1, "invalid bone count");
	lua_settop(L, 2);
	int n = length(L, 2);
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 2, i);
		lua_getfield(L, 3, "sample");
		luaL_checktype(L, 4, LUA_TFUNCTION);
		if (field(L, 3, "first") > field(L, 3, "last") || field(L, 3, "fade", true) < 0) return luaL_error(L, "invalid layer");
		lua_pop(L, 2);
	}
	lua_pushcclosure(L, runMixer, 2);
	return 1;
}

// Packet layout matches RenderBatchRig on all hosts.
void put32(char* dst, uint32_t v) {
	for (int i = 0; i < 4; ++i)
		dst[i] = char(v >> (8 * i));
}
void putFloat(char* dst, double value) {
	float v = float(value);
	uint32_t bits;
	std::memcpy(&bits, &v, 4);
	put32(dst, bits);
}

struct Goals {
	int count;
	char bytes[8][32];
};

// Slots 1..3: time, pose packet, pending IK records. Each goal has
// three resumable callbacks, evaluated in weight, target, pole order.
int goalStep(lua_State* L, int, lua_KContext ctx) {
	auto goals = static_cast<Goals*>(lua_touserdata(L, 3));
	int list = lua_upvalueindex(2);
	const char* keys[] = {"weight", "target", "pole"};
	int n = length(L, list);
	if (n > 8) return luaL_error(L, "at most eight IK goals");
	for (int step = ctx ? int(ctx) - 1 : 0; step < 3 * n; ++step, ctx = 0) {
		int part = step % 3;
		if (!ctx) {
			if (!part) lua_geti(L, list, step / 3 + 1);
			lua_getfield(L, 4, keys[part]);
			if (lua_isfunction(L, -1)) {
				lua_pushvalue(L, 1);
				lua_callk(L, 1, 1, step + 1, goalStep);
			} else if (!part && lua_isnil(L, -1)) {
				lua_pop(L, 1);
				lua_pushnumber(L, 1);
			}
		}
		auto dst = goals->bytes[goals->count];
		if (!part) {
			double weight = std::clamp(cineNumber(L, 5), 0., 1.);
			if (weight == 0) {
				lua_pop(L, 2);
				step += 2;
				continue;
			}
			lua_getfield(L, 4, "joint");
			put32(dst, uint32_t(luaL_checkinteger(L, -1)));
			lua_pop(L, 1);
			putFloat(dst + 4, weight);
		} else {
			for (int k = 0; k < 3; ++k)
				putFloat(dst + 8 + 12 * (part - 1) + 4 * k, cineAt(L, 5, k + 1));
		}
		lua_pop(L, 1);
		if (part == 2) {
			++goals->count;
			lua_pop(L, 1);
		}
	}
	if (!goals->count && lua_isnil(L, 2)) {
		lua_pushnil(L);
		return 1;
	}
	size_t size = 0;
	const char* pose = lua_tolstring(L, 2, &size);
	luaL_Buffer buf;
	auto total = 8 + size + goals->count * 32;
	char* bytes = luaL_buffinitsize(L, &buf, total);
	put32(bytes, pose ? 1 : 0);
	put32(bytes + 4, goals->count);
	if (pose) std::memcpy(bytes + 8, pose, size);
	std::memcpy(bytes + 8 + size, goals->bytes, goals->count * 32);
	luaL_pushresultsize(&buf, total);
	return 1;
}

int finishRig(lua_State* L, int, lua_KContext) {
	if (length(L, lua_upvalueindex(2)) == 0) {
		if (lua_isnil(L, 2)) return 1;
		lua_pushlstring(L, "\1\0\0\0\0\0\0\0", 8);
		lua_insert(L, 2);
		lua_concat(L, 2);
		return 1;
	}
	auto goals = static_cast<Goals*>(lua_newuserdata(L, sizeof(Goals)));
	goals->count = 0;
	return goalStep(L, LUA_OK, 0);
}

int sampleRig(lua_State* L) {
	lua_settop(L, 1);
	lua_pushvalue(L, lua_upvalueindex(1));
	lua_pushvalue(L, 1);
	lua_callk(L, 1, 1, 0, finishRig);
	return finishRig(L, LUA_OK, 0);
}

int rig(lua_State* L) {
	lua_settop(L, 3);
	emptyDefault(L, 2);
	emptyDefault(L, 3);
	auto count = luaL_checkinteger(L, 1);
	int n = length(L, 3);
	if (n > 8) return luaL_error(L, "at most eight IK goals");
	for (int i = 1; i <= n; ++i) {
		lua_geti(L, 3, i);
		lua_getfield(L, 4, "joint");
		auto j = luaL_checkinteger(L, 5);
		if (j < 2 || j >= count) return luaL_error(L, "invalid end joint");
		lua_pop(L, 2);
	}
	lua_pushcfunction(L, mixer);
	lua_pushvalue(L, 1);
	lua_pushvalue(L, 2);
	lua_call(L, 2, 1);
	lua_pushvalue(L, 3);
	lua_pushcclosure(L, sampleRig, 2);
	return 1;
}

// Retain completed packets until all callbacks have returned. No Lua
// buffer or C++ stack resource spans a possible yield.
int packets(lua_State* L, int, lua_KContext ctx) {
	int n = int(lua_tointeger(L, 3));
	for (int i = ctx ? int(ctx) - 1 : n; i > 0; --i) {
		lua_geti(L, lua_upvalueindex(1), i);
		lua_pushvalue(L, 1);
		lua_callk(L, 1, 1, i, packets);
	}
	size_t tail = 0;
	const char* suffix = luaL_checklstring(L, 2, &tail);
	size_t size = tail + 4 * size_t(n);
	for (int j = 4; j < 4 + n; ++j) {
		if (lua_isnil(L, j)) continue;
		luaL_checktype(L, j, LUA_TSTRING);
		size += lua_rawlen(L, j);
		if (size > UINT32_MAX) return luaL_error(L, "rig packet too large");
	}
	luaL_Buffer buf;
	char* dst = luaL_buffinitsize(L, &buf, size);
	char* directory = dst + size - tail - 4 * n;
	size_t offset = tail + 4 * n;
	for (int i = n; i > 0; --i) {
		size_t bytes = 0;
		auto p = lua_tolstring(L, 4 + n - i, &bytes);
		if (p) {
			std::memcpy(dst, p, bytes);
			dst += bytes;
			offset += bytes;
		}
		put32(directory + 4 * (i - 1), p ? uint32_t(offset) : 0);
	}
	std::memcpy(directory + 4 * n, suffix, tail);
	luaL_pushresultsize(&buf, size);
	return 1;
}

int sampleRigs(lua_State* L) {
	lua_settop(L, 2);
	if (lua_isnil(L, 2)) {
		lua_pop(L, 1);
		lua_pushliteral(L, "");
	}
	int n = length(L, lua_upvalueindex(1));
	luaL_checkstack(L, n + 8, "too many rigs");
	lua_pushinteger(L, n);
	return packets(L, LUA_OK, 0);
}
int rigs(lua_State* L) {
	if (!length(L, 1)) return luaL_error(L, "empty rig list");
	lua_settop(L, 1);
	lua_pushcclosure(L, sampleRigs, 1);
	return 1;
}

int openCine3D(lua_State* L) {
	static const luaL_Reg functions[] = {
		{"track", track}, {"lookAt", cineView}, {"depth", cineDepth},	{"timeline", timeline}, {"mixer", mixer},
		{"rig", rig},	  {"rigs", rigs},		{"material", material}, {"director", director}, {nullptr, nullptr}};
	luaL_newlib(L, functions);
	return 1;
}
} // namespace
void registerCinePose(lua_State* L) {
	tolua_function(L, "_cineClip", cineClip);
	tolua_function(L, "_cineMix", cineMix);
	luaL_getsubtable(L, LUA_REGISTRYINDEX, LUA_PRELOAD_TABLE);
	lua_pushcfunction(L, openCine3D);
	lua_setfield(L, -2, "Cine3D");
	lua_pop(L, 1);
}

NS_DORA_END
