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
local quit = false -- 832
local activeSearchId = 0 -- 834
local handleSearchFiles -- 836
handleSearchFiles = function(payload) -- 836
	if not payload then -- 837
		return -- 837
	end -- 837
	local id = payload.id -- 838
	if id == nil then -- 839
		return -- 839
	end -- 839
	activeSearchId = id -- 840
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 841
	if path == nil then -- 842
		path = "" -- 842
	end -- 842
	if exts == nil then -- 843
		exts = { } -- 843
	end -- 843
	if globs == nil then -- 844
		globs = { } -- 844
	end -- 844
	if extensionLevels == nil then -- 845
		extensionLevels = { } -- 845
	end -- 845
	if pattern == nil then -- 846
		pattern = "" -- 846
	end -- 846
	if pattern == "" then -- 848
		return -- 848
	end -- 848
	local useRegex = payload.useRegex == true -- 849
	local caseSensitive = payload.caseSensitive == true -- 850
	local includeContent = payload.includeContent ~= false -- 851
	local contentWindow = payload.contentWindow or 0 -- 852
	return Director.systemScheduler:schedule(once(function() -- 853
		local stopped = false -- 854
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 855
			if activeSearchId ~= id then -- 856
				stopped = true -- 857
				return true -- 858
			end -- 856
			emit("AppWS", "Send", json.encode({ -- 860
				name = "SearchFilesResult", -- 860
				id = id, -- 860
				result = result -- 860
			})) -- 859
			return false -- 862
		end) -- 855
		return emit("AppWS", "Send", json.encode({ -- 864
			name = "SearchFilesDone", -- 864
			id = id, -- 864
			stopped = stopped -- 864
		})) -- 863
	end)) -- 853
end -- 836
local stop -- 867
stop = function() -- 867
	if isInEntry then -- 868
		return false -- 868
	end -- 868
	allClear() -- 869
	isInEntry = true -- 870
	currentEntry = nil -- 871
	return true -- 872
end -- 867
_module_0["stop"] = stop -- 867
local getCurrentEntryStatus -- 874
getCurrentEntryStatus = function() -- 874
	local entry = currentEntry -- 875
	if not (entry and not isInEntry) then -- 876
		return { -- 876
			success = true, -- 876
			running = false, -- 876
			runId = allEntries.runId -- 876
		} -- 876
	end -- 876
	local status = { -- 878
		success = true, -- 878
		running = true, -- 879
		kind = entry.runKind or "file", -- 880
		runId = allEntries.runId, -- 881
		entryName = entry.entryName, -- 882
		fileName = entry.fileName -- 883
	} -- 877
	if entry.workDir then -- 884
		status.workDir = entry.workDir -- 884
	end -- 884
	if entry.projectRoot then -- 885
		status.projectRoot = entry.projectRoot -- 885
	end -- 885
	return status -- 886
end -- 874
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 874
local _anon_func_3 = function(_with_0) -- 910
	local _val_0 = App.platform -- 910
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 910
end -- 910
local _anon_func_4 = function(_with_0) -- 944
	local _val_0 = App.platform -- 944
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 944
end -- 944
setupEventHandlers = function() -- 888
	local _with_0 = Director.postNode -- 889
	if App.platform == "Windows" then -- 890
		_with_0:gslot("AppURLHandlerState", function(state) -- 891
			allEntries.urlHandlerState = state -- 892
			if state == "missing" then -- 893
				return emit("AppURLHandler", "register") -- 893
			end -- 893
		end) -- 891
		emit("AppURLHandler", "query") -- 894
	end -- 890
	_with_0:onAppEvent(function(eventType) -- 895
		if "Quit" == eventType then -- 896
			quit = true -- 897
			allClear() -- 898
			return clearTempFiles() -- 899
		elseif "Shutdown" == eventType then -- 900
			return stop() -- 901
		end -- 895
	end) -- 895
	_with_0:onAppChange(function(settingName) -- 902
		if "Theme" == settingName then -- 903
			config.themeColor = App.themeColor:toARGB() -- 904
		elseif "Locale" == settingName then -- 905
			config.locale = App.locale -- 906
			updateLocale() -- 907
			return teal.clear(true) -- 908
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 909
			if _anon_func_3(_with_0) then -- 910
				if "FullScreen" == settingName then -- 912
					config.fullScreen = App.fullScreen -- 912
				elseif "Position" == settingName then -- 913
					local _obj_0 = App.winPosition -- 913
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 913
				elseif "Size" == settingName then -- 914
					local width, height -- 915
					do -- 915
						local _obj_0 = App.winSize -- 915
						width, height = _obj_0.width, _obj_0.height -- 915
					end -- 915
					config.winWidth = width -- 916
					config.winHeight = height -- 917
				end -- 911
			end -- 910
		end -- 902
	end) -- 902
	_with_0:onAppWS(function(event) -- 918
		if event.type == "Close" then -- 919
			if HttpServer.wsConnectionCount == 0 then -- 920
				updateEntries() -- 921
			end -- 920
			return -- 922
		end -- 919
		if not (event.type == "Receive") then -- 923
			return -- 923
		end -- 923
		local data = json.decode(event.msg) -- 924
		if not data then -- 925
			return -- 925
		end -- 925
		local _exp_0 = data.name -- 926
		if "SearchFiles" == _exp_0 then -- 927
			return handleSearchFiles(data) -- 928
		elseif "SearchFilesStop" == _exp_0 then -- 929
			if data.id == nil or data.id == activeSearchId then -- 930
				activeSearchId = 0 -- 931
			end -- 930
		end -- 926
	end) -- 918
	_with_0:slot("UpdateEntries", function() -- 932
		return updateEntries() -- 932
	end) -- 932
	_with_0:gslot("RepositoryImport", function(repository) -- 933
		return Director.systemScheduler:schedule(once(function() -- 934
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 935
				local importIDE = oldRequire("Dev.ImportIDE") -- 936
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 937
			end -- 935
			if mobileMode then -- 940
				clearMobileUI() -- 940
			end -- 940
			allClear() -- 941
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 944
				emit("AppWebView", "/ide/hide", false) -- 944
			end -- 944
			return enterEntryAsync({ -- 946
				entryName = "RepositoryImporter", -- 946
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 947
				runKind = "tool", -- 948
				argument = repository -- 949
			}) -- 945
		end)) -- 934
	end) -- 933
	_with_0:gslot("RepositoryImported", function() -- 951
		return updateEntries() -- 951
	end) -- 951
	_with_0:gslot("RepositoryImportDone", function() -- 952
		return Director.systemScheduler:schedule(once(function() -- 953
			stop() -- 954
			if allEntries.importRestoreIDE then -- 955
				allEntries.importRestoreIDE = false -- 956
				return emit("AppWebView", "/ide/show", true) -- 957
			end -- 955
		end)) -- 953
	end) -- 952
	_with_0:gslot("RepositoryImportReveal", function(file) -- 958
		return Director.systemScheduler:schedule(once(function() -- 959
			stop() -- 960
			updateEntries() -- 961
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 962
			allEntries.importReveal = true -- 963
		end)) -- 959
	end) -- 958
	return _with_0 -- 889
end -- 888
setupEventHandlers() -- 966
clearTempFiles() -- 967
local downloadFile -- 969
downloadFile = function(url, target) -- 969
	return Director.systemScheduler:schedule(once(function() -- 969
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 970
			if quit then -- 971
				return true -- 971
			end -- 971
			emit("AppWS", "Send", json.encode({ -- 973
				name = "Download", -- 973
				url = url, -- 973
				status = "downloading", -- 973
				progress = current / total -- 974
			})) -- 972
			return false -- 970
		end) -- 970
		return emit("AppWS", "Send", json.encode(success and { -- 977
			name = "Download", -- 977
			url = url, -- 977
			status = "completed", -- 977
			progress = 1.0 -- 978
		} or { -- 980
			name = "Download", -- 980
			url = url, -- 980
			status = "failed", -- 980
			progress = 0.0 -- 981
		})) -- 976
	end)) -- 969
