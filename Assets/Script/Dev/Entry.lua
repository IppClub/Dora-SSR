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
	_with_0:gslot("RepositoryImportRun", function(file) -- 964
		return Director.systemScheduler:schedule(once(function() -- 965
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 966
				return -- 966
			end -- 966
			allEntries.importRestoreIDE = false -- 967
			allClear() -- 968
			return enterEntryAsync({ -- 969
				entryName = Path:getName(Path:getPath(file)), -- 969
				fileName = Path:replaceExt(file, ""), -- 969
				workDir = Path:getPath(file), -- 969
				runKind = "project" -- 969
			}) -- 969
		end)) -- 965
	end) -- 964
	_with_0:gslot("RepositoryImportDone", function() -- 970
		return Director.systemScheduler:schedule(once(function() -- 971
			stop() -- 972
			if allEntries.importRestoreIDE then -- 973
				allEntries.importRestoreIDE = false -- 974
				return emit("AppWebView", "/ide/show", true) -- 975
			end -- 973
		end)) -- 971
	end) -- 970
	_with_0:gslot("RepositoryImportReveal", function(file) -- 976
		return Director.systemScheduler:schedule(once(function() -- 977
			stop() -- 978
			updateEntries() -- 979
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 980
			allEntries.importReveal = true -- 981
		end)) -- 977
	end) -- 976
	return _with_0 -- 901
end -- 900
setupEventHandlers() -- 984
clearTempFiles() -- 985
local downloadFile -- 987
downloadFile = function(url, target) -- 987
	return Director.systemScheduler:schedule(once(function() -- 987
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 988
			if quit then -- 989
				return true -- 989
			end -- 989
			emit("AppWS", "Send", json.encode({ -- 991
				name = "Download", -- 991
				url = url, -- 991
				status = "downloading", -- 991
				progress = current / total -- 992
			})) -- 990
			return false -- 988
		end) -- 988
		return emit("AppWS", "Send", json.encode(success and { -- 995
			name = "Download", -- 995
			url = url, -- 995
			status = "completed", -- 995
			progress = 1.0 -- 996
		} or { -- 998
			name = "Download", -- 998
			url = url, -- 998
			status = "failed", -- 998
			progress = 0.0 -- 999
		})) -- 994
	end)) -- 987
end -- 987
_module_0["downloadFile"] = downloadFile -- 987
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1013
	if workDir == nil then -- 1013
		workDir = entry.projectPath or Path:getPath(file) -- 1013
	end -- 1013
	local _list_0 = GetProjectSearchPaths(workDir) -- 1014
	for _index_0 = 1, #_list_0 do -- 1014
		local directory = _list_0[_index_0] -- 1014
		Content:insertSearchPath(1, directory) -- 1015
	end -- 1014
	local result = require(file) -- 1016
	if "function" == type(result) then -- 1017
		result(entry.argument) -- 1017
	end -- 1017
	return nil -- 1018
end -- 1013
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1050
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1050
	label.alignment = "Left" -- 1051
	label.textWidth = width - fontSize -- 1052
	label.text = err -- 1053
	return label -- 1050
