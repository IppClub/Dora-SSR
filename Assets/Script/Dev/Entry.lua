-- [yue]: Script\Dev\Entry.yue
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
local Keyboard <const> = Keyboard -- 11
local assert <const> = assert -- 11
local xpcall <const> = xpcall -- 11
local error <const> = error -- 11
local dofile <const> = dofile -- 11
local debug <const> = debug -- 11
local AlignNode <const> = AlignNode -- 11
local Label <const> = Label -- 11
local ImGui <const> = ImGui -- 11
local ipairs <const> = ipairs -- 11
local setmetatable <const> = setmetatable -- 11
local threadLoop <const> = threadLoop -- 11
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
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "windowsRenderer", "godotRenderingMethod", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "webIDELeftTab", "webIDERecentProjects", "workbenchOrder", "showPreview", "mobileFeed", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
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
	Director:cleanup() -- 801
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
local finishTool -- 925
finishTool = function() -- 925
	local runId = allEntries.runId -- 926
	return Director.systemScheduler:schedule(once(function() -- 927
		if not (currentEntry and runId == allEntries.runId) then -- 928
			return -- 928
		end -- 928
		local restore = currentEntry.toolReturnTarget == "editor" -- 929
		stop() -- 930
		if restore then -- 931
			return emit("AppWebView", "/ide/show", true) -- 931
		end -- 931
	end)) -- 927
end -- 925
_module_0["finishTool"] = finishTool -- 925
local getCurrentEntryStatus -- 933
getCurrentEntryStatus = function() -- 933
	local entry = currentEntry -- 934
	if not (entry and not isInEntry) then -- 935
		return { -- 935
			success = true, -- 935
			running = false, -- 935
			runId = allEntries.runId -- 935
		} -- 935
	end -- 935
	local status = { -- 937
		success = true, -- 937
		running = true, -- 938
		kind = entry.runKind or "file", -- 939
		runId = allEntries.runId, -- 940
		entryName = entry.entryName, -- 941
		fileName = entry.fileName -- 942
	} -- 936
	if entry.workDir then -- 943
		status.workDir = entry.workDir -- 943
	end -- 943
	if entry.projectRoot then -- 944
		status.projectRoot = entry.projectRoot -- 944
	end -- 944
	if entry.returnToEditor then -- 945
		status.returnToEditor = true -- 945
	end -- 945
	return status -- 946
end -- 933
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 933
local _anon_func_1 = function(_with_0) -- 1013
	local _val_0 = App.platform -- 1013
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 1013
end -- 1013
setupEventHandlers = function() -- 948
	local _with_0 = Director.postNode -- 949
	if windowsRenderer then -- 950
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 951
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 952
				return -- 952
			end -- 952
			config.windowsRenderer = backend -- 953
			config.godotRenderingMethod = method -- 954
			GodotNode.renderingMethod = method -- 955
		end) -- 951
	end -- 950
	if App.platform == "Windows" then -- 956
		_with_0:gslot("AppURLHandlerState", function(state) -- 957
			allEntries.urlHandlerState = state -- 958
			if state == "missing" then -- 959
				return emit("AppURLHandler", "register") -- 959
			end -- 959
		end) -- 957
		emit("AppURLHandler", "query") -- 960
	end -- 956
	_with_0:onAppEvent(function(eventType) -- 961
		if "Quit" == eventType then -- 962
			quit = true -- 963
			allClear() -- 964
			return clearTempFiles() -- 965
		elseif "Shutdown" == eventType then -- 966
			return stop() -- 967
		end -- 961
	end) -- 961
	_with_0:onAppChange(function(settingName) -- 968
		if "Theme" == settingName then -- 969
			config.themeColor = App.themeColor:toARGB() -- 970
		elseif "Locale" == settingName then -- 971
			config.locale = App.locale -- 972
			updateLocale() -- 973
			return teal.clear(true) -- 974
		elseif "FullScreen" == settingName then -- 975
			if isDesktop and isInEntry then -- 977
				config.fullScreen = App.fullScreen -- 977
			end -- 977
		elseif "Size" == settingName or "Position" == settingName then -- 978
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 979
				if "Position" == settingName then -- 981
					local _obj_0 = App.winPosition -- 981
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 981
				elseif "Size" == settingName then -- 982
					local _obj_0 = App.winSize -- 983
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 983
				end -- 980
			end -- 979
		end -- 968
	end) -- 968
	_with_0:onAppWS(function(event) -- 984
		if event.type == "Close" then -- 985
			if HttpServer.wsConnectionCount == 0 then -- 986
				updateEntries() -- 987
			end -- 986
			return -- 988
		end -- 985
		if not (event.type == "Receive") then -- 989
			return -- 989
		end -- 989
		local data = json.decode(event.msg) -- 990
		if not data then -- 991
			return -- 991
		end -- 991
		local _exp_0 = data.name -- 992
		if "SearchFiles" == _exp_0 then -- 993
			return handleSearchFiles(data) -- 994
		elseif "SearchFilesStop" == _exp_0 then -- 995
			if data.id == nil or data.id == activeSearchId then -- 996
				activeSearchId = 0 -- 997
			end -- 996
		end -- 992
	end) -- 984
	_with_0:slot("UpdateEntries", function() -- 998
		return updateEntries() -- 998
	end) -- 998
	_with_0:gslot("RepositoryImport", function(repository) -- 999
		return Director.systemScheduler:schedule(once(function() -- 1000
			local target -- 1001
			if currentEntry and currentEntry.entryName == "RepositoryImporter" then -- 1001
				target = currentEntry.toolReturnTarget -- 1002
			elseif oldRequire("Dev.ImportIDE").getNativeState() == "visible" then -- 1003
				target = "editor" -- 1004
			else -- 1006
				target = "workbench" -- 1006
			end -- 1001
			if mobileMode then -- 1009
				clearMobileUI() -- 1009
			end -- 1009
			allClear() -- 1010
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 1013
				emit("AppWebView", "/ide/hide", false) -- 1013
			end -- 1013
			return enterEntryAsync({ -- 1015
				entryName = "RepositoryImporter", -- 1015
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1016
				runKind = "tool", -- 1017
				toolReturnTarget = target, -- 1018
				argument = repository -- 1019
			}) -- 1014
		end)) -- 1000
	end) -- 999
	_with_0:gslot("RepositoryImported", function() -- 1021
		return updateEntries() -- 1021
	end) -- 1021
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1022
		return Director.systemScheduler:schedule(once(function() -- 1023
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1024
				return -- 1024
			end -- 1024
			local project -- 1025
			if file then -- 1025
				project = Director:findProjectEntry(file, false, true) -- 1025
			end -- 1025
			if root then -- 1026
				project = project or Director:findProjectEntry(root, true, true) -- 1026
			end -- 1026
			if project and project.needsBuild then -- 1027
				project = Director:findProjectEntry(project.root, false) -- 1028
				if not (project and project.kind == "dora") then -- 1029
					project = nil -- 1029
				end -- 1029
			end -- 1027
			if not project then -- 1030
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1030
			end -- 1030
			allClear() -- 1031
			return thread(function() -- 1032
				return enterEntryAsync({ -- 1032
					entryName = Path:getName(project.root), -- 1032
					fileName = project.file, -- 1032
					workDir = project.root, -- 1032
					projectRoot = project.root, -- 1032
					projectKind = project.kind, -- 1032
					runKind = "project" -- 1032
				}) -- 1032
			end) -- 1032
		end)) -- 1023
	end) -- 1022
	_with_0:gslot("RepositoryImportDone", finishTool) -- 1033
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1034
		return Director.systemScheduler:schedule(once(function() -- 1035
			stop() -- 1036
			updateEntries() -- 1037
			local project = Director:findProjectEntry(root or file, true, true) -- 1038
			allEntries.importFocusedFile = project and project.file or file -- 1039
			allEntries.importReveal = true -- 1040
		end)) -- 1035
	end) -- 1034
	return _with_0 -- 949
end -- 948
setupEventHandlers() -- 1043
clearTempFiles() -- 1044
local downloadFile -- 1046
downloadFile = function(url, target) -- 1046
	return Director.systemScheduler:schedule(once(function() -- 1046
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1047
			if quit then -- 1048
				return true -- 1048
			end -- 1048
			emit("AppWS", "Send", json.encode({ -- 1050
				name = "Download", -- 1050
				url = url, -- 1050
				status = "downloading", -- 1050
				progress = current / total -- 1051
			})) -- 1049
			return false -- 1047
		end) -- 1047
		return emit("AppWS", "Send", json.encode(success and { -- 1054
			name = "Download", -- 1054
			url = url, -- 1054
			status = "completed", -- 1054
			progress = 1.0 -- 1055
		} or { -- 1057
			name = "Download", -- 1057
			url = url, -- 1057
			status = "failed", -- 1057
			progress = 0.0 -- 1058
		})) -- 1053
	end)) -- 1046
end -- 1046
_module_0["downloadFile"] = downloadFile -- 1046
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1136
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1136
	label.alignment = "Left" -- 1137
	label.textWidth = width - fontSize -- 1138
	label.text = err -- 1139
	return label -- 1136
