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
	local workspace = Content.writablePath -- 11
	if not Content:isAbsolutePath(path) then -- 12
		path = Path(workspace, path) -- 12
	end -- 12
	path = Path:resolveWithin(path, workspace) -- 13
	if not (path ~= "" and Path:getExt(path) == "mp4" and Content:exist(path) and not Content:isdir(path)) then -- 14
		return { -- 14
			success = false, -- 14
			code = "invalid" -- 14
		} -- 14
	end -- 14
	local target = Path:replaceExt(path, "ogv") -- 15
	if not (Path:resolveWithin(target, workspace) == target) then -- 16
		return { -- 16
			success = false, -- 16
			code = "storage" -- 16
		} -- 16
	end -- 16
	if Content:exist(target) or converting[target] then -- 17
		return { -- 17
			success = false, -- 17
			code = "exists" -- 17
		} -- 17
	end -- 17
	converting[target] = true -- 18
	local handle = nil -- 19
	local temporary = nil -- 20
	local _ <close> = setmetatable({ }, { -- 21
		__close = function() -- 21
			if handle then -- 22
				Process:stop(handle, "kill-tree") -- 23
				Process:destroy(handle) -- 24
			end -- 22
			if temporary and Path:resolveWithin(temporary, workspace) == temporary and Content:exist(temporary) then -- 25
				Content:remove(temporary) -- 25
			end -- 25
			converting[target] = nil -- 26
		end -- 21
	}) -- 21
	local staging = target .. ".importing" -- 28
	if Path:resolveWithin(staging, workspace) ~= staging or Content:exist(staging) then -- 29
		return { -- 29
			success = false, -- 29
			code = "storage" -- 29
		} -- 29
	end -- 29
	temporary = staging -- 30
	handle = Process:spawn({ -- 32
		program = "ffmpeg", -- 32
		args = { -- 33
			"-nostdin", -- 33
			"-v", -- 33
			"error", -- 33
			"-n", -- 33
			"-i", -- 33
			path, -- 33
			"-map", -- 33
			"0:v:0", -- 33
			"-map", -- 33
			"0:a:0?", -- 33
			"-c:v", -- 33
			"libtheora", -- 33
			"-q:v", -- 33
			"7", -- 33
			"-pix_fmt", -- 33
			"yuv420p", -- 33
			"-c:a", -- 33
			"libvorbis", -- 33
			"-q:a", -- 33
			"4", -- 33
			"-f", -- 33
			"ogg", -- 33
			temporary -- 33
		} -- 33
	}) -- 31
	if not handle then -- 34
		return { -- 34
			success = false, -- 34
			code = "ffmpegMissing" -- 34
		} -- 34
	end -- 34
	Process:write(handle) -- 35
	local stdoutOffset, stderrOffset = 0, 0 -- 36
	local errors = "" -- 37
	local result = nil -- 38
	repeat -- 39
		result = Process:read(handle, stdoutOffset, stderrOffset) -- 40
		stdoutOffset, stderrOffset = result.stdoutOffset, result.stderrOffset -- 41
		errors = (errors .. result.stderr):sub(-8192) -- 42
		if result.running then -- 43
			sleep(0.1) -- 43
		end -- 43
	until not result.running -- 39
	Process:destroy(handle) -- 45
	handle = nil -- 46
	if (result.exit.stage and result.exit.stage ~= 0) or errors:find("Unknown encoder", 1, true) then -- 47
		return { -- 47
			success = false, -- 47
			code = "ffmpegMissing" -- 47
		} -- 47
	end -- 47
	if result.exit.exitCode ~= 0 then -- 48
		local _list_0 = { -- 49
			"Permission denied", -- 49
			"No space left on device", -- 49
			"Read-only file system", -- 49
			"Error opening output", -- 49
			"Error writing trailer", -- 49
			"Error writing packet" -- 49
		} -- 49
		for _index_0 = 1, #_list_0 do -- 49
			local message = _list_0[_index_0] -- 49
			if errors:find(message, 1, true) then -- 50
				return { -- 50
					success = false, -- 50
					code = "storage" -- 50
				} -- 50
			end -- 50
		end -- 49
		return { -- 51
			success = false, -- 51
			code = "decode" -- 51
		} -- 51
	end -- 48
	if Content:exist(target) then -- 52
		return { -- 52
			success = false, -- 52
			code = "exists" -- 52
		} -- 52
	end -- 52
	if not (Path:resolveWithin(temporary, workspace) == temporary and Path:resolveWithin(target, workspace) == target) then -- 53
		return { -- 53
			success = false, -- 53
			code = "storage" -- 53
		} -- 53
	end -- 53
	if not Content:move(temporary, target) then -- 54
		return { -- 54
			success = false, -- 54
			code = "storage" -- 54
		} -- 54
	end -- 54
	return { -- 55
		success = true, -- 55
		path = target -- 55
	} -- 55
end -- 8
return { -- 57
	convert = convert -- 57
} -- 57
