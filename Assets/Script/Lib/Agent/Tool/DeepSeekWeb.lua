-- [ts]: DeepSeekWeb.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Director = ____Dora.Director -- 2
local HttpClient = ____Dora.HttpClient -- 2
local once = ____Dora.once -- 2
local ____Utils = require("Agent.Utils") -- 3
local clipTextToTokenBudget = ____Utils.clipTextToTokenBudget -- 3
local safeJsonDecode = ____Utils.safeJsonDecode -- 3
local safeJsonEncode = ____Utils.safeJsonEncode -- 3
local getActiveLLMConfig = ____Utils.getActiveLLMConfig -- 3
local getLLMConfigRecords = ____Utils.getLLMConfigRecords -- 3
local ____NetworkSafety = require("Agent.Tool.NetworkSafety") -- 4
local isSafePublicHttpUrl = ____NetworkSafety.isSafePublicHttpUrl -- 4
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 5
local DEEPSEEK_WEB_TOOLS_URL = ____ProviderProfiles.DEEPSEEK_WEB_TOOLS_URL -- 5
local resolveOfficialDeepSeekKey = ____ProviderProfiles.resolveOfficialDeepSeekKey -- 5
____exports.WEB_REQUEST_TIMEOUT_SECONDS = 30 -- 7
local function findApiKey() -- 9
	local active = getActiveLLMConfig() -- 10
	local ____active_success_0 -- 11
	if active.success then -- 11
		____active_success_0 = resolveOfficialDeepSeekKey(active.config) -- 11
	else -- 11
		____active_success_0 = nil -- 11
	end -- 11
	local activeKey = ____active_success_0 -- 11
	if activeKey ~= nil then -- 11
		return activeKey -- 12
	end -- 12
	for ____, record in ipairs(getLLMConfigRecords()) do -- 13
		do -- 13
			if type(record.url) ~= "string" or type(record.api_key) ~= "string" then -- 13
				goto __continue4 -- 14
			end -- 14
			local key = resolveOfficialDeepSeekKey({url = record.url, apiKey = record.api_key}) -- 15
			if key ~= nil then -- 15
				return key -- 16
			end -- 16
		end -- 16
		::__continue4:: -- 16
	end -- 16
	return nil -- 18
end -- 9
local function request(apiKey, isCancelled, endpoint, payload) -- 21
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 21
		if isCancelled() then -- 21
			return ____awaiter_resolve(nil, nil) -- 21
		end -- 21
		local body = safeJsonEncode(payload) -- 25
		if body == nil then -- 25
			return ____awaiter_resolve(nil, nil) -- 25
		end -- 25
		local headers = {"Authorization: Bearer " .. apiKey, "Content-Type: application/json"} -- 27
		local start = App.runningTime -- 28
		local raw = __TS__Await(__TS__New( -- 29
			__TS__Promise, -- 29
			function(____, resolve) -- 29
				local requestId = 0 -- 30
				local finished = false -- 31
				local responseReady = false -- 32
				local response -- 33
				Director.systemScheduler:schedule(function() -- 34
					local cancelled = isCancelled() or App.runningTime - start >= ____exports.WEB_REQUEST_TIMEOUT_SECONDS -- 35
					if not cancelled and not responseReady then -- 35
						return false -- 36
					end -- 36
					finished = true -- 37
					if cancelled and requestId ~= 0 and not responseReady then -- 37
						HttpClient:cancel(requestId) -- 38
					end -- 38
					local ____resolve_2 = resolve -- 39
					local ____cancelled_1 -- 39
					if cancelled then -- 39
						____cancelled_1 = nil -- 39
					else -- 39
						____cancelled_1 = response -- 39
					end -- 39
					____resolve_2(nil, ____cancelled_1) -- 39
					return true -- 40
				end) -- 34
				Director.systemScheduler:schedule(once(function() -- 42
					if finished then -- 42
						return -- 43
					end -- 43
					if isCancelled() then -- 43
						responseReady = true -- 45
						return -- 46
					end -- 46
					requestId = HttpClient:post( -- 48
						(DEEPSEEK_WEB_TOOLS_URL .. "/") .. endpoint, -- 48
						headers, -- 48
						body, -- 48
						____exports.WEB_REQUEST_TIMEOUT_SECONDS, -- 48
						function(data) -- 48
							if finished then -- 48
								return -- 49
							end -- 49
							response = data -- 51
							responseReady = true -- 52
						end -- 48
					) -- 48
					if requestId == 0 then -- 48
						responseReady = true -- 54
					end -- 54
				end)) -- 42
			end -- 29
		)) -- 29
		if raw == nil or #raw > 2 * 1024 * 1024 then -- 29
			return ____awaiter_resolve(nil, nil) -- 29
		end -- 29
		local value = safeJsonDecode(raw) -- 58
		return ____awaiter_resolve( -- 58
			nil, -- 58
			type(value) == "table" and value or nil -- 59
		) -- 59
	end) -- 59