end -- 1050
enterEntryAsync = function(entry) -- 1002
	allEntries.runId = allEntries.runId + 1 -- 1003
	local launchRunId = allEntries.runId -- 1004
	isInEntry = false -- 1005
	App.idled = false -- 1006
	emit(Profiler.EventName, "ClearLoader") -- 1007
	currentEntry = entry -- 1008
	local file, workDir = entry.fileName, entry.workDir -- 1009
	sleep() -- 1010
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1011
		return false, "superseded" -- 1011
	end -- 1011
	local success, failure = xpcall(_anon_func_5, function(msg) -- 1018
		return debug.traceback(msg) -- 1020
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1012
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1021
		return false, "superseded" -- 1021
	end -- 1021
	if not success then -- 1022
		local err = failure -- 1023
		Log("Error", err) -- 1024
		allClear() -- 1025
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1026
		local viewWidth, viewHeight -- 1027
		do -- 1027
			local _obj_0 = View.size -- 1027
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1027
		end -- 1027
		local width, height = viewWidth - 20, viewHeight - 20 -- 1028
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1029
		Director.ui:addChild((function() -- 1030
			local root = AlignNode() -- 1030
			do -- 1031
				local _obj_0 = App.bufferSize -- 1031
				width, height = _obj_0.width, _obj_0.height -- 1031
			end -- 1031
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1032
			root:onAppChange(function(settingName) -- 1033
				if settingName == "Size" then -- 1033
					do -- 1034
						local _obj_0 = App.bufferSize -- 1034
						width, height = _obj_0.width, _obj_0.height -- 1034
					end -- 1034
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1035
				end -- 1033
			end) -- 1033
			root:addChild((function() -- 1036
				local _with_0 = ScrollArea({ -- 1037
					width = width, -- 1037
					height = height, -- 1038
					paddingX = 0, -- 1039
					paddingY = 50, -- 1040
					viewWidth = height, -- 1041
					viewHeight = height -- 1042
				}) -- 1036
				root:onAlignLayout(function(w, h) -- 1044
					_with_0.position = Vec2(w / 2, h / 2) -- 1045
					w = w - 20 -- 1046
					h = h - 20 -- 1047
					_with_0.view.children.first.textWidth = w - fontSize -- 1048
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1049
				end) -- 1044
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1050
				return _with_0 -- 1036
			end)()) -- 1036
			return root -- 1030
		end)()) -- 1030
	end -- 1022
	return success, failure -- 1054
end -- 1002
_module_0["enterEntryAsync"] = enterEntryAsync -- 1002
local enterDemoEntry -- 1056
enterDemoEntry = function(entry) -- 1056
	return thread(function() -- 1056
		return enterEntryAsync(entry) -- 1056
	end) -- 1056
end -- 1056
local reloadCurrentEntry -- 1058
reloadCurrentEntry = function() -- 1058
	if currentEntry then -- 1059
		allClear() -- 1060
		return enterDemoEntry(currentEntry) -- 1061
	end -- 1059
end -- 1058
Director.clearColor = Color(0xff1a1a1a) -- 1063
local descColor = Color(0xffa1a1a1) -- 1064
local extraOperations -- 1067
do -- 1067
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1068
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1069
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1070
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1071
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1072
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1073
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1074
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1075
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1076
	local ossLicenses = nil -- 1077
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1078
	local workspaceState = { -- 1079
		failedSetFolder = false, -- 1079
		copyPathFeedbackUntil = 0 -- 1079
	} -- 1079
	local statusFlags = { -- 1080
		"NoResize", -- 1080
		"NoMove", -- 1080
		"NoCollapse", -- 1080
		"AlwaysAutoResize", -- 1080
		"NoSavedSettings" -- 1080
	} -- 1080
	extraOperations = function() -- 1087
		local zh = useChinese -- 1088
		if isDesktop then -- 1089
			local alwaysOnTop = config.alwaysOnTop -- 1090
			do -- 1091
				local changed -- 1091
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1091
				if changed then -- 1091
					App.alwaysOnTop = alwaysOnTop -- 1092
					config.alwaysOnTop = alwaysOnTop -- 1093
				end -- 1091
			end -- 1091
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1094
			do -- 1095
				local changed -- 1095
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1095
				if changed then -- 1095
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1096
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1097
				end -- 1095
			end -- 1095
			SameLine() -- 1098
			TextColored(descColor, "(?)") -- 1099
			if IsItemHovered() then -- 1100
				BeginTooltip(function() -- 1101
					return PushTextWrapPos(360, function() -- 1102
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1103
					end) -- 1102
				end) -- 1101
			end -- 1100
		end -- 1089
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1118
		do -- 1122
			local changed -- 1122
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1122
			if changed then -- 1122
				config.showPreview = showPreview -- 1123
				updateEntries() -- 1124
				if not showPreview then -- 1125
					thread(function() -- 1126
						collectgarbage() -- 1127
						return Cache:removeUnused("Texture") -- 1128
					end) -- 1126
				end -- 1125
			end -- 1122
		end -- 1122
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1129
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1130
			if changed then -- 1130
				config.webIDEEnabled = webIDEEnabled -- 1131
				App.webIDEEnabled = webIDEEnabled -- 1132
			end -- 1130
		end -- 1129
		do -- 1133
			local themeColor = App.themeColor -- 1134
			local writablePath = config.writablePath -- 1135
			SeparatorText(zh and "工作目录" or "Workspace") -- 1136
			PushTextWrapPos(400, function() -- 1137
				return TextColored(themeColor, writablePath) -- 1138
			end) -- 1137
			if not isDesktop then -- 1139
				goto skipSetting -- 1139
			end -- 1139
			if Button(zh and "复制路径" or "Copy Path") then -- 1140
				App:setClipboardText(writablePath) -- 1141
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1142
			end -- 1140
			SameLine() -- 1143
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1144
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1145
					workspaceState.missingWorkspace = nil -- 1146
					if App.platform == "Windows" then -- 1147
						App:openURL(writablePath) -- 1148
					else -- 1150
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1150
							return string.format("%%%02X", char:byte()) -- 1150
						end) -- 1150
						App:openURL("file://" .. encodedPath) -- 1151
					end -- 1147
				else -- 1153
					workspaceState.missingWorkspace = writablePath -- 1153
				end -- 1145
			end -- 1144
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1154
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1155
			end -- 1154
			if workspaceState.missingWorkspace ~= writablePath then -- 1156
				workspaceState.missingWorkspace = nil -- 1156
			end -- 1156
			if workspaceState.missingWorkspace then -- 1157
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1158
			end -- 1157
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1159
			if Button(zh and "改变目录" or "Set Folder") then -- 1160
				chooseWorkspace(function(result) -- 1161
					if result.code == "INVALID_WORKSPACE" then -- 1162
						workspaceState.failedSetFolder = true -- 1162
					end -- 1162
				end) -- 1161
			end -- 1160
			if workspaceState.failedSetFolder then -- 1163
				workspaceState.failedSetFolder = false -- 1164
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
		end -- 1133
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
	end -- 1087
end -- 1067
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
local shutdownEngine -- 1314
shutdownEngine = function() -- 1314
	allClear() -- 1315
	App.devMode = false -- 1316
	return App:shutdown() -- 1317
