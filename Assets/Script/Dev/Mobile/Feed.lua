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
local ____TextInput = require("Dev.Mobile.TextInput") -- 25
local createTextInput = ____TextInput.createTextInput -- 25
local ____Controls = require("Dev.Mobile.Controls") -- 26
local MobileButton = ____Controls.MobileButton -- 26
local MobileChoiceButton = ____Controls.MobileChoiceButton -- 26
local MobileNewButton = ____Controls.MobileNewButton -- 26
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 26
local ____Visual = require("Dev.Mobile.Visual") -- 27
local GoIcon = ____Visual.GoIcon -- 27
local roundedRectVerts = ____Visual.roundedRectVerts -- 27
local RoundedStencil = ____Visual.RoundedStencil -- 27
local RoundedSurface = ____Visual.SceneSurface -- 27
local VerticalGradient = ____Visual.VerticalGradient -- 27
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 28
local startPackagePanel = ____PackagePanel.startPackagePanel -- 28
local ____ProjectIndex = require("Dev.Mobile.ProjectIndex") -- 29
local ProjectIndex = ____ProjectIndex.ProjectIndex -- 29
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 30
local normalizeMobileProjectName = ____ProjectCreate.normalizeMobileProjectName -- 30
local Updater = require("Tools.SelfUpdater.Service") -- 32
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 33
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 33
local colors = goTheme -- 70
local fontName = goTheme.font -- 72
local createSheetHeight = 304 -- 73
local createInputHeight = 44 -- 74
local createInputTop = 140 -- 75
local function OverlayActionButton(props) -- 79
	return React.createElement( -- 80
		"node", -- 80
		{ -- 80
			key = props.key, -- 80
			tag = props.tag, -- 80
			x = props.x, -- 80
			y = props.y or 20, -- 80
			width = props.width, -- 80
			height = 48, -- 80
			anchorX = 0, -- 80
			anchorY = 0, -- 80
			touchEnabled = true, -- 80
			swallowTouches = true, -- 80
			onTapped = props.onTapped -- 80
		}, -- 80
		React.createElement( -- 80
			"draw-node", -- 80
			{renderOrder = 2}, -- 80
			React.createElement( -- 80
				"polygon-shape", -- 80
				{ -- 80
					verts = roundedRectVerts(props.width, 48, 14), -- 80
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 80
					borderWidth = 1, -- 80
					borderColor = props.danger and goTheme.danger or colors.border -- 80
				} -- 80
			) -- 80
		), -- 80
		React.createElement("label", { -- 80
			x = props.width / 2, -- 80
			y = 24, -- 80
			fontName = fontName, -- 80
			fontSize = props.fontSize or 17, -- 80
			text = props.text, -- 80
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 80
			renderOrder = 3 -- 80
		}) -- 80
	) -- 80
end -- 79
local function conciseDescription(text, limit) -- 88
	local length = (utf8.len(text)) or 0 -- 89
	if length <= limit then -- 89
		return text -- 90
	end -- 90
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 91
	return string.sub(text, 1, stop - 1) .. "…" -- 92
end -- 88
local function formatTransferBytes(bytes) -- 95
	if bytes < 1024 then -- 95
		return tostring(math.floor(bytes)) .. " B" -- 96
	end -- 96
	local value = bytes -- 97
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 98
	for ____, unit in ipairs(units) do -- 99
		value = value / 1024 -- 100
		if value < 1024 or unit == "TiB" then -- 100
			return (string.format("%.1f", value) .. " ") .. unit -- 101
		end -- 101
	end -- 101
	return tostring(math.floor(bytes)) .. " B" -- 103
