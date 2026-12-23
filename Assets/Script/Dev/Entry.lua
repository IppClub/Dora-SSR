-- [yue]: C:/Users/10235/.codex/worktrees/web-ide-v2/Dora-SSR/Assets/Script/Dev/Entry.yue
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
local xpcall <const> = xpcall -- 11
local debug <const> = debug -- 11
local AlignNode <const> = AlignNode -- 11
local Label <const> = Label -- 11
local ImGui <const> = ImGui -- 11
local setmetatable <const> = setmetatable -- 11
local ipairs <const> = ipairs -- 11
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
local config = Config("", "fpsLimited", "targetFPS", "fixedFPS", "vsync", "fullScreen", "alwaysOnTop", "virtualGamepadEnabled", "winX", "winY", "winWidth", "winHeight", "themeColor", "locale", "editingInfo", "showStats", "showConsole", "showFooter", "filter", "engineDev", "webProfiler", "drawerWidth", "lastUpdateCheck", "updateNotification", "updateNotificationVersion", "ignoredUpdateVersion", "writablePath", "webIDEConnected", "webIDETourCompleted", "showPreview", "mobileFeed", "mobileFeedCurrentCard", "agentLLMConfigVersion", "mobileRemixLLMConfigId", "mobileLargeText", "webIDEEnabled") -- 60
config:load() -- 98
oldRequire("Dev.ImportIDE") -- 101
if not (config.webIDEEnabled ~= nil) then -- 103
	config.webIDEEnabled = true -- 104
end -- 103
App.webIDEEnabled = config.webIDEEnabled -- 105
if not (config.writablePath ~= nil) then -- 107
	config.writablePath = Content.appPath -- 108
end -- 107
if not (config.webIDEConnected ~= nil) then -- 110
	config.webIDEConnected = false -- 111
end -- 110
if (config.fpsLimited ~= nil) then -- 113
	App.fpsLimited = config.fpsLimited -- 114
else -- 116
	config.fpsLimited = App.fpsLimited -- 116
end -- 113
if (config.targetFPS ~= nil) then -- 118
	App.targetFPS = math.floor(config.targetFPS) -- 119
else -- 121
	config.targetFPS = App.targetFPS -- 121
end -- 118
if (config.vsync ~= nil) then -- 123
	View.vsync = config.vsync -- 124
else -- 126
	config.vsync = View.vsync -- 126
end -- 123
if (config.fixedFPS ~= nil) then -- 128
	Director.scheduler.fixedFPS = math.floor(config.fixedFPS) -- 129
else -- 131
	config.fixedFPS = Director.scheduler.fixedFPS -- 131
end -- 128
if not (config.showPreview ~= nil) then -- 133
	config.showPreview = true -- 134
end -- 133
if not (config.mobileFeed ~= nil) then -- 136
	local _val_0 = App.platform -- 137
	config.mobileFeed = "Android" == _val_0 or "iOS" == _val_0 -- 137
end -- 136
if not (config.webIDETourCompleted ~= nil) then -- 139
	config.webIDETourCompleted = false -- 140
end -- 139
local showEntry = true -- 143
isDesktop = false -- 145
if (function() -- 146
	local _val_0 = App.platform -- 146
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 146
end)() then -- 146
	isDesktop = true -- 147
	if config.fullScreen then -- 148
		App.fullScreen = true -- 149
	elseif (config.winWidth ~= nil) and (config.winHeight ~= nil) then -- 150
		local size = Size(config.winWidth, config.winHeight) -- 151
		if App.winSize ~= size then -- 152
			App.winSize = size -- 153
		end -- 152
		local winX, winY -- 154
		do -- 154
			local _obj_0 = App.winPosition -- 154
			winX, winY = _obj_0.x, _obj_0.y -- 154
		end -- 154
		if (config.winX ~= nil) then -- 155
			winX = config.winX -- 156
		else -- 158
			config.winX = -1 -- 158
		end -- 155
		if (config.winY ~= nil) then -- 159
			winY = config.winY -- 160
		else -- 162
			config.winY = -1 -- 162
		end -- 159
		App.winPosition = Vec2(winX, winY) -- 163
	end -- 148
	if (config.alwaysOnTop ~= nil) then -- 164
		App.alwaysOnTop = config.alwaysOnTop -- 165
	else -- 167
		config.alwaysOnTop = false -- 167
	end -- 164
	if (config.virtualGamepadEnabled ~= nil) then -- 168
		Controller.virtualGamepadEnabled = config.virtualGamepadEnabled -- 169
	else -- 171
		config.virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 171
	end -- 168
end -- 146
if (config.themeColor ~= nil) then -- 173
	App.themeColor = Color(config.themeColor) -- 174
else -- 176
	config.themeColor = App.themeColor:toARGB() -- 176
end -- 173
if not (config.locale ~= nil) then -- 178
	config.locale = App.locale -- 179
end -- 178
local showStats = false -- 181
if (config.showStats ~= nil) then -- 182
	showStats = config.showStats -- 183
else -- 185
	config.showStats = showStats -- 185
end -- 182
local showConsole = false -- 187
if (config.showConsole ~= nil) then -- 188
	showConsole = config.showConsole -- 189
else -- 191
	config.showConsole = showConsole -- 191
end -- 188
local showFooter = true -- 193
if (config.showFooter ~= nil) then -- 194
	showFooter = config.showFooter -- 195
else -- 197
	config.showFooter = showFooter -- 197
end -- 194
local setFooterVisible -- 199
setFooterVisible = function(visible) -- 199
	if visible == nil then -- 199
		visible = true -- 199
	end -- 199
	showFooter = visible -- 200
	config.showFooter = showFooter -- 201
end -- 199
_module_0["setFooterVisible"] = setFooterVisible -- 199
local filterBuf = Buffer(20) -- 203
if (config.filter ~= nil) then -- 204
	filterBuf.text = config.filter -- 205
else -- 207
	config.filter = "" -- 207
end -- 204
local engineDev = false -- 209
if (config.engineDev ~= nil) then -- 210
	engineDev = config.engineDev -- 211
else -- 213
	config.engineDev = engineDev -- 213
end -- 210
if (config.webProfiler ~= nil) then -- 215
	Director.profilerSending = config.webProfiler -- 216
else -- 218
	config.webProfiler = true -- 218
	Director.profilerSending = true -- 219
end -- 215
if not (config.drawerWidth ~= nil) then -- 221
	config.drawerWidth = 200 -- 222
end -- 221
_module_0.getConfig = function() -- 224
	return config -- 224
end -- 224
_module_0.getEngineDev = function() -- 225
	if not App.debugging then -- 226
		return false -- 226
	end -- 226
	return config.engineDev -- 227
end -- 225
local _anon_func_0 = function() -- 232
	local _val_0 = App.platform -- 232
	return "Windows" == _val_0 or "Linux" == _val_0 or "macOS" == _val_0 -- 232
end -- 232
_module_0.connectWebIDE = function(embedded) -- 229
	if embedded == nil then -- 229
		embedded = false -- 229
	end -- 229
	if not config.webIDEConnected then -- 230
		config.webIDEConnected = true -- 231
		if not embedded and _anon_func_0() then -- 232
			local ratio = App.winSize.width / App.visualSize.width -- 233
			App.winSize = Size(640 * ratio, 480 * ratio) -- 234
		end -- 232
	end -- 230
end -- 229
local updateState = nil -- 237
local checkForUpdates -- 238
do -- 238
	local updateSceneCache = moduleCache -- 239
	moduleCache = { } -- 240
	local updater = oldRequire("Tools.SelfUpdater.Service") -- 241
	moduleCache = updateSceneCache -- 242
	updateState = updater.getState() -- 244
	if config.updateNotificationVersion ~= App.version then -- 245
		config.updateNotification = false -- 246
	end -- 245
	config.updateNotificationVersion = App.version -- 247
	updateState.available = config.updateNotification == true -- 248
	local publishUpdateState -- 249
	publishUpdateState = function(state) -- 249
		updateState = state -- 250
		config.updateNotification = state.available -- 251
		config.updateNotificationVersion = App.version -- 252
		config.ignoredUpdateVersion = state.ignoredVersion -- 253
		if state.checkedAt > 0 and not state.usedCache and state.checkedAt ~= config.lastUpdateCheck then -- 254
			config.lastUpdateCheck = state.checkedAt -- 255
		end -- 254
	end -- 249
	updater.bindEntryState((function() -- 256
		return updateState -- 256
	end), publishUpdateState, config.ignoredUpdateVersion) -- 256
	checkForUpdates = function(manual, source) -- 257
		if manual == nil then -- 257
			manual = true -- 257
		end -- 257
		if source == nil then -- 257
			source = nil -- 257
		end -- 257
		if not manual then -- 258
			if App.platform == "Emscripten" then -- 259
				return false -- 259
			end -- 259
			if (config.lastUpdateCheck ~= nil) and os.difftime(os.time(), config.lastUpdateCheck) < 7 * 24 * 60 * 60 then -- 260
				return false -- 261
			end -- 260
		end -- 258
		return updater.checkForUpdates(source) -- 262
	end -- 257
end -- 238
_module_0.getUpdateState = function() -- 263
	return updateState -- 263
end -- 263
_module_0.checkForUpdates = checkForUpdates -- 264
thread(function() -- 265
	sleep(2) -- 266
	return checkForUpdates(false) -- 267
end) -- 265
local Set, Struct, LintYueGlobals, GetProjectSearchPaths -- 269
do -- 269
	local _obj_0 = require("Utils") -- 269
	Set, Struct, LintYueGlobals, GetProjectSearchPaths = _obj_0.Set, _obj_0.Struct, _obj_0.LintYueGlobals, _obj_0.GetProjectSearchPaths -- 269
end -- 269
local yueext = yue.options.extension -- 270
SetDefaultFont("sarasa-mono-sc-regular", 20) -- 272
local building = false -- 274
local getAllFiles -- 276
getAllFiles = function(path, exts, recursive) -- 276
	if recursive == nil then -- 276
		recursive = true -- 276
	end -- 276
	local filters = Set(exts) -- 277
	local files -- 278
	if recursive then -- 278
		files = Content:getAllFiles(path) -- 279
	else -- 281
		files = Content:getFiles(path) -- 281
	end -- 278
	local _accum_0 = { } -- 282
	local _len_0 = 1 -- 282
	for _index_0 = 1, #files do -- 282
		local file = files[_index_0] -- 282
		if not filters[Path:getExt(file)] then -- 283
			goto _continue_0 -- 283
		end -- 283
		_accum_0[_len_0] = file -- 284
		_len_0 = _len_0 + 1 -- 283
		::_continue_0:: -- 283
	end -- 282
	return _accum_0 -- 282
