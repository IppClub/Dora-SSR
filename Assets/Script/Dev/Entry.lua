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
	return status -- 898
end -- 886
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 886
local _anon_func_3 = function(_with_0) -- 922
	local _val_0 = App.platform -- 922
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 922
end -- 922
local _anon_func_4 = function(_with_0) -- 956
	local _val_0 = App.platform -- 956
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 956
end -- 956
setupEventHandlers = function() -- 900
	local _with_0 = Director.postNode -- 901
	if App.platform == "Windows" then -- 902
		_with_0:gslot("AppURLHandlerState", function(state) -- 903
			allEntries.urlHandlerState = state -- 904
			if state == "missing" then -- 905
				return emit("AppURLHandler", "register") -- 905
			end -- 905
		end) -- 903
		emit("AppURLHandler", "query") -- 906
	end -- 902
	_with_0:onAppEvent(function(eventType) -- 907
		if "Quit" == eventType then -- 908
			quit = true -- 909
			allClear() -- 910
			return clearTempFiles() -- 911
		elseif "Shutdown" == eventType then -- 912
			return stop() -- 913
		end -- 907
	end) -- 907
	_with_0:onAppChange(function(settingName) -- 914
		if "Theme" == settingName then -- 915
			config.themeColor = App.themeColor:toARGB() -- 916
		elseif "Locale" == settingName then -- 917
			config.locale = App.locale -- 918
			updateLocale() -- 919
			return teal.clear(true) -- 920
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 921
			if _anon_func_3(_with_0) then -- 922
				if "FullScreen" == settingName then -- 924
					config.fullScreen = App.fullScreen -- 924
				elseif "Position" == settingName then -- 925
					local _obj_0 = App.winPosition -- 925
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 925
				elseif "Size" == settingName then -- 926
					local width, height -- 927
					do -- 927
						local _obj_0 = App.winSize -- 927
						width, height = _obj_0.width, _obj_0.height -- 927
					end -- 927
					config.winWidth = width -- 928
					config.winHeight = height -- 929
				end -- 923
			end -- 922
		end -- 914
	end) -- 914
	_with_0:onAppWS(function(event) -- 930
		if event.type == "Close" then -- 931
			if HttpServer.wsConnectionCount == 0 then -- 932
				updateEntries() -- 933
			end -- 932
			return -- 934
		end -- 931
		if not (event.type == "Receive") then -- 935
			return -- 935
		end -- 935
		local data = json.decode(event.msg) -- 936
		if not data then -- 937
			return -- 937
		end -- 937
		local _exp_0 = data.name -- 938
		if "SearchFiles" == _exp_0 then -- 939
			return handleSearchFiles(data) -- 940
		elseif "SearchFilesStop" == _exp_0 then -- 941
			if data.id == nil or data.id == activeSearchId then -- 942
				activeSearchId = 0 -- 943
			end -- 942
		end -- 938
	end) -- 930
	_with_0:slot("UpdateEntries", function() -- 944
		return updateEntries() -- 944
	end) -- 944
	_with_0:gslot("RepositoryImport", function(repository) -- 945
		return Director.systemScheduler:schedule(once(function() -- 946
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 947
				local importIDE = oldRequire("Dev.ImportIDE") -- 948
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 949
			end -- 947
			if mobileMode then -- 952
				clearMobileUI() -- 952
			end -- 952
			allClear() -- 953
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 956
				emit("AppWebView", "/ide/hide", false) -- 956
			end -- 956
			return enterEntryAsync({ -- 958
				entryName = "RepositoryImporter", -- 958
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 959
				runKind = "tool", -- 960
				argument = repository -- 961
			}) -- 957
		end)) -- 946
	end) -- 945
	_with_0:gslot("RepositoryImported", function() -- 963
		return updateEntries() -- 963
	end) -- 963
	_with_0:gslot("RepositoryImportDone", function() -- 964
		return Director.systemScheduler:schedule(once(function() -- 965
			stop() -- 966
			if allEntries.importRestoreIDE then -- 967
				allEntries.importRestoreIDE = false -- 968
				return emit("AppWebView", "/ide/show", true) -- 969
			end -- 967
		end)) -- 965
	end) -- 964
	_with_0:gslot("RepositoryImportReveal", function(file) -- 970
		return Director.systemScheduler:schedule(once(function() -- 971
			stop() -- 972
			updateEntries() -- 973
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 974
			allEntries.importReveal = true -- 975
		end)) -- 971
	end) -- 970
	return _with_0 -- 901
end -- 900
setupEventHandlers() -- 978
clearTempFiles() -- 979
local downloadFile -- 981
downloadFile = function(url, target) -- 981
	return Director.systemScheduler:schedule(once(function() -- 981
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 982
			if quit then -- 983
				return true -- 983
			end -- 983
			emit("AppWS", "Send", json.encode({ -- 985
				name = "Download", -- 985
				url = url, -- 985
				status = "downloading", -- 985
				progress = current / total -- 986
			})) -- 984
			return false -- 982
		end) -- 982
		return emit("AppWS", "Send", json.encode(success and { -- 989
			name = "Download", -- 989
			url = url, -- 989
			status = "completed", -- 989
			progress = 1.0 -- 990
		} or { -- 992
			name = "Download", -- 992
			url = url, -- 992
			status = "failed", -- 992
			progress = 0.0 -- 993
		})) -- 988
	end)) -- 981
end -- 981
_module_0["downloadFile"] = downloadFile -- 981
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1007
	if workDir == nil then -- 1007
		workDir = Path:getPath(file) -- 1007
	end -- 1007
	local _list_0 = GetProjectSearchPaths(workDir) -- 1008
	for _index_0 = 1, #_list_0 do -- 1008
		local directory = _list_0[_index_0] -- 1008
		Content:insertSearchPath(1, directory) -- 1009
	end -- 1008
	local result = require(file) -- 1010
	if "function" == type(result) then -- 1011
		result(entry.argument) -- 1011
	end -- 1011
	return nil -- 1012
end -- 1007
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1041
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1041
	label.alignment = "Left" -- 1042
	label.textWidth = width - fontSize -- 1043
	label.text = err -- 1044
	return label -- 1041
