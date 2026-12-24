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
local _anon_func_1 = function(_with_0) -- 993
	local _val_0 = App.platform -- 993
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 993
end -- 993
setupEventHandlers = function() -- 937
	local _with_0 = Director.postNode -- 938
	if App.platform == "Windows" then -- 939
		_with_0:gslot("AppURLHandlerState", function(state) -- 940
			allEntries.urlHandlerState = state -- 941
			if state == "missing" then -- 942
				return emit("AppURLHandler", "register") -- 942
			end -- 942
		end) -- 940
		emit("AppURLHandler", "query") -- 943
	end -- 939
	_with_0:onAppEvent(function(eventType) -- 944
		if "Quit" == eventType then -- 945
			quit = true -- 946
			allClear() -- 947
			return clearTempFiles() -- 948
		elseif "Shutdown" == eventType then -- 949
			return stop() -- 950
		end -- 944
	end) -- 944
	_with_0:onAppChange(function(settingName) -- 951
		if "Theme" == settingName then -- 952
			config.themeColor = App.themeColor:toARGB() -- 953
		elseif "Locale" == settingName then -- 954
			config.locale = App.locale -- 955
			updateLocale() -- 956
			return teal.clear(true) -- 957
		elseif "FullScreen" == settingName then -- 958
			if isDesktop and isInEntry then -- 960
				config.fullScreen = App.fullScreen -- 960
			end -- 960
		elseif "Size" == settingName or "Position" == settingName then -- 961
			if isDesktop and not App.fullScreen and not config.fullScreen then -- 962
				if "Position" == settingName then -- 964
					local _obj_0 = App.winPosition -- 964
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 964
				elseif "Size" == settingName then -- 965
					local _obj_0 = App.winSize -- 966
					config.winWidth, config.winHeight = _obj_0.width, _obj_0.height -- 966
				end -- 963
			end -- 962
		end -- 951
	end) -- 951
	_with_0:onAppWS(function(event) -- 967
		if event.type == "Close" then -- 968
			if HttpServer.wsConnectionCount == 0 then -- 969
				updateEntries() -- 970
			end -- 969
			return -- 971
		end -- 968
		if not (event.type == "Receive") then -- 972
			return -- 972
		end -- 972
		local data = json.decode(event.msg) -- 973
		if not data then -- 974
			return -- 974
		end -- 974
		local _exp_0 = data.name -- 975
		if "SearchFiles" == _exp_0 then -- 976
			return handleSearchFiles(data) -- 977
		elseif "SearchFilesStop" == _exp_0 then -- 978
			if data.id == nil or data.id == activeSearchId then -- 979
				activeSearchId = 0 -- 980
			end -- 979
		end -- 975
	end) -- 967
	_with_0:slot("UpdateEntries", function() -- 981
		return updateEntries() -- 981
	end) -- 981
	_with_0:gslot("RepositoryImport", function(repository) -- 982
		return Director.systemScheduler:schedule(once(function() -- 983
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 984
				local importIDE = oldRequire("Dev.ImportIDE") -- 985
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 986
			end -- 984
			if mobileMode then -- 989
				clearMobileUI() -- 989
			end -- 989
			allClear() -- 990
			if _anon_func_1(_with_0) and App.webIDEEnabled then -- 993
				emit("AppWebView", "/ide/hide", false) -- 993
			end -- 993
			return enterEntryAsync({ -- 995
				entryName = "RepositoryImporter", -- 995
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 996
				runKind = "tool", -- 997
				argument = repository -- 998
			}) -- 994
		end)) -- 983
	end) -- 982
	_with_0:gslot("RepositoryImported", function() -- 1000
		return updateEntries() -- 1000
	end) -- 1000
	_with_0:gslot("RepositoryImportRun", function(file, root) -- 1001
		return Director.systemScheduler:schedule(once(function() -- 1002
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 1003
				return -- 1003
			end -- 1003
			local project -- 1004
			if file then -- 1004
				project = Director:findProjectEntry(file, false, true) -- 1004
			end -- 1004
			if root then -- 1005
				project = project or Director:findProjectEntry(root, true, true) -- 1005
			end -- 1005
			if project and project.needsBuild then -- 1006
				project = Director:findProjectEntry(project.root, false) -- 1007
				if not (project and project.kind == "dora") then -- 1008
					project = nil -- 1008
				end -- 1008
			end -- 1006
			if not project then -- 1009
				return Log("Warn", "No runnable project entry was found. Build the project before running.") -- 1009
			end -- 1009
			allEntries.importRestoreIDE = false -- 1010
			allClear() -- 1011
			return thread(function() -- 1012
				return enterEntryAsync({ -- 1012
					entryName = Path:getName(project.root), -- 1012
					fileName = project.file, -- 1012
					workDir = project.root, -- 1012
					projectRoot = project.root, -- 1012
					projectKind = project.kind, -- 1012
					runKind = "project" -- 1012
				}) -- 1012
			end) -- 1012
		end)) -- 1002
	end) -- 1001
	_with_0:gslot("RepositoryImportDone", function() -- 1013
		return Director.systemScheduler:schedule(once(function() -- 1014
			stop() -- 1015
			if allEntries.importRestoreIDE then -- 1016
				allEntries.importRestoreIDE = false -- 1017
				return emit("AppWebView", "/ide/show", true) -- 1018
			end -- 1016
		end)) -- 1014
	end) -- 1013
	_with_0:gslot("RepositoryImportReveal", function(file, root) -- 1019
		return Director.systemScheduler:schedule(once(function() -- 1020
			stop() -- 1021
			updateEntries() -- 1022
			local project = Director:findProjectEntry(root or file, true, true) -- 1023
			allEntries.importFocusedFile = project and project.file or file -- 1024
			allEntries.importReveal = true -- 1025
		end)) -- 1020
	end) -- 1019
	return _with_0 -- 938
end -- 937
setupEventHandlers() -- 1028
clearTempFiles() -- 1029
local downloadFile -- 1031
downloadFile = function(url, target) -- 1031
	return Director.systemScheduler:schedule(once(function() -- 1031
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1032
			if quit then -- 1033
				return true -- 1033
			end -- 1033
			emit("AppWS", "Send", json.encode({ -- 1035
				name = "Download", -- 1035
				url = url, -- 1035
				status = "downloading", -- 1035
				progress = current / total -- 1036
			})) -- 1034
			return false -- 1032
		end) -- 1032
		return emit("AppWS", "Send", json.encode(success and { -- 1039
			name = "Download", -- 1039
			url = url, -- 1039
			status = "completed", -- 1039
			progress = 1.0 -- 1040
		} or { -- 1042
			name = "Download", -- 1042
			url = url, -- 1042
			status = "failed", -- 1042
			progress = 0.0 -- 1043
		})) -- 1038
	end)) -- 1031
end -- 1031
_module_0["downloadFile"] = downloadFile -- 1031
local _anon_func_2 = function(_with_0, err, fontSize, width) -- 1104
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1104
	label.alignment = "Left" -- 1105
	label.textWidth = width - fontSize -- 1106
	label.text = err -- 1107
	return label -- 1104
