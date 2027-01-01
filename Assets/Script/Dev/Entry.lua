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
local setPreviewInputCleanup -- 778
setPreviewInputCleanup = function(cleanup) -- 778
	allEntries.previewInputCleanup = cleanup -- 779
end -- 778
_module_0["setPreviewInputCleanup"] = setPreviewInputCleanup -- 778
local allClear -- 781
allClear = function() -- 781
	do -- 782
		local cleanup = allEntries.previewInputCleanup -- 782
		if cleanup then -- 782
			allEntries.previewInputCleanup = nil -- 783
			cleanup() -- 784
		end -- 782
	end -- 782
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 786
		clearMobileUI() -- 786
	end -- 786
	local systemNodes = { } -- 789
	local preserveSystemNode -- 790
	preserveSystemNode = function(node) -- 790
		if systemNodes[node] then -- 791
			return -- 791
		end -- 791
		systemNodes[node] = true -- 792
		do -- 793
			local clip = tolua.cast(node, "ClipNode") -- 793
			if clip then -- 793
				if clip.stencil then -- 794
					preserveSystemNode(clip.stencil) -- 794
				end -- 794
			end -- 793
		end -- 793
		return node:eachChild(function(child) -- 795
			preserveSystemNode(child) -- 796
			return false -- 797
		end) -- 795
	end -- 790
	for _index_0 = 1, #Routine do -- 798
		local routine = Routine[_index_0] -- 798
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 800
			goto _continue_0 -- 801
		else -- 803
			Routine:remove(routine) -- 803
		end -- 799
		::_continue_0:: -- 799
	end -- 798
	for _index_0 = 1, #moduleCache do -- 804
		local module = moduleCache[_index_0] -- 804
		package.loaded[module] = nil -- 805
	end -- 804
	moduleCache = { } -- 806
	oldRequire("Script.Dev.RunTransition").cleanup() -- 807
	if windowsRenderer then -- 808
		GodotNode.renderingMethod = config.godotRenderingMethod -- 808
	end -- 808
	Entity:clear() -- 809
	Platformer.Data:clear() -- 810
	Platformer.UnitAction:clear() -- 811
	Audio:stopAll(0.2) -- 812
	Struct:clear() -- 813
	View.nearPlaneDistance = 0.1 -- 816
	View.farPlaneDistance = 10000 -- 817
	View.fieldOfView = 45 -- 818
	View.postEffect = nil -- 819
	View.scale = scaleContent and screenScale or 1 -- 820
	Director.clearColor = Color(0xff1a1a1a) -- 821
	teal.clear() -- 822
	yue.clear() -- 823
	preserveSystemNode(Director.systemUI) -- 825
	for _, item in pairs(ubox()) do -- 826
		local node = tolua.cast(item, "Node") -- 827
		if node then -- 827
			if not systemNodes[node] then -- 828
				node:cleanup() -- 828
			end -- 828
		end -- 827
	end -- 826
	collectgarbage() -- 829
	collectgarbage() -- 830
	Wasm:clear() -- 831
	thread(function() -- 832
		sleep() -- 833
		return Cache:removeUnused() -- 834
	end) -- 832
	setupEventHandlers() -- 835
	Content.searchPaths = searchPaths -- 836
	App.idled = true -- 837
	if isDesktop and not isInEntry then -- 838
		App.fullScreen = config.fullScreen or false -- 838
	end -- 838
end -- 781
_module_0["allClear"] = allClear -- 781
local clearTempFiles -- 840
clearTempFiles = function() -- 840
	local writablePath = Content.writablePath -- 841
	local uploadPath = Path(writablePath, ".upload") -- 842
	if Content:exist(uploadPath) then -- 843
		local _list_0 = Content:getDirs(uploadPath) -- 845
		for _index_0 = 1, #_list_0 do -- 845
			local dir = _list_0[_index_0] -- 845
			if dir ~= "resume" then -- 846
				Content:remove(Path(uploadPath, dir)) -- 846
			end -- 846
		end -- 845
		local _list_1 = Content:getFiles(uploadPath) -- 847
		for _index_0 = 1, #_list_1 do -- 847
			local file = _list_1[_index_0] -- 847
			Content:remove(Path(uploadPath, file)) -- 848
		end -- 847
	end -- 843
	if Content:exist(Path(writablePath, ".download")) then -- 849
		return Content:remove(Path(writablePath, ".download")) -- 849
	end -- 849
end -- 840
local waitForWebStart = true -- 851
thread(function() -- 852
	sleep(2) -- 853
	waitForWebStart = false -- 854
end) -- 852
local reloadDevEntry -- 856
reloadDevEntry = function() -- 856
	return thread(function() -- 856
		waitForWebStart = true -- 857
		doClean() -- 858
		allClear() -- 859
		_G.require = oldRequire -- 860
		Dora.require = oldRequire -- 861
		package.loaded["Script.Dev.Entry"] = nil -- 862
		package.loaded["Script.Dev.WebServer"] = nil -- 863
		return Director.systemScheduler:schedule(function() -- 864
			Routine:clear() -- 865
			oldRequire("Script.Dev.Entry") -- 866
			return true -- 867
		end) -- 864
	end) -- 856
end -- 856
local setWorkspace -- 869
setWorkspace = function(path) -- 869
	clearTempFiles() -- 870
	Content.writablePath = path -- 871
	config.writablePath = Content.writablePath -- 872
	return thread(function() -- 873
		sleep() -- 874
		return reloadDevEntry() -- 875
	end) -- 873
end -- 869
_module_0["setWorkspace"] = setWorkspace -- 869
local chooseWorkspace -- 877
chooseWorkspace = function(callback, allowedConnections) -- 877
	if allowedConnections == nil then -- 877
		allowedConnections = nil -- 877
	end -- 877
	return App:openFileDialog(true, function(path) -- 878
		if path == "" then -- 879
			return callback({ -- 879
				success = false, -- 879
				cancelled = true -- 879
			}) -- 879
		end -- 879
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 880
			return callback({ -- 881
				success = false, -- 881
				code = "WEB_IDE_CONNECTED" -- 881
			}) -- 881
		end -- 880
		local relPath = Path:getRelative(Content.assetPath, path) -- 882
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 883
			setWorkspace(path) -- 884
			return callback({ -- 885
				success = true -- 885
			}) -- 885
		else -- 887
			return callback({ -- 887
				success = false, -- 887
				code = "INVALID_WORKSPACE" -- 887
			}) -- 887
		end -- 883
	end) -- 878
end -- 877
_module_0["chooseWorkspace"] = chooseWorkspace -- 877
local quit = false -- 889
local activeSearchId = 0 -- 891
local handleSearchFiles -- 893
handleSearchFiles = function(payload) -- 893
	if not payload then -- 894
		return -- 894
	end -- 894
	local id = payload.id -- 895
	if id == nil then -- 896
		return -- 896
	end -- 896
	activeSearchId = id -- 897
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 898
	if path == nil then -- 899
		path = "" -- 899
	end -- 899
	if exts == nil then -- 900
		exts = { } -- 900
	end -- 900
	if globs == nil then -- 901
		globs = { } -- 901
	end -- 901
	if extensionLevels == nil then -- 902
		extensionLevels = { } -- 902
	end -- 902
	if pattern == nil then -- 903
		pattern = "" -- 903
	end -- 903
	if pattern == "" then -- 905
		return -- 905
	end -- 905
	local useRegex = payload.useRegex == true -- 906
	local caseSensitive = payload.caseSensitive == true -- 907
	local includeContent = payload.includeContent ~= false -- 908
	local contentWindow = payload.contentWindow or 0 -- 909
	return Director.systemScheduler:schedule(once(function() -- 910
		local stopped = false -- 911
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 912
			if activeSearchId ~= id then -- 913
				stopped = true -- 914
				return true -- 915
			end -- 913
			emit("AppWS", "Send", json.encode({ -- 917
				name = "SearchFilesResult", -- 917
				id = id, -- 917
				result = result -- 917
			})) -- 916
			return false -- 919
		end) -- 912
		return emit("AppWS", "Send", json.encode({ -- 921
			name = "SearchFilesDone", -- 921
			id = id, -- 921
			stopped = stopped -- 921
		})) -- 920
	end)) -- 910
end -- 893
local stop -- 924
stop = function() -- 924
	if isInEntry then -- 925
		return false -- 925
	end -- 925
	allClear() -- 926
	isInEntry = true -- 927
	currentEntry = nil -- 928
	return true -- 929
end -- 924
_module_0["stop"] = stop -- 924
local getCurrentEntryStatus -- 931
getCurrentEntryStatus = function() -- 931
	local entry = currentEntry -- 932
	if not (entry and not isInEntry) then -- 933
		return { -- 933
			success = true, -- 933
			running = false, -- 933
			runId = allEntries.runId -- 933
		} -- 933
	end -- 933
	local status = { -- 935
		success = true, -- 935
		running = true, -- 936
		kind = entry.runKind or "file", -- 937
		runId = allEntries.runId, -- 938
		entryName = entry.entryName, -- 939
		fileName = entry.fileName -- 940
	} -- 934
	if entry.workDir then -- 941
		status.workDir = entry.workDir -- 941
	end -- 941
	if entry.projectRoot then -- 942
		status.projectRoot = entry.projectRoot -- 942
	end -- 942
	return status -- 943
