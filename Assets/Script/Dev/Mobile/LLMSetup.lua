-- [tsx]: LLMSetup.tsx
local ____lualib = require("lualib_bundle") -- 1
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
local ____Accessibility = require("Dev.Mobile.Accessibility") -- 6
local mobileFontScale = ____Accessibility.mobileFontScale -- 6
local ____Controls = require("Dev.Mobile.Controls") -- 7
local MobileButton = ____Controls.MobileButton -- 7
local MobilePanelSurface = ____Controls.MobilePanelSurface -- 7
local ____TextInput = require("Dev.Mobile.TextInput") -- 8
local createTextInput = ____TextInput.createTextInput -- 8
local ____Visual = require("Dev.Mobile.Visual") -- 9
local RoundedSurface = ____Visual.RoundedSurface -- 9
function compactText(value, limit) -- 250
	local length = (utf8.len(value)) or 0 -- 251
	if length <= limit then -- 251
		return value -- 252
	end -- 252
	local stop = utf8.offset(value, limit) or #value -- 253
	return string.sub(value, 1, stop - 1) .. "…" -- 254
end -- 254
local function auxiliary(body) -- 36
	return ("{\"auxiliaryOptions\":" .. body) .. "}" -- 36
end -- 36
____exports.mobileLLMPresets = { -- 37
	{ -- 38
		id = "deepseek", -- 38
		name = "DeepSeek", -- 38
		url = "https://api.deepseek.com/v1/chat/completions", -- 38
		model = "deepseek-flash", -- 38
		contextWindow = 1000000, -- 38
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 38
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 38
	}, -- 38
	{ -- 39
		id = "atomrouter", -- 39
		name = "AtomRouter", -- 39
		url = "https://atomrouter.osgame.org/v1/chat/completions", -- 39
		model = "deepseek-flash", -- 39
		contextWindow = 1000000, -- 39
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 39
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 39
	}, -- 39
	{ -- 40
		id = "moonshot", -- 40
		name = "Moonshot", -- 40
		url = "https://api.moonshot.cn/v1/chat/completions", -- 40
		model = "kimi-k3.1-pro", -- 40
		contextWindow = 1000000, -- 40
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 40
		customOptions = auxiliary("{\"reasoning_effort\":\"low\"}") -- 40
	}, -- 40
	{ -- 41
		id = "qwen", -- 41
		name = "Qwen", -- 41
		url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", -- 41
		model = "qwen3.8-max", -- 41
		contextWindow = 1000000, -- 41
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 41
		customOptions = auxiliary("{\"reasoning_effort\":null,\"enable_thinking\":false}") -- 41
	}, -- 41
	{ -- 42
		id = "openrouter", -- 42
		name = "OpenRouter", -- 42
		url = "https://openrouter.ai/api/v1/chat/completions", -- 42
		model = "~anthropic/claude-sonnet-latest", -- 42
		contextWindow = 128000, -- 42
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 42
		customOptions = auxiliary("{\"reasoning_effort\":null,\"reasoning\":{\"effort\":\"none\"}}") -- 42
	}, -- 42
	{ -- 43
		id = "openai", -- 43
		name = "OpenAI", -- 43
		url = "https://api.openai.com/v1/chat/completions", -- 43
		model = "gpt-5.6", -- 43
		contextWindow = 128000, -- 43
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 43
		customOptions = auxiliary("{\"reasoning_effort\":\"none\"}") -- 43
	}, -- 43
	{ -- 44
		id = "aihubmix", -- 44
		name = "AiHubMix", -- 44
		url = "https://aihubmix.com/v1/chat/completions", -- 44
		model = "gpt-5.6-luna", -- 44
		contextWindow = 128000, -- 44
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 44
		customOptions = auxiliary("{\"reasoning_effort\":\"none\"}") -- 44
	}, -- 44
	{ -- 45
		id = "siliconflow", -- 45
		name = "SiliconFlow", -- 45
		url = "https://api.siliconflow.cn/v1/chat/completions", -- 45
		model = "deepseek-ai/DeepSeek-V4.1-Flash", -- 45
		contextWindow = 128000, -- 45
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 45
		customOptions = auxiliary("{\"reasoning_effort\":null,\"enable_thinking\":false}") -- 45
	}, -- 45
	{ -- 46
		id = "volcengine", -- 46
		name = "VolcEngine", -- 46
		url = "https://ark.cn-beijing.volces.com/api/v3/chat/completions", -- 46
		model = "doubao-seed-2-0-pro-260215", -- 46
		contextWindow = 128000, -- 46
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 46
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 46
	}, -- 46
	{ -- 47
		id = "volcengine-coding-plan", -- 47
		name = "VolcEngine Coding Plan", -- 47
		url = "https://ark.cn-beijing.volces.com/api/coding/v3/chat/completions", -- 47
		model = "ark-code-latest", -- 47
		contextWindow = 128000, -- 47
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 47
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 47
	}, -- 47
	{ -- 48
		id = "byteplus", -- 48
		name = "BytePlus", -- 48
		url = "https://ark.ap-southeast.bytepluses.com/api/v3/chat/completions", -- 48
		model = "dola-seed-2-1-turbo-260628", -- 48
		contextWindow = 128000, -- 48
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 48
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 48
	}, -- 48
	{ -- 49
		id = "byteplus-coding-plan", -- 49
		name = "BytePlus Coding Plan", -- 49
		url = "https://ark.ap-southeast.bytepluses.com/api/coding/v3/chat/completions", -- 49
		model = "ark-code-latest", -- 49
		contextWindow = 128000, -- 49
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 49
		customOptions = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 49
	}, -- 49
	{ -- 50
		id = "minimax", -- 50
		name = "MiniMax", -- 50
		url = "https://api.minimax.io/v1/chat/completions", -- 50
		model = "MiniMax-M3.1-Flash", -- 50
		contextWindow = 1000000, -- 50
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 50
		customOptions = auxiliary("{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"adaptive\"}}") -- 50
	}, -- 50
	{ -- 51
		id = "minimax-cn", -- 51
		name = "MiniMax (CN)", -- 51
		url = "https://api.minimaxi.com/v1/chat/completions", -- 51
		model = "MiniMax-M3.1-Flash", -- 51
		contextWindow = 1000000, -- 51
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 51
		customOptions = auxiliary("{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"adaptive\"}}") -- 51
	}, -- 51
	{ -- 52
		id = "mimo", -- 52
		name = "Xiaomi MiMo", -- 52
		url = "https://api.xiaomimimo.com/v1/chat/completions", -- 52
		model = "mimo-v2.6-pro", -- 52
		contextWindow = 1000000, -- 52
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 52
		customOptions = "{\"max_tokens\":null,\"max_completion_tokens\":64000,\"top_p\":0.95,\"auxiliaryOptions\":{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}}" -- 52
	}, -- 52
	{ -- 53
		id = "zai", -- 53
		name = "ZAI", -- 53
		url = "https://open.bigmodel.cn/api/paas/v4/chat/completions", -- 53
		model = "glm-5.3", -- 53
		contextWindow = 1000000, -- 53
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 53
		customOptions = "{\"thinking\":{\"type\":\"enabled\"},\"auxiliaryOptions\":{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"enabled\"}}}" -- 53
	}, -- 53
	{ -- 54
		id = "zai-coding-plan", -- 54
		name = "ZAI Coding Plan", -- 54
		url = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions", -- 54
		model = "glm-5.3", -- 54
		contextWindow = 1000000, -- 54
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 54
		customOptions = "{\"thinking\":{\"type\":\"enabled\"},\"auxiliaryOptions\":{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"enabled\"}}}" -- 54
	}, -- 54
	{ -- 55
		id = "ollama", -- 55
		name = "Ollama", -- 55
		url = "http://localhost:11434/v1/chat/completions", -- 55
		model = "llama3.2", -- 55
		contextWindow = 128000, -- 55
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 55
		customOptions = auxiliary("{\"reasoning_effort\":\"none\"}") -- 55
	}, -- 55
	{ -- 56
		id = "vllm", -- 56
		name = "vLLM", -- 56
		url = "http://localhost:8000/v1/chat/completions", -- 56
		model = "meta-llama/Llama-3.1-8B-Instruct", -- 56
		contextWindow = 128000, -- 56
		maxTokens = AGENT_DEFAULTS.llmMaxTokens, -- 56
		customOptions = auxiliary("{\"reasoning_effort\":\"none\",\"chat_template_kwargs\":{\"enable_thinking\":false}}") -- 56
	} -- 56
} -- 56
local fontName = "sarasa-mono-sc-regular" -- 59
local function trim(value) -- 60
	return (string.match(value, "^%s*(.-)%s*$")) or "" -- 60
