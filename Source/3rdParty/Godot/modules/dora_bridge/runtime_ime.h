#pragma once
#include "GodotBridgeIME.h"
#include "servers/display/display_server_enums.h"
#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
#include "runtime_cursor.h"
#endif

// The custom display server and bridge API can live in different translation
// units. C++17 inline storage gives the loaded LibGodot image one shared state.
namespace DoraGodotIME {
inline DoraGodotIMEState state{sizeof(DoraGodotIMEState),0,0,0,1};
inline uint32_t mouse_captured=0;
inline void set_mouse_captured(bool captured) {
    if (mouse_captured!=uint32_t(captured)) {
        mouse_captured=uint32_t(captured);
        ++state.revision;
    }
}
inline void set_active(bool active) {
    const uint32_t value=active?1u:0u;
    if (state.active!=value) { state.active=value; ++state.revision; }
}
inline void set_position(int x,int y) {
    if (state.x!=x || state.y!=y) { state.x=x;state.y=y;++state.revision; }
}
inline void reset() {
    state.active=0;state.x=0;state.y=0;mouse_captured=0;++state.revision;
#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
    DoraGodotCursor::reset();
#endif
}
inline void snapshot(DoraGodotIMEState *output) {
    const auto capacity=output->size;
    *output=state;
    if (capacity>=sizeof(DoraGodotWindowInputState)) {
        auto *input=reinterpret_cast<DoraGodotWindowInputState *>(output);
        input->mouse_captured=mouse_captured;
        output->size=sizeof(*input);
    }
#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
    if (capacity>=sizeof(DoraGodotWindowState)) {
        auto *window=reinterpret_cast<DoraGodotWindowState *>(output);
        window->cursor=DoraGodotCursor::snapshot();
        output->size=sizeof(*window);
    }
#endif
}

#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
inline void set_cursor_shape(DisplayServerEnums::CursorShape shape) {
    if (DoraGodotCursor::set_shape(shape)) ++state.revision;
}

inline void set_cursor_image(DisplayServerEnums::CursorShape shape, const Ref<Image> &image, const Vector2 &hotspot) {
    if (DoraGodotCursor::set_image(shape, image, hotspot)) ++state.revision;
}
#endif
}
