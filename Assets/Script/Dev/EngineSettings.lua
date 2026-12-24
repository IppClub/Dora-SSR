-- [yue]: Script/Dev/EngineSettings.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local App <const> = App -- 2
local package <const> = package -- 2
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
local _anon_func_0 = function(body) -- 34
	local _val_0 = body.value -- 34
	return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 34
end -- 34
local _anon_func_1 = function(body) -- 37
	local _val_0 = body.value -- 37
	return "en" == _val_0 or "zh-Hans" == _val_0 -- 37
end -- 37
local register -- 4
register = function(AgentStorage) -- 4
	local invalidArguments = { -- 5
		success = false, -- 5
		message = "invalid arguments" -- 5
	} -- 5
	do -- 7
		local renderer = App.platform == "Windows" and package and package.loaded["dora.windows_renderer"] -- 8
		local isDesktop -- 9
		do -- 9
			local _val_0 = App.platform -- 9
			isDesktop = "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 9
		end -- 9
		local isEmbeddedDesktop -- 10
		isEmbeddedDesktop = function(body) -- 10
			return isDesktop and body.embedded == true -- 10
		end -- 10
		local windowPresets = { -- 12
			[4096] = 2160, -- 12
			[2560] = 1440, -- 13
			[1920] = 1080, -- 14
			[1280] = 720, -- 15
			[720] = 480, -- 16
			[640] = 480, -- 17
			[320] = 240 -- 18
		} -- 11
		HttpServer:post("/engine-settings", function(req) -- 20
			local body = req.body -- 21
			if not (type(body) == "table") then -- 22
				return invalidArguments -- 22
			end -- 22
			do -- 23
				local _exp_0 = body.action -- 23
				if "read" == _exp_0 then -- 24
					local result = { -- 25
						success = true, -- 25
						locale = App.locale -- 25
					} -- 25
					if isEmbeddedDesktop(body) then -- 26
						local width, height -- 27
						do -- 27
							local _obj_0 = App.visualSize -- 27
							width, height = _obj_0.width, _obj_0.height -- 27
						end -- 27
						result.window = { -- 28
							width = width, -- 28
							height = height, -- 28
							fullScreen = App.fullScreen, -- 28
							alwaysOnTop = App.alwaysOnTop -- 28
						} -- 28
						if renderer then -- 29
							result.window.renderer, result.window.activeRenderer = renderer() -- 30
						end -- 29
					end -- 26
					return result -- 31
				elseif "renderer" == _exp_0 then -- 32
					if not (renderer and isEmbeddedDesktop(body)) then -- 33
						return { -- 33
							success = false, -- 33
							code = "UNSUPPORTED_PLATFORM" -- 33
						} -- 33
					end -- 33
					if not (_anon_func_0(body)) then -- 34
						return invalidArguments -- 34
					end -- 34
					return { -- 35
						success = renderer(body.value) -- 35
					} -- 35
				elseif "locale" == _exp_0 then -- 36
					if not (_anon_func_1(body)) then -- 37
						return invalidArguments -- 37
					end -- 37
					App.locale = body.value -- 38
					return { -- 39
						success = true -- 39
					} -- 39
				elseif "alwaysOnTop" == _exp_0 or "fullScreen" == _exp_0 or "windowSize" == _exp_0 then -- 40
					if not isEmbeddedDesktop(body) then -- 41
						return { -- 41
							success = false, -- 41
							code = "UNSUPPORTED_PLATFORM" -- 41
						} -- 41
					end -- 41
					do -- 42
						local _exp_1 = body.action -- 42
						if "alwaysOnTop" == _exp_1 then -- 43
							if not (type(body.value) == "boolean") then -- 44
								return invalidArguments -- 44
							end -- 44
							local Entry = require("Script.Dev.Entry") -- 45
							App.alwaysOnTop = body.value -- 46
							Entry.getConfig().alwaysOnTop = body.value -- 47
						elseif "fullScreen" == _exp_1 then -- 48
							if not (type(body.value) == "boolean") then -- 49
								return invalidArguments -- 49
							end -- 49
							App.fullScreen = body.value -- 50
						elseif "windowSize" == _exp_1 then -- 51
							local width, height = body.width, body.height -- 52
							if not (type(width) == "number" and type(height) == "number" and windowPresets[width] == height) then -- 53
								return invalidArguments -- 53
							end -- 53
							local visualWidth = App.visualSize.width -- 54
							local ratio = visualWidth > 0 and App.winSize.width / visualWidth or 1 -- 55
							App.winSize = Size(width * ratio, height * ratio) -- 56
						end -- 42
					end -- 42
					return { -- 57
						success = true -- 57
					} -- 57
				elseif "openWorkspace" == _exp_0 then -- 58
					if not isEmbeddedDesktop(body) then -- 59
						return { -- 59
							success = false, -- 59
							code = "UNSUPPORTED_PLATFORM" -- 59
						} -- 59
					end -- 59
					local writablePath = Content.writablePath -- 60
					if not (Content:exist(writablePath) and Content:isdir(writablePath)) then -- 61
						return { -- 61
							success = false -- 61
						} -- 61
					end -- 61
					local target -- 62
					if App.platform == "Windows" then -- 62
						target = writablePath -- 62
					else -- 62
						target = "file://" .. writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 62
							return string.format("%%%02X", char:byte()) -- 62
						end) -- 62
					end -- 62
					App:openURL(target) -- 63
					return { -- 64
						success = true -- 64
					} -- 64
				end -- 23
			end -- 23
			return invalidArguments -- 20
		end) -- 20
	end -- 7
	HttpServer:post("/engine-settings/licenses", function() -- 66
		do -- 67
			local licenses = Content:load(Path(Content.assetPath, "LICENSES")) -- 67
			if licenses then -- 67
				return { -- 68
					success = true, -- 68
					licenses = licenses -- 68
				} -- 68
			end -- 67
		end -- 67
		return { -- 69
			success = false -- 69
		} -- 69
	end) -- 66
	do -- 71
		local agentStorageCleaning = false -- 72
		return HttpServer:postSchedule("/agent/storage/cleanup", function() -- 73
			if agentStorageCleaning then -- 74
				return { -- 74
					success = false, -- 74
					code = "BUSY" -- 74
				} -- 74
			end -- 74
			agentStorageCleaning = true -- 75
			local _ <close> = setmetatable({ }, { -- 76
				__close = function() -- 76
					agentStorageCleaning = false -- 76
				end -- 76
			}) -- 76
			local cleaned, failed = 0, 0 -- 77
			local ok = pcall(function() -- 78
				local result = AgentStorage.getStorageUsage() -- 79
				if not (result.success and result.usage.orphanHeavyData.success) then -- 80
					error("audit failed") -- 80
				end -- 80
				local budget = result.usage.orphanHeavyData.taskCount -- 81
				while budget > 0 do -- 82
					local batch = AgentStorage.cleanupOrphanHeavyDataBatch(math.min(4, budget)) -- 83
					if not batch.success then -- 84
						error("cleanup failed") -- 84
					end -- 84
					cleaned = cleaned + batch.cleanedTaskCount -- 85
					failed = failed + batch.failedTaskCount -- 86
					local attempted = batch.cleanedTaskCount + batch.failedTaskCount -- 87
					if attempted == 0 then -- 88
						break -- 88
					end -- 88
					budget = budget - attempted -- 89
					if budget > 0 then -- 90
						sleep() -- 90
					end -- 90
				end -- 82
			end) -- 78
			return { -- 91
				success = ok, -- 91
				cleaned = cleaned, -- 91
				failed = failed -- 91
			} -- 91
		end) -- 73
	end -- 71
end -- 4
_module_0["register"] = register -- 4
return _module_0 -- 1
