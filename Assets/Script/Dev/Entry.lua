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
local pcall <const> = pcall -- 11
local wait <const> = wait -- 11
local HttpServer <const> = HttpServer -- 11
local pairs <const> = pairs -- 11
local string <const> = string -- 11
local print <const> = print -- 11
local xml <const> = xml -- 11
local teal <const> = teal -- 11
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
local windowsExport = { -- 387
	busy = false -- 387
} -- 387
allEntries.exportWindowsGame = function(game, title) -- 388
	if windowsExport.busy then -- 389
		return -- 389
	end -- 389
	windowsExport.busy = true -- 390
	windowsExport.message = nil -- 391
	return App:openFileDialog(true, function(folder) -- 392
		if folder == "" then -- 393
			windowsExport.busy = false -- 394
			return -- 395
		end -- 393
		windowsExport.routine = thread(function() -- 396
			local canceled = false -- 397
			local success, result = pcall(function() -- 398
				local exportWindows = oldRequire("Script.Dev.NativeGameExport").exportWindows -- 399
				local template = { -- 401
					chooseSource = function(target, errorMessage) -- 401
						local state = { -- 402
							target = target, -- 402
							errorMessage = errorMessage, -- 402
							progress = 0 -- 402
						} -- 402
						windowsExport.template = state -- 403
						wait(function() -- 404
							return state.source or state.canceled or config.mobileFeed or HttpServer.wsConnectionCount > 0 -- 404
						end) -- 404
						canceled = not state.source -- 405
						return state.source -- 406
					end, -- 401
					onProgress = function(status) -- 407
						if status.progress >= 1 then -- 408
							windowsExport.template = nil -- 409
						else -- 410
							local state = windowsExport.template -- 410
							if state then -- 410
								state.progress = status.progress -- 411
							end -- 410
						end -- 408
					end -- 407
				} -- 400
				return exportWindows(game.projectPath, game.fileName, title, folder, template) -- 413
			end) -- 398
			windowsExport.busy = false -- 414
			windowsExport.routine = nil -- 415
			windowsExport.template = nil -- 416
			if success then -- 417
				windowsExport.message = (useChinese and "已导出 " or "Exported ") .. result -- 418
			elseif not canceled then -- 419
				windowsExport.message = (useChinese and "导出失败：" or "Export failed: ") .. tostring(result) -- 420
			end -- 417
		end) -- 396
	end) -- 392
end -- 388
local isToolEntry -- 422
isToolEntry = function(entry) -- 422
	do -- 423
		local _type_0 = type(entry) -- 423
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 423
		if _tab_0 then -- 423
			local categories -- 423
			do -- 423
				local _obj_0 = entry.repo -- 423
				local _type_1 = type(_obj_0) -- 423
				if "table" == _type_1 or "userdata" == _type_1 then -- 423
					categories = _obj_0.categories -- 423
				end -- 423
			end -- 423
			if categories ~= nil then -- 423
				for _index_0 = 1, #categories do -- 424
					local category = categories[_index_0] -- 424
					if "string" == type(category) and category:lower() == "tool" then -- 425
						return true -- 426
					end -- 425
				end -- 424
			end -- 423
		end -- 423
	end -- 423
	return false -- 422
end -- 422
local getEntryTitle -- 428
getEntryTitle = function(entry) -- 428
	local title -- 429
	do -- 429
		local repo = entry.repo -- 429
		if repo then -- 429
			if repo.title and "table" == type(repo.title) then -- 430
				if useChinese then -- 431
					title = repo.title.zh -- 431
				else -- 431
					title = repo.title.en -- 431
				end -- 431
			end -- 430
		end -- 429
	end -- 429
	if title ~= nil then -- 432
		return title -- 432
	else -- 432
		return entry.entryName -- 432
	end -- 432
