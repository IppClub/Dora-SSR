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
	oldRequire("Script.Dev.RunTransition").cleanup() -- 800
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
	return status -- 936
end -- 924
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 924
local _anon_func_1 = function(_with_0) -- 1000
	local _val_0 = App.platform -- 1000
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 1000
end -- 1000
setupEventHandlers = function() -- 938
	local _with_0 = Director.postNode -- 939
	if windowsRenderer then -- 940
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 941
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 942
				return -- 942
			end -- 942
			config.windowsRenderer = backend -- 943
			config.godotRenderingMethod = method -- 944
			GodotNode.renderingMethod = method -- 945
		end) -- 941
	end -- 940
	if App.platform == "Windows" then -- 946
		_with_0:gslot("AppURLHandlerState", function(state) -- 947
			allEntries.urlHandlerState = state -- 948
			if state == "missing" then -- 949
				return emit("AppURLHandler", "register") -- 949
			end -- 949
		end) -- 947
		emit("AppURLHandler", "query") -- 950
	end -- 946
	_with_0:onAppEvent(function(eventType) -- 951
		if "Quit" == eventType then -- 952
			quit = true -- 953
			allClear() -- 954
			return clearTempFiles() -- 955
		elseif "Shutdown" == eventType then -- 956
			return stop() -- 957
		end -- 951
	end) -- 951
	_with_0:onAppChange(function(settingName) -- 958
		if "Theme" == settingName then -- 959
			config.themeColor = App.themeColor:toARGB() -- 960
		elseif "Locale" == settingName then -- 961
			config.locale = App.locale -- 962
			updateLocale() -- 963
			return teal.clear(true) -- 964
		elseif "FullScreen" == settingName then -- 965
			if isDesktop and isInEntry then -- 967
				config.fullScreen = App.fullScreen -- 967
			end -- 967
		elseif "Size" == settingName or "Position" == settingName then -- 968
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 969
				if "Position" == settingName then -- 971
					local _obj_0 = App.winPosition -- 971
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 971
				elseif "Size" == settingName then -- 972
					local _obj_0 = App.winSize -- 973
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 973
				end -- 970
			end -- 969
		end -- 958
	end) -- 958
	_with_0:onAppWS(function(event) -- 974
		if event.type == "Close" then -- 975
			if HttpServer.wsConnectionCount == 0 then -- 976
				updateEntries() -- 977
			end -- 976
			return -- 978
		end -- 975
		if not (event.type == "Receive") then -- 979
			return -- 979
		end -- 979
		local data = json.decode(event.msg) -- 980
		if not data then -- 981
			return -- 981
		end -- 981
		local _exp_0 = data.name -- 982
		if "SearchFiles" == _exp_0 then -- 983
			return handleSearchFiles(data) -- 984
		elseif "SearchFilesStop" == _exp_0 then -- 985
			if data.id == nil or data.id == activeSearchId then -- 986
				activeSearchId = 0 -- 987
			end -- 986
		end -- 982
	end) -- 974
	_with_0:slot("UpdateEntries", function() -- 988
		return updateEntries() -- 988
	end) -- 988
	_with_0:gslot("RepositoryImport", function(repository) -- 989
		return Director.systemScheduler:schedule(once(function() -- 990
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 991
				local importIDE = oldRequire("Dev.ImportIDE") -- 992
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 993
			end -- 991
			if mobileMode then -- 996
				clearMobileUI() -- 996
			end -- 996
			allClear() -- 997
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 1000
				emit("AppWebView", "/ide/hide", false) -- 1000
			end -- 1000
			return enterEntryAsync({ -- 1002
				entryName = "RepositoryImporter", -- 1002
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1003
				runKind = "tool", -- 1004
				argument = repository -- 1005
			}) -- 1001
		end)) -- 990
	end) -- 989
	_with_0:gslot("RepositoryImported", function() -- 1007
		return updateEntries() -- 1007
	end) -- 1007
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1008
		return Director.systemScheduler:schedule(once(function() -- 1009
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1010
				return -- 1010
			end -- 1010
			local project -- 1011
			if file then -- 1011
				project = Director:findProjectEntry(file, false, true) -- 1011
			end -- 1011
			if root then -- 1012
				project = project or Director:findProjectEntry(root, true, true) -- 1012
			end -- 1012
			if project and project.needsBuild then -- 1013
				project = Director:findProjectEntry(project.root, false) -- 1014
				if not (project and project.kind == "dora") then -- 1015
					project = nil -- 1015
				end -- 1015
			end -- 1013
			if not project then -- 1016
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1016
			end -- 1016
			allEntries.importRestoreIDE = false -- 1017
			allClear() -- 1018
			return thread(function() -- 1019
				return enterEntryAsync({ -- 1019
					entryName = Path:getName(project.root), -- 1019
					fileName = project.file, -- 1019
					workDir = project.root, -- 1019
					projectRoot = project.root, -- 1019
					projectKind = project.kind, -- 1019
					runKind = "project" -- 1019
				}) -- 1019
			end) -- 1019
		end)) -- 1009
	end) -- 1008
	_with_0:gslot("RepositoryImportDone", function() -- 1020
		return Director.systemScheduler:schedule(once(function() -- 1021
			stop() -- 1022
			if allEntries.importRestoreIDE then -- 1023
				allEntries.importRestoreIDE = false -- 1024
				return emit("AppWebView", "/ide/show", true) -- 1025
			end -- 1023
		end)) -- 1021
	end) -- 1020
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1026
		return Director.systemScheduler:schedule(once(function() -- 1027
			stop() -- 1028
			updateEntries() -- 1029
			local project = Director:findProjectEntry(root or file, true, true) -- 1030
			allEntries.importFocusedFile = project and project.file or file -- 1031
			allEntries.importReveal = true -- 1032
		end)) -- 1027
	end) -- 1026
	return _with_0 -- 939
end -- 938
setupEventHandlers() -- 1035
clearTempFiles() -- 1036
local downloadFile -- 1038
downloadFile = function(url, target) -- 1038
	return Director.systemScheduler:schedule(once(function() -- 1038
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1039
			if quit then -- 1040
				return true -- 1040
			end -- 1040
			emit("AppWS", "Send", json.encode({ -- 1042
				name = "Download", -- 1042
				url = url, -- 1042
				status = "downloading", -- 1042
				progress = current / total -- 1043
			})) -- 1041
			return false -- 1039
		end) -- 1039
		return emit("AppWS", "Send", json.encode(success and { -- 1046
			name = "Download", -- 1046
			url = url, -- 1046
			status = "completed", -- 1046
			progress = 1.0 -- 1047
		} or { -- 1049
			name = "Download", -- 1049
			url = url, -- 1049
			status = "failed", -- 1049
			progress = 0.0 -- 1050
		})) -- 1045
	end)) -- 1038
end -- 1038
_module_0["downloadFile"] = downloadFile -- 1038
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1111
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1111
	label.alignment = "Left" -- 1112
	label.textWidth = width - fontSize -- 1113
	label.text = err -- 1114
	return label -- 1111
