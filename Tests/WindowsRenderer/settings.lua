-- Run with Lua 5.4 from the repository root.
local actual
local config = {windowsRenderer = "auto", godotRenderingMethod = "auto"}
local function settings(platform, singleBackend)
    local routes = {}
    Dora = setmetatable({
        App = {platform = platform, visualSize = {width = 960, height = 640}},
        HttpServer = {
            post = function(_, route, callback) routes[route] = callback end,
            postSchedule = function() end
        },
        GodotNode = {},
        require = function(name)
            assert(platform == "Windows" and name == "Script.Dev.Entry")
            return {getConfig = function() return config end}
        end,
        package = {loaded = {["dora.windows_renderer"] = function()
            if singleBackend then return end
            return "auto", "Direct3D 12", actual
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
assert(config.windowsRenderer == "opengl")
assert(window.activeGodotRenderingMethod == nil)
actual = "forward_plus"
assert(not win("godotRenderingMethod", "mobile", false).success)
assert(not win("godotRenderingMethod", "opengl", true).success)
for _, method in ipairs({"mobile", "forward_plus", "gl_compatibility", "auto"}) do
    assert(win("godotRenderingMethod", method, true).success)
    assert(config.godotRenderingMethod == method and Dora.GodotNode.renderingMethod == method)
    local state = win("read", nil, true).window
    assert(state.godotRenderingMethod == method and state.activeGodotRenderingMethod == actual)
end
for _, platform in ipairs({"Windows", "macOS", "Linux", "Emscripten", "Android", "iOS"}) do
    local other = settings(platform, platform == "Windows")
    assert(not other("renderer", "auto", true).success)
    assert(not other("godotRenderingMethod", "mobile", true).success)
    local state = other("read", nil, true).window
    assert(not state or (not state.renderer and not state.godotRenderingMethod))
    assert(not Dora.GodotNode.renderingMethod)
end
assert(config.windowsRenderer == "opengl" and config.godotRenderingMethod == "auto")
