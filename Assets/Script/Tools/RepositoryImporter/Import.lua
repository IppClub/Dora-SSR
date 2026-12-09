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
	local godotConfig -- 29
	local godotDepth = math.huge -- 30
	local ambiguousGodot = false -- 30
	for ____, item in ipairs(Content:getAllFiles(root)) do -- 31
		do -- 31
			local file = string.gsub(item, "\\", "/") -- 32
			if __TS__StringStartsWith(file, ".") or (string.find(file, "/%.")) ~= nil or (string.find( -- 32
				"/" .. string.lower(file), -- 33
				"/node_modules/", -- 33
				1, -- 33
				true -- 33
			)) ~= nil then -- 33
				goto __continue8 -- 33
			end -- 33
			local ____, depth = string.gsub(file, "/", "") -- 34
			if Path:getFilename(file) == "project.godot" then -- 34
				if depth < godotDepth then -- 34
					godotConfig = file -- 37
					godotDepth = depth -- 38
					ambiguousGodot = false -- 39
				elseif depth == godotDepth then -- 39
					ambiguousGodot = true -- 41
				end -- 41
				goto __continue8 -- 43
			end -- 43
			local ext = string.match( -- 45
				string.lower(file), -- 45
				"init%.(%w+)$" -- 45
			) -- 45
			if ext == nil or string.lower(Path:getName(file)) ~= "init" or priority[ext] == nil then -- 45
				goto __continue8 -- 46
			end -- 46
			if depth < bestDepth or depth == bestDepth and (priority[ext] < bestPriority or priority[ext] == bestPriority and (best == nil or file < best)) then -- 46
				best = file -- 48
				bestDepth = depth -- 48
				bestPriority = priority[ext] -- 48
			end -- 48
		end -- 48
		::__continue8:: -- 48
	end -- 48
	local entry = best or godotConfig -- 51
	if entry == nil then -- 51
		return -- 52
	end -- 52
	return best == nil and ambiguousGodot and root or Path(root, entry) -- 53
