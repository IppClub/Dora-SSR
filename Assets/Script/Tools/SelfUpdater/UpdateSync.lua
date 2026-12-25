-- [ts]: UpdateSync.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local ____exports = {} -- 1
local releasePlatforms, prepareFromGitHub -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local HttpClient = ____Dora.HttpClient -- 2
local json = ____Dora.json -- 2
local Path = ____Dora.Path -- 2
local sleep = ____Dora.sleep -- 2
local thread = ____Dora.thread -- 2
local wait = ____Dora.wait -- 2
local ____Git = require("Tools.ResourceDownloader.Git") -- 3
local gitHeadFromStatus = ____Git.gitHeadFromStatus -- 3
local quoteGitArgument = ____Git.quoteGitArgument -- 3
local runGit = ____Git.runGit -- 3
local ____Manifest = require("Tools.SelfUpdater.Manifest") -- 4
local loadUpdateManifest = ____Manifest.loadUpdateManifest -- 5
local updatePlatformsForVersion = ____Manifest.updatePlatformsForVersion -- 6
local updatePackageFilename = ____Manifest.updatePackageFilename -- 7
function releasePlatforms(version, assets) -- 585
	local intelFile = updatePackageFilename(version, "macos-x86_64") -- 586
	return updatePlatformsForVersion( -- 587
		version, -- 587
		__TS__ArraySome( -- 587
			assets, -- 587
			function(____, asset) return asset.name == intelFile end -- 587
		) -- 587
	) -- 587
end -- 587
local ATOMGIT_RELEASES_REMOTE = "https://gitcode.com/ippclub/Dora-Releases.git" -- 13
local function cacheRoot() -- 78
	return Path(Content.appPath, ".cache", "self-updater") -- 78
end -- 78
local function repoPath() -- 79
	return Path( -- 79
		cacheRoot(), -- 79
		"repo" -- 79
	) -- 79
end -- 79
local function statePath() -- 80
	return Path( -- 80
		cacheRoot(), -- 80
		"state.json" -- 80
	) -- 80
end -- 80
local function emit(options, progress, message, source) -- 82
	if options.onProgress then -- 82
		options:onProgress({progress = progress, message = message, source = source}) -- 88
	end -- 88
end -- 82
local function localeIsChinese(locale) -- 91
	return (string.match(locale, "^zh")) ~= nil -- 91
end -- 91
____exports.updateSourcesForLocale = function(locale) return localeIsChinese(locale) and ({"AtomGit", "GitHub"}) or ({"GitHub", "AtomGit"}) end -- 93
local function readState() -- 97
	if not Content:exist(statePath()) then -- 97
		return nil -- 98
	end -- 98
	local decoded, err = json.decode(Content:load(statePath())) -- 99
	if err ~= nil or type(decoded) ~= "table" or decoded == nil then -- 99
		return nil -- 100
	end -- 100
	local state = decoded -- 101
	if state.schemaVersion ~= 1 or type(state.commit) ~= "string" or type(state.source) ~= "string" or type(state.signer) ~= "string" or type(state.verifiedAt) ~= "string" or type(state.checkedAt) ~= "number" then -- 101
		return nil -- 108
	end -- 108
	return state -- 110
end -- 97
local function writeState(state) -- 113
	local text = json.encode(state) -- 114
	return text ~= nil and Content:save( -- 115
		statePath(), -- 115
		text -- 115
	) -- 115
end -- 113
local function snapshotFrom(path, state) -- 118
	local result = loadUpdateManifest(path) -- 119
	if not result.manifest then -- 119
		return {success = false, message = result.message or "invalid update manifest"} -- 120
	end -- 120
	return {success = true, snapshot = { -- 121
		source = "AtomGit", -- 124
		manifest = result.manifest, -- 125
		commit = state.commit, -- 126
		remote = state.source, -- 127
		signer = state.signer, -- 128
		verifiedAt = state.verifiedAt -- 129
	}} -- 129