end -- 1111
enterEntryAsync = function(entry) -- 1053
	allEntries.runId = allEntries.runId + 1 -- 1054
	local launchRunId = allEntries.runId -- 1055
	isInEntry, App.idled = false, false -- 1056
	emit(Profiler.EventName, "ClearLoader") -- 1057
	currentEntry = entry -- 1058
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1059
	local unloadError = oldRequire("Script.Dev.RunTransition").waitForUnloadAsync() -- 1060
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1061
		return false, "superseded" -- 1061
	end -- 1061
	local success, failure = xpcall(function() -- 1062
		if unloadError then -- 1063
			error(unloadError) -- 1063
		end -- 1063
		if workDir == nil then -- 1064
			workDir = entry.projectPath or Path:getPath(file) -- 1064
		end -- 1064
		if entry.needsBuild then -- 1065
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1066
			file, workDir, kind = project.file, project.root, project.kind -- 1067
		end -- 1065
		local _list_0 = GetProjectSearchPaths(workDir) -- 1068
		for _index_0 = 1, #_list_0 do -- 1068
			local directory = _list_0[_index_0] -- 1068
			Content:insertSearchPath(1, directory) -- 1069
		end -- 1068
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1070
			local ok, message = Director:runProjectGame(file) -- 1071
			if not ok then -- 1072
				error(message or "Could not start the project.") -- 1072
			end -- 1072
		else -- 1074
			local result -- 1074
			if kind and Path:getExt(file) == "yue" then -- 1074
				result = dofile(file) -- 1075
			else -- 1077
				result = require(file) -- 1077
			end -- 1074
			if "function" == type(result) then -- 1078
				result(entry.argument) -- 1078
			end -- 1078
		end -- 1070
		return nil -- 1079
	end, function(msg) -- 1079
		return debug.traceback(msg) -- 1081
	end) -- 1062
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1082
		return false, "superseded" -- 1082
	end -- 1082
	if not success then -- 1083
		local err = failure -- 1084
		Log("Error", err) -- 1085
		allClear() -- 1086
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1087
		local viewWidth, viewHeight -- 1088
		do -- 1088
			local _obj_0 = View.size -- 1088
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1088
		end -- 1088
		local width, height = viewWidth - 20, viewHeight - 20 -- 1089
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1090
		Director.ui:addChild((function() -- 1091
			local root = AlignNode() -- 1091
			do -- 1092
				local _obj_0 = App.bufferSize -- 1092
				width, height = _obj_0.width, _obj_0.height -- 1092
			end -- 1092
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1093
			root:onAppChange(function(settingName) -- 1094
				if settingName == "Size" then -- 1094
					do -- 1095
						local _obj_0 = App.bufferSize -- 1095
						width, height = _obj_0.width, _obj_0.height -- 1095
					end -- 1095
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1096
				end -- 1094
			end) -- 1094
			root:addChild((function() -- 1097
				local _with_0 = ScrollArea({ -- 1098
					width = width, -- 1098
					height = height, -- 1099
					paddingX = 0, -- 1100
					paddingY = 50, -- 1101
					viewWidth = height, -- 1102
					viewHeight = height -- 1103
				}) -- 1097
				root:onAlignLayout(function(w, h) -- 1105
					_with_0.position = Vec2(w / 2, h / 2) -- 1106
					w = w - 20 -- 1107
					h = h - 20 -- 1108
					_with_0.view.children.first.textWidth = w - fontSize -- 1109
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1110
				end) -- 1105
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1111
				return _with_0 -- 1097
			end)()) -- 1097
			return root -- 1091
		end)()) -- 1091
	end -- 1083
	return success, failure -- 1115
end -- 1053
_module_0["enterEntryAsync"] = enterEntryAsync -- 1053
local enterDemoEntry -- 1117
enterDemoEntry = function(entry) -- 1117
	return thread(function() -- 1117
		return enterEntryAsync(entry) -- 1117
	end) -- 1117
end -- 1117
local reloadCurrentEntry -- 1119
reloadCurrentEntry = function() -- 1119
	if currentEntry then -- 1120
		allClear() -- 1121
		return enterDemoEntry(currentEntry) -- 1122
	end -- 1120
