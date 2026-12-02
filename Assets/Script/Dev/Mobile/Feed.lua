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
					borderWidth = goTheme.borderWidth / 2, -- 80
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
		if not Updater.getState().available then -- 326
			Updater.checkForUpdates() -- 327
		end -- 327
		updatePanel = createGoUpdaterPanel(function() -- 328
			updatePanel = nil -- 328
		end) -- 328
		updatePanel:addTo(Director.systemUI) -- 329
	end -- 325
	local receiveElapsed = 0 -- 331
	host:schedule(function(dt) -- 332
		receiveElapsed = receiveElapsed + dt -- 333
		if receiveElapsed < 0.5 then -- 333
			return false -- 334
		end -- 334
		receiveElapsed = 0 -- 335
		local available = Updater.getState().available -- 336
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 336
			updateAvailable = available -- 338
			render() -- 339
		end -- 339
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 339
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 339
				local guide = createGestureGuide(zh) -- 362
				guide.order = 500 -- 363
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 364
				host:addChild(guide) -- 365
				guideShown = true -- 366
				guidePlayed = true -- 367
			end -- 367
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 369
			if path ~= "" then -- 369
				openPackage("receive", path) -- 370
			end -- 370
		end -- 370
		return false -- 372
	end) -- 332
	local function setTab(next) -- 375
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 375
			return -- 376
		end -- 376
		userSelectedTab = true -- 377
		returnEntry = nil -- 378
		if tab == next then -- 378
			return -- 379
		end -- 379
		if createOpen then -- 379
			blurCreateInput() -- 381
			createOpen = false -- 382
			createName = "" -- 383
			createError = "" -- 384
		end -- 384
		local direction = next == "discover" and 1 or -1 -- 386
		local ____App_reducedMotion_7 -- 387
		if App.reducedMotion then -- 387
			____App_reducedMotion_7 = nil -- 387
		else -- 387
			____App_reducedMotion_7 = cardRef.current -- 387
		end -- 387
		local outgoing = ____App_reducedMotion_7 -- 387
		if outgoing ~= nil then -- 387
			outgoing:removeFromParent(false) -- 388
		end -- 388
		tab = next -- 389
		local target = rememberedEntries[next] -- 390
		local ____temp_10 -- 391
		if target == nil then -- 391
			____temp_10 = nil -- 391
		else -- 391
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 391
		end -- 391
		local location = ____temp_10 -- 391
		index = (location and location.tab) == next and location.index or 0 -- 392
		render() -- 393
		if not App.reducedMotion then -- 393
			local incoming = launchRef.current -- 395
			if incoming then -- 395
				incoming:perform(Spawn( -- 397
					Opacity(0.24, 0, 1), -- 399
					Move( -- 400
						0.43, -- 400
						Vec2(incoming.x + direction * 52, incoming.y), -- 400
						incoming.position, -- 400
						Ease.OutBack -- 400
					), -- 400
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 401
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 402
				)) -- 402
			end -- 402
			local ____opt_13 = infoRef.current -- 402
			if ____opt_13 ~= nil then -- 402
				____opt_13:perform(Spawn( -- 405
					Opacity(0.31, 0, 1), -- 405
					Move( -- 405
						0.31, -- 405
						Vec2(0, -16), -- 405
						Vec2.zero, -- 405
						Ease.OutCubic -- 405
					) -- 405
				)) -- 405
			end -- 405
			local ____opt_15 = swapRef.current -- 405
			if ____opt_15 ~= nil then -- 405
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 406
			end -- 406
			if outgoing then -- 406
				local ghost = Node() -- 408
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 409
				local disable -- 410
				disable = function(node) -- 410
					node.touchEnabled = false -- 411
					node:eachChild(function(child) -- 412
						disable(child) -- 413
						return false -- 414
					end) -- 412
				end -- 410
				disable(outgoing) -- 417
				ghost:addChild(outgoing) -- 418
				host:addChild(ghost) -- 419
				outgoing:perform(Spawn( -- 420
					Opacity(0.19, outgoing.opacity, 0), -- 420
					Move( -- 420
						0.19, -- 420
						outgoing.position, -- 420
						Vec2(-direction * 48, 0), -- 420
						Ease.OutCubic -- 420
					) -- 420
				)) -- 420
				thread(function() -- 421
					sleep(0.2) -- 422
					if ghost.parent then -- 422
						ghost:removeFromParent(true) -- 423
					end -- 423
				end) -- 421
			end -- 421
		end -- 421
	end -- 375
	local function activate(action, item) -- 428
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 428
			return -- 429
		end -- 429
		if item.webPlayUrl then -- 429
			render() -- 431
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 432
			if url then -- 432
				App:openURL(url) -- 433
			end -- 433
			return -- 434
		end -- 434
		item.launchError = nil -- 436
		local function done() -- 437
			returnEntry = item -- 438
			local ____temp_17 -- 439
			if action == "play" then -- 439
				____temp_17 = onPlay(item) -- 439
			else -- 439
				____temp_17 = onRemix(item) -- 439
			end -- 439
			return ____temp_17 -- 439
		end -- 437
		if item.kind == "local" or item.installed then -- 437
			done() -- 442
			return -- 443
		end -- 443
		preparing = true -- 445
		prepareProgress = 0 -- 446
		prepareTransferredBytes = 0 -- 447
		prepareCanceled = false -- 448
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 449
		render() -- 450
		local repairIncomplete = repairResourceId == item.id -- 451
		repairResourceId = "" -- 452
		prepare( -- 453
			item, -- 453
			repairIncomplete, -- 453
			function(progress, message, transferredBytes) -- 453
				if not isActive() then -- 453
					return -- 454
				end -- 454
				prepareProgress = math.max( -- 455
					0, -- 455
					math.min(1, progress) -- 455
				) -- 455
				if transferredBytes ~= nil then -- 455
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 456
				end -- 456
				prepareStatus = message -- 457
				render() -- 458
			end, -- 453
			function(success, ready, message, repairable) -- 459
				if not isActive() then -- 459
					return -- 460
				end -- 460
				preparing = false -- 461
				if not success or not ready then -- 461
					repairResourceId = repairable and item.id or "" -- 463
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 464
					render() -- 465
					return -- 466
				end -- 466
				item.fileName = ready.fileName -- 468
				item.workDir = ready.workDir -- 469
				item.installed = true -- 470
				prepareStatus = "" -- 471
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 471
					done() -- 472
				else -- 472
					render() -- 473
				end -- 473
			end, -- 459
			function() return prepareCanceled or not isActive() end -- 474
		) -- 474
	end -- 428
	local function cancelPrepare() -- 476
		if not preparing or prepareCanceled then -- 476
			return -- 477
		end -- 477
		prepareCanceled = true -- 478
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 479
		render() -- 480
	end -- 476
	local function closeManagement() -- 482
		managementOpen = false -- 482
		render() -- 482
	end -- 482
	local function openManagement() -- 483
		local item = current() -- 484
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 484
			return -- 486
		end -- 486
		managementOpen = not managementOpen -- 487
		render() -- 488
	end -- 483
	local function dismissSyncConfirmation() -- 490
		syncConfirmation = nil -- 490
		render() -- 490
	end -- 490
	local function synchronize(item, force) -- 491
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 491
			return -- 493
		end -- 493
		syncConfirmation = nil -- 494
		managementOpen = false -- 495
		preparing = true -- 496
		synchronizing = true -- 497
		prepareProgress = 0 -- 498
		prepareTransferredBytes = 0 -- 499
		prepareCanceled = false -- 500
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 501
		render() -- 502
		options.sync( -- 503
			item, -- 503
			force, -- 503
			function(progress, message, transferredBytes) -- 503
				if not isActive() then -- 503
					return -- 504
				end -- 504
				prepareProgress = math.max( -- 505
					0, -- 505
					math.min(1, progress) -- 505
				) -- 505
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 506
				prepareStatus = message -- 507
				render() -- 508
			end, -- 503
			function(success, ready, message, forceable) -- 509
				if not isActive() then -- 509
					return -- 510
				end -- 510
				preparing = false -- 511
				synchronizing = false -- 512
				if success and ready then -- 512
					____local = getLocalEntries(ready.workDir) -- 514
					discover = getDiscoverEntries() -- 515
					local sameEntry = __TS__ArrayFindIndex( -- 516
						____local, -- 516
						function(____, entry) return entry.fileName == item.fileName end -- 516
					) -- 516
					local sameResource = __TS__ArrayFindIndex( -- 517
						____local, -- 517
						function(____, entry) -- 517
							local ____opt_18 = entry.resource -- 517
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 517
							local ____opt_20 = item.resource -- 517
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 517
						end -- 517
					) -- 517
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 518
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 519
				else -- 519
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 521
					if not force and forceable and not prepareCanceled then -- 521
						syncFailure = prepareStatus -- 523
						syncConfirmation = item -- 524
					end -- 524
				end -- 524
				render() -- 527
			end, -- 509
			function() return prepareCanceled or not isActive() end -- 528
		) -- 528
	end -- 491
	local function commit(action) -- 531
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 531
			return -- 532
		end -- 532
		if action == "play" or action == "remix" then -- 532
			local card = cardRef.current -- 534
			if card then -- 534
				card.position = Vec2.zero -- 535
			end -- 535
		end -- 535
		repeat -- 535
			local ____switch107 = action -- 535
			local ____cond107 = ____switch107 == "previous" or ____switch107 == "next" -- 535
			if ____cond107 then -- 535
				do -- 535
					returnEntry = nil -- 540
					local target = nextFeedIndex( -- 541
						index + (action == "next" and 1 or -1), -- 541
						#entries(), -- 541
						tab -- 541
					) -- 541
					if target == index then -- 541
						local card = cardRef.current -- 543
						if card then -- 543
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 544
						end -- 544
						return -- 545
					end -- 545
					transitionRevision = transitionRevision + 1 -- 547
					local revision = transitionRevision -- 547
					local duration = App.reducedMotion and 0 or 0.32 -- 548
					local function finish() -- 549
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 549
							return -- 550
						end -- 550
						index = target -- 551
						transitioning = false -- 552
						App:vibrate(0.012) -- 553
						render() -- 554
					end -- 549
					local card = cardRef.current -- 556
					if duration > 0 and card then -- 556
						transitioning = "browse" -- 558
						card:perform(Move( -- 559
							duration, -- 559
							card.position, -- 559
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 559
							Ease.OutCubic -- 559
						)) -- 559
						thread(function() -- 560
							sleep(duration) -- 561
							finish() -- 562
						end) -- 560
					else -- 560
						finish() -- 564
					end -- 564
					return -- 565
				end -- 565
			end -- 565
			____cond107 = ____cond107 or ____switch107 == "play" -- 565
			if ____cond107 then -- 565
				do -- 565
					local item = current() -- 568
					local cartridge = launchRef.current -- 569
					local slot = slotRef.current -- 570
					if not cartridge or App.reducedMotion or item and item.webPlayUrl then -- 570
						activate("play", item) -- 572
						return -- 573
					end -- 573
					transitioning = "play" -- 575
					transitionRevision = transitionRevision + 1 -- 576
					local revision = transitionRevision -- 576
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 577
						local node = ref.current -- 578
						if node then -- 578
							node:perform(Opacity(0.16, node.opacity, 0)) -- 579
						end -- 579
					end -- 579
					local slotX = App.safeArea.left - 30 -- 581
					local mouthX = slotX + 143.5 -- 582
					local fit = math.min(1, 216 / cartridge.height) -- 583
					local halfWidth = cartridge.width * fit / 2 -- 584
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 585
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 586
					if slot then -- 586
						slot:stopAllActions() -- 588
						slot:perform(Spawn( -- 589
							Opacity(0.22, slot.opacity, 1), -- 589
							Move( -- 589
								0.22, -- 589
								slot.position, -- 589
								Vec2(slotX, cartridge.y - 140), -- 589
								Ease.OutCubic -- 589
							) -- 589
						)) -- 589
					end -- 589
					if mouthMask.current then -- 589
						mouthMask.current:perform(Move( -- 592
							0.22, -- 592
							mouthMask.current.position, -- 592
							Vec2(mouthX, 0), -- 592
							Ease.OutCubic -- 592
						)) -- 592
					end -- 592
					cartridge:stopAllActions() -- 594
					cartridge:perform(Sequence( -- 595
						Spawn( -- 596
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 597
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 598
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 599
						), -- 599
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 601
					)) -- 601
					thread(function() -- 603
						sleep(0.74) -- 604
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 604
							return -- 605
						end -- 605
						transitioning = false -- 606
						activate("play", item) -- 607
					end) -- 603
					return -- 609
				end -- 609
			end -- 609
			____cond107 = ____cond107 or ____switch107 == "remix" -- 609
			if ____cond107 then -- 609
				activate( -- 612
					"remix", -- 612
					current() -- 612
				) -- 612
				return -- 613
			end -- 613
			do -- 613
				return -- 615
			end -- 615
		until true -- 615
	end -- 531
	local function openAgentConfig() -- 619
		settingsOpen = false -- 620
		render() -- 621
		startMobileLLMManager({ -- 622
			coveredNode = host, -- 623
			selectedId = getMobileLLMSelection(), -- 624
			onSelected = function() -- 625
			end, -- 625
			onClose = function() -- 626
				if isActive() then -- 626
					render() -- 627
				end -- 627
			end -- 626
		}) -- 626
	end -- 619
	local function switchMode() -- 631
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 631
			return -- 632
		end -- 632
		leaving = true -- 633
		options.onSwitchMode() -- 634
	end -- 631
	host:slot("SwitchUIMode", switchMode) -- 636
	render = function(forResize) -- 637
		if forResize == nil then -- 637
			forResize = false -- 637
		end -- 637
		if not isActive() then -- 637
			return -- 638
		end -- 638
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 638
			transitionRevision = transitionRevision + 1 -- 641
			transitioning = false -- 642
		end -- 642
		catalogStatusView = nil -- 644
		cardRef = reference() -- 645
		mouthMask = reference() -- 646
		launchRef = reference() -- 647
		cableRef = reference() -- 648
		slotRef = reference() -- 649
		infoRef = reference() -- 650
		indexRef = reference() -- 651
		local safeContentWidth = App.safeArea.width - 40 -- 653
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 654
			300, -- 654
			math.floor(safeContentWidth * 0.42) -- 654
		) -- 654
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 655
		local ____createOpen_27 = createOpen -- 656
		if ____createOpen_27 then -- 656
			local ____opt_25 = createInputRef.current -- 656
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 656
		end -- 656
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 656
		local restoreFocus = createInput.isFocused() -- 657
		if keptInput ~= nil then -- 657
			keptInput:removeFromParent(false) -- 658
		end -- 658
		if not keptInput then -- 658
			createInput.unmount() -- 660
			createInputRef = reference() -- 661
		end -- 661
		local createPanelRef = reference() -- 663
		host:removeAllChildren() -- 664
		host.scaleX = App.devicePixelRatio -- 665
		host.scaleY = App.devicePixelRatio -- 666
		local ____App_visualSize_30 = App.visualSize -- 667
		local width = ____App_visualSize_30.width -- 667
		local height = ____App_visualSize_30.height -- 667
		local safe = App.safeArea -- 668
		local left = safe.left -- 669
		local bottom = safe.bottom -- 670
		local usableWidth = safe.width -- 671
		local usableHeight = safe.height -- 672
		local wide = usableWidth >= 760 -- 673
		local compact = not wide and usableHeight < 700 -- 674
		local shortLandscape = wide and usableHeight < 500 -- 675
		local data = entries() -- 677
		index = normalizeFeedIndex(index, #data) -- 678
		local item = current() -- 679
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 680
		rememberCurrent() -- 683
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 684
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 685
		local infoHeight = 132 -- 686
		local bottomSpace = horizontal and 28 or math.max( -- 687
			48, -- 687
			math.min(80, usableHeight * 0.09) -- 687
		) -- 687
		local actionsY = bottom + bottomSpace -- 688
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 689
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 690
		local descriptionY = infoTop - 24 -- 691
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 692
		local coverScale = math.max( -- 693
			0.4, -- 694
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 695
		) -- 695
		local coverWidth = 236 * coverScale -- 697
		local coverHeight = 308 * coverScale -- 698
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 699
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 700
		local restCoverY = coverY + coverHeight / 2 -- 701
		local gestureHintY = bottom + 18 -- 702
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 704
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 705
		local actionHeight = 44 -- 706
		local actionFontSize = math.floor(15 * mobileFontScale) -- 707
		local actionGap = 6 -- 708
		local actionWidth = math.min( -- 709
			106, -- 709
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 709
		) -- 709
		local pages = visibleFeedPages(index, #data, tab) -- 710
		local headerRenderOrder = 1000 -- 711
		local settingsActions = { -- 712
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 713
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 714
			{ -- 715
				tag = "mobile-feed-import", -- 715
				icon = "plus", -- 715
				text = zh and "导入作品包" or "Import package", -- 715
				run = function() return openPackage("add", nil, true) end -- 715
			}, -- 715
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 716
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 717
		} -- 717
		local settingsHeight = 12 + #settingsActions * 48 -- 719
		local function feedInputBlocked() -- 722
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 722
		end -- 722
		local ____toNode_98 = toNode -- 725
		local ____React_createElement_97 = React.createElement -- 725
		local ____array_96 = __TS__SparseArrayNew( -- 725
			"node", -- 725
			{ -- 725
				tag = "mobile-feed-scene", -- 725
				x = -width / 2, -- 725
				y = -height / 2, -- 725
				width = width, -- 725
				height = height, -- 725
				anchorX = 0, -- 725
				anchorY = 0, -- 725
				touchEnabled = true, -- 725
				onTapBegan = function() -- 725
					if feedInputBlocked() then -- 725
						return -- 736
					end -- 736
					cancelGuide() -- 737
					drag = Vec2.zero -- 738
					dragAxis = "none" -- 739
					dragSampleTime = App.runningTime -- 740
					dragVelocityX = 0 -- 741
					local ____opt_35 = cardRef.current -- 741
					if ____opt_35 ~= nil then -- 741
						____opt_35:stopAllActions() -- 742
					end -- 742
					local ____opt_37 = launchRef.current -- 742
					if ____opt_37 ~= nil then -- 742
						____opt_37:stopAllActions() -- 743
					end -- 743
					local ____opt_39 = slotRef.current -- 743
					if ____opt_39 ~= nil then -- 743
						____opt_39:stopAllActions() -- 744
					end -- 744
					local ____opt_41 = cableRef.current -- 744
					if ____opt_41 ~= nil then -- 744
						____opt_41:stopAllActions() -- 745
					end -- 745
					local ____opt_43 = launchRef.current -- 745
					dragStartX = (____opt_43 and ____opt_43.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 746
					local ____opt_45 = cardRef.current -- 746
					dragStartY = ____opt_45 and ____opt_45.y or 0 -- 747
					if indexRef.current then -- 747
						indexRef.current.opacity = 1 -- 748
					end -- 748
				end, -- 735
				onTapMoved = function(touch) -- 735
					if feedInputBlocked() then -- 735
						return -- 751
					end -- 751
					drag = drag:add(touch.delta) -- 752
					local elapsed = App.runningTime - dragSampleTime -- 753
					if elapsed > 0 then -- 753
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 754
					end -- 754
					dragSampleTime = App.runningTime -- 755
					if dragAxis == "none" and math.max( -- 755
						math.abs(drag.x), -- 756
						math.abs(drag.y) -- 756
					) >= 12 then -- 756
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 757
						if dragAxis == "horizontal" and infoRef.current then -- 757
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 758
						end -- 758
					end -- 758
					if not preparing and not transitioning and cardRef.current then -- 758
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 761
						if dragAxis == "horizontal" and slotRef.current then -- 761
							local distance = drag.x + dragStartX / 0.3 -- 763
							local progress = math.max( -- 764
								0, -- 764
								math.min(1, -distance / 115) -- 764
							) -- 764
							slotRef.current.opacity = math.min(1, progress * 2) -- 765
							slotRef.current.x = left - 220 + progress * 190 -- 766
							if launchRef.current then -- 766
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 768
									distance * 0.3, -- 768
									42, -- 768
									math.max(0, width - 70 - coverX - coverWidth) -- 768
								)) -- 768
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 769
								local ____launchRef_current_48 = launchRef.current -- 770
								local ____temp_47 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 770
								launchRef.current.scaleY = ____temp_47 -- 770
								____launchRef_current_48.scaleX = ____temp_47 -- 770
								slotRef.current.y = launchRef.current.y - 140 -- 771
								local cable = cableRef.current -- 772
								if cable then -- 772
									local reach = math.max( -- 774
										0, -- 774
										math.min(1, distance / 115) -- 774
									) -- 774
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 775
									cable.opacity = reach -- 776
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 777
								end -- 777
							end -- 777
						end -- 777
						cardRef.current.position = offset -- 781
					end -- 781
				end, -- 750
				onTapEnded = function() -- 750
					if feedInputBlocked() then -- 750
						return -- 785
					end -- 785
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 786
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 786
						lastTapTime = -1 -- 788
						commit("remix") -- 789
						return -- 790
					end -- 790
					lastTapTime = isTap and App.runningTime or -1 -- 792
					local action = resolveFeedGesture( -- 793
						dragAxis == "horizontal" and drag.x or 0, -- 794
						dragAxis == "vertical" and drag.y or 0, -- 795
						usableWidth, -- 796
						usableHeight, -- 797
						false, -- 798
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 799
					) -- 799
					drag = Vec2.zero -- 801
					dragAxis = "none" -- 802
					if indexRef.current then -- 802
						indexRef.current.opacity = 1 -- 803
					end -- 803
					if action == "remix" then -- 803
						local cable = cableRef.current -- 805
						local card = launchRef.current -- 805
						local item = current() -- 805
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 805
							transitioning = "remix" -- 807
							transitionRevision = transitionRevision + 1 -- 808
							local revision = transitionRevision -- 808
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 809
							cable:perform(Spawn( -- 810
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 810
								Opacity(0.12, cable.opacity, 1) -- 810
							)) -- 810
							thread(function() -- 811
								sleep(0.24) -- 812
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 812
									return -- 813
								end -- 813
								App:vibrate(0.012) -- 814
								sleep(0.12) -- 815
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 815
									return -- 816
								end -- 816
								transitioning = false -- 817
								render() -- 818
								activate("remix", item) -- 819
							end) -- 811
							return -- 821
						end -- 821
					end -- 821
					if action ~= "play" then -- 821
						local duration = App.reducedMotion and 0 or 0.23 -- 825
						local slot = slotRef.current -- 826
						local launch = launchRef.current -- 827
						local info = infoRef.current -- 828
						local cable = cableRef.current -- 829
						if cable then -- 829
							cable:perform(Spawn( -- 830
								Opacity(duration, cable.opacity, 0), -- 830
								Move( -- 830
									duration, -- 830
									cable.position, -- 830
									Vec2(width + 8, cable.y), -- 830
									Ease.OutCubic -- 830
								) -- 830
							)) -- 830
						end -- 830
						if slot then -- 830
							slot:perform(Spawn( -- 832
								Opacity(duration, slot.opacity, 0), -- 833
								Move( -- 833
									duration, -- 833
									slot.position, -- 833
									Vec2(left - 220, slot.y), -- 833
									Ease.OutCubic -- 833
								) -- 833
							)) -- 833
						end -- 833
						if launch then -- 833
							launch:perform(Spawn( -- 836
								Move( -- 838
									duration, -- 838
									launch.position, -- 838
									Vec2(coverX + coverWidth / 2, restCoverY), -- 838
									Ease.OutCubic -- 838
								), -- 838
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 839
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 840
							)) -- 840
						end -- 840
						if info then -- 840
							info:perform(Opacity(duration, info.opacity, 1)) -- 843
						end -- 843
					end -- 843
					if action == "none" and cardRef.current then -- 843
						local card = cardRef.current -- 846
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 847
					end -- 847
					commit(action) -- 849
				end, -- 784
				onMouseWheel = function(delta) -- 784
					if feedInputBlocked() then -- 784
						return -- 852
					end -- 852
					cancelGuide() -- 853
					commit(delta.y > 0 and "previous" or "next") -- 854
				end -- 851
			}, -- 851
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 851
			React.createElement( -- 851
				"node", -- 851
				{ -- 851
					order = 1, -- 851
					tag = "mobile-feed-slot", -- 851
					ref = slotRef, -- 851
					x = left - 220, -- 851
					y = coverY + (coverHeight - 280) / 2, -- 851
					opacity = 0 -- 851
				}, -- 851
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 851
			), -- 851
			React.createElement( -- 851
				"node", -- 851
				{ -- 851
					tag = "mobile-feed-remix-cable", -- 851
					ref = cableRef, -- 851
					x = width + 8, -- 851
					y = coverY + coverHeight / 2, -- 851
					opacity = 0, -- 851
					order = 3 -- 851
				}, -- 851
				React.createElement(RoundedSurface, { -- 851
					x = 0, -- 851
					y = -32, -- 851
					width = 16, -- 851
					height = 64, -- 851
					radius = 3, -- 851
					fillColor = 4280695863, -- 851
					borderWidth = goTheme.borderWidth, -- 851
					borderColor = 4285895812 -- 851
				}), -- 851
				React.createElement( -- 851
					"draw-node", -- 851
					{onMount = function(board) -- 851
						do -- 851
							local pin = 0 -- 864
							while pin < 8 do -- 864
								local lane = pin - 3.5 -- 865
								local y = lane * 7 -- 866
								local endY = lane * 14 -- 867
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 868
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 869
								board:drawPolyline( -- 870
									{ -- 870
										Vec2(10, y), -- 870
										Vec2(bend, y), -- 870
										Vec2( -- 870
											bend + math.abs(endY - y), -- 870
											endY -- 870
										), -- 870
										Vec2(width + 8, endY) -- 870
									}, -- 870
									1.15, -- 870
									copper, -- 870
									false -- 870
								) -- 870
								board:drawSegment( -- 871
									Vec2(-2, y), -- 871
									Vec2(8, y), -- 871
									1.9, -- 871
									Color(goTheme.brand) -- 871
								) -- 871
								local via = Vec2( -- 872
									bend + math.abs(endY - y), -- 872
									endY -- 872
								) -- 872
								board:drawDot(via, 2.6, copper) -- 873
								board:drawDot( -- 874
									via, -- 874
									1.1, -- 874
									Color(goTheme.panel) -- 874
								) -- 874
								pin = pin + 1 -- 864
							end -- 864
						end -- 864
					end} -- 863
				) -- 863
			) -- 863
		) -- 863
		local ____React_createElement_94 = React.createElement -- 863
		local ____array_93 = __TS__SparseArrayNew( -- 863
			"node", -- 863
			{visible = not projectIndexOpen, order = 2}, -- 863
			React.createElement( -- 863
				"node", -- 863
				{ -- 863
					order = 100, -- 863
					width = width, -- 863
					height = height, -- 863
					anchorX = 0, -- 863
					anchorY = 0, -- 863
					touchEnabled = true, -- 863
					swallowTouches = false, -- 863
					onTapFilter = function(touch) -- 863
						touch.enabled = false -- 888
						cancelGuide() -- 889
					end -- 887
				} -- 887
			) -- 887
		) -- 887
		local ____createOpen_67 -- 892
		if createOpen then -- 892
			____createOpen_67 = nil -- 892
		else -- 892
			local ____temp_66 -- 892
			if item ~= nil then -- 892
				local ____React_createElement_65 = React.createElement -- 892
				local ____temp_64 = { -- 892
					width = width, -- 892
					height = height, -- 892
					anchorX = 0, -- 892
					anchorY = 0, -- 892
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 892
				} -- 892
				local ____React_createElement_63 = React.createElement -- 892
				local ____temp_61 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 892
				local ____TS__ArrayMap_result_62 = __TS__ArrayMap( -- 901
					pages, -- 901
					function(____, page) -- 901
						local entry = data[page.index + 1] -- 902
						local activePage = page.offset == 0 -- 903
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 904
						local authorRef = reference() -- 905
						local ____React_createElement_59 = React.createElement -- 905
						local ____temp_57 = {y = -page.offset * usableHeight} -- 905
						local ____React_createElement_result_58 = React.createElement( -- 905
							"clip-node", -- 905
							{stencil = React.createElement( -- 905
								"node", -- 905
								{ref = activePage and mouthMask or nil}, -- 905
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 905
							)}, -- 905
							React.createElement( -- 905
								"node", -- 905
								{ -- 905
									tag = activePage and "mobile-feed-cartridge" or nil, -- 905
									ref = activePage and launchRef or nil, -- 905
									x = coverX + coverWidth / 2, -- 905
									y = coverY + coverHeight / 2, -- 905
									width = coverWidth, -- 905
									height = coverHeight, -- 905
									anchorX = 0.5, -- 905
									anchorY = 0.5 -- 905
								}, -- 905
								React.createElement(Cartridge, { -- 905
									entry = entry, -- 905
									x = 0, -- 905
									y = 0, -- 905
									width = coverWidth, -- 905
									height = coverHeight -- 905
								}) -- 905
							) -- 905
						) -- 905
						local ____temp_49 -- 922
						if #data > 0 then -- 922
							____temp_49 = React.createElement( -- 922
								"node", -- 922
								{ -- 922
									tag = activePage and "mobile-feed-index" or nil, -- 922
									ref = activePage and indexRef or nil, -- 922
									x = coverX + coverWidth / 2 - 40, -- 922
									y = horizontal and coverY - 26 or infoTop + 28, -- 922
									width = 80, -- 922
									height = 24, -- 922
									anchorX = 0, -- 922
									anchorY = 0, -- 922
									touchEnabled = activePage, -- 922
									swallowTouches = true, -- 922
									onMount = pressFeedback, -- 922
									onTapped = openProjectIndex -- 922
								}, -- 922
								React.createElement( -- 922
									"label", -- 922
									{ -- 922
										x = 40, -- 922
										y = 12, -- 922
										fontName = fontName, -- 922
										fontSize = 10, -- 922
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 922
										color3 = goTheme.muted -- 922
									} -- 922
								) -- 922
							) -- 922
						else -- 922
							____temp_49 = nil -- 946
						end -- 946
						local ____React_createElement_56 = React.createElement -- 946
						local ____array_55 = __TS__SparseArrayNew( -- 946
							"node", -- 946
							{ref = activePage and infoRef or nil}, -- 946
							React.createElement( -- 946
								"label", -- 946
								{ -- 946
									tag = activePage and "mobile-feed-current-title" or nil, -- 946
									x = infoX, -- 946
									y = infoTop, -- 946
									anchorX = 0, -- 946
									fontName = goTheme.headingFont, -- 946
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 946
									text = conciseDescription( -- 946
										displayTitle, -- 955
										math.floor(infoWidth / 24) -- 955
									), -- 955
									textWidth = -1, -- 955
									color3 = goTheme.text, -- 955
									alignment = "Left" -- 955
								} -- 955
							), -- 955
							React.createElement( -- 955
								Description, -- 960
								{ -- 960
									text = entry.description or "", -- 960
									x = infoX, -- 960
									y = descriptionY, -- 960
									width = infoWidth, -- 960
									active = activePage, -- 960
									onExpand = function(expanded, extraHeight) -- 960
										if not activePage then -- 960
											return -- 967
										end -- 967
										local offset = expanded and extraHeight or 0 -- 968
										local duration = App.reducedMotion and 0 or 0.26 -- 969
										local info = infoRef.current -- 970
										local author = authorRef.current -- 971
										local count = indexRef.current -- 972
										local cart = launchRef.current -- 973
										if info then -- 973
											info:perform(Move( -- 974
												duration, -- 974
												info.position, -- 974
												Vec2(0, offset), -- 974
												Ease.OutCubic -- 974
											)) -- 974
										end -- 974
										if author then -- 974
											author:perform(Move( -- 976
												duration, -- 978
												author.position, -- 979
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 980
												Ease.OutCubic -- 981
											)) -- 981
										end -- 981
										if not horizontal then -- 981
											restCoverY = coverY + coverHeight / 2 + offset -- 985
											if cart then -- 985
												cart:perform(Move( -- 986
													duration, -- 986
													cart.position, -- 986
													Vec2(cart.x, restCoverY), -- 986
													Ease.OutCubic -- 986
												)) -- 986
											end -- 986
											if count then -- 986
												count:perform(Move( -- 987
													duration, -- 987
													count.position, -- 987
													Vec2(count.x, infoTop + 28 + offset), -- 987
													Ease.OutCubic -- 987
												)) -- 987
											end -- 987
										end -- 987
									end -- 966
								} -- 966
							) -- 966
						) -- 966
						local ____React_createElement_54 = React.createElement -- 966
						local ____temp_53 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 966
						local ____temp_50 -- 992
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 992
							____temp_50 = React.createElement( -- 992
								"node", -- 992
								nil, -- 992
								React.createElement( -- 992
									"draw-node", -- 992
									{x = 13, y = 22}, -- 992
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 992
								), -- 992
								React.createElement("label", { -- 992
									x = 13, -- 992
									y = 22, -- 992
									fontName = fontName, -- 992
									fontSize = 13, -- 992
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 992
									color3 = 16777215 -- 992
								}), -- 992
								React.createElement( -- 992
									"label", -- 992
									{ -- 992
										x = 36, -- 992
										y = 22, -- 992
										anchorX = 0, -- 992
										fontName = fontName, -- 992
										fontSize = 14, -- 992
										text = conciseDescription( -- 992
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1000
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1000
										), -- 1000
										color3 = goTheme.text, -- 1000
										alignment = "Left" -- 1000
									} -- 1000
								) -- 1000
							) -- 1000
						else -- 1000
							____temp_50 = nil -- 1003
						end -- 1003
						local ____temp_51 -- 1004
						if activePage and canManage then -- 1004
							____temp_51 = React.createElement(MobileButton, { -- 1004
								tag = "mobile-feed-manage", -- 1004
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1004
								y = 0, -- 1004
								width = actionWidth, -- 1004
								height = actionHeight, -- 1004
								fontSize = actionFontSize, -- 1004
								text = zh and "管理" or "Manage", -- 1004
								disabled = preparing or transitioning ~= false, -- 1004
								onTapped = openManagement -- 1004
							}) -- 1004
						else -- 1004
							____temp_51 = nil -- 1008
						end -- 1008
						local ____temp_52 -- 1009
						if not entry.webPlayUrl or entry.sourceUrl then -- 1009
							____temp_52 = React.createElement( -- 1009
								MobileButton, -- 1010
								{ -- 1010
									tag = activePage and "mobile-feed-remix" or nil, -- 1010
									x = infoWidth - 2 * actionWidth - actionGap, -- 1010
									y = 0, -- 1010
									width = actionWidth, -- 1010
									height = actionHeight, -- 1010
									fontSize = actionFontSize, -- 1010
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1010
									disabled = not activePage or preparing or transitioning ~= false, -- 1010
									onTapped = function() return commit("remix") end -- 1010
								} -- 1010
							) -- 1010
						else -- 1010
							____temp_52 = nil -- 1021
						end -- 1021
						__TS__SparseArrayPush( -- 1021
							____array_55, -- 1021
							____React_createElement_54( -- 1021
								"node", -- 1021
								____temp_53, -- 1021
								____temp_50, -- 1021
								____temp_51, -- 1021
								____temp_52, -- 1021
								React.createElement( -- 1021
									MobileButton, -- 1022
									{ -- 1022
										tag = activePage and "mobile-feed-play" or nil, -- 1022
										x = infoWidth - actionWidth, -- 1022
										y = 0, -- 1022
										width = actionWidth, -- 1022
										height = actionHeight, -- 1022
										fontSize = actionFontSize, -- 1022
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 1022
										primary = true, -- 1022
										disabled = not activePage or preparing or transitioning ~= false, -- 1022
										onTapped = function() return commit("play") end -- 1022
									} -- 1022
								) -- 1022
							) -- 1022
						) -- 1022
						return ____React_createElement_59( -- 906
							"node", -- 906
							____temp_57, -- 906
							____React_createElement_result_58, -- 906
							____temp_49, -- 906
							____React_createElement_56(__TS__SparseArraySpread(____array_55)) -- 906
						) -- 906
					end -- 901
				) -- 901
				local ____temp_60 -- 1039
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1039
					____temp_60 = React.createElement("label", { -- 1039
						x = infoX, -- 1039
						y = gestureHintY, -- 1039
						anchorX = 0, -- 1039
						fontName = fontName, -- 1039
						fontSize = 11, -- 1039
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 1039
						textWidth = infoWidth, -- 1039
						alignment = "Left", -- 1039
						color3 = goTheme.muted -- 1039
					}) -- 1039
				else -- 1039
					____temp_60 = nil -- 1058
				end -- 1058
				____temp_66 = ____React_createElement_65( -- 892
					"clip-node", -- 892
					____temp_64, -- 892
					____React_createElement_63("node", ____temp_61, ____TS__ArrayMap_result_62, ____temp_60) -- 892
				) -- 892
			else -- 892
				____temp_66 = React.createElement( -- 1061
					"node", -- 1061
					nil, -- 1061
					React.createElement("label", { -- 1061
						x = left + usableWidth / 2, -- 1061
						y = bottom + usableHeight / 2 + 20, -- 1061
						fontName = fontName, -- 1061
						fontSize = 22, -- 1061
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1061
						color3 = goTheme.text -- 1061
					}), -- 1061
					React.createElement("label", { -- 1061
						x = left + usableWidth / 2, -- 1061
						y = bottom + usableHeight / 2 - 28, -- 1061
						fontName = fontName, -- 1061
						fontSize = 14, -- 1061
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1061
						textWidth = usableWidth - 48, -- 1061
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1061
					}) -- 1061
				) -- 1061
			end -- 1061
			____createOpen_67 = ____temp_66 -- 892
		end -- 892
		__TS__SparseArrayPush(____array_93, ____createOpen_67) -- 892
		local ____temp_68 -- 1082
		if not createOpen and item == nil and tab == "local" then -- 1082
			____temp_68 = React.createElement( -- 1082
				"node", -- 1082
				nil, -- 1082
				React.createElement(MobileButton, { -- 1082
					tag = "mobile-empty-new", -- 1082
					x = left + 20, -- 1082
					y = bottom + 24, -- 1082
					width = (usableWidth - 52) / 2, -- 1082
					text = zh and "新建作品" or "New game", -- 1082
					onTapped = openCreate -- 1082
				}), -- 1082
				React.createElement( -- 1082
					MobileButton, -- 1092
					{ -- 1092
						tag = "mobile-empty-import", -- 1092
						x = left + 32 + (usableWidth - 52) / 2, -- 1092
						y = bottom + 24, -- 1092
						width = (usableWidth - 52) / 2, -- 1092
						text = zh and "导入作品包" or "Import package", -- 1092
						fontSize = 15, -- 1092
						primary = true, -- 1092
						onTapped = function() return openPackage("add", nil, true) end -- 1092
					} -- 1092
				) -- 1092
			) -- 1092
		else -- 1092
			____temp_68 = nil -- 1103
		end -- 1103
		__TS__SparseArrayPush(____array_93, ____temp_68) -- 1103
		local ____temp_69 -- 1104
		if item == nil and tab == "discover" and syncDiscover then -- 1104
			____temp_69 = React.createElement( -- 1104
				MobileButton, -- 1105
				{ -- 1105
					tag = "mobile-feed-empty-index", -- 1105
					x = left + (usableWidth - 160) / 2, -- 1105
					y = bottom + 24, -- 1105
					width = 160, -- 1105
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1105
					onTapped = function() -- 1105
						if discoverError ~= "" then -- 1105
							refreshDiscover(true) -- 1111
						else -- 1111
							openProjectIndex() -- 1111
						end -- 1111
					end -- 1111
				} -- 1111
			) -- 1111
		else -- 1111
			____temp_69 = nil -- 1113
		end -- 1113
		__TS__SparseArrayPush(____array_93, ____temp_69) -- 1113
		local ____React_createElement_74 = React.createElement -- 1113
		local ____array_73 = __TS__SparseArrayNew( -- 1113
			"node", -- 1113
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1113
			React.createElement(RoundedSurface, { -- 1113
				x = 0, -- 1113
				y = bottom + usableHeight - 76, -- 1113
				width = width, -- 1113
				height = height - bottom - usableHeight + 76, -- 1113
				radius = 0, -- 1113
				fillColor = goTheme.backgroundTop -- 1113
			}) -- 1113
		) -- 1113
		local ____settingsOpen_70 -- 1123
		if settingsOpen then -- 1123
			____settingsOpen_70 = React.createElement("node", { -- 1123
				width = width, -- 1123
				height = height, -- 1123
				anchorX = 0, -- 1123
				anchorY = 0, -- 1123
				touchEnabled = true, -- 1123
				swallowTouches = true, -- 1123
				onTapped = closeSettings -- 1123
			}) -- 1123
		else -- 1123
			____settingsOpen_70 = nil -- 1133
		end -- 1133
		__TS__SparseArrayPush( -- 1133
			____array_73, -- 1133
			____settingsOpen_70, -- 1133
			React.createElement( -- 1133
				"node", -- 1133
				{ -- 1133
					tag = "mobile-feed-scene-toggle", -- 1133
					x = left + 20, -- 1133
					y = bottom + usableHeight - 58, -- 1133
					width = 140, -- 1133
					height = 40, -- 1133
					anchorX = 0, -- 1133
					anchorY = 0, -- 1133
					touchEnabled = not preparing and not transitioning, -- 1133
					swallowTouches = true, -- 1133
					onMount = pressFeedback, -- 1133
					onTapped = function() -- 1133
						____local = getLocalEntries() -- 1146
						setTab(tab == "local" and "discover" or "local") -- 1147
					end -- 1145
				}, -- 1145
				React.createElement( -- 1145
					"node", -- 1145
					{ref = swapRef, x = 8, y = 20}, -- 1145
					React.createElement(GoIcon, { -- 1145
						name = "swap", -- 1145
						x = -8, -- 1145
						y = -8, -- 1145
						size = 16, -- 1145
						color = goTheme.brand -- 1145
					}) -- 1145
				), -- 1145
				React.createElement("label", { -- 1145
					x = 27, -- 1145
					y = 20, -- 1145
					anchorX = 0, -- 1145
					fontName = goTheme.headingFont, -- 1145
					fontSize = 17, -- 1145
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1145
					color3 = goTheme.text, -- 1145
					alignment = "Left" -- 1145
				}), -- 1145
				React.createElement("label", { -- 1145
					x = zh and 76 or 104, -- 1145
					y = 20, -- 1145
					anchorX = 0, -- 1145
					fontName = fontName, -- 1145
					fontSize = 11, -- 1145
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1145
					color3 = goTheme.muted, -- 1145
					alignment = "Left" -- 1145
				}) -- 1145
			) -- 1145
		) -- 1145
		local ____options_createProject_71 -- 1174
		if options.createProject then -- 1174
			____options_createProject_71 = React.createElement(MobileNewButton, { -- 1174
				tag = "mobile-feed-create", -- 1174
				x = left + usableWidth - 140, -- 1174
				y = bottom + usableHeight - 54, -- 1174
				text = zh and "制造" or "Create", -- 1174
				onTapped = openCreate -- 1174
			}) -- 1174
		else -- 1174
			____options_createProject_71 = nil -- 1182
		end -- 1182
		__TS__SparseArrayPush( -- 1182
			____array_73, -- 1182
			____options_createProject_71, -- 1182
			React.createElement( -- 1182
				"node", -- 1182
				{ -- 1182
					onMount = pressFeedback, -- 1182
					tag = "mobile-feed-settings", -- 1182
					x = left + usableWidth - 52, -- 1182
					y = bottom + usableHeight - 56, -- 1182
					width = 36, -- 1182
					height = 36, -- 1182
					anchorX = 0, -- 1182
					anchorY = 0, -- 1182
					touchEnabled = not preparing and not transitioning, -- 1182
					swallowTouches = true, -- 1182
					onTapped = function() -- 1182
						cancelGuide() -- 1195
						if settingsOpen then -- 1195
							closeSettings() -- 1196
						else -- 1196
							settingsOpen = true -- 1198
							render() -- 1199
						end -- 1199
					end -- 1194
				}, -- 1194
				React.createElement( -- 1194
					"node", -- 1194
					{ -- 1194
						ref = gearRef, -- 1194
						x = 18, -- 1194
						y = 18, -- 1194
						onMount = function(node) -- 1194
							if settingsOpen and not App.reducedMotion then -- 1194
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1208
							end -- 1208
						end -- 1207
					}, -- 1207
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1207
				) -- 1207
			) -- 1207
		) -- 1207
		local ____settingsOpen_72 -- 1214
		if settingsOpen then -- 1214
			____settingsOpen_72 = React.createElement( -- 1214
				"node", -- 1214
				{ -- 1214
					ref = menuRef, -- 1214
					tag = "mobile-feed-settings-menu", -- 1214
					x = left + usableWidth - 20, -- 1214
					y = bottom + usableHeight - 64, -- 1214
					width = 174, -- 1214
					height = settingsHeight, -- 1214
					anchorX = 1, -- 1214
					anchorY = 1, -- 1214
					onMount = function(node) return node:perform(Spawn( -- 1214
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1227
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1228
					)) end -- 1228
				}, -- 1228
				React.createElement(RoundedSurface, { -- 1228
					width = 174, -- 1228
					height = settingsHeight, -- 1228
					radius = 12, -- 1228
					fillColor = goTheme.panel, -- 1228
					borderWidth = goTheme.borderWidth, -- 1228
					borderColor = goTheme.border, -- 1228
					shadow = true -- 1228
				}), -- 1228
				__TS__ArrayMap( -- 1242
					settingsActions, -- 1242
					function(____, action, i) return React.createElement( -- 1242
						"node", -- 1242
						{ -- 1242
							tag = action.tag, -- 1242
							x = 6, -- 1242
							y = settingsHeight - 48 * (i + 1), -- 1242
							width = 162, -- 1242
							height = 42, -- 1242
							anchorX = 0, -- 1242
							anchorY = 0, -- 1242
							touchEnabled = true, -- 1242
							swallowTouches = true, -- 1242
							onMount = pressFeedback, -- 1242
							onTapped = function() -- 1242
								settingsOpen = false -- 1247
								render() -- 1248
								action.run() -- 1249
							end -- 1246
						}, -- 1246
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1246
						React.createElement("label", { -- 1246
							x = 38, -- 1246
							y = 21, -- 1246
							anchorX = 0, -- 1246
							fontName = fontName, -- 1246
							fontSize = 13, -- 1246
							text = action.text, -- 1246
							color3 = goTheme.text, -- 1246
							alignment = "Left" -- 1246
						}) -- 1246
					) end -- 1246
				) -- 1246
			) -- 1246
		else -- 1246
			____settingsOpen_72 = nil -- 1257
		end -- 1257
		__TS__SparseArrayPush(____array_73, ____settingsOpen_72) -- 1257
		__TS__SparseArrayPush( -- 1257
			____array_93, -- 1257
			____React_createElement_74(__TS__SparseArraySpread(____array_73)) -- 1257
		) -- 1257
		local ____temp_76 -- 1260
		if managementOpen and canManage and item then -- 1260
			____temp_76 = (function() -- 1260
				local menuWidth = math.min(208, infoWidth) -- 1261
				local ____array_75 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1261
					tag = "mobile-feed-share", -- 1263
					text = zh and "分享作品" or "Share game", -- 1263
					action = function() -- 1263
						closeManagement() -- 1263
						openPackage("share") -- 1263
					end -- 1263
				}}) or ({}))) -- 1263
				__TS__SparseArrayPush( -- 1263
					____array_75, -- 1263
					table.unpack(canSync and ({{ -- 1264
						tag = "mobile-feed-sync", -- 1264
						text = zh and "同步上游" or "Sync upstream", -- 1264
						action = function() -- 1264
							managementOpen = false -- 1264
							synchronize(item, false) -- 1264
						end -- 1264
					}}) or ({})) -- 1264
				) -- 1264
				local actions = {__TS__SparseArraySpread(____array_75)} -- 1262
				local menuPadding = 12 -- 1266
				local actionGap = 8 -- 1267
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1268
				return React.createElement( -- 1269
					"node", -- 1269
					{ -- 1269
						tag = "mobile-feed-management-menu", -- 1269
						order = 1500, -- 1269
						renderOrder = 1500, -- 1269
						renderGroup = true, -- 1269
						width = width, -- 1269
						height = height, -- 1269
						anchorX = 0, -- 1269
						anchorY = 0, -- 1269
						touchEnabled = true, -- 1269
						swallowTouches = true, -- 1269
						onTapped = closeManagement -- 1269
					}, -- 1269
					React.createElement( -- 1269
						"draw-node", -- 1269
						{x = width / 2, y = height / 2}, -- 1269
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1269
					), -- 1269
					React.createElement( -- 1269
						"node", -- 1269
						{ -- 1269
							x = infoX + infoWidth - menuWidth, -- 1269
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1269
							width = menuWidth, -- 1269
							height = menuHeight, -- 1269
							anchorX = 0, -- 1269
							anchorY = 0, -- 1269
							touchEnabled = true, -- 1269
							swallowTouches = true -- 1269
						}, -- 1269
						React.createElement( -- 1269
							"draw-node", -- 1269
							{renderOrder = 1}, -- 1269
							React.createElement( -- 1269
								"polygon-shape", -- 1269
								{ -- 1269
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1269
									fillColor = colors.panelRaised, -- 1269
									borderWidth = goTheme.borderWidth / 2, -- 1269
									borderColor = colors.border -- 1269
								} -- 1269
							) -- 1269
						), -- 1269
						__TS__ArrayMap( -- 1275
							actions, -- 1275
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1275
								key = action.tag, -- 1275
								tag = action.tag, -- 1275
								x = menuPadding, -- 1275
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1275
								width = menuWidth - menuPadding * 2, -- 1275
								text = action.text, -- 1275
								fontSize = 15, -- 1275
								onTapped = action.action -- 1275
							}) end -- 1275
						) -- 1275
					) -- 1275
				) -- 1275
			end)() -- 1260
		else -- 1260
			____temp_76 = nil -- 1280
		end -- 1280
		__TS__SparseArrayPush(____array_93, ____temp_76) -- 1280
		local ____syncConfirmation_77 -- 1281
		if syncConfirmation then -- 1281
			____syncConfirmation_77 = React.createElement( -- 1281
				"node", -- 1281
				{ -- 1281
					tag = "mobile-feed-sync-confirmation", -- 1281
					order = 2000, -- 1281
					renderOrder = 2000, -- 1281
					renderGroup = true, -- 1281
					width = width, -- 1281
					height = height, -- 1281
					anchorX = 0, -- 1281
					anchorY = 0, -- 1281
					touchEnabled = true, -- 1281
					swallowTouches = true, -- 1281
					onTapped = function() -- 1281
					end -- 1282
				}, -- 1282
				React.createElement( -- 1282
					"draw-node", -- 1282
					nil, -- 1282
					React.createElement("rect-shape", { -- 1282
						centerX = width / 2, -- 1282
						centerY = height / 2, -- 1282
						width = width, -- 1282
						height = height, -- 1282
						fillColor = 3490318859 -- 1282
					}) -- 1282
				), -- 1282
				React.createElement( -- 1282
					"node", -- 1282
					{ -- 1282
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1282
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1282
						width = math.min(440, usableWidth - 24), -- 1282
						height = math.min(310, usableHeight - 24), -- 1282
						anchorX = 0, -- 1282
						anchorY = 0 -- 1282
					}, -- 1282
					React.createElement( -- 1282
						"draw-node", -- 1282
						{renderOrder = 1}, -- 1282
						React.createElement( -- 1282
							"polygon-shape", -- 1282
							{ -- 1282
								verts = roundedRectVerts( -- 1282
									math.min(440, usableWidth - 24), -- 1286
									math.min(310, usableHeight - 24), -- 1286
									24 -- 1286
								), -- 1286
								fillColor = goTheme.panel, -- 1286
								borderWidth = goTheme.borderWidth / 2, -- 1286
								borderColor = goTheme.border -- 1286
							} -- 1286
						) -- 1286
					), -- 1286
					React.createElement( -- 1286
						"label", -- 1286
						{ -- 1286
							x = 20, -- 1286
							y = math.min(310, usableHeight - 24) - 32, -- 1286
							anchorX = 0, -- 1286
							fontName = fontName, -- 1286
							fontSize = 20, -- 1286
							color3 = goTheme.text, -- 1286
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1286
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1286
							alignment = "Left", -- 1286
							renderOrder = 2 -- 1286
						} -- 1286
					), -- 1286
					React.createElement( -- 1286
						"label", -- 1286
						{ -- 1286
							x = 20, -- 1286
							y = math.min(310, usableHeight - 24) - 82, -- 1286
							anchorX = 0, -- 1286
							fontName = fontName, -- 1286
							fontSize = 13, -- 1286
							color3 = goTheme.muted, -- 1286
							text = conciseDescription(syncFailure, 90), -- 1286
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1286
							alignment = "Left", -- 1286
							renderOrder = 2 -- 1286
						} -- 1286
					), -- 1286
					React.createElement( -- 1286
						"label", -- 1286
						{ -- 1286
							x = 20, -- 1286
							y = math.min(310, usableHeight - 24) - 158, -- 1286
							anchorX = 0, -- 1286
							fontName = fontName, -- 1286
							fontSize = 14, -- 1286
							color3 = goTheme.danger, -- 1286
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1286
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1286
							alignment = "Left", -- 1286
							renderOrder = 2 -- 1286
						} -- 1286
					), -- 1286
					React.createElement( -- 1286
						OverlayActionButton, -- 1295
						{ -- 1295
							tag = "mobile-feed-sync-cancel", -- 1295
							x = 20, -- 1295
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1295
							text = zh and "保留本地" or "Keep local", -- 1295
							onTapped = dismissSyncConfirmation -- 1295
						} -- 1295
					), -- 1295
					React.createElement( -- 1295
						OverlayActionButton, -- 1297
						{ -- 1297
							tag = "mobile-feed-sync-force", -- 1297
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1297
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1297
							text = zh and "强制同步" or "Force sync", -- 1297
							danger = true, -- 1297
							onTapped = function() -- 1297
								if syncConfirmation then -- 1297
									synchronize(syncConfirmation, true) -- 1298
								end -- 1298
							end -- 1298
						} -- 1298
					) -- 1298
				) -- 1298
			) -- 1298
		else -- 1298
			____syncConfirmation_77 = nil -- 1300
		end -- 1300
		__TS__SparseArrayPush(____array_93, ____syncConfirmation_77) -- 1300
		local ____preparing_84 -- 1301
		if preparing then -- 1301
			local ____React_createElement_83 = React.createElement -- 1301
			local ____array_82 = __TS__SparseArrayNew( -- 1301
				"node", -- 1301
				{ -- 1301
					tag = "mobile-feed-download", -- 1301
					order = 2000, -- 1301
					width = width, -- 1301
					height = height, -- 1301
					anchorX = 0, -- 1301
					anchorY = 0, -- 1301
					touchEnabled = true, -- 1301
					swallowTouches = true -- 1301
				}, -- 1301
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1301
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1301
				React.createElement("label", { -- 1301
					x = width / 2, -- 1301
					y = height / 2 + 12, -- 1301
					fontName = fontName, -- 1301
					fontSize = 16, -- 1301
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1301
					color3 = goTheme.text -- 1301
				}) -- 1301
			) -- 1301
			local ____React_createElement_81 = React.createElement -- 1301
			local ____temp_79 = {tag = "mobile-feed-download-track"} -- 1301
			local ____React_createElement_result_80 = React.createElement(RoundedSurface, { -- 1301
				x = width / 2 - 100, -- 1301
				y = height / 2 - 24, -- 1301
				width = 200, -- 1301
				height = 5, -- 1301
				radius = 2.5, -- 1301
				fillColor = goTheme.border -- 1301
			}) -- 1301
			local ____temp_78 -- 1323
			if prepareProgress > 0 then -- 1323
				____temp_78 = React.createElement(RoundedSurface, { -- 1323
					x = width / 2 - 100, -- 1323
					y = height / 2 - 24, -- 1323
					width = 200 * prepareProgress, -- 1323
					height = 5, -- 1323
					radius = 2.5, -- 1323
					fillColor = goTheme.brand -- 1323
				}) -- 1323
			else -- 1323
				____temp_78 = nil -- 1332
			end -- 1332
			__TS__SparseArrayPush( -- 1332
				____array_82, -- 1332
				____React_createElement_81("node", ____temp_79, ____React_createElement_result_80, ____temp_78), -- 1332
				React.createElement( -- 1332
					"label", -- 1332
					{ -- 1332
						tag = "mobile-feed-download-percent", -- 1332
						x = width / 2, -- 1332
						y = height / 2 - 55, -- 1332
						fontName = fontName, -- 1332
						fontSize = 12, -- 1332
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1332
						textWidth = usableWidth - 64, -- 1332
						color3 = goTheme.muted -- 1332
					} -- 1332
				), -- 1332
				React.createElement(MobileButton, { -- 1332
					tag = "mobile-feed-download-cancel", -- 1332
					x = width / 2 - 52, -- 1332
					y = height / 2 - 116, -- 1332
					width = 104, -- 1332
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1332
					danger = true, -- 1332
					disabled = prepareCanceled, -- 1332
					onTapped = cancelPrepare -- 1332
				}) -- 1332
			) -- 1332
			____preparing_84 = ____React_createElement_83(__TS__SparseArraySpread(____array_82)) -- 1301
		else -- 1301
			____preparing_84 = nil -- 1348
		end -- 1348
		__TS__SparseArrayPush(____array_93, ____preparing_84) -- 1348
		local ____createOpen_92 -- 1349
		if createOpen then -- 1349
			____createOpen_92 = (function() -- 1350
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1351
				local sheetWidth = usableWidth -- 1352
				local contentWidth = sheetWidth - 40 -- 1353
				local actionGap = 12 -- 1354
				local actionsWidth = shortLandscape and math.min( -- 1355
					300, -- 1355
					math.floor(contentWidth * 0.42) -- 1355
				) or contentWidth -- 1355
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1356
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1357
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1358
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1359
				local ____React_createElement_91 = React.createElement -- 1359
				local ____array_90 = __TS__SparseArrayNew( -- 1359
					"node", -- 1359
					{ -- 1359
						tag = "mobile-project-create-sheet", -- 1359
						order = 10000, -- 1359
						width = width, -- 1359
						height = height, -- 1359
						anchorX = 0, -- 1359
						anchorY = 0, -- 1359
						touchEnabled = true, -- 1359
						swallowTouches = true -- 1359
					}, -- 1359
					React.createElement( -- 1359
						"node", -- 1359
						{ -- 1359
							tag = "mobile-project-create-focus-observer", -- 1359
							order = 1000, -- 1359
							width = width, -- 1359
							height = height, -- 1359
							anchorX = 0, -- 1359
							anchorY = 0, -- 1359
							touchEnabled = true, -- 1359
							swallowTouches = false, -- 1359
							swallowMouseWheel = false, -- 1359
							onTapFilter = function(touch) -- 1359
								touch.enabled = false -- 1382
								if not canEditCreate() then -- 1382
									return -- 1383
								end -- 1383
								local input = createInputRef.current -- 1384
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1385
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1386
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1387
								if not inside then -- 1387
									blurCreateInput() -- 1388
								end -- 1388
							end -- 1381
						} -- 1381
					), -- 1381
					React.createElement( -- 1381
						"draw-node", -- 1381
						{ -- 1381
							tag = "mobile-project-create-backdrop", -- 1381
							order = 0, -- 1381
							renderOrder = 0, -- 1381
							x = width / 2, -- 1381
							y = height / 2 -- 1381
						}, -- 1381
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1381
					) -- 1381
				) -- 1381
				local ____React_createElement_89 = React.createElement -- 1381
				local ____array_88 = __TS__SparseArrayNew( -- 1381
					"node", -- 1381
					{ -- 1381
						ref = createPanelRef, -- 1381
						order = 10, -- 1381
						renderOrder = 10, -- 1381
						x = left, -- 1381
						y = bottom, -- 1381
						width = sheetWidth, -- 1381
						height = sheetHeight, -- 1381
						anchorX = 0, -- 1381
						anchorY = 0, -- 1381
						touchEnabled = true, -- 1381
						swallowTouches = true -- 1381
					}, -- 1381
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1381
					React.createElement("label", { -- 1381
						x = 20, -- 1381
						y = sheetHeight - 24, -- 1381
						anchorX = 0, -- 1381
						anchorY = 1, -- 1381
						fontName = fontName, -- 1381
						fontSize = 22, -- 1381
						text = zh and "新建项目" or "New project", -- 1381
						color3 = goTheme.text, -- 1381
						alignment = "Left" -- 1381
					}), -- 1381
					__TS__ArrayMap( -- 1425
						{"typescript", "lua"}, -- 1425
						function(____, language, i) return React.createElement( -- 1425
							MobileChoiceButton, -- 1426
							{ -- 1426
								tag = "mobile-project-create-language-" .. language, -- 1426
								x = 20 + i * 144, -- 1426
								y = sheetHeight - 98, -- 1426
								width = language == "lua" and 84 or 132, -- 1426
								text = language == "lua" and "Lua" or "TypeScript", -- 1426
								selected = createLanguage == language, -- 1426
								renderOrder = 10, -- 1426
								onTapped = function() -- 1426
									if not canEditCreate() then -- 1426
										return -- 1435
									end -- 1435
									blurCreateInput() -- 1436
									createLanguage = language -- 1437
									render() -- 1438
								end -- 1434
							} -- 1434
						) end -- 1434
					), -- 1434
					React.createElement("label", { -- 1434
						x = 20, -- 1434
						y = sheetHeight - 110, -- 1434
						anchorX = 0, -- 1434
						anchorY = 1, -- 1434
						fontName = fontName, -- 1434
						fontSize = 14, -- 1434
						text = zh and "项目名称" or "Project name", -- 1434
						color3 = goTheme.muted, -- 1434
						alignment = "Left" -- 1434
					}) -- 1434
				) -- 1434
				local ____keptInput_87 -- 1453
				if keptInput then -- 1453
					____keptInput_87 = nil -- 1453
				else -- 1453
					____keptInput_87 = React.createElement("node", { -- 1453
						tag = "mobile-project-create-input", -- 1453
						ref = createInputRef, -- 1453
						renderOrder = 10, -- 1453
						x = 20, -- 1453
						y = sheetHeight - createInputTop - createInputHeight, -- 1453
						width = inputWidth, -- 1453
						height = createInputHeight, -- 1453
						anchorX = 0, -- 1453
						anchorY = 0, -- 1453
						onMount = createInput.mount -- 1453
					}) -- 1453
				end -- 1453
				__TS__SparseArrayPush( -- 1453
					____array_88, -- 1453
					____keptInput_87, -- 1453
					React.createElement("label", { -- 1453
						tag = "mobile-project-create-error", -- 1453
						x = 20, -- 1453
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1453
						anchorX = 0, -- 1453
						anchorY = 1, -- 1453
						fontName = fontName, -- 1453
						fontSize = 12, -- 1453
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1453
						textWidth = inputWidth, -- 1453
						alignment = "Left", -- 1453
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1453
					}), -- 1453
					React.createElement(MobileButton, { -- 1453
						tag = "mobile-project-create-cancel", -- 1453
						x = actionX, -- 1453
						y = actionY, -- 1453
						width = cancelWidth, -- 1453
						text = zh and "取消" or "Cancel", -- 1453
						renderOrder = 10, -- 1453
						onTapped = closeCreate -- 1453
					}), -- 1453
					React.createElement( -- 1453
						MobileButton, -- 1495
						{ -- 1495
							tag = "mobile-project-create-submit", -- 1495
							x = actionX + cancelWidth + actionGap, -- 1495
							y = actionY, -- 1495
							width = actionsWidth - cancelWidth - actionGap, -- 1495
							text = zh and "开始制造" or "Start creating", -- 1495
							primary = true, -- 1495
							renderOrder = 10, -- 1495
							onTapped = function() -- 1495
								if not dismissedCreateComposition then -- 1495
									submitCreate() -- 1504
								end -- 1504
								dismissedCreateComposition = false -- 1505
							end -- 1503
						} -- 1503
					) -- 1503
				) -- 1503
				__TS__SparseArrayPush( -- 1503
					____array_90, -- 1503
					____React_createElement_89(__TS__SparseArraySpread(____array_88)) -- 1503
				) -- 1503
				return ____React_createElement_91(__TS__SparseArraySpread(____array_90)) -- 1360
			end)() -- 1350
		else -- 1350
			____createOpen_92 = nil -- 1512
		end -- 1512
		__TS__SparseArrayPush(____array_93, ____createOpen_92) -- 1512
		__TS__SparseArrayPush( -- 1512
			____array_96, -- 1512
			____React_createElement_94(__TS__SparseArraySpread(____array_93)) -- 1512
		) -- 1512
		local ____projectIndexOpen_95 -- 1514
		if projectIndexOpen then -- 1514
			____projectIndexOpen_95 = React.createElement( -- 1514
				ProjectIndex, -- 1515
				{ -- 1515
					entries = entries(), -- 1515
					kind = tab, -- 1515
					current = current(), -- 1515
					x = left, -- 1515
					y = bottom, -- 1515
					width = usableWidth, -- 1515
					height = usableHeight, -- 1515
					zh = zh, -- 1515
					discoverEmptyTitle = discoverEmptyTitle, -- 1515
					refreshing = catalogSyncing, -- 1515
					refreshStatus = catalogStatus, -- 1515
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1515
					onStatusReady = function(____, update) -- 1515
						catalogStatusView = update -- 1529
					end, -- 1528
					onClose = function() -- 1528
						projectIndexOpen = false -- 1532
						render() -- 1533
					end, -- 1531
					onSelect = function(____, entry) -- 1531
						projectIndexOpen = false -- 1536
						local location = resolveFeedLocation(____local, discover, entry) -- 1537
						tab = location.tab -- 1538
						index = location.index -- 1539
						render() -- 1540
					end -- 1535
				} -- 1535
			) -- 1535
		else -- 1535
			____projectIndexOpen_95 = nil -- 1543
		end -- 1543
		__TS__SparseArrayPush(____array_96, ____projectIndexOpen_95) -- 1543
		local scene = ____toNode_98(____React_createElement_97(__TS__SparseArraySpread(____array_96))) -- 725
		if scene ~= nil then -- 725
			host:addChild(scene) -- 1546
		end -- 1546
		if keptInput and createPanelRef.current then -- 1546
			keptInput.position = Vec2( -- 1548
				20, -- 1548
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1548
			) -- 1548
			createPanelRef.current:addChild(keptInput) -- 1549
		end -- 1549
		createInput.refresh() -- 1551
		if restoreFocus and not keptInput and createOpen then -- 1551
			createInput.focus(false) -- 1552
		end -- 1552
	end -- 637
	attachGamepad( -- 1555
		host, -- 1555
		{ -- 1555
			initialTag = "mobile-feed-play", -- 1556
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1557
			onActive = function() -- 1558
				gamepadUsed = true -- 1559
				render() -- 1560
			end, -- 1558
			onBack = function() -- 1562
				if preparing then -- 1562
					cancelPrepare() -- 1563
				elseif managementOpen then -- 1563
					closeManagement() -- 1564
				elseif syncConfirmation then -- 1564
					dismissSyncConfirmation() -- 1565
				elseif projectIndexOpen then -- 1565
					projectIndexOpen = false -- 1566
					render() -- 1566
				elseif createInput.isFocused() then -- 1566
					blurCreateInput() -- 1567
				elseif createOpen then -- 1567
					closeCreate() -- 1568
				elseif settingsOpen then -- 1568
					settingsOpen = false -- 1570
					render() -- 1571
				else -- 1571
					switchMode() -- 1572
				end -- 1572
			end, -- 1562
			onActivate = function(target) -- 1574
				if target.tag == "mobile-project-create-input" then -- 1574
					target:emit("GamepadActivate") -- 1575
				else -- 1575
					if createInput.isComposing() then -- 1575
						blurCreateInput() -- 1578
						return -- 1579
					end -- 1579
					blurCreateInput() -- 1581
					dismissedCreateComposition = false -- 1582
					target:emit("Tapped") -- 1583
				end -- 1583
			end, -- 1574
			onButton = function(button) -- 1586
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1586
					return false -- 1587
				end -- 1587
				repeat -- 1587
					local ____switch233 = button -- 1587
					local ____cond233 = ____switch233 == "dpup" -- 1587
					if ____cond233 then -- 1587
						commit("previous") -- 1590
						return true -- 1591
					end -- 1591
					____cond233 = ____cond233 or ____switch233 == "dpdown" -- 1591
					if ____cond233 then -- 1591
						commit("next") -- 1593
						return true -- 1594
					end -- 1594
					____cond233 = ____cond233 or ____switch233 == "leftshoulder" -- 1594
					if ____cond233 then -- 1594
						setTab("discover") -- 1596
						return true -- 1597
					end -- 1597
					____cond233 = ____cond233 or ____switch233 == "rightshoulder" -- 1597
					if ____cond233 then -- 1597
						setTab("local") -- 1599
						return true -- 1600
					end -- 1600
					____cond233 = ____cond233 or ____switch233 == "back" -- 1600
					if ____cond233 then -- 1600
						settingsOpen = true -- 1602
						render() -- 1603
						return true -- 1604
					end -- 1604
					____cond233 = ____cond233 or ____switch233 == "x" -- 1604
					if ____cond233 then -- 1604
						commit("remix") -- 1606
						return true -- 1607
					end -- 1607
					____cond233 = ____cond233 or ____switch233 == "y" -- 1607
					if ____cond233 then -- 1607
						local ____opt_99 = findGamepadNode(host, "mobile-feed-create") -- 1607
						if ____opt_99 ~= nil then -- 1607
							____opt_99:emit("Tapped") -- 1609
						end -- 1609
						return true -- 1610
					end -- 1610
					____cond233 = ____cond233 or ____switch233 == "start" -- 1610
					if ____cond233 then -- 1610
						openProjectIndex() -- 1612
						return true -- 1613
					end -- 1613
					do -- 1613
						return false -- 1615
					end -- 1615
				until true -- 1615
			end -- 1586
		} -- 1586
	) -- 1586
	host:onAppChange(function(setting) -- 1619
		if setting == "Locale" then -- 1619
			local activeEntry = current() -- 1621
			managementOpen = false -- 1622
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1623
			____local = getLocalEntries() -- 1624
			discover = getDiscoverEntries() -- 1625
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1626
			tab = location.tab -- 1627
			index = location.index -- 1628
			render() -- 1629
		elseif setting == "Size" then -- 1629
			render(true) -- 1630
		end -- 1630
	end) -- 1619
	host:onAppEvent(function(event) -- 1632
		if event == "BackButton" then -- 1632
			if preparing then -- 1632
				cancelPrepare() -- 1634
			elseif managementOpen then -- 1634
				closeManagement() -- 1635
			elseif syncConfirmation then -- 1635
				dismissSyncConfirmation() -- 1636
			elseif settingsOpen then -- 1636
				settingsOpen = false -- 1638
				render() -- 1639
			elseif projectIndexOpen then -- 1639
				projectIndexOpen = false -- 1641
				render() -- 1642
			elseif createOpen then -- 1642
				closeCreate() -- 1643
			end -- 1643
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1643
			blurCreateInput() -- 1645
			if transitioning == "play" or transitioning == "remix" then -- 1645
				render() -- 1646
			end -- 1646
		end -- 1646
	end) -- 1632
	host:onCleanup(function() -- 1649
		if updatePanel ~= nil then -- 1649
			updatePanel:removeFromParent(true) -- 1650
		end -- 1650
		blurCreateInput() -- 1651
		active = false -- 1652
		if packagePanel ~= nil then -- 1652
			packagePanel:removeFromParent(true) -- 1653
		end -- 1653
		packagePanel = nil -- 1654
	end) -- 1649
	host:slot( -- 1656
		"RestoreFeedEntry", -- 1656
		function(entry) -- 1656
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1656
				return -- 1657
			end -- 1657
			managementOpen = false -- 1658
			returnEntry = entry -- 1659
			____local = getLocalEntries() -- 1660
			discover = getDiscoverEntries() -- 1661
			local location = resolveFeedLocation(____local, discover, entry) -- 1662
			tab = location.tab -- 1663
			index = location.index -- 1664
			render() -- 1665
		end -- 1656
	) -- 1656
	host:slot( -- 1667
		"SuspendLocalUI", -- 1667
		function() -- 1667
			if packagePanel then -- 1667
				packagePanel.visible = false -- 1668
			end -- 1668
			blurCreateInput() -- 1669
			cancelGuide() -- 1670
			transitionRevision = transitionRevision + 1 -- 1671
			transitioning = false -- 1672
		end -- 1667
	) -- 1667
	host:slot( -- 1674
		"ResumeLocalUI", -- 1674
		function() -- 1674
			if packagePanel then -- 1674
				packagePanel.visible = host.visible -- 1675
			end -- 1675
			leaving = false -- 1676
			render() -- 1677
		end -- 1674
	) -- 1674
	refreshDiscover = function(force) -- 1679
		if not syncDiscover or catalogSyncing or not isActive() then -- 1679
			return -- 1680
		end -- 1680
		catalogSyncing = true -- 1681
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1682
		discoverError = "" -- 1683
		render() -- 1684
		syncDiscover( -- 1685
			function(message) -- 1685
				if not isActive() then -- 1685
					return -- 1686
				end -- 1686
				catalogStatus = message -- 1687
				if catalogStatusView ~= nil then -- 1687
					catalogStatusView(message) -- 1688
				end -- 1688
			end, -- 1685
			function(success, message) -- 1689
				if not isActive() then -- 1689
					return -- 1690
				end -- 1690
				catalogSyncing = false -- 1691
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1692
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1693
				local previousCount = #discover -- 1694
				local refreshed = getDiscoverEntries() -- 1695
				if success or #refreshed > 0 then -- 1695
					discover = refreshed -- 1696
				end -- 1696
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1697
				if not force and not projectIndexOpen then -- 1697
					tab = resolveDiscoverRefreshTab( -- 1700
						tab, -- 1700
						userSelectedTab, -- 1700
						previousCount, -- 1700
						#discover, -- 1700
						#____local -- 1700
					) -- 1700
				end -- 1700
				if selected ~= nil then -- 1700
					local location = resolveFeedLocation(____local, discover, selected) -- 1702
					if location.tab == tab then -- 1702
						index = location.index -- 1703
					end -- 1703
				end -- 1703
				index = normalizeFeedIndex( -- 1705
					index, -- 1705
					#entries() -- 1705
				) -- 1705
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1705
					render() -- 1707
				end -- 1707
			end, -- 1689
			force -- 1708
		) -- 1708
	end -- 1679
	if syncDiscover then -- 1679
		refreshDiscover(false) -- 1710
	else -- 1710
		render() -- 1711
	end -- 1711
	return host -- 1712
end -- 106
return ____exports -- 106