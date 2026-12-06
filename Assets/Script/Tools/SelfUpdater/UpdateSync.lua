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
local ____Git = require("Script.Tools.ResourceDownloader.Git") -- 3
local gitHeadFromStatus = ____Git.gitHeadFromStatus -- 3
local quoteGitArgument = ____Git.quoteGitArgument -- 3
local runGit = ____Git.runGit -- 3
local ____Manifest = require("Script.Tools.SelfUpdater.Manifest") -- 4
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
						if stage ~= nil then -- 403
							local idleLimit = stage == "connecting" and 90 or 120 -- 405
							timedOut = App.runningTime - lastActivity >= idleLimit -- 406
						end -- 406
						return timedOut -- 408
					end, -- 402
					onStatus = function(____, status) -- 410
						local nextStage = gitTransferStage(status) -- 411
						local bytes = status.transferredBytes or 0 -- 412
						if nextStage ~= stage or bytes > lastBytes or status.progress > lastProgress then -- 412
							lastActivity = App.runningTime -- 413
						end -- 413
						lastBytes = nextStage == stage and math.max(bytes, lastBytes) or bytes -- 414
						lastProgress = nextStage == stage and math.max(status.progress, lastProgress) or status.progress -- 415
						stage = nextStage -- 416
						if not githubVersion then -- 416
							emit( -- 417
								options, -- 417
								math.max( -- 417
									0.03, -- 417
									math.min(0.85, status.progress * 0.85) -- 417
								), -- 417
								status.message or "Downloading update from AtomGit LFS", -- 418
								"AtomGit" -- 418
							) -- 418
						end -- 418
					end -- 410
				} -- 410
			)) -- 410
			if timedOut then -- 410
				____hasReturned = true -- 422
				____returnValue = packageFailure(options, "AtomGit", "timeout") -- 422
				return -- 422
			end -- 422
			if not clone.success then -- 422
				local ____opt_8 = clone.message -- 422
				if ____opt_8 and __TS__StringIncludes(clone.message, "failed integrity check") then -- 422
					____hasReturned = true -- 424
					____returnValue = packageFailure(options, "AtomGit", "integrity") -- 424
					return -- 424
				end -- 424
				____hasReturned = true -- 425
				____returnValue = packageFailure(options, "AtomGit", githubVersion and "metadataDownload" or "transfer") -- 425
				return -- 425
			end -- 425
			local commit = gitHeadFromStatus(clone.status) -- 427
			if not commit then -- 427
				____hasReturned = true -- 428
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 428
				return -- 428
			end -- 428
			local signature = __TS__Await(runGit( -- 429
				candidatePath, -- 429
				"verify-update " .. quoteGitArgument(commit), -- 429
				{timeout = 60, isCanceled = options.isCanceled} -- 429
			)) -- 429
			if not signature.success then -- 429
				____hasReturned = true -- 433
				____returnValue = packageFailure(options, "AtomGit", "signature") -- 433
				return -- 433
			end -- 433
			local item = resolvePackage(candidatePath, commit) -- 434
			if not item then -- 434
				____hasReturned = true -- 435
				____returnValue = packageFailure(options, "AtomGit", "revision") -- 435
				return -- 435
			end -- 435
			if githubVersion then -- 435
				____hasReturned = true -- 437
				____returnValue = prepareFromGitHub( -- 437
					__TS__ObjectAssign({}, item, {github = (("https://github.com/IppClub/Dora-SSR/releases/download/" .. githubVersion) .. "/") .. item.file}), -- 437
					options -- 440
				) -- 440
				return -- 437
			end -- 437
			emit(options, 0.9, "Verifying update package", "AtomGit") -- 442
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 443
			if not verified.success then -- 443
				____hasReturned = true -- 444
				____returnValue = packageFailure(options, "AtomGit", "integrity") -- 444
				return -- 444
			end -- 444
			keepPackage = true -- 445
			____hasReturned = true -- 446
			____returnValue = { -- 446
				source = "AtomGit", -- 446
				file = Path(candidatePath, item.file), -- 446
				cleanupPath = candidatePath -- 446
			} -- 446
			return -- 446
		end) -- 446
		____try = ____try.finally( -- 446
			____try, -- 446
			function() -- 446
				return __TS__AsyncAwaiter(function() -- 446
					if not keepPackage then -- 446
						discardDownload(candidatePath) -- 448
					end -- 448
				end) -- 448
			end -- 448
		) -- 448
		__TS__Await(____try) -- 390
		if ____hasReturned then -- 390
			return ____awaiter_resolve(nil, ____returnValue) -- 390
		end -- 390
	end) -- 390
