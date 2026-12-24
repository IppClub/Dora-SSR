-- [yue]: D:/program/open/Dora-V2-compat/Assets/Script/Dev/Entry.yue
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
local assert <const> = assert -- 11
local xpcall <const> = xpcall -- 11
local error <const> = error -- 11
local dofile <const> = dofile -- 11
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
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "webIDELeftTab", "webIDERecentProjects", "showPreview", "mobileFeed", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
config:load() -- 100
oldRequire("Dev.ImportIDE") -- 103
if not (config.webIDEEnabled ~= nil) then -- 105
	config.webIDEEnabled = true -- 106
end -- 105
App.webIDEEnabled = config.webIDEEnabled -- 107
if not (config.writablePath ~= nil) then -- 109
	config.writablePath = Content.appPath -- 110
end -- 109
if not (config.webIDEConnected ~= nil) then -- 112
	config.webIDEConnected = false -- 113
end -- 112
if (config.fpsLimited ~= nil) then -- 115
	App.fpsLimited = config.fpsLimited -- 116
else -- 118
	config.fpsLimited = App.fpsLimited -- 118
end -- 115
if (config.targetFPS ~= nil) then -- 120
	App.targetFPS = math.floor(config.targetFPS) -- 121
else -- 123
	config.targetFPS = App.targetFPS -- 123
end -- 120
if (config.vsync ~= nil) then -- 125
	View.vsync = config.vsync -- 126
else -- 128
	config.vsync = View.vsync -- 128
end -- 125
if (config.fixedFPS ~= nil) then -- 130
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 131
else -- 133
	config.fixedFPS = Director.scheduler.fixedFPS -- 133
end -- 130
if not (config.showPreview ~= nil) then -- 135
	config.showPreview = true -- 136
end -- 135
if not (config.mobileFeed ~= nil) then -- 138
	local _val_0 = App.platform -- 139
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 139
end -- 138
if not (config.webIDETourCompleted ~= nil) then -- 141
	config.webIDETourCompleted = false -- 142
end -- 141
if not (config.webIDELeftTab ~= nil) then -- 144
	config.webIDELeftTab = "projects" -- 145
end -- 144
if not (config.webIDERecentProjects ~= nil) then -- 147
	config.webIDERecentProjects = "[]" -- 148
end -- 147
local showEntry = true -- 151
if isDesktop then -- 153
	if config.fullScreen then -- 154
		App.fullScreen = true -- 155
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 156
		local size = Size(config.winWidth, config.winHeight) -- 157
		if App.winSize ~= size then -- 158
			App.winSize = size -- 159
		end -- 158
		local winX, winY -- 160
		do -- 160
			local _obj_0 = App.winPosition -- 160
			winX, winY = _obj_0.x, _obj_0.y -- 160
		end -- 160
		if (config.winX ~= nil) then -- 161
			winX = config.winX -- 162
		else -- 164
			config.winX = -1 -- 164
		end -- 161
		if (config.winY ~= nil) then -- 165
			winY = config.winY -- 166
		else -- 168
			config.winY = -1 -- 168
		end -- 165
		App.winPosition = Vec2(winX, winY) -- 169
	end -- 154
	if (config.alwaysOnTop ~= nil) then -- 170
		App.alwaysOnTop = config.alwaysOnTop -- 171
	else -- 173
		config.alwaysOnTop = false -- 173
	end -- 170
	if (config.virtualGamepadEnabled ~= nil) then -- 174
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 175
	else -- 177
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 177
	end -- 174
end -- 153
if (config.themeColor ~= nil) then -- 179
	App.themeColor = Color(config.themeColor) -- 180
else -- 182
	config.themeColor = App.themeColor:toARGB() -- 182
end -- 179
if not (config.locale ~= nil) then -- 184
	config.locale = App.locale -- 185
end -- 184
local showStats = false -- 187
if (config.showStats ~= nil) then -- 188
	showStats = config.showStats -- 189
else -- 191
	config.showStats = showStats -- 191
end -- 188
local showConsole = false -- 193
if (config.showConsole ~= nil) then -- 194
	showConsole = config.showConsole -- 195
else -- 197
	config.showConsole = showConsole -- 197
end -- 194
local showFooter = true -- 199
if (config.showFooter ~= nil) then -- 200
	showFooter = config.showFooter -- 201
else -- 203
	config.showFooter = showFooter -- 203
end -- 200
local setFooterVisible -- 205
setFooterVisible = function(visible) -- 205
	if visible == nil then -- 205
		visible = true -- 205
	end -- 205
	showFooter = visible -- 206
	config.showFooter = showFooter -- 207
end -- 205
_module_0["setFooterVisible"] = setFooterVisible -- 205
local filterBuf = Buffer(20) -- 209
if (config.filter ~= nil) then -- 210
	filterBuf.text = config.filter -- 211
else -- 213
	config.filter = "" -- 213
end -- 210
local engineDev = false -- 215
if (config.engineDev ~= nil) then -- 216
	engineDev = config.engineDev -- 217
else -- 219
	config.engineDev = engineDev -- 219
end -- 216
if (config.webProfiler ~= nil) then -- 221
	Director.profilerSending = config.webProfiler -- 222
else -- 224
	config.webProfiler = true -- 224
	Director.profilerSending = true -- 225
end -- 221
if not (config.drawerWidth ~= nil) then -- 227
	config.drawerWidth = 200 -- 228
end -- 227
_module_0.getConfig = function() -- 230
	return config -- 230
end -- 230
_module_0.getEngineDev = function() -- 231
	if not App.debugging then -- 232
		return false -- 232
	end -- 232
	return config.engineDev -- 233
end -- 231
_module_0.connectWebIDE = function(embedded) -- 235
	if embedded == nil then -- 235
		embedded = false -- 235
	end -- 235
	if not config.webIDEConnected then -- 236
		config.webIDEConnected = true -- 237
		if not embedded and isDesktop then -- 238
			local ratio = App.winSize.width / App.visualSize.width -- 239
			App.winSize = Size(640 * ratio, 480 * ratio) -- 240
		end -- 238
	end -- 236
end -- 235
local updateState = nil -- 243
local checkForUpdates -- 244
do -- 244
	local updateSceneCache = moduleCache -- 245
	moduleCache = { } -- 246
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 247
	moduleCache = updateSceneCache -- 248
	updateState = updater.getState() -- 250
	if config.updateNotificationVersion ~= App.version then -- 251
		config.updateNotification = false -- 252
	end -- 251
	config.updateNotificationVersion = App.version -- 253
	updateState.available = config.updateNotification == true -- 254
	local publishUpdateState -- 255
	publishUpdateState = function(state) -- 255
		updateState = state -- 256
		config.updateNotification = state.available -- 257
		config.updateNotificationVersion = App.version -- 258
		config.ignoredUpdateVersion = state.ignoredVersion -- 259
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 260
			config.lastUpdateCheck = state.checkedAt -- 261
		end -- 260
	end -- 255
	updater.bindEntryState((function() -- 262
		return updateState -- 262
	end), publishUpdateState, config.ignoredUpdateVersion) -- 262
	checkForUpdates = function(manual, source) -- 263
		if manual == nil then -- 263
			manual = true -- 263
		end -- 263
		if source == nil then -- 263
			source = nil -- 263
		end -- 263
		if not manual then -- 264
			if App.platform == "Emscripten" then -- 265
				return false -- 265
			end -- 265
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 266
				return false -- 267
			end -- 266
		end -- 264
		return updater.checkForUpdates(source) -- 268
	end -- 263
end -- 244
_module_0.getUpdateState = function() -- 269
	return updateState -- 269
end -- 269
_module_0.checkForUpdates = checkForUpdates -- 270
thread(function() -- 271
	sleep(2) -- 272
	return checkForUpdates(false) -- 273
end) -- 271
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 275
do -- 275
	local _obj_0 = require("Utils") -- 275
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 275
end -- 275
local yueext = yue.options.extension -- 276
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 278
local building = false -- 280
local getAllFiles -- 282
getAllFiles = function(path, exts, recursive) -- 282
	if recursive == nil then -- 282
		recursive = true -- 282
	end -- 282
	local filters = Set(exts) -- 283
	local files -- 284
	if recursive then -- 284
		files = Content:getAllFiles(path) -- 285
	else -- 287
		files = Content:getFiles(path) -- 287
	end -- 284
	local _accum_0 = { } -- 288
	local _len_0 = 1 -- 288
	for _index_0 = 1, #files do -- 288
		local file = files[_index_0] -- 288
		if not filters[Path:getExt(file)] then -- 289
			goto _continue_0 -- 289
		end -- 289
		_accum_0[_len_0] = file -- 290
		_len_0 = _len_0 + 1 -- 289
		::_continue_0:: -- 289
	end -- 288
	return _accum_0 -- 288
