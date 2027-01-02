local function stage_godot_runtime(runtime_dir, asset_root, expected_library, required_architectures, api)
    if not runtime_dir or runtime_dir == "" then return end
    local ensure = api.ensure
    local json = api.json
    local os = api.os
    local path = api.path
    local projectdir = os.projectdir()
    local runtime = path.absolute(runtime_dir, projectdir)
    local manifest_file = path.join(runtime, "manifest.json")
    ensure(os.isdir(runtime) and os.isfile(manifest_file),
        "Godot runtime package must contain manifest.json: " .. runtime)
    os.vrunv(os.programfile(), {
        "lua", path.join(projectdir, "Tools/Godot/verify_package.lua"), runtime
    }, {curdir = projectdir})

    local manifest = json.loadfile(manifest_file)
    ensure(manifest.package_format == "dora-godot-runtime"
        and manifest.package_version == 1 and manifest.bridge_abi == 1
        and manifest.godot_version == "4.8-stable",
        "unsupported Godot runtime package metadata")
    ensure(manifest.library == expected_library,
        "Godot runtime library does not match package platform: " .. tostring(manifest.library))
    if required_architectures then
        local present = {}
        for _, architecture in ipairs(manifest.architectures or {}) do present[architecture] = true end
        for _, architecture in ipairs(required_architectures) do
            ensure(present[architecture], "Godot runtime is missing required architecture: " .. architecture)
        end
    end
    ensure(type(manifest.licenses) == "table" and #manifest.licenses > 0,
        "Godot runtime package has no license inventory")

    os.mkdir(asset_root)
    os.cp(path.join(runtime, manifest.library), path.join(asset_root, manifest.library))
    local notices = path.join(asset_root, "GodotRuntimeNotices")
    os.rm(notices)
    os.mkdir(notices)
    os.cp(manifest_file, path.join(notices, "manifest.json"))
    for relative, _ in pairs(manifest.artifacts) do
        if relative ~= manifest.library then
            local source = path.join(runtime, relative)
            local destination = path.join(notices, relative)
            ensure(os.isfile(source), "missing Godot runtime artifact: " .. relative)
            os.mkdir(path.directory(destination))
            os.cp(source, destination)
        end
    end
    api.cprint("${green}Godot runtime staged: %s${clear}", path.join(asset_root, manifest.library))
end

