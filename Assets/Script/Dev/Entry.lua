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
if windowsRenderer then -- 105
	if not ((function() -- 106
		local _val_0 = config.windowsRenderer -- 106
		return "auto" == _val_0 or "d3d12" == _val_0 or "opengl" == _val_0 -- 106
	end)()) then -- 106
		config.windowsRenderer = windowsRenderer() -- 107
	end -- 106
	if not ((function() -- 108
		local _val_0 = config.godotRenderingMethod -- 108
		return "auto" == _val_0 or "forward_plus" == _val_0 or "mobile" == _val_0 or "gl_compatibility" == _val_0 -- 108
	end)()) then -- 108
		config.godotRenderingMethod = "auto" -- 109
	end -- 108
	GodotNode.renderingMethod = config.godotRenderingMethod -- 110
end -- 105
oldRequire("Dev.ImportIDE") -- 113
if not (config.webIDEEnabled ~= nil) then -- 115
	config.webIDEEnabled = true -- 116
end -- 115
App.webIDEEnabled = config.webIDEEnabled -- 117
if not (config.writablePath ~= nil) then -- 119
	config.writablePath = Content.appPath -- 120
end -- 119
if not (config.webIDEConnected ~= nil) then -- 122
	config.webIDEConnected = false -- 123
end -- 122
if (config.fpsLimited ~= nil) then -- 125
	App.fpsLimited = config.fpsLimited -- 126
else -- 128
	config.fpsLimited = App.fpsLimited -- 128
end -- 125
if (config.targetFPS ~= nil) then -- 130
	App.targetFPS = math.floor(config.targetFPS) -- 131
else -- 133
	config.targetFPS = App.targetFPS -- 133
end -- 130
if (config.vsync ~= nil) then -- 135
	View.vsync = config.vsync -- 136
else -- 138
	config.vsync = View.vsync -- 138
end -- 135
if (config.fixedFPS ~= nil) then -- 140
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 141
else -- 143
	config.fixedFPS = Director.scheduler.fixedFPS -- 143
end -- 140
if not (config.showPreview ~= nil) then -- 145
	config.showPreview = true -- 146
end -- 145
if not (config.mobileFeed ~= nil) then -- 148
	local _val_0 = App.platform -- 149
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 149
end -- 148
if not (config.webIDETourCompleted ~= nil) then -- 151
	config.webIDETourCompleted = false -- 152
end -- 151
if not (config.webIDELeftTab ~= nil) then -- 154
	config.webIDELeftTab = "projects" -- 155
end -- 154
if not (config.webIDERecentProjects ~= nil) then -- 157
	config.webIDERecentProjects = "[]" -- 158
end -- 157
local showEntry = true -- 161
if isDesktop then -- 163
	if config.fullScreen then -- 164
		App.fullScreen = true -- 165
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 166
		local size = Size(config.winWidth, config.winHeight) -- 167
		if App.winSize ~= size then -- 168
			App.winSize = size -- 169
		end -- 168
		local winX, winY -- 170
		do -- 170
			local _obj_0 = App.winPosition -- 170
			winX, winY = _obj_0.x, _obj_0.y -- 170
		end -- 170
		if (config.winX ~= nil) then -- 171
			winX = config.winX -- 172
		else -- 174
			config.winX = -1 -- 174
		end -- 171
		if (config.winY ~= nil) then -- 175
			winY = config.winY -- 176
		else -- 178
			config.winY = -1 -- 178
		end -- 175
		App.winPosition = Vec2(winX, winY) -- 179
	end -- 164
	if (config.alwaysOnTop ~= nil) then -- 180
		App.alwaysOnTop = config.alwaysOnTop -- 181
	else -- 183
		config.alwaysOnTop = false -- 183
	end -- 180
	if (config.virtualGamepadEnabled ~= nil) then -- 184
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 185
	else -- 187
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 187
	end -- 184
end -- 163
if (config.themeColor ~= nil) then -- 189
	App.themeColor = Color(config.themeColor) -- 190
else -- 192
	config.themeColor = App.themeColor:toARGB() -- 192
end -- 189
if not (config.locale ~= nil) then -- 194
	config.locale = App.locale -- 195
end -- 194
local showStats = false -- 197
if (config.showStats ~= nil) then -- 198
	showStats = config.showStats -- 199
else -- 201
	config.showStats = showStats -- 201
end -- 198
local showConsole = false -- 203
if (config.showConsole ~= nil) then -- 204
	showConsole = config.showConsole -- 205
else -- 207
	config.showConsole = showConsole -- 207
end -- 204
local showFooter = true -- 209
if (config.showFooter ~= nil) then -- 210
	showFooter = config.showFooter -- 211
else -- 213
	config.showFooter = showFooter -- 213
end -- 210
local setFooterVisible -- 215
setFooterVisible = function(visible) -- 215
	if visible == nil then -- 215
		visible = true -- 215
	end -- 215
	showFooter = visible -- 216
	config.showFooter = showFooter -- 217
end -- 215
_module_0["setFooterVisible"] = setFooterVisible -- 215
local filterBuf = Buffer(20) -- 219
if (config.filter ~= nil) then -- 220
	filterBuf.text = config.filter -- 221
else -- 223
	config.filter = "" -- 223
end -- 220
local engineDev = false -- 225
if (config.engineDev ~= nil) then -- 226
	engineDev = config.engineDev -- 227
else -- 229
	config.engineDev = engineDev -- 229
end -- 226
if (config.webProfiler ~= nil) then -- 231
	Director.profilerSending = config.webProfiler -- 232
else -- 234
	config.webProfiler = true -- 234
	Director.profilerSending = true -- 235
end -- 231
if not (config.drawerWidth ~= nil) then -- 237
	config.drawerWidth = 200 -- 238
end -- 237
_module_0.getConfig = function() -- 240
	return config -- 240
end -- 240
_module_0.getEngineDev = function() -- 241
	if not App.debugging then -- 242
		return false -- 242
	end -- 242
	return config.engineDev -- 243
end -- 241
_module_0.connectWebIDE = function(embedded) -- 245
	if embedded == nil then -- 245
		embedded = false -- 245
	end -- 245
	if not config.webIDEConnected then -- 246
		config.webIDEConnected = true -- 247
		if not embedded and isDesktop then -- 248
			local ratio = App.winSize.width / App.visualSize.width -- 249
			App.winSize = Size(640 * ratio, 480 * ratio) -- 250
		end -- 248
	end -- 246
end -- 245
local updateState = nil -- 253
local checkForUpdates -- 254
do -- 254
	local updateSceneCache = moduleCache -- 255
	moduleCache = { } -- 256
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 257
	moduleCache = updateSceneCache -- 258
	updateState = updater.getState() -- 260
	if config.updateNotificationVersion ~= App.version then -- 261
		config.updateNotification = false -- 262
	end -- 261
	config.updateNotificationVersion = App.version -- 263
	updateState.available = config.updateNotification == true -- 264
	local publishUpdateState -- 265
	publishUpdateState = function(state) -- 265
		updateState = state -- 266
		config.updateNotification = state.available -- 267
		config.updateNotificationVersion = App.version -- 268
		config.ignoredUpdateVersion = state.ignoredVersion -- 269
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 270
			config.lastUpdateCheck = state.checkedAt -- 271
		end -- 270
	end -- 265
	updater.bindEntryState((function() -- 272
		return updateState -- 272
	end), publishUpdateState, config.ignoredUpdateVersion) -- 272
	checkForUpdates = function(manual, source) -- 273
		if manual == nil then -- 273
			manual = true -- 273
		end -- 273
		if source == nil then -- 273
			source = nil -- 273
		end -- 273
		if not manual then -- 274
			if App.platform == "Emscripten" then -- 275
				return false -- 275
			end -- 275
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 276
				return false -- 277
			end -- 276
		end -- 274
		return updater.checkForUpdates(source) -- 278
	end -- 273
end -- 254
_module_0.getUpdateState = function() -- 279
	return updateState -- 279
end -- 279
_module_0.checkForUpdates = checkForUpdates -- 280
thread(function() -- 281
	sleep(2) -- 282
	return checkForUpdates(false) -- 283
end) -- 281
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 285
do -- 285
	local _obj_0 = require("Utils") -- 285
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 285
end -- 285
local yueext = yue.options.extension -- 286
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 288
local building = false -- 290
local getAllFiles -- 292
getAllFiles = function(path, exts, recursive) -- 292
	if recursive == nil then -- 292
		recursive = true -- 292
	end -- 292
	local filters = Set(exts) -- 293
	local files -- 294
	if recursive then -- 294
		files = Content:getAllFiles(path) -- 295
	else -- 297
		files = Content:getFiles(path) -- 297
	end -- 294
	local _accum_0 = { } -- 298
	local _len_0 = 1 -- 298
	for _index_0 = 1, #files do -- 298
		local file = files[_index_0] -- 298
		if not filters[Path:getExt(file)] then -- 299
			goto _continue_0 -- 299
		end -- 299
		_accum_0[_len_0] = file -- 300
		_len_0 = _len_0 + 1 -- 299
		::_continue_0:: -- 299
	end -- 298
	return _accum_0 -- 298
