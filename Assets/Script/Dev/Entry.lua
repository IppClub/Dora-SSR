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
local BeginDisabled <const> = BeginDisabled -- 11
local Button <const> = Button -- 11
local TextColored <const> = TextColored -- 11
local IsItemHovered <const> = IsItemHovered -- 11
local SameLine <const> = SameLine -- 11
local PushStyleColor <const> = PushStyleColor -- 11
local BeginTooltip <const> = BeginTooltip -- 11
local PushTextWrapPos <const> = PushTextWrapPos -- 11
local Text <const> = Text -- 11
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
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1135
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1135
	label.alignment = "Left" -- 1136
	label.textWidth = width - fontSize -- 1137
	label.text = err -- 1138
	return label -- 1135
end -- 1135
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
		if App.webIDEEnabled and not entry.returnToWorkbench then -- 1078
			emit("AppWebView", "/ide/hide", false) -- 1078
		end -- 1078
		Director.postNode:onKeyDown(function(key) -- 1080
			if key == "Q" and (Keyboard:isKeyPressed("LCtrl") or Keyboard:isKeyPressed("RCtrl")) then -- 1081
				entry.stopRequested = true -- 1082
			end -- 1081
		end) -- 1080
	end -- 1077
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1083
	sleep() -- 1084
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1085
		return false, "superseded" -- 1085
	end -- 1085
	local success, failure = xpcall(function() -- 1086
		if workDir == nil then -- 1087
			workDir = entry.projectPath or Path:getPath(file) -- 1087
		end -- 1087
		if entry.needsBuild then -- 1088
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1089
			file, workDir, kind = project.file, project.root, project.kind -- 1090
		end -- 1088
		local _list_0 = GetProjectSearchPaths(workDir) -- 1091
		for _index_0 = 1, #_list_0 do -- 1091
			local directory = _list_0[_index_0] -- 1091
			Content:insertSearchPath(1, directory) -- 1092
		end -- 1091
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1093
			local ok, message = Director:runProjectGame(file) -- 1094
			if not ok then -- 1095
				error(message or "Could not start the project.") -- 1095
			end -- 1095
		else -- 1097
			local result -- 1097
			if kind and Path:getExt(file) == "yue" then -- 1097
				result = dofile(file) -- 1098
			else -- 1100
				result = require(file) -- 1100
			end -- 1097
			if "function" == type(result) then -- 1101
				result(entry.argument) -- 1101
			end -- 1101
		end -- 1093
		return nil -- 1102
	end, function(msg) -- 1102
		return debug.traceback(msg) -- 1104
	end) -- 1086
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1105
		return false, "superseded" -- 1105
	end -- 1105
	if not success then -- 1106
		entry.toolReturnTarget = nil -- 1107
		local err = failure -- 1108
		Log("Error", err) -- 1109
		allClear() -- 1110
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1111
		local viewWidth, viewHeight -- 1112
		do -- 1112
			local _obj_0 = View.size -- 1112
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1112
		end -- 1112
		local width, height = viewWidth - 20, viewHeight - 20 -- 1113
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1114
		Director.ui:addChild((function() -- 1115
			local root = AlignNode() -- 1115
			do -- 1116
				local _obj_0 = App.bufferSize -- 1116
				width, height = _obj_0.width, _obj_0.height -- 1116
			end -- 1116
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1117
			root:onAppChange(function(settingName) -- 1118
				if settingName == "Size" then -- 1118
					do -- 1119
						local _obj_0 = App.bufferSize -- 1119
						width, height = _obj_0.width, _obj_0.height -- 1119
					end -- 1119
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1120
				end -- 1118
			end) -- 1118
			root:addChild((function() -- 1121
				local _with_0 = ScrollArea({ -- 1122
					width = width, -- 1122
					height = height, -- 1123
					paddingX = 0, -- 1124
					paddingY = 50, -- 1125
					viewWidth = height, -- 1126
					viewHeight = height -- 1127
				}) -- 1121
				root:onAlignLayout(function(w, h) -- 1129
					_with_0.position = Vec2(w / 2, h / 2) -- 1130
					w = w - 20 -- 1131
					h = h - 20 -- 1132
					_with_0.view.children.first.textWidth = w - fontSize -- 1133
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1134
				end) -- 1129
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1135
				return _with_0 -- 1121
			end)()) -- 1121
			return root -- 1115
		end)()) -- 1115
	end -- 1106
	return success, failure -- 1139
end -- 1061
_module_0["enterEntryAsync"] = enterEntryAsync -- 1061
local enterDemoEntry -- 1141
enterDemoEntry = function(entry) -- 1141
	return thread(function() -- 1141
		return enterEntryAsync(entry) -- 1141
	end) -- 1141
end -- 1141
local reloadCurrentEntry -- 1143
reloadCurrentEntry = function() -- 1143
	if currentEntry then -- 1144
		allClear() -- 1145
		return enterDemoEntry(currentEntry) -- 1146
	end -- 1144
