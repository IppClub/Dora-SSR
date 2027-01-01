-- [tsx]: Feed.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local Map = ____lualib.Map -- 1
local __TS__New = ____lualib.__TS__New -- 1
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
local ____Handheld = require("Dev.Mobile.Handheld") -- 12
local HandheldLibrary = ____Handheld.HandheldLibrary -- 12
local LayoutDialog = ____Handheld.LayoutDialog -- 12
local handheldLayout = ____Handheld.handheldLayout -- 12
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 13
local attachGamepad = ____Gamepad.attachGamepad -- 13
local findGamepadNode = ____Gamepad.findGamepadNode -- 13
local selectGamepadNode = ____Gamepad.selectGamepadNode -- 13
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 14
local mobileFontScale = ____Accessibility.mobileFontScale -- 14
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 15
local filterDiscoverGames = ____FeedModel.filterDiscoverGames -- 16
local nextFeedIndex = ____FeedModel.nextFeedIndex -- 17
local visibleFeedPages = ____FeedModel.visibleFeedPages -- 18
local normalizeFeedIndex = ____FeedModel.normalizeFeedIndex -- 19
local resolveDiscoverRefreshTab = ____FeedModel.resolveDiscoverRefreshTab -- 20
local resolveFeedGesture = ____FeedModel.resolveFeedGesture -- 21
local resolveFeedLocation = ____FeedModel.resolveFeedLocation -- 22
local ____TextInput = require("Dev.Mobile.TextInput") -- 28
local createTextInput = ____TextInput.createTextInput -- 28
local ____Controls = require("Dev.Mobile.Controls") -- 29
local MobileButton = ____Controls.MobileButton -- 29
local MobileChoiceButton = ____Controls.MobileChoiceButton -- 29
local MobileNewButton = ____Controls.MobileNewButton -- 29
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 29
local ____Visual = require("Dev.Mobile.Visual") -- 30
local GoIcon = ____Visual.GoIcon -- 30
local roundedRectVerts = ____Visual.roundedRectVerts -- 30
local RoundedStencil = ____Visual.RoundedStencil -- 30
local RoundedSurface = ____Visual.SceneSurface -- 30
local VerticalGradient = ____Visual.VerticalGradient -- 30
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 31
local startPackagePanel = ____PackagePanel.startPackagePanel -- 31
local ____ProjectIndex = require("Dev.Mobile.ProjectIndex") -- 32
local ProjectIndex = ____ProjectIndex.ProjectIndex -- 32
local createFilterButton = ____ProjectIndex.createFilterButton -- 32
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 33
local normalizeMobileProjectName = ____ProjectCreate.normalizeMobileProjectName -- 33
local Updater = require("Tools.SelfUpdater.Service") -- 35
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 36
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 36
local colors = goTheme -- 80
local fontName = goTheme.font -- 82
local createSheetHeight = 304 -- 83
local createInputHeight = 44 -- 84
local createInputTop = 140 -- 85
local function OverlayActionButton(props) -- 89
	return React.createElement( -- 90
		"node", -- 90
		{ -- 90
			key = props.key, -- 90
			tag = props.tag, -- 90
			x = props.x, -- 90
			y = props.y or 20, -- 90
			width = props.width, -- 90
			height = 48, -- 90
			anchorX = 0, -- 90
			anchorY = 0, -- 90
			touchEnabled = true, -- 90
			swallowTouches = true, -- 90
			onTapped = props.onTapped -- 90
		}, -- 90
		React.createElement( -- 90
			"draw-node", -- 90
			{renderOrder = 2}, -- 90
			React.createElement( -- 90
				"polygon-shape", -- 90
				{ -- 90
					verts = roundedRectVerts(props.width, 48, 14), -- 90
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 90
					borderWidth = goTheme.borderWidth / 2, -- 90
					borderColor = props.danger and goTheme.danger or colors.border -- 90
				} -- 90
			) -- 90
		), -- 90
		React.createElement("label", { -- 90
			x = props.width / 2, -- 90
			y = 24, -- 90
			fontName = fontName, -- 90
			fontSize = props.fontSize or 17, -- 90
			text = props.text, -- 90
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 90
			renderOrder = 3 -- 90
		}) -- 90
	) -- 90
end -- 89
local function conciseDescription(text, limit) -- 98
	local length = (utf8.len(text)) or 0 -- 99
	if length <= limit then -- 99
		return text -- 100
	end -- 100
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 101
	return string.sub(text, 1, stop - 1) .. "…" -- 102
end -- 98
local function formatTransferBytes(bytes) -- 105
	if bytes < 1024 then -- 105
		return tostring(math.floor(bytes)) .. " B" -- 106
	end -- 106
	local value = bytes -- 107
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 108
	for ____, unit in ipairs(units) do -- 109
		value = value / 1024 -- 110
		if value < 1024 or unit == "TiB" then -- 110
			return (string.format("%.1f", value) .. " ") .. unit -- 111
		end -- 111
	end -- 111
	return tostring(math.floor(bytes)) .. " B" -- 113
end -- 105
local function fitDownloadProgress(text, width) -- 118
	local singleLine = (string.gsub(text, "[\r\n\t]+", " ")) -- 119
	local label = Label(fontName, 12, true) -- 120
	label.textWidth = -1 -- 121
	local low = 0 -- 122
	local high = (utf8.len(singleLine)) or 0 -- 123
	label.text = singleLine -- 124
	if label.width > width then -- 124
		while low < high do -- 124
			local mid = math.floor((low + high + 1) / 2) -- 127
			label.text = conciseDescription(singleLine, mid) -- 128
			if label.width <= width then -- 128
				low = mid -- 129
			else -- 129
				high = mid - 1 -- 130
			end -- 130
		end -- 130
		label.text = conciseDescription(singleLine, low) -- 132
	end -- 132
	local result = label.text -- 134
	label:cleanup() -- 135
	return result -- 136
