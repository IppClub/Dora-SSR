-- [yue]: C:/Users/10235/.codex/worktrees/web-ide-v2/Dora-SSR/Assets/Script/Dev/Entry.yue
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
	allClear() -- 881
	isInEntry = true -- 882
	currentEntry = nil -- 883
	return true -- 884
end -- 879
_module_0["stop"] = stop -- 879
local getCurrentEntryStatus -- 886
getCurrentEntryStatus = function() -- 886
	local entry = currentEntry -- 887
	if not (entry and not isInEntry) then -- 888
		return { -- 888
			success = true, -- 888
			running = false, -- 888
			runId = allEntries.runId -- 888
		} -- 888
	end -- 888
	local status = { -- 890
		success = true, -- 890
		running = true, -- 891
		kind = entry.runKind or "file", -- 892
		runId = allEntries.runId, -- 893
		entryName = entry.entryName, -- 894
		fileName = entry.fileName -- 895
	} -- 889
	if entry.workDir then -- 896
		status.workDir = entry.workDir -- 896
	end -- 896
	if entry.projectRoot then -- 897
		status.projectRoot = entry.projectRoot -- 897
	end -- 897
	if entry.returnToEditor then -- 898
		status.returnToEditor = true -- 898
	end -- 898
	return status -- 899
end -- 886
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 886
local _anon_func_3 = function(_with_0) -- 923
	local _val_0 = App.platform -- 923
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 923
end -- 923
local _anon_func_4 = function(_with_0) -- 957
	local _val_0 = App.platform -- 957
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 957
end -- 957
setupEventHandlers = function() -- 901
	local _with_0 = Director.postNode -- 902
	if App.platform == "Windows" then -- 903
		_with_0:gslot("AppURLHandlerState", function(state) -- 904
			allEntries.urlHandlerState = state -- 905
			if state == "missing" then -- 906
				return emit("AppURLHandler", "register") -- 906
			end -- 906
		end) -- 904
		emit("AppURLHandler", "query") -- 907
	end -- 903
	_with_0:onAppEvent(function(eventType) -- 908
		if "Quit" == eventType then -- 909
			quit = true -- 910
			allClear() -- 911
			return clearTempFiles() -- 912
		elseif "Shutdown" == eventType then -- 913
			return stop() -- 914
		end -- 908
	end) -- 908
	_with_0:onAppChange(function(settingName) -- 915
		if "Theme" == settingName then -- 916
			config.themeColor = App.themeColor:toARGB() -- 917
		elseif "Locale" == settingName then -- 918
			config.locale = App.locale -- 919
			updateLocale() -- 920
			return teal.clear(true) -- 921
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 922
			if _anon_func_3(_with_0) then -- 923
				if "FullScreen" == settingName then -- 925
					config.fullScreen = App.fullScreen -- 925
				elseif "Position" == settingName then -- 926
					local _obj_0 = App.winPosition -- 926
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 926
				elseif "Size" == settingName then -- 927
					local width, height -- 928
					do -- 928
						local _obj_0 = App.winSize -- 928
						width, height = _obj_0.width, _obj_0.height -- 928
					end -- 928
					config.winWidth = width -- 929
					config.winHeight = height -- 930
				end -- 924
			end -- 923
		end -- 915
	end) -- 915
	_with_0:onAppWS(function(event) -- 931
		if event.type == "Close" then -- 932
			if HttpServer.wsConnectionCount == 0 then -- 933
				updateEntries() -- 934
			end -- 933
			return -- 935
		end -- 932
		if not (event.type == "Receive") then -- 936
			return -- 936
		end -- 936
		local data = json.decode(event.msg) -- 937
		if not data then -- 938
			return -- 938
		end -- 938
		local _exp_0 = data.name -- 939
		if "SearchFiles" == _exp_0 then -- 940
			return handleSearchFiles(data) -- 941
		elseif "SearchFilesStop" == _exp_0 then -- 942
			if data.id == nil or data.id == activeSearchId then -- 943
				activeSearchId = 0 -- 944
			end -- 943
		end -- 939
	end) -- 931
	_with_0:slot("UpdateEntries", function() -- 945
		return updateEntries() -- 945
	end) -- 945
	_with_0:gslot("RepositoryImport", function(repository) -- 946
		return Director.systemScheduler:schedule(once(function() -- 947
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 948
				local importIDE = oldRequire("Dev.ImportIDE") -- 949
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 950
			end -- 948
			if mobileMode then -- 953
				clearMobileUI() -- 953
			end -- 953
			allClear() -- 954
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 957
				emit("AppWebView", "/ide/hide", false) -- 957
			end -- 957
			return enterEntryAsync({ -- 959
				entryName = "RepositoryImporter", -- 959
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 960
				runKind = "tool", -- 961
				argument = repository -- 962
			}) -- 958
		end)) -- 947
	end) -- 946
	_with_0:gslot("RepositoryImported", function() -- 964
		return updateEntries() -- 964
	end) -- 964
	_with_0:gslot("RepositoryImportRun", function(file) -- 965
		return Director.systemScheduler:schedule(once(function() -- 966
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 967
				return -- 967
			end -- 967
			allEntries.importRestoreIDE = false -- 968
			allClear() -- 969
			return enterEntryAsync({ -- 970
				entryName = Path:getName(Path:getPath(file)), -- 970
				fileName = Path:replaceExt(file, ""), -- 970
				workDir = Path:getPath(file), -- 970
				runKind = "project" -- 970
			}) -- 970
		end)) -- 966
	end) -- 965
	_with_0:gslot("RepositoryImportDone", function() -- 971
		return Director.systemScheduler:schedule(once(function() -- 972
			stop() -- 973
			if allEntries.importRestoreIDE then -- 974
				allEntries.importRestoreIDE = false -- 975
				return emit("AppWebView", "/ide/show", true) -- 976
			end -- 974
		end)) -- 972
	end) -- 971
	_with_0:gslot("RepositoryImportReveal", function(file) -- 977
		return Director.systemScheduler:schedule(once(function() -- 978
			stop() -- 979
			updateEntries() -- 980
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 981
			allEntries.importReveal = true -- 982
		end)) -- 978
	end) -- 977
	return _with_0 -- 902
end -- 901
setupEventHandlers() -- 985
clearTempFiles() -- 986
local downloadFile -- 988
downloadFile = function(url, target) -- 988
	return Director.systemScheduler:schedule(once(function() -- 988
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 989
			if quit then -- 990
				return true -- 990
			end -- 990
			emit("AppWS", "Send", json.encode({ -- 992
				name = "Download", -- 992
				url = url, -- 992
				status = "downloading", -- 992
				progress = current / total -- 993
			})) -- 991
			return false -- 989
		end) -- 989
		return emit("AppWS", "Send", json.encode(success and { -- 996
			name = "Download", -- 996
			url = url, -- 996
			status = "completed", -- 996
			progress = 1.0 -- 997
		} or { -- 999
			name = "Download", -- 999
			url = url, -- 999
			status = "failed", -- 999
			progress = 0.0 -- 1000
		})) -- 995
	end)) -- 988
end -- 988
_module_0["downloadFile"] = downloadFile -- 988
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1016
	if workDir == nil then -- 1016
		workDir = entry.projectPath or Path:getPath(file) -- 1016
	end -- 1016
	local _list_0 = GetProjectSearchPaths(workDir) -- 1017
	for _index_0 = 1, #_list_0 do -- 1017
		local directory = _list_0[_index_0] -- 1017
		Content:insertSearchPath(1, directory) -- 1018
	end -- 1017
	local result = require(file) -- 1019
	if "function" == type(result) then -- 1020
		result(entry.argument) -- 1020
	end -- 1020
	return nil -- 1021
end -- 1016
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1053
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1053
	label.alignment = "Left" -- 1054
	label.textWidth = width - fontSize -- 1055
	label.text = err -- 1056
	return label -- 1053