end -- 292
_module_0["getAllFiles"] = getAllFiles -- 292
local getFileEntries -- 302
getFileEntries = function(path, recursive, excludeFiles) -- 302
	if recursive == nil then -- 302
		recursive = true -- 302
	end -- 302
	if excludeFiles == nil then -- 302
		excludeFiles = nil -- 302
	end -- 302
	local entries = { } -- 303
	local excludes -- 304
	if excludeFiles then -- 304
		excludes = Set(excludeFiles) -- 305
	end -- 304
	local _list_0 = getAllFiles(path, { -- 306
		"lua", -- 306
		"xml", -- 306
		yueext, -- 306
		"tl" -- 306
	}, recursive) -- 306
	for _index_0 = 1, #_list_0 do -- 306
		local file = _list_0[_index_0] -- 306
		local entryName = Path:getName(file) -- 307
		if excludes and excludes[entryName] then -- 308
			goto _continue_0 -- 309
		end -- 308
		local fileName = Path:replaceExt(file, "") -- 310
		fileName = Path(path, fileName) -- 311
		local entryAdded -- 312
		for _index_1 = 1, #entries do -- 312
			local _des_0 = entries[_index_1] -- 312
			local ename, efile = _des_0.entryName, _des_0.fileName -- 312
			if entryName == ename and efile == fileName then -- 313
				entryAdded = true -- 313
				break -- 313
			end -- 313
		end -- 312
		if entryAdded then -- 314
			goto _continue_0 -- 314
		end -- 314
		local entry = { -- 315
			entryName = entryName, -- 315
			fileName = fileName -- 315
		} -- 315
		entries[#entries + 1] = entry -- 316
		::_continue_0:: -- 307
	end -- 306
	table.sort(entries, function(a, b) -- 317
		return a.entryName < b.entryName -- 317
	end) -- 317
	return entries -- 318
end -- 302
local allEntries = { -- 320
	dirty = { }, -- 320
	hasDirty = false, -- 320
	runId = 0 -- 320
} -- 320
allEntries.projectEntry = function(root, project, noPreview) -- 322
	project = Director:findProjectEntry(root) or project -- 323
	local projectPath = root -- 324
	local fileName, workDir = project.file, project.root -- 325
	local repoFile = Path(projectPath, ".dora", "repo.json") -- 326
	local repo = nil -- 327
	if Content:exist(repoFile) then -- 328
		local str = Content:load(repoFile) -- 329
		if str then -- 329
			repo = json.decode(str) -- 330
		end -- 329
	end -- 328
	local entryName = Path:getName(root) -- 331
	local examples = { } -- 332
	local tests = { } -- 333
	local examplePath = Path(workDir, "Example") -- 334
	if Content:exist(examplePath) then -- 335
		local _list_0 = getFileEntries(examplePath) -- 336
		for _index_0 = 1, #_list_0 do -- 336
			local _des_0 = _list_0[_index_0] -- 336
			local name, ePath = _des_0.entryName, _des_0.fileName -- 336
			local entry = { -- 338
				entryName = name, -- 338
				fileName = Path(examplePath, ePath), -- 339
				workDir = workDir -- 340
			} -- 337
			examples[#examples + 1] = entry -- 342
		end -- 336
	end -- 335
	local testPath = Path(workDir, "Test") -- 343
	if Content:exist(testPath) then -- 344
		local _list_0 = getFileEntries(testPath) -- 345
		for _index_0 = 1, #_list_0 do -- 345
			local _des_0 = _list_0[_index_0] -- 345
			local name, tPath = _des_0.entryName, _des_0.fileName -- 345
			local entry = { -- 347
				entryName = name, -- 347
				fileName = Path(testPath, tPath), -- 348
				workDir = workDir -- 349
			} -- 346
			tests[#tests + 1] = entry -- 351
		end -- 345
	end -- 344
	local entry = { -- 352
		entryName = entryName, -- 352
		fileName = fileName, -- 352
		projectPath = projectPath, -- 352
		workDir = workDir, -- 352
		examples = examples, -- 352
		tests = tests, -- 352
		repo = repo, -- 352
		projectKind = project.kind, -- 352
		needsBuild = project.needsBuild -- 352
	} -- 352
	local bannerFile -- 353
	do -- 353
		local _val_0 -- 353
		repeat -- 353
			if noPreview then -- 354
				_val_0 = nil -- 354
				break -- 354
			end -- 354
			if not config.showPreview then -- 355
				_val_0 = nil -- 355
				break -- 355
			end -- 355
			local f = Path(projectPath, ".dora", "banner.jpg") -- 356
			if Content:exist(f) then -- 357
				_val_0 = f -- 357
				break -- 357
			end -- 357
			f = Path(projectPath, ".dora", "banner.png") -- 358
			if Content:exist(f) then -- 359
				_val_0 = f -- 359
				break -- 359
			end -- 359
			f = Path(projectPath, "Image", "banner.jpg") -- 360
			if Content:exist(f) then -- 361
				_val_0 = f -- 361
				break -- 361
			end -- 361
			f = Path(projectPath, "Image", "banner.png") -- 362
			if Content:exist(f) then -- 363
				_val_0 = f -- 363
				break -- 363
			end -- 363
			f = Path(Content.assetPath, "Image", "banner.jpg") -- 364
			if Content:exist(f) then -- 365
				_val_0 = f -- 365
				break -- 365
			end -- 365
		until true -- 353
		bannerFile = _val_0 -- 353
	end -- 353
	if bannerFile then -- 367
		entry.bannerFile = bannerFile -- 370
		thread(function() -- 371
			if Cache:loadAsync(bannerFile) then -- 372
				local bannerTex = Texture2D(bannerFile) -- 373
				if bannerTex then -- 373
					entry.bannerTex = bannerTex -- 374
				end -- 373
			end -- 372
		end) -- 371
	end -- 367
	return entry -- 375
end -- 322
allEntries.scanDir = function(path, dir, noPreview) -- 377
	if noPreview == nil then -- 377
		noPreview = false -- 377
	end -- 377
	if dir:match("^%.") or dir:lower() == "node_modules" then -- 378
		return { } -- 378
	end -- 378
	local root = Path(path, dir) -- 379
	do -- 380
		local project = Director:findProjectEntry(root, false, true) -- 380
		if project then -- 380
			return { -- 381
				allEntries.projectEntry(root, project, noPreview) -- 381
			} -- 381
		end -- 380
	end -- 380
	local dirs = Set({ }) -- 384
	local candidates = { } -- 385
	local _list_0 = Content:getAllFiles(root) -- 386
	for _index_0 = 1, #_list_0 do -- 386
		local file = _list_0[_index_0] -- 386
		local relative = Path:getPath(file) -- 387
		while relative ~= "" and not dirs[relative] do -- 388
			dirs[relative] = true -- 389
			if not relative:match("^%.") and not relative:match("[/\\]%.") and not ("/" .. tostring(relative:lower():gsub('\\', '/')) .. "/"):find("/node_modules/", 1, true) then -- 390
				candidates[#candidates + 1] = Path(root, relative) -- 391
			end -- 390
			relative = Path:getPath(relative) -- 392
		end -- 388
	end -- 386
	table.sort(candidates) -- 393
	local entries = { } -- 394
	for _index_0 = 1, #candidates do -- 395
		local candidate = candidates[_index_0] -- 395
		local insideProject -- 396
		for _index_1 = 1, #entries do -- 396
			local entry = entries[_index_1] -- 396
			local relative = Path:getRelative(candidate, entry.projectPath) -- 397
			local prefix = relative:sub(1, 3) -- 398
			if relative ~= "" and relative ~= ".." and prefix ~= "../" and prefix ~= "..\\" and not Content:isAbsolutePath(relative) then -- 399
				insideProject = true -- 399
				break -- 399
			end -- 399
		end -- 396
		if insideProject then -- 400
			goto _continue_0 -- 400
		end -- 400
		local project = Director:findProjectEntry(candidate, false, true) -- 401
		if project then -- 401
			entries[#entries + 1] = allEntries.projectEntry(candidate, project, noPreview) -- 402
		end -- 401
		::_continue_0:: -- 396
	end -- 395
	return entries -- 403
end -- 377
local getProjectEntries -- 405
getProjectEntries = function(path, noPreview) -- 405
	if noPreview == nil then -- 405
		noPreview = false -- 405
	end -- 405
	local entries = { } -- 406
	local _list_0 = Content:getDirs(path) -- 407
	for _index_0 = 1, #_list_0 do -- 407
		local dir = _list_0[_index_0] -- 407
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 408
		for _index_1 = 1, #_list_1 do -- 408
			local entry = _list_1[_index_1] -- 408
			entries[#entries + 1] = entry -- 409
		end -- 408
	end -- 407
	table.sort(entries, function(a, b) -- 410
		return a.entryName < b.entryName -- 410
	end) -- 410
	return entries -- 411
end -- 405
_module_0["getProjectEntries"] = getProjectEntries -- 405
local gamesInDev -- 413
local doraTools -- 414
local isToolEntry -- 416
isToolEntry = function(entry) -- 416
	do -- 417
		local _type_0 = type(entry) -- 417
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 417
		if _tab_0 then -- 417
			local categories -- 417
			do -- 417
				local _obj_0 = entry.repo -- 417
				local _type_1 = type(_obj_0) -- 417
				if "table" == _type_1 or "userdata" == _type_1 then -- 417
					categories = _obj_0.categories -- 417
				end -- 417
			end -- 417
			if categories ~= nil then -- 417
				for _index_0 = 1, #categories do -- 418
					local category = categories[_index_0] -- 418
					if "string" == type(category) and category:lower() == "tool" then -- 419
						return true -- 420
					end -- 419
				end -- 418
			end -- 417
		end -- 417
	end -- 417
	return false -- 416
end -- 416
local getEntryTitle -- 422
getEntryTitle = function(entry) -- 422
	local title -- 423
	do -- 423
		local repo = entry.repo -- 423
		if repo then -- 423
			if repo.title and "table" == type(repo.title) then -- 424
				if useChinese then -- 425
					title = repo.title.zh -- 425
				else -- 425
					title = repo.title.en -- 425
				end -- 425
			end -- 424
		end -- 423
	end -- 423
	if title ~= nil then -- 426
		return title -- 426
	else -- 426
		return entry.entryName -- 426
	end -- 426
end -- 422
allEntries.rebuildEntries = function() -- 428
	gamesInDev = { } -- 429
	do -- 430
		local _accum_0 = { } -- 430
		local _len_0 = 1 -- 430
		local _list_0 = allEntries.builtinTools -- 430
		for _index_0 = 1, #_list_0 do -- 430
			local tool = _list_0[_index_0] -- 430
			_accum_0[_len_0] = tool -- 430
			_len_0 = _len_0 + 1 -- 430
		end -- 430
		doraTools = _accum_0 -- 430
	end -- 430
	local _list_0 = allEntries.projectEntries -- 431
	for _index_0 = 1, #_list_0 do -- 431
		local entry = _list_0[_index_0] -- 431
		if isToolEntry(entry) then -- 432
			entry.kind = "tool" -- 433
			doraTools[#doraTools + 1] = entry -- 434
		else -- 436
			entry.kind = "game" -- 436
			gamesInDev[#gamesInDev + 1] = entry -- 437
		end -- 432
	end -- 431
	for i = #allEntries, 1, -1 do -- 438
		allEntries[i] = nil -- 439
	end -- 438
	for _index_0 = 1, #gamesInDev do -- 440
		local game = gamesInDev[_index_0] -- 440
		allEntries[#allEntries + 1] = game -- 441
		local examples, tests = game.examples, game.tests -- 442
		for _index_1 = 1, #examples do -- 443
			local example = examples[_index_1] -- 443
			allEntries[#allEntries + 1] = example -- 444
		end -- 443
		for _index_1 = 1, #tests do -- 445
			local test = tests[_index_1] -- 445
			allEntries[#allEntries + 1] = test -- 446
		end -- 445
	end -- 440
end -- 428
local updateEntries -- 448
updateEntries = function() -- 448
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 449
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 450
	local _list_0 = allEntries.builtinTools -- 451
	for _index_0 = 1, #_list_0 do -- 451
		local tool = _list_0[_index_0] -- 451
		tool.kind = "tool" -- 452
		tool.builtin = true -- 453
		if tool.entryName == "RepositoryImporter" then -- 454
			tool.repo = { -- 455
				title = { -- 455
					en = "Import repository", -- 455
					zh = "从仓库导入" -- 455
				} -- 455
			} -- 455
		end -- 454
	end -- 451
	return allEntries.rebuildEntries() -- 456
end -- 448
allEntries.refreshDirtyProjects = function() -- 458
	if not allEntries.hasDirty then -- 459
		return -- 459
	end -- 459
	local dirty = allEntries.dirty -- 460
	allEntries.dirty = { } -- 461
	allEntries.hasDirty = false -- 462
	for projectPath in pairs(dirty) do -- 463
		do -- 464
			local _accum_0 = { } -- 464
			local _len_0 = 1 -- 464
			local _list_0 = allEntries.projectEntries -- 464
			for _index_0 = 1, #_list_0 do -- 464
				local entry = _list_0[_index_0] -- 464
				if entry.projectPath ~= projectPath then -- 464
					_accum_0[_len_0] = entry -- 464
					_len_0 = _len_0 + 1 -- 464
				end -- 464
			end -- 464
			allEntries.projectEntries = _accum_0 -- 464
		end -- 464
		local parentPath = Path:getPath(projectPath) -- 465
		local dir = Path:getFilename(projectPath) -- 466
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 467
		for _index_0 = 1, #_list_0 do -- 467
			local entry = _list_0[_index_0] -- 467
			if entry.projectPath == projectPath then -- 468
				do -- 469
					local _obj_0 = allEntries.projectEntries -- 469
					_obj_0[#_obj_0 + 1] = entry -- 469
				end -- 469
				break -- 470
			end -- 468
		end -- 467
	end -- 463
	table.sort(allEntries.projectEntries, function(a, b) -- 471
		return a.entryName < b.entryName -- 471
	end) -- 471
	return allEntries.rebuildEntries() -- 472
end -- 458
updateEntries() -- 474
local getLaunchEntries -- 476
getLaunchEntries = function(refresh) -- 476
	if refresh == nil then -- 476
		refresh = false -- 476
	end -- 476
	if refresh then -- 477
		updateEntries() -- 477
	end -- 477
	local toInfo -- 478
	toInfo = function(entry, kind) -- 478
		local file = entry.fileName -- 479
		local projectRoot = entry.projectPath -- 480
		local asProj = not entry.builtin -- 481
		return { -- 483
			name = getEntryTitle(entry), -- 483
			file = file, -- 484
			projectRoot = projectRoot, -- 485
			kind = kind, -- 486
			asProj = asProj, -- 487
			projectKind = entry.projectKind, -- 488
			builtin = entry.builtin == true -- 489
		} -- 482
	end -- 478
	local games -- 491
	do -- 491
		local _accum_0 = { } -- 491
		local _len_0 = 1 -- 491
		for _index_0 = 1, #gamesInDev do -- 491
			local game = gamesInDev[_index_0] -- 491
			_accum_0[_len_0] = toInfo(game, "game") -- 491
			_len_0 = _len_0 + 1 -- 491
		end -- 491
		games = _accum_0 -- 491
	end -- 491
	local tools -- 492
	do -- 492
		local _accum_0 = { } -- 492
		local _len_0 = 1 -- 492
		for _index_0 = 1, #doraTools do -- 492
			local tool = doraTools[_index_0] -- 492
			_accum_0[_len_0] = toInfo(tool, "tool") -- 492
			_len_0 = _len_0 + 1 -- 492
		end -- 492
		tools = _accum_0 -- 492
	end -- 492
	return { -- 493
		games = games, -- 493
		tools = tools -- 493
	} -- 493
end -- 476
_module_0["getLaunchEntries"] = getLaunchEntries -- 476
local _anon_func_0 = function(entry, useChinese) -- 510
	local _obj_0 = entry.repo -- 510
	if _obj_0 ~= nil then -- 510
		local _obj_1 = _obj_0.description -- 510
		if _obj_1 ~= nil then -- 510
			return _obj_1[useChinese and "zh" or "en"] -- 510
		end -- 510
		return nil -- 510
	end -- 510
	return nil -- 510
end -- 510
local getMobileFeedEntries -- 495
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 495
	if refresh == nil then -- 495
		refresh = false -- 495
	end -- 495
	if dirtyProjectPath == nil then -- 495
		dirtyProjectPath = nil -- 495
	end -- 495
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 496
		allEntries.dirty[dirtyProjectPath] = true -- 497
		allEntries.hasDirty = true -- 498
	end -- 496
	if refresh then -- 499
		allEntries.dirty = { } -- 500
		allEntries.hasDirty = false -- 501
		updateEntries() -- 502
	else -- 504
		allEntries.refreshDirtyProjects() -- 504
	end -- 499
	local items = { } -- 505
	for _index_0 = 1, #gamesInDev do -- 506
		local entry = gamesInDev[_index_0] -- 506
		items[#items + 1] = { -- 508
			id = entry.entryName, -- 508
			title = getEntryTitle(entry), -- 509
			description = _anon_func_0(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 510
			fileName = entry.fileName, -- 511
			workDir = entry.projectPath, -- 512
			launchDir = entry.workDir, -- 513
			projectKind = entry.projectKind, -- 514
			bannerFile = entry.bannerFile, -- 515
			needsBuild = entry.needsBuild, -- 516
			kind = "local" -- 517
		} -- 507
	end -- 506
	return items -- 519
end -- 495
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 495
local doCompile -- 521
doCompile = function(minify) -- 521
	if building then -- 522
		return -- 522
	end -- 522
	building = true -- 523
	local startTime = App.runningTime -- 524
	local luaFiles = { } -- 525
	local yueFiles = { } -- 526
	local xmlFiles = { } -- 527
	local tlFiles = { } -- 528
	local writablePath = Content.writablePath -- 529
	local buildPaths = { -- 531
		{ -- 532
			Content.assetPath, -- 532
			Path(writablePath, ".build"), -- 533
			"" -- 534
		} -- 531
	} -- 530
	for _index_0 = 1, #gamesInDev do -- 537
		local _des_0 = gamesInDev[_index_0] -- 537
		local projectPath, projectKind = _des_0.projectPath, _des_0.projectKind -- 537
		if not (projectKind == "dora") then -- 538
			goto _continue_0 -- 538
		end -- 538
		local gamePath = Path:getRelative(projectPath, writablePath) -- 539
		buildPaths[#buildPaths + 1] = { -- 541
			Path(writablePath, gamePath), -- 541
			Path(writablePath, ".build", gamePath), -- 542
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 543
			gamePath -- 544
		} -- 540
		::_continue_0:: -- 538
	end -- 537
	for _index_0 = 1, #buildPaths do -- 545
		local _des_0 = buildPaths[_index_0] -- 545
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 545
		if not Content:exist(inputPath) then -- 546
			goto _continue_1 -- 546
		end -- 546
		local _list_0 = getAllFiles(inputPath, { -- 548
			"lua" -- 548
		}) -- 548
		for _index_1 = 1, #_list_0 do -- 548
			local file = _list_0[_index_1] -- 548
			luaFiles[#luaFiles + 1] = { -- 550
				file, -- 550
				Path(inputPath, file), -- 551
				Path(outputPath, file), -- 552
				gamePath -- 553
			} -- 549
		end -- 548
		local _list_1 = getAllFiles(inputPath, { -- 555
			yueext -- 555
		}) -- 555
		for _index_1 = 1, #_list_1 do -- 555
			local file = _list_1[_index_1] -- 555
			yueFiles[#yueFiles + 1] = { -- 557
				file, -- 557
				Path(inputPath, file), -- 558
				Path(outputPath, Path:replaceExt(file, "lua")), -- 559
				searchPath, -- 560
				gamePath -- 561
			} -- 556
		end -- 555
		local _list_2 = getAllFiles(inputPath, { -- 563
			"xml" -- 563
		}) -- 563
		for _index_1 = 1, #_list_2 do -- 563
			local file = _list_2[_index_1] -- 563
			xmlFiles[#xmlFiles + 1] = { -- 565
				file, -- 565
				Path(inputPath, file), -- 566
				Path(outputPath, Path:replaceExt(file, "lua")), -- 567
				gamePath -- 568
			} -- 564
		end -- 563
		local _list_3 = getAllFiles(inputPath, { -- 570
			"tl" -- 570
		}) -- 570
		for _index_1 = 1, #_list_3 do -- 570
			local file = _list_3[_index_1] -- 570
			if not file:match(".*%.d%.tl$") then -- 571
				tlFiles[#tlFiles + 1] = { -- 573
					file, -- 573
					Path(inputPath, file), -- 574
					Path(outputPath, Path:replaceExt(file, "lua")), -- 575
					searchPath, -- 576
					gamePath -- 577
				} -- 572
			end -- 571
		end -- 570
		::_continue_1:: -- 546
	end -- 545
	local paths -- 579
	do -- 579
		local _tbl_0 = { } -- 579
		local _list_0 = { -- 580
			luaFiles, -- 580
			yueFiles, -- 580
			xmlFiles, -- 580
			tlFiles -- 580
		} -- 580
		for _index_0 = 1, #_list_0 do -- 580
			local files = _list_0[_index_0] -- 580
			for _index_1 = 1, #files do -- 581
				local file = files[_index_1] -- 581
				_tbl_0[Path:getPath(file[3])] = true -- 579
			end -- 579
		end -- 579
		paths = _tbl_0 -- 579
	end -- 579
	for path in pairs(paths) do -- 583
		Content:mkdir(path) -- 583
	end -- 583
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 585
	local fileCount = 0 -- 586
	local errors = { } -- 587
	for _index_0 = 1, #yueFiles do -- 588
		local _des_0 = yueFiles[_index_0] -- 588
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 588
		local filename -- 589
		if gamePath then -- 589
			filename = Path(gamePath, file) -- 589
		else -- 589
			filename = file -- 589
		end -- 589
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 590
			if not codes then -- 591
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 592
				return -- 593
			end -- 591
			local success, result = LintYueGlobals(codes, globals) -- 594
			local yueCodes -- 595
			if not success then -- 596
				yueCodes = Content:load(input) -- 597
				if yueCodes then -- 597
					local CheckTIC80Code -- 598
					do -- 598
						local _obj_0 = require("Utils") -- 598
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 598
					end -- 598
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 599
					if isTIC80 then -- 600
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 601
					end -- 600
				end -- 597
			end -- 596
			if success then -- 602
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 603
			else -- 605
				if yueCodes then -- 605
					local globalErrors = { } -- 606
					for _index_1 = 1, #result do -- 607
						local _des_1 = result[_index_1] -- 607
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 607
						local countLine = 1 -- 608
						local code = "" -- 609
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 610
							if countLine == line then -- 611
								code = lineCode -- 612
								break -- 613
							end -- 611
							countLine = countLine + 1 -- 614
						end -- 610
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 615
					end -- 607
					if #globalErrors > 0 then -- 616
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 616
					end -- 616
				else -- 618
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 618
				end -- 605
				if #errors == 0 then -- 619
					return codes -- 619
				end -- 619
			end -- 602
		end, function(success) -- 590
			if success then -- 620
				print("Yue compiled: " .. tostring(filename)) -- 620
			end -- 620
			fileCount = fileCount + 1 -- 621
		end) -- 590
	end -- 588
	thread(function() -- 623
		for _index_0 = 1, #xmlFiles do -- 624
			local _des_0 = xmlFiles[_index_0] -- 624
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 624
			local filename -- 625
			if gamePath then -- 625
				filename = Path(gamePath, file) -- 625
			else -- 625
				filename = file -- 625
			end -- 625
			local sourceCodes = Content:loadAsync(input) -- 626
			local codes, err = xml.tolua(sourceCodes) -- 627
			if not codes then -- 628
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 629
			else -- 631
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 631
				print("Xml compiled: " .. tostring(filename)) -- 632
			end -- 628
			fileCount = fileCount + 1 -- 633
		end -- 624
	end) -- 623
	thread(function() -- 635
		for _index_0 = 1, #tlFiles do -- 636
			local _des_0 = tlFiles[_index_0] -- 636
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 636
			local filename -- 637
			if gamePath then -- 637
				filename = Path(gamePath, file) -- 637
			else -- 637
				filename = file -- 637
			end -- 637
			local sourceCodes = Content:loadAsync(input) -- 638
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 639
			if not codes then -- 640
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 641
			else -- 643
				Content:saveAsync(output, codes) -- 643
				print("Teal compiled: " .. tostring(filename)) -- 644
			end -- 640
			fileCount = fileCount + 1 -- 645
		end -- 636
	end) -- 635
	return thread(function() -- 647
		wait(function() -- 648
			return fileCount == totalFiles -- 648
		end) -- 648
		if minify then -- 649
			local _list_0 = { -- 650
				yueFiles, -- 650
				xmlFiles, -- 650
				tlFiles -- 650
			} -- 650
			for _index_0 = 1, #_list_0 do -- 650
				local files = _list_0[_index_0] -- 650
				for _index_1 = 1, #files do -- 650
					local file = files[_index_1] -- 650
					local output = Path:replaceExt(file[3], "lua") -- 651
					luaFiles[#luaFiles + 1] = { -- 653
						Path:replaceExt(file[1], "lua"), -- 653
						output, -- 654
						output -- 655
					} -- 652
				end -- 650
			end -- 650
			local FormatMini -- 657
			do -- 657
				local _obj_0 = require("luaminify") -- 657
				FormatMini = _obj_0.FormatMini -- 657
			end -- 657
			for _index_0 = 1, #luaFiles do -- 658
				local _des_0 = luaFiles[_index_0] -- 658
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 658
				if Content:exist(input) then -- 659
					local sourceCodes = Content:loadAsync(input) -- 660
					local res, err = FormatMini(sourceCodes) -- 661
					if res then -- 662
						Content:saveAsync(output, res) -- 663
						print("Minify: " .. tostring(file)) -- 664
					else -- 666
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 666
					end -- 662
				else -- 668
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 668
				end -- 659
			end -- 658
			package.loaded["luaminify.FormatMini"] = nil -- 669
			package.loaded["luaminify.ParseLua"] = nil -- 670
			package.loaded["luaminify.Scope"] = nil -- 671
			package.loaded["luaminify.Util"] = nil -- 672
		end -- 649
		local errorMessage = table.concat(errors, "\n") -- 673
		if errorMessage ~= "" then -- 674
			print(errorMessage) -- 674
		end -- 674
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 675
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 676
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 677
		Content:clearPathCache() -- 678
		teal.clear() -- 679
		yue.clear() -- 680
		building = false -- 681
	end) -- 647
end -- 521
local doClean -- 683
doClean = function() -- 683
	if building then -- 684
		return -- 684
	end -- 684
	local writablePath = Content.writablePath -- 685
	local targetDir = Path(writablePath, ".build") -- 686
	Content:clearPathCache() -- 687
	if Content:remove(targetDir) then -- 688
		return print("Cleaned: " .. tostring(targetDir)) -- 689
	end -- 688
end -- 683
local screenScale = 2.0 -- 691
local scaleContent = false -- 692
local isInEntry = true -- 693
local currentEntry = nil -- 694
local footerWindow = nil -- 696
local entryWindow = nil -- 697
local testingThread = nil -- 698
local mobileMode = config.mobileFeed -- 699
allEntries.mobileControl = { } -- 700
local feedHost = nil -- 701
local remixHost = nil -- 702
local startMobileUI = nil -- 703
allEntries.mobileControl.webControlled = false -- 704
allEntries.mobileControl.mobileHosts = { } -- 705
allEntries.mobileControl.suspendedMobileHosts = { } -- 706
local trackMobileHost -- 708
trackMobileHost = function(host) -- 708
	do -- 709
		local _accum_0 = { } -- 709
		local _len_0 = 1 -- 709
		local _list_0 = allEntries.mobileControl.mobileHosts -- 709
		for _index_0 = 1, #_list_0 do -- 709
			local item = _list_0[_index_0] -- 709
			if item.parent then -- 709
				_accum_0[_len_0] = item -- 709
				_len_0 = _len_0 + 1 -- 709
			end -- 709
		end -- 709
		allEntries.mobileControl.mobileHosts = _accum_0 -- 709
	end -- 709
	do -- 710
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 710
		_obj_0[#_obj_0 + 1] = host -- 710
	end -- 710
	return host -- 711
end -- 708
local clearMobileUI -- 713
clearMobileUI = function() -- 713
	local _list_0 = allEntries.mobileControl.mobileHosts -- 714
	for _index_0 = 1, #_list_0 do -- 714
		local host = _list_0[_index_0] -- 714
		if host.parent then -- 715
			host:removeFromParent(true) -- 715
		end -- 715
	end -- 714
	allEntries.mobileControl.mobileHosts = { } -- 716
	allEntries.mobileControl.suspendedMobileHosts = { } -- 717
	feedHost = nil -- 718
	remixHost = nil -- 719
end -- 713
local syncWebIDEControl -- 721
syncWebIDEControl = function() -- 721
	local connected = HttpServer.wsConnectionCount > 0 -- 722
	if connected then -- 723
		allEntries.mobileControl.pendingUIMode = nil -- 724
		local _list_0 = allEntries.mobileControl.mobileHosts -- 725
		for _index_0 = 1, #_list_0 do -- 725
			local host = _list_0[_index_0] -- 725
			if not host.parent then -- 726
				goto _continue_0 -- 726
			end -- 726
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 727
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 728
				host:emit("SuspendLocalUI") -- 729
			end -- 727
			host.visible = false -- 730
			::_continue_0:: -- 726
		end -- 725
	elseif allEntries.mobileControl.webControlled then -- 731
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 732
			if host.parent then -- 733
				host.visible = visible -- 734
				host:emit("ResumeLocalUI") -- 735
			end -- 733
		end -- 732
		allEntries.mobileControl.suspendedMobileHosts = { } -- 736
	end -- 723
	allEntries.mobileControl.webControlled = connected -- 737
	return connected -- 738
end -- 721
local getUIMode -- 740
getUIMode = function() -- 740
	return mobileMode and "mobile" or "traditional" -- 740
end -- 740
_module_0["getUIMode"] = getUIMode -- 740
local setUIMode -- 741
setUIMode = function(mode) -- 741
	if not (("mobile" == mode or "traditional" == mode)) then -- 742
		return false -- 742
	end -- 742
	if HttpServer.wsConnectionCount > 0 then -- 743
		return false -- 743
	end -- 743
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 744
		return false -- 744
	end -- 744
	local wantsMobile = mode == "mobile" -- 745
	if wantsMobile == mobileMode then -- 746
		return true -- 746
	end -- 746
	if mobileMode then -- 747
		if not (feedHost and feedHost.visible) then -- 748
			return false -- 748
		end -- 748
		feedHost:emit("SwitchUIMode") -- 750
		return allEntries.mobileControl.pendingUIMode == false -- 751
	end -- 747
	allEntries.mobileControl.pendingUIMode = true -- 752
	return true -- 753
end -- 741
_module_0["setUIMode"] = setUIMode -- 741
local applyUIMode -- 755
applyUIMode = function(enabled) -- 755
	if HttpServer.wsConnectionCount > 0 then -- 757
		return false -- 757
	end -- 757
	if enabled then -- 758
		local ok, err = pcall(startMobileUI) -- 759
		if not ok then -- 760
			if feedHost then -- 761
				feedHost:removeFromParent(true) -- 761
			end -- 761
			feedHost = nil -- 762
			mobileMode = false -- 763
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 764
			return false -- 765
		end -- 760
	else -- 767
		clearMobileUI() -- 767
		updateEntries() -- 768
	end -- 758
	mobileMode = enabled -- 769
	config.mobileFeed = enabled -- 770
	return true -- 771
end -- 755
local setupEventHandlers = nil -- 773
local enterEntryAsync = nil -- 774
local allClear -- 776
allClear = function() -- 776
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 778
		clearMobileUI() -- 778
	end -- 778
	local systemNodes = { } -- 781
	local preserveSystemNode -- 782
	preserveSystemNode = function(node) -- 782
		if systemNodes[node] then -- 783
			return -- 783
		end -- 783
		systemNodes[node] = true -- 784
		do -- 785
			local clip = tolua.cast(node, "ClipNode") -- 785
			if clip then -- 785
				if clip.stencil then -- 786
					preserveSystemNode(clip.stencil) -- 786
				end -- 786
			end -- 785
		end -- 785
		return node:eachChild(function(child) -- 787
			preserveSystemNode(child) -- 788
			return false -- 789
		end) -- 787
	end -- 782
	for _index_0 = 1, #Routine do -- 790
		local routine = Routine[_index_0] -- 790
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 792
			goto _continue_0 -- 793
		else -- 795
			Routine:remove(routine) -- 795
		end -- 791
		::_continue_0:: -- 791
	end -- 790
	for _index_0 = 1, #moduleCache do -- 796
		local module = moduleCache[_index_0] -- 796
		package.loaded[module] = nil -- 797
	end -- 796
	moduleCache = { } -- 798
	Director:cleanup() -- 799
	if windowsRenderer then -- 800
		GodotNode.renderingMethod = config.godotRenderingMethod -- 800
	end -- 800
	Entity:clear() -- 801
	Platformer.Data:clear() -- 802
	Platformer.UnitAction:clear() -- 803
	Audio:stopAll(0.2) -- 804
	Struct:clear() -- 805
	View.nearPlaneDistance = 0.1 -- 808
	View.farPlaneDistance = 10000 -- 809
	View.fieldOfView = 45 -- 810
	View.postEffect = nil -- 811
	View.scale = scaleContent and screenScale or 1 -- 812
	Director.clearColor = Color(0xff1a1a1a) -- 813
	teal.clear() -- 814
	yue.clear() -- 815
	preserveSystemNode(Director.systemUI) -- 817
	for _, item in pairs(ubox()) do -- 818
		local node = tolua.cast(item, "Node") -- 819
		if node then -- 819
			if not systemNodes[node] then -- 820
				node:cleanup() -- 820
			end -- 820
		end -- 819
	end -- 818
	collectgarbage() -- 821
	collectgarbage() -- 822
	Wasm:clear() -- 823
	thread(function() -- 824
		sleep() -- 825
		return Cache:removeUnused() -- 826
	end) -- 824
	setupEventHandlers() -- 827
	Content.searchPaths = searchPaths -- 828
	App.idled = true -- 829
	if isDesktop and not isInEntry then -- 830
		App.fullScreen = config.fullScreen or false -- 830
	end -- 830
end -- 776
_module_0["allClear"] = allClear -- 776
local clearTempFiles -- 832
clearTempFiles = function() -- 832
	local writablePath = Content.writablePath -- 833
	local uploadPath = Path(writablePath, ".upload") -- 834
	if Content:exist(uploadPath) then -- 835
		local _list_0 = Content:getDirs(uploadPath) -- 837
		for _index_0 = 1, #_list_0 do -- 837
			local dir = _list_0[_index_0] -- 837
			if dir ~= "resume" then -- 838
				Content:remove(Path(uploadPath, dir)) -- 838
			end -- 838
		end -- 837
		local _list_1 = Content:getFiles(uploadPath) -- 839
		for _index_0 = 1, #_list_1 do -- 839
			local file = _list_1[_index_0] -- 839
			Content:remove(Path(uploadPath, file)) -- 840
		end -- 839
	end -- 835
	if Content:exist(Path(writablePath, ".download")) then -- 841
		return Content:remove(Path(writablePath, ".download")) -- 841
	end -- 841
end -- 832
local waitForWebStart = true -- 843
thread(function() -- 844
	sleep(2) -- 845
	waitForWebStart = false -- 846
end) -- 844
local reloadDevEntry -- 848
reloadDevEntry = function() -- 848
	return thread(function() -- 848
		waitForWebStart = true -- 849
		doClean() -- 850
		allClear() -- 851
		_G.require = oldRequire -- 852
		Dora.require = oldRequire -- 853
		package.loaded["Script.Dev.Entry"] = nil -- 854
		package.loaded["Script.Dev.WebServer"] = nil -- 855
		return Director.systemScheduler:schedule(function() -- 856
			Routine:clear() -- 857
			oldRequire("Script.Dev.Entry") -- 858
			return true -- 859
		end) -- 856
	end) -- 848
end -- 848
local setWorkspace -- 861
setWorkspace = function(path) -- 861
	clearTempFiles() -- 862
	Content.writablePath = path -- 863
	config.writablePath = Content.writablePath -- 864
	return thread(function() -- 865
		sleep() -- 866
		return reloadDevEntry() -- 867
	end) -- 865
end -- 861
_module_0["setWorkspace"] = setWorkspace -- 861
local chooseWorkspace -- 869
chooseWorkspace = function(callback, allowedConnections) -- 869
	if allowedConnections == nil then -- 869
		allowedConnections = nil -- 869
	end -- 869
	return App:openFileDialog(true, function(path) -- 870
		if path == "" then -- 871
			return callback({ -- 871
				success = false, -- 871
				cancelled = true -- 871
			}) -- 871
		end -- 871
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 872
			return callback({ -- 873
				success = false, -- 873
				code = "WEB_IDE_CONNECTED" -- 873
			}) -- 873
		end -- 872
		local relPath = Path:getRelative(Content.assetPath, path) -- 874
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 875
			setWorkspace(path) -- 876
			return callback({ -- 877
				success = true -- 877
			}) -- 877
		else -- 879
			return callback({ -- 879
				success = false, -- 879
				code = "INVALID_WORKSPACE" -- 879
			}) -- 879
		end -- 875
	end) -- 870
end -- 869
_module_0["chooseWorkspace"] = chooseWorkspace -- 869
local quit = false -- 881
local activeSearchId = 0 -- 883
local handleSearchFiles -- 885
handleSearchFiles = function(payload) -- 885
	if not payload then -- 886
		return -- 886
	end -- 886
	local id = payload.id -- 887
	if id == nil then -- 888
		return -- 888
	end -- 888
	activeSearchId = id -- 889
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 890
	if path == nil then -- 891
		path = "" -- 891
	end -- 891
	if exts == nil then -- 892
		exts = { } -- 892
	end -- 892
	if globs == nil then -- 893
		globs = { } -- 893
	end -- 893
	if extensionLevels == nil then -- 894
		extensionLevels = { } -- 894
	end -- 894
	if pattern == nil then -- 895
		pattern = "" -- 895
	end -- 895
	if pattern == "" then -- 897
		return -- 897
	end -- 897
	local useRegex = payload.useRegex == true -- 898
	local caseSensitive = payload.caseSensitive == true -- 899
	local includeContent = payload.includeContent ~= false -- 900
	local contentWindow = payload.contentWindow or 0 -- 901
	return Director.systemScheduler:schedule(once(function() -- 902
		local stopped = false -- 903
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 904
			if activeSearchId ~= id then -- 905
				stopped = true -- 906
				return true -- 907
			end -- 905
			emit("AppWS", "Send", json.encode({ -- 909
				name = "SearchFilesResult", -- 909
				id = id, -- 909
				result = result -- 909
			})) -- 908
			return false -- 911
		end) -- 904
		return emit("AppWS", "Send", json.encode({ -- 913
			name = "SearchFilesDone", -- 913
			id = id, -- 913
			stopped = stopped -- 913
		})) -- 912
	end)) -- 902
end -- 885
local stop -- 916
stop = function() -- 916
	if isInEntry then -- 917
		return false -- 917
	end -- 917
	allClear() -- 918
	isInEntry = true -- 919
	currentEntry = nil -- 920
	return true -- 921
end -- 916
_module_0["stop"] = stop -- 916
local getCurrentEntryStatus -- 923
getCurrentEntryStatus = function() -- 923
	local entry = currentEntry -- 924
	if not (entry and not isInEntry) then -- 925
		return { -- 925
			success = true, -- 925
			running = false, -- 925
			runId = allEntries.runId -- 925
		} -- 925
	end -- 925
	local status = { -- 927
		success = true, -- 927
		running = true, -- 928
		kind = entry.runKind or "file", -- 929
		runId = allEntries.runId, -- 930
		entryName = entry.entryName, -- 931
		fileName = entry.fileName -- 932
	} -- 926
	if entry.workDir then -- 933
		status.workDir = entry.workDir -- 933
	end -- 933
	if entry.projectRoot then -- 934
		status.projectRoot = entry.projectRoot -- 934
	end -- 934
	return status -- 935
end -- 923
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 923
local _anon_func_1 = function(_with_0) -- 999
	local _val_0 = App.platform -- 999
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 999
end -- 999
setupEventHandlers = function() -- 937
	local _with_0 = Director.postNode -- 938
	if windowsRenderer then -- 939
		_with_0:gslot("GodotRendererSwitch", function(backend, method) -- 940
			if not ((backend == "opengl" and method == "gl_compatibility") or (backend == "d3d12" and ("mobile" == method or "forward_plus" == method))) then -- 941
				return -- 941
			end -- 941
			config.windowsRenderer = backend -- 942
			config.godotRenderingMethod = method -- 943
			GodotNode.renderingMethod = method -- 944
		end) -- 940
	end -- 939
	if App.platform == "Windows" then -- 945
		_with_0:gslot("AppURLHandlerState", function(state) -- 946
			allEntries.urlHandlerState = state -- 947
			if state == "missing" then -- 948
				return emit("AppURLHandler", "register") -- 948
			end -- 948
		end) -- 946
		emit("AppURLHandler", "query") -- 949
	end -- 945
	_with_0:onAppEvent(function(eventType) -- 950
		if "Quit" == eventType then -- 951
			quit = true -- 952
			allClear() -- 953
			return clearTempFiles() -- 954
		elseif "Shutdown" == eventType then -- 955
			return stop() -- 956
		end -- 950
	end) -- 950
	_with_0:onAppChange(function(settingName) -- 957
		if "Theme" == settingName then -- 958
			config.themeColor = App.themeColor:toARGB() -- 959
		elseif "Locale" == settingName then -- 960
			config.locale = App.locale -- 961
			updateLocale() -- 962
			return teal.clear(true) -- 963
		elseif "FullScreen" == settingName then -- 964
			if isDesktop and isInEntry then -- 966
				config.fullScreen = App.fullScreen -- 966
			end -- 966
		elseif "Size" == settingName or "Position" == settingName then -- 967
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 968
				if "Position" == settingName then -- 970
					local _obj_0 = App.winPosition -- 970
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 970
				elseif "Size" == settingName then -- 971
					local _obj_0 = App.winSize -- 972
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 972
				end -- 969
			end -- 968
		end -- 957
	end) -- 957
	_with_0:onAppWS(function(event) -- 973
		if event.type == "Close" then -- 974
			if HttpServer.wsConnectionCount == 0 then -- 975
				updateEntries() -- 976
			end -- 975
			return -- 977
		end -- 974
		if not (event.type == "Receive") then -- 978
			return -- 978
		end -- 978
		local data = json.decode(event.msg) -- 979
		if not data then -- 980
			return -- 980
		end -- 980
		local _exp_0 = data.name -- 981
		if "SearchFiles" == _exp_0 then -- 982
			return handleSearchFiles(data) -- 983
		elseif "SearchFilesStop" == _exp_0 then -- 984
			if data.id == nil or data.id == activeSearchId then -- 985
				activeSearchId = 0 -- 986
			end -- 985
		end -- 981
	end) -- 973
	_with_0:slot("UpdateEntries", function() -- 987
		return updateEntries() -- 987
	end) -- 987
	_with_0:gslot("RepositoryImport", function(repository) -- 988
		return Director.systemScheduler:schedule(once(function() -- 989
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 990
				local importIDE = oldRequire("Dev.ImportIDE") -- 991
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 992
			end -- 990
			if mobileMode then -- 995
				clearMobileUI() -- 995
			end -- 995
			allClear() -- 996
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 999
				emit("AppWebView", "/ide/hide", false) -- 999
			end -- 999
			return enterEntryAsync({ -- 1001
				entryName = "RepositoryImporter", -- 1001
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 1002
				runKind = "tool", -- 1003
				argument = repository -- 1004
			}) -- 1000
		end)) -- 989
	end) -- 988
	_with_0:gslot("RepositoryImported", function() -- 1006
		return updateEntries() -- 1006
	end) -- 1006
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1007
		return Director.systemScheduler:schedule(once(function() -- 1008
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1009
				return -- 1009
			end -- 1009
			local project -- 1010
			if file then -- 1010
				project = Director:findProjectEntry(file, false, true) -- 1010
			end -- 1010
			if root then -- 1011
				project = project or Director:findProjectEntry(root, true, true) -- 1011
			end -- 1011
			if project and project.needsBuild then -- 1012
				project = Director:findProjectEntry(project.root, false) -- 1013
				if not (project and project.kind == "dora") then -- 1014
					project = nil -- 1014
				end -- 1014
			end -- 1012
			if not project then -- 1015
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1015
			end -- 1015
			allEntries.importRestoreIDE = false -- 1016
			allClear() -- 1017
			return thread(function() -- 1018
				return enterEntryAsync({ -- 1018
					entryName = Path:getName(project.root), -- 1018
					fileName = project.file, -- 1018
					workDir = project.root, -- 1018
					projectRoot = project.root, -- 1018
					projectKind = project.kind, -- 1018
					runKind = "project" -- 1018
				}) -- 1018
			end) -- 1018
		end)) -- 1008
	end) -- 1007
	_with_0:gslot("RepositoryImportDone", function() -- 1019
		return Director.systemScheduler:schedule(once(function() -- 1020
			stop() -- 1021
			if allEntries.importRestoreIDE then -- 1022
				allEntries.importRestoreIDE = false -- 1023
				return emit("AppWebView", "/ide/show", true) -- 1024
			end -- 1022
		end)) -- 1020
	end) -- 1019
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1025
		return Director.systemScheduler:schedule(once(function() -- 1026
			stop() -- 1027
			updateEntries() -- 1028
			local project = Director:findProjectEntry(root or file, true, true) -- 1029
			allEntries.importFocusedFile = project and project.file or file -- 1030
			allEntries.importReveal = true -- 1031
		end)) -- 1026
	end) -- 1025
	return _with_0 -- 938
end -- 937
setupEventHandlers() -- 1034
clearTempFiles() -- 1035
local downloadFile -- 1037
downloadFile = function(url, target) -- 1037
	return Director.systemScheduler:schedule(once(function() -- 1037
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1038
			if quit then -- 1039
				return true -- 1039
			end -- 1039
			emit("AppWS", "Send", json.encode({ -- 1041
				name = "Download", -- 1041
				url = url, -- 1041
				status = "downloading", -- 1041
				progress = current / total -- 1042
			})) -- 1040
			return false -- 1038
		end) -- 1038
		return emit("AppWS", "Send", json.encode(success and { -- 1045
			name = "Download", -- 1045
			url = url, -- 1045
			status = "completed", -- 1045
			progress = 1.0 -- 1046
		} or { -- 1048
			name = "Download", -- 1048
			url = url, -- 1048
			status = "failed", -- 1048
			progress = 0.0 -- 1049
		})) -- 1044
	end)) -- 1037
end -- 1037
_module_0["downloadFile"] = downloadFile -- 1037
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1110
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1110
	label.alignment = "Left" -- 1111
	label.textWidth = width - fontSize -- 1112
	label.text = err -- 1113
	return label -- 1110
end -- 1110
enterEntryAsync = function(entry) -- 1052
	allEntries.runId = allEntries.runId + 1 -- 1053
	local launchRunId = allEntries.runId -- 1054
	isInEntry = false -- 1055
	App.idled = false -- 1056
	emit(Profiler.EventName, "ClearLoader") -- 1057
	currentEntry = entry -- 1058
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1059
	sleep() -- 1060
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1061
		return false, "superseded" -- 1061
	end -- 1061
	local success, failure = xpcall(function() -- 1062
		if workDir == nil then -- 1063
			workDir = entry.projectPath or Path:getPath(file) -- 1063
		end -- 1063
		if entry.needsBuild then -- 1064
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1065
			file, workDir, kind = project.file, project.root, project.kind -- 1066
		end -- 1064
		local _list_0 = GetProjectSearchPaths(workDir) -- 1067
		for _index_0 = 1, #_list_0 do -- 1067
			local directory = _list_0[_index_0] -- 1067
			Content:insertSearchPath(1, directory) -- 1068
		end -- 1067
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1069
			local ok, message = Director:runProjectGame(file) -- 1070
			if not ok then -- 1071
				error(message or "Could not start the project.") -- 1071
			end -- 1071
		else -- 1073
			local result -- 1073
			if kind and Path:getExt(file) == "yue" then -- 1073
				result = dofile(file) -- 1074
			else -- 1076
				result = require(file) -- 1076
			end -- 1073
			if "function" == type(result) then -- 1077
				result(entry.argument) -- 1077
			end -- 1077
		end -- 1069
		return nil -- 1078
	end, function(msg) -- 1078
		return debug.traceback(msg) -- 1080
	end) -- 1062
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1081
		return false, "superseded" -- 1081
	end -- 1081
	if not success then -- 1082
		local err = failure -- 1083
		Log("Error", err) -- 1084
		allClear() -- 1085
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1086
		local viewWidth, viewHeight -- 1087
		do -- 1087
			local _obj_0 = View.size -- 1087
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1087
		end -- 1087
		local width, height = viewWidth - 20, viewHeight - 20 -- 1088
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1089
		Director.ui:addChild((function() -- 1090
			local root = AlignNode() -- 1090
			do -- 1091
				local _obj_0 = App.bufferSize -- 1091
				width, height = _obj_0.width, _obj_0.height -- 1091
			end -- 1091
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1092
			root:onAppChange(function(settingName) -- 1093
				if settingName == "Size" then -- 1093
					do -- 1094
						local _obj_0 = App.bufferSize -- 1094
						width, height = _obj_0.width, _obj_0.height -- 1094
					end -- 1094
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1095
				end -- 1093
			end) -- 1093
			root:addChild((function() -- 1096
				local _with_0 = ScrollArea({ -- 1097
					width = width, -- 1097
					height = height, -- 1098
					paddingX = 0, -- 1099
					paddingY = 50, -- 1100
					viewWidth = height, -- 1101
					viewHeight = height -- 1102
				}) -- 1096
				root:onAlignLayout(function(w, h) -- 1104
					_with_0.position = Vec2(w / 2, h / 2) -- 1105
					w = w - 20 -- 1106
					h = h - 20 -- 1107
					_with_0.view.children.first.textWidth = w - fontSize -- 1108
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1109
				end) -- 1104
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1110
				return _with_0 -- 1096
			end)()) -- 1096
			return root -- 1090
		end)()) -- 1090
	end -- 1082
	return success, failure -- 1114
end -- 1052
_module_0["enterEntryAsync"] = enterEntryAsync -- 1052
local enterDemoEntry -- 1116
enterDemoEntry = function(entry) -- 1116
	return thread(function() -- 1116
		return enterEntryAsync(entry) -- 1116
	end) -- 1116
end -- 1116
local reloadCurrentEntry -- 1118
reloadCurrentEntry = function() -- 1118
	if currentEntry then -- 1119
		allClear() -- 1120
		return enterDemoEntry(currentEntry) -- 1121
	end -- 1119
end -- 1118
Director.clearColor = Color(0xff1a1a1a) -- 1123
local descColor = Color(0xffa1a1a1) -- 1124
local extraOperations -- 1127
do -- 1127
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1128
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1129
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1130
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1131
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1132
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1133
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1134
	local backendValues = { -- 1135
		"auto", -- 1135
		"d3d12", -- 1135
		"opengl" -- 1135
	} -- 1135
	local methodValues = { -- 1136
		"auto", -- 1136
		"forward_plus", -- 1136
		"mobile", -- 1136
		"gl_compatibility" -- 1136
	} -- 1136
	local choiceIndex -- 1137
	choiceIndex = function(values, value) -- 1137
		for i, item in ipairs(values) do -- 1138
			if item == value then -- 1139
				return i -- 1139
			end -- 1139
		end -- 1138
		return 1 -- 1140
	end -- 1137
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1141
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1142
	local ossLicenses = nil -- 1143
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1144
	local workspaceState = { -- 1145
		failedSetFolder = false, -- 1145
		copyPathFeedbackUntil = 0 -- 1145
	} -- 1145
	local statusFlags = { -- 1146
		"NoResize", -- 1146
		"NoMove", -- 1146
		"NoCollapse", -- 1146
		"AlwaysAutoResize", -- 1146
		"NoSavedSettings" -- 1146
	} -- 1146
	extraOperations = function() -- 1153
		local zh = useChinese -- 1154
		if isDesktop then -- 1155
			if windowsRenderer then -- 1156
				local _, active, actual = windowsRenderer() -- 1157
				local gl = active:match("^OpenGL") -- 1158
				local needs -- 1159
				needs = function(backend) -- 1159
					return zh and "（需 " .. tostring(backend) .. "）" or " (requires " .. tostring(backend) .. ")" -- 1159
				end -- 1159
				local rdSuffix = gl and needs("D3D12") or "" -- 1160
				local glSuffix = gl and "" or needs("OpenGL") -- 1161
				local labels = { -- 1162
					zh and "跟随工程" or "Project", -- 1162
					"Forward+", -- 1162
					"Mobile", -- 1162
					"Compatibility" -- 1162
				} -- 1162
				do -- 1163
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1163
						zh and "自动" or "Auto", -- 1163
						"D3D12", -- 1163
						"OpenGL" -- 1163
					}) -- 1163
					if changed then -- 1163
						config.windowsRenderer = backendValues[index] -- 1164
					end -- 1163
				end -- 1163
				do -- 1165
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1165
						labels[1], -- 1165
						labels[2] .. rdSuffix, -- 1165
						labels[3] .. rdSuffix, -- 1165
						labels[4] .. glSuffix -- 1165
					}) -- 1165
					if changed then -- 1165
						config.godotRenderingMethod = methodValues[index] -- 1166
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1167
					end -- 1165
				end -- 1165
				local running = actual and labels[choiceIndex(methodValues, actual)] or (zh and "尚未初始化" or "Not initialized") -- 1168
				TextColored(descColor, zh and "当前后端 " .. tostring(active) .. "，Godot 实际模式 " .. tostring(running) or "Active backend " .. tostring(active) .. ", Godot mode " .. tostring(running)) -- 1169
				TextColored(descColor, zh and "修改后重启 Dora 生效" or "Restart Dora to apply changes.") -- 1170
			end -- 1156
			local alwaysOnTop = config.alwaysOnTop -- 1171
			do -- 1172
				local changed -- 1172
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1172
				if changed then -- 1172
					App.alwaysOnTop = alwaysOnTop -- 1173
					config.alwaysOnTop = alwaysOnTop -- 1174
				end -- 1172
			end -- 1172
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1175
			do -- 1176
				local changed -- 1176
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1176
				if changed then -- 1176
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1177
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1178
				end -- 1176
			end -- 1176
			SameLine() -- 1179
			TextColored(descColor, "(?)") -- 1180
			if IsItemHovered() then -- 1181
				BeginTooltip(function() -- 1182
					return PushTextWrapPos(360, function() -- 1183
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1184
					end) -- 1183
				end) -- 1182
			end -- 1181
		end -- 1155
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1199
		do -- 1203
			local changed -- 1203
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1203
			if changed then -- 1203
				config.showPreview = showPreview -- 1204
				updateEntries() -- 1205
				if not showPreview then -- 1206
					thread(function() -- 1207
						collectgarbage() -- 1208
						return Cache:removeUnused("Texture") -- 1209
					end) -- 1207
				end -- 1206
			end -- 1203
		end -- 1203
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1210
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1211
			if changed then -- 1211
				config.webIDEEnabled = webIDEEnabled -- 1212
				App.webIDEEnabled = webIDEEnabled -- 1213
			end -- 1211
		end -- 1210
		do -- 1214
			local themeColor = App.themeColor -- 1215
			local writablePath = config.writablePath -- 1216
			SeparatorText(zh and "工作目录" or "Workspace") -- 1217
			PushTextWrapPos(400, function() -- 1218
				return TextColored(themeColor, writablePath) -- 1219
			end) -- 1218
			if not isDesktop then -- 1220
				goto skipSetting -- 1220
			end -- 1220
			if Button(zh and "复制路径" or "Copy Path") then -- 1221
				App:setClipboardText(writablePath) -- 1222
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1223
			end -- 1221
			SameLine() -- 1224
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1225
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1226
					workspaceState.missingWorkspace = nil -- 1227
					if App.platform == "Windows" then -- 1228
						App:openURL(writablePath) -- 1229
					else -- 1231
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1231
							return string.format("%%%02X", char:byte()) -- 1231
						end) -- 1231
						App:openURL("file://" .. encodedPath) -- 1232
					end -- 1228
				else -- 1234
					workspaceState.missingWorkspace = writablePath -- 1234
				end -- 1226
			end -- 1225
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1235
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1236
			end -- 1235
			if workspaceState.missingWorkspace ~= writablePath then -- 1237
				workspaceState.missingWorkspace = nil -- 1237
			end -- 1237
			if workspaceState.missingWorkspace then -- 1238
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1239
			end -- 1238
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1240
			if Button(zh and "改变目录" or "Set Folder") then -- 1241
				chooseWorkspace(function(result) -- 1242
					if result.code == "INVALID_WORKSPACE" then -- 1243
						workspaceState.failedSetFolder = true -- 1243
					end -- 1243
				end) -- 1242
			end -- 1241
			if workspaceState.failedSetFolder then -- 1244
				workspaceState.failedSetFolder = false -- 1245
				OpenPopup(popupName) -- 1246
			end -- 1244
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1247
			BeginPopupModal(popupName, statusFlags, function() -- 1248
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1249
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1250
					return CloseCurrentPopup() -- 1251
				end -- 1250
			end) -- 1248
			SameLine() -- 1252
			if Button(zh and "使用默认" or "Use Default") then -- 1253
				setWorkspace(Content.appPath) -- 1254
			end -- 1253
			Separator() -- 1255
			::skipSetting:: -- 1256
		end -- 1214
		renderAgentStorage(zh) -- 1257
		if isOSSLicenseExist then -- 1258
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1259
				if not ossLicenses then -- 1260
					local licenseText = Content:load("LICENSES") -- 1261
					if licenseText then -- 1261
						local GSplit -- 1262
						do -- 1262
							local _obj_0 = require("Utils") -- 1262
							GSplit = _obj_0.GSplit -- 1262
						end -- 1262
						ossLicenses = { } -- 1263
						licenseText = licenseText:gsub("\r\n", "\n") -- 1264
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1265
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1266
							if name then -- 1266
								ossLicenses[#ossLicenses + 1] = { -- 1267
									name, -- 1267
									text -- 1267
								} -- 1267
							end -- 1266
						end -- 1265
					end -- 1261
				end -- 1260
				if ossLicenses then -- 1268
					OpenPopup(ossLicensePopup) -- 1268
				end -- 1268
			end -- 1259
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1269
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1270
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1271
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1272
				return BeginPopupModal(ossLicensePopup, true, { -- 1275
					"NoSavedSettings" -- 1275
				}, function() -- 1276
					for _index_0 = 1, #ossLicenses do -- 1277
						local _des_0 = ossLicenses[_index_0] -- 1277
						local firstLine, text = _des_0[1], _des_0[2] -- 1277
						local name, license = firstLine:match("(.+): (.+)") -- 1279
						if name then -- 1279
							TextColored(themeColor, name) -- 1280
							SameLine() -- 1281
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1282
								return TextWrapped(text) -- 1282
							end) -- 1282
						end -- 1279
					end -- 1277
				end) -- 1272
			end) -- 1272
		end -- 1258
		if not App.debugging then -- 1285
			return -- 1285
		end -- 1285
		return TreeNode(zh and "开发操作" or "Development", function() -- 1286
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1287
				OpenPopup("build") -- 1287
			end -- 1287
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1288
				return BeginPopup("build", function() -- 1288
					if Selectable(zh and "编译" or "Compile") then -- 1289
						doCompile(false) -- 1289
					end -- 1289
					Separator() -- 1290
					if Selectable(zh and "压缩" or "Minify") then -- 1291
						doCompile(true) -- 1291
					end -- 1291
					Separator() -- 1292
					if Selectable(zh and "清理" or "Clean") then -- 1293
						return doClean() -- 1293
					end -- 1293
				end) -- 1288
			end) -- 1288
			if isInEntry then -- 1294
				if waitForWebStart then -- 1295
					BeginDisabled(function() -- 1296
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1296
					end) -- 1296
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1297
					reloadDevEntry() -- 1298
				end -- 1295
			end -- 1294
			do -- 1299
				local changed -- 1299
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1299
				if changed then -- 1299
					View.scale = scaleContent and screenScale or 1 -- 1300
				end -- 1299
			end -- 1299
			do -- 1301
				local changed -- 1301
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1301
				if changed then -- 1301
					config.engineDev = engineDev -- 1302
				end -- 1301
			end -- 1301
			do -- 1303
				local changed -- 1303
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1303
				if changed then -- 1303
					config.webIDETourCompleted = webIDETourCompleted -- 1304
				end -- 1303
			end -- 1303
			if testingThread then -- 1305
				return BeginDisabled(function() -- 1306
					return Button(zh and "开始自动测试" or "Test automatically") -- 1306
				end) -- 1306
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1307
				testingThread = thread(function() -- 1308
					local _ <close> = setmetatable({ }, { -- 1309
						__close = function() -- 1309
							allClear() -- 1310
							testingThread = nil -- 1311
							isInEntry = true -- 1312
							currentEntry = nil -- 1313
							return print("Testing done!") -- 1314
						end -- 1309
					}) -- 1309
					for _, entry in ipairs(allEntries) do -- 1315
						allClear() -- 1316
						print("Start " .. tostring(entry.entryName)) -- 1317
						enterDemoEntry(entry) -- 1318
						sleep(2) -- 1319
						print("Stop " .. tostring(entry.entryName)) -- 1320
					end -- 1315
				end) -- 1308
			end -- 1305
		end) -- 1286
	end -- 1153
end -- 1127
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1322
local iconTex = nil -- 1323
Director.systemScheduler:schedule(once(function() -- 1324
	if Cache:loadAsync(icon) then -- 1324
		iconTex = Texture2D(icon) -- 1324
	end -- 1324
end)) -- 1324
local webStatus = nil -- 1326
local urlClicked = nil -- 1327
local authCode = string.format("%06d", math.random(0, 999999)) -- 1329
local authCodeExpiresAt = os.time() + 30.0 -- 1331
local invalidateAuthCode -- 1332
invalidateAuthCode = function() -- 1332
	authCode = string.format("%06d", math.random(0, 999999)) -- 1333
	authCodeExpiresAt = os.time() + 30.0 -- 1334
end -- 1332
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1332
local getAuthCode -- 1335
getAuthCode = function() -- 1335
	if os.time() >= authCodeExpiresAt then -- 1336
		invalidateAuthCode() -- 1336
	end -- 1336
	return authCode -- 1337
end -- 1335
_module_0["getAuthCode"] = getAuthCode -- 1335
local AuthSession -- 1339
do -- 1339
	local pending = nil -- 1340
	local session = nil -- 1341
	AuthSession = { -- 1343
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1343
			pending = { -- 1345
				sessionId = sessionId, -- 1345
				confirmCode = confirmCode, -- 1346
				expiresAt = expiresAt, -- 1347
				ttl = ttl, -- 1348
				approved = false -- 1349
			} -- 1344
		end, -- 1343
		getPending = function() -- 1351
			return pending -- 1351
		end, -- 1351
		approvePending = function(sessionId) -- 1353
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1354
				pending.approved = true -- 1355
				return true -- 1356
			end -- 1354
			return false -- 1357
		end, -- 1353
		clearPending = function() -- 1359
			pending = nil -- 1359
		end, -- 1359
		setSession = function(sessionId, sessionSecret) -- 1361
			session = { -- 1363
				sessionId = sessionId, -- 1363
				sessionSecret = sessionSecret -- 1364
			} -- 1362
		end, -- 1361
		getSession = function() -- 1366
			return session -- 1366
		end -- 1366
	} -- 1342
end -- 1339
_module_0["AuthSession"] = AuthSession -- 1339
local transparant = Color(0x0) -- 1369
local windowFlags = { -- 1370
	"NoTitleBar", -- 1370
	"NoResize", -- 1370
	"NoMove", -- 1370
	"NoCollapse", -- 1370
	"NoSavedSettings", -- 1370
	"NoFocusOnAppearing", -- 1370
	"NoBringToFrontOnFocus" -- 1370
} -- 1370
local statusFlags = { -- 1379
	"NoTitleBar", -- 1379
	"NoResize", -- 1379
	"NoMove", -- 1379
	"NoCollapse", -- 1379
	"AlwaysAutoResize", -- 1379
	"NoSavedSettings" -- 1379
} -- 1379
local displayWindowFlags = { -- 1387
	"NoDecoration", -- 1387
	"NoSavedSettings", -- 1387
	"NoMove", -- 1387
	"NoScrollWithMouse", -- 1387
	"AlwaysAutoResize", -- 1387
	"NoFocusOnAppearing" -- 1387
} -- 1387
local shutdownEngine -- 1395
shutdownEngine = function() -- 1395
	allClear() -- 1396
	App.devMode = false -- 1397
	return App:shutdown() -- 1398
end -- 1395
local _anon_func_3 = function(allEntries, currentIndex) -- 1459
	if currentIndex > 1 then -- 1459
		return allEntries[currentIndex - 1] -- 1460
	else -- 1462
		return allEntries[#allEntries] -- 1462
	end -- 1459
end -- 1459
local _anon_func_4 = function(allEntries, currentIndex) -- 1466
	if currentIndex < #allEntries then -- 1466
		return allEntries[currentIndex + 1] -- 1467
	else -- 1469
		return allEntries[1] -- 1469
	end -- 1466
end -- 1466
local _anon_func_5 = function(allEntries) -- 1509
	local _val_0 = allEntries.urlHandlerState -- 1509
	return "other" == _val_0 or "error" == _val_0 -- 1509
end -- 1509
do -- 1401
	local gamepadInputWindowFlags = { -- 1402
		"NoDecoration", -- 1402
		"NoSavedSettings", -- 1402
		"NoMove", -- 1402
		"NoScrollbar", -- 1402
		"NoScrollWithMouse", -- 1402
		"NoFocusOnAppearing", -- 1402
		"NoBringToFrontOnFocus" -- 1402
	} -- 1402
	local initFooter = true -- 1411
	local gamepadInputFocused = false -- 1412
	footerWindow = threadLoop(function() -- 1413
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1414
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1415
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1416
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1417
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1418
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1419
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1420
		if mobileMode then -- 1421
			return -- 1421
		end -- 1421
		local zh = useChinese -- 1422
		if HttpServer.wsConnectionCount > 0 then -- 1423
			return -- 1424
		end -- 1423
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1425
			if App.platform == "Emscripten" then -- 1426
				stop() -- 1428
			else -- 1430
				shutdownEngine() -- 1430
			end -- 1426
		end -- 1425
		do -- 1431
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1432
			if ctrl and Keyboard:isKeyDown("Q") then -- 1433
				stop() -- 1434
			end -- 1433
			if ctrl and Keyboard:isKeyDown("Z") then -- 1435
				reloadCurrentEntry() -- 1436
			end -- 1435
			if ctrl and Keyboard:isKeyDown(",") then -- 1437
				if showFooter then -- 1438
					showStats = not showStats -- 1438
				else -- 1438
					showStats = true -- 1438
				end -- 1438
				showFooter = true -- 1439
				config.showFooter = showFooter -- 1440
				config.showStats = showStats -- 1441
			end -- 1437
			if ctrl and Keyboard:isKeyDown(".") then -- 1442
				if showFooter then -- 1443
					showConsole = not showConsole -- 1443
				else -- 1443
					showConsole = true -- 1443
				end -- 1443
				showFooter = true -- 1444
				config.showFooter = showFooter -- 1445
				config.showConsole = showConsole -- 1446
			end -- 1442
			if ctrl and Keyboard:isKeyDown("/") then -- 1447
				showFooter = not showFooter -- 1448
				config.showFooter = showFooter -- 1449
			end -- 1447
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1450
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1451
			local currentIndex = nil -- 1452
			for i, entry in ipairs(allEntries) do -- 1453
				if currentEntry == entry then -- 1454
					currentIndex = i -- 1455
				end -- 1454
			end -- 1453
			if left then -- 1456
				allClear() -- 1457
				if currentIndex == nil then -- 1458
					currentIndex = #allEntries + 1 -- 1458
				end -- 1458
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1459
			end -- 1456
			if right then -- 1463
				allClear() -- 1464
				if currentIndex == nil then -- 1465
					currentIndex = 0 -- 1465
				end -- 1465
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1466
			end -- 1463
		end -- 1431
		if not showEntry then -- 1470
			return -- 1470
		end -- 1470
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1472
			reloadDevEntry() -- 1476
		end -- 1472
		if initFooter then -- 1477
			initFooter = false -- 1478
		end -- 1477
		local width, height -- 1480
		do -- 1480
			local _obj_0 = App.visualSize -- 1480
			width, height = _obj_0.width, _obj_0.height -- 1480
		end -- 1480
		if isInEntry then -- 1481
			gamepadInputFocused = false -- 1482
		else -- 1484
			SetNextWindowBgAlpha(0.0) -- 1484
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1485
			SetNextWindowPos(Vec2.zero, "Always") -- 1486
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1487
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1488
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1489
						if not gamepadInputFocused then -- 1490
							SetWindowFocus("DoraGamepadInput") -- 1491
							gamepadInputFocused = true -- 1492
						end -- 1490
					end) -- 1489
				end) -- 1488
			end) -- 1487
		end -- 1481
		if isInEntry or showFooter then -- 1494
			SetNextWindowSize(Vec2(width, 50)) -- 1495
			SetNextWindowPos(Vec2(0, height - 50)) -- 1496
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1497
				return PushStyleVar("WindowRounding", 0, function() -- 1498
					return Begin("Footer", windowFlags, function() -- 1499
						Separator() -- 1500
						if iconTex then -- 1501
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1502
								showStats = not showStats -- 1503
								config.showStats = showStats -- 1504
							end -- 1502
							SameLine() -- 1505
						end -- 1501
						if Button(">_", Vec2(30, 30)) then -- 1506
							showConsole = not showConsole -- 1507
							config.showConsole = showConsole -- 1508
						end -- 1506
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1509
							SameLine() -- 1510
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1511
								emit("AppURLHandler", "register") -- 1512
							end -- 1511
						end -- 1509
						if isInEntry and updateState.available then -- 1513
							SameLine() -- 1514
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1515
								allClear() -- 1516
								enterDemoEntry({ -- 1518
									entryName = "SelfUpdater", -- 1518
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1519
								}) -- 1517
							end -- 1515
						end -- 1513
						if not isInEntry then -- 1520
							SameLine() -- 1521
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1522
							local currentIndex = nil -- 1523
							for i, entry in ipairs(allEntries) do -- 1524
								if currentEntry == entry then -- 1525
									currentIndex = i -- 1526
								end -- 1525
							end -- 1524
							if currentIndex then -- 1527
								if currentIndex > 1 then -- 1528
									SameLine() -- 1529
									if Button("<<", Vec2(30, 30)) then -- 1530
										allClear() -- 1531
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1532
									end -- 1530
								end -- 1528
								if currentIndex < #allEntries then -- 1533
									SameLine() -- 1534
									if Button(">>", Vec2(30, 30)) then -- 1535
										allClear() -- 1536
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1537
									end -- 1535
								end -- 1533
							end -- 1527
							SameLine() -- 1538
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1539
								reloadCurrentEntry() -- 1540
							end -- 1539
							if back then -- 1541
								allClear() -- 1542
								isInEntry = true -- 1543
								currentEntry = nil -- 1544
							end -- 1541
						end -- 1520
					end) -- 1499
				end) -- 1498
			end) -- 1497
		end -- 1494
		if isInEntry then -- 1546
			local showURL = true -- 1547
			local webIDEWidth -- 1548
			do -- 1548
				local base -- 1549
				if updateState.available then -- 1549
					base = 460 -- 1549
				else -- 1549
					base = 360 -- 1549
				end -- 1549
				local extra = 35 -- 1550
				webIDEWidth = base + extra -- 1551
			end -- 1548
			if width < webIDEWidth then -- 1552
				showURL = false -- 1552
			end -- 1552
			SetNextWindowBgAlpha(0.0) -- 1553
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1554
			Begin("Web IDE", displayWindowFlags, function() -- 1555
				local pending = AuthSession.getPending() -- 1556
				if pending and os.time() >= pending.expiresAt then -- 1557
					pending = nil -- 1557
				end -- 1557
				local hovered = false -- 1558
				if not pending and showURL then -- 1559
					do -- 1560
						local url -- 1560
						if webStatus ~= nil then -- 1560
							url = webStatus.url -- 1560
						end -- 1560
						if url then -- 1560
							if isDesktop and not config.fullScreen then -- 1561
								if urlClicked then -- 1562
									BeginDisabled(function() -- 1563
										return Button(url) -- 1563
									end) -- 1563
								elseif Button(url) then -- 1564
									urlClicked = once(function() -- 1565
										return sleep(5) -- 1565
									end) -- 1565
									App:openURL("http://localhost:8866") -- 1566
								end -- 1562
							else -- 1568
								TextColored(descColor, url) -- 1568
							end -- 1561
						else -- 1570
							TextColored(descColor, zh and '不可用' or 'not available') -- 1570
						end -- 1560
					end -- 1560
					hovered = IsItemHovered() -- 1571
				else -- 1573
					TextColored(descColor, "(?)") -- 1573
					hovered = IsItemHovered() -- 1574
				end -- 1559
				SameLine() -- 1575
				local themeColor = App.themeColor -- 1576
				if pending then -- 1577
					if not pending.approved then -- 1578
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1579
						local ttl = pending.ttl or 1 -- 1580
						PushStyleColor("Text", themeColor, function() -- 1581
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1582
							hovered = hovered or IsItemHovered() -- 1583
						end) -- 1581
						SameLine() -- 1584
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1585
							AuthSession.approvePending(pending.sessionId) -- 1586
						end -- 1585
						if hovered then -- 1587
							return BeginTooltip(function() -- 1588
								return PushTextWrapPos(280, function() -- 1589
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1590
								end) -- 1589
							end) -- 1588
						end -- 1587
					end -- 1578
				else -- 1592
					PushStyleColor("Text", themeColor, function() -- 1592
						local code = getAuthCode() -- 1593
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1594
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1595
						hovered = hovered or IsItemHovered() -- 1596
					end) -- 1592
					if hovered then -- 1597
						return BeginTooltip(function() -- 1598
							return PushTextWrapPos(280, function() -- 1599
								local url -- 1600
								if webStatus ~= nil then -- 1600
									url = webStatus.url -- 1600
								end -- 1600
								if url then -- 1600
									local address -- 1601
									if showURL then -- 1601
										address = "Web IDE" -- 1601
									else -- 1601
										address = url -- 1601
									end -- 1601
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1602
								else -- 1604
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1604
								end -- 1600
							end) -- 1599
						end) -- 1598
					end -- 1597
				end -- 1577
			end) -- 1555
		end -- 1546
		if not isInEntry then -- 1605
			SetNextWindowSize(Vec2(50, 50)) -- 1606
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1607
			PushStyleColor("WindowBg", transparant, function() -- 1608
				return Begin("Show", displayWindowFlags, function() -- 1608
					if width >= 370 then -- 1609
						local changed -- 1610
						changed, showFooter = Checkbox("##dev", showFooter) -- 1610
						if changed then -- 1610
							config.showFooter = showFooter -- 1611
						end -- 1610
					end -- 1609
				end) -- 1608
			end) -- 1608
		end -- 1605
		if isInEntry or showFooter then -- 1613
			if showStats then -- 1614
				PushStyleVar("WindowRounding", 0, function() -- 1615
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1616
					SetNextWindowSize(Vec2(0, height - 50)) -- 1617
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1618
					config.showStats = showStats -- 1619
				end) -- 1615
			end -- 1614
			if showConsole then -- 1620
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1621
				return PushStyleVar("WindowRounding", 6, function() -- 1622
					return ShowConsole() -- 1623
				end) -- 1622
			end -- 1620
		end -- 1613
	end) -- 1413
