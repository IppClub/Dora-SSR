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
	return status -- 924
end -- 912
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 912
local _anon_func_1 = function(_with_0) -- 982
	local _val_0 = App.platform -- 982
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 982
end -- 982
setupEventHandlers = function() -- 926
	local _with_0 = Director.postNode -- 927
	if App.platform == "Windows" then -- 928
		_with_0:gslot("AppURLHandlerState", function(state) -- 929
			allEntries.urlHandlerState = state -- 930
			if state == "missing" then -- 931
				return emit("AppURLHandler", "register") -- 931
			end -- 931
		end) -- 929
		emit("AppURLHandler", "query") -- 932
	end -- 928
	_with_0:onAppEvent(function(eventType) -- 933
		if "Quit" == eventType then -- 934
			quit = true -- 935
			allClear() -- 936
			return clearTempFiles() -- 937
		elseif "Shutdown" == eventType then -- 938
			return stop() -- 939
		end -- 933
	end) -- 933
	_with_0:onAppChange(function(settingName) -- 940
		if "Theme" == settingName then -- 941
			config.themeColor = App.themeColor:toARGB() -- 942
		elseif "Locale" == settingName then -- 943
			config.locale = App.locale -- 944
			updateLocale() -- 945
			return teal.clear(true) -- 946
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 947
			if isDesktop then -- 948
				if "FullScreen" == settingName then -- 950
					config.fullScreen = App.fullScreen -- 950
				elseif "Position" == settingName then -- 951
					local _obj_0 = App.winPosition -- 951
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 951
				elseif "Size" == settingName then -- 952
					local width, height -- 953
					do -- 953
						local _obj_0 = App.winSize -- 953
						width, height = _obj_0.width, _obj_0.height -- 953
					end -- 953
					config.winWidth = width -- 954
					config.winHeight = height -- 955
				end -- 949
			end -- 948
		end -- 940
	end) -- 940
	_with_0:onAppWS(function(event) -- 956
		if event.type == "Close" then -- 957
			if HttpServer.wsConnectionCount == 0 then -- 958
				updateEntries() -- 959
			end -- 958
			return -- 960
		end -- 957
		if not (event.type == "Receive") then -- 961
			return -- 961
		end -- 961
		local data = json.decode(event.msg) -- 962
		if not data then -- 963
			return -- 963
		end -- 963
		local _exp_0 = data.name -- 964
		if "SearchFiles" == _exp_0 then -- 965
			return handleSearchFiles(data) -- 966
		elseif "SearchFilesStop" == _exp_0 then -- 967
			if data.id == nil or data.id == activeSearchId then -- 968
				activeSearchId = 0 -- 969
			end -- 968
		end -- 964
	end) -- 956
	_with_0:slot("UpdateEntries", function() -- 970
		return updateEntries() -- 970
	end) -- 970
	_with_0:gslot("RepositoryImportReveal", function(file) -- 976
		return Director.systemScheduler:schedule(once(function() -- 977
			stop() -- 978
			updateEntries() -- 979
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 980
			allEntries.importReveal = true -- 981
		end)) -- 977
	end) -- 976
	return _with_0 -- 901
end -- 900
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
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1015
	if workDir == nil then -- 1015
		workDir = entry.projectPath or Path:getPath(file) -- 1015
	end -- 1015
	local _list_0 = GetProjectSearchPaths(workDir) -- 1016
	for _index_0 = 1, #_list_0 do -- 1016
		local directory = _list_0[_index_0] -- 1016
		Content:insertSearchPath(1, directory) -- 1017
	end -- 1016
	local result = require(file) -- 1018
	if "function" == type(result) then -- 1019
		result(entry.argument) -- 1019
	end -- 1019
	return nil -- 1020
end -- 1015
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1052
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1052
	label.alignment = "Left" -- 1053
	label.textWidth = width - fontSize -- 1054
	label.text = err -- 1055
	return label -- 1052
