target("dora-jolt")
    set_kind("static")
    set_default(false)
    set_languages("cxx20")
    add_rules("mode.debug", "mode.release")
    add_includedirs(path.join(os.projectdir(), "Source/3rdParty/Godot/thirdparty/jolt_physics"))
    add_files(path.join(os.projectdir(), "Source/Physics/JoltSources.cpp"), path.join(os.projectdir(), "Source/Physics/JoltBridge.cpp"))
    if has_config("dora_godot_runtime") then
        add_defines("JPH_SHARED_LIBRARY", "JPH_BUILD_SHARED_LIBRARY")
    end
    if is_plat("linux", "android", "windows", "mingw") and is_arch("x86_64", "x64") then
        add_cxxflags("-march=x86-64", "-msse4.2", {force = true})
    end
    add_cxxflags("-frtti", "-fno-exceptions", "-ffp-contract=off", {force = true})
    if is_plat("windows", "mingw") then
        set_runtimes("MINGW")
        add_defines("NOMINMAX")
        if has_config("dora_godot_runtime") then
            after_build(function (target)
                import("Projects.xmake.windows_jolt", {rootdir = os.projectdir(), anonymous = true})(target)
            end)
        end
    elseif is_plat("macosx", "iphoneos") then
        set_toolchains("xcode", {target_minver = is_plat("macosx") and "12.0" or "13.0"})
    end
target_end()
