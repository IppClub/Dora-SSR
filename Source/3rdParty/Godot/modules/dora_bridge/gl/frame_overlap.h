#pragma once
#include <cstdlib>
#include <cstring>

namespace DoraGL {
// Read once per transport. Desktop drivers retain the conservative default.
inline bool frame_overlap() {
    const char *value=std::getenv("DORA_GODOT_GL_OVERLAP");
    if (value && std::strcmp(value,"1")==0) return true;
    if (value && std::strcmp(value,"0")==0) return false;
#ifdef ANDROID_ENABLED
    return true;
#else
    return false;
#endif
}
}