end -- 1052
enterEntryAsync = function(entry) -- 1002
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1003
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1004
	end -- 1003
	allEntries.runId = allEntries.runId + 1 -- 1005
	local launchRunId = allEntries.runId -- 1006
	isInEntry = false -- 1007
	App.idled = false -- 1008
	emit(Profiler.EventName, "ClearLoader") -- 1009
	currentEntry = entry -- 1010
	local file, workDir = entry.fileName, entry.workDir -- 1011
	sleep() -- 1012
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1013
		return false, "superseded" -- 1013
	end -- 1013
	local success, failure = xpcall(_anon_func_5, function(msg) -- 1020
		return debug.traceback(msg) -- 1022
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1014
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1023
		return false, "superseded" -- 1023
	end -- 1023
	if not success then -- 1024
		local err = failure -- 1025
		Log("Error", err) -- 1026
		allClear() -- 1027
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1028
		local viewWidth, viewHeight -- 1029
		do -- 1029
			local _obj_0 = View.size -- 1029
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1029
		end -- 1029
		local width, height = viewWidth - 20, viewHeight - 20 -- 1030
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1031
		Director.ui:addChild((function() -- 1032
			local root = AlignNode() -- 1032
			do -- 1033
				local _obj_0 = App.bufferSize -- 1033
				width, height = _obj_0.width, _obj_0.height -- 1033
			end -- 1033
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1034
			root:onAppChange(function(settingName) -- 1035
				if settingName == "Size" then -- 1035
					do -- 1036
						local _obj_0 = App.bufferSize -- 1036
						width, height = _obj_0.width, _obj_0.height -- 1036
					end -- 1036
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1037
				end -- 1035
			end) -- 1035
			root:addChild((function() -- 1038
				local _with_0 = ScrollArea({ -- 1039
					width = width, -- 1039
					height = height, -- 1040
					paddingX = 0, -- 1041
					paddingY = 50, -- 1042
					viewWidth = height, -- 1043
					viewHeight = height -- 1044
				}) -- 1038
				root:onAlignLayout(function(w, h) -- 1046
					_with_0.position = Vec2(w / 2, h / 2) -- 1047
					w = w - 20 -- 1048
					h = h - 20 -- 1049
					_with_0.view.children.first.textWidth = w - fontSize -- 1050
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1051
				end) -- 1046
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1052
				return _with_0 -- 1038
			end)()) -- 1038
			return root -- 1032
		end)()) -- 1032
	end -- 1024
	return success, failure -- 1056
end -- 1002
_module_0["enterEntryAsync"] = enterEntryAsync -- 1002
local enterDemoEntry -- 1058
enterDemoEntry = function(entry) -- 1058
	return thread(function() -- 1058
		return enterEntryAsync(entry) -- 1058
	end) -- 1058
end -- 1058
local reloadCurrentEntry -- 1060
reloadCurrentEntry = function() -- 1060
	if currentEntry then -- 1061
		allClear() -- 1062
		return enterDemoEntry(currentEntry) -- 1063
	end -- 1061
end -- 1060
Director.clearColor = Color(0xff1a1a1a) -- 1065
local descColor = Color(0xffa1a1a1) -- 1066
local extraOperations -- 1069
do -- 1069
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1070
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1071
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1072
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1073
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1074
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1075
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1076
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1077
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1078
	local ossLicenses = nil -- 1079
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1080
	local workspaceState = { -- 1081
		failedSetFolder = false, -- 1081
		copyPathFeedbackUntil = 0 -- 1081
	} -- 1081
	local statusFlags = { -- 1082
		"NoResize", -- 1082
		"NoMove", -- 1082
		"NoCollapse", -- 1082
		"AlwaysAutoResize", -- 1082
		"NoSavedSettings" -- 1082
	} -- 1082
	extraOperations = function() -- 1089
		local zh = useChinese -- 1090
		if isDesktop then -- 1091
			local alwaysOnTop = config.alwaysOnTop -- 1092
			do -- 1093
				local changed -- 1093
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1093
				if changed then -- 1093
					App.alwaysOnTop = alwaysOnTop -- 1094
					config.alwaysOnTop = alwaysOnTop -- 1095
				end -- 1093
			end -- 1093
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1096
			do -- 1097
				local changed -- 1097
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1097
				if changed then -- 1097
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1098
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1099
				end -- 1097
			end -- 1097
			SameLine() -- 1100
			TextColored(descColor, "(?)") -- 1101
			if IsItemHovered() then -- 1102
				BeginTooltip(function() -- 1103
					return PushTextWrapPos(360, function() -- 1104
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1105
					end) -- 1104
				end) -- 1103
			end -- 1102
		end -- 1091
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1120
		do -- 1124
			local changed -- 1124
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1124
			if changed then -- 1124
				config.showPreview = showPreview -- 1125
				updateEntries() -- 1126
				if not showPreview then -- 1127
					thread(function() -- 1128
						collectgarbage() -- 1129
						return Cache:removeUnused("Texture") -- 1130
					end) -- 1128
				end -- 1127
			end -- 1124
		end -- 1124
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1131
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1132
			if changed then -- 1132
				config.webIDEEnabled = webIDEEnabled -- 1133
				App.webIDEEnabled = webIDEEnabled -- 1134
			end -- 1132
		end -- 1131
		do -- 1135
			local themeColor = App.themeColor -- 1136
			local writablePath = config.writablePath -- 1137
			SeparatorText(zh and "工作目录" or "Workspace") -- 1138
			PushTextWrapPos(400, function() -- 1139
				return TextColored(themeColor, writablePath) -- 1140
			end) -- 1139
			if not isDesktop then -- 1141
				goto skipSetting -- 1141
			end -- 1141
			if Button(zh and "复制路径" or "Copy Path") then -- 1142
				App:setClipboardText(writablePath) -- 1143
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1144
			end -- 1142
			SameLine() -- 1145
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1146
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1147
					workspaceState.missingWorkspace = nil -- 1148
					if App.platform == "Windows" then -- 1149
						App:openURL(writablePath) -- 1150
					else -- 1152
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1152
							return string.format("%%%02X", char:byte()) -- 1152
						end) -- 1152
						App:openURL("file://" .. encodedPath) -- 1153
					end -- 1149
				else -- 1155
					workspaceState.missingWorkspace = writablePath -- 1155
				end -- 1147
			end -- 1146
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1156
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1157
			end -- 1156
			if workspaceState.missingWorkspace ~= writablePath then -- 1158
				workspaceState.missingWorkspace = nil -- 1158
			end -- 1158
			if workspaceState.missingWorkspace then -- 1159
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1160
			end -- 1159
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1161
			if Button(zh and "改变目录" or "Set Folder") then -- 1162
				chooseWorkspace(function(result) -- 1163
					if result.code == "INVALID_WORKSPACE" then -- 1164
						workspaceState.failedSetFolder = true -- 1164
					end -- 1164
				end) -- 1163
			end -- 1162
			if workspaceState.failedSetFolder then -- 1165
				workspaceState.failedSetFolder = false -- 1166
				OpenPopup(popupName) -- 1167
			end -- 1165
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1168
			BeginPopupModal(popupName, statusFlags, function() -- 1169
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1170
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1171
					return CloseCurrentPopup() -- 1172
				end -- 1171
			end) -- 1169
			SameLine() -- 1173
			if Button(zh and "使用默认" or "Use Default") then -- 1174
				setWorkspace(Content.appPath) -- 1175
			end -- 1174
			Separator() -- 1176
			::skipSetting:: -- 1177
		end -- 1135
		renderAgentStorage(zh) -- 1178
		if isOSSLicenseExist then -- 1179
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1180
				if not ossLicenses then -- 1181
					local licenseText = Content:load("LICENSES") -- 1182
					if licenseText then -- 1182
						local GSplit -- 1183
						do -- 1183
							local _obj_0 = require("Utils") -- 1183
							GSplit = _obj_0.GSplit -- 1183
						end -- 1183
						ossLicenses = { } -- 1184
						licenseText = licenseText:gsub("\r\n", "\n") -- 1185
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1186
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1187
							if name then -- 1187
								ossLicenses[#ossLicenses + 1] = { -- 1188
									name, -- 1188
									text -- 1188
								} -- 1188
							end -- 1187
						end -- 1186
					end -- 1182
				end -- 1181
				if ossLicenses then -- 1189
					OpenPopup(ossLicensePopup) -- 1189
				end -- 1189
			end -- 1180
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1190
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1191
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1192
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1193
				return BeginPopupModal(ossLicensePopup, true, { -- 1196
					"NoSavedSettings" -- 1196
				}, function() -- 1197
					for _index_0 = 1, #ossLicenses do -- 1198
						local _des_0 = ossLicenses[_index_0] -- 1198
						local firstLine, text = _des_0[1], _des_0[2] -- 1198
						local name, license = firstLine:match("(.+): (.+)") -- 1200
						if name then -- 1200
							TextColored(themeColor, name) -- 1201
							SameLine() -- 1202
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1203
								return TextWrapped(text) -- 1203
							end) -- 1203
						end -- 1200
					end -- 1198
				end) -- 1193
			end) -- 1193
		end -- 1179
		if not App.debugging then -- 1206
			return -- 1206
		end -- 1206
		return TreeNode(zh and "开发操作" or "Development", function() -- 1207
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1208
				OpenPopup("build") -- 1208
			end -- 1208
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1209
				return BeginPopup("build", function() -- 1209
					if Selectable(zh and "编译" or "Compile") then -- 1210
						doCompile(false) -- 1210
					end -- 1210
					Separator() -- 1211
					if Selectable(zh and "压缩" or "Minify") then -- 1212
						doCompile(true) -- 1212
					end -- 1212
					Separator() -- 1213
					if Selectable(zh and "清理" or "Clean") then -- 1214
						return doClean() -- 1214
					end -- 1214
				end) -- 1209
			end) -- 1209
			if isInEntry then -- 1215
				if waitForWebStart then -- 1216
					BeginDisabled(function() -- 1217
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1217
					end) -- 1217
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1218
					reloadDevEntry() -- 1219
				end -- 1216
			end -- 1215
			do -- 1220
				local changed -- 1220
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1220
				if changed then -- 1220
					View.scale = scaleContent and screenScale or 1 -- 1221
				end -- 1220
			end -- 1220
			do -- 1222
				local changed -- 1222
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1222
				if changed then -- 1222
					config.engineDev = engineDev -- 1223
				end -- 1222
			end -- 1222
			do -- 1224
				local changed -- 1224
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1224
				if changed then -- 1224
					config.webIDETourCompleted = webIDETourCompleted -- 1225
				end -- 1224
			end -- 1224
			if testingThread then -- 1226
				return BeginDisabled(function() -- 1227
					return Button(zh and "开始自动测试" or "Test automatically") -- 1227
				end) -- 1227
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1228
				testingThread = thread(function() -- 1229
					local _ <close> = setmetatable({ }, { -- 1230
						__close = function() -- 1230
							allClear() -- 1231
							testingThread = nil -- 1232
							isInEntry = true -- 1233
							currentEntry = nil -- 1234
							return print("Testing done!") -- 1235
						end -- 1230
					}) -- 1230
					for _, entry in ipairs(allEntries) do -- 1236
						allClear() -- 1237
						print("Start " .. tostring(entry.entryName)) -- 1238
						enterDemoEntry(entry) -- 1239
						sleep(2) -- 1240
						print("Stop " .. tostring(entry.entryName)) -- 1241
					end -- 1236
				end) -- 1229
			end -- 1226
		end) -- 1207
	end -- 1089
