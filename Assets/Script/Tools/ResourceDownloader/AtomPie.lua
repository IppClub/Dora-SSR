-- [ts]: AtomPie.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local HttpClient = ____Dora.HttpClient -- 2
local json = ____Dora.json -- 2
local Path = ____Dora.Path -- 2
____exports.ATOMPIE_URL = "https://atompie.osgame.org" -- 4
____exports.ATOMPIE_PAGE_SIZE = 12 -- 5
____exports.atomPieSections = { -- 6
	{type = "game", zh = "游戏", en = "Games"}, -- 7
	{type = "audio", zh = "音频", en = "Audio"}, -- 8
	{type = "plan", zh = "策划", en = "Design"}, -- 9
	{type = "art", zh = "美术", en = "Art"}, -- 10
	{type = "dora", zh = "插件", en = "Plugins"} -- 11
} -- 11
local function isRecord(value) -- 39
	return type(value) == "table" and value ~= nil and not __TS__ArrayIsArray(value) -- 40
end -- 39
local function text(value) -- 41
	return type(value) == "string" and value or "" -- 41
end -- 41
____exports.atomPieHttpUrl = function(value) -- 43
	if type(value) ~= "string" then -- 43
		return nil -- 44
	end -- 44
	if __TS__StringStartsWith(value, "/") and not __TS__StringStartsWith(value, "//") then -- 44
		return ____exports.ATOMPIE_URL .. value -- 45
	end -- 45
	if __TS__StringStartsWith(value, "https://") or __TS__StringStartsWith(value, "http://") then -- 45
		return value -- 46
	end -- 46
	return nil -- 47
end -- 43
____exports.atomPieAssetUrl = function(id) return (____exports.ATOMPIE_URL .. "/assets/") .. tostring(id) end -- 50
local function encodeQuery(value) -- 52
	local encoded = string.gsub( -- 53
		value, -- 53
		"[^%w%-_%.~]", -- 53
		function(character) return string.format( -- 53
			"%%%02X", -- 54
			string.byte(character) -- 54
		) end -- 54
	) -- 54
	return encoded -- 55
end -- 52
____exports.atomPieListUrl = function(____type, activity, query, page) -- 58
	local url = (((((____exports.ATOMPIE_URL .. "/api/v1/assets/?asset_type=") .. encodeQuery(____type)) .. "&page=") .. tostring(page + 1)) .. "&page_size=") .. tostring(____exports.ATOMPIE_PAGE_SIZE) -- 59
	if activity then -- 59
		url = url .. "&activity=" .. encodeQuery(activity) -- 60
	end -- 60
	if __TS__StringTrim(query) ~= "" then -- 60
		url = url .. "&q=" .. encodeQuery(__TS__StringTrim(query)) -- 61
	end -- 61
	return url -- 62
end -- 58
local function request(url, callback) -- 65
	local requestId = HttpClient:get( -- 66
		url, -- 66
		20, -- 66
		function(body) -- 66
			if body == nil then -- 66
				callback(nil, "AtomPie request failed") -- 68
				return -- 69
			end -- 69
			local response, ____error = json.decode(body) -- 71
			if ____error ~= nil or not isRecord(response) or response.code ~= 200 then -- 71
				local message = isRecord(response) and text(response.message) or "" -- 73
				callback(nil, message ~= "" and message or "Invalid AtomPie response") -- 74
				return -- 75
			end -- 75
			callback(response.data) -- 77
		end -- 66
	) -- 66
	if requestId == 0 then -- 66
		callback(nil, "Could not start AtomPie request") -- 79
	end -- 79
	return requestId -- 80