end -- 1119
Director.clearColor = Color(0xff1a1a1a) -- 1124
local descColor = Color(0xffa1a1a1) -- 1125
local extraOperations = (function() -- 1128
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1129
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1130
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1131
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1132
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1133
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1134
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1135
	local backendValues = { -- 1136
		"auto", -- 1136
		"d3d12", -- 1136
		"opengl" -- 1136
	} -- 1136
	local methodValues = { -- 1137
		"auto", -- 1137
		"forward_plus", -- 1137
		"mobile", -- 1137
		"gl_compatibility" -- 1137
	} -- 1137
	local choiceIndex -- 1138
	choiceIndex = function(values, value) -- 1138
		for i, item in ipairs(values) do -- 1139
			if item == value then -- 1140
				return i -- 1140
			end -- 1140
		end -- 1139
		return 1 -- 1141
	end -- 1138
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1142
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1143
	local ossLicenses = nil -- 1144
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1145
	local workspaceState = { -- 1146
		failedSetFolder = false, -- 1146
		copyPathFeedbackUntil = 0 -- 1146
	} -- 1146
	local statusFlags = { -- 1147
		"NoResize", -- 1147
		"NoMove", -- 1147
		"NoCollapse", -- 1147
		"AlwaysAutoResize", -- 1147
		"NoSavedSettings" -- 1147
	} -- 1147
	return function() -- 1154
		local zh = useChinese -- 1155
		if isDesktop then -- 1156
			if windowsRenderer then -- 1157
				local _, active, actual = windowsRenderer() -- 1158
				local gl = active:match("^OpenGL") -- 1159
				local needs -- 1160
				needs = function(backend) -- 1160
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1160
				end -- 1160
				local rdSuffix = gl and needs("D3D12") or "" -- 1161
				local glSuffix = gl and "" or needs("OpenGL") -- 1162
				local labels = { -- 1163
					zh and "跟随工程" or "Project", -- 1163
					"Forward+", -- 1163
					"Mobile", -- 1163
					"Compatibility" -- 1163
				} -- 1163
				do -- 1164
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1164
						zh and "自动" or "Auto", -- 1164
						"D3D12", -- 1164
						"OpenGL" -- 1164
					}) -- 1164
					if changed then -- 1164
						config.windowsRenderer = backendValues[index] -- 1165
					end -- 1164
				end -- 1164
				do -- 1166
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1166
						labels[1], -- 1166
						labels[2] .. rdSuffix, -- 1166
						labels[3] .. rdSuffix, -- 1166
						labels[4] .. glSuffix -- 1166
					}) -- 1166
					if changed then -- 1166
						config.godotRenderingMethod = methodValues[index] -- 1167
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1168
					end -- 1166
				end -- 1166
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1169
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1170
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1171
			end -- 1157
			local alwaysOnTop = config.alwaysOnTop -- 1172
			do -- 1173
				local changed -- 1173
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1173
				if changed then -- 1173
					App.alwaysOnTop = alwaysOnTop -- 1174
					config.alwaysOnTop = alwaysOnTop -- 1175
				end -- 1173
			end -- 1173
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1176
			do -- 1177
				local changed -- 1177
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1177
				if changed then -- 1177
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1178
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1179
				end -- 1177
			end -- 1177
			SameLine() -- 1180
			TextColored(descColor, "(?)") -- 1181
			if IsItemHovered() then -- 1182
				BeginTooltip(function() -- 1183
					return PushTextWrapPos(360, function() -- 1184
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1185
					end) -- 1184
				end) -- 1183
			end -- 1182
		end -- 1156
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1200
		do -- 1204
			local changed -- 1204
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1204
			if changed then -- 1204
				config.showPreview = showPreview -- 1205
				updateEntries() -- 1206
				if not showPreview then -- 1207
					thread(function() -- 1208
						collectgarbage() -- 1209
						return Cache:removeUnused("Texture") -- 1210
					end) -- 1208
				end -- 1207
			end -- 1204
		end -- 1204
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1211
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1212
			if changed then -- 1212
				config.webIDEEnabled = webIDEEnabled -- 1213
				App.webIDEEnabled = webIDEEnabled -- 1214
			end -- 1212
		end -- 1211
		do -- 1215
			local themeColor = App.themeColor -- 1216
			local writablePath = config.writablePath -- 1217
			SeparatorText(zh and "工作目录" or "Workspace") -- 1218
			PushTextWrapPos(400, function() -- 1219
				return TextColored(themeColor, writablePath) -- 1220
			end) -- 1219
			if not isDesktop then -- 1221
				goto skipSetting -- 1221
			end -- 1221
			if Button(zh and "复制路径" or "Copy Path") then -- 1222
				App:setClipboardText(writablePath) -- 1223
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1224
			end -- 1222
			SameLine() -- 1225
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1226
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1227
					workspaceState.missingWorkspace = nil -- 1228
					if App.platform == "Windows" then -- 1229
						App:openURL(writablePath) -- 1230
					else -- 1232
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1232
							return string.format("%%%02X", char:byte()) -- 1232
						end) -- 1232
						App:openURL("file://" .. encodedPath) -- 1233
					end -- 1229
				else -- 1235
					workspaceState.missingWorkspace = writablePath -- 1235
				end -- 1227
			end -- 1226
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1236
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1237
			end -- 1236
			if workspaceState.missingWorkspace ~= writablePath then -- 1238
				workspaceState.missingWorkspace = nil -- 1238
			end -- 1238
			if workspaceState.missingWorkspace then -- 1239
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1240
			end -- 1239
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1241
			if Button(zh and "改变目录" or "Set Folder") then -- 1242
				chooseWorkspace(function(result) -- 1243
					if result.code == "INVALID_WORKSPACE" then -- 1244
						workspaceState.failedSetFolder = true -- 1244
					end -- 1244
				end) -- 1243
			end -- 1242
			if workspaceState.failedSetFolder then -- 1245
				workspaceState.failedSetFolder = false -- 1246
				OpenPopup(popupName) -- 1247
			end -- 1245
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1248
			BeginPopupModal(popupName, statusFlags, function() -- 1249
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1250
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1251
					return CloseCurrentPopup() -- 1252
				end -- 1251
			end) -- 1249
			SameLine() -- 1253
			if Button(zh and "使用默认" or "Use Default") then -- 1254
				setWorkspace(Content.appPath) -- 1255
			end -- 1254
			Separator() -- 1256
			::skipSetting:: -- 1257
		end -- 1215
		renderAgentStorage(zh) -- 1258
		if isOSSLicenseExist then -- 1259
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1260
				if not ossLicenses then -- 1261
					local licenseText = Content:load("LICENSES") -- 1262
					if licenseText then -- 1262
						local GSplit -- 1263
						do -- 1263
							local _obj_0 = require("Utils") -- 1263
							GSplit = _obj_0.GSplit -- 1263
						end -- 1263
						ossLicenses = { } -- 1264
						licenseText = licenseText:gsub("\r\n", "\n") -- 1265
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1266
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1267
							if name then -- 1267
								ossLicenses[#ossLicenses + 1] = { -- 1268
									name, -- 1268
									text -- 1268
								} -- 1268
							end -- 1267
						end -- 1266
					end -- 1262
				end -- 1261
				if ossLicenses then -- 1269
					OpenPopup(ossLicensePopup) -- 1269
				end -- 1269
			end -- 1260
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1270
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1271
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1272
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1273
				return BeginPopupModal(ossLicensePopup, true, { -- 1276
					"NoSavedSettings" -- 1276
				}, function() -- 1277
					for _index_0 = 1, #ossLicenses do -- 1278
						local _des_0 = ossLicenses[_index_0] -- 1278
						local firstLine, text = _des_0[1], _des_0[2] -- 1278
						local name, license = firstLine:match("(.+): (.+)") -- 1280
						if name then -- 1280
							TextColored(themeColor, name) -- 1281
							SameLine() -- 1282
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1283
								return TextWrapped(text) -- 1283
							end) -- 1283
						end -- 1280
					end -- 1278
				end) -- 1273
			end) -- 1273
		end -- 1259
		if not App.debugging then -- 1286
			return -- 1286
		end -- 1286
		return TreeNode(zh and "开发操作" or "Development", function() -- 1287
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1288
				OpenPopup("build") -- 1288
			end -- 1288
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1289
				return BeginPopup("build", function() -- 1289
					if Selectable(zh and "编译" or "Compile") then -- 1290
						doCompile(false) -- 1290
					end -- 1290
					Separator() -- 1291
					if Selectable(zh and "压缩" or "Minify") then -- 1292
						doCompile(true) -- 1292
					end -- 1292
					Separator() -- 1293
					if Selectable(zh and "清理" or "Clean") then -- 1294
						return doClean() -- 1294
					end -- 1294
				end) -- 1289
			end) -- 1289
			if isInEntry then -- 1295
				if waitForWebStart then -- 1296
					BeginDisabled(function() -- 1297
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1297
					end) -- 1297
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1298
					reloadDevEntry() -- 1299
				end -- 1296
			end -- 1295
			do -- 1300
				local changed -- 1300
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1300
				if changed then -- 1300
					View.scale = scaleContent and screenScale or 1 -- 1301
				end -- 1300
			end -- 1300
			do -- 1302
				local changed -- 1302
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1302
				if changed then -- 1302
					config.engineDev = engineDev -- 1303
				end -- 1302
			end -- 1302
			do -- 1304
				local changed -- 1304
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1304
				if changed then -- 1304
					config.webIDETourCompleted = webIDETourCompleted -- 1305
				end -- 1304
			end -- 1304
			if testingThread then -- 1306
				return BeginDisabled(function() -- 1307
					return Button(zh and "开始自动测试" or "Test automatically") -- 1307
				end) -- 1307
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1308
				testingThread = thread(function() -- 1309
					local _ <close> = setmetatable({ }, { -- 1310
						__close = function() -- 1310
							allClear() -- 1311
							testingThread = nil -- 1312
							isInEntry = true -- 1313
							currentEntry = nil -- 1314
							return print("Testing done!") -- 1315
						end -- 1310
					}) -- 1310
					for _, entry in ipairs(allEntries) do -- 1316
						allClear() -- 1317
						print("Start " .. tostring(entry.entryName)) -- 1318
						enterDemoEntry(entry) -- 1319
						sleep(2) -- 1320
						print("Stop " .. tostring(entry.entryName)) -- 1321
					end -- 1316
				end) -- 1309
			end -- 1306
		end) -- 1287
	end -- 1154
end)() -- 1128
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1324
local iconTex = nil -- 1325
Director.systemScheduler:schedule(once(function() -- 1326
	if Cache:loadAsync(icon) then -- 1326
		iconTex = Texture2D(icon) -- 1326
	end -- 1326
end)) -- 1326
local webStatus = nil -- 1328
local urlClicked = nil -- 1329
local authCode = string.format("%06d", math.random(0, 999999)) -- 1331
local authCodeExpiresAt = os.time() + 30.0 -- 1333
local invalidateAuthCode -- 1334
invalidateAuthCode = function() -- 1334
	authCode = string.format("%06d", math.random(0, 999999)) -- 1335
	authCodeExpiresAt = os.time() + 30.0 -- 1336
end -- 1334
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1334
local getAuthCode -- 1337
getAuthCode = function() -- 1337
	if os.time() >= authCodeExpiresAt then -- 1338
		invalidateAuthCode() -- 1338
	end -- 1338
	return authCode -- 1339
end -- 1337
_module_0["getAuthCode"] = getAuthCode -- 1337
local AuthSession -- 1341
do -- 1341
	local pending = nil -- 1342
	local session = nil -- 1343
	AuthSession = { -- 1345
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1345
			pending = { -- 1347
				sessionId = sessionId, -- 1347
				confirmCode = confirmCode, -- 1348
				expiresAt = expiresAt, -- 1349
				ttl = ttl, -- 1350
				approved = false -- 1351
			} -- 1346
		end, -- 1345
		getPending = function() -- 1353
			return pending -- 1353
		end, -- 1353
		approvePending = function(sessionId) -- 1355
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1356
				pending.approved = true -- 1357
				return true -- 1358
			end -- 1356
			return false -- 1359
		end, -- 1355
		clearPending = function() -- 1361
			pending = nil -- 1361
		end, -- 1361
		setSession = function(sessionId, sessionSecret) -- 1363
			session = { -- 1365
				sessionId = sessionId, -- 1365
				sessionSecret = sessionSecret -- 1366
			} -- 1364
		end, -- 1363
		getSession = function() -- 1368
			return session -- 1368
		end -- 1368
	} -- 1344
end -- 1341
_module_0["AuthSession"] = AuthSession -- 1341
local transparant = Color(0x0) -- 1371
local windowFlags = { -- 1372
	"NoTitleBar", -- 1372
	"NoResize", -- 1372
	"NoMove", -- 1372
	"NoCollapse", -- 1372
	"NoSavedSettings", -- 1372
	"NoFocusOnAppearing", -- 1372
	"NoBringToFrontOnFocus" -- 1372
} -- 1372
local statusFlags = { -- 1381
	"NoTitleBar", -- 1381
	"NoResize", -- 1381
	"NoMove", -- 1381
	"NoCollapse", -- 1381
	"AlwaysAutoResize", -- 1381
	"NoSavedSettings" -- 1381
} -- 1381
local displayWindowFlags = { -- 1389
	"NoDecoration", -- 1389
	"NoSavedSettings", -- 1389
	"NoMove", -- 1389
	"NoScrollWithMouse", -- 1389
	"AlwaysAutoResize", -- 1389
	"NoFocusOnAppearing" -- 1389
} -- 1389
local shutdownEngine -- 1397
shutdownEngine = function() -- 1397
	allClear() -- 1398
	App.devMode = false -- 1399
	return App:shutdown() -- 1400
