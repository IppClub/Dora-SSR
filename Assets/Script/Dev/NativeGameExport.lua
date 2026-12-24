-- [yue]: Script/Dev/NativeGameExport.yue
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
copyProject = function(root, folder) -- 15
	local _list_0 = Content:getAllFiles(root) -- 17
	for _index_0 = 1, #_list_0 do -- 17
		local file = _list_0[_index_0] -- 17
		if projectFileAllowed(file) then -- 18
			copyFile(Path(root, file), Path(folder, file)) -- 19
		end -- 18
	end -- 17
	return needsGodot(folder) -- 20
end -- 15
local projectId -- 22
projectId = function(root) -- 22
	local metadata = Path(root, ".dora") -- 23
	local file = Path(metadata, "native-export-id") -- 24
	if Content:exist(file) then -- 25
		local id = Content:load(file) -- 26
		if id and #id == 32 and id:match("^[0-9a-f]+$") then -- 27
			return id -- 27
		end -- 27
		fail("项目导出 ID 无效", "Invalid project export ID") -- 28
	end -- 25
	local id = (require("dora.new_game_id"))() -- 29
	Content:mkdir(metadata) -- 30
	if not Content:save(file, id) then -- 31
		fail("无法保存项目导出 ID", "Could not save the project export ID") -- 32
	end -- 31
	return id -- 33
end -- 22
local bootstrap -- 35
bootstrap = function(entry) -- 35
	return [[local Dora = require("Dora")
local Content, Path = Dora.Content, Dora.Path
local root = Path(Content.assetPath, "Game")
local paths = {root, Path(Content.assetPath, "Script", "Lib"), Content.assetPath}
local scripts = Path(root, "Script")
if Content:exist(scripts) then table.insert(paths, 1, scripts) end
Content.searchPaths = paths
local run = require(Path(root, ]] .. string.format("%q", entry) .. [[))
if type(run) == "function" then run() end
]] -- 35
end -- 35
local prepareGame -- 47
prepareGame = function(root, fileName, assets) -- 47
	local entry = Path:getRelative(fileName, root):gsub("\\", "/") -- 48
	if not projectFileAllowed(entry) then -- 49
		fail("游戏入口必须在项目内", "The game entry must be inside the project") -- 50
	end -- 49
	local runnable -- 51
	for _index_0 = 1, #entryExtensions do -- 51
		local ext = entryExtensions[_index_0] -- 51
		if Content:exist(Path(root, tostring(entry) .. "." .. tostring(ext))) then -- 52
			runnable = true -- 52
			break -- 52
		end -- 52
	end -- 51
	if not runnable then -- 53
		fail("请先在 IDE 中编译游戏", "Build the game in the IDE first") -- 54
	end -- 53
	local useGodot = copyProject(root, Path(assets, "Game")) -- 55
	Content:mkdir(Path(assets, "Script")) -- 56
	if not Content:save(Path(assets, "Script", "init.lua"), bootstrap(entry)) then -- 57
		fail("无法写入游戏入口", "Could not write the game entry") -- 58
	end -- 57
	return useGodot -- 60
end -- 47
_module_0["prepareGame"] = prepareGame -- 47
local resolveTemplate -- 62
resolveTemplate = function(target, template) -- 62
	local cachedExportTemplate, resolveExportTemplate -- 63
	do -- 63
		local _obj_0 = require("Script.Dev.ExportTemplate") -- 63
		cachedExportTemplate, resolveExportTemplate = _obj_0.cachedExportTemplate, _obj_0.resolveExportTemplate -- 63
	end -- 63
	local chooseSource = template and template.chooseSource -- 64
	local lastError -- 65
	while true do -- 66
		do -- 67
			local cached = cachedExportTemplate(target) -- 67
			if cached then -- 67
				return cached -- 68
			end -- 67
		end -- 67
		local source -- 69
		if chooseSource then -- 70
			source = chooseSource(target, lastError) -- 71
			if not source then -- 72
				fail("已取消模板下载", "Template download canceled") -- 73
			end -- 72
		end -- 70
		local result -- 74
		resolveExportTemplate(target, (function(value) -- 75
			result = value -- 75
		end), source, template and template.onProgress) -- 75
		wait(function() -- 76
			return result ~= nil -- 76
		end) -- 76
		if result.folder then -- 77
			if template and template.onProgress then -- 78
				template.onProgress({ -- 79
					progress = 1, -- 79
					source = source -- 79
				}) -- 79
			end -- 78
			return result.folder -- 80
		end -- 77
		if not chooseSource then -- 81
			error(result.message, 0) -- 81
		end -- 81
		lastError = result.message -- 82
	end -- 66
