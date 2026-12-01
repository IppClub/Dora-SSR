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
local authCodeTTL = 30.0 -- 1250
_module_0.getAuthCode = function() -- 1251
	return authCode -- 1251
end -- 1251
_module_0.invalidateAuthCode = function() -- 1252
	authCode = string.format("%06d", math.random(0, 999999)) -- 1253
	authCodeTTL = 30.0 -- 1254
end -- 1252
local AuthSession -- 1256
do -- 1256
	local pending = nil -- 1257
	local session = nil -- 1258
	AuthSession = { -- 1260
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1260
			pending = { -- 1262
				sessionId = sessionId, -- 1262
				confirmCode = confirmCode, -- 1263
				expiresAt = expiresAt, -- 1264
				ttl = ttl, -- 1265
				approved = false -- 1266
			} -- 1261
		end, -- 1260
		getPending = function() -- 1268
			return pending -- 1268
		end, -- 1268
		approvePending = function(sessionId) -- 1270
			if pending and pending.sessionId == sessionId then -- 1271
				pending.approved = true -- 1272
				return true -- 1273
			end -- 1271
			return false -- 1274
		end, -- 1270
		clearPending = function() -- 1276
			pending = nil -- 1276
		end, -- 1276
		setSession = function(sessionId, sessionSecret) -- 1278
			session = { -- 1280
				sessionId = sessionId, -- 1280
				sessionSecret = sessionSecret -- 1281
			} -- 1279
		end, -- 1278
		getSession = function() -- 1283
			return session -- 1283
		end -- 1283
	} -- 1259
