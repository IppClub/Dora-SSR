-- [ts]: FeedModel.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt -- 1
local ____exports = {} -- 1
local ____ProjectPinyin = require("Dev.Mobile.ProjectPinyin") -- 1
local projectPinyin = ____ProjectPinyin.projectPinyin -- 1
local function getProjectGroup(sortTitle) -- 35
	local initial = string.match(sortTitle, "^%s*([A-Za-z])") -- 36
	return initial == nil and "#" or string.upper(initial) -- 37
end -- 35
____exports.getFeedProjectGroup = function(title) return getProjectGroup(projectPinyin(title)) end -- 40
local function sortFeedProjectTitles(titles) -- 42
	local sorted = __TS__ArrayMap( -- 43
		titles, -- 43
		function(____, name, index) -- 43
			local title = string.lower(name) -- 44
			local pinyin = projectPinyin(title) -- 45
			local key = getProjectGroup(pinyin) -- 46
			return {index = index, key = key, title = title, sortTitle = key == "#" and title or pinyin} -- 47
		end -- 43
	) -- 43
	__TS__ArraySort( -- 49
		sorted, -- 49
		function(____, a, b) -- 49
			if a.key ~= b.key then -- 49
				if a.key == "#" then -- 49
					return 1 -- 51
				end -- 51
				if b.key == "#" then -- 51
					return -1 -- 52
				end -- 52
				return a.key < b.key and -1 or 1 -- 53
			end -- 53
			if a.sortTitle ~= b.sortTitle then -- 53
				return a.sortTitle < b.sortTitle and -1 or 1 -- 56
			end -- 56
			return a.title == b.title and a.index - b.index or (a.title < b.title and -1 or 1) -- 58
		end -- 49
	) -- 49
	local groups = {} -- 60
	for ____, ____value in ipairs(sorted) do -- 61
		local index = ____value.index -- 61
		local key = ____value.key -- 61
		local group = groups[#groups] -- 62
		if (group and group.key) ~= key then -- 62
			group = {key = key, indices = {}} -- 64
			groups[#groups + 1] = group -- 65
		end -- 65
		local ____group_indices_2 = group.indices -- 65
		____group_indices_2[#____group_indices_2 + 1] = index -- 67
	end -- 67
	return groups -- 69
end -- 42
____exports.groupFeedProjects = function(entries, cache) -- 72
	local titles = __TS__ArrayMap( -- 73
		entries, -- 73
		function(____, entry) return entry.title end -- 73
	) -- 73
	local previous = cache and cache.titles -- 74
	local order = cache and cache.order -- 75
	if order == nil or previous == nil or #previous ~= #titles or __TS__ArraySome( -- 75
		titles, -- 78
		function(____, title, index) return title ~= previous[index + 1] end -- 78
	) then -- 78
		order = sortFeedProjectTitles(titles) -- 79
		if cache ~= nil then -- 79
			cache.titles = titles -- 81
			cache.order = order -- 82
		end -- 82
	end -- 82
	return __TS__ArrayMap( -- 85
		order, -- 85
		function(____, group) return { -- 85
			key = group.key, -- 85
			entries = __TS__ArrayMap( -- 85
				group.indices, -- 85
				function(____, index) return entries[index + 1] end -- 85
			) -- 85
		} end -- 85
	) -- 85
end -- 72
____exports.normalizeFeedIndex = function(index, count) -- 88
	if count <= 0 then -- 88
		return 0 -- 89
	end -- 89
	return math.max( -- 90
		0, -- 90
		math.min( -- 90
			math.floor(index), -- 90
			count - 1 -- 90
		) -- 90
	) -- 90
end -- 88
--- Discovery is a circular feed; the local library retains bounded navigation.
____exports.nextFeedIndex = function(index, count, tab) -- 94
	if count <= 0 then -- 94
		return 0 -- 95
	end -- 95
	return tab == "discover" and (math.floor(index) % count + count) % count or ____exports.normalizeFeedIndex(index, count) -- 96
end -- 94
____exports.visibleFeedPages = function(index, count, tab) -- 99
	local pages = {} -- 100
	if count <= 0 then -- 100
		return pages -- 101
	end -- 101
	for ____, offset in ipairs({-1, 0, 1}) do -- 102
		local target = index + offset -- 103
		if tab == "discover" or target >= 0 and target < count then -- 103
			pages[#pages + 1] = { -- 105
				index = ____exports.nextFeedIndex(target, count, tab), -- 105
				offset = offset -- 105
			} -- 105
		end -- 105
	end -- 105
	return pages -- 108
end -- 99
function ____exports.resolveFeedLocation(____local, discover, target) -- 111
	if target then -- 111
		local preferred = target.kind == "discover" and discover or ____local -- 113
		local other = target.kind == "discover" and ____local or discover -- 114
		local function match(items) -- 115
			local index = target.fileName and __TS__ArrayFindIndex( -- 117
				items, -- 117
				function(____, item) return item.fileName == target.fileName end -- 117
			) or -1 -- 117
			if index < 0 and target.workDir then -- 117
				index = __TS__ArrayFindIndex( -- 118
					items, -- 118
					function(____, item) return item.workDir == target.workDir end -- 118
				) -- 118
			end -- 118
			if index < 0 then -- 118
				index = __TS__ArrayFindIndex( -- 119
					items, -- 119
					function(____, item) return item.id == target.id and item.kind == target.kind end -- 119
				) -- 119
			end -- 119
			return index -- 120
		end -- 115
		local index = match(preferred) -- 122
		if index >= 0 then -- 122
			return {tab = target.kind, index = index} -- 123
		end -- 123
		local alternate = match(other) -- 124
		if alternate >= 0 then -- 124
			return {tab = target.kind == "discover" and "local" or "discover", index = alternate} -- 125
		end -- 125
	end -- 125
	return {tab = #____local > 0 and "local" or "discover", index = 0} -- 127
end -- 111
____exports.getReusableCardIndices = function(index, count) -- 130
	if count <= 0 then -- 130
		return {} -- 131
	end -- 131
	local current = ____exports.normalizeFeedIndex(index, count) -- 132
	local result = {} -- 133
	if current > 0 then -- 133
		result[#result + 1] = current - 1 -- 134
	end -- 134
	result[#result + 1] = current -- 135
	if current + 1 < count then -- 135
		result[#result + 1] = current + 1 -- 136
	end -- 136
	return result -- 137
end -- 130
____exports.resolveFeedGesture = function(dx, dy, width, height, controlCaptured, velocityX) -- 140
	if controlCaptured == nil then -- 140
		controlCaptured = false -- 145
	end -- 145
	if velocityX == nil then -- 145
		velocityX = 0 -- 146
	end -- 146
	if controlCaptured then -- 146
		return "none" -- 148
	end -- 148
	local absX = math.abs(dx) -- 149
	local absY = math.abs(dy) -- 150
	if absX < 18 and absY < 18 then -- 150
		return "none" -- 151
	end -- 151
	if absX > absY * 1.2 then -- 151
		if dx > 40 and velocityX > 0.55 then -- 151
			return "remix" -- 153
		end -- 153
		if dx < -40 and velocityX < -0.55 then -- 153
			return "play" -- 154
		end -- 154
		if absX < math.min( -- 154
			96, -- 155
			math.max(64, width * 0.24) -- 155
		) then -- 155
			return "none" -- 155
		end -- 155
		return dx > 0 and "remix" or "play" -- 156
	end -- 156
	if absY < math.max(72, height * 0.14) then -- 156
		return "none" -- 158
	end -- 158
	return dy > 0 and "next" or "previous" -- 159
end -- 140
____exports.stableCoverColor = function(id) -- 162
	local hash = 17 -- 163
	do -- 163
		local i = 0 -- 164
		while i < #id do -- 164
			hash = (hash * 31 + __TS__StringCharCodeAt(id, i)) % 9973 -- 164
			i = i + 1 -- 164
		end -- 164
	end -- 164
	local palette = { -- 165
		4280954679, -- 165
		4281481526, -- 165
		4281543991, -- 165
		4282004529, -- 165
		4281481533, -- 165
		4282005307 -- 165
	} -- 165
	return palette[hash % #palette + 1] -- 166
end -- 162
____exports.getCoverScales = function(sourceWidth, sourceHeight, targetWidth, targetHeight) -- 169
	if sourceWidth <= 0 or sourceHeight <= 0 or targetWidth <= 0 or targetHeight <= 0 then -- 169
		return {contain = 1, cover = 1} -- 171
	end -- 171
	return { -- 173
		contain = math.min(targetWidth / sourceWidth, targetHeight / sourceHeight), -- 174
		cover = math.max(targetWidth / sourceWidth, targetHeight / sourceHeight) -- 175
	} -- 175
end -- 169
____exports.resolveDiscoverRefreshTab = function(currentTab, userSelectedTab, previousDiscoverCount, refreshedDiscoverCount, localCount) -- 179
	if localCount == nil then -- 179
		localCount = 0 -- 184
	end -- 184
	return not userSelectedTab and localCount == 0 and previousDiscoverCount == 0 and refreshedDiscoverCount > 0 and "discover" or currentTab -- 185
end -- 179
return ____exports -- 179