end -- 118
____exports.loadCachedUpdateManifest = function() -- 134
	local state = readState() -- 135
	if not state or not Content:isdir(repoPath()) then -- 135
		return {success = false, message = "no verified update metadata cache is available"} -- 137
	end -- 137
	local result = snapshotFrom( -- 139
		repoPath(), -- 139
		state -- 139
	) -- 139
	if result.success then -- 139
		result.usedCache = true -- 140
	end -- 140
	return result -- 141
end -- 134
____exports.syncUpdateManifest = function(options) -- 144
	if options == nil then -- 144
		options = {} -- 145
	end -- 145
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 145
		local existingState = readState() -- 147
		local cached = ____exports.loadCachedUpdateManifest() -- 148
		local root = cacheRoot() -- 149
		if not Content:mkdir(root) and not Content:isdir(root) then -- 149
			return ____awaiter_resolve(nil, cached.success and cached or ({success = false, message = "failed to create update metadata cache"})) -- 149
		end -- 149
		local candidateName = "candidate" -- 153
		local candidatePath = Path(root, candidateName) -- 154
		local lastMessage = "AtomGit update metadata is unavailable" -- 155
		for ____, remote in ipairs({{source = "AtomGit", url = ATOMGIT_RELEASES_REMOTE}}) do -- 156
			do -- 156
				if options.isCanceled and options:isCanceled() then -- 156
					return ____awaiter_resolve(nil, {success = false, message = "update check canceled"}) -- 156
				end -- 156
				if Content:exist(candidatePath) then -- 156
					Content:remove(candidatePath) -- 160
				end -- 160
				emit(options, 0.02, "Connecting to update metadata", remote.source) -- 161
				local clone = __TS__Await(runGit( -- 162
					root, -- 163
					((("clone " .. quoteGitArgument(remote.url)) .. " ") .. quoteGitArgument(candidateName)) .. " --branch main",
					{ -- 165
						timeout = 180, -- 166
						isCanceled = options.isCanceled, -- 167
						onStatus = function(____, status) return emit( -- 168
							options, -- 169
							math.max( -- 170
								0.03, -- 170
								math.min(0.65, status.progress * 0.65) -- 170
							), -- 170
							status.message or "Receiving update metadata", -- 171
							remote.source -- 172
						) end -- 172
					} -- 172
				)) -- 172
				if not clone.success then -- 172
					Content:remove(candidatePath) -- 177
					lastMessage = clone.message or "failed to clone update metadata" -- 178
					goto __continue21 -- 179
				end -- 179
				local commit = gitHeadFromStatus(clone.status) -- 181
				if not commit then -- 181
					Content:remove(candidatePath) -- 183
					lastMessage = "update metadata clone did not return a commit" -- 184
					goto __continue21 -- 185
				end -- 185
				emit(options, 0.7, "Verifying update signature and history", remote.source) -- 187
				local command = "verify-update " .. quoteGitArgument(commit) -- 188
				if existingState then -- 188
					command = command .. " " .. quoteGitArgument(existingState.commit) -- 189
				end -- 189
				local verified = __TS__Await(runGit(candidatePath, command, {timeout = 60, isCanceled = options.isCanceled})) -- 190
				if not verified.success then -- 190
					Content:remove(candidatePath) -- 195
					lastMessage = verified.message or "update metadata signature verification failed" -- 196
					goto __continue21 -- 197
				end -- 197
				local ____opt_2 = verified.status -- 197
				local ____opt_0 = ____opt_2 and ____opt_2.data -- 197
				local signer = ____opt_0 and ____opt_0.signer -- 199
				if type(signer) ~= "string" or signer == "" then -- 199
					Content:remove(candidatePath) -- 201
					lastMessage = "update metadata verification did not return a signer" -- 202
					goto __continue21 -- 203
				end -- 203
				emit(options, 0.8, "Validating update manifest", remote.source) -- 205
				local state = { -- 206
					schemaVersion = 1, -- 207
					commit = commit, -- 208
					source = remote.url, -- 209
					signer = signer, -- 210
					verifiedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- 211
					checkedAt = os.time() -- 212
				} -- 212
				local candidate = snapshotFrom(candidatePath, state) -- 214
				if not candidate.success then -- 214
					Content:remove(candidatePath) -- 216
					lastMessage = candidate.message or "update manifest validation failed" -- 217
					goto __continue21 -- 218
				end -- 218
				local backupPath = Path(root, "repo-backup") -- 220
				if Content:exist(backupPath) then -- 220
					Content:remove(backupPath) -- 221
				end -- 221
				if Content:exist(repoPath()) and not Content:move( -- 221
					repoPath(), -- 222
					backupPath -- 222
				) then -- 222
					Content:remove(candidatePath) -- 223
					lastMessage = "failed to prepare update metadata replacement" -- 224
					goto __continue21 -- 225
				end -- 225
				if not Content:move( -- 225
					candidatePath, -- 227
					repoPath() -- 227
				) then -- 227
					if Content:exist(backupPath) then -- 227
						Content:move( -- 228
							backupPath, -- 228
							repoPath() -- 228
						) -- 228
					end -- 228
					lastMessage = "failed to activate verified update metadata" -- 229
					goto __continue21 -- 230
				end -- 230
				if not writeState(state) then -- 230
					Content:remove(repoPath()) -- 233
					if Content:exist(backupPath) then -- 233
						Content:move( -- 234
							backupPath, -- 234
							repoPath() -- 234
						) -- 234
					end -- 234
					lastMessage = "failed to save update metadata state" -- 235
					goto __continue21 -- 236
				end -- 236
				if Content:exist(backupPath) then -- 236
					Content:remove(backupPath) -- 238
				end -- 238
				emit(options, 1, "Update metadata is ready", remote.source) -- 239
				return ____awaiter_resolve( -- 239
					nil, -- 239
					snapshotFrom( -- 240
						repoPath(), -- 240
						state -- 240
					) -- 240
				) -- 240
			end -- 240
			::__continue21:: -- 240
		end -- 240
		if cached.success then -- 240
			cached.usedCache = true -- 243
			cached.message = lastMessage -- 244
			return ____awaiter_resolve(nil, cached) -- 244
		end -- 244
		return ____awaiter_resolve(nil, {success = false, message = lastMessage}) -- 244
	end) -- 244
