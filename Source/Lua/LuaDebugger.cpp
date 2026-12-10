#include "LuaDebugger.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
}

#include "rapidjson/document.h"
#include "rapidjson/stringbuffer.h"
#include "rapidjson/writer.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdlib>
#include <deque>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>

namespace Dora::LuaDebugger {
namespace {
using Json = rapidjson::Document;
using Value = rapidjson::Value;
std::mutex mutex;
std::condition_variable changed;
std::atomic<bool> cancelling{false}, resumed{false}, enabled{false};
std::string state = "stopped", session, root, stoppedFile;
int stoppedLine = 0;
uint64_t generation = 0, owner = 0, pause = 0;
uint64_t nextReference = 0;
lua_State* mainState = nullptr;
char ownersKey;
int cleanupReference = LUA_NOREF;
struct Hook {
	lua_Hook previous = nullptr;
	lua_Hook baseline = nullptr;
	int baselineMask = 0, baselineCount = 0;
	int baselineFunction = LUA_NOREF;
	int mask = 0, count = 0, ticks = 0, reference = LUA_NOREF;
	struct Statement {
		std::string source;
		int line = -1, luaLine = -1;
	};
	std::unordered_map<const void*, Statement> statements;
};
std::unordered_map<lua_State*, Hook> hooks;
std::unordered_map<int, uint64_t> callbacks;
struct Source {
	std::string file;
	std::vector<int> lines;
};
std::unordered_map<std::string, Source> sources;
struct Breakpoint {
	int id;
	std::string file;
	int line;
};
std::vector<Breakpoint> breakpoints;
int nextBreakpoint = 0;
struct Query {
	std::string action, body, result;
	uint64_t pause;
	bool done = false, expired = false;
};
std::deque<std::shared_ptr<Query>> queries;
std::unordered_map<uint64_t, int> references;
std::unordered_map<const void*, uint64_t> identities;
lua_CFunction originalSetHook, originalGetHook;

std::string encode(const Value& value) {
	rapidjson::StringBuffer buffer;
	rapidjson::Writer<rapidjson::StringBuffer> writer(buffer);
	value.Accept(writer);
	return {buffer.GetString(), buffer.GetSize()};
}
std::string error(const char* message) {
	Json value(rapidjson::kObjectType);
	value.AddMember("success", false, value.GetAllocator());
	value.AddMember("message", Value(message, value.GetAllocator()), value.GetAllocator());
	return encode(value);
}
std::string text(const Value& object, const char* key) {
	return object.IsObject() && object.HasMember(key) && object[key].IsString() ? object[key].GetString() : "";
}
int integer(const Value& object, const char* key, int fallback = 0) {
	return object.IsObject() && object.HasMember(key) && object[key].IsInt() ? object[key].GetInt() : fallback;
}
std::string path(std::string value) {
	std::replace(value.begin(), value.end(), '\\', '/');
	return value;
}
std::string projectPath(std::string value) {
	value = path(std::move(value));
	if (!value.empty() && value[0] != '/' && !(value.size() > 1 && value[1] == ':')) value = root + '/' + value;
	return value;
}
Json status() {
	Json result(rapidjson::kObjectType);
	auto& a = result.GetAllocator();
	result.AddMember("success", true, a);
	result.AddMember("session", Value(session.c_str(), a), a);
	result.AddMember("state", Value(state.c_str(), a), a);
	result.AddMember("pause", pause, a);
	result.AddMember("file", Value(stoppedFile.c_str(), a), a);
	result.AddMember("line", stoppedLine, a);
	Value points(rapidjson::kArrayType);
	for (const auto& point : breakpoints) {
		Value item(rapidjson::kObjectType);
		item.AddMember("id", point.id, a);
		item.AddMember("file", Value(point.file.c_str(), a), a);
		item.AddMember("line", point.line, a);
		points.PushBack(item, a);
	}
	result.AddMember("breakpoints", points, a);
	return result;
}
void dispatcher(lua_State* L, lua_Debug* ar);
void attach(lua_State* L, lua_State* parentState = nullptr) {
	if (hooks.count(L)) return;
	Hook hook;
	hook.previous = lua_gethook(L);
	hook.mask = lua_gethookmask(L);
	hook.count = lua_gethookcount(L);
	if (hook.previous == dispatcher) {
		auto parent = hooks.find(parentState);
		if (parent != hooks.end()) {
			hook.previous = parent->second.previous;
			hook.mask = parent->second.mask;
			hook.count = parent->second.count;
		} else
			hook = Hook{};
	}
	hook.baseline = hook.previous;
	hook.baselineMask = hook.mask;
	hook.baselineCount = hook.count;
	lua_pushcfunction(L, originalGetHook);
	lua_call(L, 0, 3);
	if (lua_isfunction(L, -3)) {
		lua_pushvalue(L, -3);
		hook.baselineFunction = luaL_ref(L, LUA_REGISTRYINDEX);
	}
	lua_pop(L, 3);
	lua_pushthread(L);
	hook.reference = luaL_ref(L, LUA_REGISTRYINDEX);
	hooks.emplace(L, hook);
	lua_sethook(L, dispatcher, LUA_MASKLINE | LUA_MASKCALL | LUA_MASKRET | LUA_MASKCOUNT, 1);
}
void clearReferences(lua_State* L) {
	for (auto [id, reference] : references) luaL_unref(L, LUA_REGISTRYINDEX, reference);
	references.clear();
	identities.clear();
}
uint64_t threadOwner(lua_State* L, int index) {
	lua_rawgetp(L, LUA_REGISTRYINDEX, &ownersKey);
	lua_pushvalue(L, index < 0 ? index - 1 : index);
	lua_rawget(L, -2);
	auto value = static_cast<uint64_t>(lua_tointeger(L, -1));
	lua_pop(L, 2);
	return value;
}
void ownThread(lua_State* L, int index) {
	lua_rawgetp(L, LUA_REGISTRYINDEX, &ownersKey);
	lua_pushvalue(L, index < 0 ? index - 1 : index);
	lua_pushinteger(L, static_cast<lua_Integer>(owner));
	lua_rawset(L, -3);
	lua_pop(L, 1);
	attach(lua_tothread(L, index), L);
}
Value scalar(lua_State* L, int index, Json::AllocatorType& a) {
	Value value(rapidjson::kObjectType);
	int type = lua_type(L, index);
	value.AddMember("type", Value(lua_typename(L, type), a), a);
	if (type == LUA_TUSERDATA && lua_getmetatable(L, index)) {
		lua_rawget(L, LUA_REGISTRYINDEX);
		if (lua_type(L, -1) == LUA_TSTRING)
			value.AddMember("class", Value(lua_tostring(L, -1), a), a);
		lua_pop(L, 1);
	}
	switch (type) {
		case LUA_TNIL: value.AddMember("value", Value(), a); break;
		case LUA_TBOOLEAN: value.AddMember("value", lua_toboolean(L, index) != 0, a); break;
		case LUA_TNUMBER:
			if (lua_isinteger(L, index))
				value.AddMember("value", static_cast<int64_t>(lua_tointeger(L, index)), a);
			else if (std::isfinite(lua_tonumber(L, index)))
				value.AddMember("value", static_cast<double>(lua_tonumber(L, index)), a);
			else {
				// JSON has no NaN/Infinity; preserve their Lua representation as text.
				lua_pushvalue(L, index);
				size_t size;
				const char* number = lua_tolstring(L, -1, &size);
				value.AddMember("value", Value(number, static_cast<rapidjson::SizeType>(size), a), a);
				lua_pop(L, 1);
			}
			break;
		case LUA_TSTRING: {
			size_t size;
			const char* str = lua_tolstring(L, index, &size);
			value.AddMember("value", Value(str, static_cast<rapidjson::SizeType>(std::min<size_t>(size, 4096)), a), a);
			value.AddMember("truncated", size > 4096, a);
			break;
		}
		default: {
			const void* identity = lua_topointer(L, index);
			auto found = identities.find(identity);
			uint64_t id;
			if (found != identities.end())
				id = found->second;
			else {
				id = ++nextReference;
				identities[identity] = id;
				lua_pushvalue(L, index);
				references[id] = luaL_ref(L, LUA_REGISTRYINDEX);
			}
			value.AddMember("reference", id, a);
			value.AddMember("expandable", type == LUA_TTABLE, a);
			break;
		}
	}
	return value;
}
std::pair<std::string, int> location(const lua_Debug& ar) {
	auto found = sources.find(ar.source ? ar.source : "");
	if (found != sources.end()) {
		const auto& source = found->second;
		int line = ar.currentline;
		if (line > 0 && static_cast<size_t>(line) < source.lines.size()) line = source.lines[line];
		return {source.file, line};
	}
	return {ar.source ? ar.source : "", ar.currentline};
}
std::string inspect(lua_State* L, const Query& query) {
	Json args;
	args.Parse(query.body.data(), query.body.size());
	Json result(rapidjson::kObjectType);
	auto& a = result.GetAllocator();
	result.AddMember("success", true, a);
	result.AddMember("pause", pause, a);
	Value entries(rapidjson::kArrayType);
	lua_Debug ar;
	if (query.action == "stack") {
		for (int level = 0; level < 128 && lua_getstack(L, level, &ar); ++level) {
			lua_getinfo(L, "nSl", &ar);
			auto [file, line] = location(ar);
			Value frame(rapidjson::kObjectType);
			frame.AddMember("frame", level, a);
			frame.AddMember("name", Value(ar.name ? ar.name : "", a), a);
			frame.AddMember("file", Value(file.c_str(), a), a);
			frame.AddMember("line", line, a);
			entries.PushBack(frame, a);
		}
	} else if (args.HasMember("reference") && args["reference"].IsUint64()) {
		auto found = references.find(args["reference"].GetUint64());
		if (found == references.end()) return error("expired variable reference");
		lua_rawgeti(L, LUA_REGISTRYINDEX, found->second);
		if (!lua_istable(L, -1)) {
			lua_pop(L, 1);
			return error("only Lua tables can be expanded");
		}
		int start = integer(args, "start"), count = integer(args, "count", 100);
		if (start < 0 || start > 100000 || count < 1 || count > 1000) {
			lua_pop(L, 1);
			return error("invalid variable page");
		}
		lua_pushnil(L);
		int i = 0;
		while (lua_next(L, -2)) {
			if (i++ >= start) {
				Value item(rapidjson::kObjectType);
				item.AddMember("key", scalar(L, -2, a), a);
				item.AddMember("value", scalar(L, -1, a), a);
				entries.PushBack(item, a);
			}
			lua_pop(L, 1);
			if (i >= start + count) {
				lua_pop(L, 1);
				break;
			}
		}
		lua_pop(L, 1);
	} else {
		int frame = integer(args, "frame", -1);
		if (frame < 0 || !lua_getstack(L, frame, &ar)) return error("invalid call frame");
		auto append = [&](const char* name, const char* scope) {
			Value item(rapidjson::kObjectType);
			item.AddMember("name", Value(name, a), a);
			item.AddMember("scope", Value(scope, a), a);
			item.AddMember("value", scalar(L, -1, a), a);
			entries.PushBack(item, a);
			lua_pop(L, 1);
		};
		for (int i = 1; i <= 1000; ++i) {
			const char* name = lua_getlocal(L, &ar, i);
			if (!name) break;
			append(name, "local");
		}
		lua_getinfo(L, "f", &ar);
		for (int i = 1; i <= 255; ++i) {
			const char* name = lua_getupvalue(L, -1, i);
			if (!name) break;
			append(name, "upvalue");
		}
		lua_pop(L, 1);
	}
	result.AddMember("entries", entries, a);
	return encode(result);
}
void pauseAt(lua_State* L, const std::string& file, int line) {
	std::unique_lock lock(mutex);
	state = "paused";
	stoppedFile = file;
	stoppedLine = line;
	++pause;
	while (state == "paused") {
		changed.wait(lock, [] {
			return state != "paused" || !queries.empty();
		});
		while (!queries.empty()) {
			auto query = queries.front();
			queries.pop_front();
			if (!query->expired && query->pause == pause && state == "paused") {
				lock.unlock();
				auto response = inspect(L, *query);
				lock.lock();
				query->result = std::move(response);
			} else
				query->result = error("pause has ended");
			query->done = true;
			changed.notify_all();
		}
	}
	clearReferences(L);
	resumed = true;
}
void dispatcher(lua_State* L, lua_Debug* ar) {
	// Never longjmp over C++ objects (including a held mutex).
	bool cancel = cancelled();
	if (!cancel && owner == generation && enabled) {
		if (ar->event == LUA_HOOKCALL || ar->event == LUA_HOOKRET || ar->event == LUA_HOOKTAILCALL) {
			auto found = hooks.find(L);
			if (found != hooks.end()) found->second.statements.erase(ar->i_ci);
		}
		if (ar->event == LUA_HOOKLINE) {
			lua_getinfo(L, "Sl", ar);
			bool hit = false;
			{
				auto [file, line] = location(*ar);
				auto& statement = hooks.at(L).statements[ar->i_ci];
				bool sameStatement = statement.source == file && statement.line == line && ar->currentline > statement.luaLine;
				statement.source = file;
				statement.line = line;
				statement.luaLine = ar->currentline;
				{
					std::lock_guard lock(mutex);
					hit = !sameStatement && std::any_of(breakpoints.begin(), breakpoints.end(), [&](const auto& point) {
						return point.file == file && point.line == line;
					});
				}
				if (hit) pauseAt(L, file, line);
			}
		}
		cancel = cancelled();
	}
	if (cancel) luaL_error(L, "debug run cancelled");
	auto found = hooks.find(L);
	if (found != hooks.end() && found->second.previous) {
		auto& hook = found->second;
		bool dispatch = ar->event == LUA_HOOKCOUNT ? (hook.count > 0 && ++hook.ticks >= hook.count)
												   : (hook.mask & (1 << (ar->event == LUA_HOOKTAILCALL ? LUA_HOOKCALL : ar->event))) != 0;
		if (dispatch) {
			if (ar->event == LUA_HOOKCOUNT) hook.ticks = 0;
			hook.previous(L, ar);
		}
	}
}
int setHook(lua_State* L) {
	lua_State* target = lua_isthread(L, 1) ? lua_tothread(L, 1) : L;
	int result = originalSetHook(L);
	auto found = hooks.find(target);
	if (found != hooks.end()) {
		found->second.previous = lua_gethook(target);
		found->second.mask = lua_gethookmask(target);
		found->second.count = lua_gethookcount(target);
		found->second.ticks = 0;
		lua_sethook(target, dispatcher, LUA_MASKLINE | LUA_MASKCALL | LUA_MASKRET | LUA_MASKCOUNT, 1);
	}
	return result;
}
int getHook(lua_State* L) {
	lua_State* target = lua_isthread(L, 1) ? lua_tothread(L, 1) : L;
	auto found = hooks.find(target);
	if (found == hooks.end()) return originalGetHook(L);
	auto& hook = found->second;
	lua_sethook(target, hook.previous, hook.mask, hook.count);
	int result = originalGetHook(L);
	lua_sethook(target, dispatcher, LUA_MASKLINE | LUA_MASKCALL | LUA_MASKRET | LUA_MASKCOUNT, 1);
	return result;
}
int guardError(lua_State* L) {
	if (cancelled()) return 1;
	lua_pushvalue(L, lua_upvalueindex(1));
	lua_insert(L, 1);
	lua_call(L, 1, 1);
	return 1;
}
int errorHandler(lua_State* L) {
	luaL_checktype(L, 1, LUA_TFUNCTION);
	lua_pushvalue(L, 1);
	lua_pushcclosure(L, guardError, 1);
	return 1;
}
int created(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTHREAD);
	if (owner) ownThread(L, 1);
	return 0;
}
int resumeThread(lua_State* L) {
	luaL_checktype(L, 1, LUA_TTHREAD);
	uint64_t target = threadOwner(L, 1);
	if (!target) {
		lua_pushvalue(L, lua_upvalueindex(1));
		lua_insert(L, 1);
		lua_call(L, lua_gettop(L) - 1, LUA_MULTRET);
		return lua_gettop(L);
	}
	bool closing = lua_toboolean(L, lua_upvalueindex(2));
	if (!closing && (target != generation || cancelling || !enabled)) {
		lua_pushboolean(L, false);
		lua_pushliteral(L, "debug run cancelled");
		return 2;
	}
	uint64_t previous = owner;
	owner = target;
	attach(lua_tothread(L, 1));
	lua_pushvalue(L, lua_upvalueindex(1));
	lua_insert(L, 1);
	int result = lua_pcall(L, lua_gettop(L) - 1, LUA_MULTRET, 0);
	owner = previous;
	if (result != LUA_OK) return lua_error(L);
	return lua_gettop(L);
}
int begin(lua_State* L) {
	luaL_checktype(L, 1, LUA_TSTRING);
	{
		std::lock_guard lock(mutex);
		if (enabled) {
			lua_pushnil(L);
			lua_pushliteral(L, "a debug run already exists");
			return 2;
		}
		root = path(lua_tostring(L, 1));
		while (!root.empty() && root.back() == '/') root.pop_back();
		++generation;
		session = std::to_string(generation);
		state = "starting";
		cancelling = false;
		enabled = true;
		breakpoints.clear();
		nextBreakpoint = 0;
		sources.clear();
		stoppedFile.clear();
		stoppedLine = 0;
	}
	lua_pushlstring(L, session.data(), session.size());
	return 1;
}
int run(lua_State* L) {
	luaL_checktype(L, 1, LUA_TFUNCTION);
	uint64_t previous = owner;
	owner = generation;
	attach(L);
	{
		std::lock_guard lock(mutex);
		if (!cancelling) state = "running";
	}
	int result = lua_pcall(L, lua_gettop(L) - 1, LUA_MULTRET, 0);
	owner = previous;
	lua_pushboolean(L, result == LUA_OK);
	lua_insert(L, 1);
	return lua_gettop(L);
}
int finish(lua_State* L) {
	// The service calls this only after scene cleanup has finished.
	for (auto& [thread, hook] : hooks) {
		if (hook.baselineFunction != LUA_NOREF) {
			lua_pushcfunction(L, originalSetHook);
			lua_rawgeti(L, LUA_REGISTRYINDEX, hook.reference);
			lua_rawgeti(L, LUA_REGISTRYINDEX, hook.baselineFunction);
			char mask[4];
			int size = 0;
			if (hook.baselineMask & LUA_MASKCALL) mask[size++] = 'c';
			if (hook.baselineMask & LUA_MASKRET) mask[size++] = 'r';
			if (hook.baselineMask & LUA_MASKLINE) mask[size++] = 'l';
			mask[size] = 0;
			lua_pushstring(L, mask);
			lua_pushinteger(L, hook.baselineCount);
			if (lua_pcall(L, 4, 0, 0) != LUA_OK) lua_pop(L, 1);
			luaL_unref(L, LUA_REGISTRYINDEX, hook.baselineFunction);
		}
		lua_sethook(thread, hook.baseline, hook.baselineMask, hook.baselineCount);
		luaL_unref(L, LUA_REGISTRYINDEX, hook.reference);
	}
	hooks.clear();
	clearReferences(L);
	{
		std::lock_guard lock(mutex);
		enabled = false;
		state = lua_toboolean(L, 1) ? "stopped" : "failed";
		changed.notify_all();
	}
	return 0;
}
int isCancelling(lua_State* L) {
	lua_pushboolean(L, cancelling);
	return 1;
}
int isActive(lua_State* L) {
	lua_pushboolean(L, enabled);
	return 1;
}
int sessionId(lua_State* L) {
	lua_pushlstring(L, session.data(), session.size());
	return 1;
}
int currentOwner(lua_State* L) {
	lua_pushinteger(L, static_cast<lua_Integer>(owner));
	return 1;
}
int allowed(lua_State* L) {
	auto id = static_cast<uint64_t>(luaL_checkinteger(L, 1));
	lua_pushboolean(L, id == 0 || (enabled && !cancelling && id == generation));
	return 1;
}
int cleanup(lua_State* L) {
	luaL_checktype(L, 1, LUA_TFUNCTION);
	if (cleanupReference != LUA_NOREF) luaL_unref(L, LUA_REGISTRYINDEX, cleanupReference);
	lua_pushvalue(L, 1);
	cleanupReference = luaL_ref(L, LUA_REGISTRYINDEX);
	return 0;
}
int handle(lua_State* L) {
	size_t size;
	const char* data = luaL_checklstring(L, 2, &size);
	auto response = request(luaL_checkstring(L, 1), {data, size});
	lua_pushlstring(L, response.data(), response.size());
	return 1;
}
} // namespace

