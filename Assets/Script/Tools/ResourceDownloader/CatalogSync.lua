-- [ts]: CatalogSync.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local json = ____Dora.json -- 2
local Path = ____Dora.Path -- 2
local ____Catalog = require("Tools.ResourceDownloader.Catalog") -- 3
local loadCatalog = ____Catalog.loadCatalog -- 3
local ____Git = require("Tools.ResourceDownloader.Git") -- 4
local gitHeadFromStatus = ____Git.gitHeadFromStatus -- 4
local quoteGitArgument = ____Git.quoteGitArgument -- 4
local runGit = ____Git.runGit -- 4
local GITHUB_CATALOG_REMOTE = "https://github.com/ippclub/Dora-Catalog.git" -- 6
local ATOMGIT_CATALOG_REMOTE = "https://gitcode.com/ippclub/Dora-Catalog.git" -- 7
____exports.catalogRemotesForLocale = function(locale) -- 9
	local isChinese = string.match(locale, "^zh") -- 10
	return isChinese ~= nil and ({ATOMGIT_CATALOG_REMOTE, GITHUB_CATALOG_REMOTE}) or ({GITHUB_CATALOG_REMOTE, ATOMGIT_CATALOG_REMOTE}) -- 11
end -- 9
____exports.CATALOG_REMOTES = ____exports.catalogRemotesForLocale(App.locale) -- 16
local CACHE_TTL_SECONDS = 6 * 60 * 60 -- 55
local function cacheRoot() -- 57
	return Path(Content.appPath, ".cache", "resource-catalog") -- 57
end -- 57
local function repoPath() -- 58
	return Path( -- 58
		cacheRoot(), -- 58
		"repo" -- 58
	) -- 58
end -- 58
local function statePath() -- 59
	return Path( -- 59
		cacheRoot(), -- 59
		"state.json" -- 59
	) -- 59
end -- 59
local function readState() -- 61
	local file = statePath() -- 62
	if not Content:exist(file) then -- 62
		return nil -- 63
	end -- 63
	local decoded, err = json.decode(Content:load(file)) -- 64
	if err ~= nil or type(decoded) ~= "table" or decoded == nil then -- 64
		return nil -- 65
	end -- 65
	local state = decoded -- 66
	if state.schemaVersion ~= 1 or type(state.commit) ~= "string" or type(state.source) ~= "string" or type(state.syncedAt) ~= "string" or type(state.checkedAt) ~= "number" then -- 66
		return nil -- 72
	end -- 72
	return state -- 74
end -- 61
local function writeState(state) -- 77
	local text = json.encode(state) -- 78
	return text ~= nil and Content:save( -- 79
		statePath(), -- 79
		text -- 79
	) -- 79
end -- 77
local function emitStatus(options, progress, message, source) -- 82
	if options.onStatus then -- 82
		options:onStatus({progress = progress, message = message, source = source}) -- 88
	end -- 88
end -- 82
local function snapshotFrom(path, state) -- 91
	local catalog = loadCatalog(path) -- 95
	if #catalog.resources == 0 then -- 95
		return {success = false, message = "catalog contains no usable resources"} -- 97
	end -- 97
	if #catalog.issues > 0 then -- 97
		local first = catalog.issues[1] -- 100
		return {success = false, message = (("catalog validation failed at " .. (first.project ~= "" and first.project or "root")) .. ": ") .. first.message} -- 101
	end -- 101
	return {success = true, snapshot = {catalog = catalog, commit = state.commit, source = state.source, syncedAt = state.syncedAt}} -- 106
end -- 91
local mobileCache -- 119
____exports.loadCachedCatalog = function(mobile) -- 120
	if mobile == nil then -- 120
		mobile = false -- 120
	end -- 120
	local state = readState() -- 121
	local path = repoPath() -- 122
	if not state or not Content:isdir(path) then -- 122
		return {success = false, message = "no catalog cache is available"} -- 124
	end -- 124
	if mobile and (mobileCache and mobileCache.path) == path and mobileCache.snapshot.commit == state.commit and mobileCache.snapshot.syncedAt == state.syncedAt and mobileCache.snapshot.source == state.source then -- 124
		return {success = true, usedCache = true, snapshot = mobileCache.snapshot} -- 128
	end -- 128
	local result = snapshotFrom(path, state) -- 130
	if mobile and result.snapshot then -- 130
		mobileCache = {path = path, snapshot = result.snapshot} -- 131
	end -- 131
	if result.success then -- 131
		result.usedCache = true -- 132
	end -- 132
	return result -- 133