end -- 1069
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1243
local iconTex = nil -- 1244
Director.systemScheduler:schedule(once(function() -- 1245
	if Cache:loadAsync(icon) then -- 1245
		iconTex = Texture2D(icon) -- 1245
	end -- 1245
end)) -- 1245
local webStatus = nil -- 1247
local urlClicked = nil -- 1248
local authCode = string.format("%06d", math.random(0, 999999)) -- 1250
local authCodeExpiresAt = os.time() + 30.0 -- 1252
local invalidateAuthCode -- 1253
invalidateAuthCode = function() -- 1253
	authCode = string.format("%06d", math.random(0, 999999)) -- 1254
	authCodeExpiresAt = os.time() + 30.0 -- 1255
end -- 1253
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1253
local getAuthCode -- 1256
getAuthCode = function() -- 1256
	if os.time() >= authCodeExpiresAt then -- 1257
		invalidateAuthCode() -- 1257
	end -- 1257
	return authCode -- 1258
end -- 1256
_module_0["getAuthCode"] = getAuthCode -- 1256
local AuthSession -- 1260
do -- 1260
	local pending = nil -- 1261
	local session = nil -- 1262
	AuthSession = { -- 1264
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1264
			pending = { -- 1266
				sessionId = sessionId, -- 1266
				confirmCode = confirmCode, -- 1267
				expiresAt = expiresAt, -- 1268
				ttl = ttl, -- 1269
				approved = false -- 1270
			} -- 1265
		end, -- 1264
		getPending = function() -- 1272
			return pending -- 1272
		end, -- 1272
		approvePending = function(sessionId) -- 1274
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1275
				pending.approved = true -- 1276
				return true -- 1277
			end -- 1275
			return false -- 1278
		end, -- 1274
		clearPending = function() -- 1280
			pending = nil -- 1280
		end, -- 1280
		setSession = function(sessionId, sessionSecret) -- 1282
			session = { -- 1284
				sessionId = sessionId, -- 1284
				sessionSecret = sessionSecret -- 1285
			} -- 1283
		end, -- 1282
		getSession = function() -- 1287
			return session -- 1287
		end -- 1287
	} -- 1263
end -- 1260
_module_0["AuthSession"] = AuthSession -- 1260
local transparant = Color(0x0) -- 1290
local windowFlags = { -- 1291
	"NoTitleBar", -- 1291
	"NoResize", -- 1291
	"NoMove", -- 1291
	"NoCollapse", -- 1291
	"NoSavedSettings", -- 1291
	"NoFocusOnAppearing", -- 1291
	"NoBringToFrontOnFocus" -- 1291
} -- 1291
local statusFlags = { -- 1300
	"NoTitleBar", -- 1300
	"NoResize", -- 1300
	"NoMove", -- 1300
	"NoCollapse", -- 1300
	"AlwaysAutoResize", -- 1300
	"NoSavedSettings" -- 1300
} -- 1300
local displayWindowFlags = { -- 1308
	"NoDecoration", -- 1308
	"NoSavedSettings", -- 1308
	"NoMove", -- 1308
	"NoScrollWithMouse", -- 1308
	"AlwaysAutoResize", -- 1308
	"NoFocusOnAppearing" -- 1308
} -- 1308
local shutdownEngine -- 1316
shutdownEngine = function() -- 1316
	allClear() -- 1317
	App.devMode = false -- 1318
	return App:shutdown() -- 1319