end -- 276
_module_0["getAllFiles"] = getAllFiles -- 276
local getFileEntries -- 286
getFileEntries = function(path, recursive, excludeFiles) -- 286
	if recursive == nil then -- 286
		recursive = true -- 286
	end -- 286
	if excludeFiles == nil then -- 286
		excludeFiles = nil -- 286
	end -- 286
	local entries = { } -- 287
	local excludes -- 288
	if excludeFiles then -- 288
		excludes = Set(excludeFiles) -- 289
	end -- 288
	local _list_0 = getAllFiles(path, { -- 290
		"lua", -- 290
		"xml", -- 290
		yueext, -- 290
		"tl" -- 290
	}, recursive) -- 290
	for _index_0 = 1, #_list_0 do -- 290
		local file = _list_0[_index_0] -- 290
		local entryName = Path:getName(file) -- 291
		if excludes and excludes[entryName] then -- 292
			goto _continue_0 -- 293
		end -- 292
		local fileName = Path:replaceExt(file, "") -- 294
		fileName = Path(path, fileName) -- 295
		local entryAdded -- 296
		for _index_1 = 1, #entries do -- 296
			local _des_0 = entries[_index_1] -- 296
			local ename, efile = _des_0.entryName, _des_0.fileName -- 296
			if entryName == ename and efile == fileName then -- 297
				entryAdded = true -- 297
				break -- 297
			end -- 297
		end -- 296
		if entryAdded then -- 298
			goto _continue_0 -- 298
		end -- 298
		local entry = { -- 299
			entryName = entryName, -- 299
			fileName = fileName -- 299
		} -- 299
		entries[#entries + 1] = entry -- 300
		::_continue_0:: -- 291
	end -- 290
	table.sort(entries, function(a, b) -- 301
		return a.entryName < b.entryName -- 301
	end) -- 301
	return entries -- 302
end -- 286
local allEntries = { -- 304
	dirty = { }, -- 304
	hasDirty = false, -- 304
	runId = 0 -- 304
} -- 304
local _anon_func_1 = function(file) -- 350
	local _val_0 = Path:getExt(file) -- 350
	return "ts" == _val_0 or "tsx" == _val_0 -- 350
end -- 350
allEntries.scanDir = function(path, dir, noPreview) -- 306
	if noPreview == nil then -- 306
		noPreview = false -- 306
	end -- 306
	local entries = { } -- 307
	if not dir:match("^%.") then -- 308
		local root = Path(path, dir) -- 309
		local imported = Content:exist(Path(root, ".git", "dora-import-repository")) -- 310
		local exts = { -- 311
			"lua", -- 311
			"xml", -- 311
			yueext, -- 311
			"tl", -- 311
			"wasm" -- 311
		} -- 311
		if imported then -- 312
			exts[#exts + 1] = "ts" -- 313
			exts[#exts + 1] = "tsx" -- 314
		end -- 312
		local _list_0 = getAllFiles(root, exts) -- 315
		for _index_0 = 1, #_list_0 do -- 315
			local file = _list_0[_index_0] -- 315
			if "init" == Path:getName(file):lower() then -- 316
				local fileName = Path:replaceExt(file, "") -- 317
				fileName = Path(path, dir, fileName) -- 318
				local projectPath = Path:getPath(fileName) -- 319
				local repoFile = Path(projectPath, ".dora", "repo.json") -- 320
				local repo = nil -- 321
				if Content:exist(repoFile) then -- 322
					local str = Content:load(repoFile) -- 323
					if str then -- 323
						repo = json.decode(str) -- 324
					end -- 323
				end -- 322
				local entryName = Path:getName(projectPath) -- 325
				local entryAdded -- 326
				for _index_1 = 1, #entries do -- 326
					local _des_0 = entries[_index_1] -- 326
					local ename, efile = _des_0.entryName, _des_0.fileName -- 326
					if entryName == ename and efile == fileName then -- 327
						entryAdded = true -- 327
						break -- 327
					end -- 327
				end -- 326
				if entryAdded then -- 328
					goto _continue_0 -- 328
				end -- 328
				local examples = { } -- 329
				local tests = { } -- 330
				local examplePath = Path(path, dir, Path:getPath(file), "Example") -- 331
				if Content:exist(examplePath) then -- 332
					local _list_1 = getFileEntries(examplePath) -- 333
					for _index_1 = 1, #_list_1 do -- 333
						local _des_0 = _list_1[_index_1] -- 333
						local name, ePath = _des_0.entryName, _des_0.fileName -- 333
						local entry = { -- 335
							entryName = name, -- 335
							fileName = Path(path, dir, Path:getPath(file), ePath), -- 336
							workDir = projectPath -- 337
						} -- 334
						examples[#examples + 1] = entry -- 339
					end -- 333
				end -- 332
				local testPath = Path(path, dir, Path:getPath(file), "Test") -- 340
				if Content:exist(testPath) then -- 341
					local _list_1 = getFileEntries(testPath) -- 342
					for _index_1 = 1, #_list_1 do -- 342
						local _des_0 = _list_1[_index_1] -- 342
						local name, tPath = _des_0.entryName, _des_0.fileName -- 342
						local entry = { -- 344
							entryName = name, -- 344
							fileName = Path(path, dir, Path:getPath(file), tPath), -- 345
							workDir = projectPath -- 346
						} -- 343
						tests[#tests + 1] = entry -- 348
					end -- 342
				end -- 341
				local entry = { -- 349
					entryName = entryName, -- 349
					fileName = fileName, -- 349
					projectPath = projectPath, -- 349
					examples = examples, -- 349
					tests = tests, -- 349
					repo = repo -- 349
				} -- 349
				entry.needsBuild = imported and _anon_func_1(file) and not Content:exist(fileName .. ".lua") -- 350
				local bannerFile -- 351
				do -- 351
					local _val_0 -- 351
					repeat -- 351
						if noPreview then -- 352
							_val_0 = nil -- 352
							break -- 352
						end -- 352
						if not config.showPreview then -- 353
							_val_0 = nil -- 353
							break -- 353
						end -- 353
						local f = Path(projectPath, ".dora", "banner.jpg") -- 354
						if Content:exist(f) then -- 355
							_val_0 = f -- 355
							break -- 355
						end -- 355
						f = Path(projectPath, ".dora", "banner.png") -- 356
						if Content:exist(f) then -- 357
							_val_0 = f -- 357
							break -- 357
						end -- 357
						f = Path(projectPath, "Image", "banner.jpg") -- 358
						if Content:exist(f) then -- 359
							_val_0 = f -- 359
							break -- 359
						end -- 359
						f = Path(projectPath, "Image", "banner.png") -- 360
						if Content:exist(f) then -- 361
							_val_0 = f -- 361
							break -- 361
						end -- 361
						f = Path(Content.assetPath, "Image", "banner.jpg") -- 362
						if Content:exist(f) then -- 363
							_val_0 = f -- 363
							break -- 363
						end -- 363
					until true -- 351
					bannerFile = _val_0 -- 351
				end -- 351
				if bannerFile then -- 365
					entry.bannerFile = bannerFile -- 368
					thread(function() -- 369
						if Cache:loadAsync(bannerFile) then -- 370
							local bannerTex = Texture2D(bannerFile) -- 371
							if bannerTex then -- 371
								entry.bannerTex = bannerTex -- 372
							end -- 371
						end -- 370
					end) -- 369
				end -- 365
				entries[#entries + 1] = entry -- 373
			end -- 316
			::_continue_0:: -- 316
		end -- 315
	end -- 308
	return entries -- 374
end -- 306
local getProjectEntries -- 376
getProjectEntries = function(path, noPreview) -- 376
	if noPreview == nil then -- 376
		noPreview = false -- 376
	end -- 376
	local entries = { } -- 377
	local _list_0 = Content:getDirs(path) -- 378
	for _index_0 = 1, #_list_0 do -- 378
		local dir = _list_0[_index_0] -- 378
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 379
		for _index_1 = 1, #_list_1 do -- 379
			local entry = _list_1[_index_1] -- 379
			entries[#entries + 1] = entry -- 380
		end -- 379
	end -- 378
	table.sort(entries, function(a, b) -- 381
		return a.entryName < b.entryName -- 381
	end) -- 381
	return entries -- 382
end -- 376
_module_0["getProjectEntries"] = getProjectEntries -- 376
local gamesInDev -- 384
local doraTools -- 385
local isToolEntry -- 387
isToolEntry = function(entry) -- 387
	do -- 388
		local _type_0 = type(entry) -- 388
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 388
		if _tab_0 then -- 388
			local categories -- 388
			do -- 388
				local _obj_0 = entry.repo -- 388
				local _type_1 = type(_obj_0) -- 388
				if "table" == _type_1 or "userdata" == _type_1 then -- 388
					categories = _obj_0.categories -- 388
				end -- 388
			end -- 388
			if categories ~= nil then -- 388
				for _index_0 = 1, #categories do -- 389
					local category = categories[_index_0] -- 389
					if "string" == type(category) and category:lower() == "tool" then -- 390
						return true -- 391
					end -- 390
				end -- 389
			end -- 388
		end -- 388
	end -- 388
	return false -- 387
end -- 387
local getEntryTitle -- 393
getEntryTitle = function(entry) -- 393
	local title -- 394
	do -- 394
		local repo = entry.repo -- 394
		if repo then -- 394
			if repo.title and "table" == type(repo.title) then -- 395
				if useChinese then -- 396
					title = repo.title.zh -- 396
				else -- 396
					title = repo.title.en -- 396
				end -- 396
			end -- 395
		end -- 394
	end -- 394
	if title ~= nil then -- 397
		return title -- 397
	else -- 397
		return entry.entryName -- 397
	end -- 397
end -- 393
allEntries.rebuildEntries = function() -- 399
	gamesInDev = { } -- 400
	do -- 401
		local _accum_0 = { } -- 401
		local _len_0 = 1 -- 401
		local _list_0 = allEntries.builtinTools -- 401
		for _index_0 = 1, #_list_0 do -- 401
			local tool = _list_0[_index_0] -- 401
			_accum_0[_len_0] = tool -- 401
			_len_0 = _len_0 + 1 -- 401
		end -- 401
		doraTools = _accum_0 -- 401
	end -- 401
	local _list_0 = allEntries.projectEntries -- 402
	for _index_0 = 1, #_list_0 do -- 402
		local entry = _list_0[_index_0] -- 402
		if isToolEntry(entry) then -- 403
			entry.kind = "tool" -- 404
			doraTools[#doraTools + 1] = entry -- 405
		else -- 407
			entry.kind = "game" -- 407
			gamesInDev[#gamesInDev + 1] = entry -- 408
		end -- 403
	end -- 402
	for i = #allEntries, 1, -1 do -- 409
		allEntries[i] = nil -- 410
	end -- 409
	for _index_0 = 1, #gamesInDev do -- 411
		local game = gamesInDev[_index_0] -- 411
		allEntries[#allEntries + 1] = game -- 412
		local examples, tests = game.examples, game.tests -- 413
		for _index_1 = 1, #examples do -- 414
			local example = examples[_index_1] -- 414
			allEntries[#allEntries + 1] = example -- 415
		end -- 414
		for _index_1 = 1, #tests do -- 416
			local test = tests[_index_1] -- 416
			allEntries[#allEntries + 1] = test -- 417
		end -- 416
	end -- 411
end -- 399
local updateEntries -- 419
updateEntries = function() -- 419
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 420
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 421
	local _list_0 = allEntries.builtinTools -- 422
	for _index_0 = 1, #_list_0 do -- 422
		local tool = _list_0[_index_0] -- 422
		tool.kind = "tool" -- 423
		tool.builtin = true -- 424
		if tool.entryName == "RepositoryImporter" then -- 425
			tool.repo = { -- 426
				title = { -- 426
					en = "Import repository", -- 426
					zh = "从仓库导入" -- 426
				} -- 426
			} -- 426
		end -- 425
	end -- 422
	return allEntries.rebuildEntries() -- 427
end -- 419
allEntries.refreshDirtyProjects = function() -- 429
	if not allEntries.hasDirty then -- 430
		return -- 430
	end -- 430
	local dirty = allEntries.dirty -- 431
	allEntries.dirty = { } -- 432
	allEntries.hasDirty = false -- 433
	for projectPath in pairs(dirty) do -- 434
		do -- 435
			local _accum_0 = { } -- 435
			local _len_0 = 1 -- 435
			local _list_0 = allEntries.projectEntries -- 435
			for _index_0 = 1, #_list_0 do -- 435
				local entry = _list_0[_index_0] -- 435
				if entry.projectPath ~= projectPath then -- 435
					_accum_0[_len_0] = entry -- 435
					_len_0 = _len_0 + 1 -- 435
				end -- 435
			end -- 435
			allEntries.projectEntries = _accum_0 -- 435
		end -- 435
		local parentPath = Path:getPath(projectPath) -- 436
		local dir = Path:getFilename(projectPath) -- 437
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 438
		for _index_0 = 1, #_list_0 do -- 438
			local entry = _list_0[_index_0] -- 438
			if entry.projectPath == projectPath then -- 439
				do -- 440
					local _obj_0 = allEntries.projectEntries -- 440
					_obj_0[#_obj_0 + 1] = entry -- 440
				end -- 440
				break -- 441
			end -- 439
		end -- 438
	end -- 434
	table.sort(allEntries.projectEntries, function(a, b) -- 442
		return a.entryName < b.entryName -- 442
	end) -- 442
	return allEntries.rebuildEntries() -- 443
end -- 429
updateEntries() -- 445
local getLaunchEntries -- 447
getLaunchEntries = function(refresh) -- 447
	if refresh == nil then -- 447
		refresh = false -- 447
	end -- 447
	if refresh then -- 448
		updateEntries() -- 448
	end -- 448
	local toInfo -- 449
	toInfo = function(entry, kind) -- 449
		local file = entry.fileName -- 450
		local asProj = not entry.builtin -- 451
		return { -- 453
			name = getEntryTitle(entry), -- 453
			file = file, -- 454
			kind = kind, -- 455
			asProj = asProj -- 456
		} -- 452
	end -- 449
	local games -- 458
	do -- 458
		local _accum_0 = { } -- 458
		local _len_0 = 1 -- 458
		for _index_0 = 1, #gamesInDev do -- 458
			local game = gamesInDev[_index_0] -- 458
			_accum_0[_len_0] = toInfo(game, "game") -- 458
			_len_0 = _len_0 + 1 -- 458
		end -- 458
		games = _accum_0 -- 458
	end -- 458
	local tools -- 459
	do -- 459
		local _accum_0 = { } -- 459
		local _len_0 = 1 -- 459
		for _index_0 = 1, #doraTools do -- 459
			local tool = doraTools[_index_0] -- 459
			_accum_0[_len_0] = toInfo(tool, "tool") -- 459
			_len_0 = _len_0 + 1 -- 459
		end -- 459
		tools = _accum_0 -- 459
	end -- 459
	return { -- 460
		games = games, -- 460
		tools = tools -- 460
	} -- 460
end -- 447
_module_0["getLaunchEntries"] = getLaunchEntries -- 447
local _anon_func_2 = function(entry, useChinese) -- 477
	local _obj_0 = entry.repo -- 477
	if _obj_0 ~= nil then -- 477
		local _obj_1 = _obj_0.description -- 477
		if _obj_1 ~= nil then -- 477
			return _obj_1[useChinese and "zh" or "en"] -- 477
		end -- 477
		return nil -- 477
	end -- 477
	return nil -- 477
end -- 477
local getMobileFeedEntries -- 462
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 462
	if refresh == nil then -- 462
		refresh = false -- 462
	end -- 462
	if dirtyProjectPath == nil then -- 462
		dirtyProjectPath = nil -- 462
	end -- 462
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 463
		allEntries.dirty[dirtyProjectPath] = true -- 464
		allEntries.hasDirty = true -- 465
	end -- 463
	if refresh then -- 466
		allEntries.dirty = { } -- 467
		allEntries.hasDirty = false -- 468
		updateEntries() -- 469
	else -- 471
		allEntries.refreshDirtyProjects() -- 471
	end -- 466
	local items = { } -- 472
	for _index_0 = 1, #gamesInDev do -- 473
		local entry = gamesInDev[_index_0] -- 473
		items[#items + 1] = { -- 475
			id = entry.entryName, -- 475
			title = getEntryTitle(entry), -- 476
			description = _anon_func_2(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 477
			fileName = entry.fileName, -- 478
			workDir = Path:getPath(entry.fileName), -- 479
			bannerFile = entry.bannerFile, -- 480
			needsBuild = entry.needsBuild, -- 481
			kind = "local" -- 482
		} -- 474
	end -- 473
	return items -- 484
end -- 462
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 462
local doCompile -- 486
doCompile = function(minify) -- 486
	if building then -- 487
		return -- 487
	end -- 487
	building = true -- 488
	local startTime = App.runningTime -- 489
	local luaFiles = { } -- 490
	local yueFiles = { } -- 491
	local xmlFiles = { } -- 492
	local tlFiles = { } -- 493
	local writablePath = Content.writablePath -- 494
	local buildPaths = { -- 496
		{ -- 497
			Content.assetPath, -- 497
			Path(writablePath, ".build"), -- 498
			"" -- 499
		} -- 496
	} -- 495
	for _index_0 = 1, #gamesInDev do -- 502
		local _des_0 = gamesInDev[_index_0] -- 502
		local fileName = _des_0.fileName -- 502
		local gamePath = Path:getPath(Path:getRelative(fileName, writablePath)) -- 503
		buildPaths[#buildPaths + 1] = { -- 505
			Path(writablePath, gamePath), -- 505
			Path(writablePath, ".build", gamePath), -- 506
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 507
			gamePath -- 508
		} -- 504
	end -- 502
	for _index_0 = 1, #buildPaths do -- 509
		local _des_0 = buildPaths[_index_0] -- 509
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 509
		if not Content:exist(inputPath) then -- 510
			goto _continue_0 -- 510
		end -- 510
		local _list_0 = getAllFiles(inputPath, { -- 512
			"lua" -- 512
		}) -- 512
		for _index_1 = 1, #_list_0 do -- 512
			local file = _list_0[_index_1] -- 512
			luaFiles[#luaFiles + 1] = { -- 514
				file, -- 514
				Path(inputPath, file), -- 515
				Path(outputPath, file), -- 516
				gamePath -- 517
			} -- 513
		end -- 512
		local _list_1 = getAllFiles(inputPath, { -- 519
			yueext -- 519
		}) -- 519
		for _index_1 = 1, #_list_1 do -- 519
			local file = _list_1[_index_1] -- 519
			yueFiles[#yueFiles + 1] = { -- 521
				file, -- 521
				Path(inputPath, file), -- 522
				Path(outputPath, Path:replaceExt(file, "lua")), -- 523
				searchPath, -- 524
				gamePath -- 525
			} -- 520
		end -- 519
		local _list_2 = getAllFiles(inputPath, { -- 527
			"xml" -- 527
		}) -- 527
		for _index_1 = 1, #_list_2 do -- 527
			local file = _list_2[_index_1] -- 527
			xmlFiles[#xmlFiles + 1] = { -- 529
				file, -- 529
				Path(inputPath, file), -- 530
				Path(outputPath, Path:replaceExt(file, "lua")), -- 531
				gamePath -- 532
			} -- 528
		end -- 527
		local _list_3 = getAllFiles(inputPath, { -- 534
			"tl" -- 534
		}) -- 534
		for _index_1 = 1, #_list_3 do -- 534
			local file = _list_3[_index_1] -- 534
			if not file:match(".*%.d%.tl$") then -- 535
				tlFiles[#tlFiles + 1] = { -- 537
					file, -- 537
					Path(inputPath, file), -- 538
					Path(outputPath, Path:replaceExt(file, "lua")), -- 539
					searchPath, -- 540
					gamePath -- 541
				} -- 536
			end -- 535
		end -- 534
		::_continue_0:: -- 510
	end -- 509
	local paths -- 543
	do -- 543
		local _tbl_0 = { } -- 543
		local _list_0 = { -- 544
			luaFiles, -- 544
			yueFiles, -- 544
			xmlFiles, -- 544
			tlFiles -- 544
		} -- 544
		for _index_0 = 1, #_list_0 do -- 544
			local files = _list_0[_index_0] -- 544
			for _index_1 = 1, #files do -- 545
				local file = files[_index_1] -- 545
				_tbl_0[Path:getPath(file[3])] = true -- 543
			end -- 543
		end -- 543
		paths = _tbl_0 -- 543
	end -- 543
	for path in pairs(paths) do -- 547
		Content:mkdir(path) -- 547
	end -- 547
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 549
	local fileCount = 0 -- 550
	local errors = { } -- 551
	for _index_0 = 1, #yueFiles do -- 552
		local _des_0 = yueFiles[_index_0] -- 552
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 552
		local filename -- 553
		if gamePath then -- 553
			filename = Path(gamePath, file) -- 553
		else -- 553
			filename = file -- 553
		end -- 553
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 554
			if not codes then -- 555
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 556
				return -- 557
			end -- 555
			local success, result = LintYueGlobals(codes, globals) -- 558
			local yueCodes -- 559
			if not success then -- 560
				yueCodes = Content:load(input) -- 561
				if yueCodes then -- 561
					local CheckTIC80Code -- 562
					do -- 562
						local _obj_0 = require("Utils") -- 562
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 562
					end -- 562
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 563
					if isTIC80 then -- 564
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 565
					end -- 564
				end -- 561
			end -- 560
			if success then -- 566
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 567
			else -- 569
				if yueCodes then -- 569
					local globalErrors = { } -- 570
					for _index_1 = 1, #result do -- 571
						local _des_1 = result[_index_1] -- 571
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 571
						local countLine = 1 -- 572
						local code = "" -- 573
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 574
							if countLine == line then -- 575
								code = lineCode -- 576
								break -- 577
							end -- 575
							countLine = countLine + 1 -- 578
						end -- 574
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 579
					end -- 571
					if #globalErrors > 0 then -- 580
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 580
					end -- 580
				else -- 582
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 582
				end -- 569
				if #errors == 0 then -- 583
					return codes -- 583
				end -- 583
			end -- 566
		end, function(success) -- 554
			if success then -- 584
				print("Yue compiled: " .. tostring(filename)) -- 584
			end -- 584
			fileCount = fileCount + 1 -- 585
		end) -- 554
	end -- 552
	thread(function() -- 587
		for _index_0 = 1, #xmlFiles do -- 588
			local _des_0 = xmlFiles[_index_0] -- 588
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 588
			local filename -- 589
			if gamePath then -- 589
				filename = Path(gamePath, file) -- 589
			else -- 589
				filename = file -- 589
			end -- 589
			local sourceCodes = Content:loadAsync(input) -- 590
			local codes, err = xml.tolua(sourceCodes) -- 591
			if not codes then -- 592
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 593
			else -- 595
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 595
				print("Xml compiled: " .. tostring(filename)) -- 596
			end -- 592
			fileCount = fileCount + 1 -- 597
		end -- 588
	end) -- 587
	thread(function() -- 599
		for _index_0 = 1, #tlFiles do -- 600
			local _des_0 = tlFiles[_index_0] -- 600
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 600
			local filename -- 601
			if gamePath then -- 601
				filename = Path(gamePath, file) -- 601
			else -- 601
				filename = file -- 601
			end -- 601
			local sourceCodes = Content:loadAsync(input) -- 602
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 603
			if not codes then -- 604
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 605
			else -- 607
				Content:saveAsync(output, codes) -- 607
				print("Teal compiled: " .. tostring(filename)) -- 608
			end -- 604
			fileCount = fileCount + 1 -- 609
		end -- 600
	end) -- 599
	return thread(function() -- 611
		wait(function() -- 612
			return fileCount == totalFiles -- 612
		end) -- 612
		if minify then -- 613
			local _list_0 = { -- 614
				yueFiles, -- 614
				xmlFiles, -- 614
				tlFiles -- 614
			} -- 614
			for _index_0 = 1, #_list_0 do -- 614
				local files = _list_0[_index_0] -- 614
				for _index_1 = 1, #files do -- 614
					local file = files[_index_1] -- 614
					local output = Path:replaceExt(file[3], "lua") -- 615
					luaFiles[#luaFiles + 1] = { -- 617
						Path:replaceExt(file[1], "lua"), -- 617
						output, -- 618
						output -- 619
					} -- 616
				end -- 614
			end -- 614
			local FormatMini -- 621
			do -- 621
				local _obj_0 = require("luaminify") -- 621
				FormatMini = _obj_0.FormatMini -- 621
			end -- 621
			for _index_0 = 1, #luaFiles do -- 622
				local _des_0 = luaFiles[_index_0] -- 622
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 622
				if Content:exist(input) then -- 623
					local sourceCodes = Content:loadAsync(input) -- 624
					local res, err = FormatMini(sourceCodes) -- 625
					if res then -- 626
						Content:saveAsync(output, res) -- 627
						print("Minify: " .. tostring(file)) -- 628
					else -- 630
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 630
					end -- 626
				else -- 632
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 632
				end -- 623
			end -- 622
			package.loaded["luaminify.FormatMini"] = nil -- 633
			package.loaded["luaminify.ParseLua"] = nil -- 634
			package.loaded["luaminify.Scope"] = nil -- 635
			package.loaded["luaminify.Util"] = nil -- 636
		end -- 613
		local errorMessage = table.concat(errors, "\n") -- 637
		if errorMessage ~= "" then -- 638
			print(errorMessage) -- 638
		end -- 638
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 639
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 640
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 641
		Content:clearPathCache() -- 642
		teal.clear() -- 643
		yue.clear() -- 644
		building = false -- 645
	end) -- 611
end -- 486
local doClean -- 647
doClean = function() -- 647
	if building then -- 648
		return -- 648
	end -- 648
	local writablePath = Content.writablePath -- 649
	local targetDir = Path(writablePath, ".build") -- 650
	Content:clearPathCache() -- 651
	if Content:remove(targetDir) then -- 652
		return print("Cleaned: " .. tostring(targetDir)) -- 653
	end -- 652
end -- 647
local screenScale = 2.0 -- 655
local scaleContent = false -- 656
local isInEntry = true -- 657
local currentEntry = nil -- 658
local footerWindow = nil -- 660
local entryWindow = nil -- 661
local testingThread = nil -- 662
local mobileMode = config.mobileFeed -- 663
allEntries.mobileControl = { } -- 664
local feedHost = nil -- 665
local remixHost = nil -- 666
local startMobileUI = nil -- 667
allEntries.mobileControl.webControlled = false -- 668
allEntries.mobileControl.mobileHosts = { } -- 669
allEntries.mobileControl.suspendedMobileHosts = { } -- 670
local trackMobileHost -- 672
trackMobileHost = function(host) -- 672
	do -- 673
		local _accum_0 = { } -- 673
		local _len_0 = 1 -- 673
		local _list_0 = allEntries.mobileControl.mobileHosts -- 673
		for _index_0 = 1, #_list_0 do -- 673
			local item = _list_0[_index_0] -- 673
			if item.parent then -- 673
				_accum_0[_len_0] = item -- 673
				_len_0 = _len_0 + 1 -- 673
			end -- 673
		end -- 673
		allEntries.mobileControl.mobileHosts = _accum_0 -- 673
	end -- 673
	do -- 674
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 674
		_obj_0[#_obj_0 + 1] = host -- 674
	end -- 674
	return host -- 675
end -- 672
local clearMobileUI -- 677
clearMobileUI = function() -- 677
	local _list_0 = allEntries.mobileControl.mobileHosts -- 678
	for _index_0 = 1, #_list_0 do -- 678
		local host = _list_0[_index_0] -- 678
		if host.parent then -- 679
			host:removeFromParent(true) -- 679
		end -- 679
	end -- 678
	allEntries.mobileControl.mobileHosts = { } -- 680
	allEntries.mobileControl.suspendedMobileHosts = { } -- 681
	feedHost = nil -- 682
	remixHost = nil -- 683
end -- 677
local syncWebIDEControl -- 685
syncWebIDEControl = function() -- 685
	local connected = HttpServer.wsConnectionCount > 0 -- 686
	if connected then -- 687
		allEntries.mobileControl.pendingUIMode = nil -- 688
		local _list_0 = allEntries.mobileControl.mobileHosts -- 689
		for _index_0 = 1, #_list_0 do -- 689
			local host = _list_0[_index_0] -- 689
			if not host.parent then -- 690
				goto _continue_0 -- 690
			end -- 690
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 691
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 692
				host:emit("SuspendLocalUI") -- 693
			end -- 691
			host.visible = false -- 694
			::_continue_0:: -- 690
		end -- 689
	elseif allEntries.mobileControl.webControlled then -- 695
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 696
			if host.parent then -- 697
				host.visible = visible -- 698
				host:emit("ResumeLocalUI") -- 699
			end -- 697
		end -- 696
		allEntries.mobileControl.suspendedMobileHosts = { } -- 700
	end -- 687
	allEntries.mobileControl.webControlled = connected -- 701
	return connected -- 702
end -- 685
local getUIMode -- 704
getUIMode = function() -- 704
	return mobileMode and "mobile" or "traditional" -- 704
end -- 704
_module_0["getUIMode"] = getUIMode -- 704
local setUIMode -- 705
setUIMode = function(mode) -- 705
	if not (("mobile" == mode or "traditional" == mode)) then -- 706
		return false -- 706
	end -- 706
	if HttpServer.wsConnectionCount > 0 then -- 707
		return false -- 707
	end -- 707
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 708
		return false -- 708
	end -- 708
	local wantsMobile = mode == "mobile" -- 709
	if wantsMobile == mobileMode then -- 710
		return true -- 710
	end -- 710
	if mobileMode then -- 711
		if not (feedHost and feedHost.visible) then -- 712
			return false -- 712
		end -- 712
		feedHost:emit("SwitchUIMode") -- 714
		return allEntries.mobileControl.pendingUIMode == false -- 715
	end -- 711
	allEntries.mobileControl.pendingUIMode = true -- 716
	return true -- 717
end -- 705
_module_0["setUIMode"] = setUIMode -- 705
local applyUIMode -- 719
applyUIMode = function(enabled) -- 719
	if HttpServer.wsConnectionCount > 0 then -- 721
		return false -- 721
	end -- 721
	if enabled then -- 722
		local ok, err = pcall(startMobileUI) -- 723
		if not ok then -- 724
			if feedHost then -- 725
				feedHost:removeFromParent(true) -- 725
			end -- 725
			feedHost = nil -- 726
			mobileMode = false -- 727
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 728
			return false -- 729
		end -- 724
	else -- 731
		clearMobileUI() -- 731
		updateEntries() -- 732
	end -- 722
	mobileMode = enabled -- 733
	config.mobileFeed = enabled -- 734
	return true -- 735
end -- 719
local setupEventHandlers = nil -- 737
local enterEntryAsync = nil -- 738
local allClear -- 740
allClear = function() -- 740
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 742
		clearMobileUI() -- 742
	end -- 742
	local systemNodes = { } -- 745
	local preserveSystemNode -- 746
	preserveSystemNode = function(node) -- 746
		if systemNodes[node] then -- 747
			return -- 747
		end -- 747
		systemNodes[node] = true -- 748
		do -- 749
			local clip = tolua.cast(node, "ClipNode") -- 749
			if clip then -- 749
				if clip.stencil then -- 750
					preserveSystemNode(clip.stencil) -- 750
				end -- 750
			end -- 749
		end -- 749
		return node:eachChild(function(child) -- 751
			preserveSystemNode(child) -- 752
			return false -- 753
		end) -- 751
	end -- 746
	for _index_0 = 1, #Routine do -- 754
		local routine = Routine[_index_0] -- 754
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 756
			goto _continue_0 -- 757
		else -- 759
			Routine:remove(routine) -- 759
		end -- 755
		::_continue_0:: -- 755
	end -- 754
	for _index_0 = 1, #moduleCache do -- 760
		local module = moduleCache[_index_0] -- 760
		package.loaded[module] = nil -- 761
	end -- 760
	moduleCache = { } -- 762
	Director:cleanup() -- 763
	Entity:clear() -- 764
	Platformer.Data:clear() -- 765
	Platformer.UnitAction:clear() -- 766
	Audio:stopAll(0.2) -- 767
	Struct:clear() -- 768
	View.nearPlaneDistance = 0.1 -- 771
	View.farPlaneDistance = 10000 -- 772
	View.fieldOfView = 45 -- 773
	View.postEffect = nil -- 774
	View.scale = scaleContent and screenScale or 1 -- 775
	Director.clearColor = Color(0xff1a1a1a) -- 776
	teal.clear() -- 777
	yue.clear() -- 778
	preserveSystemNode(Director.systemUI) -- 781
	for _, item in pairs(ubox()) do -- 782
		local node = tolua.cast(item, "Node") -- 783
		if node then -- 783
			if not systemNodes[node] then -- 784
				node:cleanup() -- 784
			end -- 784
		end -- 783
	end -- 782
	collectgarbage() -- 785
	collectgarbage() -- 786
	Wasm:clear() -- 787
	thread(function() -- 788
		sleep() -- 789
		return Cache:removeUnused() -- 790
	end) -- 788
	setupEventHandlers() -- 791
	Content.searchPaths = searchPaths -- 792
	App.idled = true -- 793
end -- 740
_module_0["allClear"] = allClear -- 740
local clearTempFiles -- 795
clearTempFiles = function() -- 795
	local writablePath = Content.writablePath -- 796
	local uploadPath = Path(writablePath, ".upload") -- 797
	if Content:exist(uploadPath) then -- 798
		local _list_0 = Content:getDirs(uploadPath) -- 800
		for _index_0 = 1, #_list_0 do -- 800
			local dir = _list_0[_index_0] -- 800
			if dir ~= "resume" then -- 801
				Content:remove(Path(uploadPath, dir)) -- 801
			end -- 801
		end -- 800
		local _list_1 = Content:getFiles(uploadPath) -- 802
		for _index_0 = 1, #_list_1 do -- 802
			local file = _list_1[_index_0] -- 802
			Content:remove(Path(uploadPath, file)) -- 803
		end -- 802
	end -- 798
	if Content:exist(Path(writablePath, ".download")) then -- 804
		return Content:remove(Path(writablePath, ".download")) -- 804
	end -- 804
end -- 795
local waitForWebStart = true -- 806
thread(function() -- 807
	sleep(2) -- 808
	waitForWebStart = false -- 809
end) -- 807
local reloadDevEntry -- 811
reloadDevEntry = function() -- 811
	return thread(function() -- 811
		waitForWebStart = true -- 812
		doClean() -- 813
		allClear() -- 814
		_G.require = oldRequire -- 815
		Dora.require = oldRequire -- 816
		package.loaded["Script.Dev.Entry"] = nil -- 817
		package.loaded["Script.Dev.WebServer"] = nil -- 818
		return Director.systemScheduler:schedule(function() -- 819
			Routine:clear() -- 820
			oldRequire("Script.Dev.Entry") -- 821
			return true -- 822
		end) -- 819
	end) -- 811
end -- 811
local setWorkspace -- 824
setWorkspace = function(path) -- 824
	clearTempFiles() -- 825
	Content.writablePath = path -- 826
	config.writablePath = Content.writablePath -- 827
	return thread(function() -- 828
		sleep() -- 829
		return reloadDevEntry() -- 830
	end) -- 828
end -- 824
_module_0["setWorkspace"] = setWorkspace -- 824
local chooseWorkspace -- 832
chooseWorkspace = function(callback, allowedConnections) -- 832
	if allowedConnections == nil then -- 832
		allowedConnections = nil -- 832
	end -- 832
	return App:openFileDialog(true, function(path) -- 833
		if path == "" then -- 834
			return callback({ -- 834
				success = false, -- 834
				cancelled = true -- 834
			}) -- 834
		end -- 834
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 835
			return callback({ -- 836
				success = false, -- 836
				code = "WEB_IDE_CONNECTED" -- 836
			}) -- 836
		end -- 835
		local relPath = Path:getRelative(Content.assetPath, path) -- 837
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 838
			setWorkspace(path) -- 839
			return callback({ -- 840
				success = true -- 840
			}) -- 840
		else -- 842
			return callback({ -- 842
				success = false, -- 842
				code = "INVALID_WORKSPACE" -- 842
			}) -- 842
		end -- 838
	end) -- 833
end -- 832
_module_0["chooseWorkspace"] = chooseWorkspace -- 832
local quit = false -- 844
local activeSearchId = 0 -- 846
local handleSearchFiles -- 848
handleSearchFiles = function(payload) -- 848
	if not payload then -- 849
		return -- 849
	end -- 849
	local id = payload.id -- 850
	if id == nil then -- 851
		return -- 851
	end -- 851
	activeSearchId = id -- 852
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 853
	if path == nil then -- 854
		path = "" -- 854
	end -- 854
	if exts == nil then -- 855
		exts = { } -- 855
	end -- 855
	if globs == nil then -- 856
		globs = { } -- 856
	end -- 856
	if extensionLevels == nil then -- 857
		extensionLevels = { } -- 857
	end -- 857
	if pattern == nil then -- 858
		pattern = "" -- 858
	end -- 858
	if pattern == "" then -- 860
		return -- 860
	end -- 860
	local useRegex = payload.useRegex == true -- 861
	local caseSensitive = payload.caseSensitive == true -- 862
	local includeContent = payload.includeContent ~= false -- 863
	local contentWindow = payload.contentWindow or 0 -- 864
	return Director.systemScheduler:schedule(once(function() -- 865
		local stopped = false -- 866
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 867
			if activeSearchId ~= id then -- 868
				stopped = true -- 869
				return true -- 870
			end -- 868
			emit("AppWS", "Send", json.encode({ -- 872
				name = "SearchFilesResult", -- 872
				id = id, -- 872
				result = result -- 872
			})) -- 871
			return false -- 874
		end) -- 867
		return emit("AppWS", "Send", json.encode({ -- 876
			name = "SearchFilesDone", -- 876
			id = id, -- 876
			stopped = stopped -- 876
		})) -- 875
	end)) -- 865
end -- 848
local stop -- 879
stop = function() -- 879
	if isInEntry then -- 880
		return false -- 880
	end -- 880
	allClear() -- 881
	isInEntry = true -- 882
	currentEntry = nil -- 883
	return true -- 884
end -- 879
_module_0["stop"] = stop -- 879
local getCurrentEntryStatus -- 886
getCurrentEntryStatus = function() -- 886
	local entry = currentEntry -- 887
	if not (entry and not isInEntry) then -- 888
		return { -- 888
			success = true, -- 888
			running = false, -- 888
			runId = allEntries.runId -- 888
		} -- 888
	end -- 888
	local status = { -- 890
		success = true, -- 890
		running = true, -- 891
		kind = entry.runKind or "file", -- 892
		runId = allEntries.runId, -- 893
		entryName = entry.entryName, -- 894
		fileName = entry.fileName -- 895
	} -- 889
	if entry.workDir then -- 896
		status.workDir = entry.workDir -- 896
	end -- 896
	if entry.projectRoot then -- 897
		status.projectRoot = entry.projectRoot -- 897
	end -- 897
	if entry.returnToEditor then -- 898
		status.returnToEditor = true -- 898
	end -- 898
	return status -- 899
end -- 886
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 886
local _anon_func_3 = function(_with_0) -- 923
	local _val_0 = App.platform -- 923
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 923
end -- 923
local _anon_func_4 = function(_with_0) -- 957
	local _val_0 = App.platform -- 957
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 957
end -- 957
setupEventHandlers = function() -- 901
	local _with_0 = Director.postNode -- 902
	if App.platform == "Windows" then -- 903
		_with_0:gslot("AppURLHandlerState", function(state) -- 904
			allEntries.urlHandlerState = state -- 905
			if state == "missing" then -- 906
				return emit("AppURLHandler", "register") -- 906
			end -- 906
		end) -- 904
		emit("AppURLHandler", "query") -- 907
	end -- 903
	_with_0:onAppEvent(function(eventType) -- 908
		if "Quit" == eventType then -- 909
			quit = true -- 910
			allClear() -- 911
			return clearTempFiles() -- 912
		elseif "Shutdown" == eventType then -- 913
			return stop() -- 914
		end -- 908
	end) -- 908
	_with_0:onAppChange(function(settingName) -- 915
		if "Theme" == settingName then -- 916
			config.themeColor = App.themeColor:toARGB() -- 917
		elseif "Locale" == settingName then -- 918
			config.locale = App.locale -- 919
			updateLocale() -- 920
			return teal.clear(true) -- 921
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 922
			if _anon_func_3(_with_0) then -- 923
				if "FullScreen" == settingName then -- 925
					config.fullScreen = App.fullScreen -- 925
				elseif "Position" == settingName then -- 926
					local _obj_0 = App.winPosition -- 926
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 926
				elseif "Size" == settingName then -- 927
					local width, height -- 928
					do -- 928
						local _obj_0 = App.winSize -- 928
						width, height = _obj_0.width, _obj_0.height -- 928
					end -- 928
					config.winWidth = width -- 929
					config.winHeight = height -- 930
				end -- 924
			end -- 923
		end -- 915
	end) -- 915
	_with_0:onAppWS(function(event) -- 931
		if event.type == "Close" then -- 932
			if HttpServer.wsConnectionCount == 0 then -- 933
				updateEntries() -- 934
			end -- 933
			return -- 935
		end -- 932
		if not (event.type == "Receive") then -- 936
			return -- 936
		end -- 936
		local data = json.decode(event.msg) -- 937
		if not data then -- 938
			return -- 938
		end -- 938
		local _exp_0 = data.name -- 939
		if "SearchFiles" == _exp_0 then -- 940
			return handleSearchFiles(data) -- 941
		elseif "SearchFilesStop" == _exp_0 then -- 942
			if data.id == nil or data.id == activeSearchId then -- 943
				activeSearchId = 0 -- 944
			end -- 943
		end -- 939
	end) -- 931
	_with_0:slot("UpdateEntries", function() -- 945
		return updateEntries() -- 945
	end) -- 945
	_with_0:gslot("RepositoryImport", function(repository) -- 946
		return Director.systemScheduler:schedule(once(function() -- 947
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 948
				local importIDE = oldRequire("Dev.ImportIDE") -- 949
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 950
			end -- 948
			if mobileMode then -- 953
				clearMobileUI() -- 953
			end -- 953
			allClear() -- 954
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 957
				emit("AppWebView", "/ide/hide", false) -- 957
			end -- 957
			return enterEntryAsync({ -- 959
				entryName = "RepositoryImporter", -- 959
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 960
				runKind = "tool", -- 961
				argument = repository -- 962
			}) -- 958
		end)) -- 947
	end) -- 946
	_with_0:gslot("RepositoryImported", function() -- 964
		return updateEntries() -- 964
	end) -- 964
	_with_0:gslot("RepositoryImportRun", function(file) -- 965
		return Director.systemScheduler:schedule(once(function() -- 966
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 967
				return -- 967
			end -- 967
			allEntries.importRestoreIDE = false -- 968
			allClear() -- 969
			return enterEntryAsync({ -- 970
				entryName = Path:getName(Path:getPath(file)), -- 970
				fileName = Path:replaceExt(file, ""), -- 970
				workDir = Path:getPath(file), -- 970
				runKind = "project" -- 970
			}) -- 970
		end)) -- 966
	end) -- 965
	_with_0:gslot("RepositoryImportDone", function() -- 971
		return Director.systemScheduler:schedule(once(function() -- 972
			stop() -- 973
			if allEntries.importRestoreIDE then -- 974
				allEntries.importRestoreIDE = false -- 975
				return emit("AppWebView", "/ide/show", true) -- 976
			end -- 974
		end)) -- 972
	end) -- 971
	_with_0:gslot("RepositoryImportReveal", function(file) -- 977
		return Director.systemScheduler:schedule(once(function() -- 978
			stop() -- 979
			updateEntries() -- 980
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 981
			allEntries.importReveal = true -- 982
		end)) -- 978
	end) -- 977
	return _with_0 -- 902
end -- 901
setupEventHandlers() -- 985
clearTempFiles() -- 986
local downloadFile -- 988
downloadFile = function(url, target) -- 988
	return Director.systemScheduler:schedule(once(function() -- 988
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 989
			if quit then -- 990
				return true -- 990
			end -- 990
			emit("AppWS", "Send", json.encode({ -- 992
				name = "Download", -- 992
				url = url, -- 992
				status = "downloading", -- 992
				progress = current / total -- 993
			})) -- 991
			return false -- 989
		end) -- 989
		return emit("AppWS", "Send", json.encode(success and { -- 996
			name = "Download", -- 996
			url = url, -- 996
			status = "completed", -- 996
			progress = 1.0 -- 997
		} or { -- 999
			name = "Download", -- 999
			url = url, -- 999
			status = "failed", -- 999
			progress = 0.0 -- 1000
		})) -- 995
	end)) -- 988
end -- 988
_module_0["downloadFile"] = downloadFile -- 988
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1016
	if workDir == nil then -- 1016
		workDir = entry.projectPath or Path:getPath(file) -- 1016
	end -- 1016
	local _list_0 = GetProjectSearchPaths(workDir) -- 1017
	for _index_0 = 1, #_list_0 do -- 1017
		local directory = _list_0[_index_0] -- 1017
		Content:insertSearchPath(1, directory) -- 1018
	end -- 1017
	local result = require(file) -- 1019
	if "function" == type(result) then -- 1020
		result(entry.argument) -- 1020
	end -- 1020
	return nil -- 1021
end -- 1016
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1053
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1053
	label.alignment = "Left" -- 1054
	label.textWidth = width - fontSize -- 1055
	label.text = err -- 1056
	return label -- 1053
end -- 1053
enterEntryAsync = function(entry) -- 1003
	if entry.runKind == "file" and entry.fileName == Path(Content.assetPath, "Script", "Tools", "RepositoryImporter") then -- 1004
		allEntries.importRestoreIDE = oldRequire("Dev.ImportIDE").getNativeState() == "visible" -- 1005
	end -- 1004
	allEntries.runId = allEntries.runId + 1 -- 1006
	local launchRunId = allEntries.runId -- 1007
	isInEntry = false -- 1008
	App.idled = false -- 1009
	emit(Profiler.EventName, "ClearLoader") -- 1010
	currentEntry = entry -- 1011
	local file, workDir = entry.fileName, entry.workDir -- 1012
	sleep() -- 1013
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1014
		return false, "superseded" -- 1014
	end -- 1014
	local success, failure = xpcall(_anon_func_5, function(msg) -- 1021
		return debug.traceback(msg) -- 1023
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1015
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1024
		return false, "superseded" -- 1024
	end -- 1024
	if not success then -- 1025
		local err = failure -- 1026
		Log("Error", err) -- 1027
		allClear() -- 1028
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1029
		local viewWidth, viewHeight -- 1030
		do -- 1030
			local _obj_0 = View.size -- 1030
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1030
		end -- 1030
		local width, height = viewWidth - 20, viewHeight - 20 -- 1031
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1032
		Director.ui:addChild((function() -- 1033
			local root = AlignNode() -- 1033
			do -- 1034
				local _obj_0 = App.bufferSize -- 1034
				width, height = _obj_0.width, _obj_0.height -- 1034
			end -- 1034
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1035
			root:onAppChange(function(settingName) -- 1036
				if settingName == "Size" then -- 1036
					do -- 1037
						local _obj_0 = App.bufferSize -- 1037
						width, height = _obj_0.width, _obj_0.height -- 1037
					end -- 1037
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1038
				end -- 1036
			end) -- 1036
			root:addChild((function() -- 1039
				local _with_0 = ScrollArea({ -- 1040
					width = width, -- 1040
					height = height, -- 1041
					paddingX = 0, -- 1042
					paddingY = 50, -- 1043
					viewWidth = height, -- 1044
					viewHeight = height -- 1045
				}) -- 1039
				root:onAlignLayout(function(w, h) -- 1047
					_with_0.position = Vec2(w / 2, h / 2) -- 1048
					w = w - 20 -- 1049
					h = h - 20 -- 1050
					_with_0.view.children.first.textWidth = w - fontSize -- 1051
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1052
				end) -- 1047
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1053
				return _with_0 -- 1039
			end)()) -- 1039
			return root -- 1033
		end)()) -- 1033
	end -- 1025
	return success, failure -- 1057
end -- 1003
_module_0["enterEntryAsync"] = enterEntryAsync -- 1003
local enterDemoEntry -- 1059
enterDemoEntry = function(entry) -- 1059
	return thread(function() -- 1059
		return enterEntryAsync(entry) -- 1059
	end) -- 1059
end -- 1059
local reloadCurrentEntry -- 1061
reloadCurrentEntry = function() -- 1061
	if currentEntry then -- 1062
		allClear() -- 1063
		return enterDemoEntry(currentEntry) -- 1064
	end -- 1062
end -- 1061
Director.clearColor = Color(0xff1a1a1a) -- 1066
local descColor = Color(0xffa1a1a1) -- 1067
local extraOperations -- 1070
do -- 1070
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1071
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1072
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1073
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1074
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1075
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1076
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1077
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1078
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1079
	local ossLicenses = nil -- 1080
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1081
	local workspaceState = { -- 1082
		failedSetFolder = false, -- 1082
		copyPathFeedbackUntil = 0 -- 1082
	} -- 1082
	local statusFlags = { -- 1083
		"NoResize", -- 1083
		"NoMove", -- 1083
		"NoCollapse", -- 1083
		"AlwaysAutoResize", -- 1083
		"NoSavedSettings" -- 1083
	} -- 1083
	extraOperations = function() -- 1090
		local zh = useChinese -- 1091
		if isDesktop then -- 1092
			local alwaysOnTop = config.alwaysOnTop -- 1093
			do -- 1094
				local changed -- 1094
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1094
				if changed then -- 1094
					App.alwaysOnTop = alwaysOnTop -- 1095
					config.alwaysOnTop = alwaysOnTop -- 1096
				end -- 1094
			end -- 1094
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1097
			do -- 1098
				local changed -- 1098
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1098
				if changed then -- 1098
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1099
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1100
				end -- 1098
			end -- 1098
			SameLine() -- 1101
			TextColored(descColor, "(?)") -- 1102
			if IsItemHovered() then -- 1103
				BeginTooltip(function() -- 1104
					return PushTextWrapPos(360, function() -- 1105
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1106
					end) -- 1105
				end) -- 1104
			end -- 1103
		end -- 1092
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1121
		do -- 1125
			local changed -- 1125
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1125
			if changed then -- 1125
				config.showPreview = showPreview -- 1126
				updateEntries() -- 1127
				if not showPreview then -- 1128
					thread(function() -- 1129
						collectgarbage() -- 1130
						return Cache:removeUnused("Texture") -- 1131
					end) -- 1129
				end -- 1128
			end -- 1125
		end -- 1125
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1132
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1133
			if changed then -- 1133
				config.webIDEEnabled = webIDEEnabled -- 1134
				App.webIDEEnabled = webIDEEnabled -- 1135
			end -- 1133
		end -- 1132
		do -- 1136
			local themeColor = App.themeColor -- 1137
			local writablePath = config.writablePath -- 1138
			SeparatorText(zh and "工作目录" or "Workspace") -- 1139
			PushTextWrapPos(400, function() -- 1140
				return TextColored(themeColor, writablePath) -- 1141
			end) -- 1140
			if not isDesktop then -- 1142
				goto skipSetting -- 1142
			end -- 1142
			if Button(zh and "复制路径" or "Copy Path") then -- 1143
				App:setClipboardText(writablePath) -- 1144
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1145
			end -- 1143
			SameLine() -- 1146
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1147
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1148
					workspaceState.missingWorkspace = nil -- 1149
					if App.platform == "Windows" then -- 1150
						App:openURL(writablePath) -- 1151
					else -- 1153
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1153
							return string.format("%%%02X", char:byte()) -- 1153
						end) -- 1153
						App:openURL("file://" .. encodedPath) -- 1154
					end -- 1150
				else -- 1156
					workspaceState.missingWorkspace = writablePath -- 1156
				end -- 1148
			end -- 1147
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1157
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1158
			end -- 1157
			if workspaceState.missingWorkspace ~= writablePath then -- 1159
				workspaceState.missingWorkspace = nil -- 1159
			end -- 1159
			if workspaceState.missingWorkspace then -- 1160
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1161
			end -- 1160
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1162
			if Button(zh and "改变目录" or "Set Folder") then -- 1163
				chooseWorkspace(function(result) -- 1164
					if result.code == "INVALID_WORKSPACE" then -- 1165
						workspaceState.failedSetFolder = true -- 1165
					end -- 1165
				end) -- 1164
			end -- 1163
			if workspaceState.failedSetFolder then -- 1166
				workspaceState.failedSetFolder = false -- 1167
				OpenPopup(popupName) -- 1168
			end -- 1166
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1169
			BeginPopupModal(popupName, statusFlags, function() -- 1170
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1171
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1172
					return CloseCurrentPopup() -- 1173
				end -- 1172
			end) -- 1170
			SameLine() -- 1174
			if Button(zh and "使用默认" or "Use Default") then -- 1175
				setWorkspace(Content.appPath) -- 1176
			end -- 1175
			Separator() -- 1177
			::skipSetting:: -- 1178
		end -- 1136
		renderAgentStorage(zh) -- 1179
		if isOSSLicenseExist then -- 1180
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1181
				if not ossLicenses then -- 1182
					local licenseText = Content:load("LICENSES") -- 1183
					if licenseText then -- 1183
						local GSplit -- 1184
						do -- 1184
							local _obj_0 = require("Utils") -- 1184
							GSplit = _obj_0.GSplit -- 1184
						end -- 1184
						ossLicenses = { } -- 1185
						licenseText = licenseText:gsub("\r\n", "\n") -- 1186
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1187
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1188
							if name then -- 1188
								ossLicenses[#ossLicenses + 1] = { -- 1189
									name, -- 1189
									text -- 1189
								} -- 1189
							end -- 1188
						end -- 1187
					end -- 1183
				end -- 1182
				if ossLicenses then -- 1190
					OpenPopup(ossLicensePopup) -- 1190
				end -- 1190
			end -- 1181
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1191
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1192
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1193
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1194
				return BeginPopupModal(ossLicensePopup, true, { -- 1197
					"NoSavedSettings" -- 1197
				}, function() -- 1198
					for _index_0 = 1, #ossLicenses do -- 1199
						local _des_0 = ossLicenses[_index_0] -- 1199
						local firstLine, text = _des_0[1], _des_0[2] -- 1199
						local name, license = firstLine:match("(.+): (.+)") -- 1201
						if name then -- 1201
							TextColored(themeColor, name) -- 1202
							SameLine() -- 1203
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1204
								return TextWrapped(text) -- 1204
							end) -- 1204
						end -- 1201
					end -- 1199
				end) -- 1194
			end) -- 1194
		end -- 1180
		if not App.debugging then -- 1207
			return -- 1207
		end -- 1207
		return TreeNode(zh and "开发操作" or "Development", function() -- 1208
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1209
				OpenPopup("build") -- 1209
			end -- 1209
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1210
				return BeginPopup("build", function() -- 1210
					if Selectable(zh and "编译" or "Compile") then -- 1211
						doCompile(false) -- 1211
					end -- 1211
					Separator() -- 1212
					if Selectable(zh and "压缩" or "Minify") then -- 1213
						doCompile(true) -- 1213
					end -- 1213
					Separator() -- 1214
					if Selectable(zh and "清理" or "Clean") then -- 1215
						return doClean() -- 1215
					end -- 1215
				end) -- 1210
			end) -- 1210
			if isInEntry then -- 1216
				if waitForWebStart then -- 1217
					BeginDisabled(function() -- 1218
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1218
					end) -- 1218
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1219
					reloadDevEntry() -- 1220
				end -- 1217
			end -- 1216
			do -- 1221
				local changed -- 1221
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1221
				if changed then -- 1221
					View.scale = scaleContent and screenScale or 1 -- 1222
				end -- 1221
			end -- 1221
			do -- 1223
				local changed -- 1223
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1223
				if changed then -- 1223
					config.engineDev = engineDev -- 1224
				end -- 1223
			end -- 1223
			do -- 1225
				local changed -- 1225
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1225
				if changed then -- 1225
					config.webIDETourCompleted = webIDETourCompleted -- 1226
				end -- 1225
			end -- 1225
			if testingThread then -- 1227
				return BeginDisabled(function() -- 1228
					return Button(zh and "开始自动测试" or "Test automatically") -- 1228
				end) -- 1228
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1229
				testingThread = thread(function() -- 1230
					local _ <close> = setmetatable({ }, { -- 1231
						__close = function() -- 1231
							allClear() -- 1232
							testingThread = nil -- 1233
							isInEntry = true -- 1234
							currentEntry = nil -- 1235
							return print("Testing done!") -- 1236
						end -- 1231
					}) -- 1231
					for _, entry in ipairs(allEntries) do -- 1237
						allClear() -- 1238
						print("Start " .. tostring(entry.entryName)) -- 1239
						enterDemoEntry(entry) -- 1240
						sleep(2) -- 1241
						print("Stop " .. tostring(entry.entryName)) -- 1242
					end -- 1237
				end) -- 1230
			end -- 1227
		end) -- 1208
	end -- 1090
end -- 1070
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1244
local iconTex = nil -- 1245
Director.systemScheduler:schedule(once(function() -- 1246
	if Cache:loadAsync(icon) then -- 1246
		iconTex = Texture2D(icon) -- 1246
	end -- 1246
end)) -- 1246
local webStatus = nil -- 1248
local urlClicked = nil -- 1249
local authCode = string.format("%06d", math.random(0, 999999)) -- 1251
local authCodeExpiresAt = os.time() + 30.0 -- 1253
local invalidateAuthCode -- 1254
invalidateAuthCode = function() -- 1254
	authCode = string.format("%06d", math.random(0, 999999)) -- 1255
	authCodeExpiresAt = os.time() + 30.0 -- 1256
end -- 1254
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1254
local getAuthCode -- 1257
getAuthCode = function() -- 1257
	if os.time() >= authCodeExpiresAt then -- 1258
		invalidateAuthCode() -- 1258
	end -- 1258
	return authCode -- 1259
end -- 1257
_module_0["getAuthCode"] = getAuthCode -- 1257
local AuthSession -- 1261
do -- 1261
	local pending = nil -- 1262
	local session = nil -- 1263
	AuthSession = { -- 1265
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1265
			pending = { -- 1267
				sessionId = sessionId, -- 1267
				confirmCode = confirmCode, -- 1268
				expiresAt = expiresAt, -- 1269
				ttl = ttl, -- 1270
				approved = false -- 1271
			} -- 1266
		end, -- 1265
		getPending = function() -- 1273
			return pending -- 1273
		end, -- 1273
		approvePending = function(sessionId) -- 1275
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1276
				pending.approved = true -- 1277
				return true -- 1278
			end -- 1276
			return false -- 1279
		end, -- 1275
		clearPending = function() -- 1281
			pending = nil -- 1281
		end, -- 1281
		setSession = function(sessionId, sessionSecret) -- 1283
			session = { -- 1285
				sessionId = sessionId, -- 1285
				sessionSecret = sessionSecret -- 1286
			} -- 1284
		end, -- 1283
		getSession = function() -- 1288
			return session -- 1288
		end -- 1288
	} -- 1264
end -- 1261
_module_0["AuthSession"] = AuthSession -- 1261
local transparant = Color(0x0) -- 1291
local windowFlags = { -- 1292
	"NoTitleBar", -- 1292
	"NoResize", -- 1292
	"NoMove", -- 1292
	"NoCollapse", -- 1292
	"NoSavedSettings", -- 1292
	"NoFocusOnAppearing", -- 1292
	"NoBringToFrontOnFocus" -- 1292
} -- 1292
local statusFlags = { -- 1301
	"NoTitleBar", -- 1301
	"NoResize", -- 1301
	"NoMove", -- 1301
	"NoCollapse", -- 1301
	"AlwaysAutoResize", -- 1301
	"NoSavedSettings" -- 1301
} -- 1301
local displayWindowFlags = { -- 1309
	"NoDecoration", -- 1309
	"NoSavedSettings", -- 1309
	"NoMove", -- 1309
	"NoScrollWithMouse", -- 1309
	"AlwaysAutoResize", -- 1309
	"NoFocusOnAppearing" -- 1309
} -- 1309
local shutdownEngine -- 1317
shutdownEngine = function() -- 1317
	allClear() -- 1318
	App.devMode = false -- 1319
	return App:shutdown() -- 1320
end -- 1317
local _anon_func_7 = function(allEntries, currentIndex) -- 1401
	if currentIndex > 1 then -- 1401
		return allEntries[currentIndex - 1] -- 1402
	else -- 1404
		return allEntries[#allEntries] -- 1404
	end -- 1401
end -- 1401
local _anon_func_8 = function(allEntries, currentIndex) -- 1408
	if currentIndex < #allEntries then -- 1408
		return allEntries[currentIndex + 1] -- 1409
	else -- 1411
		return allEntries[1] -- 1411
	end -- 1408
end -- 1408
local _anon_func_9 = function(allEntries) -- 1451
	local _val_0 = allEntries.urlHandlerState -- 1451
	return "other" == _val_0 or "error" == _val_0 -- 1451
end -- 1451
do -- 1323
	local returnPos = Vec2(10, 10) -- 1324
	local returnSize = Vec2(144, 32) -- 1325
	local dragStart = nil -- 1326
	local gamepadInputWindowFlags = { -- 1327
		"NoDecoration", -- 1327
		"NoSavedSettings", -- 1327
		"NoMove", -- 1327
		"NoScrollbar", -- 1327
		"NoScrollWithMouse", -- 1327
		"NoFocusOnAppearing", -- 1327
		"NoBringToFrontOnFocus" -- 1327
	} -- 1327
	local initFooter = true -- 1336
	local gamepadInputFocused = false -- 1337
	footerWindow = threadLoop(function() -- 1338
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1339
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1340
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1341
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1342
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1343
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1344
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1345
		if mobileMode then -- 1346
			return -- 1346
		end -- 1346
		local zh = useChinese -- 1347
		if currentEntry and currentEntry.returnToEditor then -- 1348
			local width, height -- 1349
			do -- 1349
				local _obj_0 = App.visualSize -- 1349
				width, height = _obj_0.width, _obj_0.height -- 1349
			end -- 1349
			returnPos = Vec2(math.max(0, math.min(returnPos.x, width - returnSize.x)), math.max(0, math.min(returnPos.y, height - returnSize.y))) -- 1350
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1351
				SetNextWindowBgAlpha(0) -- 1352
				SetNextWindowPos(returnPos, "Always") -- 1353
				SetNextWindowSize(returnSize, "Always") -- 1354
				Begin("##ReturnToEditor", windowFlags, function() -- 1355
					local clicked = Button(zh and "返回编辑器" or "Back to editor", returnSize) -- 1356
					if ImGui.IsItemActive() and ImGui.IsMouseDragging(0) then -- 1357
						dragStart = dragStart or returnPos -- 1358
						returnPos = dragStart + ImGui.GetMouseDragDelta(0) -- 1359
					elseif dragStart then -- 1360
						dragStart = nil -- 1361
					elseif clicked then -- 1362
						if App.webIDEEnabled then -- 1363
							return emit("AppWebView", "/ide/show", true) -- 1363
						end -- 1363
					end -- 1357
				end) -- 1355
				return -- 1364
			end) -- 1351
		end -- 1348
		if HttpServer.wsConnectionCount > 0 then -- 1365
			return -- 1366
		end -- 1365
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1367
			if App.platform == "Emscripten" then -- 1368
				stop() -- 1370
			else -- 1372
				shutdownEngine() -- 1372
			end -- 1368
		end -- 1367
		do -- 1373
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1374
			if ctrl and Keyboard:isKeyDown("Q") then -- 1375
				stop() -- 1376
			end -- 1375
			if ctrl and Keyboard:isKeyDown("Z") then -- 1377
				reloadCurrentEntry() -- 1378
			end -- 1377
			if ctrl and Keyboard:isKeyDown(",") then -- 1379
				if showFooter then -- 1380
					showStats = not showStats -- 1380
				else -- 1380
					showStats = true -- 1380
				end -- 1380
				showFooter = true -- 1381
				config.showFooter = showFooter -- 1382
				config.showStats = showStats -- 1383
			end -- 1379
			if ctrl and Keyboard:isKeyDown(".") then -- 1384
				if showFooter then -- 1385
					showConsole = not showConsole -- 1385
				else -- 1385
					showConsole = true -- 1385
				end -- 1385
				showFooter = true -- 1386
				config.showFooter = showFooter -- 1387
				config.showConsole = showConsole -- 1388
			end -- 1384
			if ctrl and Keyboard:isKeyDown("/") then -- 1389
				showFooter = not showFooter -- 1390
				config.showFooter = showFooter -- 1391
			end -- 1389
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1392
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1393
			local currentIndex = nil -- 1394
			for i, entry in ipairs(allEntries) do -- 1395
				if currentEntry == entry then -- 1396
					currentIndex = i -- 1397
				end -- 1396
			end -- 1395
			if left then -- 1398
				allClear() -- 1399
				if currentIndex == nil then -- 1400
					currentIndex = #allEntries + 1 -- 1400
				end -- 1400
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1401
			end -- 1398
			if right then -- 1405
				allClear() -- 1406
				if currentIndex == nil then -- 1407
					currentIndex = 0 -- 1407
				end -- 1407
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1408
			end -- 1405
		end -- 1373
		if not showEntry then -- 1412
			return -- 1412
		end -- 1412
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1414
			reloadDevEntry() -- 1418
		end -- 1414
		if initFooter then -- 1419
			initFooter = false -- 1420
		end -- 1419
		local width, height -- 1422
		do -- 1422
			local _obj_0 = App.visualSize -- 1422
			width, height = _obj_0.width, _obj_0.height -- 1422
		end -- 1422
		if isInEntry then -- 1423
			gamepadInputFocused = false -- 1424
		else -- 1426
			SetNextWindowBgAlpha(0.0) -- 1426
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1427
			SetNextWindowPos(Vec2.zero, "Always") -- 1428
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1429
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1430
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1431
						if not gamepadInputFocused then -- 1432
							SetWindowFocus("DoraGamepadInput") -- 1433
							gamepadInputFocused = true -- 1434
						end -- 1432
					end) -- 1431
				end) -- 1430
			end) -- 1429
		end -- 1423
		if isInEntry or showFooter then -- 1436
			SetNextWindowSize(Vec2(width, 50)) -- 1437
			SetNextWindowPos(Vec2(0, height - 50)) -- 1438
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1439
				return PushStyleVar("WindowRounding", 0, function() -- 1440
					return Begin("Footer", windowFlags, function() -- 1441
						Separator() -- 1442
						if iconTex then -- 1443
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1444
								showStats = not showStats -- 1445
								config.showStats = showStats -- 1446
							end -- 1444
							SameLine() -- 1447
						end -- 1443
						if Button(">_", Vec2(30, 30)) then -- 1448
							showConsole = not showConsole -- 1449
							config.showConsole = showConsole -- 1450
						end -- 1448
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1451
							SameLine() -- 1452
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1453
								emit("AppURLHandler", "register") -- 1454
							end -- 1453
						end -- 1451
						if isInEntry and updateState.available then -- 1455
							SameLine() -- 1456
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1457
								allClear() -- 1458
								enterDemoEntry({ -- 1460
									entryName = "SelfUpdater", -- 1460
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1461
								}) -- 1459
							end -- 1457
						end -- 1455
						if not isInEntry then -- 1462
							SameLine() -- 1463
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1464
							local currentIndex = nil -- 1465
							for i, entry in ipairs(allEntries) do -- 1466
								if currentEntry == entry then -- 1467
									currentIndex = i -- 1468
								end -- 1467
							end -- 1466
							if currentIndex then -- 1469
								if currentIndex > 1 then -- 1470
									SameLine() -- 1471
									if Button("<<", Vec2(30, 30)) then -- 1472
										allClear() -- 1473
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1474
									end -- 1472
								end -- 1470
								if currentIndex < #allEntries then -- 1475
									SameLine() -- 1476
									if Button(">>", Vec2(30, 30)) then -- 1477
										allClear() -- 1478
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1479
									end -- 1477
								end -- 1475
							end -- 1469
							SameLine() -- 1480
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1481
								reloadCurrentEntry() -- 1482
							end -- 1481
							if back then -- 1483
								allClear() -- 1484
								isInEntry = true -- 1485
								currentEntry = nil -- 1486
							end -- 1483
						end -- 1462
					end) -- 1441
				end) -- 1440
			end) -- 1439
		end -- 1436
		if isInEntry then -- 1488
			local showURL = true -- 1489
			local webIDEWidth -- 1490
			do -- 1490
				local base -- 1491
				if updateState.available then -- 1491
					base = 460 -- 1491
				else -- 1491
					base = 360 -- 1491
				end -- 1491
				local extra = 35 -- 1492
				webIDEWidth = base + extra -- 1493
			end -- 1490
			if width < webIDEWidth then -- 1494
				showURL = false -- 1494
			end -- 1494
			SetNextWindowBgAlpha(0.0) -- 1495
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1496
			Begin("Web IDE", displayWindowFlags, function() -- 1497
				local pending = AuthSession.getPending() -- 1498
				if pending and os.time() >= pending.expiresAt then -- 1499
					pending = nil -- 1499
				end -- 1499
				local hovered = false -- 1500
				if not pending and showURL then -- 1501
					do -- 1502
						local url -- 1502
						if webStatus ~= nil then -- 1502
							url = webStatus.url -- 1502
						end -- 1502
						if url then -- 1502
							if isDesktop and not config.fullScreen then -- 1503
								if urlClicked then -- 1504
									BeginDisabled(function() -- 1505
										return Button(url) -- 1505
									end) -- 1505
								elseif Button(url) then -- 1506
									urlClicked = once(function() -- 1507
										return sleep(5) -- 1507
									end) -- 1507
									App:openURL("http://localhost:8866") -- 1508
								end -- 1504
							else -- 1510
								TextColored(descColor, url) -- 1510
							end -- 1503
						else -- 1512
							TextColored(descColor, zh and '不可用' or 'not available') -- 1512
						end -- 1502
					end -- 1502
					hovered = IsItemHovered() -- 1513
				else -- 1515
					TextColored(descColor, "(?)") -- 1515
					hovered = IsItemHovered() -- 1516
				end -- 1501
				SameLine() -- 1517
				local themeColor = App.themeColor -- 1518
				if pending then -- 1519
					if not pending.approved then -- 1520
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1521
						local ttl = pending.ttl or 1 -- 1522
						PushStyleColor("Text", themeColor, function() -- 1523
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1524
							hovered = hovered or IsItemHovered() -- 1525
						end) -- 1523
						SameLine() -- 1526
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1527
							AuthSession.approvePending(pending.sessionId) -- 1528
						end -- 1527
						if hovered then -- 1529
							return BeginTooltip(function() -- 1530
								return PushTextWrapPos(280, function() -- 1531
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1532
								end) -- 1531
							end) -- 1530
						end -- 1529
					end -- 1520
				else -- 1534
					PushStyleColor("Text", themeColor, function() -- 1534
						local code = getAuthCode() -- 1535
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1536
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1537
						hovered = hovered or IsItemHovered() -- 1538
					end) -- 1534
					if hovered then -- 1539
						return BeginTooltip(function() -- 1540
							return PushTextWrapPos(280, function() -- 1541
								local url -- 1542
								if webStatus ~= nil then -- 1542
									url = webStatus.url -- 1542
								end -- 1542
								if url then -- 1542
									local address -- 1543
									if showURL then -- 1543
										address = "Web IDE" -- 1543
									else -- 1543
										address = url -- 1543
									end -- 1543
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1544
								else -- 1546
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1546
								end -- 1542
							end) -- 1541
						end) -- 1540
					end -- 1539
				end -- 1519
			end) -- 1497
		end -- 1488
		if not isInEntry then -- 1547
			SetNextWindowSize(Vec2(50, 50)) -- 1548
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1549
			PushStyleColor("WindowBg", transparant, function() -- 1550
				return Begin("Show", displayWindowFlags, function() -- 1550
					if width >= 370 then -- 1551
						local changed -- 1552
						changed, showFooter = Checkbox("##dev", showFooter) -- 1552
						if changed then -- 1552
							config.showFooter = showFooter -- 1553
						end -- 1552
					end -- 1551
				end) -- 1550
			end) -- 1550
		end -- 1547
		if isInEntry or showFooter then -- 1555
			if showStats then -- 1556
				PushStyleVar("WindowRounding", 0, function() -- 1557
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1558
					SetNextWindowSize(Vec2(0, height - 50)) -- 1559
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1560
					config.showStats = showStats -- 1561
				end) -- 1557
			end -- 1556
			if showConsole then -- 1562
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1563
				return PushStyleVar("WindowRounding", 6, function() -- 1564
					return ShowConsole() -- 1565
				end) -- 1564
			end -- 1562
		end -- 1555
	end) -- 1338
end -- 1323
do -- 1568
	local MaxWidth <const> = 960 -- 1569
	local toolOpen = false -- 1571
	local filterText = nil -- 1572
	allEntries.anyEntryMatched = false -- 1573
	allEntries.match = function(name) -- 1574
		local res = not filterText or name:lower():match(filterText) -- 1575
		if res then -- 1576
			allEntries.anyEntryMatched = true -- 1576
		end -- 1576
		return res -- 1577
	end -- 1574
	allEntries.thinSep = function() -- 1579
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1579
			return ImGui.SeparatorText("") -- 1579
		end) -- 1579
	end -- 1579
	entryWindow = threadLoop(function() -- 1581
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1582
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1583
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1584
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1585
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1586
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1587
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1588
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1589
		local connected = syncWebIDEControl() -- 1590
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1592
			if not allEntries.pendingPackagePath then -- 1593
				local path = App:takeReceivedFile() -- 1594
				if path ~= "" then -- 1595
					allEntries.pendingPackagePath = path -- 1595
				end -- 1595
			end -- 1593
			if allEntries.pendingPackagePath then -- 1596
				allEntries.mobileControl.pendingUIMode = true -- 1596
			end -- 1596
		end -- 1592
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1598
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1599
			allEntries.mobileControl.pendingUIMode = nil -- 1600
			applyUIMode(nextMode) -- 1601
		end -- 1598
		if mobileMode and not connected then -- 1602
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1603
				local _list_0 = getMobileFeedEntries() -- 1604
				for _index_0 = 1, #_list_0 do -- 1604
					local entry = _list_0[_index_0] -- 1604
					if entry.fileName == allEntries.importFocusedFile then -- 1605
						feedHost:emit("RestoreFeedEntry", entry) -- 1606
						allEntries.importReveal = false -- 1607
						break -- 1608
					end -- 1605
				end -- 1604
			end -- 1603
			if isInEntry and not feedHost then -- 1609
				applyUIMode(true) -- 1609
			end -- 1609
			return -- 1610
		end -- 1602
		if App.fpsLimited ~= config.fpsLimited then -- 1611
			config.fpsLimited = App.fpsLimited -- 1612
		end -- 1611
		if App.targetFPS ~= config.targetFPS then -- 1613
			config.targetFPS = App.targetFPS -- 1614
		end -- 1613
		if View.vsync ~= config.vsync then -- 1615
			config.vsync = View.vsync -- 1616
		end -- 1615
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1617
			config.fixedFPS = Director.scheduler.fixedFPS -- 1618
		end -- 1617
		if Director.profilerSending ~= config.webProfiler then -- 1619
			config.webProfiler = Director.profilerSending -- 1620
		end -- 1619
		if urlClicked then -- 1621
			local _, result = coroutine.resume(urlClicked) -- 1622
			if result then -- 1623
				coroutine.close(urlClicked) -- 1624
				urlClicked = nil -- 1625
			end -- 1623
		end -- 1621
		if not isInEntry then -- 1626
			return -- 1626
		end -- 1626
		local zh = useChinese -- 1627
		local themeColor = App.themeColor -- 1628
		if connected then -- 1629
			local width, height -- 1630
			do -- 1630
				local _obj_0 = App.visualSize -- 1630
				width, height = _obj_0.width, _obj_0.height -- 1630
			end -- 1630
			SetNextWindowBgAlpha(0.5) -- 1631
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1632
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1633
				Separator() -- 1634
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1635
				if iconTex then -- 1636
					Image(icon, Vec2(24, 24)) -- 1637
					SameLine() -- 1638
				end -- 1636
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1639
				TextColored(descColor, slogon) -- 1640
				return Separator() -- 1641
			end) -- 1633
			return -- 1642
		end -- 1629
		if not showEntry then -- 1643
			return -- 1643
		end -- 1643
		local fullWidth, height -- 1645
		do -- 1645
			local _obj_0 = App.visualSize -- 1645
			fullWidth, height = _obj_0.width, _obj_0.height -- 1645
		end -- 1645
		local width = math.min(MaxWidth, fullWidth) -- 1646
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1647
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1648
		SetNextWindowPos(Vec2.zero) -- 1649
		SetNextWindowBgAlpha(0) -- 1650
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1651
		do -- 1652
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1653
				return Begin("Dora Dev", windowFlags, function() -- 1654
					Dummy(Vec2(fullWidth - 20, 0)) -- 1655
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1656
					SameLine() -- 1657
					if Button(zh and "Go 模式" or "Go Mode") then -- 1658
						setUIMode("mobile") -- 1659
					end -- 1658
					if fullWidth >= 540 then -- 1660
						SameLine() -- 1661
						Dummy(Vec2(fullWidth - 540, 0)) -- 1662
						SameLine() -- 1663
						SetNextItemWidth(zh and -95 or -140) -- 1664
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1665
							"AutoSelectAll" -- 1665
						}) then -- 1665
							config.filter = filterBuf.text -- 1666
							allEntries.importFocusedFile = nil -- 1667
							allEntries.importReveal = false -- 1668
						end -- 1665
						SameLine() -- 1669
						if Button(zh and '下载' or 'Download') then -- 1670
							ImGui.OpenPopup("project-download") -- 1670
						end -- 1670
						ImGui.BeginPopup("project-download", function() -- 1671
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1672
								emit("RepositoryImport", nil) -- 1673
							end -- 1672
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1674
								allClear() -- 1675
								return enterDemoEntry({ -- 1677
									entryName = "ResourceDownloader", -- 1677
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1678
								}) -- 1676
							end -- 1674
						end) -- 1671
					end -- 1660
					return Separator() -- 1679
				end) -- 1654
			end) -- 1653
		end -- 1652
		allEntries.anyEntryMatched = false -- 1681
		SetNextWindowPos(Vec2(0, 50)) -- 1682
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1683
		local scrollbarSize <const> = 25 -- 1685
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1686
		do -- 1687
			return PushStyleColor("WindowBg", transparant, function() -- 1688
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1689
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1690
						return PushStyleVar("Alpha", 1, function() -- 1691
							return Begin("Content", windowFlags, function() -- 1692
								local DemoViewWidth <const> = 220 -- 1693
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1694
								if filterText then -- 1695
									filterText = filterText:lower() -- 1695
								end -- 1695
								if App.platform == "Emscripten" then -- 1696
									Dora.globals.webProjects.draw(zh, themeColor) -- 1697
									allEntries.anyEntryMatched = true -- 1698
								end -- 1696
								if #gamesInDev > 0 then -- 1699
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1700
									Columns(columns, false) -- 1701
									local realViewWidth = GetColumnWidth() - 50 -- 1702
									for _index_0 = 1, #gamesInDev do -- 1703
										local game = gamesInDev[_index_0] -- 1703
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1704
										local displayName = getEntryTitle(game) -- 1712
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1713
											allEntries.anyEntryMatched = true -- 1714
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1715
											SameLine() -- 1716
											if allEntries.importFocusedFile == fileName then -- 1717
												PushStyleColor("Text", themeColor, function() -- 1718
													return TextWrapped(displayName) -- 1718
												end) -- 1718
											else -- 1720
												TextWrapped(displayName) -- 1720
											end -- 1717
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1721
												ImGui.SetScrollHereY(0.5) -- 1722
												allEntries.importReveal = false -- 1723
											end -- 1721
											if columns > 1 then -- 1724
												if bannerFile and bannerTex then -- 1725
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1726
													local displayWidth <const> = realViewWidth -- 1727
													texHeight = displayWidth * texHeight / texWidth -- 1728
													texWidth = displayWidth -- 1729
													Dummy(Vec2.zero) -- 1730
													SameLine() -- 1731
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1732
												end -- 1725
											else -- 1734
												if bannerFile and bannerTex then -- 1734
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1735
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1736
													local sizing = 0.8 -- 1737
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1738
													texWidth = displayWidth * sizing -- 1739
													if texWidth > 500 then -- 1740
														sizing = 0.6 -- 1741
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1742
														texWidth = displayWidth * sizing -- 1743
													end -- 1740
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1744
													Dummy(Vec2(padding, 0)) -- 1745
													SameLine() -- 1746
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1747
												end -- 1734
											end -- 1724
											if game.needsBuild then -- 1748
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1749
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1750
												enterDemoEntry(game) -- 1751
											end -- 1748
											if #tests == 0 and #examples == 0 then -- 1752
												allEntries.thinSep() -- 1753
											end -- 1752
											NextColumn() -- 1754
										end -- 1713
										local showSep = false -- 1755
										if #examples > 0 then -- 1756
											local showExample = false -- 1757
											for _index_1 = 1, #examples do -- 1758
												local _des_0 = examples[_index_1] -- 1758
												local entryName = _des_0.entryName -- 1758
												if allEntries.match(entryName) then -- 1759
													showExample = true -- 1759
													break -- 1759
												end -- 1759
											end -- 1758
											if showExample then -- 1760
												showSep = true -- 1761
												Columns(1, false) -- 1762
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1763
												SameLine() -- 1764
												local opened -- 1765
												if (filterText ~= nil) then -- 1765
													opened = showExample -- 1765
												else -- 1765
													opened = false -- 1765
												end -- 1765
												if game.exampleOpen == nil then -- 1766
													game.exampleOpen = opened -- 1766
												end -- 1766
												SetNextItemOpen(game.exampleOpen) -- 1767
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1768
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1769
														Columns(maxColumns, false) -- 1770
														for _index_1 = 1, #examples do -- 1771
															local example = examples[_index_1] -- 1771
															local entryName = example.entryName -- 1772
															if not allEntries.match(entryName) then -- 1773
																goto _continue_0 -- 1773
															end -- 1773
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1774
																if Button(entryName, Vec2(-1, 40)) then -- 1775
																	enterDemoEntry(example) -- 1776
																end -- 1775
																return NextColumn() -- 1777
															end) -- 1774
															opened = true -- 1778
															::_continue_0:: -- 1772
														end -- 1771
													end) -- 1769
												end) -- 1768
												game.exampleOpen = opened -- 1779
											end -- 1760
										end -- 1756
										if #tests > 0 then -- 1780
											local showTest = false -- 1781
											for _index_1 = 1, #tests do -- 1782
												local _des_0 = tests[_index_1] -- 1782
												local entryName = _des_0.entryName -- 1782
												if allEntries.match(entryName) then -- 1783
													showTest = true -- 1783
													break -- 1783
												end -- 1783
											end -- 1782
											if showTest then -- 1784
												showSep = true -- 1785
												Columns(1, false) -- 1786
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1787
												SameLine() -- 1788
												local opened -- 1789
												if (filterText ~= nil) then -- 1789
													opened = showTest -- 1789
												else -- 1789
													opened = false -- 1789
												end -- 1789
												if game.testOpen == nil then -- 1790
													game.testOpen = opened -- 1790
												end -- 1790
												SetNextItemOpen(game.testOpen) -- 1791
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1792
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1793
														Columns(maxColumns, false) -- 1794
														for _index_1 = 1, #tests do -- 1795
															local test = tests[_index_1] -- 1795
															local entryName = test.entryName -- 1796
															if not allEntries.match(entryName) then -- 1797
																goto _continue_0 -- 1797
															end -- 1797
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1798
																if Button(entryName, Vec2(-1, 40)) then -- 1799
																	enterDemoEntry(test) -- 1800
																end -- 1799
																return NextColumn() -- 1801
															end) -- 1798
															opened = true -- 1802
															::_continue_0:: -- 1796
														end -- 1795
													end) -- 1793
												end) -- 1792
												game.testOpen = opened -- 1803
											end -- 1784
										end -- 1780
										if showSep then -- 1804
											Columns(1, false) -- 1805
											allEntries.thinSep() -- 1806
											Columns(columns, false) -- 1807
										end -- 1804
									end -- 1703
								end -- 1699
								if #doraTools > 0 then -- 1808
									local showTool = false -- 1809
									for _index_0 = 1, #doraTools do -- 1810
										local tool = doraTools[_index_0] -- 1810
										local displayName = getEntryTitle(tool) -- 1811
										if allEntries.match(displayName) then -- 1812
											showTool = true -- 1812
											break -- 1812
										end -- 1812
									end -- 1810
									if not showTool then -- 1813
										goto endEntry -- 1813
									end -- 1813
									Columns(1, false) -- 1814
									TextColored(themeColor, "Dora SSR:") -- 1815
									SameLine() -- 1816
									Text(zh and "开发支持" or "Development Support") -- 1817
									Separator() -- 1818
									if #doraTools > 0 then -- 1819
										local opened -- 1820
										if (filterText ~= nil) then -- 1820
											opened = showTool -- 1820
										else -- 1820
											opened = false -- 1820
										end -- 1820
										SetNextItemOpen(toolOpen) -- 1821
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1822
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1823
												Columns(maxColumns, false) -- 1824
												for _index_0 = 1, #doraTools do -- 1825
													local tool = doraTools[_index_0] -- 1825
													local displayName = getEntryTitle(tool) -- 1826
													if not allEntries.match(displayName) then -- 1827
														goto _continue_0 -- 1827
													end -- 1827
													if Button(displayName, Vec2(-1, 40)) then -- 1828
														enterDemoEntry(tool) -- 1829
													end -- 1828
													NextColumn() -- 1830
													::_continue_0:: -- 1826
												end -- 1825
												Columns(1, false) -- 1831
												opened = true -- 1832
											end) -- 1823
										end) -- 1822
										toolOpen = opened -- 1833
									end -- 1819
								end -- 1808
								::endEntry:: -- 1834
								if not allEntries.anyEntryMatched then -- 1835
									SetNextWindowBgAlpha(0) -- 1836
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1837
									Begin("Entries Not Found", displayWindowFlags, function() -- 1838
										Separator() -- 1839
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1840
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1841
										return Separator() -- 1842
									end) -- 1838
								end -- 1835
								Columns(1, false) -- 1843
								Dummy(Vec2(100, 80)) -- 1844
								return ScrollWhenDraggingOnVoid() -- 1845
							end) -- 1692
						end) -- 1691
					end) -- 1690
				end) -- 1689
			end) -- 1688
		end -- 1687
	end) -- 1581