end -- 1104
enterEntryAsync = function(entry) -- 1046
	allEntries.runId = allEntries.runId + 1 -- 1047
	local launchRunId = allEntries.runId -- 1048
	isInEntry = false -- 1049
	App.idled = false -- 1050
	emit(Profiler.EventName, "ClearLoader") -- 1051
	currentEntry = entry -- 1052
	local file, workDir, kind = entry.fileName, entry.workDir, entry.projectKind -- 1053
	sleep() -- 1054
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1055
		return false, "superseded" -- 1055
	end -- 1055
	local success, failure = xpcall(function() -- 1056
		if workDir == nil then -- 1057
			workDir = entry.projectPath or Path:getPath(file) -- 1057
		end -- 1057
		if entry.needsBuild then -- 1058
			local project = assert(Director:findProjectEntry(workDir), "Build the project before starting it.") -- 1059
			file, workDir, kind = project.file, project.root, project.kind -- 1060
		end -- 1058
		local _list_0 = GetProjectSearchPaths(workDir) -- 1061
		for _index_0 = 1, #_list_0 do -- 1061
			local directory = _list_0[_index_0] -- 1061
			Content:insertSearchPath(1, directory) -- 1062
		end -- 1061
		if kind and (kind ~= "dora" or Path:getExt(file) == "wasm") then -- 1063
			local ok, message = Director:runProjectGame(file) -- 1064
			if not ok then -- 1065
				error(message or "Could not start the project.") -- 1065
			end -- 1065
		else -- 1067
			local result -- 1067
			if kind and Path:getExt(file) == "yue" then -- 1067
				result = dofile(file) -- 1068
			else -- 1070
				result = require(file) -- 1070
			end -- 1067
			if "function" == type(result) then -- 1071
				result(entry.argument) -- 1071
			end -- 1071
		end -- 1063
		return nil -- 1072
	end, function(msg) -- 1072
		return debug.traceback(msg) -- 1074
	end) -- 1056
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1075
		return false, "superseded" -- 1075
	end -- 1075
	if not success then -- 1076
		local err = failure -- 1077
		Log("Error", err) -- 1078
		allClear() -- 1079
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1080
		local viewWidth, viewHeight -- 1081
		do -- 1081
			local _obj_0 = View.size -- 1081
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1081
		end -- 1081
		local width, height = viewWidth - 20, viewHeight - 20 -- 1082
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1083
		Director.ui:addChild((function() -- 1084
			local root = AlignNode() -- 1084
			do -- 1085
				local _obj_0 = App.bufferSize -- 1085
				width, height = _obj_0.width, _obj_0.height -- 1085
			end -- 1085
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1086
			root:onAppChange(function(settingName) -- 1087
				if settingName == "Size" then -- 1087
					do -- 1088
						local _obj_0 = App.bufferSize -- 1088
						width, height = _obj_0.width, _obj_0.height -- 1088
					end -- 1088
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1089
				end -- 1087
			end) -- 1087
			root:addChild((function() -- 1090
				local _with_0 = ScrollArea({ -- 1091
					width = width, -- 1091
					height = height, -- 1092
					paddingX = 0, -- 1093
					paddingY = 50, -- 1094
					viewWidth = height, -- 1095
					viewHeight = height -- 1096
				}) -- 1090
				root:onAlignLayout(function(w, h) -- 1098
					_with_0.position = Vec2(w / 2, h / 2) -- 1099
					w = w - 20 -- 1100
					h = h - 20 -- 1101
					_with_0.view.children.first.textWidth = w - fontSize -- 1102
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1103
				end) -- 1098
				_with_0.view:addChild(_anon_func_2(_with_0, err, fontSize, width)) -- 1104
				return _with_0 -- 1090
			end)()) -- 1090
			return root -- 1084
		end)()) -- 1084
	end -- 1076
	return success, failure -- 1108
end -- 1046
_module_0["enterEntryAsync"] = enterEntryAsync -- 1046
local enterDemoEntry -- 1110
enterDemoEntry = function(entry) -- 1110
	return thread(function() -- 1110
		return enterEntryAsync(entry) -- 1110
	end) -- 1110
end -- 1110
local reloadCurrentEntry -- 1112
reloadCurrentEntry = function() -- 1112
	if currentEntry then -- 1113
		allClear() -- 1114
		return enterDemoEntry(currentEntry) -- 1115
	end -- 1113