end -- 1314
local _anon_func_7 = function(allEntries, currentIndex) -- 1378
	if currentIndex > 1 then -- 1378
		return allEntries[currentIndex - 1] -- 1379
	else -- 1381
		return allEntries[#allEntries] -- 1381
	end -- 1378
end -- 1378
local _anon_func_8 = function(allEntries, currentIndex) -- 1385
	if currentIndex < #allEntries then -- 1385
		return allEntries[currentIndex + 1] -- 1386
	else -- 1388
		return allEntries[1] -- 1388
	end -- 1385
end -- 1385
local _anon_func_9 = function(allEntries) -- 1428
	local _val_0 = allEntries.urlHandlerState -- 1428
	return "other" == _val_0 or "error" == _val_0 -- 1428
end -- 1428
do -- 1320
	local gamepadInputWindowFlags = { -- 1321
		"NoDecoration", -- 1321
		"NoSavedSettings", -- 1321
		"NoMove", -- 1321
		"NoScrollbar", -- 1321
		"NoScrollWithMouse", -- 1321
		"NoFocusOnAppearing", -- 1321
		"NoBringToFrontOnFocus" -- 1321
	} -- 1321
	local initFooter = true -- 1330
	local gamepadInputFocused = false -- 1331
	footerWindow = threadLoop(function() -- 1332
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1333
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1334
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1335
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1336
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1337
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1338
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1339
		if mobileMode then -- 1340
			return -- 1340
		end -- 1340
		local zh = useChinese -- 1341
		if HttpServer.wsConnectionCount > 0 then -- 1342
			return -- 1343
		end -- 1342
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1344
			if App.platform == "Emscripten" then -- 1345
				stop() -- 1347
			else -- 1349
				shutdownEngine() -- 1349
			end -- 1345
		end -- 1344
		do -- 1350
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1351
			if ctrl and Keyboard:isKeyDown("Q") then -- 1352
				stop() -- 1353
			end -- 1352
			if ctrl and Keyboard:isKeyDown("Z") then -- 1354
				reloadCurrentEntry() -- 1355
			end -- 1354
			if ctrl and Keyboard:isKeyDown(",") then -- 1356
				if showFooter then -- 1357
					showStats = not showStats -- 1357
				else -- 1357
					showStats = true -- 1357
				end -- 1357
				showFooter = true -- 1358
				config.showFooter = showFooter -- 1359
				config.showStats = showStats -- 1360
			end -- 1356
			if ctrl and Keyboard:isKeyDown(".") then -- 1361
				if showFooter then -- 1362
					showConsole = not showConsole -- 1362
				else -- 1362
					showConsole = true -- 1362
				end -- 1362
				showFooter = true -- 1363
				config.showFooter = showFooter -- 1364
				config.showConsole = showConsole -- 1365
			end -- 1361
			if ctrl and Keyboard:isKeyDown("/") then -- 1366
				showFooter = not showFooter -- 1367
				config.showFooter = showFooter -- 1368
			end -- 1366
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1369
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1370
			local currentIndex = nil -- 1371
			for i, entry in ipairs(allEntries) do -- 1372
				if currentEntry == entry then -- 1373
					currentIndex = i -- 1374
				end -- 1373
			end -- 1372
			if left then -- 1375
				allClear() -- 1376
				if currentIndex == nil then -- 1377
					currentIndex = #allEntries + 1 -- 1377
				end -- 1377
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1378
			end -- 1375
			if right then -- 1382
				allClear() -- 1383
				if currentIndex == nil then -- 1384
					currentIndex = 0 -- 1384
				end -- 1384
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1385
			end -- 1382
		end -- 1350
		if not showEntry then -- 1389
			return -- 1389
		end -- 1389
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1391
			reloadDevEntry() -- 1395
		end -- 1391
		if initFooter then -- 1396
			initFooter = false -- 1397
		end -- 1396
		local width, height -- 1399
		do -- 1399
			local _obj_0 = App.visualSize -- 1399
			width, height = _obj_0.width, _obj_0.height -- 1399
		end -- 1399
		if isInEntry then -- 1400
			gamepadInputFocused = false -- 1401
		else -- 1403
			SetNextWindowBgAlpha(0.0) -- 1403
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1404
			SetNextWindowPos(Vec2.zero, "Always") -- 1405
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1406
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1407
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1408
						if not gamepadInputFocused then -- 1409
							SetWindowFocus("DoraGamepadInput") -- 1410
							gamepadInputFocused = true -- 1411
						end -- 1409
					end) -- 1408
				end) -- 1407
			end) -- 1406
		end -- 1400
		if isInEntry or showFooter then -- 1413
			SetNextWindowSize(Vec2(width, 50)) -- 1414
			SetNextWindowPos(Vec2(0, height - 50)) -- 1415
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1416
				return PushStyleVar("WindowRounding", 0, function() -- 1417
					return Begin("Footer", windowFlags, function() -- 1418
						Separator() -- 1419
						if iconTex then -- 1420
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1421
								showStats = not showStats -- 1422
								config.showStats = showStats -- 1423
							end -- 1421
							SameLine() -- 1424
						end -- 1420
						if Button(">_", Vec2(30, 30)) then -- 1425
							showConsole = not showConsole -- 1426
							config.showConsole = showConsole -- 1427
						end -- 1425
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1428
							SameLine() -- 1429
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1430
								emit("AppURLHandler", "register") -- 1431
							end -- 1430
						end -- 1428
						if isInEntry and updateState.available then -- 1432
							SameLine() -- 1433
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1434
								allClear() -- 1435
								enterDemoEntry({ -- 1437
									entryName = "SelfUpdater", -- 1437
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1438
								}) -- 1436
							end -- 1434
						end -- 1432
						if not isInEntry then -- 1439
							SameLine() -- 1440
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1441
							local currentIndex = nil -- 1442
							for i, entry in ipairs(allEntries) do -- 1443
								if currentEntry == entry then -- 1444
									currentIndex = i -- 1445
								end -- 1444
							end -- 1443
							if currentIndex then -- 1446
								if currentIndex > 1 then -- 1447
									SameLine() -- 1448
									if Button("<<", Vec2(30, 30)) then -- 1449
										allClear() -- 1450
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1451
									end -- 1449
								end -- 1447
								if currentIndex < #allEntries then -- 1452
									SameLine() -- 1453
									if Button(">>", Vec2(30, 30)) then -- 1454
										allClear() -- 1455
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1456
									end -- 1454
								end -- 1452
							end -- 1446
							SameLine() -- 1457
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1458
								reloadCurrentEntry() -- 1459
							end -- 1458
							if back then -- 1460
								allClear() -- 1461
								isInEntry = true -- 1462
								currentEntry = nil -- 1463
							end -- 1460
						end -- 1439
					end) -- 1418
				end) -- 1417
			end) -- 1416
		end -- 1413
		if isInEntry then -- 1465
			local showURL = true -- 1466
			local webIDEWidth -- 1467
			do -- 1467
				local base -- 1468
				if updateState.available then -- 1468
					base = 460 -- 1468
				else -- 1468
					base = 360 -- 1468
				end -- 1468
				local extra = 35 -- 1469
				webIDEWidth = base + extra -- 1470
			end -- 1467
			if width < webIDEWidth then -- 1471
				showURL = false -- 1471
			end -- 1471
			SetNextWindowBgAlpha(0.0) -- 1472
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1473
			Begin("Web IDE", displayWindowFlags, function() -- 1474
				local pending = AuthSession.getPending() -- 1475
				if pending and os.time() >= pending.expiresAt then -- 1476
					pending = nil -- 1476
				end -- 1476
				local hovered = false -- 1477
				if not pending and showURL then -- 1478
					do -- 1479
						local url -- 1479
						if webStatus ~= nil then -- 1479
							url = webStatus.url -- 1479
						end -- 1479
						if url then -- 1479
							if isDesktop and not config.fullScreen then -- 1480
								if urlClicked then -- 1481
									BeginDisabled(function() -- 1482
										return Button(url) -- 1482
									end) -- 1482
								elseif Button(url) then -- 1483
									urlClicked = once(function() -- 1484
										return sleep(5) -- 1484
									end) -- 1484
									App:openURL("http://localhost:8866") -- 1485
								end -- 1481
							else -- 1487
								TextColored(descColor, url) -- 1487
							end -- 1480
						else -- 1489
							TextColored(descColor, zh and '不可用' or 'not available') -- 1489
						end -- 1479
					end -- 1479
					hovered = IsItemHovered() -- 1490
				else -- 1492
					TextColored(descColor, "(?)") -- 1492
					hovered = IsItemHovered() -- 1493
				end -- 1478
				SameLine() -- 1494
				local themeColor = App.themeColor -- 1495
				if pending then -- 1496
					if not pending.approved then -- 1497
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1498
						local ttl = pending.ttl or 1 -- 1499
						PushStyleColor("Text", themeColor, function() -- 1500
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1501
							hovered = hovered or IsItemHovered() -- 1502
						end) -- 1500
						SameLine() -- 1503
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1504
							AuthSession.approvePending(pending.sessionId) -- 1505
						end -- 1504
						if hovered then -- 1506
							return BeginTooltip(function() -- 1507
								return PushTextWrapPos(280, function() -- 1508
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1509
								end) -- 1508
							end) -- 1507
						end -- 1506
					end -- 1497
				else -- 1511
					PushStyleColor("Text", themeColor, function() -- 1511
						local code = getAuthCode() -- 1512
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1513
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1514
						hovered = hovered or IsItemHovered() -- 1515
					end) -- 1511
					if hovered then -- 1516
						return BeginTooltip(function() -- 1517
							return PushTextWrapPos(280, function() -- 1518
								local url -- 1519
								if webStatus ~= nil then -- 1519
									url = webStatus.url -- 1519
								end -- 1519
								if url then -- 1519
									local address -- 1520
									if showURL then -- 1520
										address = "Web IDE" -- 1520
									else -- 1520
										address = url -- 1520
									end -- 1520
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1521
								else -- 1523
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1523
								end -- 1519
							end) -- 1518
						end) -- 1517
					end -- 1516
				end -- 1496
			end) -- 1474
		end -- 1465
		if not isInEntry then -- 1524
			SetNextWindowSize(Vec2(50, 50)) -- 1525
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1526
			PushStyleColor("WindowBg", transparant, function() -- 1527
				return Begin("Show", displayWindowFlags, function() -- 1527
					if width >= 370 then -- 1528
						local changed -- 1529
						changed, showFooter = Checkbox("##dev", showFooter) -- 1529
						if changed then -- 1529
							config.showFooter = showFooter -- 1530
						end -- 1529
					end -- 1528
				end) -- 1527
			end) -- 1527
		end -- 1524
		if isInEntry or showFooter then -- 1532
			if showStats then -- 1533
				PushStyleVar("WindowRounding", 0, function() -- 1534
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1535
					SetNextWindowSize(Vec2(0, height - 50)) -- 1536
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1537
					config.showStats = showStats -- 1538
				end) -- 1534
			end -- 1533
			if showConsole then -- 1539
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1540
				return PushStyleVar("WindowRounding", 6, function() -- 1541
					return ShowConsole() -- 1542
				end) -- 1541
			end -- 1539
		end -- 1532
	end) -- 1332
