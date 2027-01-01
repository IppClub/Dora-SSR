-- [ts]: CommandPreview.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local DoraObject = ____Dora.Object -- 2
local Path = ____Dora.Path -- 2
local Vec2 = ____Dora.Vec2 -- 2
local sleep = ____Dora.sleep -- 2
local Config = require("Agent.Config.Defaults") -- 3
local ____EntryLease = require("Agent.Tool.EntryLease") -- 4
local acquireEntryLease = ____EntryLease.acquireEntryLease -- 4
local recordEntryLeaseRun = ____EntryLease.recordEntryLeaseRun -- 4
local ownsEntryLease = ____EntryLease.ownsEntryLease -- 4
local releaseEntryLease = ____EntryLease.releaseEntryLease -- 4
local ____Operation = require("Agent.Tool.Operation") -- 5
local createOperationId = ____Operation.createOperationId -- 5
local ____Workspace = require("Agent.Tool.Workspace") -- 6
local isValidWorkspacePath = ____Workspace.isValidWorkspacePath -- 6
local ensureDirPath = ____Workspace.ensureDirPath -- 6
local ____ToolBudgets = require("Agent.Tool.ToolBudgets") -- 7
local PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS = ____ToolBudgets.PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS -- 7
local PREVIEW_GAME_TIMEOUT_SECONDS = ____ToolBudgets.PREVIEW_GAME_TIMEOUT_SECONDS -- 7
local ____Utils = require("Agent.Utils") -- 8
local safeJsonDecode = ____Utils.safeJsonDecode -- 8
local safeJsonEncode = ____Utils.safeJsonEncode -- 8
local ____GodotBuild = require("Agent.Tool.GodotBuild") -- 10
local findGodotProject = ____GodotBuild.findGodotProject -- 10
local ____BinaryMetadata = require("Agent.Tool.BinaryMetadata") -- 11
local readBinaryResourceMetadata = ____BinaryMetadata.readBinaryResourceMetadata -- 11
local function parsePreviewTaps(input, lastCapture) -- 42
	local decoded = safeJsonDecode(input) -- 43
	local script = decoded -- 44
	if type(script) ~= "table" or (script and script.version) ~= 1 or not __TS__ArrayIsArray(script.events) or #script.events < 1 or #script.events > 32 then -- 44
		error("Input script must be version 1 with 1–32 tap events") -- 47
	end -- 47
	local taps = {} -- 49
	local previous = -1 -- 50
	for ____, raw in ipairs(script.events) do -- 51
		if type(raw) ~= "table" then -- 51
			error("Invalid preview tap #" .. tostring(#taps + 1)) -- 52
		end -- 52
		local ____raw_2 = raw -- 53
		local at = ____raw_2.at -- 53
		local x = ____raw_2.x -- 53
		local y = ____raw_2.y -- 53
		local kind = ____raw_2.type -- 53
		if kind ~= "tap" or type(at) ~= "number" or not __TS__NumberIsFinite(at) or at < 0 or at <= previous or at > lastCapture or type(x) ~= "number" or not __TS__NumberIsFinite(x) or x < 0 or x >= 1 or type(y) ~= "number" or not __TS__NumberIsFinite(y) or y < 0 or y >= 1 then -- 53
			error(("Invalid preview tap #" .. tostring(#taps + 1)) .. ": expected increasing times through the last capture and coordinates in [0, 1)") -- 57
		end -- 57
		taps[#taps + 1] = {at = at, x = x, y = y} -- 59
		previous = at -- 60
	end -- 60
	return taps -- 62
end -- 42
____exports.COMMAND_VISION_DIR = ".agent/vision" -- 65
local PREVIEW_ENTRY_EXTENSIONS = { -- 67
	"", -- 67
	"lua", -- 67
	"ts", -- 67
	"tsx", -- 67
	"yue", -- 67
	"tl", -- 67
	"xml" -- 67
} -- 67
--- Captures kept per project; oldest files roll out first.
____exports.COMMAND_VISION_MAX_FILES = 60 -- 76
--- Keep only the newest COMMAND_VISION_MAX_FILES capture files. Only files
-- named like <timestamp>-<random>.png (this feature's own output) are ever
-- removed; user-placed images in the same directory are untouched. Delete
-- failures are ignored: pruning must never break a capture.
function ____exports.pruneVisionCaptures(dir, keep) -- 84
	if keep == nil then -- 84
		keep = ____exports.COMMAND_VISION_MAX_FILES -- 84
	end -- 84
	if not Content:exist(dir) then -- 84
		return -- 85
	end -- 85
	local names = {} -- 86
	for ____, file in ipairs(Content:getFiles(dir)) do -- 87
		if (string.match(file, "^%d+%-%d+%.png$")) ~= nil then -- 87
			names[#names + 1] = file -- 88
		end -- 88
	end -- 88
	if #names <= keep then -- 88
		return -- 90
	end -- 90
	__TS__ArraySort( -- 92
		names, -- 92
		function(____, a, b) return a < b and 1 or (a > b and -1 or 0) end -- 92
	) -- 92
	do -- 92
		local i = keep -- 93
		while i < #names do -- 93
			Content:remove(Path(dir, names[i + 1])) -- 94
			i = i + 1 -- 93
		end -- 93
	end -- 93
end -- 84
--- The previewGame function injected into execute_command's Lua sandbox.
-- It owns the game exclusively, captures 1-3 frames at the requested
-- seconds after runtime readiness, saves them under .agent/vision in the project
-- and returns the project-relative paths. Runs synchronously on the
-- command coroutine; frame callbacks are awaited with sleep() polling.
function ____exports.createPreviewGameInjection(req, entry) -- 105
	return function(opts) -- 115
		local o = type(opts) == "table" and opts or ({}) -- 116
		local file = type(o.entry) == "string" and __TS__StringTrim(o.entry) ~= "" and __TS__StringTrim(o.entry) or "init.lua" -- 117
		local function complete(result) -- 118
			local encoded = safeJsonEncode(result) -- 119
			if encoded then -- 119
				req.print(encoded) -- 120
			end -- 120
			local ____opt_3 = req.onResult -- 120
			if ____opt_3 ~= nil then -- 120
				____opt_3(result) -- 121
			end -- 121
			return result -- 122
		end -- 118
		local requestedTimes = o.captureAtSeconds -- 124
		if requestedTimes ~= nil and not __TS__ArrayIsArray(requestedTimes) then -- 124
			return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 126
		end -- 126
		local rawTimes = requestedTimes or ({0.5}) -- 128
		local times = {} -- 129
		for ____, value in ipairs(rawTimes) do -- 130
			if type(value) ~= "number" or not __TS__NumberIsFinite(value) then -- 130
				return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 132
			end -- 132
			times[#times + 1] = value -- 134
		end -- 134
		local sourceExt = string.lower(Path:getExt(file)) -- 136
		if not isValidWorkspacePath(file) or __TS__ArrayIndexOf(PREVIEW_ENTRY_EXTENSIONS, sourceExt) < 0 then -- 136
			return complete({success = false, message = "previewGame entry must be a built project-relative Lua, TypeScript, YueScript, Teal, or XML entry"}) -- 138
		end -- 138
		if #times < 1 or #times > 3 or __TS__ArraySome( -- 138
			times, -- 140
			function(____, t, i) return t < 0 or t > 10 or i > 0 and t <= times[i] end -- 140
		) then -- 140
			return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 141
		end -- 141
		local full = Path:replaceExt( -- 143
			Path(req.workDir, file), -- 143
			"lua" -- 143
		) -- 143
		if not Content:exist(full) then -- 143
			return complete({success = false, message = "Build the entry before previewGame; generated Lua was not found at " .. full}) -- 145
		end -- 145
		local taps -- 147
		if req.inputScript ~= nil then -- 147
			local ____opt_5 = Director:findProjectEntry(req.workDir, false, true) -- 147
			local kind = ____opt_5 and ____opt_5.kind -- 149
			if App.platform ~= "Windows" and App.platform ~= "macOS" and App.platform ~= "Linux" or type(_studio_agent_tool_begin) == "function" or kind ~= nil and kind ~= "dora" or findGodotProject(req.workDir, full) ~= nil or Director.beginGameCaptureTouch == nil or entry.setPreviewInputCleanup == nil then -- 149
				return complete({success = false, code = "PREVIEW_INPUT_UNSUPPORTED", message = "Tap replay requires a desktop native Dora preview"}) -- 154
			end -- 154
			do -- 154
				local function ____catch(e) -- 154
					return true, complete({ -- 159
						success = false, -- 159
						code = "INVALID_PREVIEW_INPUT", -- 159
						message = tostring(e) -- 159
					}) -- 159
				end -- 159
				local ____try, ____hasReturned, ____returnValue = pcall(function() -- 159
					taps = parsePreviewTaps(req.inputScript, times[#times]) -- 157
				end) -- 157
				if not ____try then -- 157
					____hasReturned, ____returnValue = ____catch(____hasReturned) -- 157
				end -- 157
				if ____hasReturned then -- 157
					return ____returnValue -- 156
				end -- 156
			end -- 156
		end -- 156
		if type(_studio_agent_tool_begin) == "function" then -- 156
			local reserveCapture = req.reserveCapture -- 163
			local reservation = reserveCapture and reserveCapture(#times) or nil -- 164
			if reservation and not reservation.success then -- 164
				return complete({success = false, message = reservation.message or "Vision capture budget exhausted", visionBudget = reservation.budget}) -- 165
			end -- 165
			local requestId -- 166
			local active = false -- 166
			local function cancel() -- 167
				if active and requestId then -- 167
					active = false -- 167
					if _studio_agent_tool_cancel ~= nil then -- 167
						_studio_agent_tool_cancel(requestId) -- 167
					end -- 167
				end -- 167
			end -- 167
			local ____opt_9 = req.registerCleanup -- 167
			if ____opt_9 ~= nil then -- 167
				____opt_9(cancel) -- 168
			end -- 168
			local result = {success = false, message = "Studio Agent Player preview did not complete", visionBudget = reservation and reservation.budget} -- 169
			do -- 169
				local function ____catch(____error) -- 169
					cancel() -- 192
					result = { -- 192
						success = false, -- 192
						message = tostring(____error), -- 192
						visionBudget = reservation and reservation.budget -- 192
					} -- 192
				end -- 192
				local ____try, ____hasReturned = pcall(function() -- 192
					local options = safeJsonEncode({entry = file, captureAtSeconds = times}) -- 171
					if not options then -- 171
						error("failed to encode Studio Agent preview options") -- 172
					end -- 172
					requestId = _studio_agent_tool_begin("preview-game", full, options, req.workDir) -- 173
					active = true -- 174
					local deadline = App.runningTime + PREVIEW_GAME_TIMEOUT_SECONDS -- 175
					local answer -- 176
					while not answer do -- 176
						local ____opt_13 = req.isCancelled -- 176
						if (____opt_13 and ____opt_13()) == true then -- 176
							error("previewGame cancelled") -- 178
						end -- 178
						if App.runningTime >= deadline then -- 178
							error("previewGame timed out") -- 179
						end -- 179
						answer = _studio_agent_tool_poll and _studio_agent_tool_poll(requestId) -- 180
						if not answer then -- 180
							sleep() -- 181
						end -- 181
					end -- 181
					active = false -- 183
					if not answer.success then -- 183
						error(answer.message or "Studio Agent Player preview failed") -- 184
					end -- 184
					local decoded = safeJsonDecode(answer.resultJSON or "") -- 185
					local value = decoded -- 186
					if not value or value.success ~= true or not __TS__ArrayIsArray(value.files) or not __TS__ArrayIsArray(value.frames) or #value.files ~= #times or #value.frames ~= #times or __TS__ArraySome( -- 186
						value.files, -- 189
						function(____, path) return type(path) ~= "string" or not __TS__StringStartsWith(path, ____exports.COMMAND_VISION_DIR .. "/") end -- 189
					) then -- 189
						error("Invalid Studio Agent Player preview result") -- 189
					end -- 189
					result = {success = true, files = value.files, frames = value.frames, visionBudget = reservation and reservation.budget} -- 190
					____exports.pruneVisionCaptures(Path(req.workDir, ".agent", "vision")) -- 191
				end) -- 191
				if not ____try then -- 191
					____catch(____hasReturned) -- 191
				end -- 191
				do -- 191
					local ____opt_21 = req.registerCleanup -- 191
					if ____opt_21 ~= nil then -- 191
						____opt_21(nil) -- 193
					end -- 193
				end -- 193
			end -- 193
			return complete(result) -- 194
		end -- 194
		if Director.beginGameCapture == nil or Director.captureGameAsync == nil or Director.endGameCapture == nil then -- 194
			return complete({success = false, message = "This engine build does not support game capture; update Dora SSR"}) -- 197
		end -- 197
		local visionDir = Path(req.workDir, ".agent", "vision") -- 199
		if not ensureDirPath(visionDir) then -- 199
			return complete({success = false, message = "failed to create the .agent/vision directory"}) -- 201
		end -- 201
		local reserveCapture = req.reserveCapture -- 205
		local function cancelled() -- 206
			local ____opt_23 = req.isCancelled -- 206
			return (____opt_23 and ____opt_23()) == true -- 206
		end -- 206
		local start = 0 -- 207
		local scope = false -- 208
		local leased = false -- 209
		local reservation -- 210
		local function closeCapture() -- 211
			if not scope then -- 211
				return -- 212
			end -- 212
			scope = false -- 213
			if taps ~= nil then -- 213
				local ____opt_25 = entry.setPreviewInputCleanup -- 213
				if ____opt_25 ~= nil then -- 213
					____opt_25() -- 214
				end -- 214
			end -- 214
			Director:endGameCapture() -- 215
		end -- 211
		local ____opt_27 = req.registerCleanup -- 211
		if ____opt_27 ~= nil then -- 211
			____opt_27(function() -- 217
				closeCapture() -- 218
				if leased then -- 218
					leased = false -- 220
					local message = releaseEntryLease(req.operationId, entry) -- 221
					if message ~= nil then -- 221
						error(message) -- 222
					end -- 222
				end -- 222
			end) -- 217
		end -- 217
		local files = {} -- 225
		local frames = {} -- 226
		local ____temp_29 -- 227
		if taps == nil then -- 227
			____temp_29 = nil -- 227
		else -- 227
			____temp_29 = {} -- 227
		end -- 227
		local events = ____temp_29 -- 227
		local currentTap -- 228
		local monitor -- 229
		local result = {success = false, message = "previewGame did not complete"} -- 230
		local function check() -- 231
			if cancelled() then -- 231
				error("previewGame cancelled") -- 232
			end -- 232
			if not ownsEntryLease(req.operationId, entry) then -- 232
				error("The preview entry was stopped or replaced before capture completed") -- 233
			end -- 233
			if App.runningTime - start > PREVIEW_GAME_TIMEOUT_SECONDS then -- 233
				error("previewGame timed out") -- 234
			end -- 234
			if monitor ~= nil then -- 234
				local ok, message = monitor() -- 236
				if not ok then -- 236
					error(message or "Game failed during preview") -- 237
				end -- 237
			end -- 237
		end -- 231
		do -- 231
			local function ____catch(e) -- 231
				if currentTap ~= nil then -- 231
					currentTap.reason = tostring(e) -- 354
				end -- 354
				result = { -- 355
					success = false, -- 355
					files = files, -- 355
					frames = frames, -- 355
					events = events, -- 355
					code = cancelled() and "PREVIEW_CANCELLED" or nil, -- 355
					message = tostring(e), -- 355
					visionBudget = reservation and reservation.budget -- 355
				} -- 355
			end -- 355
			local ____try, ____hasReturned = pcall(function() -- 355
				acquireEntryLease(req.operationId, entry, cancelled) -- 241
				leased = true -- 242
				reservation = reserveCapture and reserveCapture(#times) -- 243
				if reservation and not reservation.success then -- 243
					error(reservation.message or "Vision capture budget exhausted") -- 244
				end -- 244
				start = App.runningTime -- 245
				entry.allClear() -- 246
				scope = Director:beginGameCapture() -- 247
				if not scope then -- 247
					error("Game capture is unavailable or busy") -- 248
				end -- 248
				if taps ~= nil then -- 248
					local ____opt_32 = entry.setPreviewInputCleanup -- 248
					if ____opt_32 ~= nil then -- 248
						____opt_32(closeCapture) -- 250
					end -- 250
				end -- 250
				local objects = DoraObject.count -- 251
				local refs = DoraObject.luaRefCount -- 252
				recordEntryLeaseRun(req.operationId, entry) -- 253
				local previousHook, previousMask, previousCount = debug.gethook() -- 254
				do -- 254
					local ____try, ____error = pcall(function() -- 254
						debug.sethook( -- 256
							function() -- 256
								if cancelled() then -- 256
									error("previewGame cancelled during startup") -- 257
								end -- 257
								if App.elapsedTime >= Config.AGENT_LIMITS.executeCommandFrameTimeoutSeconds then -- 257
									error("previewGame startup exceeded the game frame time budget") -- 258
								end -- 258
								if App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS then -- 258
									error("previewGame startup exceeded the startup time budget") -- 259
								end -- 259
								if DoraObject.count - objects > Config.AGENT_LIMITS.executeCommandMaxObjectGrowth or DoraObject.luaRefCount - refs > Config.AGENT_LIMITS.executeCommandMaxLuaRefGrowth then -- 259
									error("previewGame startup exceeded the game object budget") -- 260
								end -- 260
							end, -- 256
							"", -- 261
							Config.AGENT_LIMITS.executeCommandHookInstructionCount -- 261
						) -- 261
						local ok, message = entry.enterEntryAsync({ -- 262
							entryName = Path:getName(full), -- 263
							fileName = Path:replaceExt(full, ""), -- 264
							workDir = req.workDir, -- 265
							projectRoot = req.workDir, -- 266
							runKind = "agent_test" -- 267
						}) -- 267
						if not ok then -- 267
							error(message or "Game entry failed") -- 269
						end -- 269
					end) -- 269
					do -- 269
						if previousHook ~= nil and previousMask ~= nil and previousCount ~= nil then -- 269
							debug.sethook(previousHook, previousMask, previousCount) -- 272
						else -- 272
							debug.sethook() -- 274
						end -- 274
					end -- 274
					if not ____try then -- 274
						error(____error, 0) -- 274
					end -- 274
				end -- 274
				local transition = require("Script.Dev.RunTransition") -- 277
				local runId = entry.getCurrentEntryStatus().runId -- 281
				if runId == nil then -- 281
					error("previewGame entry has no run identity") -- 282
				end -- 282
				local ready, startupError, checkRun = transition.waitForFrameAsync( -- 283
					entry, -- 283
					runId, -- 283
					findGodotProject(req.workDir, full) ~= nil, -- 284
					function() -- 284
						check() -- 285
						if App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS then -- 285
							error("previewGame startup exceeded the startup time budget") -- 286
						end -- 286
					end -- 284
				) -- 284
				if not ready then -- 284
					error(startupError or "Game did not produce its first frame") -- 288
				end -- 288
				monitor = checkRun -- 289
				local started = App.runningTime -- 290
				local nextTap = 0 -- 291
				local function waitUntil(time) -- 292
					while App.runningTime - started < time do -- 292
						check() -- 294
						sleep() -- 295
					end -- 295
					check() -- 297
				end -- 292
				for ____, time in ipairs(times) do -- 299
					while taps ~= nil and events ~= nil and nextTap < #taps and taps[nextTap + 1].at <= time do -- 299
						local ____taps_35 = taps -- 301
						local ____nextTap_34 = nextTap -- 301
						nextTap = ____nextTap_34 + 1 -- 301
						local tap = ____taps_35[____nextTap_34 + 1] -- 301
						currentTap = __TS__ObjectAssign({}, tap, {index = nextTap, status = "failed"}) -- 302
						events[#events + 1] = currentTap -- 303
						waitUntil(tap.at) -- 304
						local pressedAt = App.runningTime - started -- 305
						if not Director:beginGameCaptureTouch(Vec2(tap.x, tap.y)) then -- 305
							error("Preview touch press could not be dispatched") -- 306
						end -- 306
						currentTap.pressedAt = pressedAt -- 307
						sleep() -- 308
						check() -- 309
						local releasedAt = App.runningTime - started -- 310
						if not Director:endGameCaptureTouch(false) then -- 310
							error("Preview touch release could not be dispatched") -- 311
						end -- 311
						currentTap.releasedAt = releasedAt -- 312
						currentTap.status = "dispatched" -- 313
						currentTap = nil -- 314
						sleep() -- 316
					end -- 316
					waitUntil(time) -- 318
					local assetId = createOperationId() -- 319
					local absPath = Path(visionDir, assetId .. ".png") -- 320
					local done = false -- 321
					local saved = false -- 322
					local capturedAt = 0 -- 323
					local bufferWidth = 0 -- 324
					local bufferHeight = 0 -- 325
					if not Director:captureGameAsync( -- 325
						absPath, -- 326
						function(success, frameTime, sourceSize) -- 326
							saved = success -- 327
							capturedAt = frameTime -- 328
							bufferWidth = sourceSize.width -- 329
							bufferHeight = sourceSize.height -- 330
							done = true -- 331
						end -- 326
					) then -- 326
						error("Capture request was rejected") -- 332
					end -- 332
					while not done do -- 332
						check() -- 334
						sleep() -- 335
					end -- 335
					check() -- 337
					if not saved then -- 337
						error("Game capture could not be saved") -- 338
					end -- 338
					local size = Content:getAttr(absPath) -- 339
					local ____temp_36 -- 340
					if size == nil then -- 340
						____temp_36 = nil -- 340
					else -- 340
						____temp_36 = readBinaryResourceMetadata(absPath, size).metadata -- 340
					end -- 340
					local metadata = ____temp_36 -- 340
					if (metadata and metadata.format) ~= "png" or metadata.width == nil or metadata.height == nil then -- 340
						error("Game capture PNG dimensions could not be read") -- 342
					end -- 342
					local relative = ((____exports.COMMAND_VISION_DIR .. "/") .. assetId) .. ".png" -- 344
					files[#files + 1] = relative -- 345
					frames[#frames + 1] = { -- 346
						path = relative, -- 346
						width = metadata.width, -- 346
						height = metadata.height, -- 346
						bufferWidth = bufferWidth, -- 346
						bufferHeight = bufferHeight, -- 346
						elapsedSeconds = capturedAt - started -- 346
					} -- 346
				end -- 346
				____exports.pruneVisionCaptures(visionDir) -- 348
				local cleanupError = releaseEntryLease(req.operationId, entry) -- 349
				leased = false -- 350
				if cleanupError then -- 350
					error(cleanupError) -- 351
				end -- 351
				result = { -- 352
					success = true, -- 352
					files = files, -- 352
					frames = frames, -- 352
					events = events, -- 352
					visionBudget = reservation and reservation.budget -- 352
				} -- 352
			end) -- 352
			if not ____try then -- 352
				____catch(____hasReturned) -- 352
			end -- 352
			do -- 352
				closeCapture() -- 357
				if leased then -- 357
					local cleanupError = releaseEntryLease(req.operationId, entry) -- 359
					if cleanupError ~= nil then -- 359
						result = __TS__ObjectAssign({}, result, {success = false, files = files, frames = frames, message = result.success and cleanupError or ((result.message or "previewGame failed") .. "; ") .. cleanupError}) -- 361
					end -- 361
				end -- 361
			end -- 361
		end -- 361
		local ____opt_43 = req.registerCleanup -- 361
		if ____opt_43 ~= nil then -- 361
			____opt_43(nil) -- 366
		end -- 366
		return complete(result) -- 367
	end -- 115
end -- 105
return ____exports -- 105