end -- 1136
enterEntryAsync = function(entry) -- 1061
	if not entry.toolReturnTarget and entry.runKind == "file" and App.webIDEEnabled then -- 1063
		local _list_0 = allEntries.builtinTools -- 1064
		for _index_0 = 1, #_list_0 do -- 1064
			local tool = _list_0[_index_0] -- 1064
			if not (tool.fileName == entry.fileName) then -- 1065
				goto _continue_0 -- 1065
			end -- 1065
			if tool.entryName == "RepositoryImporter" then -- 1066
				entry.toolReturnTarget = oldRequire("Dev.ImportIDE").getNativeState() == "visible" and "editor" or "workbench" -- 1067
			elseif tool.entryName ~= "ResourceDownloader" and HttpServer.wsConnectionCount > 0 then -- 1068
				entry.toolReturnTarget = "editor" -- 1069
			end -- 1066
			break -- 1070
			::_continue_0:: -- 1065
		end -- 1064
	end -- 1063
	allEntries.runId = allEntries.runId + 1 -- 1071
	local launchRunId = allEntries.runId -- 1072
	isInEntry = false -- 1073
	App.idled = false -- 1074
	emit(Profiler.EventName, "ClearLoader") -- 1075
	currentEntry = entry -- 1076
	if allEntries.nativeHome and entry.runKind == "project" and not entry.returnToEditor then -- 1077
		allEntries.starting = false -- 1078
		if App.webIDEEnabled and not entry.returnToWorkbench then -- 1079
			emit("AppWebView", "/ide/hide", false) -- 1079
		end -- 1079
		Director.postNode:onKeyDown(function(key) -- 1081
			if key == "Q" and (Keyboard:isKeyPressed("LCtrl") or Keyboard:isKeyPressed("RCtrl")) then -- 1082
				entry.stopRequested = true -- 1083
			end -- 1082
		end) -- 1081
	end -- 1077
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1084
	sleep() -- 1085
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1086
		return false, "superseded" -- 1086
	end -- 1086
	local success, failure = xpcall(function() -- 1087
		if workDir == nil then -- 1088
			workDir = entry.projectPath or Path:getPath(file) -- 1088
		end -- 1088
		if entry.needsBuild then -- 1089
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1090
			file, workDir, kind = project.file, project.root, project.kind -- 1091
		end -- 1089
		local _list_0 = GetProjectSearchPaths(workDir) -- 1092
		for _index_0 = 1, #_list_0 do -- 1092
			local directory = _list_0[_index_0] -- 1092
			Content:insertSearchPath(1, directory) -- 1093
		end -- 1092
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1094
			local ok, message = Director:runProjectGame(file) -- 1095
			if not ok then -- 1096
				error(message or "Could not start the project.") -- 1096
			end -- 1096
		else -- 1098
			local result -- 1098
			if kind and Path:getExt(file) == "yue" then -- 1098
				result = dofile(file) -- 1099
			else -- 1101
				result = require(file) -- 1101
			end -- 1098
			if "function" == type(result) then -- 1102
				result(entry.argument) -- 1102
			end -- 1102
		end -- 1094
		return nil -- 1103
	end, function(msg) -- 1103
		return debug.traceback(msg) -- 1105
	end) -- 1087
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1106
		return false, "superseded" -- 1106
	end -- 1106
	if not success then -- 1107
		entry.toolReturnTarget = nil -- 1108
		local err = failure -- 1109
		Log("Error", err) -- 1110
		allClear() -- 1111
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1112
		local viewWidth, viewHeight -- 1113
		do -- 1113
			local _obj_0 = View.size -- 1113
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1113
		end -- 1113
		local width, height = viewWidth - 20, viewHeight - 20 -- 1114
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1115
		Director.ui:addChild((function() -- 1116
			local root = AlignNode() -- 1116
			do -- 1117
				local _obj_0 = App.bufferSize -- 1117
				width, height = _obj_0.width, _obj_0.height -- 1117
			end -- 1117
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1118
			root:onAppChange(function(settingName) -- 1119
				if settingName == "Size" then -- 1119
					do -- 1120
						local _obj_0 = App.bufferSize -- 1120
						width, height = _obj_0.width, _obj_0.height -- 1120
					end -- 1120
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1121
				end -- 1119
			end) -- 1119
			root:addChild((function() -- 1122
				local _with_0 = ScrollArea({ -- 1123
					width = width, -- 1123
					height = height, -- 1124
					paddingX = 0, -- 1125
					paddingY = 50, -- 1126
					viewWidth = height, -- 1127
					viewHeight = height -- 1128
				}) -- 1122
				root:onAlignLayout(function(w, h) -- 1130
					_with_0.position = Vec2(w / 2, h / 2) -- 1131
					w = w - 20 -- 1132
					h = h - 20 -- 1133
					_with_0.view.children.first.textWidth = w - fontSize -- 1134
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1135
				end) -- 1130
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1136
				return _with_0 -- 1122
			end)()) -- 1122
			return root -- 1116
		end)()) -- 1116
	end -- 1107
	return success, failure -- 1140
end -- 1061
_module_0["enterEntryAsync"] = enterEntryAsync -- 1061
local enterDemoEntry -- 1142
enterDemoEntry = function(entry) -- 1142
	return thread(function() -- 1142
		return enterEntryAsync(entry) -- 1142
	end) -- 1142
end -- 1142
local reloadCurrentEntry -- 1144
reloadCurrentEntry = function() -- 1144
	if currentEntry then -- 1145
		allClear() -- 1146
		return enterDemoEntry(currentEntry) -- 1147
	end -- 1145
