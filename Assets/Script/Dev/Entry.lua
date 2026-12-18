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
allEntries.projectEntry = function(root, project, noPreview) -- 306
	project = Director:findProjectEntry(root) or project -- 307
	local projectPath = root -- 308
	local fileName, workDir = project.file, project.root -- 309
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 310
	local repo = nil -- 311
	if Content:exist(repoFile) then -- 312
		local str = Content:load(repoFile) -- 313
		if str then -- 313
			repo = json.decode(str) -- 314
		end -- 313
	end -- 312
	local entryName = Path:getName(root) -- 315
	local examples = { } -- 316
	local tests = { } -- 317
	local examplePath = Path(workDir, "Example") -- 318
	if Content:exist(examplePath) then -- 319
		local _list_0 = getFileEntries(examplePath) -- 320
		for _index_0 = 1, #_list_0 do -- 320
			local _des_0 = _list_0[_index_0] -- 320
			local name, ePath = _des_0.entryName, _des_0.fileName -- 320
			local entry = { -- 322
				entryName = name, -- 322
				fileName = Path(examplePath, ePath), -- 323
				workDir = workDir -- 324
			} -- 321
			examples[#examples + 1] = entry -- 326
		end -- 320
	end -- 319
	local testPath = Path(workDir, "Test") -- 327
	if Content:exist(testPath) then -- 328
		local _list_0 = getFileEntries(testPath) -- 329
		for _index_0 = 1, #_list_0 do -- 329
			local _des_0 = _list_0[_index_0] -- 329
			local name, tPath = _des_0.entryName, _des_0.fileName -- 329
			local entry = { -- 331
				entryName = name, -- 331
				fileName = Path(testPath, tPath), -- 332
				workDir = workDir -- 333
			} -- 330
			tests[#tests + 1] = entry -- 335
		end -- 329
	end -- 328
	local entry = { -- 336
		entryName = entryName, -- 336
		fileName = fileName, -- 336
		projectPath = projectPath, -- 336
		workDir = workDir, -- 336
		examples = examples, -- 336
		tests = tests, -- 336
		repo = repo, -- 336
		projectKind = project.kind, -- 336
		needsBuild = project.needsBuild -- 336
	} -- 336
	local bannerFile -- 337
	do -- 337
		local _val_0 -- 337
		repeat -- 337
			if noPreview then -- 338
				_val_0 = nil -- 338
				break -- 338
			end -- 338
			if not config.showPreview then -- 339
				_val_0 = nil -- 339
				break -- 339
			end -- 339
			local f = Path(projectPath, ".dora", "banner.jpg") -- 340
			if Content:exist(f) then -- 341
				_val_0 = f -- 341
				break -- 341
			end -- 341
			f = Path(projectPath, ".dora", "banner.png") -- 342
			if Content:exist(f) then -- 343
				_val_0 = f -- 343
				break -- 343
			end -- 343
			f = Path(projectPath, "Image", "banner.jpg") -- 344
			if Content:exist(f) then -- 345
				_val_0 = f -- 345
				break -- 345
			end -- 345
			f = Path(projectPath, "Image", "banner.png") -- 346
			if Content:exist(f) then -- 347
				_val_0 = f -- 347
				break -- 347
			end -- 347
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 348
			if Content:exist(f) then -- 349
				_val_0 = f -- 349
				break -- 349
			end -- 349
		until true -- 337
		bannerFile = _val_0 -- 337
	end -- 337
	if bannerFile then -- 351
		entry.bannerFile = bannerFile -- 354
		thread(function() -- 355
			if Cache:loadAsync(bannerFile) then -- 356
				local bannerTex = Texture2D(bannerFile) -- 357
				if bannerTex then -- 357
					entry.bannerTex = bannerTex -- 358
				end -- 357
			end -- 356
		end) -- 355
	end -- 351
	return entry -- 359
end -- 306
local _anon_func_1 = function(relative) -- 382
	local _val_0 = relative:sub(1, 3) -- 382
	return not ("../" == _val_0 or "..\\" == _val_0) -- 382
end -- 382
allEntries.scanDir = function(path, dir, noPreview) -- 361
	if noPreview == nil then -- 361
		noPreview = false -- 361
	end -- 361
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 362
		return { } -- 362
	end -- 362
	local root = Path(path, dir) -- 363
	do -- 364
		local project = Director:findProjectEntry(root, false, true) -- 364
		if project then -- 364
			return { -- 365
				allEntries.projectEntry(root, project, noPreview) -- 365
			} -- 365
		end -- 364
	end -- 364
	local dirs = Set({ }) -- 368
	local candidates = { } -- 369
	local _list_0 = Content:getAllFiles(root) -- 370
	for _index_0 = 1, #_list_0 do -- 370
		local file = _list_0[_index_0] -- 370
		local relative = Path:getPath(file) -- 371
		while relative ~= "" and not dirs[relative] do -- 372
			dirs[relative] = true -- 373
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 374
				candidates[#candidates + 1] = Path(root, relative) -- 375
			end -- 374
			relative = Path:getPath(relative) -- 376
		end -- 372
	end -- 370
	table.sort(candidates) -- 377
	local entries = { } -- 378
	for _index_0 = 1, #candidates do -- 379
		local candidate = candidates[_index_0] -- 379
		local insideProject -- 380
		for _index_1 = 1, #entries do -- 380
			local entry = entries[_index_1] -- 380
			local relative = Path:getRelative(candidate, entry.projectPath) -- 381
			if relative ~= "" and relative ~= ".." and _anon_func_1(relative) and not Content:isAbsolutePath(relative) then -- 382
				insideProject = true -- 382
				break -- 382
			end -- 382
		end -- 380
		if insideProject then -- 383
			goto _continue_0 -- 383
		end -- 383
		local project = Director:findProjectEntry(candidate, false, true) -- 384
		if project then -- 384
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 385
		end -- 384
		::_continue_0:: -- 380
	end -- 379
	return entries -- 386
end -- 361
local getProjectEntries -- 388
getProjectEntries = function(path, noPreview) -- 388
	if noPreview == nil then -- 388
		noPreview = false -- 388
	end -- 388
	local entries = { } -- 389
	local _list_0 = Content:getDirs(path) -- 390
	for _index_0 = 1, #_list_0 do -- 390
		local dir = _list_0[_index_0] -- 390
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 391
		for _index_1 = 1, #_list_1 do -- 391
			local entry = _list_1[_index_1] -- 391
			entries[#entries + 1] = entry -- 392
		end -- 391
	end -- 390
	table.sort(entries, function(a, b) -- 393
		return a.entryName < b.entryName -- 393
	end) -- 393
	return entries -- 394
end -- 388
_module_0["getProjectEntries"] = getProjectEntries -- 388
local gamesInDev -- 396
local doraTools -- 397
local isToolEntry -- 399
isToolEntry = function(entry) -- 399
	do -- 400
		local _type_0 = type(entry) -- 400
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 400
		if _tab_0 then -- 400
			local categories -- 400
			do -- 400
				local _obj_0 = entry.repo -- 400
				local _type_1 = type(_obj_0) -- 400
				if "table" == _type_1 or "userdata" == _type_1 then -- 400
					categories = _obj_0.categories -- 400
				end -- 400
			end -- 400
			if categories ~= nil then -- 400
				for _index_0 = 1, #categories do -- 401
					local category = categories[_index_0] -- 401
					if "string" == type(category) and category:lower() == "tool" then -- 402
						return true -- 403
					end -- 402
				end -- 401
			end -- 400
		end -- 400
	end -- 400
	return false -- 399
end -- 399
local getEntryTitle -- 405
getEntryTitle = function(entry) -- 405
	local title -- 406
	do -- 406
		local repo = entry.repo -- 406
		if repo then -- 406
			if repo.title and "table" == type(repo.title) then -- 407
				if useChinese then -- 408
					title = repo.title.zh -- 408
				else -- 408
					title = repo.title.en -- 408
				end -- 408
			end -- 407
		end -- 406
	end -- 406
	if title ~= nil then -- 409
		return title -- 409
	else -- 409
		return entry.entryName -- 409
	end -- 409
end -- 405
allEntries.rebuildEntries = function() -- 411
	gamesInDev = { } -- 412
	do -- 413
		local _accum_0 = { } -- 413
		local _len_0 = 1 -- 413
		local _list_0 = allEntries.builtinTools -- 413
		for _index_0 = 1, #_list_0 do -- 413
			local tool = _list_0[_index_0] -- 413
			_accum_0[_len_0] = tool -- 413
			_len_0 = _len_0 + 1 -- 413
		end -- 413
		doraTools = _accum_0 -- 413
	end -- 413
	local _list_0 = allEntries.projectEntries -- 414
	for _index_0 = 1, #_list_0 do -- 414
		local entry = _list_0[_index_0] -- 414
		if isToolEntry(entry) then -- 415
			entry.kind = "tool" -- 416
			doraTools[#doraTools + 1] = entry -- 417
		else -- 419
			entry.kind = "game" -- 419
			gamesInDev[#gamesInDev + 1] = entry -- 420
		end -- 415
	end -- 414
	for i = #allEntries, 1, -1 do -- 421
		allEntries[i] = nil -- 422
	end -- 421
	for _index_0 = 1, #gamesInDev do -- 423
		local game = gamesInDev[_index_0] -- 423
		allEntries[#allEntries + 1] = game -- 424
		local examples, tests = game.examples, game.tests -- 425
		for _index_1 = 1, #examples do -- 426
			local example = examples[_index_1] -- 426
			allEntries[#allEntries + 1] = example -- 427
		end -- 426
		for _index_1 = 1, #tests do -- 428
			local test = tests[_index_1] -- 428
			allEntries[#allEntries + 1] = test -- 429
		end -- 428
	end -- 423
end -- 411
local updateEntries -- 431
updateEntries = function() -- 431
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 432
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 433
	local _list_0 = allEntries.builtinTools -- 434
	for _index_0 = 1, #_list_0 do -- 434
		local tool = _list_0[_index_0] -- 434
		tool.kind = "tool" -- 435
		tool.builtin = true -- 436
		if tool.entryName == "RepositoryImporter" then -- 437
			tool.repo = { -- 438
				title = { -- 438
					en = "Import repository", -- 438
					zh = "从仓库导入" -- 438
				} -- 438
			} -- 438
		end -- 437
	end -- 434
	return allEntries.rebuildEntries() -- 439
end -- 431
allEntries.refreshDirtyProjects = function() -- 441
	if not allEntries.hasDirty then -- 442
		return -- 442
	end -- 442
	local dirty = allEntries.dirty -- 443
	allEntries.dirty = { } -- 444
	allEntries.hasDirty = false -- 445
	for projectPath in pairs(dirty) do -- 446
		do -- 447
			local _accum_0 = { } -- 447
			local _len_0 = 1 -- 447
			local _list_0 = allEntries.projectEntries -- 447
			for _index_0 = 1, #_list_0 do -- 447
				local entry = _list_0[_index_0] -- 447
				if entry.projectPath ~= projectPath then -- 447
					_accum_0[_len_0] = entry -- 447
					_len_0 = _len_0 + 1 -- 447
				end -- 447
			end -- 447
			allEntries.projectEntries = _accum_0 -- 447
		end -- 447
		local parentPath = Path:getPath(projectPath) -- 448
		local dir = Path:getFilename(projectPath) -- 449
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 450
		for _index_0 = 1, #_list_0 do -- 450
			local entry = _list_0[_index_0] -- 450
			if entry.projectPath == projectPath then -- 451
				do -- 452
					local _obj_0 = allEntries.projectEntries -- 452
					_obj_0[#_obj_0 + 1] = entry -- 452
				end -- 452
				break -- 453
			end -- 451
		end -- 450
	end -- 446
	table.sort(allEntries.projectEntries, function(a, b) -- 454
		return a.entryName < b.entryName -- 454
	end) -- 454
	return allEntries.rebuildEntries() -- 455
end -- 441
updateEntries() -- 457
local getLaunchEntries -- 459
getLaunchEntries = function(refresh) -- 459
	if refresh == nil then -- 459
		refresh = false -- 459
	end -- 459
	if refresh then -- 460
		updateEntries() -- 460
	end -- 460
	local toInfo -- 461
	toInfo = function(entry, kind) -- 461
		local file = entry.fileName -- 462
		local projectRoot = entry.projectPath -- 463
		local asProj = not entry.builtin -- 464
		return { -- 466
			name = getEntryTitle(entry), -- 466
			file = file, -- 467
			projectRoot = projectRoot, -- 468
			kind = kind, -- 469
			asProj = asProj -- 470
		} -- 465
	end -- 461
	local games -- 472
	do -- 472
		local _accum_0 = { } -- 472
		local _len_0 = 1 -- 472
		for _index_0 = 1, #gamesInDev do -- 472
			local game = gamesInDev[_index_0] -- 472
			_accum_0[_len_0] = toInfo(game, "game") -- 472
			_len_0 = _len_0 + 1 -- 472
		end -- 472
		games = _accum_0 -- 472
	end -- 472
	local tools -- 473
	do -- 473
		local _accum_0 = { } -- 473
		local _len_0 = 1 -- 473
		for _index_0 = 1, #doraTools do -- 473
			local tool = doraTools[_index_0] -- 473
			_accum_0[_len_0] = toInfo(tool, "tool") -- 473
			_len_0 = _len_0 + 1 -- 473
		end -- 473
		tools = _accum_0 -- 473
	end -- 473
	return { -- 474
		games = games, -- 474
		tools = tools -- 474
	} -- 474
end -- 459
_module_0["getLaunchEntries"] = getLaunchEntries -- 459
local _anon_func_2 = function(entry, useChinese) -- 491
	local _obj_0 = entry.repo -- 491
	if _obj_0 ~= nil then -- 491
		local _obj_1 = _obj_0.description -- 491
		if _obj_1 ~= nil then -- 491
			return _obj_1[useChinese and "zh" or "en"] -- 491
		end -- 491
		return nil -- 491
	end -- 491
	return nil -- 491
end -- 491
local getMobileFeedEntries -- 476
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 476
	if refresh == nil then -- 476
		refresh = false -- 476
	end -- 476
	if dirtyProjectPath == nil then -- 476
		dirtyProjectPath = nil -- 476
	end -- 476
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 477
		allEntries.dirty[dirtyProjectPath] = true -- 478
		allEntries.hasDirty = true -- 479
	end -- 477
	if refresh then -- 480
		allEntries.dirty = { } -- 481
		allEntries.hasDirty = false -- 482
		updateEntries() -- 483
	else -- 485
		allEntries.refreshDirtyProjects() -- 485
	end -- 480
	local items = { } -- 486
	for _index_0 = 1, #gamesInDev do -- 487
		local entry = gamesInDev[_index_0] -- 487
		items[#items + 1] = { -- 489
			id = entry.entryName, -- 489
			title = getEntryTitle(entry), -- 490
			description = _anon_func_2(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 491
			fileName = entry.fileName, -- 492
			workDir = entry.projectPath, -- 493
			launchDir = entry.workDir, -- 494
			projectKind = entry.projectKind, -- 495
			bannerFile = entry.bannerFile, -- 496
			needsBuild = entry.needsBuild, -- 497
			kind = "local" -- 498
		} -- 488
	end -- 487
	return items -- 500
end -- 476
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 476
local doCompile -- 502
doCompile = function(minify) -- 502
	if building then -- 503
		return -- 503
	end -- 503
	building = true -- 504
	local startTime = App.runningTime -- 505
	local luaFiles = { } -- 506
	local yueFiles = { } -- 507
	local xmlFiles = { } -- 508
	local tlFiles = { } -- 509
	local writablePath = Content.writablePath -- 510
	local buildPaths = { -- 512
		{ -- 513
			Content.assetPath, -- 513
			Path(writablePath, ".build"), -- 514
			"" -- 515
		} -- 512
	} -- 511
	for _index_0 = 1, #gamesInDev do -- 518
		local _des_0 = gamesInDev[_index_0] -- 518
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 518
		if not (projectKind == "dora") then -- 519
			goto _continue_0 -- 519
		end -- 519
		local gamePath = Path:getRelative(projectPath, writablePath) -- 520
		buildPaths[#buildPaths + 1] = { -- 522
			Path(writablePath, gamePath), -- 522
			Path(writablePath, ".build", gamePath), -- 523
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 524
			gamePath -- 525
		} -- 521
		::_continue_0:: -- 519
	end -- 518
	for _index_0 = 1, #buildPaths do -- 526
		local _des_0 = buildPaths[_index_0] -- 526
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 526
		if not Content:exist(inputPath) then -- 527
			goto _continue_1 -- 527
		end -- 527
		local _list_0 = getAllFiles(inputPath, { -- 529
			"lua" -- 529
		}) -- 529
		for _index_1 = 1, #_list_0 do -- 529
			local file = _list_0[_index_1] -- 529
			luaFiles[#luaFiles + 1] = { -- 531
				file, -- 531
				Path(inputPath, file), -- 532
				Path(outputPath, file), -- 533
				gamePath -- 534
			} -- 530
		end -- 529
		local _list_1 = getAllFiles(inputPath, { -- 536
			yueext -- 536
		}) -- 536
		for _index_1 = 1, #_list_1 do -- 536
			local file = _list_1[_index_1] -- 536
			yueFiles[#yueFiles + 1] = { -- 538
				file, -- 538
				Path(inputPath, file), -- 539
				Path(outputPath, Path:replaceExt(file, "lua")), -- 540
				searchPath, -- 541
				gamePath -- 542
			} -- 537
		end -- 536
		local _list_2 = getAllFiles(inputPath, { -- 544
			"xml" -- 544
		}) -- 544
		for _index_1 = 1, #_list_2 do -- 544
			local file = _list_2[_index_1] -- 544
			xmlFiles[#xmlFiles + 1] = { -- 546
				file, -- 546
				Path(inputPath, file), -- 547
				Path(outputPath, Path:replaceExt(file, "lua")), -- 548
				gamePath -- 549
			} -- 545
		end -- 544
		local _list_3 = getAllFiles(inputPath, { -- 551
			"tl" -- 551
		}) -- 551
		for _index_1 = 1, #_list_3 do -- 551
			local file = _list_3[_index_1] -- 551
			if not file:match(".*%.d%.tl$") then -- 552
				tlFiles[#tlFiles + 1] = { -- 554
					file, -- 554
					Path(inputPath, file), -- 555
					Path(outputPath, Path:replaceExt(file, "lua")), -- 556
					searchPath, -- 557
					gamePath -- 558
				} -- 553
			end -- 552
		end -- 551
		::_continue_1:: -- 527
	end -- 526
	local paths -- 560
	do -- 560
		local _tbl_0 = { } -- 560
		local _list_0 = { -- 561
			luaFiles, -- 561
			yueFiles, -- 561
			xmlFiles, -- 561
			tlFiles -- 561
		} -- 561
		for _index_0 = 1, #_list_0 do -- 561
			local files = _list_0[_index_0] -- 561
			for _index_1 = 1, #files do -- 562
				local file = files[_index_1] -- 562
				_tbl_0[Path:getPath(file[3])] = true -- 560
			end -- 560
		end -- 560
		paths = _tbl_0 -- 560
	end -- 560
	for path in pairs(paths) do -- 564
		Content:mkdir(path) -- 564
	end -- 564
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 566
	local fileCount = 0 -- 567
	local errors = { } -- 568
	for _index_0 = 1, #yueFiles do -- 569
		local _des_0 = yueFiles[_index_0] -- 569
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 569
		local filename -- 570
		if gamePath then -- 570
			filename = Path(gamePath, file) -- 570
		else -- 570
			filename = file -- 570
		end -- 570
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 571
			if not codes then -- 572
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 573
				return -- 574
			end -- 572
			local success, result = LintYueGlobals(codes, globals) -- 575
			local yueCodes -- 576
			if not success then -- 577
				yueCodes = Content:load(input) -- 578
				if yueCodes then -- 578
					local CheckTIC80Code -- 579
					do -- 579
						local _obj_0 = require("Utils") -- 579
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 579
					end -- 579
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 580
					if isTIC80 then -- 581
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 582
					end -- 581
				end -- 578
			end -- 577
			if success then -- 583
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 584
			else -- 586
				if yueCodes then -- 586
					local globalErrors = { } -- 587
					for _index_1 = 1, #result do -- 588
						local _des_1 = result[_index_1] -- 588
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 588
						local countLine = 1 -- 589
						local code = "" -- 590
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 591
							if countLine == line then -- 592
								code = lineCode -- 593
								break -- 594
							end -- 592
							countLine = countLine + 1 -- 595
						end -- 591
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 596
					end -- 588
					if #globalErrors > 0 then -- 597
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 597
					end -- 597
				else -- 599
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 599
				end -- 586
				if #errors == 0 then -- 600
					return codes -- 600
				end -- 600
			end -- 583
		end, function(success) -- 571
			if success then -- 601
				print("Yue compiled: " .. tostring(filename)) -- 601
			end -- 601
			fileCount = fileCount + 1 -- 602
		end) -- 571
	end -- 569
	thread(function() -- 604
		for _index_0 = 1, #xmlFiles do -- 605
			local _des_0 = xmlFiles[_index_0] -- 605
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 605
			local filename -- 606
			if gamePath then -- 606
				filename = Path(gamePath, file) -- 606
			else -- 606
				filename = file -- 606
			end -- 606
			local sourceCodes = Content:loadAsync(input) -- 607
			local codes, err = xml.tolua(sourceCodes) -- 608
			if not codes then -- 609
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 610
			else -- 612
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 612
				print("Xml compiled: " .. tostring(filename)) -- 613
			end -- 609
			fileCount = fileCount + 1 -- 614
		end -- 605
	end) -- 604
	thread(function() -- 616
		for _index_0 = 1, #tlFiles do -- 617
			local _des_0 = tlFiles[_index_0] -- 617
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 617
			local filename -- 618
			if gamePath then -- 618
				filename = Path(gamePath, file) -- 618
			else -- 618
				filename = file -- 618
			end -- 618
			local sourceCodes = Content:loadAsync(input) -- 619
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 620
			if not codes then -- 621
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 622
			else -- 624
				Content:saveAsync(output, codes) -- 624
				print("Teal compiled: " .. tostring(filename)) -- 625
			end -- 621
			fileCount = fileCount + 1 -- 626
		end -- 617
	end) -- 616
	return thread(function() -- 628
		wait(function() -- 629
			return fileCount == totalFiles -- 629
		end) -- 629
		if minify then -- 630
			local _list_0 = { -- 631
				yueFiles, -- 631
				xmlFiles, -- 631
				tlFiles -- 631
			} -- 631
			for _index_0 = 1, #_list_0 do -- 631
				local files = _list_0[_index_0] -- 631
				for _index_1 = 1, #files do -- 631
					local file = files[_index_1] -- 631
					local output = Path:replaceExt(file[3], "lua") -- 632
					luaFiles[#luaFiles + 1] = { -- 634
						Path:replaceExt(file[1], "lua"), -- 634
						output, -- 635
						output -- 636
					} -- 633
				end -- 631
			end -- 631
			local FormatMini -- 638
			do -- 638
				local _obj_0 = require("luaminify") -- 638
				FormatMini = _obj_0.FormatMini -- 638
			end -- 638
			for _index_0 = 1, #luaFiles do -- 639
				local _des_0 = luaFiles[_index_0] -- 639
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 639
				if Content:exist(input) then -- 640
					local sourceCodes = Content:loadAsync(input) -- 641
					local res, err = FormatMini(sourceCodes) -- 642
					if res then -- 643
						Content:saveAsync(output, res) -- 644
						print("Minify: " .. tostring(file)) -- 645
					else -- 647
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 647
					end -- 643
				else -- 649
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 649
				end -- 640
			end -- 639
			package.loaded["luaminify.FormatMini"] = nil -- 650
			package.loaded["luaminify.ParseLua"] = nil -- 651
			package.loaded["luaminify.Scope"] = nil -- 652
			package.loaded["luaminify.Util"] = nil -- 653
		end -- 630
		local errorMessage = table.concat(errors, "\n") -- 654
		if errorMessage ~= "" then -- 655
			print(errorMessage) -- 655
		end -- 655
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 656
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 657
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 658
		Content:clearPathCache() -- 659
		teal.clear() -- 660
		yue.clear() -- 661
		building = false -- 662
	end) -- 628
end -- 502
local doClean -- 664
doClean = function() -- 664
	if building then -- 665
		return -- 665
	end -- 665
	local writablePath = Content.writablePath -- 666
	local targetDir = Path(writablePath, ".build") -- 667
	Content:clearPathCache() -- 668
	if Content:remove(targetDir) then -- 669
		return print("Cleaned: " .. tostring(targetDir)) -- 670
	end -- 669
end -- 664
local screenScale = 2.0 -- 672
local scaleContent = false -- 673
local isInEntry = true -- 674
local currentEntry = nil -- 675
local footerWindow = nil -- 677
local entryWindow = nil -- 678
local testingThread = nil -- 679
local mobileMode = config.mobileFeed -- 680
allEntries.mobileControl = { } -- 681
local feedHost = nil -- 682
local remixHost = nil -- 683
local startMobileUI = nil -- 684
allEntries.mobileControl.webControlled = false -- 685
allEntries.mobileControl.mobileHosts = { } -- 686
allEntries.mobileControl.suspendedMobileHosts = { } -- 687
local trackMobileHost -- 689
trackMobileHost = function(host) -- 689
	do -- 690
		local _accum_0 = { } -- 690
		local _len_0 = 1 -- 690
		local _list_0 = allEntries.mobileControl.mobileHosts -- 690
		for _index_0 = 1, #_list_0 do -- 690
			local item = _list_0[_index_0] -- 690
			if item.parent then -- 690
				_accum_0[_len_0] = item -- 690
				_len_0 = _len_0 + 1 -- 690
			end -- 690
		end -- 690
		allEntries.mobileControl.mobileHosts = _accum_0 -- 690
	end -- 690
	do -- 691
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 691
		_obj_0[#_obj_0 + 1] = host -- 691
	end -- 691
	return host -- 692
end -- 689
local clearMobileUI -- 694
clearMobileUI = function() -- 694
	local _list_0 = allEntries.mobileControl.mobileHosts -- 695
	for _index_0 = 1, #_list_0 do -- 695
		local host = _list_0[_index_0] -- 695
		if host.parent then -- 696
			host:removeFromParent(true) -- 696
		end -- 696
	end -- 695
	allEntries.mobileControl.mobileHosts = { } -- 697
	allEntries.mobileControl.suspendedMobileHosts = { } -- 698
	feedHost = nil -- 699
	remixHost = nil -- 700
end -- 694
local syncWebIDEControl -- 702
syncWebIDEControl = function() -- 702
	local connected = HttpServer.wsConnectionCount > 0 -- 703
	if connected then -- 704
		allEntries.mobileControl.pendingUIMode = nil -- 705
		local _list_0 = allEntries.mobileControl.mobileHosts -- 706
		for _index_0 = 1, #_list_0 do -- 706
			local host = _list_0[_index_0] -- 706
			if not host.parent then -- 707
				goto _continue_0 -- 707
			end -- 707
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 708
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 709
				host:emit("SuspendLocalUI") -- 710
			end -- 708
			host.visible = false -- 711
			::_continue_0:: -- 707
		end -- 706
	elseif allEntries.mobileControl.webControlled then -- 712
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 713
			if host.parent then -- 714
				host.visible = visible -- 715
				host:emit("ResumeLocalUI") -- 716
			end -- 714
		end -- 713
		allEntries.mobileControl.suspendedMobileHosts = { } -- 717
	end -- 704
	allEntries.mobileControl.webControlled = connected -- 718
	return connected -- 719
end -- 702
local getUIMode -- 721
getUIMode = function() -- 721
	return mobileMode and "mobile" or "traditional" -- 721
end -- 721
_module_0["getUIMode"] = getUIMode -- 721
local setUIMode -- 722
setUIMode = function(mode) -- 722
	if not (("mobile" == mode or "traditional" == mode)) then -- 723
		return false -- 723
	end -- 723
	if HttpServer.wsConnectionCount > 0 then -- 724
		return false -- 724
	end -- 724
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 725
		return false -- 725
	end -- 725
	local wantsMobile = mode == "mobile" -- 726
	if wantsMobile == mobileMode then -- 727
		return true -- 727
	end -- 727
	if mobileMode then -- 728
		if not (feedHost and feedHost.visible) then -- 729
			return false -- 729
		end -- 729
		feedHost:emit("SwitchUIMode") -- 731
		return allEntries.mobileControl.pendingUIMode == false -- 732
	end -- 728
	allEntries.mobileControl.pendingUIMode = true -- 733
	return true -- 734
end -- 722
_module_0["setUIMode"] = setUIMode -- 722
local applyUIMode -- 736
applyUIMode = function(enabled) -- 736
	if HttpServer.wsConnectionCount > 0 then -- 738
		return false -- 738
	end -- 738
	if enabled then -- 739
		local ok, err = pcall(startMobileUI) -- 740
		if not ok then -- 741
			if feedHost then -- 742
				feedHost:removeFromParent(true) -- 742
			end -- 742
			feedHost = nil -- 743
			mobileMode = false -- 744
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 745
			return false -- 746
		end -- 741
	else -- 748
		clearMobileUI() -- 748
		updateEntries() -- 749
	end -- 739
	mobileMode = enabled -- 750
	config.mobileFeed = enabled -- 751
	return true -- 752
end -- 736
local setupEventHandlers = nil -- 754
local enterEntryAsync = nil -- 755
local allClear -- 757
allClear = function() -- 757
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 759
		clearMobileUI() -- 759
	end -- 759
	local systemNodes = { } -- 762
	local preserveSystemNode -- 763
	preserveSystemNode = function(node) -- 763
		if systemNodes[node] then -- 764
			return -- 764
		end -- 764
		systemNodes[node] = true -- 765
		do -- 766
			local clip = tolua.cast(node, "ClipNode") -- 766
			if clip then -- 766
				if clip.stencil then -- 767
					preserveSystemNode(clip.stencil) -- 767
				end -- 767
			end -- 766
		end -- 766
		return node:eachChild(function(child) -- 768
			preserveSystemNode(child) -- 769
			return false -- 770
		end) -- 768
	end -- 763
	for _index_0 = 1, #Routine do -- 771
		local routine = Routine[_index_0] -- 771
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 773
			goto _continue_0 -- 774
		else -- 776
			Routine:remove(routine) -- 776
		end -- 772
		::_continue_0:: -- 772
	end -- 771
	for _index_0 = 1, #moduleCache do -- 777
		local module = moduleCache[_index_0] -- 777
		package.loaded[module] = nil -- 778
	end -- 777
	moduleCache = { } -- 779
	Director:cleanup() -- 780
	Entity:clear() -- 781
	Platformer.Data:clear() -- 782
	Platformer.UnitAction:clear() -- 783
	Audio:stopAll(0.2) -- 784
	Struct:clear() -- 785
	View.nearPlaneDistance = 0.1 -- 788
	View.farPlaneDistance = 10000 -- 789
	View.fieldOfView = 45 -- 790
	View.postEffect = nil -- 791
	View.scale = scaleContent and screenScale or 1 -- 792
	Director.clearColor = Color(0xff1a1a1a) -- 793
	teal.clear() -- 794
	yue.clear() -- 795
	preserveSystemNode(Director.systemUI) -- 798
	for _, item in pairs(ubox()) do -- 799
		local node = tolua.cast(item, "Node") -- 800
		if node then -- 800
			if not systemNodes[node] then -- 801
				node:cleanup() -- 801
			end -- 801
		end -- 800
	end -- 799
	collectgarbage() -- 802
	collectgarbage() -- 803
	Wasm:clear() -- 804
	thread(function() -- 805
		sleep() -- 806
		return Cache:removeUnused() -- 807
	end) -- 805
	setupEventHandlers() -- 808
	Content.searchPaths = searchPaths -- 809
	App.idled = true -- 810
end -- 757
_module_0["allClear"] = allClear -- 757
local clearTempFiles -- 812
clearTempFiles = function() -- 812
	local writablePath = Content.writablePath -- 813
	local uploadPath = Path(writablePath, ".upload") -- 814
	if Content:exist(uploadPath) then -- 815
		local _list_0 = Content:getDirs(uploadPath) -- 817
		for _index_0 = 1, #_list_0 do -- 817
			local dir = _list_0[_index_0] -- 817
			if dir ~= "resume" then -- 818
				Content:remove(Path(uploadPath, dir)) -- 818
			end -- 818
		end -- 817
		local _list_1 = Content:getFiles(uploadPath) -- 819
		for _index_0 = 1, #_list_1 do -- 819
			local file = _list_1[_index_0] -- 819
			Content:remove(Path(uploadPath, file)) -- 820
		end -- 819
	end -- 815
	if Content:exist(Path(writablePath, ".download")) then -- 821
		return Content:remove(Path(writablePath, ".download")) -- 821
	end -- 821
end -- 812
local waitForWebStart = true -- 823
thread(function() -- 824
	sleep(2) -- 825
	waitForWebStart = false -- 826
end) -- 824
local reloadDevEntry -- 828
reloadDevEntry = function() -- 828
	return thread(function() -- 828
		waitForWebStart = true -- 829
		doClean() -- 830
		allClear() -- 831
		_G.require = oldRequire -- 832
		Dora.require = oldRequire -- 833
		package.loaded["Script.Dev.Entry"] = nil -- 834
		package.loaded["Script.Dev.WebServer"] = nil -- 835
		return Director.systemScheduler:schedule(function() -- 836
			Routine:clear() -- 837
			oldRequire("Script.Dev.Entry") -- 838
			return true -- 839
		end) -- 836
	end) -- 828
end -- 828
local setWorkspace -- 841
setWorkspace = function(path) -- 841
	clearTempFiles() -- 842
	Content.writablePath = path -- 843
	config.writablePath = Content.writablePath -- 844
	return thread(function() -- 845
		sleep() -- 846
		return reloadDevEntry() -- 847
	end) -- 845
end -- 841
_module_0["setWorkspace"] = setWorkspace -- 841
local chooseWorkspace -- 849
chooseWorkspace = function(callback, allowedConnections) -- 849
	if allowedConnections == nil then -- 849
		allowedConnections = nil -- 849
	end -- 849
	return App:openFileDialog(true, function(path) -- 850
		if path == "" then -- 851
			return callback({ -- 851
				success = false, -- 851
				cancelled = true -- 851
			}) -- 851
		end -- 851
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 852
			return callback({ -- 853
				success = false, -- 853
				code = "WEB_IDE_CONNECTED" -- 853
			}) -- 853
		end -- 852
		local relPath = Path:getRelative(Content.assetPath, path) -- 854
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 855
			setWorkspace(path) -- 856
			return callback({ -- 857
				success = true -- 857
			}) -- 857
		else -- 859
			return callback({ -- 859
				success = false, -- 859
				code = "INVALID_WORKSPACE" -- 859
			}) -- 859
		end -- 855
	end) -- 850
end -- 849
_module_0["chooseWorkspace"] = chooseWorkspace -- 849
local quit = false -- 861
local activeSearchId = 0 -- 863
local handleSearchFiles -- 865
handleSearchFiles = function(payload) -- 865
	if not payload then -- 866
		return -- 866
	end -- 866
	local id = payload.id -- 867
	if id == nil then -- 868
		return -- 868
	end -- 868
	activeSearchId = id -- 869
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 870
	if path == nil then -- 871
		path = "" -- 871
	end -- 871
	if exts == nil then -- 872
		exts = { } -- 872
	end -- 872
	if globs == nil then -- 873
		globs = { } -- 873
	end -- 873
	if extensionLevels == nil then -- 874
		extensionLevels = { } -- 874
	end -- 874
	if pattern == nil then -- 875
		pattern = "" -- 875
	end -- 875
	if pattern == "" then -- 877
		return -- 877
	end -- 877
	local useRegex = payload.useRegex == true -- 878
	local caseSensitive = payload.caseSensitive == true -- 879
	local includeContent = payload.includeContent ~= false -- 880
	local contentWindow = payload.contentWindow or 0 -- 881
	return Director.systemScheduler:schedule(once(function() -- 882
		local stopped = false -- 883
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 884
			if activeSearchId ~= id then -- 885
				stopped = true -- 886
				return true -- 887
			end -- 885
			emit("AppWS", "Send", json.encode({ -- 889
				name = "SearchFilesResult", -- 889
				id = id, -- 889
				result = result -- 889
			})) -- 888
			return false -- 891
		end) -- 884
		return emit("AppWS", "Send", json.encode({ -- 893
			name = "SearchFilesDone", -- 893
			id = id, -- 893
			stopped = stopped -- 893
		})) -- 892
	end)) -- 882
end -- 865
local stop -- 896
stop = function() -- 896
	if isInEntry then -- 897
		return false -- 897
	end -- 897
	allClear() -- 898
	isInEntry = true -- 899
	currentEntry = nil -- 900
	return true -- 901
end -- 896
_module_0["stop"] = stop -- 896
local getCurrentEntryStatus -- 903
getCurrentEntryStatus = function() -- 903
	local entry = currentEntry -- 904
	if not (entry and not isInEntry) then -- 905
		return { -- 905
			success = true, -- 905
			running = false, -- 905
			runId = allEntries.runId -- 905
		} -- 905
	end -- 905
	local status = { -- 907
		success = true, -- 907
		running = true, -- 908
		kind = entry.runKind or "file", -- 909
		runId = allEntries.runId, -- 910
		entryName = entry.entryName, -- 911
		fileName = entry.fileName -- 912
	} -- 906
	if entry.workDir then -- 913
		status.workDir = entry.workDir -- 913
	end -- 913
	if entry.projectRoot then -- 914
		status.projectRoot = entry.projectRoot -- 914
	end -- 914
	return status -- 915
end -- 903
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 903
local _anon_func_3 = function(_with_0) -- 939
	local _val_0 = App.platform -- 939
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 939
end -- 939
local _anon_func_4 = function(_with_0) -- 973
	local _val_0 = App.platform -- 973
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 973
end -- 973
setupEventHandlers = function() -- 917
	local _with_0 = Director.postNode -- 918
	if App.platform == "Windows" then -- 919
		_with_0:gslot("AppURLHandlerState", function(state) -- 920
			allEntries.urlHandlerState = state -- 921
			if state == "missing" then -- 922
				return emit("AppURLHandler", "register") -- 922
			end -- 922
		end) -- 920
		emit("AppURLHandler", "query") -- 923
	end -- 919
	_with_0:onAppEvent(function(eventType) -- 924
		if "Quit" == eventType then -- 925
			quit = true -- 926
			allClear() -- 927
			return clearTempFiles() -- 928
		elseif "Shutdown" == eventType then -- 929
			return stop() -- 930
		end -- 924
	end) -- 924
	_with_0:onAppChange(function(settingName) -- 931
		if "Theme" == settingName then -- 932
			config.themeColor = App.themeColor:toARGB() -- 933
		elseif "Locale" == settingName then -- 934
			config.locale = App.locale -- 935
			updateLocale() -- 936
			return teal.clear(true) -- 937
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 938
			if _anon_func_3(_with_0) then -- 939
				if "FullScreen" == settingName then -- 941
					config.fullScreen = App.fullScreen -- 941
				elseif "Position" == settingName then -- 942
					local _obj_0 = App.winPosition -- 942
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 942
				elseif "Size" == settingName then -- 943
					local width, height -- 944
					do -- 944
						local _obj_0 = App.winSize -- 944
						width, height = _obj_0.width, _obj_0.height -- 944
					end -- 944
					config.winWidth = width -- 945
					config.winHeight = height -- 946
				end -- 940
			end -- 939
		end -- 931
	end) -- 931
	_with_0:onAppWS(function(event) -- 947
		if event.type == "Close" then -- 948
			if HttpServer.wsConnectionCount == 0 then -- 949
				updateEntries() -- 950
			end -- 949
			return -- 951
		end -- 948
		if not (event.type == "Receive") then -- 952
			return -- 952
		end -- 952
		local data = json.decode(event.msg) -- 953
		if not data then -- 954
			return -- 954
		end -- 954
		local _exp_0 = data.name -- 955
		if "SearchFiles" == _exp_0 then -- 956
			return handleSearchFiles(data) -- 957
		elseif "SearchFilesStop" == _exp_0 then -- 958
			if data.id == nil or data.id == activeSearchId then -- 959
				activeSearchId = 0 -- 960
			end -- 959
		end -- 955
	end) -- 947
	_with_0:slot("UpdateEntries", function() -- 961
		return updateEntries() -- 961
	end) -- 961
	_with_0:gslot("RepositoryImport", function(repository) -- 962
		return Director.systemScheduler:schedule(once(function() -- 963
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 964
				local importIDE = oldRequire("Dev.ImportIDE") -- 965
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 966
			end -- 964
			if mobileMode then -- 969
				clearMobileUI() -- 969
			end -- 969
			allClear() -- 970
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 973
				emit("AppWebView", "/ide/hide", false) -- 973
			end -- 973
			return enterEntryAsync({ -- 975
				entryName = "RepositoryImporter", -- 975
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 976
				runKind = "tool", -- 977
				argument = repository -- 978
			}) -- 974
		end)) -- 963
	end) -- 962
	_with_0:gslot("RepositoryImported", function() -- 980
		return updateEntries() -- 980
	end) -- 980
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 981
		return Director.systemScheduler:schedule(once(function() -- 982
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 983
				return -- 983
			end -- 983
			local project = Director:findProjectEntry(root or file) -- 984
			if not project then -- 985
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 985
			end -- 985
			allEntries.importRestoreIDE = false -- 986
			allClear() -- 987
			return enterEntryAsync({ -- 988
				entryName = Path:getName(project.root), -- 988
				fileName = project.file, -- 988
				workDir = project.root, -- 988
				projectRoot = project.root, -- 988
				projectKind = project.kind, -- 988
				runKind = "project" -- 988
			}) -- 988
		end)) -- 982
	end) -- 981
	_with_0:gslot("RepositoryImportDone", function() -- 989
		return Director.systemScheduler:schedule(once(function() -- 990
			stop() -- 991
			if allEntries.importRestoreIDE then -- 992
				allEntries.importRestoreIDE = false -- 993
				return emit("AppWebView", "/ide/show", true) -- 994
			end -- 992
		end)) -- 990
	end) -- 989
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 995
		return Director.systemScheduler:schedule(once(function() -- 996
			stop() -- 997
			updateEntries() -- 998
			local project = Director:findProjectEntry(root or file, true, true) -- 999
			allEntries.importFocusedFile = project and project.file or file -- 1000
			allEntries.importReveal = true -- 1001
		end)) -- 996
	end) -- 995
	return _with_0 -- 918
end -- 917
setupEventHandlers() -- 1004
clearTempFiles() -- 1005
local downloadFile -- 1007
downloadFile = function(url, target) -- 1007
	return Director.systemScheduler:schedule(once(function() -- 1007
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1008
			if quit then -- 1009
				return true -- 1009
			end -- 1009
			emit("AppWS", "Send", json.encode({ -- 1011
				name = "Download", -- 1011
				url = url, -- 1011
				status = "downloading", -- 1011
				progress = current / total -- 1012
			})) -- 1010
			return false -- 1008
		end) -- 1008
		return emit("AppWS", "Send", json.encode(success and { -- 1015
			name = "Download", -- 1015
			url = url, -- 1015
			status = "completed", -- 1015
			progress = 1.0 -- 1016
		} or { -- 1018
			name = "Download", -- 1018
			url = url, -- 1018
			status = "failed", -- 1018
			progress = 0.0 -- 1019
		})) -- 1014
	end)) -- 1007
end -- 1007
_module_0["downloadFile"] = downloadFile -- 1007
local _anon_func_5 = function(_with_0, err, fontSize, width) -- 1080
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1080
	label.alignment = "Left" -- 1081
	label.textWidth = width - fontSize -- 1082
	label.text = err -- 1083
	return label -- 1080
end -- 1080
enterEntryAsync = function(entry) -- 1022
	allEntries.runId = allEntries.runId + 1 -- 1023
	local launchRunId = allEntries.runId -- 1024
	isInEntry = false -- 1025
	App.idled = false -- 1026
	emit(Profiler.EventName, "ClearLoader") -- 1027
	currentEntry = entry -- 1028
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1029
	sleep() -- 1030
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1031
		return false, "superseded" -- 1031
	end -- 1031
	local success, failure = xpcall(function() -- 1032
		if workDir == nil then -- 1033
			workDir = entry.projectPath or Path:getPath(file) -- 1033
		end -- 1033
		if entry.needsBuild then -- 1034
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1035
			file, workDir, kind = project.file, project.root, project.kind -- 1036
		end -- 1034
		local _list_0 = GetProjectSearchPaths(workDir) -- 1037
		for _index_0 = 1, #_list_0 do -- 1037
			local directory = _list_0[_index_0] -- 1037
			Content:insertSearchPath(1, directory) -- 1038
		end -- 1037
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1039
			local ok, message = Director:runProjectGame(file) -- 1040
			if not ok then -- 1041
				error(message or "Could not start the project.") -- 1041
			end -- 1041
		else -- 1043
			local result -- 1043
			if kind and Path:getExt(file) == "yue" then -- 1043
				result = dofile(file) -- 1044
			else -- 1046
				result = require(file) -- 1046
			end -- 1043
			if "function" == type(result) then -- 1047
				result(entry.argument) -- 1047
			end -- 1047
		end -- 1039
		return nil -- 1048
	end, function(msg) -- 1048
		return debug.traceback(msg) -- 1050
	end) -- 1032
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1051
		return false, "superseded" -- 1051
	end -- 1051
	if not success then -- 1052
		local err = failure -- 1053
		Log("Error", err) -- 1054
		allClear() -- 1055
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1056
		local viewWidth, viewHeight -- 1057
		do -- 1057
			local _obj_0 = View.size -- 1057
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1057
		end -- 1057
		local width, height = viewWidth - 20, viewHeight - 20 -- 1058
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1059
		Director.ui:addChild((function() -- 1060
			local root = AlignNode() -- 1060
			do -- 1061
				local _obj_0 = App.bufferSize -- 1061
				width, height = _obj_0.width, _obj_0.height -- 1061
			end -- 1061
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1062
			root:onAppChange(function(settingName) -- 1063
				if settingName == "Size" then -- 1063
					do -- 1064
						local _obj_0 = App.bufferSize -- 1064
						width, height = _obj_0.width, _obj_0.height -- 1064
					end -- 1064
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1065
				end -- 1063
			end) -- 1063
			root:addChild((function() -- 1066
				local _with_0 = ScrollArea({ -- 1067
					width = width, -- 1067
					height = height, -- 1068
					paddingX = 0, -- 1069
					paddingY = 50, -- 1070
					viewWidth = height, -- 1071
					viewHeight = height -- 1072
				}) -- 1066
				root:onAlignLayout(function(w, h) -- 1074
					_with_0.position = Vec2(w / 2, h / 2) -- 1075
					w = w - 20 -- 1076
					h = h - 20 -- 1077
					_with_0.view.children.first.textWidth = w - fontSize -- 1078
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1079
				end) -- 1074
				_with_0.view:addChild(_anon_func_5(_with_0, err, fontSize, width)) -- 1080
				return _with_0 -- 1066
			end)()) -- 1066
			return root -- 1060
		end)()) -- 1060
	end -- 1052
	return success, failure -- 1084
end -- 1022
_module_0["enterEntryAsync"] = enterEntryAsync -- 1022
local enterDemoEntry -- 1086
enterDemoEntry = function(entry) -- 1086
	return thread(function() -- 1086
		return enterEntryAsync(entry) -- 1086
	end) -- 1086
end -- 1086
local reloadCurrentEntry -- 1088
reloadCurrentEntry = function() -- 1088
	if currentEntry then -- 1089
		allClear() -- 1090
		return enterDemoEntry(currentEntry) -- 1091
	end -- 1089
end -- 1088
Director.clearColor = Color(0xff1a1a1a) -- 1093
local descColor = Color(0xffa1a1a1) -- 1094
local extraOperations -- 1097
do -- 1097
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1098
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1099
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1100
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1101
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1102
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1103
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1104
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1105
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1106
	local ossLicenses = nil -- 1107
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1108
	local workspaceState = { -- 1109
		failedSetFolder = false, -- 1109
		copyPathFeedbackUntil = 0 -- 1109
	} -- 1109
	local statusFlags = { -- 1110
		"NoResize", -- 1110
		"NoMove", -- 1110
		"NoCollapse", -- 1110
		"AlwaysAutoResize", -- 1110
		"NoSavedSettings" -- 1110
	} -- 1110
	extraOperations = function() -- 1117
		local zh = useChinese -- 1118
		if isDesktop then -- 1119
			local alwaysOnTop = config.alwaysOnTop -- 1120
			do -- 1121
				local changed -- 1121
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1121
				if changed then -- 1121
					App.alwaysOnTop = alwaysOnTop -- 1122
					config.alwaysOnTop = alwaysOnTop -- 1123
				end -- 1121
			end -- 1121
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1124
			do -- 1125
				local changed -- 1125
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1125
				if changed then -- 1125
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1126
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1127
				end -- 1125
			end -- 1125
			SameLine() -- 1128
			TextColored(descColor, "(?)") -- 1129
			if IsItemHovered() then -- 1130
				BeginTooltip(function() -- 1131
					return PushTextWrapPos(360, function() -- 1132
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1133
					end) -- 1132
				end) -- 1131
			end -- 1130
		end -- 1119
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1148
		do -- 1152
			local changed -- 1152
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1152
			if changed then -- 1152
				config.showPreview = showPreview -- 1153
				updateEntries() -- 1154
				if not showPreview then -- 1155
					thread(function() -- 1156
						collectgarbage() -- 1157
						return Cache:removeUnused("Texture") -- 1158
					end) -- 1156
				end -- 1155
			end -- 1152
		end -- 1152
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1159
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1160
			if changed then -- 1160
				config.webIDEEnabled = webIDEEnabled -- 1161
				App.webIDEEnabled = webIDEEnabled -- 1162
			end -- 1160
		end -- 1159
		do -- 1163
			local themeColor = App.themeColor -- 1164
			local writablePath = config.writablePath -- 1165
			SeparatorText(zh and "工作目录" or "Workspace") -- 1166
			PushTextWrapPos(400, function() -- 1167
				return TextColored(themeColor, writablePath) -- 1168
			end) -- 1167
			if not isDesktop then -- 1169
				goto skipSetting -- 1169
			end -- 1169
			if Button(zh and "复制路径" or "Copy Path") then -- 1170
				App:setClipboardText(writablePath) -- 1171
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1172
			end -- 1170
			SameLine() -- 1173
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1174
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1175
					workspaceState.missingWorkspace = nil -- 1176
					if App.platform == "Windows" then -- 1177
						App:openURL(writablePath) -- 1178
					else -- 1180
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1180
							return string.format("%%%02X", char:byte()) -- 1180
						end) -- 1180
						App:openURL("file://" .. encodedPath) -- 1181
					end -- 1177
				else -- 1183
					workspaceState.missingWorkspace = writablePath -- 1183
				end -- 1175
			end -- 1174
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1184
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1185
			end -- 1184
			if workspaceState.missingWorkspace ~= writablePath then -- 1186
				workspaceState.missingWorkspace = nil -- 1186
			end -- 1186
			if workspaceState.missingWorkspace then -- 1187
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1188
			end -- 1187
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1189
			if Button(zh and "改变目录" or "Set Folder") then -- 1190
				chooseWorkspace(function(result) -- 1191
					if result.code == "INVALID_WORKSPACE" then -- 1192
						workspaceState.failedSetFolder = true -- 1192
					end -- 1192
				end) -- 1191
			end -- 1190
			if workspaceState.failedSetFolder then -- 1193
				workspaceState.failedSetFolder = false -- 1194
				OpenPopup(popupName) -- 1195
			end -- 1193
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1196
			BeginPopupModal(popupName, statusFlags, function() -- 1197
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1198
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1199
					return CloseCurrentPopup() -- 1200
				end -- 1199
			end) -- 1197
			SameLine() -- 1201
			if Button(zh and "使用默认" or "Use Default") then -- 1202
				setWorkspace(Content.appPath) -- 1203
			end -- 1202
			Separator() -- 1204
			::skipSetting:: -- 1205
		end -- 1163
		renderAgentStorage(zh) -- 1206
		if isOSSLicenseExist then -- 1207
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1208
				if not ossLicenses then -- 1209
					local licenseText = Content:load("LICENSES") -- 1210
					if licenseText then -- 1210
						local GSplit -- 1211
						do -- 1211
							local _obj_0 = require("Utils") -- 1211
							GSplit = _obj_0.GSplit -- 1211
						end -- 1211
						ossLicenses = { } -- 1212
						licenseText = licenseText:gsub("\r\n", "\n") -- 1213
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1214
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1215
							if name then -- 1215
								ossLicenses[#ossLicenses + 1] = { -- 1216
									name, -- 1216
									text -- 1216
								} -- 1216
							end -- 1215
						end -- 1214
					end -- 1210
				end -- 1209
				if ossLicenses then -- 1217
					OpenPopup(ossLicensePopup) -- 1217
				end -- 1217
			end -- 1208
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1218
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1219
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1220
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1221
				return BeginPopupModal(ossLicensePopup, true, { -- 1224
					"NoSavedSettings" -- 1224
				}, function() -- 1225
					for _index_0 = 1, #ossLicenses do -- 1226
						local _des_0 = ossLicenses[_index_0] -- 1226
						local firstLine, text = _des_0[1], _des_0[2] -- 1226
						local name, license = firstLine:match("(.+): (.+)") -- 1228
						if name then -- 1228
							TextColored(themeColor, name) -- 1229
							SameLine() -- 1230
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1231
								return TextWrapped(text) -- 1231
							end) -- 1231
						end -- 1228
					end -- 1226
				end) -- 1221
			end) -- 1221
		end -- 1207
		if not App.debugging then -- 1234
			return -- 1234
		end -- 1234
		return TreeNode(zh and "开发操作" or "Development", function() -- 1235
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1236
				OpenPopup("build") -- 1236
			end -- 1236
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1237
				return BeginPopup("build", function() -- 1237
					if Selectable(zh and "编译" or "Compile") then -- 1238
						doCompile(false) -- 1238
					end -- 1238
					Separator() -- 1239
					if Selectable(zh and "压缩" or "Minify") then -- 1240
						doCompile(true) -- 1240
					end -- 1240
					Separator() -- 1241
					if Selectable(zh and "清理" or "Clean") then -- 1242
						return doClean() -- 1242
					end -- 1242
				end) -- 1237
			end) -- 1237
			if isInEntry then -- 1243
				if waitForWebStart then -- 1244
					BeginDisabled(function() -- 1245
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1245
					end) -- 1245
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1246
					reloadDevEntry() -- 1247
				end -- 1244
			end -- 1243
			do -- 1248
				local changed -- 1248
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1248
				if changed then -- 1248
					View.scale = scaleContent and screenScale or 1 -- 1249
				end -- 1248
			end -- 1248
			do -- 1250
				local changed -- 1250
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1250
				if changed then -- 1250
					config.engineDev = engineDev -- 1251
				end -- 1250
			end -- 1250
			do -- 1252
				local changed -- 1252
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1252
				if changed then -- 1252
					config.webIDETourCompleted = webIDETourCompleted -- 1253
				end -- 1252
			end -- 1252
			if testingThread then -- 1254
				return BeginDisabled(function() -- 1255
					return Button(zh and "开始自动测试" or "Test automatically") -- 1255
				end) -- 1255
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1256
				testingThread = thread(function() -- 1257
					local _ <close> = setmetatable({ }, { -- 1258
						__close = function() -- 1258
							allClear() -- 1259
							testingThread = nil -- 1260
							isInEntry = true -- 1261
							currentEntry = nil -- 1262
							return print("Testing done!") -- 1263
						end -- 1258
					}) -- 1258
					for _, entry in ipairs(allEntries) do -- 1264
						allClear() -- 1265
						print("Start " .. tostring(entry.entryName)) -- 1266
						enterDemoEntry(entry) -- 1267
						sleep(2) -- 1268
						print("Stop " .. tostring(entry.entryName)) -- 1269
					end -- 1264
				end) -- 1257
			end -- 1254
		end) -- 1235
	end -- 1117
end -- 1097
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1271
local iconTex = nil -- 1272
Director.systemScheduler:schedule(once(function() -- 1273
	if Cache:loadAsync(icon) then -- 1273
		iconTex = Texture2D(icon) -- 1273
	end -- 1273
end)) -- 1273
local webStatus = nil -- 1275
local urlClicked = nil -- 1276
local authCode = string.format("%06d", math.random(0, 999999)) -- 1278
local authCodeExpiresAt = os.time() + 30.0 -- 1280
local invalidateAuthCode -- 1281
invalidateAuthCode = function() -- 1281
	authCode = string.format("%06d", math.random(0, 999999)) -- 1282
	authCodeExpiresAt = os.time() + 30.0 -- 1283
end -- 1281
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1281
local getAuthCode -- 1284
getAuthCode = function() -- 1284
	if os.time() >= authCodeExpiresAt then -- 1285
		invalidateAuthCode() -- 1285
	end -- 1285
	return authCode -- 1286
end -- 1284
_module_0["getAuthCode"] = getAuthCode -- 1284
local AuthSession -- 1288
do -- 1288
	local pending = nil -- 1289
	local session = nil -- 1290
	AuthSession = { -- 1292
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1292
			pending = { -- 1294
				sessionId = sessionId, -- 1294
				confirmCode = confirmCode, -- 1295
				expiresAt = expiresAt, -- 1296
				ttl = ttl, -- 1297
				approved = false -- 1298
			} -- 1293
		end, -- 1292
		getPending = function() -- 1300
			return pending -- 1300
		end, -- 1300
		approvePending = function(sessionId) -- 1302
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1303
				pending.approved = true -- 1304
				return true -- 1305
			end -- 1303
			return false -- 1306
		end, -- 1302
		clearPending = function() -- 1308
			pending = nil -- 1308
		end, -- 1308
		setSession = function(sessionId, sessionSecret) -- 1310
			session = { -- 1312
				sessionId = sessionId, -- 1312
				sessionSecret = sessionSecret -- 1313
			} -- 1311
		end, -- 1310
		getSession = function() -- 1315
			return session -- 1315
		end -- 1315
	} -- 1291
end -- 1288
_module_0["AuthSession"] = AuthSession -- 1288
local transparant = Color(0x0) -- 1318
local windowFlags = { -- 1319
	"NoTitleBar", -- 1319
	"NoResize", -- 1319
	"NoMove", -- 1319
	"NoCollapse", -- 1319
	"NoSavedSettings", -- 1319
	"NoFocusOnAppearing", -- 1319
	"NoBringToFrontOnFocus" -- 1319
} -- 1319
local statusFlags = { -- 1328
	"NoTitleBar", -- 1328
	"NoResize", -- 1328
	"NoMove", -- 1328
	"NoCollapse", -- 1328
	"AlwaysAutoResize", -- 1328
	"NoSavedSettings" -- 1328
} -- 1328
local displayWindowFlags = { -- 1336
	"NoDecoration", -- 1336
	"NoSavedSettings", -- 1336
	"NoMove", -- 1336
	"NoScrollWithMouse", -- 1336
	"AlwaysAutoResize", -- 1336
	"NoFocusOnAppearing" -- 1336
} -- 1336
local shutdownEngine -- 1344
shutdownEngine = function() -- 1344
	allClear() -- 1345
	App.devMode = false -- 1346
	return App:shutdown() -- 1347
end -- 1344
local _anon_func_6 = function(allEntries, currentIndex) -- 1408
	if currentIndex > 1 then -- 1408
		return allEntries[currentIndex - 1] -- 1409
	else -- 1411
		return allEntries[#allEntries] -- 1411
	end -- 1408
end -- 1408
local _anon_func_7 = function(allEntries, currentIndex) -- 1415
	if currentIndex < #allEntries then -- 1415
		return allEntries[currentIndex + 1] -- 1416
	else -- 1418
		return allEntries[1] -- 1418
	end -- 1415
end -- 1415
local _anon_func_8 = function(allEntries) -- 1458
	local _val_0 = allEntries.urlHandlerState -- 1458
	return "other" == _val_0 or "error" == _val_0 -- 1458
end -- 1458
do -- 1350
	local gamepadInputWindowFlags = { -- 1351
		"NoDecoration", -- 1351
		"NoSavedSettings", -- 1351
		"NoMove", -- 1351
		"NoScrollbar", -- 1351
		"NoScrollWithMouse", -- 1351
		"NoFocusOnAppearing", -- 1351
		"NoBringToFrontOnFocus" -- 1351
	} -- 1351
	local initFooter = true -- 1360
	local gamepadInputFocused = false -- 1361
	footerWindow = threadLoop(function() -- 1362
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1363
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1364
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1365
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1366
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1367
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1368
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1369
		if mobileMode then -- 1370
			return -- 1370
		end -- 1370
		local zh = useChinese -- 1371
		if HttpServer.wsConnectionCount > 0 then -- 1372
			return -- 1373
		end -- 1372
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1374
			if App.platform == "Emscripten" then -- 1375
				stop() -- 1377
			else -- 1379
				shutdownEngine() -- 1379
			end -- 1375
		end -- 1374
		do -- 1380
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1381
			if ctrl and Keyboard:isKeyDown("Q") then -- 1382
				stop() -- 1383
			end -- 1382
			if ctrl and Keyboard:isKeyDown("Z") then -- 1384
				reloadCurrentEntry() -- 1385
			end -- 1384
			if ctrl and Keyboard:isKeyDown(",") then -- 1386
				if showFooter then -- 1387
					showStats = not showStats -- 1387
				else -- 1387
					showStats = true -- 1387
				end -- 1387
				showFooter = true -- 1388
				config.showFooter = showFooter -- 1389
				config.showStats = showStats -- 1390
			end -- 1386
			if ctrl and Keyboard:isKeyDown(".") then -- 1391
				if showFooter then -- 1392
					showConsole = not showConsole -- 1392
				else -- 1392
					showConsole = true -- 1392
				end -- 1392
				showFooter = true -- 1393
				config.showFooter = showFooter -- 1394
				config.showConsole = showConsole -- 1395
			end -- 1391
			if ctrl and Keyboard:isKeyDown("/") then -- 1396
				showFooter = not showFooter -- 1397
				config.showFooter = showFooter -- 1398
			end -- 1396
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1399
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1400
			local currentIndex = nil -- 1401
			for i, entry in ipairs(allEntries) do -- 1402
				if currentEntry == entry then -- 1403
					currentIndex = i -- 1404
				end -- 1403
			end -- 1402
			if left then -- 1405
				allClear() -- 1406
				if currentIndex == nil then -- 1407
					currentIndex = #allEntries + 1 -- 1407
				end -- 1407
				enterDemoEntry(_anon_func_6(allEntries, currentIndex)) -- 1408
			end -- 1405
			if right then -- 1412
				allClear() -- 1413
				if currentIndex == nil then -- 1414
					currentIndex = 0 -- 1414
				end -- 1414
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1415
			end -- 1412
		end -- 1380
		if not showEntry then -- 1419
			return -- 1419
		end -- 1419
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1421
			reloadDevEntry() -- 1425
		end -- 1421
		if initFooter then -- 1426
			initFooter = false -- 1427
		end -- 1426
		local width, height -- 1429
		do -- 1429
			local _obj_0 = App.visualSize -- 1429
			width, height = _obj_0.width, _obj_0.height -- 1429
		end -- 1429
		if isInEntry then -- 1430
			gamepadInputFocused = false -- 1431
		else -- 1433
			SetNextWindowBgAlpha(0.0) -- 1433
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1434
			SetNextWindowPos(Vec2.zero, "Always") -- 1435
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1436
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1437
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1438
						if not gamepadInputFocused then -- 1439
							SetWindowFocus("DoraGamepadInput") -- 1440
							gamepadInputFocused = true -- 1441
						end -- 1439
					end) -- 1438
				end) -- 1437
			end) -- 1436
		end -- 1430
		if isInEntry or showFooter then -- 1443
			SetNextWindowSize(Vec2(width, 50)) -- 1444
			SetNextWindowPos(Vec2(0, height - 50)) -- 1445
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1446
				return PushStyleVar("WindowRounding", 0, function() -- 1447
					return Begin("Footer", windowFlags, function() -- 1448
						Separator() -- 1449
						if iconTex then -- 1450
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1451
								showStats = not showStats -- 1452
								config.showStats = showStats -- 1453
							end -- 1451
							SameLine() -- 1454
						end -- 1450
						if Button(">_", Vec2(30, 30)) then -- 1455
							showConsole = not showConsole -- 1456
							config.showConsole = showConsole -- 1457
						end -- 1455
						if App.platform == "Windows" and _anon_func_8(allEntries) then -- 1458
							SameLine() -- 1459
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1460
								emit("AppURLHandler", "register") -- 1461
							end -- 1460
						end -- 1458
						if isInEntry and updateState.available then -- 1462
							SameLine() -- 1463
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1464
								allClear() -- 1465
								enterDemoEntry({ -- 1467
									entryName = "SelfUpdater", -- 1467
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1468
								}) -- 1466
							end -- 1464
						end -- 1462
						if not isInEntry then -- 1469
							SameLine() -- 1470
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1471
							local currentIndex = nil -- 1472
							for i, entry in ipairs(allEntries) do -- 1473
								if currentEntry == entry then -- 1474
									currentIndex = i -- 1475
								end -- 1474
							end -- 1473
							if currentIndex then -- 1476
								if currentIndex > 1 then -- 1477
									SameLine() -- 1478
									if Button("<<", Vec2(30, 30)) then -- 1479
										allClear() -- 1480
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1481
									end -- 1479
								end -- 1477
								if currentIndex < #allEntries then -- 1482
									SameLine() -- 1483
									if Button(">>", Vec2(30, 30)) then -- 1484
										allClear() -- 1485
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1486
									end -- 1484
								end -- 1482
							end -- 1476
							SameLine() -- 1487
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1488
								reloadCurrentEntry() -- 1489
							end -- 1488
							if back then -- 1490
								allClear() -- 1491
								isInEntry = true -- 1492
								currentEntry = nil -- 1493
							end -- 1490
						end -- 1469
					end) -- 1448
				end) -- 1447
			end) -- 1446
		end -- 1443
		if isInEntry then -- 1495
			local showURL = true -- 1496
			local webIDEWidth -- 1497
			do -- 1497
				local base -- 1498
				if updateState.available then -- 1498
					base = 460 -- 1498
				else -- 1498
					base = 360 -- 1498
				end -- 1498
				local extra = 35 -- 1499
				webIDEWidth = base + extra -- 1500
			end -- 1497
			if width < webIDEWidth then -- 1501
				showURL = false -- 1501
			end -- 1501
			SetNextWindowBgAlpha(0.0) -- 1502
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1503
			Begin("Web IDE", displayWindowFlags, function() -- 1504
				local pending = AuthSession.getPending() -- 1505
				if pending and os.time() >= pending.expiresAt then -- 1506
					pending = nil -- 1506
				end -- 1506
				local hovered = false -- 1507
				if not pending and showURL then -- 1508
					do -- 1509
						local url -- 1509
						if webStatus ~= nil then -- 1509
							url = webStatus.url -- 1509
						end -- 1509
						if url then -- 1509
							if isDesktop and not config.fullScreen then -- 1510
								if urlClicked then -- 1511
									BeginDisabled(function() -- 1512
										return Button(url) -- 1512
									end) -- 1512
								elseif Button(url) then -- 1513
									urlClicked = once(function() -- 1514
										return sleep(5) -- 1514
									end) -- 1514
									App:openURL("http://localhost:8866") -- 1515
								end -- 1511
							else -- 1517
								TextColored(descColor, url) -- 1517
							end -- 1510
						else -- 1519
							TextColored(descColor, zh and '不可用' or 'not available') -- 1519
						end -- 1509
					end -- 1509
					hovered = IsItemHovered() -- 1520
				else -- 1522
					TextColored(descColor, "(?)") -- 1522
					hovered = IsItemHovered() -- 1523
				end -- 1508
				SameLine() -- 1524
				local themeColor = App.themeColor -- 1525
				if pending then -- 1526
					if not pending.approved then -- 1527
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1528
						local ttl = pending.ttl or 1 -- 1529
						PushStyleColor("Text", themeColor, function() -- 1530
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1531
							hovered = hovered or IsItemHovered() -- 1532
						end) -- 1530
						SameLine() -- 1533
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1534
							AuthSession.approvePending(pending.sessionId) -- 1535
						end -- 1534
						if hovered then -- 1536
							return BeginTooltip(function() -- 1537
								return PushTextWrapPos(280, function() -- 1538
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1539
								end) -- 1538
							end) -- 1537
						end -- 1536
					end -- 1527
				else -- 1541
					PushStyleColor("Text", themeColor, function() -- 1541
						local code = getAuthCode() -- 1542
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1543
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1544
						hovered = hovered or IsItemHovered() -- 1545
					end) -- 1541
					if hovered then -- 1546
						return BeginTooltip(function() -- 1547
							return PushTextWrapPos(280, function() -- 1548
								local url -- 1549
								if webStatus ~= nil then -- 1549
									url = webStatus.url -- 1549
								end -- 1549
								if url then -- 1549
									local address -- 1550
									if showURL then -- 1550
										address = "Web IDE" -- 1550
									else -- 1550
										address = url -- 1550
									end -- 1550
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1551
								else -- 1553
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1553
								end -- 1549
							end) -- 1548
						end) -- 1547
					end -- 1546
				end -- 1526
			end) -- 1504
		end -- 1495
		if not isInEntry then -- 1554
			SetNextWindowSize(Vec2(50, 50)) -- 1555
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1556
			PushStyleColor("WindowBg", transparant, function() -- 1557
				return Begin("Show", displayWindowFlags, function() -- 1557
					if width >= 370 then -- 1558
						local changed -- 1559
						changed, showFooter = Checkbox("##dev", showFooter) -- 1559
						if changed then -- 1559
							config.showFooter = showFooter -- 1560
						end -- 1559
					end -- 1558
				end) -- 1557
			end) -- 1557
		end -- 1554
		if isInEntry or showFooter then -- 1562
			if showStats then -- 1563
				PushStyleVar("WindowRounding", 0, function() -- 1564
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1565
					SetNextWindowSize(Vec2(0, height - 50)) -- 1566
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1567
					config.showStats = showStats -- 1568
				end) -- 1564
			end -- 1563
			if showConsole then -- 1569
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1570
				return PushStyleVar("WindowRounding", 6, function() -- 1571
					return ShowConsole() -- 1572
				end) -- 1571
			end -- 1569
		end -- 1562
	end) -- 1362
