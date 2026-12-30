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
do -- 1414
	local _val_0 = App.platform -- 1414
	allEntries.nativeHome = "Windows" == _val_0 or "macOS" == _val_0 -- 1414
end -- 1414
local isWorkbenchTool -- 1415
isWorkbenchTool = function() -- 1415
	return currentEntry and currentEntry.fromWorkbench == true -- 1415
end -- 1415
_module_0["isWorkbenchTool"] = isWorkbenchTool -- 1415
allEntries.starting = allEntries.nativeHome and App.webIDEEnabled -- 1416
local isStarting -- 1417
isStarting = function() -- 1417
	return allEntries.starting -- 1417
end -- 1417
_module_0["isStarting"] = isStarting -- 1417
local showWorkbench -- 1418
showWorkbench = function(page) -- 1418
	allEntries.starting = false -- 1419
	allEntries.homePage = page == "agent" and 4 or 1 -- 1420
	return emit("AppWebView", "/ide/hide", true) -- 1421
end -- 1418
_module_0["showWorkbench"] = showWorkbench -- 1418
local takeWorkbenchProject -- 1423
takeWorkbenchProject = function() -- 1423
	local request = allEntries.editorRequest -- 1424
	allEntries.editorRequest = nil -- 1425
	return request or { } -- 1426
end -- 1423
_module_0["takeWorkbenchProject"] = takeWorkbenchProject -- 1423
allEntries.openEditor = function(root, create, intent) -- 1428
	allEntries.editorRequest = { -- 1429
		root = root, -- 1429
		create = create, -- 1429
		intent = intent -- 1429
	} -- 1429
	emit("AppWebView", "/ide/show", true) -- 1430
	return emit("AppWS", "Send", json.encode({ -- 1431
		name = "WorkbenchProject" -- 1431
	})) -- 1431
