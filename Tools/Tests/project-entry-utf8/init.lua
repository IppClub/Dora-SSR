-- Run as a Dora project. Windows with code page 936 reproduces the conversion error.
local D = require("Dora")
local Content, Director, Path = D.Content, D.Director, D.Path
local root = Path(Content.writablePath, ".project-entry-utf8")
assert(Content:mkdir(root), "Expected a fresh test directory: " .. root)

local ok, err = pcall(function()
	local images = Path(root, "Images")
	assert(Content:mkdir(images))
	assert(Content:save(Path(images, "图.png"), ""))
	assert(Director:findProjectEntry(images, false, true) == nil)

	local project = Path(root, "猫")
	local script = Path(project, "Script")
	local file = Path(script, "init.lua")
	assert(Content:mkdir(script))
	assert(Content:save(file, "return true"))
	local entry = assert(Director:findProjectEntry(root, true, true))
	assert(entry.root == project and entry.file == file)
end)

assert(Content:remove(root))
assert(ok, err)
print("UTF-8 project entry discovery OK")
