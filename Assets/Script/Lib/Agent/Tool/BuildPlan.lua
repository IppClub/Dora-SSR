-- [ts]: BuildPlan.ts
local ____lualib = require("lualib_bundle") -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local Map = ____lualib.Map -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__Spread = ____lualib.__TS__Spread -- 1
local __TS__StringTrimEnd = ____lualib.__TS__StringTrimEnd -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ArrayUnshift = ____lualib.__TS__ArrayUnshift -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local xml = require("Dora").xml -- 4
local function isBuildSource(file) -- 6
	if Path:getExt(file) ~= "xml" or not (xml and xml.isDoraTag) then -- 6
		return true -- 7
	end -- 7
	local content = Content:load(file) -- 8
	if content == nil then -- 8
		return true -- 9
	end -- 9
	local withoutBom = string.gsub(content, "^﻿", "") -- 10
	local source = withoutBom -- 11
	while true do -- 11
		local rest = string.match(source, "^%s*<!%-%-.-%-%->(.*)$") -- 13
		local afterInstruction = string.match(source, "^%s*<%?.-%?>(.*)$") -- 14
		local remaining = rest or afterInstruction -- 15
		if remaining == nil then -- 15
			break -- 16
		end -- 16
		source = remaining -- 17
	end -- 17
	local tag = string.match(source, "^%s*<([%w_:%.%-]+)") -- 19
	return tag == nil or xml.isDoraTag(tag) -- 20
