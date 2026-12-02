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
	local focusRing = reference() -- 191
	local disposed = false -- 192
	local dismissedComposition = false -- 193
	local swipeBackPending = false -- 194
	local swipeDragging = false -- 195
	local swipeRevision = 0 -- 196
	local swipeLastMotion = 0 -- 197
	local projectChangeNotified = false -- 198
	local editingTitle = false -- 199
	local titleDraft = "" -- 200
	local titleError = "" -- 201
	local titleInputNode -- 202
	local titleInput = createTextInput({ -- 203
		fontSize = 15, -- 204
		fontName = goTheme.headingFont, -- 205
		singleLine = true, -- 206
		getText = function() return titleDraft end, -- 207
		setText = function(value) -- 208
			titleDraft = value -- 209
		end, -- 208
		getPlaceholder = function() return zh and "项目名称" or "Project name" end, -- 211
		isEnabled = function() return editingTitle and not disposed and host.visible and not isMobileLLMOpen() and HttpServer.wsConnectionCount == 0 end, -- 212
		onReturn = function() -- 213
			confirmTitle() -- 214
			return true -- 215
		end -- 213
	}) -- 213
	local function cancelTitle() -- 218
		titleInput.unmount() -- 219
		titleInputNode = nil -- 220
		editingTitle = false -- 221
		titleError = "" -- 222
		render() -- 223
	end -- 218
	confirmTitle = function() -- 225
		if not editingTitle or titleInput.isComposing() or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 225
			return -- 226
		end -- 226
		local title = (string.match(titleDraft, "^%s*(.-)%s*$")) or "" -- 227
		if title == "" then -- 227
			titleError = zh and "请输入项目名称" or "Enter a project name" -- 229
			render() -- 230
			return -- 231
		end -- 231
		if options.entry.workDir and not saveProjectDisplayName(options.entry.workDir, title) then -- 231
			titleError = zh and "保存失败，请重试" or "Could not save. Try again." -- 234
			render() -- 235
			return -- 236
		end -- 236
		options.entry.title = title -- 238
		local ____opt_0 = options.onProjectChanged -- 238
		if ____opt_0 ~= nil then -- 238
			____opt_0(options.entry) -- 239
		end -- 239
		cancelTitle() -- 240
	end -- 225
	local function currentQuestion() -- 242
		local ____detail_success_4 -- 242
		if detail.success then -- 242
			local ____opt_2 = detail.pendingQuestionnaire -- 242
			____detail_success_4 = ____opt_2 and ____opt_2.schema.questions[questionIndex + 1] -- 242
		else -- 242
			____detail_success_4 = nil -- 242
		end -- 242
		return ____detail_success_4 -- 242
	end -- 242
	local promptInput = createTextInput({ -- 243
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
		focusRing = reference() -- 737
		host:removeAllChildren() -- 738
		inputLayout = layout -- 739
		host.scaleX = App.devicePixelRatio -- 740
		host.scaleY = App.devicePixelRatio -- 741
		local ____App_visualSize_32 = App.visualSize -- 742
		local width = ____App_visualSize_32.width -- 742
		local height = ____App_visualSize_32.height -- 742
		local safe = getLayoutArea() -- 743
		local left = safe.x -- 744
		local bottom = safe.y -- 745
		local state = detail.success and detail.session or nil -- 747
		local workMode = state and resolveRemixWorkMode(state) or draftWorkMode -- 748
		local stopping = hasActiveTask() -- 749
		local layoutComposerBottom = 60 -- 750
		local layoutComposerHeight = 54 -- 751
		local toolbarBottom = bottom + 24 -- 752
		local layoutComposerTop = composerTop -- 753
		layoutTranscriptBottom = layoutComposerTop + 12 -- 754
		local contentWidth = safe.width - 32 -- 755
		local voicePhase = voice.phase() -- 756
		local voiceActive = voicePhase ~= "idle" -- 757
		local meterWidth = math.max(24, contentWidth - 152) -- 758
		local voiceLabel = voicePhase == "opening" and (zh and "正在打开麦克风…" or "Opening microphone…") or (voicePhase == "waiting" and (zh and "等待开口…" or "Waiting for speech…") or (voicePhase == "recording" and (zh and "正在收音…" or "Listening…") or (zh and "DeepSeek 正在转写…" or "Transcribing with DeepSeek…"))) -- 759
		local inputWidth = contentWidth - 24 -- 763
		local modeStartX = left + 26 -- 765
		local modeButtonWidth = safe.width < 360 and 36 or 46 -- 766
		local modelX = modeStartX + 2 * modeButtonWidth + 10 -- 767
		local actionsX = left + safe.width - (voiceEnabled and 100 or 60) -- 768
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
		local modelMaxWidth = math.max( -- 794
			14, -- 794
			math.min(actionsX - modelX - 8, 180) -- 794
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
		local modelText = (switchPending and (zh and "下一轮·" or "Next·") or "") .. modelName -- 805
		local modelLabel = modelMaxWidth >= 40 and ellipsizeSingleLine(modelText, modelMaxWidth - 31, 12) or "" -- 806
		local modelMeasure = Label(fontName, 12, true) -- 807
		modelMeasure.text = modelLabel -- 808
		local modelButtonWidth = math.min( -- 809
			modelMaxWidth, -- 809
			math.max( -- 809
				36, -- 809
				math.ceil(modelMeasure.width) + 31 -- 809
			) -- 809
		) -- 809
		modelMeasure:cleanup() -- 810
		local swipeStart = Vec2.zero -- 812
		local swipeAxis = "none" -- 813
		local pageRef = reference() -- 814
		local hitsTranscriptButton -- 815
		hitsTranscriptButton = function(node, world) -- 815
			if not node.visible then -- 815
				return false -- 816
			end -- 816
			if node.tag == "remix-copy" or node.tag == "remix-latest" or node.tag == "remix-action-continue" or node.tag == "remix-action-start-development" then -- 816
				local p = node:convertToNodeSpace(world) -- 823
				if p.x >= 0 and p.y >= 0 and p.x <= node.width and p.y <= node.height then -- 823
					return true -- 824
				end -- 824
			end -- 824
			local hit = false -- 826
			node:eachChild(function(child) -- 827
				hit = hitsTranscriptButton(child, world) -- 828
				return hit -- 829
			end) -- 827
			return hit -- 831
		end -- 815
		local ____toNode_86 = toNode -- 833
		local ____React_createElement_85 = React.createElement -- 833
		local ____array_84 = __TS__SparseArrayNew( -- 833
			"node", -- 833
			{ -- 833
				tag = "remix-scene", -- 833
				x = -width / 2, -- 833
				y = -height / 2, -- 833
				width = width, -- 833
				height = height, -- 833
				anchorX = 0, -- 833
				anchorY = 0 -- 833
			}, -- 833
			React.createElement( -- 833
				"node", -- 833
				{ -- 833
					tag = "remix-focus-observer", -- 833
					order = 1000, -- 833
					width = width, -- 833
					height = height, -- 833
					anchorX = 0, -- 833
					anchorY = 0, -- 833
					touchEnabled = true, -- 833
					swallowTouches = false, -- 833
					swallowMouseWheel = false, -- 833
					onTapFilter = function(touch) -- 833
						touch.enabled = false -- 847
						if editingTitle or packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 847
							return -- 849
						end -- 849
						local input = inputRef.current -- 850
						local point = input and input:convertToNodeSpace(touch.worldLocation) -- 851
						local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 852
						dismissedComposition = not inside and promptInput.isComposing() -- 853
						if not inside then -- 853
							blurInput() -- 854
						end -- 854
						if not inside and not questionnaire and touch.first ~= false and touch.location.y >= bottom + layoutTranscriptBottom and touch.location.y < bottom + safe.height - 64 and not hitsTranscriptButton(transcript.node, touch.worldLocation) then -- 854
							touch.enabled = true -- 864
						end -- 864
					end, -- 846
					onTapBegan = function(touch) -- 846
						swipeStart = touch.location -- 868
						swipeAxis = "none" -- 869
						swipeDragging = false -- 870
						swipeLastMotion = App.runningTime -- 871
						local ____opt_42 = pageRef.current -- 871
						if ____opt_42 ~= nil then -- 871
							____opt_42:stopAllActions() -- 872
						end -- 872
					end, -- 867
					onTapMoved = function(touch) -- 867
						swipeLastMotion = App.runningTime -- 875
						local delta = touch.location:sub(swipeStart) -- 876
						if swipeAxis == "none" and math.max( -- 876
							math.abs(delta.x), -- 877
							math.abs(delta.y) -- 877
						) >= 12 then -- 877
							swipeAxis = math.abs(delta.x) > math.abs(delta.y) * 1.2 and "horizontal" or "vertical" -- 878
						end -- 878
						swipeDragging = swipeAxis == "horizontal" -- 880
						if pageRef.current and swipeDragging then -- 880
							pageRef.current.x = math.min(0, delta.x) * 0.18 -- 882
						end -- 882
					end, -- 874
					onTapEnded = function(touch) -- 874
						swipeLastMotion = App.runningTime -- 885
						local delta = touch.location:sub(swipeStart) -- 886
						swipeDragging = false -- 887
						if swipeBackPending then -- 887
							return -- 888
						end -- 888
						local requested = swipeAxis ~= "vertical" and resolveFeedGesture(delta.x, delta.y, safe.width, safe.height) == "play" -- 889
						local leaving = requested and (not detail.success or canLeaveRemix(detail.session.status)) -- 890
						local page = pageRef.current -- 891
						if not page or not requested and page.x == 0 then -- 891
							return -- 892
						end -- 892
						local duration = (leaving or App.reducedMotion) and 0 or 0.16 -- 893
						local revision = swipeRevision -- 894
						swipeBackPending = true -- 895
						if not leaving then -- 895
							page:perform(Move(duration, page.position, Vec2.zero, Ease.OutQuad)) -- 897
						end -- 897
						thread(function() -- 899
							sleep(duration) -- 900
							if disposed or revision ~= swipeRevision or not host.parent then -- 900
								return -- 901
							end -- 901
							swipeBackPending = false -- 902
							if requested and host.visible and HttpServer.wsConnectionCount == 0 then -- 902
								refresh() -- 904
								goBack() -- 905
							else -- 905
								page.position = Vec2.zero -- 906
							end -- 906
						end) -- 899
					end -- 884
				} -- 884
			), -- 884
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 884
		) -- 884
		local ____React_createElement_83 = React.createElement -- 884
		local ____array_82 = __TS__SparseArrayNew( -- 884
			"node", -- 884
			{tag = "remix-page", ref = pageRef}, -- 884
			React.createElement( -- 884
				"node", -- 884
				{ -- 884
					tag = "remix-back", -- 884
					x = headerBackX, -- 884
					y = headerY, -- 884
					width = 32, -- 884
					height = 44, -- 884
					anchorX = 0, -- 884
					anchorY = 0, -- 884
					touchEnabled = true, -- 884
					swallowTouches = true, -- 884
					onMount = pressFeedback, -- 884
					onTapped = goBack -- 884
				}, -- 884
				React.createElement(GoIcon, {name = "back", x = 4, y = 12, size = 20}) -- 884
			) -- 884
		) -- 884
		local ____temp_44 -- 927
		if not editingTitle then -- 927
			____temp_44 = React.createElement( -- 927
				"clip-node", -- 927
				{ -- 927
					x = left + 52, -- 927
					y = headerY, -- 927
					width = headerTitleWidth, -- 927
					height = 44, -- 927
					anchorX = 0, -- 927
					anchorY = 0, -- 927
					stencil = React.createElement( -- 927
						"draw-node", -- 927
						{x = headerTitleWidth / 2, y = 22}, -- 927
						React.createElement("rect-shape", {width = headerTitleWidth, height = 44, fillColor = 4294967295}) -- 927
					) -- 927
				}, -- 927
				React.createElement( -- 927
					"label", -- 927
					{ -- 927
						tag = "remix-title", -- 927
						x = 0, -- 927
						y = 29, -- 927
						anchorX = 0, -- 927
						fontName = goTheme.headingFont, -- 927
						fontSize = 15, -- 927
						text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15), -- 927
						color3 = goTheme.text, -- 927
						alignment = "Left" -- 927
					} -- 927
				), -- 927
				React.createElement("label", { -- 927
					tag = "remix-status-text", -- 927
					x = 0, -- 927
					y = 10, -- 927
					anchorX = 0, -- 927
					fontName = fontName, -- 927
					fontSize = 10, -- 927
					text = questionnaire and (zh and "等待你的回答" or "Waiting for your answer") or (stopping and (zh and "Dora 正在创作…" or "Dora is working…") or (zh and (pendingProject and "新项目" or "已保存到本地") or (pendingProject and "New project" or "Saved locally"))), -- 927
					color3 = goTheme.muted, -- 927
					alignment = "Left" -- 927
				}) -- 927
			) -- 927
		else -- 927
			____temp_44 = nil -- 980
		end -- 980
		__TS__SparseArrayPush(____array_82, ____temp_44) -- 980
		local ____temp_45 -- 981
		if not editingTitle then -- 981
			____temp_45 = React.createElement( -- 981
				ActionButton, -- 982
				{ -- 982
					tag = "remix-play", -- 982
					x = left + safe.width - 92, -- 982
					y = headerY + 8, -- 982
					width = 70, -- 982
					height = 32, -- 982
					text = "GO!", -- 982
					primary = true, -- 982
					disabled = voiceActive or stopping or not hasPreview(), -- 982
					onTapped = function() -- 982
						refresh() -- 992
						if voice.phase() ~= "idle" or not host.visible or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 or workspacePanel or hasActiveTask() or HttpServer.wsConnectionCount > 0 or not hasPreview() then -- 992
							return -- 1002
						end -- 1002
						blurInput() -- 1003
						notifyProjectChanged() -- 1004
						host.visible = false -- 1005
						onPlay(options.entry) -- 1006
					end -- 991
				} -- 991
			) -- 991
		else -- 991
			____temp_45 = nil -- 1009
		end -- 1009
		__TS__SparseArrayPush(____array_82, ____temp_45) -- 1009
		local ____temp_50 -- 1010
		if not editingTitle then -- 1010
			____temp_50 = React.createElement( -- 1010
				"node", -- 1010
				{ -- 1010
					tag = "remix-title-edit", -- 1010
					x = headerEditX, -- 1010
					y = headerY + 11, -- 1010
					width = 32, -- 1010
					height = 36, -- 1010
					anchorX = 0, -- 1010
					anchorY = 0, -- 1010
					touchEnabled = true, -- 1010
					swallowTouches = true, -- 1010
					onMount = pressFeedback, -- 1010
					onTapped = function() -- 1010
						if voice.phase() ~= "idle" or not host.visible or workspacePanel or packagePanel or isMobileLLMOpen() or HttpServer.wsConnectionCount > 0 then -- 1010
							return -- 1023
						end -- 1023
						blurInput() -- 1024
						titleDraft = options.entry.title -- 1025
						titleError = "" -- 1026
						editingTitle = true -- 1027
						render() -- 1028
						titleInput.deferFocus() -- 1029
					end -- 1022
				}, -- 1022
				React.createElement(GoIcon, {name = "edit", x = 8, y = 10, size = 16}) -- 1022
			) -- 1022
		else -- 1022
			local ____React_createElement_49 = React.createElement -- 1022
			local ____temp_46 -- 1036
			if not keptTitleInput then -- 1036
				____temp_46 = React.createElement( -- 1036
					"node", -- 1036
					{ -- 1036
						tag = "remix-title-input", -- 1036
						x = left + 52, -- 1036
						y = headerY + 7, -- 1036
						width = safe.width - 152, -- 1036
						height = 36, -- 1036
						anchorX = 0, -- 1036
						anchorY = 0, -- 1036
						onMount = function(node) -- 1036
							titleInputNode = node -- 1046
							titleInput.mount(node) -- 1047
						end -- 1045
					} -- 1045
				) -- 1045
			else -- 1045
				____temp_46 = nil -- 1050
			end -- 1050
			local ____TS__ArrayMap_result_48 = __TS__ArrayMap( -- 1051
				{false, true}, -- 1051
				function(____, confirm) return React.createElement( -- 1051
					"node", -- 1051
					{ -- 1051
						tag = confirm and "remix-title-confirm" or "remix-title-cancel", -- 1051
						x = left + safe.width - (confirm and 50 or 90), -- 1051
						y = headerY + 7, -- 1051
						width = 36, -- 1051
						height = 36, -- 1051
						anchorX = 0, -- 1051
						anchorY = 0, -- 1051
						touchEnabled = true, -- 1051
						swallowTouches = true, -- 1051
						onMount = pressFeedback, -- 1051
						onTapped = confirm and confirmTitle or cancelTitle -- 1051
					}, -- 1051
					React.createElement(RoundedSurface, {width = 36, height = 36, radius = 10, fillColor = confirm and goTheme.brand or goTheme.panelRaised}), -- 1051
					React.createElement(GoIcon, { -- 1051
						name = confirm and "check" or "close", -- 1051
						color = confirm and goTheme.onAccent or goTheme.buttonText, -- 1051
						x = 9, -- 1051
						y = 9, -- 1051
						size = 18 -- 1051
					}) -- 1051
				) end -- 1051
			) -- 1051
			local ____temp_47 -- 1069
			if titleError ~= "" then -- 1069
				____temp_47 = React.createElement("label", { -- 1069
					x = left + 52, -- 1069
					y = headerY, -- 1069
					anchorX = 0, -- 1069
					fontName = fontName, -- 1069
					fontSize = 10, -- 1069
					text = titleError, -- 1069
					color3 = goTheme.danger -- 1069
				}) -- 1069
			else -- 1069
				____temp_47 = nil -- 1071
			end -- 1071
			____temp_50 = ____React_createElement_49( -- 1034
				"node", -- 1034
				nil, -- 1034
				____temp_46, -- 1034
				____TS__ArrayMap_result_48, -- 1051
				____temp_47 -- 1051
			) -- 1051
		end -- 1051
		__TS__SparseArrayPush( -- 1051
			____array_82, -- 1051
			____temp_50, -- 1051
			React.createElement(RoundedSurface, { -- 1051
				x = left + 22, -- 1051
				y = headerY - 36, -- 1051
				width = safe.width - 44, -- 1051
				height = 0.6, -- 1051
				radius = 0, -- 1051
				fillColor = goTheme.border -- 1051
			}), -- 1051
			React.createElement( -- 1051
				"node", -- 1051
				{y = headerY - 34}, -- 1051
				__TS__ArrayMap( -- 1076
					{"files", "changes", "logs", "settings"}, -- 1076
					function(____, name, i) return React.createElement( -- 1076
						"node", -- 1076
						{ -- 1076
							tag = "remix-tool-" .. name, -- 1076
							x = left + 22 + i * 68, -- 1076
							width = 62, -- 1076
							height = 30, -- 1076
							anchorX = 0, -- 1076
							anchorY = 0, -- 1076
							touchEnabled = true, -- 1076
							swallowTouches = true, -- 1076
							onMount = pressFeedback, -- 1076
							onTapped = function() return openWorkspace(name) end -- 1076
						}, -- 1076
						React.createElement(GoIcon, {name = name, x = 4, y = 7.5, size = 15}), -- 1076
						React.createElement("label", { -- 1076
							x = 24, -- 1076
							y = 15, -- 1076
							anchorX = 0, -- 1076
							fontName = fontName, -- 1076
							fontSize = 11, -- 1076
							text = zh and ({"文件", "修改", "日志", "设置"})[i + 1] or ({"Files", "Changes", "Logs", "Settings"})[i + 1], -- 1076
							color3 = goTheme.muted, -- 1076
							alignment = "Left" -- 1076
						}) -- 1076
					) end -- 1076
				) -- 1076
			) -- 1076
		) -- 1076
		local ____temp_51 -- 1103
		if not hasTranscriptContent() and not questionnaire then -- 1103
			____temp_51 = React.createElement( -- 1103
				"node", -- 1103
				{tag = "remix-welcome", x = left + safe.width / 2, y = bottom + layoutTranscriptBottom + (safe.height - 112 - layoutTranscriptBottom) / 2}, -- 1103
				React.createElement( -- 1103
					"clip-node", -- 1103
					{ -- 1103
						x = -29, -- 1103
						y = 7, -- 1103
						width = 58, -- 1103
						height = 58, -- 1103
						anchorX = 0, -- 1103
						anchorY = 0, -- 1103
						stencil = React.createElement(RoundedStencil, {width = 58, height = 58, radius = 14}) -- 1103
					}, -- 1103
					React.createElement("sprite", { -- 1103
						file = "Image/GoUI/mascot.png", -- 1103
						x = 29, -- 1103
						y = 29, -- 1103
						scaleX = 58 / 128, -- 1103
						scaleY = 58 / 128 -- 1103
					}) -- 1103
				), -- 1103
				React.createElement("label", { -- 1103
					x = 0, -- 1103
					y = -12, -- 1103
					fontName = fontName, -- 1103
					fontSize = 21, -- 1103
					text = zh and "从一个想法开始" or "Start with an idea", -- 1103
					color3 = goTheme.text -- 1103
				}), -- 1103
				React.createElement("label", { -- 1103
					x = 0, -- 1103
					y = -47, -- 1103
					fontName = fontName, -- 1103
					fontSize = 13, -- 1103
					text = zh and "你想做一款什么样的游戏？" or "What would you like to create?", -- 1103
					color3 = goTheme.muted -- 1103
				}) -- 1103
			) -- 1103
		else -- 1103
			____temp_51 = nil -- 1137
		end -- 1137
		__TS__SparseArrayPush(____array_82, ____temp_51) -- 1137
		local ____temp_60 -- 1138
		if questionnaire and question then -- 1138
			local ____React_createElement_59 = React.createElement -- 1138
			local ____array_58 = __TS__SparseArrayNew( -- 1138
				"node", -- 1138
				{ -- 1138
					tag = "remix-questionnaire", -- 1138
					x = left + 16, -- 1138
					y = bottom + 72, -- 1138
					width = contentWidth, -- 1138
					height = questionCardHeight, -- 1138
					anchorX = 0, -- 1138
					anchorY = 0 -- 1138
				}, -- 1138
				React.createElement(RoundedSurface, { -- 1138
					width = contentWidth, -- 1138
					height = questionCardHeight, -- 1138
					radius = 20, -- 1138
					topColor = goTheme.panel, -- 1138
					bottomColor = goTheme.panel, -- 1138
					borderWidth = goTheme.borderWidth, -- 1138
					borderColor = goTheme.border, -- 1138
					shadow = true -- 1138
				}), -- 1138
				React.createElement( -- 1138
					"custom-node", -- 1138
					{onCreate = function() -- 1138
						local viewportHeight = questionCardHeight - 72 -- 1160
						local scroll = ScrollArea({ -- 1161
							width = contentWidth - 32, -- 1162
							height = viewportHeight, -- 1163
							paddingX = 0, -- 1164
							paddingY = 0, -- 1165
							scrollBar = false -- 1166
						}) -- 1166
						scroll.tag = "remix-question-scroll" -- 1171
						questionMaxOffset = math.max(0, questionBodyHeight - viewportHeight) -- 1172
						scroll.position = Vec2(contentWidth / 2, 60 + viewportHeight / 2) -- 1173
						local body = toNode(React.createElement( -- 1174
							"node", -- 1174
							{ -- 1174
								width = contentWidth - 32, -- 1174
								height = questionBodyHeight, -- 1174
								x = 0, -- 1174
								y = viewportHeight, -- 1174
								anchorX = 0, -- 1174
								anchorY = 1 -- 1174
							}, -- 1174
							React.createElement( -- 1174
								"label", -- 1174
								{ -- 1174
									x = 0, -- 1174
									y = questionBodyHeight - 8, -- 1174
									anchorX = 0, -- 1174
									anchorY = 1, -- 1174
									fontName = fontName, -- 1174
									fontSize = 12, -- 1174
									text = (((tostring(questionIndex + 1) .. " / ") .. tostring(#questionnaire.schema.questions)) .. " · ") .. questionnaire.schema.title, -- 1174
									textWidth = contentWidth - 32, -- 1174
									alignment = "Left", -- 1174
									color3 = goTheme.brand -- 1174
								} -- 1174
							), -- 1174
							React.createElement("label", { -- 1174
								tag = "remix-question-prompt", -- 1174
								x = 0, -- 1174
								y = questionBodyHeight - 36, -- 1174
								anchorX = 0, -- 1174
								anchorY = 1, -- 1174
								fontName = fontName, -- 1174
								fontSize = 16, -- 1174
								text = question.prompt, -- 1174
								textWidth = questionPromptWidth, -- 1174
								alignment = "Left", -- 1174
								color3 = goTheme.text -- 1174
							}), -- 1174
							question.type ~= "text" and __TS__ArrayMap( -- 1201
								questionOptions, -- 1202
								function(____, option, optionIndex) return React.createElement( -- 1202
									ChoiceButton, -- 1203
									{ -- 1203
										tag = (("remix-question-" .. question.id) .. "-option-") .. option.id, -- 1203
										x = 0, -- 1203
										y = questionAnswerTop - 40 - optionIndex * 43, -- 1203
										width = contentWidth - 32, -- 1203
										text = option.label .. (option.recommended and (zh and "（推荐）" or " (recommended)") or ""), -- 1203
										selected = __TS__ArrayIndexOf(questionnaireSelections[question.id] or ({}), option.id) >= 0, -- 1203
										onTapped = function() -- 1203
											local selected = questionnaireSelections[question.id] or ({}) -- 1211
											local ____question_id_55 = question.id -- 1212
											local ____temp_54 -- 1213
											if question.type == "single_choice" then -- 1213
												____temp_54 = {option.id} -- 1214
											else -- 1214
												local ____temp_53 -- 1215
												if __TS__ArrayIndexOf(selected, option.id) >= 0 then -- 1215
													____temp_53 = __TS__ArrayFilter( -- 1216
														selected, -- 1216
														function(____, id) return id ~= option.id end -- 1216
													) -- 1216
												else -- 1216
													local ____array_52 = __TS__SparseArrayNew(table.unpack(selected)) -- 1216
													__TS__SparseArrayPush(____array_52, option.id) -- 1216
													____temp_53 = {__TS__SparseArraySpread(____array_52)} -- 1217
												end -- 1217
												____temp_54 = ____temp_53 -- 1215
											end -- 1215
											questionnaireSelections[____question_id_55] = ____temp_54 -- 1212
											render() -- 1218
										end -- 1210
									} -- 1210
								) end -- 1210
							) or React.createElement("node", { -- 1210
								tag = "remix-question-input", -- 1210
								ref = inputRef, -- 1210
								x = 0, -- 1210
								y = questionAnswerTop - 92, -- 1210
								width = contentWidth - 32, -- 1210
								height = 92, -- 1210
								anchorX = 0, -- 1210
								anchorY = 0, -- 1210
								onMount = promptInput.mount -- 1210
							}) -- 1210
						)) -- 1210
						if body then -- 1210
							scroll.view:addChild(body) -- 1237
						end -- 1237
						scroll:resetSize(contentWidth - 32, viewportHeight, contentWidth - 32, questionBodyHeight) -- 1238
						scroll.offset = Vec2( -- 1239
							0, -- 1239
							math.max( -- 1239
								0, -- 1239
								math.min(questionOffset, questionBodyHeight - viewportHeight) -- 1239
							) -- 1239
						) -- 1239
						scroll.view:moveAndCullItems(Vec2.zero) -- 1240
						questionScroll = scroll -- 1241
						return scroll -- 1242
					end} -- 1159
				) -- 1159
			) -- 1159
			local ____questionHasBack_56 -- 1246
			if questionHasBack then -- 1246
				____questionHasBack_56 = React.createElement( -- 1246
					ActionButton, -- 1247
					{ -- 1247
						tag = "remix-question-back", -- 1247
						x = 16, -- 1247
						y = 12, -- 1247
						width = questionBackWidth, -- 1247
						text = zh and "上一步" or "Back", -- 1247
						onTapped = function() -- 1247
							questionIndex = questionIndex - 1 -- 1254
							render() -- 1255
						end -- 1253
					} -- 1253
				) -- 1253
			else -- 1253
				____questionHasBack_56 = nil -- 1258
			end -- 1258
			__TS__SparseArrayPush(____array_58, ____questionHasBack_56) -- 1258
			local ____questionCanSkip_57 -- 1259
			if questionCanSkip then -- 1259
				____questionCanSkip_57 = React.createElement( -- 1259
					ActionButton, -- 1260
					{ -- 1260
						tag = "remix-question-skip", -- 1260
						x = questionSkipX, -- 1260
						y = 12, -- 1260
						width = questionSkipWidth, -- 1260
						text = zh and "跳过" or "Skip", -- 1260
						onTapped = function() return advanceQuestionnaire(true) end -- 1260
					} -- 1260
				) -- 1260
			else -- 1260
				____questionCanSkip_57 = nil -- 1268
			end -- 1268
			__TS__SparseArrayPush( -- 1268
				____array_58, -- 1268
				____questionCanSkip_57, -- 1268
				React.createElement( -- 1268
					ActionButton, -- 1269
					{ -- 1269
						tag = "remix-question-submit", -- 1269
						x = questionSubmitX, -- 1269
						y = 12, -- 1269
						width = contentWidth - questionSubmitX - 16, -- 1269
						text = questionIndex + 1 == #questionnaire.schema.questions and (zh and "提交回答" or "Submit") or (zh and "下一步" or "Next"), -- 1269
						primary = true, -- 1269
						onTapped = function() -- 1269
							if not dismissedComposition then -- 1269
								advanceQuestionnaire() -- 1277
							end -- 1277
							dismissedComposition = false -- 1278
						end -- 1276
					} -- 1276
				) -- 1276
			) -- 1276
			____temp_60 = ____React_createElement_59(__TS__SparseArraySpread(____array_58)) -- 1138
		else -- 1138
			____temp_60 = nil -- 1282
		end -- 1282
		__TS__SparseArrayPush(____array_82, ____temp_60) -- 1282
		local ____temp_61 -- 1283
		if visibleError ~= "" then -- 1283
			____temp_61 = React.createElement( -- 1283
				"label", -- 1283
				{ -- 1283
					tag = "remix-error", -- 1283
					x = left + 20, -- 1283
					y = bottom + (questionnaire and 58 or layoutComposerTop + composerGap), -- 1283
					anchorX = 0, -- 1283
					anchorY = 0, -- 1283
					fontName = fontName, -- 1283
					fontSize = 13, -- 1283
					text = visibleError, -- 1283
					textWidth = contentWidth, -- 1283
					alignment = "Left", -- 1283
					color3 = goTheme.danger, -- 1283
					onMount = function(label) -- 1283
						errorLabel = label -- 1297
					end -- 1296
				} -- 1296
			) -- 1296
		else -- 1296
			____temp_61 = nil -- 1300
		end -- 1300
		__TS__SparseArrayPush(____array_82, ____temp_61) -- 1300
		local ____temp_65 -- 1301
		if questionnaire == nil and voiceActive then -- 1301
			local ____React_createElement_64 = React.createElement -- 1301
			local ____array_63 = __TS__SparseArrayNew( -- 1301
				"node", -- 1301
				nil, -- 1301
				React.createElement(ActionButton, { -- 1301
					tag = "remix-voice-cancel", -- 1301
					x = left + 16, -- 1301
					y = bottom + 64, -- 1301
					width = 64, -- 1301
					height = 40, -- 1301
					text = zh and "取消" or "Cancel", -- 1301
					onTapped = voice.cancel -- 1301
				}), -- 1301
				React.createElement( -- 1301
					"label", -- 1301
					{ -- 1301
						x = left + 16 + contentWidth / 2, -- 1301
						y = bottom + 90, -- 1301
						fontName = fontName, -- 1301
						fontSize = 13, -- 1301
						text = ellipsizeSingleLine(voiceLabel, meterWidth, 13), -- 1301
						color3 = goTheme.buttonText -- 1301
					} -- 1301
				), -- 1301
				React.createElement( -- 1301
					"node", -- 1301
					{x = left + 16 + (contentWidth - meterWidth) / 2, y = bottom + 75}, -- 1301
					React.createElement( -- 1301
						"draw-node", -- 1301
						nil, -- 1301
						React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.border}) -- 1301
					), -- 1301
					React.createElement( -- 1301
						"node", -- 1301
						{tag = "remix-voice-level", ref = voiceMeter, scaleX = displayedVoiceLevel, visible = displayedVoiceLevel > 0}, -- 1301
						React.createElement( -- 1301
							"draw-node", -- 1301
							nil, -- 1301
							React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.brand}) -- 1301
						) -- 1301
					) -- 1301
				) -- 1301
			) -- 1301
			local ____temp_62 -- 1312
			if voicePhase == "waiting" or voicePhase == "recording" then -- 1312
				____temp_62 = React.createElement(ActionButton, { -- 1312
					tag = "remix-voice-finish", -- 1312
					x = left + 16 + contentWidth - 64, -- 1312
					y = bottom + 64, -- 1312
					width = 64, -- 1312
					height = 40, -- 1312
					text = zh and "完成" or "Done", -- 1312
					onTapped = voice.finish -- 1312
				}) -- 1312
			else -- 1312
				____temp_62 = nil -- 1314
			end -- 1314
			__TS__SparseArrayPush(____array_63, ____temp_62) -- 1314
			____temp_65 = ____React_createElement_64(__TS__SparseArraySpread(____array_63)) -- 1314
		else -- 1314
			____temp_65 = nil -- 1315
		end -- 1315
		__TS__SparseArrayPush(____array_82, ____temp_65) -- 1315
		local ____temp_69 -- 1316
		if questionnaire == nil and not voiceActive then -- 1316
			local ____React_createElement_68 = React.createElement -- 1316
			local ____array_67 = __TS__SparseArrayNew( -- 1316
				"node", -- 1316
				nil, -- 1316
				React.createElement(RoundedSurface, { -- 1316
					x = left + 16, -- 1316
					y = bottom + 16, -- 1316
					width = contentWidth, -- 1316
					height = layoutComposerTop - 16, -- 1316
					radius = 18, -- 1316
					fillColor = goTheme.panel, -- 1316
					borderWidth = goTheme.borderWidth, -- 1316
					borderColor = goTheme.border -- 1316
				}), -- 1316
				React.createElement( -- 1316
					"node", -- 1316
					{ -- 1316
						ref = focusRing, -- 1316
						visible = promptInput.isFocused() -- 1316
					}, -- 1316
					React.createElement(RoundedSurface, { -- 1316
						x = left + 16, -- 1316
						y = bottom + 16, -- 1316
						width = contentWidth, -- 1316
						height = layoutComposerTop - 16, -- 1316
						radius = 18, -- 1316
						fillColor = 0, -- 1316
						borderWidth = goTheme.borderWidth, -- 1316
						borderColor = goTheme.brand -- 1316
					}) -- 1316
				), -- 1316
				React.createElement(RoundedSurface, { -- 1316
					x = modeStartX - 2, -- 1316
					y = toolbarBottom + 1, -- 1316
					width = 2 * modeButtonWidth + 6, -- 1316
					height = 30, -- 1316
					radius = 7, -- 1316
					fillColor = goTheme.panelRaised -- 1316
				}), -- 1316
				React.createElement( -- 1316
					MobileButton, -- 1333
					{ -- 1333
						tag = "remix-mode-code", -- 1333
						x = modeStartX, -- 1333
						y = toolbarBottom + 3, -- 1333
						width = modeButtonWidth, -- 1333
						height = 26, -- 1333
						fontSize = 11, -- 1333
						text = zh and "执行" or "Code", -- 1333
						segmented = true, -- 1333
						selected = workMode == "code", -- 1333
						disabled = not canSubmit(), -- 1333
						onTapped = function() return changeWorkMode("code") end -- 1333
					} -- 1333
				), -- 1333
				React.createElement( -- 1333
					MobileButton, -- 1346
					{ -- 1346
						tag = "remix-mode-plan", -- 1346
						x = modeStartX + modeButtonWidth + 2, -- 1346
						y = toolbarBottom + 3, -- 1346
						width = modeButtonWidth, -- 1346
						height = 26, -- 1346
						fontSize = 11, -- 1346
						text = zh and "计划" or "Plan", -- 1346
						segmented = true, -- 1346
						selected = workMode == "plan", -- 1346
						disabled = not canSubmit(), -- 1346
						onTapped = function() return changeWorkMode("plan") end -- 1346
					} -- 1346
				) -- 1346
			) -- 1346
			local ____temp_66 -- 1359
			if not keptInput then -- 1359
				____temp_66 = React.createElement( -- 1359
					"node", -- 1359
					{ -- 1359
						tag = "remix-input", -- 1359
						ref = inputRef, -- 1359
						x = left + 28, -- 1359
						y = bottom + layoutComposerBottom, -- 1359
						width = inputWidth, -- 1359
						height = layoutComposerHeight, -- 1359
						anchorX = 0, -- 1359
						anchorY = 0, -- 1359
						onMount = function(node) -- 1359
							promptInput.mount(node, true) -- 1370
							node:onAttachIME(function() -- 1371
								if focusRing.current then -- 1371
									focusRing.current.visible = true -- 1371
								end -- 1371
							end) -- 1371
							node:onDetachIME(function() -- 1372
								if focusRing.current then -- 1372
									focusRing.current.visible = false -- 1372
								end -- 1372
							end) -- 1372
						end -- 1369
					} -- 1369
				) -- 1369
			else -- 1369
				____temp_66 = nil -- 1375
			end -- 1375
			__TS__SparseArrayPush( -- 1375
				____array_67, -- 1375
				____temp_66, -- 1375
				React.createElement( -- 1375
					"node", -- 1375
					{ -- 1375
						tag = "remix-model-config", -- 1375
						x = modelX, -- 1375
						y = toolbarBottom + 1, -- 1375
						width = modelButtonWidth, -- 1375
						height = 30, -- 1375
						anchorX = 0, -- 1375
						anchorY = 0, -- 1375
						touchEnabled = true, -- 1375
						swallowTouches = true, -- 1375
						onMount = pressFeedback, -- 1375
						onTapped = configureLLM -- 1375
					}, -- 1375
					React.createElement(RoundedSurface, {width = modelButtonWidth, height = 30, radius = 7, fillColor = goTheme.panelRaised}), -- 1375
					React.createElement(GoIcon, { -- 1375
						name = "dropdown", -- 1375
						x = modelLabel == "" and (modelButtonWidth - 12) / 2 or modelButtonWidth - 18, -- 1375
						y = 9, -- 1375
						size = 12, -- 1375
						color = goTheme.muted -- 1375
					}), -- 1375
					React.createElement("label", { -- 1375
						x = 8, -- 1375
						y = 15, -- 1375
						anchorX = 0, -- 1375
						fontName = fontName, -- 1375
						fontSize = 12, -- 1375
						text = modelLabel, -- 1375
						color3 = goTheme.buttonText, -- 1375
						alignment = "Left" -- 1375
					}) -- 1375
				) -- 1375
			) -- 1375
			____temp_69 = ____React_createElement_68(__TS__SparseArraySpread(____array_67)) -- 1316
		else -- 1316
			____temp_69 = nil -- 1403
		end -- 1403
		__TS__SparseArrayPush(____array_82, ____temp_69) -- 1403
		local ____temp_70 -- 1404
		if voiceEnabled and not voiceActive and not questionnaire then -- 1404
			____temp_70 = React.createElement( -- 1404
				ActionButton, -- 1404
				{ -- 1404
					tag = "remix-voice", -- 1404
					x = actionsX, -- 1404
					y = bottom + 24, -- 1404
					width = 32, -- 1404
					height = 32, -- 1404
					text = "", -- 1404
					icon = "mic", -- 1404
					disabled = not canSubmit(), -- 1404
					onTapped = startVoice -- 1404
				} -- 1404
			) -- 1404
		else -- 1404
			____temp_70 = nil -- 1404
		end -- 1404
		__TS__SparseArrayPush(____array_82, ____temp_70) -- 1404
		local ____temp_81 -- 1405
		if stopping or questionnaire == nil and not voiceActive then -- 1405
			local ____React_createElement_80 = React.createElement -- 1405
			local ____ActionButton_79 = ActionButton -- 1406
			local ____temp_74 = stopping and "remix-stop" or "remix-send" -- 1407
			local ____temp_75 = left + safe.width - 60 -- 1408
			local ____temp_76 = bottom + 24 -- 1409
			local ____temp_77 = stopping and "stop" or "up" -- 1413
			local ____temp_78 = not stopping -- 1414
			local ____stopping_73 -- 1416
			if stopping then -- 1416
				____stopping_73 = stopRequested or (state and state.currentTaskFinalizing) == true -- 1416
			else -- 1416
				____stopping_73 = not canSubmit() -- 1416
			end -- 1416
			____temp_81 = ____React_createElement_80( -- 1405
				____ActionButton_79, -- 1406
				{ -- 1406
					tag = ____temp_74, -- 1406
					x = ____temp_75, -- 1406
					y = ____temp_76, -- 1406
					width = 32, -- 1406
					height = 32, -- 1406
					text = "", -- 1406
					icon = ____temp_77, -- 1406
					primary = ____temp_78, -- 1406
					danger = stopping, -- 1406
					disabled = ____stopping_73, -- 1406
					onTapped = function() -- 1406
						if stopping then -- 1406
							stop() -- 1418
						elseif not dismissedComposition then -- 1418
							send() -- 1419
						end -- 1419
						dismissedComposition = false -- 1420
					end -- 1417
				} -- 1417
			) -- 1417
		else -- 1417
			____temp_81 = nil -- 1423
		end -- 1423
		__TS__SparseArrayPush(____array_82, ____temp_81) -- 1423
		__TS__SparseArrayPush( -- 1423
			____array_84, -- 1423
			____React_createElement_83(__TS__SparseArraySpread(____array_82)) -- 1423
		) -- 1423
		local scene = ____toNode_86(____React_createElement_85(__TS__SparseArraySpread(____array_84))) -- 833
		if scene then -- 833
			host:addChild(scene) -- 1428
			if keptInput then -- 1428
				keptInput.position = Vec2(left + 28, bottom + layoutComposerBottom) -- 1430
				keptInput.width = inputWidth -- 1431
				keptInput.height = layoutComposerHeight -- 1432
				local ____opt_87 = pageRef.current -- 1432
				if ____opt_87 ~= nil then -- 1432
					____opt_87:addChild(keptInput) -- 1433
				end -- 1433
			end -- 1433
			if not questionnaire then -- 1433
				transcript.node.position = Vec2( -- 1436
					left + 22, -- 1436
					bottom + getTranscriptBottom() -- 1436
				) -- 1436
				local ____opt_89 = pageRef.current -- 1436
				if ____opt_89 ~= nil then -- 1436
					____opt_89:addChild(transcript.node) -- 1437
				end -- 1437
				updateTranscript() -- 1438
			end -- 1438
		end -- 1438
		if restoreInputFocus and inputRef.current and not keptInput then -- 1438
			promptInput.focus(false) -- 1441
		end -- 1441
		if keptInput then -- 1441
			promptInput.refresh() -- 1442
		end -- 1442
		if keptTitleInput then -- 1442
			local ____opt_91 = pageRef.current -- 1442
			if ____opt_91 ~= nil then -- 1442
				____opt_91:addChild(keptTitleInput) -- 1443
			end -- 1443
		elseif editingTitle and restoreTitleFocus then -- 1443
			titleInput.focus(false) -- 1444
		end -- 1444
		shellRevision = getShellRevision() -- 1445
		displayRevision = remixDisplayRevision(detail) -- 1446
	end -- 698
	attachGamepad( -- 1449
		host, -- 1449
		{ -- 1449
			initialTag = "remix-input", -- 1450
			isEnabled = function() return not workspacePanel and not packagePanel and not disposed end, -- 1451
			onBack = function() -- 1452
				if editingTitle then -- 1452
					cancelTitle() -- 1453
				elseif promptInput.isFocused() then -- 1453
					blurInput() -- 1454
				else -- 1454
					goBack() -- 1455
				end -- 1455
			end, -- 1452
			onScroll = function(amount) -- 1457
				if questionScroll then -- 1457
					questionScroll.offset = Vec2( -- 1459
						0, -- 1459
						math.max( -- 1459
							0, -- 1459
							math.min(questionMaxOffset, questionScroll.offset.y + amount) -- 1459
						) -- 1459
					) -- 1459
					questionScroll.view:moveAndCullItems(Vec2.zero) -- 1460
				else -- 1460
					transcript:scrollBy(amount) -- 1461
				end -- 1461
			end, -- 1457
			onActivate = function(target) -- 1463
				if target.tag == "remix-title-input" or target.tag == "remix-input" or target.tag == "remix-question-input" then -- 1463
					target:emit("GamepadActivate") -- 1465
				else -- 1465
					if promptInput.isComposing() then -- 1465
						blurInput() -- 1468
						return -- 1469
					end -- 1469
					blurInput() -- 1471
					dismissedComposition = false -- 1472
					target:emit("Tapped") -- 1473
				end -- 1473
			end -- 1463
		} -- 1463
	) -- 1463
	host:schedule(function(dt) -- 1477
		if voiceForeground and voice.phase() ~= "idle" then -- 1477
			if not host.visible or packagePanel or workspacePanel or HttpServer.wsConnectionCount > 0 or not canSubmit() then -- 1477
				voice.cancel() -- 1479
			else -- 1479
				voice.tick() -- 1480
			end -- 1480
		end -- 1480
		local meter = voiceMeter.current -- 1482
		if meter then -- 1482
			local target = voice.level() -- 1484
			displayedVoiceLevel = displayedVoiceLevel + (target - displayedVoiceLevel) * math.min(1, dt / 0.08) -- 1485
			meter.scaleX = displayedVoiceLevel -- 1486
			meter.visible = displayedVoiceLevel >= 0.002 -- 1487
		else -- 1487
			displayedVoiceLevel = 0 -- 1488
		end -- 1488
		if (swipeDragging or swipeBackPending) and App.runningTime - swipeLastMotion > 0.5 then -- 1488
			swipeDragging = false -- 1492
			swipeBackPending = false -- 1493
			swipeRevision = swipeRevision + 1 -- 1494
			local ____opt_93 = host:getChildByTag("remix-scene") -- 1494
			local page = ____opt_93 and ____opt_93:getChildByTag("remix-page") -- 1495
			if page ~= nil then -- 1495
				page:perform(Move(App.reducedMotion and 0 or 0.12, page.position, Vec2.zero, Ease.OutQuad)) -- 1496
			end -- 1496
		end -- 1496
		pollElapsed = pollElapsed + dt -- 1498
		if pollElapsed < 0.25 then -- 1498
			return false -- 1499
		end -- 1499
		if swipeDragging or swipeBackPending or transcript:isInteracting() then -- 1499
			return false -- 1500
		end -- 1500
		pollElapsed = 0 -- 1501
		refresh() -- 1502
		if backNoticeUntil > 0 and App.runningTime >= backNoticeUntil then -- 1502
			backNoticeUntil = 0 -- 1504
			render() -- 1505
			return false -- 1506
		end -- 1506
		local next = remixDisplayRevision(detail) -- 1508
		if shellRevision ~= getShellRevision() or compactHeaderStatusActive ~= useCompactHeaderStatus(getLayoutArea()) then -- 1508
			render() -- 1509
		elseif displayRevision ~= next then -- 1509
			updateTranscript() -- 1510
		end -- 1510
		return false -- 1511
	end) -- 1477
	host:onAppChange(function(setting) -- 1513
		if setting == "Locale" then -- 1513
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1514
		end -- 1514
		if setting == "Size" or setting == "Locale" then -- 1514
			render() -- 1515
		end -- 1515
	end) -- 1513
	host:onAppEvent(function(event) -- 1517
		if event == "BackButton" then -- 1517
			if workspacePanel then -- 1517
				workspacePanel:emit("CloseWorkspace") -- 1520
				return -- 1521
			end -- 1521
			if promptInput.isFocused() then -- 1521
				blurInput() -- 1523
			else -- 1523
				goBack() -- 1524
			end -- 1524
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1524
			voiceForeground = false -- 1526
			if voice.phase() ~= "opening" then -- 1526
				voice.cancel() -- 1527
			end -- 1527
			blurInput() -- 1528
			titleInput.blur() -- 1529
		elseif event == "DidEnterForeground" then -- 1529
			voiceForeground = true -- 1530
		end -- 1530
	end) -- 1517
	host:onCleanup(function() -- 1532
		titleInput.unmount() -- 1533
		if workspacePanel ~= nil then -- 1533
			workspacePanel:removeFromParent(true) -- 1534
		end -- 1534
		workspacePanel = nil -- 1535
		if packagePanel ~= nil then -- 1535
			packagePanel:removeFromParent(true) -- 1536
		end -- 1536
		packagePanel = nil -- 1537
		disposed = true -- 1538
		voice.cancel() -- 1539
		blurInput() -- 1540
	end) -- 1532
	host:slot( -- 1542
		"SuspendLocalUI", -- 1542
		function() -- 1542
			voice.cancel() -- 1543
			titleInput.blur() -- 1544
			blurInput() -- 1545
			if workspacePanel then -- 1545
				workspacePanel:emit("SuspendLocalUI") -- 1547
				workspacePanel.visible = false -- 1548
			end -- 1548
			if packagePanel then -- 1548
				packagePanel.visible = false -- 1550
			end -- 1550
		end -- 1542
	) -- 1542
	host:slot( -- 1552
		"ResumePreview", -- 1552
		function(message) -- 1552
			____error = message or "" -- 1553
			refresh() -- 1554
			render() -- 1555
		end -- 1552
	) -- 1552
	host:slot( -- 1557
		"ResumeLocalUI", -- 1557
		function() -- 1557
			llmConfigs = services.getLLMConfigSummaries() -- 1558
			voiceEnabled = getVoiceKey() ~= nil -- 1559
			if workspacePanel then -- 1559
				workspacePanel.visible = host.visible -- 1560
			end -- 1560
			if packagePanel then -- 1560
				packagePanel.visible = host.visible -- 1561
			end -- 1561
			refresh() -- 1562
			render() -- 1563
		end -- 1557
	) -- 1557
	render() -- 1565
	if needsLLMSetup then -- 1565
		thread(function() -- 1567
			sleep(0) -- 1568
			if not disposed and host.parent then -- 1568
				configureLLM() -- 1569
			end -- 1569
		end) -- 1567
	end -- 1567
	return host -- 1571
end -- 145
return ____exports -- 145