end -- 60
local activeSetup -- 61
local function ensureLLMConfigTable() -- 63
	DB:exec("CREATE TABLE IF NOT EXISTS LLMConfig(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tname TEXT NOT NULL, url TEXT NOT NULL, model TEXT NOT NULL, api_key TEXT NOT NULL,\n\t\tcontext_window INTEGER NOT NULL DEFAULT 64000, temperature REAL NOT NULL DEFAULT 0.1,\n\t\tmax_tokens INTEGER NOT NULL DEFAULT 64000, reasoning_effort TEXT NOT NULL DEFAULT '',\n\t\tcustom_options TEXT NOT NULL DEFAULT '', supports_function_calling INTEGER NOT NULL DEFAULT 1,\n\t\tactive INTEGER NOT NULL DEFAULT 1, created_at INTEGER, updated_at INTEGER\n\t)") -- 64
	upgradeLLMConfig() -- 72
end -- 63
local function uniqueConfigName(base) -- 75
	local rows = DB:query("select name from LLMConfig") -- 76
	local names = __TS__ArrayMap( -- 77
		rows or ({}), -- 77
		function(____, row) return tostring(row[1]) end -- 77
	) -- 77
	if __TS__ArrayIndexOf(names, base) < 0 then -- 77
		return base -- 78
	end -- 78
	local suffix = 2 -- 79
	while __TS__ArrayIndexOf( -- 79
		names, -- 80
		(base .. " ") .. tostring(suffix) -- 80
	) >= 0 do -- 80
		suffix = suffix + 1 -- 80
	end -- 80
	return (base .. " ") .. tostring(suffix) -- 81
end -- 75
function ____exports.hasMobileLLMConfig() -- 84
	ensureLLMConfigTable() -- 85
	local rows = DB:query("select id from LLMConfig limit 1") -- 86
	return rows ~= nil and #rows > 0 -- 87
