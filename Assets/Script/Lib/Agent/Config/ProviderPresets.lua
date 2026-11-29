-- [ts]: ProviderPresets.ts
local ____exports = {} -- 1
local function auxiliary(body) -- 14
	return ("{\"auxiliaryOptions\":" .. body) .. "}" -- 14
end -- 14
local disabledThinking = auxiliary("{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}") -- 15
local disabledEffort = auxiliary("{\"reasoning_effort\":\"none\"}") -- 16
local qwenAuxiliary = auxiliary("{\"reasoning_effort\":null,\"enable_thinking\":false}") -- 17
local minimaxAuxiliary = auxiliary("{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"adaptive\"}}") -- 18
local zaiOptions = "{\"thinking\":{\"type\":\"enabled\"},\"auxiliaryOptions\":{\"reasoning_effort\":\"low\",\"thinking\":{\"type\":\"enabled\"}}}" -- 19
____exports.LLM_PROVIDER_PRESETS = { -- 21
	{ -- 22
		id = "deepseek", -- 22
		name = "DeepSeek", -- 22
		url = "https://api.deepseek.com/v1/chat/completions", -- 22
		model = "deepseek-flash", -- 22
		contextWindow = 1000000, -- 22
		customOptions = disabledThinking -- 22
	}, -- 22
	{ -- 23
		id = "atomrouter", -- 23
		name = "AtomRouter", -- 23
		url = "https://atomrouter.osgame.org/v1/chat/completions", -- 23
		model = "deepseek-flash", -- 23
		contextWindow = 1000000, -- 23
		customOptions = disabledThinking -- 23
	}, -- 23
	{ -- 25
		id = "moonshot", -- 25
		name = "Moonshot", -- 25
		url = "https://api.moonshot.cn/v1/chat/completions", -- 25
		model = "kimi-k3.1-pro", -- 25
		contextWindow = 1000000, -- 25
		customOptions = auxiliary("{\"reasoning_effort\":\"low\"}") -- 25
	}, -- 25
	{ -- 26
		id = "qwen", -- 26
		name = "Qwen", -- 26
		url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", -- 26
		model = "qwen3.8-max", -- 26
		contextWindow = 1000000, -- 26
		customOptions = qwenAuxiliary -- 26
	}, -- 26
	{ -- 27
		id = "openrouter", -- 27
		name = "OpenRouter", -- 27
		url = "https://openrouter.ai/api/v1/chat/completions", -- 27
		model = "~anthropic/claude-sonnet-latest", -- 27
		contextWindow = 128000, -- 27
		customOptions = auxiliary("{\"reasoning_effort\":null,\"reasoning\":{\"effort\":\"none\"}}") -- 27
	}, -- 27
	{ -- 28
		id = "openai", -- 28
		name = "OpenAI", -- 28
		url = "https://api.openai.com/v1/chat/completions", -- 28
		model = "gpt-5.6", -- 28
		contextWindow = 128000, -- 28
		customOptions = disabledEffort -- 28
	}, -- 28
	{ -- 29
		id = "aihubmix", -- 29
		name = "AiHubMix", -- 29
		url = "https://aihubmix.com/v1/chat/completions", -- 29
		model = "gpt-5.6-luna", -- 29
		contextWindow = 128000, -- 29
		customOptions = disabledEffort -- 29
	}, -- 29
	{ -- 30
		id = "siliconflow", -- 30
		name = "SiliconFlow", -- 30
		url = "https://api.siliconflow.cn/v1/chat/completions", -- 30
		model = "deepseek-ai/DeepSeek-V4.1-Flash", -- 30
		contextWindow = 128000, -- 30
		customOptions = qwenAuxiliary -- 30
	}, -- 30
	{ -- 31
		id = "volcengine", -- 31
		name = "VolcEngine", -- 31
		url = "https://ark.cn-beijing.volces.com/api/v3/chat/completions", -- 31
		model = "deepseek-v4-1-flash-261017", -- 31
		contextWindow = 128000, -- 31
		customOptions = disabledThinking -- 31
	}, -- 31
	{ -- 32
		id = "volcengine-coding-plan", -- 32
		name = "VolcEngine Coding Plan", -- 32
		url = "https://ark.cn-beijing.volces.com/api/coding/v3/chat/completions", -- 32
		model = "ark-code-latest", -- 32
		contextWindow = 128000, -- 32
		customOptions = disabledThinking -- 32
	}, -- 32
	{ -- 33
		id = "byteplus", -- 33
		name = "BytePlus", -- 33
		url = "https://ark.ap-southeast.bytepluses.com/api/v3/chat/completions", -- 33
		model = "dola-seed-2-1-turbo-260628", -- 33
		contextWindow = 128000, -- 33
		customOptions = disabledThinking -- 33
	}, -- 33
	{ -- 34
		id = "byteplus-coding-plan", -- 34
		name = "BytePlus Coding Plan", -- 34
		url = "https://ark.ap-southeast.bytepluses.com/api/coding/v3/chat/completions", -- 34
		model = "ark-code-latest", -- 34
		contextWindow = 128000, -- 34
		customOptions = disabledThinking -- 34
	}, -- 34
	{ -- 36
		id = "minimax", -- 36
		name = "MiniMax", -- 36
		url = "https://api.minimax.io/v1/chat/completions", -- 36
		model = "MiniMax-M3.1-Flash", -- 36
		contextWindow = 1000000, -- 36
		customOptions = minimaxAuxiliary -- 36
	}, -- 36
	{ -- 37
		id = "minimax-cn", -- 37
		name = "MiniMax (CN)", -- 37
		url = "https://api.minimaxi.com/v1/chat/completions", -- 37
		model = "MiniMax-M3.1-Flash", -- 37
		contextWindow = 1000000, -- 37
		customOptions = minimaxAuxiliary -- 37
	}, -- 37
	{ -- 38
		id = "mimo", -- 39
		name = "Xiaomi MiMo", -- 39
		url = "https://api.xiaomimimo.com/v1/chat/completions", -- 39
		model = "mimo-v2.6-pro", -- 39
		contextWindow = 1000000, -- 39
		customOptions = "{\"max_tokens\":null,\"max_completion_tokens\":64000,\"top_p\":0.95,\"auxiliaryOptions\":{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}}" -- 40
	}, -- 40
	{ -- 42
		id = "zai", -- 42
		name = "ZAI", -- 42
		url = "https://open.bigmodel.cn/api/paas/v4/chat/completions", -- 42
		model = "glm-5.3", -- 42
		contextWindow = 1000000, -- 42
		customOptions = zaiOptions -- 42
	}, -- 42
	{ -- 43
		id = "zai-coding-plan", -- 43
		name = "ZAI Coding Plan", -- 43
		url = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions", -- 43
		model = "glm-5.3", -- 43
		contextWindow = 1000000, -- 43
		customOptions = zaiOptions -- 43
	}, -- 43
	{ -- 44
		id = "ollama", -- 44
		name = "Ollama", -- 44
		url = "http://localhost:11434/v1/chat/completions", -- 44
		model = "llama3.2", -- 44
		contextWindow = 128000, -- 44
		customOptions = disabledEffort -- 44
	}, -- 44
	{ -- 45
		id = "vllm", -- 45
		name = "vLLM", -- 45
		url = "http://localhost:8000/v1/chat/completions", -- 45
		model = "meta-llama/Llama-3.1-8B-Instruct", -- 45
		contextWindow = 128000, -- 45
		customOptions = auxiliary("{\"reasoning_effort\":\"none\",\"chat_template_kwargs\":{\"enable_thinking\":false}}") -- 45
	} -- 45
} -- 45
return ____exports -- 45