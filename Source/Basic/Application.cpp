/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Basic/Application.h"
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
#include "Basic/WindowsRenderer.h"
#endif
#include "Basic/ProjectLink.h"
#include "Basic/IDEInput.h"

#include "Basic/AutoreleasePool.h"
#include "Basic/Content.h"
#include "Basic/Database.h"
#include "Basic/Director.h"
#include "Common/Async.h"
#include "Event/Event.h"
#include "Event/Listener.h"
#include "GUI/ImGuiDora.h"
#include "Godot/GodotNode.h"
#include "Http/XrtNetwork.h"
#include "Input/Controller.h"
#include "Lua/BuiltinModules.h"
#include "Lua/ToLua/tolua++.h"
#include "Render/View.h"

#include "Other/utf8.h"
#include <csignal>

#include "SDL.h"
#if (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
#include "Basic/GuiInstance.h"
#if BX_PLATFORM_WINDOWS
#include "Basic/WindowsGame.h"
#include "Basic/WindowsUpdate.h"
#endif
#if BX_PLATFORM_OSX
namespace Dora {
void activateGuiWindowMac(SDL_Window* window);
}
#endif
#endif
#if (BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
#include <atomic>
#include <system_error>
#endif
#if BX_PLATFORM_ANDROID
#include "Input/Keyboard.h"
#include "SDL_system.h"
#include <android/native_window.h>
extern "C" void doraVkWindow(void* window);

static ANativeWindow* acquireAndroidWindow(SDL_Window* window) {
	auto properties = SDL_GetWindowProperties(window);
	if (!SDL_LockProperties(properties)) return nullptr;
	auto native = static_cast<ANativeWindow*>(SDL_GetPointerProperty(properties, SDL_PROP_WINDOW_ANDROID_WINDOW_POINTER, nullptr));
	if (native) ANativeWindow_acquire(native);
	SDL_UnlockProperties(properties);
	return native;
}
#include <array>
#include <atomic>
#endif
#include "bx/filepath.h"
#include "bx/timer.h"

#if BX_PLATFORM_EMSCRIPTEN
#include "Web/WebTaskQueue.h"
#include <emscripten/emscripten.h>
#include <emscripten/html5.h>
#endif

#include <algorithm>
#include <chrono>
#include <cmath>
#if !BX_PLATFORM_EMSCRIPTEN
#include <condition_variable>
#if defined(__GLIBC__) && !defined(DORA_AS_LIB)
#include <malloc.h>
#endif
#endif
#include <deque>
#include <mutex>
#include <cstring>
#include <cstdlib>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <thread>

#if BX_PLATFORM_OSX || BX_PLATFORM_ANDROID
#include <unistd.h>
#endif // BX_PLATFORM_OSX || BX_PLATFORM_ANDROID

#define DORA_VERSION "1.10.4"_slice
#define DORA_REVISION "6"_slice

namespace {
#if !BX_PLATFORM_EMSCRIPTEN
// The remote IDE replaces the idle launcher with a static connection panel.
// Only extend the wait between requests, and wake it for incoming work.
std::mutex ideIdleMutex;
std::condition_variable ideIdleWake;
std::chrono::steady_clock::time_point lastLogicRequest;
#endif

#if BX_PLATFORM_WINDOWS
float windowContentScale(SDL_Window* window) {
	const float scale = SDL_GetWindowDisplayScale(window);
	return scale > 0.0f ? scale : 1.0f;
}
#endif
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
bool registerDoraUrlHandler();
std::string getDoraUrlHandlerState();
#endif
#if (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
Dora::GuiInstance* guiInstance = nullptr;

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX
void activateGuiWindow(SDL_Window* window) {
#if BX_PLATFORM_OSX
	Dora::activateGuiWindowMac(window);
#else
	SDL_ShowWindow(window);
	HWND native = (HWND)SDL_GetPointerProperty(SDL_GetWindowProperties(window), SDL_PROP_WINDOW_WIN32_HWND_POINTER, nullptr);
	if (!native) {
		SDL_RaiseWindow(window);
		return;
	}
	// Restore once from the live Win32 state. A second restore after the
	// window gains focus can undo a new minimize from the user.
	if (IsIconic(native)) ShowWindow(native, SW_RESTORE);
	if (GetForegroundWindow() != native) {
		SetForegroundWindow(native);
		HWND foreground = GetForegroundWindow();
		if (foreground && foreground != native) {
			// A launcher without foreground permission cannot grant it to us.
			// Temporarily share the foreground input queue for this explicit
			// activation, without changing maximization or always-on-top state.
			DWORD foregroundThread = GetWindowThreadProcessId(foreground, nullptr);
			DWORD currentThread = GetCurrentThreadId();
			if (foregroundThread != currentThread && AttachThreadInput(currentThread, foregroundThread, TRUE)) {
				BringWindowToTop(native);
				SetForegroundWindow(native);
				AttachThreadInput(currentThread, foregroundThread, FALSE);
			}
		}
	}
#endif
}
#endif
#endif
#if (BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
// Standalone POSIX applications only. The watchdog deliberately lives until
// process exit, including SDL shutdown and static destruction. Only database
// work may delay forced exit; render/logic-thread acknowledgement is not needed.
class ShutdownWatchdog {
public:
	static bool start(void (*beforeExit)()) {
		static const bool started = [beforeExit] {
			struct sigaction action{};
			action.sa_handler = handleSignal;
			sigemptyset(&action.sa_mask);
			struct sigaction oldTerm{};
			struct sigaction oldInt{};
			if (sigaction(SIGTERM, &action, &oldTerm) != 0) return false;
			if (sigaction(SIGINT, &action, &oldInt) != 0) {
				sigaction(SIGTERM, &oldTerm, nullptr);
				return false;
			}
			try {
				std::thread([beforeExit] {
					int signal;
					do {
						std::this_thread::sleep_for(std::chrono::milliseconds(20));
						signal = requestedSignal.load(std::memory_order_relaxed);
					} while (signal == 0);
					// Drain SQLite first; the grace period starts only after it stops.
					beforeExit();
					std::this_thread::sleep_for(std::chrono::seconds(3));
					std::_Exit(128 + signal);
				}).detach();
			} catch (const std::system_error&) {
				sigaction(SIGINT, &oldInt, nullptr);
				sigaction(SIGTERM, &oldTerm, nullptr);
				return false;
			}
			return true;
		}();
		return started;
	}

	static bool isRequested() {
		return requestedSignal.load(std::memory_order_relaxed) != 0;
	}

private:
	static_assert(std::atomic<int>::is_always_lock_free,
		"Signal handling requires lock-free atomics");
	inline static std::atomic<int> requestedSignal{0};
	static void handleSignal(int signal) {
		int expected = 0;
		requestedSignal.compare_exchange_strong(expected, signal, std::memory_order_relaxed);
	}
};
#endif

std::mutex receivedFileMutex;
std::deque<std::string> receivedFiles;
std::mutex openProjectMutex;
std::deque<std::string> openProjects;
std::deque<std::string> g_webTextEvents;

// SDL3 text events only keep their text until the next event pump. Own the
// string while the SDL_Event travels through the logic queue.
struct LogicSDLEvent {
	SDL_Event event;
	std::string text;
};

static LogicSDLEvent makeLogicSDLEvent(const SDL_Event& event) {
	LogicSDLEvent payload{event};
	if (event.type == SDL_EVENT_TEXT_INPUT) {
		payload.text = event.text.text ? event.text.text : "";
	} else if (event.type == SDL_EVENT_TEXT_EDITING) {
		payload.text = event.edit.text ? event.edit.text : "";
	}
	return payload;
}

static SDL_Event decodeLogicSDLEvent(LogicSDLEvent& payload) {
	SDL_Event event = payload.event;
	if (event.type == SDL_EVENT_TEXT_INPUT) {
		event.text.text = payload.text.c_str();
	} else if (event.type == SDL_EVENT_TEXT_EDITING) {
		event.edit.text = payload.text.c_str();
	}
	return event;
}
#if BX_PLATFORM_EMSCRIPTEN
void setWebRuntimeState(const char* state, const char* detail = "") {
	// The page owns lifecycle UI even when main runs on a pthread. Synchronous
	// proxying keeps the borrowed UTF-8 strings alive until the page has read them.
	MAIN_THREAD_EM_ASM({
		if (typeof window.doraSetState === "function") {
			window.doraSetState(UTF8ToString($0), UTF8ToString($1));
		}
	}, state, detail);
}
#endif
#if BX_PLATFORM_ANDROID
std::function<void(std::string)> filePickerCallback;
#endif
}

#if BX_PLATFORM_ANDROID
#include <jni.h>
static std::string g_androidAPKPath;
extern "C" {
JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeSetPath(JNIEnv* env, jclass cls, jstring apkPath) {
	const char* pathString = env->GetStringUTFChars(apkPath, NULL);
	g_androidAPKPath = pathString;
	env->ReleaseStringUTFChars(apkPath, pathString);
}
}
static float g_androidScreenDensity;
// Insets can change without a window resize, including a 180-degree rotation.
// Publish all four edges together, even before the logic thread is running.
static std::mutex g_androidInsetsMutex;
static std::array<int, 4> g_androidInsets{};
static std::atomic<bool> g_androidInsetsChanged{false};
extern "C" {
JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeSetSafeAreaInsets(JNIEnv*, jclass, jint left, jint top, jint right, jint bottom) {
	const std::array<int, 4> insets{left, top, right, bottom};
	std::lock_guard<std::mutex> lock(g_androidInsetsMutex);
	if (insets == g_androidInsets) return;
	g_androidInsets = insets;
	g_androidInsetsChanged.store(true);
}


JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeIDEState(JNIEnv* env, jclass, jstring state, jstring message) {
 const char* value = env->GetStringUTFChars(state, nullptr);
 const char* reason = env->GetStringUTFChars(message, nullptr);
 std::string stateText(value ? value : ""), messageText(reason ? reason : "");
 if (value) env->ReleaseStringUTFChars(state, value);
 if (reason) env->ReleaseStringUTFChars(message, reason);
 Dora::Singleton<Dora::Application>::shared().invokeInLogic([stateText, messageText]() {
  Dora::Event::send(std::string_view("AppIDEState"), stateText, messageText);
 });
}

JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeIDEInputFocus(JNIEnv*, jclass, jboolean ideFocused) {
	Dora::notifyIDEInputFocus(ideFocused);
}

JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeSetScreenDensity(JNIEnv* env, jclass cls, jfloat screenDensity) {
	g_androidScreenDensity = s_cast<float>(screenDensity);
}
}
static std::string g_androidInstallFile;
extern "C" {
JNIEXPORT jstring JNICALL Java_org_ippclub_dorassr_MainActivity_nativeGetInstallFile(JNIEnv* env, jclass cls) {
	jstring jstr = env->NewStringUTF(g_androidInstallFile.c_str());
	g_androidInstallFile.clear();
	return jstr;
}
}
extern "C" JNIEXPORT jboolean JNICALL Java_org_ippclub_dorassr_MainActivity_nativeOpenProjectLink(JNIEnv* env, jclass, jstring value) {
	if (!value) return JNI_FALSE;
	const char* link = env->GetStringUTFChars(value, nullptr);
	if (!link) return JNI_FALSE;
	// This queue does not require the Application singleton or SDL to be ready.
	const bool accepted = Dora::Application::queueOpenProjectLink(link);
	env->ReleaseStringUTFChars(value, link);
	return accepted ? JNI_TRUE : JNI_FALSE;
}

extern "C" JNIEXPORT void JNICALL Java_org_ippclub_dorassr_MainActivity_nativeReceiveFile(JNIEnv* env, jclass, jstring value, jboolean picked) {
	const jchar* text = env->GetStringChars(value, nullptr);
	std::string path = text ? CodeCvt::utf16to8(std::u16string(r_cast<const char16_t*>(text), env->GetStringLength(value))) : "";
	if (text) env->ReleaseStringChars(value, text);
	if (!picked) {
		Dora::Application::queueReceivedFile(std::move(path));
		return;
	}
	Dora::Singleton<Dora::Application>::shared().invokeInLogic([path = std::move(path)]() {
		auto callback = std::move(filePickerCallback);
		filePickerCallback = nullptr;
		if (callback) callback(path);
	});
}

static bool androidFileAction(const char* name, const std::string& path) {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	jobject activity = static_cast<jobject>(SDL_GetAndroidActivity());
	if (!env || !activity) return false;
	jclass clazz = env->GetObjectClass(activity);
	jmethodID method = clazz ? env->GetMethodID(clazz, name, "(Ljava/lang/String;)V") : nullptr;
	if (method) {
		auto utf16 = CodeCvt::utf8to16(path);
		jstring value = env->NewString(r_cast<const jchar*>(utf16.data()), s_cast<jsize>(utf16.size()));
		env->CallVoidMethod(activity, method, value);
		env->DeleteLocalRef(value);
	}
	bool success = method && !env->ExceptionCheck();
	if (env->ExceptionCheck()) env->ExceptionClear();
	if (clazz) env->DeleteLocalRef(clazz);
	env->DeleteLocalRef(activity);
	return success;
}

int doraAndroidHasExportTemplate(lua_State* state) {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	bool available = false;
	if (env) {
		auto activity = static_cast<jobject>(SDL_GetAndroidActivity());
		if (activity) {
			auto clazz = env->GetObjectClass(activity);
			auto method = clazz ? env->GetMethodID(clazz, "hasGameApkTemplate", "(Z)Z") : nullptr;
			if (method) available = env->CallBooleanMethod(activity, method, lua_toboolean(state, 1) ? JNI_TRUE : JNI_FALSE) == JNI_TRUE;
			if (env->ExceptionCheck()) {
				env->ExceptionClear();
				available = false;
			}
			if (clazz) env->DeleteLocalRef(clazz);
			env->DeleteLocalRef(activity);
		}
	}
	lua_pushboolean(state, available);
	return 1;
}

// Internal editor integration. The Java activity owns the dialog and worker.
int doraAndroidExportGame(lua_State* state) {
	const char* values[] = {luaL_checkstring(state, 1), luaL_checkstring(state, 2), luaL_checkstring(state, 3)};
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	if (!env) {
		lua_pushboolean(state, false);
		return 1;
	}
	auto activity = static_cast<jobject>(SDL_GetAndroidActivity());
	bool dispatched = false;
	if (activity) {
		auto clazz = env->GetObjectClass(activity);
		auto method = clazz ? env->GetMethodID(clazz, "exportGameApk",
			"(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V") : nullptr;
		if (method) {
			jstring args[3]{};
			for (size_t i = 0; i < 3; ++i) {
				auto utf16 = CodeCvt::utf8to16(values[i]);
				args[i] = env->NewString(r_cast<const jchar*>(utf16.data()), s_cast<jsize>(utf16.size()));
				if (!args[i]) break;
			}
			if (args[2]) {
				env->CallVoidMethod(activity, method, args[0], args[1], args[2], lua_toboolean(state, 4) ? JNI_TRUE : JNI_FALSE);
				dispatched = !env->ExceptionCheck();
			}
			for (auto arg : args) if (arg) env->DeleteLocalRef(arg);
		}
		if (env->ExceptionCheck()) env->ExceptionClear();
		if (clazz) env->DeleteLocalRef(clazz);
		env->DeleteLocalRef(activity);
	}
	lua_pushboolean(state, dispatched);
	return 1;
}

static void setAndroidAppWebView(const std::string& path, bool visible) {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	jobject activity = static_cast<jobject>(SDL_GetAndroidActivity());
	if (!env || !activity) return;
	jclass clazz = env->GetObjectClass(activity);
	jmethodID method = clazz ? env->GetMethodID(clazz, "setAppWebView", "(Ljava/lang/String;Z)V") : nullptr;
	if (method) {
		jstring jpath = env->NewStringUTF(path.c_str());
		if (jpath) {
			env->CallVoidMethod(activity, method, jpath, visible ? JNI_TRUE : JNI_FALSE);
			env->DeleteLocalRef(jpath);
		}
	}
	if (env->ExceptionCheck()) {
		env->ExceptionClear();
		Error("failed to update Android AppWebView");
	}
	if (clazz) env->DeleteLocalRef(clazz);
	env->DeleteLocalRef(activity);
}
#endif // BX_PLATFORM_ANDROID

#if BX_PLATFORM_WINDOWS
#include <shellapi.h>
#endif // BX_PLATFORM_WINDOWS

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
#include "nfd/nfd.hpp"
#include "nfd/nfd_sdl3.h"
#endif // BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX

