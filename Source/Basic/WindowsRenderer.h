// Copyright (c) 2026 Dora SSR contributors. MIT license.
#pragma once

#include <filesystem>
#include <fstream>
#include <optional>
#include <string>
#include <string_view>

namespace Dora::WindowsRenderer {
enum class Choice { Auto, D3D12, OpenGL };

inline const char* name(Choice value) {
    switch (value) {
        case Choice::D3D12: return "d3d12";
        case Choice::OpenGL: return "opengl";
        default: return "auto";
    }
}

inline std::optional<Choice> parse(std::string_view value) {
    if (value == "auto") return Choice::Auto;
    if (value == "d3d12") return Choice::D3D12;
    if (value == "opengl" || value == "wgl") return Choice::OpenGL;
    return std::nullopt;
}

inline std::optional<Choice> overrideChoice;

inline bool parseArguments(int argc, char* argv[]) {
    for (int i = 1; i < argc; ++i) {
        std::string_view arg(argv[i]);
        if (arg == "--") break;
        if (arg == "--asset") { ++i; continue; }
        if (arg == "--renderer") {
            if (++i == argc) return false;
            arg = argv[i];
        } else if (arg.substr(0, 11) == "--renderer=") {
            arg.remove_prefix(11);
        } else continue;
        overrideChoice = parse(arg);
        if (!overrideChoice) return false;
    }
    return true;
}

inline std::filesystem::path settingsFile(const std::string& directory) {
    return std::filesystem::u8path(directory) / "renderer.txt";
}

// The native panel and the embedded IDE edit the same next-launch preference.
inline std::optional<Choice> preference;

inline Choice load(const std::string& directory) {
    if (preference) return *preference;
    std::ifstream input(settingsFile(directory));
    std::string value;
    input >> value;
    preference = parse(value).value_or(Choice::Auto);
    return *preference;
}

inline bool save(const std::string& directory, Choice value) {
    std::ofstream output(settingsFile(directory));
    output << name(value) << '\n';
    output.close();
    if (!output.good()) return false;
    preference = value;
    return true;
}
} // namespace Dora::WindowsRenderer
