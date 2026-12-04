// @preview-file off clear
// Defaults for saved configurations created from the Web IDE and mobile templates.

interface LLMProviderPreset {
	id: string;
	name: string;
	url: string;
	model: string;
	contextWindow: number;
	customOptions: string;
}

// JSON strings preserve explicit null overrides in both JavaScript and Lua.
const auxiliary = (body: string) => `{"auxiliaryOptions":${body}}`;
const disabledThinking = auxiliary('{"reasoning_effort":null,"thinking":{"type":"disabled"}}');
const disabledEffort = auxiliary('{"reasoning_effort":"none"}');
const qwenAuxiliary = auxiliary('{"reasoning_effort":null,"enable_thinking":false}');
const minimaxAuxiliary = auxiliary('{"reasoning_effort":"low","thinking":{"type":"adaptive"}}');
const zaiOptions = '{"thinking":{"type":"enabled"},"auxiliaryOptions":{"reasoning_effort":"low","thinking":{"type":"enabled"}}}';

export const LLM_PROVIDER_PRESETS: readonly LLMProviderPreset[] = [
	{id: "deepseek", name: "DeepSeek", url: "https://api.deepseek.com/v1/chat/completions", model: "deepseek-flash", contextWindow: 1_000_000, customOptions: disabledThinking},
	{id: "atomrouter", name: "AtomRouter", url: "https://atomrouter.osgame.org/v1/chat/completions", model: "deepseek-flash", contextWindow: 1_000_000, customOptions: disabledThinking},
	{id: "opencode-go", name: "OpenCode Go", url: "https://opencode.ai/inference/go/openai/v1/chat/completions", model: "deepseek-v4.1-flash", contextWindow: 1_000_000, customOptions: disabledThinking},
	// Kimi K3.1 Pro cannot disable thinking. Low is its smallest supported effort.
	{id: "moonshot", name: "Moonshot", url: "https://api.moonshot.cn/v1/chat/completions", model: "kimi-k3.1-pro", contextWindow: 1_000_000, customOptions: auxiliary('{"reasoning_effort":"low"}')},
	{id: "qwen", name: "Qwen", url: "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions", model: "qwen3.8-max", contextWindow: 1_000_000, customOptions: qwenAuxiliary},
	{id: "openrouter", name: "OpenRouter", url: "https://openrouter.ai/api/v1/chat/completions", model: "~anthropic/claude-sonnet-latest", contextWindow: 128_000, customOptions: auxiliary('{"reasoning_effort":null,"reasoning":{"effort":"none"}}')},
	{id: "openai", name: "OpenAI", url: "https://api.openai.com/v1/chat/completions", model: "gpt-5.6", contextWindow: 128_000, customOptions: disabledEffort},
	{id: "aihubmix", name: "AiHubMix", url: "https://aihubmix.com/v1/chat/completions", model: "gpt-5.6-luna", contextWindow: 128_000, customOptions: disabledEffort},
	{id: "siliconflow", name: "SiliconFlow", url: "https://api.siliconflow.cn/v1/chat/completions", model: "deepseek-ai/DeepSeek-V4.1-Flash", contextWindow: 128_000, customOptions: qwenAuxiliary},
	{id: "volcengine", name: "VolcEngine", url: "https://ark.cn-beijing.volces.com/api/v3/chat/completions", model: "deepseek-v4-1-flash-261017", contextWindow: 128_000, customOptions: disabledThinking},
	{id: "volcengine-coding-plan", name: "VolcEngine Coding Plan", url: "https://ark.cn-beijing.volces.com/api/coding/v3/chat/completions", model: "ark-code-latest", contextWindow: 128_000, customOptions: disabledThinking},
	{id: "byteplus", name: "BytePlus", url: "https://ark.ap-southeast.bytepluses.com/api/v3/chat/completions", model: "dola-seed-2-1-turbo-260628", contextWindow: 128_000, customOptions: disabledThinking},
	{id: "byteplus-coding-plan", name: "BytePlus Coding Plan", url: "https://ark.ap-southeast.bytepluses.com/api/coding/v3/chat/completions", model: "ark-code-latest", contextWindow: 128_000, customOptions: disabledThinking},
	// MiniMax M3.1 Flash always thinks. Use low effort for auxiliary requests.
	{id: "minimax", name: "MiniMax", url: "https://api.minimax.io/v1/chat/completions", model: "MiniMax-M3.1-Flash", contextWindow: 1_000_000, customOptions: minimaxAuxiliary},
	{id: "minimax-cn", name: "MiniMax (CN)", url: "https://api.minimaxi.com/v1/chat/completions", model: "MiniMax-M3.1-Flash", contextWindow: 1_000_000, customOptions: minimaxAuxiliary},
	{
		id: "mimo", name: "Xiaomi MiMo", url: "https://api.xiaomimimo.com/v1/chat/completions", model: "mimo-v2.6-pro", contextWindow: 1_000_000,
		customOptions: '{"max_tokens":null,"max_completion_tokens":64000,"top_p":0.95,"auxiliaryOptions":{"reasoning_effort":null,"thinking":{"type":"disabled"}}}',
	},
	{id: "zai", name: "ZAI", url: "https://open.bigmodel.cn/api/paas/v4/chat/completions", model: "glm-5.3", contextWindow: 1_000_000, customOptions: zaiOptions},
	{id: "zai-coding-plan", name: "ZAI Coding Plan", url: "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions", model: "glm-5.3", contextWindow: 1_000_000, customOptions: zaiOptions},
	{id: "ollama", name: "Ollama", url: "http://localhost:11434/v1/chat/completions", model: "llama3.2", contextWindow: 128_000, customOptions: disabledEffort},
	{id: "vllm", name: "vLLM", url: "http://localhost:8000/v1/chat/completions", model: "meta-llama/Llama-3.1-8B-Instruct", contextWindow: 128_000, customOptions: auxiliary('{"reasoning_effort":"none","chat_template_kwargs":{"enable_thinking":false}}')},
];
