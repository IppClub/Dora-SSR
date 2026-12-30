-- [yue]: Dev\NativeGameExport.yue
local _module_0 = { } -- 1
local App, Content, HttpServer, Path, json, wait -- 1
do -- 1
	local _obj_0 = require("Dora") -- 1
	App, Content, HttpServer, Path, json, wait = _obj_0.App, _obj_0.Content, _obj_0.HttpServer, _obj_0.Path, _obj_0.json, _obj_0.wait -- 1
end -- 1
local projectFileAllowed = require("Script.Dev.ExportPolicy").projectFileAllowed -- 2
local needsGodot = require("Script.Dev.GodotDependency").needsGodot -- 3
local runtimeRoots = { -- 5
	"Audio", -- 5
	"Font", -- 5
	"Image", -- 5
	"Shader", -- 5
	"Script/Lib", -- 5
	"LICENSES", -- 5
	"GodotRuntimeNotices", -- 5
	"gamecontrollerdb.txt" -- 5
} -- 5
local entryExtensions = { -- 6
	"lua", -- 6
	"yue", -- 6
	"tl", -- 6
	"xml", -- 6
	"wasm" -- 6
} -- 6
local fail -- 8
fail = function(zh, en) -- 8
	return error(App.locale:match("^zh") and zh or en, 0) -- 8
end -- 8
local copyFile -- 10
copyFile = function(src, dst) -- 10
	Content:mkdir(Path:getPath(dst)) -- 11
	if not Content:copyAsync(src, dst) then -- 12
		return fail("复制失败：" .. tostring(src), "Could not copy: " .. tostring(src)) -- 13
	end -- 12
