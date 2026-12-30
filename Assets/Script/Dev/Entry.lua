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
	if entry.returnToEditor then -- 937
		status.returnToEditor = true -- 937
	end -- 937
	return status -- 938
end -- 925
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 925
local _anon_func_1 = function(_with_0) -- 1002
	local _val_0 = App.platform -- 1002
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 1002
end -- 1002
setupEventHandlers = function() -- 940
	local _with_0 = Director.postNode -- 941
	if windowsRenderer then -- 942
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 943
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 944
				return -- 944
			end -- 944
			config.windowsRenderer = backend -- 945
			config.godotRenderingMethod = method -- 946
			GodotNode.renderingMethod = method -- 947
		end) -- 943
	end -- 942
	if App.platform == "Windows" then -- 948
		_with_0:gslot("AppURLHandlerState", function(state) -- 949
			allEntries.urlHandlerState = state -- 950
			if state == "missing" then -- 951
				return emit("AppURLHandler", "register") -- 951
			end -- 951
		end) -- 949
		emit("AppURLHandler", "query") -- 952
	end -- 948
	_with_0:onAppEvent(function(eventType) -- 953
		if "Quit" == eventType then -- 954
			quit = true -- 955
			allClear() -- 956
			return clearTempFiles() -- 957
		elseif "Shutdown" == eventType then -- 958
			return stop() -- 959
		end -- 953
	end) -- 953
	_with_0:onAppChange(function(settingName) -- 960
		if "Theme" == settingName then -- 961
			config.themeColor = App.themeColor:toARGB() -- 962
		elseif "Locale" == settingName then -- 963
			config.locale = App.locale -- 964
			updateLocale() -- 965
			return teal.clear(true) -- 966
		elseif "FullScreen" == settingName then -- 967
			if isDesktop and isInEntry then -- 969
				config.fullScreen = App.fullScreen -- 969
			end -- 969
		elseif "Size" == settingName or "Position" == settingName then -- 970
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 971
				if "Position" == settingName then -- 973
					local _obj_0 = App.winPosition -- 973
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 973
				elseif "Size" == settingName then -- 974
					local _obj_0 = App.winSize -- 975
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 975
				end -- 972
			end -- 971
		end -- 960
	end) -- 960
	_with_0:onAppWS(function(event) -- 976
		if event.type == "Close" then -- 977
			if HttpServer.wsConnectionCount == 0 then -- 978
				updateEntries() -- 979
			end -- 978
			return -- 980
		end -- 977
		if not (event.type == "Receive") then -- 981
			return -- 981
		end -- 981
		local data = json.decode(event.msg) -- 982
		if not data then -- 983
			return -- 983
		end -- 983
		local _exp_0 = data.name -- 984
		if "SearchFiles" == _exp_0 then -- 985
			return handleSearchFiles(data) -- 986
		elseif "SearchFilesStop" == _exp_0 then -- 987
			if data.id == nil or data.id == activeSearchId then -- 988
				activeSearchId = 0 -- 989
			end -- 988
		end -- 984
	end) -- 976
	_with_0:slot("UpdateEntries", function() -- 990
		return updateEntries() -- 990
	end) -- 990
	_with_0:gslot("RepositoryImport", function(repository) -- 991
		return Director.systemScheduler:schedule(once(function() -- 992
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 993
				local importIDE = oldRequire("Dev.ImportIDE") -- 994
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 995
			end -- 993
			if mobileMode then -- 998
				clearMobileUI() -- 998
			end -- 998
			allClear() -- 999
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 1002
				emit("AppWebView", "/ide/hide", false) -- 1002
			end -- 1002
			return enterEntryAsync({ -- 1004
				entryName = "RepositoryImporter", -- 1004
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1005
				runKind = "tool", -- 1006
				argument = repository -- 1007
			}) -- 1003
		end)) -- 992
	end) -- 991
	_with_0:gslot("RepositoryImported", function() -- 1009
		return updateEntries() -- 1009
	end) -- 1009
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1010
		return Director.systemScheduler:schedule(once(function() -- 1011
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1012
				return -- 1012
			end -- 1012
			local project -- 1013
			if file then -- 1013
				project = Director:findProjectEntry(file, false, true) -- 1013
			end -- 1013
			if root then -- 1014
				project = project or Director:findProjectEntry(root, true, true) -- 1014
			end -- 1014
			if project and project.needsBuild then -- 1015
				project = Director:findProjectEntry(project.root, false) -- 1016
				if not (project and project.kind == "dora") then -- 1017
					project = nil -- 1017
				end -- 1017
			end -- 1015
			if not project then -- 1018
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1018
			end -- 1018
			allEntries.importRestoreIDE = false -- 1019
			allClear() -- 1020
			return thread(function() -- 1021
				return enterEntryAsync({ -- 1021
					entryName = Path:getName(project.root), -- 1021
					fileName = project.file, -- 1021
					workDir = project.root, -- 1021
					projectRoot = project.root, -- 1021
					projectKind = project.kind, -- 1021
					runKind = "project" -- 1021
				}) -- 1021
			end) -- 1021
		end)) -- 1011
	end) -- 1010
	_with_0:gslot("RepositoryImportDone", function() -- 1022
		return Director.systemScheduler:schedule(once(function() -- 1023
			stop() -- 1024
			if allEntries.importRestoreIDE then -- 1025
				allEntries.importRestoreIDE = false -- 1026
				return emit("AppWebView", "/ide/show", true) -- 1027
			end -- 1025
		end)) -- 1023
	end) -- 1022
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1028
		return Director.systemScheduler:schedule(once(function() -- 1029
			stop() -- 1030
			updateEntries() -- 1031
			local project = Director:findProjectEntry(root or file, true, true) -- 1032
			allEntries.importFocusedFile = project and project.file or file -- 1033
			allEntries.importReveal = true -- 1034
		end)) -- 1029
	end) -- 1028
	return _with_0 -- 941
end -- 940
setupEventHandlers() -- 1037
clearTempFiles() -- 1038
local downloadFile -- 1040
downloadFile = function(url, target) -- 1040
	return Director.systemScheduler:schedule(once(function() -- 1040
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1041
			if quit then -- 1042
				return true -- 1042
			end -- 1042
			emit("AppWS", "Send", json.encode({ -- 1044
				name = "Download", -- 1044
				url = url, -- 1044
				status = "downloading", -- 1044
				progress = current / total -- 1045
			})) -- 1043
			return false -- 1041
		end) -- 1041
		return emit("AppWS", "Send", json.encode(success and { -- 1048
			name = "Download", -- 1048
			url = url, -- 1048
			status = "completed", -- 1048
			progress = 1.0 -- 1049
		} or { -- 1051
			name = "Download", -- 1051
			url = url, -- 1051
			status = "failed", -- 1051
			progress = 0.0 -- 1052
		})) -- 1047
	end)) -- 1040
end -- 1040
_module_0["downloadFile"] = downloadFile -- 1040
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1115
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1115
	label.alignment = "Left" -- 1116
	label.textWidth = width - fontSize -- 1117
	label.text = err -- 1118
	return label -- 1115
end -- 1115
enterEntryAsync = function(entry) -- 1055
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1056
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1057
	end -- 1056
	allEntries.runId = allEntries.runId + 1 -- 1058
	local launchRunId = allEntries.runId -- 1059
	isInEntry = false -- 1060
	App.idled = false -- 1061
	emit(Profiler.EventName, "ClearLoader") -- 1062
	currentEntry = entry -- 1063
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1064
	sleep() -- 1065
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1066
		return false, "superseded" -- 1066
	end -- 1066
	local success, failure = xpcall(function() -- 1067
		if workDir == nil then -- 1068
			workDir = entry.projectPath or Path:getPath(file) -- 1068
		end -- 1068
		if entry.needsBuild then -- 1069
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1070
			file, workDir, kind = project.file, project.root, project.kind -- 1071
		end -- 1069
		local _list_0 = GetProjectSearchPaths(workDir) -- 1072
		for _index_0 = 1, #_list_0 do -- 1072
			local directory = _list_0[_index_0] -- 1072
			Content:insertSearchPath(1, directory) -- 1073
		end -- 1072
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1074
			local ok, message = Director:runProjectGame(file) -- 1075
			if not ok then -- 1076
				error(message or "Could not start the project.") -- 1076
			end -- 1076
		else -- 1078
			local result -- 1078
			if kind and Path:getExt(file) == "yue" then -- 1078
				result = dofile(file) -- 1079
			else -- 1081
				result = require(file) -- 1081
			end -- 1078
			if "function" == type(result) then -- 1082
				result(entry.argument) -- 1082
			end -- 1082
		end -- 1074
		return nil -- 1083
	end, function(msg) -- 1083
		return debug.traceback(msg) -- 1085
	end) -- 1067
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1086
		return false, "superseded" -- 1086
	end -- 1086
	if not success then -- 1087
		local err = failure -- 1088
		Log("Error", err) -- 1089
		allClear() -- 1090
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1091
		local viewWidth, viewHeight -- 1092
		do -- 1092
			local _obj_0 = View.size -- 1092
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1092
		end -- 1092
		local width, height = viewWidth - 20, viewHeight - 20 -- 1093
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1094
		Director.ui:addChild((function() -- 1095
			local root = AlignNode() -- 1095
			do -- 1096
				local _obj_0 = App.bufferSize -- 1096
				width, height = _obj_0.width, _obj_0.height -- 1096
			end -- 1096
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1097
			root:onAppChange(function(settingName) -- 1098
				if settingName == "Size" then -- 1098
					do -- 1099
						local _obj_0 = App.bufferSize -- 1099
						width, height = _obj_0.width, _obj_0.height -- 1099
					end -- 1099
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1100
				end -- 1098
			end) -- 1098
			root:addChild((function() -- 1101
				local _with_0 = ScrollArea({ -- 1102
					width = width, -- 1102
					height = height, -- 1103
					paddingX = 0, -- 1104
					paddingY = 50, -- 1105
					viewWidth = height, -- 1106
					viewHeight = height -- 1107
				}) -- 1101
				root:onAlignLayout(function(w, h) -- 1109
					_with_0.position = Vec2(w / 2, h / 2) -- 1110
					w = w - 20 -- 1111
					h = h - 20 -- 1112
					_with_0.view.children.first.textWidth = w - fontSize -- 1113
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1114
				end) -- 1109
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1115
				return _with_0 -- 1101
			end)()) -- 1101
			return root -- 1095
		end)()) -- 1095
	end -- 1087
	return success, failure -- 1119