local function package_macos(mode, arch, api)
    local ensure = api.ensure
    local cprint = api.cprint
    local os = api.os
    local path = api.path
    ensure(os.host() == "macosx", "macOS packaging requires a macOS host")
    ensure(arch == "arm64" or arch == "x86_64" or arch == "universal",
        "macOS packaging architecture must be arm64, x86_64 or universal")

    local projectdir = os.projectdir()
    local xmake = os.programfile()
    local apps = {}
    local build_architectures = arch == "universal" and {"arm64", "x86_64"} or {arch}
    for _, build_arch in ipairs(build_architectures) do
        cprint("${bright}building macOS %s %s with xmake${clear}", build_arch, mode)
        os.vrunv(xmake, {"f", "-P", projectdir, "-y", "-p", "macosx", "-a", build_arch, "-m", mode,
            "--dora_godot_runtime=" .. (api.godot_runtime and "y" or "n")}, {
            curdir = projectdir
        })
        os.vrunv(xmake, {"build", "-P", projectdir, "Dora"}, {curdir = projectdir,
            envs = {DORA_GODOT_RUNTIME_DIR = api.godot_override or ""}})
        local app = path.join(projectdir, "build/macosx", build_arch, mode, "Dora.app")
        ensure(os.isdir(app), "missing xmake macOS output: " .. app)
        apps[build_arch] = app
    end

    local package_dir = arch == "universal"
        and path.join(projectdir, "build/package/macosx", mode)
        or path.join(projectdir, "build/package/macosx", arch, mode)
    local packaged_app = path.join(package_dir, "Dora.app")
    os.rm(package_dir)
    os.mkdir(package_dir)
    os.vrunv("ditto", {apps[build_architectures[1]], packaged_app})

    local relative_binary = "Contents/MacOS/Dora"
    local packaged_binary = path.join(packaged_app, relative_binary)
    if arch == "universal" then
        local arm64_binary = path.join(apps.arm64, relative_binary)
        local x86_64_binary = path.join(apps.x86_64, relative_binary)
        os.vrunv("lipo", {
            "-create", arm64_binary, x86_64_binary, "-output", packaged_binary
        })
    end

    local resources = path.join(packaged_app, "Contents/Resources")
    local library = "libdora_godot.dylib"
    if api.godot_runtime and arch == "universal" and not api.godot_override then
        -- Both thin packages have already passed build_component verification.
        -- Seal the combined dylib so the inventory describes the shipped bytes.
        local combined = path.join(package_dir, library)
        os.vrunv("lipo", {"-create", path.join(apps.arm64, "Contents/Resources", library),
            path.join(apps.x86_64, "Contents/Resources", library), "-output", combined})
        os.vrunv("codesign", {"--force", "--sign", "-", combined})
        os.vrunv(xmake, {"lua", path.join(projectdir, "Tools/Godot/package_runtime.lua"),
            "--source", path.join(projectdir, "Source/3rdParty/Godot"), "--library", combined,
            "--output", api.godot_runtime, "--build-target", "template_" .. mode,
            "--architecture", "arm64", "--architecture", "x86_64", "--graphics-backend", "metal+cgl"})
        os.rm(combined)
    end
    stage_godot_runtime(api.godot_runtime, resources, library, build_architectures, api)
    for _, slice in ipairs(build_architectures) do
        os.vrunv("lipo", {packaged_binary, "-verify_arch", slice})
        if api.godot_runtime then
            local dylib = path.join(resources, library)
            os.vrunv("lipo", {dylib, "-verify_arch", slice})
            local symbols = os.iorunv("nm", {"-arch", slice, "-gUj", dylib})
            local backend = slice == "arm64" and "metal" or "gl"
            ensure(symbols:find("_dora_godot_get_" .. backend .. "_targets_api", 1, true),
                "missing Godot " .. backend .. " bridge for " .. slice)
        end
    end

    -- Replacing the executable invalidates the copied thin bundle signature.
    -- Ad-hoc signing keeps local/CI verification deterministic; distribution
    -- signing and notarization remain a separate release gate.
    os.vrunv("codesign", {"--force", "--deep", "--sign", "-", packaged_app})
    os.vrunv("codesign", {"--verify", "--deep", "--strict", "--verbose=2", packaged_app})
    os.vrunv("lipo", {"-info", packaged_binary})

    local zip = path.join(package_dir, "dora-ssr-macos-" .. arch .. ".zip")
    os.vrunv("ditto", {"-c", "-k", "--sequesterRsrc", "--keepParent", packaged_app, zip})
    ensure(os.isfile(zip), "macOS packaging completed without the expected zip: " .. zip)
    cprint("${green}macOS %s app: %s${clear}", arch, packaged_app)
    cprint("${green}macOS %s package: %s${clear}", arch, zip)
end

