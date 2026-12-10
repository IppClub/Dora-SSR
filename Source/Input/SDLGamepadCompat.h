#pragma once

#include "SDL.h"

#include <string>

#if SDL_VERSION_ATLEAST(3, 0, 0)

using DoraGamepad = SDL_Gamepad;
using DoraGamepadAxis = SDL_GamepadAxis;
using DoraGamepadButton = SDL_GamepadButton;
using DoraJoystickGUID = SDL_GUID;

#define DORA_GAMEPAD_AXIS_INVALID SDL_GAMEPAD_AXIS_INVALID
#define DORA_GAMEPAD_AXIS_LEFTX SDL_GAMEPAD_AXIS_LEFTX
#define DORA_GAMEPAD_AXIS_LEFTY SDL_GAMEPAD_AXIS_LEFTY
#define DORA_GAMEPAD_AXIS_RIGHTX SDL_GAMEPAD_AXIS_RIGHTX
#define DORA_GAMEPAD_AXIS_RIGHTY SDL_GAMEPAD_AXIS_RIGHTY
#define DORA_GAMEPAD_AXIS_TRIGGERLEFT SDL_GAMEPAD_AXIS_LEFT_TRIGGER
#define DORA_GAMEPAD_AXIS_TRIGGERRIGHT SDL_GAMEPAD_AXIS_RIGHT_TRIGGER
#define DORA_GAMEPAD_AXIS_COUNT SDL_GAMEPAD_AXIS_COUNT

#define DORA_GAMEPAD_BUTTON_INVALID SDL_GAMEPAD_BUTTON_INVALID
#define DORA_GAMEPAD_BUTTON_A SDL_GAMEPAD_BUTTON_SOUTH
#define DORA_GAMEPAD_BUTTON_B SDL_GAMEPAD_BUTTON_EAST
#define DORA_GAMEPAD_BUTTON_X SDL_GAMEPAD_BUTTON_WEST
#define DORA_GAMEPAD_BUTTON_Y SDL_GAMEPAD_BUTTON_NORTH
#define DORA_GAMEPAD_BUTTON_BACK SDL_GAMEPAD_BUTTON_BACK
#define DORA_GAMEPAD_BUTTON_GUIDE SDL_GAMEPAD_BUTTON_GUIDE
#define DORA_GAMEPAD_BUTTON_START SDL_GAMEPAD_BUTTON_START
#define DORA_GAMEPAD_BUTTON_LEFTSTICK SDL_GAMEPAD_BUTTON_LEFT_STICK
#define DORA_GAMEPAD_BUTTON_RIGHTSTICK SDL_GAMEPAD_BUTTON_RIGHT_STICK
#define DORA_GAMEPAD_BUTTON_LEFTSHOULDER SDL_GAMEPAD_BUTTON_LEFT_SHOULDER
#define DORA_GAMEPAD_BUTTON_RIGHTSHOULDER SDL_GAMEPAD_BUTTON_RIGHT_SHOULDER
#define DORA_GAMEPAD_BUTTON_DPAD_UP SDL_GAMEPAD_BUTTON_DPAD_UP
#define DORA_GAMEPAD_BUTTON_DPAD_DOWN SDL_GAMEPAD_BUTTON_DPAD_DOWN
#define DORA_GAMEPAD_BUTTON_DPAD_LEFT SDL_GAMEPAD_BUTTON_DPAD_LEFT
#define DORA_GAMEPAD_BUTTON_DPAD_RIGHT SDL_GAMEPAD_BUTTON_DPAD_RIGHT
#define DORA_GAMEPAD_BUTTON_COUNT SDL_GAMEPAD_BUTTON_COUNT

#define DORA_JOYSTICK_TYPE_GAMEPAD SDL_JOYSTICK_TYPE_GAMEPAD