bool cancelled() { return owner != 0 && (owner != generation || cancelling); }
bool active() { return enabled; }
bool takeResumed() { return resumed.exchange(false); }
std::string stop() {
	std::lock_guard lock(mutex);
	if (enabled) {
		cancelling = true;
		state = "stopping";
		changed.notify_all();
	}
	return encode(status());
}
void update() {
	if (!enabled || !cancelling || owner || cleanupReference == LUA_NOREF) return;
	lua_rawgeti(mainState, LUA_REGISTRYINDEX, cleanupReference);
	if (lua_pcall(mainState, 0, 0, 0) != LUA_OK) {
		lua_pop(mainState, 1);
		std::lock_guard lock(mutex);
		state = "failed";
		enabled = false;
	}
}
void shutdown() {
	std::lock_guard lock(mutex);
	cancelling = true;
	if (enabled) state = "stopping";
	changed.notify_all();
}
void retainCallback(lua_State* L, int reference, int index) {
	if (owner) {
		callbacks[reference] = owner;
		if (lua_isthread(L, index)) ownThread(L, index);
	}
}
void releaseCallback(int reference) { callbacks.erase(reference); }
bool callbackAllowed(int reference) {
	auto found = callbacks.find(reference);
	return found == callbacks.end() || (enabled && !cancelling && found->second == generation);
}
uint64_t enterCallback(lua_State* L, int reference) {
	uint64_t previous = owner;
	auto found = callbacks.find(reference);
	if (found != callbacks.end()) {
		owner = found->second;
		if (enabled) attach(L);
	}
	return previous;
}
void leaveCallback(uint64_t previous) { owner = previous; }
void loaded(std::string_view chunk, std::string_view file, std::string_view code) {
	if (!owner || !enabled) return;
	Source source;
	source.file = path(std::string(file));
	std::string_view header = code.substr(0, code.find('\n'));
	if (header.starts_with("-- [ts]: ") || header.starts_with("-- [tsx]: ")) {
		auto marker = header.find(": ");
		source.file = source.file.substr(0, source.file.find_last_of('/') + 1) + std::string(header.substr(marker + 2));
		source.file.erase(source.file.find_last_not_of("\r\n ") + 1);
		source.lines.push_back(0);
		int sourceLine = 0;
		while (!code.empty()) {
			auto end = code.find('\n');
			auto line = code.substr(0, end);
			auto comment = line.rfind("-- ");
			if (comment != std::string_view::npos) {
				std::string number(line.substr(comment + 3));
				char* tail;
				long value = std::strtol(number.c_str(), &tail, 10);
				if (tail != number.c_str() && value > 0 && value <= 0x7fffffff) sourceLine = static_cast<int>(value);
			}
			source.lines.push_back(sourceLine);
			if (end == std::string_view::npos) break;
			code.remove_prefix(end + 1);
		}
	}
	sources[std::string(chunk)] = std::move(source);
}