end -- 120
____exports.syncCatalog = function(options) -- 136
	if options == nil then -- 136
		options = {} -- 136
	end -- 136
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 136
		local remotes = options.remotes ~= nil and #options.remotes > 0 and options.remotes or ____exports.CATALOG_REMOTES -- 137
		local existingState = readState() -- 140
		local cached = ____exports.loadCachedCatalog(options.mobile) -- 141
		if not options.force and cached.success and existingState and (existingState.preferredSource or existingState.source) == remotes[1] and os.time() - existingState.checkedAt < CACHE_TTL_SECONDS then -- 141
			return ____awaiter_resolve(nil, cached) -- 141
		end -- 141
		local root = cacheRoot() -- 149
		if not Content:mkdir(root) and not Content:isdir(root) then -- 149
			return ____awaiter_resolve(nil, cached.success and cached or ({success = false, message = "failed to create catalog cache directory"})) -- 149
		end -- 149
		local lastMessage = "catalog sources are unavailable" -- 153
		local candidateName = "candidate" -- 154
		local candidatePath = Path(root, candidateName) -- 155
		for ____, source in ipairs(remotes) do -- 156
			do -- 156
				if options.isCanceled and options:isCanceled() then -- 156
					return ____awaiter_resolve(nil, {success = false, message = "catalog synchronization canceled"}) -- 156
				end -- 156
				if Content:exist(candidatePath) then -- 156
					Content:remove(candidatePath) -- 160
				end -- 160
				emitStatus(options, 0.02, "Connecting to catalog", source) -- 161
				local cloneResult = __TS__Await(runGit( -- 162
					root, -- 163
					(("clone " .. quoteGitArgument(source)) .. " ") .. quoteGitArgument(candidateName), -- 163
					{ -- 165
						timeout = 300, -- 166
						isCanceled = options.isCanceled, -- 167
						onStatus = function(____, status) -- 168
							emitStatus( -- 169
								options, -- 170
								math.max( -- 171
									0.03, -- 171
									math.min(0.78, status.progress * 0.78) -- 171
								), -- 171
								status.message or "Receiving catalog", -- 172
								source -- 173
							) -- 173
						end -- 168
					} -- 168
				)) -- 168
				if not cloneResult.success then -- 168
					Content:remove(candidatePath) -- 179
					lastMessage = cloneResult.message or "failed to clone catalog" -- 180
					goto __continue24 -- 181
				end -- 181
				local commit = gitHeadFromStatus(cloneResult.status) -- 183
				if not commit then -- 183
					Content:remove(candidatePath) -- 185
					lastMessage = "catalog clone did not return a commit hash" -- 186
					goto __continue24 -- 187
				end -- 187
				emitStatus(options, 0.82, "Validating catalog entries", source) -- 189
				local candidateState = { -- 190
					schemaVersion = 1, -- 191
					commit = commit, -- 192
					source = source, -- 193
					syncedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 194
					checkedAt = os.time(), -- 195
					preferredSource = remotes[1] -- 196
				} -- 196
				local candidateSnapshot = snapshotFrom(candidatePath, candidateState) -- 198
				if not candidateSnapshot.success then -- 198
					Content:remove(candidatePath) -- 200
					lastMessage = candidateSnapshot.message or "catalog validation failed" -- 201
					goto __continue24 -- 202
				end -- 202
				local currentPath = repoPath() -- 204
				local backupPath = Path(root, "repo-backup") -- 205
				if Content:exist(backupPath) then -- 205
					Content:remove(backupPath) -- 206
				end -- 206
				if Content:exist(currentPath) and not Content:move(currentPath, backupPath) then -- 206
					Content:remove(candidatePath) -- 208
					lastMessage = "failed to prepare catalog cache replacement" -- 209
					goto __continue24 -- 210
				end -- 210
				if not Content:move(candidatePath, currentPath) then -- 210
					if Content:exist(backupPath) then -- 210
						Content:move(backupPath, currentPath) -- 213
					end -- 213
					Content:remove(candidatePath) -- 214
					lastMessage = "failed to activate the downloaded catalog" -- 215
					goto __continue24 -- 216
				end -- 216
				if not writeState(candidateState) then -- 216
					Content:remove(currentPath) -- 219
					if Content:exist(backupPath) then -- 219
						Content:move(backupPath, currentPath) -- 220
					end -- 220
					lastMessage = "failed to save catalog state" -- 221
					goto __continue24 -- 222
				end -- 222
				if Content:exist(backupPath) then -- 222
					Content:remove(backupPath) -- 224
				end -- 224
				mobileCache = nil -- 225
				emitStatus(options, 1, "Catalog is ready", source) -- 226
				return ____awaiter_resolve( -- 226
					nil, -- 226
					____exports.loadCachedCatalog(options.mobile) -- 227
				) -- 227
			end -- 227
			::__continue24:: -- 227
		end -- 227
		if cached.success then -- 227
			cached.message = lastMessage -- 230
			cached.usedCache = true -- 231
			return ____awaiter_resolve(nil, cached) -- 231
		end -- 231
		return ____awaiter_resolve(nil, {success = false, message = lastMessage}) -- 231
	end) -- 231
end -- 136
return ____exports -- 136