#define DORA_EVENT_GAMEPAD_ADDED SDL_EVENT_GAMEPAD_ADDED
#define DORA_EVENT_GAMEPAD_REMOVED SDL_EVENT_GAMEPAD_REMOVED
#define DORA_EVENT_GAMEPAD_AXIS_MOTION SDL_EVENT_GAMEPAD_AXIS_MOTION
#define DORA_EVENT_GAMEPAD_BUTTON_DOWN SDL_EVENT_GAMEPAD_BUTTON_DOWN
#define DORA_EVENT_GAMEPAD_BUTTON_UP SDL_EVENT_GAMEPAD_BUTTON_UP
#define DORA_EVENT_JOYSTICK_AXIS_MOTION SDL_EVENT_JOYSTICK_AXIS_MOTION
#define DORA_EVENT_JOYSTICK_BUTTON_DOWN SDL_EVENT_JOYSTICK_BUTTON_DOWN
#define DORA_EVENT_JOYSTICK_BUTTON_UP SDL_EVENT_JOYSTICK_BUTTON_UP
#define DORA_EVENT_JOYSTICK_HAT_MOTION SDL_EVENT_JOYSTICK_HAT_MOTION
#define DORA_EVENT_KEY_DOWN SDL_EVENT_KEY_DOWN
#define DORA_EVENT_KEY_UP SDL_EVENT_KEY_UP
#define DORA_GAMEPAD_DEVICE_EVENT(event) ((event).gdevice)
#define DORA_GAMEPAD_AXIS_EVENT(event) ((event).gaxis)
#define DORA_GAMEPAD_BUTTON_EVENT(event) ((event).gbutton)
#define DORA_KEY_STATE(event) ((event).key.down ? 1 : 0)
#define DORA_KEY_SCANCODE(event) ((event).key.scancode)
#define DORA_KEY_REPEAT(event) ((event).key.repeat)

inline DoraGamepad* doraOpenGamepad(SDL_JoystickID id) {
	return SDL_OpenGamepad(id);
}

inline DoraGamepad* doraOpenGamepadById(SDL_JoystickID id) {
	return SDL_OpenGamepad(id);
}

inline void doraCloseGamepad(DoraGamepad* gamepad) {
	SDL_CloseGamepad(gamepad);
}

inline SDL_Joystick* doraGetGamepadJoystick(DoraGamepad* gamepad) {
	return SDL_GetGamepadJoystick(gamepad);
}

inline const char* doraGetGamepadName(DoraGamepad* gamepad) {
	return SDL_GetGamepadName(gamepad);
}

inline std::string doraGamepadStringForAxis(int axis) {
	const char* name = SDL_GetGamepadStringForAxis((SDL_GamepadAxis)axis);
	return name ? name : "";
}

inline std::string doraGamepadStringForButton(int button) {
	const char* name = SDL_GetGamepadStringForButton((SDL_GamepadButton)button);
	return name ? name : "";
}

inline bool doraGamepadHasRumble(DoraGamepad* gamepad) {
	return SDL_GetBooleanProperty(
		SDL_GetGamepadProperties(gamepad), SDL_PROP_GAMEPAD_CAP_RUMBLE_BOOLEAN, false);
}

inline bool doraGamepadRumble(DoraGamepad* gamepad, Uint16 low, Uint16 high, Uint32 duration) {
	return SDL_RumbleGamepad(gamepad, low, high, duration);
}

inline Uint16 doraGamepadVendor(DoraGamepad* gamepad) {
	return SDL_GetGamepadVendor(gamepad);
}

inline Uint16 doraGamepadProduct(DoraGamepad* gamepad) {
	return SDL_GetGamepadProduct(gamepad);
}

inline Uint16 doraGamepadProductVersion(DoraGamepad* gamepad) {
	return SDL_GetGamepadProductVersion(gamepad);
}

inline int doraAddGamepadMapping(const char* mapping) {
	return SDL_AddGamepadMapping(mapping);
}

inline char* doraGamepadMappingForGUID(DoraJoystickGUID guid) {
	return SDL_GetGamepadMappingForGUID(guid);
}

inline char* doraGamepadMapping(DoraGamepad* gamepad) {
	return SDL_GetGamepadMapping(gamepad);
}

inline DoraJoystickGUID doraGUIDFromString(const char* value) {
	return SDL_StringToGUID(value);
}

