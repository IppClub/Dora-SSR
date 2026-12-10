#pragma once

#include <cstdint>
#include <string>
#include <string_view>

struct lua_State;

namespace Dora::LuaDebugger {

// Lua access is confined to the logic thread; request() only exchanges messages.
void install(lua_State* L);
void loaded(std::string_view chunk, std::string_view path, std::string_view code);
std::string request(std::string_view action, std::string_view body);
std::string stop();
void shutdown();
bool takeResumed();
void update();
bool cancelled();
bool active();
void retainCallback(lua_State* L, int reference, int index);
void releaseCallback(int reference);
uint64_t enterCallback(lua_State* L, int reference);
void leaveCallback(uint64_t previous);
bool callbackAllowed(int reference);

} // namespace Dora::LuaDebugger
