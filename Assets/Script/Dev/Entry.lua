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
local _anon_func_5 = function(_with_0, project) -- 988
	if project ~= nil then -- 988
		return project.kind -- 988
	end -- 988
	return nil -- 988
end -- 988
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
			local project -- 984
			if file then -- 984
				project = Director:findProjectEntry(file, false, true) -- 984
			end -- 984
			if root then -- 985
				project = project or Director:findProjectEntry(root, true, true) -- 985
			end -- 985
			if project and project.needsBuild then -- 986
				project = Director:findProjectEntry(project.root, false) -- 987
				if _anon_func_5(_with_0, project) ~= "dora" then -- 988
					project = nil -- 988
				end -- 988
			end -- 986
			if not project then -- 989
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 989
			end -- 989
			allEntries.importRestoreIDE = false -- 990
			allClear() -- 991
			return enterEntryAsync({ -- 992
				entryName = Path:getName(project.root), -- 992
				fileName = project.file, -- 992
				workDir = project.root, -- 992
				projectRoot = project.root, -- 992
				projectKind = project.kind, -- 992
				runKind = "project" -- 992
			}) -- 992
		end)) -- 982
	end) -- 981
	_with_0:gslot("RepositoryImportDone", function() -- 993
		return Director.systemScheduler:schedule(once(function() -- 994
			stop() -- 995
			if allEntries.importRestoreIDE then -- 996
				allEntries.importRestoreIDE = false -- 997
				return emit("AppWebView", "/ide/show", true) -- 998
			end -- 996
		end)) -- 994
	end) -- 993
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 999
		return Director.systemScheduler:schedule(once(function() -- 1000
			stop() -- 1001
			updateEntries() -- 1002
			local project = Director:findProjectEntry(root or file, true, true) -- 1003
			allEntries.importFocusedFile = project and project.file or file -- 1004
			allEntries.importReveal = true -- 1005
		end)) -- 1000
	end) -- 999
	return _with_0 -- 918
end -- 917
setupEventHandlers() -- 1008
clearTempFiles() -- 1009
local downloadFile -- 1011
downloadFile = function(url, target) -- 1011
	return Director.systemScheduler:schedule(once(function() -- 1011
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1012
			if quit then -- 1013
				return true -- 1013
			end -- 1013
			emit("AppWS", "Send", json.encode({ -- 1015
				name = "Download", -- 1015
				url = url, -- 1015
				status = "downloading", -- 1015
				progress = current / total -- 1016
			})) -- 1014
			return false -- 1012
		end) -- 1012
		return emit("AppWS", "Send", json.encode(success and { -- 1019
			name = "Download", -- 1019
			url = url, -- 1019
			status = "completed", -- 1019
			progress = 1.0 -- 1020
		} or { -- 1022
			name = "Download", -- 1022
			url = url, -- 1022
			status = "failed", -- 1022
			progress = 0.0 -- 1023
		})) -- 1018
	end)) -- 1011
end -- 1011
_module_0["downloadFile"] = downloadFile -- 1011
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1084
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1084
	label.alignment = "Left" -- 1085
	label.textWidth = width - fontSize -- 1086
	label.text = err -- 1087
	return label -- 1084
end -- 1084
enterEntryAsync = function(entry) -- 1026
	allEntries.runId = allEntries.runId + 1 -- 1027
	local launchRunId = allEntries.runId -- 1028
	isInEntry = false -- 1029
	App.idled = false -- 1030
	emit(Profiler.EventName, "ClearLoader") -- 1031
	currentEntry = entry -- 1032
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1033
	sleep() -- 1034
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1035
		return false, "superseded" -- 1035
	end -- 1035
	local success, failure = xpcall(function() -- 1036
		if workDir == nil then -- 1037
			workDir = entry.projectPath or Path:getPath(file) -- 1037
		end -- 1037
		if entry.needsBuild then -- 1038
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1039
			file, workDir, kind = project.file, project.root, project.kind -- 1040
		end -- 1038
		local _list_0 = GetProjectSearchPaths(workDir) -- 1041
		for _index_0 = 1, #_list_0 do -- 1041
			local directory = _list_0[_index_0] -- 1041
			Content:insertSearchPath(1, directory) -- 1042
		end -- 1041
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1043
			local ok, message = Director:runProjectGame(file) -- 1044
			if not ok then -- 1045
				error(message or "Could not start the project.") -- 1045
			end -- 1045
		else -- 1047
			local result -- 1047
			if kind and Path:getExt(file) == "yue" then -- 1047
				result = dofile(file) -- 1048
			else -- 1050
				result = require(file) -- 1050
			end -- 1047
			if "function" == type(result) then -- 1051
				result(entry.argument) -- 1051
			end -- 1051
		end -- 1043
		return nil -- 1052
	end, function(msg) -- 1052
		return debug.traceback(msg) -- 1054
	end) -- 1036
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1055
		return false, "superseded" -- 1055
	end -- 1055
	if not success then -- 1056
		local err = failure -- 1057
		Log("Error", err) -- 1058
		allClear() -- 1059
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1060
		local viewWidth, viewHeight -- 1061
		do -- 1061
			local _obj_0 = View.size -- 1061
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1061
		end -- 1061
		local width, height = viewWidth - 20, viewHeight - 20 -- 1062
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1063
		Director.ui:addChild((function() -- 1064
			local root = AlignNode() -- 1064
			do -- 1065
				local _obj_0 = App.bufferSize -- 1065
				width, height = _obj_0.width, _obj_0.height -- 1065
			end -- 1065
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1066
			root:onAppChange(function(settingName) -- 1067
				if settingName == "Size" then -- 1067
					do -- 1068
						local _obj_0 = App.bufferSize -- 1068
						width, height = _obj_0.width, _obj_0.height -- 1068
					end -- 1068
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1069
				end -- 1067
			end) -- 1067
			root:addChild((function() -- 1070
				local _with_0 = ScrollArea({ -- 1071
					width = width, -- 1071
					height = height, -- 1072
					paddingX = 0, -- 1073
					paddingY = 50, -- 1074
					viewWidth = height, -- 1075
					viewHeight = height -- 1076
				}) -- 1070
				root:onAlignLayout(function(w, h) -- 1078
					_with_0.position = Vec2(w / 2, h / 2) -- 1079
					w = w - 20 -- 1080
					h = h - 20 -- 1081
					_with_0.view.children.first.textWidth = w - fontSize -- 1082
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1083
				end) -- 1078
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1084
				return _with_0 -- 1070
			end)()) -- 1070
			return root -- 1064
		end)()) -- 1064
	end -- 1056
	return success, failure -- 1088
end -- 1026
_module_0["enterEntryAsync"] = enterEntryAsync -- 1026
local enterDemoEntry -- 1090
enterDemoEntry = function(entry) -- 1090
	return thread(function() -- 1090
		return enterEntryAsync(entry) -- 1090
	end) -- 1090
end -- 1090
local reloadCurrentEntry -- 1092
reloadCurrentEntry = function() -- 1092
	if currentEntry then -- 1093
		allClear() -- 1094
		return enterDemoEntry(currentEntry) -- 1095
	end -- 1093
