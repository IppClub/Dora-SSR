// Copyright (c) 2026 Dora SSR contributors. MIT license.
#pragma once

#include "sqlite3.h"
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

#if defined(_WIN32) && !defined(DORA_AS_LIB)
bool restart(Choice choice);
#endif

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

// bgfx starts before Lua and the logic-thread DB worker. Read the same Config
// row without creating a database. Entry owns all writes through Config.
inline Choice startupPreference = Choice::Auto;

inline Choice load(const std::string& directory) {
    auto root = std::filesystem::u8path(directory);
    const auto file = (root / "dora.db").u8string();
    sqlite3* db = nullptr;
    std::optional<Choice> saved;
    if (sqlite3_open_v2(reinterpret_cast<const char*>(file.c_str()), &db, SQLITE_OPEN_READONLY, nullptr) == SQLITE_OK) {
        sqlite3_busy_timeout(db, 500);
        sqlite3_stmt* statement = nullptr;
        const char* sql = "SELECT value_str FROM Config WHERE name='windowsRenderer'";
        if (sqlite3_prepare_v2(db, sql, -1, &statement, nullptr) == SQLITE_OK && sqlite3_step(statement) == SQLITE_ROW) {
            const auto* value = sqlite3_column_text(statement, 0);
            saved = value ? parse(reinterpret_cast<const char*>(value)).value_or(Choice::Auto) : Choice::Auto;
        }
        sqlite3_finalize(statement);
    }
    if (db) sqlite3_close(db);
    if (saved) return *saved;
    // One-way migration: Entry seeds missing rows from the old preference.
    std::ifstream legacy(root / "renderer.txt");
    std::string value;
    legacy >> value;
    return parse(value).value_or(Choice::Auto);
}
} // namespace Dora::WindowsRenderer
