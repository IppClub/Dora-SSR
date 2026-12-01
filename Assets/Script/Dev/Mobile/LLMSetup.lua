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
function compactText(value, limit) -- 418
	local length = (utf8.len(value)) or 0 -- 419
	if length <= limit then -- 419
		return value -- 420
	end -- 420
	local stop = utf8.offset(value, limit) or #value -- 421
	return string.sub(value, 1, stop - 1) .. "…" -- 422
end -- 422
____exports.mobileLLMPresets = __TS__ArrayMap( -- 41
	LLM_PROVIDER_PRESETS, -- 41
	function(____, preset) return __TS__ObjectAssign({}, preset, {maxTokens = AGENT_DEFAULTS.llmMaxTokens}) end -- 41
) -- 41
local fontName = goTheme.font -- 46
local function trim(value) -- 47
	return (string.match(value, "^%s*(.-)%s*$")) or "" -- 47
end -- 47
____exports.isMobileLLMOpen = function() return activeSetup ~= nil and activeSetup.parent ~= nil end -- 48
local function ensureLLMConfigTable() -- 52
	DB:exec("CREATE TABLE IF NOT EXISTS LLMConfig(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tname TEXT NOT NULL, url TEXT NOT NULL, model TEXT NOT NULL, api_key TEXT NOT NULL,\n\t\tcontext_window INTEGER NOT NULL DEFAULT 64000, temperature REAL NOT NULL DEFAULT 0.1,\n\t\tmax_tokens INTEGER NOT NULL DEFAULT 64000, reasoning_effort TEXT NOT NULL DEFAULT '',\n\t\tcustom_options TEXT NOT NULL DEFAULT '', supports_function_calling INTEGER NOT NULL DEFAULT 1,\n\t\tactive INTEGER NOT NULL DEFAULT 1, created_at INTEGER, updated_at INTEGER\n\t)") -- 53
	upgradeLLMConfig() -- 61
end -- 52
local function uniqueConfigName(base) -- 64
	local rows = DB:query("select name from LLMConfig") -- 65
	local names = __TS__ArrayMap( -- 66
		rows or ({}), -- 66
		function(____, row) return tostring(row[1]) end -- 66
	) -- 66
	if __TS__ArrayIndexOf(names, base) < 0 then -- 66
		return base -- 67
	end -- 67
	local suffix = 2 -- 68
	while __TS__ArrayIndexOf( -- 68
		names, -- 69
		(base .. " ") .. tostring(suffix) -- 69
	) >= 0 do -- 69
		suffix = suffix + 1 -- 69
	end -- 69
	return (base .. " ") .. tostring(suffix) -- 70
end -- 64
function ____exports.hasMobileLLMConfig() -- 73
	ensureLLMConfigTable() -- 74
	local rows = DB:query("select id from LLMConfig limit 1") -- 75
	return rows ~= nil and #rows > 0 -- 76
