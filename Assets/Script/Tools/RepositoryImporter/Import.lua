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
	for ____, item in ipairs(Content:getAllFiles(root)) do -- 19
		do -- 19
			local file = string.gsub(item, "\\", "/") -- 20
			if __TS__StringStartsWith(file, ".") or (string.find(file, "/%.")) ~= nil or (string.find( -- 20
				"/" .. string.lower(file), -- 21
				"/node_modules/", -- 21
				1, -- 21
				true -- 21
			)) ~= nil then -- 21
				goto __continue7 -- 21
			end -- 21
			local ext = string.match( -- 22
				string.lower(file), -- 22
				"init%.(%w+)$" -- 22
			) -- 22
			if ext == nil or string.lower(Path:getName(file)) ~= "init" or priority[ext] == nil then -- 22
				goto __continue7 -- 23
			end -- 23
			local ____, depth = string.gsub(file, "/", "") -- 24
			if depth < bestDepth or depth == bestDepth and (priority[ext] < bestPriority or priority[ext] == bestPriority and (best == nil or file < best)) then -- 24
				best = file -- 26
				bestDepth = depth -- 26
				bestPriority = priority[ext] -- 26
			end -- 26
		end -- 26
		::__continue7:: -- 26
	end -- 26
	local ____temp_0 -- 29
	if best == nil then -- 29
		____temp_0 = nil -- 29
	else -- 29
		____temp_0 = Path(root, best) -- 29
	end -- 29
	return ____temp_0 -- 29
end -- 16
function ____exports.importRepository(url, operation) -- 43
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 43
		local repository = ____exports.normalizeRepository(url) -- 44
		if not repository then -- 44
			error( -- 45
				__TS__New(Error, "Use a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode."), -- 45
				0 -- 45
			) -- 45
		end -- 45
		local host, owner, repo = string.match(repository, "^https://([^/]+)/([^/]+)/([^/]+)$") -- 46
		local name = (((owner .. "-") .. repo) .. "-") .. host -- 47
		local root = Path(Content.writablePath, name) -- 48
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 50
		if not Content:exist(root) and Content:load(Path(legacyRoot, ".git", "dora-import-repository")) == repository then -- 50
			root = legacyRoot -- 51
		end -- 51
		local marker = Path(root, ".git", "dora-import-repository") -- 52
		if Content:exist(root) then -- 52
			if not Content:isdir(root) or Content:load(marker) ~= repository then -- 52
				error( -- 54
					__TS__New(Error, "The destination already exists and belongs to another project."), -- 54
					0 -- 54
				) -- 54
			end -- 54
			local entry = ____exports.findEntry(root) -- 55
			if not entry then -- 55
				error( -- 56
					__TS__New(Error, "The local project has no init entry."), -- 56
					0 -- 56
				) -- 56
			end -- 56
			return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 56
		end -- 56
		local temporary -- 59
		repeat -- 59
			do -- 59
				temporary = Path( -- 60
					Content.writablePath, -- 60
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 60
				) -- 60
			end -- 60
		until not Content:exist(temporary) -- 60
		local ____hasReturned, ____returnValue -- 60
		local ____try = __TS__AsyncAwaiter(function() -- 60
			operation.phase = "clone" -- 62
			local command = (("clone --depth 1 --no-tags --no-lfs --read-timeout 5m " .. quoteGitArgument(repository)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 64
				timeout = false, -- 65
				isCanceled = function() return operation.canceled end, -- 66
				onStatus = function(status) -- 67
					operation.status = status -- 67
				end -- 67
			} -- 67
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 69
			if operation.canceled then -- 69
				error( -- 70
					__TS__New(Error, "Canceled"), -- 70
					0 -- 70
				) -- 70
			end -- 70
			local ____temp_5 = not clone.success -- 71
			if ____temp_5 then -- 71
				local ____opt_3 = clone.status -- 71
				local ____opt_1 = ____opt_3 and ____opt_3.data -- 71
				____temp_5 = (____opt_1 and ____opt_1.retryable) == true -- 71
			end -- 71
			if ____temp_5 then -- 71
				if Content:exist(temporary) and not Content:remove(temporary) then -- 71
					error( -- 74
						__TS__New(Error, "Could not clear the interrupted download."), -- 74
						0 -- 74
					) -- 74
				end -- 74
				operation.retrying = true -- 75
				operation.status = nil -- 76
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 77
			end -- 77
			if operation.canceled then -- 77
				error( -- 79
					__TS__New(Error, "Canceled"), -- 79
					0 -- 79
				) -- 79
			end -- 79
			if not clone.success then -- 79
				error( -- 80
					__TS__New(Error, clone.message or "Clone failed"), -- 80
					0 -- 80
				) -- 80
			end -- 80
			operation.phase = "verify" -- 81
			operation.status = nil -- 82
			local verified = __TS__Await(runGit( -- 83
				temporary, -- 83
				"verify-resource", -- 83
				{isCanceled = function() return operation.canceled end} -- 83
			)) -- 83
			if operation.canceled then -- 83
				error( -- 84
					__TS__New(Error, "Canceled"), -- 84
					0 -- 84
				) -- 84
			end -- 84
			if not verified.success then -- 84
				error( -- 85
					__TS__New(Error, verified.message or "Project verification failed"), -- 85
					0 -- 85
				) -- 85
			end -- 85
			local entry = ____exports.findEntry(temporary) -- 86
			if not entry then -- 86
				error( -- 87
					__TS__New(Error, "The repository has no Dora init entry."), -- 87
					0 -- 87
				) -- 87
			end -- 87
			if not Content:save( -- 87
				Path(temporary, ".git", "dora-import-repository"), -- 88
				repository -- 88
			) then -- 88
				error( -- 88
					__TS__New(Error, "Could not record the repository."), -- 88
					0 -- 88
				) -- 88
			end -- 88
			if Content:exist(root) or not Content:move(temporary, root) then -- 88
				error( -- 91
					__TS__New(Error, "Could not move the project into the workspace."), -- 91
					0 -- 91
				) -- 91
			end -- 91
			____hasReturned = true -- 92
			____returnValue = { -- 92
				root = root, -- 92
				entry = Path( -- 92
					root, -- 92
					Path:getRelative(entry, temporary) -- 92
				), -- 92
				existing = false -- 92
			} -- 92
			return -- 92
		end) -- 92
		____try = ____try.finally( -- 92
			____try, -- 92
			function() -- 92
				return __TS__AsyncAwaiter(function() -- 92
					if Content:exist(temporary) then -- 92
						Content:remove(temporary) -- 94
					end -- 94
				end) -- 94
			end -- 94
		) -- 94
		__TS__Await(____try) -- 61
		if ____hasReturned then -- 61
			return ____awaiter_resolve(nil, ____returnValue) -- 61
		end -- 61
	end) -- 61
end -- 43
return ____exports -- 43