end -- 1041
enterEntryAsync = function(entry) -- 996
	allEntries.runId = allEntries.runId + 1 -- 997
	local launchRunId = allEntries.runId -- 998
	isInEntry = false -- 999
	App.idled = false -- 1000
	emit(Profiler.EventName, "ClearLoader") -- 1001
	currentEntry = entry -- 1002
	local file, workDir = entry.fileName, entry.workDir -- 1003
	sleep() -- 1004
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1005
		return false, "superseded" -- 1005
	end -- 1005
	return xpcall(_anon_func_5, function(msg) -- 1012
		local err = debug.traceback(msg) -- 1014
		Log("Error", err) -- 1015
		allClear() -- 1016
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1017
		local viewWidth, viewHeight -- 1018
		do -- 1018
			local _obj_0 = View.size -- 1018
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1018
		end -- 1018
		local width, height = viewWidth - 20, viewHeight - 20 -- 1019
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1020
		Director.ui:addChild((function() -- 1021
			local root = AlignNode() -- 1021
			do -- 1022
				local _obj_0 = App.bufferSize -- 1022
				width, height = _obj_0.width, _obj_0.height -- 1022
			end -- 1022
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1023
			root:onAppChange(function(settingName) -- 1024
				if settingName == "Size" then -- 1024
					do -- 1025
						local _obj_0 = App.bufferSize -- 1025
						width, height = _obj_0.width, _obj_0.height -- 1025
					end -- 1025
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1026
				end -- 1024
			end) -- 1024
			root:addChild((function() -- 1027
				local _with_0 = ScrollArea({ -- 1028
					width = width, -- 1028
					height = height, -- 1029
					paddingX = 0, -- 1030
					paddingY = 50, -- 1031
					viewWidth = height, -- 1032
					viewHeight = height -- 1033
				}) -- 1027
				root:onAlignLayout(function(w, h) -- 1035
					_with_0.position = Vec2(w / 2, h / 2) -- 1036
					w = w - 20 -- 1037
					h = h - 20 -- 1038
					_with_0.view.children.first.textWidth = w - fontSize -- 1039
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1040
				end) -- 1035
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1041
				return _with_0 -- 1027
			end)()) -- 1027
			return root -- 1021
		end)()) -- 1021
		return err -- 1045
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1006
end -- 996
_module_0["enterEntryAsync"] = enterEntryAsync -- 996
local enterDemoEntry -- 1047
enterDemoEntry = function(entry) -- 1047
	return thread(function() -- 1047
		return enterEntryAsync(entry) -- 1047
	end) -- 1047
end -- 1047
local reloadCurrentEntry -- 1049
reloadCurrentEntry = function() -- 1049
	if currentEntry then -- 1050
		allClear() -- 1051
		return enterDemoEntry(currentEntry) -- 1052
	end -- 1050
end -- 1049
Director.clearColor = Color(0xff1a1a1a) -- 1054
local descColor = Color(0xffa1a1a1) -- 1055
local extraOperations -- 1058
do -- 1058
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1059
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1060
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1061
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1062
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1063
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1064
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1065
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1066
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1067
	local ossLicenses = nil -- 1068
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1069
	local failedSetFolder = false -- 1070
	local statusFlags = { -- 1071
		"NoResize", -- 1071
		"NoMove", -- 1071
		"NoCollapse", -- 1071
		"AlwaysAutoResize", -- 1071
		"NoSavedSettings" -- 1071
	} -- 1071
	extraOperations = function() -- 1078
		local zh = useChinese -- 1079
		if isDesktop then -- 1080
			local alwaysOnTop = config.alwaysOnTop -- 1081
			do -- 1082
				local changed -- 1082
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1082
				if changed then -- 1082
					App.alwaysOnTop = alwaysOnTop -- 1083
					config.alwaysOnTop = alwaysOnTop -- 1084
				end -- 1082
			end -- 1082
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1085
			do -- 1086
				local changed -- 1086
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1086
				if changed then -- 1086
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1087
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1088
				end -- 1086
			end -- 1086
			SameLine() -- 1089
			TextColored(descColor, "(?)") -- 1090
			if IsItemHovered() then -- 1091
				BeginTooltip(function() -- 1092
					return PushTextWrapPos(360, function() -- 1093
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1094
					end) -- 1093
				end) -- 1092
			end -- 1091
		end -- 1080
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1109
		do -- 1113
			local changed -- 1113
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1113
			if changed then -- 1113
				config.showPreview = showPreview -- 1114
				updateEntries() -- 1115
				if not showPreview then -- 1116
					thread(function() -- 1117
						collectgarbage() -- 1118
						return Cache:removeUnused("Texture") -- 1119
					end) -- 1117
				end -- 1116
			end -- 1113
		end -- 1113
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1120
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1121
			if changed then -- 1121
				config.webIDEEnabled = webIDEEnabled -- 1122
				App.webIDEEnabled = webIDEEnabled -- 1123
			end -- 1121
		end -- 1120
		do -- 1124
			local themeColor = App.themeColor -- 1125
			local writablePath = config.writablePath -- 1126
			SeparatorText(zh and "工作目录" or "Workspace") -- 1127
			PushTextWrapPos(400, function() -- 1128
				return TextColored(themeColor, writablePath) -- 1129
			end) -- 1128
			if not isDesktop then -- 1130
				goto skipSetting -- 1130
			end -- 1130
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1131
			if Button(zh and "改变目录" or "Set Folder") then -- 1132
				chooseWorkspace(function(result) -- 1133
					if result.code == "INVALID_WORKSPACE" then -- 1134
						failedSetFolder = true -- 1134
					end -- 1134
				end) -- 1133
			end -- 1132
			if failedSetFolder then -- 1135
				failedSetFolder = false -- 1136
				OpenPopup(popupName) -- 1137
			end -- 1135
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1138
			BeginPopupModal(popupName, statusFlags, function() -- 1139
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1140
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1141
					return CloseCurrentPopup() -- 1142
				end -- 1141
			end) -- 1139
			SameLine() -- 1143
			if Button(zh and "使用默认" or "Use Default") then -- 1144
				setWorkspace(Content.appPath) -- 1145
			end -- 1144
			Separator() -- 1146
			::skipSetting:: -- 1147
		end -- 1124
		renderAgentStorage(zh) -- 1148
		if isOSSLicenseExist then -- 1149
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1150
				if not ossLicenses then -- 1151
					local licenseText = Content:load("LICENSES") -- 1152
					if licenseText then -- 1152
						local GSplit -- 1153
						do -- 1153
							local _obj_0 = require("Utils") -- 1153
							GSplit = _obj_0.GSplit -- 1153
						end -- 1153
						ossLicenses = { } -- 1154
						licenseText = licenseText:gsub("\r\n", "\n") -- 1155
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1156
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1157
							if name then -- 1157
								ossLicenses[#ossLicenses + 1] = { -- 1158
									name, -- 1158
									text -- 1158
								} -- 1158
							end -- 1157
						end -- 1156
					end -- 1152
				end -- 1151
				if ossLicenses then -- 1159
					OpenPopup(ossLicensePopup) -- 1159
				end -- 1159
			end -- 1150
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1160
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1161
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1162
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1163
				return BeginPopupModal(ossLicensePopup, true, { -- 1166
					"NoSavedSettings" -- 1166
				}, function() -- 1167
					for _index_0 = 1, #ossLicenses do -- 1168
						local _des_0 = ossLicenses[_index_0] -- 1168
						local firstLine, text = _des_0[1], _des_0[2] -- 1168
						local name, license = firstLine:match("(.+): (.+)") -- 1170
						if name then -- 1170
							TextColored(themeColor, name) -- 1171
							SameLine() -- 1172
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1173
								return TextWrapped(text) -- 1173
							end) -- 1173
						end -- 1170
					end -- 1168
				end) -- 1163
			end) -- 1163
		end -- 1149
		if not App.debugging then -- 1176
			return -- 1176
		end -- 1176
		return TreeNode(zh and "开发操作" or "Development", function() -- 1177
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1178
				OpenPopup("build") -- 1178
			end -- 1178
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1179
				return BeginPopup("build", function() -- 1179
					if Selectable(zh and "编译" or "Compile") then -- 1180
						doCompile(false) -- 1180
					end -- 1180
					Separator() -- 1181
					if Selectable(zh and "压缩" or "Minify") then -- 1182
						doCompile(true) -- 1182
					end -- 1182
					Separator() -- 1183
					if Selectable(zh and "清理" or "Clean") then -- 1184
						return doClean() -- 1184
					end -- 1184
				end) -- 1179
			end) -- 1179
			if isInEntry then -- 1185
				if waitForWebStart then -- 1186
					BeginDisabled(function() -- 1187
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1187
					end) -- 1187
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1188
					reloadDevEntry() -- 1189
				end -- 1186
			end -- 1185
			do -- 1190
				local changed -- 1190
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1190
				if changed then -- 1190
					View.scale = scaleContent and screenScale or 1 -- 1191
				end -- 1190
			end -- 1190
			do -- 1192
				local changed -- 1192
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1192
				if changed then -- 1192
					config.engineDev = engineDev -- 1193
				end -- 1192
			end -- 1192
			do -- 1194
				local changed -- 1194
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1194
				if changed then -- 1194
					config.webIDETourCompleted = webIDETourCompleted -- 1195
				end -- 1194
			end -- 1194
			if testingThread then -- 1196
				return BeginDisabled(function() -- 1197
					return Button(zh and "开始自动测试" or "Test automatically") -- 1197
				end) -- 1197
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1198
				testingThread = thread(function() -- 1199
					local _ <close> = setmetatable({ }, { -- 1200
						__close = function() -- 1200
							allClear() -- 1201
							testingThread = nil -- 1202
							isInEntry = true -- 1203
							currentEntry = nil -- 1204
							return print("Testing done!") -- 1205
						end -- 1200
					}) -- 1200
					for _, entry in ipairs(allEntries) do -- 1206
						allClear() -- 1207
						print("Start " .. tostring(entry.entryName)) -- 1208
						enterDemoEntry(entry) -- 1209
						sleep(2) -- 1210
						print("Stop " .. tostring(entry.entryName)) -- 1211
					end -- 1206
				end) -- 1199
			end -- 1196
		end) -- 1177
	end -- 1078
