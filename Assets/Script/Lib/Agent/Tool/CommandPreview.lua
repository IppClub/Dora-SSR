-- [ts]: CommandPreview.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite -- 1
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
____exports.COMMAND_VISION_DIR = ".agent/vision" -- 30
local PREVIEW_ENTRY_EXTENSIONS = { -- 32
	"", -- 32
	"lua", -- 32
	"ts", -- 32
	"tsx", -- 32
	"yue", -- 32
	"tl", -- 32
	"xml" -- 32
} -- 32
--- Captures kept per project; oldest files roll out first.
____exports.COMMAND_VISION_MAX_FILES = 60 -- 41
--- Keep only the newest COMMAND_VISION_MAX_FILES capture files. Only files
-- named like <timestamp>-<random>.png (this feature's own output) are ever
-- removed; user-placed images in the same directory are untouched. Delete
-- failures are ignored: pruning must never break a capture.
function ____exports.pruneVisionCaptures(dir, keep) -- 49
	if keep == nil then -- 49
		keep = ____exports.COMMAND_VISION_MAX_FILES -- 49
	end -- 49
	if not Content:exist(dir) then -- 49
		return -- 50
	end -- 50
	local names = {} -- 51
	for ____, file in ipairs(Content:getFiles(dir)) do -- 52
		if (string.match(file, "^%d+%-%d+%.png$")) ~= nil then -- 52
			names[#names + 1] = file -- 53
		end -- 53
	end -- 53
	if #names <= keep then -- 53
		return -- 55
	end -- 55
	__TS__ArraySort( -- 57
		names, -- 57
		function(____, a, b) return a < b and 1 or (a > b and -1 or 0) end -- 57
	) -- 57
	do -- 57
		local i = keep -- 58
		while i < #names do -- 58
			Content:remove(Path(dir, names[i + 1])) -- 59
			i = i + 1 -- 58
		end -- 58
	end -- 58
end -- 49
--- The previewGame function injected into execute_command's Lua sandbox.
-- It owns the game exclusively, captures 1-3 frames at the requested
-- seconds after runtime readiness, saves them under .agent/vision in the project
-- and returns the project-relative paths. Runs synchronously on the
-- command coroutine; frame callbacks are awaited with sleep() polling.
function ____exports.createPreviewGameInjection(req, entry) -- 70
	return function(opts) -- 79
		local o = type(opts) == "table" and opts or ({}) -- 80
		local file = type(o.entry) == "string" and __TS__StringTrim(o.entry) ~= "" and __TS__StringTrim(o.entry) or "init.lua" -- 81
		local function complete(result) -- 82
			local encoded = safeJsonEncode(result) -- 83
			if encoded then -- 83
				req.print(encoded) -- 84
			end -- 84
			local ____opt_0 = req.onResult -- 84
			if ____opt_0 ~= nil then -- 84
				____opt_0(result) -- 85
			end -- 85
			return result -- 86
		end -- 82
		local requestedTimes = o.captureAtSeconds -- 88
		if requestedTimes ~= nil and not __TS__ArrayIsArray(requestedTimes) then -- 88
			return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 90
		end -- 90
		local rawTimes = requestedTimes or ({0.5}) -- 92
		local times = {} -- 93
		for ____, value in ipairs(rawTimes) do -- 94
			if type(value) ~= "number" or not __TS__NumberIsFinite(value) then -- 94
				return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 96
			end -- 96
			times[#times + 1] = value -- 98
		end -- 98
		local sourceExt = string.lower(Path:getExt(file)) -- 100
		if not isValidWorkspacePath(file) or __TS__ArrayIndexOf(PREVIEW_ENTRY_EXTENSIONS, sourceExt) < 0 then -- 100
			return complete({success = false, message = "previewGame entry must be a built project-relative Lua, TypeScript, YueScript, Teal, or XML entry"}) -- 102
		end -- 102
		if #times < 1 or #times > 3 or __TS__ArraySome( -- 102
			times, -- 104
			function(____, t, i) return t < 0 or t > 10 or i > 0 and t <= times[i] end -- 104
		) then -- 104
			return complete({success = false, message = "captureAtSeconds needs 1-3 increasing times between 0 and 10"}) -- 105
		end -- 105
		local full = Path:replaceExt( -- 107
			Path(req.workDir, file), -- 107
			"lua" -- 107
		) -- 107
		if not Content:exist(full) then -- 107
			return complete({success = false, message = "Build the entry before previewGame; generated Lua was not found at " .. full}) -- 109
		end -- 109
		if type(_studio_agent_tool_begin) == "function" then -- 109
			local reserveCapture = req.reserveCapture -- 112
			local reservation = reserveCapture and reserveCapture(#times) or nil -- 113
			if reservation and not reservation.success then -- 113
				return complete({success = false, message = reservation.message or "Vision capture budget exhausted", visionBudget = reservation.budget}) -- 114
			end -- 114
			local requestId -- 115
			local active = false -- 115
			local function cancel() -- 116
				if active and requestId then -- 116
					active = false -- 116
					if _studio_agent_tool_cancel ~= nil then -- 116
						_studio_agent_tool_cancel(requestId) -- 116
					end -- 116
				end -- 116
			end -- 116
			local ____opt_4 = req.registerCleanup -- 116
			if ____opt_4 ~= nil then -- 116
				____opt_4(cancel) -- 117
			end -- 117
			local result = {success = false, message = "Studio Agent Player preview did not complete", visionBudget = reservation and reservation.budget} -- 118
			do -- 118
				local function ____catch(____error) -- 118
					cancel() -- 141
					result = { -- 141
						success = false, -- 141
						message = tostring(____error), -- 141
						visionBudget = reservation and reservation.budget -- 141
					} -- 141
				end -- 141
				local ____try, ____hasReturned = pcall(function() -- 141
					local options = safeJsonEncode({entry = file, captureAtSeconds = times}) -- 120
					if not options then -- 120
						error("failed to encode Studio Agent preview options") -- 121
					end -- 121
					requestId = _studio_agent_tool_begin("preview-game", full, options, req.workDir) -- 122
					active = true -- 123
					local deadline = App.runningTime + PREVIEW_GAME_TIMEOUT_SECONDS -- 124
					local answer -- 125
					while not answer do -- 125
						local ____opt_8 = req.isCancelled -- 125
						if (____opt_8 and ____opt_8()) == true then -- 125
							error("previewGame cancelled") -- 127
						end -- 127
						if App.runningTime >= deadline then -- 127
							error("previewGame timed out") -- 128
						end -- 128
						answer = _studio_agent_tool_poll and _studio_agent_tool_poll(requestId) -- 129
						if not answer then -- 129
							sleep() -- 130
						end -- 130
					end -- 130
					active = false -- 132
					if not answer.success then -- 132
						error(answer.message or "Studio Agent Player preview failed") -- 133
					end -- 133
					local decoded = safeJsonDecode(answer.resultJSON or "") -- 134
					local value = decoded -- 135
					if not value or value.success ~= true or not __TS__ArrayIsArray(value.files) or not __TS__ArrayIsArray(value.frames) or #value.files ~= #times or #value.frames ~= #times or __TS__ArraySome( -- 135
						value.files, -- 138
						function(____, path) return type(path) ~= "string" or not __TS__StringStartsWith(path, ____exports.COMMAND_VISION_DIR .. "/") end -- 138
					) then -- 138
						error("Invalid Studio Agent Player preview result") -- 138
					end -- 138
					result = {success = true, files = value.files, frames = value.frames, visionBudget = reservation and reservation.budget} -- 139
					____exports.pruneVisionCaptures(Path(req.workDir, ".agent", "vision")) -- 140
				end) -- 140
				if not ____try then -- 140
					____catch(____hasReturned) -- 140
				end -- 140
				do -- 140
					local ____opt_16 = req.registerCleanup -- 140
					if ____opt_16 ~= nil then -- 140
						____opt_16(nil) -- 142
					end -- 142
				end -- 142
			end -- 142
			return complete(result) -- 143
		end -- 143
		if Director.beginGameCapture == nil or Director.captureGameAsync == nil or Director.endGameCapture == nil then -- 143
			return complete({success = false, message = "This engine build does not support game capture; update Dora SSR"}) -- 146
		end -- 146
		local visionDir = Path(req.workDir, ".agent", "vision") -- 148
		if not ensureDirPath(visionDir) then -- 148
			return complete({success = false, message = "failed to create the .agent/vision directory"}) -- 150
		end -- 150
		local reserveCapture = req.reserveCapture -- 154
		local function cancelled() -- 155
			local ____opt_18 = req.isCancelled -- 155
			return (____opt_18 and ____opt_18()) == true -- 155
		end -- 155
		local start = 0 -- 156
		local scope = false -- 157
		local leased = false -- 158
		local reservation -- 159
		local ____opt_20 = req.registerCleanup -- 159
		if ____opt_20 ~= nil then -- 159
			____opt_20(function() -- 160
				if scope then -- 160
					scope = false -- 161
					Director:endGameCapture() -- 161
				end -- 161
				if leased then -- 161
					leased = false -- 163
					local message = releaseEntryLease(req.operationId, entry) -- 164
					if message ~= nil then -- 164
						error(message) -- 165
					end -- 165
				end -- 165
			end) -- 160
		end -- 160
		local files = {} -- 168
		local frames = {} -- 169
		local monitor -- 170
		local result = {success = false, message = "previewGame did not complete"} -- 171
		local function check() -- 172
			if cancelled() then -- 172
				error("previewGame cancelled") -- 173
			end -- 173
			if not ownsEntryLease(req.operationId, entry) then -- 173
				error("The preview entry was stopped or replaced before capture completed") -- 174
			end -- 174
			if App.runningTime - start > PREVIEW_GAME_TIMEOUT_SECONDS then -- 174
				error("previewGame timed out") -- 175
			end -- 175
			if monitor ~= nil then -- 175
				local ok, message = monitor() -- 177
				if not ok then -- 177
					error(message or "Game failed during preview") -- 178
				end -- 178
			end -- 178
		end -- 172
		do -- 172
			local function ____catch(e) -- 172
				result = { -- 271
					success = false, -- 271
					files = files, -- 271
					frames = frames, -- 271
					message = tostring(e), -- 271
					visionBudget = reservation and reservation.budget -- 271
				} -- 271
			end -- 271
			local ____try, ____hasReturned = pcall(function() -- 271
				acquireEntryLease(req.operationId, entry, cancelled) -- 182
				leased = true -- 183
				reservation = reserveCapture and reserveCapture(#times) -- 184
				if reservation and not reservation.success then -- 184
					error(reservation.message or "Vision capture budget exhausted") -- 185
				end -- 185
				start = App.runningTime -- 186
				entry.allClear() -- 187
				scope = Director:beginGameCapture() -- 188
				if not scope then -- 188
					error("Game capture is unavailable or busy") -- 189
				end -- 189
				local objects = DoraObject.count -- 190
				local refs = DoraObject.luaRefCount -- 191
				recordEntryLeaseRun(req.operationId, entry) -- 192
				local previousHook, previousMask, previousCount = debug.gethook() -- 193
				do -- 193
					local ____try, ____error = pcall(function() -- 193
						debug.sethook( -- 195
							function() -- 195
								if cancelled() then -- 195
									error("previewGame cancelled during startup") -- 196
								end -- 196
								if App.elapsedTime >= Config.AGENT_LIMITS.executeCommandFrameTimeoutSeconds then -- 196
									error("previewGame startup exceeded the game frame time budget") -- 197
								end -- 197
								if App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS then -- 197
									error("previewGame startup exceeded the startup time budget") -- 198
								end -- 198
								if DoraObject.count - objects > Config.AGENT_LIMITS.executeCommandMaxObjectGrowth or DoraObject.luaRefCount - refs > Config.AGENT_LIMITS.executeCommandMaxLuaRefGrowth then -- 198
									error("previewGame startup exceeded the game object budget") -- 199
								end -- 199
							end, -- 195
							"", -- 200
							Config.AGENT_LIMITS.executeCommandHookInstructionCount -- 200
						) -- 200
						local ok, message = entry.enterEntryAsync({ -- 201
							entryName = Path:getName(full), -- 202
							fileName = Path:replaceExt(full, ""), -- 203
							workDir = req.workDir, -- 204
							projectRoot = req.workDir, -- 205
							runKind = "agent_test" -- 206
						}) -- 206
						if not ok then -- 206
							error(message or "Game entry failed") -- 208
						end -- 208
					end) -- 208
					do -- 208
						if previousHook ~= nil and previousMask ~= nil and previousCount ~= nil then -- 208
							debug.sethook(previousHook, previousMask, previousCount) -- 211
						else -- 211
							debug.sethook() -- 213
						end -- 213
					end -- 213
					if not ____try then -- 213
						error(____error, 0) -- 213
					end -- 213
				end -- 213
				local transition = require("Script.Dev.RunTransition") -- 216
				local runId = entry.getCurrentEntryStatus().runId -- 220
				if runId == nil then -- 220
					error("previewGame entry has no run identity") -- 221
				end -- 221
				local ready, startupError, checkRun = transition.waitForFrameAsync( -- 222
					entry, -- 222
					runId, -- 222
					findGodotProject(req.workDir, full) ~= nil, -- 223
					function() -- 223
						check() -- 224
						if App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS then -- 224
							error("previewGame startup exceeded the startup time budget") -- 225
						end -- 225
					end -- 223
				) -- 223
				if not ready then -- 223
					error(startupError or "Game did not produce its first frame") -- 227
				end -- 227
				monitor = checkRun -- 228
				local started = App.runningTime -- 229
				for ____, time in ipairs(times) do -- 230
					while App.runningTime - started < time do -- 230
						check() -- 232
						sleep() -- 233
					end -- 233
					check() -- 235
					local assetId = createOperationId() -- 236
					local absPath = Path(visionDir, assetId .. ".png") -- 237
					local done = false -- 238
					local saved = false -- 239
					local capturedAt = 0 -- 240
					local bufferWidth = 0 -- 241
					local bufferHeight = 0 -- 242
					if not Director:captureGameAsync( -- 242
						absPath, -- 243
						function(success, frameTime, sourceSize) -- 243
							saved = success -- 244
							capturedAt = frameTime -- 245
							bufferWidth = sourceSize.width -- 246
							bufferHeight = sourceSize.height -- 247
							done = true -- 248
						end -- 243
					) then -- 243
						error("Capture request was rejected") -- 249
					end -- 249
					while not done do -- 249
						check() -- 251
						sleep() -- 252
					end -- 252
					check() -- 254
					if not saved then -- 254
						error("Game capture could not be saved") -- 255
					end -- 255
					local size = Content:getAttr(absPath) -- 256
					local ____temp_24 -- 257
					if size == nil then -- 257
						____temp_24 = nil -- 257
					else -- 257
						____temp_24 = readBinaryResourceMetadata(absPath, size).metadata -- 257
					end -- 257
					local metadata = ____temp_24 -- 257
					if (metadata and metadata.format) ~= "png" or metadata.width == nil or metadata.height == nil then -- 257
						error("Game capture PNG dimensions could not be read") -- 259
					end -- 259
					local relative = ((____exports.COMMAND_VISION_DIR .. "/") .. assetId) .. ".png" -- 261
					files[#files + 1] = relative -- 262
					frames[#frames + 1] = { -- 263
						path = relative, -- 263
						width = metadata.width, -- 263
						height = metadata.height, -- 263
						bufferWidth = bufferWidth, -- 263
						bufferHeight = bufferHeight, -- 263
						elapsedSeconds = capturedAt - started -- 263
					} -- 263
				end -- 263
				____exports.pruneVisionCaptures(visionDir) -- 265
				local cleanupError = releaseEntryLease(req.operationId, entry) -- 266
				leased = false -- 267
				if cleanupError then -- 267
					error(cleanupError) -- 268
				end -- 268
				result = {success = true, files = files, frames = frames, visionBudget = reservation and reservation.budget} -- 269
			end) -- 269
			if not ____try then -- 269
				____catch(____hasReturned) -- 269
			end -- 269
			do -- 269
				if scope then -- 269
					Director:endGameCapture() -- 273
				end -- 273
				if leased then -- 273
					local cleanupError = releaseEntryLease(req.operationId, entry) -- 275
					if cleanupError ~= nil then -- 275
						result = __TS__ObjectAssign({}, result, {success = false, files = files, frames = frames, message = result.success and cleanupError or ((result.message or "previewGame failed") .. "; ") .. cleanupError}) -- 277
					end -- 277
				end -- 277
			end -- 277
		end -- 277
		local ____opt_31 = req.registerCleanup -- 277
		if ____opt_31 ~= nil then -- 277
			____opt_31(nil) -- 282
		end -- 282
		return complete(result) -- 283
	end -- 79
end -- 70
return ____exports -- 70