end -- 1428
local _anon_func_3 = function(tool) -- 1441
	local _tab_0 = { } -- 1441
	local _idx_0 = 1 -- 1441
	for _key_0, _value_0 in pairs(tool) do -- 1441
		if _idx_0 == _key_0 then -- 1441
			_tab_0[#_tab_0 + 1] = _value_0 -- 1441
			_idx_0 = _idx_0 + 1 -- 1441
		else -- 1441
			_tab_0[_key_0] = _value_0 -- 1441
		end -- 1441
	end -- 1441
	_tab_0.fromWorkbench = true -- 1441
	return _tab_0 -- 1441
end -- 1441
if allEntries.nativeHome then -- 1432
	allEntries.workbench = oldRequire("Script.Dev.Workbench")({ -- 1434
		config = config, -- 1434
		icon = icon, -- 1434
		flags = windowFlags, -- 1434
		title = getEntryTitle, -- 1435
		code = getAuthCode, -- 1436
		settings = extraOperations, -- 1437
		refresh = updateEntries, -- 1438
		choose = chooseWorkspace, -- 1439
		open = allEntries.openEditor, -- 1440
		run = function(tool) -- 1441
			return enterDemoEntry(_anon_func_3(tool)) -- 1441
		end, -- 1441
		community = function() -- 1442
			return oldRequire("Script.Tools.ResourceDownloader.View").createCatalog(function(root, run) -- 1442
				return allEntries.openEditor(root, nil, (run and "communityRun" or "communityOpen")) -- 1443
			end) -- 1442
		end -- 1442
	}) -- 1433
end -- 1432
local _anon_func_4 = function(allEntries, currentIndex) -- 1525
	if currentIndex > 1 then -- 1525
		return allEntries[currentIndex - 1] -- 1526
	else -- 1528
		return allEntries[#allEntries] -- 1528
	end -- 1525
end -- 1525
local _anon_func_5 = function(allEntries, currentIndex) -- 1532
	if currentIndex < #allEntries then -- 1532
		return allEntries[currentIndex + 1] -- 1533
	else -- 1535
		return allEntries[1] -- 1535
	end -- 1532
end -- 1532
local _anon_func_6 = function(allEntries) -- 1575
	local _val_0 = allEntries.urlHandlerState -- 1575
	return "other" == _val_0 or "error" == _val_0 -- 1575
end -- 1575
do -- 1446
	local returnPos = Vec2(10, 10) -- 1447
	local returnSize = Vec2(144, 32) -- 1448
	local dragStart = nil -- 1449
	local gamepadInputWindowFlags = { -- 1450
		"NoDecoration", -- 1450
		"NoSavedSettings", -- 1450
		"NoMove", -- 1450
		"NoScrollbar", -- 1450
		"NoScrollWithMouse", -- 1450
		"NoFocusOnAppearing", -- 1450
		"NoBringToFrontOnFocus" -- 1450
	} -- 1450
	local initFooter = true -- 1459
	local gamepadInputFocused = false -- 1460
	footerWindow = threadLoop(function() -- 1461
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1462
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1463
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1464
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1465
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1466
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1467
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1468
		if mobileMode then -- 1469
			return -- 1469
		end -- 1469
		local zh = useChinese -- 1470
		if currentEntry and currentEntry.returnToEditor then -- 1471
			local width, height -- 1472
			do -- 1472
				local _obj_0 = App.visualSize -- 1472
				width, height = _obj_0.width, _obj_0.height -- 1472
			end -- 1472
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1473
			return PushStyleVar("WindowPadding", Vec2.zero, function() -- 1474
				SetNextWindowBgAlpha(0) -- 1475
				SetNextWindowPos(returnPos, "Always") -- 1476
				SetNextWindowSize(returnSize, "Always") -- 1477
				return Begin("##ReturnToEditor", windowFlags, function() -- 1478
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1479
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1480
						dragStart = dragStart or returnPos -- 1481
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1482
					elseif dragStart then -- 1483
						dragStart = nil -- 1484
					elseif clicked then -- 1485
						if App.webIDEEnabled then -- 1486
							return emit("AppWebView", "/ide/show", true) -- 1486
						end -- 1486
					end -- 1480
				end) -- 1478
			end) -- 1474
		end -- 1471
		if isInEntry and allEntries.nativeHome and App.webIDEEnabled then -- 1487
			return -- 1488
		end -- 1487
		if HttpServer.wsConnectionCount > 0 and not allEntries.nativeHome then -- 1489
			return -- 1490
		end -- 1489
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1491
			if App.platform == "Emscripten" then -- 1492
				stop() -- 1494
			else -- 1496
				shutdownEngine() -- 1496
			end -- 1492
		end -- 1491
		do -- 1497
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1498
			if ctrl and Keyboard:isKeyDown("Q") then -- 1499
				stop() -- 1500
			end -- 1499
			if ctrl and Keyboard:isKeyDown("Z") then -- 1501
				reloadCurrentEntry() -- 1502
			end -- 1501
			if ctrl and Keyboard:isKeyDown(",") then -- 1503
				if showFooter then -- 1504
					showStats = not showStats -- 1504
				else -- 1504
					showStats = true -- 1504
				end -- 1504
				showFooter = true -- 1505
				config.showFooter = showFooter -- 1506
				config.showStats = showStats -- 1507
			end -- 1503
			if ctrl and Keyboard:isKeyDown(".") then -- 1508
				if showFooter then -- 1509
					showConsole = not showConsole -- 1509
				else -- 1509
					showConsole = true -- 1509
				end -- 1509
				showFooter = true -- 1510
				config.showFooter = showFooter -- 1511
				config.showConsole = showConsole -- 1512
			end -- 1508
			if ctrl and Keyboard:isKeyDown("/") then -- 1513
				showFooter = not showFooter -- 1514
				config.showFooter = showFooter -- 1515
			end -- 1513
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1516
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1517
			local currentIndex = nil -- 1518
			for i, entry in ipairs(allEntries) do -- 1519
				if currentEntry == entry then -- 1520
					currentIndex = i -- 1521
				end -- 1520
			end -- 1519
			if left then -- 1522
				allClear() -- 1523
				if currentIndex == nil then -- 1524
					currentIndex = #allEntries + 1 -- 1524
				end -- 1524
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1525
			end -- 1522
			if right then -- 1529
				allClear() -- 1530
				if currentIndex == nil then -- 1531
					currentIndex = 0 -- 1531
				end -- 1531
				enterDemoEntry(_anon_func_5(allEntries, currentIndex)) -- 1532
			end -- 1529
		end -- 1497
		if not showEntry then -- 1536
			return -- 1536
		end -- 1536
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1538
			reloadDevEntry() -- 1542
		end -- 1538
		if initFooter then -- 1543
			initFooter = false -- 1544
		end -- 1543
		local width, height -- 1546
		do -- 1546
			local _obj_0 = App.visualSize -- 1546
			width, height = _obj_0.width, _obj_0.height -- 1546
		end -- 1546
		if isInEntry then -- 1547
			gamepadInputFocused = false -- 1548
		else -- 1550
			SetNextWindowBgAlpha(0.0) -- 1550
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1551
			SetNextWindowPos(Vec2.zero, "Always") -- 1552
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1553
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1554
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1555
						if not gamepadInputFocused then -- 1556
							SetWindowFocus("DoraGamepadInput") -- 1557
							gamepadInputFocused = true -- 1558
						end -- 1556
					end) -- 1555
				end) -- 1554
			end) -- 1553
		end -- 1547
		if isInEntry or showFooter then -- 1560
			SetNextWindowSize(Vec2(width, 50)) -- 1561
			SetNextWindowPos(Vec2(0, height - 50)) -- 1562
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1563
				return PushStyleVar("WindowRounding", 0, function() -- 1564
					return Begin("Footer", windowFlags, function() -- 1565
						Separator() -- 1566
						if iconTex then -- 1567
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1568
								showStats = not showStats -- 1569
								config.showStats = showStats -- 1570
							end -- 1568
							SameLine() -- 1571
						end -- 1567
						if Button(">_", Vec2(30, 30)) then -- 1572
							showConsole = not showConsole -- 1573
							config.showConsole = showConsole -- 1574
						end -- 1572
						if App.platform == "Windows" and _anon_func_6(allEntries) then -- 1575
							SameLine() -- 1576
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1577
								emit("AppURLHandler", "register") -- 1578
							end -- 1577
						end -- 1575
						if isInEntry and updateState.available then -- 1579
							SameLine() -- 1580
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1581
								allClear() -- 1582
								enterDemoEntry({ -- 1584
									entryName = "SelfUpdater", -- 1584
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1585
								}) -- 1583
							end -- 1581
						end -- 1579
						if not isInEntry then -- 1586
							SameLine() -- 1587
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1588
							local currentIndex = nil -- 1589
							for i, entry in ipairs(allEntries) do -- 1590
								if currentEntry == entry then -- 1591
									currentIndex = i -- 1592
								end -- 1591
							end -- 1590
							if currentIndex then -- 1593
								if currentIndex > 1 then -- 1594
									SameLine() -- 1595
									if Button("<<", Vec2(30, 30)) then -- 1596
										allClear() -- 1597
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1598
									end -- 1596
								end -- 1594
								if currentIndex < #allEntries then -- 1599
									SameLine() -- 1600
									if Button(">>", Vec2(30, 30)) then -- 1601
										allClear() -- 1602
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1603
									end -- 1601
								end -- 1599
							end -- 1593
							SameLine() -- 1604
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1605
								reloadCurrentEntry() -- 1606
							end -- 1605
							if back then -- 1607
								allClear() -- 1608
								isInEntry = true -- 1609
								currentEntry = nil -- 1610
							end -- 1607
						end -- 1586
					end) -- 1565
				end) -- 1564
			end) -- 1563
		end -- 1560
		if isInEntry then -- 1612
			local showURL = true -- 1613
			local webIDEWidth -- 1614
			do -- 1614
				local base -- 1615
				if updateState.available then -- 1615
					base = 460 -- 1615
				else -- 1615
					base = 360 -- 1615
				end -- 1615
				local extra = 35 -- 1616
				webIDEWidth = base + extra -- 1617
			end -- 1614
			if width < webIDEWidth then -- 1618
				showURL = false -- 1618
			end -- 1618
			SetNextWindowBgAlpha(0.0) -- 1619
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1620
			Begin("Web IDE", displayWindowFlags, function() -- 1621
				local pending = AuthSession.getPending() -- 1622
				if pending and os.time() >= pending.expiresAt then -- 1623
					pending = nil -- 1623
				end -- 1623
				local hovered = false -- 1624
				if not pending and showURL then -- 1625
					do -- 1626
						local url -- 1626
						if webStatus ~= nil then -- 1626
							url = webStatus.url -- 1626
						end -- 1626
						if url then -- 1626
							if isDesktop and not config.fullScreen then -- 1627
								if urlClicked then -- 1628
									BeginDisabled(function() -- 1629
										return Button(url) -- 1629
									end) -- 1629
								elseif Button(url) then -- 1630
									urlClicked = once(function() -- 1631
										return sleep(5) -- 1631
									end) -- 1631
									App:openURL("http://localhost:8866") -- 1632
								end -- 1628
							else -- 1634
								TextColored(descColor, url) -- 1634
							end -- 1627
						else -- 1636
							TextColored(descColor, zh and '不可用' or 'not available') -- 1636
						end -- 1626
					end -- 1626
					hovered = IsItemHovered() -- 1637
				else -- 1639
					TextColored(descColor, "(?)") -- 1639
					hovered = IsItemHovered() -- 1640
				end -- 1625
				SameLine() -- 1641
				local themeColor = App.themeColor -- 1642
				if pending then -- 1643
					if not pending.approved then -- 1644
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1645
						local ttl = pending.ttl or 1 -- 1646
						PushStyleColor("Text", themeColor, function() -- 1647
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1648
							hovered = hovered or IsItemHovered() -- 1649
						end) -- 1647
						SameLine() -- 1650
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1651
							AuthSession.approvePending(pending.sessionId) -- 1652
						end -- 1651
						if hovered then -- 1653
							return BeginTooltip(function() -- 1654
								return PushTextWrapPos(280, function() -- 1655
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1656
								end) -- 1655
							end) -- 1654
						end -- 1653
					end -- 1644
				else -- 1658
					PushStyleColor("Text", themeColor, function() -- 1658
						local code = getAuthCode() -- 1659
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1660
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1661
						hovered = hovered or IsItemHovered() -- 1662
					end) -- 1658
					if hovered then -- 1663
						return BeginTooltip(function() -- 1664
							return PushTextWrapPos(280, function() -- 1665
								local url -- 1666
								if webStatus ~= nil then -- 1666
									url = webStatus.url -- 1666
								end -- 1666
								if url then -- 1666
									local address -- 1667
									if showURL then -- 1667
										address = "Web IDE" -- 1667
									else -- 1667
										address = url -- 1667
									end -- 1667
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1668
								else -- 1670
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1670
								end -- 1666
							end) -- 1665
						end) -- 1664
					end -- 1663
				end -- 1643
			end) -- 1621
		end -- 1612
		if not isInEntry then -- 1671
			SetNextWindowSize(Vec2(50, 50)) -- 1672
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1673
			PushStyleColor("WindowBg", transparant, function() -- 1674
				return Begin("Show", displayWindowFlags, function() -- 1674
					if width >= 370 then -- 1675
						local changed -- 1676
						changed, showFooter = Checkbox("##dev", showFooter) -- 1676
						if changed then -- 1676
							config.showFooter = showFooter -- 1677
						end -- 1676
					end -- 1675
				end) -- 1674
			end) -- 1674
		end -- 1671
		if isInEntry or showFooter then -- 1679
			if showStats then -- 1680
				PushStyleVar("WindowRounding", 0, function() -- 1681
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1682
					SetNextWindowSize(Vec2(0, height - 50)) -- 1683
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1684
					config.showStats = showStats -- 1685
				end) -- 1681
			end -- 1680
			if showConsole then -- 1686
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1687
				return PushStyleVar("WindowRounding", 6, function() -- 1688
					return ShowConsole() -- 1689
				end) -- 1688
			end -- 1686
		end -- 1679
	end) -- 1461
