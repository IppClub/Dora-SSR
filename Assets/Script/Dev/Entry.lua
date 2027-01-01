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
local GodotNode <const> = GodotNode -- 11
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
local error <const> = error -- 11
local assert <const> = assert -- 11
local xpcall <const> = xpcall -- 11
local dofile <const> = dofile -- 11
local debug <const> = debug -- 11
local AlignNode <const> = AlignNode -- 11
local Label <const> = Label -- 11
local ImGui <const> = ImGui -- 11
local ipairs <const> = ipairs -- 11
local setmetatable <const> = setmetatable -- 11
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
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "windowsRenderer", "godotRenderingMethod", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "webIDELeftTab", "webIDERecentProjects", "showPreview", "mobileFeed", "goHandheld", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
config:load() -- 103
local windowsRenderer = App.platform == "Windows" and package.loaded["dora.windows_renderer"] -- 105
if windowsRenderer and not windowsRenderer() then -- 106
	windowsRenderer = nil -- 106
end -- 106
if windowsRenderer then -- 107
	if not ((function() -- 108
		local _val_0 = config.windowsRenderer -- 108
		return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 108
	end)()) then -- 108
		config.windowsRenderer = windowsRenderer() -- 109
	end -- 108
	if not ((function() -- 110
		local _val_0 = config.godotRenderingMethod -- 110
		return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 110
	end)()) then -- 110
		config.godotRenderingMethod = "auto" -- 111
	end -- 110
	GodotNode.renderingMethod = config.godotRenderingMethod -- 112
end -- 107
oldRequire("Dev.ImportIDE") -- 115
if not (config.webIDEEnabled ~= nil) then -- 117
	config.webIDEEnabled = true -- 118
end -- 117
App.webIDEEnabled = config.webIDEEnabled -- 119
if not (config.writablePath ~= nil) then -- 121
	config.writablePath = Content.appPath -- 122
end -- 121
if not (config.webIDEConnected ~= nil) then -- 124
	config.webIDEConnected = false -- 125
end -- 124
if (config.fpsLimited ~= nil) then -- 127
	App.fpsLimited = config.fpsLimited -- 128
else -- 130
	config.fpsLimited = App.fpsLimited -- 130
end -- 127
if (config.targetFPS ~= nil) then -- 132
	App.targetFPS = math.floor(config.targetFPS) -- 133
else -- 135
	config.targetFPS = App.targetFPS -- 135
end -- 132
if (config.vsync ~= nil) then -- 137
	View.vsync = config.vsync -- 138
else -- 140
	config.vsync = View.vsync -- 140
end -- 137
if (config.fixedFPS ~= nil) then -- 142
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 143
else -- 145
	config.fixedFPS = Director.scheduler.fixedFPS -- 145
end -- 142
if not (config.showPreview ~= nil) then -- 147
	config.showPreview = true -- 148
end -- 147
if not (config.mobileFeed ~= nil) then -- 150
	local _val_0 = App.platform -- 151
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 151
end -- 150
if not (config.webIDETourCompleted ~= nil) then -- 153
	config.webIDETourCompleted = false -- 154
end -- 153
if not (config.webIDELeftTab ~= nil) then -- 156
	config.webIDELeftTab = "projects" -- 157
end -- 156
if not (config.webIDERecentProjects ~= nil) then -- 159
	config.webIDERecentProjects = "[]" -- 160
end -- 159
local showEntry = true -- 163
if isDesktop then -- 165
	if config.fullScreen then -- 166
		App.fullScreen = true -- 167
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 168
		local size = Size(config.winWidth, config.winHeight) -- 169
		if App.winSize ~= size then -- 170
			App.winSize = size -- 171
		end -- 170
		local winX, winY -- 172
		do -- 172
			local _obj_0 = App.winPosition -- 172
			winX, winY = _obj_0.x, _obj_0.y -- 172
		end -- 172
		if (config.winX ~= nil) then -- 173
			winX = config.winX -- 174
		else -- 176
			config.winX = -1 -- 176
		end -- 173
		if (config.winY ~= nil) then -- 177
			winY = config.winY -- 178
		else -- 180
			config.winY = -1 -- 180
		end -- 177
		App.winPosition = Vec2(winX, winY) -- 181
	end -- 166
	if (config.alwaysOnTop ~= nil) then -- 182
		App.alwaysOnTop = config.alwaysOnTop -- 183
	else -- 185
		config.alwaysOnTop = false -- 185
	end -- 182
	if (config.virtualGamepadEnabled ~= nil) then -- 186
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 187
	else -- 189
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 189
	end -- 186
end -- 165
if (config.themeColor ~= nil) then -- 191
	App.themeColor = Color(config.themeColor) -- 192
else -- 194
	config.themeColor = App.themeColor:toARGB() -- 194
end -- 191
if not (config.locale ~= nil) then -- 196
	config.locale = App.locale -- 197
end -- 196
local showStats = false -- 199
if (config.showStats ~= nil) then -- 200
	showStats = config.showStats -- 201
else -- 203
	config.showStats = showStats -- 203
end -- 200
local showConsole = false -- 205
if (config.showConsole ~= nil) then -- 206
	showConsole = config.showConsole -- 207
else -- 209
	config.showConsole = showConsole -- 209
end -- 206
local showFooter = true -- 211
if (config.showFooter ~= nil) then -- 212
	showFooter = config.showFooter -- 213
else -- 215
	config.showFooter = showFooter -- 215
end -- 212
local setFooterVisible -- 217
setFooterVisible = function(visible) -- 217
	if visible == nil then -- 217
		visible = true -- 217
	end -- 217
	showFooter = visible -- 218
	config.showFooter = showFooter -- 219
end -- 217
_module_0["setFooterVisible"] = setFooterVisible -- 217
local filterBuf = Buffer(20) -- 221
if (config.filter ~= nil) then -- 222
	filterBuf.text = config.filter -- 223
else -- 225
	config.filter = "" -- 225
end -- 222
local engineDev = false -- 227
if (config.engineDev ~= nil) then -- 228
	engineDev = config.engineDev -- 229
else -- 231
	config.engineDev = engineDev -- 231
end -- 228
if (config.webProfiler ~= nil) then -- 233
	Director.profilerSending = config.webProfiler -- 234
else -- 236
	config.webProfiler = true -- 236
	Director.profilerSending = true -- 237
end -- 233
if not (config.drawerWidth ~= nil) then -- 239
	config.drawerWidth = 200 -- 240
end -- 239
_module_0.getConfig = function() -- 242
	return config -- 242
end -- 242
_module_0.getEngineDev = function() -- 243
	if not App.debugging then -- 244
		return false -- 244
	end -- 244
	return config.engineDev -- 245
end -- 243
_module_0.connectWebIDE = function(embedded) -- 247
	if embedded == nil then -- 247
		embedded = false -- 247
	end -- 247
	if not config.webIDEConnected then -- 248
		config.webIDEConnected = true -- 249
		if not embedded and isDesktop then -- 250
			local ratio = App.winSize.width / App.visualSize.width -- 251
			App.winSize = Size(640 * ratio, 480 * ratio) -- 252
		end -- 250
	end -- 248
end -- 247
local updateState = nil -- 255
local checkForUpdates -- 256
do -- 256
	local updateSceneCache = moduleCache -- 257
	moduleCache = { } -- 258
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 259
	moduleCache = updateSceneCache -- 260
	updateState = updater.getState() -- 262
	if config.updateNotificationVersion ~= App.version then -- 263
		config.updateNotification = false -- 264
	end -- 263
	config.updateNotificationVersion = App.version -- 265
	updateState.available = config.updateNotification == true -- 266
	local publishUpdateState -- 267
	publishUpdateState = function(state) -- 267
		updateState = state -- 268
		config.updateNotification = state.available -- 269
		config.updateNotificationVersion = App.version -- 270
		config.ignoredUpdateVersion = state.ignoredVersion -- 271
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 272
			config.lastUpdateCheck = state.checkedAt -- 273
		end -- 272
	end -- 267
	updater.bindEntryState((function() -- 274
		return updateState -- 274
	end), publishUpdateState, config.ignoredUpdateVersion) -- 274
	checkForUpdates = function(manual, source) -- 275
		if manual == nil then -- 275
			manual = true -- 275
		end -- 275
		if source == nil then -- 275
			source = nil -- 275
		end -- 275
		if not manual then -- 276
			if App.platform == "Emscripten" then -- 277
				return false -- 277
			end -- 277
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 278
				return false -- 279
			end -- 278
		end -- 276
		return updater.checkForUpdates(source) -- 280
	end -- 275
end -- 256
_module_0.getUpdateState = function() -- 281
	return updateState -- 281
end -- 281
_module_0.checkForUpdates = checkForUpdates -- 282
thread(function() -- 283
	sleep(2) -- 284
	return checkForUpdates(false) -- 285
end) -- 283
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 287
do -- 287
	local _obj_0 = require("Utils") -- 287
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 287
end -- 287
local yueext = yue.options.extension -- 288
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 290
local building = false -- 292
local getAllFiles -- 294
getAllFiles = function(path, exts, recursive) -- 294
	if recursive == nil then -- 294
		recursive = true -- 294
	end -- 294
	local filters = Set(exts) -- 295
	local files -- 296
	if recursive then -- 296
		files = Content:getAllFiles(path) -- 297
	else -- 299
		files = Content:getFiles(path) -- 299
	end -- 296
	local _accum_0 = { } -- 300
	local _len_0 = 1 -- 300
	for _index_0 = 1, #files do -- 300
		local file = files[_index_0] -- 300
		if not filters[Path:getExt(file)] then -- 301
			goto _continue_0 -- 301
		end -- 301
		_accum_0[_len_0] = file -- 302
		_len_0 = _len_0 + 1 -- 301
		::_continue_0:: -- 301
	end -- 300
	return _accum_0 -- 300
