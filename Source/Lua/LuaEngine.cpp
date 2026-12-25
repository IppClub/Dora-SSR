/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Basic/Application.h"
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
#include "Basic/WindowsRenderer.h"
#elif BX_PLATFORM_ANDROID
#include "SDL.h"
#endif
#if BX_PLATFORM_ANDROID || (defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND))
#include "Godot/GodotRuntime.h"
#endif
#include "Lua/BuiltinModules.h"
#include "Lua/LuaEngine.h"
#if BX_PLATFORM_EMSCRIPTEN
#include <emscripten.h>
#endif

#include "Common/Async.h"
#include "Basic/Content.h"
#include "Http/XrtNetwork.h"
#include "Lua/LuaBinding.h"
#include "Lua/LuaFromXml.h"
#include "Lua/LuaHandler.h"
#include "Lua/LuaManual.h"
#include "Cache/TextureCache.h"
#include "Input/Controller.h"
#if !BX_PLATFORM_EMSCRIPTEN
#include "Cache/QrImage.h"
#include "Cache/JpegEncoder.h"
#include "Lua/LuaRemixVoice.h"
namespace Dora { int luaopen_dora_motion(lua_State* L); }
#endif
#include "Node/Node.h"
#include "Support/Value.h"

#include "Lua/Xml/DoraTag.h"
#include "Lua/Xml/XmlResolver.h"
#include "3rdParty/LuaSocket/LuaScripts.h"
#include "yarnflow/yarn_compiler.h"

#include <array>
#include <chrono>
#include <cstring>

#if defined(__GLIBC__)
#include <malloc.h>
#endif

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID
#include <random>
#endif

extern "C" {
int luaopen_yue(lua_State* L);
int luaopen_colibc_json(lua_State* L);
int luaopen_mime_core(lua_State* L);
#if !BX_PLATFORM_EMSCRIPTEN
int luaopen_socket_core(lua_State* L);
#endif
} // extern "C"

#if !BX_PLATFORM_EMSCRIPTEN
int luaopen_dora_game_package(lua_State* L);
#endif
#if BX_PLATFORM_ANDROID
int doraAndroidExportGame(lua_State* state);
int doraAndroidHasExportTemplate(lua_State* state);
#endif

NS_DORA_BEGIN

int RenderBatch_load(lua_State* L);
void registerCinePose(lua_State* L);

int LuaEngine::_callFromLua = 0;

static void pushYue(lua_State* L, String name) {
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "yue"); // package loaded yue
	lua_pushlstring(L, name.begin(), name.size()); // package loaded yue name
	lua_gettable(L, -2); // loaded[name], package loaded yue item
	lua_insert(L, -4); // item package loaded yue
	lua_pop(L, 3); // item
}


static void pushOptions(lua_State* L, int lineOffset) {
	lua_newtable(L);
	lua_pushliteral(L, "lint_global");
	lua_pushboolean(L, 0);
	lua_rawset(L, -3);
	lua_pushliteral(L, "implicit_return_root");
	lua_pushboolean(L, 1);
	lua_rawset(L, -3);
	lua_pushliteral(L, "reserve_line_number");
	lua_pushboolean(L, 1);
	lua_rawset(L, -3);
	lua_pushliteral(L, "space_over_tab");
	lua_pushboolean(L, 0);
	lua_rawset(L, -3);
	lua_pushliteral(L, "same_module");
	lua_pushboolean(L, 1);
	lua_rawset(L, -3);
	lua_pushliteral(L, "line_offset");
	lua_pushinteger(L, lineOffset);
	lua_rawset(L, -3);
}

static int dora_print(lua_State* L) {
	int nargs = lua_gettop(L);
	lua_getglobal(L, "tostring");
	int funcIndex = lua_gettop(L);
	std::string t;
	for (int i = 1; i <= nargs; i++) {
		lua_pushvalue(L, funcIndex);
		lua_pushvalue(L, i);
		lua_call(L, 1, 1);
		t += tolua_toslice(L, -1, nullptr).toString();
		lua_pop(L, 1);
		if (i != nargs) t += '\t';
	}
	lua_settop(L, nargs);
	LogInfoThreaded(t);
	return 0;
}

static int dora_trace_back(lua_State* L) {
	// Error values may be tables (for example TypeScript Error). Protect their
	// __tostring too: a broken error formatter must not panic the host runtime.
	lua_pushcfunction(L, [](lua_State* state) -> int {
		luaL_tolstring(state, 1, nullptr);
		return 1;
	});
	lua_pushvalue(L, -2);
	const int formatted = lua_pcall(L, 1, 1, 0);
	const char* text = formatted == LUA_OK ? lua_tostring(L, -1) : nullptr;
	if (!text) {
		lua_pushliteral(L, "Lua error (message formatting failed)");
		text = lua_tostring(L, -1);
	}
	// Use the runtime's source-mapped traceback while the failing frames remain
	// available. Protect lookups and formatting, retaining the native fallback.
	lua_pushcfunction(L, [](lua_State* state) -> int {
		lua_getglobal(state, "debug");
		lua_getfield(state, -1, "traceback");
		lua_pushvalue(state, 1);
		lua_pushinteger(state, 2);
		lua_call(state, 2, 1);
		return 1;
	});
	lua_pushvalue(L, -2);
	const int traced = lua_pcall(L, 1, 1, 0);
	if (traced != LUA_OK || lua_type(L, -1) != LUA_TSTRING) {
		lua_pop(L, 1);
		luaL_traceback(L, L, text, 1);
	}
	auto message = tolua_toslice(L, -1, nullptr).toString();
#if BX_PLATFORM_EMSCRIPTEN
	// Startup can fail before another logic frame drains the native log queue.
	// Deliver diagnostics before the lifecycle fault removes this runtime page.
	MAIN_THREAD_EM_ASM({
		const message = '[error] ' + UTF8ToString($0);
		const output = Object.getOwnPropertyDescriptor(Module, 'print')?.value;
		if (typeof output === 'function') output(message);
		else console.log(message);
	}, message.c_str());
#else
	LogErrorThreaded(message);
#endif
	// Lua callbacks can fail after an entrypoint has already returned successfully.
	// Defer the notification so system UI can recover after the error stack unwinds.
	SharedApplication.invokeInLogic([message = std::move(message)]() {
		Event::send("ScriptError"_slice, message);
	});
	return 1;
}

static int dora_builtin_lua_loader(lua_State* L) {
	auto data = static_cast<const char*>(lua_touserdata(L, lua_upvalueindex(1)));
	auto size = s_cast<size_t>(lua_tointeger(L, lua_upvalueindex(2)));
	auto chunkName = lua_tostring(L, lua_upvalueindex(3));
	const bool hasModuleName = !lua_isnone(L, 1);
	lua_settop(L, hasModuleName ? 1 : 0);
	if (luaL_loadbufferx(L, data, size, chunkName, "t") != LUA_OK) {
		return lua_error(L);
	}
	if (hasModuleName) {
		lua_pushvalue(L, 1);
	}
	lua_call(L, hasModuleName ? 1 : 0, LUA_MULTRET);
	if (hasModuleName) lua_remove(L, 1);
	return lua_gettop(L);
}

static void dora_preload_lua_module(lua_State* L, const DoraLuaSocketScripts::Script& script) {
	lua_getglobal(L, "package");
	lua_getfield(L, -1, "preload");
	lua_pushlightuserdata(L, const_cast<unsigned char*>(script.data));
	lua_pushinteger(L, s_cast<lua_Integer>(script.size));
	lua_pushstring(L, script.chunkName);
	lua_pushcclosure(L, dora_builtin_lua_loader, 3);
	lua_setfield(L, -2, script.module);
	lua_pop(L, 2);
}

static int dora_https_request(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);

	lua_getfield(L, 1, "url");
	std::string requestUrl(luaL_checkstring(L, -1));
	lua_pop(L, 1);
	lua_getfield(L, 1, "method");
	std::string requestMethod(lua_isnil(L, -1) ? "GET" : luaL_checkstring(L, -1));
	lua_pop(L, 1);

	const char* body = nullptr;
	size_t bodyLen = 0;
	lua_getfield(L, 1, "body");
	if (!lua_isnil(L, -1)) body = luaL_checklstring(L, -1, &bodyLen);
	std::string requestBody(body ? std::string(body, bodyLen) : std::string());
	lua_pop(L, 1);

	double timeoutSeconds = 60.0;
	lua_getfield(L, 1, "timeout");
	if (!lua_isnil(L, -1)) timeoutSeconds = luaL_checknumber(L, -1);
	lua_pop(L, 1);
	timeoutSeconds = std::max(0.0, std::min(timeoutSeconds,
		static_cast<double>(std::numeric_limits<unsigned int>::max()) / 1000.0));
	const auto timeoutMs = s_cast<unsigned int>(timeoutSeconds * 1000.0);

	bool verifyPeer = false;
	lua_getfield(L, 1, "verify");
	if (lua_isboolean(L, -1)) {
		verifyPeer = lua_toboolean(L, -1) != 0;
	} else if (lua_isstring(L, -1)) {
		verifyPeer = std::string_view(lua_tostring(L, -1)) == "peer";
	}
	lua_pop(L, 1);

	std::vector<std::string> headerNames;
	std::vector<std::string> headerValues;
	lua_getfield(L, 1, "headers");
	if (!lua_isnil(L, -1)) {
		luaL_checktype(L, -1, LUA_TTABLE);
		lua_pushnil(L);
		while (lua_next(L, -2) != 0) {
			size_t valueLen = 0;
			const char* name = luaL_checkstring(L, -2);
			const char* value = luaL_tolstring(L, -1, &valueLen);
			headerNames.emplace_back(name);
			headerValues.emplace_back(value, valueLen);
			lua_pop(L, 2);
		}
	}
	lua_pop(L, 1);

	std::vector<const char*> headerNameViews;
	std::vector<const char*> headerValueViews;
	headerNameViews.reserve(headerNames.size());
	headerValueViews.reserve(headerValues.size());
	for (size_t i = 0; i < headerNames.size(); ++i) {
		headerNameViews.push_back(headerNames[i].c_str());
		headerValueViews.push_back(headerValues[i].c_str());
	}

	DoraXrtHttpResponse response{};
	const int status = DoraXrtHttpExecute(
		requestMethod.c_str(), requestUrl.c_str(),
		headerNameViews.data(), headerValueViews.data(), headerNameViews.size(),
		body ? requestBody.data() : nullptr, bodyLen, timeoutMs, verifyPeer ? 1 : 0,
		nullptr, nullptr, &response);
	if (status != 0) {
		lua_pushnil(L);
		lua_pushstring(L, DoraXrtHttpStatusName(status));
		DoraXrtHttpResponseFree(&response);
		return 2;
	}

	lua_pushlstring(L, response.body ? response.body : "", response.bodyLen);
	lua_pushinteger(L, response.statusCode);
	lua_createtable(L, 0, s_cast<int>(response.headerCount));
	for (size_t i = 0; i < response.headerCount; ++i) {
		std::string name = response.headers[i].name ? response.headers[i].name : "";
		for (char& c : name) c = s_cast<char>(std::tolower(s_cast<unsigned char>(c)));
		lua_getfield(L, -1, name.c_str());
		if (lua_isstring(L, -1)) {
			size_t previousLen = 0;
			const char* previous = lua_tolstring(L, -1, &previousLen);
			std::string combined(previous, previousLen);
			combined += ", ";
			combined += response.headers[i].value ? response.headers[i].value : "";
			lua_pop(L, 1);
			lua_pushlstring(L, combined.data(), combined.size());
		} else {
			lua_pop(L, 1);
			lua_pushstring(L, response.headers[i].value ? response.headers[i].value : "");
		}
		lua_setfield(L, -2, name.c_str());
	}
	lua_pushstring(L, response.statusLine ? response.statusLine : "");
	DoraXrtHttpResponseFree(&response);
	return 4;
}

static int luaopen_dora_https(lua_State* L) {
	lua_createtable(L, 0, 1);
	lua_pushcfunction(L, dora_https_request);
	lua_setfield(L, -2, "request");
	return 1;
}

static constexpr std::string_view bit32Source = R"lua(
local mask = 0xffffffff
local function integer(value, level)
	if type(value) ~= "number" then
		error("number expected, got " .. type(value), level or 3)
	end
	local result = math.tointeger(value)
	if result == nil then
		result = math.modf(value)
	end
	return result
end
local function normalize(value)
	return integer(value, 4) & mask
end
local function displacement(value)
	return integer(value, 4)
end
local bit32 = {}
function bit32.arshift(value, disp)
	value, disp = normalize(value), displacement(disp)
	if disp < 0 then
		if disp <= -32 then return 0 end
		return (value << -disp) & mask
	end
	if disp >= 32 then return value >= 0x80000000 and mask or 0 end
	if value >= 0x80000000 then value = value - 0x100000000 end
	return (value >> disp) & mask
end
function bit32.band(...)
	local result = mask
	for index = 1, select("#", ...) do result = result & normalize(select(index, ...)) end
	return result
end
function bit32.bnot(value) return (~normalize(value)) & mask end
function bit32.bor(...)
	local result = 0
	for index = 1, select("#", ...) do result = result | normalize(select(index, ...)) end
	return result
end
function bit32.btest(...) return bit32.band(...) ~= 0 end
function bit32.bxor(...)
	local result = 0
	for index = 1, select("#", ...) do result = result ~ normalize(select(index, ...)) end
	return result
end
local function fieldrange(field, width)
	field = displacement(field)
	width = width == nil and 1 or displacement(width)
	if field < 0 then error("field cannot be negative", 4) end
	if width <= 0 then error("width must be positive", 4) end
	if field + width > 32 then error("trying to access non-existent bits", 4) end
	return field, width
end
function bit32.extract(value, field, width)
	field, width = fieldrange(field, width)
	local fieldmask = width == 32 and mask or ((1 << width) - 1)
	return (normalize(value) >> field) & fieldmask
end
function bit32.replace(value, replacement, field, width)
	field, width = fieldrange(field, width)
	local fieldmask = width == 32 and mask or ((1 << width) - 1)
	local shifted = (fieldmask << field) & mask
	return ((normalize(value) & ~shifted) | ((normalize(replacement) & fieldmask) << field)) & mask
