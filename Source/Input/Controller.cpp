/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Input/Controller.h"

#include "Basic/Application.h"
#include "Basic/Content.h"
#include "Event/Event.h"
#include "Input/Keyboard.h"

#include "Input/SDLGamepadCompat.h"
#include "SDL.h"

#include <sstream>

NS_DORA_BEGIN

#define DORA_VIRTUAL_GAMEPAD_SUPPORTED (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX)

static DoraGamepadAxis gamepadAxisFromLove(std::string_view name) {
	if (name == "leftx") return DORA_GAMEPAD_AXIS_LEFTX;
	if (name == "lefty") return DORA_GAMEPAD_AXIS_LEFTY;
	if (name == "rightx") return DORA_GAMEPAD_AXIS_RIGHTX;
	if (name == "righty") return DORA_GAMEPAD_AXIS_RIGHTY;
	if (name == "triggerleft") return DORA_GAMEPAD_AXIS_TRIGGERLEFT;
	if (name == "triggerright") return DORA_GAMEPAD_AXIS_TRIGGERRIGHT;
	return DORA_GAMEPAD_AXIS_INVALID;
}

static DoraGamepadButton gamepadButtonFromLove(std::string_view name) {
	if (name == "a") return DORA_GAMEPAD_BUTTON_A;
	if (name == "b") return DORA_GAMEPAD_BUTTON_B;
	if (name == "x") return DORA_GAMEPAD_BUTTON_X;
	if (name == "y") return DORA_GAMEPAD_BUTTON_Y;
	if (name == "back") return DORA_GAMEPAD_BUTTON_BACK;
	if (name == "guide") return DORA_GAMEPAD_BUTTON_GUIDE;
	if (name == "start") return DORA_GAMEPAD_BUTTON_START;
	if (name == "leftstick") return DORA_GAMEPAD_BUTTON_LEFTSTICK;
	if (name == "rightstick") return DORA_GAMEPAD_BUTTON_RIGHTSTICK;
	if (name == "leftshoulder") return DORA_GAMEPAD_BUTTON_LEFTSHOULDER;
	if (name == "rightshoulder") return DORA_GAMEPAD_BUTTON_RIGHTSHOULDER;
	if (name == "dpup") return DORA_GAMEPAD_BUTTON_DPAD_UP;
	if (name == "dpdown") return DORA_GAMEPAD_BUTTON_DPAD_DOWN;
	if (name == "dpleft") return DORA_GAMEPAD_BUTTON_DPAD_LEFT;
	if (name == "dpright") return DORA_GAMEPAD_BUTTON_DPAD_RIGHT;
	return DORA_GAMEPAD_BUTTON_INVALID;
}

static std::string sdlGamepadInputName(std::string_view name) {
	if (const auto axis = gamepadAxisFromLove(name); axis != DORA_GAMEPAD_AXIS_INVALID)
		return doraGamepadStringForAxis(axis);
	if (const auto button = gamepadButtonFromLove(name); button != DORA_GAMEPAD_BUTTON_INVALID)
		return doraGamepadStringForButton(button);
	return {};
}

static int hatMaskFromLove(std::string_view name) {
	if (name == "c") return SDL_HAT_CENTERED;
	if (name == "u") return SDL_HAT_UP;
	if (name == "r") return SDL_HAT_RIGHT;
	if (name == "d") return SDL_HAT_DOWN;
	if (name == "l") return SDL_HAT_LEFT;
	if (name == "ru") return SDL_HAT_RIGHTUP;
	if (name == "rd") return SDL_HAT_RIGHTDOWN;
	if (name == "lu") return SDL_HAT_LEFTUP;
	if (name == "ld") return SDL_HAT_LEFTDOWN;
	return -1;
}

static std::string loveHatFromMask(int value) {
	switch (value) {
		case SDL_HAT_UP: return "u";
		case SDL_HAT_RIGHT: return "r";
		case SDL_HAT_DOWN: return "d";
		case SDL_HAT_LEFT: return "l";
		case SDL_HAT_RIGHTUP: return "ru";
		case SDL_HAT_RIGHTDOWN: return "rd";
		case SDL_HAT_LEFTUP: return "lu";
		case SDL_HAT_LEFTDOWN: return "ld";
		default: return "c";
	}
}

