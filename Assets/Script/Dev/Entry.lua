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
			local GodotNodeClass = Dora.GodotNode -- 973
			if GodotNodeClass and "function" == type(GodotNodeClass.importProjectAsync) then -- 974
				local workDir = Path:getPath(file) -- 975
				if Content:exist(Path(workDir, "project.godot")) then -- 976
					local needPrepare = false -- 977
					local _list_0 = Content:glob(workDir, { -- 978
						"**/*.import", -- 978
						"!**/.*/**" -- 978
					}, nil, false) -- 978
					for _index_0 = 1, #_list_0 do -- 978
						local imp = _list_0[_index_0] -- 978
						local impBody = Content:load(Path(workDir, imp)) -- 979
						if "string" == type(impBody) then -- 980
							local source = impBody:match('source_file%s*=%s*"res://([^"]+)"') -- 981
							for dest in impBody:gmatch('"res://([^"]+)"') do -- 982
								if dest ~= source and not Content:exist(Path(workDir, dest)) then -- 983
									needPrepare = true -- 984
									break -- 985
								end -- 983
							end -- 982
							if needPrepare then -- 986
								break -- 986
							end -- 986
						end -- 980
					end -- 978
					if needPrepare then -- 987
						print("Godot project caches missing, preparing: " .. workDir) -- 988
						local prepDone = nil -- 989
						local okPrep, errPrep = pcall(GodotNodeClass.importProjectAsync, GodotNodeClass, workDir, function(available, text) -- 990
							prepDone = text or (available and "ok" or "unavailable") -- 991
						end) -- 990
						if okPrep then -- 992
							local prepDeadline = App.runningTime + 1800 -- 993
							wait(function() -- 994
								return prepDone ~= nil or App.runningTime >= prepDeadline -- 994
							end) -- 994
							print("Godot project prepare: " .. (prepDone or "timed out")) -- 995
						else -- 997
							print("Godot project prepare failed: " .. tostring(errPrep)) -- 997
						end -- 992
					end -- 987
				end -- 976
			end -- 974
			return enterEntryAsync({ -- 998
				entryName = Path:getName(Path:getPath(file)), -- 998
				fileName = Path:replaceExt(file, ""), -- 998
				workDir = Path:getPath(file), -- 998
				runKind = "project" -- 998
			}) -- 998
		end)) -- 965
	end) -- 964
	_with_0:gslot("RepositoryImportDone", function() -- 999
		return Director.systemScheduler:schedule(once(function() -- 1000
			stop() -- 1001
			if allEntries.importRestoreIDE then -- 1002
				allEntries.importRestoreIDE = false -- 1003
				return emit("AppWebView", "/ide/show", true) -- 1004
			end -- 1002
		end)) -- 1000
	end) -- 999
	_with_0:gslot("RepositoryImportReveal", function(file) -- 1005
		return Director.systemScheduler:schedule(once(function() -- 1006
			stop() -- 1007
			updateEntries() -- 1008
			allEntries.importFocusedFile = Path:replaceExt(file, "") -- 1009
			allEntries.importReveal = true -- 1010
		end)) -- 1006
	end) -- 1005
	return _with_0 -- 901
end -- 900
setupEventHandlers() -- 1013
clearTempFiles() -- 1014
local downloadFile -- 1016
downloadFile = function(url, target) -- 1016
	return Director.systemScheduler:schedule(once(function() -- 1016
		local success = HttpClient:downloadAsync(url, target, 30, function(current, total) -- 1017
			if quit then -- 1018
				return true -- 1018
			end -- 1018
			emit("AppWS", "Send", json.encode({ -- 1020
				name = "Download", -- 1020
				url = url, -- 1020
				status = "downloading", -- 1020
				progress = current / total -- 1021
			})) -- 1019
			return false -- 1017
		end) -- 1017
		return emit("AppWS", "Send", json.encode(success and { -- 1024
			name = "Download", -- 1024
			url = url, -- 1024
			status = "completed", -- 1024
			progress = 1.0 -- 1025
		} or { -- 1027
			name = "Download", -- 1027
			url = url, -- 1027
			status = "failed", -- 1027
			progress = 0.0 -- 1028
		})) -- 1023
	end)) -- 1016
end -- 1016
_module_0["downloadFile"] = downloadFile -- 1016
local _anon_func_5 = function(GetProjectSearchPaths, entry, file, require, workDir) -- 1042
	if workDir == nil then -- 1042
		workDir = entry.projectPath or Path:getPath(file) -- 1042
	end -- 1042
	local _list_0 = GetProjectSearchPaths(workDir) -- 1043
	for _index_0 = 1, #_list_0 do -- 1043
		local directory = _list_0[_index_0] -- 1043
		Content:insertSearchPath(1, directory) -- 1044
	end -- 1043
	local result = require(file) -- 1045
	if "function" == type(result) then -- 1046
		result(entry.argument) -- 1046
	end -- 1046
	return nil -- 1047
end -- 1042
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1079
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1079
	label.alignment = "Left" -- 1080
	label.textWidth = width - fontSize -- 1081
	label.text = err -- 1082
	return label -- 1079
end -- 1079
enterEntryAsync = function(entry) -- 1031
	allEntries.runId = allEntries.runId + 1 -- 1032
	local launchRunId = allEntries.runId -- 1033
	isInEntry = false -- 1034
	App.idled = false -- 1035
	emit(Profiler.EventName, "ClearLoader") -- 1036
	currentEntry = entry -- 1037
	local file, workDir = entry.fileName, entry.workDir -- 1038
	sleep() -- 1039
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1040
		return false, "superseded" -- 1040
	end -- 1040
	local success, failure = xpcall(_anon_func_5, function(msg) -- 1047
		return debug.traceback(msg) -- 1049
	end, GetProjectSearchPaths, entry, file, require, workDir) -- 1041
	if launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry then -- 1050
		return false, "superseded" -- 1050
	end -- 1050
	if not success then -- 1051
		local err = failure -- 1052
		Log("Error", err) -- 1053
		allClear() -- 1054
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1055
		local viewWidth, viewHeight -- 1056
		do -- 1056
			local _obj_0 = View.size -- 1056
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1056
		end -- 1056
		local width, height = viewWidth - 20, viewHeight - 20 -- 1057
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1058
		Director.ui:addChild((function() -- 1059
			local root = AlignNode() -- 1059
			do -- 1060
				local _obj_0 = App.bufferSize -- 1060
				width, height = _obj_0.width, _obj_0.height -- 1060
			end -- 1060
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1061
			root:onAppChange(function(settingName) -- 1062
				if settingName == "Size" then -- 1062
					do -- 1063
						local _obj_0 = App.bufferSize -- 1063
						width, height = _obj_0.width, _obj_0.height -- 1063
					end -- 1063
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1064
				end -- 1062
			end) -- 1062
			root:addChild((function() -- 1065
				local _with_0 = ScrollArea({ -- 1066
					width = width, -- 1066
					height = height, -- 1067
					paddingX = 0, -- 1068
					paddingY = 50, -- 1069
					viewWidth = height, -- 1070
					viewHeight = height -- 1071
				}) -- 1065
				root:onAlignLayout(function(w, h) -- 1073
					_with_0.position = Vec2(w / 2, h / 2) -- 1074
					w = w - 20 -- 1075
					h = h - 20 -- 1076
					_with_0.view.children.first.textWidth = w - fontSize -- 1077
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1078
				end) -- 1073
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1079
				return _with_0 -- 1065
			end)()) -- 1065
			return root -- 1059
		end)()) -- 1059
	end -- 1051
	return success, failure -- 1083
end -- 1031
_module_0["enterEntryAsync"] = enterEntryAsync -- 1031
local enterDemoEntry -- 1085
enterDemoEntry = function(entry) -- 1085
	return thread(function() -- 1085
		return enterEntryAsync(entry) -- 1085
	end) -- 1085
end -- 1085
local reloadCurrentEntry -- 1087
reloadCurrentEntry = function() -- 1087
	if currentEntry then -- 1088
		allClear() -- 1089
		return enterDemoEntry(currentEntry) -- 1090
	end -- 1088
