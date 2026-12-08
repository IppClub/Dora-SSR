function main(source, go, envs)
    import("core.base.json")

    -- gomobile generates its own go.mod and Go's module mode ignores vendor/.
    -- Use the checked-in go-git implementation with the pinned module metadata
    -- so both the staged module and gomobile's generated module see the patches.
    local module = "github.com/go-git/go-git/v5"
    local metadata = json.decode(os.iorunv(go, {"mod", "download", "-json", module}, {
        curdir = source, envs = envs
    }))
    local local_module = path.join(source, "dora-go-git")
    os.cp(path.join(source, "vendor", module), local_module)
    os.cp(assert(metadata.GoMod, "missing go-git go.mod"), path.join(local_module, "go.mod"))
    os.vrunv(go, {"mod", "edit", "-replace=" .. module .. "=./dora-go-git"}, {
        curdir = source, envs = envs
    })
end
