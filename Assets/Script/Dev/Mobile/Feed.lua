-- [tsx]: Feed.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayJoin = ____lualib.__TS__ArrayJoin -- 1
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
local filterDiscoverGames = ____FeedModel.filterDiscoverGames -- 15
local nextFeedIndex = ____FeedModel.nextFeedIndex -- 16
local visibleFeedPages = ____FeedModel.visibleFeedPages -- 17
local normalizeFeedIndex = ____FeedModel.normalizeFeedIndex -- 18
local resolveDiscoverRefreshTab = ____FeedModel.resolveDiscoverRefreshTab -- 19
local resolveFeedGesture = ____FeedModel.resolveFeedGesture -- 20
local resolveFeedLocation = ____FeedModel.resolveFeedLocation -- 21
local ____TextInput = require("Dev.Mobile.TextInput") -- 27
local createTextInput = ____TextInput.createTextInput -- 27
local ____Controls = require("Dev.Mobile.Controls") -- 28
local MobileButton = ____Controls.MobileButton -- 28
local MobileChoiceButton = ____Controls.MobileChoiceButton -- 28
local MobileNewButton = ____Controls.MobileNewButton -- 28
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 28
local ____Visual = require("Dev.Mobile.Visual") -- 29
local GoIcon = ____Visual.GoIcon -- 29
local roundedRectVerts = ____Visual.roundedRectVerts -- 29
local RoundedStencil = ____Visual.RoundedStencil -- 29
local RoundedSurface = ____Visual.SceneSurface -- 29
local VerticalGradient = ____Visual.VerticalGradient -- 29
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 30
local startPackagePanel = ____PackagePanel.startPackagePanel -- 30
local ____ProjectIndex = require("Dev.Mobile.ProjectIndex") -- 31
local ProjectIndex = ____ProjectIndex.ProjectIndex -- 31
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 32
local normalizeMobileProjectName = ____ProjectCreate.normalizeMobileProjectName -- 32
local Updater = require("Tools.SelfUpdater.Service") -- 34
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 35
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 35
local colors = goTheme -- 76
local fontName = goTheme.font -- 78
local createSheetHeight = 304 -- 79
local createInputHeight = 44 -- 80
local createInputTop = 140 -- 81
local function OverlayActionButton(props) -- 85
	return React.createElement( -- 86
		"node", -- 86
		{ -- 86
			key = props.key, -- 86
			tag = props.tag, -- 86
			x = props.x, -- 86
			y = props.y or 20, -- 86
			width = props.width, -- 86
			height = 48, -- 86
			anchorX = 0, -- 86
			anchorY = 0, -- 86
			touchEnabled = true, -- 86
			swallowTouches = true, -- 86
			onTapped = props.onTapped -- 86
		}, -- 86
		React.createElement( -- 86
			"draw-node", -- 86
			{renderOrder = 2}, -- 86
			React.createElement( -- 86
				"polygon-shape", -- 86
				{ -- 86
					verts = roundedRectVerts(props.width, 48, 14), -- 86
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 86
					borderWidth = goTheme.borderWidth / 2, -- 86
					borderColor = props.danger and goTheme.danger or colors.border -- 86
				} -- 86
			) -- 86
		), -- 86
		React.createElement("label", { -- 86
			x = props.width / 2, -- 86
			y = 24, -- 86
			fontName = fontName, -- 86
			fontSize = props.fontSize or 17, -- 86
			text = props.text, -- 86
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 86
			renderOrder = 3 -- 86
		}) -- 86
	) -- 86
end -- 85
local function conciseDescription(text, limit) -- 94
	local length = (utf8.len(text)) or 0 -- 95
	if length <= limit then -- 95
		return text -- 96
	end -- 96
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 97
	return string.sub(text, 1, stop - 1) .. "…" -- 98
end -- 94
local function formatTransferBytes(bytes) -- 101
	if bytes < 1024 then -- 101
		return tostring(math.floor(bytes)) .. " B" -- 102
	end -- 102
	local value = bytes -- 103
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 104
	for ____, unit in ipairs(units) do -- 105
		value = value / 1024 -- 106
		if value < 1024 or unit == "TiB" then -- 106
			return (string.format("%.1f", value) .. " ") .. unit -- 107
		end -- 107
	end -- 107
	return tostring(math.floor(bytes)) .. " B" -- 109
end -- 101
local function fitDownloadProgress(text, width) -- 114
	local singleLine = (string.gsub(text, "[\r\n\t]+", " ")) -- 115
	local label = Label(fontName, 12, true) -- 116
	label.textWidth = -1 -- 117
	local low = 0 -- 118
	local high = (utf8.len(singleLine)) or 0 -- 119
	label.text = singleLine -- 120
	if label.width > width then -- 120
		while low < high do -- 120
			local mid = math.floor((low + high + 1) / 2) -- 123
			label.text = conciseDescription(singleLine, mid) -- 124
			if label.width <= width then -- 124
				low = mid -- 125
			else -- 125
				high = mid - 1 -- 126
			end -- 126
		end -- 126
		label.text = conciseDescription(singleLine, low) -- 128
	end -- 128
	local result = label.text -- 130
	label:cleanup() -- 131
	return result -- 132