end -- 21
local function failure(message) -- 62
	return {success = false, message = message} -- 63
end -- 62
local unavailable = "No official DeepSeek API configuration found. Add a DeepSeek configuration with an API key in Agent settings." -- 66
function ____exports.searchWeb(input, limit, isCancelled) -- 68
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 68
		local apiKey = findApiKey() -- 69
		if apiKey == nil then -- 69
			return ____awaiter_resolve( -- 69
				nil, -- 69
				failure(unavailable) -- 70
			) -- 70
		end -- 70
		local query = type(input) == "string" and __TS__StringTrim(input) or "" -- 71
		local length = utf8.len(query) -- 72
		if length == nil or length < 1 or length > 128 then -- 72
			return ____awaiter_resolve( -- 72
				nil, -- 72
				failure("query must contain 1–128 characters") -- 73
			) -- 73
		end -- 73
		local ____limit_3 = limit -- 74
		if ____limit_3 == nil then -- 74
			____limit_3 = 5 -- 74
		end -- 74
		local count = ____limit_3 -- 74
		if type(count) ~= "number" or math.floor(count) ~= count or count < 1 or count > 10 then -- 74
			return ____awaiter_resolve( -- 74
				nil, -- 74
				failure("count must be between 1 and 10") -- 75
			) -- 75
		end -- 75
		local result = __TS__Await(request(apiKey, isCancelled, "search", {query = query, count = count})) -- 76
		if not result or not __TS__ArrayIsArray(result.results) then -- 76
			return ____awaiter_resolve( -- 76
				nil, -- 76
				failure("DeepSeek web search failed or returned an invalid response.") -- 77
			) -- 77
		end -- 77
		local results = __TS__ArrayMap( -- 78
			__TS__ArrayFilter( -- 78
				__TS__ArraySlice(result.results, 0, count), -- 78
				function(____, item) return type(item) == "table" and type(item.url) == "string" end -- 79
			), -- 79
			function(____, item) return { -- 80
				title = item.title, -- 81
				url = item.url, -- 82
				summary = type(item.summary) == "string" and clipTextToTokenBudget(item.summary, 350) or item.snippet, -- 83
				date = item.date, -- 84
				rerank_score = item.rerank_score -- 85
			} end -- 85
		) -- 85
		return ____awaiter_resolve(nil, {success = true, results = results}) -- 85
	end) -- 85
end -- 68
function ____exports.readWebPage(input, isCancelled) -- 90
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 90
		local apiKey = findApiKey() -- 91
		if apiKey == nil then -- 91
			return ____awaiter_resolve( -- 91
				nil, -- 91
				failure(unavailable) -- 92
			) -- 92
		end -- 92
		local url = type(input) == "string" and __TS__StringTrim(input) or "" -- 93
		local authority = string.match(url, "^[Hh][Tt][Tt][Pp][Ss]?://([^/?#]+)") -- 94
		if #url > 8192 or authority == nil or __TS__StringIncludes(authority, "@") or not isSafePublicHttpUrl(url) then -- 94
			return ____awaiter_resolve( -- 94
				nil, -- 94
				failure("url must be a public HTTP or HTTPS URL without credentials (up to 8192 bytes)") -- 96
			) -- 96
		end -- 96
		local result = __TS__Await(request(apiKey, isCancelled, "fetch", {url = url})) -- 98
		if not result or type(result.content) ~= "string" or result.content == "" then -- 98
			return ____awaiter_resolve( -- 98
				nil, -- 98
				failure("DeepSeek could not retrieve readable page content.") -- 100
			) -- 100
		end -- 100
		local content = clipTextToTokenBudget(result.content, 4000) -- 102
		return ____awaiter_resolve(nil, { -- 102
			success = true, -- 103
			url = url, -- 103
			title = result.title, -- 103
			content = content, -- 103
			truncated = content ~= result.content -- 103
		}) -- 103
	end) -- 103
end -- 90
return ____exports -- 90