end -- 144
____exports.checkGitHubRelease = function(options) -- 263
	if options == nil then -- 263
		options = {} -- 264
	end -- 264
	return __TS__New( -- 265
		__TS__Promise, -- 265
		function(____, resolve) -- 265
			thread(function() -- 266
				if options.isCanceled and options:isCanceled() then -- 266
					resolve(nil, {success = false, message = "update check canceled"}) -- 268
					return -- 269
				end -- 269
				emit(options, 0.05, "Checking GitHub Releases", "GitHub") -- 271
				local response = HttpClient:getAsync("https://api.github.com/repos/IppClub/Dora-SSR/releases/latest") -- 272
				if not response then -- 272
					resolve(nil, {success = false, message = "GitHub Release API is unavailable"}) -- 274
					return -- 275
				end -- 275
				local decoded, err = json.decode(response) -- 277
				if err ~= nil or type(decoded) ~= "table" or decoded == nil then -- 277
					resolve(nil, {success = false, message = "GitHub returned invalid release metadata"}) -- 279
					return -- 280
				end -- 280
				local release = decoded -- 282
				if type(release.tag_name) ~= "string" or (string.match(release.tag_name, "^v%d+%.%d+%.%d+$")) == nil or type(release.published_at) ~= "string" or not __TS__ArrayIsArray(release.assets) then -- 282
					resolve(nil, {success = false, message = "GitHub latest release metadata is incomplete"}) -- 287
					return -- 288
				end -- 288
				local packages = {} -- 290
				for ____, platform in ipairs(releasePlatforms(release.tag_name, release.assets)) do -- 291
					local file = updatePackageFilename(release.tag_name, platform) -- 292
					local matched -- 293
					for ____, value in ipairs(release.assets) do -- 294
						if value.name == file then -- 294
							matched = value -- 296
							break -- 297
						end -- 297
					end -- 297
					local github = (("https://github.com/IppClub/Dora-SSR/releases/download/" .. release.tag_name) .. "/") .. file -- 300
					if not matched or type(matched.size) ~= "number" or matched.size < 1 or type(matched.digest) ~= "string" or #matched.digest ~= 71 or (string.find(matched.digest, "sha256:", 1, true)) ~= 1 or (string.match( -- 300
						string.sub(matched.digest, 8), -- 307
						"^[0-9a-f]+$" -- 307
					)) == nil or matched.browser_download_url ~= github then -- 307
						resolve(nil, {success = false, message = "GitHub asset metadata is invalid: " .. file}) -- 309
						return -- 310
					end -- 310
					packages[platform] = { -- 312
						file = file, -- 313
						size = matched.size, -- 314
						sha256 = string.sub(matched.digest, 8), -- 315
						github = github -- 316
					} -- 316
				end -- 316
				emit(options, 1, "GitHub release metadata is ready", "GitHub") -- 319
				resolve(nil, {success = true, snapshot = {source = "GitHub", version = release.tag_name, publishedAt = release.published_at, packages = packages}}) -- 320
			end) -- 266
		end -- 265
	) -- 265
