-- [yue]: Script\Dev\RecentProjects.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local type <const> = type -- 2
local math <const> = math -- 2
local json <const> = json -- 2
local sanitize -- 4
sanitize = function(items) -- 4
	local result = { } -- 5
	if not ("table" == type(items)) then -- 6
		return result -- 6
	end -- 6
	local seen = { } -- 7
	for _index_0 = 1, #items do -- 8
		local item = items[_index_0] -- 8
		if #result >= 20 then -- 9
			break -- 9
		end -- 9
		if not ("table" == type(item)) then -- 10
			goto _continue_0 -- 10
		end -- 10
		local projectRoot, lastOpenedAt = item.projectRoot, item.lastOpenedAt -- 11
		if not ("string" == type(projectRoot) and projectRoot ~= "" and not seen[projectRoot]) then -- 12
			goto _continue_0 -- 12
		end -- 12
		seen[projectRoot] = true -- 13
		local timestamp -- 14
		if "number" == type(lastOpenedAt) then -- 14
			timestamp = math.floor(lastOpenedAt) -- 14
		else -- 14
			timestamp = 0 -- 14
		end -- 14
		result[#result + 1] = { -- 15
			projectRoot = projectRoot, -- 15
			lastOpenedAt = timestamp -- 15
		} -- 15
		::_continue_0:: -- 9
	end -- 8
	return result -- 16
end -- 4
_module_0["sanitize"] = sanitize -- 4
local parse -- 18
parse = function(raw) -- 18
	if not ("string" == type(raw) and raw ~= "") then -- 19
		return { } -- 19
	end -- 19
	local decoded = json.decode(raw) -- 20
	return sanitize(decoded) -- 21
end -- 18
_module_0["parse"] = parse -- 18
return _module_0 -- 1
