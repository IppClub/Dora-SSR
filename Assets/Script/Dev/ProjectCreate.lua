-- [yue]: Script\Dev\ProjectCreate.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local Content <const> = Content -- 2
local Path <const> = Path -- 2
local require <const> = require -- 2
local type <const> = type -- 2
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
local validate -- 32
validate = function(parent, name) -- 32
	if not (type(name) == "string" and name:find("%S")) then -- 33
		return "InvalidName" -- 33
	end -- 33
	local base = name:lower():match("^[^.]*") -- 34
	if name:find('[\\/:*?"<>|%c]') or name:match("^%.") or name:match("[. ]$") or name:lower() == "node_modules" or ("con" == base or "prn" == base or "aux" == base or "nul" == base) or base:match("^com[1-9]$") or base:match("^lpt[1-9]$") then -- 35
		return "InvalidName" -- 36
	end -- 35
	if not Content:isdir(parent) then -- 37
		return "Failed" -- 37
	end -- 37
	if Content:exist(Path(parent, name)) then -- 38
		return "TargetExisted" -- 38
	end -- 38
	return nil -- 39
end -- 32
_module_0["validate"] = validate -- 32
local create -- 41
create = function(parent, name, kind) -- 41
	do -- 42
		local message = validate(parent, name) -- 42
		if message then -- 42
			return { -- 43
				success = false, -- 43
				message = message -- 43
			} -- 43
		end -- 42
	end -- 42
	local root = Path(parent, name) -- 44
	if kind == "Wa" then -- 45
		local result = createWa(root) -- 46
		if not result.success then -- 47
			return result -- 47
		end -- 47
		local message = Wasm:buildWaAsync(root) -- 48
		return { -- 49
			success = true, -- 49
			root = root, -- 49
			entryFile = Path(root, "src", "main.wa"), -- 49
			message = message -- 49
		} -- 49
	end -- 45
	local files -- 50
	if templates.isGodotProjectType(kind) then -- 50
		files = templates.getGodotProjectTemplate(kind, json.encode(name)) -- 51
	else -- 53
		local ext = extensions[kind] -- 53
		if not ext then -- 54
			return { -- 54
				success = false, -- 54
				message = "InvalidType" -- 54
			} -- 54
		end -- 54
		files = { -- 55
			{ -- 55
				name = "init" .. ext, -- 55
				content = templates.getScriptTemplate(ext) -- 55
			} -- 55
		} -- 55
	end -- 50
	if not Content:mkdir(root) then -- 56
		return { -- 56
			success = false, -- 56
			message = "Failed" -- 56
		} -- 56
	end -- 56
	for _index_0 = 1, #files do -- 57
		local file = files[_index_0] -- 57
		if not Content:save(Path(root, file.name), file.content) then -- 58
			Content:remove(root) -- 59
			return { -- 60
				success = false, -- 60
				message = "Failed" -- 60
			} -- 60
		end -- 58
	end -- 57
	return { -- 61
		success = true, -- 61
		root = root, -- 61
		entryFile = Path(root, "init" .. (extensions[kind] or ".ts")) -- 61
	} -- 61
end -- 41
_module_0["create"] = create -- 41
return _module_0 -- 1
