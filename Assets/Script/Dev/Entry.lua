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
if isDesktop then -- 145
	if config.fullScreen then -- 146
		App.fullScreen = true -- 147
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 148
		local size = Size(config.winWidth, config.winHeight) -- 149
		if App.winSize ~= size then -- 150
			App.winSize = size -- 151
		end -- 150
		local winX, winY -- 152
		do -- 152
			local _obj_0 = App.winPosition -- 152
			winX, winY = _obj_0.x, _obj_0.y -- 152
		end -- 152
		if (config.winX ~= nil) then -- 153
			winX = config.winX -- 154
		else -- 156
			config.winX = -1 -- 156
		end -- 153
		if (config.winY ~= nil) then -- 157
			winY = config.winY -- 158
		else -- 160
			config.winY = -1 -- 160
		end -- 157
		App.winPosition = Vec2(winX, winY) -- 161
	end -- 146
	if (config.alwaysOnTop ~= nil) then -- 162
		App.alwaysOnTop = config.alwaysOnTop -- 163
	else -- 165
		config.alwaysOnTop = false -- 165
	end -- 162
	if (config.virtualGamepadEnabled ~= nil) then -- 166
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 167
	else -- 169
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 169
	end -- 166
end -- 145
if (config.themeColor ~= nil) then -- 171
	App.themeColor = Color(config.themeColor) -- 172
else -- 174
	config.themeColor = App.themeColor:toARGB() -- 174
end -- 171
if not (config.locale ~= nil) then -- 176
	config.locale = App.locale -- 177
end -- 176
local showStats = false -- 179
if (config.showStats ~= nil) then -- 180
	showStats = config.showStats -- 181
else -- 183
	config.showStats = showStats -- 183
end -- 180
local showConsole = false -- 185
if (config.showConsole ~= nil) then -- 186
	showConsole = config.showConsole -- 187
else -- 189
	config.showConsole = showConsole -- 189
end -- 186
local showFooter = true -- 191
if (config.showFooter ~= nil) then -- 192
	showFooter = config.showFooter -- 193
else -- 195
	config.showFooter = showFooter -- 195
end -- 192
local setFooterVisible -- 197
setFooterVisible = function(visible) -- 197
	if visible == nil then -- 197
		visible = true -- 197
	end -- 197
	showFooter = visible -- 198
	config.showFooter = showFooter -- 199
end -- 197
_module_0["setFooterVisible"] = setFooterVisible -- 197
local filterBuf = Buffer(20) -- 201
if (config.filter ~= nil) then -- 202
	filterBuf.text = config.filter -- 203
else -- 205
	config.filter = "" -- 205
end -- 202
local engineDev = false -- 207
if (config.engineDev ~= nil) then -- 208
	engineDev = config.engineDev -- 209
else -- 211
	config.engineDev = engineDev -- 211
end -- 208
if (config.webProfiler ~= nil) then -- 213
	Director.profilerSending = config.webProfiler -- 214
else -- 216
	config.webProfiler = true -- 216
	Director.profilerSending = true -- 217
end -- 213
if not (config.drawerWidth ~= nil) then -- 219
	config.drawerWidth = 200 -- 220
end -- 219
_module_0.getConfig = function() -- 222
	return config -- 222
end -- 222
_module_0.getEngineDev = function() -- 223
	if not App.debugging then -- 224
		return false -- 224
	end -- 224
	return config.engineDev -- 225
end -- 223
_module_0.connectWebIDE = function(embedded) -- 227
	if embedded == nil then -- 227
		embedded = false -- 227
	end -- 227
	if not config.webIDEConnected then -- 228
		config.webIDEConnected = true -- 229
		if not embedded and isDesktop then -- 230
			local ratio = App.winSize.width / App.visualSize.width -- 231
			App.winSize = Size(640 * ratio, 480 * ratio) -- 232
		end -- 230
	end -- 228
end -- 227
local updateState = nil -- 235
local checkForUpdates -- 236
do -- 236
	local updateSceneCache = moduleCache -- 237
	moduleCache = { } -- 238
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 239
	moduleCache = updateSceneCache -- 240
	updateState = updater.getState() -- 242
	if config.updateNotificationVersion ~= App.version then -- 243
		config.updateNotification = false -- 244
	end -- 243
	config.updateNotificationVersion = App.version -- 245
	updateState.available = config.updateNotification == true -- 246
	local publishUpdateState -- 247
	publishUpdateState = function(state) -- 247
		updateState = state -- 248
		config.updateNotification = state.available -- 249
		config.updateNotificationVersion = App.version -- 250
		config.ignoredUpdateVersion = state.ignoredVersion -- 251
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 252
			config.lastUpdateCheck = state.checkedAt -- 253
		end -- 252
	end -- 247
	updater.bindEntryState((function() -- 254
		return updateState -- 254
	end), publishUpdateState, config.ignoredUpdateVersion) -- 254
	checkForUpdates = function(manual, source) -- 255
		if manual == nil then -- 255
			manual = true -- 255
		end -- 255
		if source == nil then -- 255
			source = nil -- 255
		end -- 255
		if not manual then -- 256
			if App.platform == "Emscripten" then -- 257
				return false -- 257
			end -- 257
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 258
				return false -- 259
			end -- 258
		end -- 256
		return updater.checkForUpdates(source) -- 260
	end -- 255
end -- 236
_module_0.getUpdateState = function() -- 261
	return updateState -- 261
end -- 261
_module_0.checkForUpdates = checkForUpdates -- 262
thread(function() -- 263
	sleep(2) -- 264
	return checkForUpdates(false) -- 265
end) -- 263
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 267
do -- 267
	local _obj_0 = require("Utils") -- 267
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 267
end -- 267
local yueext = yue.options.extension -- 268
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 270
local building = false -- 272
local getAllFiles -- 274
getAllFiles = function(path, exts, recursive) -- 274
	if recursive == nil then -- 274
		recursive = true -- 274
	end -- 274
	local filters = Set(exts) -- 275
	local files -- 276
	if recursive then -- 276
		files = Content:getAllFiles(path) -- 277
	else -- 279
		files = Content:getFiles(path) -- 279
	end -- 276
	local _accum_0 = { } -- 280
	local _len_0 = 1 -- 280
	for _index_0 = 1, #files do -- 280
		local file = files[_index_0] -- 280
		if not filters[Path:getExt(file)] then -- 281
			goto _continue_0 -- 281
		end -- 281
		_accum_0[_len_0] = file -- 282
		_len_0 = _len_0 + 1 -- 281
		::_continue_0:: -- 281
	end -- 280
	return _accum_0 -- 280
