// The display driver belongs to Dora. Godot chooses the scene renderer once,
// after loading settings and before Main::setup2 creates the rendering servers.
#pragma once
#include "runtime_log.h"
#include "core/config/project_settings.h"
#include "core/io/config_file.h"
#include "core/os/os.h"
#include <cstring>

namespace DoraGodotRenderer {
inline String override_method(const DoraGodotConfig *config) {
    if (config->size >= sizeof(DoraGodotRendererConfig)) {
        const char *method = reinterpret_cast<const DoraGodotRendererConfig *>(config)->rendering_method;
        if (method && std::strcmp(method, "auto") != 0) return String::utf8(method);
    }
    return String();
}

inline String requested(const DoraGodotConfig *config) {
    const String method = override_method(config);
    if (!method.is_empty()) return method;
    return GLOBAL_GET("rendering/renderer/rendering_method");
}

inline void select_method(const DoraGodotConfig *config) {
    OS *os = OS::get_singleton();
    const String driver = os->get_current_rendering_driver_name();
    const String method = requested(config);
#ifdef ANDROID_ENABLED
    if (driver=="vulkan") {
        os->set_current_rendering_method("mobile", OS::RenderingSource::RENDERING_SOURCE_PROJECT_SETTING);
        return;
    }
#endif
    const String selected = driver.begins_with("opengl") ? "gl_compatibility" :
            (method == "forward_plus" ? "forward_plus" : "mobile");
    os->set_current_rendering_method(selected, OS::RenderingSource::RENDERING_SOURCE_PROJECT_SETTING);
}

// Service startup uses a disposable project to avoid running user code. Copy
// only renderer keys; Godot resolves feature overrides just as on direct boot.
inline void select_for_service(const DoraGodotConfig *request) {
    if (OS::get_singleton()->get_current_rendering_driver_name().begins_with("opengl") ||
            !override_method(request).is_empty()) {
        select_method(request);
        return;
    }
    Ref<ConfigFile> config;
    config.instantiate();
    const String file = String::utf8(request->project_path).path_join("project.godot");
    if (FileAccess::exists(file) && config->load(file) == OK && config->has_section("rendering")) {
        for (const String &key : config->get_section_keys("rendering")) {
            if (key == "renderer/rendering_method" || key.begins_with("renderer/rendering_method.")) {
                ProjectSettings::get_singleton()->set_setting("rendering/" + key, config->get_value("rendering", key));
            }
        }
    }
    select_method(request);
}

// A retained device cannot change its renderer when only the SceneTree is
// replaced. Preserve the existing playable fallback, but never do it silently.
inline void report(const DoraGodotConfig *config) {
    const String method = requested(config);
    const String active = OS::get_singleton()->get_current_rendering_method();
    const String driver = OS::get_singleton()->get_current_rendering_driver_name();
    DoraGodotLog::renderer(std::string(active.utf8().get_data()) + "\n" + method.left(48).utf8().get_data());
    print_line(vformat("DORA_GODOT_RENDERER requested=%s active=%s driver=%s", method, active, driver));
    if (method == active) return;

    String hint;
    if (method != "mobile" && method != "forward_plus" && method != "gl_compatibility") {
        hint = "Set rendering/renderer/rendering_method to forward_plus, mobile or gl_compatibility and restart Dora.";
    } else if (active != "gl_compatibility" && method != "gl_compatibility") {
        hint = "Restart Dora and open this project first to change the Godot rendering method.";
    } else {
#ifdef WINDOWS_ENABLED
        hint = method == "gl_compatibility" ?
                "Select OpenGL in Window Settings and restart Dora (--renderer opengl)." :
                "Select D3D12 in Window Settings and restart Dora (--renderer d3d12).";
#else
        hint = method == "gl_compatibility" ?
                "Use an OpenGL build for Compatibility or change the project rendering method and restart Dora." :
                "Use a Metal or D3D12 build for Forward+ or Mobile, or set the project to Compatibility and restart Dora.";
#endif
    }
    const auto label = [](const String &value) -> String {
        if (value == "forward_plus") return "Forward+";
        if (value == "mobile") return "Mobile";
        if (value == "gl_compatibility") return "Compatibility";
        return value.left(48);
    };
    const String message = vformat("[Renderer] Requested %s, running %s on %s. %s", label(method), label(active), driver, hint);
    DoraGodotLog::append(DORA_GODOT_LOG_WARNING, message.utf8().get_data());
}
}