static void removeControllerBind(std::string& mapping, const std::string& bind) {
	auto position = mapping.find(bind + ',');
	if (position == std::string::npos) {
		position = mapping.rfind(bind);
		if (position == std::string::npos || position != mapping.size() - bind.size()) return;
	}
	auto start = mapping.rfind(',', position);
	if (start == std::string::npos || start >= mapping.size() - 1) return;
	++start;
	auto end = mapping.find(',', start + 1);
	if (end == std::string::npos) end = mapping.size() - 1;
	mapping.replace(start, end - start + 1, "");
}

#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
static bool isVirtualGamepadEnabledFromEnvironment() {
	auto value = SDL_getenv("DORA_VIRTUAL_CONTROLLER");
	return value && SDL_strcasecmp(value, "0") != 0 && SDL_strcasecmp(value, "false") != 0;
}

static int32_t gamepadInstanceIdFromDeviceIndex(int32_t index) {
#if SDL_VERSION_ATLEAST(3, 0, 0)
	return index;
#else
	return SDL_JoystickGetDeviceInstanceID(index);
#endif
}

static Uint32 makeControllerButtonMask() {
	Uint32 mask = 0;
	for (int i = 0; i < DORA_GAMEPAD_BUTTON_COUNT; ++i) {
		mask |= 1u << i;
	}
	return mask;
}

static Uint32 makeControllerAxisMask() {
	Uint32 mask = 0;
	for (int i = 0; i < DORA_GAMEPAD_AXIS_COUNT; ++i) {
		mask |= 1u << i;
	}
	return mask;
}
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED

Controller::Controller() {
	static_assert(sizeof(SDL_JoystickID) <= sizeof(DeviceID), "can not hold SDL_JoystickID in DeviceID");
}

Controller::~Controller() { }

bool Controller::initInRender() {
#if !SDL_VERSION_ATLEAST(3, 0, 0)
	SDL_SetHint(SDL_HINT_ACCELEROMETER_AS_JOYSTICK, "0");
#endif
	auto time = SharedApplication.getCurrentTime();
	if (SharedContent.exist("gamecontrollerdb.txt"_slice)) {
		int64_t size = 0;
		uint8_t* buffer = SharedContent.loadUnsafe("gamecontrollerdb.txt"_slice, size);
		OwnArray<uint8_t> data(buffer);
		if (size > 0) {
			const char* platform = SDL_GetPlatform();
			auto str = std::string{r_cast<const char*>(data.get()), s_cast<size_t>(size)};
			char *line, *line_end, *tmp, *comma, line_platform[64];
			size_t db_size = str.size(), platform_len;
			char* buf = &str[0];
			line = buf;
			auto platformStr = "platform:"sv;
			while (line < buf + db_size) {
				line_end = SDL_strchr(line, '\n');
				if (line_end != nullptr) {
					*line_end = '\0';
				} else {
					line_end = buf + db_size;
				}
				tmp = SDL_strstr(line, platformStr.data());
				if (tmp != nullptr) {
					tmp += platformStr.size();
					comma = SDL_strchr(tmp, ',');
					if (comma != nullptr) {
						platform_len = comma - tmp + 1;
						if (platform_len + 1 < SDL_arraysize(line_platform)) {
							SDL_strlcpy(line_platform, tmp, platform_len);
							if (SDL_strncasecmp(line_platform, platform, platform_len) == 0) {
								if (doraAddGamepadMapping(line) < 0) {
									Error("failed to load controller mapping: {}", line);
								}
							}
						}
					}
				}
				line = line_end + 1;
			}
			auto deltaTime = SharedApplication.getCurrentTime() - time;
			SharedApplication.invokeInLogic([deltaTime]() {
				Event::send(Profiler::EventName, "Loader"s, "gamecontrollerdb.txt"s, 0, deltaTime);
			});
		}
	}
#if SDL_VERSION_ATLEAST(3, 0, 0)
	int joystickCount = 0;
	SDL_JoystickID* joystickIds = SDL_GetJoysticks(&joystickCount);
	if (joystickIds) {
		for (int i = 0; i < joystickCount; ++i) {
			addControllerInRender(s_cast<int32_t>(joystickIds[i]));
		}
		SDL_free(joystickIds);
	}
#else
	for (int i = 0; i < SDL_NumJoysticks(); ++i) {
		addControllerInRender(SDL_JoystickGetDeviceInstanceID(i));
	}
#endif
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
	if (isVirtualGamepadEnabledFromEnvironment()) {
		_virtualGamepadRequested.store(true, std::memory_order_relaxed);
		setVirtualGamepadEnabledInRender(true);
	}
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
	return true;
}

bool Controller::isVirtualGamepadEnabled() const {
	return _virtualGamepadEnabled.load(std::memory_order_relaxed);
}