end -- 931
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 931
local _anon_func_1 = function(_with_0) -- 1007
	local _val_0 = App.platform -- 1007
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 1007
end -- 1007
setupEventHandlers = function() -- 945
	local _with_0 = Director.postNode -- 946
	if windowsRenderer then -- 947
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 948
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 949
				return -- 949
			end -- 949
			config.windowsRenderer = backend -- 950
			config.godotRenderingMethod = method -- 951
			GodotNode.renderingMethod = method -- 952
		end) -- 948
	end -- 947
	if App.platform == "Windows" then -- 953
		_with_0:gslot("AppURLHandlerState", function(state) -- 954
			allEntries.urlHandlerState = state -- 955
			if state == "missing" then -- 956
				return emit("AppURLHandler", "register") -- 956
			end -- 956
		end) -- 954
		emit("AppURLHandler", "query") -- 957
	end -- 953
	_with_0:onAppEvent(function(eventType) -- 958
		if "Quit" == eventType then -- 959
			quit = true -- 960
			allClear() -- 961
			return clearTempFiles() -- 962
		elseif "Shutdown" == eventType then -- 963
			return stop() -- 964
		end -- 958
	end) -- 958
	_with_0:onAppChange(function(settingName) -- 965
		if "Theme" == settingName then -- 966
			config.themeColor = App.themeColor:toARGB() -- 967
		elseif "Locale" == settingName then -- 968
			config.locale = App.locale -- 969
			updateLocale() -- 970
			return teal.clear(true) -- 971
		elseif "FullScreen" == settingName then -- 972
			if isDesktop and isInEntry then -- 974
				config.fullScreen = App.fullScreen -- 974
			end -- 974
		elseif "Size" == settingName or "Position" == settingName then -- 975
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 976
				if "Position" == settingName then -- 978
					local _obj_0 = App.winPosition -- 978
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 978
				elseif "Size" == settingName then -- 979
					local _obj_0 = App.winSize -- 980
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 980
				end -- 977
			end -- 976
		end -- 965
	end) -- 965
	_with_0:onAppWS(function(event) -- 981
		if event.type == "Close" then -- 982
			if HttpServer.wsConnectionCount == 0 then -- 983
				updateEntries() -- 984
			end -- 983
			return -- 985
		end -- 982
		if not (event.type == "Receive") then -- 986
			return -- 986
		end -- 986
		local data = json.decode(event.msg) -- 987
		if not data then -- 988
			return -- 988
		end -- 988
		local _exp_0 = data.name -- 989
		if "SearchFiles" == _exp_0 then -- 990
			return handleSearchFiles(data) -- 991
		elseif "SearchFilesStop" == _exp_0 then -- 992
			if data.id == nil or data.id == activeSearchId then -- 993
				activeSearchId = 0 -- 994
			end -- 993
		end -- 989
	end) -- 981
	_with_0:slot("UpdateEntries", function() -- 995
		return updateEntries() -- 995
	end) -- 995
	_with_0:gslot("RepositoryImport", function(repository) -- 996
		return Director.systemScheduler:schedule(once(function() -- 997
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 998
				local importIDE = oldRequire("Dev.ImportIDE") -- 999
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 1000
			end -- 998
			if mobileMode then -- 1003
				clearMobileUI() -- 1003
			end -- 1003
			allClear() -- 1004
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 1007
				emit("AppWebView", "/ide/hide", false) -- 1007
			end -- 1007
			return enterEntryAsync({ -- 1009
				entryName = "RepositoryImporter", -- 1009
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1010
				runKind = "tool", -- 1011
				argument = repository -- 1012
			}) -- 1008
		end)) -- 997
	end) -- 996
	_with_0:gslot("RepositoryImported", function() -- 1014
		return updateEntries() -- 1014
	end) -- 1014
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1015
		return Director.systemScheduler:schedule(once(function() -- 1016
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1017
				return -- 1017
			end -- 1017
			local project -- 1018
			if file then -- 1018
				project = Director:findProjectEntry(file, false, true) -- 1018
			end -- 1018
			if root then -- 1019
				project = project or Director:findProjectEntry(root, true, true) -- 1019
			end -- 1019
			if project and project.needsBuild then -- 1020
				project = Director:findProjectEntry(project.root, false) -- 1021
				if not (project and project.kind == "dora") then -- 1022
					project = nil -- 1022
				end -- 1022
			end -- 1020
			if not project then -- 1023
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1023
			end -- 1023
			allEntries.importRestoreIDE = false -- 1024
			allClear() -- 1025
			return thread(function() -- 1026
				return enterEntryAsync({ -- 1026
					entryName = Path:getName(project.root), -- 1026
					fileName = project.file, -- 1026
					workDir = project.root, -- 1026
					projectRoot = project.root, -- 1026
					projectKind = project.kind, -- 1026
					runKind = "project" -- 1026
				}) -- 1026
			end) -- 1026
		end)) -- 1016
	end) -- 1015
	_with_0:gslot("RepositoryImportDone", function() -- 1027
		return Director.systemScheduler:schedule(once(function() -- 1028
			stop() -- 1029
			if allEntries.importRestoreIDE then -- 1030
				allEntries.importRestoreIDE = false -- 1031
				return emit("AppWebView", "/ide/show", true) -- 1032
			end -- 1030
		end)) -- 1028
	end) -- 1027
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1033
		return Director.systemScheduler:schedule(once(function() -- 1034
			stop() -- 1035
			updateEntries() -- 1036
			local project = Director:findProjectEntry(root or file, true, true) -- 1037
			allEntries.importFocusedFile = project and project.file or file -- 1038
			allEntries.importReveal = true -- 1039
		end)) -- 1034
	end) -- 1033
	return _with_0 -- 946
end -- 945
setupEventHandlers() -- 1042
clearTempFiles() -- 1043
local downloadFile -- 1045
downloadFile = function(url, target) -- 1045
	return Director.systemScheduler:schedule(once(function() -- 1045
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1046
			if quit then -- 1047
				return true -- 1047
			end -- 1047
			emit("AppWS", "Send", json.encode({ -- 1049
				name = "Download", -- 1049
				url = url, -- 1049
				status = "downloading", -- 1049
				progress = current / total -- 1050
			})) -- 1048
			return false -- 1046
		end) -- 1046
		return emit("AppWS", "Send", json.encode(success and { -- 1053
			name = "Download", -- 1053
			url = url, -- 1053
			status = "completed", -- 1053
			progress = 1.0 -- 1054
		} or { -- 1056
			name = "Download", -- 1056
			url = url, -- 1056
			status = "failed", -- 1056
			progress = 0.0 -- 1057
		})) -- 1052
	end)) -- 1045
end -- 1045
_module_0["downloadFile"] = downloadFile -- 1045
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1126
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1126
	label.alignment = "Left" -- 1127
	label.textWidth = width - fontSize -- 1128
	label.text = err -- 1129
	return label -- 1126
end -- 1126
enterEntryAsync = function(entry) -- 1060
	allEntries.runId = allEntries.runId + 1 -- 1061
	local launchRunId = allEntries.runId -- 1062
	isInEntry, App.idled = false, false -- 1063
	emit(Profiler.EventName, "ClearLoader") -- 1064
	currentEntry = entry -- 1065
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1066
	local unloadError = oldRequire("Script.Dev.RunTransition").waitForUnloadAsync() -- 1067
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1068
		return false, "superseded" -- 1068
	end -- 1068
	local success, failure = xpcall(function() -- 1069
		if unloadError then -- 1070
			error(unloadError) -- 1070
		end -- 1070
		if workDir == nil then -- 1071
			workDir = entry.projectPath or Path:getPath(file) -- 1071
		end -- 1071
		if entry.needsBuild then -- 1072
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1073
			file, workDir, kind = project.file, project.root, project.kind -- 1074
		end -- 1072
		local _list_0 = GetProjectSearchPaths(workDir) -- 1075
		for _index_0 = 1, #_list_0 do -- 1075
			local directory = _list_0[_index_0] -- 1075
			Content:insertSearchPath(1, directory) -- 1076
		end -- 1075
		if entry.godotScene then -- 1077
			local game = assert(GodotNode(workDir, entry.godotScene, 1280, 720, 3), "Could not open Godot scene") -- 1078
			game:addTo(Director.ui) -- 1079
			game:schedule(function() -- 1080
				local scale = math.min(View.size.width / 1280, View.size.height / 720) -- 1081
				game.scaleX, game.scaleY = scale, scale -- 1082
				if game.lastError ~= "" then -- 1083
					error(game.lastError) -- 1083
				end -- 1083
				return false -- 1084
			end) -- 1080
		elseif kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1085
			local ok, message = Director:runProjectGame(file) -- 1086
			if not ok then -- 1087
				error(message or "Could not start the project.") -- 1087
			end -- 1087
		else -- 1089
			local result -- 1089
			if kind and Path:getExt(file) == "yue" then -- 1089
				result = dofile(file) -- 1090
			else -- 1092
				result = require(file) -- 1092
			end -- 1089
			if "function" == type(result) then -- 1093
				result(entry.argument) -- 1093
			end -- 1093
		end -- 1077
		return nil -- 1094
	end, function(msg) -- 1094
		return debug.traceback(msg) -- 1096
	end) -- 1069
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1097
		return false, "superseded" -- 1097
	end -- 1097
	if not success then -- 1098
		local err = failure -- 1099
		Log("Error", err) -- 1100
		allClear() -- 1101
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1102
		local viewWidth, viewHeight -- 1103
		do -- 1103
			local _obj_0 = View.size -- 1103
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1103
		end -- 1103
		local width, height = viewWidth - 20, viewHeight - 20 -- 1104
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1105
		Director.ui:addChild((function() -- 1106
			local root = AlignNode() -- 1106
			do -- 1107
				local _obj_0 = App.bufferSize -- 1107
				width, height = _obj_0.width, _obj_0.height -- 1107
			end -- 1107
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1108
			root:onAppChange(function(settingName) -- 1109
				if settingName == "Size" then -- 1109
					do -- 1110
						local _obj_0 = App.bufferSize -- 1110
						width, height = _obj_0.width, _obj_0.height -- 1110
					end -- 1110
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1111
				end -- 1109
			end) -- 1109
			root:addChild((function() -- 1112
				local _with_0 = ScrollArea({ -- 1113
					width = width, -- 1113
					height = height, -- 1114
					paddingX = 0, -- 1115
					paddingY = 50, -- 1116
					viewWidth = height, -- 1117
					viewHeight = height -- 1118
				}) -- 1112
				root:onAlignLayout(function(w, h) -- 1120
					_with_0.position = Vec2(w / 2, h / 2) -- 1121
					w = w - 20 -- 1122
					h = h - 20 -- 1123
					_with_0.view.children.first.textWidth = w - fontSize -- 1124
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1125
				end) -- 1120
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1126
				return _with_0 -- 1112
			end)()) -- 1112
			return root -- 1106
		end)()) -- 1106
	end -- 1098
	return success, failure -- 1130
