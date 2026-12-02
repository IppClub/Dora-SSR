-- [tsx]: LLMSetup.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local compactText, activeSetup -- 1
local ____Motion = require("Dev.Mobile.Motion") -- 1
local pressFeedback = ____Motion.pressFeedback -- 1
local ____Visual = require("Dev.Mobile.Visual") -- 2
local GoIcon = ____Visual.GoIcon -- 2
local ____Theme = require("Dev.Mobile.Theme") -- 3
local goTheme = ____Theme.goTheme -- 3
local ____DoraX = require("DoraX") -- 4
local React = ____DoraX.React -- 4
local reference = ____DoraX.reference -- 4
local toNode = ____DoraX.toNode -- 4
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 5
local attachGamepad = ____Gamepad.attachGamepad -- 5
local ____Dora = require("Dora") -- 6
local App = ____Dora.App -- 6
local DB = ____Dora.DB -- 6
local Director = ____Dora.Director -- 6
local Ease = ____Dora.Ease -- 6
local HttpServer = ____Dora.HttpServer -- 6
local Label = ____Dora.Label -- 6
local Move = ____Dora.Move -- 6
local Node = ____Dora.Node -- 6
local Opacity = ____Dora.Opacity -- 6
local sleep = ____Dora.sleep -- 6
local Spawn = ____Dora.Spawn -- 6
local thread = ____Dora.thread -- 6
local Vec2 = ____Dora.Vec2 -- 6
local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 7
local ____LLMConfigMigration = require("Agent.Config.LLMConfigMigration") -- 8
local upgradeLLMConfig = ____LLMConfigMigration.upgradeLLMConfig -- 8
local ____Defaults = require("Agent.Config.Defaults") -- 9
local AGENT_DEFAULTS = ____Defaults.AGENT_DEFAULTS -- 9
local ____ProviderPresets = require("Agent.Config.ProviderPresets") -- 10
local LLM_PROVIDER_PRESETS = ____ProviderPresets.LLM_PROVIDER_PRESETS -- 10
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 11
local mobileFontScale = ____Accessibility.mobileFontScale -- 11
local ____Controls = require("Dev.Mobile.Controls") -- 12
local MobileButton = ____Controls.MobileButton -- 12
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 12
local ____TextInput = require("Dev.Mobile.TextInput") -- 13
local createTextInput = ____TextInput.createTextInput -- 13
local inputLength = ____TextInput.inputLength -- 13
local inputSlice = ____TextInput.inputSlice -- 13
local ____Visual = require("Dev.Mobile.Visual") -- 14
local RoundedSurface = ____Visual.SceneSurface -- 14
function compactText(value, limit) -- 421
	local length = (utf8.len(value)) or 0 -- 422
	if length <= limit then -- 422
		return value -- 423
	end -- 423
	local stop = utf8.offset(value, limit) or #value -- 424
	return string.sub(value, 1, stop - 1) .. "…" -- 425
end -- 425
____exports.mobileLLMPresets = __TS__ArrayMap( -- 41
	LLM_PROVIDER_PRESETS, -- 41
	function(____, preset) return __TS__ObjectAssign({}, preset, {maxTokens = AGENT_DEFAULTS.llmMaxTokens}) end -- 41
) -- 41
local fontName = goTheme.font -- 46
local function trim(value) -- 47
	return (string.match(value, "^%s*(.-)%s*$")) or "" -- 47
end -- 47
local function endpointOrigin(url) -- 48
	return (string.match( -- 48
		string.lower(url), -- 48
		"^https?://[^/?#]+" -- 48
	)) or url -- 48
end -- 48
____exports.isMobileLLMOpen = function() return activeSetup ~= nil and activeSetup.parent ~= nil end -- 49
local function ensureLLMConfigTable() -- 53
	DB:exec("CREATE TABLE IF NOT EXISTS LLMConfig(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tname TEXT NOT NULL, url TEXT NOT NULL, model TEXT NOT NULL, api_key TEXT NOT NULL,\n\t\tcontext_window INTEGER NOT NULL DEFAULT 64000, temperature REAL NOT NULL DEFAULT 0.1,\n\t\tmax_tokens INTEGER NOT NULL DEFAULT 64000, reasoning_effort TEXT NOT NULL DEFAULT '',\n\t\tcustom_options TEXT NOT NULL DEFAULT '', supports_function_calling INTEGER NOT NULL DEFAULT 1,\n\t\tactive INTEGER NOT NULL DEFAULT 1, created_at INTEGER, updated_at INTEGER\n\t)") -- 54
	upgradeLLMConfig() -- 62
end -- 53
local function uniqueConfigName(base) -- 65
	local rows = DB:query("select name from LLMConfig") -- 66
	local names = __TS__ArrayMap( -- 67
		rows or ({}), -- 67
		function(____, row) return tostring(row[1]) end -- 67
	) -- 67
	if __TS__ArrayIndexOf(names, base) < 0 then -- 67
		return base -- 68
	end -- 68
	local suffix = 2 -- 69
	while __TS__ArrayIndexOf( -- 69
		names, -- 70
		(base .. " ") .. tostring(suffix) -- 70
	) >= 0 do -- 70
		suffix = suffix + 1 -- 70
	end -- 70
	return (base .. " ") .. tostring(suffix) -- 71
end -- 65
function ____exports.hasMobileLLMConfig() -- 74
	ensureLLMConfigTable() -- 75
	local rows = DB:query("select id from LLMConfig limit 1") -- 76
	return rows ~= nil and #rows > 0 -- 77
