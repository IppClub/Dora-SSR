-- [ts]: GitCommand.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringCharAt = ____lualib.__TS__StringCharAt -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringSlice = ____lualib.__TS__StringSlice -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayPush = ____lualib.__TS__ArrayPush -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local DB = ____Dora.DB -- 2
local Path = ____Dora.Path -- 2
local Director = ____Dora.Director -- 2
local Git = ____Dora.Git -- 2
local ____Utils = require("Agent.Utils") -- 3
local Log = ____Utils.Log -- 3
local safeJsonEncode = ____Utils.safeJsonEncode -- 3
local ____CommandShared = require("Agent.Tool.CommandShared") -- 5
local toStr = ____CommandShared.toCommandString -- 5
local truncateCommandOutput = ____CommandShared.truncateCommandOutput -- 5
local ____NetworkSafety = require("Agent.Tool.NetworkSafety") -- 6
local isHttpUrl = ____NetworkSafety.isHttpUrl -- 6
local isSafePublicHttpUrl = ____NetworkSafety.isSafePublicHttpUrl -- 6
local ____Operation = require("Agent.Tool.Operation") -- 7
local getAgentDownloadTempRoot = ____Operation.getAgentDownloadTempRoot -- 7
local cleanupPath = ____Operation.cleanupPath -- 7
local ____WebIDESync = require("Agent.Tool.WebIDESync") -- 8
local refreshWorkspaceTree = ____WebIDESync.refreshWorkspaceTree -- 8
local ____Workspace = require("Agent.Tool.Workspace") -- 9
local resolveWorkspaceFilePath = ____Workspace.resolveWorkspaceFilePath -- 10
local resolveWorkspaceDirectoryPath = ____Workspace.resolveWorkspaceDirectoryPath -- 11
local ensureDirPath = ____Workspace.ensureDirPath -- 12
local function quoteGitArg(value) -- 15
	local plain = string.match(value, "^[%w%._%-%/]+$") -- 16
	if plain ~= nil then -- 16
		return value -- 18
	end -- 18
	local escaped = string.gsub(value, "\\", "\\\\") -- 20
	escaped = string.gsub(escaped, "\"", "\\\"") -- 21
	return ("\"" .. escaped) .. "\"" -- 22
