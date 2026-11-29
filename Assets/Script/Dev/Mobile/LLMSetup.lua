-- [tsx]: LLMSetup.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local ____exports = {} -- 1
local compactText -- 1
local ____DoraX = require("DoraX") -- 1
local React = ____DoraX.React -- 1
local reference = ____DoraX.reference -- 1
local toNode = ____DoraX.toNode -- 1
local ____Gamepad = require("Dev.Mobile.Gamepad") -- 2
local attachGamepad = ____Gamepad.attachGamepad -- 2
local ____Dora = require("Dora") -- 3
local App = ____Dora.App -- 3
local DB = ____Dora.DB -- 3
local Director = ____Dora.Director -- 3
local HttpServer = ____Dora.HttpServer -- 3
local Node = ____Dora.Node -- 3
local ____LLMConfigMigration = require("Agent.Config.LLMConfigMigration") -- 4
local upgradeLLMConfig = ____LLMConfigMigration.upgradeLLMConfig -- 4
local ____Defaults = require("Agent.Config.Defaults") -- 5
local AGENT_DEFAULTS = ____Defaults.AGENT_DEFAULTS -- 5
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 6
local LLM_PROVIDER_PRESETS = ____ProviderProfiles.LLM_PROVIDER_PRESETS -- 6
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 7
local mobileFontScale = ____Accessibility.mobileFontScale -- 7
local ____Controls = require("Dev.Mobile.Controls") -- 8
local MobileButton = ____Controls.MobileButton -- 8
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 8
local ____TextInput = require("Dev.Mobile.TextInput") -- 9
local createTextInput = ____TextInput.createTextInput -- 9
local ____Visual = require("Dev.Mobile.Visual") -- 10
local RoundedSurface = ____Visual.RoundedSurface -- 10
function compactText(value, limit) -- 233
	local length = (utf8.len(value)) or 0 -- 234
	if length <= limit then -- 234
		return value -- 235
	end -- 235
	local stop = utf8.offset(value, limit) or #value -- 236
	return string.sub(value, 1, stop - 1) .. "…" -- 237
end -- 237
____exports.mobileLLMPresets = __TS__ArrayMap( -- 37
	LLM_PROVIDER_PRESETS, -- 37
	function(____, preset) return __TS__ObjectAssign({}, preset, {maxTokens = AGENT_DEFAULTS.llmMaxTokens}) end -- 37
) -- 37
local fontName = "sarasa-mono-sc-regular" -- 42
local function trim(value) -- 43
	return (string.match(value, "^%s*(.-)%s*$")) or "" -- 43
end -- 43
local activeSetup -- 44
local function ensureLLMConfigTable() -- 46
	DB:exec("CREATE TABLE IF NOT EXISTS LLMConfig(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tname TEXT NOT NULL, url TEXT NOT NULL, model TEXT NOT NULL, api_key TEXT NOT NULL,\n\t\tcontext_window INTEGER NOT NULL DEFAULT 64000, temperature REAL NOT NULL DEFAULT 0.1,\n\t\tmax_tokens INTEGER NOT NULL DEFAULT 64000, reasoning_effort TEXT NOT NULL DEFAULT '',\n\t\tcustom_options TEXT NOT NULL DEFAULT '', supports_function_calling INTEGER NOT NULL DEFAULT 1,\n\t\tactive INTEGER NOT NULL DEFAULT 1, created_at INTEGER, updated_at INTEGER\n\t)") -- 47
	upgradeLLMConfig() -- 55
end -- 46
local function uniqueConfigName(base) -- 58
	local rows = DB:query("select name from LLMConfig") -- 59
	local names = __TS__ArrayMap( -- 60
		rows or ({}), -- 60
		function(____, row) return tostring(row[1]) end -- 60
	) -- 60
	if __TS__ArrayIndexOf(names, base) < 0 then -- 60
		return base -- 61
	end -- 61
	local suffix = 2 -- 62
	while __TS__ArrayIndexOf( -- 62
		names, -- 63
		(base .. " ") .. tostring(suffix) -- 63
	) >= 0 do -- 63
		suffix = suffix + 1 -- 63
	end -- 63
	return (base .. " ") .. tostring(suffix) -- 64
end -- 58
function ____exports.hasMobileLLMConfig() -- 67
	ensureLLMConfigTable() -- 68
	local rows = DB:query("select id from LLMConfig limit 1") -- 69
	return rows ~= nil and #rows > 0 -- 70
