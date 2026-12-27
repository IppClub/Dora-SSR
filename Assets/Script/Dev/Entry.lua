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
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1119
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1119
	label.alignment = "Left" -- 1120
	label.textWidth = width - fontSize -- 1121
	label.text = err -- 1122
	return label -- 1119
end -- 1119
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
		if entry.godotScene then -- 1070
			local game = assert(GodotNode(workDir, entry.godotScene, 1280, 720, 3), "Could not open Godot scene") -- 1071
			game:addTo(Director.ui) -- 1072
			game:schedule(function() -- 1073
				local scale = math.min(View.size.width / 1280, View.size.height / 720) -- 1074
				game.scaleX, game.scaleY = scale, scale -- 1075
				if game.lastError ~= "" then -- 1076
					error(game.lastError) -- 1076
				end -- 1076
				return false -- 1077
			end) -- 1073
		elseif kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1078
			local ok, message = Director:runProjectGame(file) -- 1079
			if not ok then -- 1080
				error(message or "Could not start the project.") -- 1080
			end -- 1080
		else -- 1082
			local result -- 1082
			if kind and Path:getExt(file) == "yue" then -- 1082
				result = dofile(file) -- 1083
			else -- 1085
				result = require(file) -- 1085
			end -- 1082
			if "function" == type(result) then -- 1086
				result(entry.argument) -- 1086
			end -- 1086
		end -- 1070
		return nil -- 1087
	end, function(msg) -- 1087
		return debug.traceback(msg) -- 1089
	end) -- 1062
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1090
		return false, "superseded" -- 1090
	end -- 1090
	if not success then -- 1091
		local err = failure -- 1092
		Log("Error", err) -- 1093
		allClear() -- 1094
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1095
		local viewWidth, viewHeight -- 1096
		do -- 1096
			local _obj_0 = View.size -- 1096
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1096
		end -- 1096
		local width, height = viewWidth - 20, viewHeight - 20 -- 1097
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1098
		Director.ui:addChild((function() -- 1099
			local root = AlignNode() -- 1099
			do -- 1100
				local _obj_0 = App.bufferSize -- 1100
				width, height = _obj_0.width, _obj_0.height -- 1100
			end -- 1100
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1101
			root:onAppChange(function(settingName) -- 1102
				if settingName == "Size" then -- 1102
					do -- 1103
						local _obj_0 = App.bufferSize -- 1103
						width, height = _obj_0.width, _obj_0.height -- 1103
					end -- 1103
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1104
				end -- 1102
			end) -- 1102
			root:addChild((function() -- 1105
				local _with_0 = ScrollArea({ -- 1106
					width = width, -- 1106
					height = height, -- 1107
					paddingX = 0, -- 1108
					paddingY = 50, -- 1109
					viewWidth = height, -- 1110
					viewHeight = height -- 1111
				}) -- 1105
				root:onAlignLayout(function(w, h) -- 1113
					_with_0.position = Vec2(w / 2, h / 2) -- 1114
					w = w - 20 -- 1115
					h = h - 20 -- 1116
					_with_0.view.children.first.textWidth = w - fontSize -- 1117
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1118
				end) -- 1113
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1119
				return _with_0 -- 1105
			end)()) -- 1105
			return root -- 1099
		end)()) -- 1099
	end -- 1091
	return success, failure -- 1123
end -- 1053
_module_0["enterEntryAsync"] = enterEntryAsync -- 1053
local enterDemoEntry -- 1125
enterDemoEntry = function(entry) -- 1125
	return thread(function() -- 1125
		return enterEntryAsync(entry) -- 1125
	end) -- 1125
end -- 1125
local reloadCurrentEntry -- 1127
reloadCurrentEntry = function() -- 1127
	if currentEntry then -- 1128
		allClear() -- 1129
		return enterDemoEntry(currentEntry) -- 1130
	end -- 1128