end -- 294
_module_0["getAllFiles"] = getAllFiles -- 294
local getFileEntries -- 304
getFileEntries = function(path, recursive, excludeFiles) -- 304
	if recursive == nil then -- 304
		recursive = true -- 304
	end -- 304
	if excludeFiles == nil then -- 304
		excludeFiles = nil -- 304
	end -- 304
	local entries = { } -- 305
	local excludes -- 306
	if excludeFiles then -- 306
		excludes = Set(excludeFiles) -- 307
	end -- 306
	local _list_0 = getAllFiles(path, { -- 308
		"lua", -- 308
		"xml", -- 308
		yueext, -- 308
		"tl" -- 308
	}, recursive) -- 308
	for _index_0 = 1, #_list_0 do -- 308
		local file = _list_0[_index_0] -- 308
		local entryName = Path:getName(file) -- 309
		if excludes and excludes[entryName] then -- 310
			goto _continue_0 -- 311
		end -- 310
		local fileName = Path:replaceExt(file, "") -- 312
		fileName = Path(path, fileName) -- 313
		local entryAdded -- 314
		for _index_1 = 1, #entries do -- 314
			local _des_0 = entries[_index_1] -- 314
			local ename, efile = _des_0.entryName, _des_0.fileName -- 314
			if entryName == ename and efile == fileName then -- 315
				entryAdded = true -- 315
				break -- 315
			end -- 315
		end -- 314
		if entryAdded then -- 316
			goto _continue_0 -- 316
		end -- 316
		local entry = { -- 317
			entryName = entryName, -- 317
			fileName = fileName -- 317
		} -- 317
		entries[#entries + 1] = entry -- 318
		::_continue_0:: -- 309
	end -- 308
	table.sort(entries, function(a, b) -- 319
		return a.entryName < b.entryName -- 319
	end) -- 319
	return entries -- 320
end -- 304
local allEntries = { -- 322
	dirty = { }, -- 322
	hasDirty = false, -- 322
	runId = 0 -- 322
} -- 322
allEntries.projectEntry = function(root, project, noPreview) -- 324
	project = Director:findProjectEntry(root) or project -- 325
	local projectPath = root -- 326
	local fileName, workDir = project.file, project.root -- 327
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 328
	local repo = nil -- 329
	if Content:exist(repoFile) then -- 330
		local str = Content:load(repoFile) -- 331
		if str then -- 331
			repo = json.decode(str) -- 332
		end -- 331
	end -- 330
	local entryName = Path:getName(root) -- 333
	local examples = { } -- 334
	local tests = { } -- 335
	local examplePath = Path(workDir, "Example") -- 336
	if Content:exist(examplePath) then -- 337
		local _list_0 = getFileEntries(examplePath) -- 338
		for _index_0 = 1, #_list_0 do -- 338
			local _des_0 = _list_0[_index_0] -- 338
			local name, ePath = _des_0.entryName, _des_0.fileName -- 338
			local entry = { -- 340
				entryName = name, -- 340
				fileName = Path(examplePath, ePath), -- 341
				workDir = workDir -- 342
			} -- 339
			examples[#examples + 1] = entry -- 344
		end -- 338
	end -- 337
	local testPath = Path(workDir, "Test") -- 345
	if Content:exist(testPath) then -- 346
		local _list_0 = getFileEntries(testPath) -- 347
		for _index_0 = 1, #_list_0 do -- 347
			local _des_0 = _list_0[_index_0] -- 347
			local name, tPath = _des_0.entryName, _des_0.fileName -- 347
			local entry = { -- 349
				entryName = name, -- 349
				fileName = Path(testPath, tPath), -- 350
				workDir = workDir -- 351
			} -- 348
			tests[#tests + 1] = entry -- 353
		end -- 347
	end -- 346
	local entry = { -- 354
		entryName = entryName, -- 354
		fileName = fileName, -- 354
		projectPath = projectPath, -- 354
		workDir = workDir, -- 354
		examples = examples, -- 354
		tests = tests, -- 354
		repo = repo, -- 354
		projectKind = project.kind, -- 354
		needsBuild = project.needsBuild -- 354
	} -- 354
	local bannerFile -- 355
	do -- 355
		local _val_0 -- 355
		repeat -- 355
			if noPreview then -- 356
				_val_0 = nil -- 356
				break -- 356
			end -- 356
			if not config.showPreview then -- 357
				_val_0 = nil -- 357
				break -- 357
			end -- 357
			local f = Path(projectPath, ".dora", "banner.jpg") -- 358
			if Content:exist(f) then -- 359
				_val_0 = f -- 359
				break -- 359
			end -- 359
			f = Path(projectPath, ".dora", "banner.png") -- 360
			if Content:exist(f) then -- 361
				_val_0 = f -- 361
				break -- 361
			end -- 361
			f = Path(projectPath, "Image", "banner.jpg") -- 362
			if Content:exist(f) then -- 363
				_val_0 = f -- 363
				break -- 363
			end -- 363
			f = Path(projectPath, "Image", "banner.png") -- 364
			if Content:exist(f) then -- 365
				_val_0 = f -- 365
				break -- 365
			end -- 365
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 366
			if Content:exist(f) then -- 367
				_val_0 = f -- 367
				break -- 367
			end -- 367
		until true -- 355
		bannerFile = _val_0 -- 355
	end -- 355
	if bannerFile then -- 369
		entry.bannerFile = bannerFile -- 372
		thread(function() -- 373
			if Cache:loadAsync(bannerFile) then -- 374
				local bannerTex = Texture2D(bannerFile) -- 375
				if bannerTex then -- 375
					entry.bannerTex = bannerTex -- 376
				end -- 375
			end -- 374
		end) -- 373
	end -- 369
	return entry -- 377
end -- 324
allEntries.scanDir = function(path, dir, noPreview) -- 379
	if noPreview == nil then -- 379
		noPreview = false -- 379
	end -- 379
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 380
		return { } -- 380
	end -- 380
	local root = Path(path, dir) -- 381
	do -- 382
		local project = Director:findProjectEntry(root, false, true) -- 382
		if project then -- 382
			return { -- 383
				allEntries.projectEntry(root, project, noPreview) -- 383
			} -- 383
		end -- 382
	end -- 382
	local dirs = Set({ }) -- 386
	local candidates = { } -- 387
	local _list_0 = Content:getAllFiles(root) -- 388
	for _index_0 = 1, #_list_0 do -- 388
		local file = _list_0[_index_0] -- 388
		local relative = Path:getPath(file) -- 389
		while relative ~= "" and not dirs[relative] do -- 390
			dirs[relative] = true -- 391
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 392
				candidates[#candidates + 1] = Path(root, relative) -- 393
			end -- 392
			relative = Path:getPath(relative) -- 394
		end -- 390
	end -- 388
	table.sort(candidates) -- 395
	local entries = { } -- 396
	for _index_0 = 1, #candidates do -- 397
		local candidate = candidates[_index_0] -- 397
		local insideProject -- 398
		for _index_1 = 1, #entries do -- 398
			local entry = entries[_index_1] -- 398
			local relative = Path:getRelative(candidate, entry.projectPath) -- 399
			local prefix = relative:sub(1, 3) -- 400
			if relative ~= "" and relative ~= ".." and prefix ~= "../" and prefix ~= "..\\" and not Content:isAbsolutePath(relative) then -- 401
				insideProject = true -- 401
				break -- 401
			end -- 401
		end -- 398
		if insideProject then -- 402
			goto _continue_0 -- 402
		end -- 402
		local project = Director:findProjectEntry(candidate, false, true) -- 403
		if project then -- 403
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 404
		end -- 403
		::_continue_0:: -- 398
	end -- 397
	return entries -- 405
end -- 379
local getProjectEntries -- 407
getProjectEntries = function(path, noPreview) -- 407
	if noPreview == nil then -- 407
		noPreview = false -- 407
	end -- 407
	local entries = { } -- 408
	local _list_0 = Content:getDirs(path) -- 409
	for _index_0 = 1, #_list_0 do -- 409
		local dir = _list_0[_index_0] -- 409
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 410
		for _index_1 = 1, #_list_1 do -- 410
			local entry = _list_1[_index_1] -- 410
			entries[#entries + 1] = entry -- 411
		end -- 410
	end -- 409
	table.sort(entries, function(a, b) -- 412
		return a.entryName < b.entryName -- 412
	end) -- 412
	return entries -- 413
end -- 407
_module_0["getProjectEntries"] = getProjectEntries -- 407
local gamesInDev -- 415
local doraTools -- 416
local isToolEntry -- 418
isToolEntry = function(entry) -- 418
	do -- 419
		local _type_0 = type(entry) -- 419
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 419
		if _tab_0 then -- 419
			local categories -- 419
			do -- 419
				local _obj_0 = entry.repo -- 419
				local _type_1 = type(_obj_0) -- 419
				if "table" == _type_1 or "userdata" == _type_1 then -- 419
					categories = _obj_0.categories -- 419
				end -- 419
			end -- 419
			if categories ~= nil then -- 419
				for _index_0 = 1, #categories do -- 420
					local category = categories[_index_0] -- 420
					if "string" == type(category) and category:lower() == "tool" then -- 421
						return true -- 422
					end -- 421
				end -- 420
			end -- 419
		end -- 419
	end -- 419
	return false -- 418
end -- 418
local getEntryTitle -- 424
getEntryTitle = function(entry) -- 424
	local title -- 425
	do -- 425
		local repo = entry.repo -- 425
		if repo then -- 425
			if repo.title and "table" == type(repo.title) then -- 426
				if useChinese then -- 427
					title = repo.title.zh -- 427
				else -- 427
					title = repo.title.en -- 427
				end -- 427
			end -- 426
		end -- 425
	end -- 425
	if title ~= nil then -- 428
		return title -- 428
	else -- 428
		return entry.entryName -- 428
	end -- 428
end -- 424
allEntries.rebuildEntries = function() -- 430
	gamesInDev = { } -- 431
	do -- 432
		local _accum_0 = { } -- 432
		local _len_0 = 1 -- 432
		local _list_0 = allEntries.builtinTools -- 432
		for _index_0 = 1, #_list_0 do -- 432
			local tool = _list_0[_index_0] -- 432
			_accum_0[_len_0] = tool -- 432
			_len_0 = _len_0 + 1 -- 432
		end -- 432
		doraTools = _accum_0 -- 432
	end -- 432
	local _list_0 = allEntries.projectEntries -- 433
	for _index_0 = 1, #_list_0 do -- 433
		local entry = _list_0[_index_0] -- 433
		if isToolEntry(entry) then -- 434
			entry.kind = "tool" -- 435
			doraTools[#doraTools + 1] = entry -- 436
		else -- 438
			entry.kind = "game" -- 438
			gamesInDev[#gamesInDev + 1] = entry -- 439
		end -- 434
	end -- 433
	for i = #allEntries, 1, -1 do -- 440
		allEntries[i] = nil -- 441
	end -- 440
	for _index_0 = 1, #gamesInDev do -- 442
		local game = gamesInDev[_index_0] -- 442
		allEntries[#allEntries + 1] = game -- 443
		local examples, tests = game.examples, game.tests -- 444
		for _index_1 = 1, #examples do -- 445
			local example = examples[_index_1] -- 445
			allEntries[#allEntries + 1] = example -- 446
		end -- 445
		for _index_1 = 1, #tests do -- 447
			local test = tests[_index_1] -- 447
			allEntries[#allEntries + 1] = test -- 448
		end -- 447
	end -- 442
end -- 430
local updateEntries -- 450
updateEntries = function() -- 450
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 451
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 452
	local _list_0 = allEntries.builtinTools -- 453
	for _index_0 = 1, #_list_0 do -- 453
		local tool = _list_0[_index_0] -- 453
		tool.kind = "tool" -- 454
		tool.builtin = true -- 455
		if tool.entryName == "RepositoryImporter" then -- 456
			tool.repo = { -- 457
				title = { -- 457
					en = "Import repository", -- 457
					zh = "从仓库导入" -- 457
				} -- 457
			} -- 457
		end -- 456
	end -- 453
	return allEntries.rebuildEntries() -- 458
end -- 450
allEntries.refreshDirtyProjects = function() -- 460
	if not allEntries.hasDirty then -- 461
		return -- 461
	end -- 461
	local dirty = allEntries.dirty -- 462
	allEntries.dirty = { } -- 463
	allEntries.hasDirty = false -- 464
	for projectPath in pairs(dirty) do -- 465
		do -- 466
			local _accum_0 = { } -- 466
			local _len_0 = 1 -- 466
			local _list_0 = allEntries.projectEntries -- 466
			for _index_0 = 1, #_list_0 do -- 466
				local entry = _list_0[_index_0] -- 466
				if entry.projectPath ~= projectPath then -- 466
					_accum_0[_len_0] = entry -- 466
					_len_0 = _len_0 + 1 -- 466
				end -- 466
			end -- 466
			allEntries.projectEntries = _accum_0 -- 466
		end -- 466
		local parentPath = Path:getPath(projectPath) -- 467
		local dir = Path:getFilename(projectPath) -- 468
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 469
		for _index_0 = 1, #_list_0 do -- 469
			local entry = _list_0[_index_0] -- 469
			if entry.projectPath == projectPath then -- 470
				do -- 471
					local _obj_0 = allEntries.projectEntries -- 471
					_obj_0[#_obj_0 + 1] = entry -- 471
				end -- 471
				break -- 472
			end -- 470
		end -- 469
	end -- 465
	table.sort(allEntries.projectEntries, function(a, b) -- 473
		return a.entryName < b.entryName -- 473
	end) -- 473
	return allEntries.rebuildEntries() -- 474
end -- 460
updateEntries() -- 476
local getLaunchEntries -- 478
getLaunchEntries = function(refresh) -- 478
	if refresh == nil then -- 478
		refresh = false -- 478
	end -- 478
	if refresh then -- 479
		updateEntries() -- 479
	end -- 479
	local toInfo -- 480
	toInfo = function(entry, kind) -- 480
		local file = entry.fileName -- 481
		local projectRoot = entry.projectPath -- 482
		local asProj = not entry.builtin -- 483
		return { -- 485
			name = getEntryTitle(entry), -- 485
			file = file, -- 486
			projectRoot = projectRoot, -- 487
			kind = kind, -- 488
			asProj = asProj, -- 489
			projectKind = entry.projectKind, -- 490
			builtin = entry.builtin == true -- 491
		} -- 484
	end -- 480
	local games -- 493
	do -- 493
		local _accum_0 = { } -- 493
		local _len_0 = 1 -- 493
		for _index_0 = 1, #gamesInDev do -- 493
			local game = gamesInDev[_index_0] -- 493
			_accum_0[_len_0] = toInfo(game, "game") -- 493
			_len_0 = _len_0 + 1 -- 493
		end -- 493
		games = _accum_0 -- 493
	end -- 493
	local tools -- 494
	do -- 494
		local _accum_0 = { } -- 494
		local _len_0 = 1 -- 494
		for _index_0 = 1, #doraTools do -- 494
			local tool = doraTools[_index_0] -- 494
			_accum_0[_len_0] = toInfo(tool, "tool") -- 494
			_len_0 = _len_0 + 1 -- 494
		end -- 494
		tools = _accum_0 -- 494
	end -- 494
	return { -- 495
		games = games, -- 495
		tools = tools -- 495
	} -- 495
end -- 478
_module_0["getLaunchEntries"] = getLaunchEntries -- 478
local _anon_func_0 = function(entry, useChinese) -- 512
	local _obj_0 = entry.repo -- 512
	if _obj_0 ~= nil then -- 512
		local _obj_1 = _obj_0.description -- 512
		if _obj_1 ~= nil then -- 512
			return _obj_1[useChinese and "zh" or "en"] -- 512
		end -- 512
		return nil -- 512
	end -- 512
	return nil -- 512
end -- 512
local getMobileFeedEntries -- 497
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 497
	if refresh == nil then -- 497
		refresh = false -- 497
	end -- 497
	if dirtyProjectPath == nil then -- 497
		dirtyProjectPath = nil -- 497
	end -- 497
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 498
		allEntries.dirty[dirtyProjectPath] = true -- 499
		allEntries.hasDirty = true -- 500
	end -- 498
	if refresh then -- 501
		allEntries.dirty = { } -- 502
		allEntries.hasDirty = false -- 503
		updateEntries() -- 504
	else -- 506
		allEntries.refreshDirtyProjects() -- 506
	end -- 501
	local items = { } -- 507
	for _index_0 = 1, #gamesInDev do -- 508
		local entry = gamesInDev[_index_0] -- 508
		items[#items + 1] = { -- 510
			id = entry.entryName, -- 510
			title = getEntryTitle(entry), -- 511
			description = _anon_func_0(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 512
			fileName = entry.fileName, -- 513
			workDir = entry.projectPath, -- 514
			launchDir = entry.workDir, -- 515
			projectKind = entry.projectKind, -- 516
			bannerFile = entry.bannerFile, -- 517
			needsBuild = entry.needsBuild, -- 518
			kind = "local" -- 519
		} -- 509
	end -- 508
	return items -- 521
end -- 497
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 497
local doCompile -- 523
doCompile = function(minify) -- 523
	if building then -- 524
		return -- 524
	end -- 524
	building = true -- 525
	local startTime = App.runningTime -- 526
	local luaFiles = { } -- 527
	local yueFiles = { } -- 528
	local xmlFiles = { } -- 529
	local tlFiles = { } -- 530
	local writablePath = Content.writablePath -- 531
	local buildPaths = { -- 533
		{ -- 534
			Content.assetPath, -- 534
			Path(writablePath, ".build"), -- 535
			"" -- 536
		} -- 533
	} -- 532
	for _index_0 = 1, #gamesInDev do -- 539
		local _des_0 = gamesInDev[_index_0] -- 539
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 539
		if not (projectKind == "dora") then -- 540
			goto _continue_0 -- 540
		end -- 540
		local gamePath = Path:getRelative(projectPath, writablePath) -- 541
		buildPaths[#buildPaths + 1] = { -- 543
			Path(writablePath, gamePath), -- 543
			Path(writablePath, ".build", gamePath), -- 544
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 545
			gamePath -- 546
		} -- 542
		::_continue_0:: -- 540
	end -- 539
	for _index_0 = 1, #buildPaths do -- 547
		local _des_0 = buildPaths[_index_0] -- 547
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 547
		if not Content:exist(inputPath) then -- 548
			goto _continue_1 -- 548
		end -- 548
		local _list_0 = getAllFiles(inputPath, { -- 550
			"lua" -- 550
		}) -- 550
		for _index_1 = 1, #_list_0 do -- 550
			local file = _list_0[_index_1] -- 550
			luaFiles[#luaFiles + 1] = { -- 552
				file, -- 552
				Path(inputPath, file), -- 553
				Path(outputPath, file), -- 554
				gamePath -- 555
			} -- 551
		end -- 550
		local _list_1 = getAllFiles(inputPath, { -- 557
			yueext -- 557
		}) -- 557
		for _index_1 = 1, #_list_1 do -- 557
			local file = _list_1[_index_1] -- 557
			yueFiles[#yueFiles + 1] = { -- 559
				file, -- 559
				Path(inputPath, file), -- 560
				Path(outputPath, Path:replaceExt(file, "lua")), -- 561
				searchPath, -- 562
				gamePath -- 563
			} -- 558
		end -- 557
		local _list_2 = getAllFiles(inputPath, { -- 565
			"xml" -- 565
		}) -- 565
		for _index_1 = 1, #_list_2 do -- 565
			local file = _list_2[_index_1] -- 565
			xmlFiles[#xmlFiles + 1] = { -- 567
				file, -- 567
				Path(inputPath, file), -- 568
				Path(outputPath, Path:replaceExt(file, "lua")), -- 569
				gamePath -- 570
			} -- 566
		end -- 565
		local _list_3 = getAllFiles(inputPath, { -- 572
			"tl" -- 572
		}) -- 572
		for _index_1 = 1, #_list_3 do -- 572
			local file = _list_3[_index_1] -- 572
			if not file:match(".*%.d%.tl$") then -- 573
				tlFiles[#tlFiles + 1] = { -- 575
					file, -- 575
					Path(inputPath, file), -- 576
					Path(outputPath, Path:replaceExt(file, "lua")), -- 577
					searchPath, -- 578
					gamePath -- 579
				} -- 574
			end -- 573
		end -- 572
		::_continue_1:: -- 548
	end -- 547
	local paths -- 581
	do -- 581
		local _tbl_0 = { } -- 581
		local _list_0 = { -- 582
			luaFiles, -- 582
			yueFiles, -- 582
			xmlFiles, -- 582
			tlFiles -- 582
		} -- 582
		for _index_0 = 1, #_list_0 do -- 582
			local files = _list_0[_index_0] -- 582
			for _index_1 = 1, #files do -- 583
				local file = files[_index_1] -- 583
				_tbl_0[Path:getPath(file[3])] = true -- 581
			end -- 581
		end -- 581
		paths = _tbl_0 -- 581
	end -- 581
	for path in pairs(paths) do -- 585
		Content:mkdir(path) -- 585
	end -- 585
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 587
	local fileCount = 0 -- 588
	local errors = { } -- 589
	for _index_0 = 1, #yueFiles do -- 590
		local _des_0 = yueFiles[_index_0] -- 590
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 590
		local filename -- 591
		if gamePath then -- 591
			filename = Path(gamePath, file) -- 591
		else -- 591
			filename = file -- 591
		end -- 591
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 592
			if not codes then -- 593
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 594
				return -- 595
			end -- 593
			local success, result = LintYueGlobals(codes, globals) -- 596
			local yueCodes -- 597
			if not success then -- 598
				yueCodes = Content:load(input) -- 599
				if yueCodes then -- 599
					local CheckTIC80Code -- 600
					do -- 600
						local _obj_0 = require("Utils") -- 600
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 600
					end -- 600
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 601
					if isTIC80 then -- 602
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 603
					end -- 602
				end -- 599
			end -- 598
			if success then -- 604
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 605
			else -- 607
				if yueCodes then -- 607
					local globalErrors = { } -- 608
					for _index_1 = 1, #result do -- 609
						local _des_1 = result[_index_1] -- 609
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 609
						local countLine = 1 -- 610
						local code = "" -- 611
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 612
							if countLine == line then -- 613
								code = lineCode -- 614
								break -- 615
							end -- 613
							countLine = countLine + 1 -- 616
						end -- 612
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 617
					end -- 609
					if #globalErrors > 0 then -- 618
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 618
					end -- 618
				else -- 620
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 620
				end -- 607
				if #errors == 0 then -- 621
					return codes -- 621
				end -- 621
			end -- 604
		end, function(success) -- 592
			if success then -- 622
				print("Yue compiled: " .. tostring(filename)) -- 622
			end -- 622
			fileCount = fileCount + 1 -- 623
		end) -- 592
	end -- 590
	thread(function() -- 625
		for _index_0 = 1, #xmlFiles do -- 626
			local _des_0 = xmlFiles[_index_0] -- 626
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 626
			local filename -- 627
			if gamePath then -- 627
				filename = Path(gamePath, file) -- 627
			else -- 627
				filename = file -- 627
			end -- 627
			local sourceCodes = Content:loadAsync(input) -- 628
			local codes, err = xml.tolua(sourceCodes) -- 629
			if not codes then -- 630
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 631
			else -- 633
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 633
				print("Xml compiled: " .. tostring(filename)) -- 634
			end -- 630
			fileCount = fileCount + 1 -- 635
		end -- 626
	end) -- 625
	thread(function() -- 637
		for _index_0 = 1, #tlFiles do -- 638
			local _des_0 = tlFiles[_index_0] -- 638
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 638
			local filename -- 639
			if gamePath then -- 639
				filename = Path(gamePath, file) -- 639
			else -- 639
				filename = file -- 639
			end -- 639
			local sourceCodes = Content:loadAsync(input) -- 640
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 641
			if not codes then -- 642
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 643
			else -- 645
				Content:saveAsync(output, codes) -- 645
				print("Teal compiled: " .. tostring(filename)) -- 646
			end -- 642
			fileCount = fileCount + 1 -- 647
		end -- 638
	end) -- 637
	return thread(function() -- 649
		wait(function() -- 650
			return fileCount == totalFiles -- 650
		end) -- 650
		if minify then -- 651
			local _list_0 = { -- 652
				yueFiles, -- 652
				xmlFiles, -- 652
				tlFiles -- 652
			} -- 652
			for _index_0 = 1, #_list_0 do -- 652
				local files = _list_0[_index_0] -- 652
				for _index_1 = 1, #files do -- 652
					local file = files[_index_1] -- 652
					local output = Path:replaceExt(file[3], "lua") -- 653
					luaFiles[#luaFiles + 1] = { -- 655
						Path:replaceExt(file[1], "lua"), -- 655
						output, -- 656
						output -- 657
					} -- 654
				end -- 652
			end -- 652
			local FormatMini -- 659
			do -- 659
				local _obj_0 = require("luaminify") -- 659
				FormatMini = _obj_0.FormatMini -- 659
			end -- 659
			for _index_0 = 1, #luaFiles do -- 660
				local _des_0 = luaFiles[_index_0] -- 660
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 660
				if Content:exist(input) then -- 661
					local sourceCodes = Content:loadAsync(input) -- 662
					local res, err = FormatMini(sourceCodes) -- 663
					if res then -- 664
						Content:saveAsync(output, res) -- 665
						print("Minify: " .. tostring(file)) -- 666
					else -- 668
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 668
					end -- 664
				else -- 670
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 670
				end -- 661
			end -- 660
			package.loaded["luaminify.FormatMini"] = nil -- 671
			package.loaded["luaminify.ParseLua"] = nil -- 672
			package.loaded["luaminify.Scope"] = nil -- 673
			package.loaded["luaminify.Util"] = nil -- 674
		end -- 651
		local errorMessage = table.concat(errors, "\n") -- 675
		if errorMessage ~= "" then -- 676
			print(errorMessage) -- 676
		end -- 676
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 677
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 678
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 679
		Content:clearPathCache() -- 680
		teal.clear() -- 681
		yue.clear() -- 682
		building = false -- 683
	end) -- 649
end -- 523
local doClean -- 685
doClean = function() -- 685
	if building then -- 686
		return -- 686
	end -- 686
	local writablePath = Content.writablePath -- 687
	local targetDir = Path(writablePath, ".build") -- 688
	Content:clearPathCache() -- 689
	if Content:remove(targetDir) then -- 690
		return print("Cleaned: " .. tostring(targetDir)) -- 691
	end -- 690
end -- 685
local screenScale = 2.0 -- 693
local scaleContent = false -- 694
local isInEntry = true -- 695
local currentEntry = nil -- 696
local footerWindow = nil -- 698
local entryWindow = nil -- 699
local testingThread = nil -- 700
local mobileMode = config.mobileFeed -- 701
allEntries.mobileControl = { } -- 702
local feedHost = nil -- 703
local remixHost = nil -- 704
local startMobileUI = nil -- 705
allEntries.mobileControl.webControlled = false -- 706
allEntries.mobileControl.mobileHosts = { } -- 707
allEntries.mobileControl.suspendedMobileHosts = { } -- 708
local trackMobileHost -- 710
trackMobileHost = function(host) -- 710
	do -- 711
		local _accum_0 = { } -- 711
		local _len_0 = 1 -- 711
		local _list_0 = allEntries.mobileControl.mobileHosts -- 711
		for _index_0 = 1, #_list_0 do -- 711
			local item = _list_0[_index_0] -- 711
			if item.parent then -- 711
				_accum_0[_len_0] = item -- 711
				_len_0 = _len_0 + 1 -- 711
			end -- 711
		end -- 711
		allEntries.mobileControl.mobileHosts = _accum_0 -- 711
	end -- 711
	do -- 712
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 712
		_obj_0[#_obj_0 + 1] = host -- 712
	end -- 712
	return host -- 713
end -- 710
local clearMobileUI -- 715
clearMobileUI = function() -- 715
	local _list_0 = allEntries.mobileControl.mobileHosts -- 716
	for _index_0 = 1, #_list_0 do -- 716
		local host = _list_0[_index_0] -- 716
		if host.parent then -- 717
			host:removeFromParent(true) -- 717
		end -- 717
	end -- 716
	allEntries.mobileControl.mobileHosts = { } -- 718
	allEntries.mobileControl.suspendedMobileHosts = { } -- 719
	feedHost = nil -- 720
	remixHost = nil -- 721
end -- 715
local syncWebIDEControl -- 723
syncWebIDEControl = function() -- 723
	local connected = HttpServer.wsConnectionCount > 0 -- 724
	if connected then -- 725
		allEntries.mobileControl.pendingUIMode = nil -- 726
		local _list_0 = allEntries.mobileControl.mobileHosts -- 727
		for _index_0 = 1, #_list_0 do -- 727
			local host = _list_0[_index_0] -- 727
			if not host.parent then -- 728
				goto _continue_0 -- 728
			end -- 728
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 729
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 730
				host:emit("SuspendLocalUI") -- 731
			end -- 729
			host.visible = false -- 732
			::_continue_0:: -- 728
		end -- 727
	elseif allEntries.mobileControl.webControlled then -- 733
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 734
			if host.parent then -- 735
				host.visible = visible -- 736
				host:emit("ResumeLocalUI") -- 737
			end -- 735
		end -- 734
		allEntries.mobileControl.suspendedMobileHosts = { } -- 738
	end -- 725
	allEntries.mobileControl.webControlled = connected -- 739
	return connected -- 740
end -- 723
local getUIMode -- 742
getUIMode = function() -- 742
	return mobileMode and "mobile" or "traditional" -- 742
end -- 742
_module_0["getUIMode"] = getUIMode -- 742
local setUIMode -- 743
setUIMode = function(mode) -- 743
	if not (("mobile" == mode or "traditional" == mode)) then -- 744
		return false -- 744
	end -- 744
	if HttpServer.wsConnectionCount > 0 then -- 745
		return false -- 745
	end -- 745
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 746
		return false -- 746
	end -- 746
	local wantsMobile = mode == "mobile" -- 747
	if wantsMobile == mobileMode then -- 748
		return true -- 748
	end -- 748
	if mobileMode then -- 749
		if not (feedHost and feedHost.visible) then -- 750
			return false -- 750
		end -- 750
		feedHost:emit("SwitchUIMode") -- 752
		return allEntries.mobileControl.pendingUIMode == false -- 753
	end -- 749
	allEntries.mobileControl.pendingUIMode = true -- 754
	return true -- 755
end -- 743
_module_0["setUIMode"] = setUIMode -- 743
local applyUIMode -- 757
applyUIMode = function(enabled) -- 757
	if HttpServer.wsConnectionCount > 0 then -- 759
		return false -- 759
	end -- 759
	if enabled then -- 760
		local ok, err = pcall(startMobileUI) -- 761
		if not ok then -- 762
			if feedHost then -- 763
				feedHost:removeFromParent(true) -- 763
			end -- 763
			feedHost = nil -- 764
			mobileMode = false -- 765
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 766
			return false -- 767
		end -- 762
	else -- 769
		clearMobileUI() -- 769
		updateEntries() -- 770
	end -- 760
	mobileMode = enabled -- 771
	config.mobileFeed = enabled -- 772
	return true -- 773
end -- 757
local setupEventHandlers = nil -- 775
local enterEntryAsync = nil -- 776
local allClear -- 778
allClear = function() -- 778
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 780
		clearMobileUI() -- 780
	end -- 780
	local systemNodes = { } -- 783
	local preserveSystemNode -- 784
	preserveSystemNode = function(node) -- 784
		if systemNodes[node] then -- 785
			return -- 785
		end -- 785
		systemNodes[node] = true -- 786
		do -- 787
			local clip = tolua.cast(node, "ClipNode") -- 787
			if clip then -- 787
				if clip.stencil then -- 788
					preserveSystemNode(clip.stencil) -- 788
				end -- 788
			end -- 787
		end -- 787
		return node:eachChild(function(child) -- 789
			preserveSystemNode(child) -- 790
			return false -- 791
		end) -- 789
	end -- 784
	for _index_0 = 1, #Routine do -- 792
		local routine = Routine[_index_0] -- 792
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 794
			goto _continue_0 -- 795
		else -- 797
			Routine:remove(routine) -- 797
		end -- 793
		::_continue_0:: -- 793
	end -- 792
	for _index_0 = 1, #moduleCache do -- 798
		local module = moduleCache[_index_0] -- 798
		package.loaded[module] = nil -- 799
	end -- 798
	moduleCache = { } -- 800
	oldRequire("Script.Dev.RunTransition").cleanup() -- 801
	if windowsRenderer then -- 802
		GodotNode.renderingMethod = config.godotRenderingMethod -- 802
	end -- 802
	Entity:clear() -- 803
	Platformer.Data:clear() -- 804
	Platformer.UnitAction:clear() -- 805
	Audio:stopAll(0.2) -- 806
	Struct:clear() -- 807
	View.nearPlaneDistance = 0.1 -- 810
	View.farPlaneDistance = 10000 -- 811
	View.fieldOfView = 45 -- 812
	View.postEffect = nil -- 813
	View.scale = scaleContent and screenScale or 1 -- 814
	Director.clearColor = Color(0xff1a1a1a) -- 815
	teal.clear() -- 816
	yue.clear() -- 817
	preserveSystemNode(Director.systemUI) -- 819
	for _, item in pairs(ubox()) do -- 820
		local node = tolua.cast(item, "Node") -- 821
		if node then -- 821
			if not systemNodes[node] then -- 822
				node:cleanup() -- 822
			end -- 822
		end -- 821
	end -- 820
	collectgarbage() -- 823
	collectgarbage() -- 824
	Wasm:clear() -- 825
	thread(function() -- 826
		sleep() -- 827
		return Cache:removeUnused() -- 828
	end) -- 826
	setupEventHandlers() -- 829
	Content.searchPaths = searchPaths -- 830
	App.idled = true -- 831
	if isDesktop and not isInEntry then -- 832
		App.fullScreen = config.fullScreen or false -- 832
	end -- 832
end -- 778
_module_0["allClear"] = allClear -- 778
local clearTempFiles -- 834
clearTempFiles = function() -- 834
	local writablePath = Content.writablePath -- 835
	local uploadPath = Path(writablePath, ".upload") -- 836
	if Content:exist(uploadPath) then -- 837
		local _list_0 = Content:getDirs(uploadPath) -- 839
		for _index_0 = 1, #_list_0 do -- 839
			local dir = _list_0[_index_0] -- 839
			if dir ~= "resume" then -- 840
				Content:remove(Path(uploadPath, dir)) -- 840
			end -- 840
		end -- 839
		local _list_1 = Content:getFiles(uploadPath) -- 841
		for _index_0 = 1, #_list_1 do -- 841
			local file = _list_1[_index_0] -- 841
			Content:remove(Path(uploadPath, file)) -- 842
		end -- 841
	end -- 837
	if Content:exist(Path(writablePath, ".download")) then -- 843
		return Content:remove(Path(writablePath, ".download")) -- 843
	end -- 843
end -- 834
local waitForWebStart = true -- 845
thread(function() -- 846
	sleep(2) -- 847
	waitForWebStart = false -- 848
end) -- 846
local reloadDevEntry -- 850
reloadDevEntry = function() -- 850
	return thread(function() -- 850
		waitForWebStart = true -- 851
		doClean() -- 852
		allClear() -- 853
		_G.require = oldRequire -- 854
		Dora.require = oldRequire -- 855
		package.loaded["Script.Dev.Entry"] = nil -- 856
		package.loaded["Script.Dev.WebServer"] = nil -- 857
		return Director.systemScheduler:schedule(function() -- 858
			Routine:clear() -- 859
			oldRequire("Script.Dev.Entry") -- 860
			return true -- 861
		end) -- 858
	end) -- 850
end -- 850
local setWorkspace -- 863
setWorkspace = function(path) -- 863
	clearTempFiles() -- 864
	Content.writablePath = path -- 865
	config.writablePath = Content.writablePath -- 866
	return thread(function() -- 867
		sleep() -- 868
		return reloadDevEntry() -- 869
	end) -- 867
end -- 863
_module_0["setWorkspace"] = setWorkspace -- 863
local chooseWorkspace -- 871
chooseWorkspace = function(callback, allowedConnections) -- 871
	if allowedConnections == nil then -- 871
		allowedConnections = nil -- 871
	end -- 871
	return App:openFileDialog(true, function(path) -- 872
		if path == "" then -- 873
			return callback({ -- 873
				success = false, -- 873
				cancelled = true -- 873
			}) -- 873
		end -- 873
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 874
			return callback({ -- 875
				success = false, -- 875
				code = "WEB_IDE_CONNECTED" -- 875
			}) -- 875
		end -- 874
		local relPath = Path:getRelative(Content.assetPath, path) -- 876
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 877
			setWorkspace(path) -- 878
			return callback({ -- 879
				success = true -- 879
			}) -- 879
		else -- 881
			return callback({ -- 881
				success = false, -- 881
				code = "INVALID_WORKSPACE" -- 881
			}) -- 881
		end -- 877
	end) -- 872
end -- 871
_module_0["chooseWorkspace"] = chooseWorkspace -- 871
local quit = false -- 883
local activeSearchId = 0 -- 885
local handleSearchFiles -- 887
handleSearchFiles = function(payload) -- 887
	if not payload then -- 888
		return -- 888
	end -- 888
	local id = payload.id -- 889
	if id == nil then -- 890
		return -- 890
	end -- 890
	activeSearchId = id -- 891
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 892
	if path == nil then -- 893
		path = "" -- 893
	end -- 893
	if exts == nil then -- 894
		exts = { } -- 894
	end -- 894
	if globs == nil then -- 895
		globs = { } -- 895
	end -- 895
	if extensionLevels == nil then -- 896
		extensionLevels = { } -- 896
	end -- 896
	if pattern == nil then -- 897
		pattern = "" -- 897
	end -- 897
	if pattern == "" then -- 899
		return -- 899
	end -- 899
	local useRegex = payload.useRegex == true -- 900
	local caseSensitive = payload.caseSensitive == true -- 901
	local includeContent = payload.includeContent ~= false -- 902
	local contentWindow = payload.contentWindow or 0 -- 903
	return Director.systemScheduler:schedule(once(function() -- 904
		local stopped = false -- 905
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 906
			if activeSearchId ~= id then -- 907
				stopped = true -- 908
				return true -- 909
			end -- 907
			emit("AppWS", "Send", json.encode({ -- 911
				name = "SearchFilesResult", -- 911
				id = id, -- 911
				result = result -- 911
			})) -- 910
			return false -- 913
		end) -- 906
		return emit("AppWS", "Send", json.encode({ -- 915
			name = "SearchFilesDone", -- 915
			id = id, -- 915
			stopped = stopped -- 915
		})) -- 914
	end)) -- 904
end -- 887
local stop -- 918
stop = function() -- 918
	if isInEntry then -- 919
		return false -- 919
	end -- 919
	allClear() -- 920
	isInEntry = true -- 921
	currentEntry = nil -- 922
	return true -- 923
end -- 918
_module_0["stop"] = stop -- 918
local getCurrentEntryStatus -- 925
getCurrentEntryStatus = function() -- 925
	local entry = currentEntry -- 926
	if not (entry and not isInEntry) then -- 927
		return { -- 927
			success = true, -- 927
			running = false, -- 927
			runId = allEntries.runId -- 927
		} -- 927
	end -- 927
	local status = { -- 929
		success = true, -- 929
		running = true, -- 930
		kind = entry.runKind or "file", -- 931
		runId = allEntries.runId, -- 932
		entryName = entry.entryName, -- 933
		fileName = entry.fileName -- 934
	} -- 928
	if entry.workDir then -- 935
		status.workDir = entry.workDir -- 935
	end -- 935
	if entry.projectRoot then -- 936
		status.projectRoot = entry.projectRoot -- 936
	end -- 936
	return status -- 937
end -- 925
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 925
local _anon_func_1 = function(_with_0) -- 1001
	local _val_0 = App.platform -- 1001
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 1001
end -- 1001
setupEventHandlers = function() -- 939
	local _with_0 = Director.postNode -- 940
	if windowsRenderer then -- 941
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 942
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 943
				return -- 943
			end -- 943
			config.windowsRenderer = backend -- 944
			config.godotRenderingMethod = method -- 945
			GodotNode.renderingMethod = method -- 946
		end) -- 942
	end -- 941
	if App.platform == "Windows" then -- 947
		_with_0:gslot("AppURLHandlerState", function(state) -- 948
			allEntries.urlHandlerState = state -- 949
			if state == "missing" then -- 950
				return emit("AppURLHandler", "register") -- 950
			end -- 950
		end) -- 948
		emit("AppURLHandler", "query") -- 951
	end -- 947
	_with_0:onAppEvent(function(eventType) -- 952
		if "Quit" == eventType then -- 953
			quit = true -- 954
			allClear() -- 955
			return clearTempFiles() -- 956
		elseif "Shutdown" == eventType then -- 957
			return stop() -- 958
		end -- 952
	end) -- 952
	_with_0:onAppChange(function(settingName) -- 959
		if "Theme" == settingName then -- 960
			config.themeColor = App.themeColor:toARGB() -- 961
		elseif "Locale" == settingName then -- 962
			config.locale = App.locale -- 963
			updateLocale() -- 964
			return teal.clear(true) -- 965
		elseif "FullScreen" == settingName then -- 966
			if isDesktop and isInEntry then -- 968
				config.fullScreen = App.fullScreen -- 968
			end -- 968
		elseif "Size" == settingName or "Position" == settingName then -- 969
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 970
				if "Position" == settingName then -- 972
					local _obj_0 = App.winPosition -- 972
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 972
				elseif "Size" == settingName then -- 973
					local _obj_0 = App.winSize -- 974
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 974
				end -- 971
			end -- 970
		end -- 959
	end) -- 959
	_with_0:onAppWS(function(event) -- 975
		if event.type == "Close" then -- 976
			if HttpServer.wsConnectionCount == 0 then -- 977
				updateEntries() -- 978
			end -- 977
			return -- 979
		end -- 976
		if not (event.type == "Receive") then -- 980
			return -- 980
		end -- 980
		local data = json.decode(event.msg) -- 981
		if not data then -- 982
			return -- 982
		end -- 982
		local _exp_0 = data.name -- 983
		if "SearchFiles" == _exp_0 then -- 984
			return handleSearchFiles(data) -- 985
		elseif "SearchFilesStop" == _exp_0 then -- 986
			if data.id == nil or data.id == activeSearchId then -- 987
				activeSearchId = 0 -- 988
			end -- 987
		end -- 983
	end) -- 975
	_with_0:slot("UpdateEntries", function() -- 989
		return updateEntries() -- 989
	end) -- 989
	_with_0:gslot("RepositoryImport", function(repository) -- 990
		return Director.systemScheduler:schedule(once(function() -- 991
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 992
				local importIDE = oldRequire("Dev.ImportIDE") -- 993
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 994
			end -- 992
			if mobileMode then -- 997
				clearMobileUI() -- 997
			end -- 997
			allClear() -- 998
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 1001
				emit("AppWebView", "/ide/hide", false) -- 1001
			end -- 1001
			return enterEntryAsync({ -- 1003
				entryName = "RepositoryImporter", -- 1003
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1004
				runKind = "tool", -- 1005
				argument = repository -- 1006
			}) -- 1002
		end)) -- 991
	end) -- 990
	_with_0:gslot("RepositoryImported", function() -- 1008
		return updateEntries() -- 1008
	end) -- 1008
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1009
		return Director.systemScheduler:schedule(once(function() -- 1010
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1011
				return -- 1011
			end -- 1011
			local project -- 1012
			if file then -- 1012
				project = Director:findProjectEntry(file, false, true) -- 1012
			end -- 1012
			if root then -- 1013
				project = project or Director:findProjectEntry(root, true, true) -- 1013
			end -- 1013
			if project and project.needsBuild then -- 1014
				project = Director:findProjectEntry(project.root, false) -- 1015
				if not (project and project.kind == "dora") then -- 1016
					project = nil -- 1016
				end -- 1016
			end -- 1014
			if not project then -- 1017
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1017
			end -- 1017
			allEntries.importRestoreIDE = false -- 1018
			allClear() -- 1019
			return thread(function() -- 1020
				return enterEntryAsync({ -- 1020
					entryName = Path:getName(project.root), -- 1020
					fileName = project.file, -- 1020
					workDir = project.root, -- 1020
					projectRoot = project.root, -- 1020
					projectKind = project.kind, -- 1020
					runKind = "project" -- 1020
				}) -- 1020
			end) -- 1020
		end)) -- 1010
	end) -- 1009
	_with_0:gslot("RepositoryImportDone", function() -- 1021
		return Director.systemScheduler:schedule(once(function() -- 1022
			stop() -- 1023
			if allEntries.importRestoreIDE then -- 1024
				allEntries.importRestoreIDE = false -- 1025
				return emit("AppWebView", "/ide/show", true) -- 1026
			end -- 1024
		end)) -- 1022
	end) -- 1021
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1027
		return Director.systemScheduler:schedule(once(function() -- 1028
			stop() -- 1029
			updateEntries() -- 1030
			local project = Director:findProjectEntry(root or file, true, true) -- 1031
			allEntries.importFocusedFile = project and project.file or file -- 1032
			allEntries.importReveal = true -- 1033
		end)) -- 1028
	end) -- 1027
	return _with_0 -- 940
end -- 939
setupEventHandlers() -- 1036
clearTempFiles() -- 1037
local downloadFile -- 1039
downloadFile = function(url, target) -- 1039
	return Director.systemScheduler:schedule(once(function() -- 1039
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1040
			if quit then -- 1041
				return true -- 1041
			end -- 1041
			emit("AppWS", "Send", json.encode({ -- 1043
				name = "Download", -- 1043
				url = url, -- 1043
				status = "downloading", -- 1043
				progress = current / total -- 1044
			})) -- 1042
			return false -- 1040
		end) -- 1040
		return emit("AppWS", "Send", json.encode(success and { -- 1047
			name = "Download", -- 1047
			url = url, -- 1047
			status = "completed", -- 1047
			progress = 1.0 -- 1048
		} or { -- 1050
			name = "Download", -- 1050
			url = url, -- 1050
			status = "failed", -- 1050
			progress = 0.0 -- 1051
		})) -- 1046
	end)) -- 1039
end -- 1039
_module_0["downloadFile"] = downloadFile -- 1039
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1120
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1120
	label.alignment = "Left" -- 1121
	label.textWidth = width - fontSize -- 1122
	label.text = err -- 1123
	return label -- 1120
end -- 1120
enterEntryAsync = function(entry) -- 1054
	allEntries.runId = allEntries.runId + 1 -- 1055
	local launchRunId = allEntries.runId -- 1056
	isInEntry, App.idled = false, false -- 1057
	emit(Profiler.EventName, "ClearLoader") -- 1058
	currentEntry = entry -- 1059
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1060
	local unloadError = oldRequire("Script.Dev.RunTransition").waitForUnloadAsync() -- 1061
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1062
		return false, "superseded" -- 1062
	end -- 1062
	local success, failure = xpcall(function() -- 1063
		if unloadError then -- 1064
			error(unloadError) -- 1064
		end -- 1064
		if workDir == nil then -- 1065
			workDir = entry.projectPath or Path:getPath(file) -- 1065
		end -- 1065
		if entry.needsBuild then -- 1066
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1067
			file, workDir, kind = project.file, project.root, project.kind -- 1068
		end -- 1066
		local _list_0 = GetProjectSearchPaths(workDir) -- 1069
		for _index_0 = 1, #_list_0 do -- 1069
			local directory = _list_0[_index_0] -- 1069
			Content:insertSearchPath(1, directory) -- 1070
		end -- 1069
		if entry.godotScene then -- 1071
			local game = assert(GodotNode(workDir, entry.godotScene, 1280, 720, 3), "Could not open Godot scene") -- 1072
			game:addTo(Director.ui) -- 1073
			game:schedule(function() -- 1074
				local scale = math.min(View.size.width / 1280, View.size.height / 720) -- 1075
				game.scaleX, game.scaleY = scale, scale -- 1076
				if game.lastError ~= "" then -- 1077
					error(game.lastError) -- 1077
				end -- 1077
				return false -- 1078
			end) -- 1074
		elseif kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1079
			local ok, message = Director:runProjectGame(file) -- 1080
			if not ok then -- 1081
				error(message or "Could not start the project.") -- 1081
			end -- 1081
		else -- 1083
			local result -- 1083
			if kind and Path:getExt(file) == "yue" then -- 1083
				result = dofile(file) -- 1084
			else -- 1086
				result = require(file) -- 1086
			end -- 1083
			if "function" == type(result) then -- 1087
				result(entry.argument) -- 1087
			end -- 1087
		end -- 1071
		return nil -- 1088
	end, function(msg) -- 1088
		return debug.traceback(msg) -- 1090
	end) -- 1063
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1091
		return false, "superseded" -- 1091
	end -- 1091
	if not success then -- 1092
		local err = failure -- 1093
		Log("Error", err) -- 1094
		allClear() -- 1095
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1096
		local viewWidth, viewHeight -- 1097
		do -- 1097
			local _obj_0 = View.size -- 1097
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1097
		end -- 1097
		local width, height = viewWidth - 20, viewHeight - 20 -- 1098
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1099
		Director.ui:addChild((function() -- 1100
			local root = AlignNode() -- 1100
			do -- 1101
				local _obj_0 = App.bufferSize -- 1101
				width, height = _obj_0.width, _obj_0.height -- 1101
			end -- 1101
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1102
			root:onAppChange(function(settingName) -- 1103
				if settingName == "Size" then -- 1103
					do -- 1104
						local _obj_0 = App.bufferSize -- 1104
						width, height = _obj_0.width, _obj_0.height -- 1104
					end -- 1104
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1105
				end -- 1103
			end) -- 1103
			root:addChild((function() -- 1106
				local _with_0 = ScrollArea({ -- 1107
					width = width, -- 1107
					height = height, -- 1108
					paddingX = 0, -- 1109
					paddingY = 50, -- 1110
					viewWidth = height, -- 1111
					viewHeight = height -- 1112
				}) -- 1106
				root:onAlignLayout(function(w, h) -- 1114
					_with_0.position = Vec2(w / 2, h / 2) -- 1115
					w = w - 20 -- 1116
					h = h - 20 -- 1117
					_with_0.view.children.first.textWidth = w - fontSize -- 1118
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1119
				end) -- 1114
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1120
				return _with_0 -- 1106
			end)()) -- 1106
			return root -- 1100
		end)()) -- 1100
	end -- 1092
	return success, failure -- 1124
end -- 1054
_module_0["enterEntryAsync"] = enterEntryAsync -- 1054
local enterDemoEntry -- 1126
enterDemoEntry = function(entry) -- 1126
	return thread(function() -- 1126
		return enterEntryAsync(entry) -- 1126
	end) -- 1126
end -- 1126
local reloadCurrentEntry -- 1128
reloadCurrentEntry = function() -- 1128
	if currentEntry then -- 1129
		allClear() -- 1130
		return enterDemoEntry(currentEntry) -- 1131
	end -- 1129
end -- 1128
Director.clearColor = Color(0xff1a1a1a) -- 1133
local descColor = Color(0xffa1a1a1) -- 1134
local extraOperations = (function() -- 1137
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1138
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1139
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1140
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1141
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1142
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1143
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1144
	local androidRenderer = App.platform == "Android" and package.loaded["dora.android_renderer"] -- 1145
	local androidValues = { -- 1146
		"auto", -- 1146
		"gles", -- 1146
		"vulkan" -- 1146
	} -- 1146
	local androidSaveFailed = false -- 1147
	local backendValues = { -- 1148
		"auto", -- 1148
		"d3d12", -- 1148
		"opengl" -- 1148
	} -- 1148
	local methodValues = { -- 1149
		"auto", -- 1149
		"forward_plus", -- 1149
		"mobile", -- 1149
		"gl_compatibility" -- 1149
	} -- 1149
	local choiceIndex -- 1150
	choiceIndex = function(values, value) -- 1150
		for i, item in ipairs(values) do -- 1151
			if item == value then -- 1152
				return i -- 1152
			end -- 1152
		end -- 1151
		return 1 -- 1153
	end -- 1150
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1154
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1155
	local ossLicenses = nil -- 1156
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1157
	local workspaceState = { -- 1158
		failedSetFolder = false, -- 1158
		copyPathFeedbackUntil = 0 -- 1158
	} -- 1158
	local statusFlags = { -- 1159
		"NoResize", -- 1159
		"NoMove", -- 1159
		"NoCollapse", -- 1159
		"AlwaysAutoResize", -- 1159
		"NoSavedSettings" -- 1159
	} -- 1159
	return function() -- 1166
		local zh = useChinese -- 1167
		if androidRenderer then -- 1168
			local preference, active, actual, vulkan = androidRenderer() -- 1169
			if preference then -- 1170
				local options = { -- 1171
					zh and "自动 (OpenGL ES)" or "Auto (OpenGL ES)", -- 1171
					"OpenGL ES" -- 1171
				} -- 1171
				if vulkan then -- 1172
					options[3] = "Vulkan" -- 1172
				end -- 1172
				do -- 1173
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(androidValues, preference), options) -- 1173
					if changed then -- 1173
						androidSaveFailed = not androidRenderer(androidValues[index]) -- 1174
						if not androidSaveFailed then -- 1175
							preference = androidValues[index] -- 1175
						end -- 1175
					end -- 1173
				end -- 1173
				local method = preference == "vulkan" and "Mobile" or "Compatibility" -- 1176
				Text(zh and "Godot 渲染模式  " .. tostring(method) or "Godot Rendering Method  " .. tostring(method)) -- 1177
				local running -- 1178
				if actual == "mobile" then -- 1178
					running = "Mobile" -- 1178
				elseif actual == "gl_compatibility" then -- 1178
					running = "Compatibility" -- 1178
				else -- 1178
					running = zh and "尚未初始化" or "Not initialized" -- 1178
				end -- 1178
				TextColored(descColor, zh and "当前运行 " .. tostring(active) .. " · " .. tostring(running) or "Currently running " .. tostring(active) .. " · " .. tostring(running)) -- 1179
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1180
				if androidSaveFailed then -- 1181
					TextWrapped(zh and "无法保存图形后端设置" or "Could not save the graphics backend.") -- 1182
				end -- 1181
			end -- 1170
		end -- 1168
		if isDesktop then -- 1183
			if windowsRenderer then -- 1184
				local _, active, actual = windowsRenderer() -- 1185
				local gl = active:match("^OpenGL") -- 1186
				local needs -- 1187
				needs = function(backend) -- 1187
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1187
				end -- 1187
				local rdSuffix = gl and needs("D3D12") or "" -- 1188
				local glSuffix = gl and "" or needs("OpenGL") -- 1189
				local labels = { -- 1190
					zh and "跟随工程" or "Project", -- 1190
					"Forward+", -- 1190
					"Mobile", -- 1190
					"Compatibility" -- 1190
				} -- 1190
				do -- 1191
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1191
						zh and "自动" or "Auto", -- 1191
						"D3D12", -- 1191
						"OpenGL" -- 1191
					}) -- 1191
					if changed then -- 1191
						config.windowsRenderer = backendValues[index] -- 1192
					end -- 1191
				end -- 1191
				do -- 1193
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1193
						labels[1], -- 1193
						labels[2] .. rdSuffix, -- 1193
						labels[3] .. rdSuffix, -- 1193
						labels[4] .. glSuffix -- 1193
					}) -- 1193
					if changed then -- 1193
						config.godotRenderingMethod = methodValues[index] -- 1194
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1195
					end -- 1193
				end -- 1193
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1196
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1197
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1198
			end -- 1184
			local alwaysOnTop = config.alwaysOnTop -- 1199
			do -- 1200
				local changed -- 1200
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1200
				if changed then -- 1200
					App.alwaysOnTop = alwaysOnTop -- 1201
					config.alwaysOnTop = alwaysOnTop -- 1202
				end -- 1200
			end -- 1200
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1203
			do -- 1204
				local changed -- 1204
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1204
				if changed then -- 1204
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1205
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1206
				end -- 1204
			end -- 1204
			SameLine() -- 1207
			TextColored(descColor, "(?)") -- 1208
			if IsItemHovered() then -- 1209
				BeginTooltip(function() -- 1210
					return PushTextWrapPos(360, function() -- 1211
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1212
					end) -- 1211
				end) -- 1210
			end -- 1209
		end -- 1183
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1227
		do -- 1231
			local changed -- 1231
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1231
			if changed then -- 1231
				config.showPreview = showPreview -- 1232
				updateEntries() -- 1233
				if not showPreview then -- 1234
					thread(function() -- 1235
						collectgarbage() -- 1236
						return Cache:removeUnused("Texture") -- 1237
					end) -- 1235
				end -- 1234
			end -- 1231
		end -- 1231
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1238
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1239
			if changed then -- 1239
				config.webIDEEnabled = webIDEEnabled -- 1240
				App.webIDEEnabled = webIDEEnabled -- 1241
			end -- 1239
		end -- 1238
		do -- 1242
			local themeColor = App.themeColor -- 1243
			local writablePath = config.writablePath -- 1244
			SeparatorText(zh and "工作目录" or "Workspace") -- 1245
			PushTextWrapPos(400, function() -- 1246
				return TextColored(themeColor, writablePath) -- 1247
			end) -- 1246
			if not isDesktop then -- 1248
				goto skipSetting -- 1248
			end -- 1248
			if Button(zh and "复制路径" or "Copy Path") then -- 1249
				App:setClipboardText(writablePath) -- 1250
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1251
			end -- 1249
			SameLine() -- 1252
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1253
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1254
					workspaceState.missingWorkspace = nil -- 1255
					if App.platform == "Windows" then -- 1256
						App:openURL(writablePath) -- 1257
					else -- 1259
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1259
							return string.format("%%%02X", char:byte()) -- 1259
						end) -- 1259
						App:openURL("file://" .. encodedPath) -- 1260
					end -- 1256
				else -- 1262
					workspaceState.missingWorkspace = writablePath -- 1262
				end -- 1254
			end -- 1253
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1263
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1264
			end -- 1263
			if workspaceState.missingWorkspace ~= writablePath then -- 1265
				workspaceState.missingWorkspace = nil -- 1265
			end -- 1265
			if workspaceState.missingWorkspace then -- 1266
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1267
			end -- 1266
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1268
			if Button(zh and "改变目录" or "Set Folder") then -- 1269
				chooseWorkspace(function(result) -- 1270
					if result.code == "INVALID_WORKSPACE" then -- 1271
						workspaceState.failedSetFolder = true -- 1271
					end -- 1271
				end) -- 1270
			end -- 1269
			if workspaceState.failedSetFolder then -- 1272
				workspaceState.failedSetFolder = false -- 1273
				OpenPopup(popupName) -- 1274
			end -- 1272
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1275
			BeginPopupModal(popupName, statusFlags, function() -- 1276
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1277
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1278
					return CloseCurrentPopup() -- 1279
				end -- 1278
			end) -- 1276
			SameLine() -- 1280
			if Button(zh and "使用默认" or "Use Default") then -- 1281
				setWorkspace(Content.appPath) -- 1282
			end -- 1281
			Separator() -- 1283
			::skipSetting:: -- 1284
		end -- 1242
		renderAgentStorage(zh) -- 1285
		if isOSSLicenseExist then -- 1286
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1287
				if not ossLicenses then -- 1288
					local licenseText = Content:load("LICENSES") -- 1289
					if licenseText then -- 1289
						local GSplit -- 1290
						do -- 1290
							local _obj_0 = require("Utils") -- 1290
							GSplit = _obj_0.GSplit -- 1290
						end -- 1290
						ossLicenses = { } -- 1291
						licenseText = licenseText:gsub("\r\n", "\n") -- 1292
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1293
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1294
							if name then -- 1294
								ossLicenses[#ossLicenses + 1] = { -- 1295
									name, -- 1295
									text -- 1295
								} -- 1295
							end -- 1294
						end -- 1293
					end -- 1289
				end -- 1288
				if ossLicenses then -- 1296
					OpenPopup(ossLicensePopup) -- 1296
				end -- 1296
			end -- 1287
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1297
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1298
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1299
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1300
				return BeginPopupModal(ossLicensePopup, true, { -- 1303
					"NoSavedSettings" -- 1303
				}, function() -- 1304
					for _index_0 = 1, #ossLicenses do -- 1305
						local _des_0 = ossLicenses[_index_0] -- 1305
						local firstLine, text = _des_0[1], _des_0[2] -- 1305
						local name, license = firstLine:match("(.+): (.+)") -- 1307
						if name then -- 1307
							TextColored(themeColor, name) -- 1308
							SameLine() -- 1309
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1310
								return TextWrapped(text) -- 1310
							end) -- 1310
						end -- 1307
					end -- 1305
				end) -- 1300
			end) -- 1300
		end -- 1286
		if not App.debugging then -- 1313
			return -- 1313
		end -- 1313
		return TreeNode(zh and "开发操作" or "Development", function() -- 1314
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1315
				OpenPopup("build") -- 1315
			end -- 1315
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1316
				return BeginPopup("build", function() -- 1316
					if Selectable(zh and "编译" or "Compile") then -- 1317
						doCompile(false) -- 1317
					end -- 1317
					Separator() -- 1318
					if Selectable(zh and "压缩" or "Minify") then -- 1319
						doCompile(true) -- 1319
					end -- 1319
					Separator() -- 1320
					if Selectable(zh and "清理" or "Clean") then -- 1321
						return doClean() -- 1321
					end -- 1321
				end) -- 1316
			end) -- 1316
			if isInEntry then -- 1322
				if waitForWebStart then -- 1323
					BeginDisabled(function() -- 1324
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1324
					end) -- 1324
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1325
					reloadDevEntry() -- 1326
				end -- 1323
			end -- 1322
			do -- 1327
				local changed -- 1327
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1327
				if changed then -- 1327
					View.scale = scaleContent and screenScale or 1 -- 1328
				end -- 1327
			end -- 1327
			do -- 1329
				local changed -- 1329
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1329
				if changed then -- 1329
					config.engineDev = engineDev -- 1330
				end -- 1329
			end -- 1329
			do -- 1331
				local changed -- 1331
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1331
				if changed then -- 1331
					config.webIDETourCompleted = webIDETourCompleted -- 1332
				end -- 1331
			end -- 1331
			if testingThread then -- 1333
				return BeginDisabled(function() -- 1334
					return Button(zh and "开始自动测试" or "Test automatically") -- 1334
				end) -- 1334
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1335
				testingThread = thread(function() -- 1336
					local _ <close> = setmetatable({ }, { -- 1337
						__close = function() -- 1337
							allClear() -- 1338
							testingThread = nil -- 1339
							isInEntry = true -- 1340
							currentEntry = nil -- 1341
							return print("Testing done!") -- 1342
						end -- 1337
					}) -- 1337
					for _, entry in ipairs(allEntries) do -- 1343
						allClear() -- 1344
						print("Start " .. tostring(entry.entryName)) -- 1345
						enterDemoEntry(entry) -- 1346
						sleep(2) -- 1347
						print("Stop " .. tostring(entry.entryName)) -- 1348
					end -- 1343
				end) -- 1336
			end -- 1333
		end) -- 1314
	end -- 1166