end -- 1087
Director.clearColor = Color(0xff1a1a1a) -- 1092
local descColor = Color(0xffa1a1a1) -- 1093
local extraOperations -- 1096
do -- 1096
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1097
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1098
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1099
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1100
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1101
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1102
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1103
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1104
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1105
	local ossLicenses = nil -- 1106
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1107
	local workspaceState = { -- 1108
		failedSetFolder = false, -- 1108
		copyPathFeedbackUntil = 0 -- 1108
	} -- 1108
	local statusFlags = { -- 1109
		"NoResize", -- 1109
		"NoMove", -- 1109
		"NoCollapse", -- 1109
		"AlwaysAutoResize", -- 1109
		"NoSavedSettings" -- 1109
	} -- 1109
	extraOperations = function() -- 1116
		local zh = useChinese -- 1117
		if isDesktop then -- 1118
			local alwaysOnTop = config.alwaysOnTop -- 1119
			do -- 1120
				local changed -- 1120
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1120
				if changed then -- 1120
					App.alwaysOnTop = alwaysOnTop -- 1121
					config.alwaysOnTop = alwaysOnTop -- 1122
				end -- 1120
			end -- 1120
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1123
			do -- 1124
				local changed -- 1124
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1124
				if changed then -- 1124
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1125
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1126
				end -- 1124
			end -- 1124
			SameLine() -- 1127
			TextColored(descColor, "(?)") -- 1128
			if IsItemHovered() then -- 1129
				BeginTooltip(function() -- 1130
					return PushTextWrapPos(360, function() -- 1131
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1132
					end) -- 1131
				end) -- 1130
			end -- 1129
		end -- 1118
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1147
		do -- 1151
			local changed -- 1151
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1151
			if changed then -- 1151
				config.showPreview = showPreview -- 1152
				updateEntries() -- 1153
				if not showPreview then -- 1154
					thread(function() -- 1155
						collectgarbage() -- 1156
						return Cache:removeUnused("Texture") -- 1157
					end) -- 1155
				end -- 1154
			end -- 1151
		end -- 1151
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1158
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1159
			if changed then -- 1159
				config.webIDEEnabled = webIDEEnabled -- 1160
				App.webIDEEnabled = webIDEEnabled -- 1161
			end -- 1159
		end -- 1158
		do -- 1162
			local themeColor = App.themeColor -- 1163
			local writablePath = config.writablePath -- 1164
			SeparatorText(zh and "工作目录" or "Workspace") -- 1165
			PushTextWrapPos(400, function() -- 1166
				return TextColored(themeColor, writablePath) -- 1167
			end) -- 1166
			if not isDesktop then -- 1168
				goto skipSetting -- 1168
			end -- 1168
			if Button(zh and "复制路径" or "Copy Path") then -- 1169
				App:setClipboardText(writablePath) -- 1170
				workspaceState.copyPathFeedbackUntil = App.runningTime + 2 -- 1171
			end -- 1169
			SameLine() -- 1172
			if Button(zh and "打开文件夹" or "Open Folder") then -- 1173
				if Content:exist(writablePath) and Content:isdir(writablePath) then -- 1174
					workspaceState.missingWorkspace = nil -- 1175
					if App.platform == "Windows" then -- 1176
						App:openURL(writablePath) -- 1177
					else -- 1179
						local encodedPath = writablePath:gsub("[^A-Za-z0-9/._~-]", function(char) -- 1179
							return string.format("%%%02X", char:byte()) -- 1179
						end) -- 1179
						App:openURL("file://" .. encodedPath) -- 1180
					end -- 1176
				else -- 1182
					workspaceState.missingWorkspace = writablePath -- 1182
				end -- 1174
			end -- 1173
			if App.runningTime < workspaceState.copyPathFeedbackUntil then -- 1183
				Text(zh and "已请求复制路径" or "Path copy requested") -- 1184
			end -- 1183
			if workspaceState.missingWorkspace ~= writablePath then -- 1185
				workspaceState.missingWorkspace = nil -- 1185
			end -- 1185
			if workspaceState.missingWorkspace then -- 1186
				TextWrapped(zh and "工作目录不存在或不是文件夹" or "The workspace does not exist or is not a folder") -- 1187
			end -- 1186
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1188
			if Button(zh and "改变目录" or "Set Folder") then -- 1189
				chooseWorkspace(function(result) -- 1190
					if result.code == "INVALID_WORKSPACE" then -- 1191
						workspaceState.failedSetFolder = true -- 1191
					end -- 1191
				end) -- 1190
			end -- 1189
			if workspaceState.failedSetFolder then -- 1192
				workspaceState.failedSetFolder = false -- 1193
				OpenPopup(popupName) -- 1194
			end -- 1192
			SetNextWindowPosCenter("Always", Vec2(0.5, 0.5)) -- 1195
			BeginPopupModal(popupName, statusFlags, function() -- 1196
				TextWrapped(zh and "工作目录不能包含引擎内置资源目录" or "Built-in assets path should not be under the workspace path") -- 1197
				if Button(tostring(zh and '确认' or 'Confirm') .. "##closeErrorPopup", Vec2(240, 30)) then -- 1198
					return CloseCurrentPopup() -- 1199
				end -- 1198
			end) -- 1196
			SameLine() -- 1200
			if Button(zh and "使用默认" or "Use Default") then -- 1201
				setWorkspace(Content.appPath) -- 1202
			end -- 1201
			Separator() -- 1203
			::skipSetting:: -- 1204
		end -- 1162
		renderAgentStorage(zh) -- 1205
		if isOSSLicenseExist then -- 1206
			if Button(zh and '开源协议' or 'OSS Licenses') then -- 1207
				if not ossLicenses then -- 1208
					local licenseText = Content:load("LICENSES") -- 1209
					if licenseText then -- 1209
						local GSplit -- 1210
						do -- 1210
							local _obj_0 = require("Utils") -- 1210
							GSplit = _obj_0.GSplit -- 1210
						end -- 1210
						ossLicenses = { } -- 1211
						licenseText = licenseText:gsub("\r\n", "\n") -- 1212
						for license in GSplit(licenseText, "\n--------\n", true) do -- 1213
							local name, text = license:match("[%s\n]*([^\n]*)[\n]*(.*)") -- 1214
							if name then -- 1214
								ossLicenses[#ossLicenses + 1] = { -- 1215
									name, -- 1215
									text -- 1215
								} -- 1215
							end -- 1214
						end -- 1213
					end -- 1209
				end -- 1208
				if ossLicenses then -- 1216
					OpenPopup(ossLicensePopup) -- 1216
				end -- 1216
			end -- 1207
			local width, height, themeColor = App.visualSize.width, App.visualSize.height, App.themeColor -- 1217
			SetNextWindowPosCenter("Appearing", Vec2(0.5, 0.5)) -- 1218
			SetNextWindowSize(Vec2(math.min(width * 0.8, 750), height * 0.8), "Appearing") -- 1219
			PushStyleVar("WindowPadding", Vec2(20, 10), function() -- 1220
				return BeginPopupModal(ossLicensePopup, true, { -- 1223
					"NoSavedSettings" -- 1223
				}, function() -- 1224
					for _index_0 = 1, #ossLicenses do -- 1225
						local _des_0 = ossLicenses[_index_0] -- 1225
						local firstLine, text = _des_0[1], _des_0[2] -- 1225
						local name, license = firstLine:match("(.+): (.+)") -- 1227
						if name then -- 1227
							TextColored(themeColor, name) -- 1228
							SameLine() -- 1229
							TreeNode(tostring(license) .. "##" .. tostring(name), function() -- 1230
								return TextWrapped(text) -- 1230
							end) -- 1230
						end -- 1227
					end -- 1225
				end) -- 1220
			end) -- 1220
		end -- 1206
		if not App.debugging then -- 1233
			return -- 1233
		end -- 1233
		return TreeNode(zh and "开发操作" or "Development", function() -- 1234
			if Button(zh and "脚本编译测试" or "Script Build Test") then -- 1235
				OpenPopup("build") -- 1235
			end -- 1235
			PushStyleVar("WindowPadding", Vec2(10, 10), function() -- 1236
				return BeginPopup("build", function() -- 1236
					if Selectable(zh and "编译" or "Compile") then -- 1237
						doCompile(false) -- 1237
					end -- 1237
					Separator() -- 1238
					if Selectable(zh and "压缩" or "Minify") then -- 1239
						doCompile(true) -- 1239
					end -- 1239
					Separator() -- 1240
					if Selectable(zh and "清理" or "Clean") then -- 1241
						return doClean() -- 1241
					end -- 1241
				end) -- 1236
			end) -- 1236
			if isInEntry then -- 1242
				if waitForWebStart then -- 1243
					BeginDisabled(function() -- 1244
						return Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") -- 1244
					end) -- 1244
				elseif Button(zh and "重载开发程序(Ctrl+Z)" or "Reload Dev Entry(Ctrl+Z)") then -- 1245
					reloadDevEntry() -- 1246
				end -- 1243
			end -- 1242
			do -- 1247
				local changed -- 1247
				changed, scaleContent = Checkbox(string.format("%.1fx " .. tostring(zh and '屏幕缩放' or 'Screen'), screenScale), scaleContent) -- 1247
				if changed then -- 1247
					View.scale = scaleContent and screenScale or 1 -- 1248
				end -- 1247
			end -- 1247
			do -- 1249
				local changed -- 1249
				changed, engineDev = Checkbox(zh and '引擎开发模式' or 'Engine Dev Mode', engineDev) -- 1249
				if changed then -- 1249
					config.engineDev = engineDev -- 1250
				end -- 1249
			end -- 1249
			do -- 1251
				local changed -- 1251
				changed, webIDETourCompleted = Checkbox(zh and "导览已完成" or "User Tour Done", webIDETourCompleted) -- 1251
				if changed then -- 1251
					config.webIDETourCompleted = webIDETourCompleted -- 1252
				end -- 1251
			end -- 1251
			if testingThread then -- 1253
				return BeginDisabled(function() -- 1254
					return Button(zh and "开始自动测试" or "Test automatically") -- 1254
				end) -- 1254
			elseif Button(zh and "开始自动测试" or "Test automatically") then -- 1255
				testingThread = thread(function() -- 1256
					local _ <close> = setmetatable({ }, { -- 1257
						__close = function() -- 1257
							allClear() -- 1258
							testingThread = nil -- 1259
							isInEntry = true -- 1260
							currentEntry = nil -- 1261
							return print("Testing done!") -- 1262
						end -- 1257
					}) -- 1257
					for _, entry in ipairs(allEntries) do -- 1263
						allClear() -- 1264
						print("Start " .. tostring(entry.entryName)) -- 1265
						enterDemoEntry(entry) -- 1266
						sleep(2) -- 1267
						print("Stop " .. tostring(entry.entryName)) -- 1268
					end -- 1263
				end) -- 1256
			end -- 1253
		end) -- 1234
	end -- 1116
