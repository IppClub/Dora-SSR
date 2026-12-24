-- [ts]: Import.ts
local ____lualib = require("lualib_bundle") -- 1
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local GodotNode = ____Dora.GodotNode -- 2
local Path = ____Dora.Path -- 2
local json = ____Dora.json -- 2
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
	local ____opt_0 = Director:findProjectEntry(root, true, true) -- 26
	return ____opt_0 and ____opt_0.file -- 27
end -- 26
local function checkoutRepository(repository, operation) -- 41
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 41
		local ____repository_2 = repository -- 42
		local url = ____repository_2.url -- 42
		local host = ____repository_2.host -- 42
		local owner = ____repository_2.owner -- 42
		local repo = ____repository_2.repo -- 42
		local commit = ____repository_2.commit -- 42
		local name = ((((owner .. "-") .. repo) .. "-") .. host) .. (commit and "-" .. commit or "") -- 43
		local root = Path(Content.writablePath, name) -- 44
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 46
		local legacyMarker = Path(legacyRoot, ".git", "dora-import-repository") -- 47
		if not commit and not Content:exist(root) and Content:exist(legacyMarker) and Content:load(legacyMarker) == url then -- 47
			root = legacyRoot -- 48
		end -- 48
		do -- 48
			local copy = 1 -- 49
			while Content:exist(root) do -- 49
				do -- 49
					local marker = Path(root, ".git", "dora-import-repository") -- 50
					if not Content:isdir(root) or Content:load(marker) ~= url then -- 50
						error( -- 51
							__TS__New(Error, "The destination already exists and belongs to another project."), -- 51
							0 -- 51
						) -- 51
					end -- 51
					if commit then -- 51
						local options = {isCanceled = function() return operation.canceled end} -- 53
						local verified = __TS__Await(runGit(root, "verify-resource", options)) -- 54
						local status = __TS__Await(runGit(root, "status", options)) -- 55
						if operation.canceled then -- 55
							error( -- 56
								__TS__New(Error, "Canceled"), -- 56
								0 -- 56
							) -- 56
						end -- 56
						if not verified.success or not status.success then -- 56
							error( -- 57
								__TS__New(Error, verified.message or status.message or "Could not verify the local project."), -- 57
								0 -- 57
							) -- 57
						end -- 57
						local ____opt_5 = verified.status -- 57
						local ____opt_3 = ____opt_5 and ____opt_5.data -- 57
						local ____temp_11 = (____opt_3 and ____opt_3.commit) ~= commit -- 58
						if not ____temp_11 then -- 58
							local ____opt_9 = status.status -- 58
							local ____opt_7 = ____opt_9 and ____opt_9.data -- 58
							____temp_11 = (____opt_7 and ____opt_7.clean) ~= true -- 58
						end -- 58
						if ____temp_11 then -- 58
							root = Path( -- 60
								Content.writablePath, -- 60
								(name .. "-") .. tostring(copy + 1) -- 60
							) -- 60
							goto __continue11 -- 61
						end -- 61
					end -- 61
					local entry = ____exports.findEntry(root) -- 64
					if not entry then -- 64
						error( -- 65
							__TS__New(Error, "The local project has no supported project entry."), -- 65
							0 -- 65
						) -- 65
					end -- 65
					return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 65
				end -- 65
				::__continue11:: -- 65
				copy = copy + 1 -- 49
			end -- 49
		end -- 49
		local temporary -- 68
		repeat -- 68
			do -- 68
				temporary = Path( -- 69
					Content.writablePath, -- 69
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 69
				) -- 69
			end -- 69
		until not Content:exist(temporary) -- 69
		local ____hasReturned, ____returnValue -- 69
		local ____try = __TS__AsyncAwaiter(function() -- 69
			operation.phase = "clone" -- 71
			local command = ((("clone --depth 1 --no-tags --read-timeout 5m " .. (commit and ("--revision " .. commit) .. " " or "")) .. quoteGitArgument(url)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 73
				timeout = 1800, -- 77
				isCanceled = function() return operation.canceled end, -- 78
				onStatus = function(status) -- 79
					operation.status = status -- 79
				end -- 79
			} -- 79
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 81
			if operation.canceled then -- 81
				error( -- 82
					__TS__New(Error, "Canceled"), -- 82
					0 -- 82
				) -- 82
			end -- 82
			local ____temp_16 = not clone.success -- 83
			if ____temp_16 then -- 83
				local ____opt_14 = clone.status -- 83
				local ____opt_12 = ____opt_14 and ____opt_14.data -- 83
				____temp_16 = (____opt_12 and ____opt_12.retryable) == true -- 83
			end -- 83
			if ____temp_16 then -- 83
				if Content:exist(temporary) and not Content:remove(temporary) then -- 83
					error( -- 86
						__TS__New(Error, "Could not clear the interrupted download."), -- 86
						0 -- 86
					) -- 86
				end -- 86
				operation.retrying = true -- 87
				operation.status = nil -- 88
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 89
			end -- 89
			if operation.canceled then -- 89
				error( -- 91
					__TS__New(Error, "Canceled"), -- 91
					0 -- 91
				) -- 91
			end -- 91
			if not clone.success then -- 91
				error( -- 92
					__TS__New(Error, clone.message or "Clone failed"), -- 92
					0 -- 92
				) -- 92
			end -- 92
			operation.phase = "verify" -- 93
			operation.status = nil -- 94
			local verified = __TS__Await(runGit( -- 95
				temporary, -- 95
				"verify-resource", -- 95
				{isCanceled = function() return operation.canceled end} -- 95
			)) -- 95
			if operation.canceled then -- 95
				error( -- 96
					__TS__New(Error, "Canceled"), -- 96
					0 -- 96
				) -- 96
			end -- 96
			if not verified.success then -- 96
				error( -- 97
					__TS__New(Error, verified.message or "Project verification failed"), -- 97
					0 -- 97
				) -- 97
			end -- 97
			local ____commit_21 = commit -- 98
			if ____commit_21 then -- 98
				local ____opt_19 = verified.status -- 98
				local ____opt_17 = ____opt_19 and ____opt_19.data -- 98
				____commit_21 = (____opt_17 and ____opt_17.commit) ~= commit -- 98
			end -- 98
			if ____commit_21 then -- 98
				error( -- 98
					__TS__New(Error, "The downloaded project does not match the requested commit."), -- 98
					0 -- 98
				) -- 98
			end -- 98
			local entry = ____exports.findEntry(temporary) -- 99
			if not entry then -- 99
				error( -- 100
					__TS__New(Error, "The repository has no supported project entry."), -- 100
					0 -- 100
				) -- 100
			end -- 100
			if not Content:save( -- 100
				Path(temporary, ".git", "dora-import-repository"), -- 101
				url -- 101
			) then -- 101
				error( -- 101
					__TS__New(Error, "Could not record the repository."), -- 101
					0 -- 101
				) -- 101
			end -- 101
			if Content:exist(root) or not Content:move(temporary, root) then -- 101
				error( -- 104
					__TS__New(Error, "Could not move the project into the workspace."), -- 104
					0 -- 104
				) -- 104
			end -- 104
			____hasReturned = true -- 105
			____returnValue = { -- 105
				root = root, -- 105
				entry = entry == temporary and root or Path( -- 105
					root, -- 105
					Path:getRelative(entry, temporary) -- 105
				), -- 105
				existing = false -- 105
			} -- 105
			return -- 105
		end) -- 105
		____try = ____try.finally( -- 105
			____try, -- 105
			function() -- 105
				return __TS__AsyncAwaiter(function() -- 105
					if Content:exist(temporary) then -- 105
						Content:remove(temporary) -- 107
					end -- 107
				end) -- 107
			end -- 107
		) -- 107
		__TS__Await(____try) -- 70
		if ____hasReturned then -- 70
			return ____awaiter_resolve(nil, ____returnValue) -- 70
		end -- 70
	end) -- 70