end -- 1060
_module_0["enterEntryAsync"] = enterEntryAsync -- 1060
local enterDemoEntry -- 1132
enterDemoEntry = function(entry) -- 1132
	return thread(function() -- 1132
		return enterEntryAsync(entry) -- 1132
	end) -- 1132
end -- 1132
local reloadCurrentEntry -- 1134
reloadCurrentEntry = function() -- 1134
	if currentEntry then -- 1135
		allClear() -- 1136
		return enterDemoEntry(currentEntry) -- 1137
	end -- 1135
end -- 1134
Director.clearColor = Color(0xff1a1a1a) -- 1139
local descColor = Color(0xffa1a1a1) -- 1140
local extraOperations = (function() -- 1143
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1144
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1145
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1146
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1147
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1148
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1149
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1150
	local androidRenderer = App.platform == "Android" and package.loaded["dora.android_renderer"] -- 1151
	local androidValues = { -- 1152
		"auto", -- 1152
		"gles", -- 1152
		"vulkan" -- 1152
	} -- 1152
	local androidSaveFailed = false -- 1153
	local backendValues = { -- 1154
		"auto", -- 1154
		"d3d12", -- 1154
		"opengl" -- 1154
	} -- 1154
	local methodValues = { -- 1155
		"auto", -- 1155
		"forward_plus", -- 1155
		"mobile", -- 1155
		"gl_compatibility" -- 1155
	} -- 1155
	local choiceIndex -- 1156
	choiceIndex = function(values, value) -- 1156
		for i, item in ipairs(values) do -- 1157
			if item == value then -- 1158
				return i -- 1158
			end -- 1158
		end -- 1157
		return 1 -- 1159
	end -- 1156
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1160
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1161
	local ossLicenses = nil -- 1162
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1163
	local workspaceState = { -- 1164
		failedSetFolder = false, -- 1164
		copyPathFeedbackUntil = 0 -- 1164
	} -- 1164
	local statusFlags = { -- 1165
		"NoResize", -- 1165
		"NoMove", -- 1165
		"NoCollapse", -- 1165
		"AlwaysAutoResize", -- 1165
		"NoSavedSettings" -- 1165
	} -- 1165
	return function() -- 1172
		local zh = useChinese -- 1173
		if androidRenderer then -- 1174
			local preference, active, actual, vulkan = androidRenderer() -- 1175
			if preference then -- 1176
				local options = { -- 1177
					zh and "自动 (OpenGL ES)" or "Auto (OpenGL ES)", -- 1177
					"OpenGL ES" -- 1177
				} -- 1177
				if vulkan then -- 1178
					options[3] = "Vulkan" -- 1178
				end -- 1178
				do -- 1179
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(androidValues, preference), options) -- 1179
					if changed then -- 1179
						androidSaveFailed = not androidRenderer(androidValues[index]) -- 1180
						if not androidSaveFailed then -- 1181
							preference = androidValues[index] -- 1181
						end -- 1181
					end -- 1179
				end -- 1179
				local method = preference == "vulkan" and "Mobile" or "Compatibility" -- 1182
				Text(zh and "Godot 渲染模式  " .. tostring(method) or "Godot Rendering Method  " .. tostring(method)) -- 1183
				local running -- 1184
				if actual == "mobile" then -- 1184
					running = "Mobile" -- 1184
				elseif actual == "gl_compatibility" then -- 1184
					running = "Compatibility" -- 1184
				else -- 1184
					running = zh and "尚未初始化" or "Not initialized" -- 1184
				end -- 1184
				TextColored(descColor, zh and "当前运行 " .. tostring(active) .. " · " .. tostring(running) or "Currently running " .. tostring(active) .. " · " .. tostring(running)) -- 1185
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1186
				if androidSaveFailed then -- 1187
					TextWrapped(zh and "无法保存图形后端设置" or "Could not save the graphics backend.") -- 1188
				end -- 1187
			end -- 1176
		end -- 1174
		if isDesktop then -- 1189
			if windowsRenderer then -- 1190
				local _, active, actual = windowsRenderer() -- 1191
				local gl = active:match("^OpenGL") -- 1192
				local needs -- 1193
				needs = function(backend) -- 1193
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1193
				end -- 1193
				local rdSuffix = gl and needs("D3D12") or "" -- 1194
				local glSuffix = gl and "" or needs("OpenGL") -- 1195
				local labels = { -- 1196
					zh and "跟随工程" or "Project", -- 1196
					"Forward+", -- 1196
					"Mobile", -- 1196
					"Compatibility" -- 1196
				} -- 1196
				do -- 1197
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1197
						zh and "自动" or "Auto", -- 1197
						"D3D12", -- 1197
						"OpenGL" -- 1197
					}) -- 1197
					if changed then -- 1197
						config.windowsRenderer = backendValues[index] -- 1198
					end -- 1197
				end -- 1197
				do -- 1199
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1199
						labels[1], -- 1199
						labels[2] .. rdSuffix, -- 1199
						labels[3] .. rdSuffix, -- 1199
						labels[4] .. glSuffix -- 1199
					}) -- 1199
					if changed then -- 1199
						config.godotRenderingMethod = methodValues[index] -- 1200
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1201
					end -- 1199
				end -- 1199
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1202
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1203
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1204
			end -- 1190
			local alwaysOnTop = config.alwaysOnTop -- 1205
			do -- 1206
				local changed -- 1206
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1206
				if changed then -- 1206
					App.alwaysOnTop = alwaysOnTop -- 1207
					config.alwaysOnTop = alwaysOnTop -- 1208
				end -- 1206
			end -- 1206
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1209
			do -- 1210
				local changed -- 1210
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1210
				if changed then -- 1210
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1211
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1212
				end -- 1210
			end -- 1210
			SameLine() -- 1213
			TextColored(descColor, "(?)") -- 1214
			if IsItemHovered() then -- 1215
				BeginTooltip(function() -- 1216
					return PushTextWrapPos(360, function() -- 1217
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1218
					end) -- 1217
				end) -- 1216
			end -- 1215
		end -- 1189
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1233
		do -- 1237
			local changed -- 1237
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1237
			if changed then -- 1237
				config.showPreview = showPreview -- 1238
				updateEntries() -- 1239
				if not showPreview then -- 1240
					thread(function() -- 1241
						collectgarbage() -- 1242
						return Cache:removeUnused("Texture") -- 1243
					end) -- 1241
				end -- 1240
			end -- 1237
		end -- 1237
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1244
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1245
			if changed then -- 1245
				config.webIDEEnabled = webIDEEnabled -- 1246
				App.webIDEEnabled = webIDEEnabled -- 1247
			end -- 1245
		end -- 1244
		do -- 1248
			local themeColor = App.themeColor -- 1249
			local writablePath = config.writablePath -- 1250
			SeparatorText(zh and "工作目录" or "Workspace") -- 1251
			PushTextWrapPos(400, function() -- 1252
				return TextColored(themeColor, writablePath) -- 1253
			end) -- 1252
			if not isDesktop then -- 1254
				goto skipSetting -- 1254
			end -- 1254
			if Button(zh and "复制路径" or "Copy Path") then -- 1255
				App:setClipboardText(writablePath) -- 1256
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1257
			end -- 1255
			SameLine() -- 1258
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1259
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1260
					workspaceState.missingWorkspace = nil -- 1261
					if App.platform == "Windows" then -- 1262
						App:openURL(writablePath) -- 1263
					else -- 1265
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1265
							return string.format("%%%02X", char:byte()) -- 1265
						end) -- 1265
						App:openURL("file://" .. encodedPath) -- 1266
					end -- 1262
				else -- 1268
					workspaceState.missingWorkspace = writablePath -- 1268
				end -- 1260
			end -- 1259
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1269
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1270
			end -- 1269
			if workspaceState.missingWorkspace ~= writablePath then -- 1271
				workspaceState.missingWorkspace = nil -- 1271
			end -- 1271
			if workspaceState.missingWorkspace then -- 1272
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1273
			end -- 1272
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1274
			if Button(zh and "改变目录" or "Set Folder") then -- 1275
				chooseWorkspace(function(result) -- 1276
					if result.code == "INVALID_WORKSPACE" then -- 1277
						workspaceState.failedSetFolder = true -- 1277
					end -- 1277
				end) -- 1276
			end -- 1275
			if workspaceState.failedSetFolder then -- 1278
				workspaceState.failedSetFolder = false -- 1279
				OpenPopup(popupName) -- 1280
			end -- 1278
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1281
			BeginPopupModal(popupName, statusFlags, function() -- 1282
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1283
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1284
					return CloseCurrentPopup() -- 1285
				end -- 1284
			end) -- 1282
			SameLine() -- 1286
			if Button(zh and "使用默认" or "Use Default") then -- 1287
				setWorkspace(Content.appPath) -- 1288
			end -- 1287
			Separator() -- 1289
			::skipSetting:: -- 1290
		end -- 1248
		renderAgentStorage(zh) -- 1291
		if isOSSLicenseExist then -- 1292
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1293
				if not ossLicenses then -- 1294
					local licenseText = Content:load("LICENSES") -- 1295
					if licenseText then -- 1295
						local GSplit -- 1296
						do -- 1296
							local _obj_0 = require("Utils") -- 1296
							GSplit = _obj_0.GSplit -- 1296
						end -- 1296
						ossLicenses = { } -- 1297
						licenseText = licenseText:gsub("\r\n", "\n") -- 1298
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1299
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1300
							if name then -- 1300
								ossLicenses[#ossLicenses + 1] = { -- 1301
									name, -- 1301
									text -- 1301
								} -- 1301
							end -- 1300
						end -- 1299
					end -- 1295
				end -- 1294
				if ossLicenses then -- 1302
					OpenPopup(ossLicensePopup) -- 1302
				end -- 1302
			end -- 1293
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1303
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1304
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1305
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1306
				return BeginPopupModal(ossLicensePopup, true, { -- 1309
					"NoSavedSettings" -- 1309
				}, function() -- 1310
					for _index_0 = 1, #ossLicenses do -- 1311
						local _des_0 = ossLicenses[_index_0] -- 1311
						local firstLine, text = _des_0[1], _des_0[2] -- 1311
						local name, license = firstLine:match("(.+): (.+)") -- 1313
						if name then -- 1313
							TextColored(themeColor, name) -- 1314
							SameLine() -- 1315
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1316
								return TextWrapped(text) -- 1316
							end) -- 1316
						end -- 1313
					end -- 1311
				end) -- 1306
			end) -- 1306
		end -- 1292
		if not App.debugging then -- 1319
			return -- 1319
		end -- 1319
		return TreeNode(zh and "开发操作" or "Development", function() -- 1320
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1321
				OpenPopup("build") -- 1321
			end -- 1321
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1322
				return BeginPopup("build", function() -- 1322
					if Selectable(zh and "编译" or "Compile") then -- 1323
						doCompile(false) -- 1323
					end -- 1323
					Separator() -- 1324
					if Selectable(zh and "压缩" or "Minify") then -- 1325
						doCompile(true) -- 1325
					end -- 1325
					Separator() -- 1326
					if Selectable(zh and "清理" or "Clean") then -- 1327
						return doClean() -- 1327
					end -- 1327
				end) -- 1322
			end) -- 1322
			if isInEntry then -- 1328
				if waitForWebStart then -- 1329
					BeginDisabled(function() -- 1330
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1330
					end) -- 1330
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1331
					reloadDevEntry() -- 1332
				end -- 1329
			end -- 1328
			do -- 1333
				local changed -- 1333
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1333
				if changed then -- 1333
					View.scale = scaleContent and screenScale or 1 -- 1334
				end -- 1333
			end -- 1333
			do -- 1335
				local changed -- 1335
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1335
				if changed then -- 1335
					config.engineDev = engineDev -- 1336
				end -- 1335
			end -- 1335
			do -- 1337
				local changed -- 1337
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1337
				if changed then -- 1337
					config.webIDETourCompleted = webIDETourCompleted -- 1338
				end -- 1337
			end -- 1337
			if testingThread then -- 1339
				return BeginDisabled(function() -- 1340
					return Button(zh and "开始自动测试" or "Test automatically") -- 1340
				end) -- 1340
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1341
				testingThread = thread(function() -- 1342
					local _ <close> = setmetatable({ }, { -- 1343
						__close = function() -- 1343
							allClear() -- 1344
							testingThread = nil -- 1345
							isInEntry = true -- 1346
							currentEntry = nil -- 1347
							return print("Testing done!") -- 1348
						end -- 1343
					}) -- 1343
					for _, entry in ipairs(allEntries) do -- 1349
						allClear() -- 1350
						print("Start " .. tostring(entry.entryName)) -- 1351
						enterDemoEntry(entry) -- 1352
						sleep(2) -- 1353
						print("Stop " .. tostring(entry.entryName)) -- 1354
					end -- 1349
				end) -- 1342
			end -- 1339
		end) -- 1320
	end -- 1172