NS_DORA_BEGIN

#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND) && !defined(DORA_AS_LIB)
bool WindowsRenderer::restart(Choice choice) {
    std::wstring executable(32768, L'\0');
    const DWORD length = GetModuleFileNameW(nullptr, executable.data(), static_cast<DWORD>(executable.size()));
    if (!length || length >= executable.size()) return false;
    executable.resize(length);
    // Only replay the asset root and the chosen backend, never a project URL.
    auto assets = std::filesystem::u8path(SharedContent.getAssetPath()) / ".";
    std::wstring command = L"\"" + executable + L"\" --renderer-restart-parent=" + std::to_wstring(GetCurrentProcessId())
        + L" --renderer " + (choice == Choice::OpenGL ? L"opengl" : L"d3d12") + L" --asset \"" + assets.wstring() + L"\"";
    STARTUPINFOW startup{};
    startup.cb = sizeof(startup);
    PROCESS_INFORMATION child{};
    if (!CreateProcessW(executable.c_str(), command.data(), nullptr, nullptr, FALSE, 0, nullptr, nullptr, &startup, &child)) return false;
    CloseHandle(child.hThread);
    CloseHandle(child.hProcess);
    SharedApplication.setDevMode(false);
    SharedApplication.shutdown();
    return true;
}
#endif

void notifyIDEInputFocus(bool ideFocused) {
	SharedApplication.invokeInLogic([ideFocused]() {
		SDL_Event event{};
		// Cancel consumers before clearStates emits synthetic key releases.
		event.type = SDL_EVENT_WINDOW_FOCUS_LOST;
		SharedDirector.handleSDLEvent(event);
		SharedApplication.eventHandler(event);
		if (!ideFocused) {
			event.type = SDL_EVENT_WINDOW_FOCUS_GAINED;
			SharedDirector.handleSDLEvent(event);
			SharedApplication.eventHandler(event);
		}
	});
	// Native browser children do not send their key-up events through SDL.
	// Reset its raw modifier state too, on the thread that pumps SDL events.
	SharedApplication.invokeInRender(SDL_ResetKeyboard);
}