end -- 969
_module_0["downloadFile"] = downloadFile -- 969
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 995
	if workDir == nil then -- 995
		workDir = Path:getPath(file) -- 995
	end -- 995
	local _list_0 = GetProjectSearchPaths(workDir) -- 996
	for _index_0 = 1, #_list_0 do -- 996
		local directory = _list_0[_index_0] -- 996
		Content:insertSearchPath(1, directory) -- 997
	end -- 996
	local result = require(file) -- 998
	if "function" == type(result) then -- 999
		result(entry.argument) -- 999
	end -- 999
	return nil -- 1000
end -- 995
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1029
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1029
	label.alignment = "Left" -- 1030
	label.textWidth = width - fontSize -- 1031
	label.text = err -- 1032
	return label -- 1029
end -- 1029
enterEntryAsync = function(entry) -- 984
	allEntries.runId = allEntries.runId + 1 -- 985
	local launchRunId = allEntries.runId -- 986
	isInEntry = false -- 987
	App.idled = false -- 988
	emit(Profiler.EventName, "ClearLoader") -- 989
	currentEntry = entry -- 990
	local file, workDir = entry.fileName, entry.workDir -- 991
	sleep() -- 992
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 993
		return false, "superseded" -- 993
	end -- 993
	return xpcall(_anon_func_5, function(msg) -- 1000
		local err = debug.traceback(msg) -- 1002
		Log("Error", err) -- 1003
		allClear() -- 1004
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1005
		local viewWidth, viewHeight -- 1006
		do -- 1006
			local _obj_0 = View.size -- 1006
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1006
		end -- 1006
		local width, height = viewWidth - 20, viewHeight - 20 -- 1007
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1008
		Director.ui:addChild((function() -- 1009
			local root = AlignNode() -- 1009
			do -- 1010
				local _obj_0 = App.bufferSize -- 1010
				width, height = _obj_0.width, _obj_0.height -- 1010
			end -- 1010
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1011
			root:onAppChange(function(settingName) -- 1012
				if settingName == "Size" then -- 1012
					do -- 1013
						local _obj_0 = App.bufferSize -- 1013
						width, height = _obj_0.width, _obj_0.height -- 1013
					end -- 1013
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1014
				end -- 1012
			end) -- 1012
			root:addChild((function() -- 1015
				local _with_0 = ScrollArea({ -- 1016
					width = width, -- 1016
					height = height, -- 1017
					paddingX = 0, -- 1018
					paddingY = 50, -- 1019
					viewWidth = height, -- 1020
					viewHeight = height -- 1021
				}) -- 1015
				root:onAlignLayout(function(w, h) -- 1023
					_with_0.position = Vec2(w / 2, h / 2) -- 1024
					w = w - 20 -- 1025
					h = h - 20 -- 1026
					_with_0.view.children.first.textWidth = w - fontSize -- 1027
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1028
				end) -- 1023
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1029
				return _with_0 -- 1015
			end)()) -- 1015
			return root -- 1009
		end)()) -- 1009
		return err -- 1033
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 994
end -- 984
_module_0["enterEntryAsync"] = enterEntryAsync -- 984
local enterDemoEntry -- 1035
enterDemoEntry = function(entry) -- 1035
	return thread(function() -- 1035
		return enterEntryAsync(entry) -- 1035
	end) -- 1035
end -- 1035
local reloadCurrentEntry -- 1037
reloadCurrentEntry = function() -- 1037
	if currentEntry then -- 1038
		allClear() -- 1039
		return enterDemoEntry(currentEntry) -- 1040
	end -- 1038
end -- 1037
Director.clearColor = Color(0xff1a1a1a) -- 1042
local descColor = Color(0xffa1a1a1) -- 1043
local extraOperations -- 1046
do -- 1046
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1047
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1048
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1049
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1050
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1051
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1052
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1053
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1054
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1055
	local ossLicenses = nil -- 1056
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1057
	local failedSetFolder = false -- 1058
	local statusFlags = { -- 1059
		"NoResize", -- 1059
		"NoMove", -- 1059
		"NoCollapse", -- 1059
		"AlwaysAutoResize", -- 1059
		"NoSavedSettings" -- 1059
	} -- 1059
	extraOperations = function() -- 1066
		local zh = useChinese -- 1067
		if isDesktop then -- 1068
			local alwaysOnTop = config.alwaysOnTop -- 1069
			do -- 1070
				local changed -- 1070
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1070
				if changed then -- 1070
					App.alwaysOnTop = alwaysOnTop -- 1071
					config.alwaysOnTop = alwaysOnTop -- 1072
				end -- 1070
			end -- 1070
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1073
			do -- 1074
				local changed -- 1074
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1074
				if changed then -- 1074
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1075
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1076
				end -- 1074
			end -- 1074
			SameLine() -- 1077
			TextColored(descColor, "(?)") -- 1078
			if IsItemHovered() then -- 1079
				BeginTooltip(function() -- 1080
					return PushTextWrapPos(360, function() -- 1081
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1082
					end) -- 1081
				end) -- 1080
			end -- 1079
		end -- 1068
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1097
		do -- 1101
			local changed -- 1101
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1101
			if changed then -- 1101
				config.showPreview = showPreview -- 1102
				updateEntries() -- 1103
				if not showPreview then -- 1104
					thread(function() -- 1105
						collectgarbage() -- 1106
						return Cache:removeUnused("Texture") -- 1107
					end) -- 1105
				end -- 1104
			end -- 1101
		end -- 1101
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1108
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1109
			if changed then -- 1109
				config.webIDEEnabled = webIDEEnabled -- 1110
				App.webIDEEnabled = webIDEEnabled -- 1111
			end -- 1109
		end -- 1108
		do -- 1112
			local themeColor = App.themeColor -- 1113
			local writablePath = config.writablePath -- 1114
			SeparatorText(zh and "工作目录" or "Workspace") -- 1115
			PushTextWrapPos(400, function() -- 1116
				return TextColored(themeColor, writablePath) -- 1117
			end) -- 1116
			if not isDesktop then -- 1118
				goto skipSetting -- 1118
			end -- 1118
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1119
			if Button(zh and "改变目录" or "Set Folder") then -- 1120
				App:openFileDialog(true, function(path) -- 1121
					if path == "" then -- 1122
						return -- 1122
					end -- 1122
					local relPath = Path:getRelative(Content.assetPath, path) -- 1123
					if "" == relPath or ".." == relPath:sub(1, 2) then -- 1124
						return setWorkspace(path) -- 1125
					else -- 1127
						failedSetFolder = true -- 1127
					end -- 1124
				end) -- 1121
			end -- 1120
			if failedSetFolder then -- 1128
				failedSetFolder = false -- 1129
				OpenPopup(popupName) -- 1130
			end -- 1128
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1131
			BeginPopupModal(popupName, statusFlags, function() -- 1132
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1133
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1134
					return CloseCurrentPopup() -- 1135
				end -- 1134
			end) -- 1132
			SameLine() -- 1136
			if Button(zh and "使用默认" or "Use Default") then -- 1137
				setWorkspace(Content.appPath) -- 1138
			end -- 1137
			Separator() -- 1139
			::skipSetting:: -- 1140
		end -- 1112
		renderAgentStorage(zh) -- 1141
		if isOSSLicenseExist then -- 1142
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1143
				if not ossLicenses then -- 1144
					local licenseText = Content:load("LICENSES") -- 1145
					if licenseText then -- 1145
						local GSplit -- 1146
						do -- 1146
							local _obj_0 = require("Utils") -- 1146
							GSplit = _obj_0.GSplit -- 1146
						end -- 1146
						ossLicenses = { } -- 1147
						licenseText = licenseText:gsub("\r\n", "\n") -- 1148
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1149
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1150
							if name then -- 1150
								ossLicenses[#ossLicenses + 1] = { -- 1151
									name, -- 1151
									text -- 1151
								} -- 1151
							end -- 1150
						end -- 1149
					end -- 1145
				end -- 1144
				if ossLicenses then -- 1152
					OpenPopup(ossLicensePopup) -- 1152
				end -- 1152
			end -- 1143
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1153
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1154
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1155
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1156
				return BeginPopupModal(ossLicensePopup, true, { -- 1159
					"NoSavedSettings" -- 1159
				}, function() -- 1160
					for _index_0 = 1, #ossLicenses do -- 1161
						local _des_0 = ossLicenses[_index_0] -- 1161
						local firstLine, text = _des_0[1], _des_0[2] -- 1161
						local name, license = firstLine:match("(.+): (.+)") -- 1163
						if name then -- 1163
							TextColored(themeColor, name) -- 1164
							SameLine() -- 1165
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1166
								return TextWrapped(text) -- 1166
							end) -- 1166
						end -- 1163
					end -- 1161
				end) -- 1156
			end) -- 1156
		end -- 1142
		if not App.debugging then -- 1169
			return -- 1169
		end -- 1169
		return TreeNode(zh and "开发操作" or "Development", function() -- 1170
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1171
				OpenPopup("build") -- 1171
			end -- 1171
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1172
				return BeginPopup("build", function() -- 1172
					if Selectable(zh and "编译" or "Compile") then -- 1173
						doCompile(false) -- 1173
					end -- 1173
					Separator() -- 1174
					if Selectable(zh and "压缩" or "Minify") then -- 1175
						doCompile(true) -- 1175
					end -- 1175
					Separator() -- 1176
					if Selectable(zh and "清理" or "Clean") then -- 1177
						return doClean() -- 1177
					end -- 1177
				end) -- 1172
			end) -- 1172
			if isInEntry then -- 1178
				if waitForWebStart then -- 1179
					BeginDisabled(function() -- 1180
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1180
					end) -- 1180
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1181
					reloadDevEntry() -- 1182
				end -- 1179
			end -- 1178
			do -- 1183
				local changed -- 1183
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1183
				if changed then -- 1183
					View.scale = scaleContent and screenScale or 1 -- 1184
				end -- 1183
			end -- 1183
			do -- 1185
				local changed -- 1185
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1185
				if changed then -- 1185
					config.engineDev = engineDev -- 1186
				end -- 1185
			end -- 1185
			do -- 1187
				local changed -- 1187
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1187
				if changed then -- 1187
					config.webIDETourCompleted = webIDETourCompleted -- 1188
				end -- 1187
			end -- 1187
			if testingThread then -- 1189
				return BeginDisabled(function() -- 1190
					return Button(zh and "开始自动测试" or "Test automatically") -- 1190
				end) -- 1190
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1191
				testingThread = thread(function() -- 1192
					local _ <close> = setmetatable({ }, { -- 1193
						__close = function() -- 1193
							allClear() -- 1194
							testingThread = nil -- 1195
							isInEntry = true -- 1196
							currentEntry = nil -- 1197
							return print("Testing done!") -- 1198
						end -- 1193
					}) -- 1193
					for _, entry in ipairs(allEntries) do -- 1199
						allClear() -- 1200
						print("Start " .. tostring(entry.entryName)) -- 1201
						enterDemoEntry(entry) -- 1202
						sleep(2) -- 1203
						print("Stop " .. tostring(entry.entryName)) -- 1204
					end -- 1199
				end) -- 1192
			end -- 1189
		end) -- 1170
	end -- 1066
