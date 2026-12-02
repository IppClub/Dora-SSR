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
local composerTop = 126 -- 88
local transcriptBottom = composerTop + composerGap -- 89
local function ellipsizeSingleLine(text, width, fontSize) -- 91
	if text == "" then -- 91
		return "" -- 92
	end -- 92
	local measure = Label(fontName, fontSize, true) -- 93
	if not measure then -- 93
		return text -- 94
	end -- 94
	measure.visible = false -- 95
	measure.textWidth = -1 -- 96
	local function fits(value) -- 97
		measure.text = value -- 98
		return measure.width <= width -- 99
	end -- 97
	if fits(text) then -- 97
		measure:cleanup() -- 102
		return text -- 103
	end -- 103
	local low = 0 -- 105
	local high = inputLength(text) -- 106
	while low < high do -- 106
		local middle = math.floor((low + high + 1) / 2) -- 108
		if fits(inputSlice(text, 0, middle) .. "…") then -- 108
			low = middle -- 109
		else -- 109
			high = middle - 1 -- 110
		end -- 110
	end -- 110
	local result = inputSlice(text, 0, low) .. "…" -- 112
	measure:cleanup() -- 113
	return result -- 114
end -- 91
local function measureWrappedTextHeight(text, width, fontSize) -- 117
	local measure = Label(fontName, fontSize, true) -- 118
	if not measure then -- 118
		return fontSize -- 119
	end -- 119
	measure.visible = false -- 120
	measure.textWidth = width -- 121
	measure.alignment = "Left" -- 122
	measure.text = text -- 123
	local height = measure.height -- 124
	measure:cleanup() -- 125
	return height -- 126
end -- 117
local function ActionButton(props) -- 129
	return React.createElement( -- 142
		MobileButton, -- 142
		__TS__ObjectAssign({}, props, {fontSize = 13}) -- 142
	) -- 142