end -- 282
_module_0["getAllFiles"] = getAllFiles -- 282
local getFileEntries -- 292
getFileEntries = function(path, recursive, excludeFiles) -- 292
	if recursive == nil then -- 292
		recursive = true -- 292
	end -- 292
	if excludeFiles == nil then -- 292
		excludeFiles = nil -- 292
	end -- 292
	local entries = { } -- 293
	local excludes -- 294
	if excludeFiles then -- 294
		excludes = Set(excludeFiles) -- 295
	end -- 294
	local _list_0 = getAllFiles(path, { -- 296
		"lua", -- 296
		"xml", -- 296
		yueext, -- 296
		"tl" -- 296
	}, recursive) -- 296
	for _index_0 = 1, #_list_0 do -- 296
		local file = _list_0[_index_0] -- 296
		local entryName = Path:getName(file) -- 297
		if excludes and excludes[entryName] then -- 298
			goto _continue_0 -- 299
		end -- 298
		local fileName = Path:replaceExt(file, "") -- 300
		fileName = Path(path, fileName) -- 301
		local entryAdded -- 302
		for _index_1 = 1, #entries do -- 302
			local _des_0 = entries[_index_1] -- 302
			local ename, efile = _des_0.entryName, _des_0.fileName -- 302
			if entryName == ename and efile == fileName then -- 303
				entryAdded = true -- 303
				break -- 303
			end -- 303
		end -- 302
		if entryAdded then -- 304
			goto _continue_0 -- 304
		end -- 304
		local entry = { -- 305
			entryName = entryName, -- 305
			fileName = fileName -- 305
		} -- 305
		entries[#entries + 1] = entry -- 306
		::_continue_0:: -- 297
	end -- 296
	table.sort(entries, function(a, b) -- 307
		return a.entryName < b.entryName -- 307
	end) -- 307
	return entries -- 308
end -- 292
local allEntries = { -- 310
	dirty = { }, -- 310
	hasDirty = false, -- 310
	runId = 0 -- 310
} -- 310
allEntries.projectEntry = function(root, project, noPreview) -- 312
	project = Director:findProjectEntry(root) or project -- 313
	local projectPath = root -- 314
	local fileName, workDir = project.file, project.root -- 315
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 316
	local repo = nil -- 317
	if Content:exist(repoFile) then -- 318
		local str = Content:load(repoFile) -- 319
		if str then -- 319
			repo = json.decode(str) -- 320
		end -- 319
	end -- 318
	local entryName = Path:getName(root) -- 321
	local examples = { } -- 322
	local tests = { } -- 323
	local examplePath = Path(workDir, "Example") -- 324
	if Content:exist(examplePath) then -- 325
		local _list_0 = getFileEntries(examplePath) -- 326
		for _index_0 = 1, #_list_0 do -- 326
			local _des_0 = _list_0[_index_0] -- 326
			local name, ePath = _des_0.entryName, _des_0.fileName -- 326
			local entry = { -- 328
				entryName = name, -- 328
				fileName = Path(examplePath, ePath), -- 329
				workDir = workDir -- 330
			} -- 327
			examples[#examples + 1] = entry -- 332
		end -- 326
	end -- 325
	local testPath = Path(workDir, "Test") -- 333
	if Content:exist(testPath) then -- 334
		local _list_0 = getFileEntries(testPath) -- 335
		for _index_0 = 1, #_list_0 do -- 335
			local _des_0 = _list_0[_index_0] -- 335
			local name, tPath = _des_0.entryName, _des_0.fileName -- 335
			local entry = { -- 337
				entryName = name, -- 337
				fileName = Path(testPath, tPath), -- 338
				workDir = workDir -- 339
			} -- 336
			tests[#tests + 1] = entry -- 341
		end -- 335
	end -- 334
	local entry = { -- 342
		entryName = entryName, -- 342
		fileName = fileName, -- 342
		projectPath = projectPath, -- 342
		workDir = workDir, -- 342
		examples = examples, -- 342
		tests = tests, -- 342
		repo = repo, -- 342
		projectKind = project.kind, -- 342
		needsBuild = project.needsBuild -- 342
	} -- 342
	local bannerFile -- 343
	do -- 343
		local _val_0 -- 343
		repeat -- 343
			if noPreview then -- 344
				_val_0 = nil -- 344
				break -- 344
			end -- 344
			if not config.showPreview then -- 345
				_val_0 = nil -- 345
				break -- 345
			end -- 345
			local f = Path(projectPath, ".dora", "banner.jpg") -- 346
			if Content:exist(f) then -- 347
				_val_0 = f -- 347
				break -- 347
			end -- 347
			f = Path(projectPath, ".dora", "banner.png") -- 348
			if Content:exist(f) then -- 349
				_val_0 = f -- 349
				break -- 349
			end -- 349
			f = Path(projectPath, "Image", "banner.jpg") -- 350
			if Content:exist(f) then -- 351
				_val_0 = f -- 351
				break -- 351
			end -- 351
			f = Path(projectPath, "Image", "banner.png") -- 352
			if Content:exist(f) then -- 353
				_val_0 = f -- 353
				break -- 353
			end -- 353
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 354
			if Content:exist(f) then -- 355
				_val_0 = f -- 355
				break -- 355
			end -- 355
		until true -- 343
		bannerFile = _val_0 -- 343
	end -- 343
	if bannerFile then -- 357
		entry.bannerFile = bannerFile -- 360
		thread(function() -- 361
			if Cache:loadAsync(bannerFile) then -- 362
				local bannerTex = Texture2D(bannerFile) -- 363
				if bannerTex then -- 363
					entry.bannerTex = bannerTex -- 364
				end -- 363
			end -- 362
		end) -- 361
	end -- 357
	return entry -- 365
end -- 312
allEntries.scanDir = function(path, dir, noPreview) -- 367
	if noPreview == nil then -- 367
		noPreview = false -- 367
	end -- 367
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 368
		return { } -- 368
	end -- 368
	local root = Path(path, dir) -- 369
	do -- 370
		local project = Director:findProjectEntry(root, false, true) -- 370
		if project then -- 370
			return { -- 371
				allEntries.projectEntry(root, project, noPreview) -- 371
			} -- 371
		end -- 370
	end -- 370
	local dirs = Set({ }) -- 374
	local candidates = { } -- 375
	local _list_0 = Content:getAllFiles(root) -- 376
	for _index_0 = 1, #_list_0 do -- 376
		local file = _list_0[_index_0] -- 376
		local relative = Path:getPath(file) -- 377
		while relative ~= "" and not dirs[relative] do -- 378
			dirs[relative] = true -- 379
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 380
				candidates[#candidates + 1] = Path(root, relative) -- 381
			end -- 380
			relative = Path:getPath(relative) -- 382
		end -- 378
	end -- 376
	table.sort(candidates) -- 383
	local entries = { } -- 384
	for _index_0 = 1, #candidates do -- 385
		local candidate = candidates[_index_0] -- 385
		local insideProject -- 386
		for _index_1 = 1, #entries do -- 386
			local entry = entries[_index_1] -- 386
			local relative = Path:getRelative(candidate, entry.projectPath) -- 387
			local prefix = relative:sub(1, 3) -- 388
			if relative ~= "" and relative ~= ".." and prefix ~= "../" and prefix ~= "..\\" and not Content:isAbsolutePath(relative) then -- 389
				insideProject = true -- 389
				break -- 389
			end -- 389
		end -- 386
		if insideProject then -- 390
			goto _continue_0 -- 390
		end -- 390
		local project = Director:findProjectEntry(candidate, false, true) -- 391
		if project then -- 391
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 392
		end -- 391
		::_continue_0:: -- 386
	end -- 385
	return entries -- 393
end -- 367
local getProjectEntries -- 395
getProjectEntries = function(path, noPreview) -- 395
	if noPreview == nil then -- 395
		noPreview = false -- 395
	end -- 395
	local entries = { } -- 396
	local _list_0 = Content:getDirs(path) -- 397
	for _index_0 = 1, #_list_0 do -- 397
		local dir = _list_0[_index_0] -- 397
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 398
		for _index_1 = 1, #_list_1 do -- 398
			local entry = _list_1[_index_1] -- 398
			entries[#entries + 1] = entry -- 399
		end -- 398
	end -- 397
	table.sort(entries, function(a, b) -- 400
		return a.entryName < b.entryName -- 400
	end) -- 400
	return entries -- 401
end -- 395
_module_0["getProjectEntries"] = getProjectEntries -- 395
local gamesInDev -- 403
local doraTools -- 404
local isToolEntry -- 406
isToolEntry = function(entry) -- 406
	do -- 407
		local _type_0 = type(entry) -- 407
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 407
		if _tab_0 then -- 407
			local categories -- 407
			do -- 407
				local _obj_0 = entry.repo -- 407
				local _type_1 = type(_obj_0) -- 407
				if "table" == _type_1 or "userdata" == _type_1 then -- 407
					categories = _obj_0.categories -- 407
				end -- 407
			end -- 407
			if categories ~= nil then -- 407
				for _index_0 = 1, #categories do -- 408
					local category = categories[_index_0] -- 408
					if "string" == type(category) and category:lower() == "tool" then -- 409
						return true -- 410
					end -- 409
				end -- 408
			end -- 407
		end -- 407
	end -- 407
	return false -- 406
end -- 406
local getEntryTitle -- 412
getEntryTitle = function(entry) -- 412
	local title -- 413
	do -- 413
		local repo = entry.repo -- 413
		if repo then -- 413
			if repo.title and "table" == type(repo.title) then -- 414
				if useChinese then -- 415
					title = repo.title.zh -- 415
				else -- 415
					title = repo.title.en -- 415
				end -- 415
			end -- 414
		end -- 413
	end -- 413
	if title ~= nil then -- 416
		return title -- 416
	else -- 416
		return entry.entryName -- 416
	end -- 416
end -- 412
allEntries.rebuildEntries = function() -- 418
	gamesInDev = { } -- 419
	do -- 420
		local _accum_0 = { } -- 420
		local _len_0 = 1 -- 420
		local _list_0 = allEntries.builtinTools -- 420
		for _index_0 = 1, #_list_0 do -- 420
			local tool = _list_0[_index_0] -- 420
			_accum_0[_len_0] = tool -- 420
			_len_0 = _len_0 + 1 -- 420
		end -- 420
		doraTools = _accum_0 -- 420
	end -- 420
	local _list_0 = allEntries.projectEntries -- 421
	for _index_0 = 1, #_list_0 do -- 421
		local entry = _list_0[_index_0] -- 421
		if isToolEntry(entry) then -- 422
			entry.kind = "tool" -- 423
			doraTools[#doraTools + 1] = entry -- 424
		else -- 426
			entry.kind = "game" -- 426
			gamesInDev[#gamesInDev + 1] = entry -- 427
		end -- 422
	end -- 421
	for i = #allEntries, 1, -1 do -- 428
		allEntries[i] = nil -- 429
	end -- 428
	for _index_0 = 1, #gamesInDev do -- 430
		local game = gamesInDev[_index_0] -- 430
		allEntries[#allEntries + 1] = game -- 431
		local examples, tests = game.examples, game.tests -- 432
		for _index_1 = 1, #examples do -- 433
			local example = examples[_index_1] -- 433
			allEntries[#allEntries + 1] = example -- 434
		end -- 433
		for _index_1 = 1, #tests do -- 435
			local test = tests[_index_1] -- 435
			allEntries[#allEntries + 1] = test -- 436
		end -- 435
	end -- 430
end -- 418
local updateEntries -- 438
updateEntries = function() -- 438
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 439
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 440
	local _list_0 = allEntries.builtinTools -- 441
	for _index_0 = 1, #_list_0 do -- 441
		local tool = _list_0[_index_0] -- 441
		tool.kind = "tool" -- 442
		tool.builtin = true -- 443
		if tool.entryName == "RepositoryImporter" then -- 444
			tool.repo = { -- 445
				title = { -- 445
					en = "Import repository", -- 445
					zh = "从仓库导入" -- 445
				} -- 445
			} -- 445
		end -- 444
	end -- 441
	return allEntries.rebuildEntries() -- 446
end -- 438
allEntries.refreshDirtyProjects = function() -- 448
	if not allEntries.hasDirty then -- 449
		return -- 449
	end -- 449
	local dirty = allEntries.dirty -- 450
	allEntries.dirty = { } -- 451
	allEntries.hasDirty = false -- 452
	for projectPath in pairs(dirty) do -- 453
		do -- 454
			local _accum_0 = { } -- 454
			local _len_0 = 1 -- 454
			local _list_0 = allEntries.projectEntries -- 454
			for _index_0 = 1, #_list_0 do -- 454
				local entry = _list_0[_index_0] -- 454
				if entry.projectPath ~= projectPath then -- 454
					_accum_0[_len_0] = entry -- 454
					_len_0 = _len_0 + 1 -- 454
				end -- 454
			end -- 454
			allEntries.projectEntries = _accum_0 -- 454
		end -- 454
		local parentPath = Path:getPath(projectPath) -- 455
		local dir = Path:getFilename(projectPath) -- 456
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 457
		for _index_0 = 1, #_list_0 do -- 457
			local entry = _list_0[_index_0] -- 457
			if entry.projectPath == projectPath then -- 458
				do -- 459
					local _obj_0 = allEntries.projectEntries -- 459
					_obj_0[#_obj_0 + 1] = entry -- 459
				end -- 459
				break -- 460
			end -- 458
		end -- 457
	end -- 453
	table.sort(allEntries.projectEntries, function(a, b) -- 461
		return a.entryName < b.entryName -- 461
	end) -- 461
	return allEntries.rebuildEntries() -- 462
end -- 448
updateEntries() -- 464
local getLaunchEntries -- 466
getLaunchEntries = function(refresh) -- 466
	if refresh == nil then -- 466
		refresh = false -- 466
	end -- 466
	if refresh then -- 467
		updateEntries() -- 467
	end -- 467
	local toInfo -- 468
	toInfo = function(entry, kind) -- 468
		local file = entry.fileName -- 469
		local projectRoot = entry.projectPath -- 470
		local asProj = not entry.builtin -- 471
		return { -- 473
			name = getEntryTitle(entry), -- 473
			file = file, -- 474
			projectRoot = projectRoot, -- 475
			kind = kind, -- 476
			asProj = asProj, -- 477
			projectKind = entry.projectKind, -- 478
			builtin = entry.builtin == true -- 479
		} -- 472
	end -- 468
	local games -- 481
	do -- 481
		local _accum_0 = { } -- 481
		local _len_0 = 1 -- 481
		for _index_0 = 1, #gamesInDev do -- 481
			local game = gamesInDev[_index_0] -- 481
			_accum_0[_len_0] = toInfo(game, "game") -- 481
			_len_0 = _len_0 + 1 -- 481
		end -- 481
		games = _accum_0 -- 481
	end -- 481
	local tools -- 482
	do -- 482
		local _accum_0 = { } -- 482
		local _len_0 = 1 -- 482
		for _index_0 = 1, #doraTools do -- 482
			local tool = doraTools[_index_0] -- 482
			_accum_0[_len_0] = toInfo(tool, "tool") -- 482
			_len_0 = _len_0 + 1 -- 482
		end -- 482
		tools = _accum_0 -- 482
	end -- 482
	return { -- 483
		games = games, -- 483
		tools = tools -- 483
	} -- 483
end -- 466
_module_0["getLaunchEntries"] = getLaunchEntries -- 466
local _anon_func_0 = function(entry, useChinese) -- 500
	local _obj_0 = entry.repo -- 500
	if _obj_0 ~= nil then -- 500
		local _obj_1 = _obj_0.description -- 500
		if _obj_1 ~= nil then -- 500
			return _obj_1[useChinese and "zh" or "en"] -- 500
		end -- 500
		return nil -- 500
	end -- 500
	return nil -- 500
end -- 500
local getMobileFeedEntries -- 485
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 485
	if refresh == nil then -- 485
		refresh = false -- 485
	end -- 485
	if dirtyProjectPath == nil then -- 485
		dirtyProjectPath = nil -- 485
	end -- 485
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 486
		allEntries.dirty[dirtyProjectPath] = true -- 487
		allEntries.hasDirty = true -- 488
	end -- 486
	if refresh then -- 489
		allEntries.dirty = { } -- 490
		allEntries.hasDirty = false -- 491
		updateEntries() -- 492
	else -- 494
		allEntries.refreshDirtyProjects() -- 494
	end -- 489
	local items = { } -- 495
	for _index_0 = 1, #gamesInDev do -- 496
		local entry = gamesInDev[_index_0] -- 496
		items[#items + 1] = { -- 498
			id = entry.entryName, -- 498
			title = getEntryTitle(entry), -- 499
			description = _anon_func_0(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 500
			fileName = entry.fileName, -- 501
			workDir = entry.projectPath, -- 502
			launchDir = entry.workDir, -- 503
			projectKind = entry.projectKind, -- 504
			bannerFile = entry.bannerFile, -- 505
			needsBuild = entry.needsBuild, -- 506
			kind = "local" -- 507
		} -- 497
	end -- 496
	return items -- 509
end -- 485
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 485
local doCompile -- 511
doCompile = function(minify) -- 511
	if building then -- 512
		return -- 512
	end -- 512
	building = true -- 513
	local startTime = App.runningTime -- 514
	local luaFiles = { } -- 515
	local yueFiles = { } -- 516
	local xmlFiles = { } -- 517
	local tlFiles = { } -- 518
	local writablePath = Content.writablePath -- 519
	local buildPaths = { -- 521
		{ -- 522
			Content.assetPath, -- 522
			Path(writablePath, ".build"), -- 523
			"" -- 524
		} -- 521
	} -- 520
	for _index_0 = 1, #gamesInDev do -- 527
		local _des_0 = gamesInDev[_index_0] -- 527
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 527
		if not (projectKind == "dora") then -- 528
			goto _continue_0 -- 528
		end -- 528
		local gamePath = Path:getRelative(projectPath, writablePath) -- 529
		buildPaths[#buildPaths + 1] = { -- 531
			Path(writablePath, gamePath), -- 531
			Path(writablePath, ".build", gamePath), -- 532
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 533
			gamePath -- 534
		} -- 530
		::_continue_0:: -- 528
	end -- 527
	for _index_0 = 1, #buildPaths do -- 535
		local _des_0 = buildPaths[_index_0] -- 535
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 535
		if not Content:exist(inputPath) then -- 536
			goto _continue_1 -- 536
		end -- 536
		local _list_0 = getAllFiles(inputPath, { -- 538
			"lua" -- 538
		}) -- 538
		for _index_1 = 1, #_list_0 do -- 538
			local file = _list_0[_index_1] -- 538
			luaFiles[#luaFiles + 1] = { -- 540
				file, -- 540
				Path(inputPath, file), -- 541
				Path(outputPath, file), -- 542
				gamePath -- 543
			} -- 539
		end -- 538
		local _list_1 = getAllFiles(inputPath, { -- 545
			yueext -- 545
		}) -- 545
		for _index_1 = 1, #_list_1 do -- 545
			local file = _list_1[_index_1] -- 545
			yueFiles[#yueFiles + 1] = { -- 547
				file, -- 547
				Path(inputPath, file), -- 548
				Path(outputPath, Path:replaceExt(file, "lua")), -- 549
				searchPath, -- 550
				gamePath -- 551
			} -- 546
		end -- 545
		local _list_2 = getAllFiles(inputPath, { -- 553
			"xml" -- 553
		}) -- 553
		for _index_1 = 1, #_list_2 do -- 553
			local file = _list_2[_index_1] -- 553
			xmlFiles[#xmlFiles + 1] = { -- 555
				file, -- 555
				Path(inputPath, file), -- 556
				Path(outputPath, Path:replaceExt(file, "lua")), -- 557
				gamePath -- 558
			} -- 554
		end -- 553
		local _list_3 = getAllFiles(inputPath, { -- 560
			"tl" -- 560
		}) -- 560
		for _index_1 = 1, #_list_3 do -- 560
			local file = _list_3[_index_1] -- 560
			if not file:match(".*%.d%.tl$") then -- 561
				tlFiles[#tlFiles + 1] = { -- 563
					file, -- 563
					Path(inputPath, file), -- 564
					Path(outputPath, Path:replaceExt(file, "lua")), -- 565
					searchPath, -- 566
					gamePath -- 567
				} -- 562
			end -- 561
		end -- 560
		::_continue_1:: -- 536
	end -- 535
	local paths -- 569
	do -- 569
		local _tbl_0 = { } -- 569
		local _list_0 = { -- 570
			luaFiles, -- 570
			yueFiles, -- 570
			xmlFiles, -- 570
			tlFiles -- 570
		} -- 570
		for _index_0 = 1, #_list_0 do -- 570
			local files = _list_0[_index_0] -- 570
			for _index_1 = 1, #files do -- 571
				local file = files[_index_1] -- 571
				_tbl_0[Path:getPath(file[3])] = true -- 569
			end -- 569
		end -- 569
		paths = _tbl_0 -- 569
	end -- 569
	for path in pairs(paths) do -- 573
		Content:mkdir(path) -- 573
	end -- 573
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 575
	local fileCount = 0 -- 576
	local errors = { } -- 577
	for _index_0 = 1, #yueFiles do -- 578
		local _des_0 = yueFiles[_index_0] -- 578
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 578
		local filename -- 579
		if gamePath then -- 579
			filename = Path(gamePath, file) -- 579
		else -- 579
			filename = file -- 579
		end -- 579
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 580
			if not codes then -- 581
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 582
				return -- 583
			end -- 581
			local success, result = LintYueGlobals(codes, globals) -- 584
			local yueCodes -- 585
			if not success then -- 586
				yueCodes = Content:load(input) -- 587
				if yueCodes then -- 587
					local CheckTIC80Code -- 588
					do -- 588
						local _obj_0 = require("Utils") -- 588
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 588
					end -- 588
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 589
					if isTIC80 then -- 590
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 591
					end -- 590
				end -- 587
			end -- 586
			if success then -- 592
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 593
			else -- 595
				if yueCodes then -- 595
					local globalErrors = { } -- 596
					for _index_1 = 1, #result do -- 597
						local _des_1 = result[_index_1] -- 597
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 597
						local countLine = 1 -- 598
						local code = "" -- 599
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 600
							if countLine == line then -- 601
								code = lineCode -- 602
								break -- 603
							end -- 601
							countLine = countLine + 1 -- 604
						end -- 600
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 605
					end -- 597
					if #globalErrors > 0 then -- 606
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 606
					end -- 606
				else -- 608
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 608
				end -- 595
				if #errors == 0 then -- 609
					return codes -- 609
				end -- 609
			end -- 592
		end, function(success) -- 580
			if success then -- 610
				print("Yue compiled: " .. tostring(filename)) -- 610
			end -- 610
			fileCount = fileCount + 1 -- 611
		end) -- 580
	end -- 578
	thread(function() -- 613
		for _index_0 = 1, #xmlFiles do -- 614
			local _des_0 = xmlFiles[_index_0] -- 614
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 614
			local filename -- 615
			if gamePath then -- 615
				filename = Path(gamePath, file) -- 615
			else -- 615
				filename = file -- 615
			end -- 615
			local sourceCodes = Content:loadAsync(input) -- 616
			local codes, err = xml.tolua(sourceCodes) -- 617
			if not codes then -- 618
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 619
			else -- 621
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 621
				print("Xml compiled: " .. tostring(filename)) -- 622
			end -- 618
			fileCount = fileCount + 1 -- 623
		end -- 614
	end) -- 613
	thread(function() -- 625
		for _index_0 = 1, #tlFiles do -- 626
			local _des_0 = tlFiles[_index_0] -- 626
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 626
			local filename -- 627
			if gamePath then -- 627
				filename = Path(gamePath, file) -- 627
			else -- 627
				filename = file -- 627
			end -- 627
			local sourceCodes = Content:loadAsync(input) -- 628
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 629
			if not codes then -- 630
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 631
			else -- 633
				Content:saveAsync(output, codes) -- 633
				print("Teal compiled: " .. tostring(filename)) -- 634
			end -- 630
			fileCount = fileCount + 1 -- 635
		end -- 626
	end) -- 625
	return thread(function() -- 637
		wait(function() -- 638
			return fileCount == totalFiles -- 638
		end) -- 638
		if minify then -- 639
			local _list_0 = { -- 640
				yueFiles, -- 640
				xmlFiles, -- 640
				tlFiles -- 640
			} -- 640
			for _index_0 = 1, #_list_0 do -- 640
				local files = _list_0[_index_0] -- 640
				for _index_1 = 1, #files do -- 640
					local file = files[_index_1] -- 640
					local output = Path:replaceExt(file[3], "lua") -- 641
					luaFiles[#luaFiles + 1] = { -- 643
						Path:replaceExt(file[1], "lua"), -- 643
						output, -- 644
						output -- 645
					} -- 642
				end -- 640
			end -- 640
			local FormatMini -- 647
			do -- 647
				local _obj_0 = require("luaminify") -- 647
				FormatMini = _obj_0.FormatMini -- 647
			end -- 647
			for _index_0 = 1, #luaFiles do -- 648
				local _des_0 = luaFiles[_index_0] -- 648
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 648
				if Content:exist(input) then -- 649
					local sourceCodes = Content:loadAsync(input) -- 650
					local res, err = FormatMini(sourceCodes) -- 651
					if res then -- 652
						Content:saveAsync(output, res) -- 653
						print("Minify: " .. tostring(file)) -- 654
					else -- 656
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 656
					end -- 652
				else -- 658
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 658
				end -- 649
			end -- 648
			package.loaded["luaminify.FormatMini"] = nil -- 659
			package.loaded["luaminify.ParseLua"] = nil -- 660
			package.loaded["luaminify.Scope"] = nil -- 661
			package.loaded["luaminify.Util"] = nil -- 662
		end -- 639
		local errorMessage = table.concat(errors, "\n") -- 663
		if errorMessage ~= "" then -- 664
			print(errorMessage) -- 664
		end -- 664
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 665
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 666
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 667
		Content:clearPathCache() -- 668
		teal.clear() -- 669
		yue.clear() -- 670
		building = false -- 671
	end) -- 637
end -- 511
local doClean -- 673
doClean = function() -- 673
	if building then -- 674
		return -- 674
	end -- 674
	local writablePath = Content.writablePath -- 675
	local targetDir = Path(writablePath, ".build") -- 676
	Content:clearPathCache() -- 677
	if Content:remove(targetDir) then -- 678
		return print("Cleaned: " .. tostring(targetDir)) -- 679
	end -- 678
end -- 673
local screenScale = 2.0 -- 681
local scaleContent = false -- 682
local isInEntry = true -- 683
local currentEntry = nil -- 684
local footerWindow = nil -- 686
local entryWindow = nil -- 687
local testingThread = nil -- 688
local mobileMode = config.mobileFeed -- 689
allEntries.mobileControl = { } -- 690
local feedHost = nil -- 691
local remixHost = nil -- 692
local startMobileUI = nil -- 693
allEntries.mobileControl.webControlled = false -- 694
allEntries.mobileControl.mobileHosts = { } -- 695
allEntries.mobileControl.suspendedMobileHosts = { } -- 696
local trackMobileHost -- 698
trackMobileHost = function(host) -- 698
	do -- 699
		local _accum_0 = { } -- 699
		local _len_0 = 1 -- 699
		local _list_0 = allEntries.mobileControl.mobileHosts -- 699
		for _index_0 = 1, #_list_0 do -- 699
			local item = _list_0[_index_0] -- 699
			if item.parent then -- 699
				_accum_0[_len_0] = item -- 699
				_len_0 = _len_0 + 1 -- 699
			end -- 699
		end -- 699
		allEntries.mobileControl.mobileHosts = _accum_0 -- 699
	end -- 699
	do -- 700
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 700
		_obj_0[#_obj_0 + 1] = host -- 700
	end -- 700
	return host -- 701
end -- 698
local clearMobileUI -- 703
clearMobileUI = function() -- 703
	local _list_0 = allEntries.mobileControl.mobileHosts -- 704
	for _index_0 = 1, #_list_0 do -- 704
		local host = _list_0[_index_0] -- 704
		if host.parent then -- 705
			host:removeFromParent(true) -- 705
		end -- 705
	end -- 704
	allEntries.mobileControl.mobileHosts = { } -- 706
	allEntries.mobileControl.suspendedMobileHosts = { } -- 707
	feedHost = nil -- 708
	remixHost = nil -- 709
end -- 703
local syncWebIDEControl -- 711
syncWebIDEControl = function() -- 711
	local connected = HttpServer.wsConnectionCount > 0 -- 712
	if connected then -- 713
		allEntries.mobileControl.pendingUIMode = nil -- 714
		local _list_0 = allEntries.mobileControl.mobileHosts -- 715
		for _index_0 = 1, #_list_0 do -- 715
			local host = _list_0[_index_0] -- 715
			if not host.parent then -- 716
				goto _continue_0 -- 716
			end -- 716
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 717
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 718
				host:emit("SuspendLocalUI") -- 719
			end -- 717
			host.visible = false -- 720
			::_continue_0:: -- 716
		end -- 715
	elseif allEntries.mobileControl.webControlled then -- 721
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 722
			if host.parent then -- 723
				host.visible = visible -- 724
				host:emit("ResumeLocalUI") -- 725
			end -- 723
		end -- 722
		allEntries.mobileControl.suspendedMobileHosts = { } -- 726
	end -- 713
	allEntries.mobileControl.webControlled = connected -- 727
	return connected -- 728
end -- 711
local getUIMode -- 730
getUIMode = function() -- 730
	return mobileMode and "mobile" or "traditional" -- 730
end -- 730
_module_0["getUIMode"] = getUIMode -- 730
local setUIMode -- 731
setUIMode = function(mode) -- 731
	if not (("mobile" == mode or "traditional" == mode)) then -- 732
		return false -- 732
	end -- 732
	if HttpServer.wsConnectionCount > 0 then -- 733
		return false -- 733
	end -- 733
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 734
		return false -- 734
	end -- 734
	local wantsMobile = mode == "mobile" -- 735
	if wantsMobile == mobileMode then -- 736
		return true -- 736
	end -- 736
	if mobileMode then -- 737
		if not (feedHost and feedHost.visible) then -- 738
			return false -- 738
		end -- 738
		feedHost:emit("SwitchUIMode") -- 740
		return allEntries.mobileControl.pendingUIMode == false -- 741
	end -- 737
	allEntries.mobileControl.pendingUIMode = true -- 742
	return true -- 743
end -- 731
_module_0["setUIMode"] = setUIMode -- 731
local applyUIMode -- 745
applyUIMode = function(enabled) -- 745
	if HttpServer.wsConnectionCount > 0 then -- 747
		return false -- 747
	end -- 747
	if enabled then -- 748
		local ok, err = pcall(startMobileUI) -- 749
		if not ok then -- 750
			if feedHost then -- 751
				feedHost:removeFromParent(true) -- 751
			end -- 751
			feedHost = nil -- 752
			mobileMode = false -- 753
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 754
			return false -- 755
		end -- 750
	else -- 757
		clearMobileUI() -- 757
		updateEntries() -- 758
	end -- 748
	mobileMode = enabled -- 759
	config.mobileFeed = enabled -- 760
	return true -- 761
end -- 745
local setupEventHandlers = nil -- 763
local enterEntryAsync = nil -- 764
local allClear -- 766
allClear = function() -- 766
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 768
		clearMobileUI() -- 768
	end -- 768
	local systemNodes = { } -- 771
	local preserveSystemNode -- 772
	preserveSystemNode = function(node) -- 772
		if systemNodes[node] then -- 773
			return -- 773
		end -- 773
		systemNodes[node] = true -- 774
		do -- 775
			local clip = tolua.cast(node, "ClipNode") -- 775
			if clip then -- 775
				if clip.stencil then -- 776
					preserveSystemNode(clip.stencil) -- 776
				end -- 776
			end -- 775
		end -- 775
		return node:eachChild(function(child) -- 777
			preserveSystemNode(child) -- 778
			return false -- 779
		end) -- 777
	end -- 772
	for _index_0 = 1, #Routine do -- 780
		local routine = Routine[_index_0] -- 780
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 782
			goto _continue_0 -- 783
		else -- 785
			Routine:remove(routine) -- 785
		end -- 781
		::_continue_0:: -- 781
	end -- 780
	for _index_0 = 1, #moduleCache do -- 786
		local module = moduleCache[_index_0] -- 786
		package.loaded[module] = nil -- 787
	end -- 786
	moduleCache = { } -- 788
	Director:cleanup() -- 789
	Entity:clear() -- 790
	Platformer.Data:clear() -- 791
	Platformer.UnitAction:clear() -- 792
	Audio:stopAll(0.2) -- 793
	Struct:clear() -- 794
	View.nearPlaneDistance = 0.1 -- 797
	View.farPlaneDistance = 10000 -- 798
	View.fieldOfView = 45 -- 799
	View.postEffect = nil -- 800
	View.scale = scaleContent and screenScale or 1 -- 801
	Director.clearColor = Color(0xff1a1a1a) -- 802
	teal.clear() -- 803
	yue.clear() -- 804
	preserveSystemNode(Director.systemUI) -- 807
	for _, item in pairs(ubox()) do -- 808
		local node = tolua.cast(item, "Node") -- 809
		if node then -- 809
			if not systemNodes[node] then -- 810
				node:cleanup() -- 810
			end -- 810
		end -- 809
	end -- 808
	collectgarbage() -- 811
	collectgarbage() -- 812
	Wasm:clear() -- 813
	thread(function() -- 814
		sleep() -- 815
		return Cache:removeUnused() -- 816
	end) -- 814
	setupEventHandlers() -- 817
	Content.searchPaths = searchPaths -- 818
	App.idled = true -- 819
end -- 766
_module_0["allClear"] = allClear -- 766
local clearTempFiles -- 821
clearTempFiles = function() -- 821
	local writablePath = Content.writablePath -- 822
	local uploadPath = Path(writablePath, ".upload") -- 823
	if Content:exist(uploadPath) then -- 824
		local _list_0 = Content:getDirs(uploadPath) -- 826
		for _index_0 = 1, #_list_0 do -- 826
			local dir = _list_0[_index_0] -- 826
			if dir ~= "resume" then -- 827
				Content:remove(Path(uploadPath, dir)) -- 827
			end -- 827
		end -- 826
		local _list_1 = Content:getFiles(uploadPath) -- 828
		for _index_0 = 1, #_list_1 do -- 828
			local file = _list_1[_index_0] -- 828
			Content:remove(Path(uploadPath, file)) -- 829
		end -- 828
	end -- 824
	if Content:exist(Path(writablePath, ".download")) then -- 830
		return Content:remove(Path(writablePath, ".download")) -- 830
	end -- 830
end -- 821
local waitForWebStart = true -- 832
thread(function() -- 833
	sleep(2) -- 834
	waitForWebStart = false -- 835
end) -- 833
local reloadDevEntry -- 837
reloadDevEntry = function() -- 837
	return thread(function() -- 837
		waitForWebStart = true -- 838
		doClean() -- 839
		allClear() -- 840
		_G.require = oldRequire -- 841
		Dora.require = oldRequire -- 842
		package.loaded["Script.Dev.Entry"] = nil -- 843
		package.loaded["Script.Dev.WebServer"] = nil -- 844
		return Director.systemScheduler:schedule(function() -- 845
			Routine:clear() -- 846
			oldRequire("Script.Dev.Entry") -- 847
			return true -- 848
		end) -- 845
	end) -- 837
end -- 837
local setWorkspace -- 850
setWorkspace = function(path) -- 850
	clearTempFiles() -- 851
	Content.writablePath = path -- 852
	config.writablePath = Content.writablePath -- 853
	return thread(function() -- 854
		sleep() -- 855
		return reloadDevEntry() -- 856
	end) -- 854
end -- 850
_module_0["setWorkspace"] = setWorkspace -- 850
local chooseWorkspace -- 858
chooseWorkspace = function(callback, allowedConnections) -- 858
	if allowedConnections == nil then -- 858
		allowedConnections = nil -- 858
	end -- 858
	return App:openFileDialog(true, function(path) -- 859
		if path == "" then -- 860
			return callback({ -- 860
				success = false, -- 860
				cancelled = true -- 860
			}) -- 860
		end -- 860
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 861
			return callback({ -- 862
				success = false, -- 862
				code = "WEB_IDE_CONNECTED" -- 862
			}) -- 862
		end -- 861
		local relPath = Path:getRelative(Content.assetPath, path) -- 863
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 864
			setWorkspace(path) -- 865
			return callback({ -- 866
				success = true -- 866
			}) -- 866
		else -- 868
			return callback({ -- 868
				success = false, -- 868
				code = "INVALID_WORKSPACE" -- 868
			}) -- 868
		end -- 864
	end) -- 859
end -- 858
_module_0["chooseWorkspace"] = chooseWorkspace -- 858
local quit = false -- 870
local activeSearchId = 0 -- 872
local handleSearchFiles -- 874
handleSearchFiles = function(payload) -- 874
	if not payload then -- 875
		return -- 875
	end -- 875
	local id = payload.id -- 876
	if id == nil then -- 877
		return -- 877
	end -- 877
	activeSearchId = id -- 878
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 879
	if path == nil then -- 880
		path = "" -- 880
	end -- 880
	if exts == nil then -- 881
		exts = { } -- 881
	end -- 881
	if globs == nil then -- 882
		globs = { } -- 882
	end -- 882
	if extensionLevels == nil then -- 883
		extensionLevels = { } -- 883
	end -- 883
	if pattern == nil then -- 884
		pattern = "" -- 884
	end -- 884
	if pattern == "" then -- 886
		return -- 886
	end -- 886
	local useRegex = payload.useRegex == true -- 887
	local caseSensitive = payload.caseSensitive == true -- 888
	local includeContent = payload.includeContent ~= false -- 889
	local contentWindow = payload.contentWindow or 0 -- 890
	return Director.systemScheduler:schedule(once(function() -- 891
		local stopped = false -- 892
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 893
			if activeSearchId ~= id then -- 894
				stopped = true -- 895
				return true -- 896
			end -- 894
			emit("AppWS", "Send", json.encode({ -- 898
				name = "SearchFilesResult", -- 898
				id = id, -- 898
				result = result -- 898
			})) -- 897
			return false -- 900
		end) -- 893
		return emit("AppWS", "Send", json.encode({ -- 902
			name = "SearchFilesDone", -- 902
			id = id, -- 902
			stopped = stopped -- 902
		})) -- 901
	end)) -- 891
end -- 874
local stop -- 905
stop = function() -- 905
	if isInEntry then -- 906
		return false -- 906
	end -- 906
	allClear() -- 907
	isInEntry = true -- 908
	currentEntry = nil -- 909
	return true -- 910
end -- 905
_module_0["stop"] = stop -- 905
local getCurrentEntryStatus -- 912
getCurrentEntryStatus = function() -- 912
	local entry = currentEntry -- 913
	if not (entry and not isInEntry) then -- 914
		return { -- 914
			success = true, -- 914
			running = false, -- 914
			runId = allEntries.runId -- 914
		} -- 914
	end -- 914
	local status = { -- 916
		success = true, -- 916
		running = true, -- 917
		kind = entry.runKind or "file", -- 918
		runId = allEntries.runId, -- 919
		entryName = entry.entryName, -- 920
		fileName = entry.fileName -- 921
	} -- 915
	if entry.workDir then -- 922
		status.workDir = entry.workDir -- 922
	end -- 922
	if entry.projectRoot then -- 923
		status.projectRoot = entry.projectRoot -- 923
	end -- 923
	if entry.returnToEditor then -- 924
		status.returnToEditor = true -- 924
	end -- 924
	return status -- 925
end -- 912
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 912
local _anon_func_1 = function(_with_0) -- 983
	local _val_0 = App.platform -- 983
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 983
end -- 983
setupEventHandlers = function() -- 927
	local _with_0 = Director.postNode -- 928
	if App.platform == "Windows" then -- 929
		_with_0:gslot("AppURLHandlerState", function(state) -- 930
			allEntries.urlHandlerState = state -- 931
			if state == "missing" then -- 932
				return emit("AppURLHandler", "register") -- 932
			end -- 932
		end) -- 930
		emit("AppURLHandler", "query") -- 933
	end -- 929
	_with_0:onAppEvent(function(eventType) -- 934
		if "Quit" == eventType then -- 935
			quit = true -- 936
			allClear() -- 937
			return clearTempFiles() -- 938
		elseif "Shutdown" == eventType then -- 939
			return stop() -- 940
		end -- 934
	end) -- 934
	_with_0:onAppChange(function(settingName) -- 941
		if "Theme" == settingName then -- 942
			config.themeColor = App.themeColor:toARGB() -- 943
		elseif "Locale" == settingName then -- 944
			config.locale = App.locale -- 945
			updateLocale() -- 946
			return teal.clear(true) -- 947
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 948
			if isDesktop then -- 949
				if "FullScreen" == settingName then -- 951
					config.fullScreen = App.fullScreen -- 951
				elseif "Position" == settingName then -- 952
					local _obj_0 = App.winPosition -- 952
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 952
				elseif "Size" == settingName then -- 953
					local width, height -- 954
					do -- 954
						local _obj_0 = App.winSize -- 954
						width, height = _obj_0.width, _obj_0.height -- 954
					end -- 954
					config.winWidth = width -- 955
					config.winHeight = height -- 956
				end -- 950
			end -- 949
		end -- 941
	end) -- 941
	_with_0:onAppWS(function(event) -- 957
		if event.type == "Close" then -- 958
			if HttpServer.wsConnectionCount == 0 then -- 959
				updateEntries() -- 960
			end -- 959
			return -- 961
		end -- 958
		if not (event.type == "Receive") then -- 962
			return -- 962
		end -- 962
		local data = json.decode(event.msg) -- 963
		if not data then -- 964
			return -- 964
		end -- 964
		local _exp_0 = data.name -- 965
		if "SearchFiles" == _exp_0 then -- 966
			return handleSearchFiles(data) -- 967
		elseif "SearchFilesStop" == _exp_0 then -- 968
			if data.id == nil or data.id == activeSearchId then -- 969
				activeSearchId = 0 -- 970
			end -- 969
		end -- 965
	end) -- 957
	_with_0:slot("UpdateEntries", function() -- 971
		return updateEntries() -- 971
	end) -- 971
	_with_0:gslot("RepositoryImport", function(repository) -- 972
		return Director.systemScheduler:schedule(once(function() -- 973
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 974
				local importIDE = oldRequire("Dev.ImportIDE") -- 975
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 976
			end -- 974
			if mobileMode then -- 979
				clearMobileUI() -- 979
			end -- 979
			allClear() -- 980
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 983
				emit("AppWebView", "/ide/hide", false) -- 983
			end -- 983
			return enterEntryAsync({ -- 985
				entryName = "RepositoryImporter", -- 985
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 986
				runKind = "tool", -- 987
				argument = repository -- 988
			}) -- 984
		end)) -- 973
	end) -- 972
	_with_0:gslot("RepositoryImported", function() -- 990
		return updateEntries() -- 990
	end) -- 990
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 991
		return Director.systemScheduler:schedule(once(function() -- 992
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 993
				return -- 993
			end -- 993
			local project -- 994
			if file then -- 994
				project = Director:findProjectEntry(file, false, true) -- 994
			end -- 994
			if root then -- 995
				project = project or Director:findProjectEntry(root, true, true) -- 995
			end -- 995
			if project and project.needsBuild then -- 996
				project = Director:findProjectEntry(project.root, false) -- 997
				if not (project and project.kind == "dora") then -- 998
					project = nil -- 998
				end -- 998
			end -- 996
			if not project then -- 999
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 999
			end -- 999
			allEntries.importRestoreIDE = false -- 1000
			allClear() -- 1001
			return thread(function() -- 1002
				return enterEntryAsync({ -- 1002
					entryName = Path:getName(project.root), -- 1002
					fileName = project.file, -- 1002
					workDir = project.root, -- 1002
					projectRoot = project.root, -- 1002
					projectKind = project.kind, -- 1002
					runKind = "project" -- 1002
				}) -- 1002
			end) -- 1002
		end)) -- 992
	end) -- 991
	_with_0:gslot("RepositoryImportDone", function() -- 1003
		return Director.systemScheduler:schedule(once(function() -- 1004
			stop() -- 1005
			if allEntries.importRestoreIDE then -- 1006
				allEntries.importRestoreIDE = false -- 1007
				return emit("AppWebView", "/ide/show", true) -- 1008
			end -- 1006
		end)) -- 1004
	end) -- 1003
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1009
		return Director.systemScheduler:schedule(once(function() -- 1010
			stop() -- 1011
			updateEntries() -- 1012
			local project = Director:findProjectEntry(root or file, true, true) -- 1013
			allEntries.importFocusedFile = project and project.file or file -- 1014
			allEntries.importReveal = true -- 1015
		end)) -- 1010
	end) -- 1009
	return _with_0 -- 928
end -- 927
setupEventHandlers() -- 1018
clearTempFiles() -- 1019
local downloadFile -- 1021
downloadFile = function(url, target) -- 1021
	return Director.systemScheduler:schedule(once(function() -- 1021
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1022
			if quit then -- 1023
				return true -- 1023
			end -- 1023
			emit("AppWS", "Send", json.encode({ -- 1025
				name = "Download", -- 1025
				url = url, -- 1025
				status = "downloading", -- 1025
				progress = current / total -- 1026
			})) -- 1024
			return false -- 1022
		end) -- 1022
		return emit("AppWS", "Send", json.encode(success and { -- 1029
			name = "Download", -- 1029
			url = url, -- 1029
			status = "completed", -- 1029
			progress = 1.0 -- 1030
		} or { -- 1032
			name = "Download", -- 1032
			url = url, -- 1032
			status = "failed", -- 1032
			progress = 0.0 -- 1033
		})) -- 1028
	end)) -- 1021
end -- 1021
_module_0["downloadFile"] = downloadFile -- 1021
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1096
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1096
	label.alignment = "Left" -- 1097
	label.textWidth = width - fontSize -- 1098
	label.text = err -- 1099
	return label -- 1096
end -- 1096
enterEntryAsync = function(entry) -- 1036
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1037
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1038
	end -- 1037
	allEntries.runId = allEntries.runId + 1 -- 1039
	local launchRunId = allEntries.runId -- 1040
	isInEntry = false -- 1041
	App.idled = false -- 1042
	emit(Profiler.EventName, "ClearLoader") -- 1043
	currentEntry = entry -- 1044
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1045
	sleep() -- 1046
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1047
		return false, "superseded" -- 1047
	end -- 1047
	local success, failure = xpcall(function() -- 1048
		if workDir == nil then -- 1049
			workDir = entry.projectPath or Path:getPath(file) -- 1049
		end -- 1049
		if entry.needsBuild then -- 1050
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1051
			file, workDir, kind = project.file, project.root, project.kind -- 1052
		end -- 1050
		local _list_0 = GetProjectSearchPaths(workDir) -- 1053
		for _index_0 = 1, #_list_0 do -- 1053
			local directory = _list_0[_index_0] -- 1053
			Content:insertSearchPath(1, directory) -- 1054
		end -- 1053
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1055
			local ok, message = Director:runProjectGame(file) -- 1056
			if not ok then -- 1057
				error(message or "Could not start the project.") -- 1057
			end -- 1057
		else -- 1059
			local result -- 1059
			if kind and Path:getExt(file) == "yue" then -- 1059
				result = dofile(file) -- 1060
			else -- 1062
				result = require(file) -- 1062
			end -- 1059
			if "function" == type(result) then -- 1063
				result(entry.argument) -- 1063
			end -- 1063
		end -- 1055
		return nil -- 1064
	end, function(msg) -- 1064
		return debug.traceback(msg) -- 1066
	end) -- 1048
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1067
		return false, "superseded" -- 1067
	end -- 1067
	if not success then -- 1068
		local err = failure -- 1069
		Log("Error", err) -- 1070
		allClear() -- 1071
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1072
		local viewWidth, viewHeight -- 1073
		do -- 1073
			local _obj_0 = View.size -- 1073
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1073
		end -- 1073
		local width, height = viewWidth - 20, viewHeight - 20 -- 1074
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1075
		Director.ui:addChild((function() -- 1076
			local root = AlignNode() -- 1076
			do -- 1077
				local _obj_0 = App.bufferSize -- 1077
				width, height = _obj_0.width, _obj_0.height -- 1077
			end -- 1077
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1078
			root:onAppChange(function(settingName) -- 1079
				if settingName == "Size" then -- 1079
					do -- 1080
						local _obj_0 = App.bufferSize -- 1080
						width, height = _obj_0.width, _obj_0.height -- 1080
					end -- 1080
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1081
				end -- 1079
			end) -- 1079
			root:addChild((function() -- 1082
				local _with_0 = ScrollArea({ -- 1083
					width = width, -- 1083
					height = height, -- 1084
					paddingX = 0, -- 1085
					paddingY = 50, -- 1086
					viewWidth = height, -- 1087
					viewHeight = height -- 1088
				}) -- 1082
				root:onAlignLayout(function(w, h) -- 1090
					_with_0.position = Vec2(w / 2, h / 2) -- 1091
					w = w - 20 -- 1092
					h = h - 20 -- 1093
					_with_0.view.children.first.textWidth = w - fontSize -- 1094
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1095
				end) -- 1090
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1096
				return _with_0 -- 1082
			end)()) -- 1082
			return root -- 1076
		end)()) -- 1076
	end -- 1068
	return success, failure -- 1100
end -- 1036
_module_0["enterEntryAsync"] = enterEntryAsync -- 1036
local enterDemoEntry -- 1102
enterDemoEntry = function(entry) -- 1102
	return thread(function() -- 1102
		return enterEntryAsync(entry) -- 1102
	end) -- 1102
end -- 1102
local reloadCurrentEntry -- 1104
reloadCurrentEntry = function() -- 1104
	if currentEntry then -- 1105
		allClear() -- 1106
		return enterDemoEntry(currentEntry) -- 1107
	end -- 1105
end -- 1104
Director.clearColor = Color(0xff1a1a1a) -- 1109
local descColor = Color(0xffa1a1a1) -- 1110
local extraOperations -- 1113
do -- 1113
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1114
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1115
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1116
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1117
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1118
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1119
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1120
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1121
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1122
	local ossLicenses = nil -- 1123
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1124
	local workspaceState = { -- 1125
		failedSetFolder = false, -- 1125
		copyPathFeedbackUntil = 0 -- 1125
	} -- 1125
	local statusFlags = { -- 1126
		"NoResize", -- 1126
		"NoMove", -- 1126
		"NoCollapse", -- 1126
		"AlwaysAutoResize", -- 1126
		"NoSavedSettings" -- 1126
	} -- 1126
	extraOperations = function() -- 1133
		local zh = useChinese -- 1134
		if isDesktop then -- 1135
			local alwaysOnTop = config.alwaysOnTop -- 1136
			do -- 1137
				local changed -- 1137
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1137
				if changed then -- 1137
					App.alwaysOnTop = alwaysOnTop -- 1138
					config.alwaysOnTop = alwaysOnTop -- 1139
				end -- 1137
			end -- 1137
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1140
			do -- 1141
				local changed -- 1141
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1141
				if changed then -- 1141
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1142
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1143
				end -- 1141
			end -- 1141
			SameLine() -- 1144
			TextColored(descColor, "(?)") -- 1145
			if IsItemHovered() then -- 1146
				BeginTooltip(function() -- 1147
					return PushTextWrapPos(360, function() -- 1148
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1149
					end) -- 1148
				end) -- 1147
			end -- 1146
		end -- 1135
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1164
		do -- 1168
			local changed -- 1168
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1168
			if changed then -- 1168
				config.showPreview = showPreview -- 1169
				updateEntries() -- 1170
				if not showPreview then -- 1171
					thread(function() -- 1172
						collectgarbage() -- 1173
						return Cache:removeUnused("Texture") -- 1174
					end) -- 1172
				end -- 1171
			end -- 1168
		end -- 1168
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1175
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1176
			if changed then -- 1176
				config.webIDEEnabled = webIDEEnabled -- 1177
				App.webIDEEnabled = webIDEEnabled -- 1178
			end -- 1176
		end -- 1175
		do -- 1179
			local themeColor = App.themeColor -- 1180
			local writablePath = config.writablePath -- 1181
			SeparatorText(zh and "工作目录" or "Workspace") -- 1182
			PushTextWrapPos(400, function() -- 1183
				return TextColored(themeColor, writablePath) -- 1184
			end) -- 1183
			if not isDesktop then -- 1185
				goto skipSetting -- 1185
			end -- 1185
			if Button(zh and "复制路径" or "Copy Path") then -- 1186
				App:setClipboardText(writablePath) -- 1187
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1188
			end -- 1186
			SameLine() -- 1189
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1190
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1191
					workspaceState.missingWorkspace = nil -- 1192
					if App.platform == "Windows" then -- 1193
						App:openURL(writablePath) -- 1194
					else -- 1196
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1196
							return string.format("%%%02X", char:byte()) -- 1196
						end) -- 1196
						App:openURL("file://" .. encodedPath) -- 1197
					end -- 1193
				else -- 1199
					workspaceState.missingWorkspace = writablePath -- 1199
				end -- 1191
			end -- 1190
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1200
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1201
			end -- 1200
			if workspaceState.missingWorkspace ~= writablePath then -- 1202
				workspaceState.missingWorkspace = nil -- 1202
			end -- 1202
			if workspaceState.missingWorkspace then -- 1203
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1204
			end -- 1203
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1205
			if Button(zh and "改变目录" or "Set Folder") then -- 1206
				chooseWorkspace(function(result) -- 1207
					if result.code == "INVALID_WORKSPACE" then -- 1208
						workspaceState.failedSetFolder = true -- 1208
					end -- 1208
				end) -- 1207
			end -- 1206
			if workspaceState.failedSetFolder then -- 1209
				workspaceState.failedSetFolder = false -- 1210
				OpenPopup(popupName) -- 1211
			end -- 1209
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1212
			BeginPopupModal(popupName, statusFlags, function() -- 1213
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1214
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1215
					return CloseCurrentPopup() -- 1216
				end -- 1215
			end) -- 1213
			SameLine() -- 1217
			if Button(zh and "使用默认" or "Use Default") then -- 1218
				setWorkspace(Content.appPath) -- 1219
			end -- 1218
			Separator() -- 1220
			::skipSetting:: -- 1221
		end -- 1179
		renderAgentStorage(zh) -- 1222
		if isOSSLicenseExist then -- 1223
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1224
				if not ossLicenses then -- 1225
					local licenseText = Content:load("LICENSES") -- 1226
					if licenseText then -- 1226
						local GSplit -- 1227
						do -- 1227
							local _obj_0 = require("Utils") -- 1227
							GSplit = _obj_0.GSplit -- 1227
						end -- 1227
						ossLicenses = { } -- 1228
						licenseText = licenseText:gsub("\r\n", "\n") -- 1229
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1230
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1231
							if name then -- 1231
								ossLicenses[#ossLicenses + 1] = { -- 1232
									name, -- 1232
									text -- 1232
								} -- 1232
							end -- 1231
						end -- 1230
					end -- 1226
				end -- 1225
				if ossLicenses then -- 1233
					OpenPopup(ossLicensePopup) -- 1233
				end -- 1233
			end -- 1224
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1234
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1235
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1236
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1237
				return BeginPopupModal(ossLicensePopup, true, { -- 1240
					"NoSavedSettings" -- 1240
				}, function() -- 1241
					for _index_0 = 1, #ossLicenses do -- 1242
						local _des_0 = ossLicenses[_index_0] -- 1242
						local firstLine, text = _des_0[1], _des_0[2] -- 1242
						local name, license = firstLine:match("(.+): (.+)") -- 1244
						if name then -- 1244
							TextColored(themeColor, name) -- 1245
							SameLine() -- 1246
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1247
								return TextWrapped(text) -- 1247
							end) -- 1247
						end -- 1244
					end -- 1242
				end) -- 1237
			end) -- 1237
		end -- 1223
		if not App.debugging then -- 1250
			return -- 1250
		end -- 1250
		return TreeNode(zh and "开发操作" or "Development", function() -- 1251
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1252
				OpenPopup("build") -- 1252
			end -- 1252
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1253
				return BeginPopup("build", function() -- 1253
					if Selectable(zh and "编译" or "Compile") then -- 1254
						doCompile(false) -- 1254
					end -- 1254
					Separator() -- 1255
					if Selectable(zh and "压缩" or "Minify") then -- 1256
						doCompile(true) -- 1256
					end -- 1256
					Separator() -- 1257
					if Selectable(zh and "清理" or "Clean") then -- 1258
						return doClean() -- 1258
					end -- 1258
				end) -- 1253
			end) -- 1253
			if isInEntry then -- 1259
				if waitForWebStart then -- 1260
					BeginDisabled(function() -- 1261
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1261
					end) -- 1261
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1262
					reloadDevEntry() -- 1263
				end -- 1260
			end -- 1259
			do -- 1264
				local changed -- 1264
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1264
				if changed then -- 1264
					View.scale = scaleContent and screenScale or 1 -- 1265
				end -- 1264
			end -- 1264
			do -- 1266
				local changed -- 1266
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1266
				if changed then -- 1266
					config.engineDev = engineDev -- 1267
				end -- 1266
			end -- 1266
			do -- 1268
				local changed -- 1268
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1268
				if changed then -- 1268
					config.webIDETourCompleted = webIDETourCompleted -- 1269
				end -- 1268
			end -- 1268
			if testingThread then -- 1270
				return BeginDisabled(function() -- 1271
					return Button(zh and "开始自动测试" or "Test automatically") -- 1271
				end) -- 1271
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1272
				testingThread = thread(function() -- 1273
					local _ <close> = setmetatable({ }, { -- 1274
						__close = function() -- 1274
							allClear() -- 1275
							testingThread = nil -- 1276
							isInEntry = true -- 1277
							currentEntry = nil -- 1278
							return print("Testing done!") -- 1279
						end -- 1274
					}) -- 1274
					for _, entry in ipairs(allEntries) do -- 1280
						allClear() -- 1281
						print("Start " .. tostring(entry.entryName)) -- 1282
						enterDemoEntry(entry) -- 1283
						sleep(2) -- 1284
						print("Stop " .. tostring(entry.entryName)) -- 1285
					end -- 1280
				end) -- 1273
			end -- 1270
		end) -- 1251
	end -- 1133
end -- 1113
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1287
local iconTex = nil -- 1288
Director.systemScheduler:schedule(once(function() -- 1289
	if Cache:loadAsync(icon) then -- 1289
		iconTex = Texture2D(icon) -- 1289
	end -- 1289
end)) -- 1289
local webStatus = nil -- 1291
local urlClicked = nil -- 1292
local authCode = string.format("%06d", math.random(0, 999999)) -- 1294
local authCodeExpiresAt = os.time() + 30.0 -- 1296
local invalidateAuthCode -- 1297
invalidateAuthCode = function() -- 1297
	authCode = string.format("%06d", math.random(0, 999999)) -- 1298
	authCodeExpiresAt = os.time() + 30.0 -- 1299
end -- 1297
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1297
local getAuthCode -- 1300
getAuthCode = function() -- 1300
	if os.time() >= authCodeExpiresAt then -- 1301
		invalidateAuthCode() -- 1301
	end -- 1301
	return authCode -- 1302
end -- 1300
_module_0["getAuthCode"] = getAuthCode -- 1300
local AuthSession -- 1304
do -- 1304
	local pending = nil -- 1305
	local session = nil -- 1306
	AuthSession = { -- 1308
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1308
			pending = { -- 1310
				sessionId = sessionId, -- 1310
				confirmCode = confirmCode, -- 1311
				expiresAt = expiresAt, -- 1312
				ttl = ttl, -- 1313
				approved = false -- 1314
			} -- 1309
		end, -- 1308
		getPending = function() -- 1316
			return pending -- 1316
		end, -- 1316
		approvePending = function(sessionId) -- 1318
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1319
				pending.approved = true -- 1320
				return true -- 1321
			end -- 1319
			return false -- 1322
		end, -- 1318
		clearPending = function() -- 1324
			pending = nil -- 1324
		end, -- 1324
		setSession = function(sessionId, sessionSecret) -- 1326
			session = { -- 1328
				sessionId = sessionId, -- 1328
				sessionSecret = sessionSecret -- 1329
			} -- 1327
		end, -- 1326
		getSession = function() -- 1331
			return session -- 1331
		end -- 1331
	} -- 1307
end -- 1304
_module_0["AuthSession"] = AuthSession -- 1304
local transparant = Color(0x0) -- 1334
local windowFlags = { -- 1335
	"NoTitleBar", -- 1335
	"NoResize", -- 1335
	"NoMove", -- 1335
	"NoCollapse", -- 1335
	"NoSavedSettings", -- 1335
	"NoFocusOnAppearing", -- 1335
	"NoBringToFrontOnFocus" -- 1335
} -- 1335
local statusFlags = { -- 1344
	"NoTitleBar", -- 1344
	"NoResize", -- 1344
	"NoMove", -- 1344
	"NoCollapse", -- 1344
	"AlwaysAutoResize", -- 1344
	"NoSavedSettings" -- 1344
} -- 1344
local displayWindowFlags = { -- 1352
	"NoDecoration", -- 1352
	"NoSavedSettings", -- 1352
	"NoMove", -- 1352
	"NoScrollWithMouse", -- 1352
	"AlwaysAutoResize", -- 1352
	"NoFocusOnAppearing" -- 1352
} -- 1352
local shutdownEngine -- 1360
shutdownEngine = function() -- 1360
	allClear() -- 1361
	App.devMode = false -- 1362
	return App:shutdown() -- 1363
end -- 1360
allEntries.waitingForIDE = App.webIDEEnabled and (function() -- 1366
	local _val_0 = App.platform -- 1366
	return "Windows" == _val_0 or "macOS" == _val_0 -- 1366
end)() -- 1366
local _anon_func_3 = function(allEntries, currentIndex) -- 1445
	if currentIndex > 1 then -- 1445
		return allEntries[currentIndex - 1] -- 1446
	else -- 1448
		return allEntries[#allEntries] -- 1448
	end -- 1445
end -- 1445
local _anon_func_4 = function(allEntries, currentIndex) -- 1452
	if currentIndex < #allEntries then -- 1452
		return allEntries[currentIndex + 1] -- 1453
	else -- 1455
		return allEntries[1] -- 1455
	end -- 1452
end -- 1452
local _anon_func_5 = function(allEntries) -- 1495
	local _val_0 = allEntries.urlHandlerState -- 1495
	return "other" == _val_0 or "error" == _val_0 -- 1495
end -- 1495
do -- 1367
	local returnPos = Vec2(10, 10) -- 1368
	local returnSize = Vec2(144, 32) -- 1369
	local dragStart = nil -- 1370
	local gamepadInputWindowFlags = { -- 1371
		"NoDecoration", -- 1371
		"NoSavedSettings", -- 1371
		"NoMove", -- 1371
		"NoScrollbar", -- 1371
		"NoScrollWithMouse", -- 1371
		"NoFocusOnAppearing", -- 1371
		"NoBringToFrontOnFocus" -- 1371
	} -- 1371
	local initFooter = true -- 1380
	local gamepadInputFocused = false -- 1381
	footerWindow = threadLoop(function() -- 1382
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1383
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1384
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1385
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1386
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1387
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1388
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1389
		if mobileMode then -- 1390
			return -- 1390
		end -- 1390
		local zh = useChinese -- 1391
		if currentEntry and currentEntry.returnToEditor then -- 1392
			local width, height -- 1393
			do -- 1393
				local _obj_0 = App.visualSize -- 1393
				width, height = _obj_0.width, _obj_0.height -- 1393
			end -- 1393
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1394
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1395
				SetNextWindowBgAlpha(0) -- 1396
				SetNextWindowPos(returnPos, "Always") -- 1397
				SetNextWindowSize(returnSize, "Always") -- 1398
				Begin("##ReturnToEditor", windowFlags, function() -- 1399
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1400
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1401
						dragStart = dragStart or returnPos -- 1402
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1403
					elseif dragStart then -- 1404
						dragStart = nil -- 1405
					elseif clicked then -- 1406
						if App.webIDEEnabled then -- 1407
							return emit("AppWebView", "/ide/show", true) -- 1407
						end -- 1407
					end -- 1401
				end) -- 1399
				return -- 1408
			end) -- 1395
		end -- 1392
		if HttpServer.wsConnectionCount > 0 or (isInEntry and allEntries.waitingForIDE) then -- 1409
			return -- 1410
		end -- 1409
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1411
			if App.platform == "Emscripten" then -- 1412
				stop() -- 1414
			else -- 1416
				shutdownEngine() -- 1416
			end -- 1412
		end -- 1411
		do -- 1417
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1418
			if ctrl and Keyboard:isKeyDown("Q") then -- 1419
				stop() -- 1420
			end -- 1419
			if ctrl and Keyboard:isKeyDown("Z") then -- 1421
				reloadCurrentEntry() -- 1422
			end -- 1421
			if ctrl and Keyboard:isKeyDown(",") then -- 1423
				if showFooter then -- 1424
					showStats = not showStats -- 1424
				else -- 1424
					showStats = true -- 1424
				end -- 1424
				showFooter = true -- 1425
				config.showFooter = showFooter -- 1426
				config.showStats = showStats -- 1427
			end -- 1423
			if ctrl and Keyboard:isKeyDown(".") then -- 1428
				if showFooter then -- 1429
					showConsole = not showConsole -- 1429
				else -- 1429
					showConsole = true -- 1429
				end -- 1429
				showFooter = true -- 1430
				config.showFooter = showFooter -- 1431
				config.showConsole = showConsole -- 1432
			end -- 1428
			if ctrl and Keyboard:isKeyDown("/") then -- 1433
				showFooter = not showFooter -- 1434
				config.showFooter = showFooter -- 1435
			end -- 1433
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1436
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1437
			local currentIndex = nil -- 1438
			for i, entry in ipairs(allEntries) do -- 1439
				if currentEntry == entry then -- 1440
					currentIndex = i -- 1441
				end -- 1440
			end -- 1439
			if left then -- 1442
				allClear() -- 1443
				if currentIndex == nil then -- 1444
					currentIndex = #allEntries + 1 -- 1444
				end -- 1444
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1445
			end -- 1442
			if right then -- 1449
				allClear() -- 1450
				if currentIndex == nil then -- 1451
					currentIndex = 0 -- 1451
				end -- 1451
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1452
			end -- 1449
		end -- 1417
		if not showEntry then -- 1456
			return -- 1456
		end -- 1456
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1458
			reloadDevEntry() -- 1462
		end -- 1458
		if initFooter then -- 1463
			initFooter = false -- 1464
		end -- 1463
		local width, height -- 1466
		do -- 1466
			local _obj_0 = App.visualSize -- 1466
			width, height = _obj_0.width, _obj_0.height -- 1466
		end -- 1466
		if isInEntry then -- 1467
			gamepadInputFocused = false -- 1468
		else -- 1470
			SetNextWindowBgAlpha(0.0) -- 1470
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1471
			SetNextWindowPos(Vec2.zero, "Always") -- 1472
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1473
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1474
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1475
						if not gamepadInputFocused then -- 1476
							SetWindowFocus("DoraGamepadInput") -- 1477
							gamepadInputFocused = true -- 1478
						end -- 1476
					end) -- 1475
				end) -- 1474
			end) -- 1473
		end -- 1467
		if isInEntry or showFooter then -- 1480
			SetNextWindowSize(Vec2(width, 50)) -- 1481
			SetNextWindowPos(Vec2(0, height - 50)) -- 1482
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1483
				return PushStyleVar("WindowRounding", 0, function() -- 1484
					return Begin("Footer", windowFlags, function() -- 1485
						Separator() -- 1486
						if iconTex then -- 1487
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1488
								showStats = not showStats -- 1489
								config.showStats = showStats -- 1490
							end -- 1488
							SameLine() -- 1491
						end -- 1487
						if Button(">_", Vec2(30, 30)) then -- 1492
							showConsole = not showConsole -- 1493
							config.showConsole = showConsole -- 1494
						end -- 1492
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1495
							SameLine() -- 1496
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1497
								emit("AppURLHandler", "register") -- 1498
							end -- 1497
						end -- 1495
						if isInEntry and updateState.available then -- 1499
							SameLine() -- 1500
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1501
								allClear() -- 1502
								enterDemoEntry({ -- 1504
									entryName = "SelfUpdater", -- 1504
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1505
								}) -- 1503
							end -- 1501
						end -- 1499
						if not isInEntry then -- 1506
							SameLine() -- 1507
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1508
							local currentIndex = nil -- 1509
							for i, entry in ipairs(allEntries) do -- 1510
								if currentEntry == entry then -- 1511
									currentIndex = i -- 1512
								end -- 1511
							end -- 1510
							if currentIndex then -- 1513
								if currentIndex > 1 then -- 1514
									SameLine() -- 1515
									if Button("<<", Vec2(30, 30)) then -- 1516
										allClear() -- 1517
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1518
									end -- 1516
								end -- 1514
								if currentIndex < #allEntries then -- 1519
									SameLine() -- 1520
									if Button(">>", Vec2(30, 30)) then -- 1521
										allClear() -- 1522
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1523
									end -- 1521
								end -- 1519
							end -- 1513
							SameLine() -- 1524
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1525
								reloadCurrentEntry() -- 1526
							end -- 1525
							if back then -- 1527
								allClear() -- 1528
								isInEntry = true -- 1529
								currentEntry = nil -- 1530
							end -- 1527
						end -- 1506
					end) -- 1485
				end) -- 1484
			end) -- 1483
		end -- 1480
		if isInEntry then -- 1532
			local showURL = true -- 1533
			local webIDEWidth -- 1534
			do -- 1534
				local base -- 1535
				if updateState.available then -- 1535
					base = 460 -- 1535
				else -- 1535
					base = 360 -- 1535
				end -- 1535
				local extra = 35 -- 1536
				webIDEWidth = base + extra -- 1537
			end -- 1534
			if width < webIDEWidth then -- 1538
				showURL = false -- 1538
			end -- 1538
			SetNextWindowBgAlpha(0.0) -- 1539
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1540
			Begin("Web IDE", displayWindowFlags, function() -- 1541
				local pending = AuthSession.getPending() -- 1542
				if pending and os.time() >= pending.expiresAt then -- 1543
					pending = nil -- 1543
				end -- 1543
				local hovered = false -- 1544
				if not pending and showURL then -- 1545
					do -- 1546
						local url -- 1546
						if webStatus ~= nil then -- 1546
							url = webStatus.url -- 1546
						end -- 1546
						if url then -- 1546
							if isDesktop and not config.fullScreen then -- 1547
								if urlClicked then -- 1548
									BeginDisabled(function() -- 1549
										return Button(url) -- 1549
									end) -- 1549
								elseif Button(url) then -- 1550
									urlClicked = once(function() -- 1551
										return sleep(5) -- 1551
									end) -- 1551
									App:openURL("http://localhost:8866") -- 1552
								end -- 1548
							else -- 1554
								TextColored(descColor, url) -- 1554
							end -- 1547
						else -- 1556
							TextColored(descColor, zh and '不可用' or 'not available') -- 1556
						end -- 1546
					end -- 1546
					hovered = IsItemHovered() -- 1557
				else -- 1559
					TextColored(descColor, "(?)") -- 1559
					hovered = IsItemHovered() -- 1560
				end -- 1545
				SameLine() -- 1561
				local themeColor = App.themeColor -- 1562
				if pending then -- 1563
					if not pending.approved then -- 1564
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1565
						local ttl = pending.ttl or 1 -- 1566
						PushStyleColor("Text", themeColor, function() -- 1567
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1568
							hovered = hovered or IsItemHovered() -- 1569
						end) -- 1567
						SameLine() -- 1570
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1571
							AuthSession.approvePending(pending.sessionId) -- 1572
						end -- 1571
						if hovered then -- 1573
							return BeginTooltip(function() -- 1574
								return PushTextWrapPos(280, function() -- 1575
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1576
								end) -- 1575
							end) -- 1574
						end -- 1573
					end -- 1564
				else -- 1578
					PushStyleColor("Text", themeColor, function() -- 1578
						local code = getAuthCode() -- 1579
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1580
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1581
						hovered = hovered or IsItemHovered() -- 1582
					end) -- 1578
					if hovered then -- 1583
						return BeginTooltip(function() -- 1584
							return PushTextWrapPos(280, function() -- 1585
								local url -- 1586
								if webStatus ~= nil then -- 1586
									url = webStatus.url -- 1586
								end -- 1586
								if url then -- 1586
									local address -- 1587
									if showURL then -- 1587
										address = "Web IDE" -- 1587
									else -- 1587
										address = url -- 1587
									end -- 1587
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1588
								else -- 1590
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1590
								end -- 1586
							end) -- 1585
						end) -- 1584
					end -- 1583
				end -- 1563
			end) -- 1541
		end -- 1532
		if not isInEntry then -- 1591
			SetNextWindowSize(Vec2(50, 50)) -- 1592
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1593
			PushStyleColor("WindowBg", transparant, function() -- 1594
				return Begin("Show", displayWindowFlags, function() -- 1594
					if width >= 370 then -- 1595
						local changed -- 1596
						changed, showFooter = Checkbox("##dev", showFooter) -- 1596
						if changed then -- 1596
							config.showFooter = showFooter -- 1597
						end -- 1596
					end -- 1595
				end) -- 1594
			end) -- 1594
		end -- 1591
		if isInEntry or showFooter then -- 1599
			if showStats then -- 1600
				PushStyleVar("WindowRounding", 0, function() -- 1601
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1602
					SetNextWindowSize(Vec2(0, height - 50)) -- 1603
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1604
					config.showStats = showStats -- 1605
				end) -- 1601
			end -- 1600
			if showConsole then -- 1606
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1607
				return PushStyleVar("WindowRounding", 6, function() -- 1608
					return ShowConsole() -- 1609
				end) -- 1608
			end -- 1606
		end -- 1599
	end) -- 1382
