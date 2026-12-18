/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Input/Keyboard.h"

#include "Basic/Application.h"
#include "Basic/Director.h"
#include "Basic/Scheduler.h"
#include "Event/Event.h"

#include "SDL.h"
#if BX_PLATFORM_EMSCRIPTEN
#include <emscripten.h>
#endif

NS_DORA_BEGIN

bool Keyboard::isConnected() const {
	return SharedApplication.hasKeyboard();
}

#if BX_PLATFORM_EMSCRIPTEN
static void setWebIMEActive(bool active, bool focus) {
	EM_ASM({ Module['doraWebPlatform']?.setIMEActive(!!$0, !!$1); }, active, focus);
}
#endif

Keyboard::Keyboard()
	: _oldCodeStates(SDL_SCANCODE_COUNT, false)
	, _newCodeStates(SDL_SCANCODE_COUNT, false)
	, _oldKeyStates(SDL_SCANCODE_COUNT, false)
	, _newKeyStates(SDL_SCANCODE_COUNT, false)
	, _keyNames(SDL_SCANCODE_COUNT)
	, _codeNames(SDL_SCANCODE_COUNT) {
}

Keyboard::~Keyboard() { }

bool Keyboard::init() {
	_keyNames[SDLK_RETURN] = "Return"s;
	_keyNames[SDLK_ESCAPE] = "Escape"s;
	_keyNames[SDLK_BACKSPACE] = "BackSpace"s;
	_keyNames[SDLK_TAB] = "Tab"s;
	_keyNames[SDLK_SPACE] = "Space"s;
	_keyNames[SDLK_EXCLAIM] = "!"s;
	_keyNames[SDLK_DBLAPOSTROPHE] = "\""s;
	_keyNames[SDLK_HASH] = "#"s;
	_keyNames[SDLK_PERCENT] = "%"s;
	_keyNames[SDLK_DOLLAR] = "$"s;
	_keyNames[SDLK_AMPERSAND] = "&"s;
	_keyNames[SDLK_APOSTROPHE] = "\'"s;
	_keyNames[SDLK_LEFTPAREN] = "("s;
	_keyNames[SDLK_RIGHTPAREN] = ")"s;
	_keyNames[SDLK_ASTERISK] = "*"s;
	_keyNames[SDLK_PLUS] = "+"s;
	_keyNames[SDLK_COMMA] = ","s;
	_keyNames[SDLK_MINUS] = "-"s;
	_keyNames[SDLK_PERIOD] = "."s;
	_keyNames[SDLK_SLASH] = "/"s;

	_keyNames[SDLK_1] = "1"s;
	_keyNames[SDLK_2] = "2"s;
	_keyNames[SDLK_3] = "3"s;
	_keyNames[SDLK_4] = "4"s;
	_keyNames[SDLK_5] = "5"s;
	_keyNames[SDLK_6] = "6"s;
	_keyNames[SDLK_7] = "7"s;
	_keyNames[SDLK_8] = "8"s;
	_keyNames[SDLK_9] = "9"s;
	_keyNames[SDLK_0] = "0"s;
	_keyNames[SDLK_COLON] = ":"s;
	_keyNames[SDLK_SEMICOLON] = ";"s;
	_keyNames[SDLK_LESS] = "<"s;
	_keyNames[SDLK_EQUALS] = "="s;
	_keyNames[SDLK_GREATER] = ">"s;
	_keyNames[SDLK_QUESTION] = "?"s;
	_keyNames[SDLK_AT] = "@"s;
	_keyNames[SDLK_LEFTBRACKET] = "["s;
	_keyNames[SDLK_BACKSLASH] = "\\"s;
	_keyNames[SDLK_RIGHTBRACKET] = "]"s;
	_keyNames[SDLK_CARET] = "^"s;
	_keyNames[SDLK_UNDERSCORE] = "_"s;
	_keyNames[SDLK_GRAVE] = "`"s;

	_keyNames[SDLK_A] = "A"s;
	_keyNames[SDLK_B] = "B"s;
	_keyNames[SDLK_C] = "C"s;
	_keyNames[SDLK_D] = "D"s;
	_keyNames[SDLK_E] = "E"s;
	_keyNames[SDLK_F] = "F"s;
	_keyNames[SDLK_G] = "G"s;
	_keyNames[SDLK_H] = "H"s;
	_keyNames[SDLK_I] = "I"s;
	_keyNames[SDLK_J] = "J"s;
	_keyNames[SDLK_K] = "K"s;
	_keyNames[SDLK_L] = "L"s;
	_keyNames[SDLK_M] = "M"s;
	_keyNames[SDLK_N] = "N"s;
	_keyNames[SDLK_O] = "O"s;
	_keyNames[SDLK_P] = "P"s;
	_keyNames[SDLK_Q] = "Q"s;
	_keyNames[SDLK_R] = "R"s;
	_keyNames[SDLK_S] = "S"s;
	_keyNames[SDLK_T] = "T"s;
	_keyNames[SDLK_U] = "U"s;
	_keyNames[SDLK_V] = "V"s;
	_keyNames[SDLK_W] = "W"s;
	_keyNames[SDLK_X] = "X"s;
	_keyNames[SDLK_Y] = "Y"s;
	_keyNames[SDLK_Z] = "Z"s;

	_keyNames[SDLK_DELETE] = "Delete"s;

	for (int i = 0; i < SDL_SCANCODE_COUNT; i++) {
		if (!_keyNames[i].empty()) {
			_keyMap[_keyNames[i]] = i;
		}
	}

	_codeNames[SDL_SCANCODE_CAPSLOCK] = "CapsLock"s;

	_codeNames[SDL_SCANCODE_F1] = "F1"s;
	_codeNames[SDL_SCANCODE_F2] = "F2"s;
	_codeNames[SDL_SCANCODE_F3] = "F3"s;
	_codeNames[SDL_SCANCODE_F4] = "F4"s;
	_codeNames[SDL_SCANCODE_F5] = "F5"s;
	_codeNames[SDL_SCANCODE_F6] = "F6"s;
	_codeNames[SDL_SCANCODE_F7] = "F7"s;
	_codeNames[SDL_SCANCODE_F8] = "F8"s;
	_codeNames[SDL_SCANCODE_F9] = "F9"s;
	_codeNames[SDL_SCANCODE_F10] = "F10"s;
	_codeNames[SDL_SCANCODE_F11] = "F11"s;
	_codeNames[SDL_SCANCODE_F12] = "F12"s;

	_codeNames[SDL_SCANCODE_PRINTSCREEN] = "PrintScreen"s;
	_codeNames[SDL_SCANCODE_SCROLLLOCK] = "ScrollLock"s;
	_codeNames[SDL_SCANCODE_PAUSE] = "Pause"s;
	_codeNames[SDL_SCANCODE_INSERT] = "Insert"s;

	_codeNames[SDL_SCANCODE_HOME] = "Home"s;
	_codeNames[SDL_SCANCODE_PAGEUP] = "PageUp"s;
	_codeNames[SDL_SCANCODE_DELETE] = "Delete"s;
	_codeNames[SDL_SCANCODE_END] = "End"s;
	_codeNames[SDL_SCANCODE_PAGEDOWN] = "PageDown"s;
	_codeNames[SDL_SCANCODE_RIGHT] = "Right"s;
	_codeNames[SDL_SCANCODE_LEFT] = "Left"s;
	_codeNames[SDL_SCANCODE_DOWN] = "Down"s;
	_codeNames[SDL_SCANCODE_UP] = "Up"s;

	_codeNames[SDL_SCANCODE_KP_DIVIDE] = "/"s;
	_codeNames[SDL_SCANCODE_KP_MULTIPLY] = "*"s;
	_codeNames[SDL_SCANCODE_KP_MINUS] = "-"s;
	_codeNames[SDL_SCANCODE_KP_PLUS] = "+"s;
	_codeNames[SDL_SCANCODE_KP_ENTER] = "Return"s;
	_codeNames[SDL_SCANCODE_KP_1] = "1"s;
	_codeNames[SDL_SCANCODE_KP_2] = "2"s;
	_codeNames[SDL_SCANCODE_KP_3] = "3"s;
	_codeNames[SDL_SCANCODE_KP_4] = "4"s;
	_codeNames[SDL_SCANCODE_KP_5] = "5"s;
	_codeNames[SDL_SCANCODE_KP_6] = "6"s;
	_codeNames[SDL_SCANCODE_KP_7] = "7"s;
	_codeNames[SDL_SCANCODE_KP_8] = "8"s;
	_codeNames[SDL_SCANCODE_KP_9] = "9"s;
	_codeNames[SDL_SCANCODE_KP_0] = "0"s;
	_codeNames[SDL_SCANCODE_KP_PERIOD] = "."s;

	_codeNames[SDL_SCANCODE_APPLICATION] = "Application"s;

	_codeNames[SDL_SCANCODE_LCTRL] = "LCtrl"s;
	_codeNames[SDL_SCANCODE_LSHIFT] = "LShift"s;
	_codeNames[SDL_SCANCODE_LALT] = "LAlt"s;
	_codeNames[SDL_SCANCODE_LGUI] = "LGui"s;
	_codeNames[SDL_SCANCODE_RCTRL] = "RCtrl"s;
	_codeNames[SDL_SCANCODE_RSHIFT] = "RShift"s;
	_codeNames[SDL_SCANCODE_RALT] = "RAlt"s;
	_codeNames[SDL_SCANCODE_RGUI] = "RGui"s;

	for (int i = 0; i < SDL_SCANCODE_COUNT; i++) {
		if (!_codeNames[i].empty()) {
			_codeMap[_codeNames[i]] = i;
		}
	}
	return true;
}

