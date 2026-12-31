-- [yue]: Script\Dev\ProjectCreate.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local Content <const> = Content -- 2
local Path <const> = Path -- 2
local require <const> = require -- 2
local Wasm <const> = Wasm -- 2
local json <const> = json -- 2
local createWa -- 4
createWa = function(path) -- 4
	if not Content:exist(Path:getPath(path)) then -- 5
		return { -- 6
			success = false, -- 6
			message = "target path not existed" -- 6
		} -- 6
	end -- 5
	if Content:exist(path) then -- 7
		return { -- 8
			success = false, -- 8
			message = "target project folder existed" -- 8
		} -- 8
	end -- 7
	local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 9
	local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 10
	local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 11
	if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 12
		return { -- 15
			success = false, -- 15
			message = "missing template project" -- 15
		} -- 15
	end -- 12
	if not Content:mkdir(path) then -- 16
		return { -- 17
			success = false, -- 17
			message = "failed to create project folder" -- 17
		} -- 17
	end -- 16
	if not Content:copyAsync(srcPath, Path(path, "src")) then -- 18
		Content:remove(path) -- 19
		return { -- 20
			success = false, -- 20
			message = "failed to copy template" -- 20
		} -- 20
	end -- 18
	if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 21
		Content:remove(path) -- 22
		return { -- 23
			success = false, -- 23
			message = "failed to copy template" -- 23
		} -- 23
	end -- 21
	if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 24
		Content:remove(path) -- 25
		return { -- 26
			success = false, -- 26
			message = "failed to copy template" -- 26
		} -- 26
	end -- 24
	return { -- 27
		success = true -- 27
	} -- 27
end -- 4
_module_0["createWa"] = createWa -- 4
local templates = require("Script.Dev.ProjectTemplates") -- 29
local extensions = { -- 30
	TypeScript = ".ts", -- 30
	TSX = ".tsx", -- 30
	Lua = ".lua", -- 30
	Teal = ".tl", -- 30
	YueScript = ".yue" -- 30
} -- 30
local create -- 32
create = function(root, name, kind) -- 32
	if kind == "Wa" then -- 33
		local result = createWa(root) -- 34
		if not result.success then -- 35
			return result -- 35
		end -- 35
		local message = Wasm:buildWaAsync(root) -- 36
		return { -- 37
			success = true, -- 37
			message = message -- 37
		} -- 37
	end -- 33
	local files -- 38
	if templates.isGodotProjectType(kind) then -- 38
		files = templates.getGodotProjectTemplate(kind, json.encode(name)) -- 39
	else -- 41
		local ext = extensions[kind] -- 41
		if not ext then -- 42
			return { -- 42
				success = false -- 42
			} -- 42
		end -- 42
		files = { -- 43
			{ -- 43
				name = "init" .. ext, -- 43
				content = templates.getScriptTemplate(ext) -- 43
			} -- 43
		} -- 43
	end -- 38
	if Content:exist(root) or not Content:mkdir(root) then -- 44
		return { -- 44
			success = false -- 44
		} -- 44
	end -- 44
	for _index_0 = 1, #files do -- 45
		local file = files[_index_0] -- 45
		if not Content:save(Path(root, file.name), file.content) then -- 46
			Content:remove(root) -- 47
			return { -- 48
				success = false -- 48
			} -- 48
		end -- 46
	end -- 45
	return { -- 49
		success = true -- 49
	} -- 49
end -- 32
_module_0["create"] = create -- 32
return _module_0 -- 1
