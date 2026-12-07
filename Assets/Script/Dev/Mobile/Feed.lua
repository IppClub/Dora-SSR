-- [tsx]: Feed.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____Description = require("Dev.Mobile.Description") -- 1
local Description = ____Description.Description -- 1
local ____LLMSetup = require("Dev.Mobile.LLMSetup") -- 2
local startMobileLLMManager = ____LLMSetup.startMobileLLMManager -- 2
local isMobileLLMOpen = ____LLMSetup.isMobileLLMOpen -- 2
local getMobileLLMSelection = ____LLMSetup.getMobileLLMSelection -- 2
local ____GestureGuide = require("Dev.Mobile.GestureGuide") -- 3
local createGestureGuide = ____GestureGuide.createGestureGuide -- 3
local ____ProjectPresentation = require("Dev.Mobile.ProjectPresentation") -- 4
local projectDisplayName = ____ProjectPresentation.projectDisplayName -- 4
local ____Cartridge = require("Dev.Mobile.Cartridge") -- 5
local Cartridge = ____Cartridge.Cartridge -- 5
local CartridgeSlot = ____Cartridge.CartridgeSlot -- 5
local ____Theme = require("Dev.Mobile.Theme") -- 6
local goTheme = ____Theme.goTheme -- 6
local ____Motion = require("Dev.Mobile.Motion") -- 7
local pressFeedback = ____Motion.pressFeedback -- 7
local ____Dora = require("Dora") -- 8
local Color = ____Dora.Color -- 8
local Spawn = ____Dora.Spawn -- 8
local Scale = ____Dora.Scale -- 8
local Angle = ____Dora.Angle -- 8
local Opacity = ____Dora.Opacity -- 8
local Sequence = ____Dora.Sequence -- 8
local ____DoraX = require("DoraX") -- 9
local React = ____DoraX.React -- 9
local reference = ____DoraX.reference -- 9
local toNode = ____DoraX.toNode -- 9
local ____Dora = require("Dora") -- 10
local App = ____Dora.App -- 10
local Director = ____Dora.Director -- 10
local Ease = ____Dora.Ease -- 10
local HttpServer = ____Dora.HttpServer -- 10
local Move = ____Dora.Move -- 10
local Node = ____Dora.Node -- 10
local sleep = ____Dora.sleep -- 10
local thread = ____Dora.thread -- 10
local Vec2 = ____Dora.Vec2 -- 10
local ____Mascot = require("Dev.Mobile.Mascot") -- 11
local DoraMascot = ____Mascot.DoraMascot -- 11
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 12
local attachGamepad = ____Gamepad.attachGamepad -- 12
local findGamepadNode = ____Gamepad.findGamepadNode -- 12
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 13
local mobileFontScale = ____Accessibility.mobileFontScale -- 13
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 14
local nextFeedIndex = ____FeedModel.nextFeedIndex -- 15
local visibleFeedPages = ____FeedModel.visibleFeedPages -- 16
local normalizeFeedIndex = ____FeedModel.normalizeFeedIndex -- 17
local resolveDiscoverRefreshTab = ____FeedModel.resolveDiscoverRefreshTab -- 18
local resolveFeedGesture = ____FeedModel.resolveFeedGesture -- 19
local resolveFeedLocation = ____FeedModel.resolveFeedLocation -- 20
local ____TextInput = require("Dev.Mobile.TextInput") -- 26
local createTextInput = ____TextInput.createTextInput -- 26
local ____Controls = require("Dev.Mobile.Controls") -- 27
local MobileButton = ____Controls.MobileButton -- 27
local MobileChoiceButton = ____Controls.MobileChoiceButton -- 27
local MobileNewButton = ____Controls.MobileNewButton -- 27
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 27
local ____Visual = require("Dev.Mobile.Visual") -- 28
local GoIcon = ____Visual.GoIcon -- 28
local roundedRectVerts = ____Visual.roundedRectVerts -- 28
local RoundedStencil = ____Visual.RoundedStencil -- 28
local RoundedSurface = ____Visual.SceneSurface -- 28
local VerticalGradient = ____Visual.VerticalGradient -- 28
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 29
local startPackagePanel = ____PackagePanel.startPackagePanel -- 29
local ____ProjectIndex = require("Dev.Mobile.ProjectIndex") -- 30
local ProjectIndex = ____ProjectIndex.ProjectIndex -- 30
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 31
local normalizeMobileProjectName = ____ProjectCreate.normalizeMobileProjectName -- 31
local Updater = require("Tools.SelfUpdater.Service") -- 33
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 34
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 34
local colors = goTheme -- 72
local fontName = goTheme.font -- 74
local createSheetHeight = 304 -- 75
local createInputHeight = 44 -- 76
local createInputTop = 140 -- 77
local function OverlayActionButton(props) -- 81
	return React.createElement( -- 82
		"node", -- 82
		{ -- 82
			key = props.key, -- 82
			tag = props.tag, -- 82
			x = props.x, -- 82
			y = props.y or 20, -- 82
			width = props.width, -- 82
			height = 48, -- 82
			anchorX = 0, -- 82
			anchorY = 0, -- 82
			touchEnabled = true, -- 82
			swallowTouches = true, -- 82
			onTapped = props.onTapped -- 82
		}, -- 82
		React.createElement( -- 82
			"draw-node", -- 82
			{renderOrder = 2}, -- 82
			React.createElement( -- 82
				"polygon-shape", -- 82
				{ -- 82
					verts = roundedRectVerts(props.width, 48, 14), -- 82
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 82
					borderWidth = goTheme.borderWidth / 2, -- 82
					borderColor = props.danger and goTheme.danger or colors.border -- 82
				} -- 82
			) -- 82
		), -- 82
		React.createElement("label", { -- 82
			x = props.width / 2, -- 82
			y = 24, -- 82
			fontName = fontName, -- 82
			fontSize = props.fontSize or 17, -- 82
			text = props.text, -- 82
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 82
			renderOrder = 3 -- 82
		}) -- 82
	) -- 82
end -- 81
local function conciseDescription(text, limit) -- 90
	local length = (utf8.len(text)) or 0 -- 91
	if length <= limit then -- 91
		return text -- 92
	end -- 92
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 93
	return string.sub(text, 1, stop - 1) .. "…" -- 94
end -- 90
local function formatTransferBytes(bytes) -- 97
	if bytes < 1024 then -- 97
		return tostring(math.floor(bytes)) .. " B" -- 98
	end -- 98
	local value = bytes -- 99
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 100
	for ____, unit in ipairs(units) do -- 101
		value = value / 1024 -- 102
		if value < 1024 or unit == "TiB" then -- 102
			return (string.format("%.1f", value) .. " ") .. unit -- 103
		end -- 103
	end -- 103
	return tostring(math.floor(bytes)) .. " B" -- 105