end -- 1092
Director.clearColor = Color(0xff1a1a1a) -- 1097
local descColor = Color(0xffa1a1a1) -- 1098
local extraOperations -- 1101
do -- 1101
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1102
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1103
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1104
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1105
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1106
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1107
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1108
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1109
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1110
	local ossLicenses = nil -- 1111
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1112
	local workspaceState = { -- 1113
		failedSetFolder = false, -- 1113
		copyPathFeedbackUntil = 0 -- 1113
	} -- 1113
	local statusFlags = { -- 1114
		"NoResize", -- 1114
		"NoMove", -- 1114
		"NoCollapse", -- 1114
		"AlwaysAutoResize", -- 1114
		"NoSavedSettings" -- 1114
	} -- 1114
	extraOperations = function() -- 1121
		local zh = useChinese -- 1122
		if isDesktop then -- 1123
			local alwaysOnTop = config.alwaysOnTop -- 1124
			do -- 1125
				local changed -- 1125
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1125
				if changed then -- 1125
					App.alwaysOnTop = alwaysOnTop -- 1126
					config.alwaysOnTop = alwaysOnTop -- 1127
				end -- 1125
			end -- 1125
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1128
			do -- 1129
				local changed -- 1129
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1129
				if changed then -- 1129
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1130
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1131
				end -- 1129
			end -- 1129
			SameLine() -- 1132
			TextColored(descColor, "(?)") -- 1133
			if IsItemHovered() then -- 1134
				BeginTooltip(function() -- 1135
					return PushTextWrapPos(360, function() -- 1136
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1137
					end) -- 1136
				end) -- 1135
			end -- 1134
		end -- 1123
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1152
		do -- 1156
			local changed -- 1156
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1156
			if changed then -- 1156
				config.showPreview = showPreview -- 1157
				updateEntries() -- 1158
				if not showPreview then -- 1159
					thread(function() -- 1160
						collectgarbage() -- 1161
						return Cache:removeUnused("Texture") -- 1162
					end) -- 1160
				end -- 1159
			end -- 1156
		end -- 1156
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1163
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1164
			if changed then -- 1164
				config.webIDEEnabled = webIDEEnabled -- 1165
				App.webIDEEnabled = webIDEEnabled -- 1166
			end -- 1164
		end -- 1163
		do -- 1167
			local themeColor = App.themeColor -- 1168
			local writablePath = config.writablePath -- 1169
			SeparatorText(zh and "工作目录" or "Workspace") -- 1170
			PushTextWrapPos(400, function() -- 1171
				return TextColored(themeColor, writablePath) -- 1172
			end) -- 1171
			if not isDesktop then -- 1173
				goto skipSetting -- 1173
			end -- 1173
			if Button(zh and "复制路径" or "Copy Path") then -- 1174
				App:setClipboardText(writablePath) -- 1175
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1176
			end -- 1174
			SameLine() -- 1177
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1178
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1179
					workspaceState.missingWorkspace = nil -- 1180
					if App.platform == "Windows" then -- 1181
						App:openURL(writablePath) -- 1182
					else -- 1184
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1184
							return string.format("%%%02X", char:byte()) -- 1184
						end) -- 1184
						App:openURL("file://" .. encodedPath) -- 1185
					end -- 1181
				else -- 1187
					workspaceState.missingWorkspace = writablePath -- 1187
				end -- 1179
			end -- 1178
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1188
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1189
			end -- 1188
			if workspaceState.missingWorkspace ~= writablePath then -- 1190
				workspaceState.missingWorkspace = nil -- 1190
			end -- 1190
			if workspaceState.missingWorkspace then -- 1191
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1192
			end -- 1191
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1193
			if Button(zh and "改变目录" or "Set Folder") then -- 1194
				chooseWorkspace(function(result) -- 1195
					if result.code == "INVALID_WORKSPACE" then -- 1196
						workspaceState.failedSetFolder = true -- 1196
					end -- 1196
				end) -- 1195
			end -- 1194
			if workspaceState.failedSetFolder then -- 1197
				workspaceState.failedSetFolder = false -- 1198
				OpenPopup(popupName) -- 1199
			end -- 1197
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1200
			BeginPopupModal(popupName, statusFlags, function() -- 1201
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1202
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1203
					return CloseCurrentPopup() -- 1204
				end -- 1203
			end) -- 1201
			SameLine() -- 1205
			if Button(zh and "使用默认" or "Use Default") then -- 1206
				setWorkspace(Content.appPath) -- 1207
			end -- 1206
			Separator() -- 1208
			::skipSetting:: -- 1209
		end -- 1167
		renderAgentStorage(zh) -- 1210
		if isOSSLicenseExist then -- 1211
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1212
				if not ossLicenses then -- 1213
					local licenseText = Content:load("LICENSES") -- 1214
					if licenseText then -- 1214
						local GSplit -- 1215
						do -- 1215
							local _obj_0 = require("Utils") -- 1215
							GSplit = _obj_0.GSplit -- 1215
						end -- 1215
						ossLicenses = { } -- 1216
						licenseText = licenseText:gsub("\r\n", "\n") -- 1217
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1218
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1219
							if name then -- 1219
								ossLicenses[#ossLicenses + 1] = { -- 1220
									name, -- 1220
									text -- 1220
								} -- 1220
							end -- 1219
						end -- 1218
					end -- 1214
				end -- 1213
				if ossLicenses then -- 1221
					OpenPopup(ossLicensePopup) -- 1221
				end -- 1221
			end -- 1212
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1222
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1223
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1224
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1225
				return BeginPopupModal(ossLicensePopup, true, { -- 1228
					"NoSavedSettings" -- 1228
				}, function() -- 1229
					for _index_0 = 1, #ossLicenses do -- 1230
						local _des_0 = ossLicenses[_index_0] -- 1230
						local firstLine, text = _des_0[1], _des_0[2] -- 1230
						local name, license = firstLine:match("(.+): (.+)") -- 1232
						if name then -- 1232
							TextColored(themeColor, name) -- 1233
							SameLine() -- 1234
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1235
								return TextWrapped(text) -- 1235
							end) -- 1235
						end -- 1232
					end -- 1230
				end) -- 1225
			end) -- 1225
		end -- 1211
		if not App.debugging then -- 1238
			return -- 1238
		end -- 1238
		return TreeNode(zh and "开发操作" or "Development", function() -- 1239
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1240
				OpenPopup("build") -- 1240
			end -- 1240
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1241
				return BeginPopup("build", function() -- 1241
					if Selectable(zh and "编译" or "Compile") then -- 1242
						doCompile(false) -- 1242
					end -- 1242
					Separator() -- 1243
					if Selectable(zh and "压缩" or "Minify") then -- 1244
						doCompile(true) -- 1244
					end -- 1244
					Separator() -- 1245
					if Selectable(zh and "清理" or "Clean") then -- 1246
						return doClean() -- 1246
					end -- 1246
				end) -- 1241
			end) -- 1241
			if isInEntry then -- 1247
				if waitForWebStart then -- 1248
					BeginDisabled(function() -- 1249
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1249
					end) -- 1249
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1250
					reloadDevEntry() -- 1251
				end -- 1248
			end -- 1247
			do -- 1252
				local changed -- 1252
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1252
				if changed then -- 1252
					View.scale = scaleContent and screenScale or 1 -- 1253
				end -- 1252
			end -- 1252
			do -- 1254
				local changed -- 1254
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1254
				if changed then -- 1254
					config.engineDev = engineDev -- 1255
				end -- 1254
			end -- 1254
			do -- 1256
				local changed -- 1256
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1256
				if changed then -- 1256
					config.webIDETourCompleted = webIDETourCompleted -- 1257
				end -- 1256
			end -- 1256
			if testingThread then -- 1258
				return BeginDisabled(function() -- 1259
					return Button(zh and "开始自动测试" or "Test automatically") -- 1259
				end) -- 1259
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1260
				testingThread = thread(function() -- 1261
					local _ <close> = setmetatable({ }, { -- 1262
						__close = function() -- 1262
							allClear() -- 1263
							testingThread = nil -- 1264
							isInEntry = true -- 1265
							currentEntry = nil -- 1266
							return print("Testing done!") -- 1267
						end -- 1262
					}) -- 1262
					for _, entry in ipairs(allEntries) do -- 1268
						allClear() -- 1269
						print("Start " .. tostring(entry.entryName)) -- 1270
						enterDemoEntry(entry) -- 1271
						sleep(2) -- 1272
						print("Stop " .. tostring(entry.entryName)) -- 1273
					end -- 1268
				end) -- 1261
			end -- 1258
		end) -- 1239
	end -- 1121
