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
	{ -- 24
		id = "opencode-go", -- 24
		name = "OpenCode Go", -- 24
		url = "https://opencode.ai/inference/go/openai/v1/chat/completions", -- 24
		model = "deepseek-v4.1-flash", -- 24
		contextWindow = 1000000, -- 24
		customOptions = disabledThinking -- 24
	}, -- 24
	{ -- 26
		id = "moonshot", -- 26
		name = "Moonshot", -- 26
		url = "https://api.moonshot.cn/v1/chat/completions", -- 26
		model = "kimi-k3.1-pro", -- 26
		contextWindow = 1000000, -- 26
		customOptions = auxiliary("{\"reasoning_effort\":\"low\"}") -- 26
	}, -- 26
	{ -- 27
		id = "qwen", -- 27
		name = "Qwen", -- 27
		url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", -- 27
		model = "qwen3.8-max", -- 27
		contextWindow = 1000000, -- 27
		customOptions = qwenAuxiliary -- 27
	}, -- 27
	{ -- 28
		id = "openrouter", -- 28
		name = "OpenRouter", -- 28
		url = "https://openrouter.ai/api/v1/chat/completions", -- 28
		model = "~anthropic/claude-sonnet-latest", -- 28
		contextWindow = 128000, -- 28
		customOptions = auxiliary("{\"reasoning_effort\":null,\"reasoning\":{\"effort\":\"none\"}}") -- 28
	}, -- 28
	{ -- 29
		id = "openai", -- 29
		name = "OpenAI", -- 29
		url = "https://api.openai.com/v1/chat/completions", -- 29
		model = "gpt-5.6", -- 29
		contextWindow = 128000, -- 29
		customOptions = disabledEffort -- 29
	}, -- 29
	{ -- 30
		id = "aihubmix", -- 30
		name = "AiHubMix", -- 30
		url = "https://aihubmix.com/v1/chat/completions", -- 30
		model = "gpt-5.6-luna", -- 30
		contextWindow = 128000, -- 30
		customOptions = disabledEffort -- 30
	}, -- 30
	{ -- 31
		id = "siliconflow", -- 31
		name = "SiliconFlow", -- 31
		url = "https://api.siliconflow.cn/v1/chat/completions", -- 31
		model = "deepseek-ai/DeepSeek-V4.1-Flash", -- 31
		contextWindow = 128000, -- 31
		customOptions = qwenAuxiliary -- 31
	}, -- 31
	{ -- 32
		id = "volcengine", -- 32
		name = "VolcEngine", -- 32
		url = "https://ark.cn-beijing.volces.com/api/v3/chat/completions", -- 32
		model = "deepseek-v4-1-flash-261017", -- 32
		contextWindow = 128000, -- 32
		customOptions = disabledThinking -- 32
	}, -- 32
	{ -- 33
		id = "volcengine-coding-plan", -- 33
		name = "VolcEngine Coding Plan", -- 33
		url = "https://ark.cn-beijing.volces.com/api/coding/v3/chat/completions", -- 33
		model = "ark-code-latest", -- 33
		contextWindow = 128000, -- 33
		customOptions = disabledThinking -- 33
	}, -- 33
	{ -- 34
		id = "byteplus", -- 34
		name = "BytePlus", -- 34
		url = "https://ark.ap-southeast.bytepluses.com/api/v3/chat/completions", -- 34
		model = "dola-seed-2-1-turbo-260628", -- 34
		contextWindow = 128000, -- 34
		customOptions = disabledThinking -- 34
	}, -- 34
	{ -- 35
		id = "byteplus-coding-plan", -- 35
		name = "BytePlus Coding Plan", -- 35
		url = "https://ark.ap-southeast.bytepluses.com/api/coding/v3/chat/completions", -- 35
		model = "ark-code-latest", -- 35
		contextWindow = 128000, -- 35
		customOptions = disabledThinking -- 35
	}, -- 35
	{ -- 37
		id = "minimax", -- 37
		name = "MiniMax", -- 37
		url = "https://api.minimax.io/v1/chat/completions", -- 37
		model = "MiniMax-M3.1-Flash", -- 37
		contextWindow = 1000000, -- 37
		customOptions = minimaxAuxiliary -- 37
	}, -- 37
	{ -- 38
		id = "minimax-cn", -- 38
		name = "MiniMax (CN)", -- 38
		url = "https://api.minimaxi.com/v1/chat/completions", -- 38
		model = "MiniMax-M3.1-Flash", -- 38
		contextWindow = 1000000, -- 38
		customOptions = minimaxAuxiliary -- 38
	}, -- 38
	{ -- 39
		id = "mimo", -- 40
		name = "Xiaomi MiMo", -- 40
		url = "https://api.xiaomimimo.com/v1/chat/completions", -- 40
		model = "mimo-v2.6-pro", -- 40
		contextWindow = 1000000, -- 40
		customOptions = "{\"max_tokens\":null,\"max_completion_tokens\":64000,\"top_p\":0.95,\"auxiliaryOptions\":{\"reasoning_effort\":null,\"thinking\":{\"type\":\"disabled\"}}}" -- 41
	}, -- 41
	{ -- 43
		id = "zai", -- 43
		name = "ZAI", -- 43
		url = "https://open.bigmodel.cn/api/paas/v4/chat/completions", -- 43
		model = "glm-5.3", -- 43
		contextWindow = 1000000, -- 43
		customOptions = zaiOptions -- 43
	}, -- 43
	{ -- 44
		id = "zai-coding-plan", -- 44
		name = "ZAI Coding Plan", -- 44
		url = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions", -- 44
		model = "glm-5.3", -- 44
		contextWindow = 1000000, -- 44
		customOptions = zaiOptions -- 44
	}, -- 44
	{ -- 45
		id = "ollama", -- 45
		name = "Ollama", -- 45
		url = "http://localhost:11434/v1/chat/completions", -- 45
		model = "llama3.2", -- 45
		contextWindow = 128000, -- 45
		customOptions = disabledEffort -- 45
	}, -- 45
	{ -- 46
		id = "vllm", -- 46
		name = "vLLM", -- 46
		url = "http://localhost:8000/v1/chat/completions", -- 46
		model = "meta-llama/Llama-3.1-8B-Instruct", -- 46
		contextWindow = 128000, -- 46
		customOptions = auxiliary("{\"reasoning_effort\":\"none\",\"chat_template_kwargs\":{\"enable_thinking\":false}}") -- 46
	} -- 46
} -- 46
return ____exports -- 46