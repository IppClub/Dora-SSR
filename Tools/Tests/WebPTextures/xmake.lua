-- Build bimg and bimg_decode from the root project first.
set_project("WebPTextures")
set_languages("cxx17")
add_rules("mode.debug", "mode.release")
local root = path.absolute("../../..", os.projectdir())

target("WebPTextures")
    set_kind("binary")
    add_files("main.cpp")
    add_files(path.join(root, "Source/3rdParty/Zip/miniz.c"))
    add_includedirs(path.join(root, "Source/3rdParty/bimg/include"), path.join(root, "Source/3rdParty/bx/include"))
    add_defines("BX_CONFIG_DEBUG=" .. (is_mode("debug") and "1" or "0"))
    add_linkdirs(path.join(root, "build", get_config("plat"), get_config("arch"), get_config("mode")))
    add_links("bimg_decode", "bimg", "bx")
    if is_plat("windows") then
        add_includedirs(path.join(root, "Source/3rdParty/bx/include/compat/msvc"))
        add_cxxflags("/Zc:__cplusplus", "/Zc:preprocessor", {force = true})
        if is_mode("debug") then add_defines("_ITERATOR_DEBUG_LEVEL=0") end
        set_runtimes(is_mode("debug") and "MTd" or "MT")
        add_syslinks("psapi")
    elseif is_plat("linux") then
        add_syslinks("pthread", "dl")
    end