end -- 1144
Director.clearColor = Color(0xff1a1a1a) -- 1149
local descColor = Color(0xffa1a1a1) -- 1150
local extraOperations = (function() -- 1153
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1154
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1155
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1156
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1157
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1158
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1159
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1160
	local backendValues = { -- 1161
		"auto", -- 1161
		"d3d12", -- 1161
		"opengl" -- 1161
	} -- 1161
	local methodValues = { -- 1162
		"auto", -- 1162
		"forward_plus", -- 1162
		"mobile", -- 1162
		"gl_compatibility" -- 1162
	} -- 1162
	local choiceIndex -- 1163
	choiceIndex = function(values, value) -- 1163
		for i, item in ipairs(values) do -- 1164
			if item == value then -- 1165
				return i -- 1165
			end -- 1165
		end -- 1164
		return 1 -- 1166
	end -- 1163
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1167
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1168
	local ossLicenses = nil -- 1169
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1170
	local workspaceState = { -- 1171
		failedSetFolder = false, -- 1171
		copyPathFeedbackUntil = 0 -- 1171
	} -- 1171
	local statusFlags = { -- 1172
		"NoResize", -- 1172
		"NoMove", -- 1172
		"NoCollapse", -- 1172
		"AlwaysAutoResize", -- 1172
		"NoSavedSettings" -- 1172
	} -- 1172
	local workspace -- 1179
	workspace = function(zh) -- 1179
		do -- 1180
			local themeColor = App.themeColor -- 1181
			local writablePath = config.writablePath -- 1182
			SeparatorText(zh and "工作目录" or "Workspace") -- 1183
			PushTextWrapPos(400, function() -- 1184
				return TextColored(themeColor, writablePath) -- 1185
			end) -- 1184
			if not isDesktop then -- 1186
				goto skipSetting -- 1186
			end -- 1186
			if Button(zh and "复制路径" or "Copy Path") then -- 1187
				App:setClipboardText(writablePath) -- 1188
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1189
			end -- 1187
			SameLine() -- 1190
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1191
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1192
					workspaceState.missingWorkspace = nil -- 1193
					if App.platform == "Windows" then -- 1194
						App:openURL(writablePath) -- 1195
					else -- 1197
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1197
							return string.format("%%%02X", char:byte()) -- 1197
						end) -- 1197
						App:openURL("file://" .. encodedPath) -- 1198
					end -- 1194
				else -- 1200
					workspaceState.missingWorkspace = writablePath -- 1200
				end -- 1192
			end -- 1191
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1201
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1202
			end -- 1201
			if workspaceState.missingWorkspace ~= writablePath then -- 1203
				workspaceState.missingWorkspace = nil -- 1203
			end -- 1203
			if workspaceState.missingWorkspace then -- 1204
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1205
			end -- 1204
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1206
			if Button(zh and "改变目录" or "Set Folder") then -- 1207
				chooseWorkspace(function(result) -- 1208
					if result.code == "INVALID_WORKSPACE" then -- 1209
						workspaceState.failedSetFolder = true -- 1209
					end -- 1209
				end) -- 1208
			end -- 1207
			if workspaceState.failedSetFolder then -- 1210
				workspaceState.failedSetFolder = false -- 1211
				OpenPopup(popupName) -- 1212
			end -- 1210
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1213
			BeginPopupModal(popupName, statusFlags, function() -- 1214
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1215
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1216
					return CloseCurrentPopup() -- 1217
				end -- 1216
			end) -- 1214
			SameLine() -- 1218
			if Button(zh and "使用默认" or "Use Default") then -- 1219
				setWorkspace(Content.appPath) -- 1220
			end -- 1219
			Separator() -- 1221
			::skipSetting:: -- 1222
		end -- 1180
	end -- 1179
	local licenses -- 1223
	licenses = function(zh) -- 1223
		if isOSSLicenseExist then -- 1224
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1225
				if not ossLicenses then -- 1226
					local licenseText = Content:load("LICENSES") -- 1227
					if licenseText then -- 1227
						local GSplit -- 1228
						do -- 1228
							local _obj_0 = require("Utils") -- 1228
							GSplit = _obj_0.GSplit -- 1228
						end -- 1228
						ossLicenses = { } -- 1229
						licenseText = licenseText:gsub("\r\n", "\n") -- 1230
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1231
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1232
							if name then -- 1232
								ossLicenses[#ossLicenses + 1] = { -- 1233
									name, -- 1233
									text -- 1233
								} -- 1233
							end -- 1232
						end -- 1231
					end -- 1227
				end -- 1226
				if ossLicenses then -- 1234
					OpenPopup(ossLicensePopup) -- 1234
				end -- 1234
			end -- 1225
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1235
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1236
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1237
			return PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1238
				return BeginPopupModal(ossLicensePopup, true, { -- 1241
					"NoSavedSettings" -- 1241
				}, function() -- 1242
					for _index_0 = 1, #ossLicenses do -- 1243
						local _des_0 = ossLicenses[_index_0] -- 1243
						local firstLine, text = _des_0[1], _des_0[2] -- 1243
						local name, license = firstLine:match("(.+): (.+)") -- 1245
						if name then -- 1245
							TextColored(themeColor, name) -- 1246
							SameLine() -- 1247
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1248
								return TextWrapped(text) -- 1248
							end) -- 1248
						end -- 1245
					end -- 1243
				end) -- 1238
			end) -- 1238
		end -- 1224
	end -- 1223
	return function(section) -- 1251
		local zh = useChinese -- 1252
		if section == "workspace" then -- 1253
			return workspace(zh) -- 1253
		end -- 1253
		if section == "about" then -- 1254
			return licenses(zh) -- 1254
		end -- 1254
		if section == "storage" then -- 1255
			return renderAgentStorage(zh) -- 1255
		end -- 1255
		if isDesktop then -- 1256
			if windowsRenderer then -- 1257
				local _, active, actual = windowsRenderer() -- 1258
				local gl = active:match("^OpenGL") -- 1259
				local needs -- 1260
				needs = function(backend) -- 1260
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1260
				end -- 1260
				local rdSuffix = gl and needs("D3D12") or "" -- 1261
				local glSuffix = gl and "" or needs("OpenGL") -- 1262
				local labels = { -- 1263
					zh and "跟随工程" or "Project", -- 1263
					"Forward+", -- 1263
					"Mobile", -- 1263
					"Compatibility" -- 1263
				} -- 1263
				do -- 1264
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1264
						zh and "自动" or "Auto", -- 1264
						"D3D12", -- 1264
						"OpenGL" -- 1264
					}) -- 1264
					if changed then -- 1264
						config.windowsRenderer = backendValues[index] -- 1265
					end -- 1264
				end -- 1264
				do -- 1266
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1266
						labels[1], -- 1266
						labels[2] .. rdSuffix, -- 1266
						labels[3] .. rdSuffix, -- 1266
						labels[4] .. glSuffix -- 1266
					}) -- 1266
					if changed then -- 1266
						config.godotRenderingMethod = methodValues[index] -- 1267
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1268
					end -- 1266
				end -- 1266
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1269
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1270
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1271
			end -- 1257
			local alwaysOnTop = config.alwaysOnTop -- 1272
			do -- 1273
				local changed -- 1273
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1273
				if changed then -- 1273
					App.alwaysOnTop = alwaysOnTop -- 1274
					config.alwaysOnTop = alwaysOnTop -- 1275
				end -- 1273
			end -- 1273
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1276
			do -- 1277
				local changed -- 1277
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1277
				if changed then -- 1277
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1278
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1279
				end -- 1277
			end -- 1277
			SameLine() -- 1280
			TextColored(descColor, "(?)") -- 1281
			if IsItemHovered() then -- 1282
				BeginTooltip(function() -- 1283
					return PushTextWrapPos(360, function() -- 1284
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1285
					end) -- 1284
				end) -- 1283
			end -- 1282
		end -- 1256
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1300
		do -- 1304
			local changed -- 1304
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1304
			if changed then -- 1304
				config.showPreview = showPreview -- 1305
				updateEntries() -- 1306
				if not showPreview then -- 1307
					thread(function() -- 1308
						collectgarbage() -- 1309
						return Cache:removeUnused("Texture") -- 1310
					end) -- 1308
				end -- 1307
			end -- 1304
		end -- 1304
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1311
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1312
			if changed then -- 1312
				config.webIDEEnabled = webIDEEnabled -- 1313
				App.webIDEEnabled = webIDEEnabled -- 1314
			end -- 1312
		end -- 1311
		workspace(zh) -- 1315
		renderAgentStorage(zh) -- 1316
		licenses(zh) -- 1317
		if not App.debugging then -- 1318
			return -- 1318
		end -- 1318
		return TreeNode(zh and "开发操作" or "Development", function() -- 1319
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1320
				OpenPopup("build") -- 1320
			end -- 1320
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1321
				return BeginPopup("build", function() -- 1321
					if Selectable(zh and "编译" or "Compile") then -- 1322
						doCompile(false) -- 1322
					end -- 1322
					Separator() -- 1323
					if Selectable(zh and "压缩" or "Minify") then -- 1324
						doCompile(true) -- 1324
					end -- 1324
					Separator() -- 1325
					if Selectable(zh and "清理" or "Clean") then -- 1326
						return doClean() -- 1326
					end -- 1326
				end) -- 1321
			end) -- 1321
			if isInEntry then -- 1327
				if waitForWebStart then -- 1328
					BeginDisabled(function() -- 1329
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1329
					end) -- 1329
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1330
					reloadDevEntry() -- 1331
				end -- 1328
			end -- 1327
			do -- 1332
				local changed -- 1332
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1332
				if changed then -- 1332
					View.scale = scaleContent and screenScale or 1 -- 1333
				end -- 1332
			end -- 1332
			do -- 1334
				local changed -- 1334
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1334
				if changed then -- 1334
					config.engineDev = engineDev -- 1335
				end -- 1334
			end -- 1334
			do -- 1336
				local changed -- 1336
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1336
				if changed then -- 1336
					config.webIDETourCompleted = webIDETourCompleted -- 1337
				end -- 1336
			end -- 1336
			if testingThread then -- 1338
				return BeginDisabled(function() -- 1339
					return Button(zh and "开始自动测试" or "Test automatically") -- 1339
				end) -- 1339
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1340
				testingThread = thread(function() -- 1341
					local _ <close> = setmetatable({ }, { -- 1342
						__close = function() -- 1342
							allClear() -- 1343
							testingThread = nil -- 1344
							isInEntry = true -- 1345
							currentEntry = nil -- 1346
							return print("Testing done!") -- 1347
						end -- 1342
					}) -- 1342
					for _, entry in ipairs(allEntries) do -- 1348
						allClear() -- 1349
						print("Start " .. tostring(entry.entryName)) -- 1350
						enterDemoEntry(entry) -- 1351
						sleep(2) -- 1352
						print("Stop " .. tostring(entry.entryName)) -- 1353
					end -- 1348
				end) -- 1341
			end -- 1338
		end) -- 1319
	end -- 1251
end)() -- 1153
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1356
local iconTex = nil -- 1357
Director.systemScheduler:schedule(once(function() -- 1358
	if Cache:loadAsync(icon) then -- 1358
		iconTex = Texture2D(icon) -- 1358
	end -- 1358
end)) -- 1358
local webStatus = nil -- 1360
local urlClicked = nil -- 1361
local authCode = string.format("%06d", math.random(0, 999999)) -- 1363
local authCodeExpiresAt = os.time() + 30.0 -- 1365
local invalidateAuthCode -- 1366
invalidateAuthCode = function() -- 1366
	authCode = string.format("%06d", math.random(0, 999999)) -- 1367
	authCodeExpiresAt = os.time() + 30.0 -- 1368
end -- 1366
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1366
local getAuthCode -- 1369
getAuthCode = function() -- 1369
	if os.time() >= authCodeExpiresAt then -- 1370
		invalidateAuthCode() -- 1370
	end -- 1370
	return authCode -- 1371
end -- 1369
_module_0["getAuthCode"] = getAuthCode -- 1369
local AuthSession -- 1373
do -- 1373
	local pending = nil -- 1374
	local session = nil -- 1375
	AuthSession = { -- 1377
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1377
			pending = { -- 1379
				sessionId = sessionId, -- 1379
				confirmCode = confirmCode, -- 1380
				expiresAt = expiresAt, -- 1381
				ttl = ttl, -- 1382
				approved = false -- 1383
			} -- 1378
		end, -- 1377
		getPending = function() -- 1385
			return pending -- 1385
		end, -- 1385
		approvePending = function(sessionId) -- 1387
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1388
				pending.approved = true -- 1389
				return true -- 1390
			end -- 1388
			return false -- 1391
		end, -- 1387
		clearPending = function() -- 1393
			pending = nil -- 1393
		end, -- 1393
		setSession = function(sessionId, sessionSecret) -- 1395
			session = { -- 1397
				sessionId = sessionId, -- 1397
				sessionSecret = sessionSecret -- 1398
			} -- 1396
		end, -- 1395
		getSession = function() -- 1400
			return session -- 1400
		end -- 1400
	} -- 1376
end -- 1373
_module_0["AuthSession"] = AuthSession -- 1373
local transparant = Color(0x0) -- 1403
local windowFlags = { -- 1404
	"NoTitleBar", -- 1404
	"NoResize", -- 1404
	"NoMove", -- 1404
	"NoCollapse", -- 1404
	"NoSavedSettings", -- 1404
	"NoFocusOnAppearing", -- 1404
	"NoBringToFrontOnFocus" -- 1404
} -- 1404
local statusFlags = { -- 1413
	"NoTitleBar", -- 1413
	"NoResize", -- 1413
	"NoMove", -- 1413
	"NoCollapse", -- 1413
	"AlwaysAutoResize", -- 1413
	"NoSavedSettings" -- 1413
} -- 1413
local displayWindowFlags = { -- 1421
	"NoDecoration", -- 1421
	"NoSavedSettings", -- 1421
	"NoMove", -- 1421
	"NoScrollWithMouse", -- 1421
	"AlwaysAutoResize", -- 1421
	"NoFocusOnAppearing" -- 1421
} -- 1421
local shutdownEngine -- 1429
shutdownEngine = function() -- 1429
	allClear() -- 1430
	App.devMode = false -- 1431
	return App:shutdown() -- 1432