end -- 263
local function verifyPackage(root, item, options) -- 332
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 332
		return ____awaiter_resolve( -- 332
			nil, -- 332
			runGit( -- 336
				root, -- 337
				(((("verify-update-package " .. quoteGitArgument(item.file)) .. " ") .. quoteGitArgument(item.sha256)) .. " ") .. tostring(item.size), -- 337
				{timeout = 300, isCanceled = options.isCanceled} -- 339
			) -- 339
		) -- 339
	end) -- 339
end -- 332
local downloadRequestTimeout = 300 -- 342
local downloadIdleTimeout = 60 -- 343
local function discardDownload(path) -- 345
	if not Content:exist(path) or Content:remove(path) then -- 345
		return -- 346
	end -- 346
	thread(function() -- 349
		local deadline = App.runningTime + downloadRequestTimeout + 1 -- 350
		local delay = 1 -- 351
		repeat -- 351
			do -- 351
				sleep(delay) -- 353
				if not Content:exist(path) or Content:remove(path) then -- 353
					return -- 354
				end -- 354
				delay = math.min(delay * 2, 10) -- 355
			end -- 355
		until not (App.runningTime < deadline) -- 355
	end) -- 349
end -- 345
local function packageFailure(options, source, reason) -- 360
	local ____this_5 -- 360
	____this_5 = options -- 361
	local ____opt_4 = ____this_5.onFailure -- 361
	if ____opt_4 ~= nil then -- 361
		____opt_4(____this_5, source, reason) -- 361
	end -- 361
	return nil -- 362
end -- 360
local function gitTransferStage(status) -- 367
	if status.state ~= "running" then -- 367
		return nil -- 368
	end -- 368
	local message = string.lower(status.message or "") -- 369
	if message == "running git clone" or message == "starting clone" then -- 369
		return "connecting" -- 370
	end -- 370
	if message == "downloading lfs objects" then -- 370
		return "lfs-batch" -- 371
	end -- 371
	if __TS__StringStartsWith(message, "downloading lfs objects ") then -- 371
		return "lfs-download" -- 372
	end -- 372
	local sideband = string.gsub(message, "^remote:%s*", "") -- 373
	local stage = string.match(sideband, "^(%a+) objects") -- 374
	if stage == "enumerating" or stage == "counting" or stage == "compressing" or stage == "receiving" then -- 374
		return stage -- 375
	end -- 375
	if __TS__StringStartsWith(sideband, "total ") then -- 375
		return "pack" -- 376
	end -- 376
	return nil -- 377