void Controller::setVirtualGamepadEnabled(bool enabled) {
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
	if (_virtualGamepadRequested.exchange(enabled, std::memory_order_relaxed) == enabled) return;
	if (enabled) {
		// Key-up events are intentionally blocked in virtual gamepad mode, so
		// discard any keyboard state accumulated before the switch.
		SharedKeyboard.clearStates();
	}
	SharedApplication.invokeInRender([this, enabled]() {
		setVirtualGamepadEnabledInRender(enabled);
	});
#else
	DORA_UNUSED_PARAM(enabled);
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
}

void Controller::setVirtualGamepadEnabledInRender(bool enabled) {
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
	if (enabled == isVirtualGamepadEnabled()) return;
	if (enabled && !_devVirtualJoystick) {
#if SDL_VERSION_ATLEAST(3, 0, 0)
		SDL_VirtualJoystickDesc desc;
		SDL_INIT_INTERFACE(&desc);
		desc.type = DORA_JOYSTICK_TYPE_GAMEPAD;
		desc.naxes = DORA_GAMEPAD_AXIS_COUNT;
		desc.nbuttons = DORA_GAMEPAD_BUTTON_COUNT;
		desc.button_mask = makeControllerButtonMask();
		desc.axis_mask = makeControllerAxisMask();
		desc.name = "Dora Virtual Gamepad";
		_devVirtualDeviceIndex = SDL_AttachVirtualJoystick(&desc);
		if (_devVirtualDeviceIndex <= 0) _devVirtualDeviceIndex = -1;
#elif SDL_VERSION_ATLEAST(2, 24, 0)
		SDL_VirtualJoystickDesc desc;
		SDL_zero(desc);
		desc.version = SDL_VIRTUAL_JOYSTICK_DESC_VERSION;
		desc.type = DORA_JOYSTICK_TYPE_GAMEPAD;
		desc.naxes = DORA_GAMEPAD_AXIS_COUNT;
		desc.nbuttons = DORA_GAMEPAD_BUTTON_COUNT;
		desc.button_mask = makeControllerButtonMask();
		desc.axis_mask = makeControllerAxisMask();
		desc.name = "Dora Virtual Gamepad";
		_devVirtualDeviceIndex = SDL_JoystickAttachVirtualEx(&desc);
#else
		_devVirtualDeviceIndex = SDL_JoystickAttachVirtual(DORA_JOYSTICK_TYPE_GAMEPAD, DORA_GAMEPAD_AXIS_COUNT, DORA_GAMEPAD_BUTTON_COUNT, 0);
#endif
		if (_devVirtualDeviceIndex >= 0) {
			addControllerInRender(gamepadInstanceIdFromDeviceIndex(_devVirtualDeviceIndex));
			Info("enabled Dora virtual gamepad. Keyboard mapping: Arrow keys/WASD=D-pad, J=A, K=B, U=X, I=Y/context, Tab/Ctrl=Back, Q=L1, E=R1, Enter=Start.");
		} else {
			Warn("failed to attach Dora virtual gamepad! {}", SDL_GetError());
			_virtualGamepadRequested.store(false, std::memory_order_relaxed);
			return;
		}
	}
	if (!enabled && _devVirtualJoystick) {
		for (int i = 0; i < DORA_GAMEPAD_BUTTON_COUNT; ++i) {
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), i, 0);
		}
		doraJoystickUpdate();
	}
	_virtualGamepadEnabled.store(enabled, std::memory_order_relaxed);
#else
	DORA_UNUSED_PARAM(enabled);
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
}

bool Controller::isButtonDown(int controllerId, String name) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id == controllerId) {
			const auto& buttonMap = device.second->buttonMap;
			if (auto it = buttonMap.find(name); it != buttonMap.end()) {
				return !it->second.oldState && it->second.newState;
			}
		}
	}
	return false;
}

bool Controller::isButtonUp(int controllerId, String name) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id == controllerId) {
			const auto& buttonMap = device.second->buttonMap;
			if (auto it = buttonMap.find(name); it != buttonMap.end()) {
				return it->second.oldState && !it->second.newState;
			}
		}
	}
	return false;
}

bool Controller::isButtonPressed(int controllerId, String name) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id == controllerId) {
			const auto& buttonMap = device.second->buttonMap;
			if (auto it = buttonMap.find(name); it != buttonMap.end()) {
				return it->second.newState;
			}
		}
	}
	return false;
}

float Controller::getAxis(int controllerId, String name) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id == controllerId) {
			const auto& axisMap = device.second->axisMap;
			if (auto it = axisMap.find(name); it != axisMap.end()) {
				return it->second;
			}
		}
	}
	return 0.0f;
}

