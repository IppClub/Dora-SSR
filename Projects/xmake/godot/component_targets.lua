if is_plat("macosx", "iphoneos", "linux", "windows") then
    target("godot-component")
        set_kind(os.getenv("XMAKE_IN_PROJECT_GENERATOR") and "binary" or "phony")
        set_default(false)
        set_group("godot/runtime")
        if is_plat("windows") then add_deps("dora-jolt", {inherit = false}) end
        on_build(function (target)
            import("Projects.xmake.godot.component", {rootdir = os.projectdir()})(target, false)
        end)
    target_end()
    rule("dora.godot-component")
        before_build(function (target)
            local component = import("Projects.xmake.godot.component", {rootdir = os.projectdir()})
            component(target, true)
            local run_assets = os.getenv("DORA_NATIVE_RUN_ASSET_DIR")
            if run_assets and run_assets ~= "" then component(target, true, run_assets) end
        end)
        on_config(function (target)
            import("core.project.config")
            if config.get("dora_godot_runtime") and target:is_plat("linux", "windows") and not (target:is_plat("windows") and config.get("dora_godot_windows_backend") == "dual") then
                target:set("runenv", "DORA_GODOT_LIBRARY", os.getenv("DORA_GODOT_LIBRARY") or path.absolute(path.join(target:targetdir(), "Assets",
                    target:is_plat("windows") and "dora_godot.dll" or "libdora_godot.so")))
            end
        end)
    rule_end()
end