end -- 367
local function prepareFromAtomGit(ref, resolvePackage, options, githubVersion) -- 380
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 380
		local root = Path(Content.writablePath, ".download") -- 386
		local candidateName = ((("dora-update-" .. tostring(os.time())) .. "-") .. tostring(App.rand)) .. "-atomgit" -- 387
		local candidatePath = Path(root, candidateName) -- 388
		local keepPackage = false -- 389
		local ____hasReturned, ____returnValue -- 389
		local ____try = __TS__AsyncAwaiter(function() -- 389
			emit(options, 0.02, githubVersion and "Checking signed template metadata" or "Connecting to AtomGit LFS", githubVersion and "GitHub" or "AtomGit") -- 391
			local stage -- 392
			local lastProgress = 0 -- 393
			local lastBytes = 0 -- 394
			local lastActivity = App.runningTime -- 395
			local timedOut = false -- 396
			local clone = __TS__Await(runGit( -- 397
				root, -- 398
				(((((("clone " .. quoteGitArgument(ATOMGIT_RELEASES_REMOTE)) .. " ") .. quoteGitArgument(candidateName)) .. " --branch ") .. quoteGitArgument(ref)) .. " --depth 1") .. (githubVersion and " --no-lfs" or ""),
				{ -- 400
					timeout = 1800, -- 401
					isCanceled = function() -- 402
						local ____this_7 -- 402
						____this_7 = options -- 403
						local ____opt_6 = ____this_7.isCanceled -- 403
						if ____opt_6 and ____opt_6(____this_7) then -- 403
							return true -- 403
						end -- 403
						if stage ~= nil then -- 403
							local idleLimit = stage == "connecting" and 90 or 120 -- 405
							timedOut = App.runningTime - lastActivity >= idleLimit -- 406
						end -- 406
						return timedOut -- 408
					end, -- 402
					onStatus = function(____, status) -- 410
						local nextStage = gitTransferStage(status) -- 411
						local bytes = status.transferredBytes or 0 -- 412
						local message = status.message or "" -- 413
						local percent = string.match(message, "(%d+)%%") -- 414
						local lfsCount = string.match(message, "^downloading LFS objects (%d+)/") -- 415
						local progress = tonumber(percent or lfsCount) or 0 -- 416
						if nextStage ~= stage or bytes > lastBytes or progress > lastProgress then -- 416
							lastActivity = App.runningTime -- 417
						end -- 417
						lastBytes = nextStage == stage and math.max(bytes, lastBytes) or bytes -- 418
						lastProgress = nextStage == stage and math.max(progress, lastProgress) or progress -- 419
						stage = nextStage -- 420
						if not githubVersion then -- 420
							emit( -- 421
								options, -- 421
								math.max( -- 421
									0.03, -- 421
									math.min(0.85, status.progress * 0.85) -- 421
								), -- 421
								status.message or "Downloading update from AtomGit LFS", -- 422
								"AtomGit" -- 422
							) -- 422
						end -- 422
					end -- 410
				} -- 410
			)) -- 410
			if timedOut then -- 410
				____hasReturned = true -- 426
				____returnValue = packageFailure(options, "AtomGit", "timeout") -- 426
				return -- 426
			end -- 426
			if not clone.success then -- 426
				local ____opt_8 = clone.message -- 426
				if ____opt_8 and __TS__StringIncludes(clone.message, "failed integrity check") then -- 426
					____hasReturned = true -- 428
					____returnValue = packageFailure(options, "AtomGit", "integrity") -- 428
					return -- 428
				end -- 428
				____hasReturned = true -- 429
				____returnValue = packageFailure(options, "AtomGit", githubVersion and "metadataDownload" or "transfer") -- 429
				return -- 429
			end -- 429
			local commit = gitHeadFromStatus(clone.status) -- 431
			if not commit then -- 431
				____hasReturned = true -- 432
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 432
				return -- 432
			end -- 432
			local signature = __TS__Await(runGit( -- 433
				candidatePath, -- 433
				"verify-update " .. quoteGitArgument(commit), -- 433
				{timeout = 60, isCanceled = options.isCanceled} -- 433
			)) -- 433
			if not signature.success then -- 433
				____hasReturned = true -- 437
				____returnValue = packageFailure(options, "AtomGit", "signature") -- 437
				return -- 437
			end -- 437
			local item = resolvePackage(candidatePath, commit) -- 438
			if not item then -- 438
				____hasReturned = true -- 439
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 439
				return -- 439
			end -- 439
			if githubVersion then -- 439
				____hasReturned = true -- 441
				____returnValue = prepareFromGitHub( -- 441
					__TS__ObjectAssign({}, item, {github = (("https://github.com/IppClub/Dora-SSR/releases/download/" .. githubVersion) .. "/") .. item.file}), -- 441
					options -- 444
				) -- 444
				return -- 441
			end -- 441
			emit(options, 0.9, "Verifying update package", "AtomGit") -- 446
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 447
			if not verified.success then -- 447
				____hasReturned = true -- 448
				____returnValue = packageFailure(options, "AtomGit", "integrity") -- 448
				return -- 448
			end -- 448
			keepPackage = true -- 449
			____hasReturned = true -- 450
			____returnValue = { -- 450
				source = "AtomGit", -- 450
				file = Path(candidatePath, item.file), -- 450
				cleanupPath = candidatePath -- 450
			} -- 450
			return -- 450
		end) -- 450
		____try = ____try.finally( -- 450
			____try, -- 450
			function() -- 450
				return __TS__AsyncAwaiter(function() -- 450
					if not keepPackage then -- 450
						discardDownload(candidatePath) -- 452
					end -- 452
				end) -- 452
			end -- 452
		) -- 452
		__TS__Await(____try) -- 390
		if ____hasReturned then -- 390
			return ____awaiter_resolve(nil, ____returnValue) -- 390
		end -- 390
	end) -- 390
