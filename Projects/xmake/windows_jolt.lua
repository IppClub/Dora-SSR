-- PE requires an import library even when the provider is the executable.
-- Generate it from the same archive as Dora.exe, including data imports
-- (allocator hooks, factory, RTTI and vtables) used by Jolt's inline code.
function main(target)
    import("core.project.depend")
    local archive = target:targetfile()
    local def = path.join(target:targetdir(), "DoraJolt.def")
    local implib = path.join(target:targetdir(), "libDoraJolt.dll.a")
    local bindir = path.directory(target:tool("cxx"))
    local machine = assert(({arm64 = "arm64", x64 = "i386:x86-64", x86_64 = "i386:x86-64"})[target:arch()])
    depend.on_changed(function ()
        local symbols = os.iorunv(path.join(bindir, "llvm-nm"), {"-g", "--defined-only", archive})
        local exports = {}
        for kind, name in symbols:gmatch("%x+%s+([TBRD])%s+([^%s]+)") do
            if name:match("^_Z.*3JPH") or name == "dora_jolt_retain" or name == "dora_jolt_release" then
                exports[name] = kind == "T" and "" or " DATA"
            end
        end
        assert(exports.dora_jolt_retain and exports.dora_jolt_release, "Missing Jolt lifecycle exports")
        local lines = {}
        for name, suffix in pairs(exports) do table.insert(lines, name .. suffix) end
        table.sort(lines)
        table.insert(lines, 1, "EXPORTS")
        io.writefile(def, table.concat(lines, "\n") .. "\n")
        os.vrunv(path.join(bindir, "llvm-dlltool"), {"-m", machine, "-D", "Dora.exe", "-d", def, "-l", implib})
    end, {files = {archive, path.join(os.projectdir(), "Projects/xmake/windows_jolt.lua")},
        dependfile = target:dependfile(implib), changed = not os.isfile(def) or not os.isfile(implib)})
end