end -- 1397
local _anon_func_3 = function(allEntries, currentIndex) -- 1461
	if currentIndex > 1 then -- 1461
		return allEntries[currentIndex - 1] -- 1462
	else -- 1464
		return allEntries[#allEntries] -- 1464
	end -- 1461
end -- 1461
local _anon_func_4 = function(allEntries, currentIndex) -- 1468
	if currentIndex < #allEntries then -- 1468
		return allEntries[currentIndex + 1] -- 1469
	else -- 1471
		return allEntries[1] -- 1471
	end -- 1468
end -- 1468
local _anon_func_5 = function(allEntries) -- 1511
	local _val_0 = allEntries.urlHandlerState -- 1511
	return "other" == _val_0 or "error" == _val_0 -- 1511
end -- 1511
do -- 1403
	local gamepadInputWindowFlags = { -- 1404
		"NoDecoration", -- 1404
		"NoSavedSettings", -- 1404
		"NoMove", -- 1404
		"NoScrollbar", -- 1404
		"NoScrollWithMouse", -- 1404
		"NoFocusOnAppearing", -- 1404
		"NoBringToFrontOnFocus" -- 1404
	} -- 1404
	local initFooter = true -- 1413
	local gamepadInputFocused = false -- 1414
	footerWindow = threadLoop(function() -- 1415
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1416
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1417
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1418
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1419
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1420
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1421
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1422
		if mobileMode then -- 1423
			return -- 1423
		end -- 1423
		local zh = useChinese -- 1424
		if HttpServer.wsConnectionCount > 0 then -- 1425
			return -- 1426
		end -- 1425
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1427
			if App.platform == "Emscripten" then -- 1428
				stop() -- 1430
			else -- 1432
				shutdownEngine() -- 1432
			end -- 1428
		end -- 1427
		do -- 1433
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1434
			if ctrl and Keyboard:isKeyDown("Q") then -- 1435
				stop() -- 1436
			end -- 1435
			if ctrl and Keyboard:isKeyDown("Z") then -- 1437
				reloadCurrentEntry() -- 1438
			end -- 1437
			if ctrl and Keyboard:isKeyDown(",") then -- 1439
				if showFooter then -- 1440
					showStats = not showStats -- 1440
				else -- 1440
					showStats = true -- 1440
				end -- 1440
				showFooter = true -- 1441
				config.showFooter = showFooter -- 1442
				config.showStats = showStats -- 1443
			end -- 1439
			if ctrl and Keyboard:isKeyDown(".") then -- 1444
				if showFooter then -- 1445
					showConsole = not showConsole -- 1445
				else -- 1445
					showConsole = true -- 1445
				end -- 1445
				showFooter = true -- 1446
				config.showFooter = showFooter -- 1447
				config.showConsole = showConsole -- 1448
			end -- 1444
			if ctrl and Keyboard:isKeyDown("/") then -- 1449
				showFooter = not showFooter -- 1450
				config.showFooter = showFooter -- 1451
			end -- 1449
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1452
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1453
			local currentIndex = nil -- 1454
			for i, entry in ipairs(allEntries) do -- 1455
				if currentEntry == entry then -- 1456
					currentIndex = i -- 1457
				end -- 1456
			end -- 1455
			if left then -- 1458
				allClear() -- 1459
				if currentIndex == nil then -- 1460
					currentIndex = #allEntries + 1 -- 1460
				end -- 1460
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1461
			end -- 1458
			if right then -- 1465
				allClear() -- 1466
				if currentIndex == nil then -- 1467
					currentIndex = 0 -- 1467
				end -- 1467
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1468
			end -- 1465
		end -- 1433
		if not showEntry then -- 1472
			return -- 1472
		end -- 1472
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1474
			reloadDevEntry() -- 1478
		end -- 1474
		if initFooter then -- 1479
			initFooter = false -- 1480
		end -- 1479
		local width, height -- 1482
		do -- 1482
			local _obj_0 = App.visualSize -- 1482
			width, height = _obj_0.width, _obj_0.height -- 1482
		end -- 1482
		if isInEntry then -- 1483
			gamepadInputFocused = false -- 1484
		else -- 1486
			SetNextWindowBgAlpha(0.0) -- 1486
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1487
			SetNextWindowPos(Vec2.zero, "Always") -- 1488
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1489
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1490
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1491
						if not gamepadInputFocused then -- 1492
							SetWindowFocus("DoraGamepadInput") -- 1493
							gamepadInputFocused = true -- 1494
						end -- 1492
					end) -- 1491
				end) -- 1490
			end) -- 1489
		end -- 1483
		if isInEntry or showFooter then -- 1496
			SetNextWindowSize(Vec2(width, 50)) -- 1497
			SetNextWindowPos(Vec2(0, height - 50)) -- 1498
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1499
				return PushStyleVar("WindowRounding", 0, function() -- 1500
					return Begin("Footer", windowFlags, function() -- 1501
						Separator() -- 1502
						if iconTex then -- 1503
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1504
								showStats = not showStats -- 1505
								config.showStats = showStats -- 1506
							end -- 1504
							SameLine() -- 1507
						end -- 1503
						if Button(">_", Vec2(30, 30)) then -- 1508
							showConsole = not showConsole -- 1509
							config.showConsole = showConsole -- 1510
						end -- 1508
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1511
							SameLine() -- 1512
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1513
								emit("AppURLHandler", "register") -- 1514
							end -- 1513
						end -- 1511
						if isInEntry and updateState.available then -- 1515
							SameLine() -- 1516
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1517
								allClear() -- 1518
								enterDemoEntry({ -- 1520
									entryName = "SelfUpdater", -- 1520
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1521
								}) -- 1519
							end -- 1517
						end -- 1515
						if not isInEntry then -- 1522
							SameLine() -- 1523
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1524
							local currentIndex = nil -- 1525
							for i, entry in ipairs(allEntries) do -- 1526
								if currentEntry == entry then -- 1527
									currentIndex = i -- 1528
								end -- 1527
							end -- 1526
							if currentIndex then -- 1529
								if currentIndex > 1 then -- 1530
									SameLine() -- 1531
									if Button("<<", Vec2(30, 30)) then -- 1532
										allClear() -- 1533
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1534
									end -- 1532
								end -- 1530
								if currentIndex < #allEntries then -- 1535
									SameLine() -- 1536
									if Button(">>", Vec2(30, 30)) then -- 1537
										allClear() -- 1538
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1539
									end -- 1537
								end -- 1535
							end -- 1529
							SameLine() -- 1540
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1541
								reloadCurrentEntry() -- 1542
							end -- 1541
							if back then -- 1543
								allClear() -- 1544
								isInEntry = true -- 1545
								currentEntry = nil -- 1546
							end -- 1543
						end -- 1522
					end) -- 1501
				end) -- 1500
			end) -- 1499
		end -- 1496
		if isInEntry then -- 1548
			local showURL = true -- 1549
			local webIDEWidth -- 1550
			do -- 1550
				local base -- 1551
				if updateState.available then -- 1551
					base = 460 -- 1551
				else -- 1551
					base = 360 -- 1551
				end -- 1551
				local extra = 35 -- 1552
				webIDEWidth = base + extra -- 1553
			end -- 1550
			if width < webIDEWidth then -- 1554
				showURL = false -- 1554
			end -- 1554
			SetNextWindowBgAlpha(0.0) -- 1555
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1556
			Begin("Web IDE", displayWindowFlags, function() -- 1557
				local pending = AuthSession.getPending() -- 1558
				if pending and os.time() >= pending.expiresAt then -- 1559
					pending = nil -- 1559
				end -- 1559
				local hovered = false -- 1560
				if not pending and showURL then -- 1561
					do -- 1562
						local url -- 1562
						if webStatus ~= nil then -- 1562
							url = webStatus.url -- 1562
						end -- 1562
						if url then -- 1562
							if isDesktop and not config.fullScreen then -- 1563
								if urlClicked then -- 1564
									BeginDisabled(function() -- 1565
										return Button(url) -- 1565
									end) -- 1565
								elseif Button(url) then -- 1566
									urlClicked = once(function() -- 1567
										return sleep(5) -- 1567
									end) -- 1567
									App:openURL("http://localhost:8866") -- 1568
								end -- 1564
							else -- 1570
								TextColored(descColor, url) -- 1570
							end -- 1563
						else -- 1572
							TextColored(descColor, zh and '不可用' or 'not available') -- 1572
						end -- 1562
					end -- 1562
					hovered = IsItemHovered() -- 1573
				else -- 1575
					TextColored(descColor, "(?)") -- 1575
					hovered = IsItemHovered() -- 1576
				end -- 1561
				SameLine() -- 1577
				local themeColor = App.themeColor -- 1578
				if pending then -- 1579
					if not pending.approved then -- 1580
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1581
						local ttl = pending.ttl or 1 -- 1582
						PushStyleColor("Text", themeColor, function() -- 1583
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1584
							hovered = hovered or IsItemHovered() -- 1585
						end) -- 1583
						SameLine() -- 1586
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1587
							AuthSession.approvePending(pending.sessionId) -- 1588
						end -- 1587
						if hovered then -- 1589
							return BeginTooltip(function() -- 1590
								return PushTextWrapPos(280, function() -- 1591
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1592
								end) -- 1591
							end) -- 1590
						end -- 1589
					end -- 1580
				else -- 1594
					PushStyleColor("Text", themeColor, function() -- 1594
						local code = getAuthCode() -- 1595
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1596
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1597
						hovered = hovered or IsItemHovered() -- 1598
					end) -- 1594
					if hovered then -- 1599
						return BeginTooltip(function() -- 1600
							return PushTextWrapPos(280, function() -- 1601
								local url -- 1602
								if webStatus ~= nil then -- 1602
									url = webStatus.url -- 1602
								end -- 1602
								if url then -- 1602
									local address -- 1603
									if showURL then -- 1603
										address = "Web IDE" -- 1603
									else -- 1603
										address = url -- 1603
									end -- 1603
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1604
								else -- 1606
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1606
								end -- 1602
							end) -- 1601
						end) -- 1600
					end -- 1599
				end -- 1579
			end) -- 1557
		end -- 1548
		if not isInEntry then -- 1607
			SetNextWindowSize(Vec2(50, 50)) -- 1608
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1609
			PushStyleColor("WindowBg", transparant, function() -- 1610
				return Begin("Show", displayWindowFlags, function() -- 1610
					if width >= 370 then -- 1611
						local changed -- 1612
						changed, showFooter = Checkbox("##dev", showFooter) -- 1612
						if changed then -- 1612
							config.showFooter = showFooter -- 1613
						end -- 1612
					end -- 1611
				end) -- 1610
			end) -- 1610
		end -- 1607
		if isInEntry or showFooter then -- 1615
			if showStats then -- 1616
				PushStyleVar("WindowRounding", 0, function() -- 1617
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1618
					SetNextWindowSize(Vec2(0, height - 50)) -- 1619
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1620
					config.showStats = showStats -- 1621
				end) -- 1617
			end -- 1616
			if showConsole then -- 1622
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1623
				return PushStyleVar("WindowRounding", 6, function() -- 1624
					return ShowConsole() -- 1625
				end) -- 1624
			end -- 1622
		end -- 1615
	end) -- 1415
