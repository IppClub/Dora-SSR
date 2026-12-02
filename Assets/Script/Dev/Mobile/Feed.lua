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
local colors = goTheme -- 71
local fontName = goTheme.font -- 73
local createSheetHeight = 304 -- 74
local createInputHeight = 44 -- 75
local createInputTop = 140 -- 76
local function OverlayActionButton(props) -- 80
	return React.createElement( -- 81
		"node", -- 81
		{ -- 81
			key = props.key, -- 81
			tag = props.tag, -- 81
			x = props.x, -- 81
			y = props.y or 20, -- 81
			width = props.width, -- 81
			height = 48, -- 81
			anchorX = 0, -- 81
			anchorY = 0, -- 81
			touchEnabled = true, -- 81
			swallowTouches = true, -- 81
			onTapped = props.onTapped -- 81
		}, -- 81
		React.createElement( -- 81
			"draw-node", -- 81
			{renderOrder = 2}, -- 81
			React.createElement( -- 81
				"polygon-shape", -- 81
				{ -- 81
					verts = roundedRectVerts(props.width, 48, 14), -- 81
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 81
					borderWidth = goTheme.borderWidth / 2, -- 81
					borderColor = props.danger and goTheme.danger or colors.border -- 81
				} -- 81
			) -- 81
		), -- 81
		React.createElement("label", { -- 81
			x = props.width / 2, -- 81
			y = 24, -- 81
			fontName = fontName, -- 81
			fontSize = props.fontSize or 17, -- 81
			text = props.text, -- 81
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 81
			renderOrder = 3 -- 81
		}) -- 81
	) -- 81
end -- 80
local function conciseDescription(text, limit) -- 89
	local length = (utf8.len(text)) or 0 -- 90
	if length <= limit then -- 90
		return text -- 91
	end -- 91
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 92
	return string.sub(text, 1, stop - 1) .. "…" -- 93
end -- 89
local function formatTransferBytes(bytes) -- 96
	if bytes < 1024 then -- 96
		return tostring(math.floor(bytes)) .. " B" -- 97
	end -- 97
	local value = bytes -- 98
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 99
	for ____, unit in ipairs(units) do -- 100
		value = value / 1024 -- 101
		if value < 1024 or unit == "TiB" then -- 101
			return (string.format("%.1f", value) .. " ") .. unit -- 102
		end -- 102
	end -- 102
	return tostring(math.floor(bytes)) .. " B" -- 104