end -- 380
local function downloadReleaseFile(url, target, options) -- 458
	local interrupted = false -- 459
	local receivedAll = false -- 460
	local bytes = 0 -- 461
	local total = 0 -- 462
	local lastByteAt = App.runningTime -- 463
	local handle = HttpClient:download( -- 464
		url, -- 464
		target, -- 464
		downloadRequestTimeout, -- 464
		function(failed, current, expected) -- 464
			if failed then -- 464
				interrupted = true -- 465
			end -- 465
			if interrupted then -- 465
				return true -- 466
			end -- 466
			if current > bytes then -- 466
				bytes = current -- 468
				lastByteAt = App.runningTime -- 469
			end -- 469
			total = expected -- 471
			if current == expected and current > 0 then -- 471
				receivedAll = true -- 472
			end -- 472
			return false -- 473
		end -- 464
	) -- 464
	if handle == 0 then -- 464
		return "transfer" -- 475
	end -- 475
	local inactive = false -- 476
	local reportedBytes = 0 -- 477
	local failure -- 478
	wait(function() -- 479
		if interrupted then -- 479
			return true -- 480
		end -- 480
		local ____this_11 -- 480
		____this_11 = options -- 481
		local ____opt_10 = ____this_11.isCanceled -- 481
		local canceled = ____opt_10 and ____opt_10(____this_11) -- 481
		if canceled or App.runningTime - lastByteAt >= downloadIdleTimeout then -- 481
			failure = canceled and "transfer" or "timeout" -- 483
			interrupted = true -- 484
			HttpClient:cancel(handle) -- 485
			return true -- 486
		end -- 486
		if bytes > reportedBytes then -- 486
			reportedBytes = bytes -- 489
			emit( -- 490
				options, -- 490
				total > 0 and math.max( -- 490
					0.03, -- 490
					math.min(0.85, bytes / total * 0.85) -- 490
				) or 0.03, -- 490
				"Downloading update from GitHub Releases", -- 491
				"GitHub" -- 491
			) -- 491
		end -- 491
		if HttpClient:isRequestActive(handle) then -- 491
			return false -- 493
		end -- 493
		if inactive then -- 493
			return true -- 494
		end -- 494
		inactive = true -- 495
		return false -- 496
	end) -- 479
	return (interrupted or not receivedAll) and (failure or "transfer") or nil -- 498