end -- 1055
_module_0["enterEntryAsync"] = enterEntryAsync -- 1055
local enterDemoEntry -- 1121
enterDemoEntry = function(entry) -- 1121
	return thread(function() -- 1121
		return enterEntryAsync(entry) -- 1121
	end) -- 1121
end -- 1121
local reloadCurrentEntry -- 1123
reloadCurrentEntry = function() -- 1123
	if currentEntry then -- 1124
		allClear() -- 1125
		return enterDemoEntry(currentEntry) -- 1126
	end -- 1124
end -- 1123
Director.clearColor = Color(0xff1a1a1a) -- 1128
local descColor = Color(0xffa1a1a1) -- 1129
local extraOperations = (function() -- 1132
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1133
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1134
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1135
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1136
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1137
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1138
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1139
	local backendValues = { -- 1140
		"auto", -- 1140
		"d3d12", -- 1140
		"opengl" -- 1140
	} -- 1140
	local methodValues = { -- 1141
		"auto", -- 1141
		"forward_plus", -- 1141
		"mobile", -- 1141
		"gl_compatibility" -- 1141
	} -- 1141
	local choiceIndex -- 1142
	choiceIndex = function(values, value) -- 1142
		for i, item in ipairs(values) do -- 1143
			if item == value then -- 1144
				return i -- 1144
			end -- 1144
		end -- 1143
		return 1 -- 1145
	end -- 1142
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1146
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1147
	local ossLicenses = nil -- 1148
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1149
	local workspaceState = { -- 1150
		failedSetFolder = false, -- 1150
		copyPathFeedbackUntil = 0 -- 1150
	} -- 1150
	local statusFlags = { -- 1151
		"NoResize", -- 1151
		"NoMove", -- 1151
		"NoCollapse", -- 1151
		"AlwaysAutoResize", -- 1151
		"NoSavedSettings" -- 1151
	} -- 1151
	local workspace -- 1158
	workspace = function(zh) -- 1158
		do -- 1159
			local themeColor = App.themeColor -- 1160
			local writablePath = config.writablePath -- 1161
			SeparatorText(zh and "工作目录" or "Workspace") -- 1162
			PushTextWrapPos(400, function() -- 1163
				return TextColored(themeColor, writablePath) -- 1164
			end) -- 1163
			if not isDesktop then -- 1165
				goto skipSetting -- 1165
			end -- 1165
			if Button(zh and "复制路径" or "Copy Path") then -- 1166
				App:setClipboardText(writablePath) -- 1167
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1168
			end -- 1166
			SameLine() -- 1169
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1170
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1171
					workspaceState.missingWorkspace = nil -- 1172
					if App.platform == "Windows" then -- 1173
						App:openURL(writablePath) -- 1174
					else -- 1176
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1176
							return string.format("%%%02X", char:byte()) -- 1176
						end) -- 1176
						App:openURL("file://" .. encodedPath) -- 1177
					end -- 1173
				else -- 1179
					workspaceState.missingWorkspace = writablePath -- 1179
				end -- 1171
			end -- 1170
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1180
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1181
			end -- 1180
			if workspaceState.missingWorkspace ~= writablePath then -- 1182
				workspaceState.missingWorkspace = nil -- 1182
			end -- 1182
			if workspaceState.missingWorkspace then -- 1183
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1184
			end -- 1183
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1185
			if Button(zh and "改变目录" or "Set Folder") then -- 1186
				chooseWorkspace(function(result) -- 1187
					if result.code == "INVALID_WORKSPACE" then -- 1188
						workspaceState.failedSetFolder = true -- 1188
					end -- 1188
				end) -- 1187
			end -- 1186
			if workspaceState.failedSetFolder then -- 1189
				workspaceState.failedSetFolder = false -- 1190
				OpenPopup(popupName) -- 1191
			end -- 1189
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1192
			BeginPopupModal(popupName, statusFlags, function() -- 1193
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1194
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1195
					return CloseCurrentPopup() -- 1196
				end -- 1195
			end) -- 1193
			SameLine() -- 1197
			if Button(zh and "使用默认" or "Use Default") then -- 1198
				setWorkspace(Content.appPath) -- 1199
			end -- 1198
			Separator() -- 1200
			::skipSetting:: -- 1201
		end -- 1159
	end -- 1158
	local licenses -- 1202
	licenses = function(zh) -- 1202
		if isOSSLicenseExist then -- 1203
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1204
				if not ossLicenses then -- 1205
					local licenseText = Content:load("LICENSES") -- 1206
					if licenseText then -- 1206
						local GSplit -- 1207
						do -- 1207
							local _obj_0 = require("Utils") -- 1207
							GSplit = _obj_0.GSplit -- 1207
						end -- 1207
						ossLicenses = { } -- 1208
						licenseText = licenseText:gsub("\r\n", "\n") -- 1209
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1210
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1211
							if name then -- 1211
								ossLicenses[#ossLicenses + 1] = { -- 1212
									name, -- 1212
									text -- 1212
								} -- 1212
							end -- 1211
						end -- 1210
					end -- 1206
				end -- 1205
				if ossLicenses then -- 1213
					OpenPopup(ossLicensePopup) -- 1213
				end -- 1213
			end -- 1204
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1214
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1215
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1216
			return PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1217
				return BeginPopupModal(ossLicensePopup, true, { -- 1220
					"NoSavedSettings" -- 1220
				}, function() -- 1221
					for _index_0 = 1, #ossLicenses do -- 1222
						local _des_0 = ossLicenses[_index_0] -- 1222
						local firstLine, text = _des_0[1], _des_0[2] -- 1222
						local name, license = firstLine:match("(.+): (.+)") -- 1224
						if name then -- 1224
							TextColored(themeColor, name) -- 1225
							SameLine() -- 1226
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1227
								return TextWrapped(text) -- 1227
							end) -- 1227
						end -- 1224
					end -- 1222
				end) -- 1217
			end) -- 1217
		end -- 1203
	end -- 1202
	return function(section) -- 1230
		local zh = useChinese -- 1231
		if section == "workspace" then -- 1232
			return workspace(zh) -- 1232
		end -- 1232
		if section == "about" then -- 1233
			return licenses(zh) -- 1233
		end -- 1233
		if section == "storage" then -- 1234
			return renderAgentStorage(zh) -- 1234
		end -- 1234
		if isDesktop then -- 1235
			if windowsRenderer then -- 1236
				local _, active, actual = windowsRenderer() -- 1237
				local gl = active:match("^OpenGL") -- 1238
				local needs -- 1239
				needs = function(backend) -- 1239
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1239
				end -- 1239
				local rdSuffix = gl and needs("D3D12") or "" -- 1240
				local glSuffix = gl and "" or needs("OpenGL") -- 1241
				local labels = { -- 1242
					zh and "跟随工程" or "Project", -- 1242
					"Forward+", -- 1242
					"Mobile", -- 1242
					"Compatibility" -- 1242
				} -- 1242
				do -- 1243
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1243
						zh and "自动" or "Auto", -- 1243
						"D3D12", -- 1243
						"OpenGL" -- 1243
					}) -- 1243
					if changed then -- 1243
						config.windowsRenderer = backendValues[index] -- 1244
					end -- 1243
				end -- 1243
				do -- 1245
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1245
						labels[1], -- 1245
						labels[2] .. rdSuffix, -- 1245
						labels[3] .. rdSuffix, -- 1245
						labels[4] .. glSuffix -- 1245
					}) -- 1245
					if changed then -- 1245
						config.godotRenderingMethod = methodValues[index] -- 1246
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1247
					end -- 1245
				end -- 1245
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1248
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1249
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1250
			end -- 1236
			local alwaysOnTop = config.alwaysOnTop -- 1251
			do -- 1252
				local changed -- 1252
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1252
				if changed then -- 1252
					App.alwaysOnTop = alwaysOnTop -- 1253
					config.alwaysOnTop = alwaysOnTop -- 1254
				end -- 1252
			end -- 1252
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1255
			do -- 1256
				local changed -- 1256
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1256
				if changed then -- 1256
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1257
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1258
				end -- 1256
			end -- 1256
			SameLine() -- 1259
			TextColored(descColor, "(?)") -- 1260
			if IsItemHovered() then -- 1261
				BeginTooltip(function() -- 1262
					return PushTextWrapPos(360, function() -- 1263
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1264
					end) -- 1263
				end) -- 1262
			end -- 1261
		end -- 1235
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1279
		do -- 1283
			local changed -- 1283
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1283
			if changed then -- 1283
				config.showPreview = showPreview -- 1284
				updateEntries() -- 1285
				if not showPreview then -- 1286
					thread(function() -- 1287
						collectgarbage() -- 1288
						return Cache:removeUnused("Texture") -- 1289
					end) -- 1287
				end -- 1286
			end -- 1283
		end -- 1283
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1290
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1291
			if changed then -- 1291
				config.webIDEEnabled = webIDEEnabled -- 1292
				App.webIDEEnabled = webIDEEnabled -- 1293
			end -- 1291
		end -- 1290
		workspace(zh) -- 1294
		renderAgentStorage(zh) -- 1295
		licenses(zh) -- 1296
		if not App.debugging then -- 1297
			return -- 1297
		end -- 1297
		return TreeNode(zh and "开发操作" or "Development", function() -- 1298
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1299
				OpenPopup("build") -- 1299
			end -- 1299
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1300
				return BeginPopup("build", function() -- 1300
					if Selectable(zh and "编译" or "Compile") then -- 1301
						doCompile(false) -- 1301
					end -- 1301
					Separator() -- 1302
					if Selectable(zh and "压缩" or "Minify") then -- 1303
						doCompile(true) -- 1303
					end -- 1303
					Separator() -- 1304
					if Selectable(zh and "清理" or "Clean") then -- 1305
						return doClean() -- 1305
					end -- 1305
				end) -- 1300
			end) -- 1300
			if isInEntry then -- 1306
				if waitForWebStart then -- 1307
					BeginDisabled(function() -- 1308
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1308
					end) -- 1308
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1309
					reloadDevEntry() -- 1310
				end -- 1307
			end -- 1306
			do -- 1311
				local changed -- 1311
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1311
				if changed then -- 1311
					View.scale = scaleContent and screenScale or 1 -- 1312
				end -- 1311
			end -- 1311
			do -- 1313
				local changed -- 1313
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1313
				if changed then -- 1313
					config.engineDev = engineDev -- 1314
				end -- 1313
			end -- 1313
			do -- 1315
				local changed -- 1315
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1315
				if changed then -- 1315
					config.webIDETourCompleted = webIDETourCompleted -- 1316
				end -- 1315
			end -- 1315
			if testingThread then -- 1317
				return BeginDisabled(function() -- 1318
					return Button(zh and "开始自动测试" or "Test automatically") -- 1318
				end) -- 1318
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1319
				testingThread = thread(function() -- 1320
					local _ <close> = setmetatable({ }, { -- 1321
						__close = function() -- 1321
							allClear() -- 1322
							testingThread = nil -- 1323
							isInEntry = true -- 1324
							currentEntry = nil -- 1325
							return print("Testing done!") -- 1326
						end -- 1321
					}) -- 1321
					for _, entry in ipairs(allEntries) do -- 1327
						allClear() -- 1328
						print("Start " .. tostring(entry.entryName)) -- 1329
						enterDemoEntry(entry) -- 1330
						sleep(2) -- 1331
						print("Stop " .. tostring(entry.entryName)) -- 1332
					end -- 1327
				end) -- 1320
			end -- 1317
		end) -- 1298
	end -- 1230
