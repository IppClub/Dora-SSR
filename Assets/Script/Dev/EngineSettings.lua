-- [yue]: Script/Dev/EngineSettings.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local App <const> = App -- 2
local HttpServer <const> = HttpServer -- 2
local type <const> = type -- 2
local require <const> = require -- 2
local Size <const> = Size -- 2
local Content <const> = Content -- 2
local string <const> = string -- 2
local Path <const> = Path -- 2
local setmetatable <const> = setmetatable -- 2
local pcall <const> = pcall -- 2
local error <const> = error -- 2
local math <const> = math -- 2
local sleep <const> = sleep -- 2
local _anon_func_0 = function(body) -- 30
	local _val_0 = body.value -- 30
	return "en" == _val_0 or "zh-Hans" == _val_0 -- 30
end -- 30
local register -- 4
register = function(AgentStorage) -- 4
	local invalidArguments = { -- 5
		success = false, -- 5
		message = "invalid arguments" -- 5
	} -- 5
	do -- 7
		local isDesktop -- 8
		do -- 8
			local _val_0 = App.platform -- 8
			isDesktop = "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 8
		end -- 8
		local isEmbeddedDesktop -- 9
		isEmbeddedDesktop = function(body) -- 9
			return isDesktop and body.embedded == true -- 9
		end -- 9
		local windowPresets = { -- 11
			[4096] = 2160, -- 11
			[2560] = 1440, -- 12
			[1920] = 1080, -- 13
			[1280] = 720, -- 14
			[720] = 480, -- 15
			[640] = 480, -- 16
			[320] = 240 -- 17
		} -- 10
		HttpServer:post("/engine-settings", function(req) -- 19
			local body = req.body -- 20
			if not (type(body) == "table") then -- 21
				return invalidArguments -- 21
			end -- 21
			do -- 22
				local _exp_0 = body.action -- 22
				if "read" == _exp_0 then -- 23
					local result = { -- 24
						success = true, -- 24
						locale = App.locale -- 24
					} -- 24
					if isEmbeddedDesktop(body) then -- 25
						local width, height -- 26
						do -- 26
							local _obj_0 = App.visualSize -- 26
							width, height = _obj_0.width, _obj_0.height -- 26
						end -- 26
						result.window = { -- 27
							width = width, -- 27
							height = height, -- 27
							fullScreen = App.fullScreen, -- 27
							alwaysOnTop = App.alwaysOnTop -- 27
						} -- 27
					end -- 25
					return result -- 28
				elseif "locale" == _exp_0 then -- 29
					if not (_anon_func_0(body)) then -- 30
						return invalidArguments -- 30
					end -- 30
					App.locale = body.value -- 31
					return { -- 32
						success = true -- 32
					} -- 32
				elseif "alwaysOnTop" == _exp_0 or "fullScreen" == _exp_0 or "windowSize" == _exp_0 then -- 33
					if not isEmbeddedDesktop(body) then -- 34
						return { -- 34
							success = false, -- 34
							code = "UNSUPPORTED_PLATFORM" -- 34
						} -- 34
					end -- 34
					do -- 35
						local _exp_1 = body.action -- 35
						if "alwaysOnTop" == _exp_1 then -- 36
							if not (type(body.value) == "boolean") then -- 37
								return invalidArguments -- 37
							end -- 37
							local Entry = require("Script.Dev.Entry") -- 38
							App.alwaysOnTop = body.value -- 39
							Entry.getConfig().alwaysOnTop = body.value -- 40
						elseif "fullScreen" == _exp_1 then -- 41
							if not (type(body.value) == "boolean") then -- 42
								return invalidArguments -- 42
							end -- 42
							App.fullScreen = body.value -- 43
						elseif "windowSize" == _exp_1 then -- 44
							local width, height = body.width, body.height -- 45
							if not (type(width) == "number" and type(height) == "number" and windowPresets[width] == height) then -- 46
								return invalidArguments -- 46
							end -- 46
							local visualWidth = App.visualSize.width -- 47
							local ratio = visualWidth > 0 and App.winSize.width / visualWidth or 1 -- 48
							App.winSize = Size(width * ratio, height * ratio) -- 49
						end -- 35
					end -- 35
					return { -- 50
						success = true -- 50
					} -- 50
				elseif "openWorkspace" == _exp_0 then -- 51
					if not isEmbeddedDesktop(body) then -- 52
						return { -- 52
							success = false, -- 52
							code = "UNSUPPORTED_PLATFORM" -- 52
						} -- 52
					end -- 52
					local writablePath = Content.writablePath -- 53
					if not (Content:exist(writablePath) and Content:isdir(writablePath)) then -- 54
						return { -- 54
							success = false -- 54
						} -- 54
					end -- 54
					local target -- 55
					if App.platform == "Windows" then -- 55
						target = writablePath -- 55
					else -- 55
						target = "file://" .. writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 55
							return string.format("%%%02X", char:byte()) -- 55
						end) -- 55
					end -- 55
					App:openURL(target) -- 56
					return { -- 57
						success = true -- 57
					} -- 57
				end -- 22
			end -- 22
			return invalidArguments -- 19
		end) -- 19
	end -- 7
	HttpServer:post("/engine-settings/licenses", function() -- 59
		do -- 60
			local licenses = Content:load(Path(Content.assetPath, "LICENSES")) -- 60
			if licenses then -- 60
				return { -- 61
					success = true, -- 61
					licenses = licenses -- 61
				} -- 61
			end -- 60
		end -- 60
		return { -- 62
			success = false -- 62
		} -- 62
	end) -- 59
	do -- 64
		local agentStorageCleaning = false -- 65
		return HttpServer:postSchedule("/agent/storage/cleanup", function() -- 66
			if agentStorageCleaning then -- 67
				return { -- 67
					success = false, -- 67
					code = "BUSY" -- 67
				} -- 67
			end -- 67
			agentStorageCleaning = true -- 68
			local _ <close> = setmetatable({ }, { -- 69
				__close = function() -- 69
					agentStorageCleaning = false -- 69
				end -- 69
			}) -- 69
			local cleaned, failed = 0, 0 -- 70
			local ok = pcall(function() -- 71
				local result = AgentStorage.getStorageUsage() -- 72
				if not (result.success and result.usage.orphanHeavyData.success) then -- 73
					error("audit failed") -- 73
				end -- 73
				local budget = result.usage.orphanHeavyData.taskCount -- 74
				while budget > 0 do -- 75
					local batch = AgentStorage.cleanupOrphanHeavyDataBatch(math.min(4, budget)) -- 76
					if not batch.success then -- 77
						error("cleanup failed") -- 77
					end -- 77
					cleaned = cleaned + batch.cleanedTaskCount -- 78
					failed = failed + batch.failedTaskCount -- 79
					local attempted = batch.cleanedTaskCount + batch.failedTaskCount -- 80
					if attempted == 0 then -- 81
						break -- 81
					end -- 81
					budget = budget - attempted -- 82
					if budget > 0 then -- 83
						sleep() -- 83
					end -- 83
				end -- 75
			end) -- 71
			return { -- 84
				success = ok, -- 84
				cleaned = cleaned, -- 84
				failed = failed -- 84
			} -- 84
		end) -- 66
	end -- 64
end -- 4
_module_0["register"] = register -- 4
return _module_0 -- 1