end -- 1143
Director.clearColor = Color(0xff1a1a1a) -- 1148
local descColor = Color(0xffa1a1a1) -- 1149
local extraOperations = (function() -- 1152
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1153
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1154
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1155
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1156
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1157
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1158
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1159
	local backendValues = { -- 1160
		"auto", -- 1160
		"d3d12", -- 1160
		"opengl" -- 1160
	} -- 1160
	local methodValues = { -- 1161
		"auto", -- 1161
		"forward_plus", -- 1161
		"mobile", -- 1161
		"gl_compatibility" -- 1161
	} -- 1161
	local choiceIndex -- 1162
	choiceIndex = function(values, value) -- 1162
		for i, item in ipairs(values) do -- 1163
			if item == value then -- 1164
				return i -- 1164
			end -- 1164
		end -- 1163
		return 1 -- 1165
	end -- 1162
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1166
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1167
	local ossLicenses = nil -- 1168
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1169
	local workspaceState = { -- 1170
		failedSetFolder = false, -- 1170
		copyPathFeedbackUntil = 0 -- 1170
	} -- 1170
	local statusFlags = { -- 1171
		"NoResize", -- 1171
		"NoMove", -- 1171
		"NoCollapse", -- 1171
		"AlwaysAutoResize", -- 1171
		"NoSavedSettings" -- 1171
	} -- 1171
	local workspace -- 1178
	workspace = function(zh) -- 1178
		do -- 1179
			local themeColor = App.themeColor -- 1180
			local writablePath = config.writablePath -- 1181
			SeparatorText(zh and "工作目录" or "Workspace") -- 1182
			PushTextWrapPos(400, function() -- 1183
				return TextColored(themeColor, writablePath) -- 1184
			end) -- 1183
			if not isDesktop then -- 1185
				goto skipSetting -- 1185
			end -- 1185
			if Button(zh and "复制路径" or "Copy Path") then -- 1186
				App:setClipboardText(writablePath) -- 1187
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1188
			end -- 1186
			SameLine() -- 1189
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1190
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1191
					workspaceState.missingWorkspace = nil -- 1192
					if App.platform == "Windows" then -- 1193
						App:openURL(writablePath) -- 1194
					else -- 1196
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1196
							return string.format("%%%02X", char:byte()) -- 1196
						end) -- 1196
						App:openURL("file://" .. encodedPath) -- 1197
					end -- 1193
				else -- 1199
					workspaceState.missingWorkspace = writablePath -- 1199
				end -- 1191
			end -- 1190
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1200
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1201
			end -- 1200
			if workspaceState.missingWorkspace ~= writablePath then -- 1202
				workspaceState.missingWorkspace = nil -- 1202
			end -- 1202
			if workspaceState.missingWorkspace then -- 1203
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1204
			end -- 1203
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1205
			if Button(zh and "改变目录" or "Set Folder") then -- 1206
				chooseWorkspace(function(result) -- 1207
					if result.code == "INVALID_WORKSPACE" then -- 1208
						workspaceState.failedSetFolder = true -- 1208
					end -- 1208
				end) -- 1207
			end -- 1206
			if workspaceState.failedSetFolder then -- 1209
				workspaceState.failedSetFolder = false -- 1210
				OpenPopup(popupName) -- 1211
			end -- 1209
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1212
			BeginPopupModal(popupName, statusFlags, function() -- 1213
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1214
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1215
					return CloseCurrentPopup() -- 1216
				end -- 1215
			end) -- 1213
			SameLine() -- 1217
			if Button(zh and "使用默认" or "Use Default") then -- 1218
				setWorkspace(Content.appPath) -- 1219
			end -- 1218
			Separator() -- 1220
			::skipSetting:: -- 1221
		end -- 1179
	end -- 1178
	local licenses -- 1222
	licenses = function(zh) -- 1222
		if isOSSLicenseExist then -- 1223
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1224
				if not ossLicenses then -- 1225
					local licenseText = Content:load("LICENSES") -- 1226
					if licenseText then -- 1226
						local GSplit -- 1227
						do -- 1227
							local _obj_0 = require("Utils") -- 1227
							GSplit = _obj_0.GSplit -- 1227
						end -- 1227
						ossLicenses = { } -- 1228
						licenseText = licenseText:gsub("\r\n", "\n") -- 1229
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1230
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1231
							if name then -- 1231
								ossLicenses[#ossLicenses + 1] = { -- 1232
									name, -- 1232
									text -- 1232
								} -- 1232
							end -- 1231
						end -- 1230
					end -- 1226
				end -- 1225
				if ossLicenses then -- 1233
					OpenPopup(ossLicensePopup) -- 1233
				end -- 1233
			end -- 1224
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1234
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1235
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1236
			return PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1237
				return BeginPopupModal(ossLicensePopup, true, { -- 1240
					"NoSavedSettings" -- 1240
				}, function() -- 1241
					for _index_0 = 1, #ossLicenses do -- 1242
						local _des_0 = ossLicenses[_index_0] -- 1242
						local firstLine, text = _des_0[1], _des_0[2] -- 1242
						local name, license = firstLine:match("(.+): (.+)") -- 1244
						if name then -- 1244
							TextColored(themeColor, name) -- 1245
							SameLine() -- 1246
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1247
								return TextWrapped(text) -- 1247
							end) -- 1247
						end -- 1244
					end -- 1242
				end) -- 1237
			end) -- 1237
		end -- 1223
	end -- 1222
	return function(section) -- 1250
		local zh = useChinese -- 1251
		if section == "workspace" then -- 1252
			return workspace(zh) -- 1252
		end -- 1252
		if section == "about" then -- 1253
			return licenses(zh) -- 1253
		end -- 1253
		if section == "storage" then -- 1254
			return renderAgentStorage(zh) -- 1254
		end -- 1254
		if isDesktop then -- 1255
			if windowsRenderer then -- 1256
				local _, active, actual = windowsRenderer() -- 1257
				local gl = active:match("^OpenGL") -- 1258
				local needs -- 1259
				needs = function(backend) -- 1259
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1259
				end -- 1259
				local rdSuffix = gl and needs("D3D12") or "" -- 1260
				local glSuffix = gl and "" or needs("OpenGL") -- 1261
				local labels = { -- 1262
					zh and "跟随工程" or "Project", -- 1262
					"Forward+", -- 1262
					"Mobile", -- 1262
					"Compatibility" -- 1262
				} -- 1262
				do -- 1263
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1263
						zh and "自动" or "Auto", -- 1263
						"D3D12", -- 1263
						"OpenGL" -- 1263
					}) -- 1263
					if changed then -- 1263
						config.windowsRenderer = backendValues[index] -- 1264
					end -- 1263
				end -- 1263
				do -- 1265
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1265
						labels[1], -- 1265
						labels[2] .. rdSuffix, -- 1265
						labels[3] .. rdSuffix, -- 1265
						labels[4] .. glSuffix -- 1265
					}) -- 1265
					if changed then -- 1265
						config.godotRenderingMethod = methodValues[index] -- 1266
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1267
					end -- 1265
				end -- 1265
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1268
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1269
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1270
			end -- 1256
			local alwaysOnTop = config.alwaysOnTop -- 1271
			do -- 1272
				local changed -- 1272
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1272
				if changed then -- 1272
					App.alwaysOnTop = alwaysOnTop -- 1273
					config.alwaysOnTop = alwaysOnTop -- 1274
				end -- 1272
			end -- 1272
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1275
			do -- 1276
				local changed -- 1276
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1276
				if changed then -- 1276
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1277
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1278
				end -- 1276
			end -- 1276
			SameLine() -- 1279
			TextColored(descColor, "(?)") -- 1280
			if IsItemHovered() then -- 1281
				BeginTooltip(function() -- 1282
					return PushTextWrapPos(360, function() -- 1283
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1284
					end) -- 1283
				end) -- 1282
			end -- 1281
		end -- 1255
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1299
		do -- 1303
			local changed -- 1303
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1303
			if changed then -- 1303
				config.showPreview = showPreview -- 1304
				updateEntries() -- 1305
				if not showPreview then -- 1306
					thread(function() -- 1307
						collectgarbage() -- 1308
						return Cache:removeUnused("Texture") -- 1309
					end) -- 1307
				end -- 1306
			end -- 1303
		end -- 1303
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1310
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1311
			if changed then -- 1311
				config.webIDEEnabled = webIDEEnabled -- 1312
				App.webIDEEnabled = webIDEEnabled -- 1313
			end -- 1311
		end -- 1310
		workspace(zh) -- 1314
		renderAgentStorage(zh) -- 1315
		licenses(zh) -- 1316
		if not App.debugging then -- 1317
			return -- 1317
		end -- 1317
		return TreeNode(zh and "开发操作" or "Development", function() -- 1318
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1319
				OpenPopup("build") -- 1319
			end -- 1319
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1320
				return BeginPopup("build", function() -- 1320
					if Selectable(zh and "编译" or "Compile") then -- 1321
						doCompile(false) -- 1321
					end -- 1321
					Separator() -- 1322
					if Selectable(zh and "压缩" or "Minify") then -- 1323
						doCompile(true) -- 1323
					end -- 1323
					Separator() -- 1324
					if Selectable(zh and "清理" or "Clean") then -- 1325
						return doClean() -- 1325
					end -- 1325
				end) -- 1320
			end) -- 1320
			if isInEntry then -- 1326
				if waitForWebStart then -- 1327
					BeginDisabled(function() -- 1328
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1328
					end) -- 1328
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1329
					reloadDevEntry() -- 1330
				end -- 1327
			end -- 1326
			do -- 1331
				local changed -- 1331
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1331
				if changed then -- 1331
					View.scale = scaleContent and screenScale or 1 -- 1332
				end -- 1331
			end -- 1331
			do -- 1333
				local changed -- 1333
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1333
				if changed then -- 1333
					config.engineDev = engineDev -- 1334
				end -- 1333
			end -- 1333
			do -- 1335
				local changed -- 1335
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1335
				if changed then -- 1335
					config.webIDETourCompleted = webIDETourCompleted -- 1336
				end -- 1335
			end -- 1335
			if testingThread then -- 1337
				return BeginDisabled(function() -- 1338
					return Button(zh and "开始自动测试" or "Test automatically") -- 1338
				end) -- 1338
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1339
				testingThread = thread(function() -- 1340
					local _ <close> = setmetatable({ }, { -- 1341
						__close = function() -- 1341
							allClear() -- 1342
							testingThread = nil -- 1343
							isInEntry = true -- 1344
							currentEntry = nil -- 1345
							return print("Testing done!") -- 1346
						end -- 1341
					}) -- 1341
					for _, entry in ipairs(allEntries) do -- 1347
						allClear() -- 1348
						print("Start " .. tostring(entry.entryName)) -- 1349
						enterDemoEntry(entry) -- 1350
						sleep(2) -- 1351
						print("Stop " .. tostring(entry.entryName)) -- 1352
					end -- 1347
				end) -- 1340
			end -- 1337
		end) -- 1318
	end -- 1250
end)() -- 1152
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1355
local iconTex = nil -- 1356
Director.systemScheduler:schedule(once(function() -- 1357
	if Cache:loadAsync(icon) then -- 1357
		iconTex = Texture2D(icon) -- 1357
	end -- 1357
end)) -- 1357
local webStatus = nil -- 1359
local urlClicked = nil -- 1360
local authCode = string.format("%06d", math.random(0, 999999)) -- 1362
local authCodeExpiresAt = os.time() + 30.0 -- 1364
local invalidateAuthCode -- 1365
invalidateAuthCode = function() -- 1365
	authCode = string.format("%06d", math.random(0, 999999)) -- 1366
	authCodeExpiresAt = os.time() + 30.0 -- 1367
end -- 1365
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1365
local getAuthCode -- 1368
getAuthCode = function() -- 1368
	if os.time() >= authCodeExpiresAt then -- 1369
		invalidateAuthCode() -- 1369
	end -- 1369
	return authCode -- 1370
