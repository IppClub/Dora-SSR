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
local fontName = goTheme.font -- 83
local composerGap = 12 -- 86
local composerBottom = 76 -- 87
local composerHeight = 60 -- 88
local modeBottom = composerBottom + composerHeight + composerGap -- 90
local composerTop = modeBottom + 40 -- 91
local transcriptBottom = composerTop + composerGap -- 92
local function ellipsizeSingleLine(text, width, fontSize) -- 94
	if text == "" then -- 94
		return "" -- 95
	end -- 95
	local measure = Label(fontName, fontSize, true) -- 96
	if not measure then -- 96
		return text -- 97
	end -- 97
	measure.visible = false -- 98
	measure.textWidth = -1 -- 99
	local function fits(value) -- 100
		measure.text = value -- 101
		return measure.width <= width -- 102
	end -- 100
	if fits(text) then -- 100
		measure:cleanup() -- 105
		return text -- 106
	end -- 106
	local low = 0 -- 108
	local high = inputLength(text) -- 109
	while low < high do -- 109
		local middle = math.floor((low + high + 1) / 2) -- 111
		if fits(inputSlice(text, 0, middle) .. "…") then -- 111
			low = middle -- 112
		else -- 112
			high = middle - 1 -- 113
		end -- 113
	end -- 113
	local result = inputSlice(text, 0, low) .. "…" -- 115
	measure:cleanup() -- 116
	return result -- 117
end -- 94
local function measureWrappedTextHeight(text, width, fontSize) -- 120
	local measure = Label(fontName, fontSize, true) -- 121
	if not measure then -- 121
		return fontSize -- 122
	end -- 122
	measure.visible = false -- 123
	measure.textWidth = width -- 124
	measure.alignment = "Left" -- 125
	measure.text = text -- 126
	local height = measure.height -- 127
	measure:cleanup() -- 128
	return height -- 129
end -- 120
local function ActionButton(props) -- 132
	return React.createElement( -- 145
		MobileButton, -- 145
		__TS__ObjectAssign({}, props, {fontSize = 13}) -- 145
	) -- 145