std::vector<int> Controller::getControllerIds() const {
	std::vector<int> ids;
	ids.reserve(_deviceMap.size());
	for (const auto& device : _deviceMap) {
		ids.push_back(device.second->id);
	}
	std::sort(ids.begin(), ids.end());
	return ids;
}

String Controller::getControllerName(int controllerId) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id == controllerId) return device.second->name;
	}
	return Slice::Empty;
}

Controller::DeviceInfo Controller::getControllerInfo(int controllerId) const {
	DeviceInfo info;
	for (const auto& device : _deviceMap) {
		if (device.second->id != controllerId) continue;
		auto controller = s_cast<DoraGamepad*>(device.second->controller);
		auto joystick = doraGetGamepadJoystick(controller);
		char guid[33] = {};
		doraGUIDToString(doraJoystickGUID(joystick), guid, sizeof(guid));
		info.guid = guid;
		info.instanceId = doraJoystickInstanceID(joystick);
		info.vendorId = doraGamepadVendor(controller);
		info.productId = doraGamepadProduct(controller);
		info.productVersion = doraGamepadProductVersion(controller);
		info.axisCount = doraJoystickNumAxes(joystick);
		info.buttonCount = doraJoystickNumButtons(joystick);
		info.hatCount = doraJoystickNumHats(joystick);
		info.vibrationSupported = doraGamepadHasRumble(controller);
		return info;
	}
	return info;
}

float Controller::getControllerAxis(int controllerId, int axis) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id != controllerId) continue;
		auto joystick = doraGetGamepadJoystick(s_cast<DoraGamepad*>(device.second->controller));
		if (axis < 0 || axis >= doraJoystickNumAxes(joystick)) return 0.0f;
		const Sint16 value = doraJoystickAxis(joystick, axis);
		return value < 0 ? s_cast<float>(value) / 32768.0f : s_cast<float>(value) / 32767.0f;
	}
	return 0.0f;
}

int Controller::getControllerHat(int controllerId, int hat) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id != controllerId) continue;
		auto joystick = doraGetGamepadJoystick(s_cast<DoraGamepad*>(device.second->controller));
		if (hat < 0 || hat >= doraJoystickNumHats(joystick)) return SDL_HAT_CENTERED;
		return doraJoystickHat(joystick, hat);
	}
	return SDL_HAT_CENTERED;
}

bool Controller::isControllerButtonPressed(int controllerId, int button) const {
	for (const auto& device : _deviceMap) {
		if (device.second->id != controllerId) continue;
		auto joystick = doraGetGamepadJoystick(s_cast<DoraGamepad*>(device.second->controller));
		return button >= 0 && button < doraJoystickNumButtons(joystick)
			&& doraJoystickButton(joystick, button) != 0;
	}
	return false;
}

bool Controller::setControllerVibration(int controllerId, float left, float right, double duration) {
	for (const auto& device : _deviceMap) {
		if (device.second->id != controllerId) continue;
		auto controller = s_cast<DoraGamepad*>(device.second->controller);
		if (!doraGamepadHasRumble(controller)) return false;
		const Uint16 low = s_cast<Uint16>(Math::clamp(left, 0.0f, 1.0f) * 65535.0f);
		const Uint16 high = s_cast<Uint16>(Math::clamp(right, 0.0f, 1.0f) * 65535.0f);
		const Uint32 milliseconds = duration < 0.0
			? std::numeric_limits<Uint32>::max()
			: s_cast<Uint32>(Math::clamp(duration * 1000.0, 0.0,
				s_cast<double>(std::numeric_limits<Uint32>::max())));
		return doraGamepadRumble(controller, low, high, milliseconds);
	}
	return false;
}