end -- 1127
Director.clearColor = Color(0xff1a1a1a) -- 1132
local descColor = Color(0xffa1a1a1) -- 1133
local extraOperations = (function() -- 1136
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1137
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1138
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1139
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1140
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1141
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1142
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1143
	local androidRenderer = App.platform == "Android" and package.loaded["dora.android_renderer"] -- 1144
	local androidValues = { -- 1145
		"auto", -- 1145
		"gles", -- 1145
		"vulkan" -- 1145
	} -- 1145
	local androidSaveFailed = false -- 1146
	local backendValues = { -- 1147
		"auto", -- 1147
		"d3d12", -- 1147
		"opengl" -- 1147
	} -- 1147
	local methodValues = { -- 1148
		"auto", -- 1148
		"forward_plus", -- 1148
		"mobile", -- 1148
		"gl_compatibility" -- 1148
	} -- 1148
	local choiceIndex -- 1149
	choiceIndex = function(values, value) -- 1149
		for i, item in ipairs(values) do -- 1150
			if item == value then -- 1151
				return i -- 1151
			end -- 1151
		end -- 1150
		return 1 -- 1152
	end -- 1149
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1153
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1154
	local ossLicenses = nil -- 1155
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1156
	local workspaceState = { -- 1157
		failedSetFolder = false, -- 1157
		copyPathFeedbackUntil = 0 -- 1157
	} -- 1157
	local statusFlags = { -- 1158
		"NoResize", -- 1158
		"NoMove", -- 1158
		"NoCollapse", -- 1158
		"AlwaysAutoResize", -- 1158
		"NoSavedSettings" -- 1158
	} -- 1158
	return function() -- 1165
		local zh = useChinese -- 1166
		if androidRenderer then -- 1167
			local preference, active, actual, vulkan = androidRenderer() -- 1168
			if preference then -- 1169
				local options = { -- 1170
					zh and "自动 (OpenGL ES)" or "Auto (OpenGL ES)", -- 1170
					"OpenGL ES" -- 1170
				} -- 1170
				if vulkan then -- 1171
					options[3] = "Vulkan" -- 1171
				end -- 1171
				do -- 1172
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(androidValues, preference), options) -- 1172
					if changed then -- 1172
						androidSaveFailed = not androidRenderer(androidValues[index]) -- 1173
						if not androidSaveFailed then -- 1174
							preference = androidValues[index] -- 1174
						end -- 1174
					end -- 1172
				end -- 1172
				local method = preference == "vulkan" and "Mobile" or "Compatibility" -- 1175
				Text(zh and "Godot 渲染模式  " .. tostring(method) or "Godot Rendering Method  " .. tostring(method)) -- 1176
				local running -- 1177
				if actual == "mobile" then -- 1177
					running = "Mobile" -- 1177
				elseif actual == "gl_compatibility" then -- 1177
					running = "Compatibility" -- 1177
				else -- 1177
					running = zh and "尚未初始化" or "Not initialized" -- 1177
				end -- 1177
				TextColored(descColor, zh and "当前运行 " .. tostring(active) .. " · " .. tostring(running) or "Currently running " .. tostring(active) .. " · " .. tostring(running)) -- 1178
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1179
				if androidSaveFailed then -- 1180
					TextWrapped(zh and "无法保存图形后端设置" or "Could not save the graphics backend.") -- 1181
				end -- 1180
			end -- 1169
		end -- 1167
		if isDesktop then -- 1182
			if windowsRenderer then -- 1183
				local _, active, actual = windowsRenderer() -- 1184
				local gl = active:match("^OpenGL") -- 1185
				local needs -- 1186
				needs = function(backend) -- 1186
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1186
				end -- 1186
				local rdSuffix = gl and needs("D3D12") or "" -- 1187
				local glSuffix = gl and "" or needs("OpenGL") -- 1188
				local labels = { -- 1189
					zh and "跟随工程" or "Project", -- 1189
					"Forward+", -- 1189
					"Mobile", -- 1189
					"Compatibility" -- 1189
				} -- 1189
				do -- 1190
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1190
						zh and "自动" or "Auto", -- 1190
						"D3D12", -- 1190
						"OpenGL" -- 1190
					}) -- 1190
					if changed then -- 1190
						config.windowsRenderer = backendValues[index] -- 1191
					end -- 1190
				end -- 1190
				do -- 1192
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1192
						labels[1], -- 1192
						labels[2] .. rdSuffix, -- 1192
						labels[3] .. rdSuffix, -- 1192
						labels[4] .. glSuffix -- 1192
					}) -- 1192
					if changed then -- 1192
						config.godotRenderingMethod = methodValues[index] -- 1193
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1194
					end -- 1192
				end -- 1192
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1195
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1196
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1197
			end -- 1183
			local alwaysOnTop = config.alwaysOnTop -- 1198
			do -- 1199
				local changed -- 1199
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1199
				if changed then -- 1199
					App.alwaysOnTop = alwaysOnTop -- 1200
					config.alwaysOnTop = alwaysOnTop -- 1201
				end -- 1199
			end -- 1199
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1202
			do -- 1203
				local changed -- 1203
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1203
				if changed then -- 1203
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1204
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1205
				end -- 1203
			end -- 1203
			SameLine() -- 1206
			TextColored(descColor, "(?)") -- 1207
			if IsItemHovered() then -- 1208
				BeginTooltip(function() -- 1209
					return PushTextWrapPos(360, function() -- 1210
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1211
					end) -- 1210
				end) -- 1209
			end -- 1208
		end -- 1182
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1226
		do -- 1230
			local changed -- 1230
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1230
			if changed then -- 1230
				config.showPreview = showPreview -- 1231
				updateEntries() -- 1232
				if not showPreview then -- 1233
					thread(function() -- 1234
						collectgarbage() -- 1235
						return Cache:removeUnused("Texture") -- 1236
					end) -- 1234
				end -- 1233
			end -- 1230
		end -- 1230
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1237
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1238
			if changed then -- 1238
				config.webIDEEnabled = webIDEEnabled -- 1239
				App.webIDEEnabled = webIDEEnabled -- 1240
			end -- 1238
		end -- 1237
		do -- 1241
			local themeColor = App.themeColor -- 1242
			local writablePath = config.writablePath -- 1243
			SeparatorText(zh and "工作目录" or "Workspace") -- 1244
			PushTextWrapPos(400, function() -- 1245
				return TextColored(themeColor, writablePath) -- 1246
			end) -- 1245
			if not isDesktop then -- 1247
				goto skipSetting -- 1247
			end -- 1247
			if Button(zh and "复制路径" or "Copy Path") then -- 1248
				App:setClipboardText(writablePath) -- 1249
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1250
			end -- 1248
			SameLine() -- 1251
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1252
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1253
					workspaceState.missingWorkspace = nil -- 1254
					if App.platform == "Windows" then -- 1255
						App:openURL(writablePath) -- 1256
					else -- 1258
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1258
							return string.format("%%%02X", char:byte()) -- 1258
						end) -- 1258
						App:openURL("file://" .. encodedPath) -- 1259
					end -- 1255
				else -- 1261
					workspaceState.missingWorkspace = writablePath -- 1261
				end -- 1253
			end -- 1252
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1262
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1263
			end -- 1262
			if workspaceState.missingWorkspace ~= writablePath then -- 1264
				workspaceState.missingWorkspace = nil -- 1264
			end -- 1264
			if workspaceState.missingWorkspace then -- 1265
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1266
			end -- 1265
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1267
			if Button(zh and "改变目录" or "Set Folder") then -- 1268
				chooseWorkspace(function(result) -- 1269
					if result.code == "INVALID_WORKSPACE" then -- 1270
						workspaceState.failedSetFolder = true -- 1270
					end -- 1270
				end) -- 1269
			end -- 1268
			if workspaceState.failedSetFolder then -- 1271
				workspaceState.failedSetFolder = false -- 1272
				OpenPopup(popupName) -- 1273
			end -- 1271
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1274
			BeginPopupModal(popupName, statusFlags, function() -- 1275
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1276
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1277
					return CloseCurrentPopup() -- 1278
				end -- 1277
			end) -- 1275
			SameLine() -- 1279
			if Button(zh and "使用默认" or "Use Default") then -- 1280
				setWorkspace(Content.appPath) -- 1281
			end -- 1280
			Separator() -- 1282
			::skipSetting:: -- 1283
		end -- 1241
		renderAgentStorage(zh) -- 1284
		if isOSSLicenseExist then -- 1285
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1286
				if not ossLicenses then -- 1287
					local licenseText = Content:load("LICENSES") -- 1288
					if licenseText then -- 1288
						local GSplit -- 1289
						do -- 1289
							local _obj_0 = require("Utils") -- 1289
							GSplit = _obj_0.GSplit -- 1289
						end -- 1289
						ossLicenses = { } -- 1290
						licenseText = licenseText:gsub("\r\n", "\n") -- 1291
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1292
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1293
							if name then -- 1293
								ossLicenses[#ossLicenses + 1] = { -- 1294
									name, -- 1294
									text -- 1294
								} -- 1294
							end -- 1293
						end -- 1292
					end -- 1288
				end -- 1287
				if ossLicenses then -- 1295
					OpenPopup(ossLicensePopup) -- 1295
				end -- 1295
			end -- 1286
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1296
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1297
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1298
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1299
				return BeginPopupModal(ossLicensePopup, true, { -- 1302
					"NoSavedSettings" -- 1302
				}, function() -- 1303
					for _index_0 = 1, #ossLicenses do -- 1304
						local _des_0 = ossLicenses[_index_0] -- 1304
						local firstLine, text = _des_0[1], _des_0[2] -- 1304
						local name, license = firstLine:match("(.+): (.+)") -- 1306
						if name then -- 1306
							TextColored(themeColor, name) -- 1307
							SameLine() -- 1308
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1309
								return TextWrapped(text) -- 1309
							end) -- 1309
						end -- 1306
					end -- 1304
				end) -- 1299
			end) -- 1299
		end -- 1285
		if not App.debugging then -- 1312
			return -- 1312
		end -- 1312
		return TreeNode(zh and "开发操作" or "Development", function() -- 1313
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1314
				OpenPopup("build") -- 1314
			end -- 1314
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1315
				return BeginPopup("build", function() -- 1315
					if Selectable(zh and "编译" or "Compile") then -- 1316
						doCompile(false) -- 1316
					end -- 1316
					Separator() -- 1317
					if Selectable(zh and "压缩" or "Minify") then -- 1318
						doCompile(true) -- 1318
					end -- 1318
					Separator() -- 1319
					if Selectable(zh and "清理" or "Clean") then -- 1320
						return doClean() -- 1320
					end -- 1320
				end) -- 1315
			end) -- 1315
			if isInEntry then -- 1321
				if waitForWebStart then -- 1322
					BeginDisabled(function() -- 1323
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1323
					end) -- 1323
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1324
					reloadDevEntry() -- 1325
				end -- 1322
			end -- 1321
			do -- 1326
				local changed -- 1326
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1326
				if changed then -- 1326
					View.scale = scaleContent and screenScale or 1 -- 1327
				end -- 1326
			end -- 1326
			do -- 1328
				local changed -- 1328
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1328
				if changed then -- 1328
					config.engineDev = engineDev -- 1329
				end -- 1328
			end -- 1328
			do -- 1330
				local changed -- 1330
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1330
				if changed then -- 1330
					config.webIDETourCompleted = webIDETourCompleted -- 1331
				end -- 1330
			end -- 1330
			if testingThread then -- 1332
				return BeginDisabled(function() -- 1333
					return Button(zh and "开始自动测试" or "Test automatically") -- 1333
				end) -- 1333
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1334
				testingThread = thread(function() -- 1335
					local _ <close> = setmetatable({ }, { -- 1336
						__close = function() -- 1336
							allClear() -- 1337
							testingThread = nil -- 1338
							isInEntry = true -- 1339
							currentEntry = nil -- 1340
							return print("Testing done!") -- 1341
						end -- 1336
					}) -- 1336
					for _, entry in ipairs(allEntries) do -- 1342
						allClear() -- 1343
						print("Start " .. tostring(entry.entryName)) -- 1344
						enterDemoEntry(entry) -- 1345
						sleep(2) -- 1346
						print("Stop " .. tostring(entry.entryName)) -- 1347
					end -- 1342
				end) -- 1335
			end -- 1332
		end) -- 1313
	end -- 1165