end -- 1368
_module_0["getAuthCode"] = getAuthCode -- 1368
local AuthSession -- 1372
do -- 1372
	local pending = nil -- 1373
	local session = nil -- 1374
	AuthSession = { -- 1376
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1376
			pending = { -- 1378
				sessionId = sessionId, -- 1378
				confirmCode = confirmCode, -- 1379
				expiresAt = expiresAt, -- 1380
				ttl = ttl, -- 1381
				approved = false -- 1382
			} -- 1377
		end, -- 1376
		getPending = function() -- 1384
			return pending -- 1384
		end, -- 1384
		approvePending = function(sessionId) -- 1386
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1387
				pending.approved = true -- 1388
				return true -- 1389
			end -- 1387
			return false -- 1390
		end, -- 1386
		clearPending = function() -- 1392
			pending = nil -- 1392
		end, -- 1392
		setSession = function(sessionId, sessionSecret) -- 1394
			session = { -- 1396
				sessionId = sessionId, -- 1396
				sessionSecret = sessionSecret -- 1397
			} -- 1395
		end, -- 1394
		getSession = function() -- 1399
			return session -- 1399
		end -- 1399
	} -- 1375
end -- 1372
_module_0["AuthSession"] = AuthSession -- 1372
local transparant = Color(0x0) -- 1402
local windowFlags = { -- 1403
	"NoTitleBar", -- 1403
	"NoResize", -- 1403
	"NoMove", -- 1403
	"NoCollapse", -- 1403
	"NoSavedSettings", -- 1403
	"NoFocusOnAppearing", -- 1403
	"NoBringToFrontOnFocus" -- 1403
} -- 1403
local statusFlags = { -- 1412
	"NoTitleBar", -- 1412
	"NoResize", -- 1412
	"NoMove", -- 1412
	"NoCollapse", -- 1412
	"AlwaysAutoResize", -- 1412
	"NoSavedSettings" -- 1412
} -- 1412
local displayWindowFlags = { -- 1420
	"NoDecoration", -- 1420
	"NoSavedSettings", -- 1420
	"NoMove", -- 1420
	"NoScrollWithMouse", -- 1420
	"AlwaysAutoResize", -- 1420
	"NoFocusOnAppearing" -- 1420
} -- 1420
local shutdownEngine -- 1428
shutdownEngine = function() -- 1428
	allClear() -- 1429
	App.devMode = false -- 1430
	return App:shutdown() -- 1431
end -- 1428
allEntries.trashProject = function(workDir, fileName) -- 1434
	for _index_0 = 1, #gamesInDev do -- 1436
		local game = gamesInDev[_index_0] -- 1436
		local path = game.projectPath -- 1437
		if not (path == workDir and game.fileName == fileName) then -- 1438
			goto _continue_0 -- 1438
		end -- 1438
		local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1439
		local resolved = Path:resolveWithin(path, Content.writablePath) -- 1440
		if resolved == "" or resolved == root or not Content:isdir(path) then -- 1441
			return false -- 1441
		end -- 1441
		if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1442
			return false -- 1442
		end -- 1442
		local trash = Path(Content.writablePath, ".trash") -- 1443
		local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1445
		if Path:resolveWithin(target, Content.writablePath) == "" then -- 1446
			return false -- 1446
		end -- 1446
		if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1447
			return false -- 1447
		end -- 1447
		if Content:exist(target) then -- 1448
			return false -- 1448
		end -- 1448
		if not Content:move(path, target) then -- 1449
			return false -- 1449
		end -- 1449
		updateEntries() -- 1450
		do -- 1451
			return true -- 1451
		end -- 1451
		::_continue_0:: -- 1437
	end -- 1436
	return false -- 1452
end -- 1434
allEntries.drawWebAccess = function(zh, showURL) -- 1454
	local pending = AuthSession.getPending() -- 1455
	if pending and os.time() >= pending.expiresAt then -- 1456
		pending = nil -- 1456
	end -- 1456
	local hovered = false -- 1457
	if not pending and showURL then -- 1458
		do -- 1459
			local url -- 1459
			if webStatus ~= nil then -- 1459
				url = webStatus.url -- 1459
			end -- 1459
			if url then -- 1459
				if isDesktop and not config.fullScreen then -- 1460
					if urlClicked then -- 1461
						BeginDisabled(function() -- 1462
							return Button(url) -- 1462
						end) -- 1462
					elseif Button(url) then -- 1463
						urlClicked = once(function() -- 1464
							return sleep(5) -- 1464
						end) -- 1464
						App:openURL("http://localhost:8866") -- 1465
					end -- 1461
				else -- 1467
					TextColored(descColor, url) -- 1467
				end -- 1460
			else -- 1469
				TextColored(descColor, zh and '不可用' or 'not available') -- 1469
			end -- 1459
		end -- 1459
		hovered = IsItemHovered() -- 1470
	else -- 1472
		TextColored(descColor, "(?)") -- 1472
		hovered = IsItemHovered() -- 1473
	end -- 1458
	SameLine() -- 1474
	local themeColor = App.themeColor -- 1475
	if pending then -- 1476
		if not pending.approved then -- 1477
			local remaining = math.max(0, pending.expiresAt - os.time()) -- 1478
			local ttl = pending.ttl or 1 -- 1479
			PushStyleColor("Text", themeColor, function() -- 1480
				ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1481
				hovered = hovered or IsItemHovered() -- 1482
			end) -- 1480
			SameLine() -- 1483
			if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1484
				AuthSession.approvePending(pending.sessionId) -- 1485
			end -- 1484
			if hovered then -- 1486
				return BeginTooltip(function() -- 1487
					return PushTextWrapPos(280, function() -- 1488
						return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1489
					end) -- 1488
				end) -- 1487
			end -- 1486
		end -- 1477
	else -- 1491
		PushStyleColor("Text", themeColor, function() -- 1491
			local code = getAuthCode() -- 1492
			local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1493
			ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1494
			hovered = hovered or IsItemHovered() -- 1495
		end) -- 1491
		if hovered then -- 1496
			return BeginTooltip(function() -- 1497
				return PushTextWrapPos(280, function() -- 1498
					local url -- 1499
					if webStatus ~= nil then -- 1499
						url = webStatus.url -- 1499
					end -- 1499
					if url then -- 1499
						if not showURL then -- 1500
							Text(url) -- 1500
						end -- 1500
						return Text(zh and "在同一局域网的其他设备上，用浏览器打开此地址并输入验证码，即可访问 Web IDE。" or "On another device on the same local network, open this address in a browser and enter the code to access the Web IDE.") -- 1501
					else -- 1503
						return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1503
					end -- 1499
				end) -- 1498
			end) -- 1497
		end -- 1496
	end -- 1476
end -- 1454
do -- 1505
	local _val_0 = App.platform -- 1505
	allEntries.nativeHome = "Windows" == _val_0 or "macOS" == _val_0 -- 1505
end -- 1505
local useToolNavigation -- 1506
useToolNavigation = function() -- 1506
	if currentEntry ~= nil then -- 1506
		return currentEntry.toolReturnTarget -- 1506
	end -- 1506
	return nil -- 1506
end -- 1506
_module_0["useToolNavigation"] = useToolNavigation -- 1506
local showWorkbench -- 1507
showWorkbench = function(page) -- 1507
	if not isInEntry then -- 1508
		return { -- 1508
			success = false, -- 1508
			runId = allEntries.runId -- 1508
		} -- 1508
	end -- 1508
	allEntries.editorRequest = nil -- 1509
	allEntries.homePage = page == "agent" and 4 or 1 -- 1510
	emit("AppWebView", "/ide/hide", true) -- 1511
	return { -- 1512
		success = true -- 1512
	} -- 1512
end -- 1507
_module_0["showWorkbench"] = showWorkbench -- 1507
local _anon_func_3 = function(allEntries) -- 1515
	local _obj_0 = allEntries.editorRequest -- 1515
	if _obj_0 ~= nil then -- 1515
		return _obj_0.id -- 1515
	end -- 1515
	return nil -- 1515
end -- 1515
local workbenchProject -- 1514
workbenchProject = function(ackId) -- 1514
	if ackId and _anon_func_3(allEntries) == ackId then -- 1515
		allEntries.editorRequest = nil -- 1516
	end -- 1515
	return allEntries.editorRequest -- 1517
end -- 1514
_module_0["workbenchProject"] = workbenchProject -- 1514
allEntries.openEditor = function(root, prompt, intent) -- 1519
	allEntries.requestId = (allEntries.requestId or 0) + 1 -- 1520
	allEntries.editorRequest = { -- 1521
		id = allEntries.requestId, -- 1521
		root = root, -- 1521
		prompt = prompt, -- 1521
		intent = intent -- 1521
	} -- 1521
	emit("AppWebView", "/ide/show", true) -- 1522
	return emit("AppWS", "Send", json.encode({ -- 1523
		name = "WorkbenchProject" -- 1523
	})) -- 1523