end -- 62
_module_0["resolveTemplate"] = resolveTemplate -- 62
local _anon_func_0 = function(result) -- 111
	if result ~= "" then -- 111
		return result -- 111
	end -- 111
end -- 111
local exportPackage -- 84
exportPackage = function(format, root, entry, stage, signing, template) -- 84
	local packageBuilder = require("dora.game_package") -- 85
	local assets = Path(stage, "assets") -- 86
	if not Content:mkdir(assets) then -- 87
		fail("无法准备游戏资源", "Could not prepare game assets") -- 88
	end -- 87
	local options = { -- 89
		format = format, -- 89
		assets = assets -- 89
	} -- 89
	if format == "android" then -- 90
		options.needsGodot = prepareGame(root, entry, assets) -- 91
		local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 92
		options.template = Path(resolveTemplate("android", template), "dora-ssr-v" .. tostring(version) .. "-android.apk") -- 93
		options.policy = Content:load(Path(Content.assetPath, "Script", "Dev", "ExportPolicy.json")) -- 94
		options.game = signing.game -- 95
		options.password = signing.password -- 96
		options.key = signing.key -- 97
		options.output = Path(stage, "game.apk") -- 98
	else -- 100
		options.needsGodot = copyProject(root, assets) -- 100
		options.www = HttpServer.wwwPath -- 101
		options.output = Path(stage, "game.zip") -- 102
	end -- 90
	local success, result -- 103
	local done = false -- 104
	packageBuilder.run(json.encode(options), function(ok, value) -- 105
		success, result = ok, value -- 106
		done = true -- 107
	end) -- 105
	wait(function() -- 108
		return done -- 108
	end) -- 108
	if not success then -- 109
		error(result, 0) -- 109
	end -- 109
	Content:remove(assets) -- 110
	return options.output, _anon_func_0(result) -- 111
end -- 84
_module_0["exportPackage"] = exportPackage -- 84
local windowsGodotLibrary = "dora_godot.dll" -- 113
local windowsRuntimeSource -- 115
windowsRuntimeSource = function(useGodot, template) -- 115
	if App.platform == "Windows" then -- 116
		local exe = App.executablePath -- 117
		local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 118
		if not useGodot or (Content:exist(godot) and not Content:isdir(godot)) then -- 119
			return Content.assetPath, exe -- 120
		end -- 119
	end -- 116
	local folder = resolveTemplate("windows-x64", template) -- 121
	return folder, Path(folder, "Dora.exe") -- 122
