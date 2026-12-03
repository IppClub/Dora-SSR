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
function ____exports.getProviderRequestHeaders(url, sessionId) -- 14
	local endpoint = __TS__StringTrim(url) -- 15
	while __TS__StringEndsWith(endpoint, "/") do -- 15
		endpoint = string.sub(endpoint, 1, -2) -- 16
	end -- 16
	if endpoint ~= "https://opencode.ai/inference/go/openai/v1/chat/completions" then -- 16
		return {} -- 17
	end -- 17
	return {"User-Agent: DoraSSR-Agent", "x-opencode-session: " .. sessionId} -- 18
end -- 14
function ____exports.useFastGlmToolDecision(model, options) -- 22
	local name = string.lower(model) -- 23
	return (__TS__StringIncludes(name, "glm-5.2") or __TS__StringIncludes(name, "glm-5.3")) and (type(options.reasoning_effort) ~= "string" or __TS__StringTrim(options.reasoning_effort) == "") -- 24
end -- 22
function ____exports.resolveOfficialDeepSeekKey(config) -- 28
	if config.studioGateway then -- 28
		return nil -- 29
	end -- 29
	local url = __TS__StringTrim(config.url) -- 30
	while __TS__StringEndsWith(url, "/") do -- 30
		url = string.sub(url, 1, -2) -- 31
	end -- 31
	if not __TS__ArrayIncludes(DEEPSEEK_CHAT_URLS, url) then -- 31
		return nil -- 32
	end -- 32
	local key = __TS__StringTrim(config.apiKey) -- 33
	local ____temp_0 -- 34
	if key == "" then -- 34
		____temp_0 = nil -- 34
	else -- 34
		____temp_0 = key -- 34
	end -- 34
	return ____temp_0 -- 34
end -- 28
function ____exports.isDefaultVisionModel(provider, model) -- 40
	return provider == "deepseek" and model == DEEPSEEK_FLASH or provider == "glm-coding-cn" and model == GLM_FLASH -- 41
end -- 40
____exports.FIXED_VISION_ROUTES = {{chatUrls = DEEPSEEK_CHAT_URLS, url = DEEPSEEK_COMPLETIONS, provider = "deepseek", model = DEEPSEEK_FLASH}, { -- 54
	chatUrls = {ATOMROUTER_COMPLETIONS}, -- 56
	url = ATOMROUTER_COMPLETIONS, -- 56
	provider = "deepseek", -- 56
	model = DEEPSEEK_FLASH, -- 56
	chatModel = DEEPSEEK_FLASH -- 56
}, {chatUrls = {GLM_CODING_COMPLETIONS}, url = GLM_CODING_COMPLETIONS, provider = "glm-coding-cn", model = GLM_FLASH}} -- 56
--- Increment when a fixed vision route or its request profile changes.
____exports.VISION_PROFILE_VERSION = 9 -- 61
____exports.VISION_UNAVAILABLE_MESSAGE = "没有可用的视觉配置。请在 Agent 设置中填写当前配置的视觉模型，或保存受支持的官方 DeepSeek / AtomRouter deepseek-flash / GLM Coding Plan 配置。" -- 62
____exports.VISION_REQUEST_PROFILES = {deepseek = {options = {max_tokens = 4096, thinking = {type = "disabled"}}, headers = {}}, ["glm-coding-cn"] = {options = { -- 64
	max_tokens = 8192, -- 70
	thinking = {type = "enabled"}, -- 70
	reasoning_effort = "low", -- 70
	temperature = 0.1, -- 70
	top_p = 0.6 -- 70
}, headers = {"X-Title: 4.5V MCP Local", "Accept-Language: en-US,en"}}, custom = {options = {max_tokens = 4096}, headers = {}}} -- 70
return ____exports -- 70