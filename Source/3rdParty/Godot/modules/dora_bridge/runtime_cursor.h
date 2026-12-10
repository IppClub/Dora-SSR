#pragma once

#include "GodotBridgeIME.h"
#include "core/io/image.h"
#include "servers/display/display_server_enums.h"
#include <array>

namespace DoraGodotCursor {
struct CursorImage {
    PackedByteArray rgba8;
    uint32_t width = 0;
    uint32_t height = 0;
    uint32_t hotspot_x = 0;
    uint32_t hotspot_y = 0;
};

inline std::array<CursorImage, DisplayServerEnums::CURSOR_MAX> images;
inline DisplayServerEnums::CursorShape shape = DisplayServerEnums::CURSOR_ARROW;
inline uint64_t revision = 1;

inline void reset() {
    images = {};
    shape = DisplayServerEnums::CURSOR_ARROW;
    ++revision;
}

inline bool set_shape(DisplayServerEnums::CursorShape value) {
    ERR_FAIL_INDEX_V(value, DisplayServerEnums::CURSOR_MAX, false);
    if (shape == value) return false;
    shape = value;
    ++revision;
    return true;
}

inline bool set_image(DisplayServerEnums::CursorShape value, const Ref<Image> &source, const Vector2 &hotspot) {
    ERR_FAIL_INDEX_V(value, DisplayServerEnums::CURSOR_MAX, false);
    auto &cursor = images[value];
    if (source.is_null()) {
        if (cursor.rgba8.is_empty()) return false;
        cursor = {};
    } else {
        const auto size = source->get_size();
        ERR_FAIL_COND_V_MSG(!hotspot.is_finite() || hotspot.x < 0 || hotspot.y < 0 ||
                hotspot.x >= size.x || hotspot.y >= size.y, false, "Hotspot outside cursor image.");
        Ref<Image> image = source->duplicate();
        image->clear_mipmaps();
        image->convert(Image::FORMAT_RGBA8);
        cursor.rgba8 = image->get_data();
        cursor.width = size.x;
        cursor.height = size.y;
        cursor.hotspot_x = uint32_t(hotspot.x);
        cursor.hotspot_y = uint32_t(hotspot.y);
    }
    if (value != shape) return false;
    ++revision;
    return true;
}

inline DoraGodotCursorState snapshot() {
    const auto &cursor = images[shape];
    return {revision, uint32_t(shape), cursor.width, cursor.height,
        cursor.hotspot_x, cursor.hotspot_y, cursor.rgba8.is_empty() ? nullptr : cursor.rgba8.ptr()};
}
}
