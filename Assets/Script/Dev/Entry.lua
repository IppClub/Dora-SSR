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
	preserveSystemNode(Director.systemUI) -- 806
	for _, item in pairs(ubox()) do -- 807
		local node = tolua.cast(item, "Node") -- 808
		if node then -- 808
			if not systemNodes[node] then -- 809
				node:cleanup() -- 809
			end -- 809
		end -- 808
	end -- 807
	collectgarbage() -- 810
	collectgarbage() -- 811
	Wasm:clear() -- 812
	thread(function() -- 813
		sleep() -- 814
		return Cache:removeUnused() -- 815
	end) -- 813
	setupEventHandlers() -- 816
	Content.searchPaths = searchPaths -- 817
	App.idled = true -- 818
	if isDesktop and not isInEntry then -- 819
		App.fullScreen = config.fullScreen or false -- 819
	end -- 819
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
		elseif "FullScreen" == settingName then -- 947
			if isDesktop and isInEntry then -- 949
				config.fullScreen = App.fullScreen -- 949
			end -- 949
		elseif "Size" == settingName or "Position" == settingName then -- 950
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 951
				if "Position" == settingName then -- 953
					local _obj_0 = App.winPosition -- 953
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 953
				elseif "Size" == settingName then -- 954
					local _obj_0 = App.winSize -- 955
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 955
				end -- 952
			end -- 951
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
	_with_0:gslot("RepositoryImport", function(repository) -- 971
		return Director.systemScheduler:schedule(once(function() -- 972
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 973
				local importIDE = oldRequire("Dev.ImportIDE") -- 974
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 975
			end -- 973
			if mobileMode then -- 978
				clearMobileUI() -- 978
			end -- 978
			allClear() -- 979
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 982
				emit("AppWebView", "/ide/hide", false) -- 982
			end -- 982
			return enterEntryAsync({ -- 984
				entryName = "RepositoryImporter", -- 984
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 985
				runKind = "tool", -- 986
				argument = repository -- 987
			}) -- 983
		end)) -- 972
	end) -- 971
	_with_0:gslot("RepositoryImported", function() -- 989
		return updateEntries() -- 989
	end) -- 989
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 990
		return Director.systemScheduler:schedule(once(function() -- 991
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 992
				return -- 992
			end -- 992
			local project -- 993
			if file then -- 993
				project = Director:findProjectEntry(file, false, true) -- 993
			end -- 993
			if root then -- 994
				project = project or Director:findProjectEntry(root, true, true) -- 994
			end -- 994
			if project and project.needsBuild then -- 995
				project = Director:findProjectEntry(project.root, false) -- 996
				if not (project and project.kind == "dora") then -- 997
					project = nil -- 997
				end -- 997
			end -- 995
			if not project then -- 998
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 998
			end -- 998
			allEntries.importRestoreIDE = false -- 999
			allClear() -- 1000
			return thread(function() -- 1001
				return enterEntryAsync({ -- 1001
					entryName = Path:getName(project.root), -- 1001
					fileName = project.file, -- 1001
					workDir = project.root, -- 1001
					projectRoot = project.root, -- 1001
					projectKind = project.kind, -- 1001
					runKind = "project" -- 1001
				}) -- 1001
			end) -- 1001
		end)) -- 991
	end) -- 990
	_with_0:gslot("RepositoryImportDone", function() -- 1002
		return Director.systemScheduler:schedule(once(function() -- 1003
			stop() -- 1004
			if allEntries.importRestoreIDE then -- 1005
				allEntries.importRestoreIDE = false -- 1006
				return emit("AppWebView", "/ide/show", true) -- 1007
			end -- 1005
		end)) -- 1003
	end) -- 1002
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1008
		return Director.systemScheduler:schedule(once(function() -- 1009
			stop() -- 1010
			updateEntries() -- 1011
			local project = Director:findProjectEntry(root or file, true, true) -- 1012
			allEntries.importFocusedFile = project and project.file or file -- 1013
			allEntries.importReveal = true -- 1014
		end)) -- 1009
	end) -- 1008
	return _with_0 -- 927
end -- 926
setupEventHandlers() -- 1017
clearTempFiles() -- 1018
local downloadFile -- 1020
downloadFile = function(url, target) -- 1020
	return Director.systemScheduler:schedule(once(function() -- 1020
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1021
			if quit then -- 1022
				return true -- 1022
			end -- 1022
			emit("AppWS", "Send", json.encode({ -- 1024
				name = "Download", -- 1024
				url = url, -- 1024
				status = "downloading", -- 1024
				progress = current / total -- 1025
			})) -- 1023
			return false -- 1021
		end) -- 1021
		return emit("AppWS", "Send", json.encode(success and { -- 1028
			name = "Download", -- 1028
			url = url, -- 1028
			status = "completed", -- 1028
			progress = 1.0 -- 1029
		} or { -- 1031
			name = "Download", -- 1031
			url = url, -- 1031
			status = "failed", -- 1031
			progress = 0.0 -- 1032
		})) -- 1027
	end)) -- 1020
end -- 1020
_module_0["downloadFile"] = downloadFile -- 1020
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1093
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1093
	label.alignment = "Left" -- 1094
	label.textWidth = width - fontSize -- 1095
	label.text = err -- 1096
	return label -- 1093
end -- 1093
enterEntryAsync = function(entry) -- 1035
	allEntries.runId = allEntries.runId + 1 -- 1036
	local launchRunId = allEntries.runId -- 1037
	isInEntry = false -- 1038
	App.idled = false -- 1039
	emit(Profiler.EventName, "ClearLoader") -- 1040
	currentEntry = entry -- 1041
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1042
	sleep() -- 1043
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1044
		return false, "superseded" -- 1044
	end -- 1044
	local success, failure = xpcall(function() -- 1045
		if workDir == nil then -- 1046
			workDir = entry.projectPath or Path:getPath(file) -- 1046
		end -- 1046
		if entry.needsBuild then -- 1047
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1048
			file, workDir, kind = project.file, project.root, project.kind -- 1049
		end -- 1047
		local _list_0 = GetProjectSearchPaths(workDir) -- 1050
		for _index_0 = 1, #_list_0 do -- 1050
			local directory = _list_0[_index_0] -- 1050
			Content:insertSearchPath(1, directory) -- 1051
		end -- 1050
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1052
			local ok, message = Director:runProjectGame(file) -- 1053
			if not ok then -- 1054
				error(message or "Could not start the project.") -- 1054
			end -- 1054
		else -- 1056
			local result -- 1056
			if kind and Path:getExt(file) == "yue" then -- 1056
				result = dofile(file) -- 1057
			else -- 1059
				result = require(file) -- 1059
			end -- 1056
			if "function" == type(result) then -- 1060
				result(entry.argument) -- 1060
			end -- 1060
		end -- 1052
		return nil -- 1061
	end, function(msg) -- 1061
		return debug.traceback(msg) -- 1063
	end) -- 1045
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1064
		return false, "superseded" -- 1064
	end -- 1064
	if not success then -- 1065
		local err = failure -- 1066
		Log("Error", err) -- 1067
		allClear() -- 1068
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1069
		local viewWidth, viewHeight -- 1070
		do -- 1070
			local _obj_0 = View.size -- 1070
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1070
		end -- 1070
		local width, height = viewWidth - 20, viewHeight - 20 -- 1071
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1072
		Director.ui:addChild((function() -- 1073
			local root = AlignNode() -- 1073
			do -- 1074
				local _obj_0 = App.bufferSize -- 1074
				width, height = _obj_0.width, _obj_0.height -- 1074
			end -- 1074
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1075
			root:onAppChange(function(settingName) -- 1076
				if settingName == "Size" then -- 1076
					do -- 1077
						local _obj_0 = App.bufferSize -- 1077
						width, height = _obj_0.width, _obj_0.height -- 1077
					end -- 1077
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1078
				end -- 1076
			end) -- 1076
			root:addChild((function() -- 1079
				local _with_0 = ScrollArea({ -- 1080
					width = width, -- 1080
					height = height, -- 1081
					paddingX = 0, -- 1082
					paddingY = 50, -- 1083
					viewWidth = height, -- 1084
					viewHeight = height -- 1085
				}) -- 1079
				root:onAlignLayout(function(w, h) -- 1087
					_with_0.position = Vec2(w / 2, h / 2) -- 1088
					w = w - 20 -- 1089
					h = h - 20 -- 1090
					_with_0.view.children.first.textWidth = w - fontSize -- 1091
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1092
				end) -- 1087
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1093
				return _with_0 -- 1079
			end)()) -- 1079
			return root -- 1073
		end)()) -- 1073
	end -- 1065
	return success, failure -- 1097