end -- 1446
do -- 1692
	local MaxWidth <const> = 960 -- 1693
	local checkIdle -- 1698
	if (function() -- 1698
		local _val_0 = App.platform -- 1698
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1698
	end)() then -- 1698
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1699
		checkIdle = function() -- 1700
			local now = App.runningTime -- 1701
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1702
			local pending = AuthSession.getPending() -- 1703
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1704
				lastInput = now -- 1708
			end -- 1704
			lastPos, lastScroll = pos, scroll -- 1709
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1710
				return emit("AppWebIDEIdle") -- 1711
			end -- 1710
		end -- 1700
	end -- 1698
	local toolOpen = false -- 1713
	local filterText = nil -- 1714
	allEntries.anyEntryMatched = false -- 1715
	allEntries.match = function(name) -- 1716
		local res = not filterText or name:lower():match(filterText) -- 1717
		if res then -- 1718
			allEntries.anyEntryMatched = true -- 1718
		end -- 1718
		return res -- 1719
	end -- 1716
	allEntries.thinSep = function() -- 1721
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1721
			return ImGui.SeparatorText("") -- 1721
		end) -- 1721
	end -- 1721
	entryWindow = threadLoop(function() -- 1723
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1724
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1725
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1726
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1727
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1728
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1729
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1730
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1731
		local connected = syncWebIDEControl() -- 1732
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1734
			if not allEntries.pendingPackagePath then -- 1735
				local path = App:takeReceivedFile() -- 1736
				if path ~= "" then -- 1737
					allEntries.pendingPackagePath = path -- 1737
				end -- 1737
			end -- 1735
			if allEntries.pendingPackagePath then -- 1738
				allEntries.mobileControl.pendingUIMode = true -- 1738
			end -- 1738
		end -- 1734
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1740
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1741
			allEntries.mobileControl.pendingUIMode = nil -- 1742
			applyUIMode(nextMode) -- 1743
		end -- 1740
		if mobileMode and not connected then -- 1744
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1745
				local _list_0 = getMobileFeedEntries() -- 1746
				for _index_0 = 1, #_list_0 do -- 1746
					local entry = _list_0[_index_0] -- 1746
					if entry.fileName == allEntries.importFocusedFile then -- 1747
						feedHost:emit("RestoreFeedEntry", entry) -- 1748
						allEntries.importReveal = false -- 1749
						break -- 1750
					end -- 1747
				end -- 1746
			end -- 1745
			if isInEntry and not feedHost then -- 1751
				applyUIMode(true) -- 1751
			end -- 1751
			return -- 1752
		end -- 1744
		if App.fpsLimited ~= config.fpsLimited then -- 1753
			config.fpsLimited = App.fpsLimited -- 1754
		end -- 1753
		if App.targetFPS ~= config.targetFPS then -- 1755
			config.targetFPS = App.targetFPS -- 1756
		end -- 1755
		if View.vsync ~= config.vsync then -- 1757
			config.vsync = View.vsync -- 1758
		end -- 1757
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1759
			config.fixedFPS = Director.scheduler.fixedFPS -- 1760
		end -- 1759
		if Director.profilerSending ~= config.webProfiler then -- 1761
			config.webProfiler = Director.profilerSending -- 1762
		end -- 1761
		if urlClicked then -- 1763
			local _, result = coroutine.resume(urlClicked) -- 1764
			if result then -- 1765
				coroutine.close(urlClicked) -- 1766
				urlClicked = nil -- 1767
			end -- 1765
		end -- 1763
		if not isInEntry then -- 1768
			return -- 1768
		end -- 1768
		if allEntries.nativeHome and App.webIDEEnabled then -- 1769
			local state = oldRequire("Dev.ImportIDE").getNativeState() -- 1770
			if state == "failed" or state == "hidden" then -- 1771
				allEntries.starting = false -- 1771
			end -- 1771
			if state == "visible" or allEntries.starting then -- 1772
				return -- 1772
			end -- 1772
			allEntries.workbench(gamesInDev, doraTools, webStatus, iconTex, allEntries.homePage) -- 1773
			allEntries.homePage = nil -- 1774
			return -- 1775
		end -- 1769
		local zh = useChinese -- 1776
		local themeColor = App.themeColor -- 1777
		if connected then -- 1778
			if checkIdle then -- 1779
				emit("AppWebIDEIdle") -- 1779
			end -- 1779
			local width, height -- 1780
			do -- 1780
				local _obj_0 = App.visualSize -- 1780
				width, height = _obj_0.width, _obj_0.height -- 1780
			end -- 1780
			SetNextWindowBgAlpha(0.5) -- 1781
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1782
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1783
				Separator() -- 1784
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1785
				if iconTex then -- 1786
					Image(icon, Vec2(24, 24)) -- 1787
					SameLine() -- 1788
				end -- 1786
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1789
				TextColored(descColor, slogon) -- 1790
				return Separator() -- 1791
			end) -- 1783
			return -- 1792
		end -- 1778
		if not showEntry then -- 1793
			return -- 1793
		end -- 1793
		local fullWidth, height -- 1794
		do -- 1794
			local _obj_0 = App.visualSize -- 1794
			fullWidth, height = _obj_0.width, _obj_0.height -- 1794
		end -- 1794
		local width = math.min(MaxWidth, fullWidth) -- 1795
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1796
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1797
		SetNextWindowPos(Vec2.zero) -- 1798
		SetNextWindowBgAlpha(0) -- 1799
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1800
		do -- 1801
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1802
				return Begin("Dora Dev", windowFlags, function() -- 1803
					Dummy(Vec2(fullWidth - 20, 0)) -- 1804
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1805
					SameLine() -- 1806
					if Button(zh and "Go 模式" or "Go Mode") then -- 1807
						setUIMode("mobile") -- 1808
					end -- 1807
					if fullWidth >= 540 then -- 1809
						SameLine() -- 1810
						Dummy(Vec2(fullWidth - 540, 0)) -- 1811
						SameLine() -- 1812
						SetNextItemWidth(zh and -95 or -140) -- 1813
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1814
							"AutoSelectAll" -- 1814
						}) then -- 1814
							config.filter = filterBuf.text -- 1815
							allEntries.importFocusedFile = nil -- 1816
							allEntries.importReveal = false -- 1817
						end -- 1814
						SameLine() -- 1818
						if Button(zh and '下载' or 'Download') then -- 1819
							ImGui.OpenPopup("project-download") -- 1819
						end -- 1819
						ImGui.BeginPopup("project-download", function() -- 1820
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1821
								emit("RepositoryImport", nil) -- 1822
							end -- 1821
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1823
								allClear() -- 1824
								return enterDemoEntry({ -- 1826
									entryName = "ResourceDownloader", -- 1826
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1827
								}) -- 1825
							end -- 1823
						end) -- 1820
					end -- 1809
					return Separator() -- 1828
				end) -- 1803
			end) -- 1802
		end -- 1801
		allEntries.anyEntryMatched = false -- 1830
		SetNextWindowPos(Vec2(0, 50)) -- 1831
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1832
		local scrollbarSize <const> = 25 -- 1834
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1835
		do -- 1836
			return PushStyleColor("WindowBg", transparant, function() -- 1837
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1838
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1839
						return PushStyleVar("Alpha", 1, function() -- 1840
							return Begin("Content", windowFlags, function() -- 1841
								local DemoViewWidth <const> = 220 -- 1842
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1843
								if filterText then -- 1844
									filterText = filterText:lower() -- 1844
								end -- 1844
								if App.platform == "Emscripten" then -- 1845
									Dora.globals.webProjects.draw(zh, themeColor) -- 1846
									allEntries.anyEntryMatched = true -- 1847
								end -- 1845
								if #gamesInDev > 0 then -- 1848
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1849
									Columns(columns, false) -- 1850
									local realViewWidth = GetColumnWidth() - 50 -- 1851
									for _index_0 = 1, #gamesInDev do -- 1852
										local game = gamesInDev[_index_0] -- 1852
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1853
										local displayName = getEntryTitle(game) -- 1861
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1862
											allEntries.anyEntryMatched = true -- 1863
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1864
											SameLine() -- 1865
											if allEntries.importFocusedFile == fileName then -- 1866
												PushStyleColor("Text", themeColor, function() -- 1867
													return TextWrapped(displayName) -- 1867
												end) -- 1867
											else -- 1869
												TextWrapped(displayName) -- 1869
											end -- 1866
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1870
												ImGui.SetScrollHereY(0.5) -- 1871
												allEntries.importReveal = false -- 1872
											end -- 1870
											if columns > 1 then -- 1873
												if bannerFile and bannerTex then -- 1874
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1875
													local displayWidth <const> = realViewWidth -- 1876
													texHeight = displayWidth * texHeight / texWidth -- 1877
													texWidth = displayWidth -- 1878
													Dummy(Vec2.zero) -- 1879
													SameLine() -- 1880
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1881
												end -- 1874
											else -- 1883
												if bannerFile and bannerTex then -- 1883
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1884
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1885
													local sizing = 0.8 -- 1886
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1887
													texWidth = displayWidth * sizing -- 1888
													if texWidth > 500 then -- 1889
														sizing = 0.6 -- 1890
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1891
														texWidth = displayWidth * sizing -- 1892
													end -- 1889
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1893
													Dummy(Vec2(padding, 0)) -- 1894
													SameLine() -- 1895
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1896
												end -- 1883
											end -- 1873
											if game.needsBuild then -- 1897
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1898
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1899
												enterDemoEntry(game) -- 1900
											end -- 1897
											if #tests == 0 and #examples == 0 then -- 1901
												allEntries.thinSep() -- 1902
											end -- 1901
											NextColumn() -- 1903
										end -- 1862
										local showSep = false -- 1904
										if #examples > 0 then -- 1905
											local showExample = false -- 1906
											for _index_1 = 1, #examples do -- 1907
												local _des_0 = examples[_index_1] -- 1907
												local entryName = _des_0.entryName -- 1907
												if allEntries.match(entryName) then -- 1908
													showExample = true -- 1908
													break -- 1908
												end -- 1908
											end -- 1907
											if showExample then -- 1909
												showSep = true -- 1910
												Columns(1, false) -- 1911
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1912
												SameLine() -- 1913
												local opened -- 1914
												if (filterText ~= nil) then -- 1914
													opened = showExample -- 1914
												else -- 1914
													opened = false -- 1914
												end -- 1914
												if game.exampleOpen == nil then -- 1915
													game.exampleOpen = opened -- 1915
												end -- 1915
												SetNextItemOpen(game.exampleOpen) -- 1916
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1917
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1918
														Columns(maxColumns, false) -- 1919
														for _index_1 = 1, #examples do -- 1920
															local example = examples[_index_1] -- 1920
															local entryName = example.entryName -- 1921
															if not allEntries.match(entryName) then -- 1922
																goto _continue_0 -- 1922
															end -- 1922
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1923
																if Button(entryName, Vec2(-1, 40)) then -- 1924
																	enterDemoEntry(example) -- 1925
																end -- 1924
																return NextColumn() -- 1926
															end) -- 1923
															opened = true -- 1927
															::_continue_0:: -- 1921
														end -- 1920
													end) -- 1918
												end) -- 1917
												game.exampleOpen = opened -- 1928
											end -- 1909
										end -- 1905
										if #tests > 0 then -- 1929
											local showTest = false -- 1930
											for _index_1 = 1, #tests do -- 1931
												local _des_0 = tests[_index_1] -- 1931
												local entryName = _des_0.entryName -- 1931
												if allEntries.match(entryName) then -- 1932
													showTest = true -- 1932
													break -- 1932
												end -- 1932
											end -- 1931
											if showTest then -- 1933
												showSep = true -- 1934
												Columns(1, false) -- 1935
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1936
												SameLine() -- 1937
												local opened -- 1938
												if (filterText ~= nil) then -- 1938
													opened = showTest -- 1938
												else -- 1938
													opened = false -- 1938
												end -- 1938
												if game.testOpen == nil then -- 1939
													game.testOpen = opened -- 1939
												end -- 1939
												SetNextItemOpen(game.testOpen) -- 1940
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1941
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1942
														Columns(maxColumns, false) -- 1943
														for _index_1 = 1, #tests do -- 1944
															local test = tests[_index_1] -- 1944
															local entryName = test.entryName -- 1945
															if not allEntries.match(entryName) then -- 1946
																goto _continue_0 -- 1946
															end -- 1946
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1947
																if Button(entryName, Vec2(-1, 40)) then -- 1948
																	enterDemoEntry(test) -- 1949
																end -- 1948
																return NextColumn() -- 1950
															end) -- 1947
															opened = true -- 1951
															::_continue_0:: -- 1945
														end -- 1944
													end) -- 1942
												end) -- 1941
												game.testOpen = opened -- 1952
											end -- 1933
										end -- 1929
										if showSep then -- 1953
											Columns(1, false) -- 1954
											allEntries.thinSep() -- 1955
											Columns(columns, false) -- 1956
										end -- 1953
									end -- 1852
								end -- 1848
								if #doraTools > 0 then -- 1957
									local showTool = false -- 1958
									for _index_0 = 1, #doraTools do -- 1959
										local tool = doraTools[_index_0] -- 1959
										local displayName = getEntryTitle(tool) -- 1960
										if allEntries.match(displayName) then -- 1961
											showTool = true -- 1961
											break -- 1961
										end -- 1961
									end -- 1959
									if not showTool then -- 1962
										goto endEntry -- 1962
									end -- 1962
									Columns(1, false) -- 1963
									TextColored(themeColor, "Dora SSR:") -- 1964
									SameLine() -- 1965
									Text(zh and "开发支持" or "Development Support") -- 1966
									Separator() -- 1967
									if #doraTools > 0 then -- 1968
										local opened -- 1969
										if (filterText ~= nil) then -- 1969
											opened = showTool -- 1969
										else -- 1969
											opened = false -- 1969
										end -- 1969
										SetNextItemOpen(toolOpen) -- 1970
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1971
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1972
												Columns(maxColumns, false) -- 1973
												for _index_0 = 1, #doraTools do -- 1974
													local tool = doraTools[_index_0] -- 1974
													local displayName = getEntryTitle(tool) -- 1975
													if not allEntries.match(displayName) then -- 1976
														goto _continue_0 -- 1976
													end -- 1976
													if Button(displayName, Vec2(-1, 40)) then -- 1977
														enterDemoEntry(tool) -- 1978
													end -- 1977
													NextColumn() -- 1979
													::_continue_0:: -- 1975
												end -- 1974
												Columns(1, false) -- 1980
												opened = true -- 1981
											end) -- 1972
										end) -- 1971
										toolOpen = opened -- 1982
									end -- 1968
								end -- 1957
								::endEntry:: -- 1983
								if not allEntries.anyEntryMatched then -- 1984
									SetNextWindowBgAlpha(0) -- 1985
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1986
									Begin("Entries Not Found", displayWindowFlags, function() -- 1987
										Separator() -- 1988
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1989
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1990
										return Separator() -- 1991
									end) -- 1987
								end -- 1984
								Columns(1, false) -- 1992
								Dummy(Vec2(100, 80)) -- 1993
								ScrollWhenDraggingOnVoid() -- 1994
								if checkIdle then -- 1995
									return checkIdle() -- 1995
								end -- 1995
							end) -- 1841
						end) -- 1840
					end) -- 1839
				end) -- 1838
			end) -- 1837
		end -- 1836
	end) -- 1723
