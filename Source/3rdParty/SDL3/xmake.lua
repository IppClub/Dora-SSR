local SDL_VERSION = "3.5.0"
local MACOS_TARGET_MINVER = "11.3"
local IOS_TARGET_MINVER = "13.0"

set_project("sdl3")
set_version(SDL_VERSION)
if is_plat("android") then
    set_languages("c11", "cxx17")
else
    set_languages("c11")
end
add_rules("mode.debug", "mode.release")

local SDL_DIR = os.scriptdir()

rule("sdl3.wayland-protocols")
    on_load(function (target)
        if not target:is_plat("linux") then
            return
        end
        import("lib.detect.find_tool")
        local scanner = find_tool("wayland-scanner")
        assert(scanner, "wayland-scanner is required to build Dora's vendored SDL3 on Linux")
        local output_dir = path.join(os.projectdir(), "build/autogen/SDL3/wayland")
        os.mkdir(output_dir)
        for _, xml in ipairs(os.files(path.join(SDL_DIR, "wayland-protocols/*.xml"))) do
            local basename = path.basename(xml)
            local header = path.join(output_dir, basename .. "-client-protocol.h")
            local source = path.join(output_dir, basename .. "-protocol.c")
            os.execv(scanner.program, {"client-header", xml, header})
            os.execv(scanner.program, {"private-code", xml, source})
            target:add("files", source)
        end
        target:add("includedirs", output_dir)
    end)
rule_end()

local function add_source_includes()
    if is_plat("linux") then
        add_includedirs(path.join(os.projectdir(), "Projects/xmake/sdl3/linux"))
        add_includedirs("include", "src", {public = true})
    else
        add_includedirs("include", "include/build_config", "src", {public = true})
    end
    -- LLVM libc++ includes <version>; src/hidapi/version is plain text, not a header.
    if is_plat("android") then return end
    for _, dir in ipairs(os.dirs(path.join(SDL_DIR, "src/**"))) do
        if not (is_plat("windows") and path.filename(dir) == "hidapi") then
            add_includedirs(path.relative(dir, SDL_DIR))
        end
    end
end

local function add_common_sources()
    add_files(
        "src/*.c",
        "src/atomic/*.c",
        "src/audio/*.c",
        "src/audio/disk/*.c",
        "src/audio/dummy/*.c",
        "src/camera/*.c",
        "src/camera/dummy/*.c",
        "src/core/*.c",
        "src/cpuinfo/*.c",
        "src/dialog/*.c",
        "src/dialog/dummy/*.c",
        "src/dynapi/*.c",
        "src/events/*.c",
        "src/filesystem/*.c",
        "src/gpu/*.c",
        "src/gpu/xr/*.c",
        "src/haptic/*.c",
        "src/haptic/hidapi/*.c",
        "src/hidapi/*.c",
        "src/io/*.c",
        "src/io/generic/*.c",
        "src/joystick/*.c",
        "src/joystick/hidapi/*.c",
        "src/joystick/virtual/*.c",
        "src/libm/*.c",
        "src/locale/*.c",
        "src/main/*.c",
        "src/misc/*.c",
        "src/notification/*.c",
        "src/power/*.c",
        "src/process/*.c",
        "src/render/*.c",
        "src/render/software/*.c",
        "src/sensor/*.c",
        "src/stdlib/*.c",
        "src/storage/*.c",
        "src/storage/generic/*.c",
        "src/thread/*.c",
        "src/time/*.c",
        "src/timer/*.c",
        "src/tray/*.c",
        "src/video/*.c",
        "src/video/dummy/*.c",
        "src/video/offscreen/*.c",
        "src/video/yuv2rgb/*.c"
    )
end

