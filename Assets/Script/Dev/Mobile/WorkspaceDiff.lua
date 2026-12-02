-- [ts]: WorkspaceDiff.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayReverse = ____lualib.__TS__ArrayReverse -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local ____exports = {} -- 1
local function splitLines(source) -- 14
	if source == "" then -- 14
		return {} -- 15
	end -- 15
	local lines = __TS__StringSplit(source, "\n") -- 16
	if lines[#lines] == "" then -- 16
		table.remove(lines) -- 17
	end -- 17
	do -- 17
		local i = 0 -- 18
		while i < #lines do -- 18
			if i < #lines - 1 or string.sub(source, -1) == "\n" then -- 18
				local ____lines_0, ____temp_1 = lines, i + 1 -- 18
				____lines_0[____temp_1] = ____lines_0[____temp_1] .. "\n" -- 20
			end -- 20
			i = i + 1 -- 18
		end -- 18
	end -- 18
	return lines -- 22
end -- 14
local function diffMiddle(before, after) -- 27
	if #before == 0 then -- 27
		return __TS__ArrayMap( -- 28
			after, -- 28
			function(____, text) return {kind = "add", text = text} end -- 28
		) -- 28
	end -- 28
	if #after == 0 then -- 28
		return __TS__ArrayMap( -- 29
			before, -- 29
			function(____, text) return {kind = "delete", text = text} end -- 29
		) -- 29
	end -- 29
	local history = {} -- 30
	local previous = {[1] = 0} -- 31
	local maxDistance = math.min(256, #before + #after) -- 32
	do -- 32
		local distance = 0 -- 33
		while distance <= maxDistance do -- 33
			local frontier = {} -- 34
			do -- 34
				local diagonal = -distance -- 35
				while diagonal <= distance do -- 35
					local insertion = diagonal == -distance or diagonal ~= distance and previous[diagonal - 1] < previous[diagonal + 1] -- 36
					local x = insertion and previous[diagonal + 1] or previous[diagonal - 1] + 1 -- 37
					local y = x - diagonal -- 38
					while x < #before and y < #after and before[x + 1] == after[y + 1] do -- 38
						x = x + 1 -- 40
						y = y + 1 -- 41
					end -- 41
					frontier[diagonal] = x -- 43
					if x == #before and y == #after then -- 43
						local result = {} -- 45
						do -- 45
							local step = distance -- 46
							while step > 0 do -- 46
								local last = history[step] -- 47
								local current = x - y -- 48
								local add = current == -step or current ~= step and last[current - 1] < last[current + 1] -- 49
								local from = current + (add and 1 or -1) -- 50
								local startX = last[from] -- 51
								local startY = startX - from -- 52
								while x > startX and y > startY do -- 52
									local ____before_2 = before -- 54
									x = x - 1 -- 54
									result[#result + 1] = {kind = "context", text = ____before_2[x + 1]} -- 54
									y = y - 1 -- 55
								end -- 55
								if add then -- 55
									local ____after_3 = after -- 57
									y = y - 1 -- 57
									result[#result + 1] = {kind = "add", text = ____after_3[y + 1]} -- 57
								else -- 57
									local ____before_4 = before -- 58
									x = x - 1 -- 58
									result[#result + 1] = {kind = "delete", text = ____before_4[x + 1]} -- 58
								end -- 58
								step = step - 1 -- 46
							end -- 46
						end -- 46
						while x > 0 do -- 46
							local ____before_5 = before -- 60
							x = x - 1 -- 60
							result[#result + 1] = {kind = "context", text = ____before_5[x + 1]} -- 60
						end -- 60
						return __TS__ArrayReverse(result) -- 61
					end -- 61
					diagonal = diagonal + 2 -- 35
				end -- 35
			end -- 35
			history[#history + 1] = frontier -- 64
			previous = frontier -- 65
			distance = distance + 1 -- 33
		end -- 33
	end -- 33
end -- 27
function ____exports.buildWorkspaceDiff(beforeText, afterText) -- 69
	if beforeText == afterText then -- 69
		return {} -- 70
	end -- 70
	if #beforeText + #afterText > 256 * 1024 or (string.find(beforeText, "\0", 1, true)) ~= nil or (string.find(afterText, "\0", 1, true)) ~= nil or (utf8.len(beforeText)) == nil or (utf8.len(afterText)) == nil then -- 70
		return nil -- 74
	end -- 74
	local before = splitLines(beforeText) -- 75
	local after = splitLines(afterText) -- 76
	if #before + #after > 12000 then -- 76
		return nil -- 77
	end -- 77
	local context = 3 -- 78
	local prefix = 0 -- 79
	while prefix < #before and prefix < #after and before[prefix + 1] == after[prefix + 1] do -- 79
		prefix = prefix + 1 -- 80
	end -- 80
	local suffix = 0 -- 81
	while suffix < #before - prefix and suffix < #after - prefix and before[#before - 1 - suffix + 1] == after[#after - 1 - suffix + 1] do -- 81
		suffix = suffix + 1 -- 83
	end -- 83
	local middle = diffMiddle( -- 84
		__TS__ArraySlice(before, prefix, #before - suffix), -- 84
		__TS__ArraySlice(after, prefix, #after - suffix) -- 84
	) -- 84
	if not middle then -- 84
		return nil -- 85
	end -- 85
	local start = math.max(0, prefix - context) -- 86
	local lines = __TS__ArrayMap( -- 87
		__TS__ArraySlice(before, start, prefix), -- 87
		function(____, text) return {kind = "context", text = text} end -- 87
	) -- 87
	for ____, line in ipairs(middle) do -- 88
		lines[#lines + 1] = line -- 88
	end -- 88
	do -- 88
		local i = #before - suffix -- 89
		while i < math.min(#before, #before - suffix + context) do -- 89
			lines[#lines + 1] = {kind = "context", text = before[i + 1]} -- 90
			i = i + 1 -- 89
		end -- 89
	end -- 89
	local ranges = {} -- 93
	do -- 93
		local i = 0 -- 94
		while i < #lines do -- 94
			do -- 94
				if lines[i + 1].kind == "context" then -- 94
					goto __continue38 -- 95
				end -- 95
				local first = math.max(0, i - context) -- 96
				local ____end = math.min(#lines, i + context + 1) -- 97
				local previous = ranges[#ranges] -- 98
				if previous ~= nil and first <= previous["end"] then -- 98
					previous["end"] = ____end -- 99
				else -- 99
					ranges[#ranges + 1] = {start = first, ["end"] = ____end} -- 100
				end -- 100
			end -- 100
			::__continue38:: -- 100
			i = i + 1 -- 94
		end -- 94
	end -- 94
	local hunks = {} -- 102
	local cursor = 0 -- 103
	local oldLine = start + 1 -- 103
	local newLine = start + 1 -- 103
	for ____, range in ipairs(ranges) do -- 104
		while cursor < range.start do -- 104
			oldLine = oldLine + 1 -- 106
			newLine = newLine + 1 -- 107
			cursor = cursor + 1 -- 108
		end -- 108
		local firstOld = oldLine -- 110
		local firstNew = newLine -- 110
		local group = __TS__ArraySlice(lines, range.start, range["end"]) -- 111
		for ____, line in ipairs(group) do -- 112
			if line.kind ~= "add" then -- 112
				oldLine = oldLine + 1 -- 113
			end -- 113
			if line.kind ~= "delete" then -- 113
				newLine = newLine + 1 -- 114
			end -- 114
		end -- 114
		local oldCount = oldLine - firstOld -- 116
		local newCount = newLine - firstNew -- 116
		hunks[#hunks + 1] = { -- 117
			oldStart = oldCount > 0 and firstOld or firstOld - 1, -- 117
			newStart = newCount > 0 and firstNew or firstNew - 1, -- 117
			oldCount = oldCount, -- 118
			newCount = newCount, -- 118
			lines = group -- 118
		} -- 118
		cursor = range["end"] -- 119
	end -- 119
	return hunks -- 121
end -- 69
return ____exports -- 69