end -- 380
local function downloadReleaseFile(url, target, options) -- 454
	local interrupted = false -- 455
	local receivedAll = false -- 456
	local bytes = 0 -- 457
	local total = 0 -- 458
	local lastByteAt = App.runningTime -- 459
	local handle = HttpClient:download( -- 460
		url, -- 460
		target, -- 460
		downloadRequestTimeout, -- 460
		function(failed, current, expected) -- 460
			if failed then -- 460
				interrupted = true -- 461
			end -- 461
			if interrupted then -- 461
				return true -- 462
			end -- 462
			if current > bytes then -- 462
				bytes = current -- 464
				lastByteAt = App.runningTime -- 465
			end -- 465
			total = expected -- 467
			if current == expected and current > 0 then -- 467
				receivedAll = true -- 468
			end -- 468
			return false -- 469
		end -- 460
	) -- 460
	if handle == 0 then -- 460
		return "transfer" -- 471
	end -- 471
	local inactive = false -- 472
	local reportedBytes = 0 -- 473
	local failure -- 474
	wait(function() -- 475
		if interrupted then -- 475
			return true -- 476
		end -- 476
		local ____this_11 -- 476
		____this_11 = options -- 477
		local ____opt_10 = ____this_11.isCanceled -- 477
		local canceled = ____opt_10 and ____opt_10(____this_11) -- 477
		if canceled or App.runningTime - lastByteAt >= downloadIdleTimeout then -- 477
			failure = canceled and "transfer" or "timeout" -- 479
			interrupted = true -- 480
			HttpClient:cancel(handle) -- 481
			return true -- 482
		end -- 482
		if bytes > reportedBytes then -- 482
			reportedBytes = bytes -- 485
			emit( -- 486
				options, -- 486
				total > 0 and math.max( -- 486
					0.03, -- 486
					math.min(0.85, bytes / total * 0.85) -- 486
				) or 0.03, -- 486
				"Downloading update from GitHub Releases", -- 487
				"GitHub" -- 487
			) -- 487
		end -- 487
		if HttpClient:isRequestActive(handle) then -- 487
			return false -- 489
		end -- 489
		if inactive then -- 489
			return true -- 490
		end -- 490
		inactive = true -- 491
		return false -- 492
	end) -- 475
	return (interrupted or not receivedAll) and (failure or "transfer") or nil -- 494
end -- 454
prepareFromGitHub = function(item, options) -- 497
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 497
		local candidatePath = Path( -- 501
			Content.writablePath, -- 501
			".download", -- 501
			((("dora-update-" .. tostring(os.time())) .. "-") .. tostring(App.rand)) .. "-github" -- 501
		) -- 501
		if not Content:mkdir(candidatePath) then -- 501
			return ____awaiter_resolve( -- 501
				nil, -- 501
				packageFailure(options, "GitHub", "storage") -- 502
			) -- 502
		end -- 502
		local keepPackage = false -- 503
		local ____hasReturned, ____returnValue -- 503
		local ____try = __TS__AsyncAwaiter(function() -- 503
			local target = Path(candidatePath, item.file) -- 505
			emit(options, 0.02, "Connecting to GitHub Releases", "GitHub") -- 506
			local failure = __TS__Await(__TS__New( -- 507
				__TS__Promise, -- 507
				function(____, resolve, reject) return thread(function() -- 507
					do -- 507
						local function ____catch(err) -- 507
							reject(nil, err) -- 511
						end -- 511
						local ____try, ____hasReturned = pcall(function() -- 511
							resolve( -- 509
								nil, -- 509
								downloadReleaseFile(item.github, target, options) -- 509
							) -- 509
						end) -- 509
						if not ____try then -- 509
							____catch(____hasReturned) -- 509
						end -- 509
					end -- 509
				end) end -- 507
			)) -- 507
			if failure then -- 507
				____hasReturned = true -- 514
				____returnValue = packageFailure(options, "GitHub", failure) -- 514
				return -- 514
			end -- 514
			emit(options, 0.9, "Verifying update package", "GitHub") -- 515
			local verified = __TS__Await(verifyPackage(candidatePath, item, options)) -- 516
			if not verified.success then -- 516
				____hasReturned = true -- 517
				____returnValue = packageFailure(options, "GitHub", "integrity") -- 517
				return -- 517
			end -- 517
			keepPackage = true -- 518
			____hasReturned = true -- 519
			____returnValue = {source = "GitHub", file = target, cleanupPath = candidatePath} -- 519
			return -- 519
		end) -- 519
		____try = ____try.finally( -- 519
			____try, -- 519
			function() -- 519
				return __TS__AsyncAwaiter(function() -- 519
					if not keepPackage then -- 519
						discardDownload(candidatePath) -- 521
					end -- 521
				end) -- 521
			end -- 521
		) -- 521
		__TS__Await(____try) -- 504
		if ____hasReturned then -- 504
			return ____awaiter_resolve(nil, ____returnValue) -- 504
		end -- 504
	end) -- 504