end -- 1256
_module_0["AuthSession"] = AuthSession -- 1256
local transparant = Color(0x0) -- 1286
local windowFlags = { -- 1287
	"NoTitleBar", -- 1287
	"NoResize", -- 1287
	"NoMove", -- 1287
	"NoCollapse", -- 1287
	"NoSavedSettings", -- 1287
	"NoFocusOnAppearing", -- 1287
	"NoBringToFrontOnFocus" -- 1287
} -- 1287
local statusFlags = { -- 1296
	"NoTitleBar", -- 1296
	"NoResize", -- 1296
	"NoMove", -- 1296
	"NoCollapse", -- 1296
	"AlwaysAutoResize", -- 1296
	"NoSavedSettings" -- 1296
} -- 1296
local displayWindowFlags = { -- 1304
	"NoDecoration", -- 1304
	"NoSavedSettings", -- 1304
	"NoMove", -- 1304
	"NoScrollWithMouse", -- 1304
	"AlwaysAutoResize", -- 1304
	"NoFocusOnAppearing" -- 1304
} -- 1304
local _anon_func_7 = function(allEntries, currentIndex) -- 1377
	if currentIndex > 1 then -- 1377
		return allEntries[currentIndex - 1] -- 1378
	else -- 1380
		return allEntries[#allEntries] -- 1380
	end -- 1377
end -- 1377
local _anon_func_8 = function(allEntries, currentIndex) -- 1384
	if currentIndex < #allEntries then -- 1384
		return allEntries[currentIndex + 1] -- 1385
	else -- 1387
		return allEntries[1] -- 1387
	end -- 1384
end -- 1384
local _anon_func_9 = function(allEntries) -- 1427
	local _val_0 = allEntries.urlHandlerState -- 1427
	return "other" == _val_0 or "error" == _val_0 -- 1427
end -- 1427
do -- 1313
	local gamepadInputWindowFlags = { -- 1314
		"NoDecoration", -- 1314
		"NoSavedSettings", -- 1314
		"NoMove", -- 1314
		"NoScrollbar", -- 1314
		"NoScrollWithMouse", -- 1314
		"NoFocusOnAppearing", -- 1314
		"NoBringToFrontOnFocus" -- 1314
	} -- 1314
	local initFooter = true -- 1323
	local gamepadInputFocused = false -- 1324
	footerWindow = threadLoop(function() -- 1325
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1326
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1327
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1328
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1329
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1330
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1331
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1332
		if mobileMode then -- 1333
			return -- 1333
		end -- 1333
		local zh = useChinese -- 1334
		authCodeTTL = math.max(0, authCodeTTL - App.deltaTime) -- 1335
		if authCodeTTL <= 0 then -- 1336
			authCodeTTL = 30.0 -- 1337
			authCode = string.format("%06d", math.random(0, 999999)) -- 1338
		end -- 1336
		if HttpServer.wsConnectionCount > 0 then -- 1339
			return -- 1340
		end -- 1339
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1341
			if App.platform == "Emscripten" then -- 1342
				stop() -- 1344
			else -- 1346
				allClear() -- 1346
				App.devMode = false -- 1347
				App:shutdown() -- 1348
			end -- 1342
		end -- 1341
		do -- 1349
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1350
			if ctrl and Keyboard:isKeyDown("Q") then -- 1351
				stop() -- 1352
			end -- 1351
			if ctrl and Keyboard:isKeyDown("Z") then -- 1353
				reloadCurrentEntry() -- 1354
			end -- 1353
			if ctrl and Keyboard:isKeyDown(",") then -- 1355
				if showFooter then -- 1356
					showStats = not showStats -- 1356
				else -- 1356
					showStats = true -- 1356
				end -- 1356
				showFooter = true -- 1357
				config.showFooter = showFooter -- 1358
				config.showStats = showStats -- 1359
			end -- 1355
			if ctrl and Keyboard:isKeyDown(".") then -- 1360
				if showFooter then -- 1361
					showConsole = not showConsole -- 1361
				else -- 1361
					showConsole = true -- 1361
				end -- 1361
				showFooter = true -- 1362
				config.showFooter = showFooter -- 1363
				config.showConsole = showConsole -- 1364
			end -- 1360
			if ctrl and Keyboard:isKeyDown("/") then -- 1365
				showFooter = not showFooter -- 1366
				config.showFooter = showFooter -- 1367
			end -- 1365
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1368
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1369
			local currentIndex = nil -- 1370
			for i, entry in ipairs(allEntries) do -- 1371
				if currentEntry == entry then -- 1372
					currentIndex = i -- 1373
				end -- 1372
			end -- 1371
			if left then -- 1374
				allClear() -- 1375
				if currentIndex == nil then -- 1376
					currentIndex = #allEntries + 1 -- 1376
				end -- 1376
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1377
			end -- 1374
			if right then -- 1381
				allClear() -- 1382
				if currentIndex == nil then -- 1383
					currentIndex = 0 -- 1383
				end -- 1383
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1384
			end -- 1381
		end -- 1349
		if not showEntry then -- 1388
			return -- 1388
		end -- 1388
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1390
			reloadDevEntry() -- 1394
		end -- 1390
		if initFooter then -- 1395
			initFooter = false -- 1396
		end -- 1395
		local width, height -- 1398
		do -- 1398
			local _obj_0 = App.visualSize -- 1398
			width, height = _obj_0.width, _obj_0.height -- 1398
		end -- 1398
		if isInEntry then -- 1399
			gamepadInputFocused = false -- 1400
		else -- 1402
			SetNextWindowBgAlpha(0.0) -- 1402
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1403
			SetNextWindowPos(Vec2.zero, "Always") -- 1404
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1405
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1406
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1407
						if not gamepadInputFocused then -- 1408
							SetWindowFocus("DoraGamepadInput") -- 1409
							gamepadInputFocused = true -- 1410
						end -- 1408
					end) -- 1407
				end) -- 1406
			end) -- 1405
		end -- 1399
		if isInEntry or showFooter then -- 1412
			SetNextWindowSize(Vec2(width, 50)) -- 1413
			SetNextWindowPos(Vec2(0, height - 50)) -- 1414
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1415
				return PushStyleVar("WindowRounding", 0, function() -- 1416
					return Begin("Footer", windowFlags, function() -- 1417
						Separator() -- 1418
						if iconTex then -- 1419
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1420
								showStats = not showStats -- 1421
								config.showStats = showStats -- 1422
							end -- 1420
							SameLine() -- 1423
						end -- 1419
						if Button(">_", Vec2(30, 30)) then -- 1424
							showConsole = not showConsole -- 1425
							config.showConsole = showConsole -- 1426
						end -- 1424
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1427
							SameLine() -- 1428
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1429
								emit("AppURLHandler", "register") -- 1430
							end -- 1429
						end -- 1427
						if isInEntry and updateState.available then -- 1431
							SameLine() -- 1432
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1433
								allClear() -- 1434
								enterDemoEntry({ -- 1436
									entryName = "SelfUpdater", -- 1436
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1437
								}) -- 1435
							end -- 1433
						end -- 1431
						if not isInEntry then -- 1438
							SameLine() -- 1439
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1440
							local currentIndex = nil -- 1441
							for i, entry in ipairs(allEntries) do -- 1442
								if currentEntry == entry then -- 1443
									currentIndex = i -- 1444
								end -- 1443
							end -- 1442
							if currentIndex then -- 1445
								if currentIndex > 1 then -- 1446
									SameLine() -- 1447
									if Button("<<", Vec2(30, 30)) then -- 1448
										allClear() -- 1449
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1450
									end -- 1448
								end -- 1446
								if currentIndex < #allEntries then -- 1451
									SameLine() -- 1452
									if Button(">>", Vec2(30, 30)) then -- 1453
										allClear() -- 1454
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1455
									end -- 1453
								end -- 1451
							end -- 1445
							SameLine() -- 1456
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1457
								reloadCurrentEntry() -- 1458
							end -- 1457
							if back then -- 1459
								allClear() -- 1460
								isInEntry = true -- 1461
								currentEntry = nil -- 1462
							end -- 1459
						end -- 1438
					end) -- 1417
				end) -- 1416
			end) -- 1415
		end -- 1412
		if isInEntry then -- 1464
			local showURL = true -- 1465
			local webIDEWidth -- 1466
			do -- 1466
				local base -- 1467
				if updateState.available then -- 1467
					base = 460 -- 1467
				else -- 1467
					base = 360 -- 1467
				end -- 1467
				local extra = 35 -- 1468
				webIDEWidth = base + extra -- 1469
			end -- 1466
			if width < webIDEWidth then -- 1470
				showURL = false -- 1470
			end -- 1470
			SetNextWindowBgAlpha(0.0) -- 1471
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1472
			Begin("Web IDE", displayWindowFlags, function() -- 1473
				local pending = AuthSession.getPending() -- 1474
				local hovered = false -- 1475
				if not pending and showURL then -- 1476
					do -- 1477
						local url -- 1477
						if webStatus ~= nil then -- 1477
							url = webStatus.url -- 1477
						end -- 1477
						if url then -- 1477
							if isDesktop and not config.fullScreen then -- 1478
								if urlClicked then -- 1479
									BeginDisabled(function() -- 1480
										return Button(url) -- 1480
									end) -- 1480
								elseif Button(url) then -- 1481
									urlClicked = once(function() -- 1482
										return sleep(5) -- 1482
									end) -- 1482
									App:openURL("http://localhost:8866") -- 1483
								end -- 1479
							else -- 1485
								TextColored(descColor, url) -- 1485
							end -- 1478
						else -- 1487
							TextColored(descColor, zh and '不可用' or 'not available') -- 1487
						end -- 1477
					end -- 1477
					hovered = IsItemHovered() -- 1488
				else -- 1490
					TextColored(descColor, "(?)") -- 1490
					hovered = IsItemHovered() -- 1491
				end -- 1476
				SameLine() -- 1492
				local themeColor = App.themeColor -- 1493
				if pending then -- 1494
					if not pending.approved then -- 1495
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1496
						local ttl = pending.ttl or 1 -- 1497
						PushStyleColor("Text", themeColor, function() -- 1498
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1499
							hovered = hovered or IsItemHovered() -- 1500
						end) -- 1498
						SameLine() -- 1501
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1502
							AuthSession.approvePending(pending.sessionId) -- 1503
						end -- 1502
						if hovered then -- 1504
							return BeginTooltip(function() -- 1505
								return PushTextWrapPos(280, function() -- 1506
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1507
								end) -- 1506
							end) -- 1505
						end -- 1504
					end -- 1495
				else -- 1509
					PushStyleColor("Text", themeColor, function() -- 1509
						ImGui.ProgressBar(authCodeTTL / 30.0, Vec2(60, 30), authCode) -- 1510
						hovered = hovered or IsItemHovered() -- 1511
					end) -- 1509
					if hovered then -- 1512
						return BeginTooltip(function() -- 1513
							return PushTextWrapPos(280, function() -- 1514
								local url -- 1515
								if webStatus ~= nil then -- 1515
									url = webStatus.url -- 1515
								end -- 1515
								if url then -- 1515
									local address -- 1516
									if showURL then -- 1516
										address = "Web IDE" -- 1516
									else -- 1516
										address = url -- 1516
									end -- 1516
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1517
								else -- 1519
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1519
								end -- 1515
							end) -- 1514
						end) -- 1513
					end -- 1512
				end -- 1494
			end) -- 1473
		end -- 1464
		if not isInEntry then -- 1520
			SetNextWindowSize(Vec2(50, 50)) -- 1521
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1522
			PushStyleColor("WindowBg", transparant, function() -- 1523
				return Begin("Show", displayWindowFlags, function() -- 1523
					if width >= 370 then -- 1524
						local changed -- 1525
						changed, showFooter = Checkbox("##dev", showFooter) -- 1525
						if changed then -- 1525
							config.showFooter = showFooter -- 1526
						end -- 1525
					end -- 1524
				end) -- 1523
			end) -- 1523
		end -- 1520
		if isInEntry or showFooter then -- 1528
			if showStats then -- 1529
				PushStyleVar("WindowRounding", 0, function() -- 1530
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1531
					SetNextWindowSize(Vec2(0, height - 50)) -- 1532
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1533
					config.showStats = showStats -- 1534
				end) -- 1530
			end -- 1529
			if showConsole then -- 1535
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1536
				return PushStyleVar("WindowRounding", 6, function() -- 1537
					return ShowConsole() -- 1538
				end) -- 1537
			end -- 1535
		end -- 1528
	end) -- 1325
