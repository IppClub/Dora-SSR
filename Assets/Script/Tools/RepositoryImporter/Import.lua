-- [ts]: Import.ts
local ____lualib = require("lualib_bundle") -- 1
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
function ____exports.parseRepository(input) -- 7
	local url = string.gsub(input, "^%s*(.-)%s*$", "%1") -- 8
	url = string.gsub(url, "/$", "") -- 9
	local commit -- 10
	local base, page = string.match(url, "^(https://[^/]+/[^/]+/[^/]+)/(.+)$") -- 11
	if base ~= nil and page ~= nil then -- 11
		local path = string.gsub(page, "^%-/", "") -- 13
		local view, hash = string.match(path, "^(%a+)/(%x+)$") -- 14
		if view ~= "commit" and view ~= "tree" or hash == nil or #hash ~= 40 then -- 14
			return -- 15
		end -- 15
		url = base -- 16
		commit = string.lower(hash) -- 17
	end -- 17
	url = string.gsub(url, "%.git$", "") -- 19
	local host, owner, repo = string.match(url, "^https://([%w%.%-]+)/([%w_.%-]+)/([%w_.%-]+)$") -- 20
	if host == nil or owner == nil or repo == nil or owner == "." or owner == ".." or repo == "." or repo == ".." then -- 20
		return -- 21
	end -- 21
	if host ~= "github.com" and host ~= "atomgit.com" and host ~= "gitee.com" and host ~= "gitcode.com" then -- 21
		return -- 22
	end -- 22
	return { -- 23
		url = url, -- 23
		host = host, -- 23
		owner = owner, -- 23
		repo = repo, -- 23
		commit = commit -- 23
	} -- 23
end -- 7
function ____exports.findEntry(root) -- 26
	local priority = { -- 27
		ts = 1, -- 27
		tsx = 2, -- 27
		yue = 3, -- 27
		tl = 4, -- 27
		lua = 5, -- 27
		xml = 6, -- 27
		wasm = 7 -- 27
	} -- 27
	local best -- 28
	local bestDepth = math.huge -- 28
	local bestPriority = math.huge -- 28
	for ____, item in ipairs(Content:getAllFiles(root)) do -- 29
		do -- 29
			local file = string.gsub(item, "\\", "/") -- 30
			if __TS__StringStartsWith(file, ".") or (string.find(file, "/%.")) ~= nil or (string.find( -- 30
				"/" .. string.lower(file), -- 31
				"/node_modules/", -- 31
				1, -- 31
				true -- 31
			)) ~= nil then -- 31
				goto __continue8 -- 31
			end -- 31
			local ext = string.match( -- 32
				string.lower(file), -- 32
				"init%.(%w+)$" -- 32
			) -- 32
			if ext == nil or string.lower(Path:getName(file)) ~= "init" or priority[ext] == nil then -- 32
				goto __continue8 -- 33
			end -- 33
			local ____, depth = string.gsub(file, "/", "") -- 34
			if depth < bestDepth or depth == bestDepth and (priority[ext] < bestPriority or priority[ext] == bestPriority and (best == nil or file < best)) then -- 34
				best = file -- 36
				bestDepth = depth -- 36
				bestPriority = priority[ext] -- 36
			end -- 36
		end -- 36
		::__continue8:: -- 36
	end -- 36
	local ____temp_0 -- 39
	if best == nil then -- 39
		____temp_0 = nil -- 39
	else -- 39
		____temp_0 = Path(root, best) -- 39
	end -- 39
	return ____temp_0 -- 39
