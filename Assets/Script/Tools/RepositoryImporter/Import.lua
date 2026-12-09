-- [ts]: Import.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local ____Git = require("Tools.ResourceDownloader.Git") -- 3
local runGit = ____Git.runGit -- 3
local quoteGitArgument = ____Git.quoteGitArgument -- 3
function ____exports.normalizeRepository(input) -- 5
	local url = string.gsub(input, "^%s*(.-)%s*$", "%1") -- 6
	url = string.gsub(url, "/$", "") -- 7
	local host, owner, repo = string.match(url, "^https://([%w%.%-]+)/([%w_.%-]+)/([%w_.%-]+)$") -- 8
	if host == nil or owner == nil or repo == nil or owner == "." or owner == ".." or repo == "." or repo == ".." then -- 8
		return -- 9
	end -- 9
	if host ~= "github.com" and host ~= "atomgit.com" and host ~= "gitee.com" and host ~= "gitcode.com" then -- 9
		return -- 10
	end -- 10
	url = string.gsub(url, "%.git$", "") -- 11
	if __TS__StringEndsWith(url, "/") then -- 11
		return -- 12
	end -- 12
	return url -- 13
end -- 5
function ____exports.findEntry(root) -- 16
	local priority = { -- 17
		ts = 1, -- 17
		tsx = 2, -- 17
		yue = 3, -- 17
		tl = 4, -- 17
		lua = 5, -- 17
		xml = 6, -- 17
		wasm = 7 -- 17
	} -- 17
	local best -- 18
	local bestDepth = math.huge -- 18
	local bestPriority = math.huge -- 18
	local godotConfig -- 19
	local godotDepth = math.huge -- 20
	local ambiguousGodot = false -- 20
	for ____, item in ipairs(Content:getAllFiles(root)) do -- 21
		do -- 21
			local file = string.gsub(item, "\\", "/") -- 22
			if __TS__StringStartsWith(file, ".") or (string.find(file, "/%.")) ~= nil or (string.find( -- 22
				"/" .. string.lower(file), -- 23
				"/node_modules/", -- 23
				1, -- 23
				true -- 23
			)) ~= nil then -- 23
				goto __continue7 -- 23
			end -- 23
			local ____, depth = string.gsub(file, "/", "") -- 24
			if Path:getFilename(file) == "project.godot" then -- 24
				if depth < godotDepth then -- 24
					godotConfig = file -- 27
					godotDepth = depth -- 28
					ambiguousGodot = false -- 29
				elseif depth == godotDepth then -- 29
					ambiguousGodot = true -- 31
				end -- 31
				goto __continue7 -- 33
			end -- 33
			local ext = string.match( -- 35
				string.lower(file), -- 35
				"init%.(%w+)$" -- 35
			) -- 35
			if ext == nil or string.lower(Path:getName(file)) ~= "init" or priority[ext] == nil then -- 35
				goto __continue7 -- 36
			end -- 36
			if depth < bestDepth or depth == bestDepth and (priority[ext] < bestPriority or priority[ext] == bestPriority and (best == nil or file < best)) then -- 36
				best = file -- 38
				bestDepth = depth -- 38
				bestPriority = priority[ext] -- 38
			end -- 38
		end -- 38
		::__continue7:: -- 38
	end -- 38
	local entry = best or godotConfig -- 41
	if entry == nil then -- 41
		return -- 42
	end -- 42
	return best == nil and ambiguousGodot and root or Path(root, entry) -- 43