end -- 26
function ____exports.importRepository(repository, operation) -- 67
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 67
		local ____repository_0 = repository -- 68
		local url = ____repository_0.url -- 68
		local host = ____repository_0.host -- 68
		local owner = ____repository_0.owner -- 68
		local repo = ____repository_0.repo -- 68
		local commit = ____repository_0.commit -- 68
		local name = ((((owner .. "-") .. repo) .. "-") .. host) .. (commit and "-" .. commit or "") -- 69
		local root = Path(Content.writablePath, name) -- 70
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 72
		local legacyMarker = Path(legacyRoot, ".git", "dora-import-repository") -- 73
		if not commit and not Content:exist(root) and Content:exist(legacyMarker) and Content:load(legacyMarker) == url then -- 73
			root = legacyRoot -- 74
		end -- 74
		do -- 74
			local copy = 1 -- 75
			while Content:exist(root) do -- 75
				do -- 75
					local marker = Path(root, ".git", "dora-import-repository") -- 76
					if not Content:isdir(root) or Content:load(marker) ~= url then -- 76
						error( -- 77
							__TS__New(Error, "The destination already exists and belongs to another project."), -- 77
							0 -- 77
						) -- 77
					end -- 77
					if commit then -- 77
						local options = {isCanceled = function() return operation.canceled end} -- 79
						local verified = __TS__Await(runGit(root, "verify-resource", options)) -- 80
						local status = __TS__Await(runGit(root, "status", options)) -- 81
						if operation.canceled then -- 81
							error( -- 82
								__TS__New(Error, "Canceled"), -- 82
								0 -- 82
							) -- 82
						end -- 82
						if not verified.success or not status.success then -- 82
							error( -- 83
								__TS__New(Error, verified.message or status.message or "Could not verify the local project."), -- 83
								0 -- 83
							) -- 83
						end -- 83
						local ____opt_3 = verified.status -- 83
						local ____opt_1 = ____opt_3 and ____opt_3.data -- 83
						local ____temp_9 = (____opt_1 and ____opt_1.commit) ~= commit -- 84
						if not ____temp_9 then -- 84
							local ____opt_7 = status.status -- 84
							local ____opt_5 = ____opt_7 and ____opt_7.data -- 84
							____temp_9 = (____opt_5 and ____opt_5.clean) ~= true -- 84
						end -- 84
						if ____temp_9 then -- 84
							root = Path( -- 86
								Content.writablePath, -- 86
								(name .. "-") .. tostring(copy + 1) -- 86
							) -- 86
							goto __continue20 -- 87
						end -- 87
					end -- 87
					local entry = ____exports.findEntry(root) -- 90
					if not entry then -- 90
						error( -- 91
							__TS__New(Error, "The local project has no Dora init entry or project.godot."), -- 91
							0 -- 91
						) -- 91
					end -- 91
					return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 91
				end -- 91
				::__continue20:: -- 91
				copy = copy + 1 -- 75
			end -- 75
		end -- 75
		local temporary -- 94
		repeat -- 94
			do -- 94
				temporary = Path( -- 95
					Content.writablePath, -- 95
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 95
				) -- 95
			end -- 95
		until not Content:exist(temporary) -- 95
		local ____hasReturned, ____returnValue -- 95
		local ____try = __TS__AsyncAwaiter(function() -- 95
			operation.phase = "clone" -- 97
			local command = ((("clone --depth 1 --no-tags --read-timeout 5m " .. (commit and ("--revision " .. commit) .. " " or "")) .. quoteGitArgument(url)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 99
				timeout = false, -- 100
				isCanceled = function() return operation.canceled end, -- 101
				onStatus = function(status) -- 102
					operation.status = status -- 102
				end -- 102
			} -- 102
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 104
			if operation.canceled then -- 104
				error( -- 105
					__TS__New(Error, "Canceled"), -- 105
					0 -- 105
				) -- 105
			end -- 105
			local ____temp_14 = not clone.success -- 106
			if ____temp_14 then -- 106
				local ____opt_12 = clone.status -- 106
				local ____opt_10 = ____opt_12 and ____opt_12.data -- 106
				____temp_14 = (____opt_10 and ____opt_10.retryable) == true -- 106
			end -- 106
			if ____temp_14 then -- 106
				if Content:exist(temporary) and not Content:remove(temporary) then -- 106
					error( -- 109
						__TS__New(Error, "Could not clear the interrupted download."), -- 109
						0 -- 109
					) -- 109
				end -- 109
				operation.retrying = true -- 110
				operation.status = nil -- 111
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 112
			end -- 112
			if operation.canceled then -- 112
				error( -- 114
					__TS__New(Error, "Canceled"), -- 114
					0 -- 114
				) -- 114
			end -- 114
			if not clone.success then -- 114
				error( -- 115
					__TS__New(Error, clone.message or "Clone failed"), -- 115
					0 -- 115
				) -- 115
			end -- 115
			operation.phase = "verify" -- 116
			operation.status = nil -- 117
			local verified = __TS__Await(runGit( -- 118
				temporary, -- 118
				"verify-resource", -- 118
				{isCanceled = function() return operation.canceled end} -- 118
			)) -- 118
			if operation.canceled then -- 118
				error( -- 119
					__TS__New(Error, "Canceled"), -- 119
					0 -- 119
				) -- 119
			end -- 119
			if not verified.success then -- 119
				error( -- 120
					__TS__New(Error, verified.message or "Project verification failed"), -- 120
					0 -- 120
				) -- 120
			end -- 120
			local ____commit_19 = commit -- 121
			if ____commit_19 then -- 121
				local ____opt_17 = verified.status -- 121
				local ____opt_15 = ____opt_17 and ____opt_17.data -- 121
				____commit_19 = (____opt_15 and ____opt_15.commit) ~= commit -- 121
			end -- 121
			if ____commit_19 then -- 121
				error( -- 121
					__TS__New(Error, "The downloaded project does not match the requested commit."), -- 121
					0 -- 121
				) -- 121
			end -- 121
			local entry = ____exports.findEntry(temporary) -- 122
			if not entry then -- 122
				error( -- 123
					__TS__New(Error, "The repository has no Dora init entry or project.godot."), -- 123
					0 -- 123
				) -- 123
			end -- 123
			if not Content:save( -- 123
				Path(temporary, ".git", "dora-import-repository"), -- 124
				url -- 124
			) then -- 124
				error( -- 124
					__TS__New(Error, "Could not record the repository."), -- 124
					0 -- 124
				) -- 124
			end -- 124
			if Content:exist(root) or not Content:move(temporary, root) then -- 124
				error( -- 127
					__TS__New(Error, "Could not move the project into the workspace."), -- 127
					0 -- 127
				) -- 127
			end -- 127
			____hasReturned = true -- 128
			____returnValue = { -- 128
				root = root, -- 128
				entry = entry == temporary and root or Path( -- 128
					root, -- 128
					Path:getRelative(entry, temporary) -- 128
				), -- 128
				existing = false -- 128
			} -- 128
			return -- 128
		end) -- 128
		____try = ____try.finally( -- 128
			____try, -- 128
			function() -- 128
				return __TS__AsyncAwaiter(function() -- 128
					if Content:exist(temporary) then -- 128
						Content:remove(temporary) -- 130
					end -- 130
				end) -- 130
			end -- 130
		) -- 130
		__TS__Await(____try) -- 96
		if ____hasReturned then -- 96
			return ____awaiter_resolve(nil, ____returnValue) -- 96
		end -- 96
	end) -- 96
end -- 67
return ____exports -- 67