void Keyboard::clearChanges() {
	if (!_changedKeys.empty()) {
		for (auto symKey : _changedKeys) {
			if ((symKey & SDLK_SCANCODE_MASK) != 0) {
				uint32_t code = s_cast<uint32_t>(symKey) & ~SDLK_SCANCODE_MASK;
				_oldCodeStates[code] = _newCodeStates[code];
			} else {
				_oldKeyStates[symKey] = _newKeyStates[symKey];
			}
		}
		_changedKeys.clear();
	}
}

void Keyboard::clearStates() {
	for (int key = 0; key < SDL_SCANCODE_COUNT; ++key) {
		if (_newCodeStates[key] && !_codeNames[key].empty()) {
			EventArgs<Slice> keyUp("KeyUp"_slice, _codeNames[key]);
			handler(&keyUp);
		}
		if (_newKeyStates[key] && !_keyNames[key].empty()) {
			EventArgs<Slice> keyUp("KeyUp"_slice, _keyNames[key]);
			handler(&keyUp);
		}
	}
	std::fill(_oldKeyStates.begin(), _oldKeyStates.end(), false);
	std::fill(_newKeyStates.begin(), _newKeyStates.end(), false);
	std::fill(_oldCodeStates.begin(), _oldCodeStates.end(), false);
	std::fill(_newCodeStates.begin(), _newCodeStates.end(), false);
	_changedKeys.clear();
}