end -- 1101
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1275
local iconTex = nil -- 1276
Director.systemScheduler:schedule(once(function() -- 1277
	if Cache:loadAsync(icon) then -- 1277
		iconTex = Texture2D(icon) -- 1277
	end -- 1277
end)) -- 1277
local webStatus = nil -- 1279
local urlClicked = nil -- 1280
local authCode = string.format("%06d", math.random(0, 999999)) -- 1282
local authCodeExpiresAt = os.time() + 30.0 -- 1284
local invalidateAuthCode -- 1285
invalidateAuthCode = function() -- 1285
	authCode = string.format("%06d", math.random(0, 999999)) -- 1286
	authCodeExpiresAt = os.time() + 30.0 -- 1287
end -- 1285
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1285
local getAuthCode -- 1288
getAuthCode = function() -- 1288
	if os.time() >= authCodeExpiresAt then -- 1289
		invalidateAuthCode() -- 1289
	end -- 1289
	return authCode -- 1290
end -- 1288
_module_0["getAuthCode"] = getAuthCode -- 1288
local AuthSession -- 1292
do -- 1292
	local pending = nil -- 1293
	local session = nil -- 1294
	AuthSession = { -- 1296
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1296
			pending = { -- 1298
				sessionId = sessionId, -- 1298
				confirmCode = confirmCode, -- 1299
				expiresAt = expiresAt, -- 1300
				ttl = ttl, -- 1301
				approved = false -- 1302
			} -- 1297
		end, -- 1296
		getPending = function() -- 1304
			return pending -- 1304
		end, -- 1304
		approvePending = function(sessionId) -- 1306
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1307
				pending.approved = true -- 1308
				return true -- 1309
			end -- 1307
			return false -- 1310
		end, -- 1306
		clearPending = function() -- 1312
			pending = nil -- 1312
		end, -- 1312
		setSession = function(sessionId, sessionSecret) -- 1314
			session = { -- 1316
				sessionId = sessionId, -- 1316
				sessionSecret = sessionSecret -- 1317
			} -- 1315
		end, -- 1314
		getSession = function() -- 1319
			return session -- 1319
		end -- 1319
	} -- 1295
end -- 1292
_module_0["AuthSession"] = AuthSession -- 1292
local transparant = Color(0x0) -- 1322
local windowFlags = { -- 1323
	"NoTitleBar", -- 1323
	"NoResize", -- 1323
	"NoMove", -- 1323
	"NoCollapse", -- 1323
	"NoSavedSettings", -- 1323
	"NoFocusOnAppearing", -- 1323
	"NoBringToFrontOnFocus" -- 1323
} -- 1323
local statusFlags = { -- 1332
	"NoTitleBar", -- 1332
	"NoResize", -- 1332
	"NoMove", -- 1332
	"NoCollapse", -- 1332
	"AlwaysAutoResize", -- 1332
	"NoSavedSettings" -- 1332
} -- 1332
local displayWindowFlags = { -- 1340
	"NoDecoration", -- 1340
	"NoSavedSettings", -- 1340
	"NoMove", -- 1340
	"NoScrollWithMouse", -- 1340
	"AlwaysAutoResize", -- 1340
	"NoFocusOnAppearing" -- 1340
} -- 1340
local shutdownEngine -- 1348
shutdownEngine = function() -- 1348
	allClear() -- 1349
	App.devMode = false -- 1350
	return App:shutdown() -- 1351