end -- 1035
_module_0["enterEntryAsync"] = enterEntryAsync -- 1035
local enterDemoEntry -- 1099
enterDemoEntry = function(entry) -- 1099
	return thread(function() -- 1099
		return enterEntryAsync(entry) -- 1099
	end) -- 1099
end -- 1099
local reloadCurrentEntry -- 1101
reloadCurrentEntry = function() -- 1101
	if currentEntry then -- 1102
		allClear() -- 1103
		return enterDemoEntry(currentEntry) -- 1104
	end -- 1102
end -- 1101
Director.clearColor = Color(0xff1a1a1a) -- 1106
local descColor = Color(0xffa1a1a1) -- 1107
local extraOperations -- 1110
do -- 1110
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1111
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1112
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1113
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1114
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1115
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1116
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1117
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1118
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1119
	local ossLicenses = nil -- 1120
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1121
	local workspaceState = { -- 1122
		failedSetFolder = false, -- 1122
		copyPathFeedbackUntil = 0 -- 1122
	} -- 1122
	local statusFlags = { -- 1123
		"NoResize", -- 1123
		"NoMove", -- 1123
		"NoCollapse", -- 1123
		"AlwaysAutoResize", -- 1123
		"NoSavedSettings" -- 1123
	} -- 1123
	extraOperations = function() -- 1130
		local zh = useChinese -- 1131
		if isDesktop then -- 1132
			local alwaysOnTop = config.alwaysOnTop -- 1133
			do -- 1134
				local changed -- 1134
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1134
				if changed then -- 1134
					App.alwaysOnTop = alwaysOnTop -- 1135
					config.alwaysOnTop = alwaysOnTop -- 1136
				end -- 1134
			end -- 1134
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1137
			do -- 1138
				local changed -- 1138
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1138
				if changed then -- 1138
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1139
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1140
				end -- 1138
			end -- 1138
			SameLine() -- 1141
			TextColored(descColor, "(?)") -- 1142
			if IsItemHovered() then -- 1143
				BeginTooltip(function() -- 1144
					return PushTextWrapPos(360, function() -- 1145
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1146
					end) -- 1145
				end) -- 1144
			end -- 1143
		end -- 1132
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1161
		do -- 1165
			local changed -- 1165
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1165
			if changed then -- 1165
				config.showPreview = showPreview -- 1166
				updateEntries() -- 1167
				if not showPreview then -- 1168
					thread(function() -- 1169
						collectgarbage() -- 1170
						return Cache:removeUnused("Texture") -- 1171
					end) -- 1169
				end -- 1168
			end -- 1165
		end -- 1165
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1172
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1173
			if changed then -- 1173
				config.webIDEEnabled = webIDEEnabled -- 1174
				App.webIDEEnabled = webIDEEnabled -- 1175
			end -- 1173
		end -- 1172
		do -- 1176
			local themeColor = App.themeColor -- 1177
			local writablePath = config.writablePath -- 1178
			SeparatorText(zh and "工作目录" or "Workspace") -- 1179
			PushTextWrapPos(400, function() -- 1180
				return TextColored(themeColor, writablePath) -- 1181
			end) -- 1180
			if not isDesktop then -- 1182
				goto skipSetting -- 1182
			end -- 1182
			if Button(zh and "复制路径" or "Copy Path") then -- 1183
				App:setClipboardText(writablePath) -- 1184
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1185
			end -- 1183
			SameLine() -- 1186
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1187
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1188
					workspaceState.missingWorkspace = nil -- 1189
					if App.platform == "Windows" then -- 1190
						App:openURL(writablePath) -- 1191
					else -- 1193
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1193
							return string.format("%%%02X", char:byte()) -- 1193
						end) -- 1193
						App:openURL("file://" .. encodedPath) -- 1194
					end -- 1190
				else -- 1196
					workspaceState.missingWorkspace = writablePath -- 1196
				end -- 1188
			end -- 1187
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1197
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1198
			end -- 1197
			if workspaceState.missingWorkspace ~= writablePath then -- 1199
				workspaceState.missingWorkspace = nil -- 1199
			end -- 1199
			if workspaceState.missingWorkspace then -- 1200
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1201
			end -- 1200
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1202
			if Button(zh and "改变目录" or "Set Folder") then -- 1203
				chooseWorkspace(function(result) -- 1204
					if result.code == "INVALID_WORKSPACE" then -- 1205
						workspaceState.failedSetFolder = true -- 1205
					end -- 1205
				end) -- 1204
			end -- 1203
			if workspaceState.failedSetFolder then -- 1206
				workspaceState.failedSetFolder = false -- 1207
				OpenPopup(popupName) -- 1208
			end -- 1206
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1209
			BeginPopupModal(popupName, statusFlags, function() -- 1210
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1211
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1212
					return CloseCurrentPopup() -- 1213
				end -- 1212
			end) -- 1210
			SameLine() -- 1214
			if Button(zh and "使用默认" or "Use Default") then -- 1215
				setWorkspace(Content.appPath) -- 1216
			end -- 1215
			Separator() -- 1217
			::skipSetting:: -- 1218
		end -- 1176
		renderAgentStorage(zh) -- 1219
		if isOSSLicenseExist then -- 1220
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1221
				if not ossLicenses then -- 1222
					local licenseText = Content:load("LICENSES") -- 1223
					if licenseText then -- 1223
						local GSplit -- 1224
						do -- 1224
							local _obj_0 = require("Utils") -- 1224
							GSplit = _obj_0.GSplit -- 1224
						end -- 1224
						ossLicenses = { } -- 1225
						licenseText = licenseText:gsub("\r\n", "\n") -- 1226
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1227
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1228
							if name then -- 1228
								ossLicenses[#ossLicenses + 1] = { -- 1229
									name, -- 1229
									text -- 1229
								} -- 1229
							end -- 1228
						end -- 1227
					end -- 1223
				end -- 1222
				if ossLicenses then -- 1230
					OpenPopup(ossLicensePopup) -- 1230
				end -- 1230
			end -- 1221
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1231
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1232
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1233
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1234
				return BeginPopupModal(ossLicensePopup, true, { -- 1237
					"NoSavedSettings" -- 1237
				}, function() -- 1238
					for _index_0 = 1, #ossLicenses do -- 1239
						local _des_0 = ossLicenses[_index_0] -- 1239
						local firstLine, text = _des_0[1], _des_0[2] -- 1239
						local name, license = firstLine:match("(.+): (.+)") -- 1241
						if name then -- 1241
							TextColored(themeColor, name) -- 1242
							SameLine() -- 1243
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1244
								return TextWrapped(text) -- 1244
							end) -- 1244
						end -- 1241
					end -- 1239
				end) -- 1234
			end) -- 1234
		end -- 1220
		if not App.debugging then -- 1247
			return -- 1247
		end -- 1247
		return TreeNode(zh and "开发操作" or "Development", function() -- 1248
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1249
				OpenPopup("build") -- 1249
			end -- 1249
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1250
				return BeginPopup("build", function() -- 1250
					if Selectable(zh and "编译" or "Compile") then -- 1251
						doCompile(false) -- 1251
					end -- 1251
					Separator() -- 1252
					if Selectable(zh and "压缩" or "Minify") then -- 1253
						doCompile(true) -- 1253
					end -- 1253
					Separator() -- 1254
					if Selectable(zh and "清理" or "Clean") then -- 1255
						return doClean() -- 1255
					end -- 1255
				end) -- 1250
			end) -- 1250
			if isInEntry then -- 1256
				if waitForWebStart then -- 1257
					BeginDisabled(function() -- 1258
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1258
					end) -- 1258
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1259
					reloadDevEntry() -- 1260
				end -- 1257
			end -- 1256
			do -- 1261
				local changed -- 1261
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1261
				if changed then -- 1261
					View.scale = scaleContent and screenScale or 1 -- 1262
				end -- 1261
			end -- 1261
			do -- 1263
				local changed -- 1263
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1263
				if changed then -- 1263
					config.engineDev = engineDev -- 1264
				end -- 1263
			end -- 1263
			do -- 1265
				local changed -- 1265
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1265
				if changed then -- 1265
					config.webIDETourCompleted = webIDETourCompleted -- 1266
				end -- 1265
			end -- 1265
			if testingThread then -- 1267
				return BeginDisabled(function() -- 1268
					return Button(zh and "开始自动测试" or "Test automatically") -- 1268
				end) -- 1268
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1269
				testingThread = thread(function() -- 1270
					local _ <close> = setmetatable({ }, { -- 1271
						__close = function() -- 1271
							allClear() -- 1272
							testingThread = nil -- 1273
							isInEntry = true -- 1274
							currentEntry = nil -- 1275
							return print("Testing done!") -- 1276
						end -- 1271
					}) -- 1271
					for _, entry in ipairs(allEntries) do -- 1277
						allClear() -- 1278
						print("Start " .. tostring(entry.entryName)) -- 1279
						enterDemoEntry(entry) -- 1280
						sleep(2) -- 1281
						print("Stop " .. tostring(entry.entryName)) -- 1282
					end -- 1277
				end) -- 1270
			end -- 1267
		end) -- 1248
	end -- 1130