end)() -- 1132
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1335
local iconTex = nil -- 1336
Director.systemScheduler:schedule(once(function() -- 1337
	if Cache:loadAsync(icon) then -- 1337
		iconTex = Texture2D(icon) -- 1337
	end -- 1337
end)) -- 1337
local webStatus = nil -- 1339
local urlClicked = nil -- 1340
local authCode = string.format("%06d", math.random(0, 999999)) -- 1342
local authCodeExpiresAt = os.time() + 30.0 -- 1344
local invalidateAuthCode -- 1345
invalidateAuthCode = function() -- 1345
	authCode = string.format("%06d", math.random(0, 999999)) -- 1346
	authCodeExpiresAt = os.time() + 30.0 -- 1347
end -- 1345
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1345
local getAuthCode -- 1348
getAuthCode = function() -- 1348
	if os.time() >= authCodeExpiresAt then -- 1349
		invalidateAuthCode() -- 1349
	end -- 1349
	return authCode -- 1350
end -- 1348
_module_0["getAuthCode"] = getAuthCode -- 1348
local AuthSession -- 1352
do -- 1352
	local pending = nil -- 1353
	local session = nil -- 1354
	AuthSession = { -- 1356
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1356
			pending = { -- 1358
				sessionId = sessionId, -- 1358
				confirmCode = confirmCode, -- 1359
				expiresAt = expiresAt, -- 1360
				ttl = ttl, -- 1361
				approved = false -- 1362
			} -- 1357
		end, -- 1356
		getPending = function() -- 1364
			return pending -- 1364
		end, -- 1364
		approvePending = function(sessionId) -- 1366
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1367
				pending.approved = true -- 1368
				return true -- 1369
			end -- 1367
			return false -- 1370
		end, -- 1366
		clearPending = function() -- 1372
			pending = nil -- 1372
		end, -- 1372
		setSession = function(sessionId, sessionSecret) -- 1374
			session = { -- 1376
				sessionId = sessionId, -- 1376
				sessionSecret = sessionSecret -- 1377
			} -- 1375
		end, -- 1374
		getSession = function() -- 1379
			return session -- 1379
		end -- 1379
	} -- 1355
end -- 1352
_module_0["AuthSession"] = AuthSession -- 1352
local transparant = Color(0x0) -- 1382
local windowFlags = { -- 1383
	"NoTitleBar", -- 1383
	"NoResize", -- 1383
	"NoMove", -- 1383
	"NoCollapse", -- 1383
	"NoSavedSettings", -- 1383
	"NoFocusOnAppearing", -- 1383
	"NoBringToFrontOnFocus" -- 1383
} -- 1383
local statusFlags = { -- 1392
	"NoTitleBar", -- 1392
	"NoResize", -- 1392
	"NoMove", -- 1392
	"NoCollapse", -- 1392
	"AlwaysAutoResize", -- 1392
	"NoSavedSettings" -- 1392
} -- 1392
local displayWindowFlags = { -- 1400
	"NoDecoration", -- 1400
	"NoSavedSettings", -- 1400
	"NoMove", -- 1400
	"NoScrollWithMouse", -- 1400
	"AlwaysAutoResize", -- 1400
	"NoFocusOnAppearing" -- 1400
} -- 1400
local shutdownEngine -- 1408
shutdownEngine = function() -- 1408
	allClear() -- 1409
	App.devMode = false -- 1410
	return App:shutdown() -- 1411
end -- 1408
allEntries.trashProject = function(workDir, fileName) -- 1414
	for _index_0 = 1, #gamesInDev do -- 1416
		local game = gamesInDev[_index_0] -- 1416
		local path = game.projectPath -- 1417
		if not (path == workDir and game.fileName == fileName) then -- 1418
			goto _continue_0 -- 1418
		end -- 1418
		local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1419
		local resolved = Path:resolveWithin(path, Content.writablePath) -- 1420
		if resolved == "" or resolved == root or not Content:isdir(path) then -- 1421
			return false -- 1421
		end -- 1421
		if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1422
			return false -- 1422
		end -- 1422
		local trash = Path(Content.writablePath, ".trash") -- 1423
		local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1425
		if Path:resolveWithin(target, Content.writablePath) == "" then -- 1426
			return false -- 1426
		end -- 1426
		if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1427
			return false -- 1427
		end -- 1427
		if Content:exist(target) then -- 1428
			return false -- 1428
		end -- 1428
		if not Content:move(path, target) then -- 1429
			return false -- 1429
		end -- 1429
		updateEntries() -- 1430
		do -- 1431
			return true -- 1431
		end -- 1431
		::_continue_0:: -- 1417
	end -- 1416
	return false -- 1432
end -- 1414
do -- 1434
	local _val_0 = App.platform -- 1434
	allEntries.nativeHome = "Windows" == _val_0 or "macOS" == _val_0 -- 1434