local function add_macos_sources()
    add_files(
        "src/audio/coreaudio/*.m",
        "src/camera/coremedia/*.m",
        "src/core/macos/*.c",
        "src/core/macos/*.m",
        "src/dialog/cocoa/*.m",
        "src/filesystem/cocoa/*.m",
        "src/filesystem/posix/SDL_sysfsops.c",
        "src/gpu/metal/*.m",
        "src/gpu/vulkan/*.c",
        "src/haptic/darwin/*.c",
        "src/hidapi/mac/hid.c",
        "src/joystick/apple/*.m",
        "src/joystick/darwin/*.c",
        "src/loadso/dlopen/*.c",
        "src/locale/macos/*.m",
        "src/main/generic/*.c",
        "src/misc/macos/*.m",
        "src/notification/cocoa/*.m",
        "src/power/macos/*.c",
        "src/process/posix/*.c",
        "src/gpu/metal/*.m",
        "src/gpu/vulkan/*.c",
        "src/render/gpu/*.c",
        "src/render/metal/*.m",
        "src/render/opengl/*.c",
        "src/render/opengles/*.c",
        "src/render/opengles2/*.c",
        "src/sensor/dummy/*.c",
        "src/storage/steam/*.c",
        "src/thread/pthread/*.c",
        "src/time/unix/*.c",
        "src/timer/unix/*.c",
        "src/tray/cocoa/*.m",
        "src/video/cocoa/*.m"
    )
    add_frameworks(
        "AppKit", "AudioToolbox", "AVFoundation", "Carbon", "Cocoa",
        "CoreAudio", "CoreFoundation", "CoreGraphics", "CoreHaptics",
        "CoreMedia", "CoreVideo", "ForceFeedback", "Foundation",
        "GameController", "IOKit", "Metal", "QuartzCore", "Security",
        "UniformTypeIdentifiers", "UserNotifications"
    )
    add_includedirs(path.join(SDL_DIR, "src/video/cocoa"), path.join(SDL_DIR, "src/audio/coreaudio"))
end

local function add_ios_sources()
    add_files(
        "src/audio/coreaudio/*.m",
        "src/camera/coremedia/*.m",
        "src/dialog/dummy/*.c",
        "src/filesystem/cocoa/*.m",
        "src/filesystem/posix/SDL_sysfsops.c",
        "src/haptic/dummy/*.c",
        "src/hidapi/ios/hid.m",
        "src/joystick/apple/*.m",
        "src/loadso/dlopen/*.c",
        "src/locale/macos/*.m",
        "src/main/ios/*.m",
        "src/misc/ios/*.m",
        "src/notification/cocoa/*.m",
        "src/power/uikit/*.m",
        "src/process/posix/*.c",
        "src/gpu/metal/*.m",
        "src/gpu/vulkan/*.c",
        "src/render/gpu/*.c",
        "src/render/metal/*.m",
        "src/render/opengl/*.c",
        "src/render/opengles/*.c",
        "src/render/opengles2/*.c",
        "src/sensor/coremotion/*.m",
        "src/storage/generic/*.c",
        "src/thread/pthread/*.c",
        "src/time/unix/*.c",
        "src/timer/unix/*.c",
        "src/tray/dummy/*.c",
        "src/video/uikit/*.m"
    )
    -- SDL's UTType use is macOS-only. UniformTypeIdentifiers is absent on iOS 13.
    add_frameworks(
        "AudioToolbox", "AVFoundation", "CoreAudio", "CoreFoundation",
        "CoreGraphics", "CoreHaptics", "CoreMedia", "CoreMotion",
        "CoreVideo", "Foundation", "GameController", "Metal",
        "OpenGLES", "QuartzCore", "Security", "UIKit", "UserNotifications"
    )
    add_includedirs(path.join(SDL_DIR, "src/audio/coreaudio"), path.join(SDL_DIR, "src/video/uikit"))
end

local function add_android_sources()
    set_kind("shared")
    local ndk = get_config("ndk") or os.getenv("ANDROID_NDK_HOME") or os.getenv("NDK_ROOT")
    if not ndk then
        local home = os.getenv("HOME")
        if home then
            ndk = path.join(home, "Library/Android/sdk/ndk-bundle")
        end
    end
    if ndk then
        local cpufeatures_dir = path.join(ndk, "sources/android/cpufeatures")
        if os.isdir(cpufeatures_dir) then
            add_includedirs(cpufeatures_dir)
            add_files(path.join(cpufeatures_dir, "cpu-features.c"))
        end
    end
    add_files(
        "src/audio/aaudio/*.c",
        "src/audio/openslES/*.c",
        "src/camera/android/*.c",
        "src/core/android/*.c",
        "src/dialog/android/*.c",
        "src/filesystem/android/*.c",
        "src/filesystem/posix/SDL_sysfsops.c",
        "src/haptic/android/*.c",
        "src/hidapi/android/hid.cpp",
        "src/joystick/android/*.c",
        "src/locale/android/*.c",
        "src/loadso/dlopen/*.c",
        "src/main/generic/*.c",
        "src/misc/android/*.c",
        "src/power/android/*.c",
        "src/process/dummy/*.c",
        "src/render/gpu/*.c",
        "src/render/opengles/*.c",
        "src/render/opengles2/*.c",
        "src/render/vulkan/*.c",
        "src/gpu/vulkan/*.c",
        "src/notification/dummy/*.c",
        "src/sensor/android/*.c",
        "src/thread/pthread/*.c",
        "src/time/unix/*.c",
        "src/timer/unix/*.c",
        "src/tray/dummy/*.c",
        "src/video/android/*.c"
    )
    add_defines("ANDROID", "DLL_EXPORT", "GL_GLEXT_PROTOTYPES")
    add_syslinks("android", "dl", "log", "OpenSLES", "GLESv1_CM", "GLESv2")