inline void doraGUIDToString(DoraJoystickGUID guid, char* buffer, int size) {
	SDL_GUIDToString(guid, buffer, size);
}

inline DoraJoystickGUID doraJoystickGUID(SDL_Joystick* joystick) {
	return SDL_GetJoystickGUID(joystick);
}

inline SDL_JoystickID doraJoystickInstanceID(SDL_Joystick* joystick) {
	return SDL_GetJoystickID(joystick);
}

inline int doraJoystickNumAxes(SDL_Joystick* joystick) {
	return SDL_GetNumJoystickAxes(joystick);
}

inline int doraJoystickNumButtons(SDL_Joystick* joystick) {
	return SDL_GetNumJoystickButtons(joystick);
}

inline int doraJoystickNumHats(SDL_Joystick* joystick) {
	return SDL_GetNumJoystickHats(joystick);
}

inline Sint16 doraJoystickAxis(SDL_Joystick* joystick, int axis) {
	return SDL_GetJoystickAxis(joystick, axis);
}

inline Uint8 doraJoystickButton(SDL_Joystick* joystick, int button) {
	return SDL_GetJoystickButton(joystick, button);
}

inline Uint8 doraJoystickHat(SDL_Joystick* joystick, int hat) {
	return SDL_GetJoystickHat(joystick, hat);
}

inline bool doraJoystickSetVirtualButton(SDL_Joystick* joystick, int button, bool down) {
	return SDL_SetJoystickVirtualButton(joystick, button, down);
}

inline void doraJoystickUpdate() {
	SDL_UpdateJoysticks();
}

inline bool doraHasGamepad() {
	int count = 0;
	SDL_JoystickID* ids = SDL_GetJoysticks(&count);
	if (!ids) return false;
	bool found = false;
	for (int i = 0; i < count; ++i) {
		if (SDL_IsGamepad(ids[i])) {
			found = true;
			break;
		}
	}
	SDL_free(ids);
	return found;
}

struct DoraGamepadBind {
	int type = -1; // -1 invalid, 0 axis, 1 button, 2 hat
	int index = 0;
	int hatMask = 0;
};

inline DoraGamepadBind doraGetGamepadBind(DoraGamepad* gamepad, bool axisInput, int index) {
	DoraGamepadBind result;
	int count = 0;
	SDL_GamepadBinding** bindings = SDL_GetGamepadBindings(gamepad, &count);
	if (!bindings) return result;
	for (int i = 0; i < count; ++i) {
		SDL_GamepadBinding* binding = bindings[i];
		const bool match = axisInput
							 ? (binding->output_type == SDL_GAMEPAD_BINDTYPE_AXIS && (int)binding->output.axis.axis == index)
							 : (binding->output_type == SDL_GAMEPAD_BINDTYPE_BUTTON && (int)binding->output.button == index);
		if (!match) continue;
		switch (binding->input_type) {
			case SDL_GAMEPAD_BINDTYPE_AXIS:
				result.type = 0;
				result.index = binding->input.axis.axis;
				break;
			case SDL_GAMEPAD_BINDTYPE_BUTTON:
				result.type = 1;
				result.index = binding->input.button;
				break;
			case SDL_GAMEPAD_BINDTYPE_HAT:
				result.type = 2;
				result.index = binding->input.hat.hat;
				result.hatMask = binding->input.hat.hat_mask;
				break;
			default:
				break;
		}
		break;
	}
	SDL_free(bindings);
	return result;
}

#define DORA_GAMEPAD_ADDED_ID(event) ((event).gdevice.which)
#define DORA_GAMEPAD_REMOVED_ID(event) ((event).gdevice.which)
#define DORA_GAMEPAD_AXIS_INDEX(event) ((event).gaxis.axis)
#define DORA_GAMEPAD_AXIS_WHICH(event) ((event).gaxis.which)
#define DORA_GAMEPAD_AXIS_VALUE(event) ((event).gaxis.value)
#define DORA_GAMEPAD_BUTTON_INDEX(event) ((event).gbutton.button)
#define DORA_GAMEPAD_BUTTON_WHICH(event) ((event).gbutton.which)
#define DORA_GAMEPAD_BUTTON_DOWN_STATE(event) ((event).gbutton.down ? 1 : 0)
#define DORA_JOYSTICK_BUTTON_DOWN_STATE(event) ((event).jbutton.down ? 1 : 0)
#else