end -- 1316
local _anon_func_7 = function(allEntries, currentIndex) -- 1389
	if currentIndex > 1 then -- 1389
		return allEntries[currentIndex - 1] -- 1390
	else -- 1392
		return allEntries[#allEntries] -- 1392
	end -- 1389
end -- 1389
local _anon_func_8 = function(allEntries, currentIndex) -- 1396
	if currentIndex < #allEntries then -- 1396
		return allEntries[currentIndex + 1] -- 1397
	else -- 1399
		return allEntries[1] -- 1399
	end -- 1396
end -- 1396
local _anon_func_9 = function(allEntries) -- 1439
	local _val_0 = allEntries.urlHandlerState -- 1439
	return "other" == _val_0 or "error" == _val_0 -- 1439
end -- 1439
do -- 1322
	local gamepadInputWindowFlags = { -- 1323
		"NoDecoration", -- 1323
		"NoSavedSettings", -- 1323
		"NoMove", -- 1323
		"NoScrollbar", -- 1323
		"NoScrollWithMouse", -- 1323
		"NoFocusOnAppearing", -- 1323
		"NoBringToFrontOnFocus" -- 1323
	} -- 1323
	local initFooter = true -- 1332
	local gamepadInputFocused = false -- 1333
	footerWindow = threadLoop(function() -- 1334
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1335
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1336
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1337
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1338
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1339
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1340
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1341
		if mobileMode then -- 1342
			return -- 1342
		end -- 1342
		local zh = useChinese -- 1343
		if currentEntry and currentEntry.returnToEditor then -- 1344
			SetNextWindowPos(Vec2(10, 10), "Always") -- 1345
			SetNextWindowSize(Vec2(164, 48), "Always") -- 1346
			Begin("##ReturnToEditor", windowFlags, function() -- 1347
				if Button(zh and "返回编辑器" or "Back to editor", Vec2(144, 28)) then -- 1348
					return Director.systemScheduler:schedule(once(function() -- 1349
						stop() -- 1350
						if App.webIDEEnabled then -- 1351
							return emit("AppWebView", "/ide/show", true) -- 1351
						end -- 1351
					end)) -- 1349
				end -- 1348
			end) -- 1347
			return -- 1352
		end -- 1344
		if HttpServer.wsConnectionCount > 0 then -- 1353
			return -- 1354
		end -- 1353
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1355
			if App.platform == "Emscripten" then -- 1356
				stop() -- 1358
			else -- 1360
				shutdownEngine() -- 1360
			end -- 1356
		end -- 1355
		do -- 1361
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1362
			if ctrl and Keyboard:isKeyDown("Q") then -- 1363
				stop() -- 1364
			end -- 1363
			if ctrl and Keyboard:isKeyDown("Z") then -- 1365
				reloadCurrentEntry() -- 1366
			end -- 1365
			if ctrl and Keyboard:isKeyDown(",") then -- 1367
				if showFooter then -- 1368
					showStats = not showStats -- 1368
				else -- 1368
					showStats = true -- 1368
				end -- 1368
				showFooter = true -- 1369
				config.showFooter = showFooter -- 1370
				config.showStats = showStats -- 1371
			end -- 1367
			if ctrl and Keyboard:isKeyDown(".") then -- 1372
				if showFooter then -- 1373
					showConsole = not showConsole -- 1373
				else -- 1373
					showConsole = true -- 1373
				end -- 1373
				showFooter = true -- 1374
				config.showFooter = showFooter -- 1375
				config.showConsole = showConsole -- 1376
			end -- 1372
			if ctrl and Keyboard:isKeyDown("/") then -- 1377
				showFooter = not showFooter -- 1378
				config.showFooter = showFooter -- 1379
			end -- 1377
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1380
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1381
			local currentIndex = nil -- 1382
			for i, entry in ipairs(allEntries) do -- 1383
				if currentEntry == entry then -- 1384
					currentIndex = i -- 1385
				end -- 1384
			end -- 1383
			if left then -- 1386
				allClear() -- 1387
				if currentIndex == nil then -- 1388
					currentIndex = #allEntries + 1 -- 1388
				end -- 1388
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1389
			end -- 1386
			if right then -- 1393
				allClear() -- 1394
				if currentIndex == nil then -- 1395
					currentIndex = 0 -- 1395
				end -- 1395
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1396
			end -- 1393
		end -- 1361
		if not showEntry then -- 1400
			return -- 1400
		end -- 1400
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1402
			reloadDevEntry() -- 1406
		end -- 1402
		if initFooter then -- 1407
			initFooter = false -- 1408
		end -- 1407
		local width, height -- 1410
		do -- 1410
			local _obj_0 = App.visualSize -- 1410
			width, height = _obj_0.width, _obj_0.height -- 1410
		end -- 1410
		if isInEntry then -- 1411
			gamepadInputFocused = false -- 1412
		else -- 1414
			SetNextWindowBgAlpha(0.0) -- 1414
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1415
			SetNextWindowPos(Vec2.zero, "Always") -- 1416
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1417
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1418
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1419
						if not gamepadInputFocused then -- 1420
							SetWindowFocus("DoraGamepadInput") -- 1421
							gamepadInputFocused = true -- 1422
						end -- 1420
					end) -- 1419
				end) -- 1418
			end) -- 1417
		end -- 1411
		if isInEntry or showFooter then -- 1424
			SetNextWindowSize(Vec2(width, 50)) -- 1425
			SetNextWindowPos(Vec2(0, height - 50)) -- 1426
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1427
				return PushStyleVar("WindowRounding", 0, function() -- 1428
					return Begin("Footer", windowFlags, function() -- 1429
						Separator() -- 1430
						if iconTex then -- 1431
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1432
								showStats = not showStats -- 1433
								config.showStats = showStats -- 1434
							end -- 1432
							SameLine() -- 1435
						end -- 1431
						if Button(">_", Vec2(30, 30)) then -- 1436
							showConsole = not showConsole -- 1437
							config.showConsole = showConsole -- 1438
						end -- 1436
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1439
							SameLine() -- 1440
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1441
								emit("AppURLHandler", "register") -- 1442
							end -- 1441
						end -- 1439
						if isInEntry and updateState.available then -- 1443
							SameLine() -- 1444
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1445
								allClear() -- 1446
								enterDemoEntry({ -- 1448
									entryName = "SelfUpdater", -- 1448
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1449
								}) -- 1447
							end -- 1445
						end -- 1443
						if not isInEntry then -- 1450
							SameLine() -- 1451
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1452
							local currentIndex = nil -- 1453
							for i, entry in ipairs(allEntries) do -- 1454
								if currentEntry == entry then -- 1455
									currentIndex = i -- 1456
								end -- 1455
							end -- 1454
							if currentIndex then -- 1457
								if currentIndex > 1 then -- 1458
									SameLine() -- 1459
									if Button("<<", Vec2(30, 30)) then -- 1460
										allClear() -- 1461
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1462
									end -- 1460
								end -- 1458
								if currentIndex < #allEntries then -- 1463
									SameLine() -- 1464
									if Button(">>", Vec2(30, 30)) then -- 1465
										allClear() -- 1466
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1467
									end -- 1465
								end -- 1463
							end -- 1457
							SameLine() -- 1468
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1469
								reloadCurrentEntry() -- 1470
							end -- 1469
							if back then -- 1471
								allClear() -- 1472
								isInEntry = true -- 1473
								currentEntry = nil -- 1474
							end -- 1471
						end -- 1450
					end) -- 1429
				end) -- 1428
			end) -- 1427
		end -- 1424
		if isInEntry then -- 1476
			local showURL = true -- 1477
			local webIDEWidth -- 1478
			do -- 1478
				local base -- 1479
				if updateState.available then -- 1479
					base = 460 -- 1479
				else -- 1479
					base = 360 -- 1479
				end -- 1479
				local extra = 35 -- 1480
				webIDEWidth = base + extra -- 1481
			end -- 1478
			if width < webIDEWidth then -- 1482
				showURL = false -- 1482
			end -- 1482
			SetNextWindowBgAlpha(0.0) -- 1483
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1484
			Begin("Web IDE", displayWindowFlags, function() -- 1485
				local pending = AuthSession.getPending() -- 1486
				if pending and os.time() >= pending.expiresAt then -- 1487
					pending = nil -- 1487
				end -- 1487
				local hovered = false -- 1488
				if not pending and showURL then -- 1489
					do -- 1490
						local url -- 1490
						if webStatus ~= nil then -- 1490
							url = webStatus.url -- 1490
						end -- 1490
						if url then -- 1490
							if isDesktop and not config.fullScreen then -- 1491
								if urlClicked then -- 1492
									BeginDisabled(function() -- 1493
										return Button(url) -- 1493
									end) -- 1493
								elseif Button(url) then -- 1494
									urlClicked = once(function() -- 1495
										return sleep(5) -- 1495
									end) -- 1495
									App:openURL("http://localhost:8866") -- 1496
								end -- 1492
							else -- 1498
								TextColored(descColor, url) -- 1498
							end -- 1491
						else -- 1500
							TextColored(descColor, zh and '不可用' or 'not available') -- 1500
						end -- 1490
					end -- 1490
					hovered = IsItemHovered() -- 1501
				else -- 1503
					TextColored(descColor, "(?)") -- 1503
					hovered = IsItemHovered() -- 1504
				end -- 1489
				SameLine() -- 1505
				local themeColor = App.themeColor -- 1506
				if pending then -- 1507
					if not pending.approved then -- 1508
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1509
						local ttl = pending.ttl or 1 -- 1510
						PushStyleColor("Text", themeColor, function() -- 1511
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1512
							hovered = hovered or IsItemHovered() -- 1513
						end) -- 1511
						SameLine() -- 1514
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1515
							AuthSession.approvePending(pending.sessionId) -- 1516
						end -- 1515
						if hovered then -- 1517
							return BeginTooltip(function() -- 1518
								return PushTextWrapPos(280, function() -- 1519
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1520
								end) -- 1519
							end) -- 1518
						end -- 1517
					end -- 1508
				else -- 1522
					PushStyleColor("Text", themeColor, function() -- 1522
						local code = getAuthCode() -- 1523
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1524
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1525
						hovered = hovered or IsItemHovered() -- 1526
					end) -- 1522
					if hovered then -- 1527
						return BeginTooltip(function() -- 1528
							return PushTextWrapPos(280, function() -- 1529
								local url -- 1530
								if webStatus ~= nil then -- 1530
									url = webStatus.url -- 1530
								end -- 1530
								if url then -- 1530
									local address -- 1531
									if showURL then -- 1531
										address = "Web IDE" -- 1531
									else -- 1531
										address = url -- 1531
									end -- 1531
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1532
								else -- 1534
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1534
								end -- 1530
							end) -- 1529
						end) -- 1528
					end -- 1527
				end -- 1507
			end) -- 1485
		end -- 1476
		if not isInEntry then -- 1535
			SetNextWindowSize(Vec2(50, 50)) -- 1536
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1537
			PushStyleColor("WindowBg", transparant, function() -- 1538
				return Begin("Show", displayWindowFlags, function() -- 1538
					if width >= 370 then -- 1539
						local changed -- 1540
						changed, showFooter = Checkbox("##dev", showFooter) -- 1540
						if changed then -- 1540
							config.showFooter = showFooter -- 1541
						end -- 1540
					end -- 1539
				end) -- 1538
			end) -- 1538
		end -- 1535
		if isInEntry or showFooter then -- 1543
			if showStats then -- 1544
				PushStyleVar("WindowRounding", 0, function() -- 1545
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1546
					SetNextWindowSize(Vec2(0, height - 50)) -- 1547
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1548
					config.showStats = showStats -- 1549
				end) -- 1545
			end -- 1544
			if showConsole then -- 1550
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1551
				return PushStyleVar("WindowRounding", 6, function() -- 1552
					return ShowConsole() -- 1553
				end) -- 1552
			end -- 1550
		end -- 1543
	end) -- 1334
