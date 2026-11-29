-- [ts]: ProviderProfiles.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local ____exports = {} -- 1
local DEEPSEEK_ORIGIN = "https://api.deepseek.com" -- 5
local DEEPSEEK_COMPLETIONS = DEEPSEEK_ORIGIN .. "/v1/chat/completions" -- 6
local DEEPSEEK_CHAT_URLS = {DEEPSEEK_ORIGIN .. "/chat/completions", DEEPSEEK_COMPLETIONS} -- 7
local DEEPSEEK_FLASH = "deepseek-flash" -- 8
local ATOMROUTER_COMPLETIONS = "https://atomrouter.osgame.org/v1/chat/completions" -- 9
local GLM_CODING_COMPLETIONS = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions" -- 10
local GLM_FLASH = "glm-5.3-flash" -- 11
____exports.DEEPSEEK_WEB_TOOLS_URL = DEEPSEEK_ORIGIN .. "/v1/tools" -- 13
____exports.FAST_GLM_TOOL_DECISION_OPTIONS = {reasoning_effort = "minimal"} -- 15
function ____exports.useFastGlmToolDecision(model, options) -- 18
	local name = string.lower(model) -- 19
	return (__TS__StringIncludes(name, "glm-5.2") or __TS__StringIncludes(name, "glm-5.3")) and (type(options.reasoning_effort) ~= "string" or __TS__StringTrim(options.reasoning_effort) == "") -- 20
end -- 18
function ____exports.resolveOfficialDeepSeekKey(config) -- 24
	if config.studioGateway then -- 24
		return nil -- 25
	end -- 25
	local url = __TS__StringTrim(config.url) -- 26
	while __TS__StringEndsWith(url, "/") do -- 26
		url = string.sub(url, 1, -2) -- 27
	end -- 27
	if not __TS__ArrayIncludes(DEEPSEEK_CHAT_URLS, url) then -- 27
		return nil -- 28
	end -- 28
	local key = __TS__StringTrim(config.apiKey) -- 29
	local ____temp_0 -- 30
	if key == "" then -- 30
		____temp_0 = nil -- 30
	else -- 30
		____temp_0 = key -- 30
	end -- 30
	return ____temp_0 -- 30
end -- 24
local STUDIO_VISION_MODELS = {deepseek = DEEPSEEK_FLASH, ["glm-coding-cn"] = GLM_FLASH} -- 37
function ____exports.isStudioVisionModel(provider, model) -- 42
	return (provider == "deepseek" or provider == "glm-coding-cn") and model == STUDIO_VISION_MODELS[provider] -- 43
end -- 42
____exports.FIXED_VISION_ROUTES = {{chatUrls = DEEPSEEK_CHAT_URLS, url = DEEPSEEK_COMPLETIONS, provider = "deepseek", model = DEEPSEEK_FLASH}, { -- 55
	chatUrls = {ATOMROUTER_COMPLETIONS}, -- 57
	url = ATOMROUTER_COMPLETIONS, -- 57
	provider = "deepseek", -- 57
	model = DEEPSEEK_FLASH, -- 57
	chatModel = DEEPSEEK_FLASH -- 57
}, {chatUrls = {GLM_CODING_COMPLETIONS}, url = GLM_CODING_COMPLETIONS, provider = "glm-coding-cn", model = GLM_FLASH}} -- 57
--- Increment when a fixed vision route or its request profile changes.
____exports.VISION_PROFILE_VERSION = 9 -- 62
____exports.VISION_UNAVAILABLE_MESSAGE = "没有可用的视觉配置。请在 Agent 设置中填写当前配置的视觉模型，或保存受支持的官方 DeepSeek / AtomRouter deepseek-flash / GLM Coding Plan 配置。" -- 63
____exports.VISION_REQUEST_PROFILES = {deepseek = {options = {max_tokens = 4096, thinking = {type = "disabled"}}, headers = {}}, ["glm-coding-cn"] = {options = { -- 65
	max_tokens = 8192, -- 71
	thinking = {type = "enabled"}, -- 71
	reasoning_effort = "low", -- 71
	temperature = 0.1, -- 71
	top_p = 0.6 -- 71
}, headers = {"X-Title: 4.5V MCP Local", "Accept-Language: en-US,en"}}, custom = {options = {max_tokens = 4096}, headers = {}}} -- 71
local function auxiliary(body) -- 90
	return ("{\"auxiliaryOptions\":" .. body) .. "}" -- 90