namespace {

namespace fs = std::filesystem;

#define DORA_CLI_SUPPORTED (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX)

#if !BX_PLATFORM_EMSCRIPTEN
void initDeviceIO() {
	// Optional devices must not prevent the engine from starting.
	SDL_InitSubSystem(SDL_INIT_AUDIO);
	SDL_InitSubSystem(SDL_INIT_SENSOR);
	SDL_InitSubSystem(SDL_INIT_CAMERA);
}
#endif

int cliCommandIndex(int argc, char* argv[]) {
	if (!argv) return -1;
	for (int i = 1; i < argc; i++) {
		if (!argv[i]) continue;
		std::string_view arg(argv[i]);
		if (arg == "cli" || arg == "-h" || arg == "--help") {
			return i;
		}
		if (arg == "--asset") {
			if (i + 1 < argc) i++;
			continue;
		}
		if (arg.rfind("--asset=", 0) == 0) {
			continue;
		}
		break;
	}
	return -1;
}

#if DORA_CLI_SUPPORTED

extern "C" {
int luaopen_yue(lua_State* L);
int luaopen_colibc_json(lua_State* L);
} // extern "C"

struct CliLuaState {
	lua_State* L = nullptr;
	~CliLuaState() {
		if (L) lua_close(L);
	}
};

std::string cliGetString(lua_State* L, int index) {
	size_t len = 0;
	auto str = luaL_checklstring(L, index, &len);
	return {str, len};
}

std::string cliPathString(const fs::path& path) {
	auto value = path.u8string();
	return {reinterpret_cast<const char*>(value.data()), value.size()};
}

fs::path cliAbsolutePath(const fs::path& path, const fs::path& base = fs::current_path()) {
	return fs::absolute(path.is_relative() ? base / path : path).lexically_normal();
}

struct CliAssetArgument {
	std::optional<fs::path> path;
	std::string error;
};

CliAssetArgument cliFindAssetArgument(int argc, char* argv[]) {
	constexpr std::string_view assetPrefix = "--asset=";
	for (int i = 1; i < argc; i++) {
		if (!argv[i]) continue;
		std::string_view arg(argv[i]);
		if (arg == "--asset") {
			if (i + 1 >= argc || !argv[i + 1] || !*argv[i + 1]) {
				return {std::nullopt, "--asset expects a value"};
			}
			return {cliAbsolutePath(argv[i + 1]), {}};
		}
		if (arg.rfind(assetPrefix, 0) == 0) {
			auto value = arg.substr(assetPrefix.size());
			if (value.empty()) {
				return {std::nullopt, "--asset expects a value"};
			}
			return {cliAbsolutePath(std::string(value)), {}};
		}
	}
	return {};
}

bool cliIsAssetArgument(int argc, char* argv[], int& index) {
	if (!argv[index]) return false;
	std::string_view arg(argv[index]);
	if (arg == "--asset") {
		if (index + 1 < argc) index++;
		return true;
	}
	return arg.rfind("--asset=", 0) == 0;
}

void cliPushFileError(lua_State* L, const std::string& message) {
	lua_pushnil(L);
	lua_pushlstring(L, message.c_str(), message.size());
}

int cliLuaCwd(lua_State* L) {
	auto path = cliPathString(fs::current_path());
	lua_pushlstring(L, path.c_str(), path.size());
	return 1;
}

int cliLuaEnv(lua_State* L) {
	auto name = cliGetString(L, 1);
	if (auto value = std::getenv(name.c_str())) {
		lua_pushstring(L, value);
	} else if (lua_gettop(L) >= 2) {
		lua_pushvalue(L, 2);
	} else {
		lua_pushnil(L);
	}
	return 1;
}

int cliLuaAbsolute(lua_State* L) {
	auto path = fs::u8path(cliGetString(L, 1));
	auto base = lua_gettop(L) >= 2 && !lua_isnil(L, 2) ? fs::u8path(cliGetString(L, 2)) : fs::current_path();
	auto result = cliPathString(cliAbsolutePath(path, base));
	lua_pushlstring(L, result.c_str(), result.size());
	return 1;
}

int cliLuaExists(lua_State* L) {
	std::error_code err;
	lua_pushboolean(L, fs::exists(fs::u8path(cliGetString(L, 1)), err));
	return 1;
}

int cliLuaIsDir(lua_State* L) {
	std::error_code err;
	lua_pushboolean(L, fs::is_directory(fs::u8path(cliGetString(L, 1)), err));
	return 1;
}

int cliLuaIsFile(lua_State* L) {
	std::error_code err;
	lua_pushboolean(L, fs::is_regular_file(fs::u8path(cliGetString(L, 1)), err));
	return 1;
}

int cliLuaMkdirs(lua_State* L) {
	std::error_code err;
	fs::create_directories(fs::u8path(cliGetString(L, 1)), err);
	lua_pushboolean(L, !err);
	if (err) lua_pushstring(L, err.message().c_str());
	return err ? 2 : 1;
}

int cliLuaReadFile(lua_State* L) {
	auto path = cliGetString(L, 1);
	std::ifstream in(fs::u8path(path), std::ios::binary);
	if (!in) {
		cliPushFileError(L, "failed to read file: " + path);
		return 2;
	}
	std::string content((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
	lua_pushlstring(L, content.data(), content.size());
	return 1;
}

int cliLuaWriteFile(lua_State* L) {
	auto path = fs::u8path(cliGetString(L, 1));
	size_t len = 0;
	auto data = luaL_checklstring(L, 2, &len);
	if (auto parent = path.parent_path(); !parent.empty()) {
		std::error_code err;
		fs::create_directories(parent, err);
		if (err) {
			lua_pushboolean(L, false);
			lua_pushstring(L, err.message().c_str());
			return 2;
		}
	}
	std::ofstream out(path, std::ios::binary);
	if (!out) {
		lua_pushboolean(L, false);
		lua_pushstring(L, ("failed to write file: " + cliPathString(path)).c_str());
		return 2;
	}
	out.write(data, s_cast<std::streamsize>(len));
	lua_pushboolean(L, true);
	return 1;
}

int cliLuaListDir(lua_State* L) {
	auto path = fs::u8path(cliGetString(L, 1));
	std::error_code err;
	if (!fs::is_directory(path, err)) {
		lua_newtable(L);
		return 1;
	}
	lua_newtable(L);
	int i = 1;
	for (const auto& entry : fs::directory_iterator(path, err)) {
		if (err) break;
		std::error_code statusErr;
		auto status = entry.symlink_status(statusErr);
		if (statusErr) continue;
		lua_newtable(L);
		auto name = cliPathString(entry.path().filename());
		auto fullPath = cliPathString(entry.path());
		lua_pushlstring(L, name.c_str(), name.size());
		lua_setfield(L, -2, "name");
		lua_pushlstring(L, fullPath.c_str(), fullPath.size());
		lua_setfield(L, -2, "path");
		lua_pushboolean(L, fs::is_directory(status));
		lua_setfield(L, -2, "isDir");
		lua_pushboolean(L, fs::is_regular_file(status));
		lua_setfield(L, -2, "isFile");
		lua_pushboolean(L, fs::is_symlink(status));
		lua_setfield(L, -2, "isLink");
		lua_rawseti(L, -2, i++);
	}
	return 1;
}

int cliLuaMTime(lua_State* L) {
	std::error_code err;
	auto time = fs::last_write_time(fs::u8path(cliGetString(L, 1)), err);
	lua_pushnumber(L, err ? 0.0 : s_cast<lua_Number>(time.time_since_epoch().count()));
	return 1;
}

int cliLuaSystem(lua_State* L) {
	auto command = cliGetString(L, 1);
	fs::path cwd;
	bool hasCwd = lua_gettop(L) >= 2 && !lua_isnil(L, 2);
	if (hasCwd) cwd = cliGetString(L, 2);
	auto oldPath = fs::current_path();
	if (hasCwd) fs::current_path(cwd);
	int result = std::system(command.c_str());
	if (hasCwd) fs::current_path(oldPath);
	lua_pushinteger(L, result);
	return 1;
}

#if BX_PLATFORM_WINDOWS
int cliLuaSpawn(lua_State* L) {
	auto command = CodeCvt::utf8to16(cliGetString(L, 1));
	auto cwd = CodeCvt::utf8to16(cliGetString(L, 2));
	STARTUPINFOW startup{};
	startup.cb = sizeof(startup);
	PROCESS_INFORMATION process{};
	// The engine outlives the CLI; it must not retain the caller's output pipes.
	if (!CreateProcessW(nullptr, reinterpret_cast<LPWSTR>(command.data()), nullptr, nullptr,
			FALSE, 0, nullptr, reinterpret_cast<LPCWSTR>(cwd.c_str()), &startup, &process)) {
		lua_pushinteger(L, GetLastError());
		return 1;
	}
	CloseHandle(process.hThread);
	CloseHandle(process.hProcess);
	lua_pushinteger(L, 0);
	return 1;
}
#endif

#if BX_PLATFORM_WINDOWS
volatile LONG cliHttpInterrupted = 0;

BOOL WINAPI cliHttpInterrupt(DWORD event) {
	if (event != CTRL_C_EVENT) return FALSE;
	InterlockedExchange(&cliHttpInterrupted, 1);
	return TRUE;
}
#else
volatile std::sig_atomic_t cliHttpInterrupted = 0;

void cliHttpInterrupt(int) {
	cliHttpInterrupted = 1;
}
#endif

int cliLuaHttp(lua_State* L) {
	auto method = cliGetString(L, 1);
	auto url = cliGetString(L, 2);
	std::vector<std::string> names;
	std::vector<std::string> values;
	if (lua_istable(L, 3)) {
		lua_pushnil(L);
		while (lua_next(L, 3) != 0) {
			size_t keyLen = 0;
			size_t valueLen = 0;
			auto key = luaL_tolstring(L, -2, &keyLen);
			auto value = luaL_tolstring(L, -2, &valueLen);
			names.emplace_back(key, keyLen);
			values.emplace_back(value, valueLen);
			lua_pop(L, 3);
		}
	}
	size_t bodyLen = 0;
	auto body = lua_gettop(L) >= 4 && !lua_isnil(L, 4) ? luaL_checklstring(L, 4, &bodyLen) : nullptr;
	auto timeout = lua_gettop(L) >= 5 && !lua_isnil(L, 5) ? luaL_checknumber(L, 5) : 10.0;
	std::vector<const char*> headerNames;
	std::vector<const char*> headerValues;
	headerNames.reserve(names.size());
	headerValues.reserve(values.size());
	for (const auto& name : names) headerNames.push_back(name.c_str());
	for (const auto& value : values) headerValues.push_back(value.c_str());
	const bool interruptible = lua_toboolean(L, 6) != 0;
	DoraXrtHttpShouldCancel shouldCancel = nullptr;
#if BX_PLATFORM_WINDOWS
	if (interruptible) {
		// Dora.exe uses the GUI subsystem, even when invoked as a CLI.
		// Join the invoking terminal before installing its Ctrl+C handler.
		if (GetConsoleCP() == 0) {
			const HANDLE input = GetStdHandle(STD_INPUT_HANDLE);
			const HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
			const HANDLE error = GetStdHandle(STD_ERROR_HANDLE);
			if (AttachConsole(ATTACH_PARENT_PROCESS)) {
				// Attaching can replace inherited pipes, including redirected JSON output.
				if (input && input != INVALID_HANDLE_VALUE) SetStdHandle(STD_INPUT_HANDLE, input);
				if (output && output != INVALID_HANDLE_VALUE) SetStdHandle(STD_OUTPUT_HANDLE, output);
				if (error && error != INVALID_HANDLE_VALUE) SetStdHandle(STD_ERROR_HANDLE, error);
			}
		}
		InterlockedExchange(&cliHttpInterrupted, 0);
		if (SetConsoleCtrlHandler(cliHttpInterrupt, TRUE)) {
			shouldCancel = [](void*) -> int { return InterlockedCompareExchange(&cliHttpInterrupted, 0, 0) != 0; };
		}
	}
	DEFER(if (shouldCancel) SetConsoleCtrlHandler(cliHttpInterrupt, FALSE));
#else
	auto previousHandler = SIG_ERR;
	if (interruptible) {
		cliHttpInterrupted = 0;
		previousHandler = std::signal(SIGINT, cliHttpInterrupt);
		if (previousHandler != SIG_ERR) shouldCancel = [](void*) -> int { return cliHttpInterrupted != 0; };
	}
	DEFER(if (previousHandler != SIG_ERR) std::signal(SIGINT, previousHandler));
#endif
	DoraXrtHttpResponse response{};
	auto status = DoraXrtHttpExecute(
		method.c_str(),
		url.c_str(),
		headerNames.data(),
		headerValues.data(),
		headerNames.size(),
		body,
		bodyLen,
		s_cast<unsigned int>(timeout * 1000.0),
		0,
		shouldCancel,
		nullptr,
		&response);
	lua_newtable(L);
	lua_pushinteger(L, status);
	lua_setfield(L, -2, "netStatus");
	lua_pushstring(L, DoraXrtHttpStatusName(status));
	lua_setfield(L, -2, "netStatusName");
	lua_pushinteger(L, response.statusCode);
	lua_setfield(L, -2, "statusCode");
	lua_pushlstring(L, response.body ? response.body : "", response.bodyLen);
	lua_setfield(L, -2, "body");
	lua_pushboolean(L, shouldCancel && shouldCancel(nullptr));
	lua_setfield(L, -2, "interrupted");
	DoraXrtHttpResponseFree(&response);
	return 1;
}

void cliSetFunc(lua_State* L, const char* name, lua_CFunction func) {
	lua_pushcfunction(L, func);
	lua_setfield(L, -2, name);
}

bool cliRegisterLua(lua_State* L, int argc, char* argv[], const fs::path& scriptPath, int cliIndex, const std::optional<fs::path>& assetPath, std::string& error) {
	luaL_openlibs(L);
	if (!dora_open_builtin_modules(L, error)) return false;
	luaL_requiref(L, "json", luaopen_colibc_json, 1);
	lua_pop(L, 1);
	luaL_requiref(L, "yue", luaopen_yue, 1);
	lua_pop(L, 1);
	lua_getglobal(L, "package");
	lua_getfield(L, -1, "path");
	auto packagePath = cliGetString(L, -1);
	lua_pop(L, 1);
	auto scriptDir = scriptPath.parent_path().string();
	auto assetsScriptDir = scriptPath.parent_path().parent_path().string();
	packagePath = scriptDir + "/?.lua;" + assetsScriptDir + "/?.lua;" + assetsScriptDir + "/?/init.lua;" + packagePath;
	lua_pushlstring(L, packagePath.c_str(), packagePath.size());
	lua_setfield(L, -2, "path");
	lua_pop(L, 1);

	if (assetPath) {
		auto path = assetPath->string();
		lua_newtable(L); // Content
		lua_pushlstring(L, path.c_str(), path.size());
		lua_setfield(L, -2, "assetPath");
		lua_setglobal(L, "Content");
	}

	lua_newtable(L); // Dora
	lua_newtable(L); // Dora.CLI
	lua_newtable(L); // args
	int argIndex = 1;
	for (int i = cliIndex + 1; i < argc; i++) {
		if (cliIsAssetArgument(argc, argv, i)) continue;
		lua_pushstring(L, argv[i]);
		lua_rawseti(L, -2, argIndex++);
	}
	lua_setfield(L, -2, "args");
	auto executablePath = cliAbsolutePath(argv[0]).string();
	lua_pushlstring(L, executablePath.c_str(), executablePath.size());
	lua_setfield(L, -2, "executablePath");
	auto path = scriptPath.string();
	lua_pushlstring(L, path.c_str(), path.size());
	lua_setfield(L, -2, "scriptPath");
	cliSetFunc(L, "cwd", cliLuaCwd);
	cliSetFunc(L, "env", cliLuaEnv);
	cliSetFunc(L, "absolute", cliLuaAbsolute);
	cliSetFunc(L, "exists", cliLuaExists);
	cliSetFunc(L, "isDir", cliLuaIsDir);
	cliSetFunc(L, "isFile", cliLuaIsFile);
	cliSetFunc(L, "mkdirs", cliLuaMkdirs);
	cliSetFunc(L, "readFile", cliLuaReadFile);
	cliSetFunc(L, "writeFile", cliLuaWriteFile);
	cliSetFunc(L, "listDir", cliLuaListDir);
	cliSetFunc(L, "mtime", cliLuaMTime);
	cliSetFunc(L, "system", cliLuaSystem);
#if BX_PLATFORM_WINDOWS
	cliSetFunc(L, "spawn", cliLuaSpawn);
#endif
	cliSetFunc(L, "http", cliLuaHttp);
	lua_setfield(L, -2, "CLI");
	lua_setglobal(L, "Dora");
	return true;
}

bool cliSkipEntrySearchDir(const fs::path& path) {
	static const std::unordered_set<std::string> ignoredDirs = {
		".git", ".svn", ".hg", "build", "dist", "node_modules", "target",
	};
	return ignoredDirs.contains(path.filename().string());
}

std::optional<fs::path> cliFindScriptInRoot(const fs::path& root) {
	std::error_code err;
	auto base = fs::weakly_canonical(root, err);
	if (err) base = root;
	if (!fs::is_directory(base, err)) return std::nullopt;
	for (const auto& candidate : {base / "Script" / "Dev" / "cli.lua", base / "cli.lua"}) {
		if (fs::is_regular_file(candidate, err)) {
			return fs::weakly_canonical(candidate, err);
		}
		err.clear();
	}
	for (auto it = fs::recursive_directory_iterator(base, fs::directory_options::skip_permission_denied, err); it != fs::recursive_directory_iterator(); it.increment(err)) {
		if (err) {
			err.clear();
			continue;
		}
		const auto& entry = *it;
		if (entry.is_directory(err)) {
			if (cliSkipEntrySearchDir(entry.path())) {
				it.disable_recursion_pending();
			}
			continue;
		}
		if (entry.is_regular_file(err) && entry.path().filename() == "cli.lua") {
			return fs::weakly_canonical(entry.path(), err);
		}
	}
	return std::nullopt;
}

std::optional<fs::path> cliFindScript(int argc, char* argv[], const std::optional<fs::path>& assetPath) {
	if (auto script = std::getenv("DORA_CLI_SCRIPT")) {
		if (*script) return cliAbsolutePath(script);
	}
	std::vector<fs::path> candidates;
	if (assetPath) {
		candidates.push_back(*assetPath);
	}
	candidates.insert(candidates.end(), {
		fs::current_path() / "Assets",
		fs::current_path(),
	});
	if (argc > 0 && argv[0] && *argv[0]) {
		auto exe = cliAbsolutePath(argv[0]);
		auto exeDir = exe.parent_path();
		candidates.push_back(exeDir / "../Resources");
		candidates.push_back(exeDir / "..");
	}
	for (const auto& candidate : candidates) {
		if (auto script = cliFindScriptInRoot(candidate)) {
			return script;
		}
	}
	return std::nullopt;
}

int runCliApplication(int argc, char* argv[], int cliIndex) {
	if (std::string_view(argv[cliIndex]) != "cli") {
		std::cout << "Usage: Dora [--asset <path>] [cli <command> [options]]\n"
		             "  Dora                      Start the desktop application\n"
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
		             "  Dora --renderer <auto|d3d12|opengl>  Select graphics for this launch\n"
#endif
		             "  Dora cli --help           List CLI commands\n"
		             "  Dora cli <command> -h     Show command help\n"
		             "  Dora cli agent preview --help  Show preview options\n";
		return 0;
	}
	auto asset = cliFindAssetArgument(argc, argv);
	if (!asset.error.empty()) {
		std::cerr << asset.error << "\n";
		return 1;
	}
	auto scriptPath = cliFindScript(argc, argv, asset.path);
	if (!scriptPath) {
		std::cerr << "Dora CLI script cli.lua not found. Set DORA_CLI_SCRIPT or run from a Dora asset root.\n";
		return 1;
	}
	initDeviceIO();
	CliLuaState state{luaL_newstate()};
	if (!state.L) {
		std::cerr << "Failed to create Lua state for Dora CLI.\n";
		return 1;
	}
	std::string builtinModuleError;
	if (!cliRegisterLua(state.L, argc, argv, *scriptPath, cliIndex, asset.path, builtinModuleError)) {
		std::cerr << "Failed to initialize builtin Lua modules: " << builtinModuleError << "\n";
		return 1;
	}
	auto path = scriptPath->string();
	if (luaL_loadfile(state.L, path.c_str()) != LUA_OK) {
		std::cerr << lua_tostring(state.L, -1) << "\n";
		return 1;
	}
	if (lua_pcall(state.L, 0, 1, 0) != LUA_OK) {
		std::cerr << lua_tostring(state.L, -1) << "\n";
		return 1;
	}
	int exitCode = 0;
	if (lua_isinteger(state.L, -1)) {
		exitCode = s_cast<int>(lua_tointeger(state.L, -1));
	} else if (lua_isboolean(state.L, -1)) {
		exitCode = lua_toboolean(state.L, -1) ? 0 : 1;
	}
	return exitCode;
}

#else // DORA_CLI_SUPPORTED

int runCliApplication(int, char*[], int) {
	std::cerr << "Dora CLI mode is only supported on Windows, macOS, and Linux.\n";
	return 1;
}

#endif // DORA_CLI_SUPPORTED

#undef DORA_CLI_SUPPORTED

} // namespace

#if BX_PLATFORM_IOS
bool validateIOSMetalDevice(void *device, std::string &reason);
#endif

bool BGFXDora::init(const bgfx::PlatformData& data) {
	bgfx::Init init{};
	// Dora can render the host scene, Web IDE/ImGui, and embedded Love render
	// targets in the same bgfx frame. The bgfx defaults (6 MiB vertex / 2 MiB
	// index) are too small for otherwise valid Love workloads once the host UI
	// has consumed part of the frame-local pool. Keep an explicit fixed budget;
	// transient buffers are recycled by bgfx and do not grow across frames.
	init.limits.transientVbSize = 16 << 20;
	init.limits.transientIbSize = 4 << 20;
#ifdef DORA_MACOS_GL
	init.type = bgfx::RendererType::OpenGL;
#elif BX_PLATFORM_ANDROID
	init.type = data.context ? bgfx::RendererType::OpenGLES : bgfx::RendererType::Vulkan;
#elif BX_PLATFORM_LINUX
	if (data.context) {
		init.type = bgfx::RendererType::OpenGLES;
	}
#endif
#if BX_PLATFORM_WINDOWS
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
    using WindowsRenderer::Choice;
    const auto* legacyGL = std::getenv("DORA_GODOT_WINDOWS_GL");
    WindowsRenderer::startupPreference = WindowsRenderer::load(SharedContent.getAppPath());
    const auto choice = WindowsRenderer::overrideChoice.value_or(
        legacyGL && std::strcmp(legacyGL, "1") == 0 ? Choice::OpenGL : WindowsRenderer::startupPreference);
    init.type = choice == Choice::OpenGL ? bgfx::RendererType::OpenGL : bgfx::RendererType::Direct3D12;
    const auto requested = init.type;
    // A partially installed package should still open with the surviving bridge.
    if (const auto* base = SDL_GetBasePath(); base && !std::getenv("DORA_GODOT_LIBRARY")) {
        std::error_code ec;
        const auto root = std::filesystem::u8path(base);
        const bool dx = std::filesystem::is_regular_file(root / "dora_godot.dll", ec);
        const bool gl = std::filesystem::is_regular_file(root / "OpenGL" / "dora_godot.dll", ec);
        if (dx != gl) {
            const auto available = dx ? bgfx::RendererType::Direct3D12 : bgfx::RendererType::OpenGL;
            if (available != init.type) LogInfo("[Renderer] Requested Godot DLL missing, using the available backend.");
            init.type = available;
        }
    }
#elif defined(DORA_GODOT_WINDOWS_D3D12_BACKEND)
    init.type=bgfx::RendererType::Direct3D12;
#elif defined(DORA_GODOT_WINDOWS_GL_BACKEND)
    init.type=bgfx::RendererType::OpenGL;
#endif
    if (const char *warp=std::getenv("DORA_GODOT_D3D12_WARP"); warp && std::strcmp(warp,"1")==0)
        init.vendorId=BGFX_PCI_ID_SOFTWARE_RASTERIZER;
#endif
	bx::memCopy(&init.platformData, &data, sizeof(bgfx::PlatformData));
#if BX_PLATFORM_WINDOWS && defined(DORA_GODOT_WINDOWS_D3D12_BACKEND)
    bgfx::setD3D12StartupLogCallback([](bool error, const char* message) {
        const auto line = fmt::format("[D3D12] {}", message);
        if (error) {
            LogError(line);
        } else {
            LogInfo(line);
        }
    });
#endif
	_initialized = bgfx::init(init);
#if BX_PLATFORM_ANDROID
	if (_initialized) {
		LogInfo(fmt::format("[Renderer] requested={}, active={}", bgfx::getRendererName(init.type),
			bgfx::getRendererName(bgfx::getRendererType())));
	}
#endif
#if BX_PLATFORM_WINDOWS && defined(DORA_GODOT_WINDOWS_D3D12_BACKEND)
    bgfx::setD3D12StartupLogCallback(nullptr);
    if (_initialized) {
        const auto actual = bgfx::getRendererType();
#if !defined(DORA_GODOT_WINDOWS_GL_BACKEND)
        const auto requested = init.type;
#endif
        LogInfo(fmt::format("[Renderer] requested={}, active={}, fallback={}",
            bgfx::getRendererName(requested), bgfx::getRendererName(actual), actual != requested));
    } else {
        LogError("[Renderer] Failed to initialize a Windows renderer.");
#ifndef DORA_AS_LIB
        MessageBoxW(nullptr, L"Dora SSR could not initialize graphics. Please check your GPU driver.",
            L"Dora SSR", MB_OK | MB_ICONERROR);
#endif
    }
#endif
#if BX_PLATFORM_IOS
    if (_initialized) {
        std::string reason;
        const bool metal = bgfx::getRendererType() == bgfx::RendererType::Metal;
        if (!metal || !validateIOSMetalDevice(bgfx::getInternalData()->context, reason)) {
            if (!metal) reason = "Dora requires the Metal renderer on iOS";
            Error("{}", reason);
            bgfx::shutdown();
            _initialized = false;
        }
    }
#endif
#if BX_PLATFORM_EMSCRIPTEN
	// bgfx may fall back to Noop after WebGL context creation fails. That
	// cannot display a game, so report initialization failure to the Player.
	if (_initialized && bgfx::getRendererType() == bgfx::RendererType::Noop) {
		bgfx::shutdown();
		_initialized = false;
	}
#endif
	return _initialized;
}

BGFXDora::~BGFXDora() {
	if (_initialized) bgfx::shutdown();
}

Application::Application()
	: _seed(0)
	, _idled(false)
	, _fpsLimited(true)
	, _renderRunning(true)
	, _logicRunning(true)
#if BX_PLATFORM_EMSCRIPTEN
	, _webSuspended(false)
#endif
	, _fullScreen(false)
	, _alwaysOnTop(false)
	, _devMode(false)
	, _frame(0)
	, _visualWidth(1280)
	, _visualHeight(720)
	, _winWidth(_visualWidth)
	, _winHeight(_visualHeight)
	, _bufferWidth(0)
	, _bufferHeight(0)
	, _targetFPS(60)
	, _maxFPS(60)
	, _deltaTime(0)
	, _cpuTime(0)
	, _totalTime(0)
	, _frequency(double(bx::getHPFrequency()))
	, _sdlWindow(nullptr)
	, _sdlGLContext(nullptr)
	, _themeColor(0xfffac03d)
	, _winPosition{-1.0f, -1.0f}
	, _platformData{} {
	_lastTime = bx::getHPCounter() / _frequency;
#if !BX_PLATFORM_LINUX
	int localeCount = 0;
	SDL_Locale** locales = SDL_GetPreferredLocales(&localeCount);
	_locale = (locales && localeCount > 0 && locales[0]->language) ? locales[0]->language : "en";
	SDL_free(locales);
#else
	_locale = "en"s;
#endif
}

const std::string& Application::getLocale() const noexcept {
	return _locale;
}

void Application::setLocale(String var) {
	_locale = var.toString();
	Event::send("AppChange"_slice, "Locale"s);
}

Size Application::getBufferSize() const noexcept {
	return Size{s_cast<float>(_bufferWidth), s_cast<float>(_bufferHeight)};
}

Size Application::getVisualSize() const noexcept {
	return Size{s_cast<float>(_visualWidth), s_cast<float>(_visualHeight)};
}

#if !BX_PLATFORM_ANDROID && !BX_PLATFORM_IOS
Rect Application::getSafeArea() {
	return Rect{0.0f, 0.0f, s_cast<float>(_visualWidth), s_cast<float>(_visualHeight)};
}

bool Application::isReducedMotion() const noexcept {
	return false;
}
#endif

float Application::getDevicePixelRatio() const noexcept {
	// Hidden Web frames and minimized windows may have no drawable area.
	// Keep a valid density until dimensions become available again.
	if (_bufferWidth <= 0 || _visualWidth <= 0) return 1.0f;
	return s_cast<float>(_bufferWidth) / _visualWidth;
}

void Application::setThemeColor(Color var) {
	_themeColor = var;
	Event::send("AppChange"_slice, "Theme"s);
}

Color Application::getThemeColor() const noexcept {
	return _themeColor;
}

void Application::setSeed(uint32_t var) {
	_seed = var;
	_randomEngine.seed(var);
}

uint32_t Application::getSeed() const noexcept {
	return _seed;
}

uint32_t Application::getRand() {
	return _randomEngine();
}

uint32_t Application::getRandMin() const noexcept {
	return std::mt19937::min();
}

uint32_t Application::getRandMax() const noexcept {
	return std::mt19937::max();
}

void Application::setTargetFPS(uint32_t var) {
	_targetFPS = var;
}

uint32_t Application::getTargetFPS() const noexcept {
	return _targetFPS;
}

uint32_t Application::getMaxFPS() const noexcept {
	return _maxFPS;
}

void Application::setIdled(bool var) {
	_idled = var;
}

bool Application::isIdled() const noexcept {
	return _idled;
}

bool Application::isWebIDEEnabled() const noexcept {
	return _webIDEEnabled.load(std::memory_order_relaxed);
}

void Application::setWebIDEEnabled(bool enabled) {
	if (_webIDEEnabled.exchange(enabled, std::memory_order_relaxed) == enabled) return;
#if BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	invokeInRender([this]() {
#if BX_PLATFORM_ANDROID
		setAndroidAppWebView("/ide/enable", isWebIDEEnabled());
#elif BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
		setIDEWebView(isWebIDEEnabled() ? "attach" : "disable");
#endif
	});
#endif
}

