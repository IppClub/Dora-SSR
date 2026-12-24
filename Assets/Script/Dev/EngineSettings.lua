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
local _anon_func_0 = function(body) -- 41
	local _val_0 = body.value -- 41
	return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 41
end -- 41
local _anon_func_1 = function(body) -- 44
	local _val_0 = body.value -- 44
	return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 44
end -- 44
local _anon_func_2 = function(body) -- 49
	local _val_0 = body.value -- 49
	return "en" == _val_0 or "zh-Hans" == _val_0 -- 49
end -- 49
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
							local Entry = require("Script.Dev.Entry") -- 30
							local config = Entry.getConfig() -- 31
							local _ -- 32
							_, result.window.activeRenderer, result.window.activeGodotRenderingMethod = renderer() -- 32
							result.window.renderer = config.windowsRenderer -- 33
							result.window.godotRenderingMethod = config.godotRenderingMethod -- 34
						end -- 29
					end -- 26
					return result -- 35
				elseif "renderer" == _exp_0 or "godotRenderingMethod" == _exp_0 then -- 36
					if not (renderer and isEmbeddedDesktop(body)) then -- 37
						return { -- 37
							success = false, -- 37
							code = "UNSUPPORTED_PLATFORM" -- 37
						} -- 37
					end -- 37
					local Entry = require("Script.Dev.Entry") -- 38
					local config = Entry.getConfig() -- 39
					if body.action == "renderer" then -- 40
						if not (_anon_func_0(body)) then -- 41
							return invalidArguments -- 41
						end -- 41
						config.windowsRenderer = body.value -- 42
					else -- 44
						if not (_anon_func_1(body)) then -- 44
							return invalidArguments -- 44
						end -- 44
						config.godotRenderingMethod = body.value -- 45
						GodotNode.renderingMethod = body.value -- 46
					end -- 40
					return { -- 47
						success = true -- 47
					} -- 47
				elseif "locale" == _exp_0 then -- 48
					if not (_anon_func_2(body)) then -- 49
						return invalidArguments -- 49
					end -- 49
					App.locale = body.value -- 50
					return { -- 51
						success = true -- 51
					} -- 51
				elseif "alwaysOnTop" == _exp_0 or "fullScreen" == _exp_0 or "windowSize" == _exp_0 then -- 52
					if not isEmbeddedDesktop(body) then -- 53
						return { -- 53
							success = false, -- 53
							code = "UNSUPPORTED_PLATFORM" -- 53
						} -- 53
					end -- 53
					do -- 54
						local _exp_1 = body.action -- 54
						if "alwaysOnTop" == _exp_1 then -- 55
							if not (type(body.value) == "boolean") then -- 56
								return invalidArguments -- 56
							end -- 56
							local Entry = require("Script.Dev.Entry") -- 57
							App.alwaysOnTop = body.value -- 58
							Entry.getConfig().alwaysOnTop = body.value -- 59
						elseif "fullScreen" == _exp_1 then -- 60
							if not (type(body.value) == "boolean") then -- 61
								return invalidArguments -- 61
							end -- 61
							App.fullScreen = body.value -- 62
						elseif "windowSize" == _exp_1 then -- 63
							local width, height = body.width, body.height -- 64
							if not (type(width) == "number" and type(height) == "number" and windowPresets[width] == height) then -- 65
								return invalidArguments -- 65
							end -- 65
							local visualWidth = App.visualSize.width -- 66
							local ratio = visualWidth > 0 and App.winSize.width / visualWidth or 1 -- 67
							App.winSize = Size(width * ratio, height * ratio) -- 68
						end -- 54
					end -- 54
					return { -- 69
						success = true -- 69
					} -- 69
				elseif "openWorkspace" == _exp_0 then -- 70
					if not isEmbeddedDesktop(body) then -- 71
						return { -- 71
							success = false, -- 71
							code = "UNSUPPORTED_PLATFORM" -- 71
						} -- 71
					end -- 71
					local writablePath = Content.writablePath -- 72
					if not (Content:exist(writablePath) and Content:isdir(writablePath)) then -- 73
						return { -- 73
							success = false -- 73
						} -- 73
					end -- 73
					local target -- 74
					if App.platform == "Windows" then -- 74
						target = writablePath -- 74
					else -- 74
						target = "file://" .. writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 74
							return string.format("%%%02X", char:byte()) -- 74
						end) -- 74
					end -- 74
					App:openURL(target) -- 75
					return { -- 76
						success = true -- 76
					} -- 76
				end -- 23
			end -- 23
			return invalidArguments -- 20
		end) -- 20
	end -- 7
	HttpServer:post("/engine-settings/licenses", function() -- 78
		do -- 79
			local licenses = Content:load(Path(Content.assetPath, "LICENSES")) -- 79
			if licenses then -- 79
				return { -- 80
					success = true, -- 80
					licenses = licenses -- 80
				} -- 80
			end -- 79
		end -- 79
		return { -- 81
			success = false -- 81
		} -- 81
	end) -- 78
	do -- 83
		local agentStorageCleaning = false -- 84
		return HttpServer:postSchedule("/agent/storage/cleanup", function() -- 85
			if agentStorageCleaning then -- 86
				return { -- 86
					success = false, -- 86
					code = "BUSY" -- 86
				} -- 86
			end -- 86
			agentStorageCleaning = true -- 87
			local _ <close> = setmetatable({ }, { -- 88
				__close = function() -- 88
					agentStorageCleaning = false -- 88
				end -- 88
			}) -- 88
			local cleaned, failed = 0, 0 -- 89
			local ok = pcall(function() -- 90
				local result = AgentStorage.getStorageUsage() -- 91
				if not (result.success and result.usage.orphanHeavyData.success) then -- 92
					error("audit failed") -- 92
				end -- 92
				local budget = result.usage.orphanHeavyData.taskCount -- 93
				while budget > 0 do -- 94
					local batch = AgentStorage.cleanupOrphanHeavyDataBatch(math.min(4, budget)) -- 95
					if not batch.success then -- 96
						error("cleanup failed") -- 96
					end -- 96
					cleaned = cleaned + batch.cleanedTaskCount -- 97
					failed = failed + batch.failedTaskCount -- 98
					local attempted = batch.cleanedTaskCount + batch.failedTaskCount -- 99
					if attempted == 0 then -- 100
						break -- 100
					end -- 100
					budget = budget - attempted -- 101
					if budget > 0 then -- 102
						sleep() -- 102
					end -- 102
				end -- 94
			end) -- 90
			return { -- 103
				success = ok, -- 103
				cleaned = cleaned, -- 103
				failed = failed -- 103
			} -- 103
		end) -- 85
	end -- 83
end -- 4
_module_0["register"] = register -- 4
return _module_0 -- 1
