-- [ts]: GodotBuild.ts
local ____lualib = require("lualib_bundle") -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local GodotNode = ____Dora.GodotNode -- 2
local Path = ____Dora.Path -- 2
local Log = ____Dora.Log -- 2
local sleep = ____Dora.sleep -- 2
local ____GodotCheck = require("Agent.Tool.GodotCheck") -- 3
local checkGodotFile = ____GodotCheck.checkGodotFile -- 3
____exports.GODOT_RUNTIME_VERSION = "4.7.2" -- 6
local activeProjects = __TS__New(Set) -- 7
function ____exports.findGodotProject(workDir, target) -- 10
	workDir = Path:getPath(Path(workDir, "project.godot")) -- 11
	target = Path(target) -- 12
	local dir = Content:isdir(target) and Path:getPath(Path(target, "project.godot")) or Path:getPath(target) -- 13
	while dir == workDir or __TS__StringStartsWith(dir, workDir .. "/") do -- 13
		if Content:exist(Path(dir, "project.godot")) then -- 13
			return dir -- 15
		end -- 15
		if dir == workDir then -- 15
			break -- 16
		end -- 16
		local parent = Path:getPath(dir) -- 17
		if parent == dir then -- 17
			break -- 18
		end -- 18
		dir = parent -- 19
	end -- 19
	return nil -- 21
end -- 10
local function prepareGodotAssets(project) -- 29
	if GodotNode == nil or type(GodotNode.importProjectAsync) ~= "function" then -- 29
		return -- 30
	end -- 30
	local needPrepare = false -- 31
	for ____, imp in ipairs(Content:glob(project, {"**/*.import", "!**/.*/**", "!**/node_modules/**"})) do -- 32
		do -- 32
			local body = Content:load(Path(project, imp)) -- 33
			if type(body) ~= "string" then -- 33
				goto __continue9 -- 34
			end -- 34
			local source = string.match(body, "source_file%s*=%s*\"res://([^\"]+)\"") -- 35
			for dest in string.gmatch(body, "\"res://([^\"]+)\"") do -- 36
				if dest ~= source and not Content:exist(Path(project, dest)) then -- 36
					needPrepare = true -- 38
					break -- 39
				end -- 39
			end -- 39
			if needPrepare then -- 39
				break -- 42
			end -- 42
		end -- 42
		::__continue9:: -- 42
	end -- 42
	if not needPrepare then -- 42
		return -- 44
	end -- 44
	Log("Info", "Importing missing Godot assets for " .. project) -- 45
	local prepDone -- 46
	local ok, prepErr = pcall( -- 47
		GodotNode.importProjectAsync, -- 47
		GodotNode, -- 47
		project, -- 47
		function(available, text) -- 47
			prepDone = text or (available and "ok" or "unavailable") -- 48
		end -- 47
	) -- 47
	if not ok then -- 47
		Log( -- 51
			"Error", -- 51
			"Godot project prepare failed: " .. tostring(prepErr) -- 51
		) -- 51
		return -- 52
	end -- 52
	local deadline = os.time() + 1800 -- 54
	while prepDone == nil and os.time() < deadline do -- 54
		sleep(0.05) -- 55
	end -- 55
	Log("Info", "Godot project prepared: " .. (prepDone or "timed out")) -- 56
