-- [ts]: FeedModel.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local ____exports = {} -- 1
local ____ProjectPinyin = require("Dev.Mobile.ProjectPinyin") -- 1
local projectPinyin = ____ProjectPinyin.projectPinyin -- 1
local function getProjectGroup(sortTitle) -- 37
	local initial = string.match(sortTitle, "^%s*([A-Za-z])") -- 38
	return initial == nil and "#" or string.upper(initial) -- 39
end -- 37
____exports.getFeedProjectGroup = function(title) return getProjectGroup(projectPinyin(title)) end -- 42
local function sortFeedProjectTitles(titles) -- 44
	local sorted = __TS__ArrayMap( -- 45
		titles, -- 45
		function(____, name, index) -- 45
			local title = string.lower(name) -- 46
			local pinyin = projectPinyin(title) -- 47
			local key = getProjectGroup(pinyin) -- 48
			return {index = index, key = key, title = title, sortTitle = key == "#" and title or pinyin} -- 49
		end -- 45
	) -- 45
	__TS__ArraySort( -- 51
		sorted, -- 51
		function(____, a, b) -- 51
			if a.key ~= b.key then -- 51
				if a.key == "#" then -- 51
					return 1 -- 53
				end -- 53
				if b.key == "#" then -- 53
					return -1 -- 54
				end -- 54
				return a.key < b.key and -1 or 1 -- 55
			end -- 55
			if a.sortTitle ~= b.sortTitle then -- 55
				return a.sortTitle < b.sortTitle and -1 or 1 -- 58
			end -- 58
			return a.title == b.title and a.index - b.index or (a.title < b.title and -1 or 1) -- 60
		end -- 51
	) -- 51
	local groups = {} -- 62
	for ____, ____value in ipairs(sorted) do -- 63
		local index = ____value.index -- 63
		local key = ____value.key -- 63
		local group = groups[#groups] -- 64
		if (group and group.key) ~= key then -- 64
			group = {key = key, indices = {}} -- 66
			groups[#groups + 1] = group -- 67
		end -- 67
		local ____group_indices_2 = group.indices -- 67
		____group_indices_2[#____group_indices_2 + 1] = index -- 69
	end -- 69
	return groups -- 71
end -- 44
____exports.groupFeedProjects = function(entries, cache) -- 74
	local titles = __TS__ArrayMap( -- 75
		entries, -- 75
		function(____, entry) return entry.title end -- 75
	) -- 75
	local previous = cache and cache.titles -- 76
	local order = cache and cache.order -- 77
	if order == nil or previous == nil or #previous ~= #titles or __TS__ArraySome( -- 77
		titles, -- 80
		function(____, title, index) return title ~= previous[index + 1] end -- 80
	) then -- 80
		order = sortFeedProjectTitles(titles) -- 81
		if cache ~= nil then -- 81
			cache.titles = titles -- 83
			cache.order = order -- 84
		end -- 84
	end -- 84
	return __TS__ArrayMap( -- 87
		order, -- 87
		function(____, group) return { -- 87
			key = group.key, -- 87
			entries = __TS__ArrayMap( -- 87
				group.indices, -- 87
				function(____, index) return entries[index + 1] end -- 87
			) -- 87
		} end -- 87
	) -- 87
end -- 74
____exports.normalizeFeedIndex = function(index, count) -- 90
	if count <= 0 then -- 90
		return 0 -- 91
	end -- 91
	return math.max( -- 92
		0, -- 92
		math.min( -- 92
			math.floor(index), -- 92
			count - 1 -- 92
		) -- 92
	) -- 92
end -- 90
--- Discovery is a circular feed; the local library retains bounded navigation.
____exports.nextFeedIndex = function(index, count, tab) -- 96
	if count <= 0 then -- 96
		return 0 -- 97
	end -- 97
	return tab == "discover" and (math.floor(index) % count + count) % count or ____exports.normalizeFeedIndex(index, count) -- 98
end -- 96
____exports.visibleFeedPages = function(index, count, tab) -- 101
	local pages = {} -- 102
	if count <= 0 then -- 102
		return pages -- 103
	end -- 103
	for ____, offset in ipairs({-1, 0, 1}) do -- 104
		local target = index + offset -- 105
		if tab == "discover" or target >= 0 and target < count then -- 105
			pages[#pages + 1] = { -- 107
				index = ____exports.nextFeedIndex(target, count, tab), -- 107
				offset = offset -- 107
			} -- 107
		end -- 107
	end -- 107
	return pages -- 110
end -- 101
function ____exports.resolveFeedLocation(____local, discover, target) -- 113
	if target then -- 113
		local preferred = target.kind == "discover" and discover or ____local -- 115
		local other = target.kind == "discover" and ____local or discover -- 116
		local function match(items) -- 117
			local index = target.fileName and __TS__ArrayFindIndex( -- 119
				items, -- 119
				function(____, item) return item.fileName == target.fileName end -- 119
			) or -1 -- 119
			if index < 0 and target.workDir then -- 119
				index = __TS__ArrayFindIndex( -- 120
					items, -- 120
					function(____, item) return item.workDir == target.workDir end -- 120
				) -- 120
			end -- 120
			if index < 0 then -- 120
				index = __TS__ArrayFindIndex( -- 121
					items, -- 121
					function(____, item) return item.id == target.id and item.kind == target.kind end -- 121
				) -- 121
			end -- 121
			return index -- 122
		end -- 117
		local index = match(preferred) -- 124
		if index >= 0 then -- 124
			return {tab = target.kind, index = index} -- 125
		end -- 125
		local alternate = match(other) -- 126
		if alternate >= 0 then -- 126
			return {tab = target.kind == "discover" and "local" or "discover", index = alternate} -- 127
		end -- 127
	end -- 127
	return {tab = #____local > 0 and "local" or "discover", index = 0} -- 129
end -- 113
____exports.getReusableCardIndices = function(index, count) -- 132
	if count <= 0 then -- 132
		return {} -- 133
	end -- 133
	local current = ____exports.normalizeFeedIndex(index, count) -- 134
	local result = {} -- 135
	if current > 0 then -- 135
		result[#result + 1] = current - 1 -- 136
	end -- 136
	result[#result + 1] = current -- 137
	if current + 1 < count then -- 137
		result[#result + 1] = current + 1 -- 138
	end -- 138
	return result -- 139
end -- 132
____exports.resolveFeedGesture = function(dx, dy, width, height, controlCaptured, velocityX) -- 142
	if controlCaptured == nil then -- 142
		controlCaptured = false -- 147
	end -- 147
	if velocityX == nil then -- 147
		velocityX = 0 -- 148
	end -- 148
	if controlCaptured then -- 148
		return "none" -- 150
	end -- 150
	local absX = math.abs(dx) -- 151
	local absY = math.abs(dy) -- 152
	if absX < 18 and absY < 18 then -- 152
		return "none" -- 153
	end -- 153
	if absX > absY * 1.2 then -- 153
		if dx > 40 and velocityX > 0.55 then -- 153
			return "remix" -- 155
		end -- 155
		if dx < -40 and velocityX < -0.55 then -- 155
			return "play" -- 156
		end -- 156
		if absX < math.min( -- 156
			96, -- 157
			math.max(64, width * 0.24) -- 157
		) then -- 157
			return "none" -- 157
		end -- 157
		return dx > 0 and "remix" or "play" -- 158
	end -- 158
	if absY < math.max(72, height * 0.14) then -- 158
		return "none" -- 160
	end -- 160
	return dy > 0 and "next" or "previous" -- 161
end -- 142
____exports.stableCoverColor = function(id) -- 164
	local hash = 17 -- 165
	do -- 165
		local i = 0 -- 166
		while i < #id do -- 166
			hash = (hash * 31 + __TS__StringCharCodeAt(id, i)) % 9973 -- 166
			i = i + 1 -- 166
		end -- 166
	end -- 166
	local palette = { -- 167
		4280954679, -- 167
		4281481526, -- 167
		4281543991, -- 167
		4282004529, -- 167
		4281481533, -- 167
		4282005307 -- 167
	} -- 167
	return palette[hash % #palette + 1] -- 168
end -- 164
____exports.getCoverScales = function(sourceWidth, sourceHeight, targetWidth, targetHeight) -- 171
	if sourceWidth <= 0 or sourceHeight <= 0 or targetWidth <= 0 or targetHeight <= 0 then -- 171
		return {contain = 1, cover = 1} -- 173
	end -- 173
	return { -- 175
		contain = math.min(targetWidth / sourceWidth, targetHeight / sourceHeight), -- 176
		cover = math.max(targetWidth / sourceWidth, targetHeight / sourceHeight) -- 177
	} -- 177
end -- 171
____exports.resolveDiscoverRefreshTab = function(currentTab, userSelectedTab, previousDiscoverCount, refreshedDiscoverCount, localCount) -- 181
	if localCount == nil then -- 181
		localCount = 0 -- 186
	end -- 186
	return not userSelectedTab and localCount == 0 and previousDiscoverCount == 0 and refreshedDiscoverCount > 0 and "discover" or currentTab -- 187
end -- 181
function ____exports.filterDiscoverGames(entries, tags) -- 191
	return __TS__ArrayFilter( -- 192
		entries, -- 192
		function(____, entry) return __TS__ArrayEvery( -- 192
			tags, -- 192
			function(____, tag) -- 192
				local ____opt_7 = entry.tags -- 192
				return (____opt_7 and __TS__ArrayIndexOf(entry.tags, tag) or -1) >= 0 -- 192
			end -- 192
		) end -- 192
	) -- 192
end -- 191
return ____exports -- 191