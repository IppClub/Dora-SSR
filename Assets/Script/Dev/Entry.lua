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
chooseWorkspace = function(callback) -- 832
	return App:openFileDialog(true, function(path) -- 833
		if path == "" then -- 834
			return callback({ -- 834
				success = false, -- 834
				cancelled = true -- 834
			}) -- 834
		end -- 834
		local relPath = Path:getRelative(Content.assetPath, path) -- 835
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 836
			setWorkspace(path) -- 837
			return callback({ -- 838
				success = true -- 838
			}) -- 838
		else -- 840
			return callback({ -- 840
				success = false, -- 840
				code = "INVALID_WORKSPACE" -- 840
			}) -- 840
		end -- 836
	end) -- 833
end -- 832
_module_0["chooseWorkspace"] = chooseWorkspace -- 832
local quit = false -- 842
local activeSearchId = 0 -- 844
local handleSearchFiles -- 846
handleSearchFiles = function(payload) -- 846
	if not payload then -- 847
		return -- 847
	end -- 847
	local id = payload.id -- 848
	if id == nil then -- 849
		return -- 849
	end -- 849
	activeSearchId = id -- 850
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 851
	if path == nil then -- 852
		path = "" -- 852
	end -- 852
	if exts == nil then -- 853
		exts = { } -- 853
	end -- 853
	if globs == nil then -- 854
		globs = { } -- 854
	end -- 854
	if extensionLevels == nil then -- 855
		extensionLevels = { } -- 855
	end -- 855
	if pattern == nil then -- 856
		pattern = "" -- 856
	end -- 856
	if pattern == "" then -- 858
		return -- 858
	end -- 858
	local useRegex = payload.useRegex == true -- 859
	local caseSensitive = payload.caseSensitive == true -- 860
	local includeContent = payload.includeContent ~= false -- 861
	local contentWindow = payload.contentWindow or 0 -- 862
	return Director.systemScheduler:schedule(once(function() -- 863
		local stopped = false -- 864
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 865
			if activeSearchId ~= id then -- 866
				stopped = true -- 867
				return true -- 868
			end -- 866
			emit("AppWS", "Send", json.encode({ -- 870
				name = "SearchFilesResult", -- 870
				id = id, -- 870
				result = result -- 870
			})) -- 869
			return false -- 872
		end) -- 865
		return emit("AppWS", "Send", json.encode({ -- 874
			name = "SearchFilesDone", -- 874
			id = id, -- 874
			stopped = stopped -- 874
		})) -- 873
	end)) -- 863
end -- 846
local stop -- 877
stop = function() -- 877
	if isInEntry then -- 878
		return false -- 878
	end -- 878
	allClear() -- 879
	isInEntry = true -- 880
	currentEntry = nil -- 881
	return true -- 882
end -- 877
_module_0["stop"] = stop -- 877
local getCurrentEntryStatus -- 884
getCurrentEntryStatus = function() -- 884
	local entry = currentEntry -- 885
	if not (entry and not isInEntry) then -- 886
		return { -- 886
			success = true, -- 886
			running = false, -- 886
			runId = allEntries.runId -- 886
		} -- 886
	end -- 886
	local status = { -- 888
		success = true, -- 888
		running = true, -- 889
		kind = entry.runKind or "file", -- 890
		runId = allEntries.runId, -- 891
		entryName = entry.entryName, -- 892
		fileName = entry.fileName -- 893
	} -- 887
	if entry.workDir then -- 894
		status.workDir = entry.workDir -- 894
	end -- 894
	if entry.projectRoot then -- 895
		status.projectRoot = entry.projectRoot -- 895
	end -- 895
	return status -- 896
end -- 884
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 884
local _anon_func_3 = function(_with_0) -- 920
	local _val_0 = App.platform -- 920
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 920
end -- 920
local _anon_func_4 = function(_with_0) -- 954
	local _val_0 = App.platform -- 954
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 954
end -- 954
setupEventHandlers = function() -- 898
	local _with_0 = Director.postNode -- 899
	if App.platform == "Windows" then -- 900
		_with_0:gslot("AppURLHandlerState", function(state) -- 901
			allEntries.urlHandlerState = state -- 902
			if state == "missing" then -- 903
				return emit("AppURLHandler", "register") -- 903
			end -- 903
		end) -- 901
		emit("AppURLHandler", "query") -- 904
	end -- 900
	_with_0:onAppEvent(function(eventType) -- 905
		if "Quit" == eventType then -- 906
			quit = true -- 907
			allClear() -- 908
			return clearTempFiles() -- 909
		elseif "Shutdown" == eventType then -- 910
			return stop() -- 911
		end -- 905
	end) -- 905
	_with_0:onAppChange(function(settingName) -- 912
		if "Theme" == settingName then -- 913
			config.themeColor = App.themeColor:toARGB() -- 914
		elseif "Locale" == settingName then -- 915
			config.locale = App.locale -- 916
			updateLocale() -- 917
			return teal.clear(true) -- 918
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 919
			if _anon_func_3(_with_0) then -- 920
				if "FullScreen" == settingName then -- 922
					config.fullScreen = App.fullScreen -- 922
				elseif "Position" == settingName then -- 923
					local _obj_0 = App.winPosition -- 923
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 923
				elseif "Size" == settingName then -- 924
					local width, height -- 925
					do -- 925
						local _obj_0 = App.winSize -- 925
						width, height = _obj_0.width, _obj_0.height -- 925
					end -- 925
					config.winWidth = width -- 926
					config.winHeight = height -- 927
				end -- 921
			end -- 920
		end -- 912
	end) -- 912
	_with_0:onAppWS(function(event) -- 928
		if event.type == "Close" then -- 929
			if HttpServer.wsConnectionCount == 0 then -- 930
				updateEntries() -- 931
			end -- 930
			return -- 932
		end -- 929
		if not (event.type == "Receive") then -- 933
			return -- 933
		end -- 933
		local data = json.decode(event.msg) -- 934
		if not data then -- 935
			return -- 935
		end -- 935
		local _exp_0 = data.name -- 936
		if "SearchFiles" == _exp_0 then -- 937
			return handleSearchFiles(data) -- 938
		elseif "SearchFilesStop" == _exp_0 then -- 939
			if data.id == nil or data.id == activeSearchId then -- 940
				activeSearchId = 0 -- 941
			end -- 940
		end -- 936
	end) -- 928
	_with_0:slot("UpdateEntries", function() -- 942
		return updateEntries() -- 942
	end) -- 942
	_with_0:gslot("RepositoryImport", function(repository) -- 943
		return Director.systemScheduler:schedule(once(function() -- 944
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 945
				local importIDE = oldRequire("Dev.ImportIDE") -- 946
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 947
			end -- 945
			if mobileMode then -- 950
				clearMobileUI() -- 950
			end -- 950
			allClear() -- 951
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 954
				emit("AppWebView", "/ide/hide", false) -- 954
			end -- 954
			return enterEntryAsync({ -- 956
				entryName = "RepositoryImporter", -- 956
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 957
				runKind = "tool", -- 958
				argument = repository -- 959
			}) -- 955
		end)) -- 944
	end) -- 943
	_with_0:gslot("RepositoryImported", function() -- 961
		return updateEntries() -- 961
	end) -- 961
	_with_0:gslot("RepositoryImportDone", function() -- 962
		return Director.systemScheduler:schedule(once(function() -- 963
			stop() -- 964
			if allEntries.importRestoreIDE then -- 965
				allEntries.importRestoreIDE = false -- 966
				return emit("AppWebView", "/ide/show", true) -- 967
			end -- 965
		end)) -- 963
	end) -- 962
	_with_0:gslot("RepositoryImportReveal", function(file) -- 968
		return Director.systemScheduler:schedule(once(function() -- 969
			stop() -- 970
			updateEntries() -- 971
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 972
			allEntries.importReveal = true -- 973
		end)) -- 969
	end) -- 968
	return _with_0 -- 899
