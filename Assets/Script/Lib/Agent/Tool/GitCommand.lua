-- [ts]: GitCommand.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringCharAt = ____lualib.__TS__StringCharAt -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringSlice = ____lualib.__TS__StringSlice -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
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
			local progress = status.progress or 0 -- 195
			if nextStage ~= stage then -- 195
				stage = nextStage -- 197
				lastActivity = App.runningTime -- 198
				lastBytes = bytes -- 199
				lastProgress = progress -- 200
			elseif bytes > lastBytes or progress > lastProgress then -- 200
				lastActivity = App.runningTime -- 202
				lastBytes = math.max(bytes, lastBytes) -- 203
				lastProgress = math.max(progress, lastProgress) -- 204
			end -- 204
		end, -- 192
		hasTimedOut = function(self) -- 207
			if stage == nil then -- 207
				return false -- 208
			end -- 208
			local idleLimit = stage == "connecting" and 90 or 120 -- 209
			return App.runningTime - lastActivity >= idleLimit -- 210
		end -- 207
	} -- 207
end -- 186
local function runGitAndWait(repoPath, command, onStatus, isCancelled, timeout, watchDownload) -- 215
	if watchDownload == nil then -- 215
		watchDownload = false -- 221
	end -- 221
	return __TS__New( -- 223
		__TS__Promise, -- 223
		function(____, resolve) -- 223
			local download = watchDownload and createGitDownloadWatchdog() or nil -- 224
			local ____timeout_1 = timeout -- 225
			if ____timeout_1 == nil then -- 225
				local ____watchDownload_0 -- 225
				if watchDownload then -- 225
					____watchDownload_0 = nil -- 225
				else -- 225
					____watchDownload_0 = 600 -- 225
				end -- 225
				____timeout_1 = ____watchDownload_0 -- 225
			end -- 225
			local totalTimeout = ____timeout_1 -- 225
			local startedAt = App.runningTime -- 226
			local status -- 227
			local jobId = 0 -- 228
			local settled = false -- 229
			local canceled = false -- 230
			local function finish(result) -- 231
				if settled then -- 231
					return -- 232
				end -- 232
				settled = true -- 233
				resolve(nil, result) -- 234
			end -- 231
			local function finishFromStatus() -- 236
				local state = toStr(status and status.state) -- 237
				if state == "done" then -- 237
					finish({success = true, status = status}) -- 239
					return true -- 240
				end -- 240
				if state == "error" or state == "canceled" then -- 240
					local errorMessage = toStr(status and status.error) -- 243
					local statusMessage = toStr(status and status.message) -- 244
					finish({success = false, message = errorMessage ~= "" and errorMessage or (statusMessage ~= "" and statusMessage or (state == "canceled" and "git command canceled" or "git command failed")), status = status, interrupted = state == "canceled"}) -- 245
					return true -- 251
				end -- 251
				return false -- 253
			end -- 236
			jobId = Git:run( -- 255
				repoPath, -- 255
				command, -- 255
				function(nextStatus) -- 255
					if download ~= nil then -- 255
						download:observe(nextStatus) -- 256
					end -- 256
					status = nextStatus -- 257
					if onStatus then -- 257
						onStatus(status) -- 258
					end -- 258
					return finishFromStatus() -- 259
				end, -- 255
				"" -- 260
			) -- 260
			if jobId == nil or jobId <= 0 then -- 260
				finish({success = false, message = "failed to start git command"}) -- 262
				return -- 263
			end -- 263
			if not status then -- 263
				local kind = string.match(command, "^(%S+)") -- 266
				status = { -- 267
					id = jobId, -- 268
					state = "queued", -- 269
					kind = toStr(kind), -- 270
					repoPath = repoPath, -- 271
					progress = 0, -- 272
					message = "queued" -- 273
				} -- 273
			end -- 273
			if onStatus then -- 273
				onStatus(status) -- 276
			end -- 276
			local lastEmitAt = App.runningTime -- 277
			Director.systemScheduler:schedule(function() -- 278
				if settled then -- 278
					return true -- 279
				end -- 279
				if not canceled and isCancelled and isCancelled() then -- 279
					canceled = true -- 281
					Git:cancel(jobId) -- 282
					finish({success = false, message = "git command canceled", status = status, interrupted = true}) -- 283
					return true -- 284
				end -- 284
				if finishFromStatus() then -- 284
					return true -- 286
				end -- 286
				local nowTime = App.runningTime -- 287
				local idle = download and download:hasTimedOut() -- 288
				if idle or totalTimeout ~= nil and nowTime - startedAt >= totalTimeout then -- 288
					finish({success = false, message = idle and "git download stalled" or "git command timed out", status = status}) -- 290
					Git:cancel(jobId) -- 291
					return true -- 292
				end -- 292
				if onStatus and status and nowTime - lastEmitAt >= 1 then -- 292
					lastEmitAt = nowTime -- 295
					onStatus(status) -- 296
				end -- 296
				return false -- 298
			end) -- 278
		end -- 223
	) -- 223
