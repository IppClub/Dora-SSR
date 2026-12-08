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
local assert <const> = assert -- 11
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
local GodotProject = require("Script.Dev.GodotProject") -- 304
local allEntries = { -- 306
	dirty = { }, -- 306
	hasDirty = false, -- 306
	runId = 0 -- 306
} -- 306
local _anon_func_1 = function(file) -- 352
	local _val_0 = Path:getExt(file) -- 352
	return "ts" == _val_0 or "tsx" == _val_0 -- 352
end -- 352
allEntries.scanDir = function(path, dir, noPreview) -- 308
	if noPreview == nil then -- 308
		noPreview = false -- 308
	end -- 308
	local entries = { } -- 309
	if not dir:match("^%.") then -- 310
		local root = Path(path, dir) -- 311
		local imported = Content:exist(Path(root, ".git", "dora-import-repository")) -- 312
		local exts = { -- 313
			"lua", -- 313
			"xml", -- 313
			yueext, -- 313
			"tl", -- 313
			"wasm" -- 313
		} -- 313
		if imported then -- 314
			exts[#exts + 1] = "ts" -- 315
			exts[#exts + 1] = "tsx" -- 316
		end -- 314
		local _list_0 = getAllFiles(root, exts) -- 317
		for _index_0 = 1, #_list_0 do -- 317
			local file = _list_0[_index_0] -- 317
			if "init" == Path:getName(file):lower() then -- 318
				local fileName = Path:replaceExt(file, "") -- 319
				fileName = Path(path, dir, fileName) -- 320
				local projectPath = Path:getPath(fileName) -- 321
				local repoFile = Path(projectPath, ".dora", "repo.json") -- 322
				local repo = nil -- 323
				if Content:exist(repoFile) then -- 324
					local str = Content:load(repoFile) -- 325
					if str then -- 325
						repo = json.decode(str) -- 326
					end -- 325
				end -- 324
				local entryName = Path:getName(projectPath) -- 327
				local entryAdded -- 328
				for _index_1 = 1, #entries do -- 328
					local _des_0 = entries[_index_1] -- 328
					local ename, efile = _des_0.entryName, _des_0.fileName -- 328
					if entryName == ename and efile == fileName then -- 329
						entryAdded = true -- 329
						break -- 329
					end -- 329
				end -- 328
				if entryAdded then -- 330
					goto _continue_0 -- 330
				end -- 330
				local examples = { } -- 331
				local tests = { } -- 332
				local examplePath = Path(path, dir, Path:getPath(file), "Example") -- 333
				if Content:exist(examplePath) then -- 334
					local _list_1 = getFileEntries(examplePath) -- 335
					for _index_1 = 1, #_list_1 do -- 335
						local _des_0 = _list_1[_index_1] -- 335
						local name, ePath = _des_0.entryName, _des_0.fileName -- 335
						local entry = { -- 337
							entryName = name, -- 337
							fileName = Path(path, dir, Path:getPath(file), ePath), -- 338
							workDir = projectPath -- 339
						} -- 336
						examples[#examples + 1] = entry -- 341
					end -- 335
				end -- 334
				local testPath = Path(path, dir, Path:getPath(file), "Test") -- 342
				if Content:exist(testPath) then -- 343
					local _list_1 = getFileEntries(testPath) -- 344
					for _index_1 = 1, #_list_1 do -- 344
						local _des_0 = _list_1[_index_1] -- 344
						local name, tPath = _des_0.entryName, _des_0.fileName -- 344
						local entry = { -- 346
							entryName = name, -- 346
							fileName = Path(path, dir, Path:getPath(file), tPath), -- 347
							workDir = projectPath -- 348
						} -- 345
						tests[#tests + 1] = entry -- 350
					end -- 344
				end -- 343
				local entry = { -- 351
					entryName = entryName, -- 351
					fileName = fileName, -- 351
					projectPath = projectPath, -- 351
					examples = examples, -- 351
					tests = tests, -- 351
					repo = repo -- 351
				} -- 351
				entry.needsBuild = imported and _anon_func_1(file) and not Content:exist(fileName .. ".lua") -- 352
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
				entries[#entries + 1] = entry -- 375
			end -- 318
			::_continue_0:: -- 318
		end -- 317
		if isDesktop and #entries == 0 and GodotProject.find(root) then -- 376
			local repo -- 377
			if Content:exist(Path(root, ".dora", "repo.json")) then -- 377
				repo = json.decode(Content:load(Path(root, ".dora", "repo.json"))) -- 378
			end -- 377
			entries[#entries + 1] = { -- 379
				entryName = dir, -- 379
				fileName = Path(root, "project.godot"), -- 379
				projectPath = root, -- 379
				workDir = root, -- 379
				repo = repo -- 379
			} -- 379
		end -- 376
	end -- 310
	return entries -- 380
end -- 308
local getProjectEntries -- 382
getProjectEntries = function(path, noPreview) -- 382
	if noPreview == nil then -- 382
		noPreview = false -- 382
	end -- 382
	local entries = { } -- 383
	local _list_0 = Content:getDirs(path) -- 384
	for _index_0 = 1, #_list_0 do -- 384
		local dir = _list_0[_index_0] -- 384
		local _list_1 = allEntries.scanDir(path, dir, noPreview) -- 385
		for _index_1 = 1, #_list_1 do -- 385
			local entry = _list_1[_index_1] -- 385
			entries[#entries + 1] = entry -- 386
		end -- 385
	end -- 384
	table.sort(entries, function(a, b) -- 387
		return a.entryName < b.entryName -- 387
	end) -- 387
	return entries -- 388
end -- 382
_module_0["getProjectEntries"] = getProjectEntries -- 382
local gamesInDev -- 390
local doraTools -- 391
local isToolEntry -- 393
isToolEntry = function(entry) -- 393
	do -- 394
		local _type_0 = type(entry) -- 394
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 394
		if _tab_0 then -- 394
			local categories -- 394
			do -- 394
				local _obj_0 = entry.repo -- 394
				local _type_1 = type(_obj_0) -- 394
				if "table" == _type_1 or "userdata" == _type_1 then -- 394
					categories = _obj_0.categories -- 394
				end -- 394
			end -- 394
			if categories ~= nil then -- 394
				for _index_0 = 1, #categories do -- 395
					local category = categories[_index_0] -- 395
					if "string" == type(category) and category:lower() == "tool" then -- 396
						return true -- 397
					end -- 396
				end -- 395
			end -- 394
		end -- 394
	end -- 394
	return false -- 393
end -- 393
local getEntryTitle -- 399
getEntryTitle = function(entry) -- 399
	local title -- 400
	do -- 400
		local repo = entry.repo -- 400
		if repo then -- 400
			if repo.title and "table" == type(repo.title) then -- 401
				if useChinese then -- 402
					title = repo.title.zh -- 402
				else -- 402
					title = repo.title.en -- 402
				end -- 402
			end -- 401
		end -- 400
	end -- 400
	if title ~= nil then -- 403
		return title -- 403
	else -- 403
		return entry.entryName -- 403
	end -- 403
end -- 399
allEntries.rebuildEntries = function() -- 405
	gamesInDev = { } -- 406
	do -- 407
		local _accum_0 = { } -- 407
		local _len_0 = 1 -- 407
		local _list_0 = allEntries.builtinTools -- 407
		for _index_0 = 1, #_list_0 do -- 407
			local tool = _list_0[_index_0] -- 407
			_accum_0[_len_0] = tool -- 407
			_len_0 = _len_0 + 1 -- 407
		end -- 407
		doraTools = _accum_0 -- 407
	end -- 407
	local _list_0 = allEntries.projectEntries -- 408
	for _index_0 = 1, #_list_0 do -- 408
		local entry = _list_0[_index_0] -- 408
		if isToolEntry(entry) then -- 409
			entry.kind = "tool" -- 410
			doraTools[#doraTools + 1] = entry -- 411
		else -- 413
			entry.kind = "game" -- 413
			gamesInDev[#gamesInDev + 1] = entry -- 414
		end -- 409
	end -- 408
	for i = #allEntries, 1, -1 do -- 415
		allEntries[i] = nil -- 416
	end -- 415
	for _index_0 = 1, #gamesInDev do -- 417
		local game = gamesInDev[_index_0] -- 417
		allEntries[#allEntries + 1] = game -- 418
		local examples, tests = game.examples, game.tests -- 419
		for _index_1 = 1, #examples do -- 420
			local example = examples[_index_1] -- 420
			allEntries[#allEntries + 1] = example -- 421
		end -- 420
		for _index_1 = 1, #tests do -- 422
			local test = tests[_index_1] -- 422
			allEntries[#allEntries + 1] = test -- 423
		end -- 422
	end -- 417
end -- 405
local updateEntries -- 425
updateEntries = function() -- 425
	allEntries.projectEntries = getProjectEntries(Content.writablePath) -- 426
	allEntries.builtinTools = getFileEntries(Path(Content.assetPath, "Script", "Tools"), false) -- 427
	local _list_0 = allEntries.builtinTools -- 428
	for _index_0 = 1, #_list_0 do -- 428
		local tool = _list_0[_index_0] -- 428
		tool.kind = "tool" -- 429
		tool.builtin = true -- 430
		if tool.entryName == "RepositoryImporter" then -- 431
			tool.repo = { -- 432
				title = { -- 432
					en = "Import repository", -- 432
					zh = "从仓库导入" -- 432
				} -- 432
			} -- 432
		end -- 431
	end -- 428
	return allEntries.rebuildEntries() -- 433
end -- 425
allEntries.refreshDirtyProjects = function() -- 435
	if not allEntries.hasDirty then -- 436
		return -- 436
	end -- 436
	local dirty = allEntries.dirty -- 437
	allEntries.dirty = { } -- 438
	allEntries.hasDirty = false -- 439
	for projectPath in pairs(dirty) do -- 440
		do -- 441
			local _accum_0 = { } -- 441
			local _len_0 = 1 -- 441
			local _list_0 = allEntries.projectEntries -- 441
			for _index_0 = 1, #_list_0 do -- 441
				local entry = _list_0[_index_0] -- 441
				if entry.projectPath ~= projectPath then -- 441
					_accum_0[_len_0] = entry -- 441
					_len_0 = _len_0 + 1 -- 441
				end -- 441
			end -- 441
			allEntries.projectEntries = _accum_0 -- 441
		end -- 441
		local parentPath = Path:getPath(projectPath) -- 442
		local dir = Path:getFilename(projectPath) -- 443
		local _list_0 = allEntries.scanDir(parentPath, dir) -- 444
		for _index_0 = 1, #_list_0 do -- 444
			local entry = _list_0[_index_0] -- 444
			if entry.projectPath == projectPath then -- 445
				do -- 446
					local _obj_0 = allEntries.projectEntries -- 446
					_obj_0[#_obj_0 + 1] = entry -- 446
				end -- 446
				break -- 447
			end -- 445
		end -- 444
	end -- 440
	table.sort(allEntries.projectEntries, function(a, b) -- 448
		return a.entryName < b.entryName -- 448
	end) -- 448
	return allEntries.rebuildEntries() -- 449
end -- 435
updateEntries() -- 451
local getLaunchEntries -- 453
getLaunchEntries = function(refresh) -- 453
	if refresh == nil then -- 453
		refresh = false -- 453
	end -- 453
	if refresh then -- 454
		updateEntries() -- 454
	end -- 454
	local toInfo -- 455
	toInfo = function(entry, kind) -- 455
		local file = entry.fileName -- 456
		local asProj = not entry.builtin -- 457
		return { -- 459
			name = getEntryTitle(entry), -- 459
			file = file, -- 460
			kind = kind, -- 461
			asProj = asProj -- 462
		} -- 458
	end -- 455
	local games -- 464
	do -- 464
		local _accum_0 = { } -- 464
		local _len_0 = 1 -- 464
		for _index_0 = 1, #gamesInDev do -- 464
			local game = gamesInDev[_index_0] -- 464
			_accum_0[_len_0] = toInfo(game, "game") -- 464
			_len_0 = _len_0 + 1 -- 464
		end -- 464
		games = _accum_0 -- 464
	end -- 464
	local tools -- 465
	do -- 465
		local _accum_0 = { } -- 465
		local _len_0 = 1 -- 465
		for _index_0 = 1, #doraTools do -- 465
			local tool = doraTools[_index_0] -- 465
			_accum_0[_len_0] = toInfo(tool, "tool") -- 465
			_len_0 = _len_0 + 1 -- 465
		end -- 465
		tools = _accum_0 -- 465
	end -- 465
	return { -- 466
		games = games, -- 466
		tools = tools -- 466
	} -- 466
end -- 453
_module_0["getLaunchEntries"] = getLaunchEntries -- 453
local _anon_func_2 = function(entry, useChinese) -- 483
	local _obj_0 = entry.repo -- 483
	if _obj_0 ~= nil then -- 483
		local _obj_1 = _obj_0.description -- 483
		if _obj_1 ~= nil then -- 483
			return _obj_1[useChinese and "zh" or "en"] -- 483
		end -- 483
		return nil -- 483
	end -- 483
	return nil -- 483
end -- 483
local getMobileFeedEntries -- 468
getMobileFeedEntries = function(refresh, dirtyProjectPath) -- 468
	if refresh == nil then -- 468
		refresh = false -- 468
	end -- 468
	if dirtyProjectPath == nil then -- 468
		dirtyProjectPath = nil -- 468
	end -- 468
	if dirtyProjectPath and dirtyProjectPath ~= "" then -- 469
		allEntries.dirty[dirtyProjectPath] = true -- 470
		allEntries.hasDirty = true -- 471
	end -- 469
	if refresh then -- 472
		allEntries.dirty = { } -- 473
		allEntries.hasDirty = false -- 474
		updateEntries() -- 475
	else -- 477
		allEntries.refreshDirtyProjects() -- 477
	end -- 472
	local items = { } -- 478
	for _index_0 = 1, #gamesInDev do -- 479
		local entry = gamesInDev[_index_0] -- 479
		items[#items + 1] = { -- 481
			id = entry.entryName, -- 481
			title = getEntryTitle(entry), -- 482
			description = _anon_func_2(entry, useChinese) or (useChinese and "本地 Dora 游戏作品" or "Local Dora game"), -- 483
			fileName = entry.fileName, -- 484
			workDir = Path:getPath(entry.fileName), -- 485
			bannerFile = entry.bannerFile, -- 486
			needsBuild = entry.needsBuild, -- 487
			kind = "local" -- 488
		} -- 480
	end -- 479
	return items -- 490
end -- 468
_module_0["getMobileFeedEntries"] = getMobileFeedEntries -- 468
local doCompile -- 492
doCompile = function(minify) -- 492
	if building then -- 493
		return -- 493
	end -- 493
	building = true -- 494
	local startTime = App.runningTime -- 495
	local luaFiles = { } -- 496
	local yueFiles = { } -- 497
	local xmlFiles = { } -- 498
	local tlFiles = { } -- 499
	local writablePath = Content.writablePath -- 500
	local buildPaths = { -- 502
		{ -- 503
			Content.assetPath, -- 503
			Path(writablePath, ".build"), -- 504
			"" -- 505
		} -- 502
	} -- 501
	for _index_0 = 1, #gamesInDev do -- 508
		local _des_0 = gamesInDev[_index_0] -- 508
		local fileName = _des_0.fileName -- 508
		local gamePath = Path:getPath(Path:getRelative(fileName, writablePath)) -- 509
		buildPaths[#buildPaths + 1] = { -- 511
			Path(writablePath, gamePath), -- 511
			Path(writablePath, ".build", gamePath), -- 512
			Path(writablePath, gamePath, "Script", "?.lua") .. ";" .. Path(writablePath, gamePath, "?.lua"), -- 513
			gamePath -- 514
		} -- 510
	end -- 508
	for _index_0 = 1, #buildPaths do -- 515
		local _des_0 = buildPaths[_index_0] -- 515
		local inputPath, outputPath, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 515
		if not Content:exist(inputPath) then -- 516
			goto _continue_0 -- 516
		end -- 516
		local _list_0 = getAllFiles(inputPath, { -- 518
			"lua" -- 518
		}) -- 518
		for _index_1 = 1, #_list_0 do -- 518
			local file = _list_0[_index_1] -- 518
			luaFiles[#luaFiles + 1] = { -- 520
				file, -- 520
				Path(inputPath, file), -- 521
				Path(outputPath, file), -- 522
				gamePath -- 523
			} -- 519
		end -- 518
		local _list_1 = getAllFiles(inputPath, { -- 525
			yueext -- 525
		}) -- 525
		for _index_1 = 1, #_list_1 do -- 525
			local file = _list_1[_index_1] -- 525
			yueFiles[#yueFiles + 1] = { -- 527
				file, -- 527
				Path(inputPath, file), -- 528
				Path(outputPath, Path:replaceExt(file, "lua")), -- 529
				searchPath, -- 530
				gamePath -- 531
			} -- 526
		end -- 525
		local _list_2 = getAllFiles(inputPath, { -- 533
			"xml" -- 533
		}) -- 533
		for _index_1 = 1, #_list_2 do -- 533
			local file = _list_2[_index_1] -- 533
			xmlFiles[#xmlFiles + 1] = { -- 535
				file, -- 535
				Path(inputPath, file), -- 536
				Path(outputPath, Path:replaceExt(file, "lua")), -- 537
				gamePath -- 538
			} -- 534
		end -- 533
		local _list_3 = getAllFiles(inputPath, { -- 540
			"tl" -- 540
		}) -- 540
		for _index_1 = 1, #_list_3 do -- 540
			local file = _list_3[_index_1] -- 540
			if not file:match(".*%.d%.tl$") then -- 541
				tlFiles[#tlFiles + 1] = { -- 543
					file, -- 543
					Path(inputPath, file), -- 544
					Path(outputPath, Path:replaceExt(file, "lua")), -- 545
					searchPath, -- 546
					gamePath -- 547
				} -- 542
			end -- 541
		end -- 540
		::_continue_0:: -- 516
	end -- 515
	local paths -- 549
	do -- 549
		local _tbl_0 = { } -- 549
		local _list_0 = { -- 550
			luaFiles, -- 550
			yueFiles, -- 550
			xmlFiles, -- 550
			tlFiles -- 550
		} -- 550
		for _index_0 = 1, #_list_0 do -- 550
			local files = _list_0[_index_0] -- 550
			for _index_1 = 1, #files do -- 551
				local file = files[_index_1] -- 551
				_tbl_0[Path:getPath(file[3])] = true -- 549
			end -- 549
		end -- 549
		paths = _tbl_0 -- 549
	end -- 549
	for path in pairs(paths) do -- 553
		Content:mkdir(path) -- 553
	end -- 553
	local totalFiles = #yueFiles + #xmlFiles + #tlFiles -- 555
	local fileCount = 0 -- 556
	local errors = { } -- 557
	for _index_0 = 1, #yueFiles do -- 558
		local _des_0 = yueFiles[_index_0] -- 558
		local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 558
		local filename -- 559
		if gamePath then -- 559
			filename = Path(gamePath, file) -- 559
		else -- 559
			filename = file -- 559
		end -- 559
		yue.compile(input, output, searchPath, function(codes, err, globals) -- 560
			if not codes then -- 561
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 562
				return -- 563
			end -- 561
			local success, result = LintYueGlobals(codes, globals) -- 564
			local yueCodes -- 565
			if not success then -- 566
				yueCodes = Content:load(input) -- 567
				if yueCodes then -- 567
					local CheckTIC80Code -- 568
					do -- 568
						local _obj_0 = require("Utils") -- 568
						CheckTIC80Code = _obj_0.CheckTIC80Code -- 568
					end -- 568
					local isTIC80, tic80APIs = CheckTIC80Code(yueCodes) -- 569
					if isTIC80 then -- 570
						success, result = LintYueGlobals(codes, globals, true, tic80APIs) -- 571
					end -- 570
				end -- 567
			end -- 566
			if success then -- 572
				return "-- [yue]: " .. tostring(file) .. "\n" .. tostring(codes) -- 573
			else -- 575
				if yueCodes then -- 575
					local globalErrors = { } -- 576
					for _index_1 = 1, #result do -- 577
						local _des_1 = result[_index_1] -- 577
						local name, line, col = _des_1[1], _des_1[2], _des_1[3] -- 577
						local countLine = 1 -- 578
						local code = "" -- 579
						for lineCode in yueCodes:gmatch("([^\r\n]*)\r?\n?") do -- 580
							if countLine == line then -- 581
								code = lineCode -- 582
								break -- 583
							end -- 581
							countLine = countLine + 1 -- 584
						end -- 580
						globalErrors[#globalErrors + 1] = "invalid global variable \"" .. tostring(name) .. "\"\nin \"" .. tostring(filename) .. "\", at line " .. tostring(line) .. ", col " .. tostring(col) .. ".\n" .. tostring(code:gsub("\t", " ") .. '\n' .. string.rep(" ", col - 1) .. "^") -- 585
					end -- 577
					if #globalErrors > 0 then -- 586
						errors[#errors + 1] = table.concat(globalErrors, "\n") -- 586
					end -- 586
				else -- 588
					errors[#errors + 1] = "failed to load file " .. tostring(input) -- 588
				end -- 575
				if #errors == 0 then -- 589
					return codes -- 589
				end -- 589
			end -- 572
		end, function(success) -- 560
			if success then -- 590
				print("Yue compiled: " .. tostring(filename)) -- 590
			end -- 590
			fileCount = fileCount + 1 -- 591
		end) -- 560
	end -- 558
	thread(function() -- 593
		for _index_0 = 1, #xmlFiles do -- 594
			local _des_0 = xmlFiles[_index_0] -- 594
			local file, input, output, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 594
			local filename -- 595
			if gamePath then -- 595
				filename = Path(gamePath, file) -- 595
			else -- 595
				filename = file -- 595
			end -- 595
			local sourceCodes = Content:loadAsync(input) -- 596
			local codes, err = xml.tolua(sourceCodes) -- 597
			if not codes then -- 598
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 599
			else -- 601
				Content:saveAsync(output, "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes)) -- 601
				print("Xml compiled: " .. tostring(filename)) -- 602
			end -- 598
			fileCount = fileCount + 1 -- 603
		end -- 594
	end) -- 593
	thread(function() -- 605
		for _index_0 = 1, #tlFiles do -- 606
			local _des_0 = tlFiles[_index_0] -- 606
			local file, input, output, searchPath, gamePath = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 606
			local filename -- 607
			if gamePath then -- 607
				filename = Path(gamePath, file) -- 607
			else -- 607
				filename = file -- 607
			end -- 607
			local sourceCodes = Content:loadAsync(input) -- 608
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 609
			if not codes then -- 610
				errors[#errors + 1] = "Compile errors in " .. tostring(filename) .. ".\n" .. tostring(err) -- 611
			else -- 613
				Content:saveAsync(output, codes) -- 613
				print("Teal compiled: " .. tostring(filename)) -- 614
			end -- 610
			fileCount = fileCount + 1 -- 615
		end -- 606
	end) -- 605
	return thread(function() -- 617
		wait(function() -- 618
			return fileCount == totalFiles -- 618
		end) -- 618
		if minify then -- 619
			local _list_0 = { -- 620
				yueFiles, -- 620
				xmlFiles, -- 620
				tlFiles -- 620
			} -- 620
			for _index_0 = 1, #_list_0 do -- 620
				local files = _list_0[_index_0] -- 620
				for _index_1 = 1, #files do -- 620
					local file = files[_index_1] -- 620
					local output = Path:replaceExt(file[3], "lua") -- 621
					luaFiles[#luaFiles + 1] = { -- 623
						Path:replaceExt(file[1], "lua"), -- 623
						output, -- 624
						output -- 625
					} -- 622
				end -- 620
			end -- 620
			local FormatMini -- 627
			do -- 627
				local _obj_0 = require("luaminify") -- 627
				FormatMini = _obj_0.FormatMini -- 627
			end -- 627
			for _index_0 = 1, #luaFiles do -- 628
				local _des_0 = luaFiles[_index_0] -- 628
				local file, input, output = _des_0[1], _des_0[2], _des_0[3] -- 628
				if Content:exist(input) then -- 629
					local sourceCodes = Content:loadAsync(input) -- 630
					local res, err = FormatMini(sourceCodes) -- 631
					if res then -- 632
						Content:saveAsync(output, res) -- 633
						print("Minify: " .. tostring(file)) -- 634
					else -- 636
						errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 636
					end -- 632
				else -- 638
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 638
				end -- 629
			end -- 628
			package.loaded["luaminify.FormatMini"] = nil -- 639
			package.loaded["luaminify.ParseLua"] = nil -- 640
			package.loaded["luaminify.Scope"] = nil -- 641
			package.loaded["luaminify.Util"] = nil -- 642
		end -- 619
		local errorMessage = table.concat(errors, "\n") -- 643
		if errorMessage ~= "" then -- 644
			print(errorMessage) -- 644
		end -- 644
		local builtFiles = totalFiles + (minify and #luaFiles or 0) - #errors -- 645
		print(tostring(builtFiles) .. " " .. tostring(builtFiles == 1 and 'file' or 'files') .. " built! Cost " .. tostring(string.format('%.2f', App.runningTime - startTime)) .. "s") -- 646
		print(tostring(#errors) .. " " .. tostring(#errors == 1 and 'file failed' or 'files failed') .. " to build.") -- 647
		Content:clearPathCache() -- 648
		teal.clear() -- 649
		yue.clear() -- 650
		building = false -- 651
	end) -- 617
end -- 492
local doClean -- 653
doClean = function() -- 653
	if building then -- 654
		return -- 654
	end -- 654
	local writablePath = Content.writablePath -- 655
	local targetDir = Path(writablePath, ".build") -- 656
	Content:clearPathCache() -- 657
	if Content:remove(targetDir) then -- 658
		return print("Cleaned: " .. tostring(targetDir)) -- 659
	end -- 658
end -- 653
local screenScale = 2.0 -- 661
local scaleContent = false -- 662
local isInEntry = true -- 663
local currentEntry = nil -- 664
local footerWindow = nil -- 666
local entryWindow = nil -- 667
local testingThread = nil -- 668
local mobileMode = config.mobileFeed -- 669
allEntries.mobileControl = { } -- 670
local feedHost = nil -- 671
local remixHost = nil -- 672
local startMobileUI = nil -- 673
allEntries.mobileControl.webControlled = false -- 674
allEntries.mobileControl.mobileHosts = { } -- 675
allEntries.mobileControl.suspendedMobileHosts = { } -- 676
local trackMobileHost -- 678
trackMobileHost = function(host) -- 678
	do -- 679
		local _accum_0 = { } -- 679
		local _len_0 = 1 -- 679
		local _list_0 = allEntries.mobileControl.mobileHosts -- 679
		for _index_0 = 1, #_list_0 do -- 679
			local item = _list_0[_index_0] -- 679
			if item.parent then -- 679
				_accum_0[_len_0] = item -- 679
				_len_0 = _len_0 + 1 -- 679
			end -- 679
		end -- 679
		allEntries.mobileControl.mobileHosts = _accum_0 -- 679
	end -- 679
	do -- 680
		local _obj_0 = allEntries.mobileControl.mobileHosts -- 680
		_obj_0[#_obj_0 + 1] = host -- 680
	end -- 680
	return host -- 681
end -- 678
local clearMobileUI -- 683
clearMobileUI = function() -- 683
	local _list_0 = allEntries.mobileControl.mobileHosts -- 684
	for _index_0 = 1, #_list_0 do -- 684
		local host = _list_0[_index_0] -- 684
		if host.parent then -- 685
			host:removeFromParent(true) -- 685
		end -- 685
	end -- 684
	allEntries.mobileControl.mobileHosts = { } -- 686
	allEntries.mobileControl.suspendedMobileHosts = { } -- 687
	feedHost = nil -- 688
	remixHost = nil -- 689
end -- 683
local syncWebIDEControl -- 691
syncWebIDEControl = function() -- 691
	local connected = HttpServer.wsConnectionCount > 0 -- 692
	if connected then -- 693
		allEntries.mobileControl.pendingUIMode = nil -- 694
		local _list_0 = allEntries.mobileControl.mobileHosts -- 695
		for _index_0 = 1, #_list_0 do -- 695
			local host = _list_0[_index_0] -- 695
			if not host.parent then -- 696
				goto _continue_0 -- 696
			end -- 696
			if not (allEntries.mobileControl.suspendedMobileHosts[host] ~= nil) then -- 697
				allEntries.mobileControl.suspendedMobileHosts[host] = host.visible -- 698
				host:emit("SuspendLocalUI") -- 699
			end -- 697
			host.visible = false -- 700
			::_continue_0:: -- 696
		end -- 695
	elseif allEntries.mobileControl.webControlled then -- 701
		for host, visible in pairs(allEntries.mobileControl.suspendedMobileHosts) do -- 702
			if host.parent then -- 703
				host.visible = visible -- 704
				host:emit("ResumeLocalUI") -- 705
			end -- 703
		end -- 702
		allEntries.mobileControl.suspendedMobileHosts = { } -- 706
	end -- 693
	allEntries.mobileControl.webControlled = connected -- 707
	return connected -- 708
end -- 691
local getUIMode -- 710
getUIMode = function() -- 710
	return mobileMode and "mobile" or "traditional" -- 710
end -- 710
_module_0["getUIMode"] = getUIMode -- 710
local setUIMode -- 711
setUIMode = function(mode) -- 711
	if not (("mobile" == mode or "traditional" == mode)) then -- 712
		return false -- 712
	end -- 712
	if HttpServer.wsConnectionCount > 0 then -- 713
		return false -- 713
	end -- 713
	if (allEntries.mobileControl.pendingUIMode ~= nil) or not isInEntry or testingThread then -- 714
		return false -- 714
	end -- 714
	local wantsMobile = mode == "mobile" -- 715
	if wantsMobile == mobileMode then -- 716
		return true -- 716
	end -- 716
	if mobileMode then -- 717
		if not (feedHost and feedHost.visible) then -- 718
			return false -- 718
		end -- 718
		feedHost:emit("SwitchUIMode") -- 720
		return allEntries.mobileControl.pendingUIMode == false -- 721
	end -- 717
	allEntries.mobileControl.pendingUIMode = true -- 722
	return true -- 723
end -- 711
_module_0["setUIMode"] = setUIMode -- 711
local applyUIMode -- 725
applyUIMode = function(enabled) -- 725
	if HttpServer.wsConnectionCount > 0 then -- 727
		return false -- 727
	end -- 727
	if enabled then -- 728
		local ok, err = pcall(startMobileUI) -- 729
		if not ok then -- 730
			if feedHost then -- 731
				feedHost:removeFromParent(true) -- 731
			end -- 731
			feedHost = nil -- 732
			mobileMode = false -- 733
			Log("Error", "Failed to start Mobile UI: " .. tostring(err)) -- 734
			return false -- 735
		end -- 730
	else -- 737
		clearMobileUI() -- 737
		updateEntries() -- 738
	end -- 728
	mobileMode = enabled -- 739
	config.mobileFeed = enabled -- 740
	return true -- 741
end -- 725
local setupEventHandlers = nil -- 743
local enterEntryAsync = nil -- 744
local allClear -- 746
allClear = function() -- 746
	if allEntries.mobileControl.webControlled or HttpServer.wsConnectionCount > 0 then -- 748
		clearMobileUI() -- 748
	end -- 748
	local systemNodes = { } -- 751
	local preserveSystemNode -- 752
	preserveSystemNode = function(node) -- 752
		if systemNodes[node] then -- 753
			return -- 753
		end -- 753
		systemNodes[node] = true -- 754
		do -- 755
			local clip = tolua.cast(node, "ClipNode") -- 755
			if clip then -- 755
				if clip.stencil then -- 756
					preserveSystemNode(clip.stencil) -- 756
				end -- 756
			end -- 755
		end -- 755
		return node:eachChild(function(child) -- 757
			preserveSystemNode(child) -- 758
			return false -- 759
		end) -- 757
	end -- 752
	for _index_0 = 1, #Routine do -- 760
		local routine = Routine[_index_0] -- 760
		if footerWindow == routine or entryWindow == routine or testingThread == routine then -- 762
			goto _continue_0 -- 763
		else -- 765
			Routine:remove(routine) -- 765
		end -- 761
		::_continue_0:: -- 761
	end -- 760
	for _index_0 = 1, #moduleCache do -- 766
		local module = moduleCache[_index_0] -- 766
		package.loaded[module] = nil -- 767
	end -- 766
	moduleCache = { } -- 768
	Director:cleanup() -- 769
	Entity:clear() -- 770
	Platformer.Data:clear() -- 771
	Platformer.UnitAction:clear() -- 772
	Audio:stopAll(0.2) -- 773
	Struct:clear() -- 774
	View.nearPlaneDistance = 0.1 -- 777
	View.farPlaneDistance = 10000 -- 778
	View.fieldOfView = 45 -- 779
	View.postEffect = nil -- 780
	View.scale = scaleContent and screenScale or 1 -- 781
	Director.clearColor = Color(0xff1a1a1a) -- 782
	teal.clear() -- 783
	yue.clear() -- 784
	preserveSystemNode(Director.systemUI) -- 787
	for _, item in pairs(ubox()) do -- 788
		local node = tolua.cast(item, "Node") -- 789
		if node then -- 789
			if not systemNodes[node] then -- 790
				node:cleanup() -- 790
			end -- 790
		end -- 789
	end -- 788
	collectgarbage() -- 791
	collectgarbage() -- 792
	Wasm:clear() -- 793
	thread(function() -- 794
		sleep() -- 795
		return Cache:removeUnused() -- 796
	end) -- 794
	setupEventHandlers() -- 797
	Content.searchPaths = searchPaths -- 798
	App.idled = true -- 799
end -- 746
_module_0["allClear"] = allClear -- 746
local clearTempFiles -- 801
clearTempFiles = function() -- 801
	local writablePath = Content.writablePath -- 802
	local uploadPath = Path(writablePath, ".upload") -- 803
	if Content:exist(uploadPath) then -- 804
		local _list_0 = Content:getDirs(uploadPath) -- 806
		for _index_0 = 1, #_list_0 do -- 806
			local dir = _list_0[_index_0] -- 806
			if dir ~= "resume" then -- 807
				Content:remove(Path(uploadPath, dir)) -- 807
			end -- 807
		end -- 806
		local _list_1 = Content:getFiles(uploadPath) -- 808
		for _index_0 = 1, #_list_1 do -- 808
			local file = _list_1[_index_0] -- 808
			Content:remove(Path(uploadPath, file)) -- 809
		end -- 808
	end -- 804
	if Content:exist(Path(writablePath, ".download")) then -- 810
		return Content:remove(Path(writablePath, ".download")) -- 810
	end -- 810
end -- 801
local waitForWebStart = true -- 812
thread(function() -- 813
	sleep(2) -- 814
	waitForWebStart = false -- 815
end) -- 813
local reloadDevEntry -- 817
reloadDevEntry = function() -- 817
	return thread(function() -- 817
		waitForWebStart = true -- 818
		doClean() -- 819
		allClear() -- 820
		_G.require = oldRequire -- 821
		Dora.require = oldRequire -- 822
		package.loaded["Script.Dev.Entry"] = nil -- 823
		package.loaded["Script.Dev.WebServer"] = nil -- 824
		return Director.systemScheduler:schedule(function() -- 825
			Routine:clear() -- 826
			oldRequire("Script.Dev.Entry") -- 827
			return true -- 828
		end) -- 825
	end) -- 817
end -- 817
local setWorkspace -- 830
setWorkspace = function(path) -- 830
	clearTempFiles() -- 831
	Content.writablePath = path -- 832
	config.writablePath = Content.writablePath -- 833
	return thread(function() -- 834
		sleep() -- 835
		return reloadDevEntry() -- 836
	end) -- 834
end -- 830
_module_0["setWorkspace"] = setWorkspace -- 830
local chooseWorkspace -- 838
chooseWorkspace = function(callback, allowedConnections) -- 838
	if allowedConnections == nil then -- 838
		allowedConnections = nil -- 838
	end -- 838
	return App:openFileDialog(true, function(path) -- 839
		if path == "" then -- 840
			return callback({ -- 840
				success = false, -- 840
				cancelled = true -- 840
			}) -- 840
		end -- 840
		if allowedConnections and HttpServer.wsConnectionCount > allowedConnections then -- 841
			return callback({ -- 842
				success = false, -- 842
				code = "WEB_IDE_CONNECTED" -- 842
			}) -- 842
		end -- 841
		local relPath = Path:getRelative(Content.assetPath, path) -- 843
		if "" == relPath or ".." == relPath:sub(1, 2) then -- 844
			setWorkspace(path) -- 845
			return callback({ -- 846
				success = true -- 846
			}) -- 846
		else -- 848
			return callback({ -- 848
				success = false, -- 848
				code = "INVALID_WORKSPACE" -- 848
			}) -- 848
		end -- 844
	end) -- 839
end -- 838
_module_0["chooseWorkspace"] = chooseWorkspace -- 838
local quit = false -- 850
local activeSearchId = 0 -- 852
local handleSearchFiles -- 854
handleSearchFiles = function(payload) -- 854
	if not payload then -- 855
		return -- 855
	end -- 855
	local id = payload.id -- 856
	if id == nil then -- 857
		return -- 857
	end -- 857
	activeSearchId = id -- 858
	local path, exts, globs, extensionLevels, pattern = payload.path, payload.exts, payload.globs, payload.extensionLevels, payload.pattern -- 859
	if path == nil then -- 860
		path = "" -- 860
	end -- 860
	if exts == nil then -- 861
		exts = { } -- 861
	end -- 861
	if globs == nil then -- 862
		globs = { } -- 862
	end -- 862
	if extensionLevels == nil then -- 863
		extensionLevels = { } -- 863
	end -- 863
	if pattern == nil then -- 864
		pattern = "" -- 864
	end -- 864
	if pattern == "" then -- 866
		return -- 866
	end -- 866
	local useRegex = payload.useRegex == true -- 867
	local caseSensitive = payload.caseSensitive == true -- 868
	local includeContent = payload.includeContent ~= false -- 869
	local contentWindow = payload.contentWindow or 0 -- 870
	return Director.systemScheduler:schedule(once(function() -- 871
		local stopped = false -- 872
		Content:searchFilesAsync(path, exts, extensionLevels, globs, pattern, useRegex, caseSensitive, includeContent, contentWindow, function(result) -- 873
			if activeSearchId ~= id then -- 874
				stopped = true -- 875
				return true -- 876
			end -- 874
			emit("AppWS", "Send", json.encode({ -- 878
				name = "SearchFilesResult", -- 878
				id = id, -- 878
				result = result -- 878
			})) -- 877
			return false -- 880
		end) -- 873
		return emit("AppWS", "Send", json.encode({ -- 882
			name = "SearchFilesDone", -- 882
			id = id, -- 882
			stopped = stopped -- 882
		})) -- 881
	end)) -- 871
end -- 854
local stop -- 885
stop = function() -- 885
	if isInEntry then -- 886
		return false -- 886
	end -- 886
	allClear() -- 887
	isInEntry = true -- 888
	currentEntry = nil -- 889
	return true -- 890
end -- 885
_module_0["stop"] = stop -- 885
local getCurrentEntryStatus -- 892
getCurrentEntryStatus = function() -- 892
	local entry = currentEntry -- 893
	if not (entry and not isInEntry) then -- 894
		return { -- 894
			success = true, -- 894
			running = false, -- 894
			runId = allEntries.runId -- 894
		} -- 894
	end -- 894
	local status = { -- 896
		success = true, -- 896
		running = true, -- 897
		kind = entry.runKind or "file", -- 898
		runId = allEntries.runId, -- 899
		entryName = entry.entryName, -- 900
		fileName = entry.fileName -- 901
	} -- 895
	if entry.workDir then -- 902
		status.workDir = entry.workDir -- 902
	end -- 902
	if entry.projectRoot then -- 903
		status.projectRoot = entry.projectRoot -- 903
	end -- 903
	return status -- 904
end -- 892
_module_0["getCurrentEntryStatus"] = getCurrentEntryStatus -- 892
local _anon_func_3 = function(_with_0) -- 928
	local _val_0 = App.platform -- 928
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 928
end -- 928
local _anon_func_4 = function(_with_0) -- 962
	local _val_0 = App.platform -- 962
	return "Windows" == _val_0 or "macOS" == _val_0 or "Android" == _val_0 -- 962
end -- 962
setupEventHandlers = function() -- 906
	local _with_0 = Director.postNode -- 907
	if App.platform == "Windows" then -- 908
		_with_0:gslot("AppURLHandlerState", function(state) -- 909
			allEntries.urlHandlerState = state -- 910
			if state == "missing" then -- 911
				return emit("AppURLHandler", "register") -- 911
			end -- 911
		end) -- 909
		emit("AppURLHandler", "query") -- 912
	end -- 908
	_with_0:onAppEvent(function(eventType) -- 913
		if "Quit" == eventType then -- 914
			quit = true -- 915
			allClear() -- 916
			return clearTempFiles() -- 917
		elseif "Shutdown" == eventType then -- 918
			return stop() -- 919
		end -- 913
	end) -- 913
	_with_0:onAppChange(function(settingName) -- 920
		if "Theme" == settingName then -- 921
			config.themeColor = App.themeColor:toARGB() -- 922
		elseif "Locale" == settingName then -- 923
			config.locale = App.locale -- 924
			updateLocale() -- 925
			return teal.clear(true) -- 926
		elseif "FullScreen" == settingName or "Size" == settingName or "Position" == settingName then -- 927
			if _anon_func_3(_with_0) then -- 928
				if "FullScreen" == settingName then -- 930
					config.fullScreen = App.fullScreen -- 930
				elseif "Position" == settingName then -- 931
					local _obj_0 = App.winPosition -- 931
					config.winX, config.winY = _obj_0.x, _obj_0.y -- 931
				elseif "Size" == settingName then -- 932
					local width, height -- 933
					do -- 933
						local _obj_0 = App.winSize -- 933
						width, height = _obj_0.width, _obj_0.height -- 933
					end -- 933
					config.winWidth = width -- 934
					config.winHeight = height -- 935
				end -- 929
			end -- 928
		end -- 920
	end) -- 920
	_with_0:onAppWS(function(event) -- 936
		if event.type == "Close" then -- 937
			if HttpServer.wsConnectionCount == 0 then -- 938
				updateEntries() -- 939
			end -- 938
			return -- 940
		end -- 937
		if not (event.type == "Receive") then -- 941
			return -- 941
		end -- 941
		local data = json.decode(event.msg) -- 942
		if not data then -- 943
			return -- 943
		end -- 943
		local _exp_0 = data.name -- 944
		if "SearchFiles" == _exp_0 then -- 945
			return handleSearchFiles(data) -- 946
		elseif "SearchFilesStop" == _exp_0 then -- 947
			if data.id == nil or data.id == activeSearchId then -- 948
				activeSearchId = 0 -- 949
			end -- 948
		end -- 944
	end) -- 936
	_with_0:slot("UpdateEntries", function() -- 950
		return updateEntries() -- 950
	end) -- 950
	_with_0:gslot("RepositoryImport", function(repository) -- 951
		return Director.systemScheduler:schedule(once(function() -- 952
			if not (currentEntry and currentEntry.entryName == "RepositoryImporter") then -- 953
				local importIDE = oldRequire("Dev.ImportIDE") -- 954
				allEntries.importRestoreIDE = importIDE.getNativeState() == "visible" -- 955
			end -- 953
			if mobileMode then -- 958
				clearMobileUI() -- 958
			end -- 958
			allClear() -- 959
			if _anon_func_4(_with_0) and App.webIDEEnabled then -- 962
				emit("AppWebView", "/ide/hide", false) -- 962
			end -- 962
			return enterEntryAsync({ -- 964
				entryName = "RepositoryImporter", -- 964
				fileName = Path(Content.assetPath, "Script", "Tools", "RepositoryImporter"), -- 965
				runKind = "tool", -- 966
				argument = repository -- 967
			}) -- 963
		end)) -- 952
	end) -- 951
	_with_0:gslot("RepositoryImported", function() -- 969
		return updateEntries() -- 969
	end) -- 969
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
	return _with_0 -- 907
end -- 906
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
local _anon_func_5 = function(name, yueext) -- 1026
	local _val_0 = Path:getExt(name) -- 1026
	return "lua" == _val_0 or "xml" == _val_0 or yueext == _val_0 or "tl" == _val_0 or "wasm" == _val_0 or "ts" == _val_0 or "tsx" == _val_0 -- 1026
end -- 1026
local _anon_func_6 = function(_with_0, err, fontSize, width) -- 1070
	local label = Label("sarasa-mono-sc-regular", fontSize) -- 1070
	label.alignment = "Left" -- 1071
	label.textWidth = width - fontSize -- 1072
	label.text = err -- 1073
	return label -- 1070
end -- 1070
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
	local superseded = false -- 1012
	local success, failure = xpcall(function() -- 1013
		if workDir == nil then -- 1014
			workDir = entry.projectPath or Path:getPath(file) -- 1014
		end -- 1014
		local _list_0 = GetProjectSearchPaths(workDir) -- 1015
		for _index_0 = 1, #_list_0 do -- 1015
			local directory = _list_0[_index_0] -- 1015
			Content:insertSearchPath(1, directory) -- 1016
		end -- 1015
		local projectRun = entry.runKind == "project" or entry.projectPath ~= nil -- 1017
		local godotOnly = Path:getFilename(file) == "project.godot" -- 1018
		local prepared -- 1019
		if isDesktop and projectRun and GodotProject.find(workDir) then -- 1020
			local hasInit = false -- 1023
			if not godotOnly then -- 1024
				local _list_1 = Content:getFiles(Path:getPath(file)) -- 1025
				for _index_0 = 1, #_list_1 do -- 1025
					local name = _list_1[_index_0] -- 1025
					if Path:getName(name) == "init" and _anon_func_5(name, yueext) then -- 1026
						hasInit = true -- 1027
						break -- 1028
					end -- 1026
				end -- 1025
			end -- 1024
			if not (hasInit and Content:exist(Path(workDir, "dora_import.lua"))) then -- 1029
				local project, reason = GodotProject.prepare(workDir) -- 1030
				superseded = launchRunId ~= allEntries.runId or isInEntry or currentEntry ~= entry -- 1031
				if not superseded then -- 1032
					assert(project, reason) -- 1033
					if not hasInit then -- 1034
						prepared = project -- 1034
					end -- 1034
				end -- 1032
			end -- 1029
		end -- 1020
		if not superseded then -- 1035
			if prepared then -- 1036
				GodotProject.launch(prepared) -- 1037
			else -- 1039
				local result = require(file) -- 1039
				if "function" == type(result) then -- 1040
					result(entry.argument) -- 1040
				end -- 1040
			end -- 1036
		end -- 1035
		return nil -- 1041
	end, function(msg) -- 1041
		local err = debug.traceback(msg) -- 1043
		Log("Error", err) -- 1044
		allClear() -- 1045
		local ScrollArea = require("UI.Control.Basic.ScrollArea") -- 1046
		local viewWidth, viewHeight -- 1047
		do -- 1047
			local _obj_0 = View.size -- 1047
			viewWidth, viewHeight = _obj_0.width, _obj_0.height -- 1047
		end -- 1047
		local width, height = viewWidth - 20, viewHeight - 20 -- 1048
		local fontSize = math.floor(20 * App.devicePixelRatio) -- 1049
		Director.ui:addChild((function() -- 1050
			local root = AlignNode() -- 1050
			do -- 1051
				local _obj_0 = App.bufferSize -- 1051
				width, height = _obj_0.width, _obj_0.height -- 1051
			end -- 1051
			root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1052
			root:onAppChange(function(settingName) -- 1053
				if settingName == "Size" then -- 1053
					do -- 1054
						local _obj_0 = App.bufferSize -- 1054
						width, height = _obj_0.width, _obj_0.height -- 1054
					end -- 1054
					return root:css("width: " .. tostring(width) .. "; height: " .. tostring(height)) -- 1055
				end -- 1053
			end) -- 1053
			root:addChild((function() -- 1056
				local _with_0 = ScrollArea({ -- 1057
					width = width, -- 1057
					height = height, -- 1058
					paddingX = 0, -- 1059
					paddingY = 50, -- 1060
					viewWidth = height, -- 1061
					viewHeight = height -- 1062
				}) -- 1056
				root:onAlignLayout(function(w, h) -- 1064
					_with_0.position = Vec2(w / 2, h / 2) -- 1065
					w = w - 20 -- 1066
					h = h - 20 -- 1067
					_with_0.view.children.first.textWidth = w - fontSize -- 1068
					return _with_0:adjustSizeWithAlign("Auto", 10, Size(w, h)) -- 1069
				end) -- 1064
				_with_0.view:addChild(_anon_func_6(_with_0, err, fontSize, width)) -- 1070
				return _with_0 -- 1056
			end)()) -- 1056
			return root -- 1050
		end)()) -- 1050
		return err -- 1074
	end) -- 1013
	if superseded then -- 1075
		return false, "superseded" -- 1075
	end -- 1075
	return success, failure -- 1076
end -- 1002
_module_0["enterEntryAsync"] = enterEntryAsync -- 1002
local enterDemoEntry -- 1078
enterDemoEntry = function(entry) -- 1078
	return thread(function() -- 1078
		return enterEntryAsync(entry) -- 1078
	end) -- 1078
end -- 1078
local reloadCurrentEntry -- 1080
reloadCurrentEntry = function() -- 1080
	if currentEntry then -- 1081
		allClear() -- 1082
		return enterDemoEntry(currentEntry) -- 1083
	end -- 1081
end -- 1080
Director.clearColor = Color(0xff1a1a1a) -- 1085
local descColor = Color(0xffa1a1a1) -- 1086
local extraOperations -- 1089
do -- 1089
	local BeginDisabled, BeginPopup, BeginPopupModal = ImGui.BeginDisabled, ImGui.BeginPopup, ImGui.BeginPopupModal -- 1090
	local BeginTooltip, Button, Checkbox = ImGui.BeginTooltip, ImGui.Button, ImGui.Checkbox -- 1091
	local CloseCurrentPopup, IsItemHovered, OpenPopup = ImGui.CloseCurrentPopup, ImGui.IsItemHovered, ImGui.OpenPopup -- 1092
	local PushStyleVar, PushTextWrapPos, SameLine = ImGui.PushStyleVar, ImGui.PushTextWrapPos, ImGui.SameLine -- 1093
	local Selectable, Separator, SeparatorText = ImGui.Selectable, ImGui.Separator, ImGui.SeparatorText -- 1094
	local SetNextWindowPosCenter, SetNextWindowSize, Text = ImGui.SetNextWindowPosCenter, ImGui.SetNextWindowSize, ImGui.Text -- 1095
	local TextColored, TextWrapped, TreeNode = ImGui.TextColored, ImGui.TextWrapped, ImGui.TreeNode -- 1096
	local renderAgentStorage = require("Script.Dev.AgentStoragePanel") -- 1097
	local isOSSLicenseExist = Content:exist("LICENSES") -- 1098
	local ossLicenses = nil -- 1099
	local ossLicensePopup = tostring(useChinese and '开源协议' or 'OSS Licenses') .. "##ossLicenses" -- 1100
	local failedSetFolder = false -- 1101
	local statusFlags = { -- 1102
		"NoResize", -- 1102
		"NoMove", -- 1102
		"NoCollapse", -- 1102
		"AlwaysAutoResize", -- 1102
		"NoSavedSettings" -- 1102
	} -- 1102
	extraOperations = function() -- 1109
		local zh = useChinese -- 1110
		if isDesktop then -- 1111
			local alwaysOnTop = config.alwaysOnTop -- 1112
			do -- 1113
				local changed -- 1113
				changed, alwaysOnTop = Checkbox(zh and "窗口置顶" or "Always On Top", alwaysOnTop) -- 1113
				if changed then -- 1113
					App.alwaysOnTop = alwaysOnTop -- 1114
					config.alwaysOnTop = alwaysOnTop -- 1115
				end -- 1113
			end -- 1113
			local virtualGamepadEnabled = Controller.virtualGamepadEnabled -- 1116
			do -- 1117
				local changed -- 1117
				changed, virtualGamepadEnabled = Checkbox(zh and "键盘模拟手柄" or "Keyboard as Gamepad", virtualGamepadEnabled) -- 1117
				if changed then -- 1117
					Controller.virtualGamepadEnabled = virtualGamepadEnabled -- 1118
					config.virtualGamepadEnabled = virtualGamepadEnabled -- 1119
				end -- 1117
			end -- 1117
			SameLine() -- 1120
			TextColored(descColor, "(?)") -- 1121
			if IsItemHovered() then -- 1122
				BeginTooltip(function() -- 1123
					return PushTextWrapPos(360, function() -- 1124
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

When enabled, regular key and text input events are suppressed; mapped keys are delivered only as virtual gamepad input.]]) -- 1125
					end) -- 1124
				end) -- 1123
			end -- 1122
		end -- 1111
		local showPreview, webIDETourCompleted = config.showPreview, config.webIDETourCompleted -- 1140
		do -- 1144
			local changed -- 1144
			changed, showPreview = Checkbox(zh and "显示预览图" or "Show Preview", showPreview) -- 1144
			if changed then -- 1144
				config.showPreview = showPreview -- 1145
				updateEntries() -- 1146
				if not showPreview then -- 1147
					thread(function() -- 1148
						collectgarbage() -- 1149
						return Cache:removeUnused("Texture") -- 1150
					end) -- 1148
				end -- 1147
			end -- 1144
		end -- 1144
		if App.platform == "Android" or App.platform == "macOS" or App.platform == "Windows" then -- 1151
			local changed, webIDEEnabled = Checkbox(zh and "内嵌 Web IDE" or "Embedded Web IDE", App.webIDEEnabled) -- 1152
			if changed then -- 1152
				config.webIDEEnabled = webIDEEnabled -- 1153
				App.webIDEEnabled = webIDEEnabled -- 1154
			end -- 1152
		end -- 1151
		do -- 1155
			local themeColor = App.themeColor -- 1156
			local writablePath = config.writablePath -- 1157
			SeparatorText(zh and "工作目录" or "Workspace") -- 1158
			PushTextWrapPos(400, function() -- 1159
				return TextColored(themeColor, writablePath) -- 1160
			end) -- 1159
			if not isDesktop then -- 1161
				goto skipSetting -- 1161
			end -- 1161
			local popupName = tostring(zh and '工作目录错误' or 'Invalid Workspace Path') .. "##failedSetFolder" -- 1162
			if Button(zh and "改变目录" or "Set Folder") then -- 1163
				chooseWorkspace(function(result) -- 1164
					if result.code == "INVALID_WORKSPACE" then -- 1165
						failedSetFolder = true -- 1165
					end -- 1165
				end) -- 1164
			end -- 1163
			if failedSetFolder then -- 1166
				failedSetFolder = false -- 1167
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
		end -- 1155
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
	end -- 1109
end -- 1089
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
do -- 1318
	local gamepadInputWindowFlags = { -- 1319
		"NoDecoration", -- 1319
		"NoSavedSettings", -- 1319
		"NoMove", -- 1319
		"NoScrollbar", -- 1319
		"NoScrollWithMouse", -- 1319
		"NoFocusOnAppearing", -- 1319
		"NoBringToFrontOnFocus" -- 1319
	} -- 1319
	local initFooter = true -- 1328
	local gamepadInputFocused = false -- 1329
	footerWindow = threadLoop(function() -- 1330
		local Begin, BeginDisabled, BeginTooltip = ImGui.Begin, ImGui.BeginDisabled, ImGui.BeginTooltip -- 1331
		local Button, Checkbox, ImageButton = ImGui.Button, ImGui.Checkbox, ImGui.ImageButton -- 1332
		local IsItemHovered, PushStyleColor, PushStyleVar = ImGui.IsItemHovered, ImGui.PushStyleColor, ImGui.PushStyleVar -- 1333
		local PushTextWrapPos, SameLine, Separator = ImGui.PushTextWrapPos, ImGui.SameLine, ImGui.Separator -- 1334
		local SetNextWindowBgAlpha, SetNextWindowPos, SetNextWindowSize = ImGui.SetNextWindowBgAlpha, ImGui.SetNextWindowPos, ImGui.SetNextWindowSize -- 1335
		local SetWindowFocus, ShowConsole, ShowStats = ImGui.SetWindowFocus, ImGui.ShowConsole, ImGui.ShowStats -- 1336
		local Text, TextColored = ImGui.Text, ImGui.TextColored -- 1337
		if mobileMode then -- 1338
			return -- 1338
		end -- 1338
		local zh = useChinese -- 1339
		if HttpServer.wsConnectionCount > 0 then -- 1340
			return -- 1341
		end -- 1340
		if isInEntry and Keyboard:isKeyDown("Escape") then -- 1342
			if App.platform == "Emscripten" then -- 1343
				stop() -- 1345
			else -- 1347
				allClear() -- 1347
				App.devMode = false -- 1348
				App:shutdown() -- 1349
			end -- 1343
		end -- 1342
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
	end) -- 1330
end -- 1318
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
										local gameName, fileName, examples, tests, repo, bannerFile, bannerTex = game.entryName, game.fileName, game.examples, game.tests, game.repo, game.bannerFile, game.bannerTex -- 1681
										local displayName -- 1690
										if repo then -- 1690
											if zh then -- 1691
												displayName = repo.title.zh -- 1691
											else -- 1691
												displayName = repo.title.en -- 1691
											end -- 1691
										end -- 1690
										if displayName == nil then -- 1692
											displayName = gameName -- 1692
										end -- 1692
										if allEntries.match(displayName) or allEntries.importFocusedFile == fileName then -- 1693
											allEntries.anyEntryMatched = true -- 1694
											TextColored(themeColor, zh and "项目：" or "Project:") -- 1695
											SameLine() -- 1696
											if allEntries.importFocusedFile == fileName then -- 1697
												PushStyleColor("Text", themeColor, function() -- 1698
													return TextWrapped(displayName) -- 1698
												end) -- 1698
											else -- 1700
												TextWrapped(displayName) -- 1700
											end -- 1697
											if allEntries.importFocusedFile == fileName and allEntries.importReveal then -- 1701
												ImGui.SetScrollHereY(0.5) -- 1702
												allEntries.importReveal = false -- 1703
											end -- 1701
											if columns > 1 then -- 1704
												if bannerFile and bannerTex then -- 1705
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1706
													local displayWidth <const> = realViewWidth -- 1707
													texHeight = displayWidth * texHeight / texWidth -- 1708
													texWidth = displayWidth -- 1709
													Dummy(Vec2.zero) -- 1710
													SameLine() -- 1711
													Image(bannerFile, Vec2(texWidth + 10, texHeight)) -- 1712
												end -- 1705
											else -- 1714
												if bannerFile and bannerTex then -- 1714
													local texWidth, texHeight = bannerTex.width, bannerTex.height -- 1715
													local displayWidth = (fullWidth / 2 - paddingX) * 2 - 35 -- 1716
													local sizing = 0.8 -- 1717
													texHeight = displayWidth * sizing * texHeight / texWidth -- 1718
													texWidth = displayWidth * sizing -- 1719
													if texWidth > 500 then -- 1720
														sizing = 0.6 -- 1721
														texHeight = displayWidth * sizing * texHeight / texWidth -- 1722
														texWidth = displayWidth * sizing -- 1723
													end -- 1720
													local padding = displayWidth * (1 - sizing) / 2 - 10 -- 1724
													Dummy(Vec2(padding, 0)) -- 1725
													SameLine() -- 1726
													Image(bannerFile, Vec2(texWidth, texHeight)) -- 1727
												end -- 1714
											end -- 1704
											if game.needsBuild then -- 1728
												ImGui.TextDisabled(zh and "请先在 IDE 中编译项目" or "Build in the IDE first") -- 1729
											elseif Button(tostring(zh and "开始测试" or "Game Test") .. "##" .. tostring(fileName), Vec2(-1, 40)) then -- 1730
												enterDemoEntry(game) -- 1731
											end -- 1728
											if #tests == 0 and #examples == 0 then -- 1732
												allEntries.thinSep() -- 1733
											end -- 1732
											NextColumn() -- 1734
										end -- 1693
										local showSep = false -- 1735
										if #examples > 0 then -- 1736
											local showExample = false -- 1737
											for _index_1 = 1, #examples do -- 1738
												local _des_0 = examples[_index_1] -- 1738
												local entryName = _des_0.entryName -- 1738
												if allEntries.match(entryName) then -- 1739
													showExample = true -- 1739
													break -- 1739
												end -- 1739
											end -- 1738
											if showExample then -- 1740
												showSep = true -- 1741
												Columns(1, false) -- 1742
												TextColored(themeColor, zh and "示例：" or "Example:") -- 1743
												SameLine() -- 1744
												local opened -- 1745
												if (filterText ~= nil) then -- 1745
													opened = showExample -- 1745
												else -- 1745
													opened = false -- 1745
												end -- 1745
												if game.exampleOpen == nil then -- 1746
													game.exampleOpen = opened -- 1746
												end -- 1746
												SetNextItemOpen(game.exampleOpen) -- 1747
												TreeNode(tostring(gameName) .. "##example-" .. tostring(fileName), function() -- 1748
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1749
														Columns(maxColumns, false) -- 1750
														for _index_1 = 1, #examples do -- 1751
															local example = examples[_index_1] -- 1751
															local entryName = example.entryName -- 1752
															if not allEntries.match(entryName) then -- 1753
																goto _continue_0 -- 1753
															end -- 1753
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " example", function() -- 1754
																if Button(entryName, Vec2(-1, 40)) then -- 1755
																	enterDemoEntry(example) -- 1756
																end -- 1755
																return NextColumn() -- 1757
															end) -- 1754
															opened = true -- 1758
															::_continue_0:: -- 1752
														end -- 1751
													end) -- 1749
												end) -- 1748
												game.exampleOpen = opened -- 1759
											end -- 1740
										end -- 1736
										if #tests > 0 then -- 1760
											local showTest = false -- 1761
											for _index_1 = 1, #tests do -- 1762
												local _des_0 = tests[_index_1] -- 1762
												local entryName = _des_0.entryName -- 1762
												if allEntries.match(entryName) then -- 1763
													showTest = true -- 1763
													break -- 1763
												end -- 1763
											end -- 1762
											if showTest then -- 1764
												showSep = true -- 1765
												Columns(1, false) -- 1766
												TextColored(themeColor, zh and "测试：" or "Test:") -- 1767
												SameLine() -- 1768
												local opened -- 1769
												if (filterText ~= nil) then -- 1769
													opened = showTest -- 1769
												else -- 1769
													opened = false -- 1769
												end -- 1769
												if game.testOpen == nil then -- 1770
													game.testOpen = opened -- 1770
												end -- 1770
												SetNextItemOpen(game.testOpen) -- 1771
												TreeNode(tostring(gameName) .. "##test-" .. tostring(fileName), function() -- 1772
													return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1773
														Columns(maxColumns, false) -- 1774
														for _index_1 = 1, #tests do -- 1775
															local test = tests[_index_1] -- 1775
															local entryName = test.entryName -- 1776
															if not allEntries.match(entryName) then -- 1777
																goto _continue_0 -- 1777
															end -- 1777
															PushID(tostring(gameName) .. " " .. tostring(entryName) .. " test", function() -- 1778
																if Button(entryName, Vec2(-1, 40)) then -- 1779
																	enterDemoEntry(test) -- 1780
																end -- 1779
																return NextColumn() -- 1781
															end) -- 1778
															opened = true -- 1782
															::_continue_0:: -- 1776
														end -- 1775
													end) -- 1773
												end) -- 1772
												game.testOpen = opened -- 1783
											end -- 1764
										end -- 1760
										if showSep then -- 1784
											Columns(1, false) -- 1785
											allEntries.thinSep() -- 1786
											Columns(columns, false) -- 1787
										end -- 1784
									end -- 1680
								end -- 1676
								if #doraTools > 0 then -- 1788
									local showTool = false -- 1789
									for _index_0 = 1, #doraTools do -- 1790
										local _des_0 = doraTools[_index_0] -- 1790
										local entryName, repo = _des_0.entryName, _des_0.repo -- 1790
										local displayName -- 1791
										if repo then -- 1791
											if zh then -- 1792
												displayName = repo.title.zh -- 1792
											else -- 1792
												displayName = repo.title.en -- 1792
											end -- 1792
										end -- 1791
										if displayName == nil then -- 1793
											displayName = entryName -- 1793
										end -- 1793
										if allEntries.match(displayName) then -- 1794
											showTool = true -- 1794
											break -- 1794
										end -- 1794
									end -- 1790
									if not showTool then -- 1795
										goto endEntry -- 1795
									end -- 1795
									Columns(1, false) -- 1796
									TextColored(themeColor, "Dora SSR:") -- 1797
									SameLine() -- 1798
									Text(zh and "开发支持" or "Development Support") -- 1799
									Separator() -- 1800
									if #doraTools > 0 then -- 1801
										local opened -- 1802
										if (filterText ~= nil) then -- 1802
											opened = showTool -- 1802
										else -- 1802
											opened = false -- 1802
										end -- 1802
										SetNextItemOpen(toolOpen) -- 1803
										TreeNode(zh and "引擎工具" or "Engine Tools", function() -- 1804
											return PushStyleVar("ItemSpacing", Vec2(20, 10), function() -- 1805
												Columns(maxColumns, false) -- 1806
												for _index_0 = 1, #doraTools do -- 1807
													local tool = doraTools[_index_0] -- 1807
													local entryName, repo = tool.entryName, tool.repo -- 1808
													local displayName -- 1809
													if repo then -- 1809
														if zh then -- 1810
															displayName = repo.title.zh -- 1810
														else -- 1810
															displayName = repo.title.en -- 1810
														end -- 1810
													end -- 1809
													if displayName == nil then -- 1811
														displayName = entryName -- 1811
													end -- 1811
													if not allEntries.match(displayName) then -- 1812
														goto _continue_0 -- 1812
													end -- 1812
													if Button(displayName, Vec2(-1, 40)) then -- 1813
														enterDemoEntry(tool) -- 1814
													end -- 1813
													NextColumn() -- 1815
													::_continue_0:: -- 1808
												end -- 1807
												Columns(1, false) -- 1816
												opened = true -- 1817
											end) -- 1805
										end) -- 1804
										toolOpen = opened -- 1818
									end -- 1801
								end -- 1788
								::endEntry:: -- 1819
								if not allEntries.anyEntryMatched then -- 1820
									SetNextWindowBgAlpha(0) -- 1821
									SetNextWindowPos(Vec2(fullWidth / 2, height / 2), "Always", Vec2(0.5, 0.5)) -- 1822
									Begin("Entries Not Found", displayWindowFlags, function() -- 1823
										Separator() -- 1824
										TextColored(themeColor, zh and "多萝：" or "Dora:") -- 1825
										TextColored(descColor, zh and '别担心，改变一些咒语，我们会找到新的冒险～' or 'Don\'t worry, more magic words and we\'ll find a new adventure!') -- 1826
										return Separator() -- 1827
									end) -- 1823
								end -- 1820
								Columns(1, false) -- 1828
								Dummy(Vec2(100, 80)) -- 1829
								return ScrollWhenDraggingOnVoid() -- 1830
							end) -- 1669
						end) -- 1668
					end) -- 1667
				end) -- 1666
			end) -- 1665
		end -- 1664
	end) -- 1558
end -- 1545
if not (App.platform == "Emscripten") then -- 1835
	local sceneModuleCache = moduleCache -- 1836
	moduleCache = { } -- 1837
	webStatus = oldRequire("Script.Dev.WebServer") -- 1838
	moduleCache = sceneModuleCache -- 1839
	if (App.platform == "Windows" or App.platform == "macOS") and App.webIDEEnabled then -- 1840
		thread(function() -- 1841
			wait(function() -- 1842
				return webStatus.url ~= nil or not App.webIDEEnabled -- 1842
			end) -- 1842
			if App.webIDEEnabled then -- 1843
				return emit("AppWebView", "/ide/show", true) -- 1843
			end -- 1843
		end) -- 1841
	end -- 1840
end -- 1835
local _anon_func_10 = function(saved) -- 1866
	local _val_0 = saved.kind -- 1866
	return "local" == _val_0 or "discover" == _val_0 -- 1866
end -- 1866
local _anon_func_11 = function(saved) -- 1870
	local _val_0 = saved.activeTab -- 1870
	return "local" == _val_0 or "discover" == _val_0 -- 1870
end -- 1870
local _anon_func_12 = function(webStatus) -- 2035
	if webStatus ~= nil then -- 2035
		return webStatus.url -- 2035
	end -- 2035
	return nil -- 2035
end -- 2035
startMobileUI = function() -- 1845
	local mobileFeed = oldRequire("Script.Dev.Mobile.Feed") -- 1846
	local mobileCatalog = oldRequire("Script.Dev.Mobile.MobileCatalog") -- 1847
	local projectCreate = oldRequire("Script.Dev.Mobile.ProjectCreate") -- 1848
	local getMobileFeedResources -- 1849
	do -- 1849
		local _obj_0 = require("Script.Tools.ResourceDownloader.Catalog") -- 1849
		getMobileFeedResources = _obj_0.getMobileFeedResources -- 1849
	end -- 1849
	local loadCachedCatalog -- 1850
	do -- 1850
		local _obj_0 = require("Script.Tools.ResourceDownloader.CatalogSync") -- 1850
		loadCachedCatalog = _obj_0.loadCachedCatalog -- 1850
	end -- 1850
	local getResourceInstallPath, getInstalledCatalogResource -- 1851
	do -- 1851
		local _obj_0 = require("Script.Tools.ResourceDownloader.GitInstaller") -- 1851
		getResourceInstallPath, getInstalledCatalogResource = _obj_0.getResourceInstallPath, _obj_0.getInstalledCatalogResource -- 1851
	end -- 1851
	local lifecycle = oldRequire("Script.Dev.Mobile.Lifecycle") -- 1852
	local playOverlay = oldRequire("Script.Dev.Mobile.PlayOverlay") -- 1853
	local feedOptions = nil -- 1854
	local mobileLaunchErrors = { } -- 1855
	local withMobileLaunchErrors -- 1856
	withMobileLaunchErrors = function(items) -- 1856
		for _index_0 = 1, #items do -- 1857
			local item = items[_index_0] -- 1857
			item.launchError = mobileLaunchErrors[item.id] -- 1858
		end -- 1857
		return items -- 1859
	end -- 1856
	local rememberedMobileFeedData = config.mobileFeedCurrentCard -- 1860
	local loadRememberedMobileFeedState -- 1861
	loadRememberedMobileFeedState = function() -- 1861
		local raw = rememberedMobileFeedData -- 1862
		if not (type(raw) == "string" and raw ~= "") then -- 1863
			return -- 1863
		end -- 1863
		local ok, saved = pcall(json.decode, raw) -- 1864
		if not (ok and type(saved) == "table") then -- 1865
			return -- 1865
		end -- 1865
		if type(saved.id) == "string" and _anon_func_10(saved) then -- 1866
			local state = { -- 1867
				activeTab = saved.kind -- 1867
			} -- 1867
			state[saved.kind] = saved -- 1868
			return state -- 1869
		end -- 1866
		local state = { -- 1870
			activeTab = _anon_func_11(saved) and saved.activeTab or "local" -- 1870
		} -- 1870
		local _list_0 = { -- 1871
			"local", -- 1871
			"discover" -- 1871
		} -- 1871
		for _index_0 = 1, #_list_0 do -- 1871
			local kind = _list_0[_index_0] -- 1871
			local entry = saved[kind] -- 1872
			if type(entry) == "table" and type(entry.id) == "string" and entry.kind == kind then -- 1873
				state[kind] = entry -- 1873
			end -- 1873
		end -- 1871
		return state -- 1874
	end -- 1861
	local rememberedMobileFeedState = loadRememberedMobileFeedState() or { -- 1875
		activeTab = "local" -- 1875
	} -- 1875
	local rememberMobileFeedEntry -- 1876
	rememberMobileFeedEntry = function(entry) -- 1876
		rememberedMobileFeedState.activeTab = entry.kind -- 1877
		rememberedMobileFeedState[entry.kind] = { -- 1879
			id = entry.id, -- 1879
			kind = entry.kind, -- 1880
			workDir = entry.workDir, -- 1881
			fileName = entry.fileName -- 1882
		} -- 1878
		rememberedMobileFeedData = json.encode(rememberedMobileFeedState) -- 1884
		rawset(config, getmetatable(config).mobileFeedCurrentCard, rememberedMobileFeedData) -- 1885
		return DB:exec("insert or replace into Config(name, value_num, value_str, value_bool) values('mobileFeedCurrentCard', NULL, ?, NULL)", { -- 1886
			rememberedMobileFeedData -- 1886
		}) -- 1886
	end -- 1876
	local restartMobileFeed -- 1887
	restartMobileFeed = function(entry) -- 1887
		if feedHost then -- 1888
			feedHost:removeFromParent(true) -- 1888
		end -- 1888
		feedOptions.initialEntry = entry or rememberedMobileFeedState[rememberedMobileFeedState.activeTab] -- 1889
		local initialEntries = { } -- 1890
		initialEntries["local"] = rememberedMobileFeedState["local"] -- 1891
		initialEntries["discover"] = rememberedMobileFeedState["discover"] -- 1892
		feedOptions.initialEntries = initialEntries -- 1893
		feedHost = trackMobileHost(mobileFeed.startMobileFeed(feedOptions)) -- 1894
	end -- 1887
	local startMobilePlay -- 1895
	startMobilePlay = function(entry, resumeRemix) -- 1895
		if resumeRemix == nil then -- 1895
			resumeRemix = false -- 1895
		end -- 1895
		if HttpServer.wsConnectionCount > 0 then -- 1896
			return -- 1896
		end -- 1896
		if entry.needsBuild and not Content:exist(entry.fileName .. ".lua") then -- 1897
			mobileLaunchErrors[entry.id] = useChinese and "请先编译项目入口，再试玩。" or "Build the project entry before playing." -- 1898
			if resumeRemix and remixHost and remixHost.parent then -- 1899
				remixHost.visible = true -- 1900
				remixHost:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1901
			else -- 1903
				restartMobileFeed(entry) -- 1903
			end -- 1899
			return -- 1904
		end -- 1897
		local originFeed = feedHost -- 1905
		local originRemix = resumeRemix and remixHost or nil -- 1906
		if originRemix then -- 1907
			originRemix.visible = false -- 1908
		else -- 1910
			if remixHost then -- 1910
				remixHost:removeFromParent(true) -- 1910
			end -- 1910
			remixHost = nil -- 1911
		end -- 1907
		mobileLaunchErrors[entry.id] = nil -- 1912
		entry.launchError = nil -- 1913
		local playActive = true -- 1914
		local playHost = nil -- 1915
		local restoreMobileFeed -- 1916
		restoreMobileFeed = function() -- 1916
			if not playActive then -- 1917
				return -- 1917
			end -- 1917
			playActive = false -- 1918
			if playHost and playHost.parent then -- 1920
				playHost:removeFromParent(true) -- 1920
			end -- 1920
			playHost = nil -- 1921
			allClear() -- 1922
			isInEntry = true -- 1923
			currentEntry = nil -- 1924
			if originRemix and originRemix.parent and mobileMode then -- 1925
				originRemix.visible = true -- 1926
				return originRemix:emit("ResumePreview", mobileLaunchErrors[entry.id]) -- 1927
			else -- 1929
				return restartMobileFeed(entry) -- 1929
			end -- 1925
		end -- 1916
		playHost = trackMobileHost(playOverlay.startMobilePlayOverlay({ -- 1931
			onExit = function() -- 1931
				return restoreMobileFeed() -- 1931
			end, -- 1931
			onRuntimeError = function() -- 1932
				mobileLaunchErrors[entry.id] = useChinese and "作品运行异常，请修改后重试。" or "The game stopped after a runtime error. Fix it and try again." -- 1933
				return restoreMobileFeed() -- 1934
			end -- 1932
		})) -- 1930
		return thread(function() -- 1936
			local success, err = enterEntryAsync(lifecycle.resolveMobileLaunchEntry(entry)) -- 1940
			if not playActive then -- 1941
				return -- 1941
			end -- 1941
			if success then -- 1942
				if originFeed and originFeed.parent then -- 1943
					originFeed.visible = false -- 1943
				end -- 1943
				return -- 1944
			end -- 1942
			mobileLaunchErrors[entry.id] = useChinese and "作品启动失败，请修改后重试。" or "The game failed to start. Fix it and try again." -- 1945
			return restoreMobileFeed() -- 1946
		end) -- 1936
	end -- 1895
	feedOptions = { -- 1948
		takeReceivedFile = function() -- 1948
			if allEntries.pendingPackagePath then -- 1949
				local path = allEntries.pendingPackagePath -- 1950
				allEntries.pendingPackagePath = nil -- 1951
				return path -- 1952
			end -- 1949
			return App:takeReceivedFile() -- 1953
		end, -- 1948
		onSwitchMode = function() -- 1954
			if HttpServer.wsConnectionCount == 0 then -- 1954
				allEntries.mobileControl.pendingUIMode = false -- 1954
			end -- 1954
		end, -- 1954
		onCurrentEntryChanged = rememberMobileFeedEntry, -- 1955
		getLocalEntries = function(importedProjectPath) -- 1956
			local dirtyProjectPath = importedProjectPath or feedOptions.dirtyProjectPath -- 1957
			feedOptions.dirtyProjectPath = nil -- 1958
			local items = withMobileLaunchErrors(getMobileFeedEntries(false, dirtyProjectPath)) -- 1959
			local cached = loadCachedCatalog() -- 1960
			if cached.success and cached.snapshot then -- 1961
				for _index_0 = 1, #items do -- 1962
					local entry = items[_index_0] -- 1962
					local resource = getInstalledCatalogResource(entry.workDir, cached.snapshot.catalog.resources) -- 1963
					if resource then -- 1964
						entry.resource = resource -- 1965
						entry.catalogCommit = cached.snapshot.commit -- 1966
					end -- 1964
				end -- 1962
			end -- 1961
			return items -- 1967
		end, -- 1956
		syncDiscover = function(onProgress, onDone, force) -- 1968
			return mobileCatalog.syncMobileCatalog(onProgress, onDone, nil, force) -- 1968
		end, -- 1968
		getDiscoverEntries = function() -- 1969
			local cached = loadCachedCatalog() -- 1970
			if not (cached.success and cached.snapshot) then -- 1971
				return { } -- 1971
			end -- 1971
			local items = { } -- 1972
			local _list_0 = getMobileFeedResources(cached.snapshot.catalog.resources) -- 1973
			for _index_0 = 1, #_list_0 do -- 1973
				local resource = _list_0[_index_0] -- 1973
				local installed = lifecycle.isMobileResourceReady(resource) -- 1974
				local installPath = getResourceInstallPath(resource.id) -- 1975
				items[#items + 1] = { -- 1977
					id = resource.id, -- 1977
					title = resource.title[useChinese and "zh-Hans" or "en"], -- 1978
					description = resource.description[useChinese and "zh-Hans" or "en"], -- 1979
					kind = "discover", -- 1980
					bannerFile = resource.bannerPath, -- 1981
					webPlayUrl = not (resource.runnable and #resource.entrypoints > 0) and resource.playUrl or nil, -- 1982
					sourceUrl = resource.versions[1].sources[1].url, -- 1983
					workDir = installed and installPath or nil, -- 1984
					fileName = installed and Path(installPath, Path:replaceExt(resource.entrypoints[1].path, "")) or nil, -- 1985
					installed = installed, -- 1986
					resource = resource, -- 1987
					catalogCommit = cached.snapshot.commit, -- 1988
					launchError = mobileLaunchErrors[resource.id] -- 1989
				} -- 1976
			end -- 1973
			return items -- 1991
		end, -- 1969
		prepare = function(entry, repairIncomplete, onProgress, onDone, isCanceled) -- 1992
			return lifecycle.prepareMobileResource(entry.resource, entry.catalogCommit, onProgress, (function(result) -- 1993
				return onDone(result.success, result.entry, result.message, result.repairable) -- 1994
			end), repairIncomplete, isCanceled) -- 1993
		end, -- 1992
		sync = function(entry, force, onProgress, onDone, isCanceled) -- 1996
			return lifecycle.syncMobileResource(entry.resource.id, force, onProgress, (function(result) -- 1997
				return onDone(result.success, result.entry, result.message, result.forceable) -- 1998
			end), isCanceled) -- 1997
		end, -- 1996
		createProject = function(name, language) -- 2000
			local result = projectCreate.createMobileProject(name, language) -- 2001
			if not result.success then -- 2002
				return result -- 2002
			end -- 2002
			local _list_0 = getMobileFeedEntries(false, result.workDir) -- 2003
			for _index_0 = 1, #_list_0 do -- 2003
				local entry = _list_0[_index_0] -- 2003
				if entry.workDir == result.workDir then -- 2004
					return { -- 2005
						success = true, -- 2005
						entry = entry -- 2005
					} -- 2005
				end -- 2004
			end -- 2003
			return { -- 2006
				success = false, -- 2006
				error = "created-project-not-found" -- 2006
			} -- 2006
		end, -- 2000
		onPlay = function(entry) -- 2007
			return startMobilePlay(entry) -- 2007
		end, -- 2007
		onRemix = function(entry, createProject) -- 2008
			if HttpServer.wsConnectionCount > 0 then -- 2009
				return -- 2009
			end -- 2009
			local remix = oldRequire("Script.Dev.Mobile.Remix") -- 2010
			local originFeed = feedHost -- 2011
			feedHost.visible = false -- 2012
			remixHost = trackMobileHost(remix.startMobileRemix({ -- 2014
				entry = entry, -- 2014
				createProject = createProject, -- 2015
				onProjectChanged = function(current) -- 2016
					feedOptions.dirtyProjectPath = current.workDir -- 2016
				end, -- 2016
				onBack = function() -- 2017
					if mobileMode and feedHost == originFeed and originFeed.parent then -- 2018
						if entry.workDir then -- 2019
							originFeed:emit("RestoreFeedEntry", entry) -- 2019
						end -- 2019
						originFeed.visible = true -- 2020
					end -- 2018
				end, -- 2017
				onPlay = function(current) -- 2021
					return startMobilePlay(current, true) -- 2021
				end -- 2021
			})) -- 2013
		end -- 2008
	} -- 1947
	if not (App.platform == "Emscripten") then -- 2024
		feedOptions.onOpenWebIDE = function() -- 2025
			if HttpServer.wsConnectionCount > 0 then -- 2026
				return -- 2026
			end -- 2026
			local panel = oldRequire("Script.Dev.Mobile.WebIDEPanel") -- 2027
			return trackMobileHost(panel.startMobileWebIDE({ -- 2029
				getState = function() -- 2029
					local code = getAuthCode() -- 2030
					local now = os.time() -- 2031
					local pending = AuthSession.getPending() -- 2032
					if pending and now >= pending.expiresAt then -- 2033
						pending = nil -- 2033
					end -- 2033
					return { -- 2035
						url = _anon_func_12(webStatus), -- 2035
						pin = code, -- 2036
						expiresIn = math.max(0, authCodeExpiresAt - now), -- 2037
						pending = pending -- 2038
					} -- 2034
				end, -- 2029
				approve = AuthSession.approvePending -- 2040
			})) -- 2028
		end -- 2025
	end -- 2024
	return restartMobileFeed() -- 2042
end -- 1845
if mobileMode then -- 2044
	applyUIMode(true) -- 2044
end -- 2044
return _module_0 -- 1
