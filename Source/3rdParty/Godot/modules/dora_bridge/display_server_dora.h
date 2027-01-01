#pragma once
#include "core/input/input.h"
#include "servers/display/display_server_headless.h"
#include "runtime_ime.h"

// The Dora host owns the system window and forwards input to Godot.
class DisplayServerDora : public DisplayServerHeadless {
protected:
    Size2i virtual_size{640, 360};
public:
    bool has_feature(DisplayServerEnums::Feature feature) const override {
#if defined(WINDOWS_ENABLED) || defined(MACOS_ENABLED) || defined(LINUXBSD_ENABLED)
        if (feature == DisplayServerEnums::FEATURE_CURSOR_SHAPE || feature == DisplayServerEnums::FEATURE_CUSTOM_CURSOR_SHAPE) return true;
#endif
        return feature == DisplayServerEnums::FEATURE_IME || feature == DisplayServerEnums::FEATURE_VIRTUAL_KEYBOARD;
    }
    // Viewport queries use Input and the virtual window transform. Keep
    // FEATURE_MOUSE unset so Godot never applies an OS screen transform.
    Point2i mouse_get_position() const override { return Input::get_singleton()->get_mouse_position(); }
    BitField<MouseButtonMask> mouse_get_button_state() const override { return Input::get_singleton()->get_mouse_button_mask(); }
    DisplayServerEnums::WindowID create_sub_window(DisplayServerEnums::WindowMode, DisplayServerEnums::VSyncMode,
            uint32_t, const Rect2i &, bool, DisplayServerEnums::WindowID) override {
        return DisplayServerEnums::INVALID_WINDOW_ID;
    }
    int get_screen_count() const override { return 1; }
    Size2i screen_get_size(int = DisplayServerEnums::SCREEN_OF_MAIN_WINDOW) const override { return virtual_size; }
    Rect2i screen_get_usable_rect(int = DisplayServerEnums::SCREEN_OF_MAIN_WINDOW) const override { return Rect2i(Point2i(), virtual_size); }
    Size2i window_get_size(DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) const override { return virtual_size; }
    void window_set_size(const Size2i size, DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) override { virtual_size = size; }
    DisplayServerEnums::WindowMode window_get_mode(DisplayServerEnums::WindowID = DisplayServerEnums::MAIN_WINDOW_ID) const override { return DisplayServerEnums::WINDOW_MODE_WINDOWED; }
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
        DoraGodotIME::set_position(int(rect.position.x), int(rect.position.y)); DoraGodotIME::set_active(true);
    }
    void virtual_keyboard_hide() override { DoraGodotIME::set_active(false); }
};