end -- 1322
do -- 1556
	local MaxWidth <const> = 960 -- 1557
	local toolOpen = false -- 1559
	local filterText = nil -- 1560
	allEntries.anyEntryMatched = false -- 1561
	allEntries.match = function(name) -- 1562
		local res = not filterText or name:lower():match(filterText) -- 1563
		if res then -- 1564
			allEntries.anyEntryMatched = true -- 1564
		end -- 1564
		return res -- 1565
	end -- 1562
	allEntries.thinSep = function() -- 1567
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1567
			return ImGui.SeparatorText("") -- 1567
		end) -- 1567
	end -- 1567
	entryWindow = threadLoop(function() -- 1569
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1570
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1571
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1572
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1573
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1574
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1575
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1576
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1577
		local connected = syncWebIDEControl() -- 1578
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1580
			if not allEntries.pendingPackagePath then -- 1581
				local path = App:takeReceivedFile() -- 1582
				if path ~= "" then -- 1583
					allEntries.pendingPackagePath = path -- 1583
				end -- 1583
			end -- 1581
			if allEntries.pendingPackagePath then -- 1584
				allEntries.mobileControl.pendingUIMode = true -- 1584
			end -- 1584
		end -- 1580
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1586
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1587
			allEntries.mobileControl.pendingUIMode = nil -- 1588
			applyUIMode(nextMode) -- 1589
		end -- 1586
		if mobileMode and not connected then -- 1590
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1591
				local _list_0 = getMobileFeedEntries() -- 1592
				for _index_0 = 1, #_list_0 do -- 1592
					local entry = _list_0[_index_0] -- 1592
					if entry.fileName == allEntries.importFocusedFile then -- 1593
						feedHost:emit("RestoreFeedEntry", entry) -- 1594
						allEntries.importReveal = false -- 1595
						break -- 1596
					end -- 1593
				end -- 1592
			end -- 1591
			if isInEntry and not feedHost then -- 1597
				applyUIMode(true) -- 1597
			end -- 1597
			return -- 1598
		end -- 1590
		if App.fpsLimited ~= config.fpsLimited then -- 1599
			config.fpsLimited = App.fpsLimited -- 1600
		end -- 1599
		if App.targetFPS ~= config.targetFPS then -- 1601
			config.targetFPS = App.targetFPS -- 1602
		end -- 1601
		if View.vsync ~= config.vsync then -- 1603
			config.vsync = View.vsync -- 1604
		end -- 1603
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1605
			config.fixedFPS = Director.scheduler.fixedFPS -- 1606
		end -- 1605
		if Director.profilerSending ~= config.webProfiler then -- 1607
			config.webProfiler = Director.profilerSending -- 1608
		end -- 1607
		if urlClicked then -- 1609
			local _, result = coroutine.resume(urlClicked) -- 1610
			if result then -- 1611
				coroutine.close(urlClicked) -- 1612
				urlClicked = nil -- 1613
			end -- 1611
		end -- 1609
		if not isInEntry then -- 1614
			return -- 1614
		end -- 1614
		local zh = useChinese -- 1615
		local themeColor = App.themeColor -- 1616
		if connected then -- 1617
			local width, height -- 1618
			do -- 1618
				local _obj_0 = App.visualSize -- 1618
				width, height = _obj_0.width, _obj_0.height -- 1618
			end -- 1618
			SetNextWindowBgAlpha(0.5) -- 1619
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1620
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1621
				Separator() -- 1622
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1623
				if iconTex then -- 1624
					Image(icon, Vec2(24, 24)) -- 1625
					SameLine() -- 1626
				end -- 1624
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1627
				TextColored(descColor, slogon) -- 1628
				return Separator() -- 1629
			end) -- 1621
			return -- 1630
		end -- 1617
		if not showEntry then -- 1631
			return -- 1631
		end -- 1631
		local fullWidth, height -- 1633
		do -- 1633
			local _obj_0 = App.visualSize -- 1633
			fullWidth, height = _obj_0.width, _obj_0.height -- 1633
		end -- 1633
		local width = math.min(MaxWidth, fullWidth) -- 1634
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1635
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1636
		SetNextWindowPos(Vec2.zero) -- 1637
		SetNextWindowBgAlpha(0) -- 1638
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1639
		do -- 1640
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1641
				return Begin("Dora Dev", windowFlags, function() -- 1642
					Dummy(Vec2(fullWidth - 20, 0)) -- 1643
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1644
					SameLine() -- 1645
					if Button(zh and "Go 模式" or "Go Mode") then -- 1646
						setUIMode("mobile") -- 1647
					end -- 1646
					if fullWidth >= 540 then -- 1648
						SameLine() -- 1649
						Dummy(Vec2(fullWidth - 540, 0)) -- 1650
						SameLine() -- 1651
						SetNextItemWidth(zh and -95 or -140) -- 1652
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1653
							"AutoSelectAll" -- 1653
						}) then -- 1653
							config.filter = filterBuf.text -- 1654
							allEntries.importFocusedFile = nil -- 1655
							allEntries.importReveal = false -- 1656
						end -- 1653
						SameLine() -- 1657
						if Button(zh and '下载' or 'Download') then -- 1658
							ImGui.OpenPopup("project-download") -- 1658
						end -- 1658
						ImGui.BeginPopup("project-download", function() -- 1659
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1660
								emit("RepositoryImport", nil) -- 1661
							end -- 1660
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1662
								allClear() -- 1663
								return enterDemoEntry({ -- 1665
									entryName = "ResourceDownloader", -- 1665
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1666
								}) -- 1664
							end -- 1662
						end) -- 1659
					end -- 1648
					return Separator() -- 1667
				end) -- 1642
			end) -- 1641
		end -- 1640
		allEntries.anyEntryMatched = false -- 1669
		SetNextWindowPos(Vec2(0, 50)) -- 1670
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1671
		local scrollbarSize <const> = 25 -- 1673
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1674
		do -- 1675
			return PushStyleColor("WindowBg", transparant, function() -- 1676
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1677
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1678
						return PushStyleVar("Alpha", 1, function() -- 1679
							return Begin("Content", windowFlags, function() -- 1680
								local DemoViewWidth <const> = 220 -- 1681
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1682
								if filterText then -- 1683
									filterText = filterText:lower() -- 1683
								end -- 1683
								if App.platform == "Emscripten" then -- 1684
									Dora.globals.webProjects.draw(zh, themeColor) -- 1685
									allEntries.anyEntryMatched = true -- 1686
								end -- 1684
								if #gamesInDev > 0 then -- 1687
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1688
									Columns(columns, false) -- 1689
									local realViewWidth = GetColumnWidth() - 50 -- 1690
									for _index_0 = 1, #gamesInDev do -- 1691
										local game = gamesInDev[_index_0] -- 1691
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1692
										local displayName = getEntryTitle(game) -- 1700
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1701
											allEntries.anyEntryMatched = true -- 1702
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1703
											SameLine() -- 1704
											if allEntries.importFocusedFile == fileName then -- 1705
												PushStyleColor("Text", themeColor, function() -- 1706
													return TextWrapped(displayName) -- 1706
												end) -- 1706
											else -- 1708
												TextWrapped(displayName) -- 1708
											end -- 1705
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1709
												ImGui.SetScrollHereY(0.5) -- 1710
												allEntries.importReveal = false -- 1711
											end -- 1709
											if columns > 1 then -- 1712
												if bannerFile and bannerTex then -- 1713
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1714
													local displayWidth <const> = realViewWidth -- 1715
													texHeight = displayWidth * texHeight / texWidth -- 1716
													texWidth = displayWidth -- 1717
													Dummy(Vec2.zero) -- 1718
													SameLine() -- 1719
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1720
												end -- 1713
											else -- 1722
												if bannerFile and bannerTex then -- 1722
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1723
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1724
													local sizing = 0.8 -- 1725
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1726
													texWidth = displayWidth * sizing -- 1727
													if texWidth > 500 then -- 1728
														sizing = 0.6 -- 1729
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1730
														texWidth = displayWidth * sizing -- 1731
													end -- 1728
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1732
													Dummy(Vec2(padding, 0)) -- 1733
													SameLine() -- 1734
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1735
												end -- 1722
											end -- 1712
											if game.needsBuild then -- 1736
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1737
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1738
												enterDemoEntry(game) -- 1739
											end -- 1736
											if #tests == 0 and #examples == 0 then -- 1740
												allEntries.thinSep() -- 1741
											end -- 1740
											NextColumn() -- 1742
										end -- 1701
										local showSep = false -- 1743
										if #examples > 0 then -- 1744
											local showExample = false -- 1745
											for _index_1 = 1, #examples do -- 1746
												local _des_0 = examples[_index_1] -- 1746
												local entryName = _des_0.entryName -- 1746
												if allEntries.match(entryName) then -- 1747
													showExample = true -- 1747
													break -- 1747
												end -- 1747
											end -- 1746
											if showExample then -- 1748
												showSep = true -- 1749
												Columns(1, false) -- 1750
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1751
												SameLine() -- 1752
												local opened -- 1753
												if (filterText ~= nil) then -- 1753
													opened = showExample -- 1753
												else -- 1753
													opened = false -- 1753
												end -- 1753
												if game.exampleOpen == nil then -- 1754
													game.exampleOpen = opened -- 1754
												end -- 1754
												SetNextItemOpen(game.exampleOpen) -- 1755
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1756
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1757
														Columns(maxColumns, false) -- 1758
														for _index_1 = 1, #examples do -- 1759
															local example = examples[_index_1] -- 1759
															local entryName = example.entryName -- 1760
															if not allEntries.match(entryName) then -- 1761
																goto _continue_0 -- 1761
															end -- 1761
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1762
																if Button(entryName, Vec2(-1, 40)) then -- 1763
																	enterDemoEntry(example) -- 1764
																end -- 1763
																return NextColumn() -- 1765
															end) -- 1762
															opened = true -- 1766
															::_continue_0:: -- 1760
														end -- 1759
													end) -- 1757
												end) -- 1756
												game.exampleOpen = opened -- 1767
											end -- 1748
										end -- 1744
										if #tests > 0 then -- 1768
											local showTest = false -- 1769
											for _index_1 = 1, #tests do -- 1770
												local _des_0 = tests[_index_1] -- 1770
												local entryName = _des_0.entryName -- 1770
												if allEntries.match(entryName) then -- 1771
													showTest = true -- 1771
													break -- 1771
												end -- 1771
											end -- 1770
											if showTest then -- 1772
												showSep = true -- 1773
												Columns(1, false) -- 1774
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1775
												SameLine() -- 1776
												local opened -- 1777
												if (filterText ~= nil) then -- 1777
													opened = showTest -- 1777
												else -- 1777
													opened = false -- 1777
												end -- 1777
												if game.testOpen == nil then -- 1778
													game.testOpen = opened -- 1778
												end -- 1778
												SetNextItemOpen(game.testOpen) -- 1779
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1780
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1781
														Columns(maxColumns, false) -- 1782
														for _index_1 = 1, #tests do -- 1783
															local test = tests[_index_1] -- 1783
															local entryName = test.entryName -- 1784
															if not allEntries.match(entryName) then -- 1785
																goto _continue_0 -- 1785
															end -- 1785
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1786
																if Button(entryName, Vec2(-1, 40)) then -- 1787
																	enterDemoEntry(test) -- 1788
																end -- 1787
																return NextColumn() -- 1789
															end) -- 1786
															opened = true -- 1790
															::_continue_0:: -- 1784
														end -- 1783
													end) -- 1781
												end) -- 1780
												game.testOpen = opened -- 1791
											end -- 1772
										end -- 1768
										if showSep then -- 1792
											Columns(1, false) -- 1793
											allEntries.thinSep() -- 1794
											Columns(columns, false) -- 1795
										end -- 1792
									end -- 1691
								end -- 1687
								if #doraTools > 0 then -- 1796
									local showTool = false -- 1797
									for _index_0 = 1, #doraTools do -- 1798
										local tool = doraTools[_index_0] -- 1798
										local displayName = getEntryTitle(tool) -- 1799
										if allEntries.match(displayName) then -- 1800
											showTool = true -- 1800
											break -- 1800
										end -- 1800
									end -- 1798
									if not showTool then -- 1801
										goto endEntry -- 1801
									end -- 1801
									Columns(1, false) -- 1802
									TextColored(themeColor, "Dora SSR:") -- 1803
									SameLine() -- 1804
									Text(zh and "开发支持" or "Development Support") -- 1805
									Separator() -- 1806
									if #doraTools > 0 then -- 1807
										local opened -- 1808
										if (filterText ~= nil) then -- 1808
											opened = showTool -- 1808
										else -- 1808
											opened = false -- 1808
										end -- 1808
										SetNextItemOpen(toolOpen) -- 1809
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1810
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1811
												Columns(maxColumns, false) -- 1812
												for _index_0 = 1, #doraTools do -- 1813
													local tool = doraTools[_index_0] -- 1813
													local displayName = getEntryTitle(tool) -- 1814
													if not allEntries.match(displayName) then -- 1815
														goto _continue_0 -- 1815
													end -- 1815
													if Button(displayName, Vec2(-1, 40)) then -- 1816
														enterDemoEntry(tool) -- 1817
													end -- 1816
													NextColumn() -- 1818
													::_continue_0:: -- 1814
												end -- 1813
												Columns(1, false) -- 1819
												opened = true -- 1820
											end) -- 1811
										end) -- 1810
										toolOpen = opened -- 1821
									end -- 1807
								end -- 1796
								::endEntry:: -- 1822
								if not allEntries.anyEntryMatched then -- 1823
									SetNextWindowBgAlpha(0) -- 1824
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1825
									Begin("Entries Not Found", displayWindowFlags, function() -- 1826
										Separator() -- 1827
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1828
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1829
										return Separator() -- 1830
									end) -- 1826
								end -- 1823
								Columns(1, false) -- 1831
								Dummy(Vec2(100, 80)) -- 1832
								return ScrollWhenDraggingOnVoid() -- 1833
							end) -- 1680
						end) -- 1679
					end) -- 1678
				end) -- 1677
			end) -- 1676
		end -- 1675
	end) -- 1569