end -- 458
prepareFromGitHub = function(item, options) -- 501
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 501
		local candidatePath = Path( -- 505
			Content.writablePath, -- 505
			".download", -- 505
			((("dora-update-" .. tostring(os.time())) .. "-") .. tostring(App.rand)) .. "-github" -- 505
		) -- 505
		if not Content:mkdir(candidatePath) then -- 505
			return ____awaiter_resolve( -- 505
				nil, -- 505
				packageFailure(options, "GitHub", "storage") -- 506
			) -- 506
		end -- 506
		local keepPackage = false -- 507
		local ____hasReturned, ____returnValue -- 507
		local ____try = __TS__AsyncAwaiter(function() -- 507
			local target = Path(candidatePath, item.file) -- 509
			emit(options, 0.02, "Connecting to GitHub Releases", "GitHub") -- 510
			local failure = __TS__Await(__TS__New( -- 511
				__TS__Promise, -- 511
				function(____, resolve, reject) return thread(function() -- 511
					do -- 511
						local function ____catch(err) -- 511
							reject(nil, err) -- 515
						end -- 515
						local ____try, ____hasReturned = pcall(function() -- 515
							resolve( -- 513
								nil, -- 513
								downloadReleaseFile(item.github, target, options) -- 513
							) -- 513
						end) -- 513
						if not ____try then -- 513
							____catch(____hasReturned) -- 513
						end -- 513
					end -- 513
				end) end -- 511
			)) -- 511
			if failure then -- 511
				____hasReturned = true -- 518
				____returnValue = packageFailure(options, "GitHub", failure) -- 518
				return -- 518
			end -- 518
			emit(options, 0.9, "Verifying update package", "GitHub") -- 519
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 520
			if not verified.success then -- 520
				____hasReturned = true -- 521
				____returnValue = packageFailure(options, "GitHub", "integrity") -- 521
				return -- 521
			end -- 521
			keepPackage = true -- 522
			____hasReturned = true -- 523
			____returnValue = {source = "GitHub", file = target, cleanupPath = candidatePath} -- 523
			return -- 523
		end) -- 523
		____try = ____try.finally( -- 523
			____try, -- 523
			function() -- 523
				return __TS__AsyncAwaiter(function() -- 523
					if not keepPackage then -- 523
						discardDownload(candidatePath) -- 525
					end -- 525
				end) -- 525
			end -- 525
		) -- 525
		__TS__Await(____try) -- 508
		if ____hasReturned then -- 508
			return ____awaiter_resolve(nil, ____returnValue) -- 508
		end -- 508
	end) -- 508
end -- 501
____exports.prepareUpdatePackage = function(snapshot, platform, options) -- 529
	if options == nil then -- 529
		options = {} -- 532
	end -- 532
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 532
		Content:mkdir(Path(Content.writablePath, ".download")) -- 534
		if options.isCanceled and options:isCanceled() then -- 534
			return ____awaiter_resolve(nil, nil) -- 534
		end -- 534
		if snapshot.source == "AtomGit" then -- 534
			local item = snapshot.manifest.packages[platform] -- 537
			if not item then -- 537
				return ____awaiter_resolve(nil, nil) -- 537
			end -- 537
			return ____awaiter_resolve( -- 537
				nil, -- 537
				prepareFromAtomGit( -- 539
					item.ref, -- 539
					function(_path, commit) return commit == item.commit and item or nil end, -- 539
					options -- 539
				) -- 539
			) -- 539
		end -- 539
		local item = snapshot.packages[platform] -- 541
		if not item then -- 541
			return ____awaiter_resolve(nil, nil) -- 541
		end -- 541
		return ____awaiter_resolve( -- 541
			nil, -- 541
			prepareFromGitHub(item, options) -- 543
		) -- 543
	end) -- 543