end
function bit32.lrotate(value, disp)
	value, disp = normalize(value), displacement(disp) % 32
	if disp == 0 then return value end
	return ((value << disp) | (value >> (32 - disp))) & mask
end
function bit32.lshift(value, disp)
	value, disp = normalize(value), displacement(disp)
	if disp < 0 then return bit32.rshift(value, -disp) end
	if disp >= 32 then return 0 end
	return (value << disp) & mask
end
function bit32.rrotate(value, disp) return bit32.lrotate(value, -displacement(disp)) end
function bit32.rshift(value, disp)
	value, disp = normalize(value), displacement(disp)
	if disp < 0 then return bit32.lshift(value, -disp) end
	if disp >= 32 then return 0 end
	return value >> disp
end
return bit32
)lua";

#if !BX_PLATFORM_EMSCRIPTEN
// Archives, symlinks and editable installs still use the per-user copy.
static int dora_installed_web_root(lua_State* L) {
	const auto& assets = SharedContent.getAssetPath();
	const auto web = assets + "/www";
	if (!Content::isInstalledAsset(assets, true) || !Content::isInstalledAsset(web, true)
		|| (!Content::isInstalledAsset(web + "/index.html", false) && !Content::isInstalledAsset(web + "/index.html.gz", false))) return 0;
	lua_pushlstring(L, web.data(), web.size());
	return 1;
}

// Private Web IDE helper. A separate synchronous Content request per file
// wakes the I/O worker hundreds of times for a single compiler snapshot.
static int dora_read_compiler_files(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTABLE);
	luaL_checktype(L, 2, LUA_TTABLE);
	const lua_Integer first = luaL_checkinteger(L, 3);
	const lua_Integer length = s_cast<lua_Integer>(lua_rawlen(L, 1));
	luaL_argcheck(L, first >= 1 && first <= length, 3, "invalid file index");
	struct File {
		Slice path;
		OwnArray<uint8_t> bytes;
		int64_t size = 0;
	};
	std::array<File, 32> files;
	const auto count = std::min(files.size(), s_cast<size_t>(length - first + 1));
	// The input table keeps the original path strings alive for this
	// synchronous call. No Lua API is used on the I/O thread.
	for (size_t i = 0; i < count; ++i) {
		lua_rawgeti(L, 1, first + s_cast<lua_Integer>(i));
		if (lua_type(L, -1) == LUA_TSTRING) files[i].path = tolua_toslice(L, -1, nullptr);
		lua_pop(L, 1);
	}
	size_t read = 0;
	auto& content = SharedContent;
	content.getThread()->runInMainSync([&]() {
		// Bound temporary buffers and give the scheduler a chance to yield
		// between batches, including on slow flash storage.
		const auto until = std::chrono::steady_clock::now() + std::chrono::milliseconds(2);
		int64_t bytes = 0;
		do {
			auto& file = files[read++];
			file.bytes.reset(content.loadUnsafe(file.path, file.size));
			bytes += file.size;
		} while (read < count && bytes < 1024 * 1024 && std::chrono::steady_clock::now() < until);
	});
	for (size_t i = 0; i < read; ++i) {
		const auto& file = files[i];
		if (file.path.empty()) continue;
		lua_rawgeti(L, 1, first + s_cast<lua_Integer>(i));
		lua_pushvalue(L, -1);
		lua_rawget(L, 2);
		size_t size = 0;
		const char* previous = lua_type(L, -1) == LUA_TSTRING ? lua_tolstring(L, -1, &size) : nullptr;
		const bool same = file.bytes && previous && size == s_cast<size_t>(file.size)
			&& std::memcmp(previous, file.bytes.get(), size) == 0;
		lua_pop(L, same ? 2 : 1);
		if (same) continue;
		if (file.bytes) lua_pushlstring(L, r_cast<const char*>(file.bytes.get()), s_cast<size_t>(file.size));
		else lua_pushboolean(L, 0);
		lua_rawset(L, 2);
	}
	lua_pushinteger(L, first + s_cast<lua_Integer>(read));
	return 1;
}

#if BX_PLATFORM_ANDROID
// The SDL window is created before Lua starts. Keep the existing Vulkan
// opt-in marker and distinguish explicit GLES from the platform default.
static int dora_android_renderer(lua_State* state) {
	static const auto root = [] {
		const auto path = SDL_GetAndroidExternalStoragePath();
		return path ? std::string(path) : std::string();
	}();
	if (root.empty()) return 0;
	static const auto vk = root + "/use-vulkan";
	static const auto gl = root + "/use-gles";
	constexpr bool supportsVulkan = sizeof(void*) == 8;
	static std::string preference = supportsVulkan && SDL_GetPathInfo(vk.c_str(), nullptr)
		? "vulkan" : SDL_GetPathInfo(gl.c_str(), nullptr) ? "gles" : "auto";
	if (lua_gettop(state) > 0) {
		const std::string value = luaL_checkstring(state, 1);
		auto marker = [](const std::string& path, bool enabled) {
			if (enabled) return SDL_SaveFile(path.c_str(), "1", 1);
			return !SDL_GetPathInfo(path.c_str(), nullptr) || SDL_RemovePath(path.c_str());
		};
		const bool valid = value == "auto" || value == "gles" || (supportsVulkan && value == "vulkan");
		const bool saved = valid && marker(gl, value == "gles") && marker(vk, value == "vulkan");
		if (saved) preference = value;
		lua_pushboolean(state, saved);
		return 1;
	}
	lua_pushstring(state, preference.c_str());
	lua_pushstring(state, bgfx::getRendererType() == bgfx::RendererType::Vulkan ? "Vulkan" : "OpenGL ES");
	lua_pushstring(state, activeGodotRenderingMethod());
	lua_pushboolean(state, supportsVulkan);
	return 4;
}
#endif

// Keep the native compiler inventory stable. Only dual-backend Windows builds return a preference.
static int dora_windows_renderer(lua_State* state) {
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
	lua_pushstring(state, WindowsRenderer::name(WindowsRenderer::startupPreference));
	lua_pushstring(state, bgfx::getRendererName(bgfx::getRendererType()));
	lua_pushstring(state, activeGodotRenderingMethod());
	return 3;
#else
	DORA_UNUSED_PARAM(state);
	return 0;
#endif
}

static int dora_new_game_id(lua_State* L) {
	try {
		std::random_device random;
		constexpr char hex[] = "0123456789abcdef";
		char id[32];
		for (size_t offset = 0; offset < sizeof(id); offset += 8) {
			auto value = random();
			for (size_t i = 0; i < 8; ++i) {
				id[offset + i] = hex[value & 15];
				value >>= 4;
			}
		}
		lua_pushlstring(L, id, sizeof(id));
		return 1;
	} catch (...) {
		return luaL_error(L, "could not generate a game ID");
	}
}

#endif

static void checkPixels(lua_State* L, size_t size, bool allowGray = false) {
	auto w = luaL_checkinteger(L, 2), h = luaL_checkinteger(L, 3);
	luaL_argcheck(L, w > 0 && w <= 2048, 2, "invalid width");
	luaL_argcheck(L, h > 0 && h <= 2048 && w * h <= 2097152, 3, "invalid height");
	auto count = static_cast<size_t>(w * h);
	luaL_argcheck(L, size == count * 4 || (allowGray && size == count), 1, "invalid pixel buffer length");
}

static int fromRgba(lua_State* L) {
	size_t size;
	const char* bytes = luaL_checklstring(L, 1, &size);
	checkPixels(L, size);
	auto w = static_cast<uint16_t>(lua_tointeger(L, 2)), h = static_cast<uint16_t>(lua_tointeger(L, 3));
	if (auto texture = Texture2D::fromRgba(bytes, size, w, h)) tolua_pushobject(L, texture);
	else lua_pushnil(L);
	return 1;
}

static int getControllerIds(lua_State* L) {
	auto ids = SharedController.getControllerIds();
	lua_createtable(L, s_cast<int>(ids.size()), 0);
	lua_Integer index = 1;
	for (auto id : ids) {
		lua_pushinteger(L, id);
		lua_rawseti(L, -2, index++);
	}
	return 1;
}

static int updateRgba(lua_State* L) {
	tolua_Error err;
	luaL_argcheck(L, tolua_isusertype(L, 1, "Texture2D"_slice, 0, &err), 1, "expected Texture2D");
	auto self = r_cast<Texture2D*>(tolua_tousertype(L, 1, nullptr));
	size_t size;
	auto data = luaL_checklstring(L, 2, &size);
	lua_pushboolean(L, self && self->update(data, size));
	return 1;
}

#if !BX_PLATFORM_EMSCRIPTEN
static int decodePng(lua_State* L) {
	size_t size;
	const auto bytes = luaL_checklstring(L, 1, &size);
	luaL_argcheck(L, size <= (8u << 20), 1, "PNG exceeds 8 MiB");
	luaL_checktype(L, 2, LUA_TFUNCTION);
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 2)));
	SharedTextureCache.decodeAsync(std::string(bytes, size), [handler](Texture2D* texture) {
		auto state = SharedLuaEngine.getState();
		if (texture) tolua_pushobject(state, texture);
		else lua_pushnil(state);
		SharedLuaEngine.executeFunction(handler->get(), 1);
	});
	return 0;
}

using PixelOperation = std::string (*)(const std::string&, int, int);

static void pushBytes(lua_State* L, const std::string& data) {
	if (data.empty()) lua_pushnil(L);
	else lua_pushlstring(L, data.data(), data.size());
}

static int processPixels(lua_State* L, PixelOperation operation, bool allowGray) {
	size_t size;
	const char* bytes = luaL_checklstring(L, 1, &size);
	checkPixels(L, size, allowGray);
	int w = static_cast<int>(lua_tointeger(L, 2)), h = static_cast<int>(lua_tointeger(L, 3));
	if (lua_isnoneornil(L, 4)) {
		pushBytes(L, operation(std::string(bytes, size), w, h));
		return 1;
	}
	luaL_checktype(L, 4, LUA_TFUNCTION);
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 4)));
	SharedAsyncThread.run([data = std::string(bytes, size), w, h, operation] {
		return Values::alloc(operation(data, w, h));
	}, [handler](Own<Values> result) {
		std::string payload;
		result->get(payload);
		pushBytes(SharedLuaEngine.getState(), payload);
		SharedLuaEngine.executeFunction(handler->get(), 1);
	});
	return 0;
}

static int luaopen_dora_codec(lua_State* L) {
	const luaL_Reg functions[] = {
		{"decodeImage", decodePng},
		{"decodeQR", [](lua_State* L) { return processPixels(L, decodeQr, true); }},
		{"encodeJpeg", [](lua_State* L) { return processPixels(L, encodeJpeg, false); }},
		{nullptr, nullptr}};
	luaL_newlib(L, functions);
	return 1;
}

static int hmacSha256(lua_State* L) {
	size_t keySize, dataSize;
	const char* key = luaL_checklstring(L, 1, &keySize);
	const char* data = luaL_checklstring(L, 2, &dataSize);
	char digest[65];
	if (!DoraXrtHmacSha256Hex(key, keySize, data, dataSize, digest))
		return luaL_error(L, "HMAC-SHA256 failed");
	lua_pushlstring(L, digest, 64);
	return 1;
}

static int luaopen_dora_crypto(lua_State* L) {
	const luaL_Reg functions[] = {{"hmacSha256", hmacSha256}, {nullptr, nullptr}};
	luaL_newlib(L, functions);
	return 1;
}
#endif

static int dora_open_bit32(lua_State* L) {
	if (luaL_loadbufferx(L, bit32Source.data(), bit32Source.size(), "@dora-builtin/bit32.lua", "t") != LUA_OK) {
		return lua_error(L);
	}
	lua_call(L, 0, 1);
	return 1;
}

static int dora_register_builtin_modules(lua_State* L) {
#if !BX_PLATFORM_EMSCRIPTEN
	luaL_getsubtable(L, LUA_REGISTRYINDEX, LUA_LOADED_TABLE);
#if BX_PLATFORM_ANDROID
	lua_pushcfunction(L, dora_android_renderer);
	lua_setfield(L, -2, "dora.android_renderer");
#endif
	lua_pushcfunction(L, dora_windows_renderer);
	lua_setfield(L, -2, "dora.windows_renderer");
	lua_pushcfunction(L, dora_new_game_id);
	lua_setfield(L, -2, "dora.new_game_id");
	lua_pushcfunction(L, dora_read_compiler_files);
	lua_setfield(L, -2, "dora.read_compiler_files");
	lua_pushcfunction(L, dora_installed_web_root);
	lua_setfield(L, -2, "dora.installed_web_root");
#if defined(__GLIBC__)
	// Called once after the last IDE releases its snapshot in the idle launcher.
	lua_pushcfunction(L, [](lua_State*) {
		malloc_trim(0);
		return 0;
	});
	lua_setfield(L, -2, "dora.trim_compiler_cache");
#endif
	lua_pop(L, 1);
#endif
#if BX_PLATFORM_ANDROID
	luaL_getsubtable(L, LUA_REGISTRYINDEX, LUA_LOADED_TABLE);
	lua_pushcfunction(L, doraAndroidExportGame);
	lua_setfield(L, -2, "dora.android_game_export");
	lua_pushcfunction(L, doraAndroidHasExportTemplate);
	lua_setfield(L, -2, "dora.android_has_export_template");
	lua_pop(L, 1);
#endif
#define DORA_LUA_MODULE(name, loader, global) \
	luaL_requiref(L, name, loader, global); \
	lua_pop(L, 1);
#if BX_PLATFORM_EMSCRIPTEN
#define DORA_NATIVE_LUA_MODULE(name, loader, global)
#else
#define DORA_NATIVE_LUA_MODULE(name, loader, global) DORA_LUA_MODULE(name, loader, global)
#endif
#include "Lua/BuiltinModuleProviders.inc"
#undef DORA_NATIVE_LUA_MODULE
#undef DORA_LUA_MODULE
	for (const auto& script : DoraLuaSocketScripts::scripts) {
		dora_preload_lua_module(L, script);
	}
	return 0;
}

