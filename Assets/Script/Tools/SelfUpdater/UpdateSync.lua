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
local ____exports = {} -- 1
local prepareFromGitHub -- 1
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
				for ____, platform in ipairs(updatePlatformsForVersion(release.tag_name)) do -- 291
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
						if stage ~= nil and App.runningTime - lastActivity >= downloadIdleTimeout then -- 403
							timedOut = true -- 404
						end -- 404
						return timedOut -- 405
					end, -- 402
					onStatus = function(____, status) -- 407
						local nextStage = gitTransferStage(status) -- 408
						local bytes = status.transferredBytes or 0 -- 409
						if nextStage ~= stage or bytes > lastBytes or status.progress > lastProgress then -- 409
							lastActivity = App.runningTime -- 410
						end -- 410
						stage = nextStage -- 411
						lastBytes = math.max(bytes, lastBytes) -- 412
						lastProgress = math.max(status.progress, lastProgress) -- 413
						if not githubVersion then -- 413
							emit( -- 414
								options, -- 414
								math.max( -- 414
									0.03, -- 414
									math.min(0.85, status.progress * 0.85) -- 414
								), -- 414
								status.message or "Downloading update from AtomGit LFS", -- 415
								"AtomGit" -- 415
							) -- 415
						end -- 415
					end -- 407
				} -- 407
			)) -- 407
			if timedOut then -- 407
				____hasReturned = true -- 419
				____returnValue = packageFailure(options, "AtomGit", "timeout") -- 419
				return -- 419
			end -- 419
			if not clone.success then -- 419
				local ____opt_8 = clone.message -- 419
				if ____opt_8 and __TS__StringIncludes(clone.message, "failed integrity check") then -- 419
					____hasReturned = true -- 421
					____returnValue = packageFailure(options, "AtomGit", "integrity") -- 421
					return -- 421
				end -- 421
				____hasReturned = true -- 422
				____returnValue = packageFailure(options, "AtomGit", githubVersion and "metadataDownload" or "transfer") -- 422
				return -- 422
			end -- 422
			local commit = gitHeadFromStatus(clone.status) -- 424
			if not commit then -- 424
				____hasReturned = true -- 425
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 425
				return -- 425
			end -- 425
			local signature = __TS__Await(runGit( -- 426
				candidatePath, -- 426
				"verify-update " .. quoteGitArgument(commit), -- 426
				{timeout = 60, isCanceled = options.isCanceled} -- 426
			)) -- 426
			if not signature.success then -- 426
				____hasReturned = true -- 430
				____returnValue = packageFailure(options, "AtomGit", "signature") -- 430
				return -- 430
			end -- 430
			local item = resolvePackage(candidatePath, commit) -- 431
			if not item then -- 431
				____hasReturned = true -- 432
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 432
				return -- 432
			end -- 432
			if githubVersion then -- 432
				____hasReturned = true -- 434
				____returnValue = prepareFromGitHub( -- 434
					__TS__ObjectAssign({}, item, {github = (("https://github.com/IppClub/Dora-SSR/releases/download/" .. githubVersion) .. "/") .. item.file}), -- 434
					options -- 437
				) -- 437
				return -- 434
			end -- 434
			emit(options, 0.9, "Verifying update package", "AtomGit") -- 439
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 440
			if not verified.success then -- 440
				____hasReturned = true -- 441
				____returnValue = packageFailure(options, "AtomGit", "integrity") -- 441
				return -- 441
			end -- 441
			keepPackage = true -- 442
			____hasReturned = true -- 443
			____returnValue = { -- 443
				source = "AtomGit", -- 443
				file = Path(candidatePath, item.file), -- 443
				cleanupPath = candidatePath -- 443
			} -- 443
			return -- 443
		end) -- 443
		____try = ____try.finally( -- 443
			____try, -- 443
			function() -- 443
				return __TS__AsyncAwaiter(function() -- 443
					if not keepPackage then -- 443
						discardDownload(candidatePath) -- 445
					end -- 445
				end) -- 445
			end -- 445
		) -- 445
		__TS__Await(____try) -- 390
		if ____hasReturned then -- 390
			return ____awaiter_resolve(nil, ____returnValue) -- 390
		end -- 390
	end) -- 390