end -- 1046
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1206
local iconTex = nil -- 1207
Director.systemScheduler:schedule(once(function() -- 1208
	if Cache:loadAsync(icon) then -- 1208
		iconTex = Texture2D(icon) -- 1208
	end -- 1208
end)) -- 1208
local webStatus = nil -- 1210
local urlClicked = nil -- 1211
local authCode = string.format("%06d", math.random(0, 999999)) -- 1213
local authCodeExpiresAt = os.time() + 30.0 -- 1215
local invalidateAuthCode -- 1216
invalidateAuthCode = function() -- 1216
	authCode = string.format("%06d", math.random(0, 999999)) -- 1217
	authCodeExpiresAt = os.time() + 30.0 -- 1218
end -- 1216
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1216
local getAuthCode -- 1219
getAuthCode = function() -- 1219
	if os.time() >= authCodeExpiresAt then -- 1220
		invalidateAuthCode() -- 1220
	end -- 1220
	return authCode -- 1221
end -- 1219
_module_0["getAuthCode"] = getAuthCode -- 1219
local AuthSession -- 1223
do -- 1223
	local pending = nil -- 1224
	local session = nil -- 1225
	AuthSession = { -- 1227
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1227
			pending = { -- 1229
				sessionId = sessionId, -- 1229
				confirmCode = confirmCode, -- 1230
				expiresAt = expiresAt, -- 1231
				ttl = ttl, -- 1232
				approved = false -- 1233
			} -- 1228
		end, -- 1227
		getPending = function() -- 1235
			return pending -- 1235
		end, -- 1235
		approvePending = function(sessionId) -- 1237
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1238
				pending.approved = true -- 1239
				return true -- 1240
			end -- 1238
			return false -- 1241
		end, -- 1237
		clearPending = function() -- 1243
			pending = nil -- 1243
		end, -- 1243
		setSession = function(sessionId, sessionSecret) -- 1245
			session = { -- 1247
				sessionId = sessionId, -- 1247
				sessionSecret = sessionSecret -- 1248
			} -- 1246
		end, -- 1245
		getSession = function() -- 1250
			return session -- 1250
		end -- 1250
	} -- 1226