end -- 1434
local isWorkbenchTool -- 1435
isWorkbenchTool = function() -- 1435
	return currentEntry and currentEntry.fromWorkbench == true -- 1435
end -- 1435
_module_0["isWorkbenchTool"] = isWorkbenchTool -- 1435
allEntries.starting = allEntries.nativeHome and App.webIDEEnabled -- 1436
local isStarting -- 1437
isStarting = function() -- 1437
	return allEntries.starting -- 1437
end -- 1437
_module_0["isStarting"] = isStarting -- 1437
local showWorkbench -- 1438
showWorkbench = function(page) -- 1438
	allEntries.starting = false -- 1439
	allEntries.homePage = page == "agent" and 4 or 1 -- 1440
	return emit("AppWebView", "/ide/hide", true) -- 1441
end -- 1438
_module_0["showWorkbench"] = showWorkbench -- 1438
local takeWorkbenchProject -- 1443
takeWorkbenchProject = function() -- 1443
	local request = allEntries.editorRequest -- 1444
	allEntries.editorRequest = nil -- 1445
	return request or { } -- 1446
end -- 1443
_module_0["takeWorkbenchProject"] = takeWorkbenchProject -- 1443
allEntries.openEditor = function(root, create, intent) -- 1448
	allEntries.editorRequest = { -- 1449
		root = root, -- 1449
		create = create, -- 1449
		intent = intent -- 1449
	} -- 1449
	emit("AppWebView", "/ide/show", true) -- 1450
	return emit("AppWS", "Send", json.encode({ -- 1451
		name = "WorkbenchProject" -- 1451
	})) -- 1451
end -- 1448
local _anon_func_3 = function(tool) -- 1462
	local _tab_0 = { } -- 1462
	local _idx_0 = 1 -- 1462
	for _key_0, _value_0 in pairs(tool) do -- 1462
		if _idx_0 == _key_0 then -- 1462
			_tab_0[#_tab_0 + 1] = _value_0 -- 1462
			_idx_0 = _idx_0 + 1 -- 1462
		else -- 1462
			_tab_0[_key_0] = _value_0 -- 1462
		end -- 1462
	end -- 1462
	_tab_0.fromWorkbench = true -- 1462
	return _tab_0 -- 1462
end -- 1462
if allEntries.nativeHome then -- 1452
	allEntries.workbench = oldRequire("Script.Dev.Workbench")({ -- 1454
		config = config, -- 1454
		icon = icon, -- 1454
		flags = windowFlags, -- 1454
		title = getEntryTitle, -- 1455
		code = getAuthCode, -- 1456
		settings = extraOperations, -- 1457
		refresh = updateEntries, -- 1458
		trashProject = allEntries.trashProject, -- 1459
		choose = chooseWorkspace, -- 1460
		open = allEntries.openEditor, -- 1461
		run = function(tool) -- 1462
			return enterDemoEntry(_anon_func_3(tool)) -- 1462
		end, -- 1462
		community = function() -- 1463
			return oldRequire("Script.Tools.ResourceDownloader.View").createCatalog(function(root, run) -- 1463
				return allEntries.openEditor(root, nil, (run and "communityRun" or "communityOpen")) -- 1464
			end) -- 1463
		end -- 1463
	}) -- 1453
end -- 1452
local _anon_func_4 = function(allEntries, currentIndex) -- 1546
	if currentIndex > 1 then -- 1546
		return allEntries[currentIndex - 1] -- 1547
	else -- 1549
		return allEntries[#allEntries] -- 1549
	end -- 1546
end -- 1546
local _anon_func_5 = function(allEntries, currentIndex) -- 1553
	if currentIndex < #allEntries then -- 1553
		return allEntries[currentIndex + 1] -- 1554
	else -- 1556
		return allEntries[1] -- 1556
	end -- 1553
end -- 1553
local _anon_func_6 = function(allEntries) -- 1596
	local _val_0 = allEntries.urlHandlerState -- 1596
	return "other" == _val_0 or "error" == _val_0 -- 1596
end -- 1596
do -- 1467
	local returnPos = Vec2(10, 10) -- 1468
	local returnSize = Vec2(144, 32) -- 1469
	local dragStart = nil -- 1470
	local gamepadInputWindowFlags = { -- 1471
		"NoDecoration", -- 1471
		"NoSavedSettings", -- 1471
		"NoMove", -- 1471
		"NoScrollbar", -- 1471
		"NoScrollWithMouse", -- 1471
		"NoFocusOnAppearing", -- 1471
		"NoBringToFrontOnFocus" -- 1471
	} -- 1471
	local initFooter = true -- 1480
	local gamepadInputFocused = false -- 1481
	footerWindow = threadLoop(function() -- 1482
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1483
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1484
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1485
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1486
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1487
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1488
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1489
		if mobileMode then -- 1490
			return -- 1490
		end -- 1490
		local zh = useChinese -- 1491
		if currentEntry and currentEntry.returnToEditor then -- 1492
			local width, height -- 1493
			do -- 1493
				local _obj_0 = App.visualSize -- 1493
				width, height = _obj_0.width, _obj_0.height -- 1493
			end -- 1493
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1494
			return PushStyleVar("WindowPadding", Vec2.zero, function() -- 1495
				SetNextWindowBgAlpha(0) -- 1496
				SetNextWindowPos(returnPos, "Always") -- 1497
				SetNextWindowSize(returnSize, "Always") -- 1498
				return Begin("##ReturnToEditor", windowFlags, function() -- 1499
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1500
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1501
						dragStart = dragStart or returnPos -- 1502
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1503
					elseif dragStart then -- 1504
						dragStart = nil -- 1505
					elseif clicked then -- 1506
						if App.webIDEEnabled then -- 1507
							return emit("AppWebView", "/ide/show", true) -- 1507
						end -- 1507
					end -- 1501
				end) -- 1499
			end) -- 1495
		end -- 1492
		if isInEntry and allEntries.nativeHome and App.webIDEEnabled then -- 1508
			return -- 1509
		end -- 1508
		if HttpServer.wsConnectionCount > 0 and not allEntries.nativeHome then -- 1510
			return -- 1511
		end -- 1510
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1512
			if App.platform == "Emscripten" then -- 1513
				stop() -- 1515
			else -- 1517
				shutdownEngine() -- 1517
			end -- 1513
		end -- 1512
		do -- 1518
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1519
			if ctrl and Keyboard:isKeyDown("Q") then -- 1520
				stop() -- 1521
			end -- 1520
			if ctrl and Keyboard:isKeyDown("Z") then -- 1522
				reloadCurrentEntry() -- 1523
			end -- 1522
			if ctrl and Keyboard:isKeyDown(",") then -- 1524
				if showFooter then -- 1525
					showStats = not showStats -- 1525
				else -- 1525
					showStats = true -- 1525
				end -- 1525
				showFooter = true -- 1526
				config.showFooter = showFooter -- 1527
				config.showStats = showStats -- 1528
			end -- 1524
			if ctrl and Keyboard:isKeyDown(".") then -- 1529
				if showFooter then -- 1530
					showConsole = not showConsole -- 1530
				else -- 1530
					showConsole = true -- 1530
				end -- 1530
				showFooter = true -- 1531
				config.showFooter = showFooter -- 1532
				config.showConsole = showConsole -- 1533
			end -- 1529
			if ctrl and Keyboard:isKeyDown("/") then -- 1534
				showFooter = not showFooter -- 1535
				config.showFooter = showFooter -- 1536
			end -- 1534
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1537
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1538
			local currentIndex = nil -- 1539
			for i, entry in ipairs(allEntries) do -- 1540
				if currentEntry == entry then -- 1541
					currentIndex = i -- 1542
				end -- 1541
			end -- 1540
			if left then -- 1543
				allClear() -- 1544
				if currentIndex == nil then -- 1545
					currentIndex = #allEntries + 1 -- 1545
				end -- 1545
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1546
			end -- 1543
			if right then -- 1550
				allClear() -- 1551
				if currentIndex == nil then -- 1552
					currentIndex = 0 -- 1552
				end -- 1552
				enterDemoEntry(_anon_func_5(allEntries, currentIndex)) -- 1553
			end -- 1550
		end -- 1518
		if not showEntry then -- 1557
			return -- 1557
		end -- 1557
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1559
			reloadDevEntry() -- 1563
		end -- 1559
		if initFooter then -- 1564
			initFooter = false -- 1565
		end -- 1564
		local width, height -- 1567
		do -- 1567
			local _obj_0 = App.visualSize -- 1567
			width, height = _obj_0.width, _obj_0.height -- 1567
		end -- 1567
		if isInEntry then -- 1568
			gamepadInputFocused = false -- 1569
		else -- 1571
			SetNextWindowBgAlpha(0.0) -- 1571
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1572
			SetNextWindowPos(Vec2.zero, "Always") -- 1573
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1574
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1575
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1576
						if not gamepadInputFocused then -- 1577
							SetWindowFocus("DoraGamepadInput") -- 1578
							gamepadInputFocused = true -- 1579
						end -- 1577
					end) -- 1576
				end) -- 1575
			end) -- 1574
		end -- 1568
		if isInEntry or showFooter then -- 1581
			SetNextWindowSize(Vec2(width, 50)) -- 1582
			SetNextWindowPos(Vec2(0, height - 50)) -- 1583
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1584
				return PushStyleVar("WindowRounding", 0, function() -- 1585
					return Begin("Footer", windowFlags, function() -- 1586
						Separator() -- 1587
						if iconTex then -- 1588
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1589
								showStats = not showStats -- 1590
								config.showStats = showStats -- 1591
							end -- 1589
							SameLine() -- 1592
						end -- 1588
						if Button(">_", Vec2(30, 30)) then -- 1593
							showConsole = not showConsole -- 1594
							config.showConsole = showConsole -- 1595
						end -- 1593
						if App.platform == "Windows" and _anon_func_6(allEntries) then -- 1596
							SameLine() -- 1597
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1598
								emit("AppURLHandler", "register") -- 1599
							end -- 1598
						end -- 1596
						if isInEntry and updateState.available then -- 1600
							SameLine() -- 1601
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1602
								allClear() -- 1603
								enterDemoEntry({ -- 1605
									entryName = "SelfUpdater", -- 1605
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1606
								}) -- 1604
							end -- 1602
						end -- 1600
						if not isInEntry then -- 1607
							SameLine() -- 1608
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1609
							local currentIndex = nil -- 1610
							for i, entry in ipairs(allEntries) do -- 1611
								if currentEntry == entry then -- 1612
									currentIndex = i -- 1613
								end -- 1612
							end -- 1611
							if currentIndex then -- 1614
								if currentIndex > 1 then -- 1615
									SameLine() -- 1616
									if Button("<<", Vec2(30, 30)) then -- 1617
										allClear() -- 1618
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1619
									end -- 1617
								end -- 1615
								if currentIndex < #allEntries then -- 1620
									SameLine() -- 1621
									if Button(">>", Vec2(30, 30)) then -- 1622
										allClear() -- 1623
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1624
									end -- 1622
								end -- 1620
							end -- 1614
							SameLine() -- 1625
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1626
								reloadCurrentEntry() -- 1627
							end -- 1626
							if back then -- 1628
								allClear() -- 1629
								isInEntry = true -- 1630
								currentEntry = nil -- 1631
							end -- 1628
						end -- 1607
					end) -- 1586
				end) -- 1585
			end) -- 1584
		end -- 1581
		if isInEntry then -- 1633
			local showURL = true -- 1634
			local webIDEWidth -- 1635
			do -- 1635
				local base -- 1636
				if updateState.available then -- 1636
					base = 460 -- 1636
				else -- 1636
					base = 360 -- 1636
				end -- 1636
				local extra = 35 -- 1637
				webIDEWidth = base + extra -- 1638
			end -- 1635
			if width < webIDEWidth then -- 1639
				showURL = false -- 1639
			end -- 1639
			SetNextWindowBgAlpha(0.0) -- 1640
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1641
			Begin("Web IDE", displayWindowFlags, function() -- 1642
				local pending = AuthSession.getPending() -- 1643
				if pending and os.time() >= pending.expiresAt then -- 1644
					pending = nil -- 1644
				end -- 1644
				local hovered = false -- 1645
				if not pending and showURL then -- 1646
					do -- 1647
						local url -- 1647
						if webStatus ~= nil then -- 1647
							url = webStatus.url -- 1647
						end -- 1647
						if url then -- 1647
							if isDesktop and not config.fullScreen then -- 1648
								if urlClicked then -- 1649
									BeginDisabled(function() -- 1650
										return Button(url) -- 1650
									end) -- 1650
								elseif Button(url) then -- 1651
									urlClicked = once(function() -- 1652
										return sleep(5) -- 1652
									end) -- 1652
									App:openURL("http://localhost:8866") -- 1653
								end -- 1649
							else -- 1655
								TextColored(descColor, url) -- 1655
							end -- 1648
						else -- 1657
							TextColored(descColor, zh and '不可用' or 'not available') -- 1657
						end -- 1647
					end -- 1647
					hovered = IsItemHovered() -- 1658
				else -- 1660
					TextColored(descColor, "(?)") -- 1660
					hovered = IsItemHovered() -- 1661
				end -- 1646
				SameLine() -- 1662
				local themeColor = App.themeColor -- 1663
				if pending then -- 1664
					if not pending.approved then -- 1665
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1666
						local ttl = pending.ttl or 1 -- 1667
						PushStyleColor("Text", themeColor, function() -- 1668
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1669
							hovered = hovered or IsItemHovered() -- 1670
						end) -- 1668
						SameLine() -- 1671
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1672
							AuthSession.approvePending(pending.sessionId) -- 1673
						end -- 1672
						if hovered then -- 1674
							return BeginTooltip(function() -- 1675
								return PushTextWrapPos(280, function() -- 1676
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1677
								end) -- 1676
							end) -- 1675
						end -- 1674
					end -- 1665
				else -- 1679
					PushStyleColor("Text", themeColor, function() -- 1679
						local code = getAuthCode() -- 1680
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1681
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1682
						hovered = hovered or IsItemHovered() -- 1683
					end) -- 1679
					if hovered then -- 1684
						return BeginTooltip(function() -- 1685
							return PushTextWrapPos(280, function() -- 1686
								local url -- 1687
								if webStatus ~= nil then -- 1687
									url = webStatus.url -- 1687
								end -- 1687
								if url then -- 1687
									local address -- 1688
									if showURL then -- 1688
										address = "Web IDE" -- 1688
									else -- 1688
										address = url -- 1688
									end -- 1688
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1689
								else -- 1691
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1691
								end -- 1687
							end) -- 1686
						end) -- 1685
					end -- 1684
				end -- 1664
			end) -- 1642
		end -- 1633
		if not isInEntry then -- 1692
			SetNextWindowSize(Vec2(50, 50)) -- 1693
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1694
			PushStyleColor("WindowBg", transparant, function() -- 1695
				return Begin("Show", displayWindowFlags, function() -- 1695
					if width >= 370 then -- 1696
						local changed -- 1697
						changed, showFooter = Checkbox("##dev", showFooter) -- 1697
						if changed then -- 1697
							config.showFooter = showFooter -- 1698
						end -- 1697
					end -- 1696
				end) -- 1695
			end) -- 1695
		end -- 1692
		if isInEntry or showFooter then -- 1700
			if showStats then -- 1701
				PushStyleVar("WindowRounding", 0, function() -- 1702
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1703
					SetNextWindowSize(Vec2(0, height - 50)) -- 1704
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1705
					config.showStats = showStats -- 1706
				end) -- 1702
			end -- 1701
			if showConsole then -- 1707
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1708
				return PushStyleVar("WindowRounding", 6, function() -- 1709
					return ShowConsole() -- 1710
				end) -- 1709
			end -- 1707
		end -- 1700
	end) -- 1482