end -- 1348
local _anon_func_7 = function(allEntries, currentIndex) -- 1412
	if currentIndex > 1 then -- 1412
		return allEntries[currentIndex - 1] -- 1413
	else -- 1415
		return allEntries[#allEntries] -- 1415
	end -- 1412
end -- 1412
local _anon_func_8 = function(allEntries, currentIndex) -- 1419
	if currentIndex < #allEntries then -- 1419
		return allEntries[currentIndex + 1] -- 1420
	else -- 1422
		return allEntries[1] -- 1422
	end -- 1419
end -- 1419
local _anon_func_9 = function(allEntries) -- 1462
	local _val_0 = allEntries.urlHandlerState -- 1462
	return "other" == _val_0 or "error" == _val_0 -- 1462
end -- 1462
do -- 1354
	local gamepadInputWindowFlags = { -- 1355
		"NoDecoration", -- 1355
		"NoSavedSettings", -- 1355
		"NoMove", -- 1355
		"NoScrollbar", -- 1355
		"NoScrollWithMouse", -- 1355
		"NoFocusOnAppearing", -- 1355
		"NoBringToFrontOnFocus" -- 1355
	} -- 1355
	local initFooter = true -- 1364
	local gamepadInputFocused = false -- 1365
	footerWindow = threadLoop(function() -- 1366
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1367
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1368
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1369
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1370
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1371
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1372
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1373
		if mobileMode then -- 1374
			return -- 1374
		end -- 1374
		local zh = useChinese -- 1375
		if HttpServer.wsConnectionCount > 0 then -- 1376
			return -- 1377
		end -- 1376
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1378
			if App.platform == "Emscripten" then -- 1379
				stop() -- 1381
			else -- 1383
				shutdownEngine() -- 1383
			end -- 1379
		end -- 1378
		do -- 1384
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1385
			if ctrl and Keyboard:isKeyDown("Q") then -- 1386
				stop() -- 1387
			end -- 1386
			if ctrl and Keyboard:isKeyDown("Z") then -- 1388
				reloadCurrentEntry() -- 1389
			end -- 1388
			if ctrl and Keyboard:isKeyDown(",") then -- 1390
				if showFooter then -- 1391
					showStats = not showStats -- 1391
				else -- 1391
					showStats = true -- 1391
				end -- 1391
				showFooter = true -- 1392
				config.showFooter = showFooter -- 1393
				config.showStats = showStats -- 1394
			end -- 1390
			if ctrl and Keyboard:isKeyDown(".") then -- 1395
				if showFooter then -- 1396
					showConsole = not showConsole -- 1396
				else -- 1396
					showConsole = true -- 1396
				end -- 1396
				showFooter = true -- 1397
				config.showFooter = showFooter -- 1398
				config.showConsole = showConsole -- 1399
			end -- 1395
			if ctrl and Keyboard:isKeyDown("/") then -- 1400
				showFooter = not showFooter -- 1401
				config.showFooter = showFooter -- 1402
			end -- 1400
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1403
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1404
			local currentIndex = nil -- 1405
			for i, entry in ipairs(allEntries) do -- 1406
				if currentEntry == entry then -- 1407
					currentIndex = i -- 1408
				end -- 1407
			end -- 1406
			if left then -- 1409
				allClear() -- 1410
				if currentIndex == nil then -- 1411
					currentIndex = #allEntries + 1 -- 1411
				end -- 1411
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1412
			end -- 1409
			if right then -- 1416
				allClear() -- 1417
				if currentIndex == nil then -- 1418
					currentIndex = 0 -- 1418
				end -- 1418
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1419
			end -- 1416
		end -- 1384
		if not showEntry then -- 1423
			return -- 1423
		end -- 1423
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1425
			reloadDevEntry() -- 1429
		end -- 1425
		if initFooter then -- 1430
			initFooter = false -- 1431
		end -- 1430
		local width, height -- 1433
		do -- 1433
			local _obj_0 = App.visualSize -- 1433
			width, height = _obj_0.width, _obj_0.height -- 1433
		end -- 1433
		if isInEntry then -- 1434
			gamepadInputFocused = false -- 1435
		else -- 1437
			SetNextWindowBgAlpha(0.0) -- 1437
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1438
			SetNextWindowPos(Vec2.zero, "Always") -- 1439
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1440
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1441
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1442
						if not gamepadInputFocused then -- 1443
							SetWindowFocus("DoraGamepadInput") -- 1444
							gamepadInputFocused = true -- 1445
						end -- 1443
					end) -- 1442
				end) -- 1441
			end) -- 1440
		end -- 1434
		if isInEntry or showFooter then -- 1447
			SetNextWindowSize(Vec2(width, 50)) -- 1448
			SetNextWindowPos(Vec2(0, height - 50)) -- 1449
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1450
				return PushStyleVar("WindowRounding", 0, function() -- 1451
					return Begin("Footer", windowFlags, function() -- 1452
						Separator() -- 1453
						if iconTex then -- 1454
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1455
								showStats = not showStats -- 1456
								config.showStats = showStats -- 1457
							end -- 1455
							SameLine() -- 1458
						end -- 1454
						if Button(">_", Vec2(30, 30)) then -- 1459
							showConsole = not showConsole -- 1460
							config.showConsole = showConsole -- 1461
						end -- 1459
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1462
							SameLine() -- 1463
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1464
								emit("AppURLHandler", "register") -- 1465
							end -- 1464
						end -- 1462
						if isInEntry and updateState.available then -- 1466
							SameLine() -- 1467
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1468
								allClear() -- 1469
								enterDemoEntry({ -- 1471
									entryName = "SelfUpdater", -- 1471
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1472
								}) -- 1470
							end -- 1468
						end -- 1466
						if not isInEntry then -- 1473
							SameLine() -- 1474
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1475
							local currentIndex = nil -- 1476
							for i, entry in ipairs(allEntries) do -- 1477
								if currentEntry == entry then -- 1478
									currentIndex = i -- 1479
								end -- 1478
							end -- 1477
							if currentIndex then -- 1480
								if currentIndex > 1 then -- 1481
									SameLine() -- 1482
									if Button("<<", Vec2(30, 30)) then -- 1483
										allClear() -- 1484
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1485
									end -- 1483
								end -- 1481
								if currentIndex < #allEntries then -- 1486
									SameLine() -- 1487
									if Button(">>", Vec2(30, 30)) then -- 1488
										allClear() -- 1489
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1490
									end -- 1488
								end -- 1486
							end -- 1480
							SameLine() -- 1491
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1492
								reloadCurrentEntry() -- 1493
							end -- 1492
							if back then -- 1494
								allClear() -- 1495
								isInEntry = true -- 1496
								currentEntry = nil -- 1497
							end -- 1494
						end -- 1473
					end) -- 1452
				end) -- 1451
			end) -- 1450
		end -- 1447
		if isInEntry then -- 1499
			local showURL = true -- 1500
			local webIDEWidth -- 1501
			do -- 1501
				local base -- 1502
				if updateState.available then -- 1502
					base = 460 -- 1502
				else -- 1502
					base = 360 -- 1502
				end -- 1502
				local extra = 35 -- 1503
				webIDEWidth = base + extra -- 1504
			end -- 1501
			if width < webIDEWidth then -- 1505
				showURL = false -- 1505
			end -- 1505
			SetNextWindowBgAlpha(0.0) -- 1506
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1507
			Begin("Web IDE", displayWindowFlags, function() -- 1508
				local pending = AuthSession.getPending() -- 1509
				if pending and os.time() >= pending.expiresAt then -- 1510
					pending = nil -- 1510
				end -- 1510
				local hovered = false -- 1511
				if not pending and showURL then -- 1512
					do -- 1513
						local url -- 1513
						if webStatus ~= nil then -- 1513
							url = webStatus.url -- 1513
						end -- 1513
						if url then -- 1513
							if isDesktop and not config.fullScreen then -- 1514
								if urlClicked then -- 1515
									BeginDisabled(function() -- 1516
										return Button(url) -- 1516
									end) -- 1516
								elseif Button(url) then -- 1517
									urlClicked = once(function() -- 1518
										return sleep(5) -- 1518
									end) -- 1518
									App:openURL("http://localhost:8866") -- 1519
								end -- 1515
							else -- 1521
								TextColored(descColor, url) -- 1521
							end -- 1514
						else -- 1523
							TextColored(descColor, zh and '不可用' or 'not available') -- 1523
						end -- 1513
					end -- 1513
					hovered = IsItemHovered() -- 1524
				else -- 1526
					TextColored(descColor, "(?)") -- 1526
					hovered = IsItemHovered() -- 1527
				end -- 1512
				SameLine() -- 1528
				local themeColor = App.themeColor -- 1529
				if pending then -- 1530
					if not pending.approved then -- 1531
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1532
						local ttl = pending.ttl or 1 -- 1533
						PushStyleColor("Text", themeColor, function() -- 1534
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1535
							hovered = hovered or IsItemHovered() -- 1536
						end) -- 1534
						SameLine() -- 1537
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1538
							AuthSession.approvePending(pending.sessionId) -- 1539
						end -- 1538
						if hovered then -- 1540
							return BeginTooltip(function() -- 1541
								return PushTextWrapPos(280, function() -- 1542
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1543
								end) -- 1542
							end) -- 1541
						end -- 1540
					end -- 1531
				else -- 1545
					PushStyleColor("Text", themeColor, function() -- 1545
						local code = getAuthCode() -- 1546
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1547
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1548
						hovered = hovered or IsItemHovered() -- 1549
					end) -- 1545
					if hovered then -- 1550
						return BeginTooltip(function() -- 1551
							return PushTextWrapPos(280, function() -- 1552
								local url -- 1553
								if webStatus ~= nil then -- 1553
									url = webStatus.url -- 1553
								end -- 1553
								if url then -- 1553
									local address -- 1554
									if showURL then -- 1554
										address = "Web IDE" -- 1554
									else -- 1554
										address = url -- 1554
									end -- 1554
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1555
								else -- 1557
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1557
								end -- 1553
							end) -- 1552
						end) -- 1551
					end -- 1550
				end -- 1530
			end) -- 1508
		end -- 1499
		if not isInEntry then -- 1558
			SetNextWindowSize(Vec2(50, 50)) -- 1559
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1560
			PushStyleColor("WindowBg", transparant, function() -- 1561
				return Begin("Show", displayWindowFlags, function() -- 1561
					if width >= 370 then -- 1562
						local changed -- 1563
						changed, showFooter = Checkbox("##dev", showFooter) -- 1563
						if changed then -- 1563
							config.showFooter = showFooter -- 1564
						end -- 1563
					end -- 1562
				end) -- 1561
			end) -- 1561
		end -- 1558
		if isInEntry or showFooter then -- 1566
			if showStats then -- 1567
				PushStyleVar("WindowRounding", 0, function() -- 1568
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1569
					SetNextWindowSize(Vec2(0, height - 50)) -- 1570
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1571
					config.showStats = showStats -- 1572
				end) -- 1568
			end -- 1567
			if showConsole then -- 1573
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1574
				return PushStyleVar("WindowRounding", 6, function() -- 1575
					return ShowConsole() -- 1576
				end) -- 1575
			end -- 1573
		end -- 1566
	end) -- 1366