end -- 1110
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1284
local iconTex = nil -- 1285
Director.systemScheduler:schedule(once(function() -- 1286
	if Cache:loadAsync(icon) then -- 1286
		iconTex = Texture2D(icon) -- 1286
	end -- 1286
end)) -- 1286
local webStatus = nil -- 1288
local urlClicked = nil -- 1289
local authCode = string.format("%06d", math.random(0, 999999)) -- 1291
local authCodeExpiresAt = os.time() + 30.0 -- 1293
local invalidateAuthCode -- 1294
invalidateAuthCode = function() -- 1294
	authCode = string.format("%06d", math.random(0, 999999)) -- 1295
	authCodeExpiresAt = os.time() + 30.0 -- 1296
end -- 1294
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1294
local getAuthCode -- 1297
getAuthCode = function() -- 1297
	if os.time() >= authCodeExpiresAt then -- 1298
		invalidateAuthCode() -- 1298
	end -- 1298
	return authCode -- 1299
end -- 1297
_module_0["getAuthCode"] = getAuthCode -- 1297
local AuthSession -- 1301
do -- 1301
	local pending = nil -- 1302
	local session = nil -- 1303
	AuthSession = { -- 1305
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1305
			pending = { -- 1307
				sessionId = sessionId, -- 1307
				confirmCode = confirmCode, -- 1308
				expiresAt = expiresAt, -- 1309
				ttl = ttl, -- 1310
				approved = false -- 1311
			} -- 1306
		end, -- 1305
		getPending = function() -- 1313
			return pending -- 1313
		end, -- 1313
		approvePending = function(sessionId) -- 1315
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1316
				pending.approved = true -- 1317
				return true -- 1318
			end -- 1316
			return false -- 1319
		end, -- 1315
		clearPending = function() -- 1321
			pending = nil -- 1321
		end, -- 1321
		setSession = function(sessionId, sessionSecret) -- 1323
			session = { -- 1325
				sessionId = sessionId, -- 1325
				sessionSecret = sessionSecret -- 1326
			} -- 1324
		end, -- 1323
		getSession = function() -- 1328
			return session -- 1328
		end -- 1328
	} -- 1304
end -- 1301
_module_0["AuthSession"] = AuthSession -- 1301
local transparant = Color(0x0) -- 1331
local windowFlags = { -- 1332
	"NoTitleBar", -- 1332
	"NoResize", -- 1332
	"NoMove", -- 1332
	"NoCollapse", -- 1332
	"NoSavedSettings", -- 1332
	"NoFocusOnAppearing", -- 1332
	"NoBringToFrontOnFocus" -- 1332
} -- 1332
local statusFlags = { -- 1341
	"NoTitleBar", -- 1341
	"NoResize", -- 1341
	"NoMove", -- 1341
	"NoCollapse", -- 1341
	"AlwaysAutoResize", -- 1341
	"NoSavedSettings" -- 1341
} -- 1341
local displayWindowFlags = { -- 1349
	"NoDecoration", -- 1349
	"NoSavedSettings", -- 1349
	"NoMove", -- 1349
	"NoScrollWithMouse", -- 1349
	"AlwaysAutoResize", -- 1349
	"NoFocusOnAppearing" -- 1349
} -- 1349
local shutdownEngine -- 1357
shutdownEngine = function() -- 1357
	allClear() -- 1358
	App.devMode = false -- 1359
	return App:shutdown() -- 1360