end -- 1519
local _anon_func_4 = function(tool) -- 1546
	local _tab_0 = { } -- 1546
	local _idx_0 = 1 -- 1546
	for _key_0, _value_0 in pairs(tool) do -- 1546
		if _idx_0 == _key_0 then -- 1546
			_tab_0[#_tab_0 + 1] = _value_0 -- 1546
			_idx_0 = _idx_0 + 1 -- 1546
		else -- 1546
			_tab_0[_key_0] = _value_0 -- 1546
		end -- 1546
	end -- 1546
	_tab_0.toolReturnTarget = tool.builtin and "workbench" or nil -- 1546
	return _tab_0 -- 1546
end -- 1546
if allEntries.nativeHome then -- 1524
	allEntries.workbench = oldRequire("Script.Dev.Workbench")({ -- 1526
		config = config, -- 1526
		flags = windowFlags, -- 1526
		title = getEntryTitle, -- 1527
		drawWebAccess = allEntries.drawWebAccess, -- 1528
		updateAvailable = function() -- 1529
			return updateState.available -- 1529
		end, -- 1529
		settings = extraOperations, -- 1530
		refresh = updateEntries, -- 1531
		scan = function(root) -- 1532
			return allEntries.scanDir(Path:getPath(root), Path:getFilename(root), true) -- 1532
		end, -- 1532
		trashProject = allEntries.trashProject, -- 1533
		choose = chooseWorkspace, -- 1534
		open = allEntries.openEditor, -- 1535
		runProject = function(project) -- 1536
			return enterDemoEntry({ -- 1538
				entryName = Path:getName(project.root), -- 1538
				fileName = project.file, -- 1539
				workDir = project.root, -- 1540
				projectRoot = project.root, -- 1541
				projectKind = project.kind, -- 1542
				runKind = "project", -- 1543
				returnToWorkbench = true -- 1544
			}) -- 1537
		end, -- 1536
		run = function(tool) -- 1546
			return enterDemoEntry(_anon_func_4(tool)) -- 1546
		end, -- 1546
		community = function(launch) -- 1547
			return oldRequire("Script.Tools.ResourceDownloader.View").createCatalog(launch) -- 1547
		end -- 1547
	}) -- 1525
end -- 1524
local _anon_func_5 = function(currentEntry) -- 1576
	if currentEntry ~= nil then -- 1576
		return currentEntry.toolReturnTarget -- 1576
	end -- 1576
	return nil -- 1576
end -- 1576
local _anon_func_6 = function(currentEntry) -- 1577
	if currentEntry ~= nil then -- 1577
		return currentEntry.returnToEditor -- 1577
	end -- 1577
	return nil -- 1577
end -- 1577
local _anon_func_7 = function(currentEntry) -- 1579
	if currentEntry ~= nil then -- 1579
		return currentEntry.runKind -- 1579
	end -- 1579
	return nil -- 1579
end -- 1579
local _anon_func_8 = function(currentEntry) -- 1593
	if currentEntry ~= nil then -- 1593
		return currentEntry.returnToEditor -- 1593
	end -- 1593
	return nil -- 1593
end -- 1593
local _anon_func_9 = function(currentEntry) -- 1593
	if currentEntry ~= nil then -- 1593
		return currentEntry.returnToWorkbench -- 1593
	end -- 1593
	return nil -- 1593
end -- 1593
local _anon_func_10 = function(allEntries, currentIndex) -- 1645
	if currentIndex > 1 then -- 1645
		return allEntries[currentIndex - 1] -- 1646
	else -- 1648
		return allEntries[#allEntries] -- 1648
	end -- 1645
end -- 1645
local _anon_func_11 = function(allEntries, currentIndex) -- 1652
	if currentIndex < #allEntries then -- 1652
		return allEntries[currentIndex + 1] -- 1653
	else -- 1655
		return allEntries[1] -- 1655
	end -- 1652
end -- 1652
local _anon_func_12 = function(allEntries) -- 1695
	local _val_0 = allEntries.urlHandlerState -- 1695
	return "other" == _val_0 or "error" == _val_0 -- 1695
end -- 1695
do -- 1550
	local returnPos = Vec2(10, 10) -- 1551
	local returnSize = Vec2(144, 32) -- 1552
	local dragStart = nil -- 1553
	local gamepadInputWindowFlags = { -- 1554
		"NoDecoration", -- 1554
		"NoSavedSettings", -- 1554
		"NoMove", -- 1554
		"NoScrollbar", -- 1554
		"NoScrollWithMouse", -- 1554
		"NoFocusOnAppearing", -- 1554
		"NoBringToFrontOnFocus" -- 1554
	} -- 1554
	local initFooter = true -- 1563
	local gamepadInputFocused = false -- 1564
	footerWindow = threadLoop(function() -- 1565
		local Begin = ImGui.Begin -- 1566
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1567
		local PushStyleColor, PushStyleVar = ImGui.PushStyleColor, ImGui.PushStyleVar -- 1568
		local SameLine, Separator = ImGui.SameLine, ImGui.Separator -- 1569
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1570
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1571
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1572
		if mobileMode then -- 1573
			return -- 1573
		end -- 1573
		local zh = useChinese -- 1574
		local nativeHome = allEntries.nativeHome -- 1575
		if nativeHome and (isInEntry or _anon_func_5(currentEntry)) then -- 1576
			return -- 1576
		end -- 1576
		if not allEntries.nativeHome and HttpServer.wsConnectionCount > 0 and not _anon_func_6(currentEntry) then -- 1577
			return -- 1577
		end -- 1577
		local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1578
		local externalProject = nativeHome and _anon_func_7(currentEntry) == "project" and not currentEntry.returnToEditor -- 1579
		if currentEntry and not currentEntry.returnToEditor then -- 1580
			if currentEntry.stopRequested or (not externalProject and ctrl and Keyboard:isKeyDown("Q")) then -- 1581
				stop() -- 1582
				return -- 1583
			end -- 1581
			if ctrl and Keyboard:isKeyDown("Z") then -- 1584
				reloadCurrentEntry() -- 1585
				return -- 1586
			end -- 1584
		end -- 1580
		if externalProject and ctrl then -- 1587
			if Keyboard:isKeyDown("/") then -- 1588
				currentEntry.debugFooter = not currentEntry.debugFooter -- 1589
			end -- 1588
			if Keyboard:isKeyDown(",") or Keyboard:isKeyDown(".") then -- 1590
				currentEntry.debugFooter = true -- 1591
			end -- 1590
		end -- 1587
		if externalProject and not currentEntry.returnToWorkbench and not currentEntry.debugFooter then -- 1592
			return -- 1592
		end -- 1592
		if _anon_func_8(currentEntry) or _anon_func_9(currentEntry) then -- 1593
			local width, height -- 1594
			do -- 1594
				local _obj_0 = App.visualSize -- 1594
				width, height = _obj_0.width, _obj_0.height -- 1594
			end -- 1594
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1595
			return PushStyleVar("WindowPadding", Vec2.zero, function() -- 1596
				SetNextWindowBgAlpha(0) -- 1597
				SetNextWindowPos(returnPos, "Always") -- 1598
				SetNextWindowSize(returnSize, "Always") -- 1599
				return Begin("##ReturnToEditor", windowFlags, function() -- 1600
					local label -- 1601
					if currentEntry.returnToWorkbench then -- 1601
						label = zh and "返回工作台" or "Back to home" -- 1602
					else -- 1604
						label = zh and "返回编辑器" or "Back to editor" -- 1604
					end -- 1601
					local clicked = Button(label, returnSize) -- 1605
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1606
						dragStart = dragStart or returnPos -- 1607
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1608
					elseif dragStart then -- 1609
						dragStart = nil -- 1610
					elseif clicked then -- 1611
						if currentEntry.returnToWorkbench then -- 1612
							return stop() -- 1613
						elseif App.webIDEEnabled then -- 1614
							return emit("AppWebView", "/ide/show", true) -- 1615
						end -- 1612
					end -- 1606
				end) -- 1600
			end) -- 1596
		end -- 1593
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1616
			if App.platform == "Emscripten" then -- 1617
				stop() -- 1619
			else -- 1621
				shutdownEngine() -- 1621
			end -- 1617
		end -- 1616
		do -- 1622
			if ctrl and Keyboard:isKeyDown(",") then -- 1623
				if showFooter then -- 1624
					showStats = not showStats -- 1624
				else -- 1624
					showStats = true -- 1624
				end -- 1624
				showFooter = true -- 1625
				config.showFooter = showFooter -- 1626
				config.showStats = showStats -- 1627
			end -- 1623
			if ctrl and Keyboard:isKeyDown(".") then -- 1628
				if showFooter then -- 1629
					showConsole = not showConsole -- 1629
				else -- 1629
					showConsole = true -- 1629
				end -- 1629
				showFooter = true -- 1630
				config.showFooter = showFooter -- 1631
				config.showConsole = showConsole -- 1632
			end -- 1628
			if not externalProject and ctrl and Keyboard:isKeyDown("/") then -- 1633
				showFooter = not showFooter -- 1634
				config.showFooter = showFooter -- 1635
			end -- 1633
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1636
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1637
			local currentIndex = nil -- 1638
			for i, entry in ipairs(allEntries) do -- 1639
				if currentEntry == entry then -- 1640
					currentIndex = i -- 1641
				end -- 1640
			end -- 1639
			if left then -- 1642
				allClear() -- 1643
				if currentIndex == nil then -- 1644
					currentIndex = #allEntries + 1 -- 1644
				end -- 1644
				enterDemoEntry(_anon_func_10(allEntries, currentIndex)) -- 1645
			end -- 1642
			if right then -- 1649
				allClear() -- 1650
				if currentIndex == nil then -- 1651
					currentIndex = 0 -- 1651
				end -- 1651
				enterDemoEntry(_anon_func_11(allEntries, currentIndex)) -- 1652
			end -- 1649
		end -- 1622
		if not showEntry then -- 1656
			return -- 1656
		end -- 1656
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1658
			reloadDevEntry() -- 1662
		end -- 1658
		if initFooter then -- 1663
			initFooter = false -- 1664
		end -- 1663
		local width, height -- 1666
		do -- 1666
			local _obj_0 = App.visualSize -- 1666
			width, height = _obj_0.width, _obj_0.height -- 1666
		end -- 1666
		if isInEntry then -- 1667
			gamepadInputFocused = false -- 1668
		else -- 1670
			SetNextWindowBgAlpha(0.0) -- 1670
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1671
			SetNextWindowPos(Vec2.zero, "Always") -- 1672
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1673
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1674
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1675
						if not gamepadInputFocused then -- 1676
							SetWindowFocus("DoraGamepadInput") -- 1677
							gamepadInputFocused = true -- 1678
						end -- 1676
					end) -- 1675
				end) -- 1674
			end) -- 1673
		end -- 1667
		if isInEntry or showFooter or externalProject then -- 1680
			SetNextWindowSize(Vec2(width, 50)) -- 1681
			SetNextWindowPos(Vec2(0, height - 50)) -- 1682
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1683
				return PushStyleVar("WindowRounding", 0, function() -- 1684
					return Begin("Footer", windowFlags, function() -- 1685
						Separator() -- 1686
						if iconTex then -- 1687
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1688
								showStats = not showStats -- 1689
								config.showStats = showStats -- 1690
							end -- 1688
							SameLine() -- 1691
						end -- 1687
						if Button(">_", Vec2(30, 30)) then -- 1692
							showConsole = not showConsole -- 1693
							config.showConsole = showConsole -- 1694
						end -- 1692
						if App.platform == "Windows" and _anon_func_12(allEntries) then -- 1695
							SameLine() -- 1696
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1697
								emit("AppURLHandler", "register") -- 1698
							end -- 1697
						end -- 1695
						if isInEntry and updateState.available then -- 1699
							SameLine() -- 1700
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1701
								allClear() -- 1702
								enterDemoEntry({ -- 1704
									entryName = "SelfUpdater", -- 1704
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1705
								}) -- 1703
							end -- 1701
						end -- 1699
						if not isInEntry then -- 1706
							SameLine() -- 1707
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1708
							local currentIndex = nil -- 1709
							for i, entry in ipairs(allEntries) do -- 1710
								if currentEntry == entry then -- 1711
									currentIndex = i -- 1712
								end -- 1711
							end -- 1710
							if currentIndex then -- 1713
								if currentIndex > 1 then -- 1714
									SameLine() -- 1715
									if Button("<<", Vec2(30, 30)) then -- 1716
										allClear() -- 1717
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1718
									end -- 1716
								end -- 1714
								if currentIndex < #allEntries then -- 1719
									SameLine() -- 1720
									if Button(">>", Vec2(30, 30)) then -- 1721
										allClear() -- 1722
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1723
									end -- 1721
								end -- 1719
							end -- 1713
							SameLine() -- 1724
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1725
								reloadCurrentEntry() -- 1726
							end -- 1725
							if back then -- 1727
								allClear() -- 1728
								isInEntry = true -- 1729
								currentEntry = nil -- 1730
							end -- 1727
						end -- 1706
					end) -- 1685
				end) -- 1684
			end) -- 1683
		end -- 1680
		if isInEntry then -- 1732
			local showURL = true -- 1733
			local webIDEWidth -- 1734
			do -- 1734
				local base -- 1735
				if updateState.available then -- 1735
					base = 460 -- 1735
				else -- 1735
					base = 360 -- 1735
				end -- 1735
				local extra = 35 -- 1736
				webIDEWidth = base + extra -- 1737
			end -- 1734
			if width < webIDEWidth then -- 1738
				showURL = false -- 1738
			end -- 1738
			SetNextWindowBgAlpha(0.0) -- 1739
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1740
			Begin("Web IDE", displayWindowFlags, function() -- 1741
				return allEntries.drawWebAccess(zh, showURL) -- 1742
			end) -- 1741
		end -- 1732
		if not (isInEntry or externalProject) then -- 1743
			SetNextWindowSize(Vec2(50, 50)) -- 1744
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1745
			PushStyleColor("WindowBg", transparant, function() -- 1746
				return Begin("Show", displayWindowFlags, function() -- 1746
					if width >= 370 then -- 1747
						local changed -- 1748
						changed, showFooter = Checkbox("##dev", showFooter) -- 1748
						if changed then -- 1748
							config.showFooter = showFooter -- 1749
						end -- 1748
					end -- 1747
				end) -- 1746
			end) -- 1746
		end -- 1743
		if isInEntry or showFooter or externalProject then -- 1751
			if showStats then -- 1752
				PushStyleVar("WindowRounding", 0, function() -- 1753
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1754
					SetNextWindowSize(Vec2(0, height - 50)) -- 1755
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1756
					config.showStats = showStats -- 1757
				end) -- 1753
			end -- 1752
			if showConsole then -- 1758
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1759
				return PushStyleVar("WindowRounding", 6, function() -- 1760
					return ShowConsole() -- 1761
				end) -- 1760
			end -- 1758
		end -- 1751
	end) -- 1565