end -- 96
function ____exports.startMobileFeed(options) -- 107
	local host, submitCreate, updatePanel, render, refreshDiscover -- 107
	local function getLocalEntries(dirtyProjectPath) -- 108
		return __TS__ArrayMap( -- 109
			options.getLocalEntries(dirtyProjectPath), -- 109
			function(____, entry) return __TS__ObjectAssign( -- 109
				{}, -- 109
				entry, -- 109
				{title = projectDisplayName(entry.workDir, entry.title)} -- 109
			) end -- 109
		) -- 109
	end -- 108
	local getDiscoverEntries = options.getDiscoverEntries -- 110
	local onPlay = options.onPlay -- 111
	local onRemix = options.onRemix -- 112
	local prepare = options.prepare -- 113
	local syncDiscover = options.syncDiscover -- 114
	local canShare = App.platform ~= "Web" -- 115
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 116
	local tab = "local" -- 117
	local index = 0 -- 118
	local drag = Vec2.zero -- 119
	local dragAxis = "none" -- 120
	local discoverError = "" -- 121
	local preparing = false -- 122
	local transitioning = false -- 123
	local prepareStatus = "" -- 124
	local prepareProgress = 0 -- 125
	local prepareTransferredBytes = 0 -- 126
	local prepareCanceled = false -- 127
	local synchronizing = false -- 128
	local syncConfirmation -- 129
	local syncFailure = "" -- 130
	local managementOpen = false -- 131
	local catalogSyncing = false -- 132
	local catalogStatus = "" -- 133
	local catalogStatusView -- 134
	local repairResourceId = "" -- 135
	local userSelectedTab = false -- 136
	local active = true -- 137
	local leaving = false -- 138
	local packagePanel -- 139
	local settingsOpen = false -- 140
	local createOpen = false -- 141
	local projectIndexOpen = false -- 142
	local createName = "" -- 143
	local createLanguage = "typescript" -- 144
	local dismissedCreateComposition = false -- 145
	local createError = "" -- 146
	local gamepadUsed = false -- 147
	local returnEntry = options.initialEntry -- 148
	local ____opt_0 = options.initialEntries -- 148
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 150
	local ____opt_2 = options.initialEntries -- 150
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 149
	local cardRef = reference() -- 153
	local mouthMask = reference() -- 154
	local launchRef = reference() -- 155
	local cableRef = reference() -- 156
	local slotRef = reference() -- 157
	local lastTouchTime = App.runningTime -- 158
	local guideShown = false -- 159
	local lastTapTime = -1 -- 160
	local transitionRevision = 0 -- 161
	local guidePlayed = false -- 162
	local function cancelGuide() -- 163
		lastTouchTime = App.runningTime -- 164
		guideShown = false -- 165
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 165
		if ____opt_5 ~= nil then -- 165
			____opt_5:removeFromParent(true) -- 166
		end -- 166
	end -- 163
	local indexRef = reference() -- 168
	local infoRef = reference() -- 169
	local headerRef = reference() -- 170
	local menuRef = reference() -- 171
	local swapRef = reference() -- 172
	local gearRef = reference() -- 173
	local dragStartX = 0 -- 174
	local dragStartY = 0 -- 175
	local dragSampleTime = 0 -- 176
	local dragVelocityX = 0 -- 177
	local createInputRef = reference() -- 178
	local discover = getDiscoverEntries() -- 179
	local ____local = getLocalEntries() -- 180
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 182
	tab = initialLocation.tab -- 183
	index = initialLocation.index -- 184
	host = Node() -- 186
	host.tag = "mobile-feed" -- 187
	host.scaleX = App.devicePixelRatio -- 188
	host.scaleY = App.devicePixelRatio -- 189
	host:addTo(Director.systemUI) -- 190
	local function isActive() -- 192
		return active and not leaving and host.parent ~= nil -- 192
	end -- 192
	local function closeSettings() -- 194
		if not settingsOpen then -- 194
			return -- 195
		end -- 195
		settingsOpen = false -- 196
		if gearRef.current then -- 196
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 197
		end -- 197
		local menu = menuRef.current -- 198
		if not menu or App.reducedMotion then -- 198
			render() -- 200
			return -- 201
		end -- 201
		menu:perform(Spawn( -- 203
			Opacity(0.16, menu.opacity, 0), -- 205
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 206
			Move( -- 207
				0.16, -- 207
				menu.position, -- 207
				Vec2(menu.x, menu.y + 6), -- 207
				Ease.InQuad -- 207
			) -- 207
		)) -- 207
		thread(function() -- 210
			sleep(0.16) -- 211
			if isActive() and menuRef.current == menu then -- 211
				render() -- 212
			end -- 212
		end) -- 210
	end -- 194
	local function entries() -- 215
		return tab == "discover" and discover or ____local -- 215
	end -- 215
	local function current() -- 216
		return entries()[normalizeFeedIndex( -- 216
			index, -- 216
			#entries() -- 216
		) + 1] -- 216
	end -- 216
	local rememberedEntryKey = "" -- 217
	local function rememberCurrent() -- 218
		local item = current() -- 219
		if item == nil or not options.onCurrentEntryChanged then -- 219
			return -- 220
		end -- 220
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 221
		if key == rememberedEntryKey then -- 221
			return -- 222
		end -- 222
		rememberedEntryKey = key -- 223
		rememberedEntries[item.kind] = item -- 224
		options.onCurrentEntryChanged(item) -- 225
	end -- 218
	local function canEditCreate() -- 227
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 227
	end -- 227
	local createInput = createTextInput({ -- 228
		fontSize = math.floor(16 * mobileFontScale), -- 229
		singleLine = true, -- 230
		background = colors.background, -- 231
		getText = function() return createName end, -- 232
		setText = function(text) -- 233
			createName = text -- 234
		end, -- 233
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 236
		isEnabled = canEditCreate, -- 237
		onReturn = function() -- 238
			submitCreate() -- 239
			return true -- 240
		end -- 238
	}) -- 238
	local blurCreateInput = createInput.blur -- 243
	local function closeCreate() -- 244
		blurCreateInput() -- 245
		createOpen = false -- 246
		createName = "" -- 247
		createError = "" -- 248
		render() -- 249
	end -- 244
	local function openCreate() -- 251
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 251
			return -- 252
		end -- 252
		projectIndexOpen = false -- 253
		createOpen = true -- 254
		createLanguage = "typescript" -- 255
		createName = "" -- 256
		dismissedCreateComposition = false -- 257
		createError = "" -- 258
		render() -- 259
		createInput.deferFocus() -- 260
	end -- 251
	local function openProjectIndex() -- 262
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 262
			return -- 263
		end -- 263
		if tab == "local" then -- 263
			____local = getLocalEntries() -- 264
		end -- 264
		projectIndexOpen = true -- 265
		render() -- 266
	end -- 262
	submitCreate = function() -- 268
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 268
			return -- 269
		end -- 269
		if createInput.isComposing() then -- 269
			return -- 270
		end -- 270
		local name = normalizeMobileProjectName(createName) -- 271
		if not name then -- 271
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 273
			render() -- 274
			return -- 275
		end -- 275
		local language = createLanguage -- 277
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 278
		blurCreateInput() -- 279
		createOpen = false -- 280
		createName = "" -- 281
		render() -- 282
		onRemix( -- 283
			draftEntry, -- 283
			function() return options.createProject(draftEntry.title, language) end -- 283
		) -- 283
	end -- 268
	local function openPackage(mode, path, pickOnOpen) -- 286
		if pickOnOpen == nil then -- 286
			pickOnOpen = false -- 286
		end -- 286
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 286
			return -- 298
		end -- 298
		projectIndexOpen = false -- 299
		settingsOpen = false -- 300
		render() -- 301
		packagePanel = startPackagePanel({ -- 302
			mode = mode, -- 303
			path = path, -- 304
			pickOnOpen = pickOnOpen, -- 305
			entry = current(), -- 306
			onNew = openCreate, -- 307
			onClosed = function() -- 308
				packagePanel = nil -- 309
			end, -- 308
			onImported = function(entry, play) -- 311
				if not isActive() then -- 311
					return -- 312
				end -- 312
				____local = getLocalEntries(entry.workDir) -- 313
				local imported = __TS__ArrayFind( -- 314
					____local, -- 314
					function(____, item) return item.workDir == entry.workDir end -- 314
				) or entry -- 314
				returnEntry = imported -- 315
				local location = resolveFeedLocation(____local, discover, imported) -- 316
				tab = "local" -- 317
				index = location.index -- 318
				render() -- 319
				if play then -- 319
					onPlay(imported) -- 320
				end -- 320
			end -- 311
		}) -- 311
	end -- 286
	local updateAvailable = Updater.getState().available -- 325
	local function openUpdate() -- 326
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 326
			return -- 327
		end -- 327
		if not Updater.getState().available then -- 327
			Updater.checkForUpdates() -- 328
		end -- 328
		updatePanel = createGoUpdaterPanel(function() -- 329
			updatePanel = nil -- 329
		end) -- 329
		updatePanel:addTo(Director.systemUI) -- 330
	end -- 326
	local receiveElapsed = 0 -- 332
	host:schedule(function(dt) -- 333
		receiveElapsed = receiveElapsed + dt -- 334
		if receiveElapsed < 0.5 then -- 334
			return false -- 335
		end -- 335
		receiveElapsed = 0 -- 336
		local available = Updater.getState().available -- 337
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 337
			updateAvailable = available -- 339
			render() -- 340
		end -- 340
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 340
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 340
				local guide = createGestureGuide(zh) -- 363
				guide.order = 500 -- 364
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 365
				host:addChild(guide) -- 366
				guideShown = true -- 367
				guidePlayed = true -- 368
			end -- 368
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 370
			if path ~= "" then -- 370
				openPackage("receive", path) -- 371
			end -- 371
		end -- 371
		return false -- 373
	end) -- 333
	local function setTab(next) -- 376
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 376
			return -- 377
		end -- 377
		userSelectedTab = true -- 378
		returnEntry = nil -- 379
		if tab == next then -- 379
			return -- 380
		end -- 380
		if createOpen then -- 380
			blurCreateInput() -- 382
			createOpen = false -- 383
			createName = "" -- 384
			createError = "" -- 385
		end -- 385
		local direction = next == "discover" and 1 or -1 -- 387
		local ____App_reducedMotion_7 -- 388
		if App.reducedMotion then -- 388
			____App_reducedMotion_7 = nil -- 388
		else -- 388
			____App_reducedMotion_7 = cardRef.current -- 388
		end -- 388
		local outgoing = ____App_reducedMotion_7 -- 388
		if outgoing ~= nil then -- 388
			outgoing:removeFromParent(false) -- 389
		end -- 389
		tab = next -- 390
		local target = rememberedEntries[next] -- 391
		local ____temp_10 -- 392
		if target == nil then -- 392
			____temp_10 = nil -- 392
		else -- 392
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 392
		end -- 392
		local location = ____temp_10 -- 392
		index = (location and location.tab) == next and location.index or 0 -- 393
		render() -- 394
		if not App.reducedMotion then -- 394
			local incoming = launchRef.current -- 396
			if incoming then -- 396
				incoming:perform(Spawn( -- 398
					Opacity(0.24, 0, 1), -- 400
					Move( -- 401
						0.43, -- 401
						Vec2(incoming.x + direction * 52, incoming.y), -- 401
						incoming.position, -- 401
						Ease.OutBack -- 401
					), -- 401
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 402
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 403
				)) -- 403
			end -- 403
			local ____opt_13 = infoRef.current -- 403
			if ____opt_13 ~= nil then -- 403
				____opt_13:perform(Spawn( -- 406
					Opacity(0.31, 0, 1), -- 406
					Move( -- 406
						0.31, -- 406
						Vec2(0, -16), -- 406
						Vec2.zero, -- 406
						Ease.OutCubic -- 406
					) -- 406
				)) -- 406
			end -- 406
			local ____opt_15 = swapRef.current -- 406
			if ____opt_15 ~= nil then -- 406
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 407
			end -- 407
			if outgoing then -- 407
				local ghost = Node() -- 409
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 410
				local disable -- 411
				disable = function(node) -- 411
					node.touchEnabled = false -- 412
					node:eachChild(function(child) -- 413
						disable(child) -- 414
						return false -- 415
					end) -- 413
				end -- 411
				disable(outgoing) -- 418
				ghost:addChild(outgoing) -- 419
				host:addChild(ghost) -- 420
				outgoing:perform(Spawn( -- 421
					Opacity(0.19, outgoing.opacity, 0), -- 421
					Move( -- 421
						0.19, -- 421
						outgoing.position, -- 421
						Vec2(-direction * 48, 0), -- 421
						Ease.OutCubic -- 421
					) -- 421
				)) -- 421
				thread(function() -- 422
					sleep(0.2) -- 423
					if ghost.parent then -- 423
						ghost:removeFromParent(true) -- 424
					end -- 424
				end) -- 422
			end -- 422
		end -- 422
	end -- 376
	local function activate(action, item) -- 429
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 429
			return -- 430
		end -- 430
		if item.webPlayUrl then -- 430
			render() -- 432
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 433
			if url then -- 433
				App:openURL(url) -- 434
			end -- 434
			return -- 435
		end -- 435
		item.launchError = nil -- 437
		local function done() -- 438
			returnEntry = item -- 439
			local ____temp_17 -- 440
			if action == "play" then -- 440
				____temp_17 = onPlay(item) -- 440
			else -- 440
				____temp_17 = onRemix(item) -- 440
			end -- 440
			return ____temp_17 -- 440
		end -- 438
		if item.kind == "local" or item.installed then -- 438
			done() -- 443
			return -- 444
		end -- 444
		preparing = true -- 446
		prepareProgress = 0 -- 447
		prepareTransferredBytes = 0 -- 448
		prepareCanceled = false -- 449
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 450
		render() -- 451
		local repairIncomplete = repairResourceId == item.id -- 452
		repairResourceId = "" -- 453
		prepare( -- 454
			item, -- 454
			repairIncomplete, -- 454
			function(progress, message, transferredBytes) -- 454
				if not isActive() then -- 454
					return -- 455
				end -- 455
				prepareProgress = math.max( -- 456
					0, -- 456
					math.min(1, progress) -- 456
				) -- 456
				if transferredBytes ~= nil then -- 456
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 457
				end -- 457
				prepareStatus = message -- 458
				render() -- 459
			end, -- 454
			function(success, ready, message, repairable) -- 460
				if not isActive() then -- 460
					return -- 461
				end -- 461
				preparing = false -- 462
				if not success or not ready then -- 462
					repairResourceId = repairable and item.id or "" -- 464
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 465
					render() -- 466
					return -- 467
				end -- 467
				item.fileName = ready.fileName -- 469
				item.workDir = ready.workDir -- 470
				item.installed = true -- 471
				prepareStatus = "" -- 472
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 472
					done() -- 473
				else -- 473
					render() -- 474
				end -- 474
			end, -- 460
			function() return prepareCanceled or not isActive() end -- 475
		) -- 475
	end -- 429
	local function cancelPrepare() -- 477
		if not preparing or prepareCanceled then -- 477
			return -- 478
		end -- 478
		prepareCanceled = true -- 479
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 480
		render() -- 481
	end -- 477
	local function closeManagement() -- 483
		managementOpen = false -- 483
		render() -- 483
	end -- 483
	local function openManagement() -- 484
		local item = current() -- 485
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 485
			return -- 487
		end -- 487
		managementOpen = not managementOpen -- 488
		render() -- 489
	end -- 484
	local function dismissSyncConfirmation() -- 491
		syncConfirmation = nil -- 491
		render() -- 491
	end -- 491
	local function synchronize(item, force) -- 492
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 492
			return -- 494
		end -- 494
		syncConfirmation = nil -- 495
		managementOpen = false -- 496
		preparing = true -- 497
		synchronizing = true -- 498
		prepareProgress = 0 -- 499
		prepareTransferredBytes = 0 -- 500
		prepareCanceled = false -- 501
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 502
		render() -- 503
		options.sync( -- 504
			item, -- 504
			force, -- 504
			function(progress, message, transferredBytes) -- 504
				if not isActive() then -- 504
					return -- 505
				end -- 505
				prepareProgress = math.max( -- 506
					0, -- 506
					math.min(1, progress) -- 506
				) -- 506
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 507
				prepareStatus = message -- 508
				render() -- 509
			end, -- 504
			function(success, ready, message, forceable) -- 510
				if not isActive() then -- 510
					return -- 511
				end -- 511
				preparing = false -- 512
				synchronizing = false -- 513
				if success and ready then -- 513
					____local = getLocalEntries(ready.workDir) -- 515
					discover = getDiscoverEntries() -- 516
					local sameEntry = __TS__ArrayFindIndex( -- 517
						____local, -- 517
						function(____, entry) return entry.fileName == item.fileName end -- 517
					) -- 517
					local sameResource = __TS__ArrayFindIndex( -- 518
						____local, -- 518
						function(____, entry) -- 518
							local ____opt_18 = entry.resource -- 518
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 518
							local ____opt_20 = item.resource -- 518
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 518
						end -- 518
					) -- 518
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 519
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 520
				else -- 520
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 522
					if not force and forceable and not prepareCanceled then -- 522
						syncFailure = prepareStatus -- 524
						syncConfirmation = item -- 525
					end -- 525
				end -- 525
				render() -- 528
			end, -- 510
			function() return prepareCanceled or not isActive() end -- 529
		) -- 529
	end -- 492
	local function commit(action) -- 532
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 532
			return -- 533
		end -- 533
		if action == "play" or action == "remix" then -- 533
			local card = cardRef.current -- 535
			if card then -- 535
				card.position = Vec2.zero -- 536
			end -- 536
		end -- 536
		repeat -- 536
			local ____switch107 = action -- 536
			local ____cond107 = ____switch107 == "previous" or ____switch107 == "next" -- 536
			if ____cond107 then -- 536
				do -- 536
					returnEntry = nil -- 541
					local target = nextFeedIndex( -- 542
						index + (action == "next" and 1 or -1), -- 542
						#entries(), -- 542
						tab -- 542
					) -- 542
					if target == index then -- 542
						local card = cardRef.current -- 544
						if card then -- 544
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 545
						end -- 545
						return -- 546
					end -- 546
					transitionRevision = transitionRevision + 1 -- 548
					local revision = transitionRevision -- 548
					local duration = App.reducedMotion and 0 or 0.32 -- 549
					local function finish() -- 550
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 550
							return -- 551
						end -- 551
						index = target -- 552
						transitioning = false -- 553
						App:vibrate(0.012) -- 554
						render() -- 555
					end -- 550
					local card = cardRef.current -- 557
					if duration > 0 and card then -- 557
						transitioning = "browse" -- 559
						card:perform(Move( -- 560
							duration, -- 560
							card.position, -- 560
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 560
							Ease.OutCubic -- 560
						)) -- 560
						thread(function() -- 561
							sleep(duration) -- 562
							finish() -- 563
						end) -- 561
					else -- 561
						finish() -- 565
					end -- 565
					return -- 566
				end -- 566
			end -- 566
			____cond107 = ____cond107 or ____switch107 == "play" -- 566
			if ____cond107 then -- 566
				do -- 566
					local item = current() -- 569
					local cartridge = launchRef.current -- 570
					local slot = slotRef.current -- 571
					if not cartridge or App.reducedMotion or item and item.webPlayUrl then -- 571
						activate("play", item) -- 573
						return -- 574
					end -- 574
					transitioning = "play" -- 576
					transitionRevision = transitionRevision + 1 -- 577
					local revision = transitionRevision -- 577
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 578
						local node = ref.current -- 579
						if node then -- 579
							node:perform(Opacity(0.16, node.opacity, 0)) -- 580
						end -- 580
					end -- 580
					local slotX = App.safeArea.left - 30 -- 582
					local mouthX = slotX + 143.5 -- 583
					local fit = math.min(1, 216 / cartridge.height) -- 584
					local halfWidth = cartridge.width * fit / 2 -- 585
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 586
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 587
					if slot then -- 587
						slot:stopAllActions() -- 589
						slot:perform(Spawn( -- 590
							Opacity(0.22, slot.opacity, 1), -- 590
							Move( -- 590
								0.22, -- 590
								slot.position, -- 590
								Vec2(slotX, cartridge.y - 140), -- 590
								Ease.OutCubic -- 590
							) -- 590
						)) -- 590
					end -- 590
					if mouthMask.current then -- 590
						mouthMask.current:perform(Move( -- 593
							0.22, -- 593
							mouthMask.current.position, -- 593
							Vec2(mouthX, 0), -- 593
							Ease.OutCubic -- 593
						)) -- 593
					end -- 593
					cartridge:stopAllActions() -- 595
					cartridge:perform(Sequence( -- 596
						Spawn( -- 597
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 598
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 599
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 600
						), -- 600
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 602
					)) -- 602
					thread(function() -- 604
						sleep(0.74) -- 605
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 605
							return -- 606
						end -- 606
						transitioning = false -- 607
						activate("play", item) -- 608
					end) -- 604
					return -- 610
				end -- 610
			end -- 610
			____cond107 = ____cond107 or ____switch107 == "remix" -- 610
			if ____cond107 then -- 610
				activate( -- 613
					"remix", -- 613
					current() -- 613
				) -- 613
				return -- 614
			end -- 614
			do -- 614
				return -- 616
			end -- 616
		until true -- 616
	end -- 532
	local function openAgentConfig() -- 620
		settingsOpen = false -- 621
		render() -- 622
		startMobileLLMManager({ -- 623
			coveredNode = host, -- 624
			selectedId = getMobileLLMSelection(), -- 625
			onSelected = function() -- 626
			end, -- 626
			onClose = function() -- 627
				if isActive() then -- 627
					render() -- 628
				end -- 628
			end -- 627
		}) -- 627
	end -- 620
	local function switchMode() -- 632
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 632
			return -- 633
		end -- 633
		leaving = true -- 634
		options.onSwitchMode() -- 635
	end -- 632
	host:slot("SwitchUIMode", switchMode) -- 637
	render = function(forResize) -- 638
		if forResize == nil then -- 638
			forResize = false -- 638
		end -- 638
		if not isActive() then -- 638
			return -- 639
		end -- 639
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 639
			transitionRevision = transitionRevision + 1 -- 642
			transitioning = false -- 643
		end -- 643
		catalogStatusView = nil -- 645
		cardRef = reference() -- 646
		mouthMask = reference() -- 647
		launchRef = reference() -- 648
		cableRef = reference() -- 649
		slotRef = reference() -- 650
		infoRef = reference() -- 651
		indexRef = reference() -- 652
		local safeContentWidth = App.safeArea.width - 40 -- 654
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 655
			300, -- 655
			math.floor(safeContentWidth * 0.42) -- 655
		) -- 655
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 656
		local ____createOpen_27 = createOpen -- 657
		if ____createOpen_27 then -- 657
			local ____opt_25 = createInputRef.current -- 657
			____createOpen_27 = (____opt_25 and ____opt_25.width) == expectedInputWidth -- 657
		end -- 657
		local keptInput = ____createOpen_27 and createInputRef.current or nil -- 657
		local restoreFocus = createInput.isFocused() -- 658
		if keptInput ~= nil then -- 658
			keptInput:removeFromParent(false) -- 659
		end -- 659
		if not keptInput then -- 659
			createInput.unmount() -- 661
			createInputRef = reference() -- 662
		end -- 662
		local createPanelRef = reference() -- 664
		host:removeAllChildren() -- 665
		host.scaleX = App.devicePixelRatio -- 666
		host.scaleY = App.devicePixelRatio -- 667
		local ____App_visualSize_30 = App.visualSize -- 668
		local width = ____App_visualSize_30.width -- 668
		local height = ____App_visualSize_30.height -- 668
		local safe = App.safeArea -- 669
		local left = safe.left -- 670
		local bottom = safe.bottom -- 671
		local usableWidth = safe.width -- 672
		local usableHeight = safe.height -- 673
		local wide = usableWidth >= 760 -- 674
		local compact = not wide and usableHeight < 700 -- 675
		local shortLandscape = wide and usableHeight < 500 -- 676
		local data = entries() -- 678
		index = normalizeFeedIndex(index, #data) -- 679
		local item = current() -- 680
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 681
		rememberCurrent() -- 684
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 685
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 686
		local infoHeight = 132 -- 687
		local bottomSpace = horizontal and 28 or math.max( -- 688
			48, -- 688
			math.min(80, usableHeight * 0.09) -- 688
		) -- 688
		local actionsY = bottom + bottomSpace -- 689
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 690
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 691
		local descriptionY = infoTop - 24 -- 692
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 693
		local coverScale = math.max( -- 694
			0.4, -- 695
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 696
		) -- 696
		local coverWidth = 236 * coverScale -- 698
		local coverHeight = 308 * coverScale -- 699
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 700
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 701
		local restCoverY = coverY + coverHeight / 2 -- 702
		local gestureHintY = bottom + 18 -- 703
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 705
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 706
		local actionHeight = 44 -- 707
		local actionFontSize = math.floor(15 * mobileFontScale) -- 708
		local actionGap = 6 -- 709
		local actionWidth = math.min( -- 710
			106, -- 710
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 710
		) -- 710
		local pages = visibleFeedPages(index, #data, tab) -- 711
		local headerRenderOrder = 1000 -- 712
		local ____array_35 = __TS__SparseArrayNew( -- 712
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 714
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 715
		) -- 715
		__TS__SparseArrayPush( -- 715
			____array_35, -- 715
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 716
			{ -- 717
				tag = "mobile-feed-import", -- 717
				icon = "plus", -- 717
				text = zh and "导入作品包" or "Import package", -- 717
				run = function() return openPackage("add", nil, true) end -- 717
			}, -- 717
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 718
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 719
		) -- 719
		local settingsActions = {__TS__SparseArraySpread(____array_35)} -- 713
		local settingsHeight = 12 + #settingsActions * 48 -- 721
		local function feedInputBlocked() -- 724
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 724
		end -- 724
		local ____toNode_99 = toNode -- 727
		local ____React_createElement_98 = React.createElement -- 727
		local ____array_97 = __TS__SparseArrayNew( -- 727
			"node", -- 727
			{ -- 727
				tag = "mobile-feed-scene", -- 727
				x = -width / 2, -- 727
				y = -height / 2, -- 727
				width = width, -- 727
				height = height, -- 727
				anchorX = 0, -- 727
				anchorY = 0, -- 727
				touchEnabled = true, -- 727
				onTapBegan = function() -- 727
					if feedInputBlocked() then -- 727
						return -- 738
					end -- 738
					cancelGuide() -- 739
					drag = Vec2.zero -- 740
					dragAxis = "none" -- 741
					dragSampleTime = App.runningTime -- 742
					dragVelocityX = 0 -- 743
					local ____opt_36 = cardRef.current -- 743
					if ____opt_36 ~= nil then -- 743
						____opt_36:stopAllActions() -- 744
					end -- 744
					local ____opt_38 = launchRef.current -- 744
					if ____opt_38 ~= nil then -- 744
						____opt_38:stopAllActions() -- 745
					end -- 745
					local ____opt_40 = slotRef.current -- 745
					if ____opt_40 ~= nil then -- 745
						____opt_40:stopAllActions() -- 746
					end -- 746
					local ____opt_42 = cableRef.current -- 746
					if ____opt_42 ~= nil then -- 746
						____opt_42:stopAllActions() -- 747
					end -- 747
					local ____opt_44 = launchRef.current -- 747
					dragStartX = (____opt_44 and ____opt_44.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 748
					local ____opt_46 = cardRef.current -- 748
					dragStartY = ____opt_46 and ____opt_46.y or 0 -- 749
					if indexRef.current then -- 749
						indexRef.current.opacity = 1 -- 750
					end -- 750
				end, -- 737
				onTapMoved = function(touch) -- 737
					if feedInputBlocked() then -- 737
						return -- 753
					end -- 753
					drag = drag:add(touch.delta) -- 754
					local elapsed = App.runningTime - dragSampleTime -- 755
					if elapsed > 0 then -- 755
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 756
					end -- 756
					dragSampleTime = App.runningTime -- 757
					if dragAxis == "none" and math.max( -- 757
						math.abs(drag.x), -- 758
						math.abs(drag.y) -- 758
					) >= 12 then -- 758
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 759
						if dragAxis == "horizontal" and infoRef.current then -- 759
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 760
						end -- 760
					end -- 760
					if not preparing and not transitioning and cardRef.current then -- 760
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 763
						if dragAxis == "horizontal" and slotRef.current then -- 763
							local distance = drag.x + dragStartX / 0.3 -- 765
							local progress = math.max( -- 766
								0, -- 766
								math.min(1, -distance / 115) -- 766
							) -- 766
							slotRef.current.opacity = math.min(1, progress * 2) -- 767
							slotRef.current.x = left - 220 + progress * 190 -- 768
							if launchRef.current then -- 768
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 770
									distance * 0.3, -- 770
									42, -- 770
									math.max(0, width - 70 - coverX - coverWidth) -- 770
								)) -- 770
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 771
								local ____launchRef_current_49 = launchRef.current -- 772
								local ____temp_48 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 772
								launchRef.current.scaleY = ____temp_48 -- 772
								____launchRef_current_49.scaleX = ____temp_48 -- 772
								slotRef.current.y = launchRef.current.y - 140 -- 773
								local cable = cableRef.current -- 774
								if cable then -- 774
									local reach = math.max( -- 776
										0, -- 776
										math.min(1, distance / 115) -- 776
									) -- 776
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 777
									cable.opacity = reach -- 778
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 779
								end -- 779
							end -- 779
						end -- 779
						cardRef.current.position = offset -- 783
					end -- 783
				end, -- 752
				onTapEnded = function() -- 752
					if feedInputBlocked() then -- 752
						return -- 787
					end -- 787
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 788
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 788
						lastTapTime = -1 -- 790
						commit("remix") -- 791
						return -- 792
					end -- 792
					lastTapTime = isTap and App.runningTime or -1 -- 794
					local action = resolveFeedGesture( -- 795
						dragAxis == "horizontal" and drag.x or 0, -- 796
						dragAxis == "vertical" and drag.y or 0, -- 797
						usableWidth, -- 798
						usableHeight, -- 799
						false, -- 800
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 801
					) -- 801
					drag = Vec2.zero -- 803
					dragAxis = "none" -- 804
					if indexRef.current then -- 804
						indexRef.current.opacity = 1 -- 805
					end -- 805
					if action == "remix" then -- 805
						local cable = cableRef.current -- 807
						local card = launchRef.current -- 807
						local item = current() -- 807
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 807
							transitioning = "remix" -- 809
							transitionRevision = transitionRevision + 1 -- 810
							local revision = transitionRevision -- 810
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 811
							cable:perform(Spawn( -- 812
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 812
								Opacity(0.12, cable.opacity, 1) -- 812
							)) -- 812
							thread(function() -- 813
								sleep(0.24) -- 814
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 814
									return -- 815
								end -- 815
								App:vibrate(0.012) -- 816
								sleep(0.12) -- 817
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 817
									return -- 818
								end -- 818
								transitioning = false -- 819
								render() -- 820
								activate("remix", item) -- 821
							end) -- 813
							return -- 823
						end -- 823
					end -- 823
					if action ~= "play" then -- 823
						local duration = App.reducedMotion and 0 or 0.23 -- 827
						local slot = slotRef.current -- 828
						local launch = launchRef.current -- 829
						local info = infoRef.current -- 830
						local cable = cableRef.current -- 831
						if cable then -- 831
							cable:perform(Spawn( -- 832
								Opacity(duration, cable.opacity, 0), -- 832
								Move( -- 832
									duration, -- 832
									cable.position, -- 832
									Vec2(width + 8, cable.y), -- 832
									Ease.OutCubic -- 832
								) -- 832
							)) -- 832
						end -- 832
						if slot then -- 832
							slot:perform(Spawn( -- 834
								Opacity(duration, slot.opacity, 0), -- 835
								Move( -- 835
									duration, -- 835
									slot.position, -- 835
									Vec2(left - 220, slot.y), -- 835
									Ease.OutCubic -- 835
								) -- 835
							)) -- 835
						end -- 835
						if launch then -- 835
							launch:perform(Spawn( -- 838
								Move( -- 840
									duration, -- 840
									launch.position, -- 840
									Vec2(coverX + coverWidth / 2, restCoverY), -- 840
									Ease.OutCubic -- 840
								), -- 840
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 841
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 842
							)) -- 842
						end -- 842
						if info then -- 842
							info:perform(Opacity(duration, info.opacity, 1)) -- 845
						end -- 845
					end -- 845
					if action == "none" and cardRef.current then -- 845
						local card = cardRef.current -- 848
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 849
					end -- 849
					commit(action) -- 851
				end, -- 786
				onMouseWheel = function(delta) -- 786
					if feedInputBlocked() then -- 786
						return -- 854
					end -- 854
					cancelGuide() -- 855
					commit(delta.y > 0 and "previous" or "next") -- 856
				end -- 853
			}, -- 853
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 853
			React.createElement( -- 853
				"node", -- 853
				{ -- 853
					order = 1, -- 853
					tag = "mobile-feed-slot", -- 853
					ref = slotRef, -- 853
					x = left - 220, -- 853
					y = coverY + (coverHeight - 280) / 2, -- 853
					opacity = 0 -- 853
				}, -- 853
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 853
			), -- 853
			React.createElement( -- 853
				"node", -- 853
				{ -- 853
					tag = "mobile-feed-remix-cable", -- 853
					ref = cableRef, -- 853
					x = width + 8, -- 853
					y = coverY + coverHeight / 2, -- 853
					opacity = 0, -- 853
					order = 3 -- 853
				}, -- 853
				React.createElement(RoundedSurface, { -- 853
					x = 0, -- 853
					y = -32, -- 853
					width = 16, -- 853
					height = 64, -- 853
					radius = 3, -- 853
					fillColor = 4280695863, -- 853
					borderWidth = goTheme.borderWidth, -- 853
					borderColor = 4285895812 -- 853
				}), -- 853
				React.createElement( -- 853
					"draw-node", -- 853
					{onMount = function(board) -- 853
						do -- 853
							local pin = 0 -- 866
							while pin < 8 do -- 866
								local lane = pin - 3.5 -- 867
								local y = lane * 7 -- 868
								local endY = lane * 14 -- 869
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 870
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 871
								board:drawPolyline( -- 872
									{ -- 872
										Vec2(10, y), -- 872
										Vec2(bend, y), -- 872
										Vec2( -- 872
											bend + math.abs(endY - y), -- 872
											endY -- 872
										), -- 872
										Vec2(width + 8, endY) -- 872
									}, -- 872
									1.15, -- 872
									copper, -- 872
									false -- 872
								) -- 872
								board:drawSegment( -- 873
									Vec2(-2, y), -- 873
									Vec2(8, y), -- 873
									1.9, -- 873
									Color(goTheme.brand) -- 873
								) -- 873
								local via = Vec2( -- 874
									bend + math.abs(endY - y), -- 874
									endY -- 874
								) -- 874
								board:drawDot(via, 2.6, copper) -- 875
								board:drawDot( -- 876
									via, -- 876
									1.1, -- 876
									Color(goTheme.panel) -- 876
								) -- 876
								pin = pin + 1 -- 866
							end -- 866
						end -- 866
					end} -- 865
				) -- 865
			) -- 865
		) -- 865
		local ____React_createElement_95 = React.createElement -- 865
		local ____array_94 = __TS__SparseArrayNew( -- 865
			"node", -- 865
			{visible = not projectIndexOpen, order = 2}, -- 865
			React.createElement( -- 865
				"node", -- 865
				{ -- 865
					order = 100, -- 865
					width = width, -- 865
					height = height, -- 865
					anchorX = 0, -- 865
					anchorY = 0, -- 865
					touchEnabled = true, -- 865
					swallowTouches = false, -- 865
					onTapFilter = function(touch) -- 865
						touch.enabled = false -- 890
						cancelGuide() -- 891
					end -- 889
				} -- 889
			) -- 889
		) -- 889
		local ____createOpen_68 -- 894
		if createOpen then -- 894
			____createOpen_68 = nil -- 894
		else -- 894
			local ____temp_67 -- 894
			if item ~= nil then -- 894
				local ____React_createElement_66 = React.createElement -- 894
				local ____temp_65 = { -- 894
					width = width, -- 894
					height = height, -- 894
					anchorX = 0, -- 894
					anchorY = 0, -- 894
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 894
				} -- 894
				local ____React_createElement_64 = React.createElement -- 894
				local ____temp_62 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 894
				local ____TS__ArrayMap_result_63 = __TS__ArrayMap( -- 903
					pages, -- 903
					function(____, page) -- 903
						local entry = data[page.index + 1] -- 904
						local activePage = page.offset == 0 -- 905
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 906
						local authorRef = reference() -- 907
						local ____React_createElement_60 = React.createElement -- 907
						local ____temp_58 = {y = -page.offset * usableHeight} -- 907
						local ____React_createElement_result_59 = React.createElement( -- 907
							"clip-node", -- 907
							{stencil = React.createElement( -- 907
								"node", -- 907
								{ref = activePage and mouthMask or nil}, -- 907
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 907
							)}, -- 907
							React.createElement( -- 907
								"node", -- 907
								{ -- 907
									tag = activePage and "mobile-feed-cartridge" or nil, -- 907
									ref = activePage and launchRef or nil, -- 907
									x = coverX + coverWidth / 2, -- 907
									y = coverY + coverHeight / 2, -- 907
									width = coverWidth, -- 907
									height = coverHeight, -- 907
									anchorX = 0.5, -- 907
									anchorY = 0.5 -- 907
								}, -- 907
								React.createElement(Cartridge, { -- 907
									entry = entry, -- 907
									x = 0, -- 907
									y = 0, -- 907
									width = coverWidth, -- 907
									height = coverHeight -- 907
								}) -- 907
							) -- 907
						) -- 907
						local ____temp_50 -- 924
						if #data > 0 then -- 924
							____temp_50 = React.createElement( -- 924
								"node", -- 924
								{ -- 924
									tag = activePage and "mobile-feed-index" or nil, -- 924
									ref = activePage and indexRef or nil, -- 924
									x = coverX + coverWidth / 2 - 40, -- 924
									y = horizontal and coverY - 26 or infoTop + 28, -- 924
									width = 80, -- 924
									height = 24, -- 924
									anchorX = 0, -- 924
									anchorY = 0, -- 924
									touchEnabled = activePage, -- 924
									swallowTouches = true, -- 924
									onMount = pressFeedback, -- 924
									onTapped = openProjectIndex -- 924
								}, -- 924
								React.createElement( -- 924
									"label", -- 924
									{ -- 924
										x = 40, -- 924
										y = 12, -- 924
										fontName = fontName, -- 924
										fontSize = 10, -- 924
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 924
										color3 = goTheme.muted -- 924
									} -- 924
								) -- 924
							) -- 924
						else -- 924
							____temp_50 = nil -- 948
						end -- 948
						local ____React_createElement_57 = React.createElement -- 948
						local ____array_56 = __TS__SparseArrayNew( -- 948
							"node", -- 948
							{ref = activePage and infoRef or nil}, -- 948
							React.createElement( -- 948
								"label", -- 948
								{ -- 948
									tag = activePage and "mobile-feed-current-title" or nil, -- 948
									x = infoX, -- 948
									y = infoTop, -- 948
									anchorX = 0, -- 948
									fontName = goTheme.headingFont, -- 948
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 948
									text = conciseDescription( -- 948
										displayTitle, -- 957
										math.floor(infoWidth / 24) -- 957
									), -- 957
									textWidth = -1, -- 957
									color3 = goTheme.text, -- 957
									alignment = "Left" -- 957
								} -- 957
							), -- 957
							React.createElement( -- 957
								Description, -- 962
								{ -- 962
									text = entry.description or "", -- 962
									x = infoX, -- 962
									y = descriptionY, -- 962
									width = infoWidth, -- 962
									active = activePage, -- 962
									onExpand = function(expanded, extraHeight) -- 962
										if not activePage then -- 962
											return -- 969
										end -- 969
										local offset = expanded and extraHeight or 0 -- 970
										local duration = App.reducedMotion and 0 or 0.26 -- 971
										local info = infoRef.current -- 972
										local author = authorRef.current -- 973
										local count = indexRef.current -- 974
										local cart = launchRef.current -- 975
										if info then -- 975
											info:perform(Move( -- 976
												duration, -- 976
												info.position, -- 976
												Vec2(0, offset), -- 976
												Ease.OutCubic -- 976
											)) -- 976
										end -- 976
										if author then -- 976
											author:perform(Move( -- 978
												duration, -- 980
												author.position, -- 981
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 982
												Ease.OutCubic -- 983
											)) -- 983
										end -- 983
										if not horizontal then -- 983
											restCoverY = coverY + coverHeight / 2 + offset -- 987
											if cart then -- 987
												cart:perform(Move( -- 988
													duration, -- 988
													cart.position, -- 988
													Vec2(cart.x, restCoverY), -- 988
													Ease.OutCubic -- 988
												)) -- 988
											end -- 988
											if count then -- 988
												count:perform(Move( -- 989
													duration, -- 989
													count.position, -- 989
													Vec2(count.x, infoTop + 28 + offset), -- 989
													Ease.OutCubic -- 989
												)) -- 989
											end -- 989
										end -- 989
									end -- 968
								} -- 968
							) -- 968
						) -- 968
						local ____React_createElement_55 = React.createElement -- 968
						local ____temp_54 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 968
						local ____temp_51 -- 994
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 994
							____temp_51 = React.createElement( -- 994
								"node", -- 994
								nil, -- 994
								React.createElement( -- 994
									"draw-node", -- 994
									{x = 13, y = 22}, -- 994
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 994
								), -- 994
								React.createElement("label", { -- 994
									x = 13, -- 994
									y = 22, -- 994
									fontName = fontName, -- 994
									fontSize = 13, -- 994
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 994
									color3 = 16777215 -- 994
								}), -- 994
								React.createElement( -- 994
									"label", -- 994
									{ -- 994
										x = 36, -- 994
										y = 22, -- 994
										anchorX = 0, -- 994
										fontName = fontName, -- 994
										fontSize = 14, -- 994
										text = conciseDescription( -- 994
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1002
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1002
										), -- 1002
										color3 = goTheme.text, -- 1002
										alignment = "Left" -- 1002
									} -- 1002
								) -- 1002
							) -- 1002
						else -- 1002
							____temp_51 = nil -- 1005
						end -- 1005
						local ____temp_52 -- 1006
						if activePage and canManage then -- 1006
							____temp_52 = React.createElement(MobileButton, { -- 1006
								tag = "mobile-feed-manage", -- 1006
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1006
								y = 0, -- 1006
								width = actionWidth, -- 1006
								height = actionHeight, -- 1006
								fontSize = actionFontSize, -- 1006
								text = zh and "管理" or "Manage", -- 1006
								disabled = preparing or transitioning ~= false, -- 1006
								onTapped = openManagement -- 1006
							}) -- 1006
						else -- 1006
							____temp_52 = nil -- 1010
						end -- 1010
						local ____temp_53 -- 1011
						if not entry.webPlayUrl or entry.sourceUrl then -- 1011
							____temp_53 = React.createElement( -- 1011
								MobileButton, -- 1012
								{ -- 1012
									tag = activePage and "mobile-feed-remix" or nil, -- 1012
									x = infoWidth - 2 * actionWidth - actionGap, -- 1012
									y = 0, -- 1012
									width = actionWidth, -- 1012
									height = actionHeight, -- 1012
									fontSize = actionFontSize, -- 1012
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1012
									disabled = not activePage or preparing or transitioning ~= false, -- 1012
									onTapped = function() return commit("remix") end -- 1012
								} -- 1012
							) -- 1012
						else -- 1012
							____temp_53 = nil -- 1023
						end -- 1023
						__TS__SparseArrayPush( -- 1023
							____array_56, -- 1023
							____React_createElement_55( -- 1023
								"node", -- 1023
								____temp_54, -- 1023
								____temp_51, -- 1023
								____temp_52, -- 1023
								____temp_53, -- 1023
								React.createElement( -- 1023
									MobileButton, -- 1024
									{ -- 1024
										tag = activePage and "mobile-feed-play" or nil, -- 1024
										x = infoWidth - actionWidth, -- 1024
										y = 0, -- 1024
										width = actionWidth, -- 1024
										height = actionHeight, -- 1024
										fontSize = actionFontSize, -- 1024
										text = entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play"), -- 1024
										primary = true, -- 1024
										disabled = not activePage or preparing or transitioning ~= false, -- 1024
										onTapped = function() return commit("play") end -- 1024
									} -- 1024
								) -- 1024
							) -- 1024
						) -- 1024
						return ____React_createElement_60( -- 908
							"node", -- 908
							____temp_58, -- 908
							____React_createElement_result_59, -- 908
							____temp_50, -- 908
							____React_createElement_57(__TS__SparseArraySpread(____array_56)) -- 908
						) -- 908
					end -- 903
				) -- 903
				local ____temp_61 -- 1041
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1041
					____temp_61 = React.createElement("label", { -- 1041
						x = infoX, -- 1041
						y = gestureHintY, -- 1041
						anchorX = 0, -- 1041
						fontName = fontName, -- 1041
						fontSize = 11, -- 1041
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 1041
						textWidth = infoWidth, -- 1041
						alignment = "Left", -- 1041
						color3 = goTheme.muted -- 1041
					}) -- 1041
				else -- 1041
					____temp_61 = nil -- 1060
				end -- 1060
				____temp_67 = ____React_createElement_66( -- 894
					"clip-node", -- 894
					____temp_65, -- 894
					____React_createElement_64("node", ____temp_62, ____TS__ArrayMap_result_63, ____temp_61) -- 894
				) -- 894
			else -- 894
				____temp_67 = React.createElement( -- 1063
					"node", -- 1063
					nil, -- 1063
					React.createElement("label", { -- 1063
						x = left + usableWidth / 2, -- 1063
						y = bottom + usableHeight / 2 + 20, -- 1063
						fontName = fontName, -- 1063
						fontSize = 22, -- 1063
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1063
						color3 = goTheme.text -- 1063
					}), -- 1063
					React.createElement("label", { -- 1063
						x = left + usableWidth / 2, -- 1063
						y = bottom + usableHeight / 2 - 28, -- 1063
						fontName = fontName, -- 1063
						fontSize = 14, -- 1063
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1063
						textWidth = usableWidth - 48, -- 1063
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1063
					}) -- 1063
				) -- 1063
			end -- 1063
			____createOpen_68 = ____temp_67 -- 894
		end -- 894
		__TS__SparseArrayPush(____array_94, ____createOpen_68) -- 894
		local ____temp_69 -- 1084
		if not createOpen and item == nil and tab == "local" then -- 1084
			____temp_69 = React.createElement( -- 1084
				"node", -- 1084
				nil, -- 1084
				React.createElement(MobileButton, { -- 1084
					tag = "mobile-empty-new", -- 1084
					x = left + 20, -- 1084
					y = bottom + 24, -- 1084
					width = (usableWidth - 52) / 2, -- 1084
					text = zh and "新建作品" or "New game", -- 1084
					onTapped = openCreate -- 1084
				}), -- 1084
				React.createElement( -- 1084
					MobileButton, -- 1094
					{ -- 1094
						tag = "mobile-empty-import", -- 1094
						x = left + 32 + (usableWidth - 52) / 2, -- 1094
						y = bottom + 24, -- 1094
						width = (usableWidth - 52) / 2, -- 1094
						text = zh and "导入作品包" or "Import package", -- 1094
						fontSize = 15, -- 1094
						primary = true, -- 1094
						onTapped = function() return openPackage("add", nil, true) end -- 1094
					} -- 1094
				) -- 1094
			) -- 1094
		else -- 1094
			____temp_69 = nil -- 1105
		end -- 1105
		__TS__SparseArrayPush(____array_94, ____temp_69) -- 1105
		local ____temp_70 -- 1106
		if item == nil and tab == "discover" and syncDiscover then -- 1106
			____temp_70 = React.createElement( -- 1106
				MobileButton, -- 1107
				{ -- 1107
					tag = "mobile-feed-empty-index", -- 1107
					x = left + (usableWidth - 160) / 2, -- 1107
					y = bottom + 24, -- 1107
					width = 160, -- 1107
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1107
					onTapped = function() -- 1107
						if discoverError ~= "" then -- 1107
							refreshDiscover(true) -- 1113
						else -- 1113
							openProjectIndex() -- 1113
						end -- 1113
					end -- 1113
				} -- 1113
			) -- 1113
		else -- 1113
			____temp_70 = nil -- 1115
		end -- 1115
		__TS__SparseArrayPush(____array_94, ____temp_70) -- 1115
		local ____React_createElement_75 = React.createElement -- 1115
		local ____array_74 = __TS__SparseArrayNew( -- 1115
			"node", -- 1115
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1115
			React.createElement(RoundedSurface, { -- 1115
				x = 0, -- 1115
				y = bottom + usableHeight - 76, -- 1115
				width = width, -- 1115
				height = height - bottom - usableHeight + 76, -- 1115
				radius = 0, -- 1115
				fillColor = goTheme.backgroundTop -- 1115
			}) -- 1115
		) -- 1115
		local ____settingsOpen_71 -- 1125
		if settingsOpen then -- 1125
			____settingsOpen_71 = React.createElement("node", { -- 1125
				width = width, -- 1125
				height = height, -- 1125
				anchorX = 0, -- 1125
				anchorY = 0, -- 1125
				touchEnabled = true, -- 1125
				swallowTouches = true, -- 1125
				onTapped = closeSettings -- 1125
			}) -- 1125
		else -- 1125
			____settingsOpen_71 = nil -- 1135
		end -- 1135
		__TS__SparseArrayPush( -- 1135
			____array_74, -- 1135
			____settingsOpen_71, -- 1135
			React.createElement( -- 1135
				"node", -- 1135
				{ -- 1135
					tag = "mobile-feed-scene-toggle", -- 1135
					x = left + 20, -- 1135
					y = bottom + usableHeight - 58, -- 1135
					width = 140, -- 1135
					height = 40, -- 1135
					anchorX = 0, -- 1135
					anchorY = 0, -- 1135
					touchEnabled = not preparing and not transitioning, -- 1135
					swallowTouches = true, -- 1135
					onMount = pressFeedback, -- 1135
					onTapped = function() -- 1135
						____local = getLocalEntries() -- 1148
						setTab(tab == "local" and "discover" or "local") -- 1149
					end -- 1147
				}, -- 1147
				React.createElement( -- 1147
					"node", -- 1147
					{ref = swapRef, x = 8, y = 20}, -- 1147
					React.createElement(GoIcon, { -- 1147
						name = "swap", -- 1147
						x = -8, -- 1147
						y = -8, -- 1147
						size = 16, -- 1147
						color = goTheme.brand -- 1147
					}) -- 1147
				), -- 1147
				React.createElement("label", { -- 1147
					x = 27, -- 1147
					y = 20, -- 1147
					anchorX = 0, -- 1147
					fontName = goTheme.headingFont, -- 1147
					fontSize = 17, -- 1147
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1147
					color3 = goTheme.text, -- 1147
					alignment = "Left" -- 1147
				}), -- 1147
				React.createElement("label", { -- 1147
					x = zh and 76 or 104, -- 1147
					y = 20, -- 1147
					anchorX = 0, -- 1147
					fontName = fontName, -- 1147
					fontSize = 11, -- 1147
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1147
					color3 = goTheme.muted, -- 1147
					alignment = "Left" -- 1147
				}) -- 1147
			) -- 1147
		) -- 1147
		local ____options_createProject_72 -- 1176
		if options.createProject then -- 1176
			____options_createProject_72 = React.createElement(MobileNewButton, { -- 1176
				tag = "mobile-feed-create", -- 1176
				x = left + usableWidth - 140, -- 1176
				y = bottom + usableHeight - 54, -- 1176
				text = zh and "制造" or "Create", -- 1176
				onTapped = openCreate -- 1176
			}) -- 1176
		else -- 1176
			____options_createProject_72 = nil -- 1184
		end -- 1184
		__TS__SparseArrayPush( -- 1184
			____array_74, -- 1184
			____options_createProject_72, -- 1184
			React.createElement( -- 1184
				"node", -- 1184
				{ -- 1184
					onMount = pressFeedback, -- 1184
					tag = "mobile-feed-settings", -- 1184
					x = left + usableWidth - 52, -- 1184
					y = bottom + usableHeight - 56, -- 1184
					width = 36, -- 1184
					height = 36, -- 1184
					anchorX = 0, -- 1184
					anchorY = 0, -- 1184
					touchEnabled = not preparing and not transitioning, -- 1184
					swallowTouches = true, -- 1184
					onTapped = function() -- 1184
						cancelGuide() -- 1197
						if settingsOpen then -- 1197
							closeSettings() -- 1198
						else -- 1198
							settingsOpen = true -- 1200
							render() -- 1201
						end -- 1201
					end -- 1196
				}, -- 1196
				React.createElement( -- 1196
					"node", -- 1196
					{ -- 1196
						ref = gearRef, -- 1196
						x = 18, -- 1196
						y = 18, -- 1196
						onMount = function(node) -- 1196
							if settingsOpen and not App.reducedMotion then -- 1196
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1210
							end -- 1210
						end -- 1209
					}, -- 1209
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1209
				) -- 1209
			) -- 1209
		) -- 1209
		local ____settingsOpen_73 -- 1216
		if settingsOpen then -- 1216
			____settingsOpen_73 = React.createElement( -- 1216
				"node", -- 1216
				{ -- 1216
					ref = menuRef, -- 1216
					tag = "mobile-feed-settings-menu", -- 1216
					x = left + usableWidth - 20, -- 1216
					y = bottom + usableHeight - 64, -- 1216
					width = 174, -- 1216
					height = settingsHeight, -- 1216
					anchorX = 1, -- 1216
					anchorY = 1, -- 1216
					onMount = function(node) return node:perform(Spawn( -- 1216
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1229
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1230
					)) end -- 1230
				}, -- 1230
				React.createElement(RoundedSurface, { -- 1230
					width = 174, -- 1230
					height = settingsHeight, -- 1230
					radius = 12, -- 1230
					fillColor = goTheme.panel, -- 1230
					borderWidth = goTheme.borderWidth, -- 1230
					borderColor = goTheme.border, -- 1230
					shadow = true -- 1230
				}), -- 1230
				__TS__ArrayMap( -- 1244
					settingsActions, -- 1244
					function(____, action, i) return React.createElement( -- 1244
						"node", -- 1244
						{ -- 1244
							tag = action.tag, -- 1244
							x = 6, -- 1244
							y = settingsHeight - 48 * (i + 1), -- 1244
							width = 162, -- 1244
							height = 42, -- 1244
							anchorX = 0, -- 1244
							anchorY = 0, -- 1244
							touchEnabled = true, -- 1244
							swallowTouches = true, -- 1244
							onMount = pressFeedback, -- 1244
							onTapped = function() -- 1244
								settingsOpen = false -- 1249
								render() -- 1250
								action.run() -- 1251
							end -- 1248
						}, -- 1248
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1248
						React.createElement("label", { -- 1248
							x = 38, -- 1248
							y = 21, -- 1248
							anchorX = 0, -- 1248
							fontName = fontName, -- 1248
							fontSize = 13, -- 1248
							text = action.text, -- 1248
							color3 = goTheme.text, -- 1248
							alignment = "Left" -- 1248
						}) -- 1248
					) end -- 1248
				) -- 1248
			) -- 1248
		else -- 1248
			____settingsOpen_73 = nil -- 1259
		end -- 1259
		__TS__SparseArrayPush(____array_74, ____settingsOpen_73) -- 1259
		__TS__SparseArrayPush( -- 1259
			____array_94, -- 1259
			____React_createElement_75(__TS__SparseArraySpread(____array_74)) -- 1259
		) -- 1259
		local ____temp_77 -- 1262
		if managementOpen and canManage and item then -- 1262
			____temp_77 = (function() -- 1262
				local menuWidth = math.min(208, infoWidth) -- 1263
				local ____array_76 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1263
					tag = "mobile-feed-share", -- 1265
					text = zh and "分享作品" or "Share game", -- 1265
					action = function() -- 1265
						closeManagement() -- 1265
						openPackage("share") -- 1265
					end -- 1265
				}}) or ({}))) -- 1265
				__TS__SparseArrayPush( -- 1265
					____array_76, -- 1265
					table.unpack(canSync and ({{ -- 1266
						tag = "mobile-feed-sync", -- 1266
						text = zh and "同步上游" or "Sync upstream", -- 1266
						action = function() -- 1266
							managementOpen = false -- 1266
							synchronize(item, false) -- 1266
						end -- 1266
					}}) or ({})) -- 1266
				) -- 1266
				local actions = {__TS__SparseArraySpread(____array_76)} -- 1264
				local menuPadding = 12 -- 1268
				local actionGap = 8 -- 1269
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1270
				return React.createElement( -- 1271
					"node", -- 1271
					{ -- 1271
						tag = "mobile-feed-management-menu", -- 1271
						order = 1500, -- 1271
						renderOrder = 1500, -- 1271
						renderGroup = true, -- 1271
						width = width, -- 1271
						height = height, -- 1271
						anchorX = 0, -- 1271
						anchorY = 0, -- 1271
						touchEnabled = true, -- 1271
						swallowTouches = true, -- 1271
						onTapped = closeManagement -- 1271
					}, -- 1271
					React.createElement( -- 1271
						"draw-node", -- 1271
						{x = width / 2, y = height / 2}, -- 1271
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1271
					), -- 1271
					React.createElement( -- 1271
						"node", -- 1271
						{ -- 1271
							x = infoX + infoWidth - menuWidth, -- 1271
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1271
							width = menuWidth, -- 1271
							height = menuHeight, -- 1271
							anchorX = 0, -- 1271
							anchorY = 0, -- 1271
							touchEnabled = true, -- 1271
							swallowTouches = true -- 1271
						}, -- 1271
						React.createElement( -- 1271
							"draw-node", -- 1271
							{renderOrder = 1}, -- 1271
							React.createElement( -- 1271
								"polygon-shape", -- 1271
								{ -- 1271
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1271
									fillColor = colors.panelRaised, -- 1271
									borderWidth = goTheme.borderWidth / 2, -- 1271
									borderColor = colors.border -- 1271
								} -- 1271
							) -- 1271
						), -- 1271
						__TS__ArrayMap( -- 1277
							actions, -- 1277
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1277
								key = action.tag, -- 1277
								tag = action.tag, -- 1277
								x = menuPadding, -- 1277
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1277
								width = menuWidth - menuPadding * 2, -- 1277
								text = action.text, -- 1277
								fontSize = 15, -- 1277
								onTapped = action.action -- 1277
							}) end -- 1277
						) -- 1277
					) -- 1277
				) -- 1277
			end)() -- 1262
		else -- 1262
			____temp_77 = nil -- 1282
		end -- 1282
		__TS__SparseArrayPush(____array_94, ____temp_77) -- 1282
		local ____syncConfirmation_78 -- 1283
		if syncConfirmation then -- 1283
			____syncConfirmation_78 = React.createElement( -- 1283
				"node", -- 1283
				{ -- 1283
					tag = "mobile-feed-sync-confirmation", -- 1283
					order = 2000, -- 1283
					renderOrder = 2000, -- 1283
					renderGroup = true, -- 1283
					width = width, -- 1283
					height = height, -- 1283
					anchorX = 0, -- 1283
					anchorY = 0, -- 1283
					touchEnabled = true, -- 1283
					swallowTouches = true, -- 1283
					onTapped = function() -- 1283
					end -- 1284
				}, -- 1284
				React.createElement( -- 1284
					"draw-node", -- 1284
					nil, -- 1284
					React.createElement("rect-shape", { -- 1284
						centerX = width / 2, -- 1284
						centerY = height / 2, -- 1284
						width = width, -- 1284
						height = height, -- 1284
						fillColor = 3490318859 -- 1284
					}) -- 1284
				), -- 1284
				React.createElement( -- 1284
					"node", -- 1284
					{ -- 1284
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1284
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1284
						width = math.min(440, usableWidth - 24), -- 1284
						height = math.min(310, usableHeight - 24), -- 1284
						anchorX = 0, -- 1284
						anchorY = 0 -- 1284
					}, -- 1284
					React.createElement( -- 1284
						"draw-node", -- 1284
						{renderOrder = 1}, -- 1284
						React.createElement( -- 1284
							"polygon-shape", -- 1284
							{ -- 1284
								verts = roundedRectVerts( -- 1284
									math.min(440, usableWidth - 24), -- 1288
									math.min(310, usableHeight - 24), -- 1288
									24 -- 1288
								), -- 1288
								fillColor = goTheme.panel, -- 1288
								borderWidth = goTheme.borderWidth / 2, -- 1288
								borderColor = goTheme.border -- 1288
							} -- 1288
						) -- 1288
					), -- 1288
					React.createElement( -- 1288
						"label", -- 1288
						{ -- 1288
							x = 20, -- 1288
							y = math.min(310, usableHeight - 24) - 32, -- 1288
							anchorX = 0, -- 1288
							fontName = fontName, -- 1288
							fontSize = 20, -- 1288
							color3 = goTheme.text, -- 1288
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1288
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1288
							alignment = "Left", -- 1288
							renderOrder = 2 -- 1288
						} -- 1288
					), -- 1288
					React.createElement( -- 1288
						"label", -- 1288
						{ -- 1288
							x = 20, -- 1288
							y = math.min(310, usableHeight - 24) - 82, -- 1288
							anchorX = 0, -- 1288
							fontName = fontName, -- 1288
							fontSize = 13, -- 1288
							color3 = goTheme.muted, -- 1288
							text = conciseDescription(syncFailure, 90), -- 1288
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1288
							alignment = "Left", -- 1288
							renderOrder = 2 -- 1288
						} -- 1288
					), -- 1288
					React.createElement( -- 1288
						"label", -- 1288
						{ -- 1288
							x = 20, -- 1288
							y = math.min(310, usableHeight - 24) - 158, -- 1288
							anchorX = 0, -- 1288
							fontName = fontName, -- 1288
							fontSize = 14, -- 1288
							color3 = goTheme.danger, -- 1288
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1288
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1288
							alignment = "Left", -- 1288
							renderOrder = 2 -- 1288
						} -- 1288
					), -- 1288
					React.createElement( -- 1288
						OverlayActionButton, -- 1297
						{ -- 1297
							tag = "mobile-feed-sync-cancel", -- 1297
							x = 20, -- 1297
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1297
							text = zh and "保留本地" or "Keep local", -- 1297
							onTapped = dismissSyncConfirmation -- 1297
						} -- 1297
					), -- 1297
					React.createElement( -- 1297
						OverlayActionButton, -- 1299
						{ -- 1299
							tag = "mobile-feed-sync-force", -- 1299
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1299
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1299
							text = zh and "强制同步" or "Force sync", -- 1299
							danger = true, -- 1299
							onTapped = function() -- 1299
								if syncConfirmation then -- 1299
									synchronize(syncConfirmation, true) -- 1300
								end -- 1300
							end -- 1300
						} -- 1300
					) -- 1300
				) -- 1300
			) -- 1300
		else -- 1300
			____syncConfirmation_78 = nil -- 1302
		end -- 1302
		__TS__SparseArrayPush(____array_94, ____syncConfirmation_78) -- 1302
		local ____preparing_85 -- 1303
		if preparing then -- 1303
			local ____React_createElement_84 = React.createElement -- 1303
			local ____array_83 = __TS__SparseArrayNew( -- 1303
				"node", -- 1303
				{ -- 1303
					tag = "mobile-feed-download", -- 1303
					order = 2000, -- 1303
					width = width, -- 1303
					height = height, -- 1303
					anchorX = 0, -- 1303
					anchorY = 0, -- 1303
					touchEnabled = true, -- 1303
					swallowTouches = true -- 1303
				}, -- 1303
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1303
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1303
				React.createElement("label", { -- 1303
					x = width / 2, -- 1303
					y = height / 2 + 12, -- 1303
					fontName = fontName, -- 1303
					fontSize = 16, -- 1303
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1303
					color3 = goTheme.text -- 1303
				}) -- 1303
			) -- 1303
			local ____React_createElement_82 = React.createElement -- 1303
			local ____temp_80 = {tag = "mobile-feed-download-track"} -- 1303
			local ____React_createElement_result_81 = React.createElement(RoundedSurface, { -- 1303
				x = width / 2 - 100, -- 1303
				y = height / 2 - 24, -- 1303
				width = 200, -- 1303
				height = 5, -- 1303
				radius = 2.5, -- 1303
				fillColor = goTheme.border -- 1303
			}) -- 1303
			local ____temp_79 -- 1325
			if prepareProgress > 0 then -- 1325
				____temp_79 = React.createElement(RoundedSurface, { -- 1325
					x = width / 2 - 100, -- 1325
					y = height / 2 - 24, -- 1325
					width = 200 * prepareProgress, -- 1325
					height = 5, -- 1325
					radius = 2.5, -- 1325
					fillColor = goTheme.brand -- 1325
				}) -- 1325
			else -- 1325
				____temp_79 = nil -- 1334
			end -- 1334
			__TS__SparseArrayPush( -- 1334
				____array_83, -- 1334
				____React_createElement_82("node", ____temp_80, ____React_createElement_result_81, ____temp_79), -- 1334
				React.createElement( -- 1334
					"label", -- 1334
					{ -- 1334
						tag = "mobile-feed-download-percent", -- 1334
						x = width / 2, -- 1334
						y = height / 2 - 55, -- 1334
						fontName = fontName, -- 1334
						fontSize = 12, -- 1334
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1334
						textWidth = usableWidth - 64, -- 1334
						color3 = goTheme.muted -- 1334
					} -- 1334
				), -- 1334
				React.createElement(MobileButton, { -- 1334
					tag = "mobile-feed-download-cancel", -- 1334
					x = width / 2 - 52, -- 1334
					y = height / 2 - 116, -- 1334
					width = 104, -- 1334
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1334
					danger = true, -- 1334
					disabled = prepareCanceled, -- 1334
					onTapped = cancelPrepare -- 1334
				}) -- 1334
			) -- 1334
			____preparing_85 = ____React_createElement_84(__TS__SparseArraySpread(____array_83)) -- 1303
		else -- 1303
			____preparing_85 = nil -- 1350
		end -- 1350
		__TS__SparseArrayPush(____array_94, ____preparing_85) -- 1350
		local ____createOpen_93 -- 1351
		if createOpen then -- 1351
			____createOpen_93 = (function() -- 1352
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1353
				local sheetWidth = usableWidth -- 1354
				local contentWidth = sheetWidth - 40 -- 1355
				local actionGap = 12 -- 1356
				local actionsWidth = shortLandscape and math.min( -- 1357
					300, -- 1357
					math.floor(contentWidth * 0.42) -- 1357
				) or contentWidth -- 1357
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1358
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1359
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1360
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1361
				local ____React_createElement_92 = React.createElement -- 1361
				local ____array_91 = __TS__SparseArrayNew( -- 1361
					"node", -- 1361
					{ -- 1361
						tag = "mobile-project-create-sheet", -- 1361
						order = 10000, -- 1361
						width = width, -- 1361
						height = height, -- 1361
						anchorX = 0, -- 1361
						anchorY = 0, -- 1361
						touchEnabled = true, -- 1361
						swallowTouches = true -- 1361
					}, -- 1361
					React.createElement( -- 1361
						"node", -- 1361
						{ -- 1361
							tag = "mobile-project-create-focus-observer", -- 1361
							order = 1000, -- 1361
							width = width, -- 1361
							height = height, -- 1361
							anchorX = 0, -- 1361
							anchorY = 0, -- 1361
							touchEnabled = true, -- 1361
							swallowTouches = false, -- 1361
							swallowMouseWheel = false, -- 1361
							onTapFilter = function(touch) -- 1361
								touch.enabled = false -- 1384
								if not canEditCreate() then -- 1384
									return -- 1385
								end -- 1385
								local input = createInputRef.current -- 1386
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1387
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1388
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1389
								if not inside then -- 1389
									blurCreateInput() -- 1390
								end -- 1390
							end -- 1383
						} -- 1383
					), -- 1383
					React.createElement( -- 1383
						"draw-node", -- 1383
						{ -- 1383
							tag = "mobile-project-create-backdrop", -- 1383
							order = 0, -- 1383
							renderOrder = 0, -- 1383
							x = width / 2, -- 1383
							y = height / 2 -- 1383
						}, -- 1383
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1383
					) -- 1383
				) -- 1383
				local ____React_createElement_90 = React.createElement -- 1383
				local ____array_89 = __TS__SparseArrayNew( -- 1383
					"node", -- 1383
					{ -- 1383
						ref = createPanelRef, -- 1383
						order = 10, -- 1383
						renderOrder = 10, -- 1383
						x = left, -- 1383
						y = bottom, -- 1383
						width = sheetWidth, -- 1383
						height = sheetHeight, -- 1383
						anchorX = 0, -- 1383
						anchorY = 0, -- 1383
						touchEnabled = true, -- 1383
						swallowTouches = true -- 1383
					}, -- 1383
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1383
					React.createElement("label", { -- 1383
						x = 20, -- 1383
						y = sheetHeight - 24, -- 1383
						anchorX = 0, -- 1383
						anchorY = 1, -- 1383
						fontName = fontName, -- 1383
						fontSize = 22, -- 1383
						text = zh and "新建项目" or "New project", -- 1383
						color3 = goTheme.text, -- 1383
						alignment = "Left" -- 1383
					}), -- 1383
					__TS__ArrayMap( -- 1427
						{"typescript", "lua"}, -- 1427
						function(____, language, i) return React.createElement( -- 1427
							MobileChoiceButton, -- 1428
							{ -- 1428
								tag = "mobile-project-create-language-" .. language, -- 1428
								x = 20 + i * 144, -- 1428
								y = sheetHeight - 98, -- 1428
								width = language == "lua" and 84 or 132, -- 1428
								text = language == "lua" and "Lua" or "TypeScript", -- 1428
								selected = createLanguage == language, -- 1428
								renderOrder = 10, -- 1428
								onTapped = function() -- 1428
									if not canEditCreate() then -- 1428
										return -- 1437
									end -- 1437
									blurCreateInput() -- 1438
									createLanguage = language -- 1439
									render() -- 1440
								end -- 1436
							} -- 1436
						) end -- 1436
					), -- 1436
					React.createElement("label", { -- 1436
						x = 20, -- 1436
						y = sheetHeight - 110, -- 1436
						anchorX = 0, -- 1436
						anchorY = 1, -- 1436
						fontName = fontName, -- 1436
						fontSize = 14, -- 1436
						text = zh and "项目名称" or "Project name", -- 1436
						color3 = goTheme.muted, -- 1436
						alignment = "Left" -- 1436
					}) -- 1436
				) -- 1436
				local ____keptInput_88 -- 1455
				if keptInput then -- 1455
					____keptInput_88 = nil -- 1455
				else -- 1455
					____keptInput_88 = React.createElement("node", { -- 1455
						tag = "mobile-project-create-input", -- 1455
						ref = createInputRef, -- 1455
						renderOrder = 10, -- 1455
						x = 20, -- 1455
						y = sheetHeight - createInputTop - createInputHeight, -- 1455
						width = inputWidth, -- 1455
						height = createInputHeight, -- 1455
						anchorX = 0, -- 1455
						anchorY = 0, -- 1455
						onMount = createInput.mount -- 1455
					}) -- 1455
				end -- 1455
				__TS__SparseArrayPush( -- 1455
					____array_89, -- 1455
					____keptInput_88, -- 1455
					React.createElement("label", { -- 1455
						tag = "mobile-project-create-error", -- 1455
						x = 20, -- 1455
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1455
						anchorX = 0, -- 1455
						anchorY = 1, -- 1455
						fontName = fontName, -- 1455
						fontSize = 12, -- 1455
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1455
						textWidth = inputWidth, -- 1455
						alignment = "Left", -- 1455
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1455
					}), -- 1455
					React.createElement(MobileButton, { -- 1455
						tag = "mobile-project-create-cancel", -- 1455
						x = actionX, -- 1455
						y = actionY, -- 1455
						width = cancelWidth, -- 1455
						text = zh and "取消" or "Cancel", -- 1455
						renderOrder = 10, -- 1455
						onTapped = closeCreate -- 1455
					}), -- 1455
					React.createElement( -- 1455
						MobileButton, -- 1497
						{ -- 1497
							tag = "mobile-project-create-submit", -- 1497
							x = actionX + cancelWidth + actionGap, -- 1497
							y = actionY, -- 1497
							width = actionsWidth - cancelWidth - actionGap, -- 1497
							text = zh and "开始制造" or "Start creating", -- 1497
							primary = true, -- 1497
							renderOrder = 10, -- 1497
							onTapped = function() -- 1497
								if not dismissedCreateComposition then -- 1497
									submitCreate() -- 1506
								end -- 1506
								dismissedCreateComposition = false -- 1507
							end -- 1505
						} -- 1505
					) -- 1505
				) -- 1505
				__TS__SparseArrayPush( -- 1505
					____array_91, -- 1505
					____React_createElement_90(__TS__SparseArraySpread(____array_89)) -- 1505
				) -- 1505
				return ____React_createElement_92(__TS__SparseArraySpread(____array_91)) -- 1362
			end)() -- 1352
		else -- 1352
			____createOpen_93 = nil -- 1514
		end -- 1514
		__TS__SparseArrayPush(____array_94, ____createOpen_93) -- 1514
		__TS__SparseArrayPush( -- 1514
			____array_97, -- 1514
			____React_createElement_95(__TS__SparseArraySpread(____array_94)) -- 1514
		) -- 1514
		local ____projectIndexOpen_96 -- 1516
		if projectIndexOpen then -- 1516
			____projectIndexOpen_96 = React.createElement( -- 1516
				ProjectIndex, -- 1517
				{ -- 1517
					entries = entries(), -- 1517
					kind = tab, -- 1517
					current = current(), -- 1517
					x = left, -- 1517
					y = bottom, -- 1517
					width = usableWidth, -- 1517
					height = usableHeight, -- 1517
					zh = zh, -- 1517
					discoverEmptyTitle = discoverEmptyTitle, -- 1517
					refreshing = catalogSyncing, -- 1517
					refreshStatus = catalogStatus, -- 1517
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1517
					onStatusReady = function(____, update) -- 1517
						catalogStatusView = update -- 1531
					end, -- 1530
					onClose = function() -- 1530
						projectIndexOpen = false -- 1534
						render() -- 1535
					end, -- 1533
					onSelect = function(____, entry) -- 1533
						projectIndexOpen = false -- 1538
						local location = resolveFeedLocation(____local, discover, entry) -- 1539
						tab = location.tab -- 1540
						index = location.index -- 1541
						render() -- 1542
					end -- 1537
				} -- 1537
			) -- 1537
		else -- 1537
			____projectIndexOpen_96 = nil -- 1545
		end -- 1545
		__TS__SparseArrayPush(____array_97, ____projectIndexOpen_96) -- 1545
		local scene = ____toNode_99(____React_createElement_98(__TS__SparseArraySpread(____array_97))) -- 727
		if scene ~= nil then -- 727
			host:addChild(scene) -- 1548
		end -- 1548
		if keptInput and createPanelRef.current then -- 1548
			keptInput.position = Vec2( -- 1550
				20, -- 1550
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1550
			) -- 1550
			createPanelRef.current:addChild(keptInput) -- 1551
		end -- 1551
		createInput.refresh() -- 1553
		if restoreFocus and not keptInput and createOpen then -- 1553
			createInput.focus(false) -- 1554
		end -- 1554
	end -- 638
	attachGamepad( -- 1557
		host, -- 1557
		{ -- 1557
			initialTag = "mobile-feed-play", -- 1558
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1559
			onActive = function() -- 1560
				gamepadUsed = true -- 1561
				render() -- 1562
			end, -- 1560
			onScroll = function(amount) -- 1564
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1564
					local ____opt_100 = findGamepadNode(host, "mobile-feed-description") -- 1564
					if ____opt_100 ~= nil then -- 1564
						____opt_100:emit("GamepadScroll", amount) -- 1566
					end -- 1566
				end -- 1566
			end, -- 1564
			onBack = function() -- 1569
				if preparing then -- 1569
					cancelPrepare() -- 1570
				elseif managementOpen then -- 1570
					closeManagement() -- 1571
				elseif syncConfirmation then -- 1571
					dismissSyncConfirmation() -- 1572
				elseif projectIndexOpen then -- 1572
					projectIndexOpen = false -- 1573
					render() -- 1573
				elseif createInput.isFocused() then -- 1573
					blurCreateInput() -- 1574
				elseif createOpen then -- 1574
					closeCreate() -- 1575
				elseif settingsOpen then -- 1575
					settingsOpen = false -- 1577
					render() -- 1578
				else -- 1578
					switchMode() -- 1579
				end -- 1579
			end, -- 1569
			onActivate = function(target) -- 1581
				if target.tag == "mobile-project-create-input" then -- 1581
					target:emit("GamepadActivate") -- 1582
				else -- 1582
					if createInput.isComposing() then -- 1582
						blurCreateInput() -- 1585
						return -- 1586
					end -- 1586
					blurCreateInput() -- 1588
					dismissedCreateComposition = false -- 1589
					target:emit("Tapped") -- 1590
				end -- 1590
			end, -- 1581
			onButton = function(button) -- 1593
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1593
					return false -- 1594
				end -- 1594
				repeat -- 1594
					local ____switch235 = button -- 1594
					local ____cond235 = ____switch235 == "dpup" -- 1594
					if ____cond235 then -- 1594
						commit("previous") -- 1597
						return true -- 1598
					end -- 1598
					____cond235 = ____cond235 or ____switch235 == "dpdown" -- 1598
					if ____cond235 then -- 1598
						commit("next") -- 1600
						return true -- 1601
					end -- 1601
					____cond235 = ____cond235 or ____switch235 == "leftshoulder" -- 1601
					if ____cond235 then -- 1601
						setTab("discover") -- 1603
						return true -- 1604
					end -- 1604
					____cond235 = ____cond235 or ____switch235 == "rightshoulder" -- 1604
					if ____cond235 then -- 1604
						setTab("local") -- 1606
						return true -- 1607
					end -- 1607
					____cond235 = ____cond235 or ____switch235 == "back" -- 1607
					if ____cond235 then -- 1607
						settingsOpen = true -- 1609
						render() -- 1610
						return true -- 1611
					end -- 1611
					____cond235 = ____cond235 or ____switch235 == "x" -- 1611
					if ____cond235 then -- 1611
						commit("remix") -- 1613
						return true -- 1614
					end -- 1614
					____cond235 = ____cond235 or ____switch235 == "y" -- 1614
					if ____cond235 then -- 1614
						local ____opt_102 = findGamepadNode(host, "mobile-feed-create") -- 1614
						if ____opt_102 ~= nil then -- 1614
							____opt_102:emit("Tapped") -- 1616
						end -- 1616
						return true -- 1617
					end -- 1617
					____cond235 = ____cond235 or ____switch235 == "start" -- 1617
					if ____cond235 then -- 1617
						openProjectIndex() -- 1619
						return true -- 1620
					end -- 1620
					____cond235 = ____cond235 or ____switch235 == "rightstick" -- 1620
					if ____cond235 then -- 1620
						local ____opt_104 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1620
						if ____opt_104 ~= nil then -- 1620
							____opt_104:emit("Tapped") -- 1622
						end -- 1622
						return true -- 1623
					end -- 1623
					do -- 1623
						return false -- 1625
					end -- 1625
				until true -- 1625
			end -- 1593
		} -- 1593
	) -- 1593
	host:onAppChange(function(setting) -- 1629
		if setting == "Locale" then -- 1629
			local activeEntry = current() -- 1631
			managementOpen = false -- 1632
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1633
			____local = getLocalEntries() -- 1634
			discover = getDiscoverEntries() -- 1635
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1636
			tab = location.tab -- 1637
			index = location.index -- 1638
			render() -- 1639
		elseif setting == "Size" then -- 1639
			render(true) -- 1640
		end -- 1640
	end) -- 1629
	host:onAppEvent(function(event) -- 1642
		if event == "BackButton" then -- 1642
			if preparing then -- 1642
				cancelPrepare() -- 1644
			elseif managementOpen then -- 1644
				closeManagement() -- 1645
			elseif syncConfirmation then -- 1645
				dismissSyncConfirmation() -- 1646
			elseif settingsOpen then -- 1646
				settingsOpen = false -- 1648
				render() -- 1649
			elseif projectIndexOpen then -- 1649
				projectIndexOpen = false -- 1651
				render() -- 1652
			elseif createOpen then -- 1652
				closeCreate() -- 1653
			end -- 1653
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1653
			blurCreateInput() -- 1655
			if transitioning == "play" or transitioning == "remix" then -- 1655
				render() -- 1656
			end -- 1656
		end -- 1656
	end) -- 1642
	host:onCleanup(function() -- 1659
		if updatePanel ~= nil then -- 1659
			updatePanel:removeFromParent(true) -- 1660
		end -- 1660
		blurCreateInput() -- 1661
		active = false -- 1662
		if packagePanel ~= nil then -- 1662
			packagePanel:removeFromParent(true) -- 1663
		end -- 1663
		packagePanel = nil -- 1664
	end) -- 1659
	host:slot( -- 1666
		"RestoreFeedEntry", -- 1666
		function(entry) -- 1666
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1666
				return -- 1667
			end -- 1667
			managementOpen = false -- 1668
			returnEntry = entry -- 1669
			____local = getLocalEntries() -- 1670
			discover = getDiscoverEntries() -- 1671
			local location = resolveFeedLocation(____local, discover, entry) -- 1672
			tab = location.tab -- 1673
			index = location.index -- 1674
			render() -- 1675
		end -- 1666
	) -- 1666
	host:slot( -- 1677
		"SuspendLocalUI", -- 1677
		function() -- 1677
			if packagePanel then -- 1677
				packagePanel.visible = false -- 1678
			end -- 1678
			blurCreateInput() -- 1679
			cancelGuide() -- 1680
			transitionRevision = transitionRevision + 1 -- 1681
			transitioning = false -- 1682
		end -- 1677
	) -- 1677
	host:slot( -- 1684
		"ResumeLocalUI", -- 1684
		function() -- 1684
			if packagePanel then -- 1684
				packagePanel.visible = host.visible -- 1685
			end -- 1685
			leaving = false -- 1686
			render() -- 1687
		end -- 1684
	) -- 1684
	refreshDiscover = function(force) -- 1689
		if not syncDiscover or catalogSyncing or not isActive() then -- 1689
			return -- 1690
		end -- 1690
		catalogSyncing = true -- 1691
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1692
		discoverError = "" -- 1693
		render() -- 1694
		syncDiscover( -- 1695
			function(message) -- 1695
				if not isActive() then -- 1695
					return -- 1696
				end -- 1696
				catalogStatus = message -- 1697
				if catalogStatusView ~= nil then -- 1697
					catalogStatusView(message) -- 1698
				end -- 1698
			end, -- 1695
			function(success, message) -- 1699
				if not isActive() then -- 1699
					return -- 1700
				end -- 1700
				catalogSyncing = false -- 1701
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1702
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1703
				local previousCount = #discover -- 1704
				local refreshed = getDiscoverEntries() -- 1705
				if success or #refreshed > 0 then -- 1705
					discover = refreshed -- 1706
				end -- 1706
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1707
				if not force and not projectIndexOpen then -- 1707
					tab = resolveDiscoverRefreshTab( -- 1710
						tab, -- 1710
						userSelectedTab, -- 1710
						previousCount, -- 1710
						#discover, -- 1710
						#____local -- 1710
					) -- 1710
				end -- 1710
				if selected ~= nil then -- 1710
					local location = resolveFeedLocation(____local, discover, selected) -- 1712
					if location.tab == tab then -- 1712
						index = location.index -- 1713
					end -- 1713
				end -- 1713
				index = normalizeFeedIndex( -- 1715
					index, -- 1715
					#entries() -- 1715
				) -- 1715
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1715
					render() -- 1717
				end -- 1717
			end, -- 1699
			force -- 1718
		) -- 1718
	end -- 1689
	if syncDiscover then -- 1689
		refreshDiscover(false) -- 1720
	else -- 1720
		render() -- 1721
	end -- 1721
	return host -- 1722
end -- 107
return ____exports -- 107