end -- 1429
allEntries.trashProject = function(workDir, fileName) -- 1435
	for _index_0 = 1, #gamesInDev do -- 1437
		local game = gamesInDev[_index_0] -- 1437
		local path = game.projectPath -- 1438
		if not (path == workDir and game.fileName == fileName) then -- 1439
			goto _continue_0 -- 1439
		end -- 1439
		local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1440
		local resolved = Path:resolveWithin(path, Content.writablePath) -- 1441
		if resolved == "" or resolved == root or not Content:isdir(path) then -- 1442
			return false -- 1442
		end -- 1442
		if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1443
			return false -- 1443
		end -- 1443
		local trash = Path(Content.writablePath, ".trash") -- 1444
		local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1446
		if Path:resolveWithin(target, Content.writablePath) == "" then -- 1447
			return false -- 1447
		end -- 1447
		if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1448
			return false -- 1448
		end -- 1448
		if Content:exist(target) then -- 1449
			return false -- 1449
		end -- 1449
		if not Content:move(path, target) then -- 1450
			return false -- 1450
		end -- 1450
		updateEntries() -- 1451
		do -- 1452
			return true -- 1452
		end -- 1452
		::_continue_0:: -- 1438
	end -- 1437
	return false -- 1453
end -- 1435
do -- 1455
	local _val_0 = App.platform -- 1455
	allEntries.nativeHome = "Windows" == _val_0 or "macOS" == _val_0 -- 1455
end -- 1455
local useToolNavigation -- 1456
useToolNavigation = function() -- 1456
	if currentEntry ~= nil then -- 1456
		return currentEntry.toolReturnTarget -- 1456
	end -- 1456
	return nil -- 1456
end -- 1456
_module_0["useToolNavigation"] = useToolNavigation -- 1456
allEntries.starting = allEntries.nativeHome -- 1457
local showWorkbench -- 1458
showWorkbench = function(page) -- 1458
	if not isInEntry then -- 1459
		return { -- 1459
			success = false, -- 1459
			runId = allEntries.runId -- 1459
		} -- 1459
	end -- 1459
	allEntries.editorRequest = nil -- 1460
	allEntries.starting = false -- 1461
	allEntries.homePage = page == "agent" and 4 or 1 -- 1462
	emit("AppWebView", "/ide/hide", true) -- 1463
	return { -- 1464
		success = true -- 1464
	} -- 1464
end -- 1458
_module_0["showWorkbench"] = showWorkbench -- 1458
local _anon_func_3 = function(allEntries) -- 1467
	local _obj_0 = allEntries.editorRequest -- 1467
	if _obj_0 ~= nil then -- 1467
		return _obj_0.id -- 1467
	end -- 1467
	return nil -- 1467
end -- 1467
local workbenchProject -- 1466
workbenchProject = function(ackId) -- 1466
	if ackId and _anon_func_3(allEntries) == ackId then -- 1467
		allEntries.editorRequest = nil -- 1468
	end -- 1467
	return allEntries.editorRequest -- 1469
end -- 1466
_module_0["workbenchProject"] = workbenchProject -- 1466
allEntries.openEditor = function(root, prompt, intent) -- 1471
	allEntries.requestId = (allEntries.requestId or 0) + 1 -- 1472
	allEntries.editorRequest = { -- 1473
		id = allEntries.requestId, -- 1473
		root = root, -- 1473
		prompt = prompt, -- 1473
		intent = intent -- 1473
	} -- 1473
	emit("AppWebView", "/ide/show", true) -- 1474
	return emit("AppWS", "Send", json.encode({ -- 1475
		name = "WorkbenchProject" -- 1475
	})) -- 1475