end)() -- 1143
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1357
local iconTex = nil -- 1358
Director.systemScheduler:schedule(once(function() -- 1359
	if Cache:loadAsync(icon) then -- 1359
		iconTex = Texture2D(icon) -- 1359
	end -- 1359
end)) -- 1359
local webStatus = nil -- 1361
local urlClicked = nil -- 1362
local authCode = string.format("%06d", math.random(0, 999999)) -- 1364
local authCodeExpiresAt = os.time() + 30.0 -- 1366
local invalidateAuthCode -- 1367
invalidateAuthCode = function() -- 1367
	authCode = string.format("%06d", math.random(0, 999999)) -- 1368
	authCodeExpiresAt = os.time() + 30.0 -- 1369
end -- 1367
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1367
local getAuthCode -- 1370
getAuthCode = function() -- 1370
	if os.time() >= authCodeExpiresAt then -- 1371
		invalidateAuthCode() -- 1371
	end -- 1371
	return authCode -- 1372
end -- 1370
_module_0["getAuthCode"] = getAuthCode -- 1370
local AuthSession -- 1374
do -- 1374
	local pending = nil -- 1375
	local session = nil -- 1376
	AuthSession = { -- 1378
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1378
			pending = { -- 1380
				sessionId = sessionId, -- 1380
				confirmCode = confirmCode, -- 1381
				expiresAt = expiresAt, -- 1382
				ttl = ttl, -- 1383
				approved = false -- 1384
			} -- 1379
		end, -- 1378
		getPending = function() -- 1386
			return pending -- 1386
		end, -- 1386
		approvePending = function(sessionId) -- 1388
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1389
				pending.approved = true -- 1390
				return true -- 1391
			end -- 1389
			return false -- 1392
		end, -- 1388
		clearPending = function() -- 1394
			pending = nil -- 1394
		end, -- 1394
		setSession = function(sessionId, sessionSecret) -- 1396
			session = { -- 1398
				sessionId = sessionId, -- 1398
				sessionSecret = sessionSecret -- 1399
			} -- 1397
		end, -- 1396
		getSession = function() -- 1401
			return session -- 1401
		end -- 1401
	} -- 1377
end -- 1374
_module_0["AuthSession"] = AuthSession -- 1374
local transparant = Color(0x0) -- 1404
local windowFlags = { -- 1405
	"NoTitleBar", -- 1405
	"NoResize", -- 1405
	"NoMove", -- 1405
	"NoCollapse", -- 1405
	"NoSavedSettings", -- 1405
	"NoFocusOnAppearing", -- 1405
	"NoBringToFrontOnFocus" -- 1405
} -- 1405
local statusFlags = { -- 1414
	"NoTitleBar", -- 1414
	"NoResize", -- 1414
	"NoMove", -- 1414
	"NoCollapse", -- 1414
	"AlwaysAutoResize", -- 1414
	"NoSavedSettings" -- 1414
} -- 1414
local displayWindowFlags = { -- 1422
	"NoDecoration", -- 1422
	"NoSavedSettings", -- 1422
	"NoMove", -- 1422
	"NoScrollWithMouse", -- 1422
	"AlwaysAutoResize", -- 1422
	"NoFocusOnAppearing" -- 1422
} -- 1422
local shutdownEngine -- 1430
shutdownEngine = function() -- 1430
	allClear() -- 1431
	App.devMode = false -- 1432
	return App:shutdown() -- 1433