#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
bool Application::isIDEWebViewVisible() const {
	return _ideWebViewVisible.load(std::memory_order_relaxed);
}

void Application::setIDEWebViewVisible(bool visible) {
	_ideWebViewVisible.store(visible, std::memory_order_relaxed);
}
#endif

void Application::setFPSLimited(bool var) {
	_fpsLimited = var;
}

bool Application::isFPSLimited() const noexcept {
	return _fpsLimited;
}

void Application::setWinSize(Size var) {
	if (getPlatform() == "iOS"_slice || getPlatform() == "Android"_slice) {
		Error("changing window size is not available on {}.", getPlatform().toString());
		return;
	}
	AssertIf(var.width <= 0 || var.height <= 0,
		"window size should be larger than zero.");
	invokeInRender([&, var]() {
		SDL_SetWindowFullscreen(_sdlWindow, 0);
		SDL_SetWindowSize(_sdlWindow, s_cast<int>(var.width), s_cast<int>(var.height));
		SDL_SetWindowPosition(_sdlWindow, SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED);
	});
	_fullScreen = false;
	Event::send("AppChange"_slice, "FullScreen"s);
}

Size Application::getWinSize() const noexcept {
	return Size{s_cast<float>(_winWidth), s_cast<float>(_winHeight)};
}

void Application::setWinPosition(const Vec2& var) {
	if (getPlatform() == "iOS"_slice || getPlatform() == "Android"_slice) {
		Error("changing window position is not available on {}.", getPlatform().toString());
		return;
	}
	if (_winPosition == var) {
		return;
	}
	_winPosition = var;
	invokeInRender([&, var]() {
		SDL_SetWindowFullscreen(_sdlWindow, 0);
		int posX = s_cast<int>(var.x);
		int posY = s_cast<int>(var.y);
		if (posX < 0) posX = SDL_WINDOWPOS_CENTERED;
		if (posY < 0) posY = SDL_WINDOWPOS_CENTERED;
		SDL_SetWindowPosition(_sdlWindow, posX, posY);
	});
	Event::send("AppChange"_slice, "Position"s);
}

const Vec2& Application::getWinPosition() const noexcept {
	return _winPosition;
}

uint32_t Application::getFrame() const noexcept {
	return _frame;
}

SDL_Window* Application::getSDLWindow() const noexcept {
	return _sdlWindow;
}

bool Application::isRenderRunning() const noexcept {
	return _renderRunning;
}

bool Application::isLogicRunning() const noexcept {
	return _logicRunning;
}

void Application::setFullScreen(bool var) {
	if (getPlatform() == "iOS"_slice || getPlatform() == "Android"_slice) {
		Error("changing window full screen mode is not available on {}.", getPlatform().toString());
		return;
	}
	if (_fullScreen == var) {
		return;
	}
	_fullScreen = var;
	invokeInRender([&, var]() {
		SDL_SetWindowFullscreen(_sdlWindow, var);
	});
	Event::send("AppChange"_slice, "FullScreen"s);
}

bool Application::isFullScreen() const noexcept {
	return _fullScreen;
}

void Application::setAlwaysOnTop(bool var) {
	if (getPlatform() == "iOS"_slice || getPlatform() == "Android"_slice) {
		Error("changing window always-on-top mode is not available on {}.", getPlatform().toString());
		return;
	}
	if (_alwaysOnTop == var) {
		return;
	}
	_alwaysOnTop = var;
	invokeInRender([&, var]() {
		SDL_SetWindowAlwaysOnTop(_sdlWindow, var);
	});
	Event::send("AppChange"_slice, "AlwaysOnTop"s);
}

bool Application::isAlwaysOnTop() const noexcept {
	return _alwaysOnTop;
}

void Application::setDevMode(bool var) {
	_devMode = var;
}

bool Application::isDevMode() const noexcept {
	return _devMode;
}

#if !BX_PLATFORM_OSX && !BX_PLATFORM_IOS
std::string Application::getExecutablePath() const {
#if BX_PLATFORM_WINDOWS
	std::wstring path(32768, L'\0');
	const DWORD length = GetModuleFileNameW(nullptr, path.data(), static_cast<DWORD>(path.size()));
	if (length == 0 || length >= path.size()) return {};
	return CodeCvt::utf16to8(std::u16string(r_cast<const char16_t*>(path.data()), length));
#elif BX_PLATFORM_ANDROID
	char path[2048] = {};
	const ssize_t length = readlink("/proc/self/exe", path, sizeof(path));
	return length > 0 && length < s_cast<ssize_t>(sizeof(path))
		? std::string(path, s_cast<size_t>(length)) : std::string();
#else
	return bx::FilePath(bx::Dir::Executable).getCPtr();
#endif
}
#endif // !BX_PLATFORM_OSX && !BX_PLATFORM_IOS

// This function runs in main (render) thread, and do render work
int Application::run(MainFunc mainFunc) {
	_mainFunc = mainFunc;
	Application::setSeed(s_cast<uint32_t>(std::time(nullptr)));

#if BX_PLATFORM_OSX
	// SDL suppresses Cocoa button events when GCMouse is registered. Trackpads
	// and remote input can deliver clicks only through Cocoa in that state.
	SDL_SetHint(SDL_HINT_MAC_USE_GCMOUSE, "0");
#endif
#if BX_PLATFORM_EMSCRIPTEN
	// Gamepad support is optional in embedded WebViews. Initialize SDL first
	// so a missing or blocked Gamepad API cannot prevent video startup.
	const uint32_t initFlags = 0;
#elif BX_PLATFORM_ANDROID
	const uint32_t initFlags = SDL_INIT_GAMEPAD | SDL_INIT_VIDEO;
#else
	const uint32_t initFlags = SDL_INIT_GAMEPAD;
#endif
	if (!SDL_Init(initFlags)) {
#if BX_PLATFORM_EMSCRIPTEN
		setWebRuntimeState("faulted", SDL_GetError());
#endif
		Error("SDL failed to initialize! {}", SDL_GetError());
		return 1;
	}
#if BX_PLATFORM_EMSCRIPTEN
	if (!SDL_InitSubSystem(SDL_INIT_GAMEPAD)) {
		MAIN_THREAD_EM_ASM({ console.warn('[DoraWeb] Gamepad unavailable; continuing without controllers:', UTF8ToString($0)); }, SDL_GetError());
		SDL_ClearError();
	}
#endif

#if (BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
	// Replace SDL's cooperative signal handlers after SDL installs them.
	if (!ShutdownWatchdog::start(Dora::DB::stopForShutdown)) {
		Error("Failed to install shutdown signal handlers");
		SDL_Quit();
		return 1;
	}
#endif

	SharedController.initInRender();

	SDL_SetHint(SDL_HINT_MOUSE_TOUCH_EVENTS, "1");
	SDL_SetHint(SDL_HINT_ORIENTATIONS, "LandscapeLeft LandscapeRight Portrait PortraitUpsideDown");

	Uint64 windowFlags = SDL_WINDOW_HIGH_PIXEL_DENSITY | SDL_WINDOW_INPUT_FOCUS | SDL_WINDOW_RESIZABLE;
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	windowFlags |= SDL_WINDOW_HIDDEN;
#ifdef DORA_MACOS_GL
	if (!SDL_InitSubSystem(SDL_INIT_VIDEO)) {
		Error("SDL failed to initialize video! {}", SDL_GetError());
		return 1;
	}
	windowFlags |= SDL_WINDOW_OPENGL;
	SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE);
	SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 4);
	SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 1);
	SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 24);
	SDL_GL_SetAttribute(SDL_GL_STENCIL_SIZE, 8);
	SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);
#endif
#if BX_PLATFORM_LINUX
	// SDL_CreateWindow initializes video lazily, but KMSDRM GL attributes
	// must be set before that window (and its EGL surface) is created.
	if (!SDL_InitSubSystem(SDL_INIT_VIDEO)) {
		Error("SDL failed to initialize video! {}", SDL_GetError());
		return 1;
	}
	const char* videoDriver = SDL_GetCurrentVideoDriver();
	// SDL3 registers "kmsdrm" in lowercase. Match SDL's case-insensitive driver selection.
	const bool useKmsdrmGL = videoDriver && SDL_strcasecmp(videoDriver, "kmsdrm") == 0;
	if (useKmsdrmGL) {
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 2);
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 0);
		SDL_GL_SetAttribute(SDL_GL_RED_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_GREEN_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_BLUE_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_ALPHA_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 24);
		// ClipNode needs stencil storage in the SDL-owned default framebuffer.
		SDL_GL_SetAttribute(SDL_GL_STENCIL_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);
		windowFlags |= SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN | SDL_WINDOW_BORDERLESS;
		_fullScreen = true;
	}
#endif // BX_PLATFORM_LINUX
	if (_alwaysOnTop) {
		windowFlags |= SDL_WINDOW_ALWAYS_ON_TOP;
	}
#elif BX_PLATFORM_IOS || BX_PLATFORM_ANDROID
	windowFlags |= SDL_WINDOW_FULLSCREEN | SDL_WINDOW_BORDERLESS;
	_fullScreen = true;
#if BX_PLATFORM_ANDROID
	// An app-specific opt-in keeps GLES as the default on untested drivers.
	const char* storage = SDL_GetAndroidExternalStoragePath();
	if (sizeof(void*) == 8 && storage && SDL_GetPathInfo((std::string(storage) + "/use-vulkan").c_str(), nullptr)) {
		windowFlags |= SDL_WINDOW_VULKAN;
	} else {
		// SDL synchronizes surfaceDestroyed with the render thread only for
		// OpenGL windows. Let it detach and restore EGL around Android pauses.
		windowFlags |= SDL_WINDOW_OPENGL;
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
		SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 0);
		SDL_GL_SetAttribute(SDL_GL_RED_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_GREEN_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_BLUE_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_ALPHA_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 16);
		SDL_GL_SetAttribute(SDL_GL_STENCIL_SIZE, 8);
		SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);
	}
#endif
#endif // BX_PLATFORM

	_sdlWindow = SDL_CreateWindow("Dora SSR", _winWidth, _winHeight, windowFlags);
	if (_sdlWindow) SDL_SetWindowPosition(_sdlWindow, SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED);
	if (!_sdlWindow) {
#if BX_PLATFORM_EMSCRIPTEN
		setWebRuntimeState("faulted", SDL_GetError());
#endif
		Error("SDL failed to create window! {}", SDL_GetError());
		return 1;
	}

#if !BX_PLATFORM_EMSCRIPTEN
	initDeviceIO();
#endif
	updateInputEnvironment();
	// The bundled SDL 3.5 snapshot includes the 3.6 form factor API.
	// Emscripten uses its own SDL port, which may predate it.
#if SDL_VERSION_ATLEAST(3, 6, 0) || (!BX_PLATFORM_EMSCRIPTEN && SDL_VERSION_ATLEAST(3, 5, 0))
	switch (SDL_GetDeviceFormFactor()) {
		case SDL_FORMFACTOR_DESKTOP: _formFactor = "desktop"_slice; break;
		case SDL_FORMFACTOR_LAPTOP: _formFactor = "laptop"_slice; break;
		case SDL_FORMFACTOR_PHONE: _formFactor = "phone"_slice; break;
		case SDL_FORMFACTOR_TABLET: _formFactor = "tablet"_slice; break;
		case SDL_FORMFACTOR_CONSOLE: _formFactor = "console"_slice; break;
		case SDL_FORMFACTOR_HANDHELD: _formFactor = "handheld"_slice; break;
		case SDL_FORMFACTOR_WATCH: _formFactor = "watch"_slice; break;
		case SDL_FORMFACTOR_TV: _formFactor = "tv"_slice; break;
		case SDL_FORMFACTOR_HEADSET: _formFactor = "headset"_slice; break;
		case SDL_FORMFACTOR_CAR: _formFactor = "car"_slice; break;
		default: _formFactor = "unknown"_slice; break;
	}
#endif

	// SDL starts text input during video initialization. Focused input controls
	// enable it through their existing IME handlers.
	SDL_StopTextInput(_sdlWindow);

#if BX_PLATFORM_WINDOWS
	// Windows uses physical pixels for SDL window sizes, including App.winSize.
	// Only the initial size comes from Dora's logical visual dimensions.
	const float scale = windowContentScale(_sdlWindow);
	int width = s_cast<int>(std::lround(_visualWidth * scale));
	int height = s_cast<int>(std::lround(_visualHeight * scale));
	SDL_Rect rect;
	if (SDL_GetDisplayBounds(SDL_GetDisplayForWindow(_sdlWindow), &rect)) {
		width = std::min(width, rect.w);
		height = std::min(height, rect.h);
	}
	if (width != _winWidth || height != _winHeight) {
		SDL_SetWindowSize(_sdlWindow, width, height);
		SDL_SetWindowPosition(_sdlWindow, SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED);
	}
#elif BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	const SDL_DisplayID displayID = SDL_GetDisplayForWindow(_sdlWindow);
	SDL_Rect rect;
	if (SDL_GetDisplayBounds(displayID, &rect) && (_winWidth > rect.w || _winHeight > rect.h)) {
		_winWidth = rect.w;
		_winHeight = rect.h;
		SDL_SetWindowSize(_sdlWindow, _winWidth, _winHeight);
	}
#endif // BX_PLATFORM

#if BX_PLATFORM_ANDROID || defined(DORA_MACOS_GL)
	if (windowFlags & SDL_WINDOW_OPENGL) {
		_sdlGLContext = SDL_GL_CreateContext(_sdlWindow);
		if (!_sdlGLContext) {
			Error("SDL failed to create GL context! {}", SDL_GetError());
			SDL_DestroyWindow(_sdlWindow);
			SDL_Quit();
			return 1;
		}
	}
#endif
	Application::setupSdlWindow();

#if BX_PLATFORM_EMSCRIPTEN
	_logicThreadID = std::this_thread::get_id();
	if (!SharedBGFX.init(_platformData)) {
		Web::stopTaskQueue();
		setWebRuntimeState("faulted", "Failed to initialize the Web renderer");
		Error("bgfx failed to initialize!");
		SDL_DestroyWindow(_sdlWindow);
		_sdlWindow = nullptr;
		SDL_Quit();
		return 1;
	}

	// The html5 callback API proxies registration to the page, which cannot
	// observe context loss on the transferred OffscreenCanvas. Listen on the
	// actual canvas here and consume the flag on its owning logic thread.
	EM_ASM({
		Module['canvas'].addEventListener('webglcontextlost', () => {
			Module['doraWebContextLost'] = true;
		}, {once: true});
	});
	SharedPoolManager.push();
	if (!SharedDirector.init() || (_mainFunc && !_mainFunc())) {
		// Drop queued captures with both the startup pool and GPU still alive.
		Web::stopTaskQueue();
		SharedPoolManager.pop();
		setWebRuntimeState("faulted", "Failed to initialize the Web runtime");
		Error("Failed to initialize the Web runtime");
		Life::destroy("BGFXDora"_slice);
		SDL_DestroyWindow(_sdlWindow);
		_sdlWindow = nullptr;
		SDL_Quit();
		return 1;
	}
	SharedView.finishFrame();
	_frame = bgfx::frame();
	setWebRuntimeState("running");
	makeTimeNow();
	_startTime = _lastTime;
	SharedPoolManager.pop();
	emscripten_set_main_loop_arg(Application::emscriptenMainLoop, this, 0, true);
	return 0;
#else

	// call this function here to disable default render threads creation of bgfx
	bgfx::renderFrame();

#if BX_PLATFORM_ANDROID
	auto* currentWindow = static_cast<ANativeWindow*>(_platformData.nwh);
	bool lostSurface = false;
#endif
	// start running logic thread
	_logicThread.init(Application::mainLogic, this);

	SDL_Event event;
#if BX_PLATFORM_LINUX
	bool reportedSwapFailure = false;
#endif
#if (BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
	bool signalQuitPosted = false;