std::string request(std::string_view action, std::string_view body) {
	Json args;
	args.Parse(body.data(), body.size());
	if (args.HasParseError() || !args.IsObject()) return error("expected a JSON object");
	std::unique_lock lock(mutex);
	if (text(args, "session") != session || session.empty()) return error("unknown debug session");
	if (action == "status") return encode(status());
	if (!enabled) return error("debug session has ended");
	if (action == "stop") {
		cancelling = true;
		state = "stopping";
		changed.notify_all();
		return encode(status());
	}
	if (action == "continue") {
		if (state != "paused") return error("debug run is not paused");
		state = "running";
		changed.notify_all();
		return encode(status());
	}
	if (action == "break/add") {
		std::string file = text(args, "file");
		int line = integer(args, "line");
		if (file.empty() || line < 1) return error("expected source file and positive integer line");
		Breakpoint point{++nextBreakpoint, projectPath(file), line};
		breakpoints.push_back(point);
		auto result = status();
		result.AddMember("breakpoint", point.id, result.GetAllocator());
		result.AddMember("registered", true, result.GetAllocator());
		return encode(result);
	}
	if (action == "break/remove") {
		int id = integer(args, "id");
		auto found = std::find_if(breakpoints.begin(), breakpoints.end(), [&](const auto& point) {
			return point.id == id;
		});
		if (found == breakpoints.end()) return error("unknown breakpoint");
		breakpoints.erase(found);
		return encode(status());
	}
	if (action != "stack" && action != "variables") return error("unknown debug operation");
	if (state != "paused") return error("debug run is not paused");
	if (!args.HasMember("pause") || !args["pause"].IsUint64() || args["pause"].GetUint64() != pause) return error("expired pause identity");
	auto query = std::make_shared<Query>();
	query->action = action;
	query->body = body;
	query->pause = pause;
	queries.push_back(query);
	changed.notify_all();
	if (!changed.wait_for(lock, std::chrono::seconds(3), [&] {
			return query->done;
		})) {
		query->expired = true;
		return error("debug query timed out");
	}
	return query->result;
}