end -- 1320
do -- 1545
	local MaxWidth <const> = 960 -- 1546
	local toolOpen = false -- 1548
	local filterText = nil -- 1549
	allEntries.anyEntryMatched = false -- 1550
	allEntries.match = function(name) -- 1551
		local res = not filterText or name:lower():match(filterText) -- 1552
		if res then -- 1553
			allEntries.anyEntryMatched = true -- 1553
		end -- 1553
		return res -- 1554
	end -- 1551
	allEntries.thinSep = function() -- 1556
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1556
			return ImGui.SeparatorText("") -- 1556
		end) -- 1556
	end -- 1556
	entryWindow = threadLoop(function() -- 1558
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1559
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1560
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1561
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1562
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1563
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1564
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1565
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1566
		local connected = syncWebIDEControl() -- 1567
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1569
			if not allEntries.pendingPackagePath then -- 1570
				local path = App:takeReceivedFile() -- 1571
				if path ~= "" then -- 1572
					allEntries.pendingPackagePath = path -- 1572
				end -- 1572
			end -- 1570
			if allEntries.pendingPackagePath then -- 1573
				allEntries.mobileControl.pendingUIMode = true -- 1573
			end -- 1573
		end -- 1569
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1575
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1576
			allEntries.mobileControl.pendingUIMode = nil -- 1577
			applyUIMode(nextMode) -- 1578
		end -- 1575
		if mobileMode and not connected then -- 1579
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1580
				local _list_0 = getMobileFeedEntries() -- 1581
				for _index_0 = 1, #_list_0 do -- 1581
					local entry = _list_0[_index_0] -- 1581
					if entry.fileName == allEntries.importFocusedFile then -- 1582
						feedHost:emit("RestoreFeedEntry", entry) -- 1583
						allEntries.importReveal = false -- 1584
						break -- 1585
					end -- 1582
				end -- 1581
			end -- 1580
			if isInEntry and not feedHost then -- 1586
				applyUIMode(true) -- 1586
			end -- 1586
			return -- 1587
		end -- 1579
		if App.fpsLimited ~= config.fpsLimited then -- 1588
			config.fpsLimited = App.fpsLimited -- 1589
		end -- 1588
		if App.targetFPS ~= config.targetFPS then -- 1590
			config.targetFPS = App.targetFPS -- 1591
		end -- 1590
		if View.vsync ~= config.vsync then -- 1592
			config.vsync = View.vsync -- 1593
		end -- 1592
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1594
			config.fixedFPS = Director.scheduler.fixedFPS -- 1595
		end -- 1594
		if Director.profilerSending ~= config.webProfiler then -- 1596
			config.webProfiler = Director.profilerSending -- 1597
		end -- 1596
		if urlClicked then -- 1598
			local _, result = coroutine.resume(urlClicked) -- 1599
			if result then -- 1600
				coroutine.close(urlClicked) -- 1601
				urlClicked = nil -- 1602
			end -- 1600
		end -- 1598
		if not isInEntry then -- 1603
			return -- 1603
		end -- 1603
		local zh = useChinese -- 1604
		local themeColor = App.themeColor -- 1605
		if connected then -- 1606
			local width, height -- 1607
			do -- 1607
				local _obj_0 = App.visualSize -- 1607
				width, height = _obj_0.width, _obj_0.height -- 1607
			end -- 1607
			SetNextWindowBgAlpha(0.5) -- 1608
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1609
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1610
				Separator() -- 1611
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1612
				if iconTex then -- 1613
					Image(icon, Vec2(24, 24)) -- 1614
					SameLine() -- 1615
				end -- 1613
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1616
				TextColored(descColor, slogon) -- 1617
				return Separator() -- 1618
			end) -- 1610
			return -- 1619
		end -- 1606
		if not showEntry then -- 1620
			return -- 1620
		end -- 1620
		local fullWidth, height -- 1622
		do -- 1622
			local _obj_0 = App.visualSize -- 1622
			fullWidth, height = _obj_0.width, _obj_0.height -- 1622
		end -- 1622
		local width = math.min(MaxWidth, fullWidth) -- 1623
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1624
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1625
		SetNextWindowPos(Vec2.zero) -- 1626
		SetNextWindowBgAlpha(0) -- 1627
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1628
		do -- 1629
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1630
				return Begin("Dora Dev", windowFlags, function() -- 1631
					Dummy(Vec2(fullWidth - 20, 0)) -- 1632
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1633
					SameLine() -- 1634
					if Button(zh and "Go 模式" or "Go Mode") then -- 1635
						setUIMode("mobile") -- 1636
					end -- 1635
					if fullWidth >= 540 then -- 1637
						SameLine() -- 1638
						Dummy(Vec2(fullWidth - 540, 0)) -- 1639
						SameLine() -- 1640
						SetNextItemWidth(zh and -95 or -140) -- 1641
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1642
							"AutoSelectAll" -- 1642
						}) then -- 1642
							config.filter = filterBuf.text -- 1643
							allEntries.importFocusedFile = nil -- 1644
							allEntries.importReveal = false -- 1645
						end -- 1642
						SameLine() -- 1646
						if Button(zh and '下载' or 'Download') then -- 1647
							ImGui.OpenPopup("project-download") -- 1647
						end -- 1647
						ImGui.BeginPopup("project-download", function() -- 1648
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1649
								emit("RepositoryImport", nil) -- 1650
							end -- 1649
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1651
								allClear() -- 1652
								return enterDemoEntry({ -- 1654
									entryName = "ResourceDownloader", -- 1654
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1655
								}) -- 1653
							end -- 1651
						end) -- 1648
					end -- 1637
					return Separator() -- 1656
				end) -- 1631
			end) -- 1630
		end -- 1629
		allEntries.anyEntryMatched = false -- 1658
		SetNextWindowPos(Vec2(0, 50)) -- 1659
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1660
		local scrollbarSize <const> = 25 -- 1662
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1663
		do -- 1664
			return PushStyleColor("WindowBg", transparant, function() -- 1665
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1666
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1667
						return PushStyleVar("Alpha", 1, function() -- 1668
							return Begin("Content", windowFlags, function() -- 1669
								local DemoViewWidth <const> = 220 -- 1670
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1671
								if filterText then -- 1672
									filterText = filterText:lower() -- 1672
								end -- 1672
								if App.platform == "Emscripten" then -- 1673
									Dora.globals.webProjects.draw(zh, themeColor) -- 1674
									allEntries.anyEntryMatched = true -- 1675
								end -- 1673
								if #gamesInDev > 0 then -- 1676
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1677
									Columns(columns, false) -- 1678
									local realViewWidth = GetColumnWidth() - 50 -- 1679
									for _index_0 = 1, #gamesInDev do -- 1680
										local game = gamesInDev[_index_0] -- 1680
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1681
										local displayName = getEntryTitle(game) -- 1689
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
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1726
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1727
												enterDemoEntry(game) -- 1728
											end -- 1725
											if #tests == 0 and #examples == 0 then -- 1729
												allEntries.thinSep() -- 1730
											end -- 1729
											NextColumn() -- 1731
										end -- 1690
										local showSep = false -- 1732
										if #examples > 0 then -- 1733
											local showExample = false -- 1734
											for _index_1 = 1, #examples do -- 1735
												local _des_0 = examples[_index_1] -- 1735
												local entryName = _des_0.entryName -- 1735
												if allEntries.match(entryName) then -- 1736
													showExample = true -- 1736
													break -- 1736
												end -- 1736
											end -- 1735
											if showExample then -- 1737
												showSep = true -- 1738
												Columns(1, false) -- 1739
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1740
												SameLine() -- 1741
												local opened -- 1742
												if (filterText ~= nil) then -- 1742
													opened = showExample -- 1742
												else -- 1742
													opened = false -- 1742
												end -- 1742
												if game.exampleOpen == nil then -- 1743
													game.exampleOpen = opened -- 1743
												end -- 1743
												SetNextItemOpen(game.exampleOpen) -- 1744
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1745
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1746
														Columns(maxColumns, false) -- 1747
														for _index_1 = 1, #examples do -- 1748
															local example = examples[_index_1] -- 1748
															local entryName = example.entryName -- 1749
															if not allEntries.match(entryName) then -- 1750
																goto _continue_0 -- 1750
															end -- 1750
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1751
																if Button(entryName, Vec2(-1, 40)) then -- 1752
																	enterDemoEntry(example) -- 1753
																end -- 1752
																return NextColumn() -- 1754
															end) -- 1751
															opened = true -- 1755
															::_continue_0:: -- 1749
														end -- 1748
													end) -- 1746
												end) -- 1745
												game.exampleOpen = opened -- 1756
											end -- 1737
										end -- 1733
										if #tests > 0 then -- 1757
											local showTest = false -- 1758
											for _index_1 = 1, #tests do -- 1759
												local _des_0 = tests[_index_1] -- 1759
												local entryName = _des_0.entryName -- 1759
												if allEntries.match(entryName) then -- 1760
													showTest = true -- 1760
													break -- 1760
												end -- 1760
											end -- 1759
											if showTest then -- 1761
												showSep = true -- 1762
												Columns(1, false) -- 1763
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1764
												SameLine() -- 1765
												local opened -- 1766
												if (filterText ~= nil) then -- 1766
													opened = showTest -- 1766
												else -- 1766
													opened = false -- 1766
												end -- 1766
												if game.testOpen == nil then -- 1767
													game.testOpen = opened -- 1767
												end -- 1767
												SetNextItemOpen(game.testOpen) -- 1768
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1769
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1770
														Columns(maxColumns, false) -- 1771
														for _index_1 = 1, #tests do -- 1772
															local test = tests[_index_1] -- 1772
															local entryName = test.entryName -- 1773
															if not allEntries.match(entryName) then -- 1774
																goto _continue_0 -- 1774
															end -- 1774
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1775
																if Button(entryName, Vec2(-1, 40)) then -- 1776
																	enterDemoEntry(test) -- 1777
																end -- 1776
																return NextColumn() -- 1778
															end) -- 1775
															opened = true -- 1779
															::_continue_0:: -- 1773
														end -- 1772
													end) -- 1770
												end) -- 1769
												game.testOpen = opened -- 1780
											end -- 1761
										end -- 1757
										if showSep then -- 1781
											Columns(1, false) -- 1782
											allEntries.thinSep() -- 1783
											Columns(columns, false) -- 1784
										end -- 1781
									end -- 1680
								end -- 1676
								if #doraTools > 0 then -- 1785
									local showTool = false -- 1786
									for _index_0 = 1, #doraTools do -- 1787
										local tool = doraTools[_index_0] -- 1787
										local displayName = getEntryTitle(tool) -- 1788
										if allEntries.match(displayName) then -- 1789
											showTool = true -- 1789
											break -- 1789
										end -- 1789
									end -- 1787
									if not showTool then -- 1790
										goto endEntry -- 1790
									end -- 1790
									Columns(1, false) -- 1791
									TextColored(themeColor, "Dora SSR:") -- 1792
									SameLine() -- 1793
									Text(zh and "开发支持" or "Development Support") -- 1794
									Separator() -- 1795
									if #doraTools > 0 then -- 1796
										local opened -- 1797
										if (filterText ~= nil) then -- 1797
											opened = showTool -- 1797
										else -- 1797
											opened = false -- 1797
										end -- 1797
										SetNextItemOpen(toolOpen) -- 1798
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1799
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1800
												Columns(maxColumns, false) -- 1801
												for _index_0 = 1, #doraTools do -- 1802
													local tool = doraTools[_index_0] -- 1802
													local displayName = getEntryTitle(tool) -- 1803
													if not allEntries.match(displayName) then -- 1804
														goto _continue_0 -- 1804
													end -- 1804
													if Button(displayName, Vec2(-1, 40)) then -- 1805
														enterDemoEntry(tool) -- 1806
													end -- 1805
													NextColumn() -- 1807
													::_continue_0:: -- 1803
												end -- 1802
												Columns(1, false) -- 1808
												opened = true -- 1809
											end) -- 1800
										end) -- 1799
										toolOpen = opened -- 1810
									end -- 1796
								end -- 1785
								::endEntry:: -- 1811
								if not allEntries.anyEntryMatched then -- 1812
									SetNextWindowBgAlpha(0) -- 1813
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1814
									Begin("Entries Not Found", displayWindowFlags, function() -- 1815
										Separator() -- 1816
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1817
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1818
										return Separator() -- 1819
									end) -- 1815
								end -- 1812
								Columns(1, false) -- 1820
								Dummy(Vec2(100, 80)) -- 1821
								return ScrollWhenDraggingOnVoid() -- 1822
							end) -- 1669
						end) -- 1668
					end) -- 1667
				end) -- 1666
			end) -- 1665
		end -- 1664
	end) -- 1558
