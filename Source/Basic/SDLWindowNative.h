#pragma once

#include "SDL.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#if SDL_VERSION_ATLEAST(3, 0, 0)

inline void* doraSDLGetWindowPropertyPointer(SDL_Window* window, const char* name) {
	if (!window) return nullptr;
	return SDL_GetPointerProperty(SDL_GetWindowProperties(window), name, nullptr);
}

inline void* doraSDLGetCocoaWindow(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_COCOA_WINDOW_POINTER);
}

inline void* doraSDLGetUIKitWindow(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_UIKIT_WINDOW_POINTER);
}

inline void* doraSDLGetWin32Window(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_WIN32_HWND_POINTER);
}

inline void* doraSDLGetAndroidWindow(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_ANDROID_WINDOW_POINTER);
}

inline void* doraSDLGetWaylandDisplay(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_WAYLAND_DISPLAY_POINTER);
}

inline void* doraSDLGetWaylandSurface(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_WAYLAND_SURFACE_POINTER);
}

inline void* doraSDLGetX11Display(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_X11_DISPLAY_POINTER);
}

inline unsigned long doraSDLGetX11Window(SDL_Window* window) {
	if (!window) return 0;
	return (unsigned long)SDL_GetNumberProperty(
		SDL_GetWindowProperties(window), SDL_PROP_WINDOW_X11_WINDOW_NUMBER, 0);
}

inline bool doraSDLIsWayland(SDL_Window* window) {
	return doraSDLGetWaylandSurface(window) != nullptr;
}

inline bool doraSDLIsKMSDRM(SDL_Window* window) {
	return doraSDLGetWindowPropertyPointer(window, SDL_PROP_WINDOW_KMSDRM_GBM_DEVICE_POINTER) != nullptr;
}

inline int doraSDLGetWindowDisplayIndex(SDL_Window* window) {
	return (int)SDL_GetDisplayForWindow(window);
}

inline bool doraSDLGetDisplayBounds(int displayIndex, SDL_Rect* rect) {
	return SDL_GetDisplayBounds((SDL_DisplayID)displayIndex, rect);
}

#else

#include "SDL_syswm.h"

#if defined(__OBJC__) && __has_feature(objc_arc)
#define DORA_SDL_BRIDGE_OBJC(pointer) (__bridge void*)(pointer)
#else
#define DORA_SDL_BRIDGE_OBJC(pointer) (void*)(pointer)
#endif

inline bool doraSDLGetWindowWMInfo(SDL_Window* window, SDL_SysWMinfo& info) {
	SDL_VERSION(&info.version);
	return SDL_GetWindowWMInfo(window, &info) == SDL_TRUE;
}

inline void* doraSDLGetCocoaWindow(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_COCOA
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? DORA_SDL_BRIDGE_OBJC(info.info.cocoa.window) : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

#if defined(__APPLE__) && TARGET_OS_IPHONE
inline void* doraSDLGetUIKitWindow(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_UIKIT
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? DORA_SDL_BRIDGE_OBJC(info.info.uikit.window) : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}
#endif

inline void* doraSDLGetWin32Window(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_WINDOWS
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (void*)info.info.win.window : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

inline void* doraSDLGetAndroidWindow(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_ANDROID
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (void*)info.info.android.window : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

inline void* doraSDLGetWaylandDisplay(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_WAYLAND
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (void*)info.info.wl.display : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

inline void* doraSDLGetWaylandSurface(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_WAYLAND
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (void*)info.info.wl.surface : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

inline void* doraSDLGetX11Display(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_X11
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (void*)info.info.x11.display : nullptr;
#else
	(void)window;
	return nullptr;
#endif
}

inline unsigned long doraSDLGetX11Window(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_X11
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) ? (unsigned long)info.info.x11.window : 0;
#else
	(void)window;
	return 0;
#endif
}

inline bool doraSDLIsWayland(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_WAYLAND
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) && info.subsystem == SDL_SYSWM_WAYLAND;
#else
	(void)window;
	return false;
#endif
}

inline bool doraSDLIsKMSDRM(SDL_Window* window) {
#ifdef SDL_VIDEO_DRIVER_KMSDRM
	SDL_SysWMinfo info;
	return doraSDLGetWindowWMInfo(window, info) && info.subsystem == SDL_SYSWM_KMSDRM;
#else
	(void)window;
	return false;
#endif
}

inline int doraSDLGetWindowDisplayIndex(SDL_Window* window) {
	return SDL_GetWindowDisplayIndex(window);
}

inline bool doraSDLGetDisplayBounds(int displayIndex, SDL_Rect* rect) {
	return SDL_GetDisplayBounds(displayIndex, rect) == 0;
}

#endif