end -- 129
function ____exports.startMobileRemix(options) -- 145
	local confirmTitle, host, voice, send, getTranscriptActions, render -- 145
	local onBack = options.onBack -- 146
	local onPlay = options.onPlay -- 147
	local packagePanel -- 148
	local workspacePanel -- 149
	local workspaceState = { -- 150
		drafts = {}, -- 150
		bases = {}, -- 150
		failedBuilds = {}, -- 150
		manualTaskId = 0, -- 150
		agentTaskAtEdit = 0 -- 150
	} -- 150
	local services = options.services or ({ -- 151
		createSession = AgentSession.createSession, -- 152
		getSession = function(id) return AgentSession.getSession(id, {recentRounds = REMIX_HISTORY_ROUNDS, currentTaskStepsOnly = true}) end, -- 153
		setWorkMode = AgentSession.setWorkMode, -- 154
		sendPrompt = AgentSession.sendPrompt, -- 155
		respondQuestionnaire = AgentSession.respondQuestionnaire, -- 156
		stopSessionTask = AgentSession.stopSessionTask, -- 157
		continuePrompt = AgentSession.continuePrompt, -- 158
		getActiveLLMConfig = getActiveLLMConfig, -- 159
		getLLMConfig = getLLMConfig, -- 160
		getLLMConfigSummaries = getLLMConfigSummaries -- 161
	}) -- 161
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 163
	options.entry.title = projectDisplayName(options.entry.workDir, options.entry.title) -- 164
	local projectRoot = options.entry.workDir or "" -- 165
	local pendingProject = options.createProject ~= nil -- 166
	local draftWorkMode = "code" -- 167
	local created = pendingProject and ({success = false, message = ""}) or services.createSession(projectRoot, options.entry.title) -- 168
	local sessionId = created.success and created.session.id or 0 -- 169
	local detail = sessionId > 0 and services.getSession(sessionId) or ({success = false, message = created.success and "session unavailable" or created.message}) -- 170
	local draft = "" -- 172
	local voiceEnabled = false -- 173
	local voiceForeground = true -- 174
	local ____error = created.success and "" or created.message -- 175
	local backNoticeUntil = 0 -- 176
	local pollElapsed = 0 -- 177
	local stopRequested = false -- 178
	local selectedLLMConfigId = 0 -- 179
	local questionnaireId = 0 -- 180
	local questionIndex = 0 -- 181
	local questionScroll -- 182
	local questionScrollKey = "" -- 183
	local questionMaxOffset = 0 -- 184
	local llmConfigs = services.getLLMConfigSummaries() -- 185
	local taskLLMConfigId = 0 -- 186
	local needsLLMSetup = false -- 187
	local questionnaireSelections = {} -- 188
	local questionnaireTexts = {} -- 189
	local inputRef = reference() -- 190
	local disposed = false -- 191
	local dismissedComposition = false -- 192
	local swipeBackPending = false -- 193
	local swipeDragging = false -- 194
	local swipeRevision = 0 -- 195
	local swipeLastMotion = 0 -- 196
	local projectChangeNotified = false -- 197
	local editingTitle = false -- 198
	local titleDraft = "" -- 199
	local titleError = "" -- 200
	local titleInputNode -- 201
	local titleInput = createTextInput({ -- 202
		fontSize = 15, -- 203
		fontName = goTheme.headingFont, -- 204
		singleLine = true, -- 205
		getText = function() return titleDraft end, -- 206
		setText = function(value) -- 207
			titleDraft = value -- 208
		end, -- 207
		getPlaceholder = function() return zh and "项目名称" or "Project name" end, -- 210
		isEnabled = function() return editingTitle and not disposed and host.visible and not isMobileLLMOpen() and HttpServer.wsConnectionCount == 0 end, -- 211
		onReturn = function() -- 212
			confirmTitle() -- 213
			return true -- 214
		end -- 212
	}) -- 212
	local function cancelTitle() -- 217
		titleInput.unmount() -- 218
		titleInputNode = nil -- 219
		editingTitle = false -- 220
		titleError = "" -- 221
		render() -- 222
	end -- 217
	confirmTitle = function() -- 224
		if not editingTitle or titleInput.isComposing() or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 224
			return -- 225
		end -- 225
		local title = (string.match(titleDraft, "^%s*(.-)%s*$")) or "" -- 226
		if title == "" then -- 226
			titleError = zh and "请输入项目名称" or "Enter a project name" -- 228
			render() -- 229
			return -- 230
		end -- 230
		if options.entry.workDir and not saveProjectDisplayName(options.entry.workDir, title) then -- 230
			titleError = zh and "保存失败，请重试" or "Could not save. Try again." -- 233
			render() -- 234
			return -- 235
		end -- 235
		options.entry.title = title -- 237
		local ____opt_0 = options.onProjectChanged -- 237
		if ____opt_0 ~= nil then -- 237
			____opt_0(options.entry) -- 238
		end -- 238
		cancelTitle() -- 239
	end -- 224
	local function currentQuestion() -- 241
		local ____detail_success_4 -- 241
		if detail.success then -- 241
			local ____opt_2 = detail.pendingQuestionnaire -- 241
			____detail_success_4 = ____opt_2 and ____opt_2.schema.questions[questionIndex + 1] -- 241
		else -- 241
			____detail_success_4 = nil -- 241
		end -- 241
		return ____detail_success_4 -- 241
	end -- 241
	local promptInput = createTextInput({ -- 242
		borderless = true, -- 243
		fontSize = math.floor(13 * mobileFontScale), -- 244
		getText = function() -- 245
			local question = currentQuestion() -- 246
			return question and (questionnaireTexts[question.id] or "") or draft -- 247
		end, -- 245
		setText = function(text) -- 249
			local question = currentQuestion() -- 250
			if question then -- 250
				questionnaireTexts[question.id] = text -- 251
			else -- 251
				draft = text -- 252
			end -- 252
		end, -- 249
		getPlaceholder = function() -- 254
			local question = currentQuestion() -- 255
			return question and question.placeholder or (question and (zh and "输入回答…" or "Type an answer…") or (zh and "描述想法或修改要求…" or "Describe an idea or change…")) -- 256
		end, -- 254
		isEnabled = function() return voice.phase() == "idle" and not editingTitle and not packagePanel and not workspacePanel and not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 end, -- 261
		onReturn = function(modified) -- 270
			if modified and not currentQuestion() then -- 270
				send() -- 272
				return true -- 273
			end -- 273
			return false -- 275
		end -- 270
	}) -- 270
	local blurInput = promptInput.blur -- 278
	local rememberedRows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 279
	local ____temp_7 -- 280
	if rememberedRows and #rememberedRows > 0 then -- 280
		____temp_7 = tonumber(rememberedRows[1][1]) -- 280
	else -- 280
		____temp_7 = nil -- 280
	end -- 280
	local rememberedId = ____temp_7 -- 280
	if rememberedId and __TS__ArraySome( -- 280
		llmConfigs, -- 281
		function(____, item) return item.id == rememberedId end -- 281
	) then -- 281
		selectedLLMConfigId = rememberedId -- 281
	elseif #llmConfigs > 0 then -- 281
		selectedLLMConfigId = llmConfigs[1].id -- 282
	else -- 282
		local activeConfig = services.getActiveLLMConfig() -- 284
		if activeConfig.success then -- 284
			selectedLLMConfigId = activeConfig.id -- 285
		else -- 285
			needsLLMSetup = true -- 286
		end -- 286
	end -- 286
	host = Node() -- 289
	host.tag = "mobile-remix" -- 290
	host.scaleX = App.devicePixelRatio -- 291
	host.scaleY = App.devicePixelRatio -- 292
	host:addTo(Director.systemUI) -- 293
	local transcript = createRemixTranscript() -- 294
	local displayRevision = "" -- 295
	local shellRevision = "" -- 296
	local inputLayout = "" -- 297
	local compactHeaderStatusActive = false -- 299
	local errorLabel -- 300
	local voiceMeter = reference() -- 301
	local displayedVoiceLevel = 0 -- 302
	local layoutTranscriptBottom = transcriptBottom -- 303
	local function getLayoutArea() -- 304
		return App.safeArea -- 304
	end -- 304
	local function getTranscriptBottom() -- 305
		return layoutTranscriptBottom + (errorLabel and errorLabel.height + composerGap or 0) -- 305
	end -- 305
	local function hasTranscriptContent() -- 306
		return detail.success and (#detail.messages > 0 or #detail.steps > 0) -- 306
	end -- 306
	local function getHeaderY(safe) -- 307
		return safe.y + safe.height - 64 -- 308
	end -- 307
	local function useCompactHeaderStatus(safe) -- 310
		return safe.width >= 760 and safe.height < 500 and hasTranscriptContent() -- 311
	end -- 310
	local function getTranscriptHeight(safe) -- 313
		return math.max( -- 314
			40, -- 314
			safe.height - 112 - getTranscriptBottom() -- 314
		) -- 314
	end -- 313
	local function getShellRevision() -- 315
		local ____detail_success_11 -- 316
		if detail.success then -- 316
			local ____safeJsonEncode_10 = safeJsonEncode -- 317
			local ____array_9 = __TS__SparseArrayNew( -- 317
				detail.session.status, -- 318
				detail.session.workMode, -- 319
				detail.hasActivePlan, -- 320
				detail.pendingQuestionnaire or false, -- 321
				detail.session.currentTaskStatus or "" -- 322
			) -- 322
			local ____detail_session_currentTaskFinalizing_8 = detail.session.currentTaskFinalizing -- 323
			if ____detail_session_currentTaskFinalizing_8 == nil then -- 323
				____detail_session_currentTaskFinalizing_8 = false -- 323
			end -- 323
			__TS__SparseArrayPush( -- 323
				____array_9, -- 323
				____detail_session_currentTaskFinalizing_8, -- 323
				stopRequested, -- 324
				hasTranscriptContent(), -- 325
				resolveRemixThinkingStatus(detail.steps, detail.session.currentTaskId) or "" -- 326
			) -- 326
			____detail_success_11 = (____safeJsonEncode_10({__TS__SparseArraySpread(____array_9)})) or "" -- 317
		else -- 317
			____detail_success_11 = detail.message -- 328
		end -- 328
		return ____detail_success_11 -- 316
	end -- 315
	local function updateTranscript() -- 329
		local safe = getLayoutArea() -- 330
		transcript:update( -- 331
			detail, -- 331
			math.max(60, safe.width - 44), -- 331
			getTranscriptHeight(safe), -- 331
			mobileFontScale, -- 331
			zh, -- 331
			getTranscriptActions() -- 331
		) -- 331
		displayRevision = remixDisplayRevision(detail) -- 332
	end -- 329
	local function hasActiveTask() -- 335
		return detail.success and (detail.session.status == "RUNNING" or detail.session.status == "WAITING_USER" or detail.session.currentTaskStatus == "RUNNING" or detail.session.currentTaskStatus == "WAITING_USER" or detail.session.currentTaskFinalizing == true or detail.pendingQuestionnaire ~= nil) -- 336
	end -- 335
	local function needsEntryBuild() -- 343
		return options.entry.needsBuild == true and options.entry.fileName ~= nil and not Content:exist(options.entry.fileName .. ".lua") -- 344
	end -- 343
	local function hasPreview() -- 345
		local entry = options.entry.fileName -- 346
		if entry == nil or needsEntryBuild() or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 then -- 346
			return false -- 347
		end -- 347
		for ____, ext in ipairs({"ts", "lua"}) do -- 348
			local file = (entry .. ".") .. ext -- 349
			if Content:exist(file) then -- 349
				local ____opt_12 = Content:load(file) -- 349
				local content = ____opt_12 and __TS__StringTrim(Content:load(file)) -- 351
				if content == __TS__StringTrim(mobileTypeScriptProjectTemplate) or content == __TS__StringTrim(mobileLuaProjectTemplate) or content == __TS__StringTrim(mobileTypeScriptProjectLuaTemplate) then -- 351
					return false -- 357
				end -- 357
			end -- 357
		end -- 357
		return true -- 360
	end -- 345
	local function notifyProjectChanged() -- 362
		if projectChangeNotified or not detail.success or not options.onProjectChanged then -- 362
			return -- 363
		end -- 363
		if not __TS__ArraySome( -- 363
			detail.steps, -- 364
			function(____, step) return step.files ~= nil and #step.files > 0 end -- 364
		) then -- 364
			return -- 364
		end -- 364
		projectChangeNotified = true -- 365
		options.onProjectChanged(options.entry) -- 366
	end -- 362
	local function refresh() -- 368
		if sessionId > 0 then -- 368
			detail = services.getSession(sessionId) -- 369
		end -- 369
		if detail.success and not hasActiveTask() then -- 369
			stopRequested = false -- 370
		end -- 370
		if detail.success and detail.pendingQuestionnaire and detail.pendingQuestionnaire.id ~= questionnaireId then -- 370
			questionnaireId = detail.pendingQuestionnaire.id -- 372
			questionIndex = 0 -- 373
		end -- 373
	end -- 368
	local function canSubmit() -- 376
		return sessionId == 0 or detail.success and canLeaveRemix(detail.session.status) and detail.session.currentTaskStatus ~= "RUNNING" and detail.session.currentTaskStatus ~= "WAITING_USER" and not detail.session.currentTaskFinalizing and not detail.pendingQuestionnaire -- 377
	end -- 376
	local function resolveLLMConfig() -- 384
		return selectedLLMConfigId > 0 and services.getLLMConfig(selectedLLMConfigId) or services.getActiveLLMConfig() -- 384
	end -- 384
	local function getVoiceKey() -- 385
		local selected = resolveLLMConfig() -- 386
		local ____selected_success_14 -- 387
		if selected.success then -- 387
			____selected_success_14 = remixVoiceKey(selected.config) -- 387
		else -- 387
			____selected_success_14 = nil -- 387
		end -- 387
		local preferred = ____selected_success_14 -- 387
		if preferred then -- 387
			return preferred -- 388
		end -- 388
		for ____, item in ipairs(llmConfigs) do -- 389
			do -- 389
				if selected.success and item.id == selected.id then -- 389
					goto __continue68 -- 390
				end -- 390
				local result = services.getLLMConfig(item.id) -- 391
				local ____result_success_15 -- 392
				if result.success then -- 392
					____result_success_15 = remixVoiceKey(result.config) -- 392
				else -- 392
					____result_success_15 = nil -- 392
				end -- 392
				local key = ____result_success_15 -- 392
				if key then -- 392
					return key -- 393
				end -- 393
			end -- 393
			::__continue68:: -- 393
		end -- 393
		return nil -- 395
	end -- 385
	voiceEnabled = getVoiceKey() ~= nil -- 397
	voice = createRemixVoice( -- 398
		function() -- 399
			if not disposed and host.parent and host.visible then -- 399
				render() -- 399
			end -- 399
		end, -- 399
		function(text) -- 400
			if disposed or not host.visible or not canSubmit() then -- 400
				return -- 401
			end -- 401
			local separator = draft ~= "" and (string.match(draft, "%s$")) == nil and " " or "" -- 402
			draft = inputSlice((draft .. separator) .. text, 0, 12000) -- 403
			promptInput.refresh() -- 404
		end, -- 400
		function(issue) -- 406
			if disposed or not host.visible then -- 406
				return -- 407
			end -- 407
			____error = issue == "silence" and (zh and "未检测到语音。" or "No speech detected.") or (issue == "capture" and (zh and "无法收音，请检查麦克风及其权限。" or "Could not capture audio. Check microphone access.") or (zh and "DeepSeek 转写失败，请检查密钥和网络。" or "DeepSeek transcription failed. Check the key and connection.")) -- 408
			render() -- 411
		end -- 406
	) -- 406
	local function startVoice() -- 414
		if not host.visible or HttpServer.wsConnectionCount > 0 or not canSubmit() or voice.phase() ~= "idle" then -- 414
			return -- 415
		end -- 415
		if dismissedComposition or promptInput.isComposing() then -- 415
			dismissedComposition = false -- 416
			blurInput() -- 416
			return -- 416
		end -- 416
		local key = getVoiceKey() -- 417
		if not key then -- 417
			voiceEnabled = false -- 418
			render() -- 418
			return -- 418
		end -- 418
		blurInput() -- 419
		____error = "" -- 420
		voice.start(key) -- 421
	end -- 414
	local function configureLLM() -- 423
		titleInput.blur() -- 424
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 424
			return -- 425
		end -- 425
		blurInput() -- 426
		startMobileLLMManager({ -- 427
			coveredNode = host, -- 428
			selectedId = selectedLLMConfigId, -- 429
			taskRunning = hasActiveTask(), -- 430
			runningId = taskLLMConfigId, -- 431
			onSelected = function(id) -- 432
				if disposed or not host.parent then -- 432
					return -- 433
				end -- 433
				llmConfigs = services.getLLMConfigSummaries() -- 434
				selectedLLMConfigId = id -- 435
				voiceEnabled = getVoiceKey() ~= nil -- 436
				needsLLMSetup = #llmConfigs == 0 -- 437
				____error = "" -- 438
				render() -- 439
			end, -- 432
			onClose = function() -- 441
				if not disposed and host.parent then -- 441
					render() -- 442
				end -- 442
			end -- 441
		}) -- 441
	end -- 423
	local function changeWorkMode(workMode) -- 446
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 446
			return -- 447
		end -- 447
		refresh() -- 448
		if sessionId == 0 then -- 448
			draftWorkMode = workMode -- 450
			render() -- 451
			return -- 452
		end -- 452
		if not canSubmit() or not detail.success then -- 452
			return -- 454
		end -- 454
		if resolveRemixWorkMode(detail.session) == workMode then -- 454
			return -- 455
		end -- 455
		local result = services.setWorkMode(sessionId, workMode) -- 456
		____error = result.success and "" or (result.message or (zh and "切换模式失败" or "Could not change mode")) -- 457
		refresh() -- 458
		render() -- 459
	end -- 446
	send = function() -- 461
		if editingTitle then -- 461
			return -- 462
		end -- 462
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 462
			return -- 463
		end -- 463
		refresh() -- 464
		if not canSubmit() or promptInput.isComposing() then -- 464
			return -- 465
		end -- 465
		local workMode = detail.success and resolveRemixWorkMode(detail.session) or draftWorkMode -- 466
		local text = (string.match(draft, "^%s*(.-)%s*$")) or "" -- 469
		if text == "" then -- 469
			return -- 470
		end -- 470
		local config = resolveLLMConfig() -- 471
		if not config.success then -- 471
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 473
			render() -- 474
			configureLLM() -- 475
			return -- 476
		end -- 476
		if pendingProject then -- 476
			local project = options.createProject() -- 479
			if not project.success then -- 479
				____error = project.error == "target-existed" and (zh and "已有同名项目，请修改顶部名称后重试" or "Name already exists. Edit the title and try again.") or (zh and "创建项目失败，请检查名称后重试" or "Could not create the project. Check the name and try again.") -- 481
				render() -- 484
				return -- 485
			end -- 485
			options.entry.id = project.entry.id -- 487
			options.entry.title = project.entry.title -- 488
			options.entry.workDir = project.entry.workDir -- 489
			options.entry.fileName = project.entry.fileName -- 490
			pendingProject = false -- 491
			local ____opt_16 = options.onProjectChanged -- 491
			if ____opt_16 ~= nil then -- 491
				____opt_16(options.entry) -- 492
			end -- 492
		end -- 492
		if sessionId == 0 then -- 492
			local session = services.createSession(options.entry.workDir or "", options.entry.title) -- 495
			if not session.success then -- 495
				____error = session.message -- 497
				render() -- 498
				return -- 499
			end -- 499
			sessionId = session.session.id -- 501
		end -- 501
		selectedLLMConfigId = config.id -- 503
		local result = services.sendPrompt( -- 504
			sessionId, -- 504
			text, -- 504
			nil, -- 504
			workMode, -- 504
			config.id, -- 504
			config.config -- 504
		) -- 504
		if not result.success then -- 504
			____error = result.message -- 505
		else -- 505
			taskLLMConfigId = config.id -- 507
			draft = "" -- 508
			____error = "" -- 509
		end -- 509
		refresh() -- 511
		render() -- 512
	end -- 461
	local function continueTask() -- 514
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 514
			return -- 515
		end -- 515
		refresh() -- 516
		if not detail.success or hasActiveTask() or detail.session.currentTaskStatus ~= "FAILED" and detail.session.currentTaskStatus ~= "STOPPED" or detail.session.currentTaskId == nil then -- 516
			return -- 523
		end -- 523
		local config = resolveLLMConfig() -- 524
		if not config.success then -- 524
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 526
			render() -- 527
			configureLLM() -- 528
			return -- 529
		end -- 529
		if not services.continuePrompt then -- 529
			____error = zh and "当前版本不支持继续会话" or "Continuing this session is unavailable" -- 532
			render() -- 533
			return -- 534
		end -- 534
		selectedLLMConfigId = config.id -- 536
		local result = services.continuePrompt(sessionId, nil, config.id) -- 537
		____error = result.success and "" or result.message -- 538
		if result.success then -- 538
			taskLLMConfigId = config.id -- 540
			stopRequested = false -- 541
		end -- 541
		refresh() -- 543
		render() -- 544
	end -- 514
	local function startDevelopment() -- 546
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 546
			return -- 547
		end -- 547
		refresh() -- 548
		if not detail.success or hasActiveTask() or detail.session.workMode ~= "plan" or not detail.hasActivePlan then -- 548
			return -- 549
		end -- 549
		local modeResult = services.setWorkMode(sessionId, "code") -- 550
		if not modeResult.success then -- 550
			____error = modeResult.message or (zh and "切换执行模式失败" or "Could not switch to Code mode") -- 552
			render() -- 553
			return -- 554
		end -- 554
		local config = resolveLLMConfig() -- 556
		if not config.success then -- 556
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 558
			refresh() -- 559
			render() -- 560
			configureLLM() -- 561
			return -- 562
		end -- 562
		selectedLLMConfigId = config.id -- 564
		local prompt = zh and "请读取 .agent/plan/PLAN.md 和 PROGRESS.md，从当前方案的下一未完成步骤开始开发，并持续更新进度文档。" or "Read .agent/plan/PLAN.md and PROGRESS.md, start from the next unfinished step in the current plan, and keep the progress document updated." -- 565
		local result = services.sendPrompt( -- 568
			sessionId, -- 568
			prompt, -- 568
			nil, -- 568
			"code", -- 568
			config.id, -- 568
			config.config -- 568
		) -- 568
		____error = result.success and "" or result.message -- 569
		if result.success then -- 569
			taskLLMConfigId = config.id -- 570
		end -- 570
		refresh() -- 571
		render() -- 572
	end -- 546
	getTranscriptActions = function() -- 574
		if not detail.success or not hasTranscriptContent() or hasActiveTask() or __TS__ArrayEvery( -- 574
			detail.messages, -- 575
			function(____, message) return message.role ~= "assistant" end -- 575
		) then -- 575
			return {} -- 576
		end -- 576
		local actions = {} -- 577
		if (detail.session.currentTaskStatus == "FAILED" or detail.session.currentTaskStatus == "STOPPED") and detail.session.currentTaskId ~= nil then -- 577
			actions[#actions + 1] = {id = "continue", text = zh and "继续" or "Continue", onTapped = continueTask} -- 582
		end -- 582
		if detail.session.kind == "main" and detail.session.workMode == "plan" and detail.hasActivePlan then -- 582
			actions[#actions + 1] = {id = "start-development", text = zh and "开始开发" or "Start development", primary = true, onTapped = startDevelopment} -- 584
		end -- 584
		return actions -- 585
	end -- 574
	local function stop() -- 587
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 587
			return -- 588
		end -- 588
		refresh() -- 589
		if not hasActiveTask() or not detail.success or detail.session.currentTaskFinalizing or stopRequested then -- 589
			return -- 591
		end -- 591
		local result = services.stopSessionTask(sessionId) -- 592
		if (result and result.success) == false then -- 592
			____error = result.message or (zh and "停止失败" or "Could not stop") -- 593
		else -- 593
			stopRequested = true -- 595
			____error = "" -- 596
		end -- 596
		refresh() -- 598
		render() -- 599
	end -- 587
	local function advanceQuestionnaire(skipCurrent) -- 601
		if skipCurrent == nil then -- 601
			skipCurrent = false -- 601
		end -- 601
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 601
			return -- 602
		end -- 602
		if not detail.success or not detail.pendingQuestionnaire then -- 602
			return -- 603
		end -- 603
		local pending = detail.pendingQuestionnaire -- 604
		local questions = pending.schema.questions -- 605
		local question = questions[questionIndex + 1] -- 606
		if question == nil then -- 606
			return -- 607
		end -- 607
		local selected = questionnaireSelections[question.id] or ({}) -- 608
		local text = __TS__StringTrim(questionnaireTexts[question.id] or "") -- 609
		if skipCurrent then -- 609
			if question.required then -- 609
				return -- 611
			end -- 611
			questionnaireSelections[question.id] = {} -- 612
			questionnaireTexts[question.id] = "" -- 613
		elseif not isQuestionAnswered(question, selected, text) then -- 613
			____error = zh and "请先完成当前必答问题" or "Answer the required question first" -- 615
			render() -- 616
			return -- 617
		end -- 617
		if questionIndex + 1 < #questions then -- 617
			questionIndex = questionIndex + 1 -- 620
			____error = "" -- 621
			render() -- 622
			return -- 623
		end -- 623
		local answers = buildQuestionnaireAnswers(questions, questionnaireSelections, questionnaireTexts) -- 625
		if selectedLLMConfigId <= 0 then -- 625
			____error = zh and "没有可用的模型配置" or "No model configuration is available" -- 627
			render() -- 628
			return -- 629
		end -- 629
		local result = services.respondQuestionnaire(sessionId, pending.id, answers, selectedLLMConfigId) -- 631
		if not result.success then -- 631
			____error = result.message -- 632
		else -- 632
			taskLLMConfigId = selectedLLMConfigId -- 634
			____error = "" -- 635
		end -- 635
		refresh() -- 637
		render() -- 638
	end -- 601
	local function goBack() -- 640
		if voice.phase() ~= "idle" then -- 640
			voice.cancel() -- 641
			return -- 641
		end -- 641
		if isMobileLLMOpen() then -- 641
			return -- 642
		end -- 642
		if editingTitle then -- 642
			cancelTitle() -- 644
			return -- 645
		end -- 645
		if packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 645
			return -- 647
		end -- 647
		if detail.success and not canLeaveRemix(detail.session.status) then -- 647
			____error = "" -- 649
			backNoticeUntil = App.runningTime + 3 -- 650
			render() -- 651
			return -- 652
		end -- 652
		blurInput() -- 654
		notifyProjectChanged() -- 655
		host.visible = false -- 656
		host:removeFromParent(true) -- 657
		onBack() -- 658
	end -- 640
	local function canExport() -- 661
		return not hasActiveTask() and hasPreview() -- 661
	end -- 661
	local function openWorkspace(panel) -- 662
		if voice.phase() ~= "idle" or disposed or workspacePanel or packagePanel or not host.visible or HttpServer.wsConnectionCount > 0 then -- 662
			return -- 663
		end -- 663
		blurInput() -- 664
		if editingTitle then -- 664
			cancelTitle() -- 665
		end -- 665
		workspacePanel = startWorkspacePanel({ -- 666
			state = workspaceState, -- 667
			panel = panel, -- 668
			entry = options.entry, -- 669
			getDetail = function() return detail end, -- 670
			isBusy = hasActiveTask, -- 671
			onModel = function() -- 672
				if not disposed and host.parent and host.visible then -- 672
					configureLLM() -- 673
				end -- 673
			end, -- 672
			canExport = canExport, -- 675
			onExport = function() -- 676
				if disposed or not host.parent or not host.visible or not canExport() then -- 676
					return -- 677
				end -- 677
				packagePanel = startPackagePanel({ -- 678
					mode = "share", -- 679
					entry = options.entry, -- 680
					onClosed = function() -- 681
						packagePanel = nil -- 682
					end -- 681
				}) -- 681
			end, -- 676
			onChanged = function(message) -- 686
				if disposed then -- 686
					return -- 687
				end -- 687
				____error = message or "" -- 688
				local ____opt_20 = options.onProjectChanged -- 688
				if ____opt_20 ~= nil then -- 688
					____opt_20(options.entry) -- 689
				end -- 689
				refresh() -- 690
				render() -- 691
			end, -- 686
			onClose = function() -- 693
				workspacePanel = nil -- 694
			end -- 693
		}) -- 693
	end -- 662
	render = function() -- 698
		local oldQuestionOffset = questionScroll and questionScroll.offset.y or 0 -- 699
		questionScroll = nil -- 700
		local visibleError = ____error ~= "" and ____error or (backNoticeUntil > App.runningTime and (zh and "Agent 工作中，请先停止再返回" or "Stop the Agent before going back") or (needsEntryBuild() and (zh and "请先编译项目入口，再试玩。" or "Build the project entry before playing.") or "")) -- 701
		errorLabel = nil -- 711
		voiceMeter = reference() -- 712
		swipeRevision = swipeRevision + 1 -- 714
		swipeDragging = false -- 715
		swipeBackPending = false -- 716
		local layout = (((tostring(App.safeArea.width) .. ":") .. tostring(App.safeArea.height)) .. ":") .. tostring(voice.phase() == "idle") -- 717
		local ____temp_24 -- 718
		if editingTitle and layout == inputLayout then -- 718
			____temp_24 = titleInputNode -- 718
		else -- 718
			____temp_24 = nil -- 718
		end -- 718
		local keptTitleInput = ____temp_24 -- 718
		local restoreTitleFocus = titleInput.isFocused() -- 719
		if keptTitleInput ~= nil then -- 719
			keptTitleInput:removeFromParent(false) -- 720
		end -- 720
		if not keptTitleInput then -- 720
			titleInput.unmount() -- 722
			titleInputNode = nil -- 723
		end -- 723
		local ____temp_29 = voice.phase() == "idle" and layout == inputLayout and not (detail.success and detail.pendingQuestionnaire) -- 727
		if ____temp_29 then -- 727
			local ____opt_27 = inputRef.current -- 727
			____temp_29 = (____opt_27 and ____opt_27.tag) == "remix-input" -- 727
		end -- 727
		local keptInput = ____temp_29 and inputRef.current or nil -- 726
		if keptInput ~= nil then -- 726
			keptInput:removeFromParent(false) -- 730
		end -- 730
		transcript.node:removeFromParent(false) -- 731
		local restoreInputFocus = promptInput.isFocused() -- 732
		if not keptInput then -- 732
			promptInput.unmount() -- 734
			inputRef = reference() -- 735
		end -- 735
		host:removeAllChildren() -- 737
		inputLayout = layout -- 738
		host.scaleX = App.devicePixelRatio -- 739
		host.scaleY = App.devicePixelRatio -- 740
		local ____App_visualSize_32 = App.visualSize -- 741
		local width = ____App_visualSize_32.width -- 741
		local height = ____App_visualSize_32.height -- 741
		local safe = getLayoutArea() -- 742
		local left = safe.x -- 743
		local bottom = safe.y -- 744
		local state = detail.success and detail.session or nil -- 746
		local workMode = state and resolveRemixWorkMode(state) or draftWorkMode -- 747
		local stopping = hasActiveTask() -- 748
		local layoutComposerBottom = 60 -- 749
		local layoutComposerHeight = 54 -- 750
		local toolbarBottom = bottom + 24 -- 751
		local layoutComposerTop = composerTop -- 752
		layoutTranscriptBottom = layoutComposerTop + 12 -- 753
		local contentWidth = safe.width - 32 -- 754
		local voicePhase = voice.phase() -- 755
		local voiceActive = voicePhase ~= "idle" -- 756
		local meterWidth = math.max(24, contentWidth - 152) -- 757
		local voiceLabel = voicePhase == "opening" and (zh and "正在打开麦克风…" or "Opening microphone…") or (voicePhase == "waiting" and (zh and "等待开口…" or "Waiting for speech…") or (voicePhase == "recording" and (zh and "正在收音…" or "Listening…") or (zh and "DeepSeek 正在转写…" or "Transcribing with DeepSeek…"))) -- 758
		local inputWidth = contentWidth - 24 -- 762
		local modeStartX = left + 26 -- 764
		local modeButtonWidth = safe.width < 360 and 36 or 46 -- 765
		local modelX = modeStartX + 2 * modeButtonWidth + 10 -- 766
		local actionsX = left + safe.width - (voiceEnabled and 100 or 60) -- 767
		local ____detail_success_33 -- 769
		if detail.success then -- 769
			____detail_success_33 = detail.pendingQuestionnaire -- 769
		else -- 769
			____detail_success_33 = nil -- 769
		end -- 769
		local questionnaire = ____detail_success_33 -- 769
		local question = questionnaire and questionnaire.schema.questions[questionIndex + 1] -- 770
		local questionPromptWidth = contentWidth - 32 -- 771
		local questionPromptHeight = question and measureWrappedTextHeight(question.prompt, questionPromptWidth, 16) or 0 -- 772
		local questionOptions = question and question.type ~= "text" and __TS__ArraySlice(question.options or ({}), 0, 8) or ({}) -- 773
		local questionAnswerHeight = #questionOptions > 0 and 40 + 43 * (#questionOptions - 1) or 92 -- 774
		local questionCardHeight = math.max(150, safe.height - 188) -- 775
		local questionBodyHeight = 36 + questionPromptHeight + 16 + questionAnswerHeight + 12 -- 776
		local questionAnswerTop = questionBodyHeight - 36 - questionPromptHeight - 16 -- 777
		local questionKey = (tostring(questionnaire and questionnaire.id or 0) .. ":") .. tostring(questionIndex) -- 778
		local questionOffset = questionKey == questionScrollKey and oldQuestionOffset or 0 -- 779
		questionScrollKey = questionKey -- 780
		local questionHasBack = questionIndex > 0 -- 781
		local questionCanSkip = question ~= nil and not question.required -- 782
		local questionActionGap = 8 -- 783
		local questionBackWidth = 76 -- 784
		local questionSkipWidth = 64 -- 785
		local questionSkipX = 16 + (questionHasBack and questionBackWidth + questionActionGap or 0) -- 786
		local questionSubmitX = questionSkipX + (questionCanSkip and questionSkipWidth + questionActionGap or 0) -- 787
		local headerY = getHeaderY(safe) -- 789
		local compactHeaderStatus = useCompactHeaderStatus(safe) -- 790
		compactHeaderStatusActive = compactHeaderStatus -- 791
		local modelMaxWidth = math.max( -- 793
			14, -- 793
			math.min(actionsX - modelX - 8, 180) -- 793
		) -- 793
		local headerBackX = left + 12 -- 795
		local headerTitleWidth = math.max(40, safe.width - 184) -- 796
		local titleMeasure = Label(goTheme.headingFont, 15, true) -- 797
		titleMeasure.text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15) -- 798
		local headerEditX = left + 52 + math.min(headerTitleWidth, titleMeasure.width) + 2 -- 799
		titleMeasure:cleanup() -- 800
		local selectedConfig = __TS__ArrayFind( -- 801
			llmConfigs, -- 801
			function(____, item) return item.id == selectedLLMConfigId end -- 801
		) -- 801
		local switchPending = hasActiveTask() and taskLLMConfigId > 0 and taskLLMConfigId ~= selectedLLMConfigId -- 802
		local modelName = selectedConfig and selectedConfig.name or (zh and "配置 AI" or "Set up AI") -- 803
		local modelText = (switchPending and (zh and "下一轮·" or "Next·") or "") .. modelName -- 804
		local modelLabel = modelMaxWidth >= 40 and ellipsizeSingleLine(modelText, modelMaxWidth - 31, 12) or "" -- 805
		local modelMeasure = Label(fontName, 12, true) -- 806
		modelMeasure.text = modelLabel -- 807
		local modelButtonWidth = math.min( -- 808
			modelMaxWidth, -- 808
			math.max( -- 808
				36, -- 808
				math.ceil(modelMeasure.width) + 31 -- 808
			) -- 808
		) -- 808
		modelMeasure:cleanup() -- 809
		local swipeStart = Vec2.zero -- 811
		local swipeAxis = "none" -- 812
		local pageRef = reference() -- 813
		local hitsTranscriptButton -- 814
		hitsTranscriptButton = function(node, world) -- 814
			if not node.visible then -- 814
				return false -- 815
			end -- 815
			if node.tag == "remix-copy" or node.tag == "remix-latest" or node.tag == "remix-action-continue" or node.tag == "remix-action-start-development" then -- 815
				local p = node:convertToNodeSpace(world) -- 822
				if p.x >= 0 and p.y >= 0 and p.x <= node.width and p.y <= node.height then -- 822
					return true -- 823
				end -- 823
			end -- 823
			local hit = false -- 825
			node:eachChild(function(child) -- 826
				hit = hitsTranscriptButton(child, world) -- 827
				return hit -- 828
			end) -- 826
			return hit -- 830
		end -- 814
		local ____toNode_86 = toNode -- 832
		local ____React_createElement_85 = React.createElement -- 832
		local ____array_84 = __TS__SparseArrayNew( -- 832
			"node", -- 832
			{ -- 832
				tag = "remix-scene", -- 832
				x = -width / 2, -- 832
				y = -height / 2, -- 832
				width = width, -- 832
				height = height, -- 832
				anchorX = 0, -- 832
				anchorY = 0 -- 832
			}, -- 832
			React.createElement( -- 832
				"node", -- 832
				{ -- 832
					tag = "remix-focus-observer", -- 832
					order = 1000, -- 832
					width = width, -- 832
					height = height, -- 832
					anchorX = 0, -- 832
					anchorY = 0, -- 832
					touchEnabled = true, -- 832
					swallowTouches = false, -- 832
					swallowMouseWheel = false, -- 832
					onTapFilter = function(touch) -- 832
						touch.enabled = false -- 846
						if editingTitle or packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 846
							return -- 848
						end -- 848
						local input = inputRef.current -- 849
						local point = input and input:convertToNodeSpace(touch.worldLocation) -- 850
						local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 851
						dismissedComposition = not inside and promptInput.isComposing() -- 852
						if not inside then -- 852
							blurInput() -- 853
						end -- 853
						if not inside and not questionnaire and touch.first ~= false and touch.location.y >= bottom + layoutTranscriptBottom and touch.location.y < bottom + safe.height - 64 and not hitsTranscriptButton(transcript.node, touch.worldLocation) then -- 853
							touch.enabled = true -- 863
						end -- 863
					end, -- 845
					onTapBegan = function(touch) -- 845
						swipeStart = touch.location -- 867
						swipeAxis = "none" -- 868
						swipeDragging = false -- 869
						swipeLastMotion = App.runningTime -- 870
						local ____opt_42 = pageRef.current -- 870
						if ____opt_42 ~= nil then -- 870
							____opt_42:stopAllActions() -- 871
						end -- 871
					end, -- 866
					onTapMoved = function(touch) -- 866
						swipeLastMotion = App.runningTime -- 874
						local delta = touch.location:sub(swipeStart) -- 875
						if swipeAxis == "none" and math.max( -- 875
							math.abs(delta.x), -- 876
							math.abs(delta.y) -- 876
						) >= 12 then -- 876
							swipeAxis = math.abs(delta.x) > math.abs(delta.y) * 1.2 and "horizontal" or "vertical" -- 877
						end -- 877
						swipeDragging = swipeAxis == "horizontal" -- 879
						if pageRef.current and swipeDragging then -- 879
							pageRef.current.x = math.min(0, delta.x) * 0.18 -- 881
						end -- 881
					end, -- 873
					onTapEnded = function(touch) -- 873
						swipeLastMotion = App.runningTime -- 884
						local delta = touch.location:sub(swipeStart) -- 885
						swipeDragging = false -- 886
						if swipeBackPending then -- 886
							return -- 887
						end -- 887
						local requested = swipeAxis ~= "vertical" and resolveFeedGesture(delta.x, delta.y, safe.width, safe.height) == "play" -- 888
						local leaving = requested and (not detail.success or canLeaveRemix(detail.session.status)) -- 889
						local page = pageRef.current -- 890
						if not page or not requested and page.x == 0 then -- 890
							return -- 891
						end -- 891
						local duration = (leaving or App.reducedMotion) and 0 or 0.16 -- 892
						local revision = swipeRevision -- 893
						swipeBackPending = true -- 894
						if not leaving then -- 894
							page:perform(Move(duration, page.position, Vec2.zero, Ease.OutQuad)) -- 896
						end -- 896
						thread(function() -- 898
							sleep(duration) -- 899
							if disposed or revision ~= swipeRevision or not host.parent then -- 899
								return -- 900
							end -- 900
							swipeBackPending = false -- 901
							if requested and host.visible and HttpServer.wsConnectionCount == 0 then -- 901
								refresh() -- 903
								goBack() -- 904
							else -- 904
								page.position = Vec2.zero -- 905
							end -- 905
						end) -- 898
					end -- 883
				} -- 883
			), -- 883
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 883
		) -- 883
		local ____React_createElement_83 = React.createElement -- 883
		local ____array_82 = __TS__SparseArrayNew( -- 883
			"node", -- 883
			{tag = "remix-page", ref = pageRef}, -- 883
			React.createElement( -- 883
				"node", -- 883
				{ -- 883
					tag = "remix-back", -- 883
					x = headerBackX, -- 883
					y = headerY, -- 883
					width = 32, -- 883
					height = 44, -- 883
					anchorX = 0, -- 883
					anchorY = 0, -- 883
					touchEnabled = true, -- 883
					swallowTouches = true, -- 883
					onMount = pressFeedback, -- 883
					onTapped = goBack -- 883
				}, -- 883
				React.createElement(GoIcon, {name = "back", x = 4, y = 12, size = 20}) -- 883
			) -- 883
		) -- 883
		local ____temp_44 -- 926
		if not editingTitle then -- 926
			____temp_44 = React.createElement( -- 926
				"clip-node", -- 926
				{ -- 926
					x = left + 52, -- 926
					y = headerY, -- 926
					width = headerTitleWidth, -- 926
					height = 44, -- 926
					anchorX = 0, -- 926
					anchorY = 0, -- 926
					stencil = React.createElement( -- 926
						"draw-node", -- 926
						{x = headerTitleWidth / 2, y = 22}, -- 926
						React.createElement("rect-shape", {width = headerTitleWidth, height = 44, fillColor = 4294967295}) -- 926
					) -- 926
				}, -- 926
				React.createElement( -- 926
					"label", -- 926
					{ -- 926
						tag = "remix-title", -- 926
						x = 0, -- 926
						y = 29, -- 926
						anchorX = 0, -- 926
						fontName = goTheme.headingFont, -- 926
						fontSize = 15, -- 926
						text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15), -- 926
						color3 = goTheme.text, -- 926
						alignment = "Left" -- 926
					} -- 926
				), -- 926
				React.createElement("label", { -- 926
					tag = "remix-status-text", -- 926
					x = 0, -- 926
					y = 10, -- 926
					anchorX = 0, -- 926
					fontName = fontName, -- 926
					fontSize = 10, -- 926
					text = questionnaire and (zh and "等待你的回答" or "Waiting for your answer") or (stopping and (zh and "Dora 正在创作…" or "Dora is working…") or (zh and (pendingProject and "新项目" or "已保存到本地") or (pendingProject and "New project" or "Saved locally"))), -- 926
					color3 = goTheme.muted, -- 926
					alignment = "Left" -- 926
				}) -- 926
			) -- 926
		else -- 926
			____temp_44 = nil -- 979
		end -- 979
		__TS__SparseArrayPush(____array_82, ____temp_44) -- 979
		local ____temp_45 -- 980
		if not editingTitle then -- 980
			____temp_45 = React.createElement( -- 980
				ActionButton, -- 981
				{ -- 981
					tag = "remix-play", -- 981
					x = left + safe.width - 92, -- 981
					y = headerY + 8, -- 981
					width = 70, -- 981
					height = 32, -- 981
					text = "GO!", -- 981
					primary = true, -- 981
					disabled = voiceActive or stopping or not hasPreview(), -- 981
					onTapped = function() -- 981
						refresh() -- 991
						if voice.phase() ~= "idle" or not host.visible or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 or workspacePanel or hasActiveTask() or HttpServer.wsConnectionCount > 0 or not hasPreview() then -- 991
							return -- 1001
						end -- 1001
						blurInput() -- 1002
						notifyProjectChanged() -- 1003
						host.visible = false -- 1004
						onPlay(options.entry) -- 1005
					end -- 990
				} -- 990
			) -- 990
		else -- 990
			____temp_45 = nil -- 1008
		end -- 1008
		__TS__SparseArrayPush(____array_82, ____temp_45) -- 1008
		local ____temp_50 -- 1009
		if not editingTitle then -- 1009
			____temp_50 = React.createElement( -- 1009
				"node", -- 1009
				{ -- 1009
					tag = "remix-title-edit", -- 1009
					x = headerEditX, -- 1009
					y = headerY + 11, -- 1009
					width = 32, -- 1009
					height = 36, -- 1009
					anchorX = 0, -- 1009
					anchorY = 0, -- 1009
					touchEnabled = true, -- 1009
					swallowTouches = true, -- 1009
					onMount = pressFeedback, -- 1009
					onTapped = function() -- 1009
						if voice.phase() ~= "idle" or not host.visible or workspacePanel or packagePanel or isMobileLLMOpen() or HttpServer.wsConnectionCount > 0 then -- 1009
							return -- 1022
						end -- 1022
						blurInput() -- 1023
						titleDraft = options.entry.title -- 1024
						titleError = "" -- 1025
						editingTitle = true -- 1026
						render() -- 1027
						titleInput.deferFocus() -- 1028
					end -- 1021
				}, -- 1021
				React.createElement(GoIcon, {name = "edit", x = 8, y = 10, size = 16}) -- 1021
			) -- 1021
		else -- 1021
			local ____React_createElement_49 = React.createElement -- 1021
			local ____temp_46 -- 1035
			if not keptTitleInput then -- 1035
				____temp_46 = React.createElement( -- 1035
					"node", -- 1035
					{ -- 1035
						tag = "remix-title-input", -- 1035
						x = left + 52, -- 1035
						y = headerY + 7, -- 1035
						width = safe.width - 152, -- 1035
						height = 36, -- 1035
						anchorX = 0, -- 1035
						anchorY = 0, -- 1035
						onMount = function(node) -- 1035
							titleInputNode = node -- 1045
							titleInput.mount(node) -- 1046
						end -- 1044
					} -- 1044
				) -- 1044
			else -- 1044
				____temp_46 = nil -- 1049
			end -- 1049
			local ____TS__ArrayMap_result_48 = __TS__ArrayMap( -- 1050
				{false, true}, -- 1050
				function(____, confirm) return React.createElement( -- 1050
					"node", -- 1050
					{ -- 1050
						tag = confirm and "remix-title-confirm" or "remix-title-cancel", -- 1050
						x = left + safe.width - (confirm and 50 or 90), -- 1050
						y = headerY + 7, -- 1050
						width = 36, -- 1050
						height = 36, -- 1050
						anchorX = 0, -- 1050
						anchorY = 0, -- 1050
						touchEnabled = true, -- 1050
						swallowTouches = true, -- 1050
						onMount = pressFeedback, -- 1050
						onTapped = confirm and confirmTitle or cancelTitle -- 1050
					}, -- 1050
					React.createElement(RoundedSurface, {width = 36, height = 36, radius = 10, fillColor = confirm and goTheme.brand or goTheme.panelRaised}), -- 1050
					React.createElement(GoIcon, { -- 1050
						name = confirm and "check" or "close", -- 1050
						color = confirm and goTheme.onAccent or goTheme.buttonText, -- 1050
						x = 9, -- 1050
						y = 9, -- 1050
						size = 18 -- 1050
					}) -- 1050
				) end -- 1050
			) -- 1050
			local ____temp_47 -- 1068
			if titleError ~= "" then -- 1068
				____temp_47 = React.createElement("label", { -- 1068
					x = left + 52, -- 1068
					y = headerY, -- 1068
					anchorX = 0, -- 1068
					fontName = fontName, -- 1068
					fontSize = 10, -- 1068
					text = titleError, -- 1068
					color3 = goTheme.danger -- 1068
				}) -- 1068
			else -- 1068
				____temp_47 = nil -- 1070
			end -- 1070
			____temp_50 = ____React_createElement_49( -- 1033
				"node", -- 1033
				nil, -- 1033
				____temp_46, -- 1033
				____TS__ArrayMap_result_48, -- 1050
				____temp_47 -- 1050
			) -- 1050
		end -- 1050
		__TS__SparseArrayPush( -- 1050
			____array_82, -- 1050
			____temp_50, -- 1050
			React.createElement(RoundedSurface, { -- 1050
				x = left + 22, -- 1050
				y = headerY - 36, -- 1050
				width = safe.width - 44, -- 1050
				height = 0.6, -- 1050
				radius = 0, -- 1050
				fillColor = goTheme.border -- 1050
			}), -- 1050
			React.createElement( -- 1050
				"node", -- 1050
				{y = headerY - 34}, -- 1050
				__TS__ArrayMap( -- 1075
					{"files", "changes", "logs", "settings"}, -- 1075
					function(____, name, i) return React.createElement( -- 1075
						"node", -- 1075
						{ -- 1075
							tag = "remix-tool-" .. name, -- 1075
							x = left + 22 + i * 68, -- 1075
							width = 62, -- 1075
							height = 30, -- 1075
							anchorX = 0, -- 1075
							anchorY = 0, -- 1075
							touchEnabled = true, -- 1075
							swallowTouches = true, -- 1075
							onMount = pressFeedback, -- 1075
							onTapped = function() return openWorkspace(name) end -- 1075
						}, -- 1075
						React.createElement(GoIcon, {name = name, x = 4, y = 7.5, size = 15}), -- 1075
						React.createElement("label", { -- 1075
							x = 24, -- 1075
							y = 15, -- 1075
							anchorX = 0, -- 1075
							fontName = fontName, -- 1075
							fontSize = 11, -- 1075
							text = zh and ({"文件", "修改", "日志", "设置"})[i + 1] or ({"Files", "Changes", "Logs", "Settings"})[i + 1], -- 1075
							color3 = goTheme.muted, -- 1075
							alignment = "Left" -- 1075
						}) -- 1075
					) end -- 1075
				) -- 1075
			) -- 1075
		) -- 1075
		local ____temp_51 -- 1102
		if not hasTranscriptContent() and not questionnaire then -- 1102
			____temp_51 = React.createElement( -- 1102
				"node", -- 1102
				{tag = "remix-welcome", x = left + safe.width / 2, y = bottom + layoutTranscriptBottom + (safe.height - 112 - layoutTranscriptBottom) / 2}, -- 1102
				React.createElement( -- 1102
					"clip-node", -- 1102
					{ -- 1102
						x = -29, -- 1102
						y = 7, -- 1102
						width = 58, -- 1102
						height = 58, -- 1102
						anchorX = 0, -- 1102
						anchorY = 0, -- 1102
						stencil = React.createElement(RoundedStencil, {width = 58, height = 58, radius = 14}) -- 1102
					}, -- 1102
					React.createElement("sprite", { -- 1102
						file = "Image/GoUI/mascot.png", -- 1102
						x = 29, -- 1102
						y = 29, -- 1102
						scaleX = 58 / 128, -- 1102
						scaleY = 58 / 128 -- 1102
					}) -- 1102
				), -- 1102
				React.createElement("label", { -- 1102
					x = 0, -- 1102
					y = -12, -- 1102
					fontName = fontName, -- 1102
					fontSize = 21, -- 1102
					text = zh and "从一个想法开始" or "Start with an idea", -- 1102
					color3 = goTheme.text -- 1102
				}), -- 1102
				React.createElement("label", { -- 1102
					x = 0, -- 1102
					y = -47, -- 1102
					fontName = fontName, -- 1102
					fontSize = 13, -- 1102
					text = zh and "你想做一款什么样的游戏？" or "What would you like to create?", -- 1102
					color3 = goTheme.muted -- 1102
				}) -- 1102
			) -- 1102
		else -- 1102
			____temp_51 = nil -- 1136
		end -- 1136
		__TS__SparseArrayPush(____array_82, ____temp_51) -- 1136
		local ____temp_60 -- 1137
		if questionnaire and question then -- 1137
			local ____React_createElement_59 = React.createElement -- 1137
			local ____array_58 = __TS__SparseArrayNew( -- 1137
				"node", -- 1137
				{ -- 1137
					tag = "remix-questionnaire", -- 1137
					x = left + 16, -- 1137
					y = bottom + 72, -- 1137
					width = contentWidth, -- 1137
					height = questionCardHeight, -- 1137
					anchorX = 0, -- 1137
					anchorY = 0 -- 1137
				}, -- 1137
				React.createElement(RoundedSurface, { -- 1137
					width = contentWidth, -- 1137
					height = questionCardHeight, -- 1137
					radius = 20, -- 1137
					topColor = goTheme.panel, -- 1137
					bottomColor = goTheme.panel, -- 1137
					borderWidth = 1, -- 1137
					borderColor = goTheme.border, -- 1137
					shadow = true -- 1137
				}), -- 1137
				React.createElement( -- 1137
					"custom-node", -- 1137
					{onCreate = function() -- 1137
						local viewportHeight = questionCardHeight - 72 -- 1159
						local scroll = ScrollArea({ -- 1160
							width = contentWidth - 32, -- 1161
							height = viewportHeight, -- 1162
							paddingX = 0, -- 1163
							paddingY = 0, -- 1164
							scrollBar = false -- 1165
						}) -- 1165
						scroll.tag = "remix-question-scroll" -- 1170
						questionMaxOffset = math.max(0, questionBodyHeight - viewportHeight) -- 1171
						scroll.position = Vec2(contentWidth / 2, 60 + viewportHeight / 2) -- 1172
						local body = toNode(React.createElement( -- 1173
							"node", -- 1173
							{ -- 1173
								width = contentWidth - 32, -- 1173
								height = questionBodyHeight, -- 1173
								x = 0, -- 1173
								y = viewportHeight, -- 1173
								anchorX = 0, -- 1173
								anchorY = 1 -- 1173
							}, -- 1173
							React.createElement( -- 1173
								"label", -- 1173
								{ -- 1173
									x = 0, -- 1173
									y = questionBodyHeight - 8, -- 1173
									anchorX = 0, -- 1173
									anchorY = 1, -- 1173
									fontName = fontName, -- 1173
									fontSize = 12, -- 1173
									text = (((tostring(questionIndex + 1) .. " / ") .. tostring(#questionnaire.schema.questions)) .. " · ") .. questionnaire.schema.title, -- 1173
									textWidth = contentWidth - 32, -- 1173
									alignment = "Left", -- 1173
									color3 = goTheme.brand -- 1173
								} -- 1173
							), -- 1173
							React.createElement("label", { -- 1173
								tag = "remix-question-prompt", -- 1173
								x = 0, -- 1173
								y = questionBodyHeight - 36, -- 1173
								anchorX = 0, -- 1173
								anchorY = 1, -- 1173
								fontName = fontName, -- 1173
								fontSize = 16, -- 1173
								text = question.prompt, -- 1173
								textWidth = questionPromptWidth, -- 1173
								alignment = "Left", -- 1173
								color3 = goTheme.text -- 1173
							}), -- 1173
							question.type ~= "text" and __TS__ArrayMap( -- 1200
								questionOptions, -- 1201
								function(____, option, optionIndex) return React.createElement( -- 1201
									ChoiceButton, -- 1202
									{ -- 1202
										tag = (("remix-question-" .. question.id) .. "-option-") .. option.id, -- 1202
										x = 0, -- 1202
										y = questionAnswerTop - 40 - optionIndex * 43, -- 1202
										width = contentWidth - 32, -- 1202
										text = option.label .. (option.recommended and (zh and "（推荐）" or " (recommended)") or ""), -- 1202
										selected = __TS__ArrayIndexOf(questionnaireSelections[question.id] or ({}), option.id) >= 0, -- 1202
										onTapped = function() -- 1202
											local selected = questionnaireSelections[question.id] or ({}) -- 1210
											local ____question_id_55 = question.id -- 1211
											local ____temp_54 -- 1212
											if question.type == "single_choice" then -- 1212
												____temp_54 = {option.id} -- 1213
											else -- 1213
												local ____temp_53 -- 1214
												if __TS__ArrayIndexOf(selected, option.id) >= 0 then -- 1214
													____temp_53 = __TS__ArrayFilter( -- 1215
														selected, -- 1215
														function(____, id) return id ~= option.id end -- 1215
													) -- 1215
												else -- 1215
													local ____array_52 = __TS__SparseArrayNew(table.unpack(selected)) -- 1215
													__TS__SparseArrayPush(____array_52, option.id) -- 1215
													____temp_53 = {__TS__SparseArraySpread(____array_52)} -- 1216
												end -- 1216
												____temp_54 = ____temp_53 -- 1214
											end -- 1214
											questionnaireSelections[____question_id_55] = ____temp_54 -- 1211
											render() -- 1217
										end -- 1209
									} -- 1209
								) end -- 1209
							) or React.createElement("node", { -- 1209
								tag = "remix-question-input", -- 1209
								ref = inputRef, -- 1209
								x = 0, -- 1209
								y = questionAnswerTop - 92, -- 1209
								width = contentWidth - 32, -- 1209
								height = 92, -- 1209
								anchorX = 0, -- 1209
								anchorY = 0, -- 1209
								onMount = promptInput.mount -- 1209
							}) -- 1209
						)) -- 1209
						if body then -- 1209
							scroll.view:addChild(body) -- 1236
						end -- 1236
						scroll:resetSize(contentWidth - 32, viewportHeight, contentWidth - 32, questionBodyHeight) -- 1237
						scroll.offset = Vec2( -- 1238
							0, -- 1238
							math.max( -- 1238
								0, -- 1238
								math.min(questionOffset, questionBodyHeight - viewportHeight) -- 1238
							) -- 1238
						) -- 1238
						scroll.view:moveAndCullItems(Vec2.zero) -- 1239
						questionScroll = scroll -- 1240
						return scroll -- 1241
					end} -- 1158
				) -- 1158
			) -- 1158
			local ____questionHasBack_56 -- 1245
			if questionHasBack then -- 1245
				____questionHasBack_56 = React.createElement( -- 1245
					ActionButton, -- 1246
					{ -- 1246
						tag = "remix-question-back", -- 1246
						x = 16, -- 1246
						y = 12, -- 1246
						width = questionBackWidth, -- 1246
						text = zh and "上一步" or "Back", -- 1246
						onTapped = function() -- 1246
							questionIndex = questionIndex - 1 -- 1253
							render() -- 1254
						end -- 1252
					} -- 1252
				) -- 1252
			else -- 1252
				____questionHasBack_56 = nil -- 1257
			end -- 1257
			__TS__SparseArrayPush(____array_58, ____questionHasBack_56) -- 1257
			local ____questionCanSkip_57 -- 1258
			if questionCanSkip then -- 1258
				____questionCanSkip_57 = React.createElement( -- 1258
					ActionButton, -- 1259
					{ -- 1259
						tag = "remix-question-skip", -- 1259
						x = questionSkipX, -- 1259
						y = 12, -- 1259
						width = questionSkipWidth, -- 1259
						text = zh and "跳过" or "Skip", -- 1259
						onTapped = function() return advanceQuestionnaire(true) end -- 1259
					} -- 1259
				) -- 1259
			else -- 1259
				____questionCanSkip_57 = nil -- 1267
			end -- 1267
			__TS__SparseArrayPush( -- 1267
				____array_58, -- 1267
				____questionCanSkip_57, -- 1267
				React.createElement( -- 1267
					ActionButton, -- 1268
					{ -- 1268
						tag = "remix-question-submit", -- 1268
						x = questionSubmitX, -- 1268
						y = 12, -- 1268
						width = contentWidth - questionSubmitX - 16, -- 1268
						text = questionIndex + 1 == #questionnaire.schema.questions and (zh and "提交回答" or "Submit") or (zh and "下一步" or "Next"), -- 1268
						primary = true, -- 1268
						onTapped = function() -- 1268
							if not dismissedComposition then -- 1268
								advanceQuestionnaire() -- 1276
							end -- 1276
							dismissedComposition = false -- 1277
						end -- 1275
					} -- 1275
				) -- 1275
			) -- 1275
			____temp_60 = ____React_createElement_59(__TS__SparseArraySpread(____array_58)) -- 1137
		else -- 1137
			____temp_60 = nil -- 1281
		end -- 1281
		__TS__SparseArrayPush(____array_82, ____temp_60) -- 1281
		local ____temp_61 -- 1282
		if visibleError ~= "" then -- 1282
			____temp_61 = React.createElement( -- 1282
				"label", -- 1282
				{ -- 1282
					tag = "remix-error", -- 1282
					x = left + 20, -- 1282
					y = bottom + (questionnaire and 58 or layoutComposerTop + composerGap), -- 1282
					anchorX = 0, -- 1282
					anchorY = 0, -- 1282
					fontName = fontName, -- 1282
					fontSize = 13, -- 1282
					text = visibleError, -- 1282
					textWidth = contentWidth, -- 1282
					alignment = "Left", -- 1282
					color3 = goTheme.danger, -- 1282
					onMount = function(label) -- 1282
						errorLabel = label -- 1296
					end -- 1295
				} -- 1295
			) -- 1295
		else -- 1295
			____temp_61 = nil -- 1299
		end -- 1299
		__TS__SparseArrayPush(____array_82, ____temp_61) -- 1299
		local ____temp_65 -- 1300
		if questionnaire == nil and voiceActive then -- 1300
			local ____React_createElement_64 = React.createElement -- 1300
			local ____array_63 = __TS__SparseArrayNew( -- 1300
				"node", -- 1300
				nil, -- 1300
				React.createElement(ActionButton, { -- 1300
					tag = "remix-voice-cancel", -- 1300
					x = left + 16, -- 1300
					y = bottom + 64, -- 1300
					width = 64, -- 1300
					height = 40, -- 1300
					text = zh and "取消" or "Cancel", -- 1300
					onTapped = voice.cancel -- 1300
				}), -- 1300
				React.createElement( -- 1300
					"label", -- 1300
					{ -- 1300
						x = left + 16 + contentWidth / 2, -- 1300
						y = bottom + 90, -- 1300
						fontName = fontName, -- 1300
						fontSize = 13, -- 1300
						text = ellipsizeSingleLine(voiceLabel, meterWidth, 13), -- 1300
						color3 = goTheme.buttonText -- 1300
					} -- 1300
				), -- 1300
				React.createElement( -- 1300
					"node", -- 1300
					{x = left + 16 + (contentWidth - meterWidth) / 2, y = bottom + 75}, -- 1300
					React.createElement( -- 1300
						"draw-node", -- 1300
						nil, -- 1300
						React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.border}) -- 1300
					), -- 1300
					React.createElement( -- 1300
						"node", -- 1300
						{tag = "remix-voice-level", ref = voiceMeter, scaleX = displayedVoiceLevel, visible = displayedVoiceLevel > 0}, -- 1300
						React.createElement( -- 1300
							"draw-node", -- 1300
							nil, -- 1300
							React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.brand}) -- 1300
						) -- 1300
					) -- 1300
				) -- 1300
			) -- 1300
			local ____temp_62 -- 1311
			if voicePhase == "waiting" or voicePhase == "recording" then -- 1311
				____temp_62 = React.createElement(ActionButton, { -- 1311
					tag = "remix-voice-finish", -- 1311
					x = left + 16 + contentWidth - 64, -- 1311
					y = bottom + 64, -- 1311
					width = 64, -- 1311
					height = 40, -- 1311
					text = zh and "完成" or "Done", -- 1311
					onTapped = voice.finish -- 1311
				}) -- 1311
			else -- 1311
				____temp_62 = nil -- 1313
			end -- 1313
			__TS__SparseArrayPush(____array_63, ____temp_62) -- 1313
			____temp_65 = ____React_createElement_64(__TS__SparseArraySpread(____array_63)) -- 1313
		else -- 1313
			____temp_65 = nil -- 1314
		end -- 1314
		__TS__SparseArrayPush(____array_82, ____temp_65) -- 1314
		local ____temp_69 -- 1315
		if questionnaire == nil and not voiceActive then -- 1315
			local ____React_createElement_68 = React.createElement -- 1315
			local ____array_67 = __TS__SparseArrayNew( -- 1315
				"node", -- 1315
				nil, -- 1315
				React.createElement(RoundedSurface, { -- 1315
					x = left + 16, -- 1315
					y = bottom + 16, -- 1315
					width = contentWidth, -- 1315
					height = layoutComposerTop - 16, -- 1315
					radius = 18, -- 1315
					fillColor = goTheme.panel, -- 1315
					borderWidth = 1, -- 1315
					borderColor = goTheme.border -- 1315
				}), -- 1315
				React.createElement(RoundedSurface, { -- 1315
					x = modeStartX - 2, -- 1315
					y = toolbarBottom + 1, -- 1315
					width = 2 * modeButtonWidth + 6, -- 1315
					height = 30, -- 1315
					radius = 7, -- 1315
					fillColor = goTheme.panelRaised -- 1315
				}), -- 1315
				React.createElement( -- 1315
					MobileButton, -- 1328
					{ -- 1328
						tag = "remix-mode-code", -- 1328
						x = modeStartX, -- 1328
						y = toolbarBottom + 3, -- 1328
						width = modeButtonWidth, -- 1328
						height = 26, -- 1328
						fontSize = 11, -- 1328
						text = zh and "执行" or "Code", -- 1328
						segmented = true, -- 1328
						selected = workMode == "code", -- 1328
						disabled = not canSubmit(), -- 1328
						onTapped = function() return changeWorkMode("code") end -- 1328
					} -- 1328
				), -- 1328
				React.createElement( -- 1328
					MobileButton, -- 1341
					{ -- 1341
						tag = "remix-mode-plan", -- 1341
						x = modeStartX + modeButtonWidth + 2, -- 1341
						y = toolbarBottom + 3, -- 1341
						width = modeButtonWidth, -- 1341
						height = 26, -- 1341
						fontSize = 11, -- 1341
						text = zh and "计划" or "Plan", -- 1341
						segmented = true, -- 1341
						selected = workMode == "plan", -- 1341
						disabled = not canSubmit(), -- 1341
						onTapped = function() return changeWorkMode("plan") end -- 1341
					} -- 1341
				) -- 1341
			) -- 1341
			local ____temp_66 -- 1354
			if not keptInput then -- 1354
				____temp_66 = React.createElement("node", { -- 1354
					tag = "remix-input", -- 1354
					ref = inputRef, -- 1354
					x = left + 28, -- 1354
					y = bottom + layoutComposerBottom, -- 1354
					width = inputWidth, -- 1354
					height = layoutComposerHeight, -- 1354
					anchorX = 0, -- 1354
					anchorY = 0, -- 1354
					onMount = promptInput.mount -- 1354
				}) -- 1354
			else -- 1354
				____temp_66 = nil -- 1366
			end -- 1366
			__TS__SparseArrayPush( -- 1366
				____array_67, -- 1366
				____temp_66, -- 1366
				React.createElement( -- 1366
					"node", -- 1366
					{ -- 1366
						tag = "remix-model-config", -- 1366
						x = modelX, -- 1366
						y = toolbarBottom + 1, -- 1366
						width = modelButtonWidth, -- 1366
						height = 30, -- 1366
						anchorX = 0, -- 1366
						anchorY = 0, -- 1366
						touchEnabled = true, -- 1366
						swallowTouches = true, -- 1366
						onMount = pressFeedback, -- 1366
						onTapped = configureLLM -- 1366
					}, -- 1366
					React.createElement(RoundedSurface, {width = modelButtonWidth, height = 30, radius = 7, fillColor = goTheme.panelRaised}), -- 1366
					React.createElement(GoIcon, { -- 1366
						name = "dropdown", -- 1366
						x = modelLabel == "" and (modelButtonWidth - 12) / 2 or modelButtonWidth - 18, -- 1366
						y = 9, -- 1366
						size = 12, -- 1366
						color = goTheme.muted -- 1366
					}), -- 1366
					React.createElement("label", { -- 1366
						x = 8, -- 1366
						y = 15, -- 1366
						anchorX = 0, -- 1366
						fontName = fontName, -- 1366
						fontSize = 12, -- 1366
						text = modelLabel, -- 1366
						color3 = goTheme.buttonText, -- 1366
						alignment = "Left" -- 1366
					}) -- 1366
				) -- 1366
			) -- 1366
			____temp_69 = ____React_createElement_68(__TS__SparseArraySpread(____array_67)) -- 1315
		else -- 1315
			____temp_69 = nil -- 1394
		end -- 1394
		__TS__SparseArrayPush(____array_82, ____temp_69) -- 1394
		local ____temp_70 -- 1395
		if voiceEnabled and not voiceActive and not questionnaire then -- 1395
			____temp_70 = React.createElement( -- 1395
				ActionButton, -- 1395
				{ -- 1395
					tag = "remix-voice", -- 1395
					x = actionsX, -- 1395
					y = bottom + 24, -- 1395
					width = 32, -- 1395
					height = 32, -- 1395
					text = "", -- 1395
					icon = "mic", -- 1395
					disabled = not canSubmit(), -- 1395
					onTapped = startVoice -- 1395
				} -- 1395
			) -- 1395
		else -- 1395
			____temp_70 = nil -- 1395
		end -- 1395
		__TS__SparseArrayPush(____array_82, ____temp_70) -- 1395
		local ____temp_81 -- 1396
		if stopping or questionnaire == nil and not voiceActive then -- 1396
			local ____React_createElement_80 = React.createElement -- 1396
			local ____ActionButton_79 = ActionButton -- 1397
			local ____temp_74 = stopping and "remix-stop" or "remix-send" -- 1398
			local ____temp_75 = left + safe.width - 60 -- 1399
			local ____temp_76 = bottom + 24 -- 1400
			local ____temp_77 = stopping and "stop" or "up" -- 1404
			local ____temp_78 = not stopping -- 1405
			local ____stopping_73 -- 1407
			if stopping then -- 1407
				____stopping_73 = stopRequested or (state and state.currentTaskFinalizing) == true -- 1407
			else -- 1407
				____stopping_73 = not canSubmit() -- 1407
			end -- 1407
			____temp_81 = ____React_createElement_80( -- 1396
				____ActionButton_79, -- 1397
				{ -- 1397
					tag = ____temp_74, -- 1397
					x = ____temp_75, -- 1397
					y = ____temp_76, -- 1397
					width = 32, -- 1397
					height = 32, -- 1397
					text = "", -- 1397
					icon = ____temp_77, -- 1397
					primary = ____temp_78, -- 1397
					danger = stopping, -- 1397
					disabled = ____stopping_73, -- 1397
					onTapped = function() -- 1397
						if stopping then -- 1397
							stop() -- 1409
						elseif not dismissedComposition then -- 1409
							send() -- 1410
						end -- 1410
						dismissedComposition = false -- 1411
					end -- 1408
				} -- 1408
			) -- 1408
		else -- 1408
			____temp_81 = nil -- 1414
		end -- 1414
		__TS__SparseArrayPush(____array_82, ____temp_81) -- 1414
		__TS__SparseArrayPush( -- 1414
			____array_84, -- 1414
			____React_createElement_83(__TS__SparseArraySpread(____array_82)) -- 1414
		) -- 1414
		local scene = ____toNode_86(____React_createElement_85(__TS__SparseArraySpread(____array_84))) -- 832
		if scene then -- 832
			host:addChild(scene) -- 1419
			if keptInput then -- 1419
				keptInput.position = Vec2(left + 28, bottom + layoutComposerBottom) -- 1421
				keptInput.width = inputWidth -- 1422
				keptInput.height = layoutComposerHeight -- 1423
				local ____opt_87 = pageRef.current -- 1423
				if ____opt_87 ~= nil then -- 1423
					____opt_87:addChild(keptInput) -- 1424
				end -- 1424
			end -- 1424
			if not questionnaire then -- 1424
				transcript.node.position = Vec2( -- 1427
					left + 22, -- 1427
					bottom + getTranscriptBottom() -- 1427
				) -- 1427
				local ____opt_89 = pageRef.current -- 1427
				if ____opt_89 ~= nil then -- 1427
					____opt_89:addChild(transcript.node) -- 1428
				end -- 1428
				updateTranscript() -- 1429
			end -- 1429
		end -- 1429
		if restoreInputFocus and inputRef.current and not keptInput then -- 1429
			promptInput.focus(false) -- 1432
		end -- 1432
		if keptInput then -- 1432
			promptInput.refresh() -- 1433
		end -- 1433
		if keptTitleInput then -- 1433
			local ____opt_91 = pageRef.current -- 1433
			if ____opt_91 ~= nil then -- 1433
				____opt_91:addChild(keptTitleInput) -- 1434
			end -- 1434
		elseif editingTitle and restoreTitleFocus then -- 1434
			titleInput.focus(false) -- 1435
		end -- 1435
		shellRevision = getShellRevision() -- 1436
		displayRevision = remixDisplayRevision(detail) -- 1437
	end -- 698
	attachGamepad( -- 1440
		host, -- 1440
		{ -- 1440
			initialTag = "remix-input", -- 1441
			isEnabled = function() return not workspacePanel and not packagePanel and not disposed end, -- 1442
			onBack = function() -- 1443
				if editingTitle then -- 1443
					cancelTitle() -- 1444
				elseif promptInput.isFocused() then -- 1444
					blurInput() -- 1445
				else -- 1445
					goBack() -- 1446
				end -- 1446
			end, -- 1443
			onScroll = function(amount) -- 1448
				if questionScroll then -- 1448
					questionScroll.offset = Vec2( -- 1450
						0, -- 1450
						math.max( -- 1450
							0, -- 1450
							math.min(questionMaxOffset, questionScroll.offset.y + amount) -- 1450
						) -- 1450
					) -- 1450
					questionScroll.view:moveAndCullItems(Vec2.zero) -- 1451
				else -- 1451
					transcript:scrollBy(amount) -- 1452
				end -- 1452
			end, -- 1448
			onActivate = function(target) -- 1454
				if target.tag == "remix-title-input" or target.tag == "remix-input" or target.tag == "remix-question-input" then -- 1454
					target:emit("GamepadActivate") -- 1456
				else -- 1456
					if promptInput.isComposing() then -- 1456
						blurInput() -- 1459
						return -- 1460
					end -- 1460
					blurInput() -- 1462
					dismissedComposition = false -- 1463
					target:emit("Tapped") -- 1464
				end -- 1464
			end -- 1454
		} -- 1454
	) -- 1454
	host:schedule(function(dt) -- 1468
		if voiceForeground and voice.phase() ~= "idle" then -- 1468
			if not host.visible or packagePanel or workspacePanel or HttpServer.wsConnectionCount > 0 or not canSubmit() then -- 1468
				voice.cancel() -- 1470
			else -- 1470
				voice.tick() -- 1471
			end -- 1471
		end -- 1471
		local meter = voiceMeter.current -- 1473
		if meter then -- 1473
			local target = voice.level() -- 1475
			displayedVoiceLevel = displayedVoiceLevel + (target - displayedVoiceLevel) * math.min(1, dt / 0.08) -- 1476
			meter.scaleX = displayedVoiceLevel -- 1477
			meter.visible = displayedVoiceLevel >= 0.002 -- 1478
		else -- 1478
			displayedVoiceLevel = 0 -- 1479
		end -- 1479
		if (swipeDragging or swipeBackPending) and App.runningTime - swipeLastMotion > 0.5 then -- 1479
			swipeDragging = false -- 1483
			swipeBackPending = false -- 1484
			swipeRevision = swipeRevision + 1 -- 1485
			local ____opt_93 = host:getChildByTag("remix-scene") -- 1485
			local page = ____opt_93 and ____opt_93:getChildByTag("remix-page") -- 1486
			if page ~= nil then -- 1486
				page:perform(Move(App.reducedMotion and 0 or 0.12, page.position, Vec2.zero, Ease.OutQuad)) -- 1487
			end -- 1487
		end -- 1487
		pollElapsed = pollElapsed + dt -- 1489
		if pollElapsed < 0.25 then -- 1489
			return false -- 1490
		end -- 1490
		if swipeDragging or swipeBackPending or transcript:isInteracting() then -- 1490
			return false -- 1491
		end -- 1491
		pollElapsed = 0 -- 1492
		refresh() -- 1493
		if backNoticeUntil > 0 and App.runningTime >= backNoticeUntil then -- 1493
			backNoticeUntil = 0 -- 1495
			render() -- 1496
			return false -- 1497
		end -- 1497
		local next = remixDisplayRevision(detail) -- 1499
		if shellRevision ~= getShellRevision() or compactHeaderStatusActive ~= useCompactHeaderStatus(getLayoutArea()) then -- 1499
			render() -- 1500
		elseif displayRevision ~= next then -- 1500
			updateTranscript() -- 1501
		end -- 1501
		return false -- 1502
	end) -- 1468
	host:onAppChange(function(setting) -- 1504
		if setting == "Locale" then -- 1504
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1505
		end -- 1505
		if setting == "Size" or setting == "Locale" then -- 1505
			render() -- 1506
		end -- 1506
	end) -- 1504
	host:onAppEvent(function(event) -- 1508
		if event == "BackButton" then -- 1508
			if workspacePanel then -- 1508
				workspacePanel:emit("CloseWorkspace") -- 1511
				return -- 1512
			end -- 1512
			if promptInput.isFocused() then -- 1512
				blurInput() -- 1514
			else -- 1514
				goBack() -- 1515
			end -- 1515
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1515
			voiceForeground = false -- 1517
			if voice.phase() ~= "opening" then -- 1517
				voice.cancel() -- 1518
			end -- 1518
			blurInput() -- 1519
			titleInput.blur() -- 1520
		elseif event == "DidEnterForeground" then -- 1520
			voiceForeground = true -- 1521
		end -- 1521
	end) -- 1508
	host:onCleanup(function() -- 1523
		titleInput.unmount() -- 1524
		if workspacePanel ~= nil then -- 1524
			workspacePanel:removeFromParent(true) -- 1525
		end -- 1525
		workspacePanel = nil -- 1526
		if packagePanel ~= nil then -- 1526
			packagePanel:removeFromParent(true) -- 1527
		end -- 1527
		packagePanel = nil -- 1528
		disposed = true -- 1529
		voice.cancel() -- 1530
		blurInput() -- 1531
	end) -- 1523
	host:slot( -- 1533
		"SuspendLocalUI", -- 1533
		function() -- 1533
			voice.cancel() -- 1534
			titleInput.blur() -- 1535
			blurInput() -- 1536
			if workspacePanel then -- 1536
				workspacePanel:emit("SuspendLocalUI") -- 1538
				workspacePanel.visible = false -- 1539
			end -- 1539
			if packagePanel then -- 1539
				packagePanel.visible = false -- 1541
			end -- 1541
		end -- 1533
	) -- 1533
	host:slot( -- 1543
		"ResumePreview", -- 1543
		function(message) -- 1543
			____error = message or "" -- 1544
			refresh() -- 1545
			render() -- 1546
		end -- 1543
	) -- 1543
	host:slot( -- 1548
		"ResumeLocalUI", -- 1548
		function() -- 1548
			llmConfigs = services.getLLMConfigSummaries() -- 1549
			voiceEnabled = getVoiceKey() ~= nil -- 1550
			if workspacePanel then -- 1550
				workspacePanel.visible = host.visible -- 1551
			end -- 1551
			if packagePanel then -- 1551
				packagePanel.visible = host.visible -- 1552
			end -- 1552
			refresh() -- 1553
			render() -- 1554
		end -- 1548
	) -- 1548
	render() -- 1556
	if needsLLMSetup then -- 1556
		thread(function() -- 1558
			sleep(0) -- 1559
			if not disposed and host.parent then -- 1559
				configureLLM() -- 1560
			end -- 1560
		end) -- 1558
	end -- 1558
	return host -- 1562
end -- 145
return ____exports -- 145