end -- 1112
Director.clearColor = Color(0xff1a1a1a) -- 1117
local descColor = Color(0xffa1a1a1) -- 1118
local extraOperations -- 1121
do -- 1121
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1122
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1123
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1124
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1125
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1126
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1127
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1128
	local backendValues = { -- 1129
		"auto", -- 1129
		"d3d12", -- 1129
		"opengl" -- 1129
	} -- 1129
	local methodValues = { -- 1130
		"auto", -- 1130
		"forward_plus", -- 1130
		"mobile", -- 1130
		"gl_compatibility" -- 1130
	} -- 1130
	local choiceIndex -- 1131
	choiceIndex = function(values, value) -- 1131
		for i, item in ipairs(values) do -- 1132
			if item == value then -- 1133
				return i -- 1133
			end -- 1133
		end -- 1132
		return 1 -- 1134
	end -- 1131
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1135
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1136
	local ossLicenses = nil -- 1137
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1138
	local workspaceState = { -- 1139
		failedSetFolder = false, -- 1139
		copyPathFeedbackUntil = 0 -- 1139
	} -- 1139
	local statusFlags = { -- 1140
		"NoResize", -- 1140
		"NoMove", -- 1140
		"NoCollapse", -- 1140
		"AlwaysAutoResize", -- 1140
		"NoSavedSettings" -- 1140
	} -- 1140
	extraOperations = function() -- 1147
		local zh = useChinese -- 1148
		if isDesktop then -- 1149
			if windowsRenderer then -- 1150
				local _, active = windowsRenderer() -- 1151
				do -- 1152
					local changed, index = ImGui.Combo(zh and "图形后端" or "Graphics Backend", choiceIndex(backendValues, config.windowsRenderer), { -- 1152
						zh and "自动" or "Auto", -- 1152
						"D3D12", -- 1152
						"OpenGL" -- 1152
					}) -- 1152
					if changed then -- 1152
						config.windowsRenderer = backendValues[index] -- 1153
					end -- 1152
				end -- 1152
				do -- 1154
					local changed, index = ImGui.Combo(zh and "Godot 渲染模式" or "Godot Rendering Method", choiceIndex(methodValues, config.godotRenderingMethod), { -- 1154
						zh and "跟随工程" or "Project", -- 1154
						"Forward+", -- 1154
						"Mobile", -- 1154
						"Compatibility" -- 1154
					}) -- 1154
					if changed then -- 1154
						config.godotRenderingMethod = methodValues[index] -- 1155
						GodotNode.renderingMethod = config.godotRenderingMethod -- 1156
					end -- 1154
				end -- 1154
				TextColored(descColor, zh and "当前使用 " .. tostring(active) .. "，修改后重启生效" or "Active: " .. tostring(active) .. ". Restart Dora to apply.") -- 1157
			end -- 1150
			local alwaysOnTop = config.alwaysOnTop -- 1158
			do -- 1159
				local changed -- 1159
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1159
				if changed then -- 1159
					App.alwaysOnTop = alwaysOnTop -- 1160
					config.alwaysOnTop = alwaysOnTop -- 1161
				end -- 1159
			end -- 1159
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1162
			do -- 1163
				local changed -- 1163
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1163
				if changed then -- 1163
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1164
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1165
				end -- 1163
			end -- 1163
			SameLine() -- 1166
			TextColored(descColor, "(?)") -- 1167
			if IsItemHovered() then -- 1168
				BeginTooltip(function() -- 1169
					return PushTextWrapPos(360, function() -- 1170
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1171
					end) -- 1170
				end) -- 1169
			end -- 1168
		end -- 1149
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1186
		do -- 1190
			local changed -- 1190
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1190
			if changed then -- 1190
				config.showPreview = showPreview -- 1191
				updateEntries() -- 1192
				if not showPreview then -- 1193
					thread(function() -- 1194
						collectgarbage() -- 1195
						return Cache:removeUnused("Texture") -- 1196
					end) -- 1194
				end -- 1193
			end -- 1190
		end -- 1190
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1197
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1198
			if changed then -- 1198
				config.webIDEEnabled = webIDEEnabled -- 1199
				App.webIDEEnabled = webIDEEnabled -- 1200
			end -- 1198
		end -- 1197
		do -- 1201
			local themeColor = App.themeColor -- 1202
			local writablePath = config.writablePath -- 1203
			SeparatorText(zh and "工作目录" or "Workspace") -- 1204
			PushTextWrapPos(400, function() -- 1205
				return TextColored(themeColor, writablePath) -- 1206
			end) -- 1205
			if not isDesktop then -- 1207
				goto skipSetting -- 1207
			end -- 1207
			if Button(zh and "复制路径" or "Copy Path") then -- 1208
				App:setClipboardText(writablePath) -- 1209
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1210
			end -- 1208
			SameLine() -- 1211
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1212
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1213
					workspaceState.missingWorkspace = nil -- 1214
					if App.platform == "Windows" then -- 1215
						App:openURL(writablePath) -- 1216
					else -- 1218
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1218
							return string.format("%%%02X", char:byte()) -- 1218
						end) -- 1218
						App:openURL("file://" .. encodedPath) -- 1219
					end -- 1215
				else -- 1221
					workspaceState.missingWorkspace = writablePath -- 1221
				end -- 1213
			end -- 1212
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1222
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1223
			end -- 1222
			if workspaceState.missingWorkspace ~= writablePath then -- 1224
				workspaceState.missingWorkspace = nil -- 1224
			end -- 1224
			if workspaceState.missingWorkspace then -- 1225
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1226
			end -- 1225
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1227
			if Button(zh and "改变目录" or "Set Folder") then -- 1228
				chooseWorkspace(function(result) -- 1229
					if result.code == "INVALID_WORKSPACE" then -- 1230
						workspaceState.failedSetFolder = true -- 1230
					end -- 1230
				end) -- 1229
			end -- 1228
			if workspaceState.failedSetFolder then -- 1231
				workspaceState.failedSetFolder = false -- 1232
				OpenPopup(popupName) -- 1233
			end -- 1231
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1234
			BeginPopupModal(popupName, statusFlags, function() -- 1235
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1236
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1237
					return CloseCurrentPopup() -- 1238
				end -- 1237
			end) -- 1235
			SameLine() -- 1239
			if Button(zh and "使用默认" or "Use Default") then -- 1240
				setWorkspace(Content.appPath) -- 1241
			end -- 1240
			Separator() -- 1242
			::skipSetting:: -- 1243
		end -- 1201
		renderAgentStorage(zh) -- 1244
		if isOSSLicenseExist then -- 1245
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1246
				if not ossLicenses then -- 1247
					local licenseText = Content:load("LICENSES") -- 1248
					if licenseText then -- 1248
						local GSplit -- 1249
						do -- 1249
							local _obj_0 = require("Utils") -- 1249
							GSplit = _obj_0.GSplit -- 1249
						end -- 1249
						ossLicenses = { } -- 1250
						licenseText = licenseText:gsub("\r\n", "\n") -- 1251
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1252
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1253
							if name then -- 1253
								ossLicenses[#ossLicenses + 1] = { -- 1254
									name, -- 1254
									text -- 1254
								} -- 1254
							end -- 1253
						end -- 1252
					end -- 1248
				end -- 1247
				if ossLicenses then -- 1255
					OpenPopup(ossLicensePopup) -- 1255
				end -- 1255
			end -- 1246
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1256
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1257
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1258
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1259
				return BeginPopupModal(ossLicensePopup, true, { -- 1262
					"NoSavedSettings" -- 1262
				}, function() -- 1263
					for _index_0 = 1, #ossLicenses do -- 1264
						local _des_0 = ossLicenses[_index_0] -- 1264
						local firstLine, text = _des_0[1], _des_0[2] -- 1264
						local name, license = firstLine:match("(.+): (.+)") -- 1266
						if name then -- 1266
							TextColored(themeColor, name) -- 1267
							SameLine() -- 1268
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1269
								return TextWrapped(text) -- 1269
							end) -- 1269
						end -- 1266
					end -- 1264
				end) -- 1259
			end) -- 1259
		end -- 1245
		if not App.debugging then -- 1272
			return -- 1272
		end -- 1272
		return TreeNode(zh and "开发操作" or "Development", function() -- 1273
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1274
				OpenPopup("build") -- 1274
			end -- 1274
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1275
				return BeginPopup("build", function() -- 1275
					if Selectable(zh and "编译" or "Compile") then -- 1276
						doCompile(false) -- 1276
					end -- 1276
					Separator() -- 1277
					if Selectable(zh and "压缩" or "Minify") then -- 1278
						doCompile(true) -- 1278
					end -- 1278
					Separator() -- 1279
					if Selectable(zh and "清理" or "Clean") then -- 1280
						return doClean() -- 1280
					end -- 1280
				end) -- 1275
			end) -- 1275
			if isInEntry then -- 1281
				if waitForWebStart then -- 1282
					BeginDisabled(function() -- 1283
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1283
					end) -- 1283
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1284
					reloadDevEntry() -- 1285
				end -- 1282
			end -- 1281
			do -- 1286
				local changed -- 1286
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1286
				if changed then -- 1286
					View.scale = scaleContent and screenScale or 1 -- 1287
				end -- 1286
			end -- 1286
			do -- 1288
				local changed -- 1288
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1288
				if changed then -- 1288
					config.engineDev = engineDev -- 1289
				end -- 1288
			end -- 1288
			do -- 1290
				local changed -- 1290
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1290
				if changed then -- 1290
					config.webIDETourCompleted = webIDETourCompleted -- 1291
				end -- 1290
			end -- 1290
			if testingThread then -- 1292
				return BeginDisabled(function() -- 1293
					return Button(zh and "开始自动测试" or "Test automatically") -- 1293
				end) -- 1293
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1294
				testingThread = thread(function() -- 1295
					local _ <close> = setmetatable({ }, { -- 1296
						__close = function() -- 1296
							allClear() -- 1297
							testingThread = nil -- 1298
							isInEntry = true -- 1299
							currentEntry = nil -- 1300
							return print("Testing done!") -- 1301
						end -- 1296
					}) -- 1296
					for _, entry in ipairs(allEntries) do -- 1302
						allClear() -- 1303
						print("Start " .. tostring(entry.entryName)) -- 1304
						enterDemoEntry(entry) -- 1305
						sleep(2) -- 1306
						print("Stop " .. tostring(entry.entryName)) -- 1307
					end -- 1302
				end) -- 1295
			end -- 1292
		end) -- 1273
	end -- 1147
end -- 1121
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1309
local iconTex = nil -- 1310
Director.systemScheduler:schedule(once(function() -- 1311
	if Cache:loadAsync(icon) then -- 1311
		iconTex = Texture2D(icon) -- 1311
	end -- 1311
end)) -- 1311
local webStatus = nil -- 1313
local urlClicked = nil -- 1314
local authCode = string.format("%06d", math.random(0, 999999)) -- 1316
local authCodeExpiresAt = os.time() + 30.0 -- 1318
local invalidateAuthCode -- 1319
invalidateAuthCode = function() -- 1319
	authCode = string.format("%06d", math.random(0, 999999)) -- 1320
	authCodeExpiresAt = os.time() + 30.0 -- 1321
end -- 1319
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1319
local getAuthCode -- 1322
getAuthCode = function() -- 1322
	if os.time() >= authCodeExpiresAt then -- 1323
		invalidateAuthCode() -- 1323
	end -- 1323
	return authCode -- 1324
end -- 1322
_module_0["getAuthCode"] = getAuthCode -- 1322
local AuthSession -- 1326
do -- 1326
	local pending = nil -- 1327
	local session = nil -- 1328
	AuthSession = { -- 1330
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1330
			pending = { -- 1332
				sessionId = sessionId, -- 1332
				confirmCode = confirmCode, -- 1333
				expiresAt = expiresAt, -- 1334
				ttl = ttl, -- 1335
				approved = false -- 1336
			} -- 1331
		end, -- 1330
		getPending = function() -- 1338
			return pending -- 1338
		end, -- 1338
		approvePending = function(sessionId) -- 1340
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1341
				pending.approved = true -- 1342
				return true -- 1343
			end -- 1341
			return false -- 1344
		end, -- 1340
		clearPending = function() -- 1346
			pending = nil -- 1346
		end, -- 1346
		setSession = function(sessionId, sessionSecret) -- 1348
			session = { -- 1350
				sessionId = sessionId, -- 1350
				sessionSecret = sessionSecret -- 1351
			} -- 1349
		end, -- 1348
		getSession = function() -- 1353
			return session -- 1353
		end -- 1353
	} -- 1329
end -- 1326
_module_0["AuthSession"] = AuthSession -- 1326
local transparant = Color(0x0) -- 1356
local windowFlags = { -- 1357
	"NoTitleBar", -- 1357
	"NoResize", -- 1357
	"NoMove", -- 1357
	"NoCollapse", -- 1357
	"NoSavedSettings", -- 1357
	"NoFocusOnAppearing", -- 1357
	"NoBringToFrontOnFocus" -- 1357
} -- 1357
local statusFlags = { -- 1366
	"NoTitleBar", -- 1366
	"NoResize", -- 1366
	"NoMove", -- 1366
	"NoCollapse", -- 1366
	"AlwaysAutoResize", -- 1366
	"NoSavedSettings" -- 1366
} -- 1366
local displayWindowFlags = { -- 1374
	"NoDecoration", -- 1374
	"NoSavedSettings", -- 1374
	"NoMove", -- 1374
	"NoScrollWithMouse", -- 1374
	"AlwaysAutoResize", -- 1374
	"NoFocusOnAppearing" -- 1374
} -- 1374
local shutdownEngine -- 1382
shutdownEngine = function() -- 1382
	allClear() -- 1383
	App.devMode = false -- 1384
	return App:shutdown() -- 1385