end -- 898
setupEventHandlers() -- 976
clearTempFiles() -- 977
local downloadFile -- 979
downloadFile = function(url, target) -- 979
	return Director.systemScheduler:schedule(once(function() -- 979
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 980
			if quit then -- 981
				return true -- 981
			end -- 981
			emit("AppWS", "Send", json.encode({ -- 983
				name = "Download", -- 983
				url = url, -- 983
				status = "downloading", -- 983
				progress = current / total -- 984
			})) -- 982
			return false -- 980
		end) -- 980
		return emit("AppWS", "Send", json.encode(success and { -- 987
			name = "Download", -- 987
			url = url, -- 987
			status = "completed", -- 987
			progress = 1.0 -- 988
		} or { -- 990
			name = "Download", -- 990
			url = url, -- 990
			status = "failed", -- 990
			progress = 0.0 -- 991
		})) -- 986
	end)) -- 979
end -- 979
_module_0["downloadFile"] = downloadFile -- 979
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1005
	if workDir == nil then -- 1005
		workDir = Path:getPath(file) -- 1005
	end -- 1005
	local _list_0 = GetProjectSearchPaths(workDir) -- 1006
	for _index_0 = 1, #_list_0 do -- 1006
		local directory = _list_0[_index_0] -- 1006
		Content:insertSearchPath(1, directory) -- 1007
	end -- 1006
	local result = require(file) -- 1008
	if "function" == type(result) then -- 1009
		result(entry.argument) -- 1009
	end -- 1009
	return nil -- 1010
end -- 1005
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1039
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1039
	label.alignment = "Left" -- 1040
	label.textWidth = width - fontSize -- 1041
	label.text = err -- 1042
	return label -- 1039
end -- 1039
enterEntryAsync = function(entry) -- 994
	allEntries.runId = allEntries.runId + 1 -- 995
	local launchRunId = allEntries.runId -- 996
	isInEntry = false -- 997
	App.idled = false -- 998
	emit(Profiler.EventName, "ClearLoader") -- 999
	currentEntry = entry -- 1000
	local file, workDir = entry.fileName, entry.workDir -- 1001
	sleep() -- 1002
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1003
		return false, "superseded" -- 1003
	end -- 1003
	return xpcall(_anon_func_5, function(msg) -- 1010
		local err = debug.traceback(msg) -- 1012
		Log("Error", err) -- 1013
		allClear() -- 1014
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1015
		local viewWidth, viewHeight -- 1016
		do -- 1016
			local _obj_0 = View.size -- 1016
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1016
		end -- 1016
		local width, height = viewWidth - 20, viewHeight - 20 -- 1017
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1018
		Director.ui:addChild((function() -- 1019
			local root = AlignNode() -- 1019
			do -- 1020
				local _obj_0 = App.bufferSize -- 1020
				width, height = _obj_0.width, _obj_0.height -- 1020
			end -- 1020
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1021
			root:onAppChange(function(settingName) -- 1022
				if settingName == "Size" then -- 1022
					do -- 1023
						local _obj_0 = App.bufferSize -- 1023
						width, height = _obj_0.width, _obj_0.height -- 1023
					end -- 1023
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1024
				end -- 1022
			end) -- 1022
			root:addChild((function() -- 1025
				local _with_0 = ScrollArea({ -- 1026
					width = width, -- 1026
					height = height, -- 1027
					paddingX = 0, -- 1028
					paddingY = 50, -- 1029
					viewWidth = height, -- 1030
					viewHeight = height -- 1031
				}) -- 1025
				root:onAlignLayout(function(w, h) -- 1033
					_with_0.position = Vec2(w / 2, h / 2) -- 1034
					w = w - 20 -- 1035
					h = h - 20 -- 1036
					_with_0.view.children.first.textWidth = w - fontSize -- 1037
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1038
				end) -- 1033
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1039
				return _with_0 -- 1025
			end)()) -- 1025
			return root -- 1019
		end)()) -- 1019
		return err -- 1043
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1004
end -- 994
_module_0["enterEntryAsync"] = enterEntryAsync -- 994
local enterDemoEntry -- 1045
enterDemoEntry = function(entry) -- 1045
	return thread(function() -- 1045
		return enterEntryAsync(entry) -- 1045
	end) -- 1045
end -- 1045
local reloadCurrentEntry -- 1047
reloadCurrentEntry = function() -- 1047
	if currentEntry then -- 1048
		allClear() -- 1049
		return enterDemoEntry(currentEntry) -- 1050
	end -- 1048
end -- 1047
Director.clearColor = Color(0xff1a1a1a) -- 1052
local descColor = Color(0xffa1a1a1) -- 1053
local extraOperations -- 1056
do -- 1056
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1057
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1058
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1059
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1060
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1061
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1062
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1063
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1064
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1065
	local ossLicenses = nil -- 1066
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1067
	local failedSetFolder = false -- 1068
	local statusFlags = { -- 1069
		"NoResize", -- 1069
		"NoMove", -- 1069
		"NoCollapse", -- 1069
		"AlwaysAutoResize", -- 1069
		"NoSavedSettings" -- 1069
	} -- 1069
	extraOperations = function() -- 1076
		local zh = useChinese -- 1077
		if isDesktop then -- 1078
			local alwaysOnTop = config.alwaysOnTop -- 1079
			do -- 1080
				local changed -- 1080
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1080
				if changed then -- 1080
					App.alwaysOnTop = alwaysOnTop -- 1081
					config.alwaysOnTop = alwaysOnTop -- 1082
				end -- 1080
			end -- 1080
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1083
			do -- 1084
				local changed -- 1084
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1084
				if changed then -- 1084
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1085
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1086
				end -- 1084
			end -- 1084
			SameLine() -- 1087
			TextColored(descColor, "(?)") -- 1088
			if IsItemHovered() then -- 1089
				BeginTooltip(function() -- 1090
					return PushTextWrapPos(360, function() -- 1091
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1092
					end) -- 1091
				end) -- 1090
			end -- 1089
		end -- 1078
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1107
		do -- 1111
			local changed -- 1111
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1111
			if changed then -- 1111
				config.showPreview = showPreview -- 1112
				updateEntries() -- 1113
				if not showPreview then -- 1114
					thread(function() -- 1115
						collectgarbage() -- 1116
						return Cache:removeUnused("Texture") -- 1117
					end) -- 1115
				end -- 1114
			end -- 1111
		end -- 1111
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1118
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1119
			if changed then -- 1119
				config.webIDEEnabled = webIDEEnabled -- 1120
				App.webIDEEnabled = webIDEEnabled -- 1121
			end -- 1119
		end -- 1118
		do -- 1122
			local themeColor = App.themeColor -- 1123
			local writablePath = config.writablePath -- 1124
			SeparatorText(zh and "工作目录" or "Workspace") -- 1125
			PushTextWrapPos(400, function() -- 1126
				return TextColored(themeColor, writablePath) -- 1127
			end) -- 1126
			if not isDesktop then -- 1128
				goto skipSetting -- 1128
			end -- 1128
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1129
			if Button(zh and "改变目录" or "Set Folder") then -- 1130
				chooseWorkspace(function(result) -- 1131
					if result.code == "INVALID_WORKSPACE" then -- 1132
						failedSetFolder = true -- 1132
					end -- 1132
				end) -- 1131
			end -- 1130
			if failedSetFolder then -- 1133
				failedSetFolder = false -- 1134
				OpenPopup(popupName) -- 1135
			end -- 1133
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1136
			BeginPopupModal(popupName, statusFlags, function() -- 1137
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1138
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1139
					return CloseCurrentPopup() -- 1140
				end -- 1139
			end) -- 1137
			SameLine() -- 1141
			if Button(zh and "使用默认" or "Use Default") then -- 1142
				setWorkspace(Content.appPath) -- 1143
			end -- 1142
			Separator() -- 1144
			::skipSetting:: -- 1145
		end -- 1122
		renderAgentStorage(zh) -- 1146
		if isOSSLicenseExist then -- 1147
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1148
				if not ossLicenses then -- 1149
					local licenseText = Content:load("LICENSES") -- 1150
					if licenseText then -- 1150
						local GSplit -- 1151
						do -- 1151
							local _obj_0 = require("Utils") -- 1151
							GSplit = _obj_0.GSplit -- 1151
						end -- 1151
						ossLicenses = { } -- 1152
						licenseText = licenseText:gsub("\r\n", "\n") -- 1153
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1154
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1155
							if name then -- 1155
								ossLicenses[#ossLicenses + 1] = { -- 1156
									name, -- 1156
									text -- 1156
								} -- 1156
							end -- 1155
						end -- 1154
					end -- 1150
				end -- 1149
				if ossLicenses then -- 1157
					OpenPopup(ossLicensePopup) -- 1157
				end -- 1157
			end -- 1148
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1158
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1159
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1160
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1161
				return BeginPopupModal(ossLicensePopup, true, { -- 1164
					"NoSavedSettings" -- 1164
				}, function() -- 1165
					for _index_0 = 1, #ossLicenses do -- 1166
						local _des_0 = ossLicenses[_index_0] -- 1166
						local firstLine, text = _des_0[1], _des_0[2] -- 1166
						local name, license = firstLine:match("(.+): (.+)") -- 1168
						if name then -- 1168
							TextColored(themeColor, name) -- 1169
							SameLine() -- 1170
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1171
								return TextWrapped(text) -- 1171
							end) -- 1171
						end -- 1168
					end -- 1166
				end) -- 1161
			end) -- 1161
		end -- 1147
		if not App.debugging then -- 1174
			return -- 1174
		end -- 1174
		return TreeNode(zh and "开发操作" or "Development", function() -- 1175
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1176
				OpenPopup("build") -- 1176
			end -- 1176
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1177
				return BeginPopup("build", function() -- 1177
					if Selectable(zh and "编译" or "Compile") then -- 1178
						doCompile(false) -- 1178
					end -- 1178
					Separator() -- 1179
					if Selectable(zh and "压缩" or "Minify") then -- 1180
						doCompile(true) -- 1180
					end -- 1180
					Separator() -- 1181
					if Selectable(zh and "清理" or "Clean") then -- 1182
						return doClean() -- 1182
					end -- 1182
				end) -- 1177
			end) -- 1177
			if isInEntry then -- 1183
				if waitForWebStart then -- 1184
					BeginDisabled(function() -- 1185
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1185
					end) -- 1185
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1186
					reloadDevEntry() -- 1187
				end -- 1184
			end -- 1183
			do -- 1188
				local changed -- 1188
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1188
				if changed then -- 1188
					View.scale = scaleContent and screenScale or 1 -- 1189
				end -- 1188
			end -- 1188
			do -- 1190
				local changed -- 1190
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1190
				if changed then -- 1190
					config.engineDev = engineDev -- 1191
				end -- 1190
			end -- 1190
			do -- 1192
				local changed -- 1192
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1192
				if changed then -- 1192
					config.webIDETourCompleted = webIDETourCompleted -- 1193
				end -- 1192
			end -- 1192
			if testingThread then -- 1194
				return BeginDisabled(function() -- 1195
					return Button(zh and "开始自动测试" or "Test automatically") -- 1195
				end) -- 1195
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1196
				testingThread = thread(function() -- 1197
					local _ <close> = setmetatable({ }, { -- 1198
						__close = function() -- 1198
							allClear() -- 1199
							testingThread = nil -- 1200
							isInEntry = true -- 1201
							currentEntry = nil -- 1202
							return print("Testing done!") -- 1203
						end -- 1198
					}) -- 1198
					for _, entry in ipairs(allEntries) do -- 1204
						allClear() -- 1205
						print("Start " .. tostring(entry.entryName)) -- 1206
						enterDemoEntry(entry) -- 1207
						sleep(2) -- 1208
						print("Stop " .. tostring(entry.entryName)) -- 1209
					end -- 1204
				end) -- 1197
			end -- 1194
		end) -- 1175
	end -- 1076