end -- 380
local function downloadReleaseFile(url, target, options) -- 451
	local interrupted = false -- 452
	local receivedAll = false -- 453
	local bytes = 0 -- 454
	local total = 0 -- 455
	local lastByteAt = App.runningTime -- 456
	local handle = HttpClient:download( -- 457
		url, -- 457
		target, -- 457
		downloadRequestTimeout, -- 457
		function(failed, current, expected) -- 457
			if failed then -- 457
				interrupted = true -- 458
			end -- 458
			if interrupted then -- 458
				return true -- 459
			end -- 459
			if current > bytes then -- 459
				bytes = current -- 461
				lastByteAt = App.runningTime -- 462
			end -- 462
			total = expected -- 464
			if current == expected and current > 0 then -- 464
				receivedAll = true -- 465
			end -- 465
			return false -- 466
		end -- 457
	) -- 457
	if handle == 0 then -- 457
		return "transfer" -- 468
	end -- 468
	local inactive = false -- 469
	local reportedBytes = 0 -- 470
	local failure -- 471
	wait(function() -- 472
		if interrupted then -- 472
			return true -- 473
		end -- 473
		local ____this_11 -- 473
		____this_11 = options -- 474
		local ____opt_10 = ____this_11.isCanceled -- 474
		local canceled = ____opt_10 and ____opt_10(____this_11) -- 474
		if canceled or App.runningTime - lastByteAt >= downloadIdleTimeout then -- 474
			failure = canceled and "transfer" or "timeout" -- 476
			interrupted = true -- 477
			HttpClient:cancel(handle) -- 478
			return true -- 479
		end -- 479
		if bytes > reportedBytes then -- 479
			reportedBytes = bytes -- 482
			emit( -- 483
				options, -- 483
				total > 0 and math.max( -- 483
					0.03, -- 483
					math.min(0.85, bytes / total * 0.85) -- 483
				) or 0.03, -- 483
				"Downloading update from GitHub Releases", -- 484
				"GitHub" -- 484
			) -- 484
		end -- 484
		if HttpClient:isRequestActive(handle) then -- 484
			return false -- 486
		end -- 486
		if inactive then -- 486
			return true -- 487
		end -- 487
		inactive = true -- 488
		return false -- 489
	end) -- 472
	return (interrupted or not receivedAll) and (failure or "transfer") or nil -- 491
end -- 451
prepareFromGitHub = function(item, options) -- 494
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 494
		local candidatePath = Path( -- 498
			Content.writablePath, -- 498
			".download", -- 498
			((("dora-update-" .. tostring(os.time())) .. "-") .. tostring(App.rand)) .. "-github" -- 498
		) -- 498
		if not Content:mkdir(candidatePath) then -- 498
			return ____awaiter_resolve( -- 498
				nil, -- 498
				packageFailure(options, "GitHub", "storage") -- 499
			) -- 499
		end -- 499
		local keepPackage = false -- 500
		local ____hasReturned, ____returnValue -- 500
		local ____try = __TS__AsyncAwaiter(function() -- 500
			local target = Path(candidatePath, item.file) -- 502
			emit(options, 0.02, "Connecting to GitHub Releases", "GitHub") -- 503
			local failure = __TS__Await(__TS__New( -- 504
				__TS__Promise, -- 504
				function(____, resolve, reject) return thread(function() -- 504
					do -- 504
						local function ____catch(err) -- 504
							reject(nil, err) -- 508
						end -- 508
						local ____try, ____hasReturned = pcall(function() -- 508
							resolve( -- 506
								nil, -- 506
								downloadReleaseFile(item.github, target, options) -- 506
							) -- 506
						end) -- 506
						if not ____try then -- 506
							____catch(____hasReturned) -- 506
						end -- 506
					end -- 506
				end) end -- 504
			)) -- 504
			if failure then -- 504
				____hasReturned = true -- 511
				____returnValue = packageFailure(options, "GitHub", failure) -- 511
				return -- 511
			end -- 511
			emit(options, 0.9, "Verifying update package", "GitHub") -- 512
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 513
			if not verified.success then -- 513
				____hasReturned = true -- 514
				____returnValue = packageFailure(options, "GitHub", "integrity") -- 514
				return -- 514
			end -- 514
			keepPackage = true -- 515
			____hasReturned = true -- 516
			____returnValue = {source = "GitHub", file = target, cleanupPath = candidatePath} -- 516
			return -- 516
		end) -- 516
		____try = ____try.finally( -- 516
			____try, -- 516
			function() -- 516
				return __TS__AsyncAwaiter(function() -- 516
					if not keepPackage then -- 516
						discardDownload(candidatePath) -- 518
					end -- 518
				end) -- 518
			end -- 518
		) -- 518
		__TS__Await(____try) -- 501
		if ____hasReturned then -- 501
			return ____awaiter_resolve(nil, ____returnValue) -- 501
		end -- 501
	end) -- 501