end -- 1354
do -- 1579
	local MaxWidth <const> = 960 -- 1580
	local toolOpen = false -- 1582
	local filterText = nil -- 1583
	allEntries.anyEntryMatched = false -- 1584
	allEntries.match = function(name) -- 1585
		local res = not filterText or name:lower():match(filterText) -- 1586
		if res then -- 1587
			allEntries.anyEntryMatched = true -- 1587
		end -- 1587
		return res -- 1588
	end -- 1585
	allEntries.thinSep = function() -- 1590
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1590
			return ImGui.SeparatorText("") -- 1590
		end) -- 1590
	end -- 1590
	entryWindow = threadLoop(function() -- 1592
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1593
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1594
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1595
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1596
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1597
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1598
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1599
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1600
		local connected = syncWebIDEControl() -- 1601
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1603
			if not allEntries.pendingPackagePath then -- 1604
				local path = App:takeReceivedFile() -- 1605
				if path ~= "" then -- 1606
					allEntries.pendingPackagePath = path -- 1606
				end -- 1606
			end -- 1604
			if allEntries.pendingPackagePath then -- 1607
				allEntries.mobileControl.pendingUIMode = true -- 1607
			end -- 1607
		end -- 1603
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1609
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1610
			allEntries.mobileControl.pendingUIMode = nil -- 1611
			applyUIMode(nextMode) -- 1612
		end -- 1609
		if mobileMode and not connected then -- 1613
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1614
				local _list_0 = getMobileFeedEntries() -- 1615
				for _index_0 = 1, #_list_0 do -- 1615
					local entry = _list_0[_index_0] -- 1615
					if entry.fileName == allEntries.importFocusedFile then -- 1616
						feedHost:emit("RestoreFeedEntry", entry) -- 1617
						allEntries.importReveal = false -- 1618
						break -- 1619
					end -- 1616
				end -- 1615
			end -- 1614
			if isInEntry and not feedHost then -- 1620
				applyUIMode(true) -- 1620
			end -- 1620
			return -- 1621
		end -- 1613
		if App.fpsLimited ~= config.fpsLimited then -- 1622
			config.fpsLimited = App.fpsLimited -- 1623
		end -- 1622
		if App.targetFPS ~= config.targetFPS then -- 1624
			config.targetFPS = App.targetFPS -- 1625
		end -- 1624
		if View.vsync ~= config.vsync then -- 1626
			config.vsync = View.vsync -- 1627
		end -- 1626
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1628
			config.fixedFPS = Director.scheduler.fixedFPS -- 1629
		end -- 1628
		if Director.profilerSending ~= config.webProfiler then -- 1630
			config.webProfiler = Director.profilerSending -- 1631
		end -- 1630
		if urlClicked then -- 1632
			local _, result = coroutine.resume(urlClicked) -- 1633
			if result then -- 1634
				coroutine.close(urlClicked) -- 1635
				urlClicked = nil -- 1636
			end -- 1634
		end -- 1632
		if not isInEntry then -- 1637
			return -- 1637
		end -- 1637
		local zh = useChinese -- 1638
		local themeColor = App.themeColor -- 1639
		if connected then -- 1640
			local width, height -- 1641
			do -- 1641
				local _obj_0 = App.visualSize -- 1641
				width, height = _obj_0.width, _obj_0.height -- 1641
			end -- 1641
			SetNextWindowBgAlpha(0.5) -- 1642
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1643
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1644
				Separator() -- 1645
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1646
				if iconTex then -- 1647
					Image(icon, Vec2(24, 24)) -- 1648
					SameLine() -- 1649
				end -- 1647
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1650
				TextColored(descColor, slogon) -- 1651
				return Separator() -- 1652
			end) -- 1644
			return -- 1653
		end -- 1640
		if not showEntry then -- 1654
			return -- 1654
		end -- 1654
		local fullWidth, height -- 1656
		do -- 1656
			local _obj_0 = App.visualSize -- 1656
			fullWidth, height = _obj_0.width, _obj_0.height -- 1656
		end -- 1656
		local width = math.min(MaxWidth, fullWidth) -- 1657
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1658
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1659
		SetNextWindowPos(Vec2.zero) -- 1660
		SetNextWindowBgAlpha(0) -- 1661
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1662
		do -- 1663
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1664
				return Begin("Dora Dev", windowFlags, function() -- 1665
					Dummy(Vec2(fullWidth - 20, 0)) -- 1666
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1667
					SameLine() -- 1668
					if Button(zh and "Go 模式" or "Go Mode") then -- 1669
						setUIMode("mobile") -- 1670
					end -- 1669
					if fullWidth >= 540 then -- 1671
						SameLine() -- 1672
						Dummy(Vec2(fullWidth - 540, 0)) -- 1673
						SameLine() -- 1674
						SetNextItemWidth(zh and -95 or -140) -- 1675
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1676
							"AutoSelectAll" -- 1676
						}) then -- 1676
							config.filter = filterBuf.text -- 1677
							allEntries.importFocusedFile = nil -- 1678
							allEntries.importReveal = false -- 1679
						end -- 1676
						SameLine() -- 1680
						if Button(zh and '下载' or 'Download') then -- 1681
							ImGui.OpenPopup("project-download") -- 1681
						end -- 1681
						ImGui.BeginPopup("project-download", function() -- 1682
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1683
								emit("RepositoryImport", nil) -- 1684
							end -- 1683
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1685
								allClear() -- 1686
								return enterDemoEntry({ -- 1688
									entryName = "ResourceDownloader", -- 1688
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1689
								}) -- 1687
							end -- 1685
						end) -- 1682
					end -- 1671
					return Separator() -- 1690
				end) -- 1665
			end) -- 1664
		end -- 1663
		allEntries.anyEntryMatched = false -- 1692
		SetNextWindowPos(Vec2(0, 50)) -- 1693
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1694
		local scrollbarSize <const> = 25 -- 1696
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1697
		do -- 1698
			return PushStyleColor("WindowBg", transparant, function() -- 1699
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1700
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1701
						return PushStyleVar("Alpha", 1, function() -- 1702
							return Begin("Content", windowFlags, function() -- 1703
								local DemoViewWidth <const> = 220 -- 1704
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1705
								if filterText then -- 1706
									filterText = filterText:lower() -- 1706
								end -- 1706
								if App.platform == "Emscripten" then -- 1707
									Dora.globals.webProjects.draw(zh, themeColor) -- 1708
									allEntries.anyEntryMatched = true -- 1709
								end -- 1707
								if #gamesInDev > 0 then -- 1710
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1711
									Columns(columns, false) -- 1712
									local realViewWidth = GetColumnWidth() - 50 -- 1713
									for _index_0 = 1, #gamesInDev do -- 1714
										local game = gamesInDev[_index_0] -- 1714
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1715
										local displayName = getEntryTitle(game) -- 1723
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1724
											allEntries.anyEntryMatched = true -- 1725
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1726
											SameLine() -- 1727
											if allEntries.importFocusedFile == fileName then -- 1728
												PushStyleColor("Text", themeColor, function() -- 1729
													return TextWrapped(displayName) -- 1729
												end) -- 1729
											else -- 1731
												TextWrapped(displayName) -- 1731
											end -- 1728
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1732
												ImGui.SetScrollHereY(0.5) -- 1733
												allEntries.importReveal = false -- 1734
											end -- 1732
											if columns > 1 then -- 1735
												if bannerFile and bannerTex then -- 1736
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1737
													local displayWidth <const> = realViewWidth -- 1738
													texHeight = displayWidth * texHeight / texWidth -- 1739
													texWidth = displayWidth -- 1740
													Dummy(Vec2.zero) -- 1741
													SameLine() -- 1742
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1743
												end -- 1736
											else -- 1745
												if bannerFile and bannerTex then -- 1745
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1746
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1747
													local sizing = 0.8 -- 1748
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1749
													texWidth = displayWidth * sizing -- 1750
													if texWidth > 500 then -- 1751
														sizing = 0.6 -- 1752
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1753
														texWidth = displayWidth * sizing -- 1754
													end -- 1751
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1755
													Dummy(Vec2(padding, 0)) -- 1756
													SameLine() -- 1757
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1758
												end -- 1745
											end -- 1735
											if game.needsBuild then -- 1759
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1760
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1761
												enterDemoEntry(game) -- 1762
											end -- 1759
											if #tests == 0 and #examples == 0 then -- 1763
												allEntries.thinSep() -- 1764
											end -- 1763
											NextColumn() -- 1765
										end -- 1724
										local showSep = false -- 1766
										if #examples > 0 then -- 1767
											local showExample = false -- 1768
											for _index_1 = 1, #examples do -- 1769
												local _des_0 = examples[_index_1] -- 1769
												local entryName = _des_0.entryName -- 1769
												if allEntries.match(entryName) then -- 1770
													showExample = true -- 1770
													break -- 1770
												end -- 1770
											end -- 1769
											if showExample then -- 1771
												showSep = true -- 1772
												Columns(1, false) -- 1773
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1774
												SameLine() -- 1775
												local opened -- 1776
												if (filterText ~= nil) then -- 1776
													opened = showExample -- 1776
												else -- 1776
													opened = false -- 1776
												end -- 1776
												if game.exampleOpen == nil then -- 1777
													game.exampleOpen = opened -- 1777
												end -- 1777
												SetNextItemOpen(game.exampleOpen) -- 1778
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1779
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1780
														Columns(maxColumns, false) -- 1781
														for _index_1 = 1, #examples do -- 1782
															local example = examples[_index_1] -- 1782
															local entryName = example.entryName -- 1783
															if not allEntries.match(entryName) then -- 1784
																goto _continue_0 -- 1784
															end -- 1784
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1785
																if Button(entryName, Vec2(-1, 40)) then -- 1786
																	enterDemoEntry(example) -- 1787
																end -- 1786
																return NextColumn() -- 1788
															end) -- 1785
															opened = true -- 1789
															::_continue_0:: -- 1783
														end -- 1782
													end) -- 1780
												end) -- 1779
												game.exampleOpen = opened -- 1790
											end -- 1771
										end -- 1767
										if #tests > 0 then -- 1791
											local showTest = false -- 1792
											for _index_1 = 1, #tests do -- 1793
												local _des_0 = tests[_index_1] -- 1793
												local entryName = _des_0.entryName -- 1793
												if allEntries.match(entryName) then -- 1794
													showTest = true -- 1794
													break -- 1794
												end -- 1794
											end -- 1793
											if showTest then -- 1795
												showSep = true -- 1796
												Columns(1, false) -- 1797
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1798
												SameLine() -- 1799
												local opened -- 1800
												if (filterText ~= nil) then -- 1800
													opened = showTest -- 1800
												else -- 1800
													opened = false -- 1800
												end -- 1800
												if game.testOpen == nil then -- 1801
													game.testOpen = opened -- 1801
												end -- 1801
												SetNextItemOpen(game.testOpen) -- 1802
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1803
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1804
														Columns(maxColumns, false) -- 1805
														for _index_1 = 1, #tests do -- 1806
															local test = tests[_index_1] -- 1806
															local entryName = test.entryName -- 1807
															if not allEntries.match(entryName) then -- 1808
																goto _continue_0 -- 1808
															end -- 1808
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1809
																if Button(entryName, Vec2(-1, 40)) then -- 1810
																	enterDemoEntry(test) -- 1811
																end -- 1810
																return NextColumn() -- 1812
															end) -- 1809
															opened = true -- 1813
															::_continue_0:: -- 1807
														end -- 1806
													end) -- 1804
												end) -- 1803
												game.testOpen = opened -- 1814
											end -- 1795
										end -- 1791
										if showSep then -- 1815
											Columns(1, false) -- 1816
											allEntries.thinSep() -- 1817
											Columns(columns, false) -- 1818
										end -- 1815
									end -- 1714
								end -- 1710
								if #doraTools > 0 then -- 1819
									local showTool = false -- 1820
									for _index_0 = 1, #doraTools do -- 1821
										local tool = doraTools[_index_0] -- 1821
										local displayName = getEntryTitle(tool) -- 1822
										if allEntries.match(displayName) then -- 1823
											showTool = true -- 1823
											break -- 1823
										end -- 1823
									end -- 1821
									if not showTool then -- 1824
										goto endEntry -- 1824
									end -- 1824
									Columns(1, false) -- 1825
									TextColored(themeColor, "Dora SSR:") -- 1826
									SameLine() -- 1827
									Text(zh and "开发支持" or "Development Support") -- 1828
									Separator() -- 1829
									if #doraTools > 0 then -- 1830
										local opened -- 1831
										if (filterText ~= nil) then -- 1831
											opened = showTool -- 1831
										else -- 1831
											opened = false -- 1831
										end -- 1831
										SetNextItemOpen(toolOpen) -- 1832
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1833
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1834
												Columns(maxColumns, false) -- 1835
												for _index_0 = 1, #doraTools do -- 1836
													local tool = doraTools[_index_0] -- 1836
													local displayName = getEntryTitle(tool) -- 1837
													if not allEntries.match(displayName) then -- 1838
														goto _continue_0 -- 1838
													end -- 1838
													if Button(displayName, Vec2(-1, 40)) then -- 1839
														enterDemoEntry(tool) -- 1840
													end -- 1839
													NextColumn() -- 1841
													::_continue_0:: -- 1837
												end -- 1836
												Columns(1, false) -- 1842
												opened = true -- 1843
											end) -- 1834
										end) -- 1833
										toolOpen = opened -- 1844
									end -- 1830
								end -- 1819
								::endEntry:: -- 1845
								if not allEntries.anyEntryMatched then -- 1846
									SetNextWindowBgAlpha(0) -- 1847
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1848
									Begin("Entries Not Found", displayWindowFlags, function() -- 1849
										Separator() -- 1850
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1851
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1852
										return Separator() -- 1853
									end) -- 1849
								end -- 1846
								Columns(1, false) -- 1854
								Dummy(Vec2(100, 80)) -- 1855
								return ScrollWhenDraggingOnVoid() -- 1856
							end) -- 1703
						end) -- 1702
					end) -- 1701
				end) -- 1700
			end) -- 1699
		end -- 1698
	end) -- 1592