end -- 1401
do -- 1626
	local MaxWidth <const> = 960 -- 1627
	local checkIdle -- 1632
	if (function() -- 1632
		local _val_0 = App.platform -- 1632
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1632
	end)() then -- 1632
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1633
		checkIdle = function() -- 1634
			local now = App.runningTime -- 1635
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1636
			local pending = AuthSession.getPending() -- 1637
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1638
				lastInput = now -- 1642
			end -- 1638
			lastPos, lastScroll = pos, scroll -- 1643
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1644
				return emit("AppWebIDEIdle") -- 1645
			end -- 1644
		end -- 1634
	end -- 1632
	local toolOpen = false -- 1647
	local filterText = nil -- 1648
	allEntries.anyEntryMatched = false -- 1649
	allEntries.match = function(name) -- 1650
		local res = not filterText or name:lower():match(filterText) -- 1651
		if res then -- 1652
			allEntries.anyEntryMatched = true -- 1652
		end -- 1652
		return res -- 1653
	end -- 1650
	allEntries.thinSep = function() -- 1655
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1655
			return ImGui.SeparatorText("") -- 1655
		end) -- 1655
	end -- 1655
	entryWindow = threadLoop(function() -- 1657
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1658
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1659
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1660
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1661
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1662
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1663
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1664
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1665
		local connected = syncWebIDEControl() -- 1666
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1668
			if not allEntries.pendingPackagePath then -- 1669
				local path = App:takeReceivedFile() -- 1670
				if path ~= "" then -- 1671
					allEntries.pendingPackagePath = path -- 1671
				end -- 1671
			end -- 1669
			if allEntries.pendingPackagePath then -- 1672
				allEntries.mobileControl.pendingUIMode = true -- 1672
			end -- 1672
		end -- 1668
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1674
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1675
			allEntries.mobileControl.pendingUIMode = nil -- 1676
			applyUIMode(nextMode) -- 1677
		end -- 1674
		if mobileMode and not connected then -- 1678
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1679
				local _list_0 = getMobileFeedEntries() -- 1680
				for _index_0 = 1, #_list_0 do -- 1680
					local entry = _list_0[_index_0] -- 1680
					if entry.fileName == allEntries.importFocusedFile then -- 1681
						feedHost:emit("RestoreFeedEntry", entry) -- 1682
						allEntries.importReveal = false -- 1683
						break -- 1684
					end -- 1681
				end -- 1680
			end -- 1679
			if isInEntry and not feedHost then -- 1685
				applyUIMode(true) -- 1685
			end -- 1685
			return -- 1686
		end -- 1678
		if App.fpsLimited ~= config.fpsLimited then -- 1687
			config.fpsLimited = App.fpsLimited -- 1688
		end -- 1687
		if App.targetFPS ~= config.targetFPS then -- 1689
			config.targetFPS = App.targetFPS -- 1690
		end -- 1689
		if View.vsync ~= config.vsync then -- 1691
			config.vsync = View.vsync -- 1692
		end -- 1691
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1693
			config.fixedFPS = Director.scheduler.fixedFPS -- 1694
		end -- 1693
		if Director.profilerSending ~= config.webProfiler then -- 1695
			config.webProfiler = Director.profilerSending -- 1696
		end -- 1695
		if urlClicked then -- 1697
			local _, result = coroutine.resume(urlClicked) -- 1698
			if result then -- 1699
				coroutine.close(urlClicked) -- 1700
				urlClicked = nil -- 1701
			end -- 1699
		end -- 1697
		if not isInEntry then -- 1702
			return -- 1702
		end -- 1702
		local zh = useChinese -- 1703
		local themeColor = App.themeColor -- 1704
		if connected then -- 1705
			if checkIdle then -- 1706
				emit("AppWebIDEIdle") -- 1706
			end -- 1706
			local width, height -- 1707
			do -- 1707
				local _obj_0 = App.visualSize -- 1707
				width, height = _obj_0.width, _obj_0.height -- 1707
			end -- 1707
			SetNextWindowBgAlpha(0.5) -- 1708
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1709
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1710
				Separator() -- 1711
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1712
				if iconTex then -- 1713
					Image(icon, Vec2(24, 24)) -- 1714
					SameLine() -- 1715
				end -- 1713
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1716
				TextColored(descColor, slogon) -- 1717
				return Separator() -- 1718
			end) -- 1710
			return -- 1719
		end -- 1705
		if not showEntry then -- 1720
			return -- 1720
		end -- 1720
		local fullWidth, height -- 1721
		do -- 1721
			local _obj_0 = App.visualSize -- 1721
			fullWidth, height = _obj_0.width, _obj_0.height -- 1721
		end -- 1721
		local width = math.min(MaxWidth, fullWidth) -- 1722
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1723
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1724
		SetNextWindowPos(Vec2.zero) -- 1725
		SetNextWindowBgAlpha(0) -- 1726
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1727
		do -- 1728
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1729
				return Begin("Dora Dev", windowFlags, function() -- 1730
					Dummy(Vec2(fullWidth - 20, 0)) -- 1731
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1732
					SameLine() -- 1733
					if Button(zh and "Go 模式" or "Go Mode") then -- 1734
						setUIMode("mobile") -- 1735
					end -- 1734
					if fullWidth >= 540 then -- 1736
						SameLine() -- 1737
						Dummy(Vec2(fullWidth - 540, 0)) -- 1738
						SameLine() -- 1739
						SetNextItemWidth(zh and -95 or -140) -- 1740
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1741
							"AutoSelectAll" -- 1741
						}) then -- 1741
							config.filter = filterBuf.text -- 1742
							allEntries.importFocusedFile = nil -- 1743
							allEntries.importReveal = false -- 1744
						end -- 1741
						SameLine() -- 1745
						if Button(zh and '下载' or 'Download') then -- 1746
							ImGui.OpenPopup("project-download") -- 1746
						end -- 1746
						ImGui.BeginPopup("project-download", function() -- 1747
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1748
								emit("RepositoryImport", nil) -- 1749
							end -- 1748
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1750
								allClear() -- 1751
								return enterDemoEntry({ -- 1753
									entryName = "ResourceDownloader", -- 1753
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1754
								}) -- 1752
							end -- 1750
						end) -- 1747
					end -- 1736
					return Separator() -- 1755
				end) -- 1730
			end) -- 1729
		end -- 1728
		allEntries.anyEntryMatched = false -- 1757
		SetNextWindowPos(Vec2(0, 50)) -- 1758
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1759
		local scrollbarSize <const> = 25 -- 1761
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1762
		do -- 1763
			return PushStyleColor("WindowBg", transparant, function() -- 1764
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1765
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1766
						return PushStyleVar("Alpha", 1, function() -- 1767
							return Begin("Content", windowFlags, function() -- 1768
								local DemoViewWidth <const> = 220 -- 1769
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1770
								if filterText then -- 1771
									filterText = filterText:lower() -- 1771
								end -- 1771
								if App.platform == "Emscripten" then -- 1772
									Dora.globals.webProjects.draw(zh, themeColor) -- 1773
									allEntries.anyEntryMatched = true -- 1774
								end -- 1772
								if #gamesInDev > 0 then -- 1775
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1776
									Columns(columns, false) -- 1777
									local realViewWidth = GetColumnWidth() - 50 -- 1778
									for _index_0 = 1, #gamesInDev do -- 1779
										local game = gamesInDev[_index_0] -- 1779
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1780
										local displayName = getEntryTitle(game) -- 1788
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1789
											allEntries.anyEntryMatched = true -- 1790
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1791
											SameLine() -- 1792
											if allEntries.importFocusedFile == fileName then -- 1793
												PushStyleColor("Text", themeColor, function() -- 1794
													return TextWrapped(displayName) -- 1794
												end) -- 1794
											else -- 1796
												TextWrapped(displayName) -- 1796
											end -- 1793
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1797
												ImGui.SetScrollHereY(0.5) -- 1798
												allEntries.importReveal = false -- 1799
											end -- 1797
											if columns > 1 then -- 1800
												if bannerFile and bannerTex then -- 1801
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1802
													local displayWidth <const> = realViewWidth -- 1803
													texHeight = displayWidth * texHeight / texWidth -- 1804
													texWidth = displayWidth -- 1805
													Dummy(Vec2.zero) -- 1806
													SameLine() -- 1807
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1808
												end -- 1801
											else -- 1810
												if bannerFile and bannerTex then -- 1810
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1811
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1812
													local sizing = 0.8 -- 1813
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1814
													texWidth = displayWidth * sizing -- 1815
													if texWidth > 500 then -- 1816
														sizing = 0.6 -- 1817
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1818
														texWidth = displayWidth * sizing -- 1819
													end -- 1816
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1820
													Dummy(Vec2(padding, 0)) -- 1821
													SameLine() -- 1822
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1823
												end -- 1810
											end -- 1800
											if game.needsBuild then -- 1824
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1825
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1826
												enterDemoEntry(game) -- 1827
											end -- 1824
											if #tests == 0 and #examples == 0 then -- 1828
												allEntries.thinSep() -- 1829
											end -- 1828
											NextColumn() -- 1830
										end -- 1789
										local showSep = false -- 1831
										if #examples > 0 then -- 1832
											local showExample = false -- 1833
											for _index_1 = 1, #examples do -- 1834
												local _des_0 = examples[_index_1] -- 1834
												local entryName = _des_0.entryName -- 1834
												if allEntries.match(entryName) then -- 1835
													showExample = true -- 1835
													break -- 1835
												end -- 1835
											end -- 1834
											if showExample then -- 1836
												showSep = true -- 1837
												Columns(1, false) -- 1838
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1839
												SameLine() -- 1840
												local opened -- 1841
												if (filterText ~= nil) then -- 1841
													opened = showExample -- 1841
												else -- 1841
													opened = false -- 1841
												end -- 1841
												if game.exampleOpen == nil then -- 1842
													game.exampleOpen = opened -- 1842
												end -- 1842
												SetNextItemOpen(game.exampleOpen) -- 1843
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1844
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1845
														Columns(maxColumns, false) -- 1846
														for _index_1 = 1, #examples do -- 1847
															local example = examples[_index_1] -- 1847
															local entryName = example.entryName -- 1848
															if not allEntries.match(entryName) then -- 1849
																goto _continue_0 -- 1849
															end -- 1849
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1850
																if Button(entryName, Vec2(-1, 40)) then -- 1851
																	enterDemoEntry(example) -- 1852
																end -- 1851
																return NextColumn() -- 1853
															end) -- 1850
															opened = true -- 1854
															::_continue_0:: -- 1848
														end -- 1847
													end) -- 1845
												end) -- 1844
												game.exampleOpen = opened -- 1855
											end -- 1836
										end -- 1832
										if #tests > 0 then -- 1856
											local showTest = false -- 1857
											for _index_1 = 1, #tests do -- 1858
												local _des_0 = tests[_index_1] -- 1858
												local entryName = _des_0.entryName -- 1858
												if allEntries.match(entryName) then -- 1859
													showTest = true -- 1859
													break -- 1859
												end -- 1859
											end -- 1858
											if showTest then -- 1860
												showSep = true -- 1861
												Columns(1, false) -- 1862
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1863
												SameLine() -- 1864
												local opened -- 1865
												if (filterText ~= nil) then -- 1865
													opened = showTest -- 1865
												else -- 1865
													opened = false -- 1865
												end -- 1865
												if game.testOpen == nil then -- 1866
													game.testOpen = opened -- 1866
												end -- 1866
												SetNextItemOpen(game.testOpen) -- 1867
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1868
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1869
														Columns(maxColumns, false) -- 1870
														for _index_1 = 1, #tests do -- 1871
															local test = tests[_index_1] -- 1871
															local entryName = test.entryName -- 1872
															if not allEntries.match(entryName) then -- 1873
																goto _continue_0 -- 1873
															end -- 1873
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1874
																if Button(entryName, Vec2(-1, 40)) then -- 1875
																	enterDemoEntry(test) -- 1876
																end -- 1875
																return NextColumn() -- 1877
															end) -- 1874
															opened = true -- 1878
															::_continue_0:: -- 1872
														end -- 1871
													end) -- 1869
												end) -- 1868
												game.testOpen = opened -- 1879
											end -- 1860
										end -- 1856
										if showSep then -- 1880
											Columns(1, false) -- 1881
											allEntries.thinSep() -- 1882
											Columns(columns, false) -- 1883
										end -- 1880
									end -- 1779
								end -- 1775
								if #doraTools > 0 then -- 1884
									local showTool = false -- 1885
									for _index_0 = 1, #doraTools do -- 1886
										local tool = doraTools[_index_0] -- 1886
										local displayName = getEntryTitle(tool) -- 1887
										if allEntries.match(displayName) then -- 1888
											showTool = true -- 1888
											break -- 1888
										end -- 1888
									end -- 1886
									if not showTool then -- 1889
										goto endEntry -- 1889
									end -- 1889
									Columns(1, false) -- 1890
									TextColored(themeColor, "Dora SSR:") -- 1891
									SameLine() -- 1892
									Text(zh and "开发支持" or "Development Support") -- 1893
									Separator() -- 1894
									if #doraTools > 0 then -- 1895
										local opened -- 1896
										if (filterText ~= nil) then -- 1896
											opened = showTool -- 1896
										else -- 1896
											opened = false -- 1896
										end -- 1896
										SetNextItemOpen(toolOpen) -- 1897
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1898
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1899
												Columns(maxColumns, false) -- 1900
												for _index_0 = 1, #doraTools do -- 1901
													local tool = doraTools[_index_0] -- 1901
													local displayName = getEntryTitle(tool) -- 1902
													if not allEntries.match(displayName) then -- 1903
														goto _continue_0 -- 1903
													end -- 1903
													if Button(displayName, Vec2(-1, 40)) then -- 1904
														enterDemoEntry(tool) -- 1905
													end -- 1904
													NextColumn() -- 1906
													::_continue_0:: -- 1902
												end -- 1901
												Columns(1, false) -- 1907
												opened = true -- 1908
											end) -- 1899
										end) -- 1898
										toolOpen = opened -- 1909
									end -- 1895
								end -- 1884
								::endEntry:: -- 1910
								if not allEntries.anyEntryMatched then -- 1911
									SetNextWindowBgAlpha(0) -- 1912
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1913
									Begin("Entries Not Found", displayWindowFlags, function() -- 1914
										Separator() -- 1915
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1916
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1917
										return Separator() -- 1918
									end) -- 1914
								end -- 1911
								Columns(1, false) -- 1919
								Dummy(Vec2(100, 80)) -- 1920
								ScrollWhenDraggingOnVoid() -- 1921
								if checkIdle then -- 1922
									return checkIdle() -- 1922
								end -- 1922
							end) -- 1768
						end) -- 1767
					end) -- 1766
				end) -- 1765
			end) -- 1764
		end -- 1763
	end) -- 1657