void Keyboard::attachIME(const KeyboardHandler& handler, bool showScreenKeyboard) {
	if (_imeHandler) {
		Event detachEvent("DetachIME"_slice);
		_imeHandler(&detachEvent);
	}
#if BX_PLATFORM_IOS
	// SDL3 UIKit focuses a UITextField inside StartTextInput, before SDL
	// checks ENABLE_SCREEN_KEYBOARD. Re-evaluate when focus changes hands.
	SharedApplication.invokeInRender([showScreenKeyboard]() {
		auto window = SharedApplication.getSDLWindow();
		if (showScreenKeyboard || SDL_HasKeyboard()) {
			if (!SDL_TextInputActive(window)) SDL_StartTextInput(window);
		} else {
			SDL_StopTextInput(window);
		}
	});
#else
	else {
		SharedApplication.invokeInRender([showScreenKeyboard]() {
			if (showScreenKeyboard) {
				SDL_StartTextInput(SharedApplication.getSDLWindow());
			} else {
				const char* previousHint = SDL_GetHint(SDL_HINT_ENABLE_SCREEN_KEYBOARD);
				const bool hadPreviousHint = previousHint != nullptr;
				const std::string previousValue = previousHint ? previousHint : "";
				// Match SDL's initial state: accept text events without opening the
				// mobile screen keyboard or keeping Android's DummyEdit focused.
				SDL_StopTextInput(SharedApplication.getSDLWindow());
				SDL_SetHint(SDL_HINT_ENABLE_SCREEN_KEYBOARD, "0");
				SDL_StartTextInput(SharedApplication.getSDLWindow());
				if (hadPreviousHint)
					SDL_SetHint(SDL_HINT_ENABLE_SCREEN_KEYBOARD, previousValue.c_str());
				else
					SDL_ResetHint(SDL_HINT_ENABLE_SCREEN_KEYBOARD);
			}
#if BX_PLATFORM_EMSCRIPTEN
			setWebIMEActive(true, showScreenKeyboard);
#endif
		});
	}
#endif // BX_PLATFORM_IOS
	_imeHandler = handler;
	Event attachEvent("AttachIME"_slice);
	_imeHandler(&attachEvent);
}

void Keyboard::detachIME() {
	if (_imeHandler) {
		Event detachEvent("DetachIME"_slice);
		_imeHandler(&detachEvent);
		_imeHandler = nullptr;
		SharedApplication.invokeInRender([] {
			SDL_StopTextInput(SharedApplication.getSDLWindow());
#if BX_PLATFORM_EMSCRIPTEN
			setWebIMEActive(false, false);
#endif
		});
	}
}