using DoraGamepad = SDL_GameController;
using DoraGamepadAxis = SDL_GameControllerAxis;
using DoraGamepadButton = SDL_GameControllerButton;
using DoraJoystickGUID = SDL_JoystickGUID;

#define DORA_GAMEPAD_AXIS_INVALID SDL_CONTROLLER_AXIS_INVALID
#define DORA_GAMEPAD_AXIS_LEFTX SDL_CONTROLLER_AXIS_LEFTX
#define DORA_GAMEPAD_AXIS_LEFTY SDL_CONTROLLER_AXIS_LEFTY
#define DORA_GAMEPAD_AXIS_RIGHTX SDL_CONTROLLER_AXIS_RIGHTX
#define DORA_GAMEPAD_AXIS_RIGHTY SDL_CONTROLLER_AXIS_RIGHTY
#define DORA_GAMEPAD_AXIS_TRIGGERLEFT SDL_CONTROLLER_AXIS_TRIGGERLEFT
#define DORA_GAMEPAD_AXIS_TRIGGERRIGHT SDL_CONTROLLER_AXIS_TRIGGERRIGHT
#define DORA_GAMEPAD_AXIS_COUNT SDL_CONTROLLER_AXIS_MAX

#define DORA_GAMEPAD_BUTTON_INVALID SDL_CONTROLLER_BUTTON_INVALID
#define DORA_GAMEPAD_BUTTON_A SDL_CONTROLLER_BUTTON_A
#define DORA_GAMEPAD_BUTTON_B SDL_CONTROLLER_BUTTON_B
#define DORA_GAMEPAD_BUTTON_X SDL_CONTROLLER_BUTTON_X
#define DORA_GAMEPAD_BUTTON_Y SDL_CONTROLLER_BUTTON_Y
#define DORA_GAMEPAD_BUTTON_BACK SDL_CONTROLLER_BUTTON_BACK
#define DORA_GAMEPAD_BUTTON_GUIDE SDL_CONTROLLER_BUTTON_GUIDE
#define DORA_GAMEPAD_BUTTON_START SDL_CONTROLLER_BUTTON_START
#define DORA_GAMEPAD_BUTTON_LEFTSTICK SDL_CONTROLLER_BUTTON_LEFTSTICK
#define DORA_GAMEPAD_BUTTON_RIGHTSTICK SDL_CONTROLLER_BUTTON_RIGHTSTICK
#define DORA_GAMEPAD_BUTTON_LEFTSHOULDER SDL_CONTROLLER_BUTTON_LEFTSHOULDER
#define DORA_GAMEPAD_BUTTON_RIGHTSHOULDER SDL_CONTROLLER_BUTTON_RIGHTSHOULDER
#define DORA_GAMEPAD_BUTTON_DPAD_UP SDL_CONTROLLER_BUTTON_DPAD_UP
#define DORA_GAMEPAD_BUTTON_DPAD_DOWN SDL_CONTROLLER_BUTTON_DPAD_DOWN
#define DORA_GAMEPAD_BUTTON_DPAD_LEFT SDL_CONTROLLER_BUTTON_DPAD_LEFT
#define DORA_GAMEPAD_BUTTON_DPAD_RIGHT SDL_CONTROLLER_BUTTON_DPAD_RIGHT
#define DORA_GAMEPAD_BUTTON_COUNT SDL_CONTROLLER_BUTTON_MAX

#define DORA_JOYSTICK_TYPE_GAMEPAD SDL_JOYSTICK_TYPE_GAMECONTROLLER

