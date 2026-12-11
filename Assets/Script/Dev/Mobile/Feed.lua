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
local colors = goTheme -- 73
local fontName = goTheme.font -- 75
local createSheetHeight = 304 -- 76
local createInputHeight = 44 -- 77
local createInputTop = 140 -- 78
local function OverlayActionButton(props) -- 82
	return React.createElement( -- 83
		"node", -- 83
		{ -- 83
			key = props.key, -- 83
			tag = props.tag, -- 83
			x = props.x, -- 83
			y = props.y or 20, -- 83
			width = props.width, -- 83
			height = 48, -- 83
			anchorX = 0, -- 83
			anchorY = 0, -- 83
			touchEnabled = true, -- 83
			swallowTouches = true, -- 83
			onTapped = props.onTapped -- 83
		}, -- 83
		React.createElement( -- 83
			"draw-node", -- 83
			{renderOrder = 2}, -- 83
			React.createElement( -- 83
				"polygon-shape", -- 83
				{ -- 83
					verts = roundedRectVerts(props.width, 48, 14), -- 83
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 83
					borderWidth = goTheme.borderWidth / 2, -- 83
					borderColor = props.danger and goTheme.danger or colors.border -- 83
				} -- 83
			) -- 83
		), -- 83
		React.createElement("label", { -- 83
			x = props.width / 2, -- 83
			y = 24, -- 83
			fontName = fontName, -- 83
			fontSize = props.fontSize or 17, -- 83
			text = props.text, -- 83
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 83
			renderOrder = 3 -- 83
		}) -- 83
	) -- 83
end -- 82
local function conciseDescription(text, limit) -- 91
	local length = (utf8.len(text)) or 0 -- 92
	if length <= limit then -- 92
		return text -- 93
	end -- 93
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 94
	return string.sub(text, 1, stop - 1) .. "…" -- 95
end -- 91
local function formatTransferBytes(bytes) -- 98
	if bytes < 1024 then -- 98
		return tostring(math.floor(bytes)) .. " B" -- 99
	end -- 99
	local value = bytes -- 100
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 101
	for ____, unit in ipairs(units) do -- 102
		value = value / 1024 -- 103
		if value < 1024 or unit == "TiB" then -- 103
			return (string.format("%.1f", value) .. " ") .. unit -- 104
		end -- 104
	end -- 104
	return tostring(math.floor(bytes)) .. " B" -- 106