end -- 1053
enterEntryAsync = function(entry) -- 1003
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1004
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1005
	end -- 1004
	allEntries.runId = allEntries.runId + 1 -- 1006
	local launchRunId = allEntries.runId -- 1007
	isInEntry = false -- 1008
	App.idled = false -- 1009
	emit(Profiler.EventName, "ClearLoader") -- 1010
	currentEntry = entry -- 1011
	local file, workDir = entry.fileName, entry.workDir -- 1012
	sleep() -- 1013
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1014
		return false, "superseded" -- 1014
	end -- 1014
	local success, failure = xpcall(_anon_func_5, function(msg) -- 1021
		return debug.traceback(msg) -- 1023
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1015
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1024
		return false, "superseded" -- 1024
	end -- 1024
	if not success then -- 1025
		local err = failure -- 1026
		Log("Error", err) -- 1027
		allClear() -- 1028
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1029
		local viewWidth, viewHeight -- 1030
		do -- 1030
			local _obj_0 = View.size -- 1030
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1030
		end -- 1030
		local width, height = viewWidth - 20, viewHeight - 20 -- 1031
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1032
		Director.ui:addChild((function() -- 1033
			local root = AlignNode() -- 1033
			do -- 1034
				local _obj_0 = App.bufferSize -- 1034
				width, height = _obj_0.width, _obj_0.height -- 1034
			end -- 1034
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1035
			root:onAppChange(function(settingName) -- 1036
				if settingName == "Size" then -- 1036
					do -- 1037
						local _obj_0 = App.bufferSize -- 1037
						width, height = _obj_0.width, _obj_0.height -- 1037
					end -- 1037
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1038
				end -- 1036
			end) -- 1036
			root:addChild((function() -- 1039
				local _with_0 = ScrollArea({ -- 1040
					width = width, -- 1040
					height = height, -- 1041
					paddingX = 0, -- 1042
					paddingY = 50, -- 1043
					viewWidth = height, -- 1044
					viewHeight = height -- 1045
				}) -- 1039
				root:onAlignLayout(function(w, h) -- 1047
					_with_0.position = Vec2(w / 2, h / 2) -- 1048
					w = w - 20 -- 1049
					h = h - 20 -- 1050
					_with_0.view.children.first.textWidth = w - fontSize -- 1051
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1052
				end) -- 1047
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1053
				return _with_0 -- 1039
			end)()) -- 1039
			return root -- 1033
		end)()) -- 1033
	end -- 1025
	return success, failure -- 1057
end -- 1003
_module_0["enterEntryAsync"] = enterEntryAsync -- 1003
local enterDemoEntry -- 1059
enterDemoEntry = function(entry) -- 1059
	return thread(function() -- 1059
		return enterEntryAsync(entry) -- 1059
	end) -- 1059
end -- 1059
local reloadCurrentEntry -- 1061
reloadCurrentEntry = function() -- 1061
	if currentEntry then -- 1062
		allClear() -- 1063
		return enterDemoEntry(currentEntry) -- 1064
	end -- 1062
end -- 1061
Director.clearColor = Color(0xff1a1a1a) -- 1066
local descColor = Color(0xffa1a1a1) -- 1067
local extraOperations -- 1070
do -- 1070
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1071
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1072
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1073
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1074
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1075
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1076
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1077
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1078
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1079
	local ossLicenses = nil -- 1080
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1081
	local workspaceState = { -- 1082
		failedSetFolder = false, -- 1082
		copyPathFeedbackUntil = 0 -- 1082
	} -- 1082
	local statusFlags = { -- 1083
		"NoResize", -- 1083
		"NoMove", -- 1083
		"NoCollapse", -- 1083
		"AlwaysAutoResize", -- 1083
		"NoSavedSettings" -- 1083
	} -- 1083
	extraOperations = function() -- 1090
		local zh = useChinese -- 1091
		if isDesktop then -- 1092
			local alwaysOnTop = config.alwaysOnTop -- 1093
			do -- 1094
				local changed -- 1094
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1094
				if changed then -- 1094
					App.alwaysOnTop = alwaysOnTop -- 1095
					config.alwaysOnTop = alwaysOnTop -- 1096
				end -- 1094
			end -- 1094
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1097
			do -- 1098
				local changed -- 1098
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1098
				if changed then -- 1098
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1099
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1100
				end -- 1098
			end -- 1098
			SameLine() -- 1101
			TextColored(descColor, "(?)") -- 1102
			if IsItemHovered() then -- 1103
				BeginTooltip(function() -- 1104
					return PushTextWrapPos(360, function() -- 1105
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1106
					end) -- 1105
				end) -- 1104
			end -- 1103
		end -- 1092
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1121
		do -- 1125
			local changed -- 1125
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1125
			if changed then -- 1125
				config.showPreview = showPreview -- 1126
				updateEntries() -- 1127
				if not showPreview then -- 1128
					thread(function() -- 1129
						collectgarbage() -- 1130
						return Cache:removeUnused("Texture") -- 1131
					end) -- 1129
				end -- 1128
			end -- 1125
		end -- 1125
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1132
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1133
			if changed then -- 1133
				config.webIDEEnabled = webIDEEnabled -- 1134
				App.webIDEEnabled = webIDEEnabled -- 1135
			end -- 1133
		end -- 1132
		do -- 1136
			local themeColor = App.themeColor -- 1137
			local writablePath = config.writablePath -- 1138
			SeparatorText(zh and "工作目录" or "Workspace") -- 1139
			PushTextWrapPos(400, function() -- 1140
				return TextColored(themeColor, writablePath) -- 1141
			end) -- 1140
			if not isDesktop then -- 1142
				goto skipSetting -- 1142
			end -- 1142
			if Button(zh and "复制路径" or "Copy Path") then -- 1143
				App:setClipboardText(writablePath) -- 1144
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1145
			end -- 1143
			SameLine() -- 1146
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1147
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1148
					workspaceState.missingWorkspace = nil -- 1149
					if App.platform == "Windows" then -- 1150
						App:openURL(writablePath) -- 1151
					else -- 1153
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1153
							return string.format("%%%02X", char:byte()) -- 1153
						end) -- 1153
						App:openURL("file://" .. encodedPath) -- 1154
					end -- 1150
				else -- 1156
					workspaceState.missingWorkspace = writablePath -- 1156
				end -- 1148
			end -- 1147
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1157
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1158
			end -- 1157
			if workspaceState.missingWorkspace ~= writablePath then -- 1159
				workspaceState.missingWorkspace = nil -- 1159
			end -- 1159
			if workspaceState.missingWorkspace then -- 1160
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1161
			end -- 1160
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1162
			if Button(zh and "改变目录" or "Set Folder") then -- 1163
				chooseWorkspace(function(result) -- 1164
					if result.code == "INVALID_WORKSPACE" then -- 1165
						workspaceState.failedSetFolder = true -- 1165
					end -- 1165
				end) -- 1164
			end -- 1163
			if workspaceState.failedSetFolder then -- 1166
				workspaceState.failedSetFolder = false -- 1167
				OpenPopup(popupName) -- 1168
			end -- 1166
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1169
			BeginPopupModal(popupName, statusFlags, function() -- 1170
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1171
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1172
					return CloseCurrentPopup() -- 1173
				end -- 1172
			end) -- 1170
			SameLine() -- 1174
			if Button(zh and "使用默认" or "Use Default") then -- 1175
				setWorkspace(Content.appPath) -- 1176
			end -- 1175
			Separator() -- 1177
			::skipSetting:: -- 1178
		end -- 1136
		renderAgentStorage(zh) -- 1179
		if isOSSLicenseExist then -- 1180
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1181
				if not ossLicenses then -- 1182
					local licenseText = Content:load("LICENSES") -- 1183
					if licenseText then -- 1183
						local GSplit -- 1184
						do -- 1184
							local _obj_0 = require("Utils") -- 1184
							GSplit = _obj_0.GSplit -- 1184
						end -- 1184
						ossLicenses = { } -- 1185
						licenseText = licenseText:gsub("\r\n", "\n") -- 1186
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1187
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1188
							if name then -- 1188
								ossLicenses[#ossLicenses + 1] = { -- 1189
									name, -- 1189
									text -- 1189
								} -- 1189
							end -- 1188
						end -- 1187
					end -- 1183
				end -- 1182
				if ossLicenses then -- 1190
					OpenPopup(ossLicensePopup) -- 1190
				end -- 1190
			end -- 1181
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1191
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1192
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1193
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1194
				return BeginPopupModal(ossLicensePopup, true, { -- 1197
					"NoSavedSettings" -- 1197
				}, function() -- 1198
					for _index_0 = 1, #ossLicenses do -- 1199
						local _des_0 = ossLicenses[_index_0] -- 1199
						local firstLine, text = _des_0[1], _des_0[2] -- 1199
						local name, license = firstLine:match("(.+): (.+)") -- 1201
						if name then -- 1201
							TextColored(themeColor, name) -- 1202
							SameLine() -- 1203
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1204
								return TextWrapped(text) -- 1204
							end) -- 1204
						end -- 1201
					end -- 1199
				end) -- 1194
			end) -- 1194
		end -- 1180
		if not App.debugging then -- 1207
			return -- 1207
		end -- 1207
		return TreeNode(zh and "开发操作" or "Development", function() -- 1208
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1209
				OpenPopup("build") -- 1209
			end -- 1209
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1210
				return BeginPopup("build", function() -- 1210
					if Selectable(zh and "编译" or "Compile") then -- 1211
						doCompile(false) -- 1211
					end -- 1211
					Separator() -- 1212
					if Selectable(zh and "压缩" or "Minify") then -- 1213
						doCompile(true) -- 1213
					end -- 1213
					Separator() -- 1214
					if Selectable(zh and "清理" or "Clean") then -- 1215
						return doClean() -- 1215
					end -- 1215
				end) -- 1210
			end) -- 1210
			if isInEntry then -- 1216
				if waitForWebStart then -- 1217
					BeginDisabled(function() -- 1218
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1218
					end) -- 1218
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1219
					reloadDevEntry() -- 1220
				end -- 1217
			end -- 1216
			do -- 1221
				local changed -- 1221
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1221
				if changed then -- 1221
					View.scale = scaleContent and screenScale or 1 -- 1222
				end -- 1221
			end -- 1221
			do -- 1223
				local changed -- 1223
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1223
				if changed then -- 1223
					config.engineDev = engineDev -- 1224
				end -- 1223
			end -- 1223
			do -- 1225
				local changed -- 1225
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1225
				if changed then -- 1225
					config.webIDETourCompleted = webIDETourCompleted -- 1226
				end -- 1225
			end -- 1225
			if testingThread then -- 1227
				return BeginDisabled(function() -- 1228
					return Button(zh and "开始自动测试" or "Test automatically") -- 1228
				end) -- 1228
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1229
				testingThread = thread(function() -- 1230
					local _ <close> = setmetatable({ }, { -- 1231
						__close = function() -- 1231
							allClear() -- 1232
							testingThread = nil -- 1233
							isInEntry = true -- 1234
							currentEntry = nil -- 1235
							return print("Testing done!") -- 1236
						end -- 1231
					}) -- 1231
					for _, entry in ipairs(allEntries) do -- 1237
						allClear() -- 1238
						print("Start " .. tostring(entry.entryName)) -- 1239
						enterDemoEntry(entry) -- 1240
						sleep(2) -- 1241
						print("Stop " .. tostring(entry.entryName)) -- 1242
					end -- 1237
				end) -- 1230
			end -- 1227
		end) -- 1208
	end -- 1090