end)() -- 1137
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1351
local iconTex = nil -- 1352
Director.systemScheduler:schedule(once(function() -- 1353
	if Cache:loadAsync(icon) then -- 1353
		iconTex = Texture2D(icon) -- 1353
	end -- 1353
end)) -- 1353
local webStatus = nil -- 1355
local urlClicked = nil -- 1356
local authCode = string.format("%06d", math.random(0, 999999)) -- 1358
local authCodeExpiresAt = os.time() + 30.0 -- 1360
local invalidateAuthCode -- 1361
invalidateAuthCode = function() -- 1361
	authCode = string.format("%06d", math.random(0, 999999)) -- 1362
	authCodeExpiresAt = os.time() + 30.0 -- 1363
end -- 1361
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1361
local getAuthCode -- 1364
getAuthCode = function() -- 1364
	if os.time() >= authCodeExpiresAt then -- 1365
		invalidateAuthCode() -- 1365
	end -- 1365
	return authCode -- 1366
end -- 1364
_module_0["getAuthCode"] = getAuthCode -- 1364
local AuthSession -- 1368
do -- 1368
	local pending = nil -- 1369
	local session = nil -- 1370
	AuthSession = { -- 1372
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1372
			pending = { -- 1374
				sessionId = sessionId, -- 1374
				confirmCode = confirmCode, -- 1375
				expiresAt = expiresAt, -- 1376
				ttl = ttl, -- 1377
				approved = false -- 1378
			} -- 1373
		end, -- 1372
		getPending = function() -- 1380
			return pending -- 1380
		end, -- 1380
		approvePending = function(sessionId) -- 1382
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1383
				pending.approved = true -- 1384
				return true -- 1385
			end -- 1383
			return false -- 1386
		end, -- 1382
		clearPending = function() -- 1388
			pending = nil -- 1388
		end, -- 1388
		setSession = function(sessionId, sessionSecret) -- 1390
			session = { -- 1392
				sessionId = sessionId, -- 1392
				sessionSecret = sessionSecret -- 1393
			} -- 1391
		end, -- 1390
		getSession = function() -- 1395
			return session -- 1395
		end -- 1395
	} -- 1371
