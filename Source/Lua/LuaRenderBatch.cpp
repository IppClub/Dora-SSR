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

#include "Basic/Content.h"
#include "Cache/TextureCache.h"
#include "Lua/LuaBinding.h"
#include "Lua/LuaEngine.h"
#include "Lua/LuaManual.h"
#include "Render/RenderBatch.h"

NS_DORA_BEGIN
namespace {
constexpr const char* BatchType = "Dora.RenderBatch";
Gpu::Batch*& slot(lua_State* L) {
	return *static_cast<Gpu::Batch**>(luaL_checkudata(L, 1, BatchType));
}

int batchClose(lua_State* L) {
	auto& batch = slot(L);
	delete batch;
	batch = nullptr;
	return 0;
}

int batchInfo(lua_State* L) {
	auto batch = slot(L);
	luaL_argcheck(L, batch, 1, "Batch closed");
	lua_pushinteger(L, batch->frameCount());
	lua_pushinteger(L, batch->width);
	lua_pushinteger(L, batch->height);
	return 3;
}

int batchPrepare(lua_State* L) {
	auto batch = slot(L);
	luaL_argcheck(L, batch, 1, "Batch closed");
	auto count = luaL_optinteger(L, 2, 8);
	luaL_argcheck(L, count > 0 && count <= UINT32_MAX, 2, "Expected a positive number of programs");
	try {
		lua_pushnumber(L, batch->prepare(static_cast<uint32_t>(count)));
		return 1;
	} catch (const std::exception& e) {
		lua_pushstring(L, e.what());
	}
	return lua_error(L);
}

Gpu::Reader binaryInput(lua_State* L, int index) {
	if (lua_isnoneornil(L, index)) return {nullptr, 0};
	luaL_checktype(L, index, LUA_TSTRING);
	size_t size;
	auto data = lua_tolstring(L, index, &size);
	luaL_argcheck(L, size % 4 == 0, index, "Expected packed float32 data");
	return {reinterpret_cast<const uint8_t*>(data), size};
}

int batchSubmit(lua_State* L) {
	auto batch = slot(L);
	luaL_argcheck(L, batch, 1, "Batch closed");
	auto index = luaL_checkinteger(L, 2);
	luaL_argcheck(L, index >= 0 && size_t(index) < batch->frameCount(), 2, "Draw list out of bounds");
	float x = static_cast<float>(luaL_optnumber(L, 3, 0)), y = static_cast<float>(luaL_optnumber(L, 4, 0));
	auto inputs = binaryInput(L, 6);
	float transforms[16 * 16];
	size_t n = 0;
	if (!lua_isnoneornil(L, 5)) {
		luaL_checktype(L, 5, LUA_TTABLE);
		n = lua_rawlen(L, 5);
		luaL_argcheck(L, n <= 256 && n % 16 == 0, 5, "Expected up to 16 matrices");
		for (size_t i = 0; i < n; ++i) {
			lua_rawgeti(L, 5, i + 1);
			transforms[i] = static_cast<float>(luaL_checknumber(L, -1));
			lua_pop(L, 1);
			luaL_argcheck(L, std::isfinite(transforms[i]), 5, "Invalid transform");
		}
	}
	try {
		auto draws = batch->submit(static_cast<uint32_t>(index), x, y, {transforms, n / 16, inputs});
		tolua_pushobject(L, batch->targets.output());
		lua_pushinteger(L, draws);
		return 2;
	} catch (const std::exception& e) {
		lua_pushstring(L, e.what());
	}
	return lua_error(L);
}
} // namespace

int RenderBatch_load(lua_State* L) {
	size_t n, m;
	auto file = luaL_checklstring(L, 1, &n);
	auto prefix = luaL_checklstring(L, 2, &m);
	auto generated = binaryInput(L, 3);
	auto out = static_cast<Gpu::Batch**>(lua_newuserdata(L, sizeof(Gpu::Batch*)));
	*out = nullptr;
	if (luaL_newmetatable(L, BatchType)) {
		const luaL_Reg methods[] = {{"info", batchInfo}, {"prepare", batchPrepare}, {"submit", batchSubmit}, {"close", batchClose}, {"__gc", batchClose}, {nullptr, nullptr}};
		luaL_setfuncs(L, methods, 0);
		lua_pushvalue(L, -1);
		lua_setfield(L, -2, "__index");
		lua_pushboolean(L, 0);
		lua_setfield(L, -2, "__metatable");
	}
	lua_setmetatable(L, -2);
	try {
		auto name = std::string(prefix, m) + Gpu::Batch::variant();
		auto [binary, bytes] = SharedContent.load(name);
		if (!binary || !bytes) throw std::runtime_error("Missing shader package " + name);
		auto [data, length] = SharedContent.load({file, n});
		Gpu::check(data && length, "Cannot read render batch");
		auto batch = std::make_unique<Gpu::Batch>();
		batch->load(std::move(data), length, {binary.get(), size_t(bytes)}, generated);
		*out = batch.release();
		return 1;
	} catch (const std::exception& e) {
		lua_pushnil(L);
		lua_pushstring(L, e.what());
	}
	return 2;
}

NS_DORA_END
