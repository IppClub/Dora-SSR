-- [yue]: Script/Dev/VideoImport.yue
local _ENV = Dora -- 4
local converting = { } -- 6
local _anon_func_0 = function(App) -- 9
	local _val_0 = App.platform -- 9
	return "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 9
end -- 9
local convert -- 8
convert = function(path) -- 8
	if not (_anon_func_0(App)) then -- 9
		return { -- 9
			success = false, -- 9
			code = "unsupported" -- 9
		} -- 9
	end -- 9
	if not (type(path) == "string" and Path:getExt(path):lower() == "mp4") then -- 10
		return { -- 10
			success = false, -- 10
			code = "invalid" -- 10
		} -- 10
	end -- 10
	path = Content:getFullPath(path) -- 11
	if not (Content:exist(path) and not Content:isdir(path)) then -- 12
		return { -- 12
			success = false, -- 12
			code = "invalid" -- 12
		} -- 12
	end -- 12
	local target = Path:replaceExt(path, "ogv") -- 13
	if Content:exist(target) or converting[target] then -- 14
		return { -- 14
			success = false, -- 14
			code = "exists" -- 14
		} -- 14
	end -- 14
	converting[target] = true -- 15
	local handle = nil -- 16
	local temporary = nil -- 17
	local _ <close> = setmetatable({ }, { -- 18
		__close = function() -- 18
			if handle then -- 19
				Process:stop(handle, "kill-tree") -- 20
				Process:destroy(handle) -- 21
			end -- 19
			if temporary and Content:exist(temporary) then -- 22
				Content:remove(temporary) -- 22
			end -- 22
			converting[target] = nil -- 23
		end -- 18
	}) -- 18
	local staging = target .. ".importing" -- 25
	if Content:exist(staging) then -- 26
		return { -- 26
			success = false, -- 26
			code = "storage" -- 26
		} -- 26
	end -- 26
	temporary = staging -- 27
	handle = Process:spawn({ -- 29
		program = "ffmpeg", -- 29
		args = { -- 30
			"-nostdin", -- 30
			"-v", -- 30
			"error", -- 30
			"-n", -- 30
			"-i", -- 30
			path, -- 30
			"-map", -- 30
			"0:v:0", -- 30
			"-map", -- 30
			"0:a:0?", -- 30
			"-c:v", -- 30
			"libtheora", -- 30
			"-q:v", -- 30
			"7", -- 30
			"-pix_fmt", -- 30
			"yuv420p", -- 30
			"-c:a", -- 30
			"libvorbis", -- 30
			"-q:a", -- 30
			"4", -- 30
			"-f", -- 30
			"ogg", -- 30
			temporary -- 30
		} -- 30
	}) -- 28
	if not handle then -- 31
		return { -- 31
			success = false, -- 31
			code = "ffmpegMissing" -- 31
		} -- 31
	end -- 31
	Process:write(handle) -- 32
	local stdoutOffset, stderrOffset = 0, 0 -- 33
	local errors = "" -- 34
	local result = nil -- 35
	repeat -- 36
		result = Process:read(handle, stdoutOffset, stderrOffset) -- 37
		stdoutOffset, stderrOffset = result.stdoutOffset, result.stderrOffset -- 38
		errors = (errors .. result.stderr):sub(-8192) -- 39
		if result.running then -- 40
			sleep(0.1) -- 40
		end -- 40
	until not result.running -- 36
	Process:destroy(handle) -- 42
	handle = nil -- 43
	if (result.exit.stage and result.exit.stage ~= 0) or errors:find("Unknown encoder", 1, true) then -- 44
		return { -- 44
			success = false, -- 44
			code = "ffmpegMissing" -- 44
		} -- 44
	end -- 44
	if result.exit.exitCode ~= 0 then -- 45
		local _list_0 = { -- 46
			"Permission denied", -- 46
			"No space left on device", -- 46
			"Read-only file system", -- 46
			"Error opening output", -- 46
			"Error writing trailer", -- 46
			"Error writing packet" -- 46
		} -- 46
		for _index_0 = 1, #_list_0 do -- 46
			local message = _list_0[_index_0] -- 46
			if errors:find(message, 1, true) then -- 47
				return { -- 47
					success = false, -- 47
					code = "storage" -- 47
				} -- 47
			end -- 47
		end -- 46
		return { -- 48
			success = false, -- 48
			code = "decode" -- 48
		} -- 48
	end -- 45
	if Content:exist(target) then -- 49
		return { -- 49
			success = false, -- 49
			code = "exists" -- 49
		} -- 49
	end -- 49
	if not Content:move(temporary, target) then -- 50
		return { -- 50
			success = false, -- 50
			code = "storage" -- 50
		} -- 50
	end -- 50
	return { -- 51
		success = true, -- 51
		path = target -- 51
	} -- 51
end -- 8
return { -- 53
	convert = convert -- 53
} -- 53