end -- 1368
_module_0["AuthSession"] = AuthSession -- 1368
local transparant = Color(0x0) -- 1398
local windowFlags = { -- 1399
	"NoTitleBar", -- 1399
	"NoResize", -- 1399
	"NoMove", -- 1399
	"NoCollapse", -- 1399
	"NoSavedSettings", -- 1399
	"NoFocusOnAppearing", -- 1399
	"NoBringToFrontOnFocus" -- 1399
} -- 1399
local statusFlags = { -- 1408
	"NoTitleBar", -- 1408
	"NoResize", -- 1408
	"NoMove", -- 1408
	"NoCollapse", -- 1408
	"AlwaysAutoResize", -- 1408
	"NoSavedSettings" -- 1408
} -- 1408
local displayWindowFlags = { -- 1416
	"NoDecoration", -- 1416
	"NoSavedSettings", -- 1416
	"NoMove", -- 1416
	"NoScrollWithMouse", -- 1416
	"AlwaysAutoResize", -- 1416
	"NoFocusOnAppearing" -- 1416
} -- 1416
local shutdownEngine -- 1424
shutdownEngine = function() -- 1424
	allClear() -- 1425
	App.devMode = false -- 1426
	return App:shutdown() -- 1427
end -- 1424
local _anon_func_3 = function(allEntries, currentIndex) -- 1488
	if currentIndex > 1 then -- 1488
		return allEntries[currentIndex - 1] -- 1489
	else -- 1491
		return allEntries[#allEntries] -- 1491
	end -- 1488
end -- 1488
local _anon_func_4 = function(allEntries, currentIndex) -- 1495
	if currentIndex < #allEntries then -- 1495
		return allEntries[currentIndex + 1] -- 1496
	else -- 1498
		return allEntries[1] -- 1498
	end -- 1495
end -- 1495
local _anon_func_5 = function(allEntries) -- 1538
	local _val_0 = allEntries.urlHandlerState -- 1538
	return "other" == _val_0 or "error" == _val_0 -- 1538
end -- 1538
do -- 1430
	local gamepadInputWindowFlags = { -- 1431
		"NoDecoration", -- 1431
		"NoSavedSettings", -- 1431
		"NoMove", -- 1431
		"NoScrollbar", -- 1431
		"NoScrollWithMouse", -- 1431
		"NoFocusOnAppearing", -- 1431
		"NoBringToFrontOnFocus" -- 1431
	} -- 1431
	local initFooter = true -- 1440
	local gamepadInputFocused = false -- 1441
	footerWindow = threadLoop(function() -- 1442
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1443
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1444
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1445
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1446
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1447
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1448
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1449
		if mobileMode then -- 1450
			return -- 1450
		end -- 1450
		local zh = useChinese -- 1451
		if HttpServer.wsConnectionCount > 0 then -- 1452
			return -- 1453
		end -- 1452
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1454
			if App.platform == "Emscripten" then -- 1455
				stop() -- 1457
			else -- 1459
				shutdownEngine() -- 1459
			end -- 1455
		end -- 1454
		do -- 1460
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1461
			if ctrl and Keyboard:isKeyDown("Q") then -- 1462
				stop() -- 1463
			end -- 1462
			if ctrl and Keyboard:isKeyDown("Z") then -- 1464
				reloadCurrentEntry() -- 1465
			end -- 1464
			if ctrl and Keyboard:isKeyDown(",") then -- 1466
				if showFooter then -- 1467
					showStats = not showStats -- 1467
				else -- 1467
					showStats = true -- 1467
				end -- 1467
				showFooter = true -- 1468
				config.showFooter = showFooter -- 1469
				config.showStats = showStats -- 1470
			end -- 1466
			if ctrl and Keyboard:isKeyDown(".") then -- 1471
				if showFooter then -- 1472
					showConsole = not showConsole -- 1472
				else -- 1472
					showConsole = true -- 1472
				end -- 1472
				showFooter = true -- 1473
				config.showFooter = showFooter -- 1474
				config.showConsole = showConsole -- 1475
			end -- 1471
			if ctrl and Keyboard:isKeyDown("/") then -- 1476
				showFooter = not showFooter -- 1477
				config.showFooter = showFooter -- 1478
			end -- 1476
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1479
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1480
			local currentIndex = nil -- 1481
			for i, entry in ipairs(allEntries) do -- 1482
				if currentEntry == entry then -- 1483
					currentIndex = i -- 1484
				end -- 1483
			end -- 1482
			if left then -- 1485
				allClear() -- 1486
				if currentIndex == nil then -- 1487
					currentIndex = #allEntries + 1 -- 1487
				end -- 1487
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1488
			end -- 1485
			if right then -- 1492
				allClear() -- 1493
				if currentIndex == nil then -- 1494
					currentIndex = 0 -- 1494
				end -- 1494
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1495
			end -- 1492
		end -- 1460
		if not showEntry then -- 1499
			return -- 1499
		end -- 1499
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1501
			reloadDevEntry() -- 1505
		end -- 1501
		if initFooter then -- 1506
			initFooter = false -- 1507
		end -- 1506
		local width, height -- 1509
		do -- 1509
			local _obj_0 = App.visualSize -- 1509
			width, height = _obj_0.width, _obj_0.height -- 1509
		end -- 1509
		if isInEntry then -- 1510
			gamepadInputFocused = false -- 1511
		else -- 1513
			SetNextWindowBgAlpha(0.0) -- 1513
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1514
			SetNextWindowPos(Vec2.zero, "Always") -- 1515
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1516
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1517
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1518
						if not gamepadInputFocused then -- 1519
							SetWindowFocus("DoraGamepadInput") -- 1520
							gamepadInputFocused = true -- 1521
						end -- 1519
					end) -- 1518
				end) -- 1517
			end) -- 1516
		end -- 1510
		if isInEntry or showFooter then -- 1523
			SetNextWindowSize(Vec2(width, 50)) -- 1524
			SetNextWindowPos(Vec2(0, height - 50)) -- 1525
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1526
				return PushStyleVar("WindowRounding", 0, function() -- 1527
					return Begin("Footer", windowFlags, function() -- 1528
						Separator() -- 1529
						if iconTex then -- 1530
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1531
								showStats = not showStats -- 1532
								config.showStats = showStats -- 1533
							end -- 1531
							SameLine() -- 1534
						end -- 1530
						if Button(">_", Vec2(30, 30)) then -- 1535
							showConsole = not showConsole -- 1536
							config.showConsole = showConsole -- 1537
						end -- 1535
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1538
							SameLine() -- 1539
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1540
								emit("AppURLHandler", "register") -- 1541
							end -- 1540
						end -- 1538
						if isInEntry and updateState.available then -- 1542
							SameLine() -- 1543
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1544
								allClear() -- 1545
								enterDemoEntry({ -- 1547
									entryName = "SelfUpdater", -- 1547
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1548
								}) -- 1546
							end -- 1544
						end -- 1542
						if not isInEntry then -- 1549
							SameLine() -- 1550
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1551
							local currentIndex = nil -- 1552
							for i, entry in ipairs(allEntries) do -- 1553
								if currentEntry == entry then -- 1554
									currentIndex = i -- 1555
								end -- 1554
							end -- 1553
							if currentIndex then -- 1556
								if currentIndex > 1 then -- 1557
									SameLine() -- 1558
									if Button("<<", Vec2(30, 30)) then -- 1559
										allClear() -- 1560
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1561
									end -- 1559
								end -- 1557
								if currentIndex < #allEntries then -- 1562
									SameLine() -- 1563
									if Button(">>", Vec2(30, 30)) then -- 1564
										allClear() -- 1565
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1566
									end -- 1564
								end -- 1562
							end -- 1556
							SameLine() -- 1567
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1568
								reloadCurrentEntry() -- 1569
							end -- 1568
							if back then -- 1570
								allClear() -- 1571
								isInEntry = true -- 1572
								currentEntry = nil -- 1573
							end -- 1570
						end -- 1549
					end) -- 1528
				end) -- 1527
			end) -- 1526
		end -- 1523
		if isInEntry then -- 1575
			local showURL = true -- 1576
			local webIDEWidth -- 1577
			do -- 1577
				local base -- 1578
				if updateState.available then -- 1578
					base = 460 -- 1578
				else -- 1578
					base = 360 -- 1578
				end -- 1578
				local extra = 35 -- 1579
				webIDEWidth = base + extra -- 1580
			end -- 1577
			if width < webIDEWidth then -- 1581
				showURL = false -- 1581
			end -- 1581
			SetNextWindowBgAlpha(0.0) -- 1582
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1583
			Begin("Web IDE", displayWindowFlags, function() -- 1584
				local pending = AuthSession.getPending() -- 1585
				if pending and os.time() >= pending.expiresAt then -- 1586
					pending = nil -- 1586
				end -- 1586
				local hovered = false -- 1587
				if not pending and showURL then -- 1588
					do -- 1589
						local url -- 1589
						if webStatus ~= nil then -- 1589
							url = webStatus.url -- 1589
						end -- 1589
						if url then -- 1589
							if isDesktop and not config.fullScreen then -- 1590
								if urlClicked then -- 1591
									BeginDisabled(function() -- 1592
										return Button(url) -- 1592
									end) -- 1592
								elseif Button(url) then -- 1593
									urlClicked = once(function() -- 1594
										return sleep(5) -- 1594
									end) -- 1594
									App:openURL("http://localhost:8866") -- 1595
								end -- 1591
							else -- 1597
								TextColored(descColor, url) -- 1597
							end -- 1590
						else -- 1599
							TextColored(descColor, zh and '不可用' or 'not available') -- 1599
						end -- 1589
					end -- 1589
					hovered = IsItemHovered() -- 1600
				else -- 1602
					TextColored(descColor, "(?)") -- 1602
					hovered = IsItemHovered() -- 1603
				end -- 1588
				SameLine() -- 1604
				local themeColor = App.themeColor -- 1605
				if pending then -- 1606
					if not pending.approved then -- 1607
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1608
						local ttl = pending.ttl or 1 -- 1609
						PushStyleColor("Text", themeColor, function() -- 1610
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1611
							hovered = hovered or IsItemHovered() -- 1612
						end) -- 1610
						SameLine() -- 1613
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1614
							AuthSession.approvePending(pending.sessionId) -- 1615
						end -- 1614
						if hovered then -- 1616
							return BeginTooltip(function() -- 1617
								return PushTextWrapPos(280, function() -- 1618
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1619
								end) -- 1618
							end) -- 1617
						end -- 1616
					end -- 1607
				else -- 1621
					PushStyleColor("Text", themeColor, function() -- 1621
						local code = getAuthCode() -- 1622
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1623
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1624
						hovered = hovered or IsItemHovered() -- 1625
					end) -- 1621
					if hovered then -- 1626
						return BeginTooltip(function() -- 1627
							return PushTextWrapPos(280, function() -- 1628
								local url -- 1629
								if webStatus ~= nil then -- 1629
									url = webStatus.url -- 1629
								end -- 1629
								if url then -- 1629
									local address -- 1630
									if showURL then -- 1630
										address = "Web IDE" -- 1630
									else -- 1630
										address = url -- 1630
									end -- 1630
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1631
								else -- 1633
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1633
								end -- 1629
							end) -- 1628
						end) -- 1627
					end -- 1626
				end -- 1606
			end) -- 1584
		end -- 1575
		if not isInEntry then -- 1634
			SetNextWindowSize(Vec2(50, 50)) -- 1635
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1636
			PushStyleColor("WindowBg", transparant, function() -- 1637
				return Begin("Show", displayWindowFlags, function() -- 1637
					if width >= 370 then -- 1638
						local changed -- 1639
						changed, showFooter = Checkbox("##dev", showFooter) -- 1639
						if changed then -- 1639
							config.showFooter = showFooter -- 1640
						end -- 1639
					end -- 1638
				end) -- 1637
			end) -- 1637
		end -- 1634
		if isInEntry or showFooter then -- 1642
			if showStats then -- 1643
				PushStyleVar("WindowRounding", 0, function() -- 1644
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1645
					SetNextWindowSize(Vec2(0, height - 50)) -- 1646
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1647
					config.showStats = showStats -- 1648
				end) -- 1644
			end -- 1643
			if showConsole then -- 1649
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1650
				return PushStyleVar("WindowRounding", 6, function() -- 1651
					return ShowConsole() -- 1652
				end) -- 1651
			end -- 1649
		end -- 1642
	end) -- 1442