end -- 1467
do -- 1713
	local MaxWidth <const> = 960 -- 1714
	local checkIdle -- 1719
	if (function() -- 1719
		local _val_0 = App.platform -- 1719
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1719
	end)() then -- 1719
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1720
		checkIdle = function() -- 1721
			local now = App.runningTime -- 1722
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1723
			local pending = AuthSession.getPending() -- 1724
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1725
				lastInput = now -- 1729
			end -- 1725
			lastPos, lastScroll = pos, scroll -- 1730
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1731
				return emit("AppWebIDEIdle") -- 1732
			end -- 1731
		end -- 1721
	end -- 1719
	local toolOpen = false -- 1734
	local filterText = nil -- 1735
	allEntries.anyEntryMatched = false -- 1736
	allEntries.match = function(name) -- 1737
		local res = not filterText or name:lower():match(filterText) -- 1738
		if res then -- 1739
			allEntries.anyEntryMatched = true -- 1739
		end -- 1739
		return res -- 1740
	end -- 1737
	allEntries.thinSep = function() -- 1742
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1742
			return ImGui.SeparatorText("") -- 1742
		end) -- 1742
	end -- 1742
	entryWindow = threadLoop(function() -- 1744
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1745
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1746
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1747
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1748
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1749
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1750
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1751
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1752
		local connected = syncWebIDEControl() -- 1753
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1755
			if not allEntries.pendingPackagePath then -- 1756
				local path = App:takeReceivedFile() -- 1757
				if path ~= "" then -- 1758
					allEntries.pendingPackagePath = path -- 1758
				end -- 1758
			end -- 1756
			if allEntries.pendingPackagePath then -- 1759
				allEntries.mobileControl.pendingUIMode = true -- 1759
			end -- 1759
		end -- 1755
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1761
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1762
			allEntries.mobileControl.pendingUIMode = nil -- 1763
			applyUIMode(nextMode) -- 1764
		end -- 1761
		if mobileMode and not connected then -- 1765
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1766
				local _list_0 = getMobileFeedEntries() -- 1767
				for _index_0 = 1, #_list_0 do -- 1767
					local entry = _list_0[_index_0] -- 1767
					if entry.fileName == allEntries.importFocusedFile then -- 1768
						feedHost:emit("RestoreFeedEntry", entry) -- 1769
						allEntries.importReveal = false -- 1770
						break -- 1771
					end -- 1768
				end -- 1767
			end -- 1766
			if isInEntry and not feedHost then -- 1772
				applyUIMode(true) -- 1772
			end -- 1772
			return -- 1773
		end -- 1765
		if App.fpsLimited ~= config.fpsLimited then -- 1774
			config.fpsLimited = App.fpsLimited -- 1775
		end -- 1774
		if App.targetFPS ~= config.targetFPS then -- 1776
			config.targetFPS = App.targetFPS -- 1777
		end -- 1776
		if View.vsync ~= config.vsync then -- 1778
			config.vsync = View.vsync -- 1779
		end -- 1778
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1780
			config.fixedFPS = Director.scheduler.fixedFPS -- 1781
		end -- 1780
		if Director.profilerSending ~= config.webProfiler then -- 1782
			config.webProfiler = Director.profilerSending -- 1783
		end -- 1782
		if urlClicked then -- 1784
			local _, result = coroutine.resume(urlClicked) -- 1785
			if result then -- 1786
				coroutine.close(urlClicked) -- 1787
				urlClicked = nil -- 1788
			end -- 1786
		end -- 1784
		if not isInEntry then -- 1789
			return -- 1789
		end -- 1789
		if allEntries.nativeHome and App.webIDEEnabled then -- 1790
			local state = oldRequire("Dev.ImportIDE").getNativeState() -- 1791
			if state == "failed" or state == "hidden" then -- 1792
				allEntries.starting = false -- 1792
			end -- 1792
			if state == "visible" or allEntries.starting then -- 1793
				return -- 1793
			end -- 1793
			allEntries.workbench(gamesInDev, doraTools, webStatus, iconTex, allEntries.homePage) -- 1794
			allEntries.homePage = nil -- 1795
			return -- 1796
		end -- 1790
		local zh = useChinese -- 1797
		local themeColor = App.themeColor -- 1798
		if connected then -- 1799
			if checkIdle then -- 1800
				emit("AppWebIDEIdle") -- 1800
			end -- 1800
			local width, height -- 1801
			do -- 1801
				local _obj_0 = App.visualSize -- 1801
				width, height = _obj_0.width, _obj_0.height -- 1801
			end -- 1801
			SetNextWindowBgAlpha(0.5) -- 1802
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1803
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1804
				Separator() -- 1805
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1806
				if iconTex then -- 1807
					Image(icon, Vec2(24, 24)) -- 1808
					SameLine() -- 1809
				end -- 1807
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1810
				TextColored(descColor, slogon) -- 1811
				return Separator() -- 1812
			end) -- 1804
			return -- 1813
		end -- 1799
		if not showEntry then -- 1814
			return -- 1814
		end -- 1814
		local fullWidth, height -- 1815
		do -- 1815
			local _obj_0 = App.visualSize -- 1815
			fullWidth, height = _obj_0.width, _obj_0.height -- 1815
		end -- 1815
		local width = math.min(MaxWidth, fullWidth) -- 1816
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1817
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1818
		SetNextWindowPos(Vec2.zero) -- 1819
		SetNextWindowBgAlpha(0) -- 1820
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1821
		do -- 1822
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1823
				return Begin("Dora Dev", windowFlags, function() -- 1824
					Dummy(Vec2(fullWidth - 20, 0)) -- 1825
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1826
					SameLine() -- 1827
					if Button(zh and "Go 模式" or "Go Mode") then -- 1828
						setUIMode("mobile") -- 1829
					end -- 1828
					if fullWidth >= 540 then -- 1830
						SameLine() -- 1831
						Dummy(Vec2(fullWidth - 540, 0)) -- 1832
						SameLine() -- 1833
						SetNextItemWidth(zh and -95 or -140) -- 1834
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1835
							"AutoSelectAll" -- 1835
						}) then -- 1835
							config.filter = filterBuf.text -- 1836
							allEntries.importFocusedFile = nil -- 1837
							allEntries.importReveal = false -- 1838
						end -- 1835
						SameLine() -- 1839
						if Button(zh and '下载' or 'Download') then -- 1840
							ImGui.OpenPopup("project-download") -- 1840
						end -- 1840
						ImGui.BeginPopup("project-download", function() -- 1841
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1842
								emit("RepositoryImport", nil) -- 1843
							end -- 1842
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1844
								allClear() -- 1845
								return enterDemoEntry({ -- 1847
									entryName = "ResourceDownloader", -- 1847
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1848
								}) -- 1846
							end -- 1844
						end) -- 1841
					end -- 1830
					return Separator() -- 1849
				end) -- 1824
			end) -- 1823
		end -- 1822
		allEntries.anyEntryMatched = false -- 1851
		SetNextWindowPos(Vec2(0, 50)) -- 1852
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1853
		local scrollbarSize <const> = 25 -- 1855
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1856
		do -- 1857
			return PushStyleColor("WindowBg", transparant, function() -- 1858
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1859
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1860
						return PushStyleVar("Alpha", 1, function() -- 1861
							return Begin("Content", windowFlags, function() -- 1862
								local DemoViewWidth <const> = 220 -- 1863
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1864
								if filterText then -- 1865
									filterText = filterText:lower() -- 1865
								end -- 1865
								if App.platform == "Emscripten" then -- 1866
									Dora.globals.webProjects.draw(zh, themeColor) -- 1867
									allEntries.anyEntryMatched = true -- 1868
								end -- 1866
								if #gamesInDev > 0 then -- 1869
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1870
									Columns(columns, false) -- 1871
									local realViewWidth = GetColumnWidth() - 50 -- 1872
									for _index_0 = 1, #gamesInDev do -- 1873
										local game = gamesInDev[_index_0] -- 1873
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1874
										local displayName = getEntryTitle(game) -- 1882
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1883
											allEntries.anyEntryMatched = true -- 1884
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1885
											SameLine() -- 1886
											if allEntries.importFocusedFile == fileName then -- 1887
												PushStyleColor("Text", themeColor, function() -- 1888
													return TextWrapped(displayName) -- 1888
												end) -- 1888
											else -- 1890
												TextWrapped(displayName) -- 1890
											end -- 1887
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1891
												ImGui.SetScrollHereY(0.5) -- 1892
												allEntries.importReveal = false -- 1893
											end -- 1891
											if columns > 1 then -- 1894
												if bannerFile and bannerTex then -- 1895
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1896
													local displayWidth <const> = realViewWidth -- 1897
													texHeight = displayWidth * texHeight / texWidth -- 1898
													texWidth = displayWidth -- 1899
													Dummy(Vec2.zero) -- 1900
													SameLine() -- 1901
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1902
												end -- 1895
											else -- 1904
												if bannerFile and bannerTex then -- 1904
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1905
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1906
													local sizing = 0.8 -- 1907
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1908
													texWidth = displayWidth * sizing -- 1909
													if texWidth > 500 then -- 1910
														sizing = 0.6 -- 1911
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1912
														texWidth = displayWidth * sizing -- 1913
													end -- 1910
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1914
													Dummy(Vec2(padding, 0)) -- 1915
													SameLine() -- 1916
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1917
												end -- 1904
											end -- 1894
											if game.needsBuild then -- 1918
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1919
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1920
												enterDemoEntry(game) -- 1921
											end -- 1918
											if #tests == 0 and #examples == 0 then -- 1922
												allEntries.thinSep() -- 1923
											end -- 1922
											NextColumn() -- 1924
										end -- 1883
										local showSep = false -- 1925
										if #examples > 0 then -- 1926
											local showExample = false -- 1927
											for _index_1 = 1, #examples do -- 1928
												local _des_0 = examples[_index_1] -- 1928
												local entryName = _des_0.entryName -- 1928
												if allEntries.match(entryName) then -- 1929
													showExample = true -- 1929
													break -- 1929
												end -- 1929
											end -- 1928
											if showExample then -- 1930
												showSep = true -- 1931
												Columns(1, false) -- 1932
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1933
												SameLine() -- 1934
												local opened -- 1935
												if (filterText ~= nil) then -- 1935
													opened = showExample -- 1935
												else -- 1935
													opened = false -- 1935
												end -- 1935
												if game.exampleOpen == nil then -- 1936
													game.exampleOpen = opened -- 1936
												end -- 1936
												SetNextItemOpen(game.exampleOpen) -- 1937
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1938
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1939
														Columns(maxColumns, false) -- 1940
														for _index_1 = 1, #examples do -- 1941
															local example = examples[_index_1] -- 1941
															local entryName = example.entryName -- 1942
															if not allEntries.match(entryName) then -- 1943
																goto _continue_0 -- 1943
															end -- 1943
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1944
																if Button(entryName, Vec2(-1, 40)) then -- 1945
																	enterDemoEntry(example) -- 1946
																end -- 1945
																return NextColumn() -- 1947
															end) -- 1944
															opened = true -- 1948
															::_continue_0:: -- 1942
														end -- 1941
													end) -- 1939
												end) -- 1938
												game.exampleOpen = opened -- 1949
											end -- 1930
										end -- 1926
										if #tests > 0 then -- 1950
											local showTest = false -- 1951
											for _index_1 = 1, #tests do -- 1952
												local _des_0 = tests[_index_1] -- 1952
												local entryName = _des_0.entryName -- 1952
												if allEntries.match(entryName) then -- 1953
													showTest = true -- 1953
													break -- 1953
												end -- 1953
											end -- 1952
											if showTest then -- 1954
												showSep = true -- 1955
												Columns(1, false) -- 1956
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1957
												SameLine() -- 1958
												local opened -- 1959
												if (filterText ~= nil) then -- 1959
													opened = showTest -- 1959
												else -- 1959
													opened = false -- 1959
												end -- 1959
												if game.testOpen == nil then -- 1960
													game.testOpen = opened -- 1960
												end -- 1960
												SetNextItemOpen(game.testOpen) -- 1961
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1962
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1963
														Columns(maxColumns, false) -- 1964
														for _index_1 = 1, #tests do -- 1965
															local test = tests[_index_1] -- 1965
															local entryName = test.entryName -- 1966
															if not allEntries.match(entryName) then -- 1967
																goto _continue_0 -- 1967
															end -- 1967
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1968
																if Button(entryName, Vec2(-1, 40)) then -- 1969
																	enterDemoEntry(test) -- 1970
																end -- 1969
																return NextColumn() -- 1971
															end) -- 1968
															opened = true -- 1972
															::_continue_0:: -- 1966
														end -- 1965
													end) -- 1963
												end) -- 1962
												game.testOpen = opened -- 1973
											end -- 1954
										end -- 1950
										if showSep then -- 1974
											Columns(1, false) -- 1975
											allEntries.thinSep() -- 1976
											Columns(columns, false) -- 1977
										end -- 1974
									end -- 1873
								end -- 1869
								if #doraTools > 0 then -- 1978
									local showTool = false -- 1979
									for _index_0 = 1, #doraTools do -- 1980
										local tool = doraTools[_index_0] -- 1980
										local displayName = getEntryTitle(tool) -- 1981
										if allEntries.match(displayName) then -- 1982
											showTool = true -- 1982
											break -- 1982
										end -- 1982
									end -- 1980
									if not showTool then -- 1983
										goto endEntry -- 1983
									end -- 1983
									Columns(1, false) -- 1984
									TextColored(themeColor, "Dora SSR:") -- 1985
									SameLine() -- 1986
									Text(zh and "开发支持" or "Development Support") -- 1987
									Separator() -- 1988
									if #doraTools > 0 then -- 1989
										local opened -- 1990
										if (filterText ~= nil) then -- 1990
											opened = showTool -- 1990
										else -- 1990
											opened = false -- 1990
										end -- 1990
										SetNextItemOpen(toolOpen) -- 1991
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1992
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1993
												Columns(maxColumns, false) -- 1994
												for _index_0 = 1, #doraTools do -- 1995
													local tool = doraTools[_index_0] -- 1995
													local displayName = getEntryTitle(tool) -- 1996
													if not allEntries.match(displayName) then -- 1997
														goto _continue_0 -- 1997
													end -- 1997
													if Button(displayName, Vec2(-1, 40)) then -- 1998
														enterDemoEntry(tool) -- 1999
													end -- 1998
													NextColumn() -- 2000
													::_continue_0:: -- 1996
												end -- 1995
												Columns(1, false) -- 2001
												opened = true -- 2002
											end) -- 1993
										end) -- 1992
										toolOpen = opened -- 2003
									end -- 1989
								end -- 1978
								::endEntry:: -- 2004
								if not allEntries.anyEntryMatched then -- 2005
									SetNextWindowBgAlpha(0) -- 2006
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 2007
									Begin("Entries Not Found", displayWindowFlags, function() -- 2008
										Separator() -- 2009
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 2010
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 2011
										return Separator() -- 2012
									end) -- 2008
								end -- 2005
								Columns(1, false) -- 2013
								Dummy(Vec2(100, 80)) -- 2014
								ScrollWhenDraggingOnVoid() -- 2015
								if checkIdle then -- 2016
									return checkIdle() -- 2016
								end -- 2016
							end) -- 1862
						end) -- 1861
					end) -- 1860
				end) -- 1859
			end) -- 1858
		end -- 1857
	end) -- 1744