end -- 1626
if not (App.platform == "Emscripten") then -- 1927
	local sceneModuleCache = moduleCache -- 1928
	moduleCache = { } -- 1929
	webStatus = oldRequire("Script.Dev.WebServer") -- 1930
	moduleCache = sceneModuleCache -- 1931
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1932
		thread(function() -- 1933
			wait(function() -- 1934
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1934
			end) -- 1934
			if App.webIDEEnabled then -- 1935
				return emit("AppWebView", "/ide/show", true) -- 1935
			end -- 1935
		end) -- 1933
	end -- 1932
end -- 1927
local _anon_func_6 = function(saved) -- 1958
	local _val_0 = saved.kind -- 1958
	return "local" == _val_0 or "discover" == _val_0 -- 1958
end -- 1958
local _anon_func_7 = function(saved) -- 1962
	local _val_0 = saved.activeTab -- 1962
	return "local" == _val_0 or "discover" == _val_0 -- 1962
end -- 1962
local _anon_func_8 = function(webStatus) -- 2160
	if webStatus ~= nil then -- 2160
		return webStatus.url -- 2160
	end -- 2160
	return nil -- 2160
end -- 2160
startMobileUI = function() -- 1937
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1938
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1939
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1940
	local getMobileFeedResources -- 1941
	do -- 1941
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1941
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1941
	end -- 1941
	local loadCachedCatalog -- 1942
	do -- 1942
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1942
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1942
	end -- 1942
	local getResourceInstallPath, getInstalledCatalogResource -- 1943
	do -- 1943
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1943
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1943
	end -- 1943
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1944
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1945
	local feedOptions = nil -- 1946
	local mobileLaunchErrors = { } -- 1947
	local withMobileLaunchErrors -- 1948
	withMobileLaunchErrors = function(items) -- 1948
		for _index_0 = 1, #items do -- 1949
			local item = items[_index_0] -- 1949
			item.launchError = mobileLaunchErrors[item.id] -- 1950
		end -- 1949
		return items -- 1951
	end -- 1948
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1952
	local loadRememberedMobileFeedState -- 1953
	loadRememberedMobileFeedState = function() -- 1953
		local raw = rememberedMobileFeedData -- 1954
		if not (type(raw) == "string" and raw ~= "") then -- 1955
			return -- 1955
		end -- 1955
		local ok, saved = pcall(json.decode, raw) -- 1956
		if not (ok and type(saved) == "table") then -- 1957
			return -- 1957
		end -- 1957
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1958
			local state = { -- 1959
				activeTab = saved.kind -- 1959
			} -- 1959
			state[saved.kind] = saved -- 1960
			return state -- 1961
		end -- 1958
		local state = { -- 1962
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1962
		} -- 1962
		local _list_0 = { -- 1963
			"local", -- 1963
			"discover" -- 1963
		} -- 1963
		for _index_0 = 1, #_list_0 do -- 1963
			local kind = _list_0[_index_0] -- 1963
			local entry = saved[kind] -- 1964
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1965
				state[kind] = entry -- 1965
			end -- 1965
		end -- 1963
		return state -- 1966
	end -- 1953
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1967
		activeTab = "local" -- 1967
	} -- 1967
	local rememberMobileFeedEntry -- 1968
	rememberMobileFeedEntry = function(entry) -- 1968
		rememberedMobileFeedState.activeTab = entry.kind -- 1969
		rememberedMobileFeedState[entry.kind] = { -- 1971
			id = entry.id, -- 1971
			kind = entry.kind, -- 1972
			workDir = entry.workDir, -- 1973
			fileName = entry.fileName -- 1974
		} -- 1970
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1976
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1977
		local data = rememberedMobileFeedData -- 1978
		return thread(function() -- 1979
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1979
				{ -- 1979
					data -- 1979
				} -- 1979
			}) -- 1979
		end) -- 1979
	end -- 1968
	local restartMobileFeed -- 1980
	restartMobileFeed = function(entry) -- 1980
		if feedHost then -- 1981
			feedHost:removeFromParent(true) -- 1981
		end -- 1981
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1982
		local initialEntries = { } -- 1983
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1984
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1985
		feedOptions.initialEntries = initialEntries -- 1986
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1987
	end -- 1980
	local startMobilePlay -- 1988
	startMobilePlay = function(entry, resumeRemix) -- 1988
		if resumeRemix == nil then -- 1988
			resumeRemix = false -- 1988
		end -- 1988
		if HttpServer.wsConnectionCount > 0 then -- 1989
			return -- 1989
		end -- 1989
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1990
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1991
			if resumeRemix and remixHost and remixHost.parent then -- 1992
				remixHost.visible = true -- 1993
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1994
			else -- 1996
				restartMobileFeed(entry) -- 1996
			end -- 1992
			return -- 1997
		end -- 1990
		local originFeed = feedHost -- 1998
		local originRemix = resumeRemix and remixHost or nil -- 1999
		if originRemix then -- 2000
			originRemix.visible = false -- 2001
		else -- 2003
			if remixHost then -- 2003
				remixHost:removeFromParent(true) -- 2003
			end -- 2003
			remixHost = nil -- 2004
		end -- 2000
		mobileLaunchErrors[entry.id] = nil -- 2005
		entry.launchError = nil -- 2006
		local playActive = true -- 2007
		local playHost = nil -- 2008
		local restoreMobileFeed -- 2009
		restoreMobileFeed = function() -- 2009
			if not playActive then -- 2010
				return -- 2010
			end -- 2010
			playActive = false -- 2011
			if playHost and playHost.parent then -- 2013
				playHost:removeFromParent(true) -- 2013
			end -- 2013
			playHost = nil -- 2014
			if not isInEntry then -- 2015
				allClear() -- 2015
			end -- 2015
			isInEntry = true -- 2016
			currentEntry = nil -- 2017
			if originRemix and originRemix.parent and mobileMode then -- 2018
				originRemix.visible = true -- 2019
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2020
			else -- 2022
				return restartMobileFeed(entry) -- 2022
			end -- 2018
		end -- 2009
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2024
			onExit = function() -- 2024
				return restoreMobileFeed() -- 2024
			end, -- 2024
			onRuntimeError = function() -- 2025
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2026
				return restoreMobileFeed() -- 2027
			end -- 2025
		})) -- 2023
		return thread(function() -- 2029
			local launchEntry -- 2033
			if entry.projectKind then -- 2033
				launchEntry = { -- 2034
					fileName = entry.fileName, -- 2034
					workDir = entry.launchDir, -- 2034
					projectKind = entry.projectKind, -- 2034
					needsBuild = entry.needsBuild -- 2034
				} -- 2034
			else -- 2036
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2036
			end -- 2033
			local runId = allEntries.runId + 1 -- 2037
			local success, err = enterEntryAsync(launchEntry) -- 2038
			if not playActive then -- 2039
				return -- 2039
			end -- 2039
			if success and not err then -- 2040
				local transition = oldRequire("Script.Dev.RunTransition") -- 2041
				success, err = transition.waitForFrameAsync({ -- 2042
					getCurrentEntryStatus = getCurrentEntryStatus -- 2042
				}, runId) -- 2042
			end -- 2040
			if not playActive then -- 2043
				return -- 2043
			end -- 2043
			if success and not err then -- 2044
				if originFeed and originFeed.parent then -- 2045
					originFeed.visible = false -- 2045
				end -- 2045
				return -- 2046
			end -- 2044
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2047
			return restoreMobileFeed() -- 2048
		end) -- 2029
	end -- 1988
	feedOptions = { -- 2050
		takeReceivedFile = function() -- 2050
			if allEntries.pendingPackagePath then -- 2051
				local path = allEntries.pendingPackagePath -- 2052
				allEntries.pendingPackagePath = nil -- 2053
				return path -- 2054
			end -- 2051
			return App:takeReceivedFile() -- 2055
		end, -- 2050
		onSwitchMode = function() -- 2056
			if HttpServer.wsConnectionCount == 0 then -- 2056
				allEntries.mobileControl.pendingUIMode = false -- 2056
			end -- 2056
		end, -- 2056
		onShutdown = shutdownEngine, -- 2057
		deleteProject = function(entry) -- 2058
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2059
				return false -- 2059
			end -- 2059
			for _index_0 = 1, #gamesInDev do -- 2061
				local game = gamesInDev[_index_0] -- 2061
				local path = game.projectPath -- 2062
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2063
					goto _continue_0 -- 2063
				end -- 2063
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2064
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2065
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2066
					return false -- 2066
				end -- 2066
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2067
					return false -- 2067
				end -- 2067
				local trash = Path(Content.writablePath, ".trash") -- 2068
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2070
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2071
					return false -- 2071
				end -- 2071
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2072
					return false -- 2072
				end -- 2072
				if Content:exist(target) then -- 2073
					return false -- 2073
				end -- 2073
				if not Content:move(path, target) then -- 2074
					return false -- 2074
				end -- 2074
				updateEntries() -- 2075
				do -- 2076
					return true -- 2076
				end -- 2076
				::_continue_0:: -- 2062
			end -- 2061
			return false -- 2077
		end, -- 2058
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2078
		getLocalEntries = function(importedProjectPath) -- 2079
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2080
			feedOptions.dirtyProjectPath = nil -- 2081
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2082
			local cached = loadCachedCatalog() -- 2083
			if cached.success and cached.snapshot then -- 2084
				for _index_0 = 1, #items do -- 2085
					local entry = items[_index_0] -- 2085
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2086
					if resource then -- 2087
						entry.resource = resource -- 2088
						entry.catalogCommit = cached.snapshot.commit -- 2089
					end -- 2087
				end -- 2085
			end -- 2084
			return items -- 2090
		end, -- 2079
		syncDiscover = function(onProgress, onDone, force) -- 2091
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2091
		end, -- 2091
		getDiscoverEntries = function() -- 2092
			local cached = loadCachedCatalog() -- 2093
			if not (cached.success and cached.snapshot) then -- 2094
				return { } -- 2094
			end -- 2094
			local items = { } -- 2095
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2096
			for _index_0 = 1, #_list_0 do -- 2096
				local resource = _list_0[_index_0] -- 2096
				local installed = lifecycle.isMobileResourceReady(resource) -- 2097
				local installPath = getResourceInstallPath(resource.id) -- 2098
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2099
				items[#items + 1] = { -- 2101
					id = resource.id, -- 2101
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2102
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2103
					kind = "discover", -- 2104
					bannerFile = resource.bannerPath, -- 2105
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2106
					sourceUrl = resource.versions[1].sources[1].url, -- 2107
					workDir = installed and installPath or nil, -- 2108
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2109
					installed = installed, -- 2110
					importOnly = importOnly, -- 2111
					resource = resource, -- 2112
					catalogCommit = cached.snapshot.commit, -- 2113
					launchError = mobileLaunchErrors[resource.id] -- 2114
				} -- 2100
			end -- 2096
			return items -- 2116
		end, -- 2092
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2117
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2118
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2119
			end), repairIncomplete, isCanceled) -- 2118
		end, -- 2117
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2121
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2122
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2123
			end), isCanceled) -- 2122
		end, -- 2121
		createProject = function(name, language) -- 2125
			local result = projectCreate.createMobileProject(name, language) -- 2126
			if not result.success then -- 2127
				return result -- 2127
			end -- 2127
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2128
			for _index_0 = 1, #_list_0 do -- 2128
				local entry = _list_0[_index_0] -- 2128
				if entry.workDir == result.workDir then -- 2129
					return { -- 2130
						success = true, -- 2130
						entry = entry -- 2130
					} -- 2130
				end -- 2129
			end -- 2128
			return { -- 2131
				success = false, -- 2131
				error = "created-project-not-found" -- 2131
			} -- 2131
		end, -- 2125
		onPlay = function(entry) -- 2132
			return startMobilePlay(entry) -- 2132
		end, -- 2132
		onRemix = function(entry, createProject) -- 2133
			if HttpServer.wsConnectionCount > 0 then -- 2134
				return -- 2134
			end -- 2134
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2135
			local originFeed = feedHost -- 2136
			feedHost.visible = false -- 2137
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2139
				entry = entry, -- 2139
				createProject = createProject, -- 2140
				onProjectChanged = function(current) -- 2141
					feedOptions.dirtyProjectPath = current.workDir -- 2141
				end, -- 2141
				onBack = function() -- 2142
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2143
						if entry.workDir then -- 2144
							originFeed:emit("RestoreFeedEntry", entry) -- 2144
						end -- 2144
						originFeed.visible = true -- 2145
					end -- 2143
				end, -- 2142
				onPlay = function(current) -- 2146
					return startMobilePlay(current, true) -- 2146
				end -- 2146
			})) -- 2138
		end -- 2133
	} -- 2049
	if not (App.platform == "Emscripten") then -- 2149
		feedOptions.onOpenWebIDE = function() -- 2150
			if HttpServer.wsConnectionCount > 0 then -- 2151
				return -- 2151
			end -- 2151
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2152
			return trackMobileHost(panel.startMobileWebIDE({ -- 2154
				getState = function() -- 2154
					local code = getAuthCode() -- 2155
					local now = os.time() -- 2156
					local pending = AuthSession.getPending() -- 2157
					if pending and now >= pending.expiresAt then -- 2158
						pending = nil -- 2158
					end -- 2158
					return { -- 2160
						url = _anon_func_8(webStatus), -- 2160
						pin = code, -- 2161
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2162
						pending = pending -- 2163
					} -- 2159
				end, -- 2154
				approve = AuthSession.approvePending -- 2165
			})) -- 2153
		end -- 2150
	end -- 2149
	return restartMobileFeed() -- 2167
end -- 1937
if mobileMode then -- 2169
	applyUIMode(true) -- 2169
end -- 2169
return _module_0 -- 1