bool dora_open_builtin_modules(lua_State* L, std::string& error) {
	const int top = lua_gettop(L);
	lua_pushcfunction(L, dora_register_builtin_modules);
	if (lua_pcall(L, 0, 0, 0) != LUA_OK) {
		error = lua_tostring(L, -1);
		lua_settop(L, top);
		return false;
	}
	lua_settop(L, top);
	error.clear();
	return true;
}

#if BX_PLATFORM_EMSCRIPTEN && defined(DORA_WEB_STUDIO_AGENT_HOST)
// This build is a trusted host, not a public project runtime. Never put keys in
// the payload or enable this callback in an instance executing project scripts.
static int dora_studio_agent_emit(lua_State* L) {
	size_t size = 0;
	const char* payload = luaL_checklstring(L, 1, &size);
	if (size > 1024 * 1024) return luaL_error(L, "Studio Agent payload exceeds limit");
	const int delivered = MAIN_THREAD_EM_ASM_INT({
		try {
			const receive = Module['doraStudioAgentEvent'];
			if (typeof receive !== 'function') return 0;
			receive(UTF8ToString($0, $1));
			return 1;
		} catch (_) { return 0; }
	}, payload, size);
	lua_pushboolean(L, delivered != 0);
	return 1;
}

// Copy on the calling thread; inspect the Lua state only on the logic queue.
// The trusted bootstrap installs the fixed protocol handler. This does not eval code.
extern "C" EMSCRIPTEN_KEEPALIVE void dora_web_agent_request(const char* payload) {
	if (!payload) return;
	size_t size = 0;
	while (size <= 1024 * 1024 && payload[size] != '\0') ++size;
	if (size > 1024 * 1024) return;
	std::string request(payload, size);
	SharedApplication.invokeInLogic([request = std::move(request)]() {
		auto L = SharedLuaEngine.getState();
		const int top = lua_gettop(L);
		lua_getglobal(L, "_studio_agent_request");
		if (lua_isfunction(L, -1)) {
			lua_pushlstring(L, request.data(), request.size());
			if (lua_pcall(L, 1, 0, 0) != LUA_OK) {
				// Do not put payloads or host secrets in engine logs.
				LogError("Studio Agent request handler failed");
			}
		}
		lua_settop(L, top);
	});
}
#endif

#ifdef DORA_WEB_MINIMAL
static int dora_web_node_slot(lua_State* L) {
	Node* self = r_cast<Node*>(tolua_tousertype(L, 1, nullptr));
	if (!self) return luaL_error(L, "invalid self in Node.slot");
	size_t nameSize = 0;
	const char* name = luaL_checklstring(L, 2, &nameSize);
	if (lua_isfunction(L, 3)) {
		self->slot(Slice{name, nameSize}, LuaFunction<void>(tolua_ref_function(L, 3)));
		return 0;
	}
	if (lua_isnil(L, 3)) {
		self->slot(Slice{name, nameSize}, nullptr);
		return 0;
	}
	return luaL_error(L, "Node.slot expects a callback or nil");
}

static int dora_web_load_file(lua_State* L, String filename) {
	AssertIf(filename.empty(), "passing empty filename string to lua loader.");
	std::string targetFile = filename.toString();
	auto extension = Path::getExt(targetFile);
	if (extension.empty()) {
		targetFile += ".lua";
	} else if (extension != "lua") {
		return luaL_error(L, "Web minimal profile only loads Lua modules: %s", targetFile.c_str());
	}
	auto fullPath = SharedContent.getModulePath(targetFile);
	if (fullPath.empty()) {
		fullPath = SharedContent.getModulePath("/builtin/Script/Lib/"s + targetFile);
	}
	if (fullPath.empty()) {
		auto message = "no file '"s + targetFile + '\'';
		lua_pushlstring(L, message.c_str(), message.size());
		return 1;
	}
	auto data = SharedContent.load(fullPath);
	if (!data.first || data.second == 0) {
		return luaL_error(L, "failed to load Lua file: %s", targetFile.c_str());
	}
	if (luaL_loadbuffer(L, r_cast<char*>(data.first.get()), data.second, targetFile.c_str()) != LUA_OK) {
		return lua_error(L);
	}
	return 1;
}

static int dora_web_load_file(lua_State* L) {
	size_t size = 0;
	const char* filename = luaL_checklstring(L, 1, &size);
	return dora_web_load_file(L, Slice{filename, size});
}

static int dora_web_do_file(lua_State* L) {
	size_t size = 0;
	const char* filename = luaL_checklstring(L, 1, &size);
	dora_web_load_file(L, Slice{filename, size});
	if (!lua_isfunction(L, -1)) return luaL_error(L, "%s", lua_tostring(L, -1));
	lua_call(L, 0, LUA_MULTRET);
	return lua_gettop(L) - 1;
}

static int dora_web_loader(lua_State* L) {
	size_t size = 0;
	const char* module = luaL_checklstring(L, 1, &size);
	Slice filename{module, size};
	std::string modulePath;
	bool convertToPath = true;
	for (auto ch : filename) {
		if (ch == '\\' || ch == '/') {
			convertToPath = false;
			break;
		}
	}
	if (convertToPath) {
		modulePath = Path::concat(filename.split("."_slice));
		filename = modulePath;
	}
	return dora_web_load_file(L, filename);
}
#else
static int dora_load_file(lua_State* L, String filename, String moduleName = nullptr) {
	AssertIf(filename.empty(), "passing empty filename string to lua loader.");
	std::string extension = Path::getExt(filename);
	std::string targetFile = filename.toString();
	if (extension.empty() && targetFile.back() != '.') {
		std::string fullPath;
		for (auto ext : {"lua"s, "xml"s, "tl"s, "wasm"s}) {
			fullPath = SharedContent.getModulePath(targetFile + '.' + ext);
			if (!fullPath.empty()) {
				targetFile = fullPath;
				extension = ext;
				break;
			}
		}
		if (extension.empty()) {
			std::stringstream ss;
			bool first = true;
			for (auto ext : {"lua"s, "xml"s, "tl"s, "wasm"s}) {
				auto triedPaths = SharedContent.getFullPathsToTry(targetFile + '.' + ext);
				for (auto it = triedPaths.begin(); it != triedPaths.end(); ++it) {
					if (first)
						first = false;
					else
						ss << "\n\t"sv;
					ss << "no file '"sv << *it << '\'';
				}
			}
			auto msg = ss.str();
			lua_pushlstring(L, msg.c_str(), msg.size());
			return 1;
		}
	} else if (auto resolved = SharedContent.getModulePath(targetFile); resolved.empty()) {
		std::stringstream ss;
		auto triedPaths = SharedContent.getFullPathsToTry(targetFile);
		for (auto it = triedPaths.begin(); it != triedPaths.end(); ++it) {
			if (it != triedPaths.begin()) ss << "\n\t"sv;
			ss << "no file '"sv << *it << '\'';
		}
		auto msg = ss.str();
		lua_pushlstring(L, msg.c_str(), msg.size());
		return 1;
	} else {
		targetFile = std::move(resolved);
	}

	const char* codeBuffer = nullptr;
	size_t codeBufferSize = 0;
	OwnArray<uint8_t> buffer;
	std::string codes;
	switch (Switch::hash(extension)) {
		case "xml"_hash: {
			auto result = SharedXmlLoader.loadFile(targetFile);
			if (std::holds_alternative<std::string>(result)) {
				codes = std::move(std::get<std::string>(result));
				codes.insert(0, "-- [xml]: "s + filename + '\n');
				codeBuffer = codes.c_str();
				codeBufferSize = codes.size();
				std::string name = "@"s + filename;
				lua_getglobal(L, "package"); // package
				lua_getfield(L, -1, "loaded"); // package loaded
				lua_getfield(L, -1, "yue"); // package loaded yue
				lua_getfield(L, -1, "yue_compiled"); // package loaded yue compiled
				lua_pushlstring(L, name.c_str(), name.size()); // package loaded yue compiled name
				lua_pushlstring(L, codeBuffer, codeBufferSize); // package loaded yue compiled name buffer
				lua_rawset(L, -3); // compiled[name] = buffer, package loaded yue compiled
				lua_pop(L, 4); // clear
			} else {
				auto errors = std::get<XmlLoader::XmlErrors>(result);
				std::list<std::string> errList;
				for (const auto& err : errors) {
					errList.emplace_back(err.line == 0 ? err.message : fmt::format("{} at line {}", err.message, err.line));
				}
				std::string errorMessage = Slice::join(errList, "\n"_slice);
				luaL_error(L, "failed to parse XML file \"%s\" due to:\n%s\n", filename.c_str().get(), errorMessage.c_str());
			}
			break;
		}
		case "tl"_hash: {
			auto data = SharedContent.load(targetFile);
			auto str = Slice(r_cast<char*>(data.first.get()), data.second).toString();
			std::string err;
			std::tie(codes, err) = SharedLuaEngine.compileTealToLua(str, moduleName, Slice::Empty);
			if (codes.empty()) {
				luaL_error(L, "%s", err.c_str());
			} else {
				codeBuffer = codes.c_str();
				codeBufferSize = codes.size();
			}
			break;
		}
		case "wasm"_hash: {
			auto escapeLuaString = [](const std::string& str) -> std::string {
				std::string out;
				for (char c : str) {
					switch (c) {
						case '\\': out += "\\\\"; break;
						case '\"': out += "\\\""; break;
						default: out += c; break;
					}
				}
				return out;
			};
			codes = "Dora.Wasm:executeMainFile(\""s + escapeLuaString(targetFile) + "\")"s;
			codeBuffer = codes.c_str();
			codeBufferSize = codes.size();
			break;
		}
		case "lua"_hash: {
			auto data = SharedContent.load(targetFile);
			buffer = std::move(data.first);
			codeBuffer = r_cast<char*>(buffer.get());
			codeBufferSize = data.second;
			break;
		}
	}
	if (codeBuffer) {
		// make a shorter filename to prevent being trancated by Lua
		auto targetFilename = Path::replaceExt(targetFile, ""sv);
		std::string displayPath = Path::getRelative(targetFilename, SharedContent.getAssetPath());
		if (displayPath.empty() || Slice(displayPath).left(2) == ".."sv) {
			displayPath = Path::getRelative(targetFilename, SharedContent.getWritablePath());
		}
		if (displayPath.empty() || Slice(displayPath).left(2) == ".."sv) {
			displayPath = targetFilename;
		}
		if (luaL_loadbuffer(L, codeBuffer, codeBufferSize, displayPath.c_str()) != 0) {
			luaL_error(L, "error loading module \"%s\" from file \"%s\" :\n\t%s",
				lua_tostring(L, 1), filename.c_str().get(), lua_tostring(L, -1));
		}
	} else {
		luaL_error(L, "can not get data from file \"%s\"", filename.c_str().get());
	}
	return 1;
}

static int dora_load_file(lua_State* L) {
	size_t size = 0;
	const char* str = luaL_checklstring(L, 1, &size);
	Slice filename(str, size);
	return dora_load_file(L, filename);
}

static int dora_do_file(lua_State* L) {
	size_t size = 0;
	const char* str = luaL_checklstring(L, 1, &size);
	Slice filename(str, size);
	dora_load_file(L, filename);
	if (lua_isnil(L, -2) && lua_isstring(L, -1)) {
		luaL_error(L, lua_tostring(L, -1));
	}
	int top = lua_gettop(L) - 1;
	LuaEngine::call(L, 0, LUA_MULTRET);
	int newTop = lua_gettop(L);
	return newTop - top;
}

static int dora_loader(lua_State* L) {
	size_t size = 0;
	const char* str = luaL_checklstring(L, 1, &size);
	Slice filename(str, size);
	bool convertToPath = true;
	for (auto ch : filename) {
		if (ch == '\\' || ch == '/') {
			convertToPath = false;
			break;
		}
	}
	if (convertToPath) {
		auto tokens = filename.split("."_slice);
		auto file = Path::concat(tokens);
		return dora_load_file(L, file, filename);
	}
	return dora_load_file(L, filename, filename);
}
#endif

static int dora_do_xml(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	auto result = SharedXmlLoader.loadXml(codes);
	if (std::holds_alternative<std::string>(result)) {
		codes = std::move(std::get<std::string>(result));
	} else {
		auto errors = std::get<XmlLoader::XmlErrors>(result);
		std::list<std::string> errList;
		for (const auto& err : errors) {
			errList.emplace_back(err.line == 0 ? err.message : fmt::format("{} at line {}", err.message, err.line));
		}
		std::string errorMessage = Slice::join(errList, "\n"_slice);
		luaL_error(L, "failed to parse XML due to:\n%s\n", errorMessage.c_str());
	}
	if (luaL_loadbuffer(L, codes.c_str(), codes.size(), "xml") != 0) {
		luaL_error(L, "failed to load XML due to:\n%s\n", lua_tostring(L, -1));
	}
	LuaEngine::call(L, 0, 1);
	return 1;
}

static int dora_complete_xml(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	auto result = SharedLuaEngine.completeXml(codes);
	lua_createtable(L, s_cast<int>(result.size()), 0);
	int i = 0;
	for (const auto& item : result) {
		lua_createtable(L, 2, 0);
		tolua_pushslice(L, item.label);
		lua_rawseti(L, -2, 1);
		tolua_pushslice(L, item.insertText);
		lua_rawseti(L, -2, 2);
		lua_rawseti(L, -2, ++i);
	}
	return 1;
}

static int dora_check_xml(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	auto result = SharedXmlLoader.loadXml(codes);
	if (std::holds_alternative<XmlLoader::XmlErrors>(result)) {
		const auto& errors = std::get<XmlLoader::XmlErrors>(result);
		lua_pushboolean(L, 0);
		lua_createtable(L, s_cast<int>(errors.size()), 0);
		int i = 0;
		for (const auto& err : errors) {
			lua_createtable(L, 2, 0);
			lua_pushinteger(L, err.line);
			lua_rawseti(L, -2, 1);
			tolua_pushslice(L, err.message);
			lua_rawseti(L, -2, 2);
			lua_seti(L, -2, ++i);
		}
	} else {
		lua_pushboolean(L, 1);
		tolua_pushslice(L, std::get<std::string>(result));
	}
	return 2;
}

