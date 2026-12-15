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
			local main = Content:load(file) -- 90
			if main == nil then -- 90
				____hasReturned = true -- 91
				____returnValue = finish({success = false, file = file, message = "Cannot read Godot project file."}) -- 91
				return -- 91
			end -- 91
			local format = string.match(main, "config_version%s*=%s*(%d+)") -- 92
			if format == nil then -- 92
				____hasReturned = true -- 93
				____returnValue = finish({success = false, file = file, message = "Missing config_version in project.godot. Dora builds require Godot 4 (config_version=5)."}) -- 93
				return -- 93
			end -- 93
			if format ~= "5" then -- 93
				Log("Info", (("Skipping non-Godot-4 project (config_version=" .. format) .. "): ") .. project) -- 98
				____hasReturned = true -- 99
				____returnValue = finish({success = true, file = file, message = ("Skipped non-Godot-4 project (config_version=" .. format) .. ")."}) -- 99
				return -- 99
			end -- 99
			if __TS__ArraySome( -- 99
				__TS__StringSplit(main, "\n"), -- 101
				function(____, line) return __TS__StringStartsWith( -- 101
					__TS__StringTrim(line), -- 101
					"config/features" -- 101
				) and __TS__StringIncludes(line, "\"C#\"") end -- 101
			) or #Content:glob(project, {"**/*.gdextension", "!**/.*/**", "!**/node_modules/**"}) > 0 then -- 101
				____hasReturned = true -- 103
				____returnValue = finish({success = false, file = file, message = "Dora Godot projects do not support C#/Mono or native GDExtension sidecars."}) -- 103
				return -- 103
			end -- 103
			local prepared = __TS__Await(prepareGodotAssets(project, cancelled)) -- 104
			if prepared == nil or (cancelled and cancelled()) == true then -- 104
				____hasReturned = true -- 105
				____returnValue = interrupted() -- 105
				return -- 105
			end -- 105
			if prepared.error ~= nil then -- 105
				____hasReturned = true -- 106
				____returnValue = finish({success = false, file = file, failureKind = "tool", message = "Godot project import failed: " .. prepared.error}) -- 106
				return -- 106
			end -- 106
			for ____, relative in ipairs({ -- 107
				"project.godot", -- 107
				table.unpack(Content:glob(project, { -- 107
					"**/*.gd", -- 107
					"**/*.tscn", -- 107
					"**/*.tres", -- 107
					"**/*.gdshader", -- 107
					"**/*.gdshaderinc", -- 107
					"!**/.*/**", -- 107
					"!**/node_modules/**", -- 107
					"!**/build/**", -- 107
					"!**/dist/**", -- 107
					"!**/addons/**" -- 111
				})) -- 111
			}) do -- 111
				if (cancelled and cancelled()) == true then -- 111
					____hasReturned = true -- 112
					____returnValue = interrupted() -- 112
					return -- 112
				end -- 112
				local target = Path(project, relative) -- 113
				local content = Content:load(target) -- 114
				if content == nil then -- 114
					____hasReturned = true -- 115
					____returnValue = finish({success = false, file = target, message = "Cannot read Godot source file."}) -- 115
					return -- 115
				end -- 115
				local checked = __TS__Await(checkGodotFile( -- 116
					prepared.project, -- 116
					Path(prepared.project, relative), -- 116
					content, -- 116
					false -- 116
				)) -- 116
				if (cancelled and cancelled()) == true then -- 116
					____hasReturned = true -- 117
					____returnValue = interrupted() -- 117
					return -- 117
				end -- 117
				if checked.skipped then -- 117
					____hasReturned = true -- 118
					____returnValue = finish({success = false, file = target, failureKind = "tool", message = "Godot check was superseded by a newer editor request; retry the build."}) -- 118
					return -- 118
				end -- 118
				if not checked.success then -- 118
					local ____opt_17 = checked.info -- 118
					____hasReturned = true -- 119
					____returnValue = finish({ -- 119
						success = false, -- 119
						file = target, -- 119
						failureKind = ____opt_17 and __TS__ArraySome( -- 120
							checked.info, -- 120
							function(____, item) return item[1] == "tool" end -- 120
						) and "tool" or nil, -- 120
						message = checked.info ~= nil and #checked.info > 0 and table.concat( -- 121
							__TS__ArrayMap( -- 122
								checked.info, -- 122
								function(____, item) return (((((("res://" .. Path:getRelative(item[2], prepared.project)) .. ":") .. tostring(item[3])) .. ":") .. tostring(item[4])) .. ": ") .. item[5] end -- 122
							), -- 122
							"\n" -- 122
						) or "Embedded Godot compiler check failed." -- 122
					}) -- 122
					return -- 119
				end -- 119
				completed[#completed + 1] = {success = true, file = target, message = "Godot validation passed (bundled runtime)."} -- 124
				Log( -- 126
					"Info", -- 126
					"Built Godot " .. Path( -- 126
						Path:getFilename(project), -- 126
						relative -- 126
					) -- 126
				) -- 126
			end -- 126
			____hasReturned = true -- 128
			____returnValue = finish({ -- 128
				success = true, -- 128
				file = file, -- 128
				message = tostring(#completed) .. " Godot file(s) passed validation." -- 128
			}) -- 128
			return -- 128
		end) -- 128
		____try = ____try.finally( -- 128
			____try, -- 128
			function() -- 128
				return __TS__AsyncAwaiter(function() -- 128
					activeProjects:delete(project) -- 130
				end) -- 130
			end -- 130
		) -- 130
		__TS__Await(____try) -- 88
		if ____hasReturned then -- 88
			return ____awaiter_resolve(nil, ____returnValue) -- 88
		end -- 88
	end) -- 88
end -- 80
return ____exports -- 80