end -- 15
local function shellSplit(command) -- 25
	local args = {} -- 26
	local current = "" -- 27
	local quote = "" -- 28
	local escaped = false -- 29
	do -- 29
		local i = 0 -- 30
		while i < #command do -- 30
			do -- 30
				local ch = __TS__StringCharAt(command, i) -- 31
				if escaped then -- 31
					current = current .. ch -- 33
					escaped = false -- 34
					goto __continue6 -- 35
				end -- 35
				if ch == "\\" then -- 35
					escaped = true -- 38
					goto __continue6 -- 39
				end -- 39
				if quote ~= "" then -- 39
					if ch == quote then -- 39
						quote = "" -- 43
					else -- 43
						current = current .. ch -- 45
					end -- 45
					goto __continue6 -- 47
				end -- 47
				if ch == "'" or ch == "\"" then -- 47
					quote = ch -- 50
					goto __continue6 -- 51
				end -- 51
				if ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 51
					if current ~= "" then -- 51
						args[#args + 1] = current -- 55
						current = "" -- 56
					end -- 56
					goto __continue6 -- 58
				end -- 58
				current = current .. ch -- 60
			end -- 60
			::__continue6:: -- 60
			i = i + 1 -- 30
		end -- 30
	end -- 30
	if escaped then -- 30
		current = current .. "\\" -- 63
	end -- 63
	if current ~= "" then -- 63
		args[#args + 1] = current -- 66
	end -- 66
	return args -- 68
end -- 25
local function normalizeGitCommand(command) -- 71
	local trimmed = __TS__StringTrim(command) -- 72
	return string.lower(string.sub(trimmed, 1, 4)) == "git " and __TS__StringTrim(string.sub(trimmed, 5)) or trimmed -- 73
end -- 71
local function gitDefaultTargetFromUrl(url) -- 78
	local target = url -- 79
	local hashIndex = (string.find(target, "#", nil, true) or 0) - 1 -- 80
	if hashIndex >= 0 then -- 80
		target = __TS__StringSlice(target, 0, hashIndex) -- 81
	end -- 81
	local queryIndex = (string.find(target, "?", nil, true) or 0) - 1 -- 82
	if queryIndex >= 0 then -- 82
		target = __TS__StringSlice(target, 0, queryIndex) -- 83
	end -- 83
	target = string.gsub(target, "/+$", "") -- 84
	local name = string.match(target, "([^/]+)$") -- 85
	if name ~= nil and name ~= "" then -- 85
		target = name -- 86
	end -- 86
	if __TS__StringEndsWith( -- 86
		string.lower(target), -- 87
		".git" -- 87
	) then -- 87
		target = __TS__StringSlice(target, 0, #target - 4) -- 88
	end -- 88
	return target ~= "" and target or "repo" -- 90
end -- 78
local function parseGitCloneCommand(command) -- 93
	local args = shellSplit(normalizeGitCommand(command)) -- 103
	if #args == 0 or args[1] ~= "clone" then -- 103
		return nil -- 104
	end -- 104
	local url = "" -- 105
	local target = "" -- 106
	local ref -- 107
	local depth -- 108
	do -- 108
		local i = 1 -- 109
		while i < #args do -- 109
			do -- 109
				local arg = args[i + 1] -- 110
				if arg == "-b" or arg == "--branch" then
					i = i + 1 -- 112
					if i >= #args then -- 112
						return {success = false, message = arg .. " requires a value"} -- 113
					end -- 113
					ref = args[i + 1] -- 114
					goto __continue26 -- 115
				end -- 115
				if arg == "--depth" then
					i = i + 1 -- 118
					if i >= #args then -- 118
						return {success = false, message = "--depth requires a value"}
					end -- 119
					depth = args[i + 1] -- 120
					goto __continue26 -- 121
				end -- 121
				if __TS__StringStartsWith(arg, "--depth=") then
					depth = __TS__StringSlice(arg, #"--depth=")
					goto __continue26 -- 125
				end -- 125
				if __TS__StringStartsWith(arg, "-") then -- 125
					return {success = false, message = "unsupported clone option: " .. arg} -- 128
				end -- 128
				if url == "" then -- 128
					url = arg -- 131
					goto __continue26 -- 132
				end -- 132
				if target == "" then -- 132
					target = arg -- 135
					goto __continue26 -- 136
				end -- 136
				return {success = false, message = "unexpected clone argument: " .. arg} -- 138
			end -- 138
			::__continue26:: -- 138
			i = i + 1 -- 109
		end -- 109
	end -- 109
	if url == "" then -- 109
		return {success = false, message = "git clone requires a URL"} -- 140
	end -- 140
	if not isHttpUrl(url) then -- 140
		return {success = false, message = "git clone only supports http:// and https:// URLs"} -- 141
	end -- 141
	if not isSafePublicHttpUrl(url) then -- 141
		return {success = false, message = "git clone rejects local, private, metadata, and literal-IP destinations"} -- 142
	end -- 142
	if target == "" then -- 142
		target = gitDefaultTargetFromUrl(url) -- 143
	end -- 143
	return { -- 144
		success = true, -- 145
		url = url, -- 146
		target = target, -- 147
		ref = ref, -- 148
		depth = depth ~= nil and depth ~= "" and depth or "1" -- 149
	} -- 149
end -- 93
local function getGitHeadCommit(repoPath) -- 153
	local headPath = Path(repoPath, ".git", "HEAD") -- 154
	if not Content:exist(headPath) then -- 154
		return nil -- 155
	end -- 155
	local head = __TS__StringTrim(toStr(Content:load(headPath))) -- 156
	local ref = string.match(head, "^ref:%s*(.-)%s*$") -- 157
	if ref ~= nil and ref ~= "" then -- 157
		local refPath = Path(repoPath, ".git", ref) -- 159
		if Content:exist(refPath) then -- 159
			local commit = __TS__StringTrim(toStr(Content:load(refPath))) -- 161
			return commit ~= "" and commit or nil -- 162
		end -- 162
		return nil -- 164
	end -- 164
	return head ~= "" and head or nil -- 166
end -- 153
local function gitTransferStage(status) -- 173
	if status.state ~= "running" then -- 173
		return nil -- 174
	end -- 174
	local message = string.lower(status.message or "") -- 175
	if message == "running git clone" or message == "starting clone" then -- 175
		return "connecting" -- 176
	end -- 176
	if message == "downloading lfs objects" then -- 176
		return "lfs-batch" -- 177
	end -- 177
	if __TS__StringStartsWith(message, "downloading lfs objects ") then -- 177
		return "lfs-download" -- 178
	end -- 178
	local sideband = string.gsub(message, "^remote:%s*", "") -- 179
	local stage = string.match(sideband, "^(%a+) objects") -- 180
	if stage == "enumerating" or stage == "counting" or stage == "compressing" or stage == "receiving" then -- 180
		return stage -- 181
	end -- 181
	if __TS__StringStartsWith(sideband, "total ") then -- 181
		return "pack" -- 182
	end -- 182
	return nil -- 183
end -- 173
local function createGitDownloadWatchdog() -- 186
	local stage -- 187
	local lastActivity = App.runningTime -- 188
	local lastProgress = 0 -- 189
	local lastBytes = 0 -- 190
	return { -- 191
		observe = function(self, status) -- 192
			local nextStage = gitTransferStage(status) -- 193
			local bytes = status.transferredBytes or 0 -- 194
			local message = status.message or "" -- 196
			local percent = string.match(message, "(%d+)%%") -- 197
			local lfsCount = string.match(message, "^downloading LFS objects (%d+)/") -- 198
			local progress = tonumber(percent or lfsCount) or 0 -- 199
			if nextStage ~= stage then -- 199
				stage = nextStage -- 201
				lastActivity = App.runningTime -- 202
				lastBytes = bytes -- 203
				lastProgress = progress -- 204
			elseif bytes > lastBytes or progress > lastProgress then -- 204
				lastActivity = App.runningTime -- 206
				lastBytes = math.max(bytes, lastBytes) -- 207
				lastProgress = math.max(progress, lastProgress) -- 208
			end -- 208
		end, -- 192
		hasTimedOut = function(self) -- 211
			if stage == nil then -- 211
				return false -- 212
			end -- 212
			local idleLimit = stage == "connecting" and 90 or 120 -- 213
			return App.runningTime - lastActivity >= idleLimit -- 214
		end -- 211
	} -- 211
end -- 186
local function runGitAndWait(repoPath, command, onStatus, isCancelled, timeout, watchDownload) -- 219
	if watchDownload == nil then -- 219
		watchDownload = false -- 225
	end -- 225
	return __TS__New( -- 227
		__TS__Promise, -- 227
		function(____, resolve) -- 227
			local download = watchDownload and createGitDownloadWatchdog() or nil -- 228
			local ____timeout_1 = timeout -- 229
			if ____timeout_1 == nil then -- 229
				local ____watchDownload_0 -- 229
				if watchDownload then -- 229
					____watchDownload_0 = nil -- 229
				else -- 229
					____watchDownload_0 = 600 -- 229
				end -- 229
				____timeout_1 = ____watchDownload_0 -- 229
			end -- 229
			local totalTimeout = ____timeout_1 -- 229
			local startedAt = App.runningTime -- 230
			local status -- 231
			local jobId = 0 -- 232
			local settled = false -- 233
			local stopRequest -- 234
			local function finish(result) -- 235
				if settled then -- 235
					return -- 236
				end -- 236
				settled = true -- 237
				resolve(nil, result) -- 238
			end -- 235
			local function requestStop(message, interrupted) -- 240
				stopRequest = {message = message, interrupted = interrupted} -- 241
				Git:cancel(jobId) -- 242
				if not watchDownload then -- 242
					finish({success = false, message = message, status = status, interrupted = interrupted}) -- 244
				end -- 244
			end -- 240
			local function finishFromStatus() -- 246
				local state = toStr(status and status.state) -- 247
				if state ~= "done" and state ~= "error" and state ~= "canceled" then -- 247
					return false -- 248
				end -- 248
				if stopRequest then -- 248
					finish(__TS__ObjectAssign({success = false}, stopRequest, {status = status})) -- 250
					return true -- 251
				end -- 251
				if state == "done" then -- 251
					finish({success = true, status = status}) -- 254
					return true -- 255
				end -- 255
				local errorMessage = toStr(status and status.error) -- 257
				local statusMessage = toStr(status and status.message) -- 258
				finish({success = false, message = errorMessage ~= "" and errorMessage or (statusMessage ~= "" and statusMessage or (state == "canceled" and "git command canceled" or "git command failed")), status = status, interrupted = state == "canceled"}) -- 259
				return true -- 265
			end -- 246
			jobId = Git:run( -- 267
				repoPath, -- 267
				command, -- 267
				function(nextStatus) -- 267
					if download ~= nil then -- 267
						download:observe(nextStatus) -- 268
					end -- 268
					status = nextStatus -- 269
					if onStatus then -- 269
						onStatus(status) -- 270
					end -- 270
					return finishFromStatus() -- 271
				end, -- 267
				"" -- 272
			) -- 272
			if jobId == nil or jobId <= 0 then -- 272
				finish({success = false, message = "failed to start git command"}) -- 274
				return -- 275
			end -- 275
			if not status then -- 275
				local kind = string.match(command, "^(%S+)") -- 278
				status = { -- 279
					id = jobId, -- 280
					state = "queued", -- 281
					kind = toStr(kind), -- 282
					repoPath = repoPath, -- 283
					progress = 0, -- 284
					message = "queued" -- 285
				} -- 285
			end -- 285
			if onStatus then -- 285
				onStatus(status) -- 288
			end -- 288
			local lastEmitAt = App.runningTime -- 289
			Director.systemScheduler:schedule(function() -- 290
				if settled or finishFromStatus() then -- 290
					return true -- 291
				end -- 291
				if stopRequest then -- 291
					return false -- 292
				end -- 292
				if isCancelled and isCancelled() then -- 292
					requestStop("git command canceled", true) -- 294
					return settled -- 295
				end -- 295
				local nowTime = App.runningTime -- 297
				local idle = download and download:hasTimedOut() -- 298
				if idle or totalTimeout ~= nil and nowTime - startedAt >= totalTimeout then -- 298
					requestStop(idle and "git download stalled" or "git command timed out") -- 300
					return settled -- 301
				end -- 301
				if onStatus and status and nowTime - lastEmitAt >= 1 then -- 301
					lastEmitAt = nowTime -- 304
					onStatus(status) -- 305
				end -- 305
				return false -- 307
			end) -- 290
		end -- 227
	) -- 227
end -- 219
local function encodeJSON(obj) -- 312
	local text = safeJsonEncode(obj) -- 313
	return text -- 314
end -- 312
local function formatGitStatusOutput(status) -- 317
	if not status then -- 317
		return "" -- 318
	end -- 318
	local lines = {} -- 319
	local state = toStr(status.state) -- 320
	local kind = toStr(status.kind) -- 321
	local message = toStr(status.message) -- 322
	local errorMessage = toStr(status.error) -- 323
	if kind ~= "" or state ~= "" then -- 323
		lines[#lines + 1] = table.concat( -- 325
			__TS__ArrayFilter( -- 325
				{kind, state}, -- 325
				function(____, item) return item ~= "" end -- 325
			), -- 325
			": " -- 325
		) -- 325
	end -- 325
	if message ~= "" then -- 325
		lines[#lines + 1] = message -- 327
	end -- 327
	if errorMessage ~= "" then -- 327
		lines[#lines + 1] = errorMessage -- 328
	end -- 328
	local data = status.data -- 329
	if data ~= nil then -- 329
		local dataText = encodeJSON(data) -- 331
		lines[#lines + 1] = dataText ~= nil and dataText or tostring(data) -- 332
	end -- 332
	return truncateCommandOutput(table.concat(lines, "\n")) -- 334
end -- 317
local function emitGitProgress(mode, operationId, onProgress, status) -- 337
	if not onProgress then -- 337
		return -- 343
	end -- 343
	local progress = type(status.progress) == "number" and status.progress or nil -- 344
	local kind = toStr(status.kind) -- 345
	local message = toStr(status.message) -- 346
	local state = toStr(status.state) -- 347
	local jobId = type(status.id) == "number" and status.id or nil -- 348
	onProgress({ -- 349
		state = "running", -- 350
		mode = mode, -- 351
		operationId = operationId, -- 352
		stage = kind ~= "" and kind or "git", -- 353
		message = message ~= "" and message or (state ~= "" and state or "running"), -- 354
		progress = progress, -- 355
		jobId = jobId, -- 356
		gitState = state ~= "" and state or nil, -- 357
		gitKind = kind ~= "" and kind or nil -- 358
	}) -- 358
end -- 337
local function cloneGitToTarget(req) -- 362
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 362
		local parsed = parseGitCloneCommand(req.command) -- 370
		if parsed == nil then -- 370
			return ____awaiter_resolve(nil, nil) -- 370
		end -- 370
		if not parsed.success then -- 370
			return ____awaiter_resolve(nil, { -- 370
				success = false, -- 373
				mode = "git", -- 373
				output = "", -- 373
				message = parsed.message, -- 373
				phase = "validate" -- 373
			}) -- 373
		end -- 373
		local target = resolveWorkspaceFilePath(req.workDir, parsed.target) -- 375
		if not target then -- 375
			return ____awaiter_resolve(nil, { -- 375
				success = false, -- 377
				mode = "git", -- 377
				output = "", -- 377
				message = "invalid clone target path", -- 377
				phase = "validate" -- 377
			}) -- 377
		end -- 377
		if Content:exist(target) then -- 377
			return ____awaiter_resolve(nil, { -- 377
				success = false, -- 380
				mode = "git", -- 380
				output = "", -- 380
				message = "target already exists", -- 380
				phase = "validate" -- 380
			}) -- 380
		end -- 380
		local targetParent = Path:getPath(target) -- 382
		if not ensureDirPath(targetParent) then -- 382
			return ____awaiter_resolve(nil, {success = false, mode = "git", output = "", message = "failed to create target parent directory"}) -- 382
		end -- 382
		local tempRoot = getAgentDownloadTempRoot() -- 386
		if not ensureDirPath(tempRoot) then -- 386
			return ____awaiter_resolve(nil, {success = false, mode = "git", output = "", message = "failed to create agent download temp directory"}) -- 386
		end -- 386
		local tempPath = Path(tempRoot, req.operationId .. ".repo") -- 390
		Content:remove(tempPath) -- 391
		local depth = parsed.depth or "1" -- 392
		local ____array_14 = __TS__SparseArrayNew( -- 392
			"clone", -- 394
			quoteGitArg(parsed.url), -- 395
			quoteGitArg(Path:getFilename(tempPath)), -- 396
			table.unpack(parsed.ref ~= nil and parsed.ref ~= "" and ({ -- 397
				"-b", -- 397
				quoteGitArg(parsed.ref) -- 397
			}) or ({})) -- 397
		) -- 397
		__TS__SparseArrayPush( -- 397
			____array_14, -- 397
			table.unpack(depth ~= "" and ({ -- 398
				"--depth",
				quoteGitArg(depth) -- 398
			}) or ({})) -- 398
		) -- 398
		local command = table.concat( -- 393
			{__TS__SparseArraySpread(____array_14)}, -- 393
			" " -- 399
		) -- 399
		local ____this_16 -- 399
		____this_16 = req -- 400
		local ____opt_15 = ____this_16.onProgress -- 400
		if ____opt_15 ~= nil then -- 400
			____opt_15(____this_16, { -- 400
				state = "pending", -- 401
				mode = "git", -- 402
				operationId = req.operationId, -- 403
				stage = "clone", -- 404
				message = "clone pending", -- 405
				progress = 0 -- 406
			}) -- 406
		end -- 406
		local gitRes = __TS__Await(runGitAndWait( -- 408
			tempRoot, -- 409
			command, -- 410
			function(status) return emitGitProgress("git", req.operationId, req.onProgress, status) end, -- 411
			req.isCancelled, -- 412
			req.timeoutSeconds, -- 413
			true -- 414
		)) -- 414
		if not gitRes.success then -- 414
			local cleanupError = cleanupPath(tempPath) -- 417
			local ____formatGitStatusOutput_result_20 = formatGitStatusOutput(gitRes.status) -- 421
			local ____temp_21 = gitRes.message or "git clone failed" -- 422
			local ____gitRes_interrupted_19 = gitRes.interrupted -- 423
			if not ____gitRes_interrupted_19 then -- 423
				local ____this_18 -- 423
				____this_18 = req -- 423
				local ____opt_17 = ____this_18.isCancelled -- 423
				____gitRes_interrupted_19 = (____opt_17 and ____opt_17(____this_18)) == true -- 423
			end -- 423
			return ____awaiter_resolve(nil, { -- 423
				success = false, -- 419
				mode = "git", -- 420
				output = ____formatGitStatusOutput_result_20, -- 421
				message = ____temp_21, -- 422
				interrupted = ____gitRes_interrupted_19, -- 423
				cleanupError = cleanupError -- 424
			}) -- 424
		end -- 424
		if not Content:move(tempPath, target) then -- 424
			local cleanupError = cleanupPath(tempPath) -- 428
			return ____awaiter_resolve( -- 428
				nil, -- 428
				{ -- 429
					success = false, -- 429
					mode = "git", -- 429
					output = formatGitStatusOutput(gitRes.status), -- 429
					message = "failed to move cloned repository into target path", -- 429
					cleanupError = cleanupError -- 429
				} -- 429
			) -- 429
		end -- 429
		if not refreshWorkspaceTree(req.workDir) then -- 429
			Log("Warn", "[execute_command] failed to refresh Web IDE tree after clone target=" .. target) -- 432
		end -- 432
		local commit = getGitHeadCommit(target) -- 434
		local output = table.concat( -- 435
			__TS__ArrayFilter( -- 435
				{ -- 435
					formatGitStatusOutput(gitRes.status), -- 436
					(("cloned " .. parsed.url) .. " to ") .. parsed.target, -- 436
					commit ~= nil and "commit " .. commit or "" -- 438
				}, -- 438
				function(____, item) return item ~= "" end -- 439
			), -- 439
			"\n" -- 439
		) -- 439
		return ____awaiter_resolve( -- 439
			nil, -- 439
			{ -- 440
				success = true, -- 440
				mode = "git", -- 440
				output = truncateCommandOutput(output) -- 440
			} -- 440
		) -- 440
	end) -- 440
end -- 362
local function loadGitProfile() -- 443
	local rows -- 444
	do -- 444
		local function ____catch() -- 444
			return true, nil -- 448
		end -- 448
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 448
			rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 446
		end) -- 446
		if not ____try then -- 446
			____hasReturned, ____returnValue = ____catch() -- 446
		end -- 446
		if ____hasReturned then -- 446
			return ____returnValue -- 445
		end -- 445
	end -- 445
	if rows == nil or rows[1] == nil then -- 445
		return nil -- 450
	end -- 450
	local name = toStr(rows[1][1]) -- 451
	local email = toStr(rows[1][2]) -- 452
	if name == "" and email == "" then -- 452
		return nil -- 453
	end -- 453
	return {name = name, email = email} -- 454
end -- 443
local function applyGitProfileToCommit(command) -- 457
	local args = shellSplit(command) -- 458
	if args[1] ~= "commit" then -- 458
		return command -- 459
	end -- 459
	local hasName = false -- 460
	local hasEmail = false -- 461
	for ____, arg in ipairs(args) do -- 462
		if arg == "--author-name" then
			hasName = true -- 463
		end -- 463
		if arg == "--author-email" then
			hasEmail = true -- 464
		end -- 464
	end -- 464
	if hasName and hasEmail then -- 464
		return command -- 466
	end -- 466
	local profile = loadGitProfile() -- 467
	if not profile then -- 467
		return command -- 468
	end -- 468
	local additions = {} -- 469
	if not hasName and profile.name ~= "" then -- 469
		__TS__ArrayPush( -- 471
			additions, -- 471
			"--author-name",
			quoteGitArg(profile.name) -- 471
		) -- 471
	end -- 471
	if not hasEmail and profile.email ~= "" then -- 471
		__TS__ArrayPush( -- 474
			additions, -- 474
			"--author-email",
			quoteGitArg(profile.email) -- 474
		) -- 474
	end -- 474
	if #additions == 0 then -- 474
		return command -- 476
	end -- 476
	return (command .. " ") .. table.concat(additions, " ") -- 477
end -- 457
function ____exports.executeGitCommand(req) -- 480
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 480
		local command = normalizeGitCommand(req.command or "") -- 489
		if command == "" then -- 489
			return ____awaiter_resolve(nil, { -- 489
				success = false, -- 491
				mode = "git", -- 491
				output = "", -- 491
				message = "missing command", -- 491
				phase = "validate" -- 491
			}) -- 491
		end -- 491
		local commandArgs = shellSplit(command) -- 493
		if #commandArgs == 0 or __TS__StringStartsWith(commandArgs[1], "-") then -- 493
			return ____awaiter_resolve(nil, { -- 493
				success = false, -- 496
				mode = "git", -- 497
				output = "", -- 498
				message = "top-level Git options such as -C, --git-dir, and --work-tree are not supported; use the project-relative cwd parameter",
				phase = "validate" -- 500
			}) -- 500
		end -- 500
		local cloneResult = __TS__Await(cloneGitToTarget({ -- 503
			workDir = req.workDir, -- 504
			command = command, -- 505
			operationId = req.operationId, -- 506
			timeoutSeconds = req.timeoutSeconds, -- 507
			onProgress = req.onProgress, -- 508
			isCancelled = req.isCancelled -- 509
		})) -- 509
		if cloneResult ~= nil then -- 509
			return ____awaiter_resolve(nil, cloneResult) -- 509
		end -- 509
		local cwd = resolveWorkspaceDirectoryPath(req.workDir, req.cwd) -- 512
		if not cwd.success then -- 512
			return ____awaiter_resolve(nil, { -- 512
				success = false, -- 514
				mode = "git", -- 514
				output = "", -- 514
				cwd = req.cwd, -- 514
				message = cwd.message, -- 514
				phase = "validate" -- 514
			}) -- 514
		end -- 514
		command = applyGitProfileToCommit(command) -- 516
		local ____this_23 -- 516
		____this_23 = req -- 517
		local ____opt_22 = ____this_23.onProgress -- 517
		if ____opt_22 ~= nil then -- 517
			____opt_22(____this_23, { -- 517
				state = "pending", -- 518
				mode = "git", -- 519
				operationId = req.operationId, -- 520
				stage = "git", -- 521
				message = "git command pending", -- 522
				progress = 0 -- 523
			}) -- 523
		end -- 523
		local gitRes = __TS__Await(runGitAndWait( -- 525
			cwd.path, -- 526
			command, -- 527
			function(status) return emitGitProgress("git", req.operationId, req.onProgress, status) end, -- 528
			function() -- 529
				local ____this_25 -- 529
				____this_25 = req -- 529
				local ____opt_24 = ____this_25.isCancelled -- 529
				return (____opt_24 and ____opt_24(____this_25)) == true -- 529
			end, -- 529
			req.timeoutSeconds -- 530
		)) -- 530
		local output = formatGitStatusOutput(gitRes.status) -- 532
		if not gitRes.success then -- 532
			local ____output_29 = output -- 537
			local ____cwd_relative_30 = cwd.relative -- 538
			local ____temp_31 = gitRes.message or "git command failed" -- 539
			local ____gitRes_interrupted_28 = gitRes.interrupted -- 540
			if not ____gitRes_interrupted_28 then -- 540
				local ____this_27 -- 540
				____this_27 = req -- 540
				local ____opt_26 = ____this_27.isCancelled -- 540
				____gitRes_interrupted_28 = (____opt_26 and ____opt_26(____this_27)) == true -- 540
			end -- 540
			return ____awaiter_resolve(nil, { -- 540
				success = false, -- 535
				mode = "git", -- 536
				output = ____output_29, -- 537
				cwd = ____cwd_relative_30, -- 538
				message = ____temp_31, -- 539
				interrupted = ____gitRes_interrupted_28 -- 540
			}) -- 540
		end -- 540
		if not refreshWorkspaceTree(req.workDir) then -- 540
			Log("Warn", (("[execute_command] failed to refresh Web IDE tree after Git command workDir=" .. req.workDir) .. " cwd=") .. cwd.relative) -- 544
		end -- 544
		return ____awaiter_resolve(nil, {success = true, mode = "git", cwd = cwd.relative, output = output}) -- 544
	end) -- 544
end -- 480
return ____exports -- 480