end -- 1382
local _anon_func_3 = function(allEntries, currentIndex) -- 1446
	if currentIndex > 1 then -- 1446
		return allEntries[currentIndex - 1] -- 1447
	else -- 1449
		return allEntries[#allEntries] -- 1449
	end -- 1446
end -- 1446
local _anon_func_4 = function(allEntries, currentIndex) -- 1453
	if currentIndex < #allEntries then -- 1453
		return allEntries[currentIndex + 1] -- 1454
	else -- 1456
		return allEntries[1] -- 1456
	end -- 1453
end -- 1453
local _anon_func_5 = function(allEntries) -- 1496
	local _val_0 = allEntries.urlHandlerState -- 1496
	return "other" == _val_0 or "error" == _val_0 -- 1496
end -- 1496
do -- 1388
	local gamepadInputWindowFlags = { -- 1389
		"NoDecoration", -- 1389
		"NoSavedSettings", -- 1389
		"NoMove", -- 1389
		"NoScrollbar", -- 1389
		"NoScrollWithMouse", -- 1389
		"NoFocusOnAppearing", -- 1389
		"NoBringToFrontOnFocus" -- 1389
	} -- 1389
	local initFooter = true -- 1398
	local gamepadInputFocused = false -- 1399
	footerWindow = threadLoop(function() -- 1400
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1401
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1402
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1403
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1404
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1405
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1406
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1407
		if mobileMode then -- 1408
			return -- 1408
		end -- 1408
		local zh = useChinese -- 1409
		if HttpServer.wsConnectionCount > 0 then -- 1410
			return -- 1411
		end -- 1410
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1412
			if App.platform == "Emscripten" then -- 1413
				stop() -- 1415
			else -- 1417
				shutdownEngine() -- 1417
			end -- 1413
		end -- 1412
		do -- 1418
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1419
			if ctrl and Keyboard:isKeyDown("Q") then -- 1420
				stop() -- 1421
			end -- 1420
			if ctrl and Keyboard:isKeyDown("Z") then -- 1422
				reloadCurrentEntry() -- 1423
			end -- 1422
			if ctrl and Keyboard:isKeyDown(",") then -- 1424
				if showFooter then -- 1425
					showStats = not showStats -- 1425
				else -- 1425
					showStats = true -- 1425
				end -- 1425
				showFooter = true -- 1426
				config.showFooter = showFooter -- 1427
				config.showStats = showStats -- 1428
			end -- 1424
			if ctrl and Keyboard:isKeyDown(".") then -- 1429
				if showFooter then -- 1430
					showConsole = not showConsole -- 1430
				else -- 1430
					showConsole = true -- 1430
				end -- 1430
				showFooter = true -- 1431
				config.showFooter = showFooter -- 1432
				config.showConsole = showConsole -- 1433
			end -- 1429
			if ctrl and Keyboard:isKeyDown("/") then -- 1434
				showFooter = not showFooter -- 1435
				config.showFooter = showFooter -- 1436
			end -- 1434
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1437
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1438
			local currentIndex = nil -- 1439
			for i, entry in ipairs(allEntries) do -- 1440
				if currentEntry == entry then -- 1441
					currentIndex = i -- 1442
				end -- 1441
			end -- 1440
			if left then -- 1443
				allClear() -- 1444
				if currentIndex == nil then -- 1445
					currentIndex = #allEntries + 1 -- 1445
				end -- 1445
				enterDemoEntry(_anon_func_3(allEntries, currentIndex)) -- 1446
			end -- 1443
			if right then -- 1450
				allClear() -- 1451
				if currentIndex == nil then -- 1452
					currentIndex = 0 -- 1452
				end -- 1452
				enterDemoEntry(_anon_func_4(allEntries, currentIndex)) -- 1453
			end -- 1450
		end -- 1418
		if not showEntry then -- 1457
			return -- 1457
		end -- 1457
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1459
			reloadDevEntry() -- 1463
		end -- 1459
		if initFooter then -- 1464
			initFooter = false -- 1465
		end -- 1464
		local width, height -- 1467
		do -- 1467
			local _obj_0 = App.visualSize -- 1467
			width, height = _obj_0.width, _obj_0.height -- 1467
		end -- 1467
		if isInEntry then -- 1468
			gamepadInputFocused = false -- 1469
		else -- 1471
			SetNextWindowBgAlpha(0.0) -- 1471
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1472
			SetNextWindowPos(Vec2.zero, "Always") -- 1473
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1474
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1475
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1476
						if not gamepadInputFocused then -- 1477
							SetWindowFocus("DoraGamepadInput") -- 1478
							gamepadInputFocused = true -- 1479
						end -- 1477
					end) -- 1476
				end) -- 1475
			end) -- 1474
		end -- 1468
		if isInEntry or showFooter then -- 1481
			SetNextWindowSize(Vec2(width, 50)) -- 1482
			SetNextWindowPos(Vec2(0, height - 50)) -- 1483
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1484
				return PushStyleVar("WindowRounding", 0, function() -- 1485
					return Begin("Footer", windowFlags, function() -- 1486
						Separator() -- 1487
						if iconTex then -- 1488
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1489
								showStats = not showStats -- 1490
								config.showStats = showStats -- 1491
							end -- 1489
							SameLine() -- 1492
						end -- 1488
						if Button(">_", Vec2(30, 30)) then -- 1493
							showConsole = not showConsole -- 1494
							config.showConsole = showConsole -- 1495
						end -- 1493
						if App.platform == "Windows" and _anon_func_5(allEntries) then -- 1496
							SameLine() -- 1497
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1498
								emit("AppURLHandler", "register") -- 1499
							end -- 1498
						end -- 1496
						if isInEntry and updateState.available then -- 1500
							SameLine() -- 1501
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1502
								allClear() -- 1503
								enterDemoEntry({ -- 1505
									entryName = "SelfUpdater", -- 1505
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1506
								}) -- 1504
							end -- 1502
						end -- 1500
						if not isInEntry then -- 1507
							SameLine() -- 1508
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1509
							local currentIndex = nil -- 1510
							for i, entry in ipairs(allEntries) do -- 1511
								if currentEntry == entry then -- 1512
									currentIndex = i -- 1513
								end -- 1512
							end -- 1511
							if currentIndex then -- 1514
								if currentIndex > 1 then -- 1515
									SameLine() -- 1516
									if Button("<<", Vec2(30, 30)) then -- 1517
										allClear() -- 1518
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1519
									end -- 1517
								end -- 1515
								if currentIndex < #allEntries then -- 1520
									SameLine() -- 1521
									if Button(">>", Vec2(30, 30)) then -- 1522
										allClear() -- 1523
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1524
									end -- 1522
								end -- 1520
							end -- 1514
							SameLine() -- 1525
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1526
								reloadCurrentEntry() -- 1527
							end -- 1526
							if back then -- 1528
								allClear() -- 1529
								isInEntry = true -- 1530
								currentEntry = nil -- 1531
							end -- 1528
						end -- 1507
					end) -- 1486
				end) -- 1485
			end) -- 1484
		end -- 1481
		if isInEntry then -- 1533
			local showURL = true -- 1534
			local webIDEWidth -- 1535
			do -- 1535
				local base -- 1536
				if updateState.available then -- 1536
					base = 460 -- 1536
				else -- 1536
					base = 360 -- 1536
				end -- 1536
				local extra = 35 -- 1537
				webIDEWidth = base + extra -- 1538
			end -- 1535
			if width < webIDEWidth then -- 1539
				showURL = false -- 1539
			end -- 1539
			SetNextWindowBgAlpha(0.0) -- 1540
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1541
			Begin("Web IDE", displayWindowFlags, function() -- 1542
				local pending = AuthSession.getPending() -- 1543
				if pending and os.time() >= pending.expiresAt then -- 1544
					pending = nil -- 1544
				end -- 1544
				local hovered = false -- 1545
				if not pending and showURL then -- 1546
					do -- 1547
						local url -- 1547
						if webStatus ~= nil then -- 1547
							url = webStatus.url -- 1547
						end -- 1547
						if url then -- 1547
							if isDesktop and not config.fullScreen then -- 1548
								if urlClicked then -- 1549
									BeginDisabled(function() -- 1550
										return Button(url) -- 1550
									end) -- 1550
								elseif Button(url) then -- 1551
									urlClicked = once(function() -- 1552
										return sleep(5) -- 1552
									end) -- 1552
									App:openURL("http://localhost:8866") -- 1553
								end -- 1549
							else -- 1555
								TextColored(descColor, url) -- 1555
							end -- 1548
						else -- 1557
							TextColored(descColor, zh and '不可用' or 'not available') -- 1557
						end -- 1547
					end -- 1547
					hovered = IsItemHovered() -- 1558
				else -- 1560
					TextColored(descColor, "(?)") -- 1560
					hovered = IsItemHovered() -- 1561
				end -- 1546
				SameLine() -- 1562
				local themeColor = App.themeColor -- 1563
				if pending then -- 1564
					if not pending.approved then -- 1565
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1566
						local ttl = pending.ttl or 1 -- 1567
						PushStyleColor("Text", themeColor, function() -- 1568
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1569
							hovered = hovered or IsItemHovered() -- 1570
						end) -- 1568
						SameLine() -- 1571
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1572
							AuthSession.approvePending(pending.sessionId) -- 1573
						end -- 1572
						if hovered then -- 1574
							return BeginTooltip(function() -- 1575
								return PushTextWrapPos(280, function() -- 1576
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1577
								end) -- 1576
							end) -- 1575
						end -- 1574
					end -- 1565
				else -- 1579
					PushStyleColor("Text", themeColor, function() -- 1579
						local code = getAuthCode() -- 1580
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1581
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1582
						hovered = hovered or IsItemHovered() -- 1583
					end) -- 1579
					if hovered then -- 1584
						return BeginTooltip(function() -- 1585
							return PushTextWrapPos(280, function() -- 1586
								local url -- 1587
								if webStatus ~= nil then -- 1587
									url = webStatus.url -- 1587
								end -- 1587
								if url then -- 1587
									local address -- 1588
									if showURL then -- 1588
										address = "Web IDE" -- 1588
									else -- 1588
										address = url -- 1588
									end -- 1588
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1589
								else -- 1591
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1591
								end -- 1587
							end) -- 1586
						end) -- 1585
					end -- 1584
				end -- 1564
			end) -- 1542
		end -- 1533
		if not isInEntry then -- 1592
			SetNextWindowSize(Vec2(50, 50)) -- 1593
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1594
			PushStyleColor("WindowBg", transparant, function() -- 1595
				return Begin("Show", displayWindowFlags, function() -- 1595
					if width >= 370 then -- 1596
						local changed -- 1597
						changed, showFooter = Checkbox("##dev", showFooter) -- 1597
						if changed then -- 1597
							config.showFooter = showFooter -- 1598
						end -- 1597
					end -- 1596
				end) -- 1595
			end) -- 1595
		end -- 1592
		if isInEntry or showFooter then -- 1600
			if showStats then -- 1601
				PushStyleVar("WindowRounding", 0, function() -- 1602
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1603
					SetNextWindowSize(Vec2(0, height - 50)) -- 1604
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1605
					config.showStats = showStats -- 1606
				end) -- 1602
			end -- 1601
			if showConsole then -- 1607
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1608
				return PushStyleVar("WindowRounding", 6, function() -- 1609
					return ShowConsole() -- 1610
				end) -- 1609
			end -- 1607
		end -- 1600
	end) -- 1400