#endif
	while (_renderRunning) {
#if (BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
		if (!signalQuitPosted && ShutdownWatchdog::isRequested()) {
			SDL_Event quitEvent{};
			quitEvent.type = SDL_EVENT_QUIT;
			signalQuitPosted = SDL_PushEvent(&quitEvent) > 0;
		}
#endif
#if (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
		std::string projectLink;
		if (guiInstance && guiInstance->takeActivationRequest(projectLink)) {
			if (!projectLink.empty()) queueOpenProjectLink(projectLink);
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX
			activateGuiWindow(_sdlWindow);
#else
			if (!projectLink.empty()) {
				// Raising an iconic X11 window does not restore it. Only project
				// links restore the GUI; ordinary duplicate launches keep their policy.
				if (SDL_GetWindowFlags(_sdlWindow) & SDL_WINDOW_MINIMIZED) SDL_RestoreWindow(_sdlWindow);
				SDL_RaiseWindow(_sdlWindow);
			}
#endif
		}
#endif
		// do render staff and swap buffers
		bool frameReady = true;
#if BX_PLATFORM_OSX
		// Let Cocoa own the idle wait while the IDE is visible. Waiting on
		// bgfx's semaphore cannot be interrupted by WebKit or native input.
		frameReady = bgfx::renderFrame(isIDEWebViewVisible() ? 0 : -1) == bgfx::RenderFrame::Render;
#elif BX_PLATFORM_WINDOWS
		// Browser input must not wait for the logic thread to submit a frame.
		frameReady = bgfx::renderFrame(isIDEWebViewVisible() ? 1 : -1) == bgfx::RenderFrame::Render;
#elif BX_PLATFORM_ANDROID
		// SDL detaches EGL before returning the background events. Keep pumping
		// events while detached, even with a frame queued on the logic thread.
		if (_sdlGLContext) {
			frameReady = SDL_GL_GetCurrentContext() && bgfx::renderFrame(16) == bgfx::RenderFrame::Render;
		} else if (auto* next = acquireAndroidWindow(_sdlWindow)) {
			if (lostSurface || next != currentWindow) doraVkWindow(next);
			if (currentWindow) ANativeWindow_release(currentWindow);
			currentWindow = next;
			lostSurface = false;
			frameReady = bgfx::renderFrame(16) == bgfx::RenderFrame::Render;
		} else {
			lostSurface = true;
			SDL_Delay(8);
		}
#else
		bgfx::renderFrame();
#endif
		if (_sdlGLContext && frameReady) {
#if BX_PLATFORM_LINUX
			// A valid GL context and a readable back buffer do not guarantee
			// that the KMS display accepted the frame. Avoid a log per retry.
			if (!SDL_GL_SwapWindow(_sdlWindow) && !reportedSwapFailure) {
				Warn("SDL failed to present a frame: {}", SDL_GetError());
				reportedSwapFailure = true;
			}
#else
			SDL_GL_SwapWindow(_sdlWindow);
#endif
		}

		// handle SDL event in this main thread only
		while (SDL_PollEvent(&event)) {
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
			if (isIDEWebViewVisible() && (event.type == SDL_EVENT_KEY_DOWN || event.type == SDL_EVENT_KEY_UP || event.type == SDL_EVENT_TEXT_INPUT || event.type == SDL_EVENT_TEXT_EDITING || event.type == SDL_EVENT_MOUSE_MOTION || event.type == SDL_EVENT_MOUSE_BUTTON_DOWN || event.type == SDL_EVENT_MOUSE_BUTTON_UP || event.type == SDL_EVENT_MOUSE_WHEEL)) continue;
#endif
			if (event.type == SDL_EVENT_SYSTEM_THEME_CHANGED || event.type == SDL_EVENT_KEYBOARD_ADDED
				|| event.type == SDL_EVENT_KEYBOARD_REMOVED || event.type == SDL_EVENT_MOUSE_ADDED
				|| event.type == SDL_EVENT_MOUSE_REMOVED) updateInputEnvironment();
			bool suppressKeyboardEvent = false;
			switch (event.type) {
				case SDL_EVENT_DROP_FILE: {
					const char* droppedFile = event.drop.data;
					if (droppedFile) {
						const std::string_view value(droppedFile);
						if (value.compare(0, 9, "dora-ssr:") == 0) queueOpenProjectLink(value);
						else
							queueReceivedFile(droppedFile);
					}
					continue;
				}

				case SDL_EVENT_QUIT:
					if (Singleton<DB>::isInitialized()) {
						SharedDB.stop();
					}
#if defined(NDEBUG) && !defined(DORA_AS_LIB) && !defined(DORA_GODOT_NODE_TEST)
					// Godot owns GPU work and audio callbacks beyond the node lifetime.
					// Drain normal shutdown once used; ordinary Dora keeps fast exit.
					if (!GodotNode::requiresRuntimeShutdown()) std::_Exit(EXIT_SUCCESS);
					_renderRunning = false;
#else
					_renderRunning = false;
#endif
					break;
#if BX_PLATFORM_ANDROID
				case SDL_EVENT_SCREEN_KEYBOARD_HIDDEN:
					// Back stops SDL text input. Release Dora's focus too so a tap
					// can reopen it. Home hides the IME but keeps the session active.
					if (!SDL_TextInputActive(_sdlWindow)) {
						invokeInLogic([] { SharedKeyboard.detachIME(); });
					}
					break;
#endif
				case SDL_EVENT_WINDOW_RESIZED:
				case SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED:
				case SDL_EVENT_WINDOW_DISPLAY_CHANGED:
				case SDL_EVENT_WINDOW_DISPLAY_SCALE_CHANGED:
					updateWindowSize();
					break;
				case SDL_EVENT_WINDOW_MOVED:
					_winPosition = Vec2{s_cast<float>(event.window.data1), s_cast<float>(event.window.data2)};
					break;
				case SDL_EVENT_KEY_DOWN:
				case SDL_EVENT_KEY_UP:
					SharedController.handleVirtualGamepadEventInRender(event);
					suppressKeyboardEvent = SharedController.isVirtualGamepadEnabled();
					break;
				case SDL_EVENT_TEXT_INPUT:
				case SDL_EVENT_TEXT_EDITING:
#if BX_PLATFORM_ANDROID
					// UIKit already reports the preedit selection in Unicode code points.
					if (event.type == SDL_EVENT_TEXT_EDITING) {
						event.edit.start = CodeCvt::utf8_count_characters(event.edit.text);
					}
#endif // BX_PLATFORM_ANDROID
					suppressKeyboardEvent = SharedController.isVirtualGamepadEnabled();
					break;
				case SDL_EVENT_GAMEPAD_ADDED:
				case SDL_EVENT_GAMEPAD_REMOVED:
				case SDL_EVENT_GAMEPAD_AXIS_MOTION:
				case SDL_EVENT_GAMEPAD_BUTTON_DOWN:
				case SDL_EVENT_GAMEPAD_BUTTON_UP: {
					bool updateControllerState = false;
					if (Singleton<ImGuiDora>::isInitialized() && SharedImGui.shouldCaptureControllerEvent(event, &updateControllerState)) {
						if (updateControllerState) {
							SharedController.handleEventInRender(event, false);
						}
					} else {
						SharedController.handleEventInRender(event);
					}
					// Queue the shell shortcut after ordinary dispatch so an exit
					// cannot send this same button to the newly restored screen.
					SharedController.handleShortcutsInRender(event);
					break;
				}
				default:
					break;
			}
			if (!suppressKeyboardEvent) {
				_logicEvent.post("SDLEvent"_slice, makeLogicSDLEvent(event));
			}
		}

		// poll events from logic thread
		for (Own<QEvent> event = _renderEvent.poll();
			event != nullptr;
			event = _renderEvent.poll()) {
			switch (Switch::hash(event->getName())) {
				case "Quit"_hash: {
					SDL_Event ev;
					ev.quit.type = SDL_EVENT_QUIT;
					SDL_PushEvent(&ev);
					break;
				}
				case "Invoke"_hash: {
					std::function<void()> func;
					event->get(func);
					func();
					break;
				}
				default:
					break;
			}
		}

#if BX_PLATFORM_OSX
		// WebKit still needs run-loop turns to finish disconnecting after Close.
		pumpIDEWebViewEvents();
#elif BX_PLATFORM_WINDOWS
		if (isIDEWebViewVisible()) pumpIDEWebViewEvents();
#endif
	}

	// wait for render process to stop
	while (bgfx::RenderFrame::NoContext != bgfx::renderFrame());
	_logicThread.shutdown();
#if BX_PLATFORM_ANDROID
	if (currentWindow) ANativeWindow_release(currentWindow);
#endif
	GodotNode::shutdownRuntime();

#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	closeIDEWebView();
	closeCompilerWebView();
#endif
	if (_sdlGLContext) {
		SDL_GL_DestroyContext((SDL_GLContext)_sdlGLContext);
		_sdlGLContext = nullptr;
	}
	SDL_DestroyWindow(_sdlWindow);
	SDL_Quit();

	return _logicThread.getExitCode();
#endif
}

void Application::updateDeltaTime() {
	double currentTime = getCurrentTime();
	_deltaTime = currentTime - _lastTime;
	// in case of system timer api error
	if (_deltaTime <= 0) {
		_deltaTime = 1.0 / (_targetFPS ? _targetFPS : 60);
		_lastTime = currentTime;
	}
}

#if BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
void Application::updateWindowSize() {
#if BX_PLATFORM_EMSCRIPTEN
	SDL_GetWindowSizeInPixels(_sdlWindow, &_bufferWidth, &_bufferHeight);
	SDL_GetWindowSize(_sdlWindow, &_winWidth, &_winHeight);
	_visualWidth = _winWidth;
	_visualHeight = _winHeight;
	EmscriptenFullscreenChangeEvent fullscreenStatus{};
	if (emscripten_get_fullscreen_status(&fullscreenStatus) == EMSCRIPTEN_RESULT_SUCCESS) {
		_fullScreen = fullscreenStatus.isFullscreen;
	}
	_maxFPS = 60;
#else
	SDL_GetWindowSizeInPixels(_sdlWindow, &_bufferWidth, &_bufferHeight);
#endif
	SDL_GetWindowSize(_sdlWindow, &_winWidth, &_winHeight);
	const SDL_DisplayMode* displayMode = SDL_GetCurrentDisplayMode(SDL_GetDisplayForWindow(_sdlWindow));
	if (displayMode && displayMode->refresh_rate > 0) {
		_maxFPS = s_cast<uint32_t>(std::max(1L, std::lround(displayMode->refresh_rate)));
	}
#if BX_PLATFORM_WINDOWS
	const float scale = windowContentScale(_sdlWindow);
	_visualWidth = s_cast<int>(std::max(1L, std::lround(_winWidth / scale)));
	_visualHeight = s_cast<int>(std::max(1L, std::lround(_winHeight / scale)));
#elif BX_PLATFORM_ANDROID
	_visualWidth = s_cast<int>(_winWidth / g_androidScreenDensity);
	_visualHeight = s_cast<int>(_winHeight / g_androidScreenDensity);
#else
	_visualWidth = _winWidth;
	_visualHeight = _winHeight;
#endif
}
#endif // BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

#if BX_PLATFORM_ANDROID
const std::string& Application::getAPKPath() const noexcept {
	return g_androidAPKPath;
}
#endif // BX_PLATFORM_ANDROID

double Application::getElapsedTime() const noexcept {
	double currentTime = getCurrentTime();
	return std::max(currentTime - _lastTime, 0.0);
}

double Application::getCurrentTime() const noexcept {
	return bx::getHPCounter() / _frequency;
}

double Application::getRunningTime() const noexcept {
	return getCurrentTime() - _startTime;
}

double Application::getLastTime() const noexcept {
	return _lastTime;
}

double Application::getDeltaTime() const noexcept {
	return _deltaTime;
}

double Application::getCPUTime() const noexcept {
	return _cpuTime;
}

double Application::getGPUTime() const noexcept {
	const bgfx::Stats* stats = bgfx::getStats();
	if (stats->gpuTimeEnd < stats->gpuTimeBegin) {
		return 0;
	}
	return s_cast<double>(stats->gpuTimeEnd - stats->gpuTimeBegin) / s_cast<double>(stats->gpuTimerFreq);
}

double Application::getLogicTime() const noexcept {
	return _logicTime;
}

double Application::getRenderTime() const noexcept {
	return _renderTime;
}

double Application::getTotalTime() const noexcept {
	return _totalTime;
}

void Application::makeTimeNow() {
	_totalTime += _deltaTime;
	_lastTime = getCurrentTime();
}

void Application::shutdown() {
	if (_devMode) {
		Event::send("AppEvent"sv, "Shutdown"s);
		return;
	}
	switch (Switch::hash(getPlatform())) {
		case "Windows"_hash:
		case "macOS"_hash:
		case "Linux"_hash:
			_renderEvent.post("Quit"_slice);
			break;
	#if BX_PLATFORM_EMSCRIPTEN
		case "Web"_hash:
			setWebRuntimeState("stopping");
			_renderEvent.post("Quit"_slice);
			break;
	#endif
	}
}

void Application::invokeInRender(const std::function<void()>& func) {
	_renderEvent.post("Invoke"_slice, func);
}

void Application::invokeInLogic(const std::function<void()>& func) {
	_logicEvent.post("Invoke"_slice, func);
#if !BX_PLATFORM_EMSCRIPTEN
	{
		std::lock_guard<std::mutex> guard(ideIdleMutex);
		lastLogicRequest = std::chrono::steady_clock::now();
	}
	ideIdleWake.notify_one();
#endif
}

#if BX_PLATFORM_EMSCRIPTEN
uint32_t Application::setWebSuspended(bool value) {
	if (_webContextLost && !value) return _frame;
	if (_webSuspended == value) return _frame;
	_webSuspended = value;
	// Do not deliver the time spent in a background tab as one oversized frame.
	_lastTime = getCurrentTime();
	_deltaTime = 1.0 / _targetFPS;
	return _frame;
}

void Application::emscriptenMainLoop(void* userData) {
	auto* app = static_cast<Application*>(userData);
	try {
		if (!app->_webContextLost && EM_ASM_INT({ return !!Module['doraWebContextLost']; })) {
			app->_webContextLost = true;
			app->setWebSuspended(true);
			setWebRuntimeState("faulted", "WebGL context lost; restart the runtime");
		}
		app->runEmscriptenFrame();
	} catch (const std::exception& e) {
		LogError(e.what());
		setWebRuntimeState("faulted", e.what());
		app->_logicRunning = false;
		app->_renderRunning = false;
	}
}