end -- 1568
if not (App.platform == "Emscripten") then -- 1850
	local sceneModuleCache = moduleCache -- 1851
	moduleCache = { } -- 1852
	webStatus = oldRequire("Script.Dev.WebServer") -- 1853
	moduleCache = sceneModuleCache -- 1854
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1855
		thread(function() -- 1856
			wait(function() -- 1857
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1857
			end) -- 1857
			if App.webIDEEnabled then -- 1858
				return emit("AppWebView", "/ide/show", true) -- 1858
			end -- 1858
		end) -- 1856
	end -- 1855
end -- 1850
local _anon_func_10 = function(saved) -- 1881
	local _val_0 = saved.kind -- 1881
	return "local" == _val_0 or "discover" == _val_0 -- 1881
end -- 1881
local _anon_func_11 = function(saved) -- 1885
	local _val_0 = saved.activeTab -- 1885
	return "local" == _val_0 or "discover" == _val_0 -- 1885
end -- 1885
local _anon_func_12 = function(webStatus) -- 2080
	if webStatus ~= nil then -- 2080
		return webStatus.url -- 2080
	end -- 2080
	return nil -- 2080
end -- 2080
startMobileUI = function() -- 1860
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1861
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1862
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1863
	local getMobileFeedResources -- 1864
	do -- 1864
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1864
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1864
	end -- 1864
	local loadCachedCatalog -- 1865
	do -- 1865
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1865
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1865
	end -- 1865
	local getResourceInstallPath, getInstalledCatalogResource -- 1866
	do -- 1866
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1866
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1866
	end -- 1866
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1867
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1868
	local feedOptions = nil -- 1869
	local mobileLaunchErrors = { } -- 1870
	local withMobileLaunchErrors -- 1871
	withMobileLaunchErrors = function(items) -- 1871
		for _index_0 = 1, #items do -- 1872
			local item = items[_index_0] -- 1872
			item.launchError = mobileLaunchErrors[item.id] -- 1873
		end -- 1872
		return items -- 1874
	end -- 1871
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1875
	local loadRememberedMobileFeedState -- 1876
	loadRememberedMobileFeedState = function() -- 1876
		local raw = rememberedMobileFeedData -- 1877
		if not (type(raw) == "string" and raw ~= "") then -- 1878
			return -- 1878
		end -- 1878
		local ok, saved = pcall(json.decode, raw) -- 1879
		if not (ok and type(saved) == "table") then -- 1880
			return -- 1880
		end -- 1880
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1881
			local state = { -- 1882
				activeTab = saved.kind -- 1882
			} -- 1882
			state[saved.kind] = saved -- 1883
			return state -- 1884
		end -- 1881
		local state = { -- 1885
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1885
		} -- 1885
		local _list_0 = { -- 1886
			"local", -- 1886
			"discover" -- 1886
		} -- 1886
		for _index_0 = 1, #_list_0 do -- 1886
			local kind = _list_0[_index_0] -- 1886
			local entry = saved[kind] -- 1887
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1888
				state[kind] = entry -- 1888
			end -- 1888
		end -- 1886
		return state -- 1889
	end -- 1876
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1890
		activeTab = "local" -- 1890
	} -- 1890
	local rememberMobileFeedEntry -- 1891
	rememberMobileFeedEntry = function(entry) -- 1891
		rememberedMobileFeedState.activeTab = entry.kind -- 1892
		rememberedMobileFeedState[entry.kind] = { -- 1894
			id = entry.id, -- 1894
			kind = entry.kind, -- 1895
			workDir = entry.workDir, -- 1896
			fileName = entry.fileName -- 1897
		} -- 1893
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1899
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1900
		local data = rememberedMobileFeedData -- 1901
		return thread(function() -- 1902
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1902
				{ -- 1902
					data -- 1902
				} -- 1902
			}) -- 1902
		end) -- 1902
	end -- 1891
	local restartMobileFeed -- 1903
	restartMobileFeed = function(entry) -- 1903
		if feedHost then -- 1904
			feedHost:removeFromParent(true) -- 1904
		end -- 1904
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1905
		local initialEntries = { } -- 1906
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1907
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1908
		feedOptions.initialEntries = initialEntries -- 1909
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1910
	end -- 1903
	local startMobilePlay -- 1911
	startMobilePlay = function(entry, resumeRemix) -- 1911
		if resumeRemix == nil then -- 1911
			resumeRemix = false -- 1911
		end -- 1911
		if HttpServer.wsConnectionCount > 0 then -- 1912
			return -- 1912
		end -- 1912
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1913
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1914
			if resumeRemix and remixHost and remixHost.parent then -- 1915
				remixHost.visible = true -- 1916
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1917
			else -- 1919
				restartMobileFeed(entry) -- 1919
			end -- 1915
			return -- 1920
		end -- 1913
		local originFeed = feedHost -- 1921
		local originRemix = resumeRemix and remixHost or nil -- 1922
		if originRemix then -- 1923
			originRemix.visible = false -- 1924
		else -- 1926
			if remixHost then -- 1926
				remixHost:removeFromParent(true) -- 1926
			end -- 1926
			remixHost = nil -- 1927
		end -- 1923
		mobileLaunchErrors[entry.id] = nil -- 1928
		entry.launchError = nil -- 1929
		local playActive = true -- 1930
		local playHost = nil -- 1931
		local restoreMobileFeed -- 1932
		restoreMobileFeed = function() -- 1932
			if not playActive then -- 1933
				return -- 1933
			end -- 1933
			playActive = false -- 1934
			if playHost and playHost.parent then -- 1936
				playHost:removeFromParent(true) -- 1936
			end -- 1936
			playHost = nil -- 1937
			if not isInEntry then -- 1938
				allClear() -- 1938
			end -- 1938
			isInEntry = true -- 1939
			currentEntry = nil -- 1940
			if originRemix and originRemix.parent and mobileMode then -- 1941
				originRemix.visible = true -- 1942
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1943
			else -- 1945
				return restartMobileFeed(entry) -- 1945
			end -- 1941
		end -- 1932
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1947
			onExit = function() -- 1947
				return restoreMobileFeed() -- 1947
			end, -- 1947
			onRuntimeError = function() -- 1948
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1949
				return restoreMobileFeed() -- 1950
			end -- 1948
		})) -- 1946
		return thread(function() -- 1952
			local launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1956
			local runId = allEntries.runId + 1 -- 1957
			local success, err = enterEntryAsync(launchEntry) -- 1958
			if not playActive then -- 1959
				return -- 1959
			end -- 1959
			if success and not err then -- 1960
				local transition = oldRequire("Script.Dev.RunTransition") -- 1961
				success, err = transition.waitForFrameAsync({ -- 1962
					getCurrentEntryStatus = getCurrentEntryStatus -- 1962
				}, runId) -- 1962
			end -- 1960
			if not playActive then -- 1963
				return -- 1963
			end -- 1963
			if success and not err then -- 1964
				if originFeed and originFeed.parent then -- 1965
					originFeed.visible = false -- 1965
				end -- 1965
				return -- 1966
			end -- 1964
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1967
			return restoreMobileFeed() -- 1968
		end) -- 1952
	end -- 1911
	feedOptions = { -- 1970
		takeReceivedFile = function() -- 1970
			if allEntries.pendingPackagePath then -- 1971
				local path = allEntries.pendingPackagePath -- 1972
				allEntries.pendingPackagePath = nil -- 1973
				return path -- 1974
			end -- 1971
			return App:takeReceivedFile() -- 1975
		end, -- 1970
		onSwitchMode = function() -- 1976
			if HttpServer.wsConnectionCount == 0 then -- 1976
				allEntries.mobileControl.pendingUIMode = false -- 1976
			end -- 1976
		end, -- 1976
		onShutdown = shutdownEngine, -- 1977
		deleteProject = function(entry) -- 1978
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1979
				return false -- 1979
			end -- 1979
			for _index_0 = 1, #gamesInDev do -- 1981
				local game = gamesInDev[_index_0] -- 1981
				local path = game.projectPath -- 1982
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1983
					goto _continue_0 -- 1983
				end -- 1983
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1984
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1985
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1986
					return false -- 1986
				end -- 1986
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1987
					return false -- 1987
				end -- 1987
				local trash = Path(Content.writablePath, ".trash") -- 1988
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1990
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 1991
					return false -- 1991
				end -- 1991
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1992
					return false -- 1992
				end -- 1992
				if Content:exist(target) then -- 1993
					return false -- 1993
				end -- 1993
				if not Content:move(path, target) then -- 1994
					return false -- 1994
				end -- 1994
				updateEntries() -- 1995
				do -- 1996
					return true -- 1996
				end -- 1996
				::_continue_0:: -- 1982
			end -- 1981
			return false -- 1997
		end, -- 1978
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1998
		getLocalEntries = function(importedProjectPath) -- 1999
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 2000
			feedOptions.dirtyProjectPath = nil -- 2001
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 2002
			local cached = loadCachedCatalog() -- 2003
			if cached.success and cached.snapshot then -- 2004
				for _index_0 = 1, #items do -- 2005
					local entry = items[_index_0] -- 2005
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2006
					if resource then -- 2007
						entry.resource = resource -- 2008
						entry.catalogCommit = cached.snapshot.commit -- 2009
					end -- 2007
				end -- 2005
			end -- 2004
			return items -- 2010
		end, -- 1999
		syncDiscover = function(onProgress, onDone, force) -- 2011
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2011
		end, -- 2011
		getDiscoverEntries = function() -- 2012
			local cached = loadCachedCatalog() -- 2013
			if not (cached.success and cached.snapshot) then -- 2014
				return { } -- 2014
			end -- 2014
			local items = { } -- 2015
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2016
			for _index_0 = 1, #_list_0 do -- 2016
				local resource = _list_0[_index_0] -- 2016
				local installed = lifecycle.isMobileResourceReady(resource) -- 2017
				local installPath = getResourceInstallPath(resource.id) -- 2018
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2019
				items[#items + 1] = { -- 2021
					id = resource.id, -- 2021
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2022
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2023
					kind = "discover", -- 2024
					bannerFile = resource.bannerPath, -- 2025
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2026
					sourceUrl = resource.versions[1].sources[1].url, -- 2027
					workDir = installed and installPath or nil, -- 2028
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2029
					installed = installed, -- 2030
					importOnly = importOnly, -- 2031
					resource = resource, -- 2032
					catalogCommit = cached.snapshot.commit, -- 2033
					launchError = mobileLaunchErrors[resource.id] -- 2034
				} -- 2020
			end -- 2016
			return items -- 2036
		end, -- 2012
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2037
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2038
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2039
			end), repairIncomplete, isCanceled) -- 2038
		end, -- 2037
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2041
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2042
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2043
			end), isCanceled) -- 2042
		end, -- 2041
		createProject = function(name, language) -- 2045
			local result = projectCreate.createMobileProject(name, language) -- 2046
			if not result.success then -- 2047
				return result -- 2047
			end -- 2047
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2048
			for _index_0 = 1, #_list_0 do -- 2048
				local entry = _list_0[_index_0] -- 2048
				if entry.workDir == result.workDir then -- 2049
					return { -- 2050
						success = true, -- 2050
						entry = entry -- 2050
					} -- 2050
				end -- 2049
			end -- 2048
			return { -- 2051
				success = false, -- 2051
				error = "created-project-not-found" -- 2051
			} -- 2051
		end, -- 2045
		onPlay = function(entry) -- 2052
			return startMobilePlay(entry) -- 2052
		end, -- 2052
		onRemix = function(entry, createProject) -- 2053
			if HttpServer.wsConnectionCount > 0 then -- 2054
				return -- 2054
			end -- 2054
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2055
			local originFeed = feedHost -- 2056
			feedHost.visible = false -- 2057
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2059
				entry = entry, -- 2059
				createProject = createProject, -- 2060
				onProjectChanged = function(current) -- 2061
					feedOptions.dirtyProjectPath = current.workDir -- 2061
				end, -- 2061
				onBack = function() -- 2062
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2063
						if entry.workDir then -- 2064
							originFeed:emit("RestoreFeedEntry", entry) -- 2064
						end -- 2064
						originFeed.visible = true -- 2065
					end -- 2063
				end, -- 2062
				onPlay = function(current) -- 2066
					return startMobilePlay(current, true) -- 2066
				end -- 2066
			})) -- 2058
		end -- 2053
	} -- 1969
	if not (App.platform == "Emscripten") then -- 2069
		feedOptions.onOpenWebIDE = function() -- 2070
			if HttpServer.wsConnectionCount > 0 then -- 2071
				return -- 2071
			end -- 2071
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2072
			return trackMobileHost(panel.startMobileWebIDE({ -- 2074
				getState = function() -- 2074
					local code = getAuthCode() -- 2075
					local now = os.time() -- 2076
					local pending = AuthSession.getPending() -- 2077
					if pending and now >= pending.expiresAt then -- 2078
						pending = nil -- 2078
					end -- 2078
					return { -- 2080
						url = _anon_func_12(webStatus), -- 2080
						pin = code, -- 2081
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2082
						pending = pending -- 2083
					} -- 2079
				end, -- 2074
				approve = AuthSession.approvePending -- 2085
			})) -- 2073
		end -- 2070
	end -- 2069
	return restartMobileFeed() -- 2087
end -- 1860
if mobileMode then -- 2089
	applyUIMode(true) -- 2089
end -- 2089
return _module_0 -- 1