end -- 1579
if not (App.platform == "Emscripten") then -- 1861
	local sceneModuleCache = moduleCache -- 1862
	moduleCache = { } -- 1863
	webStatus = oldRequire("Script.Dev.WebServer") -- 1864
	moduleCache = sceneModuleCache -- 1865
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1866
		thread(function() -- 1867
			wait(function() -- 1868
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1868
			end) -- 1868
			if App.webIDEEnabled then -- 1869
				return emit("AppWebView", "/ide/show", true) -- 1869
			end -- 1869
		end) -- 1867
	end -- 1866
end -- 1861
local _anon_func_10 = function(saved) -- 1892
	local _val_0 = saved.kind -- 1892
	return "local" == _val_0 or "discover" == _val_0 -- 1892
end -- 1892
local _anon_func_11 = function(saved) -- 1896
	local _val_0 = saved.activeTab -- 1896
	return "local" == _val_0 or "discover" == _val_0 -- 1896
end -- 1896
local _anon_func_12 = function(webStatus) -- 2094
	if webStatus ~= nil then -- 2094
		return webStatus.url -- 2094
	end -- 2094
	return nil -- 2094
end -- 2094
startMobileUI = function() -- 1871
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1872
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1873
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1874
	local getMobileFeedResources -- 1875
	do -- 1875
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1875
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1875
	end -- 1875
	local loadCachedCatalog -- 1876
	do -- 1876
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1876
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1876
	end -- 1876
	local getResourceInstallPath, getInstalledCatalogResource -- 1877
	do -- 1877
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1877
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1877
	end -- 1877
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1878
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1879
	local feedOptions = nil -- 1880
	local mobileLaunchErrors = { } -- 1881
	local withMobileLaunchErrors -- 1882
	withMobileLaunchErrors = function(items) -- 1882
		for _index_0 = 1, #items do -- 1883
			local item = items[_index_0] -- 1883
			item.launchError = mobileLaunchErrors[item.id] -- 1884
		end -- 1883
		return items -- 1885
	end -- 1882
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1886
	local loadRememberedMobileFeedState -- 1887
	loadRememberedMobileFeedState = function() -- 1887
		local raw = rememberedMobileFeedData -- 1888
		if not (type(raw) == "string" and raw ~= "") then -- 1889
			return -- 1889
		end -- 1889
		local ok, saved = pcall(json.decode, raw) -- 1890
		if not (ok and type(saved) == "table") then -- 1891
			return -- 1891
		end -- 1891
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1892
			local state = { -- 1893
				activeTab = saved.kind -- 1893
			} -- 1893
			state[saved.kind] = saved -- 1894
			return state -- 1895
		end -- 1892
		local state = { -- 1896
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1896
		} -- 1896
		local _list_0 = { -- 1897
			"local", -- 1897
			"discover" -- 1897
		} -- 1897
		for _index_0 = 1, #_list_0 do -- 1897
			local kind = _list_0[_index_0] -- 1897
			local entry = saved[kind] -- 1898
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1899
				state[kind] = entry -- 1899
			end -- 1899
		end -- 1897
		return state -- 1900
	end -- 1887
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1901
		activeTab = "local" -- 1901
	} -- 1901
	local rememberMobileFeedEntry -- 1902
	rememberMobileFeedEntry = function(entry) -- 1902
		rememberedMobileFeedState.activeTab = entry.kind -- 1903
		rememberedMobileFeedState[entry.kind] = { -- 1905
			id = entry.id, -- 1905
			kind = entry.kind, -- 1906
			workDir = entry.workDir, -- 1907
			fileName = entry.fileName -- 1908
		} -- 1904
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1910
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1911
		local data = rememberedMobileFeedData -- 1912
		return thread(function() -- 1913
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1913
				{ -- 1913
					data -- 1913
				} -- 1913
			}) -- 1913
		end) -- 1913
	end -- 1902
	local restartMobileFeed -- 1914
	restartMobileFeed = function(entry) -- 1914
		if feedHost then -- 1915
			feedHost:removeFromParent(true) -- 1915
		end -- 1915
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1916
		local initialEntries = { } -- 1917
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1918
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1919
		feedOptions.initialEntries = initialEntries -- 1920
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1921
	end -- 1914
	local startMobilePlay -- 1922
	startMobilePlay = function(entry, resumeRemix) -- 1922
		if resumeRemix == nil then -- 1922
			resumeRemix = false -- 1922
		end -- 1922
		if HttpServer.wsConnectionCount > 0 then -- 1923
			return -- 1923
		end -- 1923
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1924
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1925
			if resumeRemix and remixHost and remixHost.parent then -- 1926
				remixHost.visible = true -- 1927
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1928
			else -- 1930
				restartMobileFeed(entry) -- 1930
			end -- 1926
			return -- 1931
		end -- 1924
		local originFeed = feedHost -- 1932
		local originRemix = resumeRemix and remixHost or nil -- 1933
		if originRemix then -- 1934
			originRemix.visible = false -- 1935
		else -- 1937
			if remixHost then -- 1937
				remixHost:removeFromParent(true) -- 1937
			end -- 1937
			remixHost = nil -- 1938
		end -- 1934
		mobileLaunchErrors[entry.id] = nil -- 1939
		entry.launchError = nil -- 1940
		local playActive = true -- 1941
		local playHost = nil -- 1942
		local restoreMobileFeed -- 1943
		restoreMobileFeed = function() -- 1943
			if not playActive then -- 1944
				return -- 1944
			end -- 1944
			playActive = false -- 1945
			if playHost and playHost.parent then -- 1947
				playHost:removeFromParent(true) -- 1947
			end -- 1947
			playHost = nil -- 1948
			if not isInEntry then -- 1949
				allClear() -- 1949
			end -- 1949
			isInEntry = true -- 1950
			currentEntry = nil -- 1951
			if originRemix and originRemix.parent and mobileMode then -- 1952
				originRemix.visible = true -- 1953
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1954
			else -- 1956
				return restartMobileFeed(entry) -- 1956
			end -- 1952
		end -- 1943
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1958
			onExit = function() -- 1958
				return restoreMobileFeed() -- 1958
			end, -- 1958
			onRuntimeError = function() -- 1959
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1960
				return restoreMobileFeed() -- 1961
			end -- 1959
		})) -- 1957
		return thread(function() -- 1963
			local launchEntry -- 1967
			if entry.projectKind then -- 1967
				launchEntry = { -- 1968
					fileName = entry.fileName, -- 1968
					workDir = entry.launchDir, -- 1968
					projectKind = entry.projectKind, -- 1968
					needsBuild = entry.needsBuild -- 1968
				} -- 1968
			else -- 1970
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1970
			end -- 1967
			local runId = allEntries.runId + 1 -- 1971
			local success, err = enterEntryAsync(launchEntry) -- 1972
			if not playActive then -- 1973
				return -- 1973
			end -- 1973
			if success and not err then -- 1974
				local transition = oldRequire("Script.Dev.RunTransition") -- 1975
				success, err = transition.waitForFrameAsync({ -- 1976
					getCurrentEntryStatus = getCurrentEntryStatus -- 1976
				}, runId) -- 1976
			end -- 1974
			if not playActive then -- 1977
				return -- 1977
			end -- 1977
			if success and not err then -- 1978
				if originFeed and originFeed.parent then -- 1979
					originFeed.visible = false -- 1979
				end -- 1979
				return -- 1980
			end -- 1978
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1981
			return restoreMobileFeed() -- 1982
		end) -- 1963
	end -- 1922
	feedOptions = { -- 1984
		takeReceivedFile = function() -- 1984
			if allEntries.pendingPackagePath then -- 1985
				local path = allEntries.pendingPackagePath -- 1986
				allEntries.pendingPackagePath = nil -- 1987
				return path -- 1988
			end -- 1985
			return App:takeReceivedFile() -- 1989
		end, -- 1984
		onSwitchMode = function() -- 1990
			if HttpServer.wsConnectionCount == 0 then -- 1990
				allEntries.mobileControl.pendingUIMode = false -- 1990
			end -- 1990
		end, -- 1990
		onShutdown = shutdownEngine, -- 1991
		deleteProject = function(entry) -- 1992
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1993
				return false -- 1993
			end -- 1993
			for _index_0 = 1, #gamesInDev do -- 1995
				local game = gamesInDev[_index_0] -- 1995
				local path = game.projectPath -- 1996
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1997
					goto _continue_0 -- 1997
				end -- 1997
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1998
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1999
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2000
					return false -- 2000
				end -- 2000
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2001
					return false -- 2001
				end -- 2001
				local trash = Path(Content.writablePath, ".trash") -- 2002
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2004
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2005
					return false -- 2005
				end -- 2005
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2006
					return false -- 2006
				end -- 2006
				if Content:exist(target) then -- 2007
					return false -- 2007
				end -- 2007
				if not Content:move(path, target) then -- 2008
					return false -- 2008
				end -- 2008
				updateEntries() -- 2009
				do -- 2010
					return true -- 2010
				end -- 2010
				::_continue_0:: -- 1996
			end -- 1995
			return false -- 2011
		end, -- 1992
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2012
		getLocalEntries = function(importedProjectPath) -- 2013
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2014
			feedOptions.dirtyProjectPath = nil -- 2015
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2016
			local cached = loadCachedCatalog() -- 2017
			if cached.success and cached.snapshot then -- 2018
				for _index_0 = 1, #items do -- 2019
					local entry = items[_index_0] -- 2019
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2020
					if resource then -- 2021
						entry.resource = resource -- 2022
						entry.catalogCommit = cached.snapshot.commit -- 2023
					end -- 2021
				end -- 2019
			end -- 2018
			return items -- 2024
		end, -- 2013
		syncDiscover = function(onProgress, onDone, force) -- 2025
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2025
		end, -- 2025
		getDiscoverEntries = function() -- 2026
			local cached = loadCachedCatalog() -- 2027
			if not (cached.success and cached.snapshot) then -- 2028
				return { } -- 2028
			end -- 2028
			local items = { } -- 2029
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2030
			for _index_0 = 1, #_list_0 do -- 2030
				local resource = _list_0[_index_0] -- 2030
				local installed = lifecycle.isMobileResourceReady(resource) -- 2031
				local installPath = getResourceInstallPath(resource.id) -- 2032
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2033
				items[#items + 1] = { -- 2035
					id = resource.id, -- 2035
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2036
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2037
					kind = "discover", -- 2038
					bannerFile = resource.bannerPath, -- 2039
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2040
					sourceUrl = resource.versions[1].sources[1].url, -- 2041
					workDir = installed and installPath or nil, -- 2042
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2043
					installed = installed, -- 2044
					importOnly = importOnly, -- 2045
					resource = resource, -- 2046
					catalogCommit = cached.snapshot.commit, -- 2047
					launchError = mobileLaunchErrors[resource.id] -- 2048
				} -- 2034
			end -- 2030
			return items -- 2050
		end, -- 2026
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2051
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2052
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2053
			end), repairIncomplete, isCanceled) -- 2052
		end, -- 2051
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2055
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2056
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2057
			end), isCanceled) -- 2056
		end, -- 2055
		createProject = function(name, language) -- 2059
			local result = projectCreate.createMobileProject(name, language) -- 2060
			if not result.success then -- 2061
				return result -- 2061
			end -- 2061
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2062
			for _index_0 = 1, #_list_0 do -- 2062
				local entry = _list_0[_index_0] -- 2062
				if entry.workDir == result.workDir then -- 2063
					return { -- 2064
						success = true, -- 2064
						entry = entry -- 2064
					} -- 2064
				end -- 2063
			end -- 2062
			return { -- 2065
				success = false, -- 2065
				error = "created-project-not-found" -- 2065
			} -- 2065
		end, -- 2059
		onPlay = function(entry) -- 2066
			return startMobilePlay(entry) -- 2066
		end, -- 2066
		onRemix = function(entry, createProject) -- 2067
			if HttpServer.wsConnectionCount > 0 then -- 2068
				return -- 2068
			end -- 2068
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2069
			local originFeed = feedHost -- 2070
			feedHost.visible = false -- 2071
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2073
				entry = entry, -- 2073
				createProject = createProject, -- 2074
				onProjectChanged = function(current) -- 2075
					feedOptions.dirtyProjectPath = current.workDir -- 2075
				end, -- 2075
				onBack = function() -- 2076
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2077
						if entry.workDir then -- 2078
							originFeed:emit("RestoreFeedEntry", entry) -- 2078
						end -- 2078
						originFeed.visible = true -- 2079
					end -- 2077
				end, -- 2076
				onPlay = function(current) -- 2080
					return startMobilePlay(current, true) -- 2080
				end -- 2080
			})) -- 2072
		end -- 2067
	} -- 1983
	if not (App.platform == "Emscripten") then -- 2083
		feedOptions.onOpenWebIDE = function() -- 2084
			if HttpServer.wsConnectionCount > 0 then -- 2085
				return -- 2085
			end -- 2085
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2086
			return trackMobileHost(panel.startMobileWebIDE({ -- 2088
				getState = function() -- 2088
					local code = getAuthCode() -- 2089
					local now = os.time() -- 2090
					local pending = AuthSession.getPending() -- 2091
					if pending and now >= pending.expiresAt then -- 2092
						pending = nil -- 2092
					end -- 2092
					return { -- 2094
						url = _anon_func_12(webStatus), -- 2094
						pin = code, -- 2095
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2096
						pending = pending -- 2097
					} -- 2093
				end, -- 2088
				approve = AuthSession.approvePending -- 2099
			})) -- 2087
		end -- 2084
	end -- 2083
	return restartMobileFeed() -- 2101
end -- 1871
if mobileMode then -- 2103
	applyUIMode(true) -- 2103
end -- 2103
return _module_0 -- 1