end -- 1070
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1244
local iconTex = nil -- 1245
Director.systemScheduler:schedule(once(function() -- 1246
	if Cache:loadAsync(icon) then -- 1246
		iconTex = Texture2D(icon) -- 1246
	end -- 1246
end)) -- 1246
local webStatus = nil -- 1248
local urlClicked = nil -- 1249
local authCode = string.format("%06d", math.random(0, 999999)) -- 1251
local authCodeExpiresAt = os.time() + 30.0 -- 1253
local invalidateAuthCode -- 1254
invalidateAuthCode = function() -- 1254
	authCode = string.format("%06d", math.random(0, 999999)) -- 1255
	authCodeExpiresAt = os.time() + 30.0 -- 1256
end -- 1254
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1254
local getAuthCode -- 1257
getAuthCode = function() -- 1257
	if os.time() >= authCodeExpiresAt then -- 1258
		invalidateAuthCode() -- 1258
	end -- 1258
	return authCode -- 1259
end -- 1257
_module_0["getAuthCode"] = getAuthCode -- 1257
local AuthSession -- 1261
do -- 1261
	local pending = nil -- 1262
	local session = nil -- 1263
	AuthSession = { -- 1265
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1265
			pending = { -- 1267
				sessionId = sessionId, -- 1267
				confirmCode = confirmCode, -- 1268
				expiresAt = expiresAt, -- 1269
				ttl = ttl, -- 1270
				approved = false -- 1271
			} -- 1266
		end, -- 1265
		getPending = function() -- 1273
			return pending -- 1273
		end, -- 1273
		approvePending = function(sessionId) -- 1275
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1276
				pending.approved = true -- 1277
				return true -- 1278
			end -- 1276
			return false -- 1279
		end, -- 1275
		clearPending = function() -- 1281
			pending = nil -- 1281
		end, -- 1281
		setSession = function(sessionId, sessionSecret) -- 1283
			session = { -- 1285
				sessionId = sessionId, -- 1285
				sessionSecret = sessionSecret -- 1286
			} -- 1284
		end, -- 1283
		getSession = function() -- 1288
			return session -- 1288
		end -- 1288
	} -- 1264
end -- 1261
_module_0["AuthSession"] = AuthSession -- 1261
local transparant = Color(0x0) -- 1291
local windowFlags = { -- 1292
	"NoTitleBar", -- 1292
	"NoResize", -- 1292
	"NoMove", -- 1292
	"NoCollapse", -- 1292
	"NoSavedSettings", -- 1292
	"NoFocusOnAppearing", -- 1292
	"NoBringToFrontOnFocus" -- 1292
} -- 1292
local statusFlags = { -- 1301
	"NoTitleBar", -- 1301
	"NoResize", -- 1301
	"NoMove", -- 1301
	"NoCollapse", -- 1301
	"AlwaysAutoResize", -- 1301
	"NoSavedSettings" -- 1301
} -- 1301
local displayWindowFlags = { -- 1309
	"NoDecoration", -- 1309
	"NoSavedSettings", -- 1309
	"NoMove", -- 1309
	"NoScrollWithMouse", -- 1309
	"AlwaysAutoResize", -- 1309
	"NoFocusOnAppearing" -- 1309
} -- 1309
local shutdownEngine -- 1317
shutdownEngine = function() -- 1317
	allClear() -- 1318
	App.devMode = false -- 1319
	return App:shutdown() -- 1320