end -- 1545
if not (App.platform == "Emscripten") then -- 1827
	local sceneModuleCache = moduleCache -- 1828
	moduleCache = { } -- 1829
	webStatus = oldRequire("Script.Dev.WebServer") -- 1830
	moduleCache = sceneModuleCache -- 1831
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1832
		thread(function() -- 1833
			wait(function() -- 1834
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1834
			end) -- 1834
			if App.webIDEEnabled then -- 1835
				return emit("AppWebView", "/ide/show", true) -- 1835
			end -- 1835
		end) -- 1833
	end -- 1832
end -- 1827
local _anon_func_10 = function(saved) -- 1858
	local _val_0 = saved.kind -- 1858
	return "local" == _val_0 or "discover" == _val_0 -- 1858
end -- 1858
local _anon_func_11 = function(saved) -- 1862
	local _val_0 = saved.activeTab -- 1862
	return "local" == _val_0 or "discover" == _val_0 -- 1862
end -- 1862
local _anon_func_12 = function(webStatus) -- 2057
	if webStatus ~= nil then -- 2057
		return webStatus.url -- 2057
	end -- 2057
	return nil -- 2057
end -- 2057
startMobileUI = function() -- 1837
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1838
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1839
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1840
	local getMobileFeedResources -- 1841
	do -- 1841
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1841
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1841
	end -- 1841
	local loadCachedCatalog -- 1842
	do -- 1842
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1842
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1842
	end -- 1842
	local getResourceInstallPath, getInstalledCatalogResource -- 1843
	do -- 1843
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1843
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1843
	end -- 1843
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1844
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1845
	local feedOptions = nil -- 1846
	local mobileLaunchErrors = { } -- 1847
	local withMobileLaunchErrors -- 1848
	withMobileLaunchErrors = function(items) -- 1848
		for _index_0 = 1, #items do -- 1849
			local item = items[_index_0] -- 1849
			item.launchError = mobileLaunchErrors[item.id] -- 1850
		end -- 1849
		return items -- 1851
	end -- 1848
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1852
	local loadRememberedMobileFeedState -- 1853
	loadRememberedMobileFeedState = function() -- 1853
		local raw = rememberedMobileFeedData -- 1854
		if not (type(raw) == "string" and raw ~= "") then -- 1855
			return -- 1855
		end -- 1855
		local ok, saved = pcall(json.decode, raw) -- 1856
		if not (ok and type(saved) == "table") then -- 1857
			return -- 1857
		end -- 1857
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1858
			local state = { -- 1859
				activeTab = saved.kind -- 1859
			} -- 1859
			state[saved.kind] = saved -- 1860
			return state -- 1861
		end -- 1858
		local state = { -- 1862
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1862
		} -- 1862
		local _list_0 = { -- 1863
			"local", -- 1863
			"discover" -- 1863
		} -- 1863
		for _index_0 = 1, #_list_0 do -- 1863
			local kind = _list_0[_index_0] -- 1863
			local entry = saved[kind] -- 1864
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1865
				state[kind] = entry -- 1865
			end -- 1865
		end -- 1863
		return state -- 1866
	end -- 1853
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1867
		activeTab = "local" -- 1867
	} -- 1867
	local rememberMobileFeedEntry -- 1868
	rememberMobileFeedEntry = function(entry) -- 1868
		rememberedMobileFeedState.activeTab = entry.kind -- 1869
		rememberedMobileFeedState[entry.kind] = { -- 1871
			id = entry.id, -- 1871
			kind = entry.kind, -- 1872
			workDir = entry.workDir, -- 1873
			fileName = entry.fileName -- 1874
		} -- 1870
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1876
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1877
		local data = rememberedMobileFeedData -- 1878
		return thread(function() -- 1879
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1879
				{ -- 1879
					data -- 1879
				} -- 1879
			}) -- 1879
		end) -- 1879
	end -- 1868
	local restartMobileFeed -- 1880
	restartMobileFeed = function(entry) -- 1880
		if feedHost then -- 1881
			feedHost:removeFromParent(true) -- 1881
		end -- 1881
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1882
		local initialEntries = { } -- 1883
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1884
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1885
		feedOptions.initialEntries = initialEntries -- 1886
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1887
	end -- 1880
	local startMobilePlay -- 1888
	startMobilePlay = function(entry, resumeRemix) -- 1888
		if resumeRemix == nil then -- 1888
			resumeRemix = false -- 1888
		end -- 1888
		if HttpServer.wsConnectionCount > 0 then -- 1889
			return -- 1889
		end -- 1889
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1890
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1891
			if resumeRemix and remixHost and remixHost.parent then -- 1892
				remixHost.visible = true -- 1893
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1894
			else -- 1896
				restartMobileFeed(entry) -- 1896
			end -- 1892
			return -- 1897
		end -- 1890
		local originFeed = feedHost -- 1898
		local originRemix = resumeRemix and remixHost or nil -- 1899
		if originRemix then -- 1900
			originRemix.visible = false -- 1901
		else -- 1903
			if remixHost then -- 1903
				remixHost:removeFromParent(true) -- 1903
			end -- 1903
			remixHost = nil -- 1904
		end -- 1900
		mobileLaunchErrors[entry.id] = nil -- 1905
		entry.launchError = nil -- 1906
		local playActive = true -- 1907
		local playHost = nil -- 1908
		local restoreMobileFeed -- 1909
		restoreMobileFeed = function() -- 1909
			if not playActive then -- 1910
				return -- 1910
			end -- 1910
			playActive = false -- 1911
			if playHost and playHost.parent then -- 1913
				playHost:removeFromParent(true) -- 1913
			end -- 1913
			playHost = nil -- 1914
			if not isInEntry then -- 1915
				allClear() -- 1915
			end -- 1915
			isInEntry = true -- 1916
			currentEntry = nil -- 1917
			if originRemix and originRemix.parent and mobileMode then -- 1918
				originRemix.visible = true -- 1919
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1920
			else -- 1922
				return restartMobileFeed(entry) -- 1922
			end -- 1918
		end -- 1909
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1924
			onExit = function() -- 1924
				return restoreMobileFeed() -- 1924
			end, -- 1924
			onRuntimeError = function() -- 1925
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1926
				return restoreMobileFeed() -- 1927
			end -- 1925
		})) -- 1923
		return thread(function() -- 1929
			local launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1933
			local runId = allEntries.runId + 1 -- 1934
			local success, err = enterEntryAsync(launchEntry) -- 1935
			if not playActive then -- 1936
				return -- 1936
			end -- 1936
			if success and not err then -- 1937
				local transition = oldRequire("Script.Dev.RunTransition") -- 1938
				success, err = transition.waitForFrameAsync({ -- 1939
					getCurrentEntryStatus = getCurrentEntryStatus -- 1939
				}, runId) -- 1939
			end -- 1937
			if not playActive then -- 1940
				return -- 1940
			end -- 1940
			if success and not err then -- 1941
				if originFeed and originFeed.parent then -- 1942
					originFeed.visible = false -- 1942
				end -- 1942
				return -- 1943
			end -- 1941
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1944
			return restoreMobileFeed() -- 1945
		end) -- 1929
	end -- 1888
	feedOptions = { -- 1947
		takeReceivedFile = function() -- 1947
			if allEntries.pendingPackagePath then -- 1948
				local path = allEntries.pendingPackagePath -- 1949
				allEntries.pendingPackagePath = nil -- 1950
				return path -- 1951
			end -- 1948
			return App:takeReceivedFile() -- 1952
		end, -- 1947
		onSwitchMode = function() -- 1953
			if HttpServer.wsConnectionCount == 0 then -- 1953
				allEntries.mobileControl.pendingUIMode = false -- 1953
			end -- 1953
		end, -- 1953
		onShutdown = shutdownEngine, -- 1954
		deleteProject = function(entry) -- 1955
			if not (HttpServer.wsConnectionCount == 0 and entry.kind == "local") then -- 1956
				return false -- 1956
			end -- 1956
			for _index_0 = 1, #gamesInDev do -- 1958
				local game = gamesInDev[_index_0] -- 1958
				local path = game.projectPath -- 1959
				if not (path == entry.workDir and game.fileName == entry.fileName) then -- 1960
					goto _continue_0 -- 1960
				end -- 1960
				local root = Path:resolveWithin(Content.writablePath, Content.writablePath) -- 1961
				local resolved = Path:resolveWithin(path, Content.writablePath) -- 1962
				if resolved == "" or resolved == root or not Content:isdir(path) then -- 1963
					return false -- 1963
				end -- 1963
				if Path:resolveWithin(resolved, Content.assetPath) ~= "" then -- 1964
					return false -- 1964
				end -- 1964
				local trash = Path(Content.writablePath, ".trash") -- 1965
				local target = Path(trash, tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(Path:getFilename(path))) -- 1967
				if Path:resolveWithin(target, Content.writablePath) == "" then -- 1968
					return false -- 1968
				end -- 1968
				if not (Content:isdir(trash) or Content:mkdir(trash)) then -- 1969
					return false -- 1969
				end -- 1969
				if Content:exist(target) then -- 1970
					return false -- 1970
				end -- 1970
				if not Content:move(path, target) then -- 1971
					return false -- 1971
				end -- 1971
				updateEntries() -- 1972
				do -- 1973
					return true -- 1973
				end -- 1973
				::_continue_0:: -- 1959
			end -- 1958
			return false -- 1974
		end, -- 1955
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1975
		getLocalEntries = function(importedProjectPath) -- 1976
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1977
			feedOptions.dirtyProjectPath = nil -- 1978
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1979
			local cached = loadCachedCatalog() -- 1980
			if cached.success and cached.snapshot then -- 1981
				for _index_0 = 1, #items do -- 1982
					local entry = items[_index_0] -- 1982
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1983
					if resource then -- 1984
						entry.resource = resource -- 1985
						entry.catalogCommit = cached.snapshot.commit -- 1986
					end -- 1984
				end -- 1982
			end -- 1981
			return items -- 1987
		end, -- 1976
		syncDiscover = function(onProgress, onDone, force) -- 1988
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1988
		end, -- 1988
		getDiscoverEntries = function() -- 1989
			local cached = loadCachedCatalog() -- 1990
			if not (cached.success and cached.snapshot) then -- 1991
				return { } -- 1991
			end -- 1991
			local items = { } -- 1992
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1993
			for _index_0 = 1, #_list_0 do -- 1993
				local resource = _list_0[_index_0] -- 1993
				local installed = lifecycle.isMobileResourceReady(resource) -- 1994
				local installPath = getResourceInstallPath(resource.id) -- 1995
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 1996
				items[#items + 1] = { -- 1998
					id = resource.id, -- 1998
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1999
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2000
					kind = "discover", -- 2001
					bannerFile = resource.bannerPath, -- 2002
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2003
					sourceUrl = resource.versions[1].sources[1].url, -- 2004
					workDir = installed and installPath or nil, -- 2005
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2006
					installed = installed, -- 2007
					importOnly = importOnly, -- 2008
					resource = resource, -- 2009
					catalogCommit = cached.snapshot.commit, -- 2010
					launchError = mobileLaunchErrors[resource.id] -- 2011
				} -- 1997
			end -- 1993
			return items -- 2013
		end, -- 1989
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2014
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2015
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2016
			end), repairIncomplete, isCanceled) -- 2015
		end, -- 2014
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2018
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2019
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2020
			end), isCanceled) -- 2019
		end, -- 2018
		createProject = function(name, language) -- 2022
			local result = projectCreate.createMobileProject(name, language) -- 2023
			if not result.success then -- 2024
				return result -- 2024
			end -- 2024
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2025
			for _index_0 = 1, #_list_0 do -- 2025
				local entry = _list_0[_index_0] -- 2025
				if entry.workDir == result.workDir then -- 2026
					return { -- 2027
						success = true, -- 2027
						entry = entry -- 2027
					} -- 2027
				end -- 2026
			end -- 2025
			return { -- 2028
				success = false, -- 2028
				error = "created-project-not-found" -- 2028
			} -- 2028
		end, -- 2022
		onPlay = function(entry) -- 2029
			return startMobilePlay(entry) -- 2029
		end, -- 2029
		onRemix = function(entry, createProject) -- 2030
			if HttpServer.wsConnectionCount > 0 then -- 2031
				return -- 2031
			end -- 2031
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2032
			local originFeed = feedHost -- 2033
			feedHost.visible = false -- 2034
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2036
				entry = entry, -- 2036
				createProject = createProject, -- 2037
				onProjectChanged = function(current) -- 2038
					feedOptions.dirtyProjectPath = current.workDir -- 2038
				end, -- 2038
				onBack = function() -- 2039
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2040
						if entry.workDir then -- 2041
							originFeed:emit("RestoreFeedEntry", entry) -- 2041
						end -- 2041
						originFeed.visible = true -- 2042
					end -- 2040
				end, -- 2039
				onPlay = function(current) -- 2043
					return startMobilePlay(current, true) -- 2043
				end -- 2043
			})) -- 2035
		end -- 2030
	} -- 1946
	if not (App.platform == "Emscripten") then -- 2046
		feedOptions.onOpenWebIDE = function() -- 2047
			if HttpServer.wsConnectionCount > 0 then -- 2048
				return -- 2048
			end -- 2048
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2049
			return trackMobileHost(panel.startMobileWebIDE({ -- 2051
				getState = function() -- 2051
					local code = getAuthCode() -- 2052
					local now = os.time() -- 2053
					local pending = AuthSession.getPending() -- 2054
					if pending and now >= pending.expiresAt then -- 2055
						pending = nil -- 2055
					end -- 2055
					return { -- 2057
						url = _anon_func_12(webStatus), -- 2057
						pin = code, -- 2058
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2059
						pending = pending -- 2060
					} -- 2056
				end, -- 2051
				approve = AuthSession.approvePending -- 2062
			})) -- 2050
		end -- 2047
	end -- 2046
	return restartMobileFeed() -- 2064
end -- 1837
if mobileMode then -- 2066
	applyUIMode(true) -- 2066
end -- 2066
return _module_0 -- 1