end -- 115
local exportWindows -- 124
exportWindows = function(root, fileName, title, destination, template) -- 124
	local name = title:gsub('[\\/:*?"<>|%c]', "_"):match("^%s*(.-)%s*$") -- 125
	if not name or name == "" then -- 126
		name = "Game" -- 126
	end -- 126
	name = "Game-" .. tostring(name) -- 127
	do -- 128
		local last = utf8.offset(name, 61) -- 128
		if last then -- 128
			name = name:sub(1, last - 1) -- 129
		end -- 128
	end -- 128
	local archive = Path(destination, tostring(name) .. "-Windows.zip") -- 130
	local suffix = 2 -- 131
	while Content:exist(archive) do -- 132
		archive = Path(destination, tostring(name) .. "-Windows-" .. tostring(suffix) .. ".zip") -- 133
		suffix = suffix + 1 -- 134
	end -- 132
	local cache = Path(Content.appPath, ".native-export") -- 135
	local stage = Path(cache, "stage-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 136
	local assets = Path(stage, "game") -- 137
	local tempZip = Path(destination, ".dora-export-" .. tostring(Path:getName(stage)) .. ".tmp") -- 138
	local success, result = pcall(function() -- 139
		local id = projectId(root) -- 140
		if not Content:mkdir(assets) then -- 141
			fail("无法创建导出目录", "Could not create the export directory") -- 142
		end -- 141
		local useGodot = prepareGame(root, fileName, assets) -- 143
		local assetRoot, exe = windowsRuntimeSource(useGodot, template) -- 144
		if useGodot then -- 146
			local godot = Path(Path:getPath(exe), windowsGodotLibrary) -- 147
			if not (Content:exist(godot) and not Content:isdir(godot)) then -- 148
				fail("此项目需要 Godot，请使用包含 Godot 运行库的 Windows 版 Dora 导出", "Use a Windows build of Dora with Godot to export this project.") -- 149
			end -- 148
			copyFile(godot, Path(assets, windowsGodotLibrary)) -- 150
			local glRoot = Path(Path:getPath(exe), "OpenGL") -- 151
			if Content:exist(Path(glRoot, windowsGodotLibrary)) then -- 152
				copyFile(Path(glRoot, windowsGodotLibrary), Path(assets, "OpenGL", windowsGodotLibrary)) -- 153
				local notices = Path(glRoot, "GodotRuntimeNotices") -- 154
				local _list_0 = Content:getAllFiles(notices) -- 155
				for _index_0 = 1, #_list_0 do -- 155
					local file = _list_0[_index_0] -- 155
					copyFile(Path(notices, file), Path(assets, "OpenGL", "GodotRuntimeNotices", file)) -- 156
				end -- 155
			end -- 152
		end -- 146
		for _index_0 = 1, #runtimeRoots do -- 157
			local item = runtimeRoots[_index_0] -- 157
			local src = Path(assetRoot, item) -- 158
			if Content:isdir(src) then -- 159
				local _list_0 = Content:getAllFiles(src) -- 160
				for _index_1 = 1, #_list_0 do -- 160
					local file = _list_0[_index_1] -- 160
					if item == "Audio" and file == "GeneralUserGS.sf3" then -- 161
						goto _continue_0 -- 161
					end -- 161
					if item == "Image" and file:gsub("\\", "/") == "Mobile/dora-remix-states.png" then -- 162
						goto _continue_0 -- 162
					end -- 162
					copyFile(Path(src, file), Path(assets, item, file)) -- 163
					::_continue_0:: -- 161
				end -- 160
			elseif Content:exist(src) then -- 164
				copyFile(src, Path(assets, item)) -- 165
			end -- 159
		end -- 157
		copyFile(exe, Path(assets, tostring(name) .. ".exe")) -- 166
		if not Content:save(Path(assets, "dora-game-id"), id) then -- 167
			fail("无法写入游戏标识", "Could not write the game ID") -- 168
		end -- 167
		if not Content:zipAsync(assets, tempZip) then -- 169
			fail("无法创建游戏 ZIP", "Could not create the game ZIP") -- 170
		end -- 169
		if not Content:exist(archive) and Content:move(tempZip, archive) then -- 171
			return archive -- 172
		end -- 171
		return fail("无法保存游戏 ZIP", "Could not save the game ZIP") -- 173
	end) -- 139
	if Content:exist(stage) then -- 174
		Content:remove(stage) -- 174
	end -- 174
	if Content:exist(tempZip) then -- 175
		Content:remove(tempZip) -- 175
	end -- 175
	if not success then -- 176
		error(result, 0) -- 176
	end -- 176
	return result -- 177
end -- 124
_module_0["exportWindows"] = exportWindows -- 124
local exportAndroid -- 179
exportAndroid = function(root, fileName, title, templateOptions) -- 179
	local dispatch = require("dora.android_game_export") -- 180
	local stage = Path(Content.appPath, ".native-export", "android-" .. tostring(os.time()) .. "-" .. tostring(App.rand)) -- 181
	local success, result = pcall(function() -- 182
		if not Content:mkdir(stage) then -- 183
			fail("无法创建导出目录", "Could not create the export directory") -- 184
		end -- 183
		local useGodot = prepareGame(root, fileName, Path(stage, "assets")) -- 185
		local hasTemplate = require("dora.android_has_export_template") -- 186
		if not hasTemplate(useGodot) then -- 187
			local version = App.version:match("^(%d+%.%d+%.%d+)%.%d+$") -- 188
			local template = resolveTemplate("android", templateOptions) -- 189
			copyFile(Path(template, "dora-ssr-v" .. tostring(version) .. "-android.apk"), Path(stage, "template.apk")) -- 190
		end -- 187
		if not dispatch(stage, projectId(root), title, useGodot) then -- 191
			return fail("无法打开 APK 导出", "Could not open APK export") -- 192
		end -- 191
	end) -- 182
	if not success then -- 193
		if Content:exist(stage) then -- 194
			Content:remove(stage) -- 194
		end -- 194
		return error(result, 0) -- 195
	end -- 193
end -- 179
_module_0["exportAndroid"] = exportAndroid -- 179
return _module_0 -- 1
