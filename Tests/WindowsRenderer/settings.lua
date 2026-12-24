-- Run with Lua 5.4 from the repository root.
local saved = "auto"
local function settings(platform)
    local routes = {}
    Dora = setmetatable({
        App = {platform = platform, visualSize = {width = 960, height = 640}},
        HttpServer = {
            post = function(_, route, callback) routes[route] = callback end,
            postSchedule = function() end
        },
        package = {loaded = {["dora.windows_renderer"] = function(value)
            if not value then return saved, "Direct3D 12" end
            saved = value
            return true
        end}}
    }, {__index = _G})
    dofile("Assets/Script/Dev/EngineSettings.lua").register({})
    return function(action, value, embedded)
        return routes["/engine-settings"]({body = {action = action, value = value, embedded = embedded}})
    end
end
local win = settings("Windows")
assert(not win("read").window)
assert(not win("renderer", "opengl", false).success)
assert(not win("renderer", "invalid", true).success)
assert(win("read", nil, true).window.renderer == "auto")
assert(win("renderer", "opengl", true).success)
local window = win("read", nil, true).window
assert(window.renderer == "opengl" and window.activeRenderer == "Direct3D 12")
local mac = settings("macOS")
assert(not mac("renderer", "auto", true).success)
assert(not mac("read", nil, true).window.renderer)