end -- 1403
do -- 1628
	local MaxWidth <const> = 960 -- 1629
	local checkIdle -- 1634
	if (function() -- 1634
		local _val_0 = App.platform -- 1634
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1634
	end)() then -- 1634
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1635
		checkIdle = function() -- 1636
			local now = App.runningTime -- 1637
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1638
			local pending = AuthSession.getPending() -- 1639
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1640
				lastInput = now -- 1644
			end -- 1640
			lastPos, lastScroll = pos, scroll -- 1645
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1646
				return emit("AppWebIDEIdle") -- 1647
			end -- 1646
		end -- 1636
	end -- 1634
	local toolOpen = false -- 1649
	local filterText = nil -- 1650
	allEntries.anyEntryMatched = false -- 1651
	allEntries.match = function(name) -- 1652
		local res = not filterText or name:lower():match(filterText) -- 1653
		if res then -- 1654
			allEntries.anyEntryMatched = true -- 1654
		end -- 1654
		return res -- 1655
	end -- 1652
	allEntries.thinSep = function() -- 1657
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1657
			return ImGui.SeparatorText("") -- 1657
		end) -- 1657
	end -- 1657
	entryWindow = threadLoop(function() -- 1659
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1660
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1661
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1662
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1663
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1664
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1665
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1666
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1667
		local connected = syncWebIDEControl() -- 1668
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1670
			if not allEntries.pendingPackagePath then -- 1671
				local path = App:takeReceivedFile() -- 1672
				if path ~= "" then -- 1673
					allEntries.pendingPackagePath = path -- 1673
				end -- 1673
			end -- 1671
			if allEntries.pendingPackagePath then -- 1674
				allEntries.mobileControl.pendingUIMode = true -- 1674
			end -- 1674
		end -- 1670
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1676
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1677
			allEntries.mobileControl.pendingUIMode = nil -- 1678
			applyUIMode(nextMode) -- 1679
		end -- 1676
		if mobileMode and not connected then -- 1680
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1681
				local _list_0 = getMobileFeedEntries() -- 1682
				for _index_0 = 1, #_list_0 do -- 1682
					local entry = _list_0[_index_0] -- 1682
					if entry.fileName == allEntries.importFocusedFile then -- 1683
						feedHost:emit("RestoreFeedEntry", entry) -- 1684
						allEntries.importReveal = false -- 1685
						break -- 1686
					end -- 1683
				end -- 1682
			end -- 1681
			if isInEntry and not feedHost then -- 1687
				applyUIMode(true) -- 1687
			end -- 1687
			return -- 1688
		end -- 1680
		if App.fpsLimited ~= config.fpsLimited then -- 1689
			config.fpsLimited = App.fpsLimited -- 1690
		end -- 1689
		if App.targetFPS ~= config.targetFPS then -- 1691
			config.targetFPS = App.targetFPS -- 1692
		end -- 1691
		if View.vsync ~= config.vsync then -- 1693
			config.vsync = View.vsync -- 1694
		end -- 1693
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1695
			config.fixedFPS = Director.scheduler.fixedFPS -- 1696
		end -- 1695
		if Director.profilerSending ~= config.webProfiler then -- 1697
			config.webProfiler = Director.profilerSending -- 1698
		end -- 1697
		if urlClicked then -- 1699
			local _, result = coroutine.resume(urlClicked) -- 1700
			if result then -- 1701
				coroutine.close(urlClicked) -- 1702
				urlClicked = nil -- 1703
			end -- 1701
		end -- 1699
		if not isInEntry then -- 1704
			return -- 1704
		end -- 1704
		local zh = useChinese -- 1705
		local themeColor = App.themeColor -- 1706
		if connected then -- 1707
			if checkIdle then -- 1708
				emit("AppWebIDEIdle") -- 1708
			end -- 1708
			local width, height -- 1709
			do -- 1709
				local _obj_0 = App.visualSize -- 1709
				width, height = _obj_0.width, _obj_0.height -- 1709
			end -- 1709
			SetNextWindowBgAlpha(0.5) -- 1710
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1711
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1712
				Separator() -- 1713
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1714
				if iconTex then -- 1715
					Image(icon, Vec2(24, 24)) -- 1716
					SameLine() -- 1717
				end -- 1715
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1718
				TextColored(descColor, slogon) -- 1719
				return Separator() -- 1720
			end) -- 1712
			return -- 1721
		end -- 1707
		if not showEntry then -- 1722
			return -- 1722
		end -- 1722
		local fullWidth, height -- 1723
		do -- 1723
			local _obj_0 = App.visualSize -- 1723
			fullWidth, height = _obj_0.width, _obj_0.height -- 1723
		end -- 1723
		local width = math.min(MaxWidth, fullWidth) -- 1724
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1725
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1726
		SetNextWindowPos(Vec2.zero) -- 1727
		SetNextWindowBgAlpha(0) -- 1728
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1729
		do -- 1730
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1731
				return Begin("Dora Dev", windowFlags, function() -- 1732
					Dummy(Vec2(fullWidth - 20, 0)) -- 1733
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1734
					SameLine() -- 1735
					if Button(zh and "Go 模式" or "Go Mode") then -- 1736
						setUIMode("mobile") -- 1737
					end -- 1736
					if fullWidth >= 540 then -- 1738
						SameLine() -- 1739
						Dummy(Vec2(fullWidth - 540, 0)) -- 1740
						SameLine() -- 1741
						SetNextItemWidth(zh and -95 or -140) -- 1742
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1743
							"AutoSelectAll" -- 1743
						}) then -- 1743
							config.filter = filterBuf.text -- 1744
							allEntries.importFocusedFile = nil -- 1745
							allEntries.importReveal = false -- 1746
						end -- 1743
						SameLine() -- 1747
						if Button(zh and '下载' or 'Download') then -- 1748
							ImGui.OpenPopup("project-download") -- 1748
						end -- 1748
						ImGui.BeginPopup("project-download", function() -- 1749
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1750
								emit("RepositoryImport", nil) -- 1751
							end -- 1750
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1752
								allClear() -- 1753
								return enterDemoEntry({ -- 1755
									entryName = "ResourceDownloader", -- 1755
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1756
								}) -- 1754
							end -- 1752
						end) -- 1749
					end -- 1738
					return Separator() -- 1757
				end) -- 1732
			end) -- 1731
		end -- 1730
		allEntries.anyEntryMatched = false -- 1759
		SetNextWindowPos(Vec2(0, 50)) -- 1760
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1761
		local scrollbarSize <const> = 25 -- 1763
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1764
		do -- 1765
			return PushStyleColor("WindowBg", transparant, function() -- 1766
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1767
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1768
						return PushStyleVar("Alpha", 1, function() -- 1769
							return Begin("Content", windowFlags, function() -- 1770
								local DemoViewWidth <const> = 220 -- 1771
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1772
								if filterText then -- 1773
									filterText = filterText:lower() -- 1773
								end -- 1773
								if App.platform == "Emscripten" then -- 1774
									Dora.globals.webProjects.draw(zh, themeColor) -- 1775
									allEntries.anyEntryMatched = true -- 1776
								end -- 1774
								if #gamesInDev > 0 then -- 1777
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1778
									Columns(columns, false) -- 1779
									local realViewWidth = GetColumnWidth() - 50 -- 1780
									for _index_0 = 1, #gamesInDev do -- 1781
										local game = gamesInDev[_index_0] -- 1781
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1782
										local displayName = getEntryTitle(game) -- 1790
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1791
											allEntries.anyEntryMatched = true -- 1792
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1793
											SameLine() -- 1794
											if allEntries.importFocusedFile == fileName then -- 1795
												PushStyleColor("Text", themeColor, function() -- 1796
													return TextWrapped(displayName) -- 1796
												end) -- 1796
											else -- 1798
												TextWrapped(displayName) -- 1798
											end -- 1795
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1799
												ImGui.SetScrollHereY(0.5) -- 1800
												allEntries.importReveal = false -- 1801
											end -- 1799
											if columns > 1 then -- 1802
												if bannerFile and bannerTex then -- 1803
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1804
													local displayWidth <const> = realViewWidth -- 1805
													texHeight = displayWidth * texHeight / texWidth -- 1806
													texWidth = displayWidth -- 1807
													Dummy(Vec2.zero) -- 1808
													SameLine() -- 1809
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1810
												end -- 1803
											else -- 1812
												if bannerFile and bannerTex then -- 1812
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1813
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1814
													local sizing = 0.8 -- 1815
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1816
													texWidth = displayWidth * sizing -- 1817
													if texWidth > 500 then -- 1818
														sizing = 0.6 -- 1819
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1820
														texWidth = displayWidth * sizing -- 1821
													end -- 1818
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1822
													Dummy(Vec2(padding, 0)) -- 1823
													SameLine() -- 1824
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1825
												end -- 1812
											end -- 1802
											if game.needsBuild then -- 1826
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1827
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1828
												enterDemoEntry(game) -- 1829
											end -- 1826
											if #tests == 0 and #examples == 0 then -- 1830
												allEntries.thinSep() -- 1831
											end -- 1830
											NextColumn() -- 1832
										end -- 1791
										local showSep = false -- 1833
										if #examples > 0 then -- 1834
											local showExample = false -- 1835
											for _index_1 = 1, #examples do -- 1836
												local _des_0 = examples[_index_1] -- 1836
												local entryName = _des_0.entryName -- 1836
												if allEntries.match(entryName) then -- 1837
													showExample = true -- 1837
													break -- 1837
												end -- 1837
											end -- 1836
											if showExample then -- 1838
												showSep = true -- 1839
												Columns(1, false) -- 1840
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1841
												SameLine() -- 1842
												local opened -- 1843
												if (filterText ~= nil) then -- 1843
													opened = showExample -- 1843
												else -- 1843
													opened = false -- 1843
												end -- 1843
												if game.exampleOpen == nil then -- 1844
													game.exampleOpen = opened -- 1844
												end -- 1844
												SetNextItemOpen(game.exampleOpen) -- 1845
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1846
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1847
														Columns(maxColumns, false) -- 1848
														for _index_1 = 1, #examples do -- 1849
															local example = examples[_index_1] -- 1849
															local entryName = example.entryName -- 1850
															if not allEntries.match(entryName) then -- 1851
																goto _continue_0 -- 1851
															end -- 1851
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1852
																if Button(entryName, Vec2(-1, 40)) then -- 1853
																	enterDemoEntry(example) -- 1854
																end -- 1853
																return NextColumn() -- 1855
															end) -- 1852
															opened = true -- 1856
															::_continue_0:: -- 1850
														end -- 1849
													end) -- 1847
												end) -- 1846
												game.exampleOpen = opened -- 1857
											end -- 1838
										end -- 1834
										if #tests > 0 then -- 1858
											local showTest = false -- 1859
											for _index_1 = 1, #tests do -- 1860
												local _des_0 = tests[_index_1] -- 1860
												local entryName = _des_0.entryName -- 1860
												if allEntries.match(entryName) then -- 1861
													showTest = true -- 1861
													break -- 1861
												end -- 1861
											end -- 1860
											if showTest then -- 1862
												showSep = true -- 1863
												Columns(1, false) -- 1864
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1865
												SameLine() -- 1866
												local opened -- 1867
												if (filterText ~= nil) then -- 1867
													opened = showTest -- 1867
												else -- 1867
													opened = false -- 1867
												end -- 1867
												if game.testOpen == nil then -- 1868
													game.testOpen = opened -- 1868
												end -- 1868
												SetNextItemOpen(game.testOpen) -- 1869
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1870
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1871
														Columns(maxColumns, false) -- 1872
														for _index_1 = 1, #tests do -- 1873
															local test = tests[_index_1] -- 1873
															local entryName = test.entryName -- 1874
															if not allEntries.match(entryName) then -- 1875
																goto _continue_0 -- 1875
															end -- 1875
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1876
																if Button(entryName, Vec2(-1, 40)) then -- 1877
																	enterDemoEntry(test) -- 1878
																end -- 1877
																return NextColumn() -- 1879
															end) -- 1876
															opened = true -- 1880
															::_continue_0:: -- 1874
														end -- 1873
													end) -- 1871
												end) -- 1870
												game.testOpen = opened -- 1881
											end -- 1862
										end -- 1858
										if showSep then -- 1882
											Columns(1, false) -- 1883
											allEntries.thinSep() -- 1884
											Columns(columns, false) -- 1885
										end -- 1882
									end -- 1781
								end -- 1777
								if #doraTools > 0 then -- 1886
									local showTool = false -- 1887
									for _index_0 = 1, #doraTools do -- 1888
										local tool = doraTools[_index_0] -- 1888
										local displayName = getEntryTitle(tool) -- 1889
										if allEntries.match(displayName) then -- 1890
											showTool = true -- 1890
											break -- 1890
										end -- 1890
									end -- 1888
									if not showTool then -- 1891
										goto endEntry -- 1891
									end -- 1891
									Columns(1, false) -- 1892
									TextColored(themeColor, "Dora SSR:") -- 1893
									SameLine() -- 1894
									Text(zh and "开发支持" or "Development Support") -- 1895
									Separator() -- 1896
									if #doraTools > 0 then -- 1897
										local opened -- 1898
										if (filterText ~= nil) then -- 1898
											opened = showTool -- 1898
										else -- 1898
											opened = false -- 1898
										end -- 1898
										SetNextItemOpen(toolOpen) -- 1899
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1900
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1901
												Columns(maxColumns, false) -- 1902
												for _index_0 = 1, #doraTools do -- 1903
													local tool = doraTools[_index_0] -- 1903
													local displayName = getEntryTitle(tool) -- 1904
													if not allEntries.match(displayName) then -- 1905
														goto _continue_0 -- 1905
													end -- 1905
													if Button(displayName, Vec2(-1, 40)) then -- 1906
														enterDemoEntry(tool) -- 1907
													end -- 1906
													NextColumn() -- 1908
													::_continue_0:: -- 1904
												end -- 1903
												Columns(1, false) -- 1909
												opened = true -- 1910
											end) -- 1901
										end) -- 1900
										toolOpen = opened -- 1911
									end -- 1897
								end -- 1886
								::endEntry:: -- 1912
								if not allEntries.anyEntryMatched then -- 1913
									SetNextWindowBgAlpha(0) -- 1914
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1915
									Begin("Entries Not Found", displayWindowFlags, function() -- 1916
										Separator() -- 1917
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1918
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1919
										return Separator() -- 1920
									end) -- 1916
								end -- 1913
								Columns(1, false) -- 1921
								Dummy(Vec2(100, 80)) -- 1922
								ScrollWhenDraggingOnVoid() -- 1923
								if checkIdle then -- 1924
									return checkIdle() -- 1924
								end -- 1924
							end) -- 1770
						end) -- 1769
					end) -- 1768
				end) -- 1767
			end) -- 1766
		end -- 1765
	end) -- 1659