end -- 274
_module_0["getAllFiles"] = getAllFiles -- 274
local getFileEntries -- 284
getFileEntries = function(path, recursive, excludeFiles) -- 284
	if recursive == nil then -- 284
		recursive = true -- 284
	end -- 284
	if excludeFiles == nil then -- 284
		excludeFiles = nil -- 284
	end -- 284
	local entries = { } -- 285
	local excludes -- 286
	if excludeFiles then -- 286
		excludes = Set(excludeFiles) -- 287
	end -- 286
	local _list_0 = getAllFiles(path, { -- 288
		"lua", -- 288
		"xml", -- 288
		yueext, -- 288
		"tl" -- 288
	}, recursive) -- 288
	for _index_0 = 1, #_list_0 do -- 288
		local file = _list_0[_index_0] -- 288
		local entryName = Path:getName(file) -- 289
		if excludes and excludes[entryName] then -- 290
			goto _continue_0 -- 291
		end -- 290
		local fileName = Path:replaceExt(file, "") -- 292
		fileName = Path(path, fileName) -- 293
		local entryAdded -- 294
		for _index_1 = 1, #entries do -- 294
			local _des_0 = entries[_index_1] -- 294
			local ename, efile = _des_0.entryName, _des_0.fileName -- 294
			if entryName == ename and efile == fileName then -- 295
				entryAdded = true -- 295
				break -- 295
			end -- 295
		end -- 294
		if entryAdded then -- 296
			goto _continue_0 -- 296
		end -- 296
		local entry = { -- 297
			entryName = entryName, -- 297
			fileName = fileName -- 297
		} -- 297
		entries[#entries + 1] = entry -- 298
		::_continue_0:: -- 289
	end -- 288
	table.sort(entries, function(a, b) -- 299
		return a.entryName < b.entryName -- 299
	end) -- 299
	return entries -- 300
end -- 284
local allEntries = { -- 302
	dirty = { }, -- 302
	hasDirty = false, -- 302
	runId = 0 -- 302
} -- 302
allEntries.projectEntry = function(root, project, noPreview) -- 304
	project = Director:findProjectEntry(root) or project -- 305
	local projectPath = root -- 306
	local fileName, workDir = project.file, project.root -- 307
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 308
	local repo = nil -- 309
	if Content:exist(repoFile) then -- 310
		local str = Content:load(repoFile) -- 311
		if str then -- 311
			repo = json.decode(str) -- 312
		end -- 311
	end -- 310
	local entryName = Path:getName(root) -- 313
	local examples = { } -- 314
	local tests = { } -- 315
	local examplePath = Path(workDir, "Example") -- 316
	if Content:exist(examplePath) then -- 317
		local _list_0 = getFileEntries(examplePath) -- 318
		for _index_0 = 1, #_list_0 do -- 318
			local _des_0 = _list_0[_index_0] -- 318
			local name, ePath = _des_0.entryName, _des_0.fileName -- 318
			local entry = { -- 320
				entryName = name, -- 320
				fileName = Path(examplePath, ePath), -- 321
				workDir = workDir -- 322
			} -- 319
			examples[#examples + 1] = entry -- 324
		end -- 318
	end -- 317
	local testPath = Path(workDir, "Test") -- 325
	if Content:exist(testPath) then -- 326
		local _list_0 = getFileEntries(testPath) -- 327
		for _index_0 = 1, #_list_0 do -- 327
			local _des_0 = _list_0[_index_0] -- 327
			local name, tPath = _des_0.entryName, _des_0.fileName -- 327
			local entry = { -- 329
				entryName = name, -- 329
				fileName = Path(testPath, tPath), -- 330
				workDir = workDir -- 331
			} -- 328
			tests[#tests + 1] = entry -- 333
		end -- 327
	end -- 326
	local entry = { -- 334
		entryName = entryName, -- 334
		fileName = fileName, -- 334
		projectPath = projectPath, -- 334
		workDir = workDir, -- 334
		examples = examples, -- 334
		tests = tests, -- 334
		repo = repo, -- 334
		projectKind = project.kind, -- 334
		needsBuild = project.needsBuild -- 334
	} -- 334
	local bannerFile -- 335
	do -- 335
		local _val_0 -- 335
		repeat -- 335
			if noPreview then -- 336
				_val_0 = nil -- 336
				break -- 336
			end -- 336
			if not config.showPreview then -- 337
				_val_0 = nil -- 337
				break -- 337
			end -- 337
			local f = Path(projectPath, ".dora", "banner.jpg") -- 338
			if Content:exist(f) then -- 339
				_val_0 = f -- 339
				break -- 339
			end -- 339
			f = Path(projectPath, ".dora", "banner.png") -- 340
			if Content:exist(f) then -- 341
				_val_0 = f -- 341
				break -- 341
			end -- 341
			f = Path(projectPath, "Image", "banner.jpg") -- 342
			if Content:exist(f) then -- 343
				_val_0 = f -- 343
				break -- 343
			end -- 343
			f = Path(projectPath, "Image", "banner.png") -- 344
			if Content:exist(f) then -- 345
				_val_0 = f -- 345
				break -- 345
			end -- 345
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 346
			if Content:exist(f) then -- 347
				_val_0 = f -- 347
				break -- 347
			end -- 347
		until true -- 335
		bannerFile = _val_0 -- 335
	end -- 335
	if bannerFile then -- 349
		entry.bannerFile = bannerFile -- 352
		thread(function() -- 353
			if Cache:loadAsync(bannerFile) then -- 354
				local bannerTex = Texture2D(bannerFile) -- 355
				if bannerTex then -- 355
					entry.bannerTex = bannerTex -- 356
				end -- 355
			end -- 354
		end) -- 353
	end -- 349
	return entry -- 357
end -- 304
allEntries.scanDir = function(path, dir, noPreview) -- 359
	if noPreview == nil then -- 359
		noPreview = false -- 359
	end -- 359
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 360
		return { } -- 360
	end -- 360
	local root = Path(path, dir) -- 361
	do -- 362
		local project = Director:findProjectEntry(root, false, true) -- 362
		if project then -- 362
			return { -- 363
				allEntries.projectEntry(root, project, noPreview) -- 363
			} -- 363
		end -- 362
	end -- 362
	local dirs = Set({ }) -- 366
	local candidates = { } -- 367
	local _list_0 = Content:getAllFiles(root) -- 368
	for _index_0 = 1, #_list_0 do -- 368
		local file = _list_0[_index_0] -- 368
		local relative = Path:getPath(file) -- 369
		while relative ~= "" and not dirs[relative] do -- 370
			dirs[relative] = true -- 371
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 372
				candidates[#candidates + 1] = Path(root, relative) -- 373
			end -- 372
			relative = Path:getPath(relative) -- 374
		end -- 370
	end -- 368
	table.sort(candidates) -- 375
	local entries = { } -- 376
	for _index_0 = 1, #candidates do -- 377
		local candidate = candidates[_index_0] -- 377
		local insideProject -- 378
		for _index_1 = 1, #entries do -- 378
			local entry = entries[_index_1] -- 378
			local relative = Path:getRelative(candidate, entry.projectPath) -- 379
			local prefix = relative:sub(1, 3) -- 380
			if relative ~= "" and relative ~= ".." and prefix ~= "../" and prefix ~= "..\\" and not Content:isAbsolutePath(relative) then -- 381
				insideProject = true -- 381
				break -- 381
			end -- 381
		end -- 378
		if insideProject then -- 382
			goto _continue_0 -- 382
		end -- 382
		local project = Director:findProjectEntry(candidate, false, true) -- 383
		if project then -- 383
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 384
		end -- 383
		::_continue_0:: -- 378
	end -- 377
	return entries -- 385
end -- 359
local getProjectEntries -- 387
getProjectEntries = function(path, noPreview) -- 387
	if noPreview == nil then -- 387
		noPreview = false -- 387
	end -- 387
	local entries = { } -- 388
	local _list_0 = Content:getDirs(path) -- 389
	for _index_0 = 1, #_list_0 do -- 389
		local dir = _list_0[_index_0] -- 389
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 390
		for _index_1 = 1, #_list_1 do -- 390
			local entry = _list_1[_index_1] -- 390
			entries[#entries + 1] = entry -- 391
		end -- 390
	end -- 389
	table.sort(entries, function(a, b) -- 392
		return a.entryName < b.entryName -- 392
	end) -- 392
	return entries -- 393
end -- 387
_module_0["getProjectEntries"] = getProjectEntries -- 387
local gamesInDev -- 395
local doraTools -- 396
local isToolEntry -- 398
isToolEntry = function(entry) -- 398
	do -- 399
		local _type_0 = type(entry) -- 399
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 399
		if _tab_0 then -- 399
			local categories -- 399
			do -- 399
				local _obj_0 = entry.repo -- 399
				local _type_1 = type(_obj_0) -- 399
				if "table" == _type_1 or "userdata" == _type_1 then -- 399
					categories = _obj_0.categories -- 399
				end -- 399
			end -- 399
			if categories ~= nil then -- 399
				for _index_0 = 1, #categories do -- 400
					local category = categories[_index_0] -- 400
					if "string" == type(category) and category:lower() == "tool" then -- 401
						return true -- 402
					end -- 401
				end -- 400
			end -- 399
		end -- 399
	end -- 399
	return false -- 398
end -- 398
local getEntryTitle -- 404
getEntryTitle = function(entry) -- 404
	local title -- 405
	do -- 405
		local repo = entry.repo -- 405
		if repo then -- 405
			if repo.title and "table" == type(repo.title) then -- 406
				if useChinese then -- 407
					title = repo.title.zh -- 407
				else -- 407
					title = repo.title.en -- 407
				end -- 407
			end -- 406
		end -- 405
	end -- 405
	if title ~= nil then -- 408
		return title -- 408
	else -- 408
		return entry.entryName -- 408
	end -- 408
end -- 404
allEntries.rebuildEntries = function() -- 410
	gamesInDev = { } -- 411
	do -- 412
		local _accum_0 = { } -- 412
		local _len_0 = 1 -- 412
		local _list_0 = allEntries.builtinTools -- 412
		for _index_0 = 1, #_list_0 do -- 412
			local tool = _list_0[_index_0] -- 412
			_accum_0[_len_0] = tool -- 412
			_len_0 = _len_0 + 1 -- 412
		end -- 412
		doraTools = _accum_0 -- 412
	end -- 412
	local _list_0 = allEntries.projectEntries -- 413
	for _index_0 = 1, #_list_0 do -- 413
		local entry = _list_0[_index_0] -- 413
		if isToolEntry(entry) then -- 414
			entry.kind = "tool" -- 415
			doraTools[#doraTools + 1] = entry -- 416
		else -- 418
			entry.kind = "game" -- 418
			gamesInDev[#gamesInDev + 1] = entry -- 419
		end -- 414
	end -- 413
	for i = #allEntries, 1, -1 do -- 420
		allEntries[i] = nil -- 421
	end -- 420
	for _index_0 = 1, #gamesInDev do -- 422
		local game = gamesInDev[_index_0] -- 422
		allEntries[#allEntries + 1] = game -- 423
		local examples, tests = game.examples, game.tests -- 424
		for _index_1 = 1, #examples do -- 425
			local example = examples[_index_1] -- 425
			allEntries[#allEntries + 1] = example -- 426
		end -- 425
		for _index_1 = 1, #tests do -- 427
			local test = tests[_index_1] -- 427
			allEntries[#allEntries + 1] = test -- 428
		end -- 427
	end -- 422
end -- 410
local updateEntries -- 430
updateEntries = function() -- 430
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 431
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 432
	local _list_0 = allEntries.builtinTools -- 433
	for _index_0 = 1, #_list_0 do -- 433
		local tool = _list_0[_index_0] -- 433
		tool.kind = "tool" -- 434
		tool.builtin = true -- 435
		if tool.entryName == "RepositoryImporter" then -- 436
			tool.repo = { -- 437
				title = { -- 437
					en = "Import repository", -- 437
					zh = "从仓库导入" -- 437
				} -- 437
			} -- 437
		end -- 436
	end -- 433
	return allEntries.rebuildEntries() -- 438
end -- 430
allEntries.refreshDirtyProjects = function() -- 440
	if not allEntries.hasDirty then -- 441
		return -- 441
	end -- 441
	local dirty = allEntries.dirty -- 442
	allEntries.dirty = { } -- 443
	allEntries.hasDirty = false -- 444
	for projectPath in pairs(dirty) do -- 445
		do -- 446
			local _accum_0 = { } -- 446
			local _len_0 = 1 -- 446
			local _list_0 = allEntries.projectEntries -- 446
			for _index_0 = 1, #_list_0 do -- 446
				local entry = _list_0[_index_0] -- 446
				if entry.projectPath ~= projectPath then -- 446
					_accum_0[_len_0] = entry -- 446
					_len_0 = _len_0 + 1 -- 446
				end -- 446
			end -- 446
			allEntries.projectEntries = _accum_0 -- 446
		end -- 446
		local parentPath = Path:getPath(projectPath) -- 447
		local dir = Path:getFilename(projectPath) -- 448
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 449
		for _index_0 = 1, #_list_0 do -- 449
			local entry = _list_0[_index_0] -- 449
			if entry.projectPath == projectPath then -- 450
				do -- 451
					local _obj_0 = allEntries.projectEntries -- 451
					_obj_0[#_obj_0 + 1] = entry -- 451
				end -- 451
				break -- 452
			end -- 450
		end -- 449
	end -- 445
	table.sort(allEntries.projectEntries, function(a, b) -- 453
		return a.entryName < b.entryName -- 453
	end) -- 453
	return allEntries.rebuildEntries() -- 454
end -- 440
updateEntries() -- 456
local getLaunchEntries -- 458
getLaunchEntries = function(refresh) -- 458
	if refresh == nil then -- 458
		refresh = false -- 458
	end -- 458
	if refresh then -- 459
		updateEntries() -- 459
	end -- 459
	local toInfo -- 460
	toInfo = function(entry, kind) -- 460
		local file = entry.fileName -- 461
		local projectRoot = entry.projectPath -- 462
		local asProj = not entry.builtin -- 463
		return { -- 465
			name = getEntryTitle(entry), -- 465
			file = file, -- 466
			projectRoot = projectRoot, -- 467
			kind = kind, -- 468
			asProj = asProj -- 469
		} -- 464
	end -- 460
	local games -- 471
	do -- 471
		local _accum_0 = { } -- 471
		local _len_0 = 1 -- 471
		for _index_0 = 1, #gamesInDev do -- 471
			local game = gamesInDev[_index_0] -- 471
			_accum_0[_len_0] = toInfo(game, "game") -- 471
			_len_0 = _len_0 + 1 -- 471
		end -- 471
		games = _accum_0 -- 471
	end -- 471
	local tools -- 472
	do -- 472
		local _accum_0 = { } -- 472
		local _len_0 = 1 -- 472
		for _index_0 = 1, #doraTools do -- 472
			local tool = doraTools[_index_0] -- 472
			_accum_0[_len_0] = toInfo(tool, "tool") -- 472
			_len_0 = _len_0 + 1 -- 472
		end -- 472
		tools = _accum_0 -- 472
	end -- 472
	return { -- 473
		games = games, -- 473
		tools = tools -- 473
	} -- 473
end -- 458
_module_0["getLaunchEntries"] = getLaunchEntries -- 458
local _anon_func_0 = function(entry, useChinese) -- 490
	local _obj_0 = entry.repo -- 490
	if _obj_0 ~= nil then -- 490
		local _obj_1 = _obj_0.description -- 490
		if _obj_1 ~= nil then -- 490
			return _obj_1[useChinese and "zh" or "en"] -- 490
		end -- 490
		return nil -- 490
	end -- 490
	return nil -- 490
end -- 490
local getMobileFeedEntries -- 475
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 475
	if refresh == nil then -- 475
		refresh = false -- 475
	end -- 475
	if dirtyProjectPath == nil then -- 475
		dirtyProjectPath = nil -- 475
	end -- 475
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 476
		allEntries.dirty[dirtyProjectPath] = true -- 477
		allEntries.hasDirty = true -- 478
	end -- 476
	if refresh then -- 479
		allEntries.dirty = { } -- 480
		allEntries.hasDirty = false -- 481
		updateEntries() -- 482
	else -- 484
		allEntries.refreshDirtyProjects() -- 484
	end -- 479
	local items = { } -- 485
	for _index_0 = 1, #gamesInDev do -- 486
		local entry = gamesInDev[_index_0] -- 486
		items[#items + 1] = { -- 488
			id = entry.entryName, -- 488
			title = getEntryTitle(entry), -- 489
			description = _anon_func_0(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 490
			fileName = entry.fileName, -- 491
			workDir = entry.projectPath, -- 492
			launchDir = entry.workDir, -- 493
			projectKind = entry.projectKind, -- 494
			bannerFile = entry.bannerFile, -- 495
			needsBuild = entry.needsBuild, -- 496
			kind = "local" -- 497
		} -- 487
	end -- 486
	return items -- 499
end -- 475
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 475
local doCompile -- 501
doCompile = function(minify) -- 501
	if building then -- 502
		return -- 502
	end -- 502
	building = true -- 503
	local startTime = App.runningTime -- 504
	local luaFiles = { } -- 505
	local yueFiles = { } -- 506
	local xmlFiles = { } -- 507
	local tlFiles = { } -- 508
	local writablePath = Content.writablePath -- 509
	local buildPaths = { -- 511
		{ -- 512
			Content.assetPath, -- 512
			Path(writablePath, ".build"), -- 513
			"" -- 514
		} -- 511
	} -- 510
	for _index_0 = 1, #gamesInDev do -- 517
		local _des_0 = gamesInDev[_index_0] -- 517
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 517
		if not (projectKind == "dora") then -- 518
			goto _continue_0 -- 518
		end -- 518
		local gamePath = Path:getRelative(projectPath, writablePath) -- 519
		buildPaths[#buildPaths + 1] = { -- 521
			Path(writablePath, gamePath), -- 521
			Path(writablePath, ".build", gamePath), -- 522
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 523
			gamePath -- 524
		} -- 520
		::_continue_0:: -- 518
	end -- 517
	for _index_0 = 1, #buildPaths do -- 525
		local _des_0 = buildPaths[_index_0] -- 525
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 525
		if not Content:exist(inputPath) then -- 526
			goto _continue_1 -- 526
		end -- 526
		local _list_0 = getAllFiles(inputPath, { -- 528
			"lua" -- 528
		}) -- 528
		for _index_1 = 1, #_list_0 do -- 528
			local file = _list_0[_index_1] -- 528
			luaFiles[#luaFiles + 1] = { -- 530
				file, -- 530
				Path(inputPath, file), -- 531
				Path(outputPath, file), -- 532
				gamePath -- 533
			} -- 529
		end -- 528
		local _list_1 = getAllFiles(inputPath, { -- 535
			yueext -- 535
		}) -- 535
		for _index_1 = 1, #_list_1 do -- 535
			local file = _list_1[_index_1] -- 535
			yueFiles[#yueFiles + 1] = { -- 537
				file, -- 537
				Path(inputPath, file), -- 538
				Path(outputPath, Path:replaceExt(file, "lua")), -- 539
				searchPath, -- 540
				gamePath -- 541
			} -- 536
		end -- 535
		local _list_2 = getAllFiles(inputPath, { -- 543
			"xml" -- 543
		}) -- 543
		for _index_1 = 1, #_list_2 do -- 543
			local file = _list_2[_index_1] -- 543
			xmlFiles[#xmlFiles + 1] = { -- 545
				file, -- 545
				Path(inputPath, file), -- 546
				Path(outputPath, Path:replaceExt(file, "lua")), -- 547
				gamePath -- 548
			} -- 544
		end -- 543
		local _list_3 = getAllFiles(inputPath, { -- 550
			"tl" -- 550
		}) -- 550
		for _index_1 = 1, #_list_3 do -- 550
			local file = _list_3[_index_1] -- 550
			if not file:match(".*%.d%.tl$") then -- 551
				tlFiles[#tlFiles + 1] = { -- 553
					file, -- 553
					Path(inputPath, file), -- 554
					Path(outputPath, Path:replaceExt(file, "lua")), -- 555
					searchPath, -- 556
					gamePath -- 557
				} -- 552
			end -- 551
		end -- 550
		::_continue_1:: -- 526
	end -- 525
	local paths -- 559
	do -- 559
		local _tbl_0 = { } -- 559
		local _list_0 = { -- 560
			luaFiles, -- 560
			yueFiles, -- 560
			xmlFiles, -- 560
			tlFiles -- 560
		} -- 560
		for _index_0 = 1, #_list_0 do -- 560
			local files = _list_0[_index_0] -- 560
			for _index_1 = 1, #files do -- 561
				local file = files[_index_1] -- 561
				_tbl_0[Path:getPath(file[3])] = true -- 559
			end -- 559
		end -- 559
		paths = _tbl_0 -- 559
	end -- 559
	for path in pairs(paths) do -- 563
		Content:mkdir(path) -- 563
	end -- 563
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 565
	local fileCount = 0 -- 566
	local errors = { } -- 567
	for _index_0 = 1, #yueFiles do -- 568
		local _des_0 = yueFiles[_index_0] -- 568
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 568
		local filename -- 569
		if gamePath then -- 569
			filename = Path(gamePath, file) -- 569
		else -- 569
			filename = file -- 569
		end -- 569
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 570
			if not codes then -- 571
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 572
				return -- 573
			end -- 571
			local success, result = LintYueGlobals(codes, globals) -- 574
			local yueCodes -- 575
			if not success then -- 576
				yueCodes = Content:load(input) -- 577
				if yueCodes then -- 577
					local CheckTIC80Code -- 578
					do -- 578
						local _obj_0 = require("Utils") -- 578
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 578
					end -- 578
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 579
					if isTIC80 then -- 580
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 581
					end -- 580
				end -- 577
			end -- 576
			if success then -- 582
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 583
			else -- 585
				if yueCodes then -- 585
					local globalErrors = { } -- 586
					for _index_1 = 1, #result do -- 587
						local _des_1 = result[_index_1] -- 587
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 587
						local countLine = 1 -- 588
						local code = "" -- 589
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 590
							if countLine == line then -- 591
								code = lineCode -- 592
								break -- 593
							end -- 591
							countLine = countLine + 1 -- 594
						end -- 590
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 595
					end -- 587
					if #globalErrors > 0 then -- 596
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 596
					end -- 596
				else -- 598
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 598
				end -- 585
				if #errors == 0 then -- 599
					return codes -- 599
				end -- 599
			end -- 582
		end, function(success) -- 570
			if success then -- 600
				print("Yue compiled: " .. tostring(filename)) -- 600
			end -- 600
			fileCount = fileCount + 1 -- 601
		end) -- 570
	end -- 568
	thread(function() -- 603
		for _index_0 = 1, #xmlFiles do -- 604
			local _des_0 = xmlFiles[_index_0] -- 604
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 604
			local filename -- 605
			if gamePath then -- 605
				filename = Path(gamePath, file) -- 605
			else -- 605
				filename = file -- 605
			end -- 605
			local sourceCodes = Content:loadAsync(input) -- 606
			local codes, err = xml.tolua(sourceCodes) -- 607
			if not codes then -- 608
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 609
			else -- 611
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 611
				print("Xml compiled: " .. tostring(filename)) -- 612
			end -- 608
			fileCount = fileCount + 1 -- 613
		end -- 604
	end) -- 603
	thread(function() -- 615
		for _index_0 = 1, #tlFiles do -- 616
			local _des_0 = tlFiles[_index_0] -- 616
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 616
			local filename -- 617
			if gamePath then -- 617
				filename = Path(gamePath, file) -- 617
			else -- 617
				filename = file -- 617
			end -- 617
			local sourceCodes = Content:loadAsync(input) -- 618
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 619
			if not codes then -- 620
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 621
			else -- 623
				Content:saveAsync(output, codes) -- 623
				print("Teal compiled: " .. tostring(filename)) -- 624
			end -- 620
			fileCount = fileCount + 1 -- 625
		end -- 616
	end) -- 615
	return thread(function() -- 627
		wait(function() -- 628
			return fileCount == totalFiles -- 628
		end) -- 628
		if minify then -- 629
			local _list_0 = { -- 630
				yueFiles, -- 630
				xmlFiles, -- 630
				tlFiles -- 630
			} -- 630
			for _index_0 = 1, #_list_0 do -- 630
				local files = _list_0[_index_0] -- 630
				for _index_1 = 1, #files do -- 630
					local file = files[_index_1] -- 630
					local output = Path:replaceExt(file[3], "lua") -- 631
					luaFiles[#luaFiles + 1] = { -- 633
						Path:replaceExt(file[1], "lua"), -- 633
						output, -- 634
						output -- 635
					} -- 632
				end -- 630
			end -- 630
			local FormatMini -- 637
			do -- 637
				local _obj_0 = require("luaminify") -- 637
				FormatMini = _obj_0.FormatMini -- 637
			end -- 637
			for _index_0 = 1, #luaFiles do -- 638
				local _des_0 = luaFiles[_index_0] -- 638
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 638
				if Content:exist(input) then -- 639
					local sourceCodes = Content:loadAsync(input) -- 640
					local res, err = FormatMini(sourceCodes) -- 641
					if res then -- 642
						Content:saveAsync(output, res) -- 643
						print("Minify: " .. tostring(file)) -- 644
					else -- 646
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 646
					end -- 642
				else -- 648
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 648
				end -- 639
			end -- 638
			package.loaded["luaminify.FormatMini"] = nil -- 649
			package.loaded["luaminify.ParseLua"] = nil -- 650
			package.loaded["luaminify.Scope"] = nil -- 651
			package.loaded["luaminify.Util"] = nil -- 652
		end -- 629
		local errorMessage = table.concat(errors, "\n") -- 653
		if errorMessage ~= "" then -- 654
			print(errorMessage) -- 654
		end -- 654
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 655
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 656
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 657
		Content:clearPathCache() -- 658
		teal.clear() -- 659
		yue.clear() -- 660
		building = false -- 661
	end) -- 627
end -- 501
local doClean -- 663
doClean = function() -- 663
	if building then -- 664
		return -- 664
	end -- 664
	local writablePath = Content.writablePath -- 665
	local targetDir = Path(writablePath, ".build") -- 666
	Content:clearPathCache() -- 667
	if Content:remove(targetDir) then -- 668
		return print("Cleaned: " .. tostring(targetDir)) -- 669
	end -- 668
end -- 663
local screenScale = 2.0 -- 671
local scaleContent = false -- 672
local isInEntry = true -- 673
local currentEntry = nil -- 674
local footerWindow = nil -- 676
local entryWindow = nil -- 677
local testingThread = nil -- 678
local mobileMode = config.mobileFeed -- 679
allEntries.mobileControl = { } -- 680
local feedHost = nil -- 681
local remixHost = nil -- 682
local startMobileUI = nil -- 683
allEntries.mobileControl.webControlled = false -- 684
allEntries.mobileControl.mobileHosts = { } -- 685
allEntries.mobileControl.suspendedMobileHosts = { } -- 686
local trackMobileHost -- 688
trackMobileHost = function(host) -- 688
	do -- 689
		local _accum_0 = { } -- 689
		local _len_0 = 1 -- 689
		local _list_0 = allEntries.mobileControl.mobileHosts -- 689
		for _index_0 = 1, #_list_0 do -- 689
			local item = _list_0[_index_0] -- 689
			if item.parent then -- 689
				_accum_0[_len_0] = item -- 689
				_len_0 = _len_0 + 1 -- 689
			end -- 689
		end -- 689
		allEntries.mobileControl.mobileHosts = _accum_0 -- 689
	end -- 689
	do -- 690
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 690
		_obj_0[#_obj_0 + 1] = host -- 690
	end -- 690
	return host -- 691
end -- 688
local clearMobileUI -- 693
clearMobileUI = function() -- 693
	local _list_0 = allEntries.mobileControl.mobileHosts -- 694
	for _index_0 = 1, #_list_0 do -- 694
		local host = _list_0[_index_0] -- 694
		if host.parent then -- 695
			host:removeFromParent(true) -- 695
		end -- 695
	end -- 694
	allEntries.mobileControl.mobileHosts = { } -- 696
	allEntries.mobileControl.suspendedMobileHosts = { } -- 697
	feedHost = nil -- 698
	remixHost = nil -- 699
end -- 693
local syncWebIDEControl -- 701
syncWebIDEControl = function() -- 701
	local connected = HttpServer.wsConnectionCount > 0 -- 702
	if connected then -- 703
		allEntries.mobileControl.pendingUIMode = nil -- 704
		local _list_0 = allEntries.mobileControl.mobileHosts -- 705
		for _index_0 = 1, #_list_0 do -- 705
			local host = _list_0[_index_0] -- 705
			if not host.parent then -- 706
				goto _continue_0 -- 706
			end -- 706
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 707
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 708
				host:emit("SuspendLocalUI") -- 709
			end -- 707
			host.visible = false -- 710
			::_continue_0:: -- 706
		end -- 705
	elseif allEntries.mobileControl.webControlled then -- 711
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 712
			if host.parent then -- 713
				host.visible = visible -- 714
				host:emit("ResumeLocalUI") -- 715
			end -- 713
		end -- 712
		allEntries.mobileControl.suspendedMobileHosts = { } -- 716
	end -- 703
	allEntries.mobileControl.webControlled = connected -- 717
	return connected -- 718
end -- 701
local getUIMode -- 720
getUIMode = function() -- 720
	return mobileMode and "mobile" or "traditional" -- 720
end -- 720
_module_0["getUIMode"] = getUIMode -- 720
local setUIMode -- 721
setUIMode = function(mode) -- 721
	if not (("mobile" == mode or "traditional" == mode)) then -- 722
		return false -- 722
	end -- 722
	if HttpServer.wsConnectionCount > 0 then -- 723
		return false -- 723
	end -- 723
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 724
		return false -- 724
	end -- 724
	local wantsMobile = mode == "mobile" -- 725
	if wantsMobile == mobileMode then -- 726
		return true -- 726
	end -- 726
	if mobileMode then -- 727
		if not (feedHost and feedHost.visible) then -- 728
			return false -- 728
		end -- 728
		feedHost:emit("SwitchUIMode") -- 730
		return allEntries.mobileControl.pendingUIMode == false -- 731
	end -- 727
	allEntries.mobileControl.pendingUIMode = true -- 732
	return true -- 733
end -- 721
_module_0["setUIMode"] = setUIMode -- 721
local applyUIMode -- 735
applyUIMode = function(enabled) -- 735
	if HttpServer.wsConnectionCount > 0 then -- 737
		return false -- 737
	end -- 737
	if enabled then -- 738
		local ok, err = pcall(startMobileUI) -- 739
		if not ok then -- 740
			if feedHost then -- 741
				feedHost:removeFromParent(true) -- 741
			end -- 741
			feedHost = nil -- 742
			mobileMode = false -- 743
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 744
			return false -- 745
		end -- 740
	else -- 747
		clearMobileUI() -- 747
		updateEntries() -- 748
	end -- 738
	mobileMode = enabled -- 749
	config.mobileFeed = enabled -- 750
	return true -- 751
end -- 735
local setupEventHandlers = nil -- 753
local enterEntryAsync = nil -- 754
local allClear -- 756
allClear = function() -- 756
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 758
		clearMobileUI() -- 758
	end -- 758
	local systemNodes = { } -- 761
	local preserveSystemNode -- 762
	preserveSystemNode = function(node) -- 762
		if systemNodes[node] then -- 763
			return -- 763
		end -- 763
		systemNodes[node] = true -- 764
		do -- 765
			local clip = tolua.cast(node, "ClipNode") -- 765
			if clip then -- 765
				if clip.stencil then -- 766
					preserveSystemNode(clip.stencil) -- 766
				end -- 766
			end -- 765
		end -- 765
		return node:eachChild(function(child) -- 767
			preserveSystemNode(child) -- 768
			return false -- 769
		end) -- 767
	end -- 762
	for _index_0 = 1, #Routine do -- 770
		local routine = Routine[_index_0] -- 770
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 772
			goto _continue_0 -- 773
		else -- 775
			Routine:remove(routine) -- 775
		end -- 771
		::_continue_0:: -- 771
	end -- 770
	for _index_0 = 1, #moduleCache do -- 776
		local module = moduleCache[_index_0] -- 776
		package.loaded[module] = nil -- 777
	end -- 776
	moduleCache = { } -- 778
	Director:cleanup() -- 779
	Entity:clear() -- 780
	Platformer.Data:clear() -- 781
	Platformer.UnitAction:clear() -- 782
	Audio:stopAll(0.2) -- 783
	Struct:clear() -- 784
	View.nearPlaneDistance = 0.1 -- 787
	View.farPlaneDistance = 10000 -- 788
	View.fieldOfView = 45 -- 789
	View.postEffect = nil -- 790
	View.scale = scaleContent and screenScale or 1 -- 791
	Director.clearColor = Color(0xff1a1a1a) -- 792
	teal.clear() -- 793
	yue.clear() -- 794
	preserveSystemNode(Director.systemUI) -- 797
	for _, item in pairs(ubox()) do -- 798
		local node = tolua.cast(item, "Node") -- 799
		if node then -- 799
			if not systemNodes[node] then -- 800
				node:cleanup() -- 800
			end -- 800
		end -- 799
	end -- 798
	collectgarbage() -- 801
	collectgarbage() -- 802
	Wasm:clear() -- 803
	thread(function() -- 804
		sleep() -- 805
		return Cache:removeUnused() -- 806
	end) -- 804
	setupEventHandlers() -- 807
	Content.searchPaths = searchPaths -- 808
	App.idled = true -- 809
end -- 756
_module_0["allClear"] = allClear -- 756
local clearTempFiles -- 811
clearTempFiles = function() -- 811
	local writablePath = Content.writablePath -- 812
	local uploadPath = Path(writablePath, ".upload") -- 813
	if Content:exist(uploadPath) then -- 814
		local _list_0 = Content:getDirs(uploadPath) -- 816
		for _index_0 = 1, #_list_0 do -- 816
			local dir = _list_0[_index_0] -- 816
			if dir ~= "resume" then -- 817
				Content:remove(Path(uploadPath, dir)) -- 817
			end -- 817
		end -- 816
		local _list_1 = Content:getFiles(uploadPath) -- 818
		for _index_0 = 1, #_list_1 do -- 818
			local file = _list_1[_index_0] -- 818
			Content:remove(Path(uploadPath, file)) -- 819
		end -- 818
	end -- 814
	if Content:exist(Path(writablePath, ".download")) then -- 820
		return Content:remove(Path(writablePath, ".download")) -- 820
	end -- 820
end -- 811
local waitForWebStart = true -- 822
thread(function() -- 823
	sleep(2) -- 824
	waitForWebStart = false -- 825
end) -- 823
local reloadDevEntry -- 827
reloadDevEntry = function() -- 827
	return thread(function() -- 827
		waitForWebStart = true -- 828
		doClean() -- 829
		allClear() -- 830
		_G.require = oldRequire -- 831
		Dora.require = oldRequire -- 832
		package.loaded["Script.Dev.Entry"] = nil -- 833
		package.loaded["Script.Dev.WebServer"] = nil -- 834
		return Director.systemScheduler:schedule(function() -- 835
			Routine:clear() -- 836
			oldRequire("Script.Dev.Entry") -- 837
			return true -- 838
		end) -- 835
	end) -- 827
end -- 827
local setWorkspace -- 840
setWorkspace = function(path) -- 840
	clearTempFiles() -- 841
	Content.writablePath = path -- 842
	config.writablePath = Content.writablePath -- 843
	return thread(function() -- 844
		sleep() -- 845
		return reloadDevEntry() -- 846
	end) -- 844
end -- 840
_module_0["setWorkspace"] = setWorkspace -- 840
local chooseWorkspace -- 848
chooseWorkspace = function(callback, allowedConnections) -- 848
	if allowedConnections == nil then -- 848
		allowedConnections = nil -- 848
	end -- 848
	return App:openFileDialog(true, function(path) -- 849
		if path == "" then -- 850
			return callback({ -- 850
				success = false, -- 850
				cancelled = true -- 850
			}) -- 850
		end -- 850
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 851
			return callback({ -- 852
				success = false, -- 852
				code = "WEB_IDE_CONNECTED" -- 852
			}) -- 852
		end -- 851
		local relPath = Path:getRelative(Content.assetPath, path) -- 853
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 854
			setWorkspace(path) -- 855
			return callback({ -- 856
				success = true -- 856
			}) -- 856
		else -- 858
			return callback({ -- 858
				success = false, -- 858
				code = "INVALID_WORKSPACE" -- 858
			}) -- 858
		end -- 854
	end) -- 849
end -- 848
_module_0["chooseWorkspace"] = chooseWorkspace -- 848
local quit = false -- 860
local activeSearchId = 0 -- 862
local handleSearchFiles -- 864
handleSearchFiles = function(payload) -- 864
	if not payload then -- 865
		return -- 865
	end -- 865
	local id = payload.id -- 866
	if id == nil then -- 867
		return -- 867
	end -- 867
	activeSearchId = id -- 868
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 869
	if path == nil then -- 870
		path = "" -- 870
	end -- 870
	if exts == nil then -- 871
		exts = { } -- 871
	end -- 871
	if globs == nil then -- 872
		globs = { } -- 872
	end -- 872
	if extensionLevels == nil then -- 873
		extensionLevels = { } -- 873
	end -- 873
	if pattern == nil then -- 874
		pattern = "" -- 874
	end -- 874
	if pattern == "" then -- 876
		return -- 876
	end -- 876
	local useRegex = payload.useRegex == true -- 877
	local caseSensitive = payload.caseSensitive == true -- 878
	local includeContent = payload.includeContent ~= false -- 879
	local contentWindow = payload.contentWindow or 0 -- 880
	return Director.systemScheduler:schedule(once(function() -- 881
		local stopped = false -- 882
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 883
			if activeSearchId ~= id then -- 884
				stopped = true -- 885
				return true -- 886
			end -- 884
			emit("AppWS", "Send", json.encode({ -- 888
				name = "SearchFilesResult", -- 888
				id = id, -- 888
				result = result -- 888
			})) -- 887
			return false -- 890
		end) -- 883
		return emit("AppWS", "Send", json.encode({ -- 892
			name = "SearchFilesDone", -- 892
			id = id, -- 892
			stopped = stopped -- 892
		})) -- 891
	end)) -- 881
end -- 864
local stop -- 895
stop = function() -- 895
	if isInEntry then -- 896
		return false -- 896
	end -- 896
	allClear() -- 897
	isInEntry = true -- 898
	currentEntry = nil -- 899
	return true -- 900
end -- 895
_module_0["stop"] = stop -- 895
local getCurrentEntryStatus -- 902
getCurrentEntryStatus = function() -- 902
	local entry = currentEntry -- 903
	if not (entry and not isInEntry) then -- 904
		return { -- 904
			success = true, -- 904
			running = false, -- 904
			runId = allEntries.runId -- 904
		} -- 904
	end -- 904
	local status = { -- 906
		success = true, -- 906
		running = true, -- 907
		kind = entry.runKind or "file", -- 908
		runId = allEntries.runId, -- 909
		entryName = entry.entryName, -- 910
		fileName = entry.fileName -- 911
	} -- 905
	if entry.workDir then -- 912
		status.workDir = entry.workDir -- 912
	end -- 912
	if entry.projectRoot then -- 913
		status.projectRoot = entry.projectRoot -- 913
	end -- 913
	return status -- 914
end -- 902
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 902
local _anon_func_1 = function(_with_0) -- 972
	local _val_0 = App.platform -- 972
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 972
end -- 972
setupEventHandlers = function() -- 916
	local _with_0 = Director.postNode -- 917
	if App.platform == "Windows" then -- 918
		_with_0:gslot("AppURLHandlerState", function(state) -- 919
			allEntries.urlHandlerState = state -- 920
			if state == "missing" then -- 921
				return emit("AppURLHandler", "register") -- 921
			end -- 921
		end) -- 919
		emit("AppURLHandler", "query") -- 922
	end -- 918
	_with_0:onAppEvent(function(eventType) -- 923
		if "Quit" == eventType then -- 924
			quit = true -- 925
			allClear() -- 926
			return clearTempFiles() -- 927
		elseif "Shutdown" == eventType then -- 928
			return stop() -- 929
		end -- 923
	end) -- 923
	_with_0:onAppChange(function(settingName) -- 930
		if "Theme" == settingName then -- 931
			config.themeColor = App.themeColor:toARGB() -- 932
		elseif "Locale" == settingName then -- 933
			config.locale = App.locale -- 934
			updateLocale() -- 935
			return teal.clear(true) -- 936
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 937
			if isDesktop then -- 938
				if "FullScreen" == settingName then -- 940
					config.fullScreen = App.fullScreen -- 940
				elseif "Position" == settingName then -- 941
					local _obj_0 = App.winPosition -- 941
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 941
				elseif "Size" == settingName then -- 942
					local width, height -- 943
					do -- 943
						local _obj_0 = App.winSize -- 943
						width, height = _obj_0.width, _obj_0.height -- 943
					end -- 943
					config.winWidth = width -- 944
					config.winHeight = height -- 945
				end -- 939
			end -- 938
		end -- 930
	end) -- 930
	_with_0:onAppWS(function(event) -- 946
		if event.type == "Close" then -- 947
			if HttpServer.wsConnectionCount == 0 then -- 948
				updateEntries() -- 949
			end -- 948
			return -- 950
		end -- 947
		if not (event.type == "Receive") then -- 951
			return -- 951
		end -- 951
		local data = json.decode(event.msg) -- 952
		if not data then -- 953
			return -- 953
		end -- 953
		local _exp_0 = data.name -- 954
		if "SearchFiles" == _exp_0 then -- 955
			return handleSearchFiles(data) -- 956
		elseif "SearchFilesStop" == _exp_0 then -- 957
			if data.id == nil or data.id == activeSearchId then -- 958
				activeSearchId = 0 -- 959
			end -- 958
		end -- 954
	end) -- 946
	_with_0:slot("UpdateEntries", function() -- 960
		return updateEntries() -- 960
	end) -- 960
	_with_0:gslot("RepositoryImport", function(repository) -- 961
		return Director.systemScheduler:schedule(once(function() -- 962
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 963
				local importIDE = oldRequire("Dev.ImportIDE") -- 964
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 965
			end -- 963
			if mobileMode then -- 968
				clearMobileUI() -- 968
			end -- 968
			allClear() -- 969
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 972
				emit("AppWebView", "/ide/hide", false) -- 972
			end -- 972
			return enterEntryAsync({ -- 974
				entryName = "RepositoryImporter", -- 974
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 975
				runKind = "tool", -- 976
				argument = repository -- 977
			}) -- 973
		end)) -- 962
	end) -- 961
	_with_0:gslot("RepositoryImported", function() -- 979
		return updateEntries() -- 979
	end) -- 979
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 980
		return Director.systemScheduler:schedule(once(function() -- 981
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 982
				return -- 982
			end -- 982
			local project -- 983
			if file then -- 983
				project = Director:findProjectEntry(file, false, true) -- 983
			end -- 983
			if root then -- 984
				project = project or Director:findProjectEntry(root, true, true) -- 984
			end -- 984
			if project and project.needsBuild then -- 985
				project = Director:findProjectEntry(project.root, false) -- 986
				if not (project and project.kind == "dora") then -- 987
					project = nil -- 987
				end -- 987
			end -- 985
			if not project then -- 988
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 988
			end -- 988
			allEntries.importRestoreIDE = false -- 989
			allClear() -- 990
			return thread(function() -- 991
				return enterEntryAsync({ -- 991
					entryName = Path:getName(project.root), -- 991
					fileName = project.file, -- 991
					workDir = project.root, -- 991
					projectRoot = project.root, -- 991
					projectKind = project.kind, -- 991
					runKind = "project" -- 991
				}) -- 991
			end) -- 991
		end)) -- 981
	end) -- 980
	_with_0:gslot("RepositoryImportDone", function() -- 992
		return Director.systemScheduler:schedule(once(function() -- 993
			stop() -- 994
			if allEntries.importRestoreIDE then -- 995
				allEntries.importRestoreIDE = false -- 996
				return emit("AppWebView", "/ide/show", true) -- 997
			end -- 995
		end)) -- 993
	end) -- 992
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 998
		return Director.systemScheduler:schedule(once(function() -- 999
			stop() -- 1000
			updateEntries() -- 1001
			local project = Director:findProjectEntry(root or file, true, true) -- 1002
			allEntries.importFocusedFile = project and project.file or file -- 1003
			allEntries.importReveal = true -- 1004
		end)) -- 999
	end) -- 998
	return _with_0 -- 917
end -- 916
setupEventHandlers() -- 1007
clearTempFiles() -- 1008
local downloadFile -- 1010
downloadFile = function(url, target) -- 1010
	return Director.systemScheduler:schedule(once(function() -- 1010
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1011
			if quit then -- 1012
				return true -- 1012
			end -- 1012
			emit("AppWS", "Send", json.encode({ -- 1014
				name = "Download", -- 1014
				url = url, -- 1014
				status = "downloading", -- 1014
				progress = current / total -- 1015
			})) -- 1013
			return false -- 1011
		end) -- 1011
		return emit("AppWS", "Send", json.encode(success and { -- 1018
			name = "Download", -- 1018
			url = url, -- 1018
			status = "completed", -- 1018
			progress = 1.0 -- 1019
		} or { -- 1021
			name = "Download", -- 1021
			url = url, -- 1021
			status = "failed", -- 1021
			progress = 0.0 -- 1022
		})) -- 1017
	end)) -- 1010
end -- 1010
_module_0["downloadFile"] = downloadFile -- 1010
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1083
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1083
	label.alignment = "Left" -- 1084
	label.textWidth = width - fontSize -- 1085
	label.text = err -- 1086
	return label -- 1083
end -- 1083
enterEntryAsync = function(entry) -- 1025
	allEntries.runId = allEntries.runId + 1 -- 1026
	local launchRunId = allEntries.runId -- 1027
	isInEntry = false -- 1028
	App.idled = false -- 1029
	emit(Profiler.EventName, "ClearLoader") -- 1030
	currentEntry = entry -- 1031
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1032
	sleep() -- 1033
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1034
		return false, "superseded" -- 1034
	end -- 1034
	local success, failure = xpcall(function() -- 1035
		if workDir == nil then -- 1036
			workDir = entry.projectPath or Path:getPath(file) -- 1036
		end -- 1036
		if entry.needsBuild then -- 1037
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1038
			file, workDir, kind = project.file, project.root, project.kind -- 1039
		end -- 1037
		local _list_0 = GetProjectSearchPaths(workDir) -- 1040
		for _index_0 = 1, #_list_0 do -- 1040
			local directory = _list_0[_index_0] -- 1040
			Content:insertSearchPath(1, directory) -- 1041
		end -- 1040
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1042
			local ok, message = Director:runProjectGame(file) -- 1043
			if not ok then -- 1044
				error(message or "Could not start the project.") -- 1044
			end -- 1044
		else -- 1046
			local result -- 1046
			if kind and Path:getExt(file) == "yue" then -- 1046
				result = dofile(file) -- 1047
			else -- 1049
				result = require(file) -- 1049
			end -- 1046
			if "function" == type(result) then -- 1050
				result(entry.argument) -- 1050
			end -- 1050
		end -- 1042
		return nil -- 1051
	end, function(msg) -- 1051
		return debug.traceback(msg) -- 1053
	end) -- 1035
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1054
		return false, "superseded" -- 1054
	end -- 1054
	if not success then -- 1055
		local err = failure -- 1056
		Log("Error", err) -- 1057
		allClear() -- 1058
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1059
		local viewWidth, viewHeight -- 1060
		do -- 1060
			local _obj_0 = View.size -- 1060
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1060
		end -- 1060
		local width, height = viewWidth - 20, viewHeight - 20 -- 1061
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1062
		Director.ui:addChild((function() -- 1063
			local root = AlignNode() -- 1063
			do -- 1064
				local _obj_0 = App.bufferSize -- 1064
				width, height = _obj_0.width, _obj_0.height -- 1064
			end -- 1064
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1065
			root:onAppChange(function(settingName) -- 1066
				if settingName == "Size" then -- 1066
					do -- 1067
						local _obj_0 = App.bufferSize -- 1067
						width, height = _obj_0.width, _obj_0.height -- 1067
					end -- 1067
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1068
				end -- 1066
			end) -- 1066
			root:addChild((function() -- 1069
				local _with_0 = ScrollArea({ -- 1070
					width = width, -- 1070
					height = height, -- 1071
					paddingX = 0, -- 1072
					paddingY = 50, -- 1073
					viewWidth = height, -- 1074
					viewHeight = height -- 1075
				}) -- 1069
				root:onAlignLayout(function(w, h) -- 1077
					_with_0.position = Vec2(w / 2, h / 2) -- 1078
					w = w - 20 -- 1079
					h = h - 20 -- 1080
					_with_0.view.children.first.textWidth = w - fontSize -- 1081
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1082
				end) -- 1077
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1083
				return _with_0 -- 1069
			end)()) -- 1069
			return root -- 1063
		end)()) -- 1063
	end -- 1055
	return success, failure -- 1087
end -- 1025
_module_0["enterEntryAsync"] = enterEntryAsync -- 1025
local enterDemoEntry -- 1089
enterDemoEntry = function(entry) -- 1089
	return thread(function() -- 1089
		return enterEntryAsync(entry) -- 1089
	end) -- 1089
end -- 1089
local reloadCurrentEntry -- 1091
reloadCurrentEntry = function() -- 1091
	if currentEntry then -- 1092
		allClear() -- 1093
		return enterDemoEntry(currentEntry) -- 1094
	end -- 1092
end -- 1091
Director.clearColor = Color(0xff1a1a1a) -- 1096
local descColor = Color(0xffa1a1a1) -- 1097
local extraOperations -- 1100
do -- 1100
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1101
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1102
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1103
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1104
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1105
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1106
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1107
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1108
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1109
	local ossLicenses = nil -- 1110
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1111
	local workspaceState = { -- 1112
		failedSetFolder = false, -- 1112
		copyPathFeedbackUntil = 0 -- 1112
	} -- 1112
	local statusFlags = { -- 1113
		"NoResize", -- 1113
		"NoMove", -- 1113
		"NoCollapse", -- 1113
		"AlwaysAutoResize", -- 1113
		"NoSavedSettings" -- 1113
	} -- 1113
	extraOperations = function() -- 1120
		local zh = useChinese -- 1121
		if isDesktop then -- 1122
			local alwaysOnTop = config.alwaysOnTop -- 1123
			do -- 1124
				local changed -- 1124
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1124
				if changed then -- 1124
					App.alwaysOnTop = alwaysOnTop -- 1125
					config.alwaysOnTop = alwaysOnTop -- 1126
				end -- 1124
			end -- 1124
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1127
			do -- 1128
				local changed -- 1128
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1128
				if changed then -- 1128
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1129
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1130
				end -- 1128
			end -- 1128
			SameLine() -- 1131
			TextColored(descColor, "(?)") -- 1132
			if IsItemHovered() then -- 1133
				BeginTooltip(function() -- 1134
					return PushTextWrapPos(360, function() -- 1135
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1136
					end) -- 1135
				end) -- 1134
			end -- 1133
		end -- 1122
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1151
		do -- 1155
			local changed -- 1155
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1155
			if changed then -- 1155
				config.showPreview = showPreview -- 1156
				updateEntries() -- 1157
				if not showPreview then -- 1158
					thread(function() -- 1159
						collectgarbage() -- 1160
						return Cache:removeUnused("Texture") -- 1161
					end) -- 1159
				end -- 1158
			end -- 1155
		end -- 1155
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1162
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1163
			if changed then -- 1163
				config.webIDEEnabled = webIDEEnabled -- 1164
				App.webIDEEnabled = webIDEEnabled -- 1165
			end -- 1163
		end -- 1162
		do -- 1166
			local themeColor = App.themeColor -- 1167
			local writablePath = config.writablePath -- 1168
			SeparatorText(zh and "工作目录" or "Workspace") -- 1169
			PushTextWrapPos(400, function() -- 1170
				return TextColored(themeColor, writablePath) -- 1171
			end) -- 1170
			if not isDesktop then -- 1172
				goto skipSetting -- 1172
			end -- 1172
			if Button(zh and "复制路径" or "Copy Path") then -- 1173
				App:setClipboardText(writablePath) -- 1174
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1175
			end -- 1173
			SameLine() -- 1176
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1177
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1178
					workspaceState.missingWorkspace = nil -- 1179
					if App.platform == "Windows" then -- 1180
						App:openURL(writablePath) -- 1181
					else -- 1183
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1183
							return string.format("%%%02X", char:byte()) -- 1183
						end) -- 1183
						App:openURL("file://" .. encodedPath) -- 1184
					end -- 1180
				else -- 1186
					workspaceState.missingWorkspace = writablePath -- 1186
				end -- 1178
			end -- 1177
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1187
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1188
			end -- 1187
			if workspaceState.missingWorkspace ~= writablePath then -- 1189
				workspaceState.missingWorkspace = nil -- 1189
			end -- 1189
			if workspaceState.missingWorkspace then -- 1190
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1191
			end -- 1190
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1192
			if Button(zh and "改变目录" or "Set Folder") then -- 1193
				chooseWorkspace(function(result) -- 1194
					if result.code == "INVALID_WORKSPACE" then -- 1195
						workspaceState.failedSetFolder = true -- 1195
					end -- 1195
				end) -- 1194
			end -- 1193
			if workspaceState.failedSetFolder then -- 1196
				workspaceState.failedSetFolder = false -- 1197
				OpenPopup(popupName) -- 1198
			end -- 1196
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1199
			BeginPopupModal(popupName, statusFlags, function() -- 1200
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1201
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1202
					return CloseCurrentPopup() -- 1203
				end -- 1202
			end) -- 1200
			SameLine() -- 1204
			if Button(zh and "使用默认" or "Use Default") then -- 1205
				setWorkspace(Content.appPath) -- 1206
			end -- 1205
			Separator() -- 1207
			::skipSetting:: -- 1208
		end -- 1166
		renderAgentStorage(zh) -- 1209
		if isOSSLicenseExist then -- 1210
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1211
				if not ossLicenses then -- 1212
					local licenseText = Content:load("LICENSES") -- 1213
					if licenseText then -- 1213
						local GSplit -- 1214
						do -- 1214
							local _obj_0 = require("Utils") -- 1214
							GSplit = _obj_0.GSplit -- 1214
						end -- 1214
						ossLicenses = { } -- 1215
						licenseText = licenseText:gsub("\r\n", "\n") -- 1216
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1217
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1218
							if name then -- 1218
								ossLicenses[#ossLicenses + 1] = { -- 1219
									name, -- 1219
									text -- 1219
								} -- 1219
							end -- 1218
						end -- 1217
					end -- 1213
				end -- 1212
				if ossLicenses then -- 1220
					OpenPopup(ossLicensePopup) -- 1220
				end -- 1220
			end -- 1211
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1221
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1222
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1223
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1224
				return BeginPopupModal(ossLicensePopup, true, { -- 1227
					"NoSavedSettings" -- 1227
				}, function() -- 1228
					for _index_0 = 1, #ossLicenses do -- 1229
						local _des_0 = ossLicenses[_index_0] -- 1229
						local firstLine, text = _des_0[1], _des_0[2] -- 1229
						local name, license = firstLine:match("(.+): (.+)") -- 1231
						if name then -- 1231
							TextColored(themeColor, name) -- 1232
							SameLine() -- 1233
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1234
								return TextWrapped(text) -- 1234
							end) -- 1234
						end -- 1231
					end -- 1229
				end) -- 1224
			end) -- 1224
		end -- 1210
		if not App.debugging then -- 1237
			return -- 1237
		end -- 1237
		return TreeNode(zh and "开发操作" or "Development", function() -- 1238
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1239
				OpenPopup("build") -- 1239
			end -- 1239
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1240
				return BeginPopup("build", function() -- 1240
					if Selectable(zh and "编译" or "Compile") then -- 1241
						doCompile(false) -- 1241
					end -- 1241
					Separator() -- 1242
					if Selectable(zh and "压缩" or "Minify") then -- 1243
						doCompile(true) -- 1243
					end -- 1243
					Separator() -- 1244
					if Selectable(zh and "清理" or "Clean") then -- 1245
						return doClean() -- 1245
					end -- 1245
				end) -- 1240
			end) -- 1240
			if isInEntry then -- 1246
				if waitForWebStart then -- 1247
					BeginDisabled(function() -- 1248
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1248
					end) -- 1248
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1249
					reloadDevEntry() -- 1250
				end -- 1247
			end -- 1246
			do -- 1251
				local changed -- 1251
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1251
				if changed then -- 1251
					View.scale = scaleContent and screenScale or 1 -- 1252
				end -- 1251
			end -- 1251
			do -- 1253
				local changed -- 1253
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1253
				if changed then -- 1253
					config.engineDev = engineDev -- 1254
				end -- 1253
			end -- 1253
			do -- 1255
				local changed -- 1255
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1255
				if changed then -- 1255
					config.webIDETourCompleted = webIDETourCompleted -- 1256
				end -- 1255
			end -- 1255
			if testingThread then -- 1257
				return BeginDisabled(function() -- 1258
					return Button(zh and "开始自动测试" or "Test automatically") -- 1258
				end) -- 1258
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1259
				testingThread = thread(function() -- 1260
					local _ <close> = setmetatable({ }, { -- 1261
						__close = function() -- 1261
							allClear() -- 1262
							testingThread = nil -- 1263
							isInEntry = true -- 1264
							currentEntry = nil -- 1265
							return print("Testing done!") -- 1266
						end -- 1261
					}) -- 1261
					for _, entry in ipairs(allEntries) do -- 1267
						allClear() -- 1268
						print("Start " .. tostring(entry.entryName)) -- 1269
						enterDemoEntry(entry) -- 1270
						sleep(2) -- 1271
						print("Stop " .. tostring(entry.entryName)) -- 1272
					end -- 1267
				end) -- 1260
			end -- 1257
		end) -- 1238
	end -- 1120
end -- 1100
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1274
local iconTex = nil -- 1275
Director.systemScheduler:schedule(once(function() -- 1276
	if Cache:loadAsync(icon) then -- 1276
		iconTex = Texture2D(icon) -- 1276
	end -- 1276
end)) -- 1276
local webStatus = nil -- 1278
local urlClicked = nil -- 1279
local authCode = string.format("%06d", math.random(0, 999999)) -- 1281
local authCodeExpiresAt = os.time() + 30.0 -- 1283
local invalidateAuthCode -- 1284
invalidateAuthCode = function() -- 1284
	authCode = string.format("%06d", math.random(0, 999999)) -- 1285
	authCodeExpiresAt = os.time() + 30.0 -- 1286
end -- 1284
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1284
local getAuthCode -- 1287
getAuthCode = function() -- 1287
	if os.time() >= authCodeExpiresAt then -- 1288
		invalidateAuthCode() -- 1288
	end -- 1288
	return authCode -- 1289
end -- 1287
_module_0["getAuthCode"] = getAuthCode -- 1287
local AuthSession -- 1291
do -- 1291
	local pending = nil -- 1292
	local session = nil -- 1293
	AuthSession = { -- 1295
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1295
			pending = { -- 1297
				sessionId = sessionId, -- 1297
				confirmCode = confirmCode, -- 1298
				expiresAt = expiresAt, -- 1299
				ttl = ttl, -- 1300
				approved = false -- 1301
			} -- 1296
		end, -- 1295
		getPending = function() -- 1303
			return pending -- 1303
		end, -- 1303
		approvePending = function(sessionId) -- 1305
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1306
				pending.approved = true -- 1307
				return true -- 1308
			end -- 1306
			return false -- 1309
		end, -- 1305
		clearPending = function() -- 1311
			pending = nil -- 1311
		end, -- 1311
		setSession = function(sessionId, sessionSecret) -- 1313
			session = { -- 1315
				sessionId = sessionId, -- 1315
				sessionSecret = sessionSecret -- 1316
			} -- 1314
		end, -- 1313
		getSession = function() -- 1318
			return session -- 1318
		end -- 1318
	} -- 1294
end -- 1291
_module_0["AuthSession"] = AuthSession -- 1291
local transparant = Color(0x0) -- 1321
local windowFlags = { -- 1322
	"NoTitleBar", -- 1322
	"NoResize", -- 1322
	"NoMove", -- 1322
	"NoCollapse", -- 1322
	"NoSavedSettings", -- 1322
	"NoFocusOnAppearing", -- 1322
	"NoBringToFrontOnFocus" -- 1322
} -- 1322
local statusFlags = { -- 1331
	"NoTitleBar", -- 1331
	"NoResize", -- 1331
	"NoMove", -- 1331
	"NoCollapse", -- 1331
	"AlwaysAutoResize", -- 1331
	"NoSavedSettings" -- 1331
} -- 1331
local displayWindowFlags = { -- 1339
	"NoDecoration", -- 1339
	"NoSavedSettings", -- 1339
	"NoMove", -- 1339
	"NoScrollWithMouse", -- 1339
	"AlwaysAutoResize", -- 1339
	"NoFocusOnAppearing" -- 1339
} -- 1339
local shutdownEngine -- 1347
shutdownEngine = function() -- 1347
	allClear() -- 1348
	App.devMode = false -- 1349
	return App:shutdown() -- 1350
end -- 1347
local _anon_func_3 = function(allEntries, currentIndex) -- 1411
	if currentIndex > 1 then -- 1411
		return allEntries[currentIndex - 1] -- 1412
	else -- 1414
		return allEntries[#allEntries] -- 1414
	end -- 1411
end -- 1411
local _anon_func_4 = function(allEntries, currentIndex) -- 1418
	if currentIndex < #allEntries then -- 1418
		return allEntries[currentIndex + 1] -- 1419
	else -- 1421
		return allEntries[1] -- 1421
	end -- 1418
end -- 1418
local _anon_func_5 = function(allEntries) -- 1461
	local _val_0 = allEntries.urlHandlerState -- 1461
	return "other" == _val_0 or "error" == _val_0 -- 1461
end -- 1461
do -- 1353
	local gamepadInputWindowFlags = { -- 1354
		"NoDecoration", -- 1354
		"NoSavedSettings", -- 1354
		"NoMove", -- 1354
		"NoScrollbar", -- 1354
		"NoScrollWithMouse", -- 1354
		"NoFocusOnAppearing", -- 1354
		"NoBringToFrontOnFocus" -- 1354
	} -- 1354
	local initFooter = true -- 1363
	local gamepadInputFocused = false -- 1364
	footerWindow = threadLoop(function() -- 1365
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1366
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1367
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1368
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1369
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1370
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1371
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1372
		if mobileMode then -- 1373
			return -- 1373
		end -- 1373
		local zh = useChinese -- 1374
		if HttpServer.wsConnectionCount > 0 then -- 1375
			return -- 1376
		end -- 1375
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1377
			if App.platform == "Emscripten" then -- 1378
				stop() -- 1380
			else -- 1382
				shutdownEngine() -- 1382
			end -- 1378
		end -- 1377
		do -- 1383
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1384
			if ctrl and Keyboard:isKeyDown("Q") then -- 1385
				stop() -- 1386
			end -- 1385
			if ctrl and Keyboard:isKeyDown("Z") then -- 1387
				reloadCurrentEntry() -- 1388
			end -- 1387
			if ctrl and Keyboard:isKeyDown(",") then -- 1389
				if showFooter then -- 1390
					showStats = not showStats -- 1390
				else -- 1390
					showStats = true -- 1390
				end -- 1390
				showFooter = true -- 1391
				config.showFooter = showFooter -- 1392
				config.showStats = showStats -- 1393
			end -- 1389
			if ctrl and Keyboard:isKeyDown(".") then -- 1394
				if showFooter then -- 1395
					showConsole = not showConsole -- 1395
				else -- 1395
					showConsole = true -- 1395
				end -- 1395
				showFooter = true -- 1396
				config.showFooter = showFooter -- 1397
				config.showConsole = showConsole -- 1398
			end -- 1394
			if ctrl and Keyboard:isKeyDown("/") then -- 1399
				showFooter = not showFooter -- 1400
				config.showFooter = showFooter -- 1401
			end -- 1399
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1402
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1403
			local currentIndex = nil -- 1404
			for i, entry in ipairs(allEntries) do -- 1405
				if currentEntry == entry then -- 1406
					currentIndex = i -- 1407
				end -- 1406
			end -- 1405
			if left then -- 1408
				allClear() -- 1409
				if currentIndex == nil then -- 1410
					currentIndex = #allEntries + 1 -- 1410
				end -- 1410
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1411
			end -- 1408
			if right then -- 1415
				allClear() -- 1416
				if currentIndex == nil then -- 1417
					currentIndex = 0 -- 1417
				end -- 1417
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1418
			end -- 1415
		end -- 1383
		if not showEntry then -- 1422
			return -- 1422
		end -- 1422
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1424
			reloadDevEntry() -- 1428
		end -- 1424
		if initFooter then -- 1429
			initFooter = false -- 1430
		end -- 1429
		local width, height -- 1432
		do -- 1432
			local _obj_0 = App.visualSize -- 1432
			width, height = _obj_0.width, _obj_0.height -- 1432
		end -- 1432
		if isInEntry then -- 1433
			gamepadInputFocused = false -- 1434
		else -- 1436
			SetNextWindowBgAlpha(0.0) -- 1436
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1437
			SetNextWindowPos(Vec2.zero, "Always") -- 1438
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1439
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1440
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1441
						if not gamepadInputFocused then -- 1442
							SetWindowFocus("DoraGamepadInput") -- 1443
							gamepadInputFocused = true -- 1444
						end -- 1442
					end) -- 1441
				end) -- 1440
			end) -- 1439
		end -- 1433
		if isInEntry or showFooter then -- 1446
			SetNextWindowSize(Vec2(width, 50)) -- 1447
			SetNextWindowPos(Vec2(0, height - 50)) -- 1448
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1449
				return PushStyleVar("WindowRounding", 0, function() -- 1450
					return Begin("Footer", windowFlags, function() -- 1451
						Separator() -- 1452
						if iconTex then -- 1453
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1454
								showStats = not showStats -- 1455
								config.showStats = showStats -- 1456
							end -- 1454
							SameLine() -- 1457
						end -- 1453
						if Button(">_", Vec2(30, 30)) then -- 1458
							showConsole = not showConsole -- 1459
							config.showConsole = showConsole -- 1460
						end -- 1458
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1461
							SameLine() -- 1462
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1463
								emit("AppURLHandler", "register") -- 1464
							end -- 1463
						end -- 1461
						if isInEntry and updateState.available then -- 1465
							SameLine() -- 1466
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1467
								allClear() -- 1468
								enterDemoEntry({ -- 1470
									entryName = "SelfUpdater", -- 1470
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1471
								}) -- 1469
							end -- 1467
						end -- 1465
						if not isInEntry then -- 1472
							SameLine() -- 1473
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1474
							local currentIndex = nil -- 1475
							for i, entry in ipairs(allEntries) do -- 1476
								if currentEntry == entry then -- 1477
									currentIndex = i -- 1478
								end -- 1477
							end -- 1476
							if currentIndex then -- 1479
								if currentIndex > 1 then -- 1480
									SameLine() -- 1481
									if Button("<<", Vec2(30, 30)) then -- 1482
										allClear() -- 1483
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1484
									end -- 1482
								end -- 1480
								if currentIndex < #allEntries then -- 1485
									SameLine() -- 1486
									if Button(">>", Vec2(30, 30)) then -- 1487
										allClear() -- 1488
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1489
									end -- 1487
								end -- 1485
							end -- 1479
							SameLine() -- 1490
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1491
								reloadCurrentEntry() -- 1492
							end -- 1491
							if back then -- 1493
								allClear() -- 1494
								isInEntry = true -- 1495
								currentEntry = nil -- 1496
							end -- 1493
						end -- 1472
					end) -- 1451
				end) -- 1450
			end) -- 1449
		end -- 1446
		if isInEntry then -- 1498
			local showURL = true -- 1499
			local webIDEWidth -- 1500
			do -- 1500
				local base -- 1501
				if updateState.available then -- 1501
					base = 460 -- 1501
				else -- 1501
					base = 360 -- 1501
				end -- 1501
				local extra = 35 -- 1502
				webIDEWidth = base + extra -- 1503
			end -- 1500
			if width < webIDEWidth then -- 1504
				showURL = false -- 1504
			end -- 1504
			SetNextWindowBgAlpha(0.0) -- 1505
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1506
			Begin("Web IDE", displayWindowFlags, function() -- 1507
				local pending = AuthSession.getPending() -- 1508
				if pending and os.time() >= pending.expiresAt then -- 1509
					pending = nil -- 1509
				end -- 1509
				local hovered = false -- 1510
				if not pending and showURL then -- 1511
					do -- 1512
						local url -- 1512
						if webStatus ~= nil then -- 1512
							url = webStatus.url -- 1512
						end -- 1512
						if url then -- 1512
							if isDesktop and not config.fullScreen then -- 1513
								if urlClicked then -- 1514
									BeginDisabled(function() -- 1515
										return Button(url) -- 1515
									end) -- 1515
								elseif Button(url) then -- 1516
									urlClicked = once(function() -- 1517
										return sleep(5) -- 1517
									end) -- 1517
									App:openURL("http://localhost:8866") -- 1518
								end -- 1514
							else -- 1520
								TextColored(descColor, url) -- 1520
							end -- 1513
						else -- 1522
							TextColored(descColor, zh and '不可用' or 'not available') -- 1522
						end -- 1512
					end -- 1512
					hovered = IsItemHovered() -- 1523
				else -- 1525
					TextColored(descColor, "(?)") -- 1525
					hovered = IsItemHovered() -- 1526
				end -- 1511
				SameLine() -- 1527
				local themeColor = App.themeColor -- 1528
				if pending then -- 1529
					if not pending.approved then -- 1530
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1531
						local ttl = pending.ttl or 1 -- 1532
						PushStyleColor("Text", themeColor, function() -- 1533
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1534
							hovered = hovered or IsItemHovered() -- 1535
						end) -- 1533
						SameLine() -- 1536
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1537
							AuthSession.approvePending(pending.sessionId) -- 1538
						end -- 1537
						if hovered then -- 1539
							return BeginTooltip(function() -- 1540
								return PushTextWrapPos(280, function() -- 1541
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1542
								end) -- 1541
							end) -- 1540
						end -- 1539
					end -- 1530
				else -- 1544
					PushStyleColor("Text", themeColor, function() -- 1544
						local code = getAuthCode() -- 1545
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1546
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1547
						hovered = hovered or IsItemHovered() -- 1548
					end) -- 1544
					if hovered then -- 1549
						return BeginTooltip(function() -- 1550
							return PushTextWrapPos(280, function() -- 1551
								local url -- 1552
								if webStatus ~= nil then -- 1552
									url = webStatus.url -- 1552
								end -- 1552
								if url then -- 1552
									local address -- 1553
									if showURL then -- 1553
										address = "Web IDE" -- 1553
									else -- 1553
										address = url -- 1553
									end -- 1553
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1554
								else -- 1556
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1556
								end -- 1552
							end) -- 1551
						end) -- 1550
					end -- 1549
				end -- 1529
			end) -- 1507
		end -- 1498
		if not isInEntry then -- 1557
			SetNextWindowSize(Vec2(50, 50)) -- 1558
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1559
			PushStyleColor("WindowBg", transparant, function() -- 1560
				return Begin("Show", displayWindowFlags, function() -- 1560
					if width >= 370 then -- 1561
						local changed -- 1562
						changed, showFooter = Checkbox("##dev", showFooter) -- 1562
						if changed then -- 1562
							config.showFooter = showFooter -- 1563
						end -- 1562
					end -- 1561
				end) -- 1560
			end) -- 1560
		end -- 1557
		if isInEntry or showFooter then -- 1565
			if showStats then -- 1566
				PushStyleVar("WindowRounding", 0, function() -- 1567
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1568
					SetNextWindowSize(Vec2(0, height - 50)) -- 1569
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1570
					config.showStats = showStats -- 1571
				end) -- 1567
			end -- 1566
			if showConsole then -- 1572
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1573
				return PushStyleVar("WindowRounding", 6, function() -- 1574
					return ShowConsole() -- 1575
				end) -- 1574
			end -- 1572
		end -- 1565
	end) -- 1365
end -- 1353
do -- 1578
	local MaxWidth <const> = 960 -- 1579
	local toolOpen = false -- 1581
	local filterText = nil -- 1582
	allEntries.anyEntryMatched = false -- 1583
	allEntries.match = function(name) -- 1584
		local res = not filterText or name:lower():match(filterText) -- 1585
		if res then -- 1586
			allEntries.anyEntryMatched = true -- 1586
		end -- 1586
		return res -- 1587
	end -- 1584
	allEntries.thinSep = function() -- 1589
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1589
			return ImGui.SeparatorText("") -- 1589
		end) -- 1589
	end -- 1589
	entryWindow = threadLoop(function() -- 1591
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1592
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1593
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1594
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1595
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1596
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1597
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1598
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1599
		local connected = syncWebIDEControl() -- 1600
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1602
			if not allEntries.pendingPackagePath then -- 1603
				local path = App:takeReceivedFile() -- 1604
				if path ~= "" then -- 1605
					allEntries.pendingPackagePath = path -- 1605
				end -- 1605
			end -- 1603
			if allEntries.pendingPackagePath then -- 1606
				allEntries.mobileControl.pendingUIMode = true -- 1606
			end -- 1606
		end -- 1602
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1608
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1609
			allEntries.mobileControl.pendingUIMode = nil -- 1610
			applyUIMode(nextMode) -- 1611
		end -- 1608
		if mobileMode and not connected then -- 1612
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1613
				local _list_0 = getMobileFeedEntries() -- 1614
				for _index_0 = 1, #_list_0 do -- 1614
					local entry = _list_0[_index_0] -- 1614
					if entry.fileName == allEntries.importFocusedFile then -- 1615
						feedHost:emit("RestoreFeedEntry", entry) -- 1616
						allEntries.importReveal = false -- 1617
						break -- 1618
					end -- 1615
				end -- 1614
			end -- 1613
			if isInEntry and not feedHost then -- 1619
				applyUIMode(true) -- 1619
			end -- 1619
			return -- 1620
		end -- 1612
		if App.fpsLimited ~= config.fpsLimited then -- 1621
			config.fpsLimited = App.fpsLimited -- 1622
		end -- 1621
		if App.targetFPS ~= config.targetFPS then -- 1623
			config.targetFPS = App.targetFPS -- 1624
		end -- 1623
		if View.vsync ~= config.vsync then -- 1625
			config.vsync = View.vsync -- 1626
		end -- 1625
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1627
			config.fixedFPS = Director.scheduler.fixedFPS -- 1628
		end -- 1627
		if Director.profilerSending ~= config.webProfiler then -- 1629
			config.webProfiler = Director.profilerSending -- 1630
		end -- 1629
		if urlClicked then -- 1631
			local _, result = coroutine.resume(urlClicked) -- 1632
			if result then -- 1633
				coroutine.close(urlClicked) -- 1634
				urlClicked = nil -- 1635
			end -- 1633
		end -- 1631
		if not isInEntry then -- 1636
			return -- 1636
		end -- 1636
		local zh = useChinese -- 1637
		local themeColor = App.themeColor -- 1638
		if connected then -- 1639
			local width, height -- 1640
			do -- 1640
				local _obj_0 = App.visualSize -- 1640
				width, height = _obj_0.width, _obj_0.height -- 1640
			end -- 1640
			SetNextWindowBgAlpha(0.5) -- 1641
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1642
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1643
				Separator() -- 1644
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1645
				if iconTex then -- 1646
					Image(icon, Vec2(24, 24)) -- 1647
					SameLine() -- 1648
				end -- 1646
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1649
				TextColored(descColor, slogon) -- 1650
				return Separator() -- 1651
			end) -- 1643
			return -- 1652
		end -- 1639
		if not showEntry then -- 1653
			return -- 1653
		end -- 1653
		local fullWidth, height -- 1655
		do -- 1655
			local _obj_0 = App.visualSize -- 1655
			fullWidth, height = _obj_0.width, _obj_0.height -- 1655
		end -- 1655
		local width = math.min(MaxWidth, fullWidth) -- 1656
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1657
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1658
		SetNextWindowPos(Vec2.zero) -- 1659
		SetNextWindowBgAlpha(0) -- 1660
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1661
		do -- 1662
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1663
				return Begin("Dora Dev", windowFlags, function() -- 1664
					Dummy(Vec2(fullWidth - 20, 0)) -- 1665
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1666
					SameLine() -- 1667
					if Button(zh and "Go 模式" or "Go Mode") then -- 1668
						setUIMode("mobile") -- 1669
					end -- 1668
					if fullWidth >= 540 then -- 1670
						SameLine() -- 1671
						Dummy(Vec2(fullWidth - 540, 0)) -- 1672
						SameLine() -- 1673
						SetNextItemWidth(zh and -95 or -140) -- 1674
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1675
							"AutoSelectAll" -- 1675
						}) then -- 1675
							config.filter = filterBuf.text -- 1676
							allEntries.importFocusedFile = nil -- 1677
							allEntries.importReveal = false -- 1678
						end -- 1675
						SameLine() -- 1679
						if Button(zh and '下载' or 'Download') then -- 1680
							ImGui.OpenPopup("project-download") -- 1680
						end -- 1680
						ImGui.BeginPopup("project-download", function() -- 1681
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1682
								emit("RepositoryImport", nil) -- 1683
							end -- 1682
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1684
								allClear() -- 1685
								return enterDemoEntry({ -- 1687
									entryName = "ResourceDownloader", -- 1687
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1688
								}) -- 1686
							end -- 1684
						end) -- 1681
					end -- 1670
					return Separator() -- 1689
				end) -- 1664
			end) -- 1663
		end -- 1662
		allEntries.anyEntryMatched = false -- 1691
		SetNextWindowPos(Vec2(0, 50)) -- 1692
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1693
		local scrollbarSize <const> = 25 -- 1695
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1696
		do -- 1697
			return PushStyleColor("WindowBg", transparant, function() -- 1698
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1699
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1700
						return PushStyleVar("Alpha", 1, function() -- 1701
							return Begin("Content", windowFlags, function() -- 1702
								local DemoViewWidth <const> = 220 -- 1703
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1704
								if filterText then -- 1705
									filterText = filterText:lower() -- 1705
								end -- 1705
								if App.platform == "Emscripten" then -- 1706
									Dora.globals.webProjects.draw(zh, themeColor) -- 1707
									allEntries.anyEntryMatched = true -- 1708
								end -- 1706
								if #gamesInDev > 0 then -- 1709
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1710
									Columns(columns, false) -- 1711
									local realViewWidth = GetColumnWidth() - 50 -- 1712
									for _index_0 = 1, #gamesInDev do -- 1713
										local game = gamesInDev[_index_0] -- 1713
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1714
										local displayName = getEntryTitle(game) -- 1722
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1723
											allEntries.anyEntryMatched = true -- 1724
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1725
											SameLine() -- 1726
											if allEntries.importFocusedFile == fileName then -- 1727
												PushStyleColor("Text", themeColor, function() -- 1728
													return TextWrapped(displayName) -- 1728
												end) -- 1728
											else -- 1730
												TextWrapped(displayName) -- 1730
											end -- 1727
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1731
												ImGui.SetScrollHereY(0.5) -- 1732
												allEntries.importReveal = false -- 1733
											end -- 1731
											if columns > 1 then -- 1734
												if bannerFile and bannerTex then -- 1735
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1736
													local displayWidth <const> = realViewWidth -- 1737
													texHeight = displayWidth * texHeight / texWidth -- 1738
													texWidth = displayWidth -- 1739
													Dummy(Vec2.zero) -- 1740
													SameLine() -- 1741
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1742
												end -- 1735
											else -- 1744
												if bannerFile and bannerTex then -- 1744
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1745
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1746
													local sizing = 0.8 -- 1747
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1748
													texWidth = displayWidth * sizing -- 1749
													if texWidth > 500 then -- 1750
														sizing = 0.6 -- 1751
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1752
														texWidth = displayWidth * sizing -- 1753
													end -- 1750
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1754
													Dummy(Vec2(padding, 0)) -- 1755
													SameLine() -- 1756
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1757
												end -- 1744
											end -- 1734
											if game.needsBuild then -- 1758
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1759
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1760
												enterDemoEntry(game) -- 1761
											end -- 1758
											if #tests == 0 and #examples == 0 then -- 1762
												allEntries.thinSep() -- 1763
											end -- 1762
											NextColumn() -- 1764
										end -- 1723
										local showSep = false -- 1765
										if #examples > 0 then -- 1766
											local showExample = false -- 1767
											for _index_1 = 1, #examples do -- 1768
												local _des_0 = examples[_index_1] -- 1768
												local entryName = _des_0.entryName -- 1768
												if allEntries.match(entryName) then -- 1769
													showExample = true -- 1769
													break -- 1769
												end -- 1769
											end -- 1768
											if showExample then -- 1770
												showSep = true -- 1771
												Columns(1, false) -- 1772
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1773
												SameLine() -- 1774
												local opened -- 1775
												if (filterText ~= nil) then -- 1775
													opened = showExample -- 1775
												else -- 1775
													opened = false -- 1775
												end -- 1775
												if game.exampleOpen == nil then -- 1776
													game.exampleOpen = opened -- 1776
												end -- 1776
												SetNextItemOpen(game.exampleOpen) -- 1777
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1778
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1779
														Columns(maxColumns, false) -- 1780
														for _index_1 = 1, #examples do -- 1781
															local example = examples[_index_1] -- 1781
															local entryName = example.entryName -- 1782
															if not allEntries.match(entryName) then -- 1783
																goto _continue_0 -- 1783
															end -- 1783
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1784
																if Button(entryName, Vec2(-1, 40)) then -- 1785
																	enterDemoEntry(example) -- 1786
																end -- 1785
																return NextColumn() -- 1787
															end) -- 1784
															opened = true -- 1788
															::_continue_0:: -- 1782
														end -- 1781
													end) -- 1779
												end) -- 1778
												game.exampleOpen = opened -- 1789
											end -- 1770
										end -- 1766
										if #tests > 0 then -- 1790
											local showTest = false -- 1791
											for _index_1 = 1, #tests do -- 1792
												local _des_0 = tests[_index_1] -- 1792
												local entryName = _des_0.entryName -- 1792
												if allEntries.match(entryName) then -- 1793
													showTest = true -- 1793
													break -- 1793
												end -- 1793
											end -- 1792
											if showTest then -- 1794
												showSep = true -- 1795
												Columns(1, false) -- 1796
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1797
												SameLine() -- 1798
												local opened -- 1799
												if (filterText ~= nil) then -- 1799
													opened = showTest -- 1799
												else -- 1799
													opened = false -- 1799
												end -- 1799
												if game.testOpen == nil then -- 1800
													game.testOpen = opened -- 1800
												end -- 1800
												SetNextItemOpen(game.testOpen) -- 1801
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1802
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1803
														Columns(maxColumns, false) -- 1804
														for _index_1 = 1, #tests do -- 1805
															local test = tests[_index_1] -- 1805
															local entryName = test.entryName -- 1806
															if not allEntries.match(entryName) then -- 1807
																goto _continue_0 -- 1807
															end -- 1807
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1808
																if Button(entryName, Vec2(-1, 40)) then -- 1809
																	enterDemoEntry(test) -- 1810
																end -- 1809
																return NextColumn() -- 1811
															end) -- 1808
															opened = true -- 1812
															::_continue_0:: -- 1806
														end -- 1805
													end) -- 1803
												end) -- 1802
												game.testOpen = opened -- 1813
											end -- 1794
										end -- 1790
										if showSep then -- 1814
											Columns(1, false) -- 1815
											allEntries.thinSep() -- 1816
											Columns(columns, false) -- 1817
										end -- 1814
									end -- 1713
								end -- 1709
								if #doraTools > 0 then -- 1818
									local showTool = false -- 1819
									for _index_0 = 1, #doraTools do -- 1820
										local tool = doraTools[_index_0] -- 1820
										local displayName = getEntryTitle(tool) -- 1821
										if allEntries.match(displayName) then -- 1822
											showTool = true -- 1822
											break -- 1822
										end -- 1822
									end -- 1820
									if not showTool then -- 1823
										goto endEntry -- 1823
									end -- 1823
									Columns(1, false) -- 1824
									TextColored(themeColor, "Dora SSR:") -- 1825
									SameLine() -- 1826
									Text(zh and "开发支持" or "Development Support") -- 1827
									Separator() -- 1828
									if #doraTools > 0 then -- 1829
										local opened -- 1830
										if (filterText ~= nil) then -- 1830
											opened = showTool -- 1830
										else -- 1830
											opened = false -- 1830
										end -- 1830
										SetNextItemOpen(toolOpen) -- 1831
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1832
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1833
												Columns(maxColumns, false) -- 1834
												for _index_0 = 1, #doraTools do -- 1835
													local tool = doraTools[_index_0] -- 1835
													local displayName = getEntryTitle(tool) -- 1836
													if not allEntries.match(displayName) then -- 1837
														goto _continue_0 -- 1837
													end -- 1837
													if Button(displayName, Vec2(-1, 40)) then -- 1838
														enterDemoEntry(tool) -- 1839
													end -- 1838
													NextColumn() -- 1840
													::_continue_0:: -- 1836
												end -- 1835
												Columns(1, false) -- 1841
												opened = true -- 1842
											end) -- 1833
										end) -- 1832
										toolOpen = opened -- 1843
									end -- 1829
								end -- 1818
								::endEntry:: -- 1844
								if not allEntries.anyEntryMatched then -- 1845
									SetNextWindowBgAlpha(0) -- 1846
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1847
									Begin("Entries Not Found", displayWindowFlags, function() -- 1848
										Separator() -- 1849
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1850
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1851
										return Separator() -- 1852
									end) -- 1848
								end -- 1845
								Columns(1, false) -- 1853
								Dummy(Vec2(100, 80)) -- 1854
								return ScrollWhenDraggingOnVoid() -- 1855
							end) -- 1702
						end) -- 1701
					end) -- 1700
				end) -- 1699
			end) -- 1698
		end -- 1697
	end) -- 1591