bool Controller::setGamepadMapping(std::string_view guid, std::string_view gamepadInput,
	std::string_view inputType, int index, std::string_view hat, std::string& error) {
	if (guid.size() != 32) {
		error = "Invalid joystick GUID: " + std::string(guid);
		return false;
	}
	const std::string inputName = sdlGamepadInputName(gamepadInput);
	if (inputName.empty()) {
		error = "Invalid gamepad axis/button: " + std::string(gamepadInput);
		return false;
	}
	if (index < 0) {
		error = "Invalid joystick input value";
		return false;
	}
	std::string bind;
	if (inputType == "axis") bind = "a" + std::to_string(index);
	else if (inputType == "button") bind = "b" + std::to_string(index);
	else if (inputType == "hat") {
		const int mask = hatMaskFromLove(hat);
		if (mask <= SDL_HAT_CENTERED) {
			error = "Invalid joystick hat: " + std::string(hat);
			return false;
		}
		bind = "h" + std::to_string(index) + "." + std::to_string(mask);
	} else {
		error = "Invalid joystick input type: " + std::string(inputType);
		return false;
	}

	const DoraJoystickGUID sdlGuid = doraGUIDFromString(std::string(guid).c_str());
	std::string mapping;
	if (char* existing = doraGamepadMappingForGUID(sdlGuid)) {
		mapping = existing;
		SDL_free(existing);
	} else {
		std::string name = "Controller";
		for (const auto& [deviceId, device] : _deviceMap) {
			(void)deviceId;
			auto joystick = doraGetGamepadJoystick(s_cast<DoraGamepad*>(device->controller));
			char currentGuid[33] = {};
			doraGUIDToString(doraJoystickGUID(joystick), currentGuid, sizeof(currentGuid));
			if (guid == currentGuid) {
				name = device->name;
				break;
			}
		}
		mapping = std::string(guid) + "," + name + ",";
	}
	if (!mapping.empty() && mapping.back() != ',') mapping += ',';
	removeControllerBind(mapping, bind);
	const std::string replacement = inputName + ':' + bind + ',';
	if (const auto position = mapping.find(',' + inputName + ':'); position != std::string::npos) {
		auto end = mapping.find(',', position + 1);
		if (end == std::string::npos) end = mapping.size() - 1;
		mapping.replace(position + 1, end - position, replacement);
	} else if (const auto platform = mapping.find("platform:"); platform != std::string::npos) {
		mapping.insert(platform, replacement);
	} else {
		mapping += replacement;
	}
	if (doraAddGamepadMapping(mapping.c_str()) < 0) {
		error = SDL_GetError();
		return false;
	}
	_recentGamepadGuids.insert(std::string(guid));
	error.clear();
	return true;
}

bool Controller::loadGamepadMappings(std::string_view mappings, std::string& error) {
	std::istringstream stream{std::string(mappings)};
	std::string mapping;
	bool success = false;
	while (std::getline(stream, mapping)) {
		if (mapping.empty() || mapping.front() == '#') continue;
		if (const auto start = mapping.find("platform:"); start != std::string::npos) {
			const auto valueStart = start + sizeof("platform:") - 1;
			const auto end = mapping.find(',', valueStart);
			const std::string_view platform(mapping.data() + valueStart,
				(end == std::string::npos ? mapping.size() : end) - valueStart);
			if (platform != SDL_GetPlatform()) {
				success = true;
				continue;
			}
			mapping.erase(start, (end == std::string::npos ? mapping.size() : end + 1) - start);
		}
		if (doraAddGamepadMapping(mapping.c_str()) >= 0) {
			success = true;
			const auto comma = mapping.find(',');
			if (comma == 32) _recentGamepadGuids.insert(mapping.substr(0, comma));
		}
	}
	if (!success && !mappings.empty()) {
		error = "Invalid gamepad mappings";
		return false;
	}
	error.clear();
	return true;
}

std::string Controller::saveGamepadMappings() const {
	std::string output;
	for (const auto& guid : _recentGamepadGuids) {
		const DoraJoystickGUID sdlGuid = doraGUIDFromString(guid.c_str());
		char* raw = doraGamepadMappingForGUID(sdlGuid);
		if (!raw) continue;
		std::string mapping(raw);
		SDL_free(raw);
		if (mapping.empty() || mapping.back() != ',') mapping += ',';
		if (mapping.find("platform:") == std::string::npos)
			mapping += "platform:" + std::string(SDL_GetPlatform()) + ',';
		output += mapping + '\n';
	}
	return output;
}

std::string Controller::getGamepadMappingString(std::string_view guid) const {
	if (guid.size() != 32) return {};
	const DoraJoystickGUID sdlGuid = doraGUIDFromString(std::string(guid).c_str());
	char* raw = doraGamepadMappingForGUID(sdlGuid);
	if (!raw) return {};
	std::string mapping(raw);
	SDL_free(raw);
	if (mapping.empty() || mapping.back() != ',') mapping += ',';
	if (mapping.find("platform:") == std::string::npos)
		mapping += "platform:" + std::string(SDL_GetPlatform());
	return mapping;
}