end)() -- 1136
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1350
local iconTex = nil -- 1351
Director.systemScheduler:schedule(once(function() -- 1352
	if Cache:loadAsync(icon) then -- 1352
		iconTex = Texture2D(icon) -- 1352
	end -- 1352
end)) -- 1352
local webStatus = nil -- 1354
local urlClicked = nil -- 1355
local authCode = string.format("%06d", math.random(0, 999999)) -- 1357
local authCodeExpiresAt = os.time() + 30.0 -- 1359
local invalidateAuthCode -- 1360
invalidateAuthCode = function() -- 1360
	authCode = string.format("%06d", math.random(0, 999999)) -- 1361
	authCodeExpiresAt = os.time() + 30.0 -- 1362
end -- 1360
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1360
local getAuthCode -- 1363
getAuthCode = function() -- 1363
	if os.time() >= authCodeExpiresAt then -- 1364
		invalidateAuthCode() -- 1364
	end -- 1364
	return authCode -- 1365
end -- 1363
_module_0["getAuthCode"] = getAuthCode -- 1363
local AuthSession -- 1367
do -- 1367
	local pending = nil -- 1368
	local session = nil -- 1369
	AuthSession = { -- 1371
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1371
			pending = { -- 1373
				sessionId = sessionId, -- 1373
				confirmCode = confirmCode, -- 1374
				expiresAt = expiresAt, -- 1375
				ttl = ttl, -- 1376
				approved = false -- 1377
			} -- 1372
		end, -- 1371
		getPending = function() -- 1379
			return pending -- 1379
		end, -- 1379
		approvePending = function(sessionId) -- 1381
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1382
				pending.approved = true -- 1383
				return true -- 1384
			end -- 1382
			return false -- 1385
		end, -- 1381
		clearPending = function() -- 1387
			pending = nil -- 1387
		end, -- 1387
		setSession = function(sessionId, sessionSecret) -- 1389
			session = { -- 1391
				sessionId = sessionId, -- 1391
				sessionSecret = sessionSecret -- 1392
			} -- 1390
		end, -- 1389
		getSession = function() -- 1394
			return session -- 1394
		end -- 1394
	} -- 1370
end -- 1367
_module_0["AuthSession"] = AuthSession -- 1367
local transparant = Color(0x0) -- 1397
local windowFlags = { -- 1398
	"NoTitleBar", -- 1398
	"NoResize", -- 1398
	"NoMove", -- 1398
	"NoCollapse", -- 1398
	"NoSavedSettings", -- 1398
	"NoFocusOnAppearing", -- 1398
	"NoBringToFrontOnFocus" -- 1398
} -- 1398
local statusFlags = { -- 1407
	"NoTitleBar", -- 1407
	"NoResize", -- 1407
	"NoMove", -- 1407
	"NoCollapse", -- 1407
	"AlwaysAutoResize", -- 1407
	"NoSavedSettings" -- 1407
} -- 1407
local displayWindowFlags = { -- 1415
	"NoDecoration", -- 1415
	"NoSavedSettings", -- 1415
	"NoMove", -- 1415
	"NoScrollWithMouse", -- 1415
	"AlwaysAutoResize", -- 1415
	"NoFocusOnAppearing" -- 1415
} -- 1415
local shutdownEngine -- 1423
shutdownEngine = function() -- 1423
	allClear() -- 1424
	App.devMode = false -- 1425
	return App:shutdown() -- 1426
