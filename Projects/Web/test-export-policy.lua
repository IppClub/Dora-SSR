-- Run from repository root with lua Projects/Web/test-export-policy.lua.
-- Exercise the shipped export scripts with an in-memory project.
local code, config, options
local Path = setmetatable({
	getPath = function() return "assets" end,
	getExt = function(_, name) return name:match("%.([^.]*)$") end,
	getFilename = function(_, name) return name end,
}, {__call = function(_, ...) return table.concat({...}, "/") end})
local Content = {
	getAllFiles = function() return {"init.lua"} end,
	getAttr = function() return #code end,
	loadAsync = function() return code end,
	exist = function() return config ~= nil end,
	load = function() return config end,
	mkdir = function() return true end,
	copyAsync = function() return true end,
	remove = function() end,
}
package.loaded.Dora = {
	App = {locale = "en"}, Path = Path, Content = Content, HttpServer = {},
	json = {decode = function(v) return v end, encode = function(v) return v end},
	wait = function(done) assert(done()) end,
}
package.loaded["Script.Dev.ExportPolicy"] = {projectFileAllowed = function() return true end}
package.loaded["Script.Dev.GodotDependency"] = dofile("Assets/Script/Dev/GodotDependency.lua")
package.loaded["dora.game_package"] = {run = function(value, done)
	options = value
	done(true, "")
end}
local export = dofile("Assets/Script/Dev/NativeGameExport.lua").exportPackage
local function run(source, settings)
	code, config, options = source, settings, nil
	export("http", "root", "init.lua", "stage")
	return assert(options)
end
local lite = {player = "2d"}
for _, api in ipairs({"Cache", "LoveNode", "Model3D", "PhysicsWorld3D", "View3D", "Node3D",
	"Camera3D", "PointLight3D", "BodyDef3D", "Cine3D", "PostProcess3D"}) do
	local source = "local api = Dora." .. api
	local ok, err = pcall(run, source, lite)
	assert(not ok and err:find("universal Web Player", 1, true), api)
	assert(not run(source).player2D)
end
assert(not pcall(run, 'Cache:loadAsync("image.png")', lite))
assert(run('local imageCache = "Cache-Control"', lite).player2D)
assert(run("-- Dora.View3D()\nlocal myView3D = Dora.Node()", lite).player2D)
assert(not run("local label = Dora.Label()", lite).dynamicText)
assert(run("node:attachIME()", lite).dynamicText)
print("Web export script policy passed")