end -- 428
allEntries.rebuildEntries = function() -- 434
	gamesInDev = { } -- 435
	do -- 436
		local _accum_0 = { } -- 436
		local _len_0 = 1 -- 436
		local _list_0 = allEntries.builtinTools -- 436
		for _index_0 = 1, #_list_0 do -- 436
			local tool = _list_0[_index_0] -- 436
			_accum_0[_len_0] = tool -- 436
			_len_0 = _len_0 + 1 -- 436
		end -- 436
		doraTools = _accum_0 -- 436
	end -- 436
	local _list_0 = allEntries.projectEntries -- 437
	for _index_0 = 1, #_list_0 do -- 437
		local entry = _list_0[_index_0] -- 437
		if isToolEntry(entry) then -- 438
			entry.kind = "tool" -- 439
			doraTools[#doraTools + 1] = entry -- 440
		else -- 442
			entry.kind = "game" -- 442
			gamesInDev[#gamesInDev + 1] = entry -- 443
		end -- 438
	end -- 437
	for i = #allEntries, 1, -1 do -- 444
		allEntries[i] = nil -- 445
	end -- 444
	for _index_0 = 1, #gamesInDev do -- 446
		local game = gamesInDev[_index_0] -- 446
		allEntries[#allEntries + 1] = game -- 447
		local examples, tests = game.examples, game.tests -- 448
		for _index_1 = 1, #examples do -- 449
			local example = examples[_index_1] -- 449
			allEntries[#allEntries + 1] = example -- 450
		end -- 449
		for _index_1 = 1, #tests do -- 451
			local test = tests[_index_1] -- 451
			allEntries[#allEntries + 1] = test -- 452
		end -- 451
	end -- 446
end -- 434
local updateEntries -- 454
updateEntries = function() -- 454
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 455
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 456
	local _list_0 = allEntries.builtinTools -- 457
	for _index_0 = 1, #_list_0 do -- 457
		local tool = _list_0[_index_0] -- 457
		tool.kind = "tool" -- 458
		tool.builtin = true -- 459
		if tool.entryName == "RepositoryImporter" then -- 460
			tool.repo = { -- 461
				title = { -- 461
					en = "Import repository", -- 461
					zh = "从仓库导入" -- 461
				} -- 461
			} -- 461
		end -- 460
	end -- 457
	return allEntries.rebuildEntries() -- 462
end -- 454
allEntries.refreshDirtyProjects = function() -- 464
	if not allEntries.hasDirty then -- 465
		return -- 465
	end -- 465
	local dirty = allEntries.dirty -- 466
	allEntries.dirty = { } -- 467
	allEntries.hasDirty = false -- 468
	for projectPath in pairs(dirty) do -- 469
		do -- 470
			local _accum_0 = { } -- 470
			local _len_0 = 1 -- 470
			local _list_0 = allEntries.projectEntries -- 470
			for _index_0 = 1, #_list_0 do -- 470
				local entry = _list_0[_index_0] -- 470
				if entry.projectPath ~= projectPath then -- 470
					_accum_0[_len_0] = entry -- 470
					_len_0 = _len_0 + 1 -- 470
				end -- 470
			end -- 470
			allEntries.projectEntries = _accum_0 -- 470
		end -- 470
		local parentPath = Path:getPath(projectPath) -- 471
		local dir = Path:getFilename(projectPath) -- 472
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 473
		for _index_0 = 1, #_list_0 do -- 473
			local entry = _list_0[_index_0] -- 473
			if entry.projectPath == projectPath then -- 474
				do -- 475
					local _obj_0 = allEntries.projectEntries -- 475
					_obj_0[#_obj_0 + 1] = entry -- 475
				end -- 475
				break -- 476
			end -- 474
		end -- 473
	end -- 469
	table.sort(allEntries.projectEntries, function(a, b) -- 477
		return a.entryName < b.entryName -- 477
	end) -- 477
	return allEntries.rebuildEntries() -- 478
end -- 464
updateEntries() -- 480
local getLaunchEntries -- 482
getLaunchEntries = function(refresh) -- 482
	if refresh == nil then -- 482
		refresh = false -- 482
	end -- 482
	if refresh then -- 483
		updateEntries() -- 483
	end -- 483
	local toInfo -- 484
	toInfo = function(entry, kind) -- 484
		local file = entry.fileName -- 485
		local asProj = not entry.builtin -- 486
		return { -- 488
			name = getEntryTitle(entry), -- 488
			file = file, -- 489
			kind = kind, -- 490
			asProj = asProj -- 491
		} -- 487
	end -- 484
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
end -- 482
_module_0["getLaunchEntries"] = getLaunchEntries -- 482
local _anon_func_2 = function(entry, useChinese) -- 512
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
			description = _anon_func_2(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 512
			fileName = entry.fileName, -- 513
			workDir = Path:getPath(entry.fileName), -- 514
			bannerFile = entry.bannerFile, -- 515
			needsBuild = entry.needsBuild, -- 516
			kind = "local" -- 517
		} -- 509
	end -- 508
	return items -- 519
end -- 497
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 497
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
		local fileName = _des_0.fileName -- 537
		local gamePath = Path:getPath(Path:getRelative(fileName, writablePath)) -- 538
		buildPaths[#buildPaths + 1] = { -- 540
			Path(writablePath, gamePath), -- 540
			Path(writablePath, ".build", gamePath), -- 541
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 542
			gamePath -- 543
		} -- 539
	end -- 537
	for _index_0 = 1, #buildPaths do -- 544
		local _des_0 = buildPaths[_index_0] -- 544
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 544
		if not Content:exist(inputPath) then -- 545
			goto _continue_0 -- 545
		end -- 545
		local _list_0 = getAllFiles(inputPath, { -- 547
			"lua" -- 547
		}) -- 547
		for _index_1 = 1, #_list_0 do -- 547
			local file = _list_0[_index_1] -- 547
			luaFiles[#luaFiles + 1] = { -- 549
				file, -- 549
				Path(inputPath, file), -- 550
				Path(outputPath, file), -- 551
				gamePath -- 552
			} -- 548
		end -- 547
		local _list_1 = getAllFiles(inputPath, { -- 554
			yueext -- 554
		}) -- 554
		for _index_1 = 1, #_list_1 do -- 554
			local file = _list_1[_index_1] -- 554
			yueFiles[#yueFiles + 1] = { -- 556
				file, -- 556
				Path(inputPath, file), -- 557
				Path(outputPath, Path:replaceExt(file, "lua")), -- 558
				searchPath, -- 559
				gamePath -- 560
			} -- 555
		end -- 554
		local _list_2 = getAllFiles(inputPath, { -- 562
			"xml" -- 562
		}) -- 562
		for _index_1 = 1, #_list_2 do -- 562
			local file = _list_2[_index_1] -- 562
			xmlFiles[#xmlFiles + 1] = { -- 564
				file, -- 564
				Path(inputPath, file), -- 565
				Path(outputPath, Path:replaceExt(file, "lua")), -- 566
				gamePath -- 567
			} -- 563
		end -- 562
		local _list_3 = getAllFiles(inputPath, { -- 569
			"tl" -- 569
		}) -- 569
		for _index_1 = 1, #_list_3 do -- 569
			local file = _list_3[_index_1] -- 569
			if not file:match(".*%.d%.tl$") then -- 570
				tlFiles[#tlFiles + 1] = { -- 572
					file, -- 572
					Path(inputPath, file), -- 573
					Path(outputPath, Path:replaceExt(file, "lua")), -- 574
					searchPath, -- 575
					gamePath -- 576
				} -- 571
			end -- 570
		end -- 569
		::_continue_0:: -- 545
	end -- 544
	local paths -- 578
	do -- 578
		local _tbl_0 = { } -- 578
		local _list_0 = { -- 579
			luaFiles, -- 579
			yueFiles, -- 579
			xmlFiles, -- 579
			tlFiles -- 579
		} -- 579
		for _index_0 = 1, #_list_0 do -- 579
			local files = _list_0[_index_0] -- 579
			for _index_1 = 1, #files do -- 580
				local file = files[_index_1] -- 580
				_tbl_0[Path:getPath(file[3])] = true -- 578
			end -- 578
		end -- 578
		paths = _tbl_0 -- 578
	end -- 578
	for path in pairs(paths) do -- 582
		Content:mkdir(path) -- 582
	end -- 582
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 584
	local fileCount = 0 -- 585
	local errors = { } -- 586
	for _index_0 = 1, #yueFiles do -- 587
		local _des_0 = yueFiles[_index_0] -- 587
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 587
		local filename -- 588
		if gamePath then -- 588
			filename = Path(gamePath, file) -- 588
		else -- 588
			filename = file -- 588
		end -- 588
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 589
			if not codes then -- 590
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 591
				return -- 592
			end -- 590
			local success, result = LintYueGlobals(codes, globals) -- 593
			local yueCodes -- 594
			if not success then -- 595
				yueCodes = Content:load(input) -- 596
				if yueCodes then -- 596
					local CheckTIC80Code -- 597
					do -- 597
						local _obj_0 = require("Utils") -- 597
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 597
					end -- 597
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 598
					if isTIC80 then -- 599
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 600
					end -- 599
				end -- 596
			end -- 595
			if success then -- 601
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 602
			else -- 604
				if yueCodes then -- 604
					local globalErrors = { } -- 605
					for _index_1 = 1, #result do -- 606
						local _des_1 = result[_index_1] -- 606
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 606
						local countLine = 1 -- 607
						local code = "" -- 608
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 609
							if countLine == line then -- 610
								code = lineCode -- 611
								break -- 612
							end -- 610
							countLine = countLine + 1 -- 613
						end -- 609
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 614
					end -- 606
					if #globalErrors > 0 then -- 615
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 615
					end -- 615
				else -- 617
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 617
				end -- 604
				if #errors == 0 then -- 618
					return codes -- 618
				end -- 618
			end -- 601
		end, function(success) -- 589
			if success then -- 619
				print("Yue compiled: " .. tostring(filename)) -- 619
			end -- 619
			fileCount = fileCount + 1 -- 620
		end) -- 589
	end -- 587
	thread(function() -- 622
		for _index_0 = 1, #xmlFiles do -- 623
			local _des_0 = xmlFiles[_index_0] -- 623
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 623
			local filename -- 624
			if gamePath then -- 624
				filename = Path(gamePath, file) -- 624
			else -- 624
				filename = file -- 624
			end -- 624
			local sourceCodes = Content:loadAsync(input) -- 625
			local codes, err = xml.tolua(sourceCodes) -- 626
			if not codes then -- 627
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 628
			else -- 630
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 630
				print("Xml compiled: " .. tostring(filename)) -- 631
			end -- 627
			fileCount = fileCount + 1 -- 632
		end -- 623
	end) -- 622
	thread(function() -- 634
		for _index_0 = 1, #tlFiles do -- 635
			local _des_0 = tlFiles[_index_0] -- 635
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 635
			local filename -- 636
			if gamePath then -- 636
				filename = Path(gamePath, file) -- 636
			else -- 636
				filename = file -- 636
			end -- 636
			local sourceCodes = Content:loadAsync(input) -- 637
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 638
			if not codes then -- 639
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 640
			else -- 642
				Content:saveAsync(output, codes) -- 642
				print("Teal compiled: " .. tostring(filename)) -- 643
			end -- 639
			fileCount = fileCount + 1 -- 644
		end -- 635
	end) -- 634
	return thread(function() -- 646
		wait(function() -- 647
			return fileCount == totalFiles -- 647
		end) -- 647
		if minify then -- 648
			local _list_0 = { -- 649
				yueFiles, -- 649
				xmlFiles, -- 649
				tlFiles -- 649
			} -- 649
			for _index_0 = 1, #_list_0 do -- 649
				local files = _list_0[_index_0] -- 649
				for _index_1 = 1, #files do -- 649
					local file = files[_index_1] -- 649
					local output = Path:replaceExt(file[3], "lua") -- 650
					luaFiles[#luaFiles + 1] = { -- 652
						Path:replaceExt(file[1], "lua"), -- 652
						output, -- 653
						output -- 654
					} -- 651
				end -- 649
			end -- 649
			local FormatMini -- 656
			do -- 656
				local _obj_0 = require("luaminify") -- 656
				FormatMini = _obj_0.FormatMini -- 656
			end -- 656
			for _index_0 = 1, #luaFiles do -- 657
				local _des_0 = luaFiles[_index_0] -- 657
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 657
				if Content:exist(input) then -- 658
					local sourceCodes = Content:loadAsync(input) -- 659
					local res, err = FormatMini(sourceCodes) -- 660
					if res then -- 661
						Content:saveAsync(output, res) -- 662
						print("Minify: " .. tostring(file)) -- 663
					else -- 665
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 665
					end -- 661
				else -- 667
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 667
				end -- 658
			end -- 657
			package.loaded["luaminify.FormatMini"] = nil -- 668
			package.loaded["luaminify.ParseLua"] = nil -- 669
			package.loaded["luaminify.Scope"] = nil -- 670
			package.loaded["luaminify.Util"] = nil -- 671
		end -- 648
		local errorMessage = table.concat(errors, "\n") -- 672
		if errorMessage ~= "" then -- 673
			print(errorMessage) -- 673
		end -- 673
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 674
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 675
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 676
		Content:clearPathCache() -- 677
		teal.clear() -- 678
		yue.clear() -- 679
		building = false -- 680
	end) -- 646
end -- 521
local doClean -- 682
doClean = function() -- 682
	if building then -- 683
		return -- 683
	end -- 683
	local writablePath = Content.writablePath -- 684
	local targetDir = Path(writablePath, ".build") -- 685
	Content:clearPathCache() -- 686
	if Content:remove(targetDir) then -- 687
		return print("Cleaned: " .. tostring(targetDir)) -- 688
	end -- 687
end -- 682
local screenScale = 2.0 -- 690
local scaleContent = false -- 691
local isInEntry = true -- 692
local currentEntry = nil -- 693
local footerWindow = nil -- 695
local entryWindow = nil -- 696
local testingThread = nil -- 697
local mobileMode = config.mobileFeed -- 698
allEntries.mobileControl = { } -- 699
local feedHost = nil -- 700
local remixHost = nil -- 701
local startMobileUI = nil -- 702
allEntries.mobileControl.webControlled = false -- 703
allEntries.mobileControl.mobileHosts = { } -- 704
allEntries.mobileControl.suspendedMobileHosts = { } -- 705
local trackMobileHost -- 707
trackMobileHost = function(host) -- 707
	do -- 708
		local _accum_0 = { } -- 708
		local _len_0 = 1 -- 708
		local _list_0 = allEntries.mobileControl.mobileHosts -- 708
		for _index_0 = 1, #_list_0 do -- 708
			local item = _list_0[_index_0] -- 708
			if item.parent then -- 708
				_accum_0[_len_0] = item -- 708
				_len_0 = _len_0 + 1 -- 708
			end -- 708
		end -- 708
		allEntries.mobileControl.mobileHosts = _accum_0 -- 708
	end -- 708
	do -- 709
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 709
		_obj_0[#_obj_0 + 1] = host -- 709
	end -- 709
	return host -- 710
end -- 707
local clearMobileUI -- 712
clearMobileUI = function() -- 712
	local _list_0 = allEntries.mobileControl.mobileHosts -- 713
	for _index_0 = 1, #_list_0 do -- 713
		local host = _list_0[_index_0] -- 713
		if host.parent then -- 714
			host:removeFromParent(true) -- 714
		end -- 714
	end -- 713
	allEntries.mobileControl.mobileHosts = { } -- 715
	allEntries.mobileControl.suspendedMobileHosts = { } -- 716
	feedHost = nil -- 717
	remixHost = nil -- 718
end -- 712
local syncWebIDEControl -- 720
syncWebIDEControl = function() -- 720
	local connected = HttpServer.wsConnectionCount > 0 -- 721
	if connected then -- 722
		allEntries.mobileControl.pendingUIMode = nil -- 723
		local _list_0 = allEntries.mobileControl.mobileHosts -- 724
		for _index_0 = 1, #_list_0 do -- 724
			local host = _list_0[_index_0] -- 724
			if not host.parent then -- 725
				goto _continue_0 -- 725
			end -- 725
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 726
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 727
				host:emit("SuspendLocalUI") -- 728
			end -- 726
			host.visible = false -- 729
			::_continue_0:: -- 725
		end -- 724
	elseif allEntries.mobileControl.webControlled then -- 730
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 731
			if host.parent then -- 732
				host.visible = visible -- 733
				host:emit("ResumeLocalUI") -- 734
			end -- 732
		end -- 731
		allEntries.mobileControl.suspendedMobileHosts = { } -- 735
	end -- 722
	allEntries.mobileControl.webControlled = connected -- 736
	return connected -- 737
end -- 720
local getUIMode -- 739
getUIMode = function() -- 739
	return mobileMode and "mobile" or "traditional" -- 739
end -- 739
_module_0["getUIMode"] = getUIMode -- 739
local setUIMode -- 740
setUIMode = function(mode) -- 740
	if not (("mobile" == mode or "traditional" == mode)) then -- 741
		return false -- 741
	end -- 741
	if HttpServer.wsConnectionCount > 0 then -- 742
		return false -- 742
	end -- 742
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 743
		return false -- 743
	end -- 743
	local wantsMobile = mode == "mobile" -- 744
	if wantsMobile == mobileMode then -- 745
		return true -- 745
	end -- 745
	if mobileMode then -- 746
		if not (feedHost and feedHost.visible) then -- 747
			return false -- 747
		end -- 747
		feedHost:emit("SwitchUIMode") -- 749
		return allEntries.mobileControl.pendingUIMode == false -- 750
	end -- 746
	allEntries.mobileControl.pendingUIMode = true -- 751
	return true -- 752
end -- 740
_module_0["setUIMode"] = setUIMode -- 740
local applyUIMode -- 754
applyUIMode = function(enabled) -- 754
	if HttpServer.wsConnectionCount > 0 then -- 756
		return false -- 756
	end -- 756
	if enabled then -- 757
		local ok, err = pcall(startMobileUI) -- 758
		if not ok then -- 759
			if feedHost then -- 760
				feedHost:removeFromParent(true) -- 760
			end -- 760
			feedHost = nil -- 761
			mobileMode = false -- 762
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 763
			return false -- 764
		end -- 759
	else -- 766
		clearMobileUI() -- 766
		updateEntries() -- 767
	end -- 757
	mobileMode = enabled -- 768
	config.mobileFeed = enabled -- 769
	return true -- 770
end -- 754
local setupEventHandlers = nil -- 772
local enterEntryAsync = nil -- 773
local allClear -- 775
allClear = function() -- 775
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 777
		clearMobileUI() -- 777
	end -- 777
	local systemNodes = { } -- 780
	local preserveSystemNode -- 781
	preserveSystemNode = function(node) -- 781
		if systemNodes[node] then -- 782
			return -- 782
		end -- 782
		systemNodes[node] = true -- 783
		do -- 784
			local clip = tolua.cast(node, "ClipNode") -- 784
			if clip then -- 784
				if clip.stencil then -- 785
					preserveSystemNode(clip.stencil) -- 785
				end -- 785
			end -- 784
		end -- 784
		return node:eachChild(function(child) -- 786
			preserveSystemNode(child) -- 787
			return false -- 788
		end) -- 786
	end -- 781
	for _index_0 = 1, #Routine do -- 789
		local routine = Routine[_index_0] -- 789
		if footerWindow == routine or entryWindow == routine or testingThread == routine or windowsExport.routine == routine then -- 791
			goto _continue_0 -- 792
		else -- 794
			Routine:remove(routine) -- 794
		end -- 790
		::_continue_0:: -- 790
	end -- 789
	for _index_0 = 1, #moduleCache do -- 795
		local module = moduleCache[_index_0] -- 795
		package.loaded[module] = nil -- 796
	end -- 795
	moduleCache = { } -- 797
	Director:cleanup() -- 798
	Entity:clear() -- 799
	Platformer.Data:clear() -- 800
	Platformer.UnitAction:clear() -- 801
	Audio:stopAll(0.2) -- 802
	Struct:clear() -- 803
	View.nearPlaneDistance = 0.1 -- 806
	View.farPlaneDistance = 10000 -- 807
	View.fieldOfView = 45 -- 808
	View.postEffect = nil -- 809
	View.scale = scaleContent and screenScale or 1 -- 810
	Director.clearColor = Color(0xff1a1a1a) -- 811
	teal.clear() -- 812
	yue.clear() -- 813
	preserveSystemNode(Director.systemUI) -- 816
	for _, item in pairs(ubox()) do -- 817
		local node = tolua.cast(item, "Node") -- 818
		if node then -- 818
			if not systemNodes[node] then -- 819
				node:cleanup() -- 819
			end -- 819
		end -- 818
	end -- 817
	collectgarbage() -- 820
	collectgarbage() -- 821
	Wasm:clear() -- 822
	thread(function() -- 823
		sleep() -- 824
		return Cache:removeUnused() -- 825
	end) -- 823
	setupEventHandlers() -- 826
	Content.searchPaths = searchPaths -- 827
	App.idled = true -- 828
end -- 775
_module_0["allClear"] = allClear -- 775
local clearTempFiles -- 830
clearTempFiles = function() -- 830
	local writablePath = Content.writablePath -- 831
	local uploadPath = Path(writablePath, ".upload") -- 832
	if Content:exist(uploadPath) then -- 833
		local _list_0 = Content:getDirs(uploadPath) -- 835
		for _index_0 = 1, #_list_0 do -- 835
			local dir = _list_0[_index_0] -- 835
			if dir ~= "resume" then -- 836
				Content:remove(Path(uploadPath, dir)) -- 836
			end -- 836
		end -- 835
		local _list_1 = Content:getFiles(uploadPath) -- 837
		for _index_0 = 1, #_list_1 do -- 837
			local file = _list_1[_index_0] -- 837
			Content:remove(Path(uploadPath, file)) -- 838
		end -- 837
	end -- 833
	if Content:exist(Path(writablePath, ".download")) then -- 839
		return Content:remove(Path(writablePath, ".download")) -- 839
	end -- 839
end -- 830
local waitForWebStart = true -- 841
thread(function() -- 842
	sleep(2) -- 843
	waitForWebStart = false -- 844
end) -- 842
local reloadDevEntry -- 846
reloadDevEntry = function() -- 846
	return thread(function() -- 846
		waitForWebStart = true -- 847
		doClean() -- 848
		allClear() -- 849
		_G.require = oldRequire -- 850
		Dora.require = oldRequire -- 851
		package.loaded["Script.Dev.Entry"] = nil -- 852
		package.loaded["Script.Dev.WebServer"] = nil -- 853
		return Director.systemScheduler:schedule(function() -- 854
			Routine:clear() -- 855
			oldRequire("Script.Dev.Entry") -- 856
			return true -- 857
		end) -- 854
	end) -- 846
end -- 846
local setWorkspace -- 859
setWorkspace = function(path) -- 859
	clearTempFiles() -- 860
	Content.writablePath = path -- 861
	config.writablePath = Content.writablePath -- 862
	return thread(function() -- 863
		sleep() -- 864
		return reloadDevEntry() -- 865
	end) -- 863
end -- 859
_module_0["setWorkspace"] = setWorkspace -- 859
local quit = false -- 867
local activeSearchId = 0 -- 869
local handleSearchFiles -- 871
handleSearchFiles = function(payload) -- 871
	if not payload then -- 872
		return -- 872
	end -- 872
	local id = payload.id -- 873
	if id == nil then -- 874
		return -- 874
	end -- 874
	activeSearchId = id -- 875
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 876
	if path == nil then -- 877
		path = "" -- 877
	end -- 877
	if exts == nil then -- 878
		exts = { } -- 878
	end -- 878
	if globs == nil then -- 879
		globs = { } -- 879
	end -- 879
	if extensionLevels == nil then -- 880
		extensionLevels = { } -- 880
	end -- 880
	if pattern == nil then -- 881
		pattern = "" -- 881
	end -- 881
	if pattern == "" then -- 883
		return -- 883
	end -- 883
	local useRegex = payload.useRegex == true -- 884
	local caseSensitive = payload.caseSensitive == true -- 885
	local includeContent = payload.includeContent ~= false -- 886
	local contentWindow = payload.contentWindow or 0 -- 887
	return Director.systemScheduler:schedule(once(function() -- 888
		local stopped = false -- 889
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 890
			if activeSearchId ~= id then -- 891
				stopped = true -- 892
				return true -- 893
			end -- 891
			emit("AppWS", "Send", json.encode({ -- 895
				name = "SearchFilesResult", -- 895
				id = id, -- 895
				result = result -- 895
			})) -- 894
			return false -- 897
		end) -- 890
		return emit("AppWS", "Send", json.encode({ -- 899
			name = "SearchFilesDone", -- 899
			id = id, -- 899
			stopped = stopped -- 899
		})) -- 898
	end)) -- 888
end -- 871
local stop -- 902
stop = function() -- 902
	if isInEntry then -- 903
		return false -- 903
	end -- 903
	allClear() -- 904
	isInEntry = true -- 905
	currentEntry = nil -- 906
	return true -- 907
end -- 902
_module_0["stop"] = stop -- 902
local getCurrentEntryStatus -- 909
getCurrentEntryStatus = function() -- 909
	local entry = currentEntry -- 910
	if not (entry and not isInEntry) then -- 911
		return { -- 911
			success = true, -- 911
			running = false, -- 911
			runId = allEntries.runId -- 911
		} -- 911
	end -- 911
	local status = { -- 913
		success = true, -- 913
		running = true, -- 914
		kind = entry.runKind or "file", -- 915
		runId = allEntries.runId, -- 916
		entryName = entry.entryName, -- 917
		fileName = entry.fileName -- 918
	} -- 912
	if entry.workDir then -- 919
		status.workDir = entry.workDir -- 919
	end -- 919
	if entry.projectRoot then -- 920
		status.projectRoot = entry.projectRoot -- 920
	end -- 920
	return status -- 921
end -- 909
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 909
local _anon_func_3 = function(_with_0) -- 945
	local _val_0 = App.platform -- 945
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 945
end -- 945
local _anon_func_4 = function(_with_0) -- 979
	local _val_0 = App.platform -- 979
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 979
end -- 979
setupEventHandlers = function() -- 923
	local _with_0 = Director.postNode -- 924
	if App.platform == "Windows" then -- 925
		_with_0:gslot("AppURLHandlerState", function(state) -- 926
			allEntries.urlHandlerState = state -- 927
			if state == "missing" then -- 928
				return emit("AppURLHandler", "register") -- 928
			end -- 928
		end) -- 926
		emit("AppURLHandler", "query") -- 929
	end -- 925
	_with_0:onAppEvent(function(eventType) -- 930
		if "Quit" == eventType then -- 931
			quit = true -- 932
			allClear() -- 933
			return clearTempFiles() -- 934
		elseif "Shutdown" == eventType then -- 935
			return stop() -- 936
		end -- 930
	end) -- 930
	_with_0:onAppChange(function(settingName) -- 937
		if "Theme" == settingName then -- 938
			config.themeColor = App.themeColor:toARGB() -- 939
		elseif "Locale" == settingName then -- 940
			config.locale = App.locale -- 941
			updateLocale() -- 942
			return teal.clear(true) -- 943
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 944
			if _anon_func_3(_with_0) then -- 945
				if "FullScreen" == settingName then -- 947
					config.fullScreen = App.fullScreen -- 947
				elseif "Position" == settingName then -- 948
					local _obj_0 = App.winPosition -- 948
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 948
				elseif "Size" == settingName then -- 949
					local width, height -- 950
					do -- 950
						local _obj_0 = App.winSize -- 950
						width, height = _obj_0.width, _obj_0.height -- 950
					end -- 950
					config.winWidth = width -- 951
					config.winHeight = height -- 952
				end -- 946
			end -- 945
		end -- 937
	end) -- 937
	_with_0:onAppWS(function(event) -- 953
		if event.type == "Close" then -- 954
			if HttpServer.wsConnectionCount == 0 then -- 955
				updateEntries() -- 956
			end -- 955
			return -- 957
		end -- 954
		if not (event.type == "Receive") then -- 958
			return -- 958
		end -- 958
		local data = json.decode(event.msg) -- 959
		if not data then -- 960
			return -- 960
		end -- 960
		local _exp_0 = data.name -- 961
		if "SearchFiles" == _exp_0 then -- 962
			return handleSearchFiles(data) -- 963
		elseif "SearchFilesStop" == _exp_0 then -- 964
			if data.id == nil or data.id == activeSearchId then -- 965
				activeSearchId = 0 -- 966
			end -- 965
		end -- 961
	end) -- 953
	_with_0:slot("UpdateEntries", function() -- 967
		return updateEntries() -- 967
	end) -- 967
	_with_0:gslot("RepositoryImport", function(repository) -- 968
		return Director.systemScheduler:schedule(once(function() -- 969
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 970
				local importIDE = oldRequire("Dev.ImportIDE") -- 971
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 972
			end -- 970
			if mobileMode then -- 975
				clearMobileUI() -- 975
			end -- 975
			allClear() -- 976
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 979
				emit("AppWebView", "/ide/hide", false) -- 979
			end -- 979
			return enterEntryAsync({ -- 981
				entryName = "RepositoryImporter", -- 981
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 982
				runKind = "tool", -- 983
				argument = repository -- 984
			}) -- 980
		end)) -- 969
	end) -- 968
	_with_0:gslot("RepositoryImported", function() -- 986
		return updateEntries() -- 986
	end) -- 986
	_with_0:gslot("RepositoryImportDone", function() -- 987
		return Director.systemScheduler:schedule(once(function() -- 988
			stop() -- 989
			if allEntries.importRestoreIDE then -- 990
				allEntries.importRestoreIDE = false -- 991
				return emit("AppWebView", "/ide/show", true) -- 992
			end -- 990
		end)) -- 988
	end) -- 987
	_with_0:gslot("RepositoryImportReveal", function(file) -- 993
		return Director.systemScheduler:schedule(once(function() -- 994
			stop() -- 995
			updateEntries() -- 996
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 997
			allEntries.importReveal = true -- 998
		end)) -- 994
	end) -- 993
	return _with_0 -- 924
end -- 923
setupEventHandlers() -- 1001
clearTempFiles() -- 1002
local downloadFile -- 1004
downloadFile = function(url, target) -- 1004
	return Director.systemScheduler:schedule(once(function() -- 1004
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1005
			if quit then -- 1006
				return true -- 1006
			end -- 1006
			emit("AppWS", "Send", json.encode({ -- 1008
				name = "Download", -- 1008
				url = url, -- 1008
				status = "downloading", -- 1008
				progress = current / total -- 1009
			})) -- 1007
			return false -- 1005
		end) -- 1005
		return emit("AppWS", "Send", json.encode(success and { -- 1012
			name = "Download", -- 1012
			url = url, -- 1012
			status = "completed", -- 1012
			progress = 1.0 -- 1013
		} or { -- 1015
			name = "Download", -- 1015
			url = url, -- 1015
			status = "failed", -- 1015
			progress = 0.0 -- 1016
		})) -- 1011
	end)) -- 1004
end -- 1004
_module_0["downloadFile"] = downloadFile -- 1004
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1030
	if workDir == nil then -- 1030
		workDir = Path:getPath(file) -- 1030
	end -- 1030
	local _list_0 = GetProjectSearchPaths(workDir) -- 1031
	for _index_0 = 1, #_list_0 do -- 1031
		local directory = _list_0[_index_0] -- 1031
		Content:insertSearchPath(1, directory) -- 1032
	end -- 1031
	local result = require(file) -- 1033
	if "function" == type(result) then -- 1034
		result(entry.argument) -- 1034
	end -- 1034
	return nil -- 1035
end -- 1030
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1064
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1064
	label.alignment = "Left" -- 1065
	label.textWidth = width - fontSize -- 1066
	label.text = err -- 1067
	return label -- 1064
end -- 1064
enterEntryAsync = function(entry) -- 1019
	allEntries.runId = allEntries.runId + 1 -- 1020
	local launchRunId = allEntries.runId -- 1021
	isInEntry = false -- 1022
	App.idled = false -- 1023
	emit(Profiler.EventName, "ClearLoader") -- 1024
	currentEntry = entry -- 1025
	local file, workDir = entry.fileName, entry.workDir -- 1026
	sleep() -- 1027
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1028
		return false, "superseded" -- 1028
	end -- 1028
	return xpcall(_anon_func_5, function(msg) -- 1035
		local err = debug.traceback(msg) -- 1037
		Log("Error", err) -- 1038
		allClear() -- 1039
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1040
		local viewWidth, viewHeight -- 1041
		do -- 1041
			local _obj_0 = View.size -- 1041
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1041
		end -- 1041
		local width, height = viewWidth - 20, viewHeight - 20 -- 1042
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1043
		Director.ui:addChild((function() -- 1044
			local root = AlignNode() -- 1044
			do -- 1045
				local _obj_0 = App.bufferSize -- 1045
				width, height = _obj_0.width, _obj_0.height -- 1045
			end -- 1045
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1046
			root:onAppChange(function(settingName) -- 1047
				if settingName == "Size" then -- 1047
					do -- 1048
						local _obj_0 = App.bufferSize -- 1048
						width, height = _obj_0.width, _obj_0.height -- 1048
					end -- 1048
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1049
				end -- 1047
			end) -- 1047
			root:addChild((function() -- 1050
				local _with_0 = ScrollArea({ -- 1051
					width = width, -- 1051
					height = height, -- 1052
					paddingX = 0, -- 1053
					paddingY = 50, -- 1054
					viewWidth = height, -- 1055
					viewHeight = height -- 1056
				}) -- 1050
				root:onAlignLayout(function(w, h) -- 1058
					_with_0.position = Vec2(w / 2, h / 2) -- 1059
					w = w - 20 -- 1060
					h = h - 20 -- 1061
					_with_0.view.children.first.textWidth = w - fontSize -- 1062
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1063
				end) -- 1058
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1064
				return _with_0 -- 1050
			end)()) -- 1050
			return root -- 1044
		end)()) -- 1044
		return err -- 1068
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1029
end -- 1019
_module_0["enterEntryAsync"] = enterEntryAsync -- 1019
local enterDemoEntry -- 1070
enterDemoEntry = function(entry) -- 1070
	return thread(function() -- 1070
		return enterEntryAsync(entry) -- 1070
	end) -- 1070
end -- 1070
local reloadCurrentEntry -- 1072
reloadCurrentEntry = function() -- 1072
	if currentEntry then -- 1073
		allClear() -- 1074
		return enterDemoEntry(currentEntry) -- 1075
	end -- 1073
end -- 1072
Director.clearColor = Color(0xff1a1a1a) -- 1077
local descColor = Color(0xffa1a1a1) -- 1078
local extraOperations -- 1081
do -- 1081
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1082
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1083
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1084
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1085
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1086
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1087
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1088
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1089
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1090
	local ossLicenses = nil -- 1091
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1092
	local failedSetFolder = false -- 1093
	local statusFlags = { -- 1094
		"NoResize", -- 1094
		"NoMove", -- 1094
		"NoCollapse", -- 1094
		"AlwaysAutoResize", -- 1094
		"NoSavedSettings" -- 1094
	} -- 1094
	extraOperations = function() -- 1101
		local zh = useChinese -- 1102
		if isDesktop then -- 1103
			local alwaysOnTop = config.alwaysOnTop -- 1104
			do -- 1105
				local changed -- 1105
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1105
				if changed then -- 1105
					App.alwaysOnTop = alwaysOnTop -- 1106
					config.alwaysOnTop = alwaysOnTop -- 1107
				end -- 1105
			end -- 1105
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1108
			do -- 1109
				local changed -- 1109
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1109
				if changed then -- 1109
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1110
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1111
				end -- 1109
			end -- 1109
			SameLine() -- 1112
			TextColored(descColor, "(?)") -- 1113
			if IsItemHovered() then -- 1114
				BeginTooltip(function() -- 1115
					return PushTextWrapPos(360, function() -- 1116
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1117
					end) -- 1116
				end) -- 1115
			end -- 1114
		end -- 1103
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1132
		do -- 1136
			local changed -- 1136
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1136
			if changed then -- 1136
				config.showPreview = showPreview -- 1137
				updateEntries() -- 1138
				if not showPreview then -- 1139
					thread(function() -- 1140
						collectgarbage() -- 1141
						return Cache:removeUnused("Texture") -- 1142
					end) -- 1140
				end -- 1139
			end -- 1136
		end -- 1136
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1143
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1144
			if changed then -- 1144
				config.webIDEEnabled = webIDEEnabled -- 1145
				App.webIDEEnabled = webIDEEnabled -- 1146
			end -- 1144
		end -- 1143
		do -- 1147
			local themeColor = App.themeColor -- 1148
			local writablePath = config.writablePath -- 1149
			SeparatorText(zh and "工作目录" or "Workspace") -- 1150
			PushTextWrapPos(400, function() -- 1151
				return TextColored(themeColor, writablePath) -- 1152
			end) -- 1151
			if not isDesktop then -- 1153
				goto skipSetting -- 1153
			end -- 1153
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1154
			if Button(zh and "改变目录" or "Set Folder") then -- 1155
				App:openFileDialog(true, function(path) -- 1156
					if path == "" then -- 1157
						return -- 1157
					end -- 1157
					local relPath = Path:getRelative(Content.assetPath, path) -- 1158
					if "" == relPath or ".." == relPath:sub(1, 2) then -- 1159
						return setWorkspace(path) -- 1160
					else -- 1162
						failedSetFolder = true -- 1162
					end -- 1159
				end) -- 1156
			end -- 1155
			if failedSetFolder then -- 1163
				failedSetFolder = false -- 1164
				OpenPopup(popupName) -- 1165
			end -- 1163
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1166
			BeginPopupModal(popupName, statusFlags, function() -- 1167
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1168
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1169
					return CloseCurrentPopup() -- 1170
				end -- 1169
			end) -- 1167
			SameLine() -- 1171
			if Button(zh and "使用默认" or "Use Default") then -- 1172
				setWorkspace(Content.appPath) -- 1173
			end -- 1172
			Separator() -- 1174
			::skipSetting:: -- 1175
		end -- 1147
		renderAgentStorage(zh) -- 1176
		if isOSSLicenseExist then -- 1177
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1178
				if not ossLicenses then -- 1179
					local licenseText = Content:load("LICENSES") -- 1180
					if licenseText then -- 1180
						local GSplit -- 1181
						do -- 1181
							local _obj_0 = require("Utils") -- 1181
							GSplit = _obj_0.GSplit -- 1181
						end -- 1181
						ossLicenses = { } -- 1182
						licenseText = licenseText:gsub("\r\n", "\n") -- 1183
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1184
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1185
							if name then -- 1185
								ossLicenses[#ossLicenses + 1] = { -- 1186
									name, -- 1186
									text -- 1186
								} -- 1186
							end -- 1185
						end -- 1184
					end -- 1180
				end -- 1179
				if ossLicenses then -- 1187
					OpenPopup(ossLicensePopup) -- 1187
				end -- 1187
			end -- 1178
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1188
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1189
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1190
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1191
				return BeginPopupModal(ossLicensePopup, true, { -- 1194
					"NoSavedSettings" -- 1194
				}, function() -- 1195
					for _index_0 = 1, #ossLicenses do -- 1196
						local _des_0 = ossLicenses[_index_0] -- 1196
						local firstLine, text = _des_0[1], _des_0[2] -- 1196
						local name, license = firstLine:match("(.+): (.+)") -- 1198
						if name then -- 1198
							TextColored(themeColor, name) -- 1199
							SameLine() -- 1200
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1201
								return TextWrapped(text) -- 1201
							end) -- 1201
						end -- 1198
					end -- 1196
				end) -- 1191
			end) -- 1191
		end -- 1177
		if not App.debugging then -- 1204
			return -- 1204
		end -- 1204
		return TreeNode(zh and "开发操作" or "Development", function() -- 1205
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1206
				OpenPopup("build") -- 1206
			end -- 1206
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1207
				return BeginPopup("build", function() -- 1207
					if Selectable(zh and "编译" or "Compile") then -- 1208
						doCompile(false) -- 1208
					end -- 1208
					Separator() -- 1209
					if Selectable(zh and "压缩" or "Minify") then -- 1210
						doCompile(true) -- 1210
					end -- 1210
					Separator() -- 1211
					if Selectable(zh and "清理" or "Clean") then -- 1212
						return doClean() -- 1212
					end -- 1212
				end) -- 1207
			end) -- 1207
			if isInEntry then -- 1213
				if waitForWebStart then -- 1214
					BeginDisabled(function() -- 1215
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1215
					end) -- 1215
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1216
					reloadDevEntry() -- 1217
				end -- 1214
			end -- 1213
			do -- 1218
				local changed -- 1218
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1218
				if changed then -- 1218
					View.scale = scaleContent and screenScale or 1 -- 1219
				end -- 1218
			end -- 1218
			do -- 1220
				local changed -- 1220
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1220
				if changed then -- 1220
					config.engineDev = engineDev -- 1221
				end -- 1220
			end -- 1220
			do -- 1222
				local changed -- 1222
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1222
				if changed then -- 1222
					config.webIDETourCompleted = webIDETourCompleted -- 1223
				end -- 1222
			end -- 1222
			if testingThread then -- 1224
				return BeginDisabled(function() -- 1225
					return Button(zh and "开始自动测试" or "Test automatically") -- 1225
				end) -- 1225
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1226
				testingThread = thread(function() -- 1227
					local _ <close> = setmetatable({ }, { -- 1228
						__close = function() -- 1228
							allClear() -- 1229
							testingThread = nil -- 1230
							isInEntry = true -- 1231
							currentEntry = nil -- 1232
							return print("Testing done!") -- 1233
						end -- 1228
					}) -- 1228
					for _, entry in ipairs(allEntries) do -- 1234
						allClear() -- 1235
						print("Start " .. tostring(entry.entryName)) -- 1236
						enterDemoEntry(entry) -- 1237
						sleep(2) -- 1238
						print("Stop " .. tostring(entry.entryName)) -- 1239
					end -- 1234
				end) -- 1227
			end -- 1224
		end) -- 1205
	end -- 1101
end -- 1081
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1241
local iconTex = nil -- 1242
Director.systemScheduler:schedule(once(function() -- 1243
	if Cache:loadAsync(icon) then -- 1243
		iconTex = Texture2D(icon) -- 1243
	end -- 1243
end)) -- 1243
local webStatus = nil -- 1245
local urlClicked = nil -- 1246
local authCode = string.format("%06d", math.random(0, 999999)) -- 1248
local authCodeExpiresAt = os.time() + 30.0 -- 1250
local invalidateAuthCode -- 1251
invalidateAuthCode = function() -- 1251
	authCode = string.format("%06d", math.random(0, 999999)) -- 1252
	authCodeExpiresAt = os.time() + 30.0 -- 1253
end -- 1251
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1251
local getAuthCode -- 1254
getAuthCode = function() -- 1254
	if os.time() >= authCodeExpiresAt then -- 1255
		invalidateAuthCode() -- 1255
	end -- 1255
	return authCode -- 1256
end -- 1254
_module_0["getAuthCode"] = getAuthCode -- 1254
local AuthSession -- 1258
do -- 1258
	local pending = nil -- 1259
	local session = nil -- 1260
	AuthSession = { -- 1262
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1262
			pending = { -- 1264
				sessionId = sessionId, -- 1264
				confirmCode = confirmCode, -- 1265
				expiresAt = expiresAt, -- 1266
				ttl = ttl, -- 1267
				approved = false -- 1268
			} -- 1263
		end, -- 1262
		getPending = function() -- 1270
			return pending -- 1270
		end, -- 1270
		approvePending = function(sessionId) -- 1272
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1273
				pending.approved = true -- 1274
				return true -- 1275
			end -- 1273
			return false -- 1276
		end, -- 1272
		clearPending = function() -- 1278
			pending = nil -- 1278
		end, -- 1278
		setSession = function(sessionId, sessionSecret) -- 1280
			session = { -- 1282
				sessionId = sessionId, -- 1282
				sessionSecret = sessionSecret -- 1283
			} -- 1281
		end, -- 1280
		getSession = function() -- 1285
			return session -- 1285
		end -- 1285
	} -- 1261
end -- 1258
_module_0["AuthSession"] = AuthSession -- 1258
local transparant = Color(0x0) -- 1288
local windowFlags = { -- 1289
	"NoTitleBar", -- 1289
	"NoResize", -- 1289
	"NoMove", -- 1289
	"NoCollapse", -- 1289
	"NoSavedSettings", -- 1289
	"NoFocusOnAppearing", -- 1289
	"NoBringToFrontOnFocus" -- 1289
} -- 1289
local statusFlags = { -- 1298
	"NoTitleBar", -- 1298
	"NoResize", -- 1298
	"NoMove", -- 1298
	"NoCollapse", -- 1298
	"AlwaysAutoResize", -- 1298
	"NoSavedSettings" -- 1298
} -- 1298
local displayWindowFlags = { -- 1306
	"NoDecoration", -- 1306
	"NoSavedSettings", -- 1306
	"NoMove", -- 1306
	"NoScrollWithMouse", -- 1306
	"AlwaysAutoResize", -- 1306
	"NoFocusOnAppearing" -- 1306
} -- 1306
local _anon_func_7 = function(allEntries, currentIndex) -- 1375
	if currentIndex > 1 then -- 1375
		return allEntries[currentIndex - 1] -- 1376
	else -- 1378
		return allEntries[#allEntries] -- 1378
	end -- 1375
end -- 1375
local _anon_func_8 = function(allEntries, currentIndex) -- 1382
	if currentIndex < #allEntries then -- 1382
		return allEntries[currentIndex + 1] -- 1383
	else -- 1385
		return allEntries[1] -- 1385
	end -- 1382
end -- 1382
local _anon_func_9 = function(allEntries) -- 1425
	local _val_0 = allEntries.urlHandlerState -- 1425
	return "other" == _val_0 or "error" == _val_0 -- 1425
end -- 1425
do -- 1315
	local gamepadInputWindowFlags = { -- 1316
		"NoDecoration", -- 1316
		"NoSavedSettings", -- 1316
		"NoMove", -- 1316
		"NoScrollbar", -- 1316
		"NoScrollWithMouse", -- 1316
		"NoFocusOnAppearing", -- 1316
		"NoBringToFrontOnFocus" -- 1316
	} -- 1316
	local initFooter = true -- 1325
	local gamepadInputFocused = false -- 1326
	footerWindow = threadLoop(function() -- 1327
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1328
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1329
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1330
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1331
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1332
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1333
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1334
		if mobileMode then -- 1335
			return -- 1335
		end -- 1335
		local zh = useChinese -- 1336
		if HttpServer.wsConnectionCount > 0 then -- 1337
			return -- 1338
		end -- 1337
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1339
			if App.platform == "Emscripten" then -- 1340
				stop() -- 1342
			else -- 1344
				allClear() -- 1344
				App.devMode = false -- 1345
				App:shutdown() -- 1346
			end -- 1340
		end -- 1339
		do -- 1347
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1348
			if ctrl and Keyboard:isKeyDown("Q") then -- 1349
				stop() -- 1350
			end -- 1349
			if ctrl and Keyboard:isKeyDown("Z") then -- 1351
				reloadCurrentEntry() -- 1352
			end -- 1351
			if ctrl and Keyboard:isKeyDown(",") then -- 1353
				if showFooter then -- 1354
					showStats = not showStats -- 1354
				else -- 1354
					showStats = true -- 1354
				end -- 1354
				showFooter = true -- 1355
				config.showFooter = showFooter -- 1356
				config.showStats = showStats -- 1357
			end -- 1353
			if ctrl and Keyboard:isKeyDown(".") then -- 1358
				if showFooter then -- 1359
					showConsole = not showConsole -- 1359
				else -- 1359
					showConsole = true -- 1359
				end -- 1359
				showFooter = true -- 1360
				config.showFooter = showFooter -- 1361
				config.showConsole = showConsole -- 1362
			end -- 1358
			if ctrl and Keyboard:isKeyDown("/") then -- 1363
				showFooter = not showFooter -- 1364
				config.showFooter = showFooter -- 1365
			end -- 1363
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1366
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1367
			local currentIndex = nil -- 1368
			for i, entry in ipairs(allEntries) do -- 1369
				if currentEntry == entry then -- 1370
					currentIndex = i -- 1371
				end -- 1370
			end -- 1369
			if left then -- 1372
				allClear() -- 1373
				if currentIndex == nil then -- 1374
					currentIndex = #allEntries + 1 -- 1374
				end -- 1374
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1375
			end -- 1372
			if right then -- 1379
				allClear() -- 1380
				if currentIndex == nil then -- 1381
					currentIndex = 0 -- 1381
				end -- 1381
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1382
			end -- 1379
		end -- 1347
		if not showEntry then -- 1386
			return -- 1386
		end -- 1386
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1388
			reloadDevEntry() -- 1392
		end -- 1388
		if initFooter then -- 1393
			initFooter = false -- 1394
		end -- 1393
		local width, height -- 1396
		do -- 1396
			local _obj_0 = App.visualSize -- 1396
			width, height = _obj_0.width, _obj_0.height -- 1396
		end -- 1396
		if isInEntry then -- 1397
			gamepadInputFocused = false -- 1398
		else -- 1400
			SetNextWindowBgAlpha(0.0) -- 1400
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1401
			SetNextWindowPos(Vec2.zero, "Always") -- 1402
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1403
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1404
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1405
						if not gamepadInputFocused then -- 1406
							SetWindowFocus("DoraGamepadInput") -- 1407
							gamepadInputFocused = true -- 1408
						end -- 1406
					end) -- 1405
				end) -- 1404
			end) -- 1403
		end -- 1397
		if isInEntry or showFooter then -- 1410
			SetNextWindowSize(Vec2(width, 50)) -- 1411
			SetNextWindowPos(Vec2(0, height - 50)) -- 1412
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1413
				return PushStyleVar("WindowRounding", 0, function() -- 1414
					return Begin("Footer", windowFlags, function() -- 1415
						Separator() -- 1416
						if iconTex then -- 1417
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1418
								showStats = not showStats -- 1419
								config.showStats = showStats -- 1420
							end -- 1418
							SameLine() -- 1421
						end -- 1417
						if Button(">_", Vec2(30, 30)) then -- 1422
							showConsole = not showConsole -- 1423
							config.showConsole = showConsole -- 1424
						end -- 1422
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1425
							SameLine() -- 1426
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1427
								emit("AppURLHandler", "register") -- 1428
							end -- 1427
						end -- 1425
						if isInEntry and updateState.available then -- 1429
							SameLine() -- 1430
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1431
								allClear() -- 1432
								enterDemoEntry({ -- 1434
									entryName = "SelfUpdater", -- 1434
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1435
								}) -- 1433
							end -- 1431
						end -- 1429
						if not isInEntry then -- 1436
							SameLine() -- 1437
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1438
							local currentIndex = nil -- 1439
							for i, entry in ipairs(allEntries) do -- 1440
								if currentEntry == entry then -- 1441
									currentIndex = i -- 1442
								end -- 1441
							end -- 1440
							if currentIndex then -- 1443
								if currentIndex > 1 then -- 1444
									SameLine() -- 1445
									if Button("<<", Vec2(30, 30)) then -- 1446
										allClear() -- 1447
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1448
									end -- 1446
								end -- 1444
								if currentIndex < #allEntries then -- 1449
									SameLine() -- 1450
									if Button(">>", Vec2(30, 30)) then -- 1451
										allClear() -- 1452
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1453
									end -- 1451
								end -- 1449
							end -- 1443
							SameLine() -- 1454
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1455
								reloadCurrentEntry() -- 1456
							end -- 1455
							if back then -- 1457
								allClear() -- 1458
								isInEntry = true -- 1459
								currentEntry = nil -- 1460
							end -- 1457
						end -- 1436
					end) -- 1415
				end) -- 1414
			end) -- 1413
		end -- 1410
		if isInEntry then -- 1462
			local showURL = true -- 1463
			local webIDEWidth -- 1464
			do -- 1464
				local base -- 1465
				if updateState.available then -- 1465
					base = 460 -- 1465
				else -- 1465
					base = 360 -- 1465
				end -- 1465
				local extra = 35 -- 1466
				webIDEWidth = base + extra -- 1467
			end -- 1464
			if width < webIDEWidth then -- 1468
				showURL = false -- 1468
			end -- 1468
			SetNextWindowBgAlpha(0.0) -- 1469
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1470
			Begin("Web IDE", displayWindowFlags, function() -- 1471
				local pending = AuthSession.getPending() -- 1472
				if pending and os.time() >= pending.expiresAt then -- 1473
					pending = nil -- 1473
				end -- 1473
				local hovered = false -- 1474
				if not pending and showURL then -- 1475
					do -- 1476
						local url -- 1476
						if webStatus ~= nil then -- 1476
							url = webStatus.url -- 1476
						end -- 1476
						if url then -- 1476
							if isDesktop and not config.fullScreen then -- 1477
								if urlClicked then -- 1478
									BeginDisabled(function() -- 1479
										return Button(url) -- 1479
									end) -- 1479
								elseif Button(url) then -- 1480
									urlClicked = once(function() -- 1481
										return sleep(5) -- 1481
									end) -- 1481
									App:openURL("http://localhost:8866") -- 1482
								end -- 1478
							else -- 1484
								TextColored(descColor, url) -- 1484
							end -- 1477
						else -- 1486
							TextColored(descColor, zh and '不可用' or 'not available') -- 1486
						end -- 1476
					end -- 1476
					hovered = IsItemHovered() -- 1487
				else -- 1489
					TextColored(descColor, "(?)") -- 1489
					hovered = IsItemHovered() -- 1490
				end -- 1475
				SameLine() -- 1491
				local themeColor = App.themeColor -- 1492
				if pending then -- 1493
					if not pending.approved then -- 1494
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1495
						local ttl = pending.ttl or 1 -- 1496
						PushStyleColor("Text", themeColor, function() -- 1497
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1498
							hovered = hovered or IsItemHovered() -- 1499
						end) -- 1497
						SameLine() -- 1500
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1501
							AuthSession.approvePending(pending.sessionId) -- 1502
						end -- 1501
						if hovered then -- 1503
							return BeginTooltip(function() -- 1504
								return PushTextWrapPos(280, function() -- 1505
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1506
								end) -- 1505
							end) -- 1504
						end -- 1503
					end -- 1494
				else -- 1508
					PushStyleColor("Text", themeColor, function() -- 1508
						local code = getAuthCode() -- 1509
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1510
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1511
						hovered = hovered or IsItemHovered() -- 1512
					end) -- 1508
					if hovered then -- 1513
						return BeginTooltip(function() -- 1514
							return PushTextWrapPos(280, function() -- 1515
								local url -- 1516
								if webStatus ~= nil then -- 1516
									url = webStatus.url -- 1516
								end -- 1516
								if url then -- 1516
									local address -- 1517
									if showURL then -- 1517
										address = "Web IDE" -- 1517
									else -- 1517
										address = url -- 1517
									end -- 1517
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1518
								else -- 1520
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1520
								end -- 1516
							end) -- 1515
						end) -- 1514
					end -- 1513
				end -- 1493
			end) -- 1471
		end -- 1462
		if not isInEntry then -- 1521
			SetNextWindowSize(Vec2(50, 50)) -- 1522
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1523
			PushStyleColor("WindowBg", transparant, function() -- 1524
				return Begin("Show", displayWindowFlags, function() -- 1524
					if width >= 370 then -- 1525
						local changed -- 1526
						changed, showFooter = Checkbox("##dev", showFooter) -- 1526
						if changed then -- 1526
							config.showFooter = showFooter -- 1527
						end -- 1526
					end -- 1525
				end) -- 1524
			end) -- 1524
		end -- 1521
		if isInEntry or showFooter then -- 1529
			if showStats then -- 1530
				PushStyleVar("WindowRounding", 0, function() -- 1531
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1532
					SetNextWindowSize(Vec2(0, height - 50)) -- 1533
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1534
					config.showStats = showStats -- 1535
				end) -- 1531
			end -- 1530
			if showConsole then -- 1536
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1537
				return PushStyleVar("WindowRounding", 6, function() -- 1538
					return ShowConsole() -- 1539
				end) -- 1538
			end -- 1536
		end -- 1529
	end) -- 1327