local function package_linux(mode, arch, api)
    local ensure = api.ensure
    local cprint = api.cprint
    local find_tool = api.find_tool
    local os = api.os
    local path = api.path
    ensure(os.host() == "linux", "Linux AppImage packaging requires a Linux host")
    ensure(arch == "x86_64" or arch == "arm64",
        "Linux AppImage architecture must be x86_64 or arm64")

    for _, name in ipairs({"curl", "patchelf"}) do
        ensure(find_tool(name), "Linux AppImage packaging requires " .. name)
    end
    -- Newer distro lddtree uses Python/pyelftools; prefer distro Python over
    -- hosted SDKs. Ubuntu 22.04 ships a shell lddtree that only accepts -V,
    -- not find_tool's default --version. -V also works with the Python one.
    local lddtree_envs = {PATH = "/usr/bin:/bin:" .. os.getenv("PATH")}
    local lddtree = ensure(find_tool("lddtree", {envs = lddtree_envs, force = true, check = {"-V"}}),
        "Linux AppImage packaging requires lddtree (pax-utils and system pyelftools)")

    local projectdir = os.projectdir()
    local xmake = os.programfile()
    local config_args = {"f", "-P", projectdir, "-y", "-p", "linux", "-a", arch, "-m", mode,
        "--dora_godot_runtime=" .. (api.godot_runtime and "y" or "n")}
    local host_arch = os.arch()
    if host_arch ~= arch and not (host_arch == "aarch64" and arch == "arm64") then
        table.insert(config_args, "--cross=" .. (arch == "x86_64"
            and "x86_64-linux-gnu-" or "aarch64-linux-gnu-"))
    end
    cprint("${bright}building Linux %s %s with xmake${clear}", arch, mode)
    os.vrunv(xmake, config_args, {curdir = projectdir})
    os.vrunv(xmake, {"build", "-P", projectdir, "Dora"}, {curdir = projectdir,
        envs = {DORA_GODOT_RUNTIME_DIR = api.godot_override or ""}})

    local binary = path.join(projectdir, "build/linux", arch, mode, "Dora")
    ensure(os.isfile(binary), "missing xmake Linux output: " .. binary)
    ensure(os.isfile(path.join(projectdir, "Assets/www/index.html"))
        or os.isfile(path.join(projectdir, "Assets/www/index.html.gz")),
        "missing Web IDE assets: build Tools/dora-dora first")

    local package_dir = path.join(projectdir, "build/package/linux", arch, mode)
    local appdir = path.join(package_dir, "AppDir")
    os.rm(package_dir)
    os.mkdir(path.join(appdir, "usr/bin"))
    os.mkdir(path.join(appdir, "usr/lib"))
    os.mkdir(path.join(appdir, "usr/share/dora-ssr"))

    local staged_binary = path.join(appdir, "usr/bin/dora-ssr")
    os.cp(binary, staged_binary)
    os.cp(path.join(projectdir, "Assets"), path.join(appdir, "usr/share/dora-ssr"))
    stage_godot_runtime(api.godot_runtime,
        path.join(appdir, "usr/share/dora-ssr/Assets"), "libdora_godot.so", {arch}, api)
    local wa_mod = path.join(projectdir, "Tools/dora-wa/wa.mod")
    if os.isfile(wa_mod) then
        local wa_assets = path.join(appdir, "usr/share/dora-ssr/Assets/dora-wa")
        os.mkdir(wa_assets)
        os.cp(wa_mod, wa_assets)
        local wa_vendor = path.join(projectdir, "Tools/dora-wa/vendor")
        if os.isdir(wa_vendor) then
            os.cp(wa_vendor, wa_assets)
        end
    end

    local dependency_roots = {[staged_binary] = true}
    local dependencies = os.iorunv(lddtree.program, {"-l", staged_binary}, {envs = lddtree_envs})
    if api.godot_runtime then
        local library = path.join(appdir, "usr/share/dora-ssr/Assets/libdora_godot.so")
        dependency_roots[library] = true
        dependencies = dependencies .. "\n" .. os.iorunv(lddtree.program, {"-l", library}, {envs = lddtree_envs})
    end
    for dependency in dependencies:gmatch("[^\r\n]+") do
        local name = path.filename(dependency)
        local system_runtime = name:find("^ld%-linux")
            or name:find("^libc%.so") or name:find("^libm%.so")
            or name:find("^libpthread") or name:find("^librt%.so")
            or name:find("^libdl%.so") or name:find("^libresolv%.so")
            or name:find("^libutil%.so") or name:find("^libnss_")
            -- Keep the target distribution's C++ runtime paired with its
            -- Mesa/LLVM graphics stack.  Bundling Ubuntu 22's libstdc++ or
            -- libgcc into an AppImage makes newer distributions load those
            -- older copies for system GPU libraries; Ubuntu 24 then aborts
            -- on missing GLIBCXX symbols before bgfx can create EGL.
            or name:find("^libstdc%+%+%.so") or name:find("^libgcc_s%.so")
        local graphics_runtime = name:find("^libGL") or name:find("^libEGL")
            or name:find("^libdrm") or name:find("^libgbm")
            or name:find("^libvulkan")
        if not dependency_roots[dependency] and not dependency:find("^linux%-vdso")
            and not system_runtime and not graphics_runtime then
            ensure(os.isfile(dependency), "unresolved runtime dependency: " .. dependency)
            os.cp(dependency, path.join(appdir, "usr/lib", name), {symlink = false})
        end
    end
    for _, pattern in ipairs({"libstdc++.so*", "libgcc_s.so*"}) do
        ensure(#os.files(path.join(appdir, "usr/lib", pattern)) == 0,
            "AppImage must use the target system C++ runtime: " .. pattern)
    end
    os.vrunv("patchelf", {"--set-rpath", "$ORIGIN/../lib", staged_binary})

    os.cp(path.join(projectdir, "Projects/packaging/appimage/AppRun"), appdir)
    os.cp(path.join(projectdir, "Projects/packaging/appimage/dora-ssr.desktop"), appdir)
    os.cp(path.join(projectdir, "Assets/Image/logo.png"),
        path.join(appdir, "dora-ssr.png"))
    os.vrunv("chmod", {"+x", path.join(appdir, "AppRun"), staged_binary})
    -- Shared folders can preserve owner-only modes on copied assets. The
    -- distributed AppDir must remain readable by a different local user.
    os.vrunv("chmod", {"-R", "a+rX", appdir})

    local target_tool_arch = arch == "arm64" and "aarch64" or "x86_64"
    local host_tool_arch
    if host_arch == "aarch64" or host_arch == "arm64" then
        host_tool_arch = "aarch64"
    elseif host_arch == "x86_64" then
        host_tool_arch = "x86_64"
    else
        ensure(false, "unsupported Linux packaging host architecture: " .. host_arch)
    end
    local tool_cache_dir = path.join(projectdir, "build/tools")
    local appimagetool = os.getenv("DORA_APPIMAGETOOL")
    if appimagetool and #appimagetool > 0 then
        appimagetool = path.absolute(appimagetool, projectdir)
        ensure(os.isfile(appimagetool),
            "DORA_APPIMAGETOOL does not name a file: " .. appimagetool)
        cprint("${bright}using AppImage tool override: %s${clear}", appimagetool)
    else
        appimagetool = path.join(tool_cache_dir,
            "appimagetool-" .. host_tool_arch .. ".AppImage")
        if not os.isfile(appimagetool) then
            os.mkdir(tool_cache_dir)
            local download = appimagetool .. ".download"
            os.rm(download)
            os.vrunv("curl", {
                "--fail", "--location", "--silent", "--show-error",
                "--retry", "4", "--retry-all-errors", "--retry-delay", "2",
                "-o", download,
                "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-"
                    .. host_tool_arch .. ".AppImage"
            })
            os.mv(download, appimagetool)
        end
    end
    os.vrunv("chmod", {"a+rx", appimagetool})
    local output = path.join(package_dir,
        "dora-ssr-linux-" .. target_tool_arch .. ".AppImage")
    local appimagetool_args = {"--appimage-extract-and-run"}
    local appimage_runtime = os.getenv("DORA_APPIMAGE_RUNTIME")
    if appimage_runtime and #appimage_runtime > 0 then
        appimage_runtime = path.absolute(appimage_runtime, projectdir)
        ensure(os.isfile(appimage_runtime),
            "DORA_APPIMAGE_RUNTIME does not name a file: " .. appimage_runtime)
        cprint("${bright}using AppImage runtime override: %s${clear}", appimage_runtime)
        table.insert(appimagetool_args, "--runtime-file")
        table.insert(appimagetool_args, appimage_runtime)
    end
    table.insert(appimagetool_args, appdir)
    table.insert(appimagetool_args, output)
    os.vrunv(appimagetool, appimagetool_args, {
        envs = {ARCH = target_tool_arch}
    })
    os.vrunv("chmod", {"+x", output})
    ensure(os.isfile(output), "AppImage packaging completed without the expected output")
    cprint("${green}Linux AppImage: %s${clear}", output)