end -- 6
--- Index directories in one traversal, then assign each source to its nearest project.
function ____exports.createDirectoryBuildPlanner(Content, Path, isBuildSource) -- 33
	if isBuildSource == nil then -- 33
		isBuildSource = function() return true end -- 36
	end -- 36
	local luaSourceExtensions = __TS__New(Set, { -- 38
		"ts", -- 38
		"tsx", -- 38
		"tl", -- 38
		"yue", -- 38
		"xml" -- 38
	}) -- 38
	return function(directory, enclosingProject, exclusions, extensionLevels, singleProject) -- 39
		if exclusions == nil then -- 39
			exclusions = {} -- 42
		end -- 42
		if singleProject == nil then -- 42
			singleProject = false -- 44
		end -- 44
		directory = Path:getPath(Path(directory, "_")) -- 47
		local entries = __TS__ArrayMap( -- 48
			Content:glob( -- 48
				directory, -- 48
				{ -- 48
					"**", -- 49
					"!**/.agent/**", -- 49
					"!**/.git/**", -- 49
					"!**/.godot/**", -- 49
					"!**/.cache/**", -- 49
					"!**/.build/**", -- 50
					"!**/.www/**", -- 50
					"!**/.upload/**", -- 50
					"!**/.download/**", -- 50
					"!**/.native-export/**", -- 51
					"!**/node_modules/**", -- 51
					"!**/CMakeFiles/**", -- 52
					table.unpack(exclusions) -- 53
				}, -- 53
				extensionLevels, -- 54
				false -- 54
			), -- 54
			function(____, file) return Path(directory, file) end -- 54
		) -- 54
		local excluded = __TS__New(Set) -- 55
		for ____, file in ipairs(entries) do -- 56
			do -- 56
				if Path:getFilename(file) ~= ".dora-no-build" then -- 56
					goto __continue10 -- 57
				end -- 57
				local folder = Path:getPath(file) -- 58
				local hasTargets = false -- 59
				for ____, line in ipairs(__TS__StringSplit( -- 60
					table.concat( -- 60
						__TS__StringSplit( -- 60
							Content:load(file) or "", -- 60
							"\r" -- 60
						), -- 60
						"\n" -- 60
					), -- 60
					"\n" -- 60
				)) do -- 60
					do -- 60
						local target = __TS__StringTrim(line) -- 61
						if target == "" or __TS__StringStartsWith(target, "#") then -- 61
							goto __continue12 -- 62
						end -- 62
						hasTargets = true -- 63
						if Content:isAbsolutePath(target) then -- 63
							goto __continue12 -- 64
						end -- 64
						local relative = Path:getRelative( -- 65
							Path(folder, target), -- 65
							folder -- 65
						) -- 65
						if relative == "." or relative == ".." or __TS__StringStartsWith(relative, "../") or __TS__StringStartsWith(relative, "..\\") then -- 65
							goto __continue12 -- 66
						end -- 66
						excluded:add(Path(folder, relative)) -- 67
					end -- 67
					::__continue12:: -- 67
				end -- 67
				if not hasTargets then -- 67
					excluded:add(folder) -- 69
				end -- 69
			end -- 69
			::__continue10:: -- 69
		end -- 69
		local included = __TS__New(Map) -- 71
		local function isIncluded(dir) -- 72
			local cached = included:get(dir) -- 73
			if cached ~= nil then -- 73
				return cached -- 74
			end -- 74
			local parent = Path:getPath(dir) -- 75
			local result = not excluded:has(dir) and (dir == directory or parent ~= "" and parent ~= dir and isIncluded(parent)) -- 76
			included:set(dir, result) -- 77
			return result -- 78
		end -- 72
		local files = __TS__ArrayFilter( -- 80
			entries, -- 80
			function(____, file) return not excluded:has(file) and isIncluded(Path:getPath(file)) and isBuildSource(file) end -- 80
		) -- 80
		__TS__ArraySort(files) -- 81
		local sourceFiles = __TS__New(Set, files) -- 82
		local luaOutputs = __TS__New(Set) -- 83
		for ____, file in ipairs(files) do -- 84
			if luaSourceExtensions:has(Path:getExt(file)) and Path:getExt(Path:getName(file)) ~= "d" then -- 84
				luaOutputs:add(Path:replaceExt(file, "lua")) -- 86
			end -- 86
		end -- 86
		local projects = __TS__New(Map) -- 89
		local explicitRoots = __TS__New(Set) -- 90
		for ____, file in ipairs(files) do -- 91
			do -- 91
				local dir = Path:getPath(file) -- 92
				local name = Path:getFilename(file) -- 93
				if string.lower(Path:getName(file)) ~= "init" and name ~= "wa.mod" and name ~= "project.godot" then -- 93
					goto __continue25 -- 94
				end -- 94
				if singleProject and dir ~= directory and name ~= "wa.mod" and name ~= "project.godot" then -- 94
					goto __continue25 -- 97
				end -- 97
				local project = projects:get(dir) -- 98
				if not project then -- 98
					project = {projectRoot = dir, files = {}} -- 100
					projects:set(dir, project) -- 101
				end -- 101
				if name == "wa.mod" or name == "project.godot" then -- 101
					explicitRoots:add(dir) -- 103
				end -- 103
				if name == "project.godot" then -- 103
					project.godot = dir -- 104
				end -- 104
			end -- 104
			::__continue25:: -- 104
		end -- 104
		local roots = __TS__ArraySort( -- 108
			{__TS__Spread(projects:keys())}, -- 108
			function(____, a, b) return #a - #b end -- 108
		) -- 108
		for ____, dir in ipairs(roots) do -- 109
			do -- 109
				if explicitRoots:has(dir) or dir == directory then -- 109
					goto __continue33 -- 110
				end -- 110
				local parent = Path:getPath(dir) -- 111
				while parent ~= "" and parent ~= dir and not projects:has(parent) and parent ~= enclosingProject do -- 111
					local next = Path:getPath(parent) -- 113
					if next == parent then -- 113
						break -- 114
					end -- 114
					parent = next -- 115
				end -- 115
				local moduleRoot = (projects:has(parent) or parent == enclosingProject) and __TS__StringSplit( -- 117
					table.concat( -- 118
						__TS__StringSplit( -- 118
							Path:getRelative(dir, parent), -- 118
							"\\" -- 118
						), -- 118
						"/" -- 118
					), -- 118
					"/" -- 118
				)[1] or nil -- 118
				if moduleRoot == "Script" or moduleRoot == "Lib" or Content:exist(dir .. ".d.ts") then -- 118
					projects:delete(dir) -- 121
				end -- 121
			end -- 121
			::__continue33:: -- 121
		end -- 121
		local remainder = {projectRoot = enclosingProject, files = {}} -- 124
		local ownerByDirectory = __TS__New(Map) -- 125
		local function owner(dir) -- 126
			local existing = projects:get(dir) or ownerByDirectory:get(dir) -- 127
			if existing then -- 127
				return existing -- 128
			end -- 128
			local parent = Path:getPath(dir) -- 129
			local project = (dir == directory or parent == dir or parent == "") and remainder or owner(parent) -- 130
			ownerByDirectory:set(dir, project) -- 131
			return project -- 132
		end -- 126
		for ____, file in ipairs(files) do -- 134
			do -- 134
				if luaOutputs:has(file) then -- 134
					local lines = __TS__StringSplit( -- 136
						Content:read(file, 0, 256) or "", -- 136
						"\n", -- 136
						2 -- 136
					) -- 136
					local header = __TS__StringTrimEnd(lines[1]) == "-- tic80" and (lines[2] or "") or lines[1]
					local sourceExt = __TS__StringStartsWith(header, "-- [") and __TS__StringIncludes(header, "]:") and string.sub(
						__TS__StringSplit(header, "]:", 2)[1], -- 138
						5 -- 138
					) or "" -- 138
					if luaSourceExtensions:has(sourceExt) and sourceFiles:has(Path:replaceExt(file, sourceExt)) then -- 138
						goto __continue41 -- 140
					end -- 140
				end -- 140
				local ____owner_result_files_2 = owner(Path:getPath(file)).files -- 140
				____owner_result_files_2[#____owner_result_files_2 + 1] = file -- 142
			end -- 142
			::__continue41:: -- 142
		end -- 142
		local units = {__TS__Spread(projects:values())} -- 144
		if #remainder.files > 0 then -- 144
			__TS__ArrayUnshift(units, remainder) -- 145
		end -- 145
		return units -- 146
	end -- 39
end -- 33
____exports.planDirectoryBuild = ____exports.createDirectoryBuildPlanner(Content, Path, isBuildSource) -- 150
return ____exports -- 150