end -- 1096
local icon = Path(Content.assetPath, "Script", "Dev", "icon_s.png") -- 1270
local iconTex = nil -- 1271
Director.systemScheduler:schedule(once(function() -- 1272
	if Cache:loadAsync(icon) then -- 1272
		iconTex = Texture2D(icon) -- 1272
	end -- 1272
end)) -- 1272
local webStatus = nil -- 1274
local urlClicked = nil -- 1275
local authCode = string.format("%06d", math.random(0, 999999)) -- 1277
local authCodeExpiresAt = os.time() + 30.0 -- 1279
local invalidateAuthCode -- 1280
invalidateAuthCode = function() -- 1280
	authCode = string.format("%06d", math.random(0, 999999)) -- 1281
	authCodeExpiresAt = os.time() + 30.0 -- 1282
end -- 1280
_module_0["invalidateAuthCode"] = invalidateAuthCode -- 1280
local getAuthCode -- 1283
getAuthCode = function() -- 1283
	if os.time() >= authCodeExpiresAt then -- 1284
		invalidateAuthCode() -- 1284
	end -- 1284
	return authCode -- 1285
end -- 1283
_module_0["getAuthCode"] = getAuthCode -- 1283
local AuthSession -- 1287
do -- 1287
	local pending = nil -- 1288
	local session = nil -- 1289
	AuthSession = { -- 1291
		beginPending = function(sessionId, confirmCode, expiresAt, ttl) -- 1291
			pending = { -- 1293
				sessionId = sessionId, -- 1293
				confirmCode = confirmCode, -- 1294
				expiresAt = expiresAt, -- 1295
				ttl = ttl, -- 1296
				approved = false -- 1297
			} -- 1292
		end, -- 1291
		getPending = function() -- 1299
			return pending -- 1299
		end, -- 1299
		approvePending = function(sessionId) -- 1301
			if pending and pending.sessionId == sessionId and not pending.approved and os.time() < pending.expiresAt then -- 1302
				pending.approved = true -- 1303
				return true -- 1304
			end -- 1302
			return false -- 1305
		end, -- 1301
		clearPending = function() -- 1307
			pending = nil -- 1307
		end, -- 1307
		setSession = function(sessionId, sessionSecret) -- 1309
			session = { -- 1311
				sessionId = sessionId, -- 1311
				sessionSecret = sessionSecret -- 1312
			} -- 1310
		end, -- 1309
		getSession = function() -- 1314
			return session -- 1314
		end -- 1314
	} -- 1290
