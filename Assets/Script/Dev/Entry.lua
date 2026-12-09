-- [yue]: Script/Dev/Entry.yue
local _module_0 = { } -- 1
local _ENV = Dora(Dora.ImGui) -- 9
local App <const> = App -- 11
local ShowConsole <const> = ShowConsole -- 11
local _G <const> = _G -- 11
local package <const> = package -- 11
local Dora <const> = Dora -- 11
local Content <const> = Content -- 11
local Path <const> = Path -- 11
local DB <const> = DB -- 11
local type <const> = type -- 11
local Log <const> = Log -- 11
local tostring <const> = tostring -- 11
local math <const> = math -- 11
local View <const> = View -- 11
local Director <const> = Director -- 11
local Size <const> = Size -- 11
local Vec2 <const> = Vec2 -- 11
local Controller <const> = Controller -- 11
local Color <const> = Color -- 11
local Buffer <const> = Buffer -- 11
local os <const> = os -- 11
local thread <const> = thread -- 11
local sleep <const> = sleep -- 11
local yue <const> = yue -- 11
local SetDefaultFont <const> = SetDefaultFont -- 11
local table <const> = table -- 11
local json <const> = json -- 11
local Cache <const> = Cache -- 11
local Texture2D <const> = Texture2D -- 11
local pairs <const> = pairs -- 11
local string <const> = string -- 11
local print <const> = print -- 11
local xml <const> = xml -- 11
local teal <const> = teal -- 11
local wait <const> = wait -- 11
local HttpServer <const> = HttpServer -- 11
local pcall <const> = pcall -- 11
local tolua <const> = tolua -- 11
local Routine <const> = Routine -- 11
local Entity <const> = Entity -- 11
local Platformer <const> = Platformer -- 11
local Audio <const> = Audio -- 11
local ubox <const> = ubox -- 11
local collectgarbage <const> = collectgarbage -- 11
local Wasm <const> = Wasm -- 11
local once <const> = once -- 11
local emit <const> = emit -- 11
local HttpClient <const> = HttpClient -- 11
local Profiler <const> = Profiler -- 11
local xpcall <const> = xpcall -- 11
local debug <const> = debug -- 11
local AlignNode <const> = AlignNode -- 11
local Label <const> = Label -- 11
local ImGui <const> = ImGui -- 11
local setmetatable <const> = setmetatable -- 11
local ipairs <const> = ipairs -- 11
local threadLoop <const> = threadLoop -- 11
local Keyboard <const> = Keyboard -- 11
local coroutine <const> = coroutine -- 11
local rawset <const> = rawset -- 11
local getmetatable <const> = getmetatable -- 11
App.idled = true -- 13
App.devMode = true -- 14
ShowConsole(true) -- 15
local moduleCache = { } -- 17
local oldRequire = _G.require -- 18
local require -- 19
require = function(path) -- 19
	local loaded = package.loaded[path] -- 20
	if loaded == nil then -- 21
		if not (path == "lualib_bundle" or path == "Script.Dev.AgentHost" or path == "Script.Dev.AgentStoragePanel" or path:match("^Agent[./]")) then -- 24
			moduleCache[#moduleCache + 1] = path -- 25
		end -- 24
		return oldRequire(path) -- 26
	end -- 21
	return loaded -- 27
end -- 19
_G.require = require -- 28
Dora.require = require -- 29
local searchPaths = Content.searchPaths -- 31
local useChinese = (App.locale:match("^zh") ~= nil) -- 33
local updateLocale -- 34
updateLocale = function() -- 34
	useChinese = (App.locale:match("^zh") ~= nil) -- 35
	searchPaths[#searchPaths] = Path(Content.assetPath, "Script", "Lib", "Dora", useChinese and "zh-Hans" or "en") -- 36
	Content.searchPaths = searchPaths -- 37
end -- 34
local isDesktop -- 39
do -- 39
	local _val_0 = App.platform -- 39
	isDesktop = "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 39
end -- 39
if DB:exist("Config") then -- 41
	do -- 42
		local _exp_0 = DB:query("select value_str from Config where name = 'locale'") -- 42
		local _type_0 = type(_exp_0) -- 43
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 43
		if _tab_0 then -- 43
			local locale -- 43
			do -- 43
				local _obj_0 = _exp_0[1] -- 43
				local _type_1 = type(_obj_0) -- 43
				if "table" == _type_1 or "userdata" == _type_1 then -- 43
					locale = _obj_0[1] -- 43
				end -- 43
			end -- 43
			if locale ~= nil then -- 43
				if App.locale ~= locale then -- 43
					App.locale = locale -- 44
					updateLocale() -- 45
				end -- 43
			end -- 43
		end -- 42
	end -- 42
	if isDesktop then -- 46
		local _exp_0 = DB:query("select value_str from Config where name = 'writablePath'") -- 47
		local _type_0 = type(_exp_0) -- 48
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 48
		if _tab_0 then -- 48
			local writablePath -- 48
			do -- 48
				local _obj_0 = _exp_0[1] -- 48
				local _type_1 = type(_obj_0) -- 48
				if "table" == _type_1 or "userdata" == _type_1 then -- 48
					writablePath = _obj_0[1] -- 48
				end -- 48
			end -- 48
			if writablePath ~= nil then -- 48
				if writablePath ~= "" and Content:exist(writablePath) and Content:isdir(writablePath) then -- 49
					Content.writablePath = writablePath -- 50
				else -- 52
					Log("Warning", "saved writable path \"" .. tostring(writablePath) .. "\" is unavailable; using \"" .. tostring(Content.writablePath) .. "\" instead") -- 52
					if not DB:exec("update Config set value_str = ? where name = ?", { -- 53
						Content.writablePath, -- 53
						"writablePath" -- 53
					}) then -- 53
						Log("Warning", "failed to persist the fallback writable path") -- 54
					end -- 53
				end -- 49
			end -- 48
		end -- 47
	end -- 46
end -- 41
local Config = require("Config") -- 56
if App.platform == "Emscripten" then -- 58
	Dora.globals.webProjects = oldRequire("Script.Dev.WebProjects") -- 58
end -- 58
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "showPreview", "mobileFeed", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
config:load() -- 98
oldRequire("Dev.ImportIDE") -- 101
if not (config.webIDEEnabled ~= nil) then -- 103
	config.webIDEEnabled = true -- 104
end -- 103
App.webIDEEnabled = config.webIDEEnabled -- 105
if not (config.writablePath ~= nil) then -- 107
	config.writablePath = Content.appPath -- 108
end -- 107
if not (config.webIDEConnected ~= nil) then -- 110
	config.webIDEConnected = false -- 111
end -- 110
if (config.fpsLimited ~= nil) then -- 113
	App.fpsLimited = config.fpsLimited -- 114
else -- 116
	config.fpsLimited = App.fpsLimited -- 116
end -- 113
if (config.targetFPS ~= nil) then -- 118
	App.targetFPS = math.floor(config.targetFPS) -- 119
else -- 121
	config.targetFPS = App.targetFPS -- 121
end -- 118
if (config.vsync ~= nil) then -- 123
	View.vsync = config.vsync -- 124
else -- 126
	config.vsync = View.vsync -- 126
end -- 123
if (config.fixedFPS ~= nil) then -- 128
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 129
else -- 131
	config.fixedFPS = Director.scheduler.fixedFPS -- 131
end -- 128
if not (config.showPreview ~= nil) then -- 133
	config.showPreview = true -- 134
end -- 133
if not (config.mobileFeed ~= nil) then -- 136
	local _val_0 = App.platform -- 137
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 137
end -- 136
if not (config.webIDETourCompleted ~= nil) then -- 139
	config.webIDETourCompleted = false -- 140
end -- 139
local showEntry = true -- 143
isDesktop = false -- 145
if (function() -- 146
	local _val_0 = App.platform -- 146
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 146
end)() then -- 146
	isDesktop = true -- 147
	if config.fullScreen then -- 148
		App.fullScreen = true -- 149
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 150
		local size = Size(config.winWidth, config.winHeight) -- 151
		if App.winSize ~= size then -- 152
			App.winSize = size -- 153
		end -- 152
		local winX, winY -- 154
		do -- 154
			local _obj_0 = App.winPosition -- 154
			winX, winY = _obj_0.x, _obj_0.y -- 154
		end -- 154
		if (config.winX ~= nil) then -- 155
			winX = config.winX -- 156
		else -- 158
			config.winX = -1 -- 158
		end -- 155
		if (config.winY ~= nil) then -- 159
			winY = config.winY -- 160
		else -- 162
			config.winY = -1 -- 162
		end -- 159
		App.winPosition = Vec2(winX, winY) -- 163
	end -- 148
	if (config.alwaysOnTop ~= nil) then -- 164
		App.alwaysOnTop = config.alwaysOnTop -- 165
	else -- 167
		config.alwaysOnTop = false -- 167
	end -- 164
	if (config.virtualGamepadEnabled ~= nil) then -- 168
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 169
	else -- 171
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 171
	end -- 168
end -- 146
if (config.themeColor ~= nil) then -- 173
	App.themeColor = Color(config.themeColor) -- 174
else -- 176
	config.themeColor = App.themeColor:toARGB() -- 176
end -- 173
if not (config.locale ~= nil) then -- 178
	config.locale = App.locale -- 179
end -- 178
local showStats = false -- 181
if (config.showStats ~= nil) then -- 182
	showStats = config.showStats -- 183
else -- 185
	config.showStats = showStats -- 185
end -- 182
local showConsole = false -- 187
if (config.showConsole ~= nil) then -- 188
	showConsole = config.showConsole -- 189
else -- 191
	config.showConsole = showConsole -- 191
end -- 188
local showFooter = true -- 193
if (config.showFooter ~= nil) then -- 194
	showFooter = config.showFooter -- 195
else -- 197
	config.showFooter = showFooter -- 197
end -- 194
local setFooterVisible -- 199
setFooterVisible = function(visible) -- 199
	if visible == nil then -- 199
		visible = true -- 199
	end -- 199
	showFooter = visible -- 200
	config.showFooter = showFooter -- 201
end -- 199
_module_0["setFooterVisible"] = setFooterVisible -- 199
local filterBuf = Buffer(20) -- 203
if (config.filter ~= nil) then -- 204
	filterBuf.text = config.filter -- 205
else -- 207
	config.filter = "" -- 207
end -- 204
local engineDev = false -- 209
if (config.engineDev ~= nil) then -- 210
	engineDev = config.engineDev -- 211
else -- 213
	config.engineDev = engineDev -- 213
end -- 210
if (config.webProfiler ~= nil) then -- 215
	Director.profilerSending = config.webProfiler -- 216
else -- 218
	config.webProfiler = true -- 218
	Director.profilerSending = true -- 219
end -- 215
if not (config.drawerWidth ~= nil) then -- 221
	config.drawerWidth = 200 -- 222
end -- 221
_module_0.getConfig = function() -- 224
	return config -- 224
end -- 224
_module_0.getEngineDev = function() -- 225
	if not App.debugging then -- 226
		return false -- 226
	end -- 226
	return config.engineDev -- 227
end -- 225
local _anon_func_0 = function() -- 232
	local _val_0 = App.platform -- 232
	return "Windows" == _val_0 or "Linux" == _val_0 or "macOS" == _val_0 -- 232
end -- 232
_module_0.connectWebIDE = function(embedded) -- 229
	if embedded == nil then -- 229
		embedded = false -- 229
	end -- 229
	if not config.webIDEConnected then -- 230
		config.webIDEConnected = true -- 231
		if not embedded and _anon_func_0() then -- 232
			local ratio = App.winSize.width / App.visualSize.width -- 233
			App.winSize = Size(640 * ratio, 480 * ratio) -- 234
		end -- 232
	end -- 230
end -- 229
local updateState = nil -- 237
local checkForUpdates -- 238
do -- 238
	local updateSceneCache = moduleCache -- 239
	moduleCache = { } -- 240
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 241
	moduleCache = updateSceneCache -- 242
	updateState = updater.getState() -- 244
	if config.updateNotificationVersion ~= App.version then -- 245
		config.updateNotification = false -- 246
	end -- 245
	config.updateNotificationVersion = App.version -- 247
	updateState.available = config.updateNotification == true -- 248
	local publishUpdateState -- 249
	publishUpdateState = function(state) -- 249
		updateState = state -- 250
		config.updateNotification = state.available -- 251
		config.updateNotificationVersion = App.version -- 252
		config.ignoredUpdateVersion = state.ignoredVersion -- 253
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 254
			config.lastUpdateCheck = state.checkedAt -- 255
		end -- 254
	end -- 249
	updater.bindEntryState((function() -- 256
		return updateState -- 256
	end), publishUpdateState, config.ignoredUpdateVersion) -- 256
	checkForUpdates = function(manual, source) -- 257
		if manual == nil then -- 257
			manual = true -- 257
		end -- 257
		if source == nil then -- 257
			source = nil -- 257
		end -- 257
		if not manual then -- 258
			if App.platform == "Emscripten" then -- 259
				return false -- 259
			end -- 259
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 260
				return false -- 261
			end -- 260
		end -- 258
		return updater.checkForUpdates(source) -- 262
	end -- 257
end -- 238
_module_0.getUpdateState = function() -- 263
	return updateState -- 263
end -- 263
_module_0.checkForUpdates = checkForUpdates -- 264
thread(function() -- 265
	sleep(2) -- 266
	return checkForUpdates(false) -- 267
end) -- 265
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 269
do -- 269
	local _obj_0 = require("Utils") -- 269
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 269
end -- 269
local yueext = yue.options.extension -- 270
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 272
local building = false -- 274
local getAllFiles -- 276
getAllFiles = function(path, exts, recursive) -- 276
	if recursive == nil then -- 276
		recursive = true -- 276
	end -- 276
	local filters = Set(exts) -- 277
	local files -- 278
	if recursive then -- 278
		files = Content:getAllFiles(path) -- 279
	else -- 281
		files = Content:getFiles(path) -- 281
	end -- 278
	local _accum_0 = { } -- 282
	local _len_0 = 1 -- 282
	for _index_0 = 1, #files do -- 282
		local file = files[_index_0] -- 282
		if not filters[Path:getExt(file)] then -- 283
			goto _continue_0 -- 283
		end -- 283
		_accum_0[_len_0] = file -- 284
		_len_0 = _len_0 + 1 -- 283
		::_continue_0:: -- 283
	end -- 282
	return _accum_0 -- 282
end -- 276
_module_0["getAllFiles"] = getAllFiles -- 276
local getFileEntries -- 286
getFileEntries = function(path, recursive, excludeFiles) -- 286
	if recursive == nil then -- 286
		recursive = true -- 286
	end -- 286
	if excludeFiles == nil then -- 286
		excludeFiles = nil -- 286
	end -- 286
	local entries = { } -- 287
	local excludes -- 288
	if excludeFiles then -- 288
		excludes = Set(excludeFiles) -- 289
	end -- 288
	local _list_0 = getAllFiles(path, { -- 290
		"lua", -- 290
		"xml", -- 290
		yueext, -- 290
		"tl" -- 290
	}, recursive) -- 290
	for _index_0 = 1, #_list_0 do -- 290
		local file = _list_0[_index_0] -- 290
		local entryName = Path:getName(file) -- 291
		if excludes and excludes[entryName] then -- 292
			goto _continue_0 -- 293
		end -- 292
		local fileName = Path:replaceExt(file, "") -- 294
		fileName = Path(path, fileName) -- 295
		local entryAdded -- 296
		for _index_1 = 1, #entries do -- 296
			local _des_0 = entries[_index_1] -- 296
			local ename, efile = _des_0.entryName, _des_0.fileName -- 296
			if entryName == ename and efile == fileName then -- 297
				entryAdded = true -- 297
				break -- 297
			end -- 297
		end -- 296
		if entryAdded then -- 298
			goto _continue_0 -- 298
		end -- 298
		local entry = { -- 299
			entryName = entryName, -- 299
			fileName = fileName -- 299
		} -- 299
		entries[#entries + 1] = entry -- 300
		::_continue_0:: -- 291
	end -- 290
	table.sort(entries, function(a, b) -- 301
		return a.entryName < b.entryName -- 301
	end) -- 301
	return entries -- 302
end -- 286
local allEntries = { -- 304
	dirty = { }, -- 304
	hasDirty = false, -- 304
	runId = 0 -- 304
} -- 304
local _anon_func_1 = function(file) -- 350
	local _val_0 = Path:getExt(file) -- 350
	return "ts" == _val_0 or "tsx" == _val_0 -- 350
end -- 350
allEntries.scanDir = function(path, dir, noPreview) -- 306
	if noPreview == nil then -- 306
		noPreview = false -- 306
	end -- 306
	local entries = { } -- 307
	if not dir:match("^%.") then -- 308
		local root = Path(path, dir) -- 309
		local imported = Content:exist(Path(root, ".git", "dora-import-repository")) -- 310
		local exts = { -- 311
			"lua", -- 311
			"xml", -- 311
			yueext, -- 311
			"tl", -- 311
			"wasm" -- 311
		} -- 311
		if imported then -- 312
			exts[#exts + 1] = "ts" -- 313
			exts[#exts + 1] = "tsx" -- 314
		end -- 312
		local _list_0 = getAllFiles(root, exts) -- 315
		for _index_0 = 1, #_list_0 do -- 315
			local file = _list_0[_index_0] -- 315
			if "init" == Path:getName(file):lower() then -- 316
				local fileName = Path:replaceExt(file, "") -- 317
				fileName = Path(path, dir, fileName) -- 318
				local projectPath = Path:getPath(fileName) -- 319
				local repoFile = Path(projectPath, ".dora", "repo.json") -- 320
				local repo = nil -- 321
				if Content:exist(repoFile) then -- 322
					local str = Content:load(repoFile) -- 323
					if str then -- 323
						repo = json.decode(str) -- 324
					end -- 323
				end -- 322
				local entryName = Path:getName(projectPath) -- 325
				local entryAdded -- 326
				for _index_1 = 1, #entries do -- 326
					local _des_0 = entries[_index_1] -- 326
					local ename, efile = _des_0.entryName, _des_0.fileName -- 326
					if entryName == ename and efile == fileName then -- 327
						entryAdded = true -- 327
						break -- 327
					end -- 327
				end -- 326
				if entryAdded then -- 328
					goto _continue_0 -- 328
				end -- 328
				local examples = { } -- 329
				local tests = { } -- 330
				local examplePath = Path(path, dir, Path:getPath(file), "Example") -- 331
				if Content:exist(examplePath) then -- 332
					local _list_1 = getFileEntries(examplePath) -- 333
					for _index_1 = 1, #_list_1 do -- 333
						local _des_0 = _list_1[_index_1] -- 333
						local name, ePath = _des_0.entryName, _des_0.fileName -- 333
						local entry = { -- 335
							entryName = name, -- 335
							fileName = Path(path, dir, Path:getPath(file), ePath), -- 336
							workDir = projectPath -- 337
						} -- 334
						examples[#examples + 1] = entry -- 339
					end -- 333
				end -- 332
				local testPath = Path(path, dir, Path:getPath(file), "Test") -- 340
				if Content:exist(testPath) then -- 341
					local _list_1 = getFileEntries(testPath) -- 342
					for _index_1 = 1, #_list_1 do -- 342
						local _des_0 = _list_1[_index_1] -- 342
						local name, tPath = _des_0.entryName, _des_0.fileName -- 342
						local entry = { -- 344
							entryName = name, -- 344
							fileName = Path(path, dir, Path:getPath(file), tPath), -- 345
							workDir = projectPath -- 346
						} -- 343
						tests[#tests + 1] = entry -- 348
					end -- 342
				end -- 341
				local entry = { -- 349
					entryName = entryName, -- 349
					fileName = fileName, -- 349
					projectPath = projectPath, -- 349
					examples = examples, -- 349
					tests = tests, -- 349
					repo = repo -- 349
				} -- 349
				entry.needsBuild = imported and _anon_func_1(file) and not Content:exist(fileName .. ".lua") -- 350
				local bannerFile -- 351
				do -- 351
					local _val_0 -- 351
					repeat -- 351
						if noPreview then -- 352
							_val_0 = nil -- 352
							break -- 352
						end -- 352
						if not config.showPreview then -- 353
							_val_0 = nil -- 353
							break -- 353
						end -- 353
						local f = Path(projectPath, ".dora", "banner.jpg") -- 354
						if Content:exist(f) then -- 355
							_val_0 = f -- 355
							break -- 355
						end -- 355
						f = Path(projectPath, ".dora", "banner.png") -- 356
						if Content:exist(f) then -- 357
							_val_0 = f -- 357
							break -- 357
						end -- 357
						f = Path(projectPath, "Image", "banner.jpg") -- 358
						if Content:exist(f) then -- 359
							_val_0 = f -- 359
							break -- 359
						end -- 359
						f = Path(projectPath, "Image", "banner.png") -- 360
						if Content:exist(f) then -- 361
							_val_0 = f -- 361
							break -- 361
						end -- 361
						f = Path(Content.assetPath, "Image", "banner.jpg") -- 362
						if Content:exist(f) then -- 363
							_val_0 = f -- 363
							break -- 363
						end -- 363
					until true -- 351
					bannerFile = _val_0 -- 351
				end -- 351
				if bannerFile then -- 365
					entry.bannerFile = bannerFile -- 368
					thread(function() -- 369
						if Cache:loadAsync(bannerFile) then -- 370
							local bannerTex = Texture2D(bannerFile) -- 371
							if bannerTex then -- 371
								entry.bannerTex = bannerTex -- 372
							end -- 371
						end -- 370
					end) -- 369
				end -- 365
				entries[#entries + 1] = entry -- 373
			end -- 316
			::_continue_0:: -- 316
		end -- 315
		if isDesktop and #entries == 0 then -- 374
			local GodotProject = require("Script.Dev.GodotProject") -- 375
			if GodotProject.find(root) then -- 376
				local repo -- 377
				if Content:exist(Path(root, ".dora", "repo.json")) then -- 377
					repo = json.decode(Content:load(Path(root, ".dora", "repo.json"))) -- 378
				end -- 377
				entries[#entries + 1] = { -- 379
					entryName = dir, -- 379
					fileName = Path(root, "project.godot"), -- 379
					projectPath = root, -- 379
					workDir = root, -- 379
					repo = repo -- 379
				} -- 379
			end -- 376
		end -- 374
	end -- 308
	return entries -- 380
end -- 306
local getProjectEntries -- 382
getProjectEntries = function(path, noPreview) -- 382
	if noPreview == nil then -- 382
		noPreview = false -- 382
	end -- 382
	local entries = { } -- 383
	local _list_0 = Content:getDirs(path) -- 384
	for _index_0 = 1, #_list_0 do -- 384
		local dir = _list_0[_index_0] -- 384
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 385
		for _index_1 = 1, #_list_1 do -- 385
			local entry = _list_1[_index_1] -- 385
			entries[#entries + 1] = entry -- 386
		end -- 385
	end -- 384
	table.sort(entries, function(a, b) -- 387
		return a.entryName < b.entryName -- 387
	end) -- 387
	return entries -- 388
end -- 382
_module_0["getProjectEntries"] = getProjectEntries -- 382
local gamesInDev -- 390
local doraTools -- 391
local isToolEntry -- 393
isToolEntry = function(entry) -- 393
	do -- 394
		local _type_0 = type(entry) -- 394
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 394
		if _tab_0 then -- 394
			local categories -- 394
			do -- 394
				local _obj_0 = entry.repo -- 394
				local _type_1 = type(_obj_0) -- 394
				if "table" == _type_1 or "userdata" == _type_1 then -- 394
					categories = _obj_0.categories -- 394
				end -- 394
			end -- 394
			if categories ~= nil then -- 394
				for _index_0 = 1, #categories do -- 395
					local category = categories[_index_0] -- 395
					if "string" == type(category) and category:lower() == "tool" then -- 396
						return true -- 397
					end -- 396
				end -- 395
			end -- 394
		end -- 394
	end -- 394
	return false -- 393
end -- 393
local getEntryTitle -- 399
getEntryTitle = function(entry) -- 399
	local title -- 400
	do -- 400
		local repo = entry.repo -- 400
		if repo then -- 400
			if repo.title and "table" == type(repo.title) then -- 401
				if useChinese then -- 402
					title = repo.title.zh -- 402
				else -- 402
					title = repo.title.en -- 402
				end -- 402
			end -- 401
		end -- 400
	end -- 400
	if title ~= nil then -- 403
		return title -- 403
	else -- 403
		return entry.entryName -- 403
	end -- 403
end -- 399
allEntries.rebuildEntries = function() -- 405
	gamesInDev = { } -- 406
	do -- 407
		local _accum_0 = { } -- 407
		local _len_0 = 1 -- 407
		local _list_0 = allEntries.builtinTools -- 407
		for _index_0 = 1, #_list_0 do -- 407
			local tool = _list_0[_index_0] -- 407
			_accum_0[_len_0] = tool -- 407
			_len_0 = _len_0 + 1 -- 407
		end -- 407
		doraTools = _accum_0 -- 407
	end -- 407
	local _list_0 = allEntries.projectEntries -- 408
	for _index_0 = 1, #_list_0 do -- 408
		local entry = _list_0[_index_0] -- 408
		if isToolEntry(entry) then -- 409
			entry.kind = "tool" -- 410
			doraTools[#doraTools + 1] = entry -- 411
		else -- 413
			entry.kind = "game" -- 413
			gamesInDev[#gamesInDev + 1] = entry -- 414
		end -- 409
	end -- 408
	for i = #allEntries, 1, -1 do -- 415
		allEntries[i] = nil -- 416
	end -- 415
	for _index_0 = 1, #gamesInDev do -- 417
		local game = gamesInDev[_index_0] -- 417
		allEntries[#allEntries + 1] = game -- 418
		local examples, tests = game.examples, game.tests -- 419
		for _index_1 = 1, #examples do -- 420
			local example = examples[_index_1] -- 420
			allEntries[#allEntries + 1] = example -- 421
		end -- 420
		for _index_1 = 1, #tests do -- 422
			local test = tests[_index_1] -- 422
			allEntries[#allEntries + 1] = test -- 423
		end -- 422
	end -- 417
end -- 405
local updateEntries -- 425
updateEntries = function() -- 425
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 426
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 427
	local _list_0 = allEntries.builtinTools -- 428
	for _index_0 = 1, #_list_0 do -- 428
		local tool = _list_0[_index_0] -- 428
		tool.kind = "tool" -- 429
		tool.builtin = true -- 430
		if tool.entryName == "RepositoryImporter" then -- 431
			tool.repo = { -- 432
				title = { -- 432
					en = "Import repository", -- 432
					zh = "从仓库导入" -- 432
				} -- 432
			} -- 432
		end -- 431
	end -- 428
	return allEntries.rebuildEntries() -- 433
end -- 425
allEntries.refreshDirtyProjects = function() -- 435
	if not allEntries.hasDirty then -- 436
		return -- 436
	end -- 436
	local dirty = allEntries.dirty -- 437
	allEntries.dirty = { } -- 438
	allEntries.hasDirty = false -- 439
	for projectPath in pairs(dirty) do -- 440
		do -- 441
			local _accum_0 = { } -- 441
			local _len_0 = 1 -- 441
			local _list_0 = allEntries.projectEntries -- 441
			for _index_0 = 1, #_list_0 do -- 441
				local entry = _list_0[_index_0] -- 441
				if entry.projectPath ~= projectPath then -- 441
					_accum_0[_len_0] = entry -- 441
					_len_0 = _len_0 + 1 -- 441
				end -- 441
			end -- 441
			allEntries.projectEntries = _accum_0 -- 441
		end -- 441
		local parentPath = Path:getPath(projectPath) -- 442
		local dir = Path:getFilename(projectPath) -- 443
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 444
		for _index_0 = 1, #_list_0 do -- 444
			local entry = _list_0[_index_0] -- 444
			if entry.projectPath == projectPath then -- 445
				do -- 446
					local _obj_0 = allEntries.projectEntries -- 446
					_obj_0[#_obj_0 + 1] = entry -- 446
				end -- 446
				break -- 447
			end -- 445
		end -- 444
	end -- 440
	table.sort(allEntries.projectEntries, function(a, b) -- 448
		return a.entryName < b.entryName -- 448
	end) -- 448
	return allEntries.rebuildEntries() -- 449
end -- 435
updateEntries() -- 451
local getLaunchEntries -- 453
getLaunchEntries = function(refresh) -- 453
	if refresh == nil then -- 453
		refresh = false -- 453
	end -- 453
	if refresh then -- 454
		updateEntries() -- 454
	end -- 454
	local toInfo -- 455
	toInfo = function(entry, kind) -- 455
		local file = entry.fileName -- 456
		local asProj = not entry.builtin -- 457
		return { -- 459
			name = getEntryTitle(entry), -- 459
			file = file, -- 460
			kind = kind, -- 461
			asProj = asProj -- 462
		} -- 458
	end -- 455
	local games -- 464
	do -- 464
		local _accum_0 = { } -- 464
		local _len_0 = 1 -- 464
		for _index_0 = 1, #gamesInDev do -- 464
			local game = gamesInDev[_index_0] -- 464
			_accum_0[_len_0] = toInfo(game, "game") -- 464
			_len_0 = _len_0 + 1 -- 464
		end -- 464
		games = _accum_0 -- 464
	end -- 464
	local tools -- 465
	do -- 465
		local _accum_0 = { } -- 465
		local _len_0 = 1 -- 465
		for _index_0 = 1, #doraTools do -- 465
			local tool = doraTools[_index_0] -- 465
			_accum_0[_len_0] = toInfo(tool, "tool") -- 465
			_len_0 = _len_0 + 1 -- 465
		end -- 465
		tools = _accum_0 -- 465
	end -- 465
	return { -- 466
		games = games, -- 466
		tools = tools -- 466
	} -- 466
end -- 453
_module_0["getLaunchEntries"] = getLaunchEntries -- 453
local _anon_func_2 = function(entry, useChinese) -- 483
	local _obj_0 = entry.repo -- 483
	if _obj_0 ~= nil then -- 483
		local _obj_1 = _obj_0.description -- 483
		if _obj_1 ~= nil then -- 483
			return _obj_1[useChinese and "zh" or "en"] -- 483
		end -- 483
		return nil -- 483
	end -- 483
	return nil -- 483
end -- 483
local getMobileFeedEntries -- 468
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 468
	if refresh == nil then -- 468
		refresh = false -- 468
	end -- 468
	if dirtyProjectPath == nil then -- 468
		dirtyProjectPath = nil -- 468
	end -- 468
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 469
		allEntries.dirty[dirtyProjectPath] = true -- 470
		allEntries.hasDirty = true -- 471
	end -- 469
	if refresh then -- 472
		allEntries.dirty = { } -- 473
		allEntries.hasDirty = false -- 474
		updateEntries() -- 475
	else -- 477
		allEntries.refreshDirtyProjects() -- 477
	end -- 472
	local items = { } -- 478
	for _index_0 = 1, #gamesInDev do -- 479
		local entry = gamesInDev[_index_0] -- 479
		items[#items + 1] = { -- 481
			id = entry.entryName, -- 481
			title = getEntryTitle(entry), -- 482
			description = _anon_func_2(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 483
			fileName = entry.fileName, -- 484
			workDir = Path:getPath(entry.fileName), -- 485
			bannerFile = entry.bannerFile, -- 486
			needsBuild = entry.needsBuild, -- 487
			kind = "local" -- 488
		} -- 480
	end -- 479
	return items -- 490
end -- 468
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 468
local doCompile -- 492
doCompile = function(minify) -- 492
	if building then -- 493
		return -- 493
	end -- 493
	building = true -- 494
	local startTime = App.runningTime -- 495
	local luaFiles = { } -- 496
	local yueFiles = { } -- 497
	local xmlFiles = { } -- 498
	local tlFiles = { } -- 499
	local writablePath = Content.writablePath -- 500
	local buildPaths = { -- 502
		{ -- 503
			Content.assetPath, -- 503
			Path(writablePath, ".build"), -- 504
			"" -- 505
		} -- 502
	} -- 501
	for _index_0 = 1, #gamesInDev do -- 508
		local _des_0 = gamesInDev[_index_0] -- 508
		local fileName = _des_0.fileName -- 508
		local gamePath = Path:getPath(Path:getRelative(fileName, writablePath)) -- 509
		buildPaths[#buildPaths + 1] = { -- 511
			Path(writablePath, gamePath), -- 511
			Path(writablePath, ".build", gamePath), -- 512
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 513
			gamePath -- 514
		} -- 510
	end -- 508
	for _index_0 = 1, #buildPaths do -- 515
		local _des_0 = buildPaths[_index_0] -- 515
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 515
		if not Content:exist(inputPath) then -- 516
			goto _continue_0 -- 516
		end -- 516
		local _list_0 = getAllFiles(inputPath, { -- 518
			"lua" -- 518
		}) -- 518
		for _index_1 = 1, #_list_0 do -- 518
			local file = _list_0[_index_1] -- 518
			luaFiles[#luaFiles + 1] = { -- 520
				file, -- 520
				Path(inputPath, file), -- 521
				Path(outputPath, file), -- 522
				gamePath -- 523
			} -- 519
		end -- 518
		local _list_1 = getAllFiles(inputPath, { -- 525
			yueext -- 525
		}) -- 525
		for _index_1 = 1, #_list_1 do -- 525
			local file = _list_1[_index_1] -- 525
			yueFiles[#yueFiles + 1] = { -- 527
				file, -- 527
				Path(inputPath, file), -- 528
				Path(outputPath, Path:replaceExt(file, "lua")), -- 529
				searchPath, -- 530
				gamePath -- 531
			} -- 526
		end -- 525
		local _list_2 = getAllFiles(inputPath, { -- 533
			"xml" -- 533
		}) -- 533
		for _index_1 = 1, #_list_2 do -- 533
			local file = _list_2[_index_1] -- 533
			xmlFiles[#xmlFiles + 1] = { -- 535
				file, -- 535
				Path(inputPath, file), -- 536
				Path(outputPath, Path:replaceExt(file, "lua")), -- 537
				gamePath -- 538
			} -- 534
		end -- 533
		local _list_3 = getAllFiles(inputPath, { -- 540
			"tl" -- 540
		}) -- 540
		for _index_1 = 1, #_list_3 do -- 540
			local file = _list_3[_index_1] -- 540
			if not file:match(".*%.d%.tl$") then -- 541
				tlFiles[#tlFiles + 1] = { -- 543
					file, -- 543
					Path(inputPath, file), -- 544
					Path(outputPath, Path:replaceExt(file, "lua")), -- 545
					searchPath, -- 546
					gamePath -- 547
				} -- 542
			end -- 541
		end -- 540
		::_continue_0:: -- 516
	end -- 515
	local paths -- 549
	do -- 549
		local _tbl_0 = { } -- 549
		local _list_0 = { -- 550
			luaFiles, -- 550
			yueFiles, -- 550
			xmlFiles, -- 550
			tlFiles -- 550
		} -- 550
		for _index_0 = 1, #_list_0 do -- 550
			local files = _list_0[_index_0] -- 550
			for _index_1 = 1, #files do -- 551
				local file = files[_index_1] -- 551
				_tbl_0[Path:getPath(file[3])] = true -- 549
			end -- 549
		end -- 549
		paths = _tbl_0 -- 549
	end -- 549
	for path in pairs(paths) do -- 553
		Content:mkdir(path) -- 553
	end -- 553
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 555
	local fileCount = 0 -- 556
	local errors = { } -- 557
	for _index_0 = 1, #yueFiles do -- 558
		local _des_0 = yueFiles[_index_0] -- 558
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 558
		local filename -- 559
		if gamePath then -- 559
			filename = Path(gamePath, file) -- 559
		else -- 559
			filename = file -- 559
		end -- 559
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 560
			if not codes then -- 561
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 562
				return -- 563
			end -- 561
			local success, result = LintYueGlobals(codes, globals) -- 564
			local yueCodes -- 565
			if not success then -- 566
				yueCodes = Content:load(input) -- 567
				if yueCodes then -- 567
					local CheckTIC80Code -- 568
					do -- 568
						local _obj_0 = require("Utils") -- 568
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 568
					end -- 568
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 569
					if isTIC80 then -- 570
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 571
					end -- 570
				end -- 567
			end -- 566
			if success then -- 572
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 573
			else -- 575
				if yueCodes then -- 575
					local globalErrors = { } -- 576
					for _index_1 = 1, #result do -- 577
						local _des_1 = result[_index_1] -- 577
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 577
						local countLine = 1 -- 578
						local code = "" -- 579
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 580
							if countLine == line then -- 581
								code = lineCode -- 582
								break -- 583
							end -- 581
							countLine = countLine + 1 -- 584
						end -- 580
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 585
					end -- 577
					if #globalErrors > 0 then -- 586
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 586
					end -- 586
				else -- 588
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 588
				end -- 575
				if #errors == 0 then -- 589
					return codes -- 589
				end -- 589
			end -- 572
		end, function(success) -- 560
			if success then -- 590
				print("Yue compiled: " .. tostring(filename)) -- 590
			end -- 590
			fileCount = fileCount + 1 -- 591
		end) -- 560
	end -- 558
	thread(function() -- 593
		for _index_0 = 1, #xmlFiles do -- 594
			local _des_0 = xmlFiles[_index_0] -- 594
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 594
			local filename -- 595
			if gamePath then -- 595
				filename = Path(gamePath, file) -- 595
			else -- 595
				filename = file -- 595
			end -- 595
			local sourceCodes = Content:loadAsync(input) -- 596
			local codes, err = xml.tolua(sourceCodes) -- 597
			if not codes then -- 598
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 599
			else -- 601
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 601
				print("Xml compiled: " .. tostring(filename)) -- 602
			end -- 598
			fileCount = fileCount + 1 -- 603
		end -- 594
	end) -- 593
	thread(function() -- 605
		for _index_0 = 1, #tlFiles do -- 606
			local _des_0 = tlFiles[_index_0] -- 606
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 606
			local filename -- 607
			if gamePath then -- 607
				filename = Path(gamePath, file) -- 607
			else -- 607
				filename = file -- 607
			end -- 607
			local sourceCodes = Content:loadAsync(input) -- 608
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 609
			if not codes then -- 610
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 611
			else -- 613
				Content:saveAsync(output, codes) -- 613
				print("Teal compiled: " .. tostring(filename)) -- 614
			end -- 610
			fileCount = fileCount + 1 -- 615
		end -- 606
	end) -- 605
	return thread(function() -- 617
		wait(function() -- 618
			return fileCount == totalFiles -- 618
		end) -- 618
		if minify then -- 619
			local _list_0 = { -- 620
				yueFiles, -- 620
				xmlFiles, -- 620
				tlFiles -- 620
			} -- 620
			for _index_0 = 1, #_list_0 do -- 620
				local files = _list_0[_index_0] -- 620
				for _index_1 = 1, #files do -- 620
					local file = files[_index_1] -- 620
					local output = Path:replaceExt(file[3], "lua") -- 621
					luaFiles[#luaFiles + 1] = { -- 623
						Path:replaceExt(file[1], "lua"), -- 623
						output, -- 624
						output -- 625
					} -- 622
				end -- 620
			end -- 620
			local FormatMini -- 627
			do -- 627
				local _obj_0 = require("luaminify") -- 627
				FormatMini = _obj_0.FormatMini -- 627
			end -- 627
			for _index_0 = 1, #luaFiles do -- 628
				local _des_0 = luaFiles[_index_0] -- 628
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 628
				if Content:exist(input) then -- 629
					local sourceCodes = Content:loadAsync(input) -- 630
					local res, err = FormatMini(sourceCodes) -- 631
					if res then -- 632
						Content:saveAsync(output, res) -- 633
						print("Minify: " .. tostring(file)) -- 634
					else -- 636
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 636
					end -- 632
				else -- 638
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 638
				end -- 629
			end -- 628
			package.loaded["luaminify.FormatMini"] = nil -- 639
			package.loaded["luaminify.ParseLua"] = nil -- 640
			package.loaded["luaminify.Scope"] = nil -- 641
			package.loaded["luaminify.Util"] = nil -- 642
		end -- 619
		local errorMessage = table.concat(errors, "\n") -- 643
		if errorMessage ~= "" then -- 644
			print(errorMessage) -- 644
		end -- 644
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 645
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 646
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 647
		Content:clearPathCache() -- 648
		teal.clear() -- 649
		yue.clear() -- 650
		building = false -- 651
	end) -- 617
end -- 492
local doClean -- 653
doClean = function() -- 653
	if building then -- 654
		return -- 654
	end -- 654
	local writablePath = Content.writablePath -- 655
	local targetDir = Path(writablePath, ".build") -- 656
	Content:clearPathCache() -- 657
	if Content:remove(targetDir) then -- 658
		return print("Cleaned: " .. tostring(targetDir)) -- 659
	end -- 658
end -- 653
local screenScale = 2.0 -- 661
local scaleContent = false -- 662
local isInEntry = true -- 663
local currentEntry = nil -- 664
local footerWindow = nil -- 666
local entryWindow = nil -- 667
local testingThread = nil -- 668
local mobileMode = config.mobileFeed -- 669
allEntries.mobileControl = { } -- 670
local feedHost = nil -- 671
local remixHost = nil -- 672
local startMobileUI = nil -- 673
allEntries.mobileControl.webControlled = false -- 674
allEntries.mobileControl.mobileHosts = { } -- 675
allEntries.mobileControl.suspendedMobileHosts = { } -- 676
local trackMobileHost -- 678
trackMobileHost = function(host) -- 678
	do -- 679
		local _accum_0 = { } -- 679
		local _len_0 = 1 -- 679
		local _list_0 = allEntries.mobileControl.mobileHosts -- 679
		for _index_0 = 1, #_list_0 do -- 679
			local item = _list_0[_index_0] -- 679
			if item.parent then -- 679
				_accum_0[_len_0] = item -- 679
				_len_0 = _len_0 + 1 -- 679
			end -- 679
		end -- 679
		allEntries.mobileControl.mobileHosts = _accum_0 -- 679
	end -- 679
	do -- 680
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 680
		_obj_0[#_obj_0 + 1] = host -- 680
	end -- 680
	return host -- 681
end -- 678
local clearMobileUI -- 683
clearMobileUI = function() -- 683
	local _list_0 = allEntries.mobileControl.mobileHosts -- 684
	for _index_0 = 1, #_list_0 do -- 684
		local host = _list_0[_index_0] -- 684
		if host.parent then -- 685
			host:removeFromParent(true) -- 685
		end -- 685
	end -- 684
	allEntries.mobileControl.mobileHosts = { } -- 686
	allEntries.mobileControl.suspendedMobileHosts = { } -- 687
	feedHost = nil -- 688
	remixHost = nil -- 689
end -- 683
local syncWebIDEControl -- 691
syncWebIDEControl = function() -- 691
	local connected = HttpServer.wsConnectionCount > 0 -- 692
	if connected then -- 693
		allEntries.mobileControl.pendingUIMode = nil -- 694
		local _list_0 = allEntries.mobileControl.mobileHosts -- 695
		for _index_0 = 1, #_list_0 do -- 695
			local host = _list_0[_index_0] -- 695
			if not host.parent then -- 696
				goto _continue_0 -- 696
			end -- 696
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 697
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 698
				host:emit("SuspendLocalUI") -- 699
			end -- 697
			host.visible = false -- 700
			::_continue_0:: -- 696
		end -- 695
	elseif allEntries.mobileControl.webControlled then -- 701
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 702
			if host.parent then -- 703
				host.visible = visible -- 704
				host:emit("ResumeLocalUI") -- 705
			end -- 703
		end -- 702
		allEntries.mobileControl.suspendedMobileHosts = { } -- 706
	end -- 693
	allEntries.mobileControl.webControlled = connected -- 707
	return connected -- 708
end -- 691
local getUIMode -- 710
getUIMode = function() -- 710
	return mobileMode and "mobile" or "traditional" -- 710
end -- 710
_module_0["getUIMode"] = getUIMode -- 710
local setUIMode -- 711
setUIMode = function(mode) -- 711
	if not (("mobile" == mode or "traditional" == mode)) then -- 712
		return false -- 712
	end -- 712
	if HttpServer.wsConnectionCount > 0 then -- 713
		return false -- 713
	end -- 713
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 714
		return false -- 714
	end -- 714
	local wantsMobile = mode == "mobile" -- 715
	if wantsMobile == mobileMode then -- 716
		return true -- 716
	end -- 716
	if mobileMode then -- 717
		if not (feedHost and feedHost.visible) then -- 718
			return false -- 718
		end -- 718
		feedHost:emit("SwitchUIMode") -- 720
		return allEntries.mobileControl.pendingUIMode == false -- 721
	end -- 717
	allEntries.mobileControl.pendingUIMode = true -- 722
	return true -- 723
end -- 711
_module_0["setUIMode"] = setUIMode -- 711
local applyUIMode -- 725
applyUIMode = function(enabled) -- 725
	if HttpServer.wsConnectionCount > 0 then -- 727
		return false -- 727
	end -- 727
	if enabled then -- 728
		local ok, err = pcall(startMobileUI) -- 729
		if not ok then -- 730
			if feedHost then -- 731
				feedHost:removeFromParent(true) -- 731
			end -- 731
			feedHost = nil -- 732
			mobileMode = false -- 733
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 734
			return false -- 735
		end -- 730
	else -- 737
		clearMobileUI() -- 737
		updateEntries() -- 738
	end -- 728
	mobileMode = enabled -- 739
	config.mobileFeed = enabled -- 740
	return true -- 741
end -- 725
local setupEventHandlers = nil -- 743
local enterEntryAsync = nil -- 744
local allClear -- 746
allClear = function() -- 746
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 748
		clearMobileUI() -- 748
	end -- 748
	local systemNodes = { } -- 751
	local preserveSystemNode -- 752
	preserveSystemNode = function(node) -- 752
		if systemNodes[node] then -- 753
			return -- 753
		end -- 753
		systemNodes[node] = true -- 754
		do -- 755
			local clip = tolua.cast(node, "ClipNode") -- 755
			if clip then -- 755
				if clip.stencil then -- 756
					preserveSystemNode(clip.stencil) -- 756
				end -- 756
			end -- 755
		end -- 755
		return node:eachChild(function(child) -- 757
			preserveSystemNode(child) -- 758
			return false -- 759
		end) -- 757
	end -- 752
	for _index_0 = 1, #Routine do -- 760
		local routine = Routine[_index_0] -- 760
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 762
			goto _continue_0 -- 763
		else -- 765
			Routine:remove(routine) -- 765
		end -- 761
		::_continue_0:: -- 761
	end -- 760
	for _index_0 = 1, #moduleCache do -- 766
		local module = moduleCache[_index_0] -- 766
		package.loaded[module] = nil -- 767
	end -- 766
	moduleCache = { } -- 768
	Director:cleanup() -- 769
	Entity:clear() -- 770
	Platformer.Data:clear() -- 771
	Platformer.UnitAction:clear() -- 772
	Audio:stopAll(0.2) -- 773
	Struct:clear() -- 774
	View.nearPlaneDistance = 0.1 -- 777
	View.farPlaneDistance = 10000 -- 778
	View.fieldOfView = 45 -- 779
	View.postEffect = nil -- 780
	View.scale = scaleContent and screenScale or 1 -- 781
	Director.clearColor = Color(0xff1a1a1a) -- 782
	teal.clear() -- 783
	yue.clear() -- 784
	preserveSystemNode(Director.systemUI) -- 787
	for _, item in pairs(ubox()) do -- 788
		local node = tolua.cast(item, "Node") -- 789
		if node then -- 789
			if not systemNodes[node] then -- 790
				node:cleanup() -- 790
			end -- 790
		end -- 789
	end -- 788
	collectgarbage() -- 791
	collectgarbage() -- 792
	Wasm:clear() -- 793
	thread(function() -- 794
		sleep() -- 795
		return Cache:removeUnused() -- 796
	end) -- 794
	setupEventHandlers() -- 797
	Content.searchPaths = searchPaths -- 798
	App.idled = true -- 799
end -- 746
_module_0["allClear"] = allClear -- 746
local clearTempFiles -- 801
clearTempFiles = function() -- 801
	local writablePath = Content.writablePath -- 802
	local uploadPath = Path(writablePath, ".upload") -- 803
	if Content:exist(uploadPath) then -- 804
		local _list_0 = Content:getDirs(uploadPath) -- 806
		for _index_0 = 1, #_list_0 do -- 806
			local dir = _list_0[_index_0] -- 806
			if dir ~= "resume" then -- 807
				Content:remove(Path(uploadPath, dir)) -- 807
			end -- 807
		end -- 806
		local _list_1 = Content:getFiles(uploadPath) -- 808
		for _index_0 = 1, #_list_1 do -- 808
			local file = _list_1[_index_0] -- 808
			Content:remove(Path(uploadPath, file)) -- 809
		end -- 808
	end -- 804
	if Content:exist(Path(writablePath, ".download")) then -- 810
		return Content:remove(Path(writablePath, ".download")) -- 810
	end -- 810
end -- 801
local waitForWebStart = true -- 812
thread(function() -- 813
	sleep(2) -- 814
	waitForWebStart = false -- 815
end) -- 813
local reloadDevEntry -- 817
reloadDevEntry = function() -- 817
	return thread(function() -- 817
		waitForWebStart = true -- 818
		doClean() -- 819
		allClear() -- 820
		_G.require = oldRequire -- 821
		Dora.require = oldRequire -- 822
		package.loaded["Script.Dev.Entry"] = nil -- 823
		package.loaded["Script.Dev.WebServer"] = nil -- 824
		return Director.systemScheduler:schedule(function() -- 825
			Routine:clear() -- 826
			oldRequire("Script.Dev.Entry") -- 827
			return true -- 828
		end) -- 825
	end) -- 817
end -- 817
local setWorkspace -- 830
setWorkspace = function(path) -- 830
	clearTempFiles() -- 831
	Content.writablePath = path -- 832
	config.writablePath = Content.writablePath -- 833
	return thread(function() -- 834
		sleep() -- 835
		return reloadDevEntry() -- 836
	end) -- 834
end -- 830
_module_0["setWorkspace"] = setWorkspace -- 830
local chooseWorkspace -- 838
chooseWorkspace = function(callback, allowedConnections) -- 838
	if allowedConnections == nil then -- 838
		allowedConnections = nil -- 838
	end -- 838
	return App:openFileDialog(true, function(path) -- 839
		if path == "" then -- 840
			return callback({ -- 840
				success = false, -- 840
				cancelled = true -- 840
			}) -- 840
		end -- 840
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 841
			return callback({ -- 842
				success = false, -- 842
				code = "WEB_IDE_CONNECTED" -- 842
			}) -- 842
		end -- 841
		local relPath = Path:getRelative(Content.assetPath, path) -- 843
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 844
			setWorkspace(path) -- 845
			return callback({ -- 846
				success = true -- 846
			}) -- 846
		else -- 848
			return callback({ -- 848
				success = false, -- 848
				code = "INVALID_WORKSPACE" -- 848
			}) -- 848
		end -- 844
	end) -- 839
end -- 838
_module_0["chooseWorkspace"] = chooseWorkspace -- 838
local quit = false -- 850
local activeSearchId = 0 -- 852
local handleSearchFiles -- 854
handleSearchFiles = function(payload) -- 854
	if not payload then -- 855
		return -- 855
	end -- 855
	local id = payload.id -- 856
	if id == nil then -- 857
		return -- 857
	end -- 857
	activeSearchId = id -- 858
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 859
	if path == nil then -- 860
		path = "" -- 860
	end -- 860
	if exts == nil then -- 861
		exts = { } -- 861
	end -- 861
	if globs == nil then -- 862
		globs = { } -- 862
	end -- 862
	if extensionLevels == nil then -- 863
		extensionLevels = { } -- 863
	end -- 863
	if pattern == nil then -- 864
		pattern = "" -- 864
	end -- 864
	if pattern == "" then -- 866
		return -- 866
	end -- 866
	local useRegex = payload.useRegex == true -- 867
	local caseSensitive = payload.caseSensitive == true -- 868
	local includeContent = payload.includeContent ~= false -- 869
	local contentWindow = payload.contentWindow or 0 -- 870
	return Director.systemScheduler:schedule(once(function() -- 871
		local stopped = false -- 872
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 873
			if activeSearchId ~= id then -- 874
				stopped = true -- 875
				return true -- 876
			end -- 874
			emit("AppWS", "Send", json.encode({ -- 878
				name = "SearchFilesResult", -- 878
				id = id, -- 878
				result = result -- 878
			})) -- 877
			return false -- 880
		end) -- 873
		return emit("AppWS", "Send", json.encode({ -- 882
			name = "SearchFilesDone", -- 882
			id = id, -- 882
			stopped = stopped -- 882
		})) -- 881
	end)) -- 871
end -- 854
local stop -- 885
stop = function() -- 885
	if isInEntry then -- 886
		return false -- 886
	end -- 886
	allClear() -- 887
	isInEntry = true -- 888
	currentEntry = nil -- 889
	return true -- 890
end -- 885
_module_0["stop"] = stop -- 885
local getCurrentEntryStatus -- 892
getCurrentEntryStatus = function() -- 892
	local entry = currentEntry -- 893
	if not (entry and not isInEntry) then -- 894
		return { -- 894
			success = true, -- 894
			running = false, -- 894
			runId = allEntries.runId -- 894
		} -- 894
	end -- 894
	local status = { -- 896
		success = true, -- 896
		running = true, -- 897
		kind = entry.runKind or "file", -- 898
		runId = allEntries.runId, -- 899
		entryName = entry.entryName, -- 900
		fileName = entry.fileName -- 901
	} -- 895
	if entry.workDir then -- 902
		status.workDir = entry.workDir -- 902
	end -- 902
	if entry.projectRoot then -- 903
		status.projectRoot = entry.projectRoot -- 903
	end -- 903
	return status -- 904
end -- 892
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 892
local _anon_func_3 = function(_with_0) -- 928
	local _val_0 = App.platform -- 928
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 928
end -- 928
local _anon_func_4 = function(_with_0) -- 962
	local _val_0 = App.platform -- 962
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 962
end -- 962
setupEventHandlers = function() -- 906
	local _with_0 = Director.postNode -- 907
	if App.platform == "Windows" then -- 908
		_with_0:gslot("AppURLHandlerState", function(state) -- 909
			allEntries.urlHandlerState = state -- 910
			if state == "missing" then -- 911
				return emit("AppURLHandler", "register") -- 911
			end -- 911
		end) -- 909
		emit("AppURLHandler", "query") -- 912
	end -- 908
	_with_0:onAppEvent(function(eventType) -- 913
		if "Quit" == eventType then -- 914
			quit = true -- 915
			allClear() -- 916
			return clearTempFiles() -- 917
		elseif "Shutdown" == eventType then -- 918
			return stop() -- 919
		end -- 913
	end) -- 913
	_with_0:onAppChange(function(settingName) -- 920
		if "Theme" == settingName then -- 921
			config.themeColor = App.themeColor:toARGB() -- 922
		elseif "Locale" == settingName then -- 923
			config.locale = App.locale -- 924
			updateLocale() -- 925
			return teal.clear(true) -- 926
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 927
			if _anon_func_3(_with_0) then -- 928
				if "FullScreen" == settingName then -- 930
					config.fullScreen = App.fullScreen -- 930
				elseif "Position" == settingName then -- 931
					local _obj_0 = App.winPosition -- 931
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 931
				elseif "Size" == settingName then -- 932
					local width, height -- 933
					do -- 933
						local _obj_0 = App.winSize -- 933
						width, height = _obj_0.width, _obj_0.height -- 933
					end -- 933
					config.winWidth = width -- 934
					config.winHeight = height -- 935
				end -- 929
			end -- 928
		end -- 920
	end) -- 920
	_with_0:onAppWS(function(event) -- 936
		if event.type == "Close" then -- 937
			if HttpServer.wsConnectionCount == 0 then -- 938
				updateEntries() -- 939
			end -- 938
			return -- 940
		end -- 937
		if not (event.type == "Receive") then -- 941
			return -- 941
		end -- 941
		local data = json.decode(event.msg) -- 942
		if not data then -- 943
			return -- 943
		end -- 943
		local _exp_0 = data.name -- 944
		if "SearchFiles" == _exp_0 then -- 945
			return handleSearchFiles(data) -- 946
		elseif "SearchFilesStop" == _exp_0 then -- 947
			if data.id == nil or data.id == activeSearchId then -- 948
				activeSearchId = 0 -- 949
			end -- 948
		end -- 944
	end) -- 936
	_with_0:slot("UpdateEntries", function() -- 950
		return updateEntries() -- 950
	end) -- 950
	_with_0:gslot("RepositoryImport", function(repository) -- 951
		return Director.systemScheduler:schedule(once(function() -- 952
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 953
				local importIDE = oldRequire("Dev.ImportIDE") -- 954
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 955
			end -- 953
			if mobileMode then -- 958
				clearMobileUI() -- 958
			end -- 958
			allClear() -- 959
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 962
				emit("AppWebView", "/ide/hide", false) -- 962
			end -- 962
			return enterEntryAsync({ -- 964
				entryName = "RepositoryImporter", -- 964
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 965
				runKind = "tool", -- 966
				argument = repository -- 967
			}) -- 963
		end)) -- 952
	end) -- 951
	_with_0:gslot("RepositoryImported", function() -- 969
		return updateEntries() -- 969
	end) -- 969
	_with_0:gslot("RepositoryImportDone", function() -- 970
		return Director.systemScheduler:schedule(once(function() -- 971
			stop() -- 972
			if allEntries.importRestoreIDE then -- 973
				allEntries.importRestoreIDE = false -- 974
				return emit("AppWebView", "/ide/show", true) -- 975
			end -- 973
		end)) -- 971
	end) -- 970
	_with_0:gslot("RepositoryImportReveal", function(file) -- 976
		return Director.systemScheduler:schedule(once(function() -- 977
			stop() -- 978
			updateEntries() -- 979
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 980
			allEntries.importReveal = true -- 981
		end)) -- 977
	end) -- 976
	return _with_0 -- 907
end -- 906
setupEventHandlers() -- 984
clearTempFiles() -- 985
local downloadFile -- 987
downloadFile = function(url, target) -- 987
	return Director.systemScheduler:schedule(once(function() -- 987
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 988
			if quit then -- 989
				return true -- 989
			end -- 989
			emit("AppWS", "Send", json.encode({ -- 991
				name = "Download", -- 991
				url = url, -- 991
				status = "downloading", -- 991
				progress = current / total -- 992
			})) -- 990
			return false -- 988
		end) -- 988
		return emit("AppWS", "Send", json.encode(success and { -- 995
			name = "Download", -- 995
			url = url, -- 995
			status = "completed", -- 995
			progress = 1.0 -- 996
		} or { -- 998
			name = "Download", -- 998
			url = url, -- 998
			status = "failed", -- 998
			progress = 0.0 -- 999
		})) -- 994
	end)) -- 987
end -- 987
_module_0["downloadFile"] = downloadFile -- 987
local _anon_func_5 = function(name, yueext) -- 1027
	local _val_0 = Path:getExt(name) -- 1027
	return "lua" == _val_0 or "xml" == _val_0 or yueext == _val_0 or "tl" == _val_0 or "wasm" == _val_0 or "ts" == _val_0 or "tsx" == _val_0 -- 1027
end -- 1027
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1071
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1071
	label.alignment = "Left" -- 1072
	label.textWidth = width - fontSize -- 1073
	label.text = err -- 1074
	return label -- 1071
end -- 1071
enterEntryAsync = function(entry) -- 1002
	allEntries.runId = allEntries.runId + 1 -- 1003
	local launchRunId = allEntries.runId -- 1004
	isInEntry = false -- 1005
	App.idled = false -- 1006
	emit(Profiler.EventName, "ClearLoader") -- 1007
	currentEntry = entry -- 1008
	local file, workDir = entry.fileName, entry.workDir -- 1009
	sleep() -- 1010
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1011
		return false, "superseded" -- 1011
	end -- 1011
	local superseded = false -- 1012
	local success, failure = xpcall(function() -- 1013
		local GodotProject = require("Script.Dev.GodotProject") -- 1014
		if workDir == nil then -- 1015
			workDir = entry.projectPath or Path:getPath(file) -- 1015
		end -- 1015
		local _list_0 = GetProjectSearchPaths(workDir) -- 1016
		for _index_0 = 1, #_list_0 do -- 1016
			local directory = _list_0[_index_0] -- 1016
			Content:insertSearchPath(1, directory) -- 1017
		end -- 1016
		local projectRun = entry.runKind == "project" or entry.projectPath ~= nil -- 1018
		local godotOnly = Path:getFilename(file) == "project.godot" -- 1019
		local prepared -- 1020
		if isDesktop and projectRun and GodotProject.find(workDir) then -- 1021
			local hasInit = false -- 1024
			if not godotOnly then -- 1025
				local _list_1 = Content:getFiles(Path:getPath(file)) -- 1026
				for _index_0 = 1, #_list_1 do -- 1026
					local name = _list_1[_index_0] -- 1026
					if Path:getName(name) == "init" and _anon_func_5(name, yueext) then -- 1027
						hasInit = true -- 1028
						break -- 1029
					end -- 1027
				end -- 1026
			end -- 1025
			if not (hasInit and Content:exist(Path(workDir, "dora_import.lua"))) then -- 1030
				local project, reason = GodotProject.prepare(workDir) -- 1031
				superseded = launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry -- 1032
				if not superseded then -- 1033
					_G.assert(project, reason) -- 1034
					if not hasInit then -- 1035
						prepared = project -- 1035
					end -- 1035
				end -- 1033
			end -- 1030
		end -- 1021
		if not superseded then -- 1036
			if prepared then -- 1037
				GodotProject.launch(prepared) -- 1038
			else -- 1040
				local result = require(file) -- 1040
				if "function" == type(result) then -- 1041
					result(entry.argument) -- 1041
				end -- 1041
			end -- 1037
		end -- 1036
		return nil -- 1042
	end, function(msg) -- 1042
		local err = debug.traceback(msg) -- 1044
		Log("Error", err) -- 1045
		allClear() -- 1046
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1047
		local viewWidth, viewHeight -- 1048
		do -- 1048
			local _obj_0 = View.size -- 1048
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1048
		end -- 1048
		local width, height = viewWidth - 20, viewHeight - 20 -- 1049
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1050
		Director.ui:addChild((function() -- 1051
			local root = AlignNode() -- 1051
			do -- 1052
				local _obj_0 = App.bufferSize -- 1052
				width, height = _obj_0.width, _obj_0.height -- 1052
			end -- 1052
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1053
			root:onAppChange(function(settingName) -- 1054
				if settingName == "Size" then -- 1054
					do -- 1055
						local _obj_0 = App.bufferSize -- 1055
						width, height = _obj_0.width, _obj_0.height -- 1055
					end -- 1055
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1056
				end -- 1054
			end) -- 1054
			root:addChild((function() -- 1057
				local _with_0 = ScrollArea({ -- 1058
					width = width, -- 1058
					height = height, -- 1059
					paddingX = 0, -- 1060
					paddingY = 50, -- 1061
					viewWidth = height, -- 1062
					viewHeight = height -- 1063
				}) -- 1057
				root:onAlignLayout(function(w, h) -- 1065
					_with_0.position = Vec2(w / 2, h / 2) -- 1066
					w = w - 20 -- 1067
					h = h - 20 -- 1068
					_with_0.view.children.first.textWidth = w - fontSize -- 1069
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1070
				end) -- 1065
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1071
				return _with_0 -- 1057
			end)()) -- 1057
			return root -- 1051
		end)()) -- 1051
		return err -- 1075
	end) -- 1013
	if superseded then -- 1076
		return false, "superseded" -- 1076
	end -- 1076
	return success, failure -- 1077
end -- 1002
_module_0["enterEntryAsync"] = enterEntryAsync -- 1002
local enterDemoEntry -- 1079
enterDemoEntry = function(entry) -- 1079
	return thread(function() -- 1079
		return enterEntryAsync(entry) -- 1079
	end) -- 1079
end -- 1079
local reloadCurrentEntry -- 1081
reloadCurrentEntry = function() -- 1081
	if currentEntry then -- 1082
		allClear() -- 1083
		return enterDemoEntry(currentEntry) -- 1084
	end -- 1082
end -- 1081
Director.clearColor = Color(0xff1a1a1a) -- 1086
local descColor = Color(0xffa1a1a1) -- 1087
local extraOperations -- 1090
do -- 1090
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1091
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1092
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1093
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1094
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1095
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1096
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1097
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1098
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1099
	local ossLicenses = nil -- 1100
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1101
	local failedSetFolder = false -- 1102
	local statusFlags = { -- 1103
		"NoResize", -- 1103
		"NoMove", -- 1103
		"NoCollapse", -- 1103
		"AlwaysAutoResize", -- 1103
		"NoSavedSettings" -- 1103
	} -- 1103
	extraOperations = function() -- 1110
		local zh = useChinese -- 1111
		if isDesktop then -- 1112
			local alwaysOnTop = config.alwaysOnTop -- 1113
			do -- 1114
				local changed -- 1114
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1114
				if changed then -- 1114
					App.alwaysOnTop = alwaysOnTop -- 1115
					config.alwaysOnTop = alwaysOnTop -- 1116
				end -- 1114
			end -- 1114
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1117
			do -- 1118
				local changed -- 1118
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1118
				if changed then -- 1118
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1119
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1120
				end -- 1118
			end -- 1118
			SameLine() -- 1121
			TextColored(descColor, "(?)") -- 1122
			if IsItemHovered() then -- 1123
				BeginTooltip(function() -- 1124
					return PushTextWrapPos(360, function() -- 1125
						return Text(zh and [[键盘映射：
方向键 / WASD → 十字键
J / K / U / I → A / B / X / Y
Tab / Ctrl → Back
Q / E → LB / RB
Enter → Start

启用后，普通按键和文本输入事件都会被屏蔽；以上映射键仅作为虚拟手柄输入。]] or [[Keyboard mapping:
Arrow keys / WASD → D-pad
J / K / U / I → A / B / X / Y
Tab / Ctrl → Back
Q / E → LB / RB
Enter → Start

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1126
					end) -- 1125
				end) -- 1124
			end -- 1123
		end -- 1112
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1141
		do -- 1145
			local changed -- 1145
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1145
			if changed then -- 1145
				config.showPreview = showPreview -- 1146
				updateEntries() -- 1147
				if not showPreview then -- 1148
					thread(function() -- 1149
						collectgarbage() -- 1150
						return Cache:removeUnused("Texture") -- 1151
					end) -- 1149
				end -- 1148
			end -- 1145
		end -- 1145
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1152
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1153
			if changed then -- 1153
				config.webIDEEnabled = webIDEEnabled -- 1154
				App.webIDEEnabled = webIDEEnabled -- 1155
			end -- 1153
		end -- 1152
		do -- 1156
			local themeColor = App.themeColor -- 1157
			local writablePath = config.writablePath -- 1158
			SeparatorText(zh and "工作目录" or "Workspace") -- 1159
			PushTextWrapPos(400, function() -- 1160
				return TextColored(themeColor, writablePath) -- 1161
			end) -- 1160
			if not isDesktop then -- 1162
				goto skipSetting -- 1162
			end -- 1162
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1163
			if Button(zh and "改变目录" or "Set Folder") then -- 1164
				chooseWorkspace(function(result) -- 1165
					if result.code == "INVALID_WORKSPACE" then -- 1166
						failedSetFolder = true -- 1166
					end -- 1166
				end) -- 1165
			end -- 1164
			if failedSetFolder then -- 1167
				failedSetFolder = false -- 1168
				OpenPopup(popupName) -- 1169
			end -- 1167
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1170
			BeginPopupModal(popupName, statusFlags, function() -- 1171
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1172
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1173
					return CloseCurrentPopup() -- 1174
				end -- 1173
			end) -- 1171
			SameLine() -- 1175
			if Button(zh and "使用默认" or "Use Default") then -- 1176
				setWorkspace(Content.appPath) -- 1177
			end -- 1176
			Separator() -- 1178
			::skipSetting:: -- 1179
		end -- 1156
		renderAgentStorage(zh) -- 1180
		if isOSSLicenseExist then -- 1181
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1182
				if not ossLicenses then -- 1183
					local licenseText = Content:load("LICENSES") -- 1184
					if licenseText then -- 1184
						local GSplit -- 1185
						do -- 1185
							local _obj_0 = require("Utils") -- 1185
							GSplit = _obj_0.GSplit -- 1185
						end -- 1185
						ossLicenses = { } -- 1186
						licenseText = licenseText:gsub("\r\n", "\n") -- 1187
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1188
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1189
							if name then -- 1189
								ossLicenses[#ossLicenses + 1] = { -- 1190
									name, -- 1190
									text -- 1190
								} -- 1190
							end -- 1189
						end -- 1188
					end -- 1184
				end -- 1183
				if ossLicenses then -- 1191
					OpenPopup(ossLicensePopup) -- 1191
				end -- 1191
			end -- 1182
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1192
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1193
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1194
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1195
				return BeginPopupModal(ossLicensePopup, true, { -- 1198
					"NoSavedSettings" -- 1198
				}, function() -- 1199
					for _index_0 = 1, #ossLicenses do -- 1200
						local _des_0 = ossLicenses[_index_0] -- 1200
						local firstLine, text = _des_0[1], _des_0[2] -- 1200
						local name, license = firstLine:match("(.+): (.+)") -- 1202
						if name then -- 1202
							TextColored(themeColor, name) -- 1203
							SameLine() -- 1204
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1205
								return TextWrapped(text) -- 1205
							end) -- 1205
						end -- 1202
					end -- 1200
				end) -- 1195
			end) -- 1195
		end -- 1181
		if not App.debugging then -- 1208
			return -- 1208
		end -- 1208
		return TreeNode(zh and "开发操作" or "Development", function() -- 1209
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1210
				OpenPopup("build") -- 1210
			end -- 1210
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1211
				return BeginPopup("build", function() -- 1211
					if Selectable(zh and "编译" or "Compile") then -- 1212
						doCompile(false) -- 1212
					end -- 1212
					Separator() -- 1213
					if Selectable(zh and "压缩" or "Minify") then -- 1214
						doCompile(true) -- 1214
					end -- 1214
					Separator() -- 1215
					if Selectable(zh and "清理" or "Clean") then -- 1216
						return doClean() -- 1216
					end -- 1216
				end) -- 1211
			end) -- 1211
			if isInEntry then -- 1217
				if waitForWebStart then -- 1218
					BeginDisabled(function() -- 1219
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1219
					end) -- 1219
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1220
					reloadDevEntry() -- 1221
				end -- 1218
			end -- 1217
			do -- 1222
				local changed -- 1222
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1222
				if changed then -- 1222
					View.scale = scaleContent and screenScale or 1 -- 1223
				end -- 1222
			end -- 1222
			do -- 1224
				local changed -- 1224
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1224
				if changed then -- 1224
					config.engineDev = engineDev -- 1225
				end -- 1224
			end -- 1224
			do -- 1226
				local changed -- 1226
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1226
				if changed then -- 1226
					config.webIDETourCompleted = webIDETourCompleted -- 1227
				end -- 1226
			end -- 1226
			if testingThread then -- 1228
				return BeginDisabled(function() -- 1229
					return Button(zh and "开始自动测试" or "Test automatically") -- 1229
				end) -- 1229
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1230
				testingThread = thread(function() -- 1231
					local _ <close> = setmetatable({ }, { -- 1232
						__close = function() -- 1232
							allClear() -- 1233
							testingThread = nil -- 1234
							isInEntry = true -- 1235
							currentEntry = nil -- 1236
							return print("Testing done!") -- 1237
						end -- 1232
					}) -- 1232
					for _, entry in ipairs(allEntries) do -- 1238
						allClear() -- 1239
						print("Start " .. tostring(entry.entryName)) -- 1240
						enterDemoEntry(entry) -- 1241
						sleep(2) -- 1242
						print("Stop " .. tostring(entry.entryName)) -- 1243
					end -- 1238
				end) -- 1231
			end -- 1228
		end) -- 1209
	end -- 1110
end -- 1090
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1245
local iconTex = nil -- 1246
Director.systemScheduler:schedule(once(function() -- 1247
	if Cache:loadAsync(icon) then -- 1247
		iconTex = Texture2D(icon) -- 1247
	end -- 1247
end)) -- 1247
local webStatus = nil -- 1249
local urlClicked = nil -- 1250
local authCode = string.format("%06d", math.random(0, 999999)) -- 1252
local authCodeExpiresAt = os.time() + 30.0 -- 1254
local invalidateAuthCode -- 1255
invalidateAuthCode = function() -- 1255
	authCode = string.format("%06d", math.random(0, 999999)) -- 1256
	authCodeExpiresAt = os.time() + 30.0 -- 1257
end -- 1255
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1255
local getAuthCode -- 1258
getAuthCode = function() -- 1258
	if os.time() >= authCodeExpiresAt then -- 1259
		invalidateAuthCode() -- 1259
	end -- 1259
	return authCode -- 1260
end -- 1258
_module_0["getAuthCode"] = getAuthCode -- 1258
local AuthSession -- 1262
do -- 1262
	local pending = nil -- 1263
	local session = nil -- 1264
	AuthSession = { -- 1266
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1266
			pending = { -- 1268
				sessionId = sessionId, -- 1268
				confirmCode = confirmCode, -- 1269
				expiresAt = expiresAt, -- 1270
				ttl = ttl, -- 1271
				approved = false -- 1272
			} -- 1267
		end, -- 1266
		getPending = function() -- 1274
			return pending -- 1274
		end, -- 1274
		approvePending = function(sessionId) -- 1276
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1277
				pending.approved = true -- 1278
				return true -- 1279
			end -- 1277
			return false -- 1280
		end, -- 1276
		clearPending = function() -- 1282
			pending = nil -- 1282
		end, -- 1282
		setSession = function(sessionId, sessionSecret) -- 1284
			session = { -- 1286
				sessionId = sessionId, -- 1286
				sessionSecret = sessionSecret -- 1287
			} -- 1285
		end, -- 1284
		getSession = function() -- 1289
			return session -- 1289
		end -- 1289
	} -- 1265
end -- 1262
_module_0["AuthSession"] = AuthSession -- 1262
local transparant = Color(0x0) -- 1292
local windowFlags = { -- 1293
	"NoTitleBar", -- 1293
	"NoResize", -- 1293
	"NoMove", -- 1293
	"NoCollapse", -- 1293
	"NoSavedSettings", -- 1293
	"NoFocusOnAppearing", -- 1293
	"NoBringToFrontOnFocus" -- 1293
} -- 1293
local statusFlags = { -- 1302
	"NoTitleBar", -- 1302
	"NoResize", -- 1302
	"NoMove", -- 1302
	"NoCollapse", -- 1302
	"AlwaysAutoResize", -- 1302
	"NoSavedSettings" -- 1302
} -- 1302
local displayWindowFlags = { -- 1310
	"NoDecoration", -- 1310
	"NoSavedSettings", -- 1310
	"NoMove", -- 1310
	"NoScrollWithMouse", -- 1310
	"AlwaysAutoResize", -- 1310
	"NoFocusOnAppearing" -- 1310
} -- 1310
local _anon_func_7 = function(allEntries, currentIndex) -- 1379
	if currentIndex > 1 then -- 1379
		return allEntries[currentIndex - 1] -- 1380
	else -- 1382
		return allEntries[#allEntries] -- 1382
	end -- 1379
end -- 1379
local _anon_func_8 = function(allEntries, currentIndex) -- 1386
	if currentIndex < #allEntries then -- 1386
		return allEntries[currentIndex + 1] -- 1387
	else -- 1389
		return allEntries[1] -- 1389
	end -- 1386
end -- 1386
local _anon_func_9 = function(allEntries) -- 1429
	local _val_0 = allEntries.urlHandlerState -- 1429
	return "other" == _val_0 or "error" == _val_0 -- 1429
end -- 1429
do -- 1319
	local gamepadInputWindowFlags = { -- 1320
		"NoDecoration", -- 1320
		"NoSavedSettings", -- 1320
		"NoMove", -- 1320
		"NoScrollbar", -- 1320
		"NoScrollWithMouse", -- 1320
		"NoFocusOnAppearing", -- 1320
		"NoBringToFrontOnFocus" -- 1320
	} -- 1320
	local initFooter = true -- 1329
	local gamepadInputFocused = false -- 1330
	footerWindow = threadLoop(function() -- 1331
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1332
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1333
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1334
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1335
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1336
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1337
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1338
		if mobileMode then -- 1339
			return -- 1339
		end -- 1339
		local zh = useChinese -- 1340
		if HttpServer.wsConnectionCount > 0 then -- 1341
			return -- 1342
		end -- 1341
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1343
			if App.platform == "Emscripten" then -- 1344
				stop() -- 1346
			else -- 1348
				allClear() -- 1348
				App.devMode = false -- 1349
				App:shutdown() -- 1350
			end -- 1344
		end -- 1343
		do -- 1351
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1352
			if ctrl and Keyboard:isKeyDown("Q") then -- 1353
				stop() -- 1354
			end -- 1353
			if ctrl and Keyboard:isKeyDown("Z") then -- 1355
				reloadCurrentEntry() -- 1356
			end -- 1355
			if ctrl and Keyboard:isKeyDown(",") then -- 1357
				if showFooter then -- 1358
					showStats = not showStats -- 1358
				else -- 1358
					showStats = true -- 1358
				end -- 1358
				showFooter = true -- 1359
				config.showFooter = showFooter -- 1360
				config.showStats = showStats -- 1361
			end -- 1357
			if ctrl and Keyboard:isKeyDown(".") then -- 1362
				if showFooter then -- 1363
					showConsole = not showConsole -- 1363
				else -- 1363
					showConsole = true -- 1363
				end -- 1363
				showFooter = true -- 1364
				config.showFooter = showFooter -- 1365
				config.showConsole = showConsole -- 1366
			end -- 1362
			if ctrl and Keyboard:isKeyDown("/") then -- 1367
				showFooter = not showFooter -- 1368
				config.showFooter = showFooter -- 1369
			end -- 1367
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1370
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1371
			local currentIndex = nil -- 1372
			for i, entry in ipairs(allEntries) do -- 1373
				if currentEntry == entry then -- 1374
					currentIndex = i -- 1375
				end -- 1374
			end -- 1373
			if left then -- 1376
				allClear() -- 1377
				if currentIndex == nil then -- 1378
					currentIndex = #allEntries + 1 -- 1378
				end -- 1378
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1379
			end -- 1376
			if right then -- 1383
				allClear() -- 1384
				if currentIndex == nil then -- 1385
					currentIndex = 0 -- 1385
				end -- 1385
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1386
			end -- 1383
		end -- 1351
		if not showEntry then -- 1390
			return -- 1390
		end -- 1390
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1392
			reloadDevEntry() -- 1396
		end -- 1392
		if initFooter then -- 1397
			initFooter = false -- 1398
		end -- 1397
		local width, height -- 1400
		do -- 1400
			local _obj_0 = App.visualSize -- 1400
			width, height = _obj_0.width, _obj_0.height -- 1400
		end -- 1400
		if isInEntry then -- 1401
			gamepadInputFocused = false -- 1402
		else -- 1404
			SetNextWindowBgAlpha(0.0) -- 1404
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1405
			SetNextWindowPos(Vec2.zero, "Always") -- 1406
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1407
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1408
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1409
						if not gamepadInputFocused then -- 1410
							SetWindowFocus("DoraGamepadInput") -- 1411
							gamepadInputFocused = true -- 1412
						end -- 1410
					end) -- 1409
				end) -- 1408
			end) -- 1407
		end -- 1401
		if isInEntry or showFooter then -- 1414
			SetNextWindowSize(Vec2(width, 50)) -- 1415
			SetNextWindowPos(Vec2(0, height - 50)) -- 1416
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1417
				return PushStyleVar("WindowRounding", 0, function() -- 1418
					return Begin("Footer", windowFlags, function() -- 1419
						Separator() -- 1420
						if iconTex then -- 1421
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1422
								showStats = not showStats -- 1423
								config.showStats = showStats -- 1424
							end -- 1422
							SameLine() -- 1425
						end -- 1421
						if Button(">_", Vec2(30, 30)) then -- 1426
							showConsole = not showConsole -- 1427
							config.showConsole = showConsole -- 1428
						end -- 1426
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1429
							SameLine() -- 1430
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1431
								emit("AppURLHandler", "register") -- 1432
							end -- 1431
						end -- 1429
						if isInEntry and updateState.available then -- 1433
							SameLine() -- 1434
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1435
								allClear() -- 1436
								enterDemoEntry({ -- 1438
									entryName = "SelfUpdater", -- 1438
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1439
								}) -- 1437
							end -- 1435
						end -- 1433
						if not isInEntry then -- 1440
							SameLine() -- 1441
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1442
							local currentIndex = nil -- 1443
							for i, entry in ipairs(allEntries) do -- 1444
								if currentEntry == entry then -- 1445
									currentIndex = i -- 1446
								end -- 1445
							end -- 1444
							if currentIndex then -- 1447
								if currentIndex > 1 then -- 1448
									SameLine() -- 1449
									if Button("<<", Vec2(30, 30)) then -- 1450
										allClear() -- 1451
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1452
									end -- 1450
								end -- 1448
								if currentIndex < #allEntries then -- 1453
									SameLine() -- 1454
									if Button(">>", Vec2(30, 30)) then -- 1455
										allClear() -- 1456
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1457
									end -- 1455
								end -- 1453
							end -- 1447
							SameLine() -- 1458
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1459
								reloadCurrentEntry() -- 1460
							end -- 1459
							if back then -- 1461
								allClear() -- 1462
								isInEntry = true -- 1463
								currentEntry = nil -- 1464
							end -- 1461
						end -- 1440
					end) -- 1419
				end) -- 1418
			end) -- 1417
		end -- 1414
		if isInEntry then -- 1466
			local showURL = true -- 1467
			local webIDEWidth -- 1468
			do -- 1468
				local base -- 1469
				if updateState.available then -- 1469
					base = 460 -- 1469
				else -- 1469
					base = 360 -- 1469
				end -- 1469
				local extra = 35 -- 1470
				webIDEWidth = base + extra -- 1471
			end -- 1468
			if width < webIDEWidth then -- 1472
				showURL = false -- 1472
			end -- 1472
			SetNextWindowBgAlpha(0.0) -- 1473
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1474
			Begin("Web IDE", displayWindowFlags, function() -- 1475
				local pending = AuthSession.getPending() -- 1476
				if pending and os.time() >= pending.expiresAt then -- 1477
					pending = nil -- 1477
				end -- 1477
				local hovered = false -- 1478
				if not pending and showURL then -- 1479
					do -- 1480
						local url -- 1480
						if webStatus ~= nil then -- 1480
							url = webStatus.url -- 1480
						end -- 1480
						if url then -- 1480
							if isDesktop and not config.fullScreen then -- 1481
								if urlClicked then -- 1482
									BeginDisabled(function() -- 1483
										return Button(url) -- 1483
									end) -- 1483
								elseif Button(url) then -- 1484
									urlClicked = once(function() -- 1485
										return sleep(5) -- 1485
									end) -- 1485
									App:openURL("http://localhost:8866") -- 1486
								end -- 1482
							else -- 1488
								TextColored(descColor, url) -- 1488
							end -- 1481
						else -- 1490
							TextColored(descColor, zh and '不可用' or 'not available') -- 1490
						end -- 1480
					end -- 1480
					hovered = IsItemHovered() -- 1491
				else -- 1493
					TextColored(descColor, "(?)") -- 1493
					hovered = IsItemHovered() -- 1494
				end -- 1479
				SameLine() -- 1495
				local themeColor = App.themeColor -- 1496
				if pending then -- 1497
					if not pending.approved then -- 1498
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1499
						local ttl = pending.ttl or 1 -- 1500
						PushStyleColor("Text", themeColor, function() -- 1501
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1502
							hovered = hovered or IsItemHovered() -- 1503
						end) -- 1501
						SameLine() -- 1504
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1505
							AuthSession.approvePending(pending.sessionId) -- 1506
						end -- 1505
						if hovered then -- 1507
							return BeginTooltip(function() -- 1508
								return PushTextWrapPos(280, function() -- 1509
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1510
								end) -- 1509
							end) -- 1508
						end -- 1507
					end -- 1498
				else -- 1512
					PushStyleColor("Text", themeColor, function() -- 1512
						local code = getAuthCode() -- 1513
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1514
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1515
						hovered = hovered or IsItemHovered() -- 1516
					end) -- 1512
					if hovered then -- 1517
						return BeginTooltip(function() -- 1518
							return PushTextWrapPos(280, function() -- 1519
								local url -- 1520
								if webStatus ~= nil then -- 1520
									url = webStatus.url -- 1520
								end -- 1520
								if url then -- 1520
									local address -- 1521
									if showURL then -- 1521
										address = "Web IDE" -- 1521
									else -- 1521
										address = url -- 1521
									end -- 1521
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1522
								else -- 1524
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1524
								end -- 1520
							end) -- 1519
						end) -- 1518
					end -- 1517
				end -- 1497
			end) -- 1475
		end -- 1466
		if not isInEntry then -- 1525
			SetNextWindowSize(Vec2(50, 50)) -- 1526
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1527
			PushStyleColor("WindowBg", transparant, function() -- 1528
				return Begin("Show", displayWindowFlags, function() -- 1528
					if width >= 370 then -- 1529
						local changed -- 1530
						changed, showFooter = Checkbox("##dev", showFooter) -- 1530
						if changed then -- 1530
							config.showFooter = showFooter -- 1531
						end -- 1530
					end -- 1529
				end) -- 1528
			end) -- 1528
		end -- 1525
		if isInEntry or showFooter then -- 1533
			if showStats then -- 1534
				PushStyleVar("WindowRounding", 0, function() -- 1535
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1536
					SetNextWindowSize(Vec2(0, height - 50)) -- 1537
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1538
					config.showStats = showStats -- 1539
				end) -- 1535
			end -- 1534
			if showConsole then -- 1540
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1541
				return PushStyleVar("WindowRounding", 6, function() -- 1542
					return ShowConsole() -- 1543
				end) -- 1542
			end -- 1540
		end -- 1533
	end) -- 1331
end -- 1319
do -- 1546
	local MaxWidth <const> = 960 -- 1547
	local toolOpen = false -- 1549
	local filterText = nil -- 1550
	allEntries.anyEntryMatched = false -- 1551
	allEntries.match = function(name) -- 1552
		local res = not filterText or name:lower():match(filterText) -- 1553
		if res then -- 1554
			allEntries.anyEntryMatched = true -- 1554
		end -- 1554
		return res -- 1555
	end -- 1552
	allEntries.thinSep = function() -- 1557
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1557
			return ImGui.SeparatorText("") -- 1557
		end) -- 1557
	end -- 1557
	entryWindow = threadLoop(function() -- 1559
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1560
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1561
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1562
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1563
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1564
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1565
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1566
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1567
		local connected = syncWebIDEControl() -- 1568
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1570
			if not allEntries.pendingPackagePath then -- 1571
				local path = App:takeReceivedFile() -- 1572
				if path ~= "" then -- 1573
					allEntries.pendingPackagePath = path -- 1573
				end -- 1573
			end -- 1571
			if allEntries.pendingPackagePath then -- 1574
				allEntries.mobileControl.pendingUIMode = true -- 1574
			end -- 1574
		end -- 1570
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1576
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1577
			allEntries.mobileControl.pendingUIMode = nil -- 1578
			applyUIMode(nextMode) -- 1579
		end -- 1576
		if mobileMode and not connected then -- 1580
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1581
				local _list_0 = getMobileFeedEntries() -- 1582
				for _index_0 = 1, #_list_0 do -- 1582
					local entry = _list_0[_index_0] -- 1582
					if entry.fileName == allEntries.importFocusedFile then -- 1583
						feedHost:emit("RestoreFeedEntry", entry) -- 1584
						allEntries.importReveal = false -- 1585
						break -- 1586
					end -- 1583
				end -- 1582
			end -- 1581
			if isInEntry and not feedHost then -- 1587
				applyUIMode(true) -- 1587
			end -- 1587
			return -- 1588
		end -- 1580
		if App.fpsLimited ~= config.fpsLimited then -- 1589
			config.fpsLimited = App.fpsLimited -- 1590
		end -- 1589
		if App.targetFPS ~= config.targetFPS then -- 1591
			config.targetFPS = App.targetFPS -- 1592
		end -- 1591
		if View.vsync ~= config.vsync then -- 1593
			config.vsync = View.vsync -- 1594
		end -- 1593
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1595
			config.fixedFPS = Director.scheduler.fixedFPS -- 1596
		end -- 1595
		if Director.profilerSending ~= config.webProfiler then -- 1597
			config.webProfiler = Director.profilerSending -- 1598
		end -- 1597
		if urlClicked then -- 1599
			local _, result = coroutine.resume(urlClicked) -- 1600
			if result then -- 1601
				coroutine.close(urlClicked) -- 1602
				urlClicked = nil -- 1603
			end -- 1601
		end -- 1599
		if not isInEntry then -- 1604
			return -- 1604
		end -- 1604
		local zh = useChinese -- 1605
		local themeColor = App.themeColor -- 1606
		if connected then -- 1607
			local width, height -- 1608
			do -- 1608
				local _obj_0 = App.visualSize -- 1608
				width, height = _obj_0.width, _obj_0.height -- 1608
			end -- 1608
			SetNextWindowBgAlpha(0.5) -- 1609
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1610
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1611
				Separator() -- 1612
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1613
				if iconTex then -- 1614
					Image(icon, Vec2(24, 24)) -- 1615
					SameLine() -- 1616
				end -- 1614
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1617
				TextColored(descColor, slogon) -- 1618
				return Separator() -- 1619
			end) -- 1611
			return -- 1620
		end -- 1607
		if not showEntry then -- 1621
			return -- 1621
		end -- 1621
		local fullWidth, height -- 1623
		do -- 1623
			local _obj_0 = App.visualSize -- 1623
			fullWidth, height = _obj_0.width, _obj_0.height -- 1623
		end -- 1623
		local width = math.min(MaxWidth, fullWidth) -- 1624
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1625
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1626
		SetNextWindowPos(Vec2.zero) -- 1627
		SetNextWindowBgAlpha(0) -- 1628
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1629
		do -- 1630
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1631
				return Begin("Dora Dev", windowFlags, function() -- 1632
					Dummy(Vec2(fullWidth - 20, 0)) -- 1633
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1634
					SameLine() -- 1635
					if Button(zh and "Go 模式" or "Go Mode") then -- 1636
						setUIMode("mobile") -- 1637
					end -- 1636
					if fullWidth >= 540 then -- 1638
						SameLine() -- 1639
						Dummy(Vec2(fullWidth - 540, 0)) -- 1640
						SameLine() -- 1641
						SetNextItemWidth(zh and -95 or -140) -- 1642
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1643
							"AutoSelectAll" -- 1643
						}) then -- 1643
							config.filter = filterBuf.text -- 1644
							allEntries.importFocusedFile = nil -- 1645
							allEntries.importReveal = false -- 1646
						end -- 1643
						SameLine() -- 1647
						if Button(zh and '下载' or 'Download') then -- 1648
							ImGui.OpenPopup("project-download") -- 1648
						end -- 1648
						ImGui.BeginPopup("project-download", function() -- 1649
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1650
								emit("RepositoryImport", nil) -- 1651
							end -- 1650
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1652
								allClear() -- 1653
								return enterDemoEntry({ -- 1655
									entryName = "ResourceDownloader", -- 1655
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1656
								}) -- 1654
							end -- 1652
						end) -- 1649
					end -- 1638
					return Separator() -- 1657
				end) -- 1632
			end) -- 1631
		end -- 1630
		allEntries.anyEntryMatched = false -- 1659
		SetNextWindowPos(Vec2(0, 50)) -- 1660
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1661
		local scrollbarSize <const> = 25 -- 1663
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1664
		do -- 1665
			return PushStyleColor("WindowBg", transparant, function() -- 1666
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1667
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1668
						return PushStyleVar("Alpha", 1, function() -- 1669
							return Begin("Content", windowFlags, function() -- 1670
								local DemoViewWidth <const> = 220 -- 1671
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1672
								if filterText then -- 1673
									filterText = filterText:lower() -- 1673
								end -- 1673
								if App.platform == "Emscripten" then -- 1674
									Dora.globals.webProjects.draw(zh, themeColor) -- 1675
									allEntries.anyEntryMatched = true -- 1676
								end -- 1674
								if #gamesInDev > 0 then -- 1677
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1678
									Columns(columns, false) -- 1679
									local realViewWidth = GetColumnWidth() - 50 -- 1680
									for _index_0 = 1, #gamesInDev do -- 1681
										local game = gamesInDev[_index_0] -- 1681
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1682
										local displayName -- 1691
										if repo then -- 1691
											if zh then -- 1692
												displayName = repo.title.zh -- 1692
											else -- 1692
												displayName = repo.title.en -- 1692
											end -- 1692
										end -- 1691
										if displayName == nil then -- 1693
											displayName = gameName -- 1693
										end -- 1693
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1694
											allEntries.anyEntryMatched = true -- 1695
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1696
											SameLine() -- 1697
											if allEntries.importFocusedFile == fileName then -- 1698
												PushStyleColor("Text", themeColor, function() -- 1699
													return TextWrapped(displayName) -- 1699
												end) -- 1699
											else -- 1701
												TextWrapped(displayName) -- 1701
											end -- 1698
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1702
												ImGui.SetScrollHereY(0.5) -- 1703
												allEntries.importReveal = false -- 1704
											end -- 1702
											if columns > 1 then -- 1705
												if bannerFile and bannerTex then -- 1706
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1707
													local displayWidth <const> = realViewWidth -- 1708
													texHeight = displayWidth * texHeight / texWidth -- 1709
													texWidth = displayWidth -- 1710
													Dummy(Vec2.zero) -- 1711
													SameLine() -- 1712
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1713
												end -- 1706
											else -- 1715
												if bannerFile and bannerTex then -- 1715
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1716
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1717
													local sizing = 0.8 -- 1718
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1719
													texWidth = displayWidth * sizing -- 1720
													if texWidth > 500 then -- 1721
														sizing = 0.6 -- 1722
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1723
														texWidth = displayWidth * sizing -- 1724
													end -- 1721
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1725
													Dummy(Vec2(padding, 0)) -- 1726
													SameLine() -- 1727
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1728
												end -- 1715
											end -- 1705
											if game.needsBuild then -- 1729
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1730
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1731
												enterDemoEntry(game) -- 1732
											end -- 1729
											if #tests == 0 and #examples == 0 then -- 1733
												allEntries.thinSep() -- 1734
											end -- 1733
											NextColumn() -- 1735
										end -- 1694
										local showSep = false -- 1736
										if #examples > 0 then -- 1737
											local showExample = false -- 1738
											for _index_1 = 1, #examples do -- 1739
												local _des_0 = examples[_index_1] -- 1739
												local entryName = _des_0.entryName -- 1739
												if allEntries.match(entryName) then -- 1740
													showExample = true -- 1740
													break -- 1740
												end -- 1740
											end -- 1739
											if showExample then -- 1741
												showSep = true -- 1742
												Columns(1, false) -- 1743
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1744
												SameLine() -- 1745
												local opened -- 1746
												if (filterText ~= nil) then -- 1746
													opened = showExample -- 1746
												else -- 1746
													opened = false -- 1746
												end -- 1746
												if game.exampleOpen == nil then -- 1747
													game.exampleOpen = opened -- 1747
												end -- 1747
												SetNextItemOpen(game.exampleOpen) -- 1748
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1749
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1750
														Columns(maxColumns, false) -- 1751
														for _index_1 = 1, #examples do -- 1752
															local example = examples[_index_1] -- 1752
															local entryName = example.entryName -- 1753
															if not allEntries.match(entryName) then -- 1754
																goto _continue_0 -- 1754
															end -- 1754
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1755
																if Button(entryName, Vec2(-1, 40)) then -- 1756
																	enterDemoEntry(example) -- 1757
																end -- 1756
																return NextColumn() -- 1758
															end) -- 1755
															opened = true -- 1759
															::_continue_0:: -- 1753
														end -- 1752
													end) -- 1750
												end) -- 1749
												game.exampleOpen = opened -- 1760
											end -- 1741
										end -- 1737
										if #tests > 0 then -- 1761
											local showTest = false -- 1762
											for _index_1 = 1, #tests do -- 1763
												local _des_0 = tests[_index_1] -- 1763
												local entryName = _des_0.entryName -- 1763
												if allEntries.match(entryName) then -- 1764
													showTest = true -- 1764
													break -- 1764
												end -- 1764
											end -- 1763
											if showTest then -- 1765
												showSep = true -- 1766
												Columns(1, false) -- 1767
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1768
												SameLine() -- 1769
												local opened -- 1770
												if (filterText ~= nil) then -- 1770
													opened = showTest -- 1770
												else -- 1770
													opened = false -- 1770
												end -- 1770
												if game.testOpen == nil then -- 1771
													game.testOpen = opened -- 1771
												end -- 1771
												SetNextItemOpen(game.testOpen) -- 1772
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1773
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1774
														Columns(maxColumns, false) -- 1775
														for _index_1 = 1, #tests do -- 1776
															local test = tests[_index_1] -- 1776
															local entryName = test.entryName -- 1777
															if not allEntries.match(entryName) then -- 1778
																goto _continue_0 -- 1778
															end -- 1778
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1779
																if Button(entryName, Vec2(-1, 40)) then -- 1780
																	enterDemoEntry(test) -- 1781
																end -- 1780
																return NextColumn() -- 1782
															end) -- 1779
															opened = true -- 1783
															::_continue_0:: -- 1777
														end -- 1776
													end) -- 1774
												end) -- 1773
												game.testOpen = opened -- 1784
											end -- 1765
										end -- 1761
										if showSep then -- 1785
											Columns(1, false) -- 1786
											allEntries.thinSep() -- 1787
											Columns(columns, false) -- 1788
										end -- 1785
									end -- 1681
								end -- 1677
								if #doraTools > 0 then -- 1789
									local showTool = false -- 1790
									for _index_0 = 1, #doraTools do -- 1791
										local _des_0 = doraTools[_index_0] -- 1791
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1791
										local displayName -- 1792
										if repo then -- 1792
											if zh then -- 1793
												displayName = repo.title.zh -- 1793
											else -- 1793
												displayName = repo.title.en -- 1793
											end -- 1793
										end -- 1792
										if displayName == nil then -- 1794
											displayName = entryName -- 1794
										end -- 1794
										if allEntries.match(displayName) then -- 1795
											showTool = true -- 1795
											break -- 1795
										end -- 1795
									end -- 1791
									if not showTool then -- 1796
										goto endEntry -- 1796
									end -- 1796
									Columns(1, false) -- 1797
									TextColored(themeColor, "Dora SSR:") -- 1798
									SameLine() -- 1799
									Text(zh and "开发支持" or "Development Support") -- 1800
									Separator() -- 1801
									if #doraTools > 0 then -- 1802
										local opened -- 1803
										if (filterText ~= nil) then -- 1803
											opened = showTool -- 1803
										else -- 1803
											opened = false -- 1803
										end -- 1803
										SetNextItemOpen(toolOpen) -- 1804
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1805
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1806
												Columns(maxColumns, false) -- 1807
												for _index_0 = 1, #doraTools do -- 1808
													local tool = doraTools[_index_0] -- 1808
													local entryName, repo = tool.entryName, tool.repo -- 1809
													local displayName -- 1810
													if repo then -- 1810
														if zh then -- 1811
															displayName = repo.title.zh -- 1811
														else -- 1811
															displayName = repo.title.en -- 1811
														end -- 1811
													end -- 1810
													if displayName == nil then -- 1812
														displayName = entryName -- 1812
													end -- 1812
													if not allEntries.match(displayName) then -- 1813
														goto _continue_0 -- 1813
													end -- 1813
													if Button(displayName, Vec2(-1, 40)) then -- 1814
														enterDemoEntry(tool) -- 1815
													end -- 1814
													NextColumn() -- 1816
													::_continue_0:: -- 1809
												end -- 1808
												Columns(1, false) -- 1817
												opened = true -- 1818
											end) -- 1806
										end) -- 1805
										toolOpen = opened -- 1819
									end -- 1802
								end -- 1789
								::endEntry:: -- 1820
								if not allEntries.anyEntryMatched then -- 1821
									SetNextWindowBgAlpha(0) -- 1822
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1823
									Begin("Entries Not Found", displayWindowFlags, function() -- 1824
										Separator() -- 1825
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1826
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1827
										return Separator() -- 1828
									end) -- 1824
								end -- 1821
								Columns(1, false) -- 1829
								Dummy(Vec2(100, 80)) -- 1830
								return ScrollWhenDraggingOnVoid() -- 1831
							end) -- 1670
						end) -- 1669
					end) -- 1668
				end) -- 1667
			end) -- 1666
		end -- 1665
	end) -- 1559