end -- 1357
local _anon_func_3 = function(allEntries, currentIndex) -- 1421
	if currentIndex > 1 then -- 1421
		return allEntries[currentIndex - 1] -- 1422
	else -- 1424
		return allEntries[#allEntries] -- 1424
	end -- 1421
end -- 1421
local _anon_func_4 = function(allEntries, currentIndex) -- 1428
	if currentIndex < #allEntries then -- 1428
		return allEntries[currentIndex + 1] -- 1429
	else -- 1431
		return allEntries[1] -- 1431
	end -- 1428
end -- 1428
local _anon_func_5 = function(allEntries) -- 1471
	local _val_0 = allEntries.urlHandlerState -- 1471
	return "other" == _val_0 or "error" == _val_0 -- 1471
end -- 1471
do -- 1363
	local gamepadInputWindowFlags = { -- 1364
		"NoDecoration", -- 1364
		"NoSavedSettings", -- 1364
		"NoMove", -- 1364
		"NoScrollbar", -- 1364
		"NoScrollWithMouse", -- 1364
		"NoFocusOnAppearing", -- 1364
		"NoBringToFrontOnFocus" -- 1364
	} -- 1364
	local initFooter = true -- 1373
	local gamepadInputFocused = false -- 1374
	footerWindow = threadLoop(function() -- 1375
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1376
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1377
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1378
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1379
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1380
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1381
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1382
		if mobileMode then -- 1383
			return -- 1383
		end -- 1383
		local zh = useChinese -- 1384
		if HttpServer.wsConnectionCount > 0 then -- 1385
			return -- 1386
		end -- 1385
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1387
			if App.platform == "Emscripten" then -- 1388
				stop() -- 1390
			else -- 1392
				shutdownEngine() -- 1392
			end -- 1388
		end -- 1387
		do -- 1393
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1394
			if ctrl and Keyboard:isKeyDown("Q") then -- 1395
				stop() -- 1396
			end -- 1395
			if ctrl and Keyboard:isKeyDown("Z") then -- 1397
				reloadCurrentEntry() -- 1398
			end -- 1397
			if ctrl and Keyboard:isKeyDown(",") then -- 1399
				if showFooter then -- 1400
					showStats = not showStats -- 1400
				else -- 1400
					showStats = true -- 1400
				end -- 1400
				showFooter = true -- 1401
				config.showFooter = showFooter -- 1402
				config.showStats = showStats -- 1403
			end -- 1399
			if ctrl and Keyboard:isKeyDown(".") then -- 1404
				if showFooter then -- 1405
					showConsole = not showConsole -- 1405
				else -- 1405
					showConsole = true -- 1405
				end -- 1405
				showFooter = true -- 1406
				config.showFooter = showFooter -- 1407
				config.showConsole = showConsole -- 1408
			end -- 1404
			if ctrl and Keyboard:isKeyDown("/") then -- 1409
				showFooter = not showFooter -- 1410
				config.showFooter = showFooter -- 1411
			end -- 1409
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1412
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1413
			local currentIndex = nil -- 1414
			for i, entry in ipairs(allEntries) do -- 1415
				if currentEntry == entry then -- 1416
					currentIndex = i -- 1417
				end -- 1416
			end -- 1415
			if left then -- 1418
				allClear() -- 1419
				if currentIndex == nil then -- 1420
					currentIndex = #allEntries + 1 -- 1420
				end -- 1420
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1421
			end -- 1418
			if right then -- 1425
				allClear() -- 1426
				if currentIndex == nil then -- 1427
					currentIndex = 0 -- 1427
				end -- 1427
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1428
			end -- 1425
		end -- 1393
		if not showEntry then -- 1432
			return -- 1432
		end -- 1432
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1434
			reloadDevEntry() -- 1438
		end -- 1434
		if initFooter then -- 1439
			initFooter = false -- 1440
		end -- 1439
		local width, height -- 1442
		do -- 1442
			local _obj_0 = App.visualSize -- 1442
			width, height = _obj_0.width, _obj_0.height -- 1442
		end -- 1442
		if isInEntry then -- 1443
			gamepadInputFocused = false -- 1444
		else -- 1446
			SetNextWindowBgAlpha(0.0) -- 1446
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1447
			SetNextWindowPos(Vec2.zero, "Always") -- 1448
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1449
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1450
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1451
						if not gamepadInputFocused then -- 1452
							SetWindowFocus("DoraGamepadInput") -- 1453
							gamepadInputFocused = true -- 1454
						end -- 1452
					end) -- 1451
				end) -- 1450
			end) -- 1449
		end -- 1443
		if isInEntry or showFooter then -- 1456
			SetNextWindowSize(Vec2(width, 50)) -- 1457
			SetNextWindowPos(Vec2(0, height - 50)) -- 1458
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1459
				return PushStyleVar("WindowRounding", 0, function() -- 1460
					return Begin("Footer", windowFlags, function() -- 1461
						Separator() -- 1462
						if iconTex then -- 1463
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1464
								showStats = not showStats -- 1465
								config.showStats = showStats -- 1466
							end -- 1464
							SameLine() -- 1467
						end -- 1463
						if Button(">_", Vec2(30, 30)) then -- 1468
							showConsole = not showConsole -- 1469
							config.showConsole = showConsole -- 1470
						end -- 1468
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1471
							SameLine() -- 1472
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1473
								emit("AppURLHandler", "register") -- 1474
							end -- 1473
						end -- 1471
						if isInEntry and updateState.available then -- 1475
							SameLine() -- 1476
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1477
								allClear() -- 1478
								enterDemoEntry({ -- 1480
									entryName = "SelfUpdater", -- 1480
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1481
								}) -- 1479
							end -- 1477
						end -- 1475
						if not isInEntry then -- 1482
							SameLine() -- 1483
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1484
							local currentIndex = nil -- 1485
							for i, entry in ipairs(allEntries) do -- 1486
								if currentEntry == entry then -- 1487
									currentIndex = i -- 1488
								end -- 1487
							end -- 1486
							if currentIndex then -- 1489
								if currentIndex > 1 then -- 1490
									SameLine() -- 1491
									if Button("<<", Vec2(30, 30)) then -- 1492
										allClear() -- 1493
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1494
									end -- 1492
								end -- 1490
								if currentIndex < #allEntries then -- 1495
									SameLine() -- 1496
									if Button(">>", Vec2(30, 30)) then -- 1497
										allClear() -- 1498
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1499
									end -- 1497
								end -- 1495
							end -- 1489
							SameLine() -- 1500
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1501
								reloadCurrentEntry() -- 1502
							end -- 1501
							if back then -- 1503
								allClear() -- 1504
								isInEntry = true -- 1505
								currentEntry = nil -- 1506
							end -- 1503
						end -- 1482
					end) -- 1461
				end) -- 1460
			end) -- 1459
		end -- 1456
		if isInEntry then -- 1508
			local showURL = true -- 1509
			local webIDEWidth -- 1510
			do -- 1510
				local base -- 1511
				if updateState.available then -- 1511
					base = 460 -- 1511
				else -- 1511
					base = 360 -- 1511
				end -- 1511
				local extra = 35 -- 1512
				webIDEWidth = base + extra -- 1513
			end -- 1510
			if width < webIDEWidth then -- 1514
				showURL = false -- 1514
			end -- 1514
			SetNextWindowBgAlpha(0.0) -- 1515
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1516
			Begin("Web IDE", displayWindowFlags, function() -- 1517
				local pending = AuthSession.getPending() -- 1518
				if pending and os.time() >= pending.expiresAt then -- 1519
					pending = nil -- 1519
				end -- 1519
				local hovered = false -- 1520
				if not pending and showURL then -- 1521
					do -- 1522
						local url -- 1522
						if webStatus ~= nil then -- 1522
							url = webStatus.url -- 1522
						end -- 1522
						if url then -- 1522
							if isDesktop and not config.fullScreen then -- 1523
								if urlClicked then -- 1524
									BeginDisabled(function() -- 1525
										return Button(url) -- 1525
									end) -- 1525
								elseif Button(url) then -- 1526
									urlClicked = once(function() -- 1527
										return sleep(5) -- 1527
									end) -- 1527
									App:openURL("http://localhost:8866") -- 1528
								end -- 1524
							else -- 1530
								TextColored(descColor, url) -- 1530
							end -- 1523
						else -- 1532
							TextColored(descColor, zh and '不可用' or 'not available') -- 1532
						end -- 1522
					end -- 1522
					hovered = IsItemHovered() -- 1533
				else -- 1535
					TextColored(descColor, "(?)") -- 1535
					hovered = IsItemHovered() -- 1536
				end -- 1521
				SameLine() -- 1537
				local themeColor = App.themeColor -- 1538
				if pending then -- 1539
					if not pending.approved then -- 1540
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1541
						local ttl = pending.ttl or 1 -- 1542
						PushStyleColor("Text", themeColor, function() -- 1543
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1544
							hovered = hovered or IsItemHovered() -- 1545
						end) -- 1543
						SameLine() -- 1546
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1547
							AuthSession.approvePending(pending.sessionId) -- 1548
						end -- 1547
						if hovered then -- 1549
							return BeginTooltip(function() -- 1550
								return PushTextWrapPos(280, function() -- 1551
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1552
								end) -- 1551
							end) -- 1550
						end -- 1549
					end -- 1540
				else -- 1554
					PushStyleColor("Text", themeColor, function() -- 1554
						local code = getAuthCode() -- 1555
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1556
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1557
						hovered = hovered or IsItemHovered() -- 1558
					end) -- 1554
					if hovered then -- 1559
						return BeginTooltip(function() -- 1560
							return PushTextWrapPos(280, function() -- 1561
								local url -- 1562
								if webStatus ~= nil then -- 1562
									url = webStatus.url -- 1562
								end -- 1562
								if url then -- 1562
									local address -- 1563
									if showURL then -- 1563
										address = "Web IDE" -- 1563
									else -- 1563
										address = url -- 1563
									end -- 1563
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1564
								else -- 1566
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1566
								end -- 1562
							end) -- 1561
						end) -- 1560
					end -- 1559
				end -- 1539
			end) -- 1517
		end -- 1508
		if not isInEntry then -- 1567
			SetNextWindowSize(Vec2(50, 50)) -- 1568
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1569
			PushStyleColor("WindowBg", transparant, function() -- 1570
				return Begin("Show", displayWindowFlags, function() -- 1570
					if width >= 370 then -- 1571
						local changed -- 1572
						changed, showFooter = Checkbox("##dev", showFooter) -- 1572
						if changed then -- 1572
							config.showFooter = showFooter -- 1573
						end -- 1572
					end -- 1571
				end) -- 1570
			end) -- 1570
		end -- 1567
		if isInEntry or showFooter then -- 1575
			if showStats then -- 1576
				PushStyleVar("WindowRounding", 0, function() -- 1577
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1578
					SetNextWindowSize(Vec2(0, height - 50)) -- 1579
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1580
					config.showStats = showStats -- 1581
				end) -- 1577
			end -- 1576
			if showConsole then -- 1582
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1583
				return PushStyleVar("WindowRounding", 6, function() -- 1584
					return ShowConsole() -- 1585
				end) -- 1584
			end -- 1582
		end -- 1575
	end) -- 1375