end -- 1287
_module_0["AuthSession"] = AuthSession -- 1287
local transparant = Color(0x0) -- 1317
local windowFlags = { -- 1318
	"NoTitleBar", -- 1318
	"NoResize", -- 1318
	"NoMove", -- 1318
	"NoCollapse", -- 1318
	"NoSavedSettings", -- 1318
	"NoFocusOnAppearing", -- 1318
	"NoBringToFrontOnFocus" -- 1318
} -- 1318
local statusFlags = { -- 1327
	"NoTitleBar", -- 1327
	"NoResize", -- 1327
	"NoMove", -- 1327
	"NoCollapse", -- 1327
	"AlwaysAutoResize", -- 1327
	"NoSavedSettings" -- 1327
} -- 1327
local displayWindowFlags = { -- 1335
	"NoDecoration", -- 1335
	"NoSavedSettings", -- 1335
	"NoMove", -- 1335
	"NoScrollWithMouse", -- 1335
	"AlwaysAutoResize", -- 1335
	"NoFocusOnAppearing" -- 1335
} -- 1335
local _anon_func_7 = function(allEntries, currentIndex) -- 1404
	if currentIndex > 1 then -- 1404
		return allEntries[currentIndex - 1] -- 1405
	else -- 1407
		return allEntries[#allEntries] -- 1407
	end -- 1404
end -- 1404
local _anon_func_8 = function(allEntries, currentIndex) -- 1411
	if currentIndex < #allEntries then -- 1411
		return allEntries[currentIndex + 1] -- 1412
	else -- 1414
		return allEntries[1] -- 1414
	end -- 1411
end -- 1411
local _anon_func_9 = function(allEntries) -- 1454
	local _val_0 = allEntries.urlHandlerState -- 1454
	return "other" == _val_0 or "error" == _val_0 -- 1454
end -- 1454
do -- 1344
	local gamepadInputWindowFlags = { -- 1345
		"NoDecoration", -- 1345
		"NoSavedSettings", -- 1345
		"NoMove", -- 1345
		"NoScrollbar", -- 1345
		"NoScrollWithMouse", -- 1345
		"NoFocusOnAppearing", -- 1345
		"NoBringToFrontOnFocus" -- 1345
	} -- 1345
	local initFooter = true -- 1354
	local gamepadInputFocused = false -- 1355
	footerWindow = threadLoop(function() -- 1356
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1357
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1358
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1359
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1360
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1361
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1362
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1363
		if mobileMode then -- 1364
			return -- 1364
		end -- 1364
		local zh = useChinese -- 1365
		if HttpServer.wsConnectionCount > 0 then -- 1366
			return -- 1367
		end -- 1366
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1368
			if App.platform == "Emscripten" then -- 1369
				stop() -- 1371
			else -- 1373
				allClear() -- 1373
				App.devMode = false -- 1374
				App:shutdown() -- 1375
			end -- 1369
		end -- 1368
		do -- 1376
			local ctrl = Keyboard:isKeyPressed("LCtrl") -- 1377
			if ctrl and Keyboard:isKeyDown("Q") then -- 1378
				stop() -- 1379
			end -- 1378
			if ctrl and Keyboard:isKeyDown("Z") then -- 1380
				reloadCurrentEntry() -- 1381
			end -- 1380
			if ctrl and Keyboard:isKeyDown(",") then -- 1382
				if showFooter then -- 1383
					showStats = not showStats -- 1383
				else -- 1383
					showStats = true -- 1383
				end -- 1383
				showFooter = true -- 1384
				config.showFooter = showFooter -- 1385
				config.showStats = showStats -- 1386
			end -- 1382
			if ctrl and Keyboard:isKeyDown(".") then -- 1387
				if showFooter then -- 1388
					showConsole = not showConsole -- 1388
				else -- 1388
					showConsole = true -- 1388
				end -- 1388
				showFooter = true -- 1389
				config.showFooter = showFooter -- 1390
				config.showConsole = showConsole -- 1391
			end -- 1387
			if ctrl and Keyboard:isKeyDown("/") then -- 1392
				showFooter = not showFooter -- 1393
				config.showFooter = showFooter -- 1394
			end -- 1392
			local left = ctrl and Keyboard:isKeyDown("Left") -- 1395
			local right = ctrl and Keyboard:isKeyDown("Right") -- 1396
			local currentIndex = nil -- 1397
			for i, entry in ipairs(allEntries) do -- 1398
				if currentEntry == entry then -- 1399
					currentIndex = i -- 1400
				end -- 1399
			end -- 1398
			if left then -- 1401
				allClear() -- 1402
				if currentIndex == nil then -- 1403
					currentIndex = #allEntries + 1 -- 1403
				end -- 1403
				enterDemoEntry(_anon_func_7(allEntries, currentIndex)) -- 1404
			end -- 1401
			if right then -- 1408
				allClear() -- 1409
				if currentIndex == nil then -- 1410
					currentIndex = 0 -- 1410
				end -- 1410
				enterDemoEntry(_anon_func_8(allEntries, currentIndex)) -- 1411
			end -- 1408
		end -- 1376
		if not showEntry then -- 1415
			return -- 1415
		end -- 1415
		if isInEntry and not waitForWebStart and Keyboard:isKeyPressed("LCtrl") and Keyboard:isKeyDown("Z") then -- 1417
			reloadDevEntry() -- 1421
		end -- 1417
		if initFooter then -- 1422
			initFooter = false -- 1423
		end -- 1422
		local width, height -- 1425
		do -- 1425
			local _obj_0 = App.visualSize -- 1425
			width, height = _obj_0.width, _obj_0.height -- 1425
		end -- 1425
		if isInEntry then -- 1426
			gamepadInputFocused = false -- 1427
		else -- 1429
			SetNextWindowBgAlpha(0.0) -- 1429
			SetNextWindowSize(Vec2(1, 1), "Always") -- 1430
			SetNextWindowPos(Vec2.zero, "Always") -- 1431
			PushStyleVar("WindowPadding", Vec2.zero, function() -- 1432
				return PushStyleVar("WindowMinSize", Vec2(1, 1), function() -- 1433
					return Begin("DoraGamepadInput", gamepadInputWindowFlags, function() -- 1434
						if not gamepadInputFocused then -- 1435
							SetWindowFocus("DoraGamepadInput") -- 1436
							gamepadInputFocused = true -- 1437
						end -- 1435
					end) -- 1434
				end) -- 1433
			end) -- 1432
		end -- 1426
		if isInEntry or showFooter then -- 1439
			SetNextWindowSize(Vec2(width, 50)) -- 1440
			SetNextWindowPos(Vec2(0, height - 50)) -- 1441
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1442
				return PushStyleVar("WindowRounding", 0, function() -- 1443
					return Begin("Footer", windowFlags, function() -- 1444
						Separator() -- 1445
						if iconTex then -- 1446
							if ImageButton("sideBtn", icon, Vec2(20, 20)) then -- 1447
								showStats = not showStats -- 1448
								config.showStats = showStats -- 1449
							end -- 1447
							SameLine() -- 1450
						end -- 1446
						if Button(">_", Vec2(30, 30)) then -- 1451
							showConsole = not showConsole -- 1452
							config.showConsole = showConsole -- 1453
						end -- 1451
						if App.platform == "Windows" and _anon_func_9(allEntries) then -- 1454
							SameLine() -- 1455
							if Button(zh and "注册浏览器链接" or "Register browser links") then -- 1456
								emit("AppURLHandler", "register") -- 1457
							end -- 1456
						end -- 1454
						if isInEntry and updateState.available then -- 1458
							SameLine() -- 1459
							if ImGui.Button(zh and "更新可用" or "Update") then -- 1460
								allClear() -- 1461
								enterDemoEntry({ -- 1463
									entryName = "SelfUpdater", -- 1463
									fileName = Path(Content.assetPath, "Script", "Tools", "SelfUpdater") -- 1464
								}) -- 1462
							end -- 1460
						end -- 1458
						if not isInEntry then -- 1465
							SameLine() -- 1466
							local back = Button(zh and "退出" or "Quit", Vec2(70, 30)) -- 1467
							local currentIndex = nil -- 1468
							for i, entry in ipairs(allEntries) do -- 1469
								if currentEntry == entry then -- 1470
									currentIndex = i -- 1471
								end -- 1470
							end -- 1469
							if currentIndex then -- 1472
								if currentIndex > 1 then -- 1473
									SameLine() -- 1474
									if Button("<<", Vec2(30, 30)) then -- 1475
										allClear() -- 1476
										enterDemoEntry(allEntries[currentIndex - 1]) -- 1477
									end -- 1475
								end -- 1473
								if currentIndex < #allEntries then -- 1478
									SameLine() -- 1479
									if Button(">>", Vec2(30, 30)) then -- 1480
										allClear() -- 1481
										enterDemoEntry(allEntries[currentIndex + 1]) -- 1482
									end -- 1480
								end -- 1478
							end -- 1472
							SameLine() -- 1483
							if Button(zh and "刷新" or "Reload", Vec2(70, 30)) then -- 1484
								reloadCurrentEntry() -- 1485
							end -- 1484
							if back then -- 1486
								allClear() -- 1487
								isInEntry = true -- 1488
								currentEntry = nil -- 1489
							end -- 1486
						end -- 1465
					end) -- 1444
				end) -- 1443
			end) -- 1442
		end -- 1439
		if isInEntry then -- 1491
			local showURL = true -- 1492
			local webIDEWidth -- 1493
			do -- 1493
				local base -- 1494
				if updateState.available then -- 1494
					base = 460 -- 1494
				else -- 1494
					base = 360 -- 1494
				end -- 1494
				local extra = 35 -- 1495
				webIDEWidth = base + extra -- 1496
			end -- 1493
			if width < webIDEWidth then -- 1497
				showURL = false -- 1497
			end -- 1497
			SetNextWindowBgAlpha(0.0) -- 1498
			SetNextWindowPos(Vec2(width, height - 50), "Always", Vec2(1, 0)) -- 1499
			Begin("Web IDE", displayWindowFlags, function() -- 1500
				local pending = AuthSession.getPending() -- 1501
				if pending and os.time() >= pending.expiresAt then -- 1502
					pending = nil -- 1502
				end -- 1502
				local hovered = false -- 1503
				if not pending and showURL then -- 1504
					do -- 1505
						local url -- 1505
						if webStatus ~= nil then -- 1505
							url = webStatus.url -- 1505
						end -- 1505
						if url then -- 1505
							if isDesktop and not config.fullScreen then -- 1506
								if urlClicked then -- 1507
									BeginDisabled(function() -- 1508
										return Button(url) -- 1508
									end) -- 1508
								elseif Button(url) then -- 1509
									urlClicked = once(function() -- 1510
										return sleep(5) -- 1510
									end) -- 1510
									App:openURL("http://localhost:8866") -- 1511
								end -- 1507
							else -- 1513
								TextColored(descColor, url) -- 1513
							end -- 1506
						else -- 1515
							TextColored(descColor, zh and '不可用' or 'not available') -- 1515
						end -- 1505
					end -- 1505
					hovered = IsItemHovered() -- 1516
				else -- 1518
					TextColored(descColor, "(?)") -- 1518
					hovered = IsItemHovered() -- 1519
				end -- 1504
				SameLine() -- 1520
				local themeColor = App.themeColor -- 1521
				if pending then -- 1522
					if not pending.approved then -- 1523
						local remaining = math.max(0, pending.expiresAt - os.time()) -- 1524
						local ttl = pending.ttl or 1 -- 1525
						PushStyleColor("Text", themeColor, function() -- 1526
							ImGui.ProgressBar(remaining / ttl, Vec2(40, 30), pending.confirmCode) -- 1527
							hovered = hovered or IsItemHovered() -- 1528
						end) -- 1526
						SameLine() -- 1529
						if Button(zh and "确认" or "Approve", Vec2(70, 30)) then -- 1530
							AuthSession.approvePending(pending.sessionId) -- 1531
						end -- 1530
						if hovered then -- 1532
							return BeginTooltip(function() -- 1533
								return PushTextWrapPos(280, function() -- 1534
									return Text(zh and 'Web IDE 正在等待确认，请核对浏览器中的会话码并点击确认' or 'Web IDE is waiting for confirmation. Match the session code in the browser and click approve.') -- 1535
								end) -- 1534
							end) -- 1533
						end -- 1532
					end -- 1523
				else -- 1537
					PushStyleColor("Text", themeColor, function() -- 1537
						local code = getAuthCode() -- 1538
						local remaining = math.max(0, authCodeExpiresAt - os.time()) -- 1539
						ImGui.ProgressBar(remaining / 30.0, Vec2(60, 30), code) -- 1540
						hovered = hovered or IsItemHovered() -- 1541
					end) -- 1537
					if hovered then -- 1542
						return BeginTooltip(function() -- 1543
							return PushTextWrapPos(280, function() -- 1544
								local url -- 1545
								if webStatus ~= nil then -- 1545
									url = webStatus.url -- 1545
								end -- 1545
								if url then -- 1545
									local address -- 1546
									if showURL then -- 1546
										address = "Web IDE" -- 1546
									else -- 1546
										address = url -- 1546
									end -- 1546
									return Text(zh and "本机同源访问无需认证；其他设备或跨域访问 " .. tostring(address) .. " 时输入后面的 PIN 码（仅用于一次认证）" or "Local same-origin access needs no authentication. For another device or cross-origin access to " .. tostring(address) .. ", enter the one-time PIN below") -- 1547
								else -- 1549
									return Text(zh and 'Web IDE 不可用' or 'Web IDE not available') -- 1549
								end -- 1545
							end) -- 1544
						end) -- 1543
					end -- 1542
				end -- 1522
			end) -- 1500
		end -- 1491
		if not isInEntry then -- 1550
			SetNextWindowSize(Vec2(50, 50)) -- 1551
			SetNextWindowPos(Vec2(width - 50, height - 50)) -- 1552
			PushStyleColor("WindowBg", transparant, function() -- 1553
				return Begin("Show", displayWindowFlags, function() -- 1553
					if width >= 370 then -- 1554
						local changed -- 1555
						changed, showFooter = Checkbox("##dev", showFooter) -- 1555
						if changed then -- 1555
							config.showFooter = showFooter -- 1556
						end -- 1555
					end -- 1554
				end) -- 1553
			end) -- 1553
		end -- 1550
		if isInEntry or showFooter then -- 1558
			if showStats then -- 1559
				PushStyleVar("WindowRounding", 0, function() -- 1560
					SetNextWindowPos(Vec2(0, 0), "Always") -- 1561
					SetNextWindowSize(Vec2(0, height - 50)) -- 1562
					showStats = ShowStats(showStats, statusFlags, extraOperations) -- 1563
					config.showStats = showStats -- 1564
				end) -- 1560
			end -- 1559
			if showConsole then -- 1565
				SetNextWindowPos(Vec2(width - 425, height - 375), "FirstUseEver") -- 1566
				return PushStyleVar("WindowRounding", 6, function() -- 1567
					return ShowConsole() -- 1568
				end) -- 1567
			end -- 1565
		end -- 1558
	end) -- 1356