end -- 1430
local _anon_func_3 = function(allEntries, currentIndex) -- 1494
	if currentIndex > 1 then -- 1494
		return allEntries[currentIndex - 1] -- 1495
	else -- 1497
		return allEntries[#allEntries] -- 1497
	end -- 1494
end -- 1494
local _anon_func_4 = function(allEntries, currentIndex) -- 1501
	if currentIndex < #allEntries then -- 1501
		return allEntries[currentIndex + 1] -- 1502
	else -- 1504
		return allEntries[1] -- 1504
	end -- 1501
end -- 1501
local _anon_func_5 = function(allEntries) -- 1544
	local _val_0 = allEntries.urlHandlerState -- 1544
	return "other" == _val_0 or "error" == _val_0 -- 1544
end -- 1544
do -- 1436
	local gamepadInputWindowFlags = { -- 1437
		"NoDecoration", -- 1437
		"NoSavedSettings", -- 1437
		"NoMove", -- 1437
		"NoScrollbar", -- 1437
		"NoScrollWithMouse", -- 1437
		"NoFocusOnAppearing", -- 1437
		"NoBringToFrontOnFocus" -- 1437
	} -- 1437
	local initFooter = true -- 1446
	local gamepadInputFocused = false -- 1447
	footerWindow = threadLoop(function() -- 1448
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1449
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1450
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1451
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1452
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1453
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1454
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1455
		if mobileMode then -- 1456
			return -- 1456
		end -- 1456
		local zh = useChinese -- 1457
		if HttpServer.wsConnectionCount > 0 then -- 1458
			return -- 1459
		end -- 1458
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1460
			if App.platform == "Emscripten" then -- 1461
				stop() -- 1463
			else -- 1465
				shutdownEngine() -- 1465
			end -- 1461
		end -- 1460
		do -- 1466
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1467
			if ctrl and Keyboard:isKeyDown("Q") then -- 1468
				stop() -- 1469
			end -- 1468
			if ctrl and Keyboard:isKeyDown("Z") then -- 1470
				reloadCurrentEntry() -- 1471
			end -- 1470
			if ctrl and Keyboard:isKeyDown(",") then -- 1472
				if showFooter then -- 1473
					showStats = not showStats -- 1473
				else -- 1473
					showStats = true -- 1473
				end -- 1473
				showFooter = true -- 1474
				config.showFooter = showFooter -- 1475
				config.showStats = showStats -- 1476
			end -- 1472
			if ctrl and Keyboard:isKeyDown(".") then -- 1477
				if showFooter then -- 1478
					showConsole = not showConsole -- 1478
				else -- 1478
					showConsole = true -- 1478
				end -- 1478
				showFooter = true -- 1479
				config.showFooter = showFooter -- 1480
				config.showConsole = showConsole -- 1481
			end -- 1477
			if ctrl and Keyboard:isKeyDown("/") then -- 1482
				showFooter = not showFooter -- 1483
				config.showFooter = showFooter -- 1484
			end -- 1482
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1485
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1486
			local currentIndex = nil -- 1487
			for i, entry in ipairs(allEntries) do -- 1488
				if currentEntry == entry then -- 1489
					currentIndex = i -- 1490
				end -- 1489
			end -- 1488
			if left then -- 1491
				allClear() -- 1492
				if currentIndex == nil then -- 1493
					currentIndex = #allEntries + 1 -- 1493
				end -- 1493
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1494
			end -- 1491
			if right then -- 1498
				allClear() -- 1499
				if currentIndex == nil then -- 1500
					currentIndex = 0 -- 1500
				end -- 1500
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1501
			end -- 1498
		end -- 1466
		if not showEntry then -- 1505
			return -- 1505
		end -- 1505
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1507
			reloadDevEntry() -- 1511
		end -- 1507
		if initFooter then -- 1512
			initFooter = false -- 1513
		end -- 1512
		local width, height -- 1515
		do -- 1515
			local _obj_0 = App.visualSize -- 1515
			width, height = _obj_0.width, _obj_0.height -- 1515
		end -- 1515
		if isInEntry then -- 1516
			gamepadInputFocused = false -- 1517
		else -- 1519
			SetNextWindowBgAlpha(0.0) -- 1519
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1520
			SetNextWindowPos(Vec2.zero, "Always") -- 1521
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1522
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1523
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1524
						if not gamepadInputFocused then -- 1525
							SetWindowFocus("DoraGamepadInput") -- 1526
							gamepadInputFocused = true -- 1527
						end -- 1525
					end) -- 1524
				end) -- 1523
			end) -- 1522
		end -- 1516
		if isInEntry or showFooter then -- 1529
			SetNextWindowSize(Vec2(width, 50)) -- 1530
			SetNextWindowPos(Vec2(0, height - 50)) -- 1531
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1532
				return PushStyleVar("WindowRounding", 0, function() -- 1533
					return Begin("Footer", windowFlags, function() -- 1534
						Separator() -- 1535
						if iconTex then -- 1536
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1537
								showStats = not showStats -- 1538
								config.showStats = showStats -- 1539
							end -- 1537
							SameLine() -- 1540
						end -- 1536
						if Button(">_", Vec2(30, 30)) then -- 1541
							showConsole = not showConsole -- 1542
							config.showConsole = showConsole -- 1543
						end -- 1541
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1544
							SameLine() -- 1545
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1546
								emit("AppURLHandler", "register") -- 1547
							end -- 1546
						end -- 1544
						if isInEntry and updateState.available then -- 1548
							SameLine() -- 1549
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1550
								allClear() -- 1551
								enterDemoEntry({ -- 1553
									entryName = "SelfUpdater", -- 1553
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1554
								}) -- 1552
							end -- 1550
						end -- 1548
						if not isInEntry then -- 1555
							SameLine() -- 1556
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1557
							local currentIndex = nil -- 1558
							for i, entry in ipairs(allEntries) do -- 1559
								if currentEntry == entry then -- 1560
									currentIndex = i -- 1561
								end -- 1560
							end -- 1559
							if currentIndex then -- 1562
								if currentIndex > 1 then -- 1563
									SameLine() -- 1564
									if Button("<<", Vec2(30, 30)) then -- 1565
										allClear() -- 1566
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1567
									end -- 1565
								end -- 1563
								if currentIndex < #allEntries then -- 1568
									SameLine() -- 1569
									if Button(">>", Vec2(30, 30)) then -- 1570
										allClear() -- 1571
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1572
									end -- 1570
								end -- 1568
							end -- 1562
							SameLine() -- 1573
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1574
								reloadCurrentEntry() -- 1575
							end -- 1574
							if back then -- 1576
								allClear() -- 1577
								isInEntry = true -- 1578
								currentEntry = nil -- 1579
							end -- 1576
						end -- 1555
					end) -- 1534
				end) -- 1533
			end) -- 1532
		end -- 1529
		if isInEntry then -- 1581
			local showURL = true -- 1582
			local webIDEWidth -- 1583
			do -- 1583
				local base -- 1584
				if updateState.available then -- 1584
					base = 460 -- 1584
				else -- 1584
					base = 360 -- 1584
				end -- 1584
				local extra = 35 -- 1585
				webIDEWidth = base + extra -- 1586
			end -- 1583
			if width < webIDEWidth then -- 1587
				showURL = false -- 1587
			end -- 1587
			SetNextWindowBgAlpha(0.0) -- 1588
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1589
			Begin("Web IDE", displayWindowFlags, function() -- 1590
				local pending = AuthSession.getPending() -- 1591
				if pending and os.time() >= pending.expiresAt then -- 1592
					pending = nil -- 1592
				end -- 1592
				local hovered = false -- 1593
				if not pending and showURL then -- 1594
					do -- 1595
						local url -- 1595
						if webStatus ~= nil then -- 1595
							url = webStatus.url -- 1595
						end -- 1595
						if url then -- 1595
							if isDesktop and not config.fullScreen then -- 1596
								if urlClicked then -- 1597
									BeginDisabled(function() -- 1598
										return Button(url) -- 1598
									end) -- 1598
								elseif Button(url) then -- 1599
									urlClicked = once(function() -- 1600
										return sleep(5) -- 1600
									end) -- 1600
									App:openURL("http://localhost:8866") -- 1601
								end -- 1597
							else -- 1603
								TextColored(descColor, url) -- 1603
							end -- 1596
						else -- 1605
							TextColored(descColor, zh and '不可用' or 'not available') -- 1605
						end -- 1595
					end -- 1595
					hovered = IsItemHovered() -- 1606
				else -- 1608
					TextColored(descColor, "(?)") -- 1608
					hovered = IsItemHovered() -- 1609
				end -- 1594
				SameLine() -- 1610
				local themeColor = App.themeColor -- 1611
				if pending then -- 1612
					if not pending.approved then -- 1613
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1614
						local ttl = pending.ttl or 1 -- 1615
						PushStyleColor("Text", themeColor, function() -- 1616
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1617
							hovered = hovered or IsItemHovered() -- 1618
						end) -- 1616
						SameLine() -- 1619
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1620
							AuthSession.approvePending(pending.sessionId) -- 1621
						end -- 1620
						if hovered then -- 1622
							return BeginTooltip(function() -- 1623
								return PushTextWrapPos(280, function() -- 1624
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1625
								end) -- 1624
							end) -- 1623
						end -- 1622
					end -- 1613
				else -- 1627
					PushStyleColor("Text", themeColor, function() -- 1627
						local code = getAuthCode() -- 1628
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1629
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1630
						hovered = hovered or IsItemHovered() -- 1631
					end) -- 1627
					if hovered then -- 1632
						return BeginTooltip(function() -- 1633
							return PushTextWrapPos(280, function() -- 1634
								local url -- 1635
								if webStatus ~= nil then -- 1635
									url = webStatus.url -- 1635
								end -- 1635
								if url then -- 1635
									local address -- 1636
									if showURL then -- 1636
										address = "Web IDE" -- 1636
									else -- 1636
										address = url -- 1636
									end -- 1636
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1637
								else -- 1639
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1639
								end -- 1635
							end) -- 1634
						end) -- 1633
					end -- 1632
				end -- 1612
			end) -- 1590
		end -- 1581
		if not isInEntry then -- 1640
			SetNextWindowSize(Vec2(50, 50)) -- 1641
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1642
			PushStyleColor("WindowBg", transparant, function() -- 1643
				return Begin("Show", displayWindowFlags, function() -- 1643
					if width >= 370 then -- 1644
						local changed -- 1645
						changed, showFooter = Checkbox("##dev", showFooter) -- 1645
						if changed then -- 1645
							config.showFooter = showFooter -- 1646
						end -- 1645
					end -- 1644
				end) -- 1643
			end) -- 1643
		end -- 1640
		if isInEntry or showFooter then -- 1648
			if showStats then -- 1649
				PushStyleVar("WindowRounding", 0, function() -- 1650
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1651
					SetNextWindowSize(Vec2(0, height - 50)) -- 1652
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1653
					config.showStats = showStats -- 1654
				end) -- 1650
			end -- 1649
			if showConsole then -- 1655
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1656
				return PushStyleVar("WindowRounding", 6, function() -- 1657
					return ShowConsole() -- 1658
				end) -- 1657
			end -- 1655
		end -- 1648
	end) -- 1448
