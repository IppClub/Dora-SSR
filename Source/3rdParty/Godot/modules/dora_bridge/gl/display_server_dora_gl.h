#pragma once
#include "../display_server_dora.h"
#if defined(ANDROID_ENABLED) && defined(VULKAN_ENABLED)
#include "../display_server_dora_vulkan.h"
#endif
#include "drivers/gles3/rasterizer_gles3.h"
#include "drivers/gles3/storage/texture_storage.h"
#include "gl_transport.h"
#if defined(EGL_ENABLED) && !defined(WINDOWS_ENABLED)
#include "thirdparty/glad/glad/egl.h"
#endif
// The host/module owns the shared EGL context; this virtual display never
// creates a window, changes contexts, swaps, or owns the host event loop.
class DisplayServerDoraGL : public DisplayServerDora {
public:
    static bool desktop;
    static void *transport;
    String get_name() const override { return "dora-gl"; }
    static Vector<String> drivers() { Vector<String> r;
#if defined(ANDROID_ENABLED) && defined(VULKAN_ENABLED)
        if (DoraVulkan::host) { r.push_back("vulkan"); return r; }
#endif
        r.push_back("opengl3"); r.push_back("opengl3_es"); return r; }
    static DisplayServer *create(const String &,DisplayServerEnums::WindowMode,DisplayServerEnums::VSyncMode,uint32_t,const Vector2i *,const Vector2i &resolution,int,DisplayServerEnums::Context,int64_t,Error &error) {
#if defined(ANDROID_ENABLED) && defined(VULKAN_ENABLED)
        if (DoraVulkan::host) return DisplayServerDoraVulkan::create(resolution, error);
#endif
        // Unlike an OS-owned EGLManager, our host already initialized EGL.
        // Initialize Godot's private GLAD dispatch table for that existing display.
#if defined(EGL_ENABLED) && !defined(WINDOWS_ENABLED)
        if (!gladLoaderLoadEGL((EGLDisplay)dora_gl_display(transport))) {
            error=ERR_UNAVAILABLE; return nullptr;
        }
#endif
        auto *server=memnew(DisplayServerDoraGL);
        if (resolution.x>0 && resolution.y>0) server->virtual_size=resolution;
        GLES3::TextureStorage::system_fbo=dora_gl_framebuffer(transport);
        RasterizerGLES3::make_current(desktop); error=OK; return server;
    }
};