end -- 1713
if not (App.platform == "Emscripten") then -- 2021
	local sceneModuleCache = moduleCache -- 2022
	moduleCache = { } -- 2023
	webStatus = oldRequire("Script.Dev.WebServer") -- 2024
	moduleCache = sceneModuleCache -- 2025
	if allEntries.starting then -- 2026
		thread(function() -- 2027
			wait(function() -- 2028
				return webStatus.url ~= nil or not App.webIDEEnabled -- 2028
			end) -- 2028
			if App.webIDEEnabled then -- 2029
				return emit("AppWebView", "/ide/show", true) -- 2029
			end -- 2029
		end) -- 2027
	end -- 2026
end -- 2021
local _anon_func_7 = function(saved) -- 2052
	local _val_0 = saved.kind -- 2052
	return "local" == _val_0 or "discover" == _val_0 -- 2052
end -- 2052
local _anon_func_8 = function(saved) -- 2056
	local _val_0 = saved.activeTab -- 2056
	return "local" == _val_0 or "discover" == _val_0 -- 2056
end -- 2056
local _anon_func_9 = function(webStatus) -- 2237
	if webStatus ~= nil then -- 2237
		return webStatus.url -- 2237
	end -- 2237
	return nil -- 2237
end -- 2237
startMobileUI = function() -- 2031
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 2032
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 2033
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 2034
	local getMobileFeedResources -- 2035
	do -- 2035
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 2035
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 2035
	end -- 2035
	local loadCachedCatalog -- 2036
	do -- 2036
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 2036
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 2036
	end -- 2036
	local getResourceInstallPath, getInstalledCatalogResource -- 2037
	do -- 2037
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 2037
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 2037
	end -- 2037
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 2038
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 2039
	local feedOptions = nil -- 2040
	local mobileLaunchErrors = { } -- 2041
	local withMobileLaunchErrors -- 2042
	withMobileLaunchErrors = function(items) -- 2042
		for _index_0 = 1, #items do -- 2043
			local item = items[_index_0] -- 2043
			item.launchError = mobileLaunchErrors[item.id] -- 2044
		end -- 2043
		return items -- 2045
	end -- 2042
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 2046
	local loadRememberedMobileFeedState -- 2047
	loadRememberedMobileFeedState = function() -- 2047
		local raw = rememberedMobileFeedData -- 2048
		if not (type(raw) == "string" and raw ~= "") then -- 2049
			return -- 2049
		end -- 2049
		local ok, saved = pcall(json.decode, raw) -- 2050
		if not (ok and type(saved) == "table") then -- 2051
			return -- 2051
		end -- 2051
		if type(saved.id) == "string" and _anon_func_7(saved) then -- 2052
			local state = { -- 2053
				activeTab = saved.kind -- 2053
			} -- 2053
			state[saved.kind] = saved -- 2054
			return state -- 2055
		end -- 2052
		local state = { -- 2056
			activeTab = _anon_func_8(saved) and saved.activeTab or "local" -- 2056
		} -- 2056
		local _list_0 = { -- 2057
			"local", -- 2057
			"discover" -- 2057
		} -- 2057
		for _index_0 = 1, #_list_0 do -- 2057
			local kind = _list_0[_index_0] -- 2057
			local entry = saved[kind] -- 2058
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 2059
				state[kind] = entry -- 2059
			end -- 2059
		end -- 2057
		return state -- 2060
	end -- 2047
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 2061
		activeTab = "local" -- 2061
	} -- 2061
	local rememberMobileFeedEntry -- 2062
	rememberMobileFeedEntry = function(entry) -- 2062
		rememberedMobileFeedState.activeTab = entry.kind -- 2063
		rememberedMobileFeedState[entry.kind] = { -- 2065
			id = entry.id, -- 2065
			kind = entry.kind, -- 2066
			workDir = entry.workDir, -- 2067
			fileName = entry.fileName -- 2068
		} -- 2064
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2070
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2071
		local data = rememberedMobileFeedData -- 2072
		return thread(function() -- 2073
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2073
				{ -- 2073
					data -- 2073
				} -- 2073
			}) -- 2073
		end) -- 2073
	end -- 2062
	local restartMobileFeed -- 2074
	restartMobileFeed = function(entry) -- 2074
		if feedHost then -- 2075
			feedHost:removeFromParent(true) -- 2075
		end -- 2075
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2076
		local initialEntries = { } -- 2077
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2078
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2079
		feedOptions.initialEntries = initialEntries -- 2080
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2081
	end -- 2074
	local startMobilePlay -- 2082
	startMobilePlay = function(entry, resumeRemix) -- 2082
		if resumeRemix == nil then -- 2082
			resumeRemix = false -- 2082
		end -- 2082
		if HttpServer.wsConnectionCount > 0 then -- 2083
			return -- 2083
		end -- 2083
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2084
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2085
			if resumeRemix and remixHost and remixHost.parent then -- 2086
				remixHost.visible = true -- 2087
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2088
			else -- 2090
				restartMobileFeed(entry) -- 2090
			end -- 2086
			return -- 2091
		end -- 2084
		local originFeed = feedHost -- 2092
		local originRemix = resumeRemix and remixHost or nil -- 2093
		if originRemix then -- 2094
			originRemix.visible = false -- 2095
		else -- 2097
			if remixHost then -- 2097
				remixHost:removeFromParent(true) -- 2097
			end -- 2097
			remixHost = nil -- 2098
		end -- 2094
		mobileLaunchErrors[entry.id] = nil -- 2099
		entry.launchError = nil -- 2100
		local playActive = true -- 2101
		local playHost = nil -- 2102
		local restoreMobileFeed -- 2103
		restoreMobileFeed = function() -- 2103
			if not playActive then -- 2104
				return -- 2104
			end -- 2104
			playActive = false -- 2105
			if playHost and playHost.parent then -- 2107
				playHost:removeFromParent(true) -- 2107
			end -- 2107
			playHost = nil -- 2108
			if not isInEntry then -- 2109
				allClear() -- 2109
			end -- 2109
			isInEntry = true -- 2110
			currentEntry = nil -- 2111
			if originRemix and originRemix.parent and mobileMode then -- 2112
				originRemix.visible = true -- 2113
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2114
			else -- 2116
				return restartMobileFeed(entry) -- 2116
			end -- 2112
		end -- 2103
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2118
			onExit = function() -- 2118
				return restoreMobileFeed() -- 2118
			end, -- 2118
			onRuntimeError = function() -- 2119
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2120
				return restoreMobileFeed() -- 2121
			end -- 2119
		})) -- 2117
		return thread(function() -- 2123
			local launchEntry -- 2127
			if entry.projectKind then -- 2127
				launchEntry = { -- 2128
					fileName = entry.fileName, -- 2128
					workDir = entry.launchDir, -- 2128
					projectKind = entry.projectKind, -- 2128
					needsBuild = entry.needsBuild -- 2128
				} -- 2128
			else -- 2130
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2130
			end -- 2127
			local runId = allEntries.runId + 1 -- 2131
			local success, err = enterEntryAsync(launchEntry) -- 2132
			if not playActive then -- 2133
				return -- 2133
			end -- 2133
			if success and not err then -- 2134
				local transition = oldRequire("Script.Dev.RunTransition") -- 2135
				success, err = transition.waitForFrameAsync({ -- 2136
					getCurrentEntryStatus = getCurrentEntryStatus -- 2136
				}, runId) -- 2136
			end -- 2134
			if not playActive then -- 2137
				return -- 2137
			end -- 2137
			if success and not err then -- 2138
				if originFeed and originFeed.parent then -- 2139
					originFeed.visible = false -- 2139
				end -- 2139
				return -- 2140
			end -- 2138
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2141
			return restoreMobileFeed() -- 2142
		end) -- 2123
	end -- 2082
	feedOptions = { -- 2144
		takeReceivedFile = function() -- 2144
			if allEntries.pendingPackagePath then -- 2145
				local path = allEntries.pendingPackagePath -- 2146
				allEntries.pendingPackagePath = nil -- 2147
				return path -- 2148
			end -- 2145
			return App:takeReceivedFile() -- 2149
		end, -- 2144
		onSwitchMode = function() -- 2150
			if HttpServer.wsConnectionCount == 0 then -- 2150
				allEntries.mobileControl.pendingUIMode = false -- 2150
			end -- 2150
		end, -- 2150
		onShutdown = shutdownEngine, -- 2151
		deleteProject = function(entry) -- 2152
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2153
				return false -- 2153
			end -- 2153
			return allEntries.trashProject(entry.workDir, entry.fileName) -- 2154
		end, -- 2152
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2155
		getLocalEntries = function(importedProjectPath) -- 2156
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2157
			feedOptions.dirtyProjectPath = nil -- 2158
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2159
			local cached = loadCachedCatalog() -- 2160
			if cached.success and cached.snapshot then -- 2161
				for _index_0 = 1, #items do -- 2162
					local entry = items[_index_0] -- 2162
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2163
					if resource then -- 2164
						entry.resource = resource -- 2165
						entry.catalogCommit = cached.snapshot.commit -- 2166
					end -- 2164
				end -- 2162
			end -- 2161
			return items -- 2167
		end, -- 2156
		syncDiscover = function(onProgress, onDone, force) -- 2168
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2168
		end, -- 2168
		getDiscoverEntries = function() -- 2169
			local cached = loadCachedCatalog() -- 2170
			if not (cached.success and cached.snapshot) then -- 2171
				return { } -- 2171
			end -- 2171
			local items = { } -- 2172
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2173
			for _index_0 = 1, #_list_0 do -- 2173
				local resource = _list_0[_index_0] -- 2173
				local installed = lifecycle.isMobileResourceReady(resource) -- 2174
				local installPath = getResourceInstallPath(resource.id) -- 2175
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2176
				items[#items + 1] = { -- 2178
					id = resource.id, -- 2178
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2179
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2180
					kind = "discover", -- 2181
					bannerFile = resource.bannerPath, -- 2182
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2183
					sourceUrl = resource.versions[1].sources[1].url, -- 2184
					workDir = installed and installPath or nil, -- 2185
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2186
					installed = installed, -- 2187
					importOnly = importOnly, -- 2188
					resource = resource, -- 2189
					catalogCommit = cached.snapshot.commit, -- 2190
					launchError = mobileLaunchErrors[resource.id] -- 2191
				} -- 2177
			end -- 2173
			return items -- 2193
		end, -- 2169
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2194
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2195
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2196
			end), repairIncomplete, isCanceled) -- 2195
		end, -- 2194
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2198
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2199
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2200
			end), isCanceled) -- 2199
		end, -- 2198
		createProject = function(name, language) -- 2202
			local result = projectCreate.createMobileProject(name, language) -- 2203
			if not result.success then -- 2204
				return result -- 2204
			end -- 2204
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2205
			for _index_0 = 1, #_list_0 do -- 2205
				local entry = _list_0[_index_0] -- 2205
				if entry.workDir == result.workDir then -- 2206
					return { -- 2207
						success = true, -- 2207
						entry = entry -- 2207
					} -- 2207
				end -- 2206
			end -- 2205
			return { -- 2208
				success = false, -- 2208
				error = "created-project-not-found" -- 2208
			} -- 2208
		end, -- 2202
		onPlay = function(entry) -- 2209
			return startMobilePlay(entry) -- 2209
		end, -- 2209
		onRemix = function(entry, createProject) -- 2210
			if HttpServer.wsConnectionCount > 0 then -- 2211
				return -- 2211
			end -- 2211
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2212
			local originFeed = feedHost -- 2213
			feedHost.visible = false -- 2214
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2216
				entry = entry, -- 2216
				createProject = createProject, -- 2217
				onProjectChanged = function(current) -- 2218
					feedOptions.dirtyProjectPath = current.workDir -- 2218
				end, -- 2218
				onBack = function() -- 2219
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2220
						if entry.workDir then -- 2221
							originFeed:emit("RestoreFeedEntry", entry) -- 2221
						end -- 2221
						originFeed.visible = true -- 2222
					end -- 2220
				end, -- 2219
				onPlay = function(current) -- 2223
					return startMobilePlay(current, true) -- 2223
				end -- 2223
			})) -- 2215
		end -- 2210
	} -- 2143
	if not (App.platform == "Emscripten") then -- 2226
		feedOptions.onOpenWebIDE = function() -- 2227
			if HttpServer.wsConnectionCount > 0 then -- 2228
				return -- 2228
			end -- 2228
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2229
			return trackMobileHost(panel.startMobileWebIDE({ -- 2231
				getState = function() -- 2231
					local code = getAuthCode() -- 2232
					local now = os.time() -- 2233
					local pending = AuthSession.getPending() -- 2234
					if pending and now >= pending.expiresAt then -- 2235
						pending = nil -- 2235
					end -- 2235
					return { -- 2237
						url = _anon_func_9(webStatus), -- 2237
						pin = code, -- 2238
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2239
						pending = pending -- 2240
					} -- 2236
				end, -- 2231
				approve = AuthSession.approvePending -- 2242
			})) -- 2230
		end -- 2227
	end -- 2226
	return restartMobileFeed() -- 2244
end -- 2031
if mobileMode then -- 2246
	applyUIMode(true) -- 2246
end -- 2246
return _module_0 -- 1