void install(lua_State* L) {
	mainState = L;
	lua_newtable(L);
	lua_newtable(L);
	lua_pushliteral(L, "k");
	lua_setfield(L, -2, "__mode");
	lua_setmetatable(L, -2);
	lua_rawsetp(L, LUA_REGISTRYINDEX, &ownersKey);
	lua_getglobal(L, "debug");
	lua_getfield(L, -1, "sethook");
	originalSetHook = lua_tocfunction(L, -1);
	lua_pop(L, 1);
	lua_getfield(L, -1, "gethook");
	originalGetHook = lua_tocfunction(L, -1);
	lua_pop(L, 1);
	lua_pushcfunction(L, setHook);
	lua_setfield(L, -2, "sethook");
	lua_pushcfunction(L, getHook);
	lua_setfield(L, -2, "gethook");
	lua_pop(L, 1);
	const luaL_Reg functions[] = {{"begin", begin}, {"run", run}, {"finish", finish}, {"cancelled", isCancelling}, {"active", isActive}, {"session", sessionId}, {"request", handle}, {"created", created}, {"errorHandler", errorHandler}, {"owner", currentOwner}, {"allowed", allowed}, {"cleanup", cleanup}, {nullptr, nullptr}};
	luaL_newlib(L, functions);
	lua_getglobal(L, "coroutine");
	lua_getfield(L, -1, "resume");
	lua_pushboolean(L, false);
	lua_pushcclosure(L, resumeThread, 2);
	lua_setfield(L, -2, "resume");
	lua_getfield(L, -1, "close");
	lua_pushboolean(L, true);
	lua_pushcclosure(L, resumeThread, 2);
	lua_setfield(L, -2, "close");
	lua_pop(L, 1);
	lua_setglobal(L, "_DoraDebugger");
	const char* wrappers = R"lua(
local debugger = _DoraDebugger
local create, resume, wrap = coroutine.create, coroutine.resume, coroutine.wrap
local pack, unpack, raise = table.pack, table.unpack, error
coroutine.create = function(f)
  local co = create(f)
  debugger.created(co)
  return co
end
coroutine.wrap = function(f)
  if debugger.owner() == 0 then return wrap(f) end
  local co = coroutine.create(f)
  return function(...)
    local result = pack(resume(co, ...))
    if not result[1] then coroutine.close(co); raise(result[2], 2) end
    return unpack(result, 2, result.n)
  end
end
local protected = xpcall
xpcall = function(f, handler, ...)
  if debugger.owner() == 0 then return protected(f, handler, ...) end
  return protected(f, debugger.errorHandler(handler), ...)
end
local setmeta = setmetatable
setmetatable = function(value, mt)
  local id = debugger.owner()
  if id ~= 0 and type(mt) == "table" then
    for _, key in ipairs({"__gc", "__close"}) do
      local f = rawget(mt, key)
      if type(f) == "function" and debug.getinfo(f, "S").what ~= "C" then
        mt[key] = function(...)
          if debugger.allowed(id) then return f(...) end
        end
      end
    end
  end
  return setmeta(value, mt)
end
)lua";
	if (luaL_loadstring(L, wrappers) == LUA_OK) lua_call(L, 0, 0);
}
} // namespace Dora::LuaDebugger