end

local function add_windows_sources()
    add_files(
        "src/audio/directsound/*.c",
        "src/audio/wasapi/*.c",
        "src/camera/mediafoundation/*.c",
        "src/core/windows/*.c",
        "src/core/windows/*.cpp",
        "src/core/windows/gameinput/*.cpp",
        "src/dialog/windows/*.c",
        "src/filesystem/windows/*.c",
        "src/gpu/d3d12/*.c",
        "src/gpu/vulkan/*.c",
        "src/haptic/windows/*.c",
        "src/hidapi/windows/hid.c",
        "src/io/windows/*.c",
        "src/joystick/gdk/*.cpp",
        "src/joystick/windows/*.c",
        "src/loadso/windows/*.c",
        "src/locale/windows/*.c",
        "src/main/generic/*.c",
        "src/main/windows/*.c",
        "src/misc/windows/*.c",
        "src/notification/windows/*.c",
        "src/power/windows/*.c",
        "src/process/windows/*.c",
        "src/render/direct3d/*.c",
        "src/render/direct3d11/*.c",
        "src/render/direct3d12/*.c",
        "src/render/gpu/*.c",
        "src/render/opengl/*.c",
        "src/render/opengles/*.c",
        "src/render/opengles2/*.c",
        "src/render/vulkan/*.c",
        "src/sensor/windows/*.c",
        "src/storage/steam/*.c",
        "src/thread/generic/SDL_syscond.c",
        "src/thread/generic/SDL_sysrwlock.c",
        "src/thread/windows/*.c",
        "src/time/windows/*.c",
        "src/timer/windows/*.c",
        "src/tray/windows/*.c",
        "src/video/windows/*.c",
        "src/video/windows/*.cpp"
    )
    add_includedirs(path.join(SDL_DIR, "src/core/windows/gameinput"))
    add_defines("WIN32", "_WINDOWS", "_CRT_SECURE_NO_WARNINGS", "SDL_MAIN_HANDLED")
    add_cxflags("/utf-8", {tools = "cl", force = true})
    add_syslinks(
        "advapi32", "cfgmgr32", "dinput8", "dxguid", "gdi32", "hid",
        "imm32", "kernel32", "mincore", "ole32", "oleaut32", "setupapi",
        "shell32", "user32", "uuid", "version", "winmm"
    )
end