end -- 90
local disabledThinking = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 91
local disabledEffort = auxiliary("{\"reasoning_effort\":\"none\"}") -- 92
local qwenAuxiliary = auxiliary("{\"reasoning_effort\":null,\"enable_thinking\":false}") -- 93
local minimaxAuxiliary = auxiliary("{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"adaptive\"}}") -- 94
local zaiOptions = "{\"thinking\":{\"type\":\"enabled\"},\"auxiliaryOptions\":{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"enabled\"}}}" -- 95
____exports.LLM_PROVIDER_PRESETS = { -- 97
	{ -- 98
		id = "deepseek", -- 98
		name = "DeepSeek", -- 98
		url = DEEPSEEK_COMPLETIONS, -- 98
		model = DEEPSEEK_FLASH, -- 98
		contextWindow = 1000000, -- 98
		customOptions = disabledThinking -- 98
	}, -- 98
	{ -- 99
		id = "atomrouter", -- 99
		name = "AtomRouter", -- 99
		url = ATOMROUTER_COMPLETIONS, -- 99
		model = DEEPSEEK_FLASH, -- 99
		contextWindow = 1000000, -- 99
		customOptions = disabledThinking -- 99
	}, -- 99
	{ -- 101
		id = "moonshot", -- 101
		name = "Moonshot", -- 101
		url = "https://api.moonshot.cn/v1/chat/completions", -- 101
		model = "kimi-k3.1-pro", -- 101
		contextWindow = 1000000, -- 101
		customOptions = auxiliary("{\"reasoning_effort\":\"low\"}") -- 101
	}, -- 101
	{ -- 102
		id = "qwen", -- 102
		name = "Qwen", -- 102
		url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", -- 102
		model = "qwen3.8-max", -- 102
		contextWindow = 1000000, -- 102
		customOptions = qwenAuxiliary -- 102
	}, -- 102
	{ -- 103
		id = "openrouter", -- 103
		name = "OpenRouter", -- 103
		url = "https://openrouter.ai/api/v1/chat/completions", -- 103
		model = "~anthropic/claude-sonnet-latest", -- 103
		contextWindow = 128000, -- 103
		customOptions = auxiliary("{\"reasoning_effort\":null,\"reasoning\":{\"effort\":\"none\"}}") -- 103
	}, -- 103
	{ -- 104
		id = "openai", -- 104
		name = "OpenAI", -- 104
		url = "https://api.openai.com/v1/chat/completions", -- 104
		model = "gpt-5.6", -- 104
		contextWindow = 128000, -- 104
		customOptions = disabledEffort -- 104
	}, -- 104
	{ -- 105
		id = "aihubmix", -- 105
		name = "AiHubMix", -- 105
		url = "https://aihubmix.com/v1/chat/completions", -- 105
		model = "gpt-5.6-luna", -- 105
		contextWindow = 128000, -- 105
		customOptions = disabledEffort -- 105
	}, -- 105
	{ -- 106
		id = "siliconflow", -- 106
		name = "SiliconFlow", -- 106
		url = "https://api.siliconflow.cn/v1/chat/completions", -- 106
		model = "deepseek-ai/DeepSeek-V4.1-Flash", -- 106
		contextWindow = 128000, -- 106
		customOptions = qwenAuxiliary -- 106
	}, -- 106
	{ -- 107
		id = "volcengine", -- 107
		name = "VolcEngine", -- 107
		url = "https://ark.cn-beijing.volces.com/api/v3/chat/completions", -- 107
		model = "deepseek-v4-1-flash-261017", -- 107
		contextWindow = 128000, -- 107
		customOptions = disabledThinking -- 107
	}, -- 107
	{ -- 108
		id = "volcengine-coding-plan", -- 108
		name = "VolcEngine Coding Plan", -- 108
		url = "https://ark.cn-beijing.volces.com/api/coding/v3/chat/completions", -- 108
		model = "ark-code-latest", -- 108
		contextWindow = 128000, -- 108
		customOptions = disabledThinking -- 108
	}, -- 108
	{ -- 109
		id = "byteplus", -- 109
		name = "BytePlus", -- 109
		url = "https://ark.ap-southeast.bytepluses.com/api/v3/chat/completions", -- 109
		model = "dola-seed-2-1-turbo-260628", -- 109
		contextWindow = 128000, -- 109
		customOptions = disabledThinking -- 109
	}, -- 109
	{ -- 110
		id = "byteplus-coding-plan", -- 110
		name = "BytePlus Coding Plan", -- 110
		url = "https://ark.ap-southeast.bytepluses.com/api/coding/v3/chat/completions", -- 110
		model = "ark-code-latest", -- 110
		contextWindow = 128000, -- 110
		customOptions = disabledThinking -- 110
	}, -- 110
	{ -- 112
		id = "minimax", -- 112
		name = "MiniMax", -- 112
		url = "https://api.minimax.io/v1/chat/completions", -- 112
		model = "MiniMax-M3.1-Flash", -- 112
		contextWindow = 1000000, -- 112
		customOptions = minimaxAuxiliary -- 112
	}, -- 112
	{ -- 113
		id = "minimax-cn", -- 113
		name = "MiniMax (CN)", -- 113
		url = "https://api.minimaxi.com/v1/chat/completions", -- 113
		model = "MiniMax-M3.1-Flash", -- 113
		contextWindow = 1000000, -- 113
		customOptions = minimaxAuxiliary -- 113
	}, -- 113
	{ -- 114
		id = "mimo", -- 115
		name = "Xiaomi MiMo", -- 115
		url = "https://api.xiaomimimo.com/v1/chat/completions", -- 115
		model = "mimo-v2.6-pro", -- 115
		contextWindow = 1000000, -- 115
		customOptions = "{\"max_tokens\":null,\"max_completion_tokens\":64000,\"top_p\":0.95,\"auxiliaryOptions\":{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}}" -- 116
	}, -- 116
	{ -- 118
		id = "zai", -- 118
		name = "ZAI", -- 118
		url = "https://open.bigmodel.cn/api/paas/v4/chat/completions", -- 118
		model = "glm-5.3", -- 118
		contextWindow = 1000000, -- 118
		customOptions = zaiOptions -- 118
	}, -- 118
	{ -- 119
		id = "zai-coding-plan", -- 119
		name = "ZAI Coding Plan", -- 119
		url = GLM_CODING_COMPLETIONS, -- 119
		model = "glm-5.3", -- 119
		contextWindow = 1000000, -- 119
		customOptions = zaiOptions -- 119
	}, -- 119
	{ -- 120
		id = "ollama", -- 120
		name = "Ollama", -- 120
		url = "http://localhost:11434/v1/chat/completions", -- 120
		model = "llama3.2", -- 120
		contextWindow = 128000, -- 120
		customOptions = disabledEffort -- 120
	}, -- 120
	{ -- 121
		id = "vllm", -- 121
		name = "vLLM", -- 121
		url = "http://localhost:8000/v1/chat/completions", -- 121
		model = "meta-llama/Llama-3.1-8B-Instruct", -- 121
		contextWindow = 128000, -- 121
		customOptions = auxiliary("{\"reasoning_effort\":\"none\",\"chat_template_kwargs\":{\"enable_thinking\":false}}") -- 121
	} -- 121
} -- 121
return ____exports -- 121