end -- 1058
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1213
local iconTex = nil -- 1214
Director.systemScheduler:schedule(once(function() -- 1215
	if Cache:loadAsync(icon) then -- 1215
		iconTex = Texture2D(icon) -- 1215
	end -- 1215
end)) -- 1215
local webStatus = nil -- 1217
local urlClicked = nil -- 1218
local authCode = string.format("%06d", math.random(0, 999999)) -- 1220
local authCodeExpiresAt = os.time() + 30.0 -- 1222
local invalidateAuthCode -- 1223
invalidateAuthCode = function() -- 1223
	authCode = string.format("%06d", math.random(0, 999999)) -- 1224
	authCodeExpiresAt = os.time() + 30.0 -- 1225
end -- 1223
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1223
local getAuthCode -- 1226
getAuthCode = function() -- 1226
	if os.time() >= authCodeExpiresAt then -- 1227
		invalidateAuthCode() -- 1227
	end -- 1227
	return authCode -- 1228
end -- 1226
_module_0["getAuthCode"] = getAuthCode -- 1226
local AuthSession -- 1230
do -- 1230
	local pending = nil -- 1231
	local session = nil -- 1232
	AuthSession = { -- 1234
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1234
			pending = { -- 1236
				sessionId = sessionId, -- 1236
				confirmCode = confirmCode, -- 1237
				expiresAt = expiresAt, -- 1238
				ttl = ttl, -- 1239
				approved = false -- 1240
			} -- 1235
		end, -- 1234
		getPending = function() -- 1242
			return pending -- 1242
		end, -- 1242
		approvePending = function(sessionId) -- 1244
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1245
				pending.approved = true -- 1246
				return true -- 1247
			end -- 1245
			return false -- 1248
		end, -- 1244
		clearPending = function() -- 1250
			pending = nil -- 1250
		end, -- 1250
		setSession = function(sessionId, sessionSecret) -- 1252
			session = { -- 1254
				sessionId = sessionId, -- 1254
				sessionSecret = sessionSecret -- 1255
			} -- 1253
		end, -- 1252
		getSession = function() -- 1257
			return session -- 1257
		end -- 1257
	} -- 1233
