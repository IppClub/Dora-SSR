#!/usr/bin/env python3
"""Compile the actual CLI filesystem functions and test their Lua API.

MSVC:   py Tools/Tests/test_cli_utf8_paths.py
MinGW:  py Tools/Tests/test_cli_utf8_paths.py --compiler mingw
--module-output exports the same functions for smoke tests in an installed Dora.
No engine service is needed for the regression suite.
"""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
LUA = ROOT / "Source/3rdParty/Lua"
FUNCTIONS = {
    "cwd": "cliLuaCwd", "absolute": "cliLuaAbsolute", "exists": "cliLuaExists",
    "isDir": "cliLuaIsDir", "isFile": "cliLuaIsFile", "mkdirs": "cliLuaMkdirs",
    "readFile": "cliLuaReadFile", "writeFile": "cliLuaWriteFile",
    "listDir": "cliLuaListDir", "mtime": "cliLuaMTime",
}


def production_function(source, signature):
    start = source.index(signature)
    return source[start:source.index("\n}", start) + 2]


def lua_string(value):
    # Test fixture paths cannot contain a Lua long-string delimiter.
    return "[[" + str(value).replace("\\", "/") + "]]"


def compile_native(directory, application, compiler="msvc"):
    native = "\n".join(production_function(application, signature) for signature in (
        "std::string cliGetString(", "std::string cliPathString(",
        "fs::path cliAbsolutePath(", "void cliPushFileError(",
        *("int " + name + "(" for name in FUNCTIONS.values()),
    ))
    bindings = "\n".join(
        f'lua_pushcfunction(L, {function}); lua_setfield(L, -2, "{name}");'
        for name, function in FUNCTIONS.items())
    driver = r'''
extern "C" __declspec(dllexport) int luaopen_cli_utf8_paths(lua_State* L) {
    lua_newtable(L);
    BINDINGS
    return 1;
}
int main(int argc, char** argv) {
    if (argc != 2) return 2;
    auto L = luaL_newstate();
    luaL_openlibs(L);
    luaopen_cli_utf8_paths(L);
    lua_setglobal(L, "CLI");
    int result = luaL_dofile(L, argv[1]);
    if (result) fprintf(stderr, "%s\n", lua_tostring(L, -1));
    lua_close(L);
    return result ? 1 : 0;
}
'''.replace("BINDINGS", bindings)
    preamble = ('#include <filesystem>\n#include <fstream>\n#include <string>\n'
                '#include <iterator>\n#include <cstdio>\n#include "lua.hpp"\n'
                'namespace fs = std::filesystem;\n#define s_cast static_cast\n')
    source = directory / "paths.cpp"
    source.write_text(preamble + native + driver, encoding="utf-8")
    if compiler == "mingw":
        cc, cxx = os.environ.get("CC", "gcc"), os.environ.get("CXX", "g++")
        subprocess.run([cc, "-std=gnu11", "-O0", "-c", "-I", str(LUA),
                        *map(str, LUA.glob("*.c"))], cwd=directory, check=True)
        common = [cxx, "-std=c++20", "-O0", "-I", str(LUA), str(source),
                  *map(str, directory.glob("*.o")), "-static-libgcc", "-static-libstdc++"]
        subprocess.run([*common, "-o", "paths.exe"], cwd=directory, check=True)
        subprocess.run([*common, "-shared", "-o", "paths.dll"], cwd=directory, check=True)
        return directory / "paths.exe", directory / "paths.dll"
    vswhere = Path(os.environ.get("ProgramFiles(x86)", r"C:\Program Files (x86)")) / (
        "Microsoft Visual Studio/Installer/vswhere.exe")
    installation = subprocess.check_output([
        str(vswhere), "-latest", "-products", "*", "-requires",
        "Microsoft.VisualStudio.Component.VC.Tools.x86.x64", "-property", "installationPath"
    ], text=True).strip()
    if not installation:
        raise RuntimeError("MSVC x64 Build Tools are required")
    vcvars = Path(installation) / "VC/Auxiliary/Build/vcvars64.bat"
    batch = directory / "compile.cmd"
    batch.write_text(
        f'@echo off\ncall "{vcvars}" >nul\nif errorlevel 1 exit /b 1\n'
        + subprocess.list2cmdline([
            "cl", "/nologo", "/utf-8", "/MD", "/TC", "/c", "/Od",
            "/D_CRT_SECURE_NO_WARNINGS", "/I" + str(LUA), *map(str, LUA.glob("*.c"))])
        + '\nif errorlevel 1 exit /b 1\n'
        + subprocess.list2cmdline([
            "cl", "/nologo", "/utf-8", "/MD", "/std:c++20", "/EHsc", "/c",
            "/D_CRT_SECURE_NO_WARNINGS", "/I" + str(LUA), str(source)])
        + '\nif errorlevel 1 exit /b 1\n'
        + 'link /nologo *.obj /out:paths.exe\nif errorlevel 1 exit /b 1\n'
        + 'link /nologo /dll *.obj /out:paths.dll\n', encoding="utf-8")
    subprocess.run(["cmd.exe", "/d", "/c", str(batch)], cwd=directory, check=True)
    return directory / "paths.exe", directory / "paths.dll"