#define DORA_EVENT_GAMEPAD_ADDED SDL_CONTROLLERDEVICEADDED
#define DORA_EVENT_GAMEPAD_REMOVED SDL_CONTROLLERDEVICEREMOVED
#define DORA_EVENT_GAMEPAD_AXIS_MOTION SDL_CONTROLLERAXISMOTION
#define DORA_EVENT_GAMEPAD_BUTTON_DOWN SDL_CONTROLLERBUTTONDOWN
#define DORA_EVENT_GAMEPAD_BUTTON_UP SDL_CONTROLLERBUTTONUP
#define DORA_EVENT_JOYSTICK_AXIS_MOTION SDL_JOYAXISMOTION
#define DORA_EVENT_JOYSTICK_BUTTON_DOWN SDL_JOYBUTTONDOWN
#define DORA_EVENT_JOYSTICK_BUTTON_UP SDL_JOYBUTTONUP
#define DORA_EVENT_JOYSTICK_HAT_MOTION SDL_JOYHATMOTION
#define DORA_EVENT_KEY_DOWN SDL_KEYDOWN
#define DORA_EVENT_KEY_UP SDL_KEYUP
#define DORA_GAMEPAD_DEVICE_EVENT(event) ((event).cdevice)
#define DORA_GAMEPAD_AXIS_EVENT(event) ((event).caxis)
#define DORA_GAMEPAD_BUTTON_EVENT(event) ((event).cbutton)
#define DORA_KEY_STATE(event) ((event).key.state == SDL_PRESSED ? 1 : 0)
#define DORA_KEY_SCANCODE(event) ((event).key.keysym.scancode)
#define DORA_KEY_REPEAT(event) ((event).key.repeat)

inline DoraGamepad* doraOpenGamepad(SDL_JoystickID id) {
	return SDL_GameControllerOpen((int)id);
}

inline DoraGamepad* doraOpenGamepadById(SDL_JoystickID id) {
	const int count = SDL_NumJoysticks();
	for (int i = 0; i < count; ++i) {
		if (SDL_JoystickGetDeviceInstanceID(i) == id) return SDL_GameControllerOpen(i);
	}
	return nullptr;
}

inline void doraCloseGamepad(DoraGamepad* gamepad) {
	SDL_GameControllerClose(gamepad);
}

inline SDL_Joystick* doraGetGamepadJoystick(DoraGamepad* gamepad) {
	return SDL_GameControllerGetJoystick(gamepad);
}

inline const char* doraGetGamepadName(DoraGamepad* gamepad) {
	return SDL_GameControllerName(gamepad);
}

inline std::string doraGamepadStringForAxis(int axis) {
	const char* name = SDL_GameControllerGetStringForAxis((SDL_GameControllerAxis)axis);
	return name ? name : "";
}

inline std::string doraGamepadStringForButton(int button) {
	const char* name = SDL_GameControllerGetStringForButton((SDL_GameControllerButton)button);
	return name ? name : "";
}

inline bool doraGamepadHasRumble(DoraGamepad* gamepad) {
	return SDL_GameControllerHasRumble(gamepad) == SDL_TRUE;
}

inline bool doraGamepadRumble(DoraGamepad* gamepad, Uint16 low, Uint16 high, Uint32 duration) {
	return SDL_GameControllerRumble(gamepad, low, high, duration) == 0;
}

inline Uint16 doraGamepadVendor(DoraGamepad* gamepad) {
	return SDL_GameControllerGetVendor(gamepad);
}

inline Uint16 doraGamepadProduct(DoraGamepad* gamepad) {
	return SDL_GameControllerGetProduct(gamepad);
}

inline Uint16 doraGamepadProductVersion(DoraGamepad* gamepad) {
	return SDL_GameControllerGetProductVersion(gamepad);
}

inline int doraAddGamepadMapping(const char* mapping) {
	return SDL_GameControllerAddMapping(mapping);
}

inline char* doraGamepadMappingForGUID(DoraJoystickGUID guid) {
	return SDL_GameControllerMappingForGUID(guid);
}

inline char* doraGamepadMapping(DoraGamepad* gamepad) {
	return SDL_GameControllerMapping(gamepad);
}

inline DoraJoystickGUID doraGUIDFromString(const char* value) {
	return SDL_JoystickGetGUIDFromString(value);
}