end -- 1223
_module_0["AuthSession"] = AuthSession -- 1223
local transparant = Color(0x0) -- 1253
local windowFlags = { -- 1254
	"NoTitleBar", -- 1254
	"NoResize", -- 1254
	"NoMove", -- 1254
	"NoCollapse", -- 1254
	"NoSavedSettings", -- 1254
	"NoFocusOnAppearing", -- 1254
	"NoBringToFrontOnFocus" -- 1254
} -- 1254
local statusFlags = { -- 1263
	"NoTitleBar", -- 1263
	"NoResize", -- 1263
	"NoMove", -- 1263
	"NoCollapse", -- 1263
	"AlwaysAutoResize", -- 1263
	"NoSavedSettings" -- 1263
} -- 1263
local displayWindowFlags = { -- 1271
	"NoDecoration", -- 1271
	"NoSavedSettings", -- 1271
	"NoMove", -- 1271
	"NoScrollWithMouse", -- 1271
	"AlwaysAutoResize", -- 1271
	"NoFocusOnAppearing" -- 1271
} -- 1271
local _anon_func_7 = function(allEntries, currentIndex) -- 1340
	if currentIndex > 1 then -- 1340
		return allEntries[currentIndex - 1] -- 1341
	else -- 1343
		return allEntries[#allEntries] -- 1343
	end -- 1340
end -- 1340
local _anon_func_8 = function(allEntries, currentIndex) -- 1347
	if currentIndex < #allEntries then -- 1347
		return allEntries[currentIndex + 1] -- 1348
	else -- 1350
		return allEntries[1] -- 1350
	end -- 1347
end -- 1347
local _anon_func_9 = function(allEntries) -- 1390
	local _val_0 = allEntries.urlHandlerState -- 1390
	return "other" == _val_0 or "error" == _val_0 -- 1390
end -- 1390
do -- 1280
	local gamepadInputWindowFlags = { -- 1281
		"NoDecoration", -- 1281
		"NoSavedSettings", -- 1281
		"NoMove", -- 1281
		"NoScrollbar", -- 1281
		"NoScrollWithMouse", -- 1281
		"NoFocusOnAppearing", -- 1281
		"NoBringToFrontOnFocus" -- 1281
	} -- 1281
	local initFooter = true -- 1290
	local gamepadInputFocused = false -- 1291
	footerWindow = threadLoop(function() -- 1292
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1293
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1294
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1295
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1296
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1297
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1298
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1299
		if mobileMode then -- 1300
			return -- 1300
		end -- 1300
		local zh = useChinese -- 1301
		if HttpServer.wsConnectionCount > 0 then -- 1302
			return -- 1303
		end -- 1302
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1304
			if App.platform == "Emscripten" then -- 1305
				stop() -- 1307
			else -- 1309
				allClear() -- 1309
				App.devMode = false -- 1310
				App:shutdown() -- 1311
			end -- 1305
		end -- 1304
		do -- 1312
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1313
			if ctrl and Keyboard:isKeyDown("Q") then -- 1314
				stop() -- 1315
			end -- 1314
			if ctrl and Keyboard:isKeyDown("Z") then -- 1316
				reloadCurrentEntry() -- 1317
			end -- 1316
			if ctrl and Keyboard:isKeyDown(",") then -- 1318
				if showFooter then -- 1319
					showStats = not showStats -- 1319
				else -- 1319
					showStats = true -- 1319
				end -- 1319
				showFooter = true -- 1320
				config.showFooter = showFooter -- 1321
				config.showStats = showStats -- 1322
			end -- 1318
			if ctrl and Keyboard:isKeyDown(".") then -- 1323
				if showFooter then -- 1324
					showConsole = not showConsole -- 1324
				else -- 1324
					showConsole = true -- 1324
				end -- 1324
				showFooter = true -- 1325
				config.showFooter = showFooter -- 1326
				config.showConsole = showConsole -- 1327
			end -- 1323
			if ctrl and Keyboard:isKeyDown("/") then -- 1328
				showFooter = not showFooter -- 1329
				config.showFooter = showFooter -- 1330
			end -- 1328
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1331
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1332
			local currentIndex = nil -- 1333
			for i, entry in ipairs(allEntries) do -- 1334
				if currentEntry == entry then -- 1335
					currentIndex = i -- 1336
				end -- 1335
			end -- 1334
			if left then -- 1337
				allClear() -- 1338
				if currentIndex == nil then -- 1339
					currentIndex = #allEntries + 1 -- 1339
				end -- 1339
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1340
			end -- 1337
			if right then -- 1344
				allClear() -- 1345
				if currentIndex == nil then -- 1346
					currentIndex = 0 -- 1346
				end -- 1346
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1347
			end -- 1344
		end -- 1312
		if not showEntry then -- 1351
			return -- 1351
		end -- 1351
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1353
			reloadDevEntry() -- 1357
		end -- 1353
		if initFooter then -- 1358
			initFooter = false -- 1359
		end -- 1358
		local width, height -- 1361
		do -- 1361
			local _obj_0 = App.visualSize -- 1361
			width, height = _obj_0.width, _obj_0.height -- 1361
		end -- 1361
		if isInEntry then -- 1362
			gamepadInputFocused = false -- 1363
		else -- 1365
			SetNextWindowBgAlpha(0.0) -- 1365
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1366
			SetNextWindowPos(Vec2.zero, "Always") -- 1367
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1368
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1369
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1370
						if not gamepadInputFocused then -- 1371
							SetWindowFocus("DoraGamepadInput") -- 1372
							gamepadInputFocused = true -- 1373
						end -- 1371
					end) -- 1370
				end) -- 1369
			end) -- 1368
		end -- 1362
		if isInEntry or showFooter then -- 1375
			SetNextWindowSize(Vec2(width, 50)) -- 1376
			SetNextWindowPos(Vec2(0, height - 50)) -- 1377
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1378
				return PushStyleVar("WindowRounding", 0, function() -- 1379
					return Begin("Footer", windowFlags, function() -- 1380
						Separator() -- 1381
						if iconTex then -- 1382
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1383
								showStats = not showStats -- 1384
								config.showStats = showStats -- 1385
							end -- 1383
							SameLine() -- 1386
						end -- 1382
						if Button(">_", Vec2(30, 30)) then -- 1387
							showConsole = not showConsole -- 1388
							config.showConsole = showConsole -- 1389
						end -- 1387
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1390
							SameLine() -- 1391
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1392
								emit("AppURLHandler", "register") -- 1393
							end -- 1392
						end -- 1390
						if isInEntry and updateState.available then -- 1394
							SameLine() -- 1395
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1396
								allClear() -- 1397
								enterDemoEntry({ -- 1399
									entryName = "SelfUpdater", -- 1399
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1400
								}) -- 1398
							end -- 1396
						end -- 1394
						if not isInEntry then -- 1401
							SameLine() -- 1402
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1403
							local currentIndex = nil -- 1404
							for i, entry in ipairs(allEntries) do -- 1405
								if currentEntry == entry then -- 1406
									currentIndex = i -- 1407
								end -- 1406
							end -- 1405
							if currentIndex then -- 1408
								if currentIndex > 1 then -- 1409
									SameLine() -- 1410
									if Button("<<", Vec2(30, 30)) then -- 1411
										allClear() -- 1412
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1413
									end -- 1411
								end -- 1409
								if currentIndex < #allEntries then -- 1414
									SameLine() -- 1415
									if Button(">>", Vec2(30, 30)) then -- 1416
										allClear() -- 1417
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1418
									end -- 1416
								end -- 1414
							end -- 1408
							SameLine() -- 1419
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1420
								reloadCurrentEntry() -- 1421
							end -- 1420
							if back then -- 1422
								allClear() -- 1423
								isInEntry = true -- 1424
								currentEntry = nil -- 1425
							end -- 1422
						end -- 1401
					end) -- 1380
				end) -- 1379
			end) -- 1378
		end -- 1375
		if isInEntry then -- 1427
			local showURL = true -- 1428
			local webIDEWidth -- 1429
			do -- 1429
				local base -- 1430
				if updateState.available then -- 1430
					base = 460 -- 1430
				else -- 1430
					base = 360 -- 1430
				end -- 1430
				local extra = 35 -- 1431
				webIDEWidth = base + extra -- 1432
			end -- 1429
			if width < webIDEWidth then -- 1433
				showURL = false -- 1433
			end -- 1433
			SetNextWindowBgAlpha(0.0) -- 1434
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1435
			Begin("Web IDE", displayWindowFlags, function() -- 1436
				local pending = AuthSession.getPending() -- 1437
				if pending and os.time() >= pending.expiresAt then -- 1438
					pending = nil -- 1438
				end -- 1438
				local hovered = false -- 1439
				if not pending and showURL then -- 1440
					do -- 1441
						local url -- 1441
						if webStatus ~= nil then -- 1441
							url = webStatus.url -- 1441
						end -- 1441
						if url then -- 1441
							if isDesktop and not config.fullScreen then -- 1442
								if urlClicked then -- 1443
									BeginDisabled(function() -- 1444
										return Button(url) -- 1444
									end) -- 1444
								elseif Button(url) then -- 1445
									urlClicked = once(function() -- 1446
										return sleep(5) -- 1446
									end) -- 1446
									App:openURL("http://localhost:8866") -- 1447
								end -- 1443
							else -- 1449
								TextColored(descColor, url) -- 1449
							end -- 1442
						else -- 1451
							TextColored(descColor, zh and '不可用' or 'not available') -- 1451
						end -- 1441
					end -- 1441
					hovered = IsItemHovered() -- 1452
				else -- 1454
					TextColored(descColor, "(?)") -- 1454
					hovered = IsItemHovered() -- 1455
				end -- 1440
				SameLine() -- 1456
				local themeColor = App.themeColor -- 1457
				if pending then -- 1458
					if not pending.approved then -- 1459
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1460
						local ttl = pending.ttl or 1 -- 1461
						PushStyleColor("Text", themeColor, function() -- 1462
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1463
							hovered = hovered or IsItemHovered() -- 1464
						end) -- 1462
						SameLine() -- 1465
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1466
							AuthSession.approvePending(pending.sessionId) -- 1467
						end -- 1466
						if hovered then -- 1468
							return BeginTooltip(function() -- 1469
								return PushTextWrapPos(280, function() -- 1470
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1471
								end) -- 1470
							end) -- 1469
						end -- 1468
					end -- 1459
				else -- 1473
					PushStyleColor("Text", themeColor, function() -- 1473
						local code = getAuthCode() -- 1474
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1475
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1476
						hovered = hovered or IsItemHovered() -- 1477
					end) -- 1473
					if hovered then -- 1478
						return BeginTooltip(function() -- 1479
							return PushTextWrapPos(280, function() -- 1480
								local url -- 1481
								if webStatus ~= nil then -- 1481
									url = webStatus.url -- 1481
								end -- 1481
								if url then -- 1481
									local address -- 1482
									if showURL then -- 1482
										address = "Web IDE" -- 1482
									else -- 1482
										address = url -- 1482
									end -- 1482
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1483
								else -- 1485
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1485
								end -- 1481
							end) -- 1480
						end) -- 1479
					end -- 1478
				end -- 1458
			end) -- 1436
		end -- 1427
		if not isInEntry then -- 1486
			SetNextWindowSize(Vec2(50, 50)) -- 1487
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1488
			PushStyleColor("WindowBg", transparant, function() -- 1489
				return Begin("Show", displayWindowFlags, function() -- 1489
					if width >= 370 then -- 1490
						local changed -- 1491
						changed, showFooter = Checkbox("##dev", showFooter) -- 1491
						if changed then -- 1491
							config.showFooter = showFooter -- 1492
						end -- 1491
					end -- 1490
				end) -- 1489
			end) -- 1489
		end -- 1486
		if isInEntry or showFooter then -- 1494
			if showStats then -- 1495
				PushStyleVar("WindowRounding", 0, function() -- 1496
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1497
					SetNextWindowSize(Vec2(0, height - 50)) -- 1498
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1499
					config.showStats = showStats -- 1500
				end) -- 1496
			end -- 1495
			if showConsole then -- 1501
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1502
				return PushStyleVar("WindowRounding", 6, function() -- 1503
					return ShowConsole() -- 1504
				end) -- 1503
			end -- 1501
		end -- 1494
	end) -- 1292