static int dora_xml_is_dora_tag(lua_State* L) {
	size_t len = 0;
	const char* name = luaL_checklstring(L, 1, &len);
	lua_pushboolean(L, DoraTag::shared().hasElement(Slice{name, len}));
	return 1;
}

static int dora_xml_to_lua(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	auto result = SharedXmlLoader.loadXml(codes);
	if (std::holds_alternative<std::string>(result)) {
		codes = std::move(std::get<std::string>(result));
		lua_pushlstring(L, codes.c_str(), codes.size());
		return 1;
	} else {
		auto errors = std::get<XmlLoader::XmlErrors>(result);
		std::list<std::string> errList;
		for (const auto& err : errors) {
			errList.emplace_back(err.line == 0 ? err.message : fmt::format("{} at line {}", err.message, err.line));
		}
		std::string errorMessage = Slice::join(errList, "\n"_slice);
		lua_pushnil(L);
		lua_pushlstring(L, errorMessage.c_str(), errorMessage.size());
		return 2;
	}
}

static int dora_teal_to_lua(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string moduleName(str, len);
	str = luaL_checklstring(L, 3, &len);
	std::string searchPath(str, len);
	std::string res, err;
	std::tie(res, err) = SharedLuaEngine.compileTealToLua(codes, moduleName, searchPath);
	if (res.empty() && !err.empty()) {
		lua_pushnil(L);
		lua_pushlstring(L, err.c_str(), err.size());
		return 2;
	}
	lua_pushlstring(L, res.c_str(), res.size());
	return 1;
}