end -- 1628
if not (App.platform == "Emscripten") then -- 1929
	local sceneModuleCache = moduleCache -- 1930
	moduleCache = { } -- 1931
	webStatus = oldRequire("Script.Dev.WebServer") -- 1932
	moduleCache = sceneModuleCache -- 1933
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1934
		thread(function() -- 1935
			wait(function() -- 1936
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1936
			end) -- 1936
			if App.webIDEEnabled then -- 1937
				return emit("AppWebView", "/ide/show", true) -- 1937
			end -- 1937
		end) -- 1935
	end -- 1934
end -- 1929
local _anon_func_6 = function(saved) -- 1960
	local _val_0 = saved.kind -- 1960
	return "local" == _val_0 or "discover" == _val_0 -- 1960
end -- 1960
local _anon_func_7 = function(saved) -- 1964
	local _val_0 = saved.activeTab -- 1964
	return "local" == _val_0 or "discover" == _val_0 -- 1964
end -- 1964
local _anon_func_8 = function(webStatus) -- 2162
	if webStatus ~= nil then -- 2162
		return webStatus.url -- 2162
	end -- 2162
	return nil -- 2162
end -- 2162
startMobileUI = function() -- 1939
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1940
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1941
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1942
	local getMobileFeedResources -- 1943
	do -- 1943
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1943
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1943
	end -- 1943
	local loadCachedCatalog -- 1944
	do -- 1944
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1944
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1944
	end -- 1944
	local getResourceInstallPath, getInstalledCatalogResource -- 1945
	do -- 1945
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1945
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1945
	end -- 1945
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1946
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1947
	local feedOptions = nil -- 1948
	local mobileLaunchErrors = { } -- 1949
	local withMobileLaunchErrors -- 1950
	withMobileLaunchErrors = function(items) -- 1950
		for _index_0 = 1, #items do -- 1951
			local item = items[_index_0] -- 1951
			item.launchError = mobileLaunchErrors[item.id] -- 1952
		end -- 1951
		return items -- 1953
	end -- 1950
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1954
	local loadRememberedMobileFeedState -- 1955
	loadRememberedMobileFeedState = function() -- 1955
		local raw = rememberedMobileFeedData -- 1956
		if not (type(raw) == "string" and raw ~= "") then -- 1957
			return -- 1957
		end -- 1957
		local ok, saved = pcall(json.decode, raw) -- 1958
		if not (ok and type(saved) == "table") then -- 1959
			return -- 1959
		end -- 1959
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1960
			local state = { -- 1961
				activeTab = saved.kind -- 1961
			} -- 1961
			state[saved.kind] = saved -- 1962
			return state -- 1963
		end -- 1960
		local state = { -- 1964
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1964
		} -- 1964
		local _list_0 = { -- 1965
			"local", -- 1965
			"discover" -- 1965
		} -- 1965
		for _index_0 = 1, #_list_0 do -- 1965
			local kind = _list_0[_index_0] -- 1965
			local entry = saved[kind] -- 1966
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1967
				state[kind] = entry -- 1967
			end -- 1967
		end -- 1965
		return state -- 1968
	end -- 1955
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1969
		activeTab = "local" -- 1969
	} -- 1969
	local rememberMobileFeedEntry -- 1970
	rememberMobileFeedEntry = function(entry) -- 1970
		rememberedMobileFeedState.activeTab = entry.kind -- 1971
		rememberedMobileFeedState[entry.kind] = { -- 1973
			id = entry.id, -- 1973
			kind = entry.kind, -- 1974
			workDir = entry.workDir, -- 1975
			fileName = entry.fileName -- 1976
		} -- 1972
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1978
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1979
		local data = rememberedMobileFeedData -- 1980
		return thread(function() -- 1981
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1981
				{ -- 1981
					data -- 1981
				} -- 1981
			}) -- 1981
		end) -- 1981
	end -- 1970
	local restartMobileFeed -- 1982
	restartMobileFeed = function(entry) -- 1982
		if feedHost then -- 1983
			feedHost:removeFromParent(true) -- 1983
		end -- 1983
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1984
		local initialEntries = { } -- 1985
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1986
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1987
		feedOptions.initialEntries = initialEntries -- 1988
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1989
	end -- 1982
	local startMobilePlay -- 1990
	startMobilePlay = function(entry, resumeRemix) -- 1990
		if resumeRemix == nil then -- 1990
			resumeRemix = false -- 1990
		end -- 1990
		if HttpServer.wsConnectionCount > 0 then -- 1991
			return -- 1991
		end -- 1991
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1992
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1993
			if resumeRemix and remixHost and remixHost.parent then -- 1994
				remixHost.visible = true -- 1995
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1996
			else -- 1998
				restartMobileFeed(entry) -- 1998
			end -- 1994
			return -- 1999
		end -- 1992
		local originFeed = feedHost -- 2000
		local originRemix = resumeRemix and remixHost or nil -- 2001
		if originRemix then -- 2002
			originRemix.visible = false -- 2003
		else -- 2005
			if remixHost then -- 2005
				remixHost:removeFromParent(true) -- 2005
			end -- 2005
			remixHost = nil -- 2006
		end -- 2002
		mobileLaunchErrors[entry.id] = nil -- 2007
		entry.launchError = nil -- 2008
		local playActive = true -- 2009
		local playHost = nil -- 2010
		local restoreMobileFeed -- 2011
		restoreMobileFeed = function() -- 2011
			if not playActive then -- 2012
				return -- 2012
			end -- 2012
			playActive = false -- 2013
			if playHost and playHost.parent then -- 2015
				playHost:removeFromParent(true) -- 2015
			end -- 2015
			playHost = nil -- 2016
			if not isInEntry then -- 2017
				allClear() -- 2017
			end -- 2017
			isInEntry = true -- 2018
			currentEntry = nil -- 2019
			if originRemix and originRemix.parent and mobileMode then -- 2020
				originRemix.visible = true -- 2021
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2022
			else -- 2024
				return restartMobileFeed(entry) -- 2024
			end -- 2020
		end -- 2011
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2026
			onExit = function() -- 2026
				return restoreMobileFeed() -- 2026
			end, -- 2026
			onRuntimeError = function() -- 2027
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2028
				return restoreMobileFeed() -- 2029
			end -- 2027
		})) -- 2025
		return thread(function() -- 2031
			local launchEntry -- 2035
			if entry.projectKind then -- 2035
				launchEntry = { -- 2036
					fileName = entry.fileName, -- 2036
					workDir = entry.launchDir, -- 2036
					projectKind = entry.projectKind, -- 2036
					needsBuild = entry.needsBuild -- 2036
				} -- 2036
			else -- 2038
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2038
			end -- 2035
			local runId = allEntries.runId + 1 -- 2039
			local success, err = enterEntryAsync(launchEntry) -- 2040
			if not playActive then -- 2041
				return -- 2041
			end -- 2041
			if success and not err then -- 2042
				local transition = oldRequire("Script.Dev.RunTransition") -- 2043
				success, err = transition.waitForFrameAsync({ -- 2044
					getCurrentEntryStatus = getCurrentEntryStatus -- 2044
				}, runId) -- 2044
			end -- 2042
			if not playActive then -- 2045
				return -- 2045
			end -- 2045
			if success and not err then -- 2046
				if originFeed and originFeed.parent then -- 2047
					originFeed.visible = false -- 2047
				end -- 2047
				return -- 2048
			end -- 2046
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2049
			return restoreMobileFeed() -- 2050
		end) -- 2031
	end -- 1990
	feedOptions = { -- 2052
		takeReceivedFile = function() -- 2052
			if allEntries.pendingPackagePath then -- 2053
				local path = allEntries.pendingPackagePath -- 2054
				allEntries.pendingPackagePath = nil -- 2055
				return path -- 2056
			end -- 2053
			return App:takeReceivedFile() -- 2057
		end, -- 2052
		onSwitchMode = function() -- 2058
			if HttpServer.wsConnectionCount == 0 then -- 2058
				allEntries.mobileControl.pendingUIMode = false -- 2058
			end -- 2058
		end, -- 2058
		onShutdown = shutdownEngine, -- 2059
		deleteProject = function(entry) -- 2060
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2061
				return false -- 2061
			end -- 2061
			for _index_0 = 1, #gamesInDev do -- 2063
				local game = gamesInDev[_index_0] -- 2063
				local path = game.projectPath -- 2064
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2065
					goto _continue_0 -- 2065
				end -- 2065
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2066
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2067
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2068
					return false -- 2068
				end -- 2068
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2069
					return false -- 2069
				end -- 2069
				local trash = Path(Content.writablePath, ".trash") -- 2070
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2072
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2073
					return false -- 2073
				end -- 2073
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2074
					return false -- 2074
				end -- 2074
				if Content:exist(target) then -- 2075
					return false -- 2075
				end -- 2075
				if not Content:move(path, target) then -- 2076
					return false -- 2076
				end -- 2076
				updateEntries() -- 2077
				do -- 2078
					return true -- 2078
				end -- 2078
				::_continue_0:: -- 2064
			end -- 2063
			return false -- 2079
		end, -- 2060
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2080
		getLocalEntries = function(importedProjectPath) -- 2081
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2082
			feedOptions.dirtyProjectPath = nil -- 2083
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2084
			local cached = loadCachedCatalog() -- 2085
			if cached.success and cached.snapshot then -- 2086
				for _index_0 = 1, #items do -- 2087
					local entry = items[_index_0] -- 2087
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2088
					if resource then -- 2089
						entry.resource = resource -- 2090
						entry.catalogCommit = cached.snapshot.commit -- 2091
					end -- 2089
				end -- 2087
			end -- 2086
			return items -- 2092
		end, -- 2081
		syncDiscover = function(onProgress, onDone, force) -- 2093
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2093
		end, -- 2093
		getDiscoverEntries = function() -- 2094
			local cached = loadCachedCatalog() -- 2095
			if not (cached.success and cached.snapshot) then -- 2096
				return { } -- 2096
			end -- 2096
			local items = { } -- 2097
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2098
			for _index_0 = 1, #_list_0 do -- 2098
				local resource = _list_0[_index_0] -- 2098
				local installed = lifecycle.isMobileResourceReady(resource) -- 2099
				local installPath = getResourceInstallPath(resource.id) -- 2100
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2101
				items[#items + 1] = { -- 2103
					id = resource.id, -- 2103
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2104
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2105
					kind = "discover", -- 2106
					bannerFile = resource.bannerPath, -- 2107
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2108
					sourceUrl = resource.versions[1].sources[1].url, -- 2109
					workDir = installed and installPath or nil, -- 2110
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2111
					installed = installed, -- 2112
					importOnly = importOnly, -- 2113
					resource = resource, -- 2114
					catalogCommit = cached.snapshot.commit, -- 2115
					launchError = mobileLaunchErrors[resource.id] -- 2116
				} -- 2102
			end -- 2098
			return items -- 2118
		end, -- 2094
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2119
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2120
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2121
			end), repairIncomplete, isCanceled) -- 2120
		end, -- 2119
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2123
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2124
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2125
			end), isCanceled) -- 2124
		end, -- 2123
		createProject = function(name, language) -- 2127
			local result = projectCreate.createMobileProject(name, language) -- 2128
			if not result.success then -- 2129
				return result -- 2129
			end -- 2129
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2130
			for _index_0 = 1, #_list_0 do -- 2130
				local entry = _list_0[_index_0] -- 2130
				if entry.workDir == result.workDir then -- 2131
					return { -- 2132
						success = true, -- 2132
						entry = entry -- 2132
					} -- 2132
				end -- 2131
			end -- 2130
			return { -- 2133
				success = false, -- 2133
				error = "created-project-not-found" -- 2133
			} -- 2133
		end, -- 2127
		onPlay = function(entry) -- 2134
			return startMobilePlay(entry) -- 2134
		end, -- 2134
		onRemix = function(entry, createProject) -- 2135
			if HttpServer.wsConnectionCount > 0 then -- 2136
				return -- 2136
			end -- 2136
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2137
			local originFeed = feedHost -- 2138
			feedHost.visible = false -- 2139
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2141
				entry = entry, -- 2141
				createProject = createProject, -- 2142
				onProjectChanged = function(current) -- 2143
					feedOptions.dirtyProjectPath = current.workDir -- 2143
				end, -- 2143
				onBack = function() -- 2144
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2145
						if entry.workDir then -- 2146
							originFeed:emit("RestoreFeedEntry", entry) -- 2146
						end -- 2146
						originFeed.visible = true -- 2147
					end -- 2145
				end, -- 2144
				onPlay = function(current) -- 2148
					return startMobilePlay(current, true) -- 2148
				end -- 2148
			})) -- 2140
		end -- 2135
	} -- 2051
	if not (App.platform == "Emscripten") then -- 2151
		feedOptions.onOpenWebIDE = function() -- 2152
			if HttpServer.wsConnectionCount > 0 then -- 2153
				return -- 2153
			end -- 2153
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2154
			return trackMobileHost(panel.startMobileWebIDE({ -- 2156
				getState = function() -- 2156
					local code = getAuthCode() -- 2157
					local now = os.time() -- 2158
					local pending = AuthSession.getPending() -- 2159
					if pending and now >= pending.expiresAt then -- 2160
						pending = nil -- 2160
					end -- 2160
					return { -- 2162
						url = _anon_func_8(webStatus), -- 2162
						pin = code, -- 2163
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2164
						pending = pending -- 2165
					} -- 2161
				end, -- 2156
				approve = AuthSession.approvePending -- 2167
			})) -- 2155
		end -- 2152
	end -- 2151
	return restartMobileFeed() -- 2169
end -- 1939
if mobileMode then -- 2171
	applyUIMode(true) -- 2171
end -- 2171
return _module_0 -- 1