end -- 1556
if not (App.platform == "Emscripten") then -- 1838
	local sceneModuleCache = moduleCache -- 1839
	moduleCache = { } -- 1840
	webStatus = oldRequire("Script.Dev.WebServer") -- 1841
	moduleCache = sceneModuleCache -- 1842
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1843
		thread(function() -- 1844
			wait(function() -- 1845
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1845
			end) -- 1845
			if App.webIDEEnabled then -- 1846
				return emit("AppWebView", "/ide/show", true) -- 1846
			end -- 1846
		end) -- 1844
	end -- 1843
end -- 1838
local _anon_func_10 = function(saved) -- 1869
	local _val_0 = saved.kind -- 1869
	return "local" == _val_0 or "discover" == _val_0 -- 1869
end -- 1869
local _anon_func_11 = function(saved) -- 1873
	local _val_0 = saved.activeTab -- 1873
	return "local" == _val_0 or "discover" == _val_0 -- 1873
end -- 1873
local _anon_func_12 = function(webStatus) -- 2068
	if webStatus ~= nil then -- 2068
		return webStatus.url -- 2068
	end -- 2068
	return nil -- 2068
end -- 2068
startMobileUI = function() -- 1848
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1849
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1850
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1851
	local getMobileFeedResources -- 1852
	do -- 1852
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1852
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1852
	end -- 1852
	local loadCachedCatalog -- 1853
	do -- 1853
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1853
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1853
	end -- 1853
	local getResourceInstallPath, getInstalledCatalogResource -- 1854
	do -- 1854
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1854
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1854
	end -- 1854
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1855
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1856
	local feedOptions = nil -- 1857
	local mobileLaunchErrors = { } -- 1858
	local withMobileLaunchErrors -- 1859
	withMobileLaunchErrors = function(items) -- 1859
		for _index_0 = 1, #items do -- 1860
			local item = items[_index_0] -- 1860
			item.launchError = mobileLaunchErrors[item.id] -- 1861
		end -- 1860
		return items -- 1862
	end -- 1859
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1863
	local loadRememberedMobileFeedState -- 1864
	loadRememberedMobileFeedState = function() -- 1864
		local raw = rememberedMobileFeedData -- 1865
		if not (type(raw) == "string" and raw ~= "") then -- 1866
			return -- 1866
		end -- 1866
		local ok, saved = pcall(json.decode, raw) -- 1867
		if not (ok and type(saved) == "table") then -- 1868
			return -- 1868
		end -- 1868
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1869
			local state = { -- 1870
				activeTab = saved.kind -- 1870
			} -- 1870
			state[saved.kind] = saved -- 1871
			return state -- 1872
		end -- 1869
		local state = { -- 1873
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1873
		} -- 1873
		local _list_0 = { -- 1874
			"local", -- 1874
			"discover" -- 1874
		} -- 1874
		for _index_0 = 1, #_list_0 do -- 1874
			local kind = _list_0[_index_0] -- 1874
			local entry = saved[kind] -- 1875
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1876
				state[kind] = entry -- 1876
			end -- 1876
		end -- 1874
		return state -- 1877
	end -- 1864
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1878
		activeTab = "local" -- 1878
	} -- 1878
	local rememberMobileFeedEntry -- 1879
	rememberMobileFeedEntry = function(entry) -- 1879
		rememberedMobileFeedState.activeTab = entry.kind -- 1880
		rememberedMobileFeedState[entry.kind] = { -- 1882
			id = entry.id, -- 1882
			kind = entry.kind, -- 1883
			workDir = entry.workDir, -- 1884
			fileName = entry.fileName -- 1885
		} -- 1881
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1887
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1888
		local data = rememberedMobileFeedData -- 1889
		return thread(function() -- 1890
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1890
				{ -- 1890
					data -- 1890
				} -- 1890
			}) -- 1890
		end) -- 1890
	end -- 1879
	local restartMobileFeed -- 1891
	restartMobileFeed = function(entry) -- 1891
		if feedHost then -- 1892
			feedHost:removeFromParent(true) -- 1892
		end -- 1892
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1893
		local initialEntries = { } -- 1894
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1895
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1896
		feedOptions.initialEntries = initialEntries -- 1897
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1898
	end -- 1891
	local startMobilePlay -- 1899
	startMobilePlay = function(entry, resumeRemix) -- 1899
		if resumeRemix == nil then -- 1899
			resumeRemix = false -- 1899
		end -- 1899
		if HttpServer.wsConnectionCount > 0 then -- 1900
			return -- 1900
		end -- 1900
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1901
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1902
			if resumeRemix and remixHost and remixHost.parent then -- 1903
				remixHost.visible = true -- 1904
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1905
			else -- 1907
				restartMobileFeed(entry) -- 1907
			end -- 1903
			return -- 1908
		end -- 1901
		local originFeed = feedHost -- 1909
		local originRemix = resumeRemix and remixHost or nil -- 1910
		if originRemix then -- 1911
			originRemix.visible = false -- 1912
		else -- 1914
			if remixHost then -- 1914
				remixHost:removeFromParent(true) -- 1914
			end -- 1914
			remixHost = nil -- 1915
		end -- 1911
		mobileLaunchErrors[entry.id] = nil -- 1916
		entry.launchError = nil -- 1917
		local playActive = true -- 1918
		local playHost = nil -- 1919
		local restoreMobileFeed -- 1920
		restoreMobileFeed = function() -- 1920
			if not playActive then -- 1921
				return -- 1921
			end -- 1921
			playActive = false -- 1922
			if playHost and playHost.parent then -- 1924
				playHost:removeFromParent(true) -- 1924
			end -- 1924
			playHost = nil -- 1925
			if not isInEntry then -- 1926
				allClear() -- 1926
			end -- 1926
			isInEntry = true -- 1927
			currentEntry = nil -- 1928
			if originRemix and originRemix.parent and mobileMode then -- 1929
				originRemix.visible = true -- 1930
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1931
			else -- 1933
				return restartMobileFeed(entry) -- 1933
			end -- 1929
		end -- 1920
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1935
			onExit = function() -- 1935
				return restoreMobileFeed() -- 1935
			end, -- 1935
			onRuntimeError = function() -- 1936
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1937
				return restoreMobileFeed() -- 1938
			end -- 1936
		})) -- 1934
		return thread(function() -- 1940
			local launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1944
			local runId = allEntries.runId + 1 -- 1945
			local success, err = enterEntryAsync(launchEntry) -- 1946
			if not playActive then -- 1947
				return -- 1947
			end -- 1947
			if success and not err then -- 1948
				local transition = oldRequire("Script.Dev.RunTransition") -- 1949
				success, err = transition.waitForFrameAsync({ -- 1950
					getCurrentEntryStatus = getCurrentEntryStatus -- 1950
				}, runId) -- 1950
			end -- 1948
			if not playActive then -- 1951
				return -- 1951
			end -- 1951
			if success and not err then -- 1952
				if originFeed and originFeed.parent then -- 1953
					originFeed.visible = false -- 1953
				end -- 1953
				return -- 1954
			end -- 1952
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1955
			return restoreMobileFeed() -- 1956
		end) -- 1940
	end -- 1899
	feedOptions = { -- 1958
		takeReceivedFile = function() -- 1958
			if allEntries.pendingPackagePath then -- 1959
				local path = allEntries.pendingPackagePath -- 1960
				allEntries.pendingPackagePath = nil -- 1961
				return path -- 1962
			end -- 1959
			return App:takeReceivedFile() -- 1963
		end, -- 1958
		onSwitchMode = function() -- 1964
			if HttpServer.wsConnectionCount == 0 then -- 1964
				allEntries.mobileControl.pendingUIMode = false -- 1964
			end -- 1964
		end, -- 1964
		onShutdown = shutdownEngine, -- 1965
		deleteProject = function(entry) -- 1966
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1967
				return false -- 1967
			end -- 1967
			for _index_0 = 1, #gamesInDev do -- 1969
				local game = gamesInDev[_index_0] -- 1969
				local path = game.projectPath -- 1970
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1971
					goto _continue_0 -- 1971
				end -- 1971
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1972
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1973
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1974
					return false -- 1974
				end -- 1974
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1975
					return false -- 1975
				end -- 1975
				local trash = Path(Content.writablePath, ".trash") -- 1976
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1978
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 1979
					return false -- 1979
				end -- 1979
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1980
					return false -- 1980
				end -- 1980
				if Content:exist(target) then -- 1981
					return false -- 1981
				end -- 1981
				if not Content:move(path, target) then -- 1982
					return false -- 1982
				end -- 1982
				updateEntries() -- 1983
				do -- 1984
					return true -- 1984
				end -- 1984
				::_continue_0:: -- 1970
			end -- 1969
			return false -- 1985
		end, -- 1966
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1986
		getLocalEntries = function(importedProjectPath) -- 1987
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1988
			feedOptions.dirtyProjectPath = nil -- 1989
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1990
			local cached = loadCachedCatalog() -- 1991
			if cached.success and cached.snapshot then -- 1992
				for _index_0 = 1, #items do -- 1993
					local entry = items[_index_0] -- 1993
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1994
					if resource then -- 1995
						entry.resource = resource -- 1996
						entry.catalogCommit = cached.snapshot.commit -- 1997
					end -- 1995
				end -- 1993
			end -- 1992
			return items -- 1998
		end, -- 1987
		syncDiscover = function(onProgress, onDone, force) -- 1999
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1999
		end, -- 1999
		getDiscoverEntries = function() -- 2000
			local cached = loadCachedCatalog() -- 2001
			if not (cached.success and cached.snapshot) then -- 2002
				return { } -- 2002
			end -- 2002
			local items = { } -- 2003
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2004
			for _index_0 = 1, #_list_0 do -- 2004
				local resource = _list_0[_index_0] -- 2004
				local installed = lifecycle.isMobileResourceReady(resource) -- 2005
				local installPath = getResourceInstallPath(resource.id) -- 2006
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2007
				items[#items + 1] = { -- 2009
					id = resource.id, -- 2009
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2010
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2011
					kind = "discover", -- 2012
					bannerFile = resource.bannerPath, -- 2013
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2014
					sourceUrl = resource.versions[1].sources[1].url, -- 2015
					workDir = installed and installPath or nil, -- 2016
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2017
					installed = installed, -- 2018
					importOnly = importOnly, -- 2019
					resource = resource, -- 2020
					catalogCommit = cached.snapshot.commit, -- 2021
					launchError = mobileLaunchErrors[resource.id] -- 2022
				} -- 2008
			end -- 2004
			return items -- 2024
		end, -- 2000
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2025
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2026
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2027
			end), repairIncomplete, isCanceled) -- 2026
		end, -- 2025
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2029
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2030
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2031
			end), isCanceled) -- 2030
		end, -- 2029
		createProject = function(name, language) -- 2033
			local result = projectCreate.createMobileProject(name, language) -- 2034
			if not result.success then -- 2035
				return result -- 2035
			end -- 2035
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2036
			for _index_0 = 1, #_list_0 do -- 2036
				local entry = _list_0[_index_0] -- 2036
				if entry.workDir == result.workDir then -- 2037
					return { -- 2038
						success = true, -- 2038
						entry = entry -- 2038
					} -- 2038
				end -- 2037
			end -- 2036
			return { -- 2039
				success = false, -- 2039
				error = "created-project-not-found" -- 2039
			} -- 2039
		end, -- 2033
		onPlay = function(entry) -- 2040
			return startMobilePlay(entry) -- 2040
		end, -- 2040
		onRemix = function(entry, createProject) -- 2041
			if HttpServer.wsConnectionCount > 0 then -- 2042
				return -- 2042
			end -- 2042
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2043
			local originFeed = feedHost -- 2044
			feedHost.visible = false -- 2045
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2047
				entry = entry, -- 2047
				createProject = createProject, -- 2048
				onProjectChanged = function(current) -- 2049
					feedOptions.dirtyProjectPath = current.workDir -- 2049
				end, -- 2049
				onBack = function() -- 2050
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2051
						if entry.workDir then -- 2052
							originFeed:emit("RestoreFeedEntry", entry) -- 2052
						end -- 2052
						originFeed.visible = true -- 2053
					end -- 2051
				end, -- 2050
				onPlay = function(current) -- 2054
					return startMobilePlay(current, true) -- 2054
				end -- 2054
			})) -- 2046
		end -- 2041
	} -- 1957
	if not (App.platform == "Emscripten") then -- 2057
		feedOptions.onOpenWebIDE = function() -- 2058
			if HttpServer.wsConnectionCount > 0 then -- 2059
				return -- 2059
			end -- 2059
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2060
			return trackMobileHost(panel.startMobileWebIDE({ -- 2062
				getState = function() -- 2062
					local code = getAuthCode() -- 2063
					local now = os.time() -- 2064
					local pending = AuthSession.getPending() -- 2065
					if pending and now >= pending.expiresAt then -- 2066
						pending = nil -- 2066
					end -- 2066
					return { -- 2068
						url = _anon_func_12(webStatus), -- 2068
						pin = code, -- 2069
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2070
						pending = pending -- 2071
					} -- 2067
				end, -- 2062
				approve = AuthSession.approvePending -- 2073
			})) -- 2061
		end -- 2058
	end -- 2057
	return restartMobileFeed() -- 2075
end -- 1848
if mobileMode then -- 2077
	applyUIMode(true) -- 2077
end -- 2077
return _module_0 -- 1
