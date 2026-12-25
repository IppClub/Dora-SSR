-- [yue]: Dev\Entry.yue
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
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "windowsRenderer", "godotRenderingMethod", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "webIDELeftTab", "webIDERecentProjects", "showPreview", "mobileFeed", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
config:load() -- 102
local windowsRenderer = App.platform == "Windows" and package.loaded["dora.windows_renderer"] -- 104
if windowsRenderer and not windowsRenderer() then -- 105
	windowsRenderer = nil -- 105
end -- 105
if windowsRenderer then -- 106
	if not ((function() -- 107
		local _val_0 = config.windowsRenderer -- 107
		return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 107
	end)()) then -- 107
		config.windowsRenderer = windowsRenderer() -- 108
	end -- 107
	if not ((function() -- 109
		local _val_0 = config.godotRenderingMethod -- 109
		return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 109
	end)()) then -- 109
		config.godotRenderingMethod = "auto" -- 110
	end -- 109
	GodotNode.renderingMethod = config.godotRenderingMethod -- 111
end -- 106
oldRequire("Dev.ImportIDE") -- 114
if not (config.webIDEEnabled ~= nil) then -- 116
	config.webIDEEnabled = true -- 117
end -- 116
App.webIDEEnabled = config.webIDEEnabled -- 118
if not (config.writablePath ~= nil) then -- 120
	config.writablePath = Content.appPath -- 121
end -- 120
if not (config.webIDEConnected ~= nil) then -- 123
	config.webIDEConnected = false -- 124
end -- 123
if (config.fpsLimited ~= nil) then -- 126
	App.fpsLimited = config.fpsLimited -- 127
else -- 129
	config.fpsLimited = App.fpsLimited -- 129
end -- 126
if (config.targetFPS ~= nil) then -- 131
	App.targetFPS = math.floor(config.targetFPS) -- 132
else -- 134
	config.targetFPS = App.targetFPS -- 134
end -- 131
if (config.vsync ~= nil) then -- 136
	View.vsync = config.vsync -- 137
else -- 139
	config.vsync = View.vsync -- 139
end -- 136
if (config.fixedFPS ~= nil) then -- 141
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 142
else -- 144
	config.fixedFPS = Director.scheduler.fixedFPS -- 144
end -- 141
if not (config.showPreview ~= nil) then -- 146
	config.showPreview = true -- 147
end -- 146
if not (config.mobileFeed ~= nil) then -- 149
	local _val_0 = App.platform -- 150
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 150
end -- 149
if not (config.webIDETourCompleted ~= nil) then -- 152
	config.webIDETourCompleted = false -- 153
end -- 152
if not (config.webIDELeftTab ~= nil) then -- 155
	config.webIDELeftTab = "projects" -- 156
end -- 155
if not (config.webIDERecentProjects ~= nil) then -- 158
	config.webIDERecentProjects = "[]" -- 159
end -- 158
local showEntry = true -- 162
if isDesktop then -- 164
	if config.fullScreen then -- 165
		App.fullScreen = true -- 166
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 167
		local size = Size(config.winWidth, config.winHeight) -- 168
		if App.winSize ~= size then -- 169
			App.winSize = size -- 170
		end -- 169
		local winX, winY -- 171
		do -- 171
			local _obj_0 = App.winPosition -- 171
			winX, winY = _obj_0.x, _obj_0.y -- 171
		end -- 171
		if (config.winX ~= nil) then -- 172
			winX = config.winX -- 173
		else -- 175
			config.winX = -1 -- 175
		end -- 172
		if (config.winY ~= nil) then -- 176
			winY = config.winY -- 177
		else -- 179
			config.winY = -1 -- 179
		end -- 176
		App.winPosition = Vec2(winX, winY) -- 180
	end -- 165
	if (config.alwaysOnTop ~= nil) then -- 181
		App.alwaysOnTop = config.alwaysOnTop -- 182
	else -- 184
		config.alwaysOnTop = false -- 184
	end -- 181
	if (config.virtualGamepadEnabled ~= nil) then -- 185
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 186
	else -- 188
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 188
	end -- 185
end -- 164
if (config.themeColor ~= nil) then -- 190
	App.themeColor = Color(config.themeColor) -- 191
else -- 193
	config.themeColor = App.themeColor:toARGB() -- 193
end -- 190
if not (config.locale ~= nil) then -- 195
	config.locale = App.locale -- 196
end -- 195
local showStats = false -- 198
if (config.showStats ~= nil) then -- 199
	showStats = config.showStats -- 200
else -- 202
	config.showStats = showStats -- 202
end -- 199
local showConsole = false -- 204
if (config.showConsole ~= nil) then -- 205
	showConsole = config.showConsole -- 206
else -- 208
	config.showConsole = showConsole -- 208
end -- 205
local showFooter = true -- 210
if (config.showFooter ~= nil) then -- 211
	showFooter = config.showFooter -- 212
else -- 214
	config.showFooter = showFooter -- 214
end -- 211
local setFooterVisible -- 216
setFooterVisible = function(visible) -- 216
	if visible == nil then -- 216
		visible = true -- 216
	end -- 216
	showFooter = visible -- 217
	config.showFooter = showFooter -- 218
end -- 216
_module_0["setFooterVisible"] = setFooterVisible -- 216
local filterBuf = Buffer(20) -- 220
if (config.filter ~= nil) then -- 221
	filterBuf.text = config.filter -- 222
else -- 224
	config.filter = "" -- 224
end -- 221
local engineDev = false -- 226
if (config.engineDev ~= nil) then -- 227
	engineDev = config.engineDev -- 228
else -- 230
	config.engineDev = engineDev -- 230
end -- 227
if (config.webProfiler ~= nil) then -- 232
	Director.profilerSending = config.webProfiler -- 233
else -- 235
	config.webProfiler = true -- 235
	Director.profilerSending = true -- 236
end -- 232
if not (config.drawerWidth ~= nil) then -- 238
	config.drawerWidth = 200 -- 239
end -- 238
_module_0.getConfig = function() -- 241
	return config -- 241
end -- 241
_module_0.getEngineDev = function() -- 242
	if not App.debugging then -- 243
		return false -- 243
	end -- 243
	return config.engineDev -- 244
end -- 242
_module_0.connectWebIDE = function(embedded) -- 246
	if embedded == nil then -- 246
		embedded = false -- 246
	end -- 246
	if not config.webIDEConnected then -- 247
		config.webIDEConnected = true -- 248
		if not embedded and isDesktop then -- 249
			local ratio = App.winSize.width / App.visualSize.width -- 250
			App.winSize = Size(640 * ratio, 480 * ratio) -- 251
		end -- 249
	end -- 247
end -- 246
local updateState = nil -- 254
local checkForUpdates -- 255
do -- 255
	local updateSceneCache = moduleCache -- 256
	moduleCache = { } -- 257
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 258
	moduleCache = updateSceneCache -- 259
	updateState = updater.getState() -- 261
	if config.updateNotificationVersion ~= App.version then -- 262
		config.updateNotification = false -- 263
	end -- 262
	config.updateNotificationVersion = App.version -- 264
	updateState.available = config.updateNotification == true -- 265
	local publishUpdateState -- 266
	publishUpdateState = function(state) -- 266
		updateState = state -- 267
		config.updateNotification = state.available -- 268
		config.updateNotificationVersion = App.version -- 269
		config.ignoredUpdateVersion = state.ignoredVersion -- 270
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 271
			config.lastUpdateCheck = state.checkedAt -- 272
		end -- 271
	end -- 266
	updater.bindEntryState((function() -- 273
		return updateState -- 273
	end), publishUpdateState, config.ignoredUpdateVersion) -- 273
	checkForUpdates = function(manual, source) -- 274
		if manual == nil then -- 274
			manual = true -- 274
		end -- 274
		if source == nil then -- 274
			source = nil -- 274
		end -- 274
		if not manual then -- 275
			if App.platform == "Emscripten" then -- 276
				return false -- 276
			end -- 276
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 277
				return false -- 278
			end -- 277
		end -- 275
		return updater.checkForUpdates(source) -- 279
	end -- 274
end -- 255
_module_0.getUpdateState = function() -- 280
	return updateState -- 280
end -- 280
_module_0.checkForUpdates = checkForUpdates -- 281
thread(function() -- 282
	sleep(2) -- 283
	return checkForUpdates(false) -- 284
end) -- 282
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 286
do -- 286
	local _obj_0 = require("Utils") -- 286
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 286
end -- 286
local yueext = yue.options.extension -- 287
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 289
local building = false -- 291
local getAllFiles -- 293
getAllFiles = function(path, exts, recursive) -- 293
	if recursive == nil then -- 293
		recursive = true -- 293
	end -- 293
	local filters = Set(exts) -- 294
	local files -- 295
	if recursive then -- 295
		files = Content:getAllFiles(path) -- 296
	else -- 298
		files = Content:getFiles(path) -- 298
	end -- 295
	local _accum_0 = { } -- 299
	local _len_0 = 1 -- 299
	for _index_0 = 1, #files do -- 299
		local file = files[_index_0] -- 299
		if not filters[Path:getExt(file)] then -- 300
			goto _continue_0 -- 300
		end -- 300
		_accum_0[_len_0] = file -- 301
		_len_0 = _len_0 + 1 -- 300
		::_continue_0:: -- 300
	end -- 299
	return _accum_0 -- 299
