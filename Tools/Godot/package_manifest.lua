-- Versioned, content-addressed deployment inventory (not runtime acceptance).
local SOURCE_SHA256 = "74132e9628bb6ca0875109f10db5ac919b7e458b35d532f09e26a3194146021d"
function source_sha256() return SOURCE_SHA256 end

function seal(package, manifest)
    local C = import("common", {rootdir = os.scriptdir()})
    local identity = {package_format = "dora-godot-runtime", package_version = 1,
        godot_version = "4.8-stable", bridge_abi = 1, source_archive_sha256 = SOURCE_SHA256}
    for key, expected in pairs(identity) do
        assert(manifest[key] == nil or manifest[key] == expected, "Cannot seal incompatible identity: " .. key)
        manifest[key] = expected
    end
    manifest.artifacts = {}
    for _, file in ipairs(C.files(package)) do
        local name = C.relative(file, package)
        if name ~= "manifest.json" then manifest.artifacts[name] = C.digest(file) end
    end
    return manifest
end
