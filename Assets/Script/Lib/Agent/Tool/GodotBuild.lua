-- [ts]: GodotBuild.ts
local ____lualib = require("lualib_bundle") -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local Map = ____lualib.Map -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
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
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local GodotNode = ____Dora.GodotNode -- 2
local Path = ____Dora.Path -- 2
local Log = ____Dora.Log -- 2
local ____GodotCheck = require("Agent.Tool.GodotCheck") -- 3
local checkGodotFile = ____GodotCheck.checkGodotFile -- 3
local ____Utils = require("Agent.Utils") -- 5
local safeJsonDecode = ____Utils.safeJsonDecode -- 5
____exports.GODOT_RUNTIME_VERSION = "4.7.2" -- 7
local activeProjects = __TS__New(Set) -- 8
local pendingImports = __TS__New(Map) -- 10
function ____exports.findGodotProject(workDir, target) -- 13
	workDir = Path:getPath(Path(workDir, "project.godot")) -- 14
	target = Path(target) -- 15
	local dir = Content:isdir(target) and Path:getPath(Path(target, "project.godot")) or Path:getPath(target) -- 16
	while dir == workDir or __TS__StringStartsWith(dir, workDir .. "/") do -- 16
		if Content:exist(Path(dir, "project.godot")) then -- 16
			return dir -- 18
		end -- 18
		if dir == workDir then -- 18
			break -- 19
		end -- 19
		local parent = Path:getPath(dir) -- 20
		if parent == dir then -- 20
			break -- 21
		end -- 21
		dir = parent -- 22
	end -- 22
	return nil -- 24
end -- 13
local function prepareGodotAssets(project, cancelled) -- 28
	if GodotNode == nil or type(GodotNode.importProjectAsync) ~= "function" then -- 28
		return __TS__Promise.resolve({project = project}) -- 29
	end -- 29
	local needPrepare = false -- 30
	for ____, imp in ipairs(Content:glob(project, {"**/*.import", "!**/.*/**", "!**/node_modules/**"})) do -- 31
		do -- 31
			local body = Content:load(Path(project, imp)) -- 32
			if type(body) ~= "string" then -- 32
				goto __continue9 -- 33
			end -- 33
			local source = string.match(body, "source_file%s*=%s*\"res://([^\"]+)\"") -- 34
			for dest in string.gmatch(body, "\"res://([^\"]+)\"") do -- 35
				if dest ~= source and not Content:exist(Path(project, dest)) then -- 35
					needPrepare = true -- 37
					break -- 38
				end -- 38
			end -- 38
			if needPrepare then -- 38
				break -- 41
			end -- 41
		end -- 41
		::__continue9:: -- 41
	end -- 41
	if not needPrepare then -- 41
		return __TS__Promise.resolve({project = project}) -- 43
	end -- 43
	local request = pendingImports:get(project) -- 44
	if request == nil then -- 44
		local pending = {} -- 46
		request = pending -- 47
		pendingImports:set(project, pending) -- 48
		Log("Info", "Importing missing Godot assets for " .. project) -- 49
		local ok, ____error = pcall( -- 50
			GodotNode.importProjectAsync, -- 50
			GodotNode, -- 50
			project, -- 50
			function(available, text) -- 50
				pendingImports:delete(project) -- 51
				local decoded = safeJsonDecode(text) -- 52
				local report = decoded -- 53
				if available and type(report) == "table" and (report and report.success) == true and type(report.project) == "string" then -- 53
					pending.result = {project = report.project} -- 55
				else -- 55
					pending.result = {error = type(report) == "table" and (report and report.message or text) or text} -- 57
				end -- 57
			end -- 50
		) -- 50
		if not ok then -- 50
			pendingImports:delete(project) -- 61
			return __TS__Promise.resolve({error = tostring(____error)}) -- 62
		end -- 62
	end -- 62
	local pending = request -- 67
	local deadline = App.runningTime + 1800 -- 68
	return __TS__New( -- 69
		__TS__Promise, -- 69
		function(____, resolve) -- 69
			Director.systemScheduler:schedule(function() -- 70
				if (cancelled and cancelled()) == true then -- 70
					resolve(nil, nil) -- 71
					return true -- 71
				end -- 71
				if pending.result ~= nil then -- 71
					resolve(nil, pending.result) -- 72
					return true -- 72
				end -- 72
				if App.runningTime >= deadline then -- 72
					resolve(nil, {error = "Godot project import timed out."}) -- 73
					return true -- 73
				end -- 73
				return false -- 74
			end) -- 70
		end -- 69
	) -- 69