end -- 1280
do -- 1507
	local MaxWidth <const> = 960 -- 1508
	local toolOpen = false -- 1510
	local filterText = nil -- 1511
	allEntries.anyEntryMatched = false -- 1512
	allEntries.match = function(name) -- 1513
		local res = not filterText or name:lower():match(filterText) -- 1514
		if res then -- 1515
			allEntries.anyEntryMatched = true -- 1515
		end -- 1515
		return res -- 1516
	end -- 1513
	allEntries.thinSep = function() -- 1518
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1518
			return ImGui.SeparatorText("") -- 1518
		end) -- 1518
	end -- 1518
	entryWindow = threadLoop(function() -- 1519
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1520
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1521
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1522
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1523
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1524
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1525
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1526
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1527
		local connected = syncWebIDEControl() -- 1528
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1530
			if not allEntries.pendingPackagePath then -- 1531
				local path = App:takeReceivedFile() -- 1532
				if path ~= "" then -- 1533
					allEntries.pendingPackagePath = path -- 1533
				end -- 1533
			end -- 1531
			if allEntries.pendingPackagePath then -- 1534
				allEntries.mobileControl.pendingUIMode = true -- 1534
			end -- 1534
		end -- 1530
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1536
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1537
			allEntries.mobileControl.pendingUIMode = nil -- 1538
			applyUIMode(nextMode) -- 1539
		end -- 1536
		if mobileMode and not connected then -- 1540
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1541
				local _list_0 = getMobileFeedEntries() -- 1542
				for _index_0 = 1, #_list_0 do -- 1542
					local entry = _list_0[_index_0] -- 1542
					if entry.fileName == allEntries.importFocusedFile then -- 1543
						feedHost:emit("RestoreFeedEntry", entry) -- 1544
						allEntries.importReveal = false -- 1545
						break -- 1546
					end -- 1543
				end -- 1542
			end -- 1541
			if isInEntry and not feedHost then -- 1547
				applyUIMode(true) -- 1547
			end -- 1547
			return -- 1548
		end -- 1540
		if App.fpsLimited ~= config.fpsLimited then -- 1549
			config.fpsLimited = App.fpsLimited -- 1550
		end -- 1549
		if App.targetFPS ~= config.targetFPS then -- 1551
			config.targetFPS = App.targetFPS -- 1552
		end -- 1551
		if View.vsync ~= config.vsync then -- 1553
			config.vsync = View.vsync -- 1554
		end -- 1553
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1555
			config.fixedFPS = Director.scheduler.fixedFPS -- 1556
		end -- 1555
		if Director.profilerSending ~= config.webProfiler then -- 1557
			config.webProfiler = Director.profilerSending -- 1558
		end -- 1557
		if urlClicked then -- 1559
			local _, result = coroutine.resume(urlClicked) -- 1560
			if result then -- 1561
				coroutine.close(urlClicked) -- 1562
				urlClicked = nil -- 1563
			end -- 1561
		end -- 1559
		if not isInEntry then -- 1564
			return -- 1564
		end -- 1564
		local zh = useChinese -- 1565
		local themeColor = App.themeColor -- 1566
		if connected then -- 1567
			local width, height -- 1568
			do -- 1568
				local _obj_0 = App.visualSize -- 1568
				width, height = _obj_0.width, _obj_0.height -- 1568
			end -- 1568
			SetNextWindowBgAlpha(0.5) -- 1569
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1570
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1571
				Separator() -- 1572
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1573
				if iconTex then -- 1574
					Image(icon, Vec2(24, 24)) -- 1575
					SameLine() -- 1576
				end -- 1574
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1577
				TextColored(descColor, slogon) -- 1578
				return Separator() -- 1579
			end) -- 1571
			return -- 1580
		end -- 1567
		if not showEntry then -- 1581
			return -- 1581
		end -- 1581
		local fullWidth, height -- 1583
		do -- 1583
			local _obj_0 = App.visualSize -- 1583
			fullWidth, height = _obj_0.width, _obj_0.height -- 1583
		end -- 1583
		local width = math.min(MaxWidth, fullWidth) -- 1584
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1585
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1586
		SetNextWindowPos(Vec2.zero) -- 1587
		SetNextWindowBgAlpha(0) -- 1588
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1589
		do -- 1590
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1591
				return Begin("Dora Dev", windowFlags, function() -- 1592
					Dummy(Vec2(fullWidth - 20, 0)) -- 1593
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1594
					SameLine() -- 1595
					if Button(zh and "Go 模式" or "Go Mode") then -- 1596
						setUIMode("mobile") -- 1597
					end -- 1596
					if fullWidth >= 540 then -- 1598
						SameLine() -- 1599
						Dummy(Vec2(fullWidth - 540, 0)) -- 1600
						SameLine() -- 1601
						SetNextItemWidth(zh and -95 or -140) -- 1602
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1603
							"AutoSelectAll" -- 1603
						}) then -- 1603
							config.filter = filterBuf.text -- 1604
							allEntries.importFocusedFile = nil -- 1605
							allEntries.importReveal = false -- 1606
						end -- 1603
						SameLine() -- 1607
						if Button(zh and '下载' or 'Download') then -- 1608
							ImGui.OpenPopup("project-download") -- 1608
						end -- 1608
						ImGui.BeginPopup("project-download", function() -- 1609
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1610
								emit("RepositoryImport", nil) -- 1611
							end -- 1610
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1612
								allClear() -- 1613
								return enterDemoEntry({ -- 1615
									entryName = "ResourceDownloader", -- 1615
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1616
								}) -- 1614
							end -- 1612
						end) -- 1609
					end -- 1598
					return Separator() -- 1617
				end) -- 1592
			end) -- 1591
		end -- 1590
		allEntries.anyEntryMatched = false -- 1619
		SetNextWindowPos(Vec2(0, 50)) -- 1620
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1621
		local scrollbarSize <const> = 25 -- 1623
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1624
		do -- 1625
			return PushStyleColor("WindowBg", transparant, function() -- 1626
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1627
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1628
						return PushStyleVar("Alpha", 1, function() -- 1629
							return Begin("Content", windowFlags, function() -- 1630
								local DemoViewWidth <const> = 220 -- 1631
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1632
								if filterText then -- 1633
									filterText = filterText:lower() -- 1633
								end -- 1633
								if App.platform == "Emscripten" then -- 1634
									Dora.globals.webProjects.draw(zh, themeColor) -- 1635
									allEntries.anyEntryMatched = true -- 1636
								end -- 1634
								if #gamesInDev > 0 then -- 1637
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1638
									Columns(columns, false) -- 1639
									local realViewWidth = GetColumnWidth() - 50 -- 1640
									for _index_0 = 1, #gamesInDev do -- 1641
										local game = gamesInDev[_index_0] -- 1641
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1642
										local displayName -- 1651
										if repo then -- 1651
											if zh then -- 1652
												displayName = repo.title.zh -- 1652
											else -- 1652
												displayName = repo.title.en -- 1652
											end -- 1652
										end -- 1651
										if displayName == nil then -- 1653
											displayName = gameName -- 1653
										end -- 1653
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1654
											allEntries.anyEntryMatched = true -- 1655
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1656
											SameLine() -- 1657
											if allEntries.importFocusedFile == fileName then -- 1658
												PushStyleColor("Text", themeColor, function() -- 1659
													return TextWrapped(displayName) -- 1659
												end) -- 1659
											else -- 1661
												TextWrapped(displayName) -- 1661
											end -- 1658
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1662
												ImGui.SetScrollHereY(0.5) -- 1663
												allEntries.importReveal = false -- 1664
											end -- 1662
											if columns > 1 then -- 1665
												if bannerFile and bannerTex then -- 1666
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1667
													local displayWidth <const> = realViewWidth -- 1668
													texHeight = displayWidth * texHeight / texWidth -- 1669
													texWidth = displayWidth -- 1670
													Dummy(Vec2.zero) -- 1671
													SameLine() -- 1672
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1673
												end -- 1666
												if game.needsBuild then -- 1674
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1675
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1676
													enterDemoEntry(game) -- 1677
												end -- 1674
											else -- 1679
												if bannerFile and bannerTex then -- 1679
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1680
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1681
													local sizing = 0.8 -- 1682
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1683
													texWidth = displayWidth * sizing -- 1684
													if texWidth > 500 then -- 1685
														sizing = 0.6 -- 1686
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1687
														texWidth = displayWidth * sizing -- 1688
													end -- 1685
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1689
													Dummy(Vec2(padding, 0)) -- 1690
													SameLine() -- 1691
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1692
												end -- 1679
												if game.needsBuild then -- 1693
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1694
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1695
													enterDemoEntry(game) -- 1696
												end -- 1693
											end -- 1665
											if #tests == 0 and #examples == 0 then -- 1697
												allEntries.thinSep() -- 1698
											end -- 1697
											NextColumn() -- 1699
										end -- 1654
										local showSep = false -- 1700
										if #examples > 0 then -- 1701
											local showExample = false -- 1702
											for _index_1 = 1, #examples do -- 1703
												local _des_0 = examples[_index_1] -- 1703
												local entryName = _des_0.entryName -- 1703
												if allEntries.match(entryName) then -- 1704
													showExample = true -- 1704
													break -- 1704
												end -- 1704
											end -- 1703
											if showExample then -- 1705
												showSep = true -- 1706
												Columns(1, false) -- 1707
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1708
												SameLine() -- 1709
												local opened -- 1710
												if (filterText ~= nil) then -- 1710
													opened = showExample -- 1710
												else -- 1710
													opened = false -- 1710
												end -- 1710
												if game.exampleOpen == nil then -- 1711
													game.exampleOpen = opened -- 1711
												end -- 1711
												SetNextItemOpen(game.exampleOpen) -- 1712
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1713
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1714
														Columns(maxColumns, false) -- 1715
														for _index_1 = 1, #examples do -- 1716
															local example = examples[_index_1] -- 1716
															local entryName = example.entryName -- 1717
															if not allEntries.match(entryName) then -- 1718
																goto _continue_0 -- 1718
															end -- 1718
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1719
																if Button(entryName, Vec2(-1, 40)) then -- 1720
																	enterDemoEntry(example) -- 1721
																end -- 1720
																return NextColumn() -- 1722
															end) -- 1719
															opened = true -- 1723
															::_continue_0:: -- 1717
														end -- 1716
													end) -- 1714
												end) -- 1713
												game.exampleOpen = opened -- 1724
											end -- 1705
										end -- 1701
										if #tests > 0 then -- 1725
											local showTest = false -- 1726
											for _index_1 = 1, #tests do -- 1727
												local _des_0 = tests[_index_1] -- 1727
												local entryName = _des_0.entryName -- 1727
												if allEntries.match(entryName) then -- 1728
													showTest = true -- 1728
													break -- 1728
												end -- 1728
											end -- 1727
											if showTest then -- 1729
												showSep = true -- 1730
												Columns(1, false) -- 1731
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1732
												SameLine() -- 1733
												local opened -- 1734
												if (filterText ~= nil) then -- 1734
													opened = showTest -- 1734
												else -- 1734
													opened = false -- 1734
												end -- 1734
												if game.testOpen == nil then -- 1735
													game.testOpen = opened -- 1735
												end -- 1735
												SetNextItemOpen(game.testOpen) -- 1736
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1737
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1738
														Columns(maxColumns, false) -- 1739
														for _index_1 = 1, #tests do -- 1740
															local test = tests[_index_1] -- 1740
															local entryName = test.entryName -- 1741
															if not allEntries.match(entryName) then -- 1742
																goto _continue_0 -- 1742
															end -- 1742
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1743
																if Button(entryName, Vec2(-1, 40)) then -- 1744
																	enterDemoEntry(test) -- 1745
																end -- 1744
																return NextColumn() -- 1746
															end) -- 1743
															opened = true -- 1747
															::_continue_0:: -- 1741
														end -- 1740
													end) -- 1738
												end) -- 1737
												game.testOpen = opened -- 1748
											end -- 1729
										end -- 1725
										if showSep then -- 1749
											Columns(1, false) -- 1750
											allEntries.thinSep() -- 1751
											Columns(columns, false) -- 1752
										end -- 1749
									end -- 1641
								end -- 1637
								if #doraTools > 0 then -- 1753
									local showTool = false -- 1754
									for _index_0 = 1, #doraTools do -- 1755
										local _des_0 = doraTools[_index_0] -- 1755
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1755
										local displayName -- 1756
										if repo then -- 1756
											if zh then -- 1757
												displayName = repo.title.zh -- 1757
											else -- 1757
												displayName = repo.title.en -- 1757
											end -- 1757
										end -- 1756
										if displayName == nil then -- 1758
											displayName = entryName -- 1758
										end -- 1758
										if allEntries.match(displayName) then -- 1759
											showTool = true -- 1759
											break -- 1759
										end -- 1759
									end -- 1755
									if not showTool then -- 1760
										goto endEntry -- 1760
									end -- 1760
									Columns(1, false) -- 1761
									TextColored(themeColor, "Dora SSR:") -- 1762
									SameLine() -- 1763
									Text(zh and "开发支持" or "Development Support") -- 1764
									Separator() -- 1765
									if #doraTools > 0 then -- 1766
										local opened -- 1767
										if (filterText ~= nil) then -- 1767
											opened = showTool -- 1767
										else -- 1767
											opened = false -- 1767
										end -- 1767
										SetNextItemOpen(toolOpen) -- 1768
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1769
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1770
												Columns(maxColumns, false) -- 1771
												for _index_0 = 1, #doraTools do -- 1772
													local tool = doraTools[_index_0] -- 1772
													local entryName, repo = tool.entryName, tool.repo -- 1773
													local displayName -- 1774
													if repo then -- 1774
														if zh then -- 1775
															displayName = repo.title.zh -- 1775
														else -- 1775
															displayName = repo.title.en -- 1775
														end -- 1775
													end -- 1774
													if displayName == nil then -- 1776
														displayName = entryName -- 1776
													end -- 1776
													if not allEntries.match(displayName) then -- 1777
														goto _continue_0 -- 1777
													end -- 1777
													if Button(displayName, Vec2(-1, 40)) then -- 1778
														enterDemoEntry(tool) -- 1779
													end -- 1778
													NextColumn() -- 1780
													::_continue_0:: -- 1773
												end -- 1772
												Columns(1, false) -- 1781
												opened = true -- 1782
											end) -- 1770
										end) -- 1769
										toolOpen = opened -- 1783
									end -- 1766
								end -- 1753
								::endEntry:: -- 1784
								if not allEntries.anyEntryMatched then -- 1785
									SetNextWindowBgAlpha(0) -- 1786
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1787
									Begin("Entries Not Found", displayWindowFlags, function() -- 1788
										Separator() -- 1789
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1790
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1791
										return Separator() -- 1792
									end) -- 1788
								end -- 1785
								Columns(1, false) -- 1793
								Dummy(Vec2(100, 80)) -- 1794
								return ScrollWhenDraggingOnVoid() -- 1795
							end) -- 1630
						end) -- 1629
					end) -- 1628
				end) -- 1627
			end) -- 1626
		end -- 1625
	end) -- 1519