end -- 1056
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1211
local iconTex = nil -- 1212
Director.systemScheduler:schedule(once(function() -- 1213
	if Cache:loadAsync(icon) then -- 1213
		iconTex = Texture2D(icon) -- 1213
	end -- 1213
end)) -- 1213
local webStatus = nil -- 1215
local urlClicked = nil -- 1216
local authCode = string.format("%06d", math.random(0, 999999)) -- 1218
local authCodeExpiresAt = os.time() + 30.0 -- 1220
local invalidateAuthCode -- 1221
invalidateAuthCode = function() -- 1221
	authCode = string.format("%06d", math.random(0, 999999)) -- 1222
	authCodeExpiresAt = os.time() + 30.0 -- 1223
end -- 1221
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1221
local getAuthCode -- 1224
getAuthCode = function() -- 1224
	if os.time() >= authCodeExpiresAt then -- 1225
		invalidateAuthCode() -- 1225
	end -- 1225
	return authCode -- 1226
end -- 1224
_module_0["getAuthCode"] = getAuthCode -- 1224
local AuthSession -- 1228
do -- 1228
	local pending = nil -- 1229
	local session = nil -- 1230
	AuthSession = { -- 1232
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1232
			pending = { -- 1234
				sessionId = sessionId, -- 1234
				confirmCode = confirmCode, -- 1235
				expiresAt = expiresAt, -- 1236
				ttl = ttl, -- 1237
				approved = false -- 1238
			} -- 1233
		end, -- 1232
		getPending = function() -- 1240
			return pending -- 1240
		end, -- 1240
		approvePending = function(sessionId) -- 1242
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1243
				pending.approved = true -- 1244
				return true -- 1245
			end -- 1243
			return false -- 1246
		end, -- 1242
		clearPending = function() -- 1248
			pending = nil -- 1248
		end, -- 1248
		setSession = function(sessionId, sessionSecret) -- 1250
			session = { -- 1252
				sessionId = sessionId, -- 1252
				sessionSecret = sessionSecret -- 1253
			} -- 1251
		end, -- 1250
		getSession = function() -- 1255
			return session -- 1255
		end -- 1255
	} -- 1231