end -- 1367
do -- 1612
	local MaxWidth <const> = 960 -- 1613
	local toolOpen = false -- 1615
	local filterText = nil -- 1616
	allEntries.anyEntryMatched = false -- 1617
	allEntries.match = function(name) -- 1618
		local res = not filterText or name:lower():match(filterText) -- 1619
		if res then -- 1620
			allEntries.anyEntryMatched = true -- 1620
		end -- 1620
		return res -- 1621
	end -- 1618
	allEntries.thinSep = function() -- 1623
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1623
			return ImGui.SeparatorText("") -- 1623
		end) -- 1623
	end -- 1623
	entryWindow = threadLoop(function() -- 1625
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1626
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1627
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1628
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1629
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1630
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1631
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1632
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1633
		local connected = syncWebIDEControl() -- 1634
		if allEntries.waitingForIDE then -- 1635
			allEntries.waitingForIDE = not connected and App.webIDEEnabled and App.runningTime < 20 -- 1636
		end -- 1635
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1638
			if not allEntries.pendingPackagePath then -- 1639
				local path = App:takeReceivedFile() -- 1640
				if path ~= "" then -- 1641
					allEntries.pendingPackagePath = path -- 1641
				end -- 1641
			end -- 1639
			if allEntries.pendingPackagePath then -- 1642
				allEntries.mobileControl.pendingUIMode = true -- 1642
			end -- 1642
		end -- 1638
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1644
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1645
			allEntries.mobileControl.pendingUIMode = nil -- 1646
			applyUIMode(nextMode) -- 1647
		end -- 1644
		if mobileMode and not connected then -- 1648
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1649
				local _list_0 = getMobileFeedEntries() -- 1650
				for _index_0 = 1, #_list_0 do -- 1650
					local entry = _list_0[_index_0] -- 1650
					if entry.fileName == allEntries.importFocusedFile then -- 1651
						feedHost:emit("RestoreFeedEntry", entry) -- 1652
						allEntries.importReveal = false -- 1653
						break -- 1654
					end -- 1651
				end -- 1650
			end -- 1649
			if isInEntry and not feedHost then -- 1655
				applyUIMode(true) -- 1655
			end -- 1655
			return -- 1656
		end -- 1648
		if App.fpsLimited ~= config.fpsLimited then -- 1657
			config.fpsLimited = App.fpsLimited -- 1658
		end -- 1657
		if App.targetFPS ~= config.targetFPS then -- 1659
			config.targetFPS = App.targetFPS -- 1660
		end -- 1659
		if View.vsync ~= config.vsync then -- 1661
			config.vsync = View.vsync -- 1662
		end -- 1661
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1663
			config.fixedFPS = Director.scheduler.fixedFPS -- 1664
		end -- 1663
		if Director.profilerSending ~= config.webProfiler then -- 1665
			config.webProfiler = Director.profilerSending -- 1666
		end -- 1665
		if urlClicked then -- 1667
			local _, result = coroutine.resume(urlClicked) -- 1668
			if result then -- 1669
				coroutine.close(urlClicked) -- 1670
				urlClicked = nil -- 1671
			end -- 1669
		end -- 1667
		if not isInEntry then -- 1672
			return -- 1672
		end -- 1672
		if allEntries.waitingForIDE then -- 1673
			return -- 1673
		end -- 1673
		local zh = useChinese -- 1674
		local themeColor = App.themeColor -- 1675
		if connected then -- 1676
			local width, height -- 1677
			do -- 1677
				local _obj_0 = App.visualSize -- 1677
				width, height = _obj_0.width, _obj_0.height -- 1677
			end -- 1677
			SetNextWindowBgAlpha(0.5) -- 1678
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1679
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1680
				Separator() -- 1681
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1682
				if iconTex then -- 1683
					Image(icon, Vec2(24, 24)) -- 1684
					SameLine() -- 1685
				end -- 1683
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1686
				TextColored(descColor, slogon) -- 1687
				return Separator() -- 1688
			end) -- 1680
			return -- 1689
		end -- 1676
		if not showEntry then -- 1690
			return -- 1690
		end -- 1690
		local fullWidth, height -- 1692
		do -- 1692
			local _obj_0 = App.visualSize -- 1692
			fullWidth, height = _obj_0.width, _obj_0.height -- 1692
		end -- 1692
		local width = math.min(MaxWidth, fullWidth) -- 1693
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1694
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1695
		SetNextWindowPos(Vec2.zero) -- 1696
		SetNextWindowBgAlpha(0) -- 1697
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1698
		do -- 1699
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1700
				return Begin("Dora Dev", windowFlags, function() -- 1701
					Dummy(Vec2(fullWidth - 20, 0)) -- 1702
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1703
					SameLine() -- 1704
					if Button(zh and "Go 模式" or "Go Mode") then -- 1705
						setUIMode("mobile") -- 1706
					end -- 1705
					if fullWidth >= 540 then -- 1707
						SameLine() -- 1708
						Dummy(Vec2(fullWidth - 540, 0)) -- 1709
						SameLine() -- 1710
						SetNextItemWidth(zh and -95 or -140) -- 1711
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1712
							"AutoSelectAll" -- 1712
						}) then -- 1712
							config.filter = filterBuf.text -- 1713
							allEntries.importFocusedFile = nil -- 1714
							allEntries.importReveal = false -- 1715
						end -- 1712
						SameLine() -- 1716
						if Button(zh and '下载' or 'Download') then -- 1717
							ImGui.OpenPopup("project-download") -- 1717
						end -- 1717
						ImGui.BeginPopup("project-download", function() -- 1718
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1719
								emit("RepositoryImport", nil) -- 1720
							end -- 1719
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1721
								allClear() -- 1722
								return enterDemoEntry({ -- 1724
									entryName = "ResourceDownloader", -- 1724
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1725
								}) -- 1723
							end -- 1721
						end) -- 1718
					end -- 1707
					return Separator() -- 1726
				end) -- 1701
			end) -- 1700
		end -- 1699
		allEntries.anyEntryMatched = false -- 1728
		SetNextWindowPos(Vec2(0, 50)) -- 1729
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1730
		local scrollbarSize <const> = 25 -- 1732
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1733
		do -- 1734
			return PushStyleColor("WindowBg", transparant, function() -- 1735
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1736
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1737
						return PushStyleVar("Alpha", 1, function() -- 1738
							return Begin("Content", windowFlags, function() -- 1739
								local DemoViewWidth <const> = 220 -- 1740
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1741
								if filterText then -- 1742
									filterText = filterText:lower() -- 1742
								end -- 1742
								if App.platform == "Emscripten" then -- 1743
									Dora.globals.webProjects.draw(zh, themeColor) -- 1744
									allEntries.anyEntryMatched = true -- 1745
								end -- 1743
								if #gamesInDev > 0 then -- 1746
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1747
									Columns(columns, false) -- 1748
									local realViewWidth = GetColumnWidth() - 50 -- 1749
									for _index_0 = 1, #gamesInDev do -- 1750
										local game = gamesInDev[_index_0] -- 1750
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1751
										local displayName = getEntryTitle(game) -- 1759
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1760
											allEntries.anyEntryMatched = true -- 1761
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1762
											SameLine() -- 1763
											if allEntries.importFocusedFile == fileName then -- 1764
												PushStyleColor("Text", themeColor, function() -- 1765
													return TextWrapped(displayName) -- 1765
												end) -- 1765
											else -- 1767
												TextWrapped(displayName) -- 1767
											end -- 1764
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1768
												ImGui.SetScrollHereY(0.5) -- 1769
												allEntries.importReveal = false -- 1770
											end -- 1768
											if columns > 1 then -- 1771
												if bannerFile and bannerTex then -- 1772
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1773
													local displayWidth <const> = realViewWidth -- 1774
													texHeight = displayWidth * texHeight / texWidth -- 1775
													texWidth = displayWidth -- 1776
													Dummy(Vec2.zero) -- 1777
													SameLine() -- 1778
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1779
												end -- 1772
											else -- 1781
												if bannerFile and bannerTex then -- 1781
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1782
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1783
													local sizing = 0.8 -- 1784
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1785
													texWidth = displayWidth * sizing -- 1786
													if texWidth > 500 then -- 1787
														sizing = 0.6 -- 1788
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1789
														texWidth = displayWidth * sizing -- 1790
													end -- 1787
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1791
													Dummy(Vec2(padding, 0)) -- 1792
													SameLine() -- 1793
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1794
												end -- 1781
											end -- 1771
											if game.needsBuild then -- 1795
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1796
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1797
												enterDemoEntry(game) -- 1798
											end -- 1795
											if #tests == 0 and #examples == 0 then -- 1799
												allEntries.thinSep() -- 1800
											end -- 1799
											NextColumn() -- 1801
										end -- 1760
										local showSep = false -- 1802
										if #examples > 0 then -- 1803
											local showExample = false -- 1804
											for _index_1 = 1, #examples do -- 1805
												local _des_0 = examples[_index_1] -- 1805
												local entryName = _des_0.entryName -- 1805
												if allEntries.match(entryName) then -- 1806
													showExample = true -- 1806
													break -- 1806
												end -- 1806
											end -- 1805
											if showExample then -- 1807
												showSep = true -- 1808
												Columns(1, false) -- 1809
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1810
												SameLine() -- 1811
												local opened -- 1812
												if (filterText ~= nil) then -- 1812
													opened = showExample -- 1812
												else -- 1812
													opened = false -- 1812
												end -- 1812
												if game.exampleOpen == nil then -- 1813
													game.exampleOpen = opened -- 1813
												end -- 1813
												SetNextItemOpen(game.exampleOpen) -- 1814
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1815
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1816
														Columns(maxColumns, false) -- 1817
														for _index_1 = 1, #examples do -- 1818
															local example = examples[_index_1] -- 1818
															local entryName = example.entryName -- 1819
															if not allEntries.match(entryName) then -- 1820
																goto _continue_0 -- 1820
															end -- 1820
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1821
																if Button(entryName, Vec2(-1, 40)) then -- 1822
																	enterDemoEntry(example) -- 1823
																end -- 1822
																return NextColumn() -- 1824
															end) -- 1821
															opened = true -- 1825
															::_continue_0:: -- 1819
														end -- 1818
													end) -- 1816
												end) -- 1815
												game.exampleOpen = opened -- 1826
											end -- 1807
										end -- 1803
										if #tests > 0 then -- 1827
											local showTest = false -- 1828
											for _index_1 = 1, #tests do -- 1829
												local _des_0 = tests[_index_1] -- 1829
												local entryName = _des_0.entryName -- 1829
												if allEntries.match(entryName) then -- 1830
													showTest = true -- 1830
													break -- 1830
												end -- 1830
											end -- 1829
											if showTest then -- 1831
												showSep = true -- 1832
												Columns(1, false) -- 1833
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1834
												SameLine() -- 1835
												local opened -- 1836
												if (filterText ~= nil) then -- 1836
													opened = showTest -- 1836
												else -- 1836
													opened = false -- 1836
												end -- 1836
												if game.testOpen == nil then -- 1837
													game.testOpen = opened -- 1837
												end -- 1837
												SetNextItemOpen(game.testOpen) -- 1838
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1839
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1840
														Columns(maxColumns, false) -- 1841
														for _index_1 = 1, #tests do -- 1842
															local test = tests[_index_1] -- 1842
															local entryName = test.entryName -- 1843
															if not allEntries.match(entryName) then -- 1844
																goto _continue_0 -- 1844
															end -- 1844
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1845
																if Button(entryName, Vec2(-1, 40)) then -- 1846
																	enterDemoEntry(test) -- 1847
																end -- 1846
																return NextColumn() -- 1848
															end) -- 1845
															opened = true -- 1849
															::_continue_0:: -- 1843
														end -- 1842
													end) -- 1840
												end) -- 1839
												game.testOpen = opened -- 1850
											end -- 1831
										end -- 1827
										if showSep then -- 1851
											Columns(1, false) -- 1852
											allEntries.thinSep() -- 1853
											Columns(columns, false) -- 1854
										end -- 1851
									end -- 1750
								end -- 1746
								if #doraTools > 0 then -- 1855
									local showTool = false -- 1856
									for _index_0 = 1, #doraTools do -- 1857
										local tool = doraTools[_index_0] -- 1857
										local displayName = getEntryTitle(tool) -- 1858
										if allEntries.match(displayName) then -- 1859
											showTool = true -- 1859
											break -- 1859
										end -- 1859
									end -- 1857
									if not showTool then -- 1860
										goto endEntry -- 1860
									end -- 1860
									Columns(1, false) -- 1861
									TextColored(themeColor, "Dora SSR:") -- 1862
									SameLine() -- 1863
									Text(zh and "开发支持" or "Development Support") -- 1864
									Separator() -- 1865
									if #doraTools > 0 then -- 1866
										local opened -- 1867
										if (filterText ~= nil) then -- 1867
											opened = showTool -- 1867
										else -- 1867
											opened = false -- 1867
										end -- 1867
										SetNextItemOpen(toolOpen) -- 1868
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1869
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1870
												Columns(maxColumns, false) -- 1871
												for _index_0 = 1, #doraTools do -- 1872
													local tool = doraTools[_index_0] -- 1872
													local displayName = getEntryTitle(tool) -- 1873
													if not allEntries.match(displayName) then -- 1874
														goto _continue_0 -- 1874
													end -- 1874
													if Button(displayName, Vec2(-1, 40)) then -- 1875
														enterDemoEntry(tool) -- 1876
													end -- 1875
													NextColumn() -- 1877
													::_continue_0:: -- 1873
												end -- 1872
												Columns(1, false) -- 1878
												opened = true -- 1879
											end) -- 1870
										end) -- 1869
										toolOpen = opened -- 1880
									end -- 1866
								end -- 1855
								::endEntry:: -- 1881
								if not allEntries.anyEntryMatched then -- 1882
									SetNextWindowBgAlpha(0) -- 1883
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1884
									Begin("Entries Not Found", displayWindowFlags, function() -- 1885
										Separator() -- 1886
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1887
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1888
										return Separator() -- 1889
									end) -- 1885
								end -- 1882
								Columns(1, false) -- 1890
								Dummy(Vec2(100, 80)) -- 1891
								return ScrollWhenDraggingOnVoid() -- 1892
							end) -- 1739
						end) -- 1738
					end) -- 1737
				end) -- 1736
			end) -- 1735
		end -- 1734
	end) -- 1625