end -- 293
_module_0["getAllFiles"] = getAllFiles -- 293
local getFileEntries -- 303
getFileEntries = function(path, recursive, excludeFiles) -- 303
	if recursive == nil then -- 303
		recursive = true -- 303
	end -- 303
	if excludeFiles == nil then -- 303
		excludeFiles = nil -- 303
	end -- 303
	local entries = { } -- 304
	local excludes -- 305
	if excludeFiles then -- 305
		excludes = Set(excludeFiles) -- 306
	end -- 305
	local _list_0 = getAllFiles(path, { -- 307
		"lua", -- 307
		"xml", -- 307
		yueext, -- 307
		"tl" -- 307
	}, recursive) -- 307
	for _index_0 = 1, #_list_0 do -- 307
		local file = _list_0[_index_0] -- 307
		local entryName = Path:getName(file) -- 308
		if excludes and excludes[entryName] then -- 309
			goto _continue_0 -- 310
		end -- 309
		local fileName = Path:replaceExt(file, "") -- 311
		fileName = Path(path, fileName) -- 312
		local entryAdded -- 313
		for _index_1 = 1, #entries do -- 313
			local _des_0 = entries[_index_1] -- 313
			local ename, efile = _des_0.entryName, _des_0.fileName -- 313
			if entryName == ename and efile == fileName then -- 314
				entryAdded = true -- 314
				break -- 314
			end -- 314
		end -- 313
		if entryAdded then -- 315
			goto _continue_0 -- 315
		end -- 315
		local entry = { -- 316
			entryName = entryName, -- 316
			fileName = fileName -- 316
		} -- 316
		entries[#entries + 1] = entry -- 317
		::_continue_0:: -- 308
	end -- 307
	table.sort(entries, function(a, b) -- 318
		return a.entryName < b.entryName -- 318
	end) -- 318
	return entries -- 319
end -- 303
local allEntries = { -- 321
	dirty = { }, -- 321
	hasDirty = false, -- 321
	runId = 0 -- 321
} -- 321
allEntries.projectEntry = function(root, project, noPreview) -- 323
	project = Director:findProjectEntry(root) or project -- 324
	local projectPath = root -- 325
	local fileName, workDir = project.file, project.root -- 326
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 327
	local repo = nil -- 328
	if Content:exist(repoFile) then -- 329
		local str = Content:load(repoFile) -- 330
		if str then -- 330
			repo = json.decode(str) -- 331
		end -- 330
	end -- 329
	local entryName = Path:getName(root) -- 332
	local examples = { } -- 333
	local tests = { } -- 334
	local examplePath = Path(workDir, "Example") -- 335
	if Content:exist(examplePath) then -- 336
		local _list_0 = getFileEntries(examplePath) -- 337
		for _index_0 = 1, #_list_0 do -- 337
			local _des_0 = _list_0[_index_0] -- 337
			local name, ePath = _des_0.entryName, _des_0.fileName -- 337
			local entry = { -- 339
				entryName = name, -- 339
				fileName = Path(examplePath, ePath), -- 340
				workDir = workDir -- 341
			} -- 338
			examples[#examples + 1] = entry -- 343
		end -- 337
	end -- 336
	local testPath = Path(workDir, "Test") -- 344
	if Content:exist(testPath) then -- 345
		local _list_0 = getFileEntries(testPath) -- 346
		for _index_0 = 1, #_list_0 do -- 346
			local _des_0 = _list_0[_index_0] -- 346
			local name, tPath = _des_0.entryName, _des_0.fileName -- 346
			local entry = { -- 348
				entryName = name, -- 348
				fileName = Path(testPath, tPath), -- 349
				workDir = workDir -- 350
			} -- 347
			tests[#tests + 1] = entry -- 352
		end -- 346
	end -- 345
	local entry = { -- 353
		entryName = entryName, -- 353
		fileName = fileName, -- 353
		projectPath = projectPath, -- 353
		workDir = workDir, -- 353
		examples = examples, -- 353
		tests = tests, -- 353
		repo = repo, -- 353
		projectKind = project.kind, -- 353
		needsBuild = project.needsBuild -- 353
	} -- 353
	local bannerFile -- 354
	do -- 354
		local _val_0 -- 354
		repeat -- 354
			if noPreview then -- 355
				_val_0 = nil -- 355
				break -- 355
			end -- 355
			if not config.showPreview then -- 356
				_val_0 = nil -- 356
				break -- 356
			end -- 356
			local f = Path(projectPath, ".dora", "banner.jpg") -- 357
			if Content:exist(f) then -- 358
				_val_0 = f -- 358
				break -- 358
			end -- 358
			f = Path(projectPath, ".dora", "banner.png") -- 359
			if Content:exist(f) then -- 360
				_val_0 = f -- 360
				break -- 360
			end -- 360
			f = Path(projectPath, "Image", "banner.jpg") -- 361
			if Content:exist(f) then -- 362
				_val_0 = f -- 362
				break -- 362
			end -- 362
			f = Path(projectPath, "Image", "banner.png") -- 363
			if Content:exist(f) then -- 364
				_val_0 = f -- 364
				break -- 364
			end -- 364
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 365
			if Content:exist(f) then -- 366
				_val_0 = f -- 366
				break -- 366
			end -- 366
		until true -- 354
		bannerFile = _val_0 -- 354
	end -- 354
	if bannerFile then -- 368
		entry.bannerFile = bannerFile -- 371
		thread(function() -- 372
			if Cache:loadAsync(bannerFile) then -- 373
				local bannerTex = Texture2D(bannerFile) -- 374
				if bannerTex then -- 374
					entry.bannerTex = bannerTex -- 375
				end -- 374
			end -- 373
		end) -- 372
	end -- 368
	return entry -- 376
end -- 323
allEntries.scanDir = function(path, dir, noPreview) -- 378
	if noPreview == nil then -- 378
		noPreview = false -- 378
	end -- 378
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 379
		return { } -- 379
	end -- 379
	local root = Path(path, dir) -- 380
	do -- 381
		local project = Director:findProjectEntry(root, false, true) -- 381
		if project then -- 381
			return { -- 382
				allEntries.projectEntry(root, project, noPreview) -- 382
			} -- 382
		end -- 381
	end -- 381
	local dirs = Set({ }) -- 385
	local candidates = { } -- 386
	local _list_0 = Content:getAllFiles(root) -- 387
	for _index_0 = 1, #_list_0 do -- 387
		local file = _list_0[_index_0] -- 387
		local relative = Path:getPath(file) -- 388
		while relative ~= "" and not dirs[relative] do -- 389
			dirs[relative] = true -- 390
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 391
				candidates[#candidates + 1] = Path(root, relative) -- 392
			end -- 391
			relative = Path:getPath(relative) -- 393
		end -- 389
	end -- 387
	table.sort(candidates) -- 394
	local entries = { } -- 395
	for _index_0 = 1, #candidates do -- 396
		local candidate = candidates[_index_0] -- 396
		local insideProject -- 397
		for _index_1 = 1, #entries do -- 397
			local entry = entries[_index_1] -- 397
			local relative = Path:getRelative(candidate, entry.projectPath) -- 398
			local prefix = relative:sub(1, 3) -- 399
			if relative ~= "" and relative ~= ".." and prefix ~= "../" and prefix ~= "..\\" and not Content:isAbsolutePath(relative) then -- 400
				insideProject = true -- 400
				break -- 400
			end -- 400
		end -- 397
		if insideProject then -- 401
			goto _continue_0 -- 401
		end -- 401
		local project = Director:findProjectEntry(candidate, false, true) -- 402
		if project then -- 402
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 403
		end -- 402
		::_continue_0:: -- 397
	end -- 396
	return entries -- 404
end -- 378
local getProjectEntries -- 406
getProjectEntries = function(path, noPreview) -- 406
	if noPreview == nil then -- 406
		noPreview = false -- 406
	end -- 406
	local entries = { } -- 407
	local _list_0 = Content:getDirs(path) -- 408
	for _index_0 = 1, #_list_0 do -- 408
		local dir = _list_0[_index_0] -- 408
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 409
		for _index_1 = 1, #_list_1 do -- 409
			local entry = _list_1[_index_1] -- 409
			entries[#entries + 1] = entry -- 410
		end -- 409
	end -- 408
	table.sort(entries, function(a, b) -- 411
		return a.entryName < b.entryName -- 411
	end) -- 411
	return entries -- 412
end -- 406
_module_0["getProjectEntries"] = getProjectEntries -- 406
local gamesInDev -- 414
local doraTools -- 415
local isToolEntry -- 417
isToolEntry = function(entry) -- 417
	do -- 418
		local _type_0 = type(entry) -- 418
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 418
		if _tab_0 then -- 418
			local categories -- 418
			do -- 418
				local _obj_0 = entry.repo -- 418
				local _type_1 = type(_obj_0) -- 418
				if "table" == _type_1 or "userdata" == _type_1 then -- 418
					categories = _obj_0.categories -- 418
				end -- 418
			end -- 418
			if categories ~= nil then -- 418
				for _index_0 = 1, #categories do -- 419
					local category = categories[_index_0] -- 419
					if "string" == type(category) and category:lower() == "tool" then -- 420
						return true -- 421
					end -- 420
				end -- 419
			end -- 418
		end -- 418
	end -- 418
	return false -- 417
end -- 417
local getEntryTitle -- 423
getEntryTitle = function(entry) -- 423
	local title -- 424
	do -- 424
		local repo = entry.repo -- 424
		if repo then -- 424
			if repo.title and "table" == type(repo.title) then -- 425
				if useChinese then -- 426
					title = repo.title.zh -- 426
				else -- 426
					title = repo.title.en -- 426
				end -- 426
			end -- 425
		end -- 424
	end -- 424
	if title ~= nil then -- 427
		return title -- 427
	else -- 427
		return entry.entryName -- 427
	end -- 427
end -- 423
allEntries.rebuildEntries = function() -- 429
	gamesInDev = { } -- 430
	do -- 431
		local _accum_0 = { } -- 431
		local _len_0 = 1 -- 431
		local _list_0 = allEntries.builtinTools -- 431
		for _index_0 = 1, #_list_0 do -- 431
			local tool = _list_0[_index_0] -- 431
			_accum_0[_len_0] = tool -- 431
			_len_0 = _len_0 + 1 -- 431
		end -- 431
		doraTools = _accum_0 -- 431
	end -- 431
	local _list_0 = allEntries.projectEntries -- 432
	for _index_0 = 1, #_list_0 do -- 432
		local entry = _list_0[_index_0] -- 432
		if isToolEntry(entry) then -- 433
			entry.kind = "tool" -- 434
			doraTools[#doraTools + 1] = entry -- 435
		else -- 437
			entry.kind = "game" -- 437
			gamesInDev[#gamesInDev + 1] = entry -- 438
		end -- 433
	end -- 432
	for i = #allEntries, 1, -1 do -- 439
		allEntries[i] = nil -- 440
	end -- 439
	for _index_0 = 1, #gamesInDev do -- 441
		local game = gamesInDev[_index_0] -- 441
		allEntries[#allEntries + 1] = game -- 442
		local examples, tests = game.examples, game.tests -- 443
		for _index_1 = 1, #examples do -- 444
			local example = examples[_index_1] -- 444
			allEntries[#allEntries + 1] = example -- 445
		end -- 444
		for _index_1 = 1, #tests do -- 446
			local test = tests[_index_1] -- 446
			allEntries[#allEntries + 1] = test -- 447
		end -- 446
	end -- 441
end -- 429
local updateEntries -- 449
updateEntries = function() -- 449
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 450
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 451
	local _list_0 = allEntries.builtinTools -- 452
	for _index_0 = 1, #_list_0 do -- 452
		local tool = _list_0[_index_0] -- 452
		tool.kind = "tool" -- 453
		tool.builtin = true -- 454
		if tool.entryName == "RepositoryImporter" then -- 455
			tool.repo = { -- 456
				title = { -- 456
					en = "Import repository", -- 456
					zh = "从仓库导入" -- 456
				} -- 456
			} -- 456
		end -- 455
	end -- 452
	return allEntries.rebuildEntries() -- 457
end -- 449
allEntries.refreshDirtyProjects = function() -- 459
	if not allEntries.hasDirty then -- 460
		return -- 460
	end -- 460
	local dirty = allEntries.dirty -- 461
	allEntries.dirty = { } -- 462
	allEntries.hasDirty = false -- 463
	for projectPath in pairs(dirty) do -- 464
		do -- 465
			local _accum_0 = { } -- 465
			local _len_0 = 1 -- 465
			local _list_0 = allEntries.projectEntries -- 465
			for _index_0 = 1, #_list_0 do -- 465
				local entry = _list_0[_index_0] -- 465
				if entry.projectPath ~= projectPath then -- 465
					_accum_0[_len_0] = entry -- 465
					_len_0 = _len_0 + 1 -- 465
				end -- 465
			end -- 465
			allEntries.projectEntries = _accum_0 -- 465
		end -- 465
		local parentPath = Path:getPath(projectPath) -- 466
		local dir = Path:getFilename(projectPath) -- 467
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 468
		for _index_0 = 1, #_list_0 do -- 468
			local entry = _list_0[_index_0] -- 468
			if entry.projectPath == projectPath then -- 469
				do -- 470
					local _obj_0 = allEntries.projectEntries -- 470
					_obj_0[#_obj_0 + 1] = entry -- 470
				end -- 470
				break -- 471
			end -- 469
		end -- 468
	end -- 464
	table.sort(allEntries.projectEntries, function(a, b) -- 472
		return a.entryName < b.entryName -- 472
	end) -- 472
	return allEntries.rebuildEntries() -- 473
end -- 459
updateEntries() -- 475
local getLaunchEntries -- 477
getLaunchEntries = function(refresh) -- 477
	if refresh == nil then -- 477
		refresh = false -- 477
	end -- 477
	if refresh then -- 478
		updateEntries() -- 478
	end -- 478
	local toInfo -- 479
	toInfo = function(entry, kind) -- 479
		local file = entry.fileName -- 480
		local projectRoot = entry.projectPath -- 481
		local asProj = not entry.builtin -- 482
		return { -- 484
			name = getEntryTitle(entry), -- 484
			file = file, -- 485
			projectRoot = projectRoot, -- 486
			kind = kind, -- 487
			asProj = asProj, -- 488
			projectKind = entry.projectKind, -- 489
			builtin = entry.builtin == true -- 490
		} -- 483
	end -- 479
	local games -- 492
	do -- 492
		local _accum_0 = { } -- 492
		local _len_0 = 1 -- 492
		for _index_0 = 1, #gamesInDev do -- 492
			local game = gamesInDev[_index_0] -- 492
			_accum_0[_len_0] = toInfo(game, "game") -- 492
			_len_0 = _len_0 + 1 -- 492
		end -- 492
		games = _accum_0 -- 492
	end -- 492
	local tools -- 493
	do -- 493
		local _accum_0 = { } -- 493
		local _len_0 = 1 -- 493
		for _index_0 = 1, #doraTools do -- 493
			local tool = doraTools[_index_0] -- 493
			_accum_0[_len_0] = toInfo(tool, "tool") -- 493
			_len_0 = _len_0 + 1 -- 493
		end -- 493
		tools = _accum_0 -- 493
	end -- 493
	return { -- 494
		games = games, -- 494
		tools = tools -- 494
	} -- 494
end -- 477
_module_0["getLaunchEntries"] = getLaunchEntries -- 477
local _anon_func_0 = function(entry, useChinese) -- 511
	local _obj_0 = entry.repo -- 511
	if _obj_0 ~= nil then -- 511
		local _obj_1 = _obj_0.description -- 511
		if _obj_1 ~= nil then -- 511
			return _obj_1[useChinese and "zh" or "en"] -- 511
		end -- 511
		return nil -- 511
	end -- 511
	return nil -- 511
end -- 511
local getMobileFeedEntries -- 496
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 496
	if refresh == nil then -- 496
		refresh = false -- 496
	end -- 496
	if dirtyProjectPath == nil then -- 496
		dirtyProjectPath = nil -- 496
	end -- 496
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 497
		allEntries.dirty[dirtyProjectPath] = true -- 498
		allEntries.hasDirty = true -- 499
	end -- 497
	if refresh then -- 500
		allEntries.dirty = { } -- 501
		allEntries.hasDirty = false -- 502
		updateEntries() -- 503
	else -- 505
		allEntries.refreshDirtyProjects() -- 505
	end -- 500
	local items = { } -- 506
	for _index_0 = 1, #gamesInDev do -- 507
		local entry = gamesInDev[_index_0] -- 507
		items[#items + 1] = { -- 509
			id = entry.entryName, -- 509
			title = getEntryTitle(entry), -- 510
			description = _anon_func_0(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 511
			fileName = entry.fileName, -- 512
			workDir = entry.projectPath, -- 513
			launchDir = entry.workDir, -- 514
			projectKind = entry.projectKind, -- 515
			bannerFile = entry.bannerFile, -- 516
			needsBuild = entry.needsBuild, -- 517
			kind = "local" -- 518
		} -- 508
	end -- 507
	return items -- 520
end -- 496
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 496
local doCompile -- 522
doCompile = function(minify) -- 522
	if building then -- 523
		return -- 523
	end -- 523
	building = true -- 524
	local startTime = App.runningTime -- 525
	local luaFiles = { } -- 526
	local yueFiles = { } -- 527
	local xmlFiles = { } -- 528
	local tlFiles = { } -- 529
	local writablePath = Content.writablePath -- 530
	local buildPaths = { -- 532
		{ -- 533
			Content.assetPath, -- 533
			Path(writablePath, ".build"), -- 534
			"" -- 535
		} -- 532
	} -- 531
	for _index_0 = 1, #gamesInDev do -- 538
		local _des_0 = gamesInDev[_index_0] -- 538
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 538
		if not (projectKind == "dora") then -- 539
			goto _continue_0 -- 539
		end -- 539
		local gamePath = Path:getRelative(projectPath, writablePath) -- 540
		buildPaths[#buildPaths + 1] = { -- 542
			Path(writablePath, gamePath), -- 542
			Path(writablePath, ".build", gamePath), -- 543
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 544
			gamePath -- 545
		} -- 541
		::_continue_0:: -- 539
	end -- 538
	for _index_0 = 1, #buildPaths do -- 546
		local _des_0 = buildPaths[_index_0] -- 546
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 546
		if not Content:exist(inputPath) then -- 547
			goto _continue_1 -- 547
		end -- 547
		local _list_0 = getAllFiles(inputPath, { -- 549
			"lua" -- 549
		}) -- 549
		for _index_1 = 1, #_list_0 do -- 549
			local file = _list_0[_index_1] -- 549
			luaFiles[#luaFiles + 1] = { -- 551
				file, -- 551
				Path(inputPath, file), -- 552
				Path(outputPath, file), -- 553
				gamePath -- 554
			} -- 550
		end -- 549
		local _list_1 = getAllFiles(inputPath, { -- 556
			yueext -- 556
		}) -- 556
		for _index_1 = 1, #_list_1 do -- 556
			local file = _list_1[_index_1] -- 556
			yueFiles[#yueFiles + 1] = { -- 558
				file, -- 558
				Path(inputPath, file), -- 559
				Path(outputPath, Path:replaceExt(file, "lua")), -- 560
				searchPath, -- 561
				gamePath -- 562
			} -- 557
		end -- 556
		local _list_2 = getAllFiles(inputPath, { -- 564
			"xml" -- 564
		}) -- 564
		for _index_1 = 1, #_list_2 do -- 564
			local file = _list_2[_index_1] -- 564
			xmlFiles[#xmlFiles + 1] = { -- 566
				file, -- 566
				Path(inputPath, file), -- 567
				Path(outputPath, Path:replaceExt(file, "lua")), -- 568
				gamePath -- 569
			} -- 565
		end -- 564
		local _list_3 = getAllFiles(inputPath, { -- 571
			"tl" -- 571
		}) -- 571
		for _index_1 = 1, #_list_3 do -- 571
			local file = _list_3[_index_1] -- 571
			if not file:match(".*%.d%.tl$") then -- 572
				tlFiles[#tlFiles + 1] = { -- 574
					file, -- 574
					Path(inputPath, file), -- 575
					Path(outputPath, Path:replaceExt(file, "lua")), -- 576
					searchPath, -- 577
					gamePath -- 578
				} -- 573
			end -- 572
		end -- 571
		::_continue_1:: -- 547
	end -- 546
	local paths -- 580
	do -- 580
		local _tbl_0 = { } -- 580
		local _list_0 = { -- 581
			luaFiles, -- 581
			yueFiles, -- 581
			xmlFiles, -- 581
			tlFiles -- 581
		} -- 581
		for _index_0 = 1, #_list_0 do -- 581
			local files = _list_0[_index_0] -- 581
			for _index_1 = 1, #files do -- 582
				local file = files[_index_1] -- 582
				_tbl_0[Path:getPath(file[3])] = true -- 580
			end -- 580
		end -- 580
		paths = _tbl_0 -- 580
	end -- 580
	for path in pairs(paths) do -- 584
		Content:mkdir(path) -- 584
	end -- 584
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 586
	local fileCount = 0 -- 587
	local errors = { } -- 588
	for _index_0 = 1, #yueFiles do -- 589
		local _des_0 = yueFiles[_index_0] -- 589
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 589
		local filename -- 590
		if gamePath then -- 590
			filename = Path(gamePath, file) -- 590
		else -- 590
			filename = file -- 590
		end -- 590
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 591
			if not codes then -- 592
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 593
				return -- 594
			end -- 592
			local success, result = LintYueGlobals(codes, globals) -- 595
			local yueCodes -- 596
			if not success then -- 597
				yueCodes = Content:load(input) -- 598
				if yueCodes then -- 598
					local CheckTIC80Code -- 599
					do -- 599
						local _obj_0 = require("Utils") -- 599
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 599
					end -- 599
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 600
					if isTIC80 then -- 601
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 602
					end -- 601
				end -- 598
			end -- 597
			if success then -- 603
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 604
			else -- 606
				if yueCodes then -- 606
					local globalErrors = { } -- 607
					for _index_1 = 1, #result do -- 608
						local _des_1 = result[_index_1] -- 608
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 608
						local countLine = 1 -- 609
						local code = "" -- 610
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 611
							if countLine == line then -- 612
								code = lineCode -- 613
								break -- 614
							end -- 612
							countLine = countLine + 1 -- 615
						end -- 611
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 616
					end -- 608
					if #globalErrors > 0 then -- 617
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 617
					end -- 617
				else -- 619
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 619
				end -- 606
				if #errors == 0 then -- 620
					return codes -- 620
				end -- 620
			end -- 603
		end, function(success) -- 591
			if success then -- 621
				print("Yue compiled: " .. tostring(filename)) -- 621
			end -- 621
			fileCount = fileCount + 1 -- 622
		end) -- 591
	end -- 589
	thread(function() -- 624
		for _index_0 = 1, #xmlFiles do -- 625
			local _des_0 = xmlFiles[_index_0] -- 625
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 625
			local filename -- 626
			if gamePath then -- 626
				filename = Path(gamePath, file) -- 626
			else -- 626
				filename = file -- 626
			end -- 626
			local sourceCodes = Content:loadAsync(input) -- 627
			local codes, err = xml.tolua(sourceCodes) -- 628
			if not codes then -- 629
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 630
			else -- 632
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 632
				print("Xml compiled: " .. tostring(filename)) -- 633
			end -- 629
			fileCount = fileCount + 1 -- 634
		end -- 625
	end) -- 624
	thread(function() -- 636
		for _index_0 = 1, #tlFiles do -- 637
			local _des_0 = tlFiles[_index_0] -- 637
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 637
			local filename -- 638
			if gamePath then -- 638
				filename = Path(gamePath, file) -- 638
			else -- 638
				filename = file -- 638
			end -- 638
			local sourceCodes = Content:loadAsync(input) -- 639
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 640
			if not codes then -- 641
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 642
			else -- 644
				Content:saveAsync(output, codes) -- 644
				print("Teal compiled: " .. tostring(filename)) -- 645
			end -- 641
			fileCount = fileCount + 1 -- 646
		end -- 637
	end) -- 636
	return thread(function() -- 648
		wait(function() -- 649
			return fileCount == totalFiles -- 649
		end) -- 649
		if minify then -- 650
			local _list_0 = { -- 651
				yueFiles, -- 651
				xmlFiles, -- 651
				tlFiles -- 651
			} -- 651
			for _index_0 = 1, #_list_0 do -- 651
				local files = _list_0[_index_0] -- 651
				for _index_1 = 1, #files do -- 651
					local file = files[_index_1] -- 651
					local output = Path:replaceExt(file[3], "lua") -- 652
					luaFiles[#luaFiles + 1] = { -- 654
						Path:replaceExt(file[1], "lua"), -- 654
						output, -- 655
						output -- 656
					} -- 653
				end -- 651
			end -- 651
			local FormatMini -- 658
			do -- 658
				local _obj_0 = require("luaminify") -- 658
				FormatMini = _obj_0.FormatMini -- 658
			end -- 658
			for _index_0 = 1, #luaFiles do -- 659
				local _des_0 = luaFiles[_index_0] -- 659
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 659
				if Content:exist(input) then -- 660
					local sourceCodes = Content:loadAsync(input) -- 661
					local res, err = FormatMini(sourceCodes) -- 662
					if res then -- 663
						Content:saveAsync(output, res) -- 664
						print("Minify: " .. tostring(file)) -- 665
					else -- 667
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 667
					end -- 663
				else -- 669
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 669
				end -- 660
			end -- 659
			package.loaded["luaminify.FormatMini"] = nil -- 670
			package.loaded["luaminify.ParseLua"] = nil -- 671
			package.loaded["luaminify.Scope"] = nil -- 672
			package.loaded["luaminify.Util"] = nil -- 673
		end -- 650
		local errorMessage = table.concat(errors, "\n") -- 674
		if errorMessage ~= "" then -- 675
			print(errorMessage) -- 675
		end -- 675
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 676
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 677
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 678
		Content:clearPathCache() -- 679
		teal.clear() -- 680
		yue.clear() -- 681
		building = false -- 682
	end) -- 648
end -- 522
local doClean -- 684
doClean = function() -- 684
	if building then -- 685
		return -- 685
	end -- 685
	local writablePath = Content.writablePath -- 686
	local targetDir = Path(writablePath, ".build") -- 687
	Content:clearPathCache() -- 688
	if Content:remove(targetDir) then -- 689
		return print("Cleaned: " .. tostring(targetDir)) -- 690
	end -- 689
end -- 684
local screenScale = 2.0 -- 692
local scaleContent = false -- 693
local isInEntry = true -- 694
local currentEntry = nil -- 695
local footerWindow = nil -- 697
local entryWindow = nil -- 698
local testingThread = nil -- 699
local mobileMode = config.mobileFeed -- 700
allEntries.mobileControl = { } -- 701
local feedHost = nil -- 702
local remixHost = nil -- 703
local startMobileUI = nil -- 704
allEntries.mobileControl.webControlled = false -- 705
allEntries.mobileControl.mobileHosts = { } -- 706
allEntries.mobileControl.suspendedMobileHosts = { } -- 707
local trackMobileHost -- 709
trackMobileHost = function(host) -- 709
	do -- 710
		local _accum_0 = { } -- 710
		local _len_0 = 1 -- 710
		local _list_0 = allEntries.mobileControl.mobileHosts -- 710
		for _index_0 = 1, #_list_0 do -- 710
			local item = _list_0[_index_0] -- 710
			if item.parent then -- 710
				_accum_0[_len_0] = item -- 710
				_len_0 = _len_0 + 1 -- 710
			end -- 710
		end -- 710
		allEntries.mobileControl.mobileHosts = _accum_0 -- 710
	end -- 710
	do -- 711
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 711
		_obj_0[#_obj_0 + 1] = host -- 711
	end -- 711
	return host -- 712
end -- 709
local clearMobileUI -- 714
clearMobileUI = function() -- 714
	local _list_0 = allEntries.mobileControl.mobileHosts -- 715
	for _index_0 = 1, #_list_0 do -- 715
		local host = _list_0[_index_0] -- 715
		if host.parent then -- 716
			host:removeFromParent(true) -- 716
		end -- 716
	end -- 715
	allEntries.mobileControl.mobileHosts = { } -- 717
	allEntries.mobileControl.suspendedMobileHosts = { } -- 718
	feedHost = nil -- 719
	remixHost = nil -- 720
end -- 714
local syncWebIDEControl -- 722
syncWebIDEControl = function() -- 722
	local connected = HttpServer.wsConnectionCount > 0 -- 723
	if connected then -- 724
		allEntries.mobileControl.pendingUIMode = nil -- 725
		local _list_0 = allEntries.mobileControl.mobileHosts -- 726
		for _index_0 = 1, #_list_0 do -- 726
			local host = _list_0[_index_0] -- 726
			if not host.parent then -- 727
				goto _continue_0 -- 727
			end -- 727
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 728
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 729
				host:emit("SuspendLocalUI") -- 730
			end -- 728
			host.visible = false -- 731
			::_continue_0:: -- 727
		end -- 726
	elseif allEntries.mobileControl.webControlled then -- 732
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 733
			if host.parent then -- 734
				host.visible = visible -- 735
				host:emit("ResumeLocalUI") -- 736
			end -- 734
		end -- 733
		allEntries.mobileControl.suspendedMobileHosts = { } -- 737
	end -- 724
	allEntries.mobileControl.webControlled = connected -- 738
	return connected -- 739
end -- 722
local getUIMode -- 741
getUIMode = function() -- 741
	return mobileMode and "mobile" or "traditional" -- 741
end -- 741
_module_0["getUIMode"] = getUIMode -- 741
local setUIMode -- 742
setUIMode = function(mode) -- 742
	if not (("mobile" == mode or "traditional" == mode)) then -- 743
		return false -- 743
	end -- 743
	if HttpServer.wsConnectionCount > 0 then -- 744
		return false -- 744
	end -- 744
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 745
		return false -- 745
	end -- 745
	local wantsMobile = mode == "mobile" -- 746
	if wantsMobile == mobileMode then -- 747
		return true -- 747
	end -- 747
	if mobileMode then -- 748
		if not (feedHost and feedHost.visible) then -- 749
			return false -- 749
		end -- 749
		feedHost:emit("SwitchUIMode") -- 751
		return allEntries.mobileControl.pendingUIMode == false -- 752
	end -- 748
	allEntries.mobileControl.pendingUIMode = true -- 753
	return true -- 754
end -- 742
_module_0["setUIMode"] = setUIMode -- 742
local applyUIMode -- 756
applyUIMode = function(enabled) -- 756
	if HttpServer.wsConnectionCount > 0 then -- 758
		return false -- 758
	end -- 758
	if enabled then -- 759
		local ok, err = pcall(startMobileUI) -- 760
		if not ok then -- 761
			if feedHost then -- 762
				feedHost:removeFromParent(true) -- 762
			end -- 762
			feedHost = nil -- 763
			mobileMode = false -- 764
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 765
			return false -- 766
		end -- 761
	else -- 768
		clearMobileUI() -- 768
		updateEntries() -- 769
	end -- 759
	mobileMode = enabled -- 770
	config.mobileFeed = enabled -- 771
	return true -- 772
end -- 756
local setupEventHandlers = nil -- 774
local enterEntryAsync = nil -- 775
local allClear -- 777
allClear = function() -- 777
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 779
		clearMobileUI() -- 779
	end -- 779
	local systemNodes = { } -- 782
	local preserveSystemNode -- 783
	preserveSystemNode = function(node) -- 783
		if systemNodes[node] then -- 784
			return -- 784
		end -- 784
		systemNodes[node] = true -- 785
		do -- 786
			local clip = tolua.cast(node, "ClipNode") -- 786
			if clip then -- 786
				if clip.stencil then -- 787
					preserveSystemNode(clip.stencil) -- 787
				end -- 787
			end -- 786
		end -- 786
		return node:eachChild(function(child) -- 788
			preserveSystemNode(child) -- 789
			return false -- 790
		end) -- 788
	end -- 783
	for _index_0 = 1, #Routine do -- 791
		local routine = Routine[_index_0] -- 791
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 793
			goto _continue_0 -- 794
		else -- 796
			Routine:remove(routine) -- 796
		end -- 792
		::_continue_0:: -- 792
	end -- 791
	for _index_0 = 1, #moduleCache do -- 797
		local module = moduleCache[_index_0] -- 797
		package.loaded[module] = nil -- 798
	end -- 797
	moduleCache = { } -- 799
	Director:cleanup() -- 800
	if windowsRenderer then -- 801
		GodotNode.renderingMethod = config.godotRenderingMethod -- 801
	end -- 801
	Entity:clear() -- 802
	Platformer.Data:clear() -- 803
	Platformer.UnitAction:clear() -- 804
	Audio:stopAll(0.2) -- 805
	Struct:clear() -- 806
	View.nearPlaneDistance = 0.1 -- 809
	View.farPlaneDistance = 10000 -- 810
	View.fieldOfView = 45 -- 811
	View.postEffect = nil -- 812
	View.scale = scaleContent and screenScale or 1 -- 813
	Director.clearColor = Color(0xff1a1a1a) -- 814
	teal.clear() -- 815
	yue.clear() -- 816
	preserveSystemNode(Director.systemUI) -- 818
	for _, item in pairs(ubox()) do -- 819
		local node = tolua.cast(item, "Node") -- 820
		if node then -- 820
			if not systemNodes[node] then -- 821
				node:cleanup() -- 821
			end -- 821
		end -- 820
	end -- 819
	collectgarbage() -- 822
	collectgarbage() -- 823
	Wasm:clear() -- 824
	thread(function() -- 825
		sleep() -- 826
		return Cache:removeUnused() -- 827
	end) -- 825
	setupEventHandlers() -- 828
	Content.searchPaths = searchPaths -- 829
	App.idled = true -- 830
	if isDesktop and not isInEntry then -- 831
		App.fullScreen = config.fullScreen or false -- 831
	end -- 831
end -- 777
_module_0["allClear"] = allClear -- 777
local clearTempFiles -- 833
clearTempFiles = function() -- 833
	local writablePath = Content.writablePath -- 834
	local uploadPath = Path(writablePath, ".upload") -- 835
	if Content:exist(uploadPath) then -- 836
		local _list_0 = Content:getDirs(uploadPath) -- 838
		for _index_0 = 1, #_list_0 do -- 838
			local dir = _list_0[_index_0] -- 838
			if dir ~= "resume" then -- 839
				Content:remove(Path(uploadPath, dir)) -- 839
			end -- 839
		end -- 838
		local _list_1 = Content:getFiles(uploadPath) -- 840
		for _index_0 = 1, #_list_1 do -- 840
			local file = _list_1[_index_0] -- 840
			Content:remove(Path(uploadPath, file)) -- 841
		end -- 840
	end -- 836
	if Content:exist(Path(writablePath, ".download")) then -- 842
		return Content:remove(Path(writablePath, ".download")) -- 842
	end -- 842
end -- 833
local waitForWebStart = true -- 844
thread(function() -- 845
	sleep(2) -- 846
	waitForWebStart = false -- 847
end) -- 845
local reloadDevEntry -- 849
reloadDevEntry = function() -- 849
	return thread(function() -- 849
		waitForWebStart = true -- 850
		doClean() -- 851
		allClear() -- 852
		_G.require = oldRequire -- 853
		Dora.require = oldRequire -- 854
		package.loaded["Script.Dev.Entry"] = nil -- 855
		package.loaded["Script.Dev.WebServer"] = nil -- 856
		return Director.systemScheduler:schedule(function() -- 857
			Routine:clear() -- 858
			oldRequire("Script.Dev.Entry") -- 859
			return true -- 860
		end) -- 857
	end) -- 849
end -- 849
local setWorkspace -- 862
setWorkspace = function(path) -- 862
	clearTempFiles() -- 863
	Content.writablePath = path -- 864
	config.writablePath = Content.writablePath -- 865
	return thread(function() -- 866
		sleep() -- 867
		return reloadDevEntry() -- 868
	end) -- 866
end -- 862
_module_0["setWorkspace"] = setWorkspace -- 862
local chooseWorkspace -- 870
chooseWorkspace = function(callback, allowedConnections) -- 870
	if allowedConnections == nil then -- 870
		allowedConnections = nil -- 870
	end -- 870
	return App:openFileDialog(true, function(path) -- 871
		if path == "" then -- 872
			return callback({ -- 872
				success = false, -- 872
				cancelled = true -- 872
			}) -- 872
		end -- 872
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 873
			return callback({ -- 874
				success = false, -- 874
				code = "WEB_IDE_CONNECTED" -- 874
			}) -- 874
		end -- 873
		local relPath = Path:getRelative(Content.assetPath, path) -- 875
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 876
			setWorkspace(path) -- 877
			return callback({ -- 878
				success = true -- 878
			}) -- 878
		else -- 880
			return callback({ -- 880
				success = false, -- 880
				code = "INVALID_WORKSPACE" -- 880
			}) -- 880
		end -- 876
	end) -- 871
end -- 870
_module_0["chooseWorkspace"] = chooseWorkspace -- 870
local quit = false -- 882
local activeSearchId = 0 -- 884
local handleSearchFiles -- 886
handleSearchFiles = function(payload) -- 886
	if not payload then -- 887
		return -- 887
	end -- 887
	local id = payload.id -- 888
	if id == nil then -- 889
		return -- 889
	end -- 889
	activeSearchId = id -- 890
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 891
	if path == nil then -- 892
		path = "" -- 892
	end -- 892
	if exts == nil then -- 893
		exts = { } -- 893
	end -- 893
	if globs == nil then -- 894
		globs = { } -- 894
	end -- 894
	if extensionLevels == nil then -- 895
		extensionLevels = { } -- 895
	end -- 895
	if pattern == nil then -- 896
		pattern = "" -- 896
	end -- 896
	if pattern == "" then -- 898
		return -- 898
	end -- 898
	local useRegex = payload.useRegex == true -- 899
	local caseSensitive = payload.caseSensitive == true -- 900
	local includeContent = payload.includeContent ~= false -- 901
	local contentWindow = payload.contentWindow or 0 -- 902
	return Director.systemScheduler:schedule(once(function() -- 903
		local stopped = false -- 904
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 905
			if activeSearchId ~= id then -- 906
				stopped = true -- 907
				return true -- 908
			end -- 906
			emit("AppWS", "Send", json.encode({ -- 910
				name = "SearchFilesResult", -- 910
				id = id, -- 910
				result = result -- 910
			})) -- 909
			return false -- 912
		end) -- 905
		return emit("AppWS", "Send", json.encode({ -- 914
			name = "SearchFilesDone", -- 914
			id = id, -- 914
			stopped = stopped -- 914
		})) -- 913
	end)) -- 903
end -- 886
local stop -- 917
stop = function() -- 917
	if isInEntry then -- 918
		return false -- 918
	end -- 918
	allClear() -- 919
	isInEntry = true -- 920
	currentEntry = nil -- 921
	return true -- 922
end -- 917
_module_0["stop"] = stop -- 917
local getCurrentEntryStatus -- 924
getCurrentEntryStatus = function() -- 924
	local entry = currentEntry -- 925
	if not (entry and not isInEntry) then -- 926
		return { -- 926
			success = true, -- 926
			running = false, -- 926
			runId = allEntries.runId -- 926
		} -- 926
	end -- 926
	local status = { -- 928
		success = true, -- 928
		running = true, -- 929
		kind = entry.runKind or "file", -- 930
		runId = allEntries.runId, -- 931
		entryName = entry.entryName, -- 932
		fileName = entry.fileName -- 933
	} -- 927
	if entry.workDir then -- 934
		status.workDir = entry.workDir -- 934
	end -- 934
	if entry.projectRoot then -- 935
		status.projectRoot = entry.projectRoot -- 935
	end -- 935
	if entry.returnToEditor then -- 936
		status.returnToEditor = true -- 936
	end -- 936
	return status -- 937
end -- 924
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 924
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
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1114
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1114
	label.alignment = "Left" -- 1115
	label.textWidth = width - fontSize -- 1116
	label.text = err -- 1117
	return label -- 1114
end -- 1114
enterEntryAsync = function(entry) -- 1054
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1055
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1056
	end -- 1055
	allEntries.runId = allEntries.runId + 1 -- 1057
	local launchRunId = allEntries.runId -- 1058
	isInEntry = false -- 1059
	App.idled = false -- 1060
	emit(Profiler.EventName, "ClearLoader") -- 1061
	currentEntry = entry -- 1062
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1063
	sleep() -- 1064
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1065
		return false, "superseded" -- 1065
	end -- 1065
	local success, failure = xpcall(function() -- 1066
		if workDir == nil then -- 1067
			workDir = entry.projectPath or Path:getPath(file) -- 1067
		end -- 1067
		if entry.needsBuild then -- 1068
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1069
			file, workDir, kind = project.file, project.root, project.kind -- 1070
		end -- 1068
		local _list_0 = GetProjectSearchPaths(workDir) -- 1071
		for _index_0 = 1, #_list_0 do -- 1071
			local directory = _list_0[_index_0] -- 1071
			Content:insertSearchPath(1, directory) -- 1072
		end -- 1071
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1073
			local ok, message = Director:runProjectGame(file) -- 1074
			if not ok then -- 1075
				error(message or "Could not start the project.") -- 1075
			end -- 1075
		else -- 1077
			local result -- 1077
			if kind and Path:getExt(file) == "yue" then -- 1077
				result = dofile(file) -- 1078
			else -- 1080
				result = require(file) -- 1080
			end -- 1077
			if "function" == type(result) then -- 1081
				result(entry.argument) -- 1081
			end -- 1081
		end -- 1073
		return nil -- 1082
	end, function(msg) -- 1082
		return debug.traceback(msg) -- 1084
	end) -- 1066
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1085
		return false, "superseded" -- 1085
	end -- 1085
	if not success then -- 1086
		local err = failure -- 1087
		Log("Error", err) -- 1088
		allClear() -- 1089
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1090
		local viewWidth, viewHeight -- 1091
		do -- 1091
			local _obj_0 = View.size -- 1091
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1091
		end -- 1091
		local width, height = viewWidth - 20, viewHeight - 20 -- 1092
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1093
		Director.ui:addChild((function() -- 1094
			local root = AlignNode() -- 1094
			do -- 1095
				local _obj_0 = App.bufferSize -- 1095
				width, height = _obj_0.width, _obj_0.height -- 1095
			end -- 1095
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1096
			root:onAppChange(function(settingName) -- 1097
				if settingName == "Size" then -- 1097
					do -- 1098
						local _obj_0 = App.bufferSize -- 1098
						width, height = _obj_0.width, _obj_0.height -- 1098
					end -- 1098
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1099
				end -- 1097
			end) -- 1097
			root:addChild((function() -- 1100
				local _with_0 = ScrollArea({ -- 1101
					width = width, -- 1101
					height = height, -- 1102
					paddingX = 0, -- 1103
					paddingY = 50, -- 1104
					viewWidth = height, -- 1105
					viewHeight = height -- 1106
				}) -- 1100
				root:onAlignLayout(function(w, h) -- 1108
					_with_0.position = Vec2(w / 2, h / 2) -- 1109
					w = w - 20 -- 1110
					h = h - 20 -- 1111
					_with_0.view.children.first.textWidth = w - fontSize -- 1112
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1113
				end) -- 1108
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1114
				return _with_0 -- 1100
			end)()) -- 1100
			return root -- 1094
		end)()) -- 1094
	end -- 1086
	return success, failure -- 1118
end -- 1054
_module_0["enterEntryAsync"] = enterEntryAsync -- 1054
local enterDemoEntry -- 1120
enterDemoEntry = function(entry) -- 1120
	return thread(function() -- 1120
		return enterEntryAsync(entry) -- 1120
	end) -- 1120
end -- 1120
local reloadCurrentEntry -- 1122
reloadCurrentEntry = function() -- 1122
	if currentEntry then -- 1123
		allClear() -- 1124
		return enterDemoEntry(currentEntry) -- 1125
	end -- 1123
end -- 1122
Director.clearColor = Color(0xff1a1a1a) -- 1127
local descColor = Color(0xffa1a1a1) -- 1128
local extraOperations = (function() -- 1131
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1132
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1133
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1134
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1135
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1136
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1137
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1138
	local backendValues = { -- 1139
		"auto", -- 1139
		"d3d12", -- 1139
		"opengl" -- 1139
	} -- 1139
	local methodValues = { -- 1140
		"auto", -- 1140
		"forward_plus", -- 1140
		"mobile", -- 1140
		"gl_compatibility" -- 1140
	} -- 1140
	local choiceIndex -- 1141
	choiceIndex = function(values, value) -- 1141
		for i, item in ipairs(values) do -- 1142
			if item == value then -- 1143
				return i -- 1143
			end -- 1143
		end -- 1142
		return 1 -- 1144
	end -- 1141
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1145
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1146
	local ossLicenses = nil -- 1147
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1148
	local workspaceState = { -- 1149
		failedSetFolder = false, -- 1149
		copyPathFeedbackUntil = 0 -- 1149
	} -- 1149
	local statusFlags = { -- 1150
		"NoResize", -- 1150
		"NoMove", -- 1150
		"NoCollapse", -- 1150
		"AlwaysAutoResize", -- 1150
		"NoSavedSettings" -- 1150
	} -- 1150
	return function() -- 1157
		local zh = useChinese -- 1158
		if isDesktop then -- 1159
			if windowsRenderer then -- 1160
				local _, active, actual = windowsRenderer() -- 1161
				local gl = active:match("^OpenGL") -- 1162
				local needs -- 1163
				needs = function(backend) -- 1163
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1163
				end -- 1163
				local rdSuffix = gl and needs("D3D12") or "" -- 1164
				local glSuffix = gl and "" or needs("OpenGL") -- 1165
				local labels = { -- 1166
					zh and "跟随工程" or "Project", -- 1166
					"Forward+", -- 1166
					"Mobile", -- 1166
					"Compatibility" -- 1166
				} -- 1166
				do -- 1167
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1167
						zh and "自动" or "Auto", -- 1167
						"D3D12", -- 1167
						"OpenGL" -- 1167
					}) -- 1167
					if changed then -- 1167
						config.windowsRenderer = backendValues[index] -- 1168
					end -- 1167
				end -- 1167
				do -- 1169
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1169
						labels[1], -- 1169
						labels[2] .. rdSuffix, -- 1169
						labels[3] .. rdSuffix, -- 1169
						labels[4] .. glSuffix -- 1169
					}) -- 1169
					if changed then -- 1169
						config.godotRenderingMethod = methodValues[index] -- 1170
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1171
					end -- 1169
				end -- 1169
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1172
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1173
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1174
			end -- 1160
			local alwaysOnTop = config.alwaysOnTop -- 1175
			do -- 1176
				local changed -- 1176
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1176
				if changed then -- 1176
					App.alwaysOnTop = alwaysOnTop -- 1177
					config.alwaysOnTop = alwaysOnTop -- 1178
				end -- 1176
			end -- 1176
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1179
			do -- 1180
				local changed -- 1180
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1180
				if changed then -- 1180
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1181
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1182
				end -- 1180
			end -- 1180
			SameLine() -- 1183
			TextColored(descColor, "(?)") -- 1184
			if IsItemHovered() then -- 1185
				BeginTooltip(function() -- 1186
					return PushTextWrapPos(360, function() -- 1187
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1188
					end) -- 1187
				end) -- 1186
			end -- 1185
		end -- 1159
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1203
		do -- 1207
			local changed -- 1207
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1207
			if changed then -- 1207
				config.showPreview = showPreview -- 1208
				updateEntries() -- 1209
				if not showPreview then -- 1210
					thread(function() -- 1211
						collectgarbage() -- 1212
						return Cache:removeUnused("Texture") -- 1213
					end) -- 1211
				end -- 1210
			end -- 1207
		end -- 1207
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1214
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1215
			if changed then -- 1215
				config.webIDEEnabled = webIDEEnabled -- 1216
				App.webIDEEnabled = webIDEEnabled -- 1217
			end -- 1215
		end -- 1214
		do -- 1218
			local themeColor = App.themeColor -- 1219
			local writablePath = config.writablePath -- 1220
			SeparatorText(zh and "工作目录" or "Workspace") -- 1221
			PushTextWrapPos(400, function() -- 1222
				return TextColored(themeColor, writablePath) -- 1223
			end) -- 1222
			if not isDesktop then -- 1224
				goto skipSetting -- 1224
			end -- 1224
			if Button(zh and "复制路径" or "Copy Path") then -- 1225
				App:setClipboardText(writablePath) -- 1226
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1227
			end -- 1225
			SameLine() -- 1228
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1229
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1230
					workspaceState.missingWorkspace = nil -- 1231
					if App.platform == "Windows" then -- 1232
						App:openURL(writablePath) -- 1233
					else -- 1235
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1235
							return string.format("%%%02X", char:byte()) -- 1235
						end) -- 1235
						App:openURL("file://" .. encodedPath) -- 1236
					end -- 1232
				else -- 1238
					workspaceState.missingWorkspace = writablePath -- 1238
				end -- 1230
			end -- 1229
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1239
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1240
			end -- 1239
			if workspaceState.missingWorkspace ~= writablePath then -- 1241
				workspaceState.missingWorkspace = nil -- 1241
			end -- 1241
			if workspaceState.missingWorkspace then -- 1242
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1243
			end -- 1242
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1244
			if Button(zh and "改变目录" or "Set Folder") then -- 1245
				chooseWorkspace(function(result) -- 1246
					if result.code == "INVALID_WORKSPACE" then -- 1247
						workspaceState.failedSetFolder = true -- 1247
					end -- 1247
				end) -- 1246
			end -- 1245
			if workspaceState.failedSetFolder then -- 1248
				workspaceState.failedSetFolder = false -- 1249
				OpenPopup(popupName) -- 1250
			end -- 1248
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1251
			BeginPopupModal(popupName, statusFlags, function() -- 1252
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1253
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1254
					return CloseCurrentPopup() -- 1255
				end -- 1254
			end) -- 1252
			SameLine() -- 1256
			if Button(zh and "使用默认" or "Use Default") then -- 1257
				setWorkspace(Content.appPath) -- 1258
			end -- 1257
			Separator() -- 1259
			::skipSetting:: -- 1260
		end -- 1218
		renderAgentStorage(zh) -- 1261
		if isOSSLicenseExist then -- 1262
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1263
				if not ossLicenses then -- 1264
					local licenseText = Content:load("LICENSES") -- 1265
					if licenseText then -- 1265
						local GSplit -- 1266
						do -- 1266
							local _obj_0 = require("Utils") -- 1266
							GSplit = _obj_0.GSplit -- 1266
						end -- 1266
						ossLicenses = { } -- 1267
						licenseText = licenseText:gsub("\r\n", "\n") -- 1268
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1269
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1270
							if name then -- 1270
								ossLicenses[#ossLicenses + 1] = { -- 1271
									name, -- 1271
									text -- 1271
								} -- 1271
							end -- 1270
						end -- 1269
					end -- 1265
				end -- 1264
				if ossLicenses then -- 1272
					OpenPopup(ossLicensePopup) -- 1272
				end -- 1272
			end -- 1263
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1273
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1274
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1275
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1276
				return BeginPopupModal(ossLicensePopup, true, { -- 1279
					"NoSavedSettings" -- 1279
				}, function() -- 1280
					for _index_0 = 1, #ossLicenses do -- 1281
						local _des_0 = ossLicenses[_index_0] -- 1281
						local firstLine, text = _des_0[1], _des_0[2] -- 1281
						local name, license = firstLine:match("(.+): (.+)") -- 1283
						if name then -- 1283
							TextColored(themeColor, name) -- 1284
							SameLine() -- 1285
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1286
								return TextWrapped(text) -- 1286
							end) -- 1286
						end -- 1283
					end -- 1281
				end) -- 1276
			end) -- 1276
		end -- 1262
		if not App.debugging then -- 1289
			return -- 1289
		end -- 1289
		return TreeNode(zh and "开发操作" or "Development", function() -- 1290
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1291
				OpenPopup("build") -- 1291
			end -- 1291
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1292
				return BeginPopup("build", function() -- 1292
					if Selectable(zh and "编译" or "Compile") then -- 1293
						doCompile(false) -- 1293
					end -- 1293
					Separator() -- 1294
					if Selectable(zh and "压缩" or "Minify") then -- 1295
						doCompile(true) -- 1295
					end -- 1295
					Separator() -- 1296
					if Selectable(zh and "清理" or "Clean") then -- 1297
						return doClean() -- 1297
					end -- 1297
				end) -- 1292
			end) -- 1292
			if isInEntry then -- 1298
				if waitForWebStart then -- 1299
					BeginDisabled(function() -- 1300
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1300
					end) -- 1300
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1301
					reloadDevEntry() -- 1302
				end -- 1299
			end -- 1298
			do -- 1303
				local changed -- 1303
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1303
				if changed then -- 1303
					View.scale = scaleContent and screenScale or 1 -- 1304
				end -- 1303
			end -- 1303
			do -- 1305
				local changed -- 1305
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1305
				if changed then -- 1305
					config.engineDev = engineDev -- 1306
				end -- 1305
			end -- 1305
			do -- 1307
				local changed -- 1307
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1307
				if changed then -- 1307
					config.webIDETourCompleted = webIDETourCompleted -- 1308
				end -- 1307
			end -- 1307
			if testingThread then -- 1309
				return BeginDisabled(function() -- 1310
					return Button(zh and "开始自动测试" or "Test automatically") -- 1310
				end) -- 1310
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1311
				testingThread = thread(function() -- 1312
					local _ <close> = setmetatable({ }, { -- 1313
						__close = function() -- 1313
							allClear() -- 1314
							testingThread = nil -- 1315
							isInEntry = true -- 1316
							currentEntry = nil -- 1317
							return print("Testing done!") -- 1318
						end -- 1313
					}) -- 1313
					for _, entry in ipairs(allEntries) do -- 1319
						allClear() -- 1320
						print("Start " .. tostring(entry.entryName)) -- 1321
						enterDemoEntry(entry) -- 1322
						sleep(2) -- 1323
						print("Stop " .. tostring(entry.entryName)) -- 1324
					end -- 1319
				end) -- 1312
			end -- 1309
		end) -- 1290
	end -- 1157
end)() -- 1131
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1327
local iconTex = nil -- 1328
Director.systemScheduler:schedule(once(function() -- 1329
	if Cache:loadAsync(icon) then -- 1329
		iconTex = Texture2D(icon) -- 1329
	end -- 1329
end)) -- 1329
local webStatus = nil -- 1331
local urlClicked = nil -- 1332
local authCode = string.format("%06d", math.random(0, 999999)) -- 1334
local authCodeExpiresAt = os.time() + 30.0 -- 1336
local invalidateAuthCode -- 1337
invalidateAuthCode = function() -- 1337
	authCode = string.format("%06d", math.random(0, 999999)) -- 1338
	authCodeExpiresAt = os.time() + 30.0 -- 1339
end -- 1337
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1337
local getAuthCode -- 1340
getAuthCode = function() -- 1340
	if os.time() >= authCodeExpiresAt then -- 1341
		invalidateAuthCode() -- 1341
	end -- 1341
	return authCode -- 1342
end -- 1340
_module_0["getAuthCode"] = getAuthCode -- 1340
local AuthSession -- 1344
do -- 1344
	local pending = nil -- 1345
	local session = nil -- 1346
	AuthSession = { -- 1348
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1348
			pending = { -- 1350
				sessionId = sessionId, -- 1350
				confirmCode = confirmCode, -- 1351
				expiresAt = expiresAt, -- 1352
				ttl = ttl, -- 1353
				approved = false -- 1354
			} -- 1349
		end, -- 1348
		getPending = function() -- 1356
			return pending -- 1356
		end, -- 1356
		approvePending = function(sessionId) -- 1358
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1359
				pending.approved = true -- 1360
				return true -- 1361
			end -- 1359
			return false -- 1362
		end, -- 1358
		clearPending = function() -- 1364
			pending = nil -- 1364
		end, -- 1364
		setSession = function(sessionId, sessionSecret) -- 1366
			session = { -- 1368
				sessionId = sessionId, -- 1368
				sessionSecret = sessionSecret -- 1369
			} -- 1367
		end, -- 1366
		getSession = function() -- 1371
			return session -- 1371
		end -- 1371
	} -- 1347
end -- 1344
_module_0["AuthSession"] = AuthSession -- 1344
local transparant = Color(0x0) -- 1374
local windowFlags = { -- 1375
	"NoTitleBar", -- 1375
	"NoResize", -- 1375
	"NoMove", -- 1375
	"NoCollapse", -- 1375
	"NoSavedSettings", -- 1375
	"NoFocusOnAppearing", -- 1375
	"NoBringToFrontOnFocus" -- 1375
} -- 1375
local statusFlags = { -- 1384
	"NoTitleBar", -- 1384
	"NoResize", -- 1384
	"NoMove", -- 1384
	"NoCollapse", -- 1384
	"AlwaysAutoResize", -- 1384
	"NoSavedSettings" -- 1384
} -- 1384
local displayWindowFlags = { -- 1392
	"NoDecoration", -- 1392
	"NoSavedSettings", -- 1392
	"NoMove", -- 1392
	"NoScrollWithMouse", -- 1392
	"AlwaysAutoResize", -- 1392
	"NoFocusOnAppearing" -- 1392
} -- 1392
local shutdownEngine -- 1400
shutdownEngine = function() -- 1400
	allClear() -- 1401
	App.devMode = false -- 1402
	return App:shutdown() -- 1403
end -- 1400
allEntries.waitingForIDE = App.webIDEEnabled and (function() -- 1406
	local _val_0 = App.platform -- 1406
	return "Windows" == _val_0 or "macOS" == _val_0 -- 1406
end)() -- 1406
local _anon_func_3 = function(allEntries, currentIndex) -- 1485
	if currentIndex > 1 then -- 1485
		return allEntries[currentIndex - 1] -- 1486
	else -- 1488
		return allEntries[#allEntries] -- 1488
	end -- 1485
end -- 1485
local _anon_func_4 = function(allEntries, currentIndex) -- 1492
	if currentIndex < #allEntries then -- 1492
		return allEntries[currentIndex + 1] -- 1493
	else -- 1495
		return allEntries[1] -- 1495
	end -- 1492
end -- 1492
local _anon_func_5 = function(allEntries) -- 1535
	local _val_0 = allEntries.urlHandlerState -- 1535
	return "other" == _val_0 or "error" == _val_0 -- 1535
end -- 1535
do -- 1407
	local returnPos = Vec2(10, 10) -- 1408
	local returnSize = Vec2(144, 32) -- 1409
	local dragStart = nil -- 1410
	local gamepadInputWindowFlags = { -- 1411
		"NoDecoration", -- 1411
		"NoSavedSettings", -- 1411
		"NoMove", -- 1411
		"NoScrollbar", -- 1411
		"NoScrollWithMouse", -- 1411
		"NoFocusOnAppearing", -- 1411
		"NoBringToFrontOnFocus" -- 1411
	} -- 1411
	local initFooter = true -- 1420
	local gamepadInputFocused = false -- 1421
	footerWindow = threadLoop(function() -- 1422
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1423
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1424
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1425
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1426
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1427
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1428
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1429
		if mobileMode then -- 1430
			return -- 1430
		end -- 1430
		local zh = useChinese -- 1431
		if currentEntry and currentEntry.returnToEditor then -- 1432
			local width, height -- 1433
			do -- 1433
				local _obj_0 = App.visualSize -- 1433
				width, height = _obj_0.width, _obj_0.height -- 1433
			end -- 1433
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1434
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1435
				SetNextWindowBgAlpha(0) -- 1436
				SetNextWindowPos(returnPos, "Always") -- 1437
				SetNextWindowSize(returnSize, "Always") -- 1438
				Begin("##ReturnToEditor", windowFlags, function() -- 1439
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1440
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1441
						dragStart = dragStart or returnPos -- 1442
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1443
					elseif dragStart then -- 1444
						dragStart = nil -- 1445
					elseif clicked then -- 1446
						if App.webIDEEnabled then -- 1447
							return emit("AppWebView", "/ide/show", true) -- 1447
						end -- 1447
					end -- 1441
				end) -- 1439
				return -- 1448
			end) -- 1435
		end -- 1432
		if HttpServer.wsConnectionCount > 0 or (isInEntry and allEntries.waitingForIDE) then -- 1449
			return -- 1450
		end -- 1449
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1451
			if App.platform == "Emscripten" then -- 1452
				stop() -- 1454
			else -- 1456
				shutdownEngine() -- 1456
			end -- 1452
		end -- 1451
		do -- 1457
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1458
			if ctrl and Keyboard:isKeyDown("Q") then -- 1459
				stop() -- 1460
			end -- 1459
			if ctrl and Keyboard:isKeyDown("Z") then -- 1461
				reloadCurrentEntry() -- 1462
			end -- 1461
			if ctrl and Keyboard:isKeyDown(",") then -- 1463
				if showFooter then -- 1464
					showStats = not showStats -- 1464
				else -- 1464
					showStats = true -- 1464
				end -- 1464
				showFooter = true -- 1465
				config.showFooter = showFooter -- 1466
				config.showStats = showStats -- 1467
			end -- 1463
			if ctrl and Keyboard:isKeyDown(".") then -- 1468
				if showFooter then -- 1469
					showConsole = not showConsole -- 1469
				else -- 1469
					showConsole = true -- 1469
				end -- 1469
				showFooter = true -- 1470
				config.showFooter = showFooter -- 1471
				config.showConsole = showConsole -- 1472
			end -- 1468
			if ctrl and Keyboard:isKeyDown("/") then -- 1473
				showFooter = not showFooter -- 1474
				config.showFooter = showFooter -- 1475
			end -- 1473
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1476
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1477
			local currentIndex = nil -- 1478
			for i, entry in ipairs(allEntries) do -- 1479
				if currentEntry == entry then -- 1480
					currentIndex = i -- 1481
				end -- 1480
			end -- 1479
			if left then -- 1482
				allClear() -- 1483
				if currentIndex == nil then -- 1484
					currentIndex = #allEntries + 1 -- 1484
				end -- 1484
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1485
			end -- 1482
			if right then -- 1489
				allClear() -- 1490
				if currentIndex == nil then -- 1491
					currentIndex = 0 -- 1491
				end -- 1491
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1492
			end -- 1489
		end -- 1457
		if not showEntry then -- 1496
			return -- 1496
		end -- 1496
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1498
			reloadDevEntry() -- 1502
		end -- 1498
		if initFooter then -- 1503
			initFooter = false -- 1504
		end -- 1503
		local width, height -- 1506
		do -- 1506
			local _obj_0 = App.visualSize -- 1506
			width, height = _obj_0.width, _obj_0.height -- 1506
		end -- 1506
		if isInEntry then -- 1507
			gamepadInputFocused = false -- 1508
		else -- 1510
			SetNextWindowBgAlpha(0.0) -- 1510
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1511
			SetNextWindowPos(Vec2.zero, "Always") -- 1512
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1513
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1514
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1515
						if not gamepadInputFocused then -- 1516
							SetWindowFocus("DoraGamepadInput") -- 1517
							gamepadInputFocused = true -- 1518
						end -- 1516
					end) -- 1515
				end) -- 1514
			end) -- 1513
		end -- 1507
		if isInEntry or showFooter then -- 1520
			SetNextWindowSize(Vec2(width, 50)) -- 1521
			SetNextWindowPos(Vec2(0, height - 50)) -- 1522
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1523
				return PushStyleVar("WindowRounding", 0, function() -- 1524
					return Begin("Footer", windowFlags, function() -- 1525
						Separator() -- 1526
						if iconTex then -- 1527
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1528
								showStats = not showStats -- 1529
								config.showStats = showStats -- 1530
							end -- 1528
							SameLine() -- 1531
						end -- 1527
						if Button(">_", Vec2(30, 30)) then -- 1532
							showConsole = not showConsole -- 1533
							config.showConsole = showConsole -- 1534
						end -- 1532
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1535
							SameLine() -- 1536
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1537
								emit("AppURLHandler", "register") -- 1538
							end -- 1537
						end -- 1535
						if isInEntry and updateState.available then -- 1539
							SameLine() -- 1540
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1541
								allClear() -- 1542
								enterDemoEntry({ -- 1544
									entryName = "SelfUpdater", -- 1544
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1545
								}) -- 1543
							end -- 1541
						end -- 1539
						if not isInEntry then -- 1546
							SameLine() -- 1547
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1548
							local currentIndex = nil -- 1549
							for i, entry in ipairs(allEntries) do -- 1550
								if currentEntry == entry then -- 1551
									currentIndex = i -- 1552
								end -- 1551
							end -- 1550
							if currentIndex then -- 1553
								if currentIndex > 1 then -- 1554
									SameLine() -- 1555
									if Button("<<", Vec2(30, 30)) then -- 1556
										allClear() -- 1557
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1558
									end -- 1556
								end -- 1554
								if currentIndex < #allEntries then -- 1559
									SameLine() -- 1560
									if Button(">>", Vec2(30, 30)) then -- 1561
										allClear() -- 1562
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1563
									end -- 1561
								end -- 1559
							end -- 1553
							SameLine() -- 1564
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1565
								reloadCurrentEntry() -- 1566
							end -- 1565
							if back then -- 1567
								allClear() -- 1568
								isInEntry = true -- 1569
								currentEntry = nil -- 1570
							end -- 1567
						end -- 1546
					end) -- 1525
				end) -- 1524
			end) -- 1523
		end -- 1520
		if isInEntry then -- 1572
			local showURL = true -- 1573
			local webIDEWidth -- 1574
			do -- 1574
				local base -- 1575
				if updateState.available then -- 1575
					base = 460 -- 1575
				else -- 1575
					base = 360 -- 1575
				end -- 1575
				local extra = 35 -- 1576
				webIDEWidth = base + extra -- 1577
			end -- 1574
			if width < webIDEWidth then -- 1578
				showURL = false -- 1578
			end -- 1578
			SetNextWindowBgAlpha(0.0) -- 1579
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1580
			Begin("Web IDE", displayWindowFlags, function() -- 1581
				local pending = AuthSession.getPending() -- 1582
				if pending and os.time() >= pending.expiresAt then -- 1583
					pending = nil -- 1583
				end -- 1583
				local hovered = false -- 1584
				if not pending and showURL then -- 1585
					do -- 1586
						local url -- 1586
						if webStatus ~= nil then -- 1586
							url = webStatus.url -- 1586
						end -- 1586
						if url then -- 1586
							if isDesktop and not config.fullScreen then -- 1587
								if urlClicked then -- 1588
									BeginDisabled(function() -- 1589
										return Button(url) -- 1589
									end) -- 1589
								elseif Button(url) then -- 1590
									urlClicked = once(function() -- 1591
										return sleep(5) -- 1591
									end) -- 1591
									App:openURL("http://localhost:8866") -- 1592
								end -- 1588
							else -- 1594
								TextColored(descColor, url) -- 1594
							end -- 1587
						else -- 1596
							TextColored(descColor, zh and '不可用' or 'not available') -- 1596
						end -- 1586
					end -- 1586
					hovered = IsItemHovered() -- 1597
				else -- 1599
					TextColored(descColor, "(?)") -- 1599
					hovered = IsItemHovered() -- 1600
				end -- 1585
				SameLine() -- 1601
				local themeColor = App.themeColor -- 1602
				if pending then -- 1603
					if not pending.approved then -- 1604
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1605
						local ttl = pending.ttl or 1 -- 1606
						PushStyleColor("Text", themeColor, function() -- 1607
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1608
							hovered = hovered or IsItemHovered() -- 1609
						end) -- 1607
						SameLine() -- 1610
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1611
							AuthSession.approvePending(pending.sessionId) -- 1612
						end -- 1611
						if hovered then -- 1613
							return BeginTooltip(function() -- 1614
								return PushTextWrapPos(280, function() -- 1615
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1616
								end) -- 1615
							end) -- 1614
						end -- 1613
					end -- 1604
				else -- 1618
					PushStyleColor("Text", themeColor, function() -- 1618
						local code = getAuthCode() -- 1619
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1620
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1621
						hovered = hovered or IsItemHovered() -- 1622
					end) -- 1618
					if hovered then -- 1623
						return BeginTooltip(function() -- 1624
							return PushTextWrapPos(280, function() -- 1625
								local url -- 1626
								if webStatus ~= nil then -- 1626
									url = webStatus.url -- 1626
								end -- 1626
								if url then -- 1626
									local address -- 1627
									if showURL then -- 1627
										address = "Web IDE" -- 1627
									else -- 1627
										address = url -- 1627
									end -- 1627
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1628
								else -- 1630
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1630
								end -- 1626
							end) -- 1625
						end) -- 1624
					end -- 1623
				end -- 1603
			end) -- 1581
		end -- 1572
		if not isInEntry then -- 1631
			SetNextWindowSize(Vec2(50, 50)) -- 1632
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1633
			PushStyleColor("WindowBg", transparant, function() -- 1634
				return Begin("Show", displayWindowFlags, function() -- 1634
					if width >= 370 then -- 1635
						local changed -- 1636
						changed, showFooter = Checkbox("##dev", showFooter) -- 1636
						if changed then -- 1636
							config.showFooter = showFooter -- 1637
						end -- 1636
					end -- 1635
				end) -- 1634
			end) -- 1634
		end -- 1631
		if isInEntry or showFooter then -- 1639
			if showStats then -- 1640
				PushStyleVar("WindowRounding", 0, function() -- 1641
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1642
					SetNextWindowSize(Vec2(0, height - 50)) -- 1643
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1644
					config.showStats = showStats -- 1645
				end) -- 1641
			end -- 1640
			if showConsole then -- 1646
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1647
				return PushStyleVar("WindowRounding", 6, function() -- 1648
					return ShowConsole() -- 1649
				end) -- 1648
			end -- 1646
		end -- 1639
	end) -- 1422