end -- 1317
allEntries.waitingForIDE = App.webIDEEnabled and (function() -- 1323
	local _val_0 = App.platform -- 1323
	return "Windows" == _val_0 or "macOS" == _val_0 -- 1323
end)() -- 1323
local _anon_func_7 = function(allEntries, currentIndex) -- 1402
	if currentIndex > 1 then -- 1402
		return allEntries[currentIndex - 1] -- 1403
	else -- 1405
		return allEntries[#allEntries] -- 1405
	end -- 1402
end -- 1402
local _anon_func_8 = function(allEntries, currentIndex) -- 1409
	if currentIndex < #allEntries then -- 1409
		return allEntries[currentIndex + 1] -- 1410
	else -- 1412
		return allEntries[1] -- 1412
	end -- 1409
end -- 1409
local _anon_func_9 = function(allEntries) -- 1452
	local _val_0 = allEntries.urlHandlerState -- 1452
	return "other" == _val_0 or "error" == _val_0 -- 1452
end -- 1452
do -- 1324
	local returnPos = Vec2(10, 10) -- 1325
	local returnSize = Vec2(144, 32) -- 1326
	local dragStart = nil -- 1327
	local gamepadInputWindowFlags = { -- 1328
		"NoDecoration", -- 1328
		"NoSavedSettings", -- 1328
		"NoMove", -- 1328
		"NoScrollbar", -- 1328
		"NoScrollWithMouse", -- 1328
		"NoFocusOnAppearing", -- 1328
		"NoBringToFrontOnFocus" -- 1328
	} -- 1328
	local initFooter = true -- 1337
	local gamepadInputFocused = false -- 1338
	footerWindow = threadLoop(function() -- 1339
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1340
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1341
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1342
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1343
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1344
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1345
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1346
		if mobileMode then -- 1347
			return -- 1347
		end -- 1347
		local zh = useChinese -- 1348
		if currentEntry and currentEntry.returnToEditor then -- 1349
			local width, height -- 1350
			do -- 1350
				local _obj_0 = App.visualSize -- 1350
				width, height = _obj_0.width, _obj_0.height -- 1350
			end -- 1350
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1351
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1352
				SetNextWindowBgAlpha(0) -- 1353
				SetNextWindowPos(returnPos, "Always") -- 1354
				SetNextWindowSize(returnSize, "Always") -- 1355
				Begin("##ReturnToEditor", windowFlags, function() -- 1356
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1357
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1358
						dragStart = dragStart or returnPos -- 1359
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1360
					elseif dragStart then -- 1361
						dragStart = nil -- 1362
					elseif clicked then -- 1363
						if App.webIDEEnabled then -- 1364
							return emit("AppWebView", "/ide/show", true) -- 1364
						end -- 1364
					end -- 1358
				end) -- 1356
				return -- 1365
			end) -- 1352
		end -- 1349
		if HttpServer.wsConnectionCount > 0 or (isInEntry and allEntries.waitingForIDE) then -- 1366
			return -- 1367
		end -- 1366
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1368
			if App.platform == "Emscripten" then -- 1369
				stop() -- 1371
			else -- 1373
				shutdownEngine() -- 1373
			end -- 1369
		end -- 1368
		do -- 1374
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1375
			if ctrl and Keyboard:isKeyDown("Q") then -- 1376
				stop() -- 1377
			end -- 1376
			if ctrl and Keyboard:isKeyDown("Z") then -- 1378
				reloadCurrentEntry() -- 1379
			end -- 1378
			if ctrl and Keyboard:isKeyDown(",") then -- 1380
				if showFooter then -- 1381
					showStats = not showStats -- 1381
				else -- 1381
					showStats = true -- 1381
				end -- 1381
				showFooter = true -- 1382
				config.showFooter = showFooter -- 1383
				config.showStats = showStats -- 1384
			end -- 1380
			if ctrl and Keyboard:isKeyDown(".") then -- 1385
				if showFooter then -- 1386
					showConsole = not showConsole -- 1386
				else -- 1386
					showConsole = true -- 1386
				end -- 1386
				showFooter = true -- 1387
				config.showFooter = showFooter -- 1388
				config.showConsole = showConsole -- 1389
			end -- 1385
			if ctrl and Keyboard:isKeyDown("/") then -- 1390
				showFooter = not showFooter -- 1391
				config.showFooter = showFooter -- 1392
			end -- 1390
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1393
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1394
			local currentIndex = nil -- 1395
			for i, entry in ipairs(allEntries) do -- 1396
				if currentEntry == entry then -- 1397
					currentIndex = i -- 1398
				end -- 1397
			end -- 1396
			if left then -- 1399
				allClear() -- 1400
				if currentIndex == nil then -- 1401
					currentIndex = #allEntries + 1 -- 1401
				end -- 1401
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1402
			end -- 1399
			if right then -- 1406
				allClear() -- 1407
				if currentIndex == nil then -- 1408
					currentIndex = 0 -- 1408
				end -- 1408
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1409
			end -- 1406
		end -- 1374
		if not showEntry then -- 1413
			return -- 1413
		end -- 1413
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1415
			reloadDevEntry() -- 1419
		end -- 1415
		if initFooter then -- 1420
			initFooter = false -- 1421
		end -- 1420
		local width, height -- 1423
		do -- 1423
			local _obj_0 = App.visualSize -- 1423
			width, height = _obj_0.width, _obj_0.height -- 1423
		end -- 1423
		if isInEntry then -- 1424
			gamepadInputFocused = false -- 1425
		else -- 1427
			SetNextWindowBgAlpha(0.0) -- 1427
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1428
			SetNextWindowPos(Vec2.zero, "Always") -- 1429
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1430
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1431
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1432
						if not gamepadInputFocused then -- 1433
							SetWindowFocus("DoraGamepadInput") -- 1434
							gamepadInputFocused = true -- 1435
						end -- 1433
					end) -- 1432
				end) -- 1431
			end) -- 1430
		end -- 1424
		if isInEntry or showFooter then -- 1437
			SetNextWindowSize(Vec2(width, 50)) -- 1438
			SetNextWindowPos(Vec2(0, height - 50)) -- 1439
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1440
				return PushStyleVar("WindowRounding", 0, function() -- 1441
					return Begin("Footer", windowFlags, function() -- 1442
						Separator() -- 1443
						if iconTex then -- 1444
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1445
								showStats = not showStats -- 1446
								config.showStats = showStats -- 1447
							end -- 1445
							SameLine() -- 1448
						end -- 1444
						if Button(">_", Vec2(30, 30)) then -- 1449
							showConsole = not showConsole -- 1450
							config.showConsole = showConsole -- 1451
						end -- 1449
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1452
							SameLine() -- 1453
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1454
								emit("AppURLHandler", "register") -- 1455
							end -- 1454
						end -- 1452
						if isInEntry and updateState.available then -- 1456
							SameLine() -- 1457
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1458
								allClear() -- 1459
								enterDemoEntry({ -- 1461
									entryName = "SelfUpdater", -- 1461
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1462
								}) -- 1460
							end -- 1458
						end -- 1456
						if not isInEntry then -- 1463
							SameLine() -- 1464
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1465
							local currentIndex = nil -- 1466
							for i, entry in ipairs(allEntries) do -- 1467
								if currentEntry == entry then -- 1468
									currentIndex = i -- 1469
								end -- 1468
							end -- 1467
							if currentIndex then -- 1470
								if currentIndex > 1 then -- 1471
									SameLine() -- 1472
									if Button("<<", Vec2(30, 30)) then -- 1473
										allClear() -- 1474
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1475
									end -- 1473
								end -- 1471
								if currentIndex < #allEntries then -- 1476
									SameLine() -- 1477
									if Button(">>", Vec2(30, 30)) then -- 1478
										allClear() -- 1479
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1480
									end -- 1478
								end -- 1476
							end -- 1470
							SameLine() -- 1481
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1482
								reloadCurrentEntry() -- 1483
							end -- 1482
							if back then -- 1484
								allClear() -- 1485
								isInEntry = true -- 1486
								currentEntry = nil -- 1487
							end -- 1484
						end -- 1463
					end) -- 1442
				end) -- 1441
			end) -- 1440
		end -- 1437
		if isInEntry then -- 1489
			local showURL = true -- 1490
			local webIDEWidth -- 1491
			do -- 1491
				local base -- 1492
				if updateState.available then -- 1492
					base = 460 -- 1492
				else -- 1492
					base = 360 -- 1492
				end -- 1492
				local extra = 35 -- 1493
				webIDEWidth = base + extra -- 1494
			end -- 1491
			if width < webIDEWidth then -- 1495
				showURL = false -- 1495
			end -- 1495
			SetNextWindowBgAlpha(0.0) -- 1496
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1497
			Begin("Web IDE", displayWindowFlags, function() -- 1498
				local pending = AuthSession.getPending() -- 1499
				if pending and os.time() >= pending.expiresAt then -- 1500
					pending = nil -- 1500
				end -- 1500
				local hovered = false -- 1501
				if not pending and showURL then -- 1502
					do -- 1503
						local url -- 1503
						if webStatus ~= nil then -- 1503
							url = webStatus.url -- 1503
						end -- 1503
						if url then -- 1503
							if isDesktop and not config.fullScreen then -- 1504
								if urlClicked then -- 1505
									BeginDisabled(function() -- 1506
										return Button(url) -- 1506
									end) -- 1506
								elseif Button(url) then -- 1507
									urlClicked = once(function() -- 1508
										return sleep(5) -- 1508
									end) -- 1508
									App:openURL("http://localhost:8866") -- 1509
								end -- 1505
							else -- 1511
								TextColored(descColor, url) -- 1511
							end -- 1504
						else -- 1513
							TextColored(descColor, zh and '不可用' or 'not available') -- 1513
						end -- 1503
					end -- 1503
					hovered = IsItemHovered() -- 1514
				else -- 1516
					TextColored(descColor, "(?)") -- 1516
					hovered = IsItemHovered() -- 1517
				end -- 1502
				SameLine() -- 1518
				local themeColor = App.themeColor -- 1519
				if pending then -- 1520
					if not pending.approved then -- 1521
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1522
						local ttl = pending.ttl or 1 -- 1523
						PushStyleColor("Text", themeColor, function() -- 1524
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1525
							hovered = hovered or IsItemHovered() -- 1526
						end) -- 1524
						SameLine() -- 1527
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1528
							AuthSession.approvePending(pending.sessionId) -- 1529
						end -- 1528
						if hovered then -- 1530
							return BeginTooltip(function() -- 1531
								return PushTextWrapPos(280, function() -- 1532
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1533
								end) -- 1532
							end) -- 1531
						end -- 1530
					end -- 1521
				else -- 1535
					PushStyleColor("Text", themeColor, function() -- 1535
						local code = getAuthCode() -- 1536
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1537
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1538
						hovered = hovered or IsItemHovered() -- 1539
					end) -- 1535
					if hovered then -- 1540
						return BeginTooltip(function() -- 1541
							return PushTextWrapPos(280, function() -- 1542
								local url -- 1543
								if webStatus ~= nil then -- 1543
									url = webStatus.url -- 1543
								end -- 1543
								if url then -- 1543
									local address -- 1544
									if showURL then -- 1544
										address = "Web IDE" -- 1544
									else -- 1544
										address = url -- 1544
									end -- 1544
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1545
								else -- 1547
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1547
								end -- 1543
							end) -- 1542
						end) -- 1541
					end -- 1540
				end -- 1520
			end) -- 1498
		end -- 1489
		if not isInEntry then -- 1548
			SetNextWindowSize(Vec2(50, 50)) -- 1549
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1550
			PushStyleColor("WindowBg", transparant, function() -- 1551
				return Begin("Show", displayWindowFlags, function() -- 1551
					if width >= 370 then -- 1552
						local changed -- 1553
						changed, showFooter = Checkbox("##dev", showFooter) -- 1553
						if changed then -- 1553
							config.showFooter = showFooter -- 1554
						end -- 1553
					end -- 1552
				end) -- 1551
			end) -- 1551
		end -- 1548
		if isInEntry or showFooter then -- 1556
			if showStats then -- 1557
				PushStyleVar("WindowRounding", 0, function() -- 1558
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1559
					SetNextWindowSize(Vec2(0, height - 50)) -- 1560
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1561
					config.showStats = showStats -- 1562
				end) -- 1558
			end -- 1557
			if showConsole then -- 1563
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1564
				return PushStyleVar("WindowRounding", 6, function() -- 1565
					return ShowConsole() -- 1566
				end) -- 1565
			end -- 1563
		end -- 1556
	end) -- 1339
