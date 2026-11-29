// @preview-file off clear
import { json } from 'Dora';
import { AGENT_DEFAULTS } from 'Agent/Config/Defaults';
import { FAST_GLM_TOOL_DECISION_OPTIONS, useFastGlmToolDecision } from 'Agent/Config/ProviderProfiles';
import type { LLMConfig } from 'Agent/Utils';

type RequestPurpose = "direct" | "decision" | "auxiliary";

export function buildRawLLMOptions(config: LLMConfig, overrides?: Record<string, unknown>): Record<string, unknown> {
	const options: Record<string, unknown> = {
		temperature: config.temperature ?? AGENT_DEFAULTS.llmTemperature,
		max_tokens: config.maxTokens ?? AGENT_DEFAULTS.llmMaxTokens,
		reasoning_effort: config.reasoningEffort,
		...(overrides ?? {}),
	};
	const effort = options.reasoning_effort;
	if (typeof effort === "string" && effort.trim() !== "") options.reasoning_effort = effort.trim();
	else delete options.reasoning_effort;
	return options;
}

export function applyCustomLLMOptions(
	options: Record<string, unknown>,
	customOptions?: Record<string, unknown>
): Record<string, unknown> {
	if (!customOptions) return options;
	const merged: Record<string, unknown> = { ...options };
	for (const key in customOptions) {
		// Dora-owned auxiliary request settings are consumed by MemoryCompressor.
		// They are not provider API fields and must never leak into normal calls.
		if (key === "auxiliaryOptions" || key === "visionModel") continue;
		// Agent requests supply a capability-filtered tool schema.
		if (key === "tools" && options.tools !== undefined) continue;
		const value = customOptions[key];
		if (value === json.null) {
			delete merged[key];
		} else {
			merged[key] = value;
		}
	}
	return merged;
}

/** Apply configured overrides once, before budgeting or sending. */
export function resolveLLMRequestOptions(
	options: Record<string, unknown>, config: LLMConfig, purpose: RequestPurpose
): Record<string, unknown> {
	if (purpose === "direct") return applyCustomLLMOptions(options, config.customOptions);

	const defaults = purpose === "decision" && useFastGlmToolDecision(config.model, options)
		? { ...options, ...FAST_GLM_TOOL_DECISION_OPTIONS }
		: options;
	let resolved = { ...applyCustomLLMOptions(defaults, config.customOptions) };
	if (purpose === "auxiliary") {
		resolved.reasoning_effort = "minimal";
		const auxiliary = config.customOptions?.auxiliaryOptions;
		if (typeof auxiliary === "object" && auxiliary !== json.null && !Array.isArray(auxiliary)) {
			const overrides = { ...auxiliary as Record<string, unknown> };
			// Output field and ceiling are shared with the decision request.
			delete overrides.max_tokens;
			delete overrides.max_completion_tokens;
			resolved = applyCustomLLMOptions(resolved, overrides);
		}
	}

	// Preserve the Agent's tool schema while allowing compatible providers to
	// choose a tool themselves. Apply this after user and auxiliary overrides.
	delete resolved.tool_choice;
	if (typeof resolved.max_completion_tokens === "number") delete resolved.max_tokens;
	return resolved;
}