end

local function package_windows(mode, arch, api)
    local ensure = api.ensure
    local cprint = api.cprint
    local find_tool = api.find_tool
    local os = api.os
    local path = api.path
    ensure(os.host() == "windows", "Windows ZIP packaging requires a Windows host")
    ensure(arch == "x64", "Windows packages support x64 only")
    if api.godot_runtime then
        ensure(arch == "x64", "Godot-enabled Windows packages require the verified x64 runtime")
    end

    local projectdir = os.projectdir()
    local xmake = os.programfile()
    local backend = api.backend
    local builddir = path.join(projectdir, "build/windows-host", backend)
    local config_env = {XMAKE_CONFIGDIR = path.join(projectdir, "build/windows-package-config", backend)}
    cprint("${bright}building Windows %s %s with xmake${clear}", arch, mode)
    local sdk = assert(os.getenv("DORA_LLVM_MINGW"), "Set DORA_LLVM_MINGW to the LLVM-MinGW UCRT SDK")
    os.vrunv(xmake, {"f", "-P", projectdir, "-y", "-p", "windows", "-a", arch, "-m", mode,
        "--toolchain=mingw", "--sdk=" .. sdk, "--cross=x86_64-w64-mingw32-",
        "--dora_godot_runtime=" .. (api.godot_runtime and "y" or "n"),
        "--dora_godot_windows_backend=" .. backend, "--builddir=" .. builddir}, {curdir = projectdir, envs = config_env})
    config_env.DORA_GODOT_RUNTIME_DIR = api.godot_override or ""
    os.vrunv(xmake, {"build", "-P", projectdir, "Dora"}, {curdir = projectdir, envs = config_env})

    local targetdir = path.join(builddir, "windows", arch, mode)
    local assets = path.join(projectdir, "Assets")
    local package_dir = path.join(projectdir, "build/package/windows", arch, mode, backend)
    local stage = path.join(package_dir, "stage")
    for _, name in ipairs({"Dora.exe", "wa.dll"}) do
        ensure(os.isfile(path.join(targetdir, name)), "missing Windows output: " .. name)
    end
    ensure(os.isfile(path.join(assets, "www/web-player/runtime.json"))
        or os.isfile(path.join(assets, "www/web-player/runtime.json.gz")),
        "missing Web Player runtime: build Tools/dora-dora first")

    os.rm(package_dir)
    os.mkdir(stage)
    for _, name in ipairs({"Dora.exe", "wa.dll"}) do
        os.cp(path.join(targetdir, name), path.join(stage, name))
    end
    os.cp(path.join(projectdir, "Projects/packaging/windows/RegisterDoraLinks.cmd"), stage)
    for _, name in ipairs({
        "www", "dora-wa", "Audio", "Doc", "Font", "Image",
        "gamecontrollerdb.txt", "LICENSES", "Script"
    }) do
        local source = path.join(assets, name)
        ensure(os.exists(source), "missing Windows package asset: " .. name)
        os.cp(source, path.join(stage, name))
    end
    if api.godot_runtime then
        local args = {"lua", path.join(projectdir, "Tools/Godot/build_component.lua"),
            "--platform", "windows", "--arch", arch, "--mode", mode,
            "--windows-backend", backend, "--stage-only", "--stage", stage}
        if api.godot_override then table.join2(args, {"--runtime-package", api.godot_override}) end
        os.vrunv(xmake, args, {curdir = projectdir})
    end
    local shader = "Shader/Love/varying.def.sc"
    ensure(os.isfile(path.join(assets, shader)), "missing Love shader varying definition")
    os.mkdir(path.join(stage, "Shader/Love"))
    os.cp(path.join(assets, shader), path.join(stage, shader))

    local wa_mod = path.join(projectdir, "Tools/dora-wa/wa.mod")
    local wa_vendor = path.join(projectdir, "Tools/dora-wa/vendor")
    ensure(os.isfile(wa_mod) and os.isdir(wa_vendor),
        "missing dora-wa module or vendor assets")
    os.cp(wa_mod, path.join(stage, "dora-wa/wa.mod"))
    os.cp(wa_vendor, path.join(stage, "dora-wa/vendor"))

    os.vrunv(os.programfile(), {"lua", path.join(projectdir, "Tools/WindowsPackage/package_windows.lua"),
        "--stage", stage, "--output", package_dir, "--backend", backend, "--format", api.format, "--mode", mode}, {curdir = projectdir})

