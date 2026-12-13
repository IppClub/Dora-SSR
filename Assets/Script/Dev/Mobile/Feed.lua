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
local Label = ____Dora.Label -- 8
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
local colors = goTheme -- 75
local fontName = goTheme.font -- 77
local createSheetHeight = 304 -- 78
local createInputHeight = 44 -- 79
local createInputTop = 140 -- 80
local function OverlayActionButton(props) -- 84
	return React.createElement( -- 85
		"node", -- 85
		{ -- 85
			key = props.key, -- 85
			tag = props.tag, -- 85
			x = props.x, -- 85
			y = props.y or 20, -- 85
			width = props.width, -- 85
			height = 48, -- 85
			anchorX = 0, -- 85
			anchorY = 0, -- 85
			touchEnabled = true, -- 85
			swallowTouches = true, -- 85
			onTapped = props.onTapped -- 85
		}, -- 85
		React.createElement( -- 85
			"draw-node", -- 85
			{renderOrder = 2}, -- 85
			React.createElement( -- 85
				"polygon-shape", -- 85
				{ -- 85
					verts = roundedRectVerts(props.width, 48, 14), -- 85
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 85
					borderWidth = goTheme.borderWidth / 2, -- 85
					borderColor = props.danger and goTheme.danger or colors.border -- 85
				} -- 85
			) -- 85
		), -- 85
		React.createElement("label", { -- 85
			x = props.width / 2, -- 85
			y = 24, -- 85
			fontName = fontName, -- 85
			fontSize = props.fontSize or 17, -- 85
			text = props.text, -- 85
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 85
			renderOrder = 3 -- 85
		}) -- 85
	) -- 85
end -- 84
local function conciseDescription(text, limit) -- 93
	local length = (utf8.len(text)) or 0 -- 94
	if length <= limit then -- 94
		return text -- 95
	end -- 95
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 96
	return string.sub(text, 1, stop - 1) .. "…" -- 97
end -- 93
local function formatTransferBytes(bytes) -- 100
	if bytes < 1024 then -- 100
		return tostring(math.floor(bytes)) .. " B" -- 101
	end -- 101
	local value = bytes -- 102
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 103
	for ____, unit in ipairs(units) do -- 104
		value = value / 1024 -- 105
		if value < 1024 or unit == "TiB" then -- 105
			return (string.format("%.1f", value) .. " ") .. unit -- 106
		end -- 106
	end -- 106
	return tostring(math.floor(bytes)) .. " B" -- 108
end -- 100
local function fitDownloadProgress(text, width) -- 113
	local singleLine = (string.gsub(text, "[\r\n\t]+", " ")) -- 114
	local label = Label(fontName, 12, true) -- 115
	label.textWidth = -1 -- 116
	local low = 0 -- 117
	local high = (utf8.len(singleLine)) or 0 -- 118
	label.text = singleLine -- 119
	if label.width > width then -- 119
		while low < high do -- 119
			local mid = math.floor((low + high + 1) / 2) -- 122
			label.text = conciseDescription(singleLine, mid) -- 123
			if label.width <= width then -- 123
				low = mid -- 124
			else -- 124
				high = mid - 1 -- 125
			end -- 125
		end -- 125
		label.text = conciseDescription(singleLine, low) -- 127
	end -- 127
	local result = label.text -- 129
	label:cleanup() -- 130
	return result -- 131
