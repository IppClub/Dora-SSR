// @preview-file off clear
const DEEPSEEK_ORIGIN = "https://api.deepseek.com";
const DEEPSEEK_COMPLETIONS = DEEPSEEK_ORIGIN + "/v1/chat/completions";
const DEEPSEEK_CHAT_URLS = [DEEPSEEK_ORIGIN + "/chat/completions", DEEPSEEK_COMPLETIONS];
const DEEPSEEK_FLASH = "deepseek-flash";
const ATOMROUTER_COMPLETIONS = "https://atomrouter.osgame.org/v1/chat/completions";
const GLM_CODING_COMPLETIONS = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions";
const GLM_FLASH = "glm-5.3-flash";

export const DEEPSEEK_WEB_TOOLS_URL = DEEPSEEK_ORIGIN + "/v1/tools";

export const FAST_GLM_TOOL_DECISION_OPTIONS = {reasoning_effort: "minimal"};

export function isOpenCodeGoEndpoint(url: string): boolean {
	let endpoint = url.trim();
	while (endpoint.endsWith("/")) endpoint = endpoint.slice(0, -1);
	return endpoint === "https://opencode.ai/inference/go/openai/v1/chat/completions";
}

export function getProviderRequestHeaders(url: string, sessionId: string): string[] {
	if (!isOpenCodeGoEndpoint(url)) return [];
	return ["User-Agent: DoraSSR-Agent", `x-opencode-session: ${sessionId}`];
}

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

export type BuiltinVisionProvider = "deepseek" | "glm-coding-cn";
export type VisionProvider = BuiltinVisionProvider | "custom";

export function isDefaultVisionModel(provider: unknown, model: unknown): provider is BuiltinVisionProvider {
	return (provider === "deepseek" && model === DEEPSEEK_FLASH)
		|| (provider === "glm-coding-cn" && model === GLM_FLASH);
}

interface FixedVisionRoute {
	chatUrls: readonly string[];
	url: string;
	provider: BuiltinVisionProvider;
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