end -- 97
function ____exports.startMobileFeed(options) -- 108
	local host, submitCreate, updatePanel, render, refreshDiscover -- 108
	local function getLocalEntries(dirtyProjectPath) -- 109
		return __TS__ArrayMap( -- 110
			options.getLocalEntries(dirtyProjectPath), -- 110
			function(____, entry) return __TS__ObjectAssign( -- 110
				{}, -- 110
				entry, -- 110
				{title = projectDisplayName(entry.workDir, entry.title)} -- 110
			) end -- 110
		) -- 110
	end -- 109
	local getDiscoverEntries = options.getDiscoverEntries -- 111
	local onPlay = options.onPlay -- 112
	local onRemix = options.onRemix -- 113
	local prepare = options.prepare -- 114
	local syncDiscover = options.syncDiscover -- 115
	local canShare = App.platform ~= "Web" -- 116
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 117
	local tab = "local" -- 118
	local index = 0 -- 119
	local drag = Vec2.zero -- 120
	local dragAxis = "none" -- 121
	local discoverError = "" -- 122
	local preparing = false -- 123
	local transitioning = false -- 124
	local prepareStatus = "" -- 125
	local prepareProgress = 0 -- 126
	local prepareTransferredBytes = 0 -- 127
	local prepareCanceled = false -- 128
	local synchronizing = false -- 129
	local syncConfirmation -- 130
	local syncFailure = "" -- 131
	local managementOpen = false -- 132
	local catalogSyncing = false -- 133
	local catalogStatus = "" -- 134
	local catalogStatusView -- 135
	local repairResourceId = "" -- 136
	local userSelectedTab = false -- 137
	local active = true -- 138
	local leaving = false -- 139
	local packagePanel -- 140
	local settingsOpen = false -- 141
	local createOpen = false -- 142
	local projectIndexOpen = false -- 143
	local indexSortCaches = {["local"] = {}, discover = {}} -- 144
	local createName = "" -- 145
	local createLanguage = "typescript" -- 146
	local dismissedCreateComposition = false -- 147
	local createError = "" -- 148
	local gamepadUsed = false -- 149
	local returnEntry = options.initialEntry -- 150
	local ____opt_0 = options.initialEntries -- 150
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 152
	local ____opt_2 = options.initialEntries -- 152
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 151
	local cardRef = reference() -- 155
	local mouthMask = reference() -- 156
	local launchRef = reference() -- 157
	local cableRef = reference() -- 158
	local slotRef = reference() -- 159
	local lastTouchTime = App.runningTime -- 160
	local guideShown = false -- 161
	local lastTapTime = -1 -- 162
	local transitionRevision = 0 -- 163
	local guidePlayed = false -- 164
	local function cancelGuide() -- 165
		lastTouchTime = App.runningTime -- 166
		guideShown = false -- 167
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 167
		if ____opt_5 ~= nil then -- 167
			____opt_5:removeFromParent(true) -- 168
		end -- 168
	end -- 165
	local indexRef = reference() -- 170
	local infoRef = reference() -- 171
	local headerRef = reference() -- 172
	local menuRef = reference() -- 173
	local swapRef = reference() -- 174
	local gearRef = reference() -- 175
	local dragStartX = 0 -- 176
	local dragStartY = 0 -- 177
	local dragSampleTime = 0 -- 178
	local dragVelocityX = 0 -- 179
	local createInputRef = reference() -- 180
	local discover = getDiscoverEntries() -- 181
	local ____local = getLocalEntries() -- 182
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 184
	tab = initialLocation.tab -- 185
	index = initialLocation.index -- 186
	host = Node() -- 188
	host.tag = "mobile-feed" -- 189
	host.scaleX = App.devicePixelRatio -- 190
	host.scaleY = App.devicePixelRatio -- 191
	host:addTo(Director.systemUI) -- 192
	local function isActive() -- 194
		return active and not leaving and host.parent ~= nil -- 194
	end -- 194
	local function closeSettings() -- 196
		if not settingsOpen then -- 196
			return -- 197
		end -- 197
		settingsOpen = false -- 198
		if gearRef.current then -- 198
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 199
		end -- 199
		local menu = menuRef.current -- 200
		if not menu or App.reducedMotion then -- 200
			render() -- 202
			return -- 203
		end -- 203
		menu:perform(Spawn( -- 205
			Opacity(0.16, menu.opacity, 0), -- 207
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 208
			Move( -- 209
				0.16, -- 209
				menu.position, -- 209
				Vec2(menu.x, menu.y + 6), -- 209
				Ease.InQuad -- 209
			) -- 209
		)) -- 209
		thread(function() -- 212
			sleep(0.16) -- 213
			if isActive() and menuRef.current == menu then -- 213
				render() -- 214
			end -- 214
		end) -- 212
	end -- 196
	local function entries() -- 217
		return tab == "discover" and discover or ____local -- 217
	end -- 217
	local function current() -- 218
		return entries()[normalizeFeedIndex( -- 218
			index, -- 218
			#entries() -- 218
		) + 1] -- 218
	end -- 218
	local rememberedEntryKey = "" -- 219
	local function rememberCurrent() -- 220
		local item = current() -- 221
		if item == nil or not options.onCurrentEntryChanged then -- 221
			return -- 222
		end -- 222
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 223
		if key == rememberedEntryKey then -- 223
			return -- 224
		end -- 224
		rememberedEntryKey = key -- 225
		rememberedEntries[item.kind] = item -- 226
		options.onCurrentEntryChanged(item) -- 227
	end -- 220
	local function canEditCreate() -- 229
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 229
	end -- 229
	local createInput = createTextInput({ -- 230
		fontSize = math.floor(16 * mobileFontScale), -- 231
		singleLine = true, -- 232
		background = colors.background, -- 233
		getText = function() return createName end, -- 234
		setText = function(text) -- 235
			createName = text -- 236
		end, -- 235
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 238
		isEnabled = canEditCreate, -- 239
		onReturn = function() -- 240
			submitCreate() -- 241
			return true -- 242
		end -- 240
	}) -- 240
	local blurCreateInput = createInput.blur -- 245
	local function closeCreate() -- 246
		blurCreateInput() -- 247
		createOpen = false -- 248
		createName = "" -- 249
		createError = "" -- 250
		render() -- 251
	end -- 246
	local function openCreate() -- 253
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 253
			return -- 254
		end -- 254
		projectIndexOpen = false -- 255
		createOpen = true -- 256
		createLanguage = "typescript" -- 257
		createName = "" -- 258
		dismissedCreateComposition = false -- 259
		createError = "" -- 260
		render() -- 261
		createInput.deferFocus() -- 262
	end -- 253
	local function openProjectIndex() -- 264
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 264
			return -- 265
		end -- 265
		if tab == "local" then -- 265
			____local = getLocalEntries() -- 266
		end -- 266
		projectIndexOpen = true -- 267
		render() -- 268
	end -- 264
	submitCreate = function() -- 270
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 270
			return -- 271
		end -- 271
		if createInput.isComposing() then -- 271
			return -- 272
		end -- 272
		local name = normalizeMobileProjectName(createName) -- 273
		if not name then -- 273
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 275
			render() -- 276
			return -- 277
		end -- 277
		local language = createLanguage -- 279
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 280
		blurCreateInput() -- 281
		createOpen = false -- 282
		createName = "" -- 283
		render() -- 284
		onRemix( -- 285
			draftEntry, -- 285
			function() return options.createProject(draftEntry.title, language) end -- 285
		) -- 285
	end -- 270
	local function openPackage(mode, path, pickOnOpen) -- 288
		if pickOnOpen == nil then -- 288
			pickOnOpen = false -- 288
		end -- 288
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 288
			return -- 300
		end -- 300
		projectIndexOpen = false -- 301
		settingsOpen = false -- 302
		render() -- 303
		packagePanel = startPackagePanel({ -- 304
			mode = mode, -- 305
			path = path, -- 306
			pickOnOpen = pickOnOpen, -- 307
			entry = current(), -- 308
			onNew = openCreate, -- 309
			onClosed = function() -- 310
				packagePanel = nil -- 311
			end, -- 310
			onImported = function(entry, play) -- 313
				if not isActive() then -- 313
					return -- 314
				end -- 314
				____local = getLocalEntries(entry.workDir) -- 315
				local imported = __TS__ArrayFind( -- 316
					____local, -- 316
					function(____, item) return item.workDir == entry.workDir end -- 316
				) or entry -- 316
				returnEntry = imported -- 317
				local location = resolveFeedLocation(____local, discover, imported) -- 318
				tab = "local" -- 319
				index = location.index -- 320
				render() -- 321
				if play then -- 321
					onPlay(imported) -- 322
				end -- 322
			end -- 313
		}) -- 313
	end -- 288
	local updateAvailable = Updater.getState().available -- 327
	local function openUpdate() -- 328
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 328
			return -- 329
		end -- 329
		if not Updater.getState().available then -- 329
			Updater.checkForUpdates() -- 330
		end -- 330
		updatePanel = createGoUpdaterPanel(function() -- 331
			updatePanel = nil -- 331
		end) -- 331
		updatePanel:addTo(Director.systemUI) -- 332
	end -- 328
	local receiveElapsed = 0 -- 334
	host:schedule(function(dt) -- 335
		receiveElapsed = receiveElapsed + dt -- 336
		if receiveElapsed < 0.5 then -- 336
			return false -- 337
		end -- 337
		receiveElapsed = 0 -- 338
		local available = Updater.getState().available -- 339
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 339
			updateAvailable = available -- 341
			render() -- 342
		end -- 342
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 342
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 342
				local guide = createGestureGuide(zh) -- 365
				guide.order = 500 -- 366
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 367
				host:addChild(guide) -- 368
				guideShown = true -- 369
				guidePlayed = true -- 370
			end -- 370
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 372
			if path ~= "" then -- 372
				openPackage("receive", path) -- 373
			end -- 373
		end -- 373
		return false -- 375
	end) -- 335
	local function setTab(next) -- 378
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 378
			return -- 379
		end -- 379
		userSelectedTab = true -- 380
		returnEntry = nil -- 381
		if tab == next then -- 381
			return -- 382
		end -- 382
		if createOpen then -- 382
			blurCreateInput() -- 384
			createOpen = false -- 385
			createName = "" -- 386
			createError = "" -- 387
		end -- 387
		local direction = next == "discover" and 1 or -1 -- 389
		local ____App_reducedMotion_7 -- 390
		if App.reducedMotion then -- 390
			____App_reducedMotion_7 = nil -- 390
		else -- 390
			____App_reducedMotion_7 = cardRef.current -- 390
		end -- 390
		local outgoing = ____App_reducedMotion_7 -- 390
		if outgoing ~= nil then -- 390
			outgoing:removeFromParent(false) -- 391
		end -- 391
		tab = next -- 392
		local target = rememberedEntries[next] -- 393
		local ____temp_10 -- 394
		if target == nil then -- 394
			____temp_10 = nil -- 394
		else -- 394
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 394
		end -- 394
		local location = ____temp_10 -- 394
		index = (location and location.tab) == next and location.index or 0 -- 395
		render() -- 396
		if not App.reducedMotion then -- 396
			local incoming = launchRef.current -- 398
			if incoming then -- 398
				incoming:perform(Spawn( -- 400
					Opacity(0.24, 0, 1), -- 402
					Move( -- 403
						0.43, -- 403
						Vec2(incoming.x + direction * 52, incoming.y), -- 403
						incoming.position, -- 403
						Ease.OutBack -- 403
					), -- 403
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 404
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 405
				)) -- 405
			end -- 405
			local ____opt_13 = infoRef.current -- 405
			if ____opt_13 ~= nil then -- 405
				____opt_13:perform(Spawn( -- 408
					Opacity(0.31, 0, 1), -- 408
					Move( -- 408
						0.31, -- 408
						Vec2(0, -16), -- 408
						Vec2.zero, -- 408
						Ease.OutCubic -- 408
					) -- 408
				)) -- 408
			end -- 408
			local ____opt_15 = swapRef.current -- 408
			if ____opt_15 ~= nil then -- 408
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 409
			end -- 409
			if outgoing then -- 409
				local ghost = Node() -- 411
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 412
				local disable -- 413
				disable = function(node) -- 413
					node.touchEnabled = false -- 414
					node:eachChild(function(child) -- 415
						disable(child) -- 416
						return false -- 417
					end) -- 415
				end -- 413
				disable(outgoing) -- 420
				ghost:addChild(outgoing) -- 421
				host:addChild(ghost) -- 422
				outgoing:perform(Spawn( -- 423
					Opacity(0.19, outgoing.opacity, 0), -- 423
					Move( -- 423
						0.19, -- 423
						outgoing.position, -- 423
						Vec2(-direction * 48, 0), -- 423
						Ease.OutCubic -- 423
					) -- 423
				)) -- 423
				thread(function() -- 424
					sleep(0.2) -- 425
					if ghost.parent then -- 425
						ghost:removeFromParent(true) -- 426
					end -- 426
				end) -- 424
			end -- 424
		end -- 424
	end -- 378
	local function activate(action, item) -- 431
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 431
			return -- 432
		end -- 432
		if item.webPlayUrl then -- 432
			render() -- 434
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 435
			if url then -- 435
				App:openURL(url) -- 436
			end -- 436
			return -- 437
		end -- 437
		item.launchError = nil -- 439
		local function done() -- 440
			returnEntry = item -- 441
			local ____temp_17 -- 442
			if action == "play" then -- 442
				____temp_17 = onPlay(item) -- 442
			else -- 442
				____temp_17 = onRemix(item) -- 442
			end -- 442
			return ____temp_17 -- 442
		end -- 440
		if item.kind == "local" or item.installed then -- 440
			done() -- 445
			return -- 446
		end -- 446
		preparing = true -- 448
		prepareProgress = 0 -- 449
		prepareTransferredBytes = 0 -- 450
		prepareCanceled = false -- 451
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 452
		render() -- 453
		local repairIncomplete = repairResourceId == item.id -- 454
		repairResourceId = "" -- 455
		prepare( -- 456
			item, -- 456
			repairIncomplete, -- 456
			function(progress, message, transferredBytes) -- 456
				if not isActive() then -- 456
					return -- 457
				end -- 457
				prepareProgress = math.max( -- 458
					0, -- 458
					math.min(1, progress) -- 458
				) -- 458
				if transferredBytes ~= nil then -- 458
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 459
				end -- 459
				prepareStatus = message -- 460
				render() -- 461
			end, -- 456
			function(success, ready, message, repairable) -- 462
				if not isActive() then -- 462
					return -- 463
				end -- 463
				preparing = false -- 464
				if not success or not ready then -- 464
					repairResourceId = repairable and item.id or "" -- 466
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 467
					render() -- 468
					return -- 469
				end -- 469
				item.fileName = ready.fileName -- 471
				item.workDir = ready.workDir -- 472
				item.installed = true -- 473
				prepareStatus = "" -- 474
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 474
					done() -- 475
				else -- 475
					render() -- 476
				end -- 476
			end, -- 462
			function() return prepareCanceled or not isActive() end -- 477
		) -- 477
	end -- 431
	local function cancelPrepare() -- 479
		if not preparing or prepareCanceled then -- 479
			return -- 480
		end -- 480
		prepareCanceled = true -- 481
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 482
		render() -- 483
	end -- 479
	local function closeManagement() -- 485
		managementOpen = false -- 485
		render() -- 485
	end -- 485
	local function openManagement() -- 486
		local item = current() -- 487
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 487
			return -- 489
		end -- 489
		managementOpen = not managementOpen -- 490
		render() -- 491
	end -- 486
	local function dismissSyncConfirmation() -- 493
		syncConfirmation = nil -- 493
		render() -- 493
	end -- 493
	local function synchronize(item, force) -- 494
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 494
			return -- 496
		end -- 496
		syncConfirmation = nil -- 497
		managementOpen = false -- 498
		preparing = true -- 499
		synchronizing = true -- 500
		prepareProgress = 0 -- 501
		prepareTransferredBytes = 0 -- 502
		prepareCanceled = false -- 503
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 504
		render() -- 505
		options.sync( -- 506
			item, -- 506
			force, -- 506
			function(progress, message, transferredBytes) -- 506
				if not isActive() then -- 506
					return -- 507
				end -- 507
				prepareProgress = math.max( -- 508
					0, -- 508
					math.min(1, progress) -- 508
				) -- 508
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 509
				prepareStatus = message -- 510
				render() -- 511
			end, -- 506
			function(success, ready, message, forceable) -- 512
				if not isActive() then -- 512
					return -- 513
				end -- 513
				preparing = false -- 514
				synchronizing = false -- 515
				if success and ready then -- 515
					____local = getLocalEntries(ready.workDir) -- 517
					discover = getDiscoverEntries() -- 518
					local sameEntry = __TS__ArrayFindIndex( -- 519
						____local, -- 519
						function(____, entry) return entry.fileName == item.fileName end -- 519
					) -- 519
					local sameResource = __TS__ArrayFindIndex( -- 520
						____local, -- 520
						function(____, entry) -- 520
							local ____opt_18 = entry.resource -- 520
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 520
							local ____opt_20 = item.resource -- 520
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 520
						end -- 520
					) -- 520
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 521
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 522
				else -- 522
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 524
					if not force and forceable and not prepareCanceled then -- 524
						syncFailure = prepareStatus -- 526
						syncConfirmation = item -- 527
					end -- 527
				end -- 527
				render() -- 530
			end, -- 512
			function() return prepareCanceled or not isActive() end -- 531
		) -- 531
	end -- 494
	local function commit(action) -- 534
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 534
			return -- 535
		end -- 535
		if action == "play" or action == "remix" then -- 535
			local card = cardRef.current -- 537
			if card then -- 537
				card.position = Vec2.zero -- 538
			end -- 538
		end -- 538
		repeat -- 538
			local ____switch107 = action -- 538
			local ____cond107 = ____switch107 == "previous" or ____switch107 == "next" -- 538
			if ____cond107 then -- 538
				do -- 538
					returnEntry = nil -- 543
					local target = nextFeedIndex( -- 544
						index + (action == "next" and 1 or -1), -- 544
						#entries(), -- 544
						tab -- 544
					) -- 544
					if target == index then -- 544
						local card = cardRef.current -- 546
						if card then -- 546
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 547
						end -- 547
						return -- 548
					end -- 548
					transitionRevision = transitionRevision + 1 -- 550
					local revision = transitionRevision -- 550
					local duration = App.reducedMotion and 0 or 0.32 -- 551
					local function finish() -- 552
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 552
							return -- 553
						end -- 553
						index = target -- 554
						transitioning = false -- 555
						App:vibrate(0.012) -- 556
						render() -- 557
					end -- 552
					local card = cardRef.current -- 559
					if duration > 0 and card then -- 559
						transitioning = "browse" -- 561
						card:perform(Move( -- 562
							duration, -- 562
							card.position, -- 562
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 562
							Ease.OutCubic -- 562
						)) -- 562
						thread(function() -- 563
							sleep(duration) -- 564
							finish() -- 565
						end) -- 563
					else -- 563
						finish() -- 567
					end -- 567
					return -- 568
				end -- 568
			end -- 568
			____cond107 = ____cond107 or ____switch107 == "play" -- 568
			if ____cond107 then -- 568
				do -- 568
					local item = current() -- 571
					local cartridge = launchRef.current -- 572
					local slot = slotRef.current -- 573
					if not cartridge or App.reducedMotion or item and item.webPlayUrl then -- 573
						activate("play", item) -- 575
						return -- 576
					end -- 576
					transitioning = "play" -- 578
					transitionRevision = transitionRevision + 1 -- 579
					local revision = transitionRevision -- 579
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 580
						local node = ref.current -- 581
						if node then -- 581
							node:perform(Opacity(0.16, node.opacity, 0)) -- 582
						end -- 582
					end -- 582
					local slotX = App.safeArea.left - 30 -- 584
					local mouthX = slotX + 143.5 -- 585
					local fit = math.min(1, 216 / cartridge.height) -- 586
					local halfWidth = cartridge.width * fit / 2 -- 587
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 588
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 589
					if slot then -- 589
						slot:stopAllActions() -- 591
						slot:perform(Spawn( -- 592
							Opacity(0.22, slot.opacity, 1), -- 592
							Move( -- 592
								0.22, -- 592
								slot.position, -- 592
								Vec2(slotX, cartridge.y - 140), -- 592
								Ease.OutCubic -- 592
							) -- 592
						)) -- 592
					end -- 592
					if mouthMask.current then -- 592
						mouthMask.current:perform(Move( -- 595
							0.22, -- 595
							mouthMask.current.position, -- 595
							Vec2(mouthX, 0), -- 595
							Ease.OutCubic -- 595
						)) -- 595
					end -- 595
					cartridge:stopAllActions() -- 597
					cartridge:perform(Sequence( -- 598
						Spawn( -- 599
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 600
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 601
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 602
						), -- 602
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 604
					)) -- 604
					thread(function() -- 606
						sleep(0.74) -- 607
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 607
							return -- 608
						end -- 608
						transitioning = false -- 609
						activate("play", item) -- 610
					end) -- 606
					return -- 612
				end -- 612
			end -- 612
			____cond107 = ____cond107 or ____switch107 == "remix" -- 612
			if ____cond107 then -- 612
				activate( -- 615
					"remix", -- 615
					current() -- 615
				) -- 615
				return -- 616
			end -- 616
			do -- 616
				return -- 618
			end -- 618
		until true -- 618
	end -- 534
	local function openAgentConfig() -- 622
		settingsOpen = false -- 623
		render() -- 624
		startMobileLLMManager({ -- 625
			coveredNode = host, -- 626
			selectedId = getMobileLLMSelection(), -- 627
			onSelected = function() -- 628
			end, -- 628
			onClose = function() -- 629
				if isActive() then -- 629
					render() -- 630
				end -- 630
			end -- 629
		}) -- 629
	end -- 622
	local function switchMode() -- 634
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 634
			return -- 635
		end -- 635
		leaving = true -- 636
		options.onSwitchMode() -- 637
	end -- 634
	host:slot("SwitchUIMode", switchMode) -- 639
	render = function(forResize) -- 640
		if forResize == nil then -- 640
			forResize = false -- 640
		end -- 640
		if not isActive() then -- 640
			return -- 641
		end -- 641
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 641
			transitionRevision = transitionRevision + 1 -- 644
			transitioning = false -- 645
		end -- 645
		catalogStatusView = nil -- 647
		cardRef = reference() -- 648
		mouthMask = reference() -- 649
		launchRef = reference() -- 650
		cableRef = reference() -- 651
		slotRef = reference() -- 652
		infoRef = reference() -- 653
		indexRef = reference() -- 654
		local safeContentWidth = App.safeArea.width - 40 -- 656
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 657
			300, -- 657
			math.floor(safeContentWidth * 0.42) -- 657
		) -- 657
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 658
		local ____createOpen_27 = createOpen -- 659
		if ____createOpen_27 then -- 659
			local ____opt_25 = createInputRef.current -- 659
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 659
		end -- 659
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 659
		local restoreFocus = createInput.isFocused() -- 660
		if keptInput ~= nil then -- 660
			keptInput:removeFromParent(false) -- 661
		end -- 661
		if not keptInput then -- 661
			createInput.unmount() -- 663
			createInputRef = reference() -- 664
		end -- 664
		local createPanelRef = reference() -- 666
		host:removeAllChildren() -- 667
		host.scaleX = App.devicePixelRatio -- 668
		host.scaleY = App.devicePixelRatio -- 669
		local ____App_visualSize_30 = App.visualSize -- 670
		local width = ____App_visualSize_30.width -- 670
		local height = ____App_visualSize_30.height -- 670
		local safe = App.safeArea -- 671
		local left = safe.left -- 672
		local bottom = safe.bottom -- 673
		local usableWidth = safe.width -- 674
		local usableHeight = safe.height -- 675
		local wide = usableWidth >= 760 -- 676
		local compact = not wide and usableHeight < 700 -- 677
		local shortLandscape = wide and usableHeight < 500 -- 678
		local data = entries() -- 680
		index = normalizeFeedIndex(index, #data) -- 681
		local item = current() -- 682
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 683
		rememberCurrent() -- 686
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 687
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 688
		local infoHeight = 132 -- 689
		local bottomSpace = horizontal and 28 or math.max( -- 690
			48, -- 690
			math.min(80, usableHeight * 0.09) -- 690
		) -- 690
		local actionsY = bottom + bottomSpace -- 691
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 692
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 693
		local descriptionY = infoTop - 24 -- 694
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 695
		local coverScale = math.max( -- 696
			0.4, -- 697
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 698
		) -- 698
		local coverWidth = 236 * coverScale -- 700
		local coverHeight = 308 * coverScale -- 701
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 702
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 703
		local restCoverY = coverY + coverHeight / 2 -- 704
		local gestureHintY = bottom + 18 -- 705
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 707
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 708
		local actionHeight = 44 -- 709
		local actionFontSize = math.floor(15 * mobileFontScale) -- 710
		local actionGap = 6 -- 711
		local actionWidth = math.min( -- 712
			106, -- 712
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 712
		) -- 712
		local pages = visibleFeedPages(index, #data, tab) -- 713
		local headerRenderOrder = 1000 -- 714
		local ____array_35 = __TS__SparseArrayNew( -- 714
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 716
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 717
		) -- 717
		__TS__SparseArrayPush( -- 717
			____array_35, -- 717
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 718
			{ -- 719
				tag = "mobile-feed-import", -- 719
				icon = "plus", -- 719
				text = zh and "导入作品包" or "Import package", -- 719
				run = function() return openPackage("add", nil, true) end -- 719
			}, -- 719
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 720
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 721
		) -- 721
		local settingsActions = {__TS__SparseArraySpread(____array_35)} -- 715
		local settingsHeight = 12 + #settingsActions * 48 -- 723
		local function feedInputBlocked() -- 726
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 726
		end -- 726
		local ____toNode_99 = toNode -- 729
		local ____React_createElement_98 = React.createElement -- 729
		local ____array_97 = __TS__SparseArrayNew( -- 729
			"node", -- 729
			{ -- 729
				tag = "mobile-feed-scene", -- 729
				x = -width / 2, -- 729
				y = -height / 2, -- 729
				width = width, -- 729
				height = height, -- 729
				anchorX = 0, -- 729
				anchorY = 0, -- 729
				touchEnabled = true, -- 729
				onTapBegan = function() -- 729
					if feedInputBlocked() then -- 729
						return -- 740
					end -- 740
					cancelGuide() -- 741
					drag = Vec2.zero -- 742
					dragAxis = "none" -- 743
					dragSampleTime = App.runningTime -- 744
					dragVelocityX = 0 -- 745
					local ____opt_36 = cardRef.current -- 745
					if ____opt_36 ~= nil then -- 745
						____opt_36:stopAllActions() -- 746
					end -- 746
					local ____opt_38 = launchRef.current -- 746
					if ____opt_38 ~= nil then -- 746
						____opt_38:stopAllActions() -- 747
					end -- 747
					local ____opt_40 = slotRef.current -- 747
					if ____opt_40 ~= nil then -- 747
						____opt_40:stopAllActions() -- 748
					end -- 748
					local ____opt_42 = cableRef.current -- 748
					if ____opt_42 ~= nil then -- 748
						____opt_42:stopAllActions() -- 749
					end -- 749
					local ____opt_44 = launchRef.current -- 749
					dragStartX = (____opt_44 and ____opt_44.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 750
					local ____opt_46 = cardRef.current -- 750
					dragStartY = ____opt_46 and ____opt_46.y or 0 -- 751
					if indexRef.current then -- 751
						indexRef.current.opacity = 1 -- 752
					end -- 752
				end, -- 739
				onTapMoved = function(touch) -- 739
					if feedInputBlocked() then -- 739
						return -- 755
					end -- 755
					drag = drag:add(touch.delta) -- 756
					local elapsed = App.runningTime - dragSampleTime -- 757
					if elapsed > 0 then -- 757
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 758
					end -- 758
					dragSampleTime = App.runningTime -- 759
					if dragAxis == "none" and math.max( -- 759
						math.abs(drag.x), -- 760
						math.abs(drag.y) -- 760
					) >= 12 then -- 760
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 761
						if dragAxis == "horizontal" and infoRef.current then -- 761
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 762
						end -- 762
					end -- 762
					if not preparing and not transitioning and cardRef.current then -- 762
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 765
						if dragAxis == "horizontal" and slotRef.current then -- 765
							local distance = drag.x + dragStartX / 0.3 -- 767
							local progress = math.max( -- 768
								0, -- 768
								math.min(1, -distance / 115) -- 768
							) -- 768
							slotRef.current.opacity = math.min(1, progress * 2) -- 769
							slotRef.current.x = left - 220 + progress * 190 -- 770
							if launchRef.current then -- 770
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 772
									distance * 0.3, -- 772
									42, -- 772
									math.max(0, width - 70 - coverX - coverWidth) -- 772
								)) -- 772
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 773
								local ____launchRef_current_49 = launchRef.current -- 774
								local ____temp_48 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 774
								launchRef.current.scaleY = ____temp_48 -- 774
								____launchRef_current_49.scaleX = ____temp_48 -- 774
								slotRef.current.y = launchRef.current.y - 140 -- 775
								local cable = cableRef.current -- 776
								if cable then -- 776
									local reach = math.max( -- 778
										0, -- 778
										math.min(1, distance / 115) -- 778
									) -- 778
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 779
									cable.opacity = reach -- 780
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 781
								end -- 781
							end -- 781
						end -- 781
						cardRef.current.position = offset -- 785
					end -- 785
				end, -- 754
				onTapEnded = function() -- 754
					if feedInputBlocked() then -- 754
						return -- 789
					end -- 789
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 790
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 790
						lastTapTime = -1 -- 792
						commit("remix") -- 793
						return -- 794
					end -- 794
					lastTapTime = isTap and App.runningTime or -1 -- 796
					local action = resolveFeedGesture( -- 797
						dragAxis == "horizontal" and drag.x or 0, -- 798
						dragAxis == "vertical" and drag.y or 0, -- 799
						usableWidth, -- 800
						usableHeight, -- 801
						false, -- 802
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 803
					) -- 803
					drag = Vec2.zero -- 805
					dragAxis = "none" -- 806
					if indexRef.current then -- 806
						indexRef.current.opacity = 1 -- 807
					end -- 807
					if action == "remix" then -- 807
						local cable = cableRef.current -- 809
						local card = launchRef.current -- 809
						local item = current() -- 809
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 809
							transitioning = "remix" -- 811
							transitionRevision = transitionRevision + 1 -- 812
							local revision = transitionRevision -- 812
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 813
							cable:perform(Spawn( -- 814
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 814
								Opacity(0.12, cable.opacity, 1) -- 814
							)) -- 814
							thread(function() -- 815
								sleep(0.24) -- 816
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 816
									return -- 817
								end -- 817
								App:vibrate(0.012) -- 818
								sleep(0.12) -- 819
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 819
									return -- 820
								end -- 820
								transitioning = false -- 821
								render() -- 822
								activate("remix", item) -- 823
							end) -- 815
							return -- 825
						end -- 825
					end -- 825
					if action ~= "play" then -- 825
						local duration = App.reducedMotion and 0 or 0.23 -- 829
						local slot = slotRef.current -- 830
						local launch = launchRef.current -- 831
						local info = infoRef.current -- 832
						local cable = cableRef.current -- 833
						if cable then -- 833
							cable:perform(Spawn( -- 834
								Opacity(duration, cable.opacity, 0), -- 834
								Move( -- 834
									duration, -- 834
									cable.position, -- 834
									Vec2(width + 8, cable.y), -- 834
									Ease.OutCubic -- 834
								) -- 834
							)) -- 834
						end -- 834
						if slot then -- 834
							slot:perform(Spawn( -- 836
								Opacity(duration, slot.opacity, 0), -- 837
								Move( -- 837
									duration, -- 837
									slot.position, -- 837
									Vec2(left - 220, slot.y), -- 837
									Ease.OutCubic -- 837
								) -- 837
							)) -- 837
						end -- 837
						if launch then -- 837
							launch:perform(Spawn( -- 840
								Move( -- 842
									duration, -- 842
									launch.position, -- 842
									Vec2(coverX + coverWidth / 2, restCoverY), -- 842
									Ease.OutCubic -- 842
								), -- 842
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 843
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 844
							)) -- 844
						end -- 844
						if info then -- 844
							info:perform(Opacity(duration, info.opacity, 1)) -- 847
						end -- 847
					end -- 847
					if action == "none" and cardRef.current then -- 847
						local card = cardRef.current -- 850
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 851
					end -- 851
					commit(action) -- 853
				end, -- 788
				onMouseWheel = function(delta) -- 788
					if feedInputBlocked() then -- 788
						return -- 856
					end -- 856
					cancelGuide() -- 857
					commit(delta.y > 0 and "previous" or "next") -- 858
				end -- 855
			}, -- 855
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 855
			React.createElement( -- 855
				"node", -- 855
				{ -- 855
					order = 1, -- 855
					tag = "mobile-feed-slot", -- 855
					ref = slotRef, -- 855
					x = left - 220, -- 855
					y = coverY + (coverHeight - 280) / 2, -- 855
					opacity = 0 -- 855
				}, -- 855
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 855
			), -- 855
			React.createElement( -- 855
				"node", -- 855
				{ -- 855
					tag = "mobile-feed-remix-cable", -- 855
					ref = cableRef, -- 855
					x = width + 8, -- 855
					y = coverY + coverHeight / 2, -- 855
					opacity = 0, -- 855
					order = 3 -- 855
				}, -- 855
				React.createElement(RoundedSurface, { -- 855
					x = 0, -- 855
					y = -32, -- 855
					width = 16, -- 855
					height = 64, -- 855
					radius = 3, -- 855
					fillColor = 4280695863, -- 855
					borderWidth = goTheme.borderWidth, -- 855
					borderColor = 4285895812 -- 855
				}), -- 855
				React.createElement( -- 855
					"draw-node", -- 855
					{onMount = function(board) -- 855
						do -- 855
							local pin = 0 -- 868
							while pin < 8 do -- 868
								local lane = pin - 3.5 -- 869
								local y = lane * 7 -- 870
								local endY = lane * 14 -- 871
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 872
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 873
								board:drawPolyline( -- 874
									{ -- 874
										Vec2(10, y), -- 874
										Vec2(bend, y), -- 874
										Vec2( -- 874
											bend + math.abs(endY - y), -- 874
											endY -- 874
										), -- 874
										Vec2(width + 8, endY) -- 874
									}, -- 874
									1.15, -- 874
									copper, -- 874
									false -- 874
								) -- 874
								board:drawSegment( -- 875
									Vec2(-2, y), -- 875
									Vec2(8, y), -- 875
									1.9, -- 875
									Color(goTheme.brand) -- 875
								) -- 875
								local via = Vec2( -- 876
									bend + math.abs(endY - y), -- 876
									endY -- 876
								) -- 876
								board:drawDot(via, 2.6, copper) -- 877
								board:drawDot( -- 878
									via, -- 878
									1.1, -- 878
									Color(goTheme.panel) -- 878
								) -- 878
								pin = pin + 1 -- 868
							end -- 868
						end -- 868
					end} -- 867
				) -- 867
			) -- 867
		) -- 867
		local ____React_createElement_95 = React.createElement -- 867
		local ____array_94 = __TS__SparseArrayNew( -- 867
			"node", -- 867
			{visible = not projectIndexOpen, order = 2}, -- 867
			React.createElement( -- 867
				"node", -- 867
				{ -- 867
					order = 100, -- 867
					width = width, -- 867
					height = height, -- 867
					anchorX = 0, -- 867
					anchorY = 0, -- 867
					touchEnabled = true, -- 867
					swallowTouches = false, -- 867
					onTapFilter = function(touch) -- 867
						touch.enabled = false -- 892
						cancelGuide() -- 893
					end -- 891
				} -- 891
			) -- 891
		) -- 891
		local ____createOpen_68 -- 896
		if createOpen then -- 896
			____createOpen_68 = nil -- 896
		else -- 896
			local ____temp_67 -- 896
			if item ~= nil then -- 896
				local ____React_createElement_66 = React.createElement -- 896
				local ____temp_65 = { -- 896
					width = width, -- 896
					height = height, -- 896
					anchorX = 0, -- 896
					anchorY = 0, -- 896
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 896
				} -- 896
				local ____React_createElement_64 = React.createElement -- 896
				local ____temp_62 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 896
				local ____TS__ArrayMap_result_63 = __TS__ArrayMap( -- 905
					pages, -- 905
					function(____, page) -- 905
						local entry = data[page.index + 1] -- 906
						local activePage = page.offset == 0 -- 907
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 908
						local authorRef = reference() -- 909
						local ____React_createElement_60 = React.createElement -- 909
						local ____temp_58 = {y = -page.offset * usableHeight} -- 909
						local ____React_createElement_result_59 = React.createElement( -- 909
							"clip-node", -- 909
							{stencil = React.createElement( -- 909
								"node", -- 909
								{ref = activePage and mouthMask or nil}, -- 909
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 909
							)}, -- 909
							React.createElement( -- 909
								"node", -- 909
								{ -- 909
									tag = activePage and "mobile-feed-cartridge" or nil, -- 909
									ref = activePage and launchRef or nil, -- 909
									x = coverX + coverWidth / 2, -- 909
									y = coverY + coverHeight / 2, -- 909
									width = coverWidth, -- 909
									height = coverHeight, -- 909
									anchorX = 0.5, -- 909
									anchorY = 0.5 -- 909
								}, -- 909
								React.createElement(Cartridge, { -- 909
									entry = entry, -- 909
									x = 0, -- 909
									y = 0, -- 909
									width = coverWidth, -- 909
									height = coverHeight -- 909
								}) -- 909
							) -- 909
						) -- 909
						local ____temp_50 -- 926
						if #data > 0 then -- 926
							____temp_50 = React.createElement( -- 926
								"node", -- 926
								{ -- 926
									tag = activePage and "mobile-feed-index" or nil, -- 926
									ref = activePage and indexRef or nil, -- 926
									x = coverX + coverWidth / 2 - 40, -- 926
									y = horizontal and coverY - 26 or infoTop + 28, -- 926
									width = 80, -- 926
									height = 24, -- 926
									anchorX = 0, -- 926
									anchorY = 0, -- 926
									touchEnabled = activePage, -- 926
									swallowTouches = true, -- 926
									onMount = pressFeedback, -- 926
									onTapped = openProjectIndex -- 926
								}, -- 926
								React.createElement( -- 926
									"label", -- 926
									{ -- 926
										x = 40, -- 926
										y = 12, -- 926
										fontName = fontName, -- 926
										fontSize = 10, -- 926
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 926
										color3 = goTheme.muted -- 926
									} -- 926
								) -- 926
							) -- 926
						else -- 926
							____temp_50 = nil -- 950
						end -- 950
						local ____React_createElement_57 = React.createElement -- 950
						local ____array_56 = __TS__SparseArrayNew( -- 950
							"node", -- 950
							{ref = activePage and infoRef or nil}, -- 950
							React.createElement( -- 950
								"label", -- 950
								{ -- 950
									tag = activePage and "mobile-feed-current-title" or nil, -- 950
									x = infoX, -- 950
									y = infoTop, -- 950
									anchorX = 0, -- 950
									fontName = goTheme.headingFont, -- 950
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 950
									text = conciseDescription( -- 950
										displayTitle, -- 959
										math.floor(infoWidth / 24) -- 959
									), -- 959
									textWidth = -1, -- 959
									color3 = goTheme.text, -- 959
									alignment = "Left" -- 959
								} -- 959
							), -- 959
							React.createElement( -- 959
								Description, -- 964
								{ -- 964
									text = entry.description or "", -- 964
									x = infoX, -- 964
									y = descriptionY, -- 964
									width = infoWidth, -- 964
									active = activePage, -- 964
									onExpand = function(expanded, extraHeight) -- 964
										if not activePage then -- 964
											return -- 971
										end -- 971
										local offset = expanded and extraHeight or 0 -- 972
										local duration = App.reducedMotion and 0 or 0.26 -- 973
										local info = infoRef.current -- 974
										local author = authorRef.current -- 975
										local count = indexRef.current -- 976
										local cart = launchRef.current -- 977
										if info then -- 977
											info:perform(Move( -- 978
												duration, -- 978
												info.position, -- 978
												Vec2(0, offset), -- 978
												Ease.OutCubic -- 978
											)) -- 978
										end -- 978
										if author then -- 978
											author:perform(Move( -- 980
												duration, -- 982
												author.position, -- 983
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 984
												Ease.OutCubic -- 985
											)) -- 985
										end -- 985
										if not horizontal then -- 985
											restCoverY = coverY + coverHeight / 2 + offset -- 989
											if cart then -- 989
												cart:perform(Move( -- 990
													duration, -- 990
													cart.position, -- 990
													Vec2(cart.x, restCoverY), -- 990
													Ease.OutCubic -- 990
												)) -- 990
											end -- 990
											if count then -- 990
												count:perform(Move( -- 991
													duration, -- 991
													count.position, -- 991
													Vec2(count.x, infoTop + 28 + offset), -- 991
													Ease.OutCubic -- 991
												)) -- 991
											end -- 991
										end -- 991
									end -- 970
								} -- 970
							) -- 970
						) -- 970
						local ____React_createElement_55 = React.createElement -- 970
						local ____temp_54 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 970
						local ____temp_51 -- 996
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 996
							____temp_51 = React.createElement( -- 996
								"node", -- 996
								nil, -- 996
								React.createElement( -- 996
									"draw-node", -- 996
									{x = 13, y = 22}, -- 996
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 996
								), -- 996
								React.createElement("label", { -- 996
									x = 13, -- 996
									y = 22, -- 996
									fontName = fontName, -- 996
									fontSize = 13, -- 996
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 996
									color3 = 16777215 -- 996
								}), -- 996
								React.createElement( -- 996
									"label", -- 996
									{ -- 996
										x = 36, -- 996
										y = 22, -- 996
										anchorX = 0, -- 996
										fontName = fontName, -- 996
										fontSize = 14, -- 996
										text = conciseDescription( -- 996
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1004
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1004
										), -- 1004
										color3 = goTheme.text, -- 1004
										alignment = "Left" -- 1004
									} -- 1004
								) -- 1004
							) -- 1004
						else -- 1004
							____temp_51 = nil -- 1007
						end -- 1007
						local ____temp_52 -- 1008
						if activePage and canManage then -- 1008
							____temp_52 = React.createElement(MobileButton, { -- 1008
								tag = "mobile-feed-manage", -- 1008
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1008
								y = 0, -- 1008
								width = actionWidth, -- 1008
								height = actionHeight, -- 1008
								fontSize = actionFontSize, -- 1008
								text = zh and "管理" or "Manage", -- 1008
								disabled = preparing or transitioning ~= false, -- 1008
								onTapped = openManagement -- 1008
							}) -- 1008
						else -- 1008
							____temp_52 = nil -- 1012
						end -- 1012
						local ____temp_53 -- 1013
						if not entry.webPlayUrl or entry.sourceUrl then -- 1013
							____temp_53 = React.createElement( -- 1013
								MobileButton, -- 1014
								{ -- 1014
									tag = activePage and "mobile-feed-remix" or nil, -- 1014
									x = infoWidth - 2 * actionWidth - actionGap, -- 1014
									y = 0, -- 1014
									width = actionWidth, -- 1014
									height = actionHeight, -- 1014
									fontSize = actionFontSize, -- 1014
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1014
									disabled = not activePage or preparing or transitioning ~= false, -- 1014
									onTapped = function() return commit("remix") end -- 1014
								} -- 1014
							) -- 1014
						else -- 1014
							____temp_53 = nil -- 1025
						end -- 1025
						__TS__SparseArrayPush( -- 1025
							____array_56, -- 1025
							____React_createElement_55( -- 1025
								"node", -- 1025
								____temp_54, -- 1025
								____temp_51, -- 1025
								____temp_52, -- 1025
								____temp_53, -- 1025
								React.createElement( -- 1025
									MobileButton, -- 1026
									{ -- 1026
										tag = activePage and "mobile-feed-play" or nil, -- 1026
										x = infoWidth - actionWidth, -- 1026
										y = 0, -- 1026
										width = actionWidth, -- 1026
										height = actionHeight, -- 1026
										fontSize = actionFontSize, -- 1026
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 1026
										primary = true, -- 1026
										disabled = not activePage or preparing or transitioning ~= false, -- 1026
										onTapped = function() return commit("play") end -- 1026
									} -- 1026
								) -- 1026
							) -- 1026
						) -- 1026
						return ____React_createElement_60( -- 910
							"node", -- 910
							____temp_58, -- 910
							____React_createElement_result_59, -- 910
							____temp_50, -- 910
							____React_createElement_57(__TS__SparseArraySpread(____array_56)) -- 910
						) -- 910
					end -- 905
				) -- 905
				local ____temp_61 -- 1043
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1043
					____temp_61 = React.createElement("label", { -- 1043
						x = infoX, -- 1043
						y = gestureHintY, -- 1043
						anchorX = 0, -- 1043
						fontName = fontName, -- 1043
						fontSize = 11, -- 1043
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 1043
						textWidth = infoWidth, -- 1043
						alignment = "Left", -- 1043
						color3 = goTheme.muted -- 1043
					}) -- 1043
				else -- 1043
					____temp_61 = nil -- 1062
				end -- 1062
				____temp_67 = ____React_createElement_66( -- 896
					"clip-node", -- 896
					____temp_65, -- 896
					____React_createElement_64("node", ____temp_62, ____TS__ArrayMap_result_63, ____temp_61) -- 896
				) -- 896
			else -- 896
				____temp_67 = React.createElement( -- 1065
					"node", -- 1065
					nil, -- 1065
					React.createElement("label", { -- 1065
						x = left + usableWidth / 2, -- 1065
						y = bottom + usableHeight / 2 + 20, -- 1065
						fontName = fontName, -- 1065
						fontSize = 22, -- 1065
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1065
						color3 = goTheme.text -- 1065
					}), -- 1065
					React.createElement("label", { -- 1065
						x = left + usableWidth / 2, -- 1065
						y = bottom + usableHeight / 2 - 28, -- 1065
						fontName = fontName, -- 1065
						fontSize = 14, -- 1065
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1065
						textWidth = usableWidth - 48, -- 1065
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1065
					}) -- 1065
				) -- 1065
			end -- 1065
			____createOpen_68 = ____temp_67 -- 896
		end -- 896
		__TS__SparseArrayPush(____array_94, ____createOpen_68) -- 896
		local ____temp_69 -- 1086
		if not createOpen and item == nil and tab == "local" then -- 1086
			____temp_69 = React.createElement( -- 1086
				"node", -- 1086
				nil, -- 1086
				React.createElement(MobileButton, { -- 1086
					tag = "mobile-empty-new", -- 1086
					x = left + 20, -- 1086
					y = bottom + 24, -- 1086
					width = (usableWidth - 52) / 2, -- 1086
					text = zh and "新建作品" or "New game", -- 1086
					onTapped = openCreate -- 1086
				}), -- 1086
				React.createElement( -- 1086
					MobileButton, -- 1096
					{ -- 1096
						tag = "mobile-empty-import", -- 1096
						x = left + 32 + (usableWidth - 52) / 2, -- 1096
						y = bottom + 24, -- 1096
						width = (usableWidth - 52) / 2, -- 1096
						text = zh and "导入作品包" or "Import package", -- 1096
						fontSize = 15, -- 1096
						primary = true, -- 1096
						onTapped = function() return openPackage("add", nil, true) end -- 1096
					} -- 1096
				) -- 1096
			) -- 1096
		else -- 1096
			____temp_69 = nil -- 1107
		end -- 1107
		__TS__SparseArrayPush(____array_94, ____temp_69) -- 1107
		local ____temp_70 -- 1108
		if item == nil and tab == "discover" and syncDiscover then -- 1108
			____temp_70 = React.createElement( -- 1108
				MobileButton, -- 1109
				{ -- 1109
					tag = "mobile-feed-empty-index", -- 1109
					x = left + (usableWidth - 160) / 2, -- 1109
					y = bottom + 24, -- 1109
					width = 160, -- 1109
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1109
					onTapped = function() -- 1109
						if discoverError ~= "" then -- 1109
							refreshDiscover(true) -- 1115
						else -- 1115
							openProjectIndex() -- 1115
						end -- 1115
					end -- 1115
				} -- 1115
			) -- 1115
		else -- 1115
			____temp_70 = nil -- 1117
		end -- 1117
		__TS__SparseArrayPush(____array_94, ____temp_70) -- 1117
		local ____React_createElement_75 = React.createElement -- 1117
		local ____array_74 = __TS__SparseArrayNew( -- 1117
			"node", -- 1117
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1117
			React.createElement(RoundedSurface, { -- 1117
				x = 0, -- 1117
				y = bottom + usableHeight - 76, -- 1117
				width = width, -- 1117
				height = height - bottom - usableHeight + 76, -- 1117
				radius = 0, -- 1117
				fillColor = goTheme.backgroundTop -- 1117
			}) -- 1117
		) -- 1117
		local ____settingsOpen_71 -- 1127
		if settingsOpen then -- 1127
			____settingsOpen_71 = React.createElement("node", { -- 1127
				width = width, -- 1127
				height = height, -- 1127
				anchorX = 0, -- 1127
				anchorY = 0, -- 1127
				touchEnabled = true, -- 1127
				swallowTouches = true, -- 1127
				onTapped = closeSettings -- 1127
			}) -- 1127
		else -- 1127
			____settingsOpen_71 = nil -- 1137
		end -- 1137
		__TS__SparseArrayPush( -- 1137
			____array_74, -- 1137
			____settingsOpen_71, -- 1137
			React.createElement( -- 1137
				"node", -- 1137
				{ -- 1137
					tag = "mobile-feed-scene-toggle", -- 1137
					x = left + 20, -- 1137
					y = bottom + usableHeight - 58, -- 1137
					width = 140, -- 1137
					height = 40, -- 1137
					anchorX = 0, -- 1137
					anchorY = 0, -- 1137
					touchEnabled = not preparing and not transitioning, -- 1137
					swallowTouches = true, -- 1137
					onMount = pressFeedback, -- 1137
					onTapped = function() -- 1137
						____local = getLocalEntries() -- 1150
						setTab(tab == "local" and "discover" or "local") -- 1151
					end -- 1149
				}, -- 1149
				React.createElement( -- 1149
					"node", -- 1149
					{ref = swapRef, x = 8, y = 20}, -- 1149
					React.createElement(GoIcon, { -- 1149
						name = "swap", -- 1149
						x = -8, -- 1149
						y = -8, -- 1149
						size = 16, -- 1149
						color = goTheme.brand -- 1149
					}) -- 1149
				), -- 1149
				React.createElement("label", { -- 1149
					x = 27, -- 1149
					y = 20, -- 1149
					anchorX = 0, -- 1149
					fontName = goTheme.headingFont, -- 1149
					fontSize = 17, -- 1149
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1149
					color3 = goTheme.text, -- 1149
					alignment = "Left" -- 1149
				}), -- 1149
				React.createElement("label", { -- 1149
					x = zh and 76 or 104, -- 1149
					y = 20, -- 1149
					anchorX = 0, -- 1149
					fontName = fontName, -- 1149
					fontSize = 11, -- 1149
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1149
					color3 = goTheme.muted, -- 1149
					alignment = "Left" -- 1149
				}) -- 1149
			) -- 1149
		) -- 1149
		local ____options_createProject_72 -- 1178
		if options.createProject then -- 1178
			____options_createProject_72 = React.createElement(MobileNewButton, { -- 1178
				tag = "mobile-feed-create", -- 1178
				x = left + usableWidth - 140, -- 1178
				y = bottom + usableHeight - 54, -- 1178
				text = zh and "制造" or "Create", -- 1178
				onTapped = openCreate -- 1178
			}) -- 1178
		else -- 1178
			____options_createProject_72 = nil -- 1186
		end -- 1186
		__TS__SparseArrayPush( -- 1186
			____array_74, -- 1186
			____options_createProject_72, -- 1186
			React.createElement( -- 1186
				"node", -- 1186
				{ -- 1186
					onMount = pressFeedback, -- 1186
					tag = "mobile-feed-settings", -- 1186
					x = left + usableWidth - 52, -- 1186
					y = bottom + usableHeight - 56, -- 1186
					width = 36, -- 1186
					height = 36, -- 1186
					anchorX = 0, -- 1186
					anchorY = 0, -- 1186
					touchEnabled = not preparing and not transitioning, -- 1186
					swallowTouches = true, -- 1186
					onTapped = function() -- 1186
						cancelGuide() -- 1199
						if settingsOpen then -- 1199
							closeSettings() -- 1200
						else -- 1200
							settingsOpen = true -- 1202
							render() -- 1203
						end -- 1203
					end -- 1198
				}, -- 1198
				React.createElement( -- 1198
					"node", -- 1198
					{ -- 1198
						ref = gearRef, -- 1198
						x = 18, -- 1198
						y = 18, -- 1198
						onMount = function(node) -- 1198
							if settingsOpen and not App.reducedMotion then -- 1198
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1212
							end -- 1212
						end -- 1211
					}, -- 1211
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1211
				) -- 1211
			) -- 1211
		) -- 1211
		local ____settingsOpen_73 -- 1218
		if settingsOpen then -- 1218
			____settingsOpen_73 = React.createElement( -- 1218
				"node", -- 1218
				{ -- 1218
					ref = menuRef, -- 1218
					tag = "mobile-feed-settings-menu", -- 1218
					x = left + usableWidth - 20, -- 1218
					y = bottom + usableHeight - 64, -- 1218
					width = 174, -- 1218
					height = settingsHeight, -- 1218
					anchorX = 1, -- 1218
					anchorY = 1, -- 1218
					onMount = function(node) return node:perform(Spawn( -- 1218
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1231
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1232
					)) end -- 1232
				}, -- 1232
				React.createElement(RoundedSurface, { -- 1232
					width = 174, -- 1232
					height = settingsHeight, -- 1232
					radius = 12, -- 1232
					fillColor = goTheme.panel, -- 1232
					borderWidth = goTheme.borderWidth, -- 1232
					borderColor = goTheme.border, -- 1232
					shadow = true -- 1232
				}), -- 1232
				__TS__ArrayMap( -- 1246
					settingsActions, -- 1246
					function(____, action, i) return React.createElement( -- 1246
						"node", -- 1246
						{ -- 1246
							tag = action.tag, -- 1246
							x = 6, -- 1246
							y = settingsHeight - 48 * (i + 1), -- 1246
							width = 162, -- 1246
							height = 42, -- 1246
							anchorX = 0, -- 1246
							anchorY = 0, -- 1246
							touchEnabled = true, -- 1246
							swallowTouches = true, -- 1246
							onMount = pressFeedback, -- 1246
							onTapped = function() -- 1246
								settingsOpen = false -- 1251
								render() -- 1252
								action.run() -- 1253
							end -- 1250
						}, -- 1250
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1250
						React.createElement("label", { -- 1250
							x = 38, -- 1250
							y = 21, -- 1250
							anchorX = 0, -- 1250
							fontName = fontName, -- 1250
							fontSize = 13, -- 1250
							text = action.text, -- 1250
							color3 = goTheme.text, -- 1250
							alignment = "Left" -- 1250
						}) -- 1250
					) end -- 1250
				) -- 1250
			) -- 1250
		else -- 1250
			____settingsOpen_73 = nil -- 1261
		end -- 1261
		__TS__SparseArrayPush(____array_74, ____settingsOpen_73) -- 1261
		__TS__SparseArrayPush( -- 1261
			____array_94, -- 1261
			____React_createElement_75(__TS__SparseArraySpread(____array_74)) -- 1261
		) -- 1261
		local ____temp_77 -- 1264
		if managementOpen and canManage and item then -- 1264
			____temp_77 = (function() -- 1264
				local menuWidth = math.min(208, infoWidth) -- 1265
				local ____array_76 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1265
					tag = "mobile-feed-share", -- 1267
					text = zh and "分享作品" or "Share game", -- 1267
					action = function() -- 1267
						closeManagement() -- 1267
						openPackage("share") -- 1267
					end -- 1267
				}}) or ({}))) -- 1267
				__TS__SparseArrayPush( -- 1267
					____array_76, -- 1267
					table.unpack(canSync and ({{ -- 1268
						tag = "mobile-feed-sync", -- 1268
						text = zh and "同步上游" or "Sync upstream", -- 1268
						action = function() -- 1268
							managementOpen = false -- 1268
							synchronize(item, false) -- 1268
						end -- 1268
					}}) or ({})) -- 1268
				) -- 1268
				local actions = {__TS__SparseArraySpread(____array_76)} -- 1266
				local menuPadding = 12 -- 1270
				local actionGap = 8 -- 1271
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1272
				return React.createElement( -- 1273
					"node", -- 1273
					{ -- 1273
						tag = "mobile-feed-management-menu", -- 1273
						order = 1500, -- 1273
						renderOrder = 1500, -- 1273
						renderGroup = true, -- 1273
						width = width, -- 1273
						height = height, -- 1273
						anchorX = 0, -- 1273
						anchorY = 0, -- 1273
						touchEnabled = true, -- 1273
						swallowTouches = true, -- 1273
						onTapped = closeManagement -- 1273
					}, -- 1273
					React.createElement( -- 1273
						"draw-node", -- 1273
						{x = width / 2, y = height / 2}, -- 1273
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1273
					), -- 1273
					React.createElement( -- 1273
						"node", -- 1273
						{ -- 1273
							x = infoX + infoWidth - menuWidth, -- 1273
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1273
							width = menuWidth, -- 1273
							height = menuHeight, -- 1273
							anchorX = 0, -- 1273
							anchorY = 0, -- 1273
							touchEnabled = true, -- 1273
							swallowTouches = true -- 1273
						}, -- 1273
						React.createElement( -- 1273
							"draw-node", -- 1273
							{renderOrder = 1}, -- 1273
							React.createElement( -- 1273
								"polygon-shape", -- 1273
								{ -- 1273
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1273
									fillColor = colors.panelRaised, -- 1273
									borderWidth = goTheme.borderWidth / 2, -- 1273
									borderColor = colors.border -- 1273
								} -- 1273
							) -- 1273
						), -- 1273
						__TS__ArrayMap( -- 1279
							actions, -- 1279
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1279
								key = action.tag, -- 1279
								tag = action.tag, -- 1279
								x = menuPadding, -- 1279
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1279
								width = menuWidth - menuPadding * 2, -- 1279
								text = action.text, -- 1279
								fontSize = 15, -- 1279
								onTapped = action.action -- 1279
							}) end -- 1279
						) -- 1279
					) -- 1279
				) -- 1279
			end)() -- 1264
		else -- 1264
			____temp_77 = nil -- 1284
		end -- 1284
		__TS__SparseArrayPush(____array_94, ____temp_77) -- 1284
		local ____syncConfirmation_78 -- 1285
		if syncConfirmation then -- 1285
			____syncConfirmation_78 = React.createElement( -- 1285
				"node", -- 1285
				{ -- 1285
					tag = "mobile-feed-sync-confirmation", -- 1285
					order = 2000, -- 1285
					renderOrder = 2000, -- 1285
					renderGroup = true, -- 1285
					width = width, -- 1285
					height = height, -- 1285
					anchorX = 0, -- 1285
					anchorY = 0, -- 1285
					touchEnabled = true, -- 1285
					swallowTouches = true, -- 1285
					onTapped = function() -- 1285
					end -- 1286
				}, -- 1286
				React.createElement( -- 1286
					"draw-node", -- 1286
					nil, -- 1286
					React.createElement("rect-shape", { -- 1286
						centerX = width / 2, -- 1286
						centerY = height / 2, -- 1286
						width = width, -- 1286
						height = height, -- 1286
						fillColor = 3490318859 -- 1286
					}) -- 1286
				), -- 1286
				React.createElement( -- 1286
					"node", -- 1286
					{ -- 1286
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1286
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1286
						width = math.min(440, usableWidth - 24), -- 1286
						height = math.min(310, usableHeight - 24), -- 1286
						anchorX = 0, -- 1286
						anchorY = 0 -- 1286
					}, -- 1286
					React.createElement( -- 1286
						"draw-node", -- 1286
						{renderOrder = 1}, -- 1286
						React.createElement( -- 1286
							"polygon-shape", -- 1286
							{ -- 1286
								verts = roundedRectVerts( -- 1286
									math.min(440, usableWidth - 24), -- 1290
									math.min(310, usableHeight - 24), -- 1290
									24 -- 1290
								), -- 1290
								fillColor = goTheme.panel, -- 1290
								borderWidth = goTheme.borderWidth / 2, -- 1290
								borderColor = goTheme.border -- 1290
							} -- 1290
						) -- 1290
					), -- 1290
					React.createElement( -- 1290
						"label", -- 1290
						{ -- 1290
							x = 20, -- 1290
							y = math.min(310, usableHeight - 24) - 32, -- 1290
							anchorX = 0, -- 1290
							fontName = fontName, -- 1290
							fontSize = 20, -- 1290
							color3 = goTheme.text, -- 1290
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1290
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1290
							alignment = "Left", -- 1290
							renderOrder = 2 -- 1290
						} -- 1290
					), -- 1290
					React.createElement( -- 1290
						"label", -- 1290
						{ -- 1290
							x = 20, -- 1290
							y = math.min(310, usableHeight - 24) - 82, -- 1290
							anchorX = 0, -- 1290
							fontName = fontName, -- 1290
							fontSize = 13, -- 1290
							color3 = goTheme.muted, -- 1290
							text = conciseDescription(syncFailure, 90), -- 1290
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1290
							alignment = "Left", -- 1290
							renderOrder = 2 -- 1290
						} -- 1290
					), -- 1290
					React.createElement( -- 1290
						"label", -- 1290
						{ -- 1290
							x = 20, -- 1290
							y = math.min(310, usableHeight - 24) - 158, -- 1290
							anchorX = 0, -- 1290
							fontName = fontName, -- 1290
							fontSize = 14, -- 1290
							color3 = goTheme.danger, -- 1290
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1290
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1290
							alignment = "Left", -- 1290
							renderOrder = 2 -- 1290
						} -- 1290
					), -- 1290
					React.createElement( -- 1290
						OverlayActionButton, -- 1299
						{ -- 1299
							tag = "mobile-feed-sync-cancel", -- 1299
							x = 20, -- 1299
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1299
							text = zh and "保留本地" or "Keep local", -- 1299
							onTapped = dismissSyncConfirmation -- 1299
						} -- 1299
					), -- 1299
					React.createElement( -- 1299
						OverlayActionButton, -- 1301
						{ -- 1301
							tag = "mobile-feed-sync-force", -- 1301
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1301
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1301
							text = zh and "强制同步" or "Force sync", -- 1301
							danger = true, -- 1301
							onTapped = function() -- 1301
								if syncConfirmation then -- 1301
									synchronize(syncConfirmation, true) -- 1302
								end -- 1302
							end -- 1302
						} -- 1302
					) -- 1302
				) -- 1302
			) -- 1302
		else -- 1302
			____syncConfirmation_78 = nil -- 1304
		end -- 1304
		__TS__SparseArrayPush(____array_94, ____syncConfirmation_78) -- 1304
		local ____preparing_85 -- 1305
		if preparing then -- 1305
			local ____React_createElement_84 = React.createElement -- 1305
			local ____array_83 = __TS__SparseArrayNew( -- 1305
				"node", -- 1305
				{ -- 1305
					tag = "mobile-feed-download", -- 1305
					order = 2000, -- 1305
					width = width, -- 1305
					height = height, -- 1305
					anchorX = 0, -- 1305
					anchorY = 0, -- 1305
					touchEnabled = true, -- 1305
					swallowTouches = true -- 1305
				}, -- 1305
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1305
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1305
				React.createElement("label", { -- 1305
					x = width / 2, -- 1305
					y = height / 2 + 12, -- 1305
					fontName = fontName, -- 1305
					fontSize = 16, -- 1305
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1305
					color3 = goTheme.text -- 1305
				}) -- 1305
			) -- 1305
			local ____React_createElement_82 = React.createElement -- 1305
			local ____temp_80 = {tag = "mobile-feed-download-track"} -- 1305
			local ____React_createElement_result_81 = React.createElement(RoundedSurface, { -- 1305
				x = width / 2 - 100, -- 1305
				y = height / 2 - 24, -- 1305
				width = 200, -- 1305
				height = 5, -- 1305
				radius = 2.5, -- 1305
				fillColor = goTheme.border -- 1305
			}) -- 1305
			local ____temp_79 -- 1327
			if prepareProgress > 0 then -- 1327
				____temp_79 = React.createElement(RoundedSurface, { -- 1327
					x = width / 2 - 100, -- 1327
					y = height / 2 - 24, -- 1327
					width = 200 * prepareProgress, -- 1327
					height = 5, -- 1327
					radius = 2.5, -- 1327
					fillColor = goTheme.brand -- 1327
				}) -- 1327
			else -- 1327
				____temp_79 = nil -- 1336
			end -- 1336
			__TS__SparseArrayPush( -- 1336
				____array_83, -- 1336
				____React_createElement_82("node", ____temp_80, ____React_createElement_result_81, ____temp_79), -- 1336
				React.createElement( -- 1336
					"label", -- 1336
					{ -- 1336
						tag = "mobile-feed-download-percent", -- 1336
						x = width / 2, -- 1336
						y = height / 2 - 55, -- 1336
						fontName = fontName, -- 1336
						fontSize = 12, -- 1336
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1336
						textWidth = usableWidth - 64, -- 1336
						color3 = goTheme.muted -- 1336
					} -- 1336
				), -- 1336
				React.createElement(MobileButton, { -- 1336
					tag = "mobile-feed-download-cancel", -- 1336
					x = width / 2 - 52, -- 1336
					y = height / 2 - 116, -- 1336
					width = 104, -- 1336
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1336
					danger = true, -- 1336
					disabled = prepareCanceled, -- 1336
					onTapped = cancelPrepare -- 1336
				}) -- 1336
			) -- 1336
			____preparing_85 = ____React_createElement_84(__TS__SparseArraySpread(____array_83)) -- 1305
		else -- 1305
			____preparing_85 = nil -- 1352
		end -- 1352
		__TS__SparseArrayPush(____array_94, ____preparing_85) -- 1352
		local ____createOpen_93 -- 1353
		if createOpen then -- 1353
			____createOpen_93 = (function() -- 1354
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1355
				local sheetWidth = usableWidth -- 1356
				local contentWidth = sheetWidth - 40 -- 1357
				local actionGap = 12 -- 1358
				local actionsWidth = shortLandscape and math.min( -- 1359
					300, -- 1359
					math.floor(contentWidth * 0.42) -- 1359
				) or contentWidth -- 1359
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1360
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1361
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1362
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1363
				local ____React_createElement_92 = React.createElement -- 1363
				local ____array_91 = __TS__SparseArrayNew( -- 1363
					"node", -- 1363
					{ -- 1363
						tag = "mobile-project-create-sheet", -- 1363
						order = 10000, -- 1363
						width = width, -- 1363
						height = height, -- 1363
						anchorX = 0, -- 1363
						anchorY = 0, -- 1363
						touchEnabled = true, -- 1363
						swallowTouches = true -- 1363
					}, -- 1363
					React.createElement( -- 1363
						"node", -- 1363
						{ -- 1363
							tag = "mobile-project-create-focus-observer", -- 1363
							order = 1000, -- 1363
							width = width, -- 1363
							height = height, -- 1363
							anchorX = 0, -- 1363
							anchorY = 0, -- 1363
							touchEnabled = true, -- 1363
							swallowTouches = false, -- 1363
							swallowMouseWheel = false, -- 1363
							onTapFilter = function(touch) -- 1363
								touch.enabled = false -- 1386
								if not canEditCreate() then -- 1386
									return -- 1387
								end -- 1387
								local input = createInputRef.current -- 1388
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1389
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1390
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1391
								if not inside then -- 1391
									blurCreateInput() -- 1392
								end -- 1392
							end -- 1385
						} -- 1385
					), -- 1385
					React.createElement( -- 1385
						"draw-node", -- 1385
						{ -- 1385
							tag = "mobile-project-create-backdrop", -- 1385
							order = 0, -- 1385
							renderOrder = 0, -- 1385
							x = width / 2, -- 1385
							y = height / 2 -- 1385
						}, -- 1385
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1385
					) -- 1385
				) -- 1385
				local ____React_createElement_90 = React.createElement -- 1385
				local ____array_89 = __TS__SparseArrayNew( -- 1385
					"node", -- 1385
					{ -- 1385
						ref = createPanelRef, -- 1385
						order = 10, -- 1385
						renderOrder = 10, -- 1385
						x = left, -- 1385
						y = bottom, -- 1385
						width = sheetWidth, -- 1385
						height = sheetHeight, -- 1385
						anchorX = 0, -- 1385
						anchorY = 0, -- 1385
						touchEnabled = true, -- 1385
						swallowTouches = true -- 1385
					}, -- 1385
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1385
					React.createElement("label", { -- 1385
						x = 20, -- 1385
						y = sheetHeight - 24, -- 1385
						anchorX = 0, -- 1385
						anchorY = 1, -- 1385
						fontName = fontName, -- 1385
						fontSize = 22, -- 1385
						text = zh and "新建项目" or "New project", -- 1385
						color3 = goTheme.text, -- 1385
						alignment = "Left" -- 1385
					}), -- 1385
					__TS__ArrayMap( -- 1429
						{"typescript", "lua"}, -- 1429
						function(____, language, i) return React.createElement( -- 1429
							MobileChoiceButton, -- 1430
							{ -- 1430
								tag = "mobile-project-create-language-" .. language, -- 1430
								x = 20 + i * 144, -- 1430
								y = sheetHeight - 98, -- 1430
								width = language == "lua" and 84 or 132, -- 1430
								text = language == "lua" and "Lua" or "TypeScript", -- 1430
								selected = createLanguage == language, -- 1430
								renderOrder = 10, -- 1430
								onTapped = function() -- 1430
									if not canEditCreate() then -- 1430
										return -- 1439
									end -- 1439
									blurCreateInput() -- 1440
									createLanguage = language -- 1441
									render() -- 1442
								end -- 1438
							} -- 1438
						) end -- 1438
					), -- 1438
					React.createElement("label", { -- 1438
						x = 20, -- 1438
						y = sheetHeight - 110, -- 1438
						anchorX = 0, -- 1438
						anchorY = 1, -- 1438
						fontName = fontName, -- 1438
						fontSize = 14, -- 1438
						text = zh and "项目名称" or "Project name", -- 1438
						color3 = goTheme.muted, -- 1438
						alignment = "Left" -- 1438
					}) -- 1438
				) -- 1438
				local ____keptInput_88 -- 1457
				if keptInput then -- 1457
					____keptInput_88 = nil -- 1457
				else -- 1457
					____keptInput_88 = React.createElement("node", { -- 1457
						tag = "mobile-project-create-input", -- 1457
						ref = createInputRef, -- 1457
						renderOrder = 10, -- 1457
						x = 20, -- 1457
						y = sheetHeight - createInputTop - createInputHeight, -- 1457
						width = inputWidth, -- 1457
						height = createInputHeight, -- 1457
						anchorX = 0, -- 1457
						anchorY = 0, -- 1457
						onMount = createInput.mount -- 1457
					}) -- 1457
				end -- 1457
				__TS__SparseArrayPush( -- 1457
					____array_89, -- 1457
					____keptInput_88, -- 1457
					React.createElement("label", { -- 1457
						tag = "mobile-project-create-error", -- 1457
						x = 20, -- 1457
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1457
						anchorX = 0, -- 1457
						anchorY = 1, -- 1457
						fontName = fontName, -- 1457
						fontSize = 12, -- 1457
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1457
						textWidth = inputWidth, -- 1457
						alignment = "Left", -- 1457
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1457
					}), -- 1457
					React.createElement(MobileButton, { -- 1457
						tag = "mobile-project-create-cancel", -- 1457
						x = actionX, -- 1457
						y = actionY, -- 1457
						width = cancelWidth, -- 1457
						text = zh and "取消" or "Cancel", -- 1457
						renderOrder = 10, -- 1457
						onTapped = closeCreate -- 1457
					}), -- 1457
					React.createElement( -- 1457
						MobileButton, -- 1499
						{ -- 1499
							tag = "mobile-project-create-submit", -- 1499
							x = actionX + cancelWidth + actionGap, -- 1499
							y = actionY, -- 1499
							width = actionsWidth - cancelWidth - actionGap, -- 1499
							text = zh and "开始制造" or "Start creating", -- 1499
							primary = true, -- 1499
							renderOrder = 10, -- 1499
							onTapped = function() -- 1499
								if not dismissedCreateComposition then -- 1499
									submitCreate() -- 1508
								end -- 1508
								dismissedCreateComposition = false -- 1509
							end -- 1507
						} -- 1507
					) -- 1507
				) -- 1507
				__TS__SparseArrayPush( -- 1507
					____array_91, -- 1507
					____React_createElement_90(__TS__SparseArraySpread(____array_89)) -- 1507
				) -- 1507
				return ____React_createElement_92(__TS__SparseArraySpread(____array_91)) -- 1364
			end)() -- 1354
		else -- 1354
			____createOpen_93 = nil -- 1516
		end -- 1516
		__TS__SparseArrayPush(____array_94, ____createOpen_93) -- 1516
		__TS__SparseArrayPush( -- 1516
			____array_97, -- 1516
			____React_createElement_95(__TS__SparseArraySpread(____array_94)) -- 1516
		) -- 1516
		local ____projectIndexOpen_96 -- 1518
		if projectIndexOpen then -- 1518
			____projectIndexOpen_96 = React.createElement( -- 1518
				ProjectIndex, -- 1519
				{ -- 1519
					entries = entries(), -- 1519
					sortCache = indexSortCaches[tab], -- 1519
					kind = tab, -- 1519
					current = current(), -- 1519
					x = left, -- 1519
					y = bottom, -- 1519
					width = usableWidth, -- 1519
					height = usableHeight, -- 1519
					zh = zh, -- 1519
					discoverEmptyTitle = discoverEmptyTitle, -- 1519
					refreshing = catalogSyncing, -- 1519
					refreshStatus = catalogStatus, -- 1519
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1519
					onStatusReady = function(____, update) -- 1519
						catalogStatusView = update -- 1534
					end, -- 1533
					onClose = function() -- 1533
						projectIndexOpen = false -- 1537
						render() -- 1538
					end, -- 1536
					onSelect = function(____, entry) -- 1536
						projectIndexOpen = false -- 1541
						local location = resolveFeedLocation(____local, discover, entry) -- 1542
						tab = location.tab -- 1543
						index = location.index -- 1544
						render() -- 1545
					end -- 1540
				} -- 1540
			) -- 1540
		else -- 1540
			____projectIndexOpen_96 = nil -- 1548
		end -- 1548
		__TS__SparseArrayPush(____array_97, ____projectIndexOpen_96) -- 1548
		local scene = ____toNode_99(____React_createElement_98(__TS__SparseArraySpread(____array_97))) -- 729
		if scene ~= nil then -- 729
			host:addChild(scene) -- 1551
		end -- 1551
		if keptInput and createPanelRef.current then -- 1551
			keptInput.position = Vec2( -- 1553
				20, -- 1553
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1553
			) -- 1553
			createPanelRef.current:addChild(keptInput) -- 1554
		end -- 1554
		createInput.refresh() -- 1556
		if restoreFocus and not keptInput and createOpen then -- 1556
			createInput.focus(false) -- 1557
		end -- 1557
	end -- 640
	attachGamepad( -- 1560
		host, -- 1560
		{ -- 1560
			initialTag = "mobile-feed-play", -- 1561
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1562
			onActive = function() -- 1563
				gamepadUsed = true -- 1564
				render() -- 1565
			end, -- 1563
			onScroll = function(amount) -- 1567
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1567
					local ____opt_100 = findGamepadNode(host, "mobile-feed-description") -- 1567
					if ____opt_100 ~= nil then -- 1567
						____opt_100:emit("GamepadScroll", amount) -- 1569
					end -- 1569
				end -- 1569
			end, -- 1567
			onBack = function() -- 1572
				if preparing then -- 1572
					cancelPrepare() -- 1573
				elseif managementOpen then -- 1573
					closeManagement() -- 1574
				elseif syncConfirmation then -- 1574
					dismissSyncConfirmation() -- 1575
				elseif projectIndexOpen then -- 1575
					projectIndexOpen = false -- 1576
					render() -- 1576
				elseif createInput.isFocused() then -- 1576
					blurCreateInput() -- 1577
				elseif createOpen then -- 1577
					closeCreate() -- 1578
				elseif settingsOpen then -- 1578
					settingsOpen = false -- 1580
					render() -- 1581
				else -- 1581
					switchMode() -- 1582
				end -- 1582
			end, -- 1572
			onActivate = function(target) -- 1584
				if target.tag == "mobile-project-create-input" then -- 1584
					target:emit("GamepadActivate") -- 1585
				else -- 1585
					if createInput.isComposing() then -- 1585
						blurCreateInput() -- 1588
						return -- 1589
					end -- 1589
					blurCreateInput() -- 1591
					dismissedCreateComposition = false -- 1592
					target:emit("Tapped") -- 1593
				end -- 1593
			end, -- 1584
			onButton = function(button) -- 1596
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1596
					return false -- 1597
				end -- 1597
				repeat -- 1597
					local ____switch235 = button -- 1597
					local ____cond235 = ____switch235 == "dpup" -- 1597
					if ____cond235 then -- 1597
						commit("previous") -- 1600
						return true -- 1601
					end -- 1601
					____cond235 = ____cond235 or ____switch235 == "dpdown" -- 1601
					if ____cond235 then -- 1601
						commit("next") -- 1603
						return true -- 1604
					end -- 1604
					____cond235 = ____cond235 or ____switch235 == "leftshoulder" -- 1604
					if ____cond235 then -- 1604
						setTab("discover") -- 1606
						return true -- 1607
					end -- 1607
					____cond235 = ____cond235 or ____switch235 == "rightshoulder" -- 1607
					if ____cond235 then -- 1607
						setTab("local") -- 1609
						return true -- 1610
					end -- 1610
					____cond235 = ____cond235 or ____switch235 == "back" -- 1610
					if ____cond235 then -- 1610
						settingsOpen = true -- 1612
						render() -- 1613
						return true -- 1614
					end -- 1614
					____cond235 = ____cond235 or ____switch235 == "x" -- 1614
					if ____cond235 then -- 1614
						commit("remix") -- 1616
						return true -- 1617
					end -- 1617
					____cond235 = ____cond235 or ____switch235 == "y" -- 1617
					if ____cond235 then -- 1617
						local ____opt_102 = findGamepadNode(host, "mobile-feed-create") -- 1617
						if ____opt_102 ~= nil then -- 1617
							____opt_102:emit("Tapped") -- 1619
						end -- 1619
						return true -- 1620
					end -- 1620
					____cond235 = ____cond235 or ____switch235 == "start" -- 1620
					if ____cond235 then -- 1620
						openProjectIndex() -- 1622
						return true -- 1623
					end -- 1623
					____cond235 = ____cond235 or ____switch235 == "rightstick" -- 1623
					if ____cond235 then -- 1623
						local ____opt_104 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1623
						if ____opt_104 ~= nil then -- 1623
							____opt_104:emit("Tapped") -- 1625
						end -- 1625
						return true -- 1626
					end -- 1626
					do -- 1626
						return false -- 1628
					end -- 1628
				until true -- 1628
			end -- 1596
		} -- 1596
	) -- 1596
	host:onAppChange(function(setting) -- 1632
		if setting == "Locale" then -- 1632
			local activeEntry = current() -- 1634
			managementOpen = false -- 1635
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1636
			____local = getLocalEntries() -- 1637
			discover = getDiscoverEntries() -- 1638
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1639
			tab = location.tab -- 1640
			index = location.index -- 1641
			render() -- 1642
		elseif setting == "Size" then -- 1642
			render(true) -- 1643
		end -- 1643
	end) -- 1632
	host:onAppEvent(function(event) -- 1645
		if event == "BackButton" then -- 1645
			if preparing then -- 1645
				cancelPrepare() -- 1647
			elseif managementOpen then -- 1647
				closeManagement() -- 1648
			elseif syncConfirmation then -- 1648
				dismissSyncConfirmation() -- 1649
			elseif settingsOpen then -- 1649
				settingsOpen = false -- 1651
				render() -- 1652
			elseif projectIndexOpen then -- 1652
				projectIndexOpen = false -- 1654
				render() -- 1655
			elseif createOpen then -- 1655
				closeCreate() -- 1656
			end -- 1656
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1656
			blurCreateInput() -- 1658
			if transitioning == "play" or transitioning == "remix" then -- 1658
				render() -- 1659
			end -- 1659
		end -- 1659
	end) -- 1645
	host:onCleanup(function() -- 1662
		if updatePanel ~= nil then -- 1662
			updatePanel:removeFromParent(true) -- 1663
		end -- 1663
		blurCreateInput() -- 1664
		active = false -- 1665
		if packagePanel ~= nil then -- 1665
			packagePanel:removeFromParent(true) -- 1666
		end -- 1666
		packagePanel = nil -- 1667
	end) -- 1662
	host:slot( -- 1669
		"RestoreFeedEntry", -- 1669
		function(entry) -- 1669
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1669
				return -- 1670
			end -- 1670
			managementOpen = false -- 1671
			returnEntry = entry -- 1672
			____local = getLocalEntries() -- 1673
			discover = getDiscoverEntries() -- 1674
			local location = resolveFeedLocation(____local, discover, entry) -- 1675
			tab = location.tab -- 1676
			index = location.index -- 1677
			render() -- 1678
		end -- 1669
	) -- 1669
	host:slot( -- 1680
		"SuspendLocalUI", -- 1680
		function() -- 1680
			if packagePanel then -- 1680
				packagePanel.visible = false -- 1681
			end -- 1681
			blurCreateInput() -- 1682
			cancelGuide() -- 1683
			transitionRevision = transitionRevision + 1 -- 1684
			transitioning = false -- 1685
		end -- 1680
	) -- 1680
	host:slot( -- 1687
		"ResumeLocalUI", -- 1687
		function() -- 1687
			if packagePanel then -- 1687
				packagePanel.visible = host.visible -- 1688
			end -- 1688
			leaving = false -- 1689
			render() -- 1690
		end -- 1687
	) -- 1687
	refreshDiscover = function(force) -- 1692
		if not syncDiscover or catalogSyncing or not isActive() then -- 1692
			return -- 1693
		end -- 1693
		catalogSyncing = true -- 1694
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1695
		discoverError = "" -- 1696
		render() -- 1697
		syncDiscover( -- 1698
			function(message) -- 1698
				if not isActive() then -- 1698
					return -- 1699
				end -- 1699
				catalogStatus = message -- 1700
				if catalogStatusView ~= nil then -- 1700
					catalogStatusView(message) -- 1701
				end -- 1701
			end, -- 1698
			function(success, message) -- 1702
				if not isActive() then -- 1702
					return -- 1703
				end -- 1703
				catalogSyncing = false -- 1704
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1705
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1706
				local previousCount = #discover -- 1707
				local refreshed = getDiscoverEntries() -- 1708
				if success or #refreshed > 0 then -- 1708
					discover = refreshed -- 1709
				end -- 1709
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1710
				if not force and not projectIndexOpen then -- 1710
					tab = resolveDiscoverRefreshTab( -- 1713
						tab, -- 1713
						userSelectedTab, -- 1713
						previousCount, -- 1713
						#discover, -- 1713
						#____local -- 1713
					) -- 1713
				end -- 1713
				if selected ~= nil then -- 1713
					local location = resolveFeedLocation(____local, discover, selected) -- 1715
					if location.tab == tab then -- 1715
						index = location.index -- 1716
					end -- 1716
				end -- 1716
				index = normalizeFeedIndex( -- 1718
					index, -- 1718
					#entries() -- 1718
				) -- 1718
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1718
					render() -- 1720
				end -- 1720
			end, -- 1702
			force -- 1721
		) -- 1721
	end -- 1692
	if syncDiscover then -- 1692
		refreshDiscover(false) -- 1723
	else -- 1723
		render() -- 1724
	end -- 1724
	return host -- 1725
end -- 108
return ____exports -- 108