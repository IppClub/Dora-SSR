-- [tsx]: Remix.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local ____exports = {} -- 1
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 1
local mobileLuaProjectTemplate = ____ProjectCreate.mobileLuaProjectTemplate -- 1
local mobileTypeScriptProjectTemplate = ____ProjectCreate.mobileTypeScriptProjectTemplate -- 1
local mobileTypeScriptProjectLuaTemplate = ____ProjectCreate.mobileTypeScriptProjectLuaTemplate -- 1
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 2
local ____ProjectPresentation = require("Dev.Mobile.ProjectPresentation") -- 3
local projectDisplayName = ____ProjectPresentation.projectDisplayName -- 3
local saveProjectDisplayName = ____ProjectPresentation.saveProjectDisplayName -- 3
local ____WorkspacePanel = require("Dev.Mobile.WorkspacePanel") -- 4
local startWorkspacePanel = ____WorkspacePanel.startWorkspacePanel -- 4
local ____Theme = require("Dev.Mobile.Theme") -- 5
local goTheme = ____Theme.goTheme -- 5
local ____Controls = require("Dev.Mobile.Controls") -- 6
local MobileButton = ____Controls.MobileButton -- 6
local ____Motion = require("Dev.Mobile.Motion") -- 7
local pressFeedback = ____Motion.pressFeedback -- 7
local ____Visual = require("Dev.Mobile.Visual") -- 8
local GoIcon = ____Visual.GoIcon -- 8
local ____DoraX = require("DoraX") -- 9
local React = ____DoraX.React -- 9
local reference = ____DoraX.reference -- 9
local toNode = ____DoraX.toNode -- 9
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 10
local attachGamepad = ____Gamepad.attachGamepad -- 10
local ____Dora = require("Dora") -- 11
local App = ____Dora.App -- 11
local Color = ____Dora.Color -- 11
local Content = ____Dora.Content -- 11
local DB = ____Dora.DB -- 11
local Director = ____Dora.Director -- 11
local Ease = ____Dora.Ease -- 11
local HttpServer = ____Dora.HttpServer -- 11
local Label = ____Dora.Label -- 11
local Move = ____Dora.Move -- 11
local Node = ____Dora.Node -- 11
local sleep = ____Dora.sleep -- 11
local thread = ____Dora.thread -- 11
local Vec2 = ____Dora.Vec2 -- 11
local AgentSession = require("Agent.Session") -- 12
local ____Utils = require("Agent.Utils") -- 13
local getActiveLLMConfig = ____Utils.getActiveLLMConfig -- 13
local getLLMConfig = ____Utils.getLLMConfig -- 13
local getLLMConfigSummaries = ____Utils.getLLMConfigSummaries -- 13
local safeJsonEncode = ____Utils.safeJsonEncode -- 13
local ____RemixModel = require("Dev.Mobile.RemixModel") -- 16
local buildQuestionnaireAnswers = ____RemixModel.buildQuestionnaireAnswers -- 17
local canLeaveRemix = ____RemixModel.canLeaveRemix -- 18
local isQuestionAnswered = ____RemixModel.isQuestionAnswered -- 19
local resolveRemixThinkingStatus = ____RemixModel.resolveRemixThinkingStatus -- 20
local resolveRemixWorkMode = ____RemixModel.resolveRemixWorkMode -- 21
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 24
local resolveFeedGesture = ____FeedModel.resolveFeedGesture -- 24
local ____RemixTranscript = require("Dev.Mobile.RemixTranscript") -- 25
local createRemixTranscript = ____RemixTranscript.createRemixTranscript -- 25
local remixDisplayRevision = ____RemixTranscript.remixDisplayRevision -- 25
local ____RemixHistory = require("Dev.Mobile.RemixHistory") -- 26
local REMIX_HISTORY_ROUNDS = ____RemixHistory.REMIX_HISTORY_ROUNDS -- 26
local ____TextInput = require("Dev.Mobile.TextInput") -- 27
local createTextInput = ____TextInput.createTextInput -- 27
local inputLength = ____TextInput.inputLength -- 27
local inputSlice = ____TextInput.inputSlice -- 27
local ____RemixVoice = require("Dev.Mobile.RemixVoice") -- 28
local createRemixVoice = ____RemixVoice.createRemixVoice -- 28
local remixVoiceKey = ____RemixVoice.remixVoiceKey -- 28
local ____LLMSetup = require("Dev.Mobile.LLMSetup") -- 29
local startMobileLLMManager = ____LLMSetup.startMobileLLMManager -- 29
local isMobileLLMOpen = ____LLMSetup.isMobileLLMOpen -- 29
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 30
local startPackagePanel = ____PackagePanel.startPackagePanel -- 30
local ____Visual = require("Dev.Mobile.Visual") -- 31
local RoundedStencil = ____Visual.RoundedStencil -- 31
local RoundedSurface = ____Visual.SceneSurface -- 31
local VerticalGradient = ____Visual.VerticalGradient -- 31
local ____Surface = require("Dev.Mobile.Surface") -- 32
local surfaceColor = ____Surface.surfaceColor -- 32
local ____Controls = require("Dev.Mobile.Controls") -- 33
local ChoiceButton = ____Controls.MobileChoiceButton -- 33
local mobileFontScale = goTheme.fontScale -- 23
local fontName = goTheme.font -- 85
local composerGap = 12 -- 88
local composerTop = 126 -- 89
local transcriptBottom = composerTop + composerGap -- 90
local thinkingPreviewLength = 56 -- 91
local function ellipsizeSingleLine(text, width, fontSize, keepTail, maxLength) -- 93
	if keepTail == nil then -- 93
		keepTail = false -- 93
	end -- 93
	if text == "" then -- 93
		return "" -- 94
	end -- 94
	local measure = Label(fontName, fontSize, true) -- 95
	if not measure then -- 95
		return text -- 96
	end -- 96
	measure.visible = false -- 97
	measure.textWidth = -1 -- 98
	local function fits(value) -- 99
		measure.text = value -- 100
		return measure.width <= width -- 101
	end -- 99
	local length = inputLength(text) -- 103
	local limit = math.min(length, maxLength or length) -- 104
	if length <= limit and fits(text) then -- 104
		measure:cleanup() -- 106
		return text -- 107
	end -- 107
	local function truncated(count) -- 109
		return keepTail and "…" .. inputSlice(text, length - count, length) or inputSlice(text, 0, count) .. "…" -- 109
	end -- 109
	local low = 0 -- 112
	local high = limit -- 113
	while low < high do -- 113
		local middle = math.floor((low + high + 1) / 2) -- 115
		if fits(truncated(middle)) then -- 115
			low = middle -- 116
		else -- 116
			high = middle - 1 -- 117
		end -- 117
	end -- 117
	local result = truncated(low) -- 119
	measure:cleanup() -- 120
	return result -- 121
end -- 93
local function paintThinkingFade(draw, width, background) -- 124
	draw:clear() -- 125
	local transparent = Color(background % 16777216) -- 127
	local opaque = Color(background) -- 128
	local edge = math.min(18, width / 4) -- 129
	draw:drawVertices({ -- 130
		{ -- 130
			Vec2(0, 1), -- 130
			opaque -- 130
		}, -- 130
		{ -- 130
			Vec2(edge, 1), -- 130
			transparent -- 130
		}, -- 130
		{ -- 131
			Vec2(edge, 19), -- 131
			transparent -- 131
		}, -- 131
		{ -- 131
			Vec2(0, 19), -- 131
			opaque -- 131
		} -- 131
	}) -- 131
	draw:drawVertices({ -- 132
		{ -- 132
			Vec2(width - edge, 1), -- 132
			transparent -- 132
		}, -- 132
		{ -- 132
			Vec2(width, 1), -- 132
			opaque -- 132
		}, -- 132
		{ -- 133
			Vec2(width, 19), -- 133
			opaque -- 133
		}, -- 133
		{ -- 133
			Vec2(width - edge, 19), -- 133
			transparent -- 133
		} -- 133
	}) -- 133
end -- 124
local function measureWrappedTextHeight(text, width, fontSize) -- 136
	local measure = Label(fontName, fontSize, true) -- 137
	if not measure then -- 137
		return fontSize -- 138
	end -- 138
	measure.visible = false -- 139
	measure.textWidth = width -- 140
	measure.alignment = "Left" -- 141
	measure.text = text -- 142
	local height = measure.height -- 143
	measure:cleanup() -- 144
	return height -- 145
end -- 136
local function ActionButton(props) -- 148
	return React.createElement( -- 161
		MobileButton, -- 161
		__TS__ObjectAssign({}, props, {fontSize = 13}) -- 161
	) -- 161