end -- 1423
local _anon_func_3 = function(allEntries, currentIndex) -- 1487
	if currentIndex > 1 then -- 1487
		return allEntries[currentIndex - 1] -- 1488
	else -- 1490
		return allEntries[#allEntries] -- 1490
	end -- 1487
end -- 1487
local _anon_func_4 = function(allEntries, currentIndex) -- 1494
	if currentIndex < #allEntries then -- 1494
		return allEntries[currentIndex + 1] -- 1495
	else -- 1497
		return allEntries[1] -- 1497
	end -- 1494
end -- 1494
local _anon_func_5 = function(allEntries) -- 1537
	local _val_0 = allEntries.urlHandlerState -- 1537
	return "other" == _val_0 or "error" == _val_0 -- 1537
end -- 1537
do -- 1429
	local gamepadInputWindowFlags = { -- 1430
		"NoDecoration", -- 1430
		"NoSavedSettings", -- 1430
		"NoMove", -- 1430
		"NoScrollbar", -- 1430
		"NoScrollWithMouse", -- 1430
		"NoFocusOnAppearing", -- 1430
		"NoBringToFrontOnFocus" -- 1430
	} -- 1430
	local initFooter = true -- 1439
	local gamepadInputFocused = false -- 1440
	footerWindow = threadLoop(function() -- 1441
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1442
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1443
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1444
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1445
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1446
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1447
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1448
		if mobileMode then -- 1449
			return -- 1449
		end -- 1449
		local zh = useChinese -- 1450
		if HttpServer.wsConnectionCount > 0 then -- 1451
			return -- 1452
		end -- 1451
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1453
			if App.platform == "Emscripten" then -- 1454
				stop() -- 1456
			else -- 1458
				shutdownEngine() -- 1458
			end -- 1454
		end -- 1453
		do -- 1459
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1460
			if ctrl and Keyboard:isKeyDown("Q") then -- 1461
				stop() -- 1462
			end -- 1461
			if ctrl and Keyboard:isKeyDown("Z") then -- 1463
				reloadCurrentEntry() -- 1464
			end -- 1463
			if ctrl and Keyboard:isKeyDown(",") then -- 1465
				if showFooter then -- 1466
					showStats = not showStats -- 1466
				else -- 1466
					showStats = true -- 1466
				end -- 1466
				showFooter = true -- 1467
				config.showFooter = showFooter -- 1468
				config.showStats = showStats -- 1469
			end -- 1465
			if ctrl and Keyboard:isKeyDown(".") then -- 1470
				if showFooter then -- 1471
					showConsole = not showConsole -- 1471
				else -- 1471
					showConsole = true -- 1471
				end -- 1471
				showFooter = true -- 1472
				config.showFooter = showFooter -- 1473
				config.showConsole = showConsole -- 1474
			end -- 1470
			if ctrl and Keyboard:isKeyDown("/") then -- 1475
				showFooter = not showFooter -- 1476
				config.showFooter = showFooter -- 1477
			end -- 1475
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1478
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1479
			local currentIndex = nil -- 1480
			for i, entry in ipairs(allEntries) do -- 1481
				if currentEntry == entry then -- 1482
					currentIndex = i -- 1483
				end -- 1482
			end -- 1481
			if left then -- 1484
				allClear() -- 1485
				if currentIndex == nil then -- 1486
					currentIndex = #allEntries + 1 -- 1486
				end -- 1486
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1487
			end -- 1484
			if right then -- 1491
				allClear() -- 1492
				if currentIndex == nil then -- 1493
					currentIndex = 0 -- 1493
				end -- 1493
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1494
			end -- 1491
		end -- 1459
		if not showEntry then -- 1498
			return -- 1498
		end -- 1498
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1500
			reloadDevEntry() -- 1504
		end -- 1500
		if initFooter then -- 1505
			initFooter = false -- 1506
		end -- 1505
		local width, height -- 1508
		do -- 1508
			local _obj_0 = App.visualSize -- 1508
			width, height = _obj_0.width, _obj_0.height -- 1508
		end -- 1508
		if isInEntry then -- 1509
			gamepadInputFocused = false -- 1510
		else -- 1512
			SetNextWindowBgAlpha(0.0) -- 1512
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1513
			SetNextWindowPos(Vec2.zero, "Always") -- 1514
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1515
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1516
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1517
						if not gamepadInputFocused then -- 1518
							SetWindowFocus("DoraGamepadInput") -- 1519
							gamepadInputFocused = true -- 1520
						end -- 1518
					end) -- 1517
				end) -- 1516
			end) -- 1515
		end -- 1509
		if isInEntry or showFooter then -- 1522
			SetNextWindowSize(Vec2(width, 50)) -- 1523
			SetNextWindowPos(Vec2(0, height - 50)) -- 1524
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1525
				return PushStyleVar("WindowRounding", 0, function() -- 1526
					return Begin("Footer", windowFlags, function() -- 1527
						Separator() -- 1528
						if iconTex then -- 1529
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1530
								showStats = not showStats -- 1531
								config.showStats = showStats -- 1532
							end -- 1530
							SameLine() -- 1533
						end -- 1529
						if Button(">_", Vec2(30, 30)) then -- 1534
							showConsole = not showConsole -- 1535
							config.showConsole = showConsole -- 1536
						end -- 1534
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1537
							SameLine() -- 1538
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1539
								emit("AppURLHandler", "register") -- 1540
							end -- 1539
						end -- 1537
						if isInEntry and updateState.available then -- 1541
							SameLine() -- 1542
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1543
								allClear() -- 1544
								enterDemoEntry({ -- 1546
									entryName = "SelfUpdater", -- 1546
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1547
								}) -- 1545
							end -- 1543
						end -- 1541
						if not isInEntry then -- 1548
							SameLine() -- 1549
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1550
							local currentIndex = nil -- 1551
							for i, entry in ipairs(allEntries) do -- 1552
								if currentEntry == entry then -- 1553
									currentIndex = i -- 1554
								end -- 1553
							end -- 1552
							if currentIndex then -- 1555
								if currentIndex > 1 then -- 1556
									SameLine() -- 1557
									if Button("<<", Vec2(30, 30)) then -- 1558
										allClear() -- 1559
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1560
									end -- 1558
								end -- 1556
								if currentIndex < #allEntries then -- 1561
									SameLine() -- 1562
									if Button(">>", Vec2(30, 30)) then -- 1563
										allClear() -- 1564
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1565
									end -- 1563
								end -- 1561
							end -- 1555
							SameLine() -- 1566
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1567
								reloadCurrentEntry() -- 1568
							end -- 1567
							if back then -- 1569
								allClear() -- 1570
								isInEntry = true -- 1571
								currentEntry = nil -- 1572
							end -- 1569
						end -- 1548
					end) -- 1527
				end) -- 1526
			end) -- 1525
		end -- 1522
		if isInEntry then -- 1574
			local showURL = true -- 1575
			local webIDEWidth -- 1576
			do -- 1576
				local base -- 1577
				if updateState.available then -- 1577
					base = 460 -- 1577
				else -- 1577
					base = 360 -- 1577
				end -- 1577
				local extra = 35 -- 1578
				webIDEWidth = base + extra -- 1579
			end -- 1576
			if width < webIDEWidth then -- 1580
				showURL = false -- 1580
			end -- 1580
			SetNextWindowBgAlpha(0.0) -- 1581
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1582
			Begin("Web IDE", displayWindowFlags, function() -- 1583
				local pending = AuthSession.getPending() -- 1584
				if pending and os.time() >= pending.expiresAt then -- 1585
					pending = nil -- 1585
				end -- 1585
				local hovered = false -- 1586
				if not pending and showURL then -- 1587
					do -- 1588
						local url -- 1588
						if webStatus ~= nil then -- 1588
							url = webStatus.url -- 1588
						end -- 1588
						if url then -- 1588
							if isDesktop and not config.fullScreen then -- 1589
								if urlClicked then -- 1590
									BeginDisabled(function() -- 1591
										return Button(url) -- 1591
									end) -- 1591
								elseif Button(url) then -- 1592
									urlClicked = once(function() -- 1593
										return sleep(5) -- 1593
									end) -- 1593
									App:openURL("http://localhost:8866") -- 1594
								end -- 1590
							else -- 1596
								TextColored(descColor, url) -- 1596
							end -- 1589
						else -- 1598
							TextColored(descColor, zh and '不可用' or 'not available') -- 1598
						end -- 1588
					end -- 1588
					hovered = IsItemHovered() -- 1599
				else -- 1601
					TextColored(descColor, "(?)") -- 1601
					hovered = IsItemHovered() -- 1602
				end -- 1587
				SameLine() -- 1603
				local themeColor = App.themeColor -- 1604
				if pending then -- 1605
					if not pending.approved then -- 1606
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1607
						local ttl = pending.ttl or 1 -- 1608
						PushStyleColor("Text", themeColor, function() -- 1609
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1610
							hovered = hovered or IsItemHovered() -- 1611
						end) -- 1609
						SameLine() -- 1612
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1613
							AuthSession.approvePending(pending.sessionId) -- 1614
						end -- 1613
						if hovered then -- 1615
							return BeginTooltip(function() -- 1616
								return PushTextWrapPos(280, function() -- 1617
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1618
								end) -- 1617
							end) -- 1616
						end -- 1615
					end -- 1606
				else -- 1620
					PushStyleColor("Text", themeColor, function() -- 1620
						local code = getAuthCode() -- 1621
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1622
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1623
						hovered = hovered or IsItemHovered() -- 1624
					end) -- 1620
					if hovered then -- 1625
						return BeginTooltip(function() -- 1626
							return PushTextWrapPos(280, function() -- 1627
								local url -- 1628
								if webStatus ~= nil then -- 1628
									url = webStatus.url -- 1628
								end -- 1628
								if url then -- 1628
									local address -- 1629
									if showURL then -- 1629
										address = "Web IDE" -- 1629
									else -- 1629
										address = url -- 1629
									end -- 1629
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1630
								else -- 1632
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1632
								end -- 1628
							end) -- 1627
						end) -- 1626
					end -- 1625
				end -- 1605
			end) -- 1583
		end -- 1574
		if not isInEntry then -- 1633
			SetNextWindowSize(Vec2(50, 50)) -- 1634
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1635
			PushStyleColor("WindowBg", transparant, function() -- 1636
				return Begin("Show", displayWindowFlags, function() -- 1636
					if width >= 370 then -- 1637
						local changed -- 1638
						changed, showFooter = Checkbox("##dev", showFooter) -- 1638
						if changed then -- 1638
							config.showFooter = showFooter -- 1639
						end -- 1638
					end -- 1637
				end) -- 1636
			end) -- 1636
		end -- 1633
		if isInEntry or showFooter then -- 1641
			if showStats then -- 1642
				PushStyleVar("WindowRounding", 0, function() -- 1643
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1644
					SetNextWindowSize(Vec2(0, height - 50)) -- 1645
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1646
					config.showStats = showStats -- 1647
				end) -- 1643
			end -- 1642
			if showConsole then -- 1648
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1649
				return PushStyleVar("WindowRounding", 6, function() -- 1650
					return ShowConsole() -- 1651
				end) -- 1650
			end -- 1648
		end -- 1641
	end) -- 1441