end -- 26
function ____exports.importRepository(repository, operation) -- 53
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 53
		local ____repository_1 = repository -- 54
		local url = ____repository_1.url -- 54
		local host = ____repository_1.host -- 54
		local owner = ____repository_1.owner -- 54
		local repo = ____repository_1.repo -- 54
		local commit = ____repository_1.commit -- 54
		local name = ((((owner .. "-") .. repo) .. "-") .. host) .. (commit and "-" .. commit or "") -- 55
		local root = Path(Content.writablePath, name) -- 56
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 58
		if not commit and not Content:exist(root) and Content:load(Path(legacyRoot, ".git", "dora-import-repository")) == url then -- 58
			root = legacyRoot -- 59
		end -- 59
		do -- 59
			local copy = 1 -- 60
			while Content:exist(root) do -- 60
				do -- 60
					local marker = Path(root, ".git", "dora-import-repository") -- 61
					if not Content:isdir(root) or Content:load(marker) ~= url then -- 61
						error( -- 62
							__TS__New(Error, "The destination already exists and belongs to another project."), -- 62
							0 -- 62
						) -- 62
					end -- 62
					if commit then -- 62
						local options = {isCanceled = function() return operation.canceled end} -- 64
						local verified = __TS__Await(runGit(root, "verify-resource", options)) -- 65
						local status = __TS__Await(runGit(root, "status", options)) -- 66
						if operation.canceled then -- 66
							error( -- 67
								__TS__New(Error, "Canceled"), -- 67
								0 -- 67
							) -- 67
						end -- 67
						if not verified.success or not status.success then -- 67
							error( -- 68
								__TS__New(Error, verified.message or status.message or "Could not verify the local project."), -- 68
								0 -- 68
							) -- 68
						end -- 68
						local ____opt_4 = verified.status -- 68
						local ____opt_2 = ____opt_4 and ____opt_4.data -- 68
						local ____temp_10 = (____opt_2 and ____opt_2.commit) ~= commit -- 69
						if not ____temp_10 then -- 69
							local ____opt_8 = status.status -- 69
							local ____opt_6 = ____opt_8 and ____opt_8.data -- 69
							____temp_10 = (____opt_6 and ____opt_6.clean) ~= true -- 69
						end -- 69
						if ____temp_10 then -- 69
							root = Path( -- 71
								Content.writablePath, -- 71
								(name .. "-") .. tostring(copy + 1) -- 71
							) -- 71
							goto __continue16 -- 72
						end -- 72
					end -- 72
					local entry = ____exports.findEntry(root) -- 75
					if not entry then -- 75
						error( -- 76
							__TS__New(Error, "The local project has no init entry."), -- 76
							0 -- 76
						) -- 76
					end -- 76
					return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 76
				end -- 76
				::__continue16:: -- 76
				copy = copy + 1 -- 60
			end -- 60
		end -- 60
		local temporary -- 79
		repeat -- 79
			do -- 79
				temporary = Path( -- 80
					Content.writablePath, -- 80
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 80
				) -- 80
			end -- 80
		until not Content:exist(temporary) -- 80
		local ____hasReturned, ____returnValue -- 80
		local ____try = __TS__AsyncAwaiter(function() -- 80
			operation.phase = "clone" -- 82
			local command = ((("clone --depth 1 --no-tags --no-lfs --read-timeout 5m " .. (commit and ("--revision " .. commit) .. " " or "")) .. quoteGitArgument(url)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 84
				timeout = false, -- 85
				isCanceled = function() return operation.canceled end, -- 86
				onStatus = function(status) -- 87
					operation.status = status -- 87
				end -- 87
			} -- 87
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 89
			if operation.canceled then -- 89
				error( -- 90
					__TS__New(Error, "Canceled"), -- 90
					0 -- 90
				) -- 90
			end -- 90
			local ____temp_15 = not clone.success -- 91
			if ____temp_15 then -- 91
				local ____opt_13 = clone.status -- 91
				local ____opt_11 = ____opt_13 and ____opt_13.data -- 91
				____temp_15 = (____opt_11 and ____opt_11.retryable) == true -- 91
			end -- 91
			if ____temp_15 then -- 91
				if Content:exist(temporary) and not Content:remove(temporary) then -- 91
					error( -- 94
						__TS__New(Error, "Could not clear the interrupted download."), -- 94
						0 -- 94
					) -- 94
				end -- 94
				operation.retrying = true -- 95
				operation.status = nil -- 96
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 97
			end -- 97
			if operation.canceled then -- 97
				error( -- 99
					__TS__New(Error, "Canceled"), -- 99
					0 -- 99
				) -- 99
			end -- 99
			if not clone.success then -- 99
				error( -- 100
					__TS__New(Error, clone.message or "Clone failed"), -- 100
					0 -- 100
				) -- 100
			end -- 100
			operation.phase = "verify" -- 101
			operation.status = nil -- 102
			local verified = __TS__Await(runGit( -- 103
				temporary, -- 103
				"verify-resource", -- 103
				{isCanceled = function() return operation.canceled end} -- 103
			)) -- 103
			if operation.canceled then -- 103
				error( -- 104
					__TS__New(Error, "Canceled"), -- 104
					0 -- 104
				) -- 104
			end -- 104
			if not verified.success then -- 104
				error( -- 105
					__TS__New(Error, verified.message or "Project verification failed"), -- 105
					0 -- 105
				) -- 105
			end -- 105
			local ____commit_20 = commit -- 106
			if ____commit_20 then -- 106
				local ____opt_18 = verified.status -- 106
				local ____opt_16 = ____opt_18 and ____opt_18.data -- 106
				____commit_20 = (____opt_16 and ____opt_16.commit) ~= commit -- 106
			end -- 106
			if ____commit_20 then -- 106
				error( -- 106
					__TS__New(Error, "The downloaded project does not match the requested commit."), -- 106
					0 -- 106
				) -- 106
			end -- 106
			local entry = ____exports.findEntry(temporary) -- 107
			if not entry then -- 107
				error( -- 108
					__TS__New(Error, "The repository has no Dora init entry."), -- 108
					0 -- 108
				) -- 108
			end -- 108
			if not Content:save( -- 108
				Path(temporary, ".git", "dora-import-repository"), -- 109
				url -- 109
			) then -- 109
				error( -- 109
					__TS__New(Error, "Could not record the repository."), -- 109
					0 -- 109
				) -- 109
			end -- 109
			if Content:exist(root) or not Content:move(temporary, root) then -- 109
				error( -- 112
					__TS__New(Error, "Could not move the project into the workspace."), -- 112
					0 -- 112
				) -- 112
			end -- 112
			____hasReturned = true -- 113
			____returnValue = { -- 113
				root = root, -- 113
				entry = Path( -- 113
					root, -- 113
					Path:getRelative(entry, temporary) -- 113
				), -- 113
				existing = false -- 113
			} -- 113
			return -- 113
		end) -- 113
		____try = ____try.finally( -- 113
			____try, -- 113
			function() -- 113
				return __TS__AsyncAwaiter(function() -- 113
					if Content:exist(temporary) then -- 113
						Content:remove(temporary) -- 115
					end -- 115
				end) -- 115
			end -- 115
		) -- 115
		__TS__Await(____try) -- 81
		if ____hasReturned then -- 81
			return ____awaiter_resolve(nil, ____returnValue) -- 81
		end -- 81
	end) -- 81
end -- 53
return ____exports -- 53