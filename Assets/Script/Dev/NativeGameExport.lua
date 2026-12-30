-- [yue]: Dev/NativeGameExport.yue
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
local universalApis = { -- 17
	LoveNode = true, -- 17
	Camera3D = true, -- 17
	Node3D = true, -- 17
	View3D = true, -- 17
	Trail3D = true, -- 18
	Particle3D = true, -- 18
	Surface3D = true, -- 18
	Material3D = true, -- 18
	Model3D = true, -- 19
	Tween3D = true, -- 19
	Cine3D = true, -- 19
	PostProcess3D = true, -- 19
	DirectionalLight3D = true, -- 20
	PointLight3D = true, -- 20
	SpotLight3D = true, -- 20
	PhysicsWorld3D = true, -- 21
	Body3D = true, -- 21
	BodyDef3D = true, -- 21
	FixtureDef3D = true, -- 21
	Constraint3D = true, -- 22
	CharacterController3D = true -- 22
} -- 16
local copyProject -- 25
copyProject = function(root, folder, web) -- 25
	local exclude = { } -- 26
	if web then -- 27
		local configFile = Path(root, ".dora", "web-export.json") -- 28
		if Content:exist(configFile) then -- 29
			local config = json.decode(Content:load(configFile)) -- 30
			if not (type(config) == "table" and (config.exclude == nil or type(config.exclude) == "table") and (config.player == nil or config.player == "2d") and (config.fullFont == nil or type(config.fullFont) == "boolean")) then -- 31
				fail("Web 导出配置无效", "Invalid .dora/web-export.json") -- 32
			end -- 31
			web.fullFont = config.fullFont == true -- 33
			web.player2D = config.player == "2d" -- 34
			local _list_0 = (config.exclude or { }) -- 35
			for _index_0 = 1, #_list_0 do -- 35
				local name = _list_0[_index_0] -- 35
				if not (type(name) == "string" and projectFileAllowed(name) and name ~= "init.lua") then -- 36
					fail("Web 导出排除路径无效", "Invalid Web exclusion") -- 37
				end -- 36
				exclude[#exclude + 1] = name:gsub("\\", "/") -- 38
			end -- 35
		end -- 29
	end -- 27
	local _list_0 = Content:getAllFiles(root) -- 40
	for _index_0 = 1, #_list_0 do -- 40
		local file = _list_0[_index_0] -- 40
		if projectFileAllowed(file) then -- 41
			if web then -- 42
				local name = file:gsub("\\", "/") -- 43
				if name:lower():match("%.d%.ts$") then -- 44
					goto _continue_0 -- 44
				end -- 44
				local skip = false -- 45
				for _index_1 = 1, #exclude do -- 46
					local prefix = exclude[_index_1] -- 46
					if name == prefix or name:sub(1, #prefix + 1) == prefix .. "/" then -- 47
						skip = true -- 48
						break -- 49
					end -- 47
				end -- 46
				if skip then -- 50
					goto _continue_0 -- 50
				end -- 50
			end -- 42
			copyFile(Path(root, file), Path(folder, file)) -- 51
		end -- 41
		::_continue_0:: -- 41
	end -- 40
	local inspect -- 53
	if web then -- 54
		inspect = function(code) -- 55
			if web.player2D then -- 56
				if code:find("%f[%w_]Dora%s*%.%s*Cache%f[^%w_]") or code:find("%f[%w_]Cache%s*[.:]") then -- 58
					fail("此项目需要通用 Web 播放器", "This project requires the universal Web Player") -- 59
				end -- 58
				for name in code:gmatch("[%w_]+") do -- 60
					if universalApis[name] then -- 61
						fail("此项目需要通用 Web 播放器", "This project requires the universal Web Player") -- 62
					end -- 61
				end -- 60
			end -- 56
			if web.fullFont or web.dynamicText then -- 63
				return -- 63
			end -- 63
			local _list_1 = { -- 64
				"HttpClient", -- 64
				"WebSocket", -- 64
				"TextInput", -- 64
				"attachIME", -- 64
				"InputText", -- 64
				"utf8.char", -- 64
				"string.char" -- 64
			} -- 64
			for _index_0 = 1, #_list_1 do -- 64
				local marker = _list_1[_index_0] -- 64
				if code:find(marker, 1, true) then -- 65
					web.dynamicText = true -- 66
					break -- 67
				end -- 65
			end -- 64
		end -- 55
	end -- 54
	return needsGodot(folder, inspect) -- 68
end -- 25
local projectId -- 70
projectId = function(root) -- 70
	local metadata = Path(root, ".dora") -- 71
	local file = Path(metadata, "native-export-id") -- 72
	if Content:exist(file) then -- 73
		local id = Content:load(file) -- 74
		if id and #id == 32 and id:match("^[0-9a-f]+$") then -- 75
			return id -- 75
		end -- 75
		fail("项目导出 ID 无效", "Invalid project export ID") -- 76
	end -- 73
	local id = (require("dora.new_game_id"))() -- 77
	Content:mkdir(metadata) -- 78
	if not Content:save(file, id) then -- 79
		fail("无法保存项目导出 ID", "Could not save the project export ID") -- 80
	end -- 79
	return id -- 81
end -- 70
local bootstrap -- 83
bootstrap = function(entry) -- 83
	return [[local Dora = require("Dora")
local Content, Path = Dora.Content, Dora.Path
local root = Path(Content.assetPath, "Game")
local paths = {root, Path(Content.assetPath, "Script", "Lib"), Content.assetPath}
local scripts = Path(root, "Script")
if Content:exist(scripts) then table.insert(paths, 1, scripts) end
Content.searchPaths = paths
local run = require(Path(root, ]] .. string.format("%q", entry) .. [[))
if type(run) == "function" then run() end
]] -- 83
end -- 83
local prepareGame -- 95
prepareGame = function(root, fileName, assets) -- 95
	local entry = Path:getRelative(fileName, root):gsub("\\", "/") -- 96
	if not projectFileAllowed(entry) then -- 97
		fail("游戏入口必须在项目内", "The game entry must be inside the project") -- 98
	end -- 97
	local runnable -- 99
	for _index_0 = 1, #entryExtensions do -- 99
		local ext = entryExtensions[_index_0] -- 99
		if Content:exist(Path(root, tostring(entry) .. "." .. tostring(ext))) then -- 100
			runnable = true -- 100
			break -- 100
		end -- 100
	end -- 99
	if not runnable then -- 101
		fail("请先在 IDE 中编译游戏", "Build the game in the IDE first") -- 102
	end -- 101
	local useGodot = copyProject(root, Path(assets, "Game")) -- 103
	Content:mkdir(Path(assets, "Script")) -- 104
	if not Content:save(Path(assets, "Script", "init.lua"), bootstrap(entry)) then -- 105
		fail("无法写入游戏入口", "Could not write the game entry") -- 106
	end -- 105
	return useGodot -- 108
end -- 95
_module_0["prepareGame"] = prepareGame -- 95
local resolveTemplate -- 110
resolveTemplate = function(target, template) -- 110
	local cachedExportTemplate, resolveExportTemplate -- 111
	do -- 111
		local _obj_0 = require("Script.Dev.ExportTemplate") -- 111
		cachedExportTemplate, resolveExportTemplate = _obj_0.cachedExportTemplate, _obj_0.resolveExportTemplate -- 111
	end -- 111
	local chooseSource = template and template.chooseSource -- 112
	local lastError -- 113
	while true do -- 114
		do -- 115
			local cached = cachedExportTemplate(target) -- 115
			if cached then -- 115
				return cached -- 116
			end -- 115
		end -- 115
		local source -- 117
		if chooseSource then -- 118
			source = chooseSource(target, lastError) -- 119
			if not source then -- 120
				fail("已取消模板下载", "Template download canceled") -- 121
			end -- 120
		end -- 118
		local result -- 122
		resolveExportTemplate(target, (function(value) -- 123
			result = value -- 123
		end), source, template and template.onProgress) -- 123
		wait(function() -- 124
			return result ~= nil -- 124
		end) -- 124
		if result.folder then -- 125
			if template and template.onProgress then -- 126
				template.onProgress({ -- 127
					progress = 1, -- 127
					source = source -- 127
				}) -- 127
			end -- 126
			return result.folder -- 128
		end -- 125
		if not chooseSource then -- 129
			error(result.message, 0) -- 129
		end -- 129
		lastError = result.message -- 130
	end -- 114
end -- 110
_module_0["resolveTemplate"] = resolveTemplate -- 110
local _anon_func_0 = function(result) -- 159
	if result ~= "" then -- 159
		return result -- 159
	end -- 159
end -- 159
local exportPackage -- 132
exportPackage = function(format, root, entry, stage, signing, template) -- 132
	local packageBuilder = require("dora.game_package") -- 133
	local assets = Path(stage, "assets") -- 134
	if not Content:mkdir(assets) then -- 135
		fail("无法准备游戏资源", "Could not prepare game assets") -- 136
	end -- 135
	local options = { -- 137
		format = format, -- 137
		assets = assets -- 137
	} -- 137
	if format == "android" then -- 138
		options.needsGodot = prepareGame(root, entry, assets) -- 139
		local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 140
		options.template = Path(resolveTemplate("android", template), "dora-ssr-v" .. tostring(version) .. "-android.apk") -- 141
		options.policy = Content:load(Path(Content.assetPath, "Script", "Dev", "ExportPolicy.json")) -- 142
		options.game = signing.game -- 143
		options.password = signing.password -- 144
		options.key = signing.key -- 145
		options.output = Path(stage, "game.apk") -- 146
	else -- 148
		options.needsGodot = copyProject(root, assets, options) -- 148
		options.www = HttpServer.wwwPath -- 149
		options.output = Path(stage, "game.zip") -- 150
	end -- 138
	local success, result -- 151
	local done = false -- 152
	packageBuilder.run(json.encode(options), function(ok, value) -- 153
		success, result = ok, value -- 154
		done = true -- 155
	end) -- 153
	wait(function() -- 156
		return done -- 156
	end) -- 156
	if not success then -- 157
		error(result, 0) -- 157
	end -- 157
	Content:remove(assets) -- 158
	return options.output, _anon_func_0(result) -- 159
end -- 132
_module_0["exportPackage"] = exportPackage -- 132
local windowsGodotLibrary = "dora_godot.dll" -- 161
local windowsRuntimeSource -- 163
windowsRuntimeSource = function(useGodot, template) -- 163
	if App.platform == "Windows" then -- 164
		local exe = App.executablePath -- 165
		local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 166
		if not useGodot or (Content:exist(godot) and not Content:isdir(godot)) then -- 167
			return Content.assetPath, exe -- 168
		end -- 167
	end -- 164
	local folder = resolveTemplate("windows-x64", template) -- 169
	return folder, Path(folder, "Dora.exe") -- 170
end -- 163
local exportWindows -- 172
exportWindows = function(root, fileName, title, destination, template) -- 172
	local name = title:gsub('[\\/:*?"<>|%c]', "_"):match("^%s*(.-)%s*$") -- 173
	if not name or name == "" then -- 174
		name = "Game" -- 174
	end -- 174
	name = "Game-" .. tostring(name) -- 175
	do -- 176
		local last = utf8.offset(name, 61) -- 176
		if last then -- 176
			name = name:sub(1, last - 1) -- 177
		end -- 176
	end -- 176
	local archive = Path(destination, tostring(name) .. "-Windows.zip") -- 178
	local suffix = 2 -- 179
	while Content:exist(archive) do -- 180
		archive = Path(destination, tostring(name) .. "-Windows-" .. tostring(suffix) .. ".zip") -- 181
		suffix = suffix + 1 -- 182
	end -- 180
	local cache = Path(Content.appPath, ".native-export") -- 183
	local stage = Path(cache, "stage-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 184
	local assets = Path(stage, "game") -- 185
	local tempZip = Path(destination, ".dora-export-" .. tostring(Path:getName(stage)) .. ".tmp") -- 186
	local success, result = pcall(function() -- 187
		local id = projectId(root) -- 188
		if not Content:mkdir(assets) then -- 189
			fail("无法创建导出目录", "Could not create the export directory") -- 190
		end -- 189
		local useGodot = prepareGame(root, fileName, assets) -- 191
		local assetRoot, exe = windowsRuntimeSource(useGodot, template) -- 192
		if useGodot then -- 194
			local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 195
			if not (Content:exist(godot) and not Content:isdir(godot)) then -- 196
				fail("此项目需要 Godot，请使用包含 Godot 运行库的 Windows 版 Dora 导出", "Use a Windows build of Dora with Godot to export this project.") -- 197
			end -- 196
			copyFile(godot, Path(assets, windowsGodotLibrary)) -- 198
			local glRoot = Path(Path:getPath(exe), "OpenGL") -- 199
			if Content:exist(Path(glRoot, windowsGodotLibrary)) then -- 200
				copyFile(Path(glRoot, windowsGodotLibrary), Path(assets, "OpenGL", windowsGodotLibrary)) -- 201
				local notices = Path(glRoot, "GodotRuntimeNotices") -- 202
				local _list_0 = Content:getAllFiles(notices) -- 203
				for _index_0 = 1, #_list_0 do -- 203
					local file = _list_0[_index_0] -- 203
					copyFile(Path(notices, file), Path(assets, "OpenGL", "GodotRuntimeNotices", file)) -- 204
				end -- 203
			end -- 200
		end -- 194
		for _index_0 = 1, #runtimeRoots do -- 205
			local item = runtimeRoots[_index_0] -- 205
			local src = Path(assetRoot, item) -- 206
			if Content:isdir(src) then -- 207
				local _list_0 = Content:getAllFiles(src) -- 208
				for _index_1 = 1, #_list_0 do -- 208
					local file = _list_0[_index_1] -- 208
					if item == "Audio" and file == "GeneralUserGS.sf3" then -- 209
						goto _continue_0 -- 209
					end -- 209
					if item == "Image" and file:gsub("\\", "/") == "Mobile/dora-remix-states.png" then -- 210
						goto _continue_0 -- 210
					end -- 210
					copyFile(Path(src, file), Path(assets, item, file)) -- 211
					::_continue_0:: -- 209
				end -- 208
			elseif Content:exist(src) then -- 212
				copyFile(src, Path(assets, item)) -- 213
			end -- 207
		end -- 205
		copyFile(exe, Path(assets, tostring(name) .. ".exe")) -- 214
		if not Content:save(Path(assets, "dora-game-id"), id) then -- 215
			fail("无法写入游戏标识", "Could not write the game ID") -- 216
		end -- 215
		if not Content:zipAsync(assets, tempZip) then -- 217
			fail("无法创建游戏 ZIP", "Could not create the game ZIP") -- 218
		end -- 217
		if not Content:exist(archive) and Content:move(tempZip, archive) then -- 219
			return archive -- 220
		end -- 219
		return fail("无法保存游戏 ZIP", "Could not save the game ZIP") -- 221
	end) -- 187
	if Content:exist(stage) then -- 222
		Content:remove(stage) -- 222
	end -- 222
	if Content:exist(tempZip) then -- 223
		Content:remove(tempZip) -- 223
	end -- 223
	if not success then -- 224
		error(result, 0) -- 224
	end -- 224
	return result -- 225
end -- 172
_module_0["exportWindows"] = exportWindows -- 172
local exportAndroid -- 227
exportAndroid = function(root, fileName, title, templateOptions) -- 227
	local dispatch = require("dora.android_game_export") -- 228
	local stage = Path(Content.appPath, ".native-export", "android-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 229
	local success, result = pcall(function() -- 230
		if not Content:mkdir(stage) then -- 231
			fail("无法创建导出目录", "Could not create the export directory") -- 232
		end -- 231
		local useGodot = prepareGame(root, fileName, Path(stage, "assets")) -- 233
		local hasTemplate = require("dora.android_has_export_template") -- 234
		if not hasTemplate(useGodot) then -- 235
			local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 236
			local template = resolveTemplate("android", templateOptions) -- 237
			copyFile(Path(template, "dora-ssr-v" .. tostring(version) .. "-android.apk"), Path(stage, "template.apk")) -- 238
		end -- 235
		if not dispatch(stage, projectId(root), title, useGodot) then -- 239
			return fail("无法打开 APK 导出", "Could not open APK export") -- 240
		end -- 239
	end) -- 230
	if not success then -- 241
		if Content:exist(stage) then -- 242
			Content:remove(stage) -- 242
		end -- 242
		return error(result, 0) -- 243
	end -- 241
end -- 227
_module_0["exportAndroid"] = exportAndroid -- 227
return _module_0 -- 1