end -- 74
function ____exports.startMobileLLMSetup(options) -- 80
	local render -- 80
	if activeSetup ~= nil then -- 80
		activeSetup:removeFromParent(true) -- 81
	end -- 81
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 83
	local host = Node() -- 84
	host.tag = "mobile-llm-setup" -- 85
	host.order = 10000 -- 86
	host.renderGroup = true -- 87
	host.scaleX = App.devicePixelRatio -- 88
	host.scaleY = App.devicePixelRatio -- 89
	host:addTo(Director.systemUI) -- 90
	activeSetup = host -- 91
	local presetIndex = 0 -- 92
	local apiKey = "" -- 93
	local ____error = "" -- 94
	local disposed = false -- 95
	local errorRef = reference() -- 96
	local function setError(message) -- 97
		____error = message -- 98
		if errorRef.current then -- 98
			errorRef.current.text = message -- 99
		end -- 99
	end -- 97
	local function canEdit() -- 101
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 101
	end -- 101
	local keyInput = createTextInput({ -- 102
		fontSize = math.floor(15 * mobileFontScale), -- 103
		singleLine = true, -- 104
		isSecure = function() return true end, -- 105
		getText = function() return apiKey end, -- 106
		setText = function(value) -- 107
			apiKey = value -- 108
			setError("") -- 109
		end, -- 107
		getPlaceholder = function() return "sk-…" end, -- 111
		isEnabled = canEdit, -- 112
		onReturn = function() return true end -- 113
	}) -- 113
	local function blurInputs() -- 115
		return keyInput.blur() -- 115
	end -- 115
	local function close() -- 116
		if disposed then -- 116
			return -- 117
		end -- 117
		disposed = true -- 118
		blurInputs() -- 119
		local function finish() -- 120
			host:removeFromParent(true) -- 121
			if activeSetup == host then -- 121
				activeSetup = nil -- 122
			end -- 122
			local ____opt_2 = options.onClose -- 122
			if ____opt_2 ~= nil then -- 122
				____opt_2() -- 123
			end -- 123
		end -- 120
		if App.reducedMotion then -- 120
			finish() -- 125
		else -- 125
			host:perform(Opacity(0.16, host.opacity, 0)) -- 127
			thread(function() -- 128
				sleep(0.16) -- 129
				finish() -- 130
			end) -- 128
		end -- 128
	end -- 116
	local function choose(delta) -- 134
		local nextIndex = (presetIndex + delta + #____exports.mobileLLMPresets) % #____exports.mobileLLMPresets -- 135
		if endpointOrigin(____exports.mobileLLMPresets[presetIndex + 1].url) ~= endpointOrigin(____exports.mobileLLMPresets[nextIndex + 1].url) then -- 135
			apiKey = "" -- 136
		end -- 136
		presetIndex = nextIndex -- 137
		____error = "" -- 138
		blurInputs() -- 139
		render() -- 140
	end -- 134
	local function save() -- 142
		if not canEdit() or keyInput.isComposing() then -- 142
			return -- 143
		end -- 143
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 144
		local key = trim(apiKey) -- 145
		if key == "" then -- 145
			setError(zh and "请粘贴 API Key" or "Paste an API key") -- 147
			return -- 148
		end -- 148
		ensureLLMConfigTable() -- 150
		local now = os.time() -- 151
		local name = uniqueConfigName(preset.name) -- 152
		local affected = DB:exec("insert into LLMConfig(\n\t\t\tname, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort,\n\t\t\tcustom_options, active, created_at, updated_at\n\t\t) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 153
			name, -- 158
			preset.url, -- 158
			preset.model, -- 158
			key, -- 158
			preset.contextWindow, -- 158
			0.1, -- 158
			preset.maxTokens, -- 158
			"", -- 158
			preset.customOptions, -- 159
			1, -- 159
			now, -- 159
			now -- 159
		}) -- 159
		if affected < 0 then -- 159
			setError(zh and "配置保存失败，请重试" or "Could not save the configuration") -- 162
			return -- 163
		end -- 163
		local rows = DB:query("select last_insert_rowid()") -- 165
		local ____temp_4 -- 166
		if rows and #rows > 0 then -- 166
			____temp_4 = tonumber(rows[1][1]) -- 166
		else -- 166
			____temp_4 = nil -- 166
		end -- 166
		local id = ____temp_4 -- 166
		if not id then -- 166
			setError(zh and "无法读取新配置" or "Could not read the new configuration") -- 168
			return -- 169
		end -- 169
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 171
		options.onSaved(id) -- 172
		close() -- 173
	end -- 142
	render = function() -- 175
		if disposed then -- 175
			return -- 176
		end -- 176
		keyInput.unmount() -- 177
		host:removeAllChildren() -- 178
		host.scaleX = App.devicePixelRatio -- 179
		host.scaleY = App.devicePixelRatio -- 180
		local ____App_visualSize_5 = App.visualSize -- 181
		local width = ____App_visualSize_5.width -- 181
		local height = ____App_visualSize_5.height -- 181
		local safe = App.safeArea -- 182
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 183
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 184
		local sheetHeight = shortLandscape and math.min(240, safe.height - 16) or math.min(300, safe.height - 20) -- 185
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 186
		local bottom = safe.y -- 187
		local contentWidth = sheetWidth - 40 -- 188
		local fieldGap = 12 -- 189
		local fieldWidth = shortLandscape and math.floor((contentWidth - fieldGap) / 2) or contentWidth -- 190
		local keyButtonWidth = 92 -- 191
		local keyX = shortLandscape and 20 + fieldWidth + fieldGap or 20 -- 192
		local keyWidth = fieldWidth - keyButtonWidth - fieldGap -- 193
		local keyHeight = 44 -- 194
		local labelOffsetY = keyHeight + 6 -- 195
		local providerY = sheetHeight - 126 -- 196
		local keyY = shortLandscape and providerY or sheetHeight - 204 -- 197
		local actionGap = 12 -- 198
		local cancelWidth = math.floor((contentWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 199
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 200
		local scene = toNode(React.createElement( -- 201
			"node", -- 201
			{ -- 201
				order = 10000, -- 201
				x = -width / 2, -- 201
				y = -height / 2, -- 201
				width = width, -- 201
				height = height, -- 201
				anchorX = 0, -- 201
				anchorY = 0 -- 201
			}, -- 201
			React.createElement( -- 201
				"node", -- 201
				{ -- 201
					tag = "mobile-llm-setup-backdrop", -- 201
					width = width, -- 201
					height = height, -- 201
					anchorX = 0, -- 201
					anchorY = 0, -- 201
					touchEnabled = true, -- 201
					swallowTouches = true, -- 201
					onTapped = close -- 201
				}, -- 201
				React.createElement(RoundedSurface, { -- 201
					width = width, -- 201
					height = height, -- 201
					radius = 0, -- 201
					fillColor = goTheme.scrim, -- 201
					renderOrder = 0 -- 201
				}) -- 201
			), -- 201
			React.createElement( -- 201
				"node", -- 201
				{ -- 201
					tag = "mobile-llm-sheet", -- 201
					order = 10, -- 201
					x = left, -- 201
					y = bottom, -- 201
					width = sheetWidth, -- 201
					height = sheetHeight, -- 201
					anchorX = 0, -- 201
					anchorY = 0, -- 201
					touchEnabled = true, -- 201
					swallowTouches = true -- 201
				}, -- 201
				React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 201
				React.createElement("label", { -- 201
					x = 20, -- 201
					y = sheetHeight - 24, -- 201
					anchorX = 0, -- 201
					anchorY = 1, -- 201
					fontName = goTheme.headingFont, -- 201
					fontSize = 18, -- 201
					text = zh and "从模板新增配置" or "Add from template", -- 201
					color3 = goTheme.text -- 201
				}), -- 201
				React.createElement( -- 201
					"label", -- 201
					{ -- 201
						x = sheetWidth - 20, -- 201
						y = sheetHeight - 24, -- 201
						anchorX = 1, -- 201
						anchorY = 1, -- 201
						fontName = fontName, -- 201
						fontSize = 12, -- 201
						text = compactText(preset.model, shortLandscape and 42 or 24), -- 201
						color3 = goTheme.muted -- 201
					} -- 201
				), -- 201
				React.createElement("label", { -- 201
					x = 20, -- 201
					y = providerY + labelOffsetY, -- 201
					anchorX = 0, -- 201
					anchorY = 0, -- 201
					fontName = fontName, -- 201
					fontSize = 14, -- 201
					text = zh and "配置模板" or "Template", -- 201
					color3 = goTheme.muted -- 201
				}), -- 201
				React.createElement( -- 201
					MobileButton, -- 258
					{ -- 258
						tag = "mobile-llm-provider-prev", -- 258
						x = 20, -- 258
						y = providerY, -- 258
						width = 48, -- 258
						text = "", -- 258
						icon = "back", -- 258
						renderOrder = 10, -- 258
						onTapped = function() return choose(-1) end -- 258
					} -- 258
				), -- 258
				React.createElement( -- 258
					MobileButton, -- 268
					{ -- 268
						tag = "mobile-llm-provider", -- 268
						x = 80, -- 268
						y = providerY, -- 268
						width = fieldWidth - 120, -- 268
						text = preset.name, -- 268
						renderOrder = 10, -- 268
						onTapped = function() return choose(1) end -- 268
					} -- 268
				), -- 268
				React.createElement( -- 268
					MobileButton, -- 277
					{ -- 277
						tag = "mobile-llm-provider-next", -- 277
						x = 20 + fieldWidth - 48, -- 277
						y = providerY, -- 277
						width = 48, -- 277
						text = "", -- 277
						icon = "next", -- 277
						renderOrder = 10, -- 277
						onTapped = function() return choose(1) end -- 277
					} -- 277
				), -- 277
				React.createElement("label", { -- 277
					tag = "mobile-llm-key-label", -- 277
					x = keyX, -- 277
					y = keyY + labelOffsetY, -- 277
					anchorX = 0, -- 277
					anchorY = 0, -- 277
					fontName = fontName, -- 277
					fontSize = 14, -- 277
					text = "API Key", -- 277
					color3 = goTheme.muted -- 277
				}), -- 277
				React.createElement("node", { -- 277
					tag = "mobile-llm-key", -- 277
					renderOrder = 10, -- 277
					x = keyX, -- 277
					y = keyY, -- 277
					width = keyWidth, -- 277
					height = keyHeight, -- 277
					anchorX = 0, -- 277
					anchorY = 0, -- 277
					onMount = keyInput.mount -- 277
				}), -- 277
				React.createElement( -- 277
					MobileButton, -- 299
					{ -- 299
						tag = "mobile-llm-paste", -- 299
						x = keyX + keyWidth + fieldGap, -- 299
						y = keyY - 2, -- 299
						width = keyButtonWidth, -- 299
						text = zh and "粘贴" or "Paste", -- 299
						renderOrder = 10, -- 299
						onTapped = function() -- 299
							if not keyInput.pasteFromClipboard(true) then -- 299
								setError(zh and "剪贴板为空" or "Clipboard is empty") -- 307
							end -- 307
						end -- 306
					} -- 306
				), -- 306
				React.createElement("label", { -- 306
					tag = "mobile-llm-error", -- 306
					ref = errorRef, -- 306
					x = 20, -- 306
					y = 78, -- 306
					anchorX = 0, -- 306
					fontName = fontName, -- 306
					fontSize = 12, -- 306
					text = ____error, -- 306
					textWidth = contentWidth, -- 306
					alignment = "Left", -- 306
					color3 = goTheme.danger -- 306
				}), -- 306
				React.createElement(MobileButton, { -- 306
					tag = "mobile-llm-cancel", -- 306
					x = 20, -- 306
					y = 20, -- 306
					width = cancelWidth, -- 306
					text = zh and "返回" or "Back", -- 306
					renderOrder = 10, -- 306
					onTapped = close -- 306
				}), -- 306
				React.createElement(MobileButton, { -- 306
					tag = "mobile-llm-save", -- 306
					x = 20 + cancelWidth + actionGap, -- 306
					y = 20, -- 306
					width = contentWidth - cancelWidth - actionGap, -- 306
					text = zh and "新增并使用" or "Add and use", -- 306
					primary = true, -- 306
					renderOrder = 10, -- 306
					onTapped = save -- 306
				}) -- 306
			) -- 306
		)) -- 306
		if scene then -- 306
			host:addChild(scene) -- 345
		end -- 345
	end -- 175
	attachGamepad( -- 347
		host, -- 347
		{ -- 347
			initialTag = "mobile-llm-provider", -- 348
			onBack = function() -- 349
				if keyInput.isFocused() then -- 349
					keyInput.blur() -- 350
				else -- 350
					close() -- 351
				end -- 351
			end -- 349
		} -- 349
	) -- 349
	host:onAppChange(function(setting) -- 354
		if setting == "Locale" then -- 354
			zh = (string.match(App.locale, "^zh")) ~= nil -- 355
		end -- 355
		if setting == "Size" or setting == "Locale" then -- 355
			render() -- 356
		end -- 356
	end) -- 354
	host:onAppEvent(function(event) -- 358
		if event == "BackButton" then -- 358
			close() -- 359
		end -- 359
	end) -- 358
	host:onCleanup(function() -- 361
		disposed = true -- 362
		if activeSetup == host then -- 362
			activeSetup = nil -- 363
		end -- 363
	end) -- 361
	render() -- 365
	if not App.reducedMotion then -- 365
		host:perform(Spawn( -- 366
			Opacity(0.18, 0, 1), -- 366
			Move( -- 366
				0.26, -- 366
				Vec2(0, -24), -- 366
				Vec2.zero, -- 366
				Ease.OutCubic -- 366
			) -- 366
		)) -- 366
	end -- 366
	return host -- 367
end -- 80
local function getMobileLLMConfigs() -- 378
	ensureLLMConfigTable() -- 379
	local rows = DB:query("select id, name, url, model, context_window\n\t\tfrom LLMConfig order by id asc") -- 380
	return __TS__ArrayFlatMap( -- 382
		rows or ({}), -- 382
		function(____, row) -- 382
			local id = tonumber(row[1]) -- 383
			if not id then -- 383
				return {} -- 384
			end -- 384
			return {{ -- 385
				id = id, -- 386
				name = tostring(row[2]), -- 387
				url = tostring(row[3]), -- 388
				model = tostring(row[4]), -- 389
				contextWindow = tonumber(row[5]) or 128000 -- 390
			}} -- 390
		end -- 382
	) -- 382
end -- 378
function ____exports.getMobileLLMSelection() -- 395
	local configs = getMobileLLMConfigs() -- 396
	local rows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 397
	local ____temp_6 -- 398
	if rows and #rows > 0 then -- 398
		____temp_6 = tonumber(rows[1][1]) -- 398
	else -- 398
		____temp_6 = nil -- 398
	end -- 398
	local remembered = ____temp_6 -- 398
	local ____opt_7 = __TS__ArrayFind( -- 398
		configs, -- 399
		function(____, item) return item.id == remembered end -- 399
	) -- 399
	local ____temp_11 = ____opt_7 and ____opt_7.id -- 399
	if ____temp_11 == nil then -- 399
		local ____opt_9 = configs[1] -- 399
		____temp_11 = ____opt_9 and ____opt_9.id -- 399
	end -- 399
	return ____temp_11 or 0 -- 399
end -- 395
local function fitConfigText(value, size, width) -- 402
	local measure = Label(fontName, size, true) -- 403
	measure.text = value -- 404
	if measure.width <= width then -- 404
		measure:cleanup() -- 406
		return value -- 407
	end -- 407
	local low = 0 -- 409
	local high = inputLength(value) -- 410
	while low < high do -- 410
		local mid = math.floor((low + high + 1) / 2) -- 412
		measure.text = inputSlice(value, 0, mid) .. "…" -- 413
		if measure.width <= width then -- 413
			low = mid -- 414
		else -- 414
			high = mid - 1 -- 415
		end -- 415
	end -- 415
	measure:cleanup() -- 417
	return inputSlice(value, 0, low) .. "…" -- 418
end -- 402
function ____exports.startMobileLLMManager(options) -- 428
	local render -- 428
	local configs = getMobileLLMConfigs() -- 429
	if #configs == 0 then -- 429
		return ____exports.startMobileLLMSetup({coveredNode = options.coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 431
	end -- 431
	if activeSetup ~= nil then -- 431
		activeSetup:removeFromParent(true) -- 437
	end -- 437
	local coveredNode = options.coveredNode -- 438
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 440
	local host = Node() -- 441
	host.tag = "mobile-llm-manager" -- 442
	host.order = 10000 -- 443
	host.renderGroup = true -- 444
	host.scaleX = App.devicePixelRatio -- 445
	host.scaleY = App.devicePixelRatio -- 446
	host:addTo(Director.systemUI) -- 447
	activeSetup = host -- 448
	local detailId = 0 -- 450
	local detailMode = "view" -- 451
	local detailKey = "" -- 452
	local detailError = "" -- 453
	local selectedId = options.selectedId -- 454
	local configScroll -- 455
	local listOffset = math.max( -- 456
		0, -- 456
		__TS__ArrayFindIndex( -- 456
			configs, -- 456
			function(____, item) return item.id == selectedId end -- 456
		) -- 456
	) * 68 -- 456
	local disposed = false -- 457
	local detailKeyErrorRef = reference() -- 458
	local function setDetailKeyError(message) -- 459
		detailError = message -- 460
		if detailKeyErrorRef.current then -- 460
			detailKeyErrorRef.current.text = message -- 461
		end -- 461
	end -- 459
	local function canEdit() -- 463
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 463
	end -- 463
	local detailKeyInput = createTextInput({ -- 464
		fontSize = math.floor(15 * mobileFontScale), -- 465
		singleLine = true, -- 466
		isSecure = function() return true end, -- 467
		getText = function() return detailKey end, -- 468
		setText = function(value) -- 469
			detailKey = value -- 470
			setDetailKeyError("") -- 471
		end, -- 469
		getPlaceholder = function() return zh and "粘贴新的 API Key" or "Paste a new API key" end, -- 473
		isEnabled = canEdit, -- 474
		onReturn = function() return true end -- 475
	}) -- 475
	local function close(notify) -- 477
		if notify == nil then -- 477
			notify = true -- 477
		end -- 477
		if disposed then -- 477
			return -- 478
		end -- 478
		disposed = true -- 479
		detailKeyInput.blur() -- 480
		local function finish() -- 481
			host:removeFromParent(true) -- 482
			if activeSetup == host then -- 482
				activeSetup = nil -- 483
			end -- 483
			if notify then -- 483
				local ____opt_14 = options.onClose -- 483
				if ____opt_14 ~= nil then -- 483
					____opt_14() -- 484
				end -- 484
			end -- 484
		end -- 481
		if not notify or App.reducedMotion then -- 481
			finish() -- 486
		else -- 486
			host:perform(Opacity(0.16, host.opacity, 0)) -- 488
			thread(function() -- 489
				sleep(0.16) -- 490
				finish() -- 491
			end) -- 489
		end -- 489
	end -- 477
	local function select(id) -- 495
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 496
		options.onSelected(id) -- 497
		close() -- 498
	end -- 495
	local function openDetail(id) -- 500
		detailId = id -- 501
		detailMode = "view" -- 502
		detailKey = "" -- 503
		detailError = "" -- 504
		render() -- 505
	end -- 500
	local function saveDetailKey() -- 507
		if not canEdit() or detailId <= 0 or detailKeyInput.isComposing() then -- 507
			return -- 508
		end -- 508
		local key = trim(detailKey) -- 509
		if key == "" then -- 509
			setDetailKeyError(zh and "请粘贴新的 API Key" or "Paste a new API key") -- 511
			return -- 512
		end -- 512
		local affected = DB:exec( -- 514
			"update LLMConfig set api_key = ?, updated_at = ? where id = ?", -- 514
			{ -- 514
				key, -- 514
				os.time(), -- 514
				detailId -- 514
			} -- 514
		) -- 514
		if affected <= 0 then -- 514
			setDetailKeyError(zh and "API Key 保存失败" or "Could not save the API key") -- 516
			return -- 517
		end -- 517
		detailKeyInput.blur() -- 519
		detailKey = "" -- 520
		detailError = zh and "API Key 已更新" or "API key updated" -- 521
		detailMode = "view" -- 522
		render() -- 523
	end -- 507
	local function deleteDetail() -- 525
		if not canEdit() or detailId <= 0 then -- 525
			return -- 526
		end -- 526
		local deletingId = detailId -- 527
		local affected = DB:exec("delete from LLMConfig where id = ?", {deletingId}) -- 528
		if affected <= 0 then -- 528
			detailError = zh and "删除失败，请重试" or "Could not delete the configuration" -- 530
			render() -- 531
			return -- 532
		end -- 532
		configs = getMobileLLMConfigs() -- 534
		if selectedId == deletingId then -- 534
			local ____opt_16 = configs[1] -- 534
			selectedId = ____opt_16 and ____opt_16.id or 0 -- 536
			if selectedId > 0 then -- 536
				DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {selectedId}) -- 538
			else -- 538
				DB:exec("delete from Config where name = 'mobileRemixLLMConfigId'") -- 541
			end -- 541
			options.onSelected(selectedId) -- 542
		end -- 542
		detailId = 0 -- 544
		detailMode = "view" -- 545
		detailKey = "" -- 546
		detailError = "" -- 547
		if #configs > 0 then -- 547
			render() -- 549
		else -- 549
			close(false) -- 551
			____exports.startMobileLLMSetup({coveredNode = coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 552
		end -- 552
	end -- 525
	local function add() -- 555
		close(false) -- 556
		local saved = false -- 557
		____exports.startMobileLLMSetup({ -- 558
			coveredNode = coveredNode, -- 559
			onSaved = function(id) -- 560
				saved = true -- 561
				options.onSelected(id) -- 562
			end, -- 560
			onClose = function() -- 564
				if saved then -- 564
					local ____opt_18 = options.onClose -- 564
					if ____opt_18 ~= nil then -- 564
						____opt_18() -- 565
					end -- 565
				else -- 565
					____exports.startMobileLLMManager(options) -- 566
				end -- 566
			end -- 564
		}) -- 564
	end -- 555
	render = function() -- 570
		if disposed then -- 570
			return -- 571
		end -- 571
		detailKeyInput.unmount() -- 572
		if configScroll then -- 572
			listOffset = configScroll.offset.y -- 573
		end -- 573
		configScroll = nil -- 574
		host:removeAllChildren() -- 575
		host.scaleX = App.devicePixelRatio -- 576
		host.scaleY = App.devicePixelRatio -- 577
		local ____App_visualSize_20 = App.visualSize -- 578
		local width = ____App_visualSize_20.width -- 578
		local height = ____App_visualSize_20.height -- 578
		local safe = App.safeArea -- 579
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 580
		local listHeight = math.min( -- 581
			#configs * 68, -- 581
			math.max( -- 581
				68, -- 581
				math.min(420, safe.height * 0.62 - 110) -- 581
			) -- 581
		) -- 581
		local desiredHeight = detailId > 0 and 410 or 154 + listHeight -- 582
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 583
		local sheetHeight = math.min(desiredHeight, safe.height - (shortLandscape and 16 or 20)) -- 584
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 585
		local bottom = safe.y -- 586
		local contentWidth = sheetWidth - 40 -- 587
		local detail = __TS__ArrayFind( -- 589
			configs, -- 589
			function(____, item) return item.id == detailId end -- 589
		) -- 589
		local switchPending = options.taskRunning and (options.runningId or selectedId) ~= selectedId -- 590
		local ____toNode_38 = toNode -- 591
		local ____React_createElement_37 = React.createElement -- 591
		local ____temp_35 = { -- 591
			order = 10000, -- 591
			x = -width / 2, -- 591
			y = -height / 2, -- 591
			width = width, -- 591
			height = height, -- 591
			anchorX = 0, -- 591
			anchorY = 0 -- 591
		} -- 591
		local ____React_createElement_result_36 = React.createElement( -- 591
			"node", -- 591
			{ -- 591
				tag = "mobile-llm-manager-backdrop", -- 591
				width = width, -- 591
				height = height, -- 591
				anchorX = 0, -- 591
				anchorY = 0, -- 591
				touchEnabled = true, -- 591
				swallowTouches = true, -- 591
				onTapped = function() return close() end -- 591
			}, -- 591
			React.createElement(RoundedSurface, { -- 591
				width = width, -- 591
				height = height, -- 591
				radius = 0, -- 591
				fillColor = goTheme.scrim, -- 591
				renderOrder = 0 -- 591
			}) -- 591
		) -- 591
		local ____React_createElement_34 = React.createElement -- 591
		local ____temp_32 = { -- 591
			tag = "mobile-llm-sheet", -- 591
			order = 10, -- 591
			x = left, -- 591
			y = bottom, -- 591
			width = sheetWidth, -- 591
			height = sheetHeight, -- 591
			anchorX = 0, -- 591
			anchorY = 0, -- 591
			touchEnabled = true, -- 591
			swallowTouches = true -- 591
		} -- 591
		local ____React_createElement_result_33 = React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}) -- 591
		local ____detail_31 -- 618
		if detail then -- 618
			local ____temp_26 -- 619
			if detailMode == "key" then -- 619
				____temp_26 = React.createElement( -- 619
					"node", -- 619
					{tag = "mobile-llm-detail-key"}, -- 619
					React.createElement("label", { -- 619
						x = 20, -- 619
						y = sheetHeight - 24, -- 619
						anchorX = 0, -- 619
						anchorY = 1, -- 619
						fontName = goTheme.headingFont, -- 619
						fontSize = 18, -- 619
						text = zh and "修改 API Key" or "Update API key", -- 619
						color3 = goTheme.text -- 619
					}), -- 619
					React.createElement( -- 619
						"label", -- 619
						{ -- 619
							x = 20, -- 619
							y = sheetHeight - 66, -- 619
							anchorX = 0, -- 619
							anchorY = 1, -- 619
							fontName = fontName, -- 619
							fontSize = 13, -- 619
							text = compactText(detail.name, shortLandscape and 44 or 28), -- 619
							color3 = goTheme.muted -- 619
						} -- 619
					), -- 619
					React.createElement("label", { -- 619
						x = 20, -- 619
						y = sheetHeight - 104, -- 619
						anchorX = 0, -- 619
						anchorY = 1, -- 619
						fontName = fontName, -- 619
						fontSize = 13, -- 619
						text = zh and "原 Key 不会显示，保存后立即替换" or "The current key stays hidden and will be replaced", -- 619
						color3 = goTheme.muted -- 619
					}), -- 619
					React.createElement("node", { -- 619
						tag = "mobile-llm-detail-key-input", -- 619
						renderOrder = 10, -- 619
						x = 20, -- 619
						y = sheetHeight - 166, -- 619
						width = contentWidth - 104, -- 619
						height = 44, -- 619
						anchorX = 0, -- 619
						anchorY = 0, -- 619
						onMount = detailKeyInput.mount -- 619
					}), -- 619
					React.createElement( -- 619
						MobileButton, -- 662
						{ -- 662
							tag = "mobile-llm-detail-key-paste", -- 662
							x = contentWidth - 72, -- 662
							y = sheetHeight - 168, -- 662
							width = 92, -- 662
							text = zh and "粘贴" or "Paste", -- 662
							renderOrder = 10, -- 662
							onTapped = function() -- 662
								if not detailKeyInput.pasteFromClipboard(true) then -- 662
									setDetailKeyError(zh and "剪贴板为空" or "Clipboard is empty") -- 670
								end -- 670
							end -- 669
						} -- 669
					), -- 669
					React.createElement("label", { -- 669
						tag = "mobile-llm-detail-key-error", -- 669
						ref = detailKeyErrorRef, -- 669
						x = 20, -- 669
						y = 82, -- 669
						anchorX = 0, -- 669
						fontName = fontName, -- 669
						fontSize = 12, -- 669
						text = detailError, -- 669
						textWidth = contentWidth, -- 669
						alignment = "Left", -- 669
						color3 = goTheme.danger -- 669
					}), -- 669
					React.createElement( -- 669
						MobileButton, -- 686
						{ -- 686
							tag = "mobile-llm-detail-key-cancel", -- 686
							x = 20, -- 686
							y = 20, -- 686
							width = math.floor((contentWidth - 12) * 0.36), -- 686
							text = zh and "取消" or "Cancel", -- 686
							renderOrder = 10, -- 686
							onTapped = function() -- 686
								detailKeyInput.blur() -- 694
								detailMode = "view" -- 695
								detailKey = "" -- 696
								detailError = "" -- 697
								render() -- 698
							end -- 693
						} -- 693
					), -- 693
					React.createElement( -- 693
						MobileButton, -- 701
						{ -- 701
							tag = "mobile-llm-detail-key-save", -- 701
							x = 32 + math.floor((contentWidth - 12) * 0.36), -- 701
							y = 20, -- 701
							width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 701
							text = zh and "保存新 Key" or "Save new key", -- 701
							primary = true, -- 701
							renderOrder = 10, -- 701
							onTapped = saveDetailKey -- 701
						} -- 701
					) -- 701
				) -- 701
			else -- 701
				local ____temp_25 -- 712
				if detailMode == "delete" then -- 712
					____temp_25 = React.createElement( -- 712
						"node", -- 712
						{tag = "mobile-llm-detail-delete"}, -- 712
						React.createElement("label", { -- 712
							x = 20, -- 712
							y = sheetHeight - 24, -- 712
							anchorX = 0, -- 712
							anchorY = 1, -- 712
							fontName = goTheme.headingFont, -- 712
							fontSize = 18, -- 712
							text = zh and "删除这个配置？" or "Delete this configuration?", -- 712
							color3 = goTheme.text -- 712
						}), -- 712
						React.createElement( -- 712
							"label", -- 712
							{ -- 712
								x = 20, -- 712
								y = sheetHeight - 78, -- 712
								anchorX = 0, -- 712
								anchorY = 1, -- 712
								fontName = fontName, -- 712
								fontSize = 16, -- 712
								text = compactText(detail.name, shortLandscape and 52 or 32), -- 712
								color3 = goTheme.danger -- 712
							} -- 712
						), -- 712
						React.createElement("label", { -- 712
							x = 20, -- 712
							y = sheetHeight - 120, -- 712
							anchorX = 0, -- 712
							anchorY = 1, -- 712
							fontName = fontName, -- 712
							fontSize = 13, -- 712
							text = zh and "删除后无法恢复；若它是当前配置，将自动切换到下一项。" or "This cannot be undone. The next configuration will become active.", -- 712
							textWidth = contentWidth, -- 712
							alignment = "Left", -- 712
							color3 = goTheme.muted -- 712
						}), -- 712
						React.createElement("label", { -- 712
							x = 20, -- 712
							y = 82, -- 712
							anchorX = 0, -- 712
							fontName = fontName, -- 712
							fontSize = 12, -- 712
							text = detailError, -- 712
							textWidth = contentWidth, -- 712
							alignment = "Left", -- 712
							color3 = goTheme.danger -- 712
						}), -- 712
						React.createElement( -- 712
							MobileButton, -- 761
							{ -- 761
								tag = "mobile-llm-detail-delete-cancel", -- 761
								x = 20, -- 761
								y = 20, -- 761
								width = math.floor((contentWidth - 12) * 0.42), -- 761
								text = zh and "保留配置" or "Keep it", -- 761
								renderOrder = 10, -- 761
								onTapped = function() -- 761
									detailMode = "view" -- 769
									detailError = "" -- 770
									render() -- 771
								end -- 768
							} -- 768
						), -- 768
						React.createElement( -- 768
							MobileButton, -- 774
							{ -- 774
								tag = "mobile-llm-detail-delete-confirm", -- 774
								x = 32 + math.floor((contentWidth - 12) * 0.42), -- 774
								y = 20, -- 774
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.42), -- 774
								text = zh and "确认删除" or "Delete", -- 774
								danger = true, -- 774
								renderOrder = 10, -- 774
								onTapped = deleteDetail -- 774
							} -- 774
						) -- 774
					) -- 774
				else -- 774
					local ____React_createElement_24 = React.createElement -- 774
					local ____temp_22 = {tag = "mobile-llm-detail"} -- 774
					local ____React_createElement_result_23 = React.createElement( -- 774
						"label", -- 774
						{ -- 774
							x = 20, -- 774
							y = sheetHeight - 24, -- 774
							anchorX = 0, -- 774
							anchorY = 1, -- 774
							fontName = goTheme.headingFont, -- 774
							fontSize = 18, -- 774
							text = compactText(detail.name, 28), -- 774
							color3 = goTheme.text -- 774
						} -- 774
					) -- 774
					local ____temp_21 -- 797
					if detailError ~= "" then -- 797
						____temp_21 = React.createElement("label", { -- 797
							x = sheetWidth - 20, -- 797
							y = sheetHeight - 25, -- 797
							anchorX = 1, -- 797
							anchorY = 1, -- 797
							fontName = fontName, -- 797
							fontSize = 12, -- 797
							text = detailError, -- 797
							color3 = goTheme.info -- 797
						}) -- 797
					else -- 797
						____temp_21 = nil -- 808
					end -- 808
					____temp_25 = ____React_createElement_24( -- 785
						"node", -- 785
						____temp_22, -- 785
						____React_createElement_result_23, -- 785
						____temp_21, -- 785
						React.createElement("label", { -- 785
							x = 20, -- 785
							y = sheetHeight - 68, -- 785
							anchorX = 0, -- 785
							anchorY = 1, -- 785
							fontName = fontName, -- 785
							fontSize = 13, -- 785
							text = zh and "模型" or "Model", -- 785
							color3 = goTheme.muted -- 785
						}), -- 785
						React.createElement( -- 785
							"label", -- 785
							{ -- 785
								x = 20, -- 785
								y = sheetHeight - 94, -- 785
								anchorX = 0, -- 785
								anchorY = 1, -- 785
								fontName = fontName, -- 785
								fontSize = 15, -- 785
								text = compactText(detail.model, shortLandscape and 56 or 38), -- 785
								color3 = goTheme.text -- 785
							} -- 785
						), -- 785
						React.createElement("label", { -- 785
							x = 20, -- 785
							y = sheetHeight - 132, -- 785
							anchorX = 0, -- 785
							anchorY = 1, -- 785
							fontName = fontName, -- 785
							fontSize = 13, -- 785
							text = "API URL", -- 785
							color3 = goTheme.muted -- 785
						}), -- 785
						React.createElement( -- 785
							"label", -- 785
							{ -- 785
								x = 20, -- 785
								y = sheetHeight - 158, -- 785
								anchorX = 0, -- 785
								anchorY = 1, -- 785
								fontName = fontName, -- 785
								fontSize = 13, -- 785
								text = compactText(detail.url, shortLandscape and 72 or 42), -- 785
								color3 = goTheme.text -- 785
							} -- 785
						), -- 785
						React.createElement( -- 785
							"label", -- 785
							{ -- 785
								x = 20, -- 785
								y = sheetHeight - 200, -- 785
								anchorX = 0, -- 785
								anchorY = 1, -- 785
								fontName = fontName, -- 785
								fontSize = 13, -- 785
								text = ((zh and "上下文" or "Context") .. "  ") .. tostring(detail.contextWindow), -- 785
								color3 = goTheme.muted -- 785
							} -- 785
						), -- 785
						React.createElement( -- 785
							MobileButton, -- 859
							{ -- 859
								tag = "mobile-llm-detail-key-edit", -- 859
								x = 20, -- 859
								y = 76, -- 859
								width = math.floor((contentWidth - 12) * 0.62), -- 859
								text = zh and "修改 API Key" or "Update API key", -- 859
								renderOrder = 10, -- 859
								onTapped = function() -- 859
									detailMode = "key" -- 867
									detailKey = "" -- 868
									detailError = "" -- 869
									render() -- 870
								end -- 866
							} -- 866
						), -- 866
						React.createElement( -- 866
							MobileButton, -- 873
							{ -- 873
								tag = "mobile-llm-detail-delete", -- 873
								x = 32 + math.floor((contentWidth - 12) * 0.62), -- 873
								y = 76, -- 873
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.62), -- 873
								text = zh and "删除" or "Delete", -- 873
								danger = true, -- 873
								renderOrder = 10, -- 873
								onTapped = function() -- 873
									detailMode = "delete" -- 882
									detailError = "" -- 883
									render() -- 884
								end -- 881
							} -- 881
						), -- 881
						React.createElement( -- 881
							MobileButton, -- 887
							{ -- 887
								tag = "mobile-llm-detail-back", -- 887
								x = 20, -- 887
								y = 20, -- 887
								width = math.floor((contentWidth - 12) * 0.36), -- 887
								text = zh and "返回列表" or "Back", -- 887
								renderOrder = 10, -- 887
								onTapped = function() -- 887
									detailId = 0 -- 895
									render() -- 896
								end -- 894
							} -- 894
						), -- 894
						React.createElement( -- 894
							MobileButton, -- 899
							{ -- 899
								tag = "mobile-llm-detail-select", -- 899
								x = 32 + math.floor((contentWidth - 12) * 0.36), -- 899
								y = 20, -- 899
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 899
								text = detail.id == selectedId and (switchPending and (zh and "下一轮使用" or "Use next") or (options.taskRunning and (zh and "本轮使用" or "In this run") or (zh and "当前使用" or "In use"))) or (zh and "切换到此配置" or "Use this config"), -- 899
								primary = detail.id ~= selectedId, -- 899
								renderOrder = 10, -- 899
								onTapped = function() return select(detail.id) end -- 899
							} -- 899
						) -- 899
					) -- 899
				end -- 899
				____temp_26 = ____temp_25 -- 712
			end -- 712
			____detail_31 = ____temp_26 -- 618
		else -- 618
			____detail_31 = React.createElement( -- 927
				"node", -- 927
				{tag = "mobile-llm-list"}, -- 927
				React.createElement("label", { -- 927
					x = 20, -- 927
					y = sheetHeight - 24, -- 927
					anchorX = 0, -- 927
					anchorY = 1, -- 927
					fontName = goTheme.headingFont, -- 927
					fontSize = 18, -- 927
					text = zh and "Agent 配置" or "Agent settings", -- 927
					color3 = goTheme.text -- 927
				}), -- 927
				React.createElement("label", { -- 927
					x = 20, -- 927
					y = sheetHeight - 58, -- 927
					anchorX = 0, -- 927
					anchorY = 1, -- 927
					fontName = fontName, -- 927
					fontSize = 13, -- 927
					text = options.taskRunning and (zh and "切换将在下一轮生效" or "Changes apply to the next run") or (zh and "选择模型，或管理 API Key" or "Choose a model or manage API keys"), -- 927
					color3 = goTheme.muted -- 927
				}), -- 927
				React.createElement( -- 927
					"node", -- 927
					{ -- 927
						tag = "mobile-llm-manager-close", -- 927
						x = sheetWidth - 52, -- 927
						y = sheetHeight - 50, -- 927
						width = 36, -- 927
						height = 36, -- 927
						anchorX = 0, -- 927
						anchorY = 0, -- 927
						touchEnabled = true, -- 927
						swallowTouches = true, -- 927
						onMount = pressFeedback, -- 927
						onTapped = function() return close() end -- 927
					}, -- 927
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 927
				), -- 927
				React.createElement( -- 927
					"custom-node", -- 927
					{onCreate = function() -- 927
						local scroll = ScrollArea({ -- 974
							width = contentWidth, -- 975
							height = listHeight, -- 976
							viewHeight = #configs * 68, -- 977
							paddingX = 0, -- 978
							paddingY = 0, -- 979
							scrollBar = false -- 980
						}) -- 980
						scroll.swallowTouches = true -- 982
						scroll.tag = "mobile-llm-config-scroll" -- 983
						scroll.position = Vec2(sheetWidth / 2, 74 + listHeight / 2) -- 984
						local rows = __TS__ArrayMap( -- 985
							configs, -- 985
							function(____, item, index) -- 985
								local y = listHeight - 60 - index * 68 -- 986
								local selected = item.id == selectedId -- 987
								local ____toNode_30 = toNode -- 988
								local ____React_createElement_29 = React.createElement -- 988
								local ____array_28 = __TS__SparseArrayNew( -- 988
									"node", -- 988
									{ -- 988
										key = tostring(item.id), -- 988
										tag = "mobile-llm-config-" .. tostring(item.id), -- 988
										x = 0, -- 988
										y = y, -- 988
										width = contentWidth, -- 988
										height = 54, -- 988
										anchorX = 0, -- 988
										anchorY = 0, -- 988
										touchEnabled = true, -- 988
										swallowTouches = true, -- 988
										onTapped = function() return select(item.id) end -- 988
									}, -- 988
									React.createElement(RoundedSurface, { -- 988
										width = contentWidth, -- 988
										height = 54, -- 988
										radius = 10, -- 988
										fillColor = selected and goTheme.selected or 0, -- 988
										borderWidth = selected and goTheme.borderWidth or 0, -- 988
										borderColor = goTheme.border -- 988
									}), -- 988
									React.createElement(GoIcon, { -- 988
										name = selected and "checked" or "circle", -- 988
										x = 11, -- 988
										y = 18, -- 988
										size = 18, -- 988
										color = selected and goTheme.brand or goTheme.muted -- 988
									}), -- 988
									React.createElement( -- 988
										"label", -- 988
										{ -- 988
											x = 38, -- 988
											y = 34, -- 988
											anchorX = 0, -- 988
											fontName = fontName, -- 988
											fontSize = 14, -- 988
											text = fitConfigText(item.name, 14, contentWidth - (selected and 128 or 88)), -- 988
											color3 = goTheme.text -- 988
										} -- 988
									), -- 988
									React.createElement( -- 988
										"label", -- 988
										{ -- 988
											x = 38, -- 988
											y = 15, -- 988
											anchorX = 0, -- 988
											fontName = fontName, -- 988
											fontSize = 11, -- 988
											text = fitConfigText(item.model, 11, contentWidth - 88), -- 988
											color3 = goTheme.muted -- 988
										} -- 988
									) -- 988
								) -- 988
								local ____selected_27 -- 1029
								if selected then -- 1029
									____selected_27 = React.createElement("label", { -- 1029
										x = contentWidth - 54, -- 1029
										y = 27, -- 1029
										anchorX = 1, -- 1029
										fontName = fontName, -- 1029
										fontSize = 11, -- 1029
										text = switchPending and (zh and "下一轮" or "Next") or (options.taskRunning and (zh and "本轮" or "Running") or (zh and "当前" or "Current")), -- 1029
										color3 = goTheme.brand -- 1029
									}) -- 1029
								else -- 1029
									____selected_27 = nil -- 1051
								end -- 1051
								__TS__SparseArrayPush( -- 1051
									____array_28, -- 1051
									____selected_27, -- 1051
									React.createElement( -- 1051
										"node", -- 1051
										{ -- 1051
											onMount = pressFeedback, -- 1051
											tag = "mobile-llm-detail-" .. tostring(item.id), -- 1051
											x = contentWidth - 44, -- 1051
											y = 0, -- 1051
											width = 44, -- 1051
											height = 54, -- 1051
											anchorX = 0, -- 1051
											anchorY = 0, -- 1051
											touchEnabled = true, -- 1051
											swallowTouches = true, -- 1051
											onTapped = function() return openDetail(item.id) end -- 1051
										}, -- 1051
										React.createElement(GoIcon, {name = "next", x = 17, y = 18, size = 18}) -- 1051
									) -- 1051
								) -- 1051
								return ____toNode_30(____React_createElement_29(__TS__SparseArraySpread(____array_28))) -- 988
							end -- 985
						) -- 985
						for ____, row in ipairs(rows) do -- 1070
							scroll.view:addChild(row) -- 1070
						end -- 1070
						configScroll = scroll -- 1071
						scroll.offset = Vec2( -- 1072
							0, -- 1072
							math.max( -- 1072
								0, -- 1072
								math.min(#configs * 68 - listHeight, listOffset) -- 1072
							) -- 1072
						) -- 1072
						return scroll -- 1073
					end} -- 973
				), -- 973
				React.createElement(MobileButton, { -- 973
					tag = "mobile-llm-add", -- 973
					x = 20, -- 973
					y = 20, -- 973
					width = contentWidth, -- 973
					icon = "plus", -- 973
					text = zh and "添加配置" or "Add configuration", -- 973
					renderOrder = 10, -- 973
					onTapped = add -- 973
				}) -- 973
			) -- 973
		end -- 973
		local scene = ____toNode_38(____React_createElement_37( -- 591
			"node", -- 591
			____temp_35, -- 591
			____React_createElement_result_36, -- 591
			____React_createElement_34("node", ____temp_32, ____React_createElement_result_33, ____detail_31) -- 591
		)) -- 591
		if scene then -- 591
			host:addChild(scene) -- 1091
		end -- 1091
	end -- 570
	local ____attachGamepad_42 = attachGamepad -- 1093
	local function ____temp_41(amount) -- 1094
		if configScroll then -- 1094
			configScroll.offset = Vec2(0, configScroll.offset.y + amount) -- 1095
		end -- 1095
	end -- 1094
	local ____opt_39 = __TS__ArrayFind( -- 1094
		configs, -- 1097
		function(____, item) return item.id == selectedId end -- 1097
	) -- 1097
	____attachGamepad_42( -- 1093
		host, -- 1093
		{ -- 1093
			onScroll = ____temp_41, -- 1094
			initialTag = "mobile-llm-config-" .. tostring(____opt_39 and ____opt_39.id or selectedId), -- 1097
			onBack = function() -- 1098
				if detailKeyInput.isFocused() then -- 1098
					detailKeyInput.blur() -- 1099
				elseif detailMode ~= "view" then -- 1099
					detailMode = "view" -- 1101
					detailKey = "" -- 1102
					detailError = "" -- 1103
					render() -- 1104
				elseif detailId > 0 then -- 1104
					detailId = 0 -- 1106
					render() -- 1107
				else -- 1107
					close() -- 1108
				end -- 1108
			end -- 1098
		} -- 1098
	) -- 1098
	host:onAppChange(function(setting) -- 1111
		if setting == "Locale" then -- 1111
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1112
		end -- 1112
		if setting == "Size" or setting == "Locale" then -- 1112
			render() -- 1113
		end -- 1113
	end) -- 1111
	host:onAppEvent(function(event) -- 1115
		if event == "BackButton" then -- 1115
			if detailId > 0 then -- 1115
				detailId = 0 -- 1118
				render() -- 1119
			else -- 1119
				close() -- 1120
			end -- 1120
		end -- 1120
	end) -- 1115
	host:onCleanup(function() -- 1123
		disposed = true -- 1124
		if activeSetup == host then -- 1124
			activeSetup = nil -- 1125
		end -- 1125
	end) -- 1123
	render() -- 1127
	if not App.reducedMotion then -- 1127
		host:perform(Spawn( -- 1128
			Opacity(0.18, 0, 1), -- 1128
			Move( -- 1128
				0.26, -- 1128
				Vec2(0, -24), -- 1128
				Vec2.zero, -- 1128
				Ease.OutCubic -- 1128
			) -- 1128
		)) -- 1128
	end -- 1128
	return host -- 1129
end -- 428
return ____exports -- 428