end -- 1230
_module_0["AuthSession"] = AuthSession -- 1230
local transparant = Color(0x0) -- 1260
local windowFlags = { -- 1261
	"NoTitleBar", -- 1261
	"NoResize", -- 1261
	"NoMove", -- 1261
	"NoCollapse", -- 1261
	"NoSavedSettings", -- 1261
	"NoFocusOnAppearing", -- 1261
	"NoBringToFrontOnFocus" -- 1261
} -- 1261
local statusFlags = { -- 1270
	"NoTitleBar", -- 1270
	"NoResize", -- 1270
	"NoMove", -- 1270
	"NoCollapse", -- 1270
	"AlwaysAutoResize", -- 1270
	"NoSavedSettings" -- 1270
} -- 1270
local displayWindowFlags = { -- 1278
	"NoDecoration", -- 1278
	"NoSavedSettings", -- 1278
	"NoMove", -- 1278
	"NoScrollWithMouse", -- 1278
	"AlwaysAutoResize", -- 1278
	"NoFocusOnAppearing" -- 1278
} -- 1278
local _anon_func_7 = function(allEntries, currentIndex) -- 1347
	if currentIndex > 1 then -- 1347
		return allEntries[currentIndex - 1] -- 1348
	else -- 1350
		return allEntries[#allEntries] -- 1350
	end -- 1347
end -- 1347
local _anon_func_8 = function(allEntries, currentIndex) -- 1354
	if currentIndex < #allEntries then -- 1354
		return allEntries[currentIndex + 1] -- 1355
	else -- 1357
		return allEntries[1] -- 1357
	end -- 1354
end -- 1354
local _anon_func_9 = function(allEntries) -- 1397
	local _val_0 = allEntries.urlHandlerState -- 1397
	return "other" == _val_0 or "error" == _val_0 -- 1397
end -- 1397
do -- 1287
	local gamepadInputWindowFlags = { -- 1288
		"NoDecoration", -- 1288
		"NoSavedSettings", -- 1288
		"NoMove", -- 1288
		"NoScrollbar", -- 1288
		"NoScrollWithMouse", -- 1288
		"NoFocusOnAppearing", -- 1288
		"NoBringToFrontOnFocus" -- 1288
	} -- 1288
	local initFooter = true -- 1297
	local gamepadInputFocused = false -- 1298
	footerWindow = threadLoop(function() -- 1299
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1300
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1301
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1302
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1303
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1304
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1305
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1306
		if mobileMode then -- 1307
			return -- 1307
		end -- 1307
		local zh = useChinese -- 1308
		if HttpServer.wsConnectionCount > 0 then -- 1309
			return -- 1310
		end -- 1309
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1311
			if App.platform == "Emscripten" then -- 1312
				stop() -- 1314
			else -- 1316
				allClear() -- 1316
				App.devMode = false -- 1317
				App:shutdown() -- 1318
			end -- 1312
		end -- 1311
		do -- 1319
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1320
			if ctrl and Keyboard:isKeyDown("Q") then -- 1321
				stop() -- 1322
			end -- 1321
			if ctrl and Keyboard:isKeyDown("Z") then -- 1323
				reloadCurrentEntry() -- 1324
			end -- 1323
			if ctrl and Keyboard:isKeyDown(",") then -- 1325
				if showFooter then -- 1326
					showStats = not showStats -- 1326
				else -- 1326
					showStats = true -- 1326
				end -- 1326
				showFooter = true -- 1327
				config.showFooter = showFooter -- 1328
				config.showStats = showStats -- 1329
			end -- 1325
			if ctrl and Keyboard:isKeyDown(".") then -- 1330
				if showFooter then -- 1331
					showConsole = not showConsole -- 1331
				else -- 1331
					showConsole = true -- 1331
				end -- 1331
				showFooter = true -- 1332
				config.showFooter = showFooter -- 1333
				config.showConsole = showConsole -- 1334
			end -- 1330
			if ctrl and Keyboard:isKeyDown("/") then -- 1335
				showFooter = not showFooter -- 1336
				config.showFooter = showFooter -- 1337
			end -- 1335
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1338
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1339
			local currentIndex = nil -- 1340
			for i, entry in ipairs(allEntries) do -- 1341
				if currentEntry == entry then -- 1342
					currentIndex = i -- 1343
				end -- 1342
			end -- 1341
			if left then -- 1344
				allClear() -- 1345
				if currentIndex == nil then -- 1346
					currentIndex = #allEntries + 1 -- 1346
				end -- 1346
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1347
			end -- 1344
			if right then -- 1351
				allClear() -- 1352
				if currentIndex == nil then -- 1353
					currentIndex = 0 -- 1353
				end -- 1353
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1354
			end -- 1351
		end -- 1319
		if not showEntry then -- 1358
			return -- 1358
		end -- 1358
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1360
			reloadDevEntry() -- 1364
		end -- 1360
		if initFooter then -- 1365
			initFooter = false -- 1366
		end -- 1365
		local width, height -- 1368
		do -- 1368
			local _obj_0 = App.visualSize -- 1368
			width, height = _obj_0.width, _obj_0.height -- 1368
		end -- 1368
		if isInEntry then -- 1369
			gamepadInputFocused = false -- 1370
		else -- 1372
			SetNextWindowBgAlpha(0.0) -- 1372
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1373
			SetNextWindowPos(Vec2.zero, "Always") -- 1374
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1375
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1376
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1377
						if not gamepadInputFocused then -- 1378
							SetWindowFocus("DoraGamepadInput") -- 1379
							gamepadInputFocused = true -- 1380
						end -- 1378
					end) -- 1377
				end) -- 1376
			end) -- 1375
		end -- 1369
		if isInEntry or showFooter then -- 1382
			SetNextWindowSize(Vec2(width, 50)) -- 1383
			SetNextWindowPos(Vec2(0, height - 50)) -- 1384
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1385
				return PushStyleVar("WindowRounding", 0, function() -- 1386
					return Begin("Footer", windowFlags, function() -- 1387
						Separator() -- 1388
						if iconTex then -- 1389
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1390
								showStats = not showStats -- 1391
								config.showStats = showStats -- 1392
							end -- 1390
							SameLine() -- 1393
						end -- 1389
						if Button(">_", Vec2(30, 30)) then -- 1394
							showConsole = not showConsole -- 1395
							config.showConsole = showConsole -- 1396
						end -- 1394
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1397
							SameLine() -- 1398
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1399
								emit("AppURLHandler", "register") -- 1400
							end -- 1399
						end -- 1397
						if isInEntry and updateState.available then -- 1401
							SameLine() -- 1402
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1403
								allClear() -- 1404
								enterDemoEntry({ -- 1406
									entryName = "SelfUpdater", -- 1406
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1407
								}) -- 1405
							end -- 1403
						end -- 1401
						if not isInEntry then -- 1408
							SameLine() -- 1409
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1410
							local currentIndex = nil -- 1411
							for i, entry in ipairs(allEntries) do -- 1412
								if currentEntry == entry then -- 1413
									currentIndex = i -- 1414
								end -- 1413
							end -- 1412
							if currentIndex then -- 1415
								if currentIndex > 1 then -- 1416
									SameLine() -- 1417
									if Button("<<", Vec2(30, 30)) then -- 1418
										allClear() -- 1419
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1420
									end -- 1418
								end -- 1416
								if currentIndex < #allEntries then -- 1421
									SameLine() -- 1422
									if Button(">>", Vec2(30, 30)) then -- 1423
										allClear() -- 1424
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1425
									end -- 1423
								end -- 1421
							end -- 1415
							SameLine() -- 1426
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1427
								reloadCurrentEntry() -- 1428
							end -- 1427
							if back then -- 1429
								allClear() -- 1430
								isInEntry = true -- 1431
								currentEntry = nil -- 1432
							end -- 1429
						end -- 1408
					end) -- 1387
				end) -- 1386
			end) -- 1385
		end -- 1382
		if isInEntry then -- 1434
			local showURL = true -- 1435
			local webIDEWidth -- 1436
			do -- 1436
				local base -- 1437
				if updateState.available then -- 1437
					base = 460 -- 1437
				else -- 1437
					base = 360 -- 1437
				end -- 1437
				local extra = 35 -- 1438
				webIDEWidth = base + extra -- 1439
			end -- 1436
			if width < webIDEWidth then -- 1440
				showURL = false -- 1440
			end -- 1440
			SetNextWindowBgAlpha(0.0) -- 1441
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1442
			Begin("Web IDE", displayWindowFlags, function() -- 1443
				local pending = AuthSession.getPending() -- 1444
				if pending and os.time() >= pending.expiresAt then -- 1445
					pending = nil -- 1445
				end -- 1445
				local hovered = false -- 1446
				if not pending and showURL then -- 1447
					do -- 1448
						local url -- 1448
						if webStatus ~= nil then -- 1448
							url = webStatus.url -- 1448
						end -- 1448
						if url then -- 1448
							if isDesktop and not config.fullScreen then -- 1449
								if urlClicked then -- 1450
									BeginDisabled(function() -- 1451
										return Button(url) -- 1451
									end) -- 1451
								elseif Button(url) then -- 1452
									urlClicked = once(function() -- 1453
										return sleep(5) -- 1453
									end) -- 1453
									App:openURL("http://localhost:8866") -- 1454
								end -- 1450
							else -- 1456
								TextColored(descColor, url) -- 1456
							end -- 1449
						else -- 1458
							TextColored(descColor, zh and '不可用' or 'not available') -- 1458
						end -- 1448
					end -- 1448
					hovered = IsItemHovered() -- 1459
				else -- 1461
					TextColored(descColor, "(?)") -- 1461
					hovered = IsItemHovered() -- 1462
				end -- 1447
				SameLine() -- 1463
				local themeColor = App.themeColor -- 1464
				if pending then -- 1465
					if not pending.approved then -- 1466
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1467
						local ttl = pending.ttl or 1 -- 1468
						PushStyleColor("Text", themeColor, function() -- 1469
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1470
							hovered = hovered or IsItemHovered() -- 1471
						end) -- 1469
						SameLine() -- 1472
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1473
							AuthSession.approvePending(pending.sessionId) -- 1474
						end -- 1473
						if hovered then -- 1475
							return BeginTooltip(function() -- 1476
								return PushTextWrapPos(280, function() -- 1477
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1478
								end) -- 1477
							end) -- 1476
						end -- 1475
					end -- 1466
				else -- 1480
					PushStyleColor("Text", themeColor, function() -- 1480
						local code = getAuthCode() -- 1481
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1482
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1483
						hovered = hovered or IsItemHovered() -- 1484
					end) -- 1480
					if hovered then -- 1485
						return BeginTooltip(function() -- 1486
							return PushTextWrapPos(280, function() -- 1487
								local url -- 1488
								if webStatus ~= nil then -- 1488
									url = webStatus.url -- 1488
								end -- 1488
								if url then -- 1488
									local address -- 1489
									if showURL then -- 1489
										address = "Web IDE" -- 1489
									else -- 1489
										address = url -- 1489
									end -- 1489
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1490
								else -- 1492
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1492
								end -- 1488
							end) -- 1487
						end) -- 1486
					end -- 1485
				end -- 1465
			end) -- 1443
		end -- 1434
		if not isInEntry then -- 1493
			SetNextWindowSize(Vec2(50, 50)) -- 1494
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1495
			PushStyleColor("WindowBg", transparant, function() -- 1496
				return Begin("Show", displayWindowFlags, function() -- 1496
					if width >= 370 then -- 1497
						local changed -- 1498
						changed, showFooter = Checkbox("##dev", showFooter) -- 1498
						if changed then -- 1498
							config.showFooter = showFooter -- 1499
						end -- 1498
					end -- 1497
				end) -- 1496
			end) -- 1496
		end -- 1493
		if isInEntry or showFooter then -- 1501
			if showStats then -- 1502
				PushStyleVar("WindowRounding", 0, function() -- 1503
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1504
					SetNextWindowSize(Vec2(0, height - 50)) -- 1505
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1506
					config.showStats = showStats -- 1507
				end) -- 1503
			end -- 1502
			if showConsole then -- 1508
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1509
				return PushStyleVar("WindowRounding", 6, function() -- 1510
					return ShowConsole() -- 1511
				end) -- 1510
			end -- 1508
		end -- 1501
	end) -- 1299
