// @preview-file off clear
// Shared by the Lua Agent runtime and the browser settings. Keep this module
// independent of platform APIs so both TypeScript toolchains can load it.

const DEEPSEEK_ORIGIN = "https://api.deepseek.com";
const DEEPSEEK_COMPLETIONS = DEEPSEEK_ORIGIN + "/v1/chat/completions";
const DEEPSEEK_CHAT_URLS = [DEEPSEEK_ORIGIN + "/chat/completions", DEEPSEEK_COMPLETIONS];
const DEEPSEEK_FLASH = "deepseek-flash";
const ATOMROUTER_COMPLETIONS = "https://atomrouter.osgame.org/v1/chat/completions";
const GLM_CODING_COMPLETIONS = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions";
const GLM_FLASH = "glm-5.3-flash";

export const DEEPSEEK_WEB_TOOLS_URL = DEEPSEEK_ORIGIN + "/v1/tools";

export const FAST_GLM_TOOL_DECISION_OPTIONS = {reasoning_effort: "minimal"};

// Explicit reasoning settings take precedence over the tool-decision default.
export function useFastGlmToolDecision(model: string, options: Record<string, unknown>): boolean {
	const name = model.toLowerCase();
	return (name.includes("glm-5.2") || name.includes("glm-5.3"))
		&& (typeof options.reasoning_effort !== "string" || options.reasoning_effort.trim() === "");
}

export function resolveOfficialDeepSeekKey(config: {url: string; apiKey: string; studioGateway?: boolean}): string | undefined {
	if (config.studioGateway) return undefined;
	let url = config.url.trim();
	while (url.endsWith("/")) url = url.slice(0, -1);
	if (!DEEPSEEK_CHAT_URLS.includes(url)) return undefined;
	const key = config.apiKey.trim();
	return key === "" ? undefined : key;
}

export type StudioVisionProvider = "deepseek" | "glm-coding-cn";
export type VisionProvider = StudioVisionProvider | "custom";

// Managed gateway bindings are issued and enforced independently by Studio.
const STUDIO_VISION_MODELS: Record<StudioVisionProvider, string> = {
	deepseek: DEEPSEEK_FLASH,
	"glm-coding-cn": GLM_FLASH,
};

export function isStudioVisionModel(provider: unknown, model: unknown): provider is StudioVisionProvider {
	return (provider === "deepseek" || provider === "glm-coding-cn") && model === STUDIO_VISION_MODELS[provider];
}

interface FixedVisionRoute {
	chatUrls: readonly string[];
	url: string;
	provider: StudioVisionProvider;
	model: string;
	// A route limited to this chat model only applies without a vision override.
	chatModel?: string;
}

export const FIXED_VISION_ROUTES: readonly FixedVisionRoute[] = [
	{chatUrls: DEEPSEEK_CHAT_URLS, url: DEEPSEEK_COMPLETIONS, provider: "deepseek", model: DEEPSEEK_FLASH},
	{chatUrls: [ATOMROUTER_COMPLETIONS], url: ATOMROUTER_COMPLETIONS, provider: "deepseek", model: DEEPSEEK_FLASH, chatModel: DEEPSEEK_FLASH},
	{chatUrls: [GLM_CODING_COMPLETIONS], url: GLM_CODING_COMPLETIONS, provider: "glm-coding-cn", model: GLM_FLASH},
];

/** Increment when a fixed vision route or its request profile changes. */
export const VISION_PROFILE_VERSION = 9;
export const VISION_UNAVAILABLE_MESSAGE = "没有可用的视觉配置。请在 Agent 设置中填写当前配置的视觉模型，或保存受支持的官方 DeepSeek / AtomRouter deepseek-flash / GLM Coding Plan 配置。";

export const VISION_REQUEST_PROFILES: Record<VisionProvider, {options: Record<string, unknown>; headers: readonly string[]}> = {
	deepseek: {
		options: {max_tokens: 4096, thinking: {type: "disabled"}},
		headers: [],
	},
	"glm-coding-cn": {
		options: {max_tokens: 8192, thinking: {type: "enabled"}, reasoning_effort: "low", temperature: 0.1, top_p: 0.6},
		headers: ["X-Title: 4.5V MCP Local", "Accept-Language: en-US,en"],
	},
	custom: {
		options: {max_tokens: 4096},
		headers: [],
	},
};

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
	{id: "deepseek", name: "DeepSeek", url: DEEPSEEK_COMPLETIONS, model: DEEPSEEK_FLASH, contextWindow: 1_000_000, customOptions: disabledThinking},
	{id: "atomrouter", name: "AtomRouter", url: ATOMROUTER_COMPLETIONS, model: DEEPSEEK_FLASH, contextWindow: 1_000_000, customOptions: disabledThinking},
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
	{id: "zai-coding-plan", name: "ZAI Coding Plan", url: GLM_CODING_COMPLETIONS, model: "glm-5.3", contextWindow: 1_000_000, customOptions: zaiOptions},
	{id: "ollama", name: "Ollama", url: "http://localhost:11434/v1/chat/completions", model: "llama3.2", contextWindow: 128_000, customOptions: disabledEffort},
	{id: "vllm", name: "vLLM", url: "http://localhost:8000/v1/chat/completions", model: "meta-llama/Llama-3.1-8B-Instruct", contextWindow: 128_000, customOptions: auxiliary('{"reasoning_effort":"none","chat_template_kwargs":{"enable_thinking":false}}')},
];