end -- 1324
do -- 1569
	local MaxWidth <const> = 960 -- 1570
	local toolOpen = false -- 1572
	local filterText = nil -- 1573
	allEntries.anyEntryMatched = false -- 1574
	allEntries.match = function(name) -- 1575
		local res = not filterText or name:lower():match(filterText) -- 1576
		if res then -- 1577
			allEntries.anyEntryMatched = true -- 1577
		end -- 1577
		return res -- 1578
	end -- 1575
	allEntries.thinSep = function() -- 1580
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1580
			return ImGui.SeparatorText("") -- 1580
		end) -- 1580
	end -- 1580
	entryWindow = threadLoop(function() -- 1582
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1583
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1584
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1585
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1586
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1587
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1588
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1589
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1590
		local connected = syncWebIDEControl() -- 1591
		if allEntries.waitingForIDE then -- 1592
			allEntries.waitingForIDE = not connected and App.webIDEEnabled and App.runningTime < 20 -- 1593
		end -- 1592
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1595
			if not allEntries.pendingPackagePath then -- 1596
				local path = App:takeReceivedFile() -- 1597
				if path ~= "" then -- 1598
					allEntries.pendingPackagePath = path -- 1598
				end -- 1598
			end -- 1596
			if allEntries.pendingPackagePath then -- 1599
				allEntries.mobileControl.pendingUIMode = true -- 1599
			end -- 1599
		end -- 1595
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1601
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1602
			allEntries.mobileControl.pendingUIMode = nil -- 1603
			applyUIMode(nextMode) -- 1604
		end -- 1601
		if mobileMode and not connected then -- 1605
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1606
				local _list_0 = getMobileFeedEntries() -- 1607
				for _index_0 = 1, #_list_0 do -- 1607
					local entry = _list_0[_index_0] -- 1607
					if entry.fileName == allEntries.importFocusedFile then -- 1608
						feedHost:emit("RestoreFeedEntry", entry) -- 1609
						allEntries.importReveal = false -- 1610
						break -- 1611
					end -- 1608
				end -- 1607
			end -- 1606
			if isInEntry and not feedHost then -- 1612
				applyUIMode(true) -- 1612
			end -- 1612
			return -- 1613
		end -- 1605
		if App.fpsLimited ~= config.fpsLimited then -- 1614
			config.fpsLimited = App.fpsLimited -- 1615
		end -- 1614
		if App.targetFPS ~= config.targetFPS then -- 1616
			config.targetFPS = App.targetFPS -- 1617
		end -- 1616
		if View.vsync ~= config.vsync then -- 1618
			config.vsync = View.vsync -- 1619
		end -- 1618
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1620
			config.fixedFPS = Director.scheduler.fixedFPS -- 1621
		end -- 1620
		if Director.profilerSending ~= config.webProfiler then -- 1622
			config.webProfiler = Director.profilerSending -- 1623
		end -- 1622
		if urlClicked then -- 1624
			local _, result = coroutine.resume(urlClicked) -- 1625
			if result then -- 1626
				coroutine.close(urlClicked) -- 1627
				urlClicked = nil -- 1628
			end -- 1626
		end -- 1624
		if not isInEntry then -- 1629
			return -- 1629
		end -- 1629
		if allEntries.waitingForIDE then -- 1630
			return -- 1630
		end -- 1630
		local zh = useChinese -- 1631
		local themeColor = App.themeColor -- 1632
		if connected then -- 1633
			local width, height -- 1634
			do -- 1634
				local _obj_0 = App.visualSize -- 1634
				width, height = _obj_0.width, _obj_0.height -- 1634
			end -- 1634
			SetNextWindowBgAlpha(0.5) -- 1635
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1636
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1637
				Separator() -- 1638
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1639
				if iconTex then -- 1640
					Image(icon, Vec2(24, 24)) -- 1641
					SameLine() -- 1642
				end -- 1640
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1643
				TextColored(descColor, slogon) -- 1644
				return Separator() -- 1645
			end) -- 1637
			return -- 1646
		end -- 1633
		if not showEntry then -- 1647
			return -- 1647
		end -- 1647
		local fullWidth, height -- 1649
		do -- 1649
			local _obj_0 = App.visualSize -- 1649
			fullWidth, height = _obj_0.width, _obj_0.height -- 1649
		end -- 1649
		local width = math.min(MaxWidth, fullWidth) -- 1650
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1651
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1652
		SetNextWindowPos(Vec2.zero) -- 1653
		SetNextWindowBgAlpha(0) -- 1654
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1655
		do -- 1656
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1657
				return Begin("Dora Dev", windowFlags, function() -- 1658
					Dummy(Vec2(fullWidth - 20, 0)) -- 1659
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1660
					SameLine() -- 1661
					if Button(zh and "Go 模式" or "Go Mode") then -- 1662
						setUIMode("mobile") -- 1663
					end -- 1662
					if fullWidth >= 540 then -- 1664
						SameLine() -- 1665
						Dummy(Vec2(fullWidth - 540, 0)) -- 1666
						SameLine() -- 1667
						SetNextItemWidth(zh and -95 or -140) -- 1668
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1669
							"AutoSelectAll" -- 1669
						}) then -- 1669
							config.filter = filterBuf.text -- 1670
							allEntries.importFocusedFile = nil -- 1671
							allEntries.importReveal = false -- 1672
						end -- 1669
						SameLine() -- 1673
						if Button(zh and '下载' or 'Download') then -- 1674
							ImGui.OpenPopup("project-download") -- 1674
						end -- 1674
						ImGui.BeginPopup("project-download", function() -- 1675
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1676
								emit("RepositoryImport", nil) -- 1677
							end -- 1676
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1678
								allClear() -- 1679
								return enterDemoEntry({ -- 1681
									entryName = "ResourceDownloader", -- 1681
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1682
								}) -- 1680
							end -- 1678
						end) -- 1675
					end -- 1664
					return Separator() -- 1683
				end) -- 1658
			end) -- 1657
		end -- 1656
		allEntries.anyEntryMatched = false -- 1685
		SetNextWindowPos(Vec2(0, 50)) -- 1686
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1687
		local scrollbarSize <const> = 25 -- 1689
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1690
		do -- 1691
			return PushStyleColor("WindowBg", transparant, function() -- 1692
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1693
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1694
						return PushStyleVar("Alpha", 1, function() -- 1695
							return Begin("Content", windowFlags, function() -- 1696
								local DemoViewWidth <const> = 220 -- 1697
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1698
								if filterText then -- 1699
									filterText = filterText:lower() -- 1699
								end -- 1699
								if App.platform == "Emscripten" then -- 1700
									Dora.globals.webProjects.draw(zh, themeColor) -- 1701
									allEntries.anyEntryMatched = true -- 1702
								end -- 1700
								if #gamesInDev > 0 then -- 1703
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1704
									Columns(columns, false) -- 1705
									local realViewWidth = GetColumnWidth() - 50 -- 1706
									for _index_0 = 1, #gamesInDev do -- 1707
										local game = gamesInDev[_index_0] -- 1707
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1708
										local displayName = getEntryTitle(game) -- 1716
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1717
											allEntries.anyEntryMatched = true -- 1718
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1719
											SameLine() -- 1720
											if allEntries.importFocusedFile == fileName then -- 1721
												PushStyleColor("Text", themeColor, function() -- 1722
													return TextWrapped(displayName) -- 1722
												end) -- 1722
											else -- 1724
												TextWrapped(displayName) -- 1724
											end -- 1721
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1725
												ImGui.SetScrollHereY(0.5) -- 1726
												allEntries.importReveal = false -- 1727
											end -- 1725
											if columns > 1 then -- 1728
												if bannerFile and bannerTex then -- 1729
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1730
													local displayWidth <const> = realViewWidth -- 1731
													texHeight = displayWidth * texHeight / texWidth -- 1732
													texWidth = displayWidth -- 1733
													Dummy(Vec2.zero) -- 1734
													SameLine() -- 1735
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1736
												end -- 1729
											else -- 1738
												if bannerFile and bannerTex then -- 1738
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1739
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1740
													local sizing = 0.8 -- 1741
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1742
													texWidth = displayWidth * sizing -- 1743
													if texWidth > 500 then -- 1744
														sizing = 0.6 -- 1745
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1746
														texWidth = displayWidth * sizing -- 1747
													end -- 1744
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1748
													Dummy(Vec2(padding, 0)) -- 1749
													SameLine() -- 1750
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1751
												end -- 1738
											end -- 1728
											if game.needsBuild then -- 1752
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1753
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1754
												enterDemoEntry(game) -- 1755
											end -- 1752
											if #tests == 0 and #examples == 0 then -- 1756
												allEntries.thinSep() -- 1757
											end -- 1756
											NextColumn() -- 1758
										end -- 1717
										local showSep = false -- 1759
										if #examples > 0 then -- 1760
											local showExample = false -- 1761
											for _index_1 = 1, #examples do -- 1762
												local _des_0 = examples[_index_1] -- 1762
												local entryName = _des_0.entryName -- 1762
												if allEntries.match(entryName) then -- 1763
													showExample = true -- 1763
													break -- 1763
												end -- 1763
											end -- 1762
											if showExample then -- 1764
												showSep = true -- 1765
												Columns(1, false) -- 1766
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1767
												SameLine() -- 1768
												local opened -- 1769
												if (filterText ~= nil) then -- 1769
													opened = showExample -- 1769
												else -- 1769
													opened = false -- 1769
												end -- 1769
												if game.exampleOpen == nil then -- 1770
													game.exampleOpen = opened -- 1770
												end -- 1770
												SetNextItemOpen(game.exampleOpen) -- 1771
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1772
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1773
														Columns(maxColumns, false) -- 1774
														for _index_1 = 1, #examples do -- 1775
															local example = examples[_index_1] -- 1775
															local entryName = example.entryName -- 1776
															if not allEntries.match(entryName) then -- 1777
																goto _continue_0 -- 1777
															end -- 1777
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1778
																if Button(entryName, Vec2(-1, 40)) then -- 1779
																	enterDemoEntry(example) -- 1780
																end -- 1779
																return NextColumn() -- 1781
															end) -- 1778
															opened = true -- 1782
															::_continue_0:: -- 1776
														end -- 1775
													end) -- 1773
												end) -- 1772
												game.exampleOpen = opened -- 1783
											end -- 1764
										end -- 1760
										if #tests > 0 then -- 1784
											local showTest = false -- 1785
											for _index_1 = 1, #tests do -- 1786
												local _des_0 = tests[_index_1] -- 1786
												local entryName = _des_0.entryName -- 1786
												if allEntries.match(entryName) then -- 1787
													showTest = true -- 1787
													break -- 1787
												end -- 1787
											end -- 1786
											if showTest then -- 1788
												showSep = true -- 1789
												Columns(1, false) -- 1790
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1791
												SameLine() -- 1792
												local opened -- 1793
												if (filterText ~= nil) then -- 1793
													opened = showTest -- 1793
												else -- 1793
													opened = false -- 1793
												end -- 1793
												if game.testOpen == nil then -- 1794
													game.testOpen = opened -- 1794
												end -- 1794
												SetNextItemOpen(game.testOpen) -- 1795
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1796
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1797
														Columns(maxColumns, false) -- 1798
														for _index_1 = 1, #tests do -- 1799
															local test = tests[_index_1] -- 1799
															local entryName = test.entryName -- 1800
															if not allEntries.match(entryName) then -- 1801
																goto _continue_0 -- 1801
															end -- 1801
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1802
																if Button(entryName, Vec2(-1, 40)) then -- 1803
																	enterDemoEntry(test) -- 1804
																end -- 1803
																return NextColumn() -- 1805
															end) -- 1802
															opened = true -- 1806
															::_continue_0:: -- 1800
														end -- 1799
													end) -- 1797
												end) -- 1796
												game.testOpen = opened -- 1807
											end -- 1788
										end -- 1784
										if showSep then -- 1808
											Columns(1, false) -- 1809
											allEntries.thinSep() -- 1810
											Columns(columns, false) -- 1811
										end -- 1808
									end -- 1707
								end -- 1703
								if #doraTools > 0 then -- 1812
									local showTool = false -- 1813
									for _index_0 = 1, #doraTools do -- 1814
										local tool = doraTools[_index_0] -- 1814
										local displayName = getEntryTitle(tool) -- 1815
										if allEntries.match(displayName) then -- 1816
											showTool = true -- 1816
											break -- 1816
										end -- 1816
									end -- 1814
									if not showTool then -- 1817
										goto endEntry -- 1817
									end -- 1817
									Columns(1, false) -- 1818
									TextColored(themeColor, "Dora SSR:") -- 1819
									SameLine() -- 1820
									Text(zh and "开发支持" or "Development Support") -- 1821
									Separator() -- 1822
									if #doraTools > 0 then -- 1823
										local opened -- 1824
										if (filterText ~= nil) then -- 1824
											opened = showTool -- 1824
										else -- 1824
											opened = false -- 1824
										end -- 1824
										SetNextItemOpen(toolOpen) -- 1825
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1826
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1827
												Columns(maxColumns, false) -- 1828
												for _index_0 = 1, #doraTools do -- 1829
													local tool = doraTools[_index_0] -- 1829
													local displayName = getEntryTitle(tool) -- 1830
													if not allEntries.match(displayName) then -- 1831
														goto _continue_0 -- 1831
													end -- 1831
													if Button(displayName, Vec2(-1, 40)) then -- 1832
														enterDemoEntry(tool) -- 1833
													end -- 1832
													NextColumn() -- 1834
													::_continue_0:: -- 1830
												end -- 1829
												Columns(1, false) -- 1835
												opened = true -- 1836
											end) -- 1827
										end) -- 1826
										toolOpen = opened -- 1837
									end -- 1823
								end -- 1812
								::endEntry:: -- 1838
								if not allEntries.anyEntryMatched then -- 1839
									SetNextWindowBgAlpha(0) -- 1840
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1841
									Begin("Entries Not Found", displayWindowFlags, function() -- 1842
										Separator() -- 1843
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1844
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1845
										return Separator() -- 1846
									end) -- 1842
								end -- 1839
								Columns(1, false) -- 1847
								Dummy(Vec2(100, 80)) -- 1848
								return ScrollWhenDraggingOnVoid() -- 1849
							end) -- 1696
						end) -- 1695
					end) -- 1694
				end) -- 1693
			end) -- 1692
		end -- 1691
	end) -- 1582