end -- 1429
do -- 1654
	local MaxWidth <const> = 960 -- 1655
	local checkIdle -- 1660
	if (function() -- 1660
		local _val_0 = App.platform -- 1660
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1660
	end)() then -- 1660
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1661
		checkIdle = function() -- 1662
			local now = App.runningTime -- 1663
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1664
			local pending = AuthSession.getPending() -- 1665
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1666
				lastInput = now -- 1670
			end -- 1666
			lastPos, lastScroll = pos, scroll -- 1671
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1672
				return emit("AppWebIDEIdle") -- 1673
			end -- 1672
		end -- 1662
	end -- 1660
	local toolOpen = false -- 1675
	local filterText = nil -- 1676
	allEntries.anyEntryMatched = false -- 1677
	allEntries.match = function(name) -- 1678
		local res = not filterText or name:lower():match(filterText) -- 1679
		if res then -- 1680
			allEntries.anyEntryMatched = true -- 1680
		end -- 1680
		return res -- 1681
	end -- 1678
	allEntries.thinSep = function() -- 1683
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1683
			return ImGui.SeparatorText("") -- 1683
		end) -- 1683
	end -- 1683
	entryWindow = threadLoop(function() -- 1685
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1686
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1687
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1688
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1689
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1690
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1691
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1692
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1693
		local connected = syncWebIDEControl() -- 1694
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
		local zh = useChinese -- 1731
		local themeColor = App.themeColor -- 1732
		if connected then -- 1733
			if checkIdle then -- 1734
				emit("AppWebIDEIdle") -- 1734
			end -- 1734
			local width, height -- 1735
			do -- 1735
				local _obj_0 = App.visualSize -- 1735
				width, height = _obj_0.width, _obj_0.height -- 1735
			end -- 1735
			SetNextWindowBgAlpha(0.5) -- 1736
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1737
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1738
				Separator() -- 1739
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1740
				if iconTex then -- 1741
					Image(icon, Vec2(24, 24)) -- 1742
					SameLine() -- 1743
				end -- 1741
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1744
				TextColored(descColor, slogon) -- 1745
				return Separator() -- 1746
			end) -- 1738
			return -- 1747
		end -- 1733
		if not showEntry then -- 1748
			return -- 1748
		end -- 1748
		local fullWidth, height -- 1749
		do -- 1749
			local _obj_0 = App.visualSize -- 1749
			fullWidth, height = _obj_0.width, _obj_0.height -- 1749
		end -- 1749
		local width = math.min(MaxWidth, fullWidth) -- 1750
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1751
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1752
		SetNextWindowPos(Vec2.zero) -- 1753
		SetNextWindowBgAlpha(0) -- 1754
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1755
		do -- 1756
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1757
				return Begin("Dora Dev", windowFlags, function() -- 1758
					Dummy(Vec2(fullWidth - 20, 0)) -- 1759
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1760
					SameLine() -- 1761
					if Button(zh and "Go 模式" or "Go Mode") then -- 1762
						setUIMode("mobile") -- 1763
					end -- 1762
					if fullWidth >= 540 then -- 1764
						SameLine() -- 1765
						Dummy(Vec2(fullWidth - 540, 0)) -- 1766
						SameLine() -- 1767
						SetNextItemWidth(zh and -95 or -140) -- 1768
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1769
							"AutoSelectAll" -- 1769
						}) then -- 1769
							config.filter = filterBuf.text -- 1770
							allEntries.importFocusedFile = nil -- 1771
							allEntries.importReveal = false -- 1772
						end -- 1769
						SameLine() -- 1773
						if Button(zh and '下载' or 'Download') then -- 1774
							ImGui.OpenPopup("project-download") -- 1774
						end -- 1774
						ImGui.BeginPopup("project-download", function() -- 1775
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1776
								emit("RepositoryImport", nil) -- 1777
							end -- 1776
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1778
								allClear() -- 1779
								return enterDemoEntry({ -- 1781
									entryName = "ResourceDownloader", -- 1781
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1782
								}) -- 1780
							end -- 1778
						end) -- 1775
					end -- 1764
					return Separator() -- 1783
				end) -- 1758
			end) -- 1757
		end -- 1756
		allEntries.anyEntryMatched = false -- 1785
		SetNextWindowPos(Vec2(0, 50)) -- 1786
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1787
		local scrollbarSize <const> = 25 -- 1789
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1790
		do -- 1791
			return PushStyleColor("WindowBg", transparant, function() -- 1792
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1793
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1794
						return PushStyleVar("Alpha", 1, function() -- 1795
							return Begin("Content", windowFlags, function() -- 1796
								local DemoViewWidth <const> = 220 -- 1797
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1798
								if filterText then -- 1799
									filterText = filterText:lower() -- 1799
								end -- 1799
								if App.platform == "Emscripten" then -- 1800
									Dora.globals.webProjects.draw(zh, themeColor) -- 1801
									allEntries.anyEntryMatched = true -- 1802
								end -- 1800
								if #gamesInDev > 0 then -- 1803
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1804
									Columns(columns, false) -- 1805
									local realViewWidth = GetColumnWidth() - 50 -- 1806
									for _index_0 = 1, #gamesInDev do -- 1807
										local game = gamesInDev[_index_0] -- 1807
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1808
										local displayName = getEntryTitle(game) -- 1816
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1817
											allEntries.anyEntryMatched = true -- 1818
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1819
											SameLine() -- 1820
											if allEntries.importFocusedFile == fileName then -- 1821
												PushStyleColor("Text", themeColor, function() -- 1822
													return TextWrapped(displayName) -- 1822
												end) -- 1822
											else -- 1824
												TextWrapped(displayName) -- 1824
											end -- 1821
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1825
												ImGui.SetScrollHereY(0.5) -- 1826
												allEntries.importReveal = false -- 1827
											end -- 1825
											if columns > 1 then -- 1828
												if bannerFile and bannerTex then -- 1829
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1830
													local displayWidth <const> = realViewWidth -- 1831
													texHeight = displayWidth * texHeight / texWidth -- 1832
													texWidth = displayWidth -- 1833
													Dummy(Vec2.zero) -- 1834
													SameLine() -- 1835
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1836
												end -- 1829
											else -- 1838
												if bannerFile and bannerTex then -- 1838
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1839
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1840
													local sizing = 0.8 -- 1841
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1842
													texWidth = displayWidth * sizing -- 1843
													if texWidth > 500 then -- 1844
														sizing = 0.6 -- 1845
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1846
														texWidth = displayWidth * sizing -- 1847
													end -- 1844
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1848
													Dummy(Vec2(padding, 0)) -- 1849
													SameLine() -- 1850
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1851
												end -- 1838
											end -- 1828
											if game.needsBuild then -- 1852
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1853
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1854
												enterDemoEntry(game) -- 1855
											end -- 1852
											if #tests == 0 and #examples == 0 then -- 1856
												allEntries.thinSep() -- 1857
											end -- 1856
											NextColumn() -- 1858
										end -- 1817
										local showSep = false -- 1859
										if #examples > 0 then -- 1860
											local showExample = false -- 1861
											for _index_1 = 1, #examples do -- 1862
												local _des_0 = examples[_index_1] -- 1862
												local entryName = _des_0.entryName -- 1862
												if allEntries.match(entryName) then -- 1863
													showExample = true -- 1863
													break -- 1863
												end -- 1863
											end -- 1862
											if showExample then -- 1864
												showSep = true -- 1865
												Columns(1, false) -- 1866
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1867
												SameLine() -- 1868
												local opened -- 1869
												if (filterText ~= nil) then -- 1869
													opened = showExample -- 1869
												else -- 1869
													opened = false -- 1869
												end -- 1869
												if game.exampleOpen == nil then -- 1870
													game.exampleOpen = opened -- 1870
												end -- 1870
												SetNextItemOpen(game.exampleOpen) -- 1871
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1872
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1873
														Columns(maxColumns, false) -- 1874
														for _index_1 = 1, #examples do -- 1875
															local example = examples[_index_1] -- 1875
															local entryName = example.entryName -- 1876
															if not allEntries.match(entryName) then -- 1877
																goto _continue_0 -- 1877
															end -- 1877
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1878
																if Button(entryName, Vec2(-1, 40)) then -- 1879
																	enterDemoEntry(example) -- 1880
																end -- 1879
																return NextColumn() -- 1881
															end) -- 1878
															opened = true -- 1882
															::_continue_0:: -- 1876
														end -- 1875
													end) -- 1873
												end) -- 1872
												game.exampleOpen = opened -- 1883
											end -- 1864
										end -- 1860
										if #tests > 0 then -- 1884
											local showTest = false -- 1885
											for _index_1 = 1, #tests do -- 1886
												local _des_0 = tests[_index_1] -- 1886
												local entryName = _des_0.entryName -- 1886
												if allEntries.match(entryName) then -- 1887
													showTest = true -- 1887
													break -- 1887
												end -- 1887
											end -- 1886
											if showTest then -- 1888
												showSep = true -- 1889
												Columns(1, false) -- 1890
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1891
												SameLine() -- 1892
												local opened -- 1893
												if (filterText ~= nil) then -- 1893
													opened = showTest -- 1893
												else -- 1893
													opened = false -- 1893
												end -- 1893
												if game.testOpen == nil then -- 1894
													game.testOpen = opened -- 1894
												end -- 1894
												SetNextItemOpen(game.testOpen) -- 1895
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1896
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1897
														Columns(maxColumns, false) -- 1898
														for _index_1 = 1, #tests do -- 1899
															local test = tests[_index_1] -- 1899
															local entryName = test.entryName -- 1900
															if not allEntries.match(entryName) then -- 1901
																goto _continue_0 -- 1901
															end -- 1901
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1902
																if Button(entryName, Vec2(-1, 40)) then -- 1903
																	enterDemoEntry(test) -- 1904
																end -- 1903
																return NextColumn() -- 1905
															end) -- 1902
															opened = true -- 1906
															::_continue_0:: -- 1900
														end -- 1899
													end) -- 1897
												end) -- 1896
												game.testOpen = opened -- 1907
											end -- 1888
										end -- 1884
										if showSep then -- 1908
											Columns(1, false) -- 1909
											allEntries.thinSep() -- 1910
											Columns(columns, false) -- 1911
										end -- 1908
									end -- 1807
								end -- 1803
								if #doraTools > 0 then -- 1912
									local showTool = false -- 1913
									for _index_0 = 1, #doraTools do -- 1914
										local tool = doraTools[_index_0] -- 1914
										local displayName = getEntryTitle(tool) -- 1915
										if allEntries.match(displayName) then -- 1916
											showTool = true -- 1916
											break -- 1916
										end -- 1916
									end -- 1914
									if not showTool then -- 1917
										goto endEntry -- 1917
									end -- 1917
									Columns(1, false) -- 1918
									TextColored(themeColor, "Dora SSR:") -- 1919
									SameLine() -- 1920
									Text(zh and "开发支持" or "Development Support") -- 1921
									Separator() -- 1922
									if #doraTools > 0 then -- 1923
										local opened -- 1924
										if (filterText ~= nil) then -- 1924
											opened = showTool -- 1924
										else -- 1924
											opened = false -- 1924
										end -- 1924
										SetNextItemOpen(toolOpen) -- 1925
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1926
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1927
												Columns(maxColumns, false) -- 1928
												for _index_0 = 1, #doraTools do -- 1929
													local tool = doraTools[_index_0] -- 1929
													local displayName = getEntryTitle(tool) -- 1930
													if not allEntries.match(displayName) then -- 1931
														goto _continue_0 -- 1931
													end -- 1931
													if Button(displayName, Vec2(-1, 40)) then -- 1932
														enterDemoEntry(tool) -- 1933
													end -- 1932
													NextColumn() -- 1934
													::_continue_0:: -- 1930
												end -- 1929
												Columns(1, false) -- 1935
												opened = true -- 1936
											end) -- 1927
										end) -- 1926
										toolOpen = opened -- 1937
									end -- 1923
								end -- 1912
								::endEntry:: -- 1938
								if not allEntries.anyEntryMatched then -- 1939
									SetNextWindowBgAlpha(0) -- 1940
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1941
									Begin("Entries Not Found", displayWindowFlags, function() -- 1942
										Separator() -- 1943
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1944
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1945
										return Separator() -- 1946
									end) -- 1942
								end -- 1939
								Columns(1, false) -- 1947
								Dummy(Vec2(100, 80)) -- 1948
								ScrollWhenDraggingOnVoid() -- 1949
								if checkIdle then -- 1950
									return checkIdle() -- 1950
								end -- 1950
							end) -- 1796
						end) -- 1795
					end) -- 1794
				end) -- 1793
			end) -- 1792
		end -- 1791
	end) -- 1685