end -- 132
function ____exports.startMobileRemix(options) -- 148
	local confirmTitle, host, voice, send, getTranscriptActions, render -- 148
	local onBack = options.onBack -- 149
	local onPlay = options.onPlay -- 150
	local packagePanel -- 151
	local workspacePanel -- 152
	local workspaceState = { -- 153
		drafts = {}, -- 153
		bases = {}, -- 153
		failedBuilds = {}, -- 153
		manualTaskId = 0, -- 153
		agentTaskAtEdit = 0 -- 153
	} -- 153
	local services = options.services or ({ -- 154
		createSession = AgentSession.createSession, -- 155
		getSession = function(id) return AgentSession.getSession(id, {recentRounds = REMIX_HISTORY_ROUNDS, currentTaskStepsOnly = true}) end, -- 156
		setWorkMode = AgentSession.setWorkMode, -- 157
		sendPrompt = AgentSession.sendPrompt, -- 158
		respondQuestionnaire = AgentSession.respondQuestionnaire, -- 159
		stopSessionTask = AgentSession.stopSessionTask, -- 160
		continuePrompt = AgentSession.continuePrompt, -- 161
		getActiveLLMConfig = getActiveLLMConfig, -- 162
		getLLMConfig = getLLMConfig, -- 163
		getLLMConfigSummaries = getLLMConfigSummaries -- 164
	}) -- 164
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 166
	options.entry.title = projectDisplayName(options.entry.workDir, options.entry.title) -- 167
	local projectRoot = options.entry.workDir or "" -- 168
	local pendingProject = options.createProject ~= nil -- 169
	local draftWorkMode = "code" -- 170
	local created = pendingProject and ({success = false, message = ""}) or services.createSession(projectRoot, options.entry.title) -- 171
	local sessionId = created.success and created.session.id or 0 -- 172
	local detail = sessionId > 0 and services.getSession(sessionId) or ({success = false, message = created.success and "session unavailable" or created.message}) -- 173
	local draft = "" -- 175
	local voiceEnabled = false -- 176
	local voiceForeground = true -- 177
	local ____error = created.success and "" or created.message -- 178
	local backNoticeUntil = 0 -- 179
	local pollElapsed = 0 -- 180
	local stopRequested = false -- 181
	local selectedLLMConfigId = 0 -- 182
	local questionnaireId = 0 -- 183
	local questionIndex = 0 -- 184
	local questionScroll -- 185
	local questionScrollKey = "" -- 186
	local questionMaxOffset = 0 -- 187
	local llmConfigs = services.getLLMConfigSummaries() -- 188
	local taskLLMConfigId = 0 -- 189
	local needsLLMSetup = false -- 190
	local questionnaireSelections = {} -- 191
	local questionnaireTexts = {} -- 192
	local inputRef = reference() -- 193
	local disposed = false -- 194
	local dismissedComposition = false -- 195
	local swipeBackPending = false -- 196
	local swipeDragging = false -- 197
	local swipeRevision = 0 -- 198
	local swipeLastMotion = 0 -- 199
	local projectChangeNotified = false -- 200
	local editingTitle = false -- 201
	local titleDraft = "" -- 202
	local titleError = "" -- 203
	local titleInputNode -- 204
	local titleInput = createTextInput({ -- 205
		fontSize = 15, -- 206
		fontName = goTheme.headingFont, -- 207
		singleLine = true, -- 208
		getText = function() return titleDraft end, -- 209
		setText = function(value) -- 210
			titleDraft = value -- 211
		end, -- 210
		getPlaceholder = function() return zh and "项目名称" or "Project name" end, -- 213
		isEnabled = function() return editingTitle and not disposed and host.visible and not isMobileLLMOpen() and HttpServer.wsConnectionCount == 0 end, -- 214
		onReturn = function() -- 215
			confirmTitle() -- 216
			return true -- 217
		end -- 215
	}) -- 215
	local function cancelTitle() -- 220
		titleInput.unmount() -- 221
		titleInputNode = nil -- 222
		editingTitle = false -- 223
		titleError = "" -- 224
		render() -- 225
	end -- 220
	confirmTitle = function() -- 227
		if not editingTitle or titleInput.isComposing() or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 227
			return -- 228
		end -- 228
		local title = (string.match(titleDraft, "^%s*(.-)%s*$")) or "" -- 229
		if title == "" then -- 229
			titleError = zh and "请输入项目名称" or "Enter a project name" -- 231
			render() -- 232
			return -- 233
		end -- 233
		if options.entry.workDir and not saveProjectDisplayName(options.entry.workDir, title) then -- 233
			titleError = zh and "保存失败，请重试" or "Could not save. Try again." -- 236
			render() -- 237
			return -- 238
		end -- 238
		options.entry.title = title -- 240
		local ____opt_0 = options.onProjectChanged -- 240
		if ____opt_0 ~= nil then -- 240
			____opt_0(options.entry) -- 241
		end -- 241
		cancelTitle() -- 242
	end -- 227
	local function currentQuestion() -- 244
		local ____detail_success_4 -- 244
		if detail.success then -- 244
			local ____opt_2 = detail.pendingQuestionnaire -- 244
			____detail_success_4 = ____opt_2 and ____opt_2.schema.questions[questionIndex + 1] -- 244
		else -- 244
			____detail_success_4 = nil -- 244
		end -- 244
		return ____detail_success_4 -- 244
	end -- 244
	local promptInput = createTextInput({ -- 245
		borderless = true, -- 246
		fontSize = math.floor(13 * mobileFontScale), -- 247
		getText = function() -- 248
			local question = currentQuestion() -- 249
			return question and (questionnaireTexts[question.id] or "") or draft -- 250
		end, -- 248
		setText = function(text) -- 252
			local question = currentQuestion() -- 253
			if question then -- 253
				questionnaireTexts[question.id] = text -- 254
			else -- 254
				draft = text -- 255
			end -- 255
		end, -- 252
		getPlaceholder = function() -- 257
			local question = currentQuestion() -- 258
			return question and question.placeholder or (question and (zh and "输入回答…" or "Type an answer…") or (zh and "描述想法或修改要求…" or "Describe an idea or change…")) -- 259
		end, -- 257
		isEnabled = function() return voice.phase() == "idle" and not editingTitle and not packagePanel and not workspacePanel and not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 end, -- 264
		onReturn = function(modified) -- 273
			if modified and not currentQuestion() then -- 273
				send() -- 275
				return true -- 276
			end -- 276
			return false -- 278
		end -- 273
	}) -- 273
	local blurInput = promptInput.blur -- 281
	local rememberedRows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 282
	local ____temp_7 -- 283
	if rememberedRows and #rememberedRows > 0 then -- 283
		____temp_7 = tonumber(rememberedRows[1][1]) -- 283
	else -- 283
		____temp_7 = nil -- 283
	end -- 283
	local rememberedId = ____temp_7 -- 283
	if rememberedId and __TS__ArraySome( -- 283
		llmConfigs, -- 284
		function(____, item) return item.id == rememberedId end -- 284
	) then -- 284
		selectedLLMConfigId = rememberedId -- 284
	elseif #llmConfigs > 0 then -- 284
		selectedLLMConfigId = llmConfigs[1].id -- 285
	else -- 285
		local activeConfig = services.getActiveLLMConfig() -- 287
		if activeConfig.success then -- 287
			selectedLLMConfigId = activeConfig.id -- 288
		else -- 288
			needsLLMSetup = true -- 289
		end -- 289
	end -- 289
	host = Node() -- 292
	host.tag = "mobile-remix" -- 293
	host.scaleX = App.devicePixelRatio -- 294
	host.scaleY = App.devicePixelRatio -- 295
	host:addTo(Director.systemUI) -- 296
	local transcript = createRemixTranscript() -- 297
	local displayRevision = "" -- 298
	local shellRevision = "" -- 299
	local inputLayout = "" -- 300
	local compactHeaderStatusActive = false -- 302
	local errorLabel -- 303
	local voiceMeter = reference() -- 304
	local displayedVoiceLevel = 0 -- 305
	local layoutTranscriptBottom = transcriptBottom -- 306
	local function getLayoutArea() -- 307
		return App.safeArea -- 307
	end -- 307
	local function getTranscriptBottom() -- 308
		return layoutTranscriptBottom + (errorLabel and errorLabel.height + composerGap or 0) -- 308
	end -- 308
	local function hasTranscriptContent() -- 309
		return detail.success and (#detail.messages > 0 or #detail.steps > 0) -- 309
	end -- 309
	local function getHeaderY(safe) -- 310
		return safe.y + safe.height - 64 -- 311
	end -- 310
	local function useCompactHeaderStatus(safe) -- 313
		return safe.width >= 760 and safe.height < 500 and hasTranscriptContent() -- 314
	end -- 313
	local function getTranscriptHeight(safe) -- 316
		return math.max( -- 317
			40, -- 317
			safe.height - 112 - getTranscriptBottom() -- 317
		) -- 317
	end -- 316
	local function getShellRevision() -- 318
		local ____detail_success_11 -- 319
		if detail.success then -- 319
			local ____safeJsonEncode_10 = safeJsonEncode -- 320
			local ____array_9 = __TS__SparseArrayNew( -- 320
				detail.session.status, -- 321
				detail.session.workMode, -- 322
				detail.hasActivePlan, -- 323
				detail.pendingQuestionnaire or false, -- 324
				detail.session.currentTaskStatus or "" -- 325
			) -- 325
			local ____detail_session_currentTaskFinalizing_8 = detail.session.currentTaskFinalizing -- 326
			if ____detail_session_currentTaskFinalizing_8 == nil then -- 326
				____detail_session_currentTaskFinalizing_8 = false -- 326
			end -- 326
			__TS__SparseArrayPush( -- 326
				____array_9, -- 326
				____detail_session_currentTaskFinalizing_8, -- 326
				stopRequested, -- 327
				hasTranscriptContent(), -- 328
				resolveRemixThinkingStatus(detail.steps, detail.session.currentTaskId) or "" -- 329
			) -- 329
			____detail_success_11 = (____safeJsonEncode_10({__TS__SparseArraySpread(____array_9)})) or "" -- 320
		else -- 320
			____detail_success_11 = detail.message -- 331
		end -- 331
		return ____detail_success_11 -- 319
	end -- 318
	local function updateTranscript() -- 332
		local safe = getLayoutArea() -- 333
		transcript:update( -- 334
			detail, -- 334
			math.max(60, safe.width - 44), -- 334
			getTranscriptHeight(safe), -- 334
			mobileFontScale, -- 334
			zh, -- 334
			getTranscriptActions() -- 334
		) -- 334
		displayRevision = remixDisplayRevision(detail) -- 335
	end -- 332
	local function hasActiveTask() -- 338
		return detail.success and (detail.session.status == "RUNNING" or detail.session.status == "WAITING_USER" or detail.session.currentTaskStatus == "RUNNING" or detail.session.currentTaskStatus == "WAITING_USER" or detail.session.currentTaskFinalizing == true or detail.pendingQuestionnaire ~= nil) -- 339
	end -- 338
	local function hasPreview() -- 346
		local entry = options.entry.fileName -- 347
		if entry == nil or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 then -- 347
			return false -- 348
		end -- 348
		for ____, ext in ipairs({"ts", "lua"}) do -- 349
			local file = (entry .. ".") .. ext -- 350
			if Content:exist(file) then -- 350
				local ____opt_12 = Content:load(file) -- 350
				local content = ____opt_12 and __TS__StringTrim(Content:load(file)) -- 352
				if content == __TS__StringTrim(mobileTypeScriptProjectTemplate) or content == __TS__StringTrim(mobileLuaProjectTemplate) or content == __TS__StringTrim(mobileTypeScriptProjectLuaTemplate) then -- 352
					return false -- 358
				end -- 358
			end -- 358
		end -- 358
		return true -- 361
	end -- 346
	local function notifyProjectChanged() -- 363
		if projectChangeNotified or not detail.success or not options.onProjectChanged then -- 363
			return -- 364
		end -- 364
		if not __TS__ArraySome( -- 364
			detail.steps, -- 365
			function(____, step) return step.files ~= nil and #step.files > 0 end -- 365
		) then -- 365
			return -- 365
		end -- 365
		projectChangeNotified = true -- 366
		options.onProjectChanged(options.entry) -- 367
	end -- 363
	local function refresh() -- 369
		if sessionId > 0 then -- 369
			detail = services.getSession(sessionId) -- 370
		end -- 370
		if detail.success and not hasActiveTask() then -- 370
			stopRequested = false -- 371
		end -- 371
		if detail.success and detail.pendingQuestionnaire and detail.pendingQuestionnaire.id ~= questionnaireId then -- 371
			questionnaireId = detail.pendingQuestionnaire.id -- 373
			questionIndex = 0 -- 374
		end -- 374
	end -- 369
	local function canSubmit() -- 377
		return sessionId == 0 or detail.success and canLeaveRemix(detail.session.status) and detail.session.currentTaskStatus ~= "RUNNING" and detail.session.currentTaskStatus ~= "WAITING_USER" and not detail.session.currentTaskFinalizing and not detail.pendingQuestionnaire -- 378
	end -- 377
	local function resolveLLMConfig() -- 385
		return selectedLLMConfigId > 0 and services.getLLMConfig(selectedLLMConfigId) or services.getActiveLLMConfig() -- 385
	end -- 385
	local function getVoiceKey() -- 386
		local selected = resolveLLMConfig() -- 387
		local ____selected_success_14 -- 388
		if selected.success then -- 388
			____selected_success_14 = remixVoiceKey(selected.config) -- 388
		else -- 388
			____selected_success_14 = nil -- 388
		end -- 388
		local preferred = ____selected_success_14 -- 388
		if preferred then -- 388
			return preferred -- 389
		end -- 389
		for ____, item in ipairs(llmConfigs) do -- 390
			do -- 390
				if selected.success and item.id == selected.id then -- 390
					goto __continue67 -- 391
				end -- 391
				local result = services.getLLMConfig(item.id) -- 392
				local ____result_success_15 -- 393
				if result.success then -- 393
					____result_success_15 = remixVoiceKey(result.config) -- 393
				else -- 393
					____result_success_15 = nil -- 393
				end -- 393
				local key = ____result_success_15 -- 393
				if key then -- 393
					return key -- 394
				end -- 394
			end -- 394
			::__continue67:: -- 394
		end -- 394
		return nil -- 396
	end -- 386
	voiceEnabled = getVoiceKey() ~= nil -- 398
	voice = createRemixVoice( -- 399
		function() -- 400
			if not disposed and host.parent and host.visible then -- 400
				render() -- 400
			end -- 400
		end, -- 400
		function(text) -- 401
			if disposed or not host.visible or not canSubmit() then -- 401
				return -- 402
			end -- 402
			local separator = draft ~= "" and (string.match(draft, "%s$")) == nil and " " or "" -- 403
			draft = inputSlice((draft .. separator) .. text, 0, 12000) -- 404
			promptInput.refresh() -- 405
		end, -- 401
		function(issue) -- 407
			if disposed or not host.visible then -- 407
				return -- 408
			end -- 408
			____error = issue == "silence" and (zh and "未检测到语音。" or "No speech detected.") or (issue == "capture" and (zh and "无法收音，请检查麦克风及其权限。" or "Could not capture audio. Check microphone access.") or (zh and "DeepSeek 转写失败，请检查密钥和网络。" or "DeepSeek transcription failed. Check the key and connection.")) -- 409
			render() -- 412
		end -- 407
	) -- 407
	local function startVoice() -- 415
		if not host.visible or HttpServer.wsConnectionCount > 0 or not canSubmit() or voice.phase() ~= "idle" then -- 415
			return -- 416
		end -- 416
		if dismissedComposition or promptInput.isComposing() then -- 416
			dismissedComposition = false -- 417
			blurInput() -- 417
			return -- 417
		end -- 417
		local key = getVoiceKey() -- 418
		if not key then -- 418
			voiceEnabled = false -- 419
			render() -- 419
			return -- 419
		end -- 419
		blurInput() -- 420
		____error = "" -- 421
		voice.start(key) -- 422
	end -- 415
	local function configureLLM() -- 424
		titleInput.blur() -- 425
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 425
			return -- 426
		end -- 426
		blurInput() -- 427
		startMobileLLMManager({ -- 428
			coveredNode = host, -- 429
			selectedId = selectedLLMConfigId, -- 430
			taskRunning = hasActiveTask(), -- 431
			runningId = taskLLMConfigId, -- 432
			onSelected = function(id) -- 433
				if disposed or not host.parent then -- 433
					return -- 434
				end -- 434
				llmConfigs = services.getLLMConfigSummaries() -- 435
				selectedLLMConfigId = id -- 436
				voiceEnabled = getVoiceKey() ~= nil -- 437
				needsLLMSetup = #llmConfigs == 0 -- 438
				____error = "" -- 439
				render() -- 440
			end, -- 433
			onClose = function() -- 442
				if not disposed and host.parent then -- 442
					render() -- 443
				end -- 443
			end -- 442
		}) -- 442
	end -- 424
	local function changeWorkMode(workMode) -- 447
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 447
			return -- 448
		end -- 448
		refresh() -- 449
		if sessionId == 0 then -- 449
			draftWorkMode = workMode -- 451
			render() -- 452
			return -- 453
		end -- 453
		if not canSubmit() or not detail.success then -- 453
			return -- 455
		end -- 455
		if resolveRemixWorkMode(detail.session) == workMode then -- 455
			return -- 456
		end -- 456
		local result = services.setWorkMode(sessionId, workMode) -- 457
		____error = result.success and "" or (result.message or (zh and "切换模式失败" or "Could not change mode")) -- 458
		refresh() -- 459
		render() -- 460
	end -- 447
	send = function() -- 462
		if editingTitle then -- 462
			return -- 463
		end -- 463
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 463
			return -- 464
		end -- 464
		refresh() -- 465
		if not canSubmit() or promptInput.isComposing() then -- 465
			return -- 466
		end -- 466
		local workMode = detail.success and resolveRemixWorkMode(detail.session) or draftWorkMode -- 467
		local text = (string.match(draft, "^%s*(.-)%s*$")) or "" -- 470
		if text == "" then -- 470
			return -- 471
		end -- 471
		local config = resolveLLMConfig() -- 472
		if not config.success then -- 472
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 474
			render() -- 475
			configureLLM() -- 476
			return -- 477
		end -- 477
		if pendingProject then -- 477
			local project = options.createProject() -- 480
			if not project.success then -- 480
				____error = project.error == "target-existed" and (zh and "已有同名项目，请修改顶部名称后重试" or "Name already exists. Edit the title and try again.") or (zh and "创建项目失败，请检查名称后重试" or "Could not create the project. Check the name and try again.") -- 482
				render() -- 485
				return -- 486
			end -- 486
			options.entry.id = project.entry.id -- 488
			options.entry.title = project.entry.title -- 489
			options.entry.workDir = project.entry.workDir -- 490
			options.entry.fileName = project.entry.fileName -- 491
			pendingProject = false -- 492
			local ____opt_16 = options.onProjectChanged -- 492
			if ____opt_16 ~= nil then -- 492
				____opt_16(options.entry) -- 493
			end -- 493
		end -- 493
		if sessionId == 0 then -- 493
			local session = services.createSession(options.entry.workDir or "", options.entry.title) -- 496
			if not session.success then -- 496
				____error = session.message -- 498
				render() -- 499
				return -- 500
			end -- 500
			sessionId = session.session.id -- 502
		end -- 502
		selectedLLMConfigId = config.id -- 504
		local result = services.sendPrompt( -- 505
			sessionId, -- 505
			text, -- 505
			nil, -- 505
			workMode, -- 505
			config.id, -- 505
			config.config -- 505
		) -- 505
		if not result.success then -- 505
			____error = result.message -- 506
		else -- 506
			taskLLMConfigId = config.id -- 508
			draft = "" -- 509
			____error = "" -- 510
		end -- 510
		refresh() -- 512
		render() -- 513
	end -- 462
	local function continueTask() -- 515
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 515
			return -- 516
		end -- 516
		refresh() -- 517
		if not detail.success or hasActiveTask() or detail.session.currentTaskStatus ~= "FAILED" and detail.session.currentTaskStatus ~= "STOPPED" or detail.session.currentTaskId == nil then -- 517
			return -- 524
		end -- 524
		local config = resolveLLMConfig() -- 525
		if not config.success then -- 525
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 527
			render() -- 528
			configureLLM() -- 529
			return -- 530
		end -- 530
		if not services.continuePrompt then -- 530
			____error = zh and "当前版本不支持继续会话" or "Continuing this session is unavailable" -- 533
			render() -- 534
			return -- 535
		end -- 535
		selectedLLMConfigId = config.id -- 537
		local result = services.continuePrompt(sessionId, nil, config.id) -- 538
		____error = result.success and "" or result.message -- 539
		if result.success then -- 539
			taskLLMConfigId = config.id -- 541
			stopRequested = false -- 542
		end -- 542
		refresh() -- 544
		render() -- 545
	end -- 515
	local function startDevelopment() -- 547
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 547
			return -- 548
		end -- 548
		refresh() -- 549
		if not detail.success or hasActiveTask() or detail.session.workMode ~= "plan" or not detail.hasActivePlan then -- 549
			return -- 550
		end -- 550
		local modeResult = services.setWorkMode(sessionId, "code") -- 551
		if not modeResult.success then -- 551
			____error = modeResult.message or (zh and "切换执行模式失败" or "Could not switch to Code mode") -- 553
			render() -- 554
			return -- 555
		end -- 555
		local config = resolveLLMConfig() -- 557
		if not config.success then -- 557
			____error = zh and "请先完成 AI 快速配置" or "Complete the quick AI setup first" -- 559
			refresh() -- 560
			render() -- 561
			configureLLM() -- 562
			return -- 563
		end -- 563
		selectedLLMConfigId = config.id -- 565
		local prompt = zh and "请读取 .agent/plan/PLAN.md 和 PROGRESS.md，从当前方案的下一未完成步骤开始开发，并持续更新进度文档。" or "Read .agent/plan/PLAN.md and PROGRESS.md, start from the next unfinished step in the current plan, and keep the progress document updated." -- 566
		local result = services.sendPrompt( -- 569
			sessionId, -- 569
			prompt, -- 569
			nil, -- 569
			"code", -- 569
			config.id, -- 569
			config.config -- 569
		) -- 569
		____error = result.success and "" or result.message -- 570
		if result.success then -- 570
			taskLLMConfigId = config.id -- 571
		end -- 571
		refresh() -- 572
		render() -- 573
	end -- 547
	getTranscriptActions = function() -- 575
		if not detail.success or not hasTranscriptContent() or hasActiveTask() or __TS__ArrayEvery( -- 575
			detail.messages, -- 576
			function(____, message) return message.role ~= "assistant" end -- 576
		) then -- 576
			return {} -- 577
		end -- 577
		local actions = {} -- 578
		if (detail.session.currentTaskStatus == "FAILED" or detail.session.currentTaskStatus == "STOPPED") and detail.session.currentTaskId ~= nil then -- 578
			actions[#actions + 1] = {id = "continue", text = zh and "继续" or "Continue", onTapped = continueTask} -- 583
		end -- 583
		if detail.session.kind == "main" and detail.session.workMode == "plan" and detail.hasActivePlan then -- 583
			actions[#actions + 1] = {id = "start-development", text = zh and "开始开发" or "Start development", primary = true, onTapped = startDevelopment} -- 585
		end -- 585
		return actions -- 586
	end -- 575
	local function stop() -- 588
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 588
			return -- 589
		end -- 589
		refresh() -- 590
		if not hasActiveTask() or not detail.success or detail.session.currentTaskFinalizing or stopRequested then -- 590
			return -- 592
		end -- 592
		local result = services.stopSessionTask(sessionId) -- 593
		if (result and result.success) == false then -- 593
			____error = result.message or (zh and "停止失败" or "Could not stop") -- 594
		else -- 594
			stopRequested = true -- 596
			____error = "" -- 597
		end -- 597
		refresh() -- 599
		render() -- 600
	end -- 588
	local function advanceQuestionnaire(skipCurrent) -- 602
		if skipCurrent == nil then -- 602
			skipCurrent = false -- 602
		end -- 602
		if voice.phase() ~= "idle" or isMobileLLMOpen() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 602
			return -- 603
		end -- 603
		if not detail.success or not detail.pendingQuestionnaire then -- 603
			return -- 604
		end -- 604
		local pending = detail.pendingQuestionnaire -- 605
		local questions = pending.schema.questions -- 606
		local question = questions[questionIndex + 1] -- 607
		if question == nil then -- 607
			return -- 608
		end -- 608
		local selected = questionnaireSelections[question.id] or ({}) -- 609
		local text = __TS__StringTrim(questionnaireTexts[question.id] or "") -- 610
		if skipCurrent then -- 610
			if question.required then -- 610
				return -- 612
			end -- 612
			questionnaireSelections[question.id] = {} -- 613
			questionnaireTexts[question.id] = "" -- 614
		elseif not isQuestionAnswered(question, selected, text) then -- 614
			____error = zh and "请先完成当前必答问题" or "Answer the required question first" -- 616
			render() -- 617
			return -- 618
		end -- 618
		if questionIndex + 1 < #questions then -- 618
			questionIndex = questionIndex + 1 -- 621
			____error = "" -- 622
			render() -- 623
			return -- 624
		end -- 624
		local answers = buildQuestionnaireAnswers(questions, questionnaireSelections, questionnaireTexts) -- 626
		if selectedLLMConfigId <= 0 then -- 626
			____error = zh and "没有可用的模型配置" or "No model configuration is available" -- 628
			render() -- 629
			return -- 630
		end -- 630
		local result = services.respondQuestionnaire(sessionId, pending.id, answers, selectedLLMConfigId) -- 632
		if not result.success then -- 632
			____error = result.message -- 633
		else -- 633
			taskLLMConfigId = selectedLLMConfigId -- 635
			____error = "" -- 636
		end -- 636
		refresh() -- 638
		render() -- 639
	end -- 602
	local function goBack() -- 641
		if voice.phase() ~= "idle" then -- 641
			voice.cancel() -- 642
			return -- 642
		end -- 642
		if isMobileLLMOpen() then -- 642
			return -- 643
		end -- 643
		if editingTitle then -- 643
			cancelTitle() -- 645
			return -- 646
		end -- 646
		if packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 646
			return -- 648
		end -- 648
		if detail.success and not canLeaveRemix(detail.session.status) then -- 648
			____error = "" -- 650
			backNoticeUntil = App.runningTime + 3 -- 651
			render() -- 652
			return -- 653
		end -- 653
		blurInput() -- 655
		notifyProjectChanged() -- 656
		host.visible = false -- 657
		host:removeFromParent(true) -- 658
		onBack() -- 659
	end -- 641
	local function canExport() -- 662
		return not hasActiveTask() and hasPreview() -- 662
	end -- 662
	local function openWorkspace(panel) -- 663
		if voice.phase() ~= "idle" or disposed or workspacePanel or packagePanel or not host.visible or HttpServer.wsConnectionCount > 0 then -- 663
			return -- 664
		end -- 664
		blurInput() -- 665
		if editingTitle then -- 665
			cancelTitle() -- 666
		end -- 666
		workspacePanel = startWorkspacePanel({ -- 667
			state = workspaceState, -- 668
			panel = panel, -- 669
			entry = options.entry, -- 670
			getDetail = function() return detail end, -- 671
			isBusy = hasActiveTask, -- 672
			onModel = function() -- 673
				if not disposed and host.parent and host.visible then -- 673
					configureLLM() -- 674
				end -- 674
			end, -- 673
			canExport = canExport, -- 676
			onExport = function() -- 677
				if disposed or not host.parent or not host.visible or not canExport() then -- 677
					return -- 678
				end -- 678
				packagePanel = startPackagePanel({ -- 679
					mode = "share", -- 680
					entry = options.entry, -- 681
					onClosed = function() -- 682
						packagePanel = nil -- 683
					end -- 682
				}) -- 682
			end, -- 677
			onChanged = function(message) -- 687
				if disposed then -- 687
					return -- 688
				end -- 688
				____error = message or "" -- 689
				local ____opt_20 = options.onProjectChanged -- 689
				if ____opt_20 ~= nil then -- 689
					____opt_20(options.entry) -- 690
				end -- 690
				refresh() -- 691
				render() -- 692
			end, -- 687
			onClose = function() -- 694
				workspacePanel = nil -- 695
			end -- 694
		}) -- 694
	end -- 663
	render = function() -- 699
		local oldQuestionOffset = questionScroll and questionScroll.offset.y or 0 -- 700
		questionScroll = nil -- 701
		local visibleError = ____error ~= "" and ____error or (backNoticeUntil > App.runningTime and (zh and "Agent 工作中，请先停止再返回" or "Stop the Agent before going back") or "") -- 702
		errorLabel = nil -- 710
		voiceMeter = reference() -- 711
		swipeRevision = swipeRevision + 1 -- 713
		swipeDragging = false -- 714
		swipeBackPending = false -- 715
		local layout = (((tostring(App.safeArea.width) .. ":") .. tostring(App.safeArea.height)) .. ":") .. tostring(voice.phase() == "idle") -- 716
		local ____temp_24 -- 717
		if editingTitle and layout == inputLayout then -- 717
			____temp_24 = titleInputNode -- 717
		else -- 717
			____temp_24 = nil -- 717
		end -- 717
		local keptTitleInput = ____temp_24 -- 717
		local restoreTitleFocus = titleInput.isFocused() -- 718
		if keptTitleInput ~= nil then -- 718
			keptTitleInput:removeFromParent(false) -- 719
		end -- 719
		if not keptTitleInput then -- 719
			titleInput.unmount() -- 721
			titleInputNode = nil -- 722
		end -- 722
		local ____temp_29 = voice.phase() == "idle" and layout == inputLayout and not (detail.success and detail.pendingQuestionnaire) -- 726
		if ____temp_29 then -- 726
			local ____opt_27 = inputRef.current -- 726
			____temp_29 = (____opt_27 and ____opt_27.tag) == "remix-input" -- 726
		end -- 726
		local keptInput = ____temp_29 and inputRef.current or nil -- 725
		if keptInput ~= nil then -- 725
			keptInput:removeFromParent(false) -- 729
		end -- 729
		transcript.node:removeFromParent(false) -- 730
		local restoreInputFocus = promptInput.isFocused() -- 731
		if not keptInput then -- 731
			promptInput.unmount() -- 733
			inputRef = reference() -- 734
		end -- 734
		host:removeAllChildren() -- 736
		inputLayout = layout -- 737
		host.scaleX = App.devicePixelRatio -- 738
		host.scaleY = App.devicePixelRatio -- 739
		local ____App_visualSize_32 = App.visualSize -- 740
		local width = ____App_visualSize_32.width -- 740
		local height = ____App_visualSize_32.height -- 740
		local safe = getLayoutArea() -- 741
		local left = safe.x -- 742
		local bottom = safe.y -- 743
		local state = detail.success and detail.session or nil -- 745
		local workMode = state and resolveRemixWorkMode(state) or draftWorkMode -- 746
		local stopping = hasActiveTask() -- 747
		local layoutComposerBottom = 60 -- 748
		local layoutComposerHeight = 54 -- 749
		local layoutModeBottom = 122 -- 750
		local layoutComposerTop = 164 -- 751
		layoutTranscriptBottom = layoutComposerTop + 12 -- 752
		local contentWidth = safe.width - 32 -- 753
		local voicePhase = voice.phase() -- 754
		local voiceActive = voicePhase ~= "idle" -- 755
		local meterWidth = math.max(24, contentWidth - 152) -- 756
		local voiceLabel = voicePhase == "opening" and (zh and "正在打开麦克风…" or "Opening microphone…") or (voicePhase == "waiting" and (zh and "等待开口…" or "Waiting for speech…") or (voicePhase == "recording" and (zh and "正在收音…" or "Listening…") or (zh and "DeepSeek 正在转写…" or "Transcribing with DeepSeek…"))) -- 757
		local inputWidth = contentWidth - 24 -- 761
		local modeStartX = left + 26 -- 763
		local ____detail_success_33 -- 765
		if detail.success then -- 765
			____detail_success_33 = detail.pendingQuestionnaire -- 765
		else -- 765
			____detail_success_33 = nil -- 765
		end -- 765
		local questionnaire = ____detail_success_33 -- 765
		local question = questionnaire and questionnaire.schema.questions[questionIndex + 1] -- 766
		local questionPromptWidth = contentWidth - 32 -- 767
		local questionPromptHeight = question and measureWrappedTextHeight(question.prompt, questionPromptWidth, 16) or 0 -- 768
		local questionOptions = question and question.type ~= "text" and __TS__ArraySlice(question.options or ({}), 0, 8) or ({}) -- 769
		local questionAnswerHeight = #questionOptions > 0 and 40 + 43 * (#questionOptions - 1) or 92 -- 770
		local questionCardHeight = math.max(150, safe.height - 188) -- 771
		local questionBodyHeight = 36 + questionPromptHeight + 16 + questionAnswerHeight + 12 -- 772
		local questionAnswerTop = questionBodyHeight - 36 - questionPromptHeight - 16 -- 773
		local questionKey = (tostring(questionnaire and questionnaire.id or 0) .. ":") .. tostring(questionIndex) -- 774
		local questionOffset = questionKey == questionScrollKey and oldQuestionOffset or 0 -- 775
		questionScrollKey = questionKey -- 776
		local questionHasBack = questionIndex > 0 -- 777
		local questionCanSkip = question ~= nil and not question.required -- 778
		local questionActionGap = 8 -- 779
		local questionBackWidth = 76 -- 780
		local questionSkipWidth = 64 -- 781
		local questionSkipX = 16 + (questionHasBack and questionBackWidth + questionActionGap or 0) -- 782
		local questionSubmitX = questionSkipX + (questionCanSkip and questionSkipWidth + questionActionGap or 0) -- 783
		local headerY = getHeaderY(safe) -- 785
		local compactHeaderStatus = useCompactHeaderStatus(safe) -- 786
		compactHeaderStatusActive = compactHeaderStatus -- 787
		local modelButtonWidth = math.max( -- 789
			42, -- 789
			math.min(contentWidth - (voiceEnabled and 132 or 70), 180) -- 789
		) -- 789
		local headerBackX = left + 12 -- 791
		local headerTitleWidth = math.max(40, safe.width - 184) -- 792
		local titleMeasure = Label(goTheme.headingFont, 15, true) -- 793
		titleMeasure.text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15) -- 794
		local headerEditX = left + 52 + math.min(headerTitleWidth, titleMeasure.width) + 2 -- 795
		titleMeasure:cleanup() -- 796
		local selectedConfig = __TS__ArrayFind( -- 797
			llmConfigs, -- 797
			function(____, item) return item.id == selectedLLMConfigId end -- 797
		) -- 797
		local switchPending = hasActiveTask() and taskLLMConfigId > 0 and taskLLMConfigId ~= selectedLLMConfigId -- 798
		local modelName = selectedConfig and selectedConfig.name or (zh and "配置 AI" or "Set up AI") -- 799
		local modelNameLimit = 18 -- 800
		local shortModelName = inputLength(modelName) > modelNameLimit and inputSlice(modelName, 0, modelNameLimit) .. "…" or modelName -- 801
		local modelLabel = ellipsizeSingleLine((switchPending and (zh and "下一轮·" or "Next·") or "") .. shortModelName, modelButtonWidth - 22, 11) -- 802
		local swipeStart = Vec2.zero -- 808
		local swipeAxis = "none" -- 809
		local pageRef = reference() -- 810
		local hitsTranscriptButton -- 811
		hitsTranscriptButton = function(node, world) -- 811
			if not node.visible then -- 811
				return false -- 812
			end -- 812
			if node.tag == "remix-copy" or node.tag == "remix-latest" or node.tag == "remix-action-continue" or node.tag == "remix-action-start-development" then -- 812
				local p = node:convertToNodeSpace(world) -- 819
				if p.x >= 0 and p.y >= 0 and p.x <= node.width and p.y <= node.height then -- 819
					return true -- 820
				end -- 820
			end -- 820
			local hit = false -- 822
			node:eachChild(function(child) -- 823
				hit = hitsTranscriptButton(child, world) -- 824
				return hit -- 825
			end) -- 823
			return hit -- 827
		end -- 811
		local ____toNode_86 = toNode -- 829
		local ____React_createElement_85 = React.createElement -- 829
		local ____array_84 = __TS__SparseArrayNew( -- 829
			"node", -- 829
			{ -- 829
				tag = "remix-scene", -- 829
				x = -width / 2, -- 829
				y = -height / 2, -- 829
				width = width, -- 829
				height = height, -- 829
				anchorX = 0, -- 829
				anchorY = 0 -- 829
			}, -- 829
			React.createElement( -- 829
				"node", -- 829
				{ -- 829
					tag = "remix-focus-observer", -- 829
					order = 1000, -- 829
					width = width, -- 829
					height = height, -- 829
					anchorX = 0, -- 829
					anchorY = 0, -- 829
					touchEnabled = true, -- 829
					swallowTouches = false, -- 829
					swallowMouseWheel = false, -- 829
					onTapFilter = function(touch) -- 829
						touch.enabled = false -- 843
						if editingTitle or packagePanel or workspacePanel or swipeBackPending or not host.visible or HttpServer.wsConnectionCount > 0 then -- 843
							return -- 845
						end -- 845
						local input = inputRef.current -- 846
						local point = input and input:convertToNodeSpace(touch.worldLocation) -- 847
						local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 848
						dismissedComposition = not inside and promptInput.isComposing() -- 849
						if not inside then -- 849
							blurInput() -- 850
						end -- 850
						if not inside and not questionnaire and touch.first ~= false and touch.location.y >= bottom + layoutTranscriptBottom and touch.location.y < bottom + safe.height - 64 and not hitsTranscriptButton(transcript.node, touch.worldLocation) then -- 850
							touch.enabled = true -- 860
						end -- 860
					end, -- 842
					onTapBegan = function(touch) -- 842
						swipeStart = touch.location -- 864
						swipeAxis = "none" -- 865
						swipeDragging = false -- 866
						swipeLastMotion = App.runningTime -- 867
						local ____opt_42 = pageRef.current -- 867
						if ____opt_42 ~= nil then -- 867
							____opt_42:stopAllActions() -- 868
						end -- 868
					end, -- 863
					onTapMoved = function(touch) -- 863
						swipeLastMotion = App.runningTime -- 871
						local delta = touch.location:sub(swipeStart) -- 872
						if swipeAxis == "none" and math.max( -- 872
							math.abs(delta.x), -- 873
							math.abs(delta.y) -- 873
						) >= 12 then -- 873
							swipeAxis = math.abs(delta.x) > math.abs(delta.y) * 1.2 and "horizontal" or "vertical" -- 874
						end -- 874
						swipeDragging = swipeAxis == "horizontal" -- 876
						if pageRef.current and swipeDragging then -- 876
							pageRef.current.x = math.min(0, delta.x) * 0.18 -- 878
						end -- 878
					end, -- 870
					onTapEnded = function(touch) -- 870
						swipeLastMotion = App.runningTime -- 881
						local delta = touch.location:sub(swipeStart) -- 882
						swipeDragging = false -- 883
						if swipeBackPending then -- 883
							return -- 884
						end -- 884
						local requested = swipeAxis ~= "vertical" and resolveFeedGesture(delta.x, delta.y, safe.width, safe.height) == "play" -- 885
						local leaving = requested and (not detail.success or canLeaveRemix(detail.session.status)) -- 886
						local page = pageRef.current -- 887
						if not page or not requested and page.x == 0 then -- 887
							return -- 888
						end -- 888
						local duration = (leaving or App.reducedMotion) and 0 or 0.16 -- 889
						local revision = swipeRevision -- 890
						swipeBackPending = true -- 891
						if not leaving then -- 891
							page:perform(Move(duration, page.position, Vec2.zero, Ease.OutQuad)) -- 893
						end -- 893
						thread(function() -- 895
							sleep(duration) -- 896
							if disposed or revision ~= swipeRevision or not host.parent then -- 896
								return -- 897
							end -- 897
							swipeBackPending = false -- 898
							if requested and host.visible and HttpServer.wsConnectionCount == 0 then -- 898
								refresh() -- 900
								goBack() -- 901
							else -- 901
								page.position = Vec2.zero -- 902
							end -- 902
						end) -- 895
					end -- 880
				} -- 880
			), -- 880
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 880
		) -- 880
		local ____React_createElement_83 = React.createElement -- 880
		local ____array_82 = __TS__SparseArrayNew( -- 880
			"node", -- 880
			{tag = "remix-page", ref = pageRef}, -- 880
			React.createElement( -- 880
				"node", -- 880
				{ -- 880
					tag = "remix-back", -- 880
					x = headerBackX, -- 880
					y = headerY, -- 880
					width = 32, -- 880
					height = 44, -- 880
					anchorX = 0, -- 880
					anchorY = 0, -- 880
					touchEnabled = true, -- 880
					swallowTouches = true, -- 880
					onMount = pressFeedback, -- 880
					onTapped = goBack -- 880
				}, -- 880
				React.createElement(GoIcon, {name = "back", x = 4, y = 12, size = 20}) -- 880
			) -- 880
		) -- 880
		local ____temp_44 -- 923
		if not editingTitle then -- 923
			____temp_44 = React.createElement( -- 923
				"clip-node", -- 923
				{ -- 923
					x = left + 52, -- 923
					y = headerY, -- 923
					width = headerTitleWidth, -- 923
					height = 44, -- 923
					anchorX = 0, -- 923
					anchorY = 0, -- 923
					stencil = React.createElement( -- 923
						"draw-node", -- 923
						{x = headerTitleWidth / 2, y = 22}, -- 923
						React.createElement("rect-shape", {width = headerTitleWidth, height = 44, fillColor = 4294967295}) -- 923
					) -- 923
				}, -- 923
				React.createElement( -- 923
					"label", -- 923
					{ -- 923
						tag = "remix-title", -- 923
						x = 0, -- 923
						y = 29, -- 923
						anchorX = 0, -- 923
						fontName = goTheme.headingFont, -- 923
						fontSize = 15, -- 923
						text = ellipsizeSingleLine(options.entry.title, headerTitleWidth, 15), -- 923
						color3 = 3159339, -- 923
						alignment = "Left" -- 923
					} -- 923
				), -- 923
				React.createElement("label", { -- 923
					tag = "remix-status-text", -- 923
					x = 0, -- 923
					y = 10, -- 923
					anchorX = 0, -- 923
					fontName = fontName, -- 923
					fontSize = 10, -- 923
					text = questionnaire and (zh and "等待你的回答" or "Waiting for your answer") or (stopping and (zh and "Dora 正在创作…" or "Dora is working…") or (zh and (pendingProject and "新项目" or "已保存到本地") or (pendingProject and "New project" or "Saved locally"))), -- 923
					color3 = 8159855, -- 923
					alignment = "Left" -- 923
				}) -- 923
			) -- 923
		else -- 923
			____temp_44 = nil -- 976
		end -- 976
		__TS__SparseArrayPush(____array_82, ____temp_44) -- 976
		local ____temp_45 -- 977
		if not editingTitle then -- 977
			____temp_45 = React.createElement( -- 977
				ActionButton, -- 978
				{ -- 978
					tag = "remix-play", -- 978
					x = left + safe.width - 92, -- 978
					y = headerY + 8, -- 978
					width = 70, -- 978
					height = 32, -- 978
					text = "GO!", -- 978
					primary = true, -- 978
					disabled = voiceActive or stopping or not hasPreview(), -- 978
					onTapped = function() -- 978
						refresh() -- 988
						if not host.visible or #__TS__ObjectKeys(workspaceState.failedBuilds) > 0 or workspacePanel or hasActiveTask() or HttpServer.wsConnectionCount > 0 or not hasPreview() then -- 988
							return -- 997
						end -- 997
						blurInput() -- 998
						notifyProjectChanged() -- 999
						host.visible = false -- 1000
						onPlay(options.entry) -- 1001
					end -- 987
				} -- 987
			) -- 987
		else -- 987
			____temp_45 = nil -- 1004
		end -- 1004
		__TS__SparseArrayPush(____array_82, ____temp_45) -- 1004
		local ____temp_50 -- 1005
		if not editingTitle then -- 1005
			____temp_50 = React.createElement( -- 1005
				"node", -- 1005
				{ -- 1005
					tag = "remix-title-edit", -- 1005
					x = headerEditX, -- 1005
					y = headerY + 11, -- 1005
					width = 32, -- 1005
					height = 36, -- 1005
					anchorX = 0, -- 1005
					anchorY = 0, -- 1005
					touchEnabled = true, -- 1005
					swallowTouches = true, -- 1005
					onMount = pressFeedback, -- 1005
					onTapped = function() -- 1005
						if voice.phase() ~= "idle" or not host.visible or workspacePanel or packagePanel or isMobileLLMOpen() or HttpServer.wsConnectionCount > 0 then -- 1005
							return -- 1018
						end -- 1018
						blurInput() -- 1019
						titleDraft = options.entry.title -- 1020
						titleError = "" -- 1021
						editingTitle = true -- 1022
						render() -- 1023
						titleInput.deferFocus() -- 1024
					end -- 1017
				}, -- 1017
				React.createElement(GoIcon, {name = "edit", x = 8, y = 10, size = 16}) -- 1017
			) -- 1017
		else -- 1017
			local ____React_createElement_49 = React.createElement -- 1017
			local ____temp_46 -- 1031
			if not keptTitleInput then -- 1031
				____temp_46 = React.createElement( -- 1031
					"node", -- 1031
					{ -- 1031
						tag = "remix-title-input", -- 1031
						x = left + 52, -- 1031
						y = headerY + 7, -- 1031
						width = safe.width - 152, -- 1031
						height = 36, -- 1031
						anchorX = 0, -- 1031
						anchorY = 0, -- 1031
						onMount = function(node) -- 1031
							titleInputNode = node -- 1041
							titleInput.mount(node) -- 1042
						end -- 1040
					} -- 1040
				) -- 1040
			else -- 1040
				____temp_46 = nil -- 1045
			end -- 1045
			local ____TS__ArrayMap_result_48 = __TS__ArrayMap( -- 1046
				{false, true}, -- 1046
				function(____, confirm) return React.createElement( -- 1046
					"node", -- 1046
					{ -- 1046
						tag = confirm and "remix-title-confirm" or "remix-title-cancel", -- 1046
						x = left + safe.width - (confirm and 50 or 90), -- 1046
						y = headerY + 7, -- 1046
						width = 36, -- 1046
						height = 36, -- 1046
						anchorX = 0, -- 1046
						anchorY = 0, -- 1046
						touchEnabled = true, -- 1046
						swallowTouches = true, -- 1046
						onMount = pressFeedback, -- 1046
						onTapped = confirm and confirmTitle or cancelTitle -- 1046
					}, -- 1046
					React.createElement(RoundedSurface, {width = 36, height = 36, radius = 10, fillColor = confirm and 4294958960 or 4293848805}), -- 1046
					React.createElement(GoIcon, {name = confirm and "check" or "close", x = 9, y = 9, size = 18}) -- 1046
				) end -- 1046
			) -- 1046
			local ____temp_47 -- 1064
			if titleError ~= "" then -- 1064
				____temp_47 = React.createElement("label", { -- 1064
					x = left + 52, -- 1064
					y = headerY, -- 1064
					anchorX = 0, -- 1064
					fontName = fontName, -- 1064
					fontSize = 10, -- 1064
					text = titleError, -- 1064
					color3 = 10053197 -- 1064
				}) -- 1064
			else -- 1064
				____temp_47 = nil -- 1066
			end -- 1066
			____temp_50 = ____React_createElement_49( -- 1029
				"node", -- 1029
				nil, -- 1029
				____temp_46, -- 1029
				____TS__ArrayMap_result_48, -- 1046
				____temp_47 -- 1046
			) -- 1046
		end -- 1046
		__TS__SparseArrayPush( -- 1046
			____array_82, -- 1046
			____temp_50, -- 1046
			React.createElement(RoundedSurface, { -- 1046
				x = left + 22, -- 1046
				y = headerY - 36, -- 1046
				width = safe.width - 44, -- 1046
				height = 0.6, -- 1046
				radius = 0, -- 1046
				fillColor = 407919929 -- 1046
			}), -- 1046
			React.createElement( -- 1046
				"node", -- 1046
				{y = headerY - 34}, -- 1046
				__TS__ArrayMap( -- 1071
					{"files", "changes", "logs", "settings"}, -- 1071
					function(____, name, i) return React.createElement( -- 1071
						"node", -- 1071
						{ -- 1071
							tag = "remix-tool-" .. name, -- 1071
							x = left + 22 + i * 68, -- 1071
							width = 62, -- 1071
							height = 30, -- 1071
							anchorX = 0, -- 1071
							anchorY = 0, -- 1071
							touchEnabled = true, -- 1071
							swallowTouches = true, -- 1071
							onMount = pressFeedback, -- 1071
							onTapped = function() return openWorkspace(name) end -- 1071
						}, -- 1071
						React.createElement(GoIcon, {name = name, x = 4, y = 7.5, size = 15}), -- 1071
						React.createElement("label", { -- 1071
							x = 24, -- 1071
							y = 15, -- 1071
							anchorX = 0, -- 1071
							fontName = fontName, -- 1071
							fontSize = 11, -- 1071
							text = zh and ({"文件", "修改", "日志", "设置"})[i + 1] or ({"Files", "Changes", "Logs", "Settings"})[i + 1], -- 1071
							color3 = 8159855, -- 1071
							alignment = "Left" -- 1071
						}) -- 1071
					) end -- 1071
				) -- 1071
			) -- 1071
		) -- 1071
		local ____temp_51 -- 1098
		if not hasTranscriptContent() and not questionnaire then -- 1098
			____temp_51 = React.createElement( -- 1098
				"node", -- 1098
				{tag = "remix-welcome", x = left + safe.width / 2, y = bottom + layoutTranscriptBottom + (safe.height - 112 - layoutTranscriptBottom) / 2}, -- 1098
				React.createElement( -- 1098
					"clip-node", -- 1098
					{ -- 1098
						x = -29, -- 1098
						y = 7, -- 1098
						width = 58, -- 1098
						height = 58, -- 1098
						anchorX = 0, -- 1098
						anchorY = 0, -- 1098
						stencil = React.createElement(RoundedStencil, {width = 58, height = 58, radius = 14}) -- 1098
					}, -- 1098
					React.createElement("sprite", { -- 1098
						file = "Image/GoUI/mascot.png", -- 1098
						x = 29, -- 1098
						y = 29, -- 1098
						scaleX = 58 / 128, -- 1098
						scaleY = 58 / 128 -- 1098
					}) -- 1098
				), -- 1098
				React.createElement("label", { -- 1098
					x = 0, -- 1098
					y = -12, -- 1098
					fontName = fontName, -- 1098
					fontSize = 21, -- 1098
					text = zh and "从一个想法开始" or "Start with an idea", -- 1098
					color3 = 4278069 -- 1098
				}), -- 1098
				React.createElement("label", { -- 1098
					x = 0, -- 1098
					y = -47, -- 1098
					fontName = fontName, -- 1098
					fontSize = 13, -- 1098
					text = zh and "你想做一款什么样的游戏？" or "What would you like to create?", -- 1098
					color3 = 9147006 -- 1098
				}) -- 1098
			) -- 1098
		else -- 1098
			____temp_51 = nil -- 1132
		end -- 1132
		__TS__SparseArrayPush(____array_82, ____temp_51) -- 1132
		local ____temp_60 -- 1133
		if questionnaire and question then -- 1133
			local ____React_createElement_59 = React.createElement -- 1133
			local ____array_58 = __TS__SparseArrayNew( -- 1133
				"node", -- 1133
				{ -- 1133
					tag = "remix-questionnaire", -- 1133
					x = left + 16, -- 1133
					y = bottom + 72, -- 1133
					width = contentWidth, -- 1133
					height = questionCardHeight, -- 1133
					anchorX = 0, -- 1133
					anchorY = 0 -- 1133
				}, -- 1133
				React.createElement(RoundedSurface, { -- 1133
					width = contentWidth, -- 1133
					height = questionCardHeight, -- 1133
					radius = 20, -- 1133
					topColor = 4294638581, -- 1133
					bottomColor = 4294638581, -- 1133
					borderWidth = 1, -- 1133
					borderColor = 4292007621, -- 1133
					shadow = true -- 1133
				}), -- 1133
				React.createElement( -- 1133
					"custom-node", -- 1133
					{onCreate = function() -- 1133
						local viewportHeight = questionCardHeight - 72 -- 1155
						local scroll = ScrollArea({ -- 1156
							width = contentWidth - 32, -- 1157
							height = viewportHeight, -- 1158
							paddingX = 0, -- 1159
							paddingY = 0, -- 1160
							scrollBar = false -- 1161
						}) -- 1161
						scroll.tag = "remix-question-scroll" -- 1166
						questionMaxOffset = math.max(0, questionBodyHeight - viewportHeight) -- 1167
						scroll.position = Vec2(contentWidth / 2, 60 + viewportHeight / 2) -- 1168
						local body = toNode(React.createElement( -- 1169
							"node", -- 1169
							{ -- 1169
								width = contentWidth - 32, -- 1169
								height = questionBodyHeight, -- 1169
								x = 0, -- 1169
								y = viewportHeight, -- 1169
								anchorX = 0, -- 1169
								anchorY = 1 -- 1169
							}, -- 1169
							React.createElement( -- 1169
								"label", -- 1169
								{ -- 1169
									x = 0, -- 1169
									y = questionBodyHeight - 8, -- 1169
									anchorX = 0, -- 1169
									anchorY = 1, -- 1169
									fontName = fontName, -- 1169
									fontSize = 12, -- 1169
									text = (((tostring(questionIndex + 1) .. " / ") .. tostring(#questionnaire.schema.questions)) .. " · ") .. questionnaire.schema.title, -- 1169
									textWidth = contentWidth - 32, -- 1169
									alignment = "Left", -- 1169
									color3 = 9072679 -- 1169
								} -- 1169
							), -- 1169
							React.createElement("label", { -- 1169
								tag = "remix-question-prompt", -- 1169
								x = 0, -- 1169
								y = questionBodyHeight - 36, -- 1169
								anchorX = 0, -- 1169
								anchorY = 1, -- 1169
								fontName = fontName, -- 1169
								fontSize = 16, -- 1169
								text = question.prompt, -- 1169
								textWidth = questionPromptWidth, -- 1169
								alignment = "Left", -- 1169
								color3 = 3159339 -- 1169
							}), -- 1169
							question.type ~= "text" and __TS__ArrayMap( -- 1196
								questionOptions, -- 1197
								function(____, option, optionIndex) return React.createElement( -- 1197
									ChoiceButton, -- 1198
									{ -- 1198
										tag = (("remix-question-" .. question.id) .. "-option-") .. option.id, -- 1198
										x = 0, -- 1198
										y = questionAnswerTop - 40 - optionIndex * 43, -- 1198
										width = contentWidth - 32, -- 1198
										text = option.label .. (option.recommended and (zh and "（推荐）" or " (recommended)") or ""), -- 1198
										selected = __TS__ArrayIndexOf(questionnaireSelections[question.id] or ({}), option.id) >= 0, -- 1198
										onTapped = function() -- 1198
											local selected = questionnaireSelections[question.id] or ({}) -- 1206
											local ____question_id_55 = question.id -- 1207
											local ____temp_54 -- 1208
											if question.type == "single_choice" then -- 1208
												____temp_54 = {option.id} -- 1209
											else -- 1209
												local ____temp_53 -- 1210
												if __TS__ArrayIndexOf(selected, option.id) >= 0 then -- 1210
													____temp_53 = __TS__ArrayFilter( -- 1211
														selected, -- 1211
														function(____, id) return id ~= option.id end -- 1211
													) -- 1211
												else -- 1211
													local ____array_52 = __TS__SparseArrayNew(table.unpack(selected)) -- 1211
													__TS__SparseArrayPush(____array_52, option.id) -- 1211
													____temp_53 = {__TS__SparseArraySpread(____array_52)} -- 1212
												end -- 1212
												____temp_54 = ____temp_53 -- 1210
											end -- 1210
											questionnaireSelections[____question_id_55] = ____temp_54 -- 1207
											render() -- 1213
										end -- 1205
									} -- 1205
								) end -- 1205
							) or React.createElement("node", { -- 1205
								tag = "remix-question-input", -- 1205
								ref = inputRef, -- 1205
								x = 0, -- 1205
								y = questionAnswerTop - 92, -- 1205
								width = contentWidth - 32, -- 1205
								height = 92, -- 1205
								anchorX = 0, -- 1205
								anchorY = 0, -- 1205
								onMount = promptInput.mount -- 1205
							}) -- 1205
						)) -- 1205
						if body then -- 1205
							scroll.view:addChild(body) -- 1232
						end -- 1232
						scroll:resetSize(contentWidth - 32, viewportHeight, contentWidth - 32, questionBodyHeight) -- 1233
						scroll.offset = Vec2( -- 1234
							0, -- 1234
							math.max( -- 1234
								0, -- 1234
								math.min(questionOffset, questionBodyHeight - viewportHeight) -- 1234
							) -- 1234
						) -- 1234
						scroll.view:moveAndCullItems(Vec2.zero) -- 1235
						questionScroll = scroll -- 1236
						return scroll -- 1237
					end} -- 1154
				) -- 1154
			) -- 1154
			local ____questionHasBack_56 -- 1241
			if questionHasBack then -- 1241
				____questionHasBack_56 = React.createElement( -- 1241
					ActionButton, -- 1242
					{ -- 1242
						tag = "remix-question-back", -- 1242
						x = 16, -- 1242
						y = 12, -- 1242
						width = questionBackWidth, -- 1242
						text = zh and "上一步" or "Back", -- 1242
						onTapped = function() -- 1242
							questionIndex = questionIndex - 1 -- 1249
							render() -- 1250
						end -- 1248
					} -- 1248
				) -- 1248
			else -- 1248
				____questionHasBack_56 = nil -- 1253
			end -- 1253
			__TS__SparseArrayPush(____array_58, ____questionHasBack_56) -- 1253
			local ____questionCanSkip_57 -- 1254
			if questionCanSkip then -- 1254
				____questionCanSkip_57 = React.createElement( -- 1254
					ActionButton, -- 1255
					{ -- 1255
						tag = "remix-question-skip", -- 1255
						x = questionSkipX, -- 1255
						y = 12, -- 1255
						width = questionSkipWidth, -- 1255
						text = zh and "跳过" or "Skip", -- 1255
						onTapped = function() return advanceQuestionnaire(true) end -- 1255
					} -- 1255
				) -- 1255
			else -- 1255
				____questionCanSkip_57 = nil -- 1263
			end -- 1263
			__TS__SparseArrayPush( -- 1263
				____array_58, -- 1263
				____questionCanSkip_57, -- 1263
				React.createElement( -- 1263
					ActionButton, -- 1264
					{ -- 1264
						tag = "remix-question-submit", -- 1264
						x = questionSubmitX, -- 1264
						y = 12, -- 1264
						width = contentWidth - questionSubmitX - 16, -- 1264
						text = questionIndex + 1 == #questionnaire.schema.questions and (zh and "提交回答" or "Submit") or (zh and "下一步" or "Next"), -- 1264
						primary = true, -- 1264
						onTapped = function() -- 1264
							if not dismissedComposition then -- 1264
								advanceQuestionnaire() -- 1272
							end -- 1272
							dismissedComposition = false -- 1273
						end -- 1271
					} -- 1271
				) -- 1271
			) -- 1271
			____temp_60 = ____React_createElement_59(__TS__SparseArraySpread(____array_58)) -- 1133
		else -- 1133
			____temp_60 = nil -- 1277
		end -- 1277
		__TS__SparseArrayPush(____array_82, ____temp_60) -- 1277
		local ____temp_61 -- 1278
		if visibleError ~= "" then -- 1278
			____temp_61 = React.createElement( -- 1278
				"label", -- 1278
				{ -- 1278
					tag = "remix-error", -- 1278
					x = left + 20, -- 1278
					y = bottom + (questionnaire and 58 or layoutComposerTop + composerGap), -- 1278
					anchorX = 0, -- 1278
					anchorY = 0, -- 1278
					fontName = fontName, -- 1278
					fontSize = 13, -- 1278
					text = visibleError, -- 1278
					textWidth = contentWidth, -- 1278
					alignment = "Left", -- 1278
					color3 = 16739179, -- 1278
					onMount = function(label) -- 1278
						errorLabel = label -- 1292
					end -- 1291
				} -- 1291
			) -- 1291
		else -- 1291
			____temp_61 = nil -- 1295
		end -- 1295
		__TS__SparseArrayPush(____array_82, ____temp_61) -- 1295
		local ____temp_65 -- 1296
		if questionnaire == nil and voiceActive then -- 1296
			local ____React_createElement_64 = React.createElement -- 1296
			local ____array_63 = __TS__SparseArrayNew( -- 1296
				"node", -- 1296
				nil, -- 1296
				React.createElement(ActionButton, { -- 1296
					tag = "remix-voice-cancel", -- 1296
					x = left + 16, -- 1296
					y = bottom + 64, -- 1296
					width = 64, -- 1296
					height = 40, -- 1296
					text = zh and "取消" or "Cancel", -- 1296
					onTapped = voice.cancel -- 1296
				}), -- 1296
				React.createElement( -- 1296
					"label", -- 1296
					{ -- 1296
						x = left + 16 + contentWidth / 2, -- 1296
						y = bottom + 90, -- 1296
						fontName = fontName, -- 1296
						fontSize = 13, -- 1296
						text = ellipsizeSingleLine(voiceLabel, meterWidth, 13), -- 1296
						color3 = 6253120 -- 1296
					} -- 1296
				), -- 1296
				React.createElement( -- 1296
					"node", -- 1296
					{x = left + 16 + (contentWidth - meterWidth) / 2, y = bottom + 75}, -- 1296
					React.createElement( -- 1296
						"draw-node", -- 1296
						nil, -- 1296
						React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.border}) -- 1296
					), -- 1296
					React.createElement( -- 1296
						"node", -- 1296
						{tag = "remix-voice-level", ref = voiceMeter, scaleX = displayedVoiceLevel, visible = displayedVoiceLevel > 0}, -- 1296
						React.createElement( -- 1296
							"draw-node", -- 1296
							nil, -- 1296
							React.createElement("rect-shape", {centerX = meterWidth / 2, width = meterWidth, height = 3, fillColor = goTheme.brand}) -- 1296
						) -- 1296
					) -- 1296
				) -- 1296
			) -- 1296
			local ____temp_62 -- 1307
			if voicePhase == "waiting" or voicePhase == "recording" then -- 1307
				____temp_62 = React.createElement(ActionButton, { -- 1307
					tag = "remix-voice-finish", -- 1307
					x = left + 16 + contentWidth - 64, -- 1307
					y = bottom + 64, -- 1307
					width = 64, -- 1307
					height = 40, -- 1307
					text = zh and "完成" or "Done", -- 1307
					onTapped = voice.finish -- 1307
				}) -- 1307
			else -- 1307
				____temp_62 = nil -- 1309
			end -- 1309
			__TS__SparseArrayPush(____array_63, ____temp_62) -- 1309
			____temp_65 = ____React_createElement_64(__TS__SparseArraySpread(____array_63)) -- 1309
		else -- 1309
			____temp_65 = nil -- 1310
		end -- 1310
		__TS__SparseArrayPush(____array_82, ____temp_65) -- 1310
		local ____temp_69 -- 1311
		if questionnaire == nil and not voiceActive then -- 1311
			local ____React_createElement_68 = React.createElement -- 1311
			local ____array_67 = __TS__SparseArrayNew( -- 1311
				"node", -- 1311
				nil, -- 1311
				React.createElement(RoundedSurface, { -- 1311
					x = left + 16, -- 1311
					y = bottom + 16, -- 1311
					width = contentWidth, -- 1311
					height = 148, -- 1311
					radius = 18, -- 1311
					fillColor = goTheme.panel, -- 1311
					borderWidth = 1, -- 1311
					borderColor = goTheme.border -- 1311
				}), -- 1311
				React.createElement(RoundedSurface, { -- 1311
					x = modeStartX - 2, -- 1311
					y = bottom + layoutModeBottom, -- 1311
					width = 110, -- 1311
					height = 30, -- 1311
					radius = 7, -- 1311
					fillColor = 4293717989 -- 1311
				}), -- 1311
				React.createElement( -- 1311
					MobileButton, -- 1324
					{ -- 1324
						tag = "remix-mode-code", -- 1324
						x = modeStartX, -- 1324
						y = bottom + layoutModeBottom + 2, -- 1324
						width = 52, -- 1324
						height = 26, -- 1324
						fontSize = 11, -- 1324
						text = zh and "执行" or "Code", -- 1324
						segmented = true, -- 1324
						selected = workMode == "code", -- 1324
						disabled = not canSubmit(), -- 1324
						onTapped = function() return changeWorkMode("code") end -- 1324
					} -- 1324
				), -- 1324
				React.createElement( -- 1324
					MobileButton, -- 1337
					{ -- 1337
						tag = "remix-mode-plan", -- 1337
						x = modeStartX + 54, -- 1337
						y = bottom + layoutModeBottom + 2, -- 1337
						width = 52, -- 1337
						height = 26, -- 1337
						fontSize = 11, -- 1337
						text = zh and "计划" or "Plan", -- 1337
						segmented = true, -- 1337
						selected = workMode == "plan", -- 1337
						disabled = not canSubmit(), -- 1337
						onTapped = function() return changeWorkMode("plan") end -- 1337
					} -- 1337
				) -- 1337
			) -- 1337
			local ____temp_66 -- 1350
			if not keptInput then -- 1350
				____temp_66 = React.createElement("node", { -- 1350
					tag = "remix-input", -- 1350
					ref = inputRef, -- 1350
					x = left + 28, -- 1350
					y = bottom + layoutComposerBottom, -- 1350
					width = inputWidth, -- 1350
					height = layoutComposerHeight, -- 1350
					anchorX = 0, -- 1350
					anchorY = 0, -- 1350
					onMount = promptInput.mount -- 1350
				}) -- 1350
			else -- 1350
				____temp_66 = nil -- 1362
			end -- 1362
			__TS__SparseArrayPush( -- 1362
				____array_67, -- 1362
				____temp_66, -- 1362
				React.createElement( -- 1362
					"node", -- 1362
					{ -- 1362
						tag = "remix-model-config", -- 1362
						x = left + 28, -- 1362
						y = bottom + 23, -- 1362
						width = modelButtonWidth, -- 1362
						height = 30, -- 1362
						anchorX = 0, -- 1362
						anchorY = 0, -- 1362
						touchEnabled = true, -- 1362
						swallowTouches = true, -- 1362
						onMount = pressFeedback, -- 1362
						onTapped = configureLLM -- 1362
					}, -- 1362
					React.createElement(GoIcon, { -- 1362
						name = "dropdown", -- 1362
						x = modelButtonWidth - 14, -- 1362
						y = 8, -- 1362
						size = 14, -- 1362
						color = 4286349935 -- 1362
					}), -- 1362
					React.createElement("label", { -- 1362
						x = 0, -- 1362
						y = 15, -- 1362
						anchorX = 0, -- 1362
						fontName = fontName, -- 1362
						fontSize = 11, -- 1362
						text = modelLabel, -- 1362
						color3 = 8159855, -- 1362
						alignment = "Left" -- 1362
					}) -- 1362
				) -- 1362
			) -- 1362
			____temp_69 = ____React_createElement_68(__TS__SparseArraySpread(____array_67)) -- 1311
		else -- 1311
			____temp_69 = nil -- 1389
		end -- 1389
		__TS__SparseArrayPush(____array_82, ____temp_69) -- 1389
		local ____temp_70 -- 1390
		if voiceEnabled and not voiceActive and not questionnaire then -- 1390
			____temp_70 = React.createElement( -- 1390
				ActionButton, -- 1390
				{ -- 1390
					tag = "remix-voice", -- 1390
					x = left + safe.width - 128, -- 1390
					y = bottom + 24, -- 1390
					width = 60, -- 1390
					height = 32, -- 1390
					text = zh and "语音" or "Voice", -- 1390
					disabled = not canSubmit(), -- 1390
					onTapped = startVoice -- 1390
				} -- 1390
			) -- 1390
		else -- 1390
			____temp_70 = nil -- 1390
		end -- 1390
		__TS__SparseArrayPush(____array_82, ____temp_70) -- 1390
		local ____temp_81 -- 1391
		if stopping or questionnaire == nil and not voiceActive then -- 1391
			local ____React_createElement_80 = React.createElement -- 1391
			local ____ActionButton_79 = ActionButton -- 1392
			local ____temp_74 = stopping and "remix-stop" or "remix-send" -- 1393
			local ____temp_75 = left + safe.width - 60 -- 1394
			local ____temp_76 = bottom + 24 -- 1395
			local ____temp_77 = stopping and "stop" or "up" -- 1399
			local ____temp_78 = not stopping -- 1400
			local ____stopping_73 -- 1402
			if stopping then -- 1402
				____stopping_73 = stopRequested or (state and state.currentTaskFinalizing) == true -- 1402
			else -- 1402
				____stopping_73 = not canSubmit() -- 1402
			end -- 1402
			____temp_81 = ____React_createElement_80( -- 1391
				____ActionButton_79, -- 1392
				{ -- 1392
					tag = ____temp_74, -- 1392
					x = ____temp_75, -- 1392
					y = ____temp_76, -- 1392
					width = 32, -- 1392
					height = 32, -- 1392
					text = "", -- 1392
					icon = ____temp_77, -- 1392
					primary = ____temp_78, -- 1392
					danger = stopping, -- 1392
					disabled = ____stopping_73, -- 1392
					onTapped = function() -- 1392
						if stopping then -- 1392
							stop() -- 1404
						elseif not dismissedComposition then -- 1404
							send() -- 1405
						end -- 1405
						dismissedComposition = false -- 1406
					end -- 1403
				} -- 1403
			) -- 1403
		else -- 1403
			____temp_81 = nil -- 1409
		end -- 1409
		__TS__SparseArrayPush(____array_82, ____temp_81) -- 1409
		__TS__SparseArrayPush( -- 1409
			____array_84, -- 1409
			____React_createElement_83(__TS__SparseArraySpread(____array_82)) -- 1409
		) -- 1409
		local scene = ____toNode_86(____React_createElement_85(__TS__SparseArraySpread(____array_84))) -- 829
		if scene then -- 829
			host:addChild(scene) -- 1414
			if keptInput then -- 1414
				keptInput.position = Vec2(left + 28, bottom + layoutComposerBottom) -- 1416
				keptInput.width = inputWidth -- 1417
				keptInput.height = layoutComposerHeight -- 1418
				local ____opt_87 = pageRef.current -- 1418
				if ____opt_87 ~= nil then -- 1418
					____opt_87:addChild(keptInput) -- 1419
				end -- 1419
			end -- 1419
			if not questionnaire then -- 1419
				transcript.node.position = Vec2( -- 1422
					left + 22, -- 1422
					bottom + getTranscriptBottom() -- 1422
				) -- 1422
				local ____opt_89 = pageRef.current -- 1422
				if ____opt_89 ~= nil then -- 1422
					____opt_89:addChild(transcript.node) -- 1423
				end -- 1423
				updateTranscript() -- 1424
			end -- 1424
		end -- 1424
		if restoreInputFocus and inputRef.current and not keptInput then -- 1424
			promptInput.focus(false) -- 1427
		end -- 1427
		if keptInput then -- 1427
			promptInput.refresh() -- 1428
		end -- 1428
		if keptTitleInput then -- 1428
			local ____opt_91 = pageRef.current -- 1428
			if ____opt_91 ~= nil then -- 1428
				____opt_91:addChild(keptTitleInput) -- 1429
			end -- 1429
		elseif editingTitle and restoreTitleFocus then -- 1429
			titleInput.focus(false) -- 1430
		end -- 1430
		shellRevision = getShellRevision() -- 1431
		displayRevision = remixDisplayRevision(detail) -- 1432
	end -- 699
	attachGamepad( -- 1435
		host, -- 1435
		{ -- 1435
			initialTag = "remix-input", -- 1436
			isEnabled = function() return not workspacePanel and not packagePanel and not disposed end, -- 1437
			onBack = function() -- 1438
				if editingTitle then -- 1438
					cancelTitle() -- 1439
				elseif promptInput.isFocused() then -- 1439
					blurInput() -- 1440
				else -- 1440
					goBack() -- 1441
				end -- 1441
			end, -- 1438
			onScroll = function(amount) -- 1443
				if questionScroll then -- 1443
					questionScroll.offset = Vec2( -- 1445
						0, -- 1445
						math.max( -- 1445
							0, -- 1445
							math.min(questionMaxOffset, questionScroll.offset.y + amount) -- 1445
						) -- 1445
					) -- 1445
					questionScroll.view:moveAndCullItems(Vec2.zero) -- 1446
				else -- 1446
					transcript:scrollBy(amount) -- 1447
				end -- 1447
			end, -- 1443
			onActivate = function(target) -- 1449
				if target.tag == "remix-title-input" or target.tag == "remix-input" or target.tag == "remix-question-input" then -- 1449
					target:emit("GamepadActivate") -- 1451
				else -- 1451
					if promptInput.isComposing() then -- 1451
						blurInput() -- 1454
						return -- 1455
					end -- 1455
					blurInput() -- 1457
					dismissedComposition = false -- 1458
					target:emit("Tapped") -- 1459
				end -- 1459
			end -- 1449
		} -- 1449
	) -- 1449
	host:schedule(function(dt) -- 1463
		if voiceForeground and voice.phase() ~= "idle" then -- 1463
			if not host.visible or packagePanel or workspacePanel or HttpServer.wsConnectionCount > 0 or not canSubmit() then -- 1463
				voice.cancel() -- 1465
			else -- 1465
				voice.tick() -- 1466
			end -- 1466
		end -- 1466
		local meter = voiceMeter.current -- 1468
		if meter then -- 1468
			local target = voice.level() -- 1470
			displayedVoiceLevel = displayedVoiceLevel + (target - displayedVoiceLevel) * math.min(1, dt / 0.08) -- 1471
			meter.scaleX = displayedVoiceLevel -- 1472
			meter.visible = displayedVoiceLevel >= 0.002 -- 1473
		else -- 1473
			displayedVoiceLevel = 0 -- 1474
		end -- 1474
		if (swipeDragging or swipeBackPending) and App.runningTime - swipeLastMotion > 0.5 then -- 1474
			swipeDragging = false -- 1478
			swipeBackPending = false -- 1479
			swipeRevision = swipeRevision + 1 -- 1480
			local ____opt_93 = host:getChildByTag("remix-scene") -- 1480
			local page = ____opt_93 and ____opt_93:getChildByTag("remix-page") -- 1481
			if page ~= nil then -- 1481
				page:perform(Move(App.reducedMotion and 0 or 0.12, page.position, Vec2.zero, Ease.OutQuad)) -- 1482
			end -- 1482
		end -- 1482
		pollElapsed = pollElapsed + dt -- 1484
		if pollElapsed < 0.25 then -- 1484
			return false -- 1485
		end -- 1485
		if swipeDragging or swipeBackPending or transcript:isInteracting() then -- 1485
			return false -- 1486
		end -- 1486
		pollElapsed = 0 -- 1487
		refresh() -- 1488
		if backNoticeUntil > 0 and App.runningTime >= backNoticeUntil then -- 1488
			backNoticeUntil = 0 -- 1490
			render() -- 1491
			return false -- 1492
		end -- 1492
		local next = remixDisplayRevision(detail) -- 1494
		if shellRevision ~= getShellRevision() or compactHeaderStatusActive ~= useCompactHeaderStatus(getLayoutArea()) then -- 1494
			render() -- 1495
		elseif displayRevision ~= next then -- 1495
			updateTranscript() -- 1496
		end -- 1496
		return false -- 1497
	end) -- 1463
	host:onAppChange(function(setting) -- 1499
		if setting == "Locale" then -- 1499
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1500
		end -- 1500
		if setting == "Size" or setting == "Locale" then -- 1500
			render() -- 1501
		end -- 1501
	end) -- 1499
	host:onAppEvent(function(event) -- 1503
		if event == "BackButton" then -- 1503
			if workspacePanel then -- 1503
				workspacePanel:emit("CloseWorkspace") -- 1506
				return -- 1507
			end -- 1507
			if promptInput.isFocused() then -- 1507
				blurInput() -- 1509
			else -- 1509
				goBack() -- 1510
			end -- 1510
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1510
			voiceForeground = false -- 1512
			if voice.phase() ~= "opening" then -- 1512
				voice.cancel() -- 1513
			end -- 1513
			blurInput() -- 1514
			titleInput.blur() -- 1515
		elseif event == "DidEnterForeground" then -- 1515
			voiceForeground = true -- 1516
		end -- 1516
	end) -- 1503
	host:onCleanup(function() -- 1518
		titleInput.unmount() -- 1519
		if workspacePanel ~= nil then -- 1519
			workspacePanel:removeFromParent(true) -- 1520
		end -- 1520
		workspacePanel = nil -- 1521
		if packagePanel ~= nil then -- 1521
			packagePanel:removeFromParent(true) -- 1522
		end -- 1522
		packagePanel = nil -- 1523
		disposed = true -- 1524
		voice.cancel() -- 1525
		blurInput() -- 1526
	end) -- 1518
	host:slot( -- 1528
		"SuspendLocalUI", -- 1528
		function() -- 1528
			voice.cancel() -- 1529
			titleInput.blur() -- 1530
			blurInput() -- 1531
			if workspacePanel then -- 1531
				workspacePanel:emit("SuspendLocalUI") -- 1533
				workspacePanel.visible = false -- 1534
			end -- 1534
			if packagePanel then -- 1534
				packagePanel.visible = false -- 1536
			end -- 1536
		end -- 1528
	) -- 1528
	host:slot( -- 1538
		"ResumePreview", -- 1538
		function(message) -- 1538
			____error = message and (zh and "试玩失败，请修改后重试。" or "Preview failed. Update the game and try again.") or "" -- 1539
			refresh() -- 1540
			render() -- 1541
		end -- 1538
	) -- 1538
	host:slot( -- 1543
		"ResumeLocalUI", -- 1543
		function() -- 1543
			llmConfigs = services.getLLMConfigSummaries() -- 1544
			voiceEnabled = getVoiceKey() ~= nil -- 1545
			if workspacePanel then -- 1545
				workspacePanel.visible = host.visible -- 1546
			end -- 1546
			if packagePanel then -- 1546
				packagePanel.visible = host.visible -- 1547
			end -- 1547
			refresh() -- 1548
			render() -- 1549
		end -- 1543
	) -- 1543
	render() -- 1551
	if needsLLMSetup then -- 1551
		thread(function() -- 1553
			sleep(0) -- 1554
			if not disposed and host.parent then -- 1554
				configureLLM() -- 1555
			end -- 1555
		end) -- 1553
	end -- 1553
	return host -- 1557
end -- 148
return ____exports -- 148