end -- 1569
if not (App.platform == "Emscripten") then -- 1854
	local sceneModuleCache = moduleCache -- 1855
	moduleCache = { } -- 1856
	webStatus = oldRequire("Script.Dev.WebServer") -- 1857
	moduleCache = sceneModuleCache -- 1858
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1859
		thread(function() -- 1860
			wait(function() -- 1861
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1861
			end) -- 1861
			if App.webIDEEnabled then -- 1862
				return emit("AppWebView", "/ide/show", true) -- 1862
			end -- 1862
		end) -- 1860
	end -- 1859
end -- 1854
local _anon_func_10 = function(saved) -- 1885
	local _val_0 = saved.kind -- 1885
	return "local" == _val_0 or "discover" == _val_0 -- 1885
end -- 1885
local _anon_func_11 = function(saved) -- 1889
	local _val_0 = saved.activeTab -- 1889
	return "local" == _val_0 or "discover" == _val_0 -- 1889
end -- 1889
local _anon_func_12 = function(webStatus) -- 2084
	if webStatus ~= nil then -- 2084
		return webStatus.url -- 2084
	end -- 2084
	return nil -- 2084
end -- 2084
startMobileUI = function() -- 1864
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1865
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1866
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1867
	local getMobileFeedResources -- 1868
	do -- 1868
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1868
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1868
	end -- 1868
	local loadCachedCatalog -- 1869
	do -- 1869
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1869
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1869
	end -- 1869
	local getResourceInstallPath, getInstalledCatalogResource -- 1870
	do -- 1870
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1870
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1870
	end -- 1870
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1871
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1872
	local feedOptions = nil -- 1873
	local mobileLaunchErrors = { } -- 1874
	local withMobileLaunchErrors -- 1875
	withMobileLaunchErrors = function(items) -- 1875
		for _index_0 = 1, #items do -- 1876
			local item = items[_index_0] -- 1876
			item.launchError = mobileLaunchErrors[item.id] -- 1877
		end -- 1876
		return items -- 1878
	end -- 1875
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1879
	local loadRememberedMobileFeedState -- 1880
	loadRememberedMobileFeedState = function() -- 1880
		local raw = rememberedMobileFeedData -- 1881
		if not (type(raw) == "string" and raw ~= "") then -- 1882
			return -- 1882
		end -- 1882
		local ok, saved = pcall(json.decode, raw) -- 1883
		if not (ok and type(saved) == "table") then -- 1884
			return -- 1884
		end -- 1884
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1885
			local state = { -- 1886
				activeTab = saved.kind -- 1886
			} -- 1886
			state[saved.kind] = saved -- 1887
			return state -- 1888
		end -- 1885
		local state = { -- 1889
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1889
		} -- 1889
		local _list_0 = { -- 1890
			"local", -- 1890
			"discover" -- 1890
		} -- 1890
		for _index_0 = 1, #_list_0 do -- 1890
			local kind = _list_0[_index_0] -- 1890
			local entry = saved[kind] -- 1891
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1892
				state[kind] = entry -- 1892
			end -- 1892
		end -- 1890
		return state -- 1893
	end -- 1880
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1894
		activeTab = "local" -- 1894
	} -- 1894
	local rememberMobileFeedEntry -- 1895
	rememberMobileFeedEntry = function(entry) -- 1895
		rememberedMobileFeedState.activeTab = entry.kind -- 1896
		rememberedMobileFeedState[entry.kind] = { -- 1898
			id = entry.id, -- 1898
			kind = entry.kind, -- 1899
			workDir = entry.workDir, -- 1900
			fileName = entry.fileName -- 1901
		} -- 1897
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1903
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1904
		local data = rememberedMobileFeedData -- 1905
		return thread(function() -- 1906
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1906
				{ -- 1906
					data -- 1906
				} -- 1906
			}) -- 1906
		end) -- 1906
	end -- 1895
	local restartMobileFeed -- 1907
	restartMobileFeed = function(entry) -- 1907
		if feedHost then -- 1908
			feedHost:removeFromParent(true) -- 1908
		end -- 1908
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1909
		local initialEntries = { } -- 1910
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1911
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1912
		feedOptions.initialEntries = initialEntries -- 1913
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1914
	end -- 1907
	local startMobilePlay -- 1915
	startMobilePlay = function(entry, resumeRemix) -- 1915
		if resumeRemix == nil then -- 1915
			resumeRemix = false -- 1915
		end -- 1915
		if HttpServer.wsConnectionCount > 0 then -- 1916
			return -- 1916
		end -- 1916
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1917
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1918
			if resumeRemix and remixHost and remixHost.parent then -- 1919
				remixHost.visible = true -- 1920
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1921
			else -- 1923
				restartMobileFeed(entry) -- 1923
			end -- 1919
			return -- 1924
		end -- 1917
		local originFeed = feedHost -- 1925
		local originRemix = resumeRemix and remixHost or nil -- 1926
		if originRemix then -- 1927
			originRemix.visible = false -- 1928
		else -- 1930
			if remixHost then -- 1930
				remixHost:removeFromParent(true) -- 1930
			end -- 1930
			remixHost = nil -- 1931
		end -- 1927
		mobileLaunchErrors[entry.id] = nil -- 1932
		entry.launchError = nil -- 1933
		local playActive = true -- 1934
		local playHost = nil -- 1935
		local restoreMobileFeed -- 1936
		restoreMobileFeed = function() -- 1936
			if not playActive then -- 1937
				return -- 1937
			end -- 1937
			playActive = false -- 1938
			if playHost and playHost.parent then -- 1940
				playHost:removeFromParent(true) -- 1940
			end -- 1940
			playHost = nil -- 1941
			if not isInEntry then -- 1942
				allClear() -- 1942
			end -- 1942
			isInEntry = true -- 1943
			currentEntry = nil -- 1944
			if originRemix and originRemix.parent and mobileMode then -- 1945
				originRemix.visible = true -- 1946
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1947
			else -- 1949
				return restartMobileFeed(entry) -- 1949
			end -- 1945
		end -- 1936
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1951
			onExit = function() -- 1951
				return restoreMobileFeed() -- 1951
			end, -- 1951
			onRuntimeError = function() -- 1952
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1953
				return restoreMobileFeed() -- 1954
			end -- 1952
		})) -- 1950
		return thread(function() -- 1956
			local launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1960
			local runId = allEntries.runId + 1 -- 1961
			local success, err = enterEntryAsync(launchEntry) -- 1962
			if not playActive then -- 1963
				return -- 1963
			end -- 1963
			if success and not err then -- 1964
				local transition = oldRequire("Script.Dev.RunTransition") -- 1965
				success, err = transition.waitForFrameAsync({ -- 1966
					getCurrentEntryStatus = getCurrentEntryStatus -- 1966
				}, runId) -- 1966
			end -- 1964
			if not playActive then -- 1967
				return -- 1967
			end -- 1967
			if success and not err then -- 1968
				if originFeed and originFeed.parent then -- 1969
					originFeed.visible = false -- 1969
				end -- 1969
				return -- 1970
			end -- 1968
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1971
			return restoreMobileFeed() -- 1972
		end) -- 1956
	end -- 1915
	feedOptions = { -- 1974
		takeReceivedFile = function() -- 1974
			if allEntries.pendingPackagePath then -- 1975
				local path = allEntries.pendingPackagePath -- 1976
				allEntries.pendingPackagePath = nil -- 1977
				return path -- 1978
			end -- 1975
			return App:takeReceivedFile() -- 1979
		end, -- 1974
		onSwitchMode = function() -- 1980
			if HttpServer.wsConnectionCount == 0 then -- 1980
				allEntries.mobileControl.pendingUIMode = false -- 1980
			end -- 1980
		end, -- 1980
		onShutdown = shutdownEngine, -- 1981
		deleteProject = function(entry) -- 1982
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1983
				return false -- 1983
			end -- 1983
			for _index_0 = 1, #gamesInDev do -- 1985
				local game = gamesInDev[_index_0] -- 1985
				local path = game.projectPath -- 1986
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1987
					goto _continue_0 -- 1987
				end -- 1987
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1988
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1989
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1990
					return false -- 1990
				end -- 1990
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1991
					return false -- 1991
				end -- 1991
				local trash = Path(Content.writablePath, ".trash") -- 1992
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1994
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 1995
					return false -- 1995
				end -- 1995
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1996
					return false -- 1996
				end -- 1996
				if Content:exist(target) then -- 1997
					return false -- 1997
				end -- 1997
				if not Content:move(path, target) then -- 1998
					return false -- 1998
				end -- 1998
				updateEntries() -- 1999
				do -- 2000
					return true -- 2000
				end -- 2000
				::_continue_0:: -- 1986
			end -- 1985
			return false -- 2001
		end, -- 1982
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2002
		getLocalEntries = function(importedProjectPath) -- 2003
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2004
			feedOptions.dirtyProjectPath = nil -- 2005
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2006
			local cached = loadCachedCatalog() -- 2007
			if cached.success and cached.snapshot then -- 2008
				for _index_0 = 1, #items do -- 2009
					local entry = items[_index_0] -- 2009
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2010
					if resource then -- 2011
						entry.resource = resource -- 2012
						entry.catalogCommit = cached.snapshot.commit -- 2013
					end -- 2011
				end -- 2009
			end -- 2008
			return items -- 2014
		end, -- 2003
		syncDiscover = function(onProgress, onDone, force) -- 2015
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2015
		end, -- 2015
		getDiscoverEntries = function() -- 2016
			local cached = loadCachedCatalog() -- 2017
			if not (cached.success and cached.snapshot) then -- 2018
				return { } -- 2018
			end -- 2018
			local items = { } -- 2019
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2020
			for _index_0 = 1, #_list_0 do -- 2020
				local resource = _list_0[_index_0] -- 2020
				local installed = lifecycle.isMobileResourceReady(resource) -- 2021
				local installPath = getResourceInstallPath(resource.id) -- 2022
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2023
				items[#items + 1] = { -- 2025
					id = resource.id, -- 2025
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2026
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2027
					kind = "discover", -- 2028
					bannerFile = resource.bannerPath, -- 2029
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2030
					sourceUrl = resource.versions[1].sources[1].url, -- 2031
					workDir = installed and installPath or nil, -- 2032
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2033
					installed = installed, -- 2034
					importOnly = importOnly, -- 2035
					resource = resource, -- 2036
					catalogCommit = cached.snapshot.commit, -- 2037
					launchError = mobileLaunchErrors[resource.id] -- 2038
				} -- 2024
			end -- 2020
			return items -- 2040
		end, -- 2016
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2041
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2042
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2043
			end), repairIncomplete, isCanceled) -- 2042
		end, -- 2041
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2045
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2046
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2047
			end), isCanceled) -- 2046
		end, -- 2045
		createProject = function(name, language) -- 2049
			local result = projectCreate.createMobileProject(name, language) -- 2050
			if not result.success then -- 2051
				return result -- 2051
			end -- 2051
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2052
			for _index_0 = 1, #_list_0 do -- 2052
				local entry = _list_0[_index_0] -- 2052
				if entry.workDir == result.workDir then -- 2053
					return { -- 2054
						success = true, -- 2054
						entry = entry -- 2054
					} -- 2054
				end -- 2053
			end -- 2052
			return { -- 2055
				success = false, -- 2055
				error = "created-project-not-found" -- 2055
			} -- 2055
		end, -- 2049
		onPlay = function(entry) -- 2056
			return startMobilePlay(entry) -- 2056
		end, -- 2056
		onRemix = function(entry, createProject) -- 2057
			if HttpServer.wsConnectionCount > 0 then -- 2058
				return -- 2058
			end -- 2058
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2059
			local originFeed = feedHost -- 2060
			feedHost.visible = false -- 2061
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2063
				entry = entry, -- 2063
				createProject = createProject, -- 2064
				onProjectChanged = function(current) -- 2065
					feedOptions.dirtyProjectPath = current.workDir -- 2065
				end, -- 2065
				onBack = function() -- 2066
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2067
						if entry.workDir then -- 2068
							originFeed:emit("RestoreFeedEntry", entry) -- 2068
						end -- 2068
						originFeed.visible = true -- 2069
					end -- 2067
				end, -- 2066
				onPlay = function(current) -- 2070
					return startMobilePlay(current, true) -- 2070
				end -- 2070
			})) -- 2062
		end -- 2057
	} -- 1973
	if not (App.platform == "Emscripten") then -- 2073
		feedOptions.onOpenWebIDE = function() -- 2074
			if HttpServer.wsConnectionCount > 0 then -- 2075
				return -- 2075
			end -- 2075
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2076
			return trackMobileHost(panel.startMobileWebIDE({ -- 2078
				getState = function() -- 2078
					local code = getAuthCode() -- 2079
					local now = os.time() -- 2080
					local pending = AuthSession.getPending() -- 2081
					if pending and now >= pending.expiresAt then -- 2082
						pending = nil -- 2082
					end -- 2082
					return { -- 2084
						url = _anon_func_12(webStatus), -- 2084
						pin = code, -- 2085
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2086
						pending = pending -- 2087
					} -- 2083
				end, -- 2078
				approve = AuthSession.approvePending -- 2089
			})) -- 2077
		end -- 2074
	end -- 2073
	return restartMobileFeed() -- 2091
end -- 1864
if mobileMode then -- 2093
	applyUIMode(true) -- 2093
end -- 2093
return _module_0 -- 1