end -- 1407
do -- 1652
	local MaxWidth <const> = 960 -- 1653
	local checkIdle -- 1658
	if (function() -- 1658
		local _val_0 = App.platform -- 1658
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1658
	end)() then -- 1658
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1659
		checkIdle = function() -- 1660
			local now = App.runningTime -- 1661
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1662
			local pending = AuthSession.getPending() -- 1663
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1664
				lastInput = now -- 1668
			end -- 1664
			lastPos, lastScroll = pos, scroll -- 1669
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1670
				return emit("AppWebIDEIdle") -- 1671
			end -- 1670
		end -- 1660
	end -- 1658
	local toolOpen = false -- 1673
	local filterText = nil -- 1674
	allEntries.anyEntryMatched = false -- 1675
	allEntries.match = function(name) -- 1676
		local res = not filterText or name:lower():match(filterText) -- 1677
		if res then -- 1678
			allEntries.anyEntryMatched = true -- 1678
		end -- 1678
		return res -- 1679
	end -- 1676
	allEntries.thinSep = function() -- 1681
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1681
			return ImGui.SeparatorText("") -- 1681
		end) -- 1681
	end -- 1681
	entryWindow = threadLoop(function() -- 1683
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1684
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1685
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1686
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1687
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1688
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1689
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1690
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1691
		local connected = syncWebIDEControl() -- 1692
		if allEntries.waitingForIDE then -- 1693
			allEntries.waitingForIDE = not connected and App.webIDEEnabled and App.runningTime < 20 -- 1694
		end -- 1693
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1696
			if not allEntries.pendingPackagePath then -- 1697
				local path = App:takeReceivedFile() -- 1698
				if path ~= "" then -- 1699
					allEntries.pendingPackagePath = path -- 1699
				end -- 1699
			end -- 1697
			if allEntries.pendingPackagePath then -- 1700
				allEntries.mobileControl.pendingUIMode = true -- 1700
			end -- 1700
		end -- 1696
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1702
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1703
			allEntries.mobileControl.pendingUIMode = nil -- 1704
			applyUIMode(nextMode) -- 1705
		end -- 1702
		if mobileMode and not connected then -- 1706
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1707
				local _list_0 = getMobileFeedEntries() -- 1708
				for _index_0 = 1, #_list_0 do -- 1708
					local entry = _list_0[_index_0] -- 1708
					if entry.fileName == allEntries.importFocusedFile then -- 1709
						feedHost:emit("RestoreFeedEntry", entry) -- 1710
						allEntries.importReveal = false -- 1711
						break -- 1712
					end -- 1709
				end -- 1708
			end -- 1707
			if isInEntry and not feedHost then -- 1713
				applyUIMode(true) -- 1713
			end -- 1713
			return -- 1714
		end -- 1706
		if App.fpsLimited ~= config.fpsLimited then -- 1715
			config.fpsLimited = App.fpsLimited -- 1716
		end -- 1715
		if App.targetFPS ~= config.targetFPS then -- 1717
			config.targetFPS = App.targetFPS -- 1718
		end -- 1717
		if View.vsync ~= config.vsync then -- 1719
			config.vsync = View.vsync -- 1720
		end -- 1719
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1721
			config.fixedFPS = Director.scheduler.fixedFPS -- 1722
		end -- 1721
		if Director.profilerSending ~= config.webProfiler then -- 1723
			config.webProfiler = Director.profilerSending -- 1724
		end -- 1723
		if urlClicked then -- 1725
			local _, result = coroutine.resume(urlClicked) -- 1726
			if result then -- 1727
				coroutine.close(urlClicked) -- 1728
				urlClicked = nil -- 1729
			end -- 1727
		end -- 1725
		if not isInEntry then -- 1730
			return -- 1730
		end -- 1730
		if allEntries.waitingForIDE then -- 1731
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
	end) -- 1683