end -- 1315
local _anon_func_10 = function() -- 1673
	local _val_0 = App.platform -- 1673
	return "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 1673
end -- 1673
local _anon_func_11 = function() -- 1767
	local _val_0 = App.platform -- 1767
	return "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 1767
end -- 1767
do -- 1542
	local MaxWidth <const> = 960 -- 1543
	local toolOpen = false -- 1545
	local filterText = nil -- 1546
	allEntries.anyEntryMatched = false -- 1547
	allEntries.match = function(name) -- 1548
		local res = not filterText or name:lower():match(filterText) -- 1549
		if res then -- 1550
			allEntries.anyEntryMatched = true -- 1550
		end -- 1550
		return res -- 1551
	end -- 1548
	allEntries.thinSep = function() -- 1553
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1553
			return ImGui.SeparatorText("") -- 1553
		end) -- 1553
	end -- 1553
	entryWindow = threadLoop(function() -- 1554
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1555
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1556
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1557
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1558
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1559
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1560
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1561
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1562
		local connected = syncWebIDEControl() -- 1563
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1565
			if not allEntries.pendingPackagePath then -- 1566
				local path = App:takeReceivedFile() -- 1567
				if path ~= "" then -- 1568
					allEntries.pendingPackagePath = path -- 1568
				end -- 1568
			end -- 1566
			if allEntries.pendingPackagePath then -- 1569
				allEntries.mobileControl.pendingUIMode = true -- 1569
			end -- 1569
		end -- 1565
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1571
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1572
			allEntries.mobileControl.pendingUIMode = nil -- 1573
			applyUIMode(nextMode) -- 1574
		end -- 1571
		if mobileMode and not connected then -- 1575
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1576
				local _list_0 = getMobileFeedEntries() -- 1577
				for _index_0 = 1, #_list_0 do -- 1577
					local entry = _list_0[_index_0] -- 1577
					if entry.fileName == allEntries.importFocusedFile then -- 1578
						feedHost:emit("RestoreFeedEntry", entry) -- 1579
						allEntries.importReveal = false -- 1580
						break -- 1581
					end -- 1578
				end -- 1577
			end -- 1576
			if isInEntry and not feedHost then -- 1582
				applyUIMode(true) -- 1582
			end -- 1582
			return -- 1583
		end -- 1575
		if App.fpsLimited ~= config.fpsLimited then -- 1584
			config.fpsLimited = App.fpsLimited -- 1585
		end -- 1584
		if App.targetFPS ~= config.targetFPS then -- 1586
			config.targetFPS = App.targetFPS -- 1587
		end -- 1586
		if View.vsync ~= config.vsync then -- 1588
			config.vsync = View.vsync -- 1589
		end -- 1588
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1590
			config.fixedFPS = Director.scheduler.fixedFPS -- 1591
		end -- 1590
		if Director.profilerSending ~= config.webProfiler then -- 1592
			config.webProfiler = Director.profilerSending -- 1593
		end -- 1592
		if urlClicked then -- 1594
			local _, result = coroutine.resume(urlClicked) -- 1595
			if result then -- 1596
				coroutine.close(urlClicked) -- 1597
				urlClicked = nil -- 1598
			end -- 1596
		end -- 1594
		if not isInEntry then -- 1599
			return -- 1599
		end -- 1599
		local zh = useChinese -- 1600
		local themeColor = App.themeColor -- 1601
		if connected then -- 1602
			local width, height -- 1603
			do -- 1603
				local _obj_0 = App.visualSize -- 1603
				width, height = _obj_0.width, _obj_0.height -- 1603
			end -- 1603
			SetNextWindowBgAlpha(0.5) -- 1604
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1605
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1606
				Separator() -- 1607
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1608
				if iconTex then -- 1609
					Image(icon, Vec2(24, 24)) -- 1610
					SameLine() -- 1611
				end -- 1609
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1612
				TextColored(descColor, slogon) -- 1613
				return Separator() -- 1614
			end) -- 1606
			return -- 1615
		end -- 1602
		if not showEntry then -- 1616
			return -- 1616
		end -- 1616
		local fullWidth, height -- 1618
		do -- 1618
			local _obj_0 = App.visualSize -- 1618
			fullWidth, height = _obj_0.width, _obj_0.height -- 1618
		end -- 1618
		local width = math.min(MaxWidth, fullWidth) -- 1619
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1620
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1621
		SetNextWindowPos(Vec2.zero) -- 1622
		SetNextWindowBgAlpha(0) -- 1623
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1624
		do -- 1625
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1626
				return Begin("Dora Dev", windowFlags, function() -- 1627
					Dummy(Vec2(fullWidth - 20, 0)) -- 1628
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1629
					SameLine() -- 1630
					if Button(zh and "Go 模式" or "Go Mode") then -- 1631
						setUIMode("mobile") -- 1632
					end -- 1631
					if fullWidth >= 540 then -- 1633
						SameLine() -- 1634
						Dummy(Vec2(fullWidth - 540, 0)) -- 1635
						SameLine() -- 1636
						SetNextItemWidth(zh and -95 or -140) -- 1637
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1638
							"AutoSelectAll" -- 1638
						}) then -- 1638
							config.filter = filterBuf.text -- 1639
							allEntries.importFocusedFile = nil -- 1640
							allEntries.importReveal = false -- 1641
						end -- 1638
						SameLine() -- 1642
						if Button(zh and '下载' or 'Download') then -- 1643
							ImGui.OpenPopup("project-download") -- 1643
						end -- 1643
						ImGui.BeginPopup("project-download", function() -- 1644
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1645
								emit("RepositoryImport", nil) -- 1646
							end -- 1645
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1647
								allClear() -- 1648
								return enterDemoEntry({ -- 1650
									entryName = "ResourceDownloader", -- 1650
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1651
								}) -- 1649
							end -- 1647
						end) -- 1644
					end -- 1633
					return Separator() -- 1652
				end) -- 1627
			end) -- 1626
		end -- 1625
		allEntries.anyEntryMatched = false -- 1654
		SetNextWindowPos(Vec2(0, 50)) -- 1655
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1656
		local scrollbarSize <const> = 25 -- 1658
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1659
		do -- 1660
			return PushStyleColor("WindowBg", transparant, function() -- 1661
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1662
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1663
						return PushStyleVar("Alpha", 1, function() -- 1664
							return Begin("Content", windowFlags, function() -- 1665
								local DemoViewWidth <const> = 220 -- 1666
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1667
								if filterText then -- 1668
									filterText = filterText:lower() -- 1668
								end -- 1668
								if App.platform == "Emscripten" then -- 1669
									Dora.globals.webProjects.draw(zh, themeColor) -- 1670
									allEntries.anyEntryMatched = true -- 1671
								end -- 1669
								if #gamesInDev > 0 then -- 1672
									if _anon_func_10() then -- 1673
										if windowsExport.busy then -- 1674
											ImGui.TextDisabled(zh and "正在导出 Windows 游戏…" or "Exporting Windows game…") -- 1674
										end -- 1674
										if windowsExport.message then -- 1675
											TextWrapped(windowsExport.message) -- 1675
										end -- 1675
										local popup = zh and "下载 Windows 导出模板###windows-export-template" or "Download Windows export template###windows-export-template" -- 1676
										do -- 1677
											local state = windowsExport.template -- 1677
											if state then -- 1677
												if not state.opened then -- 1678
													state.opened = true -- 1679
													ImGui.OpenPopup(popup) -- 1680
												end -- 1678
											end -- 1677
										end -- 1677
										ImGui.BeginPopupModal(popup, { -- 1681
											"AlwaysAutoResize" -- 1681
										}, function() -- 1681
											local state = windowsExport.template -- 1682
											if state then -- 1682
												TextWrapped("Dora " .. tostring(App.version)) -- 1683
												local sourceLabel -- 1684
												sourceLabel = function(s) -- 1684
													return s == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)" -- 1684
												end -- 1684
												if state.source then -- 1685
													TextWrapped(sourceLabel(state.source)) -- 1686
													local phase -- 1687
													if state.progress >= 0.95 then -- 1687
														phase = zh and "正在解压模板…" or "Extracting template…" -- 1688
													elseif state.progress >= 0.9 then -- 1689
														phase = zh and "正在校验模板…" or "Verifying template…" -- 1690
													end -- 1687
													return ImGui.ProgressBar(state.progress, Vec2(300, 22), phase) -- 1691
												else -- 1693
													if state.errorMessage then -- 1693
														ImGui.BeginChild("##template-error", Vec2(math.min(420, width - 40), ImGui.GetTextLineHeightWithSpacing() * 3), function() -- 1694
															return TextWrapped(state.errorMessage) -- 1695
														end) -- 1694
														TextWrapped(zh and "请选择下载源重试。" or "Choose a source to retry.") -- 1696
													else -- 1698
														TextWrapped(zh and "请选择模板下载源。" or "Choose a download source.") -- 1698
													end -- 1693
													local updateSourcesForLocale = oldRequire("Script.Tools.SelfUpdater.UpdateSync").updateSourcesForLocale -- 1699
													local _list_0 = updateSourcesForLocale(App.locale) -- 1700
													for _index_0 = 1, #_list_0 do -- 1700
														local source = _list_0[_index_0] -- 1700
														if Button(sourceLabel(source)) then -- 1701
															state.source = source -- 1701
														end -- 1701
														SameLine() -- 1702
													end -- 1700
													if Button(zh and "取消" or "Cancel") then -- 1703
														state.canceled = true -- 1704
														return ImGui.CloseCurrentPopup() -- 1705
													end -- 1703
												end -- 1685
											else -- 1707
												return ImGui.CloseCurrentPopup() -- 1707
											end -- 1682
										end) -- 1681
									end -- 1673
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1708
									Columns(columns, false) -- 1709
									local realViewWidth = GetColumnWidth() - 50 -- 1710
									for _index_0 = 1, #gamesInDev do -- 1711
										local game = gamesInDev[_index_0] -- 1711
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1712
										local displayName -- 1721
										if repo then -- 1721
											if zh then -- 1722
												displayName = repo.title.zh -- 1722
											else -- 1722
												displayName = repo.title.en -- 1722
											end -- 1722
										end -- 1721
										if displayName == nil then -- 1723
											displayName = gameName -- 1723
										end -- 1723
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1724
											allEntries.anyEntryMatched = true -- 1725
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1726
											SameLine() -- 1727
											if allEntries.importFocusedFile == fileName then -- 1728
												PushStyleColor("Text", themeColor, function() -- 1729
													return TextWrapped(displayName) -- 1729
												end) -- 1729
											else -- 1731
												TextWrapped(displayName) -- 1731
											end -- 1728
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1732
												ImGui.SetScrollHereY(0.5) -- 1733
												allEntries.importReveal = false -- 1734
											end -- 1732
											if columns > 1 then -- 1735
												if bannerFile and bannerTex then -- 1736
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1737
													local displayWidth <const> = realViewWidth -- 1738
													texHeight = displayWidth * texHeight / texWidth -- 1739
													texWidth = displayWidth -- 1740
													Dummy(Vec2.zero) -- 1741
													SameLine() -- 1742
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1743
												end -- 1736
												if game.needsBuild then -- 1744
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1745
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1746
													enterDemoEntry(game) -- 1747
												end -- 1744
											else -- 1749
												if bannerFile and bannerTex then -- 1749
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1750
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1751
													local sizing = 0.8 -- 1752
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1753
													texWidth = displayWidth * sizing -- 1754
													if texWidth > 500 then -- 1755
														sizing = 0.6 -- 1756
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1757
														texWidth = displayWidth * sizing -- 1758
													end -- 1755
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1759
													Dummy(Vec2(padding, 0)) -- 1760
													SameLine() -- 1761
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1762
												end -- 1749
												if game.needsBuild then -- 1763
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1764
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1765
													enterDemoEntry(game) -- 1766
												end -- 1763
											end -- 1735
											if _anon_func_11() and not windowsExport.busy and not game.needsBuild then -- 1767
												if Button(tostring(zh and "导出 Windows ZIP" or "Export Windows ZIP") .. "##" .. tostring(fileName), Vec2(-1, 30)) then -- 1768
													allEntries.exportWindowsGame(game, displayName) -- 1769
												end -- 1768
											end -- 1767
											if #tests == 0 and #examples == 0 then -- 1770
												allEntries.thinSep() -- 1771
											end -- 1770
											NextColumn() -- 1772
										end -- 1724
										local showSep = false -- 1773
										if #examples > 0 then -- 1774
											local showExample = false -- 1775
											for _index_1 = 1, #examples do -- 1776
												local _des_0 = examples[_index_1] -- 1776
												local entryName = _des_0.entryName -- 1776
												if allEntries.match(entryName) then -- 1777
													showExample = true -- 1777
													break -- 1777
												end -- 1777
											end -- 1776
											if showExample then -- 1778
												showSep = true -- 1779
												Columns(1, false) -- 1780
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1781
												SameLine() -- 1782
												local opened -- 1783
												if (filterText ~= nil) then -- 1783
													opened = showExample -- 1783
												else -- 1783
													opened = false -- 1783
												end -- 1783
												if game.exampleOpen == nil then -- 1784
													game.exampleOpen = opened -- 1784
												end -- 1784
												SetNextItemOpen(game.exampleOpen) -- 1785
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1786
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1787
														Columns(maxColumns, false) -- 1788
														for _index_1 = 1, #examples do -- 1789
															local example = examples[_index_1] -- 1789
															local entryName = example.entryName -- 1790
															if not allEntries.match(entryName) then -- 1791
																goto _continue_0 -- 1791
															end -- 1791
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1792
																if Button(entryName, Vec2(-1, 40)) then -- 1793
																	enterDemoEntry(example) -- 1794
																end -- 1793
																return NextColumn() -- 1795
															end) -- 1792
															opened = true -- 1796
															::_continue_0:: -- 1790
														end -- 1789
													end) -- 1787
												end) -- 1786
												game.exampleOpen = opened -- 1797
											end -- 1778
										end -- 1774
										if #tests > 0 then -- 1798
											local showTest = false -- 1799
											for _index_1 = 1, #tests do -- 1800
												local _des_0 = tests[_index_1] -- 1800
												local entryName = _des_0.entryName -- 1800
												if allEntries.match(entryName) then -- 1801
													showTest = true -- 1801
													break -- 1801
												end -- 1801
											end -- 1800
											if showTest then -- 1802
												showSep = true -- 1803
												Columns(1, false) -- 1804
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1805
												SameLine() -- 1806
												local opened -- 1807
												if (filterText ~= nil) then -- 1807
													opened = showTest -- 1807
												else -- 1807
													opened = false -- 1807
												end -- 1807
												if game.testOpen == nil then -- 1808
													game.testOpen = opened -- 1808
												end -- 1808
												SetNextItemOpen(game.testOpen) -- 1809
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1810
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1811
														Columns(maxColumns, false) -- 1812
														for _index_1 = 1, #tests do -- 1813
															local test = tests[_index_1] -- 1813
															local entryName = test.entryName -- 1814
															if not allEntries.match(entryName) then -- 1815
																goto _continue_0 -- 1815
															end -- 1815
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1816
																if Button(entryName, Vec2(-1, 40)) then -- 1817
																	enterDemoEntry(test) -- 1818
																end -- 1817
																return NextColumn() -- 1819
															end) -- 1816
															opened = true -- 1820
															::_continue_0:: -- 1814
														end -- 1813
													end) -- 1811
												end) -- 1810
												game.testOpen = opened -- 1821
											end -- 1802
										end -- 1798
										if showSep then -- 1822
											Columns(1, false) -- 1823
											allEntries.thinSep() -- 1824
											Columns(columns, false) -- 1825
										end -- 1822
									end -- 1711
								end -- 1672
								if #doraTools > 0 then -- 1826
									local showTool = false -- 1827
									for _index_0 = 1, #doraTools do -- 1828
										local _des_0 = doraTools[_index_0] -- 1828
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1828
										local displayName -- 1829
										if repo then -- 1829
											if zh then -- 1830
												displayName = repo.title.zh -- 1830
											else -- 1830
												displayName = repo.title.en -- 1830
											end -- 1830
										end -- 1829
										if displayName == nil then -- 1831
											displayName = entryName -- 1831
										end -- 1831
										if allEntries.match(displayName) then -- 1832
											showTool = true -- 1832
											break -- 1832
										end -- 1832
									end -- 1828
									if not showTool then -- 1833
										goto endEntry -- 1833
									end -- 1833
									Columns(1, false) -- 1834
									TextColored(themeColor, "Dora SSR:") -- 1835
									SameLine() -- 1836
									Text(zh and "开发支持" or "Development Support") -- 1837
									Separator() -- 1838
									if #doraTools > 0 then -- 1839
										local opened -- 1840
										if (filterText ~= nil) then -- 1840
											opened = showTool -- 1840
										else -- 1840
											opened = false -- 1840
										end -- 1840
										SetNextItemOpen(toolOpen) -- 1841
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1842
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1843
												Columns(maxColumns, false) -- 1844
												for _index_0 = 1, #doraTools do -- 1845
													local tool = doraTools[_index_0] -- 1845
													local entryName, repo = tool.entryName, tool.repo -- 1846
													local displayName -- 1847
													if repo then -- 1847
														if zh then -- 1848
															displayName = repo.title.zh -- 1848
														else -- 1848
															displayName = repo.title.en -- 1848
														end -- 1848
													end -- 1847
													if displayName == nil then -- 1849
														displayName = entryName -- 1849
													end -- 1849
													if not allEntries.match(displayName) then -- 1850
														goto _continue_0 -- 1850
													end -- 1850
													if Button(displayName, Vec2(-1, 40)) then -- 1851
														enterDemoEntry(tool) -- 1852
													end -- 1851
													NextColumn() -- 1853
													::_continue_0:: -- 1846
												end -- 1845
												Columns(1, false) -- 1854
												opened = true -- 1855
											end) -- 1843
										end) -- 1842
										toolOpen = opened -- 1856
									end -- 1839
								end -- 1826
								::endEntry:: -- 1857
								if not allEntries.anyEntryMatched then -- 1858
									SetNextWindowBgAlpha(0) -- 1859
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1860
									Begin("Entries Not Found", displayWindowFlags, function() -- 1861
										Separator() -- 1862
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1863
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1864
										return Separator() -- 1865
									end) -- 1861
								end -- 1858
								Columns(1, false) -- 1866
								Dummy(Vec2(100, 80)) -- 1867
								return ScrollWhenDraggingOnVoid() -- 1868
							end) -- 1665
						end) -- 1664
					end) -- 1663
				end) -- 1662
			end) -- 1661
		end -- 1660
	end) -- 1554