std::optional<Controller::GamepadMapping> Controller::getControllerGamepadMapping(
	int controllerId, std::string_view gamepadInput) const {
	for (const auto& [deviceId, device] : _deviceMap) {
		(void)deviceId;
		if (device->id != controllerId) continue;
		auto controller = s_cast<DoraGamepad*>(device->controller);
		DoraGamepadBind bind;
		if (const auto axis = gamepadAxisFromLove(gamepadInput); axis != DORA_GAMEPAD_AXIS_INVALID)
			bind = doraGetGamepadBind(controller, true, axis);
		else if (const auto button = gamepadButtonFromLove(gamepadInput); button != DORA_GAMEPAD_BUTTON_INVALID)
			bind = doraGetGamepadBind(controller, false, button);
		else
			return std::nullopt;
		GamepadMapping result;
		switch (bind.type) {
			case 0:
				result.inputType = "axis";
				result.index = bind.index;
				break;
			case 1:
				result.inputType = "button";
				result.index = bind.index;
				break;
			case 2:
				result.inputType = "hat";
				result.index = bind.index;
				result.hat = loveHatFromMask(bind.hatMask);
				break;
			default: return std::nullopt;
		}
		return result;
	}
	return std::nullopt;
}

std::string Controller::getControllerGamepadMappingString(int controllerId) const {
	for (const auto& [deviceId, device] : _deviceMap) {
		(void)deviceId;
		if (device->id != controllerId) continue;
		char* raw = doraGamepadMapping(s_cast<DoraGamepad*>(device->controller));
		if (!raw) return {};
		std::string mapping(raw);
		SDL_free(raw);
		if (mapping.empty() || mapping.back() != ',') mapping += ',';
		if (mapping.find("platform:") == std::string::npos)
			mapping += "platform:" + std::string(SDL_GetPlatform());
		return mapping;
	}
	return {};
}

void Controller::clearChanges() {
	for (const auto& device : _deviceMap) {
		for (auto& button : device.second->buttonMap) {
			button.second.oldState = button.second.newState;
			if (button.second.newState) {
				EventArgs<int, Slice> buttonPressed("ButtonPressed"_slice, device.first, button.first);
				handler(&buttonPressed);
			}
		}
	}
}

void Controller::releaseAllInRender() {
	SharedApplication.invokeInLogic([this]() {
		for (const auto& [joystickId, device] : _deviceMap) {
			DORA_UNUSED_PARAM(joystickId);
			for (auto& [name, state] : device->buttonMap) {
				if (!state.newState) continue;
				state.newState = false;
				EventArgs<int, Slice> button("ButtonUp"_slice, device->id, name);
				handler(&button);
			}
			for (auto& [name, value] : device->axisMap) {
				if (value == 0.0f) continue;
				value = 0.0f;
				EventArgs<int, Slice, float> axis("Axis"_slice, device->id, name, value);
				handler(&axis);
			}
		}
	});
}

void Controller::addControllerInRender(int32_t joystickId) {
	if (joystickId < 0) return;
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
	if (_devVirtualDeviceIndex >= 0
		&& joystickId == gamepadInstanceIdFromDeviceIndex(_devVirtualDeviceIndex)
		&& _devVirtualController) return;
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
	auto controller = doraOpenGamepadById(s_cast<SDL_JoystickID>(joystickId));
	if (controller) {
		const std::string controllerName = doraGetGamepadName(controller) ? doraGetGamepadName(controller) : "Dora Controller";
		char controllerGuidBuffer[33] = {};
		doraGUIDToString(doraJoystickGUID(doraGetGamepadJoystick(controller)),
			controllerGuidBuffer, sizeof(controllerGuidBuffer));
		const std::string controllerGuid = controllerGuidBuffer;
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
		if (_devVirtualDeviceIndex >= 0
			&& joystickId == gamepadInstanceIdFromDeviceIndex(_devVirtualDeviceIndex)) {
			_devVirtualController = controller;
			_devVirtualJoystick = doraGetGamepadJoystick(controller);
		}
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
		SharedApplication.invokeInLogic([controller, joystickId, controllerName, controllerGuid, this]() {
			if (_deviceMap.contains(joystickId)) return;
			int deviceId = -1;
			if (!_availableDeviceIds.empty()) {
				deviceId = _availableDeviceIds.top();
				_availableDeviceIds.pop();
			} else {
				deviceId = s_cast<int>(_deviceMap.size());
			}
			_deviceMap[joystickId] = New<Device>(deviceId, controller, controllerName);
			_recentGamepadGuids.insert(controllerGuid);
			EventArgs<int, Slice> added("ControllerAdded"_slice, deviceId, controllerName);
			handler(&added);
		});
	} else {
		Warn("failed to open a new controller! {}", SDL_GetError());
	}
}

