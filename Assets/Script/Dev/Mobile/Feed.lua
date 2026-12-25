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
local createFilterButton = ____ProjectIndex.createFilterButton -- 31
local ____ProjectCreate = require("Dev.Mobile.ProjectCreate") -- 32
local normalizeMobileProjectName = ____ProjectCreate.normalizeMobileProjectName -- 32
local Updater = require("Tools.SelfUpdater.Service") -- 34
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 35
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 35
local colors = goTheme -- 77
local fontName = goTheme.font -- 79
local createSheetHeight = 304 -- 80
local createInputHeight = 44 -- 81
local createInputTop = 140 -- 82
local function OverlayActionButton(props) -- 86
	return React.createElement( -- 87
		"node", -- 87
		{ -- 87
			key = props.key, -- 87
			tag = props.tag, -- 87
			x = props.x, -- 87
			y = props.y or 20, -- 87
			width = props.width, -- 87
			height = 48, -- 87
			anchorX = 0, -- 87
			anchorY = 0, -- 87
			touchEnabled = true, -- 87
			swallowTouches = true, -- 87
			onTapped = props.onTapped -- 87
		}, -- 87
		React.createElement( -- 87
			"draw-node", -- 87
			{renderOrder = 2}, -- 87
			React.createElement( -- 87
				"polygon-shape", -- 87
				{ -- 87
					verts = roundedRectVerts(props.width, 48, 14), -- 87
					fillColor = props.danger and goTheme.danger or goTheme.button, -- 87
					borderWidth = goTheme.borderWidth / 2, -- 87
					borderColor = props.danger and goTheme.danger or colors.border -- 87
				} -- 87
			) -- 87
		), -- 87
		React.createElement("label", { -- 87
			x = props.width / 2, -- 87
			y = 24, -- 87
			fontName = fontName, -- 87
			fontSize = props.fontSize or 17, -- 87
			text = props.text, -- 87
			color3 = props.danger and 16777215 or goTheme.buttonText, -- 87
			renderOrder = 3 -- 87
		}) -- 87
	) -- 87
end -- 86
local function conciseDescription(text, limit) -- 95
	local length = (utf8.len(text)) or 0 -- 96
	if length <= limit then -- 96
		return text -- 97
	end -- 97
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 98
	return string.sub(text, 1, stop - 1) .. "…" -- 99
end -- 95
local function formatTransferBytes(bytes) -- 102
	if bytes < 1024 then -- 102
		return tostring(math.floor(bytes)) .. " B" -- 103
	end -- 103
	local value = bytes -- 104
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 105
	for ____, unit in ipairs(units) do -- 106
		value = value / 1024 -- 107
		if value < 1024 or unit == "TiB" then -- 107
			return (string.format("%.1f", value) .. " ") .. unit -- 108
		end -- 108
	end -- 108
	return tostring(math.floor(bytes)) .. " B" -- 110
end -- 102
local function fitDownloadProgress(text, width) -- 115
	local singleLine = (string.gsub(text, "[\r\n\t]+", " ")) -- 116
	local label = Label(fontName, 12, true) -- 117
	label.textWidth = -1 -- 118
	local low = 0 -- 119
	local high = (utf8.len(singleLine)) or 0 -- 120
	label.text = singleLine -- 121
	if label.width > width then -- 121
		while low < high do -- 121
			local mid = math.floor((low + high + 1) / 2) -- 124
			label.text = conciseDescription(singleLine, mid) -- 125
			if label.width <= width then -- 125
				low = mid -- 126
			else -- 126
				high = mid - 1 -- 127
			end -- 127
		end -- 127
		label.text = conciseDescription(singleLine, low) -- 129
	end -- 129
	local result = label.text -- 131
	label:cleanup() -- 132
	return result -- 133