end -- 1550
do -- 1764
	local MaxWidth <const> = 960 -- 1765
	local checkIdle -- 1770
	if (function() -- 1770
		local _val_0 = App.platform -- 1770
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1770
	end)() then -- 1770
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1771
		checkIdle = function() -- 1772
			local now = App.runningTime -- 1773
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1774
			local pending = AuthSession.getPending() -- 1775
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1776
				lastInput = now -- 1780
			end -- 1776
			lastPos, lastScroll = pos, scroll -- 1781
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1782
				return emit("AppWebIDEIdle") -- 1783
			end -- 1782
		end -- 1772
	end -- 1770
	local toolOpen = false -- 1785
	local filterText = nil -- 1786
	allEntries.anyEntryMatched = false -- 1787
	allEntries.match = function(name) -- 1788
		local res = not filterText or name:lower():match(filterText) -- 1789
		if res then -- 1790
			allEntries.anyEntryMatched = true -- 1790
		end -- 1790
		return res -- 1791
	end -- 1788
	allEntries.thinSep = function() -- 1793
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1793
			return ImGui.SeparatorText("") -- 1793
		end) -- 1793
	end -- 1793
	entryWindow = threadLoop(function() -- 1795
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1796
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1797
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1798
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1799
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1800
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1801
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1802
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1803
		local connected = syncWebIDEControl() -- 1804
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1806
			if not allEntries.pendingPackagePath then -- 1807
				local path = App:takeReceivedFile() -- 1808
				if path ~= "" then -- 1809
					allEntries.pendingPackagePath = path -- 1809
				end -- 1809
			end -- 1807
			if allEntries.pendingPackagePath then -- 1810
				allEntries.mobileControl.pendingUIMode = true -- 1810
			end -- 1810
		end -- 1806
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1812
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1813
			allEntries.mobileControl.pendingUIMode = nil -- 1814
			applyUIMode(nextMode) -- 1815
		end -- 1812
		if mobileMode and not connected then -- 1816
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1817
				local _list_0 = getMobileFeedEntries() -- 1818
				for _index_0 = 1, #_list_0 do -- 1818
					local entry = _list_0[_index_0] -- 1818
					if entry.fileName == allEntries.importFocusedFile then -- 1819
						feedHost:emit("RestoreFeedEntry", entry) -- 1820
						allEntries.importReveal = false -- 1821
						break -- 1822
					end -- 1819
				end -- 1818
			end -- 1817
			if isInEntry and not feedHost then -- 1823
				applyUIMode(true) -- 1823
			end -- 1823
			return -- 1824
		end -- 1816
		if App.fpsLimited ~= config.fpsLimited then -- 1825
			config.fpsLimited = App.fpsLimited -- 1826
		end -- 1825
		if App.targetFPS ~= config.targetFPS then -- 1827
			config.targetFPS = App.targetFPS -- 1828
		end -- 1827
		if View.vsync ~= config.vsync then -- 1829
			config.vsync = View.vsync -- 1830
		end -- 1829
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1831
			config.fixedFPS = Director.scheduler.fixedFPS -- 1832
		end -- 1831
		if Director.profilerSending ~= config.webProfiler then -- 1833
			config.webProfiler = Director.profilerSending -- 1834
		end -- 1833
		if urlClicked then -- 1835
			local _, result = coroutine.resume(urlClicked) -- 1836
			if result then -- 1837
				coroutine.close(urlClicked) -- 1838
				urlClicked = nil -- 1839
			end -- 1837
		end -- 1835
		if not isInEntry then -- 1840
			return -- 1840
		end -- 1840
		if allEntries.nativeHome then -- 1841
			if App.webIDEEnabled and oldRequire("Dev.ImportIDE").getNativeState() == "visible" then -- 1842
				return -- 1842
			end -- 1842
			local page = allEntries.homePage -- 1843
			allEntries.homePage = nil -- 1844
			allEntries.workbench(gamesInDev, doraTools, webStatus, page) -- 1845
			return -- 1846
		end -- 1841
		local zh = useChinese -- 1847
		local themeColor = App.themeColor -- 1848
		if connected then -- 1849
			if checkIdle then -- 1850
				emit("AppWebIDEIdle") -- 1850
			end -- 1850
			local width, height -- 1851
			do -- 1851
				local _obj_0 = App.visualSize -- 1851
				width, height = _obj_0.width, _obj_0.height -- 1851
			end -- 1851
			SetNextWindowBgAlpha(0.5) -- 1852
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1853
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1854
				Separator() -- 1855
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1856
				if iconTex then -- 1857
					Image(icon, Vec2(24, 24)) -- 1858
					SameLine() -- 1859
				end -- 1857
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1860
				TextColored(descColor, slogon) -- 1861
				return Separator() -- 1862
			end) -- 1854
			return -- 1863
		end -- 1849
		if not showEntry then -- 1864
			return -- 1864
		end -- 1864
		local fullWidth, height -- 1865
		do -- 1865
			local _obj_0 = App.visualSize -- 1865
			fullWidth, height = _obj_0.width, _obj_0.height -- 1865
		end -- 1865
		local width = math.min(MaxWidth, fullWidth) -- 1866
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1867
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1868
		SetNextWindowPos(Vec2.zero) -- 1869
		SetNextWindowBgAlpha(0) -- 1870
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1871
		do -- 1872
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1873
				return Begin("Dora Dev", windowFlags, function() -- 1874
					Dummy(Vec2(fullWidth - 20, 0)) -- 1875
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1876
					SameLine() -- 1877
					if Button(zh and "Go 模式" or "Go Mode") then -- 1878
						setUIMode("mobile") -- 1879
					end -- 1878
					if fullWidth >= 540 then -- 1880
						SameLine() -- 1881
						Dummy(Vec2(fullWidth - 540, 0)) -- 1882
						SameLine() -- 1883
						SetNextItemWidth(zh and -95 or -140) -- 1884
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1885
							"AutoSelectAll" -- 1885
						}) then -- 1885
							config.filter = filterBuf.text -- 1886
							allEntries.importFocusedFile = nil -- 1887
							allEntries.importReveal = false -- 1888
						end -- 1885
						SameLine() -- 1889
						if Button(zh and '下载' or 'Download') then -- 1890
							ImGui.OpenPopup("project-download") -- 1890
						end -- 1890
						ImGui.BeginPopup("project-download", function() -- 1891
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1892
								emit("RepositoryImport", nil) -- 1893
							end -- 1892
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1894
								allClear() -- 1895
								return enterDemoEntry({ -- 1897
									entryName = "ResourceDownloader", -- 1897
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1898
								}) -- 1896
							end -- 1894
						end) -- 1891
					end -- 1880
					return Separator() -- 1899
				end) -- 1874
			end) -- 1873
		end -- 1872
		allEntries.anyEntryMatched = false -- 1901
		SetNextWindowPos(Vec2(0, 50)) -- 1902
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1903
		local scrollbarSize <const> = 25 -- 1905
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1906
		do -- 1907
			return PushStyleColor("WindowBg", transparant, function() -- 1908
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1909
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1910
						return PushStyleVar("Alpha", 1, function() -- 1911
							return Begin("Content", windowFlags, function() -- 1912
								local DemoViewWidth <const> = 220 -- 1913
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1914
								if filterText then -- 1915
									filterText = filterText:lower() -- 1915
								end -- 1915
								if App.platform == "Emscripten" then -- 1916
									Dora.globals.webProjects.draw(zh, themeColor) -- 1917
									allEntries.anyEntryMatched = true -- 1918
								end -- 1916
								if #gamesInDev > 0 then -- 1919
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1920
									Columns(columns, false) -- 1921
									local realViewWidth = GetColumnWidth() - 50 -- 1922
									for _index_0 = 1, #gamesInDev do -- 1923
										local game = gamesInDev[_index_0] -- 1923
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1924
										local displayName = getEntryTitle(game) -- 1932
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1933
											allEntries.anyEntryMatched = true -- 1934
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1935
											SameLine() -- 1936
											if allEntries.importFocusedFile == fileName then -- 1937
												PushStyleColor("Text", themeColor, function() -- 1938
													return TextWrapped(displayName) -- 1938
												end) -- 1938
											else -- 1940
												TextWrapped(displayName) -- 1940
											end -- 1937
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1941
												ImGui.SetScrollHereY(0.5) -- 1942
												allEntries.importReveal = false -- 1943
											end -- 1941
											if columns > 1 then -- 1944
												if bannerFile and bannerTex then -- 1945
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1946
													local displayWidth <const> = realViewWidth -- 1947
													texHeight = displayWidth * texHeight / texWidth -- 1948
													texWidth = displayWidth -- 1949
													Dummy(Vec2.zero) -- 1950
													SameLine() -- 1951
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1952
												end -- 1945
											else -- 1954
												if bannerFile and bannerTex then -- 1954
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1955
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1956
													local sizing = 0.8 -- 1957
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1958
													texWidth = displayWidth * sizing -- 1959
													if texWidth > 500 then -- 1960
														sizing = 0.6 -- 1961
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1962
														texWidth = displayWidth * sizing -- 1963
													end -- 1960
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1964
													Dummy(Vec2(padding, 0)) -- 1965
													SameLine() -- 1966
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1967
												end -- 1954
											end -- 1944
											if game.needsBuild then -- 1968
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1969
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1970
												enterDemoEntry(game) -- 1971
											end -- 1968
											if #tests == 0 and #examples == 0 then -- 1972
												allEntries.thinSep() -- 1973
											end -- 1972
											NextColumn() -- 1974
										end -- 1933
										local showSep = false -- 1975
										if #examples > 0 then -- 1976
											local showExample = false -- 1977
											for _index_1 = 1, #examples do -- 1978
												local _des_0 = examples[_index_1] -- 1978
												local entryName = _des_0.entryName -- 1978
												if allEntries.match(entryName) then -- 1979
													showExample = true -- 1979
													break -- 1979
												end -- 1979
											end -- 1978
											if showExample then -- 1980
												showSep = true -- 1981
												Columns(1, false) -- 1982
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1983
												SameLine() -- 1984
												local opened -- 1985
												if (filterText ~= nil) then -- 1985
													opened = showExample -- 1985
												else -- 1985
													opened = false -- 1985
												end -- 1985
												if game.exampleOpen == nil then -- 1986
													game.exampleOpen = opened -- 1986
												end -- 1986
												SetNextItemOpen(game.exampleOpen) -- 1987
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1988
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1989
														Columns(maxColumns, false) -- 1990
														for _index_1 = 1, #examples do -- 1991
															local example = examples[_index_1] -- 1991
															local entryName = example.entryName -- 1992
															if not allEntries.match(entryName) then -- 1993
																goto _continue_0 -- 1993
															end -- 1993
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1994
																if Button(entryName, Vec2(-1, 40)) then -- 1995
																	enterDemoEntry(example) -- 1996
																end -- 1995
																return NextColumn() -- 1997
															end) -- 1994
															opened = true -- 1998
															::_continue_0:: -- 1992
														end -- 1991
													end) -- 1989
												end) -- 1988
												game.exampleOpen = opened -- 1999
											end -- 1980
										end -- 1976
										if #tests > 0 then -- 2000
											local showTest = false -- 2001
											for _index_1 = 1, #tests do -- 2002
												local _des_0 = tests[_index_1] -- 2002
												local entryName = _des_0.entryName -- 2002
												if allEntries.match(entryName) then -- 2003
													showTest = true -- 2003
													break -- 2003
												end -- 2003
											end -- 2002
											if showTest then -- 2004
												showSep = true -- 2005
												Columns(1, false) -- 2006
												TextColored(themeColor, zh and "测试：" or "Test:") -- 2007
												SameLine() -- 2008
												local opened -- 2009
												if (filterText ~= nil) then -- 2009
													opened = showTest -- 2009
												else -- 2009
													opened = false -- 2009
												end -- 2009
												if game.testOpen == nil then -- 2010
													game.testOpen = opened -- 2010
												end -- 2010
												SetNextItemOpen(game.testOpen) -- 2011
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 2012
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 2013
														Columns(maxColumns, false) -- 2014
														for _index_1 = 1, #tests do -- 2015
															local test = tests[_index_1] -- 2015
															local entryName = test.entryName -- 2016
															if not allEntries.match(entryName) then -- 2017
																goto _continue_0 -- 2017
															end -- 2017
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 2018
																if Button(entryName, Vec2(-1, 40)) then -- 2019
																	enterDemoEntry(test) -- 2020
																end -- 2019
																return NextColumn() -- 2021
															end) -- 2018
															opened = true -- 2022
															::_continue_0:: -- 2016
														end -- 2015
													end) -- 2013
												end) -- 2012
												game.testOpen = opened -- 2023
											end -- 2004
										end -- 2000
										if showSep then -- 2024
											Columns(1, false) -- 2025
											allEntries.thinSep() -- 2026
											Columns(columns, false) -- 2027
										end -- 2024
									end -- 1923
								end -- 1919
								if #doraTools > 0 then -- 2028
									local showTool = false -- 2029
									for _index_0 = 1, #doraTools do -- 2030
										local tool = doraTools[_index_0] -- 2030
										local displayName = getEntryTitle(tool) -- 2031
										if allEntries.match(displayName) then -- 2032
											showTool = true -- 2032
											break -- 2032
										end -- 2032
									end -- 2030
									if not showTool then -- 2033
										goto endEntry -- 2033
									end -- 2033
									Columns(1, false) -- 2034
									TextColored(themeColor, "Dora SSR:") -- 2035
									SameLine() -- 2036
									Text(zh and "开发支持" or "Development Support") -- 2037
									Separator() -- 2038
									if #doraTools > 0 then -- 2039
										local opened -- 2040
										if (filterText ~= nil) then -- 2040
											opened = showTool -- 2040
										else -- 2040
											opened = false -- 2040
										end -- 2040
										SetNextItemOpen(toolOpen) -- 2041
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 2042
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 2043
												Columns(maxColumns, false) -- 2044
												for _index_0 = 1, #doraTools do -- 2045
													local tool = doraTools[_index_0] -- 2045
													local displayName = getEntryTitle(tool) -- 2046
													if not allEntries.match(displayName) then -- 2047
														goto _continue_0 -- 2047
													end -- 2047
													if Button(displayName, Vec2(-1, 40)) then -- 2048
														enterDemoEntry(tool) -- 2049
													end -- 2048
													NextColumn() -- 2050
													::_continue_0:: -- 2046
												end -- 2045
												Columns(1, false) -- 2051
												opened = true -- 2052
											end) -- 2043
										end) -- 2042
										toolOpen = opened -- 2053
									end -- 2039
								end -- 2028
								::endEntry:: -- 2054
								if not allEntries.anyEntryMatched then -- 2055
									SetNextWindowBgAlpha(0) -- 2056
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 2057
									Begin("Entries Not Found", displayWindowFlags, function() -- 2058
										Separator() -- 2059
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 2060
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 2061
										return Separator() -- 2062
									end) -- 2058
								end -- 2055
								Columns(1, false) -- 2063
								Dummy(Vec2(100, 80)) -- 2064
								ScrollWhenDraggingOnVoid() -- 2065
								if checkIdle then -- 2066
									return checkIdle() -- 2066
								end -- 2066
							end) -- 1912
						end) -- 1911
					end) -- 1910
				end) -- 1909
			end) -- 1908
		end -- 1907
	end) -- 1795