inline void doraGUIDToString(DoraJoystickGUID guid, char* buffer, int size) {
	SDL_JoystickGetGUIDString(guid, buffer, size);
}

inline DoraJoystickGUID doraJoystickGUID(SDL_Joystick* joystick) {
	return SDL_JoystickGetGUID(joystick);
}

inline SDL_JoystickID doraJoystickInstanceID(SDL_Joystick* joystick) {
	return SDL_JoystickInstanceID(joystick);
}

inline int doraJoystickNumAxes(SDL_Joystick* joystick) {
	return SDL_JoystickNumAxes(joystick);
}

inline int doraJoystickNumButtons(SDL_Joystick* joystick) {
	return SDL_JoystickNumButtons(joystick);
}

inline int doraJoystickNumHats(SDL_Joystick* joystick) {
	return SDL_JoystickNumHats(joystick);
}

inline Sint16 doraJoystickAxis(SDL_Joystick* joystick, int axis) {
	return SDL_JoystickGetAxis(joystick, axis);
}

inline Uint8 doraJoystickButton(SDL_Joystick* joystick, int button) {
	return SDL_JoystickGetButton(joystick, button);
}

inline Uint8 doraJoystickHat(SDL_Joystick* joystick, int hat) {
	return SDL_JoystickGetHat(joystick, hat);
}

inline bool doraJoystickSetVirtualButton(SDL_Joystick* joystick, int button, bool down) {
	return SDL_JoystickSetVirtualButton(joystick, button, down ? 1 : 0) == 0;
}

inline void doraJoystickUpdate() {
	SDL_JoystickUpdate();
}

inline bool doraHasGamepad() {
	for (int i = 0; i < SDL_NumJoysticks(); ++i) {
		if (SDL_IsGameController(i)) return true;
	}
	return false;
}

struct DoraGamepadBind {
	int type = -1;
	int index = 0;
	int hatMask = 0;
};

inline DoraGamepadBind doraGetGamepadBind(DoraGamepad* gamepad, bool axisInput, int index) {
	DoraGamepadBind result;
	SDL_GameControllerButtonBind bind{};
	if (axisInput) {
		if (index < 0 || index >= DORA_GAMEPAD_AXIS_COUNT) return result;
		bind = SDL_GameControllerGetBindForAxis(gamepad, (SDL_GameControllerAxis)index);
	} else {
		if (index < 0 || index >= DORA_GAMEPAD_BUTTON_COUNT) return result;
		bind = SDL_GameControllerGetBindForButton(gamepad, (SDL_GameControllerButton)index);
	}
	switch (bind.bindType) {
		case SDL_CONTROLLER_BINDTYPE_AXIS:
			result.type = 0;
			result.index = bind.value.axis;
			break;
		case SDL_CONTROLLER_BINDTYPE_BUTTON:
			result.type = 1;
			result.index = bind.value.button;
			break;
		case SDL_CONTROLLER_BINDTYPE_HAT:
			result.type = 2;
			result.index = bind.value.hat.hat;
			result.hatMask = bind.value.hat.hat_mask;
			break;
		default:
			break;
	}
	return result;
}

#define DORA_GAMEPAD_ADDED_ID(event) SDL_JoystickGetDeviceInstanceID((event).cdevice.which)
#define DORA_GAMEPAD_REMOVED_ID(event) ((event).cdevice.which)
#define DORA_GAMEPAD_AXIS_INDEX(event) ((event).caxis.axis)
#define DORA_GAMEPAD_AXIS_WHICH(event) ((event).caxis.which)
#define DORA_GAMEPAD_AXIS_VALUE(event) ((event).caxis.value)
#define DORA_GAMEPAD_BUTTON_INDEX(event) ((event).cbutton.button)
#define DORA_GAMEPAD_BUTTON_WHICH(event) ((event).cbutton.which)
#define DORA_GAMEPAD_BUTTON_DOWN_STATE(event) ((event).cbutton.state > 0 ? 1 : 0)
#define DORA_JOYSTICK_BUTTON_DOWN_STATE(event) ((event).jbutton.state == SDL_PRESSED ? 1 : 0)
#endif