end -- 1436
do -- 1661
	local MaxWidth <const> = 960 -- 1662
	local checkIdle -- 1667
	if (function() -- 1667
		local _val_0 = App.platform -- 1667
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1667
	end)() then -- 1667
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1668
		checkIdle = function() -- 1669
			local now = App.runningTime -- 1670
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1671
			local pending = AuthSession.getPending() -- 1672
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1673
				lastInput = now -- 1677
			end -- 1673
			lastPos, lastScroll = pos, scroll -- 1678
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1679
				return emit("AppWebIDEIdle") -- 1680
			end -- 1679
		end -- 1669
	end -- 1667
	local toolOpen = false -- 1682
	local filterText = nil -- 1683
	allEntries.anyEntryMatched = false -- 1684
	allEntries.match = function(name) -- 1685
		local res = not filterText or name:lower():match(filterText) -- 1686
		if res then -- 1687
			allEntries.anyEntryMatched = true -- 1687
		end -- 1687
		return res -- 1688
	end -- 1685
	allEntries.thinSep = function() -- 1690
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1690
			return ImGui.SeparatorText("") -- 1690
		end) -- 1690
	end -- 1690
	entryWindow = threadLoop(function() -- 1692
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1693
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1694
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1695
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1696
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1697
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1698
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1699
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1700
		local connected = syncWebIDEControl() -- 1701
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1703
			if not allEntries.pendingPackagePath then -- 1704
				local path = App:takeReceivedFile() -- 1705
				if path ~= "" then -- 1706
					allEntries.pendingPackagePath = path -- 1706
				end -- 1706
			end -- 1704
			if allEntries.pendingPackagePath then -- 1707
				allEntries.mobileControl.pendingUIMode = true -- 1707
			end -- 1707
		end -- 1703
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1709
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1710
			allEntries.mobileControl.pendingUIMode = nil -- 1711
			applyUIMode(nextMode) -- 1712
		end -- 1709
		if mobileMode and not connected then -- 1713
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1714
				local _list_0 = getMobileFeedEntries() -- 1715
				for _index_0 = 1, #_list_0 do -- 1715
					local entry = _list_0[_index_0] -- 1715
					if entry.fileName == allEntries.importFocusedFile then -- 1716
						feedHost:emit("RestoreFeedEntry", entry) -- 1717
						allEntries.importReveal = false -- 1718
						break -- 1719
					end -- 1716
				end -- 1715
			end -- 1714
			if isInEntry and not feedHost then -- 1720
				applyUIMode(true) -- 1720
			end -- 1720
			return -- 1721
		end -- 1713
		if App.fpsLimited ~= config.fpsLimited then -- 1722
			config.fpsLimited = App.fpsLimited -- 1723
		end -- 1722
		if App.targetFPS ~= config.targetFPS then -- 1724
			config.targetFPS = App.targetFPS -- 1725
		end -- 1724
		if View.vsync ~= config.vsync then -- 1726
			config.vsync = View.vsync -- 1727
		end -- 1726
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1728
			config.fixedFPS = Director.scheduler.fixedFPS -- 1729
		end -- 1728
		if Director.profilerSending ~= config.webProfiler then -- 1730
			config.webProfiler = Director.profilerSending -- 1731
		end -- 1730
		if urlClicked then -- 1732
			local _, result = coroutine.resume(urlClicked) -- 1733
			if result then -- 1734
				coroutine.close(urlClicked) -- 1735
				urlClicked = nil -- 1736
			end -- 1734
		end -- 1732
		if not isInEntry then -- 1737
			return -- 1737
		end -- 1737
		local zh = useChinese -- 1738
		local themeColor = App.themeColor -- 1739
		if connected then -- 1740
			if checkIdle then -- 1741
				emit("AppWebIDEIdle") -- 1741
			end -- 1741
			local width, height -- 1742
			do -- 1742
				local _obj_0 = App.visualSize -- 1742
				width, height = _obj_0.width, _obj_0.height -- 1742
			end -- 1742
			SetNextWindowBgAlpha(0.5) -- 1743
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1744
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1745
				Separator() -- 1746
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1747
				if iconTex then -- 1748
					Image(icon, Vec2(24, 24)) -- 1749
					SameLine() -- 1750
				end -- 1748
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1751
				TextColored(descColor, slogon) -- 1752
				return Separator() -- 1753
			end) -- 1745
			return -- 1754
		end -- 1740
		if not showEntry then -- 1755
			return -- 1755
		end -- 1755
		local fullWidth, height -- 1756
		do -- 1756
			local _obj_0 = App.visualSize -- 1756
			fullWidth, height = _obj_0.width, _obj_0.height -- 1756
		end -- 1756
		local width = math.min(MaxWidth, fullWidth) -- 1757
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1758
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1759
		SetNextWindowPos(Vec2.zero) -- 1760
		SetNextWindowBgAlpha(0) -- 1761
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1762
		do -- 1763
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1764
				return Begin("Dora Dev", windowFlags, function() -- 1765
					Dummy(Vec2(fullWidth - 20, 0)) -- 1766
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1767
					SameLine() -- 1768
					if Button(zh and "Go 模式" or "Go Mode") then -- 1769
						setUIMode("mobile") -- 1770
					end -- 1769
					if fullWidth >= 540 then -- 1771
						SameLine() -- 1772
						Dummy(Vec2(fullWidth - 540, 0)) -- 1773
						SameLine() -- 1774
						SetNextItemWidth(zh and -95 or -140) -- 1775
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1776
							"AutoSelectAll" -- 1776
						}) then -- 1776
							config.filter = filterBuf.text -- 1777
							allEntries.importFocusedFile = nil -- 1778
							allEntries.importReveal = false -- 1779
						end -- 1776
						SameLine() -- 1780
						if Button(zh and '下载' or 'Download') then -- 1781
							ImGui.OpenPopup("project-download") -- 1781
						end -- 1781
						ImGui.BeginPopup("project-download", function() -- 1782
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1783
								emit("RepositoryImport", nil) -- 1784
							end -- 1783
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1785
								allClear() -- 1786
								return enterDemoEntry({ -- 1788
									entryName = "ResourceDownloader", -- 1788
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1789
								}) -- 1787
							end -- 1785
						end) -- 1782
					end -- 1771
					return Separator() -- 1790
				end) -- 1765
			end) -- 1764
		end -- 1763
		allEntries.anyEntryMatched = false -- 1792
		SetNextWindowPos(Vec2(0, 50)) -- 1793
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1794
		local scrollbarSize <const> = 25 -- 1796
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1797
		do -- 1798
			return PushStyleColor("WindowBg", transparant, function() -- 1799
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1800
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1801
						return PushStyleVar("Alpha", 1, function() -- 1802
							return Begin("Content", windowFlags, function() -- 1803
								local DemoViewWidth <const> = 220 -- 1804
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1805
								if filterText then -- 1806
									filterText = filterText:lower() -- 1806
								end -- 1806
								if App.platform == "Emscripten" then -- 1807
									Dora.globals.webProjects.draw(zh, themeColor) -- 1808
									allEntries.anyEntryMatched = true -- 1809
								end -- 1807
								if #gamesInDev > 0 then -- 1810
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1811
									Columns(columns, false) -- 1812
									local realViewWidth = GetColumnWidth() - 50 -- 1813
									for _index_0 = 1, #gamesInDev do -- 1814
										local game = gamesInDev[_index_0] -- 1814
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1815
										local displayName = getEntryTitle(game) -- 1823
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1824
											allEntries.anyEntryMatched = true -- 1825
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1826
											SameLine() -- 1827
											if allEntries.importFocusedFile == fileName then -- 1828
												PushStyleColor("Text", themeColor, function() -- 1829
													return TextWrapped(displayName) -- 1829
												end) -- 1829
											else -- 1831
												TextWrapped(displayName) -- 1831
											end -- 1828
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1832
												ImGui.SetScrollHereY(0.5) -- 1833
												allEntries.importReveal = false -- 1834
											end -- 1832
											if columns > 1 then -- 1835
												if bannerFile and bannerTex then -- 1836
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1837
													local displayWidth <const> = realViewWidth -- 1838
													texHeight = displayWidth * texHeight / texWidth -- 1839
													texWidth = displayWidth -- 1840
													Dummy(Vec2.zero) -- 1841
													SameLine() -- 1842
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1843
												end -- 1836
											else -- 1845
												if bannerFile and bannerTex then -- 1845
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1846
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1847
													local sizing = 0.8 -- 1848
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1849
													texWidth = displayWidth * sizing -- 1850
													if texWidth > 500 then -- 1851
														sizing = 0.6 -- 1852
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1853
														texWidth = displayWidth * sizing -- 1854
													end -- 1851
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1855
													Dummy(Vec2(padding, 0)) -- 1856
													SameLine() -- 1857
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1858
												end -- 1845
											end -- 1835
											if game.needsBuild then -- 1859
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1860
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1861
												enterDemoEntry(game) -- 1862
											end -- 1859
											if #tests == 0 and #examples == 0 then -- 1863
												allEntries.thinSep() -- 1864
											end -- 1863
											NextColumn() -- 1865
										end -- 1824
										local showSep = false -- 1866
										if #examples > 0 then -- 1867
											local showExample = false -- 1868
											for _index_1 = 1, #examples do -- 1869
												local _des_0 = examples[_index_1] -- 1869
												local entryName = _des_0.entryName -- 1869
												if allEntries.match(entryName) then -- 1870
													showExample = true -- 1870
													break -- 1870
												end -- 1870
											end -- 1869
											if showExample then -- 1871
												showSep = true -- 1872
												Columns(1, false) -- 1873
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1874
												SameLine() -- 1875
												local opened -- 1876
												if (filterText ~= nil) then -- 1876
													opened = showExample -- 1876
												else -- 1876
													opened = false -- 1876
												end -- 1876
												if game.exampleOpen == nil then -- 1877
													game.exampleOpen = opened -- 1877
												end -- 1877
												SetNextItemOpen(game.exampleOpen) -- 1878
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1879
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1880
														Columns(maxColumns, false) -- 1881
														for _index_1 = 1, #examples do -- 1882
															local example = examples[_index_1] -- 1882
															local entryName = example.entryName -- 1883
															if not allEntries.match(entryName) then -- 1884
																goto _continue_0 -- 1884
															end -- 1884
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1885
																if Button(entryName, Vec2(-1, 40)) then -- 1886
																	enterDemoEntry(example) -- 1887
																end -- 1886
																return NextColumn() -- 1888
															end) -- 1885
															opened = true -- 1889
															::_continue_0:: -- 1883
														end -- 1882
													end) -- 1880
												end) -- 1879
												game.exampleOpen = opened -- 1890
											end -- 1871
										end -- 1867
										if #tests > 0 then -- 1891
											local showTest = false -- 1892
											for _index_1 = 1, #tests do -- 1893
												local _des_0 = tests[_index_1] -- 1893
												local entryName = _des_0.entryName -- 1893
												if allEntries.match(entryName) then -- 1894
													showTest = true -- 1894
													break -- 1894
												end -- 1894
											end -- 1893
											if showTest then -- 1895
												showSep = true -- 1896
												Columns(1, false) -- 1897
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1898
												SameLine() -- 1899
												local opened -- 1900
												if (filterText ~= nil) then -- 1900
													opened = showTest -- 1900
												else -- 1900
													opened = false -- 1900
												end -- 1900
												if game.testOpen == nil then -- 1901
													game.testOpen = opened -- 1901
												end -- 1901
												SetNextItemOpen(game.testOpen) -- 1902
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1903
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1904
														Columns(maxColumns, false) -- 1905
														for _index_1 = 1, #tests do -- 1906
															local test = tests[_index_1] -- 1906
															local entryName = test.entryName -- 1907
															if not allEntries.match(entryName) then -- 1908
																goto _continue_0 -- 1908
															end -- 1908
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1909
																if Button(entryName, Vec2(-1, 40)) then -- 1910
																	enterDemoEntry(test) -- 1911
																end -- 1910
																return NextColumn() -- 1912
															end) -- 1909
															opened = true -- 1913
															::_continue_0:: -- 1907
														end -- 1906
													end) -- 1904
												end) -- 1903
												game.testOpen = opened -- 1914
											end -- 1895
										end -- 1891
										if showSep then -- 1915
											Columns(1, false) -- 1916
											allEntries.thinSep() -- 1917
											Columns(columns, false) -- 1918
										end -- 1915
									end -- 1814
								end -- 1810
								if #doraTools > 0 then -- 1919
									local showTool = false -- 1920
									for _index_0 = 1, #doraTools do -- 1921
										local tool = doraTools[_index_0] -- 1921
										local displayName = getEntryTitle(tool) -- 1922
										if allEntries.match(displayName) then -- 1923
											showTool = true -- 1923
											break -- 1923
										end -- 1923
									end -- 1921
									if not showTool then -- 1924
										goto endEntry -- 1924
									end -- 1924
									Columns(1, false) -- 1925
									TextColored(themeColor, "Dora SSR:") -- 1926
									SameLine() -- 1927
									Text(zh and "开发支持" or "Development Support") -- 1928
									Separator() -- 1929
									if #doraTools > 0 then -- 1930
										local opened -- 1931
										if (filterText ~= nil) then -- 1931
											opened = showTool -- 1931
										else -- 1931
											opened = false -- 1931
										end -- 1931
										SetNextItemOpen(toolOpen) -- 1932
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1933
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1934
												Columns(maxColumns, false) -- 1935
												for _index_0 = 1, #doraTools do -- 1936
													local tool = doraTools[_index_0] -- 1936
													local displayName = getEntryTitle(tool) -- 1937
													if not allEntries.match(displayName) then -- 1938
														goto _continue_0 -- 1938
													end -- 1938
													if Button(displayName, Vec2(-1, 40)) then -- 1939
														enterDemoEntry(tool) -- 1940
													end -- 1939
													NextColumn() -- 1941
													::_continue_0:: -- 1937
												end -- 1936
												Columns(1, false) -- 1942
												opened = true -- 1943
											end) -- 1934
										end) -- 1933
										toolOpen = opened -- 1944
									end -- 1930
								end -- 1919
								::endEntry:: -- 1945
								if not allEntries.anyEntryMatched then -- 1946
									SetNextWindowBgAlpha(0) -- 1947
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1948
									Begin("Entries Not Found", displayWindowFlags, function() -- 1949
										Separator() -- 1950
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1951
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1952
										return Separator() -- 1953
									end) -- 1949
								end -- 1946
								Columns(1, false) -- 1954
								Dummy(Vec2(100, 80)) -- 1955
								ScrollWhenDraggingOnVoid() -- 1956
								if checkIdle then -- 1957
									return checkIdle() -- 1957
								end -- 1957
							end) -- 1803
						end) -- 1802
					end) -- 1801
				end) -- 1800
			end) -- 1799
		end -- 1798
	end) -- 1692