end -- 84
function ____exports.startMobileLLMSetup(options) -- 90
	local render -- 90
	if activeSetup ~= nil then -- 90
		activeSetup:removeFromParent(true) -- 91
	end -- 91
	local coveredNode = options.coveredNode -- 92
	if coveredNode then -- 92
		coveredNode.visible = false -- 93
	end -- 93
	local coveredRestored = false -- 94
	local function restoreCovered() -- 95
		if coveredRestored then -- 95
			return -- 96
		end -- 96
		coveredRestored = true -- 97
		if coveredNode and coveredNode.parent then -- 97
			coveredNode.visible = true -- 98
		end -- 98
	end -- 95
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 100
	local host = Node() -- 101
	host.tag = "mobile-llm-setup" -- 102
	host.order = 10000 -- 103
	host.renderGroup = true -- 104
	host.scaleX = App.devicePixelRatio -- 105
	host.scaleY = App.devicePixelRatio -- 106
	host:addTo(Director.systemUI) -- 107
	activeSetup = host -- 108
	local presetIndex = 0 -- 109
	local apiKey = "" -- 110
	local ____error = "" -- 111
	local disposed = false -- 112
	local keyRef = reference() -- 113
	local function canEdit() -- 114
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 114
	end -- 114
	local keyInput = createTextInput({ -- 115
		fontSize = math.floor(15 * mobileFontScale), -- 116
		singleLine = true, -- 116
		isSecure = function() return true end, -- 116
		getText = function() return apiKey end, -- 117
		setText = function(value) -- 117
			apiKey = value -- 117
			____error = "" -- 117
		end, -- 117
		getPlaceholder = function() return "sk-…" end, -- 118
		isEnabled = canEdit, -- 118
		onReturn = function() return true end -- 119
	}) -- 119
	local function blurInputs() -- 121
		return keyInput.blur() -- 121
	end -- 121
	local function close() -- 122
		if disposed then -- 122
			return -- 123
		end -- 123
		disposed = true -- 124
		blurInputs() -- 125
		restoreCovered() -- 126
		host:removeFromParent(true) -- 127
		if activeSetup == host then -- 127
			activeSetup = nil -- 128
		end -- 128
		local ____opt_4 = options.onClose -- 128
		if ____opt_4 ~= nil then -- 128
			____opt_4() -- 129
		end -- 129
	end -- 122
	local function choose(delta) -- 131
		presetIndex = (presetIndex + delta + #____exports.mobileLLMPresets) % #____exports.mobileLLMPresets -- 132
		____error = "" -- 133
		blurInputs() -- 134
		render() -- 134
	end -- 131
	local function save() -- 136
		if not canEdit() then -- 136
			return -- 137
		end -- 137
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 138
		local key = trim(apiKey) -- 139
		if key == "" then -- 139
			____error = zh and "请粘贴 API Key" or "Paste an API key" -- 140
			render() -- 140
			return -- 140
		end -- 140
		ensureLLMConfigTable() -- 141
		local now = os.time() -- 142
		local name = uniqueConfigName(preset.name) -- 143
		local affected = DB:exec("insert into LLMConfig(\n\t\t\tname, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort,\n\t\t\tcustom_options, active, created_at, updated_at\n\t\t) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", { -- 144
			name, -- 148
			preset.url, -- 148
			preset.model, -- 148
			key, -- 148
			preset.contextWindow, -- 148
			0.1, -- 148
			preset.maxTokens, -- 148
			"", -- 148
			preset.customOptions, -- 149
			1, -- 149
			now, -- 149
			now -- 149
		}) -- 149
		if affected < 0 then -- 149
			____error = zh and "配置保存失败，请重试" or "Could not save the configuration" -- 151
			render() -- 151
			return -- 151
		end -- 151
		local rows = DB:query("select last_insert_rowid()") -- 152
		local ____temp_6 -- 153
		if rows and #rows > 0 then -- 153
			____temp_6 = tonumber(rows[1][1]) -- 153
		else -- 153
			____temp_6 = nil -- 153
		end -- 153
		local id = ____temp_6 -- 153
		if not id then -- 153
			____error = zh and "无法读取新配置" or "Could not read the new configuration" -- 154
			render() -- 154
			return -- 154
		end -- 154
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 155
		options.onSaved(id) -- 156
		close() -- 157
	end -- 136
	render = function() -- 159
		if disposed then -- 159
			return -- 160
		end -- 160
		keyInput.unmount() -- 161
		keyRef = reference() -- 162
		host:removeAllChildren() -- 163
		host.scaleX = App.devicePixelRatio -- 164
		host.scaleY = App.devicePixelRatio -- 164
		local ____App_visualSize_7 = App.visualSize -- 165
		local width = ____App_visualSize_7.width -- 165
		local height = ____App_visualSize_7.height -- 165
		local safe = App.safeArea -- 166
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 167
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 168
		local sheetHeight = shortLandscape and math.min(240, safe.height - 16) or math.min(300, safe.height - 20) -- 169
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 170
		local bottom = safe.y -- 171
		local contentWidth = sheetWidth - 40 -- 172
		local fieldGap = 12 -- 173
		local fieldWidth = shortLandscape and math.floor((contentWidth - fieldGap) / 2) or contentWidth -- 174
		local keyButtonWidth = 92 -- 175
		local keyX = shortLandscape and 20 + fieldWidth + fieldGap or 20 -- 176
		local keyWidth = fieldWidth - keyButtonWidth - fieldGap -- 177
		local providerLabelY = sheetHeight - 66 -- 178
		local providerY = sheetHeight - 126 -- 179
		local keyLabelY = shortLandscape and providerLabelY or sheetHeight - 150 -- 180
		local keyY = shortLandscape and providerY or sheetHeight - 204 -- 181
		local actionGap = 12 -- 182
		local cancelWidth = math.floor((contentWidth - actionGap) * (shortLandscape and 0.34 or 0.38)) -- 183
		local preset = ____exports.mobileLLMPresets[presetIndex + 1] -- 184
		local scene = toNode(React.createElement( -- 185
			"node", -- 185
			{ -- 185
				order = 10000, -- 185
				x = -width / 2, -- 185
				y = -height / 2, -- 185
				width = width, -- 185
				height = height, -- 185
				anchorX = 0, -- 185
				anchorY = 0 -- 185
			}, -- 185
			React.createElement( -- 185
				"node", -- 185
				{ -- 185
					tag = "mobile-llm-setup-backdrop", -- 185
					width = width, -- 185
					height = height, -- 185
					anchorX = 0, -- 185
					anchorY = 0, -- 185
					touchEnabled = true, -- 185
					swallowTouches = true, -- 185
					onTapped = close -- 185
				}, -- 185
				React.createElement(RoundedSurface, { -- 185
					width = width, -- 185
					height = height, -- 185
					radius = 0, -- 185
					fillColor = 2348810240, -- 185
					renderOrder = 0 -- 185
				}) -- 185
			), -- 185
			React.createElement( -- 185
				"node", -- 185
				{ -- 185
					order = 10, -- 185
					x = left, -- 185
					y = bottom, -- 185
					width = sheetWidth, -- 185
					height = sheetHeight, -- 185
					anchorX = 0, -- 185
					anchorY = 0, -- 185
					touchEnabled = true, -- 185
					swallowTouches = true -- 185
				}, -- 185
				React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}), -- 185
				React.createElement("label", { -- 185
					x = 20, -- 185
					y = sheetHeight - 24, -- 185
					anchorX = 0, -- 185
					anchorY = 1, -- 185
					fontName = fontName, -- 185
					fontSize = 22, -- 185
					text = zh and "从模板新增配置" or "Add from template", -- 185
					color3 = 16052712 -- 185
				}), -- 185
				React.createElement( -- 185
					"label", -- 185
					{ -- 185
						x = sheetWidth - 20, -- 185
						y = sheetHeight - 24, -- 185
						anchorX = 1, -- 185
						anchorY = 1, -- 185
						fontName = fontName, -- 185
						fontSize = 12, -- 185
						text = compactText(preset.model, shortLandscape and 42 or 24), -- 185
						color3 = 11055037 -- 185
					} -- 185
				), -- 185
				React.createElement("label", { -- 185
					x = 20, -- 185
					y = providerLabelY, -- 185
					anchorX = 0, -- 185
					anchorY = 1, -- 185
					fontName = fontName, -- 185
					fontSize = 14, -- 185
					text = zh and "配置模板" or "Template", -- 185
					color3 = 11055037 -- 185
				}), -- 185
				React.createElement( -- 185
					MobileButton, -- 194
					{ -- 194
						tag = "mobile-llm-provider-prev", -- 194
						x = 20, -- 194
						y = providerY, -- 194
						width = 48, -- 194
						text = "‹", -- 194
						renderOrder = 10, -- 194
						onTapped = function() return choose(-1) end -- 194
					} -- 194
				), -- 194
				React.createElement( -- 194
					MobileButton, -- 195
					{ -- 195
						tag = "mobile-llm-provider", -- 195
						x = 80, -- 195
						y = providerY, -- 195
						width = fieldWidth - 120, -- 195
						text = preset.name, -- 195
						renderOrder = 10, -- 195
						onTapped = function() return choose(1) end -- 195
					} -- 195
				), -- 195
				React.createElement( -- 195
					MobileButton, -- 196
					{ -- 196
						tag = "mobile-llm-provider-next", -- 196
						x = 20 + fieldWidth - 48, -- 196
						y = providerY, -- 196
						width = 48, -- 196
						text = "›", -- 196
						renderOrder = 10, -- 196
						onTapped = function() return choose(1) end -- 196
					} -- 196
				), -- 196
				React.createElement("label", { -- 196
					x = keyX, -- 196
					y = keyLabelY, -- 196
					anchorX = 0, -- 196
					anchorY = 1, -- 196
					fontName = fontName, -- 196
					fontSize = 14, -- 196
					text = "API Key", -- 196
					color3 = 11055037 -- 196
				}), -- 196
				React.createElement("node", { -- 196
					tag = "mobile-llm-key", -- 196
					ref = keyRef, -- 196
					renderOrder = 10, -- 196
					x = keyX, -- 196
					y = keyY, -- 196
					width = keyWidth, -- 196
					height = 44, -- 196
					anchorX = 0, -- 196
					anchorY = 0, -- 196
					onMount = keyInput.mount -- 196
				}), -- 196
				React.createElement( -- 196
					MobileButton, -- 199
					{ -- 199
						tag = "mobile-llm-paste", -- 199
						x = keyX + keyWidth + fieldGap, -- 199
						y = keyY - 2, -- 199
						width = keyButtonWidth, -- 199
						text = zh and "粘贴" or "Paste", -- 199
						renderOrder = 10, -- 199
						onTapped = function() -- 199
							if not keyInput.pasteFromClipboard(true) then -- 199
								____error = zh and "剪贴板为空" or "Clipboard is empty" -- 200
							else -- 200
								____error = "" -- 201
							end -- 201
							keyInput.refresh() -- 202
						end -- 199
					} -- 199
				), -- 199
				React.createElement("label", { -- 199
					tag = "mobile-llm-error", -- 199
					x = 20, -- 199
					y = 78, -- 199
					anchorX = 0, -- 199
					fontName = fontName, -- 199
					fontSize = 12, -- 199
					text = ____error, -- 199
					textWidth = contentWidth, -- 199
					alignment = "Left", -- 199
					color3 = 16739179 -- 199
				}), -- 199
				React.createElement(MobileButton, { -- 199
					tag = "mobile-llm-cancel", -- 199
					x = 20, -- 199
					y = 20, -- 199
					width = cancelWidth, -- 199
					text = zh and "返回" or "Back", -- 199
					renderOrder = 10, -- 199
					onTapped = close -- 199
				}), -- 199
				React.createElement(MobileButton, { -- 199
					tag = "mobile-llm-save", -- 199
					x = 20 + cancelWidth + actionGap, -- 199
					y = 20, -- 199
					width = contentWidth - cancelWidth - actionGap, -- 199
					text = zh and "新增并使用" or "Add and use", -- 199
					primary = true, -- 199
					renderOrder = 10, -- 199
					onTapped = save -- 199
				}) -- 199
			) -- 199
		)) -- 199
		if scene then -- 199
			host:addChild(scene) -- 209
		end -- 209
	end -- 159
	attachGamepad( -- 211
		host, -- 211
		{ -- 211
			initialTag = "mobile-llm-provider", -- 212
			onBack = function() -- 213
				if keyInput.isFocused() then -- 213
					keyInput.blur() -- 213
				else -- 213
					close() -- 213
				end -- 213
			end -- 213
		} -- 213
	) -- 213
	host:onAppChange(function(setting) -- 215
		if setting == "Locale" then -- 215
			zh = (string.match(App.locale, "^zh")) ~= nil -- 216
		end -- 216
		if setting == "Size" or setting == "Locale" then -- 216
			render() -- 217
		end -- 217
	end) -- 215
	host:onAppEvent(function(event) -- 219
		if event == "BackButton" then -- 219
			close() -- 219
		end -- 219
	end) -- 219
	host:onCleanup(function() -- 220
		disposed = true -- 220
		restoreCovered() -- 220
		if activeSetup == host then -- 220
			activeSetup = nil -- 220
		end -- 220
	end) -- 220
	render() -- 221
	return host -- 222