end -- 41
function ____exports.importRepository(repository, operation) -- 111
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 111
		local project = __TS__Await(checkoutRepository(repository, operation)) -- 112
		if operation.canceled then -- 112
			error( -- 113
				__TS__New(Error, "Canceled"), -- 113
				0 -- 113
			) -- 113
		end -- 113
		local entry = Director:findProjectEntry(project.entry, false, true) -- 116
		if not entry then -- 116
			return ____awaiter_resolve(nil, project) -- 116
		end -- 116
		if entry.kind == "godot" then -- 116
			if Path:getFilename(entry.file) ~= "project.godot" then -- 116
				return ____awaiter_resolve(nil, project) -- 116
			end -- 116
		elseif entry.kind ~= "dora" or not Content:exist(Path(entry.root, "project.godot")) then -- 116
			return ____awaiter_resolve(nil, project) -- 116
		end -- 116
		operation.phase = "godot" -- 123
		__TS__Await(__TS__New( -- 124
			__TS__Promise, -- 124
			function(____, resolve, reject) -- 124
				GodotNode:importProjectAsync( -- 125
					entry.root, -- 125
					function(available, text) -- 125
						if operation.canceled then -- 125
							return reject( -- 126
								nil, -- 126
								__TS__New(Error, "Canceled") -- 126
							) -- 126
						end -- 126
						if not available then -- 126
							return reject( -- 127
								nil, -- 127
								__TS__New(Error, text) -- 127
							) -- 127
						end -- 127
						local report, ____error = json.decode(text) -- 128
						if not report or __TS__ArrayIsArray(report) then -- 128
							return reject( -- 129
								nil, -- 129
								__TS__New(Error, ____error or "Invalid Godot import response.") -- 129
							) -- 129
						end -- 129
						if report.success ~= true then -- 129
							local ____reject_24 = reject -- 130
							local ____Error_23 = Error -- 130
							local ____report_message_22 = report.message -- 130
							if ____report_message_22 == nil then -- 130
								____report_message_22 = "Godot asset import failed." -- 130
							end -- 130
							return ____reject_24( -- 130
								nil, -- 130
								__TS__New(____Error_23, ____report_message_22) -- 130
							) -- 130
						end -- 130
						resolve(nil) -- 131
					end, -- 125
					function(completed, total) -- 132
						if not operation.canceled and total > 0 then -- 132
							operation.assetProgress = (tostring(completed) .. " / ") .. tostring(total) -- 133
						end -- 133
					end -- 132
				) -- 132
			end -- 124
		)) -- 124
		return ____awaiter_resolve(nil, project) -- 124
	end) -- 124
end -- 111
return ____exports -- 111