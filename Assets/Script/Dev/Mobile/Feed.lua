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
	render = function(forResize) -- 633
		if forResize == nil then -- 633
			forResize = false -- 633
		end -- 633
		if not isActive() then -- 633
			return -- 634
		end -- 634
		if not forResize or transitioning ~= "play" then -- 634
			transitionRevision = transitionRevision + 1 -- 637
			transitioning = false -- 638
		end -- 638
		catalogStatusView = nil -- 640
		cardRef = reference() -- 641
		launchRef = reference() -- 642
		slotRef = reference() -- 643
		infoRef = reference() -- 644
		indexRef = reference() -- 645
		local safeContentWidth = App.safeArea.width - 40 -- 647
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 648
			300, -- 648
			math.floor(safeContentWidth * 0.42) -- 648
		) -- 648
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 649
		local ____createOpen_27 = createOpen -- 650
		if ____createOpen_27 then -- 650
			local ____opt_25 = createInputRef.current -- 650
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 650
		end -- 650
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 650
		local restoreFocus = createInput.isFocused() -- 651
		if keptInput ~= nil then -- 651
			keptInput:removeFromParent(false) -- 652
		end -- 652
		if not keptInput then -- 652
			createInput.unmount() -- 654
			createInputRef = reference() -- 655
		end -- 655
		local createPanelRef = reference() -- 657
		host:removeAllChildren() -- 658
		host.scaleX = App.devicePixelRatio -- 659
		host.scaleY = App.devicePixelRatio -- 660
		local ____App_visualSize_30 = App.visualSize -- 661
		local width = ____App_visualSize_30.width -- 661
		local height = ____App_visualSize_30.height -- 661
		local safe = App.safeArea -- 662
		local left = safe.left -- 663
		local bottom = safe.bottom -- 664
		local usableWidth = safe.width -- 665
		local usableHeight = safe.height -- 666
		local wide = usableWidth >= 760 -- 667
		local compact = not wide and usableHeight < 700 -- 668
		local shortLandscape = wide and usableHeight < 500 -- 669
		local data = entries() -- 671
		index = normalizeFeedIndex(index, #data) -- 672
		local item = current() -- 673
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 674
		rememberCurrent() -- 677
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 678
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 679
		local infoHeight = 132 -- 680
		local bottomSpace = horizontal and 28 or math.max( -- 681
			48, -- 681
			math.min(80, usableHeight * 0.09) -- 681
		) -- 681
		local actionsY = bottom + bottomSpace -- 682
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 683
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 684
		local descriptionY = infoTop - 24 -- 685
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 686
		local coverScale = math.max( -- 687
			0.4, -- 688
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 689
		) -- 689
		local coverWidth = 236 * coverScale -- 691
		local coverHeight = 308 * coverScale -- 692
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 693
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 694
		local restCoverY = coverY + coverHeight / 2 -- 695
		local gestureHintY = bottom + 18 -- 696
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 698
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 699
		local actionHeight = 44 -- 700
		local actionFontSize = math.floor(15 * mobileFontScale) -- 701
		local actionGap = 6 -- 702
		local actionWidth = math.min( -- 703
			106, -- 703
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 703
		) -- 703
		local pages = visibleFeedPages(index, #data, tab) -- 704
		local headerRenderOrder = 1000 -- 705
		local ____array_35 = __TS__SparseArrayNew( -- 705
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 707
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 708
			{ -- 709
				tag = "mobile-feed-import", -- 709
				icon = "plus", -- 709
				text = zh and "导入作品包" or "Import package", -- 709
				run = function() return openPackage("add", nil, true) end -- 709
			}, -- 709
			table.unpack(updateAvailable and ({{tag = "mobile-engine-update", icon = "up", text = zh and "引擎更新" or "Engine update", run = openUpdate}}) or ({})) -- 710
		) -- 710
		__TS__SparseArrayPush( -- 710
			____array_35, -- 710
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 711
		) -- 711
		local settingsActions = {__TS__SparseArraySpread(____array_35)} -- 706
		local settingsHeight = 12 + #settingsActions * 48 -- 713
		local function feedInputBlocked() -- 716
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 716
		end -- 716
		local ____toNode_97 = toNode -- 719
		local ____React_createElement_96 = React.createElement -- 719
		local ____array_95 = __TS__SparseArrayNew( -- 719
			"node", -- 719
			{ -- 719
				tag = "mobile-feed-scene", -- 719
				x = -width / 2, -- 719
				y = -height / 2, -- 719
				width = width, -- 719
				height = height, -- 719
				anchorX = 0, -- 719
				anchorY = 0, -- 719
				touchEnabled = true, -- 719
				onTapBegan = function() -- 719
					if feedInputBlocked() then -- 719
						return -- 730
					end -- 730
					cancelGuide() -- 731
					drag = Vec2.zero -- 732
					dragAxis = "none" -- 733
					dragSampleTime = App.runningTime -- 734
					dragVelocityX = 0 -- 735
					local ____opt_36 = cardRef.current -- 735
					if ____opt_36 ~= nil then -- 735
						____opt_36:stopAllActions() -- 736
					end -- 736
					local ____opt_38 = launchRef.current -- 736
					if ____opt_38 ~= nil then -- 736
						____opt_38:stopAllActions() -- 737
					end -- 737
					local ____opt_40 = slotRef.current -- 737
					if ____opt_40 ~= nil then -- 737
						____opt_40:stopAllActions() -- 738
					end -- 738
					local ____opt_42 = launchRef.current -- 738
					dragStartX = (____opt_42 and ____opt_42.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 739
					local ____opt_44 = cardRef.current -- 739
					dragStartY = ____opt_44 and ____opt_44.y or 0 -- 740
					if indexRef.current then -- 740
						indexRef.current.opacity = 1 -- 741
					end -- 741
				end, -- 729
				onTapMoved = function(touch) -- 729
					if feedInputBlocked() then -- 729
						return -- 744
					end -- 744
					drag = drag:add(touch.delta) -- 745
					local elapsed = App.runningTime - dragSampleTime -- 746
					if elapsed > 0 then -- 746
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 747
					end -- 747
					dragSampleTime = App.runningTime -- 748
					if dragAxis == "none" and math.max( -- 748
						math.abs(drag.x), -- 749
						math.abs(drag.y) -- 749
					) >= 12 then -- 749
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 750
						if dragAxis == "horizontal" and infoRef.current then -- 750
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 751
						end -- 751
					end -- 751
					if not preparing and not transitioning and cardRef.current then -- 751
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 754
						if dragAxis == "horizontal" and slotRef.current then -- 754
							local distance = drag.x + dragStartX / 0.3 -- 756
							local progress = math.max( -- 757
								0, -- 757
								math.min(1, -distance / 115) -- 757
							) -- 757
							slotRef.current.opacity = math.min(1, progress * 2) -- 758
							slotRef.current.x = left - 220 + progress * 190 -- 759
							if launchRef.current then -- 759
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or distance * 0.14) -- 761
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 762
								launchRef.current.angleY = App.reducedMotion and 0 or progress * 12 -- 763
								local ____launchRef_current_47 = launchRef.current -- 764
								local ____temp_46 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 764
								launchRef.current.scaleY = ____temp_46 -- 764
								____launchRef_current_47.scaleX = ____temp_46 -- 764
								slotRef.current.y = launchRef.current.y - 140 -- 765
							end -- 765
						end -- 765
						cardRef.current.position = offset -- 768
					end -- 768
				end, -- 743
				onTapEnded = function() -- 743
					if feedInputBlocked() then -- 743
						return -- 772
					end -- 772
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 773
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 773
						lastTapTime = -1 -- 775
						commit("remix") -- 776
						return -- 777
					end -- 777
					lastTapTime = isTap and App.runningTime or -1 -- 779
					local action = resolveFeedGesture( -- 780
						dragAxis == "horizontal" and drag.x or 0, -- 781
						dragAxis == "vertical" and drag.y or 0, -- 782
						usableWidth, -- 783
						usableHeight, -- 784
						false, -- 785
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 786
					) -- 786
					drag = Vec2.zero -- 788
					dragAxis = "none" -- 789
					if indexRef.current then -- 789
						indexRef.current.opacity = 1 -- 790
					end -- 790
					if action ~= "play" then -- 790
						local duration = App.reducedMotion and 0 or 0.23 -- 792
						local slot = slotRef.current -- 793
						local launch = launchRef.current -- 794
						local info = infoRef.current -- 795
						if slot then -- 795
							slot:perform(Spawn( -- 797
								Opacity(duration, slot.opacity, 0), -- 798
								Move( -- 798
									duration, -- 798
									slot.position, -- 798
									Vec2(left - 220, slot.y), -- 798
									Ease.OutCubic -- 798
								) -- 798
							)) -- 798
						end -- 798
						if launch then -- 798
							launch:perform(Spawn( -- 801
								Move( -- 803
									duration, -- 803
									launch.position, -- 803
									Vec2(coverX + coverWidth / 2, restCoverY), -- 803
									Ease.OutCubic -- 803
								), -- 803
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 804
								Scale(duration, launch.scaleX, 1, Ease.OutCubic), -- 805
								AngleY(duration, launch.angleY, 0, Ease.OutCubic) -- 806
							)) -- 806
						end -- 806
						if info then -- 806
							info:perform(Opacity(duration, info.opacity, 1)) -- 809
						end -- 809
					end -- 809
					if action == "none" and cardRef.current then -- 809
						local card = cardRef.current -- 812
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 813
					end -- 813
					commit(action) -- 815
				end, -- 771
				onMouseWheel = function(delta) -- 771
					if feedInputBlocked() then -- 771
						return -- 818
					end -- 818
					cancelGuide() -- 819
					commit(delta.y > 0 and "previous" or "next") -- 820
				end -- 817
			}, -- 817
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 817
			React.createElement( -- 817
				"node", -- 817
				{ -- 817
					order = 1, -- 817
					tag = "mobile-feed-slot", -- 817
					ref = slotRef, -- 817
					x = left - 220, -- 817
					y = coverY + (coverHeight - 280) / 2, -- 817
					opacity = 0 -- 817
				}, -- 817
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 817
			) -- 817
		) -- 817
		local ____React_createElement_93 = React.createElement -- 817
		local ____array_92 = __TS__SparseArrayNew( -- 817
			"node", -- 817
			{visible = not projectIndexOpen, order = 2}, -- 817
			React.createElement( -- 817
				"node", -- 817
				{ -- 817
					order = 100, -- 817
					width = width, -- 817
					height = height, -- 817
					anchorX = 0, -- 817
					anchorY = 0, -- 817
					touchEnabled = true, -- 817
					swallowTouches = false, -- 817
					onTapFilter = function(touch) -- 817
						touch.enabled = false -- 837
						cancelGuide() -- 838
					end -- 836
				} -- 836
			) -- 836
		) -- 836
		local ____createOpen_66 -- 841
		if createOpen then -- 841
			____createOpen_66 = nil -- 841
		else -- 841
			local ____temp_65 -- 841
			if item ~= nil then -- 841
				local ____React_createElement_64 = React.createElement -- 841
				local ____temp_63 = { -- 841
					width = width, -- 841
					height = height, -- 841
					anchorX = 0, -- 841
					anchorY = 0, -- 841
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 841
				} -- 841
				local ____React_createElement_62 = React.createElement -- 841
				local ____temp_60 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 841
				local ____TS__ArrayMap_result_61 = __TS__ArrayMap( -- 850
					pages, -- 850
					function(____, page) -- 850
						local entry = data[page.index + 1] -- 851
						local activePage = page.offset == 0 -- 852
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 853
						local authorRef = reference() -- 854
						local ____React_createElement_58 = React.createElement -- 854
						local ____temp_56 = {y = -page.offset * usableHeight} -- 854
						local ____React_createElement_result_57 = React.createElement( -- 854
							"node", -- 854
							{ -- 854
								tag = activePage and "mobile-feed-cartridge" or nil, -- 854
								ref = activePage and launchRef or nil, -- 854
								x = coverX + coverWidth / 2, -- 854
								y = coverY + coverHeight / 2, -- 854
								width = coverWidth, -- 854
								height = coverHeight, -- 854
								anchorX = 0.5, -- 854
								anchorY = 0.5 -- 854
							}, -- 854
							React.createElement(Cartridge, { -- 854
								entry = entry, -- 854
								x = 0, -- 854
								y = 0, -- 854
								width = coverWidth, -- 854
								height = coverHeight -- 854
							}) -- 854
						) -- 854
						local ____temp_48 -- 869
						if #data > 0 then -- 869
							____temp_48 = React.createElement( -- 869
								"node", -- 869
								{ -- 869
									tag = activePage and "mobile-feed-index" or nil, -- 869
									ref = activePage and indexRef or nil, -- 869
									x = coverX + coverWidth / 2 - 40, -- 869
									y = horizontal and coverY - 26 or infoTop + 28, -- 869
									width = 80, -- 869
									height = 24, -- 869
									anchorX = 0, -- 869
									anchorY = 0, -- 869
									touchEnabled = activePage, -- 869
									swallowTouches = true, -- 869
									onMount = pressFeedback, -- 869
									onTapped = openProjectIndex -- 869
								}, -- 869
								React.createElement( -- 869
									"label", -- 869
									{ -- 869
										x = 40, -- 869
										y = 12, -- 869
										fontName = fontName, -- 869
										fontSize = 10, -- 869
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 869
										color3 = 8093040 -- 869
									} -- 869
								) -- 869
							) -- 869
						else -- 869
							____temp_48 = nil -- 893
						end -- 893
						local ____React_createElement_55 = React.createElement -- 893
						local ____array_54 = __TS__SparseArrayNew( -- 893
							"node", -- 893
							{ref = activePage and infoRef or nil}, -- 893
							React.createElement( -- 893
								"label", -- 893
								{ -- 893
									tag = activePage and "mobile-feed-current-title" or nil, -- 893
									x = infoX, -- 893
									y = infoTop, -- 893
									anchorX = 0, -- 893
									fontName = goTheme.headingFont, -- 893
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 893
									text = conciseDescription( -- 893
										displayTitle, -- 902
										math.floor(infoWidth / 24) -- 902
									), -- 902
									textWidth = -1, -- 902
									color3 = 3159339, -- 902
									alignment = "Left" -- 902
								} -- 902
							), -- 902
							React.createElement( -- 902
								Description, -- 907
								{ -- 907
									text = entry.description or "", -- 907
									x = infoX, -- 907
									y = descriptionY, -- 907
									width = infoWidth, -- 907
									active = activePage, -- 907
									onExpand = function(expanded, extraHeight) -- 907
										if not activePage then -- 907
											return -- 914
										end -- 914
										local offset = expanded and extraHeight or 0 -- 915
										local duration = App.reducedMotion and 0 or 0.26 -- 916
										local info = infoRef.current -- 917
										local author = authorRef.current -- 918
										local count = indexRef.current -- 919
										local cart = launchRef.current -- 920
										if info then -- 920
											info:perform(Move( -- 921
												duration, -- 921
												info.position, -- 921
												Vec2(0, offset), -- 921
												Ease.OutCubic -- 921
											)) -- 921
										end -- 921
										if author then -- 921
											author:perform(Move( -- 923
												duration, -- 925
												author.position, -- 926
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 927
												Ease.OutCubic -- 928
											)) -- 928
										end -- 928
										if not horizontal then -- 928
											restCoverY = coverY + coverHeight / 2 + offset -- 932
											if cart then -- 932
												cart:perform(Move( -- 933
													duration, -- 933
													cart.position, -- 933
													Vec2(cart.x, restCoverY), -- 933
													Ease.OutCubic -- 933
												)) -- 933
											end -- 933
											if count then -- 933
												count:perform(Move( -- 934
													duration, -- 934
													count.position, -- 934
													Vec2(count.x, infoTop + 28 + offset), -- 934
													Ease.OutCubic -- 934
												)) -- 934
											end -- 934
										end -- 934
									end -- 913
								} -- 913
							) -- 913
						) -- 913
						local ____React_createElement_53 = React.createElement -- 913
						local ____temp_52 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 913
						local ____temp_49 -- 939
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 939
							____temp_49 = React.createElement( -- 939
								"node", -- 939
								nil, -- 939
								React.createElement( -- 939
									"draw-node", -- 939
									{x = 13, y = 22}, -- 939
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 939
								), -- 939
								React.createElement("label", { -- 939
									x = 13, -- 939
									y = 22, -- 939
									fontName = fontName, -- 939
									fontSize = 13, -- 939
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 939
									color3 = 16777215 -- 939
								}), -- 939
								React.createElement( -- 939
									"label", -- 939
									{ -- 939
										x = 36, -- 939
										y = 22, -- 939
										anchorX = 0, -- 939
										fontName = fontName, -- 939
										fontSize = 14, -- 939
										text = conciseDescription( -- 939
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 947
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 947
										), -- 947
										color3 = goTheme.text, -- 947
										alignment = "Left" -- 947
									} -- 947
								) -- 947
							) -- 947
						else -- 947
							____temp_49 = nil -- 950
						end -- 950
						local ____temp_50 -- 951
						if activePage and canManage then -- 951
							____temp_50 = React.createElement(MobileButton, { -- 951
								tag = "mobile-feed-manage", -- 951
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 951
								y = 0, -- 951
								width = actionWidth, -- 951
								height = actionHeight, -- 951
								fontSize = actionFontSize, -- 951
								text = zh and "管理" or "Manage", -- 951
								disabled = preparing or transitioning ~= false, -- 951
								onTapped = openManagement -- 951
							}) -- 951
						else -- 951
							____temp_50 = nil -- 955
						end -- 955
						local ____temp_51 -- 956
						if not entry.webPlayUrl or entry.sourceUrl then -- 956
							____temp_51 = React.createElement( -- 956
								MobileButton, -- 957
								{ -- 957
									tag = activePage and "mobile-feed-remix" or nil, -- 957
									x = infoWidth - 2 * actionWidth - actionGap, -- 957
									y = 0, -- 957
									width = actionWidth, -- 957
									height = actionHeight, -- 957
									fontSize = actionFontSize, -- 957
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 957
									disabled = not activePage or preparing or transitioning ~= false, -- 957
									onTapped = function() return commit("remix") end -- 957
								} -- 957
							) -- 957
						else -- 957
							____temp_51 = nil -- 968
						end -- 968
						__TS__SparseArrayPush( -- 968
							____array_54, -- 968
							____React_createElement_53( -- 968
								"node", -- 968
								____temp_52, -- 968
								____temp_49, -- 968
								____temp_50, -- 968
								____temp_51, -- 968
								React.createElement( -- 968
									MobileButton, -- 969
									{ -- 969
										tag = activePage and "mobile-feed-play" or nil, -- 969
										x = infoWidth - actionWidth, -- 969
										y = 0, -- 969
										width = actionWidth, -- 969
										height = actionHeight, -- 969
										fontSize = actionFontSize, -- 969
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 969
										primary = true, -- 969
										disabled = not activePage or preparing or transitioning ~= false, -- 969
										onTapped = function() return commit("play") end -- 969
									} -- 969
								) -- 969
							) -- 969
						) -- 969
						return ____React_createElement_58( -- 855
							"node", -- 855
							____temp_56, -- 855
							____React_createElement_result_57, -- 855
							____temp_48, -- 855
							____React_createElement_55(__TS__SparseArraySpread(____array_54)) -- 855
						) -- 855
					end -- 850
				) -- 850
				local ____temp_59 -- 986
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 986
					____temp_59 = React.createElement("label", { -- 986
						x = infoX, -- 986
						y = gestureHintY, -- 986
						anchorX = 0, -- 986
						fontName = fontName, -- 986
						fontSize = 11, -- 986
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 986
						textWidth = infoWidth, -- 986
						alignment = "Left", -- 986
						color3 = 8159855 -- 986
					}) -- 986
				else -- 986
					____temp_59 = nil -- 1005
				end -- 1005
				____temp_65 = ____React_createElement_64( -- 841
					"clip-node", -- 841
					____temp_63, -- 841
					____React_createElement_62("node", ____temp_60, ____TS__ArrayMap_result_61, ____temp_59) -- 841
				) -- 841
			else -- 841
				____temp_65 = React.createElement( -- 1008
					"node", -- 1008
					nil, -- 1008
					React.createElement("label", { -- 1008
						x = left + usableWidth / 2, -- 1008
						y = bottom + usableHeight / 2 + 20, -- 1008
						fontName = fontName, -- 1008
						fontSize = 22, -- 1008
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1008
						color3 = 3159339 -- 1008
					}), -- 1008
					React.createElement("label", { -- 1008
						x = left + usableWidth / 2, -- 1008
						y = bottom + usableHeight / 2 - 28, -- 1008
						fontName = fontName, -- 1008
						fontSize = 14, -- 1008
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1008
						textWidth = usableWidth - 48, -- 1008
						color3 = tab == "discover" and discoverError ~= "" and 16739179 or 8159855 -- 1008
					}) -- 1008
				) -- 1008
			end -- 1008
			____createOpen_66 = ____temp_65 -- 841
		end -- 841
		__TS__SparseArrayPush(____array_92, ____createOpen_66) -- 841
		local ____temp_67 -- 1029
		if not createOpen and item == nil and tab == "local" then -- 1029
			____temp_67 = React.createElement( -- 1029
				"node", -- 1029
				nil, -- 1029
				React.createElement(MobileButton, { -- 1029
					tag = "mobile-empty-new", -- 1029
					x = left + 20, -- 1029
					y = bottom + 24, -- 1029
					width = (usableWidth - 52) / 2, -- 1029
					text = zh and "新建作品" or "New game", -- 1029
					onTapped = openCreate -- 1029
				}), -- 1029
				React.createElement( -- 1029
					MobileButton, -- 1039
					{ -- 1039
						tag = "mobile-empty-import", -- 1039
						x = left + 32 + (usableWidth - 52) / 2, -- 1039
						y = bottom + 24, -- 1039
						width = (usableWidth - 52) / 2, -- 1039
						text = zh and "导入作品包" or "Import package", -- 1039
						fontSize = 15, -- 1039
						primary = true, -- 1039
						onTapped = function() return openPackage("add", nil, true) end -- 1039
					} -- 1039
				) -- 1039
			) -- 1039
		else -- 1039
			____temp_67 = nil -- 1050
		end -- 1050
		__TS__SparseArrayPush(____array_92, ____temp_67) -- 1050
		local ____temp_68 -- 1051
		if item == nil and tab == "discover" and syncDiscover then -- 1051
			____temp_68 = React.createElement( -- 1051
				MobileButton, -- 1052
				{ -- 1052
					tag = "mobile-feed-empty-index", -- 1052
					x = left + (usableWidth - 160) / 2, -- 1052
					y = bottom + 24, -- 1052
					width = 160, -- 1052
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1052
					onTapped = function() -- 1052
						if discoverError ~= "" then -- 1052
							refreshDiscover(true) -- 1058
						else -- 1058
							openProjectIndex() -- 1058
						end -- 1058
					end -- 1058
				} -- 1058
			) -- 1058
		else -- 1058
			____temp_68 = nil -- 1060
		end -- 1060
		__TS__SparseArrayPush(____array_92, ____temp_68) -- 1060
		local ____React_createElement_73 = React.createElement -- 1060
		local ____array_72 = __TS__SparseArrayNew( -- 1060
			"node", -- 1060
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1060
			React.createElement(RoundedSurface, { -- 1060
				x = 0, -- 1060
				y = bottom + usableHeight - 76, -- 1060
				width = width, -- 1060
				height = height - bottom - usableHeight + 76, -- 1060
				radius = 0, -- 1060
				fillColor = goTheme.backgroundTop -- 1060
			}) -- 1060
		) -- 1060
		local ____settingsOpen_69 -- 1070
		if settingsOpen then -- 1070
			____settingsOpen_69 = React.createElement("node", { -- 1070
				width = width, -- 1070
				height = height, -- 1070
				anchorX = 0, -- 1070
				anchorY = 0, -- 1070
				touchEnabled = true, -- 1070
				swallowTouches = true, -- 1070
				onTapped = closeSettings -- 1070
			}) -- 1070
		else -- 1070
			____settingsOpen_69 = nil -- 1080
		end -- 1080
		__TS__SparseArrayPush( -- 1080
			____array_72, -- 1080
			____settingsOpen_69, -- 1080
			React.createElement( -- 1080
				"node", -- 1080
				{ -- 1080
					tag = "mobile-feed-scene-toggle", -- 1080
					x = left + 20, -- 1080
					y = bottom + usableHeight - 58, -- 1080
					width = 140, -- 1080
					height = 40, -- 1080
					anchorX = 0, -- 1080
					anchorY = 0, -- 1080
					touchEnabled = not preparing and not transitioning, -- 1080
					swallowTouches = true, -- 1080
					onMount = pressFeedback, -- 1080
					onTapped = function() -- 1080
						____local = getLocalEntries() -- 1093
						setTab(tab == "local" and "discover" or "local") -- 1094
					end -- 1092
				}, -- 1092
				React.createElement( -- 1092
					"node", -- 1092
					{ref = swapRef, x = 8, y = 20}, -- 1092
					React.createElement(GoIcon, { -- 1092
						name = "swap", -- 1092
						x = -8, -- 1092
						y = -8, -- 1092
						size = 16, -- 1092
						color = 4290155559 -- 1092
					}) -- 1092
				), -- 1092
				React.createElement("label", { -- 1092
					x = 27, -- 1092
					y = 20, -- 1092
					anchorX = 0, -- 1092
					fontName = goTheme.headingFont, -- 1092
					fontSize = 17, -- 1092
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1092
					color3 = 3159339, -- 1092
					alignment = "Left" -- 1092
				}), -- 1092
				React.createElement("label", { -- 1092
					x = zh and 76 or 104, -- 1092
					y = 20, -- 1092
					anchorX = 0, -- 1092
					fontName = fontName, -- 1092
					fontSize = 11, -- 1092
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1092
					color3 = 9147006, -- 1092
					alignment = "Left" -- 1092
				}) -- 1092
			) -- 1092
		) -- 1092
		local ____options_createProject_70 -- 1121
		if options.createProject then -- 1121
			____options_createProject_70 = React.createElement(MobileNewButton, { -- 1121
				tag = "mobile-feed-create", -- 1121
				x = left + usableWidth - 140, -- 1121
				y = bottom + usableHeight - 54, -- 1121
				text = zh and "制造" or "Create", -- 1121
				onTapped = openCreate -- 1121
			}) -- 1121
		else -- 1121
			____options_createProject_70 = nil -- 1129
		end -- 1129
		__TS__SparseArrayPush( -- 1129
			____array_72, -- 1129
			____options_createProject_70, -- 1129
			React.createElement( -- 1129
				"node", -- 1129
				{ -- 1129
					onMount = pressFeedback, -- 1129
					tag = "mobile-feed-settings", -- 1129
					x = left + usableWidth - 52, -- 1129
					y = bottom + usableHeight - 56, -- 1129
					width = 36, -- 1129
					height = 36, -- 1129
					anchorX = 0, -- 1129
					anchorY = 0, -- 1129
					touchEnabled = not preparing and not transitioning, -- 1129
					swallowTouches = true, -- 1129
					onTapped = function() -- 1129
						cancelGuide() -- 1142
						if settingsOpen then -- 1142
							closeSettings() -- 1143
						else -- 1143
							settingsOpen = true -- 1145
							render() -- 1146
						end -- 1146
					end -- 1141
				}, -- 1141
				React.createElement( -- 1141
					"node", -- 1141
					{ -- 1141
						ref = gearRef, -- 1141
						x = 18, -- 1141
						y = 18, -- 1141
						onMount = function(node) -- 1141
							if settingsOpen and not App.reducedMotion then -- 1141
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1155
							end -- 1155
						end -- 1154
					}, -- 1154
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1154
				) -- 1154
			) -- 1154
		) -- 1154
		local ____settingsOpen_71 -- 1161
		if settingsOpen then -- 1161
			____settingsOpen_71 = React.createElement( -- 1161
				"node", -- 1161
				{ -- 1161
					ref = menuRef, -- 1161
					tag = "mobile-feed-settings-menu", -- 1161
					x = left + usableWidth - 20, -- 1161
					y = bottom + usableHeight - 64, -- 1161
					width = 174, -- 1161
					height = settingsHeight, -- 1161
					anchorX = 1, -- 1161
					anchorY = 1, -- 1161
					onMount = function(node) return node:perform(Spawn( -- 1161
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1174
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1175
					)) end -- 1175
				}, -- 1175
				React.createElement(RoundedSurface, { -- 1175
					width = 174, -- 1175
					height = settingsHeight, -- 1175
					radius = 12, -- 1175
					fillColor = 4294769912, -- 1175
					borderWidth = 0.7, -- 1175
					borderColor = 4292006855, -- 1175
					shadow = true -- 1175
				}), -- 1175
				__TS__ArrayMap( -- 1189
					settingsActions, -- 1189
					function(____, action, i) return React.createElement( -- 1189
						"node", -- 1189
						{ -- 1189
							tag = action.tag, -- 1189
							x = 6, -- 1189
							y = settingsHeight - 48 * (i + 1), -- 1189
							width = 162, -- 1189
							height = 42, -- 1189
							anchorX = 0, -- 1189
							anchorY = 0, -- 1189
							touchEnabled = true, -- 1189
							swallowTouches = true, -- 1189
							onMount = pressFeedback, -- 1189
							onTapped = function() -- 1189
								settingsOpen = false -- 1194
								render() -- 1195
								action.run() -- 1196
							end -- 1193
						}, -- 1193
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1193
						React.createElement("label", { -- 1193
							x = 38, -- 1193
							y = 21, -- 1193
							anchorX = 0, -- 1193
							fontName = fontName, -- 1193
							fontSize = 13, -- 1193
							text = action.text, -- 1193
							color3 = 3159339, -- 1193
							alignment = "Left" -- 1193
						}) -- 1193
					) end -- 1193
				) -- 1193
			) -- 1193
		else -- 1193
			____settingsOpen_71 = nil -- 1204
		end -- 1204
		__TS__SparseArrayPush(____array_72, ____settingsOpen_71) -- 1204
		__TS__SparseArrayPush( -- 1204
			____array_92, -- 1204
			____React_createElement_73(__TS__SparseArraySpread(____array_72)) -- 1204
		) -- 1204
		local ____temp_75 -- 1207
		if managementOpen and canManage and item then -- 1207
			____temp_75 = (function() -- 1207
				local menuWidth = math.min(208, infoWidth) -- 1208
				local ____array_74 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1208
					tag = "mobile-feed-share", -- 1210
					text = zh and "分享作品" or "Share game", -- 1210
					action = function() -- 1210
						closeManagement() -- 1210
						openPackage("share") -- 1210
					end -- 1210
				}}) or ({}))) -- 1210
				__TS__SparseArrayPush( -- 1210
					____array_74, -- 1210
					table.unpack(canSync and ({{ -- 1211
						tag = "mobile-feed-sync", -- 1211
						text = zh and "同步上游" or "Sync upstream", -- 1211
						action = function() -- 1211
							managementOpen = false -- 1211
							synchronize(item, false) -- 1211
						end -- 1211
					}}) or ({})) -- 1211
				) -- 1211
				local actions = {__TS__SparseArraySpread(____array_74)} -- 1209
				local menuPadding = 12 -- 1213
				local actionGap = 8 -- 1214
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1215
				return React.createElement( -- 1216
					"node", -- 1216
					{ -- 1216
						tag = "mobile-feed-management-menu", -- 1216
						order = 1500, -- 1216
						renderOrder = 1500, -- 1216
						renderGroup = true, -- 1216
						width = width, -- 1216
						height = height, -- 1216
						anchorX = 0, -- 1216
						anchorY = 0, -- 1216
						touchEnabled = true, -- 1216
						swallowTouches = true, -- 1216
						onTapped = closeManagement -- 1216
					}, -- 1216
					React.createElement( -- 1216
						"draw-node", -- 1216
						{x = width / 2, y = height / 2}, -- 1216
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1216
					), -- 1216
					React.createElement( -- 1216
						"node", -- 1216
						{ -- 1216
							x = infoX + infoWidth - menuWidth, -- 1216
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1216
							width = menuWidth, -- 1216
							height = menuHeight, -- 1216
							anchorX = 0, -- 1216
							anchorY = 0, -- 1216
							touchEnabled = true, -- 1216
							swallowTouches = true -- 1216
						}, -- 1216
						React.createElement( -- 1216
							"draw-node", -- 1216
							{renderOrder = 1}, -- 1216
							React.createElement( -- 1216
								"polygon-shape", -- 1216
								{ -- 1216
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1216
									fillColor = colors.panelRaised, -- 1216
									borderWidth = 1, -- 1216
									borderColor = colors.border -- 1216
								} -- 1216
							) -- 1216
						), -- 1216
						__TS__ArrayMap( -- 1222
							actions, -- 1222
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1222
								key = action.tag, -- 1222
								tag = action.tag, -- 1222
								x = menuPadding, -- 1222
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1222
								width = menuWidth - menuPadding * 2, -- 1222
								text = action.text, -- 1222
								fontSize = 15, -- 1222
								onTapped = action.action -- 1222
							}) end -- 1222
						) -- 1222
					) -- 1222
				) -- 1222
			end)() -- 1207
		else -- 1207
			____temp_75 = nil -- 1227
		end -- 1227
		__TS__SparseArrayPush(____array_92, ____temp_75) -- 1227
		local ____syncConfirmation_76 -- 1228
		if syncConfirmation then -- 1228
			____syncConfirmation_76 = React.createElement( -- 1228
				"node", -- 1228
				{ -- 1228
					tag = "mobile-feed-sync-confirmation", -- 1228
					order = 2000, -- 1228
					renderOrder = 2000, -- 1228
					renderGroup = true, -- 1228
					width = width, -- 1228
					height = height, -- 1228
					anchorX = 0, -- 1228
					anchorY = 0, -- 1228
					touchEnabled = true, -- 1228
					swallowTouches = true, -- 1228
					onTapped = function() -- 1228
					end -- 1229
				}, -- 1229
				React.createElement( -- 1229
					"draw-node", -- 1229
					nil, -- 1229
					React.createElement("rect-shape", { -- 1229
						centerX = width / 2, -- 1229
						centerY = height / 2, -- 1229
						width = width, -- 1229
						height = height, -- 1229
						fillColor = 3490318859 -- 1229
					}) -- 1229
				), -- 1229
				React.createElement( -- 1229
					"node", -- 1229
					{ -- 1229
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1229
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1229
						width = math.min(440, usableWidth - 24), -- 1229
						height = math.min(310, usableHeight - 24), -- 1229
						anchorX = 0, -- 1229
						anchorY = 0 -- 1229
					}, -- 1229
					React.createElement( -- 1229
						"draw-node", -- 1229
						{renderOrder = 1}, -- 1229
						React.createElement( -- 1229
							"polygon-shape", -- 1229
							{ -- 1229
								verts = roundedRectVerts( -- 1229
									math.min(440, usableWidth - 24), -- 1233
									math.min(310, usableHeight - 24), -- 1233
									24 -- 1233
								), -- 1233
								fillColor = goTheme.panel, -- 1233
								borderWidth = 1, -- 1233
								borderColor = goTheme.border -- 1233
							} -- 1233
						) -- 1233
					), -- 1233
					React.createElement( -- 1233
						"label", -- 1233
						{ -- 1233
							x = 20, -- 1233
							y = math.min(310, usableHeight - 24) - 32, -- 1233
							anchorX = 0, -- 1233
							fontName = fontName, -- 1233
							fontSize = 20, -- 1233
							color3 = goTheme.text, -- 1233
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1233
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1233
							alignment = "Left", -- 1233
							renderOrder = 2 -- 1233
						} -- 1233
					), -- 1233
					React.createElement( -- 1233
						"label", -- 1233
						{ -- 1233
							x = 20, -- 1233
							y = math.min(310, usableHeight - 24) - 82, -- 1233
							anchorX = 0, -- 1233
							fontName = fontName, -- 1233
							fontSize = 13, -- 1233
							color3 = goTheme.muted, -- 1233
							text = conciseDescription(syncFailure, 90), -- 1233
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1233
							alignment = "Left", -- 1233
							renderOrder = 2 -- 1233
						} -- 1233
					), -- 1233
					React.createElement( -- 1233
						"label", -- 1233
						{ -- 1233
							x = 20, -- 1233
							y = math.min(310, usableHeight - 24) - 158, -- 1233
							anchorX = 0, -- 1233
							fontName = fontName, -- 1233
							fontSize = 14, -- 1233
							color3 = goTheme.danger, -- 1233
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1233
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1233
							alignment = "Left", -- 1233
							renderOrder = 2 -- 1233
						} -- 1233
					), -- 1233
					React.createElement( -- 1233
						OverlayActionButton, -- 1242
						{ -- 1242
							tag = "mobile-feed-sync-cancel", -- 1242
							x = 20, -- 1242
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1242
							text = zh and "保留本地" or "Keep local", -- 1242
							onTapped = dismissSyncConfirmation -- 1242
						} -- 1242
					), -- 1242
					React.createElement( -- 1242
						OverlayActionButton, -- 1244
						{ -- 1244
							tag = "mobile-feed-sync-force", -- 1244
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1244
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1244
							text = zh and "强制同步" or "Force sync", -- 1244
							danger = true, -- 1244
							onTapped = function() -- 1244
								if syncConfirmation then -- 1244
									synchronize(syncConfirmation, true) -- 1245
								end -- 1245
							end -- 1245
						} -- 1245
					) -- 1245
				) -- 1245
			) -- 1245
		else -- 1245
			____syncConfirmation_76 = nil -- 1247
		end -- 1247
		__TS__SparseArrayPush(____array_92, ____syncConfirmation_76) -- 1247
		local ____preparing_83 -- 1248
		if preparing then -- 1248
			local ____React_createElement_82 = React.createElement -- 1248
			local ____array_81 = __TS__SparseArrayNew( -- 1248
				"node", -- 1248
				{ -- 1248
					tag = "mobile-feed-download", -- 1248
					order = 2000, -- 1248
					width = width, -- 1248
					height = height, -- 1248
					anchorX = 0, -- 1248
					anchorY = 0, -- 1248
					touchEnabled = true, -- 1248
					swallowTouches = true -- 1248
				}, -- 1248
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1248
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1248
				React.createElement("label", { -- 1248
					x = width / 2, -- 1248
					y = height / 2 + 12, -- 1248
					fontName = fontName, -- 1248
					fontSize = 16, -- 1248
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1248
					color3 = 3159339 -- 1248
				}) -- 1248
			) -- 1248
			local ____React_createElement_80 = React.createElement -- 1248
			local ____temp_78 = {tag = "mobile-feed-download-track"} -- 1248
			local ____React_createElement_result_79 = React.createElement(RoundedSurface, { -- 1248
				x = width / 2 - 100, -- 1248
				y = height / 2 - 24, -- 1248
				width = 200, -- 1248
				height = 5, -- 1248
				radius = 2.5, -- 1248
				fillColor = goTheme.border -- 1248
			}) -- 1248
			local ____temp_77 -- 1270
			if prepareProgress > 0 then -- 1270
				____temp_77 = React.createElement(RoundedSurface, { -- 1270
					x = width / 2 - 100, -- 1270
					y = height / 2 - 24, -- 1270
					width = 200 * prepareProgress, -- 1270
					height = 5, -- 1270
					radius = 2.5, -- 1270
					fillColor = goTheme.brand -- 1270
				}) -- 1270
			else -- 1270
				____temp_77 = nil -- 1279
			end -- 1279
			__TS__SparseArrayPush( -- 1279
				____array_81, -- 1279
				____React_createElement_80("node", ____temp_78, ____React_createElement_result_79, ____temp_77), -- 1279
				React.createElement( -- 1279
					"label", -- 1279
					{ -- 1279
						tag = "mobile-feed-download-percent", -- 1279
						x = width / 2, -- 1279
						y = height / 2 - 55, -- 1279
						fontName = fontName, -- 1279
						fontSize = 12, -- 1279
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1279
						textWidth = usableWidth - 64, -- 1279
						color3 = 8159855 -- 1279
					} -- 1279
				), -- 1279
				React.createElement(MobileButton, { -- 1279
					tag = "mobile-feed-download-cancel", -- 1279
					x = width / 2 - 52, -- 1279
					y = height / 2 - 116, -- 1279
					width = 104, -- 1279
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1279
					danger = true, -- 1279
					disabled = prepareCanceled, -- 1279
					onTapped = cancelPrepare -- 1279
				}) -- 1279
			) -- 1279
			____preparing_83 = ____React_createElement_82(__TS__SparseArraySpread(____array_81)) -- 1248
		else -- 1248
			____preparing_83 = nil -- 1295
		end -- 1295
		__TS__SparseArrayPush(____array_92, ____preparing_83) -- 1295
		local ____createOpen_91 -- 1296
		if createOpen then -- 1296
			____createOpen_91 = (function() -- 1297
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1298
				local sheetWidth = usableWidth -- 1299
				local contentWidth = sheetWidth - 40 -- 1300
				local actionGap = 12 -- 1301
				local actionsWidth = shortLandscape and math.min( -- 1302
					300, -- 1302
					math.floor(contentWidth * 0.42) -- 1302
				) or contentWidth -- 1302
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1303
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1304
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1305
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1306
				local ____React_createElement_90 = React.createElement -- 1306
				local ____array_89 = __TS__SparseArrayNew( -- 1306
					"node", -- 1306
					{ -- 1306
						tag = "mobile-project-create-sheet", -- 1306
						order = 10000, -- 1306
						width = width, -- 1306
						height = height, -- 1306
						anchorX = 0, -- 1306
						anchorY = 0, -- 1306
						touchEnabled = true, -- 1306
						swallowTouches = true -- 1306
					}, -- 1306
					React.createElement( -- 1306
						"node", -- 1306
						{ -- 1306
							tag = "mobile-project-create-focus-observer", -- 1306
							order = 1000, -- 1306
							width = width, -- 1306
							height = height, -- 1306
							anchorX = 0, -- 1306
							anchorY = 0, -- 1306
							touchEnabled = true, -- 1306
							swallowTouches = false, -- 1306
							swallowMouseWheel = false, -- 1306
							onTapFilter = function(touch) -- 1306
								touch.enabled = false -- 1329
								if not canEditCreate() then -- 1329
									return -- 1330
								end -- 1330
								local input = createInputRef.current -- 1331
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1332
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1333
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1334
								if not inside then -- 1334
									blurCreateInput() -- 1335
								end -- 1335
							end -- 1328
						} -- 1328
					), -- 1328
					React.createElement( -- 1328
						"draw-node", -- 1328
						{ -- 1328
							tag = "mobile-project-create-backdrop", -- 1328
							order = 0, -- 1328
							renderOrder = 0, -- 1328
							x = width / 2, -- 1328
							y = bottom + sheetHeight + (height - bottom - sheetHeight) / 2 -- 1328
						}, -- 1328
						React.createElement("rect-shape", {width = width, height = height - bottom - sheetHeight, fillColor = 2348810240}) -- 1328
					) -- 1328
				) -- 1328
				local ____React_createElement_88 = React.createElement -- 1328
				local ____array_87 = __TS__SparseArrayNew( -- 1328
					"node", -- 1328
					{ -- 1328
						ref = createPanelRef, -- 1328
						order = 10, -- 1328
						renderOrder = 10, -- 1328
						x = left, -- 1328
						y = bottom, -- 1328
						width = sheetWidth, -- 1328
						height = sheetHeight, -- 1328
						anchorX = 0, -- 1328
						anchorY = 0, -- 1328
						touchEnabled = true, -- 1328
						swallowTouches = true -- 1328
					}, -- 1328
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1328
					React.createElement("label", { -- 1328
						x = 20, -- 1328
						y = sheetHeight - 24, -- 1328
						anchorX = 0, -- 1328
						anchorY = 1, -- 1328
						fontName = fontName, -- 1328
						fontSize = 22, -- 1328
						text = zh and "新建项目" or "New project", -- 1328
						color3 = 3159339, -- 1328
						alignment = "Left" -- 1328
					}), -- 1328
					__TS__ArrayMap( -- 1372
						{"typescript", "lua"}, -- 1372
						function(____, language, i) return React.createElement( -- 1372
							MobileChoiceButton, -- 1373
							{ -- 1373
								tag = "mobile-project-create-language-" .. language, -- 1373
								x = 20 + i * 144, -- 1373
								y = sheetHeight - 98, -- 1373
								width = language == "lua" and 84 or 132, -- 1373
								text = language == "lua" and "Lua" or "TypeScript", -- 1373
								selected = createLanguage == language, -- 1373
								renderOrder = 10, -- 1373
								onTapped = function() -- 1373
									if not canEditCreate() then -- 1373
										return -- 1382
									end -- 1382
									blurCreateInput() -- 1383
									createLanguage = language -- 1384
									render() -- 1385
								end -- 1381
							} -- 1381
						) end -- 1381
					), -- 1381
					React.createElement("label", { -- 1381
						x = 20, -- 1381
						y = sheetHeight - 110, -- 1381
						anchorX = 0, -- 1381
						anchorY = 1, -- 1381
						fontName = fontName, -- 1381
						fontSize = 14, -- 1381
						text = zh and "项目名称" or "Project name", -- 1381
						color3 = 8159855, -- 1381
						alignment = "Left" -- 1381
					}) -- 1381
				) -- 1381
				local ____keptInput_86 -- 1400
				if keptInput then -- 1400
					____keptInput_86 = nil -- 1400
				else -- 1400
					____keptInput_86 = React.createElement("node", { -- 1400
						tag = "mobile-project-create-input", -- 1400
						ref = createInputRef, -- 1400
						renderOrder = 10, -- 1400
						x = 20, -- 1400
						y = sheetHeight - createInputTop - createInputHeight, -- 1400
						width = inputWidth, -- 1400
						height = createInputHeight, -- 1400
						anchorX = 0, -- 1400
						anchorY = 0, -- 1400
						onMount = createInput.mount -- 1400
					}) -- 1400
				end -- 1400
				__TS__SparseArrayPush( -- 1400
					____array_87, -- 1400
					____keptInput_86, -- 1400
					React.createElement("label", { -- 1400
						tag = "mobile-project-create-error", -- 1400
						x = 20, -- 1400
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1400
						anchorX = 0, -- 1400
						anchorY = 1, -- 1400
						fontName = fontName, -- 1400
						fontSize = 12, -- 1400
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1400
						textWidth = inputWidth, -- 1400
						alignment = "Left", -- 1400
						color3 = createError ~= "" and 16739179 or 8159855 -- 1400
					}), -- 1400
					React.createElement(MobileButton, { -- 1400
						tag = "mobile-project-create-cancel", -- 1400
						x = actionX, -- 1400
						y = actionY, -- 1400
						width = cancelWidth, -- 1400
						text = zh and "取消" or "Cancel", -- 1400
						renderOrder = 10, -- 1400
						onTapped = closeCreate -- 1400
					}), -- 1400
					React.createElement( -- 1400
						MobileButton, -- 1442
						{ -- 1442
							tag = "mobile-project-create-submit", -- 1442
							x = actionX + cancelWidth + actionGap, -- 1442
							y = actionY, -- 1442
							width = actionsWidth - cancelWidth - actionGap, -- 1442
							text = zh and "开始制造" or "Start creating", -- 1442
							primary = true, -- 1442
							renderOrder = 10, -- 1442
							onTapped = function() -- 1442
								if not dismissedCreateComposition then -- 1442
									submitCreate() -- 1451
								end -- 1451
								dismissedCreateComposition = false -- 1452
							end -- 1450
						} -- 1450
					) -- 1450
				) -- 1450
				__TS__SparseArrayPush( -- 1450
					____array_89, -- 1450
					____React_createElement_88(__TS__SparseArraySpread(____array_87)) -- 1450
				) -- 1450
				return ____React_createElement_90(__TS__SparseArraySpread(____array_89)) -- 1307
			end)() -- 1297
		else -- 1297
			____createOpen_91 = nil -- 1459
		end -- 1459
		__TS__SparseArrayPush(____array_92, ____createOpen_91) -- 1459
		__TS__SparseArrayPush( -- 1459
			____array_95, -- 1459
			____React_createElement_93(__TS__SparseArraySpread(____array_92)) -- 1459
		) -- 1459
		local ____projectIndexOpen_94 -- 1461
		if projectIndexOpen then -- 1461
			____projectIndexOpen_94 = React.createElement( -- 1461
				ProjectIndex, -- 1462
				{ -- 1462
					entries = entries(), -- 1462
					kind = tab, -- 1462
					current = current(), -- 1462
					x = left, -- 1462
					y = bottom, -- 1462
					width = usableWidth, -- 1462
					height = usableHeight, -- 1462
					zh = zh, -- 1462
					discoverEmptyTitle = discoverEmptyTitle, -- 1462
					refreshing = catalogSyncing, -- 1462
					refreshStatus = catalogStatus, -- 1462
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1462
					onStatusReady = function(____, update) -- 1462
						catalogStatusView = update -- 1476
					end, -- 1475
					onClose = function() -- 1475
						projectIndexOpen = false -- 1479
						render() -- 1480
					end, -- 1478
					onSelect = function(____, entry) -- 1478
						projectIndexOpen = false -- 1483
						local location = resolveFeedLocation(____local, discover, entry) -- 1484
						tab = location.tab -- 1485
						index = location.index -- 1486
						render() -- 1487
					end -- 1482
				} -- 1482
			) -- 1482
		else -- 1482
			____projectIndexOpen_94 = nil -- 1490
		end -- 1490
		__TS__SparseArrayPush(____array_95, ____projectIndexOpen_94) -- 1490
		local scene = ____toNode_97(____React_createElement_96(__TS__SparseArraySpread(____array_95))) -- 719
		if scene ~= nil then -- 719
			host:addChild(scene) -- 1493
		end -- 1493
		if keptInput and createPanelRef.current then -- 1493
			keptInput.position = Vec2( -- 1495
				20, -- 1495
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1495
			) -- 1495
			createPanelRef.current:addChild(keptInput) -- 1496
		end -- 1496
		createInput.refresh() -- 1498
		if restoreFocus and not keptInput and createOpen then -- 1498
			createInput.focus(false) -- 1499
		end -- 1499
	end -- 633
	attachGamepad( -- 1502
		host, -- 1502
		{ -- 1502
			initialTag = "mobile-feed-play", -- 1503
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1504
			onActive = function() -- 1505
				gamepadUsed = true -- 1506
				render() -- 1507
			end, -- 1505
			onBack = function() -- 1509
				if preparing then -- 1509
					cancelPrepare() -- 1510
				elseif managementOpen then -- 1510
					closeManagement() -- 1511
				elseif syncConfirmation then -- 1511
					dismissSyncConfirmation() -- 1512
				elseif projectIndexOpen then -- 1512
					projectIndexOpen = false -- 1513
					render() -- 1513
				elseif createInput.isFocused() then -- 1513
					blurCreateInput() -- 1514
				elseif createOpen then -- 1514
					closeCreate() -- 1515
				elseif settingsOpen then -- 1515
					settingsOpen = false -- 1517
					render() -- 1518
				else -- 1518
					switchMode() -- 1519
				end -- 1519
			end, -- 1509
			onActivate = function(target) -- 1521
				if target.tag == "mobile-project-create-input" then -- 1521
					target:emit("GamepadActivate") -- 1522
				else -- 1522
					if createInput.isComposing() then -- 1522
						blurCreateInput() -- 1525
						return -- 1526
					end -- 1526
					blurCreateInput() -- 1528
					dismissedCreateComposition = false -- 1529
					target:emit("Tapped") -- 1530
				end -- 1530
			end, -- 1521
			onButton = function(button) -- 1533
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1533
					return false -- 1534
				end -- 1534
				repeat -- 1534
					local ____switch221 = button -- 1534
					local ____cond221 = ____switch221 == "dpup" -- 1534
					if ____cond221 then -- 1534
						commit("previous") -- 1537
						return true -- 1538
					end -- 1538
					____cond221 = ____cond221 or ____switch221 == "dpdown" -- 1538
					if ____cond221 then -- 1538
						commit("next") -- 1540
						return true -- 1541
					end -- 1541
					____cond221 = ____cond221 or ____switch221 == "leftshoulder" -- 1541
					if ____cond221 then -- 1541
						setTab("discover") -- 1543
						return true -- 1544
					end -- 1544
					____cond221 = ____cond221 or ____switch221 == "rightshoulder" -- 1544
					if ____cond221 then -- 1544
						setTab("local") -- 1546
						return true -- 1547
					end -- 1547
					____cond221 = ____cond221 or ____switch221 == "back" -- 1547
					if ____cond221 then -- 1547
						settingsOpen = true -- 1549
						render() -- 1550
						return true -- 1551
					end -- 1551
					____cond221 = ____cond221 or ____switch221 == "x" -- 1551
					if ____cond221 then -- 1551
						commit("remix") -- 1553
						return true -- 1554
					end -- 1554
					____cond221 = ____cond221 or ____switch221 == "y" -- 1554
					if ____cond221 then -- 1554
						local ____opt_98 = findGamepadNode(host, "mobile-feed-create") -- 1554
						if ____opt_98 ~= nil then -- 1554
							____opt_98:emit("Tapped") -- 1556
						end -- 1556
						return true -- 1557
					end -- 1557
					____cond221 = ____cond221 or ____switch221 == "start" -- 1557
					if ____cond221 then -- 1557
						openProjectIndex() -- 1559
						return true -- 1560
					end -- 1560
					do -- 1560
						return false -- 1562
					end -- 1562
				until true -- 1562
			end -- 1533
		} -- 1533
	) -- 1533
	host:onAppChange(function(setting) -- 1566
		if setting == "Locale" then -- 1566
			local activeEntry = current() -- 1568
			managementOpen = false -- 1569
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1570
			____local = getLocalEntries() -- 1571
			discover = getDiscoverEntries() -- 1572
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1573
			tab = location.tab -- 1574
			index = location.index -- 1575
			render() -- 1576
		elseif setting == "Size" then -- 1576
			render(true) -- 1577
		end -- 1577
	end) -- 1566
	host:onAppEvent(function(event) -- 1579
		if event == "BackButton" then -- 1579
			if preparing then -- 1579
				cancelPrepare() -- 1581
			elseif managementOpen then -- 1581
				closeManagement() -- 1582
			elseif syncConfirmation then -- 1582
				dismissSyncConfirmation() -- 1583
			elseif settingsOpen then -- 1583
				settingsOpen = false -- 1585
				render() -- 1586
			elseif projectIndexOpen then -- 1586
				projectIndexOpen = false -- 1588
				render() -- 1589
			elseif createOpen then -- 1589
				closeCreate() -- 1590
			end -- 1590
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1590
			blurCreateInput() -- 1592
			if transitioning == "play" then -- 1592
				render() -- 1593
			end -- 1593
		end -- 1593
	end) -- 1579
	host:onCleanup(function() -- 1596
		if updatePanel ~= nil then -- 1596
			updatePanel:removeFromParent(true) -- 1597
		end -- 1597
		blurCreateInput() -- 1598
		active = false -- 1599
		if packagePanel ~= nil then -- 1599
			packagePanel:removeFromParent(true) -- 1600
		end -- 1600
		packagePanel = nil -- 1601
	end) -- 1596
	host:slot( -- 1603
		"RestoreFeedEntry", -- 1603
		function(entry) -- 1603
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1603
				return -- 1604
			end -- 1604
			managementOpen = false -- 1605
			returnEntry = entry -- 1606
			____local = getLocalEntries() -- 1607
			discover = getDiscoverEntries() -- 1608
			local location = resolveFeedLocation(____local, discover, entry) -- 1609
			tab = location.tab -- 1610
			index = location.index -- 1611
			render() -- 1612
		end -- 1603
	) -- 1603
	host:slot( -- 1614
		"SuspendLocalUI", -- 1614
		function() -- 1614
			if packagePanel then -- 1614
				packagePanel.visible = false -- 1615
			end -- 1615
			blurCreateInput() -- 1616
			cancelGuide() -- 1617
			transitionRevision = transitionRevision + 1 -- 1618
			transitioning = false -- 1619
		end -- 1614
	) -- 1614
	host:slot( -- 1621
		"ResumeLocalUI", -- 1621
		function() -- 1621
			if packagePanel then -- 1621
				packagePanel.visible = host.visible -- 1622
			end -- 1622
			leaving = false -- 1623
			render() -- 1624
		end -- 1621
	) -- 1621
	refreshDiscover = function(force) -- 1626
		if not syncDiscover or catalogSyncing or not isActive() then -- 1626
			return -- 1627
		end -- 1627
		catalogSyncing = true -- 1628
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1629
		discoverError = "" -- 1630
		render() -- 1631
		syncDiscover( -- 1632
			function(message) -- 1632
				if not isActive() then -- 1632
					return -- 1633
				end -- 1633
				catalogStatus = message -- 1634
				if catalogStatusView ~= nil then -- 1634
					catalogStatusView(message) -- 1635
				end -- 1635
			end, -- 1632
			function(success, message) -- 1636
				if not isActive() then -- 1636
					return -- 1637
				end -- 1637
				catalogSyncing = false -- 1638
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1639
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1640
				local previousCount = #discover -- 1641
				local refreshed = getDiscoverEntries() -- 1642
				if success or #refreshed > 0 then -- 1642
					discover = refreshed -- 1643
				end -- 1643
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1644
				if not force and not projectIndexOpen then -- 1644
					tab = resolveDiscoverRefreshTab( -- 1647
						tab, -- 1647
						userSelectedTab, -- 1647
						previousCount, -- 1647
						#discover, -- 1647
						#____local -- 1647
					) -- 1647
				end -- 1647
				if selected ~= nil then -- 1647
					local location = resolveFeedLocation(____local, discover, selected) -- 1649
					if location.tab == tab then -- 1649
						index = location.index -- 1650
					end -- 1650
				end -- 1650
				index = normalizeFeedIndex( -- 1652
					index, -- 1652
					#entries() -- 1652
				) -- 1652
				if transitioning ~= "play" then -- 1652
					render() -- 1654
				end -- 1654
			end, -- 1636
			force -- 1655
		) -- 1655
	end -- 1626
	if syncDiscover then -- 1626
		refreshDiscover(false) -- 1657
	else -- 1657
		render() -- 1658
	end -- 1658
	return host -- 1659
end -- 106
return ____exports -- 106