end -- 1228
_module_0["AuthSession"] = AuthSession -- 1228
local transparant = Color(0x0) -- 1258
local windowFlags = { -- 1259
	"NoTitleBar", -- 1259
	"NoResize", -- 1259
	"NoMove", -- 1259
	"NoCollapse", -- 1259
	"NoSavedSettings", -- 1259
	"NoFocusOnAppearing", -- 1259
	"NoBringToFrontOnFocus" -- 1259
} -- 1259
local statusFlags = { -- 1268
	"NoTitleBar", -- 1268
	"NoResize", -- 1268
	"NoMove", -- 1268
	"NoCollapse", -- 1268
	"AlwaysAutoResize", -- 1268
	"NoSavedSettings" -- 1268
} -- 1268
local displayWindowFlags = { -- 1276
	"NoDecoration", -- 1276
	"NoSavedSettings", -- 1276
	"NoMove", -- 1276
	"NoScrollWithMouse", -- 1276
	"AlwaysAutoResize", -- 1276
	"NoFocusOnAppearing" -- 1276
} -- 1276
local _anon_func_7 = function(allEntries, currentIndex) -- 1345
	if currentIndex > 1 then -- 1345
		return allEntries[currentIndex - 1] -- 1346
	else -- 1348
		return allEntries[#allEntries] -- 1348
	end -- 1345
end -- 1345
local _anon_func_8 = function(allEntries, currentIndex) -- 1352
	if currentIndex < #allEntries then -- 1352
		return allEntries[currentIndex + 1] -- 1353
	else -- 1355
		return allEntries[1] -- 1355
	end -- 1352
end -- 1352
local _anon_func_9 = function(allEntries) -- 1395
	local _val_0 = allEntries.urlHandlerState -- 1395
	return "other" == _val_0 or "error" == _val_0 -- 1395
end -- 1395
do -- 1285
	local gamepadInputWindowFlags = { -- 1286
		"NoDecoration", -- 1286
		"NoSavedSettings", -- 1286
		"NoMove", -- 1286
		"NoScrollbar", -- 1286
		"NoScrollWithMouse", -- 1286
		"NoFocusOnAppearing", -- 1286
		"NoBringToFrontOnFocus" -- 1286
	} -- 1286
	local initFooter = true -- 1295
	local gamepadInputFocused = false -- 1296
	footerWindow = threadLoop(function() -- 1297
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1298
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1299
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1300
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1301
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1302
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1303
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1304
		if mobileMode then -- 1305
			return -- 1305
		end -- 1305
		local zh = useChinese -- 1306
		if HttpServer.wsConnectionCount > 0 then -- 1307
			return -- 1308
		end -- 1307
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1309
			if App.platform == "Emscripten" then -- 1310
				stop() -- 1312
			else -- 1314
				allClear() -- 1314
				App.devMode = false -- 1315
				App:shutdown() -- 1316
			end -- 1310
		end -- 1309
		do -- 1317
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1318
			if ctrl and Keyboard:isKeyDown("Q") then -- 1319
				stop() -- 1320
			end -- 1319
			if ctrl and Keyboard:isKeyDown("Z") then -- 1321
				reloadCurrentEntry() -- 1322
			end -- 1321
			if ctrl and Keyboard:isKeyDown(",") then -- 1323
				if showFooter then -- 1324
					showStats = not showStats -- 1324
				else -- 1324
					showStats = true -- 1324
				end -- 1324
				showFooter = true -- 1325
				config.showFooter = showFooter -- 1326
				config.showStats = showStats -- 1327
			end -- 1323
			if ctrl and Keyboard:isKeyDown(".") then -- 1328
				if showFooter then -- 1329
					showConsole = not showConsole -- 1329
				else -- 1329
					showConsole = true -- 1329
				end -- 1329
				showFooter = true -- 1330
				config.showFooter = showFooter -- 1331
				config.showConsole = showConsole -- 1332
			end -- 1328
			if ctrl and Keyboard:isKeyDown("/") then -- 1333
				showFooter = not showFooter -- 1334
				config.showFooter = showFooter -- 1335
			end -- 1333
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1336
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1337
			local currentIndex = nil -- 1338
			for i, entry in ipairs(allEntries) do -- 1339
				if currentEntry == entry then -- 1340
					currentIndex = i -- 1341
				end -- 1340
			end -- 1339
			if left then -- 1342
				allClear() -- 1343
				if currentIndex == nil then -- 1344
					currentIndex = #allEntries + 1 -- 1344
				end -- 1344
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1345
			end -- 1342
			if right then -- 1349
				allClear() -- 1350
				if currentIndex == nil then -- 1351
					currentIndex = 0 -- 1351
				end -- 1351
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1352
			end -- 1349
		end -- 1317
		if not showEntry then -- 1356
			return -- 1356
		end -- 1356
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1358
			reloadDevEntry() -- 1362
		end -- 1358
		if initFooter then -- 1363
			initFooter = false -- 1364
		end -- 1363
		local width, height -- 1366
		do -- 1366
			local _obj_0 = App.visualSize -- 1366
			width, height = _obj_0.width, _obj_0.height -- 1366
		end -- 1366
		if isInEntry then -- 1367
			gamepadInputFocused = false -- 1368
		else -- 1370
			SetNextWindowBgAlpha(0.0) -- 1370
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1371
			SetNextWindowPos(Vec2.zero, "Always") -- 1372
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1373
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1374
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1375
						if not gamepadInputFocused then -- 1376
							SetWindowFocus("DoraGamepadInput") -- 1377
							gamepadInputFocused = true -- 1378
						end -- 1376
					end) -- 1375
				end) -- 1374
			end) -- 1373
		end -- 1367
		if isInEntry or showFooter then -- 1380
			SetNextWindowSize(Vec2(width, 50)) -- 1381
			SetNextWindowPos(Vec2(0, height - 50)) -- 1382
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1383
				return PushStyleVar("WindowRounding", 0, function() -- 1384
					return Begin("Footer", windowFlags, function() -- 1385
						Separator() -- 1386
						if iconTex then -- 1387
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1388
								showStats = not showStats -- 1389
								config.showStats = showStats -- 1390
							end -- 1388
							SameLine() -- 1391
						end -- 1387
						if Button(">_", Vec2(30, 30)) then -- 1392
							showConsole = not showConsole -- 1393
							config.showConsole = showConsole -- 1394
						end -- 1392
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1395
							SameLine() -- 1396
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1397
								emit("AppURLHandler", "register") -- 1398
							end -- 1397
						end -- 1395
						if isInEntry and updateState.available then -- 1399
							SameLine() -- 1400
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1401
								allClear() -- 1402
								enterDemoEntry({ -- 1404
									entryName = "SelfUpdater", -- 1404
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1405
								}) -- 1403
							end -- 1401
						end -- 1399
						if not isInEntry then -- 1406
							SameLine() -- 1407
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1408
							local currentIndex = nil -- 1409
							for i, entry in ipairs(allEntries) do -- 1410
								if currentEntry == entry then -- 1411
									currentIndex = i -- 1412
								end -- 1411
							end -- 1410
							if currentIndex then -- 1413
								if currentIndex > 1 then -- 1414
									SameLine() -- 1415
									if Button("<<", Vec2(30, 30)) then -- 1416
										allClear() -- 1417
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1418
									end -- 1416
								end -- 1414
								if currentIndex < #allEntries then -- 1419
									SameLine() -- 1420
									if Button(">>", Vec2(30, 30)) then -- 1421
										allClear() -- 1422
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1423
									end -- 1421
								end -- 1419
							end -- 1413
							SameLine() -- 1424
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1425
								reloadCurrentEntry() -- 1426
							end -- 1425
							if back then -- 1427
								allClear() -- 1428
								isInEntry = true -- 1429
								currentEntry = nil -- 1430
							end -- 1427
						end -- 1406
					end) -- 1385
				end) -- 1384
			end) -- 1383
		end -- 1380
		if isInEntry then -- 1432
			local showURL = true -- 1433
			local webIDEWidth -- 1434
			do -- 1434
				local base -- 1435
				if updateState.available then -- 1435
					base = 460 -- 1435
				else -- 1435
					base = 360 -- 1435
				end -- 1435
				local extra = 35 -- 1436
				webIDEWidth = base + extra -- 1437
			end -- 1434
			if width < webIDEWidth then -- 1438
				showURL = false -- 1438
			end -- 1438
			SetNextWindowBgAlpha(0.0) -- 1439
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1440
			Begin("Web IDE", displayWindowFlags, function() -- 1441
				local pending = AuthSession.getPending() -- 1442
				if pending and os.time() >= pending.expiresAt then -- 1443
					pending = nil -- 1443
				end -- 1443
				local hovered = false -- 1444
				if not pending and showURL then -- 1445
					do -- 1446
						local url -- 1446
						if webStatus ~= nil then -- 1446
							url = webStatus.url -- 1446
						end -- 1446
						if url then -- 1446
							if isDesktop and not config.fullScreen then -- 1447
								if urlClicked then -- 1448
									BeginDisabled(function() -- 1449
										return Button(url) -- 1449
									end) -- 1449
								elseif Button(url) then -- 1450
									urlClicked = once(function() -- 1451
										return sleep(5) -- 1451
									end) -- 1451
									App:openURL("http://localhost:8866") -- 1452
								end -- 1448
							else -- 1454
								TextColored(descColor, url) -- 1454
							end -- 1447
						else -- 1456
							TextColored(descColor, zh and '不可用' or 'not available') -- 1456
						end -- 1446
					end -- 1446
					hovered = IsItemHovered() -- 1457
				else -- 1459
					TextColored(descColor, "(?)") -- 1459
					hovered = IsItemHovered() -- 1460
				end -- 1445
				SameLine() -- 1461
				local themeColor = App.themeColor -- 1462
				if pending then -- 1463
					if not pending.approved then -- 1464
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1465
						local ttl = pending.ttl or 1 -- 1466
						PushStyleColor("Text", themeColor, function() -- 1467
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1468
							hovered = hovered or IsItemHovered() -- 1469
						end) -- 1467
						SameLine() -- 1470
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1471
							AuthSession.approvePending(pending.sessionId) -- 1472
						end -- 1471
						if hovered then -- 1473
							return BeginTooltip(function() -- 1474
								return PushTextWrapPos(280, function() -- 1475
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1476
								end) -- 1475
							end) -- 1474
						end -- 1473
					end -- 1464
				else -- 1478
					PushStyleColor("Text", themeColor, function() -- 1478
						local code = getAuthCode() -- 1479
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1480
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1481
						hovered = hovered or IsItemHovered() -- 1482
					end) -- 1478
					if hovered then -- 1483
						return BeginTooltip(function() -- 1484
							return PushTextWrapPos(280, function() -- 1485
								local url -- 1486
								if webStatus ~= nil then -- 1486
									url = webStatus.url -- 1486
								end -- 1486
								if url then -- 1486
									local address -- 1487
									if showURL then -- 1487
										address = "Web IDE" -- 1487
									else -- 1487
										address = url -- 1487
									end -- 1487
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1488
								else -- 1490
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1490
								end -- 1486
							end) -- 1485
						end) -- 1484
					end -- 1483
				end -- 1463
			end) -- 1441
		end -- 1432
		if not isInEntry then -- 1491
			SetNextWindowSize(Vec2(50, 50)) -- 1492
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1493
			PushStyleColor("WindowBg", transparant, function() -- 1494
				return Begin("Show", displayWindowFlags, function() -- 1494
					if width >= 370 then -- 1495
						local changed -- 1496
						changed, showFooter = Checkbox("##dev", showFooter) -- 1496
						if changed then -- 1496
							config.showFooter = showFooter -- 1497
						end -- 1496
					end -- 1495
				end) -- 1494
			end) -- 1494
		end -- 1491
		if isInEntry or showFooter then -- 1499
			if showStats then -- 1500
				PushStyleVar("WindowRounding", 0, function() -- 1501
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1502
					SetNextWindowSize(Vec2(0, height - 50)) -- 1503
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1504
					config.showStats = showStats -- 1505
				end) -- 1501
			end -- 1500
			if showConsole then -- 1506
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1507
				return PushStyleVar("WindowRounding", 6, function() -- 1508
					return ShowConsole() -- 1509
				end) -- 1508
			end -- 1506
		end -- 1499
	end) -- 1297