end -- 1287
do -- 1514
	local MaxWidth <const> = 960 -- 1515
	local toolOpen = false -- 1517
	local filterText = nil -- 1518
	allEntries.anyEntryMatched = false -- 1519
	allEntries.match = function(name) -- 1520
		local res = not filterText or name:lower():match(filterText) -- 1521
		if res then -- 1522
			allEntries.anyEntryMatched = true -- 1522
		end -- 1522
		return res -- 1523
	end -- 1520
	allEntries.thinSep = function() -- 1525
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1525
			return ImGui.SeparatorText("") -- 1525
		end) -- 1525
	end -- 1525
	local buildingCards = { } -- 1526
	local buildCardProject -- 1527
	buildCardProject = function(game) -- 1527
		local fileName = game.fileName -- 1528
		buildingCards[fileName] = true -- 1529
		game.buildError = nil -- 1530
		local fail -- 1531
		fail = function(message) -- 1531
			buildingCards[fileName] = nil -- 1532
			game.buildError = tostring(message) -- 1533
		end -- 1531
		return Director.systemScheduler:schedule(once(function() -- 1534
			sleep() -- 1535
			local ok, err = pcall(function() -- 1536
				local build = oldRequire("Agent.Tool.Build").build -- 1537
				local promise = build({ -- 1538
					workDir = game.projectPath, -- 1538
					path = ".", -- 1538
					singleProject = true -- 1538
				}) -- 1538
				local onBuilt -- 1539
				onBuilt = function(_, result) -- 1539
					if not result.success then -- 1540
						local _list_0 = (result.messages or { }) -- 1541
						for _index_0 = 1, #_list_0 do -- 1541
							local item = _list_0[_index_0] -- 1541
							if not item.success then -- 1542
								return fail(tostring(item.file) .. ": " .. tostring(item.message)) -- 1542
							end -- 1542
						end -- 1541
						return fail(result.message) -- 1543
					end -- 1540
					if not Content:exist(fileName .. ".lua") then -- 1544
						return fail(useChinese and "未生成入口文件。" or "The build did not produce the entry file.") -- 1545
					end -- 1544
					buildingCards[fileName] = nil -- 1546
					local _list_0 = allEntries.projectEntries -- 1547
					for _index_0 = 1, #_list_0 do -- 1547
						local entry = _list_0[_index_0] -- 1547
						if entry.needsBuild and not buildingCards[entry.fileName] and not entry.buildError and Content:exist(entry.fileName .. ".lua") then -- 1548
							allEntries.dirty[entry.projectPath] = true -- 1549
							allEntries.hasDirty = true -- 1550
						end -- 1548
					end -- 1547
					return allEntries.refreshDirtyProjects() -- 1551
				end -- 1539
				return promise["then"](promise, onBuilt, function(_, reason) -- 1552
					return fail(reason) -- 1552
				end) -- 1552
			end) -- 1536
			if not ok then -- 1553
				return fail(err) -- 1553
			end -- 1553
		end)) -- 1534
	end -- 1527
	entryWindow = threadLoop(function() -- 1555
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1556
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1557
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1558
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1559
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1560
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1561
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1562
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1563
		local connected = syncWebIDEControl() -- 1564
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1566
			if not allEntries.pendingPackagePath then -- 1567
				local path = App:takeReceivedFile() -- 1568
				if path ~= "" then -- 1569
					allEntries.pendingPackagePath = path -- 1569
				end -- 1569
			end -- 1567
			if allEntries.pendingPackagePath then -- 1570
				allEntries.mobileControl.pendingUIMode = true -- 1570
			end -- 1570
		end -- 1566
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1572
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1573
			allEntries.mobileControl.pendingUIMode = nil -- 1574
			applyUIMode(nextMode) -- 1575
		end -- 1572
		if mobileMode and not connected then -- 1576
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1577
				local _list_0 = getMobileFeedEntries() -- 1578
				for _index_0 = 1, #_list_0 do -- 1578
					local entry = _list_0[_index_0] -- 1578
					if entry.fileName == allEntries.importFocusedFile then -- 1579
						feedHost:emit("RestoreFeedEntry", entry) -- 1580
						allEntries.importReveal = false -- 1581
						break -- 1582
					end -- 1579
				end -- 1578
			end -- 1577
			if isInEntry and not feedHost then -- 1583
				applyUIMode(true) -- 1583
			end -- 1583
			return -- 1584
		end -- 1576
		if App.fpsLimited ~= config.fpsLimited then -- 1585
			config.fpsLimited = App.fpsLimited -- 1586
		end -- 1585
		if App.targetFPS ~= config.targetFPS then -- 1587
			config.targetFPS = App.targetFPS -- 1588
		end -- 1587
		if View.vsync ~= config.vsync then -- 1589
			config.vsync = View.vsync -- 1590
		end -- 1589
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1591
			config.fixedFPS = Director.scheduler.fixedFPS -- 1592
		end -- 1591
		if Director.profilerSending ~= config.webProfiler then -- 1593
			config.webProfiler = Director.profilerSending -- 1594
		end -- 1593
		if urlClicked then -- 1595
			local _, result = coroutine.resume(urlClicked) -- 1596
			if result then -- 1597
				coroutine.close(urlClicked) -- 1598
				urlClicked = nil -- 1599
			end -- 1597
		end -- 1595
		if not isInEntry then -- 1600
			return -- 1600
		end -- 1600
		local zh = useChinese -- 1601
		local themeColor = App.themeColor -- 1602
		if connected then -- 1603
			local width, height -- 1604
			do -- 1604
				local _obj_0 = App.visualSize -- 1604
				width, height = _obj_0.width, _obj_0.height -- 1604
			end -- 1604
			SetNextWindowBgAlpha(0.5) -- 1605
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1606
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1607
				Separator() -- 1608
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1609
				if iconTex then -- 1610
					Image(icon, Vec2(24, 24)) -- 1611
					SameLine() -- 1612
				end -- 1610
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1613
				TextColored(descColor, slogon) -- 1614
				return Separator() -- 1615
			end) -- 1607
			return -- 1616
		end -- 1603
		if not showEntry then -- 1617
			return -- 1617
		end -- 1617
		local fullWidth, height -- 1619
		do -- 1619
			local _obj_0 = App.visualSize -- 1619
			fullWidth, height = _obj_0.width, _obj_0.height -- 1619
		end -- 1619
		local width = math.min(MaxWidth, fullWidth) -- 1620
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1621
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1622
		SetNextWindowPos(Vec2.zero) -- 1623
		SetNextWindowBgAlpha(0) -- 1624
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1625
		do -- 1626
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1627
				return Begin("Dora Dev", windowFlags, function() -- 1628
					Dummy(Vec2(fullWidth - 20, 0)) -- 1629
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1630
					SameLine() -- 1631
					if Button(zh and "Go 模式" or "Go Mode") then -- 1632
						setUIMode("mobile") -- 1633
					end -- 1632
					if fullWidth >= 540 then -- 1634
						SameLine() -- 1635
						Dummy(Vec2(fullWidth - 540, 0)) -- 1636
						SameLine() -- 1637
						SetNextItemWidth(zh and -95 or -140) -- 1638
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1639
							"AutoSelectAll" -- 1639
						}) then -- 1639
							config.filter = filterBuf.text -- 1640
							allEntries.importFocusedFile = nil -- 1641
							allEntries.importReveal = false -- 1642
						end -- 1639
						SameLine() -- 1643
						if Button(zh and '下载' or 'Download') then -- 1644
							ImGui.OpenPopup("project-download") -- 1644
						end -- 1644
						ImGui.BeginPopup("project-download", function() -- 1645
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1646
								emit("RepositoryImport", nil) -- 1647
							end -- 1646
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1648
								allClear() -- 1649
								return enterDemoEntry({ -- 1651
									entryName = "ResourceDownloader", -- 1651
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1652
								}) -- 1650
							end -- 1648
						end) -- 1645
					end -- 1634
					return Separator() -- 1653
				end) -- 1628
			end) -- 1627
		end -- 1626
		allEntries.anyEntryMatched = false -- 1655
		SetNextWindowPos(Vec2(0, 50)) -- 1656
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1657
		local scrollbarSize <const> = 25 -- 1659
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1660
		do -- 1661
			return PushStyleColor("WindowBg", transparant, function() -- 1662
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1663
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1664
						return PushStyleVar("Alpha", 1, function() -- 1665
							return Begin("Content", windowFlags, function() -- 1666
								local DemoViewWidth <const> = 220 -- 1667
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1668
								if filterText then -- 1669
									filterText = filterText:lower() -- 1669
								end -- 1669
								if App.platform == "Emscripten" then -- 1670
									Dora.globals.webProjects.draw(zh, themeColor) -- 1671
									allEntries.anyEntryMatched = true -- 1672
								end -- 1670
								if #gamesInDev > 0 then -- 1673
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1674
									Columns(columns, false) -- 1675
									local realViewWidth = GetColumnWidth() - 50 -- 1676
									for _index_0 = 1, #gamesInDev do -- 1677
										local game = gamesInDev[_index_0] -- 1677
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1678
										local displayName -- 1687
										if repo then -- 1687
											if zh then -- 1688
												displayName = repo.title.zh -- 1688
											else -- 1688
												displayName = repo.title.en -- 1688
											end -- 1688
										end -- 1687
										if displayName == nil then -- 1689
											displayName = gameName -- 1689
										end -- 1689
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1690
											allEntries.anyEntryMatched = true -- 1691
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1692
											SameLine() -- 1693
											if allEntries.importFocusedFile == fileName then -- 1694
												PushStyleColor("Text", themeColor, function() -- 1695
													return TextWrapped(displayName) -- 1695
												end) -- 1695
											else -- 1697
												TextWrapped(displayName) -- 1697
											end -- 1694
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1698
												ImGui.SetScrollHereY(0.5) -- 1699
												allEntries.importReveal = false -- 1700
											end -- 1698
											if columns > 1 then -- 1701
												if bannerFile and bannerTex then -- 1702
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1703
													local displayWidth <const> = realViewWidth -- 1704
													texHeight = displayWidth * texHeight / texWidth -- 1705
													texWidth = displayWidth -- 1706
													Dummy(Vec2.zero) -- 1707
													SameLine() -- 1708
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1709
												end -- 1702
											else -- 1711
												if bannerFile and bannerTex then -- 1711
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1712
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1713
													local sizing = 0.8 -- 1714
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1715
													texWidth = displayWidth * sizing -- 1716
													if texWidth > 500 then -- 1717
														sizing = 0.6 -- 1718
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1719
														texWidth = displayWidth * sizing -- 1720
													end -- 1717
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1721
													Dummy(Vec2(padding, 0)) -- 1722
													SameLine() -- 1723
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1724
												end -- 1711
											end -- 1701
											if game.needsBuild then -- 1725
												if buildingCards[fileName] then -- 1726
													ImGui.BeginDisabled(function() -- 1727
														return Button(tostring(zh and "编译中…" or "Building…") .. "##" .. tostring(fileName), Vec2(-1, 40)) -- 1727
													end) -- 1727
												elseif Button(tostring(zh and "编译项目" or "Build Project") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1728
													buildCardProject(game) -- 1729
												elseif game.buildError then -- 1730
													TextWrapped(game.buildError) -- 1731
												end -- 1726
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1732
												enterDemoEntry(game) -- 1733
											end -- 1725
											if #tests == 0 and #examples == 0 then -- 1734
												allEntries.thinSep() -- 1735
											end -- 1734
											NextColumn() -- 1736
										end -- 1690
										local showSep = false -- 1737
										if #examples > 0 then -- 1738
											local showExample = false -- 1739
											for _index_1 = 1, #examples do -- 1740
												local _des_0 = examples[_index_1] -- 1740
												local entryName = _des_0.entryName -- 1740
												if allEntries.match(entryName) then -- 1741
													showExample = true -- 1741
													break -- 1741
												end -- 1741
											end -- 1740
											if showExample then -- 1742
												showSep = true -- 1743
												Columns(1, false) -- 1744
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1745
												SameLine() -- 1746
												local opened -- 1747
												if (filterText ~= nil) then -- 1747
													opened = showExample -- 1747
												else -- 1747
													opened = false -- 1747
												end -- 1747
												if game.exampleOpen == nil then -- 1748
													game.exampleOpen = opened -- 1748
												end -- 1748
												SetNextItemOpen(game.exampleOpen) -- 1749
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1750
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1751
														Columns(maxColumns, false) -- 1752
														for _index_1 = 1, #examples do -- 1753
															local example = examples[_index_1] -- 1753
															local entryName = example.entryName -- 1754
															if not allEntries.match(entryName) then -- 1755
																goto _continue_0 -- 1755
															end -- 1755
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1756
																if Button(entryName, Vec2(-1, 40)) then -- 1757
																	enterDemoEntry(example) -- 1758
																end -- 1757
																return NextColumn() -- 1759
															end) -- 1756
															opened = true -- 1760
															::_continue_0:: -- 1754
														end -- 1753
													end) -- 1751
												end) -- 1750
												game.exampleOpen = opened -- 1761
											end -- 1742
										end -- 1738
										if #tests > 0 then -- 1762
											local showTest = false -- 1763
											for _index_1 = 1, #tests do -- 1764
												local _des_0 = tests[_index_1] -- 1764
												local entryName = _des_0.entryName -- 1764
												if allEntries.match(entryName) then -- 1765
													showTest = true -- 1765
													break -- 1765
												end -- 1765
											end -- 1764
											if showTest then -- 1766
												showSep = true -- 1767
												Columns(1, false) -- 1768
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1769
												SameLine() -- 1770
												local opened -- 1771
												if (filterText ~= nil) then -- 1771
													opened = showTest -- 1771
												else -- 1771
													opened = false -- 1771
												end -- 1771
												if game.testOpen == nil then -- 1772
													game.testOpen = opened -- 1772
												end -- 1772
												SetNextItemOpen(game.testOpen) -- 1773
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1774
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1775
														Columns(maxColumns, false) -- 1776
														for _index_1 = 1, #tests do -- 1777
															local test = tests[_index_1] -- 1777
															local entryName = test.entryName -- 1778
															if not allEntries.match(entryName) then -- 1779
																goto _continue_0 -- 1779
															end -- 1779
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1780
																if Button(entryName, Vec2(-1, 40)) then -- 1781
																	enterDemoEntry(test) -- 1782
																end -- 1781
																return NextColumn() -- 1783
															end) -- 1780
															opened = true -- 1784
															::_continue_0:: -- 1778
														end -- 1777
													end) -- 1775
												end) -- 1774
												game.testOpen = opened -- 1785
											end -- 1766
										end -- 1762
										if showSep then -- 1786
											Columns(1, false) -- 1787
											allEntries.thinSep() -- 1788
											Columns(columns, false) -- 1789
										end -- 1786
									end -- 1677
								end -- 1673
								if #doraTools > 0 then -- 1790
									local showTool = false -- 1791
									for _index_0 = 1, #doraTools do -- 1792
										local _des_0 = doraTools[_index_0] -- 1792
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1792
										local displayName -- 1793
										if repo then -- 1793
											if zh then -- 1794
												displayName = repo.title.zh -- 1794
											else -- 1794
												displayName = repo.title.en -- 1794
											end -- 1794
										end -- 1793
										if displayName == nil then -- 1795
											displayName = entryName -- 1795
										end -- 1795
										if allEntries.match(displayName) then -- 1796
											showTool = true -- 1796
											break -- 1796
										end -- 1796
									end -- 1792
									if not showTool then -- 1797
										goto endEntry -- 1797
									end -- 1797
									Columns(1, false) -- 1798
									TextColored(themeColor, "Dora SSR:") -- 1799
									SameLine() -- 1800
									Text(zh and "开发支持" or "Development Support") -- 1801
									Separator() -- 1802
									if #doraTools > 0 then -- 1803
										local opened -- 1804
										if (filterText ~= nil) then -- 1804
											opened = showTool -- 1804
										else -- 1804
											opened = false -- 1804
										end -- 1804
										SetNextItemOpen(toolOpen) -- 1805
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1806
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1807
												Columns(maxColumns, false) -- 1808
												for _index_0 = 1, #doraTools do -- 1809
													local tool = doraTools[_index_0] -- 1809
													local entryName, repo = tool.entryName, tool.repo -- 1810
													local displayName -- 1811
													if repo then -- 1811
														if zh then -- 1812
															displayName = repo.title.zh -- 1812
														else -- 1812
															displayName = repo.title.en -- 1812
														end -- 1812
													end -- 1811
													if displayName == nil then -- 1813
														displayName = entryName -- 1813
													end -- 1813
													if not allEntries.match(displayName) then -- 1814
														goto _continue_0 -- 1814
													end -- 1814
													if Button(displayName, Vec2(-1, 40)) then -- 1815
														enterDemoEntry(tool) -- 1816
													end -- 1815
													NextColumn() -- 1817
													::_continue_0:: -- 1810
												end -- 1809
												Columns(1, false) -- 1818
												opened = true -- 1819
											end) -- 1807
										end) -- 1806
										toolOpen = opened -- 1820
									end -- 1803
								end -- 1790
								::endEntry:: -- 1821
								if not allEntries.anyEntryMatched then -- 1822
									SetNextWindowBgAlpha(0) -- 1823
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1824
									Begin("Entries Not Found", displayWindowFlags, function() -- 1825
										Separator() -- 1826
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1827
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1828
										return Separator() -- 1829
									end) -- 1825
								end -- 1822
								Columns(1, false) -- 1830
								Dummy(Vec2(100, 80)) -- 1831
								return ScrollWhenDraggingOnVoid() -- 1832
							end) -- 1666
						end) -- 1665
					end) -- 1664
				end) -- 1663
			end) -- 1662
		end -- 1661
	end) -- 1555