end -- 95
function ____exports.startMobileFeed(options) -- 106
	local host, submitCreate, updatePanel, render, refreshDiscover -- 106
	local function getLocalEntries(dirtyProjectPath) -- 107
		return __TS__ArrayMap( -- 108
			options.getLocalEntries(dirtyProjectPath), -- 108
			function(____, entry) return __TS__ObjectAssign( -- 108
				{}, -- 108
				entry, -- 108
				{title = projectDisplayName(entry.workDir, entry.title)} -- 108
			) end -- 108
		) -- 108
	end -- 107
	local getDiscoverEntries = options.getDiscoverEntries -- 109
	local onPlay = options.onPlay -- 110
	local onRemix = options.onRemix -- 111
	local prepare = options.prepare -- 112
	local syncDiscover = options.syncDiscover -- 113
	local canShare = App.platform ~= "Web" -- 114
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 115
	local tab = "local" -- 116
	local index = 0 -- 117
	local drag = Vec2.zero -- 118
	local dragAxis = "none" -- 119
	local discoverError = "" -- 120
	local preparing = false -- 121
	local transitioning = false -- 122
	local prepareStatus = "" -- 123
	local prepareProgress = 0 -- 124
	local prepareTransferredBytes = 0 -- 125
	local prepareCanceled = false -- 126
	local synchronizing = false -- 127
	local syncConfirmation -- 128
	local syncFailure = "" -- 129
	local managementOpen = false -- 130
	local catalogSyncing = false -- 131
	local catalogStatus = "" -- 132
	local catalogStatusView -- 133
	local repairResourceId = "" -- 134
	local userSelectedTab = false -- 135
	local active = true -- 136
	local leaving = false -- 137
	local packagePanel -- 138
	local settingsOpen = false -- 139
	local createOpen = false -- 140
	local projectIndexOpen = false -- 141
	local createName = "" -- 142
	local createLanguage = "typescript" -- 143
	local dismissedCreateComposition = false -- 144
	local createError = "" -- 145
	local gamepadUsed = false -- 146
	local returnEntry = options.initialEntry -- 147
	local ____opt_0 = options.initialEntries -- 147
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 149
	local ____opt_2 = options.initialEntries -- 149
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 148
	local cardRef = reference() -- 152
	local mouthMask = reference() -- 153
	local launchRef = reference() -- 154
	local cableRef = reference() -- 155
	local slotRef = reference() -- 156
	local lastTouchTime = App.runningTime -- 157
	local guideShown = false -- 158
	local lastTapTime = -1 -- 159
	local transitionRevision = 0 -- 160
	local guidePlayed = false -- 161
	local function cancelGuide() -- 162
		lastTouchTime = App.runningTime -- 163
		guideShown = false -- 164
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 164
		if ____opt_5 ~= nil then -- 164
			____opt_5:removeFromParent(true) -- 165
		end -- 165
	end -- 162
	local indexRef = reference() -- 167
	local infoRef = reference() -- 168
	local headerRef = reference() -- 169
	local menuRef = reference() -- 170
	local swapRef = reference() -- 171
	local gearRef = reference() -- 172
	local dragStartX = 0 -- 173
	local dragStartY = 0 -- 174
	local dragSampleTime = 0 -- 175
	local dragVelocityX = 0 -- 176
	local createInputRef = reference() -- 177
	local discover = getDiscoverEntries() -- 178
	local ____local = getLocalEntries() -- 179
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 181
	tab = initialLocation.tab -- 182
	index = initialLocation.index -- 183
	host = Node() -- 185
	host.tag = "mobile-feed" -- 186
	host.scaleX = App.devicePixelRatio -- 187
	host.scaleY = App.devicePixelRatio -- 188
	host:addTo(Director.systemUI) -- 189
	local function isActive() -- 191
		return active and not leaving and host.parent ~= nil -- 191
	end -- 191
	local function closeSettings() -- 193
		if not settingsOpen then -- 193
			return -- 194
		end -- 194
		settingsOpen = false -- 195
		if gearRef.current then -- 195
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 196
		end -- 196
		local menu = menuRef.current -- 197
		if not menu or App.reducedMotion then -- 197
			render() -- 199
			return -- 200
		end -- 200
		menu:perform(Spawn( -- 202
			Opacity(0.16, menu.opacity, 0), -- 204
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 205
			Move( -- 206
				0.16, -- 206
				menu.position, -- 206
				Vec2(menu.x, menu.y + 6), -- 206
				Ease.InQuad -- 206
			) -- 206
		)) -- 206
		thread(function() -- 209
			sleep(0.16) -- 210
			if isActive() and menuRef.current == menu then -- 210
				render() -- 211
			end -- 211
		end) -- 209
	end -- 193
	local function entries() -- 214
		return tab == "discover" and discover or ____local -- 214
	end -- 214
	local function current() -- 215
		return entries()[normalizeFeedIndex( -- 215
			index, -- 215
			#entries() -- 215
		) + 1] -- 215
	end -- 215
	local rememberedEntryKey = "" -- 216
	local function rememberCurrent() -- 217
		local item = current() -- 218
		if item == nil or not options.onCurrentEntryChanged then -- 218
			return -- 219
		end -- 219
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 220
		if key == rememberedEntryKey then -- 220
			return -- 221
		end -- 221
		rememberedEntryKey = key -- 222
		rememberedEntries[item.kind] = item -- 223
		options.onCurrentEntryChanged(item) -- 224
	end -- 217
	local function canEditCreate() -- 226
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 226
	end -- 226
	local createInput = createTextInput({ -- 227
		fontSize = math.floor(16 * mobileFontScale), -- 228
		singleLine = true, -- 229
		background = colors.background, -- 230
		getText = function() return createName end, -- 231
		setText = function(text) -- 232
			createName = text -- 233
		end, -- 232
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 235
		isEnabled = canEditCreate, -- 236
		onReturn = function() -- 237
			submitCreate() -- 238
			return true -- 239
		end -- 237
	}) -- 237
	local blurCreateInput = createInput.blur -- 242
	local function closeCreate() -- 243
		blurCreateInput() -- 244
		createOpen = false -- 245
		createName = "" -- 246
		createError = "" -- 247
		render() -- 248
	end -- 243
	local function openCreate() -- 250
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 250
			return -- 251
		end -- 251
		projectIndexOpen = false -- 252
		createOpen = true -- 253
		createLanguage = "typescript" -- 254
		createName = "" -- 255
		dismissedCreateComposition = false -- 256
		createError = "" -- 257
		render() -- 258
		createInput.deferFocus() -- 259
	end -- 250
	local function openProjectIndex() -- 261
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 261
			return -- 262
		end -- 262
		if tab == "local" then -- 262
			____local = getLocalEntries() -- 263
		end -- 263
		projectIndexOpen = true -- 264
		render() -- 265
	end -- 261
	submitCreate = function() -- 267
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 267
			return -- 268
		end -- 268
		if createInput.isComposing() then -- 268
			return -- 269
		end -- 269
		local name = normalizeMobileProjectName(createName) -- 270
		if not name then -- 270
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 272
			render() -- 273
			return -- 274
		end -- 274
		local language = createLanguage -- 276
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 277
		blurCreateInput() -- 278
		createOpen = false -- 279
		createName = "" -- 280
		render() -- 281
		onRemix( -- 282
			draftEntry, -- 282
			function() return options.createProject(draftEntry.title, language) end -- 282
		) -- 282
	end -- 267
	local function openPackage(mode, path, pickOnOpen) -- 285
		if pickOnOpen == nil then -- 285
			pickOnOpen = false -- 285
		end -- 285
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 285
			return -- 297
		end -- 297
		projectIndexOpen = false -- 298
		settingsOpen = false -- 299
		render() -- 300
		packagePanel = startPackagePanel({ -- 301
			mode = mode, -- 302
			path = path, -- 303
			pickOnOpen = pickOnOpen, -- 304
			entry = current(), -- 305
			onNew = openCreate, -- 306
			onClosed = function() -- 307
				packagePanel = nil -- 308
			end, -- 307
			onImported = function(entry, play) -- 310
				if not isActive() then -- 310
					return -- 311
				end -- 311
				____local = getLocalEntries(entry.workDir) -- 312
				local imported = __TS__ArrayFind( -- 313
					____local, -- 313
					function(____, item) return item.workDir == entry.workDir end -- 313
				) or entry -- 313
				returnEntry = imported -- 314
				local location = resolveFeedLocation(____local, discover, imported) -- 315
				tab = "local" -- 316
				index = location.index -- 317
				render() -- 318
				if play then -- 318
					onPlay(imported) -- 319
				end -- 319
			end -- 310
		}) -- 310
	end -- 285
	local updateAvailable = Updater.getState().available -- 324
	local function openUpdate() -- 325
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 325
			return -- 326
		end -- 326
		updatePanel = createGoUpdaterPanel(function() -- 327
			updatePanel = nil -- 327
		end) -- 327
		updatePanel:addTo(Director.systemUI) -- 328
	end -- 325
	local receiveElapsed = 0 -- 330
	host:schedule(function(dt) -- 331
		receiveElapsed = receiveElapsed + dt -- 332
		if receiveElapsed < 0.5 then -- 332
			return false -- 333
		end -- 333
		receiveElapsed = 0 -- 334
		local available = Updater.getState().available -- 335
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 335
			updateAvailable = available -- 337
			render() -- 338
		end -- 338
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 338
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 338
				local guide = createGestureGuide(zh) -- 361
				guide.order = 500 -- 362
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 363
				host:addChild(guide) -- 364
				guideShown = true -- 365
				guidePlayed = true -- 366
			end -- 366
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 368
			if path ~= "" then -- 368
				openPackage("receive", path) -- 369
			end -- 369
		end -- 369
		return false -- 371
	end) -- 331
	local function setTab(next) -- 374
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 374
			return -- 375
		end -- 375
		userSelectedTab = true -- 376
		returnEntry = nil -- 377
		if tab == next then -- 377
			return -- 378
		end -- 378
		if createOpen then -- 378
			blurCreateInput() -- 380
			createOpen = false -- 381
			createName = "" -- 382
			createError = "" -- 383
		end -- 383
		local direction = next == "discover" and 1 or -1 -- 385
		local ____App_reducedMotion_7 -- 386
		if App.reducedMotion then -- 386
			____App_reducedMotion_7 = nil -- 386
		else -- 386
			____App_reducedMotion_7 = cardRef.current -- 386
		end -- 386
		local outgoing = ____App_reducedMotion_7 -- 386
		if outgoing ~= nil then -- 386
			outgoing:removeFromParent(false) -- 387
		end -- 387
		tab = next -- 388
		local target = rememberedEntries[next] -- 389
		local ____temp_10 -- 390
		if target == nil then -- 390
			____temp_10 = nil -- 390
		else -- 390
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 390
		end -- 390
		local location = ____temp_10 -- 390
		index = (location and location.tab) == next and location.index or 0 -- 391
		render() -- 392
		if not App.reducedMotion then -- 392
			local incoming = launchRef.current -- 394
			if incoming then -- 394
				incoming:perform(Spawn( -- 396
					Opacity(0.24, 0, 1), -- 398
					Move( -- 399
						0.43, -- 399
						Vec2(incoming.x + direction * 52, incoming.y), -- 399
						incoming.position, -- 399
						Ease.OutBack -- 399
					), -- 399
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 400
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 401
				)) -- 401
			end -- 401
			local ____opt_13 = infoRef.current -- 401
			if ____opt_13 ~= nil then -- 401
				____opt_13:perform(Spawn( -- 404
					Opacity(0.31, 0, 1), -- 404
					Move( -- 404
						0.31, -- 404
						Vec2(0, -16), -- 404
						Vec2.zero, -- 404
						Ease.OutCubic -- 404
					) -- 404
				)) -- 404
			end -- 404
			local ____opt_15 = swapRef.current -- 404
			if ____opt_15 ~= nil then -- 404
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 405
			end -- 405
			if outgoing then -- 405
				local ghost = Node() -- 407
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 408
				local disable -- 409
				disable = function(node) -- 409
					node.touchEnabled = false -- 410
					node:eachChild(function(child) -- 411
						disable(child) -- 412
						return false -- 413
					end) -- 411
				end -- 409
				disable(outgoing) -- 416
				ghost:addChild(outgoing) -- 417
				host:addChild(ghost) -- 418
				outgoing:perform(Spawn( -- 419
					Opacity(0.19, outgoing.opacity, 0), -- 419
					Move( -- 419
						0.19, -- 419
						outgoing.position, -- 419
						Vec2(-direction * 48, 0), -- 419
						Ease.OutCubic -- 419
					) -- 419
				)) -- 419
				thread(function() -- 420
					sleep(0.2) -- 421
					if ghost.parent then -- 421
						ghost:removeFromParent(true) -- 422
					end -- 422
				end) -- 420
			end -- 420
		end -- 420
	end -- 374
	local function activate(action, item) -- 427
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 427
			return -- 428
		end -- 428
		if item.webPlayUrl then -- 428
			render() -- 430
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 431
			if url then -- 431
				App:openURL(url) -- 432
			end -- 432
			return -- 433
		end -- 433
		item.launchError = nil -- 435
		local function done() -- 436
			returnEntry = item -- 437
			local ____temp_17 -- 438
			if action == "play" then -- 438
				____temp_17 = onPlay(item) -- 438
			else -- 438
				____temp_17 = onRemix(item) -- 438
			end -- 438
			return ____temp_17 -- 438
		end -- 436
		if item.kind == "local" or item.installed then -- 436
			done() -- 441
			return -- 442
		end -- 442
		preparing = true -- 444
		prepareProgress = 0 -- 445
		prepareTransferredBytes = 0 -- 446
		prepareCanceled = false -- 447
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 448
		render() -- 449
		local repairIncomplete = repairResourceId == item.id -- 450
		repairResourceId = "" -- 451
		prepare( -- 452
			item, -- 452
			repairIncomplete, -- 452
			function(progress, message, transferredBytes) -- 452
				if not isActive() then -- 452
					return -- 453
				end -- 453
				prepareProgress = math.max( -- 454
					0, -- 454
					math.min(1, progress) -- 454
				) -- 454
				if transferredBytes ~= nil then -- 454
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 455
				end -- 455
				prepareStatus = message -- 456
				render() -- 457
			end, -- 452
			function(success, ready, message, repairable) -- 458
				if not isActive() then -- 458
					return -- 459
				end -- 459
				preparing = false -- 460
				if not success or not ready then -- 460
					repairResourceId = repairable and item.id or "" -- 462
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 463
					render() -- 464
					return -- 465
				end -- 465
				item.fileName = ready.fileName -- 467
				item.workDir = ready.workDir -- 468
				item.installed = true -- 469
				prepareStatus = "" -- 470
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 470
					done() -- 471
				else -- 471
					render() -- 472
				end -- 472
			end, -- 458
			function() return prepareCanceled or not isActive() end -- 473
		) -- 473
	end -- 427
	local function cancelPrepare() -- 475
		if not preparing or prepareCanceled then -- 475
			return -- 476
		end -- 476
		prepareCanceled = true -- 477
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 478
		render() -- 479
	end -- 475
	local function closeManagement() -- 481
		managementOpen = false -- 481
		render() -- 481
	end -- 481
	local function openManagement() -- 482
		local item = current() -- 483
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 483
			return -- 485
		end -- 485
		managementOpen = not managementOpen -- 486
		render() -- 487
	end -- 482
	local function dismissSyncConfirmation() -- 489
		syncConfirmation = nil -- 489
		render() -- 489
	end -- 489
	local function synchronize(item, force) -- 490
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 490
			return -- 492
		end -- 492
		syncConfirmation = nil -- 493
		managementOpen = false -- 494
		preparing = true -- 495
		synchronizing = true -- 496
		prepareProgress = 0 -- 497
		prepareTransferredBytes = 0 -- 498
		prepareCanceled = false -- 499
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 500
		render() -- 501
		options.sync( -- 502
			item, -- 502
			force, -- 502
			function(progress, message, transferredBytes) -- 502
				if not isActive() then -- 502
					return -- 503
				end -- 503
				prepareProgress = math.max( -- 504
					0, -- 504
					math.min(1, progress) -- 504
				) -- 504
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 505
				prepareStatus = message -- 506
				render() -- 507
			end, -- 502
			function(success, ready, message, forceable) -- 508
				if not isActive() then -- 508
					return -- 509
				end -- 509
				preparing = false -- 510
				synchronizing = false -- 511
				if success and ready then -- 511
					____local = getLocalEntries(ready.workDir) -- 513
					discover = getDiscoverEntries() -- 514
					local sameEntry = __TS__ArrayFindIndex( -- 515
						____local, -- 515
						function(____, entry) return entry.fileName == item.fileName end -- 515
					) -- 515
					local sameResource = __TS__ArrayFindIndex( -- 516
						____local, -- 516
						function(____, entry) -- 516
							local ____opt_18 = entry.resource -- 516
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 516
							local ____opt_20 = item.resource -- 516
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 516
						end -- 516
					) -- 516
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 517
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 518
				else -- 518
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 520
					if not force and forceable and not prepareCanceled then -- 520
						syncFailure = prepareStatus -- 522
						syncConfirmation = item -- 523
					end -- 523
				end -- 523
				render() -- 526
			end, -- 508
			function() return prepareCanceled or not isActive() end -- 527
		) -- 527
	end -- 490
	local function commit(action) -- 530
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 530
			return -- 531
		end -- 531
		if action == "play" or action == "remix" then -- 531
			local card = cardRef.current -- 533
			if card then -- 533
				card.position = Vec2.zero -- 534
			end -- 534
		end -- 534
		repeat -- 534
			local ____switch106 = action -- 534
			local ____cond106 = ____switch106 == "previous" or ____switch106 == "next" -- 534
			if ____cond106 then -- 534
				do -- 534
					returnEntry = nil -- 539
					local target = nextFeedIndex( -- 540
						index + (action == "next" and 1 or -1), -- 540
						#entries(), -- 540
						tab -- 540
					) -- 540
					if target == index then -- 540
						local card = cardRef.current -- 542
						if card then -- 542
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 543
						end -- 543
						return -- 544
					end -- 544
					transitionRevision = transitionRevision + 1 -- 546
					local revision = transitionRevision -- 546
					local duration = App.reducedMotion and 0 or 0.32 -- 547
					local function finish() -- 548
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 548
							return -- 549
						end -- 549
						index = target -- 550
						transitioning = false -- 551
						App:vibrate(0.012) -- 552
						render() -- 553
					end -- 548
					local card = cardRef.current -- 555
					if duration > 0 and card then -- 555
						transitioning = "browse" -- 557
						card:perform(Move( -- 558
							duration, -- 558
							card.position, -- 558
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 558
							Ease.OutCubic -- 558
						)) -- 558
						thread(function() -- 559
							sleep(duration) -- 560
							finish() -- 561
						end) -- 559
					else -- 559
						finish() -- 563
					end -- 563
					return -- 564
				end -- 564
			end -- 564
			____cond106 = ____cond106 or ____switch106 == "play" -- 564
			if ____cond106 then -- 564
				do -- 564
					local item = current() -- 567
					local cartridge = launchRef.current -- 568
					local slot = slotRef.current -- 569
					if not cartridge or App.reducedMotion or item and item.webPlayUrl then -- 569
						activate("play", item) -- 571
						return -- 572
					end -- 572
					transitioning = "play" -- 574
					transitionRevision = transitionRevision + 1 -- 575
					local revision = transitionRevision -- 575
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 576
						local node = ref.current -- 577
						if node then -- 577
							node:perform(Opacity(0.16, node.opacity, 0)) -- 578
						end -- 578
					end -- 578
					local slotX = App.safeArea.left - 30 -- 580
					local mouthX = slotX + 143.5 -- 581
					local fit = math.min(1, 216 / cartridge.height) -- 582
					local halfWidth = cartridge.width * fit / 2 -- 583
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 584
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 585
					if slot then -- 585
						slot:stopAllActions() -- 587
						slot:perform(Spawn( -- 588
							Opacity(0.22, slot.opacity, 1), -- 588
							Move( -- 588
								0.22, -- 588
								slot.position, -- 588
								Vec2(slotX, cartridge.y - 140), -- 588
								Ease.OutCubic -- 588
							) -- 588
						)) -- 588
					end -- 588
					if mouthMask.current then -- 588
						mouthMask.current:perform(Move( -- 591
							0.22, -- 591
							mouthMask.current.position, -- 591
							Vec2(mouthX, 0), -- 591
							Ease.OutCubic -- 591
						)) -- 591
					end -- 591
					cartridge:stopAllActions() -- 593
					cartridge:perform(Sequence( -- 594
						Spawn( -- 595
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 596
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 597
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 598
						), -- 598
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 600
					)) -- 600
					thread(function() -- 602
						sleep(0.74) -- 603
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 603
							return -- 604
						end -- 604
						transitioning = false -- 605
						activate("play", item) -- 606
					end) -- 602
					return -- 608
				end -- 608
			end -- 608
			____cond106 = ____cond106 or ____switch106 == "remix" -- 608
			if ____cond106 then -- 608
				activate( -- 611
					"remix", -- 611
					current() -- 611
				) -- 611
				return -- 612
			end -- 612
			do -- 612
				return -- 614
			end -- 614
		until true -- 614
	end -- 530
	local function openAgentConfig() -- 618
		settingsOpen = false -- 619
		render() -- 620
		startMobileLLMManager({ -- 621
			coveredNode = host, -- 622
			selectedId = getMobileLLMSelection(), -- 623
			onSelected = function() -- 624
			end, -- 624
			onClose = function() -- 625
				if isActive() then -- 625
					render() -- 626
				end -- 626
			end -- 625
		}) -- 625
	end -- 618
	local function switchMode() -- 630
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 630
			return -- 631
		end -- 631
		leaving = true -- 632
		options.onSwitchMode() -- 633
	end -- 630
	host:slot("SwitchUIMode", switchMode) -- 635
	render = function(forResize) -- 636
		if forResize == nil then -- 636
			forResize = false -- 636
		end -- 636
		if not isActive() then -- 636
			return -- 637
		end -- 637
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 637
			transitionRevision = transitionRevision + 1 -- 640
			transitioning = false -- 641
		end -- 641
		catalogStatusView = nil -- 643
		cardRef = reference() -- 644
		mouthMask = reference() -- 645
		launchRef = reference() -- 646
		cableRef = reference() -- 647
		slotRef = reference() -- 648
		infoRef = reference() -- 649
		indexRef = reference() -- 650
		local safeContentWidth = App.safeArea.width - 40 -- 652
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 653
			300, -- 653
			math.floor(safeContentWidth * 0.42) -- 653
		) -- 653
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 654
		local ____createOpen_27 = createOpen -- 655
		if ____createOpen_27 then -- 655
			local ____opt_25 = createInputRef.current -- 655
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 655
		end -- 655
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 655
		local restoreFocus = createInput.isFocused() -- 656
		if keptInput ~= nil then -- 656
			keptInput:removeFromParent(false) -- 657
		end -- 657
		if not keptInput then -- 657
			createInput.unmount() -- 659
			createInputRef = reference() -- 660
		end -- 660
		local createPanelRef = reference() -- 662
		host:removeAllChildren() -- 663
		host.scaleX = App.devicePixelRatio -- 664
		host.scaleY = App.devicePixelRatio -- 665
		local ____App_visualSize_30 = App.visualSize -- 666
		local width = ____App_visualSize_30.width -- 666
		local height = ____App_visualSize_30.height -- 666
		local safe = App.safeArea -- 667
		local left = safe.left -- 668
		local bottom = safe.bottom -- 669
		local usableWidth = safe.width -- 670
		local usableHeight = safe.height -- 671
		local wide = usableWidth >= 760 -- 672
		local compact = not wide and usableHeight < 700 -- 673
		local shortLandscape = wide and usableHeight < 500 -- 674
		local data = entries() -- 676
		index = normalizeFeedIndex(index, #data) -- 677
		local item = current() -- 678
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 679
		rememberCurrent() -- 682
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 683
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 684
		local infoHeight = 132 -- 685
		local bottomSpace = horizontal and 28 or math.max( -- 686
			48, -- 686
			math.min(80, usableHeight * 0.09) -- 686
		) -- 686
		local actionsY = bottom + bottomSpace -- 687
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 688
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 689
		local descriptionY = infoTop - 24 -- 690
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 691
		local coverScale = math.max( -- 692
			0.4, -- 693
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 694
		) -- 694
		local coverWidth = 236 * coverScale -- 696
		local coverHeight = 308 * coverScale -- 697
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 698
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 699
		local restCoverY = coverY + coverHeight / 2 -- 700
		local gestureHintY = bottom + 18 -- 701
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 703
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 704
		local actionHeight = 44 -- 705
		local actionFontSize = math.floor(15 * mobileFontScale) -- 706
		local actionGap = 6 -- 707
		local actionWidth = math.min( -- 708
			106, -- 708
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 708
		) -- 708
		local pages = visibleFeedPages(index, #data, tab) -- 709
		local headerRenderOrder = 1000 -- 710
		local ____array_35 = __TS__SparseArrayNew( -- 710
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 712
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 713
			{ -- 714
				tag = "mobile-feed-import", -- 714
				icon = "plus", -- 714
				text = zh and "导入作品包" or "Import package", -- 714
				run = function() return openPackage("add", nil, true) end -- 714
			}, -- 714
			table.unpack(updateAvailable and ({{tag = "mobile-engine-update", icon = "up", text = zh and "引擎更新" or "Engine update", run = openUpdate}}) or ({})) -- 715
		) -- 715
		__TS__SparseArrayPush( -- 715
			____array_35, -- 715
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 716
		) -- 716
		local settingsActions = {__TS__SparseArraySpread(____array_35)} -- 711
		local settingsHeight = 12 + #settingsActions * 48 -- 718
		local function feedInputBlocked() -- 721
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 721
		end -- 721
		local ____toNode_99 = toNode -- 724
		local ____React_createElement_98 = React.createElement -- 724
		local ____array_97 = __TS__SparseArrayNew( -- 724
			"node", -- 724
			{ -- 724
				tag = "mobile-feed-scene", -- 724
				x = -width / 2, -- 724
				y = -height / 2, -- 724
				width = width, -- 724
				height = height, -- 724
				anchorX = 0, -- 724
				anchorY = 0, -- 724
				touchEnabled = true, -- 724
				onTapBegan = function() -- 724
					if feedInputBlocked() then -- 724
						return -- 735
					end -- 735
					cancelGuide() -- 736
					drag = Vec2.zero -- 737
					dragAxis = "none" -- 738
					dragSampleTime = App.runningTime -- 739
					dragVelocityX = 0 -- 740
					local ____opt_36 = cardRef.current -- 740
					if ____opt_36 ~= nil then -- 740
						____opt_36:stopAllActions() -- 741
					end -- 741
					local ____opt_38 = launchRef.current -- 741
					if ____opt_38 ~= nil then -- 741
						____opt_38:stopAllActions() -- 742
					end -- 742
					local ____opt_40 = slotRef.current -- 742
					if ____opt_40 ~= nil then -- 742
						____opt_40:stopAllActions() -- 743
					end -- 743
					local ____opt_42 = cableRef.current -- 743
					if ____opt_42 ~= nil then -- 743
						____opt_42:stopAllActions() -- 744
					end -- 744
					local ____opt_44 = launchRef.current -- 744
					dragStartX = (____opt_44 and ____opt_44.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 745
					local ____opt_46 = cardRef.current -- 745
					dragStartY = ____opt_46 and ____opt_46.y or 0 -- 746
					if indexRef.current then -- 746
						indexRef.current.opacity = 1 -- 747
					end -- 747
				end, -- 734
				onTapMoved = function(touch) -- 734
					if feedInputBlocked() then -- 734
						return -- 750
					end -- 750
					drag = drag:add(touch.delta) -- 751
					local elapsed = App.runningTime - dragSampleTime -- 752
					if elapsed > 0 then -- 752
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 753
					end -- 753
					dragSampleTime = App.runningTime -- 754
					if dragAxis == "none" and math.max( -- 754
						math.abs(drag.x), -- 755
						math.abs(drag.y) -- 755
					) >= 12 then -- 755
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 756
						if dragAxis == "horizontal" and infoRef.current then -- 756
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 757
						end -- 757
					end -- 757
					if not preparing and not transitioning and cardRef.current then -- 757
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 760
						if dragAxis == "horizontal" and slotRef.current then -- 760
							local distance = drag.x + dragStartX / 0.3 -- 762
							local progress = math.max( -- 763
								0, -- 763
								math.min(1, -distance / 115) -- 763
							) -- 763
							slotRef.current.opacity = math.min(1, progress * 2) -- 764
							slotRef.current.x = left - 220 + progress * 190 -- 765
							if launchRef.current then -- 765
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 767
									distance * 0.3, -- 767
									42, -- 767
									math.max(0, width - 70 - coverX - coverWidth) -- 767
								)) -- 767
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 768
								local ____launchRef_current_49 = launchRef.current -- 769
								local ____temp_48 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 769
								launchRef.current.scaleY = ____temp_48 -- 769
								____launchRef_current_49.scaleX = ____temp_48 -- 769
								slotRef.current.y = launchRef.current.y - 140 -- 770
								local cable = cableRef.current -- 771
								if cable then -- 771
									local reach = math.max( -- 773
										0, -- 773
										math.min(1, distance / 115) -- 773
									) -- 773
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 774
									cable.opacity = reach -- 775
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 776
								end -- 776
							end -- 776
						end -- 776
						cardRef.current.position = offset -- 780
					end -- 780
				end, -- 749
				onTapEnded = function() -- 749
					if feedInputBlocked() then -- 749
						return -- 784
					end -- 784
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 785
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 785
						lastTapTime = -1 -- 787
						commit("remix") -- 788
						return -- 789
					end -- 789
					lastTapTime = isTap and App.runningTime or -1 -- 791
					local action = resolveFeedGesture( -- 792
						dragAxis == "horizontal" and drag.x or 0, -- 793
						dragAxis == "vertical" and drag.y or 0, -- 794
						usableWidth, -- 795
						usableHeight, -- 796
						false, -- 797
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 798
					) -- 798
					drag = Vec2.zero -- 800
					dragAxis = "none" -- 801
					if indexRef.current then -- 801
						indexRef.current.opacity = 1 -- 802
					end -- 802
					if action == "remix" then -- 802
						local cable = cableRef.current -- 804
						local card = launchRef.current -- 804
						local item = current() -- 804
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 804
							transitioning = "remix" -- 806
							transitionRevision = transitionRevision + 1 -- 807
							local revision = transitionRevision -- 807
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 808
							cable:perform(Spawn( -- 809
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 809
								Opacity(0.12, cable.opacity, 1) -- 809
							)) -- 809
							thread(function() -- 810
								sleep(0.24) -- 811
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 811
									return -- 812
								end -- 812
								App:vibrate(0.012) -- 813
								sleep(0.12) -- 814
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 814
									return -- 815
								end -- 815
								transitioning = false -- 816
								render() -- 817
								activate("remix", item) -- 818
							end) -- 810
							return -- 820
						end -- 820
					end -- 820
					if action ~= "play" then -- 820
						local duration = App.reducedMotion and 0 or 0.23 -- 824
						local slot = slotRef.current -- 825
						local launch = launchRef.current -- 826
						local info = infoRef.current -- 827
						local cable = cableRef.current -- 828
						if cable then -- 828
							cable:perform(Spawn( -- 829
								Opacity(duration, cable.opacity, 0), -- 829
								Move( -- 829
									duration, -- 829
									cable.position, -- 829
									Vec2(width + 8, cable.y), -- 829
									Ease.OutCubic -- 829
								) -- 829
							)) -- 829
						end -- 829
						if slot then -- 829
							slot:perform(Spawn( -- 831
								Opacity(duration, slot.opacity, 0), -- 832
								Move( -- 832
									duration, -- 832
									slot.position, -- 832
									Vec2(left - 220, slot.y), -- 832
									Ease.OutCubic -- 832
								) -- 832
							)) -- 832
						end -- 832
						if launch then -- 832
							launch:perform(Spawn( -- 835
								Move( -- 837
									duration, -- 837
									launch.position, -- 837
									Vec2(coverX + coverWidth / 2, restCoverY), -- 837
									Ease.OutCubic -- 837
								), -- 837
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 838
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 839
							)) -- 839
						end -- 839
						if info then -- 839
							info:perform(Opacity(duration, info.opacity, 1)) -- 842
						end -- 842
					end -- 842
					if action == "none" and cardRef.current then -- 842
						local card = cardRef.current -- 845
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 846
					end -- 846
					commit(action) -- 848
				end, -- 783
				onMouseWheel = function(delta) -- 783
					if feedInputBlocked() then -- 783
						return -- 851
					end -- 851
					cancelGuide() -- 852
					commit(delta.y > 0 and "previous" or "next") -- 853
				end -- 850
			}, -- 850
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 850
			React.createElement( -- 850
				"node", -- 850
				{ -- 850
					order = 1, -- 850
					tag = "mobile-feed-slot", -- 850
					ref = slotRef, -- 850
					x = left - 220, -- 850
					y = coverY + (coverHeight - 280) / 2, -- 850
					opacity = 0 -- 850
				}, -- 850
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 850
			), -- 850
			React.createElement( -- 850
				"node", -- 850
				{ -- 850
					tag = "mobile-feed-remix-cable", -- 850
					ref = cableRef, -- 850
					x = width + 8, -- 850
					y = coverY + coverHeight / 2, -- 850
					opacity = 0, -- 850
					order = 3 -- 850
				}, -- 850
				React.createElement(RoundedSurface, { -- 850
					x = 0, -- 850
					y = -32, -- 850
					width = 16, -- 850
					height = 64, -- 850
					radius = 3, -- 850
					fillColor = 4280695863, -- 850
					borderWidth = 1, -- 850
					borderColor = 4285895812 -- 850
				}), -- 850
				React.createElement( -- 850
					"draw-node", -- 850
					{onMount = function(board) -- 850
						do -- 850
							local pin = 0 -- 863
							while pin < 8 do -- 863
								local lane = pin - 3.5 -- 864
								local y = lane * 7 -- 865
								local endY = lane * 14 -- 866
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 867
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 868
								board:drawPolyline( -- 869
									{ -- 869
										Vec2(10, y), -- 869
										Vec2(bend, y), -- 869
										Vec2( -- 869
											bend + math.abs(endY - y), -- 869
											endY -- 869
										), -- 869
										Vec2(width + 8, endY) -- 869
									}, -- 869
									1.15, -- 869
									copper, -- 869
									false -- 869
								) -- 869
								board:drawSegment( -- 870
									Vec2(-2, y), -- 870
									Vec2(8, y), -- 870
									1.9, -- 870
									Color(goTheme.brand) -- 870
								) -- 870
								local via = Vec2( -- 871
									bend + math.abs(endY - y), -- 871
									endY -- 871
								) -- 871
								board:drawDot(via, 2.6, copper) -- 872
								board:drawDot( -- 873
									via, -- 873
									1.1, -- 873
									Color(goTheme.panel) -- 873
								) -- 873
								pin = pin + 1 -- 863
							end -- 863
						end -- 863
					end} -- 862
				) -- 862
			) -- 862
		) -- 862
		local ____React_createElement_95 = React.createElement -- 862
		local ____array_94 = __TS__SparseArrayNew( -- 862
			"node", -- 862
			{visible = not projectIndexOpen, order = 2}, -- 862
			React.createElement( -- 862
				"node", -- 862
				{ -- 862
					order = 100, -- 862
					width = width, -- 862
					height = height, -- 862
					anchorX = 0, -- 862
					anchorY = 0, -- 862
					touchEnabled = true, -- 862
					swallowTouches = false, -- 862
					onTapFilter = function(touch) -- 862
						touch.enabled = false -- 887
						cancelGuide() -- 888
					end -- 886
				} -- 886
			) -- 886
		) -- 886
		local ____createOpen_68 -- 891
		if createOpen then -- 891
			____createOpen_68 = nil -- 891
		else -- 891
			local ____temp_67 -- 891
			if item ~= nil then -- 891
				local ____React_createElement_66 = React.createElement -- 891
				local ____temp_65 = { -- 891
					width = width, -- 891
					height = height, -- 891
					anchorX = 0, -- 891
					anchorY = 0, -- 891
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 891
				} -- 891
				local ____React_createElement_64 = React.createElement -- 891
				local ____temp_62 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 891
				local ____TS__ArrayMap_result_63 = __TS__ArrayMap( -- 900
					pages, -- 900
					function(____, page) -- 900
						local entry = data[page.index + 1] -- 901
						local activePage = page.offset == 0 -- 902
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 903
						local authorRef = reference() -- 904
						local ____React_createElement_60 = React.createElement -- 904
						local ____temp_58 = {y = -page.offset * usableHeight} -- 904
						local ____React_createElement_result_59 = React.createElement( -- 904
							"clip-node", -- 904
							{stencil = React.createElement( -- 904
								"node", -- 904
								{ref = activePage and mouthMask or nil}, -- 904
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 904
							)}, -- 904
							React.createElement( -- 904
								"node", -- 904
								{ -- 904
									tag = activePage and "mobile-feed-cartridge" or nil, -- 904
									ref = activePage and launchRef or nil, -- 904
									x = coverX + coverWidth / 2, -- 904
									y = coverY + coverHeight / 2, -- 904
									width = coverWidth, -- 904
									height = coverHeight, -- 904
									anchorX = 0.5, -- 904
									anchorY = 0.5 -- 904
								}, -- 904
								React.createElement(Cartridge, { -- 904
									entry = entry, -- 904
									x = 0, -- 904
									y = 0, -- 904
									width = coverWidth, -- 904
									height = coverHeight -- 904
								}) -- 904
							) -- 904
						) -- 904
						local ____temp_50 -- 921
						if #data > 0 then -- 921
							____temp_50 = React.createElement( -- 921
								"node", -- 921
								{ -- 921
									tag = activePage and "mobile-feed-index" or nil, -- 921
									ref = activePage and indexRef or nil, -- 921
									x = coverX + coverWidth / 2 - 40, -- 921
									y = horizontal and coverY - 26 or infoTop + 28, -- 921
									width = 80, -- 921
									height = 24, -- 921
									anchorX = 0, -- 921
									anchorY = 0, -- 921
									touchEnabled = activePage, -- 921
									swallowTouches = true, -- 921
									onMount = pressFeedback, -- 921
									onTapped = openProjectIndex -- 921
								}, -- 921
								React.createElement( -- 921
									"label", -- 921
									{ -- 921
										x = 40, -- 921
										y = 12, -- 921
										fontName = fontName, -- 921
										fontSize = 10, -- 921
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 921
										color3 = goTheme.muted -- 921
									} -- 921
								) -- 921
							) -- 921
						else -- 921
							____temp_50 = nil -- 945
						end -- 945
						local ____React_createElement_57 = React.createElement -- 945
						local ____array_56 = __TS__SparseArrayNew( -- 945
							"node", -- 945
							{ref = activePage and infoRef or nil}, -- 945
							React.createElement( -- 945
								"label", -- 945
								{ -- 945
									tag = activePage and "mobile-feed-current-title" or nil, -- 945
									x = infoX, -- 945
									y = infoTop, -- 945
									anchorX = 0, -- 945
									fontName = goTheme.headingFont, -- 945
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 945
									text = conciseDescription( -- 945
										displayTitle, -- 954
										math.floor(infoWidth / 24) -- 954
									), -- 954
									textWidth = -1, -- 954
									color3 = goTheme.text, -- 954
									alignment = "Left" -- 954
								} -- 954
							), -- 954
							React.createElement( -- 954
								Description, -- 959
								{ -- 959
									text = entry.description or "", -- 959
									x = infoX, -- 959
									y = descriptionY, -- 959
									width = infoWidth, -- 959
									active = activePage, -- 959
									onExpand = function(expanded, extraHeight) -- 959
										if not activePage then -- 959
											return -- 966
										end -- 966
										local offset = expanded and extraHeight or 0 -- 967
										local duration = App.reducedMotion and 0 or 0.26 -- 968
										local info = infoRef.current -- 969
										local author = authorRef.current -- 970
										local count = indexRef.current -- 971
										local cart = launchRef.current -- 972
										if info then -- 972
											info:perform(Move( -- 973
												duration, -- 973
												info.position, -- 973
												Vec2(0, offset), -- 973
												Ease.OutCubic -- 973
											)) -- 973
										end -- 973
										if author then -- 973
											author:perform(Move( -- 975
												duration, -- 977
												author.position, -- 978
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 979
												Ease.OutCubic -- 980
											)) -- 980
										end -- 980
										if not horizontal then -- 980
											restCoverY = coverY + coverHeight / 2 + offset -- 984
											if cart then -- 984
												cart:perform(Move( -- 985
													duration, -- 985
													cart.position, -- 985
													Vec2(cart.x, restCoverY), -- 985
													Ease.OutCubic -- 985
												)) -- 985
											end -- 985
											if count then -- 985
												count:perform(Move( -- 986
													duration, -- 986
													count.position, -- 986
													Vec2(count.x, infoTop + 28 + offset), -- 986
													Ease.OutCubic -- 986
												)) -- 986
											end -- 986
										end -- 986
									end -- 965
								} -- 965
							) -- 965
						) -- 965
						local ____React_createElement_55 = React.createElement -- 965
						local ____temp_54 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 965
						local ____temp_51 -- 991
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 991
							____temp_51 = React.createElement( -- 991
								"node", -- 991
								nil, -- 991
								React.createElement( -- 991
									"draw-node", -- 991
									{x = 13, y = 22}, -- 991
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 991
								), -- 991
								React.createElement("label", { -- 991
									x = 13, -- 991
									y = 22, -- 991
									fontName = fontName, -- 991
									fontSize = 13, -- 991
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 991
									color3 = 16777215 -- 991
								}), -- 991
								React.createElement( -- 991
									"label", -- 991
									{ -- 991
										x = 36, -- 991
										y = 22, -- 991
										anchorX = 0, -- 991
										fontName = fontName, -- 991
										fontSize = 14, -- 991
										text = conciseDescription( -- 991
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 999
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 999
										), -- 999
										color3 = goTheme.text, -- 999
										alignment = "Left" -- 999
									} -- 999
								) -- 999
							) -- 999
						else -- 999
							____temp_51 = nil -- 1002
						end -- 1002
						local ____temp_52 -- 1003
						if activePage and canManage then -- 1003
							____temp_52 = React.createElement(MobileButton, { -- 1003
								tag = "mobile-feed-manage", -- 1003
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1003
								y = 0, -- 1003
								width = actionWidth, -- 1003
								height = actionHeight, -- 1003
								fontSize = actionFontSize, -- 1003
								text = zh and "管理" or "Manage", -- 1003
								disabled = preparing or transitioning ~= false, -- 1003
								onTapped = openManagement -- 1003
							}) -- 1003
						else -- 1003
							____temp_52 = nil -- 1007
						end -- 1007
						local ____temp_53 -- 1008
						if not entry.webPlayUrl or entry.sourceUrl then -- 1008
							____temp_53 = React.createElement( -- 1008
								MobileButton, -- 1009
								{ -- 1009
									tag = activePage and "mobile-feed-remix" or nil, -- 1009
									x = infoWidth - 2 * actionWidth - actionGap, -- 1009
									y = 0, -- 1009
									width = actionWidth, -- 1009
									height = actionHeight, -- 1009
									fontSize = actionFontSize, -- 1009
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1009
									disabled = not activePage or preparing or transitioning ~= false, -- 1009
									onTapped = function() return commit("remix") end -- 1009
								} -- 1009
							) -- 1009
						else -- 1009
							____temp_53 = nil -- 1020
						end -- 1020
						__TS__SparseArrayPush( -- 1020
							____array_56, -- 1020
							____React_createElement_55( -- 1020
								"node", -- 1020
								____temp_54, -- 1020
								____temp_51, -- 1020
								____temp_52, -- 1020
								____temp_53, -- 1020
								React.createElement( -- 1020
									MobileButton, -- 1021
									{ -- 1021
										tag = activePage and "mobile-feed-play" or nil, -- 1021
										x = infoWidth - actionWidth, -- 1021
										y = 0, -- 1021
										width = actionWidth, -- 1021
										height = actionHeight, -- 1021
										fontSize = actionFontSize, -- 1021
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 1021
										primary = true, -- 1021
										disabled = not activePage or preparing or transitioning ~= false, -- 1021
										onTapped = function() return commit("play") end -- 1021
									} -- 1021
								) -- 1021
							) -- 1021
						) -- 1021
						return ____React_createElement_60( -- 905
							"node", -- 905
							____temp_58, -- 905
							____React_createElement_result_59, -- 905
							____temp_50, -- 905
							____React_createElement_57(__TS__SparseArraySpread(____array_56)) -- 905
						) -- 905
					end -- 900
				) -- 900
				local ____temp_61 -- 1038
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1038
					____temp_61 = React.createElement("label", { -- 1038
						x = infoX, -- 1038
						y = gestureHintY, -- 1038
						anchorX = 0, -- 1038
						fontName = fontName, -- 1038
						fontSize = 11, -- 1038
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 1038
						textWidth = infoWidth, -- 1038
						alignment = "Left", -- 1038
						color3 = goTheme.muted -- 1038
					}) -- 1038
				else -- 1038
					____temp_61 = nil -- 1057
				end -- 1057
				____temp_67 = ____React_createElement_66( -- 891
					"clip-node", -- 891
					____temp_65, -- 891
					____React_createElement_64("node", ____temp_62, ____TS__ArrayMap_result_63, ____temp_61) -- 891
				) -- 891
			else -- 891
				____temp_67 = React.createElement( -- 1060
					"node", -- 1060
					nil, -- 1060
					React.createElement("label", { -- 1060
						x = left + usableWidth / 2, -- 1060
						y = bottom + usableHeight / 2 + 20, -- 1060
						fontName = fontName, -- 1060
						fontSize = 22, -- 1060
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1060
						color3 = goTheme.text -- 1060
					}), -- 1060
					React.createElement("label", { -- 1060
						x = left + usableWidth / 2, -- 1060
						y = bottom + usableHeight / 2 - 28, -- 1060
						fontName = fontName, -- 1060
						fontSize = 14, -- 1060
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1060
						textWidth = usableWidth - 48, -- 1060
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1060
					}) -- 1060
				) -- 1060
			end -- 1060
			____createOpen_68 = ____temp_67 -- 891
		end -- 891
		__TS__SparseArrayPush(____array_94, ____createOpen_68) -- 891
		local ____temp_69 -- 1081
		if not createOpen and item == nil and tab == "local" then -- 1081
			____temp_69 = React.createElement( -- 1081
				"node", -- 1081
				nil, -- 1081
				React.createElement(MobileButton, { -- 1081
					tag = "mobile-empty-new", -- 1081
					x = left + 20, -- 1081
					y = bottom + 24, -- 1081
					width = (usableWidth - 52) / 2, -- 1081
					text = zh and "新建作品" or "New game", -- 1081
					onTapped = openCreate -- 1081
				}), -- 1081
				React.createElement( -- 1081
					MobileButton, -- 1091
					{ -- 1091
						tag = "mobile-empty-import", -- 1091
						x = left + 32 + (usableWidth - 52) / 2, -- 1091
						y = bottom + 24, -- 1091
						width = (usableWidth - 52) / 2, -- 1091
						text = zh and "导入作品包" or "Import package", -- 1091
						fontSize = 15, -- 1091
						primary = true, -- 1091
						onTapped = function() return openPackage("add", nil, true) end -- 1091
					} -- 1091
				) -- 1091
			) -- 1091
		else -- 1091
			____temp_69 = nil -- 1102
		end -- 1102
		__TS__SparseArrayPush(____array_94, ____temp_69) -- 1102
		local ____temp_70 -- 1103
		if item == nil and tab == "discover" and syncDiscover then -- 1103
			____temp_70 = React.createElement( -- 1103
				MobileButton, -- 1104
				{ -- 1104
					tag = "mobile-feed-empty-index", -- 1104
					x = left + (usableWidth - 160) / 2, -- 1104
					y = bottom + 24, -- 1104
					width = 160, -- 1104
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1104
					onTapped = function() -- 1104
						if discoverError ~= "" then -- 1104
							refreshDiscover(true) -- 1110
						else -- 1110
							openProjectIndex() -- 1110
						end -- 1110
					end -- 1110
				} -- 1110
			) -- 1110
		else -- 1110
			____temp_70 = nil -- 1112
		end -- 1112
		__TS__SparseArrayPush(____array_94, ____temp_70) -- 1112
		local ____React_createElement_75 = React.createElement -- 1112
		local ____array_74 = __TS__SparseArrayNew( -- 1112
			"node", -- 1112
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1112
			React.createElement(RoundedSurface, { -- 1112
				x = 0, -- 1112
				y = bottom + usableHeight - 76, -- 1112
				width = width, -- 1112
				height = height - bottom - usableHeight + 76, -- 1112
				radius = 0, -- 1112
				fillColor = goTheme.backgroundTop -- 1112
			}) -- 1112
		) -- 1112
		local ____settingsOpen_71 -- 1122
		if settingsOpen then -- 1122
			____settingsOpen_71 = React.createElement("node", { -- 1122
				width = width, -- 1122
				height = height, -- 1122
				anchorX = 0, -- 1122
				anchorY = 0, -- 1122
				touchEnabled = true, -- 1122
				swallowTouches = true, -- 1122
				onTapped = closeSettings -- 1122
			}) -- 1122
		else -- 1122
			____settingsOpen_71 = nil -- 1132
		end -- 1132
		__TS__SparseArrayPush( -- 1132
			____array_74, -- 1132
			____settingsOpen_71, -- 1132
			React.createElement( -- 1132
				"node", -- 1132
				{ -- 1132
					tag = "mobile-feed-scene-toggle", -- 1132
					x = left + 20, -- 1132
					y = bottom + usableHeight - 58, -- 1132
					width = 140, -- 1132
					height = 40, -- 1132
					anchorX = 0, -- 1132
					anchorY = 0, -- 1132
					touchEnabled = not preparing and not transitioning, -- 1132
					swallowTouches = true, -- 1132
					onMount = pressFeedback, -- 1132
					onTapped = function() -- 1132
						____local = getLocalEntries() -- 1145
						setTab(tab == "local" and "discover" or "local") -- 1146
					end -- 1144
				}, -- 1144
				React.createElement( -- 1144
					"node", -- 1144
					{ref = swapRef, x = 8, y = 20}, -- 1144
					React.createElement(GoIcon, { -- 1144
						name = "swap", -- 1144
						x = -8, -- 1144
						y = -8, -- 1144
						size = 16, -- 1144
						color = goTheme.brand -- 1144
					}) -- 1144
				), -- 1144
				React.createElement("label", { -- 1144
					x = 27, -- 1144
					y = 20, -- 1144
					anchorX = 0, -- 1144
					fontName = goTheme.headingFont, -- 1144
					fontSize = 17, -- 1144
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1144
					color3 = goTheme.text, -- 1144
					alignment = "Left" -- 1144
				}), -- 1144
				React.createElement("label", { -- 1144
					x = zh and 76 or 104, -- 1144
					y = 20, -- 1144
					anchorX = 0, -- 1144
					fontName = fontName, -- 1144
					fontSize = 11, -- 1144
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1144
					color3 = goTheme.muted, -- 1144
					alignment = "Left" -- 1144
				}) -- 1144
			) -- 1144
		) -- 1144
		local ____options_createProject_72 -- 1173
		if options.createProject then -- 1173
			____options_createProject_72 = React.createElement(MobileNewButton, { -- 1173
				tag = "mobile-feed-create", -- 1173
				x = left + usableWidth - 140, -- 1173
				y = bottom + usableHeight - 54, -- 1173
				text = zh and "制造" or "Create", -- 1173
				onTapped = openCreate -- 1173
			}) -- 1173
		else -- 1173
			____options_createProject_72 = nil -- 1181
		end -- 1181
		__TS__SparseArrayPush( -- 1181
			____array_74, -- 1181
			____options_createProject_72, -- 1181
			React.createElement( -- 1181
				"node", -- 1181
				{ -- 1181
					onMount = pressFeedback, -- 1181
					tag = "mobile-feed-settings", -- 1181
					x = left + usableWidth - 52, -- 1181
					y = bottom + usableHeight - 56, -- 1181
					width = 36, -- 1181
					height = 36, -- 1181
					anchorX = 0, -- 1181
					anchorY = 0, -- 1181
					touchEnabled = not preparing and not transitioning, -- 1181
					swallowTouches = true, -- 1181
					onTapped = function() -- 1181
						cancelGuide() -- 1194
						if settingsOpen then -- 1194
							closeSettings() -- 1195
						else -- 1195
							settingsOpen = true -- 1197
							render() -- 1198
						end -- 1198
					end -- 1193
				}, -- 1193
				React.createElement( -- 1193
					"node", -- 1193
					{ -- 1193
						ref = gearRef, -- 1193
						x = 18, -- 1193
						y = 18, -- 1193
						onMount = function(node) -- 1193
							if settingsOpen and not App.reducedMotion then -- 1193
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1207
							end -- 1207
						end -- 1206
					}, -- 1206
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1206
				) -- 1206
			) -- 1206
		) -- 1206
		local ____settingsOpen_73 -- 1213
		if settingsOpen then -- 1213
			____settingsOpen_73 = React.createElement( -- 1213
				"node", -- 1213
				{ -- 1213
					ref = menuRef, -- 1213
					tag = "mobile-feed-settings-menu", -- 1213
					x = left + usableWidth - 20, -- 1213
					y = bottom + usableHeight - 64, -- 1213
					width = 174, -- 1213
					height = settingsHeight, -- 1213
					anchorX = 1, -- 1213
					anchorY = 1, -- 1213
					onMount = function(node) return node:perform(Spawn( -- 1213
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1226
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1227
					)) end -- 1227
				}, -- 1227
				React.createElement(RoundedSurface, { -- 1227
					width = 174, -- 1227
					height = settingsHeight, -- 1227
					radius = 12, -- 1227
					fillColor = goTheme.panel, -- 1227
					borderWidth = 0.7, -- 1227
					borderColor = goTheme.border, -- 1227
					shadow = true -- 1227
				}), -- 1227
				__TS__ArrayMap( -- 1241
					settingsActions, -- 1241
					function(____, action, i) return React.createElement( -- 1241
						"node", -- 1241
						{ -- 1241
							tag = action.tag, -- 1241
							x = 6, -- 1241
							y = settingsHeight - 48 * (i + 1), -- 1241
							width = 162, -- 1241
							height = 42, -- 1241
							anchorX = 0, -- 1241
							anchorY = 0, -- 1241
							touchEnabled = true, -- 1241
							swallowTouches = true, -- 1241
							onMount = pressFeedback, -- 1241
							onTapped = function() -- 1241
								settingsOpen = false -- 1246
								render() -- 1247
								action.run() -- 1248
							end -- 1245
						}, -- 1245
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1245
						React.createElement("label", { -- 1245
							x = 38, -- 1245
							y = 21, -- 1245
							anchorX = 0, -- 1245
							fontName = fontName, -- 1245
							fontSize = 13, -- 1245
							text = action.text, -- 1245
							color3 = goTheme.text, -- 1245
							alignment = "Left" -- 1245
						}) -- 1245
					) end -- 1245
				) -- 1245
			) -- 1245
		else -- 1245
			____settingsOpen_73 = nil -- 1256
		end -- 1256
		__TS__SparseArrayPush(____array_74, ____settingsOpen_73) -- 1256
		__TS__SparseArrayPush( -- 1256
			____array_94, -- 1256
			____React_createElement_75(__TS__SparseArraySpread(____array_74)) -- 1256
		) -- 1256
		local ____temp_77 -- 1259
		if managementOpen and canManage and item then -- 1259
			____temp_77 = (function() -- 1259
				local menuWidth = math.min(208, infoWidth) -- 1260
				local ____array_76 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1260
					tag = "mobile-feed-share", -- 1262
					text = zh and "分享作品" or "Share game", -- 1262
					action = function() -- 1262
						closeManagement() -- 1262
						openPackage("share") -- 1262
					end -- 1262
				}}) or ({}))) -- 1262
				__TS__SparseArrayPush( -- 1262
					____array_76, -- 1262
					table.unpack(canSync and ({{ -- 1263
						tag = "mobile-feed-sync", -- 1263
						text = zh and "同步上游" or "Sync upstream", -- 1263
						action = function() -- 1263
							managementOpen = false -- 1263
							synchronize(item, false) -- 1263
						end -- 1263
					}}) or ({})) -- 1263
				) -- 1263
				local actions = {__TS__SparseArraySpread(____array_76)} -- 1261
				local menuPadding = 12 -- 1265
				local actionGap = 8 -- 1266
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1267
				return React.createElement( -- 1268
					"node", -- 1268
					{ -- 1268
						tag = "mobile-feed-management-menu", -- 1268
						order = 1500, -- 1268
						renderOrder = 1500, -- 1268
						renderGroup = true, -- 1268
						width = width, -- 1268
						height = height, -- 1268
						anchorX = 0, -- 1268
						anchorY = 0, -- 1268
						touchEnabled = true, -- 1268
						swallowTouches = true, -- 1268
						onTapped = closeManagement -- 1268
					}, -- 1268
					React.createElement( -- 1268
						"draw-node", -- 1268
						{x = width / 2, y = height / 2}, -- 1268
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1268
					), -- 1268
					React.createElement( -- 1268
						"node", -- 1268
						{ -- 1268
							x = infoX + infoWidth - menuWidth, -- 1268
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1268
							width = menuWidth, -- 1268
							height = menuHeight, -- 1268
							anchorX = 0, -- 1268
							anchorY = 0, -- 1268
							touchEnabled = true, -- 1268
							swallowTouches = true -- 1268
						}, -- 1268
						React.createElement( -- 1268
							"draw-node", -- 1268
							{renderOrder = 1}, -- 1268
							React.createElement( -- 1268
								"polygon-shape", -- 1268
								{ -- 1268
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1268
									fillColor = colors.panelRaised, -- 1268
									borderWidth = 1, -- 1268
									borderColor = colors.border -- 1268
								} -- 1268
							) -- 1268
						), -- 1268
						__TS__ArrayMap( -- 1274
							actions, -- 1274
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1274
								key = action.tag, -- 1274
								tag = action.tag, -- 1274
								x = menuPadding, -- 1274
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1274
								width = menuWidth - menuPadding * 2, -- 1274
								text = action.text, -- 1274
								fontSize = 15, -- 1274
								onTapped = action.action -- 1274
							}) end -- 1274
						) -- 1274
					) -- 1274
				) -- 1274
			end)() -- 1259
		else -- 1259
			____temp_77 = nil -- 1279
		end -- 1279
		__TS__SparseArrayPush(____array_94, ____temp_77) -- 1279
		local ____syncConfirmation_78 -- 1280
		if syncConfirmation then -- 1280
			____syncConfirmation_78 = React.createElement( -- 1280
				"node", -- 1280
				{ -- 1280
					tag = "mobile-feed-sync-confirmation", -- 1280
					order = 2000, -- 1280
					renderOrder = 2000, -- 1280
					renderGroup = true, -- 1280
					width = width, -- 1280
					height = height, -- 1280
					anchorX = 0, -- 1280
					anchorY = 0, -- 1280
					touchEnabled = true, -- 1280
					swallowTouches = true, -- 1280
					onTapped = function() -- 1280
					end -- 1281
				}, -- 1281
				React.createElement( -- 1281
					"draw-node", -- 1281
					nil, -- 1281
					React.createElement("rect-shape", { -- 1281
						centerX = width / 2, -- 1281
						centerY = height / 2, -- 1281
						width = width, -- 1281
						height = height, -- 1281
						fillColor = 3490318859 -- 1281
					}) -- 1281
				), -- 1281
				React.createElement( -- 1281
					"node", -- 1281
					{ -- 1281
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1281
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1281
						width = math.min(440, usableWidth - 24), -- 1281
						height = math.min(310, usableHeight - 24), -- 1281
						anchorX = 0, -- 1281
						anchorY = 0 -- 1281
					}, -- 1281
					React.createElement( -- 1281
						"draw-node", -- 1281
						{renderOrder = 1}, -- 1281
						React.createElement( -- 1281
							"polygon-shape", -- 1281
							{ -- 1281
								verts = roundedRectVerts( -- 1281
									math.min(440, usableWidth - 24), -- 1285
									math.min(310, usableHeight - 24), -- 1285
									24 -- 1285
								), -- 1285
								fillColor = goTheme.panel, -- 1285
								borderWidth = 1, -- 1285
								borderColor = goTheme.border -- 1285
							} -- 1285
						) -- 1285
					), -- 1285
					React.createElement( -- 1285
						"label", -- 1285
						{ -- 1285
							x = 20, -- 1285
							y = math.min(310, usableHeight - 24) - 32, -- 1285
							anchorX = 0, -- 1285
							fontName = fontName, -- 1285
							fontSize = 20, -- 1285
							color3 = goTheme.text, -- 1285
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1285
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1285
							alignment = "Left", -- 1285
							renderOrder = 2 -- 1285
						} -- 1285
					), -- 1285
					React.createElement( -- 1285
						"label", -- 1285
						{ -- 1285
							x = 20, -- 1285
							y = math.min(310, usableHeight - 24) - 82, -- 1285
							anchorX = 0, -- 1285
							fontName = fontName, -- 1285
							fontSize = 13, -- 1285
							color3 = goTheme.muted, -- 1285
							text = conciseDescription(syncFailure, 90), -- 1285
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1285
							alignment = "Left", -- 1285
							renderOrder = 2 -- 1285
						} -- 1285
					), -- 1285
					React.createElement( -- 1285
						"label", -- 1285
						{ -- 1285
							x = 20, -- 1285
							y = math.min(310, usableHeight - 24) - 158, -- 1285
							anchorX = 0, -- 1285
							fontName = fontName, -- 1285
							fontSize = 14, -- 1285
							color3 = goTheme.danger, -- 1285
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1285
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1285
							alignment = "Left", -- 1285
							renderOrder = 2 -- 1285
						} -- 1285
					), -- 1285
					React.createElement( -- 1285
						OverlayActionButton, -- 1294
						{ -- 1294
							tag = "mobile-feed-sync-cancel", -- 1294
							x = 20, -- 1294
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1294
							text = zh and "保留本地" or "Keep local", -- 1294
							onTapped = dismissSyncConfirmation -- 1294
						} -- 1294
					), -- 1294
					React.createElement( -- 1294
						OverlayActionButton, -- 1296
						{ -- 1296
							tag = "mobile-feed-sync-force", -- 1296
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1296
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1296
							text = zh and "强制同步" or "Force sync", -- 1296
							danger = true, -- 1296
							onTapped = function() -- 1296
								if syncConfirmation then -- 1296
									synchronize(syncConfirmation, true) -- 1297
								end -- 1297
							end -- 1297
						} -- 1297
					) -- 1297
				) -- 1297
			) -- 1297
		else -- 1297
			____syncConfirmation_78 = nil -- 1299
		end -- 1299
		__TS__SparseArrayPush(____array_94, ____syncConfirmation_78) -- 1299
		local ____preparing_85 -- 1300
		if preparing then -- 1300
			local ____React_createElement_84 = React.createElement -- 1300
			local ____array_83 = __TS__SparseArrayNew( -- 1300
				"node", -- 1300
				{ -- 1300
					tag = "mobile-feed-download", -- 1300
					order = 2000, -- 1300
					width = width, -- 1300
					height = height, -- 1300
					anchorX = 0, -- 1300
					anchorY = 0, -- 1300
					touchEnabled = true, -- 1300
					swallowTouches = true -- 1300
				}, -- 1300
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1300
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1300
				React.createElement("label", { -- 1300
					x = width / 2, -- 1300
					y = height / 2 + 12, -- 1300
					fontName = fontName, -- 1300
					fontSize = 16, -- 1300
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1300
					color3 = goTheme.text -- 1300
				}) -- 1300
			) -- 1300
			local ____React_createElement_82 = React.createElement -- 1300
			local ____temp_80 = {tag = "mobile-feed-download-track"} -- 1300
			local ____React_createElement_result_81 = React.createElement(RoundedSurface, { -- 1300
				x = width / 2 - 100, -- 1300
				y = height / 2 - 24, -- 1300
				width = 200, -- 1300
				height = 5, -- 1300
				radius = 2.5, -- 1300
				fillColor = goTheme.border -- 1300
			}) -- 1300
			local ____temp_79 -- 1322
			if prepareProgress > 0 then -- 1322
				____temp_79 = React.createElement(RoundedSurface, { -- 1322
					x = width / 2 - 100, -- 1322
					y = height / 2 - 24, -- 1322
					width = 200 * prepareProgress, -- 1322
					height = 5, -- 1322
					radius = 2.5, -- 1322
					fillColor = goTheme.brand -- 1322
				}) -- 1322
			else -- 1322
				____temp_79 = nil -- 1331
			end -- 1331
			__TS__SparseArrayPush( -- 1331
				____array_83, -- 1331
				____React_createElement_82("node", ____temp_80, ____React_createElement_result_81, ____temp_79), -- 1331
				React.createElement( -- 1331
					"label", -- 1331
					{ -- 1331
						tag = "mobile-feed-download-percent", -- 1331
						x = width / 2, -- 1331
						y = height / 2 - 55, -- 1331
						fontName = fontName, -- 1331
						fontSize = 12, -- 1331
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1331
						textWidth = usableWidth - 64, -- 1331
						color3 = goTheme.muted -- 1331
					} -- 1331
				), -- 1331
				React.createElement(MobileButton, { -- 1331
					tag = "mobile-feed-download-cancel", -- 1331
					x = width / 2 - 52, -- 1331
					y = height / 2 - 116, -- 1331
					width = 104, -- 1331
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1331
					danger = true, -- 1331
					disabled = prepareCanceled, -- 1331
					onTapped = cancelPrepare -- 1331
				}) -- 1331
			) -- 1331
			____preparing_85 = ____React_createElement_84(__TS__SparseArraySpread(____array_83)) -- 1300
		else -- 1300
			____preparing_85 = nil -- 1347
		end -- 1347
		__TS__SparseArrayPush(____array_94, ____preparing_85) -- 1347
		local ____createOpen_93 -- 1348
		if createOpen then -- 1348
			____createOpen_93 = (function() -- 1349
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1350
				local sheetWidth = usableWidth -- 1351
				local contentWidth = sheetWidth - 40 -- 1352
				local actionGap = 12 -- 1353
				local actionsWidth = shortLandscape and math.min( -- 1354
					300, -- 1354
					math.floor(contentWidth * 0.42) -- 1354
				) or contentWidth -- 1354
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1355
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1356
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1357
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1358
				local ____React_createElement_92 = React.createElement -- 1358
				local ____array_91 = __TS__SparseArrayNew( -- 1358
					"node", -- 1358
					{ -- 1358
						tag = "mobile-project-create-sheet", -- 1358
						order = 10000, -- 1358
						width = width, -- 1358
						height = height, -- 1358
						anchorX = 0, -- 1358
						anchorY = 0, -- 1358
						touchEnabled = true, -- 1358
						swallowTouches = true -- 1358
					}, -- 1358
					React.createElement( -- 1358
						"node", -- 1358
						{ -- 1358
							tag = "mobile-project-create-focus-observer", -- 1358
							order = 1000, -- 1358
							width = width, -- 1358
							height = height, -- 1358
							anchorX = 0, -- 1358
							anchorY = 0, -- 1358
							touchEnabled = true, -- 1358
							swallowTouches = false, -- 1358
							swallowMouseWheel = false, -- 1358
							onTapFilter = function(touch) -- 1358
								touch.enabled = false -- 1381
								if not canEditCreate() then -- 1381
									return -- 1382
								end -- 1382
								local input = createInputRef.current -- 1383
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1384
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1385
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1386
								if not inside then -- 1386
									blurCreateInput() -- 1387
								end -- 1387
							end -- 1380
						} -- 1380
					), -- 1380
					React.createElement( -- 1380
						"draw-node", -- 1380
						{ -- 1380
							tag = "mobile-project-create-backdrop", -- 1380
							order = 0, -- 1380
							renderOrder = 0, -- 1380
							x = width / 2, -- 1380
							y = bottom + sheetHeight + (height - bottom - sheetHeight) / 2 -- 1380
						}, -- 1380
						React.createElement("rect-shape", {width = width, height = height - bottom - sheetHeight, fillColor = 2348810240}) -- 1380
					) -- 1380
				) -- 1380
				local ____React_createElement_90 = React.createElement -- 1380
				local ____array_89 = __TS__SparseArrayNew( -- 1380
					"node", -- 1380
					{ -- 1380
						ref = createPanelRef, -- 1380
						order = 10, -- 1380
						renderOrder = 10, -- 1380
						x = left, -- 1380
						y = bottom, -- 1380
						width = sheetWidth, -- 1380
						height = sheetHeight, -- 1380
						anchorX = 0, -- 1380
						anchorY = 0, -- 1380
						touchEnabled = true, -- 1380
						swallowTouches = true -- 1380
					}, -- 1380
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1380
					React.createElement("label", { -- 1380
						x = 20, -- 1380
						y = sheetHeight - 24, -- 1380
						anchorX = 0, -- 1380
						anchorY = 1, -- 1380
						fontName = fontName, -- 1380
						fontSize = 22, -- 1380
						text = zh and "新建项目" or "New project", -- 1380
						color3 = goTheme.text, -- 1380
						alignment = "Left" -- 1380
					}), -- 1380
					__TS__ArrayMap( -- 1424
						{"typescript", "lua"}, -- 1424
						function(____, language, i) return React.createElement( -- 1424
							MobileChoiceButton, -- 1425
							{ -- 1425
								tag = "mobile-project-create-language-" .. language, -- 1425
								x = 20 + i * 144, -- 1425
								y = sheetHeight - 98, -- 1425
								width = language == "lua" and 84 or 132, -- 1425
								text = language == "lua" and "Lua" or "TypeScript", -- 1425
								selected = createLanguage == language, -- 1425
								renderOrder = 10, -- 1425
								onTapped = function() -- 1425
									if not canEditCreate() then -- 1425
										return -- 1434
									end -- 1434
									blurCreateInput() -- 1435
									createLanguage = language -- 1436
									render() -- 1437
								end -- 1433
							} -- 1433
						) end -- 1433
					), -- 1433
					React.createElement("label", { -- 1433
						x = 20, -- 1433
						y = sheetHeight - 110, -- 1433
						anchorX = 0, -- 1433
						anchorY = 1, -- 1433
						fontName = fontName, -- 1433
						fontSize = 14, -- 1433
						text = zh and "项目名称" or "Project name", -- 1433
						color3 = goTheme.muted, -- 1433
						alignment = "Left" -- 1433
					}) -- 1433
				) -- 1433
				local ____keptInput_88 -- 1452
				if keptInput then -- 1452
					____keptInput_88 = nil -- 1452
				else -- 1452
					____keptInput_88 = React.createElement("node", { -- 1452
						tag = "mobile-project-create-input", -- 1452
						ref = createInputRef, -- 1452
						renderOrder = 10, -- 1452
						x = 20, -- 1452
						y = sheetHeight - createInputTop - createInputHeight, -- 1452
						width = inputWidth, -- 1452
						height = createInputHeight, -- 1452
						anchorX = 0, -- 1452
						anchorY = 0, -- 1452
						onMount = createInput.mount -- 1452
					}) -- 1452
				end -- 1452
				__TS__SparseArrayPush( -- 1452
					____array_89, -- 1452
					____keptInput_88, -- 1452
					React.createElement("label", { -- 1452
						tag = "mobile-project-create-error", -- 1452
						x = 20, -- 1452
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1452
						anchorX = 0, -- 1452
						anchorY = 1, -- 1452
						fontName = fontName, -- 1452
						fontSize = 12, -- 1452
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1452
						textWidth = inputWidth, -- 1452
						alignment = "Left", -- 1452
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1452
					}), -- 1452
					React.createElement(MobileButton, { -- 1452
						tag = "mobile-project-create-cancel", -- 1452
						x = actionX, -- 1452
						y = actionY, -- 1452
						width = cancelWidth, -- 1452
						text = zh and "取消" or "Cancel", -- 1452
						renderOrder = 10, -- 1452
						onTapped = closeCreate -- 1452
					}), -- 1452
					React.createElement( -- 1452
						MobileButton, -- 1494
						{ -- 1494
							tag = "mobile-project-create-submit", -- 1494
							x = actionX + cancelWidth + actionGap, -- 1494
							y = actionY, -- 1494
							width = actionsWidth - cancelWidth - actionGap, -- 1494
							text = zh and "开始制造" or "Start creating", -- 1494
							primary = true, -- 1494
							renderOrder = 10, -- 1494
							onTapped = function() -- 1494
								if not dismissedCreateComposition then -- 1494
									submitCreate() -- 1503
								end -- 1503
								dismissedCreateComposition = false -- 1504
							end -- 1502
						} -- 1502
					) -- 1502
				) -- 1502
				__TS__SparseArrayPush( -- 1502
					____array_91, -- 1502
					____React_createElement_90(__TS__SparseArraySpread(____array_89)) -- 1502
				) -- 1502
				return ____React_createElement_92(__TS__SparseArraySpread(____array_91)) -- 1359
			end)() -- 1349
		else -- 1349
			____createOpen_93 = nil -- 1511
		end -- 1511
		__TS__SparseArrayPush(____array_94, ____createOpen_93) -- 1511
		__TS__SparseArrayPush( -- 1511
			____array_97, -- 1511
			____React_createElement_95(__TS__SparseArraySpread(____array_94)) -- 1511
		) -- 1511
		local ____projectIndexOpen_96 -- 1513
		if projectIndexOpen then -- 1513
			____projectIndexOpen_96 = React.createElement( -- 1513
				ProjectIndex, -- 1514
				{ -- 1514
					entries = entries(), -- 1514
					kind = tab, -- 1514
					current = current(), -- 1514
					x = left, -- 1514
					y = bottom, -- 1514
					width = usableWidth, -- 1514
					height = usableHeight, -- 1514
					zh = zh, -- 1514
					discoverEmptyTitle = discoverEmptyTitle, -- 1514
					refreshing = catalogSyncing, -- 1514
					refreshStatus = catalogStatus, -- 1514
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1514
					onStatusReady = function(____, update) -- 1514
						catalogStatusView = update -- 1528
					end, -- 1527
					onClose = function() -- 1527
						projectIndexOpen = false -- 1531
						render() -- 1532
					end, -- 1530
					onSelect = function(____, entry) -- 1530
						projectIndexOpen = false -- 1535
						local location = resolveFeedLocation(____local, discover, entry) -- 1536
						tab = location.tab -- 1537
						index = location.index -- 1538
						render() -- 1539
					end -- 1534
				} -- 1534
			) -- 1534
		else -- 1534
			____projectIndexOpen_96 = nil -- 1542
		end -- 1542
		__TS__SparseArrayPush(____array_97, ____projectIndexOpen_96) -- 1542
		local scene = ____toNode_99(____React_createElement_98(__TS__SparseArraySpread(____array_97))) -- 724
		if scene ~= nil then -- 724
			host:addChild(scene) -- 1545
		end -- 1545
		if keptInput and createPanelRef.current then -- 1545
			keptInput.position = Vec2( -- 1547
				20, -- 1547
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1547
			) -- 1547
			createPanelRef.current:addChild(keptInput) -- 1548
		end -- 1548
		createInput.refresh() -- 1550
		if restoreFocus and not keptInput and createOpen then -- 1550
			createInput.focus(false) -- 1551
		end -- 1551
	end -- 636
	attachGamepad( -- 1554
		host, -- 1554
		{ -- 1554
			initialTag = "mobile-feed-play", -- 1555
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1556
			onActive = function() -- 1557
				gamepadUsed = true -- 1558
				render() -- 1559
			end, -- 1557
			onBack = function() -- 1561
				if preparing then -- 1561
					cancelPrepare() -- 1562
				elseif managementOpen then -- 1562
					closeManagement() -- 1563
				elseif syncConfirmation then -- 1563
					dismissSyncConfirmation() -- 1564
				elseif projectIndexOpen then -- 1564
					projectIndexOpen = false -- 1565
					render() -- 1565
				elseif createInput.isFocused() then -- 1565
					blurCreateInput() -- 1566
				elseif createOpen then -- 1566
					closeCreate() -- 1567
				elseif settingsOpen then -- 1567
					settingsOpen = false -- 1569
					render() -- 1570
				else -- 1570
					switchMode() -- 1571
				end -- 1571
			end, -- 1561
			onActivate = function(target) -- 1573
				if target.tag == "mobile-project-create-input" then -- 1573
					target:emit("GamepadActivate") -- 1574
				else -- 1574
					if createInput.isComposing() then -- 1574
						blurCreateInput() -- 1577
						return -- 1578
					end -- 1578
					blurCreateInput() -- 1580
					dismissedCreateComposition = false -- 1581
					target:emit("Tapped") -- 1582
				end -- 1582
			end, -- 1573
			onButton = function(button) -- 1585
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1585
					return false -- 1586
				end -- 1586
				repeat -- 1586
					local ____switch232 = button -- 1586
					local ____cond232 = ____switch232 == "dpup" -- 1586
					if ____cond232 then -- 1586
						commit("previous") -- 1589
						return true -- 1590
					end -- 1590
					____cond232 = ____cond232 or ____switch232 == "dpdown" -- 1590
					if ____cond232 then -- 1590
						commit("next") -- 1592
						return true -- 1593
					end -- 1593
					____cond232 = ____cond232 or ____switch232 == "leftshoulder" -- 1593
					if ____cond232 then -- 1593
						setTab("discover") -- 1595
						return true -- 1596
					end -- 1596
					____cond232 = ____cond232 or ____switch232 == "rightshoulder" -- 1596
					if ____cond232 then -- 1596
						setTab("local") -- 1598
						return true -- 1599
					end -- 1599
					____cond232 = ____cond232 or ____switch232 == "back" -- 1599
					if ____cond232 then -- 1599
						settingsOpen = true -- 1601
						render() -- 1602
						return true -- 1603
					end -- 1603
					____cond232 = ____cond232 or ____switch232 == "x" -- 1603
					if ____cond232 then -- 1603
						commit("remix") -- 1605
						return true -- 1606
					end -- 1606
					____cond232 = ____cond232 or ____switch232 == "y" -- 1606
					if ____cond232 then -- 1606
						local ____opt_100 = findGamepadNode(host, "mobile-feed-create") -- 1606
						if ____opt_100 ~= nil then -- 1606
							____opt_100:emit("Tapped") -- 1608
						end -- 1608
						return true -- 1609
					end -- 1609
					____cond232 = ____cond232 or ____switch232 == "start" -- 1609
					if ____cond232 then -- 1609
						openProjectIndex() -- 1611
						return true -- 1612
					end -- 1612
					do -- 1612
						return false -- 1614
					end -- 1614
				until true -- 1614
			end -- 1585
		} -- 1585
	) -- 1585
	host:onAppChange(function(setting) -- 1618
		if setting == "Locale" then -- 1618
			local activeEntry = current() -- 1620
			managementOpen = false -- 1621
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1622
			____local = getLocalEntries() -- 1623
			discover = getDiscoverEntries() -- 1624
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1625
			tab = location.tab -- 1626
			index = location.index -- 1627
			render() -- 1628
		elseif setting == "Size" then -- 1628
			render(true) -- 1629
		end -- 1629
	end) -- 1618
	host:onAppEvent(function(event) -- 1631
		if event == "BackButton" then -- 1631
			if preparing then -- 1631
				cancelPrepare() -- 1633
			elseif managementOpen then -- 1633
				closeManagement() -- 1634
			elseif syncConfirmation then -- 1634
				dismissSyncConfirmation() -- 1635
			elseif settingsOpen then -- 1635
				settingsOpen = false -- 1637
				render() -- 1638
			elseif projectIndexOpen then -- 1638
				projectIndexOpen = false -- 1640
				render() -- 1641
			elseif createOpen then -- 1641
				closeCreate() -- 1642
			end -- 1642
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1642
			blurCreateInput() -- 1644
			if transitioning == "play" or transitioning == "remix" then -- 1644
				render() -- 1645
			end -- 1645
		end -- 1645
	end) -- 1631
	host:onCleanup(function() -- 1648
		if updatePanel ~= nil then -- 1648
			updatePanel:removeFromParent(true) -- 1649
		end -- 1649
		blurCreateInput() -- 1650
		active = false -- 1651
		if packagePanel ~= nil then -- 1651
			packagePanel:removeFromParent(true) -- 1652
		end -- 1652
		packagePanel = nil -- 1653
	end) -- 1648
	host:slot( -- 1655
		"RestoreFeedEntry", -- 1655
		function(entry) -- 1655
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1655
				return -- 1656
			end -- 1656
			managementOpen = false -- 1657
			returnEntry = entry -- 1658
			____local = getLocalEntries() -- 1659
			discover = getDiscoverEntries() -- 1660
			local location = resolveFeedLocation(____local, discover, entry) -- 1661
			tab = location.tab -- 1662
			index = location.index -- 1663
			render() -- 1664
		end -- 1655
	) -- 1655
	host:slot( -- 1666
		"SuspendLocalUI", -- 1666
		function() -- 1666
			if packagePanel then -- 1666
				packagePanel.visible = false -- 1667
			end -- 1667
			blurCreateInput() -- 1668
			cancelGuide() -- 1669
			transitionRevision = transitionRevision + 1 -- 1670
			transitioning = false -- 1671
		end -- 1666
	) -- 1666
	host:slot( -- 1673
		"ResumeLocalUI", -- 1673
		function() -- 1673
			if packagePanel then -- 1673
				packagePanel.visible = host.visible -- 1674
			end -- 1674
			leaving = false -- 1675
			render() -- 1676
		end -- 1673
	) -- 1673
	refreshDiscover = function(force) -- 1678
		if not syncDiscover or catalogSyncing or not isActive() then -- 1678
			return -- 1679
		end -- 1679
		catalogSyncing = true -- 1680
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1681
		discoverError = "" -- 1682
		render() -- 1683
		syncDiscover( -- 1684
			function(message) -- 1684
				if not isActive() then -- 1684
					return -- 1685
				end -- 1685
				catalogStatus = message -- 1686
				if catalogStatusView ~= nil then -- 1686
					catalogStatusView(message) -- 1687
				end -- 1687
			end, -- 1684
			function(success, message) -- 1688
				if not isActive() then -- 1688
					return -- 1689
				end -- 1689
				catalogSyncing = false -- 1690
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1691
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1692
				local previousCount = #discover -- 1693
				local refreshed = getDiscoverEntries() -- 1694
				if success or #refreshed > 0 then -- 1694
					discover = refreshed -- 1695
				end -- 1695
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1696
				if not force and not projectIndexOpen then -- 1696
					tab = resolveDiscoverRefreshTab( -- 1699
						tab, -- 1699
						userSelectedTab, -- 1699
						previousCount, -- 1699
						#discover, -- 1699
						#____local -- 1699
					) -- 1699
				end -- 1699
				if selected ~= nil then -- 1699
					local location = resolveFeedLocation(____local, discover, selected) -- 1701
					if location.tab == tab then -- 1701
						index = location.index -- 1702
					end -- 1702
				end -- 1702
				index = normalizeFeedIndex( -- 1704
					index, -- 1704
					#entries() -- 1704
				) -- 1704
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1704
					render() -- 1706
				end -- 1706
			end, -- 1688
			force -- 1707
		) -- 1707
	end -- 1678
	if syncDiscover then -- 1678
		refreshDiscover(false) -- 1709
	else -- 1709
		render() -- 1710
	end -- 1710
	return host -- 1711
end -- 106
return ____exports -- 106