end -- 1285
do -- 1512
	local MaxWidth <const> = 960 -- 1513
	local toolOpen = false -- 1515
	local filterText = nil -- 1516
	allEntries.anyEntryMatched = false -- 1517
	allEntries.match = function(name) -- 1518
		local res = not filterText or name:lower():match(filterText) -- 1519
		if res then -- 1520
			allEntries.anyEntryMatched = true -- 1520
		end -- 1520
		return res -- 1521
	end -- 1518
	allEntries.thinSep = function() -- 1523
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1523
			return ImGui.SeparatorText("") -- 1523
		end) -- 1523
	end -- 1523
	entryWindow = threadLoop(function() -- 1524
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1525
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1526
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1527
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1528
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1529
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1530
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1531
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1532
		local connected = syncWebIDEControl() -- 1533
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1535
			if not allEntries.pendingPackagePath then -- 1536
				local path = App:takeReceivedFile() -- 1537
				if path ~= "" then -- 1538
					allEntries.pendingPackagePath = path -- 1538
				end -- 1538
			end -- 1536
			if allEntries.pendingPackagePath then -- 1539
				allEntries.mobileControl.pendingUIMode = true -- 1539
			end -- 1539
		end -- 1535
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1541
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1542
			allEntries.mobileControl.pendingUIMode = nil -- 1543
			applyUIMode(nextMode) -- 1544
		end -- 1541
		if mobileMode and not connected then -- 1545
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1546
				local _list_0 = getMobileFeedEntries() -- 1547
				for _index_0 = 1, #_list_0 do -- 1547
					local entry = _list_0[_index_0] -- 1547
					if entry.fileName == allEntries.importFocusedFile then -- 1548
						feedHost:emit("RestoreFeedEntry", entry) -- 1549
						allEntries.importReveal = false -- 1550
						break -- 1551
					end -- 1548
				end -- 1547
			end -- 1546
			if isInEntry and not feedHost then -- 1552
				applyUIMode(true) -- 1552
			end -- 1552
			return -- 1553
		end -- 1545
		if App.fpsLimited ~= config.fpsLimited then -- 1554
			config.fpsLimited = App.fpsLimited -- 1555
		end -- 1554
		if App.targetFPS ~= config.targetFPS then -- 1556
			config.targetFPS = App.targetFPS -- 1557
		end -- 1556
		if View.vsync ~= config.vsync then -- 1558
			config.vsync = View.vsync -- 1559
		end -- 1558
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1560
			config.fixedFPS = Director.scheduler.fixedFPS -- 1561
		end -- 1560
		if Director.profilerSending ~= config.webProfiler then -- 1562
			config.webProfiler = Director.profilerSending -- 1563
		end -- 1562
		if urlClicked then -- 1564
			local _, result = coroutine.resume(urlClicked) -- 1565
			if result then -- 1566
				coroutine.close(urlClicked) -- 1567
				urlClicked = nil -- 1568
			end -- 1566
		end -- 1564
		if not isInEntry then -- 1569
			return -- 1569
		end -- 1569
		local zh = useChinese -- 1570
		local themeColor = App.themeColor -- 1571
		if connected then -- 1572
			local width, height -- 1573
			do -- 1573
				local _obj_0 = App.visualSize -- 1573
				width, height = _obj_0.width, _obj_0.height -- 1573
			end -- 1573
			SetNextWindowBgAlpha(0.5) -- 1574
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1575
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1576
				Separator() -- 1577
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1578
				if iconTex then -- 1579
					Image(icon, Vec2(24, 24)) -- 1580
					SameLine() -- 1581
				end -- 1579
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1582
				TextColored(descColor, slogon) -- 1583
				return Separator() -- 1584
			end) -- 1576
			return -- 1585
		end -- 1572
		if not showEntry then -- 1586
			return -- 1586
		end -- 1586
		local fullWidth, height -- 1588
		do -- 1588
			local _obj_0 = App.visualSize -- 1588
			fullWidth, height = _obj_0.width, _obj_0.height -- 1588
		end -- 1588
		local width = math.min(MaxWidth, fullWidth) -- 1589
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1590
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1591
		SetNextWindowPos(Vec2.zero) -- 1592
		SetNextWindowBgAlpha(0) -- 1593
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1594
		do -- 1595
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1596
				return Begin("Dora Dev", windowFlags, function() -- 1597
					Dummy(Vec2(fullWidth - 20, 0)) -- 1598
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1599
					SameLine() -- 1600
					if Button(zh and "Go 模式" or "Go Mode") then -- 1601
						setUIMode("mobile") -- 1602
					end -- 1601
					if fullWidth >= 540 then -- 1603
						SameLine() -- 1604
						Dummy(Vec2(fullWidth - 540, 0)) -- 1605
						SameLine() -- 1606
						SetNextItemWidth(zh and -95 or -140) -- 1607
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1608
							"AutoSelectAll" -- 1608
						}) then -- 1608
							config.filter = filterBuf.text -- 1609
							allEntries.importFocusedFile = nil -- 1610
							allEntries.importReveal = false -- 1611
						end -- 1608
						SameLine() -- 1612
						if Button(zh and '下载' or 'Download') then -- 1613
							ImGui.OpenPopup("project-download") -- 1613
						end -- 1613
						ImGui.BeginPopup("project-download", function() -- 1614
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1615
								emit("RepositoryImport", nil) -- 1616
							end -- 1615
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1617
								allClear() -- 1618
								return enterDemoEntry({ -- 1620
									entryName = "ResourceDownloader", -- 1620
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1621
								}) -- 1619
							end -- 1617
						end) -- 1614
					end -- 1603
					return Separator() -- 1622
				end) -- 1597
			end) -- 1596
		end -- 1595
		allEntries.anyEntryMatched = false -- 1624
		SetNextWindowPos(Vec2(0, 50)) -- 1625
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1626
		local scrollbarSize <const> = 25 -- 1628
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1629
		do -- 1630
			return PushStyleColor("WindowBg", transparant, function() -- 1631
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1632
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1633
						return PushStyleVar("Alpha", 1, function() -- 1634
							return Begin("Content", windowFlags, function() -- 1635
								local DemoViewWidth <const> = 220 -- 1636
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1637
								if filterText then -- 1638
									filterText = filterText:lower() -- 1638
								end -- 1638
								if App.platform == "Emscripten" then -- 1639
									Dora.globals.webProjects.draw(zh, themeColor) -- 1640
									allEntries.anyEntryMatched = true -- 1641
								end -- 1639
								if #gamesInDev > 0 then -- 1642
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1643
									Columns(columns, false) -- 1644
									local realViewWidth = GetColumnWidth() - 50 -- 1645
									for _index_0 = 1, #gamesInDev do -- 1646
										local game = gamesInDev[_index_0] -- 1646
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1647
										local displayName -- 1656
										if repo then -- 1656
											if zh then -- 1657
												displayName = repo.title.zh -- 1657
											else -- 1657
												displayName = repo.title.en -- 1657
											end -- 1657
										end -- 1656
										if displayName == nil then -- 1658
											displayName = gameName -- 1658
										end -- 1658
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1659
											allEntries.anyEntryMatched = true -- 1660
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1661
											SameLine() -- 1662
											if allEntries.importFocusedFile == fileName then -- 1663
												PushStyleColor("Text", themeColor, function() -- 1664
													return TextWrapped(displayName) -- 1664
												end) -- 1664
											else -- 1666
												TextWrapped(displayName) -- 1666
											end -- 1663
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1667
												ImGui.SetScrollHereY(0.5) -- 1668
												allEntries.importReveal = false -- 1669
											end -- 1667
											if columns > 1 then -- 1670
												if bannerFile and bannerTex then -- 1671
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1672
													local displayWidth <const> = realViewWidth -- 1673
													texHeight = displayWidth * texHeight / texWidth -- 1674
													texWidth = displayWidth -- 1675
													Dummy(Vec2.zero) -- 1676
													SameLine() -- 1677
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1678
												end -- 1671
												if game.needsBuild then -- 1679
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1680
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1681
													enterDemoEntry(game) -- 1682
												end -- 1679
											else -- 1684
												if bannerFile and bannerTex then -- 1684
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1685
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1686
													local sizing = 0.8 -- 1687
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1688
													texWidth = displayWidth * sizing -- 1689
													if texWidth > 500 then -- 1690
														sizing = 0.6 -- 1691
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1692
														texWidth = displayWidth * sizing -- 1693
													end -- 1690
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1694
													Dummy(Vec2(padding, 0)) -- 1695
													SameLine() -- 1696
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1697
												end -- 1684
												if game.needsBuild then -- 1698
													ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1699
												elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1700
													enterDemoEntry(game) -- 1701
												end -- 1698
											end -- 1670
											if #tests == 0 and #examples == 0 then -- 1702
												allEntries.thinSep() -- 1703
											end -- 1702
											NextColumn() -- 1704
										end -- 1659
										local showSep = false -- 1705
										if #examples > 0 then -- 1706
											local showExample = false -- 1707
											for _index_1 = 1, #examples do -- 1708
												local _des_0 = examples[_index_1] -- 1708
												local entryName = _des_0.entryName -- 1708
												if allEntries.match(entryName) then -- 1709
													showExample = true -- 1709
													break -- 1709
												end -- 1709
											end -- 1708
											if showExample then -- 1710
												showSep = true -- 1711
												Columns(1, false) -- 1712
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1713
												SameLine() -- 1714
												local opened -- 1715
												if (filterText ~= nil) then -- 1715
													opened = showExample -- 1715
												else -- 1715
													opened = false -- 1715
												end -- 1715
												if game.exampleOpen == nil then -- 1716
													game.exampleOpen = opened -- 1716
												end -- 1716
												SetNextItemOpen(game.exampleOpen) -- 1717
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1718
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1719
														Columns(maxColumns, false) -- 1720
														for _index_1 = 1, #examples do -- 1721
															local example = examples[_index_1] -- 1721
															local entryName = example.entryName -- 1722
															if not allEntries.match(entryName) then -- 1723
																goto _continue_0 -- 1723
															end -- 1723
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1724
																if Button(entryName, Vec2(-1, 40)) then -- 1725
																	enterDemoEntry(example) -- 1726
																end -- 1725
																return NextColumn() -- 1727
															end) -- 1724
															opened = true -- 1728
															::_continue_0:: -- 1722
														end -- 1721
													end) -- 1719
												end) -- 1718
												game.exampleOpen = opened -- 1729
											end -- 1710
										end -- 1706
										if #tests > 0 then -- 1730
											local showTest = false -- 1731
											for _index_1 = 1, #tests do -- 1732
												local _des_0 = tests[_index_1] -- 1732
												local entryName = _des_0.entryName -- 1732
												if allEntries.match(entryName) then -- 1733
													showTest = true -- 1733
													break -- 1733
												end -- 1733
											end -- 1732
											if showTest then -- 1734
												showSep = true -- 1735
												Columns(1, false) -- 1736
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1737
												SameLine() -- 1738
												local opened -- 1739
												if (filterText ~= nil) then -- 1739
													opened = showTest -- 1739
												else -- 1739
													opened = false -- 1739
												end -- 1739
												if game.testOpen == nil then -- 1740
													game.testOpen = opened -- 1740
												end -- 1740
												SetNextItemOpen(game.testOpen) -- 1741
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1742
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1743
														Columns(maxColumns, false) -- 1744
														for _index_1 = 1, #tests do -- 1745
															local test = tests[_index_1] -- 1745
															local entryName = test.entryName -- 1746
															if not allEntries.match(entryName) then -- 1747
																goto _continue_0 -- 1747
															end -- 1747
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1748
																if Button(entryName, Vec2(-1, 40)) then -- 1749
																	enterDemoEntry(test) -- 1750
																end -- 1749
																return NextColumn() -- 1751
															end) -- 1748
															opened = true -- 1752
															::_continue_0:: -- 1746
														end -- 1745
													end) -- 1743
												end) -- 1742
												game.testOpen = opened -- 1753
											end -- 1734
										end -- 1730
										if showSep then -- 1754
											Columns(1, false) -- 1755
											allEntries.thinSep() -- 1756
											Columns(columns, false) -- 1757
										end -- 1754
									end -- 1646
								end -- 1642
								if #doraTools > 0 then -- 1758
									local showTool = false -- 1759
									for _index_0 = 1, #doraTools do -- 1760
										local _des_0 = doraTools[_index_0] -- 1760
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1760
										local displayName -- 1761
										if repo then -- 1761
											if zh then -- 1762
												displayName = repo.title.zh -- 1762
											else -- 1762
												displayName = repo.title.en -- 1762
											end -- 1762
										end -- 1761
										if displayName == nil then -- 1763
											displayName = entryName -- 1763
										end -- 1763
										if allEntries.match(displayName) then -- 1764
											showTool = true -- 1764
											break -- 1764
										end -- 1764
									end -- 1760
									if not showTool then -- 1765
										goto endEntry -- 1765
									end -- 1765
									Columns(1, false) -- 1766
									TextColored(themeColor, "Dora SSR:") -- 1767
									SameLine() -- 1768
									Text(zh and "开发支持" or "Development Support") -- 1769
									Separator() -- 1770
									if #doraTools > 0 then -- 1771
										local opened -- 1772
										if (filterText ~= nil) then -- 1772
											opened = showTool -- 1772
										else -- 1772
											opened = false -- 1772
										end -- 1772
										SetNextItemOpen(toolOpen) -- 1773
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1774
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1775
												Columns(maxColumns, false) -- 1776
												for _index_0 = 1, #doraTools do -- 1777
													local tool = doraTools[_index_0] -- 1777
													local entryName, repo = tool.entryName, tool.repo -- 1778
													local displayName -- 1779
													if repo then -- 1779
														if zh then -- 1780
															displayName = repo.title.zh -- 1780
														else -- 1780
															displayName = repo.title.en -- 1780
														end -- 1780
													end -- 1779
													if displayName == nil then -- 1781
														displayName = entryName -- 1781
													end -- 1781
													if not allEntries.match(displayName) then -- 1782
														goto _continue_0 -- 1782
													end -- 1782
													if Button(displayName, Vec2(-1, 40)) then -- 1783
														enterDemoEntry(tool) -- 1784
													end -- 1783
													NextColumn() -- 1785
													::_continue_0:: -- 1778
												end -- 1777
												Columns(1, false) -- 1786
												opened = true -- 1787
											end) -- 1775
										end) -- 1774
										toolOpen = opened -- 1788
									end -- 1771
								end -- 1758
								::endEntry:: -- 1789
								if not allEntries.anyEntryMatched then -- 1790
									SetNextWindowBgAlpha(0) -- 1791
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1792
									Begin("Entries Not Found", displayWindowFlags, function() -- 1793
										Separator() -- 1794
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1795
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1796
										return Separator() -- 1797
									end) -- 1793
								end -- 1790
								Columns(1, false) -- 1798
								Dummy(Vec2(100, 80)) -- 1799
								return ScrollWhenDraggingOnVoid() -- 1800
							end) -- 1635
						end) -- 1634
					end) -- 1633
				end) -- 1632
			end) -- 1631
		end -- 1630
	end) -- 1524