end -- 65
____exports.fetchAtomPieActivities = function(callback) return request( -- 83
	____exports.ATOMPIE_URL .. "/api/v1/activities", -- 83
	function(data, ____error) -- 84
		if not __TS__ArrayIsArray(data) then -- 84
			callback(nil, ____error or "Invalid AtomPie activities") -- 86
			return -- 87
		end -- 87
		local activities = {} -- 89
		for ____, activity in ipairs(data) do -- 90
			if isRecord(activity) and text(activity.slug) ~= "" and text(activity.name) ~= "" then -- 90
				activities[#activities + 1] = { -- 92
					slug = text(activity.slug), -- 92
					name = text(activity.name) -- 92
				} -- 92
			end -- 92
		end -- 92
		callback(activities) -- 95
	end -- 84
) end -- 84
local function bannerPath(id, url) -- 98
	local hash = 0 -- 99
	do -- 99
		local index = 1 -- 100
		while index <= string.len(url) do -- 100
			hash = (hash * 31 + string.byte(url, index)) % 2147483647 -- 100
			index = index + 1 -- 100
		end -- 100
	end -- 100
	return Path( -- 101
		Content.appPath, -- 101
		".cache", -- 101
		"atompie", -- 101
		((tostring(id) .. "-") .. tostring(hash)) .. ".webp" -- 101
	) -- 101
end -- 98
____exports.fetchAtomPiePage = function(____type, activity, query, page, callback) return request( -- 104
	____exports.atomPieListUrl(____type, activity, query, page), -- 107
	function(data, ____error) -- 107
		if not isRecord(data) or not __TS__ArrayIsArray(data.items) or type(data.page) ~= "number" or data.page < 1 or type(data.total_pages) ~= "number" or data.total_pages < 0 or type(data.total) ~= "number" or data.total < 0 then -- 107
			callback(nil, ____error or "Invalid AtomPie resource list") -- 112
			return -- 113
		end -- 113
		local items = {} -- 115
		for ____, item in ipairs(data.items) do -- 116
			do -- 116
				if not isRecord(item) or type(item.id) ~= "number" or text(item.title) == "" then -- 116
					goto __continue31 -- 117
				end -- 117
				local bannerUrl = ____exports.atomPieHttpUrl(item.cover_thumbnail_url) or ____exports.atomPieHttpUrl(item.cover_image) or ____exports.atomPieHttpUrl(item.cover_original_url) -- 118
				local author = isRecord(item.display_author) and text(item.display_author.name) or (isRecord(item.owner) and text(item.owner.full_name) or text(item.author_name)) -- 119
				items[#items + 1] = { -- 121
					id = item.id, -- 122
					title = text(item.title), -- 123
					description = text(item.short_description), -- 124
					author = author, -- 125
					version = text(item.version), -- 126
					activity = isRecord(item.activity_tag) and text(item.activity_tag.name) or "", -- 127
					repositoryUrl = ____exports.atomPieHttpUrl(item.repository_url), -- 128
					bannerUrl = bannerUrl, -- 129
					bannerPath = bannerUrl and bannerPath(item.id, bannerUrl) or nil -- 130
				} -- 130
			end -- 130
			::__continue31:: -- 130
		end -- 130
		callback({ -- 133
			items = items, -- 133
			page = data.page - 1, -- 133
			pageCount = math.max(1, data.total_pages), -- 133
			total = data.total -- 133
		}) -- 133
	end -- 107
) end -- 107
____exports.downloadAtomPieBanner = function(asset, isCanceled) -- 136
	if not asset.bannerUrl or not asset.bannerPath then -- 136
		return false -- 137
	end -- 137
	if Content:exist(asset.bannerPath) then -- 137
		return true -- 138
	end -- 138
	Content:mkdir(Path:getPath(asset.bannerPath)) -- 139
	local success = HttpClient:downloadAsync( -- 140
		asset.bannerUrl, -- 140
		asset.bannerPath, -- 140
		20, -- 140
		function(current, total) return isCanceled() or current > 4 * 1024 * 1024 or total > 4 * 1024 * 1024 end -- 141
	) -- 141
	if not success and Content:exist(asset.bannerPath) then -- 141
		Content:remove(asset.bannerPath) -- 142
	end -- 142
	return success -- 143
end -- 136
return ____exports -- 136