end -- 1363
do -- 1588
	local MaxWidth <const> = 960 -- 1589
	local checkIdle -- 1594
	if (function() -- 1594
		local _val_0 = App.platform -- 1594
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1594
	end)() then -- 1594
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1595
		checkIdle = function() -- 1596
			local now = App.runningTime -- 1597
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1598
			local pending = AuthSession.getPending() -- 1599
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1600
				lastInput = now -- 1604
			end -- 1600
			lastPos, lastScroll = pos, scroll -- 1605
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1606
				return emit("AppWebIDEIdle") -- 1607
			end -- 1606
		end -- 1596
	end -- 1594
	local toolOpen = false -- 1609
	local filterText = nil -- 1610
	allEntries.anyEntryMatched = false -- 1611
	allEntries.match = function(name) -- 1612
		local res = not filterText or name:lower():match(filterText) -- 1613
		if res then -- 1614
			allEntries.anyEntryMatched = true -- 1614
		end -- 1614
		return res -- 1615
	end -- 1612
	allEntries.thinSep = function() -- 1617
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1617
			return ImGui.SeparatorText("") -- 1617
		end) -- 1617
	end -- 1617
	entryWindow = threadLoop(function() -- 1619
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1620
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1621
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1622
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1623
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1624
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1625
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1626
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1627
		local connected = syncWebIDEControl() -- 1628
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1630
			if not allEntries.pendingPackagePath then -- 1631
				local path = App:takeReceivedFile() -- 1632
				if path ~= "" then -- 1633
					allEntries.pendingPackagePath = path -- 1633
				end -- 1633
			end -- 1631
			if allEntries.pendingPackagePath then -- 1634
				allEntries.mobileControl.pendingUIMode = true -- 1634
			end -- 1634
		end -- 1630
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1636
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1637
			allEntries.mobileControl.pendingUIMode = nil -- 1638
			applyUIMode(nextMode) -- 1639
		end -- 1636
		if mobileMode and not connected then -- 1640
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1641
				local _list_0 = getMobileFeedEntries() -- 1642
				for _index_0 = 1, #_list_0 do -- 1642
					local entry = _list_0[_index_0] -- 1642
					if entry.fileName == allEntries.importFocusedFile then -- 1643
						feedHost:emit("RestoreFeedEntry", entry) -- 1644
						allEntries.importReveal = false -- 1645
						break -- 1646
					end -- 1643
				end -- 1642
			end -- 1641
			if isInEntry and not feedHost then -- 1647
				applyUIMode(true) -- 1647
			end -- 1647
			return -- 1648
		end -- 1640
		if App.fpsLimited ~= config.fpsLimited then -- 1649
			config.fpsLimited = App.fpsLimited -- 1650
		end -- 1649
		if App.targetFPS ~= config.targetFPS then -- 1651
			config.targetFPS = App.targetFPS -- 1652
		end -- 1651
		if View.vsync ~= config.vsync then -- 1653
			config.vsync = View.vsync -- 1654
		end -- 1653
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1655
			config.fixedFPS = Director.scheduler.fixedFPS -- 1656
		end -- 1655
		if Director.profilerSending ~= config.webProfiler then -- 1657
			config.webProfiler = Director.profilerSending -- 1658
		end -- 1657
		if urlClicked then -- 1659
			local _, result = coroutine.resume(urlClicked) -- 1660
			if result then -- 1661
				coroutine.close(urlClicked) -- 1662
				urlClicked = nil -- 1663
			end -- 1661
		end -- 1659
		if not isInEntry then -- 1664
			return -- 1664
		end -- 1664
		local zh = useChinese -- 1665
		local themeColor = App.themeColor -- 1666
		if connected then -- 1667
			if checkIdle then -- 1668
				emit("AppWebIDEIdle") -- 1668
			end -- 1668
			local width, height -- 1669
			do -- 1669
				local _obj_0 = App.visualSize -- 1669
				width, height = _obj_0.width, _obj_0.height -- 1669
			end -- 1669
			SetNextWindowBgAlpha(0.5) -- 1670
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1671
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1672
				Separator() -- 1673
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1674
				if iconTex then -- 1675
					Image(icon, Vec2(24, 24)) -- 1676
					SameLine() -- 1677
				end -- 1675
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1678
				TextColored(descColor, slogon) -- 1679
				return Separator() -- 1680
			end) -- 1672
			return -- 1681
		end -- 1667
		if not showEntry then -- 1682
			return -- 1682
		end -- 1682
		local fullWidth, height -- 1683
		do -- 1683
			local _obj_0 = App.visualSize -- 1683
			fullWidth, height = _obj_0.width, _obj_0.height -- 1683
		end -- 1683
		local width = math.min(MaxWidth, fullWidth) -- 1684
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1685
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1686
		SetNextWindowPos(Vec2.zero) -- 1687
		SetNextWindowBgAlpha(0) -- 1688
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1689
		do -- 1690
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1691
				return Begin("Dora Dev", windowFlags, function() -- 1692
					Dummy(Vec2(fullWidth - 20, 0)) -- 1693
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1694
					SameLine() -- 1695
					if Button(zh and "Go 模式" or "Go Mode") then -- 1696
						setUIMode("mobile") -- 1697
					end -- 1696
					if fullWidth >= 540 then -- 1698
						SameLine() -- 1699
						Dummy(Vec2(fullWidth - 540, 0)) -- 1700
						SameLine() -- 1701
						SetNextItemWidth(zh and -95 or -140) -- 1702
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1703
							"AutoSelectAll" -- 1703
						}) then -- 1703
							config.filter = filterBuf.text -- 1704
							allEntries.importFocusedFile = nil -- 1705
							allEntries.importReveal = false -- 1706
						end -- 1703
						SameLine() -- 1707
						if Button(zh and '下载' or 'Download') then -- 1708
							ImGui.OpenPopup("project-download") -- 1708
						end -- 1708
						ImGui.BeginPopup("project-download", function() -- 1709
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1710
								emit("RepositoryImport", nil) -- 1711
							end -- 1710
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1712
								allClear() -- 1713
								return enterDemoEntry({ -- 1715
									entryName = "ResourceDownloader", -- 1715
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1716
								}) -- 1714
							end -- 1712
						end) -- 1709
					end -- 1698
					return Separator() -- 1717
				end) -- 1692
			end) -- 1691
		end -- 1690
		allEntries.anyEntryMatched = false -- 1719
		SetNextWindowPos(Vec2(0, 50)) -- 1720
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1721
		local scrollbarSize <const> = 25 -- 1723
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1724
		do -- 1725
			return PushStyleColor("WindowBg", transparant, function() -- 1726
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1727
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1728
						return PushStyleVar("Alpha", 1, function() -- 1729
							return Begin("Content", windowFlags, function() -- 1730
								local DemoViewWidth <const> = 220 -- 1731
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1732
								if filterText then -- 1733
									filterText = filterText:lower() -- 1733
								end -- 1733
								if App.platform == "Emscripten" then -- 1734
									Dora.globals.webProjects.draw(zh, themeColor) -- 1735
									allEntries.anyEntryMatched = true -- 1736
								end -- 1734
								if #gamesInDev > 0 then -- 1737
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1738
									Columns(columns, false) -- 1739
									local realViewWidth = GetColumnWidth() - 50 -- 1740
									for _index_0 = 1, #gamesInDev do -- 1741
										local game = gamesInDev[_index_0] -- 1741
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1742
										local displayName = getEntryTitle(game) -- 1750
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1751
											allEntries.anyEntryMatched = true -- 1752
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1753
											SameLine() -- 1754
											if allEntries.importFocusedFile == fileName then -- 1755
												PushStyleColor("Text", themeColor, function() -- 1756
													return TextWrapped(displayName) -- 1756
												end) -- 1756
											else -- 1758
												TextWrapped(displayName) -- 1758
											end -- 1755
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1759
												ImGui.SetScrollHereY(0.5) -- 1760
												allEntries.importReveal = false -- 1761
											end -- 1759
											if columns > 1 then -- 1762
												if bannerFile and bannerTex then -- 1763
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1764
													local displayWidth <const> = realViewWidth -- 1765
													texHeight = displayWidth * texHeight / texWidth -- 1766
													texWidth = displayWidth -- 1767
													Dummy(Vec2.zero) -- 1768
													SameLine() -- 1769
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1770
												end -- 1763
											else -- 1772
												if bannerFile and bannerTex then -- 1772
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1773
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1774
													local sizing = 0.8 -- 1775
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1776
													texWidth = displayWidth * sizing -- 1777
													if texWidth > 500 then -- 1778
														sizing = 0.6 -- 1779
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1780
														texWidth = displayWidth * sizing -- 1781
													end -- 1778
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1782
													Dummy(Vec2(padding, 0)) -- 1783
													SameLine() -- 1784
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1785
												end -- 1772
											end -- 1762
											if game.needsBuild then -- 1786
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1787
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1788
												enterDemoEntry(game) -- 1789
											end -- 1786
											if #tests == 0 and #examples == 0 then -- 1790
												allEntries.thinSep() -- 1791
											end -- 1790
											NextColumn() -- 1792
										end -- 1751
										local showSep = false -- 1793
										if #examples > 0 then -- 1794
											local showExample = false -- 1795
											for _index_1 = 1, #examples do -- 1796
												local _des_0 = examples[_index_1] -- 1796
												local entryName = _des_0.entryName -- 1796
												if allEntries.match(entryName) then -- 1797
													showExample = true -- 1797
													break -- 1797
												end -- 1797
											end -- 1796
											if showExample then -- 1798
												showSep = true -- 1799
												Columns(1, false) -- 1800
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1801
												SameLine() -- 1802
												local opened -- 1803
												if (filterText ~= nil) then -- 1803
													opened = showExample -- 1803
												else -- 1803
													opened = false -- 1803
												end -- 1803
												if game.exampleOpen == nil then -- 1804
													game.exampleOpen = opened -- 1804
												end -- 1804
												SetNextItemOpen(game.exampleOpen) -- 1805
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1806
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1807
														Columns(maxColumns, false) -- 1808
														for _index_1 = 1, #examples do -- 1809
															local example = examples[_index_1] -- 1809
															local entryName = example.entryName -- 1810
															if not allEntries.match(entryName) then -- 1811
																goto _continue_0 -- 1811
															end -- 1811
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1812
																if Button(entryName, Vec2(-1, 40)) then -- 1813
																	enterDemoEntry(example) -- 1814
																end -- 1813
																return NextColumn() -- 1815
															end) -- 1812
															opened = true -- 1816
															::_continue_0:: -- 1810
														end -- 1809
													end) -- 1807
												end) -- 1806
												game.exampleOpen = opened -- 1817
											end -- 1798
										end -- 1794
										if #tests > 0 then -- 1818
											local showTest = false -- 1819
											for _index_1 = 1, #tests do -- 1820
												local _des_0 = tests[_index_1] -- 1820
												local entryName = _des_0.entryName -- 1820
												if allEntries.match(entryName) then -- 1821
													showTest = true -- 1821
													break -- 1821
												end -- 1821
											end -- 1820
											if showTest then -- 1822
												showSep = true -- 1823
												Columns(1, false) -- 1824
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1825
												SameLine() -- 1826
												local opened -- 1827
												if (filterText ~= nil) then -- 1827
													opened = showTest -- 1827
												else -- 1827
													opened = false -- 1827
												end -- 1827
												if game.testOpen == nil then -- 1828
													game.testOpen = opened -- 1828
												end -- 1828
												SetNextItemOpen(game.testOpen) -- 1829
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1830
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1831
														Columns(maxColumns, false) -- 1832
														for _index_1 = 1, #tests do -- 1833
															local test = tests[_index_1] -- 1833
															local entryName = test.entryName -- 1834
															if not allEntries.match(entryName) then -- 1835
																goto _continue_0 -- 1835
															end -- 1835
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1836
																if Button(entryName, Vec2(-1, 40)) then -- 1837
																	enterDemoEntry(test) -- 1838
																end -- 1837
																return NextColumn() -- 1839
															end) -- 1836
															opened = true -- 1840
															::_continue_0:: -- 1834
														end -- 1833
													end) -- 1831
												end) -- 1830
												game.testOpen = opened -- 1841
											end -- 1822
										end -- 1818
										if showSep then -- 1842
											Columns(1, false) -- 1843
											allEntries.thinSep() -- 1844
											Columns(columns, false) -- 1845
										end -- 1842
									end -- 1741
								end -- 1737
								if #doraTools > 0 then -- 1846
									local showTool = false -- 1847
									for _index_0 = 1, #doraTools do -- 1848
										local tool = doraTools[_index_0] -- 1848
										local displayName = getEntryTitle(tool) -- 1849
										if allEntries.match(displayName) then -- 1850
											showTool = true -- 1850
											break -- 1850
										end -- 1850
									end -- 1848
									if not showTool then -- 1851
										goto endEntry -- 1851
									end -- 1851
									Columns(1, false) -- 1852
									TextColored(themeColor, "Dora SSR:") -- 1853
									SameLine() -- 1854
									Text(zh and "开发支持" or "Development Support") -- 1855
									Separator() -- 1856
									if #doraTools > 0 then -- 1857
										local opened -- 1858
										if (filterText ~= nil) then -- 1858
											opened = showTool -- 1858
										else -- 1858
											opened = false -- 1858
										end -- 1858
										SetNextItemOpen(toolOpen) -- 1859
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1860
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1861
												Columns(maxColumns, false) -- 1862
												for _index_0 = 1, #doraTools do -- 1863
													local tool = doraTools[_index_0] -- 1863
													local displayName = getEntryTitle(tool) -- 1864
													if not allEntries.match(displayName) then -- 1865
														goto _continue_0 -- 1865
													end -- 1865
													if Button(displayName, Vec2(-1, 40)) then -- 1866
														enterDemoEntry(tool) -- 1867
													end -- 1866
													NextColumn() -- 1868
													::_continue_0:: -- 1864
												end -- 1863
												Columns(1, false) -- 1869
												opened = true -- 1870
											end) -- 1861
										end) -- 1860
										toolOpen = opened -- 1871
									end -- 1857
								end -- 1846
								::endEntry:: -- 1872
								if not allEntries.anyEntryMatched then -- 1873
									SetNextWindowBgAlpha(0) -- 1874
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1875
									Begin("Entries Not Found", displayWindowFlags, function() -- 1876
										Separator() -- 1877
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1878
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1879
										return Separator() -- 1880
									end) -- 1876
								end -- 1873
								Columns(1, false) -- 1881
								Dummy(Vec2(100, 80)) -- 1882
								ScrollWhenDraggingOnVoid() -- 1883
								if checkIdle then -- 1884
									return checkIdle() -- 1884
								end -- 1884
							end) -- 1730
						end) -- 1729
					end) -- 1728
				end) -- 1727
			end) -- 1726
		end -- 1725
	end) -- 1619
