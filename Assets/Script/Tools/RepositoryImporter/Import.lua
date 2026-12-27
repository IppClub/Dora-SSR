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
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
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
	local ____opt_0 = Director:findProjectEntry(root, true, true) -- 26
	return ____opt_0 and ____opt_0.file -- 27
end -- 26
function ____exports.importRepository(repository, operation) -- 40
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 40
		local ____repository_2 = repository -- 41
		local url = ____repository_2.url -- 41
		local host = ____repository_2.host -- 41
		local owner = ____repository_2.owner -- 41
		local repo = ____repository_2.repo -- 41
		local commit = ____repository_2.commit -- 41
		local name = ((((owner .. "-") .. repo) .. "-") .. host) .. (commit and "-" .. commit or "") -- 42
		local root = Path(Content.writablePath, name) -- 43
		local legacyRoot = Path(Content.writablePath, (((host .. "-") .. owner) .. "-") .. repo) -- 45
		local legacyMarker = Path(legacyRoot, ".git", "dora-import-repository") -- 46
		if not commit and not Content:exist(root) and Content:exist(legacyMarker) and Content:load(legacyMarker) == url then -- 46
			root = legacyRoot -- 47
		end -- 47
		do -- 47
			local copy = 1 -- 48
			while Content:exist(root) do -- 48
				do -- 48
					local marker = Path(root, ".git", "dora-import-repository") -- 49
					if not Content:isdir(root) or Content:load(marker) ~= url then -- 49
						error( -- 50
							__TS__New(Error, "The destination already exists and belongs to another project."), -- 50
							0 -- 50
						) -- 50
					end -- 50
					if commit then -- 50
						local options = {isCanceled = function() return operation.canceled end} -- 52
						local verified = __TS__Await(runGit(root, "verify-resource", options)) -- 53
						local status = __TS__Await(runGit(root, "status", options)) -- 54
						if operation.canceled then -- 54
							error( -- 55
								__TS__New(Error, "Canceled"), -- 55
								0 -- 55
							) -- 55
						end -- 55
						if not verified.success or not status.success then -- 55
							error( -- 56
								__TS__New(Error, verified.message or status.message or "Could not verify the local project."), -- 56
								0 -- 56
							) -- 56
						end -- 56
						local ____opt_5 = verified.status -- 56
						local ____opt_3 = ____opt_5 and ____opt_5.data -- 56
						local ____temp_11 = (____opt_3 and ____opt_3.commit) ~= commit -- 57
						if not ____temp_11 then -- 57
							local ____opt_9 = status.status -- 57
							local ____opt_7 = ____opt_9 and ____opt_9.data -- 57
							____temp_11 = (____opt_7 and ____opt_7.clean) ~= true -- 57
						end -- 57
						if ____temp_11 then -- 57
							root = Path( -- 59
								Content.writablePath, -- 59
								(name .. "-") .. tostring(copy + 1) -- 59
							) -- 59
							goto __continue11 -- 60
						end -- 60
					end -- 60
					local entry = ____exports.findEntry(root) -- 63
					if not entry then -- 63
						error( -- 64
							__TS__New(Error, "The local project has no supported project entry."), -- 64
							0 -- 64
						) -- 64
					end -- 64
					return ____awaiter_resolve(nil, {root = root, entry = entry, existing = true}) -- 64
				end -- 64
				::__continue11:: -- 64
				copy = copy + 1 -- 48
			end -- 48
		end -- 48
		local temporary -- 67
		repeat -- 67
			do -- 67
				temporary = Path( -- 68
					Content.writablePath, -- 68
					((".import-" .. tostring(os.time())) .. "-") .. tostring(math.random(1, 2147483647)) -- 68
				) -- 68
			end -- 68
		until not Content:exist(temporary) -- 68
		local ____hasReturned, ____returnValue -- 68
		local ____try = __TS__AsyncAwaiter(function() -- 68
			operation.phase = "clone" -- 70
			local command = ((("clone --depth 1 --no-tags --read-timeout 5m " .. (commit and ("--revision " .. commit) .. " " or "")) .. quoteGitArgument(url)) .. " ") .. quoteGitArgument(Path:getFilename(temporary))
			local options = { -- 72
				timeout = 1800, -- 76
				isCanceled = function() return operation.canceled end, -- 77
				onStatus = function(status) -- 78
					operation.status = status -- 78
				end -- 78
			} -- 78
			local clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 80
			if operation.canceled then -- 80
				error( -- 81
					__TS__New(Error, "Canceled"), -- 81
					0 -- 81
				) -- 81
			end -- 81
			local ____temp_16 = not clone.success -- 82
			if ____temp_16 then -- 82
				local ____opt_14 = clone.status -- 82
				local ____opt_12 = ____opt_14 and ____opt_14.data -- 82
				____temp_16 = (____opt_12 and ____opt_12.retryable) == true -- 82
			end -- 82
			if ____temp_16 then -- 82
				if Content:exist(temporary) and not Content:remove(temporary) then -- 82
					error( -- 85
						__TS__New(Error, "Could not clear the interrupted download."), -- 85
						0 -- 85
					) -- 85
				end -- 85
				operation.retrying = true -- 86
				operation.status = nil -- 87
				clone = __TS__Await(runGit(Content.writablePath, command, options)) -- 88
			end -- 88
			if operation.canceled then -- 88
				error( -- 90
					__TS__New(Error, "Canceled"), -- 90
					0 -- 90
				) -- 90
			end -- 90
			if not clone.success then -- 90
				error( -- 91
					__TS__New(Error, clone.message or "Clone failed"), -- 91
					0 -- 91
				) -- 91
			end -- 91
			operation.phase = "verify" -- 92
			operation.status = nil -- 93
			local verified = __TS__Await(runGit( -- 94
				temporary, -- 94
				"verify-resource", -- 94
				{isCanceled = function() return operation.canceled end} -- 94
			)) -- 94
			if operation.canceled then -- 94
				error( -- 95
					__TS__New(Error, "Canceled"), -- 95
					0 -- 95
				) -- 95
			end -- 95
			if not verified.success then -- 95
				error( -- 96
					__TS__New(Error, verified.message or "Project verification failed"), -- 96
					0 -- 96
				) -- 96
			end -- 96
			local ____commit_21 = commit -- 97
			if ____commit_21 then -- 97
				local ____opt_19 = verified.status -- 97
				local ____opt_17 = ____opt_19 and ____opt_19.data -- 97
				____commit_21 = (____opt_17 and ____opt_17.commit) ~= commit -- 97
			end -- 97
			if ____commit_21 then -- 97
				error( -- 97
					__TS__New(Error, "The downloaded project does not match the requested commit."), -- 97
					0 -- 97
				) -- 97
			end -- 97
			local entry = ____exports.findEntry(temporary) -- 98
			if not entry then -- 98
				error( -- 99
					__TS__New(Error, "The repository has no supported project entry."), -- 99
					0 -- 99
				) -- 99
			end -- 99
			if not Content:save( -- 99
				Path(temporary, ".git", "dora-import-repository"), -- 100
				url -- 100
			) then -- 100
				error( -- 100
					__TS__New(Error, "Could not record the repository."), -- 100
					0 -- 100
				) -- 100
			end -- 100
			if Content:exist(root) or not Content:move(temporary, root) then -- 100
				error( -- 103
					__TS__New(Error, "Could not move the project into the workspace."), -- 103
					0 -- 103
				) -- 103
			end -- 103
			____hasReturned = true -- 104
			____returnValue = { -- 104
				root = root, -- 104
				entry = entry == temporary and root or Path( -- 104
					root, -- 104
					Path:getRelative(entry, temporary) -- 104
				), -- 104
				existing = false -- 104
			} -- 104
			return -- 104
		end) -- 104
		____try = ____try.finally( -- 104
			____try, -- 104
			function() -- 104
				return __TS__AsyncAwaiter(function() -- 104
					if Content:exist(temporary) then -- 104
						Content:remove(temporary) -- 106
					end -- 106
				end) -- 106
			end -- 106
		) -- 106
		__TS__Await(____try) -- 69
		if ____hasReturned then -- 69
			return ____awaiter_resolve(nil, ____returnValue) -- 69
		end -- 69
	end) -- 69
end -- 40
return ____exports -- 40