end -- 1661
if not (App.platform == "Emscripten") then -- 1962
	local sceneModuleCache = moduleCache -- 1963
	moduleCache = { } -- 1964
	webStatus = oldRequire("Script.Dev.WebServer") -- 1965
	moduleCache = sceneModuleCache -- 1966
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1967
		thread(function() -- 1968
			wait(function() -- 1969
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1969
			end) -- 1969
			if App.webIDEEnabled then -- 1970
				return emit("AppWebView", "/ide/show", true) -- 1970
			end -- 1970
		end) -- 1968
	end -- 1967
end -- 1962
local _anon_func_6 = function(saved) -- 1993
	local _val_0 = saved.kind -- 1993
	return "local" == _val_0 or "discover" == _val_0 -- 1993
end -- 1993
local _anon_func_7 = function(saved) -- 1997
	local _val_0 = saved.activeTab -- 1997
	return "local" == _val_0 or "discover" == _val_0 -- 1997
end -- 1997
local _anon_func_8 = function(webStatus) -- 2210
	if webStatus ~= nil then -- 2210
		return webStatus.url -- 2210
	end -- 2210
	return nil -- 2210
end -- 2210
startMobileUI = function() -- 1972
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1973
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1974
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1975
	local getMobileFeedResources -- 1976
	do -- 1976
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1976
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1976
	end -- 1976
	local loadCachedCatalog -- 1977
	do -- 1977
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1977
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1977
	end -- 1977
	local getResourceInstallPath, getInstalledCatalogResource -- 1978
	do -- 1978
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1978
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1978
	end -- 1978
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1979
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1980
	local feedOptions = nil -- 1981
	local mobileLaunchErrors = { } -- 1982
	local withMobileLaunchErrors -- 1983
	withMobileLaunchErrors = function(items) -- 1983
		for _index_0 = 1, #items do -- 1984
			local item = items[_index_0] -- 1984
			item.launchError = mobileLaunchErrors[item.id] -- 1985
		end -- 1984
		return items -- 1986
	end -- 1983
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1987
	local loadRememberedMobileFeedState -- 1988
	loadRememberedMobileFeedState = function() -- 1988
		local raw = rememberedMobileFeedData -- 1989
		if not (type(raw) == "string" and raw ~= "") then -- 1990
			return -- 1990
		end -- 1990
		local ok, saved = pcall(json.decode, raw) -- 1991
		if not (ok and type(saved) == "table") then -- 1992
			return -- 1992
		end -- 1992
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1993
			local state = { -- 1994
				activeTab = saved.kind -- 1994
			} -- 1994
			state[saved.kind] = saved -- 1995
			return state -- 1996
		end -- 1993
		local state = { -- 1997
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1997
		} -- 1997
		local _list_0 = { -- 1998
			"local", -- 1998
			"discover" -- 1998
		} -- 1998
		for _index_0 = 1, #_list_0 do -- 1998
			local kind = _list_0[_index_0] -- 1998
			local entry = saved[kind] -- 1999
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 2000
				state[kind] = entry -- 2000
			end -- 2000
		end -- 1998
		return state -- 2001
	end -- 1988
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 2002
		activeTab = "local" -- 2002
	} -- 2002
	local rememberMobileFeedEntry -- 2003
	rememberMobileFeedEntry = function(entry) -- 2003
		rememberedMobileFeedState.activeTab = entry.kind -- 2004
		rememberedMobileFeedState[entry.kind] = { -- 2006
			id = entry.id, -- 2006
			kind = entry.kind, -- 2007
			workDir = entry.workDir, -- 2008
			fileName = entry.fileName, -- 2009
			filterTags = entry.filterTags -- 2010
		} -- 2005
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2012
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2013
		local data = rememberedMobileFeedData -- 2014
		return thread(function() -- 2015
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2015
				{ -- 2015
					data -- 2015
				} -- 2015
			}) -- 2015
		end) -- 2015
	end -- 2003
	local restartMobileFeed -- 2016
	restartMobileFeed = function(entry) -- 2016
		if feedHost then -- 2017
			feedHost:removeFromParent(true) -- 2017
		end -- 2017
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2018
		local initialEntries = { } -- 2019
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2020
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2021
		feedOptions.initialEntries = initialEntries -- 2022
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2023
	end -- 2016
	local startMobilePlay -- 2024
	startMobilePlay = function(entry, resumeRemix) -- 2024
		if resumeRemix == nil then -- 2024
			resumeRemix = false -- 2024
		end -- 2024
		if HttpServer.wsConnectionCount > 0 then -- 2025
			return -- 2025
		end -- 2025
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2026
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2027
			if resumeRemix and remixHost and remixHost.parent then -- 2028
				remixHost.visible = true -- 2029
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2030
			else -- 2032
				restartMobileFeed(entry) -- 2032
			end -- 2028
			return -- 2033
		end -- 2026
		local originFeed = feedHost -- 2034
		local originRemix = resumeRemix and remixHost or nil -- 2035
		if originRemix then -- 2036
			originRemix.visible = false -- 2037
		else -- 2039
			if remixHost then -- 2039
				remixHost:removeFromParent(true) -- 2039
			end -- 2039
			remixHost = nil -- 2040
		end -- 2036
		mobileLaunchErrors[entry.id] = nil -- 2041
		entry.launchError = nil -- 2042
		local playActive = true -- 2043
		local playHost = nil -- 2044
		local restoreMobileFeed -- 2045
		restoreMobileFeed = function() -- 2045
			if not playActive then -- 2046
				return -- 2046
			end -- 2046
			playActive = false -- 2047
			if playHost and playHost.parent then -- 2049
				playHost:removeFromParent(true) -- 2049
			end -- 2049
			playHost = nil -- 2050
			if not isInEntry then -- 2051
				allClear() -- 2051
			end -- 2051
			isInEntry = true -- 2052
			currentEntry = nil -- 2053
			if originRemix and originRemix.parent and mobileMode then -- 2054
				originRemix.visible = true -- 2055
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2056
			else -- 2058
				return restartMobileFeed(entry) -- 2058
			end -- 2054
		end -- 2045
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2060
			onExit = function() -- 2060
				return restoreMobileFeed() -- 2060
			end, -- 2060
			onRuntimeError = function() -- 2061
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2062
				return restoreMobileFeed() -- 2063
			end -- 2061
		})) -- 2059
		return thread(function() -- 2065
			local launchEntry -- 2069
			if entry.projectKind then -- 2069
				launchEntry = { -- 2070
					fileName = entry.fileName, -- 2070
					workDir = entry.launchDir, -- 2070
					projectKind = entry.projectKind, -- 2070
					needsBuild = entry.needsBuild -- 2070
				} -- 2070
			else -- 2072
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2072
			end -- 2069
			local runId = allEntries.runId + 1 -- 2073
			local success, err = enterEntryAsync(launchEntry) -- 2074
			if not playActive then -- 2075
				return -- 2075
			end -- 2075
			if success and not err then -- 2076
				local transition = oldRequire("Script.Dev.RunTransition") -- 2077
				success, err = transition.waitForFrameAsync({ -- 2078
					getCurrentEntryStatus = getCurrentEntryStatus -- 2078
				}, runId) -- 2078
			end -- 2076
			if not playActive then -- 2079
				return -- 2079
			end -- 2079
			if success and not err then -- 2080
				if originFeed and originFeed.parent then -- 2081
					originFeed.visible = false -- 2081
				end -- 2081
				return -- 2082
			end -- 2080
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2083
			return restoreMobileFeed() -- 2084
		end) -- 2065
	end -- 2024
	feedOptions = { -- 2086
		initialHandheld = config.goHandheld == true, -- 2086
		onHandheldChanged = function(enabled) -- 2087
			feedOptions.initialHandheld = enabled -- 2088
			config.goHandheld = enabled -- 2089
		end, -- 2087
		takeReceivedFile = function() -- 2090
			if allEntries.pendingPackagePath then -- 2091
				local path = allEntries.pendingPackagePath -- 2092
				allEntries.pendingPackagePath = nil -- 2093
				return path -- 2094
			end -- 2091
			return App:takeReceivedFile() -- 2095
		end, -- 2090
		onSwitchMode = function() -- 2096
			if HttpServer.wsConnectionCount == 0 then -- 2096
				allEntries.mobileControl.pendingUIMode = false -- 2096
			end -- 2096
		end, -- 2096
		onShutdown = shutdownEngine, -- 2097
		deleteProject = function(entry) -- 2098
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2099
				return false -- 2099
			end -- 2099
			for _index_0 = 1, #gamesInDev do -- 2101
				local game = gamesInDev[_index_0] -- 2101
				local path = game.projectPath -- 2102
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2103
					goto _continue_0 -- 2103
				end -- 2103
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2104
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2105
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2106
					return false -- 2106
				end -- 2106
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2107
					return false -- 2107
				end -- 2107
				local trash = Path(Content.writablePath, ".trash") -- 2108
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2110
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2111
					return false -- 2111
				end -- 2111
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2112
					return false -- 2112
				end -- 2112
				if Content:exist(target) then -- 2113
					return false -- 2113
				end -- 2113
				if not Content:move(path, target) then -- 2114
					return false -- 2114
				end -- 2114
				updateEntries() -- 2115
				do -- 2116
					return true -- 2116
				end -- 2116
				::_continue_0:: -- 2102
			end -- 2101
			return false -- 2117
		end, -- 2098
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2118
		getLocalEntries = function(importedProjectPath) -- 2119
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2120
			feedOptions.dirtyProjectPath = nil -- 2121
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2122
			local cached = loadCachedCatalog(true) -- 2123
			if cached.success and cached.snapshot then -- 2124
				for _index_0 = 1, #items do -- 2125
					local entry = items[_index_0] -- 2125
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2126
					if resource then -- 2127
						entry.resource = resource -- 2128
						entry.bannerFile = resource.bannerPath or entry.bannerFile -- 2129
						entry.catalogCommit = cached.snapshot.commit -- 2130
					end -- 2127
				end -- 2125
			end -- 2124
			return items -- 2131
		end, -- 2119
		syncDiscover = function(onProgress, onDone, force) -- 2132
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2132
		end, -- 2132
		getDefaultTag = function() -- 2133
			return feedOptions.defaultTag -- 2133
		end, -- 2133
		getDiscoverEntries = function() -- 2134
			local cached = loadCachedCatalog(true) -- 2135
			if not (cached.success and cached.snapshot) then -- 2136
				return { } -- 2136
			end -- 2136
			feedOptions.defaultTag = cached.snapshot.catalog.defaultTag -- 2137
			local download = Path(Content.writablePath, "Download") -- 2138
			local installedIds = { } -- 2139
			if Content:isdir(download) then -- 2140
				local _list_0 = Content:getDirs(download) -- 2141
				for _index_0 = 1, #_list_0 do -- 2141
					local id = _list_0[_index_0] -- 2141
					installedIds[id] = true -- 2142
				end -- 2141
			end -- 2140
			local items = { } -- 2143
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2144
			for _index_0 = 1, #_list_0 do -- 2144
				local resource = _list_0[_index_0] -- 2144
				local installed = installedIds[resource.id] and lifecycle.isMobileResourceReady(resource) or false -- 2145
				local installPath = installed and getResourceInstallPath(resource.id) -- 2146
				local first = resource.entrypoints[1] -- 2147
				local importOnly = first and not resource.runnable and Path:getFilename(first.path) == "project.godot" -- 2148
				items[#items + 1] = { -- 2150
					id = resource.id, -- 2150
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2151
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2152
					kind = "discover", -- 2153
					bannerFile = resource.bannerPath, -- 2154
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2155
					sourceUrl = resource.versions[1].sources[1].url, -- 2156
					workDir = installed and installPath or nil, -- 2157
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, first.path) or nil, -- 2158
					installed = installed, -- 2159
					importOnly = importOnly, -- 2160
					tags = resource.tags, -- 2161
					resource = resource, -- 2162
					catalogCommit = cached.snapshot.commit, -- 2163
					launchError = mobileLaunchErrors[resource.id] -- 2164
				} -- 2149
			end -- 2144
			return items -- 2166
		end, -- 2134
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2167
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2168
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2169
			end), repairIncomplete, isCanceled) -- 2168
		end, -- 2167
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2171
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2172
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2173
			end), isCanceled) -- 2172
		end, -- 2171
		createProject = function(name, language) -- 2175
			local result = projectCreate.createMobileProject(name, language) -- 2176
			if not result.success then -- 2177
				return result -- 2177
			end -- 2177
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2178
			for _index_0 = 1, #_list_0 do -- 2178
				local entry = _list_0[_index_0] -- 2178
				if entry.workDir == result.workDir then -- 2179
					return { -- 2180
						success = true, -- 2180
						entry = entry -- 2180
					} -- 2180
				end -- 2179
			end -- 2178
			return { -- 2181
				success = false, -- 2181
				error = "created-project-not-found" -- 2181
			} -- 2181
		end, -- 2175
		onPlay = function(entry) -- 2182
			return startMobilePlay(entry) -- 2182
		end, -- 2182
		onRemix = function(entry, createProject) -- 2183
			if HttpServer.wsConnectionCount > 0 then -- 2184
				return -- 2184
			end -- 2184
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2185
			local originFeed = feedHost -- 2186
			feedHost.visible = false -- 2187
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2189
				entry = entry, -- 2189
				createProject = createProject, -- 2190
				onProjectChanged = function(current) -- 2191
					feedOptions.dirtyProjectPath = current.workDir -- 2191
				end, -- 2191
				onBack = function() -- 2192
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2193
						if entry.workDir then -- 2194
							originFeed:emit("RestoreFeedEntry", entry) -- 2194
						end -- 2194
						originFeed.visible = true -- 2195
					end -- 2193
				end, -- 2192
				onPlay = function(current) -- 2196
					return startMobilePlay(current, true) -- 2196
				end -- 2196
			})) -- 2188
		end -- 2183
	} -- 2085
	if not (App.platform == "Emscripten") then -- 2199
		feedOptions.onOpenWebIDE = function() -- 2200
			if HttpServer.wsConnectionCount > 0 then -- 2201
				return -- 2201
			end -- 2201
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2202
			return trackMobileHost(panel.startMobileWebIDE({ -- 2204
				getState = function() -- 2204
					local code = getAuthCode() -- 2205
					local now = os.time() -- 2206
					local pending = AuthSession.getPending() -- 2207
					if pending and now >= pending.expiresAt then -- 2208
						pending = nil -- 2208
					end -- 2208
					return { -- 2210
						url = _anon_func_8(webStatus), -- 2210
						pin = code, -- 2211
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2212
						pending = pending -- 2213
					} -- 2209
				end, -- 2204
				approve = AuthSession.approvePending -- 2215
			})) -- 2203
		end -- 2200
	end -- 2199
	return restartMobileFeed() -- 2217
end -- 1972
if mobileMode then -- 2219
	applyUIMode(true) -- 2219
end -- 2219
return _module_0 -- 1
