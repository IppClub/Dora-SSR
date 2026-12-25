// Copyright (c) 2026 Dora SSR contributors. MIT license (see repository LICENSE).
// Standalone native GL transport test. Run in a fresh process for each policy.
#include "gl_transport.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <thread>
#include <vector>
#if defined(_WIN32)
#include "wgl_functions.h"
#elif defined(__APPLE__)
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#else
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#endif

#define CHECK(x) do { if (!(x)) { std::fprintf(stderr, "line %d: %s (%s)\n", __LINE__, #x, dora_gl_error()); std::exit(1); } } while (0)

static void *hostContext() {
#if defined(_WIN32)
    HWND window = CreateWindowExW(0, L"STATIC", L"GL test", WS_POPUP, 0, 0, 16, 16, nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
    CHECK(window);
    HDC dc = GetDC(window);
    PIXELFORMATDESCRIPTOR pfd{};
    pfd.nSize = sizeof(pfd);
    pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA;
    pfd.cColorBits = 32;
    CHECK(SetPixelFormat(dc, ChoosePixelFormat(dc, &pfd), &pfd));
    HGLRC host = wglCreateContext(dc);
    CHECK(host && wglMakeCurrent(dc, host) && DoraWGL::load());
#elif defined(__APPLE__)
    CGLPixelFormatAttribute attrs[] = {kCGLPFAAccelerated, kCGLPFAOpenGLProfile, CGLPixelFormatAttribute(0x4100), CGLPixelFormatAttribute(0)};
    CGLPixelFormatObj fmt;
    GLint count;
    CGLContextObj host;
    CHECK(!CGLChoosePixelFormat(attrs, &fmt, &count) && count);
    CHECK(!CGLCreateContext(fmt, nullptr, &host) && !CGLSetCurrentContext(host));
    CGLReleasePixelFormat(fmt);
#else
    EGLDisplay display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
    CHECK(eglInitialize(display, nullptr, nullptr));
    const bool desktop = std::getenv("TEST_DESKTOP_GL") != nullptr;
    CHECK(eglBindAPI(desktop ? EGL_OPENGL_API : EGL_OPENGL_ES_API));
    EGLint attrs[] = {EGL_SURFACE_TYPE, EGL_PBUFFER_BIT, EGL_RENDERABLE_TYPE, desktop ? EGL_OPENGL_BIT : EGL_OPENGL_ES3_BIT, EGL_NONE};
    EGLConfig config;
    EGLint count;
    CHECK(eglChooseConfig(display, attrs, &config, 1, &count) && count);
    EGLint size[] = {EGL_WIDTH, 16, EGL_HEIGHT, 16, EGL_NONE};
    EGLSurface surface = eglCreatePbufferSurface(display, config, size);
    EGLint version[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
    EGLint core[] = {EGL_CONTEXT_MAJOR_VERSION, 3, EGL_CONTEXT_MINOR_VERSION, 3, EGL_CONTEXT_OPENGL_PROFILE_MASK, EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT, EGL_NONE};
    EGLContext host = eglCreateContext(display, config, EGL_NO_CONTEXT, desktop ? core : version);
    CHECK(host && eglMakeCurrent(display, surface, surface, host));
#endif
    return host;
}

static void test(void *host, unsigned buffers) {
    constexpr int frames = 360;
    void *t = dora_gl_create(host, 640, 360, buffers);
    CHECK(t);
    GLuint src, dst, history, producer;
    glGenFramebuffers(1, &src);
    glGenFramebuffers(1, &dst);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, dst);
    glGenRenderbuffers(1, &history);
    glBindRenderbuffer(GL_RENDERBUFFER, history);
    glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, frames, buffers);
    glFramebufferRenderbuffer(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, history);
    CHECK(glCheckFramebufferStatus(GL_DRAW_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, src);
    CHECK(dora_gl_enter(t));
    glGenFramebuffers(1, &producer);
    glBindFramebuffer(GL_FRAMEBUFFER, producer);
    CHECK(dora_gl_leave(t));
    unsigned retries = 0;
    uint64_t seq[4]{};
    // Copy one pixel of every live alias to the history FBO before signaling
    // consumption. Read only after the whole run so the CPU cannot serialize it.
    for (int i = 0; i < frames; ++i) {
        const unsigned slot = i % buffers;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(3);
        while (!dora_gl_can_advance(t, slot, i)) {
            CHECK(std::chrono::steady_clock::now() < deadline && !dora_gl_errors(t));
            ++retries;
            std::this_thread::sleep_for(std::chrono::microseconds(100));
        }
        CHECK(dora_gl_enter(t) && dora_gl_begin_direct(t, slot, i, 1));
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, dora_gl_texture(t, slot), 0);
        CHECK(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE);
        glClearColor(float(i & 255) / 255, float(i >> 8) / 255, float(slot) / 255, 1);
        glClear(GL_COLOR_BUFFER_BIT);
        seq[slot] = dora_gl_publish_async(t, slot, i);
        CHECK(seq[slot] == uint64_t(i + 1) && dora_gl_leave(t));
        for (unsigned k = 0; k < buffers; ++k) {
            if (!seq[k]) continue;
            CHECK(dora_gl_consumer_begin(t, k, seq[k]));
            glFramebufferTexture2D(GL_READ_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, dora_gl_texture(t, k), 0);
            glBlitFramebuffer(0, 0, 1, 1, i, k, i + 1, k + 1, GL_COLOR_BUFFER_BIT, GL_NEAREST);
        }
        for (unsigned k = 0; k < buffers; ++k) CHECK(dora_gl_consumer_end(t, k, i + 1));
    }
    std::vector<unsigned char> pixels(frames * buffers * 4);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, dst);
    glReadPixels(0, 0, frames, buffers, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
    CHECK(glGetError() == GL_NO_ERROR);
    for (unsigned k = 0; k < buffers; ++k) {
        for (unsigned i = k; i < frames; ++i) {
            auto p = pixels.data() + (k * frames + i) * 4;
            CHECK(p[0] + 256u * p[1] == i - (i - k) % buffers && p[2] == k && p[3] == 255);
        }
    }
    glDeleteFramebuffers(1, &src);
    glDeleteFramebuffers(1, &dst);
    glDeleteRenderbuffers(1, &history);
    glFinish();
    CHECK(dora_gl_enter(t));
    glDeleteFramebuffers(1, &producer);
    dora_gl_drain(t);
    CHECK(dora_gl_completed(t) == frames && !dora_gl_errors(t) && dora_gl_leave(t));
    dora_gl_destroy(t);
    std::printf("buffers=%u frames=%d retries=%u PASS\n", buffers, frames, retries);
}

int main() {
    void *host = hostContext();
    std::printf("%s %s\n", glGetString(GL_RENDERER), glGetString(GL_VERSION));
    for (unsigned n : {2u, 3u, 4u}) test(host, n);
}