end -- 1344
do -- 1571
	local MaxWidth <const> = 960 -- 1572
	local toolOpen = false -- 1574
	local filterText = nil -- 1575
	allEntries.anyEntryMatched = false -- 1576
	allEntries.match = function(name) -- 1577
		local res = not filterText or name:lower():match(filterText) -- 1578
		if res then -- 1579
			allEntries.anyEntryMatched = true -- 1579
		end -- 1579
		return res -- 1580
	end -- 1577
	allEntries.thinSep = function() -- 1582
		return ImGui.PushStyleVar("SeparatorTextBorderSize", 1, function() -- 1582
			return ImGui.SeparatorText("") -- 1582
		end) -- 1582
	end -- 1582
	entryWindow = threadLoop(function() -- 1584
		local Begin, Button, Columns = ImGui.Begin, ImGui.Button, ImGui.Columns -- 1585
		local Dummy, GetColumnWidth, Image = ImGui.Dummy, ImGui.GetColumnWidth, ImGui.Image -- 1586
		local InputText, NextColumn, PushID = ImGui.InputText, ImGui.NextColumn, ImGui.PushID -- 1587
		local PushStyleColor, PushStyleVar, SameLine = ImGui.PushStyleColor, ImGui.PushStyleVar, ImGui.SameLine -- 1588
		local ScrollWhenDraggingOnVoid, Separator = ImGui.ScrollWhenDraggingOnVoid, ImGui.Separator -- 1589
		local SetNextItemOpen, SetNextItemWidth, SetNextWindowBgAlpha = ImGui.SetNextItemOpen, ImGui.SetNextItemWidth, ImGui.SetNextWindowBgAlpha -- 1590
		local SetNextWindowPos, SetNextWindowSize, Text = ImGui.SetNextWindowPos, ImGui.SetNextWindowSize, ImGui.Text -- 1591
		local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1592
		local connected = syncWebIDEControl() -- 1593
		if not connected and not mobileMode and isInEntry and not testingThread then -- 1595
			if not allEntries.pendingPackagePath then -- 1596
				local path = App:takeReceivedFile() -- 1597
				if path ~= "" then -- 1598
					allEntries.pendingPackagePath = path -- 1598
				end -- 1598
			end -- 1596
			if allEntries.pendingPackagePath then -- 1599
				allEntries.mobileControl.pendingUIMode = true -- 1599
			end -- 1599
		end -- 1595
		if (allEntries.mobileControl.pendingUIMode ~= nil) then -- 1601
			local nextMode = allEntries.mobileControl.pendingUIMode -- 1602
			allEntries.mobileControl.pendingUIMode = nil -- 1603
			applyUIMode(nextMode) -- 1604
		end -- 1601
		if mobileMode and not connected then -- 1605
			if allEntries.importReveal and feedHost and feedHost.visible then -- 1606
				local _list_0 = getMobileFeedEntries() -- 1607
				for _index_0 = 1, #_list_0 do -- 1607
					local entry = _list_0[_index_0] -- 1607
					if entry.fileName == allEntries.importFocusedFile then -- 1608
						feedHost:emit("RestoreFeedEntry", entry) -- 1609
						allEntries.importReveal = false -- 1610
						break -- 1611
					end -- 1608
				end -- 1607
			end -- 1606
			if isInEntry and not feedHost then -- 1612
				applyUIMode(true) -- 1612
			end -- 1612
			return -- 1613
		end -- 1605
		if App.fpsLimited ~= config.fpsLimited then -- 1614
			config.fpsLimited = App.fpsLimited -- 1615
		end -- 1614
		if App.targetFPS ~= config.targetFPS then -- 1616
			config.targetFPS = App.targetFPS -- 1617
		end -- 1616
		if View.vsync ~= config.vsync then -- 1618
			config.vsync = View.vsync -- 1619
		end -- 1618
		if Director.scheduler.fixedFPS ~= config.fixedFPS then -- 1620
			config.fixedFPS = Director.scheduler.fixedFPS -- 1621
		end -- 1620
		if Director.profilerSending ~= config.webProfiler then -- 1622
			config.webProfiler = Director.profilerSending -- 1623
		end -- 1622
		if urlClicked then -- 1624
			local _, result = coroutine.resume(urlClicked) -- 1625
			if result then -- 1626
				coroutine.close(urlClicked) -- 1627
				urlClicked = nil -- 1628
			end -- 1626
		end -- 1624
		if not isInEntry then -- 1629
			return -- 1629
		end -- 1629
		local zh = useChinese -- 1630
		local themeColor = App.themeColor -- 1631
		if connected then -- 1632
			local width, height -- 1633
			do -- 1633
				local _obj_0 = App.visualSize -- 1633
				width, height = _obj_0.width, _obj_0.height -- 1633
			end -- 1633
			SetNextWindowBgAlpha(0.5) -- 1634
			SetNextWindowPos(Vec2(width / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1635
			Begin("Web IDE Connected", displayWindowFlags, function() -- 1636
				Separator() -- 1637
				TextColored(themeColor, tostring(zh and 'Web IDE 已连接 ……' or 'Web IDE connected ...')) -- 1638
				if iconTex then -- 1639
					Image(icon, Vec2(24, 24)) -- 1640
					SameLine() -- 1641
				end -- 1639
				local slogon = zh and 'Dora 启动！' or 'Dora Start!' -- 1642
				TextColored(descColor, slogon) -- 1643
				return Separator() -- 1644
			end) -- 1636
			return -- 1645
		end -- 1632
		if not showEntry then -- 1646
			return -- 1646
		end -- 1646
		local fullWidth, height -- 1648
		do -- 1648
			local _obj_0 = App.visualSize -- 1648
			fullWidth, height = _obj_0.width, _obj_0.height -- 1648
		end -- 1648
		local width = math.min(MaxWidth, fullWidth) -- 1649
		local paddingX = math.max(10, fullWidth / 2 - width / 2 - 10) -- 1650
		local maxColumns = math.max(math.floor(width / 200), 1) -- 1651
		SetNextWindowPos(Vec2.zero) -- 1652
		SetNextWindowBgAlpha(0) -- 1653
		SetNextWindowSize(Vec2(fullWidth, 51)) -- 1654
		do -- 1655
			PushStyleVar("WindowPadding", Vec2(10, 0), function() -- 1656
				return Begin("Dora Dev", windowFlags, function() -- 1657
					Dummy(Vec2(fullWidth - 20, 0)) -- 1658
					TextColored(themeColor, "Dora SSR " .. tostring(zh and '开发' or 'Dev')) -- 1659
					SameLine() -- 1660
					if Button(zh and "Go 模式" or "Go Mode") then -- 1661
						setUIMode("mobile") -- 1662
					end -- 1661
					if fullWidth >= 540 then -- 1663
						SameLine() -- 1664
						Dummy(Vec2(fullWidth - 540, 0)) -- 1665
						SameLine() -- 1666
						SetNextItemWidth(zh and -95 or -140) -- 1667
						if InputText(zh and '筛选' or 'Filter', filterBuf, { -- 1668
							"AutoSelectAll" -- 1668
						}) then -- 1668
							config.filter = filterBuf.text -- 1669
							allEntries.importFocusedFile = nil -- 1670
							allEntries.importReveal = false -- 1671
						end -- 1668
						SameLine() -- 1672
						if Button(zh and '下载' or 'Download') then -- 1673
							ImGui.OpenPopup("project-download") -- 1673
						end -- 1673
						ImGui.BeginPopup("project-download", function() -- 1674
							if ImGui.Selectable(zh and "从 Git 仓库导入…" or "Import Git repository…") then -- 1675
								emit("RepositoryImport", nil) -- 1676
							end -- 1675
							if ImGui.Selectable(zh and "浏览资源目录…" or "Browse resource catalog…") then -- 1677
								allClear() -- 1678
								return enterDemoEntry({ -- 1680
									entryName = "ResourceDownloader", -- 1680
									fileName = Path(Content.assetPath, "Script", "Tools", "ResourceDownloader") -- 1681
								}) -- 1679
							end -- 1677
						end) -- 1674
					end -- 1663
					return Separator() -- 1682
				end) -- 1657
			end) -- 1656
		end -- 1655
		allEntries.anyEntryMatched = false -- 1684
		SetNextWindowPos(Vec2(0, 50)) -- 1685
		SetNextWindowSize(Vec2(fullWidth, height - 100)) -- 1686
		local scrollbarSize <const> = 25 -- 1688
		ImGui.SetNextWindowContentSize(Vec2(math.max(1, fullWidth - paddingX * 2 - scrollbarSize), 0)) -- 1689
		do -- 1690
			return PushStyleColor("WindowBg", transparant, function() -- 1691
				return PushStyleVar("WindowPadding", Vec2(paddingX, 10), function() -- 1692
					return PushStyleVar("ScrollbarSize", scrollbarSize, function() -- 1693
						return PushStyleVar("Alpha", 1, function() -- 1694
							return Begin("Content", windowFlags, function() -- 1695
								local DemoViewWidth <const> = 220 -- 1696
								filterText = filterBuf.text:match("[^%%%.%[]+") -- 1697
								if filterText then -- 1698
									filterText = filterText:lower() -- 1698
								end -- 1698
								if App.platform == "Emscripten" then -- 1699
									Dora.globals.webProjects.draw(zh, themeColor) -- 1700
									allEntries.anyEntryMatched = true -- 1701
								end -- 1699
								if #gamesInDev > 0 then -- 1702
									local columns = math.max(math.floor(width / DemoViewWidth), 1) -- 1703
									Columns(columns, false) -- 1704
									local realViewWidth = GetColumnWidth() - 50 -- 1705
									for _index_0 = 1, #gamesInDev do -- 1706
										local game = gamesInDev[_index_0] -- 1706
										local gameName, fileName, examples, tests, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.bannerFile, game.bannerTex -- 1707
										local displayName = getEntryTitle(game) -- 1715
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1716
											allEntries.anyEntryMatched = true -- 1717
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1718
											SameLine() -- 1719
											if allEntries.importFocusedFile == fileName then -- 1720
												PushStyleColor("Text", themeColor, function() -- 1721
													return TextWrapped(displayName) -- 1721
												end) -- 1721
											else -- 1723
												TextWrapped(displayName) -- 1723
											end -- 1720
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1724
												ImGui.SetScrollHereY(0.5) -- 1725
												allEntries.importReveal = false -- 1726
											end -- 1724
											if columns > 1 then -- 1727
												if bannerFile and bannerTex then -- 1728
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1729
													local displayWidth <const> = realViewWidth -- 1730
													texHeight = displayWidth * texHeight / texWidth -- 1731
													texWidth = displayWidth -- 1732
													Dummy(Vec2.zero) -- 1733
													SameLine() -- 1734
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1735
												end -- 1728
											else -- 1737
												if bannerFile and bannerTex then -- 1737
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1738
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1739
													local sizing = 0.8 -- 1740
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1741
													texWidth = displayWidth * sizing -- 1742
													if texWidth > 500 then -- 1743
														sizing = 0.6 -- 1744
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1745
														texWidth = displayWidth * sizing -- 1746
													end -- 1743
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1747
													Dummy(Vec2(padding, 0)) -- 1748
													SameLine() -- 1749
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1750
												end -- 1737
											end -- 1727
											if game.needsBuild then -- 1751
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1752
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1753
												enterDemoEntry(game) -- 1754
											end -- 1751
											if #tests == 0 and #examples == 0 then -- 1755
												allEntries.thinSep() -- 1756
											end -- 1755
											NextColumn() -- 1757
										end -- 1716
										local showSep = false -- 1758
										if #examples > 0 then -- 1759
											local showExample = false -- 1760
											for _index_1 = 1, #examples do -- 1761
												local _des_0 = examples[_index_1] -- 1761
												local entryName = _des_0.entryName -- 1761
												if allEntries.match(entryName) then -- 1762
													showExample = true -- 1762
													break -- 1762
												end -- 1762
											end -- 1761
											if showExample then -- 1763
												showSep = true -- 1764
												Columns(1, false) -- 1765
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1766
												SameLine() -- 1767
												local opened -- 1768
												if (filterText ~= nil) then -- 1768
													opened = showExample -- 1768
												else -- 1768
													opened = false -- 1768
												end -- 1768
												if game.exampleOpen == nil then -- 1769
													game.exampleOpen = opened -- 1769
												end -- 1769
												SetNextItemOpen(game.exampleOpen) -- 1770
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1771
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1772
														Columns(maxColumns, false) -- 1773
														for _index_1 = 1, #examples do -- 1774
															local example = examples[_index_1] -- 1774
															local entryName = example.entryName -- 1775
															if not allEntries.match(entryName) then -- 1776
																goto _continue_0 -- 1776
															end -- 1776
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1777
																if Button(entryName, Vec2(-1, 40)) then -- 1778
																	enterDemoEntry(example) -- 1779
																end -- 1778
																return NextColumn() -- 1780
															end) -- 1777
															opened = true -- 1781
															::_continue_0:: -- 1775
														end -- 1774
													end) -- 1772
												end) -- 1771
												game.exampleOpen = opened -- 1782
											end -- 1763
										end -- 1759
										if #tests > 0 then -- 1783
											local showTest = false -- 1784
											for _index_1 = 1, #tests do -- 1785
												local _des_0 = tests[_index_1] -- 1785
												local entryName = _des_0.entryName -- 1785
												if allEntries.match(entryName) then -- 1786
													showTest = true -- 1786
													break -- 1786
												end -- 1786
											end -- 1785
											if showTest then -- 1787
												showSep = true -- 1788
												Columns(1, false) -- 1789
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1790
												SameLine() -- 1791
												local opened -- 1792
												if (filterText ~= nil) then -- 1792
													opened = showTest -- 1792
												else -- 1792
													opened = false -- 1792
												end -- 1792
												if game.testOpen == nil then -- 1793
													game.testOpen = opened -- 1793
												end -- 1793
												SetNextItemOpen(game.testOpen) -- 1794
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1795
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1796
														Columns(maxColumns, false) -- 1797
														for _index_1 = 1, #tests do -- 1798
															local test = tests[_index_1] -- 1798
															local entryName = test.entryName -- 1799
															if not allEntries.match(entryName) then -- 1800
																goto _continue_0 -- 1800
															end -- 1800
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1801
																if Button(entryName, Vec2(-1, 40)) then -- 1802
																	enterDemoEntry(test) -- 1803
																end -- 1802
																return NextColumn() -- 1804
															end) -- 1801
															opened = true -- 1805
															::_continue_0:: -- 1799
														end -- 1798
													end) -- 1796
												end) -- 1795
												game.testOpen = opened -- 1806
											end -- 1787
										end -- 1783
										if showSep then -- 1807
											Columns(1, false) -- 1808
											allEntries.thinSep() -- 1809
											Columns(columns, false) -- 1810
										end -- 1807
									end -- 1706
								end -- 1702
								if #doraTools > 0 then -- 1811
									local showTool = false -- 1812
									for _index_0 = 1, #doraTools do -- 1813
										local tool = doraTools[_index_0] -- 1813
										local displayName = getEntryTitle(tool) -- 1814
										if allEntries.match(displayName) then -- 1815
											showTool = true -- 1815
											break -- 1815
										end -- 1815
									end -- 1813
									if not showTool then -- 1816
										goto endEntry -- 1816
									end -- 1816
									Columns(1, false) -- 1817
									TextColored(themeColor, "Dora SSR:") -- 1818
									SameLine() -- 1819
									Text(zh and "开发支持" or "Development Support") -- 1820
									Separator() -- 1821
									if #doraTools > 0 then -- 1822
										local opened -- 1823
										if (filterText ~= nil) then -- 1823
											opened = showTool -- 1823
										else -- 1823
											opened = false -- 1823
										end -- 1823
										SetNextItemOpen(toolOpen) -- 1824
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1825
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1826
												Columns(maxColumns, false) -- 1827
												for _index_0 = 1, #doraTools do -- 1828
													local tool = doraTools[_index_0] -- 1828
													local displayName = getEntryTitle(tool) -- 1829
													if not allEntries.match(displayName) then -- 1830
														goto _continue_0 -- 1830
													end -- 1830
													if Button(displayName, Vec2(-1, 40)) then -- 1831
														enterDemoEntry(tool) -- 1832
													end -- 1831
													NextColumn() -- 1833
													::_continue_0:: -- 1829
												end -- 1828
												Columns(1, false) -- 1834
												opened = true -- 1835
											end) -- 1826
										end) -- 1825
										toolOpen = opened -- 1836
									end -- 1822
								end -- 1811
								::endEntry:: -- 1837
								if not allEntries.anyEntryMatched then -- 1838
									SetNextWindowBgAlpha(0) -- 1839
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1840
									Begin("Entries Not Found", displayWindowFlags, function() -- 1841
										Separator() -- 1842
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1843
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1844
										return Separator() -- 1845
									end) -- 1841
								end -- 1838
								Columns(1, false) -- 1846
								Dummy(Vec2(100, 80)) -- 1847
								return ScrollWhenDraggingOnVoid() -- 1848
							end) -- 1695
						end) -- 1694
					end) -- 1693
				end) -- 1692
			end) -- 1691
		end -- 1690
	end) -- 1584