end -- 28
function ____exports.buildGodotProject(project, cancelled) -- 80
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 80
		project = Path:getPath(Path(project, "project.godot")) -- 81
		local file = Path(project, "project.godot") -- 82
		local completed = {} -- 83
		local function finish(result) -- 84
			local ____result_8 = result -- 84
			local ____result_success_7 -- 84
			if result.success then -- 84
				____result_success_7 = completed -- 84
			else -- 84
				local ____array_6 = __TS__SparseArrayNew(table.unpack(completed)) -- 84
				__TS__SparseArrayPush(____array_6, result) -- 84
				____result_success_7 = {__TS__SparseArraySpread(____array_6)} -- 84
			end -- 84
			return __TS__ObjectAssign({}, ____result_8, {messages = ____result_success_7}) -- 84
		end -- 84
		local function interrupted() -- 85
			return finish({ -- 85
				success = false, -- 85
				file = file, -- 85
				interrupted = true, -- 85
				failureKind = "tool", -- 85
				message = "Godot build canceled." -- 85
			}) -- 85
		end -- 85
		if activeProjects:has(project) then -- 85
			return ____awaiter_resolve( -- 85
				nil, -- 85
				finish({success = false, file = file, failureKind = "tool", message = "A Godot build is already running for this project."}) -- 86
			) -- 86
		end -- 86
		activeProjects:add(project) -- 87
		local ____hasReturned, ____returnValue -- 87
		local ____try = __TS__AsyncAwaiter(function() -- 87
			if (cancelled and cancelled()) == true then -- 87
				____hasReturned = true -- 89
				____returnValue = interrupted() -- 89
				return -- 89
			end -- 89
			local format = string.match( -- 90
				Content:load(file) or "", -- 90
				"config_version%s*=%s*(%d+)" -- 90
			) -- 90
			if format ~= "5" then -- 90
				Log("Info", (("Skipping non-Godot-4 project (config_version=" .. format) .. "): ") .. project) -- 95
				____hasReturned = true -- 96
				____returnValue = finish({success = true, file = file, message = ("Skipped non-Godot-4 project (config_version=" .. format) .. ")."}) -- 96
				return -- 96
			end -- 96
			local main = Content:load(file) or "" -- 98
			if __TS__ArraySome( -- 98
				__TS__StringSplit(main, "\n"), -- 99
				function(____, line) return __TS__StringStartsWith( -- 99
					__TS__StringTrim(line), -- 99
					"config/features" -- 99
				) and __TS__StringIncludes(line, "\"C#\"") end -- 99
			) or #Content:glob(project, {"**/*.gdextension", "!**/.*/**", "!**/node_modules/**"}) > 0 then -- 99
				____hasReturned = true -- 101
				____returnValue = finish({success = false, file = file, message = "Dora Godot projects do not support C#/Mono or native GDExtension sidecars."}) -- 101
				return -- 101
			end -- 101
			local prepared = __TS__Await(prepareGodotAssets(project, cancelled)) -- 102
			if prepared == nil or (cancelled and cancelled()) == true then -- 102
				____hasReturned = true -- 103
				____returnValue = interrupted() -- 103
				return -- 103
			end -- 103
			if prepared.error ~= nil then -- 103
				____hasReturned = true -- 104
				____returnValue = finish({success = false, file = file, failureKind = "tool", message = "Godot project import failed: " .. prepared.error}) -- 104
				return -- 104
			end -- 104
			for ____, relative in ipairs({ -- 105
				"project.godot", -- 105
				table.unpack(Content:glob(project, { -- 105
					"**/*.gd", -- 105
					"**/*.tscn", -- 105
					"**/*.tres", -- 105
					"**/*.gdshader", -- 105
					"**/*.gdshaderinc", -- 105
					"!**/.*/**", -- 105
					"!**/node_modules/**", -- 105
					"!**/build/**", -- 105
					"!**/dist/**", -- 105
					"!**/addons/**" -- 109
				})) -- 109
			}) do -- 109
				if (cancelled and cancelled()) == true then -- 109
					____hasReturned = true -- 110
					____returnValue = interrupted() -- 110
					return -- 110
				end -- 110
				local target = Path(project, relative) -- 111
				local content = Content:load(target) -- 112
				if content == nil then -- 112
					____hasReturned = true -- 113
					____returnValue = finish({success = false, file = target, message = "Cannot read Godot source file."}) -- 113
					return -- 113
				end -- 113
				local checked = __TS__Await(checkGodotFile( -- 114
					prepared.project, -- 114
					Path(prepared.project, relative), -- 114
					content, -- 114
					false -- 114
				)) -- 114
				if (cancelled and cancelled()) == true then -- 114
					____hasReturned = true -- 115
					____returnValue = interrupted() -- 115
					return -- 115
				end -- 115
				if checked.skipped then -- 115
					____hasReturned = true -- 116
					____returnValue = finish({success = false, file = target, failureKind = "tool", message = "Godot check was superseded by a newer editor request; retry the build."}) -- 116
					return -- 116
				end -- 116
				if not checked.success then -- 116
					local ____opt_17 = checked.info -- 116
					____hasReturned = true -- 117
					____returnValue = finish({ -- 117
						success = false, -- 117
						file = target, -- 117
						failureKind = ____opt_17 and __TS__ArraySome( -- 118
							checked.info, -- 118
							function(____, item) return item[1] == "tool" end -- 118
						) and "tool" or nil, -- 118
						message = checked.info ~= nil and #checked.info > 0 and table.concat( -- 119
							__TS__ArrayMap( -- 120
								checked.info, -- 120
								function(____, item) return (((((("res://" .. Path:getRelative(item[2], prepared.project)) .. ":") .. tostring(item[3])) .. ":") .. tostring(item[4])) .. ": ") .. item[5] end -- 120
							), -- 120
							"\n" -- 120
						) or "Embedded Godot compiler check failed." -- 120
					}) -- 120
					return -- 117
				end -- 117
				completed[#completed + 1] = {success = true, file = target, message = "Godot validation passed (bundled runtime)."} -- 122
				Log( -- 124
					"Info", -- 124
					"Built Godot " .. Path( -- 124
						Path:getFilename(project), -- 124
						relative -- 124
					) -- 124
				) -- 124
			end -- 124
			____hasReturned = true -- 126
			____returnValue = finish({ -- 126
				success = true, -- 126
				file = file, -- 126
				message = tostring(#completed) .. " Godot file(s) passed validation." -- 126
			}) -- 126
			return -- 126
		end) -- 126
		____try = ____try.finally( -- 126
			____try, -- 126
			function() -- 126
				return __TS__AsyncAwaiter(function() -- 126
					activeProjects:delete(project) -- 128
				end) -- 128
			end -- 128
		) -- 128
		__TS__Await(____try) -- 88
		if ____hasReturned then -- 88
			return ____awaiter_resolve(nil, ____returnValue) -- 88
		end -- 88
	end) -- 88
end -- 80
return ____exports -- 80