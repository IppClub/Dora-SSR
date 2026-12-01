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
local ____Controls = require("Dev.Mobile.Controls") -- 32
local ChoiceButton = ____Controls.MobileChoiceButton -- 32
local mobileFontScale = goTheme.fontScale -- 23
local fontName = goTheme.font -- 84
local composerGap = 12 -- 87
local composerBottom = 76 -- 88
local composerHeight = 60 -- 89
local modeBottom = composerBottom + composerHeight + composerGap -- 91
local composerTop = modeBottom + 40 -- 92
local transcriptBottom = composerTop + composerGap -- 93
local function ellipsizeSingleLine(text, width, fontSize) -- 95
	if text == "" then -- 95
		return "" -- 96
	end -- 96
	local measure = Label(fontName, fontSize, true) -- 97
	if not measure then -- 97
		return text -- 98
	end -- 98
	measure.visible = false -- 99
	measure.textWidth = -1 -- 100
	local function fits(value) -- 101
		measure.text = value -- 102
		return measure.width <= width -- 103
	end -- 101
	if fits(text) then -- 101
		measure:cleanup() -- 106
		return text -- 107
	end -- 107
	local low = 0 -- 109
	local high = inputLength(text) -- 110
	while low < high do -- 110
		local middle = math.floor((low + high + 1) / 2) -- 112
		if fits(inputSlice(text, 0, middle) .. "…") then -- 112
			low = middle -- 113
		else -- 113
			high = middle - 1 -- 114
		end -- 114
	end -- 114
	local result = inputSlice(text, 0, low) .. "…" -- 116
	measure:cleanup() -- 117
	return result -- 118
end -- 95
local function measureWrappedTextHeight(text, width, fontSize) -- 121
	local measure = Label(fontName, fontSize, true) -- 122
	if not measure then -- 122
		return fontSize -- 123
	end -- 123
	measure.visible = false -- 124
	measure.textWidth = width -- 125
	measure.alignment = "Left" -- 126
	measure.text = text -- 127
	local height = measure.height -- 128
	measure:cleanup() -- 129
	return height -- 130
end -- 121
local function ActionButton(props) -- 133
	return React.createElement( -- 146
		MobileButton, -- 146
		__TS__ObjectAssign({}, props, {fontSize = 13}) -- 146
	) -- 146