end -- 10
local copyProject -- 15
copyProject = function(root, folder, web) -- 15
	local exclude = { } -- 16
	if web then -- 17
		local configFile = Path(root, ".dora", "web-export.json") -- 18
		if Content:exist(configFile) then -- 19
			local config = json.decode(Content:load(configFile)) -- 20
			if not (type(config) == "table" and (config.exclude == nil or type(config.exclude) == "table") and (config.player == nil or config.player == "2d") and (config.fullFont == nil or type(config.fullFont) == "boolean")) then -- 21
				fail("Web 导出配置无效", "Invalid .dora/web-export.json") -- 22
			end -- 21
			web.fullFont = config.fullFont == true -- 23
			web.player2D = config.player == "2d" -- 24
			local _list_0 = (config.exclude or { }) -- 25
			for _index_0 = 1, #_list_0 do -- 25
				local name = _list_0[_index_0] -- 25
				if not (type(name) == "string" and projectFileAllowed(name) and name ~= "init.lua") then -- 26
					fail("Web 导出排除路径无效", "Invalid Web exclusion") -- 27
				end -- 26
				exclude[#exclude + 1] = name:gsub("\\", "/") -- 28
			end -- 25
		end -- 19
	end -- 17
	local _list_0 = Content:getAllFiles(root) -- 30
	for _index_0 = 1, #_list_0 do -- 30
		local file = _list_0[_index_0] -- 30
		if projectFileAllowed(file) then -- 31
			if web then -- 32
				local name = file:gsub("\\", "/") -- 33
				if name:lower():match("%.d%.ts$") then -- 34
					goto _continue_0 -- 34
				end -- 34
				local skip = false -- 35
				for _index_1 = 1, #exclude do -- 36
					local prefix = exclude[_index_1] -- 36
					if name == prefix or name:sub(1, #prefix + 1) == prefix .. "/" then -- 37
						skip = true -- 38
						break -- 39
					end -- 37
				end -- 36
				if skip then -- 40
					goto _continue_0 -- 40
				end -- 40
			end -- 32
			copyFile(Path(root, file), Path(folder, file)) -- 41
		end -- 31
		::_continue_0:: -- 31
	end -- 30
	local inspect -- 43
	if web then -- 44
		inspect = function(code) -- 45
			if web.player2D and (code:find("%f[%w_]LoveNode%f[^%w_]") or code:find("%f[%w_]Model3D%f[^%w_]") or code:find("%f[%w_]PhysicsWorld3D%f[^%w_]")) then -- 46
				fail("此项目需要通用 Web 播放器", "This project requires the universal Web Player") -- 47
			end -- 46
			if web.fullFont or web.dynamicText then -- 48
				return -- 48
			end -- 48
			local _list_1 = { -- 49
				"HttpClient", -- 49
				"WebSocket", -- 49
				"TextInput", -- 49
				"attachIME", -- 49
				"InputText", -- 49
				"utf8.char", -- 49
				"string.char" -- 49
			} -- 49
			for _index_0 = 1, #_list_1 do -- 49
				local marker = _list_1[_index_0] -- 49
				if code:find(marker, 1, true) then -- 50
					web.dynamicText = true -- 51
					break -- 52
				end -- 50
			end -- 49
		end -- 45
	end -- 44
	return needsGodot(folder, inspect) -- 53
end -- 15
local projectId -- 55
projectId = function(root) -- 55
	local metadata = Path(root, ".dora") -- 56
	local file = Path(metadata, "native-export-id") -- 57
	if Content:exist(file) then -- 58
		local id = Content:load(file) -- 59
		if id and #id == 32 and id:match("^[0-9a-f]+$") then -- 60
			return id -- 60
		end -- 60
		fail("项目导出 ID 无效", "Invalid project export ID") -- 61
	end -- 58
	local id = (require("dora.new_game_id"))() -- 62
	Content:mkdir(metadata) -- 63
	if not Content:save(file, id) then -- 64
		fail("无法保存项目导出 ID", "Could not save the project export ID") -- 65
	end -- 64
	return id -- 66
end -- 55
local bootstrap -- 68
bootstrap = function(entry) -- 68
	return [[local Dora = require("Dora")
local Content, Path = Dora.Content, Dora.Path
local root = Path(Content.assetPath, "Game")
local paths = {root, Path(Content.assetPath, "Script", "Lib"), Content.assetPath}
local scripts = Path(root, "Script")
if Content:exist(scripts) then table.insert(paths, 1, scripts) end
Content.searchPaths = paths
local run = require(Path(root, ]] .. string.format("%q", entry) .. [[))
if type(run) == "function" then run() end
]] -- 68
end -- 68
local prepareGame -- 80
prepareGame = function(root, fileName, assets) -- 80
	local entry = Path:getRelative(fileName, root):gsub("\\", "/") -- 81
	if not projectFileAllowed(entry) then -- 82
		fail("游戏入口必须在项目内", "The game entry must be inside the project") -- 83
	end -- 82
	local runnable -- 84
	for _index_0 = 1, #entryExtensions do -- 84
		local ext = entryExtensions[_index_0] -- 84
		if Content:exist(Path(root, tostring(entry) .. "." .. tostring(ext))) then -- 85
			runnable = true -- 85
			break -- 85
		end -- 85
	end -- 84
	if not runnable then -- 86
		fail("请先在 IDE 中编译游戏", "Build the game in the IDE first") -- 87
	end -- 86
	local useGodot = copyProject(root, Path(assets, "Game")) -- 88
	Content:mkdir(Path(assets, "Script")) -- 89
	if not Content:save(Path(assets, "Script", "init.lua"), bootstrap(entry)) then -- 90
		fail("无法写入游戏入口", "Could not write the game entry") -- 91
	end -- 90
	return useGodot -- 93
end -- 80
_module_0["prepareGame"] = prepareGame -- 80
local resolveTemplate -- 95
resolveTemplate = function(target, template) -- 95
	local cachedExportTemplate, resolveExportTemplate -- 96
	do -- 96
		local _obj_0 = require("Script.Dev.ExportTemplate") -- 96
		cachedExportTemplate, resolveExportTemplate = _obj_0.cachedExportTemplate, _obj_0.resolveExportTemplate -- 96
	end -- 96
	local chooseSource = template and template.chooseSource -- 97
	local lastError -- 98
	while true do -- 99
		do -- 100
			local cached = cachedExportTemplate(target) -- 100
			if cached then -- 100
				return cached -- 101
			end -- 100
		end -- 100
		local source -- 102
		if chooseSource then -- 103
			source = chooseSource(target, lastError) -- 104
			if not source then -- 105
				fail("已取消模板下载", "Template download canceled") -- 106
			end -- 105
		end -- 103
		local result -- 107
		resolveExportTemplate(target, (function(value) -- 108
			result = value -- 108
		end), source, template and template.onProgress) -- 108
		wait(function() -- 109
			return result ~= nil -- 109
		end) -- 109
		if result.folder then -- 110
			if template and template.onProgress then -- 111
				template.onProgress({ -- 112
					progress = 1, -- 112
					source = source -- 112
				}) -- 112
			end -- 111
			return result.folder -- 113
		end -- 110
		if not chooseSource then -- 114
			error(result.message, 0) -- 114
		end -- 114
		lastError = result.message -- 115
	end -- 99
end -- 95
_module_0["resolveTemplate"] = resolveTemplate -- 95
local _anon_func_0 = function(result) -- 144
	if result ~= "" then -- 144
		return result -- 144
	end -- 144
end -- 144
local exportPackage -- 117
exportPackage = function(format, root, entry, stage, signing, template) -- 117
	local packageBuilder = require("dora.game_package") -- 118
	local assets = Path(stage, "assets") -- 119
	if not Content:mkdir(assets) then -- 120
		fail("无法准备游戏资源", "Could not prepare game assets") -- 121
	end -- 120
	local options = { -- 122
		format = format, -- 122
		assets = assets -- 122
	} -- 122
	if format == "android" then -- 123
		options.needsGodot = prepareGame(root, entry, assets) -- 124
		local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 125
		options.template = Path(resolveTemplate("android", template), "dora-ssr-v" .. tostring(version) .. "-android.apk") -- 126
		options.policy = Content:load(Path(Content.assetPath, "Script", "Dev", "ExportPolicy.json")) -- 127
		options.game = signing.game -- 128
		options.password = signing.password -- 129
		options.key = signing.key -- 130
		options.output = Path(stage, "game.apk") -- 131
	else -- 133
		options.needsGodot = copyProject(root, assets, options) -- 133
		options.www = HttpServer.wwwPath -- 134
		options.output = Path(stage, "game.zip") -- 135
	end -- 123
	local success, result -- 136
	local done = false -- 137
	packageBuilder.run(json.encode(options), function(ok, value) -- 138
		success, result = ok, value -- 139
		done = true -- 140
	end) -- 138
	wait(function() -- 141
		return done -- 141
	end) -- 141
	if not success then -- 142
		error(result, 0) -- 142
	end -- 142
	Content:remove(assets) -- 143
	return options.output, _anon_func_0(result) -- 144
end -- 117
_module_0["exportPackage"] = exportPackage -- 117
local windowsGodotLibrary = "dora_godot.dll" -- 146
local windowsRuntimeSource -- 148
windowsRuntimeSource = function(useGodot, template) -- 148
	if App.platform == "Windows" then -- 149
		local exe = App.executablePath -- 150
		local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 151
		if not useGodot or (Content:exist(godot) and not Content:isdir(godot)) then -- 152
			return Content.assetPath, exe -- 153
		end -- 152
	end -- 149
	local folder = resolveTemplate("windows-x64", template) -- 154
	return folder, Path(folder, "Dora.exe") -- 155
end -- 148
local exportWindows -- 157
exportWindows = function(root, fileName, title, destination, template) -- 157
	local name = title:gsub('[\\/:*?"<>|%c]', "_"):match("^%s*(.-)%s*$") -- 158
	if not name or name == "" then -- 159
		name = "Game" -- 159
	end -- 159
	name = "Game-" .. tostring(name) -- 160
	do -- 161
		local last = utf8.offset(name, 61) -- 161
		if last then -- 161
			name = name:sub(1, last - 1) -- 162
		end -- 161
	end -- 161
	local archive = Path(destination, tostring(name) .. "-Windows.zip") -- 163
	local suffix = 2 -- 164
	while Content:exist(archive) do -- 165
		archive = Path(destination, tostring(name) .. "-Windows-" .. tostring(suffix) .. ".zip") -- 166
		suffix = suffix + 1 -- 167
	end -- 165
	local cache = Path(Content.appPath, ".native-export") -- 168
	local stage = Path(cache, "stage-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 169
	local assets = Path(stage, "game") -- 170
	local tempZip = Path(destination, ".dora-export-" .. tostring(Path:getName(stage)) .. ".tmp") -- 171
	local success, result = pcall(function() -- 172
		local id = projectId(root) -- 173
		if not Content:mkdir(assets) then -- 174
			fail("无法创建导出目录", "Could not create the export directory") -- 175
		end -- 174
		local useGodot = prepareGame(root, fileName, assets) -- 176
		local assetRoot, exe = windowsRuntimeSource(useGodot, template) -- 177
		if useGodot then -- 179
			local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 180
			if not (Content:exist(godot) and not Content:isdir(godot)) then -- 181
				fail("此项目需要 Godot，请使用包含 Godot 运行库的 Windows 版 Dora 导出", "Use a Windows build of Dora with Godot to export this project.") -- 182
			end -- 181
			copyFile(godot, Path(assets, windowsGodotLibrary)) -- 183
			local glRoot = Path(Path:getPath(exe), "OpenGL") -- 184
			if Content:exist(Path(glRoot, windowsGodotLibrary)) then -- 185
				copyFile(Path(glRoot, windowsGodotLibrary), Path(assets, "OpenGL", windowsGodotLibrary)) -- 186
				local notices = Path(glRoot, "GodotRuntimeNotices") -- 187
				local _list_0 = Content:getAllFiles(notices) -- 188
				for _index_0 = 1, #_list_0 do -- 188
					local file = _list_0[_index_0] -- 188
					copyFile(Path(notices, file), Path(assets, "OpenGL", "GodotRuntimeNotices", file)) -- 189
				end -- 188
			end -- 185
		end -- 179
		for _index_0 = 1, #runtimeRoots do -- 190
			local item = runtimeRoots[_index_0] -- 190
			local src = Path(assetRoot, item) -- 191
			if Content:isdir(src) then -- 192
				local _list_0 = Content:getAllFiles(src) -- 193
				for _index_1 = 1, #_list_0 do -- 193
					local file = _list_0[_index_1] -- 193
					if item == "Audio" and file == "GeneralUserGS.sf3" then -- 194
						goto _continue_0 -- 194
					end -- 194
					if item == "Image" and file:gsub("\\", "/") == "Mobile/dora-remix-states.png" then -- 195
						goto _continue_0 -- 195
					end -- 195
					copyFile(Path(src, file), Path(assets, item, file)) -- 196
					::_continue_0:: -- 194
				end -- 193
			elseif Content:exist(src) then -- 197
				copyFile(src, Path(assets, item)) -- 198
			end -- 192
		end -- 190
		copyFile(exe, Path(assets, tostring(name) .. ".exe")) -- 199
		if not Content:save(Path(assets, "dora-game-id"), id) then -- 200
			fail("无法写入游戏标识", "Could not write the game ID") -- 201
		end -- 200
		if not Content:zipAsync(assets, tempZip) then -- 202
			fail("无法创建游戏 ZIP", "Could not create the game ZIP") -- 203
		end -- 202
		if not Content:exist(archive) and Content:move(tempZip, archive) then -- 204
			return archive -- 205
		end -- 204
		return fail("无法保存游戏 ZIP", "Could not save the game ZIP") -- 206
	end) -- 172
	if Content:exist(stage) then -- 207
		Content:remove(stage) -- 207
	end -- 207
	if Content:exist(tempZip) then -- 208
		Content:remove(tempZip) -- 208
	end -- 208
	if not success then -- 209
		error(result, 0) -- 209
	end -- 209
	return result -- 210
end -- 157
_module_0["exportWindows"] = exportWindows -- 157
local exportAndroid -- 212
exportAndroid = function(root, fileName, title, templateOptions) -- 212
	local dispatch = require("dora.android_game_export") -- 213
	local stage = Path(Content.appPath, ".native-export", "android-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 214
	local success, result = pcall(function() -- 215
		if not Content:mkdir(stage) then -- 216
			fail("无法创建导出目录", "Could not create the export directory") -- 217
		end -- 216
		local useGodot = prepareGame(root, fileName, Path(stage, "assets")) -- 218
		local hasTemplate = require("dora.android_has_export_template") -- 219
		if not hasTemplate(useGodot) then -- 220
			local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 221
			local template = resolveTemplate("android", templateOptions) -- 222
			copyFile(Path(template, "dora-ssr-v" .. tostring(version) .. "-android.apk"), Path(stage, "template.apk")) -- 223
		end -- 220
		if not dispatch(stage, projectId(root), title, useGodot) then -- 224
			return fail("无法打开 APK 导出", "Could not open APK export") -- 225
		end -- 224
	end) -- 215
	if not success then -- 226
		if Content:exist(stage) then -- 227
			Content:remove(stage) -- 227
		end -- 227
		return error(result, 0) -- 228
	end -- 226
end -- 212
_module_0["exportAndroid"] = exportAndroid -- 212
return _module_0 -- 1