end -- 1571
if not (App.platform == "Emscripten") then -- 1853
	local sceneModuleCache = moduleCache -- 1854
	moduleCache = { } -- 1855
	webStatus = oldRequire("Script.Dev.WebServer") -- 1856
	moduleCache = sceneModuleCache -- 1857
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1858
		thread(function() -- 1859
			wait(function() -- 1860
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1860
			end) -- 1860
			if App.webIDEEnabled then -- 1861
				return emit("AppWebView", "/ide/show", true) -- 1861
			end -- 1861
		end) -- 1859
	end -- 1858
end -- 1853
local _anon_func_10 = function(saved) -- 1884
	local _val_0 = saved.kind -- 1884
	return "local" == _val_0 or "discover" == _val_0 -- 1884
end -- 1884
local _anon_func_11 = function(saved) -- 1888
	local _val_0 = saved.activeTab -- 1888
	return "local" == _val_0 or "discover" == _val_0 -- 1888
end -- 1888
local _anon_func_12 = function(webStatus) -- 2062
	if webStatus ~= nil then -- 2062
		return webStatus.url -- 2062
	end -- 2062
	return nil -- 2062
end -- 2062
startMobileUI = function() -- 1863
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1864
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1865
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1866
	local getMobileFeedResources -- 1867
	do -- 1867
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1867
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1867
	end -- 1867
	local loadCachedCatalog -- 1868
	do -- 1868
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1868
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1868
	end -- 1868
	local getResourceInstallPath, getInstalledCatalogResource -- 1869
	do -- 1869
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1869
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1869
	end -- 1869
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1870
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1871
	local feedOptions = nil -- 1872
	local mobileLaunchErrors = { } -- 1873
	local withMobileLaunchErrors -- 1874
	withMobileLaunchErrors = function(items) -- 1874
		for _index_0 = 1, #items do -- 1875
			local item = items[_index_0] -- 1875
			item.launchError = mobileLaunchErrors[item.id] -- 1876
		end -- 1875
		return items -- 1877
	end -- 1874
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1878
	local loadRememberedMobileFeedState -- 1879
	loadRememberedMobileFeedState = function() -- 1879
		local raw = rememberedMobileFeedData -- 1880
		if not (type(raw) == "string" and raw ~= "") then -- 1881
			return -- 1881
		end -- 1881
		local ok, saved = pcall(json.decode, raw) -- 1882
		if not (ok and type(saved) == "table") then -- 1883
			return -- 1883
		end -- 1883
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1884
			local state = { -- 1885
				activeTab = saved.kind -- 1885
			} -- 1885
			state[saved.kind] = saved -- 1886
			return state -- 1887
		end -- 1884
		local state = { -- 1888
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1888
		} -- 1888
		local _list_0 = { -- 1889
			"local", -- 1889
			"discover" -- 1889
		} -- 1889
		for _index_0 = 1, #_list_0 do -- 1889
			local kind = _list_0[_index_0] -- 1889
			local entry = saved[kind] -- 1890
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1891
				state[kind] = entry -- 1891
			end -- 1891
		end -- 1889
		return state -- 1892
	end -- 1879
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1893
		activeTab = "local" -- 1893
	} -- 1893
	local rememberMobileFeedEntry -- 1894
	rememberMobileFeedEntry = function(entry) -- 1894
		rememberedMobileFeedState.activeTab = entry.kind -- 1895
		rememberedMobileFeedState[entry.kind] = { -- 1897
			id = entry.id, -- 1897
			kind = entry.kind, -- 1898
			workDir = entry.workDir, -- 1899
			fileName = entry.fileName -- 1900
		} -- 1896
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1902
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1903
		local data = rememberedMobileFeedData -- 1904
		return thread(function() -- 1905
			return DB:execAsync("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1905
				{ -- 1905
					data -- 1905
				} -- 1905
			}) -- 1905
		end) -- 1905
	end -- 1894
	local restartMobileFeed -- 1906
	restartMobileFeed = function(entry) -- 1906
		if feedHost then -- 1907
			feedHost:removeFromParent(true) -- 1907
		end -- 1907
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1908
		local initialEntries = { } -- 1909
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1910
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1911
		feedOptions.initialEntries = initialEntries -- 1912
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1913
	end -- 1906
	local startMobilePlay -- 1914
	startMobilePlay = function(entry, resumeRemix) -- 1914
		if resumeRemix == nil then -- 1914
			resumeRemix = false -- 1914
		end -- 1914
		if HttpServer.wsConnectionCount > 0 then -- 1915
			return -- 1915
		end -- 1915
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1916
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1917
			if resumeRemix and remixHost and remixHost.parent then -- 1918
				remixHost.visible = true -- 1919
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1920
			else -- 1922
				restartMobileFeed(entry) -- 1922
			end -- 1918
			return -- 1923
		end -- 1916
		local originFeed = feedHost -- 1924
		local originRemix = resumeRemix and remixHost or nil -- 1925
		if originRemix then -- 1926
			originRemix.visible = false -- 1927
		else -- 1929
			if remixHost then -- 1929
				remixHost:removeFromParent(true) -- 1929
			end -- 1929
			remixHost = nil -- 1930
		end -- 1926
		mobileLaunchErrors[entry.id] = nil -- 1931
		entry.launchError = nil -- 1932
		local playActive = true -- 1933
		local playHost = nil -- 1934
		local restoreMobileFeed -- 1935
		restoreMobileFeed = function() -- 1935
			if not playActive then -- 1936
				return -- 1936
			end -- 1936
			playActive = false -- 1937
			if playHost and playHost.parent then -- 1939
				playHost:removeFromParent(true) -- 1939
			end -- 1939
			playHost = nil -- 1940
			if not isInEntry then -- 1941
				allClear() -- 1941
			end -- 1941
			isInEntry = true -- 1942
			currentEntry = nil -- 1943
			if originRemix and originRemix.parent and mobileMode then -- 1944
				originRemix.visible = true -- 1945
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1946
			else -- 1948
				return restartMobileFeed(entry) -- 1948
			end -- 1944
		end -- 1935
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1950
			onExit = function() -- 1950
				return restoreMobileFeed() -- 1950
			end, -- 1950
			onRuntimeError = function() -- 1951
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1952
				return restoreMobileFeed() -- 1953
			end -- 1951
		})) -- 1949
		return thread(function() -- 1955
			local launchEntry = lifecycle.resolveMobileLaunchEntry(entry) -- 1959
			local runId = allEntries.runId + 1 -- 1960
			local success, err = enterEntryAsync(launchEntry) -- 1961
			if not playActive then -- 1962
				return -- 1962
			end -- 1962
			if success and not err then -- 1963
				local transition = oldRequire("Script.Dev.RunTransition") -- 1964
				success, err = transition.waitForFrameAsync({ -- 1965
					getCurrentEntryStatus = getCurrentEntryStatus -- 1965
				}, runId) -- 1965
			end -- 1963
			if not playActive then -- 1966
				return -- 1966
			end -- 1966
			if success and not err then -- 1967
				if originFeed and originFeed.parent then -- 1968
					originFeed.visible = false -- 1968
				end -- 1968
				return -- 1969
			end -- 1967
			mobileLaunchErrors[entry.id] = err or (useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again.") -- 1970
			return restoreMobileFeed() -- 1971
		end) -- 1955
	end -- 1914
	feedOptions = { -- 1973
		takeReceivedFile = function() -- 1973
			if allEntries.pendingPackagePath then -- 1974
				local path = allEntries.pendingPackagePath -- 1975
				allEntries.pendingPackagePath = nil -- 1976
				return path -- 1977
			end -- 1974
			return App:takeReceivedFile() -- 1978
		end, -- 1973
		onSwitchMode = function() -- 1979
			if HttpServer.wsConnectionCount == 0 then -- 1979
				allEntries.mobileControl.pendingUIMode = false -- 1979
			end -- 1979
		end, -- 1979
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1980
		getLocalEntries = function(importedProjectPath) -- 1981
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1982
			feedOptions.dirtyProjectPath = nil -- 1983
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1984
			local cached = loadCachedCatalog() -- 1985
			if cached.success and cached.snapshot then -- 1986
				for _index_0 = 1, #items do -- 1987
					local entry = items[_index_0] -- 1987
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1988
					if resource then -- 1989
						entry.resource = resource -- 1990
						entry.catalogCommit = cached.snapshot.commit -- 1991
					end -- 1989
				end -- 1987
			end -- 1986
			return items -- 1992
		end, -- 1981
		syncDiscover = function(onProgress, onDone, force) -- 1993
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1993
		end, -- 1993
		getDiscoverEntries = function() -- 1994
			local cached = loadCachedCatalog() -- 1995
			if not (cached.success and cached.snapshot) then -- 1996
				return { } -- 1996
			end -- 1996
			local items = { } -- 1997
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1998
			for _index_0 = 1, #_list_0 do -- 1998
				local resource = _list_0[_index_0] -- 1998
				local installed = lifecycle.isMobileResourceReady(resource) -- 1999
				local installPath = getResourceInstallPath(resource.id) -- 2000
				local importOnly = resource.entrypoints[1] and Path:getFilename(resource.entrypoints[1].path) == "project.godot" -- 2001
				items[#items + 1] = { -- 2003
					id = resource.id, -- 2003
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 2004
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 2005
					kind = "discover", -- 2006
					bannerFile = resource.bannerPath, -- 2007
					webPlayUrl = not importOnly and not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 2008
					sourceUrl = resource.versions[1].sources[1].url, -- 2009
					workDir = installed and installPath or nil, -- 2010
					fileName = installed and lifecycle.mobileEntrypointPath(installPath, resource.entrypoints[1].path) or nil, -- 2011
					installed = installed, -- 2012
					importOnly = importOnly, -- 2013
					resource = resource, -- 2014
					catalogCommit = cached.snapshot.commit, -- 2015
					launchError = mobileLaunchErrors[resource.id] -- 2016
				} -- 2002
			end -- 1998
			return items -- 2018
		end, -- 1994
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 2019
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 2020
				return onDone(result.success, result.entry, result.message, result.repairable) -- 2021
			end), repairIncomplete, isCanceled) -- 2020
		end, -- 2019
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 2023
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 2024
				return onDone(result.success, result.entry, result.message, result.forceable) -- 2025
			end), isCanceled) -- 2024
		end, -- 2023
		createProject = function(name, language) -- 2027
			local result = projectCreate.createMobileProject(name, language) -- 2028
			if not result.success then -- 2029
				return result -- 2029
			end -- 2029
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2030
			for _index_0 = 1, #_list_0 do -- 2030
				local entry = _list_0[_index_0] -- 2030
				if entry.workDir == result.workDir then -- 2031
					return { -- 2032
						success = true, -- 2032
						entry = entry -- 2032
					} -- 2032
				end -- 2031
			end -- 2030
			return { -- 2033
				success = false, -- 2033
				error = "created-project-not-found" -- 2033
			} -- 2033
		end, -- 2027
		onPlay = function(entry) -- 2034
			return startMobilePlay(entry) -- 2034
		end, -- 2034
		onRemix = function(entry, createProject) -- 2035
			if HttpServer.wsConnectionCount > 0 then -- 2036
				return -- 2036
			end -- 2036
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2037
			local originFeed = feedHost -- 2038
			feedHost.visible = false -- 2039
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2041
				entry = entry, -- 2041
				createProject = createProject, -- 2042
				onProjectChanged = function(current) -- 2043
					feedOptions.dirtyProjectPath = current.workDir -- 2043
				end, -- 2043
				onBack = function() -- 2044
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2045
						if entry.workDir then -- 2046
							originFeed:emit("RestoreFeedEntry", entry) -- 2046
						end -- 2046
						originFeed.visible = true -- 2047
					end -- 2045
				end, -- 2044
				onPlay = function(current) -- 2048
					return startMobilePlay(current, true) -- 2048
				end -- 2048
			})) -- 2040
		end -- 2035
	} -- 1972
	if not (App.platform == "Emscripten") then -- 2051
		feedOptions.onOpenWebIDE = function() -- 2052
			if HttpServer.wsConnectionCount > 0 then -- 2053
				return -- 2053
			end -- 2053
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2054
			return trackMobileHost(panel.startMobileWebIDE({ -- 2056
				getState = function() -- 2056
					local code = getAuthCode() -- 2057
					local now = os.time() -- 2058
					local pending = AuthSession.getPending() -- 2059
					if pending and now >= pending.expiresAt then -- 2060
						pending = nil -- 2060
					end -- 2060
					return { -- 2062
						url = _anon_func_12(webStatus), -- 2062
						pin = code, -- 2063
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2064
						pending = pending -- 2065
					} -- 2061
				end, -- 2056
				approve = AuthSession.approvePending -- 2067
			})) -- 2055
		end -- 2052
	end -- 2051
	return restartMobileFeed() -- 2069
end -- 1863
if mobileMode then -- 2071
	applyUIMode(true) -- 2071
end -- 2071
return _module_0 -- 1