end -- 133
function ____exports.startMobileRemix(options) -- 149
	local confirmTitle, host, voice, send, getTranscriptActions, render -- 149
	local onBack = options.onBack -- 150
	local onPlay = options.onPlay -- 151
	local packagePanel -- 152
	local workspacePanel -- 153
	local workspaceState = { -- 154
		drafts = {}, -- 154
		bases = {}, -- 154
		failedBuilds = {}, -- 154
		manualTaskId = 0, -- 154
		agentTaskAtEdit = 0 -- 154
	} -- 154
	local services = options.services or ({ -- 155
		createSession = AgentSession.createSession, -- 156
		getSession = function(id) return AgentSession.getSession(id, {recentRounds = REMIX_HISTORY_ROUNDS, currentTaskStepsOnly = true}) end, -- 157
		setWorkMode = AgentSession.setWorkMode, -- 158
		sendPrompt = AgentSession.sendPrompt, -- 159
		respondQuestionnaire = AgentSession.respondQuestionnaire, -- 160
		stopSessionTask = AgentSession.stopSessionTask, -- 161
		continuePrompt = AgentSession.continuePrompt, -- 162
		getActiveLLMConfig = getActiveLLMConfig, -- 163
		getLLMConfig = getLLMConfig, -- 164
		getLLMConfigSummaries = getLLMConfigSummaries -- 165
	}) -- 165
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 167
	options.entry.title = projectDisplayName(options.entry.workDir, options.entry.title) -- 168
	local projectRoot = options.entry.workDir or "" -- 169
	local pendingProject = options.createProject ~= nil -- 170
	local draftWorkMode = "code" -- 171
	local created = pendingProject and ({success = false, message = ""}) or services.createSession(projectRoot, options.entry.title) -- 172
	local sessionId = created.success and created.session.id or 0 -- 173
	local detail = sessionId > 0 and services.getSession(sessionId) or ({success = false, message = created.success and "session unavailable" or created.message}) -- 174
	local draft = "" -- 176
	local voiceEnabled = false -- 177
	local voiceForeground = true -- 178
	local ____error = created.success and "" or created.message -- 179
	local backNoticeUntil = 0 -- 180
	local pollElapsed = 0 -- 181
	local stopRequested = false -- 182
	local selectedLLMConfigId = 0 -- 183
	local questionnaireId = 0 -- 184
	local questionIndex = 0 -- 185
	local questionScroll -- 186
	local questionScrollKey = "" -- 187
	local questionMaxOffset = 0 -- 188
	local llmConfigs = services.getLLMConfigSummaries() -- 189
	local taskLLMConfigId = 0 -- 190
	local needsLLMSetup = false -- 191
	local questionnaireSelections = {} -- 192
	local questionnaireTexts = {} -- 193
	local inputRef = reference() -- 194
	local disposed = false -- 195
	local dismissedComposition = false -- 196
	local swipeBackPending = false -- 197
	local swipeDragging = false -- 198
	local swipeRevision = 0 -- 199
	local swipeLastMotion = 0 -- 200
	local projectChangeNotified = false -- 201
	local editingTitle = false -- 202
	local titleDraft = "" -- 203
	local titleError = "" -- 204
	local titleInputNode -- 205
	local titleInput = createTextInput({ -- 206
		fontSize = 15, -- 207
		fontName = goTheme.headingFont, -- 208
		singleLine = true, -- 209
		getText = function() return titleDraft end, -- 210
		setText = function(value) -- 211
			titleDraft = value -- 212
		end, -- 211
		getPlaceholder = function() return zh and "项目名称" or "Project name" end, -- 214
		isEnabled = function() return editingTitle and not disposed and host.visible and not isMobileLLMOpen() and HttpServer.wsConnectionCount == 0 end, -- 215
		onReturn = function() -- 216
			confirmTitle() -- 217
			return true -- 218
		end -- 216
	}) -- 216
	local function cancelTitle() -- 221
		titleInput.unmount() -- 222
		titleInputNode = nil -- 223
		editingTitle = false -- 224
		titleError = "" -- 225
		render() -- 226
	end -- 221
	confirmTitle = function() -- 228
		if not editingTitle or titleInput.isComposing() or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 228
			return -- 229
		end -- 229
		local title = (string.match(titleDraft, "^%s*(.-)%s*$")) or "" -- 230
		if title == "" then -- 230
			titleError = zh and "请输入项目名称" or "Enter a project name" -- 232
			render() -- 233
			return -- 234
		end -- 234
		if options.entry.workDir and not saveProjectDisplayName(options.entry.workDir, title) then -- 234
			titleError = zh and "保存失败，请重试" or "Could not save. Try again." -- 237
			render() -- 238
			return -- 239
		end -- 239
		options.entry.title = title -- 241
		local ____opt_0 = options.onProjectChanged -- 241
		if ____opt_0 ~= nil then -- 241
			____opt_0(options.entry) -- 242
		end -- 242
		cancelTitle() -- 243
	end -- 228
	local function currentQuestion() -- 245
		local ____detail_success_4 -- 245
		if detail.success then -- 245
			local ____opt_2 = detail.pendingQuestionnaire -- 245
			____detail_success_4 = ____opt_2 and ____opt_2.schema.questions[questionIndex + 1] -- 245
		else -- 245
			____detail_success_4 = nil -- 245
		end -- 245
		return ____detail_success_4 -- 245
	end -- 245
	local promptInput = createTextInput({ -- 246
		borderless = true, -- 247
		fontSize = math.floor(13 * mobileFontScale), -- 248
		getText = function() -- 249
			local question = currentQuestion() -- 250
			return question and (questionnaireTexts[question.id] or "") or draft -- 251
		end, -- 249
		setText = function(text) -- 253
			local question = currentQuestion() -- 254
			if question then -- 254
				questionnaireTexts[question.id] = text -- 255
			else -- 255
				draft = text -- 256
			end -- 256
		end, -- 253
		getPlaceholder = function() -- 258
			local question = currentQuestion() -- 259
			return question and question.placeholder or (question and (zh and "输入回答…" or "Type an answer…") or (zh and "描述想法或修改要求…" or "Describe an idea or change…")) -- 260
		end, -- 258
		isEnabled = function() return voice.phase() == "idle" and not editingTitle and not packagePanel and not workspacePanel and not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 end, -- 265
		onReturn = function(modified) -- 274
			if modified and not currentQuestion() then -- 274
				send() -- 276
				return true -- 277
			end -- 277
			return false -- 279
		end -- 274
	}) -- 274
	local blurInput = promptInput.blur -- 282
	local rememberedRows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 283
	local ____temp_7 -- 284
	if rememberedRows and #rememberedRows > 0 then -- 284
		____temp_7 = tonumber(rememberedRows[1][1]) -- 284
	else -- 284
		____temp_7 = nil -- 284
	end -- 284
	local rememberedId = ____temp_7 -- 284
	if rememberedId and __TS__ArraySome( -- 284
		llmConfigs, -- 285
		function(____, item) return item.id == rememberedId end -- 285
	) then -- 285
		selectedLLMConfigId = rememberedId -- 285
	elseif #llmConfigs > 0 then -- 285
		selectedLLMConfigId = llmConfigs[1].id -- 286
	else -- 286
		local activeConfig = services.getActiveLLMConfig() -- 288
		if activeConfig.success then -- 288
			selectedLLMConfigId = activeConfig.id -- 289
		else -- 289
			needsLLMSetup = true -- 290
		end -- 290
	end -- 290
	host = Node() -- 293
	host.tag = "mobile-remix" -- 294
	host.scaleX = App.devicePixelRatio -- 295
	host.scaleY = App.devicePixelRatio -- 296
	host:addTo(Director.systemUI) -- 297
	local transcript = createRemixTranscript() -- 298
	local displayRevision = "" -- 299
	local shellRevision = "" -- 300
	local inputLayout = "" -- 301
	local compactHeaderStatusActive = false -- 303
	local errorLabel -- 304
	local voiceMeter = reference() -- 305
	local displayedVoiceLevel = 0 -- 306
	local layoutTranscriptBottom = transcriptBottom -- 307
	local function getLayoutArea() -- 308
		return App.safeArea -- 308
	end -- 308
	local function getTranscriptBottom() -- 309
		return layoutTranscriptBottom + (errorLabel and errorLabel.height + composerGap or 0) -- 309
	end -- 309
	local function hasTranscriptContent() -- 310
		return detail.success and (#detail.messages > 0 or #detail.steps > 0) -- 310
	end -- 310
	local function getHeaderY(safe) -- 311
		return safe.y + safe.height - 64 -- 312
	end -- 311
	local function useCompactHeaderStatus(safe) -- 314
		return safe.width >= 760 and safe.height < 500 and hasTranscriptContent() -- 315
	end -- 314
	local function getTranscriptHeight(safe) -- 317
		return math.max( -- 318
			40, -- 318
			safe.height - 112 - getTranscriptBottom() -- 318
		) -- 318
	end -- 317
	local function getShellRevision() -- 319
		local ____detail_success_11 -- 320
		if detail.success then -- 320
			local ____safeJsonEncode_10 = safeJsonEncode -- 321
			local ____array_9 = __TS__SparseArrayNew( -- 321
				detail.session.status, -- 322
				detail.session.workMode, -- 323
				detail.hasActivePlan, -- 324
				detail.pendingQuestionnaire or false, -- 325
				detail.session.currentTaskStatus or "" -- 326
			) -- 326
			local ____detail_session_currentTaskFinalizing_8 = detail.session.currentTaskFinalizing -- 327
			if ____detail_session_currentTaskFinalizing_8 == nil then -- 327
				____detail_session_currentTaskFinalizing_8 = false -- 327
			end -- 327
			__TS__SparseArrayPush( -- 327
				____array_9, -- 327
				____detail_session_currentTaskFinalizing_8, -- 327
				stopRequested, -- 328
				hasTranscriptContent(), -- 329
				resolveRemixThinkingStatus(detail.steps, detail.session.currentTaskId) or "" -- 330
			) -- 330
			____detail_success_11 = (____safeJsonEncode_10({__TS__SparseArraySpread(____array_9)})) or "" -- 321
		else -- 321
			____detail_success_11 = detail.message -- 332
		end -- 332
		return ____detail_success_11 -- 320
	end -- 319
	local function updateTranscript() -- 333
		local safe = getLayoutArea() -- 334
		transcript:update( -- 335
			detail, -- 335
			math.max(60, safe.width - 44), -- 335
			getTranscriptHeight(safe), -- 335
			mobileFontScale, -- 335
			zh, -- 335
			getTranscriptActions() -- 335
		) -- 335
		displayRevision = remixDisplayRevision(detail) -- 336
	end -- 333
	local function hasActiveTask() -- 339
		return detail.success and (detail.session.status == "RUNNING" or detail.session.status == "WAITING_USER" or detail.session.currentTaskStatus == "RUNNING" or detail.session.currentTaskStatus == "WAITING_USER" or detail.session.currentTaskFinalizing == true or detail.pendingQuestionnaire ~= nil) -- 340
	end -- 339
	local function needsEntryBuild() -- 347
		return options.entry.needsBuild == true and options.entry.fileName ~= nil and not Content:exist(options.entry.fileName .. ".lua") -- 348
	end -- 347
	local function hasPreview() -- 349
		local entry = options.entry.fileName -- 350
		if entry == nil or needsEntryBuild() or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 then -- 350
			return false -- 351
		end -- 351
		for ____, ext in ipairs({"ts", "lua"}) do -- 352
			local file = (entry .. ".") .. ext -- 353
			if Content:exist(file) then -- 353
				local ____opt_12 = Content:load(file) -- 353
				local content = ____opt_12 and __TS__StringTrim(Content:load(file)) -- 355
				if content == __TS__StringTrim(mobileTypeScriptProjectTemplate) or content == __TS__StringTrim(mobileLuaProjectTemplate) or content == __TS__StringTrim(mobileTypeScriptProjectLuaTemplate) then -- 355
					return false -- 361
				end -- 361
			end -- 361
		end -- 361
		return true -- 364
	end -- 349
	local function notifyProjectChanged() -- 366
		if projectChangeNotified or not detail.success or not options.onProjectChanged then -- 366
			return -- 367
		end -- 367
		if not __TS__ArraySome( -- 367
			detail.steps, -- 368
			function(____, step) return step.files ~= nil and #step.files > 0 end -- 368
		) then -- 368
			return -- 368
		end -- 368
		projectChangeNotified = true -- 369
		options.onProjectChanged(options.entry) -- 370
	end -- 366
	local function refresh() -- 372
		if sessionId > 0 then -- 372
			detail = services.getSession(sessionId) -- 373
		end -- 373
		if detail.success and not hasActiveTask() then -- 373
			stopRequested = false -- 374
		end -- 374
		if detail.success and detail.pendingQuestionnaire and detail.pendingQuestionnaire.id ~= questionnaireId then -- 374
			questionnaireId = detail.pendingQuestionnaire.id -- 376
			questionIndex = 0 -- 377
		end -- 377
	end -- 372
	local function canSubmit() -- 380
		return sessionId == 0 or detail.success and canLeaveRemix(detail.session.status) and detail.session.currentTaskStatus ~= "RUNNING" and detail.session.currentTaskStatus ~= "WAITING_USER" and not detail.session.currentTaskFinalizing and not detail.pendingQuestionnaire -- 381
	end -- 380
	local function resolveLLMConfig() -- 388
		return selectedLLMConfigId > 0 and services.getLLMConfig(selectedLLMConfigId) or services.getActiveLLMConfig() -- 388
	end -- 388
	local function getVoiceKey() -- 389
		local selected = resolveLLMConfig() -- 390
		local ____selected_success_14 -- 391
		if selected.success then -- 391
			____selected_success_14 = remixVoiceKey(selected.config) -- 391
		else -- 391
			____selected_success_14 = nil -- 391
		end -- 391
		local preferred = ____selected_success_14 -- 391
		if preferred then -- 391
			return preferred -- 392
		end -- 392
		for ____, item in ipairs(llmConfigs) do -- 393
			do -- 393
				if selected.success and item.id == selected.id then -- 393
					goto __continue68 -- 394
				end -- 394
				local result = services.getLLMConfig(item.id) -- 395
				local ____result_success_15 -- 396
				if result.success then -- 396
					____result_success_15 = remixVoiceKey(result.config) -- 396
				else -- 396
					____result_success_15 = nil -- 396
				end -- 396
				local key = ____result_success_15 -- 396
				if key then -- 396
					return key -- 397
				end -- 397
			end -- 397
			::__continue68:: -- 397
		end -- 397
		return nil -- 399
	end -- 389
	voiceEnabled = getVoiceKey() ~= nil -- 401
	voice = createRemixVoice( -- 402
		function() -- 403
			if not disposed and host.parent and host.visible then -- 403
				render() -- 403
			end -- 403
		end, -- 403
		function(text) -- 404
			if disposed or not host.visible or not canSubmit() then -- 404
				return -- 405
			end -- 405
			local separator = draft ~= "" and (string.match(draft, "%s$")) == nil and " " or "" -- 406
			draft = inputSlice((draft .. separator) .. text, 0, 12000) -- 407
			promptInput.refresh() -- 408
		end, -- 404
		function(issue) -- 410
			if disposed or not host.visible then -- 410
				return -- 411
			end -- 411
			____error = issue == "silence" and (zh and "未检测到语音。" or "No speech detected.") or (issue == "capture" and (zh and "无法收音，请检查麦克风及其权限。" or "Could not capture audio. Check microphone access.") or (zh and "DeepSeek 转写失败，请检查密钥和网络。" or "DeepSeek transcription failed. Check the key and connection.")) -- 412
			render() -- 415
		end -- 410
	) -- 410
	local function startVoice() -- 418
		if not host.visible or HttpServer.wsConnectionCount > 0 or not canSubmit() or voice.phase() ~= "idle" then -- 418
			return -- 419
		end -- 419
		if dismissedComposition or promptInput.isComposing() then -- 419
			dismissedComposition = false -- 420
			blurInput() -- 420
			return -- 420
		end -- 420
		local key = getVoiceKey() -- 421
		if not key then -- 421
			voiceEnabled = false -- 422
			render() -- 422
			return -- 422
		end -- 422
		blurInput() -- 423
		____error = "" -- 424
		voice.start(key) -- 425
	end -- 418
	local function configureLLM() -- 427
		titleInput.blur() -- 428
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 428
			return -- 429
		end -- 429
		blurInput() -- 430
		startMobileLLMManager({ -- 431
			coveredNode = host, -- 432
			selectedId = selectedLLMConfigId, -- 433
			taskRunning = hasActiveTask(), -- 434
			runningId = taskLLMConfigId, -- 435
			onSelected = function(id) -- 436
				if disposed or not host.parent then -- 436
					return -- 437
				end -- 437
				llmConfigs = services.getLLMConfigSummaries() -- 438
				selectedLLMConfigId = id -- 439
				voiceEnabled = getVoiceKey() ~= nil -- 440
				needsLLMSetup = #llmConfigs == 0 -- 441
				____error = "" -- 442
				render() -- 443
			end, -- 436
			onClose = function() -- 445
				if not disposed and host.parent then -- 445
					render() -- 446
				end -- 446
			end -- 445
		}) -- 445
	end -- 427
	local function changeWorkMode(workMode) -- 450
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 450
			return -- 451
		end -- 451
		refresh() -- 452
		if sessionId == 0 then -- 452
			draftWorkMode = workMode -- 454
			render() -- 455
			return -- 456
		end -- 456
		if not canSubmit() or not detail.success then -- 456
			return -- 458
		end -- 458
		if resolveRemixWorkMode(detail.session) == workMode then -- 458
			return -- 459
		end -- 459
		local result = services.setWorkMode(sessionId, workMode) -- 460
		____error = result.success and "" or (result.message or (zh and "切换模式失败" or "Could not change mode")) -- 461
		refresh() -- 462
		render() -- 463
	end -- 450
	send = function() -- 465
		if editingTitle then -- 465
			return -- 466
		end -- 466
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 466
			return -- 467
		end -- 467
		refresh() -- 468
		if not canSubmit() or promptInput.isComposing() then -- 468
			return -- 469
		end -- 469
		local workMode = detail.success and resolveRemixWorkMode(detail.session) or draftWorkMode -- 470
		local text = (string.match(draft, "^%s*(.-)%s*$")) or "" -- 473
		if text == "" then -- 473
			return -- 474
		end -- 474
		local config = resolveLLMConfig() -- 475
		if not config.success then -- 475
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 477
			render() -- 478
			configureLLM() -- 479
			return -- 480
		end -- 480
		if pendingProject then -- 480
			local project = options.createProject() -- 483
			if not project.success then -- 483
				____error = project.error == "target-existed" and (zh and "已有同名项目，请修改顶部名称后重试" or "Name already exists. Edit the title and try again.") or (zh and "创建项目失败，请检查名称后重试" or "Could not create the project. Check the name and try again.") -- 485
				render() -- 488
				return -- 489
			end -- 489
			options.entry.id = project.entry.id -- 491
			options.entry.title = project.entry.title -- 492
			options.entry.workDir = project.entry.workDir -- 493
			options.entry.fileName = project.entry.fileName -- 494
			pendingProject = false -- 495
			local ____opt_16 = options.onProjectChanged -- 495
			if ____opt_16 ~= nil then -- 495
				____opt_16(options.entry) -- 496
			end -- 496
		end -- 496
		if sessionId == 0 then -- 496
			local session = services.createSession(options.entry.workDir or "", options.entry.title) -- 499
			if not session.success then -- 499
				____error = session.message -- 501
				render() -- 502
				return -- 503
			end -- 503
			sessionId = session.session.id -- 505
		end -- 505
		selectedLLMConfigId = config.id -- 507
		local result = services.sendPrompt( -- 508
			sessionId, -- 508
			text, -- 508
			nil, -- 508
			workMode, -- 508
			config.id, -- 508
			config.config -- 508
		) -- 508
		if not result.success then -- 508
			____error = result.message -- 509
		else -- 509
			taskLLMConfigId = config.id -- 511
			draft = "" -- 512
			____error = "" -- 513
		end -- 513
		refresh() -- 515
		render() -- 516
	end -- 465
	local function continueTask() -- 518
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 518
			return -- 519
		end -- 519
		refresh() -- 520
		if not detail.success or hasActiveTask() or detail.session.currentTaskStatus ~= "FAILED" and detail.session.currentTaskStatus ~= "STOPPED" or detail.session.currentTaskId == nil then -- 520
			return -- 527
		end -- 527
		local config = resolveLLMConfig() -- 528
		if not config.success then -- 528
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 530
			render() -- 531
			configureLLM() -- 532
			return -- 533
		end -- 533
		if not services.continuePrompt then -- 533
			____error = zh and "当前版本不支持继续会话" or "Continuing this session is unavailable" -- 536
			render() -- 537
			return -- 538
		end -- 538
		selectedLLMConfigId = config.id -- 540
		local result = services.continuePrompt(sessionId, nil, config.id) -- 541
		____error = result.success and "" or result.message -- 542
		if result.success then -- 542
			taskLLMConfigId = config.id -- 544
			stopRequested = false -- 545
		end -- 545
		refresh() -- 547
		render() -- 548
	end -- 518
	local function startDevelopment() -- 550
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 550
			return -- 551
		end -- 551
		refresh() -- 552
		if not detail.success or hasActiveTask() or detail.session.workMode ~= "plan" or not detail.hasActivePlan then -- 552
			return -- 553
		end -- 553
		local modeResult = services.setWorkMode(sessionId, "code") -- 554
		if not modeResult.success then -- 554
			____error = modeResult.message or (zh and "切换执行模式失败" or "Could not switch to Code mode") -- 556
			render() -- 557
			return -- 558
		end -- 558
		local config = resolveLLMConfig() -- 560
		if not config.success then -- 560
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 562
			refresh() -- 563
			render() -- 564
			configureLLM() -- 565
			return -- 566
		end -- 566
		selectedLLMConfigId = config.id -- 568
		local prompt = zh and "请读取 .agent/plan/PLAN.md 和 PROGRESS.md，从当前方案的下一未完成步骤开始开发，并持续更新进度文档。" or "Read .agent/plan/PLAN.md and PROGRESS.md, start from the next unfinished step in the current plan, and keep the progress document updated." -- 569
		local result = services.sendPrompt( -- 572
			sessionId, -- 572
			prompt, -- 572
			nil, -- 572
			"code", -- 572
			config.id, -- 572
			config.config -- 572
		) -- 572
		____error = result.success and "" or result.message -- 573
		if result.success then -- 573
			taskLLMConfigId = config.id -- 574
		end -- 574
		refresh() -- 575
		render() -- 576
	end -- 550
	getTranscriptActions = function() -- 578
		if not detail.success or not hasTranscriptContent() or hasActiveTask() or __TS__ArrayEvery( -- 578
			detail.messages, -- 579
			function(____, message) return message.role ~= "assistant" end -- 579
		) then -- 579
			return {} -- 580
		end -- 580
		local actions = {} -- 581
		if (detail.session.currentTaskStatus == "FAILED" or detail.session.currentTaskStatus == "STOPPED") and detail.session.currentTaskId ~= nil then -- 581
			actions[#actions + 1] = {id = "continue", text = zh and "继续" or "Continue", onTapped = continueTask} -- 586
		end -- 586
		if detail.session.kind == "main" and detail.session.workMode == "plan" and detail.hasActivePlan then -- 586
			actions[#actions + 1] = {id = "start-development", text = zh and "开始开发" or "Start development", primary = true, onTapped = startDevelopment} -- 588
		end -- 588
		return actions -- 589
	end -- 578
	local function stop() -- 591
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 591
			return -- 592
		end -- 592
		refresh() -- 593
		if not hasActiveTask() or not detail.success or detail.session.currentTaskFinalizing or stopRequested then -- 593
			return -- 595
		end -- 595
		local result = services.stopSessionTask(sessionId) -- 596
		if (result and result.success) == false then -- 596
			____error = result.message or (zh and "停止失败" or "Could not stop") -- 597
		else -- 597
			stopRequested = true -- 599
			____error = "" -- 600
		end -- 600
		refresh() -- 602
		render() -- 603
	end -- 591
	local function advanceQuestionnaire(skipCurrent) -- 605
		if skipCurrent == nil then -- 605
			skipCurrent = false -- 605
		end -- 605
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 605
			return -- 606
		end -- 606
		if not detail.success or not detail.pendingQuestionnaire then -- 606
			return -- 607
		end -- 607
		local pending = detail.pendingQuestionnaire -- 608
		local questions = pending.schema.questions -- 609
		local question = questions[questionIndex + 1] -- 610
		if question == nil then -- 610
			return -- 611
		end -- 611
		local selected = questionnaireSelections[question.id] or ({}) -- 612
		local text = __TS__StringTrim(questionnaireTexts[question.id] or "") -- 613
		if skipCurrent then -- 613
			if question.required then -- 613
				return -- 615
			end -- 615
			questionnaireSelections[question.id] = {} -- 616
			questionnaireTexts[question.id] = "" -- 617
		elseif not isQuestionAnswered(question, selected, text) then -- 617
			____error = zh and "请先完成当前必答问题" or "Answer the required question first" -- 619
			render() -- 620
			return -- 621
		end -- 621
		if questionIndex + 1 < #questions then -- 621
			questionIndex = questionIndex + 1 -- 624
			____error = "" -- 625
			render() -- 626
			return -- 627
		end -- 627
		local answers = buildQuestionnaireAnswers(questions, questionnaireSelections, questionnaireTexts) -- 629
		if selectedLLMConfigId <= 0 then -- 629
			____error = zh and "没有可用的模型配置" or "No model configuration is available" -- 631
			render() -- 632
			return -- 633
		end -- 633
		local result = services.respondQuestionnaire(sessionId, pending.id, answers, selectedLLMConfigId) -- 635
		if not result.success then -- 635
			____error = result.message -- 636
		else -- 636
			taskLLMConfigId = selectedLLMConfigId -- 638
			____error = "" -- 639
		end -- 639
		refresh() -- 641
		render() -- 642
	end -- 605
	local function goBack() -- 644
		if voice.phase() ~= "idle" then -- 644
			voice.cancel() -- 645
			return -- 645
		end -- 645
		if isMobileLLMOpen() then -- 645
			return -- 646
		end -- 646
		if editingTitle then -- 646
			cancelTitle() -- 648
			return -- 649
		end -- 649
		if packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 649
			return -- 651
		end -- 651
		if detail.success and not canLeaveRemix(detail.session.status) then -- 651
			____error = "" -- 653
			backNoticeUntil = App.runningTime + 3 -- 654
			render() -- 655
			return -- 656
		end -- 656
		blurInput() -- 658
		notifyProjectChanged() -- 659
		host.visible = false -- 660
		host:removeFromParent(true) -- 661
		onBack() -- 662
	end -- 644
	local function canExport() -- 665
		return not hasActiveTask() and hasPreview() -- 665
	end -- 665
	local function openWorkspace(panel) -- 666
		if voice.phase() ~= "idle" or disposed or workspacePanel or packagePanel or not host.visible or HttpServer.wsConnectionCount > 0 then -- 666
			return -- 667
		end -- 667
		blurInput() -- 668
		if editingTitle then -- 668
			cancelTitle() -- 669
		end -- 669
		workspacePanel = startWorkspacePanel({ -- 670
			state = workspaceState, -- 671
			panel = panel, -- 672
			entry = options.entry, -- 673
			getDetail = function() return detail end, -- 674
			isBusy = hasActiveTask, -- 675
			onModel = function() -- 676
				if not disposed and host.parent and host.visible then -- 676
					configureLLM() -- 677
				end -- 677
			end, -- 676
			canExport = canExport, -- 679
			onExport = function() -- 680
				if disposed or not host.parent or not host.visible or not canExport() then -- 680
					return -- 681
				end -- 681
				packagePanel = startPackagePanel({ -- 682
					mode = "share", -- 683
					entry = options.entry, -- 684
					onClosed = function() -- 685
						packagePanel = nil -- 686
					end -- 685
				}) -- 685
			end, -- 680
			onChanged = function(message) -- 690
				if disposed then -- 690
					return -- 691
				end -- 691
				____error = message or "" -- 692
				local ____opt_20 = options.onProjectChanged -- 692
				if ____opt_20 ~= nil then -- 692
					____opt_20(options.entry) -- 693
				end -- 693
				refresh() -- 694
				render() -- 695
			end, -- 690
			onClose = function() -- 697
				workspacePanel = nil -- 698
			end -- 697
		}) -- 697
	end -- 666
	render = function() -- 702
		local oldQuestionOffset = questionScroll and questionScroll.offset.y or 0 -- 703
		questionScroll = nil -- 704
		local visibleError = ____error ~= "" and ____error or (backNoticeUntil > App.runningTime and (zh and "Agent 工作中，请先停止再返回" or "Stop the Agent before going back") or (needsEntryBuild() and (zh and "请先编译项目入口，再试玩。" or "Build the project entry before playing.") or "")) -- 705
		errorLabel = nil -- 715
		voiceMeter = reference() -- 716
		swipeRevision = swipeRevision + 1 -- 718
		swipeDragging = false -- 719
		swipeBackPending = false -- 720
		local layout = (((tostring(App.safeArea.width) .. ":") .. tostring(App.safeArea.height)) .. ":") .. tostring(voice.phase() == "idle") -- 721
		local ____temp_24 -- 722
		if editingTitle and layout == inputLayout then -- 722
			____temp_24 = titleInputNode -- 722
		else -- 722
			____temp_24 = nil -- 722
		end -- 722
		local keptTitleInput = ____temp_24 -- 722
		local restoreTitleFocus = titleInput.isFocused() -- 723
		if keptTitleInput ~= nil then -- 723
			keptTitleInput:removeFromParent(false) -- 724
		end -- 724
		if not keptTitleInput then -- 724
			titleInput.unmount() -- 726
			titleInputNode = nil -- 727
		end -- 727
		local ____temp_29 = voice.phase() == "idle" and layout == inputLayout and not (detail.success and detail.pendingQuestionnaire) -- 731
		if ____temp_29 then -- 731
			local ____opt_27 = inputRef.current -- 731
			____temp_29 = (____opt_27 and ____opt_27.tag) == "remix-input" -- 731
		end -- 731
		local keptInput = ____temp_29 and inputRef.current or nil -- 730
		if keptInput ~= nil then -- 730
			keptInput:removeFromParent(false) -- 734
		end -- 734
		transcript.node:removeFromParent(false) -- 735
		local restoreInputFocus = promptInput.isFocused() -- 736
		if not keptInput then -- 736
			promptInput.unmount() -- 738
			inputRef = reference() -- 739
		end -- 739
		host:removeAllChildren() -- 741
		inputLayout = layout -- 742
		host.scaleX = App.devicePixelRatio -- 743
		host.scaleY = App.devicePixelRatio -- 744
		local ____App_visualSize_32 = App.visualSize -- 745
		local width = ____App_visualSize_32.width -- 745
		local height = ____App_visualSize_32.height -- 745
		local safe = getLayoutArea() -- 746
		local left = safe.x -- 747
		local bottom = safe.y -- 748
		local state = detail.success and detail.session or nil -- 750
		local workMode = state and resolveRemixWorkMode(state) or draftWorkMode -- 751
		local stopping = hasActiveTask() -- 752
		local layoutComposerBottom = 60 -- 753
		local layoutComposerHeight = 54 -- 754
		local layoutModeBottom = 122 -- 755
		local layoutComposerTop = 164 -- 756
		layoutTranscriptBottom = layoutComposerTop + 12 -- 757
		local contentWidth = safe.width - 32 -- 758
		local voicePhase = voice.phase() -- 759
		local voiceActive = voicePhase ~= "idle" -- 760
		local meterWidth = math.max(24, contentWidth - 152) -- 761
		local voiceLabel = voicePhase == "opening" and (zh and "正在打开麦克风…" or "Opening microphone…") or (voicePhase == "waiting" and (zh and "等待开口…" or "Waiting for speech…") or (voicePhase == "recording" and (zh and "正在收音…" or "Listening…") or (zh and "DeepSeek 正在转写…" or "Transcribing with DeepSeek…"))) -- 762
		local inputWidth = contentWidth - 24 -- 766
		local modeStartX = left + 26 -- 768
		local ____detail_success_33 -- 770
		if detail.success then -- 770
			____detail_success_33 = detail.pendingQuestionnaire -- 770
		else -- 770
			____detail_success_33 = nil -- 770
		end -- 770
		local questionnaire = ____detail_success_33 -- 770
		local question = questionnaire and questionnaire.schema.questions[questionIndex + 1] -- 771
		local questionPromptWidth = contentWidth - 32 -- 772
		local questionPromptHeight = question and measureWrappedTextHeight(question.prompt, questionPromptWidth, 16) or 0 -- 773
		local questionOptions = question and question.type ~= "text" and __TS__ArraySlice(question.options or ({}), 0, 8) or ({}) -- 774
		local questionAnswerHeight = #questionOptions > 0 and 40 + 43 * (#questionOptions - 1) or 92 -- 775
		local questionCardHeight = math.max(150, safe.height - 188) -- 776
		local questionBodyHeight = 36 + questionPromptHeight + 16 + questionAnswerHeight + 12 -- 777
		local questionAnswerTop = questionBodyHeight - 36 - questionPromptHeight - 16 -- 778
		local questionKey = (tostring(questionnaire and questionnaire.id or 0) .. ":") .. tostring(questionIndex) -- 779
		local questionOffset = questionKey == questionScrollKey and oldQuestionOffset or 0 -- 780
		questionScrollKey = questionKey -- 781
		local questionHasBack = questionIndex > 0 -- 782
		local questionCanSkip = question ~= nil and not question.required -- 783
		local questionActionGap = 8 -- 784
		local questionBackWidth = 76 -- 785
		local questionSkipWidth = 64 -- 786
		local questionSkipX = 16 + (questionHasBack and questionBackWidth + questionActionGap or 0) -- 787
		local questionSubmitX = questionSkipX + (questionCanSkip and questionSkipWidth + questionActionGap or 0) -- 788
		local headerY = getHeaderY(safe) -- 790
		local compactHeaderStatus = useCompactHeaderStatus(safe) -- 791
		compactHeaderStatusActive = compactHeaderStatus -- 792
		local modelButtonWidth = math.max( -- 794
			42, -- 794
			math.min(contentWidth - (voiceEnabled and 132 or 70), 180) -- 794
		) -- 794
		local headerBackX = left + 12 -- 796
		local headerTitleWidth = math.max(40, safe.width - 184) -- 797
		local titleMeasure = Label(goTheme.headingFont, 15, true) -- 798
		titleMeasure.text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15) -- 799
		local headerEditX = left + 52 + math.min(headerTitleWidth, titleMeasure.width) + 2 -- 800
		titleMeasure:cleanup() -- 801
		local selectedConfig = __TS__ArrayFind( -- 802
			llmConfigs, -- 802
			function(____, item) return item.id == selectedLLMConfigId end -- 802
		) -- 802
		local switchPending = hasActiveTask() and taskLLMConfigId > 0 and taskLLMConfigId ~= selectedLLMConfigId -- 803
		local modelName = selectedConfig and selectedConfig.name or (zh and "配置 AI" or "Set up AI") -- 804
		local modelNameLimit = 18 -- 805
		local shortModelName = inputLength(modelName) > modelNameLimit and inputSlice(modelName, 0, modelNameLimit) .. "…" or modelName -- 806
		local modelLabel = ellipsizeSingleLine((switchPending and (zh and "下一轮·" or "Next·") or "") .. shortModelName, modelButtonWidth - 22, 11) -- 807
		local swipeStart = Vec2.zero -- 813
		local swipeAxis = "none" -- 814
		local pageRef = reference() -- 815
		local hitsTranscriptButton -- 816
		hitsTranscriptButton = function(node, world) -- 816
			if not node.visible then -- 816
				return false -- 817
			end -- 817
			if node.tag == "remix-copy" or node.tag == "remix-latest" or node.tag == "remix-action-continue" or node.tag == "remix-action-start-development" then -- 817
				local p = node:convertToNodeSpace(world) -- 824
				if p.x >= 0 and p.y >= 0 and p.x <= node.width and p.y <= node.height then -- 824
					return true -- 825
				end -- 825
			end -- 825
			local hit = false -- 827
			node:eachChild(function(child) -- 828
				hit = hitsTranscriptButton(child, world) -- 829
				return hit -- 830
			end) -- 828
			return hit -- 832
		end -- 816
		local ____toNode_86 = toNode -- 834
		local ____React_createElement_85 = React.createElement -- 834
		local ____array_84 = __TS__SparseArrayNew( -- 834
			"node", -- 834
			{ -- 834
				tag = "remix-scene", -- 834
				x = -width / 2, -- 834
				y = -height / 2, -- 834
				width = width, -- 834
				height = height, -- 834
				anchorX = 0, -- 834
				anchorY = 0 -- 834
			}, -- 834
			React.createElement( -- 834
				"node", -- 834
				{ -- 834
					tag = "remix-focus-observer", -- 834
					order = 1000, -- 834
					width = width, -- 834
					height = height, -- 834
					anchorX = 0, -- 834
					anchorY = 0, -- 834
					touchEnabled = true, -- 834
					swallowTouches = false, -- 834
					swallowMouseWheel = false, -- 834
					onTapFilter = function(touch) -- 834
						touch.enabled = false -- 848
						if editingTitle or packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 848
							return -- 850
						end -- 850
						local input = inputRef.current -- 851
						local point = input and input:convertToNodeSpace(touch.worldLocation) -- 852
						local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 853
						dismissedComposition = not inside and promptInput.isComposing() -- 854
						if not inside then -- 854
							blurInput() -- 855
						end -- 855
						if not inside and not questionnaire and touch.first ~= false and touch.location.y >= bottom + layoutTranscriptBottom and touch.location.y < bottom + safe.height - 64 and not hitsTranscriptButton(transcript.node, touch.worldLocation) then -- 855
							touch.enabled = true -- 865
						end -- 865
					end, -- 847
					onTapBegan = function(touch) -- 847
						swipeStart = touch.location -- 869
						swipeAxis = "none" -- 870
						swipeDragging = false -- 871
						swipeLastMotion = App.runningTime -- 872
						local ____opt_42 = pageRef.current -- 872
						if ____opt_42 ~= nil then -- 872
							____opt_42:stopAllActions() -- 873
						end -- 873
					end, -- 868
					onTapMoved = function(touch) -- 868
						swipeLastMotion = App.runningTime -- 876
						local delta = touch.location:sub(swipeStart) -- 877
						if swipeAxis == "none" and math.max( -- 877
							math.abs(delta.x), -- 878
							math.abs(delta.y) -- 878
						) >= 12 then -- 878
							swipeAxis = math.abs(delta.x) > math.abs(delta.y) * 1.2 and "horizontal" or "vertical" -- 879
						end -- 879
						swipeDragging = swipeAxis == "horizontal" -- 881
						if pageRef.current and swipeDragging then -- 881
							pageRef.current.x = math.min(0, delta.x) * 0.18 -- 883
						end -- 883
					end, -- 875
					onTapEnded = function(touch) -- 875
						swipeLastMotion = App.runningTime -- 886
						local delta = touch.location:sub(swipeStart) -- 887
						swipeDragging = false -- 888
						if swipeBackPending then -- 888
							return -- 889
						end -- 889
						local requested = swipeAxis ~= "vertical" and resolveFeedGesture(delta.x, delta.y, safe.width, safe.height) == "play" -- 890
						local leaving = requested and (not detail.success or canLeaveRemix(detail.session.status)) -- 891
						local page = pageRef.current -- 892
						if not page or not requested and page.x == 0 then -- 892
							return -- 893
						end -- 893
						local duration = (leaving or App.reducedMotion) and 0 or 0.16 -- 894
						local revision = swipeRevision -- 895
						swipeBackPending = true -- 896
						if not leaving then -- 896
							page:perform(Move(duration, page.position, Vec2.zero, Ease.OutQuad)) -- 898
						end -- 898
						thread(function() -- 900
							sleep(duration) -- 901
							if disposed or revision ~= swipeRevision or not host.parent then -- 901
								return -- 902
							end -- 902
							swipeBackPending = false -- 903
							if requested and host.visible and HttpServer.wsConnectionCount == 0 then -- 903
								refresh() -- 905
								goBack() -- 906
							else -- 906
								page.position = Vec2.zero -- 907
							end -- 907
						end) -- 900
					end -- 885
				} -- 885
			), -- 885
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 885
		) -- 885
		local ____React_createElement_83 = React.createElement -- 885
		local ____array_82 = __TS__SparseArrayNew( -- 885
			"node", -- 885
			{tag = "remix-page", ref = pageRef}, -- 885
			React.createElement( -- 885
				"node", -- 885
				{ -- 885
					tag = "remix-back", -- 885
					x = headerBackX, -- 885
					y = headerY, -- 885
					width = 32, -- 885
					height = 44, -- 885
					anchorX = 0, -- 885
					anchorY = 0, -- 885
					touchEnabled = true, -- 885
					swallowTouches = true, -- 885
					onMount = pressFeedback, -- 885
					onTapped = goBack -- 885
				}, -- 885
				React.createElement(GoIcon, {name = "back", x = 4, y = 12, size = 20}) -- 885
			) -- 885
		) -- 885
		local ____temp_44 -- 928
		if not editingTitle then -- 928
			____temp_44 = React.createElement( -- 928
				"clip-node", -- 928
				{ -- 928
					x = left + 52, -- 928
					y = headerY, -- 928
					width = headerTitleWidth, -- 928
					height = 44, -- 928
					anchorX = 0, -- 928
					anchorY = 0, -- 928
					stencil = React.createElement( -- 928
						"draw-node", -- 928
						{x = headerTitleWidth / 2, y = 22}, -- 928
						React.createElement("rect-shape", {width = headerTitleWidth, height = 44, fillColor = 4294967295}) -- 928
					) -- 928
				}, -- 928
				React.createElement( -- 928
					"label", -- 928
					{ -- 928
						tag = "remix-title", -- 928
						x = 0, -- 928
						y = 29, -- 928
						anchorX = 0, -- 928
						fontName = goTheme.headingFont, -- 928
						fontSize = 15, -- 928
						text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15), -- 928
						color3 = goTheme.text, -- 928
						alignment = "Left" -- 928
					} -- 928
				), -- 928
				React.createElement("label", { -- 928
					tag = "remix-status-text", -- 928
					x = 0, -- 928
					y = 10, -- 928
					anchorX = 0, -- 928
					fontName = fontName, -- 928
					fontSize = 10, -- 928
					text = questionnaire and (zh and "等待你的回答" or "Waiting for your answer") or (stopping and (zh and "Dora 正在创作…" or "Dora is working…") or (zh and (pendingProject and "新项目" or "已保存到本地") or (pendingProject and "New project" or "Saved locally"))), -- 928
					color3 = goTheme.muted, -- 928
					alignment = "Left" -- 928
				}) -- 928
			) -- 928
		else -- 928
			____temp_44 = nil -- 981
		end -- 981
		__TS__SparseArrayPush(____array_82, ____temp_44) -- 981
		local ____temp_45 -- 982
		if not editingTitle then -- 982
			____temp_45 = React.createElement( -- 982
				ActionButton, -- 983
				{ -- 983
					tag = "remix-play", -- 983
					x = left + safe.width - 92, -- 983
					y = headerY + 8, -- 983
					width = 70, -- 983
					height = 32, -- 983
					text = "GO!", -- 983
					primary = true, -- 983
					disabled = voiceActive or stopping or not hasPreview(), -- 983
					onTapped = function() -- 983
						refresh() -- 993
						if voice.phase() ~= "idle" or not host.visible or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 or workspacePanel or hasActiveTask() or HttpServer.wsConnectionCount > 0 or not hasPreview() then -- 993
							return -- 1003
						end -- 1003
						blurInput() -- 1004
						notifyProjectChanged() -- 1005
						host.visible = false -- 1006
						onPlay(options.entry) -- 1007
					end -- 992
				} -- 992
			) -- 992
		else -- 992
			____temp_45 = nil -- 1010
		end -- 1010
		__TS__SparseArrayPush(____array_82, ____temp_45) -- 1010
		local ____temp_50 -- 1011
		if not editingTitle then -- 1011
			____temp_50 = React.createElement( -- 1011
				"node", -- 1011
				{ -- 1011
					tag = "remix-title-edit", -- 1011
					x = headerEditX, -- 1011
					y = headerY + 11, -- 1011
					width = 32, -- 1011
					height = 36, -- 1011
					anchorX = 0, -- 1011
					anchorY = 0, -- 1011
					touchEnabled = true, -- 1011
					swallowTouches = true, -- 1011
					onMount = pressFeedback, -- 1011
					onTapped = function() -- 1011
						if voice.phase() ~= "idle" or not host.visible or workspacePanel or packagePanel or isMobileLLMOpen() or HttpServer.wsConnectionCount > 0 then -- 1011
							return -- 1024
						end -- 1024
						blurInput() -- 1025
						titleDraft = options.entry.title -- 1026
						titleError = "" -- 1027
						editingTitle = true -- 1028
						render() -- 1029
						titleInput.deferFocus() -- 1030
					end -- 1023
				}, -- 1023
				React.createElement(GoIcon, {name = "edit", x = 8, y = 10, size = 16}) -- 1023
			) -- 1023
		else -- 1023
			local ____React_createElement_49 = React.createElement -- 1023
			local ____temp_46 -- 1037
			if not keptTitleInput then -- 1037
				____temp_46 = React.createElement( -- 1037
					"node", -- 1037
					{ -- 1037
						tag = "remix-title-input", -- 1037
						x = left + 52, -- 1037
						y = headerY + 7, -- 1037
						width = safe.width - 152, -- 1037
						height = 36, -- 1037
						anchorX = 0, -- 1037
						anchorY = 0, -- 1037
						onMount = function(node) -- 1037
							titleInputNode = node -- 1047
							titleInput.mount(node) -- 1048
						end -- 1046
					} -- 1046
				) -- 1046
			else -- 1046
				____temp_46 = nil -- 1051
			end -- 1051
			local ____TS__ArrayMap_result_48 = __TS__ArrayMap( -- 1052
				{false, true}, -- 1052
				function(____, confirm) return React.createElement( -- 1052
					"node", -- 1052
					{ -- 1052
						tag = confirm and "remix-title-confirm" or "remix-title-cancel", -- 1052
						x = left + safe.width - (confirm and 50 or 90), -- 1052
						y = headerY + 7, -- 1052
						width = 36, -- 1052
						height = 36, -- 1052
						anchorX = 0, -- 1052
						anchorY = 0, -- 1052
						touchEnabled = true, -- 1052
						swallowTouches = true, -- 1052
						onMount = pressFeedback, -- 1052
						onTapped = confirm and confirmTitle or cancelTitle -- 1052
					}, -- 1052
					React.createElement(RoundedSurface, {width = 36, height = 36, radius = 10, fillColor = confirm and goTheme.brand or goTheme.panelRaised}), -- 1052
					React.createElement(GoIcon, {name = confirm and "check" or "close", x = 9, y = 9, size = 18}) -- 1052
				) end -- 1052
			) -- 1052
			local ____temp_47 -- 1070
			if titleError ~= "" then -- 1070
				____temp_47 = React.createElement("label", { -- 1070
					x = left + 52, -- 1070
					y = headerY, -- 1070
					anchorX = 0, -- 1070
					fontName = fontName, -- 1070
					fontSize = 10, -- 1070
					text = titleError, -- 1070
					color3 = goTheme.danger -- 1070
				}) -- 1070
			else -- 1070
				____temp_47 = nil -- 1072
			end -- 1072
			____temp_50 = ____React_createElement_49( -- 1035
				"node", -- 1035
				nil, -- 1035
				____temp_46, -- 1035
				____TS__ArrayMap_result_48, -- 1052
				____temp_47 -- 1052
			) -- 1052
		end -- 1052
		__TS__SparseArrayPush( -- 1052
			____array_82, -- 1052
			____temp_50, -- 1052
			React.createElement(RoundedSurface, { -- 1052
				x = left + 22, -- 1052
				y = headerY - 36, -- 1052
				width = safe.width - 44, -- 1052
				height = 0.6, -- 1052
				radius = 0, -- 1052
				fillColor = goTheme.border -- 1052
			}), -- 1052
			React.createElement( -- 1052
				"node", -- 1052
				{y = headerY - 34}, -- 1052
				__TS__ArrayMap( -- 1077
					{"files", "changes", "logs", "settings"}, -- 1077
					function(____, name, i) return React.createElement( -- 1077
						"node", -- 1077
						{ -- 1077
							tag = "remix-tool-" .. name, -- 1077
							x = left + 22 + i * 68, -- 1077
							width = 62, -- 1077
							height = 30, -- 1077
							anchorX = 0, -- 1077
							anchorY = 0, -- 1077
							touchEnabled = true, -- 1077
							swallowTouches = true, -- 1077
							onMount = pressFeedback, -- 1077
							onTapped = function() return openWorkspace(name) end -- 1077
						}, -- 1077
						React.createElement(GoIcon, {name = name, x = 4, y = 7.5, size = 15}), -- 1077
						React.createElement("label", { -- 1077
							x = 24, -- 1077
							y = 15, -- 1077
							anchorX = 0, -- 1077
							fontName = fontName, -- 1077
							fontSize = 11, -- 1077
							text = zh and ({"文件", "修改", "日志", "设置"})[i + 1] or ({"Files", "Changes", "Logs", "Settings"})[i + 1], -- 1077
							color3 = goTheme.muted, -- 1077
							alignment = "Left" -- 1077
						}) -- 1077
					) end -- 1077
				) -- 1077
			) -- 1077
		) -- 1077
		local ____temp_51 -- 1104
		if not hasTranscriptContent() and not questionnaire then -- 1104
			____temp_51 = React.createElement( -- 1104
				"node", -- 1104
				{tag = "remix-welcome", x = left + safe.width / 2, y = bottom + layoutTranscriptBottom + (safe.height - 112 - layoutTranscriptBottom) / 2}, -- 1104
				React.createElement( -- 1104
					"clip-node", -- 1104
					{ -- 1104
						x = -29, -- 1104
						y = 7, -- 1104
						width = 58, -- 1104
						height = 58, -- 1104
						anchorX = 0, -- 1104
						anchorY = 0, -- 1104
						stencil = React.createElement(RoundedStencil, {width = 58, height = 58, radius = 14}) -- 1104
					}, -- 1104
					React.createElement("sprite", { -- 1104
						file = "Image/GoUI/mascot.png", -- 1104
						x = 29, -- 1104
						y = 29, -- 1104
						scaleX = 58 / 128, -- 1104
						scaleY = 58 / 128 -- 1104
					}) -- 1104
				), -- 1104
				React.createElement("label", { -- 1104
					x = 0, -- 1104
					y = -12, -- 1104
					fontName = fontName, -- 1104
					fontSize = 21, -- 1104
					text = zh and "从一个想法开始" or "Start with an idea", -- 1104
					color3 = goTheme.text -- 1104
				}), -- 1104
				React.createElement("label", { -- 1104
					x = 0, -- 1104
					y = -47, -- 1104
					fontName = fontName, -- 1104
					fontSize = 13, -- 1104
					text = zh and "你想做一款什么样的游戏？" or "What would you like to create?", -- 1104
					color3 = goTheme.muted -- 1104
				}) -- 1104
			) -- 1104
		else -- 1104
			____temp_51 = nil -- 1138
		end -- 1138
		__TS__SparseArrayPush(____array_82, ____temp_51) -- 1138
		local ____temp_60 -- 1139
		if questionnaire and question then -- 1139
			local ____React_createElement_59 = React.createElement -- 1139
			local ____array_58 = __TS__SparseArrayNew( -- 1139
				"node", -- 1139
				{ -- 1139
					tag = "remix-questionnaire", -- 1139
					x = left + 16, -- 1139
					y = bottom + 72, -- 1139
					width = contentWidth, -- 1139
					height = questionCardHeight, -- 1139
					anchorX = 0, -- 1139
					anchorY = 0 -- 1139
				}, -- 1139
				React.createElement(RoundedSurface, { -- 1139
					width = contentWidth, -- 1139
					height = questionCardHeight, -- 1139
					radius = 20, -- 1139
					topColor = goTheme.panel, -- 1139
					bottomColor = goTheme.panel, -- 1139
					borderWidth = 1, -- 1139
					borderColor = goTheme.border, -- 1139
					shadow = true -- 1139
				}), -- 1139
				React.createElement( -- 1139
					"custom-node", -- 1139
					{onCreate = function() -- 1139
						local viewportHeight = questionCardHeight - 72 -- 1161
						local scroll = ScrollArea({ -- 1162
							width = contentWidth - 32, -- 1163
							height = viewportHeight, -- 1164
							paddingX = 0, -- 1165
							paddingY = 0, -- 1166
							scrollBar = false -- 1167
						}) -- 1167
						scroll.tag = "remix-question-scroll" -- 1172
						questionMaxOffset = math.max(0, questionBodyHeight - viewportHeight) -- 1173
						scroll.position = Vec2(contentWidth / 2, 60 + viewportHeight / 2) -- 1174
						local body = toNode(React.createElement( -- 1175
							"node", -- 1175
							{ -- 1175
								width = contentWidth - 32, -- 1175
								height = questionBodyHeight, -- 1175
								x = 0, -- 1175
								y = viewportHeight, -- 1175
								anchorX = 0, -- 1175
								anchorY = 1 -- 1175
							}, -- 1175
							React.createElement( -- 1175
								"label", -- 1175
								{ -- 1175
									x = 0, -- 1175
									y = questionBodyHeight - 8, -- 1175
									anchorX = 0, -- 1175
									anchorY = 1, -- 1175
									fontName = fontName, -- 1175
									fontSize = 12, -- 1175
									text = (((tostring(questionIndex + 1) .. " / ") .. tostring(#questionnaire.schema.questions)) .. " · ") .. questionnaire.schema.title, -- 1175
									textWidth = contentWidth - 32, -- 1175
									alignment = "Left", -- 1175
									color3 = goTheme.brand -- 1175
								} -- 1175
							), -- 1175
							React.createElement("label", { -- 1175
								tag = "remix-question-prompt", -- 1175
								x = 0, -- 1175
								y = questionBodyHeight - 36, -- 1175
								anchorX = 0, -- 1175
								anchorY = 1, -- 1175
								fontName = fontName, -- 1175
								fontSize = 16, -- 1175
								text = question.prompt, -- 1175
								textWidth = questionPromptWidth, -- 1175
								alignment = "Left", -- 1175
								color3 = goTheme.text -- 1175
							}), -- 1175
							question.type ~= "text" and __TS__ArrayMap( -- 1202
								questionOptions, -- 1203
								function(____, option, optionIndex) return React.createElement( -- 1203
									ChoiceButton, -- 1204
									{ -- 1204
										tag = (("remix-question-" .. question.id) .. "-option-") .. option.id, -- 1204
										x = 0, -- 1204
										y = questionAnswerTop - 40 - optionIndex * 43, -- 1204
										width = contentWidth - 32, -- 1204
										text = option.label .. (option.recommended and (zh and "（推荐）" or " (recommended)") or ""), -- 1204
										selected = __TS__ArrayIndexOf(questionnaireSelections[question.id] or ({}), option.id) >= 0, -- 1204
										onTapped = function() -- 1204
											local selected = questionnaireSelections[question.id] or ({}) -- 1212
											local ____question_id_55 = question.id -- 1213
											local ____temp_54 -- 1214
											if question.type == "single_choice" then -- 1214
												____temp_54 = {option.id} -- 1215
											else -- 1215
												local ____temp_53 -- 1216
												if __TS__ArrayIndexOf(selected, option.id) >= 0 then -- 1216
													____temp_53 = __TS__ArrayFilter( -- 1217
														selected, -- 1217
														function(____, id) return id ~= option.id end -- 1217
													) -- 1217
												else -- 1217
													local ____array_52 = __TS__SparseArrayNew(table.unpack(selected)) -- 1217
													__TS__SparseArrayPush(____array_52, option.id) -- 1217
													____temp_53 = {__TS__SparseArraySpread(____array_52)} -- 1218
												end -- 1218
												____temp_54 = ____temp_53 -- 1216
											end -- 1216
											questionnaireSelections[____question_id_55] = ____temp_54 -- 1213
											render() -- 1219
										end -- 1211
									} -- 1211
								) end -- 1211
							) or React.createElement("node", { -- 1211
								tag = "remix-question-input", -- 1211
								ref = inputRef, -- 1211
								x = 0, -- 1211
								y = questionAnswerTop - 92, -- 1211
								width = contentWidth - 32, -- 1211
								height = 92, -- 1211
								anchorX = 0, -- 1211
								anchorY = 0, -- 1211
								onMount = promptInput.mount -- 1211
							}) -- 1211
						)) -- 1211
						if body then -- 1211
							scroll.view:addChild(body) -- 1238
						end -- 1238
						scroll:resetSize(contentWidth - 32, viewportHeight, contentWidth - 32, questionBodyHeight) -- 1239
						scroll.offset = Vec2( -- 1240
							0, -- 1240
							math.max( -- 1240
								0, -- 1240
								math.min(questionOffset, questionBodyHeight - viewportHeight) -- 1240
							) -- 1240
						) -- 1240
						scroll.view:moveAndCullItems(Vec2.zero) -- 1241
						questionScroll = scroll -- 1242
						return scroll -- 1243
					end} -- 1160
				) -- 1160
			) -- 1160
			local ____questionHasBack_56 -- 1247
			if questionHasBack then -- 1247
				____questionHasBack_56 = React.createElement( -- 1247
					ActionButton, -- 1248
					{ -- 1248
						tag = "remix-question-back", -- 1248
						x = 16, -- 1248
						y = 12, -- 1248
						width = questionBackWidth, -- 1248
						text = zh and "上一步" or "Back", -- 1248
						onTapped = function() -- 1248
							questionIndex = questionIndex - 1 -- 1255
							render() -- 1256
						end -- 1254
					} -- 1254
				) -- 1254
			else -- 1254
				____questionHasBack_56 = nil -- 1259
			end -- 1259
			__TS__SparseArrayPush(____array_58, ____questionHasBack_56) -- 1259
			local ____questionCanSkip_57 -- 1260
			if questionCanSkip then -- 1260
				____questionCanSkip_57 = React.createElement( -- 1260
					ActionButton, -- 1261
					{ -- 1261
						tag = "remix-question-skip", -- 1261
						x = questionSkipX, -- 1261
						y = 12, -- 1261
						width = questionSkipWidth, -- 1261
						text = zh and "跳过" or "Skip", -- 1261
						onTapped = function() return advanceQuestionnaire(true) end -- 1261
					} -- 1261
				) -- 1261
			else -- 1261
				____questionCanSkip_57 = nil -- 1269
			end -- 1269
			__TS__SparseArrayPush( -- 1269
				____array_58, -- 1269
				____questionCanSkip_57, -- 1269
				React.createElement( -- 1269
					ActionButton, -- 1270
					{ -- 1270
						tag = "remix-question-submit", -- 1270
						x = questionSubmitX, -- 1270
						y = 12, -- 1270
						width = contentWidth - questionSubmitX - 16, -- 1270
						text = questionIndex + 1 == #questionnaire.schema.questions and (zh and "提交回答" or "Submit") or (zh and "下一步" or "Next"), -- 1270
						primary = true, -- 1270
						onTapped = function() -- 1270
							if not dismissedComposition then -- 1270
								advanceQuestionnaire() -- 1278
							end -- 1278
							dismissedComposition = false -- 1279
						end -- 1277
					} -- 1277
				) -- 1277
			) -- 1277
			____temp_60 = ____React_createElement_59(__TS__SparseArraySpread(____array_58)) -- 1139
		else -- 1139
			____temp_60 = nil -- 1283
		end -- 1283
		__TS__SparseArrayPush(____array_82, ____temp_60) -- 1283
		local ____temp_61 -- 1284
		if visibleError ~= "" then -- 1284
			____temp_61 = React.createElement( -- 1284
				"label", -- 1284
				{ -- 1284
					tag = "remix-error", -- 1284
					x = left + 20, -- 1284
					y = bottom + (questionnaire and 58 or layoutComposerTop + composerGap), -- 1284
					anchorX = 0, -- 1284
					anchorY = 0, -- 1284
					fontName = fontName, -- 1284
					fontSize = 13, -- 1284
					text = visibleError, -- 1284
					textWidth = contentWidth, -- 1284
					alignment = "Left", -- 1284
					color3 = goTheme.danger, -- 1284
					onMount = function(label) -- 1284
						errorLabel = label -- 1298
					end -- 1297
				} -- 1297
			) -- 1297
		else -- 1297
			____temp_61 = nil -- 1301
		end -- 1301
		__TS__SparseArrayPush(____array_82, ____temp_61) -- 1301
		local ____temp_65 -- 1302
		if questionnaire == nil and voiceActive then -- 1302
			local ____React_createElement_64 = React.createElement -- 1302
			local ____array_63 = __TS__SparseArrayNew( -- 1302
				"node", -- 1302
				nil, -- 1302
				React.createElement(ActionButton, { -- 1302
					tag = "remix-voice-cancel", -- 1302
					x = left + 16, -- 1302
					y = bottom + 64, -- 1302
					width = 64, -- 1302
					height = 40, -- 1302
					text = zh and "取消" or "Cancel", -- 1302
					onTapped = voice.cancel -- 1302
				}), -- 1302
				React.createElement( -- 1302
					"label", -- 1302
					{ -- 1302
						x = left + 16 + contentWidth / 2, -- 1302
						y = bottom + 90, -- 1302
						fontName = fontName, -- 1302
						fontSize = 13, -- 1302
						text = ellipsizeSingleLine(voiceLabel, meterWidth, 13), -- 1302
						color3 = goTheme.buttonText -- 1302
					} -- 1302
				), -- 1302
				React.createElement( -- 1302
					"node", -- 1302
					{x = left + 16 + (contentWidth - meterWidth) / 2, y = bottom + 75}, -- 1302
					React.createElement( -- 1302
						"draw-node", -- 1302
						nil, -- 1302
						React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.border}) -- 1302
					), -- 1302
					React.createElement( -- 1302
						"node", -- 1302
						{tag = "remix-voice-level", ref = voiceMeter, scaleX = displayedVoiceLevel, visible = displayedVoiceLevel > 0}, -- 1302
						React.createElement( -- 1302
							"draw-node", -- 1302
							nil, -- 1302
							React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.brand}) -- 1302
						) -- 1302
					) -- 1302
				) -- 1302
			) -- 1302
			local ____temp_62 -- 1313
			if voicePhase == "waiting" or voicePhase == "recording" then -- 1313
				____temp_62 = React.createElement(ActionButton, { -- 1313
					tag = "remix-voice-finish", -- 1313
					x = left + 16 + contentWidth - 64, -- 1313
					y = bottom + 64, -- 1313
					width = 64, -- 1313
					height = 40, -- 1313
					text = zh and "完成" or "Done", -- 1313
					onTapped = voice.finish -- 1313
				}) -- 1313
			else -- 1313
				____temp_62 = nil -- 1315
			end -- 1315
			__TS__SparseArrayPush(____array_63, ____temp_62) -- 1315
			____temp_65 = ____React_createElement_64(__TS__SparseArraySpread(____array_63)) -- 1315
		else -- 1315
			____temp_65 = nil -- 1316
		end -- 1316
		__TS__SparseArrayPush(____array_82, ____temp_65) -- 1316
		local ____temp_69 -- 1317
		if questionnaire == nil and not voiceActive then -- 1317
			local ____React_createElement_68 = React.createElement -- 1317
			local ____array_67 = __TS__SparseArrayNew( -- 1317
				"node", -- 1317
				nil, -- 1317
				React.createElement(RoundedSurface, { -- 1317
					x = left + 16, -- 1317
					y = bottom + 16, -- 1317
					width = contentWidth, -- 1317
					height = 148, -- 1317
					radius = 18, -- 1317
					fillColor = goTheme.panel, -- 1317
					borderWidth = 1, -- 1317
					borderColor = goTheme.border -- 1317
				}), -- 1317
				React.createElement(RoundedSurface, { -- 1317
					x = modeStartX - 2, -- 1317
					y = bottom + layoutModeBottom, -- 1317
					width = 110, -- 1317
					height = 30, -- 1317
					radius = 7, -- 1317
					fillColor = goTheme.panelRaised -- 1317
				}), -- 1317
				React.createElement( -- 1317
					MobileButton, -- 1330
					{ -- 1330
						tag = "remix-mode-code", -- 1330
						x = modeStartX, -- 1330
						y = bottom + layoutModeBottom + 2, -- 1330
						width = 52, -- 1330
						height = 26, -- 1330
						fontSize = 11, -- 1330
						text = zh and "执行" or "Code", -- 1330
						segmented = true, -- 1330
						selected = workMode == "code", -- 1330
						disabled = not canSubmit(), -- 1330
						onTapped = function() return changeWorkMode("code") end -- 1330
					} -- 1330
				), -- 1330
				React.createElement( -- 1330
					MobileButton, -- 1343
					{ -- 1343
						tag = "remix-mode-plan", -- 1343
						x = modeStartX + 54, -- 1343
						y = bottom + layoutModeBottom + 2, -- 1343
						width = 52, -- 1343
						height = 26, -- 1343
						fontSize = 11, -- 1343
						text = zh and "计划" or "Plan", -- 1343
						segmented = true, -- 1343
						selected = workMode == "plan", -- 1343
						disabled = not canSubmit(), -- 1343
						onTapped = function() return changeWorkMode("plan") end -- 1343
					} -- 1343
				) -- 1343
			) -- 1343
			local ____temp_66 -- 1356
			if not keptInput then -- 1356
				____temp_66 = React.createElement("node", { -- 1356
					tag = "remix-input", -- 1356
					ref = inputRef, -- 1356
					x = left + 28, -- 1356
					y = bottom + layoutComposerBottom, -- 1356
					width = inputWidth, -- 1356
					height = layoutComposerHeight, -- 1356
					anchorX = 0, -- 1356
					anchorY = 0, -- 1356
					onMount = promptInput.mount -- 1356
				}) -- 1356
			else -- 1356
				____temp_66 = nil -- 1368
			end -- 1368
			__TS__SparseArrayPush( -- 1368
				____array_67, -- 1368
				____temp_66, -- 1368
				React.createElement( -- 1368
					"node", -- 1368
					{ -- 1368
						tag = "remix-model-config", -- 1368
						x = left + 28, -- 1368
						y = bottom + 23, -- 1368
						width = modelButtonWidth, -- 1368
						height = 30, -- 1368
						anchorX = 0, -- 1368
						anchorY = 0, -- 1368
						touchEnabled = true, -- 1368
						swallowTouches = true, -- 1368
						onMount = pressFeedback, -- 1368
						onTapped = configureLLM -- 1368
					}, -- 1368
					React.createElement(GoIcon, { -- 1368
						name = "dropdown", -- 1368
						x = modelButtonWidth - 14, -- 1368
						y = 8, -- 1368
						size = 14, -- 1368
						color = goTheme.muted -- 1368
					}), -- 1368
					React.createElement("label", { -- 1368
						x = 0, -- 1368
						y = 15, -- 1368
						anchorX = 0, -- 1368
						fontName = fontName, -- 1368
						fontSize = 11, -- 1368
						text = modelLabel, -- 1368
						color3 = goTheme.muted, -- 1368
						alignment = "Left" -- 1368
					}) -- 1368
				) -- 1368
			) -- 1368
			____temp_69 = ____React_createElement_68(__TS__SparseArraySpread(____array_67)) -- 1317
		else -- 1317
			____temp_69 = nil -- 1395
		end -- 1395
		__TS__SparseArrayPush(____array_82, ____temp_69) -- 1395
		local ____temp_70 -- 1396
		if voiceEnabled and not voiceActive and not questionnaire then -- 1396
			____temp_70 = React.createElement( -- 1396
				ActionButton, -- 1396
				{ -- 1396
					tag = "remix-voice", -- 1396
					x = left + safe.width - 128, -- 1396
					y = bottom + 24, -- 1396
					width = 60, -- 1396
					height = 32, -- 1396
					text = zh and "语音" or "Voice", -- 1396
					disabled = not canSubmit(), -- 1396
					onTapped = startVoice -- 1396
				} -- 1396
			) -- 1396
		else -- 1396
			____temp_70 = nil -- 1396
		end -- 1396
		__TS__SparseArrayPush(____array_82, ____temp_70) -- 1396
		local ____temp_81 -- 1397
		if stopping or questionnaire == nil and not voiceActive then -- 1397
			local ____React_createElement_80 = React.createElement -- 1397
			local ____ActionButton_79 = ActionButton -- 1398
			local ____temp_74 = stopping and "remix-stop" or "remix-send" -- 1399
			local ____temp_75 = left + safe.width - 60 -- 1400
			local ____temp_76 = bottom + 24 -- 1401
			local ____temp_77 = stopping and "stop" or "up" -- 1405
			local ____temp_78 = not stopping -- 1406
			local ____stopping_73 -- 1408
			if stopping then -- 1408
				____stopping_73 = stopRequested or (state and state.currentTaskFinalizing) == true -- 1408
			else -- 1408
				____stopping_73 = not canSubmit() -- 1408
			end -- 1408
			____temp_81 = ____React_createElement_80( -- 1397
				____ActionButton_79, -- 1398
				{ -- 1398
					tag = ____temp_74, -- 1398
					x = ____temp_75, -- 1398
					y = ____temp_76, -- 1398
					width = 32, -- 1398
					height = 32, -- 1398
					text = "", -- 1398
					icon = ____temp_77, -- 1398
					primary = ____temp_78, -- 1398
					danger = stopping, -- 1398
					disabled = ____stopping_73, -- 1398
					onTapped = function() -- 1398
						if stopping then -- 1398
							stop() -- 1410
						elseif not dismissedComposition then -- 1410
							send() -- 1411
						end -- 1411
						dismissedComposition = false -- 1412
					end -- 1409
				} -- 1409
			) -- 1409
		else -- 1409
			____temp_81 = nil -- 1415
		end -- 1415
		__TS__SparseArrayPush(____array_82, ____temp_81) -- 1415
		__TS__SparseArrayPush( -- 1415
			____array_84, -- 1415
			____React_createElement_83(__TS__SparseArraySpread(____array_82)) -- 1415
		) -- 1415
		local scene = ____toNode_86(____React_createElement_85(__TS__SparseArraySpread(____array_84))) -- 834
		if scene then -- 834
			host:addChild(scene) -- 1420
			if keptInput then -- 1420
				keptInput.position = Vec2(left + 28, bottom + layoutComposerBottom) -- 1422
				keptInput.width = inputWidth -- 1423
				keptInput.height = layoutComposerHeight -- 1424
				local ____opt_87 = pageRef.current -- 1424
				if ____opt_87 ~= nil then -- 1424
					____opt_87:addChild(keptInput) -- 1425
				end -- 1425
			end -- 1425
			if not questionnaire then -- 1425
				transcript.node.position = Vec2( -- 1428
					left + 22, -- 1428
					bottom + getTranscriptBottom() -- 1428
				) -- 1428
				local ____opt_89 = pageRef.current -- 1428
				if ____opt_89 ~= nil then -- 1428
					____opt_89:addChild(transcript.node) -- 1429
				end -- 1429
				updateTranscript() -- 1430
			end -- 1430
		end -- 1430
		if restoreInputFocus and inputRef.current and not keptInput then -- 1430
			promptInput.focus(false) -- 1433
		end -- 1433
		if keptInput then -- 1433
			promptInput.refresh() -- 1434
		end -- 1434
		if keptTitleInput then -- 1434
			local ____opt_91 = pageRef.current -- 1434
			if ____opt_91 ~= nil then -- 1434
				____opt_91:addChild(keptTitleInput) -- 1435
			end -- 1435
		elseif editingTitle and restoreTitleFocus then -- 1435
			titleInput.focus(false) -- 1436
		end -- 1436
		shellRevision = getShellRevision() -- 1437
		displayRevision = remixDisplayRevision(detail) -- 1438
	end -- 702
	attachGamepad( -- 1441
		host, -- 1441
		{ -- 1441
			initialTag = "remix-input", -- 1442
			isEnabled = function() return not workspacePanel and not packagePanel and not disposed end, -- 1443
			onBack = function() -- 1444
				if editingTitle then -- 1444
					cancelTitle() -- 1445
				elseif promptInput.isFocused() then -- 1445
					blurInput() -- 1446
				else -- 1446
					goBack() -- 1447
				end -- 1447
			end, -- 1444
			onScroll = function(amount) -- 1449
				if questionScroll then -- 1449
					questionScroll.offset = Vec2( -- 1451
						0, -- 1451
						math.max( -- 1451
							0, -- 1451
							math.min(questionMaxOffset, questionScroll.offset.y + amount) -- 1451
						) -- 1451
					) -- 1451
					questionScroll.view:moveAndCullItems(Vec2.zero) -- 1452
				else -- 1452
					transcript:scrollBy(amount) -- 1453
				end -- 1453
			end, -- 1449
			onActivate = function(target) -- 1455
				if target.tag == "remix-title-input" or target.tag == "remix-input" or target.tag == "remix-question-input" then -- 1455
					target:emit("GamepadActivate") -- 1457
				else -- 1457
					if promptInput.isComposing() then -- 1457
						blurInput() -- 1460
						return -- 1461
					end -- 1461
					blurInput() -- 1463
					dismissedComposition = false -- 1464
					target:emit("Tapped") -- 1465
				end -- 1465
			end -- 1455
		} -- 1455
	) -- 1455
	host:schedule(function(dt) -- 1469
		if voiceForeground and voice.phase() ~= "idle" then -- 1469
			if not host.visible or packagePanel or workspacePanel or HttpServer.wsConnectionCount > 0 or not canSubmit() then -- 1469
				voice.cancel() -- 1471
			else -- 1471
				voice.tick() -- 1472
			end -- 1472
		end -- 1472
		local meter = voiceMeter.current -- 1474
		if meter then -- 1474
			local target = voice.level() -- 1476
			displayedVoiceLevel = displayedVoiceLevel + (target - displayedVoiceLevel) * math.min(1, dt / 0.08) -- 1477
			meter.scaleX = displayedVoiceLevel -- 1478
			meter.visible = displayedVoiceLevel >= 0.002 -- 1479
		else -- 1479
			displayedVoiceLevel = 0 -- 1480
		end -- 1480
		if (swipeDragging or swipeBackPending) and App.runningTime - swipeLastMotion > 0.5 then -- 1480
			swipeDragging = false -- 1484
			swipeBackPending = false -- 1485
			swipeRevision = swipeRevision + 1 -- 1486
			local ____opt_93 = host:getChildByTag("remix-scene") -- 1486
			local page = ____opt_93 and ____opt_93:getChildByTag("remix-page") -- 1487
			if page ~= nil then -- 1487
				page:perform(Move(App.reducedMotion and 0 or 0.12, page.position, Vec2.zero, Ease.OutQuad)) -- 1488
			end -- 1488
		end -- 1488
		pollElapsed = pollElapsed + dt -- 1490
		if pollElapsed < 0.25 then -- 1490
			return false -- 1491
		end -- 1491
		if swipeDragging or swipeBackPending or transcript:isInteracting() then -- 1491
			return false -- 1492
		end -- 1492
		pollElapsed = 0 -- 1493
		refresh() -- 1494
		if backNoticeUntil > 0 and App.runningTime >= backNoticeUntil then -- 1494
			backNoticeUntil = 0 -- 1496
			render() -- 1497
			return false -- 1498
		end -- 1498
		local next = remixDisplayRevision(detail) -- 1500
		if shellRevision ~= getShellRevision() or compactHeaderStatusActive ~= useCompactHeaderStatus(getLayoutArea()) then -- 1500
			render() -- 1501
		elseif displayRevision ~= next then -- 1501
			updateTranscript() -- 1502
		end -- 1502
		return false -- 1503
	end) -- 1469
	host:onAppChange(function(setting) -- 1505
		if setting == "Locale" then -- 1505
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1506
		end -- 1506
		if setting == "Size" or setting == "Locale" then -- 1506
			render() -- 1507
		end -- 1507
	end) -- 1505
	host:onAppEvent(function(event) -- 1509
		if event == "BackButton" then -- 1509
			if workspacePanel then -- 1509
				workspacePanel:emit("CloseWorkspace") -- 1512
				return -- 1513
			end -- 1513
			if promptInput.isFocused() then -- 1513
				blurInput() -- 1515
			else -- 1515
				goBack() -- 1516
			end -- 1516
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1516
			voiceForeground = false -- 1518
			if voice.phase() ~= "opening" then -- 1518
				voice.cancel() -- 1519
			end -- 1519
			blurInput() -- 1520
			titleInput.blur() -- 1521
		elseif event == "DidEnterForeground" then -- 1521
			voiceForeground = true -- 1522
		end -- 1522
	end) -- 1509
	host:onCleanup(function() -- 1524
		titleInput.unmount() -- 1525
		if workspacePanel ~= nil then -- 1525
			workspacePanel:removeFromParent(true) -- 1526
		end -- 1526
		workspacePanel = nil -- 1527
		if packagePanel ~= nil then -- 1527
			packagePanel:removeFromParent(true) -- 1528
		end -- 1528
		packagePanel = nil -- 1529
		disposed = true -- 1530
		voice.cancel() -- 1531
		blurInput() -- 1532
	end) -- 1524
	host:slot( -- 1534
		"SuspendLocalUI", -- 1534
		function() -- 1534
			voice.cancel() -- 1535
			titleInput.blur() -- 1536
			blurInput() -- 1537
			if workspacePanel then -- 1537
				workspacePanel:emit("SuspendLocalUI") -- 1539
				workspacePanel.visible = false -- 1540
			end -- 1540
			if packagePanel then -- 1540
				packagePanel.visible = false -- 1542
			end -- 1542
		end -- 1534
	) -- 1534
	host:slot( -- 1544
		"ResumePreview", -- 1544
		function(message) -- 1544
			____error = message or "" -- 1545
			refresh() -- 1546
			render() -- 1547
		end -- 1544
	) -- 1544
	host:slot( -- 1549
		"ResumeLocalUI", -- 1549
		function() -- 1549
			llmConfigs = services.getLLMConfigSummaries() -- 1550
			voiceEnabled = getVoiceKey() ~= nil -- 1551
			if workspacePanel then -- 1551
				workspacePanel.visible = host.visible -- 1552
			end -- 1552
			if packagePanel then -- 1552
				packagePanel.visible = host.visible -- 1553
			end -- 1553
			refresh() -- 1554
			render() -- 1555
		end -- 1549
	) -- 1549
	render() -- 1557
	if needsLLMSetup then -- 1557
		thread(function() -- 1559
			sleep(0) -- 1560
			if not disposed and host.parent then -- 1560
				configureLLM() -- 1561
			end -- 1561
		end) -- 1559
	end -- 1559
	return host -- 1563
end -- 149
return ____exports -- 149