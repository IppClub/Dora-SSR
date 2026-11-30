-- [tsx]: Feed.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local reference = ____DoraX.reference -- 1
local toNode = ____DoraX.toNode -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Director = ____Dora.Director -- 2
local Ease = ____Dora.Ease -- 2
local HttpServer = ____Dora.HttpServer -- 2
local Move = ____Dora.Move -- 2
local Node = ____Dora.Node -- 2
local sleep = ____Dora.sleep -- 2
local thread = ____Dora.thread -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ____Mascot = require("Dev.Mobile.Mascot") -- 3
local DoraMascot = ____Mascot.DoraMascot -- 3
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 4
local attachGamepad = ____Gamepad.attachGamepad -- 4
local findGamepadNode = ____Gamepad.findGamepadNode -- 4
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 5
local mobileFontScale = ____Accessibility.mobileFontScale -- 5
local ____FeedModel = require("Dev.Mobile.FeedModel") -- 6
local getCoverScales = ____FeedModel.getCoverScales -- 6
local getReusableCardIndices = ____FeedModel.getReusableCardIndices -- 6
local normalizeFeedIndex = ____FeedModel.normalizeFeedIndex -- 6
local resolveDiscoverRefreshTab = ____FeedModel.resolveDiscoverRefreshTab -- 6
local resolveFeedGesture = ____FeedModel.resolveFeedGesture -- 6
local resolveFeedLocation = ____FeedModel.resolveFeedLocation -- 6
local stableCoverColor = ____FeedModel.stableCoverColor -- 6
local ____TextInput = require("Dev.Mobile.TextInput") -- 7
local createTextInput = ____TextInput.createTextInput -- 7
local ____Controls = require("Dev.Mobile.Controls") -- 8
local MobileButton = ____Controls.MobileButton -- 8
local MobileChoiceButton = ____Controls.MobileChoiceButton -- 8
local MobileNewButton = ____Controls.MobileNewButton -- 8
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 8
local ____Visual = require("Dev.Mobile.Visual") -- 9
local roundedRectVerts = ____Visual.roundedRectVerts -- 9
local RoundedStencil = ____Visual.RoundedStencil -- 9
local RoundedSurface = ____Visual.RoundedSurface -- 9
local VerticalGradient = ____Visual.VerticalGradient -- 9
local ____PackagePanel = require("Dev.Mobile.PackagePanel") -- 10
local startPackagePanel = ____PackagePanel.startPackagePanel -- 10
local ____ProjectIndex = require("Dev.Mobile.ProjectIndex") -- 11
local ProjectIndex = ____ProjectIndex.ProjectIndex -- 11
local Updater = require("Tools.SelfUpdater.Service") -- 14
local ____GoPanel = require("Tools.SelfUpdater.GoPanel") -- 15
local createGoUpdaterPanel = ____GoPanel.createGoUpdaterPanel -- 15
local colors = { -- 39
	background = 4279045390, -- 40
	panel = 4279769371, -- 41
	panelRaised = 4280559144, -- 42
	text = 4294242792, -- 43
	muted = 4289245117, -- 44
	brand = 4294954035, -- 45
	border = 4281940797, -- 46
	danger = 4294929259 -- 47
} -- 47
local fontName = "sarasa-mono-sc-regular" -- 50
local createSheetHeight = 304 -- 51
local createInputHeight = 44 -- 52
local createInputTop = 140 -- 53
local function OverlayActionButton(props) -- 57
	return React.createElement( -- 58
		"node", -- 58
		{ -- 58
			key = props.key, -- 58
			tag = props.tag, -- 58
			x = props.x, -- 58
			y = props.y or 20, -- 58
			width = props.width, -- 58
			height = 48, -- 58
			anchorX = 0, -- 58
			anchorY = 0, -- 58
			touchEnabled = true, -- 58
			swallowTouches = true, -- 58
			onTapped = props.onTapped -- 58
		}, -- 58
		React.createElement( -- 58
			"draw-node", -- 58
			{renderOrder = 2}, -- 58
			React.createElement( -- 58
				"polygon-shape", -- 58
				{ -- 58
					verts = roundedRectVerts(props.width, 48, 14), -- 58
					fillColor = props.danger and 4292824662 or 4281282868, -- 58
					borderWidth = 1, -- 58
					borderColor = props.danger and 4294935941 or colors.border -- 58
				} -- 58
			) -- 58
		), -- 58
		React.createElement("label", { -- 58
			x = props.width / 2, -- 58
			y = 24, -- 58
			fontName = fontName, -- 58
			fontSize = props.fontSize or 17, -- 58
			text = props.text, -- 58
			color3 = 16052712, -- 58
			renderOrder = 3 -- 58
		}) -- 58
	) -- 58
end -- 57
local function conciseDescription(text, limit) -- 66
	local length = (utf8.len(text)) or 0 -- 67
	if length <= limit then -- 67
		return text -- 68
	end -- 68
	local stop = utf8.offset(text, limit + 1) or #text + 1 -- 69
	return string.sub(text, 1, stop - 1) .. "…" -- 70
end -- 66
local function formatTransferBytes(bytes) -- 73
	if bytes < 1024 then -- 73
		return tostring(math.floor(bytes)) .. " B" -- 74
	end -- 74
	local value = bytes -- 75
	local units = {"KiB", "MiB", "GiB", "TiB"} -- 76
	for ____, unit in ipairs(units) do -- 77
		value = value / 1024 -- 78
		if value < 1024 or unit == "TiB" then -- 78
			return (string.format("%.1f", value) .. " ") .. unit -- 79
		end -- 79
	end -- 79
	return tostring(math.floor(bytes)) .. " B" -- 81
end -- 73
local function Cover(props) -- 84
	local file = props.entry.bannerFile -- 85
	local function scaleSprite(sprite, mode) -- 86
		local scales = getCoverScales(sprite.width, sprite.height, props.width, props.height) -- 87
		sprite.scaleX = scales[mode] -- 88
		sprite.scaleY = scales[mode] -- 89
	end -- 86
	local ____React_createElement_5 = React.createElement -- 86
	local ____temp_3 = { -- 86
		x = props.x, -- 86
		y = props.y, -- 86
		width = props.width, -- 86
		height = props.height, -- 86
		anchorX = 0, -- 86
		anchorY = 0 -- 86
	} -- 86
	local ____React_createElement_result_4 = React.createElement( -- 86
		RoundedSurface, -- 92
		{ -- 92
			width = props.width, -- 92
			height = props.height, -- 92
			radius = 22, -- 92
			topColor = stableCoverColor(props.entry.id), -- 92
			bottomColor = 4279572249, -- 92
			shadow = true -- 92
		} -- 92
	) -- 92
	local ____file_0 -- 94
	if file then -- 94
		____file_0 = React.createElement( -- 94
			"clip-node", -- 94
			{ -- 94
				width = props.width, -- 94
				height = props.height, -- 94
				anchorX = 0, -- 94
				anchorY = 0, -- 94
				stencil = React.createElement(RoundedStencil, {width = props.width, height = props.height, radius = 22}) -- 94
			}, -- 94
			React.createElement( -- 94
				"sprite", -- 94
				{ -- 94
					file = file, -- 94
					x = props.width / 2 - 5, -- 94
					y = props.height / 2, -- 94
					opacity = 0.08, -- 94
					onMount = function(sprite) return scaleSprite(sprite, "cover") end -- 94
				} -- 94
			), -- 94
			React.createElement( -- 94
				"sprite", -- 94
				{ -- 94
					file = file, -- 94
					x = props.width / 2 + 5, -- 94
					y = props.height / 2, -- 94
					opacity = 0.08, -- 94
					onMount = function(sprite) return scaleSprite(sprite, "cover") end -- 94
				} -- 94
			), -- 94
			React.createElement( -- 94
				"sprite", -- 94
				{ -- 94
					file = file, -- 94
					x = props.width / 2, -- 94
					y = props.height / 2 - 5, -- 94
					opacity = 0.08, -- 94
					onMount = function(sprite) return scaleSprite(sprite, "cover") end -- 94
				} -- 94
			), -- 94
			React.createElement( -- 94
				"draw-node", -- 94
				{x = props.width / 2, y = props.height / 2}, -- 94
				React.createElement("rect-shape", {width = props.width, height = props.height, fillColor = 2953645326}) -- 94
			), -- 94
			React.createElement( -- 94
				"sprite", -- 94
				{ -- 94
					file = file, -- 94
					x = props.width / 2, -- 94
					y = props.height / 2, -- 94
					onMount = function(sprite) return scaleSprite(sprite, "contain") end -- 94
				} -- 94
			) -- 94
		) -- 94
	else -- 94
		____file_0 = React.createElement( -- 94
			"label", -- 94
			{ -- 94
				x = props.width / 2, -- 94
				y = props.height / 2 + 10, -- 94
				fontName = fontName, -- 94
				fontSize = math.floor(math.max( -- 94
					22, -- 106
					math.min(34, props.width / 12) -- 106
				)), -- 106
				text = props.entry.title, -- 106
				textWidth = props.width - 40, -- 106
				color3 = 16052712 -- 106
			} -- 106
		) -- 106
	end -- 106
	local ____file_1 -- 111
	if file then -- 111
		____file_1 = nil -- 111
	else -- 111
		____file_1 = React.createElement("label", { -- 111
			x = props.width / 2, -- 111
			y = 30, -- 111
			fontName = fontName, -- 111
			fontSize = 14, -- 111
			text = "DORA SSR · REMIXABLE", -- 111
			color3 = 16763955 -- 111
		}) -- 111
	end -- 111
	local ____file_2 -- 119
	if file then -- 119
		____file_2 = nil -- 119
	else -- 119
		____file_2 = React.createElement(DoraMascot, {state = "idle", x = props.width - 46, y = 64, size = 42}) -- 119
	end -- 119
	return ____React_createElement_5( -- 91
		"node", -- 91
		____temp_3, -- 91
		____React_createElement_result_4, -- 91
		____file_0, -- 91
		____file_1, -- 91
		____file_2, -- 91
		React.createElement(RoundedSurface, { -- 91
			width = props.width, -- 91
			height = props.height, -- 91
			radius = 22, -- 91
			fillColor = 0, -- 91
			borderWidth = 1, -- 91
			borderColor = 4282532936 -- 91
		}) -- 91
	) -- 91