end -- 115
function ____exports.startMobileFeed(options) -- 136
	local host, submitCreate, updatePanel, render, refreshDiscover -- 136
	local function getLocalEntries(dirtyProjectPath) -- 137
		return __TS__ArrayMap( -- 138
			options.getLocalEntries(dirtyProjectPath), -- 138
			function(____, entry) return __TS__ObjectAssign( -- 138
				{}, -- 138
				entry, -- 138
				{title = projectDisplayName(entry.workDir, entry.title)} -- 138
			) end -- 138
		) -- 138
	end -- 137
	local ____opt_2 = options.initialEntries -- 137
	local ____opt_0 = ____opt_2 and ____opt_2.discover -- 137
	local filterTags = ____opt_0 and ____opt_0.filterTags or ({}) -- 139
	local draft -- 140
	local tagPage = 0 -- 142
	local tagFocus = "" -- 143
	local tagGamepad = false -- 144
	local catalogEntries = {} -- 145
	local filters = {} -- 146
	local byTag = __TS__New(Map) -- 147
	local function matching(tags) -- 148
		local candidates = catalogEntries -- 150
		for ____, tag in ipairs(tags) do -- 151
			local bucket = byTag:get(tag) -- 152
			if not bucket then -- 152
				return {} -- 153
			end -- 153
			if #bucket <= #candidates then -- 153
				candidates = bucket -- 154
			end -- 154
		end -- 154
		return #tags <= 1 and candidates or filterDiscoverGames(candidates, tags) -- 156
	end -- 148
	local function getDiscoverEntries() -- 158
		catalogEntries = options.getDiscoverEntries() -- 159
		byTag:clear() -- 160
		filters = {} -- 161
		for ____, entry in ipairs(catalogEntries) do -- 162
			for ____, tag in ipairs(entry.tags or ({})) do -- 163
				local bucket = byTag:get(tag) -- 164
				if not bucket then -- 164
					bucket = {} -- 166
					byTag:set(tag, bucket) -- 167
					filters[#filters + 1] = tag -- 168
				end -- 168
				bucket[#bucket + 1] = entry -- 170
			end -- 170
		end -- 170
		if #filters == 0 then -- 170
			return catalogEntries -- 173
		end -- 173
		local ____opt_4 = options.getDefaultTag -- 173
		local recommended = ____opt_4 and ____opt_4() or "" -- 174
		local priority = {"mobile-feed", recommended, "gamepad", "touch"} -- 175
		filters = __TS__ArrayConcat( -- 176
			__TS__ArrayFilter( -- 176
				priority, -- 176
				function(____, tag, i) return byTag:has(tag) and __TS__ArrayIndexOf(priority, tag) == i end -- 176
			), -- 176
			__TS__ArraySort(__TS__ArrayFilter( -- 177
				filters, -- 177
				function(____, tag) return __TS__ArrayIndexOf(priority, tag) < 0 end -- 177
			)) -- 177
		) -- 177
		filterTags = __TS__ArrayFilter( -- 178
			filterTags, -- 178
			function(____, tag) return byTag:has(tag) end -- 178
		) -- 178
		if #filterTags == 0 then -- 178
			filterTags = {byTag:has(recommended) and recommended or filters[1]} -- 179
		end -- 179
		if draft then -- 179
			draft = __TS__ArrayFilter( -- 181
				draft, -- 181
				function(____, tag) return __TS__ArrayIndexOf(filters, tag) >= 0 end -- 181
			) -- 181
			if #draft == 0 then -- 181
				draft = __TS__ArraySlice(filterTags) -- 182
			end -- 182
		end -- 182
		return matching(filterTags) -- 184
	end -- 158
	local onPlay = options.onPlay -- 186
	local onRemix = options.onRemix -- 187
	local prepare = options.prepare -- 188
	local syncDiscover = options.syncDiscover -- 189
	local canShare = App.platform ~= "Web" -- 190
	local canShutdown = App.platform == "Linux" or App.platform == "Windows" or App.platform == "macOS" -- 191
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 192
	local tab = "local" -- 193
	local index = 0 -- 194
	local drag = Vec2.zero -- 195
	local dragAxis = "none" -- 196
	local discoverError = "" -- 197
	local preparing = false -- 198
	local transitioning = false -- 199
	local prepareStatus = "" -- 200
	local prepareProgress = 0 -- 201
	local prepareTransferredBytes = 0 -- 202
	local prepareCanceled = false -- 203
	local synchronizing = false -- 204
	local syncConfirmation -- 205
	local syncFailure = "" -- 206
	local managementOpen = false -- 207
	local deleteConfirmation -- 208
	local deleteFailed = false -- 209
	local catalogSyncing = false -- 210
	local catalogStatus = "" -- 211
	local catalogStatusView -- 212
	local repairResourceId = "" -- 213
	local userSelectedTab = false -- 214
	local active = true -- 215
	local leaving = false -- 216
	local packagePanel -- 217
	local settingsOpen = false -- 218
	local createOpen = false -- 219
	local projectIndexOpen = false -- 220
	local quickFilter = false -- 221
	local indexSortCaches = {["local"] = {}, discover = {}} -- 222
	local createName = "" -- 223
	local createLanguage = "typescript" -- 224
	local dismissedCreateComposition = false -- 225
	local createError = "" -- 226
	local gamepadUsed = false -- 227
	local returnEntry = options.initialEntry -- 228
	local ____opt_6 = options.initialEntries -- 228
	local ____temp_10 = ____opt_6 and ____opt_6["local"] -- 230
	local ____opt_8 = options.initialEntries -- 230
	local rememberedEntries = {["local"] = ____temp_10, discover = ____opt_8 and ____opt_8.discover} -- 229
	local cardRef = reference() -- 233
	local neighborPages = {} -- 234
	local function showNeighbors(visible) -- 235
		for ____, page in ipairs(neighborPages) do -- 236
			page.visible = visible -- 236
		end -- 236
	end -- 235
	local mouthMask = reference() -- 238
	local launchRef = reference() -- 239
	local cableRef = reference() -- 240
	local slotRef = reference() -- 241
	local lastTouchTime = App.runningTime -- 242
	local guideShown = false -- 243
	local lastTapTime = -1 -- 244
	local transitionRevision = 0 -- 245
	local guidePlayed = false -- 246
	local function cancelGuide() -- 247
		lastTouchTime = App.runningTime -- 248
		guideShown = false -- 249
		local ____opt_11 = host:getChildByTag("go-gesture-guide") -- 249
		if ____opt_11 ~= nil then -- 249
			____opt_11:removeFromParent(true) -- 250
		end -- 250
	end -- 247
	local indexRef = reference() -- 252
	local infoRef = reference() -- 253
	local headerRef = reference() -- 254
	local menuRef = reference() -- 255
	local swapRef = reference() -- 256
	local gearRef = reference() -- 257
	local dragStartX = 0 -- 258
	local dragStartY = 0 -- 259
	local dragSampleTime = 0 -- 260
	local dragVelocityX = 0 -- 261
	local createInputRef = reference() -- 262
	local discover = getDiscoverEntries() -- 263
	local ____local = getLocalEntries() -- 264
	local initialLocation = (returnEntry and returnEntry.kind) == "discover" and #discover == 0 and #catalogEntries > 0 and ({tab = "discover", index = 0}) or resolveFeedLocation(____local, discover, returnEntry) -- 266
	tab = initialLocation.tab -- 268
	index = initialLocation.index -- 269
	host = Node() -- 271
	host.tag = "mobile-feed" -- 272
	host.scaleX = App.devicePixelRatio -- 273
	host.scaleY = App.devicePixelRatio -- 274
	host:addTo(Director.systemUI) -- 275
	local function isActive() -- 277
		return active and not leaving and host.parent ~= nil -- 277
	end -- 277
	local settingsOverlay -- 279
	local mountSettings -- 280
	local function openSettings() -- 281
		if managementOpen then -- 281
			return -- 282
		end -- 282
		cancelGuide() -- 283
		if settingsOverlay ~= nil then -- 283
			settingsOverlay:removeFromParent(true) -- 284
		end -- 284
		settingsOpen = true -- 285
		if mountSettings ~= nil then -- 285
			mountSettings() -- 286
		end -- 286
	end -- 281
	local function closeSettings(immediate) -- 288
		if immediate == nil then -- 288
			immediate = false -- 288
		end -- 288
		if not settingsOpen then -- 288
			return -- 289
		end -- 289
		settingsOpen = false -- 290
		if gearRef.current then -- 290
			gearRef.current:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 0, Ease.OutCubic)) -- 291
		end -- 291
		local menu = menuRef.current -- 292
		local overlay = settingsOverlay -- 293
		if not menu or immediate or App.reducedMotion then -- 293
			if overlay ~= nil then -- 293
				overlay:removeFromParent(true) -- 295
			end -- 295
			return -- 296
		end -- 296
		menu.tag = "mobile-feed-settings-closing" -- 298
		menu:perform(Spawn( -- 299
			Opacity(0.16, menu.opacity, 0), -- 301
			Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic), -- 302
			Move( -- 303
				0.16, -- 303
				menu.position, -- 303
				Vec2(menu.x, menu.y + 6), -- 303
				Ease.InQuad -- 303
			) -- 303
		)) -- 303
		thread(function() -- 306
			sleep(0.16) -- 307
			if overlay and overlay.parent then -- 307
				overlay:removeFromParent(true) -- 308
			end -- 308
		end) -- 306
	end -- 288
	local function entries() -- 311
		return tab == "discover" and discover or ____local -- 311
	end -- 311
	local function current() -- 312
		return entries()[normalizeFeedIndex( -- 312
			index, -- 312
			#entries() -- 312
		) + 1] -- 312
	end -- 312
	local rememberedEntryKey = "" -- 313
	local function rememberCurrent() -- 314
		local item = current() or (tab == "discover" and #catalogEntries > 0 and __TS__ObjectAssign({}, rememberedEntries.discover or catalogEntries[1]) or nil) -- 316
		if item == nil or not options.onCurrentEntryChanged then -- 316
			return -- 318
		end -- 318
		item.filterTags = tab == "discover" and filterTags or nil -- 319
		local ____opt_23 = item.filterTags -- 319
		local key = ((((((((____opt_23 and __TS__ArrayJoin(item.filterTags, ",") or "") .. "\n") .. item.kind) .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 320
		if key == rememberedEntryKey then -- 320
			return -- 321
		end -- 321
		rememberedEntryKey = key -- 322
		rememberedEntries[item.kind] = item -- 323
		options.onCurrentEntryChanged(item) -- 324
	end -- 314
	local function canEditCreate() -- 326
		return createOpen and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 326
	end -- 326
	local createInput = createTextInput({ -- 327
		fontSize = math.floor(16 * mobileFontScale), -- 328
		singleLine = true, -- 329
		background = colors.background, -- 330
		getText = function() return createName end, -- 331
		setText = function(text) -- 332
			createName = text -- 333
		end, -- 332
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 335
		isEnabled = canEditCreate, -- 336
		onReturn = function() -- 337
			submitCreate() -- 338
			return true -- 339
		end -- 337
	}) -- 337
	local blurCreateInput = createInput.blur -- 342
	local function closeCreate() -- 343
		blurCreateInput() -- 344
		createOpen = false -- 345
		createName = "" -- 346
		createError = "" -- 347
		render() -- 348
	end -- 343
	local function openCreate() -- 350
		if not options.createProject or preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 350
			return -- 351
		end -- 351
		projectIndexOpen = false -- 352
		createOpen = true -- 353
		createLanguage = "typescript" -- 354
		createName = "" -- 355
		dismissedCreateComposition = false -- 356
		createError = "" -- 357
		render() -- 358
		createInput.deferFocus() -- 359
	end -- 350
	local function dismissFilters() -- 361
		draft = nil -- 362
		if quickFilter then -- 362
			projectIndexOpen = false -- 363
		end -- 363
		quickFilter = false -- 364
	end -- 361
	local function openProjectIndex(quick, gamepad) -- 366
		if quick == nil then -- 366
			quick = false -- 366
		end -- 366
		if gamepad == nil then -- 366
			gamepad = false -- 366
		end -- 366
		if preparing or transitioning or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 366
			return -- 367
		end -- 367
		if tab == "local" then -- 367
			____local = getLocalEntries() -- 368
		end -- 368
		quickFilter = quick and tab == "discover" and #filters > 1 -- 369
		draft = quickFilter and __TS__ArraySlice(filterTags) or nil -- 370
		tagPage = 0 -- 371
		tagFocus = "mobile-filter-0" -- 372
		tagGamepad = gamepad -- 373
		cancelGuide() -- 374
		projectIndexOpen = true -- 375
		render() -- 376
	end -- 366
	submitCreate = function() -- 378
		if not options.createProject or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 378
			return -- 379
		end -- 379
		if createInput.isComposing() then -- 379
			return -- 380
		end -- 380
		local name = normalizeMobileProjectName(createName) -- 381
		if not name then -- 381
			createError = zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 383
			render() -- 384
			return -- 385
		end -- 385
		local language = createLanguage -- 387
		local draftEntry = {id = "new-project", title = name, kind = "local", description = ""} -- 388
		blurCreateInput() -- 389
		createOpen = false -- 390
		createName = "" -- 391
		render() -- 392
		onRemix( -- 393
			draftEntry, -- 393
			function() return options.createProject(draftEntry.title, language) end -- 393
		) -- 393
	end -- 378
	local function openPackage(mode, path, pickOnOpen) -- 396
		if pickOnOpen == nil then -- 396
			pickOnOpen = false -- 396
		end -- 396
		if not isActive() or not host.visible or packagePanel or isMobileLLMOpen() or updatePanel or preparing or transitioning or createOpen or HttpServer.wsConnectionCount > 0 then -- 396
			return -- 408
		end -- 408
		projectIndexOpen = false -- 409
		settingsOpen = false -- 410
		render() -- 411
		packagePanel = startPackagePanel({ -- 412
			mode = mode, -- 413
			path = path, -- 414
			pickOnOpen = pickOnOpen, -- 415
			entry = current(), -- 416
			onNew = openCreate, -- 417
			onClosed = function() -- 418
				packagePanel = nil -- 419
			end, -- 418
			onImported = function(entry, play) -- 421
				if not isActive() then -- 421
					return -- 422
				end -- 422
				____local = getLocalEntries(entry.workDir) -- 423
				local imported = __TS__ArrayFind( -- 424
					____local, -- 424
					function(____, item) return item.workDir == entry.workDir end -- 424
				) or entry -- 424
				returnEntry = imported -- 425
				local location = resolveFeedLocation(____local, discover, imported) -- 426
				tab = "local" -- 427
				index = location.index -- 428
				render() -- 429
				if play then -- 429
					onPlay(imported) -- 430
				end -- 430
			end -- 421
		}) -- 421
	end -- 396
	local updateAvailable = Updater.getState().available -- 435
	local function openUpdate() -- 436
		if updatePanel or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 436
			return -- 437
		end -- 437
		if not Updater.getState().available then -- 437
			Updater.checkForUpdates() -- 438
		end -- 438
		updatePanel = createGoUpdaterPanel(function() -- 439
			updatePanel = nil -- 439
		end) -- 439
		updatePanel:addTo(Director.systemUI) -- 440
	end -- 436
	local receiveElapsed = 0 -- 442
	host:schedule(function(dt) -- 443
		receiveElapsed = receiveElapsed + dt -- 444
		if receiveElapsed < 0.5 then -- 444
			return false -- 445
		end -- 445
		receiveElapsed = 0 -- 446
		local available = Updater.getState().available -- 447
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 447
			updateAvailable = available -- 449
			render() -- 450
		end -- 450
		if not updatePanel and not isMobileLLMOpen() and not managementOpen and not syncConfirmation and isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 450
			if not settingsOpen and not gamepadUsed and #entries() > 0 and not guideShown and not App.reducedMotion and App.runningTime - lastTouchTime > (guidePlayed and 30 or 2.5) then -- 450
				local guide = createGestureGuide(zh) -- 474
				guide.order = 500 -- 475
				guide.position = Vec2(0, App.safeArea.height * 0.08) -- 476
				host:addChild(guide) -- 477
				guideShown = true -- 478
				guidePlayed = true -- 479
			end -- 479
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 481
			if path ~= "" then -- 481
				openPackage("receive", path) -- 482
			end -- 482
		end -- 482
		return false -- 484
	end) -- 443
	local function setTab(next) -- 487
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 487
			return -- 488
		end -- 488
		userSelectedTab = true -- 489
		returnEntry = nil -- 490
		if tab == next then -- 490
			return -- 491
		end -- 491
		if createOpen then -- 491
			blurCreateInput() -- 493
			createOpen = false -- 494
			createName = "" -- 495
			createError = "" -- 496
		end -- 496
		local direction = next == "discover" and 1 or -1 -- 498
		local ____App_reducedMotion_25 -- 499
		if App.reducedMotion then -- 499
			____App_reducedMotion_25 = nil -- 499
		else -- 499
			____App_reducedMotion_25 = cardRef.current -- 499
		end -- 499
		local outgoing = ____App_reducedMotion_25 -- 499
		if outgoing ~= nil then -- 499
			outgoing:removeFromParent(false) -- 500
		end -- 500
		tab = next -- 501
		local target = rememberedEntries[next] -- 502
		local ____temp_28 -- 503
		if target == nil then -- 503
			____temp_28 = nil -- 503
		else -- 503
			____temp_28 = resolveFeedLocation(____local, discover, target) -- 503
		end -- 503
		local location = ____temp_28 -- 503
		index = (location and location.tab) == next and location.index or 0 -- 504
		render() -- 505
		if not App.reducedMotion then -- 505
			local incoming = launchRef.current -- 507
			if incoming then -- 507
				incoming:perform(Spawn( -- 509
					Opacity(0.24, 0, 1), -- 511
					Move( -- 512
						0.43, -- 512
						Vec2(incoming.x + direction * 52, incoming.y), -- 512
						incoming.position, -- 512
						Ease.OutBack -- 512
					), -- 512
					Scale(0.43, 0.93, 1, Ease.OutBack), -- 513
					Angle(0.43, direction * 1.5, 0, Ease.OutCubic) -- 514
				)) -- 514
			end -- 514
			local ____opt_31 = infoRef.current -- 514
			if ____opt_31 ~= nil then -- 514
				____opt_31:perform(Spawn( -- 517
					Opacity(0.31, 0, 1), -- 517
					Move( -- 517
						0.31, -- 517
						Vec2(0, -16), -- 517
						Vec2.zero, -- 517
						Ease.OutCubic -- 517
					) -- 517
				)) -- 517
			end -- 517
			local ____opt_33 = swapRef.current -- 517
			if ____opt_33 ~= nil then -- 517
				____opt_33:perform(Angle(0.43, -180, 0, Ease.OutCubic)) -- 518
			end -- 518
			if outgoing then -- 518
				local ghost = Node() -- 520
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2) -- 521
				local disable -- 522
				disable = function(node) -- 522
					node.touchEnabled = false -- 523
					node:eachChild(function(child) -- 524
						disable(child) -- 525
						return false -- 526
					end) -- 524
				end -- 522
				disable(outgoing) -- 529
				ghost:addChild(outgoing) -- 530
				host:addChild(ghost) -- 531
				outgoing:perform(Spawn( -- 532
					Opacity(0.19, outgoing.opacity, 0), -- 532
					Move( -- 532
						0.19, -- 532
						outgoing.position, -- 532
						Vec2(-direction * 48, 0), -- 532
						Ease.OutCubic -- 532
					) -- 532
				)) -- 532
				thread(function() -- 533
					sleep(0.2) -- 534
					if ghost.parent then -- 534
						ghost:removeFromParent(true) -- 535
					end -- 535
				end) -- 533
			end -- 533
		end -- 533
	end -- 487
	local function activate(action, item) -- 540
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 540
			return -- 541
		end -- 541
		if item.importOnly and (action ~= "play" or item.installed) then -- 541
			return -- 542
		end -- 542
		if item.webPlayUrl then -- 542
			render() -- 544
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 545
			if url then -- 545
				App:openURL(url) -- 546
			end -- 546
			return -- 547
		end -- 547
		item.launchError = nil -- 549
		local function done() -- 550
			if item.importOnly then -- 550
				render() -- 551
				return -- 551
			end -- 551
			returnEntry = item -- 552
			local ____temp_35 -- 553
			if action == "play" then -- 553
				____temp_35 = onPlay(item) -- 553
			else -- 553
				____temp_35 = onRemix(item) -- 553
			end -- 553
			return ____temp_35 -- 553
		end -- 550
		if item.kind == "local" or item.installed then -- 550
			done() -- 556
			return -- 557
		end -- 557
		preparing = true -- 559
		prepareProgress = 0 -- 560
		prepareTransferredBytes = 0 -- 561
		prepareCanceled = false -- 562
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 563
		render() -- 564
		local repairIncomplete = repairResourceId == item.id -- 565
		repairResourceId = "" -- 566
		prepare( -- 567
			item, -- 567
			repairIncomplete, -- 567
			function(progress, message, transferredBytes) -- 567
				if not isActive() then -- 567
					return -- 568
				end -- 568
				prepareProgress = math.max( -- 569
					0, -- 569
					math.min(1, progress) -- 569
				) -- 569
				if transferredBytes ~= nil then -- 569
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 570
				end -- 570
				prepareStatus = message -- 571
				render() -- 572
			end, -- 567
			function(success, ready, message, repairable) -- 573
				if not isActive() then -- 573
					return -- 574
				end -- 574
				preparing = false -- 575
				if not success or not ready then -- 575
					repairResourceId = repairable and item.id or "" -- 577
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 578
					render() -- 579
					return -- 580
				end -- 580
				item.fileName = ready.fileName -- 582
				item.workDir = ready.workDir -- 583
				item.installed = true -- 584
				prepareStatus = "" -- 585
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 585
					done() -- 586
				else -- 586
					render() -- 587
				end -- 587
			end, -- 573
			function() return prepareCanceled or not isActive() end -- 588
		) -- 588
	end -- 540
	local function cancelPrepare() -- 590
		if not preparing or prepareCanceled then -- 590
			return -- 591
		end -- 591
		prepareCanceled = true -- 592
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 593
		render() -- 594
	end -- 590
	local function closeManagement() -- 596
		managementOpen = false -- 597
		deleteConfirmation = nil -- 598
		deleteFailed = false -- 599
		render() -- 600
	end -- 596
	local function cancelDelete() -- 602
		deleteConfirmation = nil -- 603
		deleteFailed = false -- 604
		render() -- 605
	end -- 602
	local function confirmDelete() -- 607
		local target = deleteConfirmation -- 608
		if not target or not managementOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 608
			return -- 609
		end -- 609
		local ____opt_36 = options.deleteProject -- 609
		if not (____opt_36 and ____opt_36(target)) then -- 609
			deleteFailed = true -- 611
			render() -- 612
			return -- 613
		end -- 613
		deleteConfirmation = nil -- 615
		deleteFailed = false -- 616
		managementOpen = false -- 617
		returnEntry = nil -- 618
		rememberedEntries["local"] = nil -- 619
		rememberedEntryKey = "" -- 620
		____local = getLocalEntries() -- 621
		discover = getDiscoverEntries() -- 622
		index = math.min( -- 623
			index, -- 623
			math.max(0, #____local - 1) -- 623
		) -- 623
		render() -- 624
	end -- 607
	local function openManagement() -- 626
		local item = current() -- 627
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or item == nil or item.kind ~= "local" or preparing or transitioning or createOpen or packagePanel or syncConfirmation then -- 627
			return -- 629
		end -- 629
		managementOpen = not managementOpen -- 630
		render() -- 631
	end -- 626
	local function dismissSyncConfirmation() -- 633
		syncConfirmation = nil -- 633
		render() -- 633
	end -- 633
	local function synchronize(item, force) -- 634
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 634
			return -- 636
		end -- 636
		syncConfirmation = nil -- 637
		managementOpen = false -- 638
		preparing = true -- 639
		synchronizing = true -- 640
		prepareProgress = 0 -- 641
		prepareTransferredBytes = 0 -- 642
		prepareCanceled = false -- 643
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 644
		render() -- 645
		options.sync( -- 646
			item, -- 646
			force, -- 646
			function(progress, message, transferredBytes) -- 646
				if not isActive() then -- 646
					return -- 647
				end -- 647
				prepareProgress = math.max( -- 648
					0, -- 648
					math.min(1, progress) -- 648
				) -- 648
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 649
				prepareStatus = message -- 650
				render() -- 651
			end, -- 646
			function(success, ready, message, forceable) -- 652
				if not isActive() then -- 652
					return -- 653
				end -- 653
				preparing = false -- 654
				synchronizing = false -- 655
				if success and ready then -- 655
					____local = getLocalEntries(ready.workDir) -- 657
					discover = getDiscoverEntries() -- 658
					local sameEntry = __TS__ArrayFindIndex( -- 659
						____local, -- 659
						function(____, entry) return entry.fileName == item.fileName end -- 659
					) -- 659
					local sameResource = __TS__ArrayFindIndex( -- 660
						____local, -- 660
						function(____, entry) -- 660
							local ____opt_38 = entry.resource -- 660
							local ____temp_42 = ____opt_38 and ____opt_38.id -- 660
							local ____opt_40 = item.resource -- 660
							return ____temp_42 == (____opt_40 and ____opt_40.id) -- 660
						end -- 660
					) -- 660
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 661
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 662
				else -- 662
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 664
					if not force and forceable and not prepareCanceled then -- 664
						syncFailure = prepareStatus -- 666
						syncConfirmation = item -- 667
					end -- 667
				end -- 667
				render() -- 670
			end, -- 652
			function() return prepareCanceled or not isActive() end -- 671
		) -- 671
	end -- 634
	local function commit(action) -- 674
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen or updatePanel then -- 674
			return -- 675
		end -- 675
		if action == "play" or action == "remix" then -- 675
			local card = cardRef.current -- 677
			if card then -- 677
				card.position = Vec2.zero -- 678
			end -- 678
		end -- 678
		repeat -- 678
			local ____switch144 = action -- 678
			local ____cond144 = ____switch144 == "previous" or ____switch144 == "next" -- 678
			if ____cond144 then -- 678
				do -- 678
					returnEntry = nil -- 683
					local target = nextFeedIndex( -- 684
						index + (action == "next" and 1 or -1), -- 684
						#entries(), -- 684
						tab -- 684
					) -- 684
					if target == index then -- 684
						local card = cardRef.current -- 686
						if card then -- 686
							card.position = Vec2.zero -- 687
						end -- 687
						showNeighbors(false) -- 688
						return -- 689
					end -- 689
					transitionRevision = transitionRevision + 1 -- 691
					local revision = transitionRevision -- 691
					local duration = App.reducedMotion and 0 or 0.32 -- 692
					local function finish() -- 693
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 693
							return -- 694
						end -- 694
						index = target -- 695
						transitioning = false -- 696
						App:vibrate(0.012) -- 697
						render() -- 698
					end -- 693
					local card = cardRef.current -- 700
					if duration > 0 and card then -- 700
						transitioning = "browse" -- 702
						showNeighbors(true) -- 703
						card:perform(Move( -- 704
							duration, -- 704
							card.position, -- 704
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 704
							Ease.OutCubic -- 704
						)) -- 704
						thread(function() -- 705
							sleep(duration) -- 706
							finish() -- 707
						end) -- 705
					else -- 705
						finish() -- 709
					end -- 709
					return -- 710
				end -- 710
			end -- 710
			____cond144 = ____cond144 or ____switch144 == "play" -- 710
			if ____cond144 then -- 710
				do -- 710
					local item = current() -- 713
					local cartridge = launchRef.current -- 714
					local slot = slotRef.current -- 715
					if not cartridge or App.reducedMotion or item and item.webPlayUrl or item and item.importOnly then -- 715
						activate("play", item) -- 717
						return -- 718
					end -- 718
					transitioning = "play" -- 720
					transitionRevision = transitionRevision + 1 -- 721
					local revision = transitionRevision -- 721
					for ____, ref in ipairs({infoRef, headerRef, indexRef}) do -- 722
						local node = ref.current -- 723
						if node then -- 723
							node:perform(Opacity(0.16, node.opacity, 0)) -- 724
						end -- 724
					end -- 724
					local slotX = App.safeArea.left - 30 -- 726
					local mouthX = slotX + 143.5 -- 727
					local fit = math.min(1, 216 / cartridge.height) -- 728
					local halfWidth = cartridge.width * fit / 2 -- 729
					local aligned = Vec2(mouthX + halfWidth, cartridge.y) -- 730
					local seated = Vec2(mouthX + 18 - halfWidth, cartridge.y) -- 731
					if slot then -- 731
						slot:stopAllActions() -- 733
						slot:perform(Spawn( -- 734
							Opacity(0.22, slot.opacity, 1), -- 734
							Move( -- 734
								0.22, -- 734
								slot.position, -- 734
								Vec2(slotX, cartridge.y - 140), -- 734
								Ease.OutCubic -- 734
							) -- 734
						)) -- 734
					end -- 734
					if mouthMask.current then -- 734
						mouthMask.current:perform(Move( -- 737
							0.22, -- 737
							mouthMask.current.position, -- 737
							Vec2(mouthX, 0), -- 737
							Ease.OutCubic -- 737
						)) -- 737
					end -- 737
					cartridge:stopAllActions() -- 739
					cartridge:perform(Sequence( -- 740
						Spawn( -- 741
							Move(0.28, cartridge.position, aligned, Ease.OutCubic), -- 742
							Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic), -- 743
							Angle(0.28, cartridge.angle, 0, Ease.OutCubic) -- 744
						), -- 744
						Move(0.28, aligned, seated, Ease.InOutCubic) -- 746
					)) -- 746
					thread(function() -- 748
						sleep(0.74) -- 749
						if not isActive() or revision ~= transitionRevision or not host.visible then -- 749
							return -- 750
						end -- 750
						transitioning = false -- 751
						activate("play", item) -- 752
					end) -- 748
					return -- 754
				end -- 754
			end -- 754
			____cond144 = ____cond144 or ____switch144 == "remix" -- 754
			if ____cond144 then -- 754
				activate( -- 757
					"remix", -- 757
					current() -- 757
				) -- 757
				return -- 758
			end -- 758
			do -- 758
				return -- 760
			end -- 760
		until true -- 760
	end -- 674
	local function openAgentConfig() -- 764
		settingsOpen = false -- 765
		render() -- 766
		startMobileLLMManager({ -- 767
			coveredNode = host, -- 768
			selectedId = getMobileLLMSelection(), -- 769
			onSelected = function() -- 770
			end, -- 770
			onClose = function() -- 771
				if isActive() then -- 771
					render() -- 772
				end -- 772
			end -- 771
		}) -- 771
	end -- 764
	local function switchMode() -- 776
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 776
			return -- 777
		end -- 777
		leaving = true -- 778
		options.onSwitchMode() -- 779
	end -- 776
	host:slot("SwitchUIMode", switchMode) -- 781
	render = function(forResize) -- 782
		if forResize == nil then -- 782
			forResize = false -- 782
		end -- 782
		if not isActive() then -- 782
			return -- 783
		end -- 783
		if not forResize or transitioning ~= "play" and transitioning ~= "remix" then -- 783
			transitionRevision = transitionRevision + 1 -- 786
			transitioning = false -- 787
		end -- 787
		catalogStatusView = nil -- 789
		settingsOverlay = nil -- 790
		cardRef = reference() -- 791
		neighborPages = {} -- 792
		mouthMask = reference() -- 793
		launchRef = reference() -- 794
		cableRef = reference() -- 795
		slotRef = reference() -- 796
		infoRef = reference() -- 797
		indexRef = reference() -- 798
		local safeContentWidth = App.safeArea.width - 40 -- 800
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 801
			300, -- 801
			math.floor(safeContentWidth * 0.42) -- 801
		) -- 801
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 802
		local ____createOpen_49 = createOpen -- 803
		if ____createOpen_49 then -- 803
			local ____opt_47 = createInputRef.current -- 803
			____createOpen_49 = (____opt_47 and ____opt_47.width) == expectedInputWidth -- 803
		end -- 803
		local keptInput = ____createOpen_49 and createInputRef.current or nil -- 803
		local restoreFocus = createInput.isFocused() -- 804
		if keptInput ~= nil then -- 804
			keptInput:removeFromParent(false) -- 805
		end -- 805
		if not keptInput then -- 805
			createInput.unmount() -- 807
			createInputRef = reference() -- 808
		end -- 808
		local createPanelRef = reference() -- 810
		host:removeAllChildren() -- 811
		host.scaleX = App.devicePixelRatio -- 812
		host.scaleY = App.devicePixelRatio -- 813
		local ____App_visualSize_52 = App.visualSize -- 814
		local width = ____App_visualSize_52.width -- 814
		local height = ____App_visualSize_52.height -- 814
		local safe = App.safeArea -- 815
		local left = safe.left -- 816
		local bottom = safe.bottom -- 817
		local usableWidth = safe.width -- 818
		local showFilter = tab == "discover" and #filters > 1 -- 819
		local compactFilter = usableWidth < (zh and 410 or 446) -- 820
		local compactCreate = showFilter and usableWidth < (zh and 348 or 390) -- 821
		local usableHeight = safe.height -- 822
		local wide = usableWidth >= 760 -- 823
		local compact = not wide and usableHeight < 700 -- 824
		local shortLandscape = wide and usableHeight < 500 -- 825
		local data = entries() -- 827
		index = normalizeFeedIndex(index, #data) -- 828
		local item = current() -- 829
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (#catalogEntries > 0 and (zh and "没有匹配的作品，请调整筛选" or "No matches. Change filters.") or (zh and "暂无移动作品" or "No mobile games yet"))) -- 830
		rememberCurrent() -- 834
		local horizontal = usableWidth > usableHeight and usableHeight < 600 -- 835
		local infoWidth = horizontal and usableWidth * 0.48 - 32 or math.min(usableWidth - 52, 520) -- 836
		local infoHeight = 132 -- 837
		local bottomSpace = horizontal and 28 or math.max( -- 838
			48, -- 838
			math.min(80, usableHeight * 0.09) -- 838
		) -- 838
		local actionsY = bottom + bottomSpace -- 839
		local infoX = horizontal and left + usableWidth * 0.52 or left + (usableWidth - infoWidth) / 2 -- 840
		local infoTop = horizontal and bottom + usableHeight / 2 + 38 or actionsY + infoHeight - 24 -- 841
		local descriptionY = infoTop - 24 -- 842
		local headerHeight = 76 -- 845
		local indexSpace = 26 -- 846
		local availableHeight = horizontal and math.max(1, usableHeight - headerHeight - indexSpace) or bottom + usableHeight - 66 - (infoTop + 24) -- 847
		local coverScale = horizontal and math.min( -- 850
			1.278, -- 851
			math.max(1, usableWidth * 0.48 - 48) / 236, -- 851
			math.max(1, availableHeight - 24) / 308 -- 851
		) or math.max( -- 851
			0.4, -- 852
			math.min(1.278, (usableWidth - 52) * 0.9 / 236, (availableHeight - 48) * 0.9 / 308) -- 852
		) -- 852
		local coverWidth = 236 * coverScale -- 853
		local coverHeight = 308 * coverScale -- 854
		local coverX = horizontal and left + (usableWidth * 0.48 - coverWidth) / 2 or left + (usableWidth - coverWidth) / 2 -- 855
		local coverY = (horizontal and bottom + indexSpace or infoTop + 24) + (availableHeight - coverHeight) / 2 -- 856
		local restCoverY = coverY + coverHeight / 2 -- 857
		local gestureHintY = bottom + 18 -- 858
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 860
		local canDelete = (item and item.kind) == "local" and not not item.workDir and not not item.fileName and options.deleteProject ~= nil -- 861
		local canManage = (item and item.kind) == "local" and (canShare or canSync or canDelete) -- 862
		local actionHeight = 44 -- 863
		local actionFontSize = math.floor(15 * mobileFontScale) -- 864
		local actionGap = 6 -- 865
		local actionWidth = math.min( -- 866
			106, -- 866
			math.floor((infoWidth - actionGap * (canManage and 2 or 1)) / (canManage and 3 or 2)) -- 866
		) -- 866
		local pages = visibleFeedPages(index, #data, tab) -- 867
		local headerRenderOrder = 1000 -- 868
		local ____array_59 = __TS__SparseArrayNew( -- 868
			{tag = "mobile-agent-config", icon = "settings", text = zh and "Agent 配置" or "Agent settings", run = openAgentConfig}, -- 870
			table.unpack(options.onOpenWebIDE and ({{tag = "mobile-web-ide", icon = "code", text = "Web IDE", run = options.onOpenWebIDE}}) or ({})) -- 871
		) -- 871
		__TS__SparseArrayPush( -- 871
			____array_59, -- 871
			{ -- 872
				tag = "mobile-feed-index-menu", -- 872
				icon = "files", -- 872
				text = zh and "作品目录" or "Game index", -- 872
				run = function() return openProjectIndex() end -- 872
			}, -- 872
			{ -- 873
				tag = "mobile-feed-import", -- 873
				icon = "plus", -- 873
				text = zh and "导入作品包" or "Import package", -- 873
				run = function() return openPackage("add", nil, true) end -- 873
			}, -- 873
			{tag = "mobile-engine-update", icon = "up", text = updateAvailable and (zh and "引擎更新" or "Engine update") or (zh and "检查更新" or "Check for updates"), run = openUpdate}, -- 874
			table.unpack(options.onSwitchMode and ({{tag = "mobile-ui-mode-switch", icon = "exit", text = zh and "退出 Go 模式" or "Exit Go mode", run = switchMode}}) or ({})) -- 875
		) -- 875
		local settingsActions = {__TS__SparseArraySpread(____array_59)} -- 869
		local onShutdown = options.onShutdown -- 877
		if canShutdown and onShutdown then -- 877
			settingsActions[#settingsActions + 1] = { -- 878
				tag = "mobile-engine-shutdown", -- 879
				icon = "close", -- 879
				text = zh and "关闭引擎" or "Quit engine", -- 879
				run = function() -- 879
					if isActive() and host.visible and HttpServer.wsConnectionCount == 0 then -- 879
						onShutdown() -- 880
					end -- 880
				end -- 879
			} -- 879
		end -- 879
		local settingsRowHeight = math.max( -- 883
			26, -- 883
			math.min( -- 883
				48, -- 883
				math.floor((usableHeight - 76) / #settingsActions) -- 883
			) -- 883
		) -- 883
		local settingsHeight = 12 + #settingsActions * settingsRowHeight -- 884
		local function feedInputBlocked() -- 887
			return isMobileLLMOpen() or updatePanel ~= nil or packagePanel ~= nil or managementOpen or syncConfirmation ~= nil or preparing or transitioning or settingsOpen or projectIndexOpen or createOpen -- 887
		end -- 887
		local ____toNode_126 = toNode -- 890
		local ____React_createElement_125 = React.createElement -- 890
		local ____array_124 = __TS__SparseArrayNew( -- 890
			"node", -- 890
			{ -- 890
				tag = "mobile-feed-scene", -- 890
				x = -width / 2, -- 890
				y = -height / 2, -- 890
				width = width, -- 890
				height = height, -- 890
				anchorX = 0, -- 890
				anchorY = 0, -- 890
				touchEnabled = true, -- 890
				onTapBegan = function() -- 890
					if feedInputBlocked() then -- 890
						return -- 901
					end -- 901
					cancelGuide() -- 902
					drag = Vec2.zero -- 903
					dragAxis = "none" -- 904
					dragSampleTime = App.runningTime -- 905
					dragVelocityX = 0 -- 906
					local ____opt_60 = cardRef.current -- 906
					if ____opt_60 ~= nil then -- 906
						____opt_60:stopAllActions() -- 907
					end -- 907
					local ____opt_62 = launchRef.current -- 907
					if ____opt_62 ~= nil then -- 907
						____opt_62:stopAllActions() -- 908
					end -- 908
					local ____opt_64 = slotRef.current -- 908
					if ____opt_64 ~= nil then -- 908
						____opt_64:stopAllActions() -- 909
					end -- 909
					local ____opt_66 = cableRef.current -- 909
					if ____opt_66 ~= nil then -- 909
						____opt_66:stopAllActions() -- 910
					end -- 910
					local ____opt_68 = launchRef.current -- 910
					dragStartX = (____opt_68 and ____opt_68.x or coverX + coverWidth / 2) - coverX - coverWidth / 2 -- 911
					local ____opt_70 = cardRef.current -- 911
					dragStartY = ____opt_70 and ____opt_70.y or 0 -- 912
					if indexRef.current then -- 912
						indexRef.current.opacity = 1 -- 913
					end -- 913
				end, -- 900
				onTapMoved = function(touch) -- 900
					if feedInputBlocked() then -- 900
						return -- 916
					end -- 916
					drag = drag:add(touch.delta) -- 917
					local elapsed = App.runningTime - dragSampleTime -- 918
					if elapsed > 0 then -- 918
						dragVelocityX = touch.delta.x / (elapsed * 1000) -- 919
					end -- 919
					dragSampleTime = App.runningTime -- 920
					if dragAxis == "none" and math.max( -- 920
						math.abs(drag.x), -- 921
						math.abs(drag.y) -- 921
					) >= 12 then -- 921
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 922
						if dragAxis == "vertical" then -- 922
							showNeighbors(true) -- 923
						end -- 923
						if dragAxis == "horizontal" and infoRef.current then -- 923
							infoRef.current:perform(Opacity(0.16, infoRef.current.opacity, 0.45)) -- 924
						end -- 924
					end -- 924
					if not preparing and not transitioning and cardRef.current then -- 924
						local offset = dragAxis == "vertical" and Vec2(0, drag.y + dragStartY) or Vec2.zero -- 927
						if dragAxis == "horizontal" and slotRef.current then -- 927
							local distance = drag.x + dragStartX / 0.3 -- 929
							local progress = math.max( -- 930
								0, -- 930
								math.min(1, -distance / 115) -- 930
							) -- 930
							slotRef.current.opacity = math.min(1, progress * 2) -- 931
							slotRef.current.x = left - 220 + progress * 190 -- 932
							if launchRef.current then -- 932
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 and -math.min(-distance * 0.3, 42) or math.min( -- 934
									distance * 0.3, -- 934
									42, -- 934
									math.max(0, width - 70 - coverX - coverWidth) -- 934
								)) -- 934
								launchRef.current.angle = App.reducedMotion and 0 or progress * 2 -- 935
								local ____launchRef_current_73 = launchRef.current -- 936
								local ____temp_72 = App.reducedMotion and 1 or 1 - progress * 0.075 -- 936
								launchRef.current.scaleY = ____temp_72 -- 936
								____launchRef_current_73.scaleX = ____temp_72 -- 936
								slotRef.current.y = launchRef.current.y - 140 -- 937
								local cable = cableRef.current -- 938
								if cable then -- 938
									local reach = math.max( -- 940
										0, -- 940
										math.min(1, distance / 115) -- 940
									) -- 940
									local edge = launchRef.current.x + launchRef.current.width / 2 -- 941
									cable.opacity = reach -- 942
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y) -- 943
								end -- 943
							end -- 943
						end -- 943
						cardRef.current.position = offset -- 947
					end -- 947
				end, -- 915
				onTapEnded = function() -- 915
					if feedInputBlocked() then -- 915
						return -- 951
					end -- 951
					local isTap = math.abs(drag.x) < 12 and math.abs(drag.y) < 12 -- 952
					if isTap and App.runningTime - lastTapTime < 0.3 then -- 952
						lastTapTime = -1 -- 954
						commit("remix") -- 955
						return -- 956
					end -- 956
					lastTapTime = isTap and App.runningTime or -1 -- 958
					local action = resolveFeedGesture( -- 959
						dragAxis == "horizontal" and drag.x or 0, -- 960
						dragAxis == "vertical" and drag.y or 0, -- 961
						usableWidth, -- 962
						usableHeight, -- 963
						false, -- 964
						App.runningTime - dragSampleTime < 0.08 and dragVelocityX or 0 -- 965
					) -- 965
					drag = Vec2.zero -- 967
					dragAxis = "none" -- 968
					if indexRef.current then -- 968
						indexRef.current.opacity = 1 -- 969
					end -- 969
					if action == "remix" then -- 969
						local cable = cableRef.current -- 971
						local card = launchRef.current -- 971
						local item = current() -- 971
						if cable and card and item and not item.webPlayUrl and not App.reducedMotion then -- 971
							transitioning = "remix" -- 973
							transitionRevision = transitionRevision + 1 -- 974
							local revision = transitionRevision -- 974
							local socket = Vec2(card.x + card.width / 2 - 4, card.y) -- 975
							cable:perform(Spawn( -- 976
								Move(0.24, cable.position, socket, Ease.OutCubic), -- 976
								Opacity(0.12, cable.opacity, 1) -- 976
							)) -- 976
							thread(function() -- 977
								sleep(0.24) -- 978
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 978
									return -- 979
								end -- 979
								App:vibrate(0.012) -- 980
								sleep(0.12) -- 981
								if not isActive() or not host.visible or transitionRevision ~= revision then -- 981
									return -- 982
								end -- 982
								transitioning = false -- 983
								render() -- 984
								activate("remix", item) -- 985
							end) -- 977
							return -- 987
						end -- 987
					end -- 987
					if action ~= "play" then -- 987
						local duration = App.reducedMotion and 0 or 0.23 -- 991
						local slot = slotRef.current -- 992
						local launch = launchRef.current -- 993
						local info = infoRef.current -- 994
						local cable = cableRef.current -- 995
						if cable then -- 995
							cable:perform(Spawn( -- 996
								Opacity(duration, cable.opacity, 0), -- 996
								Move( -- 996
									duration, -- 996
									cable.position, -- 996
									Vec2(width + 8, cable.y), -- 996
									Ease.OutCubic -- 996
								) -- 996
							)) -- 996
						end -- 996
						if slot then -- 996
							slot:perform(Spawn( -- 998
								Opacity(duration, slot.opacity, 0), -- 999
								Move( -- 999
									duration, -- 999
									slot.position, -- 999
									Vec2(left - 220, slot.y), -- 999
									Ease.OutCubic -- 999
								) -- 999
							)) -- 999
						end -- 999
						if launch then -- 999
							launch:perform(Spawn( -- 1002
								Move( -- 1004
									duration, -- 1004
									launch.position, -- 1004
									Vec2(coverX + coverWidth / 2, restCoverY), -- 1004
									Ease.OutCubic -- 1004
								), -- 1004
								Angle(duration, launch.angle, 0, Ease.OutCubic), -- 1005
								Scale(duration, launch.scaleX, 1, Ease.OutCubic) -- 1006
							)) -- 1006
						end -- 1006
						if info then -- 1006
							info:perform(Opacity(duration, info.opacity, 1)) -- 1009
						end -- 1009
					end -- 1009
					if action == "none" and cardRef.current then -- 1009
						local card = cardRef.current -- 1012
						showNeighbors(false) -- 1013
						if card.y ~= 0 then -- 1013
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 1014
						end -- 1014
					end -- 1014
					commit(action) -- 1016
				end, -- 950
				onMouseWheel = function(delta) -- 950
					if feedInputBlocked() then -- 950
						return -- 1019
					end -- 1019
					cancelGuide() -- 1020
					commit(delta.y > 0 and "previous" or "next") -- 1021
				end -- 1018
			}, -- 1018
			React.createElement(VerticalGradient, {width = width, height = height, topColor = goTheme.backgroundTop, bottomColor = goTheme.background}), -- 1018
			React.createElement( -- 1018
				"node", -- 1018
				{ -- 1018
					order = 1, -- 1018
					tag = "mobile-feed-slot", -- 1018
					ref = slotRef, -- 1018
					x = left - 220, -- 1018
					y = coverY + (coverHeight - 280) / 2, -- 1018
					opacity = 0 -- 1018
				}, -- 1018
				React.createElement(CartridgeSlot, {x = 0, y = 0}) -- 1018
			), -- 1018
			React.createElement( -- 1018
				"node", -- 1018
				{ -- 1018
					tag = "mobile-feed-remix-cable", -- 1018
					ref = cableRef, -- 1018
					x = width + 8, -- 1018
					y = coverY + coverHeight / 2, -- 1018
					opacity = 0, -- 1018
					order = 3 -- 1018
				}, -- 1018
				React.createElement(RoundedSurface, { -- 1018
					x = 0, -- 1018
					y = -32, -- 1018
					width = 16, -- 1018
					height = 64, -- 1018
					radius = 3, -- 1018
					fillColor = 4280695863, -- 1018
					borderWidth = goTheme.borderWidth, -- 1018
					borderColor = 4285895812 -- 1018
				}), -- 1018
				React.createElement( -- 1018
					"draw-node", -- 1018
					{onMount = function(board) -- 1018
						do -- 1018
							local pin = 0 -- 1031
							while pin < 8 do -- 1031
								local lane = pin - 3.5 -- 1032
								local y = lane * 7 -- 1033
								local endY = lane * 14 -- 1034
								local bend = 18 + (3.5 - math.abs(lane)) * 4 -- 1035
								local copper = Color(pin % 3 == 0 and goTheme.brand or 4287354288) -- 1036
								board:drawPolyline( -- 1037
									{ -- 1037
										Vec2(10, y), -- 1037
										Vec2(bend, y), -- 1037
										Vec2( -- 1037
											bend + math.abs(endY - y), -- 1037
											endY -- 1037
										), -- 1037
										Vec2(width + 8, endY) -- 1037
									}, -- 1037
									1.15, -- 1037
									copper, -- 1037
									false -- 1037
								) -- 1037
								board:drawSegment( -- 1038
									Vec2(-2, y), -- 1038
									Vec2(8, y), -- 1038
									1.9, -- 1038
									Color(goTheme.brand) -- 1038
								) -- 1038
								local via = Vec2( -- 1039
									bend + math.abs(endY - y), -- 1039
									endY -- 1039
								) -- 1039
								board:drawDot(via, 2.6, copper) -- 1040
								board:drawDot( -- 1041
									via, -- 1041
									1.1, -- 1041
									Color(goTheme.panel) -- 1041
								) -- 1041
								pin = pin + 1 -- 1031
							end -- 1031
						end -- 1031
					end} -- 1030
				) -- 1030
			) -- 1030
		) -- 1030
		local ____React_createElement_120 = React.createElement -- 1030
		local ____array_119 = __TS__SparseArrayNew( -- 1030
			"node", -- 1030
			{visible = not projectIndexOpen or quickFilter, order = 2}, -- 1030
			React.createElement( -- 1030
				"node", -- 1030
				{ -- 1030
					order = 100, -- 1030
					width = width, -- 1030
					height = height, -- 1030
					anchorX = 0, -- 1030
					anchorY = 0, -- 1030
					touchEnabled = true, -- 1030
					swallowTouches = false, -- 1030
					onTapFilter = function(touch) -- 1030
						touch.enabled = false -- 1055
						cancelGuide() -- 1056
					end -- 1054
				} -- 1054
			) -- 1054
		) -- 1054
		local ____createOpen_91 -- 1059
		if createOpen then -- 1059
			____createOpen_91 = nil -- 1059
		else -- 1059
			local ____temp_90 -- 1059
			if item ~= nil then -- 1059
				local ____React_createElement_89 = React.createElement -- 1059
				local ____temp_88 = { -- 1059
					width = width, -- 1059
					height = height, -- 1059
					anchorX = 0, -- 1059
					anchorY = 0, -- 1059
					stencil = React.createElement(RoundedStencil, {width = width, height = bottom + usableHeight - headerHeight, radius = 0}) -- 1059
				} -- 1059
				local ____React_createElement_87 = React.createElement -- 1059
				local ____temp_85 = {tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id} -- 1059
				local ____TS__ArrayMap_result_86 = __TS__ArrayMap( -- 1068
					pages, -- 1068
					function(____, page) -- 1068
						local entry = data[page.index + 1] -- 1069
						local activePage = page.offset == 0 -- 1070
						if not activePage then -- 1070
							return React.createElement( -- 1071
								"node", -- 1071
								{ -- 1071
									y = -page.offset * usableHeight, -- 1071
									visible = false, -- 1071
									onMount = function(node) -- 1071
										neighborPages[#neighborPages + 1] = node -- 1072
									end -- 1072
								}, -- 1072
								React.createElement(Cartridge, { -- 1072
									entry = entry, -- 1072
									x = coverX, -- 1072
									y = coverY, -- 1072
									width = coverWidth, -- 1072
									height = coverHeight -- 1072
								}) -- 1072
							) -- 1072
						end -- 1072
						local displayTitle = projectDisplayName(entry.workDir, entry.title) -- 1076
						local authorRef = reference() -- 1077
						local ____React_createElement_83 = React.createElement -- 1077
						local ____React_createElement_result_82 = React.createElement( -- 1077
							"clip-node", -- 1077
							{stencil = React.createElement( -- 1077
								"node", -- 1077
								{ref = activePage and mouthMask or nil}, -- 1077
								React.createElement(RoundedStencil, {width = width, height = height, radius = 0}) -- 1077
							)}, -- 1077
							React.createElement( -- 1077
								"node", -- 1077
								{ -- 1077
									tag = activePage and "mobile-feed-cartridge" or nil, -- 1077
									ref = activePage and launchRef or nil, -- 1077
									x = coverX + coverWidth / 2, -- 1077
									y = coverY + coverHeight / 2, -- 1077
									width = coverWidth, -- 1077
									height = coverHeight, -- 1077
									anchorX = 0.5, -- 1077
									anchorY = 0.5 -- 1077
								}, -- 1077
								React.createElement(Cartridge, { -- 1077
									entry = entry, -- 1077
									x = 0, -- 1077
									y = 0, -- 1077
									width = coverWidth, -- 1077
									height = coverHeight -- 1077
								}) -- 1077
							) -- 1077
						) -- 1077
						local ____temp_74 -- 1094
						if #data > 0 then -- 1094
							____temp_74 = React.createElement( -- 1094
								"node", -- 1094
								{ -- 1094
									tag = activePage and "mobile-feed-index" or nil, -- 1094
									ref = activePage and indexRef or nil, -- 1094
									x = coverX + coverWidth / 2 - 40, -- 1094
									y = horizontal and coverY - indexSpace or infoTop + 28, -- 1094
									width = 80, -- 1094
									height = 24, -- 1094
									anchorX = 0, -- 1094
									anchorY = 0, -- 1094
									touchEnabled = activePage, -- 1094
									swallowTouches = true, -- 1094
									onMount = pressFeedback, -- 1094
									onTapped = function() return openProjectIndex() end -- 1094
								}, -- 1094
								React.createElement( -- 1094
									"label", -- 1094
									{ -- 1094
										x = 40, -- 1094
										y = 12, -- 1094
										fontName = fontName, -- 1094
										fontSize = 10, -- 1094
										text = ((((page.index + 1 < 10 and "0" or "") .. tostring(page.index + 1)) .. "  /  ") .. (#data < 10 and "0" or "")) .. tostring(#data), -- 1094
										color3 = goTheme.muted -- 1094
									} -- 1094
								) -- 1094
							) -- 1094
						else -- 1094
							____temp_74 = nil -- 1118
						end -- 1118
						local ____React_createElement_81 = React.createElement -- 1118
						local ____array_80 = __TS__SparseArrayNew( -- 1118
							"node", -- 1118
							{ref = activePage and infoRef or nil}, -- 1118
							React.createElement( -- 1118
								"label", -- 1118
								{ -- 1118
									tag = activePage and "mobile-feed-current-title" or nil, -- 1118
									x = infoX, -- 1118
									y = infoTop, -- 1118
									anchorX = 0, -- 1118
									fontName = goTheme.headingFont, -- 1118
									fontSize = math.floor((compact and 22 or 25) * mobileFontScale), -- 1118
									text = conciseDescription( -- 1118
										displayTitle, -- 1127
										math.floor(infoWidth / 24) -- 1127
									), -- 1127
									textWidth = -1, -- 1127
									color3 = goTheme.text, -- 1127
									alignment = "Left" -- 1127
								} -- 1127
							), -- 1127
							React.createElement( -- 1127
								Description, -- 1132
								{ -- 1132
									text = entry.description or "", -- 1132
									x = infoX, -- 1132
									y = descriptionY, -- 1132
									width = infoWidth, -- 1132
									active = activePage, -- 1132
									onExpand = function(expanded, extraHeight) -- 1132
										if not activePage then -- 1132
											return -- 1139
										end -- 1139
										local offset = expanded and extraHeight or 0 -- 1140
										local duration = App.reducedMotion and 0 or 0.26 -- 1141
										local info = infoRef.current -- 1142
										local author = authorRef.current -- 1143
										local count = indexRef.current -- 1144
										local cart = launchRef.current -- 1145
										if info then -- 1145
											info:perform(Move( -- 1146
												duration, -- 1146
												info.position, -- 1146
												Vec2(0, offset), -- 1146
												Ease.OutCubic -- 1146
											)) -- 1146
										end -- 1146
										if author then -- 1146
											author:perform(Move( -- 1148
												duration, -- 1150
												author.position, -- 1151
												Vec2(infoX, (horizontal and infoTop - 110 or actionsY) - offset), -- 1152
												Ease.OutCubic -- 1153
											)) -- 1153
										end -- 1153
										if not horizontal then -- 1153
											restCoverY = coverY + coverHeight / 2 + offset -- 1157
											if cart then -- 1157
												cart:perform(Move( -- 1158
													duration, -- 1158
													cart.position, -- 1158
													Vec2(cart.x, restCoverY), -- 1158
													Ease.OutCubic -- 1158
												)) -- 1158
											end -- 1158
											if count then -- 1158
												count:perform(Move( -- 1159
													duration, -- 1159
													count.position, -- 1159
													Vec2(count.x, infoTop + 28 + offset), -- 1159
													Ease.OutCubic -- 1159
												)) -- 1159
											end -- 1159
										end -- 1159
									end -- 1138
								} -- 1138
							) -- 1138
						) -- 1138
						local ____React_createElement_79 = React.createElement -- 1138
						local ____temp_78 = {ref = authorRef, x = infoX, y = horizontal and infoTop - 110 or actionsY} -- 1138
						local ____temp_75 -- 1164
						if not canManage and infoWidth - actionWidth * 2 >= 62 and (entry.kind == "local" or entry.author ~= nil) then -- 1164
							____temp_75 = React.createElement( -- 1164
								"node", -- 1164
								nil, -- 1164
								React.createElement( -- 1164
									"draw-node", -- 1164
									{x = 13, y = 22}, -- 1164
									React.createElement("dot-shape", {radius = 13, color = entry.kind == "local" and 4282558366 or 4292848240}) -- 1164
								), -- 1164
								React.createElement("label", { -- 1164
									x = 13, -- 1164
									y = 22, -- 1164
									fontName = fontName, -- 1164
									fontSize = 13, -- 1164
									text = entry.kind == "local" and (zh and "我" or "Me") or "D", -- 1164
									color3 = 16777215 -- 1164
								}), -- 1164
								React.createElement( -- 1164
									"label", -- 1164
									{ -- 1164
										x = 36, -- 1164
										y = 22, -- 1164
										anchorX = 0, -- 1164
										fontName = fontName, -- 1164
										fontSize = 14, -- 1164
										text = conciseDescription( -- 1164
											entry.author or (entry.kind == "local" and (zh and "我" or "Me") or ""), -- 1172
											math.floor((infoWidth - actionWidth * 2 - 48) / 10) -- 1172
										), -- 1172
										color3 = goTheme.text, -- 1172
										alignment = "Left" -- 1172
									} -- 1172
								) -- 1172
							) -- 1172
						else -- 1172
							____temp_75 = nil -- 1175
						end -- 1175
						local ____temp_76 -- 1176
						if activePage and canManage then -- 1176
							____temp_76 = React.createElement(MobileButton, { -- 1176
								tag = "mobile-feed-manage", -- 1176
								x = infoWidth - 3 * actionWidth - 2 * actionGap, -- 1176
								y = 0, -- 1176
								width = actionWidth, -- 1176
								height = actionHeight, -- 1176
								fontSize = actionFontSize, -- 1176
								text = zh and "管理" or "Manage", -- 1176
								disabled = preparing or transitioning ~= false, -- 1176
								onTapped = openManagement -- 1176
							}) -- 1176
						else -- 1176
							____temp_76 = nil -- 1180
						end -- 1180
						local ____temp_77 -- 1181
						if not entry.importOnly and (not entry.webPlayUrl or entry.sourceUrl) then -- 1181
							____temp_77 = React.createElement( -- 1181
								MobileButton, -- 1182
								{ -- 1182
									tag = activePage and "mobile-feed-remix" or nil, -- 1182
									x = infoWidth - 2 * actionWidth - actionGap, -- 1182
									y = 0, -- 1182
									width = actionWidth, -- 1182
									height = actionHeight, -- 1182
									fontSize = actionFontSize, -- 1182
									text = entry.webPlayUrl and (zh and "源码" or "Source") or (entry.kind == "local" and (zh and "开发" or "Edit") or "Remix"), -- 1182
									disabled = not activePage or preparing or transitioning ~= false, -- 1182
									onTapped = function() return commit("remix") end -- 1182
								} -- 1182
							) -- 1182
						else -- 1182
							____temp_77 = nil -- 1193
						end -- 1193
						__TS__SparseArrayPush( -- 1193
							____array_80, -- 1193
							____React_createElement_79( -- 1193
								"node", -- 1193
								____temp_78, -- 1193
								____temp_75, -- 1193
								____temp_76, -- 1193
								____temp_77, -- 1193
								React.createElement( -- 1193
									MobileButton, -- 1194
									{ -- 1194
										tag = activePage and (entry.importOnly and "mobile-feed-download" or "mobile-feed-play") or nil, -- 1194
										x = infoWidth - actionWidth, -- 1194
										y = 0, -- 1194
										width = actionWidth, -- 1194
										height = actionHeight, -- 1194
										fontSize = actionFontSize, -- 1194
										text = entry.importOnly and (entry.installed and (zh and "已下载" or "Downloaded") or (zh and "下载" or "Download")) or (entry.webPlayUrl and (zh and "在线试玩" or (actionWidth < 95 and "Play" or "Play online")) or (zh and "试玩" or "Play")), -- 1194
										primary = true, -- 1194
										disabled = not activePage or preparing or transitioning ~= false or entry.importOnly == true and entry.installed == true, -- 1194
										onTapped = function() return commit("play") end -- 1194
									} -- 1194
								) -- 1194
							) -- 1194
						) -- 1194
						return ____React_createElement_83( -- 1078
							"node", -- 1078
							nil, -- 1078
							____React_createElement_result_82, -- 1078
							____temp_74, -- 1078
							____React_createElement_81(__TS__SparseArraySpread(____array_80)) -- 1078
						) -- 1078
					end -- 1068
				) -- 1068
				local ____temp_84 -- 1213
				if prepareStatus ~= "" or item.launchError or gamepadUsed then -- 1213
					____temp_84 = React.createElement("label", { -- 1213
						x = infoX, -- 1213
						y = gestureHintY, -- 1213
						anchorX = 0, -- 1213
						fontName = fontName, -- 1213
						fontSize = 11, -- 1213
						text = item.launchError or (prepareStatus ~= "" and prepareStatus or (zh and (showFilter and "Y 筛选 · L2/R2 翻卡" or "方向键选择 · L2/R2 翻卡") or (showFilter and "Y: Filter · L2/R2: Browse" or "D-pad: Select · L2/R2: Browse"))), -- 1213
						textWidth = infoWidth, -- 1213
						alignment = "Left", -- 1213
						color3 = goTheme.muted -- 1213
					}) -- 1213
				else -- 1213
					____temp_84 = nil -- 1232
				end -- 1232
				____temp_90 = ____React_createElement_89( -- 1059
					"clip-node", -- 1059
					____temp_88, -- 1059
					____React_createElement_87("node", ____temp_85, ____TS__ArrayMap_result_86, ____temp_84) -- 1059
				) -- 1059
			else -- 1059
				____temp_90 = React.createElement( -- 1235
					"node", -- 1235
					nil, -- 1235
					React.createElement("label", { -- 1235
						x = left + usableWidth / 2, -- 1235
						y = bottom + usableHeight / 2 + 20, -- 1235
						fontName = fontName, -- 1235
						fontSize = 22, -- 1235
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 1235
						color3 = goTheme.text -- 1235
					}), -- 1235
					React.createElement("label", { -- 1235
						x = left + usableWidth / 2, -- 1235
						y = bottom + usableHeight / 2 - 28, -- 1235
						fontName = fontName, -- 1235
						fontSize = 14, -- 1235
						text = tab == "discover" and discoverError ~= "" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 1235
						textWidth = usableWidth - 48, -- 1235
						color3 = tab == "discover" and discoverError ~= "" and goTheme.danger or goTheme.muted -- 1235
					}) -- 1235
				) -- 1235
			end -- 1235
			____createOpen_91 = ____temp_90 -- 1059
		end -- 1059
		__TS__SparseArrayPush(____array_119, ____createOpen_91) -- 1059
		local ____temp_92 -- 1256
		if not createOpen and item == nil and tab == "local" then -- 1256
			____temp_92 = React.createElement( -- 1256
				"node", -- 1256
				nil, -- 1256
				React.createElement(MobileButton, { -- 1256
					tag = "mobile-empty-new", -- 1256
					x = left + 20, -- 1256
					y = bottom + 24, -- 1256
					width = (usableWidth - 52) / 2, -- 1256
					text = zh and "新建作品" or "New game", -- 1256
					onTapped = openCreate -- 1256
				}), -- 1256
				React.createElement( -- 1256
					MobileButton, -- 1266
					{ -- 1266
						tag = "mobile-empty-import", -- 1266
						x = left + 32 + (usableWidth - 52) / 2, -- 1266
						y = bottom + 24, -- 1266
						width = (usableWidth - 52) / 2, -- 1266
						text = zh and "导入作品包" or "Import package", -- 1266
						fontSize = 15, -- 1266
						primary = true, -- 1266
						onTapped = function() return openPackage("add", nil, true) end -- 1266
					} -- 1266
				) -- 1266
			) -- 1266
		else -- 1266
			____temp_92 = nil -- 1277
		end -- 1277
		__TS__SparseArrayPush(____array_119, ____temp_92) -- 1277
		local ____temp_93 -- 1278
		if item == nil and tab == "discover" and syncDiscover then -- 1278
			____temp_93 = React.createElement( -- 1278
				MobileButton, -- 1279
				{ -- 1279
					tag = "mobile-feed-empty-index", -- 1279
					x = left + (usableWidth - 160) / 2, -- 1279
					y = bottom + 24, -- 1279
					width = 160, -- 1279
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 1279
					onTapped = function() -- 1279
						if discoverError ~= "" then -- 1279
							refreshDiscover(true) -- 1285
						else -- 1285
							openProjectIndex() -- 1285
						end -- 1285
					end -- 1285
				} -- 1285
			) -- 1285
		else -- 1285
			____temp_93 = nil -- 1287
		end -- 1287
		__TS__SparseArrayPush(____array_119, ____temp_93) -- 1287
		local ____React_createElement_98 = React.createElement -- 1287
		local ____array_97 = __TS__SparseArrayNew( -- 1287
			"node", -- 1287
			{tag = "mobile-feed-header", ref = headerRef, order = headerRenderOrder}, -- 1287
			React.createElement(RoundedSurface, { -- 1287
				x = 0, -- 1287
				y = bottom + usableHeight - headerHeight, -- 1287
				width = width, -- 1287
				height = height - bottom - usableHeight + headerHeight, -- 1287
				radius = 0, -- 1287
				fillColor = goTheme.backgroundTop -- 1287
			}), -- 1287
			React.createElement( -- 1287
				"node", -- 1287
				{ -- 1287
					tag = "mobile-feed-scene-toggle", -- 1287
					x = left + 20, -- 1287
					y = bottom + usableHeight - 58, -- 1287
					width = showFilter and (zh and 108 or 140) or 140, -- 1287
					height = 40, -- 1287
					anchorX = 0, -- 1287
					anchorY = 0, -- 1287
					touchEnabled = not preparing and not transitioning, -- 1287
					swallowTouches = true, -- 1287
					onMount = pressFeedback, -- 1287
					onTapped = function() -- 1287
						____local = getLocalEntries() -- 1309
						setTab(tab == "local" and "discover" or "local") -- 1310
					end -- 1308
				}, -- 1308
				React.createElement( -- 1308
					"node", -- 1308
					{ref = swapRef, x = 8, y = 20}, -- 1308
					React.createElement(GoIcon, { -- 1308
						name = "swap", -- 1308
						x = -8, -- 1308
						y = -8, -- 1308
						size = 16, -- 1308
						color = goTheme.brand -- 1308
					}) -- 1308
				), -- 1308
				React.createElement("label", { -- 1308
					x = 27, -- 1308
					y = 20, -- 1308
					anchorX = 0, -- 1308
					fontName = goTheme.headingFont, -- 1308
					fontSize = 17, -- 1308
					text = tab == "local" and (zh and "本地" or "Local") or (zh and "发现" or "Discover"), -- 1308
					color3 = goTheme.text, -- 1308
					alignment = "Left" -- 1308
				}), -- 1308
				React.createElement("label", { -- 1308
					x = zh and 76 or 104, -- 1308
					y = 20, -- 1308
					anchorX = 0, -- 1308
					fontName = fontName, -- 1308
					fontSize = 11, -- 1308
					text = tab == "local" and (zh and "发现" or "Discover") or (zh and "本地" or "Local"), -- 1308
					color3 = goTheme.muted, -- 1308
					alignment = "Left" -- 1308
				}) -- 1308
			) -- 1308
		) -- 1308
		local ____showFilter_94 -- 1337
		if showFilter then -- 1337
			____showFilter_94 = React.createElement( -- 1337
				"custom-node", -- 1337
				{ -- 1337
					tag = "mobile-feed-filter", -- 1337
					x = left + usableWidth - 64 - (options.createProject and (compactCreate and 48 or 86) or 0) - (compactFilter and 48 or 100), -- 1337
					y = bottom + usableHeight - 59, -- 1337
					width = compactFilter and 48 or 100, -- 1337
					height = 42, -- 1337
					onCreate = function() return createFilterButton( -- 1337
						"mobile-feed-filter", -- 1341
						filterTags, -- 1341
						zh, -- 1341
						compactFilter, -- 1341
						function() return openProjectIndex(true) end -- 1341
					) end -- 1341
				} -- 1341
			) -- 1341
		else -- 1341
			____showFilter_94 = nil -- 1342
		end -- 1342
		__TS__SparseArrayPush(____array_97, ____showFilter_94) -- 1342
		local ____temp_96 -- 1343
		if options.createProject and compactCreate then -- 1343
			____temp_96 = React.createElement(MobileButton, { -- 1343
				tag = "mobile-feed-create", -- 1343
				x = left + usableWidth - 102, -- 1343
				y = bottom + usableHeight - 54, -- 1343
				width = 38, -- 1343
				height = 32, -- 1343
				icon = "plus", -- 1343
				text = "", -- 1343
				onTapped = openCreate -- 1343
			}) -- 1343
		else -- 1343
			local ____options_createProject_95 -- 1346
			if options.createProject then -- 1346
				____options_createProject_95 = React.createElement(MobileNewButton, { -- 1346
					tag = "mobile-feed-create", -- 1346
					x = left + usableWidth - 140, -- 1346
					y = bottom + usableHeight - 54, -- 1346
					text = zh and "制造" or "Create", -- 1346
					onTapped = openCreate -- 1346
				}) -- 1346
			else -- 1346
				____options_createProject_95 = nil -- 1354
			end -- 1354
			____temp_96 = ____options_createProject_95 -- 1346
		end -- 1346
		__TS__SparseArrayPush( -- 1346
			____array_97, -- 1346
			____temp_96, -- 1346
			React.createElement( -- 1346
				"node", -- 1346
				{ -- 1346
					onMount = pressFeedback, -- 1346
					tag = "mobile-feed-settings", -- 1346
					x = left + usableWidth - 52, -- 1346
					y = bottom + usableHeight - 56, -- 1346
					width = 36, -- 1346
					height = 36, -- 1346
					anchorX = 0, -- 1346
					anchorY = 0, -- 1346
					touchEnabled = not preparing and not transitioning, -- 1346
					swallowTouches = true, -- 1346
					onTapped = function() -- 1346
						cancelGuide() -- 1367
						if settingsOpen then -- 1367
							closeSettings() -- 1368
						else -- 1368
							openSettings() -- 1369
						end -- 1369
					end -- 1366
				}, -- 1366
				React.createElement( -- 1366
					"node", -- 1366
					{ref = gearRef, x = 18, y = 18}, -- 1366
					React.createElement(GoIcon, {name = "settings", x = -10, y = -10, size = 20}) -- 1366
				) -- 1366
			) -- 1366
		) -- 1366
		__TS__SparseArrayPush( -- 1366
			____array_119, -- 1366
			____React_createElement_98(__TS__SparseArraySpread(____array_97)) -- 1366
		) -- 1366
		local ____temp_100 -- 1382
		if managementOpen and not deleteConfirmation and canManage and item then -- 1382
			____temp_100 = (function() -- 1382
				local menuWidth = math.min(208, infoWidth) -- 1383
				local ____array_99 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 1383
					tag = "mobile-feed-share", -- 1385
					text = zh and "分享作品" or "Share game", -- 1385
					action = function() -- 1385
						closeManagement() -- 1385
						openPackage("share") -- 1385
					end -- 1385
				}}) or ({}))) -- 1385
				__TS__SparseArrayPush( -- 1385
					____array_99, -- 1385
					table.unpack(canSync and ({{ -- 1386
						tag = "mobile-feed-sync", -- 1386
						text = zh and "同步上游" or "Sync upstream", -- 1386
						action = function() -- 1386
							managementOpen = false -- 1386
							synchronize(item, false) -- 1386
						end -- 1386
					}}) or ({})) -- 1386
				) -- 1386
				local actions = {__TS__SparseArraySpread(____array_99)} -- 1384
				if canDelete then -- 1384
					actions[#actions + 1] = { -- 1388
						tag = "mobile-feed-delete", -- 1388
						text = zh and "删除作品" or "Delete game", -- 1388
						action = function() -- 1389
							deleteConfirmation = item -- 1389
							render() -- 1389
						end -- 1389
					} -- 1389
				end -- 1389
				local menuPadding = 12 -- 1390
				local actionGap = 8 -- 1391
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 1392
				return React.createElement( -- 1393
					"node", -- 1393
					{ -- 1393
						tag = "mobile-feed-management-menu", -- 1393
						order = 1500, -- 1393
						renderOrder = 1500, -- 1393
						renderGroup = true, -- 1393
						width = width, -- 1393
						height = height, -- 1393
						anchorX = 0, -- 1393
						anchorY = 0, -- 1393
						touchEnabled = true, -- 1393
						swallowTouches = true, -- 1393
						onTapped = closeManagement -- 1393
					}, -- 1393
					React.createElement( -- 1393
						"draw-node", -- 1393
						{x = width / 2, y = height / 2}, -- 1393
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 1393
					), -- 1393
					React.createElement( -- 1393
						"node", -- 1393
						{ -- 1393
							x = infoX + infoWidth - menuWidth, -- 1393
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 1393
							width = menuWidth, -- 1393
							height = menuHeight, -- 1393
							anchorX = 0, -- 1393
							anchorY = 0, -- 1393
							touchEnabled = true, -- 1393
							swallowTouches = true -- 1393
						}, -- 1393
						React.createElement( -- 1393
							"draw-node", -- 1393
							{renderOrder = 1}, -- 1393
							React.createElement( -- 1393
								"polygon-shape", -- 1393
								{ -- 1393
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 1393
									fillColor = colors.panelRaised, -- 1393
									borderWidth = goTheme.borderWidth / 2, -- 1393
									borderColor = colors.border -- 1393
								} -- 1393
							) -- 1393
						), -- 1393
						__TS__ArrayMap( -- 1399
							actions, -- 1399
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 1399
								key = action.tag, -- 1399
								tag = action.tag, -- 1399
								x = menuPadding, -- 1399
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 1399
								width = menuWidth - menuPadding * 2, -- 1399
								text = action.text, -- 1399
								fontSize = 15, -- 1399
								danger = action.tag == "mobile-feed-delete", -- 1399
								onTapped = action.action -- 1399
							}) end -- 1399
						) -- 1399
					) -- 1399
				) -- 1399
			end)() -- 1382
		else -- 1382
			____temp_100 = nil -- 1404
		end -- 1404
		__TS__SparseArrayPush(____array_119, ____temp_100) -- 1404
		local ____temp_101 -- 1405
		if deleteConfirmation and managementOpen then -- 1405
			____temp_101 = (function() -- 1405
				local panelWidth = math.min(400, usableWidth - 24) -- 1406
				local panelHeight = 166 -- 1407
				local buttonWidth = (panelWidth - 52) / 2 -- 1408
				return React.createElement( -- 1409
					"node", -- 1409
					{ -- 1409
						tag = "mobile-feed-delete-confirmation", -- 1409
						order = 2000, -- 1409
						renderOrder = 2000, -- 1409
						renderGroup = true, -- 1409
						width = width, -- 1409
						height = height, -- 1409
						anchorX = 0, -- 1409
						anchorY = 0, -- 1409
						touchEnabled = true, -- 1409
						swallowTouches = true, -- 1409
						onTapped = function() -- 1409
						end -- 1410
					}, -- 1410
					React.createElement( -- 1410
						"draw-node", -- 1410
						nil, -- 1410
						React.createElement("rect-shape", { -- 1410
							centerX = width / 2, -- 1410
							centerY = height / 2, -- 1410
							width = width, -- 1410
							height = height, -- 1410
							fillColor = 3490318859 -- 1410
						}) -- 1410
					), -- 1410
					React.createElement( -- 1410
						"node", -- 1410
						{x = left + (usableWidth - panelWidth) / 2, y = bottom + (usableHeight - panelHeight) / 2, anchorX = 0, anchorY = 0}, -- 1410
						React.createElement(RoundedSurface, { -- 1410
							width = panelWidth, -- 1410
							height = panelHeight, -- 1410
							radius = 16, -- 1410
							fillColor = goTheme.panel, -- 1410
							renderOrder = 1 -- 1410
						}), -- 1410
						React.createElement("label", { -- 1410
							x = 20, -- 1410
							y = 128, -- 1410
							anchorX = 0, -- 1410
							fontName = fontName, -- 1410
							fontSize = 19, -- 1410
							color3 = goTheme.text, -- 1410
							text = zh and "删除本地作品？" or "Delete local game?", -- 1410
							renderOrder = 2 -- 1410
						}), -- 1410
						React.createElement( -- 1410
							"label", -- 1410
							{ -- 1410
								x = 20, -- 1410
								y = 94, -- 1410
								anchorX = 0, -- 1410
								fontName = fontName, -- 1410
								fontSize = 14, -- 1410
								textWidth = panelWidth - 40, -- 1410
								color3 = deleteFailed and goTheme.danger or goTheme.muted, -- 1410
								text = deleteFailed and (zh and "删除失败，请重试。" or "Could not delete the game. Try again.") or conciseDescription(deleteConfirmation.title, 48), -- 1410
								renderOrder = 2 -- 1410
							} -- 1410
						), -- 1410
						React.createElement(OverlayActionButton, { -- 1410
							tag = "mobile-feed-delete-cancel", -- 1410
							x = 20, -- 1410
							width = buttonWidth, -- 1410
							text = zh and "取消" or "Cancel", -- 1410
							onTapped = cancelDelete -- 1410
						}), -- 1410
						React.createElement(OverlayActionButton, { -- 1410
							tag = "mobile-feed-delete-accept", -- 1410
							x = 32 + buttonWidth, -- 1410
							width = buttonWidth, -- 1410
							text = zh and "删除" or "Delete", -- 1410
							danger = true, -- 1410
							onTapped = confirmDelete -- 1410
						}) -- 1410
					) -- 1410
				) -- 1410
			end)() -- 1405
		else -- 1405
			____temp_101 = nil -- 1425
		end -- 1425
		__TS__SparseArrayPush(____array_119, ____temp_101) -- 1425
		local ____syncConfirmation_102 -- 1426
		if syncConfirmation then -- 1426
			____syncConfirmation_102 = React.createElement( -- 1426
				"node", -- 1426
				{ -- 1426
					tag = "mobile-feed-sync-confirmation", -- 1426
					order = 2000, -- 1426
					renderOrder = 2000, -- 1426
					renderGroup = true, -- 1426
					width = width, -- 1426
					height = height, -- 1426
					anchorX = 0, -- 1426
					anchorY = 0, -- 1426
					touchEnabled = true, -- 1426
					swallowTouches = true, -- 1426
					onTapped = function() -- 1426
					end -- 1427
				}, -- 1427
				React.createElement( -- 1427
					"draw-node", -- 1427
					nil, -- 1427
					React.createElement("rect-shape", { -- 1427
						centerX = width / 2, -- 1427
						centerY = height / 2, -- 1427
						width = width, -- 1427
						height = height, -- 1427
						fillColor = 3490318859 -- 1427
					}) -- 1427
				), -- 1427
				React.createElement( -- 1427
					"node", -- 1427
					{ -- 1427
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 1427
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 1427
						width = math.min(440, usableWidth - 24), -- 1427
						height = math.min(310, usableHeight - 24), -- 1427
						anchorX = 0, -- 1427
						anchorY = 0 -- 1427
					}, -- 1427
					React.createElement( -- 1427
						"draw-node", -- 1427
						{renderOrder = 1}, -- 1427
						React.createElement( -- 1427
							"polygon-shape", -- 1427
							{ -- 1427
								verts = roundedRectVerts( -- 1427
									math.min(440, usableWidth - 24), -- 1431
									math.min(310, usableHeight - 24), -- 1431
									24 -- 1431
								), -- 1431
								fillColor = goTheme.panel, -- 1431
								borderWidth = goTheme.borderWidth / 2, -- 1431
								borderColor = goTheme.border -- 1431
							} -- 1431
						) -- 1431
					), -- 1431
					React.createElement( -- 1431
						"label", -- 1431
						{ -- 1431
							x = 20, -- 1431
							y = math.min(310, usableHeight - 24) - 32, -- 1431
							anchorX = 0, -- 1431
							fontName = fontName, -- 1431
							fontSize = 20, -- 1431
							color3 = goTheme.text, -- 1431
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 1431
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1431
							alignment = "Left", -- 1431
							renderOrder = 2 -- 1431
						} -- 1431
					), -- 1431
					React.createElement( -- 1431
						"label", -- 1431
						{ -- 1431
							x = 20, -- 1431
							y = math.min(310, usableHeight - 24) - 82, -- 1431
							anchorX = 0, -- 1431
							fontName = fontName, -- 1431
							fontSize = 13, -- 1431
							color3 = goTheme.muted, -- 1431
							text = conciseDescription(syncFailure, 90), -- 1431
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1431
							alignment = "Left", -- 1431
							renderOrder = 2 -- 1431
						} -- 1431
					), -- 1431
					React.createElement( -- 1431
						"label", -- 1431
						{ -- 1431
							x = 20, -- 1431
							y = math.min(310, usableHeight - 24) - 158, -- 1431
							anchorX = 0, -- 1431
							fontName = fontName, -- 1431
							fontSize = 14, -- 1431
							color3 = goTheme.danger, -- 1431
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 1431
							textWidth = math.min(440, usableWidth - 24) - 40, -- 1431
							alignment = "Left", -- 1431
							renderOrder = 2 -- 1431
						} -- 1431
					), -- 1431
					React.createElement( -- 1431
						OverlayActionButton, -- 1440
						{ -- 1440
							tag = "mobile-feed-sync-cancel", -- 1440
							x = 20, -- 1440
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1440
							text = zh and "保留本地" or "Keep local", -- 1440
							onTapped = dismissSyncConfirmation -- 1440
						} -- 1440
					), -- 1440
					React.createElement( -- 1440
						OverlayActionButton, -- 1442
						{ -- 1442
							tag = "mobile-feed-sync-force", -- 1442
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 1442
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 1442
							text = zh and "强制同步" or "Force sync", -- 1442
							danger = true, -- 1442
							onTapped = function() -- 1442
								if syncConfirmation then -- 1442
									synchronize(syncConfirmation, true) -- 1443
								end -- 1443
							end -- 1443
						} -- 1443
					) -- 1443
				) -- 1443
			) -- 1443
		else -- 1443
			____syncConfirmation_102 = nil -- 1445
		end -- 1445
		__TS__SparseArrayPush(____array_119, ____syncConfirmation_102) -- 1445
		local ____preparing_110 -- 1446
		if preparing then -- 1446
			local ____React_createElement_109 = React.createElement -- 1446
			local ____array_108 = __TS__SparseArrayNew( -- 1446
				"node", -- 1446
				{ -- 1446
					tag = "mobile-feed-download", -- 1446
					order = 2000, -- 1446
					width = width, -- 1446
					height = height, -- 1446
					anchorX = 0, -- 1446
					anchorY = 0, -- 1446
					touchEnabled = true, -- 1446
					swallowTouches = true -- 1446
				}, -- 1446
				React.createElement(RoundedSurface, {width = width, height = height, radius = 0, fillColor = goTheme.background}), -- 1446
				React.createElement(DoraMascot, {x = width / 2, y = height / 2 + 64, size = 58, state = "idle"}), -- 1446
				React.createElement("label", { -- 1446
					x = width / 2, -- 1446
					y = height / 2 + 12, -- 1446
					fontName = fontName, -- 1446
					fontSize = 16, -- 1446
					text = synchronizing and (zh and "正在同步" or "Synchronizing") or (prepareProgress >= 1 and (zh and "下载完成，正在打开…" or "Downloaded. Opening…") or (zh and "正在下载" or "Downloading")), -- 1446
					color3 = goTheme.text -- 1446
				}) -- 1446
			) -- 1446
			local ____React_createElement_106 = React.createElement -- 1446
			local ____temp_104 = {tag = "mobile-feed-download-track"} -- 1446
			local ____React_createElement_result_105 = React.createElement(RoundedSurface, { -- 1446
				x = width / 2 - 100, -- 1446
				y = height / 2 - 24, -- 1446
				width = 200, -- 1446
				height = 5, -- 1446
				radius = 2.5, -- 1446
				fillColor = goTheme.border -- 1446
			}) -- 1446
			local ____temp_103 -- 1468
			if prepareProgress > 0 then -- 1468
				____temp_103 = React.createElement(RoundedSurface, { -- 1468
					x = width / 2 - 100, -- 1468
					y = height / 2 - 24, -- 1468
					width = 200 * prepareProgress, -- 1468
					height = 5, -- 1468
					radius = 2.5, -- 1468
					fillColor = goTheme.brand -- 1468
				}) -- 1468
			else -- 1468
				____temp_103 = nil -- 1477
			end -- 1477
			__TS__SparseArrayPush( -- 1477
				____array_108, -- 1477
				____React_createElement_106("node", ____temp_104, ____React_createElement_result_105, ____temp_103), -- 1477
				React.createElement( -- 1477
					"label", -- 1477
					{ -- 1477
						tag = "mobile-feed-download-percent", -- 1477
						x = width / 2, -- 1477
						y = height / 2 - 55, -- 1477
						fontName = fontName, -- 1477
						fontSize = 12, -- 1477
						text = fitDownloadProgress( -- 1477
							(((tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or "")) .. " · ") .. prepareStatus, -- 1477
							usableWidth - 64 -- 1485
						), -- 1485
						textWidth = -1, -- 1485
						color3 = goTheme.muted -- 1485
					} -- 1485
				) -- 1485
			) -- 1485
			local ____temp_107 -- 1489
			if prepareProgress < 1 then -- 1489
				____temp_107 = React.createElement(MobileButton, { -- 1489
					tag = "mobile-feed-download-cancel", -- 1489
					x = width / 2 - 52, -- 1489
					y = height / 2 - 116, -- 1489
					width = 104, -- 1489
					text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 1489
					danger = true, -- 1489
					disabled = prepareCanceled, -- 1489
					onTapped = cancelPrepare -- 1489
				}) -- 1489
			else -- 1489
				____temp_107 = nil -- 1491
			end -- 1491
			__TS__SparseArrayPush(____array_108, ____temp_107) -- 1491
			____preparing_110 = ____React_createElement_109(__TS__SparseArraySpread(____array_108)) -- 1446
		else -- 1446
			____preparing_110 = nil -- 1493
		end -- 1493
		__TS__SparseArrayPush(____array_119, ____preparing_110) -- 1493
		local ____createOpen_118 -- 1494
		if createOpen then -- 1494
			____createOpen_118 = (function() -- 1495
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 1496
				local sheetWidth = usableWidth -- 1497
				local contentWidth = sheetWidth - 40 -- 1498
				local actionGap = 12 -- 1499
				local actionsWidth = shortLandscape and math.min( -- 1500
					300, -- 1500
					math.floor(contentWidth * 0.42) -- 1500
				) or contentWidth -- 1500
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 1501
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 1502
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 1503
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 1504
				local ____React_createElement_117 = React.createElement -- 1504
				local ____array_116 = __TS__SparseArrayNew( -- 1504
					"node", -- 1504
					{ -- 1504
						tag = "mobile-project-create-sheet", -- 1504
						order = 10000, -- 1504
						width = width, -- 1504
						height = height, -- 1504
						anchorX = 0, -- 1504
						anchorY = 0, -- 1504
						touchEnabled = true, -- 1504
						swallowTouches = true -- 1504
					}, -- 1504
					React.createElement( -- 1504
						"node", -- 1504
						{ -- 1504
							tag = "mobile-project-create-focus-observer", -- 1504
							order = 1000, -- 1504
							width = width, -- 1504
							height = height, -- 1504
							anchorX = 0, -- 1504
							anchorY = 0, -- 1504
							touchEnabled = true, -- 1504
							swallowTouches = false, -- 1504
							swallowMouseWheel = false, -- 1504
							onTapFilter = function(touch) -- 1504
								touch.enabled = false -- 1527
								if not canEditCreate() then -- 1527
									return -- 1528
								end -- 1528
								local input = createInputRef.current -- 1529
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 1530
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 1531
								dismissedCreateComposition = not inside and createInput.isComposing() -- 1532
								if not inside then -- 1532
									blurCreateInput() -- 1533
								end -- 1533
							end -- 1526
						} -- 1526
					), -- 1526
					React.createElement( -- 1526
						"draw-node", -- 1526
						{ -- 1526
							tag = "mobile-project-create-backdrop", -- 1526
							order = 0, -- 1526
							renderOrder = 0, -- 1526
							x = width / 2, -- 1526
							y = height / 2 -- 1526
						}, -- 1526
						React.createElement("rect-shape", {width = width, height = height, fillColor = 2348810240}) -- 1526
					) -- 1526
				) -- 1526
				local ____React_createElement_115 = React.createElement -- 1526
				local ____array_114 = __TS__SparseArrayNew( -- 1526
					"node", -- 1526
					{ -- 1526
						ref = createPanelRef, -- 1526
						order = 10, -- 1526
						renderOrder = 10, -- 1526
						x = left, -- 1526
						y = bottom, -- 1526
						width = sheetWidth, -- 1526
						height = sheetHeight, -- 1526
						anchorX = 0, -- 1526
						anchorY = 0, -- 1526
						touchEnabled = true, -- 1526
						swallowTouches = true -- 1526
					}, -- 1526
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 1526
					React.createElement("label", { -- 1526
						x = 20, -- 1526
						y = sheetHeight - 24, -- 1526
						anchorX = 0, -- 1526
						anchorY = 1, -- 1526
						fontName = fontName, -- 1526
						fontSize = 22, -- 1526
						text = zh and "新建项目" or "New project", -- 1526
						color3 = goTheme.text, -- 1526
						alignment = "Left" -- 1526
					}), -- 1526
					__TS__ArrayMap( -- 1570
						{"typescript", "lua"}, -- 1570
						function(____, language, i) return React.createElement( -- 1570
							MobileChoiceButton, -- 1571
							{ -- 1571
								tag = "mobile-project-create-language-" .. language, -- 1571
								x = 20 + i * 144, -- 1571
								y = sheetHeight - 98, -- 1571
								width = language == "lua" and 84 or 132, -- 1571
								text = language == "lua" and "Lua" or "TypeScript", -- 1571
								selected = createLanguage == language, -- 1571
								renderOrder = 10, -- 1571
								onTapped = function() -- 1571
									if not canEditCreate() then -- 1571
										return -- 1580
									end -- 1580
									blurCreateInput() -- 1581
									createLanguage = language -- 1582
									render() -- 1583
								end -- 1579
							} -- 1579
						) end -- 1579
					), -- 1579
					React.createElement("label", { -- 1579
						x = 20, -- 1579
						y = sheetHeight - 110, -- 1579
						anchorX = 0, -- 1579
						anchorY = 1, -- 1579
						fontName = fontName, -- 1579
						fontSize = 14, -- 1579
						text = zh and "项目名称" or "Project name", -- 1579
						color3 = goTheme.muted, -- 1579
						alignment = "Left" -- 1579
					}) -- 1579
				) -- 1579
				local ____keptInput_113 -- 1598
				if keptInput then -- 1598
					____keptInput_113 = nil -- 1598
				else -- 1598
					____keptInput_113 = React.createElement("node", { -- 1598
						tag = "mobile-project-create-input", -- 1598
						ref = createInputRef, -- 1598
						renderOrder = 10, -- 1598
						x = 20, -- 1598
						y = sheetHeight - createInputTop - createInputHeight, -- 1598
						width = inputWidth, -- 1598
						height = createInputHeight, -- 1598
						anchorX = 0, -- 1598
						anchorY = 0, -- 1598
						onMount = createInput.mount -- 1598
					}) -- 1598
				end -- 1598
				__TS__SparseArrayPush( -- 1598
					____array_114, -- 1598
					____keptInput_113, -- 1598
					React.createElement("label", { -- 1598
						tag = "mobile-project-create-error", -- 1598
						x = 20, -- 1598
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 1598
						anchorX = 0, -- 1598
						anchorY = 1, -- 1598
						fontName = fontName, -- 1598
						fontSize = 12, -- 1598
						text = createError ~= "" and createError or (zh and "首次发送需求后创建项目" or "Created when you send your first request"), -- 1598
						textWidth = inputWidth, -- 1598
						alignment = "Left", -- 1598
						color3 = createError ~= "" and goTheme.danger or goTheme.muted -- 1598
					}), -- 1598
					React.createElement(MobileButton, { -- 1598
						tag = "mobile-project-create-cancel", -- 1598
						x = actionX, -- 1598
						y = actionY, -- 1598
						width = cancelWidth, -- 1598
						text = zh and "取消" or "Cancel", -- 1598
						renderOrder = 10, -- 1598
						onTapped = closeCreate -- 1598
					}), -- 1598
					React.createElement( -- 1598
						MobileButton, -- 1640
						{ -- 1640
							tag = "mobile-project-create-submit", -- 1640
							x = actionX + cancelWidth + actionGap, -- 1640
							y = actionY, -- 1640
							width = actionsWidth - cancelWidth - actionGap, -- 1640
							text = zh and "开始制造" or "Start creating", -- 1640
							primary = true, -- 1640
							renderOrder = 10, -- 1640
							onTapped = function() -- 1640
								if not dismissedCreateComposition then -- 1640
									submitCreate() -- 1649
								end -- 1649
								dismissedCreateComposition = false -- 1650
							end -- 1648
						} -- 1648
					) -- 1648
				) -- 1648
				__TS__SparseArrayPush( -- 1648
					____array_116, -- 1648
					____React_createElement_115(__TS__SparseArraySpread(____array_114)) -- 1648
				) -- 1648
				return ____React_createElement_117(__TS__SparseArraySpread(____array_116)) -- 1505
			end)() -- 1495
		else -- 1495
			____createOpen_118 = nil -- 1657
		end -- 1657
		__TS__SparseArrayPush(____array_119, ____createOpen_118) -- 1657
		__TS__SparseArrayPush( -- 1657
			____array_124, -- 1657
			____React_createElement_120(__TS__SparseArraySpread(____array_119)) -- 1657
		) -- 1657
		local ____projectIndexOpen_123 -- 1659
		if projectIndexOpen then -- 1659
			____projectIndexOpen_123 = React.createElement( -- 1659
				ProjectIndex, -- 1660
				{ -- 1660
					entries = entries(), -- 1660
					sortCache = indexSortCaches[tab], -- 1660
					tags = tab == "discover" and filters or nil, -- 1660
					selected = filterTags, -- 1660
					draft = draft, -- 1660
					dialogOnly = quickFilter, -- 1660
					page = tagPage, -- 1660
					focus = tagFocus, -- 1660
					gamepad = tagGamepad, -- 1660
					matches = draft and #matching(draft) or 0, -- 1660
					onEdit = function(____, tags, page, focus, gamepad) -- 1660
						tagGamepad = gamepad == true -- 1672
						if tags == nil then -- 1672
							dismissFilters() -- 1673
						else -- 1673
							draft = tags -- 1674
						end -- 1674
						tagPage = page -- 1675
						tagFocus = focus -- 1676
						render() -- 1677
					end, -- 1671
					onApply = function(____, tags) -- 1671
						if #tags == 0 then -- 1671
							return -- 1680
						end -- 1680
						local previous = current() -- 1681
						filterTags = tags -- 1682
						dismissFilters() -- 1683
						discover = matching(tags) -- 1684
						index = math.max( -- 1685
							0, -- 1685
							__TS__ArrayFindIndex( -- 1685
								discover, -- 1685
								function(____, item) return item.id == (previous and previous.id) end -- 1685
							) -- 1685
						) -- 1685
						render() -- 1686
					end, -- 1679
					kind = tab, -- 1679
					current = current(), -- 1679
					x = left, -- 1679
					y = bottom, -- 1679
					width = usableWidth, -- 1679
					height = usableHeight, -- 1679
					zh = zh, -- 1679
					discoverEmptyTitle = discoverEmptyTitle, -- 1679
					refreshing = catalogSyncing, -- 1679
					refreshStatus = catalogStatus, -- 1679
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 1679
					onStatusReady = function(____, update) -- 1679
						catalogStatusView = update -- 1700
					end, -- 1699
					onClose = function() -- 1699
						projectIndexOpen = false -- 1703
						render() -- 1704
					end, -- 1702
					onSelect = function(____, entry) -- 1702
						projectIndexOpen = false -- 1707
						local location = resolveFeedLocation(____local, discover, entry) -- 1708
						tab = location.tab -- 1709
						index = location.index -- 1710
						render() -- 1711
					end -- 1706
				} -- 1706
			) -- 1706
		else -- 1706
			____projectIndexOpen_123 = nil -- 1714
		end -- 1714
		__TS__SparseArrayPush(____array_124, ____projectIndexOpen_123) -- 1714
		local scene = ____toNode_126(____React_createElement_125(__TS__SparseArraySpread(____array_124))) -- 890
		if scene ~= nil then -- 890
			host:addChild(scene) -- 1717
		end -- 1717
		mountSettings = function() -- 1718
			local header = headerRef.current -- 1719
			if not header then -- 1719
				return -- 1720
			end -- 1720
			local overlay = toNode(React.createElement( -- 1721
				"node", -- 1721
				{order = 1}, -- 1721
				React.createElement( -- 1721
					"node", -- 1721
					{ -- 1721
						width = width, -- 1721
						height = height, -- 1721
						anchorX = 0, -- 1721
						anchorY = 0, -- 1721
						touchEnabled = true, -- 1721
						swallowTouches = true, -- 1721
						onTapped = function() return closeSettings() end -- 1721
					} -- 1721
				), -- 1721
				React.createElement( -- 1721
					"node", -- 1721
					{ -- 1721
						ref = menuRef, -- 1721
						tag = "mobile-feed-settings-menu", -- 1721
						x = left + usableWidth - 20, -- 1721
						y = bottom + usableHeight - 64, -- 1721
						width = 174, -- 1721
						height = settingsHeight, -- 1721
						anchorX = 1, -- 1721
						anchorY = 1, -- 1721
						onMount = function(node) return node:perform(Spawn( -- 1721
							Opacity(App.reducedMotion and 0 or 0.2, 0, 1), -- 1743
							Scale(App.reducedMotion and 0 or 0.29, App.reducedMotion and 1 or 0.86, 1, Ease.OutBack) -- 1744
						)) end -- 1744
					}, -- 1744
					React.createElement(RoundedSurface, { -- 1744
						width = 174, -- 1744
						height = settingsHeight, -- 1744
						radius = 12, -- 1744
						fillColor = goTheme.panel, -- 1744
						borderWidth = goTheme.borderWidth, -- 1744
						borderColor = goTheme.border, -- 1744
						shadow = true -- 1744
					}), -- 1744
					__TS__ArrayMap( -- 1758
						settingsActions, -- 1758
						function(____, action, i) return React.createElement( -- 1758
							"node", -- 1758
							{ -- 1758
								tag = action.tag, -- 1758
								x = 6, -- 1758
								y = settingsHeight - settingsRowHeight * (i + 1), -- 1758
								width = 162, -- 1758
								height = settingsRowHeight - 6, -- 1758
								anchorX = 0, -- 1758
								anchorY = 0, -- 1758
								touchEnabled = true, -- 1758
								swallowTouches = true, -- 1758
								onMount = pressFeedback, -- 1758
								onTapped = function() -- 1758
									closeSettings(true) -- 1763
									action.run() -- 1764
								end -- 1762
							}, -- 1762
							React.createElement(GoIcon, {name = action.icon, x = 10, y = (settingsRowHeight - 24) / 2, size = 18}), -- 1762
							React.createElement("label", { -- 1762
								x = 38, -- 1762
								y = (settingsRowHeight - 6) / 2, -- 1762
								anchorX = 0, -- 1762
								fontName = fontName, -- 1762
								fontSize = 13, -- 1762
								text = action.text, -- 1762
								color3 = goTheme.text, -- 1762
								alignment = "Left" -- 1762
							}) -- 1762
						) end -- 1762
					) -- 1762
				) -- 1762
			)) -- 1762
			if overlay then -- 1762
				settingsOverlay = overlay -- 1774
				header:addChild(overlay) -- 1775
				local ____opt_127 = gearRef.current -- 1775
				if ____opt_127 ~= nil then -- 1775
					____opt_127:perform(Angle(App.reducedMotion and 0 or 0.24, gearRef.current.angle, 65, Ease.OutCubic)) -- 1776
				end -- 1776
			end -- 1776
		end -- 1718
		if settingsOpen then -- 1718
			mountSettings() -- 1779
		end -- 1779
		if keptInput and createPanelRef.current then -- 1779
			keptInput.position = Vec2( -- 1781
				20, -- 1781
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 1781
			) -- 1781
			createPanelRef.current:addChild(keptInput) -- 1782
		end -- 1782
		createInput.refresh() -- 1784
		if restoreFocus and not keptInput and createOpen then -- 1784
			createInput.focus(false) -- 1785
		end -- 1785
	end -- 782
	local function canBrowseWithGamepad() -- 1788
		return not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning -- 1788
	end -- 1788
	local previousTrigger = false -- 1790
	local nextTrigger = false -- 1791
	attachGamepad( -- 1792
		host, -- 1792
		{ -- 1792
			initialTag = "mobile-feed-play", -- 1793
			isEnabled = function() return isActive() and not isMobileLLMOpen() and not updatePanel and not packagePanel and not transitioning end, -- 1794
			onActive = function() -- 1795
				gamepadUsed = true -- 1796
				cancelGuide() -- 1797
				render() -- 1798
			end, -- 1795
			onDirectionEdge = function(button) -- 1800
				if not canBrowseWithGamepad() then -- 1800
					return -- 1801
				end -- 1801
				if button == "dpup" then -- 1801
					commit("previous") -- 1802
				elseif button == "dpdown" then -- 1802
					commit("next") -- 1803
				end -- 1803
			end, -- 1800
			onAxis = function(axis, value) -- 1805
				if axis ~= "lefttrigger" and axis ~= "righttrigger" then -- 1805
					return -- 1806
				end -- 1806
				local previous = axis == "lefttrigger" -- 1807
				local ____previous_129 -- 1808
				if previous then -- 1808
					____previous_129 = previousTrigger -- 1808
				else -- 1808
					____previous_129 = nextTrigger -- 1808
				end -- 1808
				local held = ____previous_129 -- 1808
				local pressed = value >= (held and 0.35 or 0.6) -- 1809
				if previous then -- 1809
					previousTrigger = pressed -- 1810
				else -- 1810
					nextTrigger = pressed -- 1811
				end -- 1811
				if pressed and not held and canBrowseWithGamepad() then -- 1811
					commit(previous and "previous" or "next") -- 1813
				end -- 1813
			end, -- 1805
			onScroll = function(amount) -- 1816
				if not preparing and not createOpen and not syncConfirmation and not managementOpen and not projectIndexOpen and not settingsOpen and not transitioning then -- 1816
					local ____opt_130 = findGamepadNode(host, "mobile-feed-description") -- 1816
					if ____opt_130 ~= nil then -- 1816
						____opt_130:emit("GamepadScroll", amount) -- 1818
					end -- 1818
				end -- 1818
			end, -- 1816
			onBack = function() -- 1821
				if preparing then -- 1821
					cancelPrepare() -- 1822
				elseif deleteConfirmation and managementOpen then -- 1822
					cancelDelete() -- 1823
				elseif managementOpen then -- 1823
					closeManagement() -- 1824
				elseif syncConfirmation then -- 1824
					dismissSyncConfirmation() -- 1825
				elseif draft then -- 1825
					dismissFilters() -- 1826
					render() -- 1826
				elseif projectIndexOpen then -- 1826
					projectIndexOpen = false -- 1827
					render() -- 1827
				elseif createInput.isFocused() then -- 1827
					blurCreateInput() -- 1828
				elseif createOpen then -- 1828
					closeCreate() -- 1829
				elseif settingsOpen then -- 1829
					closeSettings() -- 1830
				end -- 1830
			end, -- 1821
			onActivate = function(target) -- 1832
				if target.tag == "mobile-project-create-input" then -- 1832
					target:emit("GamepadActivate") -- 1833
				else -- 1833
					if createInput.isComposing() then -- 1833
						blurCreateInput() -- 1836
						return -- 1837
					end -- 1837
					blurCreateInput() -- 1839
					dismissedCreateComposition = false -- 1840
					target:emit("Tapped") -- 1841
				end -- 1841
			end, -- 1832
			onButton = function(button) -- 1844
				if preparing or createOpen or syncConfirmation or managementOpen or projectIndexOpen or settingsOpen then -- 1844
					return false -- 1845
				end -- 1845
				repeat -- 1845
					local ____switch307 = button -- 1845
					local ____cond307 = ____switch307 == "leftshoulder" -- 1845
					if ____cond307 then -- 1845
						setTab("discover") -- 1848
						return true -- 1849
					end -- 1849
					____cond307 = ____cond307 or ____switch307 == "rightshoulder" -- 1849
					if ____cond307 then -- 1849
						setTab("local") -- 1851
						return true -- 1852
					end -- 1852
					____cond307 = ____cond307 or ____switch307 == "back" -- 1852
					if ____cond307 then -- 1852
						openSettings() -- 1854
						return true -- 1855
					end -- 1855
					____cond307 = ____cond307 or ____switch307 == "x" -- 1855
					if ____cond307 then -- 1855
						commit("remix") -- 1857
						return true -- 1858
					end -- 1858
					____cond307 = ____cond307 or ____switch307 == "y" -- 1858
					if ____cond307 then -- 1858
						if tab == "discover" and #filters > 1 then -- 1858
							openProjectIndex(true, true) -- 1860
						else -- 1860
							local ____opt_132 = findGamepadNode(host, "mobile-feed-create") -- 1860
							if ____opt_132 ~= nil then -- 1860
								____opt_132:emit("Tapped") -- 1861
							end -- 1861
						end -- 1861
						return true -- 1862
					end -- 1862
					____cond307 = ____cond307 or ____switch307 == "start" -- 1862
					if ____cond307 then -- 1862
						openProjectIndex() -- 1864
						return true -- 1865
					end -- 1865
					____cond307 = ____cond307 or ____switch307 == "rightstick" -- 1865
					if ____cond307 then -- 1865
						local ____opt_134 = findGamepadNode(host, "mobile-feed-description-toggle") -- 1865
						if ____opt_134 ~= nil then -- 1865
							____opt_134:emit("Tapped") -- 1867
						end -- 1867
						return true -- 1868
					end -- 1868
					do -- 1868
						return false -- 1870
					end -- 1870
				until true -- 1870
			end -- 1844
		} -- 1844
	) -- 1844
	host:onAppChange(function(setting) -- 1874
		if setting == "Locale" then -- 1874
			local activeEntry = current() -- 1876
			managementOpen = false -- 1877
			deleteConfirmation = nil -- 1878
			deleteFailed = false -- 1879
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1880
			____local = getLocalEntries() -- 1881
			discover = getDiscoverEntries() -- 1882
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 1883
			tab = location.tab -- 1884
			index = location.index -- 1885
			render() -- 1886
		elseif setting == "Size" then -- 1886
			render(true) -- 1887
		end -- 1887
	end) -- 1874
	host:onAppEvent(function(event) -- 1889
		if event == "BackButton" then -- 1889
			if preparing then -- 1889
				cancelPrepare() -- 1891
			elseif deleteConfirmation and managementOpen then -- 1891
				cancelDelete() -- 1892
			elseif managementOpen then -- 1892
				closeManagement() -- 1893
			elseif syncConfirmation then -- 1893
				dismissSyncConfirmation() -- 1894
			elseif settingsOpen then -- 1894
				closeSettings() -- 1896
			elseif draft then -- 1896
				dismissFilters() -- 1898
				render() -- 1899
			elseif projectIndexOpen then -- 1899
				projectIndexOpen = false -- 1901
				render() -- 1902
			elseif createOpen then -- 1902
				closeCreate() -- 1903
			end -- 1903
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 1903
			blurCreateInput() -- 1905
			if transitioning == "play" or transitioning == "remix" then -- 1905
				render() -- 1906
			end -- 1906
		end -- 1906
	end) -- 1889
	host:onCleanup(function() -- 1909
		if updatePanel ~= nil then -- 1909
			updatePanel:removeFromParent(true) -- 1910
		end -- 1910
		blurCreateInput() -- 1911
		active = false -- 1912
		if packagePanel ~= nil then -- 1912
			packagePanel:removeFromParent(true) -- 1913
		end -- 1913
		packagePanel = nil -- 1914
	end) -- 1909
	host:slot( -- 1916
		"RestoreFeedEntry", -- 1916
		function(entry) -- 1916
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 1916
				return -- 1917
			end -- 1917
			managementOpen = false -- 1918
			deleteConfirmation = nil -- 1919
			deleteFailed = false -- 1920
			returnEntry = entry -- 1921
			____local = getLocalEntries() -- 1922
			discover = getDiscoverEntries() -- 1923
			local location = resolveFeedLocation(____local, discover, entry) -- 1924
			tab = location.tab -- 1925
			index = location.index -- 1926
			render() -- 1927
		end -- 1916
	) -- 1916
	host:slot( -- 1929
		"SuspendLocalUI", -- 1929
		function() -- 1929
			if packagePanel then -- 1929
				packagePanel.visible = false -- 1930
			end -- 1930
			blurCreateInput() -- 1931
			cancelGuide() -- 1932
			transitionRevision = transitionRevision + 1 -- 1933
			transitioning = false -- 1934
		end -- 1929
	) -- 1929
	host:slot( -- 1936
		"ResumeLocalUI", -- 1936
		function() -- 1936
			if packagePanel then -- 1936
				packagePanel.visible = host.visible -- 1937
			end -- 1937
			leaving = false -- 1938
			render() -- 1939
		end -- 1936
	) -- 1936
	refreshDiscover = function(force) -- 1941
		if not syncDiscover or catalogSyncing or not isActive() then -- 1941
			return -- 1942
		end -- 1942
		catalogSyncing = true -- 1943
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 1944
		discoverError = "" -- 1945
		render() -- 1946
		syncDiscover( -- 1947
			function(message) -- 1947
				if not isActive() then -- 1947
					return -- 1948
				end -- 1948
				catalogStatus = message -- 1949
				if catalogStatusView ~= nil then -- 1949
					catalogStatusView(message) -- 1950
				end -- 1950
			end, -- 1947
			function(success, message) -- 1951
				if not isActive() then -- 1951
					return -- 1952
				end -- 1952
				catalogSyncing = false -- 1953
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 1954
				local selected = force and current() or (returnEntry or rememberedEntries[tab] or current()) -- 1955
				local previousCount = #discover -- 1956
				local refreshed = getDiscoverEntries() -- 1957
				if success or #refreshed > 0 then -- 1957
					discover = refreshed -- 1958
				end -- 1958
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 1959
				if not force and not projectIndexOpen then -- 1959
					tab = resolveDiscoverRefreshTab( -- 1962
						tab, -- 1962
						userSelectedTab, -- 1962
						previousCount, -- 1962
						#discover, -- 1962
						#____local -- 1962
					) -- 1962
				end -- 1962
				if selected ~= nil then -- 1962
					local location = resolveFeedLocation(____local, discover, selected) -- 1964
					if location.tab == tab then -- 1964
						index = location.index -- 1965
					end -- 1965
				end -- 1965
				index = normalizeFeedIndex( -- 1967
					index, -- 1967
					#entries() -- 1967
				) -- 1967
				if transitioning ~= "play" and transitioning ~= "remix" then -- 1967
					render() -- 1969
				end -- 1969
			end, -- 1951
			force -- 1970
		) -- 1970
	end -- 1941
	if syncDiscover then -- 1941
		refreshDiscover(false) -- 1972
	else -- 1972
		render() -- 1973
	end -- 1973
	return host -- 1974
end -- 136
return ____exports -- 136