end -- 1612
if not (App.platform == "Emscripten") then -- 1897
	local sceneModuleCache = moduleCache -- 1898
	moduleCache = { } -- 1899
	webStatus = oldRequire("Script.Dev.WebServer") -- 1900
	moduleCache = sceneModuleCache -- 1901
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1902
		thread(function() -- 1903
			wait(function() -- 1904
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1904
			end) -- 1904
			if App.webIDEEnabled then -- 1905
				return emit("AppWebView", "/ide/show", true) -- 1905
			end -- 1905
		end) -- 1903
	end -- 1902
end -- 1897
local _anon_func_6 = function(saved) -- 1928
	local _val_0 = saved.kind -- 1928
	return "local" == _val_0 or "discover" == _val_0 -- 1928
end -- 1928
local _anon_func_7 = function(saved) -- 1932
	local _val_0 = saved.activeTab -- 1932
	return "local" == _val_0 or "discover" == _val_0 -- 1932
end -- 1932
local _anon_func_8 = function(webStatus) -- 2130
	if webStatus ~= nil then -- 2130
		return webStatus.url -- 2130
	end -- 2130
	return nil -- 2130
end -- 2130
startMobileUI = function() -- 1907
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1908
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1909
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1910
	local getMobileFeedResources -- 1911
	do -- 1911
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1911
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1911
	end -- 1911
	local loadCachedCatalog -- 1912
	do -- 1912
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1912
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1912
	end -- 1912
	local getResourceInstallPath, getInstalledCatalogResource -- 1913
	do -- 1913
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1913
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1913
	end -- 1913
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1914
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1915
	local feedOptions = nil -- 1916
	local mobileLaunchErrors = { } -- 1917
	local withMobileLaunchErrors -- 1918
	withMobileLaunchErrors = function(items) -- 1918
		for _index_0 = 1, #items do -- 1919
			local item = items[_index_0] -- 1919
			item.launchError = mobileLaunchErrors[item.id] -- 1920
		end -- 1919
		return items -- 1921
	end -- 1918
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1922
	local loadRememberedMobileFeedState -- 1923
	loadRememberedMobileFeedState = function() -- 1923
		local raw = rememberedMobileFeedData -- 1924
		if not (type(raw) == "string" and raw ~= "") then -- 1925
			return -- 1925
		end -- 1925
		local ok, saved = pcall(json.decode, raw) -- 1926
		if not (ok and type(saved) == "table") then -- 1927
			return -- 1927
		end -- 1927
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1928
			local state = { -- 1929
				activeTab = saved.kind -- 1929
			} -- 1929
			state[saved.kind] = saved -- 1930
			return state -- 1931
		end -- 1928
		local state = { -- 1932
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1932
		} -- 1932
		local _list_0 = { -- 1933
			"local", -- 1933
			"discover" -- 1933
		} -- 1933
		for _index_0 = 1, #_list_0 do -- 1933
			local kind = _list_0[_index_0] -- 1933
			local entry = saved[kind] -- 1934
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1935
				state[kind] = entry -- 1935
			end -- 1935
		end -- 1933
		return state -- 1936
	end -- 1923
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1937
		activeTab = "local" -- 1937
	} -- 1937
	local rememberMobileFeedEntry -- 1938
	rememberMobileFeedEntry = function(entry) -- 1938
		rememberedMobileFeedState.activeTab = entry.kind -- 1939
		rememberedMobileFeedState[entry.kind] = { -- 1941
			id = entry.id, -- 1941
			kind = entry.kind, -- 1942
			workDir = entry.workDir, -- 1943
			fileName = entry.fileName -- 1944
		} -- 1940
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1946
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1947
		local data = rememberedMobileFeedData -- 1948
		return thread(function() -- 1949
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1949
				{ -- 1949
					data -- 1949
				} -- 1949
			}) -- 1949
		end) -- 1949
	end -- 1938
	local restartMobileFeed -- 1950
	restartMobileFeed = function(entry) -- 1950
		if feedHost then -- 1951
			feedHost:removeFromParent(true) -- 1951
		end -- 1951
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1952
		local initialEntries = { } -- 1953
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1954
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1955
		feedOptions.initialEntries = initialEntries -- 1956
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1957
	end -- 1950
	local startMobilePlay -- 1958
	startMobilePlay = function(entry, resumeRemix) -- 1958
		if resumeRemix == nil then -- 1958
			resumeRemix = false -- 1958
		end -- 1958
		if HttpServer.wsConnectionCount > 0 then -- 1959
			return -- 1959
		end -- 1959
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1960
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1961
			if resumeRemix and remixHost and remixHost.parent then -- 1962
				remixHost.visible = true -- 1963
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1964
			else -- 1966
				restartMobileFeed(entry) -- 1966
			end -- 1962
			return -- 1967
		end -- 1960
		local originFeed = feedHost -- 1968
		local originRemix = resumeRemix and remixHost or nil -- 1969
		if originRemix then -- 1970
			originRemix.visible = false -- 1971
		else -- 1973
			if remixHost then -- 1973
				remixHost:removeFromParent(true) -- 1973
			end -- 1973
			remixHost = nil -- 1974
		end -- 1970
		mobileLaunchErrors[entry.id] = nil -- 1975
		entry.launchError = nil -- 1976
		local playActive = true -- 1977
		local playHost = nil -- 1978
		local restoreMobileFeed -- 1979
		restoreMobileFeed = function() -- 1979
			if not playActive then -- 1980
				return -- 1980
			end -- 1980
			playActive = false -- 1981
			if playHost and playHost.parent then -- 1983
				playHost:removeFromParent(true) -- 1983
			end -- 1983
			playHost = nil -- 1984
			if not isInEntry then -- 1985
				allClear() -- 1985
			end -- 1985
			isInEntry = true -- 1986
			currentEntry = nil -- 1987
			if originRemix and originRemix.parent and mobileMode then -- 1988
				originRemix.visible = true -- 1989
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1990
			else -- 1992
				return restartMobileFeed(entry) -- 1992
			end -- 1988
		end -- 1979
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1994
			onExit = function() -- 1994
				return restoreMobileFeed() -- 1994
			end, -- 1994
			onRuntimeError = function() -- 1995
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1996
				return restoreMobileFeed() -- 1997
			end -- 1995
		})) -- 1993
		return thread(function() -- 1999
			local launchEntry -- 2003
			if entry.projectKind then -- 2003
				launchEntry = { -- 2004
					fileName = entry.fileName, -- 2004
					workDir = entry.launchDir, -- 2004
					projectKind = entry.projectKind, -- 2004
					needsBuild = entry.needsBuild -- 2004
				} -- 2004
			else -- 2006
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2006
			end -- 2003
			local runId = allEntries.runId + 1 -- 2007
			local success, err = enterEntryAsync(launchEntry) -- 2008
			if not playActive then -- 2009
				return -- 2009
			end -- 2009
			if success and not err then -- 2010
				local transition = oldRequire("Script.Dev.RunTransition") -- 2011
				success, err = transition.waitForFrameAsync({ -- 2012
					getCurrentEntryStatus = getCurrentEntryStatus -- 2012
				}, runId) -- 2012
			end -- 2010
			if not playActive then -- 2013
				return -- 2013
			end -- 2013
			if success and not err then -- 2014
				if originFeed and originFeed.parent then -- 2015
					originFeed.visible = false -- 2015
				end -- 2015
				return -- 2016
			end -- 2014
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2017
			return restoreMobileFeed() -- 2018
		end) -- 1999
	end -- 1958
	feedOptions = { -- 2020
		takeReceivedFile = function() -- 2020
			if allEntries.pendingPackagePath then -- 2021
				local path = allEntries.pendingPackagePath -- 2022
				allEntries.pendingPackagePath = nil -- 2023
				return path -- 2024
			end -- 2021
			return App:takeReceivedFile() -- 2025
		end, -- 2020
		onSwitchMode = function() -- 2026
			if HttpServer.wsConnectionCount == 0 then -- 2026
				allEntries.mobileControl.pendingUIMode = false -- 2026
			end -- 2026
		end, -- 2026
		onShutdown = shutdownEngine, -- 2027
		deleteProject = function(entry) -- 2028
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2029
				return false -- 2029
			end -- 2029
			for _index_0 = 1, #gamesInDev do -- 2031
				local game = gamesInDev[_index_0] -- 2031
				local path = game.projectPath -- 2032
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2033
					goto _continue_0 -- 2033
				end -- 2033
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2034
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2035
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2036
					return false -- 2036
				end -- 2036
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2037
					return false -- 2037
				end -- 2037
				local trash = Path(Content.writablePath, ".trash") -- 2038
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2040
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2041
					return false -- 2041
				end -- 2041
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2042
					return false -- 2042
				end -- 2042
				if Content:exist(target) then -- 2043
					return false -- 2043
				end -- 2043
				if not Content:move(path, target) then -- 2044
					return false -- 2044
				end -- 2044
				updateEntries() -- 2045
				do -- 2046
					return true -- 2046
				end -- 2046
				::_continue_0:: -- 2032
			end -- 2031
			return false -- 2047
		end, -- 2028
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2048
		getLocalEntries = function(importedProjectPath) -- 2049
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2050
			feedOptions.dirtyProjectPath = nil -- 2051
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2052
			local cached = loadCachedCatalog() -- 2053
			if cached.success and cached.snapshot then -- 2054
				for _index_0 = 1, #items do -- 2055
					local entry = items[_index_0] -- 2055
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2056
					if resource then -- 2057
						entry.resource = resource -- 2058
						entry.catalogCommit = cached.snapshot.commit -- 2059
					end -- 2057
				end -- 2055
			end -- 2054
			return items -- 2060
		end, -- 2049
		syncDiscover = function(onProgress, onDone, force) -- 2061
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2061
		end, -- 2061
		getDiscoverEntries = function() -- 2062
			local cached = loadCachedCatalog() -- 2063
			if not (cached.success and cached.snapshot) then -- 2064
				return { } -- 2064
			end -- 2064
			local items = { } -- 2065
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2066
			for _index_0 = 1, #_list_0 do -- 2066
				local resource = _list_0[_index_0] -- 2066
				local installed = lifecycle.isMobileResourceReady(resource) -- 2067
				local installPath = getResourceInstallPath(resource.id) -- 2068
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2069
				items[#items + 1] = { -- 2071
					id = resource.id, -- 2071
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2072
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2073
					kind = "discover", -- 2074
					bannerFile = resource.bannerPath, -- 2075
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2076
					sourceUrl = resource.versions[1].sources[1].url, -- 2077
					workDir = installed and installPath or nil, -- 2078
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2079
					installed = installed, -- 2080
					importOnly = importOnly, -- 2081
					resource = resource, -- 2082
					catalogCommit = cached.snapshot.commit, -- 2083
					launchError = mobileLaunchErrors[resource.id] -- 2084
				} -- 2070
			end -- 2066
			return items -- 2086
		end, -- 2062
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2087
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2088
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2089
			end), repairIncomplete, isCanceled) -- 2088
		end, -- 2087
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2091
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2092
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2093
			end), isCanceled) -- 2092
		end, -- 2091
		createProject = function(name, language) -- 2095
			local result = projectCreate.createMobileProject(name, language) -- 2096
			if not result.success then -- 2097
				return result -- 2097
			end -- 2097
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2098
			for _index_0 = 1, #_list_0 do -- 2098
				local entry = _list_0[_index_0] -- 2098
				if entry.workDir == result.workDir then -- 2099
					return { -- 2100
						success = true, -- 2100
						entry = entry -- 2100
					} -- 2100
				end -- 2099
			end -- 2098
			return { -- 2101
				success = false, -- 2101
				error = "created-project-not-found" -- 2101
			} -- 2101
		end, -- 2095
		onPlay = function(entry) -- 2102
			return startMobilePlay(entry) -- 2102
		end, -- 2102
		onRemix = function(entry, createProject) -- 2103
			if HttpServer.wsConnectionCount > 0 then -- 2104
				return -- 2104
			end -- 2104
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2105
			local originFeed = feedHost -- 2106
			feedHost.visible = false -- 2107
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2109
				entry = entry, -- 2109
				createProject = createProject, -- 2110
				onProjectChanged = function(current) -- 2111
					feedOptions.dirtyProjectPath = current.workDir -- 2111
				end, -- 2111
				onBack = function() -- 2112
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2113
						if entry.workDir then -- 2114
							originFeed:emit("RestoreFeedEntry", entry) -- 2114
						end -- 2114
						originFeed.visible = true -- 2115
					end -- 2113
				end, -- 2112
				onPlay = function(current) -- 2116
					return startMobilePlay(current, true) -- 2116
				end -- 2116
			})) -- 2108
		end -- 2103
	} -- 2019
	if not (App.platform == "Emscripten") then -- 2119
		feedOptions.onOpenWebIDE = function() -- 2120
			if HttpServer.wsConnectionCount > 0 then -- 2121
				return -- 2121
			end -- 2121
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2122
			return trackMobileHost(panel.startMobileWebIDE({ -- 2124
				getState = function() -- 2124
					local code = getAuthCode() -- 2125
					local now = os.time() -- 2126
					local pending = AuthSession.getPending() -- 2127
					if pending and now >= pending.expiresAt then -- 2128
						pending = nil -- 2128
					end -- 2128
					return { -- 2130
						url = _anon_func_8(webStatus), -- 2130
						pin = code, -- 2131
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2132
						pending = pending -- 2133
					} -- 2129
				end, -- 2124
				approve = AuthSession.approvePending -- 2135
			})) -- 2123
		end -- 2120
	end -- 2119
	return restartMobileFeed() -- 2137
end -- 1907
if mobileMode then -- 2139
	applyUIMode(true) -- 2139
end -- 2139
return _module_0 -- 1
