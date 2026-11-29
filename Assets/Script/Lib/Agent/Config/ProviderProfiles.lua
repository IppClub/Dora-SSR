-- [ts]: ProviderProfiles.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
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
function ____exports.useFastGlmToolDecision(model, options) -- 15
	local name = string.lower(model) -- 16
	return (__TS__StringIncludes(name, "glm-5.2") or __TS__StringIncludes(name, "glm-5.3")) and (type(options.reasoning_effort) ~= "string" or __TS__StringTrim(options.reasoning_effort) == "") -- 17
end -- 15
function ____exports.resolveOfficialDeepSeekKey(config) -- 21
	if config.studioGateway then -- 21
		return nil -- 22
	end -- 22
	local url = __TS__StringTrim(config.url) -- 23
	while __TS__StringEndsWith(url, "/") do -- 23
		url = string.sub(url, 1, -2) -- 24
	end -- 24
	if not __TS__ArrayIncludes(DEEPSEEK_CHAT_URLS, url) then -- 24
		return nil -- 25
	end -- 25
	local key = __TS__StringTrim(config.apiKey) -- 26
	local ____temp_0 -- 27
	if key == "" then -- 27
		____temp_0 = nil -- 27
	else -- 27
		____temp_0 = key -- 27
	end -- 27
	return ____temp_0 -- 27
end -- 21
function ____exports.isDefaultVisionModel(provider, model) -- 33
	return provider == "deepseek" and model == DEEPSEEK_FLASH or provider == "glm-coding-cn" and model == GLM_FLASH -- 34
end -- 33
____exports.FIXED_VISION_ROUTES = {{chatUrls = DEEPSEEK_CHAT_URLS, url = DEEPSEEK_COMPLETIONS, provider = "deepseek", model = DEEPSEEK_FLASH}, { -- 47
	chatUrls = {ATOMROUTER_COMPLETIONS}, -- 49
	url = ATOMROUTER_COMPLETIONS, -- 49
	provider = "deepseek", -- 49
	model = DEEPSEEK_FLASH, -- 49
	chatModel = DEEPSEEK_FLASH -- 49
}, {chatUrls = {GLM_CODING_COMPLETIONS}, url = GLM_CODING_COMPLETIONS, provider = "glm-coding-cn", model = GLM_FLASH}} -- 49
--- Increment when a fixed vision route or its request profile changes.
____exports.VISION_PROFILE_VERSION = 9 -- 54
____exports.VISION_UNAVAILABLE_MESSAGE = "没有可用的视觉配置。请在 Agent 设置中填写当前配置的视觉模型，或保存受支持的官方 DeepSeek / AtomRouter deepseek-flash / GLM Coding Plan 配置。" -- 55
____exports.VISION_REQUEST_PROFILES = {deepseek = {options = {max_tokens = 4096, thinking = {type = "disabled"}}, headers = {}}, ["glm-coding-cn"] = {options = { -- 57
	max_tokens = 8192, -- 63
	thinking = {type = "enabled"}, -- 63
	reasoning_effort = "low", -- 63
	temperature = 0.1, -- 63
	top_p = 0.6 -- 63
}, headers = {"X-Title: 4.5V MCP Local", "Accept-Language: en-US,en"}}, custom = {options = {max_tokens = 4096}, headers = {}}} -- 63
return ____exports -- 63