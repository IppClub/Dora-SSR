-- [ts]: ProviderProfiles.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local ____exports = {} -- 1
local DEEPSEEK_ORIGIN = "https://api.deepseek.com" -- 2
local DEEPSEEK_COMPLETIONS = DEEPSEEK_ORIGIN .. "/v1/chat/completions" -- 3
local DEEPSEEK_CHAT_URLS = {DEEPSEEK_ORIGIN .. "/chat/completions", DEEPSEEK_COMPLETIONS} -- 4
local DEEPSEEK_FLASH = "deepseek-flash" -- 5
local ATOMROUTER_COMPLETIONS = "https://atomrouter.osgame.org/v1/chat/completions" -- 6
local GLM_CODING_COMPLETIONS = "https://open.bigmodel.cn/api/coding/paas/v4/chat/completions" -- 7
local GLM_FLASH = "glm-5.3-flash" -- 8
____exports.DEEPSEEK_WEB_TOOLS_URL = DEEPSEEK_ORIGIN .. "/v1/tools" -- 10
____exports.FAST_GLM_TOOL_DECISION_OPTIONS = {reasoning_effort = "minimal"} -- 12
function ____exports.isOpenCodeGoEndpoint(url) -- 14
	local endpoint = __TS__StringTrim(url) -- 15
	while __TS__StringEndsWith(endpoint, "/") do -- 15
		endpoint = string.sub(endpoint, 1, -2) -- 16
	end -- 16
	return endpoint == "https://opencode.ai/inference/go/openai/v1/chat/completions" -- 17
end -- 14
function ____exports.getProviderRequestHeaders(url, sessionId) -- 20
	if not ____exports.isOpenCodeGoEndpoint(url) then -- 20
		return {} -- 21
	end -- 21
	return {"User-Agent: DoraSSR-Agent", "x-opencode-session: " .. sessionId} -- 22
end -- 20
function ____exports.useFastGlmToolDecision(model, options) -- 26
	local name = string.lower(model) -- 27
	return (__TS__StringIncludes(name, "glm-5.2") or __TS__StringIncludes(name, "glm-5.3")) and (type(options.reasoning_effort) ~= "string" or __TS__StringTrim(options.reasoning_effort) == "") -- 28
end -- 26
function ____exports.resolveOfficialDeepSeekKey(config) -- 32
	if config.studioGateway then -- 32
		return nil -- 33
	end -- 33
	local url = __TS__StringTrim(config.url) -- 34
	while __TS__StringEndsWith(url, "/") do -- 34
		url = string.sub(url, 1, -2) -- 35
	end -- 35
	if not __TS__ArrayIncludes(DEEPSEEK_CHAT_URLS, url) then -- 35
		return nil -- 36
	end -- 36
	local key = __TS__StringTrim(config.apiKey) -- 37
	local ____temp_0 -- 38
	if key == "" then -- 38
		____temp_0 = nil -- 38
	else -- 38
		____temp_0 = key -- 38
	end -- 38
	return ____temp_0 -- 38
end -- 32
function ____exports.isDefaultVisionModel(provider, model) -- 44
	return provider == "deepseek" and model == DEEPSEEK_FLASH or provider == "glm-coding-cn" and model == GLM_FLASH -- 45
end -- 44
____exports.FIXED_VISION_ROUTES = {{chatUrls = DEEPSEEK_CHAT_URLS, url = DEEPSEEK_COMPLETIONS, provider = "deepseek", model = DEEPSEEK_FLASH}, { -- 58
	chatUrls = {ATOMROUTER_COMPLETIONS}, -- 60
	url = ATOMROUTER_COMPLETIONS, -- 60
	provider = "deepseek", -- 60
	model = DEEPSEEK_FLASH, -- 60
	chatModel = DEEPSEEK_FLASH -- 60
}, {chatUrls = {GLM_CODING_COMPLETIONS}, url = GLM_CODING_COMPLETIONS, provider = "glm-coding-cn", model = GLM_FLASH}} -- 60
--- Increment when a fixed vision route or its request profile changes.
____exports.VISION_PROFILE_VERSION = 9 -- 65
____exports.VISION_UNAVAILABLE_MESSAGE = "没有可用的视觉配置。请在 Agent 设置中填写当前配置的视觉模型，或保存受支持的官方 DeepSeek / AtomRouter deepseek-flash / GLM Coding Plan 配置。" -- 66
____exports.VISION_REQUEST_PROFILES = {deepseek = {options = {max_tokens = 4096, thinking = {type = "disabled"}}, headers = {}}, ["glm-coding-cn"] = {options = { -- 68
	max_tokens = 8192, -- 74
	thinking = {type = "enabled"}, -- 74
	reasoning_effort = "low", -- 74
	temperature = 0.1, -- 74
	top_p = 0.6 -- 74
}, headers = {"X-Title: 4.5V MCP Local", "Accept-Language: en-US,en"}}, custom = {options = {max_tokens = 4096}, headers = {}}} -- 74
return ____exports -- 74