end -- 1578
if not (App.platform == "Emscripten") then -- 1860
	local sceneModuleCache = moduleCache -- 1861
	moduleCache = { } -- 1862
	webStatus = oldRequire("Script.Dev.WebServer") -- 1863
	moduleCache = sceneModuleCache -- 1864
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1865
		thread(function() -- 1866
			wait(function() -- 1867
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1867
			end) -- 1867
			if App.webIDEEnabled then -- 1868
				return emit("AppWebView", "/ide/show", true) -- 1868
			end -- 1868
		end) -- 1866
	end -- 1865
end -- 1860
local _anon_func_6 = function(saved) -- 1891
	local _val_0 = saved.kind -- 1891
	return "local" == _val_0 or "discover" == _val_0 -- 1891
end -- 1891
local _anon_func_7 = function(saved) -- 1895
	local _val_0 = saved.activeTab -- 1895
	return "local" == _val_0 or "discover" == _val_0 -- 1895
end -- 1895
local _anon_func_8 = function(webStatus) -- 2093
	if webStatus ~= nil then -- 2093
		return webStatus.url -- 2093
	end -- 2093
	return nil -- 2093
end -- 2093
startMobileUI = function() -- 1870
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1871
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1872
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1873
	local getMobileFeedResources -- 1874
	do -- 1874
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1874
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1874
	end -- 1874
	local loadCachedCatalog -- 1875
	do -- 1875
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1875
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1875
	end -- 1875
	local getResourceInstallPath, getInstalledCatalogResource -- 1876
	do -- 1876
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1876
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1876
	end -- 1876
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1877
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1878
	local feedOptions = nil -- 1879
	local mobileLaunchErrors = { } -- 1880
	local withMobileLaunchErrors -- 1881
	withMobileLaunchErrors = function(items) -- 1881
		for _index_0 = 1, #items do -- 1882
			local item = items[_index_0] -- 1882
			item.launchError = mobileLaunchErrors[item.id] -- 1883
		end -- 1882
		return items -- 1884
	end -- 1881
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1885
	local loadRememberedMobileFeedState -- 1886
	loadRememberedMobileFeedState = function() -- 1886
		local raw = rememberedMobileFeedData -- 1887
		if not (type(raw) == "string" and raw ~= "") then -- 1888
			return -- 1888
		end -- 1888
		local ok, saved = pcall(json.decode, raw) -- 1889
		if not (ok and type(saved) == "table") then -- 1890
			return -- 1890
		end -- 1890
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1891
			local state = { -- 1892
				activeTab = saved.kind -- 1892
			} -- 1892
			state[saved.kind] = saved -- 1893
			return state -- 1894
		end -- 1891
		local state = { -- 1895
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1895
		} -- 1895
		local _list_0 = { -- 1896
			"local", -- 1896
			"discover" -- 1896
		} -- 1896
		for _index_0 = 1, #_list_0 do -- 1896
			local kind = _list_0[_index_0] -- 1896
			local entry = saved[kind] -- 1897
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1898
				state[kind] = entry -- 1898
			end -- 1898
		end -- 1896
		return state -- 1899
	end -- 1886
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1900
		activeTab = "local" -- 1900
	} -- 1900
	local rememberMobileFeedEntry -- 1901
	rememberMobileFeedEntry = function(entry) -- 1901
		rememberedMobileFeedState.activeTab = entry.kind -- 1902
		rememberedMobileFeedState[entry.kind] = { -- 1904
			id = entry.id, -- 1904
			kind = entry.kind, -- 1905
			workDir = entry.workDir, -- 1906
			fileName = entry.fileName -- 1907
		} -- 1903
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1909
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1910
		local data = rememberedMobileFeedData -- 1911
		return thread(function() -- 1912
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1912
				{ -- 1912
					data -- 1912
				} -- 1912
			}) -- 1912
		end) -- 1912
	end -- 1901
	local restartMobileFeed -- 1913
	restartMobileFeed = function(entry) -- 1913
		if feedHost then -- 1914
			feedHost:removeFromParent(true) -- 1914
		end -- 1914
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1915
		local initialEntries = { } -- 1916
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1917
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1918
		feedOptions.initialEntries = initialEntries -- 1919
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1920
	end -- 1913
	local startMobilePlay -- 1921
	startMobilePlay = function(entry, resumeRemix) -- 1921
		if resumeRemix == nil then -- 1921
			resumeRemix = false -- 1921
		end -- 1921
		if HttpServer.wsConnectionCount > 0 then -- 1922
			return -- 1922
		end -- 1922
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1923
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1924
			if resumeRemix and remixHost and remixHost.parent then -- 1925
				remixHost.visible = true -- 1926
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1927
			else -- 1929
				restartMobileFeed(entry) -- 1929
			end -- 1925
			return -- 1930
		end -- 1923
		local originFeed = feedHost -- 1931
		local originRemix = resumeRemix and remixHost or nil -- 1932
		if originRemix then -- 1933
			originRemix.visible = false -- 1934
		else -- 1936
			if remixHost then -- 1936
				remixHost:removeFromParent(true) -- 1936
			end -- 1936
			remixHost = nil -- 1937
		end -- 1933
		mobileLaunchErrors[entry.id] = nil -- 1938
		entry.launchError = nil -- 1939
		local playActive = true -- 1940
		local playHost = nil -- 1941
		local restoreMobileFeed -- 1942
		restoreMobileFeed = function() -- 1942
			if not playActive then -- 1943
				return -- 1943
			end -- 1943
			playActive = false -- 1944
			if playHost and playHost.parent then -- 1946
				playHost:removeFromParent(true) -- 1946
			end -- 1946
			playHost = nil -- 1947
			if not isInEntry then -- 1948
				allClear() -- 1948
			end -- 1948
			isInEntry = true -- 1949
			currentEntry = nil -- 1950
			if originRemix and originRemix.parent and mobileMode then -- 1951
				originRemix.visible = true -- 1952
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1953
			else -- 1955
				return restartMobileFeed(entry) -- 1955
			end -- 1951
		end -- 1942
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1957
			onExit = function() -- 1957
				return restoreMobileFeed() -- 1957
			end, -- 1957
			onRuntimeError = function() -- 1958
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1959
				return restoreMobileFeed() -- 1960
			end -- 1958
		})) -- 1956
		return thread(function() -- 1962
			local launchEntry -- 1966
			if entry.projectKind then -- 1966
				launchEntry = { -- 1967
					fileName = entry.fileName, -- 1967
					workDir = entry.launchDir, -- 1967
					projectKind = entry.projectKind, -- 1967
					needsBuild = entry.needsBuild -- 1967
				} -- 1967
			else -- 1969
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1969
			end -- 1966
			local runId = allEntries.runId + 1 -- 1970
			local success, err = enterEntryAsync(launchEntry) -- 1971
			if not playActive then -- 1972
				return -- 1972
			end -- 1972
			if success and not err then -- 1973
				local transition = oldRequire("Script.Dev.RunTransition") -- 1974
				success, err = transition.waitForFrameAsync({ -- 1975
					getCurrentEntryStatus = getCurrentEntryStatus -- 1975
				}, runId) -- 1975
			end -- 1973
			if not playActive then -- 1976
				return -- 1976
			end -- 1976
			if success and not err then -- 1977
				if originFeed and originFeed.parent then -- 1978
					originFeed.visible = false -- 1978
				end -- 1978
				return -- 1979
			end -- 1977
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1980
			return restoreMobileFeed() -- 1981
		end) -- 1962
	end -- 1921
	feedOptions = { -- 1983
		takeReceivedFile = function() -- 1983
			if allEntries.pendingPackagePath then -- 1984
				local path = allEntries.pendingPackagePath -- 1985
				allEntries.pendingPackagePath = nil -- 1986
				return path -- 1987
			end -- 1984
			return App:takeReceivedFile() -- 1988
		end, -- 1983
		onSwitchMode = function() -- 1989
			if HttpServer.wsConnectionCount == 0 then -- 1989
				allEntries.mobileControl.pendingUIMode = false -- 1989
			end -- 1989
		end, -- 1989
		onShutdown = shutdownEngine, -- 1990
		deleteProject = function(entry) -- 1991
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1992
				return false -- 1992
			end -- 1992
			for _index_0 = 1, #gamesInDev do -- 1994
				local game = gamesInDev[_index_0] -- 1994
				local path = game.projectPath -- 1995
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1996
					goto _continue_0 -- 1996
				end -- 1996
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1997
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1998
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1999
					return false -- 1999
				end -- 1999
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2000
					return false -- 2000
				end -- 2000
				local trash = Path(Content.writablePath, ".trash") -- 2001
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2003
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2004
					return false -- 2004
				end -- 2004
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2005
					return false -- 2005
				end -- 2005
				if Content:exist(target) then -- 2006
					return false -- 2006
				end -- 2006
				if not Content:move(path, target) then -- 2007
					return false -- 2007
				end -- 2007
				updateEntries() -- 2008
				do -- 2009
					return true -- 2009
				end -- 2009
				::_continue_0:: -- 1995
			end -- 1994
			return false -- 2010
		end, -- 1991
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2011
		getLocalEntries = function(importedProjectPath) -- 2012
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2013
			feedOptions.dirtyProjectPath = nil -- 2014
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2015
			local cached = loadCachedCatalog() -- 2016
			if cached.success and cached.snapshot then -- 2017
				for _index_0 = 1, #items do -- 2018
					local entry = items[_index_0] -- 2018
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2019
					if resource then -- 2020
						entry.resource = resource -- 2021
						entry.catalogCommit = cached.snapshot.commit -- 2022
					end -- 2020
				end -- 2018
			end -- 2017
			return items -- 2023
		end, -- 2012
		syncDiscover = function(onProgress, onDone, force) -- 2024
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2024
		end, -- 2024
		getDiscoverEntries = function() -- 2025
			local cached = loadCachedCatalog() -- 2026
			if not (cached.success and cached.snapshot) then -- 2027
				return { } -- 2027
			end -- 2027
			local items = { } -- 2028
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2029
			for _index_0 = 1, #_list_0 do -- 2029
				local resource = _list_0[_index_0] -- 2029
				local installed = lifecycle.isMobileResourceReady(resource) -- 2030
				local installPath = getResourceInstallPath(resource.id) -- 2031
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2032
				items[#items + 1] = { -- 2034
					id = resource.id, -- 2034
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2035
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2036
					kind = "discover", -- 2037
					bannerFile = resource.bannerPath, -- 2038
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2039
					sourceUrl = resource.versions[1].sources[1].url, -- 2040
					workDir = installed and installPath or nil, -- 2041
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2042
					installed = installed, -- 2043
					importOnly = importOnly, -- 2044
					resource = resource, -- 2045
					catalogCommit = cached.snapshot.commit, -- 2046
					launchError = mobileLaunchErrors[resource.id] -- 2047
				} -- 2033
			end -- 2029
			return items -- 2049
		end, -- 2025
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2050
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2051
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2052
			end), repairIncomplete, isCanceled) -- 2051
		end, -- 2050
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2054
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2055
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2056
			end), isCanceled) -- 2055
		end, -- 2054
		createProject = function(name, language) -- 2058
			local result = projectCreate.createMobileProject(name, language) -- 2059
			if not result.success then -- 2060
				return result -- 2060
			end -- 2060
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2061
			for _index_0 = 1, #_list_0 do -- 2061
				local entry = _list_0[_index_0] -- 2061
				if entry.workDir == result.workDir then -- 2062
					return { -- 2063
						success = true, -- 2063
						entry = entry -- 2063
					} -- 2063
				end -- 2062
			end -- 2061
			return { -- 2064
				success = false, -- 2064
				error = "created-project-not-found" -- 2064
			} -- 2064
		end, -- 2058
		onPlay = function(entry) -- 2065
			return startMobilePlay(entry) -- 2065
		end, -- 2065
		onRemix = function(entry, createProject) -- 2066
			if HttpServer.wsConnectionCount > 0 then -- 2067
				return -- 2067
			end -- 2067
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2068
			local originFeed = feedHost -- 2069
			feedHost.visible = false -- 2070
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2072
				entry = entry, -- 2072
				createProject = createProject, -- 2073
				onProjectChanged = function(current) -- 2074
					feedOptions.dirtyProjectPath = current.workDir -- 2074
				end, -- 2074
				onBack = function() -- 2075
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2076
						if entry.workDir then -- 2077
							originFeed:emit("RestoreFeedEntry", entry) -- 2077
						end -- 2077
						originFeed.visible = true -- 2078
					end -- 2076
				end, -- 2075
				onPlay = function(current) -- 2079
					return startMobilePlay(current, true) -- 2079
				end -- 2079
			})) -- 2071
		end -- 2066
	} -- 1982
	if not (App.platform == "Emscripten") then -- 2082
		feedOptions.onOpenWebIDE = function() -- 2083
			if HttpServer.wsConnectionCount > 0 then -- 2084
				return -- 2084
			end -- 2084
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2085
			return trackMobileHost(panel.startMobileWebIDE({ -- 2087
				getState = function() -- 2087
					local code = getAuthCode() -- 2088
					local now = os.time() -- 2089
					local pending = AuthSession.getPending() -- 2090
					if pending and now >= pending.expiresAt then -- 2091
						pending = nil -- 2091
					end -- 2091
					return { -- 2093
						url = _anon_func_8(webStatus), -- 2093
						pin = code, -- 2094
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2095
						pending = pending -- 2096
					} -- 2092
				end, -- 2087
				approve = AuthSession.approvePending -- 2098
			})) -- 2086
		end -- 2083
	end -- 2082
	return restartMobileFeed() -- 2100
end -- 1870
if mobileMode then -- 2102
	applyUIMode(true) -- 2102
end -- 2102
return _module_0 -- 1