end -- 1313
local _anon_func_10 = function() -- 1672
	local _val_0 = App.platform -- 1672
	return "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 1672
end -- 1672
local _anon_func_11 = function() -- 1766
	local _val_0 = App.platform -- 1766
	return "Windows" == _val_0 or "macOS" == _val_0 or "Linux" == _val_0 -- 1766
end -- 1766
do -- 1541
	local MaxWidth <const> = 960 -- 1542
	local toolOpen = false -- 1544
	local filterText = nil -- 1545
	allEntries.anyEntryMatched = false -- 1546
	allEntries.match = function(name) -- 1547
		local res = not filterText or name:lower():match(filterText) -- 1548
		if res then -- 1549
			allEntries.anyEntryMatched = true -- 1549
		end -- 1549
		return res -- 1550
	end -- 1547
	allEntries.thinSep = function() -- 1552
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1552
			return ImGui.SeparatorText("") -- 1552
		end) -- 1552
	end -- 1552
	entryWindow = threadLoop(function() -- 1553
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1554
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1555
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1556
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1557
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1558
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1559
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1560
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1561
		local connected = syncWebIDEControl() -- 1562
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1564
			if not allEntries.pendingPackagePath then -- 1565
				local path = App:takeReceivedFile() -- 1566
				if path ~= "" then -- 1567
					allEntries.pendingPackagePath = path -- 1567
				end -- 1567
			end -- 1565
			if allEntries.pendingPackagePath then -- 1568
				allEntries.mobileControl.pendingUIMode = true -- 1568
			end -- 1568
		end -- 1564
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1570
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1571
			allEntries.mobileControl.pendingUIMode = nil -- 1572
			applyUIMode(nextMode) -- 1573
		end -- 1570
		if mobileMode and not connected then -- 1574
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1575
				local _list_0 = getMobileFeedEntries() -- 1576
				for _index_0 = 1, #_list_0 do -- 1576
					local entry = _list_0[_index_0] -- 1576
					if entry.fileName == allEntries.importFocusedFile then -- 1577
						feedHost:emit("RestoreFeedEntry", entry) -- 1578
						allEntries.importReveal = false -- 1579
						break -- 1580
					end -- 1577
				end -- 1576
			end -- 1575
			if isInEntry and not feedHost then -- 1581
				applyUIMode(true) -- 1581
			end -- 1581
			return -- 1582
		end -- 1574
		if App.fpsLimited ~= config.fpsLimited then -- 1583
			config.fpsLimited = App.fpsLimited -- 1584
		end -- 1583
		if App.targetFPS ~= config.targetFPS then -- 1585
			config.targetFPS = App.targetFPS -- 1586
		end -- 1585
		if View.vsync ~= config.vsync then -- 1587
			config.vsync = View.vsync -- 1588
		end -- 1587
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1589
			config.fixedFPS = Director.scheduler.fixedFPS -- 1590
		end -- 1589
		if Director.profilerSending ~= config.webProfiler then -- 1591
			config.webProfiler = Director.profilerSending -- 1592
		end -- 1591
		if urlClicked then -- 1593
			local _, result = coroutine.resume(urlClicked) -- 1594
			if result then -- 1595
				coroutine.close(urlClicked) -- 1596
				urlClicked = nil -- 1597
			end -- 1595
		end -- 1593
		if not isInEntry then -- 1598
			return -- 1598
		end -- 1598
		local zh = useChinese -- 1599
		local themeColor = App.themeColor -- 1600
		if connected then -- 1601
			local width, height -- 1602
			do -- 1602
				local _obj_0 = App.visualSize -- 1602
				width, height = _obj_0.width, _obj_0.height -- 1602
			end -- 1602
			SetNextWindowBgAlpha(0.5) -- 1603
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1604
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1605
				Separator() -- 1606
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1607
				if iconTex then -- 1608
					Image(icon, Vec2(24, 24)) -- 1609
					SameLine() -- 1610
				end -- 1608
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1611
				TextColored(descColor, slogon) -- 1612
				return Separator() -- 1613
			end) -- 1605
			return -- 1614
		end -- 1601
		if not showEntry then -- 1615
			return -- 1615
		end -- 1615
		local fullWidth, height -- 1617
		do -- 1617
			local _obj_0 = App.visualSize -- 1617
			fullWidth, height = _obj_0.width, _obj_0.height -- 1617
		end -- 1617
		local width = math.min(MaxWidth, fullWidth) -- 1618
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1619
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1620
		SetNextWindowPos(Vec2.zero) -- 1621
		SetNextWindowBgAlpha(0) -- 1622
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1623
		do -- 1624
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1625
				return Begin("Dora Dev", windowFlags, function() -- 1626
					Dummy(Vec2(fullWidth - 20, 0)) -- 1627
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1628
					SameLine() -- 1629
					if Button(zh and "Go 模式" or "Go Mode") then -- 1630
						setUIMode("mobile") -- 1631
					end -- 1630
					if fullWidth >= 540 then -- 1632
						SameLine() -- 1633
						Dummy(Vec2(fullWidth - 540, 0)) -- 1634
						SameLine() -- 1635
						SetNextItemWidth(zh and -95 or -140) -- 1636
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1637
							"AutoSelectAll" -- 1637
						}) then -- 1637
							config.filter = filterBuf.text -- 1638
							allEntries.importFocusedFile = nil -- 1639
							allEntries.importReveal = false -- 1640
						end -- 1637
						SameLine() -- 1641
						if Button(zh and '下载' or 'Download') then -- 1642
							ImGui.OpenPopup("project-download") -- 1642
						end -- 1642
						ImGui.BeginPopup("project-download", function() -- 1643
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1644
								emit("RepositoryImport", nil) -- 1645
							end -- 1644
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1646
								allClear() -- 1647
								return enterDemoEntry({ -- 1649
									entryName = "ResourceDownloader", -- 1649
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1650
								}) -- 1648
							end -- 1646
						end) -- 1643
					end -- 1632
					return Separator() -- 1651
				end) -- 1626
			end) -- 1625
		end -- 1624
		allEntries.anyEntryMatched = false -- 1653
		SetNextWindowPos(Vec2(0, 50)) -- 1654
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1655
		local scrollbarSize <const> = 25 -- 1657
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1658
		do -- 1659
			return PushStyleColor("WindowBg", transparant, function() -- 1660
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1661
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1662
						return PushStyleVar("Alpha", 1, function() -- 1663
							return Begin("Content", windowFlags, function() -- 1664
								local DemoViewWidth <const> = 220 -- 1665
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1666
								if filterText then -- 1667
									filterText = filterText:lower() -- 1667
								end -- 1667
								if App.platform == "Emscripten" then -- 1668
									Dora.globals.webProjects.draw(zh, themeColor) -- 1669
									allEntries.anyEntryMatched = true -- 1670
								end -- 1668
								if #gamesInDev > 0 then -- 1671
									if _anon_func_10() then -- 1672
										if windowsExport.busy then -- 1673
											ImGui.TextDisabled(zh and "正在导出 Windows 游戏…" or "Exporting Windows game…") -- 1673
										end -- 1673
										if windowsExport.message then -- 1674
											TextWrapped(windowsExport.message) -- 1674
										end -- 1674
										local popup = zh and "下载 Windows 导出模板###windows-export-template" or "Download Windows export template###windows-export-template" -- 1675
										do -- 1676
											local state = windowsExport.template -- 1676
											if state then -- 1676
												if not state.opened then -- 1677
													state.opened = true -- 1678
													ImGui.OpenPopup(popup) -- 1679
												end -- 1677
											end -- 1676
										end -- 1676
										ImGui.BeginPopupModal(popup, { -- 1680
											"AlwaysAutoResize" -- 1680
										}, function() -- 1680
											local state = windowsExport.template -- 1681
											if state then -- 1681
												TextWrapped("Dora " .. tostring(App.version)) -- 1682
												local sourceLabel -- 1683
												sourceLabel = function(s) -- 1683
													return s == "AtomGit" and "AtomGit (Git LFS)" or "GitHub (HTTP)" -- 1683
												end -- 1683
												if state.source then -- 1684
													TextWrapped(sourceLabel(state.source)) -- 1685
													local phase -- 1686
													if state.progress >= 0.95 then -- 1686
														phase = zh and "正在解压模板…" or "Extracting template…" -- 1687
													elseif state.progress >= 0.9 then -- 1688
														phase = zh and "正在校验模板…" or "Verifying template…" -- 1689
													end -- 1686
													return ImGui.ProgressBar(state.progress, Vec2(300, 22), phase) -- 1690
												else -- 1692
													if state.errorMessage then -- 1692
														ImGui.BeginChild("##template-error", Vec2(math.min(420, width - 40), ImGui.GetTextLineHeightWithSpacing() * 3), function() -- 1693
															return TextWrapped(state.errorMessage) -- 1694
														end) -- 1693
														TextWrapped(zh and "请选择下载源重试。" or "Choose a source to retry.") -- 1695
													else -- 1697
														TextWrapped(zh and "请选择模板下载源。" or "Choose a download source.") -- 1697
													end -- 1692
													local updateSourcesForLocale = oldRequire("Script.Tools.SelfUpdater.UpdateSync").updateSourcesForLocale -- 1698
													local _list_0 = updateSourcesForLocale(App.locale) -- 1699
													for _index_0 = 1, #_list_0 do -- 1699
														local source = _list_0[_index_0] -- 1699
														if Button(sourceLabel(source)) then -- 1700
															state.source = source -- 1700
														end -- 1700
														SameLine() -- 1701
													end -- 1699
													if Button(zh and "取消" or "Cancel") then -- 1702
														state.canceled = true -- 1703
														return ImGui.CloseCurrentPopup() -- 1704
													end -- 1702
												end -- 1684
											else -- 1706
												return ImGui.CloseCurrentPopup() -- 1706
											end -- 1681
										end) -- 1680
									end -- 1672
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1707
									Columns(columns, false) -- 1708
									local realViewWidth = GetColumnWidth() - 50 -- 1709
									for _index_0 = 1, #gamesInDev do -- 1710
										local game = gamesInDev[_index_0] -- 1710
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1711
										local displayName -- 1720
										if repo then -- 1720
											if zh then -- 1721
												displayName = repo.title.zh -- 1721
											else -- 1721
												displayName = repo.title.en -- 1721
											end -- 1721
										end -- 1720
										if displayName == nil then -- 1722
											displayName = gameName -- 1722
										end -- 1722
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1723
											allEntries.anyEntryMatched = true -- 1724
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1725
											SameLine() -- 1726
											if allEntries.importFocusedFile == fileName then -- 1727
												PushStyleColor("Text", themeColor, function() -- 1728
													return TextWrapped(displayName) -- 1728
												end) -- 1728
											else -- 1730
												TextWrapped(displayName) -- 1730
											end -- 1727
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1731
												ImGui.SetScrollHereY(0.5) -- 1732
												allEntries.importReveal = false -- 1733
											end -- 1731
											if columns > 1 then -- 1734
												if bannerFile and bannerTex then -- 1735
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1736
													local displayWidth <const> = realViewWidth -- 1737
													texHeight = displayWidth * texHeight / texWidth -- 1738
													texWidth = displayWidth -- 1739
													Dummy(Vec2.zero) -- 1740
													SameLine() -- 1741
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1742
												end -- 1735
												if game.needsBuild then -- 1743
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1744
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1745
													enterDemoEntry(game) -- 1746
												end -- 1743
											else -- 1748
												if bannerFile and bannerTex then -- 1748
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1749
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1750
													local sizing = 0.8 -- 1751
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1752
													texWidth = displayWidth * sizing -- 1753
													if texWidth > 500 then -- 1754
														sizing = 0.6 -- 1755
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1756
														texWidth = displayWidth * sizing -- 1757
													end -- 1754
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1758
													Dummy(Vec2(padding, 0)) -- 1759
													SameLine() -- 1760
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1761
												end -- 1748
												if game.needsBuild then -- 1762
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1763
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1764
													enterDemoEntry(game) -- 1765
												end -- 1762
											end -- 1734
											if _anon_func_11() and not windowsExport.busy and not game.needsBuild then -- 1766
												if Button(tostring(zh and "导出 Windows ZIP" or "Export Windows ZIP") .. "##" .. tostring(fileName), Vec2(-1, 30)) then -- 1767
													allEntries.exportWindowsGame(game, displayName) -- 1768
												end -- 1767
											end -- 1766
											if #tests == 0 and #examples == 0 then -- 1769
												allEntries.thinSep() -- 1770
											end -- 1769
											NextColumn() -- 1771
										end -- 1723
										local showSep = false -- 1772
										if #examples > 0 then -- 1773
											local showExample = false -- 1774
											for _index_1 = 1, #examples do -- 1775
												local _des_0 = examples[_index_1] -- 1775
												local entryName = _des_0.entryName -- 1775
												if allEntries.match(entryName) then -- 1776
													showExample = true -- 1776
													break -- 1776
												end -- 1776
											end -- 1775
											if showExample then -- 1777
												showSep = true -- 1778
												Columns(1, false) -- 1779
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1780
												SameLine() -- 1781
												local opened -- 1782
												if (filterText ~= nil) then -- 1782
													opened = showExample -- 1782
												else -- 1782
													opened = false -- 1782
												end -- 1782
												if game.exampleOpen == nil then -- 1783
													game.exampleOpen = opened -- 1783
												end -- 1783
												SetNextItemOpen(game.exampleOpen) -- 1784
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1785
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1786
														Columns(maxColumns, false) -- 1787
														for _index_1 = 1, #examples do -- 1788
															local example = examples[_index_1] -- 1788
															local entryName = example.entryName -- 1789
															if not allEntries.match(entryName) then -- 1790
																goto _continue_0 -- 1790
															end -- 1790
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1791
																if Button(entryName, Vec2(-1, 40)) then -- 1792
																	enterDemoEntry(example) -- 1793
																end -- 1792
																return NextColumn() -- 1794
															end) -- 1791
															opened = true -- 1795
															::_continue_0:: -- 1789
														end -- 1788
													end) -- 1786
												end) -- 1785
												game.exampleOpen = opened -- 1796
											end -- 1777
										end -- 1773
										if #tests > 0 then -- 1797
											local showTest = false -- 1798
											for _index_1 = 1, #tests do -- 1799
												local _des_0 = tests[_index_1] -- 1799
												local entryName = _des_0.entryName -- 1799
												if allEntries.match(entryName) then -- 1800
													showTest = true -- 1800
													break -- 1800
												end -- 1800
											end -- 1799
											if showTest then -- 1801
												showSep = true -- 1802
												Columns(1, false) -- 1803
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1804
												SameLine() -- 1805
												local opened -- 1806
												if (filterText ~= nil) then -- 1806
													opened = showTest -- 1806
												else -- 1806
													opened = false -- 1806
												end -- 1806
												if game.testOpen == nil then -- 1807
													game.testOpen = opened -- 1807
												end -- 1807
												SetNextItemOpen(game.testOpen) -- 1808
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1809
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1810
														Columns(maxColumns, false) -- 1811
														for _index_1 = 1, #tests do -- 1812
															local test = tests[_index_1] -- 1812
															local entryName = test.entryName -- 1813
															if not allEntries.match(entryName) then -- 1814
																goto _continue_0 -- 1814
															end -- 1814
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1815
																if Button(entryName, Vec2(-1, 40)) then -- 1816
																	enterDemoEntry(test) -- 1817
																end -- 1816
																return NextColumn() -- 1818
															end) -- 1815
															opened = true -- 1819
															::_continue_0:: -- 1813
														end -- 1812
													end) -- 1810
												end) -- 1809
												game.testOpen = opened -- 1820
											end -- 1801
										end -- 1797
										if showSep then -- 1821
											Columns(1, false) -- 1822
											allEntries.thinSep() -- 1823
											Columns(columns, false) -- 1824
										end -- 1821
									end -- 1710
								end -- 1671
								if #doraTools > 0 then -- 1825
									local showTool = false -- 1826
									for _index_0 = 1, #doraTools do -- 1827
										local _des_0 = doraTools[_index_0] -- 1827
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1827
										local displayName -- 1828
										if repo then -- 1828
											if zh then -- 1829
												displayName = repo.title.zh -- 1829
											else -- 1829
												displayName = repo.title.en -- 1829
											end -- 1829
										end -- 1828
										if displayName == nil then -- 1830
											displayName = entryName -- 1830
										end -- 1830
										if allEntries.match(displayName) then -- 1831
											showTool = true -- 1831
											break -- 1831
										end -- 1831
									end -- 1827
									if not showTool then -- 1832
										goto endEntry -- 1832
									end -- 1832
									Columns(1, false) -- 1833
									TextColored(themeColor, "Dora SSR:") -- 1834
									SameLine() -- 1835
									Text(zh and "开发支持" or "Development Support") -- 1836
									Separator() -- 1837
									if #doraTools > 0 then -- 1838
										local opened -- 1839
										if (filterText ~= nil) then -- 1839
											opened = showTool -- 1839
										else -- 1839
											opened = false -- 1839
										end -- 1839
										SetNextItemOpen(toolOpen) -- 1840
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1841
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1842
												Columns(maxColumns, false) -- 1843
												for _index_0 = 1, #doraTools do -- 1844
													local tool = doraTools[_index_0] -- 1844
													local entryName, repo = tool.entryName, tool.repo -- 1845
													local displayName -- 1846
													if repo then -- 1846
														if zh then -- 1847
															displayName = repo.title.zh -- 1847
														else -- 1847
															displayName = repo.title.en -- 1847
														end -- 1847
													end -- 1846
													if displayName == nil then -- 1848
														displayName = entryName -- 1848
													end -- 1848
													if not allEntries.match(displayName) then -- 1849
														goto _continue_0 -- 1849
													end -- 1849
													if Button(displayName, Vec2(-1, 40)) then -- 1850
														enterDemoEntry(tool) -- 1851
													end -- 1850
													NextColumn() -- 1852
													::_continue_0:: -- 1845
												end -- 1844
												Columns(1, false) -- 1853
												opened = true -- 1854
											end) -- 1842
										end) -- 1841
										toolOpen = opened -- 1855
									end -- 1838
								end -- 1825
								::endEntry:: -- 1856
								if not allEntries.anyEntryMatched then -- 1857
									SetNextWindowBgAlpha(0) -- 1858
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1859
									Begin("Entries Not Found", displayWindowFlags, function() -- 1860
										Separator() -- 1861
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1862
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1863
										return Separator() -- 1864
									end) -- 1860
								end -- 1857
								Columns(1, false) -- 1865
								Dummy(Vec2(100, 80)) -- 1866
								return ScrollWhenDraggingOnVoid() -- 1867
							end) -- 1664
						end) -- 1663
					end) -- 1662
				end) -- 1661
			end) -- 1660
		end -- 1659
	end) -- 1553