end -- 29
function ____exports.buildGodotProject(project, cancelled) -- 62
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 62
		project = Path:getPath(Path(project, "project.godot")) -- 63
		local file = Path(project, "project.godot") -- 64
		local completed = {} -- 65
		local function finish(result) -- 66
			local ____result_2 = result -- 66
			local ____result_success_1 -- 66
			if result.success then -- 66
				____result_success_1 = completed -- 66
			else -- 66
				local ____array_0 = __TS__SparseArrayNew(table.unpack(completed)) -- 66
				__TS__SparseArrayPush(____array_0, result) -- 66
				____result_success_1 = {__TS__SparseArraySpread(____array_0)} -- 66
			end -- 66
			return __TS__ObjectAssign({}, ____result_2, {messages = ____result_success_1}) -- 66
		end -- 66
		if activeProjects:has(project) then -- 66
			return ____awaiter_resolve( -- 66
				nil, -- 66
				finish({success = false, file = file, failureKind = "tool", message = "A Godot build is already running for this project."}) -- 67
			) -- 67
		end -- 67
		activeProjects:add(project) -- 68
		local ____hasReturned, ____returnValue -- 68
		local ____try = __TS__AsyncAwaiter(function() -- 68
			local format = string.match( -- 70
				Content:load(file) or "", -- 70
				"config_version%s*=%s*(%d+)" -- 70
			) -- 70
			if format ~= "5" then -- 70
				Log("Info", (("Skipping non-Godot-4 project (config_version=" .. format) .. "): ") .. project) -- 75
				____hasReturned = true -- 76
				____returnValue = finish({success = true, file = file, message = ("Skipped non-Godot-4 project (config_version=" .. format) .. ")."}) -- 76
				return -- 76
			end -- 76
			local main = Content:load(file) or "" -- 78
			if __TS__ArraySome( -- 78
				__TS__StringSplit(main, "\n"), -- 79
				function(____, line) return __TS__StringStartsWith( -- 79
					__TS__StringTrim(line), -- 79
					"config/features" -- 79
				) and __TS__StringIncludes(line, "\"C#\"") end -- 79
			) or #Content:glob(project, {"**/*.gdextension", "!**/.*/**", "!**/node_modules/**"}) > 0 then -- 79
				____hasReturned = true -- 81
				____returnValue = finish({success = false, file = file, message = "Dora Godot projects do not support C#/Mono or native GDExtension sidecars."}) -- 81
				return -- 81
			end -- 81
			prepareGodotAssets(project) -- 82
			for ____, relative in ipairs({ -- 83
				"project.godot", -- 83
				table.unpack(Content:glob(project, { -- 83
					"**/*.gd", -- 83
					"**/*.tscn", -- 83
					"**/*.tres", -- 83
					"**/*.gdshader", -- 83
					"**/*.gdshaderinc", -- 83
					"!**/.*/**", -- 83
					"!**/node_modules/**", -- 83
					"!**/build/**", -- 83
					"!**/dist/**", -- 83
					"!**/addons/**" -- 87
				})) -- 87
			}) do -- 87
				if (cancelled and cancelled()) == true then -- 87
					____hasReturned = true -- 88
					____returnValue = finish({ -- 88
						success = false, -- 88
						file = file, -- 88
						interrupted = true, -- 88
						failureKind = "tool", -- 88
						message = "Godot build canceled." -- 88
					}) -- 88
					return -- 88
				end -- 88
				local target = Path(project, relative) -- 89
				local content = Content:load(target) -- 90
				if content == nil then -- 90
					____hasReturned = true -- 91
					____returnValue = finish({success = false, file = target, message = "Cannot read Godot source file."}) -- 91
					return -- 91
				end -- 91
				local checked = __TS__Await(checkGodotFile(project, target, content, false)) -- 92
				if checked.skipped then -- 92
					____hasReturned = true -- 93
					____returnValue = finish({success = false, file = target, failureKind = "tool", message = "Godot check was superseded by a newer editor request; retry the build."}) -- 93
					return -- 93
				end -- 93
				if not checked.success then -- 93
					local ____opt_5 = checked.info -- 93
					____hasReturned = true -- 94
					____returnValue = finish({ -- 94
						success = false, -- 94
						file = target, -- 94
						failureKind = ____opt_5 and __TS__ArraySome( -- 95
							checked.info, -- 95
							function(____, item) return item[1] == "tool" end -- 95
						) and "tool" or nil, -- 95
						message = checked.info ~= nil and #checked.info > 0 and table.concat( -- 96
							__TS__ArrayMap( -- 97
								checked.info, -- 97
								function(____, item) return (((((("res://" .. Path:getRelative(item[2], project)) .. ":") .. tostring(item[3])) .. ":") .. tostring(item[4])) .. ": ") .. item[5] end -- 97
							), -- 97
							"\n" -- 97
						) or "Embedded Godot compiler check failed." -- 97
					}) -- 97
					return -- 94
				end -- 94
				completed[#completed + 1] = {success = true, file = target, message = "Godot validation passed (bundled runtime)."} -- 99
				Log( -- 101
					"Info", -- 101
					"Built Godot " .. Path( -- 101
						Path:getFilename(project), -- 101
						relative -- 101
					) -- 101
				) -- 101
			end -- 101
			____hasReturned = true -- 103
			____returnValue = finish({ -- 103
				success = true, -- 103
				file = file, -- 103
				message = tostring(#completed) .. " Godot file(s) passed validation." -- 103
			}) -- 103
			return -- 103
		end) -- 103
		____try = ____try.finally( -- 103
			____try, -- 103
			function() -- 103
				return __TS__AsyncAwaiter(function() -- 103
					activeProjects:delete(project) -- 105
				end) -- 105
			end -- 105
		) -- 105
		__TS__Await(____try) -- 69
		if ____hasReturned then -- 69
			return ____awaiter_resolve(nil, ____returnValue) -- 69
		end -- 69
	end) -- 69
end -- 62
return ____exports -- 62