end -- 215
local function encodeJSON(obj) -- 303
	local text = safeJsonEncode(obj) -- 304
	return text -- 305
end -- 303
local function formatGitStatusOutput(status) -- 308
	if not status then -- 308
		return "" -- 309
	end -- 309
	local lines = {} -- 310
	local state = toStr(status.state) -- 311
	local kind = toStr(status.kind) -- 312
	local message = toStr(status.message) -- 313
	local errorMessage = toStr(status.error) -- 314
	if kind ~= "" or state ~= "" then -- 314
		lines[#lines + 1] = table.concat( -- 316
			__TS__ArrayFilter( -- 316
				{kind, state}, -- 316
				function(____, item) return item ~= "" end -- 316
			), -- 316
			": " -- 316
		) -- 316
	end -- 316
	if message ~= "" then -- 316
		lines[#lines + 1] = message -- 318
	end -- 318
	if errorMessage ~= "" then -- 318
		lines[#lines + 1] = errorMessage -- 319
	end -- 319
	local data = status.data -- 320
	if data ~= nil then -- 320
		local dataText = encodeJSON(data) -- 322
		lines[#lines + 1] = dataText ~= nil and dataText or tostring(data) -- 323
	end -- 323
	return truncateCommandOutput(table.concat(lines, "\n")) -- 325
end -- 308
local function emitGitProgress(mode, operationId, onProgress, status) -- 328
	if not onProgress then -- 328
		return -- 334
	end -- 334
	local progress = type(status.progress) == "number" and status.progress or nil -- 335
	local kind = toStr(status.kind) -- 336
	local message = toStr(status.message) -- 337
	local state = toStr(status.state) -- 338
	local jobId = type(status.id) == "number" and status.id or nil -- 339
	onProgress({ -- 340
		state = "running", -- 341
		mode = mode, -- 342
		operationId = operationId, -- 343
		stage = kind ~= "" and kind or "git", -- 344
		message = message ~= "" and message or (state ~= "" and state or "running"), -- 345
		progress = progress, -- 346
		jobId = jobId, -- 347
		gitState = state ~= "" and state or nil, -- 348
		gitKind = kind ~= "" and kind or nil -- 349
	}) -- 349
end -- 328
local function cloneGitToTarget(req) -- 353
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 353
		local parsed = parseGitCloneCommand(req.command) -- 361
		if parsed == nil then -- 361
			return ____awaiter_resolve(nil, nil) -- 361
		end -- 361
		if not parsed.success then -- 361
			return ____awaiter_resolve(nil, { -- 361
				success = false, -- 364
				mode = "git", -- 364
				output = "", -- 364
				message = parsed.message, -- 364
				phase = "validate" -- 364
			}) -- 364
		end -- 364
		local target = resolveWorkspaceFilePath(req.workDir, parsed.target) -- 366
		if not target then -- 366
			return ____awaiter_resolve(nil, { -- 366
				success = false, -- 368
				mode = "git", -- 368
				output = "", -- 368
				message = "invalid clone target path", -- 368
				phase = "validate" -- 368
			}) -- 368
		end -- 368
		if Content:exist(target) then -- 368
			return ____awaiter_resolve(nil, { -- 368
				success = false, -- 371
				mode = "git", -- 371
				output = "", -- 371
				message = "target already exists", -- 371
				phase = "validate" -- 371
			}) -- 371
		end -- 371
		local targetParent = Path:getPath(target) -- 373
		if not ensureDirPath(targetParent) then -- 373
			return ____awaiter_resolve(nil, {success = false, mode = "git", output = "", message = "failed to create target parent directory"}) -- 373
		end -- 373
		local tempRoot = getAgentDownloadTempRoot() -- 377
		if not ensureDirPath(tempRoot) then -- 377
			return ____awaiter_resolve(nil, {success = false, mode = "git", output = "", message = "failed to create agent download temp directory"}) -- 377
		end -- 377
		local tempPath = Path(tempRoot, req.operationId .. ".repo") -- 381
		Content:remove(tempPath) -- 382
		local depth = parsed.depth or "1" -- 383
		local ____array_12 = __TS__SparseArrayNew( -- 383
			"clone", -- 385
			quoteGitArg(parsed.url), -- 386
			quoteGitArg(Path:getFilename(tempPath)), -- 387
			table.unpack(parsed.ref ~= nil and parsed.ref ~= "" and ({ -- 388
				"-b", -- 388
				quoteGitArg(parsed.ref) -- 388
			}) or ({})) -- 388
		) -- 388
		__TS__SparseArrayPush( -- 388
			____array_12, -- 388
			table.unpack(depth ~= "" and ({ -- 389
				"--depth",
				quoteGitArg(depth) -- 389
			}) or ({})) -- 389
		) -- 389
		local command = table.concat( -- 384
			{__TS__SparseArraySpread(____array_12)}, -- 384
			" " -- 390
		) -- 390
		local ____this_14 -- 390
		____this_14 = req -- 391
		local ____opt_13 = ____this_14.onProgress -- 391
		if ____opt_13 ~= nil then -- 391
			____opt_13(____this_14, { -- 391
				state = "pending", -- 392
				mode = "git", -- 393
				operationId = req.operationId, -- 394
				stage = "clone", -- 395
				message = "clone pending", -- 396
				progress = 0 -- 397
			}) -- 397
		end -- 397
		local gitRes = __TS__Await(runGitAndWait( -- 399
			tempRoot, -- 400
			command, -- 401
			function(status) return emitGitProgress("git", req.operationId, req.onProgress, status) end, -- 402
			req.isCancelled, -- 403
			req.timeoutSeconds, -- 404
			true -- 405
		)) -- 405
		if not gitRes.success then -- 405
			local cleanupError = cleanupPath(tempPath) -- 408
			local ____formatGitStatusOutput_result_18 = formatGitStatusOutput(gitRes.status) -- 412
			local ____temp_19 = gitRes.message or "git clone failed" -- 413
			local ____gitRes_interrupted_17 = gitRes.interrupted -- 414
			if not ____gitRes_interrupted_17 then -- 414
				local ____this_16 -- 414
				____this_16 = req -- 414
				local ____opt_15 = ____this_16.isCancelled -- 414
				____gitRes_interrupted_17 = (____opt_15 and ____opt_15(____this_16)) == true -- 414
			end -- 414
			return ____awaiter_resolve(nil, { -- 414
				success = false, -- 410
				mode = "git", -- 411
				output = ____formatGitStatusOutput_result_18, -- 412
				message = ____temp_19, -- 413
				interrupted = ____gitRes_interrupted_17, -- 414
				cleanupError = cleanupError -- 415
			}) -- 415
		end -- 415
		if not Content:move(tempPath, target) then -- 415
			local cleanupError = cleanupPath(tempPath) -- 419
			return ____awaiter_resolve( -- 419
				nil, -- 419
				{ -- 420
					success = false, -- 420
					mode = "git", -- 420
					output = formatGitStatusOutput(gitRes.status), -- 420
					message = "failed to move cloned repository into target path", -- 420
					cleanupError = cleanupError -- 420
				} -- 420
			) -- 420
		end -- 420
		if not refreshWorkspaceTree(req.workDir) then -- 420
			Log("Warn", "[execute_command] failed to refresh Web IDE tree after clone target=" .. target) -- 423
		end -- 423
		local commit = getGitHeadCommit(target) -- 425
		local output = table.concat( -- 426
			__TS__ArrayFilter( -- 426
				{ -- 426
					formatGitStatusOutput(gitRes.status), -- 427
					(("cloned " .. parsed.url) .. " to ") .. parsed.target, -- 427
					commit ~= nil and "commit " .. commit or "" -- 429
				}, -- 429
				function(____, item) return item ~= "" end -- 430
			), -- 430
			"\n" -- 430
		) -- 430
		return ____awaiter_resolve( -- 430
			nil, -- 430
			{ -- 431
				success = true, -- 431
				mode = "git", -- 431
				output = truncateCommandOutput(output) -- 431
			} -- 431
		) -- 431
	end) -- 431
end -- 353
local function loadGitProfile() -- 434
	local rows -- 435
	do -- 435
		local function ____catch() -- 435
			return true, nil -- 439
		end -- 439
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 439
			rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 437
		end) -- 437
		if not ____try then -- 437
			____hasReturned, ____returnValue = ____catch() -- 437
		end -- 437
		if ____hasReturned then -- 437
			return ____returnValue -- 436
		end -- 436
	end -- 436
	if rows == nil or rows[1] == nil then -- 436
		return nil -- 441
	end -- 441
	local name = toStr(rows[1][1]) -- 442
	local email = toStr(rows[1][2]) -- 443
	if name == "" and email == "" then -- 443
		return nil -- 444
	end -- 444
	return {name = name, email = email} -- 445
end -- 434
local function applyGitProfileToCommit(command) -- 448
	local args = shellSplit(command) -- 449
	if args[1] ~= "commit" then -- 449
		return command -- 450
	end -- 450
	local hasName = false -- 451
	local hasEmail = false -- 452
	for ____, arg in ipairs(args) do -- 453
		if arg == "--author-name" then
			hasName = true -- 454
		end -- 454
		if arg == "--author-email" then
			hasEmail = true -- 455
		end -- 455
	end -- 455
	if hasName and hasEmail then -- 455
		return command -- 457
	end -- 457
	local profile = loadGitProfile() -- 458
	if not profile then -- 458
		return command -- 459
	end -- 459
	local additions = {} -- 460
	if not hasName and profile.name ~= "" then -- 460
		__TS__ArrayPush( -- 462
			additions, -- 462
			"--author-name",
			quoteGitArg(profile.name) -- 462
		) -- 462
	end -- 462
	if not hasEmail and profile.email ~= "" then -- 462
		__TS__ArrayPush( -- 465
			additions, -- 465
			"--author-email",
			quoteGitArg(profile.email) -- 465
		) -- 465
	end -- 465
	if #additions == 0 then -- 465
		return command -- 467
	end -- 467
	return (command .. " ") .. table.concat(additions, " ") -- 468
end -- 448
function ____exports.executeGitCommand(req) -- 471
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 471
		local command = normalizeGitCommand(req.command or "") -- 480
		if command == "" then -- 480
			return ____awaiter_resolve(nil, { -- 480
				success = false, -- 482
				mode = "git", -- 482
				output = "", -- 482
				message = "missing command", -- 482
				phase = "validate" -- 482
			}) -- 482
		end -- 482
		local commandArgs = shellSplit(command) -- 484
		if #commandArgs == 0 or __TS__StringStartsWith(commandArgs[1], "-") then -- 484
			return ____awaiter_resolve(nil, { -- 484
				success = false, -- 487
				mode = "git", -- 488
				output = "", -- 489
				message = "top-level Git options such as -C, --git-dir, and --work-tree are not supported; use the project-relative cwd parameter",
				phase = "validate" -- 491
			}) -- 491
		end -- 491
		local cloneResult = __TS__Await(cloneGitToTarget({ -- 494
			workDir = req.workDir, -- 495
			command = command, -- 496
			operationId = req.operationId, -- 497
			timeoutSeconds = req.timeoutSeconds, -- 498
			onProgress = req.onProgress, -- 499
			isCancelled = req.isCancelled -- 500
		})) -- 500
		if cloneResult ~= nil then -- 500
			return ____awaiter_resolve(nil, cloneResult) -- 500
		end -- 500
		local cwd = resolveWorkspaceDirectoryPath(req.workDir, req.cwd) -- 503
		if not cwd.success then -- 503
			return ____awaiter_resolve(nil, { -- 503
				success = false, -- 505
				mode = "git", -- 505
				output = "", -- 505
				cwd = req.cwd, -- 505
				message = cwd.message, -- 505
				phase = "validate" -- 505
			}) -- 505
		end -- 505
		command = applyGitProfileToCommit(command) -- 507
		local ____this_21 -- 507
		____this_21 = req -- 508
		local ____opt_20 = ____this_21.onProgress -- 508
		if ____opt_20 ~= nil then -- 508
			____opt_20(____this_21, { -- 508
				state = "pending", -- 509
				mode = "git", -- 510
				operationId = req.operationId, -- 511
				stage = "git", -- 512
				message = "git command pending", -- 513
				progress = 0 -- 514
			}) -- 514
		end -- 514
		local gitRes = __TS__Await(runGitAndWait( -- 516
			cwd.path, -- 517
			command, -- 518
			function(status) return emitGitProgress("git", req.operationId, req.onProgress, status) end, -- 519
			function() -- 520
				local ____this_23 -- 520
				____this_23 = req -- 520
				local ____opt_22 = ____this_23.isCancelled -- 520
				return (____opt_22 and ____opt_22(____this_23)) == true -- 520
			end, -- 520
			req.timeoutSeconds -- 521
		)) -- 521
		local output = formatGitStatusOutput(gitRes.status) -- 523
		if not gitRes.success then -- 523
			local ____output_27 = output -- 528
			local ____cwd_relative_28 = cwd.relative -- 529
			local ____temp_29 = gitRes.message or "git command failed" -- 530
			local ____gitRes_interrupted_26 = gitRes.interrupted -- 531
			if not ____gitRes_interrupted_26 then -- 531
				local ____this_25 -- 531
				____this_25 = req -- 531
				local ____opt_24 = ____this_25.isCancelled -- 531
				____gitRes_interrupted_26 = (____opt_24 and ____opt_24(____this_25)) == true -- 531
			end -- 531
			return ____awaiter_resolve(nil, { -- 531
				success = false, -- 526
				mode = "git", -- 527
				output = ____output_27, -- 528
				cwd = ____cwd_relative_28, -- 529
				message = ____temp_29, -- 530
				interrupted = ____gitRes_interrupted_26 -- 531
			}) -- 531
		end -- 531
		if not refreshWorkspaceTree(req.workDir) then -- 531
			Log("Warn", (("[execute_command] failed to refresh Web IDE tree after Git command workDir=" .. req.workDir) .. " cwd=") .. cwd.relative) -- 535
		end -- 535
		return ____awaiter_resolve(nil, {success = true, mode = "git", cwd = cwd.relative, output = output}) -- 535
	end) -- 535
end -- 471
return ____exports -- 471