end -- 90
local function getMobileLLMConfigs() -- 233
	ensureLLMConfigTable() -- 234
	local rows = DB:query("select id, name, url, model, context_window\n\t\tfrom LLMConfig order by id asc") -- 235
	return __TS__ArrayFlatMap( -- 237
		rows or ({}), -- 237
		function(____, row) -- 237
			local id = tonumber(row[1]) -- 238
			if not id then -- 238
				return {} -- 239
			end -- 239
			return {{ -- 240
				id = id, -- 241
				name = tostring(row[2]), -- 242
				url = tostring(row[3]), -- 243
				model = tostring(row[4]), -- 244
				contextWindow = tonumber(row[5]) or 128000 -- 245
			}} -- 245
		end -- 237
	) -- 237
end -- 233
function ____exports.startMobileLLMManager(options) -- 257
	local render -- 257
	local configs = getMobileLLMConfigs() -- 258
	if #configs == 0 then -- 258
		return ____exports.startMobileLLMSetup({coveredNode = options.coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 260
	end -- 260
	if activeSetup ~= nil then -- 260
		activeSetup:removeFromParent(true) -- 266
	end -- 266
	local coveredNode = options.coveredNode -- 267
	if coveredNode then -- 267
		coveredNode.visible = false -- 268
	end -- 268
	local coveredRestored = false -- 269
	local function restoreCovered() -- 270
		if coveredRestored then -- 270
			return -- 271
		end -- 271
		coveredRestored = true -- 272
		if coveredNode and coveredNode.parent then -- 272
			coveredNode.visible = true -- 273
		end -- 273
	end -- 270
	local zh = (string.match(App.locale, "^zh")) ~= nil -- 275
	local host = Node() -- 276
	host.tag = "mobile-llm-manager" -- 277
	host.order = 10000 -- 278
	host.renderGroup = true -- 279
	host.scaleX = App.devicePixelRatio -- 280
	host.scaleY = App.devicePixelRatio -- 281
	host:addTo(Director.systemUI) -- 282
	activeSetup = host -- 283
	local page = -1 -- 284
	local detailId = 0 -- 285
	local detailMode = "view" -- 286
	local detailKey = "" -- 287
	local detailError = "" -- 288
	local selectedId = options.selectedId -- 289
	local disposed = false -- 290
	local detailKeyRef = reference() -- 291
	local function canEdit() -- 292
		return not disposed and host.parent ~= nil and host.visible and HttpServer.wsConnectionCount == 0 -- 292
	end -- 292
	local detailKeyInput = createTextInput({ -- 293
		fontSize = math.floor(15 * mobileFontScale), -- 294
		singleLine = true, -- 294
		isSecure = function() return true end, -- 294
		getText = function() return detailKey end, -- 295
		setText = function(value) -- 295
			detailKey = value -- 295
			detailError = "" -- 295
		end, -- 295
		getPlaceholder = function() return zh and "粘贴新的 API Key" or "Paste a new API key" end, -- 296
		isEnabled = canEdit, -- 296
		onReturn = function() return true end -- 297
	}) -- 297
	local function close(notify) -- 299
		if notify == nil then -- 299
			notify = true -- 299
		end -- 299
		if disposed then -- 299
			return -- 300
		end -- 300
		disposed = true -- 301
		detailKeyInput.blur() -- 302
		restoreCovered() -- 303
		host:removeFromParent(true) -- 304
		if activeSetup == host then -- 304
			activeSetup = nil -- 305
		end -- 305
		if notify then -- 305
			local ____opt_12 = options.onClose -- 305
			if ____opt_12 ~= nil then -- 305
				____opt_12() -- 306
			end -- 306
		end -- 306
	end -- 299
	local function select(id) -- 308
		DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {id}) -- 309
		options.onSelected(id) -- 310
		close() -- 311
	end -- 308
	local function openDetail(id) -- 313
		detailId = id -- 314
		detailMode = "view" -- 315
		detailKey = "" -- 316
		detailError = "" -- 317
		render() -- 318
	end -- 313
	local function saveDetailKey() -- 320
		if not canEdit() or detailId <= 0 then -- 320
			return -- 321
		end -- 321
		local key = trim(detailKey) -- 322
		if key == "" then -- 322
			detailError = zh and "请粘贴新的 API Key" or "Paste a new API key" -- 323
			render() -- 323
			return -- 323
		end -- 323
		local affected = DB:exec( -- 324
			"update LLMConfig set api_key = ?, updated_at = ? where id = ?", -- 324
			{ -- 324
				key, -- 324
				os.time(), -- 324
				detailId -- 324
			} -- 324
		) -- 324
		if affected <= 0 then -- 324
			detailError = zh and "API Key 保存失败" or "Could not save the API key" -- 325
			render() -- 325
			return -- 325
		end -- 325
		detailKeyInput.blur() -- 326
		detailKey = "" -- 327
		detailError = zh and "API Key 已更新" or "API key updated" -- 328
		detailMode = "view" -- 329
		render() -- 330
	end -- 320
	local function deleteDetail() -- 332
		if not canEdit() or detailId <= 0 then -- 332
			return -- 333
		end -- 333
		local deletingId = detailId -- 334
		local affected = DB:exec("delete from LLMConfig where id = ?", {deletingId}) -- 335
		if affected <= 0 then -- 335
			detailError = zh and "删除失败，请重试" or "Could not delete the configuration" -- 336
			render() -- 336
			return -- 336
		end -- 336
		configs = getMobileLLMConfigs() -- 337
		if selectedId == deletingId then -- 337
			local ____opt_14 = configs[1] -- 337
			selectedId = ____opt_14 and ____opt_14.id or 0 -- 339
			if selectedId > 0 then -- 339
				DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileRemixLLMConfigId', ?, NULL, NULL)", {selectedId}) -- 340
			else -- 340
				DB:exec("delete from Config where name = 'mobileRemixLLMConfigId'") -- 341
			end -- 341
			options.onSelected(selectedId) -- 342
		end -- 342
		detailId = 0 -- 344
		detailMode = "view" -- 345
		detailKey = "" -- 346
		detailError = "" -- 347
		page = -1 -- 348
		if #configs > 0 then -- 348
			render() -- 349
		else -- 349
			close(false) -- 351
			____exports.startMobileLLMSetup({coveredNode = coveredNode, onSaved = options.onSelected, onClose = options.onClose}) -- 352
		end -- 352
	end -- 332
	local function add() -- 355
		close(false) -- 356
		local saved = false -- 357
		____exports.startMobileLLMSetup({ -- 358
			coveredNode = coveredNode, -- 359
			onSaved = function(id) -- 360
				saved = true -- 360
				options.onSelected(id) -- 360
			end, -- 360
			onClose = function() -- 361
				if saved then -- 361
					local ____opt_16 = options.onClose -- 361
					if ____opt_16 ~= nil then -- 361
						____opt_16() -- 362
					end -- 362
				else -- 362
					____exports.startMobileLLMManager(options) -- 363
				end -- 363
			end -- 361
		}) -- 361
	end -- 355
	render = function() -- 367
		if disposed then -- 367
			return -- 368
		end -- 368
		detailKeyInput.unmount() -- 369
		detailKeyRef = reference() -- 370
		host:removeAllChildren() -- 371
		host.scaleX = App.devicePixelRatio -- 372
		host.scaleY = App.devicePixelRatio -- 373
		local ____App_visualSize_18 = App.visualSize -- 374
		local width = ____App_visualSize_18.width -- 374
		local height = ____App_visualSize_18.height -- 374
		local safe = App.safeArea -- 375
		local shortLandscape = safe.width >= 760 and safe.height < 500 -- 376
		local rowsPerPage = shortLandscape and 3 or 5 -- 377
		local desiredHeight = detailId > 0 and 410 or math.max( -- 378
			260, -- 378
			160 + math.min(#configs, rowsPerPage) * 68 -- 378
		) -- 378
		local sheetWidth = shortLandscape and math.min(720, safe.width - 24) or safe.width -- 379
		local sheetHeight = math.min(desiredHeight, safe.height - (shortLandscape and 16 or 20)) -- 380
		local left = safe.x + (safe.width - sheetWidth) / 2 -- 381
		local bottom = safe.y -- 382
		local contentWidth = sheetWidth - 40 -- 383
		local pageCount = math.max( -- 384
			1, -- 384
			math.ceil(#configs / rowsPerPage) -- 384
		) -- 384
		if page < 0 then -- 384
			local selectedIndex = __TS__ArrayFindIndex( -- 386
				configs, -- 386
				function(____, item) return item.id == selectedId end -- 386
			) -- 386
			page = selectedIndex < 0 and 0 or math.floor(selectedIndex / rowsPerPage) -- 387
		end -- 387
		page = math.max( -- 389
			0, -- 389
			math.min(pageCount - 1, page) -- 389
		) -- 389
		local pageItems = __TS__ArraySlice(configs, page * rowsPerPage, (page + 1) * rowsPerPage) -- 390
		local detail = __TS__ArrayFind( -- 391
			configs, -- 391
			function(____, item) return item.id == detailId end -- 391
		) -- 391
		local switchPending = options.taskRunning and (options.runningId or selectedId) ~= selectedId -- 392
		local ____toNode_39 = toNode -- 393
		local ____React_createElement_38 = React.createElement -- 393
		local ____temp_36 = { -- 393
			order = 10000, -- 393
			x = -width / 2, -- 393
			y = -height / 2, -- 393
			width = width, -- 393
			height = height, -- 393
			anchorX = 0, -- 393
			anchorY = 0 -- 393
		} -- 393
		local ____React_createElement_result_37 = React.createElement( -- 393
			"node", -- 393
			{ -- 393
				tag = "mobile-llm-manager-backdrop", -- 393
				width = width, -- 393
				height = height, -- 393
				anchorX = 0, -- 393
				anchorY = 0, -- 393
				touchEnabled = true, -- 393
				swallowTouches = true, -- 393
				onTapped = function() return close() end -- 393
			}, -- 393
			React.createElement(RoundedSurface, { -- 393
				width = width, -- 393
				height = height, -- 393
				radius = 0, -- 393
				fillColor = 2348810240, -- 393
				renderOrder = 0 -- 393
			}) -- 393
		) -- 393
		local ____React_createElement_35 = React.createElement -- 393
		local ____temp_33 = { -- 393
			order = 10, -- 393
			x = left, -- 393
			y = bottom, -- 393
			width = sheetWidth, -- 393
			height = sheetHeight, -- 393
			anchorX = 0, -- 393
			anchorY = 0, -- 393
			touchEnabled = true, -- 393
			swallowTouches = true -- 393
		} -- 393
		local ____React_createElement_result_34 = React.createElement(MobilePanelSurface, {width = sheetWidth, height = sheetHeight, renderOrder = 10}) -- 393
		local ____detail_32 -- 399
		if detail then -- 399
			local ____temp_24 -- 399
			if detailMode == "key" then -- 399
				____temp_24 = React.createElement( -- 399
					"node", -- 399
					{tag = "mobile-llm-detail-key"}, -- 399
					React.createElement("label", { -- 399
						x = 20, -- 399
						y = sheetHeight - 24, -- 399
						anchorX = 0, -- 399
						anchorY = 1, -- 399
						fontName = fontName, -- 399
						fontSize = 22, -- 399
						text = zh and "修改 API Key" or "Update API key", -- 399
						color3 = 16052712 -- 399
					}), -- 399
					React.createElement( -- 399
						"label", -- 399
						{ -- 399
							x = 20, -- 399
							y = sheetHeight - 66, -- 399
							anchorX = 0, -- 399
							anchorY = 1, -- 399
							fontName = fontName, -- 399
							fontSize = 13, -- 399
							text = compactText(detail.name, shortLandscape and 44 or 28), -- 399
							color3 = 11055037 -- 399
						} -- 399
					), -- 399
					React.createElement("label", { -- 399
						x = 20, -- 399
						y = sheetHeight - 104, -- 399
						anchorX = 0, -- 399
						anchorY = 1, -- 399
						fontName = fontName, -- 399
						fontSize = 13, -- 399
						text = zh and "原 Key 不会显示，保存后立即替换" or "The current key stays hidden and will be replaced", -- 399
						color3 = 11055037 -- 399
					}), -- 399
					React.createElement("node", { -- 399
						tag = "mobile-llm-detail-key-input", -- 399
						ref = detailKeyRef, -- 399
						renderOrder = 10, -- 399
						x = 20, -- 399
						y = sheetHeight - 166, -- 399
						width = contentWidth - 104, -- 399
						height = 44, -- 399
						anchorX = 0, -- 399
						anchorY = 0, -- 399
						onMount = detailKeyInput.mount -- 399
					}), -- 399
					React.createElement( -- 399
						MobileButton, -- 404
						{ -- 404
							tag = "mobile-llm-detail-key-paste", -- 404
							x = contentWidth - 72, -- 404
							y = sheetHeight - 168, -- 404
							width = 92, -- 404
							text = zh and "粘贴" or "Paste", -- 404
							renderOrder = 10, -- 404
							onTapped = function() -- 404
								if not detailKeyInput.pasteFromClipboard(true) then -- 404
									detailError = zh and "剪贴板为空" or "Clipboard is empty" -- 405
								else -- 405
									detailError = "" -- 406
								end -- 406
								detailKeyInput.refresh() -- 407
							end -- 404
						} -- 404
					), -- 404
					React.createElement("label", { -- 404
						x = 20, -- 404
						y = 82, -- 404
						anchorX = 0, -- 404
						fontName = fontName, -- 404
						fontSize = 12, -- 404
						text = detailError, -- 404
						textWidth = contentWidth, -- 404
						alignment = "Left", -- 404
						color3 = 16739179 -- 404
					}), -- 404
					React.createElement( -- 404
						MobileButton, -- 410
						{ -- 410
							tag = "mobile-llm-detail-key-cancel", -- 410
							x = 20, -- 410
							y = 20, -- 410
							width = math.floor((contentWidth - 12) * 0.36), -- 410
							text = zh and "取消" or "Cancel", -- 410
							renderOrder = 10, -- 410
							onTapped = function() -- 410
								detailKeyInput.blur() -- 410
								detailMode = "view" -- 410
								detailKey = "" -- 410
								detailError = "" -- 410
								render() -- 410
							end -- 410
						} -- 410
					), -- 410
					React.createElement( -- 410
						MobileButton, -- 411
						{ -- 411
							tag = "mobile-llm-detail-key-save", -- 411
							x = 32 + math.floor((contentWidth - 12) * 0.36), -- 411
							y = 20, -- 411
							width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 411
							text = zh and "保存新 Key" or "Save new key", -- 411
							primary = true, -- 411
							renderOrder = 10, -- 411
							onTapped = saveDetailKey -- 411
						} -- 411
					) -- 411
				) -- 411
			else -- 411
				local ____temp_23 -- 412
				if detailMode == "delete" then -- 412
					____temp_23 = React.createElement( -- 412
						"node", -- 412
						{tag = "mobile-llm-detail-delete"}, -- 412
						React.createElement("label", { -- 412
							x = 20, -- 412
							y = sheetHeight - 24, -- 412
							anchorX = 0, -- 412
							anchorY = 1, -- 412
							fontName = fontName, -- 412
							fontSize = 22, -- 412
							text = zh and "删除这个配置？" or "Delete this configuration?", -- 412
							color3 = 16052712 -- 412
						}), -- 412
						React.createElement( -- 412
							"label", -- 412
							{ -- 412
								x = 20, -- 412
								y = sheetHeight - 78, -- 412
								anchorX = 0, -- 412
								anchorY = 1, -- 412
								fontName = fontName, -- 412
								fontSize = 16, -- 412
								text = compactText(detail.name, shortLandscape and 52 or 32), -- 412
								color3 = 4294935941 -- 412
							} -- 412
						), -- 412
						React.createElement("label", { -- 412
							x = 20, -- 412
							y = sheetHeight - 120, -- 412
							anchorX = 0, -- 412
							anchorY = 1, -- 412
							fontName = fontName, -- 412
							fontSize = 13, -- 412
							text = zh and "删除后无法恢复；若它是当前配置，将自动切换到下一项。" or "This cannot be undone. The next configuration will become active.", -- 412
							textWidth = contentWidth, -- 412
							alignment = "Left", -- 412
							color3 = 11055037 -- 412
						}), -- 412
						React.createElement("label", { -- 412
							x = 20, -- 412
							y = 82, -- 412
							anchorX = 0, -- 412
							fontName = fontName, -- 412
							fontSize = 12, -- 412
							text = detailError, -- 412
							textWidth = contentWidth, -- 412
							alignment = "Left", -- 412
							color3 = 16739179 -- 412
						}), -- 412
						React.createElement( -- 412
							MobileButton, -- 417
							{ -- 417
								tag = "mobile-llm-detail-delete-cancel", -- 417
								x = 20, -- 417
								y = 20, -- 417
								width = math.floor((contentWidth - 12) * 0.42), -- 417
								text = zh and "保留配置" or "Keep it", -- 417
								renderOrder = 10, -- 417
								onTapped = function() -- 417
									detailMode = "view" -- 417
									detailError = "" -- 417
									render() -- 417
								end -- 417
							} -- 417
						), -- 417
						React.createElement( -- 417
							MobileButton, -- 418
							{ -- 418
								tag = "mobile-llm-detail-delete-confirm", -- 418
								x = 32 + math.floor((contentWidth - 12) * 0.42), -- 418
								y = 20, -- 418
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.42), -- 418
								text = zh and "确认删除" or "Delete", -- 418
								danger = true, -- 418
								renderOrder = 10, -- 418
								onTapped = deleteDetail -- 418
							} -- 418
						) -- 418
					) -- 418
				else -- 418
					local ____React_createElement_22 = React.createElement -- 418
					local ____temp_20 = {tag = "mobile-llm-detail"} -- 418
					local ____React_createElement_result_21 = React.createElement( -- 418
						"label", -- 418
						{ -- 418
							x = 20, -- 418
							y = sheetHeight - 24, -- 418
							anchorX = 0, -- 418
							anchorY = 1, -- 418
							fontName = fontName, -- 418
							fontSize = 22, -- 418
							text = compactText(detail.name, 28), -- 418
							color3 = 16052712 -- 418
						} -- 418
					) -- 418
					local ____temp_19 -- 421
					if detailError ~= "" then -- 421
						____temp_19 = React.createElement("label", { -- 421
							x = sheetWidth - 20, -- 421
							y = sheetHeight - 25, -- 421
							anchorX = 1, -- 421
							anchorY = 1, -- 421
							fontName = fontName, -- 421
							fontSize = 12, -- 421
							text = detailError, -- 421
							color3 = 4286505640 -- 421
						}) -- 421
					else -- 421
						____temp_19 = nil -- 421
					end -- 421
					____temp_23 = ____React_createElement_22( -- 421
						"node", -- 421
						____temp_20, -- 421
						____React_createElement_result_21, -- 421
						____temp_19, -- 421
						React.createElement("label", { -- 421
							x = 20, -- 421
							y = sheetHeight - 68, -- 421
							anchorX = 0, -- 421
							anchorY = 1, -- 421
							fontName = fontName, -- 421
							fontSize = 13, -- 421
							text = zh and "模型" or "Model", -- 421
							color3 = 11055037 -- 421
						}), -- 421
						React.createElement( -- 421
							"label", -- 421
							{ -- 421
								x = 20, -- 421
								y = sheetHeight - 94, -- 421
								anchorX = 0, -- 421
								anchorY = 1, -- 421
								fontName = fontName, -- 421
								fontSize = 15, -- 421
								text = compactText(detail.model, shortLandscape and 56 or 38), -- 421
								color3 = 16052712 -- 421
							} -- 421
						), -- 421
						React.createElement("label", { -- 421
							x = 20, -- 421
							y = sheetHeight - 132, -- 421
							anchorX = 0, -- 421
							anchorY = 1, -- 421
							fontName = fontName, -- 421
							fontSize = 13, -- 421
							text = "API URL", -- 421
							color3 = 11055037 -- 421
						}), -- 421
						React.createElement( -- 421
							"label", -- 421
							{ -- 421
								x = 20, -- 421
								y = sheetHeight - 158, -- 421
								anchorX = 0, -- 421
								anchorY = 1, -- 421
								fontName = fontName, -- 421
								fontSize = 13, -- 421
								text = compactText(detail.url, shortLandscape and 72 or 42), -- 421
								color3 = 16052712 -- 421
							} -- 421
						), -- 421
						React.createElement( -- 421
							"label", -- 421
							{ -- 421
								x = 20, -- 421
								y = sheetHeight - 200, -- 421
								anchorX = 0, -- 421
								anchorY = 1, -- 421
								fontName = fontName, -- 421
								fontSize = 13, -- 421
								text = ((zh and "上下文" or "Context") .. "  ") .. tostring(detail.contextWindow), -- 421
								color3 = 11055037 -- 421
							} -- 421
						), -- 421
						React.createElement( -- 421
							MobileButton, -- 428
							{ -- 428
								tag = "mobile-llm-detail-key-edit", -- 428
								x = 20, -- 428
								y = 76, -- 428
								width = math.floor((contentWidth - 12) * 0.62), -- 428
								text = zh and "修改 API Key" or "Update API key", -- 428
								renderOrder = 10, -- 428
								onTapped = function() -- 428
									detailMode = "key" -- 428
									detailKey = "" -- 428
									detailError = "" -- 428
									render() -- 428
								end -- 428
							} -- 428
						), -- 428
						React.createElement( -- 428
							MobileButton, -- 429
							{ -- 429
								tag = "mobile-llm-detail-delete", -- 429
								x = 32 + math.floor((contentWidth - 12) * 0.62), -- 429
								y = 76, -- 429
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.62), -- 429
								text = zh and "删除" or "Delete", -- 429
								danger = true, -- 429
								renderOrder = 10, -- 429
								onTapped = function() -- 429
									detailMode = "delete" -- 429
									detailError = "" -- 429
									render() -- 429
								end -- 429
							} -- 429
						), -- 429
						React.createElement( -- 429
							MobileButton, -- 430
							{ -- 430
								tag = "mobile-llm-detail-back", -- 430
								x = 20, -- 430
								y = 20, -- 430
								width = math.floor((contentWidth - 12) * 0.36), -- 430
								text = zh and "返回列表" or "Back", -- 430
								renderOrder = 10, -- 430
								onTapped = function() -- 430
									detailId = 0 -- 430
									render() -- 430
								end -- 430
							} -- 430
						), -- 430
						React.createElement( -- 430
							MobileButton, -- 431
							{ -- 431
								tag = "mobile-llm-detail-select", -- 431
								x = 32 + math.floor((contentWidth - 12) * 0.36), -- 431
								y = 20, -- 431
								width = contentWidth - 12 - math.floor((contentWidth - 12) * 0.36), -- 431
								text = detail.id == selectedId and (switchPending and (zh and "下一轮使用" or "Use next") or (options.taskRunning and (zh and "本轮使用" or "In this run") or (zh and "当前使用" or "In use"))) or (zh and "切换到此配置" or "Use this config"), -- 431
								primary = detail.id ~= selectedId, -- 431
								renderOrder = 10, -- 431
								onTapped = function() return select(detail.id) end -- 431
							} -- 431
						) -- 431
					) -- 431
				end -- 431
				____temp_24 = ____temp_23 -- 412
			end -- 412
			____detail_32 = ____temp_24 -- 399
		else -- 399
			local ____React_createElement_31 = React.createElement -- 399
			local ____array_30 = __TS__SparseArrayNew( -- 399
				"node", -- 399
				{tag = "mobile-llm-list"}, -- 399
				React.createElement("label", { -- 399
					x = 20, -- 399
					y = sheetHeight - 24, -- 399
					anchorX = 0, -- 399
					anchorY = 1, -- 399
					fontName = fontName, -- 399
					fontSize = 22, -- 399
					text = zh and "模型配置" or "Model configurations", -- 399
					color3 = 16052712 -- 399
				}), -- 399
				React.createElement("label", { -- 399
					x = 20, -- 399
					y = sheetHeight - 58, -- 399
					anchorX = 0, -- 399
					anchorY = 1, -- 399
					fontName = fontName, -- 399
					fontSize = 13, -- 399
					text = options.taskRunning and (zh and "切换将在下一轮生效" or "Changes apply to the next run") or (zh and "选择当前 Remix 使用的配置" or "Choose the configuration for Remix"), -- 399
					color3 = 11055037 -- 399
				}) -- 399
			) -- 399
			local ____temp_25 -- 438
			if pageCount > 1 then -- 438
				____temp_25 = React.createElement( -- 438
					"label", -- 438
					{ -- 438
						x = sheetWidth - 20, -- 438
						y = sheetHeight - 58, -- 438
						anchorX = 1, -- 438
						anchorY = 1, -- 438
						fontName = fontName, -- 438
						fontSize = 12, -- 438
						text = (tostring(page + 1) .. " / ") .. tostring(pageCount), -- 438
						color3 = 11055037 -- 438
					} -- 438
				) -- 438
			else -- 438
				____temp_25 = nil -- 438
			end -- 438
			__TS__SparseArrayPush( -- 438
				____array_30, -- 438
				____temp_25, -- 438
				__TS__ArrayMap( -- 439
					pageItems, -- 439
					function(____, item, index) -- 439
						local y = sheetHeight - 126 - index * 68 -- 440
						local selected = item.id == selectedId -- 441
						local ____React_createElement_28 = React.createElement -- 441
						local ____array_27 = __TS__SparseArrayNew( -- 441
							"node", -- 441
							{ -- 441
								key = tostring(item.id), -- 441
								tag = "mobile-llm-config-" .. tostring(item.id), -- 441
								x = 20, -- 441
								y = y, -- 441
								width = contentWidth, -- 441
								height = 54, -- 441
								anchorX = 0, -- 441
								anchorY = 0, -- 441
								touchEnabled = true, -- 441
								swallowTouches = true, -- 441
								onTapped = function() return select(item.id) end -- 441
							}, -- 441
							React.createElement(RoundedSurface, { -- 441
								width = contentWidth, -- 441
								height = 54, -- 441
								radius = 14, -- 441
								topColor = selected and 4282004512 or 4280953902, -- 441
								bottomColor = selected and 4280360210 or 4279966750, -- 441
								borderWidth = 1, -- 441
								borderColor = selected and 4294954035 or 4281940797 -- 441
							}), -- 441
							React.createElement( -- 441
								"draw-node", -- 441
								{x = 20, y = 27}, -- 441
								React.createElement("dot-shape", {radius = 8, color = selected and 4294954035 or 4285495432}), -- 441
								React.createElement("dot-shape", {radius = selected and 3 or 5, color = selected and 4279702282 or 4279966750}) -- 441
							), -- 441
							React.createElement( -- 441
								"label", -- 441
								{ -- 441
									x = 38, -- 441
									y = 34, -- 441
									anchorX = 0, -- 441
									fontName = fontName, -- 441
									fontSize = 15, -- 441
									text = compactText(item.name, shortLandscape and 34 or 22), -- 441
									color3 = 16052712 -- 441
								} -- 441
							), -- 441
							React.createElement( -- 441
								"label", -- 441
								{ -- 441
									x = 38, -- 441
									y = 15, -- 441
									anchorX = 0, -- 441
									fontName = fontName, -- 441
									fontSize = 11, -- 441
									text = compactText(item.model, shortLandscape and 52 or 30), -- 441
									color3 = 11055037 -- 441
								} -- 441
							) -- 441
						) -- 441
						local ____selected_26 -- 447
						if selected then -- 447
							____selected_26 = React.createElement("label", { -- 447
								x = contentWidth - 54, -- 447
								y = 27, -- 447
								anchorX = 1, -- 447
								fontName = fontName, -- 447
								fontSize = 11, -- 447
								text = switchPending and (zh and "下一轮" or "Next") or (options.taskRunning and (zh and "本轮" or "Running") or (zh and "当前" or "Current")), -- 447
								color3 = 16763955 -- 447
							}) -- 447
						else -- 447
							____selected_26 = nil -- 447
						end -- 447
						__TS__SparseArrayPush( -- 447
							____array_27, -- 447
							____selected_26, -- 447
							React.createElement( -- 447
								"node", -- 447
								{ -- 447
									tag = "mobile-llm-detail-" .. tostring(item.id), -- 447
									x = contentWidth - 44, -- 447
									y = 0, -- 447
									width = 44, -- 447
									height = 54, -- 447
									anchorX = 0, -- 447
									anchorY = 0, -- 447
									touchEnabled = true, -- 447
									swallowTouches = true, -- 447
									onTapped = function() return openDetail(item.id) end -- 447
								}, -- 447
								React.createElement("label", { -- 447
									x = 26, -- 447
									y = 27, -- 447
									fontName = fontName, -- 447
									fontSize = 18, -- 447
									text = "›", -- 447
									color3 = 11055037 -- 447
								}) -- 447
							) -- 447
						) -- 447
						return ____React_createElement_28(__TS__SparseArraySpread(____array_27)) -- 442
					end -- 439
				) -- 439
			) -- 439
			local ____temp_29 -- 453
			if pageCount > 1 then -- 453
				____temp_29 = React.createElement( -- 453
					"node", -- 453
					nil, -- 453
					React.createElement( -- 453
						MobileButton, -- 454
						{ -- 454
							tag = "mobile-llm-page-prev", -- 454
							x = 20, -- 454
							y = 20, -- 454
							width = 54, -- 454
							text = "‹", -- 454
							renderOrder = 10, -- 454
							onTapped = function() -- 454
								page = (page - 1 + pageCount) % pageCount -- 454
								render() -- 454
							end -- 454
						} -- 454
					), -- 454
					React.createElement( -- 454
						MobileButton, -- 455
						{ -- 455
							tag = "mobile-llm-page-next", -- 455
							x = 86, -- 455
							y = 20, -- 455
							width = 54, -- 455
							text = "›", -- 455
							renderOrder = 10, -- 455
							onTapped = function() -- 455
								page = (page + 1) % pageCount -- 455
								render() -- 455
							end -- 455
						} -- 455
					) -- 455
				) -- 455
			else -- 455
				____temp_29 = React.createElement( -- 455
					MobileButton, -- 456
					{ -- 456
						tag = "mobile-llm-close", -- 456
						x = 20, -- 456
						y = 20, -- 456
						width = math.floor(contentWidth * 0.28), -- 456
						text = zh and "关闭" or "Close", -- 456
						renderOrder = 10, -- 456
						onTapped = function() return close() end -- 456
					} -- 456
				) -- 456
			end -- 456
			__TS__SparseArrayPush( -- 456
				____array_30, -- 456
				____temp_29, -- 456
				React.createElement( -- 456
					MobileButton, -- 457
					{ -- 457
						tag = "mobile-llm-add", -- 457
						x = pageCount > 1 and 152 or 32 + math.floor(contentWidth * 0.28), -- 457
						y = 20, -- 457
						width = pageCount > 1 and contentWidth - 132 or contentWidth - 12 - math.floor(contentWidth * 0.28), -- 457
						text = zh and "＋ 从模板新增" or "+ Add from template", -- 457
						primary = true, -- 457
						renderOrder = 10, -- 457
						onTapped = add -- 457
					} -- 457
				) -- 457
			) -- 457
			____detail_32 = ____React_createElement_31(__TS__SparseArraySpread(____array_30)) -- 457
		end -- 457
		local scene = ____toNode_39(____React_createElement_38( -- 393
			"node", -- 393
			____temp_36, -- 393
			____React_createElement_result_37, -- 393
			____React_createElement_35("node", ____temp_33, ____React_createElement_result_34, ____detail_32) -- 393
		)) -- 393
		if scene then -- 393
			host:addChild(scene) -- 462
		end -- 462
	end -- 367
	local ____attachGamepad_42 = attachGamepad -- 464
	local ____opt_40 = __TS__ArrayFind( -- 464
		configs, -- 465
		function(____, item) return item.id == selectedId end -- 465
	) -- 465
	____attachGamepad_42( -- 464
		host, -- 464
		{ -- 464
			initialTag = "mobile-llm-config-" .. tostring(____opt_40 and ____opt_40.id or selectedId), -- 465
			onBack = function() -- 466
				if detailKeyInput.isFocused() then -- 466
					detailKeyInput.blur() -- 467
				elseif detailMode ~= "view" then -- 467
					detailMode = "view" -- 468
					detailKey = "" -- 468
					detailError = "" -- 468
					render() -- 468
				elseif detailId > 0 then -- 468
					detailId = 0 -- 469
					render() -- 469
				else -- 469
					close() -- 470
				end -- 470
			end -- 466
		} -- 466
	) -- 466
	host:onAppChange(function(setting) -- 473
		if setting == "Locale" then -- 473
			zh = (string.match(App.locale, "^zh")) ~= nil -- 474
		end -- 474
		if setting == "Size" or setting == "Locale" then -- 474
			render() -- 475
		end -- 475
	end) -- 473
	host:onAppEvent(function(event) -- 477
		if event == "BackButton" then -- 477
			if detailId > 0 then -- 477
				detailId = 0 -- 477
				render() -- 477
			else -- 477
				close() -- 477
			end -- 477
		end -- 477
	end) -- 477
	host:onCleanup(function() -- 478
		disposed = true -- 478
		restoreCovered() -- 478
		if activeSetup == host then -- 478
			activeSetup = nil -- 478
		end -- 478
	end) -- 478
	render() -- 479
	return host -- 480
end -- 257
return ____exports -- 257