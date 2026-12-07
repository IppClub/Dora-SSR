// @preview-file off clear
import type { LLMConfig } from 'Agent/Utils';
import { FIXED_VISION_ROUTES, isDefaultVisionModel, type VisionProvider } from 'Agent/Config/ProviderProfiles';

export { VISION_PROFILE_VERSION, VISION_UNAVAILABLE_MESSAGE } from 'Agent/Config/ProviderProfiles';

export interface VisionBinding {
	provider: VisionProvider;
	model: string;
	url: string;
	apiKey: string;
	studioGateway?: boolean;
	customModel?: boolean;
}

/** Default routes stay fixed; an explicit model opts into the current configured endpoint. */
export function resolveVisionBinding(config: LLMConfig): VisionBinding | undefined {
	if (config.apiKey.trim() === "") return undefined;
	if (config.studioGateway === true) {
		const vision = config.studioVision;
		if (!vision || config.apiKey !== "studio-agent") return undefined;
		if (!isDefaultVisionModel(vision.provider, vision.model)) return undefined;
		const [url] = string.gsub(vision.url.trim(), "/+$", "");
		if (!url.startsWith("https://") || !url.includes("/agent-host/") || !url.includes("/vision/")) return undefined;
		return { provider: vision.provider, model: vision.model, url, apiKey: config.apiKey, studioGateway: true };
	}
	const configuredModel = config.customOptions?.visionModel;
	const customModel = typeof configuredModel === "string" ? configuredModel.trim() : "";
	const [url] = string.gsub(config.url.trim().toLowerCase(), "/+$", "");
	for (const route of FIXED_VISION_ROUTES) {
		if (!route.chatUrls.includes(url)) continue;
		if (route.chatModel !== undefined && (customModel !== "" || config.model !== route.chatModel)) continue;
		return {
			provider: route.provider,
			model: customModel !== "" ? customModel : route.model,
			url: route.url,
			apiKey: config.apiKey,
			customModel: customModel !== "",
		};
	}
	if (customModel !== "" && (url.startsWith("https://") || url.startsWith("http://"))) {
		return {provider: "custom", model: customModel, url: config.url.trim(), apiKey: config.apiKey, customModel: true};
	}
	return undefined;
}

export function resolveTaskVisionBinding(config: LLMConfig, getSavedConfigs: () => LLMConfig[]): VisionBinding | undefined {
	const current = resolveVisionBinding(config);
	const customModel = config.customOptions?.visionModel;
	if (current || config.studioGateway || (typeof customModel === "string" && customModel.trim() !== "")) {
		return current;
	}
	for (const candidate of getSavedConfigs()) {
		const binding = resolveVisionBinding(candidate);
		if (binding && binding.provider !== "custom") return binding;
	}
	return undefined;
}