end -- 1692
if not (App.platform == "Emscripten") then -- 2000
	local sceneModuleCache = moduleCache -- 2001
	moduleCache = { } -- 2002
	webStatus = oldRequire("Script.Dev.WebServer") -- 2003
	moduleCache = sceneModuleCache -- 2004
	if allEntries.starting then -- 2005
		thread(function() -- 2006
			wait(function() -- 2007
				return webStatus.url ~= nil or not App.webIDEEnabled -- 2007
			end) -- 2007
			if App.webIDEEnabled then -- 2008
				return emit("AppWebView", "/ide/show", true) -- 2008
			end -- 2008
		end) -- 2006
	end -- 2005
end -- 2000
local _anon_func_7 = function(saved) -- 2031
	local _val_0 = saved.kind -- 2031
	return "local" == _val_0 or "discover" == _val_0 -- 2031
end -- 2031
local _anon_func_8 = function(saved) -- 2035
	local _val_0 = saved.activeTab -- 2035
	return "local" == _val_0 or "discover" == _val_0 -- 2035
end -- 2035
local _anon_func_9 = function(webStatus) -- 2233
	if webStatus ~= nil then -- 2233
		return webStatus.url -- 2233
	end -- 2233
	return nil -- 2233
end -- 2233
startMobileUI = function() -- 2010
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 2011
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 2012
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 2013
	local getMobileFeedResources -- 2014
	do -- 2014
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 2014
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 2014
	end -- 2014
	local loadCachedCatalog -- 2015
	do -- 2015
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 2015
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 2015
	end -- 2015
	local getResourceInstallPath, getInstalledCatalogResource -- 2016
	do -- 2016
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 2016
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 2016
	end -- 2016
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 2017
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 2018
	local feedOptions = nil -- 2019
	local mobileLaunchErrors = { } -- 2020
	local withMobileLaunchErrors -- 2021
	withMobileLaunchErrors = function(items) -- 2021
		for _index_0 = 1, #items do -- 2022
			local item = items[_index_0] -- 2022
			item.launchError = mobileLaunchErrors[item.id] -- 2023
		end -- 2022
		return items -- 2024
	end -- 2021
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 2025
	local loadRememberedMobileFeedState -- 2026
	loadRememberedMobileFeedState = function() -- 2026
		local raw = rememberedMobileFeedData -- 2027
		if not (type(raw) == "string" and raw ~= "") then -- 2028
			return -- 2028
		end -- 2028
		local ok, saved = pcall(json.decode, raw) -- 2029
		if not (ok and type(saved) == "table") then -- 2030
			return -- 2030
		end -- 2030
		if type(saved.id) == "string" and _anon_func_7(saved) then -- 2031
			local state = { -- 2032
				activeTab = saved.kind -- 2032
			} -- 2032
			state[saved.kind] = saved -- 2033
			return state -- 2034
		end -- 2031
		local state = { -- 2035
			activeTab = _anon_func_8(saved) and saved.activeTab or "local" -- 2035
		} -- 2035
		local _list_0 = { -- 2036
			"local", -- 2036
			"discover" -- 2036
		} -- 2036
		for _index_0 = 1, #_list_0 do -- 2036
			local kind = _list_0[_index_0] -- 2036
			local entry = saved[kind] -- 2037
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 2038
				state[kind] = entry -- 2038
			end -- 2038
		end -- 2036
		return state -- 2039
	end -- 2026
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 2040
		activeTab = "local" -- 2040
	} -- 2040
	local rememberMobileFeedEntry -- 2041
	rememberMobileFeedEntry = function(entry) -- 2041
		rememberedMobileFeedState.activeTab = entry.kind -- 2042
		rememberedMobileFeedState[entry.kind] = { -- 2044
			id = entry.id, -- 2044
			kind = entry.kind, -- 2045
			workDir = entry.workDir, -- 2046
			fileName = entry.fileName -- 2047
		} -- 2043
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2049
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2050
		local data = rememberedMobileFeedData -- 2051
		return thread(function() -- 2052
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2052
				{ -- 2052
					data -- 2052
				} -- 2052
			}) -- 2052
		end) -- 2052
	end -- 2041
	local restartMobileFeed -- 2053
	restartMobileFeed = function(entry) -- 2053
		if feedHost then -- 2054
			feedHost:removeFromParent(true) -- 2054
		end -- 2054
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2055
		local initialEntries = { } -- 2056
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2057
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2058
		feedOptions.initialEntries = initialEntries -- 2059
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2060
	end -- 2053
	local startMobilePlay -- 2061
	startMobilePlay = function(entry, resumeRemix) -- 2061
		if resumeRemix == nil then -- 2061
			resumeRemix = false -- 2061
		end -- 2061
		if HttpServer.wsConnectionCount > 0 then -- 2062
			return -- 2062
		end -- 2062
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2063
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2064
			if resumeRemix and remixHost and remixHost.parent then -- 2065
				remixHost.visible = true -- 2066
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2067
			else -- 2069
				restartMobileFeed(entry) -- 2069
			end -- 2065
			return -- 2070
		end -- 2063
		local originFeed = feedHost -- 2071
		local originRemix = resumeRemix and remixHost or nil -- 2072
		if originRemix then -- 2073
			originRemix.visible = false -- 2074
		else -- 2076
			if remixHost then -- 2076
				remixHost:removeFromParent(true) -- 2076
			end -- 2076
			remixHost = nil -- 2077
		end -- 2073
		mobileLaunchErrors[entry.id] = nil -- 2078
		entry.launchError = nil -- 2079
		local playActive = true -- 2080
		local playHost = nil -- 2081
		local restoreMobileFeed -- 2082
		restoreMobileFeed = function() -- 2082
			if not playActive then -- 2083
				return -- 2083
			end -- 2083
			playActive = false -- 2084
			if playHost and playHost.parent then -- 2086
				playHost:removeFromParent(true) -- 2086
			end -- 2086
			playHost = nil -- 2087
			if not isInEntry then -- 2088
				allClear() -- 2088
			end -- 2088
			isInEntry = true -- 2089
			currentEntry = nil -- 2090
			if originRemix and originRemix.parent and mobileMode then -- 2091
				originRemix.visible = true -- 2092
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2093
			else -- 2095
				return restartMobileFeed(entry) -- 2095
			end -- 2091
		end -- 2082
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2097
			onExit = function() -- 2097
				return restoreMobileFeed() -- 2097
			end, -- 2097
			onRuntimeError = function() -- 2098
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2099
				return restoreMobileFeed() -- 2100
			end -- 2098
		})) -- 2096
		return thread(function() -- 2102
			local launchEntry -- 2106
			if entry.projectKind then -- 2106
				launchEntry = { -- 2107
					fileName = entry.fileName, -- 2107
					workDir = entry.launchDir, -- 2107
					projectKind = entry.projectKind, -- 2107
					needsBuild = entry.needsBuild -- 2107
				} -- 2107
			else -- 2109
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2109
			end -- 2106
			local runId = allEntries.runId + 1 -- 2110
			local success, err = enterEntryAsync(launchEntry) -- 2111
			if not playActive then -- 2112
				return -- 2112
			end -- 2112
			if success and not err then -- 2113
				local transition = oldRequire("Script.Dev.RunTransition") -- 2114
				success, err = transition.waitForFrameAsync({ -- 2115
					getCurrentEntryStatus = getCurrentEntryStatus -- 2115
				}, runId) -- 2115
			end -- 2113
			if not playActive then -- 2116
				return -- 2116
			end -- 2116
			if success and not err then -- 2117
				if originFeed and originFeed.parent then -- 2118
					originFeed.visible = false -- 2118
				end -- 2118
				return -- 2119
			end -- 2117
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2120
			return restoreMobileFeed() -- 2121
		end) -- 2102
	end -- 2061
	feedOptions = { -- 2123
		takeReceivedFile = function() -- 2123
			if allEntries.pendingPackagePath then -- 2124
				local path = allEntries.pendingPackagePath -- 2125
				allEntries.pendingPackagePath = nil -- 2126
				return path -- 2127
			end -- 2124
			return App:takeReceivedFile() -- 2128
		end, -- 2123
		onSwitchMode = function() -- 2129
			if HttpServer.wsConnectionCount == 0 then -- 2129
				allEntries.mobileControl.pendingUIMode = false -- 2129
			end -- 2129
		end, -- 2129
		onShutdown = shutdownEngine, -- 2130
		deleteProject = function(entry) -- 2131
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2132
				return false -- 2132
			end -- 2132
			for _index_0 = 1, #gamesInDev do -- 2134
				local game = gamesInDev[_index_0] -- 2134
				local path = game.projectPath -- 2135
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2136
					goto _continue_0 -- 2136
				end -- 2136
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2137
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2138
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2139
					return false -- 2139
				end -- 2139
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2140
					return false -- 2140
				end -- 2140
				local trash = Path(Content.writablePath, ".trash") -- 2141
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2143
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2144
					return false -- 2144
				end -- 2144
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2145
					return false -- 2145
				end -- 2145
				if Content:exist(target) then -- 2146
					return false -- 2146
				end -- 2146
				if not Content:move(path, target) then -- 2147
					return false -- 2147
				end -- 2147
				updateEntries() -- 2148
				do -- 2149
					return true -- 2149
				end -- 2149
				::_continue_0:: -- 2135
			end -- 2134
			return false -- 2150
		end, -- 2131
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2151
		getLocalEntries = function(importedProjectPath) -- 2152
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2153
			feedOptions.dirtyProjectPath = nil -- 2154
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2155
			local cached = loadCachedCatalog() -- 2156
			if cached.success and cached.snapshot then -- 2157
				for _index_0 = 1, #items do -- 2158
					local entry = items[_index_0] -- 2158
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2159
					if resource then -- 2160
						entry.resource = resource -- 2161
						entry.catalogCommit = cached.snapshot.commit -- 2162
					end -- 2160
				end -- 2158
			end -- 2157
			return items -- 2163
		end, -- 2152
		syncDiscover = function(onProgress, onDone, force) -- 2164
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2164
		end, -- 2164
		getDiscoverEntries = function() -- 2165
			local cached = loadCachedCatalog() -- 2166
			if not (cached.success and cached.snapshot) then -- 2167
				return { } -- 2167
			end -- 2167
			local items = { } -- 2168
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2169
			for _index_0 = 1, #_list_0 do -- 2169
				local resource = _list_0[_index_0] -- 2169
				local installed = lifecycle.isMobileResourceReady(resource) -- 2170
				local installPath = getResourceInstallPath(resource.id) -- 2171
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2172
				items[#items + 1] = { -- 2174
					id = resource.id, -- 2174
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2175
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2176
					kind = "discover", -- 2177
					bannerFile = resource.bannerPath, -- 2178
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2179
					sourceUrl = resource.versions[1].sources[1].url, -- 2180
					workDir = installed and installPath or nil, -- 2181
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2182
					installed = installed, -- 2183
					importOnly = importOnly, -- 2184
					resource = resource, -- 2185
					catalogCommit = cached.snapshot.commit, -- 2186
					launchError = mobileLaunchErrors[resource.id] -- 2187
				} -- 2173
			end -- 2169
			return items -- 2189
		end, -- 2165
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2190
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2191
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2192
			end), repairIncomplete, isCanceled) -- 2191
		end, -- 2190
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2194
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2195
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2196
			end), isCanceled) -- 2195
		end, -- 2194
		createProject = function(name, language) -- 2198
			local result = projectCreate.createMobileProject(name, language) -- 2199
			if not result.success then -- 2200
				return result -- 2200
			end -- 2200
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2201
			for _index_0 = 1, #_list_0 do -- 2201
				local entry = _list_0[_index_0] -- 2201
				if entry.workDir == result.workDir then -- 2202
					return { -- 2203
						success = true, -- 2203
						entry = entry -- 2203
					} -- 2203
				end -- 2202
			end -- 2201
			return { -- 2204
				success = false, -- 2204
				error = "created-project-not-found" -- 2204
			} -- 2204
		end, -- 2198
		onPlay = function(entry) -- 2205
			return startMobilePlay(entry) -- 2205
		end, -- 2205
		onRemix = function(entry, createProject) -- 2206
			if HttpServer.wsConnectionCount > 0 then -- 2207
				return -- 2207
			end -- 2207
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2208
			local originFeed = feedHost -- 2209
			feedHost.visible = false -- 2210
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2212
				entry = entry, -- 2212
				createProject = createProject, -- 2213
				onProjectChanged = function(current) -- 2214
					feedOptions.dirtyProjectPath = current.workDir -- 2214
				end, -- 2214
				onBack = function() -- 2215
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2216
						if entry.workDir then -- 2217
							originFeed:emit("RestoreFeedEntry", entry) -- 2217
						end -- 2217
						originFeed.visible = true -- 2218
					end -- 2216
				end, -- 2215
				onPlay = function(current) -- 2219
					return startMobilePlay(current, true) -- 2219
				end -- 2219
			})) -- 2211
		end -- 2206
	} -- 2122
	if not (App.platform == "Emscripten") then -- 2222
		feedOptions.onOpenWebIDE = function() -- 2223
			if HttpServer.wsConnectionCount > 0 then -- 2224
				return -- 2224
			end -- 2224
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2225
			return trackMobileHost(panel.startMobileWebIDE({ -- 2227
				getState = function() -- 2227
					local code = getAuthCode() -- 2228
					local now = os.time() -- 2229
					local pending = AuthSession.getPending() -- 2230
					if pending and now >= pending.expiresAt then -- 2231
						pending = nil -- 2231
					end -- 2231
					return { -- 2233
						url = _anon_func_9(webStatus), -- 2233
						pin = code, -- 2234
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2235
						pending = pending -- 2236
					} -- 2232
				end, -- 2227
				approve = AuthSession.approvePending -- 2238
			})) -- 2226
		end -- 2223
	end -- 2222
	return restartMobileFeed() -- 2240
end -- 2010
if mobileMode then -- 2242
	applyUIMode(true) -- 2242
end -- 2242
return _module_0 -- 1
