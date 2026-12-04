#!/usr/bin/env python3
"""Exercise the production CLI launcher with captured pipes and a live child.

Windows + MinGW GCC: python test_cli_windows_spawn.py
--module-output also exports the same compiled Lua function for engine smoke tests.
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]
LUA = ROOT / "Source/3rdParty/Lua"
PREAMBLE = r'''
#include <windows.h>
#include <cstdio>
#include <string>
#include "lua.hpp"
#include "Other/utf8.h"
'''
DRIVER = r'''
extern "C" __declspec(dllexport) int luaopen_cli_spawn_test(lua_State* L) {
    lua_pushcfunction(L, cliLuaSpawn);
    return 1;
}
int wmain(int argc, wchar_t** argv) {
    if (argc != 2) return 2;
    if (std::wstring(argv[1]) == L"--child") {
        auto ready = _wfopen(L"ready", L"w");
        if (!ready) return 3;
        fprintf(ready, "%lu", GetCurrentProcessId());
        fclose(ready);
        for (int i = 0; i < 1500; ++i) {
            if (GetFileAttributesW(L"release") != INVALID_FILE_ATTRIBUTES) return 0;
            Sleep(20);
        }
        return 4;
    }
    auto L = luaL_newstate();
    luaL_openlibs(L);
    lua_newtable(L);
    lua_pushcfunction(L, cliLuaSpawn);
    lua_setfield(L, -2, "spawn");
    lua_setglobal(L, "CLI");
    // The input script lives in an ASCII temp directory; its strings are UTF-8.
    auto path = CodeCvt::utf16to8(std::u16string(
        reinterpret_cast<const char16_t*>(argv[1])));
    wchar_t before[32768], after[32768];
    GetCurrentDirectoryW(32768, before);
    int result = luaL_dofile(L, path.c_str());
    if (result) fprintf(stderr, "%s\n", lua_tostring(L, -1));
    GetCurrentDirectoryW(32768, after);
    if (std::wstring(before) != after) result = 5;
    lua_close(L);
    return result ? 1 : 0;
}
int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    wchar_t mode[] = L"--child";
    wchar_t* args[] = {nullptr, mode};
    return wmain(2, args);
}
'''


def production_function(source, signature):
    start = source.index(signature)
    return source[start:source.index("\n}", start) + 2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--module-output", type=Path)
    args = parser.parse_args()
    if os.name != "nt":
        print("SKIP: Windows-only CLI launcher")
        return
    cc, cxx = os.environ.get("CC", "gcc"), os.environ.get("CXX", "g++")
    application = (ROOT / "Source/Basic/Application.cpp").read_text(encoding="utf-8")
    native = "\n".join(production_function(application, signature) for signature in (
        "std::string cliGetString(lua_State* L, int index)",
        "int cliLuaSpawn(lua_State* L)",
    ))
    with tempfile.TemporaryDirectory(prefix="dora-cli-spawn-") as temporary:
        directory = Path(temporary)
        source = directory / "spawn.cpp"
        source.write_text(PREAMBLE + native + DRIVER, encoding="utf-8")
        subprocess.run([cc, "-c", "-O0", "-I", str(LUA),
                        *map(str, LUA.glob("*.c"))], cwd=directory, check=True)
        print("Compiled vendored Lua", flush=True)
        common = [cxx, "-std=c++17", "-Wall", "-Wextra", "-O0", "-I", str(LUA),
                  "-I", str(ROOT / "Source/3rdParty"), str(source),
                  str(ROOT / "Source/3rdParty/Other/utf8.cpp"),
                  *map(str, directory.glob("*.o")), "-static-libgcc", "-static-libstdc++"]
        executable = directory / "spawn.exe"
        subprocess.run([*common, "-municode", "-o", str(executable)], check=True)
        gui_child = directory / "gui-child.exe"
        subprocess.run([*common, "-municode", "-mwindows", "-o", str(gui_child)], check=True)
        print("Compiled production launcher and GUI child", flush=True)
        if args.module_output:
            args.module_output.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run([*common, "-shared", "-o", str(args.module_output.resolve())], check=True)
        # Unicode/spaces in both the executable path and the child's working dir.
        child_dir = directory / "启动 test"
        child_dir.mkdir()
        child_exe = child_dir / "child engine.exe"
        shutil.copyfile(gui_child, child_exe)
        script = directory / "test.lua"

        def invoke(command, cwd):
            script.write_text(f'print(CLI.spawn([[{command}]], [[{cwd}]]))\n', encoding="utf-8")
            return subprocess.run([str(executable), str(script)], capture_output=True,
                                  text=True, check=True, timeout=10)

        try:
            result = invoke(f'"{child_exe}" --child', child_dir)
            assert result.stdout.strip() == "0", result
            deadline = time.monotonic() + 3
            while (not (child_dir / "ready").exists() or not (child_dir / "ready").read_text()) and time.monotonic() < deadline:
                time.sleep(0.02)
            assert (child_dir / "ready").exists(), "Child did not start in requested cwd"
            # Output capture completed while the long-lived child is still waiting.
            assert not (child_dir / "release").exists()
            assert invoke(f'"{child_dir / "missing.exe"}"', child_dir).stdout.strip() != "0"
            assert invoke(f'"{child_exe}" --child', child_dir / "missing").stdout.strip() != "0"
        finally:
            (child_dir / "release").touch()
            # Clean up the child even when an assertion or captured call failed.
            import ctypes
            kernel = ctypes.WinDLL("kernel32", use_last_error=True)
            kernel.OpenProcess.restype = ctypes.c_void_p
            kernel.WaitForSingleObject.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
            kernel.CloseHandle.argtypes = [ctypes.c_void_p]
            if (child_dir / "ready").exists() and (child_dir / "ready").read_text():
                handle = kernel.OpenProcess(0x00100000, False, int((child_dir / "ready").read_text()))
                if handle:
                    try:
                        assert kernel.WaitForSingleObject(handle, 3000) == 0, "Child did not exit"
                    finally:
                        kernel.CloseHandle(handle)
    print("PASS: captured pipes close with child alive; Unicode/spaces, cwd, and launch failures")


if __name__ == "__main__":
    main()