void Application::runEmscriptenFrame() {
	const auto started = getElapsedTime();
	SharedPoolManager.push();
	DEFER(SharedPoolManager.pop());

	SDL_Event event;
	while (SDL_PollEvent(&event)) {
		if (event.type == SDL_EVENT_SYSTEM_THEME_CHANGED || event.type == SDL_EVENT_KEYBOARD_ADDED
			|| event.type == SDL_EVENT_KEYBOARD_REMOVED || event.type == SDL_EVENT_MOUSE_ADDED
			|| event.type == SDL_EVENT_MOUSE_REMOVED) updateInputEnvironment();
		bool suppressKeyboardEvent = false;
		switch (event.type) {
			case SDL_EVENT_QUIT:
				if (Singleton<DB>::isInitialized()) SharedDB.stop();
				_renderRunning = false;
				break;
			case SDL_EVENT_WINDOW_RESIZED:
			case SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED:
				updateWindowSize();
				break;
			case SDL_EVENT_WINDOW_MOVED:
				_winPosition = Vec2{s_cast<float>(event.window.data1), s_cast<float>(event.window.data2)};
				break;
			case SDL_EVENT_WINDOW_FOCUS_LOST:
				SharedController.releaseAllInRender();
				break;
			case SDL_EVENT_KEY_DOWN:
			case SDL_EVENT_KEY_UP:
				SharedController.handleVirtualGamepadEventInRender(event);
				suppressKeyboardEvent = SharedController.isVirtualGamepadEnabled();
				break;
			case SDL_EVENT_TEXT_INPUT:
			case SDL_EVENT_TEXT_EDITING:
				suppressKeyboardEvent = SharedController.isVirtualGamepadEnabled();
				break;
			case SDL_EVENT_GAMEPAD_ADDED:
			case SDL_EVENT_GAMEPAD_REMOVED:
			case SDL_EVENT_GAMEPAD_AXIS_MOTION:
			case SDL_EVENT_GAMEPAD_BUTTON_DOWN:
			case SDL_EVENT_GAMEPAD_BUTTON_UP: {
				bool updateControllerState = false;
				if (Singleton<ImGuiDora>::isInitialized()
					&& SharedImGui.shouldCaptureControllerEvent(event, &updateControllerState)) {
					if (updateControllerState) SharedController.handleEventInRender(event, false);
				} else {
					SharedController.handleEventInRender(event);
				}
				SharedController.handleShortcutsInRender(event);
				break;
			}
			default:
				break;
		}
		if (!suppressKeyboardEvent) _logicEvent.post("SDLEvent"_slice, makeLogicSDLEvent(event));
	}
	g_webTextEvents.clear();

	for (Own<QEvent> renderEvent = _renderEvent.poll(); renderEvent; renderEvent = _renderEvent.poll()) {
		switch (Switch::hash(renderEvent->getName())) {
			case "Quit"_hash: {
				SDL_Event quitEvent{};
				quitEvent.quit.type = SDL_EVENT_QUIT;
				SDL_PushEvent(&quitEvent);
				break;
			}
			case "Invoke"_hash: {
				std::function<void()> func;
				renderEvent->get(func);
				func();
				break;
			}
		}
	}

	for (Own<QEvent> logicEvent = _logicEvent.poll(); logicEvent; logicEvent = _logicEvent.poll()) {
		switch (Switch::hash(logicEvent->getName())) {
			case "SDLEvent"_hash: {
				LogicSDLEvent payload;
				logicEvent->get(payload);
				SDL_Event sdlEvent = decodeLogicSDLEvent(payload);
				if (sdlEvent.type == SDL_EVENT_QUIT) {
					_logicRunning = false;
					quitHandler();
				}
				SharedDirector.handleSDLEvent(sdlEvent);
				eventHandler(sdlEvent);
				break;
			}
			case "Invoke"_hash: {
				std::function<void()> func;
				logicEvent->get(func);
				func();
				break;
			}
		}
	}

	if (_logicRunning && _renderRunning && !_webSuspended) {
		SharedDirector.doLogic();
		_logicTime = getElapsedTime() - started;
		SharedDirector.doRender();
		_cpuTime = getElapsedTime() - started;
		_renderTime = _cpuTime - _logicTime;
		SharedView.finishFrame();
		_frame = bgfx::frame();
		updateDeltaTime();
		makeTimeNow();
	}
	if (!_logicRunning || !_renderRunning) {
		Web::stopTaskQueue();
		if (Singleton<BGFXDora>::isInitialized()) Life::destroy("BGFXDora"_slice);
		if (_sdlWindow) {
			SDL_DestroyWindow(_sdlWindow);
			_sdlWindow = nullptr;
		}
		SDL_Quit();
		emscripten_cancel_main_loop();
		setWebRuntimeState("stopped");
	}
}
#endif

int Application::mainLogic(Application* app) {
	app->_logicThreadID = std::this_thread::get_id();

	if (!SharedBGFX.init(app->_platformData)) {
		Error("bgfx failed to initialize!");
		return 1;
	}

	SharedPoolManager.push();
#if !BX_PLATFORM_EMSCRIPTEN
	// App.idled can also be set by a game. Only slow down frames where
	// the launcher explicitly marks its view as stationary.
	bool idlePanel = false;
	Ref<Listener> idlePanelListener{Listener::create("AppWebIDEIdle"s, [&idlePanel](Event*) {
		idlePanel = true;
	})};
#endif
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
	// Operations are requested by Dev Entry, never by generic engine startup.
	Ref<Listener> urlHandlerListener{Listener::create("AppURLHandler"s, [](Event* event) {
		std::string action;
		if (!event->get(action)) return;
		if (action != "query" && action != "register") return;
		const auto state = action == "register" && !registerDoraUrlHandler()
			? "error"s : getDoraUrlHandlerState();
		Event::send("AppURLHandlerState"sv, state);
	})};
#endif
#if BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	app->_appWebViewListener = Listener::create("AppWebView"s, [app](Event* event) {
		std::string path;
		bool visible = false;
		if (event->getArgsCount() == 1) {
			if (!event->get(path) || path != "/ide/hide") return;
		} else if (!event->get(path, visible)) {
			return;
		}
#if BX_PLATFORM_ANDROID
		setAndroidAppWebView(path, visible);
#else
		if (path == "/ide/prepare-game-frames") {
			SharedDirector.prepareIDEGameFrames();
			return;
		}
		app->invokeInRender([app, path, visible]() {
			if (path == "/compiler.html") app->setCompilerWebView(path, visible);
			else if (path.starts_with("/ide/")) app->setIDEWebView(path.substr(5));
		});
#endif
	});
#endif // BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	if (!SharedDirector.init()) {
		Error("Director failed to initialize!");
		return 1;
	}

	if (app->_mainFunc) {
		if (!app->_mainFunc()) {
			Error("Failed to start main!");
			return 1;
		}
	}

	SharedView.finishFrame();
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX
	for (int i = 0; i < 3; i++) {
		app->_frame = bgfx::frame();
	}
	app->invokeInRender([app]() {
		SDL_ShowWindow(app->_sdlWindow);
	});
#else
	app->_frame = bgfx::frame();
#endif

	app->makeTimeNow();
	app->_startTime = app->_lastTime;

	SharedPoolManager.pop();

	while (app->_logicRunning) {
		auto startTime = app->getElapsedTime();
#if !BX_PLATFORM_EMSCRIPTEN
		idlePanel = false;
#endif

		SharedPoolManager.push();

		// poll events from render thread
		for (Own<QEvent> event = app->_logicEvent.poll();
			event != nullptr;
			event = app->_logicEvent.poll()) {
			switch (Switch::hash(event->getName())) {
				case "SDLEvent"_hash: {
					LogicSDLEvent payload;
					event->get(payload);
					SDL_Event sdlEvent = decodeLogicSDLEvent(payload);
					switch (sdlEvent.type) {
						case SDL_EVENT_QUIT: {
							app->_logicRunning = false;
							app->quitHandler();
							// Info("singleton reference tree:\n{}", Life::getRefTree());
							break;
						}
						default:
							break;
					}
#if BX_PLATFORM_ANDROID
					// These events already notify size listeners using the latest insets.
					if (sdlEvent.type == SDL_EVENT_WINDOW_RESIZED || sdlEvent.type == SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED
						|| sdlEvent.type == SDL_EVENT_DID_ENTER_FOREGROUND) {
						g_androidInsetsChanged.store(false);
					}
#endif
					SharedDirector.handleSDLEvent(sdlEvent);
					app->eventHandler(sdlEvent);
					break;
				}
				case "Invoke"_hash: {
					std::function<void()> func;
					event->get(func);
					func();
					break;
				}
				default:
					break;
			}
		}

#if BX_PLATFORM_ANDROID
		// Coalesce UI-thread notifications. A safe-area change needs layout
		// only, with no renderer reset or change to SDL's gesture area.
		if (app->_logicRunning && g_androidInsetsChanged.exchange(false)) {
			Event::send("AppChange"_slice, "Size"s);
		}
#endif
		std::string projectId;
		{
			std::lock_guard<std::mutex> lock(openProjectMutex);
			if (!openProjects.empty()) {
				projectId = std::move(openProjects.front());
				openProjects.pop_front();
			}
		}
		if (!projectId.empty()) Event::send("RepositoryImport"sv, projectId);
		SharedDirector.doLogic();

		app->_logicTime = app->getElapsedTime() - startTime;

		SharedDirector.doRender();
		SharedPoolManager.pop();

		app->_cpuTime = app->getElapsedTime() - startTime;
		app->_renderTime = app->_cpuTime - app->_logicTime;

		// advance to next frame. rendering thread will be kicked to
		// process submitted rendering primitives.
		SharedView.finishFrame();
		app->_frame = bgfx::frame();

		const double targetDeltaTime = app->_targetFPS ? 1.0 / app->_targetFPS : 0.0;
		bool idleForIDE = false;
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
		idleForIDE = app->isIDEWebViewVisible();
#endif
		// Visible native IDEs must also yield when foreground rendering is unlimited.
		if (app->_idled || idleForIDE) {
			app->updateDeltaTime();
			double idleTime = targetDeltaTime - app->getDeltaTime();
			if (idleTime > 0) {
				std::chrono::duration<double> time{idleTime};
				std::this_thread::sleep_for(time);
			}
#if !BX_PLATFORM_EMSCRIPTEN
			constexpr double panelFrameTime = 1.0 / 15;
			if (idlePanel && app->_devMode && targetDeltaTime < panelFrameTime) {
				std::unique_lock<std::mutex> guard(ideIdleMutex);
				const auto now = std::chrono::steady_clock::now();
				const double remaining = panelFrameTime - app->getElapsedTime();
				if (remaining > 0 && now - lastLogicRequest >= std::chrono::seconds(1)) {
					ideIdleWake.wait_for(guard, std::chrono::duration<double>(remaining), [now] { return lastLogicRequest >= now; });
				}
			}
#endif
			app->updateDeltaTime();
		} else if (app->_fpsLimited) {
#if !BX_PLATFORM_EMSCRIPTEN
			// Leave a short tail for scheduler jitter, especially with a
			// coarse system timer. SDL handles oversleep during the longer wait.
			constexpr double spinTail = 0.0005;
			const double remaining = targetDeltaTime - app->getElapsedTime() - spinTail;
			if (remaining > 0.0) {
				SDL_DelayPrecise(s_cast<Uint64>(remaining * SDL_NS_PER_SECOND));
			}
#endif
			do {
				app->updateDeltaTime();
			} while (app->getDeltaTime() < targetDeltaTime);
		} else
			app->updateDeltaTime();
		app->makeTimeNow();
	}

#if BX_PLATFORM_ANDROID || BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	app->_appWebViewListener = nullptr;
#endif
#if !BX_PLATFORM_EMSCRIPTEN
	idlePanelListener = nullptr;
#endif
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
	urlHandlerListener = nullptr;
#endif
#ifdef DORA_AS_LIB
	bgfx::shutdown();
#else // DORA_AS_LIB
	Life::destroy("BGFXDora"_slice);
#endif // DORA_AS_LIB
	return 0;
}

#if !BX_PLATFORM_EMSCRIPTEN
int Application::mainLogic(bx::Thread* thread, void* userData) {
	DORA_UNUSED_PARAM(thread);
	Application* app = r_cast<Application*>(userData);
	try {
		return mainLogic(app);
	} catch (const std::exception& e) {
		LogError(e.what());
		if (Singleton<DB>::isInitialized()) {
			SharedDB.stop();
		}
		std::abort();
	}
}
#endif

void Application::updateInputEnvironment() {
	// SDL requires the video thread for these queries. Scripts read the snapshot.
	_hasKeyboard = SDL_HasKeyboard();
	_hasMouse = SDL_HasMouse();
	_systemTheme = SDL_GetSystemTheme();
}

const Slice Application::getSystemTheme() const noexcept {
	switch (_systemTheme.load()) {
		case SDL_SYSTEM_THEME_LIGHT: return "light"_slice;
		case SDL_SYSTEM_THEME_DARK: return "dark"_slice;
		default: return "unknown"_slice;
	}
}

const Slice Application::getDeviceFormFactor() const noexcept {
	return _formFactor;
}

const Slice Application::getPlatform() const noexcept {
#if defined(DORA_EMSCRIPTEN) || BX_PLATFORM_EMSCRIPTEN
	return "Web"_slice;
#elif BX_PLATFORM_WINDOWS
	return "Windows"_slice;
#elif BX_PLATFORM_ANDROID
	return "Android"_slice;
#elif BX_PLATFORM_OSX
	return "macOS"_slice;
#elif BX_PLATFORM_IOS
	return "iOS"_slice;
#elif BX_PLATFORM_LINUX
	return "Linux"_slice;
#else
	return "Unsupported"_slice;
#endif
}

const Slice Application::getVersion() const noexcept {
	static std::string versionStr = DORA_VERSION.toString() + '.' + DORA_REVISION;
	return versionStr;
}

bool Application::isDebugging() const noexcept {
#ifdef NDEBUG
	return false;
#else
	return true;
#endif
}

std::thread::id Application::getLogicThread() const noexcept {
	return _logicThreadID;
}

#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
void Application::setupSdlWindow() {
#if BX_PLATFORM_EMSCRIPTEN
	_platformData.nwh = const_cast<char*>("#canvas");
	updateWindowSize();
#else
#if BX_PLATFORM_OSX
	_platformData.nwh = SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_COCOA_WINDOW_POINTER, nullptr);
#elif BX_PLATFORM_WINDOWS
	_platformData.nwh = SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WIN32_HWND_POINTER, nullptr);
#elif BX_PLATFORM_ANDROID
	_platformData.context = _sdlGLContext;
	if (!_sdlGLContext) {
		_platformData.nwh = acquireAndroidWindow(_sdlWindow);
	}
#elif BX_PLATFORM_LINUX
	if ((SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WAYLAND_SURFACE_POINTER, nullptr) != nullptr)) {
		// A hidden Wayland surface has no frame callbacks. Map/configure it
		// before bgfx's startup frames can call eglSwapBuffers; showing it
		// after those frames would deadlock the render and logic threads.
		SDL_ShowWindow(_sdlWindow);
		SDL_PumpEvents();
		_platformData.ndt = SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WAYLAND_DISPLAY_POINTER, nullptr);
		_platformData.nwh = SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WAYLAND_SURFACE_POINTER, nullptr);
		_platformData.type = bgfx::NativeWindowHandleType::Wayland;
	} else if ((SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_KMSDRM_GBM_DEVICE_POINTER, nullptr) != nullptr)) {
		_sdlGLContext = SDL_GL_CreateContext(_sdlWindow);
		if (!_sdlGLContext) {
			Error("SDL failed to create KMSDRM GL context! {}", SDL_GetError());
			return;
		}
		if (!SDL_GL_MakeCurrent(_sdlWindow, (SDL_GLContext)_sdlGLContext)) {
			Error("SDL failed to make KMSDRM GL context current! {}", SDL_GetError());
			return;
		}
		_platformData.context = _sdlGLContext;
		int stencilBits = 0;
		if (!SDL_GL_GetAttribute(SDL_GL_STENCIL_SIZE, &stencilBits)) {
			Warn("SDL failed to query KMSDRM stencil buffer! {}", SDL_GetError());
		} else {
			Println("KMSDRM stencil buffer: {} bits", stencilBits);
			if (stencilBits < 8) {
				Warn("KMSDRM framebuffer has fewer than 8 stencil bits; ClipNode clipping may fail.");
			}
		}
		_platformData.type = bgfx::NativeWindowHandleType::Default;
	} else {
		_platformData.ndt = SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_X11_DISPLAY_POINTER, nullptr);
		_platformData.nwh = r_cast<void*>((unsigned long)SDL_GetNumberProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_X11_WINDOW_NUMBER, 0));
		_platformData.type = bgfx::NativeWindowHandleType::Default;
	}
#endif // BX_PLATFORM
	updateWindowSize();
#endif
}
#endif // BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

void Application::openURL(String url) {
	invokeInRender([url = url.toString()]() {
		if (!SDL_OpenURL(url.c_str())) {
			Error("failed to open url due to: {}", SDL_GetError());
		}
	});
}

void Application::setClipboardText(String text) {
	auto value = text.toString();
	invokeInRender([value = std::move(value)]() {
		if (!SDL_SetClipboardText(value.c_str())) {
			Error("failed to set clipboard text due to: {}", SDL_GetError());
		}
	});
}

std::string Application::getClipboardText() const {
	char* value = SDL_GetClipboardText();
	if (!value) {
		return {};
	}
	std::string result{value};
	SDL_free(value);
	return result;
}

#if BX_PLATFORM_ANDROID
Rect Application::getSafeArea() {
	std::lock_guard<std::mutex> lock(g_androidInsetsMutex);
	const auto& insets = g_androidInsets;
	float density = g_androidScreenDensity > 0.0f ? g_androidScreenDensity : 1.0f;
	float left = std::max(insets[0] / density, 0.0f);
	float top = std::max(insets[1] / density, 0.0f);
	float right = std::max(insets[2] / density, 0.0f);
	float bottom = std::max(insets[3] / density, 0.0f);
	return Rect{left, bottom,
		std::max(s_cast<float>(_visualWidth) - left - right, 0.0f),
		std::max(s_cast<float>(_visualHeight) - top - bottom, 0.0f)};
}

