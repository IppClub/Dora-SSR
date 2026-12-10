// Standalone Lua API coverage; the real CLI/TSX suite is a separate check.
#include "Lua/LuaDebugger.h"
extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}
#include "rapidjson/document.h"
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <thread>

static void check(bool condition, const char* message) {
	if (!condition) {
		std::fprintf(stderr, "%s\n", message);
		std::abort();
	}
}
static int load(lua_State* L) {
	const char* code = "-- [ts]: Player.ts\nlocal hp = 100 -- 1\nlocal damage = 15 -- 2\nhp = hp - math.abs(damage) -- 3\nhp = hp + 1 -- 3\nhp = hp + 1 -- 4\nreturn hp -- 5\n";
	Dora::LuaDebugger::loaded("Player", "C:/project/Player.lua", code);
	check(luaL_loadbuffer(L, code, std::char_traits<char>::length(code), "Player") == LUA_OK, "load failed");
	return 1;
}
static rapidjson::Document request(const char* action, const std::string& fields = "") {
	auto response = Dora::LuaDebugger::request(action, "{\"session\":\"1\"" + fields + "}");
	rapidjson::Document json;
	json.Parse(response.c_str());
	check(!json.HasParseError(), response.c_str());
	return json;
}
int main() {
	auto L = luaL_newstate();
	luaL_openlibs(L);
	Dora::LuaDebugger::install(L);
	lua_pushcfunction(L, load);
	lua_setglobal(L, "loadProject");
	std::atomic<bool> done{false};
	std::thread controller([&] {
		auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(10);
		int hits = 0;
		while (!done) {
			check(std::chrono::steady_clock::now() < deadline, "pause timeout");
			auto state = request("status");
			if (state["success"].GetBool() && state["state"] == "paused") {
				++hits;
				auto pause = state["pause"].GetUint64();
				std::string identity = ",\"pause\":" + std::to_string(pause);
				auto stack = request("stack", identity);
				check(stack["success"].GetBool() && stack["entries"].Size() > 0, "stack failed");
				auto variables = request("variables", identity + ",\"frame\":0");
				check(variables["success"].GetBool(), "variables failed");
				if (hits == 1) {
					check(state["line"].GetInt() == 3, "wrong source line");
					bool hp = false;
					for (auto& item : variables["entries"].GetArray())
						if (item["name"] == "hp") hp = item["value"]["value"].GetInt() == 100;
					check(hp, "wrong local value");
					check(request("break/add", ",\"file\":\"Player.ts\",\"line\":4")["success"].GetBool(), "dynamic breakpoint failed");
					check(request("continue")["success"].GetBool(), "continue failed");
				} else {
					check(state["line"].GetInt() == 4, "same source statement paused twice");
					check(request("variables", ",\"pause\":0,\"frame\":0")["success"].GetBool() == false, "stale pause accepted");
					check(request("stop")["state"] == "stopping", "stop completed prematurely");
					break;
				}
			}
			std::this_thread::sleep_for(std::chrono::milliseconds(1));
		}
		check(hits == 2, "expected two breakpoint hits");
	});
	const char* test = R"lua(
local d = _DoraDebugger
local baseline = function() end
debug.sethook(baseline, '', 1000)
assert(d.begin('C:/project') == '1')
assert(d.request('break/add', '{"session":"1","file":"Player.ts","line":3}'))
handler_ran, business_ran, cleanup_ran = 0, 0, 0
local ok = d.run(function()
  debug.sethook(nil)
  local value <close> = setmetatable({}, {__close = function() cleanup_ran = cleanup_ran + 1 end})
  xpcall(function() loadProject()() end, function() handler_ran = handler_ran + 1 end)
  business_ran = business_ran + 1
end)
assert(not ok and d.cancelled())
assert(handler_ran == 0 and business_ran == 0 and cleanup_ran == 0)
d.finish(true)
assert(not d.active())
assert(debug.gethook() == baseline)
debug.sethook(nil)
-- Ordinary error handlers and coroutine yields still work.
local handler = false
xpcall(function() error('normal') end, function() handler = true end)
assert(handler)
local co = coroutine.create(function() coroutine.yield(1); return 2 end)
local ok, value = coroutine.resume(co); assert(ok and value == 1)
ok, value = coroutine.resume(co); assert(ok and value == 2)
local closed = false
local wrapped = coroutine.wrap(function()
  local resource <close> = setmetatable({}, {__close = function() closed = true end})
  error('normal wrapped error')
end)
assert(not pcall(wrapped) and closed)
)lua";
	int result = luaL_dostring(L, test);
	if (result != LUA_OK) std::fprintf(stderr, "%s\n", lua_tostring(L, -1));
	done = true;
	controller.join();
	check(result == LUA_OK, "Lua assertions failed");
	lua_close(L);
	std::puts("Lua debugger standalone checks passed");
}