end

task("app-package")
    set_category("plugin")
    set_menu {
        usage = "xmake app-package --platform=android|ios|web|linux|macosx|windows [--mode=debug|release]",
        description = "Build and package Dora through the platform-native packager",
        options = {
            {nil, "platform", "kv", nil, "Package platform: android, ios, web, linux, macosx or windows"},
            {nil, "arch", "kv", nil, "Target architecture (macOS: arm64, x86_64 or universal, default: both thin packages; iOS/Linux: arm64 or x86_64; Windows: x64)"},
            {nil, "mode", "kv", "debug", "Build mode: debug or release"},
            {nil, "format", "kv", nil, "Package format: Windows zip/msi/both, Android apk/aab, iOS zip/ipa"},
            {nil, "windows-backend", "kv", "dual", "Windows renderer: dual (default), d3d12 or wgl"},
            {nil, "appledev", "kv", "simulator", "iOS SDK: simulator or device"},
            {nil, "profile", "kv", nil, "Web profile: core, dora-preset or custom"},
            {nil, "godot-runtime", "kv", nil, "Override the default built Godot runtime with a verified matching package"},
            {nil, "without-godot", "k", nil, "Explicitly build a Dora-only package"},
            {nil, "pthreads", "k", nil, "Enable the pthread Web profile"}
        }
    }
    on_run(function ()
        import("core.base.option")
        import("core.base.json")
        import("lib.detect.find_tool")

        local platform = option.get("platform")
        local mode = option.get("mode") or "debug"
        assert(mode == "debug" or mode == "release", "--mode must be debug or release")
        local without_godot = option.get("without-godot")
        local godot_override = option.get("godot-runtime") or os.getenv("DORA_GODOT_RUNTIME_DIR")
        assert(not (without_godot and godot_override), "--without-godot cannot select a runtime package")
        if platform == "web" or platform == "wasm" then
            local args = {"web", "-P", os.projectdir(), "--mode=" .. mode}
            if option.get("profile") then table.insert(args, "--profile=" .. option.get("profile")) end
            if option.get("pthreads") then table.insert(args, "--pthreads") end
            os.vrunv(os.programfile(), args, {curdir = os.projectdir(), envs = {
                DORA_WEB_GODOT = without_godot and "0" or "1", DORA_WEB_GODOT_RUNTIME_DIR = godot_override or ""}})
            return
        end
        if platform == "iphoneos" or platform == "ios" then
            import("Projects.xmake.tasks.ios_package", {rootdir = os.projectdir(), anonymous = true})({
                mode = mode, arch = option.get("arch"), appledev = option.get("appledev"), format = option.get("format"),
                godot = not without_godot, godot_runtime = godot_override
            })
            return
        end
        local format = option.get("format") or (platform == "windows" and "zip" or "apk")
        local windows_backend = option.get("windows-backend") or "dual"
        assert(windows_backend == "dual" or windows_backend == "d3d12" or windows_backend == "wgl", "invalid Windows backend")
        local default_arch = platform == "windows" and "x64" or os.arch()
        local arch = option.get("arch") or default_arch
        local runtime_arch = arch == "x64" and "x86_64" or (arch == "aarch64" and "arm64" or arch)
        local godot_runtime = not without_godot and (godot_override or
            path.join(os.projectdir(), "build/godot-component", platform, runtime_arch, mode, "package")) or nil
        if platform == "windows" and godot_runtime and not godot_override then godot_runtime = path.join(os.projectdir(), "build/godot-component/windows", runtime_arch, mode, windows_backend, "package") end
        assert(platform == "android" or platform == "linux" or platform == "macosx"
            or platform == "windows",
            "app-package supports android, linux, macosx and windows")
        assert(mode == "debug" or mode == "release", "--mode must be debug or release")
        assert((platform == "windows" and (format == "zip" or format == "msi" or format == "both")) or format == "apk" or (platform == "android" and mode == "release" and format == "aab"),
            "--format=aab is supported for Android release only")

        if platform == "macosx" then
            local packages = option.get("arch") and {arch} or {"arm64", "x86_64"}
            for _, package_arch in ipairs(packages) do
                local runtime = not without_godot and (godot_override or
                    path.join(os.projectdir(), "build/godot-component/macosx", package_arch, mode, "package")) or nil
                package_macos(mode, package_arch, {
                    ensure = assert,
                    cprint = cprint,
                    godot_runtime = runtime,
                    godot_override = godot_override,
                    json = json,
                    os = os,
                    path = path
                })
            end
            return
        end

        if platform == "linux" then
            package_linux(mode, runtime_arch, {
                ensure = assert,
                cprint = cprint,
                find_tool = find_tool,
                godot_runtime = godot_runtime,
                godot_override = godot_override,
                json = json,
                os = os,
                path = path
            })
            return
        end


        if platform == "windows" then
            package_windows(mode, arch, {
                backend = windows_backend, format = format,
                ensure = assert,
                cprint = cprint,
                find_tool = find_tool,
                godot_runtime = godot_runtime,
                godot_override = godot_override,
                json = json,
                os = os,
                path = path
            })
            return
        end

        local sdk = os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT")
        if not sdk and os.host() == "macosx" then
            sdk = path.join(os.getenv("HOME"), "Library/Android/sdk")
        end
        assert(sdk and os.isdir(sdk), "Android SDK not found; set ANDROID_HOME")

        -- Gradle consumes the xmake-generated CMake graph and owns NDK
        -- compilation, ABI outputs and packaging. Its preparation task also
        -- builds the Wa AAR; do not prebuild/stage a second C++ engine here.
        local gradle_root = path.join(os.projectdir(), "Projects/Android/Dora")

        local java_home = os.getenv("JAVA_HOME")
        if os.host() == "macosx" then
            local bundled = "/Applications/Android Studio.app/Contents/jbr/Contents/Home"
            if os.isfile(path.join(bundled, "bin/java")) then
                java_home = bundled
            end
        end
        assert(java_home and os.isfile(path.join(java_home, "bin/java")),
            "Gradle requires JDK 17-20; set JAVA_HOME or install Android Studio")

        local gradlew = path.join(gradle_root, os.host() == "windows" and "gradlew.bat" or "gradlew")
        local gradle_task = format == "aab" and "bundleRelease"
            or (mode == "debug" and "assembleDebug" or "assembleRelease")
        local gradle_args = {gradle_task, "-Pdora.godot=" .. (without_godot and "false" or "true")}
        if godot_override then table.insert(gradle_args, "-Pdora.godot.runtimePackage=" .. path.absolute(godot_override)) end
        local signing = {
            store = os.getenv("DORA_ANDROID_SIGNING_STORE_FILE"),
            store_password = os.getenv("DORA_ANDROID_SIGNING_STORE_PASSWORD"),
            alias = os.getenv("DORA_ANDROID_SIGNING_KEY_ALIAS"),
            key_password = os.getenv("DORA_ANDROID_SIGNING_KEY_PASSWORD")
        }
        local any_signing = signing.store or signing.store_password or signing.alias or signing.key_password
        if any_signing then
            assert(mode == "release" and signing.store and signing.store_password
                and signing.alias and signing.key_password and os.isfile(signing.store),
                "Android release signing requires all four DORA_ANDROID_SIGNING_* values and a keystore file")
            table.insert(gradle_args, "-Pandroid.injected.signing.store.file=" .. signing.store)
            table.insert(gradle_args, "-Pandroid.injected.signing.store.password=" .. signing.store_password)
            table.insert(gradle_args, "-Pandroid.injected.signing.key.alias=" .. signing.alias)
            table.insert(gradle_args, "-Pandroid.injected.signing.key.password=" .. signing.key_password)
        end
        cprint("${bright}packaging Android %s %s with Gradle${clear}", mode, format:upper())
        os.vrunv(gradlew, gradle_args, {
            curdir = gradle_root,
            envs = {
                JAVA_HOME = java_home,
                ANDROID_HOME = sdk,
                PATH = path.join(java_home, "bin")
                    .. (os.host() == "windows" and ";" or ":") .. os.getenv("PATH")
            }
        })

        local artifact = format == "aab"
            and path.join(gradle_root, "app/build/outputs/bundle/release/app-release.aab")
            or path.join(gradle_root, "app/build/outputs/apk", mode,
                mode == "debug" and "app-debug.apk"
                    or (any_signing and "app-release.apk" or "app-release-unsigned.apk"))
        assert(os.isfile(artifact), "Gradle completed without the expected Android artifact: " .. artifact)
        cprint("${green}Android package: %s${clear}", artifact)
    end)
task_end()