local function add_linux_sources()
    add_files(
        "src/audio/alsa/*.c",
        "src/audio/pipewire/*.c",
        "src/audio/pulseaudio/*.c",
        "src/camera/v4l2/*.c",
        "src/core/linux/*.c",
        "src/core/unix/*.c",
        "src/dialog/unix/*.c",
        "src/filesystem/posix/SDL_sysfsops.c",
        "src/filesystem/unix/*.c",
        "src/gpu/vulkan/*.c",
        "src/haptic/linux/*.c",
        "src/joystick/linux/*.c",
        "src/loadso/dlopen/*.c",
        "src/locale/unix/*.c",
        "src/main/generic/*.c",
        "src/misc/unix/*.c",
        "src/notification/unix/*.c",
        "src/power/linux/*.c",
        "src/process/posix/*.c",
        "src/render/gpu/*.c",
        "src/render/opengl/*.c",
        "src/render/opengles/*.c",
        "src/render/opengles2/*.c",
        "src/render/vulkan/*.c",
        "src/sensor/dummy/*.c",
        "src/storage/steam/*.c",
        "src/thread/pthread/*.c",
        "src/time/unix/*.c",
        "src/timer/unix/*.c",
        "src/tray/dummy/*.c",
        "src/video/kmsdrm/*.c",
        "src/video/wayland/*.c",
        "src/video/x11/*.c"
    )
    local linux_triplet = is_arch("arm64", "aarch64") and "aarch64-linux-gnu" or "x86_64-linux-gnu"
    if is_arch("arm64", "aarch64") then
        add_includedirs("/usr/include/libdrm")
        add_defines(
            "SDL_VIDEO_DRIVER_KMSDRM=1",
            'SDL_VIDEO_DRIVER_KMSDRM_DYNAMIC="libdrm.so.2"',
            'SDL_VIDEO_DRIVER_KMSDRM_DYNAMIC_GBM="libgbm.so.1"'
        )
    end
    add_includedirs(
        "/usr/include/dbus-1.0",
        "/usr/include/libdecor-0",
        "/usr/include/pipewire-0.3",
        "/usr/include/spa-0.2",
        path.join("/usr/lib", linux_triplet, "dbus-1.0/include")
    )
    add_rules("sdl3.wayland-protocols")
    add_syslinks("dl", "m", "pthread", "rt")
end

local function add_emscripten_sources()
    add_files(
        "src/audio/emscripten/*.c",
        "src/camera/emscripten/*.c",
        "src/dialog/emscripten/*.c",
        "src/filesystem/emscripten/*.c",
        "src/filesystem/posix/SDL_sysfsops.c",
        "src/joystick/emscripten/*.c",
        "src/loadso/dlopen/*.c",
        "src/locale/emscripten/*.c",
        "src/main/emscripten/*.c",
        "src/misc/emscripten/*.c",
        "src/power/emscripten/*.c",
        "src/process/dummy/*.c",
        "src/render/gpu/*.c",
        "src/render/opengles2/*.c",
        "src/notification/dummy/*.c",
        "src/sensor/emscripten/*.c",
        "src/time/unix/*.c",
        "src/timer/unix/*.c",
        "src/video/emscripten/*.c"
    )
    if has_config("dora_web_pthreads") then
        add_files("src/thread/pthread/*.c")
        add_cxflags("-pthread", {force = true})
    end
    add_cxflags("-Wno-warn-absolute-paths", {force = true})
end

local function add_platform_sources()
    if is_plat("macosx") then
        add_macos_sources()
    elseif is_plat("iphoneos") then
        add_ios_sources()
    elseif is_plat("android") then
        add_android_sources()
    elseif is_plat("windows") then
        add_windows_sources()
    elseif is_plat("linux") then
        add_linux_sources()
    elseif is_plat("wasm") then
        add_emscripten_sources()
    else
        local plat = get_config("plat")
        if plat then
            error("Unsupported SDL3 platform for Dora: " .. plat)
        end
    end
end

local function apply_common_settings()
    add_source_includes()
    add_common_sources()
    add_platform_sources()

    add_defines(
        "SDL_BUILD_MAJOR_VERSION=3",
        "SDL_BUILD_MINOR_VERSION=5",
        "SDL_BUILD_MICRO_VERSION=0",
        "SDL_DISABLE_SVE2"
    )

    if not is_plat("android") then
        add_defines("SDL_STATIC_LIB")
    end

    if is_plat("macosx") then
        set_toolchains("xcode", {target_minver = MACOS_TARGET_MINVER})
    elseif is_plat("iphoneos") then
        set_toolchains("xcode", {target_minver = IOS_TARGET_MINVER})
    end

    if is_plat("windows") then
        if is_mode("debug") then
            set_runtimes("MTd")
            add_defines("_ITERATOR_DEBUG_LEVEL=0")
        else
            set_runtimes("MT")
        end
    elseif is_plat("android") then
        add_cxflags("-fPIC", {force = true})
    else
        add_cxflags("-fvisibility=hidden", "-fPIC", {force = true})
    end
end

target("SDL3")
    set_kind("static")
    if is_plat("linux") and is_arch("arm64", "aarch64") then
        -- Keep the system libSDL3.so from shadowing this archive at link time.
        set_basename("dora-sdl3")
    else
        set_basename("SDL3")
    end
    set_default(false)
    add_rules("mode.debug", "mode.release")
    apply_common_settings()
target_end()