end -- 1430
do -- 1655
	local MaxWidth <const> = 960 -- 1656
	local checkIdle -- 1661
	if (function() -- 1661
		local _val_0 = App.platform -- 1661
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1661
	end)() then -- 1661
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1662
		checkIdle = function() -- 1663
			local now = App.runningTime -- 1664
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1665
			local pending = AuthSession.getPending() -- 1666
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1667
				lastInput = now -- 1671
			end -- 1667
			lastPos, lastScroll = pos, scroll -- 1672
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1673
				return emit("AppWebIDEIdle") -- 1674
			end -- 1673
		end -- 1663
	end -- 1661
	local toolOpen = false -- 1676
	local filterText = nil -- 1677
	allEntries.anyEntryMatched = false -- 1678
	allEntries.match = function(name) -- 1679
		local res = not filterText or name:lower():match(filterText) -- 1680
		if res then -- 1681
			allEntries.anyEntryMatched = true -- 1681
		end -- 1681
		return res -- 1682
	end -- 1679
	allEntries.thinSep = function() -- 1684
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1684
			return ImGui.SeparatorText("") -- 1684
		end) -- 1684
	end -- 1684
	entryWindow = threadLoop(function() -- 1686
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1687
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1688
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1689
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1690
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1691
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1692
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1693
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1694
		local connected = syncWebIDEControl() -- 1695
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1697
			if not allEntries.pendingPackagePath then -- 1698
				local path = App:takeReceivedFile() -- 1699
				if path ~= "" then -- 1700
					allEntries.pendingPackagePath = path -- 1700
				end -- 1700
			end -- 1698
			if allEntries.pendingPackagePath then -- 1701
				allEntries.mobileControl.pendingUIMode = true -- 1701
			end -- 1701
		end -- 1697
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1703
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1704
			allEntries.mobileControl.pendingUIMode = nil -- 1705
			applyUIMode(nextMode) -- 1706
		end -- 1703
		if mobileMode and not connected then -- 1707
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1708
				local _list_0 = getMobileFeedEntries() -- 1709
				for _index_0 = 1, #_list_0 do -- 1709
					local entry = _list_0[_index_0] -- 1709
					if entry.fileName == allEntries.importFocusedFile then -- 1710
						feedHost:emit("RestoreFeedEntry", entry) -- 1711
						allEntries.importReveal = false -- 1712
						break -- 1713
					end -- 1710
				end -- 1709
			end -- 1708
			if isInEntry and not feedHost then -- 1714
				applyUIMode(true) -- 1714
			end -- 1714
			return -- 1715
		end -- 1707
		if App.fpsLimited ~= config.fpsLimited then -- 1716
			config.fpsLimited = App.fpsLimited -- 1717
		end -- 1716
		if App.targetFPS ~= config.targetFPS then -- 1718
			config.targetFPS = App.targetFPS -- 1719
		end -- 1718
		if View.vsync ~= config.vsync then -- 1720
			config.vsync = View.vsync -- 1721
		end -- 1720
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1722
			config.fixedFPS = Director.scheduler.fixedFPS -- 1723
		end -- 1722
		if Director.profilerSending ~= config.webProfiler then -- 1724
			config.webProfiler = Director.profilerSending -- 1725
		end -- 1724
		if urlClicked then -- 1726
			local _, result = coroutine.resume(urlClicked) -- 1727
			if result then -- 1728
				coroutine.close(urlClicked) -- 1729
				urlClicked = nil -- 1730
			end -- 1728
		end -- 1726
		if not isInEntry then -- 1731
			return -- 1731
		end -- 1731
		local zh = useChinese -- 1732
		local themeColor = App.themeColor -- 1733
		if connected then -- 1734
			if checkIdle then -- 1735
				emit("AppWebIDEIdle") -- 1735
			end -- 1735
			local width, height -- 1736
			do -- 1736
				local _obj_0 = App.visualSize -- 1736
				width, height = _obj_0.width, _obj_0.height -- 1736
			end -- 1736
			SetNextWindowBgAlpha(0.5) -- 1737
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1738
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1739
				Separator() -- 1740
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1741
				if iconTex then -- 1742
					Image(icon, Vec2(24, 24)) -- 1743
					SameLine() -- 1744
				end -- 1742
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1745
				TextColored(descColor, slogon) -- 1746
				return Separator() -- 1747
			end) -- 1739
			return -- 1748
		end -- 1734
		if not showEntry then -- 1749
			return -- 1749
		end -- 1749
		local fullWidth, height -- 1750
		do -- 1750
			local _obj_0 = App.visualSize -- 1750
			fullWidth, height = _obj_0.width, _obj_0.height -- 1750
		end -- 1750
		local width = math.min(MaxWidth, fullWidth) -- 1751
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1752
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1753
		SetNextWindowPos(Vec2.zero) -- 1754
		SetNextWindowBgAlpha(0) -- 1755
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1756
		do -- 1757
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1758
				return Begin("Dora Dev", windowFlags, function() -- 1759
					Dummy(Vec2(fullWidth - 20, 0)) -- 1760
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1761
					SameLine() -- 1762
					if Button(zh and "Go 模式" or "Go Mode") then -- 1763
						setUIMode("mobile") -- 1764
					end -- 1763
					if fullWidth >= 540 then -- 1765
						SameLine() -- 1766
						Dummy(Vec2(fullWidth - 540, 0)) -- 1767
						SameLine() -- 1768
						SetNextItemWidth(zh and -95 or -140) -- 1769
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1770
							"AutoSelectAll" -- 1770
						}) then -- 1770
							config.filter = filterBuf.text -- 1771
							allEntries.importFocusedFile = nil -- 1772
							allEntries.importReveal = false -- 1773
						end -- 1770
						SameLine() -- 1774
						if Button(zh and '下载' or 'Download') then -- 1775
							ImGui.OpenPopup("project-download") -- 1775
						end -- 1775
						ImGui.BeginPopup("project-download", function() -- 1776
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1777
								emit("RepositoryImport", nil) -- 1778
							end -- 1777
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1779
								allClear() -- 1780
								return enterDemoEntry({ -- 1782
									entryName = "ResourceDownloader", -- 1782
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1783
								}) -- 1781
							end -- 1779
						end) -- 1776
					end -- 1765
					return Separator() -- 1784
				end) -- 1759
			end) -- 1758
		end -- 1757
		allEntries.anyEntryMatched = false -- 1786
		SetNextWindowPos(Vec2(0, 50)) -- 1787
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1788
		local scrollbarSize <const> = 25 -- 1790
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1791
		do -- 1792
			return PushStyleColor("WindowBg", transparant, function() -- 1793
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1794
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1795
						return PushStyleVar("Alpha", 1, function() -- 1796
							return Begin("Content", windowFlags, function() -- 1797
								local DemoViewWidth <const> = 220 -- 1798
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1799
								if filterText then -- 1800
									filterText = filterText:lower() -- 1800
								end -- 1800
								if App.platform == "Emscripten" then -- 1801
									Dora.globals.webProjects.draw(zh, themeColor) -- 1802
									allEntries.anyEntryMatched = true -- 1803
								end -- 1801
								if #gamesInDev > 0 then -- 1804
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1805
									Columns(columns, false) -- 1806
									local realViewWidth = GetColumnWidth() - 50 -- 1807
									for _index_0 = 1, #gamesInDev do -- 1808
										local game = gamesInDev[_index_0] -- 1808
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1809
										local displayName = getEntryTitle(game) -- 1817
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1818
											allEntries.anyEntryMatched = true -- 1819
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1820
											SameLine() -- 1821
											if allEntries.importFocusedFile == fileName then -- 1822
												PushStyleColor("Text", themeColor, function() -- 1823
													return TextWrapped(displayName) -- 1823
												end) -- 1823
											else -- 1825
												TextWrapped(displayName) -- 1825
											end -- 1822
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1826
												ImGui.SetScrollHereY(0.5) -- 1827
												allEntries.importReveal = false -- 1828
											end -- 1826
											if columns > 1 then -- 1829
												if bannerFile and bannerTex then -- 1830
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1831
													local displayWidth <const> = realViewWidth -- 1832
													texHeight = displayWidth * texHeight / texWidth -- 1833
													texWidth = displayWidth -- 1834
													Dummy(Vec2.zero) -- 1835
													SameLine() -- 1836
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1837
												end -- 1830
											else -- 1839
												if bannerFile and bannerTex then -- 1839
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1840
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1841
													local sizing = 0.8 -- 1842
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1843
													texWidth = displayWidth * sizing -- 1844
													if texWidth > 500 then -- 1845
														sizing = 0.6 -- 1846
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1847
														texWidth = displayWidth * sizing -- 1848
													end -- 1845
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1849
													Dummy(Vec2(padding, 0)) -- 1850
													SameLine() -- 1851
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1852
												end -- 1839
											end -- 1829
											if game.needsBuild then -- 1853
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1854
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1855
												enterDemoEntry(game) -- 1856
											end -- 1853
											if #tests == 0 and #examples == 0 then -- 1857
												allEntries.thinSep() -- 1858
											end -- 1857
											NextColumn() -- 1859
										end -- 1818
										local showSep = false -- 1860
										if #examples > 0 then -- 1861
											local showExample = false -- 1862
											for _index_1 = 1, #examples do -- 1863
												local _des_0 = examples[_index_1] -- 1863
												local entryName = _des_0.entryName -- 1863
												if allEntries.match(entryName) then -- 1864
													showExample = true -- 1864
													break -- 1864
												end -- 1864
											end -- 1863
											if showExample then -- 1865
												showSep = true -- 1866
												Columns(1, false) -- 1867
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1868
												SameLine() -- 1869
												local opened -- 1870
												if (filterText ~= nil) then -- 1870
													opened = showExample -- 1870
												else -- 1870
													opened = false -- 1870
												end -- 1870
												if game.exampleOpen == nil then -- 1871
													game.exampleOpen = opened -- 1871
												end -- 1871
												SetNextItemOpen(game.exampleOpen) -- 1872
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1873
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1874
														Columns(maxColumns, false) -- 1875
														for _index_1 = 1, #examples do -- 1876
															local example = examples[_index_1] -- 1876
															local entryName = example.entryName -- 1877
															if not allEntries.match(entryName) then -- 1878
																goto _continue_0 -- 1878
															end -- 1878
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1879
																if Button(entryName, Vec2(-1, 40)) then -- 1880
																	enterDemoEntry(example) -- 1881
																end -- 1880
																return NextColumn() -- 1882
															end) -- 1879
															opened = true -- 1883
															::_continue_0:: -- 1877
														end -- 1876
													end) -- 1874
												end) -- 1873
												game.exampleOpen = opened -- 1884
											end -- 1865
										end -- 1861
										if #tests > 0 then -- 1885
											local showTest = false -- 1886
											for _index_1 = 1, #tests do -- 1887
												local _des_0 = tests[_index_1] -- 1887
												local entryName = _des_0.entryName -- 1887
												if allEntries.match(entryName) then -- 1888
													showTest = true -- 1888
													break -- 1888
												end -- 1888
											end -- 1887
											if showTest then -- 1889
												showSep = true -- 1890
												Columns(1, false) -- 1891
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1892
												SameLine() -- 1893
												local opened -- 1894
												if (filterText ~= nil) then -- 1894
													opened = showTest -- 1894
												else -- 1894
													opened = false -- 1894
												end -- 1894
												if game.testOpen == nil then -- 1895
													game.testOpen = opened -- 1895
												end -- 1895
												SetNextItemOpen(game.testOpen) -- 1896
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1897
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1898
														Columns(maxColumns, false) -- 1899
														for _index_1 = 1, #tests do -- 1900
															local test = tests[_index_1] -- 1900
															local entryName = test.entryName -- 1901
															if not allEntries.match(entryName) then -- 1902
																goto _continue_0 -- 1902
															end -- 1902
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1903
																if Button(entryName, Vec2(-1, 40)) then -- 1904
																	enterDemoEntry(test) -- 1905
																end -- 1904
																return NextColumn() -- 1906
															end) -- 1903
															opened = true -- 1907
															::_continue_0:: -- 1901
														end -- 1900
													end) -- 1898
												end) -- 1897
												game.testOpen = opened -- 1908
											end -- 1889
										end -- 1885
										if showSep then -- 1909
											Columns(1, false) -- 1910
											allEntries.thinSep() -- 1911
											Columns(columns, false) -- 1912
										end -- 1909
									end -- 1808
								end -- 1804
								if #doraTools > 0 then -- 1913
									local showTool = false -- 1914
									for _index_0 = 1, #doraTools do -- 1915
										local tool = doraTools[_index_0] -- 1915
										local displayName = getEntryTitle(tool) -- 1916
										if allEntries.match(displayName) then -- 1917
											showTool = true -- 1917
											break -- 1917
										end -- 1917
									end -- 1915
									if not showTool then -- 1918
										goto endEntry -- 1918
									end -- 1918
									Columns(1, false) -- 1919
									TextColored(themeColor, "Dora SSR:") -- 1920
									SameLine() -- 1921
									Text(zh and "开发支持" or "Development Support") -- 1922
									Separator() -- 1923
									if #doraTools > 0 then -- 1924
										local opened -- 1925
										if (filterText ~= nil) then -- 1925
											opened = showTool -- 1925
										else -- 1925
											opened = false -- 1925
										end -- 1925
										SetNextItemOpen(toolOpen) -- 1926
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1927
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1928
												Columns(maxColumns, false) -- 1929
												for _index_0 = 1, #doraTools do -- 1930
													local tool = doraTools[_index_0] -- 1930
													local displayName = getEntryTitle(tool) -- 1931
													if not allEntries.match(displayName) then -- 1932
														goto _continue_0 -- 1932
													end -- 1932
													if Button(displayName, Vec2(-1, 40)) then -- 1933
														enterDemoEntry(tool) -- 1934
													end -- 1933
													NextColumn() -- 1935
													::_continue_0:: -- 1931
												end -- 1930
												Columns(1, false) -- 1936
												opened = true -- 1937
											end) -- 1928
										end) -- 1927
										toolOpen = opened -- 1938
									end -- 1924
								end -- 1913
								::endEntry:: -- 1939
								if not allEntries.anyEntryMatched then -- 1940
									SetNextWindowBgAlpha(0) -- 1941
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1942
									Begin("Entries Not Found", displayWindowFlags, function() -- 1943
										Separator() -- 1944
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1945
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1946
										return Separator() -- 1947
									end) -- 1943
								end -- 1940
								Columns(1, false) -- 1948
								Dummy(Vec2(100, 80)) -- 1949
								ScrollWhenDraggingOnVoid() -- 1950
								if checkIdle then -- 1951
									return checkIdle() -- 1951
								end -- 1951
							end) -- 1797
						end) -- 1796
					end) -- 1795
				end) -- 1794
			end) -- 1793
		end -- 1792
	end) -- 1686