end -- 1471
local _anon_func_4 = function(tool) -- 1500
	local _tab_0 = { } -- 1500
	local _idx_0 = 1 -- 1500
	for _key_0, _value_0 in pairs(tool) do -- 1500
		if _idx_0 == _key_0 then -- 1500
			_tab_0[#_tab_0 + 1] = _value_0 -- 1500
			_idx_0 = _idx_0 + 1 -- 1500
		else -- 1500
			_tab_0[_key_0] = _value_0 -- 1500
		end -- 1500
	end -- 1500
	_tab_0.toolReturnTarget = tool.builtin and "workbench" or nil -- 1500
	return _tab_0 -- 1500
end -- 1500
if allEntries.nativeHome then -- 1476
	allEntries.workbench = oldRequire("Script.Dev.Workbench")({ -- 1478
		config = config, -- 1478
		flags = windowFlags, -- 1478
		title = getEntryTitle, -- 1479
		code = getAuthCode, -- 1480
		settings = extraOperations, -- 1481
		refresh = updateEntries, -- 1482
		scan = function(root) -- 1483
			return allEntries.scanDir(Path:getPath(root), Path:getFilename(root), true) -- 1483
		end, -- 1483
		trashProject = allEntries.trashProject, -- 1484
		choose = chooseWorkspace, -- 1485
		enter = function(page) -- 1486
			allEntries.starting = false -- 1487
			allEntries.homePage = page -- 1488
		end, -- 1486
		open = allEntries.openEditor, -- 1489
		runProject = function(project) -- 1490
			return enterDemoEntry({ -- 1492
				entryName = Path:getName(project.root), -- 1492
				fileName = project.file, -- 1493
				workDir = project.root, -- 1494
				projectRoot = project.root, -- 1495
				projectKind = project.kind, -- 1496
				runKind = "project", -- 1497
				returnToWorkbench = true -- 1498
			}) -- 1491
		end, -- 1490
		run = function(tool) -- 1500
			return enterDemoEntry(_anon_func_4(tool)) -- 1500
		end, -- 1500
		community = function(launch) -- 1501
			return oldRequire("Script.Tools.ResourceDownloader.View").createCatalog(launch) -- 1501
		end -- 1501
	}) -- 1477
end -- 1476
local _anon_func_5 = function(currentEntry) -- 1530
	if currentEntry ~= nil then -- 1530
		return currentEntry.toolReturnTarget -- 1530
	end -- 1530
	return nil -- 1530
end -- 1530
local _anon_func_6 = function(currentEntry) -- 1531
	if currentEntry ~= nil then -- 1531
		return currentEntry.returnToEditor -- 1531
	end -- 1531
	return nil -- 1531
end -- 1531
local _anon_func_7 = function(currentEntry) -- 1533
	if currentEntry ~= nil then -- 1533
		return currentEntry.runKind -- 1533
	end -- 1533
	return nil -- 1533
end -- 1533
local _anon_func_8 = function(currentEntry) -- 1547
	if currentEntry ~= nil then -- 1547
		return currentEntry.returnToEditor -- 1547
	end -- 1547
	return nil -- 1547
end -- 1547
local _anon_func_9 = function(currentEntry) -- 1547
	if currentEntry ~= nil then -- 1547
		return currentEntry.returnToWorkbench -- 1547
	end -- 1547
	return nil -- 1547
end -- 1547
local _anon_func_10 = function(allEntries, currentIndex) -- 1599
	if currentIndex > 1 then -- 1599
		return allEntries[currentIndex - 1] -- 1600
	else -- 1602
		return allEntries[#allEntries] -- 1602
	end -- 1599
end -- 1599
local _anon_func_11 = function(allEntries, currentIndex) -- 1606
	if currentIndex < #allEntries then -- 1606
		return allEntries[currentIndex + 1] -- 1607
	else -- 1609
		return allEntries[1] -- 1609
	end -- 1606
end -- 1606
local _anon_func_12 = function(allEntries) -- 1649
	local _val_0 = allEntries.urlHandlerState -- 1649
	return "other" == _val_0 or "error" == _val_0 -- 1649
end -- 1649
do -- 1504
	local returnPos = Vec2(10, 10) -- 1505
	local returnSize = Vec2(144, 32) -- 1506
	local dragStart = nil -- 1507
	local gamepadInputWindowFlags = { -- 1508
		"NoDecoration", -- 1508
		"NoSavedSettings", -- 1508
		"NoMove", -- 1508
		"NoScrollbar", -- 1508
		"NoScrollWithMouse", -- 1508
		"NoFocusOnAppearing", -- 1508
		"NoBringToFrontOnFocus" -- 1508
	} -- 1508
	local initFooter = true -- 1517
	local gamepadInputFocused = false -- 1518
	footerWindow = threadLoop(function() -- 1519
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1520
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1521
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1522
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1523
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1524
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1525
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1526
		if mobileMode then -- 1527
			return -- 1527
		end -- 1527
		local zh = useChinese -- 1528
		local nativeHome = allEntries.nativeHome -- 1529
		if nativeHome and (isInEntry or _anon_func_5(currentEntry)) then -- 1530
			return -- 1530
		end -- 1530
		if not allEntries.nativeHome and HttpServer.wsConnectionCount > 0 and not _anon_func_6(currentEntry) then -- 1531
			return -- 1531
		end -- 1531
		local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1532
		local externalProject = nativeHome and _anon_func_7(currentEntry) == "project" and not currentEntry.returnToEditor -- 1533
		if currentEntry and not currentEntry.returnToEditor then -- 1534
			if currentEntry.stopRequested or (not externalProject and ctrl and Keyboard:isKeyDown("Q")) then -- 1535
				stop() -- 1536
				return -- 1537
			end -- 1535
			if ctrl and Keyboard:isKeyDown("Z") then -- 1538
				reloadCurrentEntry() -- 1539
				return -- 1540
			end -- 1538
		end -- 1534
		if externalProject and ctrl then -- 1541
			if Keyboard:isKeyDown("/") then -- 1542
				currentEntry.debugFooter = not currentEntry.debugFooter -- 1543
			end -- 1542
			if Keyboard:isKeyDown(",") or Keyboard:isKeyDown(".") then -- 1544
				currentEntry.debugFooter = true -- 1545
			end -- 1544
		end -- 1541
		if externalProject and not currentEntry.returnToWorkbench and not currentEntry.debugFooter then -- 1546
			return -- 1546
		end -- 1546
		if _anon_func_8(currentEntry) or _anon_func_9(currentEntry) then -- 1547
			local width, height -- 1548
			do -- 1548
				local _obj_0 = App.visualSize -- 1548
				width, height = _obj_0.width, _obj_0.height -- 1548
			end -- 1548
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1549
			return PushStyleVar("WindowPadding", Vec2.zero, function() -- 1550
				SetNextWindowBgAlpha(0) -- 1551
				SetNextWindowPos(returnPos, "Always") -- 1552
				SetNextWindowSize(returnSize, "Always") -- 1553
				return Begin("##ReturnToEditor", windowFlags, function() -- 1554
					local label -- 1555
					if currentEntry.returnToWorkbench then -- 1555
						label = zh and "返回工作台" or "Back to home" -- 1556
					else -- 1558
						label = zh and "返回编辑器" or "Back to editor" -- 1558
					end -- 1555
					local clicked = Button(label, returnSize) -- 1559
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1560
						dragStart = dragStart or returnPos -- 1561
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1562
					elseif dragStart then -- 1563
						dragStart = nil -- 1564
					elseif clicked then -- 1565
						if currentEntry.returnToWorkbench then -- 1566
							return stop() -- 1567
						elseif App.webIDEEnabled then -- 1568
							return emit("AppWebView", "/ide/show", true) -- 1569
						end -- 1566
					end -- 1560
				end) -- 1554
			end) -- 1550
		end -- 1547
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1570
			if App.platform == "Emscripten" then -- 1571
				stop() -- 1573
			else -- 1575
				shutdownEngine() -- 1575
			end -- 1571
		end -- 1570
		do -- 1576
			if ctrl and Keyboard:isKeyDown(",") then -- 1577
				if showFooter then -- 1578
					showStats = not showStats -- 1578
				else -- 1578
					showStats = true -- 1578
				end -- 1578
				showFooter = true -- 1579
				config.showFooter = showFooter -- 1580
				config.showStats = showStats -- 1581
			end -- 1577
			if ctrl and Keyboard:isKeyDown(".") then -- 1582
				if showFooter then -- 1583
					showConsole = not showConsole -- 1583
				else -- 1583
					showConsole = true -- 1583
				end -- 1583
				showFooter = true -- 1584
				config.showFooter = showFooter -- 1585
				config.showConsole = showConsole -- 1586
			end -- 1582
			if not externalProject and ctrl and Keyboard:isKeyDown("/") then -- 1587
				showFooter = not showFooter -- 1588
				config.showFooter = showFooter -- 1589
			end -- 1587
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1590
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1591
			local currentIndex = nil -- 1592
			for i, entry in ipairs(allEntries) do -- 1593
				if currentEntry == entry then -- 1594
					currentIndex = i -- 1595
				end -- 1594
			end -- 1593
			if left then -- 1596
				allClear() -- 1597
				if currentIndex == nil then -- 1598
					currentIndex = #allEntries + 1 -- 1598
				end -- 1598
				enterDemoEntry(_anon_func_10(allEntries, currentIndex)) -- 1599
			end -- 1596
			if right then -- 1603
				allClear() -- 1604
				if currentIndex == nil then -- 1605
					currentIndex = 0 -- 1605
				end -- 1605
				enterDemoEntry(_anon_func_11(allEntries, currentIndex)) -- 1606
			end -- 1603
		end -- 1576
		if not showEntry then -- 1610
			return -- 1610
		end -- 1610
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1612
			reloadDevEntry() -- 1616
		end -- 1612
		if initFooter then -- 1617
			initFooter = false -- 1618
		end -- 1617
		local width, height -- 1620
		do -- 1620
			local _obj_0 = App.visualSize -- 1620
			width, height = _obj_0.width, _obj_0.height -- 1620
		end -- 1620
		if isInEntry then -- 1621
			gamepadInputFocused = false -- 1622
		else -- 1624
			SetNextWindowBgAlpha(0.0) -- 1624
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1625
			SetNextWindowPos(Vec2.zero, "Always") -- 1626
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1627
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1628
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1629
						if not gamepadInputFocused then -- 1630
							SetWindowFocus("DoraGamepadInput") -- 1631
							gamepadInputFocused = true -- 1632
						end -- 1630
					end) -- 1629
				end) -- 1628
			end) -- 1627
		end -- 1621
		if isInEntry or showFooter or externalProject then -- 1634
			SetNextWindowSize(Vec2(width, 50)) -- 1635
			SetNextWindowPos(Vec2(0, height - 50)) -- 1636
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1637
				return PushStyleVar("WindowRounding", 0, function() -- 1638
					return Begin("Footer", windowFlags, function() -- 1639
						Separator() -- 1640
						if iconTex then -- 1641
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1642
								showStats = not showStats -- 1643
								config.showStats = showStats -- 1644
							end -- 1642
							SameLine() -- 1645
						end -- 1641
						if Button(">_", Vec2(30, 30)) then -- 1646
							showConsole = not showConsole -- 1647
							config.showConsole = showConsole -- 1648
						end -- 1646
						if App.platform == "Windows" and _anon_func_12(allEntries) then -- 1649
							SameLine() -- 1650
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1651
								emit("AppURLHandler", "register") -- 1652
							end -- 1651
						end -- 1649
						if isInEntry and updateState.available then -- 1653
							SameLine() -- 1654
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1655
								allClear() -- 1656
								enterDemoEntry({ -- 1658
									entryName = "SelfUpdater", -- 1658
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1659
								}) -- 1657
							end -- 1655
						end -- 1653
						if not isInEntry then -- 1660
							SameLine() -- 1661
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1662
							local currentIndex = nil -- 1663
							for i, entry in ipairs(allEntries) do -- 1664
								if currentEntry == entry then -- 1665
									currentIndex = i -- 1666
								end -- 1665
							end -- 1664
							if currentIndex then -- 1667
								if currentIndex > 1 then -- 1668
									SameLine() -- 1669
									if Button("<<", Vec2(30, 30)) then -- 1670
										allClear() -- 1671
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1672
									end -- 1670
								end -- 1668
								if currentIndex < #allEntries then -- 1673
									SameLine() -- 1674
									if Button(">>", Vec2(30, 30)) then -- 1675
										allClear() -- 1676
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1677
									end -- 1675
								end -- 1673
							end -- 1667
							SameLine() -- 1678
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1679
								reloadCurrentEntry() -- 1680
							end -- 1679
							if back then -- 1681
								allClear() -- 1682
								isInEntry = true -- 1683
								currentEntry = nil -- 1684
							end -- 1681
						end -- 1660
					end) -- 1639
				end) -- 1638
			end) -- 1637
		end -- 1634
		if isInEntry then -- 1686
			local showURL = true -- 1687
			local webIDEWidth -- 1688
			do -- 1688
				local base -- 1689
				if updateState.available then -- 1689
					base = 460 -- 1689
				else -- 1689
					base = 360 -- 1689
				end -- 1689
				local extra = 35 -- 1690
				webIDEWidth = base + extra -- 1691
			end -- 1688
			if width < webIDEWidth then -- 1692
				showURL = false -- 1692
			end -- 1692
			SetNextWindowBgAlpha(0.0) -- 1693
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1694
			Begin("Web IDE", displayWindowFlags, function() -- 1695
				local pending = AuthSession.getPending() -- 1696
				if pending and os.time() >= pending.expiresAt then -- 1697
					pending = nil -- 1697
				end -- 1697
				local hovered = false -- 1698
				if not pending and showURL then -- 1699
					do -- 1700
						local url -- 1700
						if webStatus ~= nil then -- 1700
							url = webStatus.url -- 1700
						end -- 1700
						if url then -- 1700
							if isDesktop and not config.fullScreen then -- 1701
								if urlClicked then -- 1702
									BeginDisabled(function() -- 1703
										return Button(url) -- 1703
									end) -- 1703
								elseif Button(url) then -- 1704
									urlClicked = once(function() -- 1705
										return sleep(5) -- 1705
									end) -- 1705
									App:openURL("http://localhost:8866") -- 1706
								end -- 1702
							else -- 1708
								TextColored(descColor, url) -- 1708
							end -- 1701
						else -- 1710
							TextColored(descColor, zh and '不可用' or 'not available') -- 1710
						end -- 1700
					end -- 1700
					hovered = IsItemHovered() -- 1711
				else -- 1713
					TextColored(descColor, "(?)") -- 1713
					hovered = IsItemHovered() -- 1714
				end -- 1699
				SameLine() -- 1715
				local themeColor = App.themeColor -- 1716
				if pending then -- 1717
					if not pending.approved then -- 1718
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1719
						local ttl = pending.ttl or 1 -- 1720
						PushStyleColor("Text", themeColor, function() -- 1721
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1722
							hovered = hovered or IsItemHovered() -- 1723
						end) -- 1721
						SameLine() -- 1724
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1725
							AuthSession.approvePending(pending.sessionId) -- 1726
						end -- 1725
						if hovered then -- 1727
							return BeginTooltip(function() -- 1728
								return PushTextWrapPos(280, function() -- 1729
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1730
								end) -- 1729
							end) -- 1728
						end -- 1727
					end -- 1718
				else -- 1732
					PushStyleColor("Text", themeColor, function() -- 1732
						local code = getAuthCode() -- 1733
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1734
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1735
						hovered = hovered or IsItemHovered() -- 1736
					end) -- 1732
					if hovered then -- 1737
						return BeginTooltip(function() -- 1738
							return PushTextWrapPos(280, function() -- 1739
								local url -- 1740
								if webStatus ~= nil then -- 1740
									url = webStatus.url -- 1740
								end -- 1740
								if url then -- 1740
									local address -- 1741
									if showURL then -- 1741
										address = "Web IDE" -- 1741
									else -- 1741
										address = url -- 1741
									end -- 1741
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1742
								else -- 1744
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1744
								end -- 1740
							end) -- 1739
						end) -- 1738
					end -- 1737
				end -- 1717
			end) -- 1695
		end -- 1686
		if not (isInEntry or externalProject) then -- 1745
			SetNextWindowSize(Vec2(50, 50)) -- 1746
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1747
			PushStyleColor("WindowBg", transparant, function() -- 1748
				return Begin("Show", displayWindowFlags, function() -- 1748
					if width >= 370 then -- 1749
						local changed -- 1750
						changed, showFooter = Checkbox("##dev", showFooter) -- 1750
						if changed then -- 1750
							config.showFooter = showFooter -- 1751
						end -- 1750
					end -- 1749
				end) -- 1748
			end) -- 1748
		end -- 1745
		if isInEntry or showFooter or externalProject then -- 1753
			if showStats then -- 1754
				PushStyleVar("WindowRounding", 0, function() -- 1755
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1756
					SetNextWindowSize(Vec2(0, height - 50)) -- 1757
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1758
					config.showStats = showStats -- 1759
				end) -- 1755
			end -- 1754
			if showConsole then -- 1760
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1761
				return PushStyleVar("WindowRounding", 6, function() -- 1762
					return ShowConsole() -- 1763
				end) -- 1762
			end -- 1760
		end -- 1753
	end) -- 1519