end -- 16
function ____exports.importRepository(url, operation) -- 57
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 57
		local repository = ____exports.normalizeRepository(url) -- 58
		if not repository then -- 58
			error( -- 59
				__TS__New(Error, "Use a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode."), -- 59
				0 -- 59
			) -- 59
		end -- 59
		local host, owner, repo = string.match(repository, "^https://([^/]+)/([^/]+)/([^/]+)$") -- 60
		local name = (((owner .. "-") .. repo) .. "-") .. host -- 61
		local root = Path(Content.writablePath, name) -- 62
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 64
		local legacyMarker = Path(legacyRoot, ".git", "dora-import-repository") -- 65
		if not Content:exist(root) and Content:exist(legacyMarker) and Content:load(legacyMarker) == repository then -- 65
			root = legacyRoot -- 66
		end -- 66
		local marker = Path(root, ".git", "dora-import-repository") -- 67
		if Content:exist(root) then -- 67
			if not Content:isdir(root) or Content:load(marker) ~= repository then -- 67
				error( -- 69
					__TS__New(Error, "The destination already exists and belongs to another project."), -- 69
					0 -- 69
				) -- 69
			end -- 69
			local entry = ____exports.findEntry(root) -- 70
			if not entry then -- 70
				error( -- 71
					__TS__New(Error, "The local project has no Dora init entry or project.godot."), -- 71
					0 -- 71
				) -- 71
			end -- 71
			return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 71
		end -- 71
		local temporary -- 74
		repeat -- 74
			do -- 74
				temporary = Path( -- 75
					Content.writablePath, -- 75
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 75
				) -- 75
			end -- 75
		until not Content:exist(temporary) -- 75
		local ____hasReturned, ____returnValue -- 75
		local ____try = __TS__AsyncAwaiter(function() -- 75
			operation.phase = "clone" -- 77
			local command = (("clone --depth 1 --no-tags --read-timeout 5m " .. quoteGitArgument(repository)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 79
				timeout = false, -- 80
				isCanceled = function() return operation.canceled end, -- 81
				onStatus = function(status) -- 82
					operation.status = status -- 82
				end -- 82
			} -- 82
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 84
			if operation.canceled then -- 84
				error( -- 85
					__TS__New(Error, "Canceled"), -- 85
					0 -- 85
				) -- 85
			end -- 85
			local ____temp_4 = not clone.success -- 86
			if ____temp_4 then -- 86
				local ____opt_2 = clone.status -- 86
				local ____opt_0 = ____opt_2 and ____opt_2.data -- 86
				____temp_4 = (____opt_0 and ____opt_0.retryable) == true -- 86
			end -- 86
			if ____temp_4 then -- 86
				if Content:exist(temporary) and not Content:remove(temporary) then -- 86
					error( -- 89
						__TS__New(Error, "Could not clear the interrupted download."), -- 89
						0 -- 89
					) -- 89
				end -- 89
				operation.retrying = true -- 90
				operation.status = nil -- 91
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 92
			end -- 92
			if operation.canceled then -- 92
				error( -- 94
					__TS__New(Error, "Canceled"), -- 94
					0 -- 94
				) -- 94
			end -- 94
			if not clone.success then -- 94
				error( -- 95
					__TS__New(Error, clone.message or "Clone failed"), -- 95
					0 -- 95
				) -- 95
			end -- 95
			operation.phase = "verify" -- 96
			operation.status = nil -- 97
			local verified = __TS__Await(runGit( -- 98
				temporary, -- 98
				"verify-resource", -- 98
				{isCanceled = function() return operation.canceled end} -- 98
			)) -- 98
			if operation.canceled then -- 98
				error( -- 99
					__TS__New(Error, "Canceled"), -- 99
					0 -- 99
				) -- 99
			end -- 99
			if not verified.success then -- 99
				error( -- 100
					__TS__New(Error, verified.message or "Project verification failed"), -- 100
					0 -- 100
				) -- 100
			end -- 100
			local entry = ____exports.findEntry(temporary) -- 101
			if not entry then -- 101
				error( -- 102
					__TS__New(Error, "The repository has no Dora init entry or project.godot."), -- 102
					0 -- 102
				) -- 102
			end -- 102
			if not Content:save( -- 102
				Path(temporary, ".git", "dora-import-repository"), -- 103
				repository -- 103
			) then -- 103
				error( -- 103
					__TS__New(Error, "Could not record the repository."), -- 103
					0 -- 103
				) -- 103
			end -- 103
			if Content:exist(root) or not Content:move(temporary, root) then -- 103
				error( -- 106
					__TS__New(Error, "Could not move the project into the workspace."), -- 106
					0 -- 106
				) -- 106
			end -- 106
			____hasReturned = true -- 107
			____returnValue = { -- 107
				root = root, -- 107
				entry = entry == temporary and root or Path( -- 107
					root, -- 107
					Path:getRelative(entry, temporary) -- 107
				), -- 107
				existing = false -- 107
			} -- 107
			return -- 107
		end) -- 107
		____try = ____try.finally( -- 107
			____try, -- 107
			function() -- 107
				return __TS__AsyncAwaiter(function() -- 107
					if Content:exist(temporary) then -- 107
						Content:remove(temporary) -- 109
					end -- 109
				end) -- 109
			end -- 109
		) -- 109
		__TS__Await(____try) -- 76
		if ____hasReturned then -- 76
			return ____awaiter_resolve(nil, ____returnValue) -- 76
		end -- 76
	end) -- 76
end -- 57
return ____exports -- 57