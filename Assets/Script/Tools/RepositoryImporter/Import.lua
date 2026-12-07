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
local App = ____Dora.App -- 2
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
local function gitTransferStage(status) -- 39
	if status.state ~= "running" then -- 39
		return nil -- 40
	end -- 40
	local message = string.lower(status.message or "") -- 41
	if message == "running git clone" or message == "starting clone" then -- 41
		return "connecting" -- 42
	end -- 42
	if message == "downloading lfs objects" then -- 42
		return "lfs-batch" -- 43
	end -- 43
	if __TS__StringStartsWith(message, "downloading lfs objects ") then -- 43
		return "lfs-download" -- 44
	end -- 44
	local sideband = string.gsub(message, "^remote:%s*", "") -- 45
	local stage = string.match(sideband, "^(%a+) objects") -- 46
	if stage == "enumerating" or stage == "counting" or stage == "compressing" or stage == "receiving" then -- 46
		return stage -- 47
	end -- 47
	if __TS__StringStartsWith(sideband, "total ") then -- 47
		return "pack" -- 48
	end -- 48
	return nil -- 49
end -- 39
function ____exports.importRepository(url, operation) -- 55
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 55
		local repository = ____exports.normalizeRepository(url) -- 56
		if not repository then -- 56
			error( -- 57
				__TS__New(Error, "Use a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode."), -- 57
				0 -- 57
			) -- 57
		end -- 57
		local host, owner, repo = string.match(repository, "^https://([^/]+)/([^/]+)/([^/]+)$") -- 58
		local name = (((owner .. "-") .. repo) .. "-") .. host -- 59
		local root = Path(Content.writablePath, name) -- 60
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 62
		if not Content:exist(root) and Content:load(Path(legacyRoot, ".git", "dora-import-repository")) == repository then -- 62
			root = legacyRoot -- 63
		end -- 63
		local marker = Path(root, ".git", "dora-import-repository") -- 64
		if Content:exist(root) then -- 64
			if not Content:isdir(root) or Content:load(marker) ~= repository then -- 64
				error( -- 66
					__TS__New(Error, "The destination already exists and belongs to another project."), -- 66
					0 -- 66
				) -- 66
			end -- 66
			local entry = ____exports.findEntry(root) -- 67
			if not entry then -- 67
				error( -- 68
					__TS__New(Error, "The local project has no init entry."), -- 68
					0 -- 68
				) -- 68
			end -- 68
			return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 68
		end -- 68
		local temporary -- 71
		repeat -- 71
			do -- 71
				temporary = Path( -- 72
					Content.writablePath, -- 72
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 72
				) -- 72
			end -- 72
		until not Content:exist(temporary) -- 72
		local ____hasReturned, ____returnValue -- 72
		local ____try = __TS__AsyncAwaiter(function() -- 72
			operation.phase = "clone" -- 74
			local stage -- 75
			local lastActivity = App.runningTime -- 76
			local lastBytes = 0 -- 77
			local lastProgress = 0 -- 78
			local stalled = false -- 79
			local clone = __TS__Await(runGit( -- 80
				Content.writablePath, -- 80
				(("clone --depth 1 --no-lfs " .. quoteGitArgument(repository)) .. " ") .. quoteGitArgument(Path:getFilename(temporary)),
				{ -- 80
					timeout = false, -- 81
					isCanceled = function() -- 82
						if operation.canceled then -- 82
							return true -- 83
						end -- 83
						if stage == nil then -- 83
							return false -- 84
						end -- 84
						local idleLimit = stage == "connecting" and 90 or 120 -- 85
						stalled = App.runningTime - lastActivity >= idleLimit -- 86
						return stalled -- 87
					end, -- 82
					onStatus = function(____, status) -- 89
						operation.status = status -- 90
						local nextStage = gitTransferStage(status) -- 91
						local bytes = status.transferredBytes or 0 -- 92
						local counter = string.match(status.message or "", "(%d+)%%") -- 95
						local progress = tonumber(counter) or 0 -- 96
						if nextStage ~= stage or bytes > lastBytes or progress > lastProgress then -- 96
							lastActivity = App.runningTime -- 97
						end -- 97
						lastBytes = nextStage == stage and math.max(bytes, lastBytes) or bytes -- 98
						lastProgress = nextStage == stage and math.max(progress, lastProgress) or progress -- 99
						stage = nextStage -- 100
					end -- 89
				} -- 89
			)) -- 89
			if operation.canceled then -- 89
				error( -- 103
					__TS__New(Error, "Canceled"), -- 103
					0 -- 103
				) -- 103
			end -- 103
			if stalled then -- 103
				error( -- 104
					__TS__New(Error, "Git download stalled"), -- 104
					0 -- 104
				) -- 104
			end -- 104
			if not clone.success then -- 104
				error( -- 105
					__TS__New(Error, clone.message or "Clone failed"), -- 105
					0 -- 105
				) -- 105
			end -- 105
			operation.phase = "verify" -- 106
			operation.status = nil -- 107
			local verified = __TS__Await(runGit( -- 108
				temporary, -- 108
				"verify-resource", -- 108
				{isCanceled = function() return operation.canceled end} -- 108
			)) -- 108
			if operation.canceled then -- 108
				error( -- 109
					__TS__New(Error, "Canceled"), -- 109
					0 -- 109
				) -- 109
			end -- 109
			if not verified.success then -- 109
				error( -- 110
					__TS__New(Error, verified.message or "Project verification failed"), -- 110
					0 -- 110
				) -- 110
			end -- 110
			local entry = ____exports.findEntry(temporary) -- 111
			if not entry then -- 111
				error( -- 112
					__TS__New(Error, "The repository has no Dora init entry."), -- 112
					0 -- 112
				) -- 112
			end -- 112
			if not Content:save( -- 112
				Path(temporary, ".git", "dora-import-repository"), -- 113
				repository -- 113
			) then -- 113
				error( -- 113
					__TS__New(Error, "Could not record the repository."), -- 113
					0 -- 113
				) -- 113
			end -- 113
			if Content:exist(root) or not Content:move(temporary, root) then -- 113
				error( -- 116
					__TS__New(Error, "Could not move the project into the workspace."), -- 116
					0 -- 116
				) -- 116
			end -- 116
			____hasReturned = true -- 117
			____returnValue = { -- 117
				root = root, -- 117
				entry = Path( -- 117
					root, -- 117
					Path:getRelative(entry, temporary) -- 117
				), -- 117
				existing = false -- 117
			} -- 117
			return -- 117
		end) -- 117
		____try = ____try.finally( -- 117
			____try, -- 117
			function() -- 117
				return __TS__AsyncAwaiter(function() -- 117
					if Content:exist(temporary) then -- 117
						Content:remove(temporary) -- 119
					end -- 119
				end) -- 119
			end -- 119
		) -- 119
		__TS__Await(____try) -- 73
		if ____hasReturned then -- 73
			return ____awaiter_resolve(nil, ____returnValue) -- 73
		end -- 73
	end) -- 73
end -- 55
return ____exports -- 55