end -- 148
function ____exports.startMobileRemix(options) -- 164
	local confirmTitle, host, voice, send, getTranscriptActions, render -- 164
	local onBack = options.onBack -- 165
	local onPlay = options.onPlay -- 166
	local packagePanel -- 167
	local workspacePanel -- 168
	local workspaceState = { -- 169
		drafts = {}, -- 169
		bases = {}, -- 169
		failedBuilds = {}, -- 169
		manualTaskId = 0, -- 169
		agentTaskAtEdit = 0 -- 169
	} -- 169
	local services = options.services or ({ -- 170
		createSession = AgentSession.createSession, -- 171
		getSession = function(id) return AgentSession.getSession(id, {recentRounds = REMIX_HISTORY_ROUNDS, currentTaskStepsOnly = true}) end, -- 172
		setWorkMode = AgentSession.setWorkMode, -- 173
		sendPrompt = AgentSession.sendPrompt, -- 174
		respondQuestionnaire = AgentSession.respondQuestionnaire, -- 175
		stopSessionTask = AgentSession.stopSessionTask, -- 176
		continuePrompt = AgentSession.continuePrompt, -- 177
		getActiveLLMConfig = getActiveLLMConfig, -- 178
		getLLMConfig = getLLMConfig, -- 179
		getLLMConfigSummaries = getLLMConfigSummaries -- 180
	}) -- 180
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 182
	options.entry.title = projectDisplayName(options.entry.workDir, options.entry.title) -- 183
	local projectRoot = options.entry.workDir or "" -- 184
	local pendingProject = options.createProject ~= nil -- 185
	local draftWorkMode = "code" -- 186
	local created = pendingProject and ({success = false, message = ""}) or services.createSession(projectRoot, options.entry.title) -- 187
	local sessionId = created.success and created.session.id or 0 -- 188
	local detail = sessionId > 0 and services.getSession(sessionId) or ({success = false, message = created.success and "session unavailable" or created.message}) -- 189
	local draft = "" -- 191
	local voiceEnabled = false -- 192
	local voiceForeground = true -- 193
	local ____error = created.success and "" or created.message -- 194
	local backNoticeUntil = 0 -- 195
	local pollElapsed = 0 -- 196
	local stopRequested = false -- 197
	local selectedLLMConfigId = 0 -- 198
	local questionnaireId = 0 -- 199
	local questionIndex = 0 -- 200
	local questionScroll -- 201
	local questionScrollKey = "" -- 202
	local questionMaxOffset = 0 -- 203
	local llmConfigs = services.getLLMConfigSummaries() -- 204
	local taskLLMConfigId = 0 -- 205
	local needsLLMSetup = false -- 206
	local questionnaireSelections = {} -- 207
	local questionnaireTexts = {} -- 208
	local inputRef = reference() -- 209
	local focusRing = reference() -- 210
	local disposed = false -- 211
	local dismissedComposition = false -- 212
	local swipeBackPending = false -- 213
	local swipeDragging = false -- 214
	local swipeRevision = 0 -- 215
	local swipeLastMotion = 0 -- 216
	local projectChangeNotified = false -- 217
	local editingTitle = false -- 218
	local titleDraft = "" -- 219
	local titleError = "" -- 220
	local titleInputNode -- 221
	local titleInput = createTextInput({ -- 222
		fontSize = 15, -- 223
		fontName = goTheme.headingFont, -- 224
		singleLine = true, -- 225
		getText = function() return titleDraft end, -- 226
		setText = function(value) -- 227
			titleDraft = value -- 228
		end, -- 227
		getPlaceholder = function() return zh and "项目名称" or "Project name" end, -- 230
		isEnabled = function() return editingTitle and not disposed and host.visible and not isMobileLLMOpen() and HttpServer.wsConnectionCount == 0 end, -- 231
		onReturn = function() -- 232
			confirmTitle() -- 233
			return true -- 234
		end -- 232
	}) -- 232
	local function cancelTitle() -- 237
		titleInput.unmount() -- 238
		titleInputNode = nil -- 239
		editingTitle = false -- 240
		titleError = "" -- 241
		render() -- 242
	end -- 237
	confirmTitle = function() -- 244
		if not editingTitle or titleInput.isComposing() or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 244
			return -- 245
		end -- 245
		local title = (string.match(titleDraft, "^%s*(.-)%s*$")) or "" -- 246
		if title == "" then -- 246
			titleError = zh and "请输入项目名称" or "Enter a project name" -- 248
			render() -- 249
			return -- 250
		end -- 250
		if options.entry.workDir and not saveProjectDisplayName(options.entry.workDir, title) then -- 250
			titleError = zh and "保存失败，请重试" or "Could not save. Try again." -- 253
			render() -- 254
			return -- 255
		end -- 255
		options.entry.title = title -- 257
		local ____opt_0 = options.onProjectChanged -- 257
		if ____opt_0 ~= nil then -- 257
			____opt_0(options.entry) -- 258
		end -- 258
		cancelTitle() -- 259
	end -- 244
	local function currentQuestion() -- 261
		local ____detail_success_4 -- 261
		if detail.success then -- 261
			local ____opt_2 = detail.pendingQuestionnaire -- 261
			____detail_success_4 = ____opt_2 and ____opt_2.schema.questions[questionIndex + 1] -- 261
		else -- 261
			____detail_success_4 = nil -- 261
		end -- 261
		return ____detail_success_4 -- 261
	end -- 261
	local promptInput = createTextInput({ -- 262
		fontSize = math.floor(13 * mobileFontScale), -- 263
		getText = function() -- 264
			local question = currentQuestion() -- 265
			return question and (questionnaireTexts[question.id] or "") or draft -- 266
		end, -- 264
		setText = function(text) -- 268
			local question = currentQuestion() -- 269
			if question then -- 269
				questionnaireTexts[question.id] = text -- 270
			else -- 270
				draft = text -- 271
			end -- 271
		end, -- 268
		getPlaceholder = function() -- 273
			local question = currentQuestion() -- 274
			return question and question.placeholder or (question and (zh and "输入回答…" or "Type an answer…") or (zh and "描述想法或修改要求…" or "Describe an idea or change…")) -- 275
		end, -- 273
		isEnabled = function() return voice.phase() == "idle" and not editingTitle and not packagePanel and not workspacePanel and not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 end, -- 280
		onReturn = function(modified) -- 289
			if modified and not currentQuestion() then -- 289
				send() -- 291
				return true -- 292
			end -- 292
			return false -- 294
		end -- 289
	}) -- 289
	local blurInput = promptInput.blur -- 297
	local rememberedRows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 298
	local ____temp_7 -- 299
	if rememberedRows and #rememberedRows > 0 then -- 299
		____temp_7 = tonumber(rememberedRows[1][1]) -- 299
	else -- 299
		____temp_7 = nil -- 299
	end -- 299
	local rememberedId = ____temp_7 -- 299
	if rememberedId and __TS__ArraySome( -- 299
		llmConfigs, -- 300
		function(____, item) return item.id == rememberedId end -- 300
	) then -- 300
		selectedLLMConfigId = rememberedId -- 300
	elseif #llmConfigs > 0 then -- 300
		selectedLLMConfigId = llmConfigs[1].id -- 301
	else -- 301
		local activeConfig = services.getActiveLLMConfig() -- 303
		if activeConfig.success then -- 303
			selectedLLMConfigId = activeConfig.id -- 304
		else -- 304
			needsLLMSetup = true -- 305
		end -- 305
	end -- 305
	host = Node() -- 308
	host.tag = "mobile-remix" -- 309
	host.scaleX = App.devicePixelRatio -- 310
	host.scaleY = App.devicePixelRatio -- 311
	host:addTo(Director.systemUI) -- 312
	local transcript = createRemixTranscript() -- 313
	local displayRevision = "" -- 314
	local shellRevision = "" -- 315
	local updateHeaderStatus -- 316
	local inputLayout = "" -- 317
	local compactHeaderStatusActive = false -- 319
	local errorLabel -- 320
	local voiceMeter = reference() -- 321
	local displayedVoiceLevel = 0 -- 322
	local layoutTranscriptBottom = transcriptBottom -- 323
	local function getLayoutArea() -- 324
		return App.safeArea -- 324
	end -- 324
	local function getTranscriptBottom() -- 325
		return layoutTranscriptBottom + (errorLabel and errorLabel.height + composerGap or 0) -- 325
	end -- 325
	local function hasTranscriptContent() -- 326
		return detail.success and (#detail.messages > 0 or #detail.steps > 0) -- 326
	end -- 326
	local function getHeaderY(safe) -- 327
		return safe.y + safe.height - 64 -- 328
	end -- 327
	local function useCompactHeaderStatus(safe) -- 330
		return safe.width >= 760 and safe.height < 500 and hasTranscriptContent() -- 331
	end -- 330
	local function getTranscriptHeight(safe) -- 333
		return math.max( -- 334
			40, -- 334
			safe.height - 112 - getTranscriptBottom() -- 334
		) -- 334
	end -- 333
	local function getShellRevision() -- 335
		local ____detail_success_11 -- 336
		if detail.success then -- 336
			local ____safeJsonEncode_10 = safeJsonEncode -- 337
			local ____array_9 = __TS__SparseArrayNew( -- 337
				detail.session.status, -- 338
				detail.session.workMode, -- 339
				detail.hasActivePlan, -- 340
				detail.pendingQuestionnaire or false, -- 341
				detail.session.currentTaskStatus or "" -- 342
			) -- 342
			local ____detail_session_currentTaskFinalizing_8 = detail.session.currentTaskFinalizing -- 343
			if ____detail_session_currentTaskFinalizing_8 == nil then -- 343
				____detail_session_currentTaskFinalizing_8 = false -- 343
			end -- 343
			__TS__SparseArrayPush( -- 343
				____array_9, -- 343
				____detail_session_currentTaskFinalizing_8, -- 343
				stopRequested, -- 344
				hasTranscriptContent() -- 345
			) -- 345
			____detail_success_11 = (____safeJsonEncode_10({__TS__SparseArraySpread(____array_9)})) or "" -- 337
		else -- 337
			____detail_success_11 = detail.message -- 347
		end -- 347
		return ____detail_success_11 -- 336
	end -- 335
	local function updateTranscript() -- 348
		local safe = getLayoutArea() -- 349
		transcript:update( -- 350
			detail, -- 350
			math.max(60, safe.width - 44), -- 350
			getTranscriptHeight(safe), -- 350
			mobileFontScale, -- 350
			zh, -- 350
			getTranscriptActions() -- 350
		) -- 350
		displayRevision = remixDisplayRevision(detail) -- 351
	end -- 348
	local function hasActiveTask() -- 354
		return detail.success and (detail.session.status == "RUNNING" or detail.session.status == "WAITING_USER" or detail.session.currentTaskStatus == "RUNNING" or detail.session.currentTaskStatus == "WAITING_USER" or detail.session.currentTaskFinalizing == true or detail.pendingQuestionnaire ~= nil) -- 355
	end -- 354
	local function needsEntryBuild() -- 362
		return options.entry.needsBuild == true and (options.entry.workDir == nil or Director:findProjectEntry(options.entry.workDir) == nil) -- 363
	end -- 362
	local function hasPreview() -- 364
		local entry = options.entry.fileName -- 365
		if entry == nil or needsEntryBuild() or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 then -- 365
			return false -- 366
		end -- 366
		for ____, ext in ipairs({"ts", "lua"}) do -- 367
			local file = (entry .. ".") .. ext -- 368
			if Content:exist(file) then -- 368
				local ____opt_12 = Content:load(file) -- 368
				local content = ____opt_12 and __TS__StringTrim(Content:load(file)) -- 370
				if content == __TS__StringTrim(mobileTypeScriptProjectTemplate) or content == __TS__StringTrim(mobileLuaProjectTemplate) or content == __TS__StringTrim(mobileTypeScriptProjectLuaTemplate) then -- 370
					return false -- 376
				end -- 376
			end -- 376
		end -- 376
		return true -- 379
	end -- 364
	local function notifyProjectChanged() -- 381
		if projectChangeNotified or not detail.success or not options.onProjectChanged then -- 381
			return -- 382
		end -- 382
		if not __TS__ArraySome( -- 382
			detail.steps, -- 383
			function(____, step) return step.files ~= nil and #step.files > 0 end -- 383
		) then -- 383
			return -- 383
		end -- 383
		projectChangeNotified = true -- 384
		options.onProjectChanged(options.entry) -- 385
	end -- 381
	local function refresh() -- 387
		if sessionId > 0 then -- 387
			detail = services.getSession(sessionId) -- 388
		end -- 388
		if detail.success and not hasActiveTask() then -- 388
			stopRequested = false -- 389
		end -- 389
		if detail.success and detail.pendingQuestionnaire and detail.pendingQuestionnaire.id ~= questionnaireId then -- 389
			questionnaireId = detail.pendingQuestionnaire.id -- 391
			questionIndex = 0 -- 392
		end -- 392
	end -- 387
	local function canSubmit() -- 395
		return sessionId == 0 or detail.success and canLeaveRemix(detail.session.status) and detail.session.currentTaskStatus ~= "RUNNING" and detail.session.currentTaskStatus ~= "WAITING_USER" and not detail.session.currentTaskFinalizing and not detail.pendingQuestionnaire -- 396
	end -- 395
	local function resolveLLMConfig() -- 403
		return selectedLLMConfigId > 0 and services.getLLMConfig(selectedLLMConfigId) or services.getActiveLLMConfig() -- 403
	end -- 403
	local function getVoiceKey() -- 404
		local selected = resolveLLMConfig() -- 405
		local ____selected_success_14 -- 406
		if selected.success then -- 406
			____selected_success_14 = remixVoiceKey(selected.config) -- 406
		else -- 406
			____selected_success_14 = nil -- 406
		end -- 406
		local preferred = ____selected_success_14 -- 406
		if preferred then -- 406
			return preferred -- 407
		end -- 407
		for ____, item in ipairs(llmConfigs) do -- 408
			do -- 408
				if selected.success and item.id == selected.id then -- 408
					goto __continue70 -- 409
				end -- 409
				local result = services.getLLMConfig(item.id) -- 410
				local ____result_success_15 -- 411
				if result.success then -- 411
					____result_success_15 = remixVoiceKey(result.config) -- 411
				else -- 411
					____result_success_15 = nil -- 411
				end -- 411
				local key = ____result_success_15 -- 411
				if key then -- 411
					return key -- 412
				end -- 412
			end -- 412
			::__continue70:: -- 412
		end -- 412
		return nil -- 414
	end -- 404
	voiceEnabled = getVoiceKey() ~= nil -- 416
	voice = createRemixVoice( -- 417
		function() -- 418
			if not disposed and host.parent and host.visible then -- 418
				render() -- 418
			end -- 418
		end, -- 418
		function(text) -- 419
			if disposed or not host.visible or not canSubmit() then -- 419
				return -- 420
			end -- 420
			local separator = draft ~= "" and (string.match(draft, "%s$")) == nil and " " or "" -- 421
			draft = inputSlice((draft .. separator) .. text, 0, 12000) -- 422
			promptInput.refresh() -- 423
		end, -- 419
		function(issue) -- 425
			if disposed or not host.visible then -- 425
				return -- 426
			end -- 426
			____error = issue == "silence" and (zh and "未检测到语音。" or "No speech detected.") or (issue == "capture" and (zh and "无法收音，请检查麦克风及其权限。" or "Could not capture audio. Check microphone access.") or (zh and "DeepSeek 转写失败，请检查密钥和网络。" or "DeepSeek transcription failed. Check the key and connection.")) -- 427
			render() -- 430
		end -- 425
	) -- 425
	local function startVoice() -- 433
		if not host.visible or HttpServer.wsConnectionCount > 0 or not canSubmit() or voice.phase() ~= "idle" then -- 433
			return -- 434
		end -- 434
		if dismissedComposition or promptInput.isComposing() then -- 434
			dismissedComposition = false -- 435
			blurInput() -- 435
			return -- 435
		end -- 435
		local key = getVoiceKey() -- 436
		if not key then -- 436
			voiceEnabled = false -- 437
			render() -- 437
			return -- 437
		end -- 437
		blurInput() -- 438
		____error = "" -- 439
		voice.start(key) -- 440
	end -- 433
	local function configureLLM() -- 442
		titleInput.blur() -- 443
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 443
			return -- 444
		end -- 444
		blurInput() -- 445
		startMobileLLMManager({ -- 446
			coveredNode = host, -- 447
			selectedId = selectedLLMConfigId, -- 448
			taskRunning = hasActiveTask(), -- 449
			runningId = taskLLMConfigId, -- 450
			onSelected = function(id) -- 451
				if disposed or not host.parent then -- 451
					return -- 452
				end -- 452
				llmConfigs = services.getLLMConfigSummaries() -- 453
				selectedLLMConfigId = id -- 454
				voiceEnabled = getVoiceKey() ~= nil -- 455
				needsLLMSetup = #llmConfigs == 0 -- 456
				____error = "" -- 457
				render() -- 458
			end, -- 451
			onClose = function() -- 460
				if not disposed and host.parent then -- 460
					render() -- 461
				end -- 461
			end -- 460
		}) -- 460
	end -- 442
	local function changeWorkMode(workMode) -- 465
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 465
			return -- 466
		end -- 466
		refresh() -- 467
		if sessionId == 0 then -- 467
			draftWorkMode = workMode -- 469
			render() -- 470
			return -- 471
		end -- 471
		if not canSubmit() or not detail.success then -- 471
			return -- 473
		end -- 473
		if resolveRemixWorkMode(detail.session) == workMode then -- 473
			return -- 474
		end -- 474
		local result = services.setWorkMode(sessionId, workMode) -- 475
		____error = result.success and "" or (result.message or (zh and "切换模式失败" or "Could not change mode")) -- 476
		refresh() -- 477
		render() -- 478
	end -- 465
	send = function() -- 480
		if editingTitle then -- 480
			return -- 481
		end -- 481
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 481
			return -- 482
		end -- 482
		refresh() -- 483
		if not canSubmit() or promptInput.isComposing() then -- 483
			return -- 484
		end -- 484
		local workMode = detail.success and resolveRemixWorkMode(detail.session) or draftWorkMode -- 485
		local text = (string.match(draft, "^%s*(.-)%s*$")) or "" -- 488
		if text == "" then -- 488
			return -- 489
		end -- 489
		local config = resolveLLMConfig() -- 490
		if not config.success then -- 490
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 492
			render() -- 493
			configureLLM() -- 494
			return -- 495
		end -- 495
		if pendingProject then -- 495
			local project = options.createProject() -- 498
			if not project.success then -- 498
				____error = project.error == "target-existed" and (zh and "已有同名项目，请修改顶部名称后重试" or "Name already exists. Edit the title and try again.") or (zh and "创建项目失败，请检查名称后重试" or "Could not create the project. Check the name and try again.") -- 500
				render() -- 503
				return -- 504
			end -- 504
			options.entry.id = project.entry.id -- 506
			options.entry.title = project.entry.title -- 507
			options.entry.workDir = project.entry.workDir -- 508
			options.entry.fileName = project.entry.fileName -- 509
			pendingProject = false -- 510
			local ____opt_16 = options.onProjectChanged -- 510
			if ____opt_16 ~= nil then -- 510
				____opt_16(options.entry) -- 511
			end -- 511
		end -- 511
		if sessionId == 0 then -- 511
			local session = services.createSession(options.entry.workDir or "", options.entry.title) -- 514
			if not session.success then -- 514
				____error = session.message -- 516
				render() -- 517
				return -- 518
			end -- 518
			sessionId = session.session.id -- 520
		end -- 520
		selectedLLMConfigId = config.id -- 522
		local result = services.sendPrompt( -- 523
			sessionId, -- 523
			text, -- 523
			nil, -- 523
			workMode, -- 523
			config.id, -- 523
			config.config -- 523
		) -- 523
		if not result.success then -- 523
			____error = result.message -- 524
		else -- 524
			taskLLMConfigId = config.id -- 526
			draft = "" -- 527
			____error = "" -- 528
		end -- 528
		refresh() -- 530
		render() -- 531
	end -- 480
	local function continueTask() -- 533
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 533
			return -- 534
		end -- 534
		refresh() -- 535
		if not detail.success or hasActiveTask() or detail.session.currentTaskStatus ~= "FAILED" and detail.session.currentTaskStatus ~= "STOPPED" or detail.session.currentTaskId == nil then -- 535
			return -- 542
		end -- 542
		local config = resolveLLMConfig() -- 543
		if not config.success then -- 543
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 545
			render() -- 546
			configureLLM() -- 547
			return -- 548
		end -- 548
		if not services.continuePrompt then -- 548
			____error = zh and "当前版本不支持继续会话" or "Continuing this session is unavailable" -- 551
			render() -- 552
			return -- 553
		end -- 553
		selectedLLMConfigId = config.id -- 555
		local result = services.continuePrompt(sessionId, nil, config.id) -- 556
		____error = result.success and "" or result.message -- 557
		if result.success then -- 557
			taskLLMConfigId = config.id -- 559
			stopRequested = false -- 560
		end -- 560
		refresh() -- 562
		render() -- 563
	end -- 533
	local function startDevelopment() -- 565
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 565
			return -- 566
		end -- 566
		refresh() -- 567
		if not detail.success or hasActiveTask() or detail.session.workMode ~= "plan" or not detail.hasActivePlan then -- 567
			return -- 568
		end -- 568
		local modeResult = services.setWorkMode(sessionId, "code") -- 569
		if not modeResult.success then -- 569
			____error = modeResult.message or (zh and "切换执行模式失败" or "Could not switch to Code mode") -- 571
			render() -- 572
			return -- 573
		end -- 573
		local config = resolveLLMConfig() -- 575
		if not config.success then -- 575
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 577
			refresh() -- 578
			render() -- 579
			configureLLM() -- 580
			return -- 581
		end -- 581
		selectedLLMConfigId = config.id -- 583
		local prompt = zh and "请读取 .agent/plan/PLAN.md 和 PROGRESS.md，从当前方案的下一未完成步骤开始开发，并持续更新进度文档。" or "Read .agent/plan/PLAN.md and PROGRESS.md, start from the next unfinished step in the current plan, and keep the progress document updated." -- 584
		local result = services.sendPrompt( -- 587
			sessionId, -- 587
			prompt, -- 587
			nil, -- 587
			"code", -- 587
			config.id, -- 587
			config.config -- 587
		) -- 587
		____error = result.success and "" or result.message -- 588
		if result.success then -- 588
			taskLLMConfigId = config.id -- 589
		end -- 589
		refresh() -- 590
		render() -- 591
	end -- 565
	getTranscriptActions = function() -- 593
		if not detail.success or not hasTranscriptContent() or hasActiveTask() or __TS__ArrayEvery( -- 593
			detail.messages, -- 594
			function(____, message) return message.role ~= "assistant" end -- 594
		) then -- 594
			return {} -- 595
		end -- 595
		local actions = {} -- 596
		if (detail.session.currentTaskStatus == "FAILED" or detail.session.currentTaskStatus == "STOPPED") and detail.session.currentTaskId ~= nil then -- 596
			actions[#actions + 1] = {id = "continue", text = zh and "继续" or "Continue", onTapped = continueTask} -- 601
		end -- 601
		if detail.session.kind == "main" and detail.session.workMode == "plan" and detail.hasActivePlan then -- 601
			actions[#actions + 1] = {id = "start-development", text = zh and "开始开发" or "Start development", primary = true, onTapped = startDevelopment} -- 603
		end -- 603
		return actions -- 604
	end -- 593
	local function stop() -- 606
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 606
			return -- 607
		end -- 607
		refresh() -- 608
		if not hasActiveTask() or not detail.success or detail.session.currentTaskFinalizing or stopRequested then -- 608
			return -- 610
		end -- 610
		local result = services.stopSessionTask(sessionId) -- 611
		if (result and result.success) == false then -- 611
			____error = result.message or (zh and "停止失败" or "Could not stop") -- 612
		else -- 612
			stopRequested = true -- 614
			____error = "" -- 615
		end -- 615
		refresh() -- 617
		render() -- 618
	end -- 606
	local function advanceQuestionnaire(skipCurrent) -- 620
		if skipCurrent == nil then -- 620
			skipCurrent = false -- 620
		end -- 620
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 620
			return -- 621
		end -- 621
		if not detail.success or not detail.pendingQuestionnaire then -- 621
			return -- 622
		end -- 622
		local pending = detail.pendingQuestionnaire -- 623
		local questions = pending.schema.questions -- 624
		local question = questions[questionIndex + 1] -- 625
		if question == nil then -- 625
			return -- 626
		end -- 626
		local selected = questionnaireSelections[question.id] or ({}) -- 627
		local text = __TS__StringTrim(questionnaireTexts[question.id] or "") -- 628
		if skipCurrent then -- 628
			if question.required then -- 628
				return -- 630
			end -- 630
			questionnaireSelections[question.id] = {} -- 631
			questionnaireTexts[question.id] = "" -- 632
		elseif not isQuestionAnswered(question, selected, text) then -- 632
			____error = zh and "请先完成当前必答问题" or "Answer the required question first" -- 634
			render() -- 635
			return -- 636
		end -- 636
		if questionIndex + 1 < #questions then -- 636
			questionIndex = questionIndex + 1 -- 639
			____error = "" -- 640
			render() -- 641
			return -- 642
		end -- 642
		local answers = buildQuestionnaireAnswers(questions, questionnaireSelections, questionnaireTexts) -- 644
		if selectedLLMConfigId <= 0 then -- 644
			____error = zh and "没有可用的模型配置" or "No model configuration is available" -- 646
			render() -- 647
			return -- 648
		end -- 648
		local result = services.respondQuestionnaire(sessionId, pending.id, answers, selectedLLMConfigId) -- 650
		if not result.success then -- 650
			____error = result.message -- 651
		else -- 651
			taskLLMConfigId = selectedLLMConfigId -- 653
			____error = "" -- 654
		end -- 654
		refresh() -- 656
		render() -- 657
	end -- 620
	local function goBack() -- 659
		if voice.phase() ~= "idle" then -- 659
			voice.cancel() -- 660
			return -- 660
		end -- 660
		if isMobileLLMOpen() then -- 660
			return -- 661
		end -- 661
		if editingTitle then -- 661
			cancelTitle() -- 663
			return -- 664
		end -- 664
		if packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 664
			return -- 666
		end -- 666
		if detail.success and not canLeaveRemix(detail.session.status) then -- 666
			____error = "" -- 668
			backNoticeUntil = App.runningTime + 3 -- 669
			render() -- 670
			return -- 671
		end -- 671
		blurInput() -- 673
		notifyProjectChanged() -- 674
		host.visible = false -- 675
		host:removeFromParent(true) -- 676
		onBack() -- 677
	end -- 659
	local function canExport() -- 680
		return not hasActiveTask() and hasPreview() -- 680
	end -- 680
	local function openWorkspace(panel) -- 681
		if voice.phase() ~= "idle" or disposed or workspacePanel or packagePanel or not host.visible or HttpServer.wsConnectionCount > 0 then -- 681
			return -- 682
		end -- 682
		blurInput() -- 683
		if editingTitle then -- 683
			cancelTitle() -- 684
		end -- 684
		workspacePanel = startWorkspacePanel({ -- 685
			state = workspaceState, -- 686
			panel = panel, -- 687
			entry = options.entry, -- 688
			getDetail = function() return detail end, -- 689
			isBusy = hasActiveTask, -- 690
			onModel = function() -- 691
				if not disposed and host.parent and host.visible then -- 691
					configureLLM() -- 692
				end -- 692
			end, -- 691
			canExport = canExport, -- 694
			onExport = function() -- 695
				if disposed or not host.parent or not host.visible or not canExport() then -- 695
					return -- 696
				end -- 696
				packagePanel = startPackagePanel({ -- 697
					mode = "share", -- 698
					entry = options.entry, -- 699
					onClosed = function() -- 700
						packagePanel = nil -- 701
					end -- 700
				}) -- 700
			end, -- 695
			onChanged = function(message) -- 705
				if disposed then -- 705
					return -- 706
				end -- 706
				____error = message or "" -- 707
				local ____opt_20 = options.onProjectChanged -- 707
				if ____opt_20 ~= nil then -- 707
					____opt_20(options.entry) -- 708
				end -- 708
				refresh() -- 709
				render() -- 710
			end, -- 705
			onClose = function() -- 712
				workspacePanel = nil -- 713
			end -- 712
		}) -- 712
	end -- 681
	render = function() -- 717
		local oldQuestionOffset = questionScroll and questionScroll.offset.y or 0 -- 718
		questionScroll = nil -- 719
		local visibleError = ____error ~= "" and ____error or (backNoticeUntil > App.runningTime and (zh and "Agent 工作中，请先停止再返回" or "Stop the Agent before going back") or (needsEntryBuild() and (zh and "请先编译项目入口，再试玩。" or "Build the project entry before playing.") or "")) -- 720
		errorLabel = nil -- 730
		voiceMeter = reference() -- 731
		swipeRevision = swipeRevision + 1 -- 733
		swipeDragging = false -- 734
		swipeBackPending = false -- 735
		local layout = (((tostring(App.safeArea.width) .. ":") .. tostring(App.safeArea.height)) .. ":") .. tostring(voice.phase() == "idle") -- 736
		local ____temp_24 -- 737
		if editingTitle and layout == inputLayout then -- 737
			____temp_24 = titleInputNode -- 737
		else -- 737
			____temp_24 = nil -- 737
		end -- 737
		local keptTitleInput = ____temp_24 -- 737
		local restoreTitleFocus = titleInput.isFocused() -- 738
		if keptTitleInput ~= nil then -- 738
			keptTitleInput:removeFromParent(false) -- 739
		end -- 739
		if not keptTitleInput then -- 739
			titleInput.unmount() -- 741
			titleInputNode = nil -- 742
		end -- 742
		local ____temp_29 = voice.phase() == "idle" and layout == inputLayout and not (detail.success and detail.pendingQuestionnaire) -- 746
		if ____temp_29 then -- 746
			local ____opt_27 = inputRef.current -- 746
			____temp_29 = (____opt_27 and ____opt_27.tag) == "remix-input" -- 746
		end -- 746
		local keptInput = ____temp_29 and inputRef.current or nil -- 745
		if keptInput ~= nil then -- 745
			keptInput:removeFromParent(false) -- 749
		end -- 749
		transcript.node:removeFromParent(false) -- 750
		local restoreInputFocus = promptInput.isFocused() -- 751
		if not keptInput then -- 751
			promptInput.unmount() -- 753
			inputRef = reference() -- 754
		end -- 754
		focusRing = reference() -- 756
		host:removeAllChildren() -- 757
		inputLayout = layout -- 758
		host.scaleX = App.devicePixelRatio -- 759
		host.scaleY = App.devicePixelRatio -- 760
		local ____App_visualSize_32 = App.visualSize -- 761
		local width = ____App_visualSize_32.width -- 761
		local height = ____App_visualSize_32.height -- 761
		local safe = getLayoutArea() -- 762
		local left = safe.x -- 763
		local bottom = safe.y -- 764
		local state = detail.success and detail.session or nil -- 766
		local workMode = state and resolveRemixWorkMode(state) or draftWorkMode -- 767
		local stopping = hasActiveTask() -- 768
		local layoutComposerBottom = 60 -- 769
		local layoutComposerHeight = 54 -- 770
		local toolbarBottom = bottom + 24 -- 771
		local layoutComposerTop = composerTop -- 772
		layoutTranscriptBottom = layoutComposerTop + 12 -- 773
		local contentWidth = safe.width - 32 -- 774
		local voicePhase = voice.phase() -- 775
		local voiceActive = voicePhase ~= "idle" -- 776
		local meterWidth = math.max(24, contentWidth - 152) -- 777
		local voiceLabel = voicePhase == "opening" and (zh and "正在打开麦克风…" or "Opening microphone…") or (voicePhase == "waiting" and (zh and "等待开口…" or "Waiting for speech…") or (voicePhase == "recording" and (zh and "正在收音…" or "Listening…") or (zh and "DeepSeek 正在转写…" or "Transcribing with DeepSeek…"))) -- 778
		local inputWidth = contentWidth - 24 -- 782
		local modeStartX = left + 26 -- 784
		local modeButtonWidth = safe.width < 360 and 36 or 46 -- 785
		local modelX = modeStartX + 2 * modeButtonWidth + 10 -- 786
		local actionsX = left + safe.width - (voiceEnabled and 100 or 60) -- 787
		local ____detail_success_33 -- 789
		if detail.success then -- 789
			____detail_success_33 = detail.pendingQuestionnaire -- 789
		else -- 789
			____detail_success_33 = nil -- 789
		end -- 789
		local questionnaire = ____detail_success_33 -- 789
		local question = questionnaire and questionnaire.schema.questions[questionIndex + 1] -- 790
		local questionPromptWidth = contentWidth - 32 -- 791
		local questionPromptHeight = question and measureWrappedTextHeight(question.prompt, questionPromptWidth, 16) or 0 -- 792
		local questionOptions = question and question.type ~= "text" and __TS__ArraySlice(question.options or ({}), 0, 8) or ({}) -- 793
		local questionAnswerHeight = #questionOptions > 0 and 40 + 43 * (#questionOptions - 1) or 92 -- 794
		local questionCardHeight = math.max(150, safe.height - 188) -- 795
		local questionBodyHeight = 36 + questionPromptHeight + 16 + questionAnswerHeight + 12 -- 796
		local questionAnswerTop = questionBodyHeight - 36 - questionPromptHeight - 16 -- 797
		local questionKey = (tostring(questionnaire and questionnaire.id or 0) .. ":") .. tostring(questionIndex) -- 798
		local questionOffset = questionKey == questionScrollKey and oldQuestionOffset or 0 -- 799
		questionScrollKey = questionKey -- 800
		local questionHasBack = questionIndex > 0 -- 801
		local questionCanSkip = question ~= nil and not question.required -- 802
		local questionActionGap = 8 -- 803
		local questionBackWidth = 76 -- 804
		local questionSkipWidth = 64 -- 805
		local questionSkipX = 16 + (questionHasBack and questionBackWidth + questionActionGap or 0) -- 806
		local questionSubmitX = questionSkipX + (questionCanSkip and questionSkipWidth + questionActionGap or 0) -- 807
		local headerY = getHeaderY(safe) -- 809
		local compactHeaderStatus = useCompactHeaderStatus(safe) -- 810
		compactHeaderStatusActive = compactHeaderStatus -- 811
		local modelMaxWidth = math.max( -- 813
			14, -- 813
			math.min(actionsX - modelX - 8, 180) -- 813
		) -- 813
		local headerBackX = left + 12 -- 815
		local headerTitleWidth = math.max(40, safe.width - 184) -- 816
		local headerStatus = reference() -- 817
		local thinkingText = reference() -- 818
		local thinkingFade = reference() -- 819
		local defaultStatus = questionnaire and (zh and "等待你的回答" or "Waiting for your answer") or (stopping and (zh and "Dora 正在创作…" or "Dora is working…") or (pendingProject and (zh and "新项目" or "New project") or (zh and "已保存到本地" or "Saved locally"))) -- 820
		local displayedThinking -- 827
		updateHeaderStatus = function() -- 828
			local label = headerStatus.current -- 829
			local line = thinkingText.current -- 830
			local fade = thinkingFade.current -- 831
			if not label or not line or not fade then -- 831
				return -- 832
			end -- 832
			local ____temp_38 -- 833
			if detail.success and detail.session.currentTaskStatus == "RUNNING" and not detail.pendingQuestionnaire then -- 833
				____temp_38 = resolveRemixThinkingStatus(detail.steps, detail.session.currentTaskId, true) -- 834
			else -- 834
				____temp_38 = nil -- 835
			end -- 835
			local preview = ____temp_38 -- 833
			if preview == displayedThinking then -- 833
				return -- 836
			end -- 836
			displayedThinking = preview -- 837
			label.text = preview == nil and defaultStatus or (zh and "正在思考" or "Thinking") -- 838
			local lineX = label.width + 8 -- 839
			line.visible = preview ~= nil and headerTitleWidth - lineX > 12 -- 840
			fade.visible = line.visible -- 841
			if preview ~= nil and line.visible then -- 841
				line.x = lineX -- 843
				line.text = ellipsizeSingleLine( -- 844
					preview, -- 844
					headerTitleWidth - lineX, -- 844
					10, -- 844
					true, -- 844
					thinkingPreviewLength -- 844
				) -- 844
				fade.x = lineX -- 845
				paintThinkingFade( -- 846
					fade, -- 846
					math.min(line.width, headerTitleWidth - lineX), -- 846
					surfaceColor(goTheme.background, goTheme.backgroundTop, (headerY + 10) / height) -- 847
				) -- 847
			end -- 847
		end -- 828
		local titleMeasure = Label(goTheme.headingFont, 15, true) -- 850
		titleMeasure.text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15) -- 851
		local headerEditX = left + 52 + math.min(headerTitleWidth, titleMeasure.width) + 2 -- 852
		titleMeasure:cleanup() -- 853
		local selectedConfig = __TS__ArrayFind( -- 854
			llmConfigs, -- 854
			function(____, item) return item.id == selectedLLMConfigId end -- 854
		) -- 854
		local switchPending = hasActiveTask() and taskLLMConfigId > 0 and taskLLMConfigId ~= selectedLLMConfigId -- 855
		local modelName = selectedConfig and selectedConfig.name or (zh and "配置 AI" or "Set up AI") -- 856
		local modelText = (switchPending and (zh and "下一轮·" or "Next·") or "") .. modelName -- 857
		local modelLabel = modelMaxWidth >= 40 and ellipsizeSingleLine(modelText, modelMaxWidth - 31, 12) or "" -- 858
		local modelMeasure = Label(fontName, 12, true) -- 859
		modelMeasure.text = modelLabel -- 860
		local modelButtonWidth = math.min( -- 861
			modelMaxWidth, -- 861
			math.max( -- 861
				36, -- 861
				math.ceil(modelMeasure.width) + 31 -- 861
			) -- 861
		) -- 861
		modelMeasure:cleanup() -- 862
		local swipeStart = Vec2.zero -- 864
		local swipeAxis = "none" -- 865
		local pageRef = reference() -- 866
		local hitsTranscriptButton -- 867
		hitsTranscriptButton = function(node, world) -- 867
			if not node.visible then -- 867
				return false -- 868
			end -- 868
			if node.tag == "remix-copy" or node.tag == "remix-latest" or node.tag == "remix-action-continue" or node.tag == "remix-action-start-development" then -- 868
				local p = node:convertToNodeSpace(world) -- 875
				if p.x >= 0 and p.y >= 0 and p.x <= node.width and p.y <= node.height then -- 875
					return true -- 876
				end -- 876
			end -- 876
			local hit = false -- 878
			node:eachChild(function(child) -- 879
				hit = hitsTranscriptButton(child, world) -- 880
				return hit -- 881
			end) -- 879
			return hit -- 883
		end -- 867
		local ____toNode_87 = toNode -- 885
		local ____React_createElement_86 = React.createElement -- 885
		local ____array_85 = __TS__SparseArrayNew( -- 885
			"node", -- 885
			{ -- 885
				tag = "remix-scene", -- 885
				x = -width / 2, -- 885
				y = -height / 2, -- 885
				width = width, -- 885
				height = height, -- 885
				anchorX = 0, -- 885
				anchorY = 0 -- 885
			}, -- 885
			React.createElement( -- 885
				"node", -- 885
				{ -- 885
					tag = "remix-focus-observer", -- 885
					order = 1000, -- 885
					width = width, -- 885
					height = height, -- 885
					anchorX = 0, -- 885
					anchorY = 0, -- 885
					touchEnabled = true, -- 885
					swallowTouches = false, -- 885
					swallowMouseWheel = false, -- 885
					onTapFilter = function(touch) -- 885
						touch.enabled = false -- 899
						if editingTitle or packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 899
							return -- 901
						end -- 901
						local input = inputRef.current -- 902
						local point = input and input:convertToNodeSpace(touch.worldLocation) -- 903
						local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 904
						dismissedComposition = not inside and promptInput.isComposing() -- 905
						if not inside then -- 905
							blurInput() -- 906
						end -- 906
						if not inside and not questionnaire and touch.first ~= false and touch.location.y >= bottom + layoutTranscriptBottom and touch.location.y < bottom + safe.height - 64 and not hitsTranscriptButton(transcript.node, touch.worldLocation) then -- 906
							touch.enabled = true -- 916
						end -- 916
					end, -- 898
					onTapBegan = function(touch) -- 898
						swipeStart = touch.location -- 920
						swipeAxis = "none" -- 921
						swipeDragging = false -- 922
						swipeLastMotion = App.runningTime -- 923
						local ____opt_43 = pageRef.current -- 923
						if ____opt_43 ~= nil then -- 923
							____opt_43:stopAllActions() -- 924
						end -- 924
					end, -- 919
					onTapMoved = function(touch) -- 919
						swipeLastMotion = App.runningTime -- 927
						local delta = touch.location:sub(swipeStart) -- 928
						if swipeAxis == "none" and math.max( -- 928
							math.abs(delta.x), -- 929
							math.abs(delta.y) -- 929
						) >= 12 then -- 929
							swipeAxis = math.abs(delta.x) > math.abs(delta.y) * 1.2 and "horizontal" or "vertical" -- 930
						end -- 930
						swipeDragging = swipeAxis == "horizontal" -- 932
						if pageRef.current and swipeDragging then -- 932
							pageRef.current.x = math.min(0, delta.x) * 0.18 -- 934
						end -- 934
					end, -- 926
					onTapEnded = function(touch) -- 926
						swipeLastMotion = App.runningTime -- 937
						local delta = touch.location:sub(swipeStart) -- 938
						swipeDragging = false -- 939
						if swipeBackPending then -- 939
							return -- 940
						end -- 940
						local requested = swipeAxis ~= "vertical" and resolveFeedGesture(delta.x, delta.y, safe.width, safe.height) == "play" -- 941
						local leaving = requested and (not detail.success or canLeaveRemix(detail.session.status)) -- 942
						local page = pageRef.current -- 943
						if not page or not requested and page.x == 0 then -- 943
							return -- 944
						end -- 944
						local duration = (leaving or App.reducedMotion) and 0 or 0.16 -- 945
						local revision = swipeRevision -- 946
						swipeBackPending = true -- 947
						if not leaving then -- 947
							page:perform(Move(duration, page.position, Vec2.zero, Ease.OutQuad)) -- 949
						end -- 949
						thread(function() -- 951
							sleep(duration) -- 952
							if disposed or revision ~= swipeRevision or not host.parent then -- 952
								return -- 953
							end -- 953
							swipeBackPending = false -- 954
							if requested and host.visible and HttpServer.wsConnectionCount == 0 then -- 954
								refresh() -- 956
								goBack() -- 957
							else -- 957
								page.position = Vec2.zero -- 958
							end -- 958
						end) -- 951
					end -- 936
				} -- 936
			), -- 936
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 936
		) -- 936
		local ____React_createElement_84 = React.createElement -- 936
		local ____array_83 = __TS__SparseArrayNew( -- 936
			"node", -- 936
			{tag = "remix-page", ref = pageRef}, -- 936
			React.createElement( -- 936
				"node", -- 936
				{ -- 936
					tag = "remix-back", -- 936
					x = headerBackX, -- 936
					y = headerY, -- 936
					width = 32, -- 936
					height = 44, -- 936
					anchorX = 0, -- 936
					anchorY = 0, -- 936
					touchEnabled = true, -- 936
					swallowTouches = true, -- 936
					onMount = pressFeedback, -- 936
					onTapped = goBack -- 936
				}, -- 936
				React.createElement(GoIcon, {name = "back", x = 4, y = 12, size = 20}) -- 936
			) -- 936
		) -- 936
		local ____temp_45 -- 979
		if not editingTitle then -- 979
			____temp_45 = React.createElement( -- 979
				"clip-node", -- 979
				{ -- 979
					x = left + 52, -- 979
					y = headerY, -- 979
					width = headerTitleWidth, -- 979
					height = 44, -- 979
					anchorX = 0, -- 979
					anchorY = 0, -- 979
					stencil = React.createElement( -- 979
						"draw-node", -- 979
						{x = headerTitleWidth / 2, y = 22}, -- 979
						React.createElement("rect-shape", {width = headerTitleWidth, height = 44, fillColor = 4294967295}) -- 979
					) -- 979
				}, -- 979
				React.createElement( -- 979
					"label", -- 979
					{ -- 979
						tag = "remix-title", -- 979
						x = 0, -- 979
						y = 29, -- 979
						anchorX = 0, -- 979
						fontName = goTheme.headingFont, -- 979
						fontSize = 15, -- 979
						text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15), -- 979
						color3 = goTheme.text, -- 979
						alignment = "Left" -- 979
					} -- 979
				), -- 979
				React.createElement("label", { -- 979
					tag = "remix-status-text", -- 979
					ref = headerStatus, -- 979
					x = 0, -- 979
					y = 10, -- 979
					anchorX = 0, -- 979
					fontName = fontName, -- 979
					fontSize = 10, -- 979
					text = defaultStatus, -- 979
					color3 = goTheme.muted, -- 979
					alignment = "Left" -- 979
				}), -- 979
				React.createElement("label", { -- 979
					ref = thinkingText, -- 979
					tag = "remix-thinking-preview", -- 979
					y = 10, -- 979
					anchorX = 0, -- 979
					visible = false, -- 979
					fontName = fontName, -- 979
					fontSize = 10, -- 979
					color3 = goTheme.muted -- 979
				}), -- 979
				React.createElement("draw-node", {ref = thinkingFade, tag = "remix-thinking-fade", order = 1, visible = false}) -- 979
			) -- 979
		else -- 979
			____temp_45 = nil -- 1020
		end -- 1020
		__TS__SparseArrayPush(____array_83, ____temp_45) -- 1020
		local ____temp_46 -- 1021
		if not editingTitle then -- 1021
			____temp_46 = React.createElement( -- 1021
				ActionButton, -- 1022
				{ -- 1022
					tag = "remix-play", -- 1022
					x = left + safe.width - 92, -- 1022
					y = headerY + 8, -- 1022
					width = 70, -- 1022
					height = 32, -- 1022
					text = "GO!", -- 1022
					primary = true, -- 1022
					disabled = voiceActive or stopping or not hasPreview(), -- 1022
					onTapped = function() -- 1022
						refresh() -- 1032
						if voice.phase() ~= "idle" or not host.visible or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 or workspacePanel or hasActiveTask() or HttpServer.wsConnectionCount > 0 or not hasPreview() then -- 1032
							return -- 1042
						end -- 1042
						blurInput() -- 1043
						notifyProjectChanged() -- 1044
						host.visible = false -- 1045
						onPlay(options.entry) -- 1046
					end -- 1031
				} -- 1031
			) -- 1031
		else -- 1031
			____temp_46 = nil -- 1049
		end -- 1049
		__TS__SparseArrayPush(____array_83, ____temp_46) -- 1049
		local ____temp_51 -- 1050
		if not editingTitle then -- 1050
			____temp_51 = React.createElement( -- 1050
				"node", -- 1050
				{ -- 1050
					tag = "remix-title-edit", -- 1050
					x = headerEditX, -- 1050
					y = headerY + 11, -- 1050
					width = 32, -- 1050
					height = 36, -- 1050
					anchorX = 0, -- 1050
					anchorY = 0, -- 1050
					touchEnabled = true, -- 1050
					swallowTouches = true, -- 1050
					onMount = pressFeedback, -- 1050
					onTapped = function() -- 1050
						if voice.phase() ~= "idle" or not host.visible or workspacePanel or packagePanel or isMobileLLMOpen() or HttpServer.wsConnectionCount > 0 then -- 1050
							return -- 1063
						end -- 1063
						blurInput() -- 1064
						titleDraft = options.entry.title -- 1065
						titleError = "" -- 1066
						editingTitle = true -- 1067
						render() -- 1068
						titleInput.deferFocus() -- 1069
					end -- 1062
				}, -- 1062
				React.createElement(GoIcon, {name = "edit", x = 8, y = 10, size = 16}) -- 1062
			) -- 1062
		else -- 1062
			local ____React_createElement_50 = React.createElement -- 1062
			local ____temp_47 -- 1076
			if not keptTitleInput then -- 1076
				____temp_47 = React.createElement( -- 1076
					"node", -- 1076
					{ -- 1076
						tag = "remix-title-input", -- 1076
						x = left + 52, -- 1076
						y = headerY + 7, -- 1076
						width = safe.width - 152, -- 1076
						height = 36, -- 1076
						anchorX = 0, -- 1076
						anchorY = 0, -- 1076
						onMount = function(node) -- 1076
							titleInputNode = node -- 1086
							titleInput.mount(node) -- 1087
						end -- 1085
					} -- 1085
				) -- 1085
			else -- 1085
				____temp_47 = nil -- 1090
			end -- 1090
			local ____TS__ArrayMap_result_49 = __TS__ArrayMap( -- 1091
				{false, true}, -- 1091
				function(____, confirm) return React.createElement( -- 1091
					"node", -- 1091
					{ -- 1091
						tag = confirm and "remix-title-confirm" or "remix-title-cancel", -- 1091
						x = left + safe.width - (confirm and 50 or 90), -- 1091
						y = headerY + 7, -- 1091
						width = 36, -- 1091
						height = 36, -- 1091
						anchorX = 0, -- 1091
						anchorY = 0, -- 1091
						touchEnabled = true, -- 1091
						swallowTouches = true, -- 1091
						onMount = pressFeedback, -- 1091
						onTapped = confirm and confirmTitle or cancelTitle -- 1091
					}, -- 1091
					React.createElement(RoundedSurface, {width = 36, height = 36, radius = 10, fillColor = confirm and goTheme.brand or goTheme.panelRaised}), -- 1091
					React.createElement(GoIcon, { -- 1091
						name = confirm and "check" or "close", -- 1091
						color = confirm and goTheme.onAccent or goTheme.buttonText, -- 1091
						x = 9, -- 1091
						y = 9, -- 1091
						size = 18 -- 1091
					}) -- 1091
				) end -- 1091
			) -- 1091
			local ____temp_48 -- 1109
			if titleError ~= "" then -- 1109
				____temp_48 = React.createElement("label", { -- 1109
					x = left + 52, -- 1109
					y = headerY, -- 1109
					anchorX = 0, -- 1109
					fontName = fontName, -- 1109
					fontSize = 10, -- 1109
					text = titleError, -- 1109
					color3 = goTheme.danger -- 1109
				}) -- 1109
			else -- 1109
				____temp_48 = nil -- 1111
			end -- 1111
			____temp_51 = ____React_createElement_50( -- 1074
				"node", -- 1074
				nil, -- 1074
				____temp_47, -- 1074
				____TS__ArrayMap_result_49, -- 1091
				____temp_48 -- 1091
			) -- 1091
		end -- 1091
		__TS__SparseArrayPush( -- 1091
			____array_83, -- 1091
			____temp_51, -- 1091
			React.createElement(RoundedSurface, { -- 1091
				x = left + 22, -- 1091
				y = headerY - 36, -- 1091
				width = safe.width - 44, -- 1091
				height = 0.6, -- 1091
				radius = 0, -- 1091
				fillColor = goTheme.border -- 1091
			}), -- 1091
			React.createElement( -- 1091
				"node", -- 1091
				{y = headerY - 34}, -- 1091
				__TS__ArrayMap( -- 1116
					{"files", "changes", "logs", "settings"}, -- 1116
					function(____, name, i) return React.createElement( -- 1116
						"node", -- 1116
						{ -- 1116
							tag = "remix-tool-" .. name, -- 1116
							x = left + 22 + i * 68, -- 1116
							width = 62, -- 1116
							height = 30, -- 1116
							anchorX = 0, -- 1116
							anchorY = 0, -- 1116
							touchEnabled = true, -- 1116
							swallowTouches = true, -- 1116
							onMount = pressFeedback, -- 1116
							onTapped = function() return openWorkspace(name) end -- 1116
						}, -- 1116
						React.createElement(GoIcon, {name = name, x = 4, y = 7.5, size = 15}), -- 1116
						React.createElement("label", { -- 1116
							x = 24, -- 1116
							y = 15, -- 1116
							anchorX = 0, -- 1116
							fontName = fontName, -- 1116
							fontSize = 11, -- 1116
							text = zh and ({"文件", "修改", "日志", "设置"})[i + 1] or ({"Files", "Changes", "Logs", "Settings"})[i + 1], -- 1116
							color3 = goTheme.muted, -- 1116
							alignment = "Left" -- 1116
						}) -- 1116
					) end -- 1116
				) -- 1116
			) -- 1116
		) -- 1116
		local ____temp_52 -- 1143
		if not hasTranscriptContent() and not questionnaire then -- 1143
			____temp_52 = React.createElement( -- 1143
				"node", -- 1143
				{tag = "remix-welcome", x = left + safe.width / 2, y = bottom + layoutTranscriptBottom + (safe.height - 112 - layoutTranscriptBottom) / 2}, -- 1143
				React.createElement( -- 1143
					"clip-node", -- 1143
					{ -- 1143
						x = -29, -- 1143
						y = 7, -- 1143
						width = 58, -- 1143
						height = 58, -- 1143
						anchorX = 0, -- 1143
						anchorY = 0, -- 1143
						stencil = React.createElement(RoundedStencil, {width = 58, height = 58, radius = 14}) -- 1143
					}, -- 1143
					React.createElement("sprite", { -- 1143
						file = "Image/GoUI/mascot.png", -- 1143
						x = 29, -- 1143
						y = 29, -- 1143
						scaleX = 58 / 128, -- 1143
						scaleY = 58 / 128 -- 1143
					}) -- 1143
				), -- 1143
				React.createElement("label", { -- 1143
					x = 0, -- 1143
					y = -12, -- 1143
					fontName = fontName, -- 1143
					fontSize = 21, -- 1143
					text = zh and "从一个想法开始" or "Start with an idea", -- 1143
					color3 = goTheme.text -- 1143
				}), -- 1143
				React.createElement("label", { -- 1143
					x = 0, -- 1143
					y = -47, -- 1143
					fontName = fontName, -- 1143
					fontSize = 13, -- 1143
					text = zh and "你想做一款什么样的游戏？" or "What would you like to create?", -- 1143
					color3 = goTheme.muted -- 1143
				}) -- 1143
			) -- 1143
		else -- 1143
			____temp_52 = nil -- 1177
		end -- 1177
		__TS__SparseArrayPush(____array_83, ____temp_52) -- 1177
		local ____temp_61 -- 1178
		if questionnaire and question then -- 1178
			local ____React_createElement_60 = React.createElement -- 1178
			local ____array_59 = __TS__SparseArrayNew( -- 1178
				"node", -- 1178
				{ -- 1178
					tag = "remix-questionnaire", -- 1178
					x = left + 16, -- 1178
					y = bottom + 72, -- 1178
					width = contentWidth, -- 1178
					height = questionCardHeight, -- 1178
					anchorX = 0, -- 1178
					anchorY = 0 -- 1178
				}, -- 1178
				React.createElement(RoundedSurface, { -- 1178
					width = contentWidth, -- 1178
					height = questionCardHeight, -- 1178
					radius = 20, -- 1178
					topColor = goTheme.panel, -- 1178
					bottomColor = goTheme.panel, -- 1178
					borderWidth = goTheme.borderWidth, -- 1178
					borderColor = goTheme.border, -- 1178
					shadow = true -- 1178
				}), -- 1178
				React.createElement( -- 1178
					"custom-node", -- 1178
					{onCreate = function() -- 1178
						local viewportHeight = questionCardHeight - 72 -- 1200
						local scroll = ScrollArea({ -- 1201
							width = contentWidth - 32, -- 1202
							height = viewportHeight, -- 1203
							paddingX = 0, -- 1204
							paddingY = 0, -- 1205
							scrollBar = false -- 1206
						}) -- 1206
						scroll.tag = "remix-question-scroll" -- 1211
						questionMaxOffset = math.max(0, questionBodyHeight - viewportHeight) -- 1212
						scroll.position = Vec2(contentWidth / 2, 60 + viewportHeight / 2) -- 1213
						local body = toNode(React.createElement( -- 1214
							"node", -- 1214
							{ -- 1214
								width = contentWidth - 32, -- 1214
								height = questionBodyHeight, -- 1214
								x = 0, -- 1214
								y = viewportHeight, -- 1214
								anchorX = 0, -- 1214
								anchorY = 1 -- 1214
							}, -- 1214
							React.createElement( -- 1214
								"label", -- 1214
								{ -- 1214
									x = 0, -- 1214
									y = questionBodyHeight - 8, -- 1214
									anchorX = 0, -- 1214
									anchorY = 1, -- 1214
									fontName = fontName, -- 1214
									fontSize = 12, -- 1214
									text = (((tostring(questionIndex + 1) .. " / ") .. tostring(#questionnaire.schema.questions)) .. " · ") .. questionnaire.schema.title, -- 1214
									textWidth = contentWidth - 32, -- 1214
									alignment = "Left", -- 1214
									color3 = goTheme.brand -- 1214
								} -- 1214
							), -- 1214
							React.createElement("label", { -- 1214
								tag = "remix-question-prompt", -- 1214
								x = 0, -- 1214
								y = questionBodyHeight - 36, -- 1214
								anchorX = 0, -- 1214
								anchorY = 1, -- 1214
								fontName = fontName, -- 1214
								fontSize = 16, -- 1214
								text = question.prompt, -- 1214
								textWidth = questionPromptWidth, -- 1214
								alignment = "Left", -- 1214
								color3 = goTheme.text -- 1214
							}), -- 1214
							question.type ~= "text" and __TS__ArrayMap( -- 1241
								questionOptions, -- 1242
								function(____, option, optionIndex) return React.createElement( -- 1242
									ChoiceButton, -- 1243
									{ -- 1243
										tag = (("remix-question-" .. question.id) .. "-option-") .. option.id, -- 1243
										x = 0, -- 1243
										y = questionAnswerTop - 40 - optionIndex * 43, -- 1243
										width = contentWidth - 32, -- 1243
										text = option.label .. (option.recommended and (zh and "（推荐）" or " (recommended)") or ""), -- 1243
										selected = __TS__ArrayIndexOf(questionnaireSelections[question.id] or ({}), option.id) >= 0, -- 1243
										onTapped = function() -- 1243
											local selected = questionnaireSelections[question.id] or ({}) -- 1251
											local ____question_id_56 = question.id -- 1252
											local ____temp_55 -- 1253
											if question.type == "single_choice" then -- 1253
												____temp_55 = {option.id} -- 1254
											else -- 1254
												local ____temp_54 -- 1255
												if __TS__ArrayIndexOf(selected, option.id) >= 0 then -- 1255
													____temp_54 = __TS__ArrayFilter( -- 1256
														selected, -- 1256
														function(____, id) return id ~= option.id end -- 1256
													) -- 1256
												else -- 1256
													local ____array_53 = __TS__SparseArrayNew(table.unpack(selected)) -- 1256
													__TS__SparseArrayPush(____array_53, option.id) -- 1256
													____temp_54 = {__TS__SparseArraySpread(____array_53)} -- 1257
												end -- 1257
												____temp_55 = ____temp_54 -- 1255
											end -- 1255
											questionnaireSelections[____question_id_56] = ____temp_55 -- 1252
											render() -- 1258
										end -- 1250
									} -- 1250
								) end -- 1250
							) or React.createElement("node", { -- 1250
								tag = "remix-question-input", -- 1250
								ref = inputRef, -- 1250
								x = 0, -- 1250
								y = questionAnswerTop - 92, -- 1250
								width = contentWidth - 32, -- 1250
								height = 92, -- 1250
								anchorX = 0, -- 1250
								anchorY = 0, -- 1250
								onMount = promptInput.mount -- 1250
							}) -- 1250
						)) -- 1250
						if body then -- 1250
							scroll.view:addChild(body) -- 1277
						end -- 1277
						scroll:resetSize(contentWidth - 32, viewportHeight, contentWidth - 32, questionBodyHeight) -- 1278
						scroll.offset = Vec2( -- 1279
							0, -- 1279
							math.max( -- 1279
								0, -- 1279
								math.min(questionOffset, questionBodyHeight - viewportHeight) -- 1279
							) -- 1279
						) -- 1279
						scroll.view:moveAndCullItems(Vec2.zero) -- 1280
						questionScroll = scroll -- 1281
						return scroll -- 1282
					end} -- 1199
				) -- 1199
			) -- 1199
			local ____questionHasBack_57 -- 1286
			if questionHasBack then -- 1286
				____questionHasBack_57 = React.createElement( -- 1286
					ActionButton, -- 1287
					{ -- 1287
						tag = "remix-question-back", -- 1287
						x = 16, -- 1287
						y = 12, -- 1287
						width = questionBackWidth, -- 1287
						text = zh and "上一步" or "Back", -- 1287
						onTapped = function() -- 1287
							questionIndex = questionIndex - 1 -- 1294
							render() -- 1295
						end -- 1293
					} -- 1293
				) -- 1293
			else -- 1293
				____questionHasBack_57 = nil -- 1298
			end -- 1298
			__TS__SparseArrayPush(____array_59, ____questionHasBack_57) -- 1298
			local ____questionCanSkip_58 -- 1299
			if questionCanSkip then -- 1299
				____questionCanSkip_58 = React.createElement( -- 1299
					ActionButton, -- 1300
					{ -- 1300
						tag = "remix-question-skip", -- 1300
						x = questionSkipX, -- 1300
						y = 12, -- 1300
						width = questionSkipWidth, -- 1300
						text = zh and "跳过" or "Skip", -- 1300
						onTapped = function() return advanceQuestionnaire(true) end -- 1300
					} -- 1300
				) -- 1300
			else -- 1300
				____questionCanSkip_58 = nil -- 1308
			end -- 1308
			__TS__SparseArrayPush( -- 1308
				____array_59, -- 1308
				____questionCanSkip_58, -- 1308
				React.createElement( -- 1308
					ActionButton, -- 1309
					{ -- 1309
						tag = "remix-question-submit", -- 1309
						x = questionSubmitX, -- 1309
						y = 12, -- 1309
						width = contentWidth - questionSubmitX - 16, -- 1309
						text = questionIndex + 1 == #questionnaire.schema.questions and (zh and "提交回答" or "Submit") or (zh and "下一步" or "Next"), -- 1309
						primary = true, -- 1309
						onTapped = function() -- 1309
							if not dismissedComposition then -- 1309
								advanceQuestionnaire() -- 1317
							end -- 1317
							dismissedComposition = false -- 1318
						end -- 1316
					} -- 1316
				) -- 1316
			) -- 1316
			____temp_61 = ____React_createElement_60(__TS__SparseArraySpread(____array_59)) -- 1178
		else -- 1178
			____temp_61 = nil -- 1322
		end -- 1322
		__TS__SparseArrayPush(____array_83, ____temp_61) -- 1322
		local ____temp_62 -- 1323
		if visibleError ~= "" then -- 1323
			____temp_62 = React.createElement( -- 1323
				"label", -- 1323
				{ -- 1323
					tag = "remix-error", -- 1323
					x = left + 20, -- 1323
					y = bottom + (questionnaire and 58 or layoutComposerTop + composerGap), -- 1323
					anchorX = 0, -- 1323
					anchorY = 0, -- 1323
					fontName = fontName, -- 1323
					fontSize = 13, -- 1323
					text = visibleError, -- 1323
					textWidth = contentWidth, -- 1323
					alignment = "Left", -- 1323
					color3 = goTheme.danger, -- 1323
					onMount = function(label) -- 1323
						errorLabel = label -- 1337
					end -- 1336
				} -- 1336
			) -- 1336
		else -- 1336
			____temp_62 = nil -- 1340
		end -- 1340
		__TS__SparseArrayPush(____array_83, ____temp_62) -- 1340
		local ____temp_66 -- 1341
		if questionnaire == nil and voiceActive then -- 1341
			local ____React_createElement_65 = React.createElement -- 1341
			local ____array_64 = __TS__SparseArrayNew( -- 1341
				"node", -- 1341
				nil, -- 1341
				React.createElement(ActionButton, { -- 1341
					tag = "remix-voice-cancel", -- 1341
					x = left + 16, -- 1341
					y = bottom + 64, -- 1341
					width = 64, -- 1341
					height = 40, -- 1341
					text = zh and "取消" or "Cancel", -- 1341
					onTapped = voice.cancel -- 1341
				}), -- 1341
				React.createElement( -- 1341
					"label", -- 1341
					{ -- 1341
						x = left + 16 + contentWidth / 2, -- 1341
						y = bottom + 90, -- 1341
						fontName = fontName, -- 1341
						fontSize = 13, -- 1341
						text = ellipsizeSingleLine(voiceLabel, meterWidth, 13), -- 1341
						color3 = goTheme.buttonText -- 1341
					} -- 1341
				), -- 1341
				React.createElement( -- 1341
					"node", -- 1341
					{x = left + 16 + (contentWidth - meterWidth) / 2, y = bottom + 75}, -- 1341
					React.createElement( -- 1341
						"draw-node", -- 1341
						nil, -- 1341
						React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.border}) -- 1341
					), -- 1341
					React.createElement( -- 1341
						"node", -- 1341
						{tag = "remix-voice-level", ref = voiceMeter, scaleX = displayedVoiceLevel, visible = displayedVoiceLevel > 0}, -- 1341
						React.createElement( -- 1341
							"draw-node", -- 1341
							nil, -- 1341
							React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.brand}) -- 1341
						) -- 1341
					) -- 1341
				) -- 1341
			) -- 1341
			local ____temp_63 -- 1352
			if voicePhase == "waiting" or voicePhase == "recording" then -- 1352
				____temp_63 = React.createElement(ActionButton, { -- 1352
					tag = "remix-voice-finish", -- 1352
					x = left + 16 + contentWidth - 64, -- 1352
					y = bottom + 64, -- 1352
					width = 64, -- 1352
					height = 40, -- 1352
					text = zh and "完成" or "Done", -- 1352
					onTapped = voice.finish -- 1352
				}) -- 1352
			else -- 1352
				____temp_63 = nil -- 1354
			end -- 1354
			__TS__SparseArrayPush(____array_64, ____temp_63) -- 1354
			____temp_66 = ____React_createElement_65(__TS__SparseArraySpread(____array_64)) -- 1354
		else -- 1354
			____temp_66 = nil -- 1355
		end -- 1355
		__TS__SparseArrayPush(____array_83, ____temp_66) -- 1355
		local ____temp_70 -- 1356
		if questionnaire == nil and not voiceActive then -- 1356
			local ____React_createElement_69 = React.createElement -- 1356
			local ____array_68 = __TS__SparseArrayNew( -- 1356
				"node", -- 1356
				nil, -- 1356
				React.createElement(RoundedSurface, { -- 1356
					x = left + 16, -- 1356
					y = bottom + 16, -- 1356
					width = contentWidth, -- 1356
					height = layoutComposerTop - 16, -- 1356
					radius = 18, -- 1356
					fillColor = goTheme.panel, -- 1356
					borderWidth = goTheme.borderWidth, -- 1356
					borderColor = goTheme.border -- 1356
				}), -- 1356
				React.createElement( -- 1356
					"node", -- 1356
					{ -- 1356
						ref = focusRing, -- 1356
						visible = promptInput.isFocused() -- 1356
					}, -- 1356
					React.createElement(RoundedSurface, { -- 1356
						x = left + 16, -- 1356
						y = bottom + 16, -- 1356
						width = contentWidth, -- 1356
						height = layoutComposerTop - 16, -- 1356
						radius = 18, -- 1356
						fillColor = 0, -- 1356
						borderWidth = goTheme.borderWidth, -- 1356
						borderColor = goTheme.brand -- 1356
					}) -- 1356
				), -- 1356
				React.createElement(RoundedSurface, { -- 1356
					x = modeStartX - 2, -- 1356
					y = toolbarBottom + 1, -- 1356
					width = 2 * modeButtonWidth + 6, -- 1356
					height = 30, -- 1356
					radius = 7, -- 1356
					fillColor = goTheme.panelRaised -- 1356
				}), -- 1356
				React.createElement( -- 1356
					MobileButton, -- 1373
					{ -- 1373
						tag = "remix-mode-code", -- 1373
						x = modeStartX, -- 1373
						y = toolbarBottom + 3, -- 1373
						width = modeButtonWidth, -- 1373
						height = 26, -- 1373
						fontSize = 11, -- 1373
						text = zh and "执行" or "Code", -- 1373
						segmented = true, -- 1373
						selected = workMode == "code", -- 1373
						disabled = not canSubmit(), -- 1373
						onTapped = function() return changeWorkMode("code") end -- 1373
					} -- 1373
				), -- 1373
				React.createElement( -- 1373
					MobileButton, -- 1386
					{ -- 1386
						tag = "remix-mode-plan", -- 1386
						x = modeStartX + modeButtonWidth + 2, -- 1386
						y = toolbarBottom + 3, -- 1386
						width = modeButtonWidth, -- 1386
						height = 26, -- 1386
						fontSize = 11, -- 1386
						text = zh and "计划" or "Plan", -- 1386
						segmented = true, -- 1386
						selected = workMode == "plan", -- 1386
						disabled = not canSubmit(), -- 1386
						onTapped = function() return changeWorkMode("plan") end -- 1386
					} -- 1386
				) -- 1386
			) -- 1386
			local ____temp_67 -- 1399
			if not keptInput then -- 1399
				____temp_67 = React.createElement( -- 1399
					"node", -- 1399
					{ -- 1399
						tag = "remix-input", -- 1399
						ref = inputRef, -- 1399
						x = left + 28, -- 1399
						y = bottom + layoutComposerBottom, -- 1399
						width = inputWidth, -- 1399
						height = layoutComposerHeight, -- 1399
						anchorX = 0, -- 1399
						anchorY = 0, -- 1399
						onMount = function(node) -- 1399
							promptInput.mount(node, true) -- 1410
							node:onAttachIME(function() -- 1411
								if focusRing.current then -- 1411
									focusRing.current.visible = true -- 1411
								end -- 1411
							end) -- 1411
							node:onDetachIME(function() -- 1412
								if focusRing.current then -- 1412
									focusRing.current.visible = false -- 1412
								end -- 1412
							end) -- 1412
						end -- 1409
					} -- 1409
				) -- 1409
			else -- 1409
				____temp_67 = nil -- 1415
			end -- 1415
			__TS__SparseArrayPush( -- 1415
				____array_68, -- 1415
				____temp_67, -- 1415
				React.createElement( -- 1415
					"node", -- 1415
					{ -- 1415
						tag = "remix-model-config", -- 1415
						x = modelX, -- 1415
						y = toolbarBottom + 1, -- 1415
						width = modelButtonWidth, -- 1415
						height = 30, -- 1415
						anchorX = 0, -- 1415
						anchorY = 0, -- 1415
						touchEnabled = true, -- 1415
						swallowTouches = true, -- 1415
						onMount = pressFeedback, -- 1415
						onTapped = configureLLM -- 1415
					}, -- 1415
					React.createElement(RoundedSurface, {width = modelButtonWidth, height = 30, radius = 7, fillColor = goTheme.panelRaised}), -- 1415
					React.createElement(GoIcon, { -- 1415
						name = "dropdown", -- 1415
						x = modelLabel == "" and (modelButtonWidth - 12) / 2 or modelButtonWidth - 18, -- 1415
						y = 9, -- 1415
						size = 12, -- 1415
						color = goTheme.muted -- 1415
					}), -- 1415
					React.createElement("label", { -- 1415
						x = 8, -- 1415
						y = 15, -- 1415
						anchorX = 0, -- 1415
						fontName = fontName, -- 1415
						fontSize = 12, -- 1415
						text = modelLabel, -- 1415
						color3 = goTheme.buttonText, -- 1415
						alignment = "Left" -- 1415
					}) -- 1415
				) -- 1415
			) -- 1415
			____temp_70 = ____React_createElement_69(__TS__SparseArraySpread(____array_68)) -- 1356
		else -- 1356
			____temp_70 = nil -- 1443
		end -- 1443
		__TS__SparseArrayPush(____array_83, ____temp_70) -- 1443
		local ____temp_71 -- 1444
		if voiceEnabled and not voiceActive and not questionnaire then -- 1444
			____temp_71 = React.createElement( -- 1444
				ActionButton, -- 1444
				{ -- 1444
					tag = "remix-voice", -- 1444
					x = actionsX, -- 1444
					y = bottom + 24, -- 1444
					width = 32, -- 1444
					height = 32, -- 1444
					text = "", -- 1444
					icon = "mic", -- 1444
					disabled = not canSubmit(), -- 1444
					onTapped = startVoice -- 1444
				} -- 1444
			) -- 1444
		else -- 1444
			____temp_71 = nil -- 1444
		end -- 1444
		__TS__SparseArrayPush(____array_83, ____temp_71) -- 1444
		local ____temp_82 -- 1445
		if stopping or questionnaire == nil and not voiceActive then -- 1445
			local ____React_createElement_81 = React.createElement -- 1445
			local ____ActionButton_80 = ActionButton -- 1446
			local ____temp_75 = stopping and "remix-stop" or "remix-send" -- 1447
			local ____temp_76 = left + safe.width - 60 -- 1448
			local ____temp_77 = bottom + 24 -- 1449
			local ____temp_78 = stopping and "stop" or "up" -- 1453
			local ____temp_79 = not stopping -- 1454
			local ____stopping_74 -- 1456
			if stopping then -- 1456
				____stopping_74 = stopRequested or (state and state.currentTaskFinalizing) == true -- 1456
			else -- 1456
				____stopping_74 = not canSubmit() -- 1456
			end -- 1456
			____temp_82 = ____React_createElement_81( -- 1445
				____ActionButton_80, -- 1446
				{ -- 1446
					tag = ____temp_75, -- 1446
					x = ____temp_76, -- 1446
					y = ____temp_77, -- 1446
					width = 32, -- 1446
					height = 32, -- 1446
					text = "", -- 1446
					icon = ____temp_78, -- 1446
					primary = ____temp_79, -- 1446
					danger = stopping, -- 1446
					disabled = ____stopping_74, -- 1446
					onTapped = function() -- 1446
						if stopping then -- 1446
							stop() -- 1458
						elseif not dismissedComposition then -- 1458
							send() -- 1459
						end -- 1459
						dismissedComposition = false -- 1460
					end -- 1457
				} -- 1457
			) -- 1457
		else -- 1457
			____temp_82 = nil -- 1463
		end -- 1463
		__TS__SparseArrayPush(____array_83, ____temp_82) -- 1463
		__TS__SparseArrayPush( -- 1463
			____array_85, -- 1463
			____React_createElement_84(__TS__SparseArraySpread(____array_83)) -- 1463
		) -- 1463
		local scene = ____toNode_87(____React_createElement_86(__TS__SparseArraySpread(____array_85))) -- 885
		if scene then -- 885
			host:addChild(scene) -- 1468
			updateHeaderStatus() -- 1469
			if keptInput then -- 1469
				keptInput.position = Vec2(left + 28, bottom + layoutComposerBottom) -- 1471
				keptInput.width = inputWidth -- 1472
				keptInput.height = layoutComposerHeight -- 1473
				local ____opt_88 = pageRef.current -- 1473
				if ____opt_88 ~= nil then -- 1473
					____opt_88:addChild(keptInput) -- 1474
				end -- 1474
			end -- 1474
			if not questionnaire then -- 1474
				transcript.node.position = Vec2( -- 1477
					left + 22, -- 1477
					bottom + getTranscriptBottom() -- 1477
				) -- 1477
				local ____opt_90 = pageRef.current -- 1477
				if ____opt_90 ~= nil then -- 1477
					____opt_90:addChild(transcript.node) -- 1478
				end -- 1478
				updateTranscript() -- 1479
			end -- 1479
		end -- 1479
		if restoreInputFocus and inputRef.current and not keptInput then -- 1479
			promptInput.focus(false) -- 1482
		end -- 1482
		if keptInput then -- 1482
			promptInput.refresh() -- 1483
		end -- 1483
		if keptTitleInput then -- 1483
			local ____opt_92 = pageRef.current -- 1483
			if ____opt_92 ~= nil then -- 1483
				____opt_92:addChild(keptTitleInput) -- 1484
			end -- 1484
		elseif editingTitle and restoreTitleFocus then -- 1484
			titleInput.focus(false) -- 1485
		end -- 1485
		shellRevision = getShellRevision() -- 1486
		displayRevision = remixDisplayRevision(detail) -- 1487
	end -- 717
	attachGamepad( -- 1490
		host, -- 1490
		{ -- 1490
			initialTag = "remix-input", -- 1491
			isEnabled = function() return not workspacePanel and not packagePanel and not disposed end, -- 1492
			onBack = function() -- 1493
				if editingTitle then -- 1493
					cancelTitle() -- 1494
				elseif promptInput.isFocused() then -- 1494
					blurInput() -- 1495
				else -- 1495
					goBack() -- 1496
				end -- 1496
			end, -- 1493
			onScroll = function(amount) -- 1498
				if questionScroll then -- 1498
					questionScroll.offset = Vec2( -- 1500
						0, -- 1500
						math.max( -- 1500
							0, -- 1500
							math.min(questionMaxOffset, questionScroll.offset.y + amount) -- 1500
						) -- 1500
					) -- 1500
					questionScroll.view:moveAndCullItems(Vec2.zero) -- 1501
				else -- 1501
					transcript:scrollBy(amount) -- 1502
				end -- 1502
			end, -- 1498
			onActivate = function(target) -- 1504
				if target.tag == "remix-title-input" or target.tag == "remix-input" or target.tag == "remix-question-input" then -- 1504
					target:emit("GamepadActivate") -- 1506
				else -- 1506
					if promptInput.isComposing() then -- 1506
						blurInput() -- 1509
						return -- 1510
					end -- 1510
					blurInput() -- 1512
					dismissedComposition = false -- 1513
					target:emit("Tapped") -- 1514
				end -- 1514
			end -- 1504
		} -- 1504
	) -- 1504
	host:schedule(function(dt) -- 1518
		if voiceForeground and voice.phase() ~= "idle" then -- 1518
			if not host.visible or packagePanel or workspacePanel or HttpServer.wsConnectionCount > 0 or not canSubmit() then -- 1518
				voice.cancel() -- 1520
			else -- 1520
				voice.tick() -- 1521
			end -- 1521
		end -- 1521
		local meter = voiceMeter.current -- 1523
		if meter then -- 1523
			local target = voice.level() -- 1525
			displayedVoiceLevel = displayedVoiceLevel + (target - displayedVoiceLevel) * math.min(1, dt / 0.08) -- 1526
			meter.scaleX = displayedVoiceLevel -- 1527
			meter.visible = displayedVoiceLevel >= 0.002 -- 1528
		else -- 1528
			displayedVoiceLevel = 0 -- 1529
		end -- 1529
		if (swipeDragging or swipeBackPending) and App.runningTime - swipeLastMotion > 0.5 then -- 1529
			swipeDragging = false -- 1533
			swipeBackPending = false -- 1534
			swipeRevision = swipeRevision + 1 -- 1535
			local ____opt_94 = host:getChildByTag("remix-scene") -- 1535
			local page = ____opt_94 and ____opt_94:getChildByTag("remix-page") -- 1536
			if page ~= nil then -- 1536
				page:perform(Move(App.reducedMotion and 0 or 0.12, page.position, Vec2.zero, Ease.OutQuad)) -- 1537
			end -- 1537
		end -- 1537
		pollElapsed = pollElapsed + dt -- 1539
		if pollElapsed < 0.25 then -- 1539
			return false -- 1540
		end -- 1540
		if swipeDragging or swipeBackPending or transcript:isInteracting() then -- 1540
			return false -- 1541
		end -- 1541
		pollElapsed = 0 -- 1542
		refresh() -- 1543
		if backNoticeUntil > 0 and App.runningTime >= backNoticeUntil then -- 1543
			backNoticeUntil = 0 -- 1545
			render() -- 1546
			return false -- 1547
		end -- 1547
		local next = remixDisplayRevision(detail) -- 1549
		if shellRevision ~= getShellRevision() or compactHeaderStatusActive ~= useCompactHeaderStatus(getLayoutArea()) then -- 1549
			render() -- 1550
		else -- 1550
			if updateHeaderStatus ~= nil then -- 1550
				updateHeaderStatus() -- 1552
			end -- 1552
			if displayRevision ~= next then -- 1552
				updateTranscript() -- 1553
			end -- 1553
		end -- 1553
		return false -- 1555
	end) -- 1518
	host:onAppChange(function(setting) -- 1557
		if setting == "Locale" then -- 1557
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1558
		end -- 1558
		if setting == "Size" or setting == "Locale" then -- 1558
			render() -- 1559
		end -- 1559
	end) -- 1557
	host:onAppEvent(function(event) -- 1561
		if event == "BackButton" then -- 1561
			if workspacePanel then -- 1561
				workspacePanel:emit("CloseWorkspace") -- 1564
				return -- 1565
			end -- 1565
			if promptInput.isFocused() then -- 1565
				blurInput() -- 1567
			else -- 1567
				goBack() -- 1568
			end -- 1568
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1568
			voiceForeground = false -- 1570
			if voice.phase() ~= "opening" then -- 1570
				voice.cancel() -- 1571
			end -- 1571
			blurInput() -- 1572
			titleInput.blur() -- 1573
		elseif event == "DidEnterForeground" then -- 1573
			voiceForeground = true -- 1574
		end -- 1574
	end) -- 1561
	host:onCleanup(function() -- 1576
		titleInput.unmount() -- 1577
		if workspacePanel ~= nil then -- 1577
			workspacePanel:removeFromParent(true) -- 1578
		end -- 1578
		workspacePanel = nil -- 1579
		if packagePanel ~= nil then -- 1579
			packagePanel:removeFromParent(true) -- 1580
		end -- 1580
		packagePanel = nil -- 1581
		disposed = true -- 1582
		voice.cancel() -- 1583
		blurInput() -- 1584
	end) -- 1576
	host:slot( -- 1586
		"SuspendLocalUI", -- 1586
		function() -- 1586
			voice.cancel() -- 1587
			titleInput.blur() -- 1588
			blurInput() -- 1589
			if workspacePanel then -- 1589
				workspacePanel:emit("SuspendLocalUI") -- 1591
				workspacePanel.visible = false -- 1592
			end -- 1592
			if packagePanel then -- 1592
				packagePanel.visible = false -- 1594
			end -- 1594
		end -- 1586
	) -- 1586
	host:slot( -- 1596
		"ResumePreview", -- 1596
		function(message) -- 1596
			____error = message or "" -- 1597
			refresh() -- 1598
			render() -- 1599
		end -- 1596
	) -- 1596
	host:slot( -- 1601
		"ResumeLocalUI", -- 1601
		function() -- 1601
			llmConfigs = services.getLLMConfigSummaries() -- 1602
			voiceEnabled = getVoiceKey() ~= nil -- 1603
			if workspacePanel then -- 1603
				workspacePanel.visible = host.visible -- 1604
			end -- 1604
			if packagePanel then -- 1604
				packagePanel.visible = host.visible -- 1605
			end -- 1605
			refresh() -- 1606
			render() -- 1607
		end -- 1601
	) -- 1601
	render() -- 1609
	if needsLLMSetup then -- 1609
		thread(function() -- 1611
			sleep(0) -- 1612
			if not disposed and host.parent then -- 1612
				configureLLM() -- 1613
			end -- 1613
		end) -- 1611
	end -- 1611
	return host -- 1615
end -- 164
return ____exports -- 164