end -- 98
function ____exports.startMobileFeed(options) -- 109
	local host, submitCreate, updatePanel, render, refreshDiscover -- 109
	local function getLocalEntries(dirtyProjectPath) -- 110
		return __TS__ArrayMap( -- 111
			options.getLocalEntries(dirtyProjectPath), -- 111
			function(____, entry) return __TS__ObjectAssign( -- 111
				{}, -- 111
				entry, -- 111
				{title = projectDisplayName(entry.workDir, entry.title)} -- 111
			) end -- 111
		) -- 111
	end -- 110
	local getDiscoverEntries = options.getDiscoverEntries -- 112
	local onPlay = options.onPlay -- 113
	local onRemix = options.onRemix -- 114
	local prepare = options.prepare -- 115
	local syncDiscover = options.syncDiscover -- 116
	local canShare = App.platform ~= "Web" -- 117
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 118
	local tab = "local" -- 119
	local index = 0 -- 120
	local drag = Vec2.zero -- 121
	local dragAxis = "none" -- 122
	local discoverError = "" -- 123
	local preparing = false -- 124
	local transitioning = false -- 125
	local prepareStatus = "" -- 126
	local prepareProgress = 0 -- 127
	local prepareTransferredBytes = 0 -- 128
	local prepareCanceled = false -- 129
	local synchronizing = false -- 130
	local syncConfirmation -- 131
	local syncFailure = "" -- 132
	local managementOpen = false -- 133
	local catalogSyncing = false -- 134
	local catalogStatus = "" -- 135
	local catalogStatusView -- 136
	local repairResourceId = "" -- 137
	local userSelectedTab = false -- 138
	local active = true -- 139
	local leaving = false -- 140
	local packagePanel -- 141
	local settingsOpen = false -- 142
	local createOpen = false -- 143
	local projectIndexOpen = false -- 144
	local indexSortCaches = {["local"] = {}, discover = {}} -- 145
	local createName = "" -- 146
	local createLanguage = "typescript" -- 147
	local dismissedCreateComposition = false -- 148
	local createError = "" -- 149
	local gamepadUsed = false -- 150
	local returnEntry = options.initialEntry -- 151
	local ____opt_0 = options.initialEntries -- 151
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 153
	local ____opt_2 = options.initialEntries -- 153
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 152
	local cardRef = reference() -- 156
	local neighborPages = {} -- 157
	local function showNeighbors(visible) -- 158
		for ____, page in ipairs(neighborPages) do -- 159
			page.visible = visible -- 159
		end -- 159
	end -- 158
	local mouthMask = reference() -- 161
	local launchRef = reference() -- 162
	local cableRef = reference() -- 163
	local slotRef = reference() -- 164
	local lastTouchTime = App.runningTime -- 165
	local guideShown = false -- 166
	local lastTapTime = -1 -- 167
	local transitionRevision = 0 -- 168
	local guidePlayed = false -- 169
	local function cancelGuide() -- 170
		lastTouchTime = App.runningTime -- 171
		guideShown = false -- 172
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 172
		if ____opt_5 ~= nil then -- 172
			____opt_5:removeFromParent(true) -- 173
		end -- 173
	end -- 170
	local indexRef = reference() -- 175
	local infoRef = reference() -- 176
	local headerRef = reference() -- 177
	local menuRef = reference() -- 178
	local swapRef = reference() -- 179
	local gearRef = reference() -- 180
	local dragStartX = 0 -- 181
	local dragStartY = 0 -- 182
	local dragSampleTime = 0 -- 183
	local dragVelocityX = 0 -- 184
	local createInputRef = reference() -- 185
	local discover = getDiscoverEntries() -- 186
	local ____local = getLocalEntries() -- 187
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 189
	tab = initialLocation.tab -- 190
	index = initialLocation.index -- 191
	host = Node() -- 193
	host.tag = "mobile-feed" -- 194
	host.scaleX = App.devicePixelRatio -- 195
	host.scaleY = App.devicePixelRatio -- 196
	host:addTo(Director.systemUI) -- 197
	local function isActive() -- 199
		return active and not leaving and host.parent ~= nil -- 199
	end -- 199
	local settingsOverlay -- 201
	local mountSettings -- 202
	local function openSettings() -- 203
		cancelGuide() -- 204
		if settingsOverlay ~= nil then -- 204
			settingsOverlay:removeFromParent(true) -- 205
		end -- 205
		settingsOpen = true -- 206
		if mountSettings ~= nil then -- 206
			mountSettings() -- 207
		end -- 207
	end -- 203
	local function closeSettings(immediate) -- 209
		if immediate == nil then -- 209
			immediate = false -- 209
		end -- 209
		if not settingsOpen then -- 209
			return -- 210
		end -- 210
		settingsOpen = false -- 211
		if gearRef.current then -- 211
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 212
		end -- 212
		local menu = menuRef.current -- 213
		local overlay = settingsOverlay -- 214
		if not menu or immediate or App.reducedMotion then -- 214
			if overlay ~= nil then -- 214
				overlay:removeFromParent(true) -- 216
			end -- 216
			return -- 217
		end -- 217
		menu.tag = "mobile-feed-settings-closing" -- 219
		menu:perform(Spawn( -- 220
			Opacity(0.16, menu.opacity, 0), -- 222
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 223
			Move( -- 224
				0.16, -- 224
				menu.position, -- 224
				Vec2(menu.x, menu.y + 6), -- 224
				Ease.InQuad -- 224
			) -- 224
		)) -- 224
		thread(function() -- 227
			sleep(0.16) -- 228
			if overlay and overlay.parent then -- 228
				overlay:removeFromParent(true) -- 229
			end -- 229
		end) -- 227
	end -- 209
	local function entries() -- 232
		return tab == "discover" and discover or ____local -- 232
	end -- 232
	local function current() -- 233
		return entries()[normalizeFeedIndex( -- 233
			index, -- 233
			#entries() -- 233
		) + 1] -- 233
	end -- 233
	local rememberedEntryKey = "" -- 234
	local function rememberCurrent() -- 235
		local item = current() -- 236
		if item == nil or not options.onCurrentEntryChanged then -- 236
			return -- 237
		end -- 237
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 238
		if key == rememberedEntryKey then -- 238
			return -- 239
		end -- 239
		rememberedEntryKey = key -- 240
		rememberedEntries[item.kind] = item -- 241
		options.onCurrentEntryChanged(item) -- 242
	end -- 235
	local function canEditCreate() -- 244
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 244
	end -- 244
	local createInput = createTextInput({ -- 245
		fontSize = math.floor(16 * mobileFontScale), -- 246
		singleLine = true, -- 247
		background = colors.background, -- 248
		getText = function() return createName end, -- 249
		setText = function(text) -- 250
			createName = text -- 251
		end, -- 250
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 253
		isEnabled = canEditCreate, -- 254
		onReturn = function() -- 255
			submitCreate() -- 256
			return true -- 257
		end -- 255
	}) -- 255
	local blurCreateInput = createInput.blur -- 260
	local function closeCreate() -- 261
		blurCreateInput() -- 262
		createOpen = false -- 263
		createName = "" -- 264
		createError = "" -- 265
		render() -- 266
	end -- 261
	local function openCreate() -- 268
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 268
			return -- 269
		end -- 269
		projectIndexOpen = false -- 270
		createOpen = true -- 271
		createLanguage = "typescript" -- 272
		createName = "" -- 273
		dismissedCreateComposition = false -- 274
		createError = "" -- 275
		render() -- 276
		createInput.deferFocus() -- 277
	end -- 268
	local function openProjectIndex() -- 279
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 279
			return -- 280
		end -- 280
		if tab == "local" then -- 280
			____local = getLocalEntries() -- 281
		end -- 281
		projectIndexOpen = true -- 282
		render() -- 283
	end -- 279
	submitCreate = function() -- 285
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 285
			return -- 286
		end -- 286
		if createInput.isComposing() then -- 286
			return -- 287
		end -- 287
		local name = normalizeMobileProjectName(createName) -- 288
		if not name then -- 288
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 290
			render() -- 291
			return -- 292
		end -- 292
		local language = createLanguage -- 294
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 295
		blurCreateInput() -- 296
		createOpen = false -- 297
		createName = "" -- 298
		render() -- 299
		onRemix( -- 300
			draftEntry, -- 300
			function() return options.createProject(draftEntry.title, language) end -- 300
		) -- 300
	end -- 285
	local function openPackage(mode, path, pickOnOpen) -- 303
		if pickOnOpen == nil then -- 303
			pickOnOpen = false -- 303
		end -- 303
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 303
			return -- 315
		end -- 315
		projectIndexOpen = false -- 316
		settingsOpen = false -- 317
		render() -- 318
		packagePanel = startPackagePanel({ -- 319
			mode = mode, -- 320
			path = path, -- 321
			pickOnOpen = pickOnOpen, -- 322
			entry = current(), -- 323
			onNew = openCreate, -- 324
			onClosed = function() -- 325
				packagePanel = nil -- 326
			end, -- 325
			onImported = function(entry, play) -- 328
				if not isActive() then -- 328
					return -- 329
				end -- 329
				____local = getLocalEntries(entry.workDir) -- 330
				local imported = __TS__ArrayFind( -- 331
					____local, -- 331
					function(____, item) return item.workDir == entry.workDir end -- 331
				) or entry -- 331
				returnEntry = imported -- 332
				local location = resolveFeedLocation(____local, discover, imported) -- 333
				tab = "local" -- 334
				index = location.index -- 335
				render() -- 336
				if play then -- 336
					onPlay(imported) -- 337
				end -- 337
			end -- 328
		}) -- 328
	end -- 303
	local updateAvailable = Updater.getState().available -- 342
	local function openUpdate() -- 343
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 343
			return -- 344
		end -- 344
		if not Updater.getState().available then -- 344
			Updater.checkForUpdates() -- 345
		end -- 345
		updatePanel = createGoUpdaterPanel(function() -- 346
			updatePanel = nil -- 346
		end) -- 346
		updatePanel:addTo(Director.systemUI) -- 347
	end -- 343
	local receiveElapsed = 0 -- 349
	host:schedule(function(dt) -- 350
		receiveElapsed = receiveElapsed + dt -- 351
		if receiveElapsed < 0.5 then -- 351
			return false -- 352
		end -- 352
		receiveElapsed = 0 -- 353
		local available = Updater.getState().available -- 354
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 354
			updateAvailable = available -- 356
			render() -- 357
		end -- 357
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 357
			if not settingsOpen and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 357
				local guide = createGestureGuide(zh) -- 381
				guide.order = 500 -- 382
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 383
				host:addChild(guide) -- 384
				guideShown = true -- 385
				guidePlayed = true -- 386
			end -- 386
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 388
			if path ~= "" then -- 388
				openPackage("receive", path) -- 389
			end -- 389
		end -- 389
		return false -- 391
	end) -- 350
	local function setTab(next) -- 394
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 394
			return -- 395
		end -- 395
		userSelectedTab = true -- 396
		returnEntry = nil -- 397
		if tab == next then -- 397
			return -- 398
		end -- 398
		if createOpen then -- 398
			blurCreateInput() -- 400
			createOpen = false -- 401
			createName = "" -- 402
			createError = "" -- 403
		end -- 403
		local direction = next == "discover" and 1 or -1 -- 405
		local ____App_reducedMotion_15 -- 406
		if App.reducedMotion then -- 406
			____App_reducedMotion_15 = nil -- 406
		else -- 406
			____App_reducedMotion_15 = cardRef.current -- 406
		end -- 406
		local outgoing = ____App_reducedMotion_15 -- 406
		if outgoing ~= nil then -- 406
			outgoing:removeFromParent(false) -- 407
		end -- 407
		tab = next -- 408
		local target = rememberedEntries[next] -- 409
		local ____temp_18 -- 410
		if target == nil then -- 410
			____temp_18 = nil -- 410
		else -- 410
			____temp_18 = resolveFeedLocation(____local, discover, target) -- 410
		end -- 410
		local location = ____temp_18 -- 410
		index = (location and location.tab) == next and location.index or 0 -- 411
		render() -- 412
		if not App.reducedMotion then -- 412
			local incoming = launchRef.current -- 414
			if incoming then -- 414
				incoming:perform(Spawn( -- 416
					Opacity(0.24, 0, 1), -- 418
					Move( -- 419
						0.43, -- 419
						Vec2(incoming.x + direction * 52, incoming.y), -- 419
						incoming.position, -- 419
						Ease.OutBack -- 419
					), -- 419
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 420
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 421
				)) -- 421
			end -- 421
			local ____opt_21 = infoRef.current -- 421
			if ____opt_21 ~= nil then -- 421
				____opt_21:perform(Spawn( -- 424
					Opacity(0.31, 0, 1), -- 424
					Move( -- 424
						0.31, -- 424
						Vec2(0, -16), -- 424
						Vec2.zero, -- 424
						Ease.OutCubic -- 424
					) -- 424
				)) -- 424
			end -- 424
			local ____opt_23 = swapRef.current -- 424
			if ____opt_23 ~= nil then -- 424
				____opt_23:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 425
			end -- 425
			if outgoing then -- 425
				local ghost = Node() -- 427
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 428
				local disable -- 429
				disable = function(node) -- 429
					node.touchEnabled = false -- 430
					node:eachChild(function(child) -- 431
						disable(child) -- 432
						return false -- 433
					end) -- 431
				end -- 429
				disable(outgoing) -- 436
				ghost:addChild(outgoing) -- 437
				host:addChild(ghost) -- 438
				outgoing:perform(Spawn( -- 439
					Opacity(0.19, outgoing.opacity, 0), -- 439
					Move( -- 439
						0.19, -- 439
						outgoing.position, -- 439
						Vec2(-direction * 48, 0), -- 439
						Ease.OutCubic -- 439
					) -- 439
				)) -- 439
				thread(function() -- 440
					sleep(0.2) -- 441
					if ghost.parent then -- 441
						ghost:removeFromParent(true) -- 442
					end -- 442
				end) -- 440
			end -- 440
		end -- 440
	end -- 394
	local function activate(action, item) -- 447
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 447
			return -- 448
		end -- 448
		if item.importOnly and (action ~= "play" or item.installed) then -- 448
			return -- 449
		end -- 449
		if item.webPlayUrl then -- 449
			render() -- 451
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 452
			if url then -- 452
				App:openURL(url) -- 453
			end -- 453
			return -- 454
		end -- 454
		item.launchError = nil -- 456
		local function done() -- 457
			if item.importOnly then -- 457
				render() -- 458
				return -- 458
			end -- 458
			returnEntry = item -- 459
			local ____temp_25 -- 460
			if action == "play" then -- 460
				____temp_25 = onPlay(item) -- 460
			else -- 460
				____temp_25 = onRemix(item) -- 460
			end -- 460
			return ____temp_25 -- 460
		end -- 457
		if item.kind == "local" or item.installed then -- 457
			done() -- 463
			return -- 464
		end -- 464
		preparing = true -- 466
		prepareProgress = 0 -- 467
		prepareTransferredBytes = 0 -- 468
		prepareCanceled = false -- 469
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 470
		render() -- 471
		local repairIncomplete = repairResourceId == item.id -- 472
		repairResourceId = "" -- 473
		prepare( -- 474
			item, -- 474
			repairIncomplete, -- 474
			function(progress, message, transferredBytes) -- 474
				if not isActive() then -- 474
					return -- 475
				end -- 475
				prepareProgress = math.max( -- 476
					0, -- 476
					math.min(1, progress) -- 476
				) -- 476
				if transferredBytes ~= nil then -- 476
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 477
				end -- 477
				prepareStatus = message -- 478
				render() -- 479
			end, -- 474
			function(success, ready, message, repairable) -- 480
				if not isActive() then -- 480
					return -- 481
				end -- 481
				preparing = false -- 482
				if not success or not ready then -- 482
					repairResourceId = repairable and item.id or "" -- 484
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 485
					render() -- 486
					return -- 487
				end -- 487
				item.fileName = ready.fileName -- 489
				item.workDir = ready.workDir -- 490
				item.installed = true -- 491
				prepareStatus = "" -- 492
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 492
					done() -- 493
				else -- 493
					render() -- 494
				end -- 494
			end, -- 480
			function() return prepareCanceled or not isActive() end -- 495
		) -- 495
	end -- 447
	local function cancelPrepare() -- 497
		if not preparing or prepareCanceled then -- 497
			return -- 498
		end -- 498
		prepareCanceled = true -- 499
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 500
		render() -- 501
	end -- 497
	local function closeManagement() -- 503
		managementOpen = false -- 503
		render() -- 503
	end -- 503
	local function openManagement() -- 504
		local item = current() -- 505
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 505
			return -- 507
		end -- 507
		managementOpen = not managementOpen -- 508
		render() -- 509
	end -- 504
	local function dismissSyncConfirmation() -- 511
		syncConfirmation = nil -- 511
		render() -- 511
	end -- 511
	local function synchronize(item, force) -- 512
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 512
			return -- 514
		end -- 514
		syncConfirmation = nil -- 515
		managementOpen = false -- 516
		preparing = true -- 517
		synchronizing = true -- 518
		prepareProgress = 0 -- 519
		prepareTransferredBytes = 0 -- 520
		prepareCanceled = false -- 521
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 522
		render() -- 523
		options.sync( -- 524
			item, -- 524
			force, -- 524
			function(progress, message, transferredBytes) -- 524
				if not isActive() then -- 524
					return -- 525
				end -- 525
				prepareProgress = math.max( -- 526
					0, -- 526
					math.min(1, progress) -- 526
				) -- 526
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 527
				prepareStatus = message -- 528
				render() -- 529
			end, -- 524
			function(success, ready, message, forceable) -- 530
				if not isActive() then -- 530
					return -- 531
				end -- 531
				preparing = false -- 532
				synchronizing = false -- 533
				if success and ready then -- 533
					____local = getLocalEntries(ready.workDir) -- 535
					discover = getDiscoverEntries() -- 536
					local sameEntry = __TS__ArrayFindIndex( -- 537
						____local, -- 537
						function(____, entry) return entry.fileName == item.fileName end -- 537
					) -- 537
					local sameResource = __TS__ArrayFindIndex( -- 538
						____local, -- 538
						function(____, entry) -- 538
							local ____opt_26 = entry.resource -- 538
							local ____temp_30 = ____opt_26 and ____opt_26.id -- 538
							local ____opt_28 = item.resource -- 538
							return ____temp_30 == (____opt_28 and ____opt_28.id) -- 538
						end -- 538
					) -- 538
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 539
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 540
				else -- 540
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 542
					if not force and forceable and not prepareCanceled then -- 542
						syncFailure = prepareStatus -- 544
						syncConfirmation = item -- 545
					end -- 545
				end -- 545
				render() -- 548
			end, -- 530
			function() return prepareCanceled or not isActive() end -- 549
		) -- 549
	end -- 512
	local function commit(action) -- 552
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 552
			return -- 553
		end -- 553
		if action == "play" or action == "remix" then -- 553
			local card = cardRef.current -- 555
			if card then -- 555
				card.position = Vec2.zero -- 556
			end -- 556
		end -- 556
		repeat -- 556
			local ____switch113 = action -- 556
			local ____cond113 = ____switch113 == "previous" or ____switch113 == "next" -- 556
			if ____cond113 then -- 556
				do -- 556
					returnEntry = nil -- 561
					local target = nextFeedIndex( -- 562
						index + (action == "next" and 1 or -1), -- 562
						#entries(), -- 562
						tab -- 562
					) -- 562
					if target == index then -- 562
						local card = cardRef.current -- 564
						if card then -- 564
							card.position = Vec2.zero -- 565
						end -- 565
						showNeighbors(false) -- 566
						return -- 567
					end -- 567
					transitionRevision = transitionRevision + 1 -- 569
					local revision = transitionRevision -- 569
					local duration = App.reducedMotion and 0 or 0.32 -- 570
					local function finish() -- 571
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 571
							return -- 572
						end -- 572
						index = target -- 573
						transitioning = false -- 574
						App:vibrate(0.012) -- 575
						render() -- 576
					end -- 571
					local card = cardRef.current -- 578
					if duration > 0 and card then -- 578
						transitioning = "browse" -- 580
						showNeighbors(true) -- 581
						card:perform(Move( -- 582
							duration, -- 582
							card.position, -- 582
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 582
							Ease.OutCubic -- 582
						)) -- 582
						thread(function() -- 583
							sleep(duration) -- 584
							finish() -- 585
						end) -- 583
					else -- 583
						finish() -- 587
					end -- 587
					return -- 588
				end -- 588
			end -- 588
			____cond113 = ____cond113 or ____switch113 == "play" -- 588
			if ____cond113 then -- 588
				do -- 588
					local item = current() -- 591
					local cartridge = launchRef.current -- 592
					local slot = slotRef.current -- 593
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 593
						activate("play", item) -- 595
						return -- 596
					end -- 596
					transitioning = "play" -- 598
					transitionRevision = transitionRevision + 1 -- 599
					local revision = transitionRevision -- 599
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 600
						local node = ref.current -- 601
						if node then -- 601
							node:perform(Opacity(0.16, node.opacity, 0)) -- 602
						end -- 602
					end -- 602
					local slotX = App.safeArea.left - 30 -- 604
					local mouthX = slotX + 143.5 -- 605
					local fit = math.min(1, 216 / cartridge.height) -- 606
					local halfWidth = cartridge.width * fit / 2 -- 607
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 608
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 609
					if slot then -- 609
						slot:stopAllActions() -- 611
						slot:perform(Spawn( -- 612
							Opacity(0.22, slot.opacity, 1), -- 612
							Move( -- 612
								0.22, -- 612
								slot.position, -- 612
								Vec2(slotX, cartridge.y - 140), -- 612
								Ease.OutCubic -- 612
							) -- 612
						)) -- 612
					end -- 612
					if mouthMask.current then -- 612
						mouthMask.current:perform(Move( -- 615
							0.22, -- 615
							mouthMask.current.position, -- 615
							Vec2(mouthX, 0), -- 615
							Ease.OutCubic -- 615
						)) -- 615
					end -- 615
					cartridge:stopAllActions() -- 617
					cartridge:perform(Sequence( -- 618
						Spawn( -- 619
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 620
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 621
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 622
						), -- 622
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 624
					)) -- 624
					thread(function() -- 626
						sleep(0.74) -- 627
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 627
							return -- 628
						end -- 628
						transitioning = false -- 629
						activate("play", item) -- 630
					end) -- 626
					return -- 632
				end -- 632
			end -- 632
			____cond113 = ____cond113 or ____switch113 == "remix" -- 632
			if ____cond113 then -- 632
				activate( -- 635
					"remix", -- 635
					current() -- 635
				) -- 635
				return -- 636
			end -- 636
			do -- 636
				return -- 638
			end -- 638
		until true -- 638
	end -- 552
	local function openAgentConfig() -- 642
		settingsOpen = false -- 643
		render() -- 644
		startMobileLLMManager({ -- 645
			coveredNode = host, -- 646
			selectedId = getMobileLLMSelection(), -- 647
			onSelected = function() -- 648
			end, -- 648
			onClose = function() -- 649
				if isActive() then -- 649
					render() -- 650
				end -- 650
			end -- 649
		}) -- 649
	end -- 642
	local function switchMode() -- 654
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 654
			return -- 655
		end -- 655
		leaving = true -- 656
		options.onSwitchMode() -- 657
	end -- 654
	host:slot("SwitchUIMode", switchMode) -- 659
	render = function(forResize) -- 660
		if forResize == nil then -- 660
			forResize = false -- 660
		end -- 660
		if not isActive() then -- 660
			return -- 661
		end -- 661
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 661
			transitionRevision = transitionRevision + 1 -- 664
			transitioning = false -- 665
		end -- 665
		catalogStatusView = nil -- 667
		settingsOverlay = nil -- 668
		cardRef = reference() -- 669
		neighborPages = {} -- 670
		mouthMask = reference() -- 671
		launchRef = reference() -- 672
		cableRef = reference() -- 673
		slotRef = reference() -- 674
		infoRef = reference() -- 675
		indexRef = reference() -- 676
		local safeContentWidth = App.safeArea.width - 40 -- 678
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 679
			300, -- 679
			math.floor(safeContentWidth * 0.42) -- 679
		) -- 679
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 680
		local ____createOpen_37 = createOpen -- 681
		if ____createOpen_37 then -- 681
			local ____opt_35 = createInputRef.current -- 681
			____createOpen_37 = (____opt_35 and ____opt_35.width) == expectedInputWidth -- 681
		end -- 681
		local keptInput = ____createOpen_37 and createInputRef.current or nil -- 681
		local restoreFocus = createInput.isFocused() -- 682
		if keptInput ~= nil then -- 682
			keptInput:removeFromParent(false) -- 683
		end -- 683
		if not keptInput then -- 683
			createInput.unmount() -- 685
			createInputRef = reference() -- 686
		end -- 686
		local createPanelRef = reference() -- 688
		host:removeAllChildren() -- 689
		host.scaleX = App.devicePixelRatio -- 690
		host.scaleY = App.devicePixelRatio -- 691
		local ____App_visualSize_40 = App.visualSize -- 692
		local width = ____App_visualSize_40.width -- 692
		local height = ____App_visualSize_40.height -- 692
		local safe = App.safeArea -- 693
		local left = safe.left -- 694
		local bottom = safe.bottom -- 695
		local usableWidth = safe.width -- 696
		local usableHeight = safe.height -- 697
		local wide = usableWidth >= 760 -- 698
		local compact = not wide and usableHeight < 700 -- 699
		local shortLandscape = wide and usableHeight < 500 -- 700
		local data = entries() -- 702
		index = normalizeFeedIndex(index, #data) -- 703
		local item = current() -- 704
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 705
		rememberCurrent() -- 708
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 709
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 710
		local infoHeight = 132 -- 711
		local bottomSpace = horizontal and 28 or math.max( -- 712
			48, -- 712
			math.min(80, usableHeight * 0.09) -- 712
		) -- 712
		local actionsY = bottom + bottomSpace -- 713
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 714
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 715
		local descriptionY = infoTop - 24 -- 716
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 717
		local coverScale = math.max( -- 718
			0.4, -- 719
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 720
		) -- 720
		local coverWidth = 236 * coverScale -- 722
		local coverHeight = 308 * coverScale -- 723
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 724
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 725
		local restCoverY = coverY + coverHeight / 2 -- 726
		local gestureHintY = bottom + 18 -- 727
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 729
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 730
		local actionHeight = 44 -- 731
		local actionFontSize = math.floor(15 * mobileFontScale) -- 732
		local actionGap = 6 -- 733
		local actionWidth = math.min( -- 734
			106, -- 734
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 734
		) -- 734
		local pages = visibleFeedPages(index, #data, tab) -- 735
		local headerRenderOrder = 1000 -- 736
		local ____array_45 = __TS__SparseArrayNew( -- 736
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 738
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 739
		) -- 739
		__TS__SparseArrayPush( -- 739
			____array_45, -- 739
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 740
			{ -- 741
				tag = "mobile-feed-import", -- 741
				icon = "plus", -- 741
				text = zh and "导入作品包" or "Import package", -- 741
				run = function() return openPackage("add", nil, true) end -- 741
			}, -- 741
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 742
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 743
		) -- 743
		local settingsActions = {__TS__SparseArraySpread(____array_45)} -- 737
		local settingsHeight = 12 + #settingsActions * 48 -- 745
		local function feedInputBlocked() -- 748
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 748
		end -- 748
		local ____toNode_106 = toNode -- 751
		local ____React_createElement_105 = React.createElement -- 751
		local ____array_104 = __TS__SparseArrayNew( -- 751
			"node", -- 751
			{ -- 751
				tag = "mobile-feed-scene", -- 751
				x = -width / 2, -- 751
				y = -height / 2, -- 751
				width = width, -- 751
				height = height, -- 751
				anchorX = 0, -- 751
				anchorY = 0, -- 751
				touchEnabled = true, -- 751
				onTapBegan = function() -- 751
					if feedInputBlocked() then -- 751
						return -- 762
					end -- 762
					cancelGuide() -- 763
					drag = Vec2.zero -- 764
					dragAxis = "none" -- 765
					dragSampleTime = App.runningTime -- 766
					dragVelocityX = 0 -- 767
					local ____opt_46 = cardRef.current -- 767
					if ____opt_46 ~= nil then -- 767
						____opt_46:stopAllActions() -- 768
					end -- 768
					local ____opt_48 = launchRef.current -- 768
					if ____opt_48 ~= nil then -- 768
						____opt_48:stopAllActions() -- 769
					end -- 769
					local ____opt_50 = slotRef.current -- 769
					if ____opt_50 ~= nil then -- 769
						____opt_50:stopAllActions() -- 770
					end -- 770
					local ____opt_52 = cableRef.current -- 770
					if ____opt_52 ~= nil then -- 770
						____opt_52:stopAllActions() -- 771
					end -- 771
					local ____opt_54 = launchRef.current -- 771
					dragStartX = (____opt_54 and ____opt_54.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 772
					local ____opt_56 = cardRef.current -- 772
					dragStartY = ____opt_56 and ____opt_56.y or 0 -- 773
					if indexRef.current then -- 773
						indexRef.current.opacity = 1 -- 774
					end -- 774
				end, -- 761
				onTapMoved = function(touch) -- 761
					if feedInputBlocked() then -- 761
						return -- 777
					end -- 777
					drag = drag:add(touch.delta) -- 778
					local elapsed = App.runningTime - dragSampleTime -- 779
					if elapsed > 0 then -- 779
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 780
					end -- 780
					dragSampleTime = App.runningTime -- 781
					if dragAxis == "none" and math.max( -- 781
						math.abs(drag.x), -- 782
						math.abs(drag.y) -- 782
					) >= 12 then -- 782
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 783
						if dragAxis == "vertical" then -- 783
							showNeighbors(true) -- 784
						end -- 784
						if dragAxis == "horizontal" and infoRef.current then -- 784
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 785
						end -- 785
					end -- 785
					if not preparing and not transitioning and cardRef.current then -- 785
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 788
						if dragAxis == "horizontal" and slotRef.current then -- 788
							local distance = drag.x + dragStartX / 0.3 -- 790
							local progress = math.max( -- 791
								0, -- 791
								math.min(1, -distance / 115) -- 791
							) -- 791
							slotRef.current.opacity = math.min(1, progress * 2) -- 792
							slotRef.current.x = left - 220 + progress * 190 -- 793
							if launchRef.current then -- 793
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 795
									distance * 0.3, -- 795
									42, -- 795
									math.max(0, width - 70 - coverX - coverWidth) -- 795
								)) -- 795
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 796
								local ____launchRef_current_59 = launchRef.current -- 797
								local ____temp_58 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 797
								launchRef.current.scaleY = ____temp_58 -- 797
								____launchRef_current_59.scaleX = ____temp_58 -- 797
								slotRef.current.y = launchRef.current.y - 140 -- 798
								local cable = cableRef.current -- 799
								if cable then -- 799
									local reach = math.max( -- 801
										0, -- 801
										math.min(1, distance / 115) -- 801
									) -- 801
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 802
									cable.opacity = reach -- 803
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 804
								end -- 804
							end -- 804
						end -- 804
						cardRef.current.position = offset -- 808
					end -- 808
				end, -- 776
				onTapEnded = function() -- 776
					if feedInputBlocked() then -- 776
						return -- 812
					end -- 812
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 813
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 813
						lastTapTime = -1 -- 815
						commit("remix") -- 816
						return -- 817
					end -- 817
					lastTapTime = isTap and App.runningTime or -1 -- 819
					local action = resolveFeedGesture( -- 820
						dragAxis == "horizontal" and drag.x or 0, -- 821
						dragAxis == "vertical" and drag.y or 0, -- 822
						usableWidth, -- 823
						usableHeight, -- 824
						false, -- 825
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 826
					) -- 826
					drag = Vec2.zero -- 828
					dragAxis = "none" -- 829
					if indexRef.current then -- 829
						indexRef.current.opacity = 1 -- 830
					end -- 830
					if action == "remix" then -- 830
						local cable = cableRef.current -- 832
						local card = launchRef.current -- 832
						local item = current() -- 832
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 832
							transitioning = "remix" -- 834
							transitionRevision = transitionRevision + 1 -- 835
							local revision = transitionRevision -- 835
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 836
							cable:perform(Spawn( -- 837
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 837
								Opacity(0.12, cable.opacity, 1) -- 837
							)) -- 837
							thread(function() -- 838
								sleep(0.24) -- 839
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 839
									return -- 840
								end -- 840
								App:vibrate(0.012) -- 841
								sleep(0.12) -- 842
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 842
									return -- 843
								end -- 843
								transitioning = false -- 844
								render() -- 845
								activate("remix", item) -- 846
							end) -- 838
							return -- 848
						end -- 848
					end -- 848
					if action ~= "play" then -- 848
						local duration = App.reducedMotion and 0 or 0.23 -- 852
						local slot = slotRef.current -- 853
						local launch = launchRef.current -- 854
						local info = infoRef.current -- 855
						local cable = cableRef.current -- 856
						if cable then -- 856
							cable:perform(Spawn( -- 857
								Opacity(duration, cable.opacity, 0), -- 857
								Move( -- 857
									duration, -- 857
									cable.position, -- 857
									Vec2(width + 8, cable.y), -- 857
									Ease.OutCubic -- 857
								) -- 857
							)) -- 857
						end -- 857
						if slot then -- 857
							slot:perform(Spawn( -- 859
								Opacity(duration, slot.opacity, 0), -- 860
								Move( -- 860
									duration, -- 860
									slot.position, -- 860
									Vec2(left - 220, slot.y), -- 860
									Ease.OutCubic -- 860
								) -- 860
							)) -- 860
						end -- 860
						if launch then -- 860
							launch:perform(Spawn( -- 863
								Move( -- 865
									duration, -- 865
									launch.position, -- 865
									Vec2(coverX + coverWidth / 2, restCoverY), -- 865
									Ease.OutCubic -- 865
								), -- 865
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 866
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 867
							)) -- 867
						end -- 867
						if info then -- 867
							info:perform(Opacity(duration, info.opacity, 1)) -- 870
						end -- 870
					end -- 870
					if action == "none" and cardRef.current then -- 870
						local card = cardRef.current -- 873
						showNeighbors(false) -- 874
						if card.y ~= 0 then -- 874
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 875
						end -- 875
					end -- 875
					commit(action) -- 877
				end, -- 811
				onMouseWheel = function(delta) -- 811
					if feedInputBlocked() then -- 811
						return -- 880
					end -- 880
					cancelGuide() -- 881
					commit(delta.y > 0 and "previous" or "next") -- 882
				end -- 879
			}, -- 879
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 879
			React.createElement( -- 879
				"node", -- 879
				{ -- 879
					order = 1, -- 879
					tag = "mobile-feed-slot", -- 879
					ref = slotRef, -- 879
					x = left - 220, -- 879
					y = coverY + (coverHeight - 280) / 2, -- 879
					opacity = 0 -- 879
				}, -- 879
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 879
			), -- 879
			React.createElement( -- 879
				"node", -- 879
				{ -- 879
					tag = "mobile-feed-remix-cable", -- 879
					ref = cableRef, -- 879
					x = width + 8, -- 879
					y = coverY + coverHeight / 2, -- 879
					opacity = 0, -- 879
					order = 3 -- 879
				}, -- 879
				React.createElement(RoundedSurface, { -- 879
					x = 0, -- 879
					y = -32, -- 879
					width = 16, -- 879
					height = 64, -- 879
					radius = 3, -- 879
					fillColor = 4280695863, -- 879
					borderWidth = goTheme.borderWidth, -- 879
					borderColor = 4285895812 -- 879
				}), -- 879
				React.createElement( -- 879
					"draw-node", -- 879
					{onMount = function(board) -- 879
						do -- 879
							local pin = 0 -- 892
							while pin < 8 do -- 892
								local lane = pin - 3.5 -- 893
								local y = lane * 7 -- 894
								local endY = lane * 14 -- 895
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 896
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 897
								board:drawPolyline( -- 898
									{ -- 898
										Vec2(10, y), -- 898
										Vec2(bend, y), -- 898
										Vec2( -- 898
											bend + math.abs(endY - y), -- 898
											endY -- 898
										), -- 898
										Vec2(width + 8, endY) -- 898
									}, -- 898
									1.15, -- 898
									copper, -- 898
									false -- 898
								) -- 898
								board:drawSegment( -- 899
									Vec2(-2, y), -- 899
									Vec2(8, y), -- 899
									1.9, -- 899
									Color(goTheme.brand) -- 899
								) -- 899
								local via = Vec2( -- 900
									bend + math.abs(endY - y), -- 900
									endY -- 900
								) -- 900
								board:drawDot(via, 2.6, copper) -- 901
								board:drawDot( -- 902
									via, -- 902
									1.1, -- 902
									Color(goTheme.panel) -- 902
								) -- 902
								pin = pin + 1 -- 892
							end -- 892
						end -- 892
					end} -- 891
				) -- 891
			) -- 891
		) -- 891
		local ____React_createElement_102 = React.createElement -- 891
		local ____array_101 = __TS__SparseArrayNew( -- 891
			"node", -- 891
			{visible = not projectIndexOpen, order = 2}, -- 891
			React.createElement( -- 891
				"node", -- 891
				{ -- 891
					order = 100, -- 891
					width = width, -- 891
					height = height, -- 891
					anchorX = 0, -- 891
					anchorY = 0, -- 891
					touchEnabled = true, -- 891
					swallowTouches = false, -- 891
					onTapFilter = function(touch) -- 891
						touch.enabled = false -- 916
						cancelGuide() -- 917
					end -- 915
				} -- 915
			) -- 915
		) -- 915
		local ____createOpen_77 -- 920
		if createOpen then -- 920
			____createOpen_77 = nil -- 920
		else -- 920
			local ____temp_76 -- 920
			if item ~= nil then -- 920
				local ____React_createElement_75 = React.createElement -- 920
				local ____temp_74 = { -- 920
					width = width, -- 920
					height = height, -- 920
					anchorX = 0, -- 920
					anchorY = 0, -- 920
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 920
				} -- 920
				local ____React_createElement_73 = React.createElement -- 920
				local ____temp_71 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 920
				local ____TS__ArrayMap_result_72 = __TS__ArrayMap( -- 929
					pages, -- 929
					function(____, page) -- 929
						local entry = data[page.index + 1] -- 930
						local activePage = page.offset == 0 -- 931
						if not activePage then -- 931
							return React.createElement( -- 932
								"node", -- 932
								{ -- 932
									y = -page.offset * usableHeight, -- 932
									visible = false, -- 932
									onMount = function(node) -- 932
										neighborPages[#neighborPages + 1] = node -- 933
									end -- 933
								}, -- 933
								React.createElement(Cartridge, { -- 933
									entry = entry, -- 933
									x = coverX, -- 933
									y = coverY, -- 933
									width = coverWidth, -- 933
									height = coverHeight -- 933
								}) -- 933
							) -- 933
						end -- 933
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 937
						local authorRef = reference() -- 938
						local ____React_createElement_69 = React.createElement -- 938
						local ____React_createElement_result_68 = React.createElement( -- 938
							"clip-node", -- 938
							{stencil = React.createElement( -- 938
								"node", -- 938
								{ref = activePage and mouthMask or nil}, -- 938
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 938
							)}, -- 938
							React.createElement( -- 938
								"node", -- 938
								{ -- 938
									tag = activePage and "mobile-feed-cartridge" or nil, -- 938
									ref = activePage and launchRef or nil, -- 938
									x = coverX + coverWidth / 2, -- 938
									y = coverY + coverHeight / 2, -- 938
									width = coverWidth, -- 938
									height = coverHeight, -- 938
									anchorX = 0.5, -- 938
									anchorY = 0.5 -- 938
								}, -- 938
								React.createElement(Cartridge, { -- 938
									entry = entry, -- 938
									x = 0, -- 938
									y = 0, -- 938
									width = coverWidth, -- 938
									height = coverHeight -- 938
								}) -- 938
							) -- 938
						) -- 938
						local ____temp_60 -- 955
						if #data > 0 then -- 955
							____temp_60 = React.createElement( -- 955
								"node", -- 955
								{ -- 955
									tag = activePage and "mobile-feed-index" or nil, -- 955
									ref = activePage and indexRef or nil, -- 955
									x = coverX + coverWidth / 2 - 40, -- 955
									y = horizontal and coverY - 26 or infoTop + 28, -- 955
									width = 80, -- 955
									height = 24, -- 955
									anchorX = 0, -- 955
									anchorY = 0, -- 955
									touchEnabled = activePage, -- 955
									swallowTouches = true, -- 955
									onMount = pressFeedback, -- 955
									onTapped = openProjectIndex -- 955
								}, -- 955
								React.createElement( -- 955
									"label", -- 955
									{ -- 955
										x = 40, -- 955
										y = 12, -- 955
										fontName = fontName, -- 955
										fontSize = 10, -- 955
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 955
										color3 = goTheme.muted -- 955
									} -- 955
								) -- 955
							) -- 955
						else -- 955
							____temp_60 = nil -- 979
						end -- 979
						local ____React_createElement_67 = React.createElement -- 979
						local ____array_66 = __TS__SparseArrayNew( -- 979
							"node", -- 979
							{ref = activePage and infoRef or nil}, -- 979
							React.createElement( -- 979
								"label", -- 979
								{ -- 979
									tag = activePage and "mobile-feed-current-title" or nil, -- 979
									x = infoX, -- 979
									y = infoTop, -- 979
									anchorX = 0, -- 979
									fontName = goTheme.headingFont, -- 979
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 979
									text = conciseDescription( -- 979
										displayTitle, -- 988
										math.floor(infoWidth / 24) -- 988
									), -- 988
									textWidth = -1, -- 988
									color3 = goTheme.text, -- 988
									alignment = "Left" -- 988
								} -- 988
							), -- 988
							React.createElement( -- 988
								Description, -- 993
								{ -- 993
									text = entry.description or "", -- 993
									x = infoX, -- 993
									y = descriptionY, -- 993
									width = infoWidth, -- 993
									active = activePage, -- 993
									onExpand = function(expanded, extraHeight) -- 993
										if not activePage then -- 993
											return -- 1000
										end -- 1000
										local offset = expanded and extraHeight or 0 -- 1001
										local duration = App.reducedMotion and 0 or 0.26 -- 1002
										local info = infoRef.current -- 1003
										local author = authorRef.current -- 1004
										local count = indexRef.current -- 1005
										local cart = launchRef.current -- 1006
										if info then -- 1006
											info:perform(Move( -- 1007
												duration, -- 1007
												info.position, -- 1007
												Vec2(0, offset), -- 1007
												Ease.OutCubic -- 1007
											)) -- 1007
										end -- 1007
										if author then -- 1007
											author:perform(Move( -- 1009
												duration, -- 1011
												author.position, -- 1012
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1013
												Ease.OutCubic -- 1014
											)) -- 1014
										end -- 1014
										if not horizontal then -- 1014
											restCoverY = coverY + coverHeight / 2 + offset -- 1018
											if cart then -- 1018
												cart:perform(Move( -- 1019
													duration, -- 1019
													cart.position, -- 1019
													Vec2(cart.x, restCoverY), -- 1019
													Ease.OutCubic -- 1019
												)) -- 1019
											end -- 1019
											if count then -- 1019
												count:perform(Move( -- 1020
													duration, -- 1020
													count.position, -- 1020
													Vec2(count.x, infoTop + 28 + offset), -- 1020
													Ease.OutCubic -- 1020
												)) -- 1020
											end -- 1020
										end -- 1020
									end -- 999
								} -- 999
							) -- 999
						) -- 999
						local ____React_createElement_65 = React.createElement -- 999
						local ____temp_64 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 999
						local ____temp_61 -- 1025
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1025
							____temp_61 = React.createElement( -- 1025
								"node", -- 1025
								nil, -- 1025
								React.createElement( -- 1025
									"draw-node", -- 1025
									{x = 13, y = 22}, -- 1025
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1025
								), -- 1025
								React.createElement("label", { -- 1025
									x = 13, -- 1025
									y = 22, -- 1025
									fontName = fontName, -- 1025
									fontSize = 13, -- 1025
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1025
									color3 = 16777215 -- 1025
								}), -- 1025
								React.createElement( -- 1025
									"label", -- 1025
									{ -- 1025
										x = 36, -- 1025
										y = 22, -- 1025
										anchorX = 0, -- 1025
										fontName = fontName, -- 1025
										fontSize = 14, -- 1025
										text = conciseDescription( -- 1025
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1033
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1033
										), -- 1033
										color3 = goTheme.text, -- 1033
										alignment = "Left" -- 1033
									} -- 1033
								) -- 1033
							) -- 1033
						else -- 1033
							____temp_61 = nil -- 1036
						end -- 1036
						local ____temp_62 -- 1037
						if activePage and canManage then -- 1037
							____temp_62 = React.createElement(MobileButton, { -- 1037
								tag = "mobile-feed-manage", -- 1037
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1037
								y = 0, -- 1037
								width = actionWidth, -- 1037
								height = actionHeight, -- 1037
								fontSize = actionFontSize, -- 1037
								text = zh and "管理" or "Manage", -- 1037
								disabled = preparing or transitioning ~= false, -- 1037
								onTapped = openManagement -- 1037
							}) -- 1037
						else -- 1037
							____temp_62 = nil -- 1041
						end -- 1041
						local ____temp_63 -- 1042
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1042
							____temp_63 = React.createElement( -- 1042
								MobileButton, -- 1043
								{ -- 1043
									tag = activePage and "mobile-feed-remix" or nil, -- 1043
									x = infoWidth - 2 * actionWidth - actionGap, -- 1043
									y = 0, -- 1043
									width = actionWidth, -- 1043
									height = actionHeight, -- 1043
									fontSize = actionFontSize, -- 1043
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1043
									disabled = not activePage or preparing or transitioning ~= false, -- 1043
									onTapped = function() return commit("remix") end -- 1043
								} -- 1043
							) -- 1043
						else -- 1043
							____temp_63 = nil -- 1054
						end -- 1054
						__TS__SparseArrayPush( -- 1054
							____array_66, -- 1054
							____React_createElement_65( -- 1054
								"node", -- 1054
								____temp_64, -- 1054
								____temp_61, -- 1054
								____temp_62, -- 1054
								____temp_63, -- 1054
								React.createElement( -- 1054
									MobileButton, -- 1055
									{ -- 1055
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1055
										x = infoWidth - actionWidth, -- 1055
										y = 0, -- 1055
										width = actionWidth, -- 1055
										height = actionHeight, -- 1055
										fontSize = actionFontSize, -- 1055
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1055
										primary = true, -- 1055
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1055
										onTapped = function() return commit("play") end -- 1055
									} -- 1055
								) -- 1055
							) -- 1055
						) -- 1055
						return ____React_createElement_69( -- 939
							"node", -- 939
							nil, -- 939
							____React_createElement_result_68, -- 939
							____temp_60, -- 939
							____React_createElement_67(__TS__SparseArraySpread(____array_66)) -- 939
						) -- 939
					end -- 929
				) -- 929
				local ____temp_70 -- 1074
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1074
					____temp_70 = React.createElement("label", { -- 1074
						x = infoX, -- 1074
						y = gestureHintY, -- 1074
						anchorX = 0, -- 1074
						fontName = fontName, -- 1074
						fontSize = 11, -- 1074
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "方向键选择 · L2/R2 翻卡" or "D-pad: Select · L2/R2: Browse")), -- 1074
						textWidth = infoWidth, -- 1074
						alignment = "Left", -- 1074
						color3 = goTheme.muted -- 1074
					}) -- 1074
				else -- 1074
					____temp_70 = nil -- 1093
				end -- 1093
				____temp_76 = ____React_createElement_75( -- 920
					"clip-node", -- 920
					____temp_74, -- 920
					____React_createElement_73("node", ____temp_71, ____TS__ArrayMap_result_72, ____temp_70) -- 920
				) -- 920
			else -- 920
				____temp_76 = React.createElement( -- 1096
					"node", -- 1096
					nil, -- 1096
					React.createElement("label", { -- 1096
						x = left + usableWidth / 2, -- 1096
						y = bottom + usableHeight / 2 + 20, -- 1096
						fontName = fontName, -- 1096
						fontSize = 22, -- 1096
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1096
						color3 = goTheme.text -- 1096
					}), -- 1096
					React.createElement("label", { -- 1096
						x = left + usableWidth / 2, -- 1096
						y = bottom + usableHeight / 2 - 28, -- 1096
						fontName = fontName, -- 1096
						fontSize = 14, -- 1096
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1096
						textWidth = usableWidth - 48, -- 1096
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1096
					}) -- 1096
				) -- 1096
			end -- 1096
			____createOpen_77 = ____temp_76 -- 920
		end -- 920
		__TS__SparseArrayPush(____array_101, ____createOpen_77) -- 920
		local ____temp_78 -- 1117
		if not createOpen and item == nil and tab == "local" then -- 1117
			____temp_78 = React.createElement( -- 1117
				"node", -- 1117
				nil, -- 1117
				React.createElement(MobileButton, { -- 1117
					tag = "mobile-empty-new", -- 1117
					x = left + 20, -- 1117
					y = bottom + 24, -- 1117
					width = (usableWidth - 52) / 2, -- 1117
					text = zh and "新建作品" or "New game", -- 1117
					onTapped = openCreate -- 1117
				}), -- 1117
				React.createElement( -- 1117
					MobileButton, -- 1127
					{ -- 1127
						tag = "mobile-empty-import", -- 1127
						x = left + 32 + (usableWidth - 52) / 2, -- 1127
						y = bottom + 24, -- 1127
						width = (usableWidth - 52) / 2, -- 1127
						text = zh and "导入作品包" or "Import package", -- 1127
						fontSize = 15, -- 1127
						primary = true, -- 1127
						onTapped = function() return openPackage("add", nil, true) end -- 1127
					} -- 1127
				) -- 1127
			) -- 1127
		else -- 1127
			____temp_78 = nil -- 1138
		end -- 1138
		__TS__SparseArrayPush(____array_101, ____temp_78) -- 1138
		local ____temp_79 -- 1139
		if item == nil and tab == "discover" and syncDiscover then -- 1139
			____temp_79 = React.createElement( -- 1139
				MobileButton, -- 1140
				{ -- 1140
					tag = "mobile-feed-empty-index", -- 1140
					x = left + (usableWidth - 160) / 2, -- 1140
					y = bottom + 24, -- 1140
					width = 160, -- 1140
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1140
					onTapped = function() -- 1140
						if discoverError ~= "" then -- 1140
							refreshDiscover(true) -- 1146
						else -- 1146
							openProjectIndex() -- 1146
						end -- 1146
					end -- 1146
				} -- 1146
			) -- 1146
		else -- 1146
			____temp_79 = nil -- 1148
		end -- 1148
		__TS__SparseArrayPush(____array_101, ____temp_79) -- 1148
		local ____React_createElement_82 = React.createElement -- 1148
		local ____array_81 = __TS__SparseArrayNew( -- 1148
			"node", -- 1148
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1148
			React.createElement(RoundedSurface, { -- 1148
				x = 0, -- 1148
				y = bottom + usableHeight - 76, -- 1148
				width = width, -- 1148
				height = height - bottom - usableHeight + 76, -- 1148
				radius = 0, -- 1148
				fillColor = goTheme.backgroundTop -- 1148
			}), -- 1148
			React.createElement( -- 1148
				"node", -- 1148
				{ -- 1148
					tag = "mobile-feed-scene-toggle", -- 1148
					x = left + 20, -- 1148
					y = bottom + usableHeight - 58, -- 1148
					width = 140, -- 1148
					height = 40, -- 1148
					anchorX = 0, -- 1148
					anchorY = 0, -- 1148
					touchEnabled = not preparing and not transitioning, -- 1148
					swallowTouches = true, -- 1148
					onMount = pressFeedback, -- 1148
					onTapped = function() -- 1148
						____local = getLocalEntries() -- 1170
						setTab(tab == "local" and "discover" or "local") -- 1171
					end -- 1169
				}, -- 1169
				React.createElement( -- 1169
					"node", -- 1169
					{ref = swapRef, x = 8, y = 20}, -- 1169
					React.createElement(GoIcon, { -- 1169
						name = "swap", -- 1169
						x = -8, -- 1169
						y = -8, -- 1169
						size = 16, -- 1169
						color = goTheme.brand -- 1169
					}) -- 1169
				), -- 1169
				React.createElement("label", { -- 1169
					x = 27, -- 1169
					y = 20, -- 1169
					anchorX = 0, -- 1169
					fontName = goTheme.headingFont, -- 1169
					fontSize = 17, -- 1169
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1169
					color3 = goTheme.text, -- 1169
					alignment = "Left" -- 1169
				}), -- 1169
				React.createElement("label", { -- 1169
					x = zh and 76 or 104, -- 1169
					y = 20, -- 1169
					anchorX = 0, -- 1169
					fontName = fontName, -- 1169
					fontSize = 11, -- 1169
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1169
					color3 = goTheme.muted, -- 1169
					alignment = "Left" -- 1169
				}) -- 1169
			) -- 1169
		) -- 1169
		local ____options_createProject_80 -- 1198
		if options.createProject then -- 1198
			____options_createProject_80 = React.createElement(MobileNewButton, { -- 1198
				tag = "mobile-feed-create", -- 1198
				x = left + usableWidth - 140, -- 1198
				y = bottom + usableHeight - 54, -- 1198
				text = zh and "制造" or "Create", -- 1198
				onTapped = openCreate -- 1198
			}) -- 1198
		else -- 1198
			____options_createProject_80 = nil -- 1206
		end -- 1206
		__TS__SparseArrayPush( -- 1206
			____array_81, -- 1206
			____options_createProject_80, -- 1206
			React.createElement( -- 1206
				"node", -- 1206
				{ -- 1206
					onMount = pressFeedback, -- 1206
					tag = "mobile-feed-settings", -- 1206
					x = left + usableWidth - 52, -- 1206
					y = bottom + usableHeight - 56, -- 1206
					width = 36, -- 1206
					height = 36, -- 1206
					anchorX = 0, -- 1206
					anchorY = 0, -- 1206
					touchEnabled = not preparing and not transitioning, -- 1206
					swallowTouches = true, -- 1206
					onTapped = function() -- 1206
						cancelGuide() -- 1219
						if settingsOpen then -- 1219
							closeSettings() -- 1220
						else -- 1220
							openSettings() -- 1221
						end -- 1221
					end -- 1218
				}, -- 1218
				React.createElement( -- 1218
					"node", -- 1218
					{ref = gearRef, x = 18, y = 18}, -- 1218
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1218
				) -- 1218
			) -- 1218
		) -- 1218
		__TS__SparseArrayPush( -- 1218
			____array_101, -- 1218
			____React_createElement_82(__TS__SparseArraySpread(____array_81)) -- 1218
		) -- 1218
		local ____temp_84 -- 1234
		if managementOpen and canManage and item then -- 1234
			____temp_84 = (function() -- 1234
				local menuWidth = math.min(208, infoWidth) -- 1235
				local ____array_83 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1235
					tag = "mobile-feed-share", -- 1237
					text = zh and "分享作品" or "Share game", -- 1237
					action = function() -- 1237
						closeManagement() -- 1237
						openPackage("share") -- 1237
					end -- 1237
				}}) or ({}))) -- 1237
				__TS__SparseArrayPush( -- 1237
					____array_83, -- 1237
					table.unpack(canSync and ({{ -- 1238
						tag = "mobile-feed-sync", -- 1238
						text = zh and "同步上游" or "Sync upstream", -- 1238
						action = function() -- 1238
							managementOpen = false -- 1238
							synchronize(item, false) -- 1238
						end -- 1238
					}}) or ({})) -- 1238
				) -- 1238
				local actions = {__TS__SparseArraySpread(____array_83)} -- 1236
				local menuPadding = 12 -- 1240
				local actionGap = 8 -- 1241
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1242
				return React.createElement( -- 1243
					"node", -- 1243
					{ -- 1243
						tag = "mobile-feed-management-menu", -- 1243
						order = 1500, -- 1243
						renderOrder = 1500, -- 1243
						renderGroup = true, -- 1243
						width = width, -- 1243
						height = height, -- 1243
						anchorX = 0, -- 1243
						anchorY = 0, -- 1243
						touchEnabled = true, -- 1243
						swallowTouches = true, -- 1243
						onTapped = closeManagement -- 1243
					}, -- 1243
					React.createElement( -- 1243
						"draw-node", -- 1243
						{x = width / 2, y = height / 2}, -- 1243
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1243
					), -- 1243
					React.createElement( -- 1243
						"node", -- 1243
						{ -- 1243
							x = infoX + infoWidth - menuWidth, -- 1243
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1243
							width = menuWidth, -- 1243
							height = menuHeight, -- 1243
							anchorX = 0, -- 1243
							anchorY = 0, -- 1243
							touchEnabled = true, -- 1243
							swallowTouches = true -- 1243
						}, -- 1243
						React.createElement( -- 1243
							"draw-node", -- 1243
							{renderOrder = 1}, -- 1243
							React.createElement( -- 1243
								"polygon-shape", -- 1243
								{ -- 1243
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1243
									fillColor = colors.panelRaised, -- 1243
									borderWidth = goTheme.borderWidth / 2, -- 1243
									borderColor = colors.border -- 1243
								} -- 1243
							) -- 1243
						), -- 1243
						__TS__ArrayMap( -- 1249
							actions, -- 1249
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1249
								key = action.tag, -- 1249
								tag = action.tag, -- 1249
								x = menuPadding, -- 1249
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1249
								width = menuWidth - menuPadding * 2, -- 1249
								text = action.text, -- 1249
								fontSize = 15, -- 1249
								onTapped = action.action -- 1249
							}) end -- 1249
						) -- 1249
					) -- 1249
				) -- 1249
			end)() -- 1234
		else -- 1234
			____temp_84 = nil -- 1254
		end -- 1254
		__TS__SparseArrayPush(____array_101, ____temp_84) -- 1254
		local ____syncConfirmation_85 -- 1255
		if syncConfirmation then -- 1255
			____syncConfirmation_85 = React.createElement( -- 1255
				"node", -- 1255
				{ -- 1255
					tag = "mobile-feed-sync-confirmation", -- 1255
					order = 2000, -- 1255
					renderOrder = 2000, -- 1255
					renderGroup = true, -- 1255
					width = width, -- 1255
					height = height, -- 1255
					anchorX = 0, -- 1255
					anchorY = 0, -- 1255
					touchEnabled = true, -- 1255
					swallowTouches = true, -- 1255
					onTapped = function() -- 1255
					end -- 1256
				}, -- 1256
				React.createElement( -- 1256
					"draw-node", -- 1256
					nil, -- 1256
					React.createElement("rect-shape", { -- 1256
						centerX = width / 2, -- 1256
						centerY = height / 2, -- 1256
						width = width, -- 1256
						height = height, -- 1256
						fillColor = 3490318859 -- 1256
					}) -- 1256
				), -- 1256
				React.createElement( -- 1256
					"node", -- 1256
					{ -- 1256
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1256
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1256
						width = math.min(440, usableWidth - 24), -- 1256
						height = math.min(310, usableHeight - 24), -- 1256
						anchorX = 0, -- 1256
						anchorY = 0 -- 1256
					}, -- 1256
					React.createElement( -- 1256
						"draw-node", -- 1256
						{renderOrder = 1}, -- 1256
						React.createElement( -- 1256
							"polygon-shape", -- 1256
							{ -- 1256
								verts = roundedRectVerts( -- 1256
									math.min(440, usableWidth - 24), -- 1260
									math.min(310, usableHeight - 24), -- 1260
									24 -- 1260
								), -- 1260
								fillColor = goTheme.panel, -- 1260
								borderWidth = goTheme.borderWidth / 2, -- 1260
								borderColor = goTheme.border -- 1260
							} -- 1260
						) -- 1260
					), -- 1260
					React.createElement( -- 1260
						"label", -- 1260
						{ -- 1260
							x = 20, -- 1260
							y = math.min(310, usableHeight - 24) - 32, -- 1260
							anchorX = 0, -- 1260
							fontName = fontName, -- 1260
							fontSize = 20, -- 1260
							color3 = goTheme.text, -- 1260
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1260
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1260
							alignment = "Left", -- 1260
							renderOrder = 2 -- 1260
						} -- 1260
					), -- 1260
					React.createElement( -- 1260
						"label", -- 1260
						{ -- 1260
							x = 20, -- 1260
							y = math.min(310, usableHeight - 24) - 82, -- 1260
							anchorX = 0, -- 1260
							fontName = fontName, -- 1260
							fontSize = 13, -- 1260
							color3 = goTheme.muted, -- 1260
							text = conciseDescription(syncFailure, 90), -- 1260
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1260
							alignment = "Left", -- 1260
							renderOrder = 2 -- 1260
						} -- 1260
					), -- 1260
					React.createElement( -- 1260
						"label", -- 1260
						{ -- 1260
							x = 20, -- 1260
							y = math.min(310, usableHeight - 24) - 158, -- 1260
							anchorX = 0, -- 1260
							fontName = fontName, -- 1260
							fontSize = 14, -- 1260
							color3 = goTheme.danger, -- 1260
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1260
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1260
							alignment = "Left", -- 1260
							renderOrder = 2 -- 1260
						} -- 1260
					), -- 1260
					React.createElement( -- 1260
						OverlayActionButton, -- 1269
						{ -- 1269
							tag = "mobile-feed-sync-cancel", -- 1269
							x = 20, -- 1269
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1269
							text = zh and "保留本地" or "Keep local", -- 1269
							onTapped = dismissSyncConfirmation -- 1269
						} -- 1269
					), -- 1269
					React.createElement( -- 1269
						OverlayActionButton, -- 1271
						{ -- 1271
							tag = "mobile-feed-sync-force", -- 1271
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1271
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1271
							text = zh and "强制同步" or "Force sync", -- 1271
							danger = true, -- 1271
							onTapped = function() -- 1271
								if syncConfirmation then -- 1271
									synchronize(syncConfirmation, true) -- 1272
								end -- 1272
							end -- 1272
						} -- 1272
					) -- 1272
				) -- 1272
			) -- 1272
		else -- 1272
			____syncConfirmation_85 = nil -- 1274
		end -- 1274
		__TS__SparseArrayPush(____array_101, ____syncConfirmation_85) -- 1274
		local ____preparing_92 -- 1275
		if preparing then -- 1275
			local ____React_createElement_91 = React.createElement -- 1275
			local ____array_90 = __TS__SparseArrayNew( -- 1275
				"node", -- 1275
				{ -- 1275
					tag = "mobile-feed-download", -- 1275
					order = 2000, -- 1275
					width = width, -- 1275
					height = height, -- 1275
					anchorX = 0, -- 1275
					anchorY = 0, -- 1275
					touchEnabled = true, -- 1275
					swallowTouches = true -- 1275
				}, -- 1275
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1275
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1275
				React.createElement("label", { -- 1275
					x = width / 2, -- 1275
					y = height / 2 + 12, -- 1275
					fontName = fontName, -- 1275
					fontSize = 16, -- 1275
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1275
					color3 = goTheme.text -- 1275
				}) -- 1275
			) -- 1275
			local ____React_createElement_89 = React.createElement -- 1275
			local ____temp_87 = {tag = "mobile-feed-download-track"} -- 1275
			local ____React_createElement_result_88 = React.createElement(RoundedSurface, { -- 1275
				x = width / 2 - 100, -- 1275
				y = height / 2 - 24, -- 1275
				width = 200, -- 1275
				height = 5, -- 1275
				radius = 2.5, -- 1275
				fillColor = goTheme.border -- 1275
			}) -- 1275
			local ____temp_86 -- 1297
			if prepareProgress > 0 then -- 1297
				____temp_86 = React.createElement(RoundedSurface, { -- 1297
					x = width / 2 - 100, -- 1297
					y = height / 2 - 24, -- 1297
					width = 200 * prepareProgress, -- 1297
					height = 5, -- 1297
					radius = 2.5, -- 1297
					fillColor = goTheme.brand -- 1297
				}) -- 1297
			else -- 1297
				____temp_86 = nil -- 1306
			end -- 1306
			__TS__SparseArrayPush( -- 1306
				____array_90, -- 1306
				____React_createElement_89("node", ____temp_87, ____React_createElement_result_88, ____temp_86), -- 1306
				React.createElement( -- 1306
					"label", -- 1306
					{ -- 1306
						tag = "mobile-feed-download-percent", -- 1306
						x = width / 2, -- 1306
						y = height / 2 - 55, -- 1306
						fontName = fontName, -- 1306
						fontSize = 12, -- 1306
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1306
						textWidth = usableWidth - 64, -- 1306
						color3 = goTheme.muted -- 1306
					} -- 1306
				), -- 1306
				React.createElement(MobileButton, { -- 1306
					tag = "mobile-feed-download-cancel", -- 1306
					x = width / 2 - 52, -- 1306
					y = height / 2 - 116, -- 1306
					width = 104, -- 1306
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1306
					danger = true, -- 1306
					disabled = prepareCanceled, -- 1306
					onTapped = cancelPrepare -- 1306
				}) -- 1306
			) -- 1306
			____preparing_92 = ____React_createElement_91(__TS__SparseArraySpread(____array_90)) -- 1275
		else -- 1275
			____preparing_92 = nil -- 1322
		end -- 1322
		__TS__SparseArrayPush(____array_101, ____preparing_92) -- 1322
		local ____createOpen_100 -- 1323
		if createOpen then -- 1323
			____createOpen_100 = (function() -- 1324
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1325
				local sheetWidth = usableWidth -- 1326
				local contentWidth = sheetWidth - 40 -- 1327
				local actionGap = 12 -- 1328
				local actionsWidth = shortLandscape and math.min( -- 1329
					300, -- 1329
					math.floor(contentWidth * 0.42) -- 1329
				) or contentWidth -- 1329
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1330
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1331
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1332
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1333
				local ____React_createElement_99 = React.createElement -- 1333
				local ____array_98 = __TS__SparseArrayNew( -- 1333
					"node", -- 1333
					{ -- 1333
						tag = "mobile-project-create-sheet", -- 1333
						order = 10000, -- 1333
						width = width, -- 1333
						height = height, -- 1333
						anchorX = 0, -- 1333
						anchorY = 0, -- 1333
						touchEnabled = true, -- 1333
						swallowTouches = true -- 1333
					}, -- 1333
					React.createElement( -- 1333
						"node", -- 1333
						{ -- 1333
							tag = "mobile-project-create-focus-observer", -- 1333
							order = 1000, -- 1333
							width = width, -- 1333
							height = height, -- 1333
							anchorX = 0, -- 1333
							anchorY = 0, -- 1333
							touchEnabled = true, -- 1333
							swallowTouches = false, -- 1333
							swallowMouseWheel = false, -- 1333
							onTapFilter = function(touch) -- 1333
								touch.enabled = false -- 1356
								if not canEditCreate() then -- 1356
									return -- 1357
								end -- 1357
								local input = createInputRef.current -- 1358
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1359
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1360
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1361
								if not inside then -- 1361
									blurCreateInput() -- 1362
								end -- 1362
							end -- 1355
						} -- 1355
					), -- 1355
					React.createElement( -- 1355
						"draw-node", -- 1355
						{ -- 1355
							tag = "mobile-project-create-backdrop", -- 1355
							order = 0, -- 1355
							renderOrder = 0, -- 1355
							x = width / 2, -- 1355
							y = height / 2 -- 1355
						}, -- 1355
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1355
					) -- 1355
				) -- 1355
				local ____React_createElement_97 = React.createElement -- 1355
				local ____array_96 = __TS__SparseArrayNew( -- 1355
					"node", -- 1355
					{ -- 1355
						ref = createPanelRef, -- 1355
						order = 10, -- 1355
						renderOrder = 10, -- 1355
						x = left, -- 1355
						y = bottom, -- 1355
						width = sheetWidth, -- 1355
						height = sheetHeight, -- 1355
						anchorX = 0, -- 1355
						anchorY = 0, -- 1355
						touchEnabled = true, -- 1355
						swallowTouches = true -- 1355
					}, -- 1355
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1355
					React.createElement("label", { -- 1355
						x = 20, -- 1355
						y = sheetHeight - 24, -- 1355
						anchorX = 0, -- 1355
						anchorY = 1, -- 1355
						fontName = fontName, -- 1355
						fontSize = 22, -- 1355
						text = zh and "新建项目" or "New project", -- 1355
						color3 = goTheme.text, -- 1355
						alignment = "Left" -- 1355
					}), -- 1355
					__TS__ArrayMap( -- 1399
						{"typescript", "lua"}, -- 1399
						function(____, language, i) return React.createElement( -- 1399
							MobileChoiceButton, -- 1400
							{ -- 1400
								tag = "mobile-project-create-language-" .. language, -- 1400
								x = 20 + i * 144, -- 1400
								y = sheetHeight - 98, -- 1400
								width = language == "lua" and 84 or 132, -- 1400
								text = language == "lua" and "Lua" or "TypeScript", -- 1400
								selected = createLanguage == language, -- 1400
								renderOrder = 10, -- 1400
								onTapped = function() -- 1400
									if not canEditCreate() then -- 1400
										return -- 1409
									end -- 1409
									blurCreateInput() -- 1410
									createLanguage = language -- 1411
									render() -- 1412
								end -- 1408
							} -- 1408
						) end -- 1408
					), -- 1408
					React.createElement("label", { -- 1408
						x = 20, -- 1408
						y = sheetHeight - 110, -- 1408
						anchorX = 0, -- 1408
						anchorY = 1, -- 1408
						fontName = fontName, -- 1408
						fontSize = 14, -- 1408
						text = zh and "项目名称" or "Project name", -- 1408
						color3 = goTheme.muted, -- 1408
						alignment = "Left" -- 1408
					}) -- 1408
				) -- 1408
				local ____keptInput_95 -- 1427
				if keptInput then -- 1427
					____keptInput_95 = nil -- 1427
				else -- 1427
					____keptInput_95 = React.createElement("node", { -- 1427
						tag = "mobile-project-create-input", -- 1427
						ref = createInputRef, -- 1427
						renderOrder = 10, -- 1427
						x = 20, -- 1427
						y = sheetHeight - createInputTop - createInputHeight, -- 1427
						width = inputWidth, -- 1427
						height = createInputHeight, -- 1427
						anchorX = 0, -- 1427
						anchorY = 0, -- 1427
						onMount = createInput.mount -- 1427
					}) -- 1427
				end -- 1427
				__TS__SparseArrayPush( -- 1427
					____array_96, -- 1427
					____keptInput_95, -- 1427
					React.createElement("label", { -- 1427
						tag = "mobile-project-create-error", -- 1427
						x = 20, -- 1427
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1427
						anchorX = 0, -- 1427
						anchorY = 1, -- 1427
						fontName = fontName, -- 1427
						fontSize = 12, -- 1427
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1427
						textWidth = inputWidth, -- 1427
						alignment = "Left", -- 1427
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1427
					}), -- 1427
					React.createElement(MobileButton, { -- 1427
						tag = "mobile-project-create-cancel", -- 1427
						x = actionX, -- 1427
						y = actionY, -- 1427
						width = cancelWidth, -- 1427
						text = zh and "取消" or "Cancel", -- 1427
						renderOrder = 10, -- 1427
						onTapped = closeCreate -- 1427
					}), -- 1427
					React.createElement( -- 1427
						MobileButton, -- 1469
						{ -- 1469
							tag = "mobile-project-create-submit", -- 1469
							x = actionX + cancelWidth + actionGap, -- 1469
							y = actionY, -- 1469
							width = actionsWidth - cancelWidth - actionGap, -- 1469
							text = zh and "开始制造" or "Start creating", -- 1469
							primary = true, -- 1469
							renderOrder = 10, -- 1469
							onTapped = function() -- 1469
								if not dismissedCreateComposition then -- 1469
									submitCreate() -- 1478
								end -- 1478
								dismissedCreateComposition = false -- 1479
							end -- 1477
						} -- 1477
					) -- 1477
				) -- 1477
				__TS__SparseArrayPush( -- 1477
					____array_98, -- 1477
					____React_createElement_97(__TS__SparseArraySpread(____array_96)) -- 1477
				) -- 1477
				return ____React_createElement_99(__TS__SparseArraySpread(____array_98)) -- 1334
			end)() -- 1324
		else -- 1324
			____createOpen_100 = nil -- 1486
		end -- 1486
		__TS__SparseArrayPush(____array_101, ____createOpen_100) -- 1486
		__TS__SparseArrayPush( -- 1486
			____array_104, -- 1486
			____React_createElement_102(__TS__SparseArraySpread(____array_101)) -- 1486
		) -- 1486
		local ____projectIndexOpen_103 -- 1488
		if projectIndexOpen then -- 1488
			____projectIndexOpen_103 = React.createElement( -- 1488
				ProjectIndex, -- 1489
				{ -- 1489
					entries = entries(), -- 1489
					sortCache = indexSortCaches[tab], -- 1489
					kind = tab, -- 1489
					current = current(), -- 1489
					x = left, -- 1489
					y = bottom, -- 1489
					width = usableWidth, -- 1489
					height = usableHeight, -- 1489
					zh = zh, -- 1489
					discoverEmptyTitle = discoverEmptyTitle, -- 1489
					refreshing = catalogSyncing, -- 1489
					refreshStatus = catalogStatus, -- 1489
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1489
					onStatusReady = function(____, update) -- 1489
						catalogStatusView = update -- 1504
					end, -- 1503
					onClose = function() -- 1503
						projectIndexOpen = false -- 1507
						render() -- 1508
					end, -- 1506
					onSelect = function(____, entry) -- 1506
						projectIndexOpen = false -- 1511
						local location = resolveFeedLocation(____local, discover, entry) -- 1512
						tab = location.tab -- 1513
						index = location.index -- 1514
						render() -- 1515
					end -- 1510
				} -- 1510
			) -- 1510
		else -- 1510
			____projectIndexOpen_103 = nil -- 1518
		end -- 1518
		__TS__SparseArrayPush(____array_104, ____projectIndexOpen_103) -- 1518
		local scene = ____toNode_106(____React_createElement_105(__TS__SparseArraySpread(____array_104))) -- 751
		if scene ~= nil then -- 751
			host:addChild(scene) -- 1521
		end -- 1521
		mountSettings = function() -- 1522
			local header = headerRef.current -- 1523
			if not header then -- 1523
				return -- 1524
			end -- 1524
			local overlay = toNode(React.createElement( -- 1525
				"node", -- 1525
				{order = 1}, -- 1525
				React.createElement( -- 1525
					"node", -- 1525
					{ -- 1525
						width = width, -- 1525
						height = height, -- 1525
						anchorX = 0, -- 1525
						anchorY = 0, -- 1525
						touchEnabled = true, -- 1525
						swallowTouches = true, -- 1525
						onTapped = function() return closeSettings() end -- 1525
					} -- 1525
				), -- 1525
				React.createElement( -- 1525
					"node", -- 1525
					{ -- 1525
						ref = menuRef, -- 1525
						tag = "mobile-feed-settings-menu", -- 1525
						x = left + usableWidth - 20, -- 1525
						y = bottom + usableHeight - 64, -- 1525
						width = 174, -- 1525
						height = settingsHeight, -- 1525
						anchorX = 1, -- 1525
						anchorY = 1, -- 1525
						onMount = function(node) return node:perform(Spawn( -- 1525
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1547
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1548
						)) end -- 1548
					}, -- 1548
					React.createElement(RoundedSurface, { -- 1548
						width = 174, -- 1548
						height = settingsHeight, -- 1548
						radius = 12, -- 1548
						fillColor = goTheme.panel, -- 1548
						borderWidth = goTheme.borderWidth, -- 1548
						borderColor = goTheme.border, -- 1548
						shadow = true -- 1548
					}), -- 1548
					__TS__ArrayMap( -- 1562
						settingsActions, -- 1562
						function(____, action, i) return React.createElement( -- 1562
							"node", -- 1562
							{ -- 1562
								tag = action.tag, -- 1562
								x = 6, -- 1562
								y = settingsHeight - 48 * (i + 1), -- 1562
								width = 162, -- 1562
								height = 42, -- 1562
								anchorX = 0, -- 1562
								anchorY = 0, -- 1562
								touchEnabled = true, -- 1562
								swallowTouches = true, -- 1562
								onMount = pressFeedback, -- 1562
								onTapped = function() -- 1562
									closeSettings(true) -- 1567
									action.run() -- 1568
								end -- 1566
							}, -- 1566
							React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1566
							React.createElement("label", { -- 1566
								x = 38, -- 1566
								y = 21, -- 1566
								anchorX = 0, -- 1566
								fontName = fontName, -- 1566
								fontSize = 13, -- 1566
								text = action.text, -- 1566
								color3 = goTheme.text, -- 1566
								alignment = "Left" -- 1566
							}) -- 1566
						) end -- 1566
					) -- 1566
				) -- 1566
			)) -- 1566
			if overlay then -- 1566
				settingsOverlay = overlay -- 1578
				header:addChild(overlay) -- 1579
				local ____opt_107 = gearRef.current -- 1579
				if ____opt_107 ~= nil then -- 1579
					____opt_107:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1580
				end -- 1580
			end -- 1580
		end -- 1522
		if settingsOpen then -- 1522
			mountSettings() -- 1583
		end -- 1583
		if keptInput and createPanelRef.current then -- 1583
			keptInput.position = Vec2( -- 1585
				20, -- 1585
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1585
			) -- 1585
			createPanelRef.current:addChild(keptInput) -- 1586
		end -- 1586
		createInput.refresh() -- 1588
		if restoreFocus and not keptInput and createOpen then -- 1588
			createInput.focus(false) -- 1589
		end -- 1589
	end -- 660
	local function canBrowseWithGamepad() -- 1592
		return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning -- 1592
	end -- 1592
	local previousTrigger = false -- 1594
	local nextTrigger = false -- 1595
	attachGamepad( -- 1596
		host, -- 1596
		{ -- 1596
			initialTag = "mobile-feed-play", -- 1597
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1598
			onActive = function() -- 1599
				gamepadUsed = true -- 1600
				cancelGuide() -- 1601
				render() -- 1602
			end, -- 1599
			onDirectionEdge = function(button) -- 1604
				if not canBrowseWithGamepad() then -- 1604
					return -- 1605
				end -- 1605
				if button == "dpup" then -- 1605
					commit("previous") -- 1606
				elseif button == "dpdown" then -- 1606
					commit("next") -- 1607
				end -- 1607
			end, -- 1604
			onAxis = function(axis, value) -- 1609
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1609
					return -- 1610
				end -- 1610
				local previous = axis == "lefttrigger" -- 1611
				local ____previous_109 -- 1612
				if previous then -- 1612
					____previous_109 = previousTrigger -- 1612
				else -- 1612
					____previous_109 = nextTrigger -- 1612
				end -- 1612
				local held = ____previous_109 -- 1612
				local pressed = value >= (held and 0.35 or 0.6) -- 1613
				if previous then -- 1613
					previousTrigger = pressed -- 1614
				else -- 1614
					nextTrigger = pressed -- 1615
				end -- 1615
				if pressed and not held and canBrowseWithGamepad() then -- 1615
					commit(previous and "previous" or "next") -- 1617
				end -- 1617
			end, -- 1609
			onScroll = function(amount) -- 1620
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1620
					local ____opt_110 = findGamepadNode(host, "mobile-feed-description") -- 1620
					if ____opt_110 ~= nil then -- 1620
						____opt_110:emit("GamepadScroll", amount) -- 1622
					end -- 1622
				end -- 1622
			end, -- 1620
			onBack = function() -- 1625
				if preparing then -- 1625
					cancelPrepare() -- 1626
				elseif managementOpen then -- 1626
					closeManagement() -- 1627
				elseif syncConfirmation then -- 1627
					dismissSyncConfirmation() -- 1628
				elseif projectIndexOpen then -- 1628
					projectIndexOpen = false -- 1629
					render() -- 1629
				elseif createInput.isFocused() then -- 1629
					blurCreateInput() -- 1630
				elseif createOpen then -- 1630
					closeCreate() -- 1631
				elseif settingsOpen then -- 1631
					closeSettings() -- 1633
				else -- 1633
					switchMode() -- 1634
				end -- 1634
			end, -- 1625
			onActivate = function(target) -- 1636
				if target.tag == "mobile-project-create-input" then -- 1636
					target:emit("GamepadActivate") -- 1637
				else -- 1637
					if createInput.isComposing() then -- 1637
						blurCreateInput() -- 1640
						return -- 1641
					end -- 1641
					blurCreateInput() -- 1643
					dismissedCreateComposition = false -- 1644
					target:emit("Tapped") -- 1645
				end -- 1645
			end, -- 1636
			onButton = function(button) -- 1648
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1648
					return false -- 1649
				end -- 1649
				repeat -- 1649
					local ____switch258 = button -- 1649
					local ____cond258 = ____switch258 == "leftshoulder" -- 1649
					if ____cond258 then -- 1649
						setTab("discover") -- 1652
						return true -- 1653
					end -- 1653
					____cond258 = ____cond258 or ____switch258 == "rightshoulder" -- 1653
					if ____cond258 then -- 1653
						setTab("local") -- 1655
						return true -- 1656
					end -- 1656
					____cond258 = ____cond258 or ____switch258 == "back" -- 1656
					if ____cond258 then -- 1656
						openSettings() -- 1658
						return true -- 1659
					end -- 1659
					____cond258 = ____cond258 or ____switch258 == "x" -- 1659
					if ____cond258 then -- 1659
						commit("remix") -- 1661
						return true -- 1662
					end -- 1662
					____cond258 = ____cond258 or ____switch258 == "y" -- 1662
					if ____cond258 then -- 1662
						local ____opt_112 = findGamepadNode(host, "mobile-feed-create") -- 1662
						if ____opt_112 ~= nil then -- 1662
							____opt_112:emit("Tapped") -- 1664
						end -- 1664
						return true -- 1665
					end -- 1665
					____cond258 = ____cond258 or ____switch258 == "start" -- 1665
					if ____cond258 then -- 1665
						openProjectIndex() -- 1667
						return true -- 1668
					end -- 1668
					____cond258 = ____cond258 or ____switch258 == "rightstick" -- 1668
					if ____cond258 then -- 1668
						local ____opt_114 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1668
						if ____opt_114 ~= nil then -- 1668
							____opt_114:emit("Tapped") -- 1670
						end -- 1670
						return true -- 1671
					end -- 1671
					do -- 1671
						return false -- 1673
					end -- 1673
				until true -- 1673
			end -- 1648
		} -- 1648
	) -- 1648
	host:onAppChange(function(setting) -- 1677
		if setting == "Locale" then -- 1677
			local activeEntry = current() -- 1679
			managementOpen = false -- 1680
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1681
			____local = getLocalEntries() -- 1682
			discover = getDiscoverEntries() -- 1683
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1684
			tab = location.tab -- 1685
			index = location.index -- 1686
			render() -- 1687
		elseif setting == "Size" then -- 1687
			render(true) -- 1688
		end -- 1688
	end) -- 1677
	host:onAppEvent(function(event) -- 1690
		if event == "BackButton" then -- 1690
			if preparing then -- 1690
				cancelPrepare() -- 1692
			elseif managementOpen then -- 1692
				closeManagement() -- 1693
			elseif syncConfirmation then -- 1693
				dismissSyncConfirmation() -- 1694
			elseif settingsOpen then -- 1694
				closeSettings() -- 1696
			elseif projectIndexOpen then -- 1696
				projectIndexOpen = false -- 1698
				render() -- 1699
			elseif createOpen then -- 1699
				closeCreate() -- 1700
			end -- 1700
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1700
			blurCreateInput() -- 1702
			if transitioning == "play" or transitioning == "remix" then -- 1702
				render() -- 1703
			end -- 1703
		end -- 1703
	end) -- 1690
	host:onCleanup(function() -- 1706
		if updatePanel ~= nil then -- 1706
			updatePanel:removeFromParent(true) -- 1707
		end -- 1707
		blurCreateInput() -- 1708
		active = false -- 1709
		if packagePanel ~= nil then -- 1709
			packagePanel:removeFromParent(true) -- 1710
		end -- 1710
		packagePanel = nil -- 1711
	end) -- 1706
	host:slot( -- 1713
		"RestoreFeedEntry", -- 1713
		function(entry) -- 1713
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1713
				return -- 1714
			end -- 1714
			managementOpen = false -- 1715
			returnEntry = entry -- 1716
			____local = getLocalEntries() -- 1717
			discover = getDiscoverEntries() -- 1718
			local location = resolveFeedLocation(____local, discover, entry) -- 1719
			tab = location.tab -- 1720
			index = location.index -- 1721
			render() -- 1722
		end -- 1713
	) -- 1713
	host:slot( -- 1724
		"SuspendLocalUI", -- 1724
		function() -- 1724
			if packagePanel then -- 1724
				packagePanel.visible = false -- 1725
			end -- 1725
			blurCreateInput() -- 1726
			cancelGuide() -- 1727
			transitionRevision = transitionRevision + 1 -- 1728
			transitioning = false -- 1729
		end -- 1724
	) -- 1724
	host:slot( -- 1731
		"ResumeLocalUI", -- 1731
		function() -- 1731
			if packagePanel then -- 1731
				packagePanel.visible = host.visible -- 1732
			end -- 1732
			leaving = false -- 1733
			render() -- 1734
		end -- 1731
	) -- 1731
	refreshDiscover = function(force) -- 1736
		if not syncDiscover or catalogSyncing or not isActive() then -- 1736
			return -- 1737
		end -- 1737
		catalogSyncing = true -- 1738
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1739
		discoverError = "" -- 1740
		render() -- 1741
		syncDiscover( -- 1742
			function(message) -- 1742
				if not isActive() then -- 1742
					return -- 1743
				end -- 1743
				catalogStatus = message -- 1744
				if catalogStatusView ~= nil then -- 1744
					catalogStatusView(message) -- 1745
				end -- 1745
			end, -- 1742
			function(success, message) -- 1746
				if not isActive() then -- 1746
					return -- 1747
				end -- 1747
				catalogSyncing = false -- 1748
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1749
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1750
				local previousCount = #discover -- 1751
				local refreshed = getDiscoverEntries() -- 1752
				if success or #refreshed > 0 then -- 1752
					discover = refreshed -- 1753
				end -- 1753
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1754
				if not force and not projectIndexOpen then -- 1754
					tab = resolveDiscoverRefreshTab( -- 1757
						tab, -- 1757
						userSelectedTab, -- 1757
						previousCount, -- 1757
						#discover, -- 1757
						#____local -- 1757
					) -- 1757
				end -- 1757
				if selected ~= nil then -- 1757
					local location = resolveFeedLocation(____local, discover, selected) -- 1759
					if location.tab == tab then -- 1759
						index = location.index -- 1760
					end -- 1760
				end -- 1760
				index = normalizeFeedIndex( -- 1762
					index, -- 1762
					#entries() -- 1762
				) -- 1762
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1762
					render() -- 1764
				end -- 1764
			end, -- 1746
			force -- 1765
		) -- 1765
	end -- 1736
	if syncDiscover then -- 1736
		refreshDiscover(false) -- 1767
	else -- 1767
		render() -- 1768
	end -- 1768
	return host -- 1769
end -- 109
return ____exports -- 109