end -- 113
function ____exports.startMobileFeed(options) -- 134
	local host, submitCreate, updatePanel, render, refreshDiscover -- 134
	local function getLocalEntries(dirtyProjectPath) -- 135
		return __TS__ArrayMap( -- 136
			options.getLocalEntries(dirtyProjectPath), -- 136
			function(____, entry) return __TS__ObjectAssign( -- 136
				{}, -- 136
				entry, -- 136
				{title = projectDisplayName(entry.workDir, entry.title)} -- 136
			) end -- 136
		) -- 136
	end -- 135
	local getDiscoverEntries = options.getDiscoverEntries -- 137
	local onPlay = options.onPlay -- 138
	local onRemix = options.onRemix -- 139
	local prepare = options.prepare -- 140
	local syncDiscover = options.syncDiscover -- 141
	local canShare = App.platform ~= "Web" -- 142
	local canShutdown = App.platform == "Linux" or App.platform == "Windows" or App.platform == "macOS" -- 143
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 144
	local tab = "local" -- 145
	local index = 0 -- 146
	local drag = Vec2.zero -- 147
	local dragAxis = "none" -- 148
	local discoverError = "" -- 149
	local preparing = false -- 150
	local transitioning = false -- 151
	local prepareStatus = "" -- 152
	local prepareProgress = 0 -- 153
	local prepareTransferredBytes = 0 -- 154
	local prepareCanceled = false -- 155
	local synchronizing = false -- 156
	local syncConfirmation -- 157
	local syncFailure = "" -- 158
	local managementOpen = false -- 159
	local deleteConfirmation -- 160
	local deleteFailed = false -- 161
	local catalogSyncing = false -- 162
	local catalogStatus = "" -- 163
	local catalogStatusView -- 164
	local repairResourceId = "" -- 165
	local userSelectedTab = false -- 166
	local active = true -- 167
	local leaving = false -- 168
	local packagePanel -- 169
	local settingsOpen = false -- 170
	local createOpen = false -- 171
	local projectIndexOpen = false -- 172
	local indexSortCaches = {["local"] = {}, discover = {}} -- 173
	local createName = "" -- 174
	local createLanguage = "typescript" -- 175
	local dismissedCreateComposition = false -- 176
	local createError = "" -- 177
	local gamepadUsed = false -- 178
	local returnEntry = options.initialEntry -- 179
	local ____opt_0 = options.initialEntries -- 179
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 181
	local ____opt_2 = options.initialEntries -- 181
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 180
	local cardRef = reference() -- 184
	local neighborPages = {} -- 185
	local function showNeighbors(visible) -- 186
		for ____, page in ipairs(neighborPages) do -- 187
			page.visible = visible -- 187
		end -- 187
	end -- 186
	local mouthMask = reference() -- 189
	local launchRef = reference() -- 190
	local cableRef = reference() -- 191
	local slotRef = reference() -- 192
	local lastTouchTime = App.runningTime -- 193
	local guideShown = false -- 194
	local lastTapTime = -1 -- 195
	local transitionRevision = 0 -- 196
	local guidePlayed = false -- 197
	local function cancelGuide() -- 198
		lastTouchTime = App.runningTime -- 199
		guideShown = false -- 200
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 200
		if ____opt_5 ~= nil then -- 200
			____opt_5:removeFromParent(true) -- 201
		end -- 201
	end -- 198
	local indexRef = reference() -- 203
	local infoRef = reference() -- 204
	local headerRef = reference() -- 205
	local menuRef = reference() -- 206
	local swapRef = reference() -- 207
	local gearRef = reference() -- 208
	local dragStartX = 0 -- 209
	local dragStartY = 0 -- 210
	local dragSampleTime = 0 -- 211
	local dragVelocityX = 0 -- 212
	local createInputRef = reference() -- 213
	local discover = getDiscoverEntries() -- 214
	local ____local = getLocalEntries() -- 215
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 217
	tab = initialLocation.tab -- 218
	index = initialLocation.index -- 219
	host = Node() -- 221
	host.tag = "mobile-feed" -- 222
	host.scaleX = App.devicePixelRatio -- 223
	host.scaleY = App.devicePixelRatio -- 224
	host:addTo(Director.systemUI) -- 225
	local function isActive() -- 227
		return active and not leaving and host.parent ~= nil -- 227
	end -- 227
	local settingsOverlay -- 229
	local mountSettings -- 230
	local function openSettings() -- 231
		if managementOpen then -- 231
			return -- 232
		end -- 232
		cancelGuide() -- 233
		if settingsOverlay ~= nil then -- 233
			settingsOverlay:removeFromParent(true) -- 234
		end -- 234
		settingsOpen = true -- 235
		if mountSettings ~= nil then -- 235
			mountSettings() -- 236
		end -- 236
	end -- 231
	local function closeSettings(immediate) -- 238
		if immediate == nil then -- 238
			immediate = false -- 238
		end -- 238
		if not settingsOpen then -- 238
			return -- 239
		end -- 239
		settingsOpen = false -- 240
		if gearRef.current then -- 240
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 241
		end -- 241
		local menu = menuRef.current -- 242
		local overlay = settingsOverlay -- 243
		if not menu or immediate or App.reducedMotion then -- 243
			if overlay ~= nil then -- 243
				overlay:removeFromParent(true) -- 245
			end -- 245
			return -- 246
		end -- 246
		menu.tag = "mobile-feed-settings-closing" -- 248
		menu:perform(Spawn( -- 249
			Opacity(0.16, menu.opacity, 0), -- 251
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 252
			Move( -- 253
				0.16, -- 253
				menu.position, -- 253
				Vec2(menu.x, menu.y + 6), -- 253
				Ease.InQuad -- 253
			) -- 253
		)) -- 253
		thread(function() -- 256
			sleep(0.16) -- 257
			if overlay and overlay.parent then -- 257
				overlay:removeFromParent(true) -- 258
			end -- 258
		end) -- 256
	end -- 238
	local function entries() -- 261
		return tab == "discover" and discover or ____local -- 261
	end -- 261
	local function current() -- 262
		return entries()[normalizeFeedIndex( -- 262
			index, -- 262
			#entries() -- 262
		) + 1] -- 262
	end -- 262
	local rememberedEntryKey = "" -- 263
	local function rememberCurrent() -- 264
		local item = current() -- 265
		if item == nil or not options.onCurrentEntryChanged then -- 265
			return -- 266
		end -- 266
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 267
		if key == rememberedEntryKey then -- 267
			return -- 268
		end -- 268
		rememberedEntryKey = key -- 269
		rememberedEntries[item.kind] = item -- 270
		options.onCurrentEntryChanged(item) -- 271
	end -- 264
	local function canEditCreate() -- 273
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 273
	end -- 273
	local createInput = createTextInput({ -- 274
		fontSize = math.floor(16 * mobileFontScale), -- 275
		singleLine = true, -- 276
		background = colors.background, -- 277
		getText = function() return createName end, -- 278
		setText = function(text) -- 279
			createName = text -- 280
		end, -- 279
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 282
		isEnabled = canEditCreate, -- 283
		onReturn = function() -- 284
			submitCreate() -- 285
			return true -- 286
		end -- 284
	}) -- 284
	local blurCreateInput = createInput.blur -- 289
	local function closeCreate() -- 290
		blurCreateInput() -- 291
		createOpen = false -- 292
		createName = "" -- 293
		createError = "" -- 294
		render() -- 295
	end -- 290
	local function openCreate() -- 297
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 297
			return -- 298
		end -- 298
		projectIndexOpen = false -- 299
		createOpen = true -- 300
		createLanguage = "typescript" -- 301
		createName = "" -- 302
		dismissedCreateComposition = false -- 303
		createError = "" -- 304
		render() -- 305
		createInput.deferFocus() -- 306
	end -- 297
	local function openProjectIndex() -- 308
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 308
			return -- 309
		end -- 309
		if tab == "local" then -- 309
			____local = getLocalEntries() -- 310
		end -- 310
		projectIndexOpen = true -- 311
		render() -- 312
	end -- 308
	submitCreate = function() -- 314
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 314
			return -- 315
		end -- 315
		if createInput.isComposing() then -- 315
			return -- 316
		end -- 316
		local name = normalizeMobileProjectName(createName) -- 317
		if not name then -- 317
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 319
			render() -- 320
			return -- 321
		end -- 321
		local language = createLanguage -- 323
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 324
		blurCreateInput() -- 325
		createOpen = false -- 326
		createName = "" -- 327
		render() -- 328
		onRemix( -- 329
			draftEntry, -- 329
			function() return options.createProject(draftEntry.title, language) end -- 329
		) -- 329
	end -- 314
	local function openPackage(mode, path, pickOnOpen) -- 332
		if pickOnOpen == nil then -- 332
			pickOnOpen = false -- 332
		end -- 332
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 332
			return -- 344
		end -- 344
		projectIndexOpen = false -- 345
		settingsOpen = false -- 346
		render() -- 347
		packagePanel = startPackagePanel({ -- 348
			mode = mode, -- 349
			path = path, -- 350
			pickOnOpen = pickOnOpen, -- 351
			entry = current(), -- 352
			onNew = openCreate, -- 353
			onClosed = function() -- 354
				packagePanel = nil -- 355
			end, -- 354
			onImported = function(entry, play) -- 357
				if not isActive() then -- 357
					return -- 358
				end -- 358
				____local = getLocalEntries(entry.workDir) -- 359
				local imported = __TS__ArrayFind( -- 360
					____local, -- 360
					function(____, item) return item.workDir == entry.workDir end -- 360
				) or entry -- 360
				returnEntry = imported -- 361
				local location = resolveFeedLocation(____local, discover, imported) -- 362
				tab = "local" -- 363
				index = location.index -- 364
				render() -- 365
				if play then -- 365
					onPlay(imported) -- 366
				end -- 366
			end -- 357
		}) -- 357
	end -- 332
	local updateAvailable = Updater.getState().available -- 371
	local function openUpdate() -- 372
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 372
			return -- 373
		end -- 373
		if not Updater.getState().available then -- 373
			Updater.checkForUpdates() -- 374
		end -- 374
		updatePanel = createGoUpdaterPanel(function() -- 375
			updatePanel = nil -- 375
		end) -- 375
		updatePanel:addTo(Director.systemUI) -- 376
	end -- 372
	local receiveElapsed = 0 -- 378
	host:schedule(function(dt) -- 379
		receiveElapsed = receiveElapsed + dt -- 380
		if receiveElapsed < 0.5 then -- 380
			return false -- 381
		end -- 381
		receiveElapsed = 0 -- 382
		local available = Updater.getState().available -- 383
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 383
			updateAvailable = available -- 385
			render() -- 386
		end -- 386
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 386
			if not settingsOpen and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 386
				local guide = createGestureGuide(zh) -- 410
				guide.order = 500 -- 411
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 412
				host:addChild(guide) -- 413
				guideShown = true -- 414
				guidePlayed = true -- 415
			end -- 415
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 417
			if path ~= "" then -- 417
				openPackage("receive", path) -- 418
			end -- 418
		end -- 418
		return false -- 420
	end) -- 379
	local function setTab(next) -- 423
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 423
			return -- 424
		end -- 424
		userSelectedTab = true -- 425
		returnEntry = nil -- 426
		if tab == next then -- 426
			return -- 427
		end -- 427
		if createOpen then -- 427
			blurCreateInput() -- 429
			createOpen = false -- 430
			createName = "" -- 431
			createError = "" -- 432
		end -- 432
		local direction = next == "discover" and 1 or -1 -- 434
		local ____App_reducedMotion_15 -- 435
		if App.reducedMotion then -- 435
			____App_reducedMotion_15 = nil -- 435
		else -- 435
			____App_reducedMotion_15 = cardRef.current -- 435
		end -- 435
		local outgoing = ____App_reducedMotion_15 -- 435
		if outgoing ~= nil then -- 435
			outgoing:removeFromParent(false) -- 436
		end -- 436
		tab = next -- 437
		local target = rememberedEntries[next] -- 438
		local ____temp_18 -- 439
		if target == nil then -- 439
			____temp_18 = nil -- 439
		else -- 439
			____temp_18 = resolveFeedLocation(____local, discover, target) -- 439
		end -- 439
		local location = ____temp_18 -- 439
		index = (location and location.tab) == next and location.index or 0 -- 440
		render() -- 441
		if not App.reducedMotion then -- 441
			local incoming = launchRef.current -- 443
			if incoming then -- 443
				incoming:perform(Spawn( -- 445
					Opacity(0.24, 0, 1), -- 447
					Move( -- 448
						0.43, -- 448
						Vec2(incoming.x + direction * 52, incoming.y), -- 448
						incoming.position, -- 448
						Ease.OutBack -- 448
					), -- 448
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 449
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 450
				)) -- 450
			end -- 450
			local ____opt_21 = infoRef.current -- 450
			if ____opt_21 ~= nil then -- 450
				____opt_21:perform(Spawn( -- 453
					Opacity(0.31, 0, 1), -- 453
					Move( -- 453
						0.31, -- 453
						Vec2(0, -16), -- 453
						Vec2.zero, -- 453
						Ease.OutCubic -- 453
					) -- 453
				)) -- 453
			end -- 453
			local ____opt_23 = swapRef.current -- 453
			if ____opt_23 ~= nil then -- 453
				____opt_23:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 454
			end -- 454
			if outgoing then -- 454
				local ghost = Node() -- 456
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 457
				local disable -- 458
				disable = function(node) -- 458
					node.touchEnabled = false -- 459
					node:eachChild(function(child) -- 460
						disable(child) -- 461
						return false -- 462
					end) -- 460
				end -- 458
				disable(outgoing) -- 465
				ghost:addChild(outgoing) -- 466
				host:addChild(ghost) -- 467
				outgoing:perform(Spawn( -- 468
					Opacity(0.19, outgoing.opacity, 0), -- 468
					Move( -- 468
						0.19, -- 468
						outgoing.position, -- 468
						Vec2(-direction * 48, 0), -- 468
						Ease.OutCubic -- 468
					) -- 468
				)) -- 468
				thread(function() -- 469
					sleep(0.2) -- 470
					if ghost.parent then -- 470
						ghost:removeFromParent(true) -- 471
					end -- 471
				end) -- 469
			end -- 469
		end -- 469
	end -- 423
	local function activate(action, item) -- 476
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 476
			return -- 477
		end -- 477
		if item.importOnly and (action ~= "play" or item.installed) then -- 477
			return -- 478
		end -- 478
		if item.webPlayUrl then -- 478
			render() -- 480
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 481
			if url then -- 481
				App:openURL(url) -- 482
			end -- 482
			return -- 483
		end -- 483
		item.launchError = nil -- 485
		local function done() -- 486
			if item.importOnly then -- 486
				render() -- 487
				return -- 487
			end -- 487
			returnEntry = item -- 488
			local ____temp_25 -- 489
			if action == "play" then -- 489
				____temp_25 = onPlay(item) -- 489
			else -- 489
				____temp_25 = onRemix(item) -- 489
			end -- 489
			return ____temp_25 -- 489
		end -- 486
		if item.kind == "local" or item.installed then -- 486
			done() -- 492
			return -- 493
		end -- 493
		preparing = true -- 495
		prepareProgress = 0 -- 496
		prepareTransferredBytes = 0 -- 497
		prepareCanceled = false -- 498
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 499
		render() -- 500
		local repairIncomplete = repairResourceId == item.id -- 501
		repairResourceId = "" -- 502
		prepare( -- 503
			item, -- 503
			repairIncomplete, -- 503
			function(progress, message, transferredBytes) -- 503
				if not isActive() then -- 503
					return -- 504
				end -- 504
				prepareProgress = math.max( -- 505
					0, -- 505
					math.min(1, progress) -- 505
				) -- 505
				if transferredBytes ~= nil then -- 505
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 506
				end -- 506
				prepareStatus = message -- 507
				render() -- 508
			end, -- 503
			function(success, ready, message, repairable) -- 509
				if not isActive() then -- 509
					return -- 510
				end -- 510
				preparing = false -- 511
				if not success or not ready then -- 511
					repairResourceId = repairable and item.id or "" -- 513
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 514
					render() -- 515
					return -- 516
				end -- 516
				item.fileName = ready.fileName -- 518
				item.workDir = ready.workDir -- 519
				item.installed = true -- 520
				prepareStatus = "" -- 521
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 521
					done() -- 522
				else -- 522
					render() -- 523
				end -- 523
			end, -- 509
			function() return prepareCanceled or not isActive() end -- 524
		) -- 524
	end -- 476
	local function cancelPrepare() -- 526
		if not preparing or prepareCanceled then -- 526
			return -- 527
		end -- 527
		prepareCanceled = true -- 528
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 529
		render() -- 530
	end -- 526
	local function closeManagement() -- 532
		managementOpen = false -- 533
		deleteConfirmation = nil -- 534
		deleteFailed = false -- 535
		render() -- 536
	end -- 532
	local function cancelDelete() -- 538
		deleteConfirmation = nil -- 539
		deleteFailed = false -- 540
		render() -- 541
	end -- 538
	local function confirmDelete() -- 543
		local target = deleteConfirmation -- 544
		if not target or not managementOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 544
			return -- 545
		end -- 545
		local ____opt_26 = options.deleteProject -- 545
		if not (____opt_26 and ____opt_26(target)) then -- 545
			deleteFailed = true -- 547
			render() -- 548
			return -- 549
		end -- 549
		deleteConfirmation = nil -- 551
		deleteFailed = false -- 552
		managementOpen = false -- 553
		returnEntry = nil -- 554
		rememberedEntries["local"] = nil -- 555
		rememberedEntryKey = "" -- 556
		____local = getLocalEntries() -- 557
		discover = getDiscoverEntries() -- 558
		index = math.min( -- 559
			index, -- 559
			math.max(0, #____local - 1) -- 559
		) -- 559
		render() -- 560
	end -- 543
	local function openManagement() -- 562
		local item = current() -- 563
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 563
			return -- 565
		end -- 565
		managementOpen = not managementOpen -- 566
		render() -- 567
	end -- 562
	local function dismissSyncConfirmation() -- 569
		syncConfirmation = nil -- 569
		render() -- 569
	end -- 569
	local function synchronize(item, force) -- 570
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 570
			return -- 572
		end -- 572
		syncConfirmation = nil -- 573
		managementOpen = false -- 574
		preparing = true -- 575
		synchronizing = true -- 576
		prepareProgress = 0 -- 577
		prepareTransferredBytes = 0 -- 578
		prepareCanceled = false -- 579
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 580
		render() -- 581
		options.sync( -- 582
			item, -- 582
			force, -- 582
			function(progress, message, transferredBytes) -- 582
				if not isActive() then -- 582
					return -- 583
				end -- 583
				prepareProgress = math.max( -- 584
					0, -- 584
					math.min(1, progress) -- 584
				) -- 584
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 585
				prepareStatus = message -- 586
				render() -- 587
			end, -- 582
			function(success, ready, message, forceable) -- 588
				if not isActive() then -- 588
					return -- 589
				end -- 589
				preparing = false -- 590
				synchronizing = false -- 591
				if success and ready then -- 591
					____local = getLocalEntries(ready.workDir) -- 593
					discover = getDiscoverEntries() -- 594
					local sameEntry = __TS__ArrayFindIndex( -- 595
						____local, -- 595
						function(____, entry) return entry.fileName == item.fileName end -- 595
					) -- 595
					local sameResource = __TS__ArrayFindIndex( -- 596
						____local, -- 596
						function(____, entry) -- 596
							local ____opt_28 = entry.resource -- 596
							local ____temp_32 = ____opt_28 and ____opt_28.id -- 596
							local ____opt_30 = item.resource -- 596
							return ____temp_32 == (____opt_30 and ____opt_30.id) -- 596
						end -- 596
					) -- 596
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 597
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 598
				else -- 598
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 600
					if not force and forceable and not prepareCanceled then -- 600
						syncFailure = prepareStatus -- 602
						syncConfirmation = item -- 603
					end -- 603
				end -- 603
				render() -- 606
			end, -- 588
			function() return prepareCanceled or not isActive() end -- 607
		) -- 607
	end -- 570
	local function commit(action) -- 610
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 610
			return -- 611
		end -- 611
		if action == "play" or action == "remix" then -- 611
			local card = cardRef.current -- 613
			if card then -- 613
				card.position = Vec2.zero -- 614
			end -- 614
		end -- 614
		repeat -- 614
			local ____switch123 = action -- 614
			local ____cond123 = ____switch123 == "previous" or ____switch123 == "next" -- 614
			if ____cond123 then -- 614
				do -- 614
					returnEntry = nil -- 619
					local target = nextFeedIndex( -- 620
						index + (action == "next" and 1 or -1), -- 620
						#entries(), -- 620
						tab -- 620
					) -- 620
					if target == index then -- 620
						local card = cardRef.current -- 622
						if card then -- 622
							card.position = Vec2.zero -- 623
						end -- 623
						showNeighbors(false) -- 624
						return -- 625
					end -- 625
					transitionRevision = transitionRevision + 1 -- 627
					local revision = transitionRevision -- 627
					local duration = App.reducedMotion and 0 or 0.32 -- 628
					local function finish() -- 629
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 629
							return -- 630
						end -- 630
						index = target -- 631
						transitioning = false -- 632
						App:vibrate(0.012) -- 633
						render() -- 634
					end -- 629
					local card = cardRef.current -- 636
					if duration > 0 and card then -- 636
						transitioning = "browse" -- 638
						showNeighbors(true) -- 639
						card:perform(Move( -- 640
							duration, -- 640
							card.position, -- 640
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 640
							Ease.OutCubic -- 640
						)) -- 640
						thread(function() -- 641
							sleep(duration) -- 642
							finish() -- 643
						end) -- 641
					else -- 641
						finish() -- 645
					end -- 645
					return -- 646
				end -- 646
			end -- 646
			____cond123 = ____cond123 or ____switch123 == "play" -- 646
			if ____cond123 then -- 646
				do -- 646
					local item = current() -- 649
					local cartridge = launchRef.current -- 650
					local slot = slotRef.current -- 651
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 651
						activate("play", item) -- 653
						return -- 654
					end -- 654
					transitioning = "play" -- 656
					transitionRevision = transitionRevision + 1 -- 657
					local revision = transitionRevision -- 657
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 658
						local node = ref.current -- 659
						if node then -- 659
							node:perform(Opacity(0.16, node.opacity, 0)) -- 660
						end -- 660
					end -- 660
					local slotX = App.safeArea.left - 30 -- 662
					local mouthX = slotX + 143.5 -- 663
					local fit = math.min(1, 216 / cartridge.height) -- 664
					local halfWidth = cartridge.width * fit / 2 -- 665
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 666
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 667
					if slot then -- 667
						slot:stopAllActions() -- 669
						slot:perform(Spawn( -- 670
							Opacity(0.22, slot.opacity, 1), -- 670
							Move( -- 670
								0.22, -- 670
								slot.position, -- 670
								Vec2(slotX, cartridge.y - 140), -- 670
								Ease.OutCubic -- 670
							) -- 670
						)) -- 670
					end -- 670
					if mouthMask.current then -- 670
						mouthMask.current:perform(Move( -- 673
							0.22, -- 673
							mouthMask.current.position, -- 673
							Vec2(mouthX, 0), -- 673
							Ease.OutCubic -- 673
						)) -- 673
					end -- 673
					cartridge:stopAllActions() -- 675
					cartridge:perform(Sequence( -- 676
						Spawn( -- 677
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 678
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 679
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 680
						), -- 680
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 682
					)) -- 682
					thread(function() -- 684
						sleep(0.74) -- 685
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 685
							return -- 686
						end -- 686
						transitioning = false -- 687
						activate("play", item) -- 688
					end) -- 684
					return -- 690
				end -- 690
			end -- 690
			____cond123 = ____cond123 or ____switch123 == "remix" -- 690
			if ____cond123 then -- 690
				activate( -- 693
					"remix", -- 693
					current() -- 693
				) -- 693
				return -- 694
			end -- 694
			do -- 694
				return -- 696
			end -- 696
		until true -- 696
	end -- 610
	local function openAgentConfig() -- 700
		settingsOpen = false -- 701
		render() -- 702
		startMobileLLMManager({ -- 703
			coveredNode = host, -- 704
			selectedId = getMobileLLMSelection(), -- 705
			onSelected = function() -- 706
			end, -- 706
			onClose = function() -- 707
				if isActive() then -- 707
					render() -- 708
				end -- 708
			end -- 707
		}) -- 707
	end -- 700
	local function switchMode() -- 712
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 712
			return -- 713
		end -- 713
		leaving = true -- 714
		options.onSwitchMode() -- 715
	end -- 712
	host:slot("SwitchUIMode", switchMode) -- 717
	render = function(forResize) -- 718
		if forResize == nil then -- 718
			forResize = false -- 718
		end -- 718
		if not isActive() then -- 718
			return -- 719
		end -- 719
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 719
			transitionRevision = transitionRevision + 1 -- 722
			transitioning = false -- 723
		end -- 723
		catalogStatusView = nil -- 725
		settingsOverlay = nil -- 726
		cardRef = reference() -- 727
		neighborPages = {} -- 728
		mouthMask = reference() -- 729
		launchRef = reference() -- 730
		cableRef = reference() -- 731
		slotRef = reference() -- 732
		infoRef = reference() -- 733
		indexRef = reference() -- 734
		local safeContentWidth = App.safeArea.width - 40 -- 736
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 737
			300, -- 737
			math.floor(safeContentWidth * 0.42) -- 737
		) -- 737
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 738
		local ____createOpen_39 = createOpen -- 739
		if ____createOpen_39 then -- 739
			local ____opt_37 = createInputRef.current -- 739
			____createOpen_39 = (____opt_37 and ____opt_37.width) == expectedInputWidth -- 739
		end -- 739
		local keptInput = ____createOpen_39 and createInputRef.current or nil -- 739
		local restoreFocus = createInput.isFocused() -- 740
		if keptInput ~= nil then -- 740
			keptInput:removeFromParent(false) -- 741
		end -- 741
		if not keptInput then -- 741
			createInput.unmount() -- 743
			createInputRef = reference() -- 744
		end -- 744
		local createPanelRef = reference() -- 746
		host:removeAllChildren() -- 747
		host.scaleX = App.devicePixelRatio -- 748
		host.scaleY = App.devicePixelRatio -- 749
		local ____App_visualSize_42 = App.visualSize -- 750
		local width = ____App_visualSize_42.width -- 750
		local height = ____App_visualSize_42.height -- 750
		local safe = App.safeArea -- 751
		local left = safe.left -- 752
		local bottom = safe.bottom -- 753
		local usableWidth = safe.width -- 754
		local usableHeight = safe.height -- 755
		local wide = usableWidth >= 760 -- 756
		local compact = not wide and usableHeight < 700 -- 757
		local shortLandscape = wide and usableHeight < 500 -- 758
		local data = entries() -- 760
		index = normalizeFeedIndex(index, #data) -- 761
		local item = current() -- 762
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 763
		rememberCurrent() -- 766
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 767
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 768
		local infoHeight = 132 -- 769
		local bottomSpace = horizontal and 28 or math.max( -- 770
			48, -- 770
			math.min(80, usableHeight * 0.09) -- 770
		) -- 770
		local actionsY = bottom + bottomSpace -- 771
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 772
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 773
		local descriptionY = infoTop - 24 -- 774
		local headerHeight = 76 -- 777
		local indexSpace = 26 -- 778
		local availableHeight = horizontal and math.max(1, usableHeight - headerHeight - indexSpace) or bottom + usableHeight - 66 - (infoTop + 24) -- 779
		local coverScale = horizontal and math.min( -- 782
			1.278, -- 783
			math.max(1, usableWidth * 0.48 - 48) / 236, -- 783
			math.max(1, availableHeight - 24) / 308 -- 783
		) or math.max( -- 783
			0.4, -- 784
			math.min(1.278, (usableWidth - 52) * 0.9 / 236, (availableHeight - 48) * 0.9 / 308) -- 784
		) -- 784
		local coverWidth = 236 * coverScale -- 785
		local coverHeight = 308 * coverScale -- 786
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 787
		local coverY = (horizontal and bottom + indexSpace or infoTop + 24) + (availableHeight - coverHeight) / 2 -- 788
		local restCoverY = coverY + coverHeight / 2 -- 789
		local gestureHintY = bottom + 18 -- 790
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 792
		local canDelete = (item and item.kind) == "local" and not not item.workDir and not not item.fileName and options.deleteProject ~= nil -- 793
		local canManage = (item and item.kind) == "local" and (canShare or canSync or canDelete) -- 794
		local actionHeight = 44 -- 795
		local actionFontSize = math.floor(15 * mobileFontScale) -- 796
		local actionGap = 6 -- 797
		local actionWidth = math.min( -- 798
			106, -- 798
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 798
		) -- 798
		local pages = visibleFeedPages(index, #data, tab) -- 799
		local headerRenderOrder = 1000 -- 800
		local ____array_49 = __TS__SparseArrayNew( -- 800
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 802
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 803
		) -- 803
		__TS__SparseArrayPush( -- 803
			____array_49, -- 803
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 804
			{ -- 805
				tag = "mobile-feed-import", -- 805
				icon = "plus", -- 805
				text = zh and "导入作品包" or "Import package", -- 805
				run = function() return openPackage("add", nil, true) end -- 805
			}, -- 805
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 806
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 807
		) -- 807
		local settingsActions = {__TS__SparseArraySpread(____array_49)} -- 801
		local onShutdown = options.onShutdown -- 809
		if canShutdown and onShutdown then -- 809
			settingsActions[#settingsActions + 1] = { -- 810
				tag = "mobile-engine-shutdown", -- 811
				icon = "close", -- 811
				text = zh and "关闭引擎" or "Quit engine", -- 811
				run = function() -- 811
					if isActive() and host.visible and HttpServer.wsConnectionCount == 0 then -- 811
						onShutdown() -- 812
					end -- 812
				end -- 811
			} -- 811
		end -- 811
		local settingsRowHeight = math.max( -- 815
			26, -- 815
			math.min( -- 815
				48, -- 815
				math.floor((usableHeight - 76) / #settingsActions) -- 815
			) -- 815
		) -- 815
		local settingsHeight = 12 + #settingsActions * settingsRowHeight -- 816
		local function feedInputBlocked() -- 819
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 819
		end -- 819
		local ____toNode_111 = toNode -- 822
		local ____React_createElement_110 = React.createElement -- 822
		local ____array_109 = __TS__SparseArrayNew( -- 822
			"node", -- 822
			{ -- 822
				tag = "mobile-feed-scene", -- 822
				x = -width / 2, -- 822
				y = -height / 2, -- 822
				width = width, -- 822
				height = height, -- 822
				anchorX = 0, -- 822
				anchorY = 0, -- 822
				touchEnabled = true, -- 822
				onTapBegan = function() -- 822
					if feedInputBlocked() then -- 822
						return -- 833
					end -- 833
					cancelGuide() -- 834
					drag = Vec2.zero -- 835
					dragAxis = "none" -- 836
					dragSampleTime = App.runningTime -- 837
					dragVelocityX = 0 -- 838
					local ____opt_50 = cardRef.current -- 838
					if ____opt_50 ~= nil then -- 838
						____opt_50:stopAllActions() -- 839
					end -- 839
					local ____opt_52 = launchRef.current -- 839
					if ____opt_52 ~= nil then -- 839
						____opt_52:stopAllActions() -- 840
					end -- 840
					local ____opt_54 = slotRef.current -- 840
					if ____opt_54 ~= nil then -- 840
						____opt_54:stopAllActions() -- 841
					end -- 841
					local ____opt_56 = cableRef.current -- 841
					if ____opt_56 ~= nil then -- 841
						____opt_56:stopAllActions() -- 842
					end -- 842
					local ____opt_58 = launchRef.current -- 842
					dragStartX = (____opt_58 and ____opt_58.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 843
					local ____opt_60 = cardRef.current -- 843
					dragStartY = ____opt_60 and ____opt_60.y or 0 -- 844
					if indexRef.current then -- 844
						indexRef.current.opacity = 1 -- 845
					end -- 845
				end, -- 832
				onTapMoved = function(touch) -- 832
					if feedInputBlocked() then -- 832
						return -- 848
					end -- 848
					drag = drag:add(touch.delta) -- 849
					local elapsed = App.runningTime - dragSampleTime -- 850
					if elapsed > 0 then -- 850
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 851
					end -- 851
					dragSampleTime = App.runningTime -- 852
					if dragAxis == "none" and math.max( -- 852
						math.abs(drag.x), -- 853
						math.abs(drag.y) -- 853
					) >= 12 then -- 853
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 854
						if dragAxis == "vertical" then -- 854
							showNeighbors(true) -- 855
						end -- 855
						if dragAxis == "horizontal" and infoRef.current then -- 855
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 856
						end -- 856
					end -- 856
					if not preparing and not transitioning and cardRef.current then -- 856
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 859
						if dragAxis == "horizontal" and slotRef.current then -- 859
							local distance = drag.x + dragStartX / 0.3 -- 861
							local progress = math.max( -- 862
								0, -- 862
								math.min(1, -distance / 115) -- 862
							) -- 862
							slotRef.current.opacity = math.min(1, progress * 2) -- 863
							slotRef.current.x = left - 220 + progress * 190 -- 864
							if launchRef.current then -- 864
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 866
									distance * 0.3, -- 866
									42, -- 866
									math.max(0, width - 70 - coverX - coverWidth) -- 866
								)) -- 866
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 867
								local ____launchRef_current_63 = launchRef.current -- 868
								local ____temp_62 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 868
								launchRef.current.scaleY = ____temp_62 -- 868
								____launchRef_current_63.scaleX = ____temp_62 -- 868
								slotRef.current.y = launchRef.current.y - 140 -- 869
								local cable = cableRef.current -- 870
								if cable then -- 870
									local reach = math.max( -- 872
										0, -- 872
										math.min(1, distance / 115) -- 872
									) -- 872
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 873
									cable.opacity = reach -- 874
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 875
								end -- 875
							end -- 875
						end -- 875
						cardRef.current.position = offset -- 879
					end -- 879
				end, -- 847
				onTapEnded = function() -- 847
					if feedInputBlocked() then -- 847
						return -- 883
					end -- 883
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 884
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 884
						lastTapTime = -1 -- 886
						commit("remix") -- 887
						return -- 888
					end -- 888
					lastTapTime = isTap and App.runningTime or -1 -- 890
					local action = resolveFeedGesture( -- 891
						dragAxis == "horizontal" and drag.x or 0, -- 892
						dragAxis == "vertical" and drag.y or 0, -- 893
						usableWidth, -- 894
						usableHeight, -- 895
						false, -- 896
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 897
					) -- 897
					drag = Vec2.zero -- 899
					dragAxis = "none" -- 900
					if indexRef.current then -- 900
						indexRef.current.opacity = 1 -- 901
					end -- 901
					if action == "remix" then -- 901
						local cable = cableRef.current -- 903
						local card = launchRef.current -- 903
						local item = current() -- 903
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 903
							transitioning = "remix" -- 905
							transitionRevision = transitionRevision + 1 -- 906
							local revision = transitionRevision -- 906
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 907
							cable:perform(Spawn( -- 908
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 908
								Opacity(0.12, cable.opacity, 1) -- 908
							)) -- 908
							thread(function() -- 909
								sleep(0.24) -- 910
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 910
									return -- 911
								end -- 911
								App:vibrate(0.012) -- 912
								sleep(0.12) -- 913
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 913
									return -- 914
								end -- 914
								transitioning = false -- 915
								render() -- 916
								activate("remix", item) -- 917
							end) -- 909
							return -- 919
						end -- 919
					end -- 919
					if action ~= "play" then -- 919
						local duration = App.reducedMotion and 0 or 0.23 -- 923
						local slot = slotRef.current -- 924
						local launch = launchRef.current -- 925
						local info = infoRef.current -- 926
						local cable = cableRef.current -- 927
						if cable then -- 927
							cable:perform(Spawn( -- 928
								Opacity(duration, cable.opacity, 0), -- 928
								Move( -- 928
									duration, -- 928
									cable.position, -- 928
									Vec2(width + 8, cable.y), -- 928
									Ease.OutCubic -- 928
								) -- 928
							)) -- 928
						end -- 928
						if slot then -- 928
							slot:perform(Spawn( -- 930
								Opacity(duration, slot.opacity, 0), -- 931
								Move( -- 931
									duration, -- 931
									slot.position, -- 931
									Vec2(left - 220, slot.y), -- 931
									Ease.OutCubic -- 931
								) -- 931
							)) -- 931
						end -- 931
						if launch then -- 931
							launch:perform(Spawn( -- 934
								Move( -- 936
									duration, -- 936
									launch.position, -- 936
									Vec2(coverX + coverWidth / 2, restCoverY), -- 936
									Ease.OutCubic -- 936
								), -- 936
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 937
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 938
							)) -- 938
						end -- 938
						if info then -- 938
							info:perform(Opacity(duration, info.opacity, 1)) -- 941
						end -- 941
					end -- 941
					if action == "none" and cardRef.current then -- 941
						local card = cardRef.current -- 944
						showNeighbors(false) -- 945
						if card.y ~= 0 then -- 945
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 946
						end -- 946
					end -- 946
					commit(action) -- 948
				end, -- 882
				onMouseWheel = function(delta) -- 882
					if feedInputBlocked() then -- 882
						return -- 951
					end -- 951
					cancelGuide() -- 952
					commit(delta.y > 0 and "previous" or "next") -- 953
				end -- 950
			}, -- 950
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 950
			React.createElement( -- 950
				"node", -- 950
				{ -- 950
					order = 1, -- 950
					tag = "mobile-feed-slot", -- 950
					ref = slotRef, -- 950
					x = left - 220, -- 950
					y = coverY + (coverHeight - 280) / 2, -- 950
					opacity = 0 -- 950
				}, -- 950
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 950
			), -- 950
			React.createElement( -- 950
				"node", -- 950
				{ -- 950
					tag = "mobile-feed-remix-cable", -- 950
					ref = cableRef, -- 950
					x = width + 8, -- 950
					y = coverY + coverHeight / 2, -- 950
					opacity = 0, -- 950
					order = 3 -- 950
				}, -- 950
				React.createElement(RoundedSurface, { -- 950
					x = 0, -- 950
					y = -32, -- 950
					width = 16, -- 950
					height = 64, -- 950
					radius = 3, -- 950
					fillColor = 4280695863, -- 950
					borderWidth = goTheme.borderWidth, -- 950
					borderColor = 4285895812 -- 950
				}), -- 950
				React.createElement( -- 950
					"draw-node", -- 950
					{onMount = function(board) -- 950
						do -- 950
							local pin = 0 -- 963
							while pin < 8 do -- 963
								local lane = pin - 3.5 -- 964
								local y = lane * 7 -- 965
								local endY = lane * 14 -- 966
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 967
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 968
								board:drawPolyline( -- 969
									{ -- 969
										Vec2(10, y), -- 969
										Vec2(bend, y), -- 969
										Vec2( -- 969
											bend + math.abs(endY - y), -- 969
											endY -- 969
										), -- 969
										Vec2(width + 8, endY) -- 969
									}, -- 969
									1.15, -- 969
									copper, -- 969
									false -- 969
								) -- 969
								board:drawSegment( -- 970
									Vec2(-2, y), -- 970
									Vec2(8, y), -- 970
									1.9, -- 970
									Color(goTheme.brand) -- 970
								) -- 970
								local via = Vec2( -- 971
									bend + math.abs(endY - y), -- 971
									endY -- 971
								) -- 971
								board:drawDot(via, 2.6, copper) -- 972
								board:drawDot( -- 973
									via, -- 973
									1.1, -- 973
									Color(goTheme.panel) -- 973
								) -- 973
								pin = pin + 1 -- 963
							end -- 963
						end -- 963
					end} -- 962
				) -- 962
			) -- 962
		) -- 962
		local ____React_createElement_107 = React.createElement -- 962
		local ____array_106 = __TS__SparseArrayNew( -- 962
			"node", -- 962
			{visible = not projectIndexOpen, order = 2}, -- 962
			React.createElement( -- 962
				"node", -- 962
				{ -- 962
					order = 100, -- 962
					width = width, -- 962
					height = height, -- 962
					anchorX = 0, -- 962
					anchorY = 0, -- 962
					touchEnabled = true, -- 962
					swallowTouches = false, -- 962
					onTapFilter = function(touch) -- 962
						touch.enabled = false -- 987
						cancelGuide() -- 988
					end -- 986
				} -- 986
			) -- 986
		) -- 986
		local ____createOpen_81 -- 991
		if createOpen then -- 991
			____createOpen_81 = nil -- 991
		else -- 991
			local ____temp_80 -- 991
			if item ~= nil then -- 991
				local ____React_createElement_79 = React.createElement -- 991
				local ____temp_78 = { -- 991
					width = width, -- 991
					height = height, -- 991
					anchorX = 0, -- 991
					anchorY = 0, -- 991
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - headerHeight, radius = 0}) -- 991
				} -- 991
				local ____React_createElement_77 = React.createElement -- 991
				local ____temp_75 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 991
				local ____TS__ArrayMap_result_76 = __TS__ArrayMap( -- 1000
					pages, -- 1000
					function(____, page) -- 1000
						local entry = data[page.index + 1] -- 1001
						local activePage = page.offset == 0 -- 1002
						if not activePage then -- 1002
							return React.createElement( -- 1003
								"node", -- 1003
								{ -- 1003
									y = -page.offset * usableHeight, -- 1003
									visible = false, -- 1003
									onMount = function(node) -- 1003
										neighborPages[#neighborPages + 1] = node -- 1004
									end -- 1004
								}, -- 1004
								React.createElement(Cartridge, { -- 1004
									entry = entry, -- 1004
									x = coverX, -- 1004
									y = coverY, -- 1004
									width = coverWidth, -- 1004
									height = coverHeight -- 1004
								}) -- 1004
							) -- 1004
						end -- 1004
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 1008
						local authorRef = reference() -- 1009
						local ____React_createElement_73 = React.createElement -- 1009
						local ____React_createElement_result_72 = React.createElement( -- 1009
							"clip-node", -- 1009
							{stencil = React.createElement( -- 1009
								"node", -- 1009
								{ref = activePage and mouthMask or nil}, -- 1009
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 1009
							)}, -- 1009
							React.createElement( -- 1009
								"node", -- 1009
								{ -- 1009
									tag = activePage and "mobile-feed-cartridge" or nil, -- 1009
									ref = activePage and launchRef or nil, -- 1009
									x = coverX + coverWidth / 2, -- 1009
									y = coverY + coverHeight / 2, -- 1009
									width = coverWidth, -- 1009
									height = coverHeight, -- 1009
									anchorX = 0.5, -- 1009
									anchorY = 0.5 -- 1009
								}, -- 1009
								React.createElement(Cartridge, { -- 1009
									entry = entry, -- 1009
									x = 0, -- 1009
									y = 0, -- 1009
									width = coverWidth, -- 1009
									height = coverHeight -- 1009
								}) -- 1009
							) -- 1009
						) -- 1009
						local ____temp_64 -- 1026
						if #data > 0 then -- 1026
							____temp_64 = React.createElement( -- 1026
								"node", -- 1026
								{ -- 1026
									tag = activePage and "mobile-feed-index" or nil, -- 1026
									ref = activePage and indexRef or nil, -- 1026
									x = coverX + coverWidth / 2 - 40, -- 1026
									y = horizontal and coverY - indexSpace or infoTop + 28, -- 1026
									width = 80, -- 1026
									height = 24, -- 1026
									anchorX = 0, -- 1026
									anchorY = 0, -- 1026
									touchEnabled = activePage, -- 1026
									swallowTouches = true, -- 1026
									onMount = pressFeedback, -- 1026
									onTapped = openProjectIndex -- 1026
								}, -- 1026
								React.createElement( -- 1026
									"label", -- 1026
									{ -- 1026
										x = 40, -- 1026
										y = 12, -- 1026
										fontName = fontName, -- 1026
										fontSize = 10, -- 1026
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 1026
										color3 = goTheme.muted -- 1026
									} -- 1026
								) -- 1026
							) -- 1026
						else -- 1026
							____temp_64 = nil -- 1050
						end -- 1050
						local ____React_createElement_71 = React.createElement -- 1050
						local ____array_70 = __TS__SparseArrayNew( -- 1050
							"node", -- 1050
							{ref = activePage and infoRef or nil}, -- 1050
							React.createElement( -- 1050
								"label", -- 1050
								{ -- 1050
									tag = activePage and "mobile-feed-current-title" or nil, -- 1050
									x = infoX, -- 1050
									y = infoTop, -- 1050
									anchorX = 0, -- 1050
									fontName = goTheme.headingFont, -- 1050
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 1050
									text = conciseDescription( -- 1050
										displayTitle, -- 1059
										math.floor(infoWidth / 24) -- 1059
									), -- 1059
									textWidth = -1, -- 1059
									color3 = goTheme.text, -- 1059
									alignment = "Left" -- 1059
								} -- 1059
							), -- 1059
							React.createElement( -- 1059
								Description, -- 1064
								{ -- 1064
									text = entry.description or "", -- 1064
									x = infoX, -- 1064
									y = descriptionY, -- 1064
									width = infoWidth, -- 1064
									active = activePage, -- 1064
									onExpand = function(expanded, extraHeight) -- 1064
										if not activePage then -- 1064
											return -- 1071
										end -- 1071
										local offset = expanded and extraHeight or 0 -- 1072
										local duration = App.reducedMotion and 0 or 0.26 -- 1073
										local info = infoRef.current -- 1074
										local author = authorRef.current -- 1075
										local count = indexRef.current -- 1076
										local cart = launchRef.current -- 1077
										if info then -- 1077
											info:perform(Move( -- 1078
												duration, -- 1078
												info.position, -- 1078
												Vec2(0, offset), -- 1078
												Ease.OutCubic -- 1078
											)) -- 1078
										end -- 1078
										if author then -- 1078
											author:perform(Move( -- 1080
												duration, -- 1082
												author.position, -- 1083
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1084
												Ease.OutCubic -- 1085
											)) -- 1085
										end -- 1085
										if not horizontal then -- 1085
											restCoverY = coverY + coverHeight / 2 + offset -- 1089
											if cart then -- 1089
												cart:perform(Move( -- 1090
													duration, -- 1090
													cart.position, -- 1090
													Vec2(cart.x, restCoverY), -- 1090
													Ease.OutCubic -- 1090
												)) -- 1090
											end -- 1090
											if count then -- 1090
												count:perform(Move( -- 1091
													duration, -- 1091
													count.position, -- 1091
													Vec2(count.x, infoTop + 28 + offset), -- 1091
													Ease.OutCubic -- 1091
												)) -- 1091
											end -- 1091
										end -- 1091
									end -- 1070
								} -- 1070
							) -- 1070
						) -- 1070
						local ____React_createElement_69 = React.createElement -- 1070
						local ____temp_68 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 1070
						local ____temp_65 -- 1096
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1096
							____temp_65 = React.createElement( -- 1096
								"node", -- 1096
								nil, -- 1096
								React.createElement( -- 1096
									"draw-node", -- 1096
									{x = 13, y = 22}, -- 1096
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1096
								), -- 1096
								React.createElement("label", { -- 1096
									x = 13, -- 1096
									y = 22, -- 1096
									fontName = fontName, -- 1096
									fontSize = 13, -- 1096
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1096
									color3 = 16777215 -- 1096
								}), -- 1096
								React.createElement( -- 1096
									"label", -- 1096
									{ -- 1096
										x = 36, -- 1096
										y = 22, -- 1096
										anchorX = 0, -- 1096
										fontName = fontName, -- 1096
										fontSize = 14, -- 1096
										text = conciseDescription( -- 1096
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1104
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1104
										), -- 1104
										color3 = goTheme.text, -- 1104
										alignment = "Left" -- 1104
									} -- 1104
								) -- 1104
							) -- 1104
						else -- 1104
							____temp_65 = nil -- 1107
						end -- 1107
						local ____temp_66 -- 1108
						if activePage and canManage then -- 1108
							____temp_66 = React.createElement(MobileButton, { -- 1108
								tag = "mobile-feed-manage", -- 1108
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1108
								y = 0, -- 1108
								width = actionWidth, -- 1108
								height = actionHeight, -- 1108
								fontSize = actionFontSize, -- 1108
								text = zh and "管理" or "Manage", -- 1108
								disabled = preparing or transitioning ~= false, -- 1108
								onTapped = openManagement -- 1108
							}) -- 1108
						else -- 1108
							____temp_66 = nil -- 1112
						end -- 1112
						local ____temp_67 -- 1113
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1113
							____temp_67 = React.createElement( -- 1113
								MobileButton, -- 1114
								{ -- 1114
									tag = activePage and "mobile-feed-remix" or nil, -- 1114
									x = infoWidth - 2 * actionWidth - actionGap, -- 1114
									y = 0, -- 1114
									width = actionWidth, -- 1114
									height = actionHeight, -- 1114
									fontSize = actionFontSize, -- 1114
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1114
									disabled = not activePage or preparing or transitioning ~= false, -- 1114
									onTapped = function() return commit("remix") end -- 1114
								} -- 1114
							) -- 1114
						else -- 1114
							____temp_67 = nil -- 1125
						end -- 1125
						__TS__SparseArrayPush( -- 1125
							____array_70, -- 1125
							____React_createElement_69( -- 1125
								"node", -- 1125
								____temp_68, -- 1125
								____temp_65, -- 1125
								____temp_66, -- 1125
								____temp_67, -- 1125
								React.createElement( -- 1125
									MobileButton, -- 1126
									{ -- 1126
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1126
										x = infoWidth - actionWidth, -- 1126
										y = 0, -- 1126
										width = actionWidth, -- 1126
										height = actionHeight, -- 1126
										fontSize = actionFontSize, -- 1126
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1126
										primary = true, -- 1126
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1126
										onTapped = function() return commit("play") end -- 1126
									} -- 1126
								) -- 1126
							) -- 1126
						) -- 1126
						return ____React_createElement_73( -- 1010
							"node", -- 1010
							nil, -- 1010
							____React_createElement_result_72, -- 1010
							____temp_64, -- 1010
							____React_createElement_71(__TS__SparseArraySpread(____array_70)) -- 1010
						) -- 1010
					end -- 1000
				) -- 1000
				local ____temp_74 -- 1145
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1145
					____temp_74 = React.createElement("label", { -- 1145
						x = infoX, -- 1145
						y = gestureHintY, -- 1145
						anchorX = 0, -- 1145
						fontName = fontName, -- 1145
						fontSize = 11, -- 1145
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "方向键选择 · L2/R2 翻卡" or "D-pad: Select · L2/R2: Browse")), -- 1145
						textWidth = infoWidth, -- 1145
						alignment = "Left", -- 1145
						color3 = goTheme.muted -- 1145
					}) -- 1145
				else -- 1145
					____temp_74 = nil -- 1164
				end -- 1164
				____temp_80 = ____React_createElement_79( -- 991
					"clip-node", -- 991
					____temp_78, -- 991
					____React_createElement_77("node", ____temp_75, ____TS__ArrayMap_result_76, ____temp_74) -- 991
				) -- 991
			else -- 991
				____temp_80 = React.createElement( -- 1167
					"node", -- 1167
					nil, -- 1167
					React.createElement("label", { -- 1167
						x = left + usableWidth / 2, -- 1167
						y = bottom + usableHeight / 2 + 20, -- 1167
						fontName = fontName, -- 1167
						fontSize = 22, -- 1167
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1167
						color3 = goTheme.text -- 1167
					}), -- 1167
					React.createElement("label", { -- 1167
						x = left + usableWidth / 2, -- 1167
						y = bottom + usableHeight / 2 - 28, -- 1167
						fontName = fontName, -- 1167
						fontSize = 14, -- 1167
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1167
						textWidth = usableWidth - 48, -- 1167
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1167
					}) -- 1167
				) -- 1167
			end -- 1167
			____createOpen_81 = ____temp_80 -- 991
		end -- 991
		__TS__SparseArrayPush(____array_106, ____createOpen_81) -- 991
		local ____temp_82 -- 1188
		if not createOpen and item == nil and tab == "local" then -- 1188
			____temp_82 = React.createElement( -- 1188
				"node", -- 1188
				nil, -- 1188
				React.createElement(MobileButton, { -- 1188
					tag = "mobile-empty-new", -- 1188
					x = left + 20, -- 1188
					y = bottom + 24, -- 1188
					width = (usableWidth - 52) / 2, -- 1188
					text = zh and "新建作品" or "New game", -- 1188
					onTapped = openCreate -- 1188
				}), -- 1188
				React.createElement( -- 1188
					MobileButton, -- 1198
					{ -- 1198
						tag = "mobile-empty-import", -- 1198
						x = left + 32 + (usableWidth - 52) / 2, -- 1198
						y = bottom + 24, -- 1198
						width = (usableWidth - 52) / 2, -- 1198
						text = zh and "导入作品包" or "Import package", -- 1198
						fontSize = 15, -- 1198
						primary = true, -- 1198
						onTapped = function() return openPackage("add", nil, true) end -- 1198
					} -- 1198
				) -- 1198
			) -- 1198
		else -- 1198
			____temp_82 = nil -- 1209
		end -- 1209
		__TS__SparseArrayPush(____array_106, ____temp_82) -- 1209
		local ____temp_83 -- 1210
		if item == nil and tab == "discover" and syncDiscover then -- 1210
			____temp_83 = React.createElement( -- 1210
				MobileButton, -- 1211
				{ -- 1211
					tag = "mobile-feed-empty-index", -- 1211
					x = left + (usableWidth - 160) / 2, -- 1211
					y = bottom + 24, -- 1211
					width = 160, -- 1211
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1211
					onTapped = function() -- 1211
						if discoverError ~= "" then -- 1211
							refreshDiscover(true) -- 1217
						else -- 1217
							openProjectIndex() -- 1217
						end -- 1217
					end -- 1217
				} -- 1217
			) -- 1217
		else -- 1217
			____temp_83 = nil -- 1219
		end -- 1219
		__TS__SparseArrayPush(____array_106, ____temp_83) -- 1219
		local ____React_createElement_86 = React.createElement -- 1219
		local ____array_85 = __TS__SparseArrayNew( -- 1219
			"node", -- 1219
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1219
			React.createElement(RoundedSurface, { -- 1219
				x = 0, -- 1219
				y = bottom + usableHeight - headerHeight, -- 1219
				width = width, -- 1219
				height = height - bottom - usableHeight + headerHeight, -- 1219
				radius = 0, -- 1219
				fillColor = goTheme.backgroundTop -- 1219
			}), -- 1219
			React.createElement( -- 1219
				"node", -- 1219
				{ -- 1219
					tag = "mobile-feed-scene-toggle", -- 1219
					x = left + 20, -- 1219
					y = bottom + usableHeight - 58, -- 1219
					width = 140, -- 1219
					height = 40, -- 1219
					anchorX = 0, -- 1219
					anchorY = 0, -- 1219
					touchEnabled = not preparing and not transitioning, -- 1219
					swallowTouches = true, -- 1219
					onMount = pressFeedback, -- 1219
					onTapped = function() -- 1219
						____local = getLocalEntries() -- 1241
						setTab(tab == "local" and "discover" or "local") -- 1242
					end -- 1240
				}, -- 1240
				React.createElement( -- 1240
					"node", -- 1240
					{ref = swapRef, x = 8, y = 20}, -- 1240
					React.createElement(GoIcon, { -- 1240
						name = "swap", -- 1240
						x = -8, -- 1240
						y = -8, -- 1240
						size = 16, -- 1240
						color = goTheme.brand -- 1240
					}) -- 1240
				), -- 1240
				React.createElement("label", { -- 1240
					x = 27, -- 1240
					y = 20, -- 1240
					anchorX = 0, -- 1240
					fontName = goTheme.headingFont, -- 1240
					fontSize = 17, -- 1240
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1240
					color3 = goTheme.text, -- 1240
					alignment = "Left" -- 1240
				}), -- 1240
				React.createElement("label", { -- 1240
					x = zh and 76 or 104, -- 1240
					y = 20, -- 1240
					anchorX = 0, -- 1240
					fontName = fontName, -- 1240
					fontSize = 11, -- 1240
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1240
					color3 = goTheme.muted, -- 1240
					alignment = "Left" -- 1240
				}) -- 1240
			) -- 1240
		) -- 1240
		local ____options_createProject_84 -- 1269
		if options.createProject then -- 1269
			____options_createProject_84 = React.createElement(MobileNewButton, { -- 1269
				tag = "mobile-feed-create", -- 1269
				x = left + usableWidth - 140, -- 1269
				y = bottom + usableHeight - 54, -- 1269
				text = zh and "制造" or "Create", -- 1269
				onTapped = openCreate -- 1269
			}) -- 1269
		else -- 1269
			____options_createProject_84 = nil -- 1277
		end -- 1277
		__TS__SparseArrayPush( -- 1277
			____array_85, -- 1277
			____options_createProject_84, -- 1277
			React.createElement( -- 1277
				"node", -- 1277
				{ -- 1277
					onMount = pressFeedback, -- 1277
					tag = "mobile-feed-settings", -- 1277
					x = left + usableWidth - 52, -- 1277
					y = bottom + usableHeight - 56, -- 1277
					width = 36, -- 1277
					height = 36, -- 1277
					anchorX = 0, -- 1277
					anchorY = 0, -- 1277
					touchEnabled = not preparing and not transitioning, -- 1277
					swallowTouches = true, -- 1277
					onTapped = function() -- 1277
						cancelGuide() -- 1290
						if settingsOpen then -- 1290
							closeSettings() -- 1291
						else -- 1291
							openSettings() -- 1292
						end -- 1292
					end -- 1289
				}, -- 1289
				React.createElement( -- 1289
					"node", -- 1289
					{ref = gearRef, x = 18, y = 18}, -- 1289
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1289
				) -- 1289
			) -- 1289
		) -- 1289
		__TS__SparseArrayPush( -- 1289
			____array_106, -- 1289
			____React_createElement_86(__TS__SparseArraySpread(____array_85)) -- 1289
		) -- 1289
		local ____temp_88 -- 1305
		if managementOpen and not deleteConfirmation and canManage and item then -- 1305
			____temp_88 = (function() -- 1305
				local menuWidth = math.min(208, infoWidth) -- 1306
				local ____array_87 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1306
					tag = "mobile-feed-share", -- 1308
					text = zh and "分享作品" or "Share game", -- 1308
					action = function() -- 1308
						closeManagement() -- 1308
						openPackage("share") -- 1308
					end -- 1308
				}}) or ({}))) -- 1308
				__TS__SparseArrayPush( -- 1308
					____array_87, -- 1308
					table.unpack(canSync and ({{ -- 1309
						tag = "mobile-feed-sync", -- 1309
						text = zh and "同步上游" or "Sync upstream", -- 1309
						action = function() -- 1309
							managementOpen = false -- 1309
							synchronize(item, false) -- 1309
						end -- 1309
					}}) or ({})) -- 1309
				) -- 1309
				local actions = {__TS__SparseArraySpread(____array_87)} -- 1307
				if canDelete then -- 1307
					actions[#actions + 1] = { -- 1311
						tag = "mobile-feed-delete", -- 1311
						text = zh and "删除作品" or "Delete game", -- 1311
						action = function() -- 1312
							deleteConfirmation = item -- 1312
							render() -- 1312
						end -- 1312
					} -- 1312
				end -- 1312
				local menuPadding = 12 -- 1313
				local actionGap = 8 -- 1314
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1315
				return React.createElement( -- 1316
					"node", -- 1316
					{ -- 1316
						tag = "mobile-feed-management-menu", -- 1316
						order = 1500, -- 1316
						renderOrder = 1500, -- 1316
						renderGroup = true, -- 1316
						width = width, -- 1316
						height = height, -- 1316
						anchorX = 0, -- 1316
						anchorY = 0, -- 1316
						touchEnabled = true, -- 1316
						swallowTouches = true, -- 1316
						onTapped = closeManagement -- 1316
					}, -- 1316
					React.createElement( -- 1316
						"draw-node", -- 1316
						{x = width / 2, y = height / 2}, -- 1316
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1316
					), -- 1316
					React.createElement( -- 1316
						"node", -- 1316
						{ -- 1316
							x = infoX + infoWidth - menuWidth, -- 1316
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1316
							width = menuWidth, -- 1316
							height = menuHeight, -- 1316
							anchorX = 0, -- 1316
							anchorY = 0, -- 1316
							touchEnabled = true, -- 1316
							swallowTouches = true -- 1316
						}, -- 1316
						React.createElement( -- 1316
							"draw-node", -- 1316
							{renderOrder = 1}, -- 1316
							React.createElement( -- 1316
								"polygon-shape", -- 1316
								{ -- 1316
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1316
									fillColor = colors.panelRaised, -- 1316
									borderWidth = goTheme.borderWidth / 2, -- 1316
									borderColor = colors.border -- 1316
								} -- 1316
							) -- 1316
						), -- 1316
						__TS__ArrayMap( -- 1322
							actions, -- 1322
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1322
								key = action.tag, -- 1322
								tag = action.tag, -- 1322
								x = menuPadding, -- 1322
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1322
								width = menuWidth - menuPadding * 2, -- 1322
								text = action.text, -- 1322
								fontSize = 15, -- 1322
								danger = action.tag == "mobile-feed-delete", -- 1322
								onTapped = action.action -- 1322
							}) end -- 1322
						) -- 1322
					) -- 1322
				) -- 1322
			end)() -- 1305
		else -- 1305
			____temp_88 = nil -- 1327
		end -- 1327
		__TS__SparseArrayPush(____array_106, ____temp_88) -- 1327
		local ____temp_89 -- 1328
		if deleteConfirmation and managementOpen then -- 1328
			____temp_89 = (function() -- 1328
				local panelWidth = math.min(400, usableWidth - 24) -- 1329
				local panelHeight = 166 -- 1330
				local buttonWidth = (panelWidth - 52) / 2 -- 1331
				return React.createElement( -- 1332
					"node", -- 1332
					{ -- 1332
						tag = "mobile-feed-delete-confirmation", -- 1332
						order = 2000, -- 1332
						renderOrder = 2000, -- 1332
						renderGroup = true, -- 1332
						width = width, -- 1332
						height = height, -- 1332
						anchorX = 0, -- 1332
						anchorY = 0, -- 1332
						touchEnabled = true, -- 1332
						swallowTouches = true, -- 1332
						onTapped = function() -- 1332
						end -- 1333
					}, -- 1333
					React.createElement( -- 1333
						"draw-node", -- 1333
						nil, -- 1333
						React.createElement("rect-shape", { -- 1333
							centerX = width / 2, -- 1333
							centerY = height / 2, -- 1333
							width = width, -- 1333
							height = height, -- 1333
							fillColor = 3490318859 -- 1333
						}) -- 1333
					), -- 1333
					React.createElement( -- 1333
						"node", -- 1333
						{x = left + (usableWidth - panelWidth) / 2, y = bottom + (usableHeight - panelHeight) / 2, anchorX = 0, anchorY = 0}, -- 1333
						React.createElement(RoundedSurface, { -- 1333
							width = panelWidth, -- 1333
							height = panelHeight, -- 1333
							radius = 16, -- 1333
							fillColor = goTheme.panel, -- 1333
							renderOrder = 1 -- 1333
						}), -- 1333
						React.createElement("label", { -- 1333
							x = 20, -- 1333
							y = 128, -- 1333
							anchorX = 0, -- 1333
							fontName = fontName, -- 1333
							fontSize = 19, -- 1333
							color3 = goTheme.text, -- 1333
							text = zh and "删除本地作品？" or "Delete local game?", -- 1333
							renderOrder = 2 -- 1333
						}), -- 1333
						React.createElement( -- 1333
							"label", -- 1333
							{ -- 1333
								x = 20, -- 1333
								y = 94, -- 1333
								anchorX = 0, -- 1333
								fontName = fontName, -- 1333
								fontSize = 14, -- 1333
								textWidth = panelWidth - 40, -- 1333
								color3 = deleteFailed and goTheme.danger or goTheme.muted, -- 1333
								text = deleteFailed and (zh and "删除失败，请重试。" or "Could not delete the game. Try again.") or conciseDescription(deleteConfirmation.title, 48), -- 1333
								renderOrder = 2 -- 1333
							} -- 1333
						), -- 1333
						React.createElement(OverlayActionButton, { -- 1333
							tag = "mobile-feed-delete-cancel", -- 1333
							x = 20, -- 1333
							width = buttonWidth, -- 1333
							text = zh and "取消" or "Cancel", -- 1333
							onTapped = cancelDelete -- 1333
						}), -- 1333
						React.createElement(OverlayActionButton, { -- 1333
							tag = "mobile-feed-delete-accept", -- 1333
							x = 32 + buttonWidth, -- 1333
							width = buttonWidth, -- 1333
							text = zh and "删除" or "Delete", -- 1333
							danger = true, -- 1333
							onTapped = confirmDelete -- 1333
						}) -- 1333
					) -- 1333
				) -- 1333
			end)() -- 1328
		else -- 1328
			____temp_89 = nil -- 1348
		end -- 1348
		__TS__SparseArrayPush(____array_106, ____temp_89) -- 1348
		local ____syncConfirmation_90 -- 1349
		if syncConfirmation then -- 1349
			____syncConfirmation_90 = React.createElement( -- 1349
				"node", -- 1349
				{ -- 1349
					tag = "mobile-feed-sync-confirmation", -- 1349
					order = 2000, -- 1349
					renderOrder = 2000, -- 1349
					renderGroup = true, -- 1349
					width = width, -- 1349
					height = height, -- 1349
					anchorX = 0, -- 1349
					anchorY = 0, -- 1349
					touchEnabled = true, -- 1349
					swallowTouches = true, -- 1349
					onTapped = function() -- 1349
					end -- 1350
				}, -- 1350
				React.createElement( -- 1350
					"draw-node", -- 1350
					nil, -- 1350
					React.createElement("rect-shape", { -- 1350
						centerX = width / 2, -- 1350
						centerY = height / 2, -- 1350
						width = width, -- 1350
						height = height, -- 1350
						fillColor = 3490318859 -- 1350
					}) -- 1350
				), -- 1350
				React.createElement( -- 1350
					"node", -- 1350
					{ -- 1350
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1350
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1350
						width = math.min(440, usableWidth - 24), -- 1350
						height = math.min(310, usableHeight - 24), -- 1350
						anchorX = 0, -- 1350
						anchorY = 0 -- 1350
					}, -- 1350
					React.createElement( -- 1350
						"draw-node", -- 1350
						{renderOrder = 1}, -- 1350
						React.createElement( -- 1350
							"polygon-shape", -- 1350
							{ -- 1350
								verts = roundedRectVerts( -- 1350
									math.min(440, usableWidth - 24), -- 1354
									math.min(310, usableHeight - 24), -- 1354
									24 -- 1354
								), -- 1354
								fillColor = goTheme.panel, -- 1354
								borderWidth = goTheme.borderWidth / 2, -- 1354
								borderColor = goTheme.border -- 1354
							} -- 1354
						) -- 1354
					), -- 1354
					React.createElement( -- 1354
						"label", -- 1354
						{ -- 1354
							x = 20, -- 1354
							y = math.min(310, usableHeight - 24) - 32, -- 1354
							anchorX = 0, -- 1354
							fontName = fontName, -- 1354
							fontSize = 20, -- 1354
							color3 = goTheme.text, -- 1354
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1354
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1354
							alignment = "Left", -- 1354
							renderOrder = 2 -- 1354
						} -- 1354
					), -- 1354
					React.createElement( -- 1354
						"label", -- 1354
						{ -- 1354
							x = 20, -- 1354
							y = math.min(310, usableHeight - 24) - 82, -- 1354
							anchorX = 0, -- 1354
							fontName = fontName, -- 1354
							fontSize = 13, -- 1354
							color3 = goTheme.muted, -- 1354
							text = conciseDescription(syncFailure, 90), -- 1354
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1354
							alignment = "Left", -- 1354
							renderOrder = 2 -- 1354
						} -- 1354
					), -- 1354
					React.createElement( -- 1354
						"label", -- 1354
						{ -- 1354
							x = 20, -- 1354
							y = math.min(310, usableHeight - 24) - 158, -- 1354
							anchorX = 0, -- 1354
							fontName = fontName, -- 1354
							fontSize = 14, -- 1354
							color3 = goTheme.danger, -- 1354
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1354
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1354
							alignment = "Left", -- 1354
							renderOrder = 2 -- 1354
						} -- 1354
					), -- 1354
					React.createElement( -- 1354
						OverlayActionButton, -- 1363
						{ -- 1363
							tag = "mobile-feed-sync-cancel", -- 1363
							x = 20, -- 1363
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1363
							text = zh and "保留本地" or "Keep local", -- 1363
							onTapped = dismissSyncConfirmation -- 1363
						} -- 1363
					), -- 1363
					React.createElement( -- 1363
						OverlayActionButton, -- 1365
						{ -- 1365
							tag = "mobile-feed-sync-force", -- 1365
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1365
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1365
							text = zh and "强制同步" or "Force sync", -- 1365
							danger = true, -- 1365
							onTapped = function() -- 1365
								if syncConfirmation then -- 1365
									synchronize(syncConfirmation, true) -- 1366
								end -- 1366
							end -- 1366
						} -- 1366
					) -- 1366
				) -- 1366
			) -- 1366
		else -- 1366
			____syncConfirmation_90 = nil -- 1368
		end -- 1368
		__TS__SparseArrayPush(____array_106, ____syncConfirmation_90) -- 1368
		local ____preparing_97 -- 1369
		if preparing then -- 1369
			local ____React_createElement_96 = React.createElement -- 1369
			local ____array_95 = __TS__SparseArrayNew( -- 1369
				"node", -- 1369
				{ -- 1369
					tag = "mobile-feed-download", -- 1369
					order = 2000, -- 1369
					width = width, -- 1369
					height = height, -- 1369
					anchorX = 0, -- 1369
					anchorY = 0, -- 1369
					touchEnabled = true, -- 1369
					swallowTouches = true -- 1369
				}, -- 1369
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1369
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1369
				React.createElement("label", { -- 1369
					x = width / 2, -- 1369
					y = height / 2 + 12, -- 1369
					fontName = fontName, -- 1369
					fontSize = 16, -- 1369
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1369
					color3 = goTheme.text -- 1369
				}) -- 1369
			) -- 1369
			local ____React_createElement_94 = React.createElement -- 1369
			local ____temp_92 = {tag = "mobile-feed-download-track"} -- 1369
			local ____React_createElement_result_93 = React.createElement(RoundedSurface, { -- 1369
				x = width / 2 - 100, -- 1369
				y = height / 2 - 24, -- 1369
				width = 200, -- 1369
				height = 5, -- 1369
				radius = 2.5, -- 1369
				fillColor = goTheme.border -- 1369
			}) -- 1369
			local ____temp_91 -- 1391
			if prepareProgress > 0 then -- 1391
				____temp_91 = React.createElement(RoundedSurface, { -- 1391
					x = width / 2 - 100, -- 1391
					y = height / 2 - 24, -- 1391
					width = 200 * prepareProgress, -- 1391
					height = 5, -- 1391
					radius = 2.5, -- 1391
					fillColor = goTheme.brand -- 1391
				}) -- 1391
			else -- 1391
				____temp_91 = nil -- 1400
			end -- 1400
			__TS__SparseArrayPush( -- 1400
				____array_95, -- 1400
				____React_createElement_94("node", ____temp_92, ____React_createElement_result_93, ____temp_91), -- 1400
				React.createElement( -- 1400
					"label", -- 1400
					{ -- 1400
						tag = "mobile-feed-download-percent", -- 1400
						x = width / 2, -- 1400
						y = height / 2 - 55, -- 1400
						fontName = fontName, -- 1400
						fontSize = 12, -- 1400
						text = fitDownloadProgress( -- 1400
							(((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1400
							usableWidth - 64 -- 1408
						), -- 1408
						textWidth = -1, -- 1408
						color3 = goTheme.muted -- 1408
					} -- 1408
				), -- 1408
				React.createElement(MobileButton, { -- 1408
					tag = "mobile-feed-download-cancel", -- 1408
					x = width / 2 - 52, -- 1408
					y = height / 2 - 116, -- 1408
					width = 104, -- 1408
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1408
					danger = true, -- 1408
					disabled = prepareCanceled, -- 1408
					onTapped = cancelPrepare -- 1408
				}) -- 1408
			) -- 1408
			____preparing_97 = ____React_createElement_96(__TS__SparseArraySpread(____array_95)) -- 1369
		else -- 1369
			____preparing_97 = nil -- 1416
		end -- 1416
		__TS__SparseArrayPush(____array_106, ____preparing_97) -- 1416
		local ____createOpen_105 -- 1417
		if createOpen then -- 1417
			____createOpen_105 = (function() -- 1418
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1419
				local sheetWidth = usableWidth -- 1420
				local contentWidth = sheetWidth - 40 -- 1421
				local actionGap = 12 -- 1422
				local actionsWidth = shortLandscape and math.min( -- 1423
					300, -- 1423
					math.floor(contentWidth * 0.42) -- 1423
				) or contentWidth -- 1423
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1424
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1425
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1426
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1427
				local ____React_createElement_104 = React.createElement -- 1427
				local ____array_103 = __TS__SparseArrayNew( -- 1427
					"node", -- 1427
					{ -- 1427
						tag = "mobile-project-create-sheet", -- 1427
						order = 10000, -- 1427
						width = width, -- 1427
						height = height, -- 1427
						anchorX = 0, -- 1427
						anchorY = 0, -- 1427
						touchEnabled = true, -- 1427
						swallowTouches = true -- 1427
					}, -- 1427
					React.createElement( -- 1427
						"node", -- 1427
						{ -- 1427
							tag = "mobile-project-create-focus-observer", -- 1427
							order = 1000, -- 1427
							width = width, -- 1427
							height = height, -- 1427
							anchorX = 0, -- 1427
							anchorY = 0, -- 1427
							touchEnabled = true, -- 1427
							swallowTouches = false, -- 1427
							swallowMouseWheel = false, -- 1427
							onTapFilter = function(touch) -- 1427
								touch.enabled = false -- 1450
								if not canEditCreate() then -- 1450
									return -- 1451
								end -- 1451
								local input = createInputRef.current -- 1452
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1453
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1454
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1455
								if not inside then -- 1455
									blurCreateInput() -- 1456
								end -- 1456
							end -- 1449
						} -- 1449
					), -- 1449
					React.createElement( -- 1449
						"draw-node", -- 1449
						{ -- 1449
							tag = "mobile-project-create-backdrop", -- 1449
							order = 0, -- 1449
							renderOrder = 0, -- 1449
							x = width / 2, -- 1449
							y = height / 2 -- 1449
						}, -- 1449
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1449
					) -- 1449
				) -- 1449
				local ____React_createElement_102 = React.createElement -- 1449
				local ____array_101 = __TS__SparseArrayNew( -- 1449
					"node", -- 1449
					{ -- 1449
						ref = createPanelRef, -- 1449
						order = 10, -- 1449
						renderOrder = 10, -- 1449
						x = left, -- 1449
						y = bottom, -- 1449
						width = sheetWidth, -- 1449
						height = sheetHeight, -- 1449
						anchorX = 0, -- 1449
						anchorY = 0, -- 1449
						touchEnabled = true, -- 1449
						swallowTouches = true -- 1449
					}, -- 1449
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1449
					React.createElement("label", { -- 1449
						x = 20, -- 1449
						y = sheetHeight - 24, -- 1449
						anchorX = 0, -- 1449
						anchorY = 1, -- 1449
						fontName = fontName, -- 1449
						fontSize = 22, -- 1449
						text = zh and "新建项目" or "New project", -- 1449
						color3 = goTheme.text, -- 1449
						alignment = "Left" -- 1449
					}), -- 1449
					__TS__ArrayMap( -- 1493
						{"typescript", "lua"}, -- 1493
						function(____, language, i) return React.createElement( -- 1493
							MobileChoiceButton, -- 1494
							{ -- 1494
								tag = "mobile-project-create-language-" .. language, -- 1494
								x = 20 + i * 144, -- 1494
								y = sheetHeight - 98, -- 1494
								width = language == "lua" and 84 or 132, -- 1494
								text = language == "lua" and "Lua" or "TypeScript", -- 1494
								selected = createLanguage == language, -- 1494
								renderOrder = 10, -- 1494
								onTapped = function() -- 1494
									if not canEditCreate() then -- 1494
										return -- 1503
									end -- 1503
									blurCreateInput() -- 1504
									createLanguage = language -- 1505
									render() -- 1506
								end -- 1502
							} -- 1502
						) end -- 1502
					), -- 1502
					React.createElement("label", { -- 1502
						x = 20, -- 1502
						y = sheetHeight - 110, -- 1502
						anchorX = 0, -- 1502
						anchorY = 1, -- 1502
						fontName = fontName, -- 1502
						fontSize = 14, -- 1502
						text = zh and "项目名称" or "Project name", -- 1502
						color3 = goTheme.muted, -- 1502
						alignment = "Left" -- 1502
					}) -- 1502
				) -- 1502
				local ____keptInput_100 -- 1521
				if keptInput then -- 1521
					____keptInput_100 = nil -- 1521
				else -- 1521
					____keptInput_100 = React.createElement("node", { -- 1521
						tag = "mobile-project-create-input", -- 1521
						ref = createInputRef, -- 1521
						renderOrder = 10, -- 1521
						x = 20, -- 1521
						y = sheetHeight - createInputTop - createInputHeight, -- 1521
						width = inputWidth, -- 1521
						height = createInputHeight, -- 1521
						anchorX = 0, -- 1521
						anchorY = 0, -- 1521
						onMount = createInput.mount -- 1521
					}) -- 1521
				end -- 1521
				__TS__SparseArrayPush( -- 1521
					____array_101, -- 1521
					____keptInput_100, -- 1521
					React.createElement("label", { -- 1521
						tag = "mobile-project-create-error", -- 1521
						x = 20, -- 1521
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1521
						anchorX = 0, -- 1521
						anchorY = 1, -- 1521
						fontName = fontName, -- 1521
						fontSize = 12, -- 1521
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1521
						textWidth = inputWidth, -- 1521
						alignment = "Left", -- 1521
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1521
					}), -- 1521
					React.createElement(MobileButton, { -- 1521
						tag = "mobile-project-create-cancel", -- 1521
						x = actionX, -- 1521
						y = actionY, -- 1521
						width = cancelWidth, -- 1521
						text = zh and "取消" or "Cancel", -- 1521
						renderOrder = 10, -- 1521
						onTapped = closeCreate -- 1521
					}), -- 1521
					React.createElement( -- 1521
						MobileButton, -- 1563
						{ -- 1563
							tag = "mobile-project-create-submit", -- 1563
							x = actionX + cancelWidth + actionGap, -- 1563
							y = actionY, -- 1563
							width = actionsWidth - cancelWidth - actionGap, -- 1563
							text = zh and "开始制造" or "Start creating", -- 1563
							primary = true, -- 1563
							renderOrder = 10, -- 1563
							onTapped = function() -- 1563
								if not dismissedCreateComposition then -- 1563
									submitCreate() -- 1572
								end -- 1572
								dismissedCreateComposition = false -- 1573
							end -- 1571
						} -- 1571
					) -- 1571
				) -- 1571
				__TS__SparseArrayPush( -- 1571
					____array_103, -- 1571
					____React_createElement_102(__TS__SparseArraySpread(____array_101)) -- 1571
				) -- 1571
				return ____React_createElement_104(__TS__SparseArraySpread(____array_103)) -- 1428
			end)() -- 1418
		else -- 1418
			____createOpen_105 = nil -- 1580
		end -- 1580
		__TS__SparseArrayPush(____array_106, ____createOpen_105) -- 1580
		__TS__SparseArrayPush( -- 1580
			____array_109, -- 1580
			____React_createElement_107(__TS__SparseArraySpread(____array_106)) -- 1580
		) -- 1580
		local ____projectIndexOpen_108 -- 1582
		if projectIndexOpen then -- 1582
			____projectIndexOpen_108 = React.createElement( -- 1582
				ProjectIndex, -- 1583
				{ -- 1583
					entries = entries(), -- 1583
					sortCache = indexSortCaches[tab], -- 1583
					kind = tab, -- 1583
					current = current(), -- 1583
					x = left, -- 1583
					y = bottom, -- 1583
					width = usableWidth, -- 1583
					height = usableHeight, -- 1583
					zh = zh, -- 1583
					discoverEmptyTitle = discoverEmptyTitle, -- 1583
					refreshing = catalogSyncing, -- 1583
					refreshStatus = catalogStatus, -- 1583
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1583
					onStatusReady = function(____, update) -- 1583
						catalogStatusView = update -- 1598
					end, -- 1597
					onClose = function() -- 1597
						projectIndexOpen = false -- 1601
						render() -- 1602
					end, -- 1600
					onSelect = function(____, entry) -- 1600
						projectIndexOpen = false -- 1605
						local location = resolveFeedLocation(____local, discover, entry) -- 1606
						tab = location.tab -- 1607
						index = location.index -- 1608
						render() -- 1609
					end -- 1604
				} -- 1604
			) -- 1604
		else -- 1604
			____projectIndexOpen_108 = nil -- 1612
		end -- 1612
		__TS__SparseArrayPush(____array_109, ____projectIndexOpen_108) -- 1612
		local scene = ____toNode_111(____React_createElement_110(__TS__SparseArraySpread(____array_109))) -- 822
		if scene ~= nil then -- 822
			host:addChild(scene) -- 1615
		end -- 1615
		mountSettings = function() -- 1616
			local header = headerRef.current -- 1617
			if not header then -- 1617
				return -- 1618
			end -- 1618
			local overlay = toNode(React.createElement( -- 1619
				"node", -- 1619
				{order = 1}, -- 1619
				React.createElement( -- 1619
					"node", -- 1619
					{ -- 1619
						width = width, -- 1619
						height = height, -- 1619
						anchorX = 0, -- 1619
						anchorY = 0, -- 1619
						touchEnabled = true, -- 1619
						swallowTouches = true, -- 1619
						onTapped = function() return closeSettings() end -- 1619
					} -- 1619
				), -- 1619
				React.createElement( -- 1619
					"node", -- 1619
					{ -- 1619
						ref = menuRef, -- 1619
						tag = "mobile-feed-settings-menu", -- 1619
						x = left + usableWidth - 20, -- 1619
						y = bottom + usableHeight - 64, -- 1619
						width = 174, -- 1619
						height = settingsHeight, -- 1619
						anchorX = 1, -- 1619
						anchorY = 1, -- 1619
						onMount = function(node) return node:perform(Spawn( -- 1619
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1641
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1642
						)) end -- 1642
					}, -- 1642
					React.createElement(RoundedSurface, { -- 1642
						width = 174, -- 1642
						height = settingsHeight, -- 1642
						radius = 12, -- 1642
						fillColor = goTheme.panel, -- 1642
						borderWidth = goTheme.borderWidth, -- 1642
						borderColor = goTheme.border, -- 1642
						shadow = true -- 1642
					}), -- 1642
					__TS__ArrayMap( -- 1656
						settingsActions, -- 1656
						function(____, action, i) return React.createElement( -- 1656
							"node", -- 1656
							{ -- 1656
								tag = action.tag, -- 1656
								x = 6, -- 1656
								y = settingsHeight - settingsRowHeight * (i + 1), -- 1656
								width = 162, -- 1656
								height = settingsRowHeight - 6, -- 1656
								anchorX = 0, -- 1656
								anchorY = 0, -- 1656
								touchEnabled = true, -- 1656
								swallowTouches = true, -- 1656
								onMount = pressFeedback, -- 1656
								onTapped = function() -- 1656
									closeSettings(true) -- 1661
									action.run() -- 1662
								end -- 1660
							}, -- 1660
							React.createElement(GoIcon, {name = action.icon, x = 10, y = (settingsRowHeight - 24) / 2, size = 18}), -- 1660
							React.createElement("label", { -- 1660
								x = 38, -- 1660
								y = (settingsRowHeight - 6) / 2, -- 1660
								anchorX = 0, -- 1660
								fontName = fontName, -- 1660
								fontSize = 13, -- 1660
								text = action.text, -- 1660
								color3 = goTheme.text, -- 1660
								alignment = "Left" -- 1660
							}) -- 1660
						) end -- 1660
					) -- 1660
				) -- 1660
			)) -- 1660
			if overlay then -- 1660
				settingsOverlay = overlay -- 1672
				header:addChild(overlay) -- 1673
				local ____opt_112 = gearRef.current -- 1673
				if ____opt_112 ~= nil then -- 1673
					____opt_112:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1674
				end -- 1674
			end -- 1674
		end -- 1616
		if settingsOpen then -- 1616
			mountSettings() -- 1677
		end -- 1677
		if keptInput and createPanelRef.current then -- 1677
			keptInput.position = Vec2( -- 1679
				20, -- 1679
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1679
			) -- 1679
			createPanelRef.current:addChild(keptInput) -- 1680
		end -- 1680
		createInput.refresh() -- 1682
		if restoreFocus and not keptInput and createOpen then -- 1682
			createInput.focus(false) -- 1683
		end -- 1683
	end -- 718
	local function canBrowseWithGamepad() -- 1686
		return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning -- 1686
	end -- 1686
	local previousTrigger = false -- 1688
	local nextTrigger = false -- 1689
	attachGamepad( -- 1690
		host, -- 1690
		{ -- 1690
			initialTag = "mobile-feed-play", -- 1691
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1692
			onActive = function() -- 1693
				gamepadUsed = true -- 1694
				cancelGuide() -- 1695
				render() -- 1696
			end, -- 1693
			onDirectionEdge = function(button) -- 1698
				if not canBrowseWithGamepad() then -- 1698
					return -- 1699
				end -- 1699
				if button == "dpup" then -- 1699
					commit("previous") -- 1700
				elseif button == "dpdown" then -- 1700
					commit("next") -- 1701
				end -- 1701
			end, -- 1698
			onAxis = function(axis, value) -- 1703
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1703
					return -- 1704
				end -- 1704
				local previous = axis == "lefttrigger" -- 1705
				local ____previous_114 -- 1706
				if previous then -- 1706
					____previous_114 = previousTrigger -- 1706
				else -- 1706
					____previous_114 = nextTrigger -- 1706
				end -- 1706
				local held = ____previous_114 -- 1706
				local pressed = value >= (held and 0.35 or 0.6) -- 1707
				if previous then -- 1707
					previousTrigger = pressed -- 1708
				else -- 1708
					nextTrigger = pressed -- 1709
				end -- 1709
				if pressed and not held and canBrowseWithGamepad() then -- 1709
					commit(previous and "previous" or "next") -- 1711
				end -- 1711
			end, -- 1703
			onScroll = function(amount) -- 1714
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1714
					local ____opt_115 = findGamepadNode(host, "mobile-feed-description") -- 1714
					if ____opt_115 ~= nil then -- 1714
						____opt_115:emit("GamepadScroll", amount) -- 1716
					end -- 1716
				end -- 1716
			end, -- 1714
			onBack = function() -- 1719
				if preparing then -- 1719
					cancelPrepare() -- 1720
				elseif deleteConfirmation and managementOpen then -- 1720
					cancelDelete() -- 1721
				elseif managementOpen then -- 1721
					closeManagement() -- 1722
				elseif syncConfirmation then -- 1722
					dismissSyncConfirmation() -- 1723
				elseif projectIndexOpen then -- 1723
					projectIndexOpen = false -- 1724
					render() -- 1724
				elseif createInput.isFocused() then -- 1724
					blurCreateInput() -- 1725
				elseif createOpen then -- 1725
					closeCreate() -- 1726
				elseif settingsOpen then -- 1726
					closeSettings() -- 1727
				end -- 1727
			end, -- 1719
			onActivate = function(target) -- 1729
				if target.tag == "mobile-project-create-input" then -- 1729
					target:emit("GamepadActivate") -- 1730
				else -- 1730
					if createInput.isComposing() then -- 1730
						blurCreateInput() -- 1733
						return -- 1734
					end -- 1734
					blurCreateInput() -- 1736
					dismissedCreateComposition = false -- 1737
					target:emit("Tapped") -- 1738
				end -- 1738
			end, -- 1729
			onButton = function(button) -- 1741
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1741
					return false -- 1742
				end -- 1742
				repeat -- 1742
					local ____switch275 = button -- 1742
					local ____cond275 = ____switch275 == "leftshoulder" -- 1742
					if ____cond275 then -- 1742
						setTab("discover") -- 1745
						return true -- 1746
					end -- 1746
					____cond275 = ____cond275 or ____switch275 == "rightshoulder" -- 1746
					if ____cond275 then -- 1746
						setTab("local") -- 1748
						return true -- 1749
					end -- 1749
					____cond275 = ____cond275 or ____switch275 == "back" -- 1749
					if ____cond275 then -- 1749
						openSettings() -- 1751
						return true -- 1752
					end -- 1752
					____cond275 = ____cond275 or ____switch275 == "x" -- 1752
					if ____cond275 then -- 1752
						commit("remix") -- 1754
						return true -- 1755
					end -- 1755
					____cond275 = ____cond275 or ____switch275 == "y" -- 1755
					if ____cond275 then -- 1755
						local ____opt_117 = findGamepadNode(host, "mobile-feed-create") -- 1755
						if ____opt_117 ~= nil then -- 1755
							____opt_117:emit("Tapped") -- 1757
						end -- 1757
						return true -- 1758
					end -- 1758
					____cond275 = ____cond275 or ____switch275 == "start" -- 1758
					if ____cond275 then -- 1758
						openProjectIndex() -- 1760
						return true -- 1761
					end -- 1761
					____cond275 = ____cond275 or ____switch275 == "rightstick" -- 1761
					if ____cond275 then -- 1761
						local ____opt_119 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1761
						if ____opt_119 ~= nil then -- 1761
							____opt_119:emit("Tapped") -- 1763
						end -- 1763
						return true -- 1764
					end -- 1764
					do -- 1764
						return false -- 1766
					end -- 1766
				until true -- 1766
			end -- 1741
		} -- 1741
	) -- 1741
	host:onAppChange(function(setting) -- 1770
		if setting == "Locale" then -- 1770
			local activeEntry = current() -- 1772
			managementOpen = false -- 1773
			deleteConfirmation = nil -- 1774
			deleteFailed = false -- 1775
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1776
			____local = getLocalEntries() -- 1777
			discover = getDiscoverEntries() -- 1778
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1779
			tab = location.tab -- 1780
			index = location.index -- 1781
			render() -- 1782
		elseif setting == "Size" then -- 1782
			render(true) -- 1783
		end -- 1783
	end) -- 1770
	host:onAppEvent(function(event) -- 1785
		if event == "BackButton" then -- 1785
			if preparing then -- 1785
				cancelPrepare() -- 1787
			elseif deleteConfirmation and managementOpen then -- 1787
				cancelDelete() -- 1788
			elseif managementOpen then -- 1788
				closeManagement() -- 1789
			elseif syncConfirmation then -- 1789
				dismissSyncConfirmation() -- 1790
			elseif settingsOpen then -- 1790
				closeSettings() -- 1792
			elseif projectIndexOpen then -- 1792
				projectIndexOpen = false -- 1794
				render() -- 1795
			elseif createOpen then -- 1795
				closeCreate() -- 1796
			end -- 1796
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1796
			blurCreateInput() -- 1798
			if transitioning == "play" or transitioning == "remix" then -- 1798
				render() -- 1799
			end -- 1799
		end -- 1799
	end) -- 1785
	host:onCleanup(function() -- 1802
		if updatePanel ~= nil then -- 1802
			updatePanel:removeFromParent(true) -- 1803
		end -- 1803
		blurCreateInput() -- 1804
		active = false -- 1805
		if packagePanel ~= nil then -- 1805
			packagePanel:removeFromParent(true) -- 1806
		end -- 1806
		packagePanel = nil -- 1807
	end) -- 1802
	host:slot( -- 1809
		"RestoreFeedEntry", -- 1809
		function(entry) -- 1809
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1809
				return -- 1810
			end -- 1810
			managementOpen = false -- 1811
			deleteConfirmation = nil -- 1812
			deleteFailed = false -- 1813
			returnEntry = entry -- 1814
			____local = getLocalEntries() -- 1815
			discover = getDiscoverEntries() -- 1816
			local location = resolveFeedLocation(____local, discover, entry) -- 1817
			tab = location.tab -- 1818
			index = location.index -- 1819
			render() -- 1820
		end -- 1809
	) -- 1809
	host:slot( -- 1822
		"SuspendLocalUI", -- 1822
		function() -- 1822
			if packagePanel then -- 1822
				packagePanel.visible = false -- 1823
			end -- 1823
			blurCreateInput() -- 1824
			cancelGuide() -- 1825
			transitionRevision = transitionRevision + 1 -- 1826
			transitioning = false -- 1827
		end -- 1822
	) -- 1822
	host:slot( -- 1829
		"ResumeLocalUI", -- 1829
		function() -- 1829
			if packagePanel then -- 1829
				packagePanel.visible = host.visible -- 1830
			end -- 1830
			leaving = false -- 1831
			render() -- 1832
		end -- 1829
	) -- 1829
	refreshDiscover = function(force) -- 1834
		if not syncDiscover or catalogSyncing or not isActive() then -- 1834
			return -- 1835
		end -- 1835
		catalogSyncing = true -- 1836
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1837
		discoverError = "" -- 1838
		render() -- 1839
		syncDiscover( -- 1840
			function(message) -- 1840
				if not isActive() then -- 1840
					return -- 1841
				end -- 1841
				catalogStatus = message -- 1842
				if catalogStatusView ~= nil then -- 1842
					catalogStatusView(message) -- 1843
				end -- 1843
			end, -- 1840
			function(success, message) -- 1844
				if not isActive() then -- 1844
					return -- 1845
				end -- 1845
				catalogSyncing = false -- 1846
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1847
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1848
				local previousCount = #discover -- 1849
				local refreshed = getDiscoverEntries() -- 1850
				if success or #refreshed > 0 then -- 1850
					discover = refreshed -- 1851
				end -- 1851
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1852
				if not force and not projectIndexOpen then -- 1852
					tab = resolveDiscoverRefreshTab( -- 1855
						tab, -- 1855
						userSelectedTab, -- 1855
						previousCount, -- 1855
						#discover, -- 1855
						#____local -- 1855
					) -- 1855
				end -- 1855
				if selected ~= nil then -- 1855
					local location = resolveFeedLocation(____local, discover, selected) -- 1857
					if location.tab == tab then -- 1857
						index = location.index -- 1858
					end -- 1858
				end -- 1858
				index = normalizeFeedIndex( -- 1860
					index, -- 1860
					#entries() -- 1860
				) -- 1860
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1860
					render() -- 1862
				end -- 1862
			end, -- 1844
			force -- 1863
		) -- 1863
	end -- 1834
	if syncDiscover then -- 1834
		refreshDiscover(false) -- 1865
	else -- 1865
		render() -- 1866
	end -- 1866
	return host -- 1867
end -- 134
return ____exports -- 134