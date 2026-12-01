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
local Spawn = ____Dora.Spawn -- 8
local Scale = ____Dora.Scale -- 8
local Angle = ____Dora.Angle -- 8
local AngleY = ____Dora.AngleY -- 8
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
					borderColor = props.danger and 4294935941 or colors.border -- 80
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
	local launchRef = reference() -- 153
	local slotRef = reference() -- 154
	local lastTouchTime = App.runningTime -- 155
	local guideShown = false -- 156
	local lastTapTime = -1 -- 157
	local transitionRevision = 0 -- 158
	local guidePlayed = false -- 159
	local function cancelGuide() -- 160
		lastTouchTime = App.runningTime -- 161
		guideShown = false -- 162
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 162
		if ____opt_5 ~= nil then -- 162
			____opt_5:removeFromParent(true) -- 163
		end -- 163
	end -- 160
	local indexRef = reference() -- 165
	local infoRef = reference() -- 166
	local headerRef = reference() -- 167
	local menuRef = reference() -- 168
	local swapRef = reference() -- 169
	local gearRef = reference() -- 170
	local dragStartX = 0 -- 171
	local dragStartY = 0 -- 172
	local dragSampleTime = 0 -- 173
	local dragVelocityX = 0 -- 174
	local createInputRef = reference() -- 175
	local discover = getDiscoverEntries() -- 176
	local ____local = getLocalEntries() -- 177
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 179
	tab = initialLocation.tab -- 180
	index = initialLocation.index -- 181
	host = Node() -- 183
	host.tag = "mobile-feed" -- 184
	host.scaleX = App.devicePixelRatio -- 185
	host.scaleY = App.devicePixelRatio -- 186
	host:addTo(Director.systemUI) -- 187
	local function isActive() -- 189
		return active and not leaving and host.parent ~= nil -- 189
	end -- 189
	local function closeSettings() -- 191
		if not settingsOpen then -- 191
			return -- 192
		end -- 192
		settingsOpen = false -- 193
		if gearRef.current then -- 193
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 194
		end -- 194
		local menu = menuRef.current -- 195
		if not menu or App.reducedMotion then -- 195
			render() -- 197
			return -- 198
		end -- 198
		menu:perform(Spawn( -- 200
			Opacity(0.16, menu.opacity, 0), -- 202
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 203
			Move( -- 204
				0.16, -- 204
				menu.position, -- 204
				Vec2(menu.x, menu.y + 6), -- 204
				Ease.InQuad -- 204
			) -- 204
		)) -- 204
		thread(function() -- 207
			sleep(0.16) -- 208
			if isActive() and menuRef.current == menu then -- 208
				render() -- 209
			end -- 209
		end) -- 207
	end -- 191
	local function entries() -- 212
		return tab == "discover" and discover or ____local -- 212
	end -- 212
	local function current() -- 213
		return entries()[normalizeFeedIndex( -- 213
			index, -- 213
			#entries() -- 213
		) + 1] -- 213
	end -- 213
	local rememberedEntryKey = "" -- 214
	local function rememberCurrent() -- 215
		local item = current() -- 216
		if item == nil or not options.onCurrentEntryChanged then -- 216
			return -- 217
		end -- 217
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 218
		if key == rememberedEntryKey then -- 218
			return -- 219
		end -- 219
		rememberedEntryKey = key -- 220
		rememberedEntries[item.kind] = item -- 221
		options.onCurrentEntryChanged(item) -- 222
	end -- 215
	local function canEditCreate() -- 224
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 224
	end -- 224
	local createInput = createTextInput({ -- 225
		fontSize = math.floor(16 * mobileFontScale), -- 226
		singleLine = true, -- 227
		background = colors.background, -- 228
		getText = function() return createName end, -- 229
		setText = function(text) -- 230
			createName = text -- 231
		end, -- 230
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 233
		isEnabled = canEditCreate, -- 234
		onReturn = function() -- 235
			submitCreate() -- 236
			return true -- 237
		end -- 235
	}) -- 235
	local blurCreateInput = createInput.blur -- 240
	local function closeCreate() -- 241
		blurCreateInput() -- 242
		createOpen = false -- 243
		createName = "" -- 244
		createError = "" -- 245
		render() -- 246
	end -- 241
	local function openCreate() -- 248
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 248
			return -- 249
		end -- 249
		projectIndexOpen = false -- 250
		createOpen = true -- 251
		createLanguage = "typescript" -- 252
		createName = "" -- 253
		dismissedCreateComposition = false -- 254
		createError = "" -- 255
		render() -- 256
		createInput.deferFocus() -- 257
	end -- 248
	local function openProjectIndex() -- 259
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 259
			return -- 260
		end -- 260
		if tab == "local" then -- 260
			____local = getLocalEntries() -- 261
		end -- 261
		projectIndexOpen = true -- 262
		render() -- 263
	end -- 259
	submitCreate = function() -- 265
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 265
			return -- 266
		end -- 266
		if createInput.isComposing() then -- 266
			return -- 267
		end -- 267
		local name = normalizeMobileProjectName(createName) -- 268
		if not name then -- 268
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 270
			render() -- 271
			return -- 272
		end -- 272
		local language = createLanguage -- 274
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 275
		blurCreateInput() -- 276
		createOpen = false -- 277
		createName = "" -- 278
		render() -- 279
		onRemix( -- 280
			draftEntry, -- 280
			function() return options.createProject(draftEntry.title, language) end -- 280
		) -- 280
	end -- 265
	local function openPackage(mode, path, pickOnOpen) -- 283
		if pickOnOpen == nil then -- 283
			pickOnOpen = false -- 283
		end -- 283
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 283
			return -- 295
		end -- 295
		projectIndexOpen = false -- 296
		settingsOpen = false -- 297
		render() -- 298
		packagePanel = startPackagePanel({ -- 299
			mode = mode, -- 300
			path = path, -- 301
			pickOnOpen = pickOnOpen, -- 302
			entry = current(), -- 303
			onNew = openCreate, -- 304
			onClosed = function() -- 305
				packagePanel = nil -- 306
			end, -- 305
			onImported = function(entry, play) -- 308
				if not isActive() then -- 308
					return -- 309
				end -- 309
				____local = getLocalEntries(entry.workDir) -- 310
				local imported = __TS__ArrayFind( -- 311
					____local, -- 311
					function(____, item) return item.workDir == entry.workDir end -- 311
				) or entry -- 311
				returnEntry = imported -- 312
				local location = resolveFeedLocation(____local, discover, imported) -- 313
				tab = "local" -- 314
				index = location.index -- 315
				render() -- 316
				if play then -- 316
					onPlay(imported) -- 317
				end -- 317
			end -- 308
		}) -- 308
	end -- 283
	local updateAvailable = Updater.getState().available -- 322
	local function openUpdate() -- 323
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 323
			return -- 324
		end -- 324
		updatePanel = createGoUpdaterPanel(function() -- 325
			updatePanel = nil -- 325
		end) -- 325
		updatePanel:addTo(Director.systemUI) -- 326
	end -- 323
	local receiveElapsed = 0 -- 328
	host:schedule(function(dt) -- 329
		receiveElapsed = receiveElapsed + dt -- 330
		if receiveElapsed < 0.5 then -- 330
			return false -- 331
		end -- 331
		receiveElapsed = 0 -- 332
		local available = Updater.getState().available -- 333
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 333
			updateAvailable = available -- 335
			render() -- 336
		end -- 336
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 336
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 336
				local guide = createGestureGuide(zh) -- 359
				guide.order = 500 -- 360
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 361
				host:addChild(guide) -- 362
				guideShown = true -- 363
				guidePlayed = true -- 364
			end -- 364
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 366
			if path ~= "" then -- 366
				openPackage("receive", path) -- 367
			end -- 367
		end -- 367
		return false -- 369
	end) -- 329
	local function setTab(next) -- 372
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 372
			return -- 373
		end -- 373
		userSelectedTab = true -- 374
		returnEntry = nil -- 375
		if tab == next then -- 375
			return -- 376
		end -- 376
		if createOpen then -- 376
			blurCreateInput() -- 378
			createOpen = false -- 379
			createName = "" -- 380
			createError = "" -- 381
		end -- 381
		local direction = next == "discover" and 1 or -1 -- 383
		local ____App_reducedMotion_7 -- 384
		if App.reducedMotion then -- 384
			____App_reducedMotion_7 = nil -- 384
		else -- 384
			____App_reducedMotion_7 = cardRef.current -- 384
		end -- 384
		local outgoing = ____App_reducedMotion_7 -- 384
		if outgoing ~= nil then -- 384
			outgoing:removeFromParent(false) -- 385
		end -- 385
		tab = next -- 386
		local target = rememberedEntries[next] -- 387
		local ____temp_10 -- 388
		if target == nil then -- 388
			____temp_10 = nil -- 388
		else -- 388
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 388
		end -- 388
		local location = ____temp_10 -- 388
		index = (location and location.tab) == next and location.index or 0 -- 389
		render() -- 390
		if not App.reducedMotion then -- 390
			local incoming = launchRef.current -- 392
			if incoming then -- 392
				incoming:perform(Spawn( -- 394
					Opacity(0.24, 0, 1), -- 396
					Move( -- 397
						0.43, -- 397
						Vec2(incoming.x + direction * 52, incoming.y), -- 397
						incoming.position, -- 397
						Ease.OutBack -- 397
					), -- 397
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 398
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 399
				)) -- 399
			end -- 399
			local ____opt_13 = infoRef.current -- 399
			if ____opt_13 ~= nil then -- 399
				____opt_13:perform(Spawn( -- 402
					Opacity(0.31, 0, 1), -- 402
					Move( -- 402
						0.31, -- 402
						Vec2(0, -16), -- 402
						Vec2.zero, -- 402
						Ease.OutCubic -- 402
					) -- 402
				)) -- 402
			end -- 402
			local ____opt_15 = swapRef.current -- 402
			if ____opt_15 ~= nil then -- 402
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 403
			end -- 403
			if outgoing then -- 403
				local ghost = Node() -- 405
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 406
				local disable -- 407
				disable = function(node) -- 407
					node.touchEnabled = false -- 408
					node:eachChild(function(child) -- 409
						disable(child) -- 410
						return false -- 411
					end) -- 409
				end -- 407
				disable(outgoing) -- 414
				ghost:addChild(outgoing) -- 415
				host:addChild(ghost) -- 416
				outgoing:perform(Spawn( -- 417
					Opacity(0.19, outgoing.opacity, 0), -- 417
					Move( -- 417
						0.19, -- 417
						outgoing.position, -- 417
						Vec2(-direction * 48, 0), -- 417
						Ease.OutCubic -- 417
					) -- 417
				)) -- 417
				thread(function() -- 418
					sleep(0.2) -- 419
					if ghost.parent then -- 419
						ghost:removeFromParent(true) -- 420
					end -- 420
				end) -- 418
			end -- 418
		end -- 418
	end -- 372
	local function activate(action, item) -- 425
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 425
			return -- 426
		end -- 426
		if item.webPlayUrl then -- 426
			render() -- 428
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 429
			if url then -- 429
				App:openURL(url) -- 430
			end -- 430
			return -- 431
		end -- 431
		item.launchError = nil -- 433
		local function done() -- 434
			returnEntry = item -- 435
			local ____temp_17 -- 436
			if action == "play" then -- 436
				____temp_17 = onPlay(item) -- 436
			else -- 436
				____temp_17 = onRemix(item) -- 436
			end -- 436
			return ____temp_17 -- 436
		end -- 434
		if item.kind == "local" or item.installed then -- 434
			done() -- 439
			return -- 440
		end -- 440
		preparing = true -- 442
		prepareProgress = 0 -- 443
		prepareTransferredBytes = 0 -- 444
		prepareCanceled = false -- 445
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 446
		render() -- 447
		local repairIncomplete = repairResourceId == item.id -- 448
		repairResourceId = "" -- 449
		prepare( -- 450
			item, -- 450
			repairIncomplete, -- 450
			function(progress, message, transferredBytes) -- 450
				if not isActive() then -- 450
					return -- 451
				end -- 451
				prepareProgress = math.max( -- 452
					0, -- 452
					math.min(1, progress) -- 452
				) -- 452
				if transferredBytes ~= nil then -- 452
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 453
				end -- 453
				prepareStatus = message -- 454
				render() -- 455
			end, -- 450
			function(success, ready, message, repairable) -- 456
				if not isActive() then -- 456
					return -- 457
				end -- 457
				preparing = false -- 458
				if not success or not ready then -- 458
					repairResourceId = repairable and item.id or "" -- 460
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 461
					render() -- 462
					return -- 463
				end -- 463
				item.fileName = ready.fileName -- 465
				item.workDir = ready.workDir -- 466
				item.installed = true -- 467
				prepareStatus = "" -- 468
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 468
					done() -- 469
				else -- 469
					render() -- 470
				end -- 470
			end, -- 456
			function() return prepareCanceled or not isActive() end -- 471
		) -- 471
	end -- 425
	local function cancelPrepare() -- 473
		if not preparing or prepareCanceled then -- 473
			return -- 474
		end -- 474
		prepareCanceled = true -- 475
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 476
		render() -- 477
	end -- 473
	local function closeManagement() -- 479
		managementOpen = false -- 479
		render() -- 479
	end -- 479
	local function openManagement() -- 480
		local item = current() -- 481
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 481
			return -- 483
		end -- 483
		managementOpen = not managementOpen -- 484
		render() -- 485
	end -- 480
	local function dismissSyncConfirmation() -- 487
		syncConfirmation = nil -- 487
		render() -- 487
	end -- 487
	local function synchronize(item, force) -- 488
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 488
			return -- 490
		end -- 490
		syncConfirmation = nil -- 491
		managementOpen = false -- 492
		preparing = true -- 493
		synchronizing = true -- 494
		prepareProgress = 0 -- 495
		prepareTransferredBytes = 0 -- 496
		prepareCanceled = false -- 497
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 498
		render() -- 499
		options.sync( -- 500
			item, -- 500
			force, -- 500
			function(progress, message, transferredBytes) -- 500
				if not isActive() then -- 500
					return -- 501
				end -- 501
				prepareProgress = math.max( -- 502
					0, -- 502
					math.min(1, progress) -- 502
				) -- 502
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 503
				prepareStatus = message -- 504
				render() -- 505
			end, -- 500
			function(success, ready, message, forceable) -- 506
				if not isActive() then -- 506
					return -- 507
				end -- 507
				preparing = false -- 508
				synchronizing = false -- 509
				if success and ready then -- 509
					____local = getLocalEntries(ready.workDir) -- 511
					discover = getDiscoverEntries() -- 512
					local sameEntry = __TS__ArrayFindIndex( -- 513
						____local, -- 513
						function(____, entry) return entry.fileName == item.fileName end -- 513
					) -- 513
					local sameResource = __TS__ArrayFindIndex( -- 514
						____local, -- 514
						function(____, entry) -- 514
							local ____opt_18 = entry.resource -- 514
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 514
							local ____opt_20 = item.resource -- 514
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 514
						end -- 514
					) -- 514
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 515
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 516
				else -- 516
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 518
					if not force and forceable and not prepareCanceled then -- 518
						syncFailure = prepareStatus -- 520
						syncConfirmation = item -- 521
					end -- 521
				end -- 521
				render() -- 524
			end, -- 506
			function() return prepareCanceled or not isActive() end -- 525
		) -- 525
	end -- 488
	local function commit(action) -- 528
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 528
			return -- 529
		end -- 529
		if action == "play" or action == "remix" then -- 529
			local card = cardRef.current -- 531
			if card then -- 531
				card.position = Vec2.zero -- 532
			end -- 532
		end -- 532
		repeat -- 532
			local ____switch106 = action -- 532
			local ____cond106 = ____switch106 == "previous" or ____switch106 == "next" -- 532
			if ____cond106 then -- 532
				do -- 532
					returnEntry = nil -- 537
					local target = nextFeedIndex( -- 538
						index + (action == "next" and 1 or -1), -- 538
						#entries(), -- 538
						tab -- 538
					) -- 538
					if target == index then -- 538
						local card = cardRef.current -- 540
						if card then -- 540
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 541
						end -- 541
						return -- 542
					end -- 542
					transitionRevision = transitionRevision + 1 -- 544
					local revision = transitionRevision -- 544
					local duration = App.reducedMotion and 0 or 0.32 -- 545
					local function finish() -- 546
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 546
							return -- 547
						end -- 547
						index = target -- 548
						transitioning = false -- 549
						App:vibrate(0.012) -- 550
						render() -- 551
					end -- 546
					local card = cardRef.current -- 553
					if duration > 0 and card then -- 553
						transitioning = "browse" -- 555
						card:perform(Move( -- 556
							duration, -- 556
							card.position, -- 556
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 556
							Ease.OutCubic -- 556
						)) -- 556
						thread(function() -- 557
							sleep(duration) -- 558
							finish() -- 559
						end) -- 557
					else -- 557
						finish() -- 561
					end -- 561
					return -- 562
				end -- 562
			end -- 562
			____cond106 = ____cond106 or ____switch106 == "play" -- 562
			if ____cond106 then -- 562
				do -- 562
					local item = current() -- 565
					local cartridge = launchRef.current -- 566
					local slot = slotRef.current -- 567
					if not cartridge or App.reducedMotion or item and item.webPlayUrl then -- 567
						activate("play", item) -- 569
						return -- 570
					end -- 570
					transitioning = "play" -- 572
					transitionRevision = transitionRevision + 1 -- 573
					local revision = transitionRevision -- 573
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 574
						local node = ref.current -- 575
						if node then -- 575
							node:perform(Opacity(0.16, node.opacity, 0)) -- 576
						end -- 576
					end -- 576
					local slotX = App.safeArea.left - 30 -- 578
					local seated = Vec2(slotX + 143.5 + 18, cartridge.y) -- 580
					if slot then -- 580
						slot:perform(Spawn( -- 582
							Opacity(0.24, slot.opacity, 1), -- 582
							Move( -- 582
								0.24, -- 582
								slot.position, -- 582
								Vec2(slotX, cartridge.y - 140), -- 582
								Ease.OutCubic -- 582
							) -- 582
						)) -- 582
					end -- 582
					cartridge:stopAllActions() -- 583
					cartridge:perform(Sequence( -- 584
						Spawn( -- 586
							Move( -- 587
								0.4, -- 587
								cartridge.position, -- 587
								Vec2(seated.x + 9, seated.y), -- 587
								Ease.OutCubic -- 587
							), -- 587
							Scale(0.4, cartridge.scaleX, 0.72, Ease.OutCubic), -- 588
							Angle(0.4, cartridge.angle, 8, Ease.OutCubic), -- 589
							AngleY(0.4, cartridge.angleY, 64, Ease.OutCubic) -- 590
						), -- 590
						Spawn( -- 592
							Move( -- 593
								0.16, -- 593
								Vec2(seated.x + 9, seated.y), -- 593
								seated, -- 593
								Ease.OutCubic -- 593
							), -- 593
							Angle(0.16, 8, 0, Ease.OutCubic), -- 594
							AngleY(0.16, 64, 68, Ease.OutCubic) -- 595
						) -- 595
					)) -- 595
					thread(function() -- 599
						sleep(0.74) -- 600
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 600
							return -- 601
						end -- 601
						transitioning = false -- 602
						activate("play", item) -- 603
					end) -- 599
					return -- 605
				end -- 605
			end -- 605
			____cond106 = ____cond106 or ____switch106 == "remix" -- 605
			if ____cond106 then -- 605
				activate( -- 608
					"remix", -- 608
					current() -- 608
				) -- 608
				return -- 609
			end -- 609
			do -- 609
				return -- 611
			end -- 611
		until true -- 611
	end -- 528
	local function openAgentConfig() -- 615
		settingsOpen = false -- 616
		render() -- 617
		startMobileLLMManager({ -- 618
			coveredNode = host, -- 619
			selectedId = getMobileLLMSelection(), -- 620
			onSelected = function() -- 621
			end, -- 621
			onClose = function() -- 622
				if isActive() then -- 622
					render() -- 623
				end -- 623
			end -- 622
		}) -- 622
	end -- 615
	local function switchMode() -- 627
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 627
			return -- 628
		end -- 628
		leaving = true -- 629
		options.onSwitchMode() -- 630
	end -- 627
	host:slot("SwitchUIMode", switchMode) -- 632
	render = function() -- 633
		if not isActive() then -- 633
			return -- 634
		end -- 634
		transitionRevision = transitionRevision + 1 -- 635
		transitioning = false -- 636
		catalogStatusView = nil -- 637
		cardRef = reference() -- 638
		launchRef = reference() -- 639
		slotRef = reference() -- 640
		infoRef = reference() -- 641
		indexRef = reference() -- 642
		local safeContentWidth = App.safeArea.width - 40 -- 644
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 645
			300, -- 645
			math.floor(safeContentWidth * 0.42) -- 645
		) -- 645
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 646
		local ____createOpen_27 = createOpen -- 647
		if ____createOpen_27 then -- 647
			local ____opt_25 = createInputRef.current -- 647
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 647
		end -- 647
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 647
		local restoreFocus = createInput.isFocused() -- 648
		if keptInput ~= nil then -- 648
			keptInput:removeFromParent(false) -- 649
		end -- 649
		if not keptInput then -- 649
			createInput.unmount() -- 651
			createInputRef = reference() -- 652
		end -- 652
		local createPanelRef = reference() -- 654
		host:removeAllChildren() -- 655
		host.scaleX = App.devicePixelRatio -- 656
		host.scaleY = App.devicePixelRatio -- 657
		local ____App_visualSize_30 = App.visualSize -- 658
		local width = ____App_visualSize_30.width -- 658
		local height = ____App_visualSize_30.height -- 658
		local safe = App.safeArea -- 659
		local left = safe.left -- 660
		local bottom = safe.bottom -- 661
		local usableWidth = safe.width -- 662
		local usableHeight = safe.height -- 663
		local wide = usableWidth >= 760 -- 664
		local compact = not wide and usableHeight < 700 -- 665
		local shortLandscape = wide and usableHeight < 500 -- 666
		local data = entries() -- 668
		index = normalizeFeedIndex(index, #data) -- 669
		local item = current() -- 670
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 671
		rememberCurrent() -- 674
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 675
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 676
		local infoHeight = 132 -- 677
		local bottomSpace = horizontal and 28 or math.max( -- 678
			48, -- 678
			math.min(80, usableHeight * 0.09) -- 678
		) -- 678
		local actionsY = bottom + bottomSpace -- 679
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 680
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 681
		local descriptionY = infoTop - 24 -- 682
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 683
		local coverScale = math.max( -- 684
			0.4, -- 685
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 686
		) -- 686
		local coverWidth = 236 * coverScale -- 688
		local coverHeight = 308 * coverScale -- 689
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 690
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 691
		local restCoverY = coverY + coverHeight / 2 -- 692
		local gestureHintY = bottom + 18 -- 693
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 695
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 696
		local actionHeight = 44 -- 697
		local actionFontSize = math.floor(15 * mobileFontScale) -- 698
		local actionGap = 6 -- 699
		local actionWidth = math.min( -- 700
			106, -- 700
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 700
		) -- 700
		local pages = visibleFeedPages(index, #data, tab) -- 701
		local headerRenderOrder = 1000 -- 702
		local ____array_35 = __TS__SparseArrayNew( -- 702
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 704
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 705
			{ -- 706
				tag = "mobile-feed-import", -- 706
				icon = "plus", -- 706
				text = zh and "导入作品包" or "Import package", -- 706
				run = function() return openPackage("add", nil, true) end -- 706
			}, -- 706
			table.unpack(updateAvailable and ({{tag = "mobile-engine-update", icon = "up", text = zh and "引擎更新" or "Engine update", run = openUpdate}}) or ({})) -- 707
		) -- 707
		__TS__SparseArrayPush( -- 707
			____array_35, -- 707
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 708
		) -- 708
		local settingsActions = {__TS__SparseArraySpread(____array_35)} -- 703
		local settingsHeight = 12 + #settingsActions * 48 -- 710
		local function feedInputBlocked() -- 713
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 713
		end -- 713
		local ____toNode_97 = toNode -- 716
		local ____React_createElement_96 = React.createElement -- 716
		local ____array_95 = __TS__SparseArrayNew( -- 716
			"node", -- 716
			{ -- 716
				tag = "mobile-feed-scene", -- 716
				x = -width / 2, -- 716
				y = -height / 2, -- 716
				width = width, -- 716
				height = height, -- 716
				anchorX = 0, -- 716
				anchorY = 0, -- 716
				touchEnabled = true, -- 716
				onTapBegan = function() -- 716
					if feedInputBlocked() then -- 716
						return -- 727
					end -- 727
					cancelGuide() -- 728
					drag = Vec2.zero -- 729
					dragAxis = "none" -- 730
					dragSampleTime = App.runningTime -- 731
					dragVelocityX = 0 -- 732
					local ____opt_36 = cardRef.current -- 732
					if ____opt_36 ~= nil then -- 732
						____opt_36:stopAllActions() -- 733
					end -- 733
					local ____opt_38 = launchRef.current -- 733
					if ____opt_38 ~= nil then -- 733
						____opt_38:stopAllActions() -- 734
					end -- 734
					local ____opt_40 = slotRef.current -- 734
					if ____opt_40 ~= nil then -- 734
						____opt_40:stopAllActions() -- 735
					end -- 735
					local ____opt_42 = launchRef.current -- 735
					dragStartX = (____opt_42 and ____opt_42.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 736
					local ____opt_44 = cardRef.current -- 736
					dragStartY = ____opt_44 and ____opt_44.y or 0 -- 737
					if indexRef.current then -- 737
						indexRef.current.opacity = 1 -- 738
					end -- 738
				end, -- 726
				onTapMoved = function(touch) -- 726
					if feedInputBlocked() then -- 726
						return -- 741
					end -- 741
					drag = drag:add(touch.delta) -- 742
					local elapsed = App.runningTime - dragSampleTime -- 743
					if elapsed > 0 then -- 743
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 744
					end -- 744
					dragSampleTime = App.runningTime -- 745
					if dragAxis == "none" and math.max( -- 745
						math.abs(drag.x), -- 746
						math.abs(drag.y) -- 746
					) >= 12 then -- 746
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 747
						if dragAxis == "horizontal" and infoRef.current then -- 747
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 748
						end -- 748
					end -- 748
					if not preparing and not transitioning and cardRef.current then -- 748
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 751
						if dragAxis == "horizontal" and slotRef.current then -- 751
							local distance = drag.x + dragStartX / 0.3 -- 753
							local progress = math.max( -- 754
								0, -- 754
								math.min(1, -distance / 115) -- 754
							) -- 754
							slotRef.current.opacity = math.min(1, progress * 2) -- 755
							slotRef.current.x = left - 220 + progress * 190 -- 756
							if launchRef.current then -- 756
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or distance * 0.14) -- 758
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 759
								launchRef.current.angleY = App.reducedMotion and 0 or progress * 12 -- 760
								local ____launchRef_current_47 = launchRef.current -- 761
								local ____temp_46 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 761
								launchRef.current.scaleY = ____temp_46 -- 761
								____launchRef_current_47.scaleX = ____temp_46 -- 761
								slotRef.current.y = launchRef.current.y - 140 -- 762
							end -- 762
						end -- 762
						cardRef.current.position = offset -- 765
					end -- 765
				end, -- 740
				onTapEnded = function() -- 740
					if feedInputBlocked() then -- 740
						return -- 769
					end -- 769
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 770
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 770
						lastTapTime = -1 -- 772
						commit("remix") -- 773
						return -- 774
					end -- 774
					lastTapTime = isTap and App.runningTime or -1 -- 776
					local action = resolveFeedGesture( -- 777
						dragAxis == "horizontal" and drag.x or 0, -- 778
						dragAxis == "vertical" and drag.y or 0, -- 779
						usableWidth, -- 780
						usableHeight, -- 781
						false, -- 782
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 783
					) -- 783
					drag = Vec2.zero -- 785
					dragAxis = "none" -- 786
					if indexRef.current then -- 786
						indexRef.current.opacity = 1 -- 787
					end -- 787
					if action ~= "play" then -- 787
						local duration = App.reducedMotion and 0 or 0.23 -- 789
						local slot = slotRef.current -- 790
						local launch = launchRef.current -- 791
						local info = infoRef.current -- 792
						if slot then -- 792
							slot:perform(Spawn( -- 794
								Opacity(duration, slot.opacity, 0), -- 795
								Move( -- 795
									duration, -- 795
									slot.position, -- 795
									Vec2(left - 220, slot.y), -- 795
									Ease.OutCubic -- 795
								) -- 795
							)) -- 795
						end -- 795
						if launch then -- 795
							launch:perform(Spawn( -- 798
								Move( -- 800
									duration, -- 800
									launch.position, -- 800
									Vec2(coverX + coverWidth / 2, restCoverY), -- 800
									Ease.OutCubic -- 800
								), -- 800
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 801
								Scale(duration, launch.scaleX, 1, Ease.OutCubic), -- 802
								AngleY(duration, launch.angleY, 0, Ease.OutCubic) -- 803
							)) -- 803
						end -- 803
						if info then -- 803
							info:perform(Opacity(duration, info.opacity, 1)) -- 806
						end -- 806
					end -- 806
					if action == "none" and cardRef.current then -- 806
						local card = cardRef.current -- 809
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 810
					end -- 810
					commit(action) -- 812
				end, -- 768
				onMouseWheel = function(delta) -- 768
					if feedInputBlocked() then -- 768
						return -- 815
					end -- 815
					cancelGuide() -- 816
					commit(delta.y > 0 and "previous" or "next") -- 817
				end -- 814
			}, -- 814
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 814
			React.createElement( -- 814
				"node", -- 814
				{ -- 814
					order = 1, -- 814
					tag = "mobile-feed-slot", -- 814
					ref = slotRef, -- 814
					x = left - 220, -- 814
					y = coverY + (coverHeight - 280) / 2, -- 814
					opacity = 0 -- 814
				}, -- 814
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 814
			) -- 814
		) -- 814
		local ____React_createElement_93 = React.createElement -- 814
		local ____array_92 = __TS__SparseArrayNew( -- 814
			"node", -- 814
			{visible = not projectIndexOpen, order = 2}, -- 814
			React.createElement( -- 814
				"node", -- 814
				{ -- 814
					order = 100, -- 814
					width = width, -- 814
					height = height, -- 814
					anchorX = 0, -- 814
					anchorY = 0, -- 814
					touchEnabled = true, -- 814
					swallowTouches = false, -- 814
					onTapFilter = function(touch) -- 814
						touch.enabled = false -- 834
						cancelGuide() -- 835
					end -- 833
				} -- 833
			) -- 833
		) -- 833
		local ____createOpen_66 -- 838
		if createOpen then -- 838
			____createOpen_66 = nil -- 838
		else -- 838
			local ____temp_65 -- 838
			if item ~= nil then -- 838
				local ____React_createElement_64 = React.createElement -- 838
				local ____temp_63 = { -- 838
					width = width, -- 838
					height = height, -- 838
					anchorX = 0, -- 838
					anchorY = 0, -- 838
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 838
				} -- 838
				local ____React_createElement_62 = React.createElement -- 838
				local ____temp_60 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 838
				local ____TS__ArrayMap_result_61 = __TS__ArrayMap( -- 847
					pages, -- 847
					function(____, page) -- 847
						local entry = data[page.index + 1] -- 848
						local activePage = page.offset == 0 -- 849
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 850
						local authorRef = reference() -- 851
						local ____React_createElement_58 = React.createElement -- 851
						local ____temp_56 = {y = -page.offset * usableHeight} -- 851
						local ____React_createElement_result_57 = React.createElement( -- 851
							"node", -- 851
							{ -- 851
								tag = activePage and "mobile-feed-cartridge" or nil, -- 851
								ref = activePage and launchRef or nil, -- 851
								x = coverX + coverWidth / 2, -- 851
								y = coverY + coverHeight / 2, -- 851
								width = coverWidth, -- 851
								height = coverHeight, -- 851
								anchorX = 0.5, -- 851
								anchorY = 0.5 -- 851
							}, -- 851
							React.createElement(Cartridge, { -- 851
								entry = entry, -- 851
								x = 0, -- 851
								y = 0, -- 851
								width = coverWidth, -- 851
								height = coverHeight -- 851
							}) -- 851
						) -- 851
						local ____temp_48 -- 866
						if #data > 0 then -- 866
							____temp_48 = React.createElement( -- 866
								"node", -- 866
								{ -- 866
									tag = activePage and "mobile-feed-index" or nil, -- 866
									ref = activePage and indexRef or nil, -- 866
									x = coverX + coverWidth / 2 - 40, -- 866
									y = horizontal and coverY - 26 or infoTop + 28, -- 866
									width = 80, -- 866
									height = 24, -- 866
									anchorX = 0, -- 866
									anchorY = 0, -- 866
									touchEnabled = activePage, -- 866
									swallowTouches = true, -- 866
									onMount = pressFeedback, -- 866
									onTapped = openProjectIndex -- 866
								}, -- 866
								React.createElement( -- 866
									"label", -- 866
									{ -- 866
										x = 40, -- 866
										y = 12, -- 866
										fontName = fontName, -- 866
										fontSize = 10, -- 866
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 866
										color3 = 8093040 -- 866
									} -- 866
								) -- 866
							) -- 866
						else -- 866
							____temp_48 = nil -- 890
						end -- 890
						local ____React_createElement_55 = React.createElement -- 890
						local ____array_54 = __TS__SparseArrayNew( -- 890
							"node", -- 890
							{ref = activePage and infoRef or nil}, -- 890
							React.createElement( -- 890
								"label", -- 890
								{ -- 890
									tag = activePage and "mobile-feed-current-title" or nil, -- 890
									x = infoX, -- 890
									y = infoTop, -- 890
									anchorX = 0, -- 890
									fontName = goTheme.headingFont, -- 890
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 890
									text = conciseDescription( -- 890
										displayTitle, -- 899
										math.floor(infoWidth / 24) -- 899
									), -- 899
									textWidth = -1, -- 899
									color3 = 3159339, -- 899
									alignment = "Left" -- 899
								} -- 899
							), -- 899
							React.createElement( -- 899
								Description, -- 904
								{ -- 904
									text = entry.description or "", -- 904
									x = infoX, -- 904
									y = descriptionY, -- 904
									width = infoWidth, -- 904
									active = activePage, -- 904
									onExpand = function(expanded, extraHeight) -- 904
										if not activePage then -- 904
											return -- 911
										end -- 911
										local offset = expanded and extraHeight or 0 -- 912
										local duration = App.reducedMotion and 0 or 0.26 -- 913
										local info = infoRef.current -- 914
										local author = authorRef.current -- 915
										local count = indexRef.current -- 916
										local cart = launchRef.current -- 917
										if info then -- 917
											info:perform(Move( -- 918
												duration, -- 918
												info.position, -- 918
												Vec2(0, offset), -- 918
												Ease.OutCubic -- 918
											)) -- 918
										end -- 918
										if author then -- 918
											author:perform(Move( -- 920
												duration, -- 922
												author.position, -- 923
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 924
												Ease.OutCubic -- 925
											)) -- 925
										end -- 925
										if not horizontal then -- 925
											restCoverY = coverY + coverHeight / 2 + offset -- 929
											if cart then -- 929
												cart:perform(Move( -- 930
													duration, -- 930
													cart.position, -- 930
													Vec2(cart.x, restCoverY), -- 930
													Ease.OutCubic -- 930
												)) -- 930
											end -- 930
											if count then -- 930
												count:perform(Move( -- 931
													duration, -- 931
													count.position, -- 931
													Vec2(count.x, infoTop + 28 + offset), -- 931
													Ease.OutCubic -- 931
												)) -- 931
											end -- 931
										end -- 931
									end -- 910
								} -- 910
							) -- 910
						) -- 910
						local ____React_createElement_53 = React.createElement -- 910
						local ____temp_52 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 910
						local ____temp_49 -- 936
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 936
							____temp_49 = React.createElement( -- 936
								"node", -- 936
								nil, -- 936
								React.createElement( -- 936
									"draw-node", -- 936
									{x = 13, y = 22}, -- 936
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 936
								), -- 936
								React.createElement("label", { -- 936
									x = 13, -- 936
									y = 22, -- 936
									fontName = fontName, -- 936
									fontSize = 13, -- 936
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 936
									color3 = 16777215 -- 936
								}), -- 936
								React.createElement( -- 936
									"label", -- 936
									{ -- 936
										x = 36, -- 936
										y = 22, -- 936
										anchorX = 0, -- 936
										fontName = fontName, -- 936
										fontSize = 14, -- 936
										text = conciseDescription( -- 936
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 944
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 944
										), -- 944
										color3 = goTheme.text, -- 944
										alignment = "Left" -- 944
									} -- 944
								) -- 944
							) -- 944
						else -- 944
							____temp_49 = nil -- 947
						end -- 947
						local ____temp_50 -- 948
						if activePage and canManage then -- 948
							____temp_50 = React.createElement(MobileButton, { -- 948
								tag = "mobile-feed-manage", -- 948
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 948
								y = 0, -- 948
								width = actionWidth, -- 948
								height = actionHeight, -- 948
								fontSize = actionFontSize, -- 948
								text = zh and "管理" or "Manage", -- 948
								disabled = preparing or transitioning ~= false, -- 948
								onTapped = openManagement -- 948
							}) -- 948
						else -- 948
							____temp_50 = nil -- 952
						end -- 952
						local ____temp_51 -- 953
						if not entry.webPlayUrl or entry.sourceUrl then -- 953
							____temp_51 = React.createElement( -- 953
								MobileButton, -- 954
								{ -- 954
									tag = activePage and "mobile-feed-remix" or nil, -- 954
									x = infoWidth - 2 * actionWidth - actionGap, -- 954
									y = 0, -- 954
									width = actionWidth, -- 954
									height = actionHeight, -- 954
									fontSize = actionFontSize, -- 954
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 954
									disabled = not activePage or preparing or transitioning ~= false, -- 954
									onTapped = function() return commit("remix") end -- 954
								} -- 954
							) -- 954
						else -- 954
							____temp_51 = nil -- 965
						end -- 965
						__TS__SparseArrayPush( -- 965
							____array_54, -- 965
							____React_createElement_53( -- 965
								"node", -- 965
								____temp_52, -- 965
								____temp_49, -- 965
								____temp_50, -- 965
								____temp_51, -- 965
								React.createElement( -- 965
									MobileButton, -- 966
									{ -- 966
										tag = activePage and "mobile-feed-play" or nil, -- 966
										x = infoWidth - actionWidth, -- 966
										y = 0, -- 966
										width = actionWidth, -- 966
										height = actionHeight, -- 966
										fontSize = actionFontSize, -- 966
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 966
										primary = true, -- 966
										disabled = not activePage or preparing or transitioning ~= false, -- 966
										onTapped = function() return commit("play") end -- 966
									} -- 966
								) -- 966
							) -- 966
						) -- 966
						return ____React_createElement_58( -- 852
							"node", -- 852
							____temp_56, -- 852
							____React_createElement_result_57, -- 852
							____temp_48, -- 852
							____React_createElement_55(__TS__SparseArraySpread(____array_54)) -- 852
						) -- 852
					end -- 847
				) -- 847
				local ____temp_59 -- 983
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 983
					____temp_59 = React.createElement("label", { -- 983
						x = infoX, -- 983
						y = gestureHintY, -- 983
						anchorX = 0, -- 983
						fontName = fontName, -- 983
						fontSize = 11, -- 983
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 983
						textWidth = infoWidth, -- 983
						alignment = "Left", -- 983
						color3 = 8159855 -- 983
					}) -- 983
				else -- 983
					____temp_59 = nil -- 1002
				end -- 1002
				____temp_65 = ____React_createElement_64( -- 838
					"clip-node", -- 838
					____temp_63, -- 838
					____React_createElement_62("node", ____temp_60, ____TS__ArrayMap_result_61, ____temp_59) -- 838
				) -- 838
			else -- 838
				____temp_65 = React.createElement( -- 1005
					"node", -- 1005
					nil, -- 1005
					React.createElement("label", { -- 1005
						x = left + usableWidth / 2, -- 1005
						y = bottom + usableHeight / 2 + 20, -- 1005
						fontName = fontName, -- 1005
						fontSize = 22, -- 1005
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1005
						color3 = 3159339 -- 1005
					}), -- 1005
					React.createElement("label", { -- 1005
						x = left + usableWidth / 2, -- 1005
						y = bottom + usableHeight / 2 - 28, -- 1005
						fontName = fontName, -- 1005
						fontSize = 14, -- 1005
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1005
						textWidth = usableWidth - 48, -- 1005
						color3 = tab == "discover" and discoverError ~= "" and 16739179 or 8159855 -- 1005
					}) -- 1005
				) -- 1005
			end -- 1005
			____createOpen_66 = ____temp_65 -- 838
		end -- 838
		__TS__SparseArrayPush(____array_92, ____createOpen_66) -- 838
		local ____temp_67 -- 1026
		if not createOpen and item == nil and tab == "local" then -- 1026
			____temp_67 = React.createElement( -- 1026
				"node", -- 1026
				nil, -- 1026
				React.createElement(MobileButton, { -- 1026
					tag = "mobile-empty-new", -- 1026
					x = left + 20, -- 1026
					y = bottom + 24, -- 1026
					width = (usableWidth - 52) / 2, -- 1026
					text = zh and "新建作品" or "New game", -- 1026
					onTapped = openCreate -- 1026
				}), -- 1026
				React.createElement( -- 1026
					MobileButton, -- 1036
					{ -- 1036
						tag = "mobile-empty-import", -- 1036
						x = left + 32 + (usableWidth - 52) / 2, -- 1036
						y = bottom + 24, -- 1036
						width = (usableWidth - 52) / 2, -- 1036
						text = zh and "导入作品包" or "Import package", -- 1036
						fontSize = 15, -- 1036
						primary = true, -- 1036
						onTapped = function() return openPackage("add", nil, true) end -- 1036
					} -- 1036
				) -- 1036
			) -- 1036
		else -- 1036
			____temp_67 = nil -- 1047
		end -- 1047
		__TS__SparseArrayPush(____array_92, ____temp_67) -- 1047
		local ____temp_68 -- 1048
		if item == nil and tab == "discover" and syncDiscover then -- 1048
			____temp_68 = React.createElement( -- 1048
				MobileButton, -- 1049
				{ -- 1049
					tag = "mobile-feed-empty-index", -- 1049
					x = left + (usableWidth - 160) / 2, -- 1049
					y = bottom + 24, -- 1049
					width = 160, -- 1049
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1049
					onTapped = function() -- 1049
						if discoverError ~= "" then -- 1049
							refreshDiscover(true) -- 1055
						else -- 1055
							openProjectIndex() -- 1055
						end -- 1055
					end -- 1055
				} -- 1055
			) -- 1055
		else -- 1055
			____temp_68 = nil -- 1057
		end -- 1057
		__TS__SparseArrayPush(____array_92, ____temp_68) -- 1057
		local ____React_createElement_73 = React.createElement -- 1057
		local ____array_72 = __TS__SparseArrayNew( -- 1057
			"node", -- 1057
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1057
			React.createElement(RoundedSurface, { -- 1057
				x = 0, -- 1057
				y = bottom + usableHeight - 76, -- 1057
				width = width, -- 1057
				height = height - bottom - usableHeight + 76, -- 1057
				radius = 0, -- 1057
				fillColor = goTheme.backgroundTop -- 1057
			}) -- 1057
		) -- 1057
		local ____settingsOpen_69 -- 1067
		if settingsOpen then -- 1067
			____settingsOpen_69 = React.createElement("node", { -- 1067
				width = width, -- 1067
				height = height, -- 1067
				anchorX = 0, -- 1067
				anchorY = 0, -- 1067
				touchEnabled = true, -- 1067
				swallowTouches = true, -- 1067
				onTapped = closeSettings -- 1067
			}) -- 1067
		else -- 1067
			____settingsOpen_69 = nil -- 1077
		end -- 1077
		__TS__SparseArrayPush( -- 1077
			____array_72, -- 1077
			____settingsOpen_69, -- 1077
			React.createElement( -- 1077
				"node", -- 1077
				{ -- 1077
					tag = "mobile-feed-scene-toggle", -- 1077
					x = left + 20, -- 1077
					y = bottom + usableHeight - 58, -- 1077
					width = 140, -- 1077
					height = 40, -- 1077
					anchorX = 0, -- 1077
					anchorY = 0, -- 1077
					touchEnabled = not preparing and not transitioning, -- 1077
					swallowTouches = true, -- 1077
					onMount = pressFeedback, -- 1077
					onTapped = function() -- 1077
						____local = getLocalEntries() -- 1090
						setTab(tab == "local" and "discover" or "local") -- 1091
					end -- 1089
				}, -- 1089
				React.createElement( -- 1089
					"node", -- 1089
					{ref = swapRef, x = 8, y = 20}, -- 1089
					React.createElement(GoIcon, { -- 1089
						name = "swap", -- 1089
						x = -8, -- 1089
						y = -8, -- 1089
						size = 16, -- 1089
						color = 4290155559 -- 1089
					}) -- 1089
				), -- 1089
				React.createElement("label", { -- 1089
					x = 27, -- 1089
					y = 20, -- 1089
					anchorX = 0, -- 1089
					fontName = goTheme.headingFont, -- 1089
					fontSize = 17, -- 1089
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1089
					color3 = 3159339, -- 1089
					alignment = "Left" -- 1089
				}), -- 1089
				React.createElement("label", { -- 1089
					x = zh and 76 or 104, -- 1089
					y = 20, -- 1089
					anchorX = 0, -- 1089
					fontName = fontName, -- 1089
					fontSize = 11, -- 1089
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1089
					color3 = 9147006, -- 1089
					alignment = "Left" -- 1089
				}) -- 1089
			) -- 1089
		) -- 1089
		local ____options_createProject_70 -- 1118
		if options.createProject then -- 1118
			____options_createProject_70 = React.createElement(MobileNewButton, { -- 1118
				tag = "mobile-feed-create", -- 1118
				x = left + usableWidth - 140, -- 1118
				y = bottom + usableHeight - 54, -- 1118
				text = zh and "制造" or "Create", -- 1118
				onTapped = openCreate -- 1118
			}) -- 1118
		else -- 1118
			____options_createProject_70 = nil -- 1126
		end -- 1126
		__TS__SparseArrayPush( -- 1126
			____array_72, -- 1126
			____options_createProject_70, -- 1126
			React.createElement( -- 1126
				"node", -- 1126
				{ -- 1126
					onMount = pressFeedback, -- 1126
					tag = "mobile-feed-settings", -- 1126
					x = left + usableWidth - 52, -- 1126
					y = bottom + usableHeight - 56, -- 1126
					width = 36, -- 1126
					height = 36, -- 1126
					anchorX = 0, -- 1126
					anchorY = 0, -- 1126
					touchEnabled = not preparing and not transitioning, -- 1126
					swallowTouches = true, -- 1126
					onTapped = function() -- 1126
						cancelGuide() -- 1139
						if settingsOpen then -- 1139
							closeSettings() -- 1140
						else -- 1140
							settingsOpen = true -- 1142
							render() -- 1143
						end -- 1143
					end -- 1138
				}, -- 1138
				React.createElement( -- 1138
					"node", -- 1138
					{ -- 1138
						ref = gearRef, -- 1138
						x = 18, -- 1138
						y = 18, -- 1138
						onMount = function(node) -- 1138
							if settingsOpen and not App.reducedMotion then -- 1138
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1152
							end -- 1152
						end -- 1151
					}, -- 1151
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1151
				) -- 1151
			) -- 1151
		) -- 1151
		local ____settingsOpen_71 -- 1158
		if settingsOpen then -- 1158
			____settingsOpen_71 = React.createElement( -- 1158
				"node", -- 1158
				{ -- 1158
					ref = menuRef, -- 1158
					tag = "mobile-feed-settings-menu", -- 1158
					x = left + usableWidth - 20, -- 1158
					y = bottom + usableHeight - 64, -- 1158
					width = 174, -- 1158
					height = settingsHeight, -- 1158
					anchorX = 1, -- 1158
					anchorY = 1, -- 1158
					onMount = function(node) return node:perform(Spawn( -- 1158
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1171
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1172
					)) end -- 1172
				}, -- 1172
				React.createElement(RoundedSurface, { -- 1172
					width = 174, -- 1172
					height = settingsHeight, -- 1172
					radius = 12, -- 1172
					fillColor = 4294769912, -- 1172
					borderWidth = 0.7, -- 1172
					borderColor = 4292006855, -- 1172
					shadow = true -- 1172
				}), -- 1172
				__TS__ArrayMap( -- 1186
					settingsActions, -- 1186
					function(____, action, i) return React.createElement( -- 1186
						"node", -- 1186
						{ -- 1186
							tag = action.tag, -- 1186
							x = 6, -- 1186
							y = settingsHeight - 48 * (i + 1), -- 1186
							width = 162, -- 1186
							height = 42, -- 1186
							anchorX = 0, -- 1186
							anchorY = 0, -- 1186
							touchEnabled = true, -- 1186
							swallowTouches = true, -- 1186
							onMount = pressFeedback, -- 1186
							onTapped = function() -- 1186
								settingsOpen = false -- 1191
								render() -- 1192
								action.run() -- 1193
							end -- 1190
						}, -- 1190
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1190
						React.createElement("label", { -- 1190
							x = 38, -- 1190
							y = 21, -- 1190
							anchorX = 0, -- 1190
							fontName = fontName, -- 1190
							fontSize = 13, -- 1190
							text = action.text, -- 1190
							color3 = 3159339, -- 1190
							alignment = "Left" -- 1190
						}) -- 1190
					) end -- 1190
				) -- 1190
			) -- 1190
		else -- 1190
			____settingsOpen_71 = nil -- 1201
		end -- 1201
		__TS__SparseArrayPush(____array_72, ____settingsOpen_71) -- 1201
		__TS__SparseArrayPush( -- 1201
			____array_92, -- 1201
			____React_createElement_73(__TS__SparseArraySpread(____array_72)) -- 1201
		) -- 1201
		local ____temp_75 -- 1204
		if managementOpen and canManage and item then -- 1204
			____temp_75 = (function() -- 1204
				local menuWidth = math.min(208, infoWidth) -- 1205
				local ____array_74 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1205
					tag = "mobile-feed-share", -- 1207
					text = zh and "分享作品" or "Share game", -- 1207
					action = function() -- 1207
						closeManagement() -- 1207
						openPackage("share") -- 1207
					end -- 1207
				}}) or ({}))) -- 1207
				__TS__SparseArrayPush( -- 1207
					____array_74, -- 1207
					table.unpack(canSync and ({{ -- 1208
						tag = "mobile-feed-sync", -- 1208
						text = zh and "同步上游" or "Sync upstream", -- 1208
						action = function() -- 1208
							managementOpen = false -- 1208
							synchronize(item, false) -- 1208
						end -- 1208
					}}) or ({})) -- 1208
				) -- 1208
				local actions = {__TS__SparseArraySpread(____array_74)} -- 1206
				local menuPadding = 12 -- 1210
				local actionGap = 8 -- 1211
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1212
				return React.createElement( -- 1213
					"node", -- 1213
					{ -- 1213
						tag = "mobile-feed-management-menu", -- 1213
						order = 1500, -- 1213
						renderOrder = 1500, -- 1213
						renderGroup = true, -- 1213
						width = width, -- 1213
						height = height, -- 1213
						anchorX = 0, -- 1213
						anchorY = 0, -- 1213
						touchEnabled = true, -- 1213
						swallowTouches = true, -- 1213
						onTapped = closeManagement -- 1213
					}, -- 1213
					React.createElement( -- 1213
						"draw-node", -- 1213
						{x = width / 2, y = height / 2}, -- 1213
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1213
					), -- 1213
					React.createElement( -- 1213
						"node", -- 1213
						{ -- 1213
							x = infoX + infoWidth - menuWidth, -- 1213
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1213
							width = menuWidth, -- 1213
							height = menuHeight, -- 1213
							anchorX = 0, -- 1213
							anchorY = 0, -- 1213
							touchEnabled = true, -- 1213
							swallowTouches = true -- 1213
						}, -- 1213
						React.createElement( -- 1213
							"draw-node", -- 1213
							{renderOrder = 1}, -- 1213
							React.createElement( -- 1213
								"polygon-shape", -- 1213
								{ -- 1213
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1213
									fillColor = colors.panelRaised, -- 1213
									borderWidth = 1, -- 1213
									borderColor = colors.border -- 1213
								} -- 1213
							) -- 1213
						), -- 1213
						__TS__ArrayMap( -- 1219
							actions, -- 1219
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1219
								key = action.tag, -- 1219
								tag = action.tag, -- 1219
								x = menuPadding, -- 1219
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1219
								width = menuWidth - menuPadding * 2, -- 1219
								text = action.text, -- 1219
								fontSize = 15, -- 1219
								onTapped = action.action -- 1219
							}) end -- 1219
						) -- 1219
					) -- 1219
				) -- 1219
			end)() -- 1204
		else -- 1204
			____temp_75 = nil -- 1224
		end -- 1224
		__TS__SparseArrayPush(____array_92, ____temp_75) -- 1224
		local ____syncConfirmation_76 -- 1225
		if syncConfirmation then -- 1225
			____syncConfirmation_76 = React.createElement( -- 1225
				"node", -- 1225
				{ -- 1225
					tag = "mobile-feed-sync-confirmation", -- 1225
					order = 2000, -- 1225
					renderOrder = 2000, -- 1225
					renderGroup = true, -- 1225
					width = width, -- 1225
					height = height, -- 1225
					anchorX = 0, -- 1225
					anchorY = 0, -- 1225
					touchEnabled = true, -- 1225
					swallowTouches = true, -- 1225
					onTapped = function() -- 1225
					end -- 1226
				}, -- 1226
				React.createElement( -- 1226
					"draw-node", -- 1226
					nil, -- 1226
					React.createElement("rect-shape", { -- 1226
						centerX = width / 2, -- 1226
						centerY = height / 2, -- 1226
						width = width, -- 1226
						height = height, -- 1226
						fillColor = 3490318859 -- 1226
					}) -- 1226
				), -- 1226
				React.createElement( -- 1226
					"node", -- 1226
					{ -- 1226
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1226
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1226
						width = math.min(440, usableWidth - 24), -- 1226
						height = math.min(310, usableHeight - 24), -- 1226
						anchorX = 0, -- 1226
						anchorY = 0 -- 1226
					}, -- 1226
					React.createElement( -- 1226
						"draw-node", -- 1226
						{renderOrder = 1}, -- 1226
						React.createElement( -- 1226
							"polygon-shape", -- 1226
							{ -- 1226
								verts = roundedRectVerts( -- 1226
									math.min(440, usableWidth - 24), -- 1230
									math.min(310, usableHeight - 24), -- 1230
									24 -- 1230
								), -- 1230
								fillColor = goTheme.panel, -- 1230
								borderWidth = 1, -- 1230
								borderColor = goTheme.border -- 1230
							} -- 1230
						) -- 1230
					), -- 1230
					React.createElement( -- 1230
						"label", -- 1230
						{ -- 1230
							x = 20, -- 1230
							y = math.min(310, usableHeight - 24) - 32, -- 1230
							anchorX = 0, -- 1230
							fontName = fontName, -- 1230
							fontSize = 20, -- 1230
							color3 = goTheme.text, -- 1230
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1230
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1230
							alignment = "Left", -- 1230
							renderOrder = 2 -- 1230
						} -- 1230
					), -- 1230
					React.createElement( -- 1230
						"label", -- 1230
						{ -- 1230
							x = 20, -- 1230
							y = math.min(310, usableHeight - 24) - 82, -- 1230
							anchorX = 0, -- 1230
							fontName = fontName, -- 1230
							fontSize = 13, -- 1230
							color3 = goTheme.muted, -- 1230
							text = conciseDescription(syncFailure, 90), -- 1230
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1230
							alignment = "Left", -- 1230
							renderOrder = 2 -- 1230
						} -- 1230
					), -- 1230
					React.createElement( -- 1230
						"label", -- 1230
						{ -- 1230
							x = 20, -- 1230
							y = math.min(310, usableHeight - 24) - 158, -- 1230
							anchorX = 0, -- 1230
							fontName = fontName, -- 1230
							fontSize = 14, -- 1230
							color3 = goTheme.danger, -- 1230
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1230
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1230
							alignment = "Left", -- 1230
							renderOrder = 2 -- 1230
						} -- 1230
					), -- 1230
					React.createElement( -- 1230
						OverlayActionButton, -- 1239
						{ -- 1239
							tag = "mobile-feed-sync-cancel", -- 1239
							x = 20, -- 1239
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1239
							text = zh and "保留本地" or "Keep local", -- 1239
							onTapped = dismissSyncConfirmation -- 1239
						} -- 1239
					), -- 1239
					React.createElement( -- 1239
						OverlayActionButton, -- 1241
						{ -- 1241
							tag = "mobile-feed-sync-force", -- 1241
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1241
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1241
							text = zh and "强制同步" or "Force sync", -- 1241
							danger = true, -- 1241
							onTapped = function() -- 1241
								if syncConfirmation then -- 1241
									synchronize(syncConfirmation, true) -- 1242
								end -- 1242
							end -- 1242
						} -- 1242
					) -- 1242
				) -- 1242
			) -- 1242
		else -- 1242
			____syncConfirmation_76 = nil -- 1244
		end -- 1244
		__TS__SparseArrayPush(____array_92, ____syncConfirmation_76) -- 1244
		local ____preparing_83 -- 1245
		if preparing then -- 1245
			local ____React_createElement_82 = React.createElement -- 1245
			local ____array_81 = __TS__SparseArrayNew( -- 1245
				"node", -- 1245
				{ -- 1245
					tag = "mobile-feed-download", -- 1245
					order = 2000, -- 1245
					width = width, -- 1245
					height = height, -- 1245
					anchorX = 0, -- 1245
					anchorY = 0, -- 1245
					touchEnabled = true, -- 1245
					swallowTouches = true -- 1245
				}, -- 1245
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1245
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1245
				React.createElement("label", { -- 1245
					x = width / 2, -- 1245
					y = height / 2 + 12, -- 1245
					fontName = fontName, -- 1245
					fontSize = 16, -- 1245
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1245
					color3 = 3159339 -- 1245
				}) -- 1245
			) -- 1245
			local ____React_createElement_80 = React.createElement -- 1245
			local ____temp_78 = {tag = "mobile-feed-download-track"} -- 1245
			local ____React_createElement_result_79 = React.createElement(RoundedSurface, { -- 1245
				x = width / 2 - 100, -- 1245
				y = height / 2 - 24, -- 1245
				width = 200, -- 1245
				height = 5, -- 1245
				radius = 2.5, -- 1245
				fillColor = goTheme.border -- 1245
			}) -- 1245
			local ____temp_77 -- 1267
			if prepareProgress > 0 then -- 1267
				____temp_77 = React.createElement(RoundedSurface, { -- 1267
					x = width / 2 - 100, -- 1267
					y = height / 2 - 24, -- 1267
					width = 200 * prepareProgress, -- 1267
					height = 5, -- 1267
					radius = 2.5, -- 1267
					fillColor = goTheme.brand -- 1267
				}) -- 1267
			else -- 1267
				____temp_77 = nil -- 1276
			end -- 1276
			__TS__SparseArrayPush( -- 1276
				____array_81, -- 1276
				____React_createElement_80("node", ____temp_78, ____React_createElement_result_79, ____temp_77), -- 1276
				React.createElement( -- 1276
					"label", -- 1276
					{ -- 1276
						tag = "mobile-feed-download-percent", -- 1276
						x = width / 2, -- 1276
						y = height / 2 - 55, -- 1276
						fontName = fontName, -- 1276
						fontSize = 12, -- 1276
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1276
						textWidth = usableWidth - 64, -- 1276
						color3 = 8159855 -- 1276
					} -- 1276
				), -- 1276
				React.createElement(MobileButton, { -- 1276
					tag = "mobile-feed-download-cancel", -- 1276
					x = width / 2 - 52, -- 1276
					y = height / 2 - 116, -- 1276
					width = 104, -- 1276
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1276
					danger = true, -- 1276
					disabled = prepareCanceled, -- 1276
					onTapped = cancelPrepare -- 1276
				}) -- 1276
			) -- 1276
			____preparing_83 = ____React_createElement_82(__TS__SparseArraySpread(____array_81)) -- 1245
		else -- 1245
			____preparing_83 = nil -- 1292
		end -- 1292
		__TS__SparseArrayPush(____array_92, ____preparing_83) -- 1292
		local ____createOpen_91 -- 1293
		if createOpen then -- 1293
			____createOpen_91 = (function() -- 1294
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1295
				local sheetWidth = usableWidth -- 1296
				local contentWidth = sheetWidth - 40 -- 1297
				local actionGap = 12 -- 1298
				local actionsWidth = shortLandscape and math.min( -- 1299
					300, -- 1299
					math.floor(contentWidth * 0.42) -- 1299
				) or contentWidth -- 1299
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1300
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1301
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1302
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1303
				local ____React_createElement_90 = React.createElement -- 1303
				local ____array_89 = __TS__SparseArrayNew( -- 1303
					"node", -- 1303
					{ -- 1303
						tag = "mobile-project-create-sheet", -- 1303
						order = 10000, -- 1303
						width = width, -- 1303
						height = height, -- 1303
						anchorX = 0, -- 1303
						anchorY = 0, -- 1303
						touchEnabled = true, -- 1303
						swallowTouches = true -- 1303
					}, -- 1303
					React.createElement( -- 1303
						"node", -- 1303
						{ -- 1303
							tag = "mobile-project-create-focus-observer", -- 1303
							order = 1000, -- 1303
							width = width, -- 1303
							height = height, -- 1303
							anchorX = 0, -- 1303
							anchorY = 0, -- 1303
							touchEnabled = true, -- 1303
							swallowTouches = false, -- 1303
							swallowMouseWheel = false, -- 1303
							onTapFilter = function(touch) -- 1303
								touch.enabled = false -- 1326
								if not canEditCreate() then -- 1326
									return -- 1327
								end -- 1327
								local input = createInputRef.current -- 1328
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1329
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1330
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1331
								if not inside then -- 1331
									blurCreateInput() -- 1332
								end -- 1332
							end -- 1325
						} -- 1325
					), -- 1325
					React.createElement( -- 1325
						"draw-node", -- 1325
						{ -- 1325
							tag = "mobile-project-create-backdrop", -- 1325
							order = 0, -- 1325
							renderOrder = 0, -- 1325
							x = width / 2, -- 1325
							y = bottom + sheetHeight + (height - bottom - sheetHeight) / 2 -- 1325
						}, -- 1325
						React.createElement("rect-shape", {width = width, height = height - bottom - sheetHeight, fillColor = 2348810240}) -- 1325
					) -- 1325
				) -- 1325
				local ____React_createElement_88 = React.createElement -- 1325
				local ____array_87 = __TS__SparseArrayNew( -- 1325
					"node", -- 1325
					{ -- 1325
						ref = createPanelRef, -- 1325
						order = 10, -- 1325
						renderOrder = 10, -- 1325
						x = left, -- 1325
						y = bottom, -- 1325
						width = sheetWidth, -- 1325
						height = sheetHeight, -- 1325
						anchorX = 0, -- 1325
						anchorY = 0, -- 1325
						touchEnabled = true, -- 1325
						swallowTouches = true -- 1325
					}, -- 1325
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1325
					React.createElement("label", { -- 1325
						x = 20, -- 1325
						y = sheetHeight - 24, -- 1325
						anchorX = 0, -- 1325
						anchorY = 1, -- 1325
						fontName = fontName, -- 1325
						fontSize = 22, -- 1325
						text = zh and "新建项目" or "New project", -- 1325
						color3 = 3159339, -- 1325
						alignment = "Left" -- 1325
					}), -- 1325
					__TS__ArrayMap( -- 1369
						{"typescript", "lua"}, -- 1369
						function(____, language, i) return React.createElement( -- 1369
							MobileChoiceButton, -- 1370
							{ -- 1370
								tag = "mobile-project-create-language-" .. language, -- 1370
								x = 20 + i * 144, -- 1370
								y = sheetHeight - 98, -- 1370
								width = language == "lua" and 84 or 132, -- 1370
								text = language == "lua" and "Lua" or "TypeScript", -- 1370
								selected = createLanguage == language, -- 1370
								renderOrder = 10, -- 1370
								onTapped = function() -- 1370
									if not canEditCreate() then -- 1370
										return -- 1379
									end -- 1379
									blurCreateInput() -- 1380
									createLanguage = language -- 1381
									render() -- 1382
								end -- 1378
							} -- 1378
						) end -- 1378
					), -- 1378
					React.createElement("label", { -- 1378
						x = 20, -- 1378
						y = sheetHeight - 110, -- 1378
						anchorX = 0, -- 1378
						anchorY = 1, -- 1378
						fontName = fontName, -- 1378
						fontSize = 14, -- 1378
						text = zh and "项目名称" or "Project name", -- 1378
						color3 = 8159855, -- 1378
						alignment = "Left" -- 1378
					}) -- 1378
				) -- 1378
				local ____keptInput_86 -- 1397
				if keptInput then -- 1397
					____keptInput_86 = nil -- 1397
				else -- 1397
					____keptInput_86 = React.createElement("node", { -- 1397
						tag = "mobile-project-create-input", -- 1397
						ref = createInputRef, -- 1397
						renderOrder = 10, -- 1397
						x = 20, -- 1397
						y = sheetHeight - createInputTop - createInputHeight, -- 1397
						width = inputWidth, -- 1397
						height = createInputHeight, -- 1397
						anchorX = 0, -- 1397
						anchorY = 0, -- 1397
						onMount = createInput.mount -- 1397
					}) -- 1397
				end -- 1397
				__TS__SparseArrayPush( -- 1397
					____array_87, -- 1397
					____keptInput_86, -- 1397
					React.createElement("label", { -- 1397
						tag = "mobile-project-create-error", -- 1397
						x = 20, -- 1397
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1397
						anchorX = 0, -- 1397
						anchorY = 1, -- 1397
						fontName = fontName, -- 1397
						fontSize = 12, -- 1397
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1397
						textWidth = inputWidth, -- 1397
						alignment = "Left", -- 1397
						color3 = createError ~= "" and 16739179 or 8159855 -- 1397
					}), -- 1397
					React.createElement(MobileButton, { -- 1397
						tag = "mobile-project-create-cancel", -- 1397
						x = actionX, -- 1397
						y = actionY, -- 1397
						width = cancelWidth, -- 1397
						text = zh and "取消" or "Cancel", -- 1397
						renderOrder = 10, -- 1397
						onTapped = closeCreate -- 1397
					}), -- 1397
					React.createElement( -- 1397
						MobileButton, -- 1439
						{ -- 1439
							tag = "mobile-project-create-submit", -- 1439
							x = actionX + cancelWidth + actionGap, -- 1439
							y = actionY, -- 1439
							width = actionsWidth - cancelWidth - actionGap, -- 1439
							text = zh and "开始制造" or "Start creating", -- 1439
							primary = true, -- 1439
							renderOrder = 10, -- 1439
							onTapped = function() -- 1439
								if not dismissedCreateComposition then -- 1439
									submitCreate() -- 1448
								end -- 1448
								dismissedCreateComposition = false -- 1449
							end -- 1447
						} -- 1447
					) -- 1447
				) -- 1447
				__TS__SparseArrayPush( -- 1447
					____array_89, -- 1447
					____React_createElement_88(__TS__SparseArraySpread(____array_87)) -- 1447
				) -- 1447
				return ____React_createElement_90(__TS__SparseArraySpread(____array_89)) -- 1304
			end)() -- 1294
		else -- 1294
			____createOpen_91 = nil -- 1456
		end -- 1456
		__TS__SparseArrayPush(____array_92, ____createOpen_91) -- 1456
		__TS__SparseArrayPush( -- 1456
			____array_95, -- 1456
			____React_createElement_93(__TS__SparseArraySpread(____array_92)) -- 1456
		) -- 1456
		local ____projectIndexOpen_94 -- 1458
		if projectIndexOpen then -- 1458
			____projectIndexOpen_94 = React.createElement( -- 1458
				ProjectIndex, -- 1459
				{ -- 1459
					entries = entries(), -- 1459
					kind = tab, -- 1459
					current = current(), -- 1459
					x = left, -- 1459
					y = bottom, -- 1459
					width = usableWidth, -- 1459
					height = usableHeight, -- 1459
					zh = zh, -- 1459
					discoverEmptyTitle = discoverEmptyTitle, -- 1459
					refreshing = catalogSyncing, -- 1459
					refreshStatus = catalogStatus, -- 1459
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1459
					onStatusReady = function(____, update) -- 1459
						catalogStatusView = update -- 1473
					end, -- 1472
					onClose = function() -- 1472
						projectIndexOpen = false -- 1476
						render() -- 1477
					end, -- 1475
					onSelect = function(____, entry) -- 1475
						projectIndexOpen = false -- 1480
						local location = resolveFeedLocation(____local, discover, entry) -- 1481
						tab = location.tab -- 1482
						index = location.index -- 1483
						render() -- 1484
					end -- 1479
				} -- 1479
			) -- 1479
		else -- 1479
			____projectIndexOpen_94 = nil -- 1487
		end -- 1487
		__TS__SparseArrayPush(____array_95, ____projectIndexOpen_94) -- 1487
		local scene = ____toNode_97(____React_createElement_96(__TS__SparseArraySpread(____array_95))) -- 716
		if scene ~= nil then -- 716
			host:addChild(scene) -- 1490
		end -- 1490
		if keptInput and createPanelRef.current then -- 1490
			keptInput.position = Vec2( -- 1492
				20, -- 1492
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1492
			) -- 1492
			createPanelRef.current:addChild(keptInput) -- 1493
		end -- 1493
		createInput.refresh() -- 1495
		if restoreFocus and not keptInput and createOpen then -- 1495
			createInput.focus(false) -- 1496
		end -- 1496
	end -- 633
	attachGamepad( -- 1499
		host, -- 1499
		{ -- 1499
			initialTag = "mobile-feed-play", -- 1500
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1501
			onActive = function() -- 1502
				gamepadUsed = true -- 1503
				render() -- 1504
			end, -- 1502
			onBack = function() -- 1506
				if preparing then -- 1506
					cancelPrepare() -- 1507
				elseif managementOpen then -- 1507
					closeManagement() -- 1508
				elseif syncConfirmation then -- 1508
					dismissSyncConfirmation() -- 1509
				elseif projectIndexOpen then -- 1509
					projectIndexOpen = false -- 1510
					render() -- 1510
				elseif createInput.isFocused() then -- 1510
					blurCreateInput() -- 1511
				elseif createOpen then -- 1511
					closeCreate() -- 1512
				elseif settingsOpen then -- 1512
					settingsOpen = false -- 1514
					render() -- 1515
				else -- 1515
					switchMode() -- 1516
				end -- 1516
			end, -- 1506
			onActivate = function(target) -- 1518
				if target.tag == "mobile-project-create-input" then -- 1518
					target:emit("GamepadActivate") -- 1519
				else -- 1519
					if createInput.isComposing() then -- 1519
						blurCreateInput() -- 1522
						return -- 1523
					end -- 1523
					blurCreateInput() -- 1525
					dismissedCreateComposition = false -- 1526
					target:emit("Tapped") -- 1527
				end -- 1527
			end, -- 1518
			onButton = function(button) -- 1530
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1530
					return false -- 1531
				end -- 1531
				repeat -- 1531
					local ____switch220 = button -- 1531
					local ____cond220 = ____switch220 == "dpup" -- 1531
					if ____cond220 then -- 1531
						commit("previous") -- 1534
						return true -- 1535
					end -- 1535
					____cond220 = ____cond220 or ____switch220 == "dpdown" -- 1535
					if ____cond220 then -- 1535
						commit("next") -- 1537
						return true -- 1538
					end -- 1538
					____cond220 = ____cond220 or ____switch220 == "leftshoulder" -- 1538
					if ____cond220 then -- 1538
						setTab("discover") -- 1540
						return true -- 1541
					end -- 1541
					____cond220 = ____cond220 or ____switch220 == "rightshoulder" -- 1541
					if ____cond220 then -- 1541
						setTab("local") -- 1543
						return true -- 1544
					end -- 1544
					____cond220 = ____cond220 or ____switch220 == "back" -- 1544
					if ____cond220 then -- 1544
						settingsOpen = true -- 1546
						render() -- 1547
						return true -- 1548
					end -- 1548
					____cond220 = ____cond220 or ____switch220 == "x" -- 1548
					if ____cond220 then -- 1548
						commit("remix") -- 1550
						return true -- 1551
					end -- 1551
					____cond220 = ____cond220 or ____switch220 == "y" -- 1551
					if ____cond220 then -- 1551
						local ____opt_98 = findGamepadNode(host, "mobile-feed-create") -- 1551
						if ____opt_98 ~= nil then -- 1551
							____opt_98:emit("Tapped") -- 1553
						end -- 1553
						return true -- 1554
					end -- 1554
					____cond220 = ____cond220 or ____switch220 == "start" -- 1554
					if ____cond220 then -- 1554
						openProjectIndex() -- 1556
						return true -- 1557
					end -- 1557
					do -- 1557
						return false -- 1559
					end -- 1559
				until true -- 1559
			end -- 1530
		} -- 1530
	) -- 1530
	host:onAppChange(function(setting) -- 1563
		if setting == "Locale" then -- 1563
			local activeEntry = current() -- 1565
			managementOpen = false -- 1566
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1567
			____local = getLocalEntries() -- 1568
			discover = getDiscoverEntries() -- 1569
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1570
			tab = location.tab -- 1571
			index = location.index -- 1572
			render() -- 1573
		elseif setting == "Size" then -- 1573
			render() -- 1574
		end -- 1574
	end) -- 1563
	host:onAppEvent(function(event) -- 1576
		if event == "BackButton" then -- 1576
			if preparing then -- 1576
				cancelPrepare() -- 1578
			elseif managementOpen then -- 1578
				closeManagement() -- 1579
			elseif syncConfirmation then -- 1579
				dismissSyncConfirmation() -- 1580
			elseif settingsOpen then -- 1580
				settingsOpen = false -- 1582
				render() -- 1583
			elseif projectIndexOpen then -- 1583
				projectIndexOpen = false -- 1585
				render() -- 1586
			elseif createOpen then -- 1586
				closeCreate() -- 1587
			end -- 1587
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1587
			blurCreateInput() -- 1588
		end -- 1588
	end) -- 1576
	host:onCleanup(function() -- 1590
		if updatePanel ~= nil then -- 1590
			updatePanel:removeFromParent(true) -- 1591
		end -- 1591
		blurCreateInput() -- 1592
		active = false -- 1593
		if packagePanel ~= nil then -- 1593
			packagePanel:removeFromParent(true) -- 1594
		end -- 1594
		packagePanel = nil -- 1595
	end) -- 1590
	host:slot( -- 1597
		"RestoreFeedEntry", -- 1597
		function(entry) -- 1597
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1597
				return -- 1598
			end -- 1598
			managementOpen = false -- 1599
			returnEntry = entry -- 1600
			____local = getLocalEntries() -- 1601
			discover = getDiscoverEntries() -- 1602
			local location = resolveFeedLocation(____local, discover, entry) -- 1603
			tab = location.tab -- 1604
			index = location.index -- 1605
			render() -- 1606
		end -- 1597
	) -- 1597
	host:slot( -- 1608
		"SuspendLocalUI", -- 1608
		function() -- 1608
			if packagePanel then -- 1608
				packagePanel.visible = false -- 1609
			end -- 1609
			blurCreateInput() -- 1610
			cancelGuide() -- 1611
			transitionRevision = transitionRevision + 1 -- 1612
			transitioning = false -- 1613
		end -- 1608
	) -- 1608
	host:slot( -- 1615
		"ResumeLocalUI", -- 1615
		function() -- 1615
			if packagePanel then -- 1615
				packagePanel.visible = host.visible -- 1616
			end -- 1616
			leaving = false -- 1617
			render() -- 1618
		end -- 1615
	) -- 1615
	refreshDiscover = function(force) -- 1620
		if not syncDiscover or catalogSyncing or not isActive() then -- 1620
			return -- 1621
		end -- 1621
		catalogSyncing = true -- 1622
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1623
		discoverError = "" -- 1624
		render() -- 1625
		syncDiscover( -- 1626
			function(message) -- 1626
				if not isActive() then -- 1626
					return -- 1627
				end -- 1627
				catalogStatus = message -- 1628
				if catalogStatusView ~= nil then -- 1628
					catalogStatusView(message) -- 1629
				end -- 1629
			end, -- 1626
			function(success, message) -- 1630
				if not isActive() then -- 1630
					return -- 1631
				end -- 1631
				catalogSyncing = false -- 1632
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1633
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1634
				local previousCount = #discover -- 1635
				local refreshed = getDiscoverEntries() -- 1636
				if success or #refreshed > 0 then -- 1636
					discover = refreshed -- 1637
				end -- 1637
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1638
				if not force and not projectIndexOpen then -- 1638
					tab = resolveDiscoverRefreshTab( -- 1641
						tab, -- 1641
						userSelectedTab, -- 1641
						previousCount, -- 1641
						#discover, -- 1641
						#____local -- 1641
					) -- 1641
				end -- 1641
				if selected ~= nil then -- 1641
					local location = resolveFeedLocation(____local, discover, selected) -- 1643
					if location.tab == tab then -- 1643
						index = location.index -- 1644
					end -- 1644
				end -- 1644
				index = normalizeFeedIndex( -- 1646
					index, -- 1646
					#entries() -- 1646
				) -- 1646
				if transitioning ~= "play" then -- 1646
					render() -- 1648
				end -- 1648
			end, -- 1630
			force -- 1649
		) -- 1649
	end -- 1620
	if syncDiscover then -- 1620
		refreshDiscover(false) -- 1651
	else -- 1651
		render() -- 1652
	end -- 1652
	return host -- 1653
end -- 106
return ____exports -- 106