end -- 1388
do -- 1613
	local MaxWidth <const> = 960 -- 1614
	local checkIdle -- 1619
	if (function() -- 1619
		local _val_0 = App.platform -- 1619
		return not ("Web" == _val_0 or "Emscripten" == _val_0) -- 1619
	end)() then -- 1619
		local lastInput, lastPos, lastScroll = 0, nil, nil -- 1620
		checkIdle = function() -- 1621
			local now = App.runningTime -- 1622
			local pos, scroll = ImGui.GetMousePos(), ImGui.GetScrollY() -- 1623
			local pending = AuthSession.getPending() -- 1624
			if pos ~= lastPos or scroll ~= lastScroll or ImGui.IsAnyItemActive() or ImGui.IsMouseDown(0) or ImGui.IsMouseDown(1) or ImGui.IsMouseDown(2) or showStats or showConsole or building or testingThread or (pending and os.time() < pending.expiresAt) then -- 1625
				lastInput = now -- 1629
			end -- 1625
			lastPos, lastScroll = pos, scroll -- 1630
			if now - lastInput >= 3 and isInEntry and not mobileMode then -- 1631
				return emit("AppWebIDEIdle") -- 1632
			end -- 1631
		end -- 1621
	end -- 1619
	local toolOpen = false -- 1634
	local filterText = nil -- 1635
	allEntries.anyEntryMatched = false -- 1636
	allEntries.match = function(name) -- 1637
		local res = not filterText or name:lower():match(filterText) -- 1638
		if res then -- 1639
			allEntries.anyEntryMatched = true -- 1639
		end -- 1639
		return res -- 1640
	end -- 1637
	allEntries.thinSep = function() -- 1642
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1642
			return ImGui.SeparatorText("") -- 1642
		end) -- 1642
	end -- 1642
	entryWindow = threadLoop(function() -- 1644
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1645
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1646
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1647
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1648
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1649
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1650
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1651
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1652
		local connected = syncWebIDEControl() -- 1653
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1655
			if not allEntries.pendingPackagePath then -- 1656
				local path = App:takeReceivedFile() -- 1657
				if path ~= "" then -- 1658
					allEntries.pendingPackagePath = path -- 1658
				end -- 1658
			end -- 1656
			if allEntries.pendingPackagePath then -- 1659
				allEntries.mobileControl.pendingUIMode = true -- 1659
			end -- 1659
		end -- 1655
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1661
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1662
			allEntries.mobileControl.pendingUIMode = nil -- 1663
			applyUIMode(nextMode) -- 1664
		end -- 1661
		if mobileMode and not connected then -- 1665
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1666
				local _list_0 = getMobileFeedEntries() -- 1667
				for _index_0 = 1, #_list_0 do -- 1667
					local entry = _list_0[_index_0] -- 1667
					if entry.fileName == allEntries.importFocusedFile then -- 1668
						feedHost:emit("RestoreFeedEntry", entry) -- 1669
						allEntries.importReveal = false -- 1670
						break -- 1671
					end -- 1668
				end -- 1667
			end -- 1666
			if isInEntry and not feedHost then -- 1672
				applyUIMode(true) -- 1672
			end -- 1672
			return -- 1673
		end -- 1665
		if App.fpsLimited ~= config.fpsLimited then -- 1674
			config.fpsLimited = App.fpsLimited -- 1675
		end -- 1674
		if App.targetFPS ~= config.targetFPS then -- 1676
			config.targetFPS = App.targetFPS -- 1677
		end -- 1676
		if View.vsync ~= config.vsync then -- 1678
			config.vsync = View.vsync -- 1679
		end -- 1678
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1680
			config.fixedFPS = Director.scheduler.fixedFPS -- 1681
		end -- 1680
		if Director.profilerSending ~= config.webProfiler then -- 1682
			config.webProfiler = Director.profilerSending -- 1683
		end -- 1682
		if urlClicked then -- 1684
			local _, result = coroutine.resume(urlClicked) -- 1685
			if result then -- 1686
				coroutine.close(urlClicked) -- 1687
				urlClicked = nil -- 1688
			end -- 1686
		end -- 1684
		if not isInEntry then -- 1689
			return -- 1689
		end -- 1689
		local zh = useChinese -- 1690
		local themeColor = App.themeColor -- 1691
		if connected then -- 1692
			if checkIdle then -- 1693
				emit("AppWebIDEIdle") -- 1693
			end -- 1693
			local width, height -- 1694
			do -- 1694
				local _obj_0 = App.visualSize -- 1694
				width, height = _obj_0.width, _obj_0.height -- 1694
			end -- 1694
			SetNextWindowBgAlpha(0.5) -- 1695
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1696
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1697
				Separator() -- 1698
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1699
				if iconTex then -- 1700
					Image(icon, Vec2(24, 24)) -- 1701
					SameLine() -- 1702
				end -- 1700
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1703
				TextColored(descColor, slogon) -- 1704
				return Separator() -- 1705
			end) -- 1697
			return -- 1706
		end -- 1692
		if not showEntry then -- 1707
			return -- 1707
		end -- 1707
		local fullWidth, height -- 1708
		do -- 1708
			local _obj_0 = App.visualSize -- 1708
			fullWidth, height = _obj_0.width, _obj_0.height -- 1708
		end -- 1708
		local width = math.min(MaxWidth, fullWidth) -- 1709
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1710
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1711
		SetNextWindowPos(Vec2.zero) -- 1712
		SetNextWindowBgAlpha(0) -- 1713
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1714
		do -- 1715
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1716
				return Begin("Dora Dev", windowFlags, function() -- 1717
					Dummy(Vec2(fullWidth - 20, 0)) -- 1718
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1719
					SameLine() -- 1720
					if Button(zh and "Go 模式" or "Go Mode") then -- 1721
						setUIMode("mobile") -- 1722
					end -- 1721
					if fullWidth >= 540 then -- 1723
						SameLine() -- 1724
						Dummy(Vec2(fullWidth - 540, 0)) -- 1725
						SameLine() -- 1726
						SetNextItemWidth(zh and -95 or -140) -- 1727
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1728
							"AutoSelectAll" -- 1728
						}) then -- 1728
							config.filter = filterBuf.text -- 1729
							allEntries.importFocusedFile = nil -- 1730
							allEntries.importReveal = false -- 1731
						end -- 1728
						SameLine() -- 1732
						if Button(zh and '下载' or 'Download') then -- 1733
							ImGui.OpenPopup("project-download") -- 1733
						end -- 1733
						ImGui.BeginPopup("project-download", function() -- 1734
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1735
								emit("RepositoryImport", nil) -- 1736
							end -- 1735
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1737
								allClear() -- 1738
								return enterDemoEntry({ -- 1740
									entryName = "ResourceDownloader", -- 1740
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1741
								}) -- 1739
							end -- 1737
						end) -- 1734
					end -- 1723
					return Separator() -- 1742
				end) -- 1717
			end) -- 1716
		end -- 1715
		allEntries.anyEntryMatched = false -- 1744
		SetNextWindowPos(Vec2(0, 50)) -- 1745
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1746
		local scrollbarSize <const> = 25 -- 1748
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1749
		do -- 1750
			return PushStyleColor("WindowBg", transparant, function() -- 1751
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1752
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1753
						return PushStyleVar("Alpha", 1, function() -- 1754
							return Begin("Content", windowFlags, function() -- 1755
								local DemoViewWidth <const> = 220 -- 1756
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1757
								if filterText then -- 1758
									filterText = filterText:lower() -- 1758
								end -- 1758
								if App.platform == "Emscripten" then -- 1759
									Dora.globals.webProjects.draw(zh, themeColor) -- 1760
									allEntries.anyEntryMatched = true -- 1761
								end -- 1759
								if #gamesInDev > 0 then -- 1762
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1763
									Columns(columns, false) -- 1764
									local realViewWidth = GetColumnWidth() - 50 -- 1765
									for _index_0 = 1, #gamesInDev do -- 1766
										local game = gamesInDev[_index_0] -- 1766
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1767
										local displayName = getEntryTitle(game) -- 1775
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1776
											allEntries.anyEntryMatched = true -- 1777
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1778
											SameLine() -- 1779
											if allEntries.importFocusedFile == fileName then -- 1780
												PushStyleColor("Text", themeColor, function() -- 1781
													return TextWrapped(displayName) -- 1781
												end) -- 1781
											else -- 1783
												TextWrapped(displayName) -- 1783
											end -- 1780
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1784
												ImGui.SetScrollHereY(0.5) -- 1785
												allEntries.importReveal = false -- 1786
											end -- 1784
											if columns > 1 then -- 1787
												if bannerFile and bannerTex then -- 1788
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1789
													local displayWidth <const> = realViewWidth -- 1790
													texHeight = displayWidth * texHeight / texWidth -- 1791
													texWidth = displayWidth -- 1792
													Dummy(Vec2.zero) -- 1793
													SameLine() -- 1794
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1795
												end -- 1788
											else -- 1797
												if bannerFile and bannerTex then -- 1797
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1798
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1799
													local sizing = 0.8 -- 1800
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1801
													texWidth = displayWidth * sizing -- 1802
													if texWidth > 500 then -- 1803
														sizing = 0.6 -- 1804
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1805
														texWidth = displayWidth * sizing -- 1806
													end -- 1803
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1807
													Dummy(Vec2(padding, 0)) -- 1808
													SameLine() -- 1809
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1810
												end -- 1797
											end -- 1787
											if game.needsBuild then -- 1811
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1812
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1813
												enterDemoEntry(game) -- 1814
											end -- 1811
											if #tests == 0 and #examples == 0 then -- 1815
												allEntries.thinSep() -- 1816
											end -- 1815
											NextColumn() -- 1817
										end -- 1776
										local showSep = false -- 1818
										if #examples > 0 then -- 1819
											local showExample = false -- 1820
											for _index_1 = 1, #examples do -- 1821
												local _des_0 = examples[_index_1] -- 1821
												local entryName = _des_0.entryName -- 1821
												if allEntries.match(entryName) then -- 1822
													showExample = true -- 1822
													break -- 1822
												end -- 1822
											end -- 1821
											if showExample then -- 1823
												showSep = true -- 1824
												Columns(1, false) -- 1825
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1826
												SameLine() -- 1827
												local opened -- 1828
												if (filterText ~= nil) then -- 1828
													opened = showExample -- 1828
												else -- 1828
													opened = false -- 1828
												end -- 1828
												if game.exampleOpen == nil then -- 1829
													game.exampleOpen = opened -- 1829
												end -- 1829
												SetNextItemOpen(game.exampleOpen) -- 1830
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1831
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1832
														Columns(maxColumns, false) -- 1833
														for _index_1 = 1, #examples do -- 1834
															local example = examples[_index_1] -- 1834
															local entryName = example.entryName -- 1835
															if not allEntries.match(entryName) then -- 1836
																goto _continue_0 -- 1836
															end -- 1836
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1837
																if Button(entryName, Vec2(-1, 40)) then -- 1838
																	enterDemoEntry(example) -- 1839
																end -- 1838
																return NextColumn() -- 1840
															end) -- 1837
															opened = true -- 1841
															::_continue_0:: -- 1835
														end -- 1834
													end) -- 1832
												end) -- 1831
												game.exampleOpen = opened -- 1842
											end -- 1823
										end -- 1819
										if #tests > 0 then -- 1843
											local showTest = false -- 1844
											for _index_1 = 1, #tests do -- 1845
												local _des_0 = tests[_index_1] -- 1845
												local entryName = _des_0.entryName -- 1845
												if allEntries.match(entryName) then -- 1846
													showTest = true -- 1846
													break -- 1846
												end -- 1846
											end -- 1845
											if showTest then -- 1847
												showSep = true -- 1848
												Columns(1, false) -- 1849
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1850
												SameLine() -- 1851
												local opened -- 1852
												if (filterText ~= nil) then -- 1852
													opened = showTest -- 1852
												else -- 1852
													opened = false -- 1852
												end -- 1852
												if game.testOpen == nil then -- 1853
													game.testOpen = opened -- 1853
												end -- 1853
												SetNextItemOpen(game.testOpen) -- 1854
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1855
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1856
														Columns(maxColumns, false) -- 1857
														for _index_1 = 1, #tests do -- 1858
															local test = tests[_index_1] -- 1858
															local entryName = test.entryName -- 1859
															if not allEntries.match(entryName) then -- 1860
																goto _continue_0 -- 1860
															end -- 1860
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1861
																if Button(entryName, Vec2(-1, 40)) then -- 1862
																	enterDemoEntry(test) -- 1863
																end -- 1862
																return NextColumn() -- 1864
															end) -- 1861
															opened = true -- 1865
															::_continue_0:: -- 1859
														end -- 1858
													end) -- 1856
												end) -- 1855
												game.testOpen = opened -- 1866
											end -- 1847
										end -- 1843
										if showSep then -- 1867
											Columns(1, false) -- 1868
											allEntries.thinSep() -- 1869
											Columns(columns, false) -- 1870
										end -- 1867
									end -- 1766
								end -- 1762
								if #doraTools > 0 then -- 1871
									local showTool = false -- 1872
									for _index_0 = 1, #doraTools do -- 1873
										local tool = doraTools[_index_0] -- 1873
										local displayName = getEntryTitle(tool) -- 1874
										if allEntries.match(displayName) then -- 1875
											showTool = true -- 1875
											break -- 1875
										end -- 1875
									end -- 1873
									if not showTool then -- 1876
										goto endEntry -- 1876
									end -- 1876
									Columns(1, false) -- 1877
									TextColored(themeColor, "Dora SSR:") -- 1878
									SameLine() -- 1879
									Text(zh and "开发支持" or "Development Support") -- 1880
									Separator() -- 1881
									if #doraTools > 0 then -- 1882
										local opened -- 1883
										if (filterText ~= nil) then -- 1883
											opened = showTool -- 1883
										else -- 1883
											opened = false -- 1883
										end -- 1883
										SetNextItemOpen(toolOpen) -- 1884
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1885
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1886
												Columns(maxColumns, false) -- 1887
												for _index_0 = 1, #doraTools do -- 1888
													local tool = doraTools[_index_0] -- 1888
													local displayName = getEntryTitle(tool) -- 1889
													if not allEntries.match(displayName) then -- 1890
														goto _continue_0 -- 1890
													end -- 1890
													if Button(displayName, Vec2(-1, 40)) then -- 1891
														enterDemoEntry(tool) -- 1892
													end -- 1891
													NextColumn() -- 1893
													::_continue_0:: -- 1889
												end -- 1888
												Columns(1, false) -- 1894
												opened = true -- 1895
											end) -- 1886
										end) -- 1885
										toolOpen = opened -- 1896
									end -- 1882
								end -- 1871
								::endEntry:: -- 1897
								if not allEntries.anyEntryMatched then -- 1898
									SetNextWindowBgAlpha(0) -- 1899
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1900
									Begin("Entries Not Found", displayWindowFlags, function() -- 1901
										Separator() -- 1902
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1903
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1904
										return Separator() -- 1905
									end) -- 1901
								end -- 1898
								Columns(1, false) -- 1906
								Dummy(Vec2(100, 80)) -- 1907
								ScrollWhenDraggingOnVoid() -- 1908
								if checkIdle then -- 1909
									return checkIdle() -- 1909
								end -- 1909
							end) -- 1755
						end) -- 1754
					end) -- 1753
				end) -- 1752
			end) -- 1751
		end -- 1750
	end) -- 1644
