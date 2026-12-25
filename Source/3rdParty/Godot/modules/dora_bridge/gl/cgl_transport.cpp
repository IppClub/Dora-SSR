// SDL/bgfx owns the drawable. Godot renders offscreen in the same CGL share group.
#define GL_SILENCE_DEPRECATION
#include "gl_transport.h"
#include "frame_overlap.h"
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#include <array>
#include <string>
namespace {
thread_local std::string error;
struct Slot {
    GLuint texture=0;
    bool owned=true;
    GLsync ready=nullptr,consumed=nullptr;
    uint64_t sequence=0,read=0;
};
struct Transport {
    const bool overlap=DoraGL::frame_overlap();
    CGLContextObj host=nullptr,producer=nullptr;
    GLuint auxiliary_fbo=0,auxiliary_color=0;
    uint32_t width=0,height=0,buffers=0;
    GLuint source_fbo=0,target_fbo=0;
    uint64_t sequence=0,completed=0,deferred=0,errors=0,blits=0,direct_publications=0;
    bool gpu_timer_supported=false,gpu_timer_reliable=false;
    uint64_t blit_gpu_time_ns=0,blit_gpu_samples=0,blit_gpu_rejected=0;
    std::array<Slot,4> slots;
};
Transport *get(void *p) { return static_cast<Transport*>(p); }
bool check(Transport *t) {
    if (glGetError()==GL_NO_ERROR) return true;
    ++t->errors; error="OpenGL CGL transport error"; return false;
}
void timer_begin(Transport *) {}
void timer_end(Transport *) {}
void timer_poll(Transport *) {}
}
extern "C" {
const char *dora_gl_error() { return error.c_str(); }
int dora_gl_enter(void *p) {
    auto *t=get(p); return t && t->producer && CGLSetCurrentContext(t->producer)==kCGLNoError;
}
int dora_gl_leave(void *p) {
    auto *t=get(p); return t && CGLSetCurrentContext(t->host)==kCGLNoError;
}
void *dora_gl_display(void *) { return nullptr; }
uint32_t dora_gl_framebuffer(void *p) { return get(p)->auxiliary_fbo; }
int dora_gl_desktop(void *) { return 1; }
int dora_gl_supports_direct_targets(void *p) { return get(p)!=nullptr; }
void *dora_gl_create(void *host,uint32_t width,uint32_t height,uint32_t buffers) {
    error.clear();
    if (!host || CGLGetCurrentContext()!=host || !width || !height || width>8192 || height>8192 || buffers<2 || buffers>4) {
        error="invalid/current CGL host context"; return nullptr;
    }
    auto *t=new Transport;
    t->host=static_cast<CGLContextObj>(host);
    t->width=width; t->height=height; t->buffers=buffers;
    if (CGLCreateContext(CGLGetPixelFormat(t->host),t->host,&t->producer)!=kCGLNoError || !dora_gl_enter(t)) {
        error="cannot create/activate shared CGL producer"; dora_gl_destroy(t); return nullptr;
    }
    // No drawable is attached to the producer. Supply a complete system FBO
    // for auxiliary draws such as particle transform feedback.
    glGenRenderbuffers(1,&t->auxiliary_color);
    glBindRenderbuffer(GL_RENDERBUFFER,t->auxiliary_color);
    glRenderbufferStorage(GL_RENDERBUFFER,GL_RGBA8,1,1);
    glGenFramebuffers(1,&t->auxiliary_fbo);
    glBindFramebuffer(GL_FRAMEBUFFER,t->auxiliary_fbo);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_RENDERBUFFER,t->auxiliary_color);
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE) {
        error="incomplete CGL auxiliary framebuffer"; dora_gl_destroy(t); return nullptr;
    }
    glBindRenderbuffer(GL_RENDERBUFFER,0);
    glGenFramebuffers(1,&t->source_fbo);glGenFramebuffers(1,&t->target_fbo);
    for (uint32_t i=0;i<buffers;++i) {
        auto &s=t->slots[i];glGenTextures(1,&s.texture);glBindTexture(GL_TEXTURE_2D,s.texture);
        glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA8,width,height,0,GL_RGBA,GL_UNSIGNED_BYTE,nullptr);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    }
    bool ok=check(t); dora_gl_leave(t);
    if (!ok) { dora_gl_destroy(t); return nullptr; }
    return t;
}
#include "texture_ring.inc"
void dora_gl_destroy(void *p) {
    auto *t=get(p);if (!t) return;
    if (t->producer && dora_gl_enter(t)) {
        glFinish();
        for (auto &s:t->slots) {
            if (s.ready) glDeleteSync(s.ready);
            if (s.consumed) glDeleteSync(s.consumed);
            if (s.texture && s.owned) glDeleteTextures(1,&s.texture);
        }
        if (t->source_fbo) glDeleteFramebuffers(1,&t->source_fbo);
        if (t->target_fbo) glDeleteFramebuffers(1,&t->target_fbo);
        if (t->auxiliary_fbo) glDeleteFramebuffers(1,&t->auxiliary_fbo);
        if (t->auxiliary_color) glDeleteRenderbuffers(1,&t->auxiliary_color);
    }
    dora_gl_leave(t);
    if (t->producer) CGLReleaseContext(t->producer);
    delete t;
}
}