bool Application::isReducedMotion() const noexcept {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	jobject activity = static_cast<jobject>(SDL_GetAndroidActivity());
	if (!env || !activity) return false;
	jclass clazz = env->GetObjectClass(activity);
	jmethodID method = clazz ? env->GetMethodID(clazz, "isReducedMotion", "()Z") : nullptr;
	bool reduced = method && env->CallBooleanMethod(activity, method) == JNI_TRUE;
	if (env->ExceptionCheck()) {
		env->ExceptionClear();
		reduced = false;
	}
	if (clazz) env->DeleteLocalRef(clazz);
	env->DeleteLocalRef(activity);
	return reduced;
}

void Application::vibrate(double seconds) {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	jobject activity = static_cast<jobject>(SDL_GetAndroidActivity());
	if (!env || !activity) return;
	jclass clazz = env->GetObjectClass(activity);
	jmethodID method = clazz ? env->GetMethodID(clazz, "vibrate", "(D)V") : nullptr;
	if (method) {
		env->CallVoidMethod(activity, method, static_cast<jdouble>(seconds));
	}
	if (env->ExceptionCheck()) {
		env->ExceptionClear();
		Error("failed to invoke Android device vibration");
	}
	if (clazz) env->DeleteLocalRef(clazz);
	env->DeleteLocalRef(activity);
}

bool Application::hasBackgroundMusic() const {
	JNIEnv* env = static_cast<JNIEnv*>(SDL_GetAndroidJNIEnv());
	jobject activity = static_cast<jobject>(SDL_GetAndroidActivity());
	if (!env || !activity) return false;
	jclass clazz = env->GetObjectClass(activity);
	jmethodID method = clazz ? env->GetMethodID(clazz, "hasBackgroundMusic", "()Z") : nullptr;
	bool active = method && env->CallBooleanMethod(activity, method) == JNI_TRUE;
	if (env->ExceptionCheck()) {
		env->ExceptionClear();
		Error("failed to query Android background music state");
		active = false;
	}
	if (clazz) env->DeleteLocalRef(clazz);
	env->DeleteLocalRef(activity);
	return active;
}
#elif !BX_PLATFORM_IOS
void Application::vibrate(double seconds) {
	DORA_UNUSED_PARAM(seconds);
}

bool Application::hasBackgroundMusic() const {
	return false;
}
#endif

#if !BX_PLATFORM_IOS
bool Application::setAudioMixWithSystem(bool mix) {
	(void)mix;
	return false;
}
#endif

void Application::install(String path) {
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
	AssertUnless(SharedContent.isAbsolutePath(path), "expecting an absolute path");
	auto assetPath = SharedContent.getAssetPath();
	auto appPath = path.toString();
    if (Path::getExt(appPath) == "msi"sv) {
        auto helper = Path::concat({assetPath, "Script/Tools/SelfUpdater/InstallWindows.ps1"sv});
        if (!fs::is_regular_file(fs::u8path(appPath)) || !fs::is_regular_file(fs::u8path(helper))) {
            Error("Application.install() is missing its Windows MSI package or helper");
            return;
        }
        // Windows paths cannot contain quotes. Keep every path argument quoted;
        // the helper waits for this process before asking MSI to replace files.
        std::string command = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"" + helper
            + "\" -Installer \"" + appPath + "\" -InstallRoot \"" + assetPath
            + "\" -DoraProcessId " + std::to_string(GetCurrentProcessId());
        auto wide = CodeCvt::utf8to16(command);
        STARTUPINFOW si{}; si.cb=sizeof(si);
        PROCESS_INFORMATION pi{};
        if (!CreateProcessW(nullptr, reinterpret_cast<LPWSTR>(wide.data()), nullptr, nullptr, FALSE,
                CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi)) {
            Error("Application.install() failed to launch the Windows MSI helper: {}", GetLastError());
            return;
        }
        CloseHandle(pi.hThread); CloseHandle(pi.hProcess);
        Application::setDevMode(false);
        Application::shutdown();
        return;
    }
    if (fs::exists(fs::u8path(Path::concat({assetPath, "DoraInstallation.json"sv})))) {
        Error("This installation is managed by Windows Installer; update it with an MSI package");
        return;
    }
	auto bakPath = Path::concat({assetPath, "Bak"sv});
	if (SharedContent.exist(bakPath) && !SharedContent.remove(bakPath)) {
		Error("Application.install() failed to remove the previous Windows update backup");
		return;
	}
	auto dirs = SharedContent.getDirs(assetPath);
	auto files = SharedContent.getFiles(assetPath);
	if (!SharedContent.createFolder(bakPath) && !SharedContent.isFolder(bakPath)) {
		Error("Application.install() failed to create the Windows update backup");
		return;
	}

	std::vector<std::pair<std::string, std::string>> backedUp;
	auto restoreBackup = [&]() {
		bool success = true;
		for (auto it = backedUp.rbegin(); it != backedUp.rend(); ++it) {
			if (!SharedContent.move(it->second, it->first)) {
				Error("Application.install() failed to restore \"{}\" from the Windows update backup", it->first);
				success = false;
			}
		}
		return success;
	};
	auto backup = [&](const std::string& name) {
		auto source = Path::concat({assetPath, name});
		auto target = Path::concat({bakPath, name});
		if (!SharedContent.move(source, target)) {
			if (SharedContent.exist(target)) SharedContent.remove(target);
			Error("Application.install() failed to back up \"{}\"", source);
			restoreBackup();
			return false;
		}
		backedUp.emplace_back(std::move(source), std::move(target));
		return true;
	};
	for (const auto& dir : dirs) {
		if (!backup(dir)) return;
	}
	for (const auto& file : files) {
		if (!backup(file)) return;
	}

	std::vector<std::pair<std::string, std::string>> installed;
	auto rollbackInstalled = [&]() {
		bool success = true;
		for (auto it = installed.rbegin(); it != installed.rend(); ++it) {
			if (!SharedContent.move(it->second, it->first)) {
				Error("Application.install() failed to return incomplete update item \"{}\"", it->first);
				if (SharedContent.exist(it->second) && SharedContent.exist(it->first)) {
					SharedContent.remove(it->second);
				}
				success = false;
			}
		}
		return success;
	};
	auto install = [&](const std::string& name) {
		auto source = Path::concat({appPath, name});
		auto target = Path::concat({assetPath, name});
		if (!SharedContent.move(source, target)) {
			if (SharedContent.exist(target)) SharedContent.remove(target);
			rollbackInstalled();
			Error("Application.install() failed to install \"{}\"", source);
			restoreBackup();
			return false;
		}
		installed.emplace_back(std::move(source), std::move(target));
		return true;
	};
	dirs = SharedContent.getDirs(appPath);
	files = SharedContent.getFiles(appPath);
	for (const auto& dir : dirs) {
		if (!install(dir)) return;
	}
	for (const auto& file : files) {
		if (!install(file)) return;
	}

	if (!launchWindowsUpdateRestart(
			fs::u8path(Path::concat({assetPath, "Dora.exe"})).wstring(),
			fs::u8path(assetPath).wstring(), GetCurrentProcessId())) {
		Error("Application.install() failed to schedule the updated Windows application, error code: {}", GetLastError());
		rollbackInstalled();
		restoreBackup();
		return;
	}
	Application::setDevMode(false);
	Application::shutdown();
#elif BX_PLATFORM_OSX && !defined(DORA_AS_LIB)
	AssertUnless(SharedContent.isAbsolutePath(path), "expecting an absolute path");
	std::error_code error;
	auto sourceApp = fs::weakly_canonical(fs::path(path.toString()), error);
	if (error
		|| sourceApp.extension() != ".app"
		|| !fs::is_directory(sourceApp, error)
		|| !fs::is_regular_file(sourceApp / "Contents" / "MacOS" / "Dora", error)) {
		Error("Application.install() expects a valid Dora.app bundle");
		return;
	}

	const char* basePath = SDL_GetBasePath();
	if (!basePath) {
		Error("Application.install() failed to locate the running application");
		return;
	}
	auto resourcesPath = fs::weakly_canonical(fs::path(basePath), error);
	auto targetApp = resourcesPath.parent_path().parent_path();
	if (error
		|| targetApp.extension() != ".app"
		|| !fs::is_directory(targetApp, error)
		|| fs::equivalent(sourceApp, targetApp, error)) {
		Error("Application.install() failed to locate a replaceable application bundle");
		return;
	}

	auto pid = getpid();
	auto targetName = targetApp.filename().string();
	auto stagingApp = targetApp.parent_path() / ("." + targetName + ".update-" + std::to_string(pid));
	auto backupApp = targetApp.parent_path() / ("." + targetName + ".backup-" + std::to_string(pid));
	fs::remove_all(stagingApp, error);
	error.clear();
	fs::remove_all(backupApp, error);
	error.clear();
	fs::copy(
		sourceApp,
		stagingApp,
		fs::copy_options::recursive | fs::copy_options::copy_symlinks,
		error);
	auto stagingExecutable = stagingApp / "Contents" / "MacOS" / "Dora";
	if (!error && fs::is_regular_file(stagingExecutable, error)) {
		fs::permissions(
			stagingExecutable,
			fs::perms::owner_exec | fs::perms::group_exec | fs::perms::others_exec,
			fs::perm_options::add,
			error);
	}
	if (error
		|| !fs::is_regular_file(stagingExecutable, error)
		|| access(stagingExecutable.c_str(), X_OK) != 0) {
		auto message = error ? error.message() : "staged application is incomplete";
		fs::remove_all(stagingApp, error);
		Error("Application.install() failed to stage the macOS update: {}", message);
		return;
	}

	auto helperPath = fs::temp_directory_path() / ("dora-self-update-" + std::to_string(pid) + ".sh");
	{
		std::ofstream helper(helperPath, std::ios::trunc);
		if (!helper) {
			fs::remove_all(stagingApp, error);
			Error("Application.install() failed to create the macOS update helper");
			return;
		}
		helper << R"(#!/bin/sh
pid="$1"
staging="$2"
target="$3"
backup="$4"
while kill -0 "$pid" 2>/dev/null; do
	sleep 0.1
done
if mv "$target" "$backup" && mv "$staging" "$target"; then
	if /usr/bin/open "$target"; then
		(
			sleep 30
			rm -rf "$backup"
			rm -f "$0"
		) >/dev/null 2>&1 &
		exit 0
	fi
	rm -rf "$target"
	if mv "$backup" "$target"; then
		/usr/bin/open "$target"
	fi
	rm -f "$0"
	exit 1
fi
if [ ! -e "$target" ] && [ -e "$backup" ]; then
	mv "$backup" "$target"
fi
rm -rf "$staging"
/usr/bin/open "$target"
rm -f "$0"
exit 1
)";
	}

	auto pidText = std::to_string(pid);
	auto child = fork();
	if (child == 0) {
		execl(
			"/bin/sh",
			"sh",
			helperPath.c_str(),
			pidText.c_str(),
			stagingApp.c_str(),
			targetApp.c_str(),
			backupApp.c_str(),
			static_cast<char*>(nullptr));
		_exit(127);
	}
	if (child < 0) {
		fs::remove_all(stagingApp, error);
		fs::remove(helperPath, error);
		Error("Application.install() failed to launch the macOS update helper");
		return;
	}
	Application::setDevMode(false);
	Application::shutdown();
#elif BX_PLATFORM_ANDROID
	g_androidInstallFile = path.toString();
	const int COMMAND_INSTALL = 0x8000;
	SDL_SendAndroidMessage((Uint32)COMMAND_INSTALL, 0);
#else
	Error("Application.install() is not unsupported on this platform");
#endif
}

bool Application::saveLog(String filename) {
	return LogSaveAs(filename.toView());
}

std::string Application::saveScreenshot(String filename) {
	std::string path = filename.toString();
	if (path.empty()) return {};
	if (!SharedContent.isAbsolutePath(path)) {
		path = Path::concat({SharedContent.getWritablePath(), path});
	}
	if (Path::getExt(path) == "tga"sv) {
		path = Path::replaceExt(path, Slice::Empty);
	}
	std::error_code error;
	fs::create_directories(Path::getPath(path), error);
	if (error) {
		Error("failed to create screenshot folder for '{}': {}", path, error.message());
		return {};
	}
	bgfx::requestScreenShot(BGFX_INVALID_HANDLE, path.c_str());
	return path + ".tga";
}

#if !BX_PLATFORM_IOS
void Application::openFileDialog(bool folderOnly, const std::function<void(std::string)>& callback, String extensions) {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	invokeInRender([this, folderOnly, callback, extensions = extensions.toString()]() {
		std::string path;
		NFD::Guard nfdGuard;
		NFD::UniquePath outPath;
		nfdwindowhandle_t parentWindow{};
		NFD_GetNativeWindowFromSDLWindow(_sdlWindow, &parentWindow);
		nfdresult_t result;
		if (folderOnly) {
			result = NFD::PickFolder(outPath, nullptr, parentWindow);
		} else if (!extensions.empty()) {
			const nfdfilteritem_t filter = {"Files", extensions.c_str()};
			result = NFD::OpenDialog(outPath, &filter, 1, nullptr, parentWindow);
		} else {
			const nfdfilteritem_t filters[] = {
				{"Images", "png,jpg,jpeg,bmp,gif,webp,ktx,pvr,dds,clip"},
				{"Scripts", "lua,ts,tsx,yue,tl,js,json,xml,md,yarn,wa"},
				{"Audio", "wav,mp3,ogg,flac"},
				{"All Files", "*"},
			};
			result = NFD::OpenDialog(outPath, filters, s_cast<nfdfiltersize_t>(sizeof(filters) / sizeof(filters[0])), nullptr, parentWindow);
		}
		if (result == NFD_OKAY) {
			path = outPath.get();
		} else if (result == NFD_ERROR) {
			Error("failed to pick a file or folder due to: {}", NFD::GetError());
		}
		invokeInLogic([callback, path]() {
			callback(std::move(path));
		});
	});
#elif BX_PLATFORM_ANDROID
	if (folderOnly || filePickerCallback) { callback(""); return; }
	filePickerCallback = callback;
	if (!androidFileAction("pickGameFile", "")) {
		filePickerCallback = nullptr;
		callback("");
	}
#else
	callback("");
#endif
}
#endif

void Application::queueReceivedFile(std::string path) {
	if (path.empty()) return;
	std::lock_guard<std::mutex> lock(receivedFileMutex);
	// Bound unsolicited deliveries; the Go UI drains one package at a time.
	if (receivedFiles.size() < 16) receivedFiles.push_back(std::move(path));
}

bool Application::queueOpenProjectLink(std::string_view link) {
	const auto repository = projectRepository(link);
	if (repository.empty()) return false;
	std::lock_guard<std::mutex> lock(openProjectMutex);
	if (openProjects.size() >= 16) return false;
	openProjects.emplace_back(repository);
	return true;
}

std::string Application::takeReceivedFile() {
	std::lock_guard<std::mutex> lock(receivedFileMutex);
	if (receivedFiles.empty()) return "";
	auto path = std::move(receivedFiles.front());
	receivedFiles.pop_front();
	return path;
}

#if !BX_PLATFORM_IOS
bool Application::shareFile(String path) {
	if (!SharedContent.exist(path) || SharedContent.isFolder(path)) return false;
#if BX_PLATFORM_ANDROID
	return androidFileAction("shareGameFile", path.toString());
#else
	openURL(Path::getPath(path));
	return true;
#endif
}

bool Application::saveFileDialog(String path) {
	if (!SharedContent.exist(path) || SharedContent.isFolder(path)) return false;
#if BX_PLATFORM_ANDROID
	return androidFileAction("saveGameFile", path.toString());
#else
	openURL(Path::getPath(path));
	return true;
#endif
}
#endif

NS_DORA_END

#if BX_PLATFORM_EMSCRIPTEN
extern "C" uint32_t dora_web_set_suspended(int value) {
	return SharedApplication.setWebSuspended(value != 0);
}

extern "C" void dora_web_release_input() {
	SharedController.releaseAllInRender();
}

extern "C" int dora_web_text_input(const char* text) {
	if (!text || !*text) return 0;
	g_webTextEvents.emplace_back(text);
	SDL_Event event{};
	event.type = SDL_EVENT_TEXT_INPUT;
	event.text.text = g_webTextEvents.back().c_str();
	return SDL_PushEvent(&event) ? 1 : 0;
}

extern "C" int dora_web_text_editing(const char* text, int start, int length) {
	if (!text) return 0;
	g_webTextEvents.emplace_back(text);
	SDL_Event event{};
	event.type = SDL_EVENT_TEXT_EDITING;
	event.edit.text = g_webTextEvents.back().c_str();
	event.edit.start = start;
	event.edit.length = length;
	return SDL_PushEvent(&event) ? 1 : 0;
}