end -- 497
____exports.prepareUpdatePackage = function(snapshot, platform, options) -- 525
	if options == nil then -- 525
		options = {} -- 528
	end -- 528
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 528
		Content:mkdir(Path(Content.writablePath, ".download")) -- 530
		if options.isCanceled and options:isCanceled() then -- 530
			return ____awaiter_resolve(nil, nil) -- 530
		end -- 530
		if snapshot.source == "AtomGit" then -- 530
			local item = snapshot.manifest.packages[platform] -- 533
			if not item then -- 533
				return ____awaiter_resolve(nil, nil) -- 533
			end -- 533
			return ____awaiter_resolve( -- 533
				nil, -- 533
				prepareFromAtomGit( -- 535
					item.ref, -- 535
					function(_path, commit) return commit == item.commit and item or nil end, -- 535
					options -- 535
				) -- 535
			) -- 535
		end -- 535
		local item = snapshot.packages[platform] -- 537
		if not item then -- 537
			return ____awaiter_resolve(nil, nil) -- 537
		end -- 537
		return ____awaiter_resolve( -- 537
			nil, -- 537
			prepareFromGitHub(item, options) -- 539
		) -- 539
	end) -- 539
end -- 525
--- Resolve an exact build even when the stable channel has already advanced.
____exports.preparePinnedUpdatePackage = function(version, revision, platform, options, source) -- 543
	if options == nil then -- 543
		options = {} -- 547
	end -- 547
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 547
		local root = Path(Content.writablePath, ".download") -- 550
		if not Content:mkdir(root) and not Content:isdir(root) then -- 550
			return ____awaiter_resolve( -- 550
				nil, -- 550
				packageFailure(options, source or "AtomGit", "storage") -- 551
			) -- 551
		end -- 551
		local file = updatePackageFilename(version, platform) -- 552
		local cached = ____exports.loadCachedUpdateManifest().snapshot -- 553
		local ____temp_14 -- 554
		if (cached and cached.source) == "AtomGit" and cached.manifest.version == version and cached.manifest.revision == revision then -- 554
			____temp_14 = cached.manifest.packages[platform] -- 555
		else -- 555
			____temp_14 = nil -- 555
		end -- 555
		local item = ____temp_14 -- 554
		local preferGitHub = item ~= nil and (source == "GitHub" or source == nil and not localeIsChinese(App.locale)) -- 556
		if item and preferGitHub then -- 556
			local prepared = __TS__Await(prepareFromGitHub(item, options)) -- 558
			if prepared or source == "GitHub" then -- 558
				return ____awaiter_resolve(nil, prepared) -- 558
			end -- 558
		end -- 558
		local ref = (((("refs/tags/" .. version) .. "-") .. tostring(revision)) .. "-") .. platform -- 561
		local prepared = __TS__Await(prepareFromAtomGit( -- 562
			ref, -- 562
			function(path, commit) -- 562
				if item and item.commit ~= commit then -- 562
					return nil -- 563
				end -- 563
				local metadata = Path(path, "package.json") -- 564
				local text = Content:exist(metadata) and Content:read(metadata, 0, 4097) or nil -- 565
				if not text or #text > 4096 then -- 565
					return nil -- 566
				end -- 566
				local data, ____error = json.decode(text) -- 567
				if ____error ~= nil or type(data) ~= "table" or data == nil then -- 567
					return nil -- 568
				end -- 568
				local pkg = data -- 569
				if pkg.schemaVersion ~= 1 or pkg.platform ~= platform or pkg.version ~= version or pkg.revision ~= revision or pkg.file ~= file or type(pkg.size) ~= "number" or pkg.size < 1 or pkg.size > 2 * 1024 * 1024 * 1024 or math.floor(pkg.size) ~= pkg.size or type(pkg.sha256) ~= "string" or #pkg.sha256 ~= 64 or (string.match(pkg.sha256, "^[0-9a-f]+$")) == nil then -- 569
					return nil -- 573
				end -- 573
				if item and (item.sha256 ~= pkg.sha256 or item.size ~= pkg.size) then -- 573
					return nil -- 574
				end -- 574
				return {file = file, size = pkg.size, sha256 = pkg.sha256} -- 575
			end, -- 562
			options, -- 576
			source == "GitHub" and version or nil -- 576
		)) -- 576
		local ____prepared_16 = prepared -- 577
		if ____prepared_16 == nil then -- 577
			local ____temp_15 -- 577
			if source == nil and item and not preferGitHub then -- 577
				____temp_15 = __TS__Await(prepareFromGitHub(item, options)) -- 577
			else -- 577
				____temp_15 = nil -- 577
			end -- 577
			____prepared_16 = ____temp_15 -- 577
		end -- 577
		return ____awaiter_resolve(nil, ____prepared_16) -- 577
	end) -- 577
end -- 543
return ____exports -- 543