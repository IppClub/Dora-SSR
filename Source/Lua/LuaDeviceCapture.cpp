#include "Const/Header.h"
#include "Input/VideoCapture.h"
#include "Input/MotionSensor.h"
extern "C" {
#include "lua.h"
#include "lauxlib.h"
}

NS_DORA_BEGIN
namespace {
template <class T> const char* sessionType();
template <> const char* sessionType<VideoCapture>() { return "Dora.VideoCapture"; }
template <> const char* sessionType<MotionSensor>() { return "Dora.MotionSensor"; }

template <class T> T*& checkSession(lua_State* L) {
	return *static_cast<T**>(luaL_checkudata(L, 1, sessionType<T>()));
}

template <class T> int closeSession(lua_State* L) {
	delete std::exchange(checkSession<T>(L), nullptr);
	return 0;
}

template <class T> void registerSession(lua_State* L, lua_CFunction read) {
	luaL_newmetatable(L, sessionType<T>());
	lua_pushcfunction(L, closeSession<T>);
	lua_setfield(L, -2, "__gc");
	lua_pushcfunction(L, closeSession<T>);
	lua_setfield(L, -2, "__close");
	const luaL_Reg methods[] = {{"read", read}, {"close", closeSession<T>}, {nullptr, nullptr}};
	luaL_newlib(L, methods);
	lua_setfield(L, -2, "__index");
	lua_pop(L, 1);
}

int unavailable(lua_State* L, const char* reason) {
	lua_pushnil(L);
	lua_pushstring(L, reason);
	return 2;
}

template <class T> int pushSession(lua_State* L, std::unique_ptr<T> handle, const std::string& error) {
	if (!handle) return unavailable(L, error.c_str());
	auto slot = static_cast<T**>(lua_newuserdatauv(L, sizeof(T*), 0));
	*slot = handle.release();
	luaL_setmetatable(L, sessionType<T>());
	return 1;
}

int listCameras(lua_State* L) {
	std::string error;
	auto devices = VideoCapture::devices(error);
	if (!error.empty()) return unavailable(L, error.c_str());
	lua_createtable(L, static_cast<int>(devices.size()), 0);
	int index = 1;
	for (const auto& device : devices) {
		lua_createtable(L, 0, 3);
		lua_pushinteger(L, device.id);
		lua_setfield(L, -2, "id");
		lua_pushstring(L, device.name.c_str());
		lua_setfield(L, -2, "name");
		lua_pushstring(L, device.position.c_str());
		lua_setfield(L, -2, "position");
		lua_rawseti(L, -2, index++);
	}
	return 1;
}

int openCamera(lua_State* L) {
	std::string error;
	if (lua_isinteger(L, 1)) {
		auto id = lua_tointeger(L, 1);
		if (id <= 0 || id > UINT32_MAX) return unavailable(L, "invalid camera ID");
		return pushSession(L, VideoCapture::open(static_cast<uint32_t>(id), error), error);
	}
	const char* const options[] = {"default", "front", "back", nullptr};
	auto index = luaL_checkoption(L, 1, "default", options);
	return pushSession(L, VideoCapture::open(options[index], error), error);
}

int readCamera(lua_State* L) {
	auto camera = checkSession<VideoCapture>(L);
	if (!camera) return unavailable(L, "closed");
	VideoCapture::Frame frame;
	std::string status;
	if (!camera->read(frame, status)) return unavailable(L, status.c_str());
	lua_pushlstring(L, frame.rgba.data(), frame.rgba.size());
	lua_pushinteger(L, frame.width);
	lua_pushinteger(L, frame.height);
	lua_pushinteger(L, frame.timestampUs);
	return 4;
}

int openMotion(lua_State* L) {
	const char* const types[] = {"accelerometer", "gyroscope", nullptr};
	auto kind = luaL_checkoption(L, 1, nullptr, types) == 0
		? MotionSensor::Kind::Accelerometer : MotionSensor::Kind::Gyroscope;
	std::string error;
	return pushSession(L, MotionSensor::open(kind, error), error);
}

int readMotion(lua_State* L) {
	auto sensor = checkSession<MotionSensor>(L);
	if (!sensor) return unavailable(L, "closed");
	float xyz[3];
	std::string error;
	if (!sensor->read(xyz, error)) return unavailable(L, error.c_str());
	for (float value : xyz) lua_pushnumber(L, value);
	lua_pushinteger(L, 0); // SDL polling has no hardware timestamp.
	return 4;
}
}

void registerVideoCapture(lua_State* L) {
	registerSession<VideoCapture>(L, readCamera);
	const luaL_Reg functions[] = {{"videoDevices", listCameras}, {"openVideo", openCamera}, {nullptr, nullptr}};
	luaL_setfuncs(L, functions, 0);
}

int luaopen_dora_motion(lua_State* L) {
	registerSession<MotionSensor>(L, readMotion);
	lua_newtable(L);
	lua_pushcfunction(L, openMotion);
	lua_setfield(L, -2, "open");
	return 1;
}
NS_DORA_END