end -- 1588
if not (App.platform == "Emscripten") then -- 1889
	local sceneModuleCache = moduleCache -- 1890
	moduleCache = { } -- 1891
	webStatus = oldRequire("Script.Dev.WebServer") -- 1892
	moduleCache = sceneModuleCache -- 1893
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1894
		thread(function() -- 1895
			wait(function() -- 1896
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1896
			end) -- 1896
			if App.webIDEEnabled then -- 1897
				return emit("AppWebView", "/ide/show", true) -- 1897
			end -- 1897
		end) -- 1895
	end -- 1894
end -- 1889
local _anon_func_6 = function(saved) -- 1920
	local _val_0 = saved.kind -- 1920
	return "local" == _val_0 or "discover" == _val_0 -- 1920
end -- 1920
local _anon_func_7 = function(saved) -- 1924
	local _val_0 = saved.activeTab -- 1924
	return "local" == _val_0 or "discover" == _val_0 -- 1924
end -- 1924
local _anon_func_8 = function(webStatus) -- 2122
	if webStatus ~= nil then -- 2122
		return webStatus.url -- 2122
	end -- 2122
	return nil -- 2122
end -- 2122
startMobileUI = function() -- 1899
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1900
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1901
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1902
	local getMobileFeedResources -- 1903
	do -- 1903
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1903
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1903
	end -- 1903
	local loadCachedCatalog -- 1904
	do -- 1904
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1904
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1904
	end -- 1904
	local getResourceInstallPath, getInstalledCatalogResource -- 1905
	do -- 1905
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1905
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1905
	end -- 1905
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1906
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1907
	local feedOptions = nil -- 1908
	local mobileLaunchErrors = { } -- 1909
	local withMobileLaunchErrors -- 1910
	withMobileLaunchErrors = function(items) -- 1910
		for _index_0 = 1, #items do -- 1911
			local item = items[_index_0] -- 1911
			item.launchError = mobileLaunchErrors[item.id] -- 1912
		end -- 1911
		return items -- 1913
	end -- 1910
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1914
	local loadRememberedMobileFeedState -- 1915
	loadRememberedMobileFeedState = function() -- 1915
		local raw = rememberedMobileFeedData -- 1916
		if not (type(raw) == "string" and raw ~= "") then -- 1917
			return -- 1917
		end -- 1917
		local ok, saved = pcall(json.decode, raw) -- 1918
		if not (ok and type(saved) == "table") then -- 1919
			return -- 1919
		end -- 1919
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1920
			local state = { -- 1921
				activeTab = saved.kind -- 1921
			} -- 1921
			state[saved.kind] = saved -- 1922
			return state -- 1923
		end -- 1920
		local state = { -- 1924
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1924
		} -- 1924
		local _list_0 = { -- 1925
			"local", -- 1925
			"discover" -- 1925
		} -- 1925
		for _index_0 = 1, #_list_0 do -- 1925
			local kind = _list_0[_index_0] -- 1925
			local entry = saved[kind] -- 1926
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1927
				state[kind] = entry -- 1927
			end -- 1927
		end -- 1925
		return state -- 1928
	end -- 1915
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1929
		activeTab = "local" -- 1929
	} -- 1929
	local rememberMobileFeedEntry -- 1930
	rememberMobileFeedEntry = function(entry) -- 1930
		rememberedMobileFeedState.activeTab = entry.kind -- 1931
		rememberedMobileFeedState[entry.kind] = { -- 1933
			id = entry.id, -- 1933
			kind = entry.kind, -- 1934
			workDir = entry.workDir, -- 1935
			fileName = entry.fileName -- 1936
		} -- 1932
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1938
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1939
		local data = rememberedMobileFeedData -- 1940
		return thread(function() -- 1941
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1941
				{ -- 1941
					data -- 1941
				} -- 1941
			}) -- 1941
		end) -- 1941
	end -- 1930
	local restartMobileFeed -- 1942
	restartMobileFeed = function(entry) -- 1942
		if feedHost then -- 1943
			feedHost:removeFromParent(true) -- 1943
		end -- 1943
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1944
		local initialEntries = { } -- 1945
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1946
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1947
		feedOptions.initialEntries = initialEntries -- 1948
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1949
	end -- 1942
	local startMobilePlay -- 1950
	startMobilePlay = function(entry, resumeRemix) -- 1950
		if resumeRemix == nil then -- 1950
			resumeRemix = false -- 1950
		end -- 1950
		if HttpServer.wsConnectionCount > 0 then -- 1951
			return -- 1951
		end -- 1951
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1952
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1953
			if resumeRemix and remixHost and remixHost.parent then -- 1954
				remixHost.visible = true -- 1955
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1956
			else -- 1958
				restartMobileFeed(entry) -- 1958
			end -- 1954
			return -- 1959
		end -- 1952
		local originFeed = feedHost -- 1960
		local originRemix = resumeRemix and remixHost or nil -- 1961
		if originRemix then -- 1962
			originRemix.visible = false -- 1963
		else -- 1965
			if remixHost then -- 1965
				remixHost:removeFromParent(true) -- 1965
			end -- 1965
			remixHost = nil -- 1966
		end -- 1962
		mobileLaunchErrors[entry.id] = nil -- 1967
		entry.launchError = nil -- 1968
		local playActive = true -- 1969
		local playHost = nil -- 1970
		local restoreMobileFeed -- 1971
		restoreMobileFeed = function() -- 1971
			if not playActive then -- 1972
				return -- 1972
			end -- 1972
			playActive = false -- 1973
			if playHost and playHost.parent then -- 1975
				playHost:removeFromParent(true) -- 1975
			end -- 1975
			playHost = nil -- 1976
			if not isInEntry then -- 1977
				allClear() -- 1977
			end -- 1977
			isInEntry = true -- 1978
			currentEntry = nil -- 1979
			if originRemix and originRemix.parent and mobileMode then -- 1980
				originRemix.visible = true -- 1981
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1982
			else -- 1984
				return restartMobileFeed(entry) -- 1984
			end -- 1980
		end -- 1971
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1986
			onExit = function() -- 1986
				return restoreMobileFeed() -- 1986
			end, -- 1986
			onRuntimeError = function() -- 1987
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1988
				return restoreMobileFeed() -- 1989
			end -- 1987
		})) -- 1985
		return thread(function() -- 1991
			local launchEntry -- 1995
			if entry.projectKind then -- 1995
				launchEntry = { -- 1996
					fileName = entry.fileName, -- 1996
					workDir = entry.launchDir, -- 1996
					projectKind = entry.projectKind, -- 1996
					needsBuild = entry.needsBuild -- 1996
				} -- 1996
			else -- 1998
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1998
			end -- 1995
			local runId = allEntries.runId + 1 -- 1999
			local success, err = enterEntryAsync(launchEntry) -- 2000
			if not playActive then -- 2001
				return -- 2001
			end -- 2001
			if success and not err then -- 2002
				local transition = oldRequire("Script.Dev.RunTransition") -- 2003
				success, err = transition.waitForFrameAsync({ -- 2004
					getCurrentEntryStatus = getCurrentEntryStatus -- 2004
				}, runId) -- 2004
			end -- 2002
			if not playActive then -- 2005
				return -- 2005
			end -- 2005
			if success and not err then -- 2006
				if originFeed and originFeed.parent then -- 2007
					originFeed.visible = false -- 2007
				end -- 2007
				return -- 2008
			end -- 2006
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2009
			return restoreMobileFeed() -- 2010
		end) -- 1991
	end -- 1950
	feedOptions = { -- 2012
		takeReceivedFile = function() -- 2012
			if allEntries.pendingPackagePath then -- 2013
				local path = allEntries.pendingPackagePath -- 2014
				allEntries.pendingPackagePath = nil -- 2015
				return path -- 2016
			end -- 2013
			return App:takeReceivedFile() -- 2017
		end, -- 2012
		onSwitchMode = function() -- 2018
			if HttpServer.wsConnectionCount == 0 then -- 2018
				allEntries.mobileControl.pendingUIMode = false -- 2018
			end -- 2018
		end, -- 2018
		onShutdown = shutdownEngine, -- 2019
		deleteProject = function(entry) -- 2020
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2021
				return false -- 2021
			end -- 2021
			for _index_0 = 1, #gamesInDev do -- 2023
				local game = gamesInDev[_index_0] -- 2023
				local path = game.projectPath -- 2024
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2025
					goto _continue_0 -- 2025
				end -- 2025
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2026
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2027
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2028
					return false -- 2028
				end -- 2028
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2029
					return false -- 2029
				end -- 2029
				local trash = Path(Content.writablePath, ".trash") -- 2030
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2032
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2033
					return false -- 2033
				end -- 2033
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2034
					return false -- 2034
				end -- 2034
				if Content:exist(target) then -- 2035
					return false -- 2035
				end -- 2035
				if not Content:move(path, target) then -- 2036
					return false -- 2036
				end -- 2036
				updateEntries() -- 2037
				do -- 2038
					return true -- 2038
				end -- 2038
				::_continue_0:: -- 2024
			end -- 2023
			return false -- 2039
		end, -- 2020
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2040
		getLocalEntries = function(importedProjectPath) -- 2041
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2042
			feedOptions.dirtyProjectPath = nil -- 2043
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2044
			local cached = loadCachedCatalog() -- 2045
			if cached.success and cached.snapshot then -- 2046
				for _index_0 = 1, #items do -- 2047
					local entry = items[_index_0] -- 2047
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2048
					if resource then -- 2049
						entry.resource = resource -- 2050
						entry.catalogCommit = cached.snapshot.commit -- 2051
					end -- 2049
				end -- 2047
			end -- 2046
			return items -- 2052
		end, -- 2041
		syncDiscover = function(onProgress, onDone, force) -- 2053
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2053
		end, -- 2053
		getDiscoverEntries = function() -- 2054
			local cached = loadCachedCatalog() -- 2055
			if not (cached.success and cached.snapshot) then -- 2056
				return { } -- 2056
			end -- 2056
			local items = { } -- 2057
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2058
			for _index_0 = 1, #_list_0 do -- 2058
				local resource = _list_0[_index_0] -- 2058
				local installed = lifecycle.isMobileResourceReady(resource) -- 2059
				local installPath = getResourceInstallPath(resource.id) -- 2060
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2061
				items[#items + 1] = { -- 2063
					id = resource.id, -- 2063
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2064
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2065
					kind = "discover", -- 2066
					bannerFile = resource.bannerPath, -- 2067
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2068
					sourceUrl = resource.versions[1].sources[1].url, -- 2069
					workDir = installed and installPath or nil, -- 2070
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2071
					installed = installed, -- 2072
					importOnly = importOnly, -- 2073
					resource = resource, -- 2074
					catalogCommit = cached.snapshot.commit, -- 2075
					launchError = mobileLaunchErrors[resource.id] -- 2076
				} -- 2062
			end -- 2058
			return items -- 2078
		end, -- 2054
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2079
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2080
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2081
			end), repairIncomplete, isCanceled) -- 2080
		end, -- 2079
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2083
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2084
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2085
			end), isCanceled) -- 2084
		end, -- 2083
		createProject = function(name, language) -- 2087
			local result = projectCreate.createMobileProject(name, language) -- 2088
			if not result.success then -- 2089
				return result -- 2089
			end -- 2089
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2090
			for _index_0 = 1, #_list_0 do -- 2090
				local entry = _list_0[_index_0] -- 2090
				if entry.workDir == result.workDir then -- 2091
					return { -- 2092
						success = true, -- 2092
						entry = entry -- 2092
					} -- 2092
				end -- 2091
			end -- 2090
			return { -- 2093
				success = false, -- 2093
				error = "created-project-not-found" -- 2093
			} -- 2093
		end, -- 2087
		onPlay = function(entry) -- 2094
			return startMobilePlay(entry) -- 2094
		end, -- 2094
		onRemix = function(entry, createProject) -- 2095
			if HttpServer.wsConnectionCount > 0 then -- 2096
				return -- 2096
			end -- 2096
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2097
			local originFeed = feedHost -- 2098
			feedHost.visible = false -- 2099
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2101
				entry = entry, -- 2101
				createProject = createProject, -- 2102
				onProjectChanged = function(current) -- 2103
					feedOptions.dirtyProjectPath = current.workDir -- 2103
				end, -- 2103
				onBack = function() -- 2104
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2105
						if entry.workDir then -- 2106
							originFeed:emit("RestoreFeedEntry", entry) -- 2106
						end -- 2106
						originFeed.visible = true -- 2107
					end -- 2105
				end, -- 2104
				onPlay = function(current) -- 2108
					return startMobilePlay(current, true) -- 2108
				end -- 2108
			})) -- 2100
		end -- 2095
	} -- 2011
	if not (App.platform == "Emscripten") then -- 2111
		feedOptions.onOpenWebIDE = function() -- 2112
			if HttpServer.wsConnectionCount > 0 then -- 2113
				return -- 2113
			end -- 2113
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2114
			return trackMobileHost(panel.startMobileWebIDE({ -- 2116
				getState = function() -- 2116
					local code = getAuthCode() -- 2117
					local now = os.time() -- 2118
					local pending = AuthSession.getPending() -- 2119
					if pending and now >= pending.expiresAt then -- 2120
						pending = nil -- 2120
					end -- 2120
					return { -- 2122
						url = _anon_func_8(webStatus), -- 2122
						pin = code, -- 2123
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2124
						pending = pending -- 2125
					} -- 2121
				end, -- 2116
				approve = AuthSession.approvePending -- 2127
			})) -- 2115
		end -- 2112
	end -- 2111
	return restartMobileFeed() -- 2129
end -- 1899
if mobileMode then -- 2131
	applyUIMode(true) -- 2131
end -- 2131
return _module_0 -- 1