end -- 73
function ____exports.startMobileLLMSetup(options) -- 79
	local render -- 79
	if activeSetup ~= nil then -- 79
		activeSetup:removeFromParent(true) -- 80
	end -- 80
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 82
	local host = Node() -- 83
	host.tag = "mobile-llm-setup" -- 84
	host.order = 10000 -- 85
	host.renderGroup = true -- 86
	host.scaleX = App.devicePixelRatio -- 87
	host.scaleY = App.devicePixelRatio -- 88
	host:addTo(Director.systemUI) -- 89
	activeSetup = host -- 90
	local presetIndex = 0 -- 91
	local apiKey = "" -- 92
	local ____error = "" -- 93
	local disposed = false -- 94
	local keyRef = reference() -- 95
	local function canEdit() -- 96
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 96
	end -- 96
	local keyInput = createTextInput({ -- 97
		fontSize = math.floor(15 * mobileFontScale), -- 98
		singleLine = true, -- 99
		isSecure = function() return true end, -- 100
		getText = function() return apiKey end, -- 101
		setText = function(value) -- 102
			apiKey = value -- 103
			____error = "" -- 104
		end, -- 102
		getPlaceholder = function() return "sk-…" end, -- 106
		isEnabled = canEdit, -- 107
		onReturn = function() return true end -- 108
	}) -- 108
	local function blurInputs() -- 110
		return keyInput.blur() -- 110
	end -- 110
	local function close() -- 111
		if disposed then -- 111
			return -- 112
		end -- 112
		disposed = true -- 113
		blurInputs() -- 114
		local function finish() -- 115
			host:removeFromParent(true) -- 116
			if activeSetup == host then -- 116
				activeSetup = nil -- 117
			end -- 117
			local ____opt_2 = options.onClose -- 117
			if ____opt_2 ~= nil then -- 117
				____opt_2() -- 118
			end -- 118
		end -- 115
		if App.reducedMotion then -- 115
			finish() -- 120
		else -- 120
			host:perform(Opacity(0.16, host.opacity, 0)) -- 122
			thread(function() -- 123
				sleep(0.16) -- 124
				finish() -- 125
			end) -- 123
		end -- 123
	end -- 111
	local function choose(delta) -- 129
		presetIndex = (presetIndex + delta + #____exports.mobileLLMPresets) % #____exports.mobileLLMPresets -- 130
		____error = "" -- 131
		blurInputs() -- 132
		render() -- 133
	end -- 129
	local function save() -- 135
		if not canEdit() then -- 135
			return -- 136
		end -- 136
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 137
		local key = trim(apiKey) -- 138
		if key == "" then -- 138
			____error = zh and "请粘贴 API Key" or "Paste an API key" -- 140
			render() -- 141
			return -- 142
		end -- 142
		ensureLLMConfigTable() -- 144
		local now = os.time() -- 145
		local name = uniqueConfigName(preset.name) -- 146
		local affected = DB:exec("insert into LLMConfig(\n\t\t\tname, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort,\n\t\t\tcustom_options, active, created_at, updated_at\n\t\t) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 147
			name, -- 152
			preset.url, -- 152
			preset.model, -- 152
			key, -- 152
			preset.contextWindow, -- 152
			0.1, -- 152
			preset.maxTokens, -- 152
			"", -- 152
			preset.customOptions, -- 153
			1, -- 153
			now, -- 153
			now -- 153
		}) -- 153
		if affected < 0 then -- 153
			____error = zh and "配置保存失败，请重试" or "Could not save the configuration" -- 155
			render() -- 155
			return -- 155
		end -- 155
		local rows = DB:query("select last_insert_rowid()") -- 156
		local ____temp_4 -- 157
		if rows and #rows > 0 then -- 157
			____temp_4 = tonumber(rows[1][1]) -- 157
		else -- 157
			____temp_4 = nil -- 157
		end -- 157
		local id = ____temp_4 -- 157
		if not id then -- 157
			____error = zh and "无法读取新配置" or "Could not read the new configuration" -- 159
			render() -- 160
			return -- 161
		end -- 161
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 163
		options.onSaved(id) -- 164
		close() -- 165
	end -- 135
	render = function() -- 167
		if disposed then -- 167
			return -- 168
		end -- 168
		keyInput.unmount() -- 169
		keyRef = reference() -- 170
		host:removeAllChildren() -- 171
		host.scaleX = App.devicePixelRatio -- 172
		host.scaleY = App.devicePixelRatio -- 173
		local ____App_visualSize_5 = App.visualSize -- 174
		local width = ____App_visualSize_5.width -- 174
		local height = ____App_visualSize_5.height -- 174
		local safe = App.safeArea -- 175
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 176
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 177
		local sheetHeight = shortLandscape and math.min(240, safe.height - 16) or math.min(300, safe.height - 20) -- 178
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 179
		local bottom = safe.y -- 180
		local contentWidth = sheetWidth - 40 -- 181
		local fieldGap = 12 -- 182
		local fieldWidth = shortLandscape and math.floor((contentWidth - fieldGap) / 2) or contentWidth -- 183
		local keyButtonWidth = 92 -- 184
		local keyX = shortLandscape and 20 + fieldWidth + fieldGap or 20 -- 185
		local keyWidth = fieldWidth - keyButtonWidth - fieldGap -- 186
		local keyHeight = 44 -- 187
		local labelOffsetY = keyHeight + 6 -- 188
		local providerY = sheetHeight - 126 -- 189
		local keyY = shortLandscape and providerY or sheetHeight - 204 -- 190
		local actionGap = 12 -- 191
		local cancelWidth = math.floor((contentWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 192
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 193
		local scene = toNode(React.createElement( -- 194
			"node", -- 194
			{ -- 194
				order = 10000, -- 194
				x = -width / 2, -- 194
				y = -height / 2, -- 194
				width = width, -- 194
				height = height, -- 194
				anchorX = 0, -- 194
				anchorY = 0 -- 194
			}, -- 194
			React.createElement( -- 194
				"node", -- 194
				{ -- 194
					tag = "mobile-llm-setup-backdrop", -- 194
					width = width, -- 194
					height = height, -- 194
					anchorX = 0, -- 194
					anchorY = 0, -- 194
					touchEnabled = true, -- 194
					swallowTouches = true, -- 194
					onTapped = close -- 194
				}, -- 194
				React.createElement(RoundedSurface, { -- 194
					width = width, -- 194
					height = height, -- 194
					radius = 0, -- 194
					fillColor = 942354470, -- 194
					renderOrder = 0 -- 194
				}) -- 194
			), -- 194
			React.createElement( -- 194
				"node", -- 194
				{ -- 194
					tag = "mobile-llm-sheet", -- 194
					order = 10, -- 194
					x = left, -- 194
					y = bottom, -- 194
					width = sheetWidth, -- 194
					height = sheetHeight, -- 194
					anchorX = 0, -- 194
					anchorY = 0, -- 194
					touchEnabled = true, -- 194
					swallowTouches = true -- 194
				}, -- 194
				React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 194
				React.createElement("label", { -- 194
					x = 20, -- 194
					y = sheetHeight - 24, -- 194
					anchorX = 0, -- 194
					anchorY = 1, -- 194
					fontName = goTheme.headingFont, -- 194
					fontSize = 18, -- 194
					text = zh and "从模板新增配置" or "Add from template", -- 194
					color3 = 3159339 -- 194
				}), -- 194
				React.createElement( -- 194
					"label", -- 194
					{ -- 194
						x = sheetWidth - 20, -- 194
						y = sheetHeight - 24, -- 194
						anchorX = 1, -- 194
						anchorY = 1, -- 194
						fontName = fontName, -- 194
						fontSize = 12, -- 194
						text = compactText(preset.model, shortLandscape and 42 or 24), -- 194
						color3 = 8159855 -- 194
					} -- 194
				), -- 194
				React.createElement("label", { -- 194
					x = 20, -- 194
					y = providerY + labelOffsetY, -- 194
					anchorX = 0, -- 194
					anchorY = 0, -- 194
					fontName = fontName, -- 194
					fontSize = 14, -- 194
					text = zh and "配置模板" or "Template", -- 194
					color3 = 8159855 -- 194
				}), -- 194
				React.createElement( -- 194
					MobileButton, -- 251
					{ -- 251
						tag = "mobile-llm-provider-prev", -- 251
						x = 20, -- 251
						y = providerY, -- 251
						width = 48, -- 251
						text = "", -- 251
						icon = "back", -- 251
						renderOrder = 10, -- 251
						onTapped = function() return choose(-1) end -- 251
					} -- 251
				), -- 251
				React.createElement( -- 251
					MobileButton, -- 261
					{ -- 261
						tag = "mobile-llm-provider", -- 261
						x = 80, -- 261
						y = providerY, -- 261
						width = fieldWidth - 120, -- 261
						text = preset.name, -- 261
						renderOrder = 10, -- 261
						onTapped = function() return choose(1) end -- 261
					} -- 261
				), -- 261
				React.createElement( -- 261
					MobileButton, -- 270
					{ -- 270
						tag = "mobile-llm-provider-next", -- 270
						x = 20 + fieldWidth - 48, -- 270
						y = providerY, -- 270
						width = 48, -- 270
						text = "", -- 270
						icon = "next", -- 270
						renderOrder = 10, -- 270
						onTapped = function() return choose(1) end -- 270
					} -- 270
				), -- 270
				React.createElement("label", { -- 270
					tag = "mobile-llm-key-label", -- 270
					x = keyX, -- 270
					y = keyY + labelOffsetY, -- 270
					anchorX = 0, -- 270
					anchorY = 0, -- 270
					fontName = fontName, -- 270
					fontSize = 14, -- 270
					text = "API Key", -- 270
					color3 = 8159855 -- 270
				}), -- 270
				React.createElement("node", { -- 270
					tag = "mobile-llm-key", -- 270
					ref = keyRef, -- 270
					renderOrder = 10, -- 270
					x = keyX, -- 270
					y = keyY, -- 270
					width = keyWidth, -- 270
					height = keyHeight, -- 270
					anchorX = 0, -- 270
					anchorY = 0, -- 270
					onMount = keyInput.mount -- 270
				}), -- 270
				React.createElement( -- 270
					MobileButton, -- 293
					{ -- 293
						tag = "mobile-llm-paste", -- 293
						x = keyX + keyWidth + fieldGap, -- 293
						y = keyY - 2, -- 293
						width = keyButtonWidth, -- 293
						text = zh and "粘贴" or "Paste", -- 293
						renderOrder = 10, -- 293
						onTapped = function() -- 293
							if not keyInput.pasteFromClipboard(true) then -- 293
								____error = zh and "剪贴板为空" or "Clipboard is empty" -- 301
							else -- 301
								____error = "" -- 302
							end -- 302
							keyInput.refresh() -- 303
						end -- 300
					} -- 300
				), -- 300
				React.createElement("label", { -- 300
					tag = "mobile-llm-error", -- 300
					x = 20, -- 300
					y = 78, -- 300
					anchorX = 0, -- 300
					fontName = fontName, -- 300
					fontSize = 12, -- 300
					text = ____error, -- 300
					textWidth = contentWidth, -- 300
					alignment = "Left", -- 300
					color3 = 16739179 -- 300
				}), -- 300
				React.createElement(MobileButton, { -- 300
					tag = "mobile-llm-cancel", -- 300
					x = 20, -- 300
					y = 20, -- 300
					width = cancelWidth, -- 300
					text = zh and "返回" or "Back", -- 300
					renderOrder = 10, -- 300
					onTapped = close -- 300
				}), -- 300
				React.createElement(MobileButton, { -- 300
					tag = "mobile-llm-save", -- 300
					x = 20 + cancelWidth + actionGap, -- 300
					y = 20, -- 300
					width = contentWidth - cancelWidth - actionGap, -- 300
					text = zh and "新增并使用" or "Add and use", -- 300
					primary = true, -- 300
					renderOrder = 10, -- 300
					onTapped = save -- 300
				}) -- 300
			) -- 300
		)) -- 300
		if scene then -- 300
			host:addChild(scene) -- 340
		end -- 340
	end -- 167
	attachGamepad( -- 342
		host, -- 342
		{ -- 342
			initialTag = "mobile-llm-provider", -- 343
			onBack = function() -- 344
				if keyInput.isFocused() then -- 344
					keyInput.blur() -- 345
				else -- 345
					close() -- 346
				end -- 346
			end -- 344
		} -- 344
	) -- 344
	host:onAppChange(function(setting) -- 349
		if setting == "Locale" then -- 349
			zh = (string.match(App.locale, "^zh")) ~= nil -- 350
		end -- 350
		if setting == "Size" or setting == "Locale" then -- 350
			render() -- 351
		end -- 351
	end) -- 349
	host:onAppEvent(function(event) -- 353
		if event == "BackButton" then -- 353
			close() -- 354
		end -- 354
	end) -- 353
	host:onCleanup(function() -- 356
		disposed = true -- 357
		if activeSetup == host then -- 357
			activeSetup = nil -- 358
		end -- 358
	end) -- 356
	render() -- 360
	if not App.reducedMotion then -- 360
		host:perform(Spawn( -- 361
			Opacity(0.18, 0, 1), -- 361
			Move( -- 361
				0.26, -- 361
				Vec2(0, -24), -- 361
				Vec2.zero, -- 361
				Ease.OutCubic -- 361
			) -- 361
		)) -- 361
	end -- 361
	return host -- 362
end -- 79
local function getMobileLLMConfigs() -- 374
	ensureLLMConfigTable() -- 375
	local rows = DB:query("select id, name, url, model, context_window, supports_function_calling\n\t\tfrom LLMConfig order by id asc") -- 376
	return __TS__ArrayFlatMap( -- 378
		rows or ({}), -- 378
		function(____, row) -- 378
			local id = tonumber(row[1]) -- 379
			if not id then -- 379
				return {} -- 380
			end -- 380
			return {{ -- 381
				id = id, -- 382
				name = tostring(row[2]), -- 383
				url = tostring(row[3]), -- 384
				model = tostring(row[4]), -- 385
				contextWindow = tonumber(row[5]) or 128000, -- 386
				supportsFunctionCalling = tonumber(row[6]) ~= 0 -- 387
			}} -- 387
		end -- 378
	) -- 378
end -- 374
function ____exports.getMobileLLMSelection() -- 392
	local configs = getMobileLLMConfigs() -- 393
	local rows = DB:query("select value_num from Config where name = 'mobileRemixLLMConfigId' limit 1") -- 394
	local ____temp_6 -- 395
	if rows and #rows > 0 then -- 395
		____temp_6 = tonumber(rows[1][1]) -- 395
	else -- 395
		____temp_6 = nil -- 395
	end -- 395
	local remembered = ____temp_6 -- 395
	local ____opt_7 = __TS__ArrayFind( -- 395
		configs, -- 396
		function(____, item) return item.id == remembered end -- 396
	) -- 396
	local ____temp_11 = ____opt_7 and ____opt_7.id -- 396
	if ____temp_11 == nil then -- 396
		local ____opt_9 = configs[1] -- 396
		____temp_11 = ____opt_9 and ____opt_9.id -- 396
	end -- 396
	return ____temp_11 or 0 -- 396
end -- 392
local function fitConfigText(value, size, width) -- 399
	local measure = Label(fontName, size, true) -- 400
	measure.text = value -- 401
	if measure.width <= width then -- 401
		measure:cleanup() -- 403
		return value -- 404
	end -- 404
	local low = 0 -- 406
	local high = inputLength(value) -- 407
	while low < high do -- 407
		local mid = math.floor((low + high + 1) / 2) -- 409
		measure.text = inputSlice(value, 0, mid) .. "…" -- 410
		if measure.width <= width then -- 410
			low = mid -- 411
		else -- 411
			high = mid - 1 -- 412
		end -- 412
	end -- 412
	measure:cleanup() -- 414
	return inputSlice(value, 0, low) .. "…" -- 415
end -- 399
function ____exports.startMobileLLMManager(options) -- 425
	local render -- 425
	local configs = getMobileLLMConfigs() -- 426
	if #configs == 0 then -- 426
		return ____exports.startMobileLLMSetup({coveredNode = options.coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 428
	end -- 428
	if activeSetup ~= nil then -- 428
		activeSetup:removeFromParent(true) -- 434
	end -- 434
	local coveredNode = options.coveredNode -- 435
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 437
	local host = Node() -- 438
	host.tag = "mobile-llm-manager" -- 439
	host.order = 10000 -- 440
	host.renderGroup = true -- 441
	host.scaleX = App.devicePixelRatio -- 442
	host.scaleY = App.devicePixelRatio -- 443
	host:addTo(Director.systemUI) -- 444
	activeSetup = host -- 445
	local detailId = 0 -- 447
	local detailMode = "view" -- 448
	local detailKey = "" -- 449
	local detailError = "" -- 450
	local selectedId = options.selectedId -- 451
	local configScroll -- 452
	local listOffset = math.max( -- 453
		0, -- 453
		__TS__ArrayFindIndex( -- 453
			configs, -- 453
			function(____, item) return item.id == selectedId end -- 453
		) -- 453
	) * 68 -- 453
	local disposed = false -- 454
	local detailKeyRef = reference() -- 455
	local function canEdit() -- 456
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 456
	end -- 456
	local detailKeyInput = createTextInput({ -- 457
		fontSize = math.floor(15 * mobileFontScale), -- 458
		singleLine = true, -- 459
		isSecure = function() return true end, -- 460
		getText = function() return detailKey end, -- 461
		setText = function(value) -- 462
			detailKey = value -- 463
			detailError = "" -- 464
		end, -- 462
		getPlaceholder = function() return zh and "粘贴新的 API Key" or "Paste a new API key" end, -- 466
		isEnabled = canEdit, -- 467
		onReturn = function() return true end -- 468
	}) -- 468
	local function close(notify) -- 470
		if notify == nil then -- 470
			notify = true -- 470
		end -- 470
		if disposed then -- 470
			return -- 471
		end -- 471
		disposed = true -- 472
		detailKeyInput.blur() -- 473
		local function finish() -- 474
			host:removeFromParent(true) -- 475
			if activeSetup == host then -- 475
				activeSetup = nil -- 476
			end -- 476
			if notify then -- 476
				local ____opt_14 = options.onClose -- 476
				if ____opt_14 ~= nil then -- 476
					____opt_14() -- 477
				end -- 477
			end -- 477
		end -- 474
		if not notify or App.reducedMotion then -- 474
			finish() -- 479
		else -- 479
			host:perform(Opacity(0.16, host.opacity, 0)) -- 481
			thread(function() -- 482
				sleep(0.16) -- 483
				finish() -- 484
			end) -- 482
		end -- 482
	end -- 470
	local function select(id) -- 488
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 489
		options.onSelected(id) -- 490
		close() -- 491
	end -- 488
	local function openDetail(id) -- 493
		detailId = id -- 494
		detailMode = "view" -- 495
		detailKey = "" -- 496
		detailError = "" -- 497
		render() -- 498
	end -- 493
	local function saveDetailKey() -- 500
		if not canEdit() or detailId <= 0 then -- 500
			return -- 501
		end -- 501
		local key = trim(detailKey) -- 502
		if key == "" then -- 502
			detailError = zh and "请粘贴新的 API Key" or "Paste a new API key" -- 504
			render() -- 505
			return -- 506
		end -- 506
		local affected = DB:exec( -- 508
			"update LLMConfig set api_key = ?, updated_at = ? where id = ?", -- 508
			{ -- 508
				key, -- 508
				os.time(), -- 508
				detailId -- 508
			} -- 508
		) -- 508
		if affected <= 0 then -- 508
			detailError = zh and "API Key 保存失败" or "Could not save the API key" -- 510
			render() -- 511
			return -- 512
		end -- 512
		detailKeyInput.blur() -- 514
		detailKey = "" -- 515
		detailError = zh and "API Key 已更新" or "API key updated" -- 516
		detailMode = "view" -- 517
		render() -- 518
	end -- 500
	local function deleteDetail() -- 520
		if not canEdit() or detailId <= 0 then -- 520
			return -- 521
		end -- 521
		local deletingId = detailId -- 522
		local affected = DB:exec("delete from LLMConfig where id = ?", {deletingId}) -- 523
		if affected <= 0 then -- 523
			detailError = zh and "删除失败，请重试" or "Could not delete the configuration" -- 525
			render() -- 526
			return -- 527
		end -- 527
		configs = getMobileLLMConfigs() -- 529
		if selectedId == deletingId then -- 529
			local ____opt_16 = configs[1] -- 529
			selectedId = ____opt_16 and ____opt_16.id or 0 -- 531
			if selectedId > 0 then -- 531
				DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {selectedId}) -- 533
			else -- 533
				DB:exec("delete from Config where name = 'mobileRemixLLMConfigId'") -- 536
			end -- 536
			options.onSelected(selectedId) -- 537
		end -- 537
		detailId = 0 -- 539
		detailMode = "view" -- 540
		detailKey = "" -- 541
		detailError = "" -- 542
		if #configs > 0 then -- 542
			render() -- 544
		else -- 544
			close(false) -- 546
			____exports.startMobileLLMSetup({coveredNode = coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 547
		end -- 547
	end -- 520
	local function add() -- 550
		close(false) -- 551
		local saved = false -- 552
		____exports.startMobileLLMSetup({ -- 553
			coveredNode = coveredNode, -- 554
			onSaved = function(id) -- 555
				saved = true -- 556
				options.onSelected(id) -- 557
			end, -- 555
			onClose = function() -- 559
				if saved then -- 559
					local ____opt_18 = options.onClose -- 559
					if ____opt_18 ~= nil then -- 559
						____opt_18() -- 560
					end -- 560
				else -- 560
					____exports.startMobileLLMManager(options) -- 561
				end -- 561
			end -- 559
		}) -- 559
	end -- 550
	render = function() -- 565
		if disposed then -- 565
			return -- 566
		end -- 566
		detailKeyInput.unmount() -- 567
		detailKeyRef = reference() -- 568
		if configScroll then -- 568
			listOffset = configScroll.offset.y -- 569
		end -- 569
		configScroll = nil -- 570
		host:removeAllChildren() -- 571
		host.scaleX = App.devicePixelRatio -- 572
		host.scaleY = App.devicePixelRatio -- 573
		local ____App_visualSize_20 = App.visualSize -- 574
		local width = ____App_visualSize_20.width -- 574
		local height = ____App_visualSize_20.height -- 574
		local safe = App.safeArea -- 575
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 576
		local listHeight = math.min( -- 577
			#configs * 68, -- 577
			math.max( -- 577
				68, -- 577
				math.min(420, safe.height * 0.62 - 110) -- 577
			) -- 577
		) -- 577
		local desiredHeight = detailId > 0 and 410 or 154 + listHeight -- 578
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 579
		local sheetHeight = math.min(desiredHeight, safe.height - (shortLandscape and 16 or 20)) -- 580
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 581
		local bottom = safe.y -- 582
		local contentWidth = sheetWidth - 40 -- 583
		local detail = __TS__ArrayFind( -- 585
			configs, -- 585
			function(____, item) return item.id == detailId end -- 585
		) -- 585
		local switchPending = options.taskRunning and (options.runningId or selectedId) ~= selectedId -- 586
		local ____toNode_38 = toNode -- 587
		local ____React_createElement_37 = React.createElement -- 587
		local ____temp_35 = { -- 587
			order = 10000, -- 587
			x = -width / 2, -- 587
			y = -height / 2, -- 587
			width = width, -- 587
			height = height, -- 587
			anchorX = 0, -- 587
			anchorY = 0 -- 587
		} -- 587
		local ____React_createElement_result_36 = React.createElement( -- 587
			"node", -- 587
			{ -- 587
				tag = "mobile-llm-manager-backdrop", -- 587
				width = width, -- 587
				height = height, -- 587
				anchorX = 0, -- 587
				anchorY = 0, -- 587
				touchEnabled = true, -- 587
				swallowTouches = true, -- 587
				onTapped = function() return close() end -- 587
			}, -- 587
			React.createElement(RoundedSurface, { -- 587
				width = width, -- 587
				height = height, -- 587
				radius = 0, -- 587
				fillColor = 942354470, -- 587
				renderOrder = 0 -- 587
			}) -- 587
		) -- 587
		local ____React_createElement_34 = React.createElement -- 587
		local ____temp_32 = { -- 587
			tag = "mobile-llm-sheet", -- 587
			order = 10, -- 587
			x = left, -- 587
			y = bottom, -- 587
			width = sheetWidth, -- 587
			height = sheetHeight, -- 587
			anchorX = 0, -- 587
			anchorY = 0, -- 587
			touchEnabled = true, -- 587
			swallowTouches = true -- 587
		} -- 587
		local ____React_createElement_result_33 = React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}) -- 587
		local ____detail_31 -- 614
		if detail then -- 614
			local ____temp_26 -- 615
			if detailMode == "key" then -- 615
				____temp_26 = React.createElement( -- 615
					"node", -- 615
					{tag = "mobile-llm-detail-key"}, -- 615
					React.createElement("label", { -- 615
						x = 20, -- 615
						y = sheetHeight - 24, -- 615
						anchorX = 0, -- 615
						anchorY = 1, -- 615
						fontName = goTheme.headingFont, -- 615
						fontSize = 18, -- 615
						text = zh and "修改 API Key" or "Update API key", -- 615
						color3 = 3159339 -- 615
					}), -- 615
					React.createElement( -- 615
						"label", -- 615
						{ -- 615
							x = 20, -- 615
							y = sheetHeight - 66, -- 615
							anchorX = 0, -- 615
							anchorY = 1, -- 615
							fontName = fontName, -- 615
							fontSize = 13, -- 615
							text = compactText(detail.name, shortLandscape and 44 or 28), -- 615
							color3 = 8159855 -- 615
						} -- 615
					), -- 615
					React.createElement("label", { -- 615
						x = 20, -- 615
						y = sheetHeight - 104, -- 615
						anchorX = 0, -- 615
						anchorY = 1, -- 615
						fontName = fontName, -- 615
						fontSize = 13, -- 615
						text = zh and "原 Key 不会显示，保存后立即替换" or "The current key stays hidden and will be replaced", -- 615
						color3 = 8159855 -- 615
					}), -- 615
					React.createElement("node", { -- 615
						tag = "mobile-llm-detail-key-input", -- 615
						ref = detailKeyRef, -- 615
						renderOrder = 10, -- 615
						x = 20, -- 615
						y = sheetHeight - 166, -- 615
						width = contentWidth - 104, -- 615
						height = 44, -- 615
						anchorX = 0, -- 615
						anchorY = 0, -- 615
						onMount = detailKeyInput.mount -- 615
					}), -- 615
					React.createElement( -- 615
						MobileButton, -- 659
						{ -- 659
							tag = "mobile-llm-detail-key-paste", -- 659
							x = contentWidth - 72, -- 659
							y = sheetHeight - 168, -- 659
							width = 92, -- 659
							text = zh and "粘贴" or "Paste", -- 659
							renderOrder = 10, -- 659
							onTapped = function() -- 659
								if not detailKeyInput.pasteFromClipboard(true) then -- 659
									detailError = zh and "剪贴板为空" or "Clipboard is empty" -- 667
								else -- 667
									detailError = "" -- 668
								end -- 668
								detailKeyInput.refresh() -- 669
							end -- 666
						} -- 666
					), -- 666
					React.createElement("label", { -- 666
						x = 20, -- 666
						y = 82, -- 666
						anchorX = 0, -- 666
						fontName = fontName, -- 666
						fontSize = 12, -- 666
						text = detailError, -- 666
						textWidth = contentWidth, -- 666
						alignment = "Left", -- 666
						color3 = 16739179 -- 666
					}), -- 666
					React.createElement( -- 666
						MobileButton, -- 683
						{ -- 683
							tag = "mobile-llm-detail-key-cancel", -- 683
							x = 20, -- 683
							y = 20, -- 683
							width = math.floor((contentWidth - 12) * 0.36), -- 683
							text = zh and "取消" or "Cancel", -- 683
							renderOrder = 10, -- 683
							onTapped = function() -- 683
								detailKeyInput.blur() -- 691
								detailMode = "view" -- 692
								detailKey = "" -- 693
								detailError = "" -- 694
								render() -- 695
							end -- 690
						} -- 690
					), -- 690
					React.createElement( -- 690
						MobileButton, -- 698
						{ -- 698
							tag = "mobile-llm-detail-key-save", -- 698
							x = 32 + math.floor((contentWidth - 12) * 0.36), -- 698
							y = 20, -- 698
							width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 698
							text = zh and "保存新 Key" or "Save new key", -- 698
							primary = true, -- 698
							renderOrder = 10, -- 698
							onTapped = saveDetailKey -- 698
						} -- 698
					) -- 698
				) -- 698
			else -- 698
				local ____temp_25 -- 709
				if detailMode == "delete" then -- 709
					____temp_25 = React.createElement( -- 709
						"node", -- 709
						{tag = "mobile-llm-detail-delete"}, -- 709
						React.createElement("label", { -- 709
							x = 20, -- 709
							y = sheetHeight - 24, -- 709
							anchorX = 0, -- 709
							anchorY = 1, -- 709
							fontName = goTheme.headingFont, -- 709
							fontSize = 18, -- 709
							text = zh and "删除这个配置？" or "Delete this configuration?", -- 709
							color3 = 3159339 -- 709
						}), -- 709
						React.createElement( -- 709
							"label", -- 709
							{ -- 709
								x = 20, -- 709
								y = sheetHeight - 78, -- 709
								anchorX = 0, -- 709
								anchorY = 1, -- 709
								fontName = fontName, -- 709
								fontSize = 16, -- 709
								text = compactText(detail.name, shortLandscape and 52 or 32), -- 709
								color3 = 4294935941 -- 709
							} -- 709
						), -- 709
						React.createElement("label", { -- 709
							x = 20, -- 709
							y = sheetHeight - 120, -- 709
							anchorX = 0, -- 709
							anchorY = 1, -- 709
							fontName = fontName, -- 709
							fontSize = 13, -- 709
							text = zh and "删除后无法恢复；若它是当前配置，将自动切换到下一项。" or "This cannot be undone. The next configuration will become active.", -- 709
							textWidth = contentWidth, -- 709
							alignment = "Left", -- 709
							color3 = 8159855 -- 709
						}), -- 709
						React.createElement("label", { -- 709
							x = 20, -- 709
							y = 82, -- 709
							anchorX = 0, -- 709
							fontName = fontName, -- 709
							fontSize = 12, -- 709
							text = detailError, -- 709
							textWidth = contentWidth, -- 709
							alignment = "Left", -- 709
							color3 = 16739179 -- 709
						}), -- 709
						React.createElement( -- 709
							MobileButton, -- 758
							{ -- 758
								tag = "mobile-llm-detail-delete-cancel", -- 758
								x = 20, -- 758
								y = 20, -- 758
								width = math.floor((contentWidth - 12) * 0.42), -- 758
								text = zh and "保留配置" or "Keep it", -- 758
								renderOrder = 10, -- 758
								onTapped = function() -- 758
									detailMode = "view" -- 766
									detailError = "" -- 767
									render() -- 768
								end -- 765
							} -- 765
						), -- 765
						React.createElement( -- 765
							MobileButton, -- 771
							{ -- 771
								tag = "mobile-llm-detail-delete-confirm", -- 771
								x = 32 + math.floor((contentWidth - 12) * 0.42), -- 771
								y = 20, -- 771
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.42), -- 771
								text = zh and "确认删除" or "Delete", -- 771
								danger = true, -- 771
								renderOrder = 10, -- 771
								onTapped = deleteDetail -- 771
							} -- 771
						) -- 771
					) -- 771
				else -- 771
					local ____React_createElement_24 = React.createElement -- 771
					local ____temp_22 = {tag = "mobile-llm-detail"} -- 771
					local ____React_createElement_result_23 = React.createElement( -- 771
						"label", -- 771
						{ -- 771
							x = 20, -- 771
							y = sheetHeight - 24, -- 771
							anchorX = 0, -- 771
							anchorY = 1, -- 771
							fontName = goTheme.headingFont, -- 771
							fontSize = 18, -- 771
							text = compactText(detail.name, 28), -- 771
							color3 = 3159339 -- 771
						} -- 771
					) -- 771
					local ____temp_21 -- 794
					if detailError ~= "" then -- 794
						____temp_21 = React.createElement("label", { -- 794
							x = sheetWidth - 20, -- 794
							y = sheetHeight - 25, -- 794
							anchorX = 1, -- 794
							anchorY = 1, -- 794
							fontName = fontName, -- 794
							fontSize = 12, -- 794
							text = detailError, -- 794
							color3 = 4286505640 -- 794
						}) -- 794
					else -- 794
						____temp_21 = nil -- 805
					end -- 805
					____temp_25 = ____React_createElement_24( -- 782
						"node", -- 782
						____temp_22, -- 782
						____React_createElement_result_23, -- 782
						____temp_21, -- 782
						React.createElement("label", { -- 782
							x = 20, -- 782
							y = sheetHeight - 68, -- 782
							anchorX = 0, -- 782
							anchorY = 1, -- 782
							fontName = fontName, -- 782
							fontSize = 13, -- 782
							text = zh and "模型" or "Model", -- 782
							color3 = 8159855 -- 782
						}), -- 782
						React.createElement( -- 782
							"label", -- 782
							{ -- 782
								x = 20, -- 782
								y = sheetHeight - 94, -- 782
								anchorX = 0, -- 782
								anchorY = 1, -- 782
								fontName = fontName, -- 782
								fontSize = 15, -- 782
								text = compactText(detail.model, shortLandscape and 56 or 38), -- 782
								color3 = 3159339 -- 782
							} -- 782
						), -- 782
						React.createElement("label", { -- 782
							x = 20, -- 782
							y = sheetHeight - 132, -- 782
							anchorX = 0, -- 782
							anchorY = 1, -- 782
							fontName = fontName, -- 782
							fontSize = 13, -- 782
							text = "API URL", -- 782
							color3 = 8159855 -- 782
						}), -- 782
						React.createElement( -- 782
							"label", -- 782
							{ -- 782
								x = 20, -- 782
								y = sheetHeight - 158, -- 782
								anchorX = 0, -- 782
								anchorY = 1, -- 782
								fontName = fontName, -- 782
								fontSize = 13, -- 782
								text = compactText(detail.url, shortLandscape and 72 or 42), -- 782
								color3 = 3159339 -- 782
							} -- 782
						), -- 782
						React.createElement( -- 782
							"label", -- 782
							{ -- 782
								x = 20, -- 782
								y = sheetHeight - 200, -- 782
								anchorX = 0, -- 782
								anchorY = 1, -- 782
								fontName = fontName, -- 782
								fontSize = 13, -- 782
								text = ((((zh and "上下文" or "Context") .. "  ") .. tostring(detail.contextWindow)) .. "   ·   Function Call  ") .. (detail.supportsFunctionCalling and (zh and "支持" or "On") or (zh and "不支持" or "Off")), -- 782
								color3 = 8159855 -- 782
							} -- 782
						), -- 782
						React.createElement( -- 782
							MobileButton, -- 856
							{ -- 856
								tag = "mobile-llm-detail-key-edit", -- 856
								x = 20, -- 856
								y = 76, -- 856
								width = math.floor((contentWidth - 12) * 0.62), -- 856
								text = zh and "修改 API Key" or "Update API key", -- 856
								renderOrder = 10, -- 856
								onTapped = function() -- 856
									detailMode = "key" -- 864
									detailKey = "" -- 865
									detailError = "" -- 866
									render() -- 867
								end -- 863
							} -- 863
						), -- 863
						React.createElement( -- 863
							MobileButton, -- 870
							{ -- 870
								tag = "mobile-llm-detail-delete", -- 870
								x = 32 + math.floor((contentWidth - 12) * 0.62), -- 870
								y = 76, -- 870
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.62), -- 870
								text = zh and "删除" or "Delete", -- 870
								danger = true, -- 870
								renderOrder = 10, -- 870
								onTapped = function() -- 870
									detailMode = "delete" -- 879
									detailError = "" -- 880
									render() -- 881
								end -- 878
							} -- 878
						), -- 878
						React.createElement( -- 878
							MobileButton, -- 884
							{ -- 884
								tag = "mobile-llm-detail-back", -- 884
								x = 20, -- 884
								y = 20, -- 884
								width = math.floor((contentWidth - 12) * 0.36), -- 884
								text = zh and "返回列表" or "Back", -- 884
								renderOrder = 10, -- 884
								onTapped = function() -- 884
									detailId = 0 -- 892
									render() -- 893
								end -- 891
							} -- 891
						), -- 891
						React.createElement( -- 891
							MobileButton, -- 896
							{ -- 896
								tag = "mobile-llm-detail-select", -- 896
								x = 32 + math.floor((contentWidth - 12) * 0.36), -- 896
								y = 20, -- 896
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 896
								text = detail.id == selectedId and (switchPending and (zh and "下一轮使用" or "Use next") or (options.taskRunning and (zh and "本轮使用" or "In this run") or (zh and "当前使用" or "In use"))) or (zh and "切换到此配置" or "Use this config"), -- 896
								primary = detail.id ~= selectedId, -- 896
								renderOrder = 10, -- 896
								onTapped = function() return select(detail.id) end -- 896
							} -- 896
						) -- 896
					) -- 896
				end -- 896
				____temp_26 = ____temp_25 -- 709
			end -- 709
			____detail_31 = ____temp_26 -- 614
		else -- 614
			____detail_31 = React.createElement( -- 924
				"node", -- 924
				{tag = "mobile-llm-list"}, -- 924
				React.createElement("label", { -- 924
					x = 20, -- 924
					y = sheetHeight - 24, -- 924
					anchorX = 0, -- 924
					anchorY = 1, -- 924
					fontName = goTheme.headingFont, -- 924
					fontSize = 18, -- 924
					text = zh and "Agent 配置" or "Agent settings", -- 924
					color3 = 3159339 -- 924
				}), -- 924
				React.createElement("label", { -- 924
					x = 20, -- 924
					y = sheetHeight - 58, -- 924
					anchorX = 0, -- 924
					anchorY = 1, -- 924
					fontName = fontName, -- 924
					fontSize = 13, -- 924
					text = options.taskRunning and (zh and "切换将在下一轮生效" or "Changes apply to the next run") or (zh and "选择模型，或管理 API Key" or "Choose a model or manage API keys"), -- 924
					color3 = 8159855 -- 924
				}), -- 924
				React.createElement( -- 924
					"node", -- 924
					{ -- 924
						tag = "mobile-llm-manager-close", -- 924
						x = sheetWidth - 52, -- 924
						y = sheetHeight - 50, -- 924
						width = 36, -- 924
						height = 36, -- 924
						anchorX = 0, -- 924
						anchorY = 0, -- 924
						touchEnabled = true, -- 924
						swallowTouches = true, -- 924
						onMount = pressFeedback, -- 924
						onTapped = function() return close() end -- 924
					}, -- 924
					React.createElement(GoIcon, {name = "close", x = 9, y = 9, size = 18}) -- 924
				), -- 924
				React.createElement( -- 924
					"custom-node", -- 924
					{onCreate = function() -- 924
						local scroll = ScrollArea({ -- 971
							width = contentWidth, -- 972
							height = listHeight, -- 973
							viewHeight = #configs * 68, -- 974
							paddingX = 0, -- 975
							paddingY = 0, -- 976
							scrollBar = false -- 977
						}) -- 977
						scroll.swallowTouches = true -- 979
						scroll.tag = "mobile-llm-config-scroll" -- 980
						scroll.position = Vec2(sheetWidth / 2, 74 + listHeight / 2) -- 981
						local rows = __TS__ArrayMap( -- 982
							configs, -- 982
							function(____, item, index) -- 982
								local y = listHeight - 60 - index * 68 -- 983
								local selected = item.id == selectedId -- 984
								local ____toNode_30 = toNode -- 985
								local ____React_createElement_29 = React.createElement -- 985
								local ____array_28 = __TS__SparseArrayNew( -- 985
									"node", -- 985
									{ -- 985
										key = tostring(item.id), -- 985
										tag = "mobile-llm-config-" .. tostring(item.id), -- 985
										x = 0, -- 985
										y = y, -- 985
										width = contentWidth, -- 985
										height = 54, -- 985
										anchorX = 0, -- 985
										anchorY = 0, -- 985
										touchEnabled = true, -- 985
										swallowTouches = true, -- 985
										onTapped = function() return select(item.id) end -- 985
									}, -- 985
									React.createElement(RoundedSurface, { -- 985
										width = contentWidth, -- 985
										height = 54, -- 985
										radius = 10, -- 985
										fillColor = selected and 4294439641 or 0, -- 985
										borderWidth = selected and 1 or 0, -- 985
										borderColor = 4292134804 -- 985
									}), -- 985
									React.createElement(GoIcon, { -- 985
										name = selected and "checked" or "circle", -- 985
										x = 11, -- 985
										y = 18, -- 985
										size = 18, -- 985
										color = selected and 4288444956 or 4288323212 -- 985
									}), -- 985
									React.createElement( -- 985
										"label", -- 985
										{ -- 985
											x = 38, -- 985
											y = 34, -- 985
											anchorX = 0, -- 985
											fontName = fontName, -- 985
											fontSize = 14, -- 985
											text = fitConfigText(item.name, 14, contentWidth - (selected and 128 or 88)), -- 985
											color3 = 3159339 -- 985
										} -- 985
									), -- 985
									React.createElement( -- 985
										"label", -- 985
										{ -- 985
											x = 38, -- 985
											y = 15, -- 985
											anchorX = 0, -- 985
											fontName = fontName, -- 985
											fontSize = 11, -- 985
											text = fitConfigText(item.model, 11, contentWidth - 88), -- 985
											color3 = 8159855 -- 985
										} -- 985
									) -- 985
								) -- 985
								local ____selected_27 -- 1026
								if selected then -- 1026
									____selected_27 = React.createElement("label", { -- 1026
										x = contentWidth - 54, -- 1026
										y = 27, -- 1026
										anchorX = 1, -- 1026
										fontName = fontName, -- 1026
										fontSize = 11, -- 1026
										text = switchPending and (zh and "下一轮" or "Next") or (options.taskRunning and (zh and "本轮" or "Running") or (zh and "当前" or "Current")), -- 1026
										color3 = 9598247 -- 1026
									}) -- 1026
								else -- 1026
									____selected_27 = nil -- 1048
								end -- 1048
								__TS__SparseArrayPush( -- 1048
									____array_28, -- 1048
									____selected_27, -- 1048
									React.createElement( -- 1048
										"node", -- 1048
										{ -- 1048
											onMount = pressFeedback, -- 1048
											tag = "mobile-llm-detail-" .. tostring(item.id), -- 1048
											x = contentWidth - 44, -- 1048
											y = 0, -- 1048
											width = 44, -- 1048
											height = 54, -- 1048
											anchorX = 0, -- 1048
											anchorY = 0, -- 1048
											touchEnabled = true, -- 1048
											swallowTouches = true, -- 1048
											onTapped = function() return openDetail(item.id) end -- 1048
										}, -- 1048
										React.createElement(GoIcon, {name = "next", x = 17, y = 18, size = 18}) -- 1048
									) -- 1048
								) -- 1048
								return ____toNode_30(____React_createElement_29(__TS__SparseArraySpread(____array_28))) -- 985
							end -- 982
						) -- 982
						for ____, row in ipairs(rows) do -- 1067
							scroll.view:addChild(row) -- 1067
						end -- 1067
						configScroll = scroll -- 1068
						scroll.offset = Vec2( -- 1069
							0, -- 1069
							math.max( -- 1069
								0, -- 1069
								math.min(#configs * 68 - listHeight, listOffset) -- 1069
							) -- 1069
						) -- 1069
						return scroll -- 1070
					end} -- 970
				), -- 970
				React.createElement(MobileButton, { -- 970
					tag = "mobile-llm-add", -- 970
					x = 20, -- 970
					y = 20, -- 970
					width = contentWidth, -- 970
					icon = "plus", -- 970
					text = zh and "添加配置" or "Add configuration", -- 970
					renderOrder = 10, -- 970
					onTapped = add -- 970
				}) -- 970
			) -- 970
		end -- 970
		local scene = ____toNode_38(____React_createElement_37( -- 587
			"node", -- 587
			____temp_35, -- 587
			____React_createElement_result_36, -- 587
			____React_createElement_34("node", ____temp_32, ____React_createElement_result_33, ____detail_31) -- 587
		)) -- 587
		if scene then -- 587
			host:addChild(scene) -- 1088
		end -- 1088
	end -- 565
	local ____attachGamepad_42 = attachGamepad -- 1090
	local function ____temp_41(amount) -- 1091
		if configScroll then -- 1091
			configScroll.offset = Vec2(0, configScroll.offset.y + amount) -- 1092
		end -- 1092
	end -- 1091
	local ____opt_39 = __TS__ArrayFind( -- 1091
		configs, -- 1094
		function(____, item) return item.id == selectedId end -- 1094
	) -- 1094
	____attachGamepad_42( -- 1090
		host, -- 1090
		{ -- 1090
			onScroll = ____temp_41, -- 1091
			initialTag = "mobile-llm-config-" .. tostring(____opt_39 and ____opt_39.id or selectedId), -- 1094
			onBack = function() -- 1095
				if detailKeyInput.isFocused() then -- 1095
					detailKeyInput.blur() -- 1096
				elseif detailMode ~= "view" then -- 1096
					detailMode = "view" -- 1098
					detailKey = "" -- 1099
					detailError = "" -- 1100
					render() -- 1101
				elseif detailId > 0 then -- 1101
					detailId = 0 -- 1103
					render() -- 1104
				else -- 1104
					close() -- 1105
				end -- 1105
			end -- 1095
		} -- 1095
	) -- 1095
	host:onAppChange(function(setting) -- 1108
		if setting == "Locale" then -- 1108
			zh = (string.match(App.locale, "^zh")) ~= nil -- 1109
		end -- 1109
		if setting == "Size" or setting == "Locale" then -- 1109
			render() -- 1110
		end -- 1110
	end) -- 1108
	host:onAppEvent(function(event) -- 1112
		if event == "BackButton" then -- 1112
			if detailId > 0 then -- 1112
				detailId = 0 -- 1115
				render() -- 1116
			else -- 1116
				close() -- 1117
			end -- 1117
		end -- 1117
	end) -- 1112
	host:onCleanup(function() -- 1120
		disposed = true -- 1121
		if activeSetup == host then -- 1121
			activeSetup = nil -- 1122
		end -- 1122
	end) -- 1120
	render() -- 1124
	if not App.reducedMotion then -- 1124
		host:perform(Spawn( -- 1125
			Opacity(0.18, 0, 1), -- 1125
			Move( -- 1125
				0.26, -- 1125
				Vec2(0, -24), -- 1125
				Vec2.zero, -- 1125
				Ease.OutCubic -- 1125
			) -- 1125
		)) -- 1125
	end -- 1125
	return host -- 1126
end -- 425
return ____exports -- 425