end -- 1613
if not (App.platform == "Emscripten") then -- 1914
	local sceneModuleCache = moduleCache -- 1915
	moduleCache = { } -- 1916
	webStatus = oldRequire("Script.Dev.WebServer") -- 1917
	moduleCache = sceneModuleCache -- 1918
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1919
		thread(function() -- 1920
			wait(function() -- 1921
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1921
			end) -- 1921
			if App.webIDEEnabled then -- 1922
				return emit("AppWebView", "/ide/show", true) -- 1922
			end -- 1922
		end) -- 1920
	end -- 1919
end -- 1914
local _anon_func_6 = function(saved) -- 1945
	local _val_0 = saved.kind -- 1945
	return "local" == _val_0 or "discover" == _val_0 -- 1945
end -- 1945
local _anon_func_7 = function(saved) -- 1949
	local _val_0 = saved.activeTab -- 1949
	return "local" == _val_0 or "discover" == _val_0 -- 1949
end -- 1949
local _anon_func_8 = function(webStatus) -- 2147
	if webStatus ~= nil then -- 2147
		return webStatus.url -- 2147
	end -- 2147
	return nil -- 2147
end -- 2147
startMobileUI = function() -- 1924
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1925
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1926
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1927
	local getMobileFeedResources -- 1928
	do -- 1928
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1928
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1928
	end -- 1928
	local loadCachedCatalog -- 1929
	do -- 1929
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1929
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1929
	end -- 1929
	local getResourceInstallPath, getInstalledCatalogResource -- 1930
	do -- 1930
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1930
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1930
	end -- 1930
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1931
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1932
	local feedOptions = nil -- 1933
	local mobileLaunchErrors = { } -- 1934
	local withMobileLaunchErrors -- 1935
	withMobileLaunchErrors = function(items) -- 1935
		for _index_0 = 1, #items do -- 1936
			local item = items[_index_0] -- 1936
			item.launchError = mobileLaunchErrors[item.id] -- 1937
		end -- 1936
		return items -- 1938
	end -- 1935
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1939
	local loadRememberedMobileFeedState -- 1940
	loadRememberedMobileFeedState = function() -- 1940
		local raw = rememberedMobileFeedData -- 1941
		if not (type(raw) == "string" and raw ~= "") then -- 1942
			return -- 1942
		end -- 1942
		local ok, saved = pcall(json.decode, raw) -- 1943
		if not (ok and type(saved) == "table") then -- 1944
			return -- 1944
		end -- 1944
		if type(saved.id) == "string" and _anon_func_6(saved) then -- 1945
			local state = { -- 1946
				activeTab = saved.kind -- 1946
			} -- 1946
			state[saved.kind] = saved -- 1947
			return state -- 1948
		end -- 1945
		local state = { -- 1949
			activeTab = _anon_func_7(saved) and saved.activeTab or "local" -- 1949
		} -- 1949
		local _list_0 = { -- 1950
			"local", -- 1950
			"discover" -- 1950
		} -- 1950
		for _index_0 = 1, #_list_0 do -- 1950
			local kind = _list_0[_index_0] -- 1950
			local entry = saved[kind] -- 1951
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1952
				state[kind] = entry -- 1952
			end -- 1952
		end -- 1950
		return state -- 1953
	end -- 1940
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1954
		activeTab = "local" -- 1954
	} -- 1954
	local rememberMobileFeedEntry -- 1955
	rememberMobileFeedEntry = function(entry) -- 1955
		rememberedMobileFeedState.activeTab = entry.kind -- 1956
		rememberedMobileFeedState[entry.kind] = { -- 1958
			id = entry.id, -- 1958
			kind = entry.kind, -- 1959
			workDir = entry.workDir, -- 1960
			fileName = entry.fileName -- 1961
		} -- 1957
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1963
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1964
		local data = rememberedMobileFeedData -- 1965
		return thread(function() -- 1966
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1966
				{ -- 1966
					data -- 1966
				} -- 1966
			}) -- 1966
		end) -- 1966
	end -- 1955
	local restartMobileFeed -- 1967
	restartMobileFeed = function(entry) -- 1967
		if feedHost then -- 1968
			feedHost:removeFromParent(true) -- 1968
		end -- 1968
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1969
		local initialEntries = { } -- 1970
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1971
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1972
		feedOptions.initialEntries = initialEntries -- 1973
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1974
	end -- 1967
	local startMobilePlay -- 1975
	startMobilePlay = function(entry, resumeRemix) -- 1975
		if resumeRemix == nil then -- 1975
			resumeRemix = false -- 1975
		end -- 1975
		if HttpServer.wsConnectionCount > 0 then -- 1976
			return -- 1976
		end -- 1976
		if entry.needsBuild and not Director:findProjectEntry(entry.launchDir or entry.workDir) then -- 1977
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1978
			if resumeRemix and remixHost and remixHost.parent then -- 1979
				remixHost.visible = true -- 1980
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1981
			else -- 1983
				restartMobileFeed(entry) -- 1983
			end -- 1979
			return -- 1984
		end -- 1977
		local originFeed = feedHost -- 1985
		local originRemix = resumeRemix and remixHost or nil -- 1986
		if originRemix then -- 1987
			originRemix.visible = false -- 1988
		else -- 1990
			if remixHost then -- 1990
				remixHost:removeFromParent(true) -- 1990
			end -- 1990
			remixHost = nil -- 1991
		end -- 1987
		mobileLaunchErrors[entry.id] = nil -- 1992
		entry.launchError = nil -- 1993
		local playActive = true -- 1994
		local playHost = nil -- 1995
		local restoreMobileFeed -- 1996
		restoreMobileFeed = function() -- 1996
			if not playActive then -- 1997
				return -- 1997
			end -- 1997
			playActive = false -- 1998
			if playHost and playHost.parent then -- 2000
				playHost:removeFromParent(true) -- 2000
			end -- 2000
			playHost = nil -- 2001
			if not isInEntry then -- 2002
				allClear() -- 2002
			end -- 2002
			isInEntry = true -- 2003
			currentEntry = nil -- 2004
			if originRemix and originRemix.parent and mobileMode then -- 2005
				originRemix.visible = true -- 2006
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 2007
			else -- 2009
				return restartMobileFeed(entry) -- 2009
			end -- 2005
		end -- 1996
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 2011
			onExit = function() -- 2011
				return restoreMobileFeed() -- 2011
			end, -- 2011
			onRuntimeError = function() -- 2012
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 2013
				return restoreMobileFeed() -- 2014
			end -- 2012
		})) -- 2010
		return thread(function() -- 2016
			local launchEntry -- 2020
			if entry.projectKind then -- 2020
				launchEntry = { -- 2021
					fileName = entry.fileName, -- 2021
					workDir = entry.launchDir, -- 2021
					projectKind = entry.projectKind, -- 2021
					needsBuild = entry.needsBuild -- 2021
				} -- 2021
			else -- 2023
				launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 2023
			end -- 2020
			local runId = allEntries.runId + 1 -- 2024
			local success, err = enterEntryAsync(launchEntry) -- 2025
			if not playActive then -- 2026
				return -- 2026
			end -- 2026
			if success and not err then -- 2027
				local transition = oldRequire("Script.Dev.RunTransition") -- 2028
				success, err = transition.waitForFrameAsync({ -- 2029
					getCurrentEntryStatus = getCurrentEntryStatus -- 2029
				}, runId) -- 2029
			end -- 2027
			if not playActive then -- 2030
				return -- 2030
			end -- 2030
			if success and not err then -- 2031
				if originFeed and originFeed.parent then -- 2032
					originFeed.visible = false -- 2032
				end -- 2032
				return -- 2033
			end -- 2031
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 2034
			return restoreMobileFeed() -- 2035
		end) -- 2016
	end -- 1975
	feedOptions = { -- 2037
		takeReceivedFile = function() -- 2037
			if allEntries.pendingPackagePath then -- 2038
				local path = allEntries.pendingPackagePath -- 2039
				allEntries.pendingPackagePath = nil -- 2040
				return path -- 2041
			end -- 2038
			return App:takeReceivedFile() -- 2042
		end, -- 2037
		onSwitchMode = function() -- 2043
			if HttpServer.wsConnectionCount == 0 then -- 2043
				allEntries.mobileControl.pendingUIMode = false -- 2043
			end -- 2043
		end, -- 2043
		onShutdown = shutdownEngine, -- 2044
		deleteProject = function(entry) -- 2045
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 2046
				return false -- 2046
			end -- 2046
			for _index_0 = 1, #gamesInDev do -- 2048
				local game = gamesInDev[_index_0] -- 2048
				local path = game.projectPath -- 2049
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 2050
					goto _continue_0 -- 2050
				end -- 2050
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 2051
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 2052
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 2053
					return false -- 2053
				end -- 2053
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 2054
					return false -- 2054
				end -- 2054
				local trash = Path(Content.writablePath, ".trash") -- 2055
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 2057
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 2058
					return false -- 2058
				end -- 2058
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 2059
					return false -- 2059
				end -- 2059
				if Content:exist(target) then -- 2060
					return false -- 2060
				end -- 2060
				if not Content:move(path, target) then -- 2061
					return false -- 2061
				end -- 2061
				updateEntries() -- 2062
				do -- 2063
					return true -- 2063
				end -- 2063
				::_continue_0:: -- 2049
			end -- 2048
			return false -- 2064
		end, -- 2045
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 2065
		getLocalEntries = function(importedProjectPath) -- 2066
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2067
			feedOptions.dirtyProjectPath = nil -- 2068
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2069
			local cached = loadCachedCatalog() -- 2070
			if cached.success and cached.snapshot then -- 2071
				for _index_0 = 1, #items do -- 2072
					local entry = items[_index_0] -- 2072
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2073
					if resource then -- 2074
						entry.resource = resource -- 2075
						entry.catalogCommit = cached.snapshot.commit -- 2076
					end -- 2074
				end -- 2072
			end -- 2071
			return items -- 2077
		end, -- 2066
		syncDiscover = function(onProgress, onDone, force) -- 2078
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2078
		end, -- 2078
		getDiscoverEntries = function() -- 2079
			local cached = loadCachedCatalog() -- 2080
			if not (cached.success and cached.snapshot) then -- 2081
				return { } -- 2081
			end -- 2081
			local items = { } -- 2082
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2083
			for _index_0 = 1, #_list_0 do -- 2083
				local resource = _list_0[_index_0] -- 2083
				local installed = lifecycle.isMobileResourceReady(resource) -- 2084
				local installPath = getResourceInstallPath(resource.id) -- 2085
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2086
				items[#items + 1] = { -- 2088
					id = resource.id, -- 2088
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2089
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2090
					kind = "discover", -- 2091
					bannerFile = resource.bannerPath, -- 2092
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2093
					sourceUrl = resource.versions[1].sources[1].url, -- 2094
					workDir = installed and installPath or nil, -- 2095
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2096
					installed = installed, -- 2097
					importOnly = importOnly, -- 2098
					resource = resource, -- 2099
					catalogCommit = cached.snapshot.commit, -- 2100
					launchError = mobileLaunchErrors[resource.id] -- 2101
				} -- 2087
			end -- 2083
			return items -- 2103
		end, -- 2079
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2104
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2105
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2106
			end), repairIncomplete, isCanceled) -- 2105
		end, -- 2104
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2108
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2109
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2110
			end), isCanceled) -- 2109
		end, -- 2108
		createProject = function(name, language) -- 2112
			local result = projectCreate.createMobileProject(name, language) -- 2113
			if not result.success then -- 2114
				return result -- 2114
			end -- 2114
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2115
			for _index_0 = 1, #_list_0 do -- 2115
				local entry = _list_0[_index_0] -- 2115
				if entry.workDir == result.workDir then -- 2116
					return { -- 2117
						success = true, -- 2117
						entry = entry -- 2117
					} -- 2117
				end -- 2116
			end -- 2115
			return { -- 2118
				success = false, -- 2118
				error = "created-project-not-found" -- 2118
			} -- 2118
		end, -- 2112
		onPlay = function(entry) -- 2119
			return startMobilePlay(entry) -- 2119
		end, -- 2119
		onRemix = function(entry, createProject) -- 2120
			if HttpServer.wsConnectionCount > 0 then -- 2121
				return -- 2121
			end -- 2121
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2122
			local originFeed = feedHost -- 2123
			feedHost.visible = false -- 2124
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2126
				entry = entry, -- 2126
				createProject = createProject, -- 2127
				onProjectChanged = function(current) -- 2128
					feedOptions.dirtyProjectPath = current.workDir -- 2128
				end, -- 2128
				onBack = function() -- 2129
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2130
						if entry.workDir then -- 2131
							originFeed:emit("RestoreFeedEntry", entry) -- 2131
						end -- 2131
						originFeed.visible = true -- 2132
					end -- 2130
				end, -- 2129
				onPlay = function(current) -- 2133
					return startMobilePlay(current, true) -- 2133
				end -- 2133
			})) -- 2125
		end -- 2120
	} -- 2036
	if not (App.platform == "Emscripten") then -- 2136
		feedOptions.onOpenWebIDE = function() -- 2137
			if HttpServer.wsConnectionCount > 0 then -- 2138
				return -- 2138
			end -- 2138
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2139
			return trackMobileHost(panel.startMobileWebIDE({ -- 2141
				getState = function() -- 2141
					local code = getAuthCode() -- 2142
					local now = os.time() -- 2143
					local pending = AuthSession.getPending() -- 2144
					if pending and now >= pending.expiresAt then -- 2145
						pending = nil -- 2145
					end -- 2145
					return { -- 2147
						url = _anon_func_8(webStatus), -- 2147
						pin = code, -- 2148
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2149
						pending = pending -- 2150
					} -- 2146
				end, -- 2141
				approve = AuthSession.approvePending -- 2152
			})) -- 2140
		end -- 2137
	end -- 2136
	return restartMobileFeed() -- 2154
end -- 1924
if mobileMode then -- 2156
	applyUIMode(true) -- 2156
end -- 2156
return _module_0 -- 1