void Controller::handleVirtualGamepadEventInRender(const SDL_Event& event) {
#if DORA_VIRTUAL_GAMEPAD_SUPPORTED
	if (!isVirtualGamepadEnabled() || !_devVirtualJoystick) return;
	if (event.type != DORA_EVENT_KEY_DOWN && event.type != DORA_EVENT_KEY_UP) return;
	if (event.type == DORA_EVENT_KEY_DOWN && DORA_KEY_REPEAT(event)) return;
	auto pressed = DORA_KEY_STATE(event);
	switch (DORA_KEY_SCANCODE(event)) {
		case SDL_SCANCODE_LEFT:
		case SDL_SCANCODE_A:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_DPAD_LEFT, pressed);
			break;
		case SDL_SCANCODE_RIGHT:
		case SDL_SCANCODE_D:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_DPAD_RIGHT, pressed);
			break;
		case SDL_SCANCODE_UP:
		case SDL_SCANCODE_W:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_DPAD_UP, pressed);
			break;
		case SDL_SCANCODE_DOWN:
		case SDL_SCANCODE_S:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_DPAD_DOWN, pressed);
			break;
		case SDL_SCANCODE_J:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_A, pressed);
			break;
		case SDL_SCANCODE_K:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_B, pressed);
			break;
		case SDL_SCANCODE_U:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_X, pressed);
			break;
		case SDL_SCANCODE_I:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_Y, pressed);
			break;
		case SDL_SCANCODE_TAB:
		case SDL_SCANCODE_LCTRL:
		case SDL_SCANCODE_RCTRL:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_BACK, pressed);
			break;
		case SDL_SCANCODE_Q:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_LEFTSHOULDER, pressed);
			break;
		case SDL_SCANCODE_E:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_RIGHTSHOULDER, pressed);
			break;
		case SDL_SCANCODE_RETURN:
		case SDL_SCANCODE_RETURN2:
			doraJoystickSetVirtualButton(s_cast<SDL_Joystick*>(_devVirtualJoystick), DORA_GAMEPAD_BUTTON_START, pressed);
			break;
		default:
			return;
	}
	// Publish each edge before another key event overwrites the virtual state.
	// A short press can otherwise disappear entirely within one SDL event pump.
	doraJoystickUpdate();
#else
	DORA_UNUSED_PARAM(event);
#endif // DORA_VIRTUAL_GAMEPAD_SUPPORTED
}

void Controller::handleShortcutsInRender(const SDL_Event& event) {
	if (event.type != DORA_EVENT_GAMEPAD_BUTTON_DOWN && event.type != DORA_EVENT_GAMEPAD_BUTTON_UP) return;
	const auto& buttonEvent = DORA_GAMEPAD_BUTTON_EVENT(event);
	uint8_t mask = 0;
	if (buttonEvent.button == DORA_GAMEPAD_BUTTON_BACK)
		mask = 1;
	else if (buttonEvent.button == DORA_GAMEPAD_BUTTON_START)
		mask = 2;
	else return;
	const auto joystickId = s_cast<DeviceID>(buttonEvent.which);
	const bool down = event.type == DORA_EVENT_GAMEPAD_BUTTON_DOWN;
	// Shell shortcuts must retain their own edges even when ImGui captures
	// ordinary controller input. Track each controller independently.
	SharedApplication.invokeInLogic([joystickId, mask, down, this]() {
		if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
			auto& buttons = it->second->shortcutButtons;
			const auto previous = buttons;
			buttons = down ? (buttons | mask) : (buttons & ~mask);
			if (buttons == 3 && previous != 3) {
				Event::send("ControllerShortcut"sv, it->second->id, "back+start"s);
			}
		}
	});
}