end -- 1546
if not (App.platform == "Emscripten") then -- 1836
	local sceneModuleCache = moduleCache -- 1837
	moduleCache = { } -- 1838
	webStatus = oldRequire("Script.Dev.WebServer") -- 1839
	moduleCache = sceneModuleCache -- 1840
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1841
		thread(function() -- 1842
			wait(function() -- 1843
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1843
			end) -- 1843
			if App.webIDEEnabled then -- 1844
				return emit("AppWebView", "/ide/show", true) -- 1844
			end -- 1844
		end) -- 1842
	end -- 1841
end -- 1836
local _anon_func_10 = function(saved) -- 1867
	local _val_0 = saved.kind -- 1867
	return "local" == _val_0 or "discover" == _val_0 -- 1867
end -- 1867
local _anon_func_11 = function(saved) -- 1871
	local _val_0 = saved.activeTab -- 1871
	return "local" == _val_0 or "discover" == _val_0 -- 1871
end -- 1871
local _anon_func_12 = function(webStatus) -- 2036
	if webStatus ~= nil then -- 2036
		return webStatus.url -- 2036
	end -- 2036
	return nil -- 2036
end -- 2036
startMobileUI = function() -- 1846
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1847
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1848
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1849
	local getMobileFeedResources -- 1850
	do -- 1850
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1850
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1850
	end -- 1850
	local loadCachedCatalog -- 1851
	do -- 1851
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1851
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1851
	end -- 1851
	local getResourceInstallPath, getInstalledCatalogResource -- 1852
	do -- 1852
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1852
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1852
	end -- 1852
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1853
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1854
	local feedOptions = nil -- 1855
	local mobileLaunchErrors = { } -- 1856
	local withMobileLaunchErrors -- 1857
	withMobileLaunchErrors = function(items) -- 1857
		for _index_0 = 1, #items do -- 1858
			local item = items[_index_0] -- 1858
			item.launchError = mobileLaunchErrors[item.id] -- 1859
		end -- 1858
		return items -- 1860
	end -- 1857
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1861
	local loadRememberedMobileFeedState -- 1862
	loadRememberedMobileFeedState = function() -- 1862
		local raw = rememberedMobileFeedData -- 1863
		if not (type(raw) == "string" and raw ~= "") then -- 1864
			return -- 1864
		end -- 1864
		local ok, saved = pcall(json.decode, raw) -- 1865
		if not (ok and type(saved) == "table") then -- 1866
			return -- 1866
		end -- 1866
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1867
			local state = { -- 1868
				activeTab = saved.kind -- 1868
			} -- 1868
			state[saved.kind] = saved -- 1869
			return state -- 1870
		end -- 1867
		local state = { -- 1871
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1871
		} -- 1871
		local _list_0 = { -- 1872
			"local", -- 1872
			"discover" -- 1872
		} -- 1872
		for _index_0 = 1, #_list_0 do -- 1872
			local kind = _list_0[_index_0] -- 1872
			local entry = saved[kind] -- 1873
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1874
				state[kind] = entry -- 1874
			end -- 1874
		end -- 1872
		return state -- 1875
	end -- 1862
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1876
		activeTab = "local" -- 1876
	} -- 1876
	local rememberMobileFeedEntry -- 1877
	rememberMobileFeedEntry = function(entry) -- 1877
		rememberedMobileFeedState.activeTab = entry.kind -- 1878
		rememberedMobileFeedState[entry.kind] = { -- 1880
			id = entry.id, -- 1880
			kind = entry.kind, -- 1881
			workDir = entry.workDir, -- 1882
			fileName = entry.fileName -- 1883
		} -- 1879
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1885
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1886
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1887
			rememberedMobileFeedData -- 1887
		}) -- 1887
	end -- 1877
	local restartMobileFeed -- 1888
	restartMobileFeed = function(entry) -- 1888
		if feedHost then -- 1889
			feedHost:removeFromParent(true) -- 1889
		end -- 1889
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1890
		local initialEntries = { } -- 1891
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1892
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1893
		feedOptions.initialEntries = initialEntries -- 1894
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1895
	end -- 1888
	local startMobilePlay -- 1896
	startMobilePlay = function(entry, resumeRemix) -- 1896
		if resumeRemix == nil then -- 1896
			resumeRemix = false -- 1896
		end -- 1896
		if HttpServer.wsConnectionCount > 0 then -- 1897
			return -- 1897
		end -- 1897
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1898
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1899
			if resumeRemix and remixHost and remixHost.parent then -- 1900
				remixHost.visible = true -- 1901
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1902
			else -- 1904
				restartMobileFeed(entry) -- 1904
			end -- 1900
			return -- 1905
		end -- 1898
		local originFeed = feedHost -- 1906
		local originRemix = resumeRemix and remixHost or nil -- 1907
		if originRemix then -- 1908
			originRemix.visible = false -- 1909
		else -- 1911
			if remixHost then -- 1911
				remixHost:removeFromParent(true) -- 1911
			end -- 1911
			remixHost = nil -- 1912
		end -- 1908
		mobileLaunchErrors[entry.id] = nil -- 1913
		entry.launchError = nil -- 1914
		local playActive = true -- 1915
		local playHost = nil -- 1916
		local restoreMobileFeed -- 1917
		restoreMobileFeed = function() -- 1917
			if not playActive then -- 1918
				return -- 1918
			end -- 1918
			playActive = false -- 1919
			if playHost and playHost.parent then -- 1921
				playHost:removeFromParent(true) -- 1921
			end -- 1921
			playHost = nil -- 1922
			allClear() -- 1923
			isInEntry = true -- 1924
			currentEntry = nil -- 1925
			if originRemix and originRemix.parent and mobileMode then -- 1926
				originRemix.visible = true -- 1927
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1928
			else -- 1930
				return restartMobileFeed(entry) -- 1930
			end -- 1926
		end -- 1917
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1932
			onExit = function() -- 1932
				return restoreMobileFeed() -- 1932
			end, -- 1932
			onRuntimeError = function() -- 1933
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1934
				return restoreMobileFeed() -- 1935
			end -- 1933
		})) -- 1931
		return thread(function() -- 1937
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1941
			if not playActive then -- 1942
				return -- 1942
			end -- 1942
			if success then -- 1943
				if originFeed and originFeed.parent then -- 1944
					originFeed.visible = false -- 1944
				end -- 1944
				return -- 1945
			end -- 1943
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1946
			return restoreMobileFeed() -- 1947
		end) -- 1937
	end -- 1896
	feedOptions = { -- 1949
		takeReceivedFile = function() -- 1949
			if allEntries.pendingPackagePath then -- 1950
				local path = allEntries.pendingPackagePath -- 1951
				allEntries.pendingPackagePath = nil -- 1952
				return path -- 1953
			end -- 1950
			return App:takeReceivedFile() -- 1954
		end, -- 1949
		onSwitchMode = function() -- 1955
			if HttpServer.wsConnectionCount == 0 then -- 1955
				allEntries.mobileControl.pendingUIMode = false -- 1955
			end -- 1955
		end, -- 1955
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1956
		getLocalEntries = function(importedProjectPath) -- 1957
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1958
			feedOptions.dirtyProjectPath = nil -- 1959
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1960
			local cached = loadCachedCatalog() -- 1961
			if cached.success and cached.snapshot then -- 1962
				for _index_0 = 1, #items do -- 1963
					local entry = items[_index_0] -- 1963
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1964
					if resource then -- 1965
						entry.resource = resource -- 1966
						entry.catalogCommit = cached.snapshot.commit -- 1967
					end -- 1965
				end -- 1963
			end -- 1962
			return items -- 1968
		end, -- 1957
		syncDiscover = function(onProgress, onDone, force) -- 1969
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1969
		end, -- 1969
		getDiscoverEntries = function() -- 1970
			local cached = loadCachedCatalog() -- 1971
			if not (cached.success and cached.snapshot) then -- 1972
				return { } -- 1972
			end -- 1972
			local items = { } -- 1973
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1974
			for _index_0 = 1, #_list_0 do -- 1974
				local resource = _list_0[_index_0] -- 1974
				local installed = lifecycle.isMobileResourceReady(resource) -- 1975
				local installPath = getResourceInstallPath(resource.id) -- 1976
				items[#items + 1] = { -- 1978
					id = resource.id, -- 1978
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1979
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 1980
					kind = "discover", -- 1981
					bannerFile = resource.bannerPath, -- 1982
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 1983
					sourceUrl = resource.versions[1].sources[1].url, -- 1984
					workDir = installed and installPath or nil, -- 1985
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 1986
					installed = installed, -- 1987
					resource = resource, -- 1988
					catalogCommit = cached.snapshot.commit, -- 1989
					launchError = mobileLaunchErrors[resource.id] -- 1990
				} -- 1977
			end -- 1974
			return items -- 1992
		end, -- 1970
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 1993
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 1994
				return onDone(result.success, result.entry, result.message, result.repairable) -- 1995
			end), repairIncomplete, isCanceled) -- 1994
		end, -- 1993
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 1997
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 1998
				return onDone(result.success, result.entry, result.message, result.forceable) -- 1999
			end), isCanceled) -- 1998
		end, -- 1997
		createProject = function(name, language) -- 2001
			local result = projectCreate.createMobileProject(name, language) -- 2002
			if not result.success then -- 2003
				return result -- 2003
			end -- 2003
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2004
			for _index_0 = 1, #_list_0 do -- 2004
				local entry = _list_0[_index_0] -- 2004
				if entry.workDir == result.workDir then -- 2005
					return { -- 2006
						success = true, -- 2006
						entry = entry -- 2006
					} -- 2006
				end -- 2005
			end -- 2004
			return { -- 2007
				success = false, -- 2007
				error = "created-project-not-found" -- 2007
			} -- 2007
		end, -- 2001
		onPlay = function(entry) -- 2008
			return startMobilePlay(entry) -- 2008
		end, -- 2008
		onRemix = function(entry, createProject) -- 2009
			if HttpServer.wsConnectionCount > 0 then -- 2010
				return -- 2010
			end -- 2010
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2011
			local originFeed = feedHost -- 2012
			feedHost.visible = false -- 2013
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2015
				entry = entry, -- 2015
				createProject = createProject, -- 2016
				onProjectChanged = function(current) -- 2017
					feedOptions.dirtyProjectPath = current.workDir -- 2017
				end, -- 2017
				onBack = function() -- 2018
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2019
						if entry.workDir then -- 2020
							originFeed:emit("RestoreFeedEntry", entry) -- 2020
						end -- 2020
						originFeed.visible = true -- 2021
					end -- 2019
				end, -- 2018
				onPlay = function(current) -- 2022
					return startMobilePlay(current, true) -- 2022
				end -- 2022
			})) -- 2014
		end -- 2009
	} -- 1948
	if not (App.platform == "Emscripten") then -- 2025
		feedOptions.onOpenWebIDE = function() -- 2026
			if HttpServer.wsConnectionCount > 0 then -- 2027
				return -- 2027
			end -- 2027
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2028
			return trackMobileHost(panel.startMobileWebIDE({ -- 2030
				getState = function() -- 2030
					local code = getAuthCode() -- 2031
					local now = os.time() -- 2032
					local pending = AuthSession.getPending() -- 2033
					if pending and now >= pending.expiresAt then -- 2034
						pending = nil -- 2034
					end -- 2034
					return { -- 2036
						url = _anon_func_12(webStatus), -- 2036
						pin = code, -- 2037
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2038
						pending = pending -- 2039
					} -- 2035
				end, -- 2030
				approve = AuthSession.approvePending -- 2041
			})) -- 2029
		end -- 2026
	end -- 2025
	return restartMobileFeed() -- 2043
end -- 1846
if mobileMode then -- 2045
	applyUIMode(true) -- 2045
end -- 2045
return _module_0 -- 1