end -- 1541
if not (App.platform == "Emscripten") then -- 1872
	local sceneModuleCache = moduleCache -- 1873
	moduleCache = { } -- 1874
	webStatus = oldRequire("Script.Dev.WebServer") -- 1875
	moduleCache = sceneModuleCache -- 1876
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1877
		thread(function() -- 1878
			wait(function() -- 1879
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1879
			end) -- 1879
			if App.webIDEEnabled then -- 1880
				return emit("AppWebView", "/ide/show", true) -- 1880
			end -- 1880
		end) -- 1878
	end -- 1877
end -- 1872
local _anon_func_12 = function(saved) -- 1903
	local _val_0 = saved.kind -- 1903
	return "local" == _val_0 or "discover" == _val_0 -- 1903
end -- 1903
local _anon_func_13 = function(saved) -- 1907
	local _val_0 = saved.activeTab -- 1907
	return "local" == _val_0 or "discover" == _val_0 -- 1907
end -- 1907
startMobileUI = function() -- 1882
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1883
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1884
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1885
	local getMobileFeedResources -- 1886
	do -- 1886
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1886
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1886
	end -- 1886
	local loadCachedCatalog -- 1887
	do -- 1887
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1887
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1887
	end -- 1887
	local getResourceInstallPath, getInstalledCatalogResource -- 1888
	do -- 1888
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1888
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1888
	end -- 1888
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1889
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1890
	local feedOptions = nil -- 1891
	local mobileLaunchErrors = { } -- 1892
	local withMobileLaunchErrors -- 1893
	withMobileLaunchErrors = function(items) -- 1893
		for _index_0 = 1, #items do -- 1894
			local item = items[_index_0] -- 1894
			item.launchError = mobileLaunchErrors[item.id] -- 1895
		end -- 1894
		return items -- 1896
	end -- 1893
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1897
	local loadRememberedMobileFeedState -- 1898
	loadRememberedMobileFeedState = function() -- 1898
		local raw = rememberedMobileFeedData -- 1899
		if not (type(raw) == "string" and raw ~= "") then -- 1900
			return -- 1900
		end -- 1900
		local ok, saved = pcall(json.decode, raw) -- 1901
		if not (ok and type(saved) == "table") then -- 1902
			return -- 1902
		end -- 1902
		if type(saved.id) == "string" and _anon_func_12(saved) then -- 1903
			local state = { -- 1904
				activeTab = saved.kind -- 1904
			} -- 1904
			state[saved.kind] = saved -- 1905
			return state -- 1906
		end -- 1903
		local state = { -- 1907
			activeTab = _anon_func_13(saved) and saved.activeTab or "local" -- 1907
		} -- 1907
		local _list_0 = { -- 1908
			"local", -- 1908
			"discover" -- 1908
		} -- 1908
		for _index_0 = 1, #_list_0 do -- 1908
			local kind = _list_0[_index_0] -- 1908
			local entry = saved[kind] -- 1909
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1910
				state[kind] = entry -- 1910
			end -- 1910
		end -- 1908
		return state -- 1911
	end -- 1898
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1912
		activeTab = "local" -- 1912
	} -- 1912
	local rememberMobileFeedEntry -- 1913
	rememberMobileFeedEntry = function(entry) -- 1913
		rememberedMobileFeedState.activeTab = entry.kind -- 1914
		rememberedMobileFeedState[entry.kind] = { -- 1916
			id = entry.id, -- 1916
			kind = entry.kind, -- 1917
			workDir = entry.workDir, -- 1918
			fileName = entry.fileName -- 1919
		} -- 1915
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1921
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1922
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1923
			rememberedMobileFeedData -- 1923
		}) -- 1923
	end -- 1913
	local restartMobileFeed -- 1924
	restartMobileFeed = function(entry) -- 1924
		if feedHost then -- 1925
			feedHost:removeFromParent(true) -- 1925
		end -- 1925
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1926
		local initialEntries = { } -- 1927
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1928
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1929
		feedOptions.initialEntries = initialEntries -- 1930
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1931
	end -- 1924
	local startMobilePlay -- 1932
	startMobilePlay = function(entry, resumeRemix) -- 1932
		if resumeRemix == nil then -- 1932
			resumeRemix = false -- 1932
		end -- 1932
		if HttpServer.wsConnectionCount > 0 then -- 1933
			return -- 1933
		end -- 1933
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1934
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1935
			if resumeRemix and remixHost and remixHost.parent then -- 1936
				remixHost.visible = true -- 1937
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1938
			else -- 1940
				restartMobileFeed(entry) -- 1940
			end -- 1936
			return -- 1941
		end -- 1934
		local originFeed = feedHost -- 1942
		local originRemix = resumeRemix and remixHost or nil -- 1943
		if originRemix then -- 1944
			originRemix.visible = false -- 1945
		else -- 1947
			if remixHost then -- 1947
				remixHost:removeFromParent(true) -- 1947
			end -- 1947
			remixHost = nil -- 1948
		end -- 1944
		mobileLaunchErrors[entry.id] = nil -- 1949
		entry.launchError = nil -- 1950
		local playActive = true -- 1951
		local playHost = nil -- 1952
		local restoreMobileFeed -- 1953
		restoreMobileFeed = function() -- 1953
			if not playActive then -- 1954
				return -- 1954
			end -- 1954
			playActive = false -- 1955
			if playHost and playHost.parent then -- 1957
				playHost:removeFromParent(true) -- 1957
			end -- 1957
			playHost = nil -- 1958
			allClear() -- 1959
			isInEntry = true -- 1960
			currentEntry = nil -- 1961
			if originRemix and originRemix.parent and mobileMode then -- 1962
				originRemix.visible = true -- 1963
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1964
			else -- 1966
				return restartMobileFeed(entry) -- 1966
			end -- 1962
		end -- 1953
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1968
			onExit = function() -- 1968
				return restoreMobileFeed() -- 1968
			end, -- 1968
			onRuntimeError = function() -- 1969
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1970
				return restoreMobileFeed() -- 1971
			end -- 1969
		})) -- 1967
		return thread(function() -- 1973
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1977
			if not playActive then -- 1978
				return -- 1978
			end -- 1978
			if success then -- 1979
				if originFeed and originFeed.parent then -- 1980
					originFeed.visible = false -- 1980
				end -- 1980
				return -- 1981
			end -- 1979
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1982
			return restoreMobileFeed() -- 1983
		end) -- 1973
	end -- 1932
	feedOptions = { -- 1985
		takeReceivedFile = function() -- 1985
			if allEntries.pendingPackagePath then -- 1986
				local path = allEntries.pendingPackagePath -- 1987
				allEntries.pendingPackagePath = nil -- 1988
				return path -- 1989
			end -- 1986
			return App:takeReceivedFile() -- 1990
		end, -- 1985
		onSwitchMode = function() -- 1991
			if HttpServer.wsConnectionCount == 0 then -- 1991
				allEntries.mobileControl.pendingUIMode = false -- 1991
			end -- 1991
		end, -- 1991
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1992
		getLocalEntries = function(importedProjectPath) -- 1993
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1994
			feedOptions.dirtyProjectPath = nil -- 1995
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1996
			local cached = loadCachedCatalog() -- 1997
			if cached.success and cached.snapshot then -- 1998
				for _index_0 = 1, #items do -- 1999
					local entry = items[_index_0] -- 1999
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 2000
					if resource then -- 2001
						entry.resource = resource -- 2002
						entry.catalogCommit = cached.snapshot.commit -- 2003
					end -- 2001
				end -- 1999
			end -- 1998
			return items -- 2004
		end, -- 1993
		syncDiscover = function(onProgress, onDone, force) -- 2005
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 2005
		end, -- 2005
		getDiscoverEntries = function() -- 2006
			local cached = loadCachedCatalog() -- 2007
			if not (cached.success and cached.snapshot) then -- 2008
				return { } -- 2008
			end -- 2008
			local items = { } -- 2009
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 2010
			for _index_0 = 1, #_list_0 do -- 2010
				local resource = _list_0[_index_0] -- 2010
				local installed = lifecycle.isMobileResourceReady(resource) -- 2011
				local installPath = getResourceInstallPath(resource.id) -- 2012
				items[#items + 1] = { -- 2014
					id = resource.id, -- 2014
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2015
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2016
					kind = "discover", -- 2017
					bannerFile = resource.bannerPath, -- 2018
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2019
					sourceUrl = resource.versions[1].sources[1].url, -- 2020
					workDir = installed and installPath or nil, -- 2021
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 2022
					installed = installed, -- 2023
					resource = resource, -- 2024
					catalogCommit = cached.snapshot.commit, -- 2025
					launchError = mobileLaunchErrors[resource.id] -- 2026
				} -- 2013
			end -- 2010
			return items -- 2028
		end, -- 2006
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2029
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2030
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2031
			end), repairIncomplete, isCanceled) -- 2030
		end, -- 2029
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2033
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2034
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2035
			end), isCanceled) -- 2034
		end, -- 2033
		createProject = function(name, language) -- 2037
			local result = projectCreate.createMobileProject(name, language) -- 2038
			if not result.success then -- 2039
				return result -- 2039
			end -- 2039
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2040
			for _index_0 = 1, #_list_0 do -- 2040
				local entry = _list_0[_index_0] -- 2040
				if entry.workDir == result.workDir then -- 2041
					return { -- 2042
						success = true, -- 2042
						entry = entry -- 2042
					} -- 2042
				end -- 2041
			end -- 2040
			return { -- 2043
				success = false, -- 2043
				error = "created-project-not-found" -- 2043
			} -- 2043
		end, -- 2037
		onPlay = function(entry) -- 2044
			return startMobilePlay(entry) -- 2044
		end, -- 2044
		onRemix = function(entry, createProject) -- 2045
			if HttpServer.wsConnectionCount > 0 then -- 2046
				return -- 2046
			end -- 2046
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2047
			local originFeed = feedHost -- 2048
			feedHost.visible = false -- 2049
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2051
				entry = entry, -- 2051
				createProject = createProject, -- 2052
				onProjectChanged = function(current) -- 2053
					feedOptions.dirtyProjectPath = current.workDir -- 2053
				end, -- 2053
				onBack = function() -- 2054
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2055
						if entry.workDir then -- 2056
							originFeed:emit("RestoreFeedEntry", entry) -- 2056
						end -- 2056
						originFeed.visible = true -- 2057
					end -- 2055
				end, -- 2054
				onPlay = function(current) -- 2058
					return startMobilePlay(current, true) -- 2058
				end -- 2058
			})) -- 2050
		end -- 2045
	} -- 1984
	return restartMobileFeed() -- 2061
end -- 1882
if mobileMode then -- 2063
	applyUIMode(true) -- 2063
end -- 2063
return _module_0 -- 1