end -- 1514
if not (App.platform == "Emscripten") then -- 1837
	local sceneModuleCache = moduleCache -- 1838
	moduleCache = { } -- 1839
	webStatus = oldRequire("Script.Dev.WebServer") -- 1840
	moduleCache = sceneModuleCache -- 1841
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1842
		thread(function() -- 1843
			wait(function() -- 1844
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1844
			end) -- 1844
			if App.webIDEEnabled then -- 1845
				return emit("AppWebView", "/ide/show", true) -- 1845
			end -- 1845
		end) -- 1843
	end -- 1842
end -- 1837
local _anon_func_10 = function(saved) -- 1868
	local _val_0 = saved.kind -- 1868
	return "local" == _val_0 or "discover" == _val_0 -- 1868
end -- 1868
local _anon_func_11 = function(saved) -- 1872
	local _val_0 = saved.activeTab -- 1872
	return "local" == _val_0 or "discover" == _val_0 -- 1872
end -- 1872
local _anon_func_12 = function(webStatus) -- 2037
	if webStatus ~= nil then -- 2037
		return webStatus.url -- 2037
	end -- 2037
	return nil -- 2037
end -- 2037
startMobileUI = function() -- 1847
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1848
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1849
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1850
	local getMobileFeedResources -- 1851
	do -- 1851
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1851
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1851
	end -- 1851
	local loadCachedCatalog -- 1852
	do -- 1852
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1852
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1852
	end -- 1852
	local getResourceInstallPath, getInstalledCatalogResource -- 1853
	do -- 1853
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1853
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1853
	end -- 1853
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1854
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1855
	local feedOptions = nil -- 1856
	local mobileLaunchErrors = { } -- 1857
	local withMobileLaunchErrors -- 1858
	withMobileLaunchErrors = function(items) -- 1858
		for _index_0 = 1, #items do -- 1859
			local item = items[_index_0] -- 1859
			item.launchError = mobileLaunchErrors[item.id] -- 1860
		end -- 1859
		return items -- 1861
	end -- 1858
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1862
	local loadRememberedMobileFeedState -- 1863
	loadRememberedMobileFeedState = function() -- 1863
		local raw = rememberedMobileFeedData -- 1864
		if not (type(raw) == "string" and raw ~= "") then -- 1865
			return -- 1865
		end -- 1865
		local ok, saved = pcall(json.decode, raw) -- 1866
		if not (ok and type(saved) == "table") then -- 1867
			return -- 1867
		end -- 1867
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1868
			local state = { -- 1869
				activeTab = saved.kind -- 1869
			} -- 1869
			state[saved.kind] = saved -- 1870
			return state -- 1871
		end -- 1868
		local state = { -- 1872
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1872
		} -- 1872
		local _list_0 = { -- 1873
			"local", -- 1873
			"discover" -- 1873
		} -- 1873
		for _index_0 = 1, #_list_0 do -- 1873
			local kind = _list_0[_index_0] -- 1873
			local entry = saved[kind] -- 1874
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1875
				state[kind] = entry -- 1875
			end -- 1875
		end -- 1873
		return state -- 1876
	end -- 1863
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1877
		activeTab = "local" -- 1877
	} -- 1877
	local rememberMobileFeedEntry -- 1878
	rememberMobileFeedEntry = function(entry) -- 1878
		rememberedMobileFeedState.activeTab = entry.kind -- 1879
		rememberedMobileFeedState[entry.kind] = { -- 1881
			id = entry.id, -- 1881
			kind = entry.kind, -- 1882
			workDir = entry.workDir, -- 1883
			fileName = entry.fileName -- 1884
		} -- 1880
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1886
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1887
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1888
			rememberedMobileFeedData -- 1888
		}) -- 1888
	end -- 1878
	local restartMobileFeed -- 1889
	restartMobileFeed = function(entry) -- 1889
		if feedHost then -- 1890
			feedHost:removeFromParent(true) -- 1890
		end -- 1890
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1891
		local initialEntries = { } -- 1892
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1893
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1894
		feedOptions.initialEntries = initialEntries -- 1895
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1896
	end -- 1889
	local startMobilePlay -- 1897
	startMobilePlay = function(entry, resumeRemix) -- 1897
		if resumeRemix == nil then -- 1897
			resumeRemix = false -- 1897
		end -- 1897
		if HttpServer.wsConnectionCount > 0 then -- 1898
			return -- 1898
		end -- 1898
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1899
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1900
			if resumeRemix and remixHost and remixHost.parent then -- 1901
				remixHost.visible = true -- 1902
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1903
			else -- 1905
				restartMobileFeed(entry) -- 1905
			end -- 1901
			return -- 1906
		end -- 1899
		local originFeed = feedHost -- 1907
		local originRemix = resumeRemix and remixHost or nil -- 1908
		if originRemix then -- 1909
			originRemix.visible = false -- 1910
		else -- 1912
			if remixHost then -- 1912
				remixHost:removeFromParent(true) -- 1912
			end -- 1912
			remixHost = nil -- 1913
		end -- 1909
		mobileLaunchErrors[entry.id] = nil -- 1914
		entry.launchError = nil -- 1915
		local playActive = true -- 1916
		local playHost = nil -- 1917
		local restoreMobileFeed -- 1918
		restoreMobileFeed = function() -- 1918
			if not playActive then -- 1919
				return -- 1919
			end -- 1919
			playActive = false -- 1920
			if playHost and playHost.parent then -- 1922
				playHost:removeFromParent(true) -- 1922
			end -- 1922
			playHost = nil -- 1923
			allClear() -- 1924
			isInEntry = true -- 1925
			currentEntry = nil -- 1926
			if originRemix and originRemix.parent and mobileMode then -- 1927
				originRemix.visible = true -- 1928
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1929
			else -- 1931
				return restartMobileFeed(entry) -- 1931
			end -- 1927
		end -- 1918
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1933
			onExit = function() -- 1933
				return restoreMobileFeed() -- 1933
			end, -- 1933
			onRuntimeError = function() -- 1934
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1935
				return restoreMobileFeed() -- 1936
			end -- 1934
		})) -- 1932
		return thread(function() -- 1938
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1942
			if not playActive then -- 1943
				return -- 1943
			end -- 1943
			if success then -- 1944
				if originFeed and originFeed.parent then -- 1945
					originFeed.visible = false -- 1945
				end -- 1945
				return -- 1946
			end -- 1944
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1947
			return restoreMobileFeed() -- 1948
		end) -- 1938
	end -- 1897
	feedOptions = { -- 1950
		takeReceivedFile = function() -- 1950
			if allEntries.pendingPackagePath then -- 1951
				local path = allEntries.pendingPackagePath -- 1952
				allEntries.pendingPackagePath = nil -- 1953
				return path -- 1954
			end -- 1951
			return App:takeReceivedFile() -- 1955
		end, -- 1950
		onSwitchMode = function() -- 1956
			if HttpServer.wsConnectionCount == 0 then -- 1956
				allEntries.mobileControl.pendingUIMode = false -- 1956
			end -- 1956
		end, -- 1956
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1957
		getLocalEntries = function(importedProjectPath) -- 1958
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1959
			feedOptions.dirtyProjectPath = nil -- 1960
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1961
			local cached = loadCachedCatalog() -- 1962
			if cached.success and cached.snapshot then -- 1963
				for _index_0 = 1, #items do -- 1964
					local entry = items[_index_0] -- 1964
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1965
					if resource then -- 1966
						entry.resource = resource -- 1967
						entry.catalogCommit = cached.snapshot.commit -- 1968
					end -- 1966
				end -- 1964
			end -- 1963
			return items -- 1969
		end, -- 1958
		syncDiscover = function(onProgress, onDone, force) -- 1970
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1970
		end, -- 1970
		getDiscoverEntries = function() -- 1971
			local cached = loadCachedCatalog() -- 1972
			if not (cached.success and cached.snapshot) then -- 1973
				return { } -- 1973
			end -- 1973
			local items = { } -- 1974
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1975
			for _index_0 = 1, #_list_0 do -- 1975
				local resource = _list_0[_index_0] -- 1975
				local installed = lifecycle.isMobileResourceReady(resource) -- 1976
				local installPath = getResourceInstallPath(resource.id) -- 1977
				items[#items + 1] = { -- 1979
					id = resource.id, -- 1979
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1980
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 1981
					kind = "discover", -- 1982
					bannerFile = resource.bannerPath, -- 1983
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 1984
					sourceUrl = resource.versions[1].sources[1].url, -- 1985
					workDir = installed and installPath or nil, -- 1986
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 1987
					installed = installed, -- 1988
					resource = resource, -- 1989
					catalogCommit = cached.snapshot.commit, -- 1990
					launchError = mobileLaunchErrors[resource.id] -- 1991
				} -- 1978
			end -- 1975
			return items -- 1993
		end, -- 1971
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 1994
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 1995
				return onDone(result.success, result.entry, result.message, result.repairable) -- 1996
			end), repairIncomplete, isCanceled) -- 1995
		end, -- 1994
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 1998
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 1999
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2000
			end), isCanceled) -- 1999
		end, -- 1998
		createProject = function(name, language) -- 2002
			local result = projectCreate.createMobileProject(name, language) -- 2003
			if not result.success then -- 2004
				return result -- 2004
			end -- 2004
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2005
			for _index_0 = 1, #_list_0 do -- 2005
				local entry = _list_0[_index_0] -- 2005
				if entry.workDir == result.workDir then -- 2006
					return { -- 2007
						success = true, -- 2007
						entry = entry -- 2007
					} -- 2007
				end -- 2006
			end -- 2005
			return { -- 2008
				success = false, -- 2008
				error = "created-project-not-found" -- 2008
			} -- 2008
		end, -- 2002
		onPlay = function(entry) -- 2009
			return startMobilePlay(entry) -- 2009
		end, -- 2009
		onRemix = function(entry, createProject) -- 2010
			if HttpServer.wsConnectionCount > 0 then -- 2011
				return -- 2011
			end -- 2011
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2012
			local originFeed = feedHost -- 2013
			feedHost.visible = false -- 2014
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2016
				entry = entry, -- 2016
				createProject = createProject, -- 2017
				onProjectChanged = function(current) -- 2018
					feedOptions.dirtyProjectPath = current.workDir -- 2018
				end, -- 2018
				onBack = function() -- 2019
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2020
						if entry.workDir then -- 2021
							originFeed:emit("RestoreFeedEntry", entry) -- 2021
						end -- 2021
						originFeed.visible = true -- 2022
					end -- 2020
				end, -- 2019
				onPlay = function(current) -- 2023
					return startMobilePlay(current, true) -- 2023
				end -- 2023
			})) -- 2015
		end -- 2010
	} -- 1949
	if not (App.platform == "Emscripten") then -- 2026
		feedOptions.onOpenWebIDE = function() -- 2027
			if HttpServer.wsConnectionCount > 0 then -- 2028
				return -- 2028
			end -- 2028
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2029
			return trackMobileHost(panel.startMobileWebIDE({ -- 2031
				getState = function() -- 2031
					local code = getAuthCode() -- 2032
					local now = os.time() -- 2033
					local pending = AuthSession.getPending() -- 2034
					if pending and now >= pending.expiresAt then -- 2035
						pending = nil -- 2035
					end -- 2035
					return { -- 2037
						url = _anon_func_12(webStatus), -- 2037
						pin = code, -- 2038
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2039
						pending = pending -- 2040
					} -- 2036
				end, -- 2031
				approve = AuthSession.approvePending -- 2042
			})) -- 2030
		end -- 2027
	end -- 2026
	return restartMobileFeed() -- 2044
end -- 1847
if mobileMode then -- 2046
	applyUIMode(true) -- 2046
end -- 2046
return _module_0 -- 1