end -- 67
function ____exports.startMobileLLMSetup(options) -- 73
	local render -- 73
	if activeSetup ~= nil then -- 73
		activeSetup:removeFromParent(true) -- 74
	end -- 74
	local coveredNode = options.coveredNode -- 75
	if coveredNode then -- 75
		coveredNode.visible = false -- 76
	end -- 76
	local coveredRestored = false -- 77
	local function restoreCovered() -- 78
		if coveredRestored then -- 78
			return -- 79
		end -- 79
		coveredRestored = true -- 80
		if coveredNode and coveredNode.parent then -- 80
			coveredNode.visible = true -- 81
		end -- 81
	end -- 78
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
	local keyRef = reference() -- 96
	local function canEdit() -- 97
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 97
	end -- 97
	local keyInput = createTextInput({ -- 98
		fontSize = math.floor(15 * mobileFontScale), -- 99
		singleLine = true, -- 99
		isSecure = function() return true end, -- 99
		getText = function() return apiKey end, -- 100
		setText = function(value) -- 100
			apiKey = value -- 100
			____error = "" -- 100
		end, -- 100
		getPlaceholder = function() return "sk-…" end, -- 101
		isEnabled = canEdit, -- 101
		onReturn = function() return true end -- 102
	}) -- 102
	local function blurInputs() -- 104
		return keyInput.blur() -- 104
	end -- 104
	local function close() -- 105
		if disposed then -- 105
			return -- 106
		end -- 106
		disposed = true -- 107
		blurInputs() -- 108
		restoreCovered() -- 109
		host:removeFromParent(true) -- 110
		if activeSetup == host then -- 110
			activeSetup = nil -- 111
		end -- 111
		local ____opt_4 = options.onClose -- 111
		if ____opt_4 ~= nil then -- 111
			____opt_4() -- 112
		end -- 112
	end -- 105
	local function choose(delta) -- 114
		presetIndex = (presetIndex + delta + #____exports.mobileLLMPresets) % #____exports.mobileLLMPresets -- 115
		____error = "" -- 116
		blurInputs() -- 117
		render() -- 117
	end -- 114
	local function save() -- 119
		if not canEdit() then -- 119
			return -- 120
		end -- 120
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 121
		local key = trim(apiKey) -- 122
		if key == "" then -- 122
			____error = zh and "请粘贴 API Key" or "Paste an API key" -- 123
			render() -- 123
			return -- 123
		end -- 123
		ensureLLMConfigTable() -- 124
		local now = os.time() -- 125
		local name = uniqueConfigName(preset.name) -- 126
		local affected = DB:exec("insert into LLMConfig(\n\t\t\tname, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort,\n\t\t\tcustom_options, active, created_at, updated_at\n\t\t) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 127
			name, -- 131
			preset.url, -- 131
			preset.model, -- 131
			key, -- 131
			preset.contextWindow, -- 131
			0.1, -- 131
			preset.maxTokens, -- 131
			"", -- 131
			preset.customOptions, -- 132
			1, -- 132
			now, -- 132
			now -- 132
		}) -- 132
		if affected < 0 then -- 132
			____error = zh and "配置保存失败，请重试" or "Could not save the configuration" -- 134
			render() -- 134
			return -- 134
		end -- 134
		local rows = DB:query("select last_insert_rowid()") -- 135
		local ____temp_6 -- 136
		if rows and #rows > 0 then -- 136
			____temp_6 = tonumber(rows[1][1]) -- 136
		else -- 136
			____temp_6 = nil -- 136
		end -- 136
		local id = ____temp_6 -- 136
		if not id then -- 136
			____error = zh and "无法读取新配置" or "Could not read the new configuration" -- 137
			render() -- 137
			return -- 137
		end -- 137
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 138
		options.onSaved(id) -- 139
		close() -- 140
	end -- 119
	render = function() -- 142
		if disposed then -- 142
			return -- 143
		end -- 143
		keyInput.unmount() -- 144
		keyRef = reference() -- 145
		host:removeAllChildren() -- 146
		host.scaleX = App.devicePixelRatio -- 147
		host.scaleY = App.devicePixelRatio -- 147
		local ____App_visualSize_7 = App.visualSize -- 148
		local width = ____App_visualSize_7.width -- 148
		local height = ____App_visualSize_7.height -- 148
		local safe = App.safeArea -- 149
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 150
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 151
		local sheetHeight = shortLandscape and math.min(240, safe.height - 16) or math.min(300, safe.height - 20) -- 152
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 153
		local bottom = safe.y -- 154
		local contentWidth = sheetWidth - 40 -- 155
		local fieldGap = 12 -- 156
		local fieldWidth = shortLandscape and math.floor((contentWidth - fieldGap) / 2) or contentWidth -- 157
		local keyButtonWidth = 92 -- 158
		local keyX = shortLandscape and 20 + fieldWidth + fieldGap or 20 -- 159
		local keyWidth = fieldWidth - keyButtonWidth - fieldGap -- 160
		local providerLabelY = sheetHeight - 66 -- 161
		local providerY = sheetHeight - 126 -- 162
		local keyLabelY = shortLandscape and providerLabelY or sheetHeight - 150 -- 163
		local keyY = shortLandscape and providerY or sheetHeight - 204 -- 164
		local actionGap = 12 -- 165
		local cancelWidth = math.floor((contentWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 166
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 167
		local scene = toNode(React.createElement( -- 168
			"node", -- 168
			{ -- 168
				order = 10000, -- 168
				x = -width / 2, -- 168
				y = -height / 2, -- 168
				width = width, -- 168
				height = height, -- 168
				anchorX = 0, -- 168
				anchorY = 0 -- 168
			}, -- 168
			React.createElement( -- 168
				"node", -- 168
				{ -- 168
					tag = "mobile-llm-setup-backdrop", -- 168
					width = width, -- 168
					height = height, -- 168
					anchorX = 0, -- 168
					anchorY = 0, -- 168
					touchEnabled = true, -- 168
					swallowTouches = true, -- 168
					onTapped = close -- 168
				}, -- 168
				React.createElement(RoundedSurface, { -- 168
					width = width, -- 168
					height = height, -- 168
					radius = 0, -- 168
					fillColor = 2348810240, -- 168
					renderOrder = 0 -- 168
				}) -- 168
			), -- 168
			React.createElement( -- 168
				"node", -- 168
				{ -- 168
					order = 10, -- 168
					x = left, -- 168
					y = bottom, -- 168
					width = sheetWidth, -- 168
					height = sheetHeight, -- 168
					anchorX = 0, -- 168
					anchorY = 0, -- 168
					touchEnabled = true, -- 168
					swallowTouches = true -- 168
				}, -- 168
				React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 168
				React.createElement("label", { -- 168
					x = 20, -- 168
					y = sheetHeight - 24, -- 168
					anchorX = 0, -- 168
					anchorY = 1, -- 168
					fontName = fontName, -- 168
					fontSize = 22, -- 168
					text = zh and "从模板新增配置" or "Add from template", -- 168
					color3 = 16052712 -- 168
				}), -- 168
				React.createElement( -- 168
					"label", -- 168
					{ -- 168
						x = sheetWidth - 20, -- 168
						y = sheetHeight - 24, -- 168
						anchorX = 1, -- 168
						anchorY = 1, -- 168
						fontName = fontName, -- 168
						fontSize = 12, -- 168
						text = compactText(preset.model, shortLandscape and 42 or 24), -- 168
						color3 = 11055037 -- 168
					} -- 168
				), -- 168
				React.createElement("label", { -- 168
					x = 20, -- 168
					y = providerLabelY, -- 168
					anchorX = 0, -- 168
					anchorY = 1, -- 168
					fontName = fontName, -- 168
					fontSize = 14, -- 168
					text = zh and "配置模板" or "Template", -- 168
					color3 = 11055037 -- 168
				}), -- 168
				React.createElement( -- 168
					MobileButton, -- 177
					{ -- 177
						tag = "mobile-llm-provider-prev", -- 177
						x = 20, -- 177
						y = providerY, -- 177
						width = 48, -- 177
						text = "‹", -- 177
						renderOrder = 10, -- 177
						onTapped = function() return choose(-1) end -- 177
					} -- 177
				), -- 177
				React.createElement( -- 177
					MobileButton, -- 178
					{ -- 178
						tag = "mobile-llm-provider", -- 178
						x = 80, -- 178
						y = providerY, -- 178
						width = fieldWidth - 120, -- 178
						text = preset.name, -- 178
						renderOrder = 10, -- 178
						onTapped = function() return choose(1) end -- 178
					} -- 178
				), -- 178
				React.createElement( -- 178
					MobileButton, -- 179
					{ -- 179
						tag = "mobile-llm-provider-next", -- 179
						x = 20 + fieldWidth - 48, -- 179
						y = providerY, -- 179
						width = 48, -- 179
						text = "›", -- 179
						renderOrder = 10, -- 179
						onTapped = function() return choose(1) end -- 179
					} -- 179
				), -- 179
				React.createElement("label", { -- 179
					x = keyX, -- 179
					y = keyLabelY, -- 179
					anchorX = 0, -- 179
					anchorY = 1, -- 179
					fontName = fontName, -- 179
					fontSize = 14, -- 179
					text = "API Key", -- 179
					color3 = 11055037 -- 179
				}), -- 179
				React.createElement("node", { -- 179
					tag = "mobile-llm-key", -- 179
					ref = keyRef, -- 179
					renderOrder = 10, -- 179
					x = keyX, -- 179
					y = keyY, -- 179
					width = keyWidth, -- 179
					height = 44, -- 179
					anchorX = 0, -- 179
					anchorY = 0, -- 179
					onMount = keyInput.mount -- 179
				}), -- 179
				React.createElement( -- 179
					MobileButton, -- 182
					{ -- 182
						tag = "mobile-llm-paste", -- 182
						x = keyX + keyWidth + fieldGap, -- 182
						y = keyY - 2, -- 182
						width = keyButtonWidth, -- 182
						text = zh and "粘贴" or "Paste", -- 182
						renderOrder = 10, -- 182
						onTapped = function() -- 182
							if not keyInput.pasteFromClipboard(true) then -- 182
								____error = zh and "剪贴板为空" or "Clipboard is empty" -- 183
							else -- 183
								____error = "" -- 184
							end -- 184
							keyInput.refresh() -- 185
						end -- 182
					} -- 182
				), -- 182
				React.createElement("label", { -- 182
					tag = "mobile-llm-error", -- 182
					x = 20, -- 182
					y = 78, -- 182
					anchorX = 0, -- 182
					fontName = fontName, -- 182
					fontSize = 12, -- 182
					text = ____error, -- 182
					textWidth = contentWidth, -- 182
					alignment = "Left", -- 182
					color3 = 16739179 -- 182
				}), -- 182
				React.createElement(MobileButton, { -- 182
					tag = "mobile-llm-cancel", -- 182
					x = 20, -- 182
					y = 20, -- 182
					width = cancelWidth, -- 182
					text = zh and "返回" or "Back", -- 182
					renderOrder = 10, -- 182
					onTapped = close -- 182
				}), -- 182
				React.createElement(MobileButton, { -- 182
					tag = "mobile-llm-save", -- 182
					x = 20 + cancelWidth + actionGap, -- 182
					y = 20, -- 182
					width = contentWidth - cancelWidth - actionGap, -- 182
					text = zh and "新增并使用" or "Add and use", -- 182
					primary = true, -- 182
					renderOrder = 10, -- 182
					onTapped = save -- 182
				}) -- 182
			) -- 182
		)) -- 182
		if scene then -- 182
			host:addChild(scene) -- 192
		end -- 192
	end -- 142
	attachGamepad( -- 194
		host, -- 194
		{ -- 194
			initialTag = "mobile-llm-provider", -- 195
			onBack = function() -- 196
				if keyInput.isFocused() then -- 196
					keyInput.blur() -- 196
				else -- 196
					close() -- 196
				end -- 196
			end -- 196
		} -- 196
	) -- 196
	host:onAppChange(function(setting) -- 198
		if setting == "Locale" then -- 198
			zh = (string.match(App.locale, "^zh")) ~= nil -- 199
		end -- 199
		if setting == "Size" or setting == "Locale" then -- 199
			render() -- 200
		end -- 200
	end) -- 198
	host:onAppEvent(function(event) -- 202
		if event == "BackButton" then -- 202
			close() -- 202
		end -- 202
	end) -- 202
	host:onCleanup(function() -- 203
		disposed = true -- 203
		restoreCovered() -- 203
		if activeSetup == host then -- 203
			activeSetup = nil -- 203
		end -- 203
	end) -- 203
	render() -- 204
	return host -- 205
end -- 73
local function getMobileLLMConfigs() -- 216
	ensureLLMConfigTable() -- 217
	local rows = DB:query("select id, name, url, model, context_window\n\t\tfrom LLMConfig order by id asc") -- 218
	return __TS__ArrayFlatMap( -- 220
		rows or ({}), -- 220
		function(____, row) -- 220
			local id = tonumber(row[1]) -- 221
			if not id then -- 221
				return {} -- 222
			end -- 222
			return {{ -- 223
				id = id, -- 224
				name = tostring(row[2]), -- 225
				url = tostring(row[3]), -- 226
				model = tostring(row[4]), -- 227
				contextWindow = tonumber(row[5]) or 128000 -- 228
			}} -- 228
		end -- 220
	) -- 220
end -- 216
function ____exports.startMobileLLMManager(options) -- 240
	local render -- 240
	local configs = getMobileLLMConfigs() -- 241
	if #configs == 0 then -- 241
		return ____exports.startMobileLLMSetup({coveredNode = options.coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 243
	end -- 243
	if activeSetup ~= nil then -- 243
		activeSetup:removeFromParent(true) -- 249
	end -- 249
	local coveredNode = options.coveredNode -- 250
	if coveredNode then -- 250
		coveredNode.visible = false -- 251
	end -- 251
	local coveredRestored = false -- 252
	local function restoreCovered() -- 253
		if coveredRestored then -- 253
			return -- 254
		end -- 254
		coveredRestored = true -- 255
		if coveredNode and coveredNode.parent then -- 255
			coveredNode.visible = true -- 256
		end -- 256
	end -- 253
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 258
	local host = Node() -- 259
	host.tag = "mobile-llm-manager" -- 260
	host.order = 10000 -- 261
	host.renderGroup = true -- 262
	host.scaleX = App.devicePixelRatio -- 263
	host.scaleY = App.devicePixelRatio -- 264
	host:addTo(Director.systemUI) -- 265
	activeSetup = host -- 266
	local page = -1 -- 267
	local detailId = 0 -- 268
	local detailMode = "view" -- 269
	local detailKey = "" -- 270
	local detailError = "" -- 271
	local selectedId = options.selectedId -- 272
	local disposed = false -- 273
	local detailKeyRef = reference() -- 274
	local function canEdit() -- 275
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 275
	end -- 275
	local detailKeyInput = createTextInput({ -- 276
		fontSize = math.floor(15 * mobileFontScale), -- 277
		singleLine = true, -- 277
		isSecure = function() return true end, -- 277
		getText = function() return detailKey end, -- 278
		setText = function(value) -- 278
			detailKey = value -- 278
			detailError = "" -- 278
		end, -- 278
		getPlaceholder = function() return zh and "粘贴新的 API Key" or "Paste a new API key" end, -- 279
		isEnabled = canEdit, -- 279
		onReturn = function() return true end -- 280
	}) -- 280
	local function close(notify) -- 282
		if notify == nil then -- 282
			notify = true -- 282
		end -- 282
		if disposed then -- 282
			return -- 283
		end -- 283
		disposed = true -- 284
		detailKeyInput.blur() -- 285
		restoreCovered() -- 286
		host:removeFromParent(true) -- 287
		if activeSetup == host then -- 287
			activeSetup = nil -- 288
		end -- 288
		if notify then -- 288
			local ____opt_12 = options.onClose -- 288
			if ____opt_12 ~= nil then -- 288
				____opt_12() -- 289
			end -- 289
		end -- 289
	end -- 282
	local function select(id) -- 291
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 292
		options.onSelected(id) -- 293
		close() -- 294
	end -- 291
	local function openDetail(id) -- 296
		detailId = id -- 297
		detailMode = "view" -- 298
		detailKey = "" -- 299
		detailError = "" -- 300
		render() -- 301
	end -- 296
	local function saveDetailKey() -- 303
		if not canEdit() or detailId <= 0 then -- 303
			return -- 304
		end -- 304
		local key = trim(detailKey) -- 305
		if key == "" then -- 305
			detailError = zh and "请粘贴新的 API Key" or "Paste a new API key" -- 306
			render() -- 306
			return -- 306
		end -- 306
		local affected = DB:exec( -- 307
			"update LLMConfig set api_key = ?, updated_at = ? where id = ?", -- 307
			{ -- 307
				key, -- 307
				os.time(), -- 307
				detailId -- 307
			} -- 307
		) -- 307
		if affected <= 0 then -- 307
			detailError = zh and "API Key 保存失败" or "Could not save the API key" -- 308
			render() -- 308
			return -- 308
		end -- 308
		detailKeyInput.blur() -- 309
		detailKey = "" -- 310
		detailError = zh and "API Key 已更新" or "API key updated" -- 311
		detailMode = "view" -- 312
		render() -- 313
	end -- 303
	local function deleteDetail() -- 315
		if not canEdit() or detailId <= 0 then -- 315
			return -- 316
		end -- 316
		local deletingId = detailId -- 317
		local affected = DB:exec("delete from LLMConfig where id = ?", {deletingId}) -- 318
		if affected <= 0 then -- 318
			detailError = zh and "删除失败，请重试" or "Could not delete the configuration" -- 319
			render() -- 319
			return -- 319
		end -- 319
		configs = getMobileLLMConfigs() -- 320
		if selectedId == deletingId then -- 320
			local ____opt_14 = configs[1] -- 320
			selectedId = ____opt_14 and ____opt_14.id or 0 -- 322
			if selectedId > 0 then -- 322
				DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {selectedId}) -- 323
			else -- 323
				DB:exec("delete from Config where name = 'mobileRemixLLMConfigId'") -- 324
			end -- 324
			options.onSelected(selectedId) -- 325
		end -- 325
		detailId = 0 -- 327
		detailMode = "view" -- 328
		detailKey = "" -- 329
		detailError = "" -- 330
		page = -1 -- 331
		if #configs > 0 then -- 331
			render() -- 332
		else -- 332
			close(false) -- 334
			____exports.startMobileLLMSetup({coveredNode = coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 335
		end -- 335
	end -- 315
	local function add() -- 338
		close(false) -- 339
		local saved = false -- 340
		____exports.startMobileLLMSetup({ -- 341
			coveredNode = coveredNode, -- 342
			onSaved = function(id) -- 343
				saved = true -- 343
				options.onSelected(id) -- 343
			end, -- 343
			onClose = function() -- 344
				if saved then -- 344
					local ____opt_16 = options.onClose -- 344
					if ____opt_16 ~= nil then -- 344
						____opt_16() -- 345
					end -- 345
				else -- 345
					____exports.startMobileLLMManager(options) -- 346
				end -- 346
			end -- 344
		}) -- 344
	end -- 338
	render = function() -- 350
		if disposed then -- 350
			return -- 351
		end -- 351
		detailKeyInput.unmount() -- 352
		detailKeyRef = reference() -- 353
		host:removeAllChildren() -- 354
		host.scaleX = App.devicePixelRatio -- 355
		host.scaleY = App.devicePixelRatio -- 356
		local ____App_visualSize_18 = App.visualSize -- 357
		local width = ____App_visualSize_18.width -- 357
		local height = ____App_visualSize_18.height -- 357
		local safe = App.safeArea -- 358
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 359
		local rowsPerPage = shortLandscape and 3 or 5 -- 360
		local desiredHeight = detailId > 0 and 410 or math.max( -- 361
			260, -- 361
			160 + math.min(#configs, rowsPerPage) * 68 -- 361
		) -- 361
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 362
		local sheetHeight = math.min(desiredHeight, safe.height - (shortLandscape and 16 or 20)) -- 363
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 364
		local bottom = safe.y -- 365
		local contentWidth = sheetWidth - 40 -- 366
		local pageCount = math.max( -- 367
			1, -- 367
			math.ceil(#configs / rowsPerPage) -- 367
		) -- 367
		if page < 0 then -- 367
			local selectedIndex = __TS__ArrayFindIndex( -- 369
				configs, -- 369
				function(____, item) return item.id == selectedId end -- 369
			) -- 369
			page = selectedIndex < 0 and 0 or math.floor(selectedIndex / rowsPerPage) -- 370
		end -- 370
		page = math.max( -- 372
			0, -- 372
			math.min(pageCount - 1, page) -- 372
		) -- 372
		local pageItems = __TS__ArraySlice(configs, page * rowsPerPage, (page + 1) * rowsPerPage) -- 373
		local detail = __TS__ArrayFind( -- 374
			configs, -- 374
			function(____, item) return item.id == detailId end -- 374
		) -- 374
		local switchPending = options.taskRunning and (options.runningId or selectedId) ~= selectedId -- 375
		local ____toNode_39 = toNode -- 376
		local ____React_createElement_38 = React.createElement -- 376
		local ____temp_36 = { -- 376
			order = 10000, -- 376
			x = -width / 2, -- 376
			y = -height / 2, -- 376
			width = width, -- 376
			height = height, -- 376
			anchorX = 0, -- 376
			anchorY = 0 -- 376
		} -- 376
		local ____React_createElement_result_37 = React.createElement( -- 376
			"node", -- 376
			{ -- 376
				tag = "mobile-llm-manager-backdrop", -- 376
				width = width, -- 376
				height = height, -- 376
				anchorX = 0, -- 376
				anchorY = 0, -- 376
				touchEnabled = true, -- 376
				swallowTouches = true, -- 376
				onTapped = function() return close() end -- 376
			}, -- 376
			React.createElement(RoundedSurface, { -- 376
				width = width, -- 376
				height = height, -- 376
				radius = 0, -- 376
				fillColor = 2348810240, -- 376
				renderOrder = 0 -- 376
			}) -- 376
		) -- 376
		local ____React_createElement_35 = React.createElement -- 376
		local ____temp_33 = { -- 376
			order = 10, -- 376
			x = left, -- 376
			y = bottom, -- 376
			width = sheetWidth, -- 376
			height = sheetHeight, -- 376
			anchorX = 0, -- 376
			anchorY = 0, -- 376
			touchEnabled = true, -- 376
			swallowTouches = true -- 376
		} -- 376
		local ____React_createElement_result_34 = React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}) -- 376
		local ____detail_32 -- 382
		if detail then -- 382
			local ____temp_24 -- 382
			if detailMode == "key" then -- 382
				____temp_24 = React.createElement( -- 382
					"node", -- 382
					{tag = "mobile-llm-detail-key"}, -- 382
					React.createElement("label", { -- 382
						x = 20, -- 382
						y = sheetHeight - 24, -- 382
						anchorX = 0, -- 382
						anchorY = 1, -- 382
						fontName = fontName, -- 382
						fontSize = 22, -- 382
						text = zh and "修改 API Key" or "Update API key", -- 382
						color3 = 16052712 -- 382
					}), -- 382
					React.createElement( -- 382
						"label", -- 382
						{ -- 382
							x = 20, -- 382
							y = sheetHeight - 66, -- 382
							anchorX = 0, -- 382
							anchorY = 1, -- 382
							fontName = fontName, -- 382
							fontSize = 13, -- 382
							text = compactText(detail.name, shortLandscape and 44 or 28), -- 382
							color3 = 11055037 -- 382
						} -- 382
					), -- 382
					React.createElement("label", { -- 382
						x = 20, -- 382
						y = sheetHeight - 104, -- 382
						anchorX = 0, -- 382
						anchorY = 1, -- 382
						fontName = fontName, -- 382
						fontSize = 13, -- 382
						text = zh and "原 Key 不会显示，保存后立即替换" or "The current key stays hidden and will be replaced", -- 382
						color3 = 11055037 -- 382
					}), -- 382
					React.createElement("node", { -- 382
						tag = "mobile-llm-detail-key-input", -- 382
						ref = detailKeyRef, -- 382
						renderOrder = 10, -- 382
						x = 20, -- 382
						y = sheetHeight - 166, -- 382
						width = contentWidth - 104, -- 382
						height = 44, -- 382
						anchorX = 0, -- 382
						anchorY = 0, -- 382
						onMount = detailKeyInput.mount -- 382
					}), -- 382
					React.createElement( -- 382
						MobileButton, -- 387
						{ -- 387
							tag = "mobile-llm-detail-key-paste", -- 387
							x = contentWidth - 72, -- 387
							y = sheetHeight - 168, -- 387
							width = 92, -- 387
							text = zh and "粘贴" or "Paste", -- 387
							renderOrder = 10, -- 387
							onTapped = function() -- 387
								if not detailKeyInput.pasteFromClipboard(true) then -- 387
									detailError = zh and "剪贴板为空" or "Clipboard is empty" -- 388
								else -- 388
									detailError = "" -- 389
								end -- 389
								detailKeyInput.refresh() -- 390
							end -- 387
						} -- 387
					), -- 387
					React.createElement("label", { -- 387
						x = 20, -- 387
						y = 82, -- 387
						anchorX = 0, -- 387
						fontName = fontName, -- 387
						fontSize = 12, -- 387
						text = detailError, -- 387
						textWidth = contentWidth, -- 387
						alignment = "Left", -- 387
						color3 = 16739179 -- 387
					}), -- 387
					React.createElement( -- 387
						MobileButton, -- 393
						{ -- 393
							tag = "mobile-llm-detail-key-cancel", -- 393
							x = 20, -- 393
							y = 20, -- 393
							width = math.floor((contentWidth - 12) * 0.36), -- 393
							text = zh and "取消" or "Cancel", -- 393
							renderOrder = 10, -- 393
							onTapped = function() -- 393
								detailKeyInput.blur() -- 393
								detailMode = "view" -- 393
								detailKey = "" -- 393
								detailError = "" -- 393
								render() -- 393
							end -- 393
						} -- 393
					), -- 393
					React.createElement( -- 393
						MobileButton, -- 394
						{ -- 394
							tag = "mobile-llm-detail-key-save", -- 394
							x = 32 + math.floor((contentWidth - 12) * 0.36), -- 394
							y = 20, -- 394
							width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 394
							text = zh and "保存新 Key" or "Save new key", -- 394
							primary = true, -- 394
							renderOrder = 10, -- 394
							onTapped = saveDetailKey -- 394
						} -- 394
					) -- 394
				) -- 394
			else -- 394
				local ____temp_23 -- 395
				if detailMode == "delete" then -- 395
					____temp_23 = React.createElement( -- 395
						"node", -- 395
						{tag = "mobile-llm-detail-delete"}, -- 395
						React.createElement("label", { -- 395
							x = 20, -- 395
							y = sheetHeight - 24, -- 395
							anchorX = 0, -- 395
							anchorY = 1, -- 395
							fontName = fontName, -- 395
							fontSize = 22, -- 395
							text = zh and "删除这个配置？" or "Delete this configuration?", -- 395
							color3 = 16052712 -- 395
						}), -- 395
						React.createElement( -- 395
							"label", -- 395
							{ -- 395
								x = 20, -- 395
								y = sheetHeight - 78, -- 395
								anchorX = 0, -- 395
								anchorY = 1, -- 395
								fontName = fontName, -- 395
								fontSize = 16, -- 395
								text = compactText(detail.name, shortLandscape and 52 or 32), -- 395
								color3 = 4294935941 -- 395
							} -- 395
						), -- 395
						React.createElement("label", { -- 395
							x = 20, -- 395
							y = sheetHeight - 120, -- 395
							anchorX = 0, -- 395
							anchorY = 1, -- 395
							fontName = fontName, -- 395
							fontSize = 13, -- 395
							text = zh and "删除后无法恢复；若它是当前配置，将自动切换到下一项。" or "This cannot be undone. The next configuration will become active.", -- 395
							textWidth = contentWidth, -- 395
							alignment = "Left", -- 395
							color3 = 11055037 -- 395
						}), -- 395
						React.createElement("label", { -- 395
							x = 20, -- 395
							y = 82, -- 395
							anchorX = 0, -- 395
							fontName = fontName, -- 395
							fontSize = 12, -- 395
							text = detailError, -- 395
							textWidth = contentWidth, -- 395
							alignment = "Left", -- 395
							color3 = 16739179 -- 395
						}), -- 395
						React.createElement( -- 395
							MobileButton, -- 400
							{ -- 400
								tag = "mobile-llm-detail-delete-cancel", -- 400
								x = 20, -- 400
								y = 20, -- 400
								width = math.floor((contentWidth - 12) * 0.42), -- 400
								text = zh and "保留配置" or "Keep it", -- 400
								renderOrder = 10, -- 400
								onTapped = function() -- 400
									detailMode = "view" -- 400
									detailError = "" -- 400
									render() -- 400
								end -- 400
							} -- 400
						), -- 400
						React.createElement( -- 400
							MobileButton, -- 401
							{ -- 401
								tag = "mobile-llm-detail-delete-confirm", -- 401
								x = 32 + math.floor((contentWidth - 12) * 0.42), -- 401
								y = 20, -- 401
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.42), -- 401
								text = zh and "确认删除" or "Delete", -- 401
								danger = true, -- 401
								renderOrder = 10, -- 401
								onTapped = deleteDetail -- 401
							} -- 401
						) -- 401
					) -- 401
				else -- 401
					local ____React_createElement_22 = React.createElement -- 401
					local ____temp_20 = {tag = "mobile-llm-detail"} -- 401
					local ____React_createElement_result_21 = React.createElement( -- 401
						"label", -- 401
						{ -- 401
							x = 20, -- 401
							y = sheetHeight - 24, -- 401
							anchorX = 0, -- 401
							anchorY = 1, -- 401
							fontName = fontName, -- 401
							fontSize = 22, -- 401
							text = compactText(detail.name, 28), -- 401
							color3 = 16052712 -- 401
						} -- 401
					) -- 401
					local ____temp_19 -- 404
					if detailError ~= "" then -- 404
						____temp_19 = React.createElement("label", { -- 404
							x = sheetWidth - 20, -- 404
							y = sheetHeight - 25, -- 404
							anchorX = 1, -- 404
							anchorY = 1, -- 404
							fontName = fontName, -- 404
							fontSize = 12, -- 404
							text = detailError, -- 404
							color3 = 4286505640 -- 404
						}) -- 404
					else -- 404
						____temp_19 = nil -- 404
					end -- 404
					____temp_23 = ____React_createElement_22( -- 404
						"node", -- 404
						____temp_20, -- 404
						____React_createElement_result_21, -- 404
						____temp_19, -- 404
						React.createElement("label", { -- 404
							x = 20, -- 404
							y = sheetHeight - 68, -- 404
							anchorX = 0, -- 404
							anchorY = 1, -- 404
							fontName = fontName, -- 404
							fontSize = 13, -- 404
							text = zh and "模型" or "Model", -- 404
							color3 = 11055037 -- 404
						}), -- 404
						React.createElement( -- 404
							"label", -- 404
							{ -- 404
								x = 20, -- 404
								y = sheetHeight - 94, -- 404
								anchorX = 0, -- 404
								anchorY = 1, -- 404
								fontName = fontName, -- 404
								fontSize = 15, -- 404
								text = compactText(detail.model, shortLandscape and 56 or 38), -- 404
								color3 = 16052712 -- 404
							} -- 404
						), -- 404
						React.createElement("label", { -- 404
							x = 20, -- 404
							y = sheetHeight - 132, -- 404
							anchorX = 0, -- 404
							anchorY = 1, -- 404
							fontName = fontName, -- 404
							fontSize = 13, -- 404
							text = "API URL", -- 404
							color3 = 11055037 -- 404
						}), -- 404
						React.createElement( -- 404
							"label", -- 404
							{ -- 404
								x = 20, -- 404
								y = sheetHeight - 158, -- 404
								anchorX = 0, -- 404
								anchorY = 1, -- 404
								fontName = fontName, -- 404
								fontSize = 13, -- 404
								text = compactText(detail.url, shortLandscape and 72 or 42), -- 404
								color3 = 16052712 -- 404
							} -- 404
						), -- 404
						React.createElement( -- 404
							"label", -- 404
							{ -- 404
								x = 20, -- 404
								y = sheetHeight - 200, -- 404
								anchorX = 0, -- 404
								anchorY = 1, -- 404
								fontName = fontName, -- 404
								fontSize = 13, -- 404
								text = ((zh and "上下文" or "Context") .. "  ") .. tostring(detail.contextWindow), -- 404
								color3 = 11055037 -- 404
							} -- 404
						), -- 404
						React.createElement( -- 404
							MobileButton, -- 411
							{ -- 411
								tag = "mobile-llm-detail-key-edit", -- 411
								x = 20, -- 411
								y = 76, -- 411
								width = math.floor((contentWidth - 12) * 0.62), -- 411
								text = zh and "修改 API Key" or "Update API key", -- 411
								renderOrder = 10, -- 411
								onTapped = function() -- 411
									detailMode = "key" -- 411
									detailKey = "" -- 411
									detailError = "" -- 411
									render() -- 411
								end -- 411
							} -- 411
						), -- 411
						React.createElement( -- 411
							MobileButton, -- 412
							{ -- 412
								tag = "mobile-llm-detail-delete", -- 412
								x = 32 + math.floor((contentWidth - 12) * 0.62), -- 412
								y = 76, -- 412
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.62), -- 412
								text = zh and "删除" or "Delete", -- 412
								danger = true, -- 412
								renderOrder = 10, -- 412
								onTapped = function() -- 412
									detailMode = "delete" -- 412
									detailError = "" -- 412
									render() -- 412
								end -- 412
							} -- 412
						), -- 412
						React.createElement( -- 412
							MobileButton, -- 413
							{ -- 413
								tag = "mobile-llm-detail-back", -- 413
								x = 20, -- 413
								y = 20, -- 413
								width = math.floor((contentWidth - 12) * 0.36), -- 413
								text = zh and "返回列表" or "Back", -- 413
								renderOrder = 10, -- 413
								onTapped = function() -- 413
									detailId = 0 -- 413
									render() -- 413
								end -- 413
							} -- 413
						), -- 413
						React.createElement( -- 413
							MobileButton, -- 414
							{ -- 414
								tag = "mobile-llm-detail-select", -- 414
								x = 32 + math.floor((contentWidth - 12) * 0.36), -- 414
								y = 20, -- 414
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 414
								text = detail.id == selectedId and (switchPending and (zh and "下一轮使用" or "Use next") or (options.taskRunning and (zh and "本轮使用" or "In this run") or (zh and "当前使用" or "In use"))) or (zh and "切换到此配置" or "Use this config"), -- 414
								primary = detail.id ~= selectedId, -- 414
								renderOrder = 10, -- 414
								onTapped = function() return select(detail.id) end -- 414
							} -- 414
						) -- 414
					) -- 414
				end -- 414
				____temp_24 = ____temp_23 -- 395
			end -- 395
			____detail_32 = ____temp_24 -- 382
		else -- 382
			local ____React_createElement_31 = React.createElement -- 382
			local ____array_30 = __TS__SparseArrayNew( -- 382
				"node", -- 382
				{tag = "mobile-llm-list"}, -- 382
				React.createElement("label", { -- 382
					x = 20, -- 382
					y = sheetHeight - 24, -- 382
					anchorX = 0, -- 382
					anchorY = 1, -- 382
					fontName = fontName, -- 382
					fontSize = 22, -- 382
					text = zh and "模型配置" or "Model configurations", -- 382
					color3 = 16052712 -- 382
				}), -- 382
				React.createElement("label", { -- 382
					x = 20, -- 382
					y = sheetHeight - 58, -- 382
					anchorX = 0, -- 382
					anchorY = 1, -- 382
					fontName = fontName, -- 382
					fontSize = 13, -- 382
					text = options.taskRunning and (zh and "切换将在下一轮生效" or "Changes apply to the next run") or (zh and "选择当前 Remix 使用的配置" or "Choose the configuration for Remix"), -- 382
					color3 = 11055037 -- 382
				}) -- 382
			) -- 382
			local ____temp_25 -- 421
			if pageCount > 1 then -- 421
				____temp_25 = React.createElement( -- 421
					"label", -- 421
					{ -- 421
						x = sheetWidth - 20, -- 421
						y = sheetHeight - 58, -- 421
						anchorX = 1, -- 421
						anchorY = 1, -- 421
						fontName = fontName, -- 421
						fontSize = 12, -- 421
						text = (tostring(page + 1) .. " / ") .. tostring(pageCount), -- 421
						color3 = 11055037 -- 421
					} -- 421
				) -- 421
			else -- 421
				____temp_25 = nil -- 421
			end -- 421
			__TS__SparseArrayPush( -- 421
				____array_30, -- 421
				____temp_25, -- 421
				__TS__ArrayMap( -- 422
					pageItems, -- 422
					function(____, item, index) -- 422
						local y = sheetHeight - 126 - index * 68 -- 423
						local selected = item.id == selectedId -- 424
						local ____React_createElement_28 = React.createElement -- 424
						local ____array_27 = __TS__SparseArrayNew( -- 424
							"node", -- 424
							{ -- 424
								key = tostring(item.id), -- 424
								tag = "mobile-llm-config-" .. tostring(item.id), -- 424
								x = 20, -- 424
								y = y, -- 424
								width = contentWidth, -- 424
								height = 54, -- 424
								anchorX = 0, -- 424
								anchorY = 0, -- 424
								touchEnabled = true, -- 424
								swallowTouches = true, -- 424
								onTapped = function() return select(item.id) end -- 424
							}, -- 424
							React.createElement(RoundedSurface, { -- 424
								width = contentWidth, -- 424
								height = 54, -- 424
								radius = 14, -- 424
								topColor = selected and 4282004512 or 4280953902, -- 424
								bottomColor = selected and 4280360210 or 4279966750, -- 424
								borderWidth = 1, -- 424
								borderColor = selected and 4294954035 or 4281940797 -- 424
							}), -- 424
							React.createElement( -- 424
								"draw-node", -- 424
								{x = 20, y = 27}, -- 424
								React.createElement("dot-shape", {radius = 8, color = selected and 4294954035 or 4285495432}), -- 424
								React.createElement("dot-shape", {radius = selected and 3 or 5, color = selected and 4279702282 or 4279966750}) -- 424
							), -- 424
							React.createElement( -- 424
								"label", -- 424
								{ -- 424
									x = 38, -- 424
									y = 34, -- 424
									anchorX = 0, -- 424
									fontName = fontName, -- 424
									fontSize = 15, -- 424
									text = compactText(item.name, shortLandscape and 34 or 22), -- 424
									color3 = 16052712 -- 424
								} -- 424
							), -- 424
							React.createElement( -- 424
								"label", -- 424
								{ -- 424
									x = 38, -- 424
									y = 15, -- 424
									anchorX = 0, -- 424
									fontName = fontName, -- 424
									fontSize = 11, -- 424
									text = compactText(item.model, shortLandscape and 52 or 30), -- 424
									color3 = 11055037 -- 424
								} -- 424
							) -- 424
						) -- 424
						local ____selected_26 -- 430
						if selected then -- 430
							____selected_26 = React.createElement("label", { -- 430
								x = contentWidth - 54, -- 430
								y = 27, -- 430
								anchorX = 1, -- 430
								fontName = fontName, -- 430
								fontSize = 11, -- 430
								text = switchPending and (zh and "下一轮" or "Next") or (options.taskRunning and (zh and "本轮" or "Running") or (zh and "当前" or "Current")), -- 430
								color3 = 16763955 -- 430
							}) -- 430
						else -- 430
							____selected_26 = nil -- 430
						end -- 430
						__TS__SparseArrayPush( -- 430
							____array_27, -- 430
							____selected_26, -- 430
							React.createElement( -- 430
								"node", -- 430
								{ -- 430
									tag = "mobile-llm-detail-" .. tostring(item.id), -- 430
									x = contentWidth - 44, -- 430
									y = 0, -- 430
									width = 44, -- 430
									height = 54, -- 430
									anchorX = 0, -- 430
									anchorY = 0, -- 430
									touchEnabled = true, -- 430
									swallowTouches = true, -- 430
									onTapped = function() return openDetail(item.id) end -- 430
								}, -- 430
								React.createElement("label", { -- 430
									x = 26, -- 430
									y = 27, -- 430
									fontName = fontName, -- 430
									fontSize = 18, -- 430
									text = "›", -- 430
									color3 = 11055037 -- 430
								}) -- 430
							) -- 430
						) -- 430
						return ____React_createElement_28(__TS__SparseArraySpread(____array_27)) -- 425
					end -- 422
				) -- 422
			) -- 422
			local ____temp_29 -- 436
			if pageCount > 1 then -- 436
				____temp_29 = React.createElement( -- 436
					"node", -- 436
					nil, -- 436
					React.createElement( -- 436
						MobileButton, -- 437
						{ -- 437
							tag = "mobile-llm-page-prev", -- 437
							x = 20, -- 437
							y = 20, -- 437
							width = 54, -- 437
							text = "‹", -- 437
							renderOrder = 10, -- 437
							onTapped = function() -- 437
								page = (page - 1 + pageCount) % pageCount -- 437
								render() -- 437
							end -- 437
						} -- 437
					), -- 437
					React.createElement( -- 437
						MobileButton, -- 438
						{ -- 438
							tag = "mobile-llm-page-next", -- 438
							x = 86, -- 438
							y = 20, -- 438
							width = 54, -- 438
							text = "›", -- 438
							renderOrder = 10, -- 438
							onTapped = function() -- 438
								page = (page + 1) % pageCount -- 438
								render() -- 438
							end -- 438
						} -- 438
					) -- 438
				) -- 438
			else -- 438
				____temp_29 = React.createElement( -- 438
					MobileButton, -- 439
					{ -- 439
						tag = "mobile-llm-close", -- 439
						x = 20, -- 439
						y = 20, -- 439
						width = math.floor(contentWidth * 0.28), -- 439
						text = zh and "关闭" or "Close", -- 439
						renderOrder = 10, -- 439
						onTapped = function() return close() end -- 439
					} -- 439
				) -- 439
			end -- 439
			__TS__SparseArrayPush( -- 439
				____array_30, -- 439
				____temp_29, -- 439
				React.createElement( -- 439
					MobileButton, -- 440
					{ -- 440
						tag = "mobile-llm-add", -- 440
						x = pageCount > 1 and 152 or 32 + math.floor(contentWidth * 0.28), -- 440
						y = 20, -- 440
						width = pageCount > 1 and contentWidth - 132 or contentWidth - 12 - math.floor(contentWidth * 0.28), -- 440
						text = zh and "＋ 从模板新增" or "+ Add from template", -- 440
						primary = true, -- 440
						renderOrder = 10, -- 440
						onTapped = add -- 440
					} -- 440
				) -- 440
			) -- 440
			____detail_32 = ____React_createElement_31(__TS__SparseArraySpread(____array_30)) -- 440
		end -- 440
		local scene = ____toNode_39(____React_createElement_38( -- 376
			"node", -- 376
			____temp_36, -- 376
			____React_createElement_result_37, -- 376
			____React_createElement_35("node", ____temp_33, ____React_createElement_result_34, ____detail_32) -- 376
		)) -- 376
		if scene then -- 376
			host:addChild(scene) -- 445
		end -- 445
	end -- 350
	local ____attachGamepad_42 = attachGamepad -- 447
	local ____opt_40 = __TS__ArrayFind( -- 447
		configs, -- 448
		function(____, item) return item.id == selectedId end -- 448
	) -- 448
	____attachGamepad_42( -- 447
		host, -- 447
		{ -- 447
			initialTag = "mobile-llm-config-" .. tostring(____opt_40 and ____opt_40.id or selectedId), -- 448
			onBack = function() -- 449
				if detailKeyInput.isFocused() then -- 449
					detailKeyInput.blur() -- 450
				elseif detailMode ~= "view" then -- 450
					detailMode = "view" -- 451
					detailKey = "" -- 451
					detailError = "" -- 451
					render() -- 451
				elseif detailId > 0 then -- 451
					detailId = 0 -- 452
					render() -- 452
				else -- 452
					close() -- 453
				end -- 453
			end -- 449
		} -- 449
	) -- 449
	host:onAppChange(function(setting) -- 456
		if setting == "Locale" then -- 456
			zh = (string.match(App.locale, "^zh")) ~= nil -- 457
		end -- 457
		if setting == "Size" or setting == "Locale" then -- 457
			render() -- 458
		end -- 458
	end) -- 456
	host:onAppEvent(function(event) -- 460
		if event == "BackButton" then -- 460
			if detailId > 0 then -- 460
				detailId = 0 -- 460
				render() -- 460
			else -- 460
				close() -- 460
			end -- 460
		end -- 460
	end) -- 460
	host:onCleanup(function() -- 461
		disposed = true -- 461
		restoreCovered() -- 461
		if activeSetup == host then -- 461
			activeSetup = nil -- 461
		end -- 461
	end) -- 461
	render() -- 462
	return host -- 463
end -- 240
return ____exports -- 240