-- [ts]: RequestOptions.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local json = ____Dora.json -- 2
local ____Defaults = require("Agent.Config.Defaults") -- 3
local AGENT_DEFAULTS = ____Defaults.AGENT_DEFAULTS -- 3
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 4
local FAST_GLM_TOOL_DECISION_OPTIONS = ____ProviderProfiles.FAST_GLM_TOOL_DECISION_OPTIONS -- 4
local useFastGlmToolDecision = ____ProviderProfiles.useFastGlmToolDecision -- 4
function ____exports.buildRawLLMOptions(config, overrides) -- 9
	local options = __TS__ObjectAssign({temperature = config.temperature or AGENT_DEFAULTS.llmTemperature, max_tokens = config.maxTokens or AGENT_DEFAULTS.llmMaxTokens, reasoning_effort = config.reasoningEffort}, overrides or ({})) -- 10
	local effort = options.reasoning_effort -- 16
	if type(effort) == "string" and __TS__StringTrim(effort) ~= "" then -- 16
		options.reasoning_effort = __TS__StringTrim(effort) -- 17
	else -- 17
		__TS__Delete(options, "reasoning_effort") -- 18
	end -- 18
	return options -- 19
end -- 9
function ____exports.applyCustomLLMOptions(options, customOptions) -- 22
	if not customOptions then -- 22
		return options -- 26
	end -- 26
	local merged = __TS__ObjectAssign({}, options) -- 27
	for key in pairs(customOptions) do -- 28
		do -- 28
			if key == "auxiliaryOptions" or key == "visionModel" then -- 28
				goto __continue7 -- 31
			end -- 31
			if key == "tools" and options.tools ~= nil then -- 31
				goto __continue7 -- 33
			end -- 33
			local value = customOptions[key] -- 34
			if value == json.null then -- 34
				__TS__Delete(merged, key) -- 36
			else -- 36
				merged[key] = value -- 38
			end -- 38
		end -- 38
		::__continue7:: -- 38
	end -- 38
	return merged -- 41
end -- 22
--- Apply configured overrides once, before budgeting or sending.
function ____exports.resolveLLMRequestOptions(options, config, purpose) -- 45
	if purpose == "direct" then -- 45
		return ____exports.applyCustomLLMOptions(options, config.customOptions) -- 48
	end -- 48
	local defaults = purpose == "decision" and useFastGlmToolDecision(config.model, options) and __TS__ObjectAssign({}, options, FAST_GLM_TOOL_DECISION_OPTIONS) or options -- 50
	local resolved = __TS__ObjectAssign( -- 53
		{}, -- 53
		____exports.applyCustomLLMOptions(defaults, config.customOptions) -- 53
	) -- 53
	if purpose == "auxiliary" then -- 53
		resolved.reasoning_effort = "minimal" -- 55
		local ____opt_0 = config.customOptions -- 55
		local auxiliary = ____opt_0 and ____opt_0.auxiliaryOptions -- 56
		if type(auxiliary) == "table" and auxiliary ~= json.null and not __TS__ArrayIsArray(auxiliary) then -- 56
			local overrides = __TS__ObjectAssign({}, auxiliary) -- 58
			__TS__Delete(overrides, "max_tokens") -- 60
			__TS__Delete(overrides, "max_completion_tokens") -- 61
			resolved = ____exports.applyCustomLLMOptions(resolved, overrides) -- 62
		end -- 62
	end -- 62
	__TS__Delete(resolved, "tool_choice") -- 68
	if type(resolved.max_completion_tokens) == "number" then -- 68
		__TS__Delete(resolved, "max_tokens") -- 69
	end -- 69
	return resolved -- 70
end -- 45
return ____exports -- 45