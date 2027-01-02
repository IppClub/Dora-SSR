-- Production packaging uses the same standalone xmake builders as maintainers.
-- Pass the host import library to both Windows renderer builds.
function main(target, staging, stage_directory)
    import("lib.detect.find_tool")
    import("core.base.json")
    import("core.project.config")
    local root = os.projectdir()
    local platform = target:plat() == "iphoneos" and "ios" or target:plat()
    if staging and not config.get("dora_godot_runtime") then
        local bundle = not stage_directory and target:data("xcode.bundle.rootdir")
        local assets = stage_directory or (bundle and target:data("xcode.bundle.resourcesdir") or path.join(target:targetdir(), "Assets"))
        local changed = false
        for _, name in ipairs({"libdora_godot.dylib", "libdora_godot.so", "dora_godot.dll", "OpenGL/dora_godot.dll", "OpenGL/GodotRuntimeNotices", "GodotRuntimeNotices", "Frameworks/DoraGodot.framework"}) do
            local file = path.join(assets, name)
            if os.exists(file) then os.rm(file); changed = true end
        end
        if bundle and changed then os.tryrm(target:dependfile(path.absolute(bundle))) end
        return
    end
    local args = {"lua", path.join(root, "Tools/Godot/build_component.lua"),
        "--platform", platform, "--arch", target:arch(), "--mode", config.mode()}
    local runtime = os.getenv("DORA_GODOT_RUNTIME_DIR")
    if runtime and runtime ~= "" then table.join2(args, {"--runtime-package", runtime}) end
    if platform == "windows" then
        table.join2(args, {"--windows-backend", config.get("dora_godot_windows_backend") or "dual"})
        if config.get("dora_godot_mesa_libs") then table.join2(args, {"--mesa-libs", config.get("dora_godot_mesa_libs")}) end
    end
    if platform == "ios" then
        table.join2(args, {"--device", config.get("appledev") == "simulator" and "simulator" or "device"})
    end
    local output = path.join(root, "build/godot-component/receipts", platform,
        target:arch(), config.mode(), (platform == "windows" and config.get("dora_godot_windows_backend") or config.get("appledev") or "host"), stage_directory and "run-assets.json" or staging and "stage.json" or "build.json")
    table.join2(args, {"--output", output})
    if staging then
        local bundle = not stage_directory and target:data("xcode.bundle.rootdir")
        local assets = stage_directory or (bundle and target:data("xcode.bundle.resourcesdir") or path.join(target:targetdir(), "Assets"))
        table.join2(args, {"--stage-only", "--stage", path.absolute(assets)})
    end
    local envs = {DORA_XMAKE = os.programfile()}
    if platform == "windows" then
        envs.DORA_JOLT_IMPLIB = path.absolute(path.join(target:dep("dora-jolt"):targetdir(), "libDoraJolt.dll.a"))
        envs.DORA_LLVM_MINGW = config.get("sdk")
    end
    os.vrunv(os.programfile(),
        args, {curdir = root, envs = envs})
    local receipt = json.loadfile(output)
    if staging and not stage_directory and receipt.staged_changed and target:data("xcode.bundle.rootdir") then
        -- A new runtime must invalidate the cached bundle signature, even if
        -- the executable and installfiles did not change.
        os.tryrm(target:dependfile(path.absolute(target:data("xcode.bundle.rootdir"))))
    end
end