end -- 1504
do -- 1766
	local MaxWidth <const> = 960 -- 1767
	local checkIdle -- 1772
	if (function() -- 1772
		local _val_0 = App.platform -- 1772
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1772
	end)() then -- 1772
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1773
		checkIdle = function() -- 1774
			local now = App.runningTime -- 1775
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1776
			local pending = AuthSession.getPending() -- 1777
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1778
				lastInput = now -- 1782
			end -- 1778
			lastPos, lastScroll = pos, scroll -- 1783
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1784
				return emit("AppWebIDEIdle") -- 1785
			end -- 1784
		end -- 1774
	end -- 1772
	local toolOpen = false -- 1787
	local filterText = nil -- 1788
	allEntries.anyEntryMatched = false -- 1789
	allEntries.match = function(name) -- 1790
		local res = not filterText or name:lower():match(filterText) -- 1791
		if res then -- 1792
			allEntries.anyEntryMatched = true -- 1792
		end -- 1792
		return res -- 1793
	end -- 1790
	allEntries.thinSep = function() -- 1795
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1795
			return ImGui.SeparatorText("") -- 1795
		end) -- 1795
	end -- 1795
	entryWindow = threadLoop(function() -- 1797
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1798
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1799
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1800
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1801
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1802
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1803
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1804
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1805
		local connected = syncWebIDEControl() -- 1806
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1808
			if not allEntries.pendingPackagePath then -- 1809
				local path = App:takeReceivedFile() -- 1810
				if path ~= "" then -- 1811
					allEntries.pendingPackagePath = path -- 1811
				end -- 1811
			end -- 1809
			if allEntries.pendingPackagePath then -- 1812
				allEntries.mobileControl.pendingUIMode = true -- 1812
			end -- 1812
		end -- 1808
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1814
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1815
			allEntries.mobileControl.pendingUIMode = nil -- 1816
			applyUIMode(nextMode) -- 1817
		end -- 1814
		if mobileMode and not connected then -- 1818
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1819
				local _list_0 = getMobileFeedEntries() -- 1820
				for _index_0 = 1, #_list_0 do -- 1820
					local entry = _list_0[_index_0] -- 1820
					if entry.fileName == allEntries.importFocusedFile then -- 1821
						feedHost:emit("RestoreFeedEntry", entry) -- 1822
						allEntries.importReveal = false -- 1823
						break -- 1824
					end -- 1821
				end -- 1820
			end -- 1819
			if isInEntry and not feedHost then -- 1825
				applyUIMode(true) -- 1825
			end -- 1825
			return -- 1826
		end -- 1818
		if App.fpsLimited ~= config.fpsLimited then -- 1827
			config.fpsLimited = App.fpsLimited -- 1828
		end -- 1827
		if App.targetFPS ~= config.targetFPS then -- 1829
			config.targetFPS = App.targetFPS -- 1830
		end -- 1829
		if View.vsync ~= config.vsync then -- 1831
			config.vsync = View.vsync -- 1832
		end -- 1831
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1833
			config.fixedFPS = Director.scheduler.fixedFPS -- 1834
		end -- 1833
		if Director.profilerSending ~= config.webProfiler then -- 1835
			config.webProfiler = Director.profilerSending -- 1836
		end -- 1835
		if urlClicked then -- 1837
			local _, result = coroutine.resume(urlClicked) -- 1838
			if result then -- 1839
				coroutine.close(urlClicked) -- 1840
				urlClicked = nil -- 1841
			end -- 1839
		end -- 1837
		if not isInEntry then -- 1842
			return -- 1842
		end -- 1842
		if allEntries.nativeHome then -- 1843
			if App.webIDEEnabled and oldRequire("Dev.ImportIDE").getNativeState() == "visible" then -- 1844
				return -- 1844
			end -- 1844
			local page = allEntries.homePage -- 1845
			allEntries.homePage = nil -- 1846
			allEntries.workbench(gamesInDev, doraTools, webStatus, iconTex, page, allEntries.starting) -- 1847
			return -- 1848
		end -- 1843
		local zh = useChinese -- 1849
		local themeColor = App.themeColor -- 1850
		if connected then -- 1851
			if checkIdle then -- 1852
				emit("AppWebIDEIdle") -- 1852
			end -- 1852
			local width, height -- 1853
			do -- 1853
				local _obj_0 = App.visualSize -- 1853
				width, height = _obj_0.width, _obj_0.height -- 1853
			end -- 1853
			SetNextWindowBgAlpha(0.5) -- 1854
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1855
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1856
				Separator() -- 1857
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1858
				if iconTex then -- 1859
					Image(icon, Vec2(24, 24)) -- 1860
					SameLine() -- 1861
				end -- 1859
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1862
				TextColored(descColor, slogon) -- 1863
				return Separator() -- 1864
			end) -- 1856
			return -- 1865
		end -- 1851
		if not showEntry then -- 1866
			return -- 1866
		end -- 1866
		local fullWidth, height -- 1867
		do -- 1867
			local _obj_0 = App.visualSize -- 1867
			fullWidth, height = _obj_0.width, _obj_0.height -- 1867
		end -- 1867
		local width = math.min(MaxWidth, fullWidth) -- 1868
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1869
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1870
		SetNextWindowPos(Vec2.zero) -- 1871
		SetNextWindowBgAlpha(0) -- 1872
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1873
		do -- 1874
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1875
				return Begin("Dora Dev", windowFlags, function() -- 1876
					Dummy(Vec2(fullWidth - 20, 0)) -- 1877
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1878
					SameLine() -- 1879
					if Button(zh and "Go 模式" or "Go Mode") then -- 1880
						setUIMode("mobile") -- 1881
					end -- 1880
					if fullWidth >= 540 then -- 1882
						SameLine() -- 1883
						Dummy(Vec2(fullWidth - 540, 0)) -- 1884
						SameLine() -- 1885
						SetNextItemWidth(zh and -95 or -140) -- 1886
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1887
							"AutoSelectAll" -- 1887
						}) then -- 1887
							config.filter = filterBuf.text -- 1888
							allEntries.importFocusedFile = nil -- 1889
							allEntries.importReveal = false -- 1890
						end -- 1887
						SameLine() -- 1891
						if Button(zh and '下载' or 'Download') then -- 1892
							ImGui.OpenPopup("project-download") -- 1892
						end -- 1892
						ImGui.BeginPopup("project-download", function() -- 1893
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1894
								emit("RepositoryImport", nil) -- 1895
							end -- 1894
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1896
								allClear() -- 1897
								return enterDemoEntry({ -- 1899
									entryName = "ResourceDownloader", -- 1899
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1900
								}) -- 1898
							end -- 1896
						end) -- 1893
					end -- 1882
					return Separator() -- 1901
				end) -- 1876
			end) -- 1875
		end -- 1874
		allEntries.anyEntryMatched = false -- 1903
		SetNextWindowPos(Vec2(0, 50)) -- 1904
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1905
		local scrollbarSize <const> = 25 -- 1907
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1908
		do -- 1909
			return PushStyleColor("WindowBg", transparant, function() -- 1910
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1911
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1912
						return PushStyleVar("Alpha", 1, function() -- 1913
							return Begin("Content", windowFlags, function() -- 1914
								local DemoViewWidth <const> = 220 -- 1915
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1916
								if filterText then -- 1917
									filterText = filterText:lower() -- 1917
								end -- 1917
								if App.platform == "Emscripten" then -- 1918
									Dora.globals.webProjects.draw(zh, themeColor) -- 1919
									allEntries.anyEntryMatched = true -- 1920
								end -- 1918
								if #gamesInDev > 0 then -- 1921
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1922
									Columns(columns, false) -- 1923
									local realViewWidth = GetColumnWidth() - 50 -- 1924
									for _index_0 = 1, #gamesInDev do -- 1925
										local game = gamesInDev[_index_0] -- 1925
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1926
										local displayName = getEntryTitle(game) -- 1934
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1935
											allEntries.anyEntryMatched = true -- 1936
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1937
											SameLine() -- 1938
											if allEntries.importFocusedFile == fileName then -- 1939
												PushStyleColor("Text", themeColor, function() -- 1940
													return TextWrapped(displayName) -- 1940
												end) -- 1940
											else -- 1942
												TextWrapped(displayName) -- 1942
											end -- 1939
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1943
												ImGui.SetScrollHereY(0.5) -- 1944
												allEntries.importReveal = false -- 1945
											end -- 1943
											if columns > 1 then -- 1946
												if bannerFile and bannerTex then -- 1947
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1948
													local displayWidth <const> = realViewWidth -- 1949
													texHeight = displayWidth * texHeight / texWidth -- 1950
													texWidth = displayWidth -- 1951
													Dummy(Vec2.zero) -- 1952
													SameLine() -- 1953
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1954
												end -- 1947
											else -- 1956
												if bannerFile and bannerTex then -- 1956
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1957
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1958
													local sizing = 0.8 -- 1959
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1960
													texWidth = displayWidth * sizing -- 1961
													if texWidth > 500 then -- 1962
														sizing = 0.6 -- 1963
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1964
														texWidth = displayWidth * sizing -- 1965
													end -- 1962
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1966
													Dummy(Vec2(padding, 0)) -- 1967
													SameLine() -- 1968
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1969
												end -- 1956
											end -- 1946
											if game.needsBuild then -- 1970
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1971
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1972
												enterDemoEntry(game) -- 1973
											end -- 1970
											if #tests == 0 and #examples == 0 then -- 1974
												allEntries.thinSep() -- 1975
											end -- 1974
											NextColumn() -- 1976
										end -- 1935
										local showSep = false -- 1977
										if #examples > 0 then -- 1978
											local showExample = false -- 1979
											for _index_1 = 1, #examples do -- 1980
												local _des_0 = examples[_index_1] -- 1980
												local entryName = _des_0.entryName -- 1980
												if allEntries.match(entryName) then -- 1981
													showExample = true -- 1981
													break -- 1981
												end -- 1981
											end -- 1980
											if showExample then -- 1982
												showSep = true -- 1983
												Columns(1, false) -- 1984
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1985
												SameLine() -- 1986
												local opened -- 1987
												if (filterText ~= nil) then -- 1987
													opened = showExample -- 1987
												else -- 1987
													opened = false -- 1987
												end -- 1987
												if game.exampleOpen == nil then -- 1988
													game.exampleOpen = opened -- 1988
												end -- 1988
												SetNextItemOpen(game.exampleOpen) -- 1989
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1990
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1991
														Columns(maxColumns, false) -- 1992
														for _index_1 = 1, #examples do -- 1993
															local example = examples[_index_1] -- 1993
															local entryName = example.entryName -- 1994
															if not allEntries.match(entryName) then -- 1995
																goto _continue_0 -- 1995
															end -- 1995
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1996
																if Button(entryName, Vec2(-1, 40)) then -- 1997
																	enterDemoEntry(example) -- 1998
																end -- 1997
																return NextColumn() -- 1999
															end) -- 1996
															opened = true -- 2000
															::_continue_0:: -- 1994
														end -- 1993
													end) -- 1991
												end) -- 1990
												game.exampleOpen = opened -- 2001
											end -- 1982
										end -- 1978
										if #tests > 0 then -- 2002
											local showTest = false -- 2003
											for _index_1 = 1, #tests do -- 2004
												local _des_0 = tests[_index_1] -- 2004
												local entryName = _des_0.entryName -- 2004
												if allEntries.match(entryName) then -- 2005
													showTest = true -- 2005
													break -- 2005
												end -- 2005
											end -- 2004
											if showTest then -- 2006
												showSep = true -- 2007
												Columns(1, false) -- 2008
												TextColored(themeColor, zh and "测试：" or "Test:") -- 2009
												SameLine() -- 2010
												local opened -- 2011
												if (filterText ~= nil) then -- 2011
													opened = showTest -- 2011
												else -- 2011
													opened = false -- 2011
												end -- 2011
												if game.testOpen == nil then -- 2012
													game.testOpen = opened -- 2012
												end -- 2012
												SetNextItemOpen(game.testOpen) -- 2013
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 2014
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 2015
														Columns(maxColumns, false) -- 2016
														for _index_1 = 1, #tests do -- 2017
															local test = tests[_index_1] -- 2017
															local entryName = test.entryName -- 2018
															if not allEntries.match(entryName) then -- 2019
																goto _continue_0 -- 2019
															end -- 2019
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 2020
																if Button(entryName, Vec2(-1, 40)) then -- 2021
																	enterDemoEntry(test) -- 2022
																end -- 2021
																return NextColumn() -- 2023
															end) -- 2020
															opened = true -- 2024
															::_continue_0:: -- 2018
														end -- 2017
													end) -- 2015
												end) -- 2014
												game.testOpen = opened -- 2025
											end -- 2006
										end -- 2002
										if showSep then -- 2026
											Columns(1, false) -- 2027
											allEntries.thinSep() -- 2028
											Columns(columns, false) -- 2029
										end -- 2026
									end -- 1925
								end -- 1921
								if #doraTools > 0 then -- 2030
									local showTool = false -- 2031
									for _index_0 = 1, #doraTools do -- 2032
										local tool = doraTools[_index_0] -- 2032
										local displayName = getEntryTitle(tool) -- 2033
										if allEntries.match(displayName) then -- 2034
											showTool = true -- 2034
											break -- 2034
										end -- 2034
									end -- 2032
									if not showTool then -- 2035
										goto endEntry -- 2035
									end -- 2035
									Columns(1, false) -- 2036
									TextColored(themeColor, "Dora SSR:") -- 2037
									SameLine() -- 2038
									Text(zh and "开发支持" or "Development Support") -- 2039
									Separator() -- 2040
									if #doraTools > 0 then -- 2041
										local opened -- 2042
										if (filterText ~= nil) then -- 2042
											opened = showTool -- 2042
										else -- 2042
											opened = false -- 2042
										end -- 2042
										SetNextItemOpen(toolOpen) -- 2043
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 2044
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 2045
												Columns(maxColumns, false) -- 2046
												for _index_0 = 1, #doraTools do -- 2047
													local tool = doraTools[_index_0] -- 2047
													local displayName = getEntryTitle(tool) -- 2048
													if not allEntries.match(displayName) then -- 2049
														goto _continue_0 -- 2049
													end -- 2049
													if Button(displayName, Vec2(-1, 40)) then -- 2050
														enterDemoEntry(tool) -- 2051
													end -- 2050
													NextColumn() -- 2052
													::_continue_0:: -- 2048
												end -- 2047
												Columns(1, false) -- 2053
												opened = true -- 2054
											end) -- 2045
										end) -- 2044
										toolOpen = opened -- 2055
									end -- 2041
								end -- 2030
								::endEntry:: -- 2056
								if not allEntries.anyEntryMatched then -- 2057
									SetNextWindowBgAlpha(0) -- 2058
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 2059
									Begin("Entries Not Found", displayWindowFlags, function() -- 2060
										Separator() -- 2061
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 2062
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 2063
										return Separator() -- 2064
									end) -- 2060
								end -- 2057
								Columns(1, false) -- 2065
								Dummy(Vec2(100, 80)) -- 2066
								ScrollWhenDraggingOnVoid() -- 2067
								if checkIdle then -- 2068
									return checkIdle() -- 2068
								end -- 2068
							end) -- 1914
						end) -- 1913
					end) -- 1912
				end) -- 1911
			end) -- 1910
		end -- 1909
	end) -- 1797