end -- 1507
if not (App.platform == "Emscripten") then -- 1800
	local sceneModuleCache = moduleCache -- 1801
	moduleCache = { } -- 1802
	webStatus = oldRequire("Script.Dev.WebServer") -- 1803
	moduleCache = sceneModuleCache -- 1804
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1805
		thread(function() -- 1806
			wait(function() -- 1807
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1807
			end) -- 1807
			if App.webIDEEnabled then -- 1808
				return emit("AppWebView", "/ide/show", true) -- 1808
			end -- 1808
		end) -- 1806
	end -- 1805
end -- 1800
local _anon_func_10 = function(saved) -- 1831
	local _val_0 = saved.kind -- 1831
	return "local" == _val_0 or "discover" == _val_0 -- 1831
end -- 1831
local _anon_func_11 = function(saved) -- 1835
	local _val_0 = saved.activeTab -- 1835
	return "local" == _val_0 or "discover" == _val_0 -- 1835
end -- 1835
local _anon_func_12 = function(webStatus) -- 2000
	if webStatus ~= nil then -- 2000
		return webStatus.url -- 2000
	end -- 2000
	return nil -- 2000
end -- 2000
startMobileUI = function() -- 1810
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1811
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1812
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1813
	local getMobileFeedResources -- 1814
	do -- 1814
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1814
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1814
	end -- 1814
	local loadCachedCatalog -- 1815
	do -- 1815
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1815
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1815
	end -- 1815
	local getResourceInstallPath, getInstalledCatalogResource -- 1816
	do -- 1816
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1816
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1816
	end -- 1816
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1817
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1818
	local feedOptions = nil -- 1819
	local mobileLaunchErrors = { } -- 1820
	local withMobileLaunchErrors -- 1821
	withMobileLaunchErrors = function(items) -- 1821
		for _index_0 = 1, #items do -- 1822
			local item = items[_index_0] -- 1822
			item.launchError = mobileLaunchErrors[item.id] -- 1823
		end -- 1822
		return items -- 1824
	end -- 1821
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1825
	local loadRememberedMobileFeedState -- 1826
	loadRememberedMobileFeedState = function() -- 1826
		local raw = rememberedMobileFeedData -- 1827
		if not (type(raw) == "string" and raw ~= "") then -- 1828
			return -- 1828
		end -- 1828
		local ok, saved = pcall(json.decode, raw) -- 1829
		if not (ok and type(saved) == "table") then -- 1830
			return -- 1830
		end -- 1830
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1831
			local state = { -- 1832
				activeTab = saved.kind -- 1832
			} -- 1832
			state[saved.kind] = saved -- 1833
			return state -- 1834
		end -- 1831
		local state = { -- 1835
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1835
		} -- 1835
		local _list_0 = { -- 1836
			"local", -- 1836
			"discover" -- 1836
		} -- 1836
		for _index_0 = 1, #_list_0 do -- 1836
			local kind = _list_0[_index_0] -- 1836
			local entry = saved[kind] -- 1837
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1838
				state[kind] = entry -- 1838
			end -- 1838
		end -- 1836
		return state -- 1839
	end -- 1826
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1840
		activeTab = "local" -- 1840
	} -- 1840
	local rememberMobileFeedEntry -- 1841
	rememberMobileFeedEntry = function(entry) -- 1841
		rememberedMobileFeedState.activeTab = entry.kind -- 1842
		rememberedMobileFeedState[entry.kind] = { -- 1844
			id = entry.id, -- 1844
			kind = entry.kind, -- 1845
			workDir = entry.workDir, -- 1846
			fileName = entry.fileName -- 1847
		} -- 1843
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1849
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1850
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1851
			rememberedMobileFeedData -- 1851
		}) -- 1851
	end -- 1841
	local restartMobileFeed -- 1852
	restartMobileFeed = function(entry) -- 1852
		if feedHost then -- 1853
			feedHost:removeFromParent(true) -- 1853
		end -- 1853
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1854
		local initialEntries = { } -- 1855
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1856
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1857
		feedOptions.initialEntries = initialEntries -- 1858
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1859
	end -- 1852
	local startMobilePlay -- 1860
	startMobilePlay = function(entry, resumeRemix) -- 1860
		if resumeRemix == nil then -- 1860
			resumeRemix = false -- 1860
		end -- 1860
		if HttpServer.wsConnectionCount > 0 then -- 1861
			return -- 1861
		end -- 1861
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1862
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1863
			if resumeRemix and remixHost and remixHost.parent then -- 1864
				remixHost.visible = true -- 1865
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1866
			else -- 1868
				restartMobileFeed(entry) -- 1868
			end -- 1864
			return -- 1869
		end -- 1862
		local originFeed = feedHost -- 1870
		local originRemix = resumeRemix and remixHost or nil -- 1871
		if originRemix then -- 1872
			originRemix.visible = false -- 1873
		else -- 1875
			if remixHost then -- 1875
				remixHost:removeFromParent(true) -- 1875
			end -- 1875
			remixHost = nil -- 1876
		end -- 1872
		mobileLaunchErrors[entry.id] = nil -- 1877
		entry.launchError = nil -- 1878
		local playActive = true -- 1879
		local playHost = nil -- 1880
		local restoreMobileFeed -- 1881
		restoreMobileFeed = function() -- 1881
			if not playActive then -- 1882
				return -- 1882
			end -- 1882
			playActive = false -- 1883
			if playHost and playHost.parent then -- 1885
				playHost:removeFromParent(true) -- 1885
			end -- 1885
			playHost = nil -- 1886
			allClear() -- 1887
			isInEntry = true -- 1888
			currentEntry = nil -- 1889
			if originRemix and originRemix.parent and mobileMode then -- 1890
				originRemix.visible = true -- 1891
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1892
			else -- 1894
				return restartMobileFeed(entry) -- 1894
			end -- 1890
		end -- 1881
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1896
			onExit = function() -- 1896
				return restoreMobileFeed() -- 1896
			end, -- 1896
			onRuntimeError = function() -- 1897
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1898
				return restoreMobileFeed() -- 1899
			end -- 1897
		})) -- 1895
		return thread(function() -- 1901
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1905
			if not playActive then -- 1906
				return -- 1906
			end -- 1906
			if success then -- 1907
				if originFeed and originFeed.parent then -- 1908
					originFeed.visible = false -- 1908
				end -- 1908
				return -- 1909
			end -- 1907
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1910
			return restoreMobileFeed() -- 1911
		end) -- 1901
	end -- 1860
	feedOptions = { -- 1913
		takeReceivedFile = function() -- 1913
			if allEntries.pendingPackagePath then -- 1914
				local path = allEntries.pendingPackagePath -- 1915
				allEntries.pendingPackagePath = nil -- 1916
				return path -- 1917
			end -- 1914
			return App:takeReceivedFile() -- 1918
		end, -- 1913
		onSwitchMode = function() -- 1919
			if HttpServer.wsConnectionCount == 0 then -- 1919
				allEntries.mobileControl.pendingUIMode = false -- 1919
			end -- 1919
		end, -- 1919
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1920
		getLocalEntries = function(importedProjectPath) -- 1921
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1922
			feedOptions.dirtyProjectPath = nil -- 1923
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1924
			local cached = loadCachedCatalog() -- 1925
			if cached.success and cached.snapshot then -- 1926
				for _index_0 = 1, #items do -- 1927
					local entry = items[_index_0] -- 1927
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1928
					if resource then -- 1929
						entry.resource = resource -- 1930
						entry.catalogCommit = cached.snapshot.commit -- 1931
					end -- 1929
				end -- 1927
			end -- 1926
			return items -- 1932
		end, -- 1921
		syncDiscover = function(onProgress, onDone, force) -- 1933
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1933
		end, -- 1933
		getDiscoverEntries = function() -- 1934
			local cached = loadCachedCatalog() -- 1935
			if not (cached.success and cached.snapshot) then -- 1936
				return { } -- 1936
			end -- 1936
			local items = { } -- 1937
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1938
			for _index_0 = 1, #_list_0 do -- 1938
				local resource = _list_0[_index_0] -- 1938
				local installed = lifecycle.isMobileResourceReady(resource) -- 1939
				local installPath = getResourceInstallPath(resource.id) -- 1940
				items[#items + 1] = { -- 1942
					id = resource.id, -- 1942
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1943
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 1944
					kind = "discover", -- 1945
					bannerFile = resource.bannerPath, -- 1946
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 1947
					sourceUrl = resource.versions[1].sources[1].url, -- 1948
					workDir = installed and installPath or nil, -- 1949
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 1950
					installed = installed, -- 1951
					resource = resource, -- 1952
					catalogCommit = cached.snapshot.commit, -- 1953
					launchError = mobileLaunchErrors[resource.id] -- 1954
				} -- 1941
			end -- 1938
			return items -- 1956
		end, -- 1934
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 1957
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 1958
				return onDone(result.success, result.entry, result.message, result.repairable) -- 1959
			end), repairIncomplete, isCanceled) -- 1958
		end, -- 1957
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 1961
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 1962
				return onDone(result.success, result.entry, result.message, result.forceable) -- 1963
			end), isCanceled) -- 1962
		end, -- 1961
		createProject = function(name, language) -- 1965
			local result = projectCreate.createMobileProject(name, language) -- 1966
			if not result.success then -- 1967
				return result -- 1967
			end -- 1967
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 1968
			for _index_0 = 1, #_list_0 do -- 1968
				local entry = _list_0[_index_0] -- 1968
				if entry.workDir == result.workDir then -- 1969
					return { -- 1970
						success = true, -- 1970
						entry = entry -- 1970
					} -- 1970
				end -- 1969
			end -- 1968
			return { -- 1971
				success = false, -- 1971
				error = "created-project-not-found" -- 1971
			} -- 1971
		end, -- 1965
		onPlay = function(entry) -- 1972
			return startMobilePlay(entry) -- 1972
		end, -- 1972
		onRemix = function(entry, createProject) -- 1973
			if HttpServer.wsConnectionCount > 0 then -- 1974
				return -- 1974
			end -- 1974
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 1975
			local originFeed = feedHost -- 1976
			feedHost.visible = false -- 1977
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 1979
				entry = entry, -- 1979
				createProject = createProject, -- 1980
				onProjectChanged = function(current) -- 1981
					feedOptions.dirtyProjectPath = current.workDir -- 1981
				end, -- 1981
				onBack = function() -- 1982
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 1983
						if entry.workDir then -- 1984
							originFeed:emit("RestoreFeedEntry", entry) -- 1984
						end -- 1984
						originFeed.visible = true -- 1985
					end -- 1983
				end, -- 1982
				onPlay = function(current) -- 1986
					return startMobilePlay(current, true) -- 1986
				end -- 1986
			})) -- 1978
		end -- 1973
	} -- 1912
	if not (App.platform == "Emscripten") then -- 1989
		feedOptions.onOpenWebIDE = function() -- 1990
			if HttpServer.wsConnectionCount > 0 then -- 1991
				return -- 1991
			end -- 1991
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 1992
			return trackMobileHost(panel.startMobileWebIDE({ -- 1994
				getState = function() -- 1994
					local code = getAuthCode() -- 1995
					local now = os.time() -- 1996
					local pending = AuthSession.getPending() -- 1997
					if pending and now >= pending.expiresAt then -- 1998
						pending = nil -- 1998
					end -- 1998
					return { -- 2000
						url = _anon_func_12(webStatus), -- 2000
						pin = code, -- 2001
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2002
						pending = pending -- 2003
					} -- 1999
				end, -- 1994
				approve = AuthSession.approvePending -- 2005
			})) -- 1993
		end -- 1990
	end -- 1989
	return restartMobileFeed() -- 2007
end -- 1810
if mobileMode then -- 2009
	applyUIMode(true) -- 2009
end -- 2009
return _module_0 -- 1