static int dora_teal_to_lua_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string filename(str, len);
	str = luaL_checklstring(L, 3, &len);
	std::string searchPath(str, len);
	tolua_Error err;
	if (!tolua_isfunction(L, 4, &err)) {
		tolua_error(L, "#ferror in function 'teal.toluaAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 4)));
	SharedLuaEngine.compileTealToLuaAsync(codes, filename, searchPath, [handler](auto result) {
		std::string res, err;
		std::tie(res, err) = result;
		auto L = SharedLuaEngine.getState();
		int top = lua_gettop(L);
		DEFER(lua_settop(L, top));
		if (res.empty() && !err.empty()) {
			lua_pushnil(L);
			lua_pushlstring(L, err.c_str(), err.size());
			LuaEngine::invoke(L, handler->get(), 2, 0);
		} else {
			lua_pushlstring(L, res.c_str(), res.size());
			LuaEngine::invoke(L, handler->get(), 1, 0);
		}
	});
	return 0;
}

static int dora_clear_teal(lua_State* L) {
	bool reset = lua_toboolean(L, 1) != 0;
	SharedLuaEngine.clearTealCompiler(reset);
	return 0;
}

static int dora_teal_check_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string moduleName(str, len);
	bool lax = lua_toboolean(L, 3) != 0;
	str = luaL_checklstring(L, 4, &len);
	std::string searchPath(str, len);
	tolua_Error err;
	if (!tolua_isfunction(L, 5, &err)) {
		tolua_error(L, "#ferror in function 'teal.checkAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 5)));
	SharedLuaEngine.checkTealAsync(codes, moduleName, lax, searchPath, [handler](auto result) {
		auto L = SharedLuaEngine.getState();
		int top = lua_gettop(L);
		DEFER(lua_settop(L, top));
		if (result) {
			lua_pushboolean(L, 0);
			lua_createtable(L, result.value().size(), 0);
			int index = 1;
			for (const auto& err : result.value()) {
				lua_createtable(L, 5, 0);
				tolua_pushslice(L, err.type);
				lua_rawseti(L, -2, 1);
				tolua_pushslice(L, SharedContent.getFullPath(err.filename));
				lua_rawseti(L, -2, 2);
				lua_pushinteger(L, err.row);
				lua_rawseti(L, -2, 3);
				lua_pushinteger(L, err.col);
				lua_rawseti(L, -2, 4);
				tolua_pushslice(L, err.msg);
				lua_rawseti(L, -2, 5);
				lua_rawseti(L, -2, index);
				index++;
			}
			LuaEngine::invoke(L, handler->get(), 2, 0);
		} else {
			lua_pushboolean(L, 1);
			LuaEngine::invoke(L, handler->get(), 1, 0);
		}
	});
	return 0;
}

static int dora_teal_complete_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string line(str, len);
	int row = s_cast<int>(luaL_checknumber(L, 3));
	str = luaL_checklstring(L, 4, &len);
	std::string searchPath(str, len);
	tolua_Error err;
	if (!tolua_isfunction(L, 5, &err)) {
		tolua_error(L, "#ferror in function 'teal.completeAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 5)));
	SharedLuaEngine.completeTealAsync(codes, line, row, searchPath, [handler](auto result) {
		auto L = SharedLuaEngine.getState();
		int top = lua_gettop(L);
		DEFER(lua_settop(L, top));
		lua_createtable(L, result.size(), 0);
		int i = 0;
		for (const auto& item : result) {
			lua_createtable(L, 2, 0);
			tolua_pushslice(L, item.name);
			lua_rawseti(L, -2, 1);
			tolua_pushslice(L, item.desc);
			lua_rawseti(L, -2, 2);
			tolua_pushslice(L, item.type);
			lua_rawseti(L, -2, 3);
			lua_rawseti(L, -2, ++i);
		}
		LuaEngine::invoke(L, handler->get(), 1, 0);
	});
	return 0;
}

static int dora_teal_infer_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string line(str, len);
	int row = static_cast<int>(luaL_checknumber(L, 3));
	str = luaL_checklstring(L, 4, &len);
	std::string searchPath(str, len);
	tolua_Error err;
	if (!tolua_isfunction(L, 5, &err)) {
		tolua_error(L, "#ferror in function 'teal.completeAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 5)));
	SharedLuaEngine.inferTealAsync(codes, line, row, searchPath, [handler](auto result) {
		auto L = SharedLuaEngine.getState();
		int top = lua_gettop(L);
		DEFER(lua_settop(L, top));
		if (result) {
			lua_createtable(L, 0, 0);
			tolua_pushslice(L, result.value().desc);
			lua_setfield(L, -2, "desc");
			tolua_pushslice(L, result.value().file);
			lua_setfield(L, -2, "file");
			lua_pushinteger(L, result.value().row);
			lua_setfield(L, -2, "row");
			lua_pushinteger(L, result.value().col);
			lua_setfield(L, -2, "col");
			if (!result.value().file.empty()) {
				tolua_pushslice(L, SharedContent.getFullPath(result.value().file));
				lua_setfield(L, -2, "key");
			}
		} else {
			lua_pushnil(L);
		}
		LuaEngine::invoke(L, handler->get(), 1, 0);
	});
	return 0;
}

static int dora_get_teal_signature_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	std::string codes(str, len);
	str = luaL_checklstring(L, 2, &len);
	std::string line(str, len);
	int row = static_cast<int>(luaL_checknumber(L, 3));
	str = luaL_checklstring(L, 4, &len);
	std::string searchPath(str, len);
	tolua_Error err;
	if (!tolua_isfunction(L, 5, &err)) {
		tolua_error(L, "#ferror in function 'teal.completeAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 5)));
	SharedLuaEngine.getTealSignatureAsync(codes, line, row, searchPath, [handler](auto result) {
		auto L = SharedLuaEngine.getState();
		int top = lua_gettop(L);
		DEFER(lua_settop(L, top));
		if (result) {
			lua_createtable(L, s_cast<int>(result.value().size()), 0);
			int i = 0;
			for (const auto item : result.value()) {
				lua_createtable(L, 0, 0);
				tolua_pushslice(L, item.desc);
				lua_setfield(L, -2, "desc");
				tolua_pushslice(L, item.file);
				lua_setfield(L, -2, "file");
				lua_pushinteger(L, item.row);
				lua_setfield(L, -2, "row");
				lua_pushinteger(L, item.col);
				lua_setfield(L, -2, "col");
				lua_rawseti(L, -2, ++i);
			}
		} else {
			lua_pushnil(L);
		}
		LuaEngine::invoke(L, handler->get(), 1, 0);
	});
	return 0;
}

static int dora_file_exist(lua_State* L) {
	size_t size = 0;
	auto str = luaL_checklstring(L, 1, &size);
	lua_pushboolean(L, !SharedContent.getModulePath({str, size}).empty() ? 1 : 0);
	return 1;
}

static int dora_read_file(lua_State* L) {
	size_t size = 0;
	auto fileStr = luaL_checklstring(L, 1, &size);
	Slice filename{fileStr, size};
	auto data = SharedContent.load(filename);
	Slice codes{r_cast<char*>(data.first.get()), data.second};
	tolua_pushslice(L, codes);
	return 1;
}

static int dora_threaded_read_file(lua_State* L) {
	size_t size = 0;
	auto fileStr = luaL_checklstring(L, 1, &size);
	Slice filename{fileStr, size};
#if BX_PLATFORM_EMSCRIPTEN
	int64_t loadedSize = 0;
	auto loadedData = SharedContent.loadUnsafe(filename, loadedSize);
	Slice codes{r_cast<char*>(loadedData), s_cast<size_t>(std::max<int64_t>(loadedSize, 0))};
	tolua_pushslice(L, codes);
	return 1;
#else
	OwnArray<uint8_t> codeData;
	size_t codeSize = 0;
#if BX_PLATFORM_EMSCRIPTEN
	int64_t loadedSize = 0;
	auto data = SharedContent.loadUnsafe(filename, loadedSize);
	codeSize = s_cast<size_t>(loadedSize);
	codeData = MakeOwnArray(data);
#else
	bx::Semaphore waitForLoaded;
	SharedContent.getThread()->run([&]() {
		int64_t size = 0;
		auto data = SharedContent.loadUnsafe(filename, size);
		codeSize = s_cast<size_t>(size);
		codeData = MakeOwnArray(data);
		waitForLoaded.post();
	});
	waitForLoaded.wait();
#endif
	Slice codes{r_cast<char*>(codeData.get()), codeSize};
	tolua_pushslice(L, codes);
	return 1;
#endif // BX_PLATFORM_EMSCRIPTEN
}

static int dora_load_base(lua_State* L) {
	const luaL_Reg lualibs[] = {
		{LUA_GNAME, luaopen_base},
		{LUA_LOADLIBNAME, luaopen_package},
		{LUA_COLIBNAME, luaopen_coroutine},
		{LUA_TABLIBNAME, luaopen_table},
		{LUA_STRLIBNAME, luaopen_string},
		{LUA_MATHLIBNAME, luaopen_math},
		{LUA_UTF8LIBNAME, luaopen_utf8},
		{LUA_DBLIBNAME, luaopen_debug},
		{LUA_OSLIBNAME, luaopen_os},
		{NULL, NULL}};
	for (const luaL_Reg* lib = lualibs; lib->func; lib++) {
		luaL_requiref(L, lib->name, lib->func, 1);
		lua_pop(L, 1);
	}
	const luaL_Reg global_functions[] = {
		{"print", dora_print},
		{NULL, NULL}};
	lua_pushglobaltable(L);
	luaL_setfuncs(L, global_functions, 0);
	lua_pop(L, 1);
	return 0;
}

void dora_open_threaded_compiler(void* state) {
	lua_State* L = s_cast<lua_State*>(state);
	dora_load_base(L);
	luaL_requiref(L, "yue", luaopen_yue, 0); // yue
	lua_pushcfunction(L, dora_file_exist);
	lua_setfield(L, -2, "file_exist");
	lua_pushcfunction(L, dora_threaded_read_file);
	lua_setfield(L, -2, "read_file");
	lua_pop(L, 1);
}

static Async& yueCompilerWorker() {
	// The recursive Yue compiler can exceed the default stack of a pool worker.
	constexpr uint32_t stackSize = 4 * 1024 * 1024;
	static auto worker = SharedAsyncThread.newThread(stackSize);
	return *worker;
}

static int dora_yue_check_async(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	Slice codes{str, len};
	str = luaL_checklstring(L, 2, &len);
	Slice searchPath{str, len};
	bool lax = false;
	luaL_checktype(L, 3, LUA_TBOOLEAN);
	lax = lua_toboolean(L, 3) != 0;
	tolua_Error err;
	if (!tolua_isfunction(L, 4, &err)) {
		tolua_error(L, "#ferror in function 'yue.checkAsync'.", &err);
	}
	Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 4)));
	yueCompilerWorker().run([codes = codes.toString(), searchPath = searchPath.toString(), lax]() {
		yue::YueConfig config;
		config.implicitReturnRoot = true;
		config.reserveLineNumber = true;
		config.lintGlobalVariable = true;
		config.disableGlobalImport = true;
		config.lax = lax;
		if (!searchPath.empty()) {
			config.options["path"s] = searchPath;
		}
		auto result = yue::YueCompiler{nullptr, dora_open_threaded_compiler}.compile(codes, config);
		return Values::alloc(result);
	},
		[handler, lax](Own<Values> values) {
			yue::CompileInfo result;
			values->get(result);
			auto L = SharedLuaEngine.getState();
			int top = lua_gettop(L);
			DEFER(lua_settop(L, top));
			lua_createtable(L, 0, 0);
			int i = 0;
			if (result.error) {
				const auto& error = result.error.value();
				lua_createtable(L, 4, 0);
				tolua_pushslice(L, "error"_slice);
				lua_rawseti(L, -2, 1);
				tolua_pushslice(L, error.msg);
				lua_rawseti(L, -2, 2);
				tolua_pushinteger(L, error.line);
				lua_rawseti(L, -2, 3);
				tolua_pushinteger(L, error.col);
				lua_rawseti(L, -2, 4);
				lua_rawseti(L, -2, ++i);
			}
			if (result.globals) {
				for (const auto& global : *result.globals) {
					if (global.defined) continue;
					lua_createtable(L, 4, 0);
					tolua_pushslice(L, "global"_slice);
					lua_rawseti(L, -2, 1);
					tolua_pushslice(L, global.name);
					lua_rawseti(L, -2, 2);
					tolua_pushinteger(L, global.line);
					lua_rawseti(L, -2, 3);
					tolua_pushinteger(L, global.col);
					lua_rawseti(L, -2, 4);
					lua_rawseti(L, -2, ++i);
				}
			}
			if (!lax && result.error) {
				LuaEngine::invoke(L, handler->get(), 1, 0);
			} else {
				tolua_pushslice(L, result.codes);
				LuaEngine::invoke(L, handler->get(), 2, 0);
			}
		});
	return 0;
}

static int dora_yue_compile(lua_State* L) {
#ifndef TOLUA_RELEASE
	tolua_Error tolua_err;
	if (!tolua_isstring(L, 1, 0, &tolua_err) || !tolua_isstring(L, 2, 0, &tolua_err) || !tolua_isstring(L, 3, 0, &tolua_err) || !tolua_isfunction(L, 4, &tolua_err) || !tolua_isfunction(L, 5, &tolua_err) || !tolua_isnoobj(L, 6, &tolua_err)) {
		goto tolua_lerror;
	} else
#endif
	{
		std::string src = tolua_toslice(L, 1, 0).toString();
		std::string dest = tolua_toslice(L, 2, 0).toString();
		std::string searchPath = tolua_toslice(L, 3, 0).toString();
		Ref<LuaHandler> handler(LuaHandler::create(tolua_ref_function(L, 4)));
		LuaFunction<void> callback(tolua_ref_function(L, 5));
		SharedContent.loadAsyncData(src, [src, dest, searchPath, handler, callback](OwnArray<uint8_t>&& codes, size_t size) {
			if (!codes) {
				{
					lua_State* L = SharedLuaEngine.getState();
					int top = lua_gettop(L);
					DEFER(lua_settop(L, top));
					auto err = fmt::format("failed to get yue source codes from \"{}\".", src);
					lua_pushnil(L);
					lua_pushlstring(L, err.c_str(), err.size());
					LuaEngine::invoke(L, handler->get(), 2, 0);
				}
				callback(false);
			} else {
				auto input = std::make_shared<std::tuple<
					std::string, std::string, OwnArray<uint8_t>, size_t>>(
					src, dest, std::move(codes), size);
			yueCompilerWorker().run(
					[input, src, searchPath]() {
						yue::YueConfig config;
						config.implicitReturnRoot = true;
						config.reserveLineNumber = true;
						config.lintGlobalVariable = true;
						config.module = src;
						if (!searchPath.empty()) {
							config.options["path"s] = searchPath;
						}
						size_t size = std::get<3>(*input);
						const auto& codes = std::get<2>(*input);
						auto result = yue::YueCompiler{nullptr, dora_open_threaded_compiler}.compile({r_cast<char*>(codes.get()), size}, config);
						return Values::alloc(std::move(result));
					},
					[input, handler, callback](Own<Values> values) {
						yue::CompileInfo result;
						values->get(result);
						std::string finalCodes;
						bool success = false;
						{
							lua_State* L = SharedLuaEngine.getState();
							int top = lua_gettop(L);
							DEFER(lua_settop(L, top));
							if (result.error) {
								lua_pushnil(L);
								const auto& msg = result.error.value().displayMessage;
								tolua_pushslice(L, msg);
							} else {
								tolua_pushslice(L, result.codes);
								lua_pushnil(L);
							}
							if (result.globals) {
								lua_createtable(L, s_cast<int>(result.globals->size()), 0);
								int i = 1;
								for (const auto& var : *result.globals) {
									if (var.defined) continue;
									lua_createtable(L, 3, 0);
									lua_pushlstring(L, var.name.c_str(), var.name.size());
									lua_rawseti(L, -2, 1);
									lua_pushinteger(L, var.line);
									lua_rawseti(L, -2, 2);
									lua_pushinteger(L, var.col);
									lua_rawseti(L, -2, 3);
									lua_rawseti(L, -2, i);
									i++;
								}
							} else
								lua_pushnil(L);
							auto mainL = SharedLuaEngine.getState();
							LuaEngine::invoke(mainL, handler->get(), 3, 1);
							if (lua_isstring(mainL, -1) != 0) {
								finalCodes = tolua_toslice(mainL, -1, nullptr).toString();
								success = true;
							}
						}
						if (!success)
							callback(false);
						else
							SharedContent.saveAsync(std::get<1>(*input), finalCodes, [callback](bool success) {
								callback(success);
							});
					});
			}
		});
		return 0;
	}
#ifndef TOLUA_RELEASE
tolua_lerror:
	tolua_error(L, "#ferror in function 'yuecompile'.", &tolua_err);
	return 0;
#endif
}

static int dora_yarn_compile(lua_State* L) {
	size_t len = 0;
	const char* str = luaL_checklstring(L, 1, &len);
	Slice codes{str, len};
	bool file = false;
	if (lua_gettop(L) >= 2) {
		file = lua_toboolean(L, 2) != 0;
	}
	yarnflow::CompileInfo res;
	if (file) {
		res = yarnflow::compileFile({codes.rawData(), codes.size()});
	} else {
		res = yarnflow::compileNode({codes.rawData(), codes.size()});
	}
	if (res.error) {
		const auto& error = res.error.value();
		lua_pushnil(L);
		tolua_pushslice(L, error.displayMessage);
		lua_createtable(L, 0, 0);
		tolua_pushslice(L, error.msg);
		lua_rawseti(L, -2, 1);
		lua_pushinteger(L, error.line);
		lua_rawseti(L, -2, 2);
		lua_pushinteger(L, error.col);
		lua_rawseti(L, -2, 3);
		tolua_pushslice(L, error.nodeName);
		lua_rawseti(L, -2, 4);
		return 3;
	} else {
		tolua_pushslice(L, res.codes);
		return 1;
	}
}

static int dora_yue_clear(lua_State* L) {
	yue::YueCompiler::clear(L);
	return 0;
}

static int dora_ubox(lua_State* L) {
	lua_rawgeti(L, LUA_REGISTRYINDEX, TOLUA_REG_INDEX_UBOX); // ubox
	return 1;
}

lua_State* LuaEngine::getState() const noexcept {
	return L;
}

int LuaEngine::getRuntimeMemory() const noexcept {
	int k = lua_gc(L, LUA_GCCOUNT);
	int b = lua_gc(L, LUA_GCCOUNTB);
	int memLua = (k * 1024 + b);
	return memLua;
}

int LuaEngine::getTealMemory() const noexcept {
	int memLua = 0;
	if (_tlState) {
		int k = lua_gc(_tlState->L, LUA_GCCOUNT);
		int b = lua_gc(_tlState->L, LUA_GCCOUNTB);
		memLua += (k * 1024 + b);
	}
	return memLua;
}

LuaEngine::LuaEngine()
	: L(luaL_newstate())
	, _tlState(nullptr) {

	dora_load_base(L);
#ifdef DORA_WEB_MINIMAL
	std::string builtinModuleError;
	if (!dora_open_builtin_modules(L, builtinModuleError)) {
		LogError(fmt::format("failed to initialize builtin Lua modules: {}", builtinModuleError));
	}
	luaL_requiref(L, "json", luaopen_colibc_json, 0);
	lua_pop(L, 1);
	tolua_open(L);

	const luaL_Reg minimalGlobalFunctions[] = {
		{"loadfile", dora_web_load_file},
		{"dofile", dora_web_do_file},
#ifdef DORA_WEB_STUDIO_AGENT_HOST
		{"_studio_agent_emit", dora_studio_agent_emit},
#endif
		{NULL, NULL}};
	lua_pushglobaltable(L);
	luaL_setfuncs(L, minimalGlobalFunctions, 0);
	lua_pop(L, 1);

	LuaEngine::insertLuaLoader(dora_web_loader, 2);
	tolua_LuaBindingWeb_open(L);
	tolua_beginmodule(L, nullptr);
	tolua_beginmodule(L, "Controller");
	tolua_function(L, "getIds", getControllerIds);
	tolua_endmodule(L);

	tolua_beginmodule(L, "Texture2D");
	tolua_function(L, "fromRgba", fromRgba);
	tolua_function(L, "update", updateRgba);
	tolua_endmodule(L);

	tolua_module(L, "RenderBatch", 0);
	tolua_beginmodule(L, "RenderBatch");
	tolua_function(L, "load", RenderBatch_load);
	registerCinePose(L);
	tolua_endmodule(L);
#ifdef DORA_WEB_MUSIC
	tolua_beginmodule(L, "Audio");
	tolua_function(L, "renderMusicAsync", dora_audio_render_music_async);
	tolua_endmodule(L);
#endif
#ifdef DORA_WEB_YUE
	luaL_requiref(L, "yue", luaopen_yue, 0);
	lua_pushcfunction(L, dora_file_exist);
	lua_setfield(L, -2, "file_exist");
	lua_pushcfunction(L, dora_read_file);
	lua_setfield(L, -2, "read_file");
	lua_setfield(L, -2, "yue");
	tolua_beginmodule(L, "yue");
	tolua_function(L, "compile", dora_yue_compile);
	tolua_function(L, "checkAsync", dora_yue_check_async);
	tolua_function(L, "clear", dora_yue_clear);
	tolua_endmodule(L);
#endif
#ifdef DORA_WEB_STUDIO_AGENT_HOST
	// Original WebServer XML build semantics, exposed only to the separate
	// Studio Agent host. User game Players do not need this compiler binding.
	tolua_module(L, "xml", 0);
	tolua_beginmodule(L, "xml");
	tolua_function(L, "tolua", dora_xml_to_lua);
	tolua_function(L, "isDoraTag", dora_xml_is_dora_tag);
	tolua_endmodule(L);
#endif
	tolua_beginmodule(L, "Director");
	// The default minimal scene entry is a Node. The optional Web 3D profile
	// restores View3D while retaining the minimal Lua loader and host APIs.
	tolua_variable(L, "entry", [](lua_State* state) {
		tolua_pushobject(state, SharedDirector.getEntry());
		return 1;
	}, nullptr);
	tolua_endmodule(L);
	tolua_function(L, "emit", dora_emit);
	tolua_beginmodule(L, "Path");
	tolua_call(L, MT_CALL, Path_create);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Content");
	tolua_variable(L, "searchPaths", Content_GetSearchPaths, Content_SetSearchPaths);
	tolua_function(L, "loadExcel", Content_loadExcel);
	tolua_function(L, "loadExcelAsync", Content_loadExcelAsync);
	tolua_function(L, "searchFilesAsync", Content_searchFilesAsync);
	tolua_endmodule(L);
#ifndef DORA_WEB_NO_MODEL_3D
	tolua_beginmodule(L, "Cache");
	tolua_function(L, "loadAsync", Cache_loadAsync);
	tolua_endmodule(L);
#endif
	tolua_beginmodule(L, "Node");
	tolua_function(L, "gslot", Node_gslot);
	tolua_function(L, "slot", Node_slot);
	tolua_function(L, "emit", Node_emit);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Action");
	tolua_call(L, MT_CALL, Action_create);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Dictionary");
	tolua_variable(L, "keys", Dictionary_getKeys, nullptr);
	tolua_function(L, "set", Dictionary_set);
	tolua_function(L, "get", Dictionary_get);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Array");
	tolua_variable(L, "first", Array_getFirst, nullptr);
	tolua_variable(L, "last", Array_getLast, nullptr);
	tolua_variable(L, "randomObject", Array_getRandomObject, nullptr);
	tolua_function(L, "set", Array_set);
	tolua_function(L, "get", Array_get);
	tolua_function(L, "add", Array_add);
	tolua_function(L, "insert", Array_insert);
	tolua_function(L, "contains", Array_contains);
	tolua_function(L, "index", Array_index);
	tolua_function(L, "removeLast", Array_removeLast);
	tolua_function(L, "fastRemove", Array_fastRemove);
	tolua_call(L, MT_CALL, Array_create);
	tolua_endmodule(L);
#ifndef DORA_WEB_NO_ENTITY
	tolua_beginmodule(L, "Entity");
	tolua_function(L, "set", Entity_set);
	tolua_function(L, "get", Entity_get);
	tolua_function(L, "getOld", Entity_getOld);
	tolua_call(L, MT_CALL, Entity_create);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Group");
	tolua_function(L, "watch", EntityGroup_watch);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Observer");
	tolua_function(L, "watch", EntityObserver_watch);
	tolua_endmodule(L);
#endif
#ifndef DORA_WEB_NO_PHYSICS_2D
	tolua_beginmodule(L, "BodyDef");
	tolua_variable(L, "type", BodyDef_GetType, BodyDef_SetType);
	tolua_endmodule(L);
#endif
	tolua_beginmodule(L, "Sprite");
	tolua_variable(L, "uwrap", Sprite_GetUWrap, Sprite_SetUWrap);
	tolua_variable(L, "vwrap", Sprite_GetVWrap, Sprite_SetVWrap);
	tolua_variable(L, "filter", Sprite_GetTextureFilter, Sprite_SetTextureFilter);
	tolua_function(L, "getClips", Sprite_GetClips);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Label");
	tolua_variable(L, "alignment", Label_GetTextAlign, Label_SetTextAlign);
	tolua_endmodule(L);
	tolua_beginmodule(L, "TileNode");
	tolua_variable(L, "filter", TileNode_GetTextureFilter, TileNode_SetTextureFilter);
	tolua_endmodule(L);
	tolua_beginmodule(L, "Spine");
	tolua_function(L, "containsPoint", Spine_containsPoint);
	tolua_function(L, "intersectsSegment", Spine_intersectsSegment);
	tolua_endmodule(L);
	tolua_beginmodule(L, "DragonBone");
	tolua_function(L, "containsPoint", DragonBone_containsPoint);
	tolua_function(L, "intersectsSegment", DragonBone_intersectsSegment);
	tolua_endmodule(L);
	tolua_beginmodule(L, "DB");
	tolua_function(L, "isReady", DB_isReady);
	tolua_function(L, "getOpenError", DB_getOpenError);
	tolua_function(L, "recover", DB_recover);
	tolua_function(L, "transaction", DB_transaction);
	tolua_function(L, "transactionAsync", DB_transactionAsync);
	tolua_function(L, "query", DB_query);
	tolua_function(L, "insert", DB_insert);
	tolua_function(L, "exec", DB_exec);
	tolua_function(L, "queryAsync", DB_queryAsync);
	tolua_function(L, "insertAsync", DB_insertAsync);
	tolua_function(L, "execAsync", DB_execAsync);
	tolua_endmodule(L);
#ifndef DORA_WEB_NO_ML
	tolua_beginmodule(L, "ML");
	tolua_beginmodule(L, "QLearner");
	tolua_function(L, "pack", QLearner_pack);
	tolua_function(L, "unpack", QLearner_unpack);
	tolua_function(L, "load", QLearner_load);
	tolua_variable(L, "matrix", QLearner_getMatrix, nullptr);
	tolua_endmodule(L);
	tolua_endmodule(L);
#endif
	tolua_beginmodule(L, "DrawNode");
	tolua_function(L, "drawVertices", DrawNode_drawVertices);
	tolua_endmodule(L);
#ifndef DORA_WEB_NO_PLATFORMER
	tolua_beginmodule(L, "Platformer");
	tolua_beginmodule(L, "Behavior");
	tolua_beginmodule(L, "Blackboard");
	tolua_function(L, "set", Platformer::Blackboard_set);
	tolua_function(L, "get", Platformer::Blackboard_get);
	tolua_endmodule(L);
	tolua_endmodule(L);
	tolua_endmodule(L);
#endif
	tolua_endmodule(L);
	tolua_setlightmetatable(L);
	tolua_LuaCodeWeb_open(L);
	lua_settop(L, 0);
#else
	std::string builtinModuleError;
	if (!dora_open_builtin_modules(L, builtinModuleError)) {
		LogError(fmt::format("failed to initialize builtin Lua modules: {}", builtinModuleError));
	}
	luaL_requiref(L, "json", luaopen_colibc_json, 0);
	lua_pop(L, 1);

	luaL_requiref(L, "yue", luaopen_yue, 0); // yue
	lua_pushcfunction(L, dora_file_exist);
	lua_setfield(L, -2, "file_exist");
	lua_pushcfunction(L, dora_read_file);
	lua_setfield(L, -2, "read_file");
	lua_pop(L, 1);

	tolua_open(L);

	const luaL_Reg global_functions[] = {
		{"loadfile", dora_load_file},
		{"dofile", dora_do_file},
		{NULL, NULL}};
	lua_pushglobaltable(L);
	luaL_setfuncs(L, global_functions, 0);
	lua_pop(L, 1);

	// add Dora loader
	LuaEngine::insertLuaLoader(dora_loader, 2);

	// load cpp binding
	tolua_LuaBinding_open(L);

	// add manual binding
	tolua_beginmodule(L, nullptr); // stack: Dora
	{
		tolua_function(L, "ubox", dora_ubox);
		tolua_function(L, "emit", dora_emit);
		tolua_function(L, "yarncompile", dora_yarn_compile);

		tolua_beginmodule(L, "Controller");
		tolua_function(L, "getIds", getControllerIds);
		tolua_endmodule(L);

		tolua_beginmodule(L, "Texture2D");
		tolua_function(L, "fromRgba", fromRgba);
		tolua_function(L, "update", updateRgba);
		tolua_endmodule(L);

		tolua_module(L, "RenderBatch", 0);
		tolua_beginmodule(L, "RenderBatch");
		tolua_function(L, "load", RenderBatch_load);
		registerCinePose(L);
		tolua_endmodule(L);

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
		tolua_module(L, "Process", 0);
		tolua_beginmodule(L, "Process");
		{
			tolua_function(L, "spawn", Process_spawn);
			tolua_function(L, "read", Process_read);
			tolua_function(L, "write", Process_write);
			tolua_function(L, "stop", Process_stop);
			tolua_function(L, "destroy", Process_destroy);
		}
		tolua_endmodule(L);
#endif

		tolua_beginmodule(L, "Application");
		{
			tolua_variable(L, "testNames", Test_getNames, nullptr);
			tolua_function(L, "runTest", Test_run);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Audio");
		{
			tolua_function(L, "renderMusicAsync", dora_audio_render_music_async);
			tolua_function(L, "encodeOgg", dora_audio_encode_ogg);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Path");
		{
			tolua_call(L, MT_CALL, Path_create);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Content");
		{
			tolua_variable(L, "searchPaths", Content_GetSearchPaths, Content_SetSearchPaths);
			tolua_function(L, "loadExcel", Content_loadExcel);
			tolua_function(L, "loadExcelAsync", Content_loadExcelAsync);
			tolua_function(L, "searchFilesAsync", Content_searchFilesAsync);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Cache");
		{
			tolua_function(L, "loadAsync", Cache_loadAsync);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Node");
		{
			tolua_function(L, "gslot", Node_gslot);
			tolua_function(L, "slot", Node_slot);
			tolua_function(L, "emit", Node_emit);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Action");
		{
			tolua_call(L, MT_CALL, Action_create);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Dictionary");
		{
			tolua_variable(L, "keys", Dictionary_getKeys, nullptr);
			tolua_function(L, "set", Dictionary_set);
			tolua_function(L, "get", Dictionary_get);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Array");
		{
			tolua_variable(L, "first", Array_getFirst, nullptr);
			tolua_variable(L, "last", Array_getLast, nullptr);
			tolua_variable(L, "randomObject", Array_getRandomObject, nullptr);
			tolua_function(L, "set", Array_set);
			tolua_function(L, "get", Array_get);
			tolua_function(L, "add", Array_add);
			tolua_function(L, "insert", Array_insert);
			tolua_function(L, "contains", Array_contains);
			tolua_function(L, "index", Array_index);
			tolua_function(L, "removeLast", Array_removeLast);
			tolua_function(L, "fastRemove", Array_fastRemove);
			tolua_call(L, MT_CALL, Array_create);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Entity");
		{
			tolua_function(L, "set", Entity_set);
			tolua_function(L, "get", Entity_get);
			tolua_function(L, "getOld", Entity_getOld);
			tolua_call(L, MT_CALL, Entity_create);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Group");
		{
			tolua_function(L, "watch", EntityGroup_watch);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Observer");
		{
			tolua_function(L, "watch", EntityObserver_watch);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "BodyDef");
		{
			tolua_variable(L, "type", BodyDef_GetType, BodyDef_SetType);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Sprite");
		{
			tolua_variable(L, "uwrap", Sprite_GetUWrap, Sprite_SetUWrap);
			tolua_variable(L, "vwrap", Sprite_GetVWrap, Sprite_SetVWrap);
			tolua_variable(L, "filter", Sprite_GetTextureFilter, Sprite_SetTextureFilter);
			tolua_function(L, "getClips", Sprite_GetClips);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Surface3D");
		{
			tolua_variable(L, "billboard", Surface3D_GetBillboard, Surface3D_SetBillboard);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "TileNode");
		{
			tolua_variable(L, "filter", TileNode_GetTextureFilter, TileNode_SetTextureFilter);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Label");
		{
			tolua_variable(L, "alignment", Label_GetTextAlign, Label_SetTextAlign);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "DrawNode");
		{
			tolua_function(L, "drawVertices", DrawNode_drawVertices);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Spine");
		{
			tolua_function(L, "containsPoint", Spine_containsPoint);
			tolua_function(L, "intersectsSegment", Spine_intersectsSegment);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "DragonBone");
		{
			tolua_function(L, "containsPoint", DragonBone_containsPoint);
			tolua_function(L, "intersectsSegment", DragonBone_intersectsSegment);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "DB");
		{
			tolua_function(L, "isReady", DB_isReady);
			tolua_function(L, "getOpenError", DB_getOpenError);
			tolua_function(L, "recover", DB_recover);
			tolua_function(L, "transaction", DB_transaction);
			tolua_function(L, "transactionAsync", DB_transactionAsync);
			tolua_function(L, "query", DB_query);
			tolua_function(L, "insert", DB_insert);
			tolua_function(L, "exec", DB_exec);
			tolua_function(L, "queryAsync", DB_queryAsync);
			tolua_function(L, "insertAsync", DB_insertAsync);
			tolua_function(L, "execAsync", DB_execAsync);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "HttpServer");
		{
			tolua_function(L, "get", HttpServer_get);
			tolua_function(L, "post", HttpServer_post);
			tolua_function(L, "postSchedule", HttpServer_postSchedule);
			tolua_function(L, "upload", HttpServer_upload);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "ML");
		{
			tolua_beginmodule(L, "QLearner");
			{
				tolua_function(L, "pack", QLearner_pack);
				tolua_function(L, "unpack", QLearner_unpack);
				tolua_function(L, "load", QLearner_load);
				tolua_variable(L, "matrix", QLearner_getMatrix, nullptr);
			}
			tolua_endmodule(L);
		}
		tolua_endmodule(L);

		tolua_module(L, "xml", 0);
		tolua_beginmodule(L, "xml");
		{
			tolua_function(L, "dostring", dora_do_xml);
			tolua_function(L, "tolua", dora_xml_to_lua);
			tolua_function(L, "isDoraTag", dora_xml_is_dora_tag);
			tolua_function(L, "complete", dora_complete_xml);
			tolua_function(L, "check", dora_check_xml);
		}
		tolua_endmodule(L);

		lua_getglobal(L, "package"); // Dora package
		lua_getfield(L, -1, "loaded"); // Dora package loaded
		lua_getfield(L, -1, "json"); // Dora package loaded json
		lua_setfield(L, -4, "json"); // Dora["json"] = json, Dora package loaded
		lua_getfield(L, -1, "yue"); // Dora package loaded yue
		lua_setfield(L, -4, "yue"); // Dora["yue"] = yue, Dora package loaded
		lua_pop(L, 2);
		tolua_beginmodule(L, "yue");
		{
			tolua_function(L, "compile", dora_yue_compile);
			tolua_function(L, "checkAsync", dora_yue_check_async);
			tolua_function(L, "clear", dora_yue_clear);
		}
		tolua_endmodule(L);

		tolua_module(L, "teal", 0);
		tolua_beginmodule(L, "teal");
		{
			tolua_function(L, "tolua", dora_teal_to_lua);
			tolua_function(L, "toluaAsync", dora_teal_to_lua_async);
			tolua_function(L, "clear", dora_clear_teal);
			tolua_function(L, "checkAsync", dora_teal_check_async);
			tolua_function(L, "completeAsync", dora_teal_complete_async);
			tolua_function(L, "inferAsync", dora_teal_infer_async);
			tolua_function(L, "getSignatureAsync", dora_get_teal_signature_async);
		}
		tolua_endmodule(L);

		tolua_beginmodule(L, "Platformer");
		{
			tolua_beginmodule(L, "Behavior");
			{
				tolua_beginmodule(L, "Blackboard");
				{
					tolua_function(L, "set", Platformer::Blackboard_set);
					tolua_function(L, "get", Platformer::Blackboard_get);
				}
				tolua_endmodule(L);
			}
			tolua_endmodule(L);
		}
		tolua_endmodule(L);
	}
	tolua_endmodule(L); // stack: package.loaded

	tolua_setlightmetatable(L);

	// load binding codes
	tolua_LuaCode_open(L);

	lua_settop(L, 0); // clear stack

	_commandListener = Listener::create("AppCommand"s, [this](Event* event) {
		std::string codes;
		bool log = false;
		if (event->get(codes, log)) {
			if (log) LogInfoThreaded(codes);
			codes.insert(0,
				"rawset Dora, '_REPL', <index>: Dora unless Dora._REPL\n"
				"_ENV = Dora._REPL\n"
				"global *\n"s);
			lua_State* L = SharedLuaEngine.getState();
			int top = lua_gettop(L);
			DEFER(lua_settop(L, top));
			pushYue(L, "loadstring"_slice);
			lua_pushlstring(L, codes.c_str(), codes.size());
			lua_pushliteral(L, "=(repl)");
			pushOptions(L, -3);
			BLOCK_START
			if (lua_pcall(L, 3, 2, 0) != 0) {
				LogErrorThreaded(fmt::format("[command]: {}", lua_tostring(L, -1)));
				break;
			}
			if (lua_isnil(L, -2) != 0) {
				std::string err = lua_tostring(L, -1);
				auto modName = "(repl):"_slice;
				if (err.substr(0, modName.size()) == modName) {
					err = err.substr(modName.size());
				}
				LogErrorThreaded(fmt::format("[command]: {}", err));
				break;
			}
			lua_pop(L, 1);
			pushYue(L, "pcall"_slice);
			lua_insert(L, -2);
			int last = lua_gettop(L) - 2;
			if (lua_pcall(L, 1, LUA_MULTRET, 0) != 0) {
				LogErrorThreaded(fmt::format("[command]: {}", lua_tostring(L, -1)));
				break;
			}
			int cur = lua_gettop(L);
			int retCount = cur - last;
			bool success = lua_toboolean(L, -retCount) != 0;
			if (success) {
				if (log && retCount > 1) {
					for (int i = 1; i < retCount; ++i) {
						LogInfoThreaded(luaL_tolstring(L, -retCount + i, nullptr));
						lua_pop(L, 1);
					}
				}
			} else {
				LogErrorThreaded(fmt::format("[command]: {}", lua_tostring(L, -1)));
			}
			BLOCK_END
		}
	});
#endif
}

LuaEngine::~LuaEngine() {
	lua_close(L);
	L = nullptr;
	if (_tlState) {
		lua_close(_tlState->L);
		_tlState = nullptr;
	}
}

#ifdef DORA_WEB_MINIMAL
LuaEngine::TealState* LuaEngine::loadTealState() {
	return nullptr;
}

void LuaEngine::initTealState(bool) { }

std::string LuaEngine::getTealVersion() {
	return {};
}

std::pair<std::string, std::string> LuaEngine::compileTealToLua(String, String, String) {
	return {""s, "Teal is not included in Dora Web Player"s};
}

void LuaEngine::compileTealToLuaAsync(String, String, String, const std::function<void(std::pair<std::string, std::string>)>& callback) {
	callback({""s, "Teal is not included in Dora Web Player"s});
}

void LuaEngine::checkTealAsync(String, String filename, bool, String, const std::function<void(std::optional<std::list<TealError>>)>& callback) {
	callback(std::list<TealError>{{"unsupported"s, filename.toString(), 0, 0, "Teal is not included in Dora Web Player"s}});
}

void LuaEngine::completeTealAsync(String, String, int, String, const std::function<void(std::list<TealToken>)>& callback) {
	callback({});
}

void LuaEngine::inferTealAsync(String, String, int, String, const std::function<void(std::optional<TealInference>)>& callback) {
	callback(std::nullopt);
}

void LuaEngine::getTealSignatureAsync(String, String, int, String, const std::function<void(std::optional<std::list<TealInference>>)>& callback) {
	callback(std::nullopt);
}

void LuaEngine::clearTealCompiler(bool) { }

std::list<LuaEngine::XmlToken> LuaEngine::completeXml(String) {
	return {};
}
#else
LuaEngine::TealState* LuaEngine::loadTealState() {
	if (!_tlState) {
		_tlState = New<LuaEngine::TealState>();
		lua_State* tl = luaL_newstate();
		_tlState->L = tl;
		_tlState->thread = SharedAsyncThread.newThread();
		int top = lua_gettop(tl);
		DEFER(lua_settop(tl, top));
		dora_load_base(tl);
		lua_gc(tl, LUA_GCGEN, 0, 0);
		lua_getglobal(tl, "package"); // package
		lua_getfield(tl, -1, "searchers"); // package, searchers
		lua_pushcfunction(tl, dora_loader); // package, searchers, loader
		lua_rawseti(tl, -2, 1); // searchers[1] = loader, package, searchers
		lua_pop(tl, 2); // clear
	}
	return _tlState.get();
}

void LuaEngine::initTealState(bool mainThread) {
	static std::once_flag initTealOnce;
	std::call_once(initTealOnce, [this, mainThread]() {
		AssertUnless(_tlState, "Teal state not loaded");
		auto tl = _tlState->L;
		int top = lua_gettop(tl);
		DEFER(lua_settop(tl, top));
		tolua_TealCompiler_open(tl);
		lua_getglobal(tl, "package"); // package
		lua_pushliteral(tl, "path"); // package "path"
		lua_pushliteral(tl, "?.lua"); // package "path" "?.lua"
		lua_rawset(tl, -3); // package.path = "?.lua", package
		lua_getfield(tl, -1, "loaded"); // package loaded
		lua_getfield(tl, -1, "tl"); // package loaded tl
		lua_pushcfunction(tl, dora_file_exist);
		lua_setfield(tl, -2, "file_exist");
		if (mainThread) {
			lua_pushcfunction(tl, dora_read_file);
			lua_setfield(tl, -2, "read_file");
		} else {
			lua_pushcfunction(tl, dora_threaded_read_file);
			lua_setfield(tl, -2, "read_file");
		}
		lua_getfield(tl, -1, "dora_init"); // package loaded tl dora_init
		LuaEngine::call(tl, 0, 0);
	});
}

std::string LuaEngine::getTealVersion() {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	std::string version;
	initTealState(true);
	thread->runInMainSync([&]() {
		int top = lua_gettop(tl);
		DEFER(lua_settop(tl, top));
		lua_getglobal(tl, "package"); // package
		lua_getfield(tl, -1, "loaded"); // package loaded
		lua_getfield(tl, -1, "tl"); // package loaded tl
		lua_getfield(tl, -1, "version"); // package loaded tl version
		LuaEngine::call(tl, 0, 1); // version(), package loaded tl res err
		version = tolua_toslice(tl, -1, nullptr).toString();
	});
	return version;
}

static std::pair<std::string, std::string> compile_teal(lua_State* L, String tlCodes, String filename, String searchPath, bool mainThread) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "tl"); // package loaded tl
	if (mainThread) {
		lua_pushcfunction(L, dora_read_file);
		lua_setfield(L, -2, "read_file");
	} else {
		lua_pushcfunction(L, dora_threaded_read_file);
		lua_setfield(L, -2, "read_file");
	}
	lua_getfield(L, -1, "dora_to_lua"); // package loaded tl tolua
	tolua_pushslice(L, tlCodes); // package loaded tl tolua tlCodes
	tolua_pushslice(L, filename); // package loaded tl tolua tlCodes filename
	tolua_pushslice(L, searchPath); // package loaded tl tolua tlCodes filename searchPath
	LuaEngine::call(L, 3, 2); // tolua(tlCodes,moduleName,searchPath), package loaded tl res err
	if (lua_isnil(L, -2) != 0) {
		return {""s, tolua_toslice(L, -1, nullptr).toString()};
	} else {
		return {tolua_toslice(L, -2, nullptr).toString(), ""s};
	}
}

std::pair<std::string, std::string> LuaEngine::compileTealToLua(String tlCodes, String filename, String searchPath) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	std::pair<std::string, std::string> res;
	initTealState(true);
	thread->runInMainSync([&]() {
		res = compile_teal(tl, tlCodes, filename, searchPath, false);
	});
	return res;
}

void LuaEngine::compileTealToLuaAsync(String tlCodes, String filename, String searchPath, const std::function<void(std::pair<std::string, std::string>)>& callback) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	thread->run([tl, codes = tlCodes.toString(), name = filename.toString(), searchPath = searchPath.toString(), this]() {
		initTealState(false);
		auto res = compile_teal(tl, codes, name, searchPath, false);
		return Values::alloc(std::move(res));
	},
		[callback](Own<Values> values) {
			std::pair<std::string, std::string> res;
			values->get(res);
			callback(res);
		});
}

static std::optional<std::list<LuaEngine::TealError>> check_teal_async(lua_State* L, String tlCodes, String moduleName, bool lax, String searchPath) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "tl"); // package loaded tl
	lua_pushcfunction(L, dora_threaded_read_file);
	lua_setfield(L, -2, "read_file");
	lua_getfield(L, -1, "dora_check"); // package loaded tl check
	tolua_pushslice(L, tlCodes); // package loaded tl check tlCodes
	tolua_pushslice(L, moduleName); // package loaded tl check tlCodes moduleName
	lua_pushboolean(L, lax ? 1 : 0); // package loaded tl check tlCodes moduleName lax
	tolua_pushslice(L, searchPath); // package loaded tl check tlCodes moduleName lax searchPath
	LuaEngine::call(L, 4, 2); // check(tlCodes,moduleName,lax,searchPath), package loaded tl res err
	if (lua_toboolean(L, -2) == 0) {
		std::list<LuaEngine::TealError> errors;
		if (lua_istable(L, -1) == 0) {
			errors = {{"crash"s, moduleName.toString(), 0, 0, ""s}};
		} else {
			int tabIndex = lua_gettop(L);
			size_t len = lua_rawlen(L, tabIndex);
			for (size_t i = 0; i < len; i++) {
				lua_rawgeti(L, tabIndex, i + 1);
				lua_rawgeti(L, -1, 1);
				Slice type = tolua_toslice(L, -1, nullptr);
				lua_pop(L, 1);
				lua_rawgeti(L, -1, 2);
				Slice filename = tolua_toslice(L, -1, nullptr);
				lua_pop(L, 1);
				lua_rawgeti(L, -1, 3);
				int row = static_cast<int>(lua_tonumber(L, -1));
				lua_pop(L, 1);
				lua_rawgeti(L, -1, 4);
				int col = static_cast<int>(lua_tonumber(L, -1));
				lua_pop(L, 1);
				lua_rawgeti(L, -1, 5);
				Slice msg = tolua_toslice(L, -1, nullptr);
				lua_pop(L, 2);
				errors.push_back({type.toString(), filename.toString(), row, col, msg.toString()});
			}
		}
		return errors;
	}
	return std::nullopt;
}

void LuaEngine::checkTealAsync(String tlCodes, String moduleName, bool lax, String searchPath, const std::function<void(std::optional<std::list<LuaEngine::TealError>>)>& callback) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	thread->run([tl, codes = tlCodes.toString(), name = moduleName.toString(), lax, searchPath = searchPath.toString(), this]() {
		initTealState(false);
		auto res = check_teal_async(tl, codes, name, lax, searchPath);
		return Values::alloc(std::move(res));
	},
		[callback](Own<Values> values) {
			std::optional<std::list<LuaEngine::TealError>> res;
			values->get(res);
			callback(std::move(res));
		});
}

static std::list<LuaEngine::TealToken> complete_teal_async(lua_State* L, String tlCodes, String line, int row, String searchPath) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "tl"); // package loaded tl
	lua_pushcfunction(L, dora_threaded_read_file);
	lua_setfield(L, -2, "read_file");
	lua_getfield(L, -1, "dora_complete"); // package loaded tl complete
	tolua_pushslice(L, tlCodes); // package loaded tl complete tlCodes
	tolua_pushslice(L, line); // package loaded tl complete tlCodes line
	lua_pushnumber(L, row); // package loaded tl complete tlCodes line row
	tolua_pushslice(L, searchPath); // package loaded tl complete tlCodes line searchPath
	LuaEngine::call(L, 4, 1); // complete(tlCodes,line,row,searchPath), package loaded tl res
	std::list<LuaEngine::TealToken> res;
	if (lua_istable(L, -1) != 0) {
		int len = static_cast<int>(lua_rawlen(L, -1));
		for (int i = 1; i <= len; i++) {
			lua_rawgeti(L, -1, i);
			lua_rawgeti(L, -1, 1);
			lua_rawgeti(L, -2, 2);
			lua_rawgeti(L, -3, 3);
			res.push_back({tolua_toslice(L, -3, nullptr).toString(),
				tolua_toslice(L, -2, nullptr).toString(),
				tolua_toslice(L, -1, nullptr).toString()});
			lua_pop(L, 4);
		}
	}
	return res;
}

void LuaEngine::completeTealAsync(String tlCodes, String line, int row, String searchPath, const std::function<void(std::list<LuaEngine::TealToken>)>& callback) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	thread->run([tl, tlCodes = tlCodes.toString(), line = line.toString(), row, searchPath = searchPath.toString(), this]() {
		initTealState(false);
		auto res = complete_teal_async(tl, tlCodes, line, row, searchPath);
		return Values::alloc(std::move(res));
	},
		[callback](Own<Values> values) {
			std::list<LuaEngine::TealToken> res;
			values->get(res);
			callback(res);
		});
}

static std::optional<LuaEngine::TealInference> infer_teal_async(lua_State* L, String tlCodes, String line, int row, String searchPath) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "tl"); // package loaded tl
	lua_pushcfunction(L, dora_threaded_read_file);
	lua_setfield(L, -2, "read_file");
	lua_getfield(L, -1, "dora_infer"); // package loaded tl infer
	tolua_pushslice(L, tlCodes); // package loaded tl infer tlCodes
	tolua_pushslice(L, line); // package loaded tl infer tlCodes line
	lua_pushnumber(L, row); // package loaded tl infer tlCodes line row
	tolua_pushslice(L, searchPath); // package loaded tl infer tlCodes line row searchPath
	LuaEngine::call(L, 4, 1); // infer(tlCodes,line,row,searchPath), package loaded tl res
	std::optional<LuaEngine::TealInference> res;
	if (lua_istable(L, -1) != 0) {
		lua_getfield(L, -1, "str");
		lua_getfield(L, -2, "file");
		lua_getfield(L, -3, "y");
		lua_getfield(L, -4, "x");
		LuaEngine::TealInference res{"", "", 0, 0};
		res.desc = tolua_toslice(L, -4, nullptr).toString();
		if (lua_isstring(L, -3) != 0) {
			res.file = tolua_toslice(L, -3, nullptr).toString();
		}
		if (lua_isnumber(L, -2) != 0) {
			res.row = static_cast<int>(lua_tonumber(L, -2));
		}
		if (lua_isnumber(L, -1) != 0) {
			res.col = static_cast<int>(lua_tonumber(L, -1));
		}
		return res;
	}
	return std::nullopt;
}

void LuaEngine::inferTealAsync(String tlCodes, String line, int row, String searchPath, const std::function<void(std::optional<LuaEngine::TealInference>)>& callback) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	thread->run([tl, tlCodes = tlCodes.toString(), line = line.toString(), row, searchPath = searchPath.toString(), this]() {
		initTealState(false);
		auto res = infer_teal_async(tl, tlCodes, line, row, searchPath);
		return Values::alloc(std::move(res));
	},
		[callback](Own<Values> values) {
			std::optional<LuaEngine::TealInference> res;
			values->get(res);
			callback(res);
		});
}

static std::optional<std::list<LuaEngine::TealInference>> get_teal_signature_async(lua_State* L, String tlCodes, String line, int row, String searchPath) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "loaded"); // package loaded
	lua_getfield(L, -1, "tl"); // package loaded tl
	lua_pushcfunction(L, dora_threaded_read_file);
	lua_setfield(L, -2, "read_file");
	lua_getfield(L, -1, "dora_signature"); // package loaded tl infer
	tolua_pushslice(L, tlCodes); // package loaded tl infer tlCodes
	tolua_pushslice(L, line); // package loaded tl infer tlCodes line
	lua_pushnumber(L, row); // package loaded tl infer tlCodes line row
	tolua_pushslice(L, searchPath); // package loaded tl infer tlCodes line row searchPath
	LuaEngine::call(L, 4, 1); // infer(tlCodes,line,row,searchPath), package loaded tl res
	std::optional<std::list<LuaEngine::TealInference>> res;
	if (lua_istable(L, -1) != 0) {
		std::list<LuaEngine::TealInference> list;
		int len = s_cast<int>(lua_rawlen(L, -1));
		for (int i = 0; i < len; i++) {
			lua_rawgeti(L, -1, i + 1);
			lua_getfield(L, -1, "str");
			lua_getfield(L, -2, "file");
			lua_getfield(L, -3, "y");
			lua_getfield(L, -4, "x");
			LuaEngine::TealInference item{"", "", 0, 0};
			item.desc = tolua_toslice(L, -4, nullptr).toString();
			if (lua_isstring(L, -3) != 0) {
				item.file = tolua_toslice(L, -3, nullptr).toString();
			}
			if (lua_isnumber(L, -2) != 0) {
				item.row = static_cast<int>(lua_tonumber(L, -2));
			}
			if (lua_isnumber(L, -1) != 0) {
				item.col = static_cast<int>(lua_tonumber(L, -1));
			}
			lua_pop(L, 5);
			list.push_back(item);
		}
		return list;
	}
	return std::nullopt;
}

void LuaEngine::getTealSignatureAsync(String tlCodes, String line, int row, String searchPath, const std::function<void(std::optional<std::list<TealInference>>)>& callback) {
	auto tlState = loadTealState();
	auto tl = tlState->L;
	auto thread = tlState->thread;
	thread->run([tl, tlCodes = tlCodes.toString(), line = line.toString(), row, searchPath = searchPath.toString(), this]() {
		initTealState(false);
		auto res = get_teal_signature_async(tl, tlCodes, line, row, searchPath);
		return Values::alloc(std::move(res));
	},
		[callback](Own<Values> values) {
			std::optional<std::list<TealInference>> res;
			values->get(res);
			callback(res);
		});
}

void LuaEngine::clearTealCompiler(bool reset) {
	if (!_tlState) return;
	auto tl = _tlState->L;
	auto thread = _tlState->thread;
	thread->runInMainSync([&]() {
		int top = lua_gettop(tl);
		DEFER(lua_settop(tl, top));
		lua_getglobal(tl, "package"); // package
		lua_getfield(tl, -1, "loaded"); // package loaded
		lua_getfield(tl, -1, "tl"); // package loaded tl
		lua_getfield(tl, -1, "dora_clear");
		lua_pushboolean(tl, reset ? 1 : 0);
		LuaEngine::call(tl, 1, 0); // clear(reset), package loaded tl
	});
}

std::list<LuaEngine::XmlToken> LuaEngine::completeXml(String xmlCodes) {
	XmlResolver resolver{};
	resolver.resolve(xmlCodes);
	auto input = xmlCodes.right(1);
	if (input == "<"_slice) {
		if (resolver.getCurrentElement().empty()) {
			auto words = DoraTag::shared().getSubElements("Dora"s);
			const auto& imports = resolver.getImports();
			words.insert(words.end(), imports.begin(), imports.end());
			words.push_back("Dora"s);
			std::list<LuaEngine::XmlToken> list;
			for (const auto& word : words) {
				list.push_back({word, word});
			}
			return list;
		} else {
			auto words = DoraTag::shared().getSubElements(resolver.getCurrentElement());
			if (DoraTag::shared().isElementNode(resolver.getCurrentElement()) || resolver.getCurrentElement() == "Stencil"sv) {
				const auto& imports = resolver.getImports();
				words.insert(words.end(), imports.begin(), imports.end());
			}
			std::list<LuaEngine::XmlToken> list;
			for (const auto& word : words) {
				list.push_back({word, word});
			}
			list.push_back({'/' + resolver.getCurrentElement(),
				"${1:}/"s + resolver.getCurrentElement()});
			return list;
		}
	} else if (xmlCodes.right(2) != "/>"_slice && input == ">"_slice) {
		if (!resolver.isCurrentInTag() && !resolver.getCurrentElement().empty() && resolver.getCurrentAttribute().empty()) {
			std::list<LuaEngine::XmlToken> list;
			list.push_back({"</"s + resolver.getCurrentElement() + '>',
				"${1:}</"s + resolver.getCurrentElement() + '>'});
			return list;
		}
	} else if (input == " "_slice || input == "\t"_slice || input == "\n"_slice) {
		if (resolver.isCurrentInTag() && !resolver.getCurrentElement().empty() && resolver.getCurrentAttribute().empty()) {
			auto words = DoraTag::shared().getAttributes(resolver.getCurrentElement());
			if (words.empty()) {
				bool importedTag = false;
				for (const auto& item : resolver.getImports()) {
					if (resolver.getCurrentElement() == item) {
						importedTag = true;
						break;
					}
				}
				if (importedTag) {
					words.push_back("Name"s);
					words.push_back("Ref"s);
				}
			}
			std::list<LuaEngine::XmlToken> list;
			for (const auto& word : words) {
				list.push_back({word, word});
			}
			return list;
		}
	} else if (input == "="_slice) {
		if (resolver.isCurrentInTag() && !resolver.getCurrentAttribute().empty()) {
			auto words = DoraTag::shared().getAttributeHints(resolver.getCurrentElement(), resolver.getCurrentAttribute());
			if (!words.empty()) {
				std::list<LuaEngine::XmlToken> list;
				for (const auto& word : words) {
					auto insertWord = '"' + word + '"';
					list.push_back({insertWord, insertWord});
				}
				return list;
			}
		}
		std::list<LuaEngine::XmlToken> list;
		list.push_back({"\"\""s, "\"${1:}\""s});
		list.push_back({"\"{}\""s, "\"{ ${1:} }\""s});
		return list;
	} else if (input == "/"_slice) {
		if (!resolver.getCurrentElement().empty()) {
			if (xmlCodes.right(2) == "</"_slice) {
				std::list<LuaEngine::XmlToken> list;
				list.push_back({resolver.getCurrentElement(), resolver.getCurrentElement()});
				return list;
			} else {
				std::list<LuaEngine::XmlToken> list;
				list.push_back({">"s, ">"s});
				return list;
			}
		}
	} else {
		if (resolver.isCurrentInTag() && !resolver.getCurrentElement().empty() && resolver.getCurrentAttribute().empty()) {
			auto words = DoraTag::shared().getAttributes(resolver.getCurrentElement());
			if (words.empty()) {
				bool importedTag = false;
				for (const auto& item : resolver.getImports()) {
					if (resolver.getCurrentElement() == item) {
						importedTag = true;
						break;
					}
				}
				if (importedTag) {
					words.push_back("Name"s);
					words.push_back("Ref"s);
				}
			}
			std::list<LuaEngine::XmlToken> list;
			for (const auto& word : words) {
				list.push_back({word, word});
			}
			return list;
		}
	}
	return {};
}
#endif

void LuaEngine::insertLuaLoader(lua_CFunction func, int index) {
	if (!func) return;
	lua_getglobal(L, "package"); // package
	lua_getfield(L, -1, "searchers"); // package, searchers
	// insert searcher into index 1
	lua_pushcfunction(L, func); // package, searchers, func
	for (int i = s_cast<int>(lua_rawlen(L, -2)) + 1; i > index; --i) {
		lua_rawgeti(L, -2, i - 1); // package, searchers, func, function
		// we call lua_rawgeti, so the searchers table now is at -3
		lua_rawseti(L, -3, i); // package, searchers, func
	}
	lua_rawseti(L, -2, index); // searchers[1] = func, package searchers
	lua_pop(L, 2); // stack empty
}

void LuaEngine::removeScriptHandler(int handler) {
	tolua_remove_function_by_refid(L, handler);
}

void LuaEngine::removePeer(Object* object) {
	if (object->isLuaReferenced()) {
		int refid = object->getLuaRef();
		lua_rawgeti(L, LUA_REGISTRYINDEX, TOLUA_REG_INDEX_UBOX); // ubox
		lua_rawgeti(L, -1, refid); // ubox ud
		if (!lua_toboolean(L, -1)) {
			lua_pushnil(L);
			lua_setuservalue(L, -2); // ud<nopeer>, ubox ud
		}
		lua_pop(L, 2); // empty
	}
}

bool LuaEngine::executeString(const std::string& codes) {
	luaL_loadstring(L, codes.c_str());
	return LuaEngine::execute(L, 0);
}

bool LuaEngine::executeProjectScript(String filename) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	// The Yue-aware dofile uses the exact file instead of module search order.
	lua_getglobal(L, Path::getExt(filename) == "yue" ? "dofile" : "require");
	lua_pushlstring(L, filename.c_str(), filename.size());
	if (!LuaEngine::call(L, 1, 1)) return false;
	if (!lua_isfunction(L, -1)) return true;
	lua_pushnil(L);
	return LuaEngine::call(L, 1, 0);
}

bool LuaEngine::executeModule(String module) {
	int top = lua_gettop(L);
	DEFER(lua_settop(L, top));
	lua_getglobal(L, "require"); // file, require
	lua_pushlstring(L, module.c_str(), module.size());
	int result = LuaEngine::call(L, 1, 0); // require(module)
	return result != 0;
}

void LuaEngine::pop(int count) {
	lua_pop(L, count);
}

void LuaEngine::push(Value* value) {
	if (value) {
		value->pushToLua(L);
	} else {
		lua_pushnil(L);
	}
}

void LuaEngine::push(String value) {
	lua_pushlstring(L, value.begin(), value.size());
}

void LuaEngine::push(const Vec2& value) {
	tolua_pushlight(L, value);
}

void LuaEngine::push(lua_State* L, Value* value) {
	if (value) {
		value->pushToLua(L);
	} else {
		lua_pushnil(L);
	}
}

void LuaEngine::push(lua_State* L, String value) {
	lua_pushlstring(L, value.begin(), value.size());
}

void LuaEngine::push(lua_State* L, const Vec2& value) {
	tolua_pushlight(L, value);
}

bool LuaEngine::to(bool& value, int index) {
	if (lua_isboolean(L, index)) {
		value = lua_toboolean(L, index) != 0;
		return true;
	}
	return false;
}

bool LuaEngine::to(std::string& value, int index) {
	if (lua_isstring(L, index)) {
		value = tolua_toslice(L, index, 0).toString();
		return true;
	}
	return false;
}

bool LuaEngine::to(Slice& value, int index) {
	if (lua_isstring(L, index)) {
		value = tolua_toslice(L, index, 0);
		return true;
	}
	return false;
}

bool LuaEngine::executeFunction(int handler, int paramCount) {
	return LuaEngine::execute(L, handler, paramCount);
}

void LuaEngine::executeReturn(LuaHandler*& luaHandler, int handler, int paramCount) {
	int top = lua_gettop(L) - paramCount;
	DEFER(lua_settop(L, top));
	if (LuaEngine::invoke(L, handler, paramCount, 1)) {
		int funcRef = tolua_ref_function(L, -1);
		if (funcRef > 0) {
			luaHandler = LuaHandler::create(funcRef);
		} else {
			Error("Lua callback should return another function.");
		}
	}
}

bool LuaEngine::isInLua() {
	return _callFromLua > 0;
}

bool LuaEngine::scriptHandlerEqual(int handlerA, int handlerB) {
	tolua_get_function_by_refid(L, handlerA);
	tolua_get_function_by_refid(L, handlerB);
	int result = lua_rawequal(L, -1, -2);
	lua_pop(L, 2);
	return result != 0;
}

bool LuaEngine::call(lua_State* L, int paramCount, int returnCount) {
	int functionIndex = -(paramCount + 1);
#if !defined(TOLUA_RELEASE) || BX_PLATFORM_EMSCRIPTEN
	int top = lua_gettop(L);
	int traceIndex = std::max(functionIndex + top, 1);
	int type = lua_type(L, functionIndex);
	switch (type) {
		case LUA_TFUNCTION: {
			lua_pushcfunction(L, dora_trace_back); // func args... traceback
			lua_insert(L, traceIndex); // traceback func args...

			++_callFromLua;
			int error = lua_pcall(L, paramCount, returnCount, traceIndex); // traceback result
			--_callFromLua;

			lua_remove(L, traceIndex); // result

			if (error) {
				return false;
			}
			break;
		}
		case LUA_TTHREAD: {
			int nres = 0;
			lua_State* co = lua_tothread(L, functionIndex);
			lua_xmove(L, co, paramCount);
			lua_pop(L, 1);
			++_callFromLua;
			int res = lua_resume(co, nullptr, paramCount, &nres);
			--_callFromLua;
			if (res != LUA_OK && res != LUA_YIELD) {
				dora_trace_back(co);
				return false;
			} else {
				lua_xmove(co, L, nres);
			}
			break;
		}
		default: {
			Error("[Lua] value at stack [{}] is not function or thread in LuaEngine::call", functionIndex);
			lua_pop(L, paramCount + 1); // remove function and arguments
			return false;
		}
	}
#else
	int type = lua_type(L, functionIndex);
	switch (type) {
		case LUA_TFUNCTION: {
			lua_call(L, paramCount, returnCount);
			break;
		}
		case LUA_TTHREAD: {
			int nres = 0;
			lua_State* co = lua_tothread(L, functionIndex);
			lua_xmove(L, co, paramCount);
			lua_pop(L, 1);
			int res = lua_resume(co, nullptr, paramCount, &nres);
			if (res == LUA_OK || res == LUA_YIELD) {
				lua_xmove(co, L, nres);
			}
			break;
		}
	}
#endif
	return true;
}

bool LuaEngine::execute(lua_State* L, int numArgs) {
	bool result = false;
	int top = lua_gettop(L) - numArgs - 1;
	if (LuaEngine::call(L, numArgs, 1)) {
		if (lua_isboolean(L, -1)) {
			result = lua_toboolean(L, -1) != 0;
		}
	} else {
		result = true; // if function call fails, return true to stop schedule related functions
	}
	lua_settop(L, top); // stack clear
	return result;
}

bool LuaEngine::execute(lua_State* L, int handler, int numArgs) {
	tolua_get_function_by_refid(L, handler); // args... func
	if (!tolua_isfunction(L, -1)) {
		Slice name = tolua_typename(L, -1);
		Error("[Lua] function refid '{}' referenced \"{}\" instead of lua function or thread.", handler, name.toString());
		lua_pop(L, 2 + numArgs);
		return true;
	}
	if (numArgs > 0) lua_insert(L, -(numArgs + 1)); // func args...
	return LuaEngine::execute(L, numArgs);
}

bool LuaEngine::invoke(lua_State* L, int handler, int numArgs, int numRets) {
	tolua_get_function_by_refid(L, handler); // args... func
	if (!tolua_isfunction(L, -1)) {
		Slice name = tolua_typename(L, -1);
		Error("[Lua] function refid '{}' referenced \"{}\" instead of lua function or thread.", handler, name.toString());
		lua_pop(L, 2 + numArgs);
		return false;
	}
	if (numArgs > 0) lua_insert(L, -(numArgs + 1)); // func args...
	return LuaEngine::call(L, numArgs, numRets);
}

NS_DORA_END