end -- 494
____exports.prepareUpdatePackage = function(snapshot, platform, options) -- 522
	if options == nil then -- 522
		options = {} -- 525
	end -- 525
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 525
		Content:mkdir(Path(Content.writablePath, ".download")) -- 527
		if options.isCanceled and options:isCanceled() then -- 527
			return ____awaiter_resolve(nil, nil) -- 527
		end -- 527
		if snapshot.source == "AtomGit" then -- 527
			local item = snapshot.manifest.packages[platform] -- 530
			if not item then -- 530
				return ____awaiter_resolve(nil, nil) -- 530
			end -- 530
			return ____awaiter_resolve( -- 530
				nil, -- 530
				prepareFromAtomGit( -- 532
					item.ref, -- 532
					function(_path, commit) return commit == item.commit and item or nil end, -- 532
					options -- 532
				) -- 532
			) -- 532
		end -- 532
		local item = snapshot.packages[platform] -- 534
		if not item then -- 534
			return ____awaiter_resolve(nil, nil) -- 534
		end -- 534
		return ____awaiter_resolve( -- 534
			nil, -- 534
			prepareFromGitHub(item, options) -- 536
		) -- 536
	end) -- 536
end -- 522
--- Resolve an exact build even when the stable channel has already advanced.
____exports.preparePinnedUpdatePackage = function(version, revision, platform, options, source) -- 540
	if options == nil then -- 540
		options = {} -- 544
	end -- 544
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 544
		local root = Path(Content.writablePath, ".download") -- 547
		if not Content:mkdir(root) and not Content:isdir(root) then -- 547
			return ____awaiter_resolve( -- 547
				nil, -- 547
				packageFailure(options, source or "AtomGit", "storage") -- 548
			) -- 548
		end -- 548
		local file = updatePackageFilename(version, platform) -- 549
		local cached = ____exports.loadCachedUpdateManifest().snapshot -- 550
		local ____temp_14 -- 551
		if (cached and cached.source) == "AtomGit" and cached.manifest.version == version and cached.manifest.revision == revision then -- 551
			____temp_14 = cached.manifest.packages[platform] -- 552
		else -- 552
			____temp_14 = nil -- 552
		end -- 552
		local item = ____temp_14 -- 551
		local preferGitHub = item ~= nil and (source == "GitHub" or source == nil and not localeIsChinese(App.locale)) -- 553
		if item and preferGitHub then -- 553
			local prepared = __TS__Await(prepareFromGitHub(item, options)) -- 555
			if prepared or source == "GitHub" then -- 555
				return ____awaiter_resolve(nil, prepared) -- 555
			end -- 555
		end -- 555
		local ref = (((("refs/tags/" .. version) .. "-") .. tostring(revision)) .. "-") .. platform -- 558
		local prepared = __TS__Await(prepareFromAtomGit( -- 559
			ref, -- 559
			function(path, commit) -- 559
				if item and item.commit ~= commit then -- 559
					return nil -- 560
				end -- 560
				local metadata = Path(path, "package.json") -- 561
				local text = Content:exist(metadata) and Content:read(metadata, 0, 4097) or nil -- 562
				if not text or #text > 4096 then -- 562
					return nil -- 563
				end -- 563
				local data, ____error = json.decode(text) -- 564
				if ____error ~= nil or type(data) ~= "table" or data == nil then -- 564
					return nil -- 565
				end -- 565
				local pkg = data -- 566
				if pkg.schemaVersion ~= 1 or pkg.platform ~= platform or pkg.version ~= version or pkg.revision ~= revision or pkg.file ~= file or type(pkg.size) ~= "number" or pkg.size < 1 or pkg.size > 2 * 1024 * 1024 * 1024 or math.floor(pkg.size) ~= pkg.size or type(pkg.sha256) ~= "string" or #pkg.sha256 ~= 64 or (string.match(pkg.sha256, "^[0-9a-f]+$")) == nil then -- 566
					return nil -- 570
				end -- 570
				if item and (item.sha256 ~= pkg.sha256 or item.size ~= pkg.size) then -- 570
					return nil -- 571
				end -- 571
				return {file = file, size = pkg.size, sha256 = pkg.sha256} -- 572
			end, -- 559
			options, -- 573
			source == "GitHub" and version or nil -- 573
		)) -- 573
		local ____prepared_16 = prepared -- 574
		if ____prepared_16 == nil then -- 574
			local ____temp_15 -- 574
			if source == nil and item and not preferGitHub then -- 574
				____temp_15 = __TS__Await(prepareFromGitHub(item, options)) -- 574
			else -- 574
				____temp_15 = nil -- 574
			end -- 574
			____prepared_16 = ____temp_15 -- 574
		end -- 574
		return ____awaiter_resolve(nil, ____prepared_16) -- 574
	end) -- 574
end -- 540
return ____exports -- 540