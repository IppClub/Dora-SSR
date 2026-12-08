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
		if not Content:exist(root) and Content:load(Path(legacyRoot, ".git", "dora-import-repository")) == repository then -- 64
			root = legacyRoot -- 65
		end -- 65
		local marker = Path(root, ".git", "dora-import-repository") -- 66
		if Content:exist(root) then -- 66
			if not Content:isdir(root) or Content:load(marker) ~= repository then -- 66
				error( -- 68
					__TS__New(Error, "The destination already exists and belongs to another project."), -- 68
					0 -- 68
				) -- 68
			end -- 68
			local entry = ____exports.findEntry(root) -- 69
			if not entry then -- 69
				error( -- 70
					__TS__New(Error, "The local project has no Dora init entry or project.godot."), -- 70
					0 -- 70
				) -- 70
			end -- 70
			return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 70
		end -- 70
		local temporary -- 73
		repeat -- 73
			do -- 73
				temporary = Path( -- 74
					Content.writablePath, -- 74
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 74
				) -- 74
			end -- 74
		until not Content:exist(temporary) -- 74
		local ____hasReturned, ____returnValue -- 74
		local ____try = __TS__AsyncAwaiter(function() -- 74
			operation.phase = "clone" -- 76
			local command = (("clone --depth 1 --no-tags --no-lfs --read-timeout 5m " .. quoteGitArgument(repository)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 78
				timeout = false, -- 79
				isCanceled = function() return operation.canceled end, -- 80
				onStatus = function(status) -- 81
					operation.status = status -- 81
				end -- 81
			} -- 81
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 83
			if operation.canceled then -- 83
				error( -- 84
					__TS__New(Error, "Canceled"), -- 84
					0 -- 84
				) -- 84
			end -- 84
			local ____temp_4 = not clone.success -- 85
			if ____temp_4 then -- 85
				local ____opt_2 = clone.status -- 85
				local ____opt_0 = ____opt_2 and ____opt_2.data -- 85
				____temp_4 = (____opt_0 and ____opt_0.retryable) == true -- 85
			end -- 85
			if ____temp_4 then -- 85
				if Content:exist(temporary) and not Content:remove(temporary) then -- 85
					error( -- 88
						__TS__New(Error, "Could not clear the interrupted download."), -- 88
						0 -- 88
					) -- 88
				end -- 88
				operation.retrying = true -- 89
				operation.status = nil -- 90
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 91
			end -- 91
			if operation.canceled then -- 91
				error( -- 93
					__TS__New(Error, "Canceled"), -- 93
					0 -- 93
				) -- 93
			end -- 93
			if not clone.success then -- 93
				error( -- 94
					__TS__New(Error, clone.message or "Clone failed"), -- 94
					0 -- 94
				) -- 94
			end -- 94
			operation.phase = "verify" -- 95
			operation.status = nil -- 96
			local verified = __TS__Await(runGit( -- 97
				temporary, -- 97
				"verify-resource", -- 97
				{isCanceled = function() return operation.canceled end} -- 97
			)) -- 97
			if operation.canceled then -- 97
				error( -- 98
					__TS__New(Error, "Canceled"), -- 98
					0 -- 98
				) -- 98
			end -- 98
			if not verified.success then -- 98
				error( -- 99
					__TS__New(Error, verified.message or "Project verification failed"), -- 99
					0 -- 99
				) -- 99
			end -- 99
			local entry = ____exports.findEntry(temporary) -- 100
			if not entry then -- 100
				error( -- 101
					__TS__New(Error, "The repository has no Dora init entry or project.godot."), -- 101
					0 -- 101
				) -- 101
			end -- 101
			if not Content:save( -- 101
				Path(temporary, ".git", "dora-import-repository"), -- 102
				repository -- 102
			) then -- 102
				error( -- 102
					__TS__New(Error, "Could not record the repository."), -- 102
					0 -- 102
				) -- 102
			end -- 102
			if Content:exist(root) or not Content:move(temporary, root) then -- 102
				error( -- 105
					__TS__New(Error, "Could not move the project into the workspace."), -- 105
					0 -- 105
				) -- 105
			end -- 105
			____hasReturned = true -- 106
			____returnValue = { -- 106
				root = root, -- 106
				entry = entry == temporary and root or Path( -- 106
					root, -- 106
					Path:getRelative(entry, temporary) -- 106
				), -- 106
				existing = false -- 106
			} -- 106
			return -- 106
		end) -- 106
		____try = ____try.finally( -- 106
			____try, -- 106
			function() -- 106
				return __TS__AsyncAwaiter(function() -- 106
					if Content:exist(temporary) then -- 106
						Content:remove(temporary) -- 108
					end -- 108
				end) -- 108
			end -- 108
		) -- 108
		__TS__Await(____try) -- 75
		if ____hasReturned then -- 75
			return ____awaiter_resolve(nil, ____returnValue) -- 75
		end -- 75
	end) -- 75
end -- 57
return ____exports -- 57