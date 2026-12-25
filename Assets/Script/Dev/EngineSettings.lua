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
local _anon_func_0 = function(body) -- 43
	local _val_0 = body.value -- 43
	return "auto" == _val_0 or "gles" == _val_0 or "vulkan" == _val_0 -- 43
end -- 43
local _anon_func_1 = function(body) -- 50
	local _val_0 = body.value -- 50
	return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 50
end -- 50
local _anon_func_2 = function(body) -- 53
	local _val_0 = body.value -- 53
	return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 53
end -- 53
local _anon_func_3 = function(body) -- 58
	local _val_0 = body.value -- 58
	return "en" == _val_0 or "zh-Hans" == _val_0 -- 58
end -- 58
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
		local android = App.platform == "Android" and package.loaded["dora.android_renderer"] -- 10
		local isDesktop -- 11
		do -- 11
			local _val_0 = App.platform -- 11
			isDesktop = "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 11
		end -- 11
		local isEmbeddedDesktop -- 12
		isEmbeddedDesktop = function(body) -- 12
			return isDesktop and body.embedded == true -- 12
		end -- 12
		local windowPresets = { -- 14
			[4096] = 2160, -- 14
			[2560] = 1440, -- 15
			[1920] = 1080, -- 16
			[1280] = 720, -- 17
			[720] = 480, -- 18
			[640] = 480, -- 19
			[320] = 240 -- 20
		} -- 13
		HttpServer:post("/engine-settings", function(req) -- 22
			local body = req.body -- 23
			if not (type(body) == "table") then -- 24
				return invalidArguments -- 24
			end -- 24
			do -- 25
				local _exp_0 = body.action -- 25
				if "read" == _exp_0 then -- 26
					local result = { -- 27
						success = true, -- 27
						locale = App.locale -- 27
					} -- 27
					if android and req.localAccess == true and body.embedded == true then -- 28
						local choice, active, actual, vulkan = android() -- 29
						if choice then -- 30
							result.androidGraphics = { -- 30
								renderer = choice, -- 30
								active = active, -- 30
								actual = actual, -- 30
								vulkan = vulkan -- 30
							} -- 30
						end -- 30
					end -- 28
					if isEmbeddedDesktop(body) then -- 31
						local width, height -- 32
						do -- 32
							local _obj_0 = App.visualSize -- 32
							width, height = _obj_0.width, _obj_0.height -- 32
						end -- 32
						result.window = { -- 33
							width = width, -- 33
							height = height, -- 33
							fullScreen = App.fullScreen, -- 33
							alwaysOnTop = App.alwaysOnTop -- 33
						} -- 33
						if renderer then -- 34
							local Entry = require("Script.Dev.Entry") -- 35
							local config = Entry.getConfig() -- 36
							local _ -- 37
							_, result.window.activeRenderer, result.window.activeGodotRenderingMethod = renderer() -- 37
							result.window.renderer = config.windowsRenderer -- 38
							result.window.godotRenderingMethod = config.godotRenderingMethod -- 39
						end -- 34
					end -- 31
					return result -- 40
				elseif "androidRenderer" == _exp_0 then -- 41
					if not (android and req.localAccess == true and body.embedded == true) then -- 42
						return { -- 42
							success = false, -- 42
							code = "UNSUPPORTED_PLATFORM" -- 42
						} -- 42
					end -- 42
					if not (_anon_func_0(body)) then -- 43
						return invalidArguments -- 43
					end -- 43
					return { -- 44
						success = android(body.value) == true -- 44
					} -- 44
				elseif "renderer" == _exp_0 or "godotRenderingMethod" == _exp_0 then -- 45
					if not (renderer and isEmbeddedDesktop(body)) then -- 46
						return { -- 46
							success = false, -- 46
							code = "UNSUPPORTED_PLATFORM" -- 46
						} -- 46
					end -- 46
					local Entry = require("Script.Dev.Entry") -- 47
					local config = Entry.getConfig() -- 48
					if body.action == "renderer" then -- 49
						if not (_anon_func_1(body)) then -- 50
							return invalidArguments -- 50
						end -- 50
						config.windowsRenderer = body.value -- 51
					else -- 53
						if not (_anon_func_2(body)) then -- 53
							return invalidArguments -- 53
						end -- 53
						config.godotRenderingMethod = body.value -- 54
						GodotNode.renderingMethod = body.value -- 55
					end -- 49
					return { -- 56
						success = true -- 56
					} -- 56
				elseif "locale" == _exp_0 then -- 57
					if not (_anon_func_3(body)) then -- 58
						return invalidArguments -- 58
					end -- 58
					App.locale = body.value -- 59
					return { -- 60
						success = true -- 60
					} -- 60
				elseif "alwaysOnTop" == _exp_0 or "fullScreen" == _exp_0 or "windowSize" == _exp_0 then -- 61
					if not isEmbeddedDesktop(body) then -- 62
						return { -- 62
							success = false, -- 62
							code = "UNSUPPORTED_PLATFORM" -- 62
						} -- 62
					end -- 62
					do -- 63
						local _exp_1 = body.action -- 63
						if "alwaysOnTop" == _exp_1 then -- 64
							if not (type(body.value) == "boolean") then -- 65
								return invalidArguments -- 65
							end -- 65
							local Entry = require("Script.Dev.Entry") -- 66
							App.alwaysOnTop = body.value -- 67
							Entry.getConfig().alwaysOnTop = body.value -- 68
						elseif "fullScreen" == _exp_1 then -- 69
							if not (type(body.value) == "boolean") then -- 70
								return invalidArguments -- 70
							end -- 70
							App.fullScreen = body.value -- 71
						elseif "windowSize" == _exp_1 then -- 72
							local width, height = body.width, body.height -- 73
							if not (type(width) == "number" and type(height) == "number" and windowPresets[width] == height) then -- 74
								return invalidArguments -- 74
							end -- 74
							local visualWidth = App.visualSize.width -- 75
							local ratio = visualWidth > 0 and App.winSize.width / visualWidth or 1 -- 76
							App.winSize = Size(width * ratio, height * ratio) -- 77
						end -- 63
					end -- 63
					return { -- 78
						success = true -- 78
					} -- 78
				elseif "openWorkspace" == _exp_0 then -- 79
					if not isEmbeddedDesktop(body) then -- 80
						return { -- 80
							success = false, -- 80
							code = "UNSUPPORTED_PLATFORM" -- 80
						} -- 80
					end -- 80
					local writablePath = Content.writablePath -- 81
					if not (Content:exist(writablePath) and Content:isdir(writablePath)) then -- 82
						return { -- 82
							success = false -- 82
						} -- 82
					end -- 82
					local target -- 83
					if App.platform == "Windows" then -- 83
						target = writablePath -- 83
					else -- 83
						target = "file://" .. writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 83
							return string.format("%%%02X", char:byte()) -- 83
						end) -- 83
					end -- 83
					App:openURL(target) -- 84
					return { -- 85
						success = true -- 85
					} -- 85
				end -- 25
			end -- 25
			return invalidArguments -- 22
		end) -- 22
	end -- 7
	HttpServer:post("/engine-settings/licenses", function() -- 87
		do -- 88
			local licenses = Content:load(Path(Content.assetPath, "LICENSES")) -- 88
			if licenses then -- 88
				return { -- 89
					success = true, -- 89
					licenses = licenses -- 89
				} -- 89
			end -- 88
		end -- 88
		return { -- 90
			success = false -- 90
		} -- 90
	end) -- 87
	do -- 92
		local agentStorageCleaning = false -- 93
		return HttpServer:postSchedule("/agent/storage/cleanup", function() -- 94
			if agentStorageCleaning then -- 95
				return { -- 95
					success = false, -- 95
					code = "BUSY" -- 95
				} -- 95
			end -- 95
			agentStorageCleaning = true -- 96
			local _ <close> = setmetatable({ }, { -- 97
				__close = function() -- 97
					agentStorageCleaning = false -- 97
				end -- 97
			}) -- 97
			local cleaned, failed = 0, 0 -- 98
			local ok = pcall(function() -- 99
				local result = AgentStorage.getStorageUsage() -- 100
				if not (result.success and result.usage.orphanHeavyData.success) then -- 101
					error("audit failed") -- 101
				end -- 101
				local budget = result.usage.orphanHeavyData.taskCount -- 102
				while budget > 0 do -- 103
					local batch = AgentStorage.cleanupOrphanHeavyDataBatch(math.min(4, budget)) -- 104
					if not batch.success then -- 105
						error("cleanup failed") -- 105
					end -- 105
					cleaned = cleaned + batch.cleanedTaskCount -- 106
					failed = failed + batch.failedTaskCount -- 107
					local attempted = batch.cleanedTaskCount + batch.failedTaskCount -- 108
					if attempted == 0 then -- 109
						break -- 109
					end -- 109
					budget = budget - attempted -- 110
					if budget > 0 then -- 111
						sleep() -- 111
					end -- 111
				end -- 103
			end) -- 99
			return { -- 112
				success = ok, -- 112
				cleaned = cleaned, -- 112
				failed = failed -- 112
			} -- 112
		end) -- 94
	end -- 92
end -- 4
_module_0["register"] = register -- 4
return _module_0 -- 1
