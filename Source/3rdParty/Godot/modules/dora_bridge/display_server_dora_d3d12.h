#pragma once
#include "core/input/input.h"
#include "platform/windows/display_server_windows.h"
#include "runtime_ime.h"

// Keep the D3D12 main surface hidden while Dora owns the presentation window.
class DisplayServerDoraD3D12 : public DisplayServerWindows {
public:
    using DisplayServerWindows::DisplayServerWindows;
    String get_name() const override { return "dora-d3d12"; }
    // The HWND is a rendering surface. In particular, the Windows mode and
    // borderless setters call ShowWindow directly.
    void show_window(DisplayServerEnums::WindowID) override {}
    void window_set_mode(DisplayServerEnums::WindowMode, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_set_flag(DisplayServerEnums::WindowFlags, bool, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_move_to_foreground(DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_request_attention(DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_set_current_screen(int, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_set_position(const Point2i &, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_start_drag(DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    void window_start_resize(DisplayServerEnums::WindowResizeEdge, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override {}
    DisplayServerEnums::WindowID create_sub_window(DisplayServerEnums::WindowMode, DisplayServerEnums::VSyncMode,
            uint32_t, const Rect2i &, bool, DisplayServerEnums::WindowID) override {
        return DisplayServerEnums::INVALID_WINDOW_ID;
    }
    bool has_feature(DisplayServerEnums::Feature feature) const override {
        // Viewport mouse queries must use the position injected by Dora rather
        // than transforming the system cursor through the hidden HWND.
        if (feature == DisplayServerEnums::FEATURE_MOUSE || feature == DisplayServerEnums::FEATURE_MOUSE_WARP ||
                feature == DisplayServerEnums::FEATURE_SUBWINDOWS) return false;
        return feature == DisplayServerEnums::FEATURE_VIRTUAL_KEYBOARD || DisplayServerWindows::has_feature(feature);
    }
    Point2i mouse_get_position() const override { return Input::get_singleton()->get_mouse_position(); }
    BitField<MouseButtonMask> mouse_get_button_state() const override { return Input::get_singleton()->get_mouse_button_mask(); }
    void warp_mouse(const Point2i &) override {}
#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
    void mouse_set_mode(DisplayServerEnums::MouseMode mode) override {
        DoraGodotIME::set_mouse_captured(mode==DisplayServerEnums::MOUSE_MODE_CAPTURED);
    }
    DisplayServerEnums::MouseMode mouse_get_mode() const override {
        return DoraGodotIME::mouse_captured ? DisplayServerEnums::MOUSE_MODE_CAPTURED : DisplayServerEnums::MOUSE_MODE_VISIBLE;
    }
    void cursor_set_shape(DisplayServerEnums::CursorShape shape) override { DoraGodotIME::set_cursor_shape(shape); }
    DisplayServerEnums::CursorShape cursor_get_shape() const override { return DoraGodotCursor::shape; }
    void cursor_set_custom_image(const Ref<Resource> &cursor, DisplayServerEnums::CursorShape shape, const Vector2 &hotspot) override {
        const auto image = cursor.is_valid() ? _get_cursor_image_from_resource(cursor, hotspot) : Ref<Image>();
        if (cursor.is_null() || image.is_valid()) DoraGodotIME::set_cursor_image(shape, image, hotspot);
    }
#endif
    void window_set_ime_active(const bool active, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override { DoraGodotIME::set_active(active); }
    void window_set_ime_position(const Point2i &position, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override { DoraGodotIME::set_position(position.x, position.y); }
    void virtual_keyboard_show(const String &, const Rect2 &rect = Rect2(), DisplayServerEnums::VirtualKeyboardType = DisplayServerEnums::KEYBOARD_TYPE_DEFAULT, int = -1, int = -1, int = -1) override {
        DoraGodotIME::set_position(int(rect.position.x), int(rect.position.y));
        DoraGodotIME::set_active(true);
    }
    void virtual_keyboard_hide() override { DoraGodotIME::set_active(false); }
    static Vector<String> drivers() { Vector<String> result; result.push_back("d3d12"); return result; }
    static DisplayServer *create(const String &driver, DisplayServerEnums::WindowMode, DisplayServerEnums::VSyncMode vsync, uint32_t,
            const Vector2i *, const Vector2i &resolution, int, DisplayServerEnums::Context context, int64_t, Error &error) {
        auto *server = memnew(DisplayServerDoraD3D12(driver, DisplayServerEnums::WINDOW_MODE_WINDOWED, vsync, 0, nullptr,
                resolution, DisplayServerEnums::SCREEN_PRIMARY, context, 0, error));
        if (error != OK) { memdelete(server); return nullptr; }
        return server;
    }
};