end -- 1512
if not (App.platform == "Emscripten") then -- 1805
	local sceneModuleCache = moduleCache -- 1806
	moduleCache = { } -- 1807
	webStatus = oldRequire("Script.Dev.WebServer") -- 1808
	moduleCache = sceneModuleCache -- 1809
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1810
		thread(function() -- 1811
			wait(function() -- 1812
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1812
			end) -- 1812
			if App.webIDEEnabled then -- 1813
				return emit("AppWebView", "/ide/show", true) -- 1813
			end -- 1813
		end) -- 1811
	end -- 1810
end -- 1805
local _anon_func_10 = function(saved) -- 1836
	local _val_0 = saved.kind -- 1836
	return "local" == _val_0 or "discover" == _val_0 -- 1836
end -- 1836
local _anon_func_11 = function(saved) -- 1840
	local _val_0 = saved.activeTab -- 1840
	return "local" == _val_0 or "discover" == _val_0 -- 1840
end -- 1840
local _anon_func_12 = function(webStatus) -- 2005
	if webStatus ~= nil then -- 2005
		return webStatus.url -- 2005
	end -- 2005
	return nil -- 2005
end -- 2005
startMobileUI = function() -- 1815
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1816
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1817
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1818
	local getMobileFeedResources -- 1819
	do -- 1819
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1819
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1819
	end -- 1819
	local loadCachedCatalog -- 1820
	do -- 1820
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1820
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1820
	end -- 1820
	local getResourceInstallPath, getInstalledCatalogResource -- 1821
	do -- 1821
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1821
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1821
	end -- 1821
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1822
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1823
	local feedOptions = nil -- 1824
	local mobileLaunchErrors = { } -- 1825
	local withMobileLaunchErrors -- 1826
	withMobileLaunchErrors = function(items) -- 1826
		for _index_0 = 1, #items do -- 1827
			local item = items[_index_0] -- 1827
			item.launchError = mobileLaunchErrors[item.id] -- 1828
		end -- 1827
		return items -- 1829
	end -- 1826
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1830
	local loadRememberedMobileFeedState -- 1831
	loadRememberedMobileFeedState = function() -- 1831
		local raw = rememberedMobileFeedData -- 1832
		if not (type(raw) == "string" and raw ~= "") then -- 1833
			return -- 1833
		end -- 1833
		local ok, saved = pcall(json.decode, raw) -- 1834
		if not (ok and type(saved) == "table") then -- 1835
			return -- 1835
		end -- 1835
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1836
			local state = { -- 1837
				activeTab = saved.kind -- 1837
			} -- 1837
			state[saved.kind] = saved -- 1838
			return state -- 1839
		end -- 1836
		local state = { -- 1840
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1840
		} -- 1840
		local _list_0 = { -- 1841
			"local", -- 1841
			"discover" -- 1841
		} -- 1841
		for _index_0 = 1, #_list_0 do -- 1841
			local kind = _list_0[_index_0] -- 1841
			local entry = saved[kind] -- 1842
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1843
				state[kind] = entry -- 1843
			end -- 1843
		end -- 1841
		return state -- 1844
	end -- 1831
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1845
		activeTab = "local" -- 1845
	} -- 1845
	local rememberMobileFeedEntry -- 1846
	rememberMobileFeedEntry = function(entry) -- 1846
		rememberedMobileFeedState.activeTab = entry.kind -- 1847
		rememberedMobileFeedState[entry.kind] = { -- 1849
			id = entry.id, -- 1849
			kind = entry.kind, -- 1850
			workDir = entry.workDir, -- 1851
			fileName = entry.fileName -- 1852
		} -- 1848
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1854
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1855
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1856
			rememberedMobileFeedData -- 1856
		}) -- 1856
	end -- 1846
	local restartMobileFeed -- 1857
	restartMobileFeed = function(entry) -- 1857
		if feedHost then -- 1858
			feedHost:removeFromParent(true) -- 1858
		end -- 1858
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1859
		local initialEntries = { } -- 1860
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1861
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1862
		feedOptions.initialEntries = initialEntries -- 1863
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1864
	end -- 1857
	local startMobilePlay -- 1865
	startMobilePlay = function(entry, resumeRemix) -- 1865
		if resumeRemix == nil then -- 1865
			resumeRemix = false -- 1865
		end -- 1865
		if HttpServer.wsConnectionCount > 0 then -- 1866
			return -- 1866
		end -- 1866
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1867
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1868
			if resumeRemix and remixHost and remixHost.parent then -- 1869
				remixHost.visible = true -- 1870
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1871
			else -- 1873
				restartMobileFeed(entry) -- 1873
			end -- 1869
			return -- 1874
		end -- 1867
		local originFeed = feedHost -- 1875
		local originRemix = resumeRemix and remixHost or nil -- 1876
		if originRemix then -- 1877
			originRemix.visible = false -- 1878
		else -- 1880
			if remixHost then -- 1880
				remixHost:removeFromParent(true) -- 1880
			end -- 1880
			remixHost = nil -- 1881
		end -- 1877
		mobileLaunchErrors[entry.id] = nil -- 1882
		entry.launchError = nil -- 1883
		local playActive = true -- 1884
		local playHost = nil -- 1885
		local restoreMobileFeed -- 1886
		restoreMobileFeed = function() -- 1886
			if not playActive then -- 1887
				return -- 1887
			end -- 1887
			playActive = false -- 1888
			if playHost and playHost.parent then -- 1890
				playHost:removeFromParent(true) -- 1890
			end -- 1890
			playHost = nil -- 1891
			allClear() -- 1892
			isInEntry = true -- 1893
			currentEntry = nil -- 1894
			if originRemix and originRemix.parent and mobileMode then -- 1895
				originRemix.visible = true -- 1896
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1897
			else -- 1899
				return restartMobileFeed(entry) -- 1899
			end -- 1895
		end -- 1886
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1901
			onExit = function() -- 1901
				return restoreMobileFeed() -- 1901
			end, -- 1901
			onRuntimeError = function() -- 1902
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1903
				return restoreMobileFeed() -- 1904
			end -- 1902
		})) -- 1900
		return thread(function() -- 1906
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1910
			if not playActive then -- 1911
				return -- 1911
			end -- 1911
			if success then -- 1912
				if originFeed and originFeed.parent then -- 1913
					originFeed.visible = false -- 1913
				end -- 1913
				return -- 1914
			end -- 1912
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1915
			return restoreMobileFeed() -- 1916
		end) -- 1906
	end -- 1865
	feedOptions = { -- 1918
		takeReceivedFile = function() -- 1918
			if allEntries.pendingPackagePath then -- 1919
				local path = allEntries.pendingPackagePath -- 1920
				allEntries.pendingPackagePath = nil -- 1921
				return path -- 1922
			end -- 1919
			return App:takeReceivedFile() -- 1923
		end, -- 1918
		onSwitchMode = function() -- 1924
			if HttpServer.wsConnectionCount == 0 then -- 1924
				allEntries.mobileControl.pendingUIMode = false -- 1924
			end -- 1924
		end, -- 1924
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1925
		getLocalEntries = function(importedProjectPath) -- 1926
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1927
			feedOptions.dirtyProjectPath = nil -- 1928
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1929
			local cached = loadCachedCatalog() -- 1930
			if cached.success and cached.snapshot then -- 1931
				for _index_0 = 1, #items do -- 1932
					local entry = items[_index_0] -- 1932
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1933
					if resource then -- 1934
						entry.resource = resource -- 1935
						entry.catalogCommit = cached.snapshot.commit -- 1936
					end -- 1934
				end -- 1932
			end -- 1931
			return items -- 1937
		end, -- 1926
		syncDiscover = function(onProgress, onDone, force) -- 1938
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1938
		end, -- 1938
		getDiscoverEntries = function() -- 1939
			local cached = loadCachedCatalog() -- 1940
			if not (cached.success and cached.snapshot) then -- 1941
				return { } -- 1941
			end -- 1941
			local items = { } -- 1942
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1943
			for _index_0 = 1, #_list_0 do -- 1943
				local resource = _list_0[_index_0] -- 1943
				local installed = lifecycle.isMobileResourceReady(resource) -- 1944
				local installPath = getResourceInstallPath(resource.id) -- 1945
				items[#items + 1] = { -- 1947
					id = resource.id, -- 1947
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1948
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 1949
					kind = "discover", -- 1950
					bannerFile = resource.bannerPath, -- 1951
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 1952
					sourceUrl = resource.versions[1].sources[1].url, -- 1953
					workDir = installed and installPath or nil, -- 1954
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 1955
					installed = installed, -- 1956
					resource = resource, -- 1957
					catalogCommit = cached.snapshot.commit, -- 1958
					launchError = mobileLaunchErrors[resource.id] -- 1959
				} -- 1946
			end -- 1943
			return items -- 1961
		end, -- 1939
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 1962
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 1963
				return onDone(result.success, result.entry, result.message, result.repairable) -- 1964
			end), repairIncomplete, isCanceled) -- 1963
		end, -- 1962
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 1966
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 1967
				return onDone(result.success, result.entry, result.message, result.forceable) -- 1968
			end), isCanceled) -- 1967
		end, -- 1966
		createProject = function(name, language) -- 1970
			local result = projectCreate.createMobileProject(name, language) -- 1971
			if not result.success then -- 1972
				return result -- 1972
			end -- 1972
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 1973
			for _index_0 = 1, #_list_0 do -- 1973
				local entry = _list_0[_index_0] -- 1973
				if entry.workDir == result.workDir then -- 1974
					return { -- 1975
						success = true, -- 1975
						entry = entry -- 1975
					} -- 1975
				end -- 1974
			end -- 1973
			return { -- 1976
				success = false, -- 1976
				error = "created-project-not-found" -- 1976
			} -- 1976
		end, -- 1970
		onPlay = function(entry) -- 1977
			return startMobilePlay(entry) -- 1977
		end, -- 1977
		onRemix = function(entry, createProject) -- 1978
			if HttpServer.wsConnectionCount > 0 then -- 1979
				return -- 1979
			end -- 1979
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 1980
			local originFeed = feedHost -- 1981
			feedHost.visible = false -- 1982
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 1984
				entry = entry, -- 1984
				createProject = createProject, -- 1985
				onProjectChanged = function(current) -- 1986
					feedOptions.dirtyProjectPath = current.workDir -- 1986
				end, -- 1986
				onBack = function() -- 1987
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 1988
						if entry.workDir then -- 1989
							originFeed:emit("RestoreFeedEntry", entry) -- 1989
						end -- 1989
						originFeed.visible = true -- 1990
					end -- 1988
				end, -- 1987
				onPlay = function(current) -- 1991
					return startMobilePlay(current, true) -- 1991
				end -- 1991
			})) -- 1983
		end -- 1978
	} -- 1917
	if not (App.platform == "Emscripten") then -- 1994
		feedOptions.onOpenWebIDE = function() -- 1995
			if HttpServer.wsConnectionCount > 0 then -- 1996
				return -- 1996
			end -- 1996
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 1997
			return trackMobileHost(panel.startMobileWebIDE({ -- 1999
				getState = function() -- 1999
					local code = getAuthCode() -- 2000
					local now = os.time() -- 2001
					local pending = AuthSession.getPending() -- 2002
					if pending and now >= pending.expiresAt then -- 2003
						pending = nil -- 2003
					end -- 2003
					return { -- 2005
						url = _anon_func_12(webStatus), -- 2005
						pin = code, -- 2006
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2007
						pending = pending -- 2008
					} -- 2004
				end, -- 1999
				approve = AuthSession.approvePending -- 2010
			})) -- 1998
		end -- 1995
	end -- 1994
	return restartMobileFeed() -- 2012
end -- 1815
if mobileMode then -- 2014
	applyUIMode(true) -- 2014
end -- 2014
return _module_0 -- 1