end -- 118
function ____exports.startMobileFeed(options) -- 139
	local host, dismissFilters, submitCreate, updatePanel, canBrowse, render, refreshDiscover -- 139
	local function getLocalEntries(dirtyProjectPath) -- 140
		return __TS__ArrayMap( -- 141
			options.getLocalEntries(dirtyProjectPath), -- 141
			function(____, entry) return __TS__ObjectAssign( -- 141
				{}, -- 141
				entry, -- 141
				{title = projectDisplayName(entry.workDir, entry.title)} -- 141
			) end -- 141
		) -- 141
	end -- 140
	local ____opt_2 = options.initialEntries -- 140
	local ____opt_0 = ____opt_2 and ____opt_2.discover -- 140
	local filterTags = ____opt_0 and ____opt_0.filterTags or ({}) -- 142
	local draft -- 143
	local tagPage = 0 -- 145
	local tagFocus = "" -- 146
	local tagGamepad = false -- 147
	local catalogEntries = {} -- 148
	local filters = {} -- 149
	local byTag = __TS__New(Map) -- 150
	local function matching(tags) -- 151
		local candidates = catalogEntries -- 153
		for ____, tag in ipairs(tags) do -- 154
			local bucket = byTag:get(tag) -- 155
			if not bucket then -- 155
				return {} -- 156
			end -- 156
			if #bucket <= #candidates then -- 156
				candidates = bucket -- 157
			end -- 157
		end -- 157
		return #tags <= 1 and candidates or filterDiscoverGames(candidates, tags) -- 159
	end -- 151
	local function getDiscoverEntries() -- 161
		catalogEntries = options.getDiscoverEntries() -- 162
		byTag:clear() -- 163
		filters = {} -- 164
		for ____, entry in ipairs(catalogEntries) do -- 165
			for ____, tag in ipairs(entry.tags or ({})) do -- 166
				local bucket = byTag:get(tag) -- 167
				if not bucket then -- 167
					bucket = {} -- 169
					byTag:set(tag, bucket) -- 170
					filters[#filters + 1] = tag -- 171
				end -- 171
				bucket[#bucket + 1] = entry -- 173
			end -- 173
		end -- 173
		if draft and #filters < 2 then -- 173
			dismissFilters() -- 176
		end -- 176
		if #filters == 0 then -- 176
			return catalogEntries -- 177
		end -- 177
		local ____opt_4 = options.getDefaultTag -- 177
		local recommended = ____opt_4 and ____opt_4() or "" -- 178
		local priority = {"mobile-feed", recommended, "gamepad", "touch"} -- 179
		filters = __TS__ArrayConcat( -- 180
			__TS__ArrayFilter( -- 180
				priority, -- 180
				function(____, tag, i) return byTag:has(tag) and __TS__ArrayIndexOf(priority, tag) == i end -- 180
			), -- 180
			__TS__ArraySort(__TS__ArrayFilter( -- 181
				filters, -- 181
				function(____, tag) return __TS__ArrayIndexOf(priority, tag) < 0 end -- 181
			)) -- 181
		) -- 181
		filterTags = __TS__ArrayFilter( -- 182
			filterTags, -- 182
			function(____, tag) return byTag:has(tag) end -- 182
		) -- 182
		if #filterTags == 0 then -- 182
			filterTags = {byTag:has(recommended) and recommended or filters[1]} -- 183
		end -- 183
		if draft then -- 183
			draft = __TS__ArrayFilter( -- 185
				draft, -- 185
				function(____, tag) return __TS__ArrayIndexOf(filters, tag) >= 0 end -- 185
			) -- 185
			if #draft == 0 then -- 185
				draft = __TS__ArraySlice(filterTags) -- 186
			end -- 186
		end -- 186
		return matching(filterTags) -- 188
	end -- 161
	local onPlay = options.onPlay -- 190
	local onRemix = options.onRemix -- 191
	local prepare = options.prepare -- 192
	local syncDiscover = options.syncDiscover -- 193
	local canShare = App.platform ~= "Web" -- 194
	local canShutdown = App.platform == "Linux" or App.platform == "Windows" or App.platform == "macOS" -- 195
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 196
	local tab = "local" -- 197
	local index = 0 -- 198
	local drag = Vec2.zero -- 199
	local dragAxis = "none" -- 200
	local discoverError = "" -- 201
	local preparing = false -- 202
	local transitioning = false -- 203
	local prepareStatus = "" -- 204
	local prepareProgress = 0 -- 205
	local prepareTransferredBytes = 0 -- 206
	local prepareCanceled = false -- 207
	local synchronizing = false -- 208
	local syncConfirmation -- 209
	local syncFailure = "" -- 210
	local managementOpen = false -- 211
	local deleteConfirmation -- 212
	local deleteFailed = false -- 213
	local catalogSyncing = false -- 214
	local catalogStatus = "" -- 215
	local catalogStatusView -- 216
	local repairResourceId = "" -- 217
	local userSelectedTab = false -- 218
	local active = true -- 219
	local leaving = false -- 220
	local packagePanel -- 221
	local handheld = options.initialHandheld == true -- 222
	local layoutOpen = false -- 223
	local settingsOpen = false -- 224
	local createOpen = false -- 225
	local projectIndexOpen = false -- 226
	local indexFocus = {} -- 227
	local quickFilter = false -- 228
	local indexSortCaches = {["local"] = {}, discover = {}} -- 229
	local createName = "" -- 230
	local createLanguage = "typescript" -- 231
	local dismissedCreateComposition = false -- 232
	local createError = "" -- 233
	local gamepadUsed = handheld -- 234
	local returnEntry = options.initialEntry -- 235
	local ____opt_6 = options.initialEntries -- 235
	local ____temp_10 = ____opt_6 and ____opt_6["local"] -- 237
	local ____opt_8 = options.initialEntries -- 237
	local rememberedEntries = {["local"] = ____temp_10, discover = ____opt_8 and ____opt_8.discover} -- 236
	local cardRef = reference() -- 240
	local neighborPages = {} -- 241
	local function showNeighbors(visible) -- 242
		for ____, page in ipairs(neighborPages) do -- 243
			page.visible = visible -- 243
		end -- 243
	end -- 242
	local mouthMask = reference() -- 245
	local launchRef = reference() -- 246
	local cableRef = reference() -- 247
	local slotRef = reference() -- 248
	local lastTouchTime = App.runningTime -- 249
	local guideShown = false -- 250
	local lastTapTime = -1 -- 251
	local transitionRevision = 0 -- 252
	local guidePlayed = false -- 253
	local function cancelGuide() -- 254
		lastTouchTime = App.runningTime -- 255
		guideShown = false -- 256
		local ____opt_11 = host:getChildByTag("go-gesture-guide") -- 256
		if ____opt_11 ~= nil then -- 256
			____opt_11:removeFromParent(true) -- 257
		end -- 257
	end -- 254
	local indexRef = reference() -- 259
	local infoRef = reference() -- 260
	local headerRef = reference() -- 261
	local menuRef = reference() -- 262
	local swapRef = reference() -- 263
	local gearRef = reference() -- 264
	local dragStartX = 0 -- 265
	local dragStartY = 0 -- 266
	local dragSampleTime = 0 -- 267
	local dragVelocityX = 0 -- 268
	local createInputRef = reference() -- 269
	local discover = getDiscoverEntries() -- 270
	local ____local = getLocalEntries() -- 271
	local initialLocation = (returnEntry and returnEntry.kind) == "discover" and #discover == 0 and #catalogEntries > 0 and ({tab = "discover", index = 0}) or resolveFeedLocation(____local, discover, returnEntry) -- 273
	tab = initialLocation.tab -- 275
	index = initialLocation.index -- 276
	host = Node() -- 278
	host.tag = "mobile-feed" -- 279
	host.scaleX = App.devicePixelRatio -- 280
	host.scaleY = App.devicePixelRatio -- 281
	host:addTo(Director.systemUI) -- 282
	local function isActive() -- 284
		return active and not leaving and host.parent ~= nil -- 284
	end -- 284
	local settingsOverlay -- 286
	local mountSettings -- 287
	local function openSettings() -- 288
		if not canBrowse() then -- 288
			return -- 289
		end -- 289
		cancelGuide() -- 290
		if settingsOverlay ~= nil then -- 290
			settingsOverlay:removeFromParent(true) -- 291
		end -- 291
		settingsOpen = true -- 292
		if mountSettings ~= nil then -- 292
			mountSettings() -- 293
		end -- 293
	end -- 288
	local function closeSettings(immediate) -- 295
		if immediate == nil then -- 295
			immediate = false -- 295
		end -- 295
		if not settingsOpen then -- 295
			return -- 296
		end -- 296
		settingsOpen = false -- 297
		if gearRef.current then -- 297
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 298
		end -- 298
		local menu = menuRef.current -- 299
		local overlay = settingsOverlay -- 300
		if not menu or immediate or App.reducedMotion then -- 300
			if overlay ~= nil then -- 300
				overlay:removeFromParent(true) -- 302
			end -- 302
			return -- 303
		end -- 303
		menu.tag = "mobile-feed-settings-closing" -- 305
		menu:perform(Spawn( -- 306
			Opacity(0.16, menu.opacity, 0), -- 308
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 309
			Move( -- 310
				0.16, -- 310
				menu.position, -- 310
				Vec2(menu.x, menu.y + 6), -- 310
				Ease.InQuad -- 310
			) -- 310
		)) -- 310
		thread(function() -- 313
			sleep(0.16) -- 314
			if overlay and overlay.parent then -- 314
				overlay:removeFromParent(true) -- 315
			end -- 315
		end) -- 313
	end -- 295
	local function showLayouts() -- 318
		layoutOpen = true -- 319
		render() -- 320
		selectGamepadNode(host, handheld and "mobile-layout-handheld" or "mobile-layout-touch") -- 321
	end -- 318
	local function cancelLayout() -- 323
		layoutOpen = false -- 324
		settingsOpen = true -- 325
		render() -- 326
		selectGamepadNode(host, "mobile-feed-layout") -- 327
	end -- 323
	local function chooseLayout(next) -- 329
		layoutOpen = false -- 330
		if next ~= handheld then -- 330
			handheld = next -- 332
			local ____opt_23 = options.onHandheldChanged -- 332
			if ____opt_23 ~= nil then -- 332
				____opt_23(next) -- 333
			end -- 333
		end -- 333
		render() -- 335
		selectGamepadNode(host, handheld and "mobile-handheld-current" or "mobile-feed-play") -- 336
	end -- 329
	local function entries() -- 338
		return tab == "discover" and discover or ____local -- 338
	end -- 338
	local function current() -- 339
		return entries()[normalizeFeedIndex( -- 339
			index, -- 339
			#entries() -- 339
		) + 1] -- 339
	end -- 339
	local rememberedEntryKey = "" -- 340
	local function rememberCurrent() -- 341
		local item = current() or (tab == "discover" and #catalogEntries > 0 and __TS__ObjectAssign({}, rememberedEntries.discover or catalogEntries[1]) or nil) -- 343
		if item == nil then -- 343
			return -- 345
		end -- 345
		item.filterTags = tab == "discover" and filterTags or nil -- 346
		local ____opt_25 = item.filterTags -- 346
		local key = ((((((((____opt_25 and __TS__ArrayJoin(item.filterTags, ",") or "") .. "\n") .. item.kind) .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 347
		if key == rememberedEntryKey then -- 347
			return -- 348
		end -- 348
		rememberedEntryKey = key -- 349
		rememberedEntries[item.kind] = item -- 350
		local ____opt_27 = options.onCurrentEntryChanged -- 350
		if ____opt_27 ~= nil then -- 350
			____opt_27(item) -- 351
		end -- 351
	end -- 341
	local function canEditCreate() -- 353
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 353
	end -- 353
	local createInput = createTextInput({ -- 354
		fontSize = math.floor(16 * mobileFontScale), -- 355
		singleLine = true, -- 356
		background = colors.background, -- 357
		getText = function() return createName end, -- 358
		setText = function(text) -- 359
			createName = text -- 360
		end, -- 359
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 362
		isEnabled = canEditCreate, -- 363
		onReturn = function() -- 364
			submitCreate() -- 365
			return true -- 366
		end -- 364
	}) -- 364
	local blurCreateInput = createInput.blur -- 369
	local function closeCreate() -- 370
		blurCreateInput() -- 371
		createOpen = false -- 372
		createName = "" -- 373
		createError = "" -- 374
		render() -- 375
	end -- 370
	local function openCreate() -- 377
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 377
			return -- 378
		end -- 378
		projectIndexOpen = false -- 379
		createOpen = true -- 380
		createLanguage = "typescript" -- 381
		createName = "" -- 382
		dismissedCreateComposition = false -- 383
		createError = "" -- 384
		render() -- 385
		createInput.deferFocus() -- 386
	end -- 377
	dismissFilters = function() -- 388
		draft = nil -- 389
		if quickFilter then -- 389
			projectIndexOpen = false -- 390
		end -- 390
		quickFilter = false -- 391
	end -- 388
	local function openProjectIndex(quick, gamepad) -- 393
		if quick == nil then -- 393
			quick = false -- 393
		end -- 393
		if gamepad == nil then -- 393
			gamepad = gamepadUsed -- 393
		end -- 393
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 393
			return -- 394
		end -- 394
		if tab == "local" then -- 394
			____local = getLocalEntries() -- 395
		end -- 395
		indexFocus = {gamepad = gamepad} -- 396
		quickFilter = quick and tab == "discover" and #filters > 1 -- 397
		draft = quickFilter and __TS__ArraySlice(filterTags) or nil -- 398
		tagPage = 0 -- 399
		tagFocus = "mobile-filter-0" -- 400
		tagGamepad = gamepad -- 401
		cancelGuide() -- 402
		projectIndexOpen = true -- 403
		render() -- 404
	end -- 393
	submitCreate = function() -- 406
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 406
			return -- 407
		end -- 407
		if createInput.isComposing() then -- 407
			return -- 408
		end -- 408
		local name = normalizeMobileProjectName(createName) -- 409
		if not name then -- 409
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 411
			render() -- 412
			return -- 413
		end -- 413
		local language = createLanguage -- 415
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 416
		blurCreateInput() -- 417
		createOpen = false -- 418
		createName = "" -- 419
		render() -- 420
		onRemix( -- 421
			draftEntry, -- 421
			function() return options.createProject(draftEntry.title, language) end -- 421
		) -- 421
	end -- 406
	local function openPackage(mode, path, pickOnOpen) -- 424
		if pickOnOpen == nil then -- 424
			pickOnOpen = false -- 424
		end -- 424
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 424
			return -- 436
		end -- 436
		projectIndexOpen = false -- 437
		settingsOpen = false -- 438
		render() -- 439
		packagePanel = startPackagePanel({ -- 440
			mode = mode, -- 441
			path = path, -- 442
			pickOnOpen = pickOnOpen, -- 443
			entry = current(), -- 444
			onNew = openCreate, -- 445
			onClosed = function() -- 446
				packagePanel = nil -- 447
			end, -- 446
			onImported = function(entry, play) -- 449
				if not isActive() then -- 449
					return -- 450
				end -- 450
				____local = getLocalEntries(entry.workDir) -- 451
				local imported = __TS__ArrayFind( -- 452
					____local, -- 452
					function(____, item) return item.workDir == entry.workDir end -- 452
				) or entry -- 452
				returnEntry = imported -- 453
				local location = resolveFeedLocation(____local, discover, imported) -- 454
				tab = "local" -- 455
				index = location.index -- 456
				render() -- 457
				if play then -- 457
					onPlay(imported) -- 458
				end -- 458
			end -- 449
		}) -- 449
	end -- 424
	local updateAvailable = Updater.getState().available -- 463
	local function openUpdate() -- 464
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 464
			return -- 465
		end -- 465
		if not Updater.getState().available then -- 465
			Updater.checkForUpdates() -- 466
		end -- 466
		updatePanel = createGoUpdaterPanel(function() -- 467
			updatePanel = nil -- 467
		end) -- 467
		updatePanel:addTo(Director.systemUI) -- 468
	end -- 464
	local receiveElapsed = 0 -- 470
	host:schedule(function(dt) -- 471
		receiveElapsed = receiveElapsed + dt -- 472
		if receiveElapsed < 0.5 then -- 472
			return false -- 473
		end -- 473
		receiveElapsed = 0 -- 474
		local available = Updater.getState().available -- 475
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 475
			updateAvailable = available -- 477
			render() -- 478
		end -- 478
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not layoutOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 478
			if not settingsOpen and not handheld and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 478
				local guide = createGestureGuide(zh) -- 504
				guide.order = 500 -- 505
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 506
				host:addChild(guide) -- 507
				guideShown = true -- 508
				guidePlayed = true -- 509
			end -- 509
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 511
			if path ~= "" then -- 511
				openPackage("receive", path) -- 512
			end -- 512
		end -- 512
		return false -- 514
	end) -- 471
	local function setTab(next) -- 517
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 517
			return -- 518
		end -- 518
		userSelectedTab = true -- 519
		returnEntry = nil -- 520
		if tab == next then -- 520
			return -- 521
		end -- 521
		if createOpen then -- 521
			blurCreateInput() -- 523
			createOpen = false -- 524
			createName = "" -- 525
			createError = "" -- 526
		end -- 526
		prepareStatus = "" -- 528
		local direction = next == "discover" and 1 or -1 -- 529
		local ____temp_29 -- 530
		if handheld or App.reducedMotion then -- 530
			____temp_29 = nil -- 530
		else -- 530
			____temp_29 = cardRef.current -- 530
		end -- 530
		local outgoing = ____temp_29 -- 530
		if outgoing ~= nil then -- 530
			outgoing:removeFromParent(false) -- 531
		end -- 531
		tab = next -- 532
		local target = rememberedEntries[next] -- 533
		local ____temp_32 -- 534
		if target == nil then -- 534
			____temp_32 = nil -- 534
		else -- 534
			____temp_32 = resolveFeedLocation(____local, discover, target) -- 534
		end -- 534
		local location = ____temp_32 -- 534
		index = (location and location.tab) == next and location.index or 0 -- 535
		render() -- 536
		if not handheld and not App.reducedMotion then -- 536
			local incoming = launchRef.current -- 538
			if incoming then -- 538
				incoming:perform(Spawn( -- 540
					Opacity(0.24, 0, 1), -- 542
					Move( -- 543
						0.43, -- 543
						Vec2(incoming.x + direction * 52, incoming.y), -- 543
						incoming.position, -- 543
						Ease.OutBack -- 543
					), -- 543
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 544
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 545
				)) -- 545
			end -- 545
			local ____opt_35 = infoRef.current -- 545
			if ____opt_35 ~= nil then -- 545
				____opt_35:perform(Spawn( -- 548
					Opacity(0.31, 0, 1), -- 548
					Move( -- 548
						0.31, -- 548
						Vec2(0, -16), -- 548
						Vec2.zero, -- 548
						Ease.OutCubic -- 548
					) -- 548
				)) -- 548
			end -- 548
			local ____opt_37 = swapRef.current -- 548
			if ____opt_37 ~= nil then -- 548
				____opt_37:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 549
			end -- 549
			if outgoing then -- 549
				local ghost = Node() -- 551
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 552
				local disable -- 553
				disable = function(node) -- 553
					node.touchEnabled = false -- 554
					node:eachChild(function(child) -- 555
						disable(child) -- 556
						return false -- 557
					end) -- 555
				end -- 553
				disable(outgoing) -- 560
				ghost:addChild(outgoing) -- 561
				host:addChild(ghost) -- 562
				outgoing:perform(Spawn( -- 563
					Opacity(0.19, outgoing.opacity, 0), -- 563
					Move( -- 563
						0.19, -- 563
						outgoing.position, -- 563
						Vec2(-direction * 48, 0), -- 563
						Ease.OutCubic -- 563
					) -- 563
				)) -- 563
				thread(function() -- 564
					sleep(0.2) -- 565
					if ghost.parent then -- 565
						ghost:removeFromParent(true) -- 566
					end -- 566
				end) -- 564
			end -- 564
		end -- 564
	end -- 517
	local function activate(action, item) -- 571
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 571
			return -- 572
		end -- 572
		if item.importOnly and (action ~= "play" or item.installed) then -- 572
			return -- 573
		end -- 573
		if item.webPlayUrl then -- 573
			render() -- 575
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 576
			if url then -- 576
				App:openURL(url) -- 577
			end -- 577
			return -- 578
		end -- 578
		item.launchError = nil -- 580
		local function done() -- 581
			if item.importOnly then -- 581
				render() -- 582
				return -- 582
			end -- 582
			returnEntry = item -- 583
			local ____temp_39 -- 584
			if action == "play" then -- 584
				____temp_39 = onPlay(item) -- 584
			else -- 584
				____temp_39 = onRemix(item) -- 584
			end -- 584
			return ____temp_39 -- 584
		end -- 581
		if item.kind == "local" or item.installed then -- 581
			done() -- 587
			return -- 588
		end -- 588
		preparing = true -- 590
		prepareProgress = 0 -- 591
		prepareTransferredBytes = 0 -- 592
		prepareCanceled = false -- 593
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 594
		render() -- 595
		local repairIncomplete = repairResourceId == item.id -- 596
		repairResourceId = "" -- 597
		prepare( -- 598
			item, -- 598
			repairIncomplete, -- 598
			function(progress, message, transferredBytes) -- 598
				if not isActive() then -- 598
					return -- 599
				end -- 599
				prepareProgress = math.max( -- 600
					0, -- 600
					math.min(1, progress) -- 600
				) -- 600
				if transferredBytes ~= nil then -- 600
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 601
				end -- 601
				prepareStatus = message -- 602
				render() -- 603
			end, -- 598
			function(success, ready, message, repairable) -- 604
				if not isActive() then -- 604
					return -- 605
				end -- 605
				preparing = false -- 606
				if not success or not ready then -- 606
					repairResourceId = repairable and item.id or "" -- 608
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 609
					render() -- 610
					return -- 611
				end -- 611
				item.fileName = ready.fileName -- 613
				item.workDir = ready.workDir -- 614
				item.installed = true -- 615
				prepareStatus = "" -- 616
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 616
					done() -- 617
				else -- 617
					render() -- 618
				end -- 618
			end, -- 604
			function() return prepareCanceled or not isActive() end -- 619
		) -- 619
	end -- 571
	local function cancelPrepare() -- 621
		if not preparing or prepareCanceled then -- 621
			return -- 622
		end -- 622
		prepareCanceled = true -- 623
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 624
		render() -- 625
	end -- 621
	local function closeManagement() -- 627
		managementOpen = false -- 628
		deleteConfirmation = nil -- 629
		deleteFailed = false -- 630
		render() -- 631
	end -- 627
	local function cancelDelete() -- 633
		deleteConfirmation = nil -- 634
		deleteFailed = false -- 635
		render() -- 636
	end -- 633
	local function confirmDelete() -- 638
		local target = deleteConfirmation -- 639
		if not target or not managementOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 639
			return -- 640
		end -- 640
		local ____opt_40 = options.deleteProject -- 640
		if not (____opt_40 and ____opt_40(target)) then -- 640
			deleteFailed = true -- 642
			render() -- 643
			return -- 644
		end -- 644
		deleteConfirmation = nil -- 646
		deleteFailed = false -- 647
		managementOpen = false -- 648
		returnEntry = nil -- 649
		rememberedEntries["local"] = nil -- 650
		rememberedEntryKey = "" -- 651
		____local = getLocalEntries() -- 652
		discover = getDiscoverEntries() -- 653
		index = math.min( -- 654
			index, -- 654
			math.max(0, #____local - 1) -- 654
		) -- 654
		render() -- 655
	end -- 638
	local function openManagement() -- 657
		local item = current() -- 658
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 658
			return -- 660
		end -- 660
		managementOpen = not managementOpen -- 661
		render() -- 662
	end -- 657
	local function dismissSyncConfirmation() -- 664
		syncConfirmation = nil -- 664
		render() -- 664
	end -- 664
	local function synchronize(item, force) -- 665
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 665
			return -- 667
		end -- 667
		syncConfirmation = nil -- 668
		managementOpen = false -- 669
		preparing = true -- 670
		synchronizing = true -- 671
		prepareProgress = 0 -- 672
		prepareTransferredBytes = 0 -- 673
		prepareCanceled = false -- 674
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 675
		render() -- 676
		options.sync( -- 677
			item, -- 677
			force, -- 677
			function(progress, message, transferredBytes) -- 677
				if not isActive() then -- 677
					return -- 678
				end -- 678
				prepareProgress = math.max( -- 679
					0, -- 679
					math.min(1, progress) -- 679
				) -- 679
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 680
				prepareStatus = message -- 681
				render() -- 682
			end, -- 677
			function(success, ready, message, forceable) -- 683
				if not isActive() then -- 683
					return -- 684
				end -- 684
				preparing = false -- 685
				synchronizing = false -- 686
				if success and ready then -- 686
					____local = getLocalEntries(ready.workDir) -- 688
					discover = getDiscoverEntries() -- 689
					local sameEntry = __TS__ArrayFindIndex( -- 690
						____local, -- 690
						function(____, entry) return entry.fileName == item.fileName end -- 690
					) -- 690
					local sameResource = __TS__ArrayFindIndex( -- 691
						____local, -- 691
						function(____, entry) -- 691
							local ____opt_42 = entry.resource -- 691
							local ____temp_46 = ____opt_42 and ____opt_42.id -- 691
							local ____opt_44 = item.resource -- 691
							return ____temp_46 == (____opt_44 and ____opt_44.id) -- 691
						end -- 691
					) -- 691
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 692
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 693
				else -- 693
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 695
					if not force and forceable and not prepareCanceled then -- 695
						syncFailure = prepareStatus -- 697
						syncConfirmation = item -- 698
					end -- 698
				end -- 698
				render() -- 701
			end, -- 683
			function() return prepareCanceled or not isActive() end -- 702
		) -- 702
	end -- 665
	canBrowse = function() return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not layoutOpen and not transitioning end -- 705
	local function selectGame(next) -- 707
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or not canBrowse() then -- 707
			return -- 708
		end -- 708
		local target = normalizeFeedIndex( -- 709
			next, -- 709
			#entries() -- 709
		) -- 709
		if index == target then -- 709
			return -- 710
		end -- 710
		returnEntry = nil -- 711
		index = target -- 712
		prepareStatus = "" -- 713
		render() -- 714
	end -- 707
	local function changePage(delta) -- 716
		local ____handheldLayout_result_47 = handheldLayout(App.safeArea.width, App.safeArea.height) -- 717
		local rows = ____handheldLayout_result_47.rows -- 717
		local page = math.floor(index / rows) + delta -- 718
		if page >= 0 and page * rows < #entries() then -- 718
			selectGame(page * rows + index % rows) -- 719
		end -- 719
	end -- 716
	local function commit(action) -- 721
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 721
			return -- 722
		end -- 722
		if action == "play" or action == "remix" then -- 722
			local card = cardRef.current -- 724
			if card then -- 724
				card.position = Vec2.zero -- 725
			end -- 725
		end -- 725
		repeat -- 725
			local ____switch155 = action -- 725
			local ____cond155 = ____switch155 == "previous" or ____switch155 == "next" -- 725
			if ____cond155 then -- 725
				do -- 725
					returnEntry = nil -- 730
					local target = nextFeedIndex( -- 731
						index + (action == "next" and 1 or -1), -- 731
						#entries(), -- 731
						tab -- 731
					) -- 731
					if target == index then -- 731
						local card = cardRef.current -- 733
						if card then -- 733
							card.position = Vec2.zero -- 734
						end -- 734
						showNeighbors(false) -- 735
						return -- 736
					end -- 736
					transitionRevision = transitionRevision + 1 -- 738
					local revision = transitionRevision -- 738
					local duration = App.reducedMotion and 0 or 0.32 -- 739
					local function finish() -- 740
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 740
							return -- 741
						end -- 741
						index = target -- 742
						transitioning = false -- 743
						App:vibrate(0.012) -- 744
						render() -- 745
					end -- 740
					local card = cardRef.current -- 747
					if duration > 0 and card then -- 747
						transitioning = "browse" -- 749
						showNeighbors(true) -- 750
						card:perform(Move( -- 751
							duration, -- 751
							card.position, -- 751
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 751
							Ease.OutCubic -- 751
						)) -- 751
						thread(function() -- 752
							sleep(duration) -- 753
							finish() -- 754
						end) -- 752
					else -- 752
						finish() -- 756
					end -- 756
					return -- 757
				end -- 757
			end -- 757
			____cond155 = ____cond155 or ____switch155 == "play" -- 757
			if ____cond155 then -- 757
				do -- 757
					local item = current() -- 760
					local cartridge = launchRef.current -- 761
					local slot = slotRef.current -- 762
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 762
						activate("play", item) -- 764
						return -- 765
					end -- 765
					transitioning = "play" -- 767
					transitionRevision = transitionRevision + 1 -- 768
					local revision = transitionRevision -- 768
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 769
						local node = ref.current -- 770
						if node then -- 770
							node:perform(Opacity(0.16, node.opacity, 0)) -- 771
						end -- 771
					end -- 771
					local slotX = App.safeArea.left - 30 -- 773
					local mouthX = slotX + 143.5 -- 774
					local fit = math.min(1, 216 / cartridge.height) -- 775
					local halfWidth = cartridge.width * fit / 2 -- 776
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 777
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 778
					if slot then -- 778
						slot:stopAllActions() -- 780
						slot:perform(Spawn( -- 781
							Opacity(0.22, slot.opacity, 1), -- 781
							Move( -- 781
								0.22, -- 781
								slot.position, -- 781
								Vec2(slotX, cartridge.y - 140), -- 781
								Ease.OutCubic -- 781
							) -- 781
						)) -- 781
					end -- 781
					if mouthMask.current then -- 781
						mouthMask.current:perform(Move( -- 784
							0.22, -- 784
							mouthMask.current.position, -- 784
							Vec2(mouthX, 0), -- 784
							Ease.OutCubic -- 784
						)) -- 784
					end -- 784
					cartridge:stopAllActions() -- 786
					cartridge:perform(Sequence( -- 787
						Spawn( -- 788
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 789
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 790
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 791
						), -- 791
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 793
					)) -- 793
					thread(function() -- 795
						sleep(0.74) -- 796
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 796
							return -- 797
						end -- 797
						transitioning = false -- 798
						activate("play", item) -- 799
					end) -- 795
					return -- 801
				end -- 801
			end -- 801
			____cond155 = ____cond155 or ____switch155 == "remix" -- 801
			if ____cond155 then -- 801
				activate( -- 804
					"remix", -- 804
					current() -- 804
				) -- 804
				return -- 805
			end -- 805
			do -- 805
				return -- 807
			end -- 807
		until true -- 807
	end -- 721
	local function openAgentConfig() -- 811
		settingsOpen = false -- 812
		render() -- 813
		startMobileLLMManager({ -- 814
			coveredNode = host, -- 815
			selectedId = getMobileLLMSelection(), -- 816
			onSelected = function() -- 817
			end, -- 817
			onClose = function() -- 818
				if isActive() then -- 818
					render() -- 819
				end -- 819
			end -- 818
		}) -- 818
	end -- 811
	local function switchMode() -- 823
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 823
			return -- 824
		end -- 824
		leaving = true -- 825
		options.onSwitchMode() -- 826
	end -- 823
	host:slot("SwitchUIMode", switchMode) -- 828
	render = function(forResize) -- 829
		if forResize == nil then -- 829
			forResize = false -- 829
		end -- 829
		if not isActive() then -- 829
			return -- 830
		end -- 830
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 830
			transitionRevision = transitionRevision + 1 -- 833
			transitioning = false -- 834
		end -- 834
		catalogStatusView = nil -- 836
		settingsOverlay = nil -- 837
		cardRef = reference() -- 838
		neighborPages = {} -- 839
		mouthMask = reference() -- 840
		launchRef = reference() -- 841
		cableRef = reference() -- 842
		slotRef = reference() -- 843
		infoRef = reference() -- 844
		indexRef = reference() -- 845
		local safeContentWidth = App.safeArea.width - 40 -- 847
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 848
			300, -- 848
			math.floor(safeContentWidth * 0.42) -- 848
		) -- 848
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 849
		local ____createOpen_54 = createOpen -- 850
		if ____createOpen_54 then -- 850
			local ____opt_52 = createInputRef.current -- 850
			____createOpen_54 = (____opt_52 and ____opt_52.width) == expectedInputWidth -- 850
		end -- 850
		local keptInput = ____createOpen_54 and createInputRef.current or nil -- 850
		local restoreFocus = createInput.isFocused() -- 851
		if keptInput ~= nil then -- 851
			keptInput:removeFromParent(false) -- 852
		end -- 852
		if not keptInput then -- 852
			createInput.unmount() -- 854
			createInputRef = reference() -- 855
		end -- 855
		local createPanelRef = reference() -- 857
		host:removeAllChildren() -- 858
		host.scaleX = App.devicePixelRatio -- 859
		host.scaleY = App.devicePixelRatio -- 860
		local ____App_visualSize_57 = App.visualSize -- 861
		local width = ____App_visualSize_57.width -- 861
		local height = ____App_visualSize_57.height -- 861
		local safe = App.safeArea -- 862
		local left = safe.left -- 863
		local bottom = safe.bottom -- 864
		local usableWidth = safe.width -- 865
		local showFilter = tab == "discover" and #filters > 1 -- 866
		local compactFilter = usableWidth < (zh and 410 or 446) -- 867
		local compactCreate = showFilter and usableWidth < (zh and 348 or 390) -- 868
		local usableHeight = safe.height -- 869
		local wide = usableWidth >= 760 -- 870
		local compact = not wide and usableHeight < 700 -- 871
		local shortLandscape = wide and usableHeight < 500 -- 872
		local data = entries() -- 874
		index = normalizeFeedIndex(index, #data) -- 875
		local item = current() -- 876
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (#catalogEntries > 0 and (zh and "没有匹配的作品，请调整筛选" or "No matches. Change filters.") or (zh and "暂无移动作品" or "No mobile games yet"))) -- 877
		rememberCurrent() -- 881
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 882
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 883
		local infoHeight = 132 -- 884
		local bottomSpace = horizontal and 28 or math.max( -- 885
			48, -- 885
			math.min(80, usableHeight * 0.09) -- 885
		) -- 885
		local actionsY = bottom + bottomSpace -- 886
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 887
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 888
		local descriptionY = infoTop - 24 -- 889
		local headerHeight = 76 -- 892
		local indexSpace = 26 -- 893
		local availableHeight = horizontal and math.max(1, usableHeight - headerHeight - indexSpace) or bottom + usableHeight - 66 - (infoTop + 24) -- 894
		local coverScale = horizontal and math.min( -- 897
			1.278, -- 898
			math.max(1, usableWidth * 0.48 - 48) / 236, -- 898
			math.max(1, availableHeight - 24) / 308 -- 898
		) or math.max( -- 898
			0.4, -- 899
			math.min(1.278, (usableWidth - 52) * 0.9 / 236, (availableHeight - 48) * 0.9 / 308) -- 899
		) -- 899
		local coverWidth = 236 * coverScale -- 900
		local coverHeight = 308 * coverScale -- 901
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 902
		local coverY = (horizontal and bottom + indexSpace or infoTop + 24) + (availableHeight - coverHeight) / 2 -- 903
		local restCoverY = coverY + coverHeight / 2 -- 904
		local gestureHintY = bottom + 18 -- 905
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 907
		local canDelete = (item and item.kind) == "local" and not not item.workDir and not not item.fileName and options.deleteProject ~= nil -- 908
		local canManage = (item and item.kind) == "local" and (canShare or canSync or canDelete) -- 909
		local actionHeight = 44 -- 910
		local actionFontSize = math.floor(15 * mobileFontScale) -- 911
		local actionGap = 6 -- 912
		local actionWidth = math.min( -- 913
			106, -- 913
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 913
		) -- 913
		local pages = visibleFeedPages(index, #data, tab) -- 914
		local headerRenderOrder = 1000 -- 915
		local ____array_64 = __TS__SparseArrayNew( -- 915
			{tag = "mobile-feed-layout", icon = "swap", text = zh and "界面布局" or "Go layout", run = showLayouts}, -- 917
			table.unpack(handheld and canManage and ({{tag = "mobile-feed-manage", icon = "more", text = zh and "管理作品" or "Manage game", run = openManagement}}) or ({})) -- 918
		) -- 918
		__TS__SparseArrayPush( -- 918
			____array_64, -- 918
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 919
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 920
		) -- 920
		__TS__SparseArrayPush( -- 920
			____array_64, -- 920
			{ -- 921
				tag = "mobile-feed-index-menu", -- 921
				icon = "files", -- 921
				text = zh and "作品目录" or "Game index", -- 921
				run = function() return openProjectIndex() end -- 921
			}, -- 921
			{ -- 922
				tag = "mobile-feed-import", -- 922
				icon = "plus", -- 922
				text = zh and "导入作品包" or "Import package", -- 922
				run = function() return openPackage("add", nil, true) end -- 922
			}, -- 922
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 923
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 924
		) -- 924
		local settingsActions = {__TS__SparseArraySpread(____array_64)} -- 916
		local onShutdown = options.onShutdown -- 926
		if canShutdown and onShutdown then -- 926
			settingsActions[#settingsActions + 1] = { -- 927
				tag = "mobile-engine-shutdown", -- 928
				icon = "close", -- 928
				text = zh and "关闭引擎" or "Quit engine", -- 928
				run = function() -- 928
					if isActive() and host.visible and HttpServer.wsConnectionCount == 0 then -- 928
						onShutdown() -- 929
					end -- 929
				end -- 928
			} -- 928
		end -- 928
		local settingsTop = handheld and usableHeight < 380 and 44 or 64 -- 932
		local settingsRowHeight = math.max( -- 933
			20, -- 933
			math.min( -- 933
				48, -- 933
				math.floor((usableHeight - settingsTop - 18) / #settingsActions) -- 933
			) -- 933
		) -- 933
		local settingsHeight = 12 + #settingsActions * settingsRowHeight -- 934
		local function feedInputBlocked() -- 937
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or not canBrowse() -- 937
		end -- 937
		local ____toNode_141 = toNode -- 939
		local ____React_createElement_140 = React.createElement -- 939
		local ____array_139 = __TS__SparseArrayNew( -- 939
			"node", -- 939
			{ -- 939
				tag = "mobile-feed-scene", -- 939
				x = -width / 2, -- 939
				y = -height / 2, -- 939
				width = width, -- 939
				height = height, -- 939
				anchorX = 0, -- 939
				anchorY = 0, -- 939
				touchEnabled = true, -- 939
				onTapBegan = function() -- 939
					if handheld or feedInputBlocked() then -- 939
						return -- 950
					end -- 950
					cancelGuide() -- 951
					drag = Vec2.zero -- 952
					dragAxis = "none" -- 953
					dragSampleTime = App.runningTime -- 954
					dragVelocityX = 0 -- 955
					local ____opt_65 = cardRef.current -- 955
					if ____opt_65 ~= nil then -- 955
						____opt_65:stopAllActions() -- 956
					end -- 956
					local ____opt_67 = launchRef.current -- 956
					if ____opt_67 ~= nil then -- 956
						____opt_67:stopAllActions() -- 957
					end -- 957
					local ____opt_69 = slotRef.current -- 957
					if ____opt_69 ~= nil then -- 957
						____opt_69:stopAllActions() -- 958
					end -- 958
					local ____opt_71 = cableRef.current -- 958
					if ____opt_71 ~= nil then -- 958
						____opt_71:stopAllActions() -- 959
					end -- 959
					local ____opt_73 = launchRef.current -- 959
					dragStartX = (____opt_73 and ____opt_73.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 960
					local ____opt_75 = cardRef.current -- 960
					dragStartY = ____opt_75 and ____opt_75.y or 0 -- 961
					if indexRef.current then -- 961
						indexRef.current.opacity = 1 -- 962
					end -- 962
				end, -- 949
				onTapMoved = function(touch) -- 949
					if handheld or feedInputBlocked() then -- 949
						return -- 965
					end -- 965
					drag = drag:add(touch.delta) -- 966
					local elapsed = App.runningTime - dragSampleTime -- 967
					if elapsed > 0 then -- 967
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 968
					end -- 968
					dragSampleTime = App.runningTime -- 969
					if dragAxis == "none" and math.max( -- 969
						math.abs(drag.x), -- 970
						math.abs(drag.y) -- 970
					) >= 12 then -- 970
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 971
						if dragAxis == "vertical" then -- 971
							showNeighbors(true) -- 972
						end -- 972
						if dragAxis == "horizontal" and infoRef.current then -- 972
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 973
						end -- 973
					end -- 973
					if not preparing and not transitioning and cardRef.current then -- 973
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 976
						if dragAxis == "horizontal" and slotRef.current then -- 976
							local distance = drag.x + dragStartX / 0.3 -- 978
							local progress = math.max( -- 979
								0, -- 979
								math.min(1, -distance / 115) -- 979
							) -- 979
							slotRef.current.opacity = math.min(1, progress * 2) -- 980
							slotRef.current.x = left - 220 + progress * 190 -- 981
							if launchRef.current then -- 981
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 983
									distance * 0.3, -- 983
									42, -- 983
									math.max(0, width - 70 - coverX - coverWidth) -- 983
								)) -- 983
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 984
								local ____launchRef_current_78 = launchRef.current -- 985
								local ____temp_77 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 985
								launchRef.current.scaleY = ____temp_77 -- 985
								____launchRef_current_78.scaleX = ____temp_77 -- 985
								slotRef.current.y = launchRef.current.y - 140 -- 986
								local cable = cableRef.current -- 987
								if cable then -- 987
									local reach = math.max( -- 989
										0, -- 989
										math.min(1, distance / 115) -- 989
									) -- 989
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 990
									cable.opacity = reach -- 991
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 992
								end -- 992
							end -- 992
						end -- 992
						cardRef.current.position = offset -- 996
					end -- 996
				end, -- 964
				onTapEnded = function() -- 964
					if handheld or feedInputBlocked() then -- 964
						return -- 1000
					end -- 1000
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 1001
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 1001
						lastTapTime = -1 -- 1003
						commit("remix") -- 1004
						return -- 1005
					end -- 1005
					lastTapTime = isTap and App.runningTime or -1 -- 1007
					local action = resolveFeedGesture( -- 1008
						dragAxis == "horizontal" and drag.x or 0, -- 1009
						dragAxis == "vertical" and drag.y or 0, -- 1010
						usableWidth, -- 1011
						usableHeight, -- 1012
						false, -- 1013
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 1014
					) -- 1014
					drag = Vec2.zero -- 1016
					dragAxis = "none" -- 1017
					if indexRef.current then -- 1017
						indexRef.current.opacity = 1 -- 1018
					end -- 1018
					if action == "remix" then -- 1018
						local cable = cableRef.current -- 1020
						local card = launchRef.current -- 1020
						local item = current() -- 1020
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 1020
							transitioning = "remix" -- 1022
							transitionRevision = transitionRevision + 1 -- 1023
							local revision = transitionRevision -- 1023
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 1024
							cable:perform(Spawn( -- 1025
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 1025
								Opacity(0.12, cable.opacity, 1) -- 1025
							)) -- 1025
							thread(function() -- 1026
								sleep(0.24) -- 1027
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 1027
									return -- 1028
								end -- 1028
								App:vibrate(0.012) -- 1029
								sleep(0.12) -- 1030
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 1030
									return -- 1031
								end -- 1031
								transitioning = false -- 1032
								render() -- 1033
								activate("remix", item) -- 1034
							end) -- 1026
							return -- 1036
						end -- 1036
					end -- 1036
					if action ~= "play" then -- 1036
						local duration = App.reducedMotion and 0 or 0.23 -- 1040
						local slot = slotRef.current -- 1041
						local launch = launchRef.current -- 1042
						local info = infoRef.current -- 1043
						local cable = cableRef.current -- 1044
						if cable then -- 1044
							cable:perform(Spawn( -- 1045
								Opacity(duration, cable.opacity, 0), -- 1045
								Move( -- 1045
									duration, -- 1045
									cable.position, -- 1045
									Vec2(width + 8, cable.y), -- 1045
									Ease.OutCubic -- 1045
								) -- 1045
							)) -- 1045
						end -- 1045
						if slot then -- 1045
							slot:perform(Spawn( -- 1047
								Opacity(duration, slot.opacity, 0), -- 1048
								Move( -- 1048
									duration, -- 1048
									slot.position, -- 1048
									Vec2(left - 220, slot.y), -- 1048
									Ease.OutCubic -- 1048
								) -- 1048
							)) -- 1048
						end -- 1048
						if launch then -- 1048
							launch:perform(Spawn( -- 1051
								Move( -- 1053
									duration, -- 1053
									launch.position, -- 1053
									Vec2(coverX + coverWidth / 2, restCoverY), -- 1053
									Ease.OutCubic -- 1053
								), -- 1053
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 1054
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 1055
							)) -- 1055
						end -- 1055
						if info then -- 1055
							info:perform(Opacity(duration, info.opacity, 1)) -- 1058
						end -- 1058
					end -- 1058
					if action == "none" and cardRef.current then -- 1058
						local card = cardRef.current -- 1061
						showNeighbors(false) -- 1062
						if card.y ~= 0 then -- 1062
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 1063
						end -- 1063
					end -- 1063
					commit(action) -- 1065
				end, -- 999
				onMouseWheel = function(delta) -- 999
					if feedInputBlocked() then -- 999
						return -- 1068
					end -- 1068
					cancelGuide() -- 1069
					if handheld then -- 1069
						selectGame(index + (delta.y > 0 and -1 or 1)) -- 1070
						return -- 1070
					end -- 1070
					commit(delta.y > 0 and "previous" or "next") -- 1071
				end -- 1067
			}, -- 1067
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}) -- 1067
		) -- 1067
		local ____temp_79 -- 1075
		if not handheld then -- 1075
			____temp_79 = React.createElement( -- 1075
				React.Fragment, -- 1075
				nil, -- 1075
				React.createElement( -- 1075
					"node", -- 1075
					{ -- 1075
						order = 1, -- 1075
						tag = "mobile-feed-slot", -- 1075
						ref = slotRef, -- 1075
						x = left - 220, -- 1075
						y = coverY + (coverHeight - 280) / 2, -- 1075
						opacity = 0 -- 1075
					}, -- 1075
					React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 1075
				), -- 1075
				React.createElement( -- 1075
					"node", -- 1075
					{ -- 1075
						tag = "mobile-feed-remix-cable", -- 1075
						ref = cableRef, -- 1075
						x = width + 8, -- 1075
						y = coverY + coverHeight / 2, -- 1075
						opacity = 0, -- 1075
						order = 3 -- 1075
					}, -- 1075
					React.createElement(RoundedSurface, { -- 1075
						x = 0, -- 1075
						y = -32, -- 1075
						width = 16, -- 1075
						height = 64, -- 1075
						radius = 3, -- 1075
						fillColor = 4280695863, -- 1075
						borderWidth = goTheme.borderWidth, -- 1075
						borderColor = 4285895812 -- 1075
					}), -- 1075
					React.createElement( -- 1075
						"draw-node", -- 1075
						{onMount = function(board) -- 1075
							do -- 1075
								local pin = 0 -- 1082
								while pin < 8 do -- 1082
									local lane = pin - 3.5 -- 1083
									local y = lane * 7 -- 1084
									local endY = lane * 14 -- 1085
									local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 1086
									local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 1087
									board:drawPolyline( -- 1088
										{ -- 1088
											Vec2(10, y), -- 1088
											Vec2(bend, y), -- 1088
											Vec2( -- 1088
												bend + math.abs(endY - y), -- 1088
												endY -- 1088
											), -- 1088
											Vec2(width + 8, endY) -- 1088
										}, -- 1088
										1.15, -- 1088
										copper, -- 1088
										false -- 1088
									) -- 1088
									board:drawSegment( -- 1089
										Vec2(-2, y), -- 1089
										Vec2(8, y), -- 1089
										1.9, -- 1089
										Color(goTheme.brand) -- 1089
									) -- 1089
									local via = Vec2( -- 1090
										bend + math.abs(endY - y), -- 1090
										endY -- 1090
									) -- 1090
									board:drawDot(via, 2.6, copper) -- 1091
									board:drawDot( -- 1092
										via, -- 1092
										1.1, -- 1092
										Color(goTheme.panel) -- 1092
									) -- 1092
									pin = pin + 1 -- 1082
								end -- 1082
							end -- 1082
						end} -- 1081
					) -- 1081
				) -- 1081
			) -- 1081
		else -- 1081
			____temp_79 = nil -- 1096
		end -- 1096
		__TS__SparseArrayPush(____array_139, ____temp_79) -- 1096
		local ____React_createElement_135 = React.createElement -- 1096
		local ____temp_134 = {visible = not projectIndexOpen or quickFilter, order = 2} -- 1096
		local ____handheld_112 -- 1098
		if handheld then -- 1098
			____handheld_112 = React.createElement( -- 1098
				React.Fragment, -- 1098
				nil, -- 1098
				React.createElement( -- 1098
					"node", -- 1098
					{x = left, y = bottom}, -- 1098
					React.createElement( -- 1098
						HandheldLibrary, -- 1100
						{ -- 1100
							width = usableWidth, -- 1100
							height = usableHeight, -- 1100
							zh = zh, -- 1100
							entries = data, -- 1100
							index = index, -- 1100
							tab = tab, -- 1100
							emptyTitle = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1100
							status = item and item.launchError or prepareStatus, -- 1100
							importOnly = item and item.importOnly, -- 1100
							filterCount = showFilter and #__TS__ArrayFilter( -- 1100
								filterTags, -- 1104
								function(____, tag) return tag ~= "mobile-feed" end -- 1104
							) or nil, -- 1104
							onSelect = selectGame, -- 1104
							onPage = changePage, -- 1104
							onTab = setTab, -- 1104
							onIndex = function() return openProjectIndex() end, -- 1104
							onSettings = openSettings, -- 1104
							onPlay = function() return commit("play") end, -- 1104
							onRemix = function() return commit("remix") end, -- 1104
							onFilter = function() return openProjectIndex(true) end, -- 1104
							onCreate = options.createProject and openCreate or nil, -- 1104
							onManage = canManage and openManagement or nil, -- 1104
							onEmpty = function() -- 1104
								if tab == "local" then -- 1104
									openPackage("add", nil, true) -- 1111
								elseif showFilter then -- 1111
									openProjectIndex(true) -- 1112
								elseif discoverError ~= "" then -- 1112
									refreshDiscover(true) -- 1113
								else -- 1113
									openProjectIndex() -- 1114
								end -- 1114
							end -- 1110
						} -- 1110
					) -- 1110
				), -- 1110
				React.createElement("node", {tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}) -- 1110
			) -- 1110
		else -- 1110
			local ____React_createElement_111 = React.createElement -- 1110
			local ____React_Fragment_109 = React.Fragment -- 1110
			local ____React_createElement_result_110 = React.createElement( -- 1110
				"node", -- 1110
				{ -- 1110
					order = 100, -- 1110
					width = width, -- 1110
					height = height, -- 1110
					anchorX = 0, -- 1110
					anchorY = 0, -- 1110
					touchEnabled = true, -- 1110
					swallowTouches = false, -- 1110
					onTapFilter = function(touch) -- 1110
						touch.enabled = false -- 1128
						cancelGuide() -- 1129
					end -- 1127
				} -- 1127
			) -- 1127
			local ____createOpen_101 -- 1132
			if createOpen then -- 1132
				____createOpen_101 = nil -- 1132
			else -- 1132
				local ____temp_100 -- 1132
				if item ~= nil then -- 1132
					local ____React_createElement_99 = React.createElement -- 1132
					local ____temp_98 = { -- 1132
						width = width, -- 1132
						height = height, -- 1132
						anchorX = 0, -- 1132
						anchorY = 0, -- 1132
						stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - headerHeight, radius = 0}) -- 1132
					} -- 1132
					local ____React_createElement_97 = React.createElement -- 1132
					local ____temp_95 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 1132
					local ____TS__ArrayMap_result_96 = __TS__ArrayMap( -- 1141
						pages, -- 1141
						function(____, page) -- 1141
							local entry = data[page.index + 1] -- 1142
							local activePage = page.offset == 0 -- 1143
							if not activePage then -- 1143
								return React.createElement( -- 1144
									"node", -- 1144
									{ -- 1144
										y = -page.offset * usableHeight, -- 1144
										visible = false, -- 1144
										onMount = function(node) -- 1144
											neighborPages[#neighborPages + 1] = node -- 1145
										end -- 1145
									}, -- 1145
									React.createElement(Cartridge, { -- 1145
										entry = entry, -- 1145
										x = coverX, -- 1145
										y = coverY, -- 1145
										width = coverWidth, -- 1145
										height = coverHeight -- 1145
									}) -- 1145
								) -- 1145
							end -- 1145
							local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 1149
							local authorRef = reference() -- 1150
							local ____React_createElement_93 = React.createElement -- 1150
							local ____React_createElement_result_92 = React.createElement( -- 1150
								"clip-node", -- 1150
								{stencil = React.createElement( -- 1150
									"node", -- 1150
									{ref = activePage and mouthMask or nil}, -- 1150
									React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 1150
								)}, -- 1150
								React.createElement( -- 1150
									"node", -- 1150
									{ -- 1150
										tag = activePage and "mobile-feed-cartridge" or nil, -- 1150
										ref = activePage and launchRef or nil, -- 1150
										x = coverX + coverWidth / 2, -- 1150
										y = coverY + coverHeight / 2, -- 1150
										width = coverWidth, -- 1150
										height = coverHeight, -- 1150
										anchorX = 0.5, -- 1150
										anchorY = 0.5 -- 1150
									}, -- 1150
									React.createElement(Cartridge, { -- 1150
										entry = entry, -- 1150
										x = 0, -- 1150
										y = 0, -- 1150
										width = coverWidth, -- 1150
										height = coverHeight -- 1150
									}) -- 1150
								) -- 1150
							) -- 1150
							local ____temp_84 -- 1167
							if #data > 0 then -- 1167
								____temp_84 = React.createElement( -- 1167
									"node", -- 1167
									{ -- 1167
										tag = activePage and "mobile-feed-index" or nil, -- 1167
										ref = activePage and indexRef or nil, -- 1167
										x = coverX + coverWidth / 2 - 40, -- 1167
										y = horizontal and coverY - indexSpace or infoTop + 28, -- 1167
										width = 80, -- 1167
										height = 24, -- 1167
										anchorX = 0, -- 1167
										anchorY = 0, -- 1167
										touchEnabled = activePage, -- 1167
										swallowTouches = true, -- 1167
										onMount = pressFeedback, -- 1167
										onTapped = function() return openProjectIndex() end -- 1167
									}, -- 1167
									React.createElement( -- 1167
										"label", -- 1167
										{ -- 1167
											x = 40, -- 1167
											y = 12, -- 1167
											fontName = fontName, -- 1167
											fontSize = 10, -- 1167
											text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 1167
											color3 = goTheme.muted -- 1167
										} -- 1167
									) -- 1167
								) -- 1167
							else -- 1167
								____temp_84 = nil -- 1191
							end -- 1191
							local ____React_createElement_91 = React.createElement -- 1191
							local ____array_90 = __TS__SparseArrayNew( -- 1191
								"node", -- 1191
								{ref = activePage and infoRef or nil}, -- 1191
								React.createElement( -- 1191
									"label", -- 1191
									{ -- 1191
										tag = activePage and "mobile-feed-current-title" or nil, -- 1191
										x = infoX, -- 1191
										y = infoTop, -- 1191
										anchorX = 0, -- 1191
										fontName = goTheme.headingFont, -- 1191
										fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 1191
										text = conciseDescription( -- 1191
											displayTitle, -- 1200
											math.floor(infoWidth / 24) -- 1200
										), -- 1200
										textWidth = -1, -- 1200
										color3 = goTheme.text, -- 1200
										alignment = "Left" -- 1200
									} -- 1200
								), -- 1200
								React.createElement( -- 1200
									Description, -- 1205
									{ -- 1205
										text = entry.description or "", -- 1205
										x = infoX, -- 1205
										y = descriptionY, -- 1205
										width = infoWidth, -- 1205
										active = activePage, -- 1205
										onExpand = function(expanded, extraHeight) -- 1205
											if not activePage then -- 1205
												return -- 1212
											end -- 1212
											local offset = expanded and extraHeight or 0 -- 1213
											local duration = App.reducedMotion and 0 or 0.26 -- 1214
											local info = infoRef.current -- 1215
											local author = authorRef.current -- 1216
											local count = indexRef.current -- 1217
											local cart = launchRef.current -- 1218
											if info then -- 1218
												info:perform(Move( -- 1219
													duration, -- 1219
													info.position, -- 1219
													Vec2(0, offset), -- 1219
													Ease.OutCubic -- 1219
												)) -- 1219
											end -- 1219
											if author then -- 1219
												author:perform(Move( -- 1221
													duration, -- 1223
													author.position, -- 1224
													Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1225
													Ease.OutCubic -- 1226
												)) -- 1226
											end -- 1226
											if not horizontal then -- 1226
												restCoverY = coverY + coverHeight / 2 + offset -- 1230
												if cart then -- 1230
													cart:perform(Move( -- 1231
														duration, -- 1231
														cart.position, -- 1231
														Vec2(cart.x, restCoverY), -- 1231
														Ease.OutCubic -- 1231
													)) -- 1231
												end -- 1231
												if count then -- 1231
													count:perform(Move( -- 1232
														duration, -- 1232
														count.position, -- 1232
														Vec2(count.x, infoTop + 28 + offset), -- 1232
														Ease.OutCubic -- 1232
													)) -- 1232
												end -- 1232
											end -- 1232
										end -- 1211
									} -- 1211
								) -- 1211
							) -- 1211
							local ____React_createElement_89 = React.createElement -- 1211
							local ____temp_88 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 1211
							local ____temp_85 -- 1237
							if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1237
								____temp_85 = React.createElement( -- 1237
									"node", -- 1237
									nil, -- 1237
									React.createElement( -- 1237
										"draw-node", -- 1237
										{x = 13, y = 22}, -- 1237
										React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1237
									), -- 1237
									React.createElement("label", { -- 1237
										x = 13, -- 1237
										y = 22, -- 1237
										fontName = fontName, -- 1237
										fontSize = 13, -- 1237
										text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1237
										color3 = 16777215 -- 1237
									}), -- 1237
									React.createElement( -- 1237
										"label", -- 1237
										{ -- 1237
											x = 36, -- 1237
											y = 22, -- 1237
											anchorX = 0, -- 1237
											fontName = fontName, -- 1237
											fontSize = 14, -- 1237
											text = conciseDescription( -- 1237
												entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1245
												math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1245
											), -- 1245
											color3 = goTheme.text, -- 1245
											alignment = "Left" -- 1245
										} -- 1245
									) -- 1245
								) -- 1245
							else -- 1245
								____temp_85 = nil -- 1248
							end -- 1248
							local ____temp_86 -- 1249
							if activePage and canManage then -- 1249
								____temp_86 = React.createElement(MobileButton, { -- 1249
									tag = "mobile-feed-manage", -- 1249
									x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1249
									y = 0, -- 1249
									width = actionWidth, -- 1249
									height = actionHeight, -- 1249
									fontSize = actionFontSize, -- 1249
									text = zh and "管理" or "Manage", -- 1249
									disabled = preparing or transitioning ~= false, -- 1249
									onTapped = openManagement -- 1249
								}) -- 1249
							else -- 1249
								____temp_86 = nil -- 1253
							end -- 1253
							local ____temp_87 -- 1254
							if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1254
								____temp_87 = React.createElement( -- 1254
									MobileButton, -- 1255
									{ -- 1255
										tag = activePage and "mobile-feed-remix" or nil, -- 1255
										x = infoWidth - 2 * actionWidth - actionGap, -- 1255
										y = 0, -- 1255
										width = actionWidth, -- 1255
										height = actionHeight, -- 1255
										fontSize = actionFontSize, -- 1255
										text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1255
										disabled = not activePage or preparing or transitioning ~= false, -- 1255
										onTapped = function() return commit("remix") end -- 1255
									} -- 1255
								) -- 1255
							else -- 1255
								____temp_87 = nil -- 1266
							end -- 1266
							__TS__SparseArrayPush( -- 1266
								____array_90, -- 1266
								____React_createElement_89( -- 1266
									"node", -- 1266
									____temp_88, -- 1266
									____temp_85, -- 1266
									____temp_86, -- 1266
									____temp_87, -- 1266
									React.createElement( -- 1266
										MobileButton, -- 1267
										{ -- 1267
											tag = activePage and "mobile-feed-play" or nil, -- 1267
											x = infoWidth - actionWidth, -- 1267
											y = 0, -- 1267
											width = actionWidth, -- 1267
											height = actionHeight, -- 1267
											fontSize = actionFontSize, -- 1267
											text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1267
											primary = true, -- 1267
											disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1267
											onTapped = function() return commit("play") end -- 1267
										} -- 1267
									) -- 1267
								) -- 1267
							) -- 1267
							return ____React_createElement_93( -- 1151
								"node", -- 1151
								nil, -- 1151
								____React_createElement_result_92, -- 1151
								____temp_84, -- 1151
								____React_createElement_91(__TS__SparseArraySpread(____array_90)) -- 1151
							) -- 1151
						end -- 1141
					) -- 1141
					local ____temp_94 -- 1286
					if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1286
						____temp_94 = React.createElement("label", { -- 1286
							x = infoX, -- 1286
							y = gestureHintY, -- 1286
							anchorX = 0, -- 1286
							fontName = fontName, -- 1286
							fontSize = 11, -- 1286
							text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and (showFilter and "Y 筛选 · L2/R2 翻卡" or "方向键选择 · L2/R2 翻卡") or (showFilter and "Y: Filter · L2/R2: Browse" or "D-pad: Select · L2/R2: Browse"))), -- 1286
							textWidth = infoWidth, -- 1286
							alignment = "Left", -- 1286
							color3 = goTheme.muted -- 1286
						}) -- 1286
					else -- 1286
						____temp_94 = nil -- 1305
					end -- 1305
					____temp_100 = ____React_createElement_99( -- 1132
						"clip-node", -- 1132
						____temp_98, -- 1132
						____React_createElement_97("node", ____temp_95, ____TS__ArrayMap_result_96, ____temp_94) -- 1132
					) -- 1132
				else -- 1132
					____temp_100 = React.createElement( -- 1308
						"node", -- 1308
						nil, -- 1308
						React.createElement("label", { -- 1308
							x = left + usableWidth / 2, -- 1308
							y = bottom + usableHeight / 2 + 20, -- 1308
							fontName = fontName, -- 1308
							fontSize = 22, -- 1308
							text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1308
							color3 = goTheme.text -- 1308
						}), -- 1308
						React.createElement("label", { -- 1308
							x = left + usableWidth / 2, -- 1308
							y = bottom + usableHeight / 2 - 28, -- 1308
							fontName = fontName, -- 1308
							fontSize = 14, -- 1308
							text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1308
							textWidth = usableWidth - 48, -- 1308
							color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1308
						}) -- 1308
					) -- 1308
				end -- 1308
				____createOpen_101 = ____temp_100 -- 1132
			end -- 1132
			local ____temp_102 -- 1329
			if not createOpen and item == nil and tab == "local" then -- 1329
				____temp_102 = React.createElement( -- 1329
					"node", -- 1329
					nil, -- 1329
					React.createElement(MobileButton, { -- 1329
						tag = "mobile-empty-new", -- 1329
						x = left + 20, -- 1329
						y = bottom + 24, -- 1329
						width = (usableWidth - 52) / 2, -- 1329
						text = zh and "新建作品" or "New game", -- 1329
						onTapped = openCreate -- 1329
					}), -- 1329
					React.createElement( -- 1329
						MobileButton, -- 1339
						{ -- 1339
							tag = "mobile-empty-import", -- 1339
							x = left + 32 + (usableWidth - 52) / 2, -- 1339
							y = bottom + 24, -- 1339
							width = (usableWidth - 52) / 2, -- 1339
							text = zh and "导入作品包" or "Import package", -- 1339
							fontSize = 15, -- 1339
							primary = true, -- 1339
							onTapped = function() return openPackage("add", nil, true) end -- 1339
						} -- 1339
					) -- 1339
				) -- 1339
			else -- 1339
				____temp_102 = nil -- 1350
			end -- 1350
			local ____temp_103 -- 1351
			if item == nil and tab == "discover" and syncDiscover then -- 1351
				____temp_103 = React.createElement( -- 1351
					MobileButton, -- 1352
					{ -- 1352
						tag = "mobile-feed-empty-index", -- 1352
						x = left + (usableWidth - 160) / 2, -- 1352
						y = bottom + 24, -- 1352
						width = 160, -- 1352
						text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1352
						onTapped = function() -- 1352
							if discoverError ~= "" then -- 1352
								refreshDiscover(true) -- 1358
							else -- 1358
								openProjectIndex() -- 1358
							end -- 1358
						end -- 1358
					} -- 1358
				) -- 1358
			else -- 1358
				____temp_103 = nil -- 1360
			end -- 1360
			local ____React_createElement_108 = React.createElement -- 1360
			local ____array_107 = __TS__SparseArrayNew( -- 1360
				"node", -- 1360
				{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1360
				React.createElement(RoundedSurface, { -- 1360
					x = 0, -- 1360
					y = bottom + usableHeight - headerHeight, -- 1360
					width = width, -- 1360
					height = height - bottom - usableHeight + headerHeight, -- 1360
					radius = 0, -- 1360
					fillColor = goTheme.backgroundTop -- 1360
				}), -- 1360
				React.createElement( -- 1360
					"node", -- 1360
					{ -- 1360
						tag = "mobile-feed-scene-toggle", -- 1360
						x = left + 20, -- 1360
						y = bottom + usableHeight - 58, -- 1360
						width = showFilter and (zh and 108 or 140) or 140, -- 1360
						height = 40, -- 1360
						anchorX = 0, -- 1360
						anchorY = 0, -- 1360
						touchEnabled = not preparing and not transitioning, -- 1360
						swallowTouches = true, -- 1360
						onMount = pressFeedback, -- 1360
						onTapped = function() -- 1360
							____local = getLocalEntries() -- 1382
							setTab(tab == "local" and "discover" or "local") -- 1383
						end -- 1381
					}, -- 1381
					React.createElement( -- 1381
						"node", -- 1381
						{ref = swapRef, x = 8, y = 20}, -- 1381
						React.createElement(GoIcon, { -- 1381
							name = "swap", -- 1381
							x = -8, -- 1381
							y = -8, -- 1381
							size = 16, -- 1381
							color = goTheme.brand -- 1381
						}) -- 1381
					), -- 1381
					React.createElement("label", { -- 1381
						x = 27, -- 1381
						y = 20, -- 1381
						anchorX = 0, -- 1381
						fontName = goTheme.headingFont, -- 1381
						fontSize = 17, -- 1381
						text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1381
						color3 = goTheme.text, -- 1381
						alignment = "Left" -- 1381
					}), -- 1381
					React.createElement("label", { -- 1381
						x = zh and 76 or 104, -- 1381
						y = 20, -- 1381
						anchorX = 0, -- 1381
						fontName = fontName, -- 1381
						fontSize = 11, -- 1381
						text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1381
						color3 = goTheme.muted, -- 1381
						alignment = "Left" -- 1381
					}) -- 1381
				) -- 1381
			) -- 1381
			local ____showFilter_104 -- 1410
			if showFilter then -- 1410
				____showFilter_104 = React.createElement( -- 1410
					"custom-node", -- 1410
					{ -- 1410
						tag = "mobile-feed-filter", -- 1410
						x = left + usableWidth - 64 - (options.createProject and (compactCreate and 48 or 86) or 0) - (compactFilter and 48 or 100), -- 1410
						y = bottom + usableHeight - 59, -- 1410
						width = compactFilter and 48 or 100, -- 1410
						height = 42, -- 1410
						onCreate = function() return createFilterButton( -- 1410
							"mobile-feed-filter", -- 1414
							filterTags, -- 1414
							zh, -- 1414
							compactFilter, -- 1414
							function() return openProjectIndex(true) end -- 1414
						) end -- 1414
					} -- 1414
				) -- 1414
			else -- 1414
				____showFilter_104 = nil -- 1415
			end -- 1415
			__TS__SparseArrayPush(____array_107, ____showFilter_104) -- 1415
			local ____temp_106 -- 1416
			if options.createProject and compactCreate then -- 1416
				____temp_106 = React.createElement(MobileButton, { -- 1416
					tag = "mobile-feed-create", -- 1416
					x = left + usableWidth - 102, -- 1416
					y = bottom + usableHeight - 54, -- 1416
					width = 38, -- 1416
					height = 32, -- 1416
					icon = "plus", -- 1416
					text = "", -- 1416
					onTapped = openCreate -- 1416
				}) -- 1416
			else -- 1416
				local ____options_createProject_105 -- 1419
				if options.createProject then -- 1419
					____options_createProject_105 = React.createElement(MobileNewButton, { -- 1419
						tag = "mobile-feed-create", -- 1419
						x = left + usableWidth - 140, -- 1419
						y = bottom + usableHeight - 54, -- 1419
						text = zh and "制造" or "Create", -- 1419
						onTapped = openCreate -- 1419
					}) -- 1419
				else -- 1419
					____options_createProject_105 = nil -- 1427
				end -- 1427
				____temp_106 = ____options_createProject_105 -- 1419
			end -- 1419
			__TS__SparseArrayPush( -- 1419
				____array_107, -- 1419
				____temp_106, -- 1419
				React.createElement( -- 1419
					"node", -- 1419
					{ -- 1419
						onMount = pressFeedback, -- 1419
						tag = "mobile-feed-settings", -- 1419
						x = left + usableWidth - 52, -- 1419
						y = bottom + usableHeight - 56, -- 1419
						width = 36, -- 1419
						height = 36, -- 1419
						anchorX = 0, -- 1419
						anchorY = 0, -- 1419
						touchEnabled = not preparing and not transitioning, -- 1419
						swallowTouches = true, -- 1419
						onTapped = function() -- 1419
							cancelGuide() -- 1440
							if settingsOpen then -- 1440
								closeSettings() -- 1441
							else -- 1441
								openSettings() -- 1442
							end -- 1442
						end -- 1439
					}, -- 1439
					React.createElement( -- 1439
						"node", -- 1439
						{ref = gearRef, x = 18, y = 18}, -- 1439
						React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1439
					) -- 1439
				) -- 1439
			) -- 1439
			____handheld_112 = ____React_createElement_111( -- 1439
				____React_Fragment_109, -- 1439
				nil, -- 1439
				____React_createElement_result_110, -- 1439
				____createOpen_101, -- 1439
				____temp_102, -- 1439
				____temp_103, -- 1439
				____React_createElement_108(__TS__SparseArraySpread(____array_107)) -- 1439
			) -- 1439
		end -- 1439
		local ____layoutOpen_113 -- 1455
		if layoutOpen then -- 1455
			____layoutOpen_113 = React.createElement( -- 1455
				"node", -- 1455
				{x = left, y = bottom, order = 3000}, -- 1455
				React.createElement(LayoutDialog, { -- 1455
					width = usableWidth, -- 1455
					height = usableHeight, -- 1455
					zh = zh, -- 1455
					handheld = handheld, -- 1455
					onChoose = chooseLayout, -- 1455
					onCancel = cancelLayout -- 1455
				}) -- 1455
			) -- 1455
		else -- 1455
			____layoutOpen_113 = nil -- 1458
		end -- 1458
		local ____temp_115 -- 1459
		if managementOpen and not deleteConfirmation and canManage and item then -- 1459
			____temp_115 = (function() -- 1459
				local menuWidth = math.min(208, infoWidth) -- 1460
				local ____array_114 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1460
					tag = "mobile-feed-share", -- 1462
					text = zh and "分享作品" or "Share game", -- 1462
					action = function() -- 1462
						closeManagement() -- 1462
						openPackage("share") -- 1462
					end -- 1462
				}}) or ({}))) -- 1462
				__TS__SparseArrayPush( -- 1462
					____array_114, -- 1462
					table.unpack(canSync and ({{ -- 1463
						tag = "mobile-feed-sync", -- 1463
						text = zh and "同步上游" or "Sync upstream", -- 1463
						action = function() -- 1463
							managementOpen = false -- 1463
							synchronize(item, false) -- 1463
						end -- 1463
					}}) or ({})) -- 1463
				) -- 1463
				local actions = {__TS__SparseArraySpread(____array_114)} -- 1461
				if canDelete then -- 1461
					actions[#actions + 1] = { -- 1465
						tag = "mobile-feed-delete", -- 1465
						text = zh and "删除作品" or "Delete game", -- 1465
						action = function() -- 1466
							deleteConfirmation = item -- 1466
							render() -- 1466
						end -- 1466
					} -- 1466
				end -- 1466
				local menuPadding = 12 -- 1467
				local actionGap = 8 -- 1468
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1469
				return React.createElement( -- 1470
					"node", -- 1470
					{ -- 1470
						tag = "mobile-feed-management-menu", -- 1470
						order = 1500, -- 1470
						renderOrder = 1500, -- 1470
						renderGroup = true, -- 1470
						width = width, -- 1470
						height = height, -- 1470
						anchorX = 0, -- 1470
						anchorY = 0, -- 1470
						touchEnabled = true, -- 1470
						swallowTouches = true, -- 1470
						onTapped = closeManagement -- 1470
					}, -- 1470
					React.createElement( -- 1470
						"draw-node", -- 1470
						{x = width / 2, y = height / 2}, -- 1470
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1470
					), -- 1470
					React.createElement( -- 1470
						"node", -- 1470
						{ -- 1470
							x = infoX + infoWidth - menuWidth, -- 1470
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1470
							width = menuWidth, -- 1470
							height = menuHeight, -- 1470
							anchorX = 0, -- 1470
							anchorY = 0, -- 1470
							touchEnabled = true, -- 1470
							swallowTouches = true -- 1470
						}, -- 1470
						React.createElement( -- 1470
							"draw-node", -- 1470
							{renderOrder = 1}, -- 1470
							React.createElement( -- 1470
								"polygon-shape", -- 1470
								{ -- 1470
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1470
									fillColor = colors.panelRaised, -- 1470
									borderWidth = goTheme.borderWidth / 2, -- 1470
									borderColor = colors.border -- 1470
								} -- 1470
							) -- 1470
						), -- 1470
						__TS__ArrayMap( -- 1476
							actions, -- 1476
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1476
								key = action.tag, -- 1476
								tag = action.tag, -- 1476
								x = menuPadding, -- 1476
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1476
								width = menuWidth - menuPadding * 2, -- 1476
								text = action.text, -- 1476
								fontSize = 15, -- 1476
								danger = action.tag == "mobile-feed-delete", -- 1476
								onTapped = action.action -- 1476
							}) end -- 1476
						) -- 1476
					) -- 1476
				) -- 1476
			end)() -- 1459
		else -- 1459
			____temp_115 = nil -- 1481
		end -- 1481
		local ____temp_116 -- 1482
		if deleteConfirmation and managementOpen then -- 1482
			____temp_116 = (function() -- 1482
				local panelWidth = math.min(400, usableWidth - 24) -- 1483
				local panelHeight = 166 -- 1484
				local buttonWidth = (panelWidth - 52) / 2 -- 1485
				return React.createElement( -- 1486
					"node", -- 1486
					{ -- 1486
						tag = "mobile-feed-delete-confirmation", -- 1486
						order = 2000, -- 1486
						renderOrder = 2000, -- 1486
						renderGroup = true, -- 1486
						width = width, -- 1486
						height = height, -- 1486
						anchorX = 0, -- 1486
						anchorY = 0, -- 1486
						touchEnabled = true, -- 1486
						swallowTouches = true, -- 1486
						onTapped = function() -- 1486
						end -- 1487
					}, -- 1487
					React.createElement( -- 1487
						"draw-node", -- 1487
						nil, -- 1487
						React.createElement("rect-shape", { -- 1487
							centerX = width / 2, -- 1487
							centerY = height / 2, -- 1487
							width = width, -- 1487
							height = height, -- 1487
							fillColor = 3490318859 -- 1487
						}) -- 1487
					), -- 1487
					React.createElement( -- 1487
						"node", -- 1487
						{x = left + (usableWidth - panelWidth) / 2, y = bottom + (usableHeight - panelHeight) / 2, anchorX = 0, anchorY = 0}, -- 1487
						React.createElement(RoundedSurface, { -- 1487
							width = panelWidth, -- 1487
							height = panelHeight, -- 1487
							radius = 16, -- 1487
							fillColor = goTheme.panel, -- 1487
							renderOrder = 1 -- 1487
						}), -- 1487
						React.createElement("label", { -- 1487
							x = 20, -- 1487
							y = 128, -- 1487
							anchorX = 0, -- 1487
							fontName = fontName, -- 1487
							fontSize = 19, -- 1487
							color3 = goTheme.text, -- 1487
							text = zh and "删除本地作品？" or "Delete local game?", -- 1487
							renderOrder = 2 -- 1487
						}), -- 1487
						React.createElement( -- 1487
							"label", -- 1487
							{ -- 1487
								x = 20, -- 1487
								y = 94, -- 1487
								anchorX = 0, -- 1487
								fontName = fontName, -- 1487
								fontSize = 14, -- 1487
								textWidth = panelWidth - 40, -- 1487
								color3 = deleteFailed and goTheme.danger or goTheme.muted, -- 1487
								text = deleteFailed and (zh and "删除失败，请重试。" or "Could not delete the game. Try again.") or conciseDescription(deleteConfirmation.title, 48), -- 1487
								renderOrder = 2 -- 1487
							} -- 1487
						), -- 1487
						React.createElement(OverlayActionButton, { -- 1487
							tag = "mobile-feed-delete-cancel", -- 1487
							x = 20, -- 1487
							width = buttonWidth, -- 1487
							text = zh and "取消" or "Cancel", -- 1487
							onTapped = cancelDelete -- 1487
						}), -- 1487
						React.createElement(OverlayActionButton, { -- 1487
							tag = "mobile-feed-delete-accept", -- 1487
							x = 32 + buttonWidth, -- 1487
							width = buttonWidth, -- 1487
							text = zh and "删除" or "Delete", -- 1487
							danger = true, -- 1487
							onTapped = confirmDelete -- 1487
						}) -- 1487
					) -- 1487
				) -- 1487
			end)() -- 1482
		else -- 1482
			____temp_116 = nil -- 1502
		end -- 1502
		local ____syncConfirmation_117 -- 1503
		if syncConfirmation then -- 1503
			____syncConfirmation_117 = React.createElement( -- 1503
				"node", -- 1503
				{ -- 1503
					tag = "mobile-feed-sync-confirmation", -- 1503
					order = 2000, -- 1503
					renderOrder = 2000, -- 1503
					renderGroup = true, -- 1503
					width = width, -- 1503
					height = height, -- 1503
					anchorX = 0, -- 1503
					anchorY = 0, -- 1503
					touchEnabled = true, -- 1503
					swallowTouches = true, -- 1503
					onTapped = function() -- 1503
					end -- 1504
				}, -- 1504
				React.createElement( -- 1504
					"draw-node", -- 1504
					nil, -- 1504
					React.createElement("rect-shape", { -- 1504
						centerX = width / 2, -- 1504
						centerY = height / 2, -- 1504
						width = width, -- 1504
						height = height, -- 1504
						fillColor = 3490318859 -- 1504
					}) -- 1504
				), -- 1504
				React.createElement( -- 1504
					"node", -- 1504
					{ -- 1504
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1504
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1504
						width = math.min(440, usableWidth - 24), -- 1504
						height = math.min(310, usableHeight - 24), -- 1504
						anchorX = 0, -- 1504
						anchorY = 0 -- 1504
					}, -- 1504
					React.createElement( -- 1504
						"draw-node", -- 1504
						{renderOrder = 1}, -- 1504
						React.createElement( -- 1504
							"polygon-shape", -- 1504
							{ -- 1504
								verts = roundedRectVerts( -- 1504
									math.min(440, usableWidth - 24), -- 1508
									math.min(310, usableHeight - 24), -- 1508
									24 -- 1508
								), -- 1508
								fillColor = goTheme.panel, -- 1508
								borderWidth = goTheme.borderWidth / 2, -- 1508
								borderColor = goTheme.border -- 1508
							} -- 1508
						) -- 1508
					), -- 1508
					React.createElement( -- 1508
						"label", -- 1508
						{ -- 1508
							x = 20, -- 1508
							y = math.min(310, usableHeight - 24) - 32, -- 1508
							anchorX = 0, -- 1508
							fontName = fontName, -- 1508
							fontSize = 20, -- 1508
							color3 = goTheme.text, -- 1508
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1508
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1508
							alignment = "Left", -- 1508
							renderOrder = 2 -- 1508
						} -- 1508
					), -- 1508
					React.createElement( -- 1508
						"label", -- 1508
						{ -- 1508
							x = 20, -- 1508
							y = math.min(310, usableHeight - 24) - 82, -- 1508
							anchorX = 0, -- 1508
							fontName = fontName, -- 1508
							fontSize = 13, -- 1508
							color3 = goTheme.muted, -- 1508
							text = conciseDescription(syncFailure, 90), -- 1508
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1508
							alignment = "Left", -- 1508
							renderOrder = 2 -- 1508
						} -- 1508
					), -- 1508
					React.createElement( -- 1508
						"label", -- 1508
						{ -- 1508
							x = 20, -- 1508
							y = math.min(310, usableHeight - 24) - 158, -- 1508
							anchorX = 0, -- 1508
							fontName = fontName, -- 1508
							fontSize = 14, -- 1508
							color3 = goTheme.danger, -- 1508
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1508
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1508
							alignment = "Left", -- 1508
							renderOrder = 2 -- 1508
						} -- 1508
					), -- 1508
					React.createElement( -- 1508
						OverlayActionButton, -- 1517
						{ -- 1517
							tag = "mobile-feed-sync-cancel", -- 1517
							x = 20, -- 1517
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1517
							text = zh and "保留本地" or "Keep local", -- 1517
							onTapped = dismissSyncConfirmation -- 1517
						} -- 1517
					), -- 1517
					React.createElement( -- 1517
						OverlayActionButton, -- 1519
						{ -- 1519
							tag = "mobile-feed-sync-force", -- 1519
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1519
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1519
							text = zh and "强制同步" or "Force sync", -- 1519
							danger = true, -- 1519
							onTapped = function() -- 1519
								if syncConfirmation then -- 1519
									synchronize(syncConfirmation, true) -- 1520
								end -- 1520
							end -- 1520
						} -- 1520
					) -- 1520
				) -- 1520
			) -- 1520
		else -- 1520
			____syncConfirmation_117 = nil -- 1522
		end -- 1522
		local ____preparing_125 -- 1523
		if preparing then -- 1523
			local ____React_createElement_124 = React.createElement -- 1523
			local ____array_123 = __TS__SparseArrayNew( -- 1523
				"node", -- 1523
				{ -- 1523
					tag = "mobile-feed-download", -- 1523
					order = 2000, -- 1523
					width = width, -- 1523
					height = height, -- 1523
					anchorX = 0, -- 1523
					anchorY = 0, -- 1523
					touchEnabled = true, -- 1523
					swallowTouches = true -- 1523
				}, -- 1523
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1523
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1523
				React.createElement("label", { -- 1523
					x = width / 2, -- 1523
					y = height / 2 + 12, -- 1523
					fontName = fontName, -- 1523
					fontSize = 16, -- 1523
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (prepareProgress >= 1 and (zh and "下载完成，正在打开…" or "Downloaded. Opening…") or (zh and "正在下载" or "Downloading")), -- 1523
					color3 = goTheme.text -- 1523
				}) -- 1523
			) -- 1523
			local ____React_createElement_121 = React.createElement -- 1523
			local ____temp_119 = {tag = "mobile-feed-download-track"} -- 1523
			local ____React_createElement_result_120 = React.createElement(RoundedSurface, { -- 1523
				x = width / 2 - 100, -- 1523
				y = height / 2 - 24, -- 1523
				width = 200, -- 1523
				height = 5, -- 1523
				radius = 2.5, -- 1523
				fillColor = goTheme.border -- 1523
			}) -- 1523
			local ____temp_118 -- 1545
			if prepareProgress > 0 then -- 1545
				____temp_118 = React.createElement(RoundedSurface, { -- 1545
					x = width / 2 - 100, -- 1545
					y = height / 2 - 24, -- 1545
					width = 200 * prepareProgress, -- 1545
					height = 5, -- 1545
					radius = 2.5, -- 1545
					fillColor = goTheme.brand -- 1545
				}) -- 1545
			else -- 1545
				____temp_118 = nil -- 1554
			end -- 1554
			__TS__SparseArrayPush( -- 1554
				____array_123, -- 1554
				____React_createElement_121("node", ____temp_119, ____React_createElement_result_120, ____temp_118), -- 1554
				React.createElement( -- 1554
					"label", -- 1554
					{ -- 1554
						tag = "mobile-feed-download-percent", -- 1554
						x = width / 2, -- 1554
						y = height / 2 - 55, -- 1554
						fontName = fontName, -- 1554
						fontSize = 12, -- 1554
						text = fitDownloadProgress( -- 1554
							(((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1554
							usableWidth - 64 -- 1562
						), -- 1562
						textWidth = -1, -- 1562
						color3 = goTheme.muted -- 1562
					} -- 1562
				) -- 1562
			) -- 1562
			local ____temp_122 -- 1566
			if prepareProgress < 1 then -- 1566
				____temp_122 = React.createElement(MobileButton, { -- 1566
					tag = "mobile-feed-download-cancel", -- 1566
					x = width / 2 - 52, -- 1566
					y = height / 2 - 116, -- 1566
					width = 104, -- 1566
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1566
					danger = true, -- 1566
					disabled = prepareCanceled, -- 1566
					onTapped = cancelPrepare -- 1566
				}) -- 1566
			else -- 1566
				____temp_122 = nil -- 1568
			end -- 1568
			__TS__SparseArrayPush(____array_123, ____temp_122) -- 1568
			____preparing_125 = ____React_createElement_124(__TS__SparseArraySpread(____array_123)) -- 1523
		else -- 1523
			____preparing_125 = nil -- 1570
		end -- 1570
		local ____createOpen_133 -- 1571
		if createOpen then -- 1571
			____createOpen_133 = (function() -- 1572
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1573
				local sheetWidth = usableWidth -- 1574
				local contentWidth = sheetWidth - 40 -- 1575
				local actionGap = 12 -- 1576
				local actionsWidth = shortLandscape and math.min( -- 1577
					300, -- 1577
					math.floor(contentWidth * 0.42) -- 1577
				) or contentWidth -- 1577
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1578
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1579
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1580
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1581
				local ____React_createElement_132 = React.createElement -- 1581
				local ____array_131 = __TS__SparseArrayNew( -- 1581
					"node", -- 1581
					{ -- 1581
						tag = "mobile-project-create-sheet", -- 1581
						order = 10000, -- 1581
						width = width, -- 1581
						height = height, -- 1581
						anchorX = 0, -- 1581
						anchorY = 0, -- 1581
						touchEnabled = true, -- 1581
						swallowTouches = true -- 1581
					}, -- 1581
					React.createElement( -- 1581
						"node", -- 1581
						{ -- 1581
							tag = "mobile-project-create-focus-observer", -- 1581
							order = 1000, -- 1581
							width = width, -- 1581
							height = height, -- 1581
							anchorX = 0, -- 1581
							anchorY = 0, -- 1581
							touchEnabled = true, -- 1581
							swallowTouches = false, -- 1581
							swallowMouseWheel = false, -- 1581
							onTapFilter = function(touch) -- 1581
								touch.enabled = false -- 1604
								if not canEditCreate() then -- 1604
									return -- 1605
								end -- 1605
								local input = createInputRef.current -- 1606
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1607
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1608
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1609
								if not inside then -- 1609
									blurCreateInput() -- 1610
								end -- 1610
							end -- 1603
						} -- 1603
					), -- 1603
					React.createElement( -- 1603
						"draw-node", -- 1603
						{ -- 1603
							tag = "mobile-project-create-backdrop", -- 1603
							order = 0, -- 1603
							renderOrder = 0, -- 1603
							x = width / 2, -- 1603
							y = height / 2 -- 1603
						}, -- 1603
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1603
					) -- 1603
				) -- 1603
				local ____React_createElement_130 = React.createElement -- 1603
				local ____array_129 = __TS__SparseArrayNew( -- 1603
					"node", -- 1603
					{ -- 1603
						ref = createPanelRef, -- 1603
						order = 10, -- 1603
						renderOrder = 10, -- 1603
						x = left, -- 1603
						y = bottom, -- 1603
						width = sheetWidth, -- 1603
						height = sheetHeight, -- 1603
						anchorX = 0, -- 1603
						anchorY = 0, -- 1603
						touchEnabled = true, -- 1603
						swallowTouches = true -- 1603
					}, -- 1603
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1603
					React.createElement("label", { -- 1603
						x = 20, -- 1603
						y = sheetHeight - 24, -- 1603
						anchorX = 0, -- 1603
						anchorY = 1, -- 1603
						fontName = fontName, -- 1603
						fontSize = 22, -- 1603
						text = zh and "新建项目" or "New project", -- 1603
						color3 = goTheme.text, -- 1603
						alignment = "Left" -- 1603
					}), -- 1603
					__TS__ArrayMap( -- 1647
						{"typescript", "lua"}, -- 1647
						function(____, language, i) return React.createElement( -- 1647
							MobileChoiceButton, -- 1648
							{ -- 1648
								tag = "mobile-project-create-language-" .. language, -- 1648
								x = 20 + i * 144, -- 1648
								y = sheetHeight - 98, -- 1648
								width = language == "lua" and 84 or 132, -- 1648
								text = language == "lua" and "Lua" or "TypeScript", -- 1648
								selected = createLanguage == language, -- 1648
								renderOrder = 10, -- 1648
								onTapped = function() -- 1648
									if not canEditCreate() then -- 1648
										return -- 1657
									end -- 1657
									blurCreateInput() -- 1658
									createLanguage = language -- 1659
									render() -- 1660
								end -- 1656
							} -- 1656
						) end -- 1656
					), -- 1656
					React.createElement("label", { -- 1656
						x = 20, -- 1656
						y = sheetHeight - 110, -- 1656
						anchorX = 0, -- 1656
						anchorY = 1, -- 1656
						fontName = fontName, -- 1656
						fontSize = 14, -- 1656
						text = zh and "项目名称" or "Project name", -- 1656
						color3 = goTheme.muted, -- 1656
						alignment = "Left" -- 1656
					}) -- 1656
				) -- 1656
				local ____keptInput_128 -- 1675
				if keptInput then -- 1675
					____keptInput_128 = nil -- 1675
				else -- 1675
					____keptInput_128 = React.createElement("node", { -- 1675
						tag = "mobile-project-create-input", -- 1675
						ref = createInputRef, -- 1675
						renderOrder = 10, -- 1675
						x = 20, -- 1675
						y = sheetHeight - createInputTop - createInputHeight, -- 1675
						width = inputWidth, -- 1675
						height = createInputHeight, -- 1675
						anchorX = 0, -- 1675
						anchorY = 0, -- 1675
						onMount = createInput.mount -- 1675
					}) -- 1675
				end -- 1675
				__TS__SparseArrayPush( -- 1675
					____array_129, -- 1675
					____keptInput_128, -- 1675
					React.createElement("label", { -- 1675
						tag = "mobile-project-create-error", -- 1675
						x = 20, -- 1675
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1675
						anchorX = 0, -- 1675
						anchorY = 1, -- 1675
						fontName = fontName, -- 1675
						fontSize = 12, -- 1675
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1675
						textWidth = inputWidth, -- 1675
						alignment = "Left", -- 1675
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1675
					}), -- 1675
					React.createElement(MobileButton, { -- 1675
						tag = "mobile-project-create-cancel", -- 1675
						x = actionX, -- 1675
						y = actionY, -- 1675
						width = cancelWidth, -- 1675
						text = zh and "取消" or "Cancel", -- 1675
						renderOrder = 10, -- 1675
						onTapped = closeCreate -- 1675
					}), -- 1675
					React.createElement( -- 1675
						MobileButton, -- 1717
						{ -- 1717
							tag = "mobile-project-create-submit", -- 1717
							x = actionX + cancelWidth + actionGap, -- 1717
							y = actionY, -- 1717
							width = actionsWidth - cancelWidth - actionGap, -- 1717
							text = zh and "开始制造" or "Start creating", -- 1717
							primary = true, -- 1717
							renderOrder = 10, -- 1717
							onTapped = function() -- 1717
								if not dismissedCreateComposition then -- 1717
									submitCreate() -- 1726
								end -- 1726
								dismissedCreateComposition = false -- 1727
							end -- 1725
						} -- 1725
					) -- 1725
				) -- 1725
				__TS__SparseArrayPush( -- 1725
					____array_131, -- 1725
					____React_createElement_130(__TS__SparseArraySpread(____array_129)) -- 1725
				) -- 1725
				return ____React_createElement_132(__TS__SparseArraySpread(____array_131)) -- 1582
			end)() -- 1572
		else -- 1572
			____createOpen_133 = nil -- 1734
		end -- 1734
		__TS__SparseArrayPush( -- 1734
			____array_139, -- 1734
			____React_createElement_135( -- 1734
				"node", -- 1734
				____temp_134, -- 1734
				____handheld_112, -- 1734
				____layoutOpen_113, -- 1734
				____temp_115, -- 1734
				____temp_116, -- 1734
				____syncConfirmation_117, -- 1734
				____preparing_125, -- 1734
				____createOpen_133 -- 1734
			) -- 1734
		) -- 1734
		local ____projectIndexOpen_138 -- 1736
		if projectIndexOpen then -- 1736
			____projectIndexOpen_138 = React.createElement( -- 1736
				ProjectIndex, -- 1737
				{ -- 1737
					entries = entries(), -- 1737
					indexFocus = indexFocus, -- 1737
					sortCache = indexSortCaches[tab], -- 1737
					tags = tab == "discover" and filters or nil, -- 1737
					selected = filterTags, -- 1737
					draft = draft, -- 1737
					dialogOnly = quickFilter, -- 1737
					page = tagPage, -- 1737
					focus = tagFocus, -- 1737
					gamepad = tagGamepad, -- 1737
					onFilterFocus = function(____, tag) -- 1737
						tagFocus = tag -- 1748
						tagGamepad = true -- 1748
					end, -- 1748
					matches = draft and #matching(draft) or 0, -- 1748
					onEdit = function(____, tags, page, focus, gamepad) -- 1748
						tagGamepad = gamepad == true -- 1751
						if tags == nil then -- 1751
							dismissFilters() -- 1752
						else -- 1752
							draft = tags -- 1753
						end -- 1753
						tagPage = page -- 1754
						tagFocus = focus -- 1755
						render() -- 1756
					end, -- 1750
					onApply = function(____, tags) -- 1750
						if #tags == 0 then -- 1750
							return -- 1759
						end -- 1759
						local previous = current() -- 1760
						returnEntry = nil -- 1761
						filterTags = tags -- 1762
						dismissFilters() -- 1763
						discover = matching(tags) -- 1764
						index = math.max( -- 1765
							0, -- 1765
							__TS__ArrayFindIndex( -- 1765
								discover, -- 1765
								function(____, item) return item.id == (previous and previous.id) end -- 1765
							) -- 1765
						) -- 1765
						render() -- 1766
					end, -- 1758
					kind = tab, -- 1758
					current = current(), -- 1758
					x = left, -- 1758
					y = bottom, -- 1758
					width = usableWidth, -- 1758
					height = usableHeight, -- 1758
					zh = zh, -- 1758
					discoverEmptyTitle = discoverEmptyTitle, -- 1758
					refreshing = catalogSyncing, -- 1758
					refreshStatus = catalogStatus, -- 1758
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1758
					onStatusReady = function(____, update) -- 1758
						catalogStatusView = update -- 1780
					end, -- 1779
					onClose = function() -- 1779
						projectIndexOpen = false -- 1783
						render() -- 1784
					end, -- 1782
					onSelect = function(____, entry) -- 1782
						returnEntry = nil -- 1787
						projectIndexOpen = false -- 1788
						local location = resolveFeedLocation(____local, discover, entry) -- 1789
						tab = location.tab -- 1790
						index = location.index -- 1791
						render() -- 1792
					end -- 1786
				} -- 1786
			) -- 1786
		else -- 1786
			____projectIndexOpen_138 = nil -- 1795
		end -- 1795
		__TS__SparseArrayPush(____array_139, ____projectIndexOpen_138) -- 1795
		local scene = ____toNode_141(____React_createElement_140(__TS__SparseArraySpread(____array_139))) -- 939
		if scene ~= nil then -- 939
			host:addChild(scene) -- 1798
		end -- 1798
		mountSettings = function() -- 1799
			local header = headerRef.current -- 1800
			if not header then -- 1800
				return -- 1801
			end -- 1801
			local overlay = toNode(React.createElement( -- 1802
				"node", -- 1802
				{order = 1}, -- 1802
				React.createElement( -- 1802
					"node", -- 1802
					{ -- 1802
						width = width, -- 1802
						height = height, -- 1802
						anchorX = 0, -- 1802
						anchorY = 0, -- 1802
						touchEnabled = true, -- 1802
						swallowTouches = true, -- 1802
						onTapped = function() return closeSettings() end -- 1802
					} -- 1802
				), -- 1802
				React.createElement( -- 1802
					"node", -- 1802
					{ -- 1802
						ref = menuRef, -- 1802
						tag = "mobile-feed-settings-menu", -- 1802
						x = left + usableWidth - 20, -- 1802
						y = bottom + usableHeight - settingsTop, -- 1802
						width = 174, -- 1802
						height = settingsHeight, -- 1802
						anchorX = 1, -- 1802
						anchorY = 1, -- 1802
						onMount = function(node) return node:perform(Spawn( -- 1802
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1824
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1825
						)) end -- 1825
					}, -- 1825
					React.createElement(RoundedSurface, { -- 1825
						width = 174, -- 1825
						height = settingsHeight, -- 1825
						radius = 12, -- 1825
						fillColor = goTheme.panel, -- 1825
						borderWidth = goTheme.borderWidth, -- 1825
						borderColor = goTheme.border, -- 1825
						shadow = true -- 1825
					}), -- 1825
					__TS__ArrayMap( -- 1839
						settingsActions, -- 1839
						function(____, action, i) return React.createElement( -- 1839
							"node", -- 1839
							{ -- 1839
								tag = action.tag, -- 1839
								x = 6, -- 1839
								y = settingsHeight - settingsRowHeight * (i + 1), -- 1839
								width = 162, -- 1839
								height = settingsRowHeight - 6, -- 1839
								anchorX = 0, -- 1839
								anchorY = 0, -- 1839
								touchEnabled = true, -- 1839
								swallowTouches = true, -- 1839
								onMount = pressFeedback, -- 1839
								onTapped = function() -- 1839
									closeSettings(true) -- 1844
									action.run() -- 1845
								end -- 1843
							}, -- 1843
							React.createElement(GoIcon, {name = action.icon, x = 10, y = (settingsRowHeight - 24) / 2, size = 18}), -- 1843
							React.createElement("label", { -- 1843
								x = 38, -- 1843
								y = (settingsRowHeight - 6) / 2, -- 1843
								anchorX = 0, -- 1843
								fontName = fontName, -- 1843
								fontSize = 13, -- 1843
								text = action.text, -- 1843
								color3 = goTheme.text, -- 1843
								alignment = "Left" -- 1843
							}) -- 1843
						) end -- 1843
					) -- 1843
				) -- 1843
			)) -- 1843
			if overlay then -- 1843
				settingsOverlay = overlay -- 1855
				header:addChild(overlay) -- 1856
				local ____opt_142 = gearRef.current -- 1856
				if ____opt_142 ~= nil then -- 1856
					____opt_142:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1857
				end -- 1857
			end -- 1857
		end -- 1799
		if settingsOpen then -- 1799
			mountSettings() -- 1860
		end -- 1860
		if keptInput and createPanelRef.current then -- 1860
			keptInput.position = Vec2( -- 1862
				20, -- 1862
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1862
			) -- 1862
			createPanelRef.current:addChild(keptInput) -- 1863
		end -- 1863
		createInput.refresh() -- 1865
		if restoreFocus and not keptInput and createOpen then -- 1865
			createInput.focus(false) -- 1866
		end -- 1866
	end -- 829
	local previousTrigger = false -- 1869
	local nextTrigger = false -- 1870
	attachGamepad( -- 1871
		host, -- 1871
		{ -- 1871
			initialTag = handheld and "mobile-handheld-current" or "mobile-feed-play", -- 1872
			initiallyActive = handheld, -- 1873
			isEnabled = function() return isActive() and not projectIndexOpen and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1874
			onActive = function() -- 1875
				gamepadUsed = true -- 1876
				cancelGuide() -- 1877
				render() -- 1878
			end, -- 1875
			onDirectionEdge = function(button) -- 1880
				if not canBrowse() then -- 1880
					return -- 1881
				end -- 1881
				if button == "dpup" then -- 1881
					commit("previous") -- 1882
				elseif button == "dpdown" then -- 1882
					commit("next") -- 1883
				end -- 1883
			end, -- 1880
			onSuspend = function() -- 1886
				nextTrigger = false -- 1886
				previousTrigger = nextTrigger -- 1886
			end, -- 1886
			onAxis = function(axis, value) -- 1887
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1887
					return -- 1888
				end -- 1888
				local previous = axis == "lefttrigger" -- 1889
				local ____previous_144 -- 1890
				if previous then -- 1890
					____previous_144 = previousTrigger -- 1890
				else -- 1890
					____previous_144 = nextTrigger -- 1890
				end -- 1890
				local held = ____previous_144 -- 1890
				local pressed = value >= (held and 0.35 or 0.6) -- 1891
				if previous then -- 1891
					previousTrigger = pressed -- 1892
				else -- 1892
					nextTrigger = pressed -- 1893
				end -- 1893
				if pressed and not held and canBrowse() then -- 1893
					if handheld then -- 1893
						changePage(previous and -1 or 1) -- 1895
					else -- 1895
						commit(previous and "previous" or "next") -- 1896
					end -- 1896
				end -- 1896
			end, -- 1887
			onScroll = function(amount) -- 1899
				if canBrowse() then -- 1899
					local ____opt_145 = findGamepadNode(host, "mobile-feed-description") -- 1899
					if ____opt_145 ~= nil then -- 1899
						____opt_145:emit("GamepadScroll", amount) -- 1901
					end -- 1901
				end -- 1901
			end, -- 1899
			onBack = function() -- 1904
				if preparing then -- 1904
					cancelPrepare() -- 1905
				elseif deleteConfirmation and managementOpen then -- 1905
					cancelDelete() -- 1906
				elseif managementOpen then -- 1906
					closeManagement() -- 1907
				elseif syncConfirmation then -- 1907
					dismissSyncConfirmation() -- 1908
				elseif createInput.isFocused() then -- 1908
					blurCreateInput() -- 1909
				elseif createOpen then -- 1909
					closeCreate() -- 1910
				elseif layoutOpen then -- 1910
					cancelLayout() -- 1911
				elseif settingsOpen then -- 1911
					closeSettings() -- 1912
				end -- 1912
			end, -- 1904
			onActivate = function(target) -- 1914
				if target.tag == "mobile-project-create-input" then -- 1914
					target:emit("GamepadActivate") -- 1915
				else -- 1915
					if createInput.isComposing() then -- 1915
						blurCreateInput() -- 1918
						return -- 1919
					end -- 1919
					blurCreateInput() -- 1921
					dismissedCreateComposition = false -- 1922
					target:emit("Tapped") -- 1923
				end -- 1923
			end, -- 1914
			onButton = function(button) -- 1926
				if not canBrowse() then -- 1926
					return false -- 1927
				end -- 1927
				if handheld then -- 1927
					repeat -- 1927
						local ____switch332 = button -- 1927
						local ____cond332 = ____switch332 == "dpup" or ____switch332 == "dpdown" -- 1927
						if ____cond332 then -- 1927
							selectGame(index + (button == "dpup" and -1 or 1)) -- 1932
							return true -- 1933
						end -- 1933
						____cond332 = ____cond332 or (____switch332 == "dpleft" or ____switch332 == "dpright") -- 1933
						if ____cond332 then -- 1933
							changePage(button == "dpleft" and -1 or 1) -- 1936
							return true -- 1937
						end -- 1937
						____cond332 = ____cond332 or ____switch332 == "leftstick" -- 1937
						if ____cond332 then -- 1937
							local ____opt_147 = findGamepadNode(host, "mobile-feed-manage") -- 1937
							if ____opt_147 ~= nil then -- 1937
								____opt_147:emit("Tapped") -- 1939
							end -- 1939
							return true -- 1940
						end -- 1940
					until true -- 1940
				end -- 1940
				repeat -- 1940
					local ____switch333 = button -- 1940
					local ____cond333 = ____switch333 == "leftshoulder" -- 1940
					if ____cond333 then -- 1940
						setTab("discover") -- 1945
						return true -- 1946
					end -- 1946
					____cond333 = ____cond333 or ____switch333 == "rightshoulder" -- 1946
					if ____cond333 then -- 1946
						setTab("local") -- 1948
						return true -- 1949
					end -- 1949
					____cond333 = ____cond333 or ____switch333 == "back" -- 1949
					if ____cond333 then -- 1949
						openSettings() -- 1951
						return true -- 1952
					end -- 1952
					____cond333 = ____cond333 or ____switch333 == "x" -- 1952
					if ____cond333 then -- 1952
						commit("remix") -- 1954
						return true -- 1955
					end -- 1955
					____cond333 = ____cond333 or ____switch333 == "y" -- 1955
					if ____cond333 then -- 1955
						if tab == "discover" and #filters > 1 then -- 1955
							openProjectIndex(true, true) -- 1957
						else -- 1957
							local ____opt_149 = findGamepadNode(host, "mobile-feed-create") -- 1957
							if ____opt_149 ~= nil then -- 1957
								____opt_149:emit("Tapped") -- 1958
							end -- 1958
						end -- 1958
						return true -- 1959
					end -- 1959
					____cond333 = ____cond333 or ____switch333 == "start" -- 1959
					if ____cond333 then -- 1959
						openProjectIndex(false, true) -- 1961
						return true -- 1962
					end -- 1962
					____cond333 = ____cond333 or ____switch333 == "rightstick" -- 1962
					if ____cond333 then -- 1962
						local ____opt_151 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1962
						if ____opt_151 ~= nil then -- 1962
							____opt_151:emit("Tapped") -- 1964
						end -- 1964
						return true -- 1965
					end -- 1965
					do -- 1965
						return false -- 1967
					end -- 1967
				until true -- 1967
			end -- 1926
		} -- 1926
	) -- 1926
	host:onAppChange(function(setting) -- 1971
		if setting == "Locale" then -- 1971
			local activeEntry = current() -- 1973
			managementOpen = false -- 1974
			deleteConfirmation = nil -- 1975
			deleteFailed = false -- 1976
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1977
			____local = getLocalEntries() -- 1978
			discover = getDiscoverEntries() -- 1979
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1980
			tab = location.tab -- 1981
			index = location.index -- 1982
			render() -- 1983
		elseif setting == "Size" then -- 1983
			render(true) -- 1984
		end -- 1984
	end) -- 1971
	host:onAppEvent(function(event) -- 1986
		if event == "BackButton" then -- 1986
			if preparing then -- 1986
				cancelPrepare() -- 1988
			elseif deleteConfirmation and managementOpen then -- 1988
				cancelDelete() -- 1989
			elseif managementOpen then -- 1989
				closeManagement() -- 1990
			elseif syncConfirmation then -- 1990
				dismissSyncConfirmation() -- 1991
			elseif layoutOpen then -- 1991
				cancelLayout() -- 1992
			elseif settingsOpen then -- 1992
				closeSettings() -- 1994
			elseif draft then -- 1994
				dismissFilters() -- 1996
				render() -- 1997
			elseif projectIndexOpen then -- 1997
				projectIndexOpen = false -- 1999
				render() -- 2000
			elseif createOpen then -- 2000
				closeCreate() -- 2001
			end -- 2001
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 2001
			blurCreateInput() -- 2003
			if transitioning == "play" or transitioning == "remix" then -- 2003
				render() -- 2004
			end -- 2004
		end -- 2004
	end) -- 1986
	host:onCleanup(function() -- 2007
		if updatePanel ~= nil then -- 2007
			updatePanel:removeFromParent(true) -- 2008
		end -- 2008
		blurCreateInput() -- 2009
		active = false -- 2010
		if packagePanel ~= nil then -- 2010
			packagePanel:removeFromParent(true) -- 2011
		end -- 2011
		packagePanel = nil -- 2012
	end) -- 2007
	host:slot( -- 2014
		"RestoreFeedEntry", -- 2014
		function(entry) -- 2014
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 2014
				return -- 2015
			end -- 2015
			managementOpen = false -- 2016
			deleteConfirmation = nil -- 2017
			deleteFailed = false -- 2018
			returnEntry = entry -- 2019
			____local = getLocalEntries() -- 2020
			discover = getDiscoverEntries() -- 2021
			local location = resolveFeedLocation(____local, discover, entry) -- 2022
			tab = location.tab -- 2023
			index = location.index -- 2024
			render() -- 2025
		end -- 2014
	) -- 2014
	host:slot( -- 2027
		"SuspendLocalUI", -- 2027
		function() -- 2027
			if packagePanel then -- 2027
				packagePanel.visible = false -- 2028
			end -- 2028
			blurCreateInput() -- 2029
			cancelGuide() -- 2030
			transitionRevision = transitionRevision + 1 -- 2031
			transitioning = false -- 2032
		end -- 2027
	) -- 2027
	host:slot( -- 2034
		"ResumeLocalUI", -- 2034
		function() -- 2034
			if packagePanel then -- 2034
				packagePanel.visible = host.visible -- 2035
			end -- 2035
			leaving = false -- 2036
			render() -- 2037
		end -- 2034
	) -- 2034
	refreshDiscover = function(force) -- 2039
		if not syncDiscover or catalogSyncing or not isActive() then -- 2039
			return -- 2040
		end -- 2040
		catalogSyncing = true -- 2041
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 2042
		discoverError = "" -- 2043
		render() -- 2044
		syncDiscover( -- 2045
			function(message) -- 2045
				if not isActive() then -- 2045
					return -- 2046
				end -- 2046
				catalogStatus = message -- 2047
				if catalogStatusView ~= nil then -- 2047
					catalogStatusView(message) -- 2048
				end -- 2048
			end, -- 2045
			function(success, message) -- 2049
				if not isActive() then -- 2049
					return -- 2050
				end -- 2050
				catalogSyncing = false -- 2051
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 2052
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 2053
				local previousCount = #discover -- 2054
				local refreshed = getDiscoverEntries() -- 2055
				if success or #refreshed > 0 then -- 2055
					discover = refreshed -- 2056
				end -- 2056
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 2057
				if not force and not projectIndexOpen then -- 2057
					tab = resolveDiscoverRefreshTab( -- 2060
						tab, -- 2060
						userSelectedTab, -- 2060
						previousCount, -- 2060
						#discover, -- 2060
						#____local -- 2060
					) -- 2060
				end -- 2060
				if selected ~= nil then -- 2060
					local location = resolveFeedLocation(____local, discover, selected) -- 2062
					if location.tab == tab then -- 2062
						index = location.index -- 2063
					end -- 2063
				end -- 2063
				index = normalizeFeedIndex( -- 2065
					index, -- 2065
					#entries() -- 2065
				) -- 2065
				if transitioning ~= "play" and transitioning ~= "remix" then -- 2065
					render() -- 2067
				end -- 2067
			end, -- 2049
			force -- 2068
		) -- 2068
	end -- 2039
	if syncDiscover then -- 2039
		refreshDiscover(false) -- 2070
	else -- 2070
		render() -- 2071
	end -- 2071
	return host -- 2072
end -- 139
return ____exports -- 139