end -- 1350
do -- 1575
	local MaxWidth <const> = 960 -- 1576
	local toolOpen = false -- 1578
	local filterText = nil -- 1579
	allEntries.anyEntryMatched = false -- 1580
	allEntries.match = function(name) -- 1581
		local res = not filterText or name:lower():match(filterText) -- 1582
		if res then -- 1583
			allEntries.anyEntryMatched = true -- 1583
		end -- 1583
		return res -- 1584
	end -- 1581
	allEntries.thinSep = function() -- 1586
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1586
			return ImGui.SeparatorText("") -- 1586
		end) -- 1586
	end -- 1586
	entryWindow = threadLoop(function() -- 1588
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1589
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1590
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1591
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1592
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1593
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1594
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1595
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1596
		local connected = syncWebIDEControl() -- 1597
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1599
			if not allEntries.pendingPackagePath then -- 1600
				local path = App:takeReceivedFile() -- 1601
				if path ~= "" then -- 1602
					allEntries.pendingPackagePath = path -- 1602
				end -- 1602
			end -- 1600
			if allEntries.pendingPackagePath then -- 1603
				allEntries.mobileControl.pendingUIMode = true -- 1603
			end -- 1603
		end -- 1599
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1605
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1606
			allEntries.mobileControl.pendingUIMode = nil -- 1607
			applyUIMode(nextMode) -- 1608
		end -- 1605
		if mobileMode and not connected then -- 1609
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1610
				local _list_0 = getMobileFeedEntries() -- 1611
				for _index_0 = 1, #_list_0 do -- 1611
					local entry = _list_0[_index_0] -- 1611
					if entry.fileName == allEntries.importFocusedFile then -- 1612
						feedHost:emit("RestoreFeedEntry", entry) -- 1613
						allEntries.importReveal = false -- 1614
						break -- 1615
					end -- 1612
				end -- 1611
			end -- 1610
			if isInEntry and not feedHost then -- 1616
				applyUIMode(true) -- 1616
			end -- 1616
			return -- 1617
		end -- 1609
		if App.fpsLimited ~= config.fpsLimited then -- 1618
			config.fpsLimited = App.fpsLimited -- 1619
		end -- 1618
		if App.targetFPS ~= config.targetFPS then -- 1620
			config.targetFPS = App.targetFPS -- 1621
		end -- 1620
		if View.vsync ~= config.vsync then -- 1622
			config.vsync = View.vsync -- 1623
		end -- 1622
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1624
			config.fixedFPS = Director.scheduler.fixedFPS -- 1625
		end -- 1624
		if Director.profilerSending ~= config.webProfiler then -- 1626
			config.webProfiler = Director.profilerSending -- 1627
		end -- 1626
		if urlClicked then -- 1628
			local _, result = coroutine.resume(urlClicked) -- 1629
			if result then -- 1630
				coroutine.close(urlClicked) -- 1631
				urlClicked = nil -- 1632
			end -- 1630
		end -- 1628
		if not isInEntry then -- 1633
			return -- 1633
		end -- 1633
		local zh = useChinese -- 1634
		local themeColor = App.themeColor -- 1635
		if connected then -- 1636
			local width, height -- 1637
			do -- 1637
				local _obj_0 = App.visualSize -- 1637
				width, height = _obj_0.width, _obj_0.height -- 1637
			end -- 1637
			SetNextWindowBgAlpha(0.5) -- 1638
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1639
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1640
				Separator() -- 1641
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1642
				if iconTex then -- 1643
					Image(icon, Vec2(24, 24)) -- 1644
					SameLine() -- 1645
				end -- 1643
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1646
				TextColored(descColor, slogon) -- 1647
				return Separator() -- 1648
			end) -- 1640
			return -- 1649
		end -- 1636
		if not showEntry then -- 1650
			return -- 1650
		end -- 1650
		local fullWidth, height -- 1652
		do -- 1652
			local _obj_0 = App.visualSize -- 1652
			fullWidth, height = _obj_0.width, _obj_0.height -- 1652
		end -- 1652
		local width = math.min(MaxWidth, fullWidth) -- 1653
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1654
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1655
		SetNextWindowPos(Vec2.zero) -- 1656
		SetNextWindowBgAlpha(0) -- 1657
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1658
		do -- 1659
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1660
				return Begin("Dora Dev", windowFlags, function() -- 1661
					Dummy(Vec2(fullWidth - 20, 0)) -- 1662
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1663
					SameLine() -- 1664
					if Button(zh and "Go 模式" or "Go Mode") then -- 1665
						setUIMode("mobile") -- 1666
					end -- 1665
					if fullWidth >= 540 then -- 1667
						SameLine() -- 1668
						Dummy(Vec2(fullWidth - 540, 0)) -- 1669
						SameLine() -- 1670
						SetNextItemWidth(zh and -95 or -140) -- 1671
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1672
							"AutoSelectAll" -- 1672
						}) then -- 1672
							config.filter = filterBuf.text -- 1673
							allEntries.importFocusedFile = nil -- 1674
							allEntries.importReveal = false -- 1675
						end -- 1672
						SameLine() -- 1676
						if Button(zh and '下载' or 'Download') then -- 1677
							ImGui.OpenPopup("project-download") -- 1677
						end -- 1677
						ImGui.BeginPopup("project-download", function() -- 1678
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1679
								emit("RepositoryImport", nil) -- 1680
							end -- 1679
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1681
								allClear() -- 1682
								return enterDemoEntry({ -- 1684
									entryName = "ResourceDownloader", -- 1684
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1685
								}) -- 1683
							end -- 1681
						end) -- 1678
					end -- 1667
					return Separator() -- 1686
				end) -- 1661
			end) -- 1660
		end -- 1659
		allEntries.anyEntryMatched = false -- 1688
		SetNextWindowPos(Vec2(0, 50)) -- 1689
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1690
		local scrollbarSize <const> = 25 -- 1692
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1693
		do -- 1694
			return PushStyleColor("WindowBg", transparant, function() -- 1695
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1696
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1697
						return PushStyleVar("Alpha", 1, function() -- 1698
							return Begin("Content", windowFlags, function() -- 1699
								local DemoViewWidth <const> = 220 -- 1700
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1701
								if filterText then -- 1702
									filterText = filterText:lower() -- 1702
								end -- 1702
								if App.platform == "Emscripten" then -- 1703
									Dora.globals.webProjects.draw(zh, themeColor) -- 1704
									allEntries.anyEntryMatched = true -- 1705
								end -- 1703
								if #gamesInDev > 0 then -- 1706
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1707
									Columns(columns, false) -- 1708
									local realViewWidth = GetColumnWidth() - 50 -- 1709
									for _index_0 = 1, #gamesInDev do -- 1710
										local game = gamesInDev[_index_0] -- 1710
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1711
										local displayName = getEntryTitle(game) -- 1719
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1720
											allEntries.anyEntryMatched = true -- 1721
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1722
											SameLine() -- 1723
											if allEntries.importFocusedFile == fileName then -- 1724
												PushStyleColor("Text", themeColor, function() -- 1725
													return TextWrapped(displayName) -- 1725
												end) -- 1725
											else -- 1727
												TextWrapped(displayName) -- 1727
											end -- 1724
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1728
												ImGui.SetScrollHereY(0.5) -- 1729
												allEntries.importReveal = false -- 1730
											end -- 1728
											if columns > 1 then -- 1731
												if bannerFile and bannerTex then -- 1732
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1733
													local displayWidth <const> = realViewWidth -- 1734
													texHeight = displayWidth * texHeight / texWidth -- 1735
													texWidth = displayWidth -- 1736
													Dummy(Vec2.zero) -- 1737
													SameLine() -- 1738
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1739
												end -- 1732
											else -- 1741
												if bannerFile and bannerTex then -- 1741
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1742
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1743
													local sizing = 0.8 -- 1744
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1745
													texWidth = displayWidth * sizing -- 1746
													if texWidth > 500 then -- 1747
														sizing = 0.6 -- 1748
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1749
														texWidth = displayWidth * sizing -- 1750
													end -- 1747
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1751
													Dummy(Vec2(padding, 0)) -- 1752
													SameLine() -- 1753
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1754
												end -- 1741
											end -- 1731
											if game.needsBuild then -- 1755
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1756
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1757
												enterDemoEntry(game) -- 1758
											end -- 1755
											if #tests == 0 and #examples == 0 then -- 1759
												allEntries.thinSep() -- 1760
											end -- 1759
											NextColumn() -- 1761
										end -- 1720
										local showSep = false -- 1762
										if #examples > 0 then -- 1763
											local showExample = false -- 1764
											for _index_1 = 1, #examples do -- 1765
												local _des_0 = examples[_index_1] -- 1765
												local entryName = _des_0.entryName -- 1765
												if allEntries.match(entryName) then -- 1766
													showExample = true -- 1766
													break -- 1766
												end -- 1766
											end -- 1765
											if showExample then -- 1767
												showSep = true -- 1768
												Columns(1, false) -- 1769
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1770
												SameLine() -- 1771
												local opened -- 1772
												if (filterText ~= nil) then -- 1772
													opened = showExample -- 1772
												else -- 1772
													opened = false -- 1772
												end -- 1772
												if game.exampleOpen == nil then -- 1773
													game.exampleOpen = opened -- 1773
												end -- 1773
												SetNextItemOpen(game.exampleOpen) -- 1774
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1775
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1776
														Columns(maxColumns, false) -- 1777
														for _index_1 = 1, #examples do -- 1778
															local example = examples[_index_1] -- 1778
															local entryName = example.entryName -- 1779
															if not allEntries.match(entryName) then -- 1780
																goto _continue_0 -- 1780
															end -- 1780
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1781
																if Button(entryName, Vec2(-1, 40)) then -- 1782
																	enterDemoEntry(example) -- 1783
																end -- 1782
																return NextColumn() -- 1784
															end) -- 1781
															opened = true -- 1785
															::_continue_0:: -- 1779
														end -- 1778
													end) -- 1776
												end) -- 1775
												game.exampleOpen = opened -- 1786
											end -- 1767
										end -- 1763
										if #tests > 0 then -- 1787
											local showTest = false -- 1788
											for _index_1 = 1, #tests do -- 1789
												local _des_0 = tests[_index_1] -- 1789
												local entryName = _des_0.entryName -- 1789
												if allEntries.match(entryName) then -- 1790
													showTest = true -- 1790
													break -- 1790
												end -- 1790
											end -- 1789
											if showTest then -- 1791
												showSep = true -- 1792
												Columns(1, false) -- 1793
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1794
												SameLine() -- 1795
												local opened -- 1796
												if (filterText ~= nil) then -- 1796
													opened = showTest -- 1796
												else -- 1796
													opened = false -- 1796
												end -- 1796
												if game.testOpen == nil then -- 1797
													game.testOpen = opened -- 1797
												end -- 1797
												SetNextItemOpen(game.testOpen) -- 1798
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1799
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1800
														Columns(maxColumns, false) -- 1801
														for _index_1 = 1, #tests do -- 1802
															local test = tests[_index_1] -- 1802
															local entryName = test.entryName -- 1803
															if not allEntries.match(entryName) then -- 1804
																goto _continue_0 -- 1804
															end -- 1804
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1805
																if Button(entryName, Vec2(-1, 40)) then -- 1806
																	enterDemoEntry(test) -- 1807
																end -- 1806
																return NextColumn() -- 1808
															end) -- 1805
															opened = true -- 1809
															::_continue_0:: -- 1803
														end -- 1802
													end) -- 1800
												end) -- 1799
												game.testOpen = opened -- 1810
											end -- 1791
										end -- 1787
										if showSep then -- 1811
											Columns(1, false) -- 1812
											allEntries.thinSep() -- 1813
											Columns(columns, false) -- 1814
										end -- 1811
									end -- 1710
								end -- 1706
								if #doraTools > 0 then -- 1815
									local showTool = false -- 1816
									for _index_0 = 1, #doraTools do -- 1817
										local tool = doraTools[_index_0] -- 1817
										local displayName = getEntryTitle(tool) -- 1818
										if allEntries.match(displayName) then -- 1819
											showTool = true -- 1819
											break -- 1819
										end -- 1819
									end -- 1817
									if not showTool then -- 1820
										goto endEntry -- 1820
									end -- 1820
									Columns(1, false) -- 1821
									TextColored(themeColor, "Dora SSR:") -- 1822
									SameLine() -- 1823
									Text(zh and "开发支持" or "Development Support") -- 1824
									Separator() -- 1825
									if #doraTools > 0 then -- 1826
										local opened -- 1827
										if (filterText ~= nil) then -- 1827
											opened = showTool -- 1827
										else -- 1827
											opened = false -- 1827
										end -- 1827
										SetNextItemOpen(toolOpen) -- 1828
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1829
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1830
												Columns(maxColumns, false) -- 1831
												for _index_0 = 1, #doraTools do -- 1832
													local tool = doraTools[_index_0] -- 1832
													local displayName = getEntryTitle(tool) -- 1833
													if not allEntries.match(displayName) then -- 1834
														goto _continue_0 -- 1834
													end -- 1834
													if Button(displayName, Vec2(-1, 40)) then -- 1835
														enterDemoEntry(tool) -- 1836
													end -- 1835
													NextColumn() -- 1837
													::_continue_0:: -- 1833
												end -- 1832
												Columns(1, false) -- 1838
												opened = true -- 1839
											end) -- 1830
										end) -- 1829
										toolOpen = opened -- 1840
									end -- 1826
								end -- 1815
								::endEntry:: -- 1841
								if not allEntries.anyEntryMatched then -- 1842
									SetNextWindowBgAlpha(0) -- 1843
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1844
									Begin("Entries Not Found", displayWindowFlags, function() -- 1845
										Separator() -- 1846
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1847
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1848
										return Separator() -- 1849
									end) -- 1845
								end -- 1842
								Columns(1, false) -- 1850
								Dummy(Vec2(100, 80)) -- 1851
								return ScrollWhenDraggingOnVoid() -- 1852
							end) -- 1699
						end) -- 1698
					end) -- 1697
				end) -- 1696
			end) -- 1695
		end -- 1694
	end) -- 1588