bool Keyboard::isIMEAttached() const {
	return !_imeHandler.IsEmpty();
}

void Keyboard::updateIMEPosHint(const Vec2& winPos) {
	SDL_Rect rc = {s_cast<int>(winPos.x), s_cast<int>(winPos.y), 0, 0};
#if BX_PLATFORM_IOS
	// SDL3 UIKit ignores zero-height input areas. Keep the lower edge
	// 45 points below the caret, as in the SDL2 keyboard avoidance path.
	rc.w = 1;
	rc.h = 45;
#elif BX_PLATFORM_ANDROID
	// Android's adjustPan anchor is in window pixels. Keep the same
	// logical clearance for the caret on high-density displays.
	rc.y += s_cast<int>(45 * SharedApplication.getDevicePixelRatio());
#endif
	SharedApplication.invokeInRender([rc]() {
		SDL_SetTextInputArea(SharedApplication.getSDLWindow(), &rc, 0);
#if BX_PLATFORM_EMSCRIPTEN
		EM_ASM({ Module['doraWebPlatform']?.setIMEPosition($0, $1); }, rc.x, rc.y);
#endif
	});
}

void Keyboard::handleEvent(const SDL_Event& event) {
	switch (event.type) {
		case SDL_EVENT_KEY_DOWN:
		case SDL_EVENT_KEY_UP: {
			// A physical key can have both a named scancode and a named keycode
			// (notably Delete). Dispatch each SDL event through one path only.
			const auto scan = event.key.scancode;
			const auto key = event.key.key;
			const bool byScan = scan > SDL_SCANCODE_UNKNOWN && scan < SDL_SCANCODE_COUNT && !_codeNames[scan].empty();
			if (!byScan && (key == SDLK_UNKNOWN || key >= SDL_SCANCODE_COUNT || _keyNames[key].empty())) break;
			const int index = byScan ? s_cast<int>(scan) : s_cast<int>(key);
			const Slice name = byScan ? _codeNames[index] : _keyNames[index];
			auto& states = byScan ? _newCodeStates : _newKeyStates;
			const bool wasDown = states[index];
			const bool down = event.type == SDL_EVENT_KEY_DOWN;
			if (down != wasDown) {
				states[index] = down;
				_changedKeys.push_back(byScan ? SDL_SCANCODE_TO_KEYCODE(index) : index);
			}
			if (down) {
				if (event.key.repeat) {
					EventArgs<Slice> keyRepeat("KeyRepeat"_slice, name);
					handler(&keyRepeat);
				} else if (!wasDown) {
					EventArgs<Slice> keyDown("KeyDown"_slice, name);
					handler(&keyDown);
				}
				EventArgs<Slice> keyPressed("KeyPressed"_slice, name);
				handler(&keyPressed);
			} else if (wasDown) {
				EventArgs<Slice> keyUp("KeyUp"_slice, name);
				handler(&keyUp);
			}
			break;
		}
		case SDL_EVENT_TEXT_INPUT: {
			Slice text(event.text.text);
			EventArgs<Slice> textInput("TextInput"_slice, text);
			_imeHandler(&textInput);
			break;
		}
		case SDL_EVENT_TEXT_EDITING: {
			Slice text(event.edit.text);
			EventArgs<Slice, int, int> textEditing("TextEditing"_slice, text, event.edit.start, event.edit.length);
			_imeHandler(&textEditing);
			break;
		}
		default:
			break;
	}
}

std::pair<bool, bool> Keyboard::getKeyStates(String name) const {
	// Keypad and main keyboard keys share names. Compare their combined
	// state across frames so releasing one cannot release the other.
	auto key = _keyMap.find(name);
	auto code = _codeMap.find(name);
	if (key == _keyMap.end() && code == _codeMap.end()) {
		Warn("invalid keyboard button name for \"{}\"", name.toString());
		return {false, false};
	}
	return {
		(key != _keyMap.end() && _oldKeyStates[key->second]) || (code != _codeMap.end() && _oldCodeStates[code->second]),
		(key != _keyMap.end() && _newKeyStates[key->second]) || (code != _codeMap.end() && _newCodeStates[code->second])};
}

bool Keyboard::isKeyDown(String name) const {
	const auto [wasDown, down] = getKeyStates(name);
	return !wasDown && down;
}

bool Keyboard::isKeyUp(String name) const {
	const auto [wasDown, down] = getKeyStates(name);
	return wasDown && !down;
}

bool Keyboard::isKeyPressed(String name) const {
	return getKeyStates(name).second;
}

NS_DORA_END
