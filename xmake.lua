set_project("Dora-SSR")
set_version("1.10.4")
set_xmakever("3.0.0")

set_allowedmodes("debug", "release")
set_defaultmode("debug")
set_defaultarchs("windows|x64")
set_allowedplats("macosx", "iphoneos", "linux", "windows", "android", "wasm", "mingw")
set_policy("build.fence", true)
set_policy("run.autobuild", true)

if is_plat("windows", "mingw") then
    if is_plat("windows") then set_config("toolchain", "mingw", {force = true}) end
    local sdk = os.getenv("DORA_LLVM_MINGW")
    if sdk then set_config("sdk", sdk) end
    local prefix = is_arch("arm64") and "aarch64" or is_arch("x86") and "i686" or "x86_64"
    local cross = prefix .. "-w64-mingw32-"
    set_config("cross", cross)
    set_toolchains("mingw", {mingw = sdk or get_config("sdk"), cross = cross})
elseif is_plat("macosx") then
    set_config("target_minver", "12.0")
elseif is_plat("iphoneos") then
    set_config("target_minver", "13.0")
elseif is_plat("android") then
    set_config("ndk_sdkver", "28")
end

add_repositories("dora-packages Projects/xmake/packages")

includes("Projects/xmake/options.lua")
includes("Projects/xmake/web/options.lua")
-- Small host-only contracts must not configure unrelated Rust/Go packages.
if has_config("dora_host_tools_only") then
    includes("Projects/xmake/rules/generated_lua.lua")
    return
end
-- Standalone runtime builds require C/C++ and Python, not Dora's Go/Rust tools.
if has_config("dora_godot_standalone") then
    if is_plat("wasm") then
        includes("Projects/xmake/dependencies/host_tools.lua")
    end
    includes("Projects/xmake/godot/targets.lua")
    return
end
-- The standalone component uses the mingw platform. The host uses the
-- Windows platform with the same LLVM-MinGW compiler and C++ runtime.
if is_plat("mingw") then
    includes("Projects/xmake/godot/targets.lua")
    return
end
if is_plat("iphoneos") and (get_config("dora_ios_sign_identity") or "-") == "-" then
    set_config("xcode_codesign_identity", false)
end
includes("Projects/xmake/dependencies/host_tools.lua")
includes("Projects/xmake/dependencies/native_runtime.lua")
includes("Projects/xmake/dependencies/vendor.lua")
includes("Projects/xmake/godot/targets.lua")
includes("Projects/xmake/rules/generated_lua.lua")
if is_plat("wasm") then
    includes("Projects/xmake/web/targets.lua")
else
    includes("Projects/xmake/godot/component_targets.lua")
    includes("Projects/xmake/engine.lua")
end
includes("Projects/xmake/tasks/doctor.lua")
includes("Projects/xmake/tasks/audit.lua")
includes("Projects/xmake/tasks/package.lua")
includes("Projects/xmake/tasks/android.lua")
includes("Projects/xmake/tasks/web.lua")
includes("Projects/xmake/tasks/native.lua")
includes("Projects/xmake/tasks/test.lua")
includes("Projects/xmake/tasks/tools.lua")
includes("Projects/xmake/tasks/wa.lua")

target("dora-build-info")
    -- xmake 3.1.1's Xcode generator only models static/shared/binary
    -- products. This metadata-only kind is used while generating IDE files;
    -- the generated build phase starts a fresh xmake process, where the
    -- target keeps its real phony semantics.
    set_kind(os.getenv("XMAKE_IN_PROJECT_GENERATOR") and "binary" or "phony")
    set_default(false)
    on_build(function ()
        import("core.project.config")
        import("lib.detect.find_tool")
        cprint("${bright}Dora-SSR xmake configuration${clear}")
        local tool = assert(find_tool("xmake", {force = true, check = function () return true end}), "xmake not found")
        local version = os.iorunv(tool.program, {"--version"}):match("([^\r\n]+)")
        cprint("  xmake: %s", version)
        cprint("  platform: %s", config.plat() or "not configured")
        cprint("  architecture: %s", config.arch() or "not configured")
        cprint("  mode: %s", config.mode() or "not configured")
    end)
target_end()
