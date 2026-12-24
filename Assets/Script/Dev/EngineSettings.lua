-- [yue]: Script/Dev/EngineSettings.yue
local _module_0 = { } -- 1
local _ENV = Dora -- 1
local App <const> = App -- 2
local package <const> = package -- 2
local HttpServer <const> = HttpServer -- 2
local type <const> = type -- 2
local require <const> = require -- 2
local GodotNode <const> = GodotNode -- 2
local Size <const> = Size -- 2
local Content <const> = Content -- 2
local string <const> = string -- 2
local Path <const> = Path -- 2
local setmetatable <const> = setmetatable -- 2
local pcall <const> = pcall -- 2
local error <const> = error -- 2
local math <const> = math -- 2
local sleep <const> = sleep -- 2
local _anon_func_0 = function(body) -- 42
	local _val_0 = body.value -- 42
	return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 42
end -- 42
local _anon_func_1 = function(body) -- 45
	local _val_0 = body.value -- 45
	return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 45
end -- 45
local _anon_func_2 = function(body) -- 50
	local _val_0 = body.value -- 50
	return "en" == _val_0 or "zh-Hans" == _val_0 -- 50
end -- 50
local register -- 4
register = function(AgentStorage) -- 4
	local invalidArguments = { -- 5
		success = false, -- 5
		message = "invalid arguments" -- 5
	} -- 5
	do -- 7
		local renderer = App.platform == "Windows" and package and package.loaded["dora.windows_renderer"] -- 8
		if renderer and not renderer() then -- 9
			renderer = nil -- 9
		end -- 9
		local isDesktop -- 10
		do -- 10
			local _val_0 = App.platform -- 10
			isDesktop = "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 10
		end -- 10
		local isEmbeddedDesktop -- 11
		isEmbeddedDesktop = function(body) -- 11
			return isDesktop and body.embedded == true -- 11
		end -- 11
		local windowPresets = { -- 13
			[4096] = 2160, -- 13
			[2560] = 1440, -- 14
			[1920] = 1080, -- 15
			[1280] = 720, -- 16
			[720] = 480, -- 17
			[640] = 480, -- 18
			[320] = 240 -- 19
		} -- 12
		HttpServer:post("/engine-settings", function(req) -- 21
			local body = req.body -- 22
			if not (type(body) == "table") then -- 23
				return invalidArguments -- 23
			end -- 23
			do -- 24
				local _exp_0 = body.action -- 24
				if "read" == _exp_0 then -- 25
					local result = { -- 26
						success = true, -- 26
						locale = App.locale -- 26
					} -- 26
					if isEmbeddedDesktop(body) then -- 27
						local width, height -- 28
						do -- 28
							local _obj_0 = App.visualSize -- 28
							width, height = _obj_0.width, _obj_0.height -- 28
						end -- 28
						result.window = { -- 29
							width = width, -- 29
							height = height, -- 29
							fullScreen = App.fullScreen, -- 29
							alwaysOnTop = App.alwaysOnTop -- 29
						} -- 29
						if renderer then -- 30
							local Entry = require("Script.Dev.Entry") -- 31
							local config = Entry.getConfig() -- 32
							local _ -- 33
							_, result.window.activeRenderer, result.window.activeGodotRenderingMethod = renderer() -- 33
							result.window.renderer = config.windowsRenderer -- 34
							result.window.godotRenderingMethod = config.godotRenderingMethod -- 35
						end -- 30
					end -- 27
					return result -- 36
				elseif "renderer" == _exp_0 or "godotRenderingMethod" == _exp_0 then -- 37
					if not (renderer and isEmbeddedDesktop(body)) then -- 38
						return { -- 38
							success = false, -- 38
							code = "UNSUPPORTED_PLATFORM" -- 38
						} -- 38
					end -- 38
					local Entry = require("Script.Dev.Entry") -- 39
					local config = Entry.getConfig() -- 40
					if body.action == "renderer" then -- 41
						if not (_anon_func_0(body)) then -- 42
							return invalidArguments -- 42
						end -- 42
						config.windowsRenderer = body.value -- 43
					else -- 45
						if not (_anon_func_1(body)) then -- 45
							return invalidArguments -- 45
						end -- 45
						config.godotRenderingMethod = body.value -- 46
						GodotNode.renderingMethod = body.value -- 47
					end -- 41
					return { -- 48
						success = true -- 48
					} -- 48
				elseif "locale" == _exp_0 then -- 49
					if not (_anon_func_2(body)) then -- 50
						return invalidArguments -- 50
					end -- 50
					App.locale = body.value -- 51
					return { -- 52
						success = true -- 52
					} -- 52
				elseif "alwaysOnTop" == _exp_0 or "fullScreen" == _exp_0 or "windowSize" == _exp_0 then -- 53
					if not isEmbeddedDesktop(body) then -- 54
						return { -- 54
							success = false, -- 54
							code = "UNSUPPORTED_PLATFORM" -- 54
						} -- 54
					end -- 54
					do -- 55
						local _exp_1 = body.action -- 55
						if "alwaysOnTop" == _exp_1 then -- 56
							if not (type(body.value) == "boolean") then -- 57
								return invalidArguments -- 57
							end -- 57
							local Entry = require("Script.Dev.Entry") -- 58
							App.alwaysOnTop = body.value -- 59
							Entry.getConfig().alwaysOnTop = body.value -- 60
						elseif "fullScreen" == _exp_1 then -- 61
							if not (type(body.value) == "boolean") then -- 62
								return invalidArguments -- 62
							end -- 62
							App.fullScreen = body.value -- 63
						elseif "windowSize" == _exp_1 then -- 64
							local width, height = body.width, body.height -- 65
							if not (type(width) == "number" and type(height) == "number" and windowPresets[width] == height) then -- 66
								return invalidArguments -- 66
							end -- 66
							local visualWidth = App.visualSize.width -- 67
							local ratio = visualWidth > 0 and App.winSize.width / visualWidth or 1 -- 68
							App.winSize = Size(width * ratio, height * ratio) -- 69
						end -- 55
					end -- 55
					return { -- 70
						success = true -- 70
					} -- 70
				elseif "openWorkspace" == _exp_0 then -- 71
					if not isEmbeddedDesktop(body) then -- 72
						return { -- 72
							success = false, -- 72
							code = "UNSUPPORTED_PLATFORM" -- 72
						} -- 72
					end -- 72
					local writablePath = Content.writablePath -- 73
					if not (Content:exist(writablePath) and Content:isdir(writablePath)) then -- 74
						return { -- 74
							success = false -- 74
						} -- 74
					end -- 74
					local target -- 75
					if App.platform == "Windows" then -- 75
						target = writablePath -- 75
					else -- 75
						target = "file://" .. writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 75
							return string.format("%%%02X", char:byte()) -- 75
						end) -- 75
					end -- 75
					App:openURL(target) -- 76
					return { -- 77
						success = true -- 77
					} -- 77
				end -- 24
			end -- 24
			return invalidArguments -- 21
		end) -- 21
	end -- 7
	HttpServer:post("/engine-settings/licenses", function() -- 79
		do -- 80
			local licenses = Content:load(Path(Content.assetPath, "LICENSES")) -- 80
			if licenses then -- 80
				return { -- 81
					success = true, -- 81
					licenses = licenses -- 81
				} -- 81
			end -- 80
		end -- 80
		return { -- 82
			success = false -- 82
		} -- 82
	end) -- 79
	do -- 84
		local agentStorageCleaning = false -- 85
		return HttpServer:postSchedule("/agent/storage/cleanup", function() -- 86
			if agentStorageCleaning then -- 87
				return { -- 87
					success = false, -- 87
					code = "BUSY" -- 87
				} -- 87
			end -- 87
			agentStorageCleaning = true -- 88
			local _ <close> = setmetatable({ }, { -- 89
				__close = function() -- 89
					agentStorageCleaning = false -- 89
				end -- 89
			}) -- 89
			local cleaned, failed = 0, 0 -- 90
			local ok = pcall(function() -- 91
				local result = AgentStorage.getStorageUsage() -- 92
				if not (result.success and result.usage.orphanHeavyData.success) then -- 93
					error("audit failed") -- 93
				end -- 93
				local budget = result.usage.orphanHeavyData.taskCount -- 94
				while budget > 0 do -- 95
					local batch = AgentStorage.cleanupOrphanHeavyDataBatch(math.min(4, budget)) -- 96
					if not batch.success then -- 97
						error("cleanup failed") -- 97
					end -- 97
					cleaned = cleaned + batch.cleanedTaskCount -- 98
					failed = failed + batch.failedTaskCount -- 99
					local attempted = batch.cleanedTaskCount + batch.failedTaskCount -- 100
					if attempted == 0 then -- 101
						break -- 101
					end -- 101
					budget = budget - attempted -- 102
					if budget > 0 then -- 103
						sleep() -- 103
					end -- 103
				end -- 95
			end) -- 91
			return { -- 104
				success = ok, -- 104
				cleaned = cleaned, -- 104
				failed = failed -- 104
			} -- 104
		end) -- 86
	end -- 84
end -- 4
_module_0["register"] = register -- 4
return _module_0 -- 1