end -- 114
function ____exports.startMobileFeed(options) -- 135
	local host, submitCreate, updatePanel, render, refreshDiscover -- 135
	local function getLocalEntries(dirtyProjectPath) -- 136
		return __TS__ArrayMap( -- 137
			options.getLocalEntries(dirtyProjectPath), -- 137
			function(____, entry) return __TS__ObjectAssign( -- 137
				{}, -- 137
				entry, -- 137
				{title = projectDisplayName(entry.workDir, entry.title)} -- 137
			) end -- 137
		) -- 137
	end -- 136
	local ____opt_2 = options.initialEntries -- 136
	local ____opt_0 = ____opt_2 and ____opt_2.discover -- 136
	local filterTags = ____opt_0 and ____opt_0.filterTags or ({}) -- 138
	local draft -- 139
	local tagPage = 0 -- 141
	local tagFocus = "" -- 142
	local catalogEntries = {} -- 143
	local filters = {} -- 144
	local function getDiscoverEntries() -- 145
		catalogEntries = options.getDiscoverEntries() -- 146
		filters = {} -- 147
		for ____, entry in ipairs(catalogEntries) do -- 148
			for ____, tag in ipairs(entry.tags or ({})) do -- 149
				if __TS__ArrayIndexOf(filters, tag) < 0 then -- 149
					filters[#filters + 1] = tag -- 150
				end -- 150
			end -- 150
		end -- 150
		if #filters == 0 then -- 150
			return catalogEntries -- 153
		end -- 153
		local priority = {"mobile-feed", "ktr-2026", "gamepad", "touch"} -- 154
		filters = __TS__ArrayConcat( -- 155
			__TS__ArrayFilter( -- 155
				priority, -- 155
				function(____, tag) return __TS__ArrayIndexOf(filters, tag) >= 0 end -- 155
			), -- 155
			__TS__ArraySort(__TS__ArrayFilter( -- 156
				filters, -- 156
				function(____, tag) return __TS__ArrayIndexOf(priority, tag) < 0 end -- 156
			)) -- 156
		) -- 156
		filterTags = __TS__ArrayFilter( -- 157
			filters, -- 157
			function(____, tag) return __TS__ArrayIndexOf(filterTags, tag) >= 0 end -- 157
		) -- 157
		if #filterTags == 0 then -- 157
			filterTags = {filters[1]} -- 158
		end -- 158
		if draft then -- 158
			draft = __TS__ArrayFilter( -- 160
				draft, -- 160
				function(____, tag) return __TS__ArrayIndexOf(filters, tag) >= 0 end -- 160
			) -- 160
			if #draft == 0 then -- 160
				draft = __TS__ArraySlice(filterTags) -- 161
			end -- 161
		end -- 161
		return filterDiscoverGames(catalogEntries, filterTags) -- 163
	end -- 145
	local onPlay = options.onPlay -- 165
	local onRemix = options.onRemix -- 166
	local prepare = options.prepare -- 167
	local syncDiscover = options.syncDiscover -- 168
	local canShare = App.platform ~= "Web" -- 169
	local canShutdown = App.platform == "Linux" or App.platform == "Windows" or App.platform == "macOS" -- 170
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 171
	local tab = "local" -- 172
	local index = 0 -- 173
	local drag = Vec2.zero -- 174
	local dragAxis = "none" -- 175
	local discoverError = "" -- 176
	local preparing = false -- 177
	local transitioning = false -- 178
	local prepareStatus = "" -- 179
	local prepareProgress = 0 -- 180
	local prepareTransferredBytes = 0 -- 181
	local prepareCanceled = false -- 182
	local synchronizing = false -- 183
	local syncConfirmation -- 184
	local syncFailure = "" -- 185
	local managementOpen = false -- 186
	local deleteConfirmation -- 187
	local deleteFailed = false -- 188
	local catalogSyncing = false -- 189
	local catalogStatus = "" -- 190
	local catalogStatusView -- 191
	local repairResourceId = "" -- 192
	local userSelectedTab = false -- 193
	local active = true -- 194
	local leaving = false -- 195
	local packagePanel -- 196
	local settingsOpen = false -- 197
	local createOpen = false -- 198
	local projectIndexOpen = false -- 199
	local indexSortCaches = {["local"] = {}, discover = {}} -- 200
	local createName = "" -- 201
	local createLanguage = "typescript" -- 202
	local dismissedCreateComposition = false -- 203
	local createError = "" -- 204
	local gamepadUsed = false -- 205
	local returnEntry = options.initialEntry -- 206
	local ____opt_4 = options.initialEntries -- 206
	local ____temp_8 = ____opt_4 and ____opt_4["local"] -- 208
	local ____opt_6 = options.initialEntries -- 208
	local rememberedEntries = {["local"] = ____temp_8, discover = ____opt_6 and ____opt_6.discover} -- 207
	local cardRef = reference() -- 211
	local neighborPages = {} -- 212
	local function showNeighbors(visible) -- 213
		for ____, page in ipairs(neighborPages) do -- 214
			page.visible = visible -- 214
		end -- 214
	end -- 213
	local mouthMask = reference() -- 216
	local launchRef = reference() -- 217
	local cableRef = reference() -- 218
	local slotRef = reference() -- 219
	local lastTouchTime = App.runningTime -- 220
	local guideShown = false -- 221
	local lastTapTime = -1 -- 222
	local transitionRevision = 0 -- 223
	local guidePlayed = false -- 224
	local function cancelGuide() -- 225
		lastTouchTime = App.runningTime -- 226
		guideShown = false -- 227
		local ____opt_9 = host:getChildByTag("go-gesture-guide") -- 227
		if ____opt_9 ~= nil then -- 227
			____opt_9:removeFromParent(true) -- 228
		end -- 228
	end -- 225
	local indexRef = reference() -- 230
	local infoRef = reference() -- 231
	local headerRef = reference() -- 232
	local menuRef = reference() -- 233
	local swapRef = reference() -- 234
	local gearRef = reference() -- 235
	local dragStartX = 0 -- 236
	local dragStartY = 0 -- 237
	local dragSampleTime = 0 -- 238
	local dragVelocityX = 0 -- 239
	local createInputRef = reference() -- 240
	local discover = getDiscoverEntries() -- 241
	local ____local = getLocalEntries() -- 242
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 244
	tab = initialLocation.tab -- 245
	index = initialLocation.index -- 246
	host = Node() -- 248
	host.tag = "mobile-feed" -- 249
	host.scaleX = App.devicePixelRatio -- 250
	host.scaleY = App.devicePixelRatio -- 251
	host:addTo(Director.systemUI) -- 252
	local function isActive() -- 254
		return active and not leaving and host.parent ~= nil -- 254
	end -- 254
	local settingsOverlay -- 256
	local mountSettings -- 257
	local function openSettings() -- 258
		if managementOpen then -- 258
			return -- 259
		end -- 259
		cancelGuide() -- 260
		if settingsOverlay ~= nil then -- 260
			settingsOverlay:removeFromParent(true) -- 261
		end -- 261
		settingsOpen = true -- 262
		if mountSettings ~= nil then -- 262
			mountSettings() -- 263
		end -- 263
	end -- 258
	local function closeSettings(immediate) -- 265
		if immediate == nil then -- 265
			immediate = false -- 265
		end -- 265
		if not settingsOpen then -- 265
			return -- 266
		end -- 266
		settingsOpen = false -- 267
		if gearRef.current then -- 267
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 268
		end -- 268
		local menu = menuRef.current -- 269
		local overlay = settingsOverlay -- 270
		if not menu or immediate or App.reducedMotion then -- 270
			if overlay ~= nil then -- 270
				overlay:removeFromParent(true) -- 272
			end -- 272
			return -- 273
		end -- 273
		menu.tag = "mobile-feed-settings-closing" -- 275
		menu:perform(Spawn( -- 276
			Opacity(0.16, menu.opacity, 0), -- 278
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 279
			Move( -- 280
				0.16, -- 280
				menu.position, -- 280
				Vec2(menu.x, menu.y + 6), -- 280
				Ease.InQuad -- 280
			) -- 280
		)) -- 280
		thread(function() -- 283
			sleep(0.16) -- 284
			if overlay and overlay.parent then -- 284
				overlay:removeFromParent(true) -- 285
			end -- 285
		end) -- 283
	end -- 265
	local function entries() -- 288
		return tab == "discover" and discover or ____local -- 288
	end -- 288
	local function current() -- 289
		return entries()[normalizeFeedIndex( -- 289
			index, -- 289
			#entries() -- 289
		) + 1] -- 289
	end -- 289
	local rememberedEntryKey = "" -- 290
	local function rememberCurrent() -- 291
		local item = current() -- 292
		if item == nil or not options.onCurrentEntryChanged then -- 292
			return -- 293
		end -- 293
		item.filterTags = tab == "discover" and filterTags or nil -- 294
		local ____opt_19 = item.filterTags -- 294
		local key = ((((((((____opt_19 and __TS__ArrayJoin(item.filterTags, ",") or "") .. "\n") .. item.kind) .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 295
		if key == rememberedEntryKey then -- 295
			return -- 296
		end -- 296
		rememberedEntryKey = key -- 297
		rememberedEntries[item.kind] = item -- 298
		options.onCurrentEntryChanged(item) -- 299
	end -- 291
	local function canEditCreate() -- 301
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 301
	end -- 301
	local createInput = createTextInput({ -- 302
		fontSize = math.floor(16 * mobileFontScale), -- 303
		singleLine = true, -- 304
		background = colors.background, -- 305
		getText = function() return createName end, -- 306
		setText = function(text) -- 307
			createName = text -- 308
		end, -- 307
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 310
		isEnabled = canEditCreate, -- 311
		onReturn = function() -- 312
			submitCreate() -- 313
			return true -- 314
		end -- 312
	}) -- 312
	local blurCreateInput = createInput.blur -- 317
	local function closeCreate() -- 318
		blurCreateInput() -- 319
		createOpen = false -- 320
		createName = "" -- 321
		createError = "" -- 322
		render() -- 323
	end -- 318
	local function openCreate() -- 325
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 325
			return -- 326
		end -- 326
		projectIndexOpen = false -- 327
		createOpen = true -- 328
		createLanguage = "typescript" -- 329
		createName = "" -- 330
		dismissedCreateComposition = false -- 331
		createError = "" -- 332
		render() -- 333
		createInput.deferFocus() -- 334
	end -- 325
	local function openProjectIndex() -- 336
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 336
			return -- 337
		end -- 337
		if tab == "local" then -- 337
			____local = getLocalEntries() -- 338
		end -- 338
		draft = nil -- 339
		projectIndexOpen = true -- 340
		render() -- 341
	end -- 336
	submitCreate = function() -- 343
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 343
			return -- 344
		end -- 344
		if createInput.isComposing() then -- 344
			return -- 345
		end -- 345
		local name = normalizeMobileProjectName(createName) -- 346
		if not name then -- 346
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 348
			render() -- 349
			return -- 350
		end -- 350
		local language = createLanguage -- 352
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 353
		blurCreateInput() -- 354
		createOpen = false -- 355
		createName = "" -- 356
		render() -- 357
		onRemix( -- 358
			draftEntry, -- 358
			function() return options.createProject(draftEntry.title, language) end -- 358
		) -- 358
	end -- 343
	local function openPackage(mode, path, pickOnOpen) -- 361
		if pickOnOpen == nil then -- 361
			pickOnOpen = false -- 361
		end -- 361
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 361
			return -- 373
		end -- 373
		projectIndexOpen = false -- 374
		settingsOpen = false -- 375
		render() -- 376
		packagePanel = startPackagePanel({ -- 377
			mode = mode, -- 378
			path = path, -- 379
			pickOnOpen = pickOnOpen, -- 380
			entry = current(), -- 381
			onNew = openCreate, -- 382
			onClosed = function() -- 383
				packagePanel = nil -- 384
			end, -- 383
			onImported = function(entry, play) -- 386
				if not isActive() then -- 386
					return -- 387
				end -- 387
				____local = getLocalEntries(entry.workDir) -- 388
				local imported = __TS__ArrayFind( -- 389
					____local, -- 389
					function(____, item) return item.workDir == entry.workDir end -- 389
				) or entry -- 389
				returnEntry = imported -- 390
				local location = resolveFeedLocation(____local, discover, imported) -- 391
				tab = "local" -- 392
				index = location.index -- 393
				render() -- 394
				if play then -- 394
					onPlay(imported) -- 395
				end -- 395
			end -- 386
		}) -- 386
	end -- 361
	local updateAvailable = Updater.getState().available -- 400
	local function openUpdate() -- 401
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 401
			return -- 402
		end -- 402
		if not Updater.getState().available then -- 402
			Updater.checkForUpdates() -- 403
		end -- 403
		updatePanel = createGoUpdaterPanel(function() -- 404
			updatePanel = nil -- 404
		end) -- 404
		updatePanel:addTo(Director.systemUI) -- 405
	end -- 401
	local receiveElapsed = 0 -- 407
	host:schedule(function(dt) -- 408
		receiveElapsed = receiveElapsed + dt -- 409
		if receiveElapsed < 0.5 then -- 409
			return false -- 410
		end -- 410
		receiveElapsed = 0 -- 411
		local available = Updater.getState().available -- 412
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 412
			updateAvailable = available -- 414
			render() -- 415
		end -- 415
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 415
			if not settingsOpen and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 415
				local guide = createGestureGuide(zh) -- 439
				guide.order = 500 -- 440
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 441
				host:addChild(guide) -- 442
				guideShown = true -- 443
				guidePlayed = true -- 444
			end -- 444
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 446
			if path ~= "" then -- 446
				openPackage("receive", path) -- 447
			end -- 447
		end -- 447
		return false -- 449
	end) -- 408
	local function setTab(next) -- 452
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 452
			return -- 453
		end -- 453
		userSelectedTab = true -- 454
		returnEntry = nil -- 455
		if tab == next then -- 455
			return -- 456
		end -- 456
		if createOpen then -- 456
			blurCreateInput() -- 458
			createOpen = false -- 459
			createName = "" -- 460
			createError = "" -- 461
		end -- 461
		local direction = next == "discover" and 1 or -1 -- 463
		local ____App_reducedMotion_21 -- 464
		if App.reducedMotion then -- 464
			____App_reducedMotion_21 = nil -- 464
		else -- 464
			____App_reducedMotion_21 = cardRef.current -- 464
		end -- 464
		local outgoing = ____App_reducedMotion_21 -- 464
		if outgoing ~= nil then -- 464
			outgoing:removeFromParent(false) -- 465
		end -- 465
		tab = next -- 466
		local target = rememberedEntries[next] -- 467
		local ____temp_24 -- 468
		if target == nil then -- 468
			____temp_24 = nil -- 468
		else -- 468
			____temp_24 = resolveFeedLocation(____local, discover, target) -- 468
		end -- 468
		local location = ____temp_24 -- 468
		index = (location and location.tab) == next and location.index or 0 -- 469
		render() -- 470
		if not App.reducedMotion then -- 470
			local incoming = launchRef.current -- 472
			if incoming then -- 472
				incoming:perform(Spawn( -- 474
					Opacity(0.24, 0, 1), -- 476
					Move( -- 477
						0.43, -- 477
						Vec2(incoming.x + direction * 52, incoming.y), -- 477
						incoming.position, -- 477
						Ease.OutBack -- 477
					), -- 477
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 478
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 479
				)) -- 479
			end -- 479
			local ____opt_27 = infoRef.current -- 479
			if ____opt_27 ~= nil then -- 479
				____opt_27:perform(Spawn( -- 482
					Opacity(0.31, 0, 1), -- 482
					Move( -- 482
						0.31, -- 482
						Vec2(0, -16), -- 482
						Vec2.zero, -- 482
						Ease.OutCubic -- 482
					) -- 482
				)) -- 482
			end -- 482
			local ____opt_29 = swapRef.current -- 482
			if ____opt_29 ~= nil then -- 482
				____opt_29:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 483
			end -- 483
			if outgoing then -- 483
				local ghost = Node() -- 485
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 486
				local disable -- 487
				disable = function(node) -- 487
					node.touchEnabled = false -- 488
					node:eachChild(function(child) -- 489
						disable(child) -- 490
						return false -- 491
					end) -- 489
				end -- 487
				disable(outgoing) -- 494
				ghost:addChild(outgoing) -- 495
				host:addChild(ghost) -- 496
				outgoing:perform(Spawn( -- 497
					Opacity(0.19, outgoing.opacity, 0), -- 497
					Move( -- 497
						0.19, -- 497
						outgoing.position, -- 497
						Vec2(-direction * 48, 0), -- 497
						Ease.OutCubic -- 497
					) -- 497
				)) -- 497
				thread(function() -- 498
					sleep(0.2) -- 499
					if ghost.parent then -- 499
						ghost:removeFromParent(true) -- 500
					end -- 500
				end) -- 498
			end -- 498
		end -- 498
	end -- 452
	local function activate(action, item) -- 505
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 505
			return -- 506
		end -- 506
		if item.importOnly and (action ~= "play" or item.installed) then -- 506
			return -- 507
		end -- 507
		if item.webPlayUrl then -- 507
			render() -- 509
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 510
			if url then -- 510
				App:openURL(url) -- 511
			end -- 511
			return -- 512
		end -- 512
		item.launchError = nil -- 514
		local function done() -- 515
			if item.importOnly then -- 515
				render() -- 516
				return -- 516
			end -- 516
			returnEntry = item -- 517
			local ____temp_31 -- 518
			if action == "play" then -- 518
				____temp_31 = onPlay(item) -- 518
			else -- 518
				____temp_31 = onRemix(item) -- 518
			end -- 518
			return ____temp_31 -- 518
		end -- 515
		if item.kind == "local" or item.installed then -- 515
			done() -- 521
			return -- 522
		end -- 522
		preparing = true -- 524
		prepareProgress = 0 -- 525
		prepareTransferredBytes = 0 -- 526
		prepareCanceled = false -- 527
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 528
		render() -- 529
		local repairIncomplete = repairResourceId == item.id -- 530
		repairResourceId = "" -- 531
		prepare( -- 532
			item, -- 532
			repairIncomplete, -- 532
			function(progress, message, transferredBytes) -- 532
				if not isActive() then -- 532
					return -- 533
				end -- 533
				prepareProgress = math.max( -- 534
					0, -- 534
					math.min(1, progress) -- 534
				) -- 534
				if transferredBytes ~= nil then -- 534
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 535
				end -- 535
				prepareStatus = message -- 536
				render() -- 537
			end, -- 532
			function(success, ready, message, repairable) -- 538
				if not isActive() then -- 538
					return -- 539
				end -- 539
				preparing = false -- 540
				if not success or not ready then -- 540
					repairResourceId = repairable and item.id or "" -- 542
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 543
					render() -- 544
					return -- 545
				end -- 545
				item.fileName = ready.fileName -- 547
				item.workDir = ready.workDir -- 548
				item.installed = true -- 549
				prepareStatus = "" -- 550
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 550
					done() -- 551
				else -- 551
					render() -- 552
				end -- 552
			end, -- 538
			function() return prepareCanceled or not isActive() end -- 553
		) -- 553
	end -- 505
	local function cancelPrepare() -- 555
		if not preparing or prepareCanceled then -- 555
			return -- 556
		end -- 556
		prepareCanceled = true -- 557
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 558
		render() -- 559
	end -- 555
	local function closeManagement() -- 561
		managementOpen = false -- 562
		deleteConfirmation = nil -- 563
		deleteFailed = false -- 564
		render() -- 565
	end -- 561
	local function cancelDelete() -- 567
		deleteConfirmation = nil -- 568
		deleteFailed = false -- 569
		render() -- 570
	end -- 567
	local function confirmDelete() -- 572
		local target = deleteConfirmation -- 573
		if not target or not managementOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 573
			return -- 574
		end -- 574
		local ____opt_32 = options.deleteProject -- 574
		if not (____opt_32 and ____opt_32(target)) then -- 574
			deleteFailed = true -- 576
			render() -- 577
			return -- 578
		end -- 578
		deleteConfirmation = nil -- 580
		deleteFailed = false -- 581
		managementOpen = false -- 582
		returnEntry = nil -- 583
		rememberedEntries["local"] = nil -- 584
		rememberedEntryKey = "" -- 585
		____local = getLocalEntries() -- 586
		discover = getDiscoverEntries() -- 587
		index = math.min( -- 588
			index, -- 588
			math.max(0, #____local - 1) -- 588
		) -- 588
		render() -- 589
	end -- 572
	local function openManagement() -- 591
		local item = current() -- 592
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 592
			return -- 594
		end -- 594
		managementOpen = not managementOpen -- 595
		render() -- 596
	end -- 591
	local function dismissSyncConfirmation() -- 598
		syncConfirmation = nil -- 598
		render() -- 598
	end -- 598
	local function synchronize(item, force) -- 599
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 599
			return -- 601
		end -- 601
		syncConfirmation = nil -- 602
		managementOpen = false -- 603
		preparing = true -- 604
		synchronizing = true -- 605
		prepareProgress = 0 -- 606
		prepareTransferredBytes = 0 -- 607
		prepareCanceled = false -- 608
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 609
		render() -- 610
		options.sync( -- 611
			item, -- 611
			force, -- 611
			function(progress, message, transferredBytes) -- 611
				if not isActive() then -- 611
					return -- 612
				end -- 612
				prepareProgress = math.max( -- 613
					0, -- 613
					math.min(1, progress) -- 613
				) -- 613
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 614
				prepareStatus = message -- 615
				render() -- 616
			end, -- 611
			function(success, ready, message, forceable) -- 617
				if not isActive() then -- 617
					return -- 618
				end -- 618
				preparing = false -- 619
				synchronizing = false -- 620
				if success and ready then -- 620
					____local = getLocalEntries(ready.workDir) -- 622
					discover = getDiscoverEntries() -- 623
					local sameEntry = __TS__ArrayFindIndex( -- 624
						____local, -- 624
						function(____, entry) return entry.fileName == item.fileName end -- 624
					) -- 624
					local sameResource = __TS__ArrayFindIndex( -- 625
						____local, -- 625
						function(____, entry) -- 625
							local ____opt_34 = entry.resource -- 625
							local ____temp_38 = ____opt_34 and ____opt_34.id -- 625
							local ____opt_36 = item.resource -- 625
							return ____temp_38 == (____opt_36 and ____opt_36.id) -- 625
						end -- 625
					) -- 625
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 626
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 627
				else -- 627
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 629
					if not force and forceable and not prepareCanceled then -- 629
						syncFailure = prepareStatus -- 631
						syncConfirmation = item -- 632
					end -- 632
				end -- 632
				render() -- 635
			end, -- 617
			function() return prepareCanceled or not isActive() end -- 636
		) -- 636
	end -- 599
	local function commit(action) -- 639
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 639
			return -- 640
		end -- 640
		if action == "play" or action == "remix" then -- 640
			local card = cardRef.current -- 642
			if card then -- 642
				card.position = Vec2.zero -- 643
			end -- 643
		end -- 643
		repeat -- 643
			local ____switch137 = action -- 643
			local ____cond137 = ____switch137 == "previous" or ____switch137 == "next" -- 643
			if ____cond137 then -- 643
				do -- 643
					returnEntry = nil -- 648
					local target = nextFeedIndex( -- 649
						index + (action == "next" and 1 or -1), -- 649
						#entries(), -- 649
						tab -- 649
					) -- 649
					if target == index then -- 649
						local card = cardRef.current -- 651
						if card then -- 651
							card.position = Vec2.zero -- 652
						end -- 652
						showNeighbors(false) -- 653
						return -- 654
					end -- 654
					transitionRevision = transitionRevision + 1 -- 656
					local revision = transitionRevision -- 656
					local duration = App.reducedMotion and 0 or 0.32 -- 657
					local function finish() -- 658
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 658
							return -- 659
						end -- 659
						index = target -- 660
						transitioning = false -- 661
						App:vibrate(0.012) -- 662
						render() -- 663
					end -- 658
					local card = cardRef.current -- 665
					if duration > 0 and card then -- 665
						transitioning = "browse" -- 667
						showNeighbors(true) -- 668
						card:perform(Move( -- 669
							duration, -- 669
							card.position, -- 669
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 669
							Ease.OutCubic -- 669
						)) -- 669
						thread(function() -- 670
							sleep(duration) -- 671
							finish() -- 672
						end) -- 670
					else -- 670
						finish() -- 674
					end -- 674
					return -- 675
				end -- 675
			end -- 675
			____cond137 = ____cond137 or ____switch137 == "play" -- 675
			if ____cond137 then -- 675
				do -- 675
					local item = current() -- 678
					local cartridge = launchRef.current -- 679
					local slot = slotRef.current -- 680
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 680
						activate("play", item) -- 682
						return -- 683
					end -- 683
					transitioning = "play" -- 685
					transitionRevision = transitionRevision + 1 -- 686
					local revision = transitionRevision -- 686
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 687
						local node = ref.current -- 688
						if node then -- 688
							node:perform(Opacity(0.16, node.opacity, 0)) -- 689
						end -- 689
					end -- 689
					local slotX = App.safeArea.left - 30 -- 691
					local mouthX = slotX + 143.5 -- 692
					local fit = math.min(1, 216 / cartridge.height) -- 693
					local halfWidth = cartridge.width * fit / 2 -- 694
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 695
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 696
					if slot then -- 696
						slot:stopAllActions() -- 698
						slot:perform(Spawn( -- 699
							Opacity(0.22, slot.opacity, 1), -- 699
							Move( -- 699
								0.22, -- 699
								slot.position, -- 699
								Vec2(slotX, cartridge.y - 140), -- 699
								Ease.OutCubic -- 699
							) -- 699
						)) -- 699
					end -- 699
					if mouthMask.current then -- 699
						mouthMask.current:perform(Move( -- 702
							0.22, -- 702
							mouthMask.current.position, -- 702
							Vec2(mouthX, 0), -- 702
							Ease.OutCubic -- 702
						)) -- 702
					end -- 702
					cartridge:stopAllActions() -- 704
					cartridge:perform(Sequence( -- 705
						Spawn( -- 706
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 707
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 708
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 709
						), -- 709
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 711
					)) -- 711
					thread(function() -- 713
						sleep(0.74) -- 714
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 714
							return -- 715
						end -- 715
						transitioning = false -- 716
						activate("play", item) -- 717
					end) -- 713
					return -- 719
				end -- 719
			end -- 719
			____cond137 = ____cond137 or ____switch137 == "remix" -- 719
			if ____cond137 then -- 719
				activate( -- 722
					"remix", -- 722
					current() -- 722
				) -- 722
				return -- 723
			end -- 723
			do -- 723
				return -- 725
			end -- 725
		until true -- 725
	end -- 639
	local function openAgentConfig() -- 729
		settingsOpen = false -- 730
		render() -- 731
		startMobileLLMManager({ -- 732
			coveredNode = host, -- 733
			selectedId = getMobileLLMSelection(), -- 734
			onSelected = function() -- 735
			end, -- 735
			onClose = function() -- 736
				if isActive() then -- 736
					render() -- 737
				end -- 737
			end -- 736
		}) -- 736
	end -- 729
	local function switchMode() -- 741
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 741
			return -- 742
		end -- 742
		leaving = true -- 743
		options.onSwitchMode() -- 744
	end -- 741
	host:slot("SwitchUIMode", switchMode) -- 746
	render = function(forResize) -- 747
		if forResize == nil then -- 747
			forResize = false -- 747
		end -- 747
		if not isActive() then -- 747
			return -- 748
		end -- 748
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 748
			transitionRevision = transitionRevision + 1 -- 751
			transitioning = false -- 752
		end -- 752
		catalogStatusView = nil -- 754
		settingsOverlay = nil -- 755
		cardRef = reference() -- 756
		neighborPages = {} -- 757
		mouthMask = reference() -- 758
		launchRef = reference() -- 759
		cableRef = reference() -- 760
		slotRef = reference() -- 761
		infoRef = reference() -- 762
		indexRef = reference() -- 763
		local safeContentWidth = App.safeArea.width - 40 -- 765
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 766
			300, -- 766
			math.floor(safeContentWidth * 0.42) -- 766
		) -- 766
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 767
		local ____createOpen_45 = createOpen -- 768
		if ____createOpen_45 then -- 768
			local ____opt_43 = createInputRef.current -- 768
			____createOpen_45 = (____opt_43 and ____opt_43.width) == expectedInputWidth -- 768
		end -- 768
		local keptInput = ____createOpen_45 and createInputRef.current or nil -- 768
		local restoreFocus = createInput.isFocused() -- 769
		if keptInput ~= nil then -- 769
			keptInput:removeFromParent(false) -- 770
		end -- 770
		if not keptInput then -- 770
			createInput.unmount() -- 772
			createInputRef = reference() -- 773
		end -- 773
		local createPanelRef = reference() -- 775
		host:removeAllChildren() -- 776
		host.scaleX = App.devicePixelRatio -- 777
		host.scaleY = App.devicePixelRatio -- 778
		local ____App_visualSize_48 = App.visualSize -- 779
		local width = ____App_visualSize_48.width -- 779
		local height = ____App_visualSize_48.height -- 779
		local safe = App.safeArea -- 780
		local left = safe.left -- 781
		local bottom = safe.bottom -- 782
		local usableWidth = safe.width -- 783
		local usableHeight = safe.height -- 784
		local wide = usableWidth >= 760 -- 785
		local compact = not wide and usableHeight < 700 -- 786
		local shortLandscape = wide and usableHeight < 500 -- 787
		local data = entries() -- 789
		index = normalizeFeedIndex(index, #data) -- 790
		local item = current() -- 791
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (#catalogEntries > 0 and (zh and "没有匹配的作品，请调整筛选" or "No matches. Change filters.") or (zh and "暂无移动作品" or "No mobile games yet"))) -- 792
		rememberCurrent() -- 796
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 797
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 798
		local infoHeight = 132 -- 799
		local bottomSpace = horizontal and 28 or math.max( -- 800
			48, -- 800
			math.min(80, usableHeight * 0.09) -- 800
		) -- 800
		local actionsY = bottom + bottomSpace -- 801
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 802
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 803
		local descriptionY = infoTop - 24 -- 804
		local headerHeight = 76 -- 807
		local indexSpace = 26 -- 808
		local availableHeight = horizontal and math.max(1, usableHeight - headerHeight - indexSpace) or bottom + usableHeight - 66 - (infoTop + 24) -- 809
		local coverScale = horizontal and math.min( -- 812
			1.278, -- 813
			math.max(1, usableWidth * 0.48 - 48) / 236, -- 813
			math.max(1, availableHeight - 24) / 308 -- 813
		) or math.max( -- 813
			0.4, -- 814
			math.min(1.278, (usableWidth - 52) * 0.9 / 236, (availableHeight - 48) * 0.9 / 308) -- 814
		) -- 814
		local coverWidth = 236 * coverScale -- 815
		local coverHeight = 308 * coverScale -- 816
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 817
		local coverY = (horizontal and bottom + indexSpace or infoTop + 24) + (availableHeight - coverHeight) / 2 -- 818
		local restCoverY = coverY + coverHeight / 2 -- 819
		local gestureHintY = bottom + 18 -- 820
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 822
		local canDelete = (item and item.kind) == "local" and not not item.workDir and not not item.fileName and options.deleteProject ~= nil -- 823
		local canManage = (item and item.kind) == "local" and (canShare or canSync or canDelete) -- 824
		local actionHeight = 44 -- 825
		local actionFontSize = math.floor(15 * mobileFontScale) -- 826
		local actionGap = 6 -- 827
		local actionWidth = math.min( -- 828
			106, -- 828
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 828
		) -- 828
		local pages = visibleFeedPages(index, #data, tab) -- 829
		local headerRenderOrder = 1000 -- 830
		local ____array_55 = __TS__SparseArrayNew( -- 830
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 832
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 833
		) -- 833
		__TS__SparseArrayPush( -- 833
			____array_55, -- 833
			{tag = "mobile-feed-index-menu", icon = "files", text = zh and "作品目录" or "Game index", run = openProjectIndex}, -- 834
			{ -- 835
				tag = "mobile-feed-import", -- 835
				icon = "plus", -- 835
				text = zh and "导入作品包" or "Import package", -- 835
				run = function() return openPackage("add", nil, true) end -- 835
			}, -- 835
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 836
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 837
		) -- 837
		local settingsActions = {__TS__SparseArraySpread(____array_55)} -- 831
		local onShutdown = options.onShutdown -- 839
		if canShutdown and onShutdown then -- 839
			settingsActions[#settingsActions + 1] = { -- 840
				tag = "mobile-engine-shutdown", -- 841
				icon = "close", -- 841
				text = zh and "关闭引擎" or "Quit engine", -- 841
				run = function() -- 841
					if isActive() and host.visible and HttpServer.wsConnectionCount == 0 then -- 841
						onShutdown() -- 842
					end -- 842
				end -- 841
			} -- 841
		end -- 841
		local settingsRowHeight = math.max( -- 845
			26, -- 845
			math.min( -- 845
				48, -- 845
				math.floor((usableHeight - 76) / #settingsActions) -- 845
			) -- 845
		) -- 845
		local settingsHeight = 12 + #settingsActions * settingsRowHeight -- 846
		local function feedInputBlocked() -- 849
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 849
		end -- 849
		local ____toNode_120 = toNode -- 852
		local ____React_createElement_119 = React.createElement -- 852
		local ____array_118 = __TS__SparseArrayNew( -- 852
			"node", -- 852
			{ -- 852
				tag = "mobile-feed-scene", -- 852
				x = -width / 2, -- 852
				y = -height / 2, -- 852
				width = width, -- 852
				height = height, -- 852
				anchorX = 0, -- 852
				anchorY = 0, -- 852
				touchEnabled = true, -- 852
				onTapBegan = function() -- 852
					if feedInputBlocked() then -- 852
						return -- 863
					end -- 863
					cancelGuide() -- 864
					drag = Vec2.zero -- 865
					dragAxis = "none" -- 866
					dragSampleTime = App.runningTime -- 867
					dragVelocityX = 0 -- 868
					local ____opt_56 = cardRef.current -- 868
					if ____opt_56 ~= nil then -- 868
						____opt_56:stopAllActions() -- 869
					end -- 869
					local ____opt_58 = launchRef.current -- 869
					if ____opt_58 ~= nil then -- 869
						____opt_58:stopAllActions() -- 870
					end -- 870
					local ____opt_60 = slotRef.current -- 870
					if ____opt_60 ~= nil then -- 870
						____opt_60:stopAllActions() -- 871
					end -- 871
					local ____opt_62 = cableRef.current -- 871
					if ____opt_62 ~= nil then -- 871
						____opt_62:stopAllActions() -- 872
					end -- 872
					local ____opt_64 = launchRef.current -- 872
					dragStartX = (____opt_64 and ____opt_64.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 873
					local ____opt_66 = cardRef.current -- 873
					dragStartY = ____opt_66 and ____opt_66.y or 0 -- 874
					if indexRef.current then -- 874
						indexRef.current.opacity = 1 -- 875
					end -- 875
				end, -- 862
				onTapMoved = function(touch) -- 862
					if feedInputBlocked() then -- 862
						return -- 878
					end -- 878
					drag = drag:add(touch.delta) -- 879
					local elapsed = App.runningTime - dragSampleTime -- 880
					if elapsed > 0 then -- 880
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 881
					end -- 881
					dragSampleTime = App.runningTime -- 882
					if dragAxis == "none" and math.max( -- 882
						math.abs(drag.x), -- 883
						math.abs(drag.y) -- 883
					) >= 12 then -- 883
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 884
						if dragAxis == "vertical" then -- 884
							showNeighbors(true) -- 885
						end -- 885
						if dragAxis == "horizontal" and infoRef.current then -- 885
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 886
						end -- 886
					end -- 886
					if not preparing and not transitioning and cardRef.current then -- 886
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 889
						if dragAxis == "horizontal" and slotRef.current then -- 889
							local distance = drag.x + dragStartX / 0.3 -- 891
							local progress = math.max( -- 892
								0, -- 892
								math.min(1, -distance / 115) -- 892
							) -- 892
							slotRef.current.opacity = math.min(1, progress * 2) -- 893
							slotRef.current.x = left - 220 + progress * 190 -- 894
							if launchRef.current then -- 894
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 896
									distance * 0.3, -- 896
									42, -- 896
									math.max(0, width - 70 - coverX - coverWidth) -- 896
								)) -- 896
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 897
								local ____launchRef_current_69 = launchRef.current -- 898
								local ____temp_68 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 898
								launchRef.current.scaleY = ____temp_68 -- 898
								____launchRef_current_69.scaleX = ____temp_68 -- 898
								slotRef.current.y = launchRef.current.y - 140 -- 899
								local cable = cableRef.current -- 900
								if cable then -- 900
									local reach = math.max( -- 902
										0, -- 902
										math.min(1, distance / 115) -- 902
									) -- 902
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 903
									cable.opacity = reach -- 904
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 905
								end -- 905
							end -- 905
						end -- 905
						cardRef.current.position = offset -- 909
					end -- 909
				end, -- 877
				onTapEnded = function() -- 877
					if feedInputBlocked() then -- 877
						return -- 913
					end -- 913
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 914
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 914
						lastTapTime = -1 -- 916
						commit("remix") -- 917
						return -- 918
					end -- 918
					lastTapTime = isTap and App.runningTime or -1 -- 920
					local action = resolveFeedGesture( -- 921
						dragAxis == "horizontal" and drag.x or 0, -- 922
						dragAxis == "vertical" and drag.y or 0, -- 923
						usableWidth, -- 924
						usableHeight, -- 925
						false, -- 926
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 927
					) -- 927
					drag = Vec2.zero -- 929
					dragAxis = "none" -- 930
					if indexRef.current then -- 930
						indexRef.current.opacity = 1 -- 931
					end -- 931
					if action == "remix" then -- 931
						local cable = cableRef.current -- 933
						local card = launchRef.current -- 933
						local item = current() -- 933
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 933
							transitioning = "remix" -- 935
							transitionRevision = transitionRevision + 1 -- 936
							local revision = transitionRevision -- 936
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 937
							cable:perform(Spawn( -- 938
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 938
								Opacity(0.12, cable.opacity, 1) -- 938
							)) -- 938
							thread(function() -- 939
								sleep(0.24) -- 940
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 940
									return -- 941
								end -- 941
								App:vibrate(0.012) -- 942
								sleep(0.12) -- 943
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 943
									return -- 944
								end -- 944
								transitioning = false -- 945
								render() -- 946
								activate("remix", item) -- 947
							end) -- 939
							return -- 949
						end -- 949
					end -- 949
					if action ~= "play" then -- 949
						local duration = App.reducedMotion and 0 or 0.23 -- 953
						local slot = slotRef.current -- 954
						local launch = launchRef.current -- 955
						local info = infoRef.current -- 956
						local cable = cableRef.current -- 957
						if cable then -- 957
							cable:perform(Spawn( -- 958
								Opacity(duration, cable.opacity, 0), -- 958
								Move( -- 958
									duration, -- 958
									cable.position, -- 958
									Vec2(width + 8, cable.y), -- 958
									Ease.OutCubic -- 958
								) -- 958
							)) -- 958
						end -- 958
						if slot then -- 958
							slot:perform(Spawn( -- 960
								Opacity(duration, slot.opacity, 0), -- 961
								Move( -- 961
									duration, -- 961
									slot.position, -- 961
									Vec2(left - 220, slot.y), -- 961
									Ease.OutCubic -- 961
								) -- 961
							)) -- 961
						end -- 961
						if launch then -- 961
							launch:perform(Spawn( -- 964
								Move( -- 966
									duration, -- 966
									launch.position, -- 966
									Vec2(coverX + coverWidth / 2, restCoverY), -- 966
									Ease.OutCubic -- 966
								), -- 966
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 967
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 968
							)) -- 968
						end -- 968
						if info then -- 968
							info:perform(Opacity(duration, info.opacity, 1)) -- 971
						end -- 971
					end -- 971
					if action == "none" and cardRef.current then -- 971
						local card = cardRef.current -- 974
						showNeighbors(false) -- 975
						if card.y ~= 0 then -- 975
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 976
						end -- 976
					end -- 976
					commit(action) -- 978
				end, -- 912
				onMouseWheel = function(delta) -- 912
					if feedInputBlocked() then -- 912
						return -- 981
					end -- 981
					cancelGuide() -- 982
					commit(delta.y > 0 and "previous" or "next") -- 983
				end -- 980
			}, -- 980
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 980
			React.createElement( -- 980
				"node", -- 980
				{ -- 980
					order = 1, -- 980
					tag = "mobile-feed-slot", -- 980
					ref = slotRef, -- 980
					x = left - 220, -- 980
					y = coverY + (coverHeight - 280) / 2, -- 980
					opacity = 0 -- 980
				}, -- 980
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 980
			), -- 980
			React.createElement( -- 980
				"node", -- 980
				{ -- 980
					tag = "mobile-feed-remix-cable", -- 980
					ref = cableRef, -- 980
					x = width + 8, -- 980
					y = coverY + coverHeight / 2, -- 980
					opacity = 0, -- 980
					order = 3 -- 980
				}, -- 980
				React.createElement(RoundedSurface, { -- 980
					x = 0, -- 980
					y = -32, -- 980
					width = 16, -- 980
					height = 64, -- 980
					radius = 3, -- 980
					fillColor = 4280695863, -- 980
					borderWidth = goTheme.borderWidth, -- 980
					borderColor = 4285895812 -- 980
				}), -- 980
				React.createElement( -- 980
					"draw-node", -- 980
					{onMount = function(board) -- 980
						do -- 980
							local pin = 0 -- 993
							while pin < 8 do -- 993
								local lane = pin - 3.5 -- 994
								local y = lane * 7 -- 995
								local endY = lane * 14 -- 996
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 997
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 998
								board:drawPolyline( -- 999
									{ -- 999
										Vec2(10, y), -- 999
										Vec2(bend, y), -- 999
										Vec2( -- 999
											bend + math.abs(endY - y), -- 999
											endY -- 999
										), -- 999
										Vec2(width + 8, endY) -- 999
									}, -- 999
									1.15, -- 999
									copper, -- 999
									false -- 999
								) -- 999
								board:drawSegment( -- 1000
									Vec2(-2, y), -- 1000
									Vec2(8, y), -- 1000
									1.9, -- 1000
									Color(goTheme.brand) -- 1000
								) -- 1000
								local via = Vec2( -- 1001
									bend + math.abs(endY - y), -- 1001
									endY -- 1001
								) -- 1001
								board:drawDot(via, 2.6, copper) -- 1002
								board:drawDot( -- 1003
									via, -- 1003
									1.1, -- 1003
									Color(goTheme.panel) -- 1003
								) -- 1003
								pin = pin + 1 -- 993
							end -- 993
						end -- 993
					end} -- 992
				) -- 992
			) -- 992
		) -- 992
		local ____React_createElement_114 = React.createElement -- 992
		local ____array_113 = __TS__SparseArrayNew( -- 992
			"node", -- 992
			{visible = not projectIndexOpen, order = 2}, -- 992
			React.createElement( -- 992
				"node", -- 992
				{ -- 992
					order = 100, -- 992
					width = width, -- 992
					height = height, -- 992
					anchorX = 0, -- 992
					anchorY = 0, -- 992
					touchEnabled = true, -- 992
					swallowTouches = false, -- 992
					onTapFilter = function(touch) -- 992
						touch.enabled = false -- 1017
						cancelGuide() -- 1018
					end -- 1016
				} -- 1016
			) -- 1016
		) -- 1016
		local ____createOpen_87 -- 1021
		if createOpen then -- 1021
			____createOpen_87 = nil -- 1021
		else -- 1021
			local ____temp_86 -- 1021
			if item ~= nil then -- 1021
				local ____React_createElement_85 = React.createElement -- 1021
				local ____temp_84 = { -- 1021
					width = width, -- 1021
					height = height, -- 1021
					anchorX = 0, -- 1021
					anchorY = 0, -- 1021
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - headerHeight, radius = 0}) -- 1021
				} -- 1021
				local ____React_createElement_83 = React.createElement -- 1021
				local ____temp_81 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 1021
				local ____TS__ArrayMap_result_82 = __TS__ArrayMap( -- 1030
					pages, -- 1030
					function(____, page) -- 1030
						local entry = data[page.index + 1] -- 1031
						local activePage = page.offset == 0 -- 1032
						if not activePage then -- 1032
							return React.createElement( -- 1033
								"node", -- 1033
								{ -- 1033
									y = -page.offset * usableHeight, -- 1033
									visible = false, -- 1033
									onMount = function(node) -- 1033
										neighborPages[#neighborPages + 1] = node -- 1034
									end -- 1034
								}, -- 1034
								React.createElement(Cartridge, { -- 1034
									entry = entry, -- 1034
									x = coverX, -- 1034
									y = coverY, -- 1034
									width = coverWidth, -- 1034
									height = coverHeight -- 1034
								}) -- 1034
							) -- 1034
						end -- 1034
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 1038
						local authorRef = reference() -- 1039
						local ____React_createElement_79 = React.createElement -- 1039
						local ____React_createElement_result_78 = React.createElement( -- 1039
							"clip-node", -- 1039
							{stencil = React.createElement( -- 1039
								"node", -- 1039
								{ref = activePage and mouthMask or nil}, -- 1039
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 1039
							)}, -- 1039
							React.createElement( -- 1039
								"node", -- 1039
								{ -- 1039
									tag = activePage and "mobile-feed-cartridge" or nil, -- 1039
									ref = activePage and launchRef or nil, -- 1039
									x = coverX + coverWidth / 2, -- 1039
									y = coverY + coverHeight / 2, -- 1039
									width = coverWidth, -- 1039
									height = coverHeight, -- 1039
									anchorX = 0.5, -- 1039
									anchorY = 0.5 -- 1039
								}, -- 1039
								React.createElement(Cartridge, { -- 1039
									entry = entry, -- 1039
									x = 0, -- 1039
									y = 0, -- 1039
									width = coverWidth, -- 1039
									height = coverHeight -- 1039
								}) -- 1039
							) -- 1039
						) -- 1039
						local ____temp_70 -- 1056
						if #data > 0 then -- 1056
							____temp_70 = React.createElement( -- 1056
								"node", -- 1056
								{ -- 1056
									tag = activePage and "mobile-feed-index" or nil, -- 1056
									ref = activePage and indexRef or nil, -- 1056
									x = coverX + coverWidth / 2 - 40, -- 1056
									y = horizontal and coverY - indexSpace or infoTop + 28, -- 1056
									width = 80, -- 1056
									height = 24, -- 1056
									anchorX = 0, -- 1056
									anchorY = 0, -- 1056
									touchEnabled = activePage, -- 1056
									swallowTouches = true, -- 1056
									onMount = pressFeedback, -- 1056
									onTapped = openProjectIndex -- 1056
								}, -- 1056
								React.createElement( -- 1056
									"label", -- 1056
									{ -- 1056
										x = 40, -- 1056
										y = 12, -- 1056
										fontName = fontName, -- 1056
										fontSize = 10, -- 1056
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 1056
										color3 = goTheme.muted -- 1056
									} -- 1056
								) -- 1056
							) -- 1056
						else -- 1056
							____temp_70 = nil -- 1080
						end -- 1080
						local ____React_createElement_77 = React.createElement -- 1080
						local ____array_76 = __TS__SparseArrayNew( -- 1080
							"node", -- 1080
							{ref = activePage and infoRef or nil}, -- 1080
							React.createElement( -- 1080
								"label", -- 1080
								{ -- 1080
									tag = activePage and "mobile-feed-current-title" or nil, -- 1080
									x = infoX, -- 1080
									y = infoTop, -- 1080
									anchorX = 0, -- 1080
									fontName = goTheme.headingFont, -- 1080
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 1080
									text = conciseDescription( -- 1080
										displayTitle, -- 1089
										math.floor(infoWidth / 24) -- 1089
									), -- 1089
									textWidth = -1, -- 1089
									color3 = goTheme.text, -- 1089
									alignment = "Left" -- 1089
								} -- 1089
							), -- 1089
							React.createElement( -- 1089
								Description, -- 1094
								{ -- 1094
									text = entry.description or "", -- 1094
									x = infoX, -- 1094
									y = descriptionY, -- 1094
									width = infoWidth, -- 1094
									active = activePage, -- 1094
									onExpand = function(expanded, extraHeight) -- 1094
										if not activePage then -- 1094
											return -- 1101
										end -- 1101
										local offset = expanded and extraHeight or 0 -- 1102
										local duration = App.reducedMotion and 0 or 0.26 -- 1103
										local info = infoRef.current -- 1104
										local author = authorRef.current -- 1105
										local count = indexRef.current -- 1106
										local cart = launchRef.current -- 1107
										if info then -- 1107
											info:perform(Move( -- 1108
												duration, -- 1108
												info.position, -- 1108
												Vec2(0, offset), -- 1108
												Ease.OutCubic -- 1108
											)) -- 1108
										end -- 1108
										if author then -- 1108
											author:perform(Move( -- 1110
												duration, -- 1112
												author.position, -- 1113
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1114
												Ease.OutCubic -- 1115
											)) -- 1115
										end -- 1115
										if not horizontal then -- 1115
											restCoverY = coverY + coverHeight / 2 + offset -- 1119
											if cart then -- 1119
												cart:perform(Move( -- 1120
													duration, -- 1120
													cart.position, -- 1120
													Vec2(cart.x, restCoverY), -- 1120
													Ease.OutCubic -- 1120
												)) -- 1120
											end -- 1120
											if count then -- 1120
												count:perform(Move( -- 1121
													duration, -- 1121
													count.position, -- 1121
													Vec2(count.x, infoTop + 28 + offset), -- 1121
													Ease.OutCubic -- 1121
												)) -- 1121
											end -- 1121
										end -- 1121
									end -- 1100
								} -- 1100
							) -- 1100
						) -- 1100
						local ____React_createElement_75 = React.createElement -- 1100
						local ____temp_74 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 1100
						local ____temp_71 -- 1126
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1126
							____temp_71 = React.createElement( -- 1126
								"node", -- 1126
								nil, -- 1126
								React.createElement( -- 1126
									"draw-node", -- 1126
									{x = 13, y = 22}, -- 1126
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1126
								), -- 1126
								React.createElement("label", { -- 1126
									x = 13, -- 1126
									y = 22, -- 1126
									fontName = fontName, -- 1126
									fontSize = 13, -- 1126
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1126
									color3 = 16777215 -- 1126
								}), -- 1126
								React.createElement( -- 1126
									"label", -- 1126
									{ -- 1126
										x = 36, -- 1126
										y = 22, -- 1126
										anchorX = 0, -- 1126
										fontName = fontName, -- 1126
										fontSize = 14, -- 1126
										text = conciseDescription( -- 1126
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1134
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1134
										), -- 1134
										color3 = goTheme.text, -- 1134
										alignment = "Left" -- 1134
									} -- 1134
								) -- 1134
							) -- 1134
						else -- 1134
							____temp_71 = nil -- 1137
						end -- 1137
						local ____temp_72 -- 1138
						if activePage and canManage then -- 1138
							____temp_72 = React.createElement(MobileButton, { -- 1138
								tag = "mobile-feed-manage", -- 1138
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1138
								y = 0, -- 1138
								width = actionWidth, -- 1138
								height = actionHeight, -- 1138
								fontSize = actionFontSize, -- 1138
								text = zh and "管理" or "Manage", -- 1138
								disabled = preparing or transitioning ~= false, -- 1138
								onTapped = openManagement -- 1138
							}) -- 1138
						else -- 1138
							____temp_72 = nil -- 1142
						end -- 1142
						local ____temp_73 -- 1143
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1143
							____temp_73 = React.createElement( -- 1143
								MobileButton, -- 1144
								{ -- 1144
									tag = activePage and "mobile-feed-remix" or nil, -- 1144
									x = infoWidth - 2 * actionWidth - actionGap, -- 1144
									y = 0, -- 1144
									width = actionWidth, -- 1144
									height = actionHeight, -- 1144
									fontSize = actionFontSize, -- 1144
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1144
									disabled = not activePage or preparing or transitioning ~= false, -- 1144
									onTapped = function() return commit("remix") end -- 1144
								} -- 1144
							) -- 1144
						else -- 1144
							____temp_73 = nil -- 1155
						end -- 1155
						__TS__SparseArrayPush( -- 1155
							____array_76, -- 1155
							____React_createElement_75( -- 1155
								"node", -- 1155
								____temp_74, -- 1155
								____temp_71, -- 1155
								____temp_72, -- 1155
								____temp_73, -- 1155
								React.createElement( -- 1155
									MobileButton, -- 1156
									{ -- 1156
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1156
										x = infoWidth - actionWidth, -- 1156
										y = 0, -- 1156
										width = actionWidth, -- 1156
										height = actionHeight, -- 1156
										fontSize = actionFontSize, -- 1156
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1156
										primary = true, -- 1156
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1156
										onTapped = function() return commit("play") end -- 1156
									} -- 1156
								) -- 1156
							) -- 1156
						) -- 1156
						return ____React_createElement_79( -- 1040
							"node", -- 1040
							nil, -- 1040
							____React_createElement_result_78, -- 1040
							____temp_70, -- 1040
							____React_createElement_77(__TS__SparseArraySpread(____array_76)) -- 1040
						) -- 1040
					end -- 1030
				) -- 1030
				local ____temp_80 -- 1175
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1175
					____temp_80 = React.createElement("label", { -- 1175
						x = infoX, -- 1175
						y = gestureHintY, -- 1175
						anchorX = 0, -- 1175
						fontName = fontName, -- 1175
						fontSize = 11, -- 1175
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and "方向键选择 · L2/R2 翻卡" or "D-pad: Select · L2/R2: Browse")), -- 1175
						textWidth = infoWidth, -- 1175
						alignment = "Left", -- 1175
						color3 = goTheme.muted -- 1175
					}) -- 1175
				else -- 1175
					____temp_80 = nil -- 1194
				end -- 1194
				____temp_86 = ____React_createElement_85( -- 1021
					"clip-node", -- 1021
					____temp_84, -- 1021
					____React_createElement_83("node", ____temp_81, ____TS__ArrayMap_result_82, ____temp_80) -- 1021
				) -- 1021
			else -- 1021
				____temp_86 = React.createElement( -- 1197
					"node", -- 1197
					nil, -- 1197
					React.createElement("label", { -- 1197
						x = left + usableWidth / 2, -- 1197
						y = bottom + usableHeight / 2 + 20, -- 1197
						fontName = fontName, -- 1197
						fontSize = 22, -- 1197
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1197
						color3 = goTheme.text -- 1197
					}), -- 1197
					React.createElement("label", { -- 1197
						x = left + usableWidth / 2, -- 1197
						y = bottom + usableHeight / 2 - 28, -- 1197
						fontName = fontName, -- 1197
						fontSize = 14, -- 1197
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1197
						textWidth = usableWidth - 48, -- 1197
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1197
					}) -- 1197
				) -- 1197
			end -- 1197
			____createOpen_87 = ____temp_86 -- 1021
		end -- 1021
		__TS__SparseArrayPush(____array_113, ____createOpen_87) -- 1021
		local ____temp_88 -- 1218
		if not createOpen and item == nil and tab == "local" then -- 1218
			____temp_88 = React.createElement( -- 1218
				"node", -- 1218
				nil, -- 1218
				React.createElement(MobileButton, { -- 1218
					tag = "mobile-empty-new", -- 1218
					x = left + 20, -- 1218
					y = bottom + 24, -- 1218
					width = (usableWidth - 52) / 2, -- 1218
					text = zh and "新建作品" or "New game", -- 1218
					onTapped = openCreate -- 1218
				}), -- 1218
				React.createElement( -- 1218
					MobileButton, -- 1228
					{ -- 1228
						tag = "mobile-empty-import", -- 1228
						x = left + 32 + (usableWidth - 52) / 2, -- 1228
						y = bottom + 24, -- 1228
						width = (usableWidth - 52) / 2, -- 1228
						text = zh and "导入作品包" or "Import package", -- 1228
						fontSize = 15, -- 1228
						primary = true, -- 1228
						onTapped = function() return openPackage("add", nil, true) end -- 1228
					} -- 1228
				) -- 1228
			) -- 1228
		else -- 1228
			____temp_88 = nil -- 1239
		end -- 1239
		__TS__SparseArrayPush(____array_113, ____temp_88) -- 1239
		local ____temp_89 -- 1240
		if item == nil and tab == "discover" and syncDiscover then -- 1240
			____temp_89 = React.createElement( -- 1240
				MobileButton, -- 1241
				{ -- 1241
					tag = "mobile-feed-empty-index", -- 1241
					x = left + (usableWidth - 160) / 2, -- 1241
					y = bottom + 24, -- 1241
					width = 160, -- 1241
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1241
					onTapped = function() -- 1241
						if discoverError ~= "" then -- 1241
							refreshDiscover(true) -- 1247
						else -- 1247
							openProjectIndex() -- 1247
						end -- 1247
					end -- 1247
				} -- 1247
			) -- 1247
		else -- 1247
			____temp_89 = nil -- 1249
		end -- 1249
		__TS__SparseArrayPush(____array_113, ____temp_89) -- 1249
		local ____React_createElement_92 = React.createElement -- 1249
		local ____array_91 = __TS__SparseArrayNew( -- 1249
			"node", -- 1249
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1249
			React.createElement(RoundedSurface, { -- 1249
				x = 0, -- 1249
				y = bottom + usableHeight - headerHeight, -- 1249
				width = width, -- 1249
				height = height - bottom - usableHeight + headerHeight, -- 1249
				radius = 0, -- 1249
				fillColor = goTheme.backgroundTop -- 1249
			}), -- 1249
			React.createElement( -- 1249
				"node", -- 1249
				{ -- 1249
					tag = "mobile-feed-scene-toggle", -- 1249
					x = left + 20, -- 1249
					y = bottom + usableHeight - 58, -- 1249
					width = 140, -- 1249
					height = 40, -- 1249
					anchorX = 0, -- 1249
					anchorY = 0, -- 1249
					touchEnabled = not preparing and not transitioning, -- 1249
					swallowTouches = true, -- 1249
					onMount = pressFeedback, -- 1249
					onTapped = function() -- 1249
						____local = getLocalEntries() -- 1271
						setTab(tab == "local" and "discover" or "local") -- 1272
					end -- 1270
				}, -- 1270
				React.createElement( -- 1270
					"node", -- 1270
					{ref = swapRef, x = 8, y = 20}, -- 1270
					React.createElement(GoIcon, { -- 1270
						name = "swap", -- 1270
						x = -8, -- 1270
						y = -8, -- 1270
						size = 16, -- 1270
						color = goTheme.brand -- 1270
					}) -- 1270
				), -- 1270
				React.createElement("label", { -- 1270
					x = 27, -- 1270
					y = 20, -- 1270
					anchorX = 0, -- 1270
					fontName = goTheme.headingFont, -- 1270
					fontSize = 17, -- 1270
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1270
					color3 = goTheme.text, -- 1270
					alignment = "Left" -- 1270
				}), -- 1270
				React.createElement("label", { -- 1270
					x = zh and 76 or 104, -- 1270
					y = 20, -- 1270
					anchorX = 0, -- 1270
					fontName = fontName, -- 1270
					fontSize = 11, -- 1270
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1270
					color3 = goTheme.muted, -- 1270
					alignment = "Left" -- 1270
				}) -- 1270
			) -- 1270
		) -- 1270
		local ____options_createProject_90 -- 1299
		if options.createProject then -- 1299
			____options_createProject_90 = React.createElement(MobileNewButton, { -- 1299
				tag = "mobile-feed-create", -- 1299
				x = left + usableWidth - 140, -- 1299
				y = bottom + usableHeight - 54, -- 1299
				text = zh and "制造" or "Create", -- 1299
				onTapped = openCreate -- 1299
			}) -- 1299
		else -- 1299
			____options_createProject_90 = nil -- 1307
		end -- 1307
		__TS__SparseArrayPush( -- 1307
			____array_91, -- 1307
			____options_createProject_90, -- 1307
			React.createElement( -- 1307
				"node", -- 1307
				{ -- 1307
					onMount = pressFeedback, -- 1307
					tag = "mobile-feed-settings", -- 1307
					x = left + usableWidth - 52, -- 1307
					y = bottom + usableHeight - 56, -- 1307
					width = 36, -- 1307
					height = 36, -- 1307
					anchorX = 0, -- 1307
					anchorY = 0, -- 1307
					touchEnabled = not preparing and not transitioning, -- 1307
					swallowTouches = true, -- 1307
					onTapped = function() -- 1307
						cancelGuide() -- 1320
						if settingsOpen then -- 1320
							closeSettings() -- 1321
						else -- 1321
							openSettings() -- 1322
						end -- 1322
					end -- 1319
				}, -- 1319
				React.createElement( -- 1319
					"node", -- 1319
					{ref = gearRef, x = 18, y = 18}, -- 1319
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1319
				) -- 1319
			) -- 1319
		) -- 1319
		__TS__SparseArrayPush( -- 1319
			____array_113, -- 1319
			____React_createElement_92(__TS__SparseArraySpread(____array_91)) -- 1319
		) -- 1319
		local ____temp_94 -- 1335
		if managementOpen and not deleteConfirmation and canManage and item then -- 1335
			____temp_94 = (function() -- 1335
				local menuWidth = math.min(208, infoWidth) -- 1336
				local ____array_93 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1336
					tag = "mobile-feed-share", -- 1338
					text = zh and "分享作品" or "Share game", -- 1338
					action = function() -- 1338
						closeManagement() -- 1338
						openPackage("share") -- 1338
					end -- 1338
				}}) or ({}))) -- 1338
				__TS__SparseArrayPush( -- 1338
					____array_93, -- 1338
					table.unpack(canSync and ({{ -- 1339
						tag = "mobile-feed-sync", -- 1339
						text = zh and "同步上游" or "Sync upstream", -- 1339
						action = function() -- 1339
							managementOpen = false -- 1339
							synchronize(item, false) -- 1339
						end -- 1339
					}}) or ({})) -- 1339
				) -- 1339
				local actions = {__TS__SparseArraySpread(____array_93)} -- 1337
				if canDelete then -- 1337
					actions[#actions + 1] = { -- 1341
						tag = "mobile-feed-delete", -- 1341
						text = zh and "删除作品" or "Delete game", -- 1341
						action = function() -- 1342
							deleteConfirmation = item -- 1342
							render() -- 1342
						end -- 1342
					} -- 1342
				end -- 1342
				local menuPadding = 12 -- 1343
				local actionGap = 8 -- 1344
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1345
				return React.createElement( -- 1346
					"node", -- 1346
					{ -- 1346
						tag = "mobile-feed-management-menu", -- 1346
						order = 1500, -- 1346
						renderOrder = 1500, -- 1346
						renderGroup = true, -- 1346
						width = width, -- 1346
						height = height, -- 1346
						anchorX = 0, -- 1346
						anchorY = 0, -- 1346
						touchEnabled = true, -- 1346
						swallowTouches = true, -- 1346
						onTapped = closeManagement -- 1346
					}, -- 1346
					React.createElement( -- 1346
						"draw-node", -- 1346
						{x = width / 2, y = height / 2}, -- 1346
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1346
					), -- 1346
					React.createElement( -- 1346
						"node", -- 1346
						{ -- 1346
							x = infoX + infoWidth - menuWidth, -- 1346
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1346
							width = menuWidth, -- 1346
							height = menuHeight, -- 1346
							anchorX = 0, -- 1346
							anchorY = 0, -- 1346
							touchEnabled = true, -- 1346
							swallowTouches = true -- 1346
						}, -- 1346
						React.createElement( -- 1346
							"draw-node", -- 1346
							{renderOrder = 1}, -- 1346
							React.createElement( -- 1346
								"polygon-shape", -- 1346
								{ -- 1346
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1346
									fillColor = colors.panelRaised, -- 1346
									borderWidth = goTheme.borderWidth / 2, -- 1346
									borderColor = colors.border -- 1346
								} -- 1346
							) -- 1346
						), -- 1346
						__TS__ArrayMap( -- 1352
							actions, -- 1352
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1352
								key = action.tag, -- 1352
								tag = action.tag, -- 1352
								x = menuPadding, -- 1352
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1352
								width = menuWidth - menuPadding * 2, -- 1352
								text = action.text, -- 1352
								fontSize = 15, -- 1352
								danger = action.tag == "mobile-feed-delete", -- 1352
								onTapped = action.action -- 1352
							}) end -- 1352
						) -- 1352
					) -- 1352
				) -- 1352
			end)() -- 1335
		else -- 1335
			____temp_94 = nil -- 1357
		end -- 1357
		__TS__SparseArrayPush(____array_113, ____temp_94) -- 1357
		local ____temp_95 -- 1358
		if deleteConfirmation and managementOpen then -- 1358
			____temp_95 = (function() -- 1358
				local panelWidth = math.min(400, usableWidth - 24) -- 1359
				local panelHeight = 166 -- 1360
				local buttonWidth = (panelWidth - 52) / 2 -- 1361
				return React.createElement( -- 1362
					"node", -- 1362
					{ -- 1362
						tag = "mobile-feed-delete-confirmation", -- 1362
						order = 2000, -- 1362
						renderOrder = 2000, -- 1362
						renderGroup = true, -- 1362
						width = width, -- 1362
						height = height, -- 1362
						anchorX = 0, -- 1362
						anchorY = 0, -- 1362
						touchEnabled = true, -- 1362
						swallowTouches = true, -- 1362
						onTapped = function() -- 1362
						end -- 1363
					}, -- 1363
					React.createElement( -- 1363
						"draw-node", -- 1363
						nil, -- 1363
						React.createElement("rect-shape", { -- 1363
							centerX = width / 2, -- 1363
							centerY = height / 2, -- 1363
							width = width, -- 1363
							height = height, -- 1363
							fillColor = 3490318859 -- 1363
						}) -- 1363
					), -- 1363
					React.createElement( -- 1363
						"node", -- 1363
						{x = left + (usableWidth - panelWidth) / 2, y = bottom + (usableHeight - panelHeight) / 2, anchorX = 0, anchorY = 0}, -- 1363
						React.createElement(RoundedSurface, { -- 1363
							width = panelWidth, -- 1363
							height = panelHeight, -- 1363
							radius = 16, -- 1363
							fillColor = goTheme.panel, -- 1363
							renderOrder = 1 -- 1363
						}), -- 1363
						React.createElement("label", { -- 1363
							x = 20, -- 1363
							y = 128, -- 1363
							anchorX = 0, -- 1363
							fontName = fontName, -- 1363
							fontSize = 19, -- 1363
							color3 = goTheme.text, -- 1363
							text = zh and "删除本地作品？" or "Delete local game?", -- 1363
							renderOrder = 2 -- 1363
						}), -- 1363
						React.createElement( -- 1363
							"label", -- 1363
							{ -- 1363
								x = 20, -- 1363
								y = 94, -- 1363
								anchorX = 0, -- 1363
								fontName = fontName, -- 1363
								fontSize = 14, -- 1363
								textWidth = panelWidth - 40, -- 1363
								color3 = deleteFailed and goTheme.danger or goTheme.muted, -- 1363
								text = deleteFailed and (zh and "删除失败，请重试。" or "Could not delete the game. Try again.") or conciseDescription(deleteConfirmation.title, 48), -- 1363
								renderOrder = 2 -- 1363
							} -- 1363
						), -- 1363
						React.createElement(OverlayActionButton, { -- 1363
							tag = "mobile-feed-delete-cancel", -- 1363
							x = 20, -- 1363
							width = buttonWidth, -- 1363
							text = zh and "取消" or "Cancel", -- 1363
							onTapped = cancelDelete -- 1363
						}), -- 1363
						React.createElement(OverlayActionButton, { -- 1363
							tag = "mobile-feed-delete-accept", -- 1363
							x = 32 + buttonWidth, -- 1363
							width = buttonWidth, -- 1363
							text = zh and "删除" or "Delete", -- 1363
							danger = true, -- 1363
							onTapped = confirmDelete -- 1363
						}) -- 1363
					) -- 1363
				) -- 1363
			end)() -- 1358
		else -- 1358
			____temp_95 = nil -- 1378
		end -- 1378
		__TS__SparseArrayPush(____array_113, ____temp_95) -- 1378
		local ____syncConfirmation_96 -- 1379
		if syncConfirmation then -- 1379
			____syncConfirmation_96 = React.createElement( -- 1379
				"node", -- 1379
				{ -- 1379
					tag = "mobile-feed-sync-confirmation", -- 1379
					order = 2000, -- 1379
					renderOrder = 2000, -- 1379
					renderGroup = true, -- 1379
					width = width, -- 1379
					height = height, -- 1379
					anchorX = 0, -- 1379
					anchorY = 0, -- 1379
					touchEnabled = true, -- 1379
					swallowTouches = true, -- 1379
					onTapped = function() -- 1379
					end -- 1380
				}, -- 1380
				React.createElement( -- 1380
					"draw-node", -- 1380
					nil, -- 1380
					React.createElement("rect-shape", { -- 1380
						centerX = width / 2, -- 1380
						centerY = height / 2, -- 1380
						width = width, -- 1380
						height = height, -- 1380
						fillColor = 3490318859 -- 1380
					}) -- 1380
				), -- 1380
				React.createElement( -- 1380
					"node", -- 1380
					{ -- 1380
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1380
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1380
						width = math.min(440, usableWidth - 24), -- 1380
						height = math.min(310, usableHeight - 24), -- 1380
						anchorX = 0, -- 1380
						anchorY = 0 -- 1380
					}, -- 1380
					React.createElement( -- 1380
						"draw-node", -- 1380
						{renderOrder = 1}, -- 1380
						React.createElement( -- 1380
							"polygon-shape", -- 1380
							{ -- 1380
								verts = roundedRectVerts( -- 1380
									math.min(440, usableWidth - 24), -- 1384
									math.min(310, usableHeight - 24), -- 1384
									24 -- 1384
								), -- 1384
								fillColor = goTheme.panel, -- 1384
								borderWidth = goTheme.borderWidth / 2, -- 1384
								borderColor = goTheme.border -- 1384
							} -- 1384
						) -- 1384
					), -- 1384
					React.createElement( -- 1384
						"label", -- 1384
						{ -- 1384
							x = 20, -- 1384
							y = math.min(310, usableHeight - 24) - 32, -- 1384
							anchorX = 0, -- 1384
							fontName = fontName, -- 1384
							fontSize = 20, -- 1384
							color3 = goTheme.text, -- 1384
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1384
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1384
							alignment = "Left", -- 1384
							renderOrder = 2 -- 1384
						} -- 1384
					), -- 1384
					React.createElement( -- 1384
						"label", -- 1384
						{ -- 1384
							x = 20, -- 1384
							y = math.min(310, usableHeight - 24) - 82, -- 1384
							anchorX = 0, -- 1384
							fontName = fontName, -- 1384
							fontSize = 13, -- 1384
							color3 = goTheme.muted, -- 1384
							text = conciseDescription(syncFailure, 90), -- 1384
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1384
							alignment = "Left", -- 1384
							renderOrder = 2 -- 1384
						} -- 1384
					), -- 1384
					React.createElement( -- 1384
						"label", -- 1384
						{ -- 1384
							x = 20, -- 1384
							y = math.min(310, usableHeight - 24) - 158, -- 1384
							anchorX = 0, -- 1384
							fontName = fontName, -- 1384
							fontSize = 14, -- 1384
							color3 = goTheme.danger, -- 1384
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1384
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1384
							alignment = "Left", -- 1384
							renderOrder = 2 -- 1384
						} -- 1384
					), -- 1384
					React.createElement( -- 1384
						OverlayActionButton, -- 1393
						{ -- 1393
							tag = "mobile-feed-sync-cancel", -- 1393
							x = 20, -- 1393
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1393
							text = zh and "保留本地" or "Keep local", -- 1393
							onTapped = dismissSyncConfirmation -- 1393
						} -- 1393
					), -- 1393
					React.createElement( -- 1393
						OverlayActionButton, -- 1395
						{ -- 1395
							tag = "mobile-feed-sync-force", -- 1395
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1395
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1395
							text = zh and "强制同步" or "Force sync", -- 1395
							danger = true, -- 1395
							onTapped = function() -- 1395
								if syncConfirmation then -- 1395
									synchronize(syncConfirmation, true) -- 1396
								end -- 1396
							end -- 1396
						} -- 1396
					) -- 1396
				) -- 1396
			) -- 1396
		else -- 1396
			____syncConfirmation_96 = nil -- 1398
		end -- 1398
		__TS__SparseArrayPush(____array_113, ____syncConfirmation_96) -- 1398
		local ____preparing_104 -- 1399
		if preparing then -- 1399
			local ____React_createElement_103 = React.createElement -- 1399
			local ____array_102 = __TS__SparseArrayNew( -- 1399
				"node", -- 1399
				{ -- 1399
					tag = "mobile-feed-download", -- 1399
					order = 2000, -- 1399
					width = width, -- 1399
					height = height, -- 1399
					anchorX = 0, -- 1399
					anchorY = 0, -- 1399
					touchEnabled = true, -- 1399
					swallowTouches = true -- 1399
				}, -- 1399
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1399
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1399
				React.createElement("label", { -- 1399
					x = width / 2, -- 1399
					y = height / 2 + 12, -- 1399
					fontName = fontName, -- 1399
					fontSize = 16, -- 1399
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (prepareProgress >= 1 and (zh and "下载完成，正在打开…" or "Downloaded. Opening…") or (zh and "正在下载" or "Downloading")), -- 1399
					color3 = goTheme.text -- 1399
				}) -- 1399
			) -- 1399
			local ____React_createElement_100 = React.createElement -- 1399
			local ____temp_98 = {tag = "mobile-feed-download-track"} -- 1399
			local ____React_createElement_result_99 = React.createElement(RoundedSurface, { -- 1399
				x = width / 2 - 100, -- 1399
				y = height / 2 - 24, -- 1399
				width = 200, -- 1399
				height = 5, -- 1399
				radius = 2.5, -- 1399
				fillColor = goTheme.border -- 1399
			}) -- 1399
			local ____temp_97 -- 1421
			if prepareProgress > 0 then -- 1421
				____temp_97 = React.createElement(RoundedSurface, { -- 1421
					x = width / 2 - 100, -- 1421
					y = height / 2 - 24, -- 1421
					width = 200 * prepareProgress, -- 1421
					height = 5, -- 1421
					radius = 2.5, -- 1421
					fillColor = goTheme.brand -- 1421
				}) -- 1421
			else -- 1421
				____temp_97 = nil -- 1430
			end -- 1430
			__TS__SparseArrayPush( -- 1430
				____array_102, -- 1430
				____React_createElement_100("node", ____temp_98, ____React_createElement_result_99, ____temp_97), -- 1430
				React.createElement( -- 1430
					"label", -- 1430
					{ -- 1430
						tag = "mobile-feed-download-percent", -- 1430
						x = width / 2, -- 1430
						y = height / 2 - 55, -- 1430
						fontName = fontName, -- 1430
						fontSize = 12, -- 1430
						text = fitDownloadProgress( -- 1430
							(((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1430
							usableWidth - 64 -- 1438
						), -- 1438
						textWidth = -1, -- 1438
						color3 = goTheme.muted -- 1438
					} -- 1438
				) -- 1438
			) -- 1438
			local ____temp_101 -- 1442
			if prepareProgress < 1 then -- 1442
				____temp_101 = React.createElement(MobileButton, { -- 1442
					tag = "mobile-feed-download-cancel", -- 1442
					x = width / 2 - 52, -- 1442
					y = height / 2 - 116, -- 1442
					width = 104, -- 1442
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1442
					danger = true, -- 1442
					disabled = prepareCanceled, -- 1442
					onTapped = cancelPrepare -- 1442
				}) -- 1442
			else -- 1442
				____temp_101 = nil -- 1444
			end -- 1444
			__TS__SparseArrayPush(____array_102, ____temp_101) -- 1444
			____preparing_104 = ____React_createElement_103(__TS__SparseArraySpread(____array_102)) -- 1399
		else -- 1399
			____preparing_104 = nil -- 1446
		end -- 1446
		__TS__SparseArrayPush(____array_113, ____preparing_104) -- 1446
		local ____createOpen_112 -- 1447
		if createOpen then -- 1447
			____createOpen_112 = (function() -- 1448
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1449
				local sheetWidth = usableWidth -- 1450
				local contentWidth = sheetWidth - 40 -- 1451
				local actionGap = 12 -- 1452
				local actionsWidth = shortLandscape and math.min( -- 1453
					300, -- 1453
					math.floor(contentWidth * 0.42) -- 1453
				) or contentWidth -- 1453
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1454
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1455
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1456
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1457
				local ____React_createElement_111 = React.createElement -- 1457
				local ____array_110 = __TS__SparseArrayNew( -- 1457
					"node", -- 1457
					{ -- 1457
						tag = "mobile-project-create-sheet", -- 1457
						order = 10000, -- 1457
						width = width, -- 1457
						height = height, -- 1457
						anchorX = 0, -- 1457
						anchorY = 0, -- 1457
						touchEnabled = true, -- 1457
						swallowTouches = true -- 1457
					}, -- 1457
					React.createElement( -- 1457
						"node", -- 1457
						{ -- 1457
							tag = "mobile-project-create-focus-observer", -- 1457
							order = 1000, -- 1457
							width = width, -- 1457
							height = height, -- 1457
							anchorX = 0, -- 1457
							anchorY = 0, -- 1457
							touchEnabled = true, -- 1457
							swallowTouches = false, -- 1457
							swallowMouseWheel = false, -- 1457
							onTapFilter = function(touch) -- 1457
								touch.enabled = false -- 1480
								if not canEditCreate() then -- 1480
									return -- 1481
								end -- 1481
								local input = createInputRef.current -- 1482
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1483
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1484
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1485
								if not inside then -- 1485
									blurCreateInput() -- 1486
								end -- 1486
							end -- 1479
						} -- 1479
					), -- 1479
					React.createElement( -- 1479
						"draw-node", -- 1479
						{ -- 1479
							tag = "mobile-project-create-backdrop", -- 1479
							order = 0, -- 1479
							renderOrder = 0, -- 1479
							x = width / 2, -- 1479
							y = height / 2 -- 1479
						}, -- 1479
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1479
					) -- 1479
				) -- 1479
				local ____React_createElement_109 = React.createElement -- 1479
				local ____array_108 = __TS__SparseArrayNew( -- 1479
					"node", -- 1479
					{ -- 1479
						ref = createPanelRef, -- 1479
						order = 10, -- 1479
						renderOrder = 10, -- 1479
						x = left, -- 1479
						y = bottom, -- 1479
						width = sheetWidth, -- 1479
						height = sheetHeight, -- 1479
						anchorX = 0, -- 1479
						anchorY = 0, -- 1479
						touchEnabled = true, -- 1479
						swallowTouches = true -- 1479
					}, -- 1479
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1479
					React.createElement("label", { -- 1479
						x = 20, -- 1479
						y = sheetHeight - 24, -- 1479
						anchorX = 0, -- 1479
						anchorY = 1, -- 1479
						fontName = fontName, -- 1479
						fontSize = 22, -- 1479
						text = zh and "新建项目" or "New project", -- 1479
						color3 = goTheme.text, -- 1479
						alignment = "Left" -- 1479
					}), -- 1479
					__TS__ArrayMap( -- 1523
						{"typescript", "lua"}, -- 1523
						function(____, language, i) return React.createElement( -- 1523
							MobileChoiceButton, -- 1524
							{ -- 1524
								tag = "mobile-project-create-language-" .. language, -- 1524
								x = 20 + i * 144, -- 1524
								y = sheetHeight - 98, -- 1524
								width = language == "lua" and 84 or 132, -- 1524
								text = language == "lua" and "Lua" or "TypeScript", -- 1524
								selected = createLanguage == language, -- 1524
								renderOrder = 10, -- 1524
								onTapped = function() -- 1524
									if not canEditCreate() then -- 1524
										return -- 1533
									end -- 1533
									blurCreateInput() -- 1534
									createLanguage = language -- 1535
									render() -- 1536
								end -- 1532
							} -- 1532
						) end -- 1532
					), -- 1532
					React.createElement("label", { -- 1532
						x = 20, -- 1532
						y = sheetHeight - 110, -- 1532
						anchorX = 0, -- 1532
						anchorY = 1, -- 1532
						fontName = fontName, -- 1532
						fontSize = 14, -- 1532
						text = zh and "项目名称" or "Project name", -- 1532
						color3 = goTheme.muted, -- 1532
						alignment = "Left" -- 1532
					}) -- 1532
				) -- 1532
				local ____keptInput_107 -- 1551
				if keptInput then -- 1551
					____keptInput_107 = nil -- 1551
				else -- 1551
					____keptInput_107 = React.createElement("node", { -- 1551
						tag = "mobile-project-create-input", -- 1551
						ref = createInputRef, -- 1551
						renderOrder = 10, -- 1551
						x = 20, -- 1551
						y = sheetHeight - createInputTop - createInputHeight, -- 1551
						width = inputWidth, -- 1551
						height = createInputHeight, -- 1551
						anchorX = 0, -- 1551
						anchorY = 0, -- 1551
						onMount = createInput.mount -- 1551
					}) -- 1551
				end -- 1551
				__TS__SparseArrayPush( -- 1551
					____array_108, -- 1551
					____keptInput_107, -- 1551
					React.createElement("label", { -- 1551
						tag = "mobile-project-create-error", -- 1551
						x = 20, -- 1551
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1551
						anchorX = 0, -- 1551
						anchorY = 1, -- 1551
						fontName = fontName, -- 1551
						fontSize = 12, -- 1551
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1551
						textWidth = inputWidth, -- 1551
						alignment = "Left", -- 1551
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1551
					}), -- 1551
					React.createElement(MobileButton, { -- 1551
						tag = "mobile-project-create-cancel", -- 1551
						x = actionX, -- 1551
						y = actionY, -- 1551
						width = cancelWidth, -- 1551
						text = zh and "取消" or "Cancel", -- 1551
						renderOrder = 10, -- 1551
						onTapped = closeCreate -- 1551
					}), -- 1551
					React.createElement( -- 1551
						MobileButton, -- 1593
						{ -- 1593
							tag = "mobile-project-create-submit", -- 1593
							x = actionX + cancelWidth + actionGap, -- 1593
							y = actionY, -- 1593
							width = actionsWidth - cancelWidth - actionGap, -- 1593
							text = zh and "开始制造" or "Start creating", -- 1593
							primary = true, -- 1593
							renderOrder = 10, -- 1593
							onTapped = function() -- 1593
								if not dismissedCreateComposition then -- 1593
									submitCreate() -- 1602
								end -- 1602
								dismissedCreateComposition = false -- 1603
							end -- 1601
						} -- 1601
					) -- 1601
				) -- 1601
				__TS__SparseArrayPush( -- 1601
					____array_110, -- 1601
					____React_createElement_109(__TS__SparseArraySpread(____array_108)) -- 1601
				) -- 1601
				return ____React_createElement_111(__TS__SparseArraySpread(____array_110)) -- 1458
			end)() -- 1448
		else -- 1448
			____createOpen_112 = nil -- 1610
		end -- 1610
		__TS__SparseArrayPush(____array_113, ____createOpen_112) -- 1610
		__TS__SparseArrayPush( -- 1610
			____array_118, -- 1610
			____React_createElement_114(__TS__SparseArraySpread(____array_113)) -- 1610
		) -- 1610
		local ____projectIndexOpen_117 -- 1612
		if projectIndexOpen then -- 1612
			____projectIndexOpen_117 = React.createElement( -- 1612
				ProjectIndex, -- 1613
				{ -- 1613
					entries = entries(), -- 1613
					sortCache = indexSortCaches[tab], -- 1613
					tags = tab == "discover" and filters or nil, -- 1613
					selected = filterTags, -- 1613
					draft = draft, -- 1613
					page = tagPage, -- 1613
					focus = tagFocus, -- 1613
					matches = draft and #filterDiscoverGames(catalogEntries, draft) or 0, -- 1613
					onEdit = function(____, tags, page, focus) -- 1613
						draft = tags -- 1623
						tagPage = page -- 1624
						tagFocus = focus -- 1625
						render() -- 1626
					end, -- 1622
					onApply = function(____, tags) -- 1622
						if #tags == 0 then -- 1622
							return -- 1629
						end -- 1629
						local previous = current() -- 1630
						filterTags = tags -- 1631
						draft = nil -- 1632
						discover = filterDiscoverGames(catalogEntries, tags) -- 1633
						index = math.max( -- 1634
							0, -- 1634
							__TS__ArrayFindIndex( -- 1634
								discover, -- 1634
								function(____, item) return item.id == (previous and previous.id) end -- 1634
							) -- 1634
						) -- 1634
						render() -- 1635
					end, -- 1628
					kind = tab, -- 1628
					current = current(), -- 1628
					x = left, -- 1628
					y = bottom, -- 1628
					width = usableWidth, -- 1628
					height = usableHeight, -- 1628
					zh = zh, -- 1628
					discoverEmptyTitle = discoverEmptyTitle, -- 1628
					refreshing = catalogSyncing, -- 1628
					refreshStatus = catalogStatus, -- 1628
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1628
					onStatusReady = function(____, update) -- 1628
						catalogStatusView = update -- 1649
					end, -- 1648
					onClose = function() -- 1648
						projectIndexOpen = false -- 1652
						render() -- 1653
					end, -- 1651
					onSelect = function(____, entry) -- 1651
						projectIndexOpen = false -- 1656
						local location = resolveFeedLocation(____local, discover, entry) -- 1657
						tab = location.tab -- 1658
						index = location.index -- 1659
						render() -- 1660
					end -- 1655
				} -- 1655
			) -- 1655
		else -- 1655
			____projectIndexOpen_117 = nil -- 1663
		end -- 1663
		__TS__SparseArrayPush(____array_118, ____projectIndexOpen_117) -- 1663
		local scene = ____toNode_120(____React_createElement_119(__TS__SparseArraySpread(____array_118))) -- 852
		if scene ~= nil then -- 852
			host:addChild(scene) -- 1666
		end -- 1666
		mountSettings = function() -- 1667
			local header = headerRef.current -- 1668
			if not header then -- 1668
				return -- 1669
			end -- 1669
			local overlay = toNode(React.createElement( -- 1670
				"node", -- 1670
				{order = 1}, -- 1670
				React.createElement( -- 1670
					"node", -- 1670
					{ -- 1670
						width = width, -- 1670
						height = height, -- 1670
						anchorX = 0, -- 1670
						anchorY = 0, -- 1670
						touchEnabled = true, -- 1670
						swallowTouches = true, -- 1670
						onTapped = function() return closeSettings() end -- 1670
					} -- 1670
				), -- 1670
				React.createElement( -- 1670
					"node", -- 1670
					{ -- 1670
						ref = menuRef, -- 1670
						tag = "mobile-feed-settings-menu", -- 1670
						x = left + usableWidth - 20, -- 1670
						y = bottom + usableHeight - 64, -- 1670
						width = 174, -- 1670
						height = settingsHeight, -- 1670
						anchorX = 1, -- 1670
						anchorY = 1, -- 1670
						onMount = function(node) return node:perform(Spawn( -- 1670
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1692
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1693
						)) end -- 1693
					}, -- 1693
					React.createElement(RoundedSurface, { -- 1693
						width = 174, -- 1693
						height = settingsHeight, -- 1693
						radius = 12, -- 1693
						fillColor = goTheme.panel, -- 1693
						borderWidth = goTheme.borderWidth, -- 1693
						borderColor = goTheme.border, -- 1693
						shadow = true -- 1693
					}), -- 1693
					__TS__ArrayMap( -- 1707
						settingsActions, -- 1707
						function(____, action, i) return React.createElement( -- 1707
							"node", -- 1707
							{ -- 1707
								tag = action.tag, -- 1707
								x = 6, -- 1707
								y = settingsHeight - settingsRowHeight * (i + 1), -- 1707
								width = 162, -- 1707
								height = settingsRowHeight - 6, -- 1707
								anchorX = 0, -- 1707
								anchorY = 0, -- 1707
								touchEnabled = true, -- 1707
								swallowTouches = true, -- 1707
								onMount = pressFeedback, -- 1707
								onTapped = function() -- 1707
									closeSettings(true) -- 1712
									action.run() -- 1713
								end -- 1711
							}, -- 1711
							React.createElement(GoIcon, {name = action.icon, x = 10, y = (settingsRowHeight - 24) / 2, size = 18}), -- 1711
							React.createElement("label", { -- 1711
								x = 38, -- 1711
								y = (settingsRowHeight - 6) / 2, -- 1711
								anchorX = 0, -- 1711
								fontName = fontName, -- 1711
								fontSize = 13, -- 1711
								text = action.text, -- 1711
								color3 = goTheme.text, -- 1711
								alignment = "Left" -- 1711
							}) -- 1711
						) end -- 1711
					) -- 1711
				) -- 1711
			)) -- 1711
			if overlay then -- 1711
				settingsOverlay = overlay -- 1723
				header:addChild(overlay) -- 1724
				local ____opt_121 = gearRef.current -- 1724
				if ____opt_121 ~= nil then -- 1724
					____opt_121:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1725
				end -- 1725
			end -- 1725
		end -- 1667
		if settingsOpen then -- 1667
			mountSettings() -- 1728
		end -- 1728
		if keptInput and createPanelRef.current then -- 1728
			keptInput.position = Vec2( -- 1730
				20, -- 1730
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1730
			) -- 1730
			createPanelRef.current:addChild(keptInput) -- 1731
		end -- 1731
		createInput.refresh() -- 1733
		if restoreFocus and not keptInput and createOpen then -- 1733
			createInput.focus(false) -- 1734
		end -- 1734
	end -- 747
	local function canBrowseWithGamepad() -- 1737
		return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning -- 1737
	end -- 1737
	local previousTrigger = false -- 1739
	local nextTrigger = false -- 1740
	attachGamepad( -- 1741
		host, -- 1741
		{ -- 1741
			initialTag = "mobile-feed-play", -- 1742
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1743
			onActive = function() -- 1744
				gamepadUsed = true -- 1745
				cancelGuide() -- 1746
				render() -- 1747
			end, -- 1744
			onDirectionEdge = function(button) -- 1749
				if not canBrowseWithGamepad() then -- 1749
					return -- 1750
				end -- 1750
				if button == "dpup" then -- 1750
					commit("previous") -- 1751
				elseif button == "dpdown" then -- 1751
					commit("next") -- 1752
				end -- 1752
			end, -- 1749
			onAxis = function(axis, value) -- 1754
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1754
					return -- 1755
				end -- 1755
				local previous = axis == "lefttrigger" -- 1756
				local ____previous_123 -- 1757
				if previous then -- 1757
					____previous_123 = previousTrigger -- 1757
				else -- 1757
					____previous_123 = nextTrigger -- 1757
				end -- 1757
				local held = ____previous_123 -- 1757
				local pressed = value >= (held and 0.35 or 0.6) -- 1758
				if previous then -- 1758
					previousTrigger = pressed -- 1759
				else -- 1759
					nextTrigger = pressed -- 1760
				end -- 1760
				if pressed and not held and canBrowseWithGamepad() then -- 1760
					commit(previous and "previous" or "next") -- 1762
				end -- 1762
			end, -- 1754
			onScroll = function(amount) -- 1765
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1765
					local ____opt_124 = findGamepadNode(host, "mobile-feed-description") -- 1765
					if ____opt_124 ~= nil then -- 1765
						____opt_124:emit("GamepadScroll", amount) -- 1767
					end -- 1767
				end -- 1767
			end, -- 1765
			onBack = function() -- 1770
				if preparing then -- 1770
					cancelPrepare() -- 1771
				elseif deleteConfirmation and managementOpen then -- 1771
					cancelDelete() -- 1772
				elseif managementOpen then -- 1772
					closeManagement() -- 1773
				elseif syncConfirmation then -- 1773
					dismissSyncConfirmation() -- 1774
				elseif draft then -- 1774
					draft = nil -- 1775
					render() -- 1775
				elseif projectIndexOpen then -- 1775
					projectIndexOpen = false -- 1776
					render() -- 1776
				elseif createInput.isFocused() then -- 1776
					blurCreateInput() -- 1777
				elseif createOpen then -- 1777
					closeCreate() -- 1778
				elseif settingsOpen then -- 1778
					closeSettings() -- 1779
				end -- 1779
			end, -- 1770
			onActivate = function(target) -- 1781
				if target.tag == "mobile-project-create-input" then -- 1781
					target:emit("GamepadActivate") -- 1782
				else -- 1782
					if createInput.isComposing() then -- 1782
						blurCreateInput() -- 1785
						return -- 1786
					end -- 1786
					blurCreateInput() -- 1788
					dismissedCreateComposition = false -- 1789
					target:emit("Tapped") -- 1790
				end -- 1790
			end, -- 1781
			onButton = function(button) -- 1793
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1793
					return false -- 1794
				end -- 1794
				repeat -- 1794
					local ____switch294 = button -- 1794
					local ____cond294 = ____switch294 == "leftshoulder" -- 1794
					if ____cond294 then -- 1794
						setTab("discover") -- 1797
						return true -- 1798
					end -- 1798
					____cond294 = ____cond294 or ____switch294 == "rightshoulder" -- 1798
					if ____cond294 then -- 1798
						setTab("local") -- 1800
						return true -- 1801
					end -- 1801
					____cond294 = ____cond294 or ____switch294 == "back" -- 1801
					if ____cond294 then -- 1801
						openSettings() -- 1803
						return true -- 1804
					end -- 1804
					____cond294 = ____cond294 or ____switch294 == "x" -- 1804
					if ____cond294 then -- 1804
						commit("remix") -- 1806
						return true -- 1807
					end -- 1807
					____cond294 = ____cond294 or ____switch294 == "y" -- 1807
					if ____cond294 then -- 1807
						local ____opt_126 = findGamepadNode(host, "mobile-feed-create") -- 1807
						if ____opt_126 ~= nil then -- 1807
							____opt_126:emit("Tapped") -- 1809
						end -- 1809
						return true -- 1810
					end -- 1810
					____cond294 = ____cond294 or ____switch294 == "start" -- 1810
					if ____cond294 then -- 1810
						openProjectIndex() -- 1812
						return true -- 1813
					end -- 1813
					____cond294 = ____cond294 or ____switch294 == "rightstick" -- 1813
					if ____cond294 then -- 1813
						local ____opt_128 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1813
						if ____opt_128 ~= nil then -- 1813
							____opt_128:emit("Tapped") -- 1815
						end -- 1815
						return true -- 1816
					end -- 1816
					do -- 1816
						return false -- 1818
					end -- 1818
				until true -- 1818
			end -- 1793
		} -- 1793
	) -- 1793
	host:onAppChange(function(setting) -- 1822
		if setting == "Locale" then -- 1822
			local activeEntry = current() -- 1824
			managementOpen = false -- 1825
			deleteConfirmation = nil -- 1826
			deleteFailed = false -- 1827
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1828
			____local = getLocalEntries() -- 1829
			discover = getDiscoverEntries() -- 1830
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1831
			tab = location.tab -- 1832
			index = location.index -- 1833
			render() -- 1834
		elseif setting == "Size" then -- 1834
			render(true) -- 1835
		end -- 1835
	end) -- 1822
	host:onAppEvent(function(event) -- 1837
		if event == "BackButton" then -- 1837
			if preparing then -- 1837
				cancelPrepare() -- 1839
			elseif deleteConfirmation and managementOpen then -- 1839
				cancelDelete() -- 1840
			elseif managementOpen then -- 1840
				closeManagement() -- 1841
			elseif syncConfirmation then -- 1841
				dismissSyncConfirmation() -- 1842
			elseif settingsOpen then -- 1842
				closeSettings() -- 1844
			elseif draft then -- 1844
				draft = nil -- 1846
				render() -- 1847
			elseif projectIndexOpen then -- 1847
				projectIndexOpen = false -- 1849
				render() -- 1850
			elseif createOpen then -- 1850
				closeCreate() -- 1851
			end -- 1851
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1851
			blurCreateInput() -- 1853
			if transitioning == "play" or transitioning == "remix" then -- 1853
				render() -- 1854
			end -- 1854
		end -- 1854
	end) -- 1837
	host:onCleanup(function() -- 1857
		if updatePanel ~= nil then -- 1857
			updatePanel:removeFromParent(true) -- 1858
		end -- 1858
		blurCreateInput() -- 1859
		active = false -- 1860
		if packagePanel ~= nil then -- 1860
			packagePanel:removeFromParent(true) -- 1861
		end -- 1861
		packagePanel = nil -- 1862
	end) -- 1857
	host:slot( -- 1864
		"RestoreFeedEntry", -- 1864
		function(entry) -- 1864
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1864
				return -- 1865
			end -- 1865
			managementOpen = false -- 1866
			deleteConfirmation = nil -- 1867
			deleteFailed = false -- 1868
			returnEntry = entry -- 1869
			____local = getLocalEntries() -- 1870
			discover = getDiscoverEntries() -- 1871
			local location = resolveFeedLocation(____local, discover, entry) -- 1872
			tab = location.tab -- 1873
			index = location.index -- 1874
			render() -- 1875
		end -- 1864
	) -- 1864
	host:slot( -- 1877
		"SuspendLocalUI", -- 1877
		function() -- 1877
			if packagePanel then -- 1877
				packagePanel.visible = false -- 1878
			end -- 1878
			blurCreateInput() -- 1879
			cancelGuide() -- 1880
			transitionRevision = transitionRevision + 1 -- 1881
			transitioning = false -- 1882
		end -- 1877
	) -- 1877
	host:slot( -- 1884
		"ResumeLocalUI", -- 1884
		function() -- 1884
			if packagePanel then -- 1884
				packagePanel.visible = host.visible -- 1885
			end -- 1885
			leaving = false -- 1886
			render() -- 1887
		end -- 1884
	) -- 1884
	refreshDiscover = function(force) -- 1889
		if not syncDiscover or catalogSyncing or not isActive() then -- 1889
			return -- 1890
		end -- 1890
		catalogSyncing = true -- 1891
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1892
		discoverError = "" -- 1893
		render() -- 1894
		syncDiscover( -- 1895
			function(message) -- 1895
				if not isActive() then -- 1895
					return -- 1896
				end -- 1896
				catalogStatus = message -- 1897
				if catalogStatusView ~= nil then -- 1897
					catalogStatusView(message) -- 1898
				end -- 1898
			end, -- 1895
			function(success, message) -- 1899
				if not isActive() then -- 1899
					return -- 1900
				end -- 1900
				catalogSyncing = false -- 1901
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1902
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1903
				local previousCount = #discover -- 1904
				local refreshed = getDiscoverEntries() -- 1905
				if success or #refreshed > 0 then -- 1905
					discover = refreshed -- 1906
				end -- 1906
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1907
				if not force and not projectIndexOpen then -- 1907
					tab = resolveDiscoverRefreshTab( -- 1910
						tab, -- 1910
						userSelectedTab, -- 1910
						previousCount, -- 1910
						#discover, -- 1910
						#____local -- 1910
					) -- 1910
				end -- 1910
				if selected ~= nil then -- 1910
					local location = resolveFeedLocation(____local, discover, selected) -- 1912
					if location.tab == tab then -- 1912
						index = location.index -- 1913
					end -- 1913
				end -- 1913
				index = normalizeFeedIndex( -- 1915
					index, -- 1915
					#entries() -- 1915
				) -- 1915
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1915
					render() -- 1917
				end -- 1917
			end, -- 1899
			force -- 1918
		) -- 1918
	end -- 1889
	if syncDiscover then -- 1889
		refreshDiscover(false) -- 1920
	else -- 1920
		render() -- 1921
	end -- 1921
	return host -- 1922
end -- 135
return ____exports -- 135