end -- 1654
if not (App.platform == "Emscripten") then -- 1955
	local sceneModuleCache = moduleCache -- 1956
	moduleCache = { } -- 1957
	webStatus = oldRequire("Script.Dev.WebServer") -- 1958
	moduleCache = sceneModuleCache -- 1959
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1960
		thread(function() -- 1961
			wait(function() -- 1962
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1962
			end) -- 1962
			if App.webIDEEnabled then -- 1963
				return emit("AppWebView", "/ide/show", true) -- 1963
			end -- 1963
		end) -- 1961
	end -- 1960
end -- 1955
local _anon_func_6 = function(saved) -- 1986
	local _val_0 = saved.kind -- 1986
	return "local" == _val_0 or "discover" == _val_0 -- 1986
end -- 1986
local _anon_func_7 = function(saved) -- 1990
	local _val_0 = saved.activeTab -- 1990
	return "local" == _val_0 or "discover" == _val_0 -- 1990
end -- 1990
local _anon_func_8 = function(webStatus) -- 2199
	if webStatus ~= nil then -- 2199
		return webStatus.url -- 2199
	end -- 2199
	return nil -- 2199
end -- 2199
startMobileUI = function() -- 1965
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1966
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1967
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1968
	local getMobileFeedResources -- 1969
	do -- 1969
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1969
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1969
	end -- 1969
	local loadCachedCatalog -- 1970
	do -- 1970
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1970
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1970
	end -- 1970
	local getResourceInstallPath, getInstalledCatalogResource -- 1971
	do -- 1971
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1971
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1971
	end -- 1971
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1972
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1973
	local feedOptions = nil -- 1974
	local mobileLaunchErrors = { } -- 1975
	local withMobileLaunchErrors -- 1976
	withMobileLaunchErrors = function(items) -- 1976
		for _index_0 = 1, #items do -- 1977
			local item = items[_index_0] -- 1977
			item.launchError = mobileLaunchErrors[item.id] -- 1978
		end -- 1977
		return items -- 1979
	end -- 1976
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1980
	local loadRememberedMobileFeedState -- 1981
	loadRememberedMobileFeedState = function() -- 1981
		local raw = rememberedMobileFeedData -- 1982
		if not (type(raw) == "string" and raw ~= "") then -- 1983
			return -- 1983
		end -- 1983
		local ok, saved = pcall(json.decode, raw) -- 1984
		if not (ok and type(saved) == "table") then -- 1985
			return -- 1985
		end -- 1985
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1986
			local state = { -- 1987
				activeTab = saved.kind -- 1987
			} -- 1987
			state[saved.kind] = saved -- 1988
			return state -- 1989
		end -- 1986
		local state = { -- 1990
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1990
		} -- 1990
		local _list_0 = { -- 1991
			"local", -- 1991
			"discover" -- 1991
		} -- 1991
		for _index_0 = 1, #_list_0 do -- 1991
			local kind = _list_0[_index_0] -- 1991
			local entry = saved[kind] -- 1992
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1993
				state[kind] = entry -- 1993
			end -- 1993
		end -- 1991
		return state -- 1994
	end -- 1981
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1995
		activeTab = "local" -- 1995
	} -- 1995
	local rememberMobileFeedEntry -- 1996
	rememberMobileFeedEntry = function(entry) -- 1996
		rememberedMobileFeedState.activeTab = entry.kind -- 1997
		rememberedMobileFeedState[entry.kind] = { -- 1999
			id = entry.id, -- 1999
			kind = entry.kind, -- 2000
			workDir = entry.workDir, -- 2001
			fileName = entry.fileName, -- 2002
			filterTags = entry.filterTags -- 2003
		} -- 1998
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
	end -- 1996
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
			local cached = loadCachedCatalog(true) -- 2112
			if cached.success and cached.snapshot then -- 2113
				for _index_0 = 1, #items do -- 2114
					local entry = items[_index_0] -- 2114
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2115
					if resource then -- 2116
						entry.resource = resource -- 2117
						entry.bannerFile = resource.bannerPath or entry.bannerFile -- 2118
						entry.catalogCommit = cached.snapshot.commit -- 2119
					end -- 2116
				end -- 2114
			end -- 2113
			return items -- 2120
		end, -- 2108
		syncDiscover = function(onProgress, onDone, force) -- 2121
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2121
		end, -- 2121
		getDefaultTag = function() -- 2122
			return feedOptions.defaultTag -- 2122
		end, -- 2122
		getDiscoverEntries = function() -- 2123
			local cached = loadCachedCatalog(true) -- 2124
			if not (cached.success and cached.snapshot) then -- 2125
				return { } -- 2125
			end -- 2125
			feedOptions.defaultTag = cached.snapshot.catalog.defaultTag -- 2126
			local download = Path(Content.writablePath, "Download") -- 2127
			local installedIds = { } -- 2128
			if Content:isdir(download) then -- 2129
				local _list_0 = Content:getDirs(download) -- 2130
				for _index_0 = 1, #_list_0 do -- 2130
					local id = _list_0[_index_0] -- 2130
					installedIds[id] = true -- 2131
				end -- 2130
			end -- 2129
			local items = { } -- 2132
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2133
			for _index_0 = 1, #_list_0 do -- 2133
				local resource = _list_0[_index_0] -- 2133
				local installed = installedIds[resource.id] and lifecycle.isMobileResourceReady(resource) or false -- 2134
				local installPath = installed and getResourceInstallPath(resource.id) -- 2135
				local first = resource.entrypoints[1] -- 2136
				local importOnly = first and not resource.runnable and Path:getFilename(first.path) == "project.godot" -- 2137
				items[#items + 1] = { -- 2139
					id = resource.id, -- 2139
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2140
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2141
					kind = "discover", -- 2142
					bannerFile = resource.bannerPath, -- 2143
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2144
					sourceUrl = resource.versions[1].sources[1].url, -- 2145
					workDir = installed and installPath or nil, -- 2146
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, first.path) or nil, -- 2147
					installed = installed, -- 2148
					importOnly = importOnly, -- 2149
					tags = resource.tags, -- 2150
					resource = resource, -- 2151
					catalogCommit = cached.snapshot.commit, -- 2152
					launchError = mobileLaunchErrors[resource.id] -- 2153
				} -- 2138
			end -- 2133
			return items -- 2155
		end, -- 2123
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2156
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2157
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2158
			end), repairIncomplete, isCanceled) -- 2157
		end, -- 2156
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2160
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2161
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2162
			end), isCanceled) -- 2161
		end, -- 2160
		createProject = function(name, language) -- 2164
			local result = projectCreate.createMobileProject(name, language) -- 2165
			if not result.success then -- 2166
				return result -- 2166
			end -- 2166
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2167
			for _index_0 = 1, #_list_0 do -- 2167
				local entry = _list_0[_index_0] -- 2167
				if entry.workDir == result.workDir then -- 2168
					return { -- 2169
						success = true, -- 2169
						entry = entry -- 2169
					} -- 2169
				end -- 2168
			end -- 2167
			return { -- 2170
				success = false, -- 2170
				error = "created-project-not-found" -- 2170
			} -- 2170
		end, -- 2164
		onPlay = function(entry) -- 2171
			return startMobilePlay(entry) -- 2171
		end, -- 2171
		onRemix = function(entry, createProject) -- 2172
			if HttpServer.wsConnectionCount > 0 then -- 2173
				return -- 2173
			end -- 2173
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2174
			local originFeed = feedHost -- 2175
			feedHost.visible = false -- 2176
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2178
				entry = entry, -- 2178
				createProject = createProject, -- 2179
				onProjectChanged = function(current) -- 2180
					feedOptions.dirtyProjectPath = current.workDir -- 2180
				end, -- 2180
				onBack = function() -- 2181
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2182
						if entry.workDir then -- 2183
							originFeed:emit("RestoreFeedEntry", entry) -- 2183
						end -- 2183
						originFeed.visible = true -- 2184
					end -- 2182
				end, -- 2181
				onPlay = function(current) -- 2185
					return startMobilePlay(current, true) -- 2185
				end -- 2185
			})) -- 2177
		end -- 2172
	} -- 2078
	if not (App.platform == "Emscripten") then -- 2188
		feedOptions.onOpenWebIDE = function() -- 2189
			if HttpServer.wsConnectionCount > 0 then -- 2190
				return -- 2190
			end -- 2190
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2191
			return trackMobileHost(panel.startMobileWebIDE({ -- 2193
				getState = function() -- 2193
					local code = getAuthCode() -- 2194
					local now = os.time() -- 2195
					local pending = AuthSession.getPending() -- 2196
					if pending and now >= pending.expiresAt then -- 2197
						pending = nil -- 2197
					end -- 2197
					return { -- 2199
						url = _anon_func_8(webStatus), -- 2199
						pin = code, -- 2200
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2201
						pending = pending -- 2202
					} -- 2198
				end, -- 2193
				approve = AuthSession.approvePending -- 2204
			})) -- 2192
		end -- 2189
	end -- 2188
	return restartMobileFeed() -- 2206
end -- 1965
if mobileMode then -- 2208
	applyUIMode(true) -- 2208
end -- 2208
return _module_0 -- 1
