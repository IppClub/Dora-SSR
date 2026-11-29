-- [ts]: VisionBinding.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local ____exports = {} -- 1
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 3
local FIXED_VISION_ROUTES = ____ProviderProfiles.FIXED_VISION_ROUTES -- 3
local isDefaultVisionModel = ____ProviderProfiles.isDefaultVisionModel -- 3
do -- 3
	local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 5
	____exports.VISION_PROFILE_VERSION = ____ProviderProfiles.VISION_PROFILE_VERSION -- 5
	____exports.VISION_UNAVAILABLE_MESSAGE = ____ProviderProfiles.VISION_UNAVAILABLE_MESSAGE -- 5
end -- 5
--- Default routes stay fixed; an explicit model opts into the current configured endpoint.
function ____exports.resolveVisionBinding(config) -- 17
	if __TS__StringTrim(config.apiKey) == "" then -- 17
		return nil -- 18
	end -- 18
	if config.studioGateway == true then -- 18
		local vision = config.studioVision -- 20
		if not vision or config.apiKey ~= "studio-agent" then -- 20
			return nil -- 21
		end -- 21
		if not isDefaultVisionModel(vision.provider, vision.model) then -- 21
			return nil -- 22
		end -- 22
		local url = string.gsub( -- 23
			__TS__StringTrim(vision.url), -- 23
			"/+$", -- 23
			"" -- 23
		) -- 23
		if not __TS__StringStartsWith(url, "https://") or not __TS__StringIncludes(url, "/agent-host/") or not __TS__StringIncludes(url, "/vision/") then -- 23
			return nil -- 24
		end -- 24
		return { -- 25
			provider = vision.provider, -- 25
			model = vision.model, -- 25
			url = url, -- 25
			apiKey = config.apiKey, -- 25
			studioGateway = true -- 25
		} -- 25
	end -- 25
	local ____opt_0 = config.customOptions -- 25
	local configuredModel = ____opt_0 and ____opt_0.visionModel -- 27
	local customModel = type(configuredModel) == "string" and __TS__StringTrim(configuredModel) or "" -- 28
	local url = string.gsub( -- 29
		string.lower(__TS__StringTrim(config.url)), -- 29
		"/+$", -- 29
		"" -- 29
	) -- 29
	for ____, route in ipairs(FIXED_VISION_ROUTES) do -- 30
		do -- 30
			if not __TS__ArrayIncludes(route.chatUrls, url) then -- 30
				goto __continue8 -- 31
			end -- 31
			if route.chatModel ~= nil and (customModel ~= "" or config.model ~= route.chatModel) then -- 31
				goto __continue8 -- 32
			end -- 32
			return { -- 33
				provider = route.provider, -- 34
				model = customModel ~= "" and customModel or route.model, -- 35
				url = route.url, -- 36
				apiKey = config.apiKey, -- 37
				customModel = customModel ~= "" -- 38
			} -- 38
		end -- 38
		::__continue8:: -- 38
	end -- 38
	if customModel ~= "" and (__TS__StringStartsWith(url, "https://") or __TS__StringStartsWith(url, "http://")) then -- 38
		return { -- 42
			provider = "custom", -- 42
			model = customModel, -- 42
			url = __TS__StringTrim(config.url), -- 42
			apiKey = config.apiKey, -- 42
			customModel = true -- 42
		} -- 42
	end -- 42
	return nil -- 44
end -- 17
function ____exports.resolveTaskVisionBinding(config, getSavedConfigs) -- 47
	local current = ____exports.resolveVisionBinding(config) -- 48
	local ____opt_2 = config.customOptions -- 48
	local customModel = ____opt_2 and ____opt_2.visionModel -- 49
	if current or config.studioGateway or type(customModel) == "string" and __TS__StringTrim(customModel) ~= "" then -- 49
		return current -- 51
	end -- 51
	for ____, candidate in ipairs(getSavedConfigs()) do -- 53
		local binding = ____exports.resolveVisionBinding(candidate) -- 54
		if binding and binding.provider ~= "custom" then -- 54
			return binding -- 55
		end -- 55
	end -- 55
	return nil -- 57
end -- 47
return ____exports -- 47