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
	local mouthMask = reference() -- 157
	local launchRef = reference() -- 158
	local cableRef = reference() -- 159
	local slotRef = reference() -- 160
	local lastTouchTime = App.runningTime -- 161
	local guideShown = false -- 162
	local lastTapTime = -1 -- 163
	local transitionRevision = 0 -- 164
	local guidePlayed = false -- 165
	local function cancelGuide() -- 166
		lastTouchTime = App.runningTime -- 167
		guideShown = false -- 168
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 168
		if ____opt_5 ~= nil then -- 168
			____opt_5:removeFromParent(true) -- 169
		end -- 169
	end -- 166
	local indexRef = reference() -- 171
	local infoRef = reference() -- 172
	local headerRef = reference() -- 173
	local menuRef = reference() -- 174
	local swapRef = reference() -- 175
	local gearRef = reference() -- 176
	local dragStartX = 0 -- 177
	local dragStartY = 0 -- 178
	local dragSampleTime = 0 -- 179
	local dragVelocityX = 0 -- 180
	local createInputRef = reference() -- 181
	local discover = getDiscoverEntries() -- 182
	local ____local = getLocalEntries() -- 183
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 185
	tab = initialLocation.tab -- 186
	index = initialLocation.index -- 187
	host = Node() -- 189
	host.tag = "mobile-feed" -- 190
	host.scaleX = App.devicePixelRatio -- 191
	host.scaleY = App.devicePixelRatio -- 192
	host:addTo(Director.systemUI) -- 193
	local function isActive() -- 195
		return active and not leaving and host.parent ~= nil -- 195
	end -- 195
	local function closeSettings() -- 197
		if not settingsOpen then -- 197
			return -- 198
		end -- 198
		settingsOpen = false -- 199
		if gearRef.current then -- 199
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 200
		end -- 200
		local menu = menuRef.current -- 201
		if not menu or App.reducedMotion then -- 201
			render() -- 203
			return -- 204
		end -- 204
		menu:perform(Spawn( -- 206
			Opacity(0.16, menu.opacity, 0), -- 208
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 209
			Move( -- 210
				0.16, -- 210
				menu.position, -- 210
				Vec2(menu.x, menu.y + 6), -- 210
				Ease.InQuad -- 210
			) -- 210
		)) -- 210
		thread(function() -- 213
			sleep(0.16) -- 214
			if isActive() and menuRef.current == menu then -- 214
				render() -- 215
			end -- 215
		end) -- 213
	end -- 197
	local function entries() -- 218
		return tab == "discover" and discover or ____local -- 218
	end -- 218
	local function current() -- 219
		return entries()[normalizeFeedIndex( -- 219
			index, -- 219
			#entries() -- 219
		) + 1] -- 219
	end -- 219
	local rememberedEntryKey = "" -- 220
	local function rememberCurrent() -- 221
		local item = current() -- 222
		if item == nil or not options.onCurrentEntryChanged then -- 222
			return -- 223
		end -- 223
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 224
		if key == rememberedEntryKey then -- 224
			return -- 225
		end -- 225
		rememberedEntryKey = key -- 226
		rememberedEntries[item.kind] = item -- 227
		options.onCurrentEntryChanged(item) -- 228
	end -- 221
	local function canEditCreate() -- 230
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 230
	end -- 230
	local createInput = createTextInput({ -- 231
		fontSize = math.floor(16 * mobileFontScale), -- 232
		singleLine = true, -- 233
		background = colors.background, -- 234
		getText = function() return createName end, -- 235
		setText = function(text) -- 236
			createName = text -- 237
		end, -- 236
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 239
		isEnabled = canEditCreate, -- 240
		onReturn = function() -- 241
			submitCreate() -- 242
			return true -- 243
		end -- 241
	}) -- 241
	local blurCreateInput = createInput.blur -- 246
	local function closeCreate() -- 247
		blurCreateInput() -- 248
		createOpen = false -- 249
		createName = "" -- 250
		createError = "" -- 251
		render() -- 252
	end -- 247
	local function openCreate() -- 254
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 254
			return -- 255
		end -- 255
		projectIndexOpen = false -- 256
		createOpen = true -- 257
		createLanguage = "typescript" -- 258
		createName = "" -- 259
		dismissedCreateComposition = false -- 260
		createError = "" -- 261
		render() -- 262
		createInput.deferFocus() -- 263
	end -- 254
	local function openProjectIndex() -- 265
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 265
			return -- 266
		end -- 266
		if tab == "local" then -- 266
			____local = getLocalEntries() -- 267
		end -- 267
		projectIndexOpen = true -- 268
		render() -- 269
	end -- 265
	submitCreate = function() -- 271
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 271
			return -- 272
		end -- 272
		if createInput.isComposing() then -- 272
			return -- 273
		end -- 273
		local name = normalizeMobileProjectName(createName) -- 274
		if not name then -- 274
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 276
			render() -- 277
			return -- 278
		end -- 278
		local language = createLanguage -- 280
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 281
		blurCreateInput() -- 282
		createOpen = false -- 283
		createName = "" -- 284
		render() -- 285
		onRemix( -- 286
			draftEntry, -- 286
			function() return options.createProject(draftEntry.title, language) end -- 286
		) -- 286
	end -- 271
	local function openPackage(mode, path, pickOnOpen) -- 289
		if pickOnOpen == nil then -- 289
			pickOnOpen = false -- 289
		end -- 289
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 289
			return -- 301
		end -- 301
		projectIndexOpen = false -- 302
		settingsOpen = false -- 303
		render() -- 304
		packagePanel = startPackagePanel({ -- 305
			mode = mode, -- 306
			path = path, -- 307
			pickOnOpen = pickOnOpen, -- 308
			entry = current(), -- 309
			onNew = openCreate, -- 310
			onClosed = function() -- 311
				packagePanel = nil -- 312
			end, -- 311
			onImported = function(entry, play) -- 314
				if not isActive() then -- 314
					return -- 315
				end -- 315
				____local = getLocalEntries(entry.workDir) -- 316
				local imported = __TS__ArrayFind( -- 317
					____local, -- 317
					function(____, item) return item.workDir == entry.workDir end -- 317
				) or entry -- 317
				returnEntry = imported -- 318
				local location = resolveFeedLocation(____local, discover, imported) -- 319
				tab = "local" -- 320
				index = location.index -- 321
				render() -- 322
				if play then -- 322
					onPlay(imported) -- 323
				end -- 323
			end -- 314
		}) -- 314
	end -- 289
	local updateAvailable = Updater.getState().available -- 328
	local function openUpdate() -- 329
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 329
			return -- 330
		end -- 330
		if not Updater.getState().available then -- 330
			Updater.checkForUpdates() -- 331
		end -- 331
		updatePanel = createGoUpdaterPanel(function() -- 332
			updatePanel = nil -- 332
		end) -- 332
		updatePanel:addTo(Director.systemUI) -- 333
	end -- 329
	local receiveElapsed = 0 -- 335
	host:schedule(function(dt) -- 336
		receiveElapsed = receiveElapsed + dt -- 337
		if receiveElapsed < 0.5 then -- 337
			return false -- 338
		end -- 338
		receiveElapsed = 0 -- 339
		local available = Updater.getState().available -- 340
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 340
			updateAvailable = available -- 342
			render() -- 343
		end -- 343
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 343
			if not settingsOpen and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 343
				local guide = createGestureGuide(zh) -- 366
				guide.order = 500 -- 367
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 368
				host:addChild(guide) -- 369
				guideShown = true -- 370
				guidePlayed = true -- 371
			end -- 371
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 373
			if path ~= "" then -- 373
				openPackage("receive", path) -- 374
			end -- 374
		end -- 374
		return false -- 376
	end) -- 336
	local function setTab(next) -- 379
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 379
			return -- 380
		end -- 380
		userSelectedTab = true -- 381
		returnEntry = nil -- 382
		if tab == next then -- 382
			return -- 383
		end -- 383
		if createOpen then -- 383
			blurCreateInput() -- 385
			createOpen = false -- 386
			createName = "" -- 387
			createError = "" -- 388
		end -- 388
		local direction = next == "discover" and 1 or -1 -- 390
		local ____App_reducedMotion_7 -- 391
		if App.reducedMotion then -- 391
			____App_reducedMotion_7 = nil -- 391
		else -- 391
			____App_reducedMotion_7 = cardRef.current -- 391
		end -- 391
		local outgoing = ____App_reducedMotion_7 -- 391
		if outgoing ~= nil then -- 391
			outgoing:removeFromParent(false) -- 392
		end -- 392
		tab = next -- 393
		local target = rememberedEntries[next] -- 394
		local ____temp_10 -- 395
		if target == nil then -- 395
			____temp_10 = nil -- 395
		else -- 395
			____temp_10 = resolveFeedLocation(____local, discover, target) -- 395
		end -- 395
		local location = ____temp_10 -- 395
		index = (location and location.tab) == next and location.index or 0 -- 396
		render() -- 397
		if not App.reducedMotion then -- 397
			local incoming = launchRef.current -- 399
			if incoming then -- 399
				incoming:perform(Spawn( -- 401
					Opacity(0.24, 0, 1), -- 403
					Move( -- 404
						0.43, -- 404
						Vec2(incoming.x + direction * 52, incoming.y), -- 404
						incoming.position, -- 404
						Ease.OutBack -- 404
					), -- 404
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 405
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 406
				)) -- 406
			end -- 406
			local ____opt_13 = infoRef.current -- 406
			if ____opt_13 ~= nil then -- 406
				____opt_13:perform(Spawn( -- 409
					Opacity(0.31, 0, 1), -- 409
					Move( -- 409
						0.31, -- 409
						Vec2(0, -16), -- 409
						Vec2.zero, -- 409
						Ease.OutCubic -- 409
					) -- 409
				)) -- 409
			end -- 409
			local ____opt_15 = swapRef.current -- 409
			if ____opt_15 ~= nil then -- 409
				____opt_15:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 410
			end -- 410
			if outgoing then -- 410
				local ghost = Node() -- 412
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 413
				local disable -- 414
				disable = function(node) -- 414
					node.touchEnabled = false -- 415
					node:eachChild(function(child) -- 416
						disable(child) -- 417
						return false -- 418
					end) -- 416
				end -- 414
				disable(outgoing) -- 421
				ghost:addChild(outgoing) -- 422
				host:addChild(ghost) -- 423
				outgoing:perform(Spawn( -- 424
					Opacity(0.19, outgoing.opacity, 0), -- 424
					Move( -- 424
						0.19, -- 424
						outgoing.position, -- 424
						Vec2(-direction * 48, 0), -- 424
						Ease.OutCubic -- 424
					) -- 424
				)) -- 424
				thread(function() -- 425
					sleep(0.2) -- 426
					if ghost.parent then -- 426
						ghost:removeFromParent(true) -- 427
					end -- 427
				end) -- 425
			end -- 425
		end -- 425
	end -- 379
	local function activate(action, item) -- 432
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 432
			return -- 433
		end -- 433
		if item.importOnly and (action ~= "play" or item.installed) then -- 433
			return -- 434
		end -- 434
		if item.webPlayUrl then -- 434
			render() -- 436
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 437
			if url then -- 437
				App:openURL(url) -- 438
			end -- 438
			return -- 439
		end -- 439
		item.launchError = nil -- 441
		local function done() -- 442
			if item.importOnly then -- 442
				render() -- 443
				return -- 443
			end -- 443
			returnEntry = item -- 444
			local ____temp_17 -- 445
			if action == "play" then -- 445
				____temp_17 = onPlay(item) -- 445
			else -- 445
				____temp_17 = onRemix(item) -- 445
			end -- 445
			return ____temp_17 -- 445
		end -- 442
		if item.kind == "local" or item.installed then -- 442
			done() -- 448
			return -- 449
		end -- 449
		preparing = true -- 451
		prepareProgress = 0 -- 452
		prepareTransferredBytes = 0 -- 453
		prepareCanceled = false -- 454
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 455
		render() -- 456
		local repairIncomplete = repairResourceId == item.id -- 457
		repairResourceId = "" -- 458
		prepare( -- 459
			item, -- 459
			repairIncomplete, -- 459
			function(progress, message, transferredBytes) -- 459
				if not isActive() then -- 459
					return -- 460
				end -- 460
				prepareProgress = math.max( -- 461
					0, -- 461
					math.min(1, progress) -- 461
				) -- 461
				if transferredBytes ~= nil then -- 461
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 462
				end -- 462
				prepareStatus = message -- 463
				render() -- 464
			end, -- 459
			function(success, ready, message, repairable) -- 465
				if not isActive() then -- 465
					return -- 466
				end -- 466
				preparing = false -- 467
				if not success or not ready then -- 467
					repairResourceId = repairable and item.id or "" -- 469
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 470
					render() -- 471
					return -- 472
				end -- 472
				item.fileName = ready.fileName -- 474
				item.workDir = ready.workDir -- 475
				item.installed = true -- 476
				prepareStatus = "" -- 477
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 477
					done() -- 478
				else -- 478
					render() -- 479
				end -- 479
			end, -- 465
			function() return prepareCanceled or not isActive() end -- 480
		) -- 480
	end -- 432
	local function cancelPrepare() -- 482
		if not preparing or prepareCanceled then -- 482
			return -- 483
		end -- 483
		prepareCanceled = true -- 484
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 485
		render() -- 486
	end -- 482
	local function closeManagement() -- 488
		managementOpen = false -- 488
		render() -- 488
	end -- 488
	local function openManagement() -- 489
		local item = current() -- 490
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 490
			return -- 492
		end -- 492
		managementOpen = not managementOpen -- 493
		render() -- 494
	end -- 489
	local function dismissSyncConfirmation() -- 496
		syncConfirmation = nil -- 496
		render() -- 496
	end -- 496
	local function synchronize(item, force) -- 497
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 497
			return -- 499
		end -- 499
		syncConfirmation = nil -- 500
		managementOpen = false -- 501
		preparing = true -- 502
		synchronizing = true -- 503
		prepareProgress = 0 -- 504
		prepareTransferredBytes = 0 -- 505
		prepareCanceled = false -- 506
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 507
		render() -- 508
		options.sync( -- 509
			item, -- 509
			force, -- 509
			function(progress, message, transferredBytes) -- 509
				if not isActive() then -- 509
					return -- 510
				end -- 510
				prepareProgress = math.max( -- 511
					0, -- 511
					math.min(1, progress) -- 511
				) -- 511
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 512
				prepareStatus = message -- 513
				render() -- 514
			end, -- 509
			function(success, ready, message, forceable) -- 515
				if not isActive() then -- 515
					return -- 516
				end -- 516
				preparing = false -- 517
				synchronizing = false -- 518
				if success and ready then -- 518
					____local = getLocalEntries(ready.workDir) -- 520
					discover = getDiscoverEntries() -- 521
					local sameEntry = __TS__ArrayFindIndex( -- 522
						____local, -- 522
						function(____, entry) return entry.fileName == item.fileName end -- 522
					) -- 522
					local sameResource = __TS__ArrayFindIndex( -- 523
						____local, -- 523
						function(____, entry) -- 523
							local ____opt_18 = entry.resource -- 523
							local ____temp_22 = ____opt_18 and ____opt_18.id -- 523
							local ____opt_20 = item.resource -- 523
							return ____temp_22 == (____opt_20 and ____opt_20.id) -- 523
						end -- 523
					) -- 523
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 524
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 525
				else -- 525
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 527
					if not force and forceable and not prepareCanceled then -- 527
						syncFailure = prepareStatus -- 529
						syncConfirmation = item -- 530
					end -- 530
				end -- 530
				render() -- 533
			end, -- 515
			function() return prepareCanceled or not isActive() end -- 534
		) -- 534
	end -- 497
	local function commit(action) -- 537
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 537
			return -- 538
		end -- 538
		if action == "play" or action == "remix" then -- 538
			local card = cardRef.current -- 540
			if card then -- 540
				card.position = Vec2.zero -- 541
			end -- 541
		end -- 541
		repeat -- 541
			local ____switch109 = action -- 541
			local ____cond109 = ____switch109 == "previous" or ____switch109 == "next" -- 541
			if ____cond109 then -- 541
				do -- 541
					returnEntry = nil -- 546
					local target = nextFeedIndex( -- 547
						index + (action == "next" and 1 or -1), -- 547
						#entries(), -- 547
						tab -- 547
					) -- 547
					if target == index then -- 547
						local card = cardRef.current -- 549
						if card then -- 549
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 550
						end -- 550
						return -- 551
					end -- 551
					transitionRevision = transitionRevision + 1 -- 553
					local revision = transitionRevision -- 553
					local duration = App.reducedMotion and 0 or 0.32 -- 554
					local function finish() -- 555
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 555
							return -- 556
						end -- 556
						index = target -- 557
						transitioning = false -- 558
						App:vibrate(0.012) -- 559
						render() -- 560
					end -- 555
					local card = cardRef.current -- 562
					if duration > 0 and card then -- 562
						transitioning = "browse" -- 564
						card:perform(Move( -- 565
							duration, -- 565
							card.position, -- 565
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 565
							Ease.OutCubic -- 565
						)) -- 565
						thread(function() -- 566
							sleep(duration) -- 567
							finish() -- 568
						end) -- 566
					else -- 566
						finish() -- 570
					end -- 570
					return -- 571
				end -- 571
			end -- 571
			____cond109 = ____cond109 or ____switch109 == "play" -- 571
			if ____cond109 then -- 571
				do -- 571
					local item = current() -- 574
					local cartridge = launchRef.current -- 575
					local slot = slotRef.current -- 576
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 576
						activate("play", item) -- 578
						return -- 579
					end -- 579
					transitioning = "play" -- 581
					transitionRevision = transitionRevision + 1 -- 582
					local revision = transitionRevision -- 582
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 583
						local node = ref.current -- 584
						if node then -- 584
							node:perform(Opacity(0.16, node.opacity, 0)) -- 585
						end -- 585
					end -- 585
					local slotX = App.safeArea.left - 30 -- 587
					local mouthX = slotX + 143.5 -- 588
					local fit = math.min(1, 216 / cartridge.height) -- 589
					local halfWidth = cartridge.width * fit / 2 -- 590
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 591
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 592
					if slot then -- 592
						slot:stopAllActions() -- 594
						slot:perform(Spawn( -- 595
							Opacity(0.22, slot.opacity, 1), -- 595
							Move( -- 595
								0.22, -- 595
								slot.position, -- 595
								Vec2(slotX, cartridge.y - 140), -- 595
								Ease.OutCubic -- 595
							) -- 595
						)) -- 595
					end -- 595
					if mouthMask.current then -- 595
						mouthMask.current:perform(Move( -- 598
							0.22, -- 598
							mouthMask.current.position, -- 598
							Vec2(mouthX, 0), -- 598
							Ease.OutCubic -- 598
						)) -- 598
					end -- 598
					cartridge:stopAllActions() -- 600
					cartridge:perform(Sequence( -- 601
						Spawn( -- 602
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 603
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 604
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 605
						), -- 605
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 607
					)) -- 607
					thread(function() -- 609
						sleep(0.74) -- 610
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 610
							return -- 611
						end -- 611
						transitioning = false -- 612
						activate("play", item) -- 613
					end) -- 609
					return -- 615
				end -- 615
			end -- 615
			____cond109 = ____cond109 or ____switch109 == "remix" -- 615
			if ____cond109 then -- 615
				activate( -- 618
					"remix", -- 618
					current() -- 618
				) -- 618
				return -- 619
			end -- 619
			do -- 619
				return -- 621
			end -- 621
		until true -- 621
	end -- 537
	local function openAgentConfig() -- 625
		settingsOpen = false -- 626
		render() -- 627
		startMobileLLMManager({ -- 628
			coveredNode = host, -- 629
			selectedId = getMobileLLMSelection(), -- 630
			onSelected = function() -- 631
			end, -- 631
			onClose = function() -- 632
				if isActive() then -- 632
					render() -- 633
				end -- 633
			end -- 632
		}) -- 632
	end -- 625
	local function switchMode() -- 637
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 637
			return -- 638
		end -- 638
		leaving = true -- 639
		options.onSwitchMode() -- 640
	end -- 637
	host:slot("SwitchUIMode", switchMode) -- 642
	render = function(forResize) -- 643
		if forResize == nil then -- 643
			forResize = false -- 643
		end -- 643
		if not isActive() then -- 643
			return -- 644
		end -- 644
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 644
			transitionRevision = transitionRevision + 1 -- 647
			transitioning = false -- 648
		end -- 648
		catalogStatusView = nil -- 650
		cardRef = reference() -- 651
		mouthMask = reference() -- 652
		launchRef = reference() -- 653
		cableRef = reference() -- 654
		slotRef = reference() -- 655
		infoRef = reference() -- 656
		indexRef = reference() -- 657
		local safeContentWidth = App.safeArea.width - 40 -- 659
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 660
			300, -- 660
			math.floor(safeContentWidth * 0.42) -- 660
		) -- 660
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 661
		local ____createOpen_29 = createOpen -- 662
		if ____createOpen_29 then -- 662
			local ____opt_27 = createInputRef.current -- 662
			____createOpen_29 = (____opt_27 and ____opt_27.width) == expectedInputWidth -- 662
		end -- 662
		local keptInput = ____createOpen_29 and createInputRef.current or nil -- 662
		local restoreFocus = createInput.isFocused() -- 663
		if keptInput ~= nil then -- 663
			keptInput:removeFromParent(false) -- 664
		end -- 664
		if not keptInput then -- 664
			createInput.unmount() -- 666
			createInputRef = reference() -- 667
		end -- 667
		local createPanelRef = reference() -- 669
		host:removeAllChildren() -- 670
		host.scaleX = App.devicePixelRatio -- 671
		host.scaleY = App.devicePixelRatio -- 672
		local ____App_visualSize_32 = App.visualSize -- 673
		local width = ____App_visualSize_32.width -- 673
		local height = ____App_visualSize_32.height -- 673
		local safe = App.safeArea -- 674
		local left = safe.left -- 675
		local bottom = safe.bottom -- 676
		local usableWidth = safe.width -- 677
		local usableHeight = safe.height -- 678
		local wide = usableWidth >= 760 -- 679
		local compact = not wide and usableHeight < 700 -- 680
		local shortLandscape = wide and usableHeight < 500 -- 681
		local data = entries() -- 683
		index = normalizeFeedIndex(index, #data) -- 684
		local item = current() -- 685
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 686
		rememberCurrent() -- 689
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 690
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 691
		local infoHeight = 132 -- 692
		local bottomSpace = horizontal and 28 or math.max( -- 693
			48, -- 693
			math.min(80, usableHeight * 0.09) -- 693
		) -- 693
		local actionsY = bottom + bottomSpace -- 694
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 695
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 696
		local descriptionY = infoTop - 24 -- 697
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 698
		local coverScale = math.max( -- 699
			0.4, -- 700
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 701
		) -- 701
		local coverWidth = 236 * coverScale -- 703
		local coverHeight = 308 * coverScale -- 704
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 705
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 706
		local restCoverY = coverY + coverHeight / 2 -- 707
		local gestureHintY = bottom + 18 -- 708
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 710
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 711
		local actionHeight = 44 -- 712
		local actionFontSize = math.floor(15 * mobileFontScale) -- 713
		local actionGap = 6 -- 714
		local actionWidth = math.min( -- 715
			106, -- 715
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 715
		) -- 715
		local pages = visibleFeedPages(index, #data, tab) -- 716
		local headerRenderOrder = 1000 -- 717
		local ____array_37 = __TS__SparseArrayNew( -- 717
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 719
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 720
		) -- 720
		__TS__SparseArrayPush( -- 720
			____array_37, -- 720
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 721
			{ -- 722
				tag = "mobile-feed-import", -- 722
				icon = "plus", -- 722
				text = zh and "导入作品包" or "Import package", -- 722
				run = function() return openPackage("add", nil, true) end -- 722
			}, -- 722
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 723
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 724
		) -- 724
		local settingsActions = {__TS__SparseArraySpread(____array_37)} -- 718
		local settingsHeight = 12 + #settingsActions * 48 -- 726
		local function feedInputBlocked() -- 729
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 729
		end -- 729
		local ____toNode_101 = toNode -- 732
		local ____React_createElement_100 = React.createElement -- 732
		local ____array_99 = __TS__SparseArrayNew( -- 732
			"node", -- 732
			{ -- 732
				tag = "mobile-feed-scene", -- 732
				x = -width / 2, -- 732
				y = -height / 2, -- 732
				width = width, -- 732
				height = height, -- 732
				anchorX = 0, -- 732
				anchorY = 0, -- 732
				touchEnabled = true, -- 732
				onTapBegan = function() -- 732
					if feedInputBlocked() then -- 732
						return -- 743
					end -- 743
					cancelGuide() -- 744
					drag = Vec2.zero -- 745
					dragAxis = "none" -- 746
					dragSampleTime = App.runningTime -- 747
					dragVelocityX = 0 -- 748
					local ____opt_38 = cardRef.current -- 748
					if ____opt_38 ~= nil then -- 748
						____opt_38:stopAllActions() -- 749
					end -- 749
					local ____opt_40 = launchRef.current -- 749
					if ____opt_40 ~= nil then -- 749
						____opt_40:stopAllActions() -- 750
					end -- 750
					local ____opt_42 = slotRef.current -- 750
					if ____opt_42 ~= nil then -- 750
						____opt_42:stopAllActions() -- 751
					end -- 751
					local ____opt_44 = cableRef.current -- 751
					if ____opt_44 ~= nil then -- 751
						____opt_44:stopAllActions() -- 752
					end -- 752
					local ____opt_46 = launchRef.current -- 752
					dragStartX = (____opt_46 and ____opt_46.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 753
					local ____opt_48 = cardRef.current -- 753
					dragStartY = ____opt_48 and ____opt_48.y or 0 -- 754
					if indexRef.current then -- 754
						indexRef.current.opacity = 1 -- 755
					end -- 755
				end, -- 742
				onTapMoved = function(touch) -- 742
					if feedInputBlocked() then -- 742
						return -- 758
					end -- 758
					drag = drag:add(touch.delta) -- 759
					local elapsed = App.runningTime - dragSampleTime -- 760
					if elapsed > 0 then -- 760
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 761
					end -- 761
					dragSampleTime = App.runningTime -- 762
					if dragAxis == "none" and math.max( -- 762
						math.abs(drag.x), -- 763
						math.abs(drag.y) -- 763
					) >= 12 then -- 763
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 764
						if dragAxis == "horizontal" and infoRef.current then -- 764
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 765
						end -- 765
					end -- 765
					if not preparing and not transitioning and cardRef.current then -- 765
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 768
						if dragAxis == "horizontal" and slotRef.current then -- 768
							local distance = drag.x + dragStartX / 0.3 -- 770
							local progress = math.max( -- 771
								0, -- 771
								math.min(1, -distance / 115) -- 771
							) -- 771
							slotRef.current.opacity = math.min(1, progress * 2) -- 772
							slotRef.current.x = left - 220 + progress * 190 -- 773
							if launchRef.current then -- 773
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 775
									distance * 0.3, -- 775
									42, -- 775
									math.max(0, width - 70 - coverX - coverWidth) -- 775
								)) -- 775
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 776
								local ____launchRef_current_51 = launchRef.current -- 777
								local ____temp_50 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 777
								launchRef.current.scaleY = ____temp_50 -- 777
								____launchRef_current_51.scaleX = ____temp_50 -- 777
								slotRef.current.y = launchRef.current.y - 140 -- 778
								local cable = cableRef.current -- 779
								if cable then -- 779
									local reach = math.max( -- 781
										0, -- 781
										math.min(1, distance / 115) -- 781
									) -- 781
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 782
									cable.opacity = reach -- 783
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 784
								end -- 784
							end -- 784
						end -- 784
						cardRef.current.position = offset -- 788
					end -- 788
				end, -- 757
				onTapEnded = function() -- 757
					if feedInputBlocked() then -- 757
						return -- 792
					end -- 792
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 793
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 793
						lastTapTime = -1 -- 795
						commit("remix") -- 796
						return -- 797
					end -- 797
					lastTapTime = isTap and App.runningTime or -1 -- 799
					local action = resolveFeedGesture( -- 800
						dragAxis == "horizontal" and drag.x or 0, -- 801
						dragAxis == "vertical" and drag.y or 0, -- 802
						usableWidth, -- 803
						usableHeight, -- 804
						false, -- 805
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 806
					) -- 806
					drag = Vec2.zero -- 808
					dragAxis = "none" -- 809
					if indexRef.current then -- 809
						indexRef.current.opacity = 1 -- 810
					end -- 810
					if action == "remix" then -- 810
						local cable = cableRef.current -- 812
						local card = launchRef.current -- 812
						local item = current() -- 812
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 812
							transitioning = "remix" -- 814
							transitionRevision = transitionRevision + 1 -- 815
							local revision = transitionRevision -- 815
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 816
							cable:perform(Spawn( -- 817
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 817
								Opacity(0.12, cable.opacity, 1) -- 817
							)) -- 817
							thread(function() -- 818
								sleep(0.24) -- 819
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 819
									return -- 820
								end -- 820
								App:vibrate(0.012) -- 821
								sleep(0.12) -- 822
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 822
									return -- 823
								end -- 823
								transitioning = false -- 824
								render() -- 825
								activate("remix", item) -- 826
							end) -- 818
							return -- 828
						end -- 828
					end -- 828
					if action ~= "play" then -- 828
						local duration = App.reducedMotion and 0 or 0.23 -- 832
						local slot = slotRef.current -- 833
						local launch = launchRef.current -- 834
						local info = infoRef.current -- 835
						local cable = cableRef.current -- 836
						if cable then -- 836
							cable:perform(Spawn( -- 837
								Opacity(duration, cable.opacity, 0), -- 837
								Move( -- 837
									duration, -- 837
									cable.position, -- 837
									Vec2(width + 8, cable.y), -- 837
									Ease.OutCubic -- 837
								) -- 837
							)) -- 837
						end -- 837
						if slot then -- 837
							slot:perform(Spawn( -- 839
								Opacity(duration, slot.opacity, 0), -- 840
								Move( -- 840
									duration, -- 840
									slot.position, -- 840
									Vec2(left - 220, slot.y), -- 840
									Ease.OutCubic -- 840
								) -- 840
							)) -- 840
						end -- 840
						if launch then -- 840
							launch:perform(Spawn( -- 843
								Move( -- 845
									duration, -- 845
									launch.position, -- 845
									Vec2(coverX + coverWidth / 2, restCoverY), -- 845
									Ease.OutCubic -- 845
								), -- 845
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 846
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 847
							)) -- 847
						end -- 847
						if info then -- 847
							info:perform(Opacity(duration, info.opacity, 1)) -- 850
						end -- 850
					end -- 850
					if action == "none" and cardRef.current then -- 850
						local card = cardRef.current -- 853
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 854
					end -- 854
					commit(action) -- 856
				end, -- 791
				onMouseWheel = function(delta) -- 791
					if feedInputBlocked() then -- 791
						return -- 859
					end -- 859
					cancelGuide() -- 860
					commit(delta.y > 0 and "previous" or "next") -- 861
				end -- 858
			}, -- 858
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 858
			React.createElement( -- 858
				"node", -- 858
				{ -- 858
					order = 1, -- 858
					tag = "mobile-feed-slot", -- 858
					ref = slotRef, -- 858
					x = left - 220, -- 858
					y = coverY + (coverHeight - 280) / 2, -- 858
					opacity = 0 -- 858
				}, -- 858
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 858
			), -- 858
			React.createElement( -- 858
				"node", -- 858
				{ -- 858
					tag = "mobile-feed-remix-cable", -- 858
					ref = cableRef, -- 858
					x = width + 8, -- 858
					y = coverY + coverHeight / 2, -- 858
					opacity = 0, -- 858
					order = 3 -- 858
				}, -- 858
				React.createElement(RoundedSurface, { -- 858
					x = 0, -- 858
					y = -32, -- 858
					width = 16, -- 858
					height = 64, -- 858
					radius = 3, -- 858
					fillColor = 4280695863, -- 858
					borderWidth = goTheme.borderWidth, -- 858
					borderColor = 4285895812 -- 858
				}), -- 858
				React.createElement( -- 858
					"draw-node", -- 858
					{onMount = function(board) -- 858
						do -- 858
							local pin = 0 -- 871
							while pin < 8 do -- 871
								local lane = pin - 3.5 -- 872
								local y = lane * 7 -- 873
								local endY = lane * 14 -- 874
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 875
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 876
								board:drawPolyline( -- 877
									{ -- 877
										Vec2(10, y), -- 877
										Vec2(bend, y), -- 877
										Vec2( -- 877
											bend + math.abs(endY - y), -- 877
											endY -- 877
										), -- 877
										Vec2(width + 8, endY) -- 877
									}, -- 877
									1.15, -- 877
									copper, -- 877
									false -- 877
								) -- 877
								board:drawSegment( -- 878
									Vec2(-2, y), -- 878
									Vec2(8, y), -- 878
									1.9, -- 878
									Color(goTheme.brand) -- 878
								) -- 878
								local via = Vec2( -- 879
									bend + math.abs(endY - y), -- 879
									endY -- 879
								) -- 879
								board:drawDot(via, 2.6, copper) -- 880
								board:drawDot( -- 881
									via, -- 881
									1.1, -- 881
									Color(goTheme.panel) -- 881
								) -- 881
								pin = pin + 1 -- 871
							end -- 871
						end -- 871
					end} -- 870
				) -- 870
			) -- 870
		) -- 870
		local ____React_createElement_97 = React.createElement -- 870
		local ____array_96 = __TS__SparseArrayNew( -- 870
			"node", -- 870
			{visible = not projectIndexOpen, order = 2}, -- 870
			React.createElement( -- 870
				"node", -- 870
				{ -- 870
					order = 100, -- 870
					width = width, -- 870
					height = height, -- 870
					anchorX = 0, -- 870
					anchorY = 0, -- 870
					touchEnabled = true, -- 870
					swallowTouches = false, -- 870
					onTapFilter = function(touch) -- 870
						touch.enabled = false -- 895
						cancelGuide() -- 896
					end -- 894
				} -- 894
			) -- 894
		) -- 894
		local ____createOpen_70 -- 899
		if createOpen then -- 899
			____createOpen_70 = nil -- 899
		else -- 899
			local ____temp_69 -- 899
			if item ~= nil then -- 899
				local ____React_createElement_68 = React.createElement -- 899
				local ____temp_67 = { -- 899
					width = width, -- 899
					height = height, -- 899
					anchorX = 0, -- 899
					anchorY = 0, -- 899
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 899
				} -- 899
				local ____React_createElement_66 = React.createElement -- 899
				local ____temp_64 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 899
				local ____TS__ArrayMap_result_65 = __TS__ArrayMap( -- 908
					pages, -- 908
					function(____, page) -- 908
						local entry = data[page.index + 1] -- 909
						local activePage = page.offset == 0 -- 910
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 911
						local authorRef = reference() -- 912
						local ____React_createElement_62 = React.createElement -- 912
						local ____temp_60 = {y = -page.offset * usableHeight} -- 912
						local ____React_createElement_result_61 = React.createElement( -- 912
							"clip-node", -- 912
							{stencil = React.createElement( -- 912
								"node", -- 912
								{ref = activePage and mouthMask or nil}, -- 912
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 912
							)}, -- 912
							React.createElement( -- 912
								"node", -- 912
								{ -- 912
									tag = activePage and "mobile-feed-cartridge" or nil, -- 912
									ref = activePage and launchRef or nil, -- 912
									x = coverX + coverWidth / 2, -- 912
									y = coverY + coverHeight / 2, -- 912
									width = coverWidth, -- 912
									height = coverHeight, -- 912
									anchorX = 0.5, -- 912
									anchorY = 0.5 -- 912
								}, -- 912
								React.createElement(Cartridge, { -- 912
									entry = entry, -- 912
									x = 0, -- 912
									y = 0, -- 912
									width = coverWidth, -- 912
									height = coverHeight -- 912
								}) -- 912
							) -- 912
						) -- 912
						local ____temp_52 -- 929
						if #data > 0 then -- 929
							____temp_52 = React.createElement( -- 929
								"node", -- 929
								{ -- 929
									tag = activePage and "mobile-feed-index" or nil, -- 929
									ref = activePage and indexRef or nil, -- 929
									x = coverX + coverWidth / 2 - 40, -- 929
									y = horizontal and coverY - 26 or infoTop + 28, -- 929
									width = 80, -- 929
									height = 24, -- 929
									anchorX = 0, -- 929
									anchorY = 0, -- 929
									touchEnabled = activePage, -- 929
									swallowTouches = true, -- 929
									onMount = pressFeedback, -- 929
									onTapped = openProjectIndex -- 929
								}, -- 929
								React.createElement( -- 929
									"label", -- 929
									{ -- 929
										x = 40, -- 929
										y = 12, -- 929
										fontName = fontName, -- 929
										fontSize = 10, -- 929
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 929
										color3 = goTheme.muted -- 929
									} -- 929
								) -- 929
							) -- 929
						else -- 929
							____temp_52 = nil -- 953
						end -- 953
						local ____React_createElement_59 = React.createElement -- 953
						local ____array_58 = __TS__SparseArrayNew( -- 953
							"node", -- 953
							{ref = activePage and infoRef or nil}, -- 953
							React.createElement( -- 953
								"label", -- 953
								{ -- 953
									tag = activePage and "mobile-feed-current-title" or nil, -- 953
									x = infoX, -- 953
									y = infoTop, -- 953
									anchorX = 0, -- 953
									fontName = goTheme.headingFont, -- 953
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 953
									text = conciseDescription( -- 953
										displayTitle, -- 962
										math.floor(infoWidth / 24) -- 962
									), -- 962
									textWidth = -1, -- 962
									color3 = goTheme.text, -- 962
									alignment = "Left" -- 962
								} -- 962
							), -- 962
							React.createElement( -- 962
								Description, -- 967
								{ -- 967
									text = entry.description or "", -- 967
									x = infoX, -- 967
									y = descriptionY, -- 967
									width = infoWidth, -- 967
									active = activePage, -- 967
									onExpand = function(expanded, extraHeight) -- 967
										if not activePage then -- 967
											return -- 974
										end -- 974
										local offset = expanded and extraHeight or 0 -- 975
										local duration = App.reducedMotion and 0 or 0.26 -- 976
										local info = infoRef.current -- 977
										local author = authorRef.current -- 978
										local count = indexRef.current -- 979
										local cart = launchRef.current -- 980
										if info then -- 980
											info:perform(Move( -- 981
												duration, -- 981
												info.position, -- 981
												Vec2(0, offset), -- 981
												Ease.OutCubic -- 981
											)) -- 981
										end -- 981
										if author then -- 981
											author:perform(Move( -- 983
												duration, -- 985
												author.position, -- 986
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 987
												Ease.OutCubic -- 988
											)) -- 988
										end -- 988
										if not horizontal then -- 988
											restCoverY = coverY + coverHeight / 2 + offset -- 992
											if cart then -- 992
												cart:perform(Move( -- 993
													duration, -- 993
													cart.position, -- 993
													Vec2(cart.x, restCoverY), -- 993
													Ease.OutCubic -- 993
												)) -- 993
											end -- 993
											if count then -- 993
												count:perform(Move( -- 994
													duration, -- 994
													count.position, -- 994
													Vec2(count.x, infoTop + 28 + offset), -- 994
													Ease.OutCubic -- 994
												)) -- 994
											end -- 994
										end -- 994
									end -- 973
								} -- 973
							) -- 973
						) -- 973
						local ____React_createElement_57 = React.createElement -- 973
						local ____temp_56 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 973
						local ____temp_53 -- 999
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 999
							____temp_53 = React.createElement( -- 999
								"node", -- 999
								nil, -- 999
								React.createElement( -- 999
									"draw-node", -- 999
									{x = 13, y = 22}, -- 999
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 999
								), -- 999
								React.createElement("label", { -- 999
									x = 13, -- 999
									y = 22, -- 999
									fontName = fontName, -- 999
									fontSize = 13, -- 999
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 999
									color3 = 16777215 -- 999
								}), -- 999
								React.createElement( -- 999
									"label", -- 999
									{ -- 999
										x = 36, -- 999
										y = 22, -- 999
										anchorX = 0, -- 999
										fontName = fontName, -- 999
										fontSize = 14, -- 999
										text = conciseDescription( -- 999
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1007
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1007
										), -- 1007
										color3 = goTheme.text, -- 1007
										alignment = "Left" -- 1007
									} -- 1007
								) -- 1007
							) -- 1007
						else -- 1007
							____temp_53 = nil -- 1010
						end -- 1010
						local ____temp_54 -- 1011
						if activePage and canManage then -- 1011
							____temp_54 = React.createElement(MobileButton, { -- 1011
								tag = "mobile-feed-manage", -- 1011
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1011
								y = 0, -- 1011
								width = actionWidth, -- 1011
								height = actionHeight, -- 1011
								fontSize = actionFontSize, -- 1011
								text = zh and "管理" or "Manage", -- 1011
								disabled = preparing or transitioning ~= false, -- 1011
								onTapped = openManagement -- 1011
							}) -- 1011
						else -- 1011
							____temp_54 = nil -- 1015
						end -- 1015
						local ____temp_55 -- 1016
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1016
							____temp_55 = React.createElement( -- 1016
								MobileButton, -- 1017
								{ -- 1017
									tag = activePage and "mobile-feed-remix" or nil, -- 1017
									x = infoWidth - 2 * actionWidth - actionGap, -- 1017
									y = 0, -- 1017
									width = actionWidth, -- 1017
									height = actionHeight, -- 1017
									fontSize = actionFontSize, -- 1017
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1017
									disabled = not activePage or preparing or transitioning ~= false, -- 1017
									onTapped = function() return commit("remix") end -- 1017
								} -- 1017
							) -- 1017
						else -- 1017
							____temp_55 = nil -- 1028
						end -- 1028
						__TS__SparseArrayPush( -- 1028
							____array_58, -- 1028
							____React_createElement_57( -- 1028
								"node", -- 1028
								____temp_56, -- 1028
								____temp_53, -- 1028
								____temp_54, -- 1028
								____temp_55, -- 1028
								React.createElement( -- 1028
									MobileButton, -- 1029
									{ -- 1029
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1029
										x = infoWidth - actionWidth, -- 1029
										y = 0, -- 1029
										width = actionWidth, -- 1029
										height = actionHeight, -- 1029
										fontSize = actionFontSize, -- 1029
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1029
										primary = true, -- 1029
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1029
										onTapped = function() return commit("play") end -- 1029
									} -- 1029
								) -- 1029
							) -- 1029
						) -- 1029
						return ____React_createElement_62( -- 913
							"node", -- 913
							____temp_60, -- 913
							____React_createElement_result_61, -- 913
							____temp_52, -- 913
							____React_createElement_59(__TS__SparseArraySpread(____array_58)) -- 913
						) -- 913
					end -- 908
				) -- 908
				local ____temp_63 -- 1048
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1048
					____temp_63 = React.createElement("label", { -- 1048
						x = infoX, -- 1048
						y = gestureHintY, -- 1048
						anchorX = 0, -- 1048
						fontName = fontName, -- 1048
						fontSize = 11, -- 1048
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "↑↓ 浏览 · ←→ 选择 · A 确认 · Start 列表" or "↑↓ Browse · ←→ Select · A Confirm · Start List")), -- 1048
						textWidth = infoWidth, -- 1048
						alignment = "Left", -- 1048
						color3 = goTheme.muted -- 1048
					}) -- 1048
				else -- 1048
					____temp_63 = nil -- 1067
				end -- 1067
				____temp_69 = ____React_createElement_68( -- 899
					"clip-node", -- 899
					____temp_67, -- 899
					____React_createElement_66("node", ____temp_64, ____TS__ArrayMap_result_65, ____temp_63) -- 899
				) -- 899
			else -- 899
				____temp_69 = React.createElement( -- 1070
					"node", -- 1070
					nil, -- 1070
					React.createElement("label", { -- 1070
						x = left + usableWidth / 2, -- 1070
						y = bottom + usableHeight / 2 + 20, -- 1070
						fontName = fontName, -- 1070
						fontSize = 22, -- 1070
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1070
						color3 = goTheme.text -- 1070
					}), -- 1070
					React.createElement("label", { -- 1070
						x = left + usableWidth / 2, -- 1070
						y = bottom + usableHeight / 2 - 28, -- 1070
						fontName = fontName, -- 1070
						fontSize = 14, -- 1070
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1070
						textWidth = usableWidth - 48, -- 1070
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1070
					}) -- 1070
				) -- 1070
			end -- 1070
			____createOpen_70 = ____temp_69 -- 899
		end -- 899
		__TS__SparseArrayPush(____array_96, ____createOpen_70) -- 899
		local ____temp_71 -- 1091
		if not createOpen and item == nil and tab == "local" then -- 1091
			____temp_71 = React.createElement( -- 1091
				"node", -- 1091
				nil, -- 1091
				React.createElement(MobileButton, { -- 1091
					tag = "mobile-empty-new", -- 1091
					x = left + 20, -- 1091
					y = bottom + 24, -- 1091
					width = (usableWidth - 52) / 2, -- 1091
					text = zh and "新建作品" or "New game", -- 1091
					onTapped = openCreate -- 1091
				}), -- 1091
				React.createElement( -- 1091
					MobileButton, -- 1101
					{ -- 1101
						tag = "mobile-empty-import", -- 1101
						x = left + 32 + (usableWidth - 52) / 2, -- 1101
						y = bottom + 24, -- 1101
						width = (usableWidth - 52) / 2, -- 1101
						text = zh and "导入作品包" or "Import package", -- 1101
						fontSize = 15, -- 1101
						primary = true, -- 1101
						onTapped = function() return openPackage("add", nil, true) end -- 1101
					} -- 1101
				) -- 1101
			) -- 1101
		else -- 1101
			____temp_71 = nil -- 1112
		end -- 1112
		__TS__SparseArrayPush(____array_96, ____temp_71) -- 1112
		local ____temp_72 -- 1113
		if item == nil and tab == "discover" and syncDiscover then -- 1113
			____temp_72 = React.createElement( -- 1113
				MobileButton, -- 1114
				{ -- 1114
					tag = "mobile-feed-empty-index", -- 1114
					x = left + (usableWidth - 160) / 2, -- 1114
					y = bottom + 24, -- 1114
					width = 160, -- 1114
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1114
					onTapped = function() -- 1114
						if discoverError ~= "" then -- 1114
							refreshDiscover(true) -- 1120
						else -- 1120
							openProjectIndex() -- 1120
						end -- 1120
					end -- 1120
				} -- 1120
			) -- 1120
		else -- 1120
			____temp_72 = nil -- 1122
		end -- 1122
		__TS__SparseArrayPush(____array_96, ____temp_72) -- 1122
		local ____React_createElement_77 = React.createElement -- 1122
		local ____array_76 = __TS__SparseArrayNew( -- 1122
			"node", -- 1122
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1122
			React.createElement(RoundedSurface, { -- 1122
				x = 0, -- 1122
				y = bottom + usableHeight - 76, -- 1122
				width = width, -- 1122
				height = height - bottom - usableHeight + 76, -- 1122
				radius = 0, -- 1122
				fillColor = goTheme.backgroundTop -- 1122
			}) -- 1122
		) -- 1122
		local ____settingsOpen_73 -- 1132
		if settingsOpen then -- 1132
			____settingsOpen_73 = React.createElement("node", { -- 1132
				width = width, -- 1132
				height = height, -- 1132
				anchorX = 0, -- 1132
				anchorY = 0, -- 1132
				touchEnabled = true, -- 1132
				swallowTouches = true, -- 1132
				onTapped = closeSettings -- 1132
			}) -- 1132
		else -- 1132
			____settingsOpen_73 = nil -- 1142
		end -- 1142
		__TS__SparseArrayPush( -- 1142
			____array_76, -- 1142
			____settingsOpen_73, -- 1142
			React.createElement( -- 1142
				"node", -- 1142
				{ -- 1142
					tag = "mobile-feed-scene-toggle", -- 1142
					x = left + 20, -- 1142
					y = bottom + usableHeight - 58, -- 1142
					width = 140, -- 1142
					height = 40, -- 1142
					anchorX = 0, -- 1142
					anchorY = 0, -- 1142
					touchEnabled = not preparing and not transitioning, -- 1142
					swallowTouches = true, -- 1142
					onMount = pressFeedback, -- 1142
					onTapped = function() -- 1142
						____local = getLocalEntries() -- 1155
						setTab(tab == "local" and "discover" or "local") -- 1156
					end -- 1154
				}, -- 1154
				React.createElement( -- 1154
					"node", -- 1154
					{ref = swapRef, x = 8, y = 20}, -- 1154
					React.createElement(GoIcon, { -- 1154
						name = "swap", -- 1154
						x = -8, -- 1154
						y = -8, -- 1154
						size = 16, -- 1154
						color = goTheme.brand -- 1154
					}) -- 1154
				), -- 1154
				React.createElement("label", { -- 1154
					x = 27, -- 1154
					y = 20, -- 1154
					anchorX = 0, -- 1154
					fontName = goTheme.headingFont, -- 1154
					fontSize = 17, -- 1154
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1154
					color3 = goTheme.text, -- 1154
					alignment = "Left" -- 1154
				}), -- 1154
				React.createElement("label", { -- 1154
					x = zh and 76 or 104, -- 1154
					y = 20, -- 1154
					anchorX = 0, -- 1154
					fontName = fontName, -- 1154
					fontSize = 11, -- 1154
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1154
					color3 = goTheme.muted, -- 1154
					alignment = "Left" -- 1154
				}) -- 1154
			) -- 1154
		) -- 1154
		local ____options_createProject_74 -- 1183
		if options.createProject then -- 1183
			____options_createProject_74 = React.createElement(MobileNewButton, { -- 1183
				tag = "mobile-feed-create", -- 1183
				x = left + usableWidth - 140, -- 1183
				y = bottom + usableHeight - 54, -- 1183
				text = zh and "制造" or "Create", -- 1183
				onTapped = openCreate -- 1183
			}) -- 1183
		else -- 1183
			____options_createProject_74 = nil -- 1191
		end -- 1191
		__TS__SparseArrayPush( -- 1191
			____array_76, -- 1191
			____options_createProject_74, -- 1191
			React.createElement( -- 1191
				"node", -- 1191
				{ -- 1191
					onMount = pressFeedback, -- 1191
					tag = "mobile-feed-settings", -- 1191
					x = left + usableWidth - 52, -- 1191
					y = bottom + usableHeight - 56, -- 1191
					width = 36, -- 1191
					height = 36, -- 1191
					anchorX = 0, -- 1191
					anchorY = 0, -- 1191
					touchEnabled = not preparing and not transitioning, -- 1191
					swallowTouches = true, -- 1191
					onTapped = function() -- 1191
						cancelGuide() -- 1204
						if settingsOpen then -- 1204
							closeSettings() -- 1205
						else -- 1205
							settingsOpen = true -- 1207
							render() -- 1208
						end -- 1208
					end -- 1203
				}, -- 1203
				React.createElement( -- 1203
					"node", -- 1203
					{ -- 1203
						ref = gearRef, -- 1203
						x = 18, -- 1203
						y = 18, -- 1203
						onMount = function(node) -- 1203
							if settingsOpen and not App.reducedMotion then -- 1203
								node:perform(Angle(0.36, 0, 65, Ease.OutCubic)) -- 1217
							end -- 1217
						end -- 1216
					}, -- 1216
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1216
				) -- 1216
			) -- 1216
		) -- 1216
		local ____settingsOpen_75 -- 1223
		if settingsOpen then -- 1223
			____settingsOpen_75 = React.createElement( -- 1223
				"node", -- 1223
				{ -- 1223
					ref = menuRef, -- 1223
					tag = "mobile-feed-settings-menu", -- 1223
					x = left + usableWidth - 20, -- 1223
					y = bottom + usableHeight - 64, -- 1223
					width = 174, -- 1223
					height = settingsHeight, -- 1223
					anchorX = 1, -- 1223
					anchorY = 1, -- 1223
					onMount = function(node) return node:perform(Spawn( -- 1223
						Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1236
						Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1237
					)) end -- 1237
				}, -- 1237
				React.createElement(RoundedSurface, { -- 1237
					width = 174, -- 1237
					height = settingsHeight, -- 1237
					radius = 12, -- 1237
					fillColor = goTheme.panel, -- 1237
					borderWidth = goTheme.borderWidth, -- 1237
					borderColor = goTheme.border, -- 1237
					shadow = true -- 1237
				}), -- 1237
				__TS__ArrayMap( -- 1251
					settingsActions, -- 1251
					function(____, action, i) return React.createElement( -- 1251
						"node", -- 1251
						{ -- 1251
							tag = action.tag, -- 1251
							x = 6, -- 1251
							y = settingsHeight - 48 * (i + 1), -- 1251
							width = 162, -- 1251
							height = 42, -- 1251
							anchorX = 0, -- 1251
							anchorY = 0, -- 1251
							touchEnabled = true, -- 1251
							swallowTouches = true, -- 1251
							onMount = pressFeedback, -- 1251
							onTapped = function() -- 1251
								settingsOpen = false -- 1256
								render() -- 1257
								action.run() -- 1258
							end -- 1255
						}, -- 1255
						React.createElement(GoIcon, {name = action.icon, x = 10, y = 12, size = 18}), -- 1255
						React.createElement("label", { -- 1255
							x = 38, -- 1255
							y = 21, -- 1255
							anchorX = 0, -- 1255
							fontName = fontName, -- 1255
							fontSize = 13, -- 1255
							text = action.text, -- 1255
							color3 = goTheme.text, -- 1255
							alignment = "Left" -- 1255
						}) -- 1255
					) end -- 1255
				) -- 1255
			) -- 1255
		else -- 1255
			____settingsOpen_75 = nil -- 1266
		end -- 1266
		__TS__SparseArrayPush(____array_76, ____settingsOpen_75) -- 1266
		__TS__SparseArrayPush( -- 1266
			____array_96, -- 1266
			____React_createElement_77(__TS__SparseArraySpread(____array_76)) -- 1266
		) -- 1266
		local ____temp_79 -- 1269
		if managementOpen and canManage and item then -- 1269
			____temp_79 = (function() -- 1269
				local menuWidth = math.min(208, infoWidth) -- 1270
				local ____array_78 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1270
					tag = "mobile-feed-share", -- 1272
					text = zh and "分享作品" or "Share game", -- 1272
					action = function() -- 1272
						closeManagement() -- 1272
						openPackage("share") -- 1272
					end -- 1272
				}}) or ({}))) -- 1272
				__TS__SparseArrayPush( -- 1272
					____array_78, -- 1272
					table.unpack(canSync and ({{ -- 1273
						tag = "mobile-feed-sync", -- 1273
						text = zh and "同步上游" or "Sync upstream", -- 1273
						action = function() -- 1273
							managementOpen = false -- 1273
							synchronize(item, false) -- 1273
						end -- 1273
					}}) or ({})) -- 1273
				) -- 1273
				local actions = {__TS__SparseArraySpread(____array_78)} -- 1271
				local menuPadding = 12 -- 1275
				local actionGap = 8 -- 1276
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1277
				return React.createElement( -- 1278
					"node", -- 1278
					{ -- 1278
						tag = "mobile-feed-management-menu", -- 1278
						order = 1500, -- 1278
						renderOrder = 1500, -- 1278
						renderGroup = true, -- 1278
						width = width, -- 1278
						height = height, -- 1278
						anchorX = 0, -- 1278
						anchorY = 0, -- 1278
						touchEnabled = true, -- 1278
						swallowTouches = true, -- 1278
						onTapped = closeManagement -- 1278
					}, -- 1278
					React.createElement( -- 1278
						"draw-node", -- 1278
						{x = width / 2, y = height / 2}, -- 1278
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1278
					), -- 1278
					React.createElement( -- 1278
						"node", -- 1278
						{ -- 1278
							x = infoX + infoWidth - menuWidth, -- 1278
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1278
							width = menuWidth, -- 1278
							height = menuHeight, -- 1278
							anchorX = 0, -- 1278
							anchorY = 0, -- 1278
							touchEnabled = true, -- 1278
							swallowTouches = true -- 1278
						}, -- 1278
						React.createElement( -- 1278
							"draw-node", -- 1278
							{renderOrder = 1}, -- 1278
							React.createElement( -- 1278
								"polygon-shape", -- 1278
								{ -- 1278
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1278
									fillColor = colors.panelRaised, -- 1278
									borderWidth = goTheme.borderWidth / 2, -- 1278
									borderColor = colors.border -- 1278
								} -- 1278
							) -- 1278
						), -- 1278
						__TS__ArrayMap( -- 1284
							actions, -- 1284
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1284
								key = action.tag, -- 1284
								tag = action.tag, -- 1284
								x = menuPadding, -- 1284
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1284
								width = menuWidth - menuPadding * 2, -- 1284
								text = action.text, -- 1284
								fontSize = 15, -- 1284
								onTapped = action.action -- 1284
							}) end -- 1284
						) -- 1284
					) -- 1284
				) -- 1284
			end)() -- 1269
		else -- 1269
			____temp_79 = nil -- 1289
		end -- 1289
		__TS__SparseArrayPush(____array_96, ____temp_79) -- 1289
		local ____syncConfirmation_80 -- 1290
		if syncConfirmation then -- 1290
			____syncConfirmation_80 = React.createElement( -- 1290
				"node", -- 1290
				{ -- 1290
					tag = "mobile-feed-sync-confirmation", -- 1290
					order = 2000, -- 1290
					renderOrder = 2000, -- 1290
					renderGroup = true, -- 1290
					width = width, -- 1290
					height = height, -- 1290
					anchorX = 0, -- 1290
					anchorY = 0, -- 1290
					touchEnabled = true, -- 1290
					swallowTouches = true, -- 1290
					onTapped = function() -- 1290
					end -- 1291
				}, -- 1291
				React.createElement( -- 1291
					"draw-node", -- 1291
					nil, -- 1291
					React.createElement("rect-shape", { -- 1291
						centerX = width / 2, -- 1291
						centerY = height / 2, -- 1291
						width = width, -- 1291
						height = height, -- 1291
						fillColor = 3490318859 -- 1291
					}) -- 1291
				), -- 1291
				React.createElement( -- 1291
					"node", -- 1291
					{ -- 1291
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1291
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1291
						width = math.min(440, usableWidth - 24), -- 1291
						height = math.min(310, usableHeight - 24), -- 1291
						anchorX = 0, -- 1291
						anchorY = 0 -- 1291
					}, -- 1291
					React.createElement( -- 1291
						"draw-node", -- 1291
						{renderOrder = 1}, -- 1291
						React.createElement( -- 1291
							"polygon-shape", -- 1291
							{ -- 1291
								verts = roundedRectVerts( -- 1291
									math.min(440, usableWidth - 24), -- 1295
									math.min(310, usableHeight - 24), -- 1295
									24 -- 1295
								), -- 1295
								fillColor = goTheme.panel, -- 1295
								borderWidth = goTheme.borderWidth / 2, -- 1295
								borderColor = goTheme.border -- 1295
							} -- 1295
						) -- 1295
					), -- 1295
					React.createElement( -- 1295
						"label", -- 1295
						{ -- 1295
							x = 20, -- 1295
							y = math.min(310, usableHeight - 24) - 32, -- 1295
							anchorX = 0, -- 1295
							fontName = fontName, -- 1295
							fontSize = 20, -- 1295
							color3 = goTheme.text, -- 1295
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1295
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1295
							alignment = "Left", -- 1295
							renderOrder = 2 -- 1295
						} -- 1295
					), -- 1295
					React.createElement( -- 1295
						"label", -- 1295
						{ -- 1295
							x = 20, -- 1295
							y = math.min(310, usableHeight - 24) - 82, -- 1295
							anchorX = 0, -- 1295
							fontName = fontName, -- 1295
							fontSize = 13, -- 1295
							color3 = goTheme.muted, -- 1295
							text = conciseDescription(syncFailure, 90), -- 1295
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1295
							alignment = "Left", -- 1295
							renderOrder = 2 -- 1295
						} -- 1295
					), -- 1295
					React.createElement( -- 1295
						"label", -- 1295
						{ -- 1295
							x = 20, -- 1295
							y = math.min(310, usableHeight - 24) - 158, -- 1295
							anchorX = 0, -- 1295
							fontName = fontName, -- 1295
							fontSize = 14, -- 1295
							color3 = goTheme.danger, -- 1295
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1295
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1295
							alignment = "Left", -- 1295
							renderOrder = 2 -- 1295
						} -- 1295
					), -- 1295
					React.createElement( -- 1295
						OverlayActionButton, -- 1304
						{ -- 1304
							tag = "mobile-feed-sync-cancel", -- 1304
							x = 20, -- 1304
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1304
							text = zh and "保留本地" or "Keep local", -- 1304
							onTapped = dismissSyncConfirmation -- 1304
						} -- 1304
					), -- 1304
					React.createElement( -- 1304
						OverlayActionButton, -- 1306
						{ -- 1306
							tag = "mobile-feed-sync-force", -- 1306
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1306
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1306
							text = zh and "强制同步" or "Force sync", -- 1306
							danger = true, -- 1306
							onTapped = function() -- 1306
								if syncConfirmation then -- 1306
									synchronize(syncConfirmation, true) -- 1307
								end -- 1307
							end -- 1307
						} -- 1307
					) -- 1307
				) -- 1307
			) -- 1307
		else -- 1307
			____syncConfirmation_80 = nil -- 1309
		end -- 1309
		__TS__SparseArrayPush(____array_96, ____syncConfirmation_80) -- 1309
		local ____preparing_87 -- 1310
		if preparing then -- 1310
			local ____React_createElement_86 = React.createElement -- 1310
			local ____array_85 = __TS__SparseArrayNew( -- 1310
				"node", -- 1310
				{ -- 1310
					tag = "mobile-feed-download", -- 1310
					order = 2000, -- 1310
					width = width, -- 1310
					height = height, -- 1310
					anchorX = 0, -- 1310
					anchorY = 0, -- 1310
					touchEnabled = true, -- 1310
					swallowTouches = true -- 1310
				}, -- 1310
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1310
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1310
				React.createElement("label", { -- 1310
					x = width / 2, -- 1310
					y = height / 2 + 12, -- 1310
					fontName = fontName, -- 1310
					fontSize = 16, -- 1310
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1310
					color3 = goTheme.text -- 1310
				}) -- 1310
			) -- 1310
			local ____React_createElement_84 = React.createElement -- 1310
			local ____temp_82 = {tag = "mobile-feed-download-track"} -- 1310
			local ____React_createElement_result_83 = React.createElement(RoundedSurface, { -- 1310
				x = width / 2 - 100, -- 1310
				y = height / 2 - 24, -- 1310
				width = 200, -- 1310
				height = 5, -- 1310
				radius = 2.5, -- 1310
				fillColor = goTheme.border -- 1310
			}) -- 1310
			local ____temp_81 -- 1332
			if prepareProgress > 0 then -- 1332
				____temp_81 = React.createElement(RoundedSurface, { -- 1332
					x = width / 2 - 100, -- 1332
					y = height / 2 - 24, -- 1332
					width = 200 * prepareProgress, -- 1332
					height = 5, -- 1332
					radius = 2.5, -- 1332
					fillColor = goTheme.brand -- 1332
				}) -- 1332
			else -- 1332
				____temp_81 = nil -- 1341
			end -- 1341
			__TS__SparseArrayPush( -- 1341
				____array_85, -- 1341
				____React_createElement_84("node", ____temp_82, ____React_createElement_result_83, ____temp_81), -- 1341
				React.createElement( -- 1341
					"label", -- 1341
					{ -- 1341
						tag = "mobile-feed-download-percent", -- 1341
						x = width / 2, -- 1341
						y = height / 2 - 55, -- 1341
						fontName = fontName, -- 1341
						fontSize = 12, -- 1341
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1341
						textWidth = usableWidth - 64, -- 1341
						color3 = goTheme.muted -- 1341
					} -- 1341
				), -- 1341
				React.createElement(MobileButton, { -- 1341
					tag = "mobile-feed-download-cancel", -- 1341
					x = width / 2 - 52, -- 1341
					y = height / 2 - 116, -- 1341
					width = 104, -- 1341
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1341
					danger = true, -- 1341
					disabled = prepareCanceled, -- 1341
					onTapped = cancelPrepare -- 1341
				}) -- 1341
			) -- 1341
			____preparing_87 = ____React_createElement_86(__TS__SparseArraySpread(____array_85)) -- 1310
		else -- 1310
			____preparing_87 = nil -- 1357
		end -- 1357
		__TS__SparseArrayPush(____array_96, ____preparing_87) -- 1357
		local ____createOpen_95 -- 1358
		if createOpen then -- 1358
			____createOpen_95 = (function() -- 1359
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1360
				local sheetWidth = usableWidth -- 1361
				local contentWidth = sheetWidth - 40 -- 1362
				local actionGap = 12 -- 1363
				local actionsWidth = shortLandscape and math.min( -- 1364
					300, -- 1364
					math.floor(contentWidth * 0.42) -- 1364
				) or contentWidth -- 1364
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1365
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1366
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1367
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1368
				local ____React_createElement_94 = React.createElement -- 1368
				local ____array_93 = __TS__SparseArrayNew( -- 1368
					"node", -- 1368
					{ -- 1368
						tag = "mobile-project-create-sheet", -- 1368
						order = 10000, -- 1368
						width = width, -- 1368
						height = height, -- 1368
						anchorX = 0, -- 1368
						anchorY = 0, -- 1368
						touchEnabled = true, -- 1368
						swallowTouches = true -- 1368
					}, -- 1368
					React.createElement( -- 1368
						"node", -- 1368
						{ -- 1368
							tag = "mobile-project-create-focus-observer", -- 1368
							order = 1000, -- 1368
							width = width, -- 1368
							height = height, -- 1368
							anchorX = 0, -- 1368
							anchorY = 0, -- 1368
							touchEnabled = true, -- 1368
							swallowTouches = false, -- 1368
							swallowMouseWheel = false, -- 1368
							onTapFilter = function(touch) -- 1368
								touch.enabled = false -- 1391
								if not canEditCreate() then -- 1391
									return -- 1392
								end -- 1392
								local input = createInputRef.current -- 1393
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1394
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1395
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1396
								if not inside then -- 1396
									blurCreateInput() -- 1397
								end -- 1397
							end -- 1390
						} -- 1390
					), -- 1390
					React.createElement( -- 1390
						"draw-node", -- 1390
						{ -- 1390
							tag = "mobile-project-create-backdrop", -- 1390
							order = 0, -- 1390
							renderOrder = 0, -- 1390
							x = width / 2, -- 1390
							y = height / 2 -- 1390
						}, -- 1390
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1390
					) -- 1390
				) -- 1390
				local ____React_createElement_92 = React.createElement -- 1390
				local ____array_91 = __TS__SparseArrayNew( -- 1390
					"node", -- 1390
					{ -- 1390
						ref = createPanelRef, -- 1390
						order = 10, -- 1390
						renderOrder = 10, -- 1390
						x = left, -- 1390
						y = bottom, -- 1390
						width = sheetWidth, -- 1390
						height = sheetHeight, -- 1390
						anchorX = 0, -- 1390
						anchorY = 0, -- 1390
						touchEnabled = true, -- 1390
						swallowTouches = true -- 1390
					}, -- 1390
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1390
					React.createElement("label", { -- 1390
						x = 20, -- 1390
						y = sheetHeight - 24, -- 1390
						anchorX = 0, -- 1390
						anchorY = 1, -- 1390
						fontName = fontName, -- 1390
						fontSize = 22, -- 1390
						text = zh and "新建项目" or "New project", -- 1390
						color3 = goTheme.text, -- 1390
						alignment = "Left" -- 1390
					}), -- 1390
					__TS__ArrayMap( -- 1434
						{"typescript", "lua"}, -- 1434
						function(____, language, i) return React.createElement( -- 1434
							MobileChoiceButton, -- 1435
							{ -- 1435
								tag = "mobile-project-create-language-" .. language, -- 1435
								x = 20 + i * 144, -- 1435
								y = sheetHeight - 98, -- 1435
								width = language == "lua" and 84 or 132, -- 1435
								text = language == "lua" and "Lua" or "TypeScript", -- 1435
								selected = createLanguage == language, -- 1435
								renderOrder = 10, -- 1435
								onTapped = function() -- 1435
									if not canEditCreate() then -- 1435
										return -- 1444
									end -- 1444
									blurCreateInput() -- 1445
									createLanguage = language -- 1446
									render() -- 1447
								end -- 1443
							} -- 1443
						) end -- 1443
					), -- 1443
					React.createElement("label", { -- 1443
						x = 20, -- 1443
						y = sheetHeight - 110, -- 1443
						anchorX = 0, -- 1443
						anchorY = 1, -- 1443
						fontName = fontName, -- 1443
						fontSize = 14, -- 1443
						text = zh and "项目名称" or "Project name", -- 1443
						color3 = goTheme.muted, -- 1443
						alignment = "Left" -- 1443
					}) -- 1443
				) -- 1443
				local ____keptInput_90 -- 1462
				if keptInput then -- 1462
					____keptInput_90 = nil -- 1462
				else -- 1462
					____keptInput_90 = React.createElement("node", { -- 1462
						tag = "mobile-project-create-input", -- 1462
						ref = createInputRef, -- 1462
						renderOrder = 10, -- 1462
						x = 20, -- 1462
						y = sheetHeight - createInputTop - createInputHeight, -- 1462
						width = inputWidth, -- 1462
						height = createInputHeight, -- 1462
						anchorX = 0, -- 1462
						anchorY = 0, -- 1462
						onMount = createInput.mount -- 1462
					}) -- 1462
				end -- 1462
				__TS__SparseArrayPush( -- 1462
					____array_91, -- 1462
					____keptInput_90, -- 1462
					React.createElement("label", { -- 1462
						tag = "mobile-project-create-error", -- 1462
						x = 20, -- 1462
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1462
						anchorX = 0, -- 1462
						anchorY = 1, -- 1462
						fontName = fontName, -- 1462
						fontSize = 12, -- 1462
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1462
						textWidth = inputWidth, -- 1462
						alignment = "Left", -- 1462
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1462
					}), -- 1462
					React.createElement(MobileButton, { -- 1462
						tag = "mobile-project-create-cancel", -- 1462
						x = actionX, -- 1462
						y = actionY, -- 1462
						width = cancelWidth, -- 1462
						text = zh and "取消" or "Cancel", -- 1462
						renderOrder = 10, -- 1462
						onTapped = closeCreate -- 1462
					}), -- 1462
					React.createElement( -- 1462
						MobileButton, -- 1504
						{ -- 1504
							tag = "mobile-project-create-submit", -- 1504
							x = actionX + cancelWidth + actionGap, -- 1504
							y = actionY, -- 1504
							width = actionsWidth - cancelWidth - actionGap, -- 1504
							text = zh and "开始制造" or "Start creating", -- 1504
							primary = true, -- 1504
							renderOrder = 10, -- 1504
							onTapped = function() -- 1504
								if not dismissedCreateComposition then -- 1504
									submitCreate() -- 1513
								end -- 1513
								dismissedCreateComposition = false -- 1514
							end -- 1512
						} -- 1512
					) -- 1512
				) -- 1512
				__TS__SparseArrayPush( -- 1512
					____array_93, -- 1512
					____React_createElement_92(__TS__SparseArraySpread(____array_91)) -- 1512
				) -- 1512
				return ____React_createElement_94(__TS__SparseArraySpread(____array_93)) -- 1369
			end)() -- 1359
		else -- 1359
			____createOpen_95 = nil -- 1521
		end -- 1521
		__TS__SparseArrayPush(____array_96, ____createOpen_95) -- 1521
		__TS__SparseArrayPush( -- 1521
			____array_99, -- 1521
			____React_createElement_97(__TS__SparseArraySpread(____array_96)) -- 1521
		) -- 1521
		local ____projectIndexOpen_98 -- 1523
		if projectIndexOpen then -- 1523
			____projectIndexOpen_98 = React.createElement( -- 1523
				ProjectIndex, -- 1524
				{ -- 1524
					entries = entries(), -- 1524
					sortCache = indexSortCaches[tab], -- 1524
					kind = tab, -- 1524
					current = current(), -- 1524
					x = left, -- 1524
					y = bottom, -- 1524
					width = usableWidth, -- 1524
					height = usableHeight, -- 1524
					zh = zh, -- 1524
					discoverEmptyTitle = discoverEmptyTitle, -- 1524
					refreshing = catalogSyncing, -- 1524
					refreshStatus = catalogStatus, -- 1524
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1524
					onStatusReady = function(____, update) -- 1524
						catalogStatusView = update -- 1539
					end, -- 1538
					onClose = function() -- 1538
						projectIndexOpen = false -- 1542
						render() -- 1543
					end, -- 1541
					onSelect = function(____, entry) -- 1541
						projectIndexOpen = false -- 1546
						local location = resolveFeedLocation(____local, discover, entry) -- 1547
						tab = location.tab -- 1548
						index = location.index -- 1549
						render() -- 1550
					end -- 1545
				} -- 1545
			) -- 1545
		else -- 1545
			____projectIndexOpen_98 = nil -- 1553
		end -- 1553
		__TS__SparseArrayPush(____array_99, ____projectIndexOpen_98) -- 1553
		local scene = ____toNode_101(____React_createElement_100(__TS__SparseArraySpread(____array_99))) -- 732
		if scene ~= nil then -- 732
			host:addChild(scene) -- 1556
		end -- 1556
		if keptInput and createPanelRef.current then -- 1556
			keptInput.position = Vec2( -- 1558
				20, -- 1558
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1558
			) -- 1558
			createPanelRef.current:addChild(keptInput) -- 1559
		end -- 1559
		createInput.refresh() -- 1561
		if restoreFocus and not keptInput and createOpen then -- 1561
			createInput.focus(false) -- 1562
		end -- 1562
	end -- 643
	attachGamepad( -- 1565
		host, -- 1565
		{ -- 1565
			initialTag = "mobile-feed-play", -- 1566
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1567
			onActive = function() -- 1568
				gamepadUsed = true -- 1569
				render() -- 1570
			end, -- 1568
			onScroll = function(amount) -- 1572
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1572
					local ____opt_102 = findGamepadNode(host, "mobile-feed-description") -- 1572
					if ____opt_102 ~= nil then -- 1572
						____opt_102:emit("GamepadScroll", amount) -- 1574
					end -- 1574
				end -- 1574
			end, -- 1572
			onBack = function() -- 1577
				if preparing then -- 1577
					cancelPrepare() -- 1578
				elseif managementOpen then -- 1578
					closeManagement() -- 1579
				elseif syncConfirmation then -- 1579
					dismissSyncConfirmation() -- 1580
				elseif projectIndexOpen then -- 1580
					projectIndexOpen = false -- 1581
					render() -- 1581
				elseif createInput.isFocused() then -- 1581
					blurCreateInput() -- 1582
				elseif createOpen then -- 1582
					closeCreate() -- 1583
				elseif settingsOpen then -- 1583
					settingsOpen = false -- 1585
					render() -- 1586
				else -- 1586
					switchMode() -- 1587
				end -- 1587
			end, -- 1577
			onActivate = function(target) -- 1589
				if target.tag == "mobile-project-create-input" then -- 1589
					target:emit("GamepadActivate") -- 1590
				else -- 1590
					if createInput.isComposing() then -- 1590
						blurCreateInput() -- 1593
						return -- 1594
					end -- 1594
					blurCreateInput() -- 1596
					dismissedCreateComposition = false -- 1597
					target:emit("Tapped") -- 1598
				end -- 1598
			end, -- 1589
			onButton = function(button) -- 1601
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1601
					return false -- 1602
				end -- 1602
				repeat -- 1602
					local ____switch237 = button -- 1602
					local ____cond237 = ____switch237 == "dpup" -- 1602
					if ____cond237 then -- 1602
						commit("previous") -- 1605
						return true -- 1606
					end -- 1606
					____cond237 = ____cond237 or ____switch237 == "dpdown" -- 1606
					if ____cond237 then -- 1606
						commit("next") -- 1608
						return true -- 1609
					end -- 1609
					____cond237 = ____cond237 or ____switch237 == "leftshoulder" -- 1609
					if ____cond237 then -- 1609
						setTab("discover") -- 1611
						return true -- 1612
					end -- 1612
					____cond237 = ____cond237 or ____switch237 == "rightshoulder" -- 1612
					if ____cond237 then -- 1612
						setTab("local") -- 1614
						return true -- 1615
					end -- 1615
					____cond237 = ____cond237 or ____switch237 == "back" -- 1615
					if ____cond237 then -- 1615
						settingsOpen = true -- 1617
						render() -- 1618
						return true -- 1619
					end -- 1619
					____cond237 = ____cond237 or ____switch237 == "x" -- 1619
					if ____cond237 then -- 1619
						commit("remix") -- 1621
						return true -- 1622
					end -- 1622
					____cond237 = ____cond237 or ____switch237 == "y" -- 1622
					if ____cond237 then -- 1622
						local ____opt_104 = findGamepadNode(host, "mobile-feed-create") -- 1622
						if ____opt_104 ~= nil then -- 1622
							____opt_104:emit("Tapped") -- 1624
						end -- 1624
						return true -- 1625
					end -- 1625
					____cond237 = ____cond237 or ____switch237 == "start" -- 1625
					if ____cond237 then -- 1625
						openProjectIndex() -- 1627
						return true -- 1628
					end -- 1628
					____cond237 = ____cond237 or ____switch237 == "rightstick" -- 1628
					if ____cond237 then -- 1628
						local ____opt_106 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1628
						if ____opt_106 ~= nil then -- 1628
							____opt_106:emit("Tapped") -- 1630
						end -- 1630
						return true -- 1631
					end -- 1631
					do -- 1631
						return false -- 1633
					end -- 1633
				until true -- 1633
			end -- 1601
		} -- 1601
	) -- 1601
	host:onAppChange(function(setting) -- 1637
		if setting == "Locale" then -- 1637
			local activeEntry = current() -- 1639
			managementOpen = false -- 1640
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1641
			____local = getLocalEntries() -- 1642
			discover = getDiscoverEntries() -- 1643
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1644
			tab = location.tab -- 1645
			index = location.index -- 1646
			render() -- 1647
		elseif setting == "Size" then -- 1647
			render(true) -- 1648
		end -- 1648
	end) -- 1637
	host:onAppEvent(function(event) -- 1650
		if event == "BackButton" then -- 1650
			if preparing then -- 1650
				cancelPrepare() -- 1652
			elseif managementOpen then -- 1652
				closeManagement() -- 1653
			elseif syncConfirmation then -- 1653
				dismissSyncConfirmation() -- 1654
			elseif settingsOpen then -- 1654
				settingsOpen = false -- 1656
				render() -- 1657
			elseif projectIndexOpen then -- 1657
				projectIndexOpen = false -- 1659
				render() -- 1660
			elseif createOpen then -- 1660
				closeCreate() -- 1661
			end -- 1661
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1661
			blurCreateInput() -- 1663
			if transitioning == "play" or transitioning == "remix" then -- 1663
				render() -- 1664
			end -- 1664
		end -- 1664
	end) -- 1650
	host:onCleanup(function() -- 1667
		if updatePanel ~= nil then -- 1667
			updatePanel:removeFromParent(true) -- 1668
		end -- 1668
		blurCreateInput() -- 1669
		active = false -- 1670
		if packagePanel ~= nil then -- 1670
			packagePanel:removeFromParent(true) -- 1671
		end -- 1671
		packagePanel = nil -- 1672
	end) -- 1667
	host:slot( -- 1674
		"RestoreFeedEntry", -- 1674
		function(entry) -- 1674
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1674
				return -- 1675
			end -- 1675
			managementOpen = false -- 1676
			returnEntry = entry -- 1677
			____local = getLocalEntries() -- 1678
			discover = getDiscoverEntries() -- 1679
			local location = resolveFeedLocation(____local, discover, entry) -- 1680
			tab = location.tab -- 1681
			index = location.index -- 1682
			render() -- 1683
		end -- 1674
	) -- 1674
	host:slot( -- 1685
		"SuspendLocalUI", -- 1685
		function() -- 1685
			if packagePanel then -- 1685
				packagePanel.visible = false -- 1686
			end -- 1686
			blurCreateInput() -- 1687
			cancelGuide() -- 1688
			transitionRevision = transitionRevision + 1 -- 1689
			transitioning = false -- 1690
		end -- 1685
	) -- 1685
	host:slot( -- 1692
		"ResumeLocalUI", -- 1692
		function() -- 1692
			if packagePanel then -- 1692
				packagePanel.visible = host.visible -- 1693
			end -- 1693
			leaving = false -- 1694
			render() -- 1695
		end -- 1692
	) -- 1692
	refreshDiscover = function(force) -- 1697
		if not syncDiscover or catalogSyncing or not isActive() then -- 1697
			return -- 1698
		end -- 1698
		catalogSyncing = true -- 1699
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1700
		discoverError = "" -- 1701
		render() -- 1702
		syncDiscover( -- 1703
			function(message) -- 1703
				if not isActive() then -- 1703
					return -- 1704
				end -- 1704
				catalogStatus = message -- 1705
				if catalogStatusView ~= nil then -- 1705
					catalogStatusView(message) -- 1706
				end -- 1706
			end, -- 1703
			function(success, message) -- 1707
				if not isActive() then -- 1707
					return -- 1708
				end -- 1708
				catalogSyncing = false -- 1709
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1710
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1711
				local previousCount = #discover -- 1712
				local refreshed = getDiscoverEntries() -- 1713
				if success or #refreshed > 0 then -- 1713
					discover = refreshed -- 1714
				end -- 1714
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1715
				if not force and not projectIndexOpen then -- 1715
					tab = resolveDiscoverRefreshTab( -- 1718
						tab, -- 1718
						userSelectedTab, -- 1718
						previousCount, -- 1718
						#discover, -- 1718
						#____local -- 1718
					) -- 1718
				end -- 1718
				if selected ~= nil then -- 1718
					local location = resolveFeedLocation(____local, discover, selected) -- 1720
					if location.tab == tab then -- 1720
						index = location.index -- 1721
					end -- 1721
				end -- 1721
				index = normalizeFeedIndex( -- 1723
					index, -- 1723
					#entries() -- 1723
				) -- 1723
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1723
					render() -- 1725
				end -- 1725
			end, -- 1707
			force -- 1726
		) -- 1726
	end -- 1697
	if syncDiscover then -- 1697
		refreshDiscover(false) -- 1728
	else -- 1728
		render() -- 1729
	end -- 1729
	return host -- 1730
end -- 109
return ____exports -- 109