extern "C" void dora_web_stop() {
	SharedApplication.shutdown();
}

// The page may call this while main runs on a pthread. All Director access
// belongs to the logic queue; completion is delivered back to the page.
extern "C" EMSCRIPTEN_KEEPALIVE void dora_web_capture_game(int requestId) {
	if (requestId <= 0) return;
	SharedApplication.invokeInLogic([requestId]() {
		auto complete = [requestId](bool success) {
			MAIN_THREAD_EM_ASM({
				Module['doraCaptureComplete']?.($0, !!$1);
			}, requestId, success ? 1 : 0);
		};
		const auto path = std::string("/tmp/dora-studio-capture-") + std::to_string(requestId) + ".png";
		if (!SharedDirector.captureGameAsync(path, [complete](bool success, double, Dora::Size) {
			complete(success);
		})) complete(false);
	});
}
#endif

#if (BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID) && defined(DORA_GODOT_NODE_TEST)
extern "C" int dora_godot_node_test_main();
extern "C" int dora_godot_node_test_finish();
#endif

#if BX_PLATFORM_OSX && defined(DORA_LIBGODOT_METAL_PROBE)
extern "C" int dora_libgodot_metal_probe_main();
extern "C" int dora_libgodot_metal_probe_finish();
#endif

#ifndef DORA_AS_LIB
namespace {
int runGuiApplication(int argc, char* argv[]) {
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND)
    // The old editor still owns the GUI lock when it creates this process.
    constexpr std::string_view prefix = "--renderer-restart-parent=";
    if (argc > 1 && std::string_view(argv[1]).substr(0, prefix.size()) == prefix) {
        char* end = nullptr;
        const DWORD pid = std::strtoul(argv[1] + prefix.size(), &end, 10);
        if (!pid || *end || pid == GetCurrentProcessId()) return 1;
        if (HANDLE parent = OpenProcess(SYNCHRONIZE, FALSE, pid)) {
            const DWORD result = WaitForSingleObject(parent, 30000);
            CloseHandle(parent);
            if (result != WAIT_OBJECT_0) return 1;
        }
    }
    if (!Dora::WindowsRenderer::parseArguments(argc, argv)) {
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Dora SSR",
            "Expected --renderer auto, d3d12 or opengl.", nullptr);
        return 1;
    }
#endif
#if defined(__GLIBC__) && !defined(DORA_AS_LIB)
	// Large temporary IDE buffers can raise glibc's adaptive mmap threshold,
	// leaving megabytes in each request thread's arena. Keep those allocations
	// independently releasable. Respect explicit allocator settings.
	const char* tunables = std::getenv("GLIBC_TUNABLES");
	if (!std::getenv("MALLOC_MMAP_THRESHOLD_") && !std::getenv("MALLOC_MMAP_MAX_")
		&& !std::getenv("MALLOC_TRIM_THRESHOLD_") && !std::getenv("MALLOC_TOP_PAD_")
		&& !(tunables && std::strstr(tunables, "glibc.malloc."))) {
		mallopt(M_MMAP_THRESHOLD, 1024 * 1024);
	}
#endif
	std::string projectLink;
	for (int i = 1; i < argc && projectLink.empty(); ++i) {
		if (!Dora::projectRepository(argv[i]).empty()) projectLink = argv[i];
	}
#if (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
#if BX_PLATFORM_WINDOWS
	const auto& gameId = Dora::windowsGameId();
	if (!gameId.empty()) projectLink.clear();
	Dora::GuiInstance instance(gameId.empty() ? "dora-ssr-gui" : "dora-game-" + gameId);
#else
	Dora::GuiInstance instance;
#endif
	const auto result = instance.acquire(projectLink);
	if (result != Dora::GuiInstance::Result::Primary) {
		const bool notified = result == Dora::GuiInstance::Result::Notified;
		const bool existing = notified || result == Dora::GuiInstance::Result::Existing;
		const char* message = notified
			? "Dora GUI is already running. Activation requested for the existing window.\n"
			: existing ? "Dora GUI is already running. Please use the existing window.\n"
			: "Failed to acquire the Dora GUI instance lock or notify the existing window.\n";
#if BX_PLATFORM_WINDOWS
		// GUI subsystem binaries have no CRT console streams. Write to inherited
		// pipes/files directly, or attach to the launching terminal if available.
		const DWORD stream = existing ? STD_OUTPUT_HANDLE : STD_ERROR_HANDLE;
		HANDLE output = GetStdHandle(stream);
		if ((!output || output == INVALID_HANDLE_VALUE) && AttachConsole(ATTACH_PARENT_PROCESS))
			output = GetStdHandle(stream);
		if (output && output != INVALID_HANDLE_VALUE) {
			DWORD written = 0;
			WriteFile(output, message, static_cast<DWORD>(std::strlen(message)), &written, nullptr);
		}
#else
		(existing ? std::cout : std::cerr) << message << std::flush;
#endif
		if (existing) return 0;
		return 1;
	}
	guiInstance = &instance;
#endif
	if (!projectLink.empty()) {
#if BX_PLATFORM_WINDOWS
		// Shell protocol activation may start in System32. Load the packaged assets beside Dora.exe.
		const char* basePath = SDL_GetBasePath();
		if (!basePath) return 1;
		std::error_code error;
		std::filesystem::current_path(std::filesystem::u8path(basePath), error);
		if (error) return 1;
#endif
		Dora::Application::queueOpenProjectLink(projectLink);
	}
#if (BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID) && defined(DORA_GODOT_NODE_TEST)
    int exitCode = SharedApplication.run(dora_godot_node_test_main);
    if (!exitCode) exitCode = dora_godot_node_test_finish();
#elif BX_PLATFORM_OSX && defined(DORA_LIBGODOT_METAL_PROBE)
	const bool metalProbe = std::getenv("DORA_LIBGODOT_METAL_PROBE") != nullptr;
	int exitCode = SharedApplication.run(metalProbe ? dora_libgodot_metal_probe_main : nullptr);
	if (metalProbe) exitCode = dora_libgodot_metal_probe_finish();
#else
	int exitCode = SharedApplication.run();
#endif
#if BX_PLATFORM_EMSCRIPTEN
	// Failed startup returns instead of entering the browser main loop. Cancel
	// queued callbacks before PoolManager and other engine singletons disappear.
	Dora::Web::stopTaskQueue();
#endif
	Dora::Life::destroy(Slice::Empty);
#if (BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX) && !defined(DORA_AS_LIB)
	guiInstance = nullptr;
#endif
	return exitCode;
}
}

#endif // !DORA_AS_LIB

// Entry functions needed by SDL3
#if BX_PLATFORM_OSX || BX_PLATFORM_ANDROID || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
#ifndef DORA_AS_LIB
#if BX_PLATFORM_IOS || BX_PLATFORM_ANDROID
// SDL3's separate entry header exports SDL_main on Android and runs UIKit on iOS.
#include "SDL_main.h"
#endif
int main(int argc, char* argv[]) {
#if BX_PLATFORM_LINUX
	if (argc == 2 && std::string_view(argv[1]) == "--list-video-drivers") {
		for (int i = 0; i < SDL_GetNumVideoDrivers(); ++i) {
			std::cout << SDL_GetVideoDriver(i) << '\n';
		}
		return 0;
	}
#endif
#if !BX_PLATFORM_EMSCRIPTEN
	if (int index = Dora::cliCommandIndex(argc, argv); index >= 0) {
		int exitCode = Dora::runCliApplication(argc, argv, index);
		Dora::Life::destroy(Slice::Empty);
		return exitCode;
	}
#else
	DORA_UNUSED_PARAM(argc);
	DORA_UNUSED_PARAM(argv);
#endif
	return runGuiApplication(argc, argv);
}
#if BX_PLATFORM_IOS || BX_PLATFORM_ANDROID
#undef main
#endif
#endif // !DORA_AS_LIB
#endif // BX_PLATFORM_OSX || BX_PLATFORM_ANDROID || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

#if BX_PLATFORM_WINDOWS

#if DORA_WIN_CONSOLE
#include "Common/Async.h"

NS_DORA_BEGIN

class Console : public NonCopyable {
public:
	virtual ~Console() {
		system("pause");
		FreeConsole();
	}
	inline void init() {
		AllocConsole();
		freopen("CONIN$", "r", stdin);
		freopen("CONOUT$", "w", stdout);
		freopen("CONOUT$", "w", stderr);
	}
	SINGLETON_REF(Console);
	SINGLETON_REF(AsyncLogThread, Console);
};
#define SharedConsole \
	Dora::Singleton<Dora::Console>::shared()

NS_DORA_END
#endif // DORA_WIN_CONSOLE

#ifndef DORA_AS_LIB
namespace {
std::string getDoraUrlHandlerState() {
	std::wstring command(32768, L'\0');
	DWORD bytes = static_cast<DWORD>(command.size() * sizeof(wchar_t));
	const auto result = RegGetValueW(HKEY_CLASSES_ROOT, L"dora-ssr\\shell\\open\\command", nullptr,
		RRF_RT_REG_SZ, nullptr, command.data(), &bytes);
	if (result == ERROR_FILE_NOT_FOUND || result == ERROR_PATH_NOT_FOUND) return "missing";
	if (result != ERROR_SUCCESS) return "error";
	int argc = 0;
	auto argv = CommandLineToArgvW(command.c_str(), &argc);
	if (!argv) return "error";
	std::wstring target = argc > 0 ? argv[0] : L"";
	LocalFree(argv);
	const auto attributes = GetFileAttributesW(target.c_str());
	if (attributes == INVALID_FILE_ATTRIBUTES || (attributes & FILE_ATTRIBUTE_DIRECTORY)) return "missing";
	std::wstring current(32768, L'\0');
	const auto length = GetModuleFileNameW(nullptr, current.data(), static_cast<DWORD>(current.size()));
	if (!length || length >= current.size()) return "error";
	current.resize(length);
	return _wcsicmp(target.c_str(), current.c_str()) == 0 ? "current" : "other";
}
bool registerDoraUrlHandler() {
	std::wstring executable(32768, L'\0');
	const DWORD length = GetModuleFileNameW(nullptr, executable.data(), static_cast<DWORD>(executable.size()));
	if (length == 0 || length >= executable.size()) return false;
	executable.resize(length);
	constexpr auto key = L"Software\\Classes\\dora-ssr";
	constexpr auto commandKey = L"Software\\Classes\\dora-ssr\\shell\\open\\command";
	const std::wstring command = L"\"" + executable + L"\" \"%1\"";
	constexpr wchar_t label[] = L"URL:Dora SSR";
	constexpr wchar_t empty[] = L"";
	return RegSetKeyValueW(HKEY_CURRENT_USER, commandKey, nullptr, REG_SZ, command.c_str(),
			   static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t))) == ERROR_SUCCESS
		&& RegSetKeyValueW(HKEY_CURRENT_USER, key, nullptr, REG_SZ, label, sizeof(label)) == ERROR_SUCCESS
		&& RegSetKeyValueW(HKEY_CURRENT_USER, key, L"URL Protocol", REG_SZ, empty, sizeof(empty)) == ERROR_SUCCESS;
}
}

int CALLBACK WinMain(
	_In_ HINSTANCE hInstance,
	_In_ HINSTANCE hPrevInstance,
	_In_ LPSTR lpCmdLine,
	_In_ int nCmdShow) {
#if DORA_WIN_CONSOLE
	SharedConsole.init();
#endif
	int argc = 0;
	LPWSTR* argvW = CommandLineToArgvW(GetCommandLineW(), &argc);
	std::vector<std::string> argvStorage;
	std::vector<char*> argv;
	if (argvW) {
		argvStorage.reserve(s_cast<size_t>(argc));
		argv.reserve(s_cast<size_t>(argc));
		for (int i = 0; i < argc; i++) {
			int len = WideCharToMultiByte(CP_UTF8, 0, argvW[i], -1, nullptr, 0, nullptr, nullptr);
			std::string item(s_cast<size_t>(len > 0 ? len - 1 : 0), '\0');
			if (len > 0) {
				WideCharToMultiByte(CP_UTF8, 0, argvW[i], -1, item.data(), len, nullptr, nullptr);
			}
			argvStorage.push_back(std::move(item));
		}
		LocalFree(argvW);
		for (auto& item : argvStorage) {
			argv.push_back(item.data());
		}
	}
	if (int index = Dora::cliCommandIndex(argc, argv.data()); index >= 0) {
		int exitCode = Dora::runCliApplication(argc, argv.data(), index);
		Dora::Life::destroy(Slice::Empty);
		return exitCode;
	}
	if (argvStorage.size() == 2 && argvStorage[1] == "--register-url-handler")
		return registerDoraUrlHandler() ? 0 : 1;
	return runGuiApplication(argc, argv.data());
}
#endif // !DORA_AS_LIB

#endif // BX_PLATFORM_WINDOWS

#ifdef DORA_AS_LIB
extern "C" DORA_EXPORT int dora_run(MainFunc mainFunc) {
	return SharedApplication.run(mainFunc);
}
#endif // DORA_AS_LIB

#include "Http/HttpServer.h"
#include "Lua/LuaEngine.h"
#include "SQLiteCpp/SQLiteCpp.h"
#include "imgui.h"
#include "implot.h"
#include "playrho/Defines.hpp"
#include "soloud.h"
#include "spdlog/version.h"
#include "spine/Version.h"
#include "sqlite3.h"
#include "wasm3.h"
#include "yuescript/yue_compiler.h"

std::string Dora::Application::getDeps() const noexcept {
#ifdef DORA_WEB_MINIMAL
	return fmt::format(
		"- SDL3 {}.{}.{}\n"
		"- bgfx {}\n"
		"- Lua {}.{}.{}\n"
		"- PlayRho {}.{}.{}\n"
		"- soloud {}\n"
		"- DragonBones 5.6.3\n"
		"- Spine {}\n"
		"- ImGui {}\n"
		"- ImPlot {}\n"
		"- sqlite3 {}\n"
		"- SQLiteCpp {}\n"
		"- fmt {}\n"
		"- spdlog {}.{}.{}",
		SDL_MAJOR_VERSION, SDL_MINOR_VERSION, SDL_MICRO_VERSION,
		BGFX_API_VERSION,
		LUA_VERSION_MAJOR, LUA_VERSION_MINOR, LUA_VERSION_RELEASE,
		PLAYRHO_VERSION_MAJOR, PLAYRHO_VERSION_MINOR, PLAYRHO_VERSION_PATCH,
		SOLOUD_VERSION,
		SPINE_VERSION_STRING,
		IMGUI_VERSION,
		IMPLOT_VERSION,
		SQLITE_VERSION,
		SQLITECPP_VERSION,
		FMT_VERSION,
		SPDLOG_VER_MAJOR, SPDLOG_VER_MINOR, SPDLOG_VER_PATCH);
#else
	return fmt::format(
		"- SDL3 {}.{}.{}\n"
		"- bgfx {}\n"
		"- Lua {}.{}.{}\n"
		"- Yuescript {}\n"
		"- Teal {}\n"
		"- PlayRho {}.{}.{}\n"
		"- soloud {}\n"
		"- DragonBones 5.6.3\n"
		"- Spine {}\n"
		"- ImGui {}\n"
		"- ImPlot {}\n"
		"- sqlite3 {}\n"
		"- SQLiteCpp {}\n"
		"- wasm3 {}\n"
		"- fmt {}\n"
		"- xrt {}\n"
		"- spdlog {}.{}.{}",
		SDL_MAJOR_VERSION, SDL_MINOR_VERSION, SDL_MICRO_VERSION,
		BGFX_API_VERSION,
		LUA_VERSION_MAJOR, LUA_VERSION_MINOR, LUA_VERSION_RELEASE,
		yue::version,
		SharedLuaEngine.getTealVersion(),
		PLAYRHO_VERSION_MAJOR, PLAYRHO_VERSION_MINOR, PLAYRHO_VERSION_PATCH,
		SOLOUD_VERSION,
		SPINE_VERSION_STRING,
		IMGUI_VERSION,
		IMPLOT_VERSION,
		SQLITE_VERSION,
		SQLITECPP_VERSION,
		M3_VERSION,
		FMT_VERSION,
		HttpServer::getVersion(),
		SPDLOG_VER_MAJOR, SPDLOG_VER_MINOR, SPDLOG_VER_PATCH);
#endif
}