SCENARIO = r'''
local function normalized(path) return path:gsub("\\", "/") end
assert(normalized(CLI.cwd()) == project, "cwd must return UTF-8")
assert(normalized(CLI.absolute("child/../文件.txt")) == project .. "/文件.txt")
assert(normalized(CLI.absolute("child/../文件.txt", project)) == project .. "/文件.txt")
assert(normalized(CLI.absolute(project)) == project)
assert(CLI.exists(project) and CLI.isDir(project) and not CLI.isFile(project))
local folder = project .. "/目录/子目录"
assert(CLI.mkdirs(folder))
assert(CLI.mkdirs(folder)) -- An existing directory remains a success.
assert(CLI.isDir(folder))
local file = folder .. "/文件.txt"
local payload = "内容" .. string.char(0) .. "end"
assert(CLI.writeFile(file, payload))
assert(CLI.exists(file) and CLI.isFile(file) and not CLI.isDir(file))
assert(CLI.readFile(file) == payload, "binary contents must round-trip")
assert(CLI.mtime(file) ~= 0)
local entries = CLI.listDir(folder)
assert(#entries == 1 and entries[1].name == "文件.txt")
assert(normalized(entries[1].path) == file)
assert(entries[1].isFile and not entries[1].isDir and not entries[1].isLink)
local missing = folder .. "/不存在"
assert(not CLI.exists(missing) and not CLI.isFile(missing) and not CLI.isDir(missing))
assert(#CLI.listDir(missing) == 0 and CLI.mtime(missing) == 0)
local content, message = CLI.readFile(missing)
assert(content == nil and type(message) == "string")
assert(message == "failed to read file: " .. missing)
local ok, err = CLI.writeFile(folder, "cannot write a directory")
assert(ok == false and type(err) == "string")
assert(normalized(err) == "failed to write file: " .. folder)
ok, err = CLI.mkdirs(file .. "/child")
assert(ok == false and type(err) == "string")
print("PASS: cwd, absolute, stat, mkdir, binary I/O, listing, mtime, failure results")
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", choices=("msvc", "mingw"), default="msvc")
    parser.add_argument("--module-output", type=Path)
    args = parser.parse_args()
    if os.name != "nt":
        print("SKIP: this regression targets Windows path conversion")
        return
    application = (ROOT / "Source/Basic/Application.cpp").read_text(encoding="utf-8")
    with tempfile.TemporaryDirectory(prefix="dora-cli-paths-") as temporary:
        directory = Path(temporary)
        executable, module = compile_native(directory, application, args.compiler)
        script = directory / "test.lua"
        for name in ("ascii", "with space", "中文", "中文父目录/ascii"):
            project = directory / name
            project.mkdir(parents=True)
            script.write_text("local project = " + lua_string(project) + "\n" + SCENARIO,
                              encoding="utf-8")
            result = subprocess.run([str(executable), str(script)], cwd=project,
                                    capture_output=True, timeout=20)
            if result.returncode:
                raise AssertionError(result.stderr.decode("utf-8", errors="replace"))
            assert result.stdout.startswith(b"PASS:"), result.stdout
            # A self-consistent encoding bug must not write to a mojibake path.
            assert (project / "目录/子目录/文件.txt").read_bytes() == "内容\0end".encode("utf-8")
            print(f"PASS [{args.compiler}]:", name)
        if args.module_output:
            import shutil
            args.module_output.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(module, args.module_output)


if __name__ == "__main__":
    main()
