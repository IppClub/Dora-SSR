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
function ____exports.startMobileFeed(options) -- 111
	local host, submitCreate, updatePanel, render, refreshDiscover -- 111
	local function getLocalEntries(dirtyProjectPath) -- 112
		return __TS__ArrayMap( -- 113
			options.getLocalEntries(dirtyProjectPath), -- 113
			function(____, entry) return __TS__ObjectAssign( -- 113
				{}, -- 113
				entry, -- 113
				{title = projectDisplayName(entry.workDir, entry.title)} -- 113
			) end -- 113
		) -- 113
	end -- 112
	local getDiscoverEntries = options.getDiscoverEntries -- 114
	local onPlay = options.onPlay -- 115
	local onRemix = options.onRemix -- 116
	local prepare = options.prepare -- 117
	local syncDiscover = options.syncDiscover -- 118
	local canShare = App.platform ~= "Web" -- 119
	local canShutdown = App.platform == "Linux" or App.platform == "Windows" or App.platform == "macOS" -- 120
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 121
	local tab = "local" -- 122
	local index = 0 -- 123
	local drag = Vec2.zero -- 124
	local dragAxis = "none" -- 125
	local discoverError = "" -- 126
	local preparing = false -- 127
	local transitioning = false -- 128
	local prepareStatus = "" -- 129
	local prepareProgress = 0 -- 130
	local prepareTransferredBytes = 0 -- 131
	local prepareCanceled = false -- 132
	local synchronizing = false -- 133
	local syncConfirmation -- 134
	local syncFailure = "" -- 135
	local managementOpen = false -- 136
	local deleteConfirmation -- 137
	local deleteFailed = false -- 138
	local catalogSyncing = false -- 139
	local catalogStatus = "" -- 140
	local catalogStatusView -- 141
	local repairResourceId = "" -- 142
	local userSelectedTab = false -- 143
	local active = true -- 144
	local leaving = false -- 145
	local packagePanel -- 146
	local settingsOpen = false -- 147
	local createOpen = false -- 148
	local projectIndexOpen = false -- 149
	local indexSortCaches = {["local"] = {}, discover = {}} -- 150
	local createName = "" -- 151
	local createLanguage = "typescript" -- 152
	local dismissedCreateComposition = false -- 153
	local createError = "" -- 154
	local gamepadUsed = false -- 155
	local returnEntry = options.initialEntry -- 156
	local ____opt_0 = options.initialEntries -- 156
	local ____temp_4 = ____opt_0 and ____opt_0["local"] -- 158
	local ____opt_2 = options.initialEntries -- 158
	local rememberedEntries = {["local"] = ____temp_4, discover = ____opt_2 and ____opt_2.discover} -- 157
	local cardRef = reference() -- 161
	local neighborPages = {} -- 162
	local function showNeighbors(visible) -- 163
		for ____, page in ipairs(neighborPages) do -- 164
			page.visible = visible -- 164
		end -- 164
	end -- 163
	local mouthMask = reference() -- 166
	local launchRef = reference() -- 167
	local cableRef = reference() -- 168
	local slotRef = reference() -- 169
	local lastTouchTime = App.runningTime -- 170
	local guideShown = false -- 171
	local lastTapTime = -1 -- 172
	local transitionRevision = 0 -- 173
	local guidePlayed = false -- 174
	local function cancelGuide() -- 175
		lastTouchTime = App.runningTime -- 176
		guideShown = false -- 177
		local ____opt_5 = host:getChildByTag("go-gesture-guide") -- 177
		if ____opt_5 ~= nil then -- 177
			____opt_5:removeFromParent(true) -- 178
		end -- 178
	end -- 175
	local indexRef = reference() -- 180
	local infoRef = reference() -- 181
	local headerRef = reference() -- 182
	local menuRef = reference() -- 183
	local swapRef = reference() -- 184
	local gearRef = reference() -- 185
	local dragStartX = 0 -- 186
	local dragStartY = 0 -- 187
	local dragSampleTime = 0 -- 188
	local dragVelocityX = 0 -- 189
	local createInputRef = reference() -- 190
	local discover = getDiscoverEntries() -- 191
	local ____local = getLocalEntries() -- 192
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 194
	tab = initialLocation.tab -- 195
	index = initialLocation.index -- 196
	host = Node() -- 198
	host.tag = "mobile-feed" -- 199
	host.scaleX = App.devicePixelRatio -- 200
	host.scaleY = App.devicePixelRatio -- 201
	host:addTo(Director.systemUI) -- 202
	local function isActive() -- 204
		return active and not leaving and host.parent ~= nil -- 204
	end -- 204
	local settingsOverlay -- 206
	local mountSettings -- 207
	local function openSettings() -- 208
		if managementOpen then -- 208
			return -- 209
		end -- 209
		cancelGuide() -- 210
		if settingsOverlay ~= nil then -- 210
			settingsOverlay:removeFromParent(true) -- 211
		end -- 211
		settingsOpen = true -- 212
		if mountSettings ~= nil then -- 212
			mountSettings() -- 213
		end -- 213
	end -- 208
	local function closeSettings(immediate) -- 215
		if immediate == nil then -- 215
			immediate = false -- 215
		end -- 215
		if not settingsOpen then -- 215
			return -- 216
		end -- 216
		settingsOpen = false -- 217
		if gearRef.current then -- 217
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 218
		end -- 218
		local menu = menuRef.current -- 219
		local overlay = settingsOverlay -- 220
		if not menu or immediate or App.reducedMotion then -- 220
			if overlay ~= nil then -- 220
				overlay:removeFromParent(true) -- 222
			end -- 222
			return -- 223
		end -- 223
		menu.tag = "mobile-feed-settings-closing" -- 225
		menu:perform(Spawn( -- 226
			Opacity(0.16, menu.opacity, 0), -- 228
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 229
			Move( -- 230
				0.16, -- 230
				menu.position, -- 230
				Vec2(menu.x, menu.y + 6), -- 230
				Ease.InQuad -- 230
			) -- 230
		)) -- 230
		thread(function() -- 233
			sleep(0.16) -- 234
			if overlay and overlay.parent then -- 234
				overlay:removeFromParent(true) -- 235
			end -- 235
		end) -- 233
	end -- 215
	local function entries() -- 238
		return tab == "discover" and discover or ____local -- 238
	end -- 238
	local function current() -- 239
		return entries()[normalizeFeedIndex( -- 239
			index, -- 239
			#entries() -- 239
		) + 1] -- 239
	end -- 239
	local rememberedEntryKey = "" -- 240
	local function rememberCurrent() -- 241
		local item = current() -- 242
		if item == nil or not options.onCurrentEntryChanged then -- 242
			return -- 243
		end -- 243
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 244
		if key == rememberedEntryKey then -- 244
			return -- 245
		end -- 245
		rememberedEntryKey = key -- 246
		rememberedEntries[item.kind] = item -- 247
		options.onCurrentEntryChanged(item) -- 248
	end -- 241
	local function canEditCreate() -- 250
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 250
	end -- 250
	local createInput = createTextInput({ -- 251
		fontSize = math.floor(16 * mobileFontScale), -- 252
		singleLine = true, -- 253
		background = colors.background, -- 254
		getText = function() return createName end, -- 255
		setText = function(text) -- 256
			createName = text -- 257
		end, -- 256
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 259
		isEnabled = canEditCreate, -- 260
		onReturn = function() -- 261
			submitCreate() -- 262
			return true -- 263
		end -- 261
	}) -- 261
	local blurCreateInput = createInput.blur -- 266
	local function closeCreate() -- 267
		blurCreateInput() -- 268
		createOpen = false -- 269
		createName = "" -- 270
		createError = "" -- 271
		render() -- 272
	end -- 267
	local function openCreate() -- 274
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 274
			return -- 275
		end -- 275
		projectIndexOpen = false -- 276
		createOpen = true -- 277
		createLanguage = "typescript" -- 278
		createName = "" -- 279
		dismissedCreateComposition = false -- 280
		createError = "" -- 281
		render() -- 282
		createInput.deferFocus() -- 283
	end -- 274
	local function openProjectIndex() -- 285
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 285
			return -- 286
		end -- 286
		if tab == "local" then -- 286
			____local = getLocalEntries() -- 287
		end -- 287
		projectIndexOpen = true -- 288
		render() -- 289
	end -- 285
	submitCreate = function() -- 291
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 291
			return -- 292
		end -- 292
		if createInput.isComposing() then -- 292
			return -- 293
		end -- 293
		local name = normalizeMobileProjectName(createName) -- 294
		if not name then -- 294
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 296
			render() -- 297
			return -- 298
		end -- 298
		local language = createLanguage -- 300
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 301
		blurCreateInput() -- 302
		createOpen = false -- 303
		createName = "" -- 304
		render() -- 305
		onRemix( -- 306
			draftEntry, -- 306
			function() return options.createProject(draftEntry.title, language) end -- 306
		) -- 306
	end -- 291
	local function openPackage(mode, path, pickOnOpen) -- 309
		if pickOnOpen == nil then -- 309
			pickOnOpen = false -- 309
		end -- 309
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 309
			return -- 321
		end -- 321
		projectIndexOpen = false -- 322
		settingsOpen = false -- 323
		render() -- 324
		packagePanel = startPackagePanel({ -- 325
			mode = mode, -- 326
			path = path, -- 327
			pickOnOpen = pickOnOpen, -- 328
			entry = current(), -- 329
			onNew = openCreate, -- 330
			onClosed = function() -- 331
				packagePanel = nil -- 332
			end, -- 331
			onImported = function(entry, play) -- 334
				if not isActive() then -- 334
					return -- 335
				end -- 335
				____local = getLocalEntries(entry.workDir) -- 336
				local imported = __TS__ArrayFind( -- 337
					____local, -- 337
					function(____, item) return item.workDir == entry.workDir end -- 337
				) or entry -- 337
				returnEntry = imported -- 338
				local location = resolveFeedLocation(____local, discover, imported) -- 339
				tab = "local" -- 340
				index = location.index -- 341
				render() -- 342
				if play then -- 342
					onPlay(imported) -- 343
				end -- 343
			end -- 334
		}) -- 334
	end -- 309
	local updateAvailable = Updater.getState().available -- 348
	local function openUpdate() -- 349
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 349
			return -- 350
		end -- 350
		if not Updater.getState().available then -- 350
			Updater.checkForUpdates() -- 351
		end -- 351
		updatePanel = createGoUpdaterPanel(function() -- 352
			updatePanel = nil -- 352
		end) -- 352
		updatePanel:addTo(Director.systemUI) -- 353
	end -- 349
	local receiveElapsed = 0 -- 355
	host:schedule(function(dt) -- 356
		receiveElapsed = receiveElapsed + dt -- 357
		if receiveElapsed < 0.5 then -- 357
			return false -- 358
		end -- 358
		receiveElapsed = 0 -- 359
		local available = Updater.getState().available -- 360
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 360
			updateAvailable = available -- 362
			render() -- 363
		end -- 363
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 363
			if not settingsOpen and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 363
				local guide = createGestureGuide(zh) -- 387
				guide.order = 500 -- 388
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 389
				host:addChild(guide) -- 390
				guideShown = true -- 391
				guidePlayed = true -- 392
			end -- 392
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 394
			if path ~= "" then -- 394
				openPackage("receive", path) -- 395
			end -- 395
		end -- 395
		return false -- 397
	end) -- 356
	local function setTab(next) -- 400
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 400
			return -- 401
		end -- 401
		userSelectedTab = true -- 402
		returnEntry = nil -- 403
		if tab == next then -- 403
			return -- 404
		end -- 404
		if createOpen then -- 404
			blurCreateInput() -- 406
			createOpen = false -- 407
			createName = "" -- 408
			createError = "" -- 409
		end -- 409
		local direction = next == "discover" and 1 or -1 -- 411
		local ____App_reducedMotion_15 -- 412
		if App.reducedMotion then -- 412
			____App_reducedMotion_15 = nil -- 412
		else -- 412
			____App_reducedMotion_15 = cardRef.current -- 412
		end -- 412
		local outgoing = ____App_reducedMotion_15 -- 412
		if outgoing ~= nil then -- 412
			outgoing:removeFromParent(false) -- 413
		end -- 413
		tab = next -- 414
		local target = rememberedEntries[next] -- 415
		local ____temp_18 -- 416
		if target == nil then -- 416
			____temp_18 = nil -- 416
		else -- 416
			____temp_18 = resolveFeedLocation(____local, discover, target) -- 416
		end -- 416
		local location = ____temp_18 -- 416
		index = (location and location.tab) == next and location.index or 0 -- 417
		render() -- 418
		if not App.reducedMotion then -- 418
			local incoming = launchRef.current -- 420
			if incoming then -- 420
				incoming:perform(Spawn( -- 422
					Opacity(0.24, 0, 1), -- 424
					Move( -- 425
						0.43, -- 425
						Vec2(incoming.x + direction * 52, incoming.y), -- 425
						incoming.position, -- 425
						Ease.OutBack -- 425
					), -- 425
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 426
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 427
				)) -- 427
			end -- 427
			local ____opt_21 = infoRef.current -- 427
			if ____opt_21 ~= nil then -- 427
				____opt_21:perform(Spawn( -- 430
					Opacity(0.31, 0, 1), -- 430
					Move( -- 430
						0.31, -- 430
						Vec2(0, -16), -- 430
						Vec2.zero, -- 430
						Ease.OutCubic -- 430
					) -- 430
				)) -- 430
			end -- 430
			local ____opt_23 = swapRef.current -- 430
			if ____opt_23 ~= nil then -- 430
				____opt_23:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 431
			end -- 431
			if outgoing then -- 431
				local ghost = Node() -- 433
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 434
				local disable -- 435
				disable = function(node) -- 435
					node.touchEnabled = false -- 436
					node:eachChild(function(child) -- 437
						disable(child) -- 438
						return false -- 439
					end) -- 437
				end -- 435
				disable(outgoing) -- 442
				ghost:addChild(outgoing) -- 443
				host:addChild(ghost) -- 444
				outgoing:perform(Spawn( -- 445
					Opacity(0.19, outgoing.opacity, 0), -- 445
					Move( -- 445
						0.19, -- 445
						outgoing.position, -- 445
						Vec2(-direction * 48, 0), -- 445
						Ease.OutCubic -- 445
					) -- 445
				)) -- 445
				thread(function() -- 446
					sleep(0.2) -- 447
					if ghost.parent then -- 447
						ghost:removeFromParent(true) -- 448
					end -- 448
				end) -- 446
			end -- 446
		end -- 446
	end -- 400
	local function activate(action, item) -- 453
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 453
			return -- 454
		end -- 454
		if item.importOnly and (action ~= "play" or item.installed) then -- 454
			return -- 455
		end -- 455
		if item.webPlayUrl then -- 455
			render() -- 457
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 458
			if url then -- 458
				App:openURL(url) -- 459
			end -- 459
			return -- 460
		end -- 460
		item.launchError = nil -- 462
		local function done() -- 463
			if item.importOnly then -- 463
				render() -- 464
				return -- 464
			end -- 464
			returnEntry = item -- 465
			local ____temp_25 -- 466
			if action == "play" then -- 466
				____temp_25 = onPlay(item) -- 466
			else -- 466
				____temp_25 = onRemix(item) -- 466
			end -- 466
			return ____temp_25 -- 466
		end -- 463
		if item.kind == "local" or item.installed then -- 463
			done() -- 469
			return -- 470
		end -- 470
		preparing = true -- 472
		prepareProgress = 0 -- 473
		prepareTransferredBytes = 0 -- 474
		prepareCanceled = false -- 475
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 476
		render() -- 477
		local repairIncomplete = repairResourceId == item.id -- 478
		repairResourceId = "" -- 479
		prepare( -- 480
			item, -- 480
			repairIncomplete, -- 480
			function(progress, message, transferredBytes) -- 480
				if not isActive() then -- 480
					return -- 481
				end -- 481
				prepareProgress = math.max( -- 482
					0, -- 482
					math.min(1, progress) -- 482
				) -- 482
				if transferredBytes ~= nil then -- 482
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 483
				end -- 483
				prepareStatus = message -- 484
				render() -- 485
			end, -- 480
			function(success, ready, message, repairable) -- 486
				if not isActive() then -- 486
					return -- 487
				end -- 487
				preparing = false -- 488
				if not success or not ready then -- 488
					repairResourceId = repairable and item.id or "" -- 490
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 491
					render() -- 492
					return -- 493
				end -- 493
				item.fileName = ready.fileName -- 495
				item.workDir = ready.workDir -- 496
				item.installed = true -- 497
				prepareStatus = "" -- 498
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 498
					done() -- 499
				else -- 499
					render() -- 500
				end -- 500
			end, -- 486
			function() return prepareCanceled or not isActive() end -- 501
		) -- 501
	end -- 453
	local function cancelPrepare() -- 503
		if not preparing or prepareCanceled then -- 503
			return -- 504
		end -- 504
		prepareCanceled = true -- 505
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 506
		render() -- 507
	end -- 503
	local function closeManagement() -- 509
		managementOpen = false -- 510
		deleteConfirmation = nil -- 511
		deleteFailed = false -- 512
		render() -- 513
	end -- 509
	local function cancelDelete() -- 515
		deleteConfirmation = nil -- 516
		deleteFailed = false -- 517
		render() -- 518
	end -- 515
	local function confirmDelete() -- 520
		local target = deleteConfirmation -- 521
		if not target or not managementOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 521
			return -- 522
		end -- 522
		local ____opt_26 = options.deleteProject -- 522
		if not (____opt_26 and ____opt_26(target)) then -- 522
			deleteFailed = true -- 524
			render() -- 525
			return -- 526
		end -- 526
		deleteConfirmation = nil -- 528
		deleteFailed = false -- 529
		managementOpen = false -- 530
		returnEntry = nil -- 531
		rememberedEntries["local"] = nil -- 532
		rememberedEntryKey = "" -- 533
		____local = getLocalEntries() -- 534
		discover = getDiscoverEntries() -- 535
		index = math.min( -- 536
			index, -- 536
			math.max(0, #____local - 1) -- 536
		) -- 536
		render() -- 537
	end -- 520
	local function openManagement() -- 539
		local item = current() -- 540
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 540
			return -- 542
		end -- 542
		managementOpen = not managementOpen -- 543
		render() -- 544
	end -- 539
	local function dismissSyncConfirmation() -- 546
		syncConfirmation = nil -- 546
		render() -- 546
	end -- 546
	local function synchronize(item, force) -- 547
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 547
			return -- 549
		end -- 549
		syncConfirmation = nil -- 550
		managementOpen = false -- 551
		preparing = true -- 552
		synchronizing = true -- 553
		prepareProgress = 0 -- 554
		prepareTransferredBytes = 0 -- 555
		prepareCanceled = false -- 556
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 557
		render() -- 558
		options.sync( -- 559
			item, -- 559
			force, -- 559
			function(progress, message, transferredBytes) -- 559
				if not isActive() then -- 559
					return -- 560
				end -- 560
				prepareProgress = math.max( -- 561
					0, -- 561
					math.min(1, progress) -- 561
				) -- 561
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 562
				prepareStatus = message -- 563
				render() -- 564
			end, -- 559
			function(success, ready, message, forceable) -- 565
				if not isActive() then -- 565
					return -- 566
				end -- 566
				preparing = false -- 567
				synchronizing = false -- 568
				if success and ready then -- 568
					____local = getLocalEntries(ready.workDir) -- 570
					discover = getDiscoverEntries() -- 571
					local sameEntry = __TS__ArrayFindIndex( -- 572
						____local, -- 572
						function(____, entry) return entry.fileName == item.fileName end -- 572
					) -- 572
					local sameResource = __TS__ArrayFindIndex( -- 573
						____local, -- 573
						function(____, entry) -- 573
							local ____opt_28 = entry.resource -- 573
							local ____temp_32 = ____opt_28 and ____opt_28.id -- 573
							local ____opt_30 = item.resource -- 573
							return ____temp_32 == (____opt_30 and ____opt_30.id) -- 573
						end -- 573
					) -- 573
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 574
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 575
				else -- 575
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 577
					if not force and forceable and not prepareCanceled then -- 577
						syncFailure = prepareStatus -- 579
						syncConfirmation = item -- 580
					end -- 580
				end -- 580
				render() -- 583
			end, -- 565
			function() return prepareCanceled or not isActive() end -- 584
		) -- 584
	end -- 547
	local function commit(action) -- 587
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 587
			return -- 588
		end -- 588
		if action == "play" or action == "remix" then -- 588
			local card = cardRef.current -- 590
			if card then -- 590
				card.position = Vec2.zero -- 591
			end -- 591
		end -- 591
		repeat -- 591
			local ____switch118 = action -- 591
			local ____cond118 = ____switch118 == "previous" or ____switch118 == "next" -- 591
			if ____cond118 then -- 591
				do -- 591
					returnEntry = nil -- 596
					local target = nextFeedIndex( -- 597
						index + (action == "next" and 1 or -1), -- 597
						#entries(), -- 597
						tab -- 597
					) -- 597
					if target == index then -- 597
						local card = cardRef.current -- 599
						if card then -- 599
							card.position = Vec2.zero -- 600
						end -- 600
						showNeighbors(false) -- 601
						return -- 602
					end -- 602
					transitionRevision = transitionRevision + 1 -- 604
					local revision = transitionRevision -- 604
					local duration = App.reducedMotion and 0 or 0.32 -- 605
					local function finish() -- 606
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 606
							return -- 607
						end -- 607
						index = target -- 608
						transitioning = false -- 609
						App:vibrate(0.012) -- 610
						render() -- 611
					end -- 606
					local card = cardRef.current -- 613
					if duration > 0 and card then -- 613
						transitioning = "browse" -- 615
						showNeighbors(true) -- 616
						card:perform(Move( -- 617
							duration, -- 617
							card.position, -- 617
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 617
							Ease.OutCubic -- 617
						)) -- 617
						thread(function() -- 618
							sleep(duration) -- 619
							finish() -- 620
						end) -- 618
					else -- 618
						finish() -- 622
					end -- 622
					return -- 623
				end -- 623
			end -- 623
			____cond118 = ____cond118 or ____switch118 == "play" -- 623
			if ____cond118 then -- 623
				do -- 623
					local item = current() -- 626
					local cartridge = launchRef.current -- 627
					local slot = slotRef.current -- 628
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 628
						activate("play", item) -- 630
						return -- 631
					end -- 631
					transitioning = "play" -- 633
					transitionRevision = transitionRevision + 1 -- 634
					local revision = transitionRevision -- 634
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 635
						local node = ref.current -- 636
						if node then -- 636
							node:perform(Opacity(0.16, node.opacity, 0)) -- 637
						end -- 637
					end -- 637
					local slotX = App.safeArea.left - 30 -- 639
					local mouthX = slotX + 143.5 -- 640
					local fit = math.min(1, 216 / cartridge.height) -- 641
					local halfWidth = cartridge.width * fit / 2 -- 642
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 643
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 644
					if slot then -- 644
						slot:stopAllActions() -- 646
						slot:perform(Spawn( -- 647
							Opacity(0.22, slot.opacity, 1), -- 647
							Move( -- 647
								0.22, -- 647
								slot.position, -- 647
								Vec2(slotX, cartridge.y - 140), -- 647
								Ease.OutCubic -- 647
							) -- 647
						)) -- 647
					end -- 647
					if mouthMask.current then -- 647
						mouthMask.current:perform(Move( -- 650
							0.22, -- 650
							mouthMask.current.position, -- 650
							Vec2(mouthX, 0), -- 650
							Ease.OutCubic -- 650
						)) -- 650
					end -- 650
					cartridge:stopAllActions() -- 652
					cartridge:perform(Sequence( -- 653
						Spawn( -- 654
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 655
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 656
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 657
						), -- 657
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 659
					)) -- 659
					thread(function() -- 661
						sleep(0.74) -- 662
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 662
							return -- 663
						end -- 663
						transitioning = false -- 664
						activate("play", item) -- 665
					end) -- 661
					return -- 667
				end -- 667
			end -- 667
			____cond118 = ____cond118 or ____switch118 == "remix" -- 667
			if ____cond118 then -- 667
				activate( -- 670
					"remix", -- 670
					current() -- 670
				) -- 670
				return -- 671
			end -- 671
			do -- 671
				return -- 673
			end -- 673
		until true -- 673
	end -- 587
	local function openAgentConfig() -- 677
		settingsOpen = false -- 678
		render() -- 679
		startMobileLLMManager({ -- 680
			coveredNode = host, -- 681
			selectedId = getMobileLLMSelection(), -- 682
			onSelected = function() -- 683
			end, -- 683
			onClose = function() -- 684
				if isActive() then -- 684
					render() -- 685
				end -- 685
			end -- 684
		}) -- 684
	end -- 677
	local function switchMode() -- 689
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 689
			return -- 690
		end -- 690
		leaving = true -- 691
		options.onSwitchMode() -- 692
	end -- 689
	host:slot("SwitchUIMode", switchMode) -- 694
	render = function(forResize) -- 695
		if forResize == nil then -- 695
			forResize = false -- 695
		end -- 695
		if not isActive() then -- 695
			return -- 696
		end -- 696
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 696
			transitionRevision = transitionRevision + 1 -- 699
			transitioning = false -- 700
		end -- 700
		catalogStatusView = nil -- 702
		settingsOverlay = nil -- 703
		cardRef = reference() -- 704
		neighborPages = {} -- 705
		mouthMask = reference() -- 706
		launchRef = reference() -- 707
		cableRef = reference() -- 708
		slotRef = reference() -- 709
		infoRef = reference() -- 710
		indexRef = reference() -- 711
		local safeContentWidth = App.safeArea.width - 40 -- 713
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 714
			300, -- 714
			math.floor(safeContentWidth * 0.42) -- 714
		) -- 714
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 715
		local ____createOpen_39 = createOpen -- 716
		if ____createOpen_39 then -- 716
			local ____opt_37 = createInputRef.current -- 716
			____createOpen_39 = (____opt_37 and ____opt_37.width) == expectedInputWidth -- 716
		end -- 716
		local keptInput = ____createOpen_39 and createInputRef.current or nil -- 716
		local restoreFocus = createInput.isFocused() -- 717
		if keptInput ~= nil then -- 717
			keptInput:removeFromParent(false) -- 718
		end -- 718
		if not keptInput then -- 718
			createInput.unmount() -- 720
			createInputRef = reference() -- 721
		end -- 721
		local createPanelRef = reference() -- 723
		host:removeAllChildren() -- 724
		host.scaleX = App.devicePixelRatio -- 725
		host.scaleY = App.devicePixelRatio -- 726
		local ____App_visualSize_42 = App.visualSize -- 727
		local width = ____App_visualSize_42.width -- 727
		local height = ____App_visualSize_42.height -- 727
		local safe = App.safeArea -- 728
		local left = safe.left -- 729
		local bottom = safe.bottom -- 730
		local usableWidth = safe.width -- 731
		local usableHeight = safe.height -- 732
		local wide = usableWidth >= 760 -- 733
		local compact = not wide and usableHeight < 700 -- 734
		local shortLandscape = wide and usableHeight < 500 -- 735
		local data = entries() -- 737
		index = normalizeFeedIndex(index, #data) -- 738
		local item = current() -- 739
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 740
		rememberCurrent() -- 743
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 744
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 745
		local infoHeight = 132 -- 746
		local bottomSpace = horizontal and 28 or math.max( -- 747
			48, -- 747
			math.min(80, usableHeight * 0.09) -- 747
		) -- 747
		local actionsY = bottom + bottomSpace -- 748
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 749
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 750
		local descriptionY = infoTop - 24 -- 751
		local availableHeight = horizontal and usableHeight - 148 or bottom + usableHeight - 66 - (infoTop + 24) -- 752
		local coverScale = math.max( -- 753
			0.4, -- 754
			math.min(1.278, (horizontal and usableWidth * 0.46 - 48 or (usableWidth - 52) * 0.9) / 236, (availableHeight - 48) * 0.9 / 308) -- 755
		) -- 755
		local coverWidth = 236 * coverScale -- 757
		local coverHeight = 308 * coverScale -- 758
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 759
		local coverY = horizontal and bottom + (usableHeight - coverHeight) / 2 - 8 or infoTop + 24 + (availableHeight - coverHeight) / 2 -- 760
		local restCoverY = coverY + coverHeight / 2 -- 761
		local gestureHintY = bottom + 18 -- 762
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 764
		local canDelete = (item and item.kind) == "local" and not not item.workDir and not not item.fileName and options.deleteProject ~= nil -- 765
		local canManage = (item and item.kind) == "local" and (canShare or canSync or canDelete) -- 766
		local actionHeight = 44 -- 767
		local actionFontSize = math.floor(15 * mobileFontScale) -- 768
		local actionGap = 6 -- 769
		local actionWidth = math.min( -- 770
			106, -- 770
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 770
		) -- 770
		local pages = visibleFeedPages(index, #data, tab) -- 771
		local headerRenderOrder = 1000 -- 772
		local ____array_49 = __TS__SparseArrayNew( -- 772
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 774
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 775
		) -- 775
		__TS__SparseArrayPush( -- 775
			____array_49, -- 775
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 776
			{ -- 777
				tag = "mobile-feed-import", -- 777
				icon = "plus", -- 777
				text = zh and "导入作品包" or "Import package", -- 777
				run = function() return openPackage("add", nil, true) end -- 777
			}, -- 777
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 778
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 779
		) -- 779
		local settingsActions = {__TS__SparseArraySpread(____array_49)} -- 773
		local onShutdown = options.onShutdown -- 781
		if canShutdown and onShutdown then -- 781
			settingsActions[#settingsActions + 1] = { -- 782
				tag = "mobile-engine-shutdown", -- 783
				icon = "close", -- 783
				text = zh and "关闭引擎" or "Quit engine", -- 783
				run = function() -- 783
					if isActive() and host.visible and HttpServer.wsConnectionCount == 0 then -- 783
						onShutdown() -- 784
					end -- 784
				end -- 783
			} -- 783
		end -- 783
		local settingsRowHeight = math.max( -- 787
			26, -- 787
			math.min( -- 787
				48, -- 787
				math.floor((usableHeight - 76) / #settingsActions) -- 787
			) -- 787
		) -- 787
		local settingsHeight = 12 + #settingsActions * settingsRowHeight -- 788
		local function feedInputBlocked() -- 791
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 791
		end -- 791
		local ____toNode_111 = toNode -- 794
		local ____React_createElement_110 = React.createElement -- 794
		local ____array_109 = __TS__SparseArrayNew( -- 794
			"node", -- 794
			{ -- 794
				tag = "mobile-feed-scene", -- 794
				x = -width / 2, -- 794
				y = -height / 2, -- 794
				width = width, -- 794
				height = height, -- 794
				anchorX = 0, -- 794
				anchorY = 0, -- 794
				touchEnabled = true, -- 794
				onTapBegan = function() -- 794
					if feedInputBlocked() then -- 794
						return -- 805
					end -- 805
					cancelGuide() -- 806
					drag = Vec2.zero -- 807
					dragAxis = "none" -- 808
					dragSampleTime = App.runningTime -- 809
					dragVelocityX = 0 -- 810
					local ____opt_50 = cardRef.current -- 810
					if ____opt_50 ~= nil then -- 810
						____opt_50:stopAllActions() -- 811
					end -- 811
					local ____opt_52 = launchRef.current -- 811
					if ____opt_52 ~= nil then -- 811
						____opt_52:stopAllActions() -- 812
					end -- 812
					local ____opt_54 = slotRef.current -- 812
					if ____opt_54 ~= nil then -- 812
						____opt_54:stopAllActions() -- 813
					end -- 813
					local ____opt_56 = cableRef.current -- 813
					if ____opt_56 ~= nil then -- 813
						____opt_56:stopAllActions() -- 814
					end -- 814
					local ____opt_58 = launchRef.current -- 814
					dragStartX = (____opt_58 and ____opt_58.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 815
					local ____opt_60 = cardRef.current -- 815
					dragStartY = ____opt_60 and ____opt_60.y or 0 -- 816
					if indexRef.current then -- 816
						indexRef.current.opacity = 1 -- 817
					end -- 817
				end, -- 804
				onTapMoved = function(touch) -- 804
					if feedInputBlocked() then -- 804
						return -- 820
					end -- 820
					drag = drag:add(touch.delta) -- 821
					local elapsed = App.runningTime - dragSampleTime -- 822
					if elapsed > 0 then -- 822
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 823
					end -- 823
					dragSampleTime = App.runningTime -- 824
					if dragAxis == "none" and math.max( -- 824
						math.abs(drag.x), -- 825
						math.abs(drag.y) -- 825
					) >= 12 then -- 825
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 826
						if dragAxis == "vertical" then -- 826
							showNeighbors(true) -- 827
						end -- 827
						if dragAxis == "horizontal" and infoRef.current then -- 827
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 828
						end -- 828
					end -- 828
					if not preparing and not transitioning and cardRef.current then -- 828
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 831
						if dragAxis == "horizontal" and slotRef.current then -- 831
							local distance = drag.x + dragStartX / 0.3 -- 833
							local progress = math.max( -- 834
								0, -- 834
								math.min(1, -distance / 115) -- 834
							) -- 834
							slotRef.current.opacity = math.min(1, progress * 2) -- 835
							slotRef.current.x = left - 220 + progress * 190 -- 836
							if launchRef.current then -- 836
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 838
									distance * 0.3, -- 838
									42, -- 838
									math.max(0, width - 70 - coverX - coverWidth) -- 838
								)) -- 838
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 839
								local ____launchRef_current_63 = launchRef.current -- 840
								local ____temp_62 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 840
								launchRef.current.scaleY = ____temp_62 -- 840
								____launchRef_current_63.scaleX = ____temp_62 -- 840
								slotRef.current.y = launchRef.current.y - 140 -- 841
								local cable = cableRef.current -- 842
								if cable then -- 842
									local reach = math.max( -- 844
										0, -- 844
										math.min(1, distance / 115) -- 844
									) -- 844
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 845
									cable.opacity = reach -- 846
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 847
								end -- 847
							end -- 847
						end -- 847
						cardRef.current.position = offset -- 851
					end -- 851
				end, -- 819
				onTapEnded = function() -- 819
					if feedInputBlocked() then -- 819
						return -- 855
					end -- 855
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 856
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 856
						lastTapTime = -1 -- 858
						commit("remix") -- 859
						return -- 860
					end -- 860
					lastTapTime = isTap and App.runningTime or -1 -- 862
					local action = resolveFeedGesture( -- 863
						dragAxis == "horizontal" and drag.x or 0, -- 864
						dragAxis == "vertical" and drag.y or 0, -- 865
						usableWidth, -- 866
						usableHeight, -- 867
						false, -- 868
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 869
					) -- 869
					drag = Vec2.zero -- 871
					dragAxis = "none" -- 872
					if indexRef.current then -- 872
						indexRef.current.opacity = 1 -- 873
					end -- 873
					if action == "remix" then -- 873
						local cable = cableRef.current -- 875
						local card = launchRef.current -- 875
						local item = current() -- 875
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 875
							transitioning = "remix" -- 877
							transitionRevision = transitionRevision + 1 -- 878
							local revision = transitionRevision -- 878
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 879
							cable:perform(Spawn( -- 880
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 880
								Opacity(0.12, cable.opacity, 1) -- 880
							)) -- 880
							thread(function() -- 881
								sleep(0.24) -- 882
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 882
									return -- 883
								end -- 883
								App:vibrate(0.012) -- 884
								sleep(0.12) -- 885
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 885
									return -- 886
								end -- 886
								transitioning = false -- 887
								render() -- 888
								activate("remix", item) -- 889
							end) -- 881
							return -- 891
						end -- 891
					end -- 891
					if action ~= "play" then -- 891
						local duration = App.reducedMotion and 0 or 0.23 -- 895
						local slot = slotRef.current -- 896
						local launch = launchRef.current -- 897
						local info = infoRef.current -- 898
						local cable = cableRef.current -- 899
						if cable then -- 899
							cable:perform(Spawn( -- 900
								Opacity(duration, cable.opacity, 0), -- 900
								Move( -- 900
									duration, -- 900
									cable.position, -- 900
									Vec2(width + 8, cable.y), -- 900
									Ease.OutCubic -- 900
								) -- 900
							)) -- 900
						end -- 900
						if slot then -- 900
							slot:perform(Spawn( -- 902
								Opacity(duration, slot.opacity, 0), -- 903
								Move( -- 903
									duration, -- 903
									slot.position, -- 903
									Vec2(left - 220, slot.y), -- 903
									Ease.OutCubic -- 903
								) -- 903
							)) -- 903
						end -- 903
						if launch then -- 903
							launch:perform(Spawn( -- 906
								Move( -- 908
									duration, -- 908
									launch.position, -- 908
									Vec2(coverX + coverWidth / 2, restCoverY), -- 908
									Ease.OutCubic -- 908
								), -- 908
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 909
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 910
							)) -- 910
						end -- 910
						if info then -- 910
							info:perform(Opacity(duration, info.opacity, 1)) -- 913
						end -- 913
					end -- 913
					if action == "none" and cardRef.current then -- 913
						local card = cardRef.current -- 916
						showNeighbors(false) -- 917
						if card.y ~= 0 then -- 917
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 918
						end -- 918
					end -- 918
					commit(action) -- 920
				end, -- 854
				onMouseWheel = function(delta) -- 854
					if feedInputBlocked() then -- 854
						return -- 923
					end -- 923
					cancelGuide() -- 924
					commit(delta.y > 0 and "previous" or "next") -- 925
				end -- 922
			}, -- 922
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 922
			React.createElement( -- 922
				"node", -- 922
				{ -- 922
					order = 1, -- 922
					tag = "mobile-feed-slot", -- 922
					ref = slotRef, -- 922
					x = left - 220, -- 922
					y = coverY + (coverHeight - 280) / 2, -- 922
					opacity = 0 -- 922
				}, -- 922
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 922
			), -- 922
			React.createElement( -- 922
				"node", -- 922
				{ -- 922
					tag = "mobile-feed-remix-cable", -- 922
					ref = cableRef, -- 922
					x = width + 8, -- 922
					y = coverY + coverHeight / 2, -- 922
					opacity = 0, -- 922
					order = 3 -- 922
				}, -- 922
				React.createElement(RoundedSurface, { -- 922
					x = 0, -- 922
					y = -32, -- 922
					width = 16, -- 922
					height = 64, -- 922
					radius = 3, -- 922
					fillColor = 4280695863, -- 922
					borderWidth = goTheme.borderWidth, -- 922
					borderColor = 4285895812 -- 922
				}), -- 922
				React.createElement( -- 922
					"draw-node", -- 922
					{onMount = function(board) -- 922
						do -- 922
							local pin = 0 -- 935
							while pin < 8 do -- 935
								local lane = pin - 3.5 -- 936
								local y = lane * 7 -- 937
								local endY = lane * 14 -- 938
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 939
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 940
								board:drawPolyline( -- 941
									{ -- 941
										Vec2(10, y), -- 941
										Vec2(bend, y), -- 941
										Vec2( -- 941
											bend + math.abs(endY - y), -- 941
											endY -- 941
										), -- 941
										Vec2(width + 8, endY) -- 941
									}, -- 941
									1.15, -- 941
									copper, -- 941
									false -- 941
								) -- 941
								board:drawSegment( -- 942
									Vec2(-2, y), -- 942
									Vec2(8, y), -- 942
									1.9, -- 942
									Color(goTheme.brand) -- 942
								) -- 942
								local via = Vec2( -- 943
									bend + math.abs(endY - y), -- 943
									endY -- 943
								) -- 943
								board:drawDot(via, 2.6, copper) -- 944
								board:drawDot( -- 945
									via, -- 945
									1.1, -- 945
									Color(goTheme.panel) -- 945
								) -- 945
								pin = pin + 1 -- 935
							end -- 935
						end -- 935
					end} -- 934
				) -- 934
			) -- 934
		) -- 934
		local ____React_createElement_107 = React.createElement -- 934
		local ____array_106 = __TS__SparseArrayNew( -- 934
			"node", -- 934
			{visible = not projectIndexOpen, order = 2}, -- 934
			React.createElement( -- 934
				"node", -- 934
				{ -- 934
					order = 100, -- 934
					width = width, -- 934
					height = height, -- 934
					anchorX = 0, -- 934
					anchorY = 0, -- 934
					touchEnabled = true, -- 934
					swallowTouches = false, -- 934
					onTapFilter = function(touch) -- 934
						touch.enabled = false -- 959
						cancelGuide() -- 960
					end -- 958
				} -- 958
			) -- 958
		) -- 958
		local ____createOpen_81 -- 963
		if createOpen then -- 963
			____createOpen_81 = nil -- 963
		else -- 963
			local ____temp_80 -- 963
			if item ~= nil then -- 963
				local ____React_createElement_79 = React.createElement -- 963
				local ____temp_78 = { -- 963
					width = width, -- 963
					height = height, -- 963
					anchorX = 0, -- 963
					anchorY = 0, -- 963
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - 76, radius = 0}) -- 963
				} -- 963
				local ____React_createElement_77 = React.createElement -- 963
				local ____temp_75 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 963
				local ____TS__ArrayMap_result_76 = __TS__ArrayMap( -- 972
					pages, -- 972
					function(____, page) -- 972
						local entry = data[page.index + 1] -- 973
						local activePage = page.offset == 0 -- 974
						if not activePage then -- 974
							return React.createElement( -- 975
								"node", -- 975
								{ -- 975
									y = -page.offset * usableHeight, -- 975
									visible = false, -- 975
									onMount = function(node) -- 975
										neighborPages[#neighborPages + 1] = node -- 976
									end -- 976
								}, -- 976
								React.createElement(Cartridge, { -- 976
									entry = entry, -- 976
									x = coverX, -- 976
									y = coverY, -- 976
									width = coverWidth, -- 976
									height = coverHeight -- 976
								}) -- 976
							) -- 976
						end -- 976
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 980
						local authorRef = reference() -- 981
						local ____React_createElement_73 = React.createElement -- 981
						local ____React_createElement_result_72 = React.createElement( -- 981
							"clip-node", -- 981
							{stencil = React.createElement( -- 981
								"node", -- 981
								{ref = activePage and mouthMask or nil}, -- 981
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 981
							)}, -- 981
							React.createElement( -- 981
								"node", -- 981
								{ -- 981
									tag = activePage and "mobile-feed-cartridge" or nil, -- 981
									ref = activePage and launchRef or nil, -- 981
									x = coverX + coverWidth / 2, -- 981
									y = coverY + coverHeight / 2, -- 981
									width = coverWidth, -- 981
									height = coverHeight, -- 981
									anchorX = 0.5, -- 981
									anchorY = 0.5 -- 981
								}, -- 981
								React.createElement(Cartridge, { -- 981
									entry = entry, -- 981
									x = 0, -- 981
									y = 0, -- 981
									width = coverWidth, -- 981
									height = coverHeight -- 981
								}) -- 981
							) -- 981
						) -- 981
						local ____temp_64 -- 998
						if #data > 0 then -- 998
							____temp_64 = React.createElement( -- 998
								"node", -- 998
								{ -- 998
									tag = activePage and "mobile-feed-index" or nil, -- 998
									ref = activePage and indexRef or nil, -- 998
									x = coverX + coverWidth / 2 - 40, -- 998
									y = horizontal and coverY - 26 or infoTop + 28, -- 998
									width = 80, -- 998
									height = 24, -- 998
									anchorX = 0, -- 998
									anchorY = 0, -- 998
									touchEnabled = activePage, -- 998
									swallowTouches = true, -- 998
									onMount = pressFeedback, -- 998
									onTapped = openProjectIndex -- 998
								}, -- 998
								React.createElement( -- 998
									"label", -- 998
									{ -- 998
										x = 40, -- 998
										y = 12, -- 998
										fontName = fontName, -- 998
										fontSize = 10, -- 998
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 998
										color3 = goTheme.muted -- 998
									} -- 998
								) -- 998
							) -- 998
						else -- 998
							____temp_64 = nil -- 1022
						end -- 1022
						local ____React_createElement_71 = React.createElement -- 1022
						local ____array_70 = __TS__SparseArrayNew( -- 1022
							"node", -- 1022
							{ref = activePage and infoRef or nil}, -- 1022
							React.createElement( -- 1022
								"label", -- 1022
								{ -- 1022
									tag = activePage and "mobile-feed-current-title" or nil, -- 1022
									x = infoX, -- 1022
									y = infoTop, -- 1022
									anchorX = 0, -- 1022
									fontName = goTheme.headingFont, -- 1022
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 1022
									text = conciseDescription( -- 1022
										displayTitle, -- 1031
										math.floor(infoWidth / 24) -- 1031
									), -- 1031
									textWidth = -1, -- 1031
									color3 = goTheme.text, -- 1031
									alignment = "Left" -- 1031
								} -- 1031
							), -- 1031
							React.createElement( -- 1031
								Description, -- 1036
								{ -- 1036
									text = entry.description or "", -- 1036
									x = infoX, -- 1036
									y = descriptionY, -- 1036
									width = infoWidth, -- 1036
									active = activePage, -- 1036
									onExpand = function(expanded, extraHeight) -- 1036
										if not activePage then -- 1036
											return -- 1043
										end -- 1043
										local offset = expanded and extraHeight or 0 -- 1044
										local duration = App.reducedMotion and 0 or 0.26 -- 1045
										local info = infoRef.current -- 1046
										local author = authorRef.current -- 1047
										local count = indexRef.current -- 1048
										local cart = launchRef.current -- 1049
										if info then -- 1049
											info:perform(Move( -- 1050
												duration, -- 1050
												info.position, -- 1050
												Vec2(0, offset), -- 1050
												Ease.OutCubic -- 1050
											)) -- 1050
										end -- 1050
										if author then -- 1050
											author:perform(Move( -- 1052
												duration, -- 1054
												author.position, -- 1055
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1056
												Ease.OutCubic -- 1057
											)) -- 1057
										end -- 1057
										if not horizontal then -- 1057
											restCoverY = coverY + coverHeight / 2 + offset -- 1061
											if cart then -- 1061
												cart:perform(Move( -- 1062
													duration, -- 1062
													cart.position, -- 1062
													Vec2(cart.x, restCoverY), -- 1062
													Ease.OutCubic -- 1062
												)) -- 1062
											end -- 1062
											if count then -- 1062
												count:perform(Move( -- 1063
													duration, -- 1063
													count.position, -- 1063
													Vec2(count.x, infoTop + 28 + offset), -- 1063
													Ease.OutCubic -- 1063
												)) -- 1063
											end -- 1063
										end -- 1063
									end -- 1042
								} -- 1042
							) -- 1042
						) -- 1042
						local ____React_createElement_69 = React.createElement -- 1042
						local ____temp_68 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 1042
						local ____temp_65 -- 1068
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1068
							____temp_65 = React.createElement( -- 1068
								"node", -- 1068
								nil, -- 1068
								React.createElement( -- 1068
									"draw-node", -- 1068
									{x = 13, y = 22}, -- 1068
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1068
								), -- 1068
								React.createElement("label", { -- 1068
									x = 13, -- 1068
									y = 22, -- 1068
									fontName = fontName, -- 1068
									fontSize = 13, -- 1068
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1068
									color3 = 16777215 -- 1068
								}), -- 1068
								React.createElement( -- 1068
									"label", -- 1068
									{ -- 1068
										x = 36, -- 1068
										y = 22, -- 1068
										anchorX = 0, -- 1068
										fontName = fontName, -- 1068
										fontSize = 14, -- 1068
										text = conciseDescription( -- 1068
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1076
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1076
										), -- 1076
										color3 = goTheme.text, -- 1076
										alignment = "Left" -- 1076
									} -- 1076
								) -- 1076
							) -- 1076
						else -- 1076
							____temp_65 = nil -- 1079
						end -- 1079
						local ____temp_66 -- 1080
						if activePage and canManage then -- 1080
							____temp_66 = React.createElement(MobileButton, { -- 1080
								tag = "mobile-feed-manage", -- 1080
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1080
								y = 0, -- 1080
								width = actionWidth, -- 1080
								height = actionHeight, -- 1080
								fontSize = actionFontSize, -- 1080
								text = zh and "管理" or "Manage", -- 1080
								disabled = preparing or transitioning ~= false, -- 1080
								onTapped = openManagement -- 1080
							}) -- 1080
						else -- 1080
							____temp_66 = nil -- 1084
						end -- 1084
						local ____temp_67 -- 1085
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1085
							____temp_67 = React.createElement( -- 1085
								MobileButton, -- 1086
								{ -- 1086
									tag = activePage and "mobile-feed-remix" or nil, -- 1086
									x = infoWidth - 2 * actionWidth - actionGap, -- 1086
									y = 0, -- 1086
									width = actionWidth, -- 1086
									height = actionHeight, -- 1086
									fontSize = actionFontSize, -- 1086
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1086
									disabled = not activePage or preparing or transitioning ~= false, -- 1086
									onTapped = function() return commit("remix") end -- 1086
								} -- 1086
							) -- 1086
						else -- 1086
							____temp_67 = nil -- 1097
						end -- 1097
						__TS__SparseArrayPush( -- 1097
							____array_70, -- 1097
							____React_createElement_69( -- 1097
								"node", -- 1097
								____temp_68, -- 1097
								____temp_65, -- 1097
								____temp_66, -- 1097
								____temp_67, -- 1097
								React.createElement( -- 1097
									MobileButton, -- 1098
									{ -- 1098
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1098
										x = infoWidth - actionWidth, -- 1098
										y = 0, -- 1098
										width = actionWidth, -- 1098
										height = actionHeight, -- 1098
										fontSize = actionFontSize, -- 1098
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1098
										primary = true, -- 1098
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1098
										onTapped = function() return commit("play") end -- 1098
									} -- 1098
								) -- 1098
							) -- 1098
						) -- 1098
						return ____React_createElement_73( -- 982
							"node", -- 982
							nil, -- 982
							____React_createElement_result_72, -- 982
							____temp_64, -- 982
							____React_createElement_71(__TS__SparseArraySpread(____array_70)) -- 982
						) -- 982
					end -- 972
				) -- 972
				local ____temp_74 -- 1117
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1117
					____temp_74 = React.createElement("label", { -- 1117
						x = infoX, -- 1117
						y = gestureHintY, -- 1117
						anchorX = 0, -- 1117
						fontName = fontName, -- 1117
						fontSize = 11, -- 1117
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "方向键选择 · L2/R2 翻卡" or "D-pad: Select · L2/R2: Browse")), -- 1117
						textWidth = infoWidth, -- 1117
						alignment = "Left", -- 1117
						color3 = goTheme.muted -- 1117
					}) -- 1117
				else -- 1117
					____temp_74 = nil -- 1136
				end -- 1136
				____temp_80 = ____React_createElement_79( -- 963
					"clip-node", -- 963
					____temp_78, -- 963
					____React_createElement_77("node", ____temp_75, ____TS__ArrayMap_result_76, ____temp_74) -- 963
				) -- 963
			else -- 963
				____temp_80 = React.createElement( -- 1139
					"node", -- 1139
					nil, -- 1139
					React.createElement("label", { -- 1139
						x = left + usableWidth / 2, -- 1139
						y = bottom + usableHeight / 2 + 20, -- 1139
						fontName = fontName, -- 1139
						fontSize = 22, -- 1139
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1139
						color3 = goTheme.text -- 1139
					}), -- 1139
					React.createElement("label", { -- 1139
						x = left + usableWidth / 2, -- 1139
						y = bottom + usableHeight / 2 - 28, -- 1139
						fontName = fontName, -- 1139
						fontSize = 14, -- 1139
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1139
						textWidth = usableWidth - 48, -- 1139
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1139
					}) -- 1139
				) -- 1139
			end -- 1139
			____createOpen_81 = ____temp_80 -- 963
		end -- 963
		__TS__SparseArrayPush(____array_106, ____createOpen_81) -- 963
		local ____temp_82 -- 1160
		if not createOpen and item == nil and tab == "local" then -- 1160
			____temp_82 = React.createElement( -- 1160
				"node", -- 1160
				nil, -- 1160
				React.createElement(MobileButton, { -- 1160
					tag = "mobile-empty-new", -- 1160
					x = left + 20, -- 1160
					y = bottom + 24, -- 1160
					width = (usableWidth - 52) / 2, -- 1160
					text = zh and "新建作品" or "New game", -- 1160
					onTapped = openCreate -- 1160
				}), -- 1160
				React.createElement( -- 1160
					MobileButton, -- 1170
					{ -- 1170
						tag = "mobile-empty-import", -- 1170
						x = left + 32 + (usableWidth - 52) / 2, -- 1170
						y = bottom + 24, -- 1170
						width = (usableWidth - 52) / 2, -- 1170
						text = zh and "导入作品包" or "Import package", -- 1170
						fontSize = 15, -- 1170
						primary = true, -- 1170
						onTapped = function() return openPackage("add", nil, true) end -- 1170
					} -- 1170
				) -- 1170
			) -- 1170
		else -- 1170
			____temp_82 = nil -- 1181
		end -- 1181
		__TS__SparseArrayPush(____array_106, ____temp_82) -- 1181
		local ____temp_83 -- 1182
		if item == nil and tab == "discover" and syncDiscover then -- 1182
			____temp_83 = React.createElement( -- 1182
				MobileButton, -- 1183
				{ -- 1183
					tag = "mobile-feed-empty-index", -- 1183
					x = left + (usableWidth - 160) / 2, -- 1183
					y = bottom + 24, -- 1183
					width = 160, -- 1183
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1183
					onTapped = function() -- 1183
						if discoverError ~= "" then -- 1183
							refreshDiscover(true) -- 1189
						else -- 1189
							openProjectIndex() -- 1189
						end -- 1189
					end -- 1189
				} -- 1189
			) -- 1189
		else -- 1189
			____temp_83 = nil -- 1191
		end -- 1191
		__TS__SparseArrayPush(____array_106, ____temp_83) -- 1191
		local ____React_createElement_86 = React.createElement -- 1191
		local ____array_85 = __TS__SparseArrayNew( -- 1191
			"node", -- 1191
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1191
			React.createElement(RoundedSurface, { -- 1191
				x = 0, -- 1191
				y = bottom + usableHeight - 76, -- 1191
				width = width, -- 1191
				height = height - bottom - usableHeight + 76, -- 1191
				radius = 0, -- 1191
				fillColor = goTheme.backgroundTop -- 1191
			}), -- 1191
			React.createElement( -- 1191
				"node", -- 1191
				{ -- 1191
					tag = "mobile-feed-scene-toggle", -- 1191
					x = left + 20, -- 1191
					y = bottom + usableHeight - 58, -- 1191
					width = 140, -- 1191
					height = 40, -- 1191
					anchorX = 0, -- 1191
					anchorY = 0, -- 1191
					touchEnabled = not preparing and not transitioning, -- 1191
					swallowTouches = true, -- 1191
					onMount = pressFeedback, -- 1191
					onTapped = function() -- 1191
						____local = getLocalEntries() -- 1213
						setTab(tab == "local" and "discover" or "local") -- 1214
					end -- 1212
				}, -- 1212
				React.createElement( -- 1212
					"node", -- 1212
					{ref = swapRef, x = 8, y = 20}, -- 1212
					React.createElement(GoIcon, { -- 1212
						name = "swap", -- 1212
						x = -8, -- 1212
						y = -8, -- 1212
						size = 16, -- 1212
						color = goTheme.brand -- 1212
					}) -- 1212
				), -- 1212
				React.createElement("label", { -- 1212
					x = 27, -- 1212
					y = 20, -- 1212
					anchorX = 0, -- 1212
					fontName = goTheme.headingFont, -- 1212
					fontSize = 17, -- 1212
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1212
					color3 = goTheme.text, -- 1212
					alignment = "Left" -- 1212
				}), -- 1212
				React.createElement("label", { -- 1212
					x = zh and 76 or 104, -- 1212
					y = 20, -- 1212
					anchorX = 0, -- 1212
					fontName = fontName, -- 1212
					fontSize = 11, -- 1212
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1212
					color3 = goTheme.muted, -- 1212
					alignment = "Left" -- 1212
				}) -- 1212
			) -- 1212
		) -- 1212
		local ____options_createProject_84 -- 1241
		if options.createProject then -- 1241
			____options_createProject_84 = React.createElement(MobileNewButton, { -- 1241
				tag = "mobile-feed-create", -- 1241
				x = left + usableWidth - 140, -- 1241
				y = bottom + usableHeight - 54, -- 1241
				text = zh and "制造" or "Create", -- 1241
				onTapped = openCreate -- 1241
			}) -- 1241
		else -- 1241
			____options_createProject_84 = nil -- 1249
		end -- 1249
		__TS__SparseArrayPush( -- 1249
			____array_85, -- 1249
			____options_createProject_84, -- 1249
			React.createElement( -- 1249
				"node", -- 1249
				{ -- 1249
					onMount = pressFeedback, -- 1249
					tag = "mobile-feed-settings", -- 1249
					x = left + usableWidth - 52, -- 1249
					y = bottom + usableHeight - 56, -- 1249
					width = 36, -- 1249
					height = 36, -- 1249
					anchorX = 0, -- 1249
					anchorY = 0, -- 1249
					touchEnabled = not preparing and not transitioning, -- 1249
					swallowTouches = true, -- 1249
					onTapped = function() -- 1249
						cancelGuide() -- 1262
						if settingsOpen then -- 1262
							closeSettings() -- 1263
						else -- 1263
							openSettings() -- 1264
						end -- 1264
					end -- 1261
				}, -- 1261
				React.createElement( -- 1261
					"node", -- 1261
					{ref = gearRef, x = 18, y = 18}, -- 1261
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1261
				) -- 1261
			) -- 1261
		) -- 1261
		__TS__SparseArrayPush( -- 1261
			____array_106, -- 1261
			____React_createElement_86(__TS__SparseArraySpread(____array_85)) -- 1261
		) -- 1261
		local ____temp_88 -- 1277
		if managementOpen and not deleteConfirmation and canManage and item then -- 1277
			____temp_88 = (function() -- 1277
				local menuWidth = math.min(208, infoWidth) -- 1278
				local ____array_87 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1278
					tag = "mobile-feed-share", -- 1280
					text = zh and "分享作品" or "Share game", -- 1280
					action = function() -- 1280
						closeManagement() -- 1280
						openPackage("share") -- 1280
					end -- 1280
				}}) or ({}))) -- 1280
				__TS__SparseArrayPush( -- 1280
					____array_87, -- 1280
					table.unpack(canSync and ({{ -- 1281
						tag = "mobile-feed-sync", -- 1281
						text = zh and "同步上游" or "Sync upstream", -- 1281
						action = function() -- 1281
							managementOpen = false -- 1281
							synchronize(item, false) -- 1281
						end -- 1281
					}}) or ({})) -- 1281
				) -- 1281
				local actions = {__TS__SparseArraySpread(____array_87)} -- 1279
				if canDelete then -- 1279
					actions[#actions + 1] = { -- 1283
						tag = "mobile-feed-delete", -- 1283
						text = zh and "删除作品" or "Delete game", -- 1283
						action = function() -- 1284
							deleteConfirmation = item -- 1284
							render() -- 1284
						end -- 1284
					} -- 1284
				end -- 1284
				local menuPadding = 12 -- 1285
				local actionGap = 8 -- 1286
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1287
				return React.createElement( -- 1288
					"node", -- 1288
					{ -- 1288
						tag = "mobile-feed-management-menu", -- 1288
						order = 1500, -- 1288
						renderOrder = 1500, -- 1288
						renderGroup = true, -- 1288
						width = width, -- 1288
						height = height, -- 1288
						anchorX = 0, -- 1288
						anchorY = 0, -- 1288
						touchEnabled = true, -- 1288
						swallowTouches = true, -- 1288
						onTapped = closeManagement -- 1288
					}, -- 1288
					React.createElement( -- 1288
						"draw-node", -- 1288
						{x = width / 2, y = height / 2}, -- 1288
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1288
					), -- 1288
					React.createElement( -- 1288
						"node", -- 1288
						{ -- 1288
							x = infoX + infoWidth - menuWidth, -- 1288
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1288
							width = menuWidth, -- 1288
							height = menuHeight, -- 1288
							anchorX = 0, -- 1288
							anchorY = 0, -- 1288
							touchEnabled = true, -- 1288
							swallowTouches = true -- 1288
						}, -- 1288
						React.createElement( -- 1288
							"draw-node", -- 1288
							{renderOrder = 1}, -- 1288
							React.createElement( -- 1288
								"polygon-shape", -- 1288
								{ -- 1288
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1288
									fillColor = colors.panelRaised, -- 1288
									borderWidth = goTheme.borderWidth / 2, -- 1288
									borderColor = colors.border -- 1288
								} -- 1288
							) -- 1288
						), -- 1288
						__TS__ArrayMap( -- 1294
							actions, -- 1294
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1294
								key = action.tag, -- 1294
								tag = action.tag, -- 1294
								x = menuPadding, -- 1294
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1294
								width = menuWidth - menuPadding * 2, -- 1294
								text = action.text, -- 1294
								fontSize = 15, -- 1294
								danger = action.tag == "mobile-feed-delete", -- 1294
								onTapped = action.action -- 1294
							}) end -- 1294
						) -- 1294
					) -- 1294
				) -- 1294
			end)() -- 1277
		else -- 1277
			____temp_88 = nil -- 1299
		end -- 1299
		__TS__SparseArrayPush(____array_106, ____temp_88) -- 1299
		local ____temp_89 -- 1300
		if deleteConfirmation and managementOpen then -- 1300
			____temp_89 = (function() -- 1300
				local panelWidth = math.min(400, usableWidth - 24) -- 1301
				local panelHeight = 166 -- 1302
				local buttonWidth = (panelWidth - 52) / 2 -- 1303
				return React.createElement( -- 1304
					"node", -- 1304
					{ -- 1304
						tag = "mobile-feed-delete-confirmation", -- 1304
						order = 2000, -- 1304
						renderOrder = 2000, -- 1304
						renderGroup = true, -- 1304
						width = width, -- 1304
						height = height, -- 1304
						anchorX = 0, -- 1304
						anchorY = 0, -- 1304
						touchEnabled = true, -- 1304
						swallowTouches = true, -- 1304
						onTapped = function() -- 1304
						end -- 1305
					}, -- 1305
					React.createElement( -- 1305
						"draw-node", -- 1305
						nil, -- 1305
						React.createElement("rect-shape", { -- 1305
							centerX = width / 2, -- 1305
							centerY = height / 2, -- 1305
							width = width, -- 1305
							height = height, -- 1305
							fillColor = 3490318859 -- 1305
						}) -- 1305
					), -- 1305
					React.createElement( -- 1305
						"node", -- 1305
						{x = left + (usableWidth - panelWidth) / 2, y = bottom + (usableHeight - panelHeight) / 2, anchorX = 0, anchorY = 0}, -- 1305
						React.createElement(RoundedSurface, { -- 1305
							width = panelWidth, -- 1305
							height = panelHeight, -- 1305
							radius = 16, -- 1305
							fillColor = goTheme.panel, -- 1305
							renderOrder = 1 -- 1305
						}), -- 1305
						React.createElement("label", { -- 1305
							x = 20, -- 1305
							y = 128, -- 1305
							anchorX = 0, -- 1305
							fontName = fontName, -- 1305
							fontSize = 19, -- 1305
							color3 = goTheme.text, -- 1305
							text = zh and "删除本地作品？" or "Delete local game?", -- 1305
							renderOrder = 2 -- 1305
						}), -- 1305
						React.createElement( -- 1305
							"label", -- 1305
							{ -- 1305
								x = 20, -- 1305
								y = 94, -- 1305
								anchorX = 0, -- 1305
								fontName = fontName, -- 1305
								fontSize = 14, -- 1305
								textWidth = panelWidth - 40, -- 1305
								color3 = deleteFailed and goTheme.danger or goTheme.muted, -- 1305
								text = deleteFailed and (zh and "删除失败，请重试。" or "Could not delete the game. Try again.") or conciseDescription(deleteConfirmation.title, 48), -- 1305
								renderOrder = 2 -- 1305
							} -- 1305
						), -- 1305
						React.createElement(OverlayActionButton, { -- 1305
							tag = "mobile-feed-delete-cancel", -- 1305
							x = 20, -- 1305
							width = buttonWidth, -- 1305
							text = zh and "取消" or "Cancel", -- 1305
							onTapped = cancelDelete -- 1305
						}), -- 1305
						React.createElement(OverlayActionButton, { -- 1305
							tag = "mobile-feed-delete-accept", -- 1305
							x = 32 + buttonWidth, -- 1305
							width = buttonWidth, -- 1305
							text = zh and "删除" or "Delete", -- 1305
							danger = true, -- 1305
							onTapped = confirmDelete -- 1305
						}) -- 1305
					) -- 1305
				) -- 1305
			end)() -- 1300
		else -- 1300
			____temp_89 = nil -- 1320
		end -- 1320
		__TS__SparseArrayPush(____array_106, ____temp_89) -- 1320
		local ____syncConfirmation_90 -- 1321
		if syncConfirmation then -- 1321
			____syncConfirmation_90 = React.createElement( -- 1321
				"node", -- 1321
				{ -- 1321
					tag = "mobile-feed-sync-confirmation", -- 1321
					order = 2000, -- 1321
					renderOrder = 2000, -- 1321
					renderGroup = true, -- 1321
					width = width, -- 1321
					height = height, -- 1321
					anchorX = 0, -- 1321
					anchorY = 0, -- 1321
					touchEnabled = true, -- 1321
					swallowTouches = true, -- 1321
					onTapped = function() -- 1321
					end -- 1322
				}, -- 1322
				React.createElement( -- 1322
					"draw-node", -- 1322
					nil, -- 1322
					React.createElement("rect-shape", { -- 1322
						centerX = width / 2, -- 1322
						centerY = height / 2, -- 1322
						width = width, -- 1322
						height = height, -- 1322
						fillColor = 3490318859 -- 1322
					}) -- 1322
				), -- 1322
				React.createElement( -- 1322
					"node", -- 1322
					{ -- 1322
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1322
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1322
						width = math.min(440, usableWidth - 24), -- 1322
						height = math.min(310, usableHeight - 24), -- 1322
						anchorX = 0, -- 1322
						anchorY = 0 -- 1322
					}, -- 1322
					React.createElement( -- 1322
						"draw-node", -- 1322
						{renderOrder = 1}, -- 1322
						React.createElement( -- 1322
							"polygon-shape", -- 1322
							{ -- 1322
								verts = roundedRectVerts( -- 1322
									math.min(440, usableWidth - 24), -- 1326
									math.min(310, usableHeight - 24), -- 1326
									24 -- 1326
								), -- 1326
								fillColor = goTheme.panel, -- 1326
								borderWidth = goTheme.borderWidth / 2, -- 1326
								borderColor = goTheme.border -- 1326
							} -- 1326
						) -- 1326
					), -- 1326
					React.createElement( -- 1326
						"label", -- 1326
						{ -- 1326
							x = 20, -- 1326
							y = math.min(310, usableHeight - 24) - 32, -- 1326
							anchorX = 0, -- 1326
							fontName = fontName, -- 1326
							fontSize = 20, -- 1326
							color3 = goTheme.text, -- 1326
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1326
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1326
							alignment = "Left", -- 1326
							renderOrder = 2 -- 1326
						} -- 1326
					), -- 1326
					React.createElement( -- 1326
						"label", -- 1326
						{ -- 1326
							x = 20, -- 1326
							y = math.min(310, usableHeight - 24) - 82, -- 1326
							anchorX = 0, -- 1326
							fontName = fontName, -- 1326
							fontSize = 13, -- 1326
							color3 = goTheme.muted, -- 1326
							text = conciseDescription(syncFailure, 90), -- 1326
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1326
							alignment = "Left", -- 1326
							renderOrder = 2 -- 1326
						} -- 1326
					), -- 1326
					React.createElement( -- 1326
						"label", -- 1326
						{ -- 1326
							x = 20, -- 1326
							y = math.min(310, usableHeight - 24) - 158, -- 1326
							anchorX = 0, -- 1326
							fontName = fontName, -- 1326
							fontSize = 14, -- 1326
							color3 = goTheme.danger, -- 1326
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1326
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1326
							alignment = "Left", -- 1326
							renderOrder = 2 -- 1326
						} -- 1326
					), -- 1326
					React.createElement( -- 1326
						OverlayActionButton, -- 1335
						{ -- 1335
							tag = "mobile-feed-sync-cancel", -- 1335
							x = 20, -- 1335
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1335
							text = zh and "保留本地" or "Keep local", -- 1335
							onTapped = dismissSyncConfirmation -- 1335
						} -- 1335
					), -- 1335
					React.createElement( -- 1335
						OverlayActionButton, -- 1337
						{ -- 1337
							tag = "mobile-feed-sync-force", -- 1337
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1337
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1337
							text = zh and "强制同步" or "Force sync", -- 1337
							danger = true, -- 1337
							onTapped = function() -- 1337
								if syncConfirmation then -- 1337
									synchronize(syncConfirmation, true) -- 1338
								end -- 1338
							end -- 1338
						} -- 1338
					) -- 1338
				) -- 1338
			) -- 1338
		else -- 1338
			____syncConfirmation_90 = nil -- 1340
		end -- 1340
		__TS__SparseArrayPush(____array_106, ____syncConfirmation_90) -- 1340
		local ____preparing_97 -- 1341
		if preparing then -- 1341
			local ____React_createElement_96 = React.createElement -- 1341
			local ____array_95 = __TS__SparseArrayNew( -- 1341
				"node", -- 1341
				{ -- 1341
					tag = "mobile-feed-download", -- 1341
					order = 2000, -- 1341
					width = width, -- 1341
					height = height, -- 1341
					anchorX = 0, -- 1341
					anchorY = 0, -- 1341
					touchEnabled = true, -- 1341
					swallowTouches = true -- 1341
				}, -- 1341
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1341
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1341
				React.createElement("label", { -- 1341
					x = width / 2, -- 1341
					y = height / 2 + 12, -- 1341
					fontName = fontName, -- 1341
					fontSize = 16, -- 1341
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 1341
					color3 = goTheme.text -- 1341
				}) -- 1341
			) -- 1341
			local ____React_createElement_94 = React.createElement -- 1341
			local ____temp_92 = {tag = "mobile-feed-download-track"} -- 1341
			local ____React_createElement_result_93 = React.createElement(RoundedSurface, { -- 1341
				x = width / 2 - 100, -- 1341
				y = height / 2 - 24, -- 1341
				width = 200, -- 1341
				height = 5, -- 1341
				radius = 2.5, -- 1341
				fillColor = goTheme.border -- 1341
			}) -- 1341
			local ____temp_91 -- 1363
			if prepareProgress > 0 then -- 1363
				____temp_91 = React.createElement(RoundedSurface, { -- 1363
					x = width / 2 - 100, -- 1363
					y = height / 2 - 24, -- 1363
					width = 200 * prepareProgress, -- 1363
					height = 5, -- 1363
					radius = 2.5, -- 1363
					fillColor = goTheme.brand -- 1363
				}) -- 1363
			else -- 1363
				____temp_91 = nil -- 1372
			end -- 1372
			__TS__SparseArrayPush( -- 1372
				____array_95, -- 1372
				____React_createElement_94("node", ____temp_92, ____React_createElement_result_93, ____temp_91), -- 1372
				React.createElement( -- 1372
					"label", -- 1372
					{ -- 1372
						tag = "mobile-feed-download-percent", -- 1372
						x = width / 2, -- 1372
						y = height / 2 - 55, -- 1372
						fontName = fontName, -- 1372
						fontSize = 12, -- 1372
						text = (((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1372
						textWidth = usableWidth - 64, -- 1372
						color3 = goTheme.muted -- 1372
					} -- 1372
				), -- 1372
				React.createElement(MobileButton, { -- 1372
					tag = "mobile-feed-download-cancel", -- 1372
					x = width / 2 - 52, -- 1372
					y = height / 2 - 116, -- 1372
					width = 104, -- 1372
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1372
					danger = true, -- 1372
					disabled = prepareCanceled, -- 1372
					onTapped = cancelPrepare -- 1372
				}) -- 1372
			) -- 1372
			____preparing_97 = ____React_createElement_96(__TS__SparseArraySpread(____array_95)) -- 1341
		else -- 1341
			____preparing_97 = nil -- 1388
		end -- 1388
		__TS__SparseArrayPush(____array_106, ____preparing_97) -- 1388
		local ____createOpen_105 -- 1389
		if createOpen then -- 1389
			____createOpen_105 = (function() -- 1390
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1391
				local sheetWidth = usableWidth -- 1392
				local contentWidth = sheetWidth - 40 -- 1393
				local actionGap = 12 -- 1394
				local actionsWidth = shortLandscape and math.min( -- 1395
					300, -- 1395
					math.floor(contentWidth * 0.42) -- 1395
				) or contentWidth -- 1395
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1396
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1397
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1398
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1399
				local ____React_createElement_104 = React.createElement -- 1399
				local ____array_103 = __TS__SparseArrayNew( -- 1399
					"node", -- 1399
					{ -- 1399
						tag = "mobile-project-create-sheet", -- 1399
						order = 10000, -- 1399
						width = width, -- 1399
						height = height, -- 1399
						anchorX = 0, -- 1399
						anchorY = 0, -- 1399
						touchEnabled = true, -- 1399
						swallowTouches = true -- 1399
					}, -- 1399
					React.createElement( -- 1399
						"node", -- 1399
						{ -- 1399
							tag = "mobile-project-create-focus-observer", -- 1399
							order = 1000, -- 1399
							width = width, -- 1399
							height = height, -- 1399
							anchorX = 0, -- 1399
							anchorY = 0, -- 1399
							touchEnabled = true, -- 1399
							swallowTouches = false, -- 1399
							swallowMouseWheel = false, -- 1399
							onTapFilter = function(touch) -- 1399
								touch.enabled = false -- 1422
								if not canEditCreate() then -- 1422
									return -- 1423
								end -- 1423
								local input = createInputRef.current -- 1424
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1425
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1426
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1427
								if not inside then -- 1427
									blurCreateInput() -- 1428
								end -- 1428
							end -- 1421
						} -- 1421
					), -- 1421
					React.createElement( -- 1421
						"draw-node", -- 1421
						{ -- 1421
							tag = "mobile-project-create-backdrop", -- 1421
							order = 0, -- 1421
							renderOrder = 0, -- 1421
							x = width / 2, -- 1421
							y = height / 2 -- 1421
						}, -- 1421
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1421
					) -- 1421
				) -- 1421
				local ____React_createElement_102 = React.createElement -- 1421
				local ____array_101 = __TS__SparseArrayNew( -- 1421
					"node", -- 1421
					{ -- 1421
						ref = createPanelRef, -- 1421
						order = 10, -- 1421
						renderOrder = 10, -- 1421
						x = left, -- 1421
						y = bottom, -- 1421
						width = sheetWidth, -- 1421
						height = sheetHeight, -- 1421
						anchorX = 0, -- 1421
						anchorY = 0, -- 1421
						touchEnabled = true, -- 1421
						swallowTouches = true -- 1421
					}, -- 1421
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1421
					React.createElement("label", { -- 1421
						x = 20, -- 1421
						y = sheetHeight - 24, -- 1421
						anchorX = 0, -- 1421
						anchorY = 1, -- 1421
						fontName = fontName, -- 1421
						fontSize = 22, -- 1421
						text = zh and "新建项目" or "New project", -- 1421
						color3 = goTheme.text, -- 1421
						alignment = "Left" -- 1421
					}), -- 1421
					__TS__ArrayMap( -- 1465
						{"typescript", "lua"}, -- 1465
						function(____, language, i) return React.createElement( -- 1465
							MobileChoiceButton, -- 1466
							{ -- 1466
								tag = "mobile-project-create-language-" .. language, -- 1466
								x = 20 + i * 144, -- 1466
								y = sheetHeight - 98, -- 1466
								width = language == "lua" and 84 or 132, -- 1466
								text = language == "lua" and "Lua" or "TypeScript", -- 1466
								selected = createLanguage == language, -- 1466
								renderOrder = 10, -- 1466
								onTapped = function() -- 1466
									if not canEditCreate() then -- 1466
										return -- 1475
									end -- 1475
									blurCreateInput() -- 1476
									createLanguage = language -- 1477
									render() -- 1478
								end -- 1474
							} -- 1474
						) end -- 1474
					), -- 1474
					React.createElement("label", { -- 1474
						x = 20, -- 1474
						y = sheetHeight - 110, -- 1474
						anchorX = 0, -- 1474
						anchorY = 1, -- 1474
						fontName = fontName, -- 1474
						fontSize = 14, -- 1474
						text = zh and "项目名称" or "Project name", -- 1474
						color3 = goTheme.muted, -- 1474
						alignment = "Left" -- 1474
					}) -- 1474
				) -- 1474
				local ____keptInput_100 -- 1493
				if keptInput then -- 1493
					____keptInput_100 = nil -- 1493
				else -- 1493
					____keptInput_100 = React.createElement("node", { -- 1493
						tag = "mobile-project-create-input", -- 1493
						ref = createInputRef, -- 1493
						renderOrder = 10, -- 1493
						x = 20, -- 1493
						y = sheetHeight - createInputTop - createInputHeight, -- 1493
						width = inputWidth, -- 1493
						height = createInputHeight, -- 1493
						anchorX = 0, -- 1493
						anchorY = 0, -- 1493
						onMount = createInput.mount -- 1493
					}) -- 1493
				end -- 1493
				__TS__SparseArrayPush( -- 1493
					____array_101, -- 1493
					____keptInput_100, -- 1493
					React.createElement("label", { -- 1493
						tag = "mobile-project-create-error", -- 1493
						x = 20, -- 1493
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1493
						anchorX = 0, -- 1493
						anchorY = 1, -- 1493
						fontName = fontName, -- 1493
						fontSize = 12, -- 1493
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1493
						textWidth = inputWidth, -- 1493
						alignment = "Left", -- 1493
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1493
					}), -- 1493
					React.createElement(MobileButton, { -- 1493
						tag = "mobile-project-create-cancel", -- 1493
						x = actionX, -- 1493
						y = actionY, -- 1493
						width = cancelWidth, -- 1493
						text = zh and "取消" or "Cancel", -- 1493
						renderOrder = 10, -- 1493
						onTapped = closeCreate -- 1493
					}), -- 1493
					React.createElement( -- 1493
						MobileButton, -- 1535
						{ -- 1535
							tag = "mobile-project-create-submit", -- 1535
							x = actionX + cancelWidth + actionGap, -- 1535
							y = actionY, -- 1535
							width = actionsWidth - cancelWidth - actionGap, -- 1535
							text = zh and "开始制造" or "Start creating", -- 1535
							primary = true, -- 1535
							renderOrder = 10, -- 1535
							onTapped = function() -- 1535
								if not dismissedCreateComposition then -- 1535
									submitCreate() -- 1544
								end -- 1544
								dismissedCreateComposition = false -- 1545
							end -- 1543
						} -- 1543
					) -- 1543
				) -- 1543
				__TS__SparseArrayPush( -- 1543
					____array_103, -- 1543
					____React_createElement_102(__TS__SparseArraySpread(____array_101)) -- 1543
				) -- 1543
				return ____React_createElement_104(__TS__SparseArraySpread(____array_103)) -- 1400
			end)() -- 1390
		else -- 1390
			____createOpen_105 = nil -- 1552
		end -- 1552
		__TS__SparseArrayPush(____array_106, ____createOpen_105) -- 1552
		__TS__SparseArrayPush( -- 1552
			____array_109, -- 1552
			____React_createElement_107(__TS__SparseArraySpread(____array_106)) -- 1552
		) -- 1552
		local ____projectIndexOpen_108 -- 1554
		if projectIndexOpen then -- 1554
			____projectIndexOpen_108 = React.createElement( -- 1554
				ProjectIndex, -- 1555
				{ -- 1555
					entries = entries(), -- 1555
					sortCache = indexSortCaches[tab], -- 1555
					kind = tab, -- 1555
					current = current(), -- 1555
					x = left, -- 1555
					y = bottom, -- 1555
					width = usableWidth, -- 1555
					height = usableHeight, -- 1555
					zh = zh, -- 1555
					discoverEmptyTitle = discoverEmptyTitle, -- 1555
					refreshing = catalogSyncing, -- 1555
					refreshStatus = catalogStatus, -- 1555
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1555
					onStatusReady = function(____, update) -- 1555
						catalogStatusView = update -- 1570
					end, -- 1569
					onClose = function() -- 1569
						projectIndexOpen = false -- 1573
						render() -- 1574
					end, -- 1572
					onSelect = function(____, entry) -- 1572
						projectIndexOpen = false -- 1577
						local location = resolveFeedLocation(____local, discover, entry) -- 1578
						tab = location.tab -- 1579
						index = location.index -- 1580
						render() -- 1581
					end -- 1576
				} -- 1576
			) -- 1576
		else -- 1576
			____projectIndexOpen_108 = nil -- 1584
		end -- 1584
		__TS__SparseArrayPush(____array_109, ____projectIndexOpen_108) -- 1584
		local scene = ____toNode_111(____React_createElement_110(__TS__SparseArraySpread(____array_109))) -- 794
		if scene ~= nil then -- 794
			host:addChild(scene) -- 1587
		end -- 1587
		mountSettings = function() -- 1588
			local header = headerRef.current -- 1589
			if not header then -- 1589
				return -- 1590
			end -- 1590
			local overlay = toNode(React.createElement( -- 1591
				"node", -- 1591
				{order = 1}, -- 1591
				React.createElement( -- 1591
					"node", -- 1591
					{ -- 1591
						width = width, -- 1591
						height = height, -- 1591
						anchorX = 0, -- 1591
						anchorY = 0, -- 1591
						touchEnabled = true, -- 1591
						swallowTouches = true, -- 1591
						onTapped = function() return closeSettings() end -- 1591
					} -- 1591
				), -- 1591
				React.createElement( -- 1591
					"node", -- 1591
					{ -- 1591
						ref = menuRef, -- 1591
						tag = "mobile-feed-settings-menu", -- 1591
						x = left + usableWidth - 20, -- 1591
						y = bottom + usableHeight - 64, -- 1591
						width = 174, -- 1591
						height = settingsHeight, -- 1591
						anchorX = 1, -- 1591
						anchorY = 1, -- 1591
						onMount = function(node) return node:perform(Spawn( -- 1591
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1613
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1614
						)) end -- 1614
					}, -- 1614
					React.createElement(RoundedSurface, { -- 1614
						width = 174, -- 1614
						height = settingsHeight, -- 1614
						radius = 12, -- 1614
						fillColor = goTheme.panel, -- 1614
						borderWidth = goTheme.borderWidth, -- 1614
						borderColor = goTheme.border, -- 1614
						shadow = true -- 1614
					}), -- 1614
					__TS__ArrayMap( -- 1628
						settingsActions, -- 1628
						function(____, action, i) return React.createElement( -- 1628
							"node", -- 1628
							{ -- 1628
								tag = action.tag, -- 1628
								x = 6, -- 1628
								y = settingsHeight - settingsRowHeight * (i + 1), -- 1628
								width = 162, -- 1628
								height = settingsRowHeight - 6, -- 1628
								anchorX = 0, -- 1628
								anchorY = 0, -- 1628
								touchEnabled = true, -- 1628
								swallowTouches = true, -- 1628
								onMount = pressFeedback, -- 1628
								onTapped = function() -- 1628
									closeSettings(true) -- 1633
									action.run() -- 1634
								end -- 1632
							}, -- 1632
							React.createElement(GoIcon, {name = action.icon, x = 10, y = (settingsRowHeight - 24) / 2, size = 18}), -- 1632
							React.createElement("label", { -- 1632
								x = 38, -- 1632
								y = (settingsRowHeight - 6) / 2, -- 1632
								anchorX = 0, -- 1632
								fontName = fontName, -- 1632
								fontSize = 13, -- 1632
								text = action.text, -- 1632
								color3 = goTheme.text, -- 1632
								alignment = "Left" -- 1632
							}) -- 1632
						) end -- 1632
					) -- 1632
				) -- 1632
			)) -- 1632
			if overlay then -- 1632
				settingsOverlay = overlay -- 1644
				header:addChild(overlay) -- 1645
				local ____opt_112 = gearRef.current -- 1645
				if ____opt_112 ~= nil then -- 1645
					____opt_112:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1646
				end -- 1646
			end -- 1646
		end -- 1588
		if settingsOpen then -- 1588
			mountSettings() -- 1649
		end -- 1649
		if keptInput and createPanelRef.current then -- 1649
			keptInput.position = Vec2( -- 1651
				20, -- 1651
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1651
			) -- 1651
			createPanelRef.current:addChild(keptInput) -- 1652
		end -- 1652
		createInput.refresh() -- 1654
		if restoreFocus and not keptInput and createOpen then -- 1654
			createInput.focus(false) -- 1655
		end -- 1655
	end -- 695
	local function canBrowseWithGamepad() -- 1658
		return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning -- 1658
	end -- 1658
	local previousTrigger = false -- 1660
	local nextTrigger = false -- 1661
	attachGamepad( -- 1662
		host, -- 1662
		{ -- 1662
			initialTag = "mobile-feed-play", -- 1663
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1664
			onActive = function() -- 1665
				gamepadUsed = true -- 1666
				cancelGuide() -- 1667
				render() -- 1668
			end, -- 1665
			onDirectionEdge = function(button) -- 1670
				if not canBrowseWithGamepad() then -- 1670
					return -- 1671
				end -- 1671
				if button == "dpup" then -- 1671
					commit("previous") -- 1672
				elseif button == "dpdown" then -- 1672
					commit("next") -- 1673
				end -- 1673
			end, -- 1670
			onAxis = function(axis, value) -- 1675
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1675
					return -- 1676
				end -- 1676
				local previous = axis == "lefttrigger" -- 1677
				local ____previous_114 -- 1678
				if previous then -- 1678
					____previous_114 = previousTrigger -- 1678
				else -- 1678
					____previous_114 = nextTrigger -- 1678
				end -- 1678
				local held = ____previous_114 -- 1678
				local pressed = value >= (held and 0.35 or 0.6) -- 1679
				if previous then -- 1679
					previousTrigger = pressed -- 1680
				else -- 1680
					nextTrigger = pressed -- 1681
				end -- 1681
				if pressed and not held and canBrowseWithGamepad() then -- 1681
					commit(previous and "previous" or "next") -- 1683
				end -- 1683
			end, -- 1675
			onScroll = function(amount) -- 1686
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1686
					local ____opt_115 = findGamepadNode(host, "mobile-feed-description") -- 1686
					if ____opt_115 ~= nil then -- 1686
						____opt_115:emit("GamepadScroll", amount) -- 1688
					end -- 1688
				end -- 1688
			end, -- 1686
			onBack = function() -- 1691
				if preparing then -- 1691
					cancelPrepare() -- 1692
				elseif deleteConfirmation and managementOpen then -- 1692
					cancelDelete() -- 1693
				elseif managementOpen then -- 1693
					closeManagement() -- 1694
				elseif syncConfirmation then -- 1694
					dismissSyncConfirmation() -- 1695
				elseif projectIndexOpen then -- 1695
					projectIndexOpen = false -- 1696
					render() -- 1696
				elseif createInput.isFocused() then -- 1696
					blurCreateInput() -- 1697
				elseif createOpen then -- 1697
					closeCreate() -- 1698
				elseif settingsOpen then -- 1698
					closeSettings() -- 1700
				else -- 1700
					switchMode() -- 1701
				end -- 1701
			end, -- 1691
			onActivate = function(target) -- 1703
				if target.tag == "mobile-project-create-input" then -- 1703
					target:emit("GamepadActivate") -- 1704
				else -- 1704
					if createInput.isComposing() then -- 1704
						blurCreateInput() -- 1707
						return -- 1708
					end -- 1708
					blurCreateInput() -- 1710
					dismissedCreateComposition = false -- 1711
					target:emit("Tapped") -- 1712
				end -- 1712
			end, -- 1703
			onButton = function(button) -- 1715
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1715
					return false -- 1716
				end -- 1716
				repeat -- 1716
					local ____switch271 = button -- 1716
					local ____cond271 = ____switch271 == "leftshoulder" -- 1716
					if ____cond271 then -- 1716
						setTab("discover") -- 1719
						return true -- 1720
					end -- 1720
					____cond271 = ____cond271 or ____switch271 == "rightshoulder" -- 1720
					if ____cond271 then -- 1720
						setTab("local") -- 1722
						return true -- 1723
					end -- 1723
					____cond271 = ____cond271 or ____switch271 == "back" -- 1723
					if ____cond271 then -- 1723
						openSettings() -- 1725
						return true -- 1726
					end -- 1726
					____cond271 = ____cond271 or ____switch271 == "x" -- 1726
					if ____cond271 then -- 1726
						commit("remix") -- 1728
						return true -- 1729
					end -- 1729
					____cond271 = ____cond271 or ____switch271 == "y" -- 1729
					if ____cond271 then -- 1729
						local ____opt_117 = findGamepadNode(host, "mobile-feed-create") -- 1729
						if ____opt_117 ~= nil then -- 1729
							____opt_117:emit("Tapped") -- 1731
						end -- 1731
						return true -- 1732
					end -- 1732
					____cond271 = ____cond271 or ____switch271 == "start" -- 1732
					if ____cond271 then -- 1732
						openProjectIndex() -- 1734
						return true -- 1735
					end -- 1735
					____cond271 = ____cond271 or ____switch271 == "rightstick" -- 1735
					if ____cond271 then -- 1735
						local ____opt_119 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1735
						if ____opt_119 ~= nil then -- 1735
							____opt_119:emit("Tapped") -- 1737
						end -- 1737
						return true -- 1738
					end -- 1738
					do -- 1738
						return false -- 1740
					end -- 1740
				until true -- 1740
			end -- 1715
		} -- 1715
	) -- 1715
	host:onAppChange(function(setting) -- 1744
		if setting == "Locale" then -- 1744
			local activeEntry = current() -- 1746
			managementOpen = false -- 1747
			deleteConfirmation = nil -- 1748
			deleteFailed = false -- 1749
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1750
			____local = getLocalEntries() -- 1751
			discover = getDiscoverEntries() -- 1752
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1753
			tab = location.tab -- 1754
			index = location.index -- 1755
			render() -- 1756
		elseif setting == "Size" then -- 1756
			render(true) -- 1757
		end -- 1757
	end) -- 1744
	host:onAppEvent(function(event) -- 1759
		if event == "BackButton" then -- 1759
			if preparing then -- 1759
				cancelPrepare() -- 1761
			elseif deleteConfirmation and managementOpen then -- 1761
				cancelDelete() -- 1762
			elseif managementOpen then -- 1762
				closeManagement() -- 1763
			elseif syncConfirmation then -- 1763
				dismissSyncConfirmation() -- 1764
			elseif settingsOpen then -- 1764
				closeSettings() -- 1766
			elseif projectIndexOpen then -- 1766
				projectIndexOpen = false -- 1768
				render() -- 1769
			elseif createOpen then -- 1769
				closeCreate() -- 1770
			end -- 1770
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1770
			blurCreateInput() -- 1772
			if transitioning == "play" or transitioning == "remix" then -- 1772
				render() -- 1773
			end -- 1773
		end -- 1773
	end) -- 1759
	host:onCleanup(function() -- 1776
		if updatePanel ~= nil then -- 1776
			updatePanel:removeFromParent(true) -- 1777
		end -- 1777
		blurCreateInput() -- 1778
		active = false -- 1779
		if packagePanel ~= nil then -- 1779
			packagePanel:removeFromParent(true) -- 1780
		end -- 1780
		packagePanel = nil -- 1781
	end) -- 1776
	host:slot( -- 1783
		"RestoreFeedEntry", -- 1783
		function(entry) -- 1783
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1783
				return -- 1784
			end -- 1784
			managementOpen = false -- 1785
			deleteConfirmation = nil -- 1786
			deleteFailed = false -- 1787
			returnEntry = entry -- 1788
			____local = getLocalEntries() -- 1789
			discover = getDiscoverEntries() -- 1790
			local location = resolveFeedLocation(____local, discover, entry) -- 1791
			tab = location.tab -- 1792
			index = location.index -- 1793
			render() -- 1794
		end -- 1783
	) -- 1783
	host:slot( -- 1796
		"SuspendLocalUI", -- 1796
		function() -- 1796
			if packagePanel then -- 1796
				packagePanel.visible = false -- 1797
			end -- 1797
			blurCreateInput() -- 1798
			cancelGuide() -- 1799
			transitionRevision = transitionRevision + 1 -- 1800
			transitioning = false -- 1801
		end -- 1796
	) -- 1796
	host:slot( -- 1803
		"ResumeLocalUI", -- 1803
		function() -- 1803
			if packagePanel then -- 1803
				packagePanel.visible = host.visible -- 1804
			end -- 1804
			leaving = false -- 1805
			render() -- 1806
		end -- 1803
	) -- 1803
	refreshDiscover = function(force) -- 1808
		if not syncDiscover or catalogSyncing or not isActive() then -- 1808
			return -- 1809
		end -- 1809
		catalogSyncing = true -- 1810
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1811
		discoverError = "" -- 1812
		render() -- 1813
		syncDiscover( -- 1814
			function(message) -- 1814
				if not isActive() then -- 1814
					return -- 1815
				end -- 1815
				catalogStatus = message -- 1816
				if catalogStatusView ~= nil then -- 1816
					catalogStatusView(message) -- 1817
				end -- 1817
			end, -- 1814
			function(success, message) -- 1818
				if not isActive() then -- 1818
					return -- 1819
				end -- 1819
				catalogSyncing = false -- 1820
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1821
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1822
				local previousCount = #discover -- 1823
				local refreshed = getDiscoverEntries() -- 1824
				if success or #refreshed > 0 then -- 1824
					discover = refreshed -- 1825
				end -- 1825
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1826
				if not force and not projectIndexOpen then -- 1826
					tab = resolveDiscoverRefreshTab( -- 1829
						tab, -- 1829
						userSelectedTab, -- 1829
						previousCount, -- 1829
						#discover, -- 1829
						#____local -- 1829
					) -- 1829
				end -- 1829
				if selected ~= nil then -- 1829
					local location = resolveFeedLocation(____local, discover, selected) -- 1831
					if location.tab == tab then -- 1831
						index = location.index -- 1832
					end -- 1832
				end -- 1832
				index = normalizeFeedIndex( -- 1834
					index, -- 1834
					#entries() -- 1834
				) -- 1834
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1834
					render() -- 1836
				end -- 1836
			end, -- 1818
			force -- 1837
		) -- 1837
	end -- 1808
	if syncDiscover then -- 1808
		refreshDiscover(false) -- 1839
	else -- 1839
		render() -- 1840
	end -- 1840
	return host -- 1841
end -- 111
return ____exports -- 111