end -- 529
--- Resolve an exact build even when the stable channel has already advanced.
____exports.preparePinnedUpdatePackage = function(version, revision, platform, options, source) -- 547
	if options == nil then -- 547
		options = {} -- 551
	end -- 551
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 551
		local root = Path(Content.writablePath, ".download") -- 554
		if not Content:mkdir(root) and not Content:isdir(root) then -- 554
			return ____awaiter_resolve( -- 554
				nil, -- 554
				packageFailure(options, source or "AtomGit", "storage") -- 555
			) -- 555
		end -- 555
		local file = updatePackageFilename(version, platform) -- 556
		local cached = ____exports.loadCachedUpdateManifest().snapshot -- 557
		local ____temp_14 -- 558
		if (cached and cached.source) == "AtomGit" and cached.manifest.version == version and cached.manifest.revision == revision then -- 558
			____temp_14 = cached.manifest.packages[platform] -- 559
		else -- 559
			____temp_14 = nil -- 559
		end -- 559
		local item = ____temp_14 -- 558
		local preferGitHub = item ~= nil and (source == "GitHub" or source == nil and not localeIsChinese(App.locale)) -- 560
		if item and preferGitHub then -- 560
			local prepared = __TS__Await(prepareFromGitHub(item, options)) -- 562
			if prepared or source == "GitHub" then -- 562
				return ____awaiter_resolve(nil, prepared) -- 562
			end -- 562
		end -- 562
		local ref = (((("refs/tags/" .. version) .. "-") .. tostring(revision)) .. "-") .. platform -- 565
		local prepared = __TS__Await(prepareFromAtomGit( -- 566
			ref, -- 566
			function(path, commit) -- 566
				if item and item.commit ~= commit then -- 566
					return nil -- 567
				end -- 567
				local metadata = Path(path, "package.json") -- 568
				local text = Content:exist(metadata) and Content:read(metadata, 0, 4097) or nil -- 569
				if not text or #text > 4096 then -- 569
					return nil -- 570
				end -- 570
				local data, ____error = json.decode(text) -- 571
				if ____error ~= nil or type(data) ~= "table" or data == nil then -- 571
					return nil -- 572
				end -- 572
				local pkg = data -- 573
				if pkg.schemaVersion ~= 1 or pkg.platform ~= platform or pkg.version ~= version or pkg.revision ~= revision or pkg.file ~= file or type(pkg.size) ~= "number" or pkg.size < 1 or pkg.size > 2 * 1024 * 1024 * 1024 or math.floor(pkg.size) ~= pkg.size or type(pkg.sha256) ~= "string" or #pkg.sha256 ~= 64 or (string.match(pkg.sha256, "^[0-9a-f]+$")) == nil then -- 573
					return nil -- 577
				end -- 577
				if item and (item.sha256 ~= pkg.sha256 or item.size ~= pkg.size) then -- 577
					return nil -- 578
				end -- 578
				return {file = file, size = pkg.size, sha256 = pkg.sha256} -- 579
			end, -- 566
			options, -- 580
			source == "GitHub" and version or nil -- 580
		)) -- 580
		local ____prepared_16 = prepared -- 581
		if ____prepared_16 == nil then -- 581
			local ____temp_15 -- 581
			if source == nil and item and not preferGitHub then -- 581
				____temp_15 = __TS__Await(prepareFromGitHub(item, options)) -- 581
			else -- 581
				____temp_15 = nil -- 581
			end -- 581
			____prepared_16 = ____temp_15 -- 581
		end -- 581
		return ____awaiter_resolve(nil, ____prepared_16) -- 581
	end) -- 581
end -- 547
return ____exports -- 547