end -- 1652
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
local _anon_func_8 = function(webStatus) -- 2189
	if webStatus ~= nil then -- 2189
		return webStatus.url -- 2189
	end -- 2189
	return nil -- 2189
end -- 2189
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
			fileName = entry.fileName -- 2003
		} -- 1999
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2005
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2006
		local data = rememberedMobileFeedData -- 2007
		return thread(function() -- 2008
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2008
				{ -- 2008
					data -- 2008
				} -- 2008
			}) -- 2008
		end) -- 2008
	end -- 1997
	local restartMobileFeed -- 2009
	restartMobileFeed = function(entry) -- 2009
		if feedHost then -- 2010
			feedHost:removeFromParent(true) -- 2010
		end -- 2010
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2011
		local initialEntries = { } -- 2012
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2013
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2014
		feedOptions.initialEntries = initialEntries -- 2015
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2016
	end -- 2009
	local startMobilePlay -- 2017
	startMobilePlay = function(entry, resumeRemix) -- 2017
		if resumeRemix == nil then -- 2017
			resumeRemix = false -- 2017
		end -- 2017
		if HttpServer.wsConnectionCount > 0 then -- 2018
			return -- 2018
		end -- 2018
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2019
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2020
			if resumeRemix and remixHost and remixHost.parent then -- 2021
				remixHost.visible = true -- 2022
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2023
			else -- 2025
				restartMobileFeed(entry) -- 2025
			end -- 2021
			return -- 2026
		end -- 2019
		local originFeed = feedHost -- 2027
		local originRemix = resumeRemix and remixHost or nil -- 2028
		if originRemix then -- 2029
			originRemix.visible = false -- 2030
		else -- 2032
			if remixHost then -- 2032
				remixHost:removeFromParent(true) -- 2032
			end -- 2032
			remixHost = nil -- 2033
		end -- 2029
		mobileLaunchErrors[entry.id] = nil -- 2034
		entry.launchError = nil -- 2035
		local playActive = true -- 2036
		local playHost = nil -- 2037
		local restoreMobileFeed -- 2038
		restoreMobileFeed = function() -- 2038
			if not playActive then -- 2039
				return -- 2039
			end -- 2039
			playActive = false -- 2040
			if playHost and playHost.parent then -- 2042
				playHost:removeFromParent(true) -- 2042
			end -- 2042
			playHost = nil -- 2043
			if not isInEntry then -- 2044
				allClear() -- 2044
			end -- 2044
			isInEntry = true -- 2045
			currentEntry = nil -- 2046
			if originRemix and originRemix.parent and mobileMode then -- 2047
				originRemix.visible = true -- 2048
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2049
			else -- 2051
				return restartMobileFeed(entry) -- 2051
			end -- 2047
		end -- 2038
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2053
			onExit = function() -- 2053
				return restoreMobileFeed() -- 2053
			end, -- 2053
			onRuntimeError = function() -- 2054
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2055
				return restoreMobileFeed() -- 2056
			end -- 2054
		})) -- 2052
		return thread(function() -- 2058
			local launchEntry -- 2062
			if entry.projectKind then -- 2062
				launchEntry = { -- 2063
					fileName = entry.fileName, -- 2063
					workDir = entry.launchDir, -- 2063
					projectKind = entry.projectKind, -- 2063
					needsBuild = entry.needsBuild -- 2063
				} -- 2063
			else -- 2065
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2065
			end -- 2062
			local runId = allEntries.runId + 1 -- 2066
			local success, err = enterEntryAsync(launchEntry) -- 2067
			if not playActive then -- 2068
				return -- 2068
			end -- 2068
			if success and not err then -- 2069
				local transition = oldRequire("Script.Dev.RunTransition") -- 2070
				success, err = transition.waitForFrameAsync({ -- 2071
					getCurrentEntryStatus = getCurrentEntryStatus -- 2071
				}, runId) -- 2071
			end -- 2069
			if not playActive then -- 2072
				return -- 2072
			end -- 2072
			if success and not err then -- 2073
				if originFeed and originFeed.parent then -- 2074
					originFeed.visible = false -- 2074
				end -- 2074
				return -- 2075
			end -- 2073
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2076
			return restoreMobileFeed() -- 2077
		end) -- 2058
	end -- 2017
	feedOptions = { -- 2079
		takeReceivedFile = function() -- 2079
			if allEntries.pendingPackagePath then -- 2080
				local path = allEntries.pendingPackagePath -- 2081
				allEntries.pendingPackagePath = nil -- 2082
				return path -- 2083
			end -- 2080
			return App:takeReceivedFile() -- 2084
		end, -- 2079
		onSwitchMode = function() -- 2085
			if HttpServer.wsConnectionCount == 0 then -- 2085
				allEntries.mobileControl.pendingUIMode = false -- 2085
			end -- 2085
		end, -- 2085
		onShutdown = shutdownEngine, -- 2086
		deleteProject = function(entry) -- 2087
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2088
				return false -- 2088
			end -- 2088
			for _index_0 = 1, #gamesInDev do -- 2090
				local game = gamesInDev[_index_0] -- 2090
				local path = game.projectPath -- 2091
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2092
					goto _continue_0 -- 2092
				end -- 2092
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2093
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2094
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2095
					return false -- 2095
				end -- 2095
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2096
					return false -- 2096
				end -- 2096
				local trash = Path(Content.writablePath, ".trash") -- 2097
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2099
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2100
					return false -- 2100
				end -- 2100
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2101
					return false -- 2101
				end -- 2101
				if Content:exist(target) then -- 2102
					return false -- 2102
				end -- 2102
				if not Content:move(path, target) then -- 2103
					return false -- 2103
				end -- 2103
				updateEntries() -- 2104
				do -- 2105
					return true -- 2105
				end -- 2105
				::_continue_0:: -- 2091
			end -- 2090
			return false -- 2106
		end, -- 2087
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2107
		getLocalEntries = function(importedProjectPath) -- 2108
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2109
			feedOptions.dirtyProjectPath = nil -- 2110
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2111
			local cached = loadCachedCatalog() -- 2112
			if cached.success and cached.snapshot then -- 2113
				for _index_0 = 1, #items do -- 2114
					local entry = items[_index_0] -- 2114
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2115
					if resource then -- 2116
						entry.resource = resource -- 2117
						entry.catalogCommit = cached.snapshot.commit -- 2118
					end -- 2116
				end -- 2114
			end -- 2113
			return items -- 2119
		end, -- 2108
		syncDiscover = function(onProgress, onDone, force) -- 2120
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2120
		end, -- 2120
		getDiscoverEntries = function() -- 2121
			local cached = loadCachedCatalog() -- 2122
			if not (cached.success and cached.snapshot) then -- 2123
				return { } -- 2123
			end -- 2123
			local items = { } -- 2124
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2125
			for _index_0 = 1, #_list_0 do -- 2125
				local resource = _list_0[_index_0] -- 2125
				local installed = lifecycle.isMobileResourceReady(resource) -- 2126
				local installPath = getResourceInstallPath(resource.id) -- 2127
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2128
				items[#items + 1] = { -- 2130
					id = resource.id, -- 2130
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2131
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2132
					kind = "discover", -- 2133
					bannerFile = resource.bannerPath, -- 2134
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2135
					sourceUrl = resource.versions[1].sources[1].url, -- 2136
					workDir = installed and installPath or nil, -- 2137
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2138
					installed = installed, -- 2139
					importOnly = importOnly, -- 2140
					resource = resource, -- 2141
					catalogCommit = cached.snapshot.commit, -- 2142
					launchError = mobileLaunchErrors[resource.id] -- 2143
				} -- 2129
			end -- 2125
			return items -- 2145
		end, -- 2121
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2146
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2147
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2148
			end), repairIncomplete, isCanceled) -- 2147
		end, -- 2146
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2150
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2151
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2152
			end), isCanceled) -- 2151
		end, -- 2150
		createProject = function(name, language) -- 2154
			local result = projectCreate.createMobileProject(name, language) -- 2155
			if not result.success then -- 2156
				return result -- 2156
			end -- 2156
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2157
			for _index_0 = 1, #_list_0 do -- 2157
				local entry = _list_0[_index_0] -- 2157
				if entry.workDir == result.workDir then -- 2158
					return { -- 2159
						success = true, -- 2159
						entry = entry -- 2159
					} -- 2159
				end -- 2158
			end -- 2157
			return { -- 2160
				success = false, -- 2160
				error = "created-project-not-found" -- 2160
			} -- 2160
		end, -- 2154
		onPlay = function(entry) -- 2161
			return startMobilePlay(entry) -- 2161
		end, -- 2161
		onRemix = function(entry, createProject) -- 2162
			if HttpServer.wsConnectionCount > 0 then -- 2163
				return -- 2163
			end -- 2163
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2164
			local originFeed = feedHost -- 2165
			feedHost.visible = false -- 2166
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2168
				entry = entry, -- 2168
				createProject = createProject, -- 2169
				onProjectChanged = function(current) -- 2170
					feedOptions.dirtyProjectPath = current.workDir -- 2170
				end, -- 2170
				onBack = function() -- 2171
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2172
						if entry.workDir then -- 2173
							originFeed:emit("RestoreFeedEntry", entry) -- 2173
						end -- 2173
						originFeed.visible = true -- 2174
					end -- 2172
				end, -- 2171
				onPlay = function(current) -- 2175
					return startMobilePlay(current, true) -- 2175
				end -- 2175
			})) -- 2167
		end -- 2162
	} -- 2078
	if not (App.platform == "Emscripten") then -- 2178
		feedOptions.onOpenWebIDE = function() -- 2179
			if HttpServer.wsConnectionCount > 0 then -- 2180
				return -- 2180
			end -- 2180
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2181
			return trackMobileHost(panel.startMobileWebIDE({ -- 2183
				getState = function() -- 2183
					local code = getAuthCode() -- 2184
					local now = os.time() -- 2185
					local pending = AuthSession.getPending() -- 2186
					if pending and now >= pending.expiresAt then -- 2187
						pending = nil -- 2187
					end -- 2187
					return { -- 2189
						url = _anon_func_8(webStatus), -- 2189
						pin = code, -- 2190
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2191
						pending = pending -- 2192
					} -- 2188
				end, -- 2183
				approve = AuthSession.approvePending -- 2194
			})) -- 2182
		end -- 2179
	end -- 2178
	return restartMobileFeed() -- 2196
end -- 1966
if mobileMode then -- 2198
	applyUIMode(true) -- 2198
end -- 2198
return _module_0 -- 1