end -- 1655
if not (App.platform == "Emscripten") then -- 1956
	local sceneModuleCache = moduleCache -- 1957
	moduleCache = { } -- 1958
	webStatus = oldRequire("Script.Dev.WebServer") -- 1959
	moduleCache = sceneModuleCache -- 1960
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1961
		thread(function() -- 1962
			wait(function() -- 1963
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1963
			end) -- 1963
			if App.webIDEEnabled then -- 1964
				return emit("AppWebView", "/ide/show", true) -- 1964
			end -- 1964
		end) -- 1962
	end -- 1961
end -- 1956
local _anon_func_6 = function(saved) -- 1987
	local _val_0 = saved.kind -- 1987
	return "local" == _val_0 or "discover" == _val_0 -- 1987
end -- 1987
local _anon_func_7 = function(saved) -- 1991
	local _val_0 = saved.activeTab -- 1991
	return "local" == _val_0 or "discover" == _val_0 -- 1991
end -- 1991
local _anon_func_8 = function(webStatus) -- 2204
	if webStatus ~= nil then -- 2204
		return webStatus.url -- 2204
	end -- 2204
	return nil -- 2204
end -- 2204
startMobileUI = function() -- 1966
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1967
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1968
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1969
	local getMobileFeedResources -- 1970
	do -- 1970
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1970
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1970
	end -- 1970
	local loadCachedCatalog -- 1971
	do -- 1971
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1971
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1971
	end -- 1971
	local getResourceInstallPath, getInstalledCatalogResource -- 1972
	do -- 1972
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1972
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1972
	end -- 1972
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1973
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1974
	local feedOptions = nil -- 1975
	local mobileLaunchErrors = { } -- 1976
	local withMobileLaunchErrors -- 1977
	withMobileLaunchErrors = function(items) -- 1977
		for _index_0 = 1, #items do -- 1978
			local item = items[_index_0] -- 1978
			item.launchError = mobileLaunchErrors[item.id] -- 1979
		end -- 1978
		return items -- 1980
	end -- 1977
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1981
	local loadRememberedMobileFeedState -- 1982
	loadRememberedMobileFeedState = function() -- 1982
		local raw = rememberedMobileFeedData -- 1983
		if not (type(raw) == "string" and raw ~= "") then -- 1984
			return -- 1984
		end -- 1984
		local ok, saved = pcall(json.decode, raw) -- 1985
		if not (ok and type(saved) == "table") then -- 1986
			return -- 1986
		end -- 1986
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1987
			local state = { -- 1988
				activeTab = saved.kind -- 1988
			} -- 1988
			state[saved.kind] = saved -- 1989
			return state -- 1990
		end -- 1987
		local state = { -- 1991
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1991
		} -- 1991
		local _list_0 = { -- 1992
			"local", -- 1992
			"discover" -- 1992
		} -- 1992
		for _index_0 = 1, #_list_0 do -- 1992
			local kind = _list_0[_index_0] -- 1992
			local entry = saved[kind] -- 1993
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1994
				state[kind] = entry -- 1994
			end -- 1994
		end -- 1992
		return state -- 1995
	end -- 1982
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1996
		activeTab = "local" -- 1996
	} -- 1996
	local rememberMobileFeedEntry -- 1997
	rememberMobileFeedEntry = function(entry) -- 1997
		rememberedMobileFeedState.activeTab = entry.kind -- 1998
		rememberedMobileFeedState[entry.kind] = { -- 2000
			id = entry.id, -- 2000
			kind = entry.kind, -- 2001
			workDir = entry.workDir, -- 2002
			fileName = entry.fileName, -- 2003
			filterTags = entry.filterTags -- 2004
		} -- 1999
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2006
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2007
		local data = rememberedMobileFeedData -- 2008
		return thread(function() -- 2009
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2009
				{ -- 2009
					data -- 2009
				} -- 2009
			}) -- 2009
		end) -- 2009
	end -- 1997
	local restartMobileFeed -- 2010
	restartMobileFeed = function(entry) -- 2010
		if feedHost then -- 2011
			feedHost:removeFromParent(true) -- 2011
		end -- 2011
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2012
		local initialEntries = { } -- 2013
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2014
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2015
		feedOptions.initialEntries = initialEntries -- 2016
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2017
	end -- 2010
	local startMobilePlay -- 2018
	startMobilePlay = function(entry, resumeRemix) -- 2018
		if resumeRemix == nil then -- 2018
			resumeRemix = false -- 2018
		end -- 2018
		if HttpServer.wsConnectionCount > 0 then -- 2019
			return -- 2019
		end -- 2019
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2020
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2021
			if resumeRemix and remixHost and remixHost.parent then -- 2022
				remixHost.visible = true -- 2023
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2024
			else -- 2026
				restartMobileFeed(entry) -- 2026
			end -- 2022
			return -- 2027
		end -- 2020
		local originFeed = feedHost -- 2028
		local originRemix = resumeRemix and remixHost or nil -- 2029
		if originRemix then -- 2030
			originRemix.visible = false -- 2031
		else -- 2033
			if remixHost then -- 2033
				remixHost:removeFromParent(true) -- 2033
			end -- 2033
			remixHost = nil -- 2034
		end -- 2030
		mobileLaunchErrors[entry.id] = nil -- 2035
		entry.launchError = nil -- 2036
		local playActive = true -- 2037
		local playHost = nil -- 2038
		local restoreMobileFeed -- 2039
		restoreMobileFeed = function() -- 2039
			if not playActive then -- 2040
				return -- 2040
			end -- 2040
			playActive = false -- 2041
			if playHost and playHost.parent then -- 2043
				playHost:removeFromParent(true) -- 2043
			end -- 2043
			playHost = nil -- 2044
			if not isInEntry then -- 2045
				allClear() -- 2045
			end -- 2045
			isInEntry = true -- 2046
			currentEntry = nil -- 2047
			if originRemix and originRemix.parent and mobileMode then -- 2048
				originRemix.visible = true -- 2049
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2050
			else -- 2052
				return restartMobileFeed(entry) -- 2052
			end -- 2048
		end -- 2039
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2054
			onExit = function() -- 2054
				return restoreMobileFeed() -- 2054
			end, -- 2054
			onRuntimeError = function() -- 2055
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2056
				return restoreMobileFeed() -- 2057
			end -- 2055
		})) -- 2053
		return thread(function() -- 2059
			local launchEntry -- 2063
			if entry.projectKind then -- 2063
				launchEntry = { -- 2064
					fileName = entry.fileName, -- 2064
					workDir = entry.launchDir, -- 2064
					projectKind = entry.projectKind, -- 2064
					needsBuild = entry.needsBuild -- 2064
				} -- 2064
			else -- 2066
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2066
			end -- 2063
			local runId = allEntries.runId + 1 -- 2067
			local success, err = enterEntryAsync(launchEntry) -- 2068
			if not playActive then -- 2069
				return -- 2069
			end -- 2069
			if success and not err then -- 2070
				local transition = oldRequire("Script.Dev.RunTransition") -- 2071
				success, err = transition.waitForFrameAsync({ -- 2072
					getCurrentEntryStatus = getCurrentEntryStatus -- 2072
				}, runId) -- 2072
			end -- 2070
			if not playActive then -- 2073
				return -- 2073
			end -- 2073
			if success and not err then -- 2074
				if originFeed and originFeed.parent then -- 2075
					originFeed.visible = false -- 2075
				end -- 2075
				return -- 2076
			end -- 2074
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2077
			return restoreMobileFeed() -- 2078
		end) -- 2059
	end -- 2018
	feedOptions = { -- 2080
		initialHandheld = config.goHandheld == true, -- 2080
		onHandheldChanged = function(enabled) -- 2081
			feedOptions.initialHandheld = enabled -- 2082
			config.goHandheld = enabled -- 2083
		end, -- 2081
		takeReceivedFile = function() -- 2084
			if allEntries.pendingPackagePath then -- 2085
				local path = allEntries.pendingPackagePath -- 2086
				allEntries.pendingPackagePath = nil -- 2087
				return path -- 2088
			end -- 2085
			return App:takeReceivedFile() -- 2089
		end, -- 2084
		onSwitchMode = function() -- 2090
			if HttpServer.wsConnectionCount == 0 then -- 2090
				allEntries.mobileControl.pendingUIMode = false -- 2090
			end -- 2090
		end, -- 2090
		onShutdown = shutdownEngine, -- 2091
		deleteProject = function(entry) -- 2092
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2093
				return false -- 2093
			end -- 2093
			for _index_0 = 1, #gamesInDev do -- 2095
				local game = gamesInDev[_index_0] -- 2095
				local path = game.projectPath -- 2096
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2097
					goto _continue_0 -- 2097
				end -- 2097
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2098
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2099
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2100
					return false -- 2100
				end -- 2100
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2101
					return false -- 2101
				end -- 2101
				local trash = Path(Content.writablePath, ".trash") -- 2102
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2104
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2105
					return false -- 2105
				end -- 2105
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2106
					return false -- 2106
				end -- 2106
				if Content:exist(target) then -- 2107
					return false -- 2107
				end -- 2107
				if not Content:move(path, target) then -- 2108
					return false -- 2108
				end -- 2108
				updateEntries() -- 2109
				do -- 2110
					return true -- 2110
				end -- 2110
				::_continue_0:: -- 2096
			end -- 2095
			return false -- 2111
		end, -- 2092
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2112
		getLocalEntries = function(importedProjectPath) -- 2113
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2114
			feedOptions.dirtyProjectPath = nil -- 2115
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2116
			local cached = loadCachedCatalog(true) -- 2117
			if cached.success and cached.snapshot then -- 2118
				for _index_0 = 1, #items do -- 2119
					local entry = items[_index_0] -- 2119
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2120
					if resource then -- 2121
						entry.resource = resource -- 2122
						entry.bannerFile = resource.bannerPath or entry.bannerFile -- 2123
						entry.catalogCommit = cached.snapshot.commit -- 2124
					end -- 2121
				end -- 2119
			end -- 2118
			return items -- 2125
		end, -- 2113
		syncDiscover = function(onProgress, onDone, force) -- 2126
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2126
		end, -- 2126
		getDefaultTag = function() -- 2127
			return feedOptions.defaultTag -- 2127
		end, -- 2127
		getDiscoverEntries = function() -- 2128
			local cached = loadCachedCatalog(true) -- 2129
			if not (cached.success and cached.snapshot) then -- 2130
				return { } -- 2130
			end -- 2130
			feedOptions.defaultTag = cached.snapshot.catalog.defaultTag -- 2131
			local download = Path(Content.writablePath, "Download") -- 2132
			local installedIds = { } -- 2133
			if Content:isdir(download) then -- 2134
				local _list_0 = Content:getDirs(download) -- 2135
				for _index_0 = 1, #_list_0 do -- 2135
					local id = _list_0[_index_0] -- 2135
					installedIds[id] = true -- 2136
				end -- 2135
			end -- 2134
			local items = { } -- 2137
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2138
			for _index_0 = 1, #_list_0 do -- 2138
				local resource = _list_0[_index_0] -- 2138
				local installed = installedIds[resource.id] and lifecycle.isMobileResourceReady(resource) or false -- 2139
				local installPath = installed and getResourceInstallPath(resource.id) -- 2140
				local first = resource.entrypoints[1] -- 2141
				local importOnly = first and not resource.runnable and Path:getFilename(first.path) == "project.godot" -- 2142
				items[#items + 1] = { -- 2144
					id = resource.id, -- 2144
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2145
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2146
					kind = "discover", -- 2147
					bannerFile = resource.bannerPath, -- 2148
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2149
					sourceUrl = resource.versions[1].sources[1].url, -- 2150
					workDir = installed and installPath or nil, -- 2151
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, first.path) or nil, -- 2152
					installed = installed, -- 2153
					importOnly = importOnly, -- 2154
					tags = resource.tags, -- 2155
					resource = resource, -- 2156
					catalogCommit = cached.snapshot.commit, -- 2157
					launchError = mobileLaunchErrors[resource.id] -- 2158
				} -- 2143
			end -- 2138
			return items -- 2160
		end, -- 2128
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2161
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2162
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2163
			end), repairIncomplete, isCanceled) -- 2162
		end, -- 2161
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2165
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2166
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2167
			end), isCanceled) -- 2166
		end, -- 2165
		createProject = function(name, language) -- 2169
			local result = projectCreate.createMobileProject(name, language) -- 2170
			if not result.success then -- 2171
				return result -- 2171
			end -- 2171
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2172
			for _index_0 = 1, #_list_0 do -- 2172
				local entry = _list_0[_index_0] -- 2172
				if entry.workDir == result.workDir then -- 2173
					return { -- 2174
						success = true, -- 2174
						entry = entry -- 2174
					} -- 2174
				end -- 2173
			end -- 2172
			return { -- 2175
				success = false, -- 2175
				error = "created-project-not-found" -- 2175
			} -- 2175
		end, -- 2169
		onPlay = function(entry) -- 2176
			return startMobilePlay(entry) -- 2176
		end, -- 2176
		onRemix = function(entry, createProject) -- 2177
			if HttpServer.wsConnectionCount > 0 then -- 2178
				return -- 2178
			end -- 2178
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2179
			local originFeed = feedHost -- 2180
			feedHost.visible = false -- 2181
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2183
				entry = entry, -- 2183
				createProject = createProject, -- 2184
				onProjectChanged = function(current) -- 2185
					feedOptions.dirtyProjectPath = current.workDir -- 2185
				end, -- 2185
				onBack = function() -- 2186
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2187
						if entry.workDir then -- 2188
							originFeed:emit("RestoreFeedEntry", entry) -- 2188
						end -- 2188
						originFeed.visible = true -- 2189
					end -- 2187
				end, -- 2186
				onPlay = function(current) -- 2190
					return startMobilePlay(current, true) -- 2190
				end -- 2190
			})) -- 2182
		end -- 2177
	} -- 2079
	if not (App.platform == "Emscripten") then -- 2193
		feedOptions.onOpenWebIDE = function() -- 2194
			if HttpServer.wsConnectionCount > 0 then -- 2195
				return -- 2195
			end -- 2195
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2196
			return trackMobileHost(panel.startMobileWebIDE({ -- 2198
				getState = function() -- 2198
					local code = getAuthCode() -- 2199
					local now = os.time() -- 2200
					local pending = AuthSession.getPending() -- 2201
					if pending and now >= pending.expiresAt then -- 2202
						pending = nil -- 2202
					end -- 2202
					return { -- 2204
						url = _anon_func_8(webStatus), -- 2204
						pin = code, -- 2205
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2206
						pending = pending -- 2207
					} -- 2203
				end, -- 2198
				approve = AuthSession.approvePending -- 2209
			})) -- 2197
		end -- 2194
	end -- 2193
	return restartMobileFeed() -- 2211
end -- 1966
if mobileMode then -- 2213
	applyUIMode(true) -- 2213
end -- 2213
return _module_0 -- 1