void Controller::handleEventInRender(const SDL_Event& event, bool emitEvents) {
	switch (event.type) {
		case DORA_EVENT_GAMEPAD_ADDED:
			addControllerInRender(s_cast<int32_t>(DORA_GAMEPAD_ADDED_ID(event)));
			break;
		case DORA_EVENT_GAMEPAD_REMOVED: {
			auto joystickId = s_cast<DeviceID>(DORA_GAMEPAD_REMOVED_ID(event));
			if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
				doraCloseGamepad(s_cast<DoraGamepad*>(it->second->controller));
				SharedApplication.invokeInLogic([joystickId, this]() {
					if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
						EventArgs<int> removed("ControllerRemoved"_slice, it->second->id);
						handler(&removed);
						_availableDeviceIds.push(it->second->id);
						_deviceMap.erase(it);
					}
				});
			}
			break;
		}
		case DORA_EVENT_GAMEPAD_AXIS_MOTION: {
			const auto& axisEvent = DORA_GAMEPAD_AXIS_EVENT(event);
			auto joystickId = s_cast<DeviceID>(axisEvent.which);
			std::string axisName = doraGamepadStringForAxis(s_cast<DoraGamepadAxis>(axisEvent.axis));
			float value = s_cast<float>(axisEvent.value) / SDL_JOYSTICK_AXIS_MAX;
			SharedApplication.invokeInLogic([axisName, joystickId, value, emitEvents, this]() {
				if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
					if (!emitEvents) {
						it->second->axisMap[axisName] = 0.0f;
						return;
					}
					it->second->axisMap[axisName] = value;
					EventArgs<int, Slice, float> axis("Axis"_slice, it->second->id, axisName, value);
					handler(&axis);
				}
			});
			break;
		}
		case DORA_EVENT_GAMEPAD_BUTTON_DOWN:
		case DORA_EVENT_GAMEPAD_BUTTON_UP: {
			const auto& buttonEvent = DORA_GAMEPAD_BUTTON_EVENT(event);
			auto joystickId = s_cast<DeviceID>(buttonEvent.which);
			std::string buttonName = doraGamepadStringForButton(s_cast<DoraGamepadButton>(buttonEvent.button));
			bool isDown = DORA_GAMEPAD_BUTTON_DOWN_STATE(event) > 0;
			SharedApplication.invokeInLogic([buttonName, joystickId, isDown, emitEvents, this]() {
				if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
					if (!emitEvents) {
						it->second->buttonMap[buttonName] = Device::ButtonState{.oldState = false, .newState = false};
						return;
					}
					auto bit = it->second->buttonMap.try_emplace(buttonName, Device::ButtonState{.oldState = false, .newState = false}).first;
					const bool wasDown = bit->second.newState;
					bit->second.newState = isDown;
					// Events compare consecutive edges, not the previous frame's
					// polling snapshot: down+up in one frame must deliver both.
					if (!wasDown && isDown) {
						EventArgs<int, Slice> button("ButtonDown"_slice, it->second->id, buttonName);
						handler(&button);
					} else if (wasDown && !isDown) {
						EventArgs<int, Slice> button("ButtonUp"_slice, it->second->id, buttonName);
						handler(&button);
					}
				}
			});
			break;
		}
		case DORA_EVENT_JOYSTICK_AXIS_MOTION: {
			auto joystickId = s_cast<DeviceID>(event.jaxis.which);
			const int axisIndex = event.jaxis.axis;
			const float value = event.jaxis.value < 0
				? s_cast<float>(event.jaxis.value) / 32768.0f
				: s_cast<float>(event.jaxis.value) / 32767.0f;
			if (!emitEvents) break;
			SharedApplication.invokeInLogic([joystickId, axisIndex, value, this]() {
				if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
					EventArgs<int, int, float> axis(
						"JoystickAxis"_slice, it->second->id, axisIndex, value);
					handler(&axis);
				}
			});
			break;
		}
		case DORA_EVENT_JOYSTICK_BUTTON_DOWN:
		case DORA_EVENT_JOYSTICK_BUTTON_UP: {
			auto joystickId = s_cast<DeviceID>(event.jbutton.which);
			const int buttonIndex = event.jbutton.button;
			const bool isDown = DORA_JOYSTICK_BUTTON_DOWN_STATE(event) > 0;
			if (!emitEvents) break;
			SharedApplication.invokeInLogic([joystickId, buttonIndex, isDown, this]() {
				if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
					EventArgs<int, int> button(isDown
						? "JoystickButtonDown"_slice : "JoystickButtonUp"_slice,
						it->second->id, buttonIndex);
					handler(&button);
				}
			});
			break;
		}
		case DORA_EVENT_JOYSTICK_HAT_MOTION: {
			auto joystickId = s_cast<DeviceID>(event.jhat.which);
			const int hatIndex = event.jhat.hat;
			const int value = event.jhat.value;
			if (!emitEvents) break;
			SharedApplication.invokeInLogic([joystickId, hatIndex, value, this]() {
				if (auto it = _deviceMap.find(joystickId); it != _deviceMap.end()) {
					EventArgs<int, int, int> hat(
						"JoystickHat"_slice, it->second->id, hatIndex, value);
					handler(&hat);
				}
			});
			break;
		}
		default:
			break;
	}
}

NS_DORA_END