end -- 1575
if not (App.platform == "Emscripten") then -- 1857
	local sceneModuleCache = moduleCache -- 1858
	moduleCache = { } -- 1859
	webStatus = oldRequire("Script.Dev.WebServer") -- 1860
	moduleCache = sceneModuleCache -- 1861
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1862
		thread(function() -- 1863
			wait(function() -- 1864
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1864
			end) -- 1864
			if App.webIDEEnabled then -- 1865
				return emit("AppWebView", "/ide/show", true) -- 1865
			end -- 1865
		end) -- 1863
	end -- 1862
end -- 1857
local _anon_func_9 = function(saved) -- 1888
	local _val_0 = saved.kind -- 1888
	return "local" == _val_0 or "discover" == _val_0 -- 1888
end -- 1888
local _anon_func_10 = function(saved) -- 1892
	local _val_0 = saved.activeTab -- 1892
	return "local" == _val_0 or "discover" == _val_0 -- 1892
end -- 1892
local _anon_func_11 = function(webStatus) -- 2090
	if webStatus ~= nil then -- 2090
		return webStatus.url -- 2090
	end -- 2090
	return nil -- 2090
end -- 2090
startMobileUI = function() -- 1867
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1868
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1869
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1870
	local getMobileFeedResources -- 1871
	do -- 1871
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1871
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1871
	end -- 1871
	local loadCachedCatalog -- 1872
	do -- 1872
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1872
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1872
	end -- 1872
	local getResourceInstallPath, getInstalledCatalogResource -- 1873
	do -- 1873
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1873
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1873
	end -- 1873
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1874
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1875
	local feedOptions = nil -- 1876
	local mobileLaunchErrors = { } -- 1877
	local withMobileLaunchErrors -- 1878
	withMobileLaunchErrors = function(items) -- 1878
		for _index_0 = 1, #items do -- 1879
			local item = items[_index_0] -- 1879
			item.launchError = mobileLaunchErrors[item.id] -- 1880
		end -- 1879
		return items -- 1881
	end -- 1878
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1882
	local loadRememberedMobileFeedState -- 1883
	loadRememberedMobileFeedState = function() -- 1883
		local raw = rememberedMobileFeedData -- 1884
		if not (type(raw) == "string" and raw ~= "") then -- 1885
			return -- 1885
		end -- 1885
		local ok, saved = pcall(json.decode, raw) -- 1886
		if not (ok and type(saved) == "table") then -- 1887
			return -- 1887
		end -- 1887
		if type(saved.id) == "string" and _anon_func_9(saved) then -- 1888
			local state = { -- 1889
				activeTab = saved.kind -- 1889
			} -- 1889
			state[saved.kind] = saved -- 1890
			return state -- 1891
		end -- 1888
		local state = { -- 1892
			activeTab = _anon_func_10(saved) and saved.activeTab or "local" -- 1892
		} -- 1892
		local _list_0 = { -- 1893
			"local", -- 1893
			"discover" -- 1893
		} -- 1893
		for _index_0 = 1, #_list_0 do -- 1893
			local kind = _list_0[_index_0] -- 1893
			local entry = saved[kind] -- 1894
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1895
				state[kind] = entry -- 1895
			end -- 1895
		end -- 1893
		return state -- 1896
	end -- 1883
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1897
		activeTab = "local" -- 1897
	} -- 1897
	local rememberMobileFeedEntry -- 1898
	rememberMobileFeedEntry = function(entry) -- 1898
		rememberedMobileFeedState.activeTab = entry.kind -- 1899
		rememberedMobileFeedState[entry.kind] = { -- 1901
			id = entry.id, -- 1901
			kind = entry.kind, -- 1902
			workDir = entry.workDir, -- 1903
			fileName = entry.fileName -- 1904
		} -- 1900
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1906
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1907
		local data = rememberedMobileFeedData -- 1908
		return thread(function() -- 1909
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1909
				{ -- 1909
					data -- 1909
				} -- 1909
			}) -- 1909
		end) -- 1909
	end -- 1898
	local restartMobileFeed -- 1910
	restartMobileFeed = function(entry) -- 1910
		if feedHost then -- 1911
			feedHost:removeFromParent(true) -- 1911
		end -- 1911
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1912
		local initialEntries = { } -- 1913
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1914
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1915
		feedOptions.initialEntries = initialEntries -- 1916
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1917
	end -- 1910
	local startMobilePlay -- 1918
	startMobilePlay = function(entry, resumeRemix) -- 1918
		if resumeRemix == nil then -- 1918
			resumeRemix = false -- 1918
		end -- 1918
		if HttpServer.wsConnectionCount > 0 then -- 1919
			return -- 1919
		end -- 1919
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1920
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1921
			if resumeRemix and remixHost and remixHost.parent then -- 1922
				remixHost.visible = true -- 1923
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1924
			else -- 1926
				restartMobileFeed(entry) -- 1926
			end -- 1922
			return -- 1927
		end -- 1920
		local originFeed = feedHost -- 1928
		local originRemix = resumeRemix and remixHost or nil -- 1929
		if originRemix then -- 1930
			originRemix.visible = false -- 1931
		else -- 1933
			if remixHost then -- 1933
				remixHost:removeFromParent(true) -- 1933
			end -- 1933
			remixHost = nil -- 1934
		end -- 1930
		mobileLaunchErrors[entry.id] = nil -- 1935
		entry.launchError = nil -- 1936
		local playActive = true -- 1937
		local playHost = nil -- 1938
		local restoreMobileFeed -- 1939
		restoreMobileFeed = function() -- 1939
			if not playActive then -- 1940
				return -- 1940
			end -- 1940
			playActive = false -- 1941
			if playHost and playHost.parent then -- 1943
				playHost:removeFromParent(true) -- 1943
			end -- 1943
			playHost = nil -- 1944
			if not isInEntry then -- 1945
				allClear() -- 1945
			end -- 1945
			isInEntry = true -- 1946
			currentEntry = nil -- 1947
			if originRemix and originRemix.parent and mobileMode then -- 1948
				originRemix.visible = true -- 1949
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1950
			else -- 1952
				return restartMobileFeed(entry) -- 1952
			end -- 1948
		end -- 1939
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1954
			onExit = function() -- 1954
				return restoreMobileFeed() -- 1954
			end, -- 1954
			onRuntimeError = function() -- 1955
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1956
				return restoreMobileFeed() -- 1957
			end -- 1955
		})) -- 1953
		return thread(function() -- 1959
			local launchEntry -- 1963
			if entry.projectKind then -- 1963
				launchEntry = { -- 1964
					fileName = entry.fileName, -- 1964
					workDir = entry.launchDir, -- 1964
					projectKind = entry.projectKind, -- 1964
					needsBuild = entry.needsBuild -- 1964
				} -- 1964
			else -- 1966
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1966
			end -- 1963
			local runId = allEntries.runId + 1 -- 1967
			local success, err = enterEntryAsync(launchEntry) -- 1968
			if not playActive then -- 1969
				return -- 1969
			end -- 1969
			if success and not err then -- 1970
				local transition = oldRequire("Script.Dev.RunTransition") -- 1971
				success, err = transition.waitForFrameAsync({ -- 1972
					getCurrentEntryStatus = getCurrentEntryStatus -- 1972
				}, runId) -- 1972
			end -- 1970
			if not playActive then -- 1973
				return -- 1973
			end -- 1973
			if success and not err then -- 1974
				if originFeed and originFeed.parent then -- 1975
					originFeed.visible = false -- 1975
				end -- 1975
				return -- 1976
			end -- 1974
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1977
			return restoreMobileFeed() -- 1978
		end) -- 1959
	end -- 1918
	feedOptions = { -- 1980
		takeReceivedFile = function() -- 1980
			if allEntries.pendingPackagePath then -- 1981
				local path = allEntries.pendingPackagePath -- 1982
				allEntries.pendingPackagePath = nil -- 1983
				return path -- 1984
			end -- 1981
			return App:takeReceivedFile() -- 1985
		end, -- 1980
		onSwitchMode = function() -- 1986
			if HttpServer.wsConnectionCount == 0 then -- 1986
				allEntries.mobileControl.pendingUIMode = false -- 1986
			end -- 1986
		end, -- 1986
		onShutdown = shutdownEngine, -- 1987
		deleteProject = function(entry) -- 1988
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1989
				return false -- 1989
			end -- 1989
			for _index_0 = 1, #gamesInDev do -- 1991
				local game = gamesInDev[_index_0] -- 1991
				local path = game.projectPath -- 1992
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1993
					goto _continue_0 -- 1993
				end -- 1993
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1994
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1995
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1996
					return false -- 1996
				end -- 1996
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1997
					return false -- 1997
				end -- 1997
				local trash = Path(Content.writablePath, ".trash") -- 1998
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2000
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2001
					return false -- 2001
				end -- 2001
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2002
					return false -- 2002
				end -- 2002
				if Content:exist(target) then -- 2003
					return false -- 2003
				end -- 2003
				if not Content:move(path, target) then -- 2004
					return false -- 2004
				end -- 2004
				updateEntries() -- 2005
				do -- 2006
					return true -- 2006
				end -- 2006
				::_continue_0:: -- 1992
			end -- 1991
			return false -- 2007
		end, -- 1988
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2008
		getLocalEntries = function(importedProjectPath) -- 2009
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2010
			feedOptions.dirtyProjectPath = nil -- 2011
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2012
			local cached = loadCachedCatalog() -- 2013
			if cached.success and cached.snapshot then -- 2014
				for _index_0 = 1, #items do -- 2015
					local entry = items[_index_0] -- 2015
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2016
					if resource then -- 2017
						entry.resource = resource -- 2018
						entry.catalogCommit = cached.snapshot.commit -- 2019
					end -- 2017
				end -- 2015
			end -- 2014
			return items -- 2020
		end, -- 2009
		syncDiscover = function(onProgress, onDone, force) -- 2021
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2021
		end, -- 2021
		getDiscoverEntries = function() -- 2022
			local cached = loadCachedCatalog() -- 2023
			if not (cached.success and cached.snapshot) then -- 2024
				return { } -- 2024
			end -- 2024
			local items = { } -- 2025
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2026
			for _index_0 = 1, #_list_0 do -- 2026
				local resource = _list_0[_index_0] -- 2026
				local installed = lifecycle.isMobileResourceReady(resource) -- 2027
				local installPath = getResourceInstallPath(resource.id) -- 2028
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2029
				items[#items + 1] = { -- 2031
					id = resource.id, -- 2031
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2032
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2033
					kind = "discover", -- 2034
					bannerFile = resource.bannerPath, -- 2035
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2036
					sourceUrl = resource.versions[1].sources[1].url, -- 2037
					workDir = installed and installPath or nil, -- 2038
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2039
					installed = installed, -- 2040
					importOnly = importOnly, -- 2041
					resource = resource, -- 2042
					catalogCommit = cached.snapshot.commit, -- 2043
					launchError = mobileLaunchErrors[resource.id] -- 2044
				} -- 2030
			end -- 2026
			return items -- 2046
		end, -- 2022
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2047
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2048
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2049
			end), repairIncomplete, isCanceled) -- 2048
		end, -- 2047
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2051
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2052
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2053
			end), isCanceled) -- 2052
		end, -- 2051
		createProject = function(name, language) -- 2055
			local result = projectCreate.createMobileProject(name, language) -- 2056
			if not result.success then -- 2057
				return result -- 2057
			end -- 2057
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2058
			for _index_0 = 1, #_list_0 do -- 2058
				local entry = _list_0[_index_0] -- 2058
				if entry.workDir == result.workDir then -- 2059
					return { -- 2060
						success = true, -- 2060
						entry = entry -- 2060
					} -- 2060
				end -- 2059
			end -- 2058
			return { -- 2061
				success = false, -- 2061
				error = "created-project-not-found" -- 2061
			} -- 2061
		end, -- 2055
		onPlay = function(entry) -- 2062
			return startMobilePlay(entry) -- 2062
		end, -- 2062
		onRemix = function(entry, createProject) -- 2063
			if HttpServer.wsConnectionCount > 0 then -- 2064
				return -- 2064
			end -- 2064
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2065
			local originFeed = feedHost -- 2066
			feedHost.visible = false -- 2067
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2069
				entry = entry, -- 2069
				createProject = createProject, -- 2070
				onProjectChanged = function(current) -- 2071
					feedOptions.dirtyProjectPath = current.workDir -- 2071
				end, -- 2071
				onBack = function() -- 2072
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2073
						if entry.workDir then -- 2074
							originFeed:emit("RestoreFeedEntry", entry) -- 2074
						end -- 2074
						originFeed.visible = true -- 2075
					end -- 2073
				end, -- 2072
				onPlay = function(current) -- 2076
					return startMobilePlay(current, true) -- 2076
				end -- 2076
			})) -- 2068
		end -- 2063
	} -- 1979
	if not (App.platform == "Emscripten") then -- 2079
		feedOptions.onOpenWebIDE = function() -- 2080
			if HttpServer.wsConnectionCount > 0 then -- 2081
				return -- 2081
			end -- 2081
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2082
			return trackMobileHost(panel.startMobileWebIDE({ -- 2084
				getState = function() -- 2084
					local code = getAuthCode() -- 2085
					local now = os.time() -- 2086
					local pending = AuthSession.getPending() -- 2087
					if pending and now >= pending.expiresAt then -- 2088
						pending = nil -- 2088
					end -- 2088
					return { -- 2090
						url = _anon_func_11(webStatus), -- 2090
						pin = code, -- 2091
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2092
						pending = pending -- 2093
					} -- 2089
				end, -- 2084
				approve = AuthSession.approvePending -- 2095
			})) -- 2083
		end -- 2080
	end -- 2079
	return restartMobileFeed() -- 2097
end -- 1867
if mobileMode then -- 2099
	applyUIMode(true) -- 2099
end -- 2099
return _module_0 -- 1