end -- 1766
if not (App.platform == "Emscripten") then -- 2073
	local sceneModuleCache = moduleCache -- 2074
	moduleCache = { } -- 2075
	webStatus = oldRequire("Script.Dev.WebServer") -- 2076
	moduleCache = sceneModuleCache -- 2077
end -- 2073
local _anon_func_13 = function(saved) -- 2100
	local _val_0 = saved.kind -- 2100
	return "local" == _val_0 or "discover" == _val_0 -- 2100
end -- 2100
local _anon_func_14 = function(saved) -- 2104
	local _val_0 = saved.activeTab -- 2104
	return "local" == _val_0 or "discover" == _val_0 -- 2104
end -- 2104
local _anon_func_15 = function(webStatus) -- 2285
	if webStatus ~= nil then -- 2285
		return webStatus.url -- 2285
	end -- 2285
	return nil -- 2285
end -- 2285
startMobileUI = function() -- 2079
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 2080
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 2081
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 2082
	local getMobileFeedResources -- 2083
	do -- 2083
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 2083
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 2083
	end -- 2083
	local loadCachedCatalog -- 2084
	do -- 2084
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 2084
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 2084
	end -- 2084
	local getResourceInstallPath, getInstalledCatalogResource -- 2085
	do -- 2085
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 2085
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 2085
	end -- 2085
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 2086
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 2087
	local feedOptions = nil -- 2088
	local mobileLaunchErrors = { } -- 2089
	local withMobileLaunchErrors -- 2090
	withMobileLaunchErrors = function(items) -- 2090
		for _index_0 = 1, #items do -- 2091
			local item = items[_index_0] -- 2091
			item.launchError = mobileLaunchErrors[item.id] -- 2092
		end -- 2091
		return items -- 2093
	end -- 2090
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 2094
	local loadRememberedMobileFeedState -- 2095
	loadRememberedMobileFeedState = function() -- 2095
		local raw = rememberedMobileFeedData -- 2096
		if not (type(raw) == "string" and raw ~= "") then -- 2097
			return -- 2097
		end -- 2097
		local ok, saved = pcall(json.decode, raw) -- 2098
		if not (ok and type(saved) == "table") then -- 2099
			return -- 2099
		end -- 2099
		if type(saved.id) == "string" and _anon_func_13(saved) then -- 2100
			local state = { -- 2101
				activeTab = saved.kind -- 2101
			} -- 2101
			state[saved.kind] = saved -- 2102
			return state -- 2103
		end -- 2100
		local state = { -- 2104
			activeTab = _anon_func_14(saved) and saved.activeTab or "local" -- 2104
		} -- 2104
		local _list_0 = { -- 2105
			"local", -- 2105
			"discover" -- 2105
		} -- 2105
		for _index_0 = 1, #_list_0 do -- 2105
			local kind = _list_0[_index_0] -- 2105
			local entry = saved[kind] -- 2106
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 2107
				state[kind] = entry -- 2107
			end -- 2107
		end -- 2105
		return state -- 2108
	end -- 2095
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 2109
		activeTab = "local" -- 2109
	} -- 2109
	local rememberMobileFeedEntry -- 2110
	rememberMobileFeedEntry = function(entry) -- 2110
		rememberedMobileFeedState.activeTab = entry.kind -- 2111
		rememberedMobileFeedState[entry.kind] = { -- 2113
			id = entry.id, -- 2113
			kind = entry.kind, -- 2114
			workDir = entry.workDir, -- 2115
			fileName = entry.fileName -- 2116
		} -- 2112
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2118
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2119
		local data = rememberedMobileFeedData -- 2120
		return thread(function() -- 2121
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2121
				{ -- 2121
					data -- 2121
				} -- 2121
			}) -- 2121
		end) -- 2121
	end -- 2110
	local restartMobileFeed -- 2122
	restartMobileFeed = function(entry) -- 2122
		if feedHost then -- 2123
			feedHost:removeFromParent(true) -- 2123
		end -- 2123
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2124
		local initialEntries = { } -- 2125
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2126
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2127
		feedOptions.initialEntries = initialEntries -- 2128
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2129
	end -- 2122
	local startMobilePlay -- 2130
	startMobilePlay = function(entry, resumeRemix) -- 2130
		if resumeRemix == nil then -- 2130
			resumeRemix = false -- 2130
		end -- 2130
		if HttpServer.wsConnectionCount > 0 then -- 2131
			return -- 2131
		end -- 2131
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2132
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2133
			if resumeRemix and remixHost and remixHost.parent then -- 2134
				remixHost.visible = true -- 2135
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2136
			else -- 2138
				restartMobileFeed(entry) -- 2138
			end -- 2134
			return -- 2139
		end -- 2132
		local originFeed = feedHost -- 2140
		local originRemix = resumeRemix and remixHost or nil -- 2141
		if originRemix then -- 2142
			originRemix.visible = false -- 2143
		else -- 2145
			if remixHost then -- 2145
				remixHost:removeFromParent(true) -- 2145
			end -- 2145
			remixHost = nil -- 2146
		end -- 2142
		mobileLaunchErrors[entry.id] = nil -- 2147
		entry.launchError = nil -- 2148
		local playActive = true -- 2149
		local playHost = nil -- 2150
		local restoreMobileFeed -- 2151
		restoreMobileFeed = function() -- 2151
			if not playActive then -- 2152
				return -- 2152
			end -- 2152
			playActive = false -- 2153
			if playHost and playHost.parent then -- 2155
				playHost:removeFromParent(true) -- 2155
			end -- 2155
			playHost = nil -- 2156
			if not isInEntry then -- 2157
				allClear() -- 2157
			end -- 2157
			isInEntry = true -- 2158
			currentEntry = nil -- 2159
			if originRemix and originRemix.parent and mobileMode then -- 2160
				originRemix.visible = true -- 2161
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2162
			else -- 2164
				return restartMobileFeed(entry) -- 2164
			end -- 2160
		end -- 2151
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2166
			onExit = function() -- 2166
				return restoreMobileFeed() -- 2166
			end, -- 2166
			onRuntimeError = function() -- 2167
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2168
				return restoreMobileFeed() -- 2169
			end -- 2167
		})) -- 2165
		return thread(function() -- 2171
			local launchEntry -- 2175
			if entry.projectKind then -- 2175
				launchEntry = { -- 2176
					fileName = entry.fileName, -- 2176
					workDir = entry.launchDir, -- 2176
					projectKind = entry.projectKind, -- 2176
					needsBuild = entry.needsBuild -- 2176
				} -- 2176
			else -- 2178
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2178
			end -- 2175
			local runId = allEntries.runId + 1 -- 2179
			local success, err = enterEntryAsync(launchEntry) -- 2180
			if not playActive then -- 2181
				return -- 2181
			end -- 2181
			if success and not err then -- 2182
				local transition = oldRequire("Script.Dev.RunTransition") -- 2183
				success, err = transition.waitForFrameAsync({ -- 2184
					getCurrentEntryStatus = getCurrentEntryStatus -- 2184
				}, runId) -- 2184
			end -- 2182
			if not playActive then -- 2185
				return -- 2185
			end -- 2185
			if success and not err then -- 2186
				if originFeed and originFeed.parent then -- 2187
					originFeed.visible = false -- 2187
				end -- 2187
				return -- 2188
			end -- 2186
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2189
			return restoreMobileFeed() -- 2190
		end) -- 2171
	end -- 2130
	feedOptions = { -- 2192
		takeReceivedFile = function() -- 2192
			if allEntries.pendingPackagePath then -- 2193
				local path = allEntries.pendingPackagePath -- 2194
				allEntries.pendingPackagePath = nil -- 2195
				return path -- 2196
			end -- 2193
			return App:takeReceivedFile() -- 2197
		end, -- 2192
		onSwitchMode = function() -- 2198
			if HttpServer.wsConnectionCount == 0 then -- 2198
				allEntries.mobileControl.pendingUIMode = false -- 2198
			end -- 2198
		end, -- 2198
		onShutdown = shutdownEngine, -- 2199
		deleteProject = function(entry) -- 2200
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2201
				return false -- 2201
			end -- 2201
			return allEntries.trashProject(entry.workDir, entry.fileName) -- 2202
		end, -- 2200
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2203
		getLocalEntries = function(importedProjectPath) -- 2204
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2205
			feedOptions.dirtyProjectPath = nil -- 2206
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2207
			local cached = loadCachedCatalog() -- 2208
			if cached.success and cached.snapshot then -- 2209
				for _index_0 = 1, #items do -- 2210
					local entry = items[_index_0] -- 2210
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2211
					if resource then -- 2212
						entry.resource = resource -- 2213
						entry.catalogCommit = cached.snapshot.commit -- 2214
					end -- 2212
				end -- 2210
			end -- 2209
			return items -- 2215
		end, -- 2204
		syncDiscover = function(onProgress, onDone, force) -- 2216
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2216
		end, -- 2216
		getDiscoverEntries = function() -- 2217
			local cached = loadCachedCatalog() -- 2218
			if not (cached.success and cached.snapshot) then -- 2219
				return { } -- 2219
			end -- 2219
			local items = { } -- 2220
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2221
			for _index_0 = 1, #_list_0 do -- 2221
				local resource = _list_0[_index_0] -- 2221
				local installed = lifecycle.isMobileResourceReady(resource) -- 2222
				local installPath = getResourceInstallPath(resource.id) -- 2223
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2224
				items[#items + 1] = { -- 2226
					id = resource.id, -- 2226
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2227
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2228
					kind = "discover", -- 2229
					bannerFile = resource.bannerPath, -- 2230
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2231
					sourceUrl = resource.versions[1].sources[1].url, -- 2232
					workDir = installed and installPath or nil, -- 2233
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2234
					installed = installed, -- 2235
					importOnly = importOnly, -- 2236
					resource = resource, -- 2237
					catalogCommit = cached.snapshot.commit, -- 2238
					launchError = mobileLaunchErrors[resource.id] -- 2239
				} -- 2225
			end -- 2221
			return items -- 2241
		end, -- 2217
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2242
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2243
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2244
			end), repairIncomplete, isCanceled) -- 2243
		end, -- 2242
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2246
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2247
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2248
			end), isCanceled) -- 2247
		end, -- 2246
		createProject = function(name, language) -- 2250
			local result = projectCreate.createMobileProject(name, language) -- 2251
			if not result.success then -- 2252
				return result -- 2252
			end -- 2252
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2253
			for _index_0 = 1, #_list_0 do -- 2253
				local entry = _list_0[_index_0] -- 2253
				if entry.workDir == result.workDir then -- 2254
					return { -- 2255
						success = true, -- 2255
						entry = entry -- 2255
					} -- 2255
				end -- 2254
			end -- 2253
			return { -- 2256
				success = false, -- 2256
				error = "created-project-not-found" -- 2256
			} -- 2256
		end, -- 2250
		onPlay = function(entry) -- 2257
			return startMobilePlay(entry) -- 2257
		end, -- 2257
		onRemix = function(entry, createProject) -- 2258
			if HttpServer.wsConnectionCount > 0 then -- 2259
				return -- 2259
			end -- 2259
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2260
			local originFeed = feedHost -- 2261
			feedHost.visible = false -- 2262
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2264
				entry = entry, -- 2264
				createProject = createProject, -- 2265
				onProjectChanged = function(current) -- 2266
					feedOptions.dirtyProjectPath = current.workDir -- 2266
				end, -- 2266
				onBack = function() -- 2267
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2268
						if entry.workDir then -- 2269
							originFeed:emit("RestoreFeedEntry", entry) -- 2269
						end -- 2269
						originFeed.visible = true -- 2270
					end -- 2268
				end, -- 2267
				onPlay = function(current) -- 2271
					return startMobilePlay(current, true) -- 2271
				end -- 2271
			})) -- 2263
		end -- 2258
	} -- 2191
	if not (App.platform == "Emscripten") then -- 2274
		feedOptions.onOpenWebIDE = function() -- 2275
			if HttpServer.wsConnectionCount > 0 then -- 2276
				return -- 2276
			end -- 2276
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2277
			return trackMobileHost(panel.startMobileWebIDE({ -- 2279
				getState = function() -- 2279
					local code = getAuthCode() -- 2280
					local now = os.time() -- 2281
					local pending = AuthSession.getPending() -- 2282
					if pending and now >= pending.expiresAt then -- 2283
						pending = nil -- 2283
					end -- 2283
					return { -- 2285
						url = _anon_func_15(webStatus), -- 2285
						pin = code, -- 2286
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2287
						pending = pending -- 2288
					} -- 2284
				end, -- 2279
				approve = AuthSession.approvePending -- 2290
			})) -- 2278
		end -- 2275
	end -- 2274
	return restartMobileFeed() -- 2292
end -- 2079
if mobileMode then -- 2294
	applyUIMode(true) -- 2294
end -- 2294
return _module_0 -- 1
