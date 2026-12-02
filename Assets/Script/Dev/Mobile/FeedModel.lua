-- [ts]: FeedModel.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt -- 1
local ____exports = {} -- 1
--- ASCII project names use A-Z; Chinese and every other leading character use #.
____exports.getFeedProjectGroup = function(title) -- 24
	local initial = (string.match(title, "^%s*([A-Za-z])")) -- 25
	return initial == nil and "#" or string.upper(initial) -- 26
end -- 24
____exports.groupFeedProjects = function(entries) -- 29
	local sorted = {table.unpack(entries)} -- 30
	__TS__ArraySort( -- 31
		sorted, -- 31
		function(____, a, b) -- 31
			local aGroup = ____exports.getFeedProjectGroup(a.title) -- 32
			local bGroup = ____exports.getFeedProjectGroup(b.title) -- 33
			if aGroup ~= bGroup then -- 33
				if aGroup == "#" then -- 33
					return 1 -- 35
				end -- 35
				if bGroup == "#" then -- 35
					return -1 -- 36
				end -- 36
				return aGroup < bGroup and -1 or 1 -- 37
			end -- 37
			local aTitle = string.lower(a.title) -- 39
			local bTitle = string.lower(b.title) -- 40
			return aTitle == bTitle and 0 or (aTitle < bTitle and -1 or 1) -- 41
		end -- 31
	) -- 31
	local groups = {} -- 43
	for ____, entry in ipairs(sorted) do -- 44
		local key = ____exports.getFeedProjectGroup(entry.title) -- 45
		local group = groups[#groups] -- 46
		if (group and group.key) ~= key then -- 46
			group = {key = key, entries = {}} -- 48
			groups[#groups + 1] = group -- 49
		end -- 49
		local ____group_entries_2 = group.entries -- 49
		____group_entries_2[#____group_entries_2 + 1] = entry -- 51
	end -- 51
	return groups -- 53
end -- 29
____exports.normalizeFeedIndex = function(index, count) -- 56
	if count <= 0 then -- 56
		return 0 -- 57
	end -- 57
	return math.max( -- 58
		0, -- 58
		math.min( -- 58
			math.floor(index), -- 58
			count - 1 -- 58
		) -- 58
	) -- 58
end -- 56
--- Discovery is a circular feed; the local library retains bounded navigation.
____exports.nextFeedIndex = function(index, count, tab) -- 62
	if count <= 0 then -- 62
		return 0 -- 63
	end -- 63
	return tab == "discover" and (math.floor(index) % count + count) % count or ____exports.normalizeFeedIndex(index, count) -- 64
end -- 62
____exports.visibleFeedPages = function(index, count, tab) -- 67
	local pages = {} -- 68
	if count <= 0 then -- 68
		return pages -- 69
	end -- 69
	for ____, offset in ipairs({-1, 0, 1}) do -- 70
		local target = index + offset -- 71
		if tab == "discover" or target >= 0 and target < count then -- 71
			pages[#pages + 1] = { -- 73
				index = ____exports.nextFeedIndex(target, count, tab), -- 73
				offset = offset -- 73
			} -- 73
		end -- 73
	end -- 73
	return pages -- 76
end -- 67
function ____exports.resolveFeedLocation(____local, discover, target) -- 79
	if target then -- 79
		local preferred = target.kind == "discover" and discover or ____local -- 81
		local other = target.kind == "discover" and ____local or discover -- 82
		local function match(items) -- 83
			local index = target.fileName and __TS__ArrayFindIndex( -- 85
				items, -- 85
				function(____, item) return item.fileName == target.fileName end -- 85
			) or -1 -- 85
			if index < 0 and target.workDir then -- 85
				index = __TS__ArrayFindIndex( -- 86
					items, -- 86
					function(____, item) return item.workDir == target.workDir end -- 86
				) -- 86
			end -- 86
			if index < 0 then -- 86
				index = __TS__ArrayFindIndex( -- 87
					items, -- 87
					function(____, item) return item.id == target.id and item.kind == target.kind end -- 87
				) -- 87
			end -- 87
			return index -- 88
		end -- 83
		local index = match(preferred) -- 90
		if index >= 0 then -- 90
			return {tab = target.kind, index = index} -- 91
		end -- 91
		local alternate = match(other) -- 92
		if alternate >= 0 then -- 92
			return {tab = target.kind == "discover" and "local" or "discover", index = alternate} -- 93
		end -- 93
	end -- 93
	return {tab = #____local > 0 and "local" or "discover", index = 0} -- 95
end -- 79
____exports.getReusableCardIndices = function(index, count) -- 98
	if count <= 0 then -- 98
		return {} -- 99
	end -- 99
	local current = ____exports.normalizeFeedIndex(index, count) -- 100
	local result = {} -- 101
	if current > 0 then -- 101
		result[#result + 1] = current - 1 -- 102
	end -- 102
	result[#result + 1] = current -- 103
	if current + 1 < count then -- 103
		result[#result + 1] = current + 1 -- 104
	end -- 104
	return result -- 105
end -- 98
____exports.resolveFeedGesture = function(dx, dy, width, height, controlCaptured, velocityX) -- 108
	if controlCaptured == nil then -- 108
		controlCaptured = false -- 113
	end -- 113
	if velocityX == nil then -- 113
		velocityX = 0 -- 114
	end -- 114
	if controlCaptured then -- 114
		return "none" -- 116
	end -- 116
	local absX = math.abs(dx) -- 117
	local absY = math.abs(dy) -- 118
	if absX < 18 and absY < 18 then -- 118
		return "none" -- 119
	end -- 119
	if absX > absY * 1.2 then -- 119
		if dx > 40 and velocityX > 0.55 then -- 119
			return "remix" -- 121
		end -- 121
		if dx < -40 and velocityX < -0.55 then -- 121
			return "play" -- 122
		end -- 122
		if absX < math.min( -- 122
			96, -- 123
			math.max(64, width * 0.24) -- 123
		) then -- 123
			return "none" -- 123
		end -- 123
		return dx > 0 and "remix" or "play" -- 124
	end -- 124
	if absY < math.max(72, height * 0.14) then -- 124
		return "none" -- 126
	end -- 126
	return dy > 0 and "next" or "previous" -- 127
end -- 108
____exports.stableCoverColor = function(id) -- 130
	local hash = 17 -- 131
	do -- 131
		local i = 0 -- 132
		while i < #id do -- 132
			hash = (hash * 31 + __TS__StringCharCodeAt(id, i)) % 9973 -- 132
			i = i + 1 -- 132
		end -- 132
	end -- 132
	local palette = { -- 133
		4280954679, -- 133
		4281481526, -- 133
		4281543991, -- 133
		4282004529, -- 133
		4281481533, -- 133
		4282005307 -- 133
	} -- 133
	return palette[hash % #palette + 1] -- 134
end -- 130
____exports.getCoverScales = function(sourceWidth, sourceHeight, targetWidth, targetHeight) -- 137
	if sourceWidth <= 0 or sourceHeight <= 0 or targetWidth <= 0 or targetHeight <= 0 then -- 137
		return {contain = 1, cover = 1} -- 139
	end -- 139
	return { -- 141
		contain = math.min(targetWidth / sourceWidth, targetHeight / sourceHeight), -- 142
		cover = math.max(targetWidth / sourceWidth, targetHeight / sourceHeight) -- 143
	} -- 143
end -- 137
____exports.resolveDiscoverRefreshTab = function(currentTab, userSelectedTab, previousDiscoverCount, refreshedDiscoverCount, localCount) -- 147
	if localCount == nil then -- 147
		localCount = 0 -- 152
	end -- 152
	return not userSelectedTab and localCount == 0 and previousDiscoverCount == 0 and refreshedDiscoverCount > 0 and "discover" or currentTab -- 153
end -- 147
return ____exports -- 147