end -- 84
function ____exports.startMobileFeed(options) -- 124
	local submitCreate, render, refreshDiscover -- 124
	local getLocalEntries = options.getLocalEntries -- 125
	local getDiscoverEntries = options.getDiscoverEntries -- 126
	local onPlay = options.onPlay -- 127
	local onRemix = options.onRemix -- 128
	local prepare = options.prepare -- 129
	local syncDiscover = options.syncDiscover -- 130
	local canShare = App.platform ~= "Web" -- 131
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 132
	local tab = "local" -- 133
	local index = 0 -- 134
	local drag = Vec2.zero -- 135
	local dragAxis = "none" -- 136
	local discoverError = "" -- 137
	local preparing = false -- 138
	local transitioning = false -- 139
	local prepareStatus = "" -- 140
	local prepareProgress = 0 -- 141
	local prepareTransferredBytes = 0 -- 142
	local prepareCanceled = false -- 143
	local synchronizing = false -- 144
	local syncConfirmation -- 145
	local syncFailure = "" -- 146
	local managementOpen = false -- 147
	local catalogSyncing = false -- 148
	local catalogStatus = "" -- 149
	local catalogStatusView -- 150
	local repairResourceId = "" -- 151
	local userSelectedTab = false -- 152
	local active = true -- 153
	local leaving = false -- 154
	local packagePanel -- 155
	local createOpen = false -- 156
	local projectIndexOpen = false -- 157
	local creating = false -- 158
	local createName = "" -- 159
	local createLanguage = "typescript" -- 160
	local dismissedCreateComposition = false -- 161
	local createError = "" -- 162
	local gamepadUsed = false -- 163
	local returnEntry = options.initialEntry -- 164
	local ____opt_6 = options.initialEntries -- 164
	local ____temp_10 = ____opt_6 and ____opt_6["local"] -- 166
	local ____opt_8 = options.initialEntries -- 166
	local rememberedEntries = {["local"] = ____temp_10, discover = ____opt_8 and ____opt_8.discover} -- 165
	local cardRef = reference() -- 169
	local indexRef = reference() -- 170
	local createInputRef = reference() -- 171
	local discover = getDiscoverEntries() -- 172
	local ____local = getLocalEntries() -- 173
	local initialLocation = resolveFeedLocation(____local, discover, returnEntry) -- 175
	tab = initialLocation.tab -- 176
	index = initialLocation.index -- 177
	local host = Node() -- 179
	host.tag = "mobile-feed" -- 180
	host.scaleX = App.devicePixelRatio -- 181
	host.scaleY = App.devicePixelRatio -- 182
	host:addTo(Director.systemUI) -- 183
	local function isActive() -- 185
		return active and not leaving and host.parent ~= nil -- 185
	end -- 185
	local function entries() -- 187
		return tab == "discover" and discover or ____local -- 187
	end -- 187
	local function current() -- 188
		return entries()[normalizeFeedIndex( -- 188
			index, -- 188
			#entries() -- 188
		) + 1] -- 188
	end -- 188
	local rememberedEntryKey = "" -- 189
	local function rememberCurrent() -- 190
		local item = current() -- 191
		if not item or not options.onCurrentEntryChanged then -- 191
			return -- 192
		end -- 192
		local key = (((((item.kind .. "\n") .. item.id) .. "\n") .. (item.workDir or "")) .. "\n") .. (item.fileName or "") -- 193
		if key == rememberedEntryKey then -- 193
			return -- 194
		end -- 194
		rememberedEntryKey = key -- 195
		rememberedEntries[item.kind] = item -- 196
		options.onCurrentEntryChanged(item) -- 197
	end -- 190
	local function canEditCreate() -- 199
		return createOpen and not creating and isActive() and host.visible and HttpServer.wsConnectionCount == 0 -- 199
	end -- 199
	local createInput = createTextInput({ -- 200
		fontSize = math.floor(16 * mobileFontScale), -- 201
		singleLine = true, -- 202
		background = colors.background, -- 203
		getText = function() return createName end, -- 204
		setText = function(text) -- 205
			createName = text -- 205
		end, -- 205
		getPlaceholder = function() return zh and "例如：星际花园" or "For example: Star Garden" end, -- 206
		isEnabled = canEditCreate, -- 207
		onReturn = function() -- 208
			submitCreate() -- 208
			return true -- 208
		end -- 208
	}) -- 208
	local blurCreateInput = createInput.blur -- 210
	local function closeCreate() -- 211
		if creating then -- 211
			return -- 212
		end -- 212
		blurCreateInput() -- 213
		createOpen = false -- 214
		createName = "" -- 215
		createError = "" -- 216
		render() -- 217
	end -- 211
	local function openCreate() -- 219
		if not options.createProject or preparing or transitioning or creating or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 219
			return -- 220
		end -- 220
		projectIndexOpen = false -- 221
		createOpen = true -- 222
		createLanguage = "typescript" -- 223
		createName = "" -- 224
		dismissedCreateComposition = false -- 225
		createError = "" -- 226
		render() -- 227
		createInput.deferFocus() -- 228
	end -- 219
	local function openProjectIndex() -- 230
		if preparing or transitioning or creating or createOpen or syncConfirmation or managementOpen or HttpServer.wsConnectionCount > 0 then -- 230
			return -- 231
		end -- 231
		if tab == "local" then -- 231
			____local = getLocalEntries() -- 232
		end -- 232
		projectIndexOpen = true -- 233
		render() -- 234
	end -- 230
	local function createErrorText(____error) -- 236
		repeat -- 236
			local ____switch36 = ____error -- 236
			local ____cond36 = ____switch36 == "invalid-name" -- 236
			if ____cond36 then -- 236
				return zh and "请输入不含路径分隔符的项目名称" or "Enter a project name without path separators" -- 238
			end -- 238
			____cond36 = ____cond36 or ____switch36 == "target-existed" -- 238
			if ____cond36 then -- 238
				return zh and "已有同名项目，请换一个名称" or "A project with that name already exists" -- 239
			end -- 239
			____cond36 = ____cond36 or ____switch36 == "create-folder-failed" -- 239
			if ____cond36 then -- 239
				return zh and "无法创建项目目录，请检查工作目录后重试" or "Could not create the project folder; check the workspace and retry" -- 240
			end -- 240
			____cond36 = ____cond36 or ____switch36 == "create-entry-failed" -- 240
			if ____cond36 then -- 240
				return zh and "无法写入项目入口，未完成项目已回滚" or "Could not write the project entry; the incomplete project was rolled back" -- 241
			end -- 241
			____cond36 = ____cond36 or ____switch36 == "created-project-not-found" -- 241
			if ____cond36 then -- 241
				return zh and "项目已创建，但本地列表未能找到它，请返回后重试" or "The project was created but could not be found in Local; return and retry" -- 242
			end -- 242
			do -- 242
				return zh and "创建失败，请重试" or "Project creation failed; try again" -- 243
			end -- 243
		until true -- 243
	end -- 236
	submitCreate = function() -- 246
		if not options.createProject or creating or not createOpen or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 246
			return -- 247
		end -- 247
		if createInput.isComposing() then -- 247
			return -- 248
		end -- 248
		creating = true -- 249
		createError = "" -- 250
		blurCreateInput() -- 251
		render() -- 252
		local result = options.createProject(createName, createLanguage) -- 253
		if not isActive() then -- 253
			return -- 254
		end -- 254
		creating = false -- 255
		if not result.success then -- 255
			createError = createErrorText(result.error) -- 257
			render() -- 258
			return -- 259
		end -- 259
		createOpen = false -- 261
		createName = "" -- 262
		____local = getLocalEntries() -- 263
		returnEntry = result.entry -- 264
		local location = resolveFeedLocation(____local, discover, result.entry) -- 265
		tab = location.tab -- 266
		index = location.index -- 267
		render() -- 268
		onRemix(result.entry) -- 269
	end -- 246
	local function openPackage(mode, path, pickOnOpen) -- 272
		if pickOnOpen == nil then -- 272
			pickOnOpen = false -- 272
		end -- 272
		if not isActive() or not host.visible or packagePanel or preparing or transitioning or creating or createOpen or HttpServer.wsConnectionCount > 0 then -- 272
			return -- 273
		end -- 273
		projectIndexOpen = false -- 274
		packagePanel = startPackagePanel({ -- 275
			mode = mode, -- 276
			path = path, -- 276
			pickOnOpen = pickOnOpen, -- 276
			entry = current(), -- 276
			onNew = openCreate, -- 277
			onClosed = function() -- 278
				packagePanel = nil -- 278
			end, -- 278
			onImported = function(entry, play) -- 279
				if not isActive() then -- 279
					return -- 280
				end -- 280
				____local = getLocalEntries(entry.workDir) -- 281
				local imported = __TS__ArrayFind( -- 282
					____local, -- 282
					function(____, item) return item.workDir == entry.workDir end -- 282
				) or entry -- 282
				returnEntry = imported -- 283
				local location = resolveFeedLocation(____local, discover, imported) -- 284
				tab = "local" -- 285
				index = location.index -- 285
				render() -- 286
				if play then -- 286
					onPlay(imported) -- 287
				end -- 287
			end -- 279
		}) -- 279
	end -- 272
	local updatePanel -- 291
	local updateAvailable = Updater.getState().available -- 292
	local function openUpdate() -- 293
		if updatePanel or preparing or creating or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen then -- 293
			return -- 294
		end -- 294
		updatePanel = createGoUpdaterPanel(function() -- 295
			updatePanel = nil -- 295
		end) -- 295
		updatePanel:addTo(Director.systemUI) -- 296
	end -- 293
	local receiveElapsed = 0 -- 298
	host:schedule(function(dt) -- 299
		receiveElapsed = receiveElapsed + dt -- 300
		if receiveElapsed < 0.5 then -- 300
			return false -- 301
		end -- 301
		receiveElapsed = 0 -- 302
		local available = Updater.getState().available -- 303
		if available ~= updateAvailable and not createOpen and not preparing and not transitioning then -- 303
			updateAvailable = available -- 304
			render() -- 304
		end -- 304
		if updatePanel then -- 304
			return false -- 305
		end -- 305
		if isActive() and host.visible and not packagePanel and not createOpen and not projectIndexOpen and not managementOpen and not syncConfirmation and not preparing and not transitioning and HttpServer.wsConnectionCount == 0 then -- 305
			local path = options.takeReceivedFile and options.takeReceivedFile() or App:takeReceivedFile() -- 307
			if path ~= "" then -- 307
				openPackage("receive", path) -- 308
			end -- 308
		end -- 308
		return false -- 310
	end) -- 299
	local function setTab(next) -- 313
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or creating or syncConfirmation or managementOpen then -- 313
			return -- 314
		end -- 314
		userSelectedTab = true -- 315
		returnEntry = nil -- 316
		if tab == next then -- 316
			return -- 317
		end -- 317
		if createOpen then -- 317
			blurCreateInput() -- 319
			createOpen = false -- 320
			createName = "" -- 321
			createError = "" -- 322
		end -- 322
		tab = next -- 324
		local target = rememberedEntries[next] -- 325
		local ____temp_11 -- 326
		if target == nil then -- 326
			____temp_11 = nil -- 326
		else -- 326
			____temp_11 = resolveFeedLocation(____local, discover, target) -- 326
		end -- 326
		local location = ____temp_11 -- 326
		index = (location and location.tab) == next and location.index or 0 -- 327
		render() -- 328
	end -- 313
	local function activate(action) -- 330
		local item = current() -- 331
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or not item or preparing or syncConfirmation or managementOpen then -- 331
			return -- 332
		end -- 332
		if item.webPlayUrl then -- 332
			local url = action == "play" and item.webPlayUrl or item.sourceUrl -- 334
			if url then -- 334
				App:openURL(url) -- 335
			end -- 335
			return -- 336
		end -- 336
		item.launchError = nil -- 338
		local function done() -- 339
			returnEntry = item -- 339
			local ____temp_14 -- 339
			if action == "play" then -- 339
				____temp_14 = onPlay(item) -- 339
			else -- 339
				____temp_14 = onRemix(item) -- 339
			end -- 339
			return ____temp_14 -- 339
		end -- 339
		if item.kind == "local" or item.installed then -- 339
			done() -- 340
			return -- 340
		end -- 340
		preparing = true -- 341
		prepareProgress = 0 -- 342
		prepareTransferredBytes = 0 -- 343
		prepareCanceled = false -- 344
		prepareStatus = zh and "准备安装…" or "Preparing install…" -- 345
		render() -- 346
		local repairIncomplete = repairResourceId == item.id -- 347
		repairResourceId = "" -- 348
		prepare( -- 349
			item, -- 349
			repairIncomplete, -- 349
			function(progress, message, transferredBytes) -- 349
				if not isActive() then -- 349
					return -- 350
				end -- 350
				prepareProgress = math.max( -- 351
					0, -- 351
					math.min(1, progress) -- 351
				) -- 351
				if transferredBytes ~= nil then -- 351
					prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes) -- 352
				end -- 352
				prepareStatus = message -- 353
				render() -- 354
			end, -- 349
			function(success, ready, message, repairable) -- 355
				if not isActive() then -- 355
					return -- 356
				end -- 356
				preparing = false -- 357
				if not success or not ready then -- 357
					repairResourceId = repairable and item.id or "" -- 359
					prepareStatus = message or (zh and "安装失败，点击按钮重试" or "Install failed; tap to retry") -- 360
					render() -- 361
					return -- 362
				end -- 362
				item.fileName = ready.fileName -- 364
				item.workDir = ready.workDir -- 365
				item.installed = true -- 366
				prepareStatus = "" -- 367
				if HttpServer.wsConnectionCount == 0 and host.visible then -- 367
					done() -- 368
				else -- 368
					render() -- 369
				end -- 369
			end, -- 355
			function() return prepareCanceled end -- 370
		) -- 370
	end -- 330
	local function cancelPrepare() -- 372
		if not preparing or prepareCanceled then -- 372
			return -- 373
		end -- 373
		prepareCanceled = true -- 374
		prepareStatus = zh and "正在中断下载…" or "Canceling download…" -- 375
		render() -- 376
	end -- 372
	local function closeManagement() -- 378
		managementOpen = false -- 378
		render() -- 378
	end -- 378
	local function openManagement() -- 379
		local item = current() -- 380
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or not item or item.kind ~= "local" or preparing or transitioning or creating or createOpen or packagePanel or syncConfirmation then -- 380
			return -- 382
		end -- 382
		managementOpen = not managementOpen -- 383
		render() -- 384
	end -- 379
	local function dismissSyncConfirmation() -- 386
		syncConfirmation = nil -- 386
		render() -- 386
	end -- 386
	local function synchronize(item, force) -- 387
		if not options.sync or not item.resource or item.kind ~= "local" or preparing or not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 then -- 387
			return -- 389
		end -- 389
		syncConfirmation = nil -- 390
		managementOpen = false -- 391
		preparing = true -- 392
		synchronizing = true -- 393
		prepareProgress = 0 -- 394
		prepareTransferredBytes = 0 -- 395
		prepareCanceled = false -- 396
		prepareStatus = zh and "正在同步…" or "Synchronizing…" -- 397
		render() -- 398
		options.sync( -- 399
			item, -- 399
			force, -- 399
			function(progress, message, transferredBytes) -- 399
				if not isActive() then -- 399
					return -- 400
				end -- 400
				prepareProgress = math.max( -- 401
					0, -- 401
					math.min(1, progress) -- 401
				) -- 401
				prepareTransferredBytes = transferredBytes or prepareTransferredBytes -- 402
				prepareStatus = message -- 403
				render() -- 404
			end, -- 399
			function(success, ready, message, forceable) -- 405
				if not isActive() then -- 405
					return -- 406
				end -- 406
				preparing = false -- 407
				synchronizing = false -- 408
				if success and ready then -- 408
					____local = getLocalEntries(ready.workDir) -- 410
					discover = getDiscoverEntries() -- 411
					local sameEntry = __TS__ArrayFindIndex( -- 412
						____local, -- 412
						function(____, entry) return entry.fileName == item.fileName end -- 412
					) -- 412
					local sameResource = __TS__ArrayFindIndex( -- 413
						____local, -- 413
						function(____, entry) -- 413
							local ____opt_15 = entry.resource -- 413
							local ____temp_19 = ____opt_15 and ____opt_15.id -- 413
							local ____opt_17 = item.resource -- 413
							return ____temp_19 == (____opt_17 and ____opt_17.id) -- 413
						end -- 413
					) -- 413
					index = normalizeFeedIndex(sameEntry >= 0 and sameEntry or (sameResource >= 0 and sameResource or index), #____local) -- 414
					prepareStatus = message or (zh and "同步完成" or "Synchronized") -- 415
				else -- 415
					prepareStatus = message or (zh and "同步失败" or "Synchronization failed") -- 417
					if not force and forceable and not prepareCanceled then -- 417
						syncFailure = prepareStatus -- 419
						syncConfirmation = item -- 420
					end -- 420
				end -- 420
				render() -- 423
			end, -- 405
			function() return prepareCanceled or not isActive() end -- 424
		) -- 424
	end -- 387
	local function commit(action) -- 427
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or transitioning or syncConfirmation or managementOpen then -- 427
			return -- 428
		end -- 428
		if action == "play" or action == "remix" then -- 428
			local card = cardRef.current -- 430
			if card then -- 430
				card.position = Vec2.zero -- 431
			end -- 431
		end -- 431
		repeat -- 431
			local ____switch99 = action -- 431
			local ____cond99 = ____switch99 == "previous" or ____switch99 == "next" -- 431
			if ____cond99 then -- 431
				do -- 431
					returnEntry = nil -- 436
					local target = normalizeFeedIndex( -- 437
						index + (action == "next" and 1 or -1), -- 437
						#entries() -- 437
					) -- 437
					if target == index then -- 437
						local card = cardRef.current -- 439
						if card then -- 439
							card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 440
						end -- 440
						return -- 441
					end -- 441
					local duration = App.reducedMotion and 0 or 0.18 -- 443
					local function finish() -- 444
						if not isActive() then -- 444
							return -- 445
						end -- 445
						index = target -- 446
						transitioning = false -- 447
						App:vibrate(0.012) -- 448
						render() -- 449
					end -- 444
					local card = cardRef.current -- 451
					if duration > 0 and card then -- 451
						transitioning = true -- 453
						card:perform(Move( -- 454
							duration, -- 454
							card.position, -- 454
							Vec2(0, (action == "next" and 1 or -1) * App.safeArea.height), -- 454
							Ease.OutQuad -- 454
						)) -- 454
						thread(function() -- 455
							sleep(duration) -- 455
							finish() -- 455
						end) -- 455
					else -- 455
						finish() -- 456
					end -- 456
					return -- 457
				end -- 457
			end -- 457
			____cond99 = ____cond99 or ____switch99 == "play" -- 457
			if ____cond99 then -- 457
				activate("play") -- 459
				return -- 459
			end -- 459
			____cond99 = ____cond99 or ____switch99 == "remix" -- 459
			if ____cond99 then -- 459
				activate("remix") -- 460
				return -- 460
			end -- 460
			do -- 460
				return -- 461
			end -- 461
		until true -- 461
	end -- 427
	local function switchMode() -- 465
		if not isActive() or not host.visible or HttpServer.wsConnectionCount > 0 or preparing or creating or createOpen or packagePanel or transitioning or syncConfirmation or managementOpen or updatePanel or not options.onSwitchMode then -- 465
			return -- 466
		end -- 466
		leaving = true -- 467
		options.onSwitchMode() -- 468
	end -- 465
	host:slot("SwitchUIMode", switchMode) -- 470
	render = function() -- 471
		if not isActive() then -- 471
			return -- 472
		end -- 472
		catalogStatusView = nil -- 473
		local safeContentWidth = App.safeArea.width - 40 -- 475
		local shortLandscapeInputWidth = safeContentWidth - 12 - math.min( -- 476
			300, -- 476
			math.floor(safeContentWidth * 0.42) -- 476
		) -- 476
		local expectedInputWidth = App.safeArea.width >= 760 and App.safeArea.height < 500 and shortLandscapeInputWidth or safeContentWidth -- 477
		local ____createOpen_22 = createOpen -- 478
		if ____createOpen_22 then -- 478
			local ____opt_20 = createInputRef.current -- 478
			____createOpen_22 = (____opt_20 and ____opt_20.width) == expectedInputWidth -- 478
		end -- 478
		local keptInput = ____createOpen_22 and createInputRef.current or nil -- 478
		local restoreFocus = createInput.isFocused() -- 479
		if keptInput ~= nil then -- 479
			keptInput:removeFromParent(false) -- 480
		end -- 480
		if not keptInput then -- 480
			createInput.unmount() -- 482
			createInputRef = reference() -- 483
		end -- 483
		local createPanelRef = reference() -- 485
		host:removeAllChildren() -- 486
		host.scaleX = App.devicePixelRatio -- 487
		host.scaleY = App.devicePixelRatio -- 488
		local ____App_visualSize_25 = App.visualSize -- 489
		local width = ____App_visualSize_25.width -- 489
		local height = ____App_visualSize_25.height -- 489
		local safe = App.safeArea -- 490
		local left = safe.left -- 491
		local bottom = safe.bottom -- 492
		local usableWidth = safe.width -- 493
		local usableHeight = safe.height -- 494
		local wide = usableWidth >= 760 -- 495
		local updateHeaderExtra = Updater.getState().available and usableWidth < 400 and 44 or 0 -- 496
		local shortLandscape = wide and usableHeight < 500 -- 497
		local compact = not wide and usableHeight < 700 -- 498
		local compactLandscape = compact and usableWidth > usableHeight and usableHeight < 520 -- 499
		local landscapeTopLift = shortLandscape and 28 or 0 -- 500
		local data = entries() -- 501
		index = normalizeFeedIndex(index, #data) -- 502
		local item = current() -- 503
		local discoverEmptyTitle = catalogSyncing and (zh and "正在获取作品…" or "Loading games…") or (discoverError ~= "" and (zh and "作品目录加载失败" or "Could not load games") or (zh and "暂无移动作品" or "No mobile games yet")) -- 504
		rememberCurrent() -- 507
		local coverWidth = wide and math.min(usableWidth * 0.54, 680) or usableWidth - 32 -- 508
		local baseCoverHeight = wide and math.min(usableHeight - 118, coverWidth * 0.72) or (compact and math.min(usableHeight * (compactLandscape and 0.43 or 0.49), coverWidth * 0.72) or math.min(usableHeight * 0.54, coverWidth * 1.12)) -- 509
		local coverHeight = math.max(100, baseCoverHeight - updateHeaderExtra) -- 514
		local coverX = left + 16 -- 515
		local coverY = wide and bottom + (usableHeight - coverHeight) / 2 - 12 + landscapeTopLift or bottom + usableHeight - coverHeight - 82 - updateHeaderExtra -- 516
		local infoX = wide and coverX + coverWidth + 28 or left + 20 -- 517
		local infoWidth = wide and usableWidth - coverWidth - 72 or usableWidth - 40 -- 518
		local infoTop = wide and bottom + usableHeight - 122 + landscapeTopLift or coverY - (compactLandscape and 28 or 30) -- 519
		local descriptionY = infoTop - (compactLandscape and 38 or 58) -- 520
		local metadataY = infoTop - (wide and 136 or 118) -- 521
		local actionsY = bottom + (compactLandscape and 18 or 24) -- 522
		local gestureHintY = bottom + (compactLandscape and 88 or 92) -- 523
		local canSync = (item and item.kind) == "local" and item.resource ~= nil and options.sync ~= nil -- 524
		local canManage = (item and item.kind) == "local" and (canShare or canSync) -- 525
		local buttonWidth = wide and math.min(190, (infoWidth - 12) / 2) or (infoWidth - 12) / 2 -- 526
		local fontScale = mobileFontScale -- 527
		local cardIndices = getReusableCardIndices(index, #data) -- 528
		local headerRenderOrder = 1000 -- 529
		local ____toNode_72 = toNode -- 531
		local ____React_createElement_71 = React.createElement -- 531
		local ____array_70 = __TS__SparseArrayNew( -- 531
			"node", -- 531
			{ -- 531
				tag = "mobile-feed-scene", -- 531
				x = -width / 2, -- 531
				y = -height / 2, -- 531
				width = width, -- 531
				height = height, -- 531
				anchorX = 0, -- 531
				anchorY = 0, -- 531
				touchEnabled = true, -- 531
				onTapBegan = function() -- 531
					drag = Vec2.zero -- 541
					dragAxis = "none" -- 542
					local ____opt_30 = cardRef.current -- 542
					if ____opt_30 ~= nil then -- 542
						____opt_30:stopAllActions() -- 543
					end -- 543
					if indexRef.current then -- 543
						indexRef.current.opacity = 1 -- 544
					end -- 544
				end, -- 540
				onTapMoved = function(touch) -- 540
					drag = drag:add(touch.delta) -- 547
					if dragAxis == "none" and math.max( -- 547
						math.abs(drag.x), -- 548
						math.abs(drag.y) -- 548
					) >= 12 then -- 548
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 and "horizontal" or "vertical" -- 549
					end -- 549
					if cardRef.current then -- 549
						local offset = dragAxis == "horizontal" and Vec2(drag.x * 0.18, 0) or (dragAxis == "vertical" and Vec2(0, drag.y * 0.12) or Vec2.zero) -- 552
						cardRef.current.position = offset -- 553
						if indexRef.current then -- 553
							local headerBottom = bottom + usableHeight - 72 -- 555
							local indexTop = coverY + coverHeight - 14 + offset.y -- 556
							indexRef.current.opacity = dragAxis == "vertical" and math.max( -- 557
								0, -- 558
								math.min(1, (headerBottom - indexTop) / 16) -- 558
							) or 1 -- 558
						end -- 558
					end -- 558
				end, -- 546
				onTapEnded = function() -- 546
					local action = resolveFeedGesture(drag.x, drag.y, usableWidth, usableHeight) -- 564
					drag = Vec2.zero -- 565
					dragAxis = "none" -- 566
					if indexRef.current then -- 566
						indexRef.current.opacity = 1 -- 567
					end -- 567
					if action == "none" and cardRef.current then -- 567
						local card = cardRef.current -- 569
						card:perform(Move(App.reducedMotion and 0 or 0.16, card.position, Vec2.zero, Ease.OutQuad)) -- 570
					end -- 570
					commit(action) -- 572
				end, -- 563
				onMouseWheel = function(delta) return commit(delta.y > 0 and "previous" or "next") end -- 563
			}, -- 563
			React.createElement(VerticalGradient, {width = width, height = height, topColor = 4279572250, bottomColor = 4278848011}) -- 563
		) -- 563
		local ____React_createElement_68 = React.createElement -- 563
		local ____temp_66 = {visible = not projectIndexOpen} -- 563
		local ____createOpen_47 -- 578
		if createOpen then -- 578
			____createOpen_47 = nil -- 578
		else -- 578
			local ____temp_46 -- 578
			if item ~= nil then -- 578
				local ____React_createElement_45 = React.createElement -- 578
				local ____array_44 = __TS__SparseArrayNew( -- 578
					"node", -- 578
					{tag = "mobile-feed-card-" .. item.id, ref = cardRef, key = (tab .. "-") .. item.id}, -- 578
					__TS__ArrayMap( -- 579
						cardIndices, -- 579
						function(____, cardIndex) return React.createElement(Cover, { -- 579
							key = (tab .. "-") .. data[cardIndex + 1].id, -- 579
							entry = data[cardIndex + 1], -- 579
							x = coverX, -- 579
							y = coverY + (index - cardIndex) * usableHeight, -- 579
							width = coverWidth, -- 579
							height = coverHeight -- 579
						}) end -- 579
					), -- 579
					React.createElement( -- 579
						"node", -- 579
						{ -- 579
							tag = "mobile-feed-index", -- 579
							ref = indexRef, -- 579
							order = 10, -- 579
							renderGroup = true, -- 579
							x = coverX + coverWidth - 62, -- 579
							y = coverY + coverHeight - 40, -- 579
							width = 48, -- 579
							height = 26, -- 579
							anchorX = 0, -- 579
							anchorY = 0, -- 579
							touchEnabled = true, -- 579
							swallowTouches = true, -- 579
							onTapped = openProjectIndex -- 579
						}, -- 579
						React.createElement( -- 579
							"clip-node", -- 579
							{ -- 579
								width = 48, -- 579
								height = 26, -- 579
								anchorX = 0, -- 579
								anchorY = 0, -- 579
								stencil = React.createElement(RoundedStencil, {width = 48, height = 26, radius = 13}) -- 579
							}, -- 579
							React.createElement( -- 579
								"draw-node", -- 579
								nil, -- 579
								React.createElement( -- 579
									"verts-shape", -- 579
									{verts = { -- 579
										{ -- 592
											Vec2(0, 0), -- 592
											3759478296 -- 592
										}, -- 592
										{ -- 592
											Vec2(48, 0), -- 592
											3759478296 -- 592
										}, -- 592
										{ -- 592
											Vec2(48, 26), -- 592
											3761123122 -- 592
										}, -- 592
										{ -- 593
											Vec2(0, 0), -- 593
											3759478296 -- 593
										}, -- 593
										{ -- 593
											Vec2(48, 26), -- 593
											3761123122 -- 593
										}, -- 593
										{ -- 593
											Vec2(0, 26), -- 593
											3761123122 -- 593
										} -- 593
									}} -- 593
								) -- 593
							) -- 593
						), -- 593
						React.createElement( -- 593
							"draw-node", -- 593
							{x = 0.5, y = 0.5}, -- 593
							React.createElement( -- 593
								"polygon-shape", -- 593
								{ -- 593
									verts = roundedRectVerts(47, 25, 12.5), -- 593
									fillColor = 0, -- 593
									borderWidth = 0.5, -- 593
									borderColor = 2287425885 -- 593
								} -- 593
							) -- 593
						), -- 593
						React.createElement( -- 593
							"draw-node", -- 593
							{x = 18, y = 2}, -- 593
							React.createElement( -- 593
								"polygon-shape", -- 593
								{ -- 593
									verts = roundedRectVerts(12, 2, 1), -- 593
									fillColor = colors.brand -- 593
								} -- 593
							) -- 593
						), -- 593
						React.createElement( -- 593
							"label", -- 593
							{ -- 593
								x = 24, -- 593
								y = 13, -- 593
								fontName = fontName, -- 593
								fontSize = 11, -- 593
								text = (tostring(index + 1) .. " / ") .. tostring(#data), -- 593
								color3 = 14146531 -- 593
							} -- 593
						) -- 593
					), -- 593
					React.createElement( -- 593
						"label", -- 593
						{ -- 593
							tag = "mobile-feed-current-title", -- 593
							x = infoX, -- 593
							y = infoTop, -- 593
							anchorX = 0, -- 593
							anchorY = 0.5, -- 593
							fontName = fontName, -- 593
							fontSize = math.floor((wide and 30 or 25) * fontScale), -- 593
							text = item.title, -- 593
							textWidth = infoWidth - (canManage and 92 or 0), -- 593
							alignment = "Left", -- 593
							color3 = 16052712 -- 593
						} -- 593
					) -- 593
				) -- 593
				local ____canManage_32 -- 602
				if canManage then -- 602
					____canManage_32 = React.createElement(MobileButton, { -- 602
						tag = "mobile-feed-manage", -- 602
						x = infoX + infoWidth - 84, -- 602
						y = infoTop - 18, -- 602
						width = 84, -- 602
						height = 36, -- 602
						text = zh and "管理" or "Manage", -- 602
						fontSize = 13, -- 602
						onTapped = openManagement -- 602
					}) -- 602
				else -- 602
					____canManage_32 = nil -- 602
				end -- 602
				__TS__SparseArrayPush( -- 602
					____array_44, -- 602
					____canManage_32, -- 602
					React.createElement( -- 602
						"label", -- 602
						{ -- 602
							tag = "mobile-feed-description", -- 602
							x = infoX, -- 602
							y = descriptionY, -- 602
							anchorX = 0, -- 602
							anchorY = 0.5, -- 602
							fontName = fontName, -- 602
							fontSize = math.floor(15 * fontScale), -- 602
							text = conciseDescription(item.description, wide and 80 or (compact and 28 or 42)), -- 602
							textWidth = infoWidth, -- 602
							alignment = "Left", -- 602
							color3 = 11055037 -- 602
						} -- 602
					) -- 602
				) -- 602
				local ____temp_33 -- 605
				if compact or shortLandscape then -- 605
					____temp_33 = nil -- 605
				else -- 605
					____temp_33 = React.createElement( -- 605
						"node", -- 605
						{ -- 605
							x = infoX, -- 605
							y = metadataY, -- 605
							width = wide and 176 or 164, -- 605
							height = 28, -- 605
							anchorX = 0, -- 605
							anchorY = 0 -- 605
						}, -- 605
						React.createElement(RoundedSurface, { -- 605
							width = wide and 176 or 164, -- 605
							height = 28, -- 605
							radius = 14, -- 605
							topColor = 1714895165, -- 605
							bottomColor = 1713250082, -- 605
							borderWidth = 1, -- 605
							borderColor = 2288544366 -- 605
						}), -- 605
						React.createElement("label", { -- 605
							x = 12, -- 605
							y = 14, -- 605
							anchorX = 0, -- 605
							fontName = fontName, -- 605
							fontSize = 12, -- 605
							text = item.webPlayUrl and (zh and "发现  ·  在线试玩" or "Discover  ·  Web game") or (item.kind == "local" and (zh and "本地作品  ·  可 Remix" or "Local  ·  Remixable") or (item.installed and (zh and "发现  ·  已安装" or "Discover  ·  Installed") or (zh and "发现  ·  可安装" or "Discover  ·  Installable"))), -- 605
							textWidth = (wide and 176 or 164) - 24, -- 605
							alignment = "Left", -- 605
							color3 = 14475754 -- 605
						}) -- 605
					) -- 605
				end -- 605
				__TS__SparseArrayPush(____array_44, ____temp_33) -- 605
				local ____preparing_42 -- 611
				if preparing then -- 611
					local ____React_createElement_41 = React.createElement -- 611
					local ____array_40 = __TS__SparseArrayNew( -- 611
						"node", -- 611
						{ -- 611
							tag = "mobile-feed-download", -- 611
							x = infoX, -- 611
							y = actionsY, -- 611
							width = infoWidth, -- 611
							height = 48, -- 611
							anchorX = 0, -- 611
							anchorY = 0 -- 611
						}, -- 611
						React.createElement("label", { -- 611
							x = 0, -- 611
							y = 38, -- 611
							anchorX = 0, -- 611
							fontName = fontName, -- 611
							fontSize = 14, -- 611
							text = synchronizing and (zh and "正在同步" or "Synchronizing") or (zh and "正在下载" or "Downloading"), -- 611
							color3 = 16763955 -- 611
						}), -- 611
						React.createElement( -- 611
							"label", -- 611
							{ -- 611
								tag = "mobile-feed-download-percent", -- 611
								x = infoWidth - 92, -- 611
								y = 38, -- 611
								anchorX = 1, -- 611
								fontName = fontName, -- 611
								fontSize = 14, -- 611
								text = (tostring(math.floor(prepareProgress * 100)) .. "%") .. (prepareTransferredBytes > 0 and " · " .. formatTransferBytes(prepareTransferredBytes) or ""), -- 611
								color3 = 16763955 -- 611
							} -- 611
						) -- 611
					) -- 611
					local ____React_createElement_39 = React.createElement -- 611
					local ____temp_37 = { -- 611
						tag = "mobile-feed-download-track", -- 611
						width = infoWidth - 92, -- 611
						height = 8, -- 611
						y = 8, -- 611
						anchorX = 0, -- 611
						anchorY = 0 -- 611
					} -- 611
					local ____React_createElement_result_38 = React.createElement(RoundedSurface, {width = infoWidth - 92, height = 8, radius = 4, fillColor = 4281282868}) -- 611
					local ____React_createElement_36 = React.createElement -- 611
					local ____temp_35 = { -- 611
						tag = "mobile-feed-download-fill", -- 611
						width = (infoWidth - 92) * prepareProgress, -- 611
						height = 8, -- 611
						anchorX = 0, -- 611
						anchorY = 0 -- 611
					} -- 611
					local ____temp_34 -- 618
					if prepareProgress > 0 then -- 618
						____temp_34 = React.createElement(RoundedSurface, { -- 618
							width = (infoWidth - 92) * prepareProgress, -- 618
							height = 8, -- 618
							radius = 4, -- 618
							topColor = 4294958955, -- 618
							bottomColor = 4294950190 -- 618
						}) -- 618
					else -- 618
						____temp_34 = nil -- 618
					end -- 618
					__TS__SparseArrayPush( -- 618
						____array_40, -- 618
						____React_createElement_39( -- 618
							"node", -- 618
							____temp_37, -- 618
							____React_createElement_result_38, -- 618
							____React_createElement_36("node", ____temp_35, ____temp_34) -- 618
						), -- 618
						React.createElement(MobileButton, { -- 618
							tag = "mobile-feed-download-cancel", -- 618
							x = infoWidth - 80, -- 618
							y = 0, -- 618
							width = 80, -- 618
							height = 48, -- 618
							text = prepareCanceled and (zh and "中断中…" or "Canceling…") or (zh and "中断" or "Cancel"), -- 618
							fontSize = 13, -- 618
							danger = true, -- 618
							onTapped = cancelPrepare -- 618
						}) -- 618
					) -- 618
					____preparing_42 = ____React_createElement_41(__TS__SparseArraySpread(____array_40)) -- 618
				else -- 618
					____preparing_42 = React.createElement( -- 618
						"node", -- 618
						nil, -- 618
						React.createElement( -- 618
							MobileButton, -- 624
							{ -- 624
								tag = "mobile-feed-remix", -- 624
								x = infoX, -- 624
								y = actionsY, -- 624
								width = buttonWidth, -- 624
								text = item.webPlayUrl and (zh and "查看源码" or "View source") or (zh and "Remix 作品" or "Remix game"), -- 624
								fontSize = math.floor(16 * fontScale), -- 624
								primary = true, -- 624
								onTapped = function() return activate("remix") end -- 624
							} -- 624
						), -- 624
						React.createElement( -- 624
							MobileButton, -- 626
							{ -- 626
								tag = "mobile-feed-play", -- 626
								x = infoX + buttonWidth + 12, -- 626
								y = actionsY, -- 626
								width = buttonWidth, -- 626
								text = item.webPlayUrl and (zh and "在线试玩" or "Play online") or (zh and "试玩" or "Play"), -- 626
								fontSize = math.floor(17 * fontScale), -- 626
								onTapped = function() return activate("play") end -- 626
							} -- 626
						) -- 626
					) -- 626
				end -- 626
				__TS__SparseArrayPush(____array_44, ____preparing_42) -- 626
				local ____preparing_43 -- 629
				if preparing then -- 629
					____preparing_43 = React.createElement( -- 629
						"clip-node", -- 629
						{ -- 629
							tag = "mobile-feed-download-message-clip", -- 629
							x = infoX, -- 629
							y = gestureHintY - 10, -- 629
							width = infoWidth, -- 629
							height = 20, -- 629
							anchorX = 0, -- 629
							anchorY = 0, -- 629
							stencil = React.createElement(RoundedStencil, {width = infoWidth, height = 20, radius = 0}) -- 629
						}, -- 629
						React.createElement("label", { -- 629
							tag = "mobile-feed-download-message", -- 629
							x = 0, -- 629
							y = 10, -- 629
							anchorX = 0, -- 629
							fontName = fontName, -- 629
							fontSize = 12, -- 629
							text = (string.gsub(prepareStatus, "[\r\n]+", " ")), -- 629
							textWidth = -1, -- 629
							color3 = 11055037 -- 629
						}) -- 629
					) -- 629
				else -- 629
					____preparing_43 = React.createElement("label", { -- 629
						tag = "mobile-feed-gesture-hint", -- 629
						x = infoX, -- 629
						y = gestureHintY, -- 629
						anchorX = 0, -- 629
						anchorY = 0.5, -- 629
						fontName = fontName, -- 629
						fontSize = gamepadUsed and 11 or 14, -- 629
						text = prepareStatus ~= "" and prepareStatus or (item.launchError ~= nil and item.launchError or (item.webPlayUrl and (gamepadUsed and (zh and "↑↓ 浏览 · A 在线试玩 · X 查看源码 · Start 列表" or "↑↓ Browse · A Play online · X Source · Start List") or (zh and "上滑浏览  ·  右滑源码  ·  左滑在线试玩" or "Swipe up  ·  right Source  ·  left Web play")) or (gamepadUsed and (zh and "↑↓ 浏览 · A 确认 · X Remix · Start 列表 · Y 新建" or "↑↓ Browse · A Select · X Remix · Start List · Y New") or (zh and "上滑浏览  ·  右滑 Remix  ·  左滑试玩" or "Swipe up  ·  right Remix  ·  left Play")))), -- 629
						textWidth = infoWidth, -- 629
						alignment = "Left", -- 629
						color3 = item.launchError ~= nil and 16739179 or 11055037 -- 629
					}) -- 629
				end -- 629
				__TS__SparseArrayPush(____array_44, ____preparing_43) -- 629
				____temp_46 = ____React_createElement_45(__TS__SparseArraySpread(____array_44)) -- 629
			else -- 629
				____temp_46 = React.createElement( -- 629
					"node", -- 629
					nil, -- 629
					React.createElement("label", { -- 629
						x = left + usableWidth / 2, -- 629
						y = bottom + usableHeight / 2 + 20, -- 629
						fontName = fontName, -- 629
						fontSize = 22, -- 629
						text = tab == "discover" and discoverEmptyTitle or (zh and "没有可运行的本地作品" or "No runnable local games"), -- 629
						color3 = 16052712 -- 629
					}), -- 629
					React.createElement("label", { -- 629
						x = left + usableWidth / 2, -- 629
						y = bottom + usableHeight / 2 - 28, -- 629
						fontName = fontName, -- 629
						fontSize = 14, -- 629
						text = tab == "discover" and discoverError or (zh and "切换标签或稍后重试" or "Switch tabs or retry later"), -- 629
						textWidth = usableWidth - 48, -- 629
						color3 = tab == "discover" and discoverError ~= "" and 16739179 or 11055037 -- 629
					}) -- 629
				) -- 629
			end -- 629
			____createOpen_47 = ____temp_46 -- 578
		end -- 578
		local ____temp_48 -- 645
		if not createOpen and not item and tab == "local" then -- 645
			____temp_48 = React.createElement( -- 645
				"node", -- 645
				nil, -- 645
				React.createElement(MobileButton, { -- 645
					tag = "mobile-empty-new", -- 645
					x = left + 20, -- 645
					y = bottom + 24, -- 645
					width = (usableWidth - 52) / 2, -- 645
					text = zh and "新建作品" or "New game", -- 645
					onTapped = openCreate -- 645
				}), -- 645
				React.createElement( -- 645
					MobileButton, -- 647
					{ -- 647
						tag = "mobile-empty-import", -- 647
						x = left + 32 + (usableWidth - 52) / 2, -- 647
						y = bottom + 24, -- 647
						width = (usableWidth - 52) / 2, -- 647
						text = zh and "导入作品包" or "Import package", -- 647
						fontSize = 15, -- 647
						primary = true, -- 647
						onTapped = function() return openPackage("add", nil, true) end -- 647
					} -- 647
				) -- 647
			) -- 647
		else -- 647
			____temp_48 = nil -- 648
		end -- 648
		local ____temp_49 -- 649
		if not item and tab == "discover" and syncDiscover then -- 649
			____temp_49 = React.createElement( -- 649
				MobileButton, -- 649
				{ -- 649
					tag = "mobile-feed-empty-index", -- 649
					x = left + (usableWidth - 160) / 2, -- 649
					y = bottom + 24, -- 649
					width = 160, -- 649
					text = discoverError ~= "" and (zh and "重试" or "Retry") or (zh and "作品目录" or "Game index"), -- 649
					onTapped = function() -- 649
						if discoverError ~= "" then -- 649
							refreshDiscover(true) -- 651
						else -- 651
							openProjectIndex() -- 651
						end -- 651
					end -- 651
				} -- 651
			) -- 651
		else -- 651
			____temp_49 = nil -- 651
		end -- 651
		local ____React_createElement_54 = React.createElement -- 651
		local ____array_53 = __TS__SparseArrayNew("node", {tag = "mobile-feed-header", order = headerRenderOrder, visible = not syncConfirmation}) -- 651
		local ____Updater_getState_result_available_50 -- 653
		if Updater.getState().available then -- 653
			____Updater_getState_result_available_50 = React.createElement(MobileButton, { -- 653
				tag = "mobile-engine-update", -- 653
				x = left + usableWidth - (updateHeaderExtra > 0 and 56 or 136), -- 653
				y = bottom + usableHeight - 56 + landscapeTopLift, -- 653
				width = 44, -- 653
				height = 44, -- 653
				text = "↑", -- 653
				fontSize = 23, -- 653
				onTapped = openUpdate -- 653
			}) -- 653
		else -- 653
			____Updater_getState_result_available_50 = nil -- 653
		end -- 653
		__TS__SparseArrayPush(____array_53, ____Updater_getState_result_available_50) -- 653
		local ____options_onSwitchMode_51 -- 654
		if options.onSwitchMode then -- 654
			____options_onSwitchMode_51 = React.createElement( -- 654
				"node", -- 654
				{ -- 654
					tag = "mobile-ui-mode-switch", -- 654
					x = left + 12, -- 654
					y = bottom + usableHeight - 58 + landscapeTopLift, -- 654
					width = 72, -- 654
					height = 48, -- 654
					anchorX = 0, -- 654
					anchorY = 0, -- 654
					touchEnabled = true, -- 654
					swallowTouches = true, -- 654
					onTapped = switchMode -- 654
				}, -- 654
				React.createElement("label", { -- 654
					x = 0, -- 654
					y = 30, -- 654
					anchorX = 0, -- 654
					fontName = fontName, -- 654
					fontSize = 16, -- 654
					text = "DORA", -- 654
					color3 = preparing and 7831180 or 16763955 -- 654
				}), -- 654
				React.createElement("label", { -- 654
					x = 0, -- 654
					y = 10, -- 654
					anchorX = 0, -- 654
					fontName = fontName, -- 654
					fontSize = 10, -- 654
					text = zh and "切换传统界面" or "Classic UI", -- 654
					color3 = 7831180 -- 654
				}) -- 654
			) -- 654
		else -- 654
			____options_onSwitchMode_51 = nil -- 658
		end -- 658
		__TS__SparseArrayPush( -- 658
			____array_53, -- 658
			____options_onSwitchMode_51, -- 658
			React.createElement( -- 658
				"label", -- 658
				{ -- 658
					tag = "mobile-feed-discover-tab", -- 658
					x = left + usableWidth / 2 - 44, -- 658
					y = bottom + usableHeight - 34 + landscapeTopLift - updateHeaderExtra, -- 658
					fontName = fontName, -- 658
					fontSize = math.floor(17 * fontScale), -- 658
					text = zh and "发现" or "Discover", -- 658
					color3 = tab == "discover" and 16763955 or 11055037, -- 658
					touchEnabled = true, -- 658
					swallowTouches = true, -- 658
					onTapped = function() return setTab("discover") end -- 658
				} -- 658
			), -- 658
			React.createElement( -- 658
				"label", -- 658
				{ -- 658
					tag = "mobile-feed-local-tab", -- 658
					x = left + usableWidth / 2 + 44, -- 658
					y = bottom + usableHeight - 34 + landscapeTopLift - updateHeaderExtra, -- 658
					fontName = fontName, -- 658
					fontSize = math.floor(17 * fontScale), -- 658
					text = zh and "本地" or "Local", -- 658
					color3 = tab == "local" and 16763955 or 11055037, -- 658
					touchEnabled = true, -- 658
					swallowTouches = true, -- 658
					onTapped = function() -- 658
						____local = getLocalEntries() -- 664
						setTab("local") -- 664
					end -- 664
				} -- 664
			), -- 664
			React.createElement(RoundedSurface, { -- 664
				x = left + usableWidth / 2 + (tab == "discover" and -58 or 30), -- 664
				y = bottom + usableHeight - 56 + landscapeTopLift - updateHeaderExtra, -- 664
				width = 28, -- 664
				height = 3, -- 664
				radius = 1.5, -- 664
				fillColor = colors.brand, -- 664
				renderOrder = headerRenderOrder + 1 -- 664
			}) -- 664
		) -- 664
		local ____temp_52 -- 666
		if tab == "local" and options.createProject then -- 666
			____temp_52 = React.createElement( -- 666
				MobileNewButton, -- 666
				{ -- 666
					tag = "mobile-feed-create", -- 666
					x = left + usableWidth - (updateHeaderExtra > 0 and 138 or 82), -- 666
					y = bottom + usableHeight - 56 + landscapeTopLift, -- 666
					text = zh and "+ 新建" or "+ New", -- 666
					renderOrder = headerRenderOrder + 1, -- 666
					onTapped = function() return openPackage("add") end -- 666
				} -- 666
			) -- 666
		else -- 666
			____temp_52 = nil -- 668
		end -- 668
		__TS__SparseArrayPush(____array_53, ____temp_52) -- 668
		local ____React_createElement_54_result_67 = ____React_createElement_54(__TS__SparseArraySpread(____array_53)) -- 668
		local ____temp_56 -- 670
		if managementOpen and canManage and item then -- 670
			____temp_56 = (function() -- 670
				local menuWidth = math.min(208, infoWidth) -- 671
				local ____array_55 = __TS__SparseArrayNew(table.unpack(canShare and ({{ -- 671
					tag = "mobile-feed-share", -- 673
					text = zh and "分享作品" or "Share game", -- 673
					action = function() -- 673
						closeManagement() -- 673
						openPackage("share") -- 673
					end -- 673
				}}) or ({}))) -- 673
				__TS__SparseArrayPush( -- 673
					____array_55, -- 673
					table.unpack(canSync and ({{ -- 674
						tag = "mobile-feed-sync", -- 674
						text = zh and "同步上游" or "Sync upstream", -- 674
						action = function() -- 674
							managementOpen = false -- 674
							synchronize(item, false) -- 674
						end -- 674
					}}) or ({})) -- 674
				) -- 674
				local actions = {__TS__SparseArraySpread(____array_55)} -- 672
				local menuPadding = 12 -- 676
				local actionGap = 8 -- 677
				local menuHeight = menuPadding * 2 + #actions * 48 + (#actions - 1) * actionGap -- 678
				return React.createElement( -- 679
					"node", -- 679
					{ -- 679
						tag = "mobile-feed-management-menu", -- 679
						order = 1500, -- 679
						renderOrder = 1500, -- 679
						renderGroup = true, -- 679
						width = width, -- 679
						height = height, -- 679
						anchorX = 0, -- 679
						anchorY = 0, -- 679
						touchEnabled = true, -- 679
						swallowTouches = true, -- 679
						onTapped = closeManagement -- 679
					}, -- 679
					React.createElement( -- 679
						"draw-node", -- 679
						{x = width / 2, y = height / 2}, -- 679
						React.createElement("rect-shape", {width = width, height = height, fillColor = 855638016}) -- 679
					), -- 679
					React.createElement( -- 679
						"node", -- 679
						{ -- 679
							x = infoX + infoWidth - menuWidth, -- 679
							y = math.max(bottom + 16, infoTop - 26 - menuHeight), -- 679
							width = menuWidth, -- 679
							height = menuHeight, -- 679
							anchorX = 0, -- 679
							anchorY = 0, -- 679
							touchEnabled = true, -- 679
							swallowTouches = true -- 679
						}, -- 679
						React.createElement( -- 679
							"draw-node", -- 679
							{renderOrder = 1}, -- 679
							React.createElement( -- 679
								"polygon-shape", -- 679
								{ -- 679
									verts = roundedRectVerts(menuWidth, menuHeight, 16), -- 679
									fillColor = colors.panelRaised, -- 679
									borderWidth = 1, -- 679
									borderColor = colors.border -- 679
								} -- 679
							) -- 679
						), -- 679
						__TS__ArrayMap( -- 685
							actions, -- 685
							function(____, action, i) return React.createElement(OverlayActionButton, { -- 685
								key = action.tag, -- 685
								tag = action.tag, -- 685
								x = menuPadding, -- 685
								y = menuHeight - menuPadding - 48 - i * (48 + actionGap), -- 685
								width = menuWidth - menuPadding * 2, -- 685
								text = action.text, -- 685
								fontSize = 15, -- 685
								onTapped = action.action -- 685
							}) end -- 685
						) -- 685
					) -- 685
				) -- 685
			end)() -- 670
		else -- 670
			____temp_56 = nil -- 690
		end -- 690
		local ____syncConfirmation_57 -- 691
		if syncConfirmation then -- 691
			____syncConfirmation_57 = React.createElement( -- 691
				"node", -- 691
				{ -- 691
					tag = "mobile-feed-sync-confirmation", -- 691
					order = 2000, -- 691
					renderOrder = 2000, -- 691
					renderGroup = true, -- 691
					width = width, -- 691
					height = height, -- 691
					anchorX = 0, -- 691
					anchorY = 0, -- 691
					touchEnabled = true, -- 691
					swallowTouches = true, -- 691
					onTapped = function() -- 691
					end -- 692
				}, -- 692
				React.createElement( -- 692
					"draw-node", -- 692
					nil, -- 692
					React.createElement("rect-shape", { -- 692
						centerX = width / 2, -- 692
						centerY = height / 2, -- 692
						width = width, -- 692
						height = height, -- 692
						fillColor = 3490318859 -- 692
					}) -- 692
				), -- 692
				React.createElement( -- 692
					"node", -- 692
					{ -- 692
						x = left + (usableWidth - math.min(440, usableWidth - 24)) / 2, -- 692
						y = bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2, -- 692
						width = math.min(440, usableWidth - 24), -- 692
						height = math.min(310, usableHeight - 24), -- 692
						anchorX = 0, -- 692
						anchorY = 0 -- 692
					}, -- 692
					React.createElement( -- 692
						"draw-node", -- 692
						{renderOrder = 1}, -- 692
						React.createElement( -- 692
							"polygon-shape", -- 692
							{ -- 692
								verts = roundedRectVerts( -- 692
									math.min(440, usableWidth - 24), -- 696
									math.min(310, usableHeight - 24), -- 696
									24 -- 696
								), -- 696
								fillColor = 4279769371, -- 696
								borderWidth = 1, -- 696
								borderColor = 4283585624 -- 696
							} -- 696
						) -- 696
					), -- 696
					React.createElement( -- 696
						"label", -- 696
						{ -- 696
							x = 20, -- 696
							y = math.min(310, usableHeight - 24) - 32, -- 696
							anchorX = 0, -- 696
							fontName = fontName, -- 696
							fontSize = 20, -- 696
							text = zh and "同步失败，是否强制同步？" or "Sync failed. Force sync?", -- 696
							textWidth = math.min(440, usableWidth - 24) - 40, -- 696
							alignment = "Left", -- 696
							renderOrder = 2 -- 696
						} -- 696
					), -- 696
					React.createElement( -- 696
						"label", -- 696
						{ -- 696
							x = 20, -- 696
							y = math.min(310, usableHeight - 24) - 82, -- 696
							anchorX = 0, -- 696
							fontName = fontName, -- 696
							fontSize = 13, -- 696
							color3 = 11055037, -- 696
							text = conciseDescription(syncFailure, 90), -- 696
							textWidth = math.min(440, usableWidth - 24) - 40, -- 696
							alignment = "Left", -- 696
							renderOrder = 2 -- 696
						} -- 696
					), -- 696
					React.createElement( -- 696
						"label", -- 696
						{ -- 696
							x = 20, -- 696
							y = math.min(310, usableHeight - 24) - 158, -- 696
							anchorX = 0, -- 696
							fontName = fontName, -- 696
							fontSize = 14, -- 696
							color3 = 16757683, -- 696
							text = zh and "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" or "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone.", -- 696
							textWidth = math.min(440, usableWidth - 24) - 40, -- 696
							alignment = "Left", -- 696
							renderOrder = 2 -- 696
						} -- 696
					), -- 696
					React.createElement( -- 696
						OverlayActionButton, -- 705
						{ -- 705
							tag = "mobile-feed-sync-cancel", -- 705
							x = 20, -- 705
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 705
							text = zh and "保留本地" or "Keep local", -- 705
							onTapped = dismissSyncConfirmation -- 705
						} -- 705
					), -- 705
					React.createElement( -- 705
						OverlayActionButton, -- 707
						{ -- 707
							tag = "mobile-feed-sync-force", -- 707
							x = 32 + (math.min(440, usableWidth - 24) - 52) / 2, -- 707
							width = (math.min(440, usableWidth - 24) - 52) / 2, -- 707
							text = zh and "强制同步" or "Force sync", -- 707
							danger = true, -- 707
							onTapped = function() -- 707
								if syncConfirmation then -- 707
									synchronize(syncConfirmation, true) -- 708
								end -- 708
							end -- 708
						} -- 708
					) -- 708
				) -- 708
			) -- 708
		else -- 708
			____syncConfirmation_57 = nil -- 710
		end -- 710
		local ____createOpen_65 -- 711
		if createOpen then -- 711
			____createOpen_65 = (function() -- 711
				local sheetHeight = math.min(createSheetHeight, usableHeight - 64) -- 712
				local sheetWidth = usableWidth -- 713
				local contentWidth = sheetWidth - 40 -- 714
				local actionGap = 12 -- 715
				local actionsWidth = shortLandscape and math.min( -- 716
					300, -- 716
					math.floor(contentWidth * 0.42) -- 716
				) or contentWidth -- 716
				local inputWidth = shortLandscape and contentWidth - actionGap - actionsWidth or contentWidth -- 717
				local actionX = shortLandscape and 20 + inputWidth + actionGap or 20 -- 718
				local actionY = shortLandscape and sheetHeight - createInputTop - createInputHeight or 20 -- 719
				local cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 720
				local ____React_createElement_64 = React.createElement -- 720
				local ____array_63 = __TS__SparseArrayNew( -- 720
					"node", -- 720
					{ -- 720
						tag = "mobile-project-create-sheet", -- 720
						order = 10000, -- 720
						width = width, -- 720
						height = height, -- 720
						anchorX = 0, -- 720
						anchorY = 0, -- 720
						touchEnabled = true, -- 720
						swallowTouches = true -- 720
					}, -- 720
					React.createElement( -- 720
						"node", -- 720
						{ -- 720
							tag = "mobile-project-create-focus-observer", -- 720
							order = 1000, -- 720
							width = width, -- 720
							height = height, -- 720
							anchorX = 0, -- 720
							anchorY = 0, -- 720
							touchEnabled = true, -- 720
							swallowTouches = false, -- 720
							swallowMouseWheel = false, -- 720
							onTapFilter = function(touch) -- 720
								touch.enabled = false -- 724
								if not canEditCreate() then -- 724
									return -- 725
								end -- 725
								local input = createInputRef.current -- 726
								local point = input and input:convertToNodeSpace(touch.worldLocation) -- 727
								local inside = input and point and point.x >= 0 and point.y >= 0 and point.x <= input.width and point.y <= input.height -- 728
								dismissedCreateComposition = not inside and createInput.isComposing() -- 729
								if not inside then -- 729
									blurCreateInput() -- 730
								end -- 730
							end -- 723
						} -- 723
					), -- 723
					React.createElement( -- 723
						"draw-node", -- 723
						{ -- 723
							tag = "mobile-project-create-backdrop", -- 723
							order = 0, -- 723
							renderOrder = 0, -- 723
							x = width / 2, -- 723
							y = bottom + sheetHeight + (height - bottom - sheetHeight) / 2 -- 723
						}, -- 723
						React.createElement("rect-shape", {width = width, height = height - bottom - sheetHeight, fillColor = 2348810240}) -- 723
					) -- 723
				) -- 723
				local ____React_createElement_62 = React.createElement -- 723
				local ____array_61 = __TS__SparseArrayNew( -- 723
					"node", -- 723
					{ -- 723
						ref = createPanelRef, -- 723
						order = 10, -- 723
						renderOrder = 10, -- 723
						x = left, -- 723
						y = bottom, -- 723
						width = sheetWidth, -- 723
						height = sheetHeight, -- 723
						anchorX = 0, -- 723
						anchorY = 0, -- 723
						touchEnabled = true, -- 723
						swallowTouches = true -- 723
					}, -- 723
					React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 723
					React.createElement("label", { -- 723
						x = 20, -- 723
						y = sheetHeight - 24, -- 723
						anchorX = 0, -- 723
						anchorY = 1, -- 723
						fontName = fontName, -- 723
						fontSize = 22, -- 723
						text = zh and "新建项目" or "New project", -- 723
						color3 = 16052712 -- 723
					}), -- 723
					__TS__ArrayMap( -- 738
						{"typescript", "lua"}, -- 738
						function(____, language, i) return React.createElement( -- 738
							MobileChoiceButton, -- 738
							{ -- 738
								tag = "mobile-project-create-language-" .. language, -- 738
								x = 20 + i * 144, -- 738
								y = sheetHeight - 98, -- 738
								width = language == "lua" and 84 or 132, -- 738
								text = language == "lua" and "Lua" or "TypeScript", -- 738
								selected = createLanguage == language, -- 738
								renderOrder = 10, -- 738
								onTapped = function() -- 738
									if not canEditCreate() then -- 738
										return -- 742
									end -- 742
									blurCreateInput() -- 743
									createLanguage = language -- 743
									render() -- 743
								end -- 741
							} -- 741
						) end -- 741
					), -- 741
					React.createElement("label", { -- 741
						x = 20, -- 741
						y = sheetHeight - 110, -- 741
						anchorX = 0, -- 741
						anchorY = 1, -- 741
						fontName = fontName, -- 741
						fontSize = 14, -- 741
						text = zh and "项目名称" or "Project name", -- 741
						color3 = 11055037 -- 741
					}) -- 741
				) -- 741
				local ____keptInput_60 -- 746
				if keptInput then -- 746
					____keptInput_60 = nil -- 746
				else -- 746
					____keptInput_60 = React.createElement("node", { -- 746
						tag = "mobile-project-create-input", -- 746
						ref = createInputRef, -- 746
						renderOrder = 10, -- 746
						x = 20, -- 746
						y = sheetHeight - createInputTop - createInputHeight, -- 746
						width = inputWidth, -- 746
						height = createInputHeight, -- 746
						anchorX = 0, -- 746
						anchorY = 0, -- 746
						onMount = createInput.mount -- 746
					}) -- 746
				end -- 746
				__TS__SparseArrayPush( -- 746
					____array_61, -- 746
					____keptInput_60, -- 746
					React.createElement("label", { -- 746
						tag = "mobile-project-create-error", -- 746
						x = 20, -- 746
						y = shortLandscape and sheetHeight - createInputTop + 12 or sheetHeight - createInputTop - createInputHeight - 12, -- 746
						anchorX = 0, -- 746
						anchorY = 1, -- 746
						fontName = fontName, -- 746
						fontSize = 12, -- 746
						text = createError ~= "" and createError or (zh and ("将创建可运行的 " .. (createLanguage == "lua" and "Lua" or "TypeScript")) .. " 起始项目" or ("Creates a runnable " .. (createLanguage == "lua" and "Lua" or "TypeScript")) .. " starter project"), -- 746
						textWidth = inputWidth, -- 746
						alignment = "Left", -- 746
						color3 = createError ~= "" and 16739179 or 11055037 -- 746
					}), -- 746
					React.createElement(MobileButton, { -- 746
						tag = "mobile-project-create-cancel", -- 746
						x = actionX, -- 746
						y = actionY, -- 746
						width = cancelWidth, -- 746
						text = zh and "取消" or "Cancel", -- 746
						renderOrder = 10, -- 746
						onTapped = closeCreate -- 746
					}), -- 746
					React.createElement( -- 746
						MobileButton, -- 752
						{ -- 752
							tag = "mobile-project-create-submit", -- 752
							x = actionX + cancelWidth + actionGap, -- 752
							y = actionY, -- 752
							width = actionsWidth - cancelWidth - actionGap, -- 752
							text = creating and (zh and "创建中…" or "Creating…") or (zh and "创建并进入 Remix" or "Create and Remix"), -- 752
							primary = true, -- 752
							renderOrder = 10, -- 752
							onTapped = function() -- 752
								if not dismissedCreateComposition then -- 752
									submitCreate() -- 753
								end -- 753
								dismissedCreateComposition = false -- 753
							end -- 753
						} -- 753
					) -- 753
				) -- 753
				__TS__SparseArrayPush( -- 753
					____array_63, -- 753
					____React_createElement_62(__TS__SparseArraySpread(____array_61)) -- 753
				) -- 753
				return ____React_createElement_64(__TS__SparseArraySpread(____array_63)) -- 721
			end)() -- 711
		else -- 711
			____createOpen_65 = nil -- 756
		end -- 756
		__TS__SparseArrayPush( -- 756
			____array_70, -- 756
			____React_createElement_68( -- 756
				"node", -- 756
				____temp_66, -- 756
				____createOpen_47, -- 756
				____temp_48, -- 756
				____temp_49, -- 756
				____React_createElement_54_result_67, -- 756
				____temp_56, -- 756
				____syncConfirmation_57, -- 756
				____createOpen_65 -- 756
			) -- 756
		) -- 756
		local ____projectIndexOpen_69 -- 758
		if projectIndexOpen then -- 758
			____projectIndexOpen_69 = React.createElement( -- 758
				ProjectIndex, -- 758
				{ -- 758
					entries = entries(), -- 758
					kind = tab, -- 758
					current = current(), -- 758
					x = left, -- 758
					y = bottom, -- 758
					width = usableWidth, -- 758
					height = usableHeight, -- 758
					zh = zh, -- 758
					discoverEmptyTitle = discoverEmptyTitle, -- 758
					refreshing = catalogSyncing, -- 758
					refreshStatus = catalogStatus, -- 758
					onRefresh = syncDiscover and (function() return refreshDiscover(true) end) or nil, -- 758
					onStatusReady = function(____, update) -- 758
						catalogStatusView = update -- 761
					end, -- 761
					onClose = function() -- 761
						projectIndexOpen = false -- 762
						render() -- 762
					end, -- 762
					onSelect = function(____, entry) -- 762
						projectIndexOpen = false -- 764
						local location = resolveFeedLocation(____local, discover, entry) -- 765
						tab = location.tab -- 766
						index = location.index -- 766
						render() -- 767
					end -- 763
				} -- 763
			) -- 763
		else -- 763
			____projectIndexOpen_69 = nil -- 768
		end -- 768
		__TS__SparseArrayPush(____array_70, ____projectIndexOpen_69) -- 768
		local scene = ____toNode_72(____React_createElement_71(__TS__SparseArraySpread(____array_70))) -- 531
		if scene ~= nil then -- 531
			host:addChild(scene) -- 770
		end -- 770
		if keptInput and createPanelRef.current then -- 770
			keptInput.position = Vec2( -- 772
				20, -- 772
				math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight -- 772
			) -- 772
			createPanelRef.current:addChild(keptInput) -- 773
		end -- 773
		createInput.refresh() -- 775
		if restoreFocus and not keptInput and createOpen then -- 775
			createInput.focus(false) -- 776
		end -- 776
	end -- 471
	attachGamepad( -- 779
		host, -- 779
		{ -- 779
			initialTag = "mobile-feed-play", -- 780
			isEnabled = function() return isActive() and not updatePanel and not packagePanel and not preparing and not transitioning and not creating end, -- 781
			onActive = function() -- 782
				gamepadUsed = true -- 782
				render() -- 782
			end, -- 782
			onBack = function() -- 783
				if managementOpen then -- 783
					closeManagement() -- 783
				elseif syncConfirmation then -- 783
					dismissSyncConfirmation() -- 783
				elseif createInput.isFocused() then -- 783
					blurCreateInput() -- 783
				elseif createOpen then -- 783
					closeCreate() -- 783
				else -- 783
					switchMode() -- 783
				end -- 783
			end, -- 783
			onActivate = function(target) -- 784
				if target.tag == "mobile-project-create-input" then -- 784
					target:emit("GamepadActivate") -- 785
				else -- 785
					if createInput.isComposing() then -- 785
						blurCreateInput() -- 787
						return -- 787
					end -- 787
					blurCreateInput() -- 788
					dismissedCreateComposition = false -- 789
					target:emit("Tapped") -- 790
				end -- 790
			end, -- 784
			onButton = function(button) -- 793
				if createOpen or syncConfirmation or managementOpen then -- 793
					return false -- 794
				end -- 794
				repeat -- 794
					local ____switch170 = button -- 794
					local ____cond170 = ____switch170 == "dpup" -- 794
					if ____cond170 then -- 794
						commit("previous") -- 796
						return true -- 796
					end -- 796
					____cond170 = ____cond170 or ____switch170 == "dpdown" -- 796
					if ____cond170 then -- 796
						commit("next") -- 797
						return true -- 797
					end -- 797
					____cond170 = ____cond170 or ____switch170 == "leftshoulder" -- 797
					if ____cond170 then -- 797
						setTab("discover") -- 798
						return true -- 798
					end -- 798
					____cond170 = ____cond170 or ____switch170 == "rightshoulder" -- 798
					if ____cond170 then -- 798
						setTab("local") -- 799
						return true -- 799
					end -- 799
					____cond170 = ____cond170 or ____switch170 == "x" -- 799
					if ____cond170 then -- 799
						commit("remix") -- 800
						return true -- 800
					end -- 800
					____cond170 = ____cond170 or ____switch170 == "y" -- 800
					if ____cond170 then -- 800
						local ____opt_73 = findGamepadNode(host, "mobile-feed-create") -- 800
						if ____opt_73 ~= nil then -- 800
							____opt_73:emit("Tapped") -- 801
						end -- 801
						return true -- 801
					end -- 801
					____cond170 = ____cond170 or ____switch170 == "start" -- 801
					if ____cond170 then -- 801
						openProjectIndex() -- 802
						return true -- 802
					end -- 802
					do -- 802
						return false -- 803
					end -- 803
				until true -- 803
			end -- 793
		} -- 793
	) -- 793
	host:onAppChange(function(setting) -- 807
		if setting == "Locale" then -- 807
			local activeEntry = current() -- 809
			managementOpen = false -- 810
			zh = (string.match(App.locale, "^zh")) ~= nil -- 811
			____local = getLocalEntries() -- 812
			discover = getDiscoverEntries() -- 813
			local location = resolveFeedLocation(____local, discover, activeEntry) -- 814
			tab = location.tab -- 815
			index = location.index -- 816
			render() -- 817
		elseif setting == "Size" then -- 817
			render() -- 818
		end -- 818
	end) -- 807
	host:onAppEvent(function(event) -- 820
		if event == "BackButton" then -- 820
			if managementOpen then -- 820
				closeManagement() -- 822
			elseif syncConfirmation then -- 822
				dismissSyncConfirmation() -- 823
			elseif projectIndexOpen then -- 823
				projectIndexOpen = false -- 824
				render() -- 824
			elseif createOpen and not creating then -- 824
				closeCreate() -- 825
			end -- 825
		elseif event == "WillEnterBackground" or event == "DidEnterBackground" then -- 825
			blurCreateInput() -- 826
		end -- 826
	end) -- 820
	host:onCleanup(function() -- 828
		if updatePanel ~= nil then -- 828
			updatePanel:removeFromParent(true) -- 828
		end -- 828
		blurCreateInput() -- 828
		active = false -- 828
		if packagePanel ~= nil then -- 828
			packagePanel:removeFromParent(true) -- 828
		end -- 828
		packagePanel = nil -- 828
	end) -- 828
	host:slot( -- 829
		"RestoreFeedEntry", -- 829
		function(entry) -- 829
			if not isActive() or HttpServer.wsConnectionCount > 0 then -- 829
				return -- 830
			end -- 830
			managementOpen = false -- 831
			returnEntry = entry -- 832
			____local = getLocalEntries() -- 833
			discover = getDiscoverEntries() -- 834
			local location = resolveFeedLocation(____local, discover, entry) -- 835
			tab = location.tab -- 836
			index = location.index -- 837
			render() -- 838
		end -- 829
	) -- 829
	host:slot("SuspendLocalUI", blurCreateInput) -- 840
	host:slot( -- 841
		"ResumeLocalUI", -- 841
		function() -- 841
			leaving = false -- 841
			render() -- 841
		end -- 841
	) -- 841
	refreshDiscover = function(force) -- 842
		if not syncDiscover or catalogSyncing or not isActive() then -- 842
			return -- 843
		end -- 843
		catalogSyncing = true -- 844
		catalogStatus = zh and "正在同步资源目录…" or "Syncing Catalog…" -- 845
		discoverError = "" -- 846
		render() -- 847
		syncDiscover( -- 848
			function(message) -- 848
				if not isActive() then -- 848
					return -- 849
				end -- 849
				catalogStatus = message -- 850
				if catalogStatusView ~= nil then -- 850
					catalogStatusView(message) -- 851
				end -- 851
			end, -- 848
			function(success, message) -- 852
				if not isActive() then -- 852
					return -- 853
				end -- 853
				catalogSyncing = false -- 854
				catalogStatus = success and (zh and "目录已更新" or "Catalog updated") or (zh and "刷新失败：" or "Refresh failed: ") .. (message or (zh and "请重试" or "Try again")) -- 855
				local ____force_81 -- 856
				if force then -- 856
					____force_81 = current() -- 856
				else -- 856
					____force_81 = returnEntry or rememberedEntries[tab] or current() -- 856
				end -- 856
				local selected = ____force_81 -- 856
				local previousCount = #discover -- 857
				local refreshed = getDiscoverEntries() -- 858
				if success or #refreshed > 0 then -- 858
					discover = refreshed -- 859
				end -- 859
				discoverError = success and "" or (message ~= nil and message ~= "" and message or (zh and "资源目录同步失败" or "Catalog sync failed")) -- 860
				if not force and not projectIndexOpen then -- 860
					tab = resolveDiscoverRefreshTab( -- 863
						tab, -- 863
						userSelectedTab, -- 863
						previousCount, -- 863
						#discover, -- 863
						#____local -- 863
					) -- 863
				end -- 863
				if selected ~= nil then -- 863
					local location = resolveFeedLocation(____local, discover, selected) -- 865
					if location.tab == tab then -- 865
						index = location.index -- 866
					end -- 866
				end -- 866
				index = normalizeFeedIndex( -- 868
					index, -- 868
					#entries() -- 868
				) -- 868
				render() -- 869
			end, -- 852
			force -- 870
		) -- 870
	end -- 842
	if syncDiscover then -- 842
		refreshDiscover(false) -- 872
	else -- 872
		render() -- 873
	end -- 873
	return host -- 874
end -- 124
return ____exports -- 124