end -- 1764
if not (App.platform == "Emscripten") then -- 2071
	local sceneModuleCache = moduleCache -- 2072
	moduleCache = { } -- 2073
	webStatus = oldRequire("Script.Dev.WebServer") -- 2074
	moduleCache = sceneModuleCache -- 2075
end -- 2071
local _anon_func_13 = function(saved) -- 2098
	local _val_0 = saved.kind -- 2098
	return "local" == _val_0 or "discover" == _val_0 -- 2098
end -- 2098
local _anon_func_14 = function(saved) -- 2102
	local _val_0 = saved.activeTab -- 2102
	return "local" == _val_0 or "discover" == _val_0 -- 2102
end -- 2102
local _anon_func_15 = function(webStatus) -- 2283
	if webStatus ~= nil then -- 2283
		return webStatus.url -- 2283
	end -- 2283
	return nil -- 2283
end -- 2283
startMobileUI = function() -- 2077
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 2078
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 2079
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 2080
	local getMobileFeedResources -- 2081
	do -- 2081
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 2081
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 2081
	end -- 2081
	local loadCachedCatalog -- 2082
	do -- 2082
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 2082
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 2082
	end -- 2082
	local getResourceInstallPath, getInstalledCatalogResource -- 2083
	do -- 2083
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 2083
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 2083
	end -- 2083
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 2084
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 2085
	local feedOptions = nil -- 2086
	local mobileLaunchErrors = { } -- 2087
	local withMobileLaunchErrors -- 2088
	withMobileLaunchErrors = function(items) -- 2088
		for _index_0 = 1, #items do -- 2089
			local item = items[_index_0] -- 2089
			item.launchError = mobileLaunchErrors[item.id] -- 2090
		end -- 2089
		return items -- 2091
	end -- 2088
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 2092
	local loadRememberedMobileFeedState -- 2093
	loadRememberedMobileFeedState = function() -- 2093
		local raw = rememberedMobileFeedData -- 2094
		if not (type(raw) == "string" and raw ~= "") then -- 2095
			return -- 2095
		end -- 2095
		local ok, saved = pcall(json.decode, raw) -- 2096
		if not (ok and type(saved) == "table") then -- 2097
			return -- 2097
		end -- 2097
		if type(saved.id) == "string" and _anon_func_13(saved) then -- 2098
			local state = { -- 2099
				activeTab = saved.kind -- 2099
			} -- 2099
			state[saved.kind] = saved -- 2100
			return state -- 2101
		end -- 2098
		local state = { -- 2102
			activeTab = _anon_func_14(saved) and saved.activeTab or "local" -- 2102
		} -- 2102
		local _list_0 = { -- 2103
			"local", -- 2103
			"discover" -- 2103
		} -- 2103
		for _index_0 = 1, #_list_0 do -- 2103
			local kind = _list_0[_index_0] -- 2103
			local entry = saved[kind] -- 2104
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 2105
				state[kind] = entry -- 2105
			end -- 2105
		end -- 2103
		return state -- 2106
	end -- 2093
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 2107
		activeTab = "local" -- 2107
	} -- 2107
	local rememberMobileFeedEntry -- 2108
	rememberMobileFeedEntry = function(entry) -- 2108
		rememberedMobileFeedState.activeTab = entry.kind -- 2109
		rememberedMobileFeedState[entry.kind] = { -- 2111
			id = entry.id, -- 2111
			kind = entry.kind, -- 2112
			workDir = entry.workDir, -- 2113
			fileName = entry.fileName -- 2114
		} -- 2110
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 2116
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 2117
		local data = rememberedMobileFeedData -- 2118
		return thread(function() -- 2119
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 2119
				{ -- 2119
					data -- 2119
				} -- 2119
			}) -- 2119
		end) -- 2119
	end -- 2108
	local restartMobileFeed -- 2120
	restartMobileFeed = function(entry) -- 2120
		if feedHost then -- 2121
			feedHost:removeFromParent(true) -- 2121
		end -- 2121
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 2122
		local initialEntries = { } -- 2123
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 2124
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 2125
		feedOptions.initialEntries = initialEntries -- 2126
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 2127
	end -- 2120
	local startMobilePlay -- 2128
	startMobilePlay = function(entry, resumeRemix) -- 2128
		if resumeRemix == nil then -- 2128
			resumeRemix = false -- 2128
		end -- 2128
		if HttpServer.wsConnectionCount > 0 then -- 2129
			return -- 2129
		end -- 2129
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 2130
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 2131
			if resumeRemix and remixHost and remixHost.parent then -- 2132
				remixHost.visible = true -- 2133
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2134
			else -- 2136
				restartMobileFeed(entry) -- 2136
			end -- 2132
			return -- 2137
		end -- 2130
		local originFeed = feedHost -- 2138
		local originRemix = resumeRemix and remixHost or nil -- 2139
		if originRemix then -- 2140
			originRemix.visible = false -- 2141
		else -- 2143
			if remixHost then -- 2143
				remixHost:removeFromParent(true) -- 2143
			end -- 2143
			remixHost = nil -- 2144
		end -- 2140
		mobileLaunchErrors[entry.id] = nil -- 2145
		entry.launchError = nil -- 2146
		local playActive = true -- 2147
		local playHost = nil -- 2148
		local restoreMobileFeed -- 2149
		restoreMobileFeed = function() -- 2149
			if not playActive then -- 2150
				return -- 2150
			end -- 2150
			playActive = false -- 2151
			if playHost and playHost.parent then -- 2153
				playHost:removeFromParent(true) -- 2153
			end -- 2153
			playHost = nil -- 2154
			if not isInEntry then -- 2155
				allClear() -- 2155
			end -- 2155
			isInEntry = true -- 2156
			currentEntry = nil -- 2157
			if originRemix and originRemix.parent and mobileMode then -- 2158
				originRemix.visible = true -- 2159
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2160
			else -- 2162
				return restartMobileFeed(entry) -- 2162
			end -- 2158
		end -- 2149
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2164
			onExit = function() -- 2164
				return restoreMobileFeed() -- 2164
			end, -- 2164
			onRuntimeError = function() -- 2165
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2166
				return restoreMobileFeed() -- 2167
			end -- 2165
		})) -- 2163
		return thread(function() -- 2169
			local launchEntry -- 2173
			if entry.projectKind then -- 2173
				launchEntry = { -- 2174
					fileName = entry.fileName, -- 2174
					workDir = entry.launchDir, -- 2174
					projectKind = entry.projectKind, -- 2174
					needsBuild = entry.needsBuild -- 2174
				} -- 2174
			else -- 2176
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2176
			end -- 2173
			local runId = allEntries.runId + 1 -- 2177
			local success, err = enterEntryAsync(launchEntry) -- 2178
			if not playActive then -- 2179
				return -- 2179
			end -- 2179
			if success and not err then -- 2180
				local transition = oldRequire("Script.Dev.RunTransition") -- 2181
				success, err = transition.waitForFrameAsync({ -- 2182
					getCurrentEntryStatus = getCurrentEntryStatus -- 2182
				}, runId) -- 2182
			end -- 2180
			if not playActive then -- 2183
				return -- 2183
			end -- 2183
			if success and not err then -- 2184
				if originFeed and originFeed.parent then -- 2185
					originFeed.visible = false -- 2185
				end -- 2185
				return -- 2186
			end -- 2184
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2187
			return restoreMobileFeed() -- 2188
		end) -- 2169
	end -- 2128
	feedOptions = { -- 2190
		takeReceivedFile = function() -- 2190
			if allEntries.pendingPackagePath then -- 2191
				local path = allEntries.pendingPackagePath -- 2192
				allEntries.pendingPackagePath = nil -- 2193
				return path -- 2194
			end -- 2191
			return App:takeReceivedFile() -- 2195
		end, -- 2190
		onSwitchMode = function() -- 2196
			if HttpServer.wsConnectionCount == 0 then -- 2196
				allEntries.mobileControl.pendingUIMode = false -- 2196
			end -- 2196
		end, -- 2196
		onShutdown = shutdownEngine, -- 2197
		deleteProject = function(entry) -- 2198
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2199
				return false -- 2199
			end -- 2199
			return allEntries.trashProject(entry.workDir, entry.fileName) -- 2200
		end, -- 2198
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2201
		getLocalEntries = function(importedProjectPath) -- 2202
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2203
			feedOptions.dirtyProjectPath = nil -- 2204
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2205
			local cached = loadCachedCatalog() -- 2206
			if cached.success and cached.snapshot then -- 2207
				for _index_0 = 1, #items do -- 2208
					local entry = items[_index_0] -- 2208
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2209
					if resource then -- 2210
						entry.resource = resource -- 2211
						entry.catalogCommit = cached.snapshot.commit -- 2212
					end -- 2210
				end -- 2208
			end -- 2207
			return items -- 2213
		end, -- 2202
		syncDiscover = function(onProgress, onDone, force) -- 2214
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2214
		end, -- 2214
		getDiscoverEntries = function() -- 2215
			local cached = loadCachedCatalog() -- 2216
			if not (cached.success and cached.snapshot) then -- 2217
				return { } -- 2217
			end -- 2217
			local items = { } -- 2218
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2219
			for _index_0 = 1, #_list_0 do -- 2219
				local resource = _list_0[_index_0] -- 2219
				local installed = lifecycle.isMobileResourceReady(resource) -- 2220
				local installPath = getResourceInstallPath(resource.id) -- 2221
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2222
				items[#items + 1] = { -- 2224
					id = resource.id, -- 2224
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2225
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2226
					kind = "discover", -- 2227
					bannerFile = resource.bannerPath, -- 2228
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2229
					sourceUrl = resource.versions[1].sources[1].url, -- 2230
					workDir = installed and installPath or nil, -- 2231
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2232
					installed = installed, -- 2233
					importOnly = importOnly, -- 2234
					resource = resource, -- 2235
					catalogCommit = cached.snapshot.commit, -- 2236
					launchError = mobileLaunchErrors[resource.id] -- 2237
				} -- 2223
			end -- 2219
			return items -- 2239
		end, -- 2215
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2240
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2241
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2242
			end), repairIncomplete, isCanceled) -- 2241
		end, -- 2240
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2244
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2245
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2246
			end), isCanceled) -- 2245
		end, -- 2244
		createProject = function(name, language) -- 2248
			local result = projectCreate.createMobileProject(name, language) -- 2249
			if not result.success then -- 2250
				return result -- 2250
			end -- 2250
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2251
			for _index_0 = 1, #_list_0 do -- 2251
				local entry = _list_0[_index_0] -- 2251
				if entry.workDir == result.workDir then -- 2252
					return { -- 2253
						success = true, -- 2253
						entry = entry -- 2253
					} -- 2253
				end -- 2252
			end -- 2251
			return { -- 2254
				success = false, -- 2254
				error = "created-project-not-found" -- 2254
			} -- 2254
		end, -- 2248
		onPlay = function(entry) -- 2255
			return startMobilePlay(entry) -- 2255
		end, -- 2255
		onRemix = function(entry, createProject) -- 2256
			if HttpServer.wsConnectionCount > 0 then -- 2257
				return -- 2257
			end -- 2257
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2258
			local originFeed = feedHost -- 2259
			feedHost.visible = false -- 2260
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2262
				entry = entry, -- 2262
				createProject = createProject, -- 2263
				onProjectChanged = function(current) -- 2264
					feedOptions.dirtyProjectPath = current.workDir -- 2264
				end, -- 2264
				onBack = function() -- 2265
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2266
						if entry.workDir then -- 2267
							originFeed:emit("RestoreFeedEntry", entry) -- 2267
						end -- 2267
						originFeed.visible = true -- 2268
					end -- 2266
				end, -- 2265
				onPlay = function(current) -- 2269
					return startMobilePlay(current, true) -- 2269
				end -- 2269
			})) -- 2261
		end -- 2256
	} -- 2189
	if not (App.platform == "Emscripten") then -- 2272
		feedOptions.onOpenWebIDE = function() -- 2273
			if HttpServer.wsConnectionCount > 0 then -- 2274
				return -- 2274
			end -- 2274
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2275
			return trackMobileHost(panel.startMobileWebIDE({ -- 2277
				getState = function() -- 2277
					local code = getAuthCode() -- 2278
					local now = os.time() -- 2279
					local pending = AuthSession.getPending() -- 2280
					if pending and now >= pending.expiresAt then -- 2281
						pending = nil -- 2281
					end -- 2281
					return { -- 2283
						url = _anon_func_15(webStatus), -- 2283
						pin = code, -- 2284
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2285
						pending = pending -- 2286
					} -- 2282
				end, -- 2277
				approve = AuthSession.approvePending -- 2288
			})) -- 2276
		end -- 2273
	end -- 2272
	return restartMobileFeed() -- 2290
end -- 2077
if mobileMode then -- 2292
	applyUIMode(true) -- 2292
end -- 2292
return _module_0 -- 1