end -- 1542
if not (App.platform == "Emscripten") then -- 1873
	local sceneModuleCache = moduleCache -- 1874
	moduleCache = { } -- 1875
	webStatus = oldRequire("Script.Dev.WebServer") -- 1876
	moduleCache = sceneModuleCache -- 1877
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1878
		thread(function() -- 1879
			wait(function() -- 1880
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1880
			end) -- 1880
			if App.webIDEEnabled then -- 1881
				return emit("AppWebView", "/ide/show", true) -- 1881
			end -- 1881
		end) -- 1879
	end -- 1878
end -- 1873
local _anon_func_12 = function(saved) -- 1904
	local _val_0 = saved.kind -- 1904
	return "local" == _val_0 or "discover" == _val_0 -- 1904
end -- 1904
local _anon_func_13 = function(saved) -- 1908
	local _val_0 = saved.activeTab -- 1908
	return "local" == _val_0 or "discover" == _val_0 -- 1908
end -- 1908
local _anon_func_14 = function(webStatus) -- 2073
	if webStatus ~= nil then -- 2073
		return webStatus.url -- 2073
	end -- 2073
	return nil -- 2073
end -- 2073
startMobileUI = function() -- 1883
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1884
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1885
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1886
	local getMobileFeedResources -- 1887
	do -- 1887
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1887
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1887
	end -- 1887
	local loadCachedCatalog -- 1888
	do -- 1888
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1888
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1888
	end -- 1888
	local getResourceInstallPath, getInstalledCatalogResource -- 1889
	do -- 1889
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1889
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1889
	end -- 1889
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1890
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1891
	local feedOptions = nil -- 1892
	local mobileLaunchErrors = { } -- 1893
	local withMobileLaunchErrors -- 1894
	withMobileLaunchErrors = function(items) -- 1894
		for _index_0 = 1, #items do -- 1895
			local item = items[_index_0] -- 1895
			item.launchError = mobileLaunchErrors[item.id] -- 1896
		end -- 1895
		return items -- 1897
	end -- 1894
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1898
	local loadRememberedMobileFeedState -- 1899
	loadRememberedMobileFeedState = function() -- 1899
		local raw = rememberedMobileFeedData -- 1900
		if not (type(raw) == "string" and raw ~= "") then -- 1901
			return -- 1901
		end -- 1901
		local ok, saved = pcall(json.decode, raw) -- 1902
		if not (ok and type(saved) == "table") then -- 1903
			return -- 1903
		end -- 1903
		if type(saved.id) == "string" and _anon_func_12(saved) then -- 1904
			local state = { -- 1905
				activeTab = saved.kind -- 1905
			} -- 1905
			state[saved.kind] = saved -- 1906
			return state -- 1907
		end -- 1904
		local state = { -- 1908
			activeTab = _anon_func_13(saved) and saved.activeTab or "local" -- 1908
		} -- 1908
		local _list_0 = { -- 1909
			"local", -- 1909
			"discover" -- 1909
		} -- 1909
		for _index_0 = 1, #_list_0 do -- 1909
			local kind = _list_0[_index_0] -- 1909
			local entry = saved[kind] -- 1910
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1911
				state[kind] = entry -- 1911
			end -- 1911
		end -- 1909
		return state -- 1912
	end -- 1899
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1913
		activeTab = "local" -- 1913
	} -- 1913
	local rememberMobileFeedEntry -- 1914
	rememberMobileFeedEntry = function(entry) -- 1914
		rememberedMobileFeedState.activeTab = entry.kind -- 1915
		rememberedMobileFeedState[entry.kind] = { -- 1917
			id = entry.id, -- 1917
			kind = entry.kind, -- 1918
			workDir = entry.workDir, -- 1919
			fileName = entry.fileName -- 1920
		} -- 1916
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1922
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1923
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1924
			rememberedMobileFeedData -- 1924
		}) -- 1924
	end -- 1914
	local restartMobileFeed -- 1925
	restartMobileFeed = function(entry) -- 1925
		if feedHost then -- 1926
			feedHost:removeFromParent(true) -- 1926
		end -- 1926
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1927
		local initialEntries = { } -- 1928
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1929
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1930
		feedOptions.initialEntries = initialEntries -- 1931
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1932
	end -- 1925
	local startMobilePlay -- 1933
	startMobilePlay = function(entry, resumeRemix) -- 1933
		if resumeRemix == nil then -- 1933
			resumeRemix = false -- 1933
		end -- 1933
		if HttpServer.wsConnectionCount > 0 then -- 1934
			return -- 1934
		end -- 1934
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1935
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1936
			if resumeRemix and remixHost and remixHost.parent then -- 1937
				remixHost.visible = true -- 1938
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1939
			else -- 1941
				restartMobileFeed(entry) -- 1941
			end -- 1937
			return -- 1942
		end -- 1935
		local originFeed = feedHost -- 1943
		local originRemix = resumeRemix and remixHost or nil -- 1944
		if originRemix then -- 1945
			originRemix.visible = false -- 1946
		else -- 1948
			if remixHost then -- 1948
				remixHost:removeFromParent(true) -- 1948
			end -- 1948
			remixHost = nil -- 1949
		end -- 1945
		mobileLaunchErrors[entry.id] = nil -- 1950
		entry.launchError = nil -- 1951
		local playActive = true -- 1952
		local playHost = nil -- 1953
		local restoreMobileFeed -- 1954
		restoreMobileFeed = function() -- 1954
			if not playActive then -- 1955
				return -- 1955
			end -- 1955
			playActive = false -- 1956
			if playHost and playHost.parent then -- 1958
				playHost:removeFromParent(true) -- 1958
			end -- 1958
			playHost = nil -- 1959
			allClear() -- 1960
			isInEntry = true -- 1961
			currentEntry = nil -- 1962
			if originRemix and originRemix.parent and mobileMode then -- 1963
				originRemix.visible = true -- 1964
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1965
			else -- 1967
				return restartMobileFeed(entry) -- 1967
			end -- 1963
		end -- 1954
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1969
			onExit = function() -- 1969
				return restoreMobileFeed() -- 1969
			end, -- 1969
			onRuntimeError = function() -- 1970
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1971
				return restoreMobileFeed() -- 1972
			end -- 1970
		})) -- 1968
		return thread(function() -- 1974
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1978
			if not playActive then -- 1979
				return -- 1979
			end -- 1979
			if success then -- 1980
				if originFeed and originFeed.parent then -- 1981
					originFeed.visible = false -- 1981
				end -- 1981
				return -- 1982
			end -- 1980
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1983
			return restoreMobileFeed() -- 1984
		end) -- 1974
	end -- 1933
	feedOptions = { -- 1986
		takeReceivedFile = function() -- 1986
			if allEntries.pendingPackagePath then -- 1987
				local path = allEntries.pendingPackagePath -- 1988
				allEntries.pendingPackagePath = nil -- 1989
				return path -- 1990
			end -- 1987
			return App:takeReceivedFile() -- 1991
		end, -- 1986
		onSwitchMode = function() -- 1992
			if HttpServer.wsConnectionCount == 0 then -- 1992
				allEntries.mobileControl.pendingUIMode = false -- 1992
			end -- 1992
		end, -- 1992
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1993
		getLocalEntries = function(importedProjectPath) -- 1994
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1995
			feedOptions.dirtyProjectPath = nil -- 1996
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1997
			local cached = loadCachedCatalog() -- 1998
			if cached.success and cached.snapshot then -- 1999
				for _index_0 = 1, #items do -- 2000
					local entry = items[_index_0] -- 2000
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2001
					if resource then -- 2002
						entry.resource = resource -- 2003
						entry.catalogCommit = cached.snapshot.commit -- 2004
					end -- 2002
				end -- 2000
			end -- 1999
			return items -- 2005
		end, -- 1994
		syncDiscover = function(onProgress, onDone, force) -- 2006
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2006
		end, -- 2006
		getDiscoverEntries = function() -- 2007
			local cached = loadCachedCatalog() -- 2008
			if not (cached.success and cached.snapshot) then -- 2009
				return { } -- 2009
			end -- 2009
			local items = { } -- 2010
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2011
			for _index_0 = 1, #_list_0 do -- 2011
				local resource = _list_0[_index_0] -- 2011
				local installed = lifecycle.isMobileResourceReady(resource) -- 2012
				local installPath = getResourceInstallPath(resource.id) -- 2013
				items[#items + 1] = { -- 2015
					id = resource.id, -- 2015
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2016
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2017
					kind = "discover", -- 2018
					bannerFile = resource.bannerPath, -- 2019
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2020
					sourceUrl = resource.versions[1].sources[1].url, -- 2021
					workDir = installed and installPath or nil, -- 2022
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 2023
					installed = installed, -- 2024
					resource = resource, -- 2025
					catalogCommit = cached.snapshot.commit, -- 2026
					launchError = mobileLaunchErrors[resource.id] -- 2027
				} -- 2014
			end -- 2011
			return items -- 2029
		end, -- 2007
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2030
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2031
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2032
			end), repairIncomplete, isCanceled) -- 2031
		end, -- 2030
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2034
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2035
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2036
			end), isCanceled) -- 2035
		end, -- 2034
		createProject = function(name, language) -- 2038
			local result = projectCreate.createMobileProject(name, language) -- 2039
			if not result.success then -- 2040
				return result -- 2040
			end -- 2040
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2041
			for _index_0 = 1, #_list_0 do -- 2041
				local entry = _list_0[_index_0] -- 2041
				if entry.workDir == result.workDir then -- 2042
					return { -- 2043
						success = true, -- 2043
						entry = entry -- 2043
					} -- 2043
				end -- 2042
			end -- 2041
			return { -- 2044
				success = false, -- 2044
				error = "created-project-not-found" -- 2044
			} -- 2044
		end, -- 2038
		onPlay = function(entry) -- 2045
			return startMobilePlay(entry) -- 2045
		end, -- 2045
		onRemix = function(entry, createProject) -- 2046
			if HttpServer.wsConnectionCount > 0 then -- 2047
				return -- 2047
			end -- 2047
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2048
			local originFeed = feedHost -- 2049
			feedHost.visible = false -- 2050
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2052
				entry = entry, -- 2052
				createProject = createProject, -- 2053
				onProjectChanged = function(current) -- 2054
					feedOptions.dirtyProjectPath = current.workDir -- 2054
				end, -- 2054
				onBack = function() -- 2055
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2056
						if entry.workDir then -- 2057
							originFeed:emit("RestoreFeedEntry", entry) -- 2057
						end -- 2057
						originFeed.visible = true -- 2058
					end -- 2056
				end, -- 2055
				onPlay = function(current) -- 2059
					return startMobilePlay(current, true) -- 2059
				end -- 2059
			})) -- 2051
		end -- 2046
	} -- 1985
	if not (App.platform == "Emscripten") then -- 2062
		feedOptions.onOpenWebIDE = function() -- 2063
			if HttpServer.wsConnectionCount > 0 then -- 2064
				return -- 2064
			end -- 2064
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2065
			return trackMobileHost(panel.startMobileWebIDE({ -- 2067
				getState = function() -- 2067
					local code = getAuthCode() -- 2068
					local now = os.time() -- 2069
					local pending = AuthSession.getPending() -- 2070
					if pending and now >= pending.expiresAt then -- 2071
						pending = nil -- 2071
					end -- 2071
					return { -- 2073
						url = _anon_func_14(webStatus), -- 2073
						pin = code, -- 2074
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2075
						pending = pending -- 2076
					} -- 2072
				end, -- 2067
				approve = AuthSession.approvePending -- 2078
			})) -- 2066
		end -- 2063
	end -- 2062
	return restartMobileFeed() -- 2080
end -- 1883
if mobileMode then -- 2082
	applyUIMode(true) -- 2082
end -- 2082
return _module_0 -- 1
