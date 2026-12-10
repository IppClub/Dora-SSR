-- [yue]: Script/Dev/WebServer.yue
local _module_0 = nil -- 1
local _ENV = Dora -- 9
local HttpServer <const> = HttpServer -- 10
local Path <const> = Path -- 10
local Content <const> = Content -- 10
local table <const> = table -- 10
local string <const> = string -- 10
local math <const> = math -- 10
local require <const> = require -- 10
local os <const> = os -- 10
local type <const> = type -- 10
local tostring <const> = tostring -- 10
local App <const> = App -- 10
local pairs <const> = pairs -- 10
local Git <const> = Git -- 10
local DB <const> = DB -- 10
local tonumber <const> = tonumber -- 10
local json <const> = json -- 10
local pcall <const> = pcall -- 10
local wait <const> = wait -- 10
local yue <const> = yue -- 10
local load <const> = load -- 10
local teal <const> = teal -- 10
local setmetatable <const> = setmetatable -- 10
local xml <const> = xml -- 10
local ipairs <const> = ipairs -- 10
local thread <const> = thread -- 10
local sleep <const> = sleep -- 10
local emit <const> = emit -- 10
local Wasm <const> = Wasm -- 10
local package <const> = package -- 10
local print <const> = print -- 10
local _compilerRuntimeModules <const> = _compilerRuntimeModules -- 10
local _loveCompilerModules <const> = _loveCompilerModules -- 10
local Node <const> = Node -- 10
local Director <const> = Director -- 10
local next <const> = next -- 10
local Log <const> = Log -- 10
local yarncompile <const> = yarncompile -- 10
local once <const> = once -- 10
local error <const> = error -- 10
HttpServer:stop() -- 12
HttpServer.wwwPath = Path(Content.appPath, ".www") -- 14
HttpServer.authToken = "" -- 16
local authFailedCount = 0 -- 18
local authLockedUntil = 0.0 -- 19
local PendingTTL = 60 -- 21
local _anon_func_0 = function() -- 23
	local _accum_0 = { } -- 23
	local _len_0 = 1 -- 23
	for _ = 1, 4 do -- 23
		_accum_0[_len_0] = string.format("%08x", math.random(0, 0x7fffffff)) -- 24
		_len_0 = _len_0 + 1 -- 24
	end -- 23
	return _accum_0 -- 23
end -- 23
local genAuthToken -- 23
genAuthToken = function() -- 23
	return table.concat(_anon_func_0()) -- 23
end -- 23
local _anon_func_1 = function() -- 26
	local _accum_0 = { } -- 26
	local _len_0 = 1 -- 26
	for _ = 1, 2 do -- 26
		_accum_0[_len_0] = string.format("%08x", math.random(0, 0x7fffffff)) -- 27
		_len_0 = _len_0 + 1 -- 27
	end -- 26
	return _accum_0 -- 26
end -- 26
local genSessionId -- 26
genSessionId = function() -- 26
	return table.concat(_anon_func_1()) -- 26
end -- 26
local genConfirmCode -- 29
genConfirmCode = function() -- 29
	return string.format("%04d", math.random(0, 9999)) -- 29
end -- 29
HttpServer:post("/auth", function(req) -- 31
	local Entry = require("Script.Dev.Entry") -- 32
	local AuthSession = Entry.AuthSession -- 33
	local authCode = Entry.getAuthCode() -- 34
	local now = os.time() -- 35
	if now < authLockedUntil then -- 36
		return { -- 37
			success = false, -- 37
			message = "locked", -- 37
			retryAfter = authLockedUntil - now -- 37
		} -- 37
	end -- 36
	local code = nil -- 38
	do -- 40
		local _type_0 = type(req) -- 40
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 40
		if _tab_0 then -- 40
			do -- 40
				local _obj_0 = req.body -- 40
				local _type_1 = type(_obj_0) -- 40
				if "table" == _type_1 or "userdata" == _type_1 then -- 40
					code = _obj_0.code -- 40
				end -- 40
			end -- 40
			if code ~= nil then -- 40
				code = code -- 41
			end -- 40
		end -- 39
	end -- 39
	if code and tostring(code) == authCode then -- 42
		authFailedCount = 0 -- 43
		Entry.invalidateAuthCode() -- 44
		do -- 45
			local pending = AuthSession.getPending() -- 45
			if pending then -- 45
				if now < pending.expiresAt and not pending.approved then -- 46
					return { -- 47
						success = true, -- 47
						pending = true, -- 47
						sessionId = pending.sessionId, -- 47
						confirmCode = pending.confirmCode, -- 47
						expiresIn = pending.expiresAt - now -- 47
					} -- 47
				end -- 46
			end -- 45
		end -- 45
		local sessionId = genSessionId() -- 48
		local confirmCode = genConfirmCode() -- 49
		AuthSession.beginPending(sessionId, confirmCode, now + PendingTTL, PendingTTL) -- 50
		return { -- 51
			success = true, -- 51
			pending = true, -- 51
			sessionId = sessionId, -- 51
			confirmCode = confirmCode, -- 51
			expiresIn = PendingTTL -- 51
		} -- 51
	else -- 53
		authFailedCount = authFailedCount + 1 -- 53
		if authFailedCount >= 3 then -- 54
			authFailedCount = 0 -- 55
			authLockedUntil = now + 30 -- 56
			return { -- 57
				success = false, -- 57
				message = "locked", -- 57
				retryAfter = 30 -- 57
			} -- 57
		end -- 54
		return { -- 58
			success = false, -- 58
			message = "invalid code" -- 58
		} -- 58
	end -- 42
end) -- 31
HttpServer:post("/auth/confirm", function(req) -- 60
	local now = os.time() -- 61
	local sessionId = nil -- 62
	do -- 64
		local _type_0 = type(req) -- 64
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 64
		if _tab_0 then -- 64
			do -- 64
				local _obj_0 = req.body -- 64
				local _type_1 = type(_obj_0) -- 64
				if "table" == _type_1 or "userdata" == _type_1 then -- 64
					sessionId = _obj_0.sessionId -- 64
				end -- 64
			end -- 64
			if sessionId ~= nil then -- 64
				sessionId = sessionId -- 65
			end -- 64
		end -- 63
	end -- 63
	if not sessionId then -- 66
		return { -- 67
			success = false, -- 67
			message = "invalid session" -- 67
		} -- 67
	end -- 66
	local Entry = require("Script.Dev.Entry") -- 68
	local AuthSession = Entry.AuthSession -- 69
	do -- 70
		local pending = AuthSession.getPending() -- 70
		if pending then -- 70
			if pending.sessionId ~= sessionId then -- 71
				return { -- 72
					success = false, -- 72
					message = "invalid session" -- 72
				} -- 72
			end -- 71
			if now >= pending.expiresAt then -- 73
				AuthSession.clearPending() -- 74
				return { -- 75
					success = false, -- 75
					message = "expired" -- 75
				} -- 75
			end -- 73
			if pending.approved then -- 76
				local secret = genAuthToken() -- 77
				HttpServer.authToken = tostring(sessionId) .. ":" .. tostring(secret) -- 78
				AuthSession.setSession(sessionId, secret) -- 79
				AuthSession.clearPending() -- 80
				return { -- 81
					success = true, -- 81
					sessionId = sessionId, -- 81
					sessionSecret = secret -- 81
				} -- 81
			end -- 76
			return { -- 82
				success = false, -- 82
				message = "pending", -- 82
				retryAfter = 2 -- 82
			} -- 82
		end -- 70
	end -- 70
	return { -- 83
		success = false, -- 83
		message = "invalid session" -- 83
	} -- 83
end) -- 60
local LintYueGlobals, CheckTIC80Code, GetProjectSearchPaths, GetProjectScriptRoot -- 85
do -- 85
	local _obj_0 = require("Utils") -- 85
	LintYueGlobals, CheckTIC80Code, GetProjectSearchPaths, GetProjectScriptRoot = _obj_0.LintYueGlobals, _obj_0.CheckTIC80Code, _obj_0.GetProjectSearchPaths, _obj_0.GetProjectScriptRoot -- 85
end -- 85
local getProjectDirFromFile -- 87
getProjectDirFromFile = function(file) -- 87
	local writablePath, assetPath = Content.writablePath, Content.assetPath -- 88
	local parent, current -- 89
	if (".." ~= Path:getRelative(file, writablePath):sub(1, 2)) and writablePath == file:sub(1, #writablePath) then -- 89
		parent, current = writablePath, Path:getRelative(file, writablePath) -- 90
	elseif (".." ~= Path:getRelative(file, assetPath):sub(1, 2)) and assetPath == file:sub(1, #assetPath) then -- 91
		local dir = Path(assetPath, "Script") -- 92
		parent, current = dir, Path:getRelative(file, dir) -- 93
	else -- 95
		parent, current = nil, nil -- 95
	end -- 89
	if not current then -- 96
		return nil -- 96
	end -- 96
	repeat -- 97
		current = Path:getPath(current) -- 98
		if current == "" then -- 99
			break -- 99
		end -- 99
		local _list_0 = Content:getFiles(Path(parent, current)) -- 100
		for _index_0 = 1, #_list_0 do -- 100
			local f = _list_0[_index_0] -- 100
			if Path:getName(f):lower() == "init" then -- 101
				return Path(parent, current, Path:getPath(f)) -- 102
			end -- 101
		end -- 100
	until false -- 97
	return nil -- 104
end -- 87
local relativeToRoot -- 106
relativeToRoot = function(file, root) -- 106
	if not (file and file ~= "" and root and root ~= "") then -- 107
		return nil -- 107
	end -- 107
	local relative = Path:getRelative(file, root) -- 108
	if relative == "" or relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 109
		return nil -- 109
	end -- 109
	if relative == "." then -- 110
		return "" -- 110
	end -- 110
	return relative -- 111
end -- 106
local isIDEWebViewProfilePath -- 113
isIDEWebViewProfilePath = function(path, includeParent) -- 113
	if includeParent == nil then -- 113
		includeParent = false -- 113
	end -- 113
	if not (App.platform == "Windows" and type(path) == "string" and path ~= "") then -- 114
		return false -- 114
	end -- 114
	local profile = Path(Content.appPath, ".ide-webview2") -- 115
	if not Content:isAbsolutePath(path) then -- 116
		path = Content:getFullPath(path) -- 116
	end -- 116
	local normalizedPath = Path(path, ""):lower() -- 117
	local normalizedProfile = profile:lower() -- 118
	if relativeToRoot(normalizedPath, normalizedProfile) ~= nil then -- 119
		return true -- 119
	end -- 119
	return includeParent and relativeToRoot(normalizedProfile, normalizedPath) ~= nil and Content:isdir(profile) -- 120
end -- 113
local getProjectSourceRoot -- 122
getProjectSourceRoot = function(projectRoot) -- 122
	if not (projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot)) then -- 123
		return nil -- 123
	end -- 123
	return projectRoot -- 124
end -- 122
local isProjectRootDir -- 126
isProjectRootDir = function(dir) -- 126
	if not (dir and dir ~= "" and Content:exist(dir) and Content:isdir(dir)) then -- 127
		return false -- 127
	end -- 127
	local _list_0 = Content:getFiles(dir) -- 128
	for _index_0 = 1, #_list_0 do -- 128
		local f = _list_0[_index_0] -- 128
		if Path:getName(f):lower() == "init" then -- 129
			return true -- 130
		end -- 129
	end -- 128
	return false -- 131
end -- 126
local getProjectRootFromPath -- 133
getProjectRootFromPath = function(target, isDir) -- 133
	if isDir == nil then -- 133
		isDir = false -- 133
	end -- 133
	if not (target and target ~= "" and Content:isAbsolutePath(target)) then -- 134
		return nil, "invalid path" -- 134
	end -- 134
	if isDir then -- 135
		if target == Content.writablePath or isProjectRootDir(target) then -- 136
			return target -- 136
		end -- 136
		return getProjectDirFromFile(Path(target, "__dora_project_root_search__.lua"), "current directory does not belong to any project") -- 137
	end -- 135
	return getProjectDirFromFile(target, "current file does not belong to any project") -- 138
end -- 133
local invalidArguments = { -- 140
	success = false, -- 140
	message = "invalid arguments" -- 140
} -- 140
local nativeExportFormats, nativeExportInfo -- 141
HttpServer:post("/agent/project-root", function(req) -- 142
	do -- 143
		local _type_0 = type(req) -- 143
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 143
		if _tab_0 then -- 143
			local path -- 143
			do -- 143
				local _obj_0 = req.body -- 143
				local _type_1 = type(_obj_0) -- 143
				if "table" == _type_1 or "userdata" == _type_1 then -- 143
					path = _obj_0.path -- 143
				end -- 143
			end -- 143
			local isDir -- 143
			do -- 143
				local _obj_0 = req.body -- 143
				local _type_1 = type(_obj_0) -- 143
				if "table" == _type_1 or "userdata" == _type_1 then -- 143
					isDir = _obj_0.isDir -- 143
				end -- 143
			end -- 143
			if path ~= nil and isDir ~= nil then -- 143
				local projectRoot, err = getProjectRootFromPath(path, isDir) -- 144
				if projectRoot then -- 144
					return nativeExportInfo(projectRoot) -- 145
				else -- 147
					return { -- 147
						success = true, -- 147
						found = false, -- 147
						message = err -- 147
					} -- 147
				end -- 144
			end -- 143
		end -- 143
	end -- 143
	return invalidArguments -- 142
end) -- 142
local AgentHost = require("Script.Dev.AgentHost") -- 149
local AgentTools = AgentHost.proxy("Agent.Tools") -- 150
local AgentSession = AgentHost.proxy("Agent.Session") -- 151
local AgentStorage = AgentHost.proxy("Agent.Storage.Database") -- 152
local AgentLocalAgent = AgentHost.proxy("Agent.Runtime.LocalAgent") -- 153
local AgentVisionAssets = AgentHost.proxy("Agent.Tool.VisionAssets") -- 154
HttpServer:post("/agent/runtime/status", function() -- 156
	return AgentHost.status() -- 156
end) -- 156
HttpServer:post("/agent/runtime/reload", function() -- 157
	return AgentHost.reload() -- 157
end) -- 157
HttpServer:post("/agent/runtime/automatic", function(req) -- 158
	do -- 159
		local _type_0 = type(req) -- 159
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 159
		if _tab_0 then -- 159
			local enabled -- 159
			do -- 159
				local _obj_0 = req.body -- 159
				local _type_1 = type(_obj_0) -- 159
				if "table" == _type_1 or "userdata" == _type_1 then -- 159
					enabled = _obj_0.enabled -- 159
				end -- 159
			end -- 159
			if enabled ~= nil then -- 159
				if type(enabled) == "boolean" then -- 160
					return AgentHost.setAutomatic(enabled) -- 160
				end -- 160
			end -- 159
		end -- 159
	end -- 159
	return invalidArguments -- 158
end) -- 158
local GitJobs = { } -- 162
local gitTerminalState -- 164
gitTerminalState = function(status) -- 164
	if not (status and status.state) then -- 165
		return false -- 165
	end -- 165
	local _val_0 = status.state -- 166
	return "done" == _val_0 or "error" == _val_0 or "canceled" == _val_0 -- 166
end -- 164
local GIT_JOB_TTL = 600 -- 168
local gitPruneJobs -- 170
gitPruneJobs = function() -- 170
	local time = os.time() -- 171
	for id, job in pairs(GitJobs) do -- 172
		if gitTerminalState(job.status) and time - (job.updatedAt or time) > GIT_JOB_TTL then -- 173
			GitJobs[id] = nil -- 174
		end -- 173
	end -- 172
end -- 170
local gitInvalidRepoPath -- 176
gitInvalidRepoPath = function(repoPath) -- 176
	if not (type(repoPath) == "string" and repoPath ~= "") then -- 177
		return true -- 177
	end -- 177
	return not Git:isRepoPathAllowed(repoPath) -- 178
end -- 176
local gitShellSplit -- 180
gitShellSplit = function(command) -- 180
	local args = { } -- 181
	local current = { } -- 182
	local quote = nil -- 183
	local escape = false -- 184
	for i = 1, #command do -- 185
		local ch = command:sub(i, i) -- 186
		if escape then -- 187
			current[#current + 1] = ch -- 188
			escape = false -- 189
		elseif ch == "\\" and quote ~= "'" then -- 190
			escape = true -- 191
		elseif quote then -- 192
			if ch == quote then -- 193
				quote = nil -- 194
			else -- 196
				current[#current + 1] = ch -- 196
			end -- 193
		elseif ch == "'" or ch == '"' then -- 197
			quote = ch -- 198
		elseif ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 199
			if #current > 0 then -- 200
				args[#args + 1] = table.concat(current) -- 201
				current = { } -- 202
			end -- 200
		else -- 204
			current[#current + 1] = ch -- 204
		end -- 187
	end -- 185
	if #current > 0 then -- 205
		args[#args + 1] = table.concat(current) -- 206
	end -- 205
	if args[1] == "git" then -- 207
		table.remove(args, 1) -- 208
	end -- 207
	return args -- 209
end -- 180
local gitQuote -- 211
gitQuote = function(value) -- 211
	local text = tostring(value) -- 212
	if text:match("^[%w%._%-%/]+$") then -- 213
		return text -- 214
	end -- 213
	return "\"" .. text:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\"" -- 215
end -- 211
local gitDirNonEmpty -- 217
gitDirNonEmpty = function(targetPath) -- 217
	if not Content:exist(targetPath) then -- 218
		return false -- 218
	end -- 218
	if not Content:isdir(targetPath) then -- 219
		return false -- 219
	end -- 219
	return #Content:getFiles(targetPath) > 0 or #Content:getDirs(targetPath) > 0 -- 220
end -- 217
local gitSafeChildPath -- 222
gitSafeChildPath = function(parentPath, childPath) -- 222
	if not (parentPath and childPath and childPath ~= "") then -- 223
		return nil -- 223
	end -- 223
	if childPath:sub(1, 1) == "/" or childPath:match("^%a:[/\\]") then -- 224
		return nil -- 224
	end -- 224
	if childPath == "." or childPath:match("^%.%.[/\\]?" or childPath:match("[/\\]%.%.[/\\]")) then -- 225
		return nil -- 225
	end -- 225
	local targetPath = Path(parentPath, childPath) -- 226
	local relative = Path:getRelative(targetPath, parentPath) -- 227
	if relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 228
		return nil -- 228
	end -- 228
	return targetPath -- 229
end -- 222
local gitCloneDirFromURL -- 231
gitCloneDirFromURL = function(url) -- 231
	if not (url and url ~= "") then -- 232
		return nil -- 232
	end -- 232
	local text = tostring(url):gsub("/+$", "") -- 234
	text = text:match(".*:([^/]+)$") or text -- 235
	local name = Path:getFilename(text):gsub("%.git$", "") -- 236
	if name == "" or name == "." or name == ".." then -- 237
		return nil -- 237
	end -- 237
	return name -- 238
end -- 231
local gitCloneTargetPath -- 240
gitCloneTargetPath = function(repoPath, command) -- 240
	local args = gitShellSplit(command) -- 241
	if not (args[1] == "clone") then -- 242
		return nil -- 242
	end -- 242
	local url, target = nil, nil -- 243
	local index = 2 -- 244
	while index <= #args do -- 245
		local arg = args[index] -- 246
		if ("-b" == arg or "--branch" == arg or "--depth" == arg) then -- 247
			if not args[index + 1] then -- 248
				return nil -- 248
			end -- 248
			index = index + 2 -- 249
		else -- 251
			if arg:sub(1, 1) == "-" then -- 251
				return nil -- 251
			end -- 251
			if not url then -- 252
				url = arg -- 253
			elseif not target then -- 254
				target = arg -- 255
			else -- 257
				return nil -- 257
			end -- 252
			index = index + 1 -- 258
		end -- 247
	end -- 245
	if not url then -- 259
		return nil -- 259
	end -- 259
	target = target or gitCloneDirFromURL(url) -- 260
	return gitSafeChildPath(repoPath, target) -- 261
end -- 240
local gitPathInsideRepo -- 263
gitPathInsideRepo = function(repoPath, relPath) -- 263
	if not (repoPath and relPath and relPath ~= "") then -- 264
		return false -- 264
	end -- 264
	if relPath:sub(1, 1) == "/" or relPath:match("^%a:[/\\]") then -- 265
		return false -- 265
	end -- 265
	if relPath == "." or relPath:match("^%.%.[/\\]?" or relPath:match("[/\\]%.%.[/\\]")) then -- 266
		return false -- 266
	end -- 266
	local targetPath = Path(repoPath, relPath) -- 267
	local relative = Path:getRelative(targetPath, repoPath) -- 268
	return relative ~= ".." and relative:sub(1, 3) ~= "../" and relative:sub(1, 3) ~= "..\\" -- 269
end -- 263
local gitHostFromURL -- 271
gitHostFromURL = function(url) -- 271
	if not (url and url ~= "") then -- 272
		return nil -- 272
	end -- 272
	local text = tostring(url):match("^%s*(.-)%s*$") -- 273
	if text == "" then -- 274
		return nil -- 274
	end -- 274
	local host = text:match("^[%w_%-]+://([^/:]+)") -- 275
	if not host then -- 276
		host = text:match("@([^:/]+)[:/]") -- 276
	end -- 276
	if not host then -- 277
		host = text:match("^([^:/]+):[^/]") -- 277
	end -- 277
	if not (host and host ~= "") then -- 278
		return nil -- 278
	end -- 278
	return string.lower(host) -- 279
end -- 271
local ensureGitTables -- 281
ensureGitTables = function() -- 281
	DB:exec([[		CREATE TABLE IF NOT EXISTS GitCredential(
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			host TEXT NOT NULL,
			label TEXT NOT NULL,
			type TEXT NOT NULL,
			username TEXT NOT NULL DEFAULT '',
			secret TEXT NOT NULL DEFAULT '',
			created_at INTEGER,
			updated_at INTEGER,
			last_used_at INTEGER
		);
	]]) -- 282
	DB:exec("CREATE INDEX IF NOT EXISTS idx_git_credential_host ON GitCredential(host);") -- 295
	return DB:exec([[		CREATE TABLE IF NOT EXISTS GitProfile(
			id INTEGER PRIMARY KEY CHECK(id = 1),
			name TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			updated_at INTEGER
		);
	]]) -- 296
end -- 281
local gitCredentialToPublic -- 305
gitCredentialToPublic = function(row) -- 305
	local id, host, label, typeName, username, createdAt, updatedAt, lastUsedAt = row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8] -- 306
	return { -- 307
		id = id, -- 307
		host = host, -- 307
		label = label, -- 307
		type = typeName, -- 307
		username = username, -- 307
		createdAt = createdAt, -- 307
		updatedAt = updatedAt, -- 307
		lastUsedAt = lastUsedAt -- 307
	} -- 307
end -- 305
local gitLoadCredential -- 309
gitLoadCredential = function(id) -- 309
	ensureGitTables() -- 310
	local credentialId = tonumber(id) or 0 -- 311
	local rows = DB:query("select id, host, label, type, username, secret from GitCredential where id = ? limit 1", { -- 312
		credentialId -- 312
	}) -- 312
	if not (rows and rows[1]) then -- 313
		return nil -- 313
	end -- 313
	local row = rows[1] -- 314
	return { -- 315
		id = row[1], -- 315
		host = row[2], -- 315
		label = row[3], -- 315
		type = row[4], -- 315
		username = row[5], -- 315
		secret = row[6] -- 315
	} -- 315
end -- 309
local gitAuthOptionsJSON -- 317
gitAuthOptionsJSON = function(credential) -- 317
	if not credential then -- 318
		return nil -- 318
	end -- 318
	local auth -- 319
	if credential.type == "token" then -- 319
		auth = { -- 321
			type = "token", -- 321
			token = credential.secret, -- 322
			username = credential.username ~= "" and credential.username or "token" -- 323
		} -- 320
	else -- 326
		auth = { -- 327
			type = "basic", -- 327
			username = credential.username, -- 328
			password = credential.secret -- 329
		} -- 326
	end -- 319
	return json.encode({ -- 331
		auth = auth -- 331
	}) -- 331
end -- 317
local gitLoadProfile -- 333
gitLoadProfile = function() -- 333
	ensureGitTables() -- 334
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 335
	if not (rows and rows[1]) then -- 336
		return nil -- 336
	end -- 336
	local name = tostring(rows[1][1] or "") -- 337
	local email = tostring(rows[1][2] or "") -- 338
	if name == "" and email == "" then -- 339
		return nil -- 339
	end -- 339
	return { -- 340
		name = name, -- 340
		email = email -- 340
	} -- 340
end -- 333
local _anon_func_2 = function(args, gitQuote) -- 359
	local _accum_0 = { } -- 359
	local _len_0 = 1 -- 359
	for _index_0 = 1, #args do -- 359
		local arg = args[_index_0] -- 359
		_accum_0[_len_0] = gitQuote(arg) -- 359
		_len_0 = _len_0 + 1 -- 359
	end -- 359
	return _accum_0 -- 359
end -- 359
local gitApplyProfileToCommit -- 342
gitApplyProfileToCommit = function(command) -- 342
	local args = gitShellSplit(command) -- 343
	if not (args[1] == "commit") then -- 344
		return command -- 344
	end -- 344
	local hasName = false -- 345
	local hasEmail = false -- 346
	for _index_0 = 1, #args do -- 347
		local arg = args[_index_0] -- 347
		if arg == "--author-name" then -- 348
			hasName = true -- 348
		end -- 348
		if arg == "--author-email" then -- 349
			hasEmail = true -- 349
		end -- 349
	end -- 347
	if hasName and hasEmail then -- 350
		return command -- 350
	end -- 350
	local profile = gitLoadProfile() -- 351
	if not profile then -- 352
		return command -- 352
	end -- 352
	if not hasName and profile.name ~= "" then -- 353
		args[#args + 1] = "--author-name" -- 354
		args[#args + 1] = profile.name -- 355
	end -- 353
	if not hasEmail and profile.email ~= "" then -- 356
		args[#args + 1] = "--author-email" -- 357
		args[#args + 1] = profile.email -- 358
	end -- 356
	return table.concat(_anon_func_2(args, gitQuote), " ") -- 359
end -- 342
local gitStartJob -- 361
gitStartJob = function(repoPath, command, optionsJSON) -- 361
	if optionsJSON == nil then -- 361
		optionsJSON = nil -- 361
	end -- 361
	gitPruneJobs() -- 362
	if gitInvalidRepoPath(repoPath) then -- 363
		return nil, "invalid repoPath" -- 363
	end -- 363
	if not (command and command ~= "") then -- 364
		return nil, "invalid command" -- 364
	end -- 364
	if not optionsJSON then -- 365
		optionsJSON = "" -- 365
	end -- 365
	command = gitApplyProfileToCommit(command) -- 366
	do -- 367
		local targetPath = gitCloneTargetPath(repoPath, command) -- 367
		if targetPath then -- 367
			if gitInvalidRepoPath(targetPath) then -- 368
				return nil, "invalid clone target" -- 368
			end -- 368
			if gitDirNonEmpty(targetPath) then -- 369
				return nil, "clone target directory is not empty" -- 370
			end -- 369
		elseif (gitShellSplit(command))[1] == "clone" then -- 371
			return nil, "invalid clone target" -- 372
		end -- 367
	end -- 367
	local statusRef = nil -- 373
	local startGit -- 374
	startGit = function() -- 374
		return Git:run(repoPath, command, (function(status) -- 375
			statusRef = status -- 376
			GitJobs[status.id] = { -- 378
				command = command, -- 378
				status = status, -- 379
				updatedAt = os.time() -- 380
			} -- 377
		end), optionsJSON) -- 375
	end -- 374
	local success, jobId = pcall(startGit) -- 382
	if not success then -- 383
		return nil, tostring(jobId) -- 383
	end -- 383
	if not jobId then -- 384
		return nil, "Git.run did not return a job id" -- 384
	end -- 384
	GitJobs[jobId] = { -- 386
		command = command, -- 386
		status = statusRef or { -- 388
			id = jobId, -- 388
			state = "queued", -- 389
			kind = gitShellSplit(command)[1] or "status", -- 390
			repoPath = repoPath, -- 391
			progress = 0, -- 392
			message = "queued" -- 393
		}, -- 387
		updatedAt = os.time() -- 395
	} -- 385
	return jobId -- 396
end -- 361
local gitRunSync -- 398
gitRunSync = function(repoPath, command, optionsJSON, timeout) -- 398
	if optionsJSON == nil then -- 398
		optionsJSON = nil -- 398
	end -- 398
	if timeout == nil then -- 398
		timeout = 20 -- 398
	end -- 398
	local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 399
	if not jobId then -- 400
		return { -- 400
			success = false, -- 400
			message = err -- 400
		} -- 400
	end -- 400
	local startedAt = os.time() -- 401
	wait(function() -- 402
		local job = GitJobs[jobId] -- 403
		local status = job and job.status -- 404
		return gitTerminalState(status) or os.time() - startedAt >= timeout -- 405
	end) -- 402
	local status = GitJobs[jobId] and GitJobs[jobId].status -- 406
	if not gitTerminalState(status) then -- 407
		Git:cancel(jobId) -- 408
		return { -- 409
			success = false, -- 409
			message = "git command timed out", -- 409
			jobId = jobId, -- 409
			status = status -- 409
		} -- 409
	end -- 407
	return { -- 410
		success = status.state == "done", -- 410
		jobId = jobId, -- 410
		status = status, -- 410
		message = status.error or status.message -- 410
	} -- 410
end -- 398
local gitCredentialsForHost -- 412
gitCredentialsForHost = function(host) -- 412
	if not (host and host ~= "") then -- 413
		return { } -- 413
	end -- 413
	ensureGitTables() -- 414
	local rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by last_used_at desc, label asc, id asc", { -- 415
		host -- 415
	}) -- 415
	if rows then -- 416
		local _accum_0 = { } -- 417
		local _len_0 = 1 -- 417
		for _index_0 = 1, #rows do -- 417
			local row = rows[_index_0] -- 417
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 417
			_len_0 = _len_0 + 1 -- 417
		end -- 417
		return _accum_0 -- 417
	else -- 418
		return { } -- 418
	end -- 416
end -- 412
local gitFirstRemoteURL -- 420
gitFirstRemoteURL = function(repoPath, remoteName) -- 420
	if remoteName == nil then -- 420
		remoteName = nil -- 420
	end -- 420
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 10) -- 421
	local data = remoteRes.status and remoteRes.status.data -- 422
	if not (data and data.remotes) then -- 423
		return nil -- 423
	end -- 423
	local _list_0 = data.remotes -- 424
	for _index_0 = 1, #_list_0 do -- 424
		local remote = _list_0[_index_0] -- 424
		if (not remoteName or remote.name == remoteName) and remote.urls and remote.urls[1] then -- 425
			return remote.urls[1] -- 426
		end -- 425
	end -- 424
	return nil -- 427
end -- 420
local gitConfigRemoteURL -- 429
gitConfigRemoteURL = function(repoPath, remoteName) -- 429
	if remoteName == nil then -- 429
		remoteName = nil -- 429
	end -- 429
	if gitInvalidRepoPath(repoPath) then -- 430
		return nil -- 430
	end -- 430
	local configPath = Path(repoPath, ".git/config") -- 431
	if not Content:exist(configPath) then -- 432
		return nil -- 432
	end -- 432
	local content = Content:load(configPath) -- 433
	if not (content and content ~= "") then -- 434
		return nil -- 434
	end -- 434
	local currentRemote = nil -- 435
	for line in content:gmatch("[^\r\n]+") do -- 436
		local sectionRemote = line:match('^%s*%[remote%s+"([^"]+)"%]%s*$') -- 437
		if sectionRemote then -- 438
			currentRemote = sectionRemote -- 439
		elseif currentRemote and (not remoteName or currentRemote == remoteName) then -- 440
			local url = line:match("^%s*url%s*=%s*(.-)%s*$") -- 441
			if url and url ~= "" then -- 442
				return url -- 442
			end -- 442
		end -- 438
	end -- 436
	return nil -- 443
end -- 429
local gitCommandRemoteArg -- 445
gitCommandRemoteArg = function(args, startIndex) -- 445
	if startIndex == nil then -- 445
		startIndex = 2 -- 445
	end -- 445
	local index = startIndex -- 446
	while index <= #args do -- 447
		local arg = args[index] -- 448
		if ("-u" == arg or "--set-upstream" == arg or "-f" == arg or "--force" == arg or "--all" == arg or "--prune" == arg) then -- 449
			index = index + 1 -- 450
		elseif ("--depth" == arg or "-b" == arg or "--branch" == arg) then -- 451
			index = index + 2 -- 452
		elseif arg and arg:sub(1, 1) == "-" then -- 453
			index = index + 1 -- 454
		else -- 456
			return arg -- 456
		end -- 449
	end -- 447
	return nil -- 457
end -- 445
local gitCommandHost -- 459
gitCommandHost = function(repoPath, command) -- 459
	local args = gitShellSplit(command) -- 460
	if not args[1] then -- 461
		return nil -- 461
	end -- 461
	do -- 462
		local _exp_0 = args[1] -- 462
		if "clone" == _exp_0 or "ls-remote" == _exp_0 then -- 463
			return gitHostFromURL(args[2]) -- 464
		elseif "fetch" == _exp_0 or "pull" == _exp_0 or "push" == _exp_0 then -- 465
			local remoteArg = gitCommandRemoteArg(args, 2) -- 466
			if not remoteArg then -- 467
				return nil -- 467
			end -- 467
			local url = gitHostFromURL(remoteArg) -- 468
			if url then -- 469
				return url -- 469
			end -- 469
			return gitHostFromURL(gitConfigRemoteURL(repoPath, remoteArg)) -- 470
		end -- 462
	end -- 462
	return nil -- 471
end -- 459
local gitAuthSelectionForCommand -- 473
gitAuthSelectionForCommand = function(repoPath, command) -- 473
	local host = gitCommandHost(repoPath, command) -- 474
	if not host then -- 475
		return nil -- 475
	end -- 475
	local items = gitCredentialsForHost(host) -- 476
	if #items == 0 then -- 477
		return nil -- 477
	end -- 477
	return { -- 478
		host = host, -- 478
		items = items -- 478
	} -- 478
end -- 473
local gitDefaultRemote -- 480
gitDefaultRemote = function(remoteStatus) -- 480
	local data = remoteStatus and remoteStatus.data -- 481
	if not (data and data.remotes and data.remotes[1]) then -- 482
		return nil -- 482
	end -- 482
	return data.remotes[1] -- 483
end -- 480
local gitCurrentBranch -- 485
gitCurrentBranch = function(branchStatus) -- 485
	local data = branchStatus and branchStatus.data -- 486
	if data and data.current and data.current ~= "" then -- 487
		return data.current -- 488
	end -- 487
	if data and data.branches then -- 489
		local _list_0 = data.branches -- 490
		for _index_0 = 1, #_list_0 do -- 490
			local branch = _list_0[_index_0] -- 490
			if branch.current then -- 491
				return branch.name -- 491
			end -- 491
		end -- 490
	end -- 489
	return nil -- 492
end -- 485
local gitHeadBranch -- 494
gitHeadBranch = function(repoPath) -- 494
	if gitInvalidRepoPath(repoPath) then -- 495
		return nil -- 495
	end -- 495
	local headPath = Path(repoPath, ".git", "HEAD") -- 496
	if not Content:exist(headPath) then -- 497
		return nil -- 497
	end -- 497
	local head = Content:load(headPath) -- 498
	if not head then -- 499
		return nil -- 499
	end -- 499
	local branch = head:match("^ref:%s*refs/heads/(.-)%s*$") -- 500
	if branch and branch ~= "" then -- 501
		return branch -- 501
	end -- 501
	return nil -- 502
end -- 494
local gitBranchesWithHead -- 504
gitBranchesWithHead = function(branchStatus, currentBranch) -- 504
	local branches = branchStatus and branchStatus.data and branchStatus.data.branches or { } -- 505
	if not (currentBranch and currentBranch ~= "") then -- 506
		return branches -- 506
	end -- 506
	for _index_0 = 1, #branches do -- 507
		local branch = branches[_index_0] -- 507
		if branch.name == currentBranch then -- 508
			return branches -- 508
		end -- 508
	end -- 507
	local withHead -- 509
	do -- 509
		local _accum_0 = { } -- 509
		local _len_0 = 1 -- 509
		for _index_0 = 1, #branches do -- 509
			local branch = branches[_index_0] -- 509
			_accum_0[_len_0] = branch -- 509
			_len_0 = _len_0 + 1 -- 509
		end -- 509
		withHead = _accum_0 -- 509
	end -- 509
	withHead[#withHead + 1] = { -- 510
		name = currentBranch, -- 510
		current = true, -- 510
		unborn = true -- 510
	} -- 510
	return withHead -- 511
end -- 504
local gitStatusMeansNotRepo -- 513
gitStatusMeansNotRepo = function(statusRes) -- 513
	local message = statusRes and (statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message)) or "" -- 514
	message = tostring(message):lower() -- 515
	return message:find("repository does not exist", 1, true) or message:find("not a git repository", 1, true) -- 516
end -- 513
local gitSummary -- 518
gitSummary = function(repoPath) -- 518
	local statusRes = gitRunSync(repoPath, "status", nil, 120) -- 519
	if not statusRes.success then -- 520
		if gitStatusMeansNotRepo(statusRes) then -- 521
			return { -- 522
				success = true, -- 522
				isRepo = false, -- 522
				message = statusRes.message, -- 522
				status = statusRes.status -- 522
			} -- 522
		end -- 521
		return { -- 523
			success = false, -- 523
			message = statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message) or "failed to check Git repository", -- 523
			status = statusRes.status -- 523
		} -- 523
	end -- 520
	local branchRes = gitRunSync(repoPath, "branch", nil, 120) -- 524
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 120) -- 525
	local status = statusRes.status -- 526
	local branchStatus = branchRes.status -- 527
	local remoteStatus = remoteRes.status -- 528
	local currentBranch = gitCurrentBranch(branchStatus) or gitHeadBranch(repoPath) -- 529
	local branches = gitBranchesWithHead(branchStatus, currentBranch) -- 530
	local logRes = gitRunSync(repoPath, "log --metadata-only -n 100", nil, 120) -- 531
	local logStatus -- 532
	if logRes.success then -- 532
		logStatus = logRes.status -- 533
	else -- 535
		logStatus = { -- 536
			state = "done", -- 536
			kind = "log", -- 537
			repoPath = repoPath, -- 538
			progress = 1, -- 539
			message = "git log completed", -- 540
			data = { -- 541
				commits = { } -- 541
			} -- 541
		} -- 535
	end -- 532
	local hasCommit = logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] ~= nil -- 543
	local tagStatus -- 544
	if hasCommit then -- 544
		tagStatus = (gitRunSync(repoPath, "tag", nil, 120)).status -- 545
	else -- 547
		tagStatus = { -- 548
			state = "done", -- 548
			kind = "tag", -- 549
			repoPath = repoPath, -- 550
			progress = 1, -- 551
			message = "git tag completed", -- 552
			data = { -- 553
				tags = { } -- 553
			} -- 553
		} -- 547
	end -- 544
	local defaultRemote = gitDefaultRemote(remoteStatus) -- 555
	local lastCommit = nil -- 556
	if logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] then -- 557
		lastCommit = logStatus.data.commits[1] -- 558
	end -- 557
	return { -- 560
		success = true, -- 560
		isRepo = true, -- 561
		clean = status.data and status.data.clean or false, -- 562
		currentBranch = currentBranch, -- 563
		defaultRemote = defaultRemote, -- 564
		remotes = remoteStatus and remoteStatus.data and remoteStatus.data.remotes or { }, -- 565
		branches = branches, -- 566
		lastCommit = lastCommit, -- 567
		status = status, -- 568
		branchStatus = branchStatus, -- 569
		remoteStatus = remoteStatus, -- 570
		historyStatus = logStatus, -- 571
		tagStatus = tagStatus -- 572
	} -- 559
end -- 518
HttpServer:post("/git/run", function(req) -- 574
	do -- 575
		local _type_0 = type(req) -- 575
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 575
		if _tab_0 then -- 575
			local body = req.body -- 575
			if body ~= nil then -- 575
				local repoPath, command, authId, optionsJSON = body.repoPath, body.command, body.authId, body.optionsJSON -- 576
				if authId and not optionsJSON then -- 577
					local credential = gitLoadCredential(authId) -- 578
					if credential then -- 578
						optionsJSON = gitAuthOptionsJSON(credential) -- 579
						DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 580
							os.time(), -- 580
							credential.id -- 580
						}) -- 580
					end -- 578
				elseif not optionsJSON then -- 581
					local authOk, authSelection = pcall(gitAuthSelectionForCommand, repoPath, command) -- 582
					if not authOk then -- 583
						authSelection = nil -- 583
					end -- 583
					if authSelection then -- 584
						if #authSelection.items == 1 then -- 585
							local credential = gitLoadCredential(authSelection.items[1].id) -- 586
							optionsJSON = gitAuthOptionsJSON(credential) -- 587
							DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 588
								os.time(), -- 588
								credential.id -- 588
							}) -- 588
						else -- 590
							return { -- 590
								success = false, -- 590
								message = "select a Git credential", -- 590
								needsCredentialSelection = true, -- 590
								host = authSelection.host, -- 590
								credentials = authSelection.items -- 590
							} -- 590
						end -- 585
					end -- 584
				end -- 577
				local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 591
				if not jobId then -- 592
					return { -- 592
						success = false, -- 592
						message = err -- 592
					} -- 592
				end -- 592
				return { -- 593
					success = true, -- 593
					jobId = jobId -- 593
				} -- 593
			end -- 575
		end -- 575
	end -- 575
	return invalidArguments -- 574
end) -- 574
HttpServer:post("/git/status", function(req) -- 595
	do -- 596
		local _type_0 = type(req) -- 596
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 596
		if _tab_0 then -- 596
			local jobId -- 596
			do -- 596
				local _obj_0 = req.body -- 596
				local _type_1 = type(_obj_0) -- 596
				if "table" == _type_1 or "userdata" == _type_1 then -- 596
					jobId = _obj_0.jobId -- 596
				end -- 596
			end -- 596
			if jobId ~= nil then -- 596
				local job = GitJobs[tonumber(jobId) or 0] -- 597
				if not job then -- 598
					return { -- 598
						success = false, -- 598
						message = "git job not found" -- 598
					} -- 598
				end -- 598
				return { -- 599
					success = true, -- 599
					status = job.status, -- 599
					command = job.command -- 599
				} -- 599
			end -- 596
		end -- 596
	end -- 596
	return invalidArguments -- 595
end) -- 595
HttpServer:post("/git/cancel", function(req) -- 601
	do -- 602
		local _type_0 = type(req) -- 602
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 602
		if _tab_0 then -- 602
			local jobId -- 602
			do -- 602
				local _obj_0 = req.body -- 602
				local _type_1 = type(_obj_0) -- 602
				if "table" == _type_1 or "userdata" == _type_1 then -- 602
					jobId = _obj_0.jobId -- 602
				end -- 602
			end -- 602
			if jobId ~= nil then -- 602
				local id = tonumber(jobId) -- 603
				if not id then -- 604
					return { -- 604
						success = false, -- 604
						message = "invalid jobId" -- 604
					} -- 604
				end -- 604
				return { -- 605
					success = Git:cancel(id) -- 605
				} -- 605
			end -- 602
		end -- 602
	end -- 602
	return invalidArguments -- 601
end) -- 601
HttpServer:postSchedule("/git/summary", function(req) -- 607
	do -- 608
		local _type_0 = type(req) -- 608
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 608
		if _tab_0 then -- 608
			local repoPath -- 608
			do -- 608
				local _obj_0 = req.body -- 608
				local _type_1 = type(_obj_0) -- 608
				if "table" == _type_1 or "userdata" == _type_1 then -- 608
					repoPath = _obj_0.repoPath -- 608
				end -- 608
			end -- 608
			if repoPath ~= nil then -- 608
				if gitInvalidRepoPath(repoPath) then -- 609
					return { -- 609
						success = false, -- 609
						message = "invalid repoPath" -- 609
					} -- 609
				end -- 609
				return gitSummary(repoPath) -- 610
			end -- 608
		end -- 608
	end -- 608
	return invalidArguments -- 607
end) -- 607
HttpServer:postSchedule("/git/status-files", function(req) -- 612
	do -- 613
		local _type_0 = type(req) -- 613
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 613
		if _tab_0 then -- 613
			local repoPath -- 613
			do -- 613
				local _obj_0 = req.body -- 613
				local _type_1 = type(_obj_0) -- 613
				if "table" == _type_1 or "userdata" == _type_1 then -- 613
					repoPath = _obj_0.repoPath -- 613
				end -- 613
			end -- 613
			if repoPath ~= nil then -- 613
				return gitRunSync(repoPath, "status", nil, 120) -- 614
			end -- 613
		end -- 613
	end -- 613
	return invalidArguments -- 612
end) -- 612
HttpServer:postSchedule("/git/discard-untracked", function(req) -- 616
	do -- 617
		local _type_0 = type(req) -- 617
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 617
		if _tab_0 then -- 617
			local body = req.body -- 617
			if body ~= nil then -- 617
				local repoPath, paths = body.repoPath, body.paths -- 618
				if gitInvalidRepoPath(repoPath) then -- 619
					return { -- 619
						success = false, -- 619
						message = "invalid repoPath" -- 619
					} -- 619
				end -- 619
				if not (type(paths) == "table") then -- 620
					return { -- 620
						success = false, -- 620
						message = "invalid paths" -- 620
					} -- 620
				end -- 620
				local statusRes = gitRunSync(repoPath, "status", nil, 10) -- 621
				if not statusRes.success then -- 622
					return statusRes -- 622
				end -- 622
				local untracked = { } -- 623
				local _list_0 = (statusRes.status.data and statusRes.status.data.files or { }) -- 624
				for _index_0 = 1, #_list_0 do -- 624
					local file = _list_0[_index_0] -- 624
					if file.staging == "?" or file.worktree == "?" then -- 625
						untracked[file.path] = true -- 626
					end -- 625
				end -- 624
				local removed = { } -- 627
				for _index_0 = 1, #paths do -- 628
					local relPath = paths[_index_0] -- 628
					relPath = tostring(relPath) -- 629
					if not gitPathInsideRepo(repoPath, relPath) then -- 630
						return { -- 630
							success = false, -- 630
							message = "unsafe path: " .. tostring(relPath) -- 630
						} -- 630
					end -- 630
					if not untracked[relPath] then -- 631
						return { -- 631
							success = false, -- 631
							message = "path is not untracked: " .. tostring(relPath) -- 631
						} -- 631
					end -- 631
				end -- 628
				for _index_0 = 1, #paths do -- 632
					local relPath = paths[_index_0] -- 632
					local targetPath = Path(repoPath, tostring(relPath)) -- 633
					if Content:exist(targetPath) then -- 634
						Content:remove(targetPath) -- 635
						removed[#removed + 1] = tostring(relPath) -- 636
					end -- 634
				end -- 632
				return { -- 637
					success = true, -- 637
					removed = removed -- 637
				} -- 637
			end -- 617
		end -- 617
	end -- 617
	return invalidArguments -- 616
end) -- 616
HttpServer:postSchedule("/git/file-diff", function(req) -- 639
	do -- 640
		local _type_0 = type(req) -- 640
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 640
		if _tab_0 then -- 640
			local body = req.body -- 640
			if body ~= nil then -- 640
				local repoPath, path, staged = body.repoPath, body.path, body.staged -- 641
				if gitInvalidRepoPath(repoPath) then -- 642
					return { -- 642
						success = false, -- 642
						message = "invalid repoPath" -- 642
					} -- 642
				end -- 642
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 643
					return { -- 643
						success = false, -- 643
						message = "unsafe path" -- 643
					} -- 643
				end -- 643
				local command -- 644
				if staged == true then -- 644
					command = "diff --staged -- " .. tostring(gitQuote(path)) -- 645
				else -- 647
					command = "diff -- " .. tostring(gitQuote(path)) -- 647
				end -- 644
				local res = gitRunSync(repoPath, command, nil, 10) -- 648
				if not res.success then -- 649
					return res -- 649
				end -- 649
				return { -- 650
					success = true, -- 650
					status = res.status, -- 650
					data = res.status and res.status.data -- 650
				} -- 650
			end -- 640
		end -- 640
	end -- 640
	return invalidArguments -- 639
end) -- 639
HttpServer:postSchedule("/git/commit-file-diff", function(req) -- 652
	do -- 653
		local _type_0 = type(req) -- 653
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 653
		if _tab_0 then -- 653
			local body = req.body -- 653
			if body ~= nil then -- 653
				local repoPath, commit, path = body.repoPath, body.commit, body.path -- 654
				if gitInvalidRepoPath(repoPath) then -- 655
					return { -- 655
						success = false, -- 655
						message = "invalid repoPath" -- 655
					} -- 655
				end -- 655
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 656
					return { -- 656
						success = false, -- 656
						message = "invalid commit" -- 656
					} -- 656
				end -- 656
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 657
					return { -- 657
						success = false, -- 657
						message = "unsafe path" -- 657
					} -- 657
				end -- 657
				local res = gitRunSync(repoPath, "diff " .. tostring(gitQuote(commit)) .. " -- " .. tostring(gitQuote(path)), nil, 10) -- 658
				if not res.success then -- 659
					return res -- 659
				end -- 659
				return { -- 660
					success = true, -- 660
					status = res.status, -- 660
					data = res.status and res.status.data -- 660
				} -- 660
			end -- 653
		end -- 653
	end -- 653
	return invalidArguments -- 652
end) -- 652
HttpServer:postSchedule("/git/history", function(req) -- 662
	do -- 663
		local _type_0 = type(req) -- 663
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 663
		if _tab_0 then -- 663
			local body = req.body -- 663
			if body ~= nil then -- 663
				local repoPath, limit = body.repoPath, body.limit -- 664
				limit = math.max(1, math.min(100, tonumber(limit) or 20)) -- 665
				return gitRunSync(repoPath, "log --metadata-only -n " .. tostring(limit), nil, 10) -- 666
			end -- 663
		end -- 663
	end -- 663
	return invalidArguments -- 662
end) -- 662
HttpServer:postSchedule("/git/remotes", function(req) -- 668
	do -- 669
		local _type_0 = type(req) -- 669
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 669
		if _tab_0 then -- 669
			local body = req.body -- 669
			if body ~= nil then -- 669
				local repoPath, command = body.repoPath, body.command -- 670
				command = command or "remote -v" -- 671
				return gitRunSync(repoPath, command, nil, 10) -- 672
			end -- 669
		end -- 669
	end -- 669
	return invalidArguments -- 668
end) -- 668
HttpServer:postSchedule("/git/branches", function(req) -- 674
	do -- 675
		local _type_0 = type(req) -- 675
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 675
		if _tab_0 then -- 675
			local body = req.body -- 675
			if body ~= nil then -- 675
				local repoPath, command = body.repoPath, body.command -- 676
				command = command or "branch" -- 677
				return gitRunSync(repoPath, command, nil, 10) -- 678
			end -- 675
		end -- 675
	end -- 675
	return invalidArguments -- 674
end) -- 674
HttpServer:postSchedule("/git/tags", function(req) -- 680
	do -- 681
		local _type_0 = type(req) -- 681
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 681
		if _tab_0 then -- 681
			local body = req.body -- 681
			if body ~= nil then -- 681
				local repoPath, command = body.repoPath, body.command -- 682
				command = command or "tag" -- 683
				return gitRunSync(repoPath, command, nil, 10) -- 684
			end -- 681
		end -- 681
	end -- 681
	return invalidArguments -- 680
end) -- 680
HttpServer:post("/git/profile/get", function() -- 686
	ensureGitTables() -- 687
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 688
	local profile -- 689
	if rows and rows[1] then -- 689
		profile = { -- 690
			name = rows[1][1], -- 690
			email = rows[1][2] -- 690
		} -- 690
	else -- 692
		profile = { -- 692
			name = "", -- 692
			email = "" -- 692
		} -- 692
	end -- 689
	return { -- 693
		success = true, -- 693
		profile = profile -- 693
	} -- 693
end) -- 686
HttpServer:post("/git/profile/save", function(req) -- 695
	do -- 696
		local _type_0 = type(req) -- 696
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 696
		if _tab_0 then -- 696
			local name -- 696
			do -- 696
				local _obj_0 = req.body -- 696
				local _type_1 = type(_obj_0) -- 696
				if "table" == _type_1 or "userdata" == _type_1 then -- 696
					name = _obj_0.name -- 696
				end -- 696
			end -- 696
			local email -- 696
			do -- 696
				local _obj_0 = req.body -- 696
				local _type_1 = type(_obj_0) -- 696
				if "table" == _type_1 or "userdata" == _type_1 then -- 696
					email = _obj_0.email -- 696
				end -- 696
			end -- 696
			if name ~= nil and email ~= nil then -- 696
				ensureGitTables() -- 697
				DB:exec("insert into GitProfile(id, name, email, updated_at) values(1, ?, ?, ?) on conflict(id) do update set name = excluded.name, email = excluded.email, updated_at = excluded.updated_at", { -- 699
					tostring(name or ""), -- 699
					tostring(email or ""), -- 700
					os.time() -- 701
				}) -- 698
				return { -- 703
					success = true -- 703
				} -- 703
			end -- 696
		end -- 696
	end -- 696
	return invalidArguments -- 695
end) -- 695
HttpServer:post("/git/auth/list", function(req) -- 705
	ensureGitTables() -- 706
	local host = nil -- 707
	do -- 708
		local _type_0 = type(req) -- 708
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 708
		if _tab_0 then -- 708
			local body = req.body -- 708
			if body ~= nil then -- 708
				host = body.host -- 709
			end -- 708
		end -- 708
	end -- 708
	local rows -- 710
	if host and host ~= "" then -- 710
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by host asc, label asc, id asc", { -- 711
			tostring(host):lower() -- 711
		}) -- 711
	else -- 713
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential order by host asc, label asc, id asc") -- 713
	end -- 710
	local items -- 714
	if rows then -- 714
		local _accum_0 = { } -- 714
		local _len_0 = 1 -- 714
		for _index_0 = 1, #rows do -- 714
			local row = rows[_index_0] -- 714
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 714
			_len_0 = _len_0 + 1 -- 714
		end -- 714
		items = _accum_0 -- 714
	else -- 714
		items = { } -- 714
	end -- 714
	return { -- 715
		success = true, -- 715
		items = items -- 715
	} -- 715
end) -- 705
HttpServer:postSchedule("/git/auth/match", function(req) -- 717
	do -- 718
		local _type_0 = type(req) -- 718
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 718
		if _tab_0 then -- 718
			local body = req.body -- 718
			if body ~= nil then -- 718
				if not (type(body) == "table") then -- 719
					return invalidArguments -- 719
				end -- 719
				local repoPath, command, url = body.repoPath, body.command, body.url -- 720
				if url ~= nil and type(url) ~= "string" then -- 721
					return invalidArguments -- 721
				end -- 721
				if not (type(url) == "string" and url ~= "") then -- 722
					if not (type(repoPath) == "string" and type(command) == "string") then -- 723
						return invalidArguments -- 723
					end -- 723
				end -- 722
				local host -- 724
				if url and url ~= "" then -- 724
					host = gitHostFromURL(url) -- 724
				else -- 724
					host = gitCommandHost(repoPath, command) -- 724
				end -- 724
				if not host then -- 725
					return { -- 725
						success = false, -- 725
						message = "git host is required" -- 725
					} -- 725
				end -- 725
				local items = gitCredentialsForHost(host) -- 726
				return { -- 727
					success = true, -- 727
					host = host, -- 727
					items = items, -- 727
					needsSelection = #items > 1, -- 727
					authId = (#items == 1 and items[1].id or nil) -- 727
				} -- 727
			end -- 718
		end -- 718
	end -- 718
	return invalidArguments -- 717
end) -- 717
HttpServer:post("/git/auth/save", function(req) -- 729
	do -- 730
		local _type_0 = type(req) -- 730
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 730
		if _tab_0 then -- 730
			local body = req.body -- 730
			if body ~= nil then -- 730
				local id, host, label, username, password, token = body.id, body.host, body.label, body.username, body.password, body.token -- 731
				host = tostring(host or ""):lower():match("^%s*(.-)%s*$") -- 732
				label = tostring(label or ""):match("^%s*(.-)%s*$") -- 733
				local credentialType = tostring(body.type or "token") -- 734
				username = tostring(username or "") -- 735
				local secret -- 736
				if credentialType == "basic" then -- 736
					secret = tostring(password or "") -- 736
				else -- 736
					secret = tostring(token or password or "") -- 736
				end -- 736
				if host == "" then -- 737
					return { -- 737
						success = false, -- 737
						message = "host is required" -- 737
					} -- 737
				end -- 737
				if label == "" then -- 738
					return { -- 738
						success = false, -- 738
						message = "label is required" -- 738
					} -- 738
				end -- 738
				if secret == "" then -- 739
					return { -- 739
						success = false, -- 739
						message = "secret is required" -- 739
					} -- 739
				end -- 739
				if not (("basic" == credentialType or "token" == credentialType)) then -- 740
					return { -- 740
						success = false, -- 740
						message = "invalid type" -- 740
					} -- 740
				end -- 740
				ensureGitTables() -- 741
				local now = os.time() -- 742
				if id then -- 743
					DB:exec("update GitCredential set host = ?, label = ?, type = ?, username = ?, secret = ?, updated_at = ? where id = ?", { -- 745
						host, -- 745
						label, -- 745
						credentialType, -- 745
						username, -- 745
						secret, -- 745
						now, -- 745
						(tonumber(id) or 0) -- 745
					}) -- 744
					return { -- 747
						success = true, -- 747
						id = tonumber(id) -- 747
					} -- 747
				else -- 749
					DB:exec("insert into GitCredential(host, label, type, username, secret, created_at, updated_at) values(?, ?, ?, ?, ?, ?, ?)", { -- 750
						host, -- 750
						label, -- 750
						credentialType, -- 750
						username, -- 750
						secret, -- 750
						now, -- 750
						now -- 750
					}) -- 749
					local rows = DB:query("select last_insert_rowid()") -- 752
					return { -- 753
						success = true, -- 753
						id = rows and rows[1] and rows[1][1] -- 753
					} -- 753
				end -- 743
			end -- 730
		end -- 730
	end -- 730
	return invalidArguments -- 729
end) -- 729
HttpServer:post("/git/auth/delete", function(req) -- 755
	do -- 756
		local _type_0 = type(req) -- 756
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 756
		if _tab_0 then -- 756
			local id -- 756
			do -- 756
				local _obj_0 = req.body -- 756
				local _type_1 = type(_obj_0) -- 756
				if "table" == _type_1 or "userdata" == _type_1 then -- 756
					id = _obj_0.id -- 756
				end -- 756
			end -- 756
			if id ~= nil then -- 756
				ensureGitTables() -- 757
				local credentialId = tonumber(id) or 0 -- 758
				DB:exec("delete from GitCredential where id = ?", { -- 759
					credentialId -- 759
				}) -- 759
				return { -- 760
					success = true -- 760
				} -- 760
			end -- 756
		end -- 756
	end -- 756
	return invalidArguments -- 755
end) -- 755
HttpServer:postSchedule("/git/auth/test", function(req) -- 762
	do -- 763
		local _type_0 = type(req) -- 763
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 763
		if _tab_0 then -- 763
			local body = req.body -- 763
			if body ~= nil then -- 763
				local repoPath, url, authId = body.repoPath, body.url, body.authId -- 764
				local credential = gitLoadCredential(authId) -- 765
				local optionsJSON = gitAuthOptionsJSON(credential) -- 766
				return gitRunSync(repoPath, "ls-remote " .. tostring(gitQuote(url)), optionsJSON, 20) -- 767
			end -- 763
		end -- 763
	end -- 763
	return invalidArguments -- 762
end) -- 762
HttpServer:post("/agent/storage/usage", function() -- 770
	return AgentStorage.getStorageUsage() -- 770
end) -- 770
HttpServer:post("/agent/session/create", function(req) -- 772
	do -- 773
		local _type_0 = type(req) -- 773
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 773
		if _tab_0 then -- 773
			local projectRoot -- 773
			do -- 773
				local _obj_0 = req.body -- 773
				local _type_1 = type(_obj_0) -- 773
				if "table" == _type_1 or "userdata" == _type_1 then -- 773
					projectRoot = _obj_0.projectRoot -- 773
				end -- 773
			end -- 773
			local title -- 773
			do -- 773
				local _obj_0 = req.body -- 773
				local _type_1 = type(_obj_0) -- 773
				if "table" == _type_1 or "userdata" == _type_1 then -- 773
					title = _obj_0.title -- 773
				end -- 773
			end -- 773
			if projectRoot ~= nil and title ~= nil then -- 773
				return AgentSession.createSession(projectRoot, title) -- 774
			end -- 773
		end -- 773
	end -- 773
	return invalidArguments -- 772
end) -- 772
HttpServer:post("/agent/session/create-sub", function(req) -- 776
	do -- 777
		local _type_0 = type(req) -- 777
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 777
		if _tab_0 then -- 777
			local parentSessionId -- 777
			do -- 777
				local _obj_0 = req.body -- 777
				local _type_1 = type(_obj_0) -- 777
				if "table" == _type_1 or "userdata" == _type_1 then -- 777
					parentSessionId = _obj_0.parentSessionId -- 777
				end -- 777
			end -- 777
			local title -- 777
			do -- 777
				local _obj_0 = req.body -- 777
				local _type_1 = type(_obj_0) -- 777
				if "table" == _type_1 or "userdata" == _type_1 then -- 777
					title = _obj_0.title -- 777
				end -- 777
			end -- 777
			if parentSessionId ~= nil and title ~= nil then -- 777
				return AgentSession.createSubSession(parentSessionId, title) -- 778
			end -- 777
		end -- 777
	end -- 777
	return invalidArguments -- 776
end) -- 776
HttpServer:post("/agent/session/get", function(req) -- 780
	do -- 781
		local _type_0 = type(req) -- 781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 781
		if _tab_0 then -- 781
			local sessionId -- 781
			do -- 781
				local _obj_0 = req.body -- 781
				local _type_1 = type(_obj_0) -- 781
				if "table" == _type_1 or "userdata" == _type_1 then -- 781
					sessionId = _obj_0.sessionId -- 781
				end -- 781
			end -- 781
			if sessionId ~= nil then -- 781
				return AgentSession.getSession(sessionId) -- 782
			end -- 781
		end -- 781
	end -- 781
	return invalidArguments -- 780
end) -- 780
HttpServer:post("/agent/vision/asset", function(req) -- 784
	do -- 785
		local _type_0 = type(req) -- 785
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 785
		if _tab_0 then -- 785
			local sessionId -- 785
			do -- 785
				local _obj_0 = req.body -- 785
				local _type_1 = type(_obj_0) -- 785
				if "table" == _type_1 or "userdata" == _type_1 then -- 785
					sessionId = _obj_0.sessionId -- 785
				end -- 785
			end -- 785
			local path -- 785
			do -- 785
				local _obj_0 = req.body -- 785
				local _type_1 = type(_obj_0) -- 785
				if "table" == _type_1 or "userdata" == _type_1 then -- 785
					path = _obj_0.path -- 785
				end -- 785
			end -- 785
			if sessionId ~= nil and path ~= nil then -- 785
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 786
			end -- 785
		end -- 785
	end -- 785
	return invalidArguments -- 784
end) -- 784
HttpServer:post("/agent/session/mode", function(req) -- 788
	do -- 789
		local _type_0 = type(req) -- 789
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 789
		if _tab_0 then -- 789
			local sessionId -- 789
			do -- 789
				local _obj_0 = req.body -- 789
				local _type_1 = type(_obj_0) -- 789
				if "table" == _type_1 or "userdata" == _type_1 then -- 789
					sessionId = _obj_0.sessionId -- 789
				end -- 789
			end -- 789
			local workMode -- 789
			do -- 789
				local _obj_0 = req.body -- 789
				local _type_1 = type(_obj_0) -- 789
				if "table" == _type_1 or "userdata" == _type_1 then -- 789
					workMode = _obj_0.workMode -- 789
				end -- 789
			end -- 789
			if sessionId ~= nil and workMode ~= nil then -- 789
				return AgentSession.setWorkMode(sessionId, workMode) -- 790
			end -- 789
		end -- 789
	end -- 789
	return invalidArguments -- 788
end) -- 788
HttpServer:post("/agent/session/send", function(req) -- 792
	do -- 793
		local _type_0 = type(req) -- 793
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 793
		if _tab_0 then -- 793
			local sessionId -- 793
			do -- 793
				local _obj_0 = req.body -- 793
				local _type_1 = type(_obj_0) -- 793
				if "table" == _type_1 or "userdata" == _type_1 then -- 793
					sessionId = _obj_0.sessionId -- 793
				end -- 793
			end -- 793
			local prompt -- 793
			do -- 793
				local _obj_0 = req.body -- 793
				local _type_1 = type(_obj_0) -- 793
				if "table" == _type_1 or "userdata" == _type_1 then -- 793
					prompt = _obj_0.prompt -- 793
				end -- 793
			end -- 793
			if sessionId ~= nil and prompt ~= nil then -- 793
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 794
			end -- 793
		end -- 793
	end -- 793
	return invalidArguments -- 792
end) -- 792
HttpServer:post("/agent/session/send-local", function(req) -- 796
	do -- 797
		local _type_0 = type(req) -- 797
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 797
		if _tab_0 then -- 797
			local sessionId -- 797
			do -- 797
				local _obj_0 = req.body -- 797
				local _type_1 = type(_obj_0) -- 797
				if "table" == _type_1 or "userdata" == _type_1 then -- 797
					sessionId = _obj_0.sessionId -- 797
				end -- 797
			end -- 797
			local prompt -- 797
			do -- 797
				local _obj_0 = req.body -- 797
				local _type_1 = type(_obj_0) -- 797
				if "table" == _type_1 or "userdata" == _type_1 then -- 797
					prompt = _obj_0.prompt -- 797
				end -- 797
			end -- 797
			local localAgentConfigId -- 797
			do -- 797
				local _obj_0 = req.body -- 797
				local _type_1 = type(_obj_0) -- 797
				if "table" == _type_1 or "userdata" == _type_1 then -- 797
					localAgentConfigId = _obj_0.localAgentConfigId -- 797
				end -- 797
			end -- 797
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 797
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 798
			end -- 797
		end -- 797
	end -- 797
	return invalidArguments -- 796
end) -- 796
HttpServer:post("/agent/session/local/new", function(req) -- 800
	do -- 801
		local _type_0 = type(req) -- 801
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 801
		if _tab_0 then -- 801
			local sessionId -- 801
			do -- 801
				local _obj_0 = req.body -- 801
				local _type_1 = type(_obj_0) -- 801
				if "table" == _type_1 or "userdata" == _type_1 then -- 801
					sessionId = _obj_0.sessionId -- 801
				end -- 801
			end -- 801
			if sessionId ~= nil then -- 801
				return AgentLocalAgent.abandonSession(sessionId) -- 802
			end -- 801
		end -- 801
	end -- 801
	return invalidArguments -- 800
end) -- 800
HttpServer:post("/agent/session/local/info", function(req) -- 804
	do -- 805
		local _type_0 = type(req) -- 805
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 805
		if _tab_0 then -- 805
			local sessionId -- 805
			do -- 805
				local _obj_0 = req.body -- 805
				local _type_1 = type(_obj_0) -- 805
				if "table" == _type_1 or "userdata" == _type_1 then -- 805
					sessionId = _obj_0.sessionId -- 805
				end -- 805
			end -- 805
			if sessionId ~= nil then -- 805
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 806
				return { -- 807
					success = true, -- 807
					info = info -- 807
				} -- 807
			end -- 805
		end -- 805
	end -- 805
	return invalidArguments -- 804
end) -- 804
HttpServer:post("/agent/session/continue", function(req) -- 809
	do -- 810
		local _type_0 = type(req) -- 810
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 810
		if _tab_0 then -- 810
			local sessionId -- 810
			do -- 810
				local _obj_0 = req.body -- 810
				local _type_1 = type(_obj_0) -- 810
				if "table" == _type_1 or "userdata" == _type_1 then -- 810
					sessionId = _obj_0.sessionId -- 810
				end -- 810
			end -- 810
			if sessionId ~= nil then -- 810
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 811
			end -- 810
		end -- 810
	end -- 810
	return invalidArguments -- 809
end) -- 809
HttpServer:post("/agent/session/finish-handoff", function(req) -- 813
	do -- 814
		local _type_0 = type(req) -- 814
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 814
		if _tab_0 then -- 814
			local sessionId -- 814
			do -- 814
				local _obj_0 = req.body -- 814
				local _type_1 = type(_obj_0) -- 814
				if "table" == _type_1 or "userdata" == _type_1 then -- 814
					sessionId = _obj_0.sessionId -- 814
				end -- 814
			end -- 814
			if sessionId ~= nil then -- 814
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 815
			end -- 814
		end -- 814
	end -- 814
	return invalidArguments -- 813
end) -- 813
HttpServer:post("/agent/session/resend", function(req) -- 817
	do -- 818
		local _type_0 = type(req) -- 818
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 818
		if _tab_0 then -- 818
			local sessionId -- 818
			do -- 818
				local _obj_0 = req.body -- 818
				local _type_1 = type(_obj_0) -- 818
				if "table" == _type_1 or "userdata" == _type_1 then -- 818
					sessionId = _obj_0.sessionId -- 818
				end -- 818
			end -- 818
			local messageId -- 818
			do -- 818
				local _obj_0 = req.body -- 818
				local _type_1 = type(_obj_0) -- 818
				if "table" == _type_1 or "userdata" == _type_1 then -- 818
					messageId = _obj_0.messageId -- 818
				end -- 818
			end -- 818
			local prompt -- 818
			do -- 818
				local _obj_0 = req.body -- 818
				local _type_1 = type(_obj_0) -- 818
				if "table" == _type_1 or "userdata" == _type_1 then -- 818
					prompt = _obj_0.prompt -- 818
				end -- 818
			end -- 818
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 818
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 819
			end -- 818
		end -- 818
	end -- 818
	return invalidArguments -- 817
end) -- 817
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 821
	do -- 822
		local _type_0 = type(req) -- 822
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 822
		if _tab_0 then -- 822
			local sessionId -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					sessionId = _obj_0.sessionId -- 822
				end -- 822
			end -- 822
			local questionnaireId -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					questionnaireId = _obj_0.questionnaireId -- 822
				end -- 822
			end -- 822
			local answers -- 822
			do -- 822
				local _obj_0 = req.body -- 822
				local _type_1 = type(_obj_0) -- 822
				if "table" == _type_1 or "userdata" == _type_1 then -- 822
					answers = _obj_0.answers -- 822
				end -- 822
			end -- 822
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 822
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 823
			end -- 822
		end -- 822
	end -- 822
	return invalidArguments -- 821
end) -- 821
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 825
	do -- 826
		local _type_0 = type(req) -- 826
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 826
		if _tab_0 then -- 826
			local sessionId -- 826
			do -- 826
				local _obj_0 = req.body -- 826
				local _type_1 = type(_obj_0) -- 826
				if "table" == _type_1 or "userdata" == _type_1 then -- 826
					sessionId = _obj_0.sessionId -- 826
				end -- 826
			end -- 826
			local questionnaireId -- 826
			do -- 826
				local _obj_0 = req.body -- 826
				local _type_1 = type(_obj_0) -- 826
				if "table" == _type_1 or "userdata" == _type_1 then -- 826
					questionnaireId = _obj_0.questionnaireId -- 826
				end -- 826
			end -- 826
			if sessionId ~= nil and questionnaireId ~= nil then -- 826
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 827
			end -- 826
		end -- 826
	end -- 826
	return invalidArguments -- 825
end) -- 825
HttpServer:post("/agent/task/status", function(req) -- 829
	do -- 830
		local _type_0 = type(req) -- 830
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 830
		if _tab_0 then -- 830
			local sessionId -- 830
			do -- 830
				local _obj_0 = req.body -- 830
				local _type_1 = type(_obj_0) -- 830
				if "table" == _type_1 or "userdata" == _type_1 then -- 830
					sessionId = _obj_0.sessionId -- 830
				end -- 830
			end -- 830
			if sessionId ~= nil then -- 830
				local res = AgentSession.getSession(sessionId) -- 831
				if not res.success then -- 832
					return res -- 832
				end -- 832
				local taskId = res.session.currentTaskId -- 833
				local checkpoints -- 834
				if taskId then -- 834
					checkpoints = AgentTools.listCheckpoints(taskId) -- 834
				else -- 834
					checkpoints = { } -- 834
				end -- 834
				return { -- 836
					success = true, -- 836
					session = res.session, -- 837
					relatedSessions = res.relatedSessions, -- 838
					spawnInfo = res.spawnInfo, -- 839
					messages = res.messages, -- 840
					steps = res.steps, -- 841
					checkpoints = checkpoints, -- 842
					pendingQuestionnaire = res.pendingQuestionnaire, -- 843
					hasActivePlan = res.hasActivePlan -- 844
				} -- 835
			end -- 830
		end -- 830
	end -- 830
	return invalidArguments -- 829
end) -- 829
HttpServer:post("/agent/task/running", function() -- 846
	local res = AgentSession.listRunningSessions() -- 847
	if res.success and #res.sessions == 0 then -- 848
		res.sessions = nil -- 849
	end -- 848
	return res -- 850
end) -- 846
HttpServer:post("/agent/task/stop", function(req) -- 852
	do -- 853
		local _type_0 = type(req) -- 853
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 853
		if _tab_0 then -- 853
			local sessionId -- 853
			do -- 853
				local _obj_0 = req.body -- 853
				local _type_1 = type(_obj_0) -- 853
				if "table" == _type_1 or "userdata" == _type_1 then -- 853
					sessionId = _obj_0.sessionId -- 853
				end -- 853
			end -- 853
			if sessionId ~= nil then -- 853
				return AgentSession.stopSessionTask(sessionId) -- 854
			end -- 853
		end -- 853
	end -- 853
	return invalidArguments -- 852
end) -- 852
HttpServer:post("/agent/checkpoint/list", function(req) -- 856
	do -- 857
		local _type_0 = type(req) -- 857
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 857
		if _tab_0 then -- 857
			local taskId -- 857
			do -- 857
				local _obj_0 = req.body -- 857
				local _type_1 = type(_obj_0) -- 857
				if "table" == _type_1 or "userdata" == _type_1 then -- 857
					taskId = _obj_0.taskId -- 857
				end -- 857
			end -- 857
			local sessionId -- 857
			do -- 857
				local _obj_0 = req.body -- 857
				local _type_1 = type(_obj_0) -- 857
				if "table" == _type_1 or "userdata" == _type_1 then -- 857
					sessionId = _obj_0.sessionId -- 857
				end -- 857
			end -- 857
			if sessionId ~= nil then -- 857
				if not taskId and sessionId then -- 858
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 859
				end -- 858
				if not taskId then -- 860
					return { -- 860
						success = false, -- 860
						message = "task not found" -- 860
					} -- 860
				end -- 860
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 861
				if not access.success then -- 862
					return access -- 862
				end -- 862
				return { -- 864
					success = true, -- 864
					taskId = taskId, -- 865
					checkpoints = AgentTools.listCheckpoints(taskId) -- 866
				} -- 863
			end -- 857
		end -- 857
	end -- 857
	return invalidArguments -- 856
end) -- 856
HttpServer:post("/agent/checkpoint/diff", function(req) -- 868
	do -- 869
		local _type_0 = type(req) -- 869
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 869
		if _tab_0 then -- 869
			local sessionId -- 869
			do -- 869
				local _obj_0 = req.body -- 869
				local _type_1 = type(_obj_0) -- 869
				if "table" == _type_1 or "userdata" == _type_1 then -- 869
					sessionId = _obj_0.sessionId -- 869
				end -- 869
			end -- 869
			local checkpointId -- 869
			do -- 869
				local _obj_0 = req.body -- 869
				local _type_1 = type(_obj_0) -- 869
				if "table" == _type_1 or "userdata" == _type_1 then -- 869
					checkpointId = _obj_0.checkpointId -- 869
				end -- 869
			end -- 869
			if sessionId ~= nil and checkpointId ~= nil then -- 869
				if not (checkpointId > 0) then -- 870
					return { -- 870
						success = false, -- 870
						message = "invalid checkpointId" -- 870
					} -- 870
				end -- 870
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 871
				if not access.success then -- 872
					return access -- 872
				end -- 872
				return AgentTools.getCheckpointDiff(checkpointId) -- 873
			end -- 869
		end -- 869
	end -- 869
	return invalidArguments -- 868
end) -- 868
HttpServer:post("/agent/task/diff", function(req) -- 875
	do -- 876
		local _type_0 = type(req) -- 876
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 876
		if _tab_0 then -- 876
			local sessionId -- 876
			do -- 876
				local _obj_0 = req.body -- 876
				local _type_1 = type(_obj_0) -- 876
				if "table" == _type_1 or "userdata" == _type_1 then -- 876
					sessionId = _obj_0.sessionId -- 876
				end -- 876
			end -- 876
			local taskId -- 876
			do -- 876
				local _obj_0 = req.body -- 876
				local _type_1 = type(_obj_0) -- 876
				if "table" == _type_1 or "userdata" == _type_1 then -- 876
					taskId = _obj_0.taskId -- 876
				end -- 876
			end -- 876
			if sessionId ~= nil and taskId ~= nil then -- 876
				if not (taskId > 0) then -- 877
					return { -- 877
						success = false, -- 877
						message = "invalid taskId" -- 877
					} -- 877
				end -- 877
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 878
				if not access.success then -- 879
					return access -- 879
				end -- 879
				return AgentTools.getTaskChangeSetDiff(taskId) -- 880
			end -- 876
		end -- 876
	end -- 876
	return invalidArguments -- 875
end) -- 875
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 882
	do -- 883
		local _type_0 = type(req) -- 883
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 883
		if _tab_0 then -- 883
			local sessionId -- 883
			do -- 883
				local _obj_0 = req.body -- 883
				local _type_1 = type(_obj_0) -- 883
				if "table" == _type_1 or "userdata" == _type_1 then -- 883
					sessionId = _obj_0.sessionId -- 883
				end -- 883
			end -- 883
			local checkpointId -- 883
			do -- 883
				local _obj_0 = req.body -- 883
				local _type_1 = type(_obj_0) -- 883
				if "table" == _type_1 or "userdata" == _type_1 then -- 883
					checkpointId = _obj_0.checkpointId -- 883
				end -- 883
			end -- 883
			if sessionId ~= nil and checkpointId ~= nil then -- 883
				if not (checkpointId > 0) then -- 884
					return { -- 884
						success = false, -- 884
						message = "invalid checkpointId" -- 884
					} -- 884
				end -- 884
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 885
				if not access.success then -- 886
					return access -- 886
				end -- 886
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 887
				if not rollbackRes.success then -- 888
					return rollbackRes -- 888
				end -- 888
				return { -- 890
					success = true, -- 890
					checkpointId = rollbackRes.checkpointId -- 891
				} -- 889
			end -- 883
		end -- 883
	end -- 883
	return invalidArguments -- 882
end) -- 882
HttpServer:post("/agent/task/rollback", function(req) -- 893
	do -- 894
		local _type_0 = type(req) -- 894
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 894
		if _tab_0 then -- 894
			local sessionId -- 894
			do -- 894
				local _obj_0 = req.body -- 894
				local _type_1 = type(_obj_0) -- 894
				if "table" == _type_1 or "userdata" == _type_1 then -- 894
					sessionId = _obj_0.sessionId -- 894
				end -- 894
			end -- 894
			local taskId -- 894
			do -- 894
				local _obj_0 = req.body -- 894
				local _type_1 = type(_obj_0) -- 894
				if "table" == _type_1 or "userdata" == _type_1 then -- 894
					taskId = _obj_0.taskId -- 894
				end -- 894
			end -- 894
			if sessionId ~= nil and taskId ~= nil then -- 894
				if not (taskId > 0) then -- 895
					return { -- 895
						success = false, -- 895
						message = "invalid taskId" -- 895
					} -- 895
				end -- 895
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 896
				if not access.success then -- 897
					return access -- 897
				end -- 897
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 898
				if not rollbackRes.success then -- 899
					return rollbackRes -- 899
				end -- 899
				return { -- 901
					success = true, -- 901
					taskId = rollbackRes.taskId, -- 902
					checkpointId = rollbackRes.checkpointId, -- 903
					checkpointCount = rollbackRes.checkpointCount -- 904
				} -- 900
			end -- 894
		end -- 894
	end -- 894
	return invalidArguments -- 893
end) -- 893
local getSearchPath -- 906
getSearchPath = function(file) -- 906
	do -- 907
		local dir = getProjectDirFromFile(file) -- 907
		if dir then -- 907
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 908
		end -- 907
	end -- 907
	return "" -- 906
end -- 906
local getSearchFolders -- 910
getSearchFolders = function(file) -- 910
	do -- 911
		local dir = getProjectDirFromFile(file) -- 911
		if dir then -- 911
			return { -- 913
				Path(dir, "Script"), -- 913
				dir -- 914
			} -- 912
		end -- 911
	end -- 911
	return { } -- 910
end -- 910
local disabledCheckForLua = { -- 917
	"incompatible number of returns", -- 917
	"unknown", -- 918
	"cannot index", -- 919
	"module not found", -- 920
	"don't know how to resolve", -- 921
	"ContainerItem", -- 922
	"cannot resolve a type", -- 923
	"invalid key", -- 924
	"inconsistent index type", -- 925
	"cannot use operator", -- 926
	"attempting ipairs loop", -- 927
	"expects record or nominal", -- 928
	"variable is not being assigned", -- 929
	"<invalid type>", -- 930
	"<any type>", -- 931
	"using the '#' operator", -- 932
	"can't match a record", -- 933
	"redeclaration of variable", -- 934
	"cannot apply pairs", -- 935
	"not a function", -- 936
	"to%-be%-closed" -- 937
} -- 916
local yueCheck -- 939
yueCheck = function(file, content, lax) -- 939
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 940
	if isTIC80 then -- 941
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 942
	end -- 941
	local searchPath = getSearchPath(file) -- 943
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 944
	local info = { } -- 945
	local globals = { } -- 946
	for _index_0 = 1, #checkResult do -- 947
		local _des_0 = checkResult[_index_0] -- 947
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 947
		if "error" == t then -- 948
			info[#info + 1] = { -- 949
				"syntax", -- 949
				file, -- 949
				line, -- 949
				col, -- 949
				msg -- 949
			} -- 949
		elseif "global" == t then -- 950
			globals[#globals + 1] = { -- 951
				msg, -- 951
				line, -- 951
				col -- 951
			} -- 951
		end -- 948
	end -- 947
	if luaCodes then -- 952
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 953
		if success then -- 954
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 955
			if not (lintResult == "") then -- 956
				lintResult = lintResult .. "\n" -- 956
			end -- 956
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 957
		else -- 958
			for _index_0 = 1, #lintResult do -- 958
				local _des_0 = lintResult[_index_0] -- 958
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 958
				if isTIC80 and tic80APIs[name] then -- 959
					goto _continue_0 -- 959
				end -- 959
				info[#info + 1] = { -- 960
					"syntax", -- 960
					file, -- 960
					line, -- 960
					col, -- 960
					"invalid global variable" -- 960
				} -- 960
				::_continue_0:: -- 959
			end -- 958
		end -- 954
	end -- 952
	return luaCodes, info -- 961
end -- 939
local luaCheck -- 963
luaCheck = function(file, content) -- 963
	local res, err = load(content, "check") -- 964
	if not res then -- 965
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 966
		return { -- 967
			success = false, -- 967
			info = { -- 967
				{ -- 967
					"syntax", -- 967
					file, -- 967
					tonumber(line), -- 967
					0, -- 967
					msg -- 967
				} -- 967
			} -- 967
		} -- 967
	end -- 965
	local success, info = teal.checkAsync(content, file, true, "") -- 968
	if info then -- 969
		do -- 970
			local _accum_0 = { } -- 970
			local _len_0 = 1 -- 970
			for _index_0 = 1, #info do -- 970
				local item = info[_index_0] -- 970
				local useCheck = true -- 971
				if item[1] ~= "global" and not item[5]:match("unused") then -- 972
					for _index_1 = 1, #disabledCheckForLua do -- 973
						local check = disabledCheckForLua[_index_1] -- 973
						if item[5]:match(check) then -- 974
							useCheck = false -- 975
						end -- 974
					end -- 973
				end -- 972
				if not useCheck then -- 976
					goto _continue_0 -- 976
				end -- 976
				do -- 977
					local _exp_0 = item[1] -- 977
					if "global" == _exp_0 then -- 978
						item[1] = "syntax" -- 979
					elseif "type" == _exp_0 then -- 980
						item[1] = "warning" -- 981
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 982
						goto _continue_0 -- 983
					end -- 977
				end -- 977
				_accum_0[_len_0] = item -- 984
				_len_0 = _len_0 + 1 -- 971
				::_continue_0:: -- 971
			end -- 970
			info = _accum_0 -- 970
		end -- 970
		if #info == 0 then -- 985
			info = nil -- 986
			success = true -- 987
		end -- 985
	end -- 969
	return { -- 988
		success = success, -- 988
		info = info -- 988
	} -- 988
end -- 963
local luaCheckWithLineInfo -- 990
luaCheckWithLineInfo = function(file, luaCodes) -- 990
	local res = luaCheck(file, luaCodes) -- 991
	local info = { } -- 992
	if not res.success then -- 993
		local current = 1 -- 994
		local lastLine = 1 -- 995
		local lineMap = { } -- 996
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 997
			local num = lineCode:match("--%s*(%d+)%s*$") -- 998
			if num then -- 999
				lastLine = tonumber(num) -- 1000
			end -- 999
			lineMap[current] = lastLine -- 1001
			current = current + 1 -- 1002
		end -- 997
		local _list_0 = res.info -- 1003
		for _index_0 = 1, #_list_0 do -- 1003
			local item = _list_0[_index_0] -- 1003
			item[3] = lineMap[item[3]] or 0 -- 1004
			item[4] = 0 -- 1005
			info[#info + 1] = item -- 1006
		end -- 1003
		return false, info -- 1007
	end -- 993
	return true, info -- 1008
end -- 990
local getCompiledYueLine -- 1010
getCompiledYueLine = function(content, line, row, file, lax) -- 1010
	local luaCodes = yueCheck(file, content, lax) -- 1011
	if not luaCodes then -- 1012
		return nil -- 1012
	end -- 1012
	local current = 1 -- 1013
	local lastLine = 1 -- 1014
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1015
	local targetRow = nil -- 1016
	local lineMap = { } -- 1017
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1018
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1019
		if num then -- 1020
			lastLine = tonumber(num) -- 1020
		end -- 1020
		lineMap[current] = lastLine -- 1021
		if row <= lastLine and not targetRow then -- 1022
			targetRow = current -- 1023
			break -- 1024
		end -- 1022
		current = current + 1 -- 1025
	end -- 1018
	targetRow = current -- 1026
	if targetLine and targetRow then -- 1027
		return luaCodes, targetLine, targetRow, lineMap -- 1028
	else -- 1030
		return nil -- 1030
	end -- 1027
end -- 1010
local godotCheckAsync -- 1032
godotCheckAsync = function(file, content, coalesce) -- 1032
	if coalesce == nil then -- 1032
		coalesce = true -- 1032
	end -- 1032
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1033
		return { -- 1033
			success = false, -- 1033
			info = { -- 1033
				{ -- 1033
					"syntax", -- 1033
					tostring(file), -- 1033
					1, -- 1033
					0, -- 1033
					"Invalid Godot check request" -- 1033
				} -- 1033
			} -- 1033
		} -- 1033
	end -- 1033
	local releaseAgent = AgentHost.acquire() -- 1034
	local _ <close> = setmetatable({ }, { -- 1035
		__close = function() -- 1035
			return releaseAgent() -- 1035
		end -- 1035
	}) -- 1035
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1036
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1037
	if not project then -- 1038
		return { -- 1038
			success = false, -- 1038
			info = { -- 1038
				{ -- 1038
					"syntax", -- 1038
					file, -- 1038
					1, -- 1038
					0, -- 1038
					"Godot file does not belong to a project with project.godot" -- 1038
				} -- 1038
			} -- 1038
		} -- 1038
	end -- 1038
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1039
	local result -- 1040
	local onFulfilled -- 1041
	onFulfilled = function(_, value) -- 1041
		result = value -- 1041
	end -- 1041
	local onRejected -- 1042
	onRejected = function(_, err) -- 1042
		result = { -- 1042
			success = false, -- 1042
			info = { -- 1042
				{ -- 1042
					"tool", -- 1042
					file, -- 1042
					1, -- 1042
					0, -- 1042
					tostring(err) -- 1042
				} -- 1042
			} -- 1042
		} -- 1042
	end -- 1042
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1043
	promise["then"](promise, onFulfilled, onRejected) -- 1044
	wait(function() -- 1045
		return result ~= nil -- 1045
	end) -- 1045
	return result -- 1046
end -- 1032
HttpServer:postSchedule("/check", function(req) -- 1048
	do -- 1049
		local _type_0 = type(req) -- 1049
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1049
		if _tab_0 then -- 1049
			local file -- 1049
			do -- 1049
				local _obj_0 = req.body -- 1049
				local _type_1 = type(_obj_0) -- 1049
				if "table" == _type_1 or "userdata" == _type_1 then -- 1049
					file = _obj_0.file -- 1049
				end -- 1049
			end -- 1049
			local content -- 1049
			do -- 1049
				local _obj_0 = req.body -- 1049
				local _type_1 = type(_obj_0) -- 1049
				if "table" == _type_1 or "userdata" == _type_1 then -- 1049
					content = _obj_0.content -- 1049
				end -- 1049
			end -- 1049
			if file ~= nil and content ~= nil then -- 1049
				local ext = Path:getExt(file) -- 1050
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1051
					return godotCheckAsync(file, content) -- 1052
				elseif "tl" == ext then -- 1053
					local searchPath = getSearchPath(file) -- 1054
					do -- 1055
						local isTIC80 = CheckTIC80Code(content) -- 1055
						if isTIC80 then -- 1055
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1056
						end -- 1055
					end -- 1055
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1057
					return { -- 1058
						success = success, -- 1058
						info = info -- 1058
					} -- 1058
				elseif "lua" == ext then -- 1059
					do -- 1060
						local isTIC80 = CheckTIC80Code(content) -- 1060
						if isTIC80 then -- 1060
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1061
						end -- 1060
					end -- 1060
					return luaCheck(file, content) -- 1062
				elseif "yue" == ext then -- 1063
					local luaCodes, info = yueCheck(file, content, false) -- 1064
					local success = luaCodes ~= nil -- 1065
					if luaCodes then -- 1066
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1067
						do -- 1068
							local _tab_1 = { } -- 1068
							local _idx_0 = #_tab_1 + 1 -- 1068
							for _index_0 = 1, #info do -- 1068
								local _value_0 = info[_index_0] -- 1068
								_tab_1[_idx_0] = _value_0 -- 1068
								_idx_0 = _idx_0 + 1 -- 1068
							end -- 1068
							local _idx_1 = #_tab_1 + 1 -- 1068
							for _index_0 = 1, #luaInfo do -- 1068
								local _value_0 = luaInfo[_index_0] -- 1068
								_tab_1[_idx_1] = _value_0 -- 1068
								_idx_1 = _idx_1 + 1 -- 1068
							end -- 1068
							info = _tab_1 -- 1068
						end -- 1068
						success = success and luaSuccess -- 1069
					end -- 1066
					if #info > 0 then -- 1070
						return { -- 1071
							success = success, -- 1071
							info = info -- 1071
						} -- 1071
					else -- 1073
						return { -- 1073
							success = success -- 1073
						} -- 1073
					end -- 1070
				elseif "xml" == ext then -- 1074
					local success, result = xml.check(content) -- 1075
					if success then -- 1076
						local info -- 1077
						success, info = luaCheckWithLineInfo(file, result) -- 1077
						if #info > 0 then -- 1078
							return { -- 1079
								success = success, -- 1079
								info = info -- 1079
							} -- 1079
						else -- 1081
							return { -- 1081
								success = success -- 1081
							} -- 1081
						end -- 1078
					else -- 1083
						local info -- 1083
						do -- 1083
							local _accum_0 = { } -- 1083
							local _len_0 = 1 -- 1083
							for _index_0 = 1, #result do -- 1083
								local _des_0 = result[_index_0] -- 1083
								local row, err = _des_0[1], _des_0[2] -- 1083
								_accum_0[_len_0] = { -- 1084
									"syntax", -- 1084
									file, -- 1084
									row, -- 1084
									0, -- 1084
									err -- 1084
								} -- 1084
								_len_0 = _len_0 + 1 -- 1084
							end -- 1083
							info = _accum_0 -- 1083
						end -- 1083
						return { -- 1085
							success = false, -- 1085
							info = info -- 1085
						} -- 1085
					end -- 1076
				end -- 1051
			end -- 1049
		end -- 1049
	end -- 1049
	return { -- 1048
		success = true -- 1048
	} -- 1048
end) -- 1048
HttpServer:post("/body/parse", function(req) -- 1087
	do -- 1088
		local _type_0 = type(req) -- 1088
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1088
		if _tab_0 then -- 1088
			local file -- 1088
			do -- 1088
				local _obj_0 = req.body -- 1088
				local _type_1 = type(_obj_0) -- 1088
				if "table" == _type_1 or "userdata" == _type_1 then -- 1088
					file = _obj_0.file -- 1088
				end -- 1088
			end -- 1088
			local content -- 1088
			do -- 1088
				local _obj_0 = req.body -- 1088
				local _type_1 = type(_obj_0) -- 1088
				if "table" == _type_1 or "userdata" == _type_1 then -- 1088
					content = _obj_0.content -- 1088
				end -- 1088
			end -- 1088
			if file ~= nil and content ~= nil then -- 1088
				if not (file:sub(-6) == ".b.lua") then -- 1089
					return { -- 1090
						success = false, -- 1090
						phase = "request", -- 1090
						message = "only .b.lua files can be converted" -- 1090
					} -- 1090
				end -- 1089
				local loader, err = load("_ENV = {}\n" .. content) -- 1091
				if not loader then -- 1092
					return { -- 1093
						success = false, -- 1093
						phase = "parse", -- 1093
						message = tostring(err) -- 1093
					} -- 1093
				end -- 1092
				local ok, data = pcall(loader) -- 1094
				if not ok then -- 1095
					return { -- 1096
						success = false, -- 1096
						phase = "execute", -- 1096
						message = tostring(data) -- 1096
					} -- 1096
				end -- 1095
				if not ("table" == type(data) and data[1] == "Array") then -- 1097
					return { -- 1098
						success = false, -- 1098
						phase = "validate", -- 1098
						message = "body lua root must be {\"Array\", ...}" -- 1098
					} -- 1098
				end -- 1097
				local text, jsonErr = json.encode(data, false, true) -- 1099
				if not text then -- 1100
					return { -- 1101
						success = false, -- 1101
						phase = "encode", -- 1101
						message = tostring(jsonErr) -- 1101
					} -- 1101
				end -- 1100
				return { -- 1102
					success = true, -- 1102
					json = text -- 1102
				} -- 1102
			end -- 1088
		end -- 1088
	end -- 1088
	return { -- 1087
		success = false, -- 1087
		phase = "request", -- 1087
		message = "invalid request" -- 1087
	} -- 1087
end) -- 1087
local updateInferedDesc -- 1104
updateInferedDesc = function(infered) -- 1104
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1105
		return -- 1105
	end -- 1105
	local key, row = infered.key, infered.row -- 1106
	local codes = Content:loadAsync(key) -- 1107
	if codes then -- 1107
		local comments = { } -- 1108
		local line = 0 -- 1109
		local skipping = false -- 1110
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1111
			line = line + 1 -- 1112
			if line >= row then -- 1113
				break -- 1113
			end -- 1113
			if lineCode:match("^%s*%-%- @") then -- 1114
				skipping = true -- 1115
				goto _continue_0 -- 1116
			end -- 1114
			local result = lineCode:match("^%s*%-%- (.+)") -- 1117
			if result then -- 1117
				if not skipping then -- 1118
					comments[#comments + 1] = result -- 1118
				end -- 1118
			elseif #comments > 0 then -- 1119
				comments = { } -- 1120
				skipping = false -- 1121
			end -- 1117
			::_continue_0:: -- 1112
		end -- 1111
		infered.doc = table.concat(comments, "\n") -- 1122
	end -- 1107
end -- 1104
HttpServer:postSchedule("/infer", function(req) -- 1124
	do -- 1125
		local _type_0 = type(req) -- 1125
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1125
		if _tab_0 then -- 1125
			local lang -- 1125
			do -- 1125
				local _obj_0 = req.body -- 1125
				local _type_1 = type(_obj_0) -- 1125
				if "table" == _type_1 or "userdata" == _type_1 then -- 1125
					lang = _obj_0.lang -- 1125
				end -- 1125
			end -- 1125
			local file -- 1125
			do -- 1125
				local _obj_0 = req.body -- 1125
				local _type_1 = type(_obj_0) -- 1125
				if "table" == _type_1 or "userdata" == _type_1 then -- 1125
					file = _obj_0.file -- 1125
				end -- 1125
			end -- 1125
			local content -- 1125
			do -- 1125
				local _obj_0 = req.body -- 1125
				local _type_1 = type(_obj_0) -- 1125
				if "table" == _type_1 or "userdata" == _type_1 then -- 1125
					content = _obj_0.content -- 1125
				end -- 1125
			end -- 1125
			local line -- 1125
			do -- 1125
				local _obj_0 = req.body -- 1125
				local _type_1 = type(_obj_0) -- 1125
				if "table" == _type_1 or "userdata" == _type_1 then -- 1125
					line = _obj_0.line -- 1125
				end -- 1125
			end -- 1125
			local row -- 1125
			do -- 1125
				local _obj_0 = req.body -- 1125
				local _type_1 = type(_obj_0) -- 1125
				if "table" == _type_1 or "userdata" == _type_1 then -- 1125
					row = _obj_0.row -- 1125
				end -- 1125
			end -- 1125
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1125
				local searchPath = getSearchPath(file) -- 1126
				if "tl" == lang or "lua" == lang then -- 1127
					if CheckTIC80Code(content) then -- 1128
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1129
					end -- 1128
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1130
					if (infered ~= nil) then -- 1131
						updateInferedDesc(infered) -- 1132
						return { -- 1133
							success = true, -- 1133
							infered = infered -- 1133
						} -- 1133
					end -- 1131
				elseif "yue" == lang then -- 1134
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1135
					if not luaCodes then -- 1136
						return { -- 1136
							success = false -- 1136
						} -- 1136
					end -- 1136
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1137
					if (infered ~= nil) then -- 1138
						local col -- 1139
						file, row, col = infered.file, infered.row, infered.col -- 1139
						if file == "" and row > 0 and col > 0 then -- 1140
							infered.row = lineMap[row] or 0 -- 1141
							infered.col = 0 -- 1142
						end -- 1140
						updateInferedDesc(infered) -- 1143
						return { -- 1144
							success = true, -- 1144
							infered = infered -- 1144
						} -- 1144
					end -- 1138
				end -- 1127
			end -- 1125
		end -- 1125
	end -- 1125
	return { -- 1124
		success = false -- 1124
	} -- 1124
end) -- 1124
local _anon_func_3 = function(doc) -- 1205
	local _accum_0 = { } -- 1205
	local _len_0 = 1 -- 1205
	local _list_0 = doc.params -- 1205
	for _index_0 = 1, #_list_0 do -- 1205
		local param = _list_0[_index_0] -- 1205
		_accum_0[_len_0] = param.name -- 1205
		_len_0 = _len_0 + 1 -- 1205
	end -- 1205
	return _accum_0 -- 1205
end -- 1205
local getParamDocs -- 1146
getParamDocs = function(signatures) -- 1146
	if not (signatures and #signatures > 0) then -- 1147
		return nil -- 1147
	end -- 1147
	local docs = { } -- 1148
	do -- 1149
		local codes = Content:loadAsync(signatures[1].file) -- 1149
		if codes then -- 1149
			local comments = { } -- 1150
			local params = { } -- 1151
			local line = 0 -- 1152
			local returnType = nil -- 1153
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1154
				line = line + 1 -- 1155
				local needBreak = true -- 1156
				for i, _des_0 in ipairs(signatures) do -- 1157
					local row = _des_0.row -- 1157
					if line >= row and not (docs[i] ~= nil) then -- 1158
						if #comments > 0 or #params > 0 or returnType then -- 1159
							docs[i] = { -- 1161
								doc = table.concat(comments, "  \n"), -- 1161
								returnType = returnType -- 1162
							} -- 1160
							if #params > 0 then -- 1164
								docs[i].params = params -- 1164
							end -- 1164
						else -- 1166
							docs[i] = false -- 1166
						end -- 1159
					end -- 1158
					if not docs[i] then -- 1167
						needBreak = false -- 1167
					end -- 1167
				end -- 1157
				if needBreak then -- 1168
					break -- 1168
				end -- 1168
				local result = lineCode:match("%s*%-%- (.+)") -- 1169
				if result then -- 1169
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1170
					if not name then -- 1171
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1172
					end -- 1171
					if name then -- 1173
						local pname = name -- 1174
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1175
							pname = pname .. "?" -- 1175
						end -- 1175
						params[#params + 1] = { -- 1177
							name = tostring(pname) .. ": " .. tostring(typ), -- 1177
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1178
						} -- 1176
					else -- 1181
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1181
						if typ then -- 1181
							if returnType then -- 1182
								returnType = returnType .. ", " .. typ -- 1183
							else -- 1185
								returnType = typ -- 1185
							end -- 1182
							result = result:gsub("@return", "**return:**") -- 1186
						end -- 1181
						comments[#comments + 1] = result -- 1187
					end -- 1173
				elseif #comments > 0 then -- 1188
					comments = { } -- 1189
					params = { } -- 1190
					returnType = nil -- 1191
				end -- 1169
			end -- 1154
		end -- 1149
	end -- 1149
	local results = { } -- 1192
	for i, signature in ipairs(signatures) do -- 1193
		local item = { -- 1195
			desc = signature.desc, -- 1195
			doc = "", -- 1196
			file = signature.file, -- 1197
			row = signature.row, -- 1198
			col = signature.col -- 1199
		} -- 1194
		do -- 1201
			local doc = docs[i] -- 1201
			if doc then -- 1201
				item.doc = doc.doc -- 1202
				if doc.params then -- 1203
					item.params = doc.params -- 1204
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1205
				elseif doc.returnType then -- 1206
					item.desc = "function()" -- 1207
				end -- 1203
				if doc.returnType then -- 1208
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1208
				end -- 1208
			end -- 1201
		end -- 1201
		results[#results + 1] = item -- 1209
	end -- 1193
	return results -- 1210
end -- 1146
HttpServer:postSchedule("/signature", function(req) -- 1212
	do -- 1213
		local _type_0 = type(req) -- 1213
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1213
		if _tab_0 then -- 1213
			local lang -- 1213
			do -- 1213
				local _obj_0 = req.body -- 1213
				local _type_1 = type(_obj_0) -- 1213
				if "table" == _type_1 or "userdata" == _type_1 then -- 1213
					lang = _obj_0.lang -- 1213
				end -- 1213
			end -- 1213
			local file -- 1213
			do -- 1213
				local _obj_0 = req.body -- 1213
				local _type_1 = type(_obj_0) -- 1213
				if "table" == _type_1 or "userdata" == _type_1 then -- 1213
					file = _obj_0.file -- 1213
				end -- 1213
			end -- 1213
			local content -- 1213
			do -- 1213
				local _obj_0 = req.body -- 1213
				local _type_1 = type(_obj_0) -- 1213
				if "table" == _type_1 or "userdata" == _type_1 then -- 1213
					content = _obj_0.content -- 1213
				end -- 1213
			end -- 1213
			local line -- 1213
			do -- 1213
				local _obj_0 = req.body -- 1213
				local _type_1 = type(_obj_0) -- 1213
				if "table" == _type_1 or "userdata" == _type_1 then -- 1213
					line = _obj_0.line -- 1213
				end -- 1213
			end -- 1213
			local row -- 1213
			do -- 1213
				local _obj_0 = req.body -- 1213
				local _type_1 = type(_obj_0) -- 1213
				if "table" == _type_1 or "userdata" == _type_1 then -- 1213
					row = _obj_0.row -- 1213
				end -- 1213
			end -- 1213
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1213
				local searchPath = getSearchPath(file) -- 1214
				if "tl" == lang or "lua" == lang then -- 1215
					if CheckTIC80Code(content) then -- 1216
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1217
					end -- 1216
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1218
					if signatures then -- 1218
						signatures = getParamDocs(signatures) -- 1219
						if signatures then -- 1219
							return { -- 1220
								success = true, -- 1220
								signatures = signatures -- 1220
							} -- 1220
						end -- 1219
					end -- 1218
				elseif "yue" == lang then -- 1221
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1222
					if not luaCodes then -- 1223
						return { -- 1223
							success = false -- 1223
						} -- 1223
					end -- 1223
					do -- 1224
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1224
						if chainOp then -- 1224
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1225
							if withVar then -- 1225
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1226
							end -- 1225
						end -- 1224
					end -- 1224
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1227
					if signatures then -- 1227
						signatures = getParamDocs(signatures) -- 1228
						if signatures then -- 1228
							return { -- 1229
								success = true, -- 1229
								signatures = signatures -- 1229
							} -- 1229
						end -- 1228
					else -- 1230
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1230
						if signatures then -- 1230
							signatures = getParamDocs(signatures) -- 1231
							if signatures then -- 1231
								return { -- 1232
									success = true, -- 1232
									signatures = signatures -- 1232
								} -- 1232
							end -- 1231
						end -- 1230
					end -- 1227
				end -- 1215
			end -- 1213
		end -- 1213
	end -- 1213
	return { -- 1212
		success = false -- 1212
	} -- 1212
end) -- 1212
local luaKeywords = { -- 1235
	'and', -- 1235
	'break', -- 1236
	'do', -- 1237
	'else', -- 1238
	'elseif', -- 1239
	'end', -- 1240
	'false', -- 1241
	'for', -- 1242
	'function', -- 1243
	'goto', -- 1244
	'if', -- 1245
	'in', -- 1246
	'local', -- 1247
	'nil', -- 1248
	'not', -- 1249
	'or', -- 1250
	'repeat', -- 1251
	'return', -- 1252
	'then', -- 1253
	'true', -- 1254
	'until', -- 1255
	'while' -- 1256
} -- 1234
local tealKeywords = { -- 1260
	'record', -- 1260
	'as', -- 1261
	'is', -- 1262
	'type', -- 1263
	'embed', -- 1264
	'enum', -- 1265
	'global', -- 1266
	'any', -- 1267
	'boolean', -- 1268
	'integer', -- 1269
	'number', -- 1270
	'string', -- 1271
	'thread' -- 1272
} -- 1259
local yueKeywords = { -- 1276
	"and", -- 1276
	"break", -- 1277
	"do", -- 1278
	"else", -- 1279
	"elseif", -- 1280
	"false", -- 1281
	"for", -- 1282
	"goto", -- 1283
	"if", -- 1284
	"in", -- 1285
	"local", -- 1286
	"nil", -- 1287
	"not", -- 1288
	"or", -- 1289
	"repeat", -- 1290
	"return", -- 1291
	"then", -- 1292
	"true", -- 1293
	"until", -- 1294
	"while", -- 1295
	"as", -- 1296
	"class", -- 1297
	"continue", -- 1298
	"export", -- 1299
	"extends", -- 1300
	"from", -- 1301
	"global", -- 1302
	"import", -- 1303
	"macro", -- 1304
	"switch", -- 1305
	"try", -- 1306
	"unless", -- 1307
	"using", -- 1308
	"when", -- 1309
	"with" -- 1310
} -- 1275
local _anon_func_4 = function(f) -- 1346
	local _val_0 = Path:getExt(f) -- 1346
	return "ttf" == _val_0 or "otf" == _val_0 -- 1346
end -- 1346
local _anon_func_5 = function(suggestions) -- 1372
	local _tbl_0 = { } -- 1372
	for _index_0 = 1, #suggestions do -- 1372
		local item = suggestions[_index_0] -- 1372
		_tbl_0[item[1] .. item[2]] = item -- 1372
	end -- 1372
	return _tbl_0 -- 1372
end -- 1372
HttpServer:postSchedule("/complete", function(req) -- 1313
	do -- 1314
		local _type_0 = type(req) -- 1314
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1314
		if _tab_0 then -- 1314
			local lang -- 1314
			do -- 1314
				local _obj_0 = req.body -- 1314
				local _type_1 = type(_obj_0) -- 1314
				if "table" == _type_1 or "userdata" == _type_1 then -- 1314
					lang = _obj_0.lang -- 1314
				end -- 1314
			end -- 1314
			local file -- 1314
			do -- 1314
				local _obj_0 = req.body -- 1314
				local _type_1 = type(_obj_0) -- 1314
				if "table" == _type_1 or "userdata" == _type_1 then -- 1314
					file = _obj_0.file -- 1314
				end -- 1314
			end -- 1314
			local content -- 1314
			do -- 1314
				local _obj_0 = req.body -- 1314
				local _type_1 = type(_obj_0) -- 1314
				if "table" == _type_1 or "userdata" == _type_1 then -- 1314
					content = _obj_0.content -- 1314
				end -- 1314
			end -- 1314
			local line -- 1314
			do -- 1314
				local _obj_0 = req.body -- 1314
				local _type_1 = type(_obj_0) -- 1314
				if "table" == _type_1 or "userdata" == _type_1 then -- 1314
					line = _obj_0.line -- 1314
				end -- 1314
			end -- 1314
			local row -- 1314
			do -- 1314
				local _obj_0 = req.body -- 1314
				local _type_1 = type(_obj_0) -- 1314
				if "table" == _type_1 or "userdata" == _type_1 then -- 1314
					row = _obj_0.row -- 1314
				end -- 1314
			end -- 1314
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1314
				local searchPath = getSearchPath(file) -- 1315
				repeat -- 1316
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1317
					if lang == "yue" then -- 1318
						if not item then -- 1319
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1319
						end -- 1319
						if not item then -- 1320
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1320
						end -- 1320
					end -- 1318
					local searchType = nil -- 1321
					if not item then -- 1322
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1323
						if lang == "yue" then -- 1324
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1325
						end -- 1324
						if (item ~= nil) then -- 1326
							searchType = "Image" -- 1326
						end -- 1326
					end -- 1322
					if not item then -- 1327
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1328
						if lang == "yue" then -- 1329
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1330
						end -- 1329
						if (item ~= nil) then -- 1331
							searchType = "Font" -- 1331
						end -- 1331
					end -- 1327
					if not item then -- 1332
						break -- 1332
					end -- 1332
					local searchPaths = Content.searchPaths -- 1333
					local _list_0 = getSearchFolders(file) -- 1334
					for _index_0 = 1, #_list_0 do -- 1334
						local folder = _list_0[_index_0] -- 1334
						searchPaths[#searchPaths + 1] = folder -- 1335
					end -- 1334
					if searchType then -- 1336
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1336
					end -- 1336
					local tokens -- 1337
					do -- 1337
						local _accum_0 = { } -- 1337
						local _len_0 = 1 -- 1337
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1337
							_accum_0[_len_0] = mod -- 1337
							_len_0 = _len_0 + 1 -- 1337
						end -- 1337
						tokens = _accum_0 -- 1337
					end -- 1337
					local suggestions = { } -- 1338
					for _index_0 = 1, #searchPaths do -- 1339
						local path = searchPaths[_index_0] -- 1339
						local sPath = Path(path, table.unpack(tokens)) -- 1340
						if not Content:exist(sPath) then -- 1341
							goto _continue_0 -- 1341
						end -- 1341
						if searchType == "Font" then -- 1342
							local fontPath = Path(sPath, "Font") -- 1343
							if Content:exist(fontPath) then -- 1344
								local _list_1 = Content:getFiles(fontPath) -- 1345
								for _index_1 = 1, #_list_1 do -- 1345
									local f = _list_1[_index_1] -- 1345
									if _anon_func_4(f) then -- 1346
										if "." == f:sub(1, 1) then -- 1347
											goto _continue_1 -- 1347
										end -- 1347
										suggestions[#suggestions + 1] = { -- 1348
											Path:getName(f), -- 1348
											"font", -- 1348
											"field" -- 1348
										} -- 1348
									end -- 1346
									::_continue_1:: -- 1346
								end -- 1345
							end -- 1344
						end -- 1342
						local _list_1 = Content:getFiles(sPath) -- 1349
						for _index_1 = 1, #_list_1 do -- 1349
							local f = _list_1[_index_1] -- 1349
							if "Image" == searchType then -- 1350
								do -- 1351
									local _exp_0 = Path:getExt(f) -- 1351
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1351
										if "." == f:sub(1, 1) then -- 1352
											goto _continue_2 -- 1352
										end -- 1352
										suggestions[#suggestions + 1] = { -- 1353
											f, -- 1353
											"image", -- 1353
											"field" -- 1353
										} -- 1353
									end -- 1351
								end -- 1351
								goto _continue_2 -- 1354
							elseif "Font" == searchType then -- 1355
								do -- 1356
									local _exp_0 = Path:getExt(f) -- 1356
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1356
										if "." == f:sub(1, 1) then -- 1357
											goto _continue_2 -- 1357
										end -- 1357
										suggestions[#suggestions + 1] = { -- 1358
											f, -- 1358
											"font", -- 1358
											"field" -- 1358
										} -- 1358
									end -- 1356
								end -- 1356
								goto _continue_2 -- 1359
							end -- 1350
							local _exp_0 = Path:getExt(f) -- 1360
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1360
								local name = Path:getName(f) -- 1361
								if "d" == Path:getExt(name) then -- 1362
									goto _continue_2 -- 1362
								end -- 1362
								if "." == name:sub(1, 1) then -- 1363
									goto _continue_2 -- 1363
								end -- 1363
								suggestions[#suggestions + 1] = { -- 1364
									name, -- 1364
									"module", -- 1364
									"field" -- 1364
								} -- 1364
							end -- 1360
							::_continue_2:: -- 1350
						end -- 1349
						local _list_2 = Content:getDirs(sPath) -- 1365
						for _index_1 = 1, #_list_2 do -- 1365
							local dir = _list_2[_index_1] -- 1365
							if "." == dir:sub(1, 1) then -- 1366
								goto _continue_3 -- 1366
							end -- 1366
							suggestions[#suggestions + 1] = { -- 1367
								dir, -- 1367
								"folder", -- 1367
								"variable" -- 1367
							} -- 1367
							::_continue_3:: -- 1366
						end -- 1365
						::_continue_0:: -- 1340
					end -- 1339
					if item == "" and not searchType then -- 1368
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1369
						for _index_0 = 1, #_list_1 do -- 1369
							local _des_0 = _list_1[_index_0] -- 1369
							local name = _des_0[1] -- 1369
							suggestions[#suggestions + 1] = { -- 1370
								name, -- 1370
								"dora module", -- 1370
								"function" -- 1370
							} -- 1370
						end -- 1369
					end -- 1368
					if #suggestions > 0 then -- 1371
						do -- 1372
							local _accum_0 = { } -- 1372
							local _len_0 = 1 -- 1372
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1372
								_accum_0[_len_0] = v -- 1372
								_len_0 = _len_0 + 1 -- 1372
							end -- 1372
							suggestions = _accum_0 -- 1372
						end -- 1372
						return { -- 1373
							success = true, -- 1373
							suggestions = suggestions -- 1373
						} -- 1373
					else -- 1375
						return { -- 1375
							success = false -- 1375
						} -- 1375
					end -- 1371
				until true -- 1316
				if "tl" == lang or "lua" == lang then -- 1377
					do -- 1378
						local isTIC80 = CheckTIC80Code(content) -- 1378
						if isTIC80 then -- 1378
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1379
						end -- 1378
					end -- 1378
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1380
					if not line:match("[%.:]$") then -- 1381
						local checkSet -- 1382
						do -- 1382
							local _tbl_0 = { } -- 1382
							for _index_0 = 1, #suggestions do -- 1382
								local _des_0 = suggestions[_index_0] -- 1382
								local name = _des_0[1] -- 1382
								_tbl_0[name] = true -- 1382
							end -- 1382
							checkSet = _tbl_0 -- 1382
						end -- 1382
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1383
						for _index_0 = 1, #_list_0 do -- 1383
							local item = _list_0[_index_0] -- 1383
							if not checkSet[item[1]] then -- 1384
								suggestions[#suggestions + 1] = item -- 1384
							end -- 1384
						end -- 1383
						for _index_0 = 1, #luaKeywords do -- 1385
							local word = luaKeywords[_index_0] -- 1385
							suggestions[#suggestions + 1] = { -- 1386
								word, -- 1386
								"keyword", -- 1386
								"keyword" -- 1386
							} -- 1386
						end -- 1385
						if lang == "tl" then -- 1387
							for _index_0 = 1, #tealKeywords do -- 1388
								local word = tealKeywords[_index_0] -- 1388
								suggestions[#suggestions + 1] = { -- 1389
									word, -- 1389
									"keyword", -- 1389
									"keyword" -- 1389
								} -- 1389
							end -- 1388
						end -- 1387
					end -- 1381
					if #suggestions > 0 then -- 1390
						return { -- 1391
							success = true, -- 1391
							suggestions = suggestions -- 1391
						} -- 1391
					end -- 1390
				elseif "yue" == lang then -- 1392
					local suggestions = { } -- 1393
					local gotGlobals = false -- 1394
					do -- 1395
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1395
						if luaCodes then -- 1395
							gotGlobals = true -- 1396
							do -- 1397
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1397
								if chainOp then -- 1397
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1398
									if not withVar then -- 1399
										return { -- 1399
											success = false -- 1399
										} -- 1399
									end -- 1399
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1400
								elseif line:match("^([%.\\])$") then -- 1401
									return { -- 1402
										success = false -- 1402
									} -- 1402
								end -- 1397
							end -- 1397
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1403
							for _index_0 = 1, #_list_0 do -- 1403
								local item = _list_0[_index_0] -- 1403
								suggestions[#suggestions + 1] = item -- 1403
							end -- 1403
							if #suggestions == 0 then -- 1404
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1405
								for _index_0 = 1, #_list_1 do -- 1405
									local item = _list_1[_index_0] -- 1405
									suggestions[#suggestions + 1] = item -- 1405
								end -- 1405
							end -- 1404
						end -- 1395
					end -- 1395
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1406
						local checkSet -- 1407
						do -- 1407
							local _tbl_0 = { } -- 1407
							for _index_0 = 1, #suggestions do -- 1407
								local _des_0 = suggestions[_index_0] -- 1407
								local name = _des_0[1] -- 1407
								_tbl_0[name] = true -- 1407
							end -- 1407
							checkSet = _tbl_0 -- 1407
						end -- 1407
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1408
						for _index_0 = 1, #_list_0 do -- 1408
							local item = _list_0[_index_0] -- 1408
							if not checkSet[item[1]] then -- 1409
								suggestions[#suggestions + 1] = item -- 1409
							end -- 1409
						end -- 1408
						if not gotGlobals then -- 1410
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1411
							for _index_0 = 1, #_list_1 do -- 1411
								local item = _list_1[_index_0] -- 1411
								if not checkSet[item[1]] then -- 1412
									suggestions[#suggestions + 1] = item -- 1412
								end -- 1412
							end -- 1411
						end -- 1410
						for _index_0 = 1, #yueKeywords do -- 1413
							local word = yueKeywords[_index_0] -- 1413
							if not checkSet[word] then -- 1414
								suggestions[#suggestions + 1] = { -- 1415
									word, -- 1415
									"keyword", -- 1415
									"keyword" -- 1415
								} -- 1415
							end -- 1414
						end -- 1413
					end -- 1406
					if #suggestions > 0 then -- 1416
						return { -- 1417
							success = true, -- 1417
							suggestions = suggestions -- 1417
						} -- 1417
					end -- 1416
				elseif "xml" == lang then -- 1418
					local items = xml.complete(content) -- 1419
					if #items > 0 then -- 1420
						local suggestions -- 1421
						do -- 1421
							local _accum_0 = { } -- 1421
							local _len_0 = 1 -- 1421
							for _index_0 = 1, #items do -- 1421
								local _des_0 = items[_index_0] -- 1421
								local label, insertText = _des_0[1], _des_0[2] -- 1421
								_accum_0[_len_0] = { -- 1422
									label, -- 1422
									insertText, -- 1422
									"field" -- 1422
								} -- 1422
								_len_0 = _len_0 + 1 -- 1422
							end -- 1421
							suggestions = _accum_0 -- 1421
						end -- 1421
						return { -- 1423
							success = true, -- 1423
							suggestions = suggestions -- 1423
						} -- 1423
					end -- 1420
				end -- 1377
			end -- 1314
		end -- 1314
	end -- 1314
	return { -- 1313
		success = false -- 1313
	} -- 1313
end) -- 1313
local getUploadFilename -- 1425
getUploadFilename = function(req, multipartFilename) -- 1425
	local filename = req.params.name -- 1426
	if not (type(filename) == "string" and filename ~= "") then -- 1427
		filename = multipartFilename -- 1427
	end -- 1427
	if not (type(filename) == "string" and filename ~= "") then -- 1428
		return -- 1428
	end -- 1428
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1431
		return -- 1431
	end -- 1431
	local parts -- 1432
	do -- 1432
		local _accum_0 = { } -- 1432
		local _len_0 = 1 -- 1432
		for part in filename:gmatch("[^/]+") do -- 1432
			_accum_0[_len_0] = part -- 1432
			_len_0 = _len_0 + 1 -- 1432
		end -- 1432
		parts = _accum_0 -- 1432
	end -- 1432
	if #parts == 0 then -- 1433
		return -- 1433
	end -- 1433
	for _index_0 = 1, #parts do -- 1434
		local part = parts[_index_0] -- 1434
		if part == "." or part == ".." or part == "" then -- 1435
			return -- 1435
		end -- 1435
	end -- 1434
	return filename -- 1436
end -- 1425
HttpServer:upload("/upload", function(req, multipartFilename) -- 1440
	do -- 1441
		local _type_0 = type(req) -- 1441
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1441
		if _tab_0 then -- 1441
			local path -- 1441
			do -- 1441
				local _obj_0 = req.params -- 1441
				local _type_1 = type(_obj_0) -- 1441
				if "table" == _type_1 or "userdata" == _type_1 then -- 1441
					path = _obj_0.path -- 1441
				end -- 1441
			end -- 1441
			if path ~= nil then -- 1441
				local filename = getUploadFilename(req, multipartFilename) -- 1442
				if filename then -- 1442
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1443
					if not Content:exist(uploadPath) then -- 1444
						Content:mkdir(uploadPath) -- 1445
					end -- 1444
					local targetPath = Path(uploadPath, filename) -- 1446
					Content:mkdir(Path:getPath(targetPath)) -- 1447
					return targetPath -- 1448
				end -- 1442
			end -- 1441
		end -- 1441
	end -- 1441
	return nil -- 1440
end, function(req, file) -- 1449
	do -- 1450
		local _type_0 = type(req) -- 1450
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1450
		if _tab_0 then -- 1450
			local path -- 1450
			do -- 1450
				local _obj_0 = req.params -- 1450
				local _type_1 = type(_obj_0) -- 1450
				if "table" == _type_1 or "userdata" == _type_1 then -- 1450
					path = _obj_0.path -- 1450
				end -- 1450
			end -- 1450
			if path ~= nil then -- 1450
				path = Path(Content.writablePath, path) -- 1451
				if Content:exist(path) then -- 1452
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1453
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1454
					Content:mkdir(Path:getPath(targetPath)) -- 1455
					if Content:move(file, targetPath) then -- 1456
						return true -- 1457
					end -- 1456
				end -- 1452
			end -- 1450
		end -- 1450
	end -- 1450
	return false -- 1449
end) -- 1438
HttpServer:post("/list", function(req) -- 1460
	do -- 1461
		local _type_0 = type(req) -- 1461
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1461
		if _tab_0 then -- 1461
			local path -- 1461
			do -- 1461
				local _obj_0 = req.body -- 1461
				local _type_1 = type(_obj_0) -- 1461
				if "table" == _type_1 or "userdata" == _type_1 then -- 1461
					path = _obj_0.path -- 1461
				end -- 1461
			end -- 1461
			if path ~= nil then -- 1461
				if Content:exist(path) then -- 1462
					local files = { } -- 1463
					local visitAssets -- 1464
					visitAssets = function(path, folder) -- 1464
						local dirs = Content:getDirs(path) -- 1465
						for _index_0 = 1, #dirs do -- 1466
							local dir = dirs[_index_0] -- 1466
							if dir:match("^%.") or dir == "node_modules" then -- 1467
								goto _continue_0 -- 1467
							end -- 1467
							local current -- 1468
							if folder == "" then -- 1468
								current = dir -- 1469
							else -- 1471
								current = Path(folder, dir) -- 1471
							end -- 1468
							files[#files + 1] = current -- 1472
							visitAssets(Path(path, dir), current) -- 1473
							::_continue_0:: -- 1467
						end -- 1466
						local fs = Content:getFiles(path) -- 1474
						for _index_0 = 1, #fs do -- 1475
							local f = fs[_index_0] -- 1475
							if (".DS_Store" == f) then -- 1476
								goto _continue_1 -- 1477
							end -- 1476
							if folder == "" then -- 1478
								files[#files + 1] = f -- 1479
							else -- 1481
								files[#files + 1] = Path(folder, f) -- 1481
							end -- 1478
							::_continue_1:: -- 1476
						end -- 1475
					end -- 1464
					visitAssets(path, "") -- 1482
					if #files == 0 then -- 1483
						files = nil -- 1483
					end -- 1483
					return { -- 1484
						success = true, -- 1484
						files = files -- 1484
					} -- 1484
				end -- 1462
			end -- 1461
		end -- 1461
	end -- 1461
	return { -- 1460
		success = false -- 1460
	} -- 1460
end) -- 1460
local updater = require("Tools.SelfUpdater.Service") -- 1487
HttpServer:post("/engine-update/state", function() -- 1488
	return require("Script.Dev.Entry").getUpdateState() -- 1488
end) -- 1488
HttpServer:post("/engine-update/check", function(req) -- 1489
	local source = req.body and req.body.source -- 1490
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1491
		return { -- 1491
			success = false -- 1491
		} -- 1491
	end -- 1491
	return { -- 1492
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1492
	} -- 1492
end) -- 1489
HttpServer:post("/engine-update/download", function(req) -- 1493
	local target = req.body and req.body.platform -- 1494
	if target ~= nil then -- 1495
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1496
			return { -- 1496
				success = false -- 1496
			} -- 1496
		end -- 1496
	end -- 1495
	return { -- 1497
		success = updater.downloadUpdate(target) -- 1497
	} -- 1497
end) -- 1493
HttpServer:post("/engine-update/cancel", function() -- 1498
	return { -- 1498
		success = updater.cancelOperation() -- 1498
	} -- 1498
end) -- 1498
HttpServer:post("/engine-update/discard", function() -- 1499
	return { -- 1499
		success = updater.discardPrepared() -- 1499
	} -- 1499
end) -- 1499
HttpServer:post("/engine-update/ignore", function() -- 1500
	return { -- 1500
		success = updater.ignoreUpdate() -- 1500
	} -- 1500
end) -- 1500
HttpServer:post("/engine-update/install", function(req) -- 1501
	return { -- 1501
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1501
	} -- 1501
end) -- 1501
HttpServer:post("/info", function(req) -- 1503
	local Entry = require("Script.Dev.Entry") -- 1504
	local config = Entry.getConfig() -- 1505
	do -- 1506
		local _type_0 = type(req) -- 1506
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1506
		if _tab_0 then -- 1506
			local webIDETourCompleted -- 1506
			do -- 1506
				local _obj_0 = req.body -- 1506
				local _type_1 = type(_obj_0) -- 1506
				if "table" == _type_1 or "userdata" == _type_1 then -- 1506
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1506
				end -- 1506
			end -- 1506
			if webIDETourCompleted ~= nil then -- 1506
				config.webIDETourCompleted = webIDETourCompleted == true -- 1507
			end -- 1506
		end -- 1506
	end -- 1506
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1508
	local engineDev = Entry.getEngineDev() -- 1509
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1510
	return { -- 1512
		platform = App.platform, -- 1512
		locale = App.locale, -- 1513
		version = App.version, -- 1514
		debugging = App.debugging, -- 1514
		engineDev = engineDev, -- 1515
		webProfiler = webProfiler, -- 1516
		drawerWidth = drawerWidth, -- 1517
		webIDETourCompleted = webIDETourCompleted == true -- 1518
	} -- 1511
end) -- 1503
HttpServer:post("/workspace", function(req) -- 1520
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1521
		return { -- 1521
			success = false, -- 1521
			code = "UNSUPPORTED_PLATFORM" -- 1521
		} -- 1521
	end -- 1521
	local Entry = require("Script.Dev.Entry") -- 1522
	do -- 1523
		local _type_0 = type(req) -- 1523
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1523
		if _tab_0 then -- 1523
			local action -- 1523
			do -- 1523
				local _obj_0 = req.body -- 1523
				local _type_1 = type(_obj_0) -- 1523
				if "table" == _type_1 or "userdata" == _type_1 then -- 1523
					action = _obj_0.action -- 1523
				end -- 1523
			end -- 1523
			local requestId -- 1523
			do -- 1523
				local _obj_0 = req.body -- 1523
				local _type_1 = type(_obj_0) -- 1523
				if "table" == _type_1 or "userdata" == _type_1 then -- 1523
					requestId = _obj_0.requestId -- 1523
				end -- 1523
			end -- 1523
			if action ~= nil and requestId ~= nil then -- 1523
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1524
					return invalidArguments -- 1524
				end -- 1524
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1526
				thread(function() -- 1528
					sleep() -- 1529
					local finish -- 1530
					finish = function(result) -- 1530
						result.name = "WorkspaceResult" -- 1531
						result.requestId = requestId -- 1532
						return emit("AppWS", "Send", json.encode(result)) -- 1533
					end -- 1530
					if action == "choose" then -- 1534
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1535
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1536
						return finish({ -- 1537
							success = false, -- 1537
							code = "WEB_IDE_CONNECTED" -- 1537
						}) -- 1537
					else -- 1539
						Entry.setWorkspace(Content.appPath) -- 1539
						return finish({ -- 1540
							success = true -- 1540
						}) -- 1540
					end -- 1534
				end) -- 1528
				return { -- 1541
					success = true -- 1541
				} -- 1541
			end -- 1523
		end -- 1523
	end -- 1523
	return invalidArguments -- 1520
end) -- 1520
local ensureLLMConfigTable -- 1543
ensureLLMConfigTable = function() -- 1543
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1544
	if columns and #columns > 0 then -- 1545
		local expected = { -- 1547
			id = true, -- 1547
			name = true, -- 1548
			url = true, -- 1549
			model = true, -- 1550
			api_key = true, -- 1551
			context_window = true, -- 1552
			temperature = true, -- 1553
			max_tokens = true, -- 1554
			reasoning_effort = true, -- 1555
			custom_options = true, -- 1556
			supports_function_calling = true, -- 1557
			active = true, -- 1558
			created_at = true, -- 1559
			updated_at = true -- 1560
		} -- 1546
		local existing = { } -- 1562
		local valid = true -- 1563
		for _index_0 = 1, #columns do -- 1564
			local row = columns[_index_0] -- 1564
			local columnName = tostring(row[2]) -- 1565
			existing[columnName] = true -- 1566
			if not expected[columnName] then -- 1567
				valid = false -- 1568
				break -- 1569
			end -- 1567
		end -- 1564
		if valid then -- 1570
			if not existing.context_window then -- 1571
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1572
			end -- 1571
			if not existing.temperature then -- 1573
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1574
			end -- 1573
			if not existing.max_tokens then -- 1575
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1576
			end -- 1575
			if not existing.reasoning_effort then -- 1577
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1578
			end -- 1577
			if not existing.custom_options then -- 1579
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1580
			end -- 1579
		else -- 1582
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1582
		end -- 1570
	end -- 1545
	DB:exec([[		CREATE TABLE IF NOT EXISTS LLMConfig(
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			url TEXT NOT NULL,
			model TEXT NOT NULL,
			api_key TEXT NOT NULL,
			context_window INTEGER NOT NULL DEFAULT 64000,
			temperature REAL NOT NULL DEFAULT 0.1,
			max_tokens INTEGER NOT NULL DEFAULT 64000,
			reasoning_effort TEXT NOT NULL DEFAULT '',
			custom_options TEXT NOT NULL DEFAULT '',
			supports_function_calling INTEGER NOT NULL DEFAULT 1,
			active INTEGER NOT NULL DEFAULT 1,
			created_at INTEGER,
			updated_at INTEGER
		);
	]]) -- 1583
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1602
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1603
end -- 1543
local normalizeContextWindow -- 1605
normalizeContextWindow = function(value) -- 1605
	local contextWindow = tonumber(value) -- 1606
	if contextWindow == nil or contextWindow < 64000 then -- 1607
		return 64000 -- 1608
	end -- 1607
	return math.max(64000, math.floor(contextWindow)) -- 1609
end -- 1605
local normalizeTemperature -- 1611
normalizeTemperature = function(value) -- 1611
	local temperature = tonumber(value) -- 1612
	if temperature == nil then -- 1613
		return 0.1 -- 1614
	end -- 1613
	return math.max(0, math.min(2, temperature)) -- 1615
end -- 1611
local normalizeMaxTokens -- 1617
normalizeMaxTokens = function(value) -- 1617
	local maxTokens = tonumber(value) -- 1618
	if maxTokens == nil or maxTokens < 1 then -- 1619
		return 64000 -- 1620
	end -- 1619
	return math.max(1, math.floor(maxTokens)) -- 1621
end -- 1617
local normalizeReasoningEffort -- 1623
normalizeReasoningEffort = function(value) -- 1623
	if value == nil then -- 1624
		return "" -- 1625
	end -- 1624
	local effort = tostring(value) -- 1626
	return effort:match("^%s*(.-)%s*$") or "" -- 1627
end -- 1623
local normalizeCustomOptions -- 1629
normalizeCustomOptions = function(value) -- 1629
	if value == nil then -- 1630
		return "" -- 1631
	end -- 1630
	local options = tostring(value) -- 1632
	options = options:match("^%s*(.-)%s*$") or "" -- 1633
	return options -- 1634
end -- 1629
local validateCustomOptions -- 1636
validateCustomOptions = function(value) -- 1636
	local options = normalizeCustomOptions(value) -- 1637
	if options == "" then -- 1638
		return true -- 1638
	end -- 1638
	if not options:match("^%s*{") then -- 1639
		return false -- 1639
	end -- 1639
	local decoded = json.decode(options) -- 1640
	return type(decoded) == "table" -- 1641
end -- 1636
HttpServer:post("/llm/list", function() -- 1643
	ensureLLMConfigTable() -- 1644
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1645
	local items -- 1649
	if rows and #rows > 0 then -- 1649
		local _accum_0 = { } -- 1650
		local _len_0 = 1 -- 1650
		for _index_0 = 1, #rows do -- 1650
			local _des_0 = rows[_index_0] -- 1650
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1650
			_accum_0[_len_0] = { -- 1651
				id = id, -- 1651
				name = name, -- 1651
				url = url, -- 1651
				model = model, -- 1651
				key = key, -- 1651
				contextWindow = normalizeContextWindow(contextWindow), -- 1651
				temperature = normalizeTemperature(temperature), -- 1651
				maxTokens = normalizeMaxTokens(maxTokens), -- 1651
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1651
				customOptions = normalizeCustomOptions(customOptions) -- 1651
			} -- 1651
			_len_0 = _len_0 + 1 -- 1651
		end -- 1650
		items = _accum_0 -- 1649
	end -- 1649
	return { -- 1652
		success = true, -- 1652
		items = items -- 1652
	} -- 1652
end) -- 1643
HttpServer:post("/llm/create", function(req) -- 1654
	ensureLLMConfigTable() -- 1655
	do -- 1656
		local _type_0 = type(req) -- 1656
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1656
		if _tab_0 then -- 1656
			local body = req.body -- 1656
			if body ~= nil then -- 1656
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1657
				local now = os.time() -- 1658
				if name == nil or url == nil or model == nil or key == nil then -- 1659
					return invalidArguments -- 1660
				end -- 1659
				local names = require("Agent.Config.LLMConfigNames") -- 1661
				name = names.normalizeLLMConfigName(name) -- 1662
				if not name then -- 1663
					return { -- 1663
						success = false, -- 1663
						code = "INVALID_LLM_CONFIG_NAME", -- 1663
						message = "LLM configuration name must be a non-empty string" -- 1663
					} -- 1663
				end -- 1663
				local nameCheck = names.checkLLMConfigName(name) -- 1664
				if not nameCheck.success then -- 1665
					return nameCheck -- 1665
				end -- 1665
				contextWindow = normalizeContextWindow(contextWindow) -- 1666
				temperature = normalizeTemperature(temperature) -- 1667
				maxTokens = normalizeMaxTokens(maxTokens) -- 1668
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1669
				customOptions = normalizeCustomOptions(customOptions) -- 1670
				if not validateCustomOptions(customOptions) then -- 1671
					return { -- 1671
						success = false, -- 1671
						message = "customOptions must be a JSON object" -- 1671
					} -- 1671
				end -- 1671
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1678
					tostring(name), -- 1678
					tostring(url), -- 1679
					tostring(model), -- 1680
					tostring(key), -- 1681
					contextWindow, -- 1682
					temperature, -- 1683
					maxTokens, -- 1684
					reasoningEffort, -- 1685
					customOptions, -- 1686
					1, -- 1687
					now, -- 1688
					now -- 1689
				}) -- 1672
				if affected < 0 then -- 1691
					nameCheck = names.checkLLMConfigName(name) -- 1692
					if not nameCheck.success then -- 1693
						return nameCheck -- 1693
					end -- 1693
				end -- 1691
				return { -- 1694
					success = affected > 0 -- 1694
				} -- 1694
			end -- 1656
		end -- 1656
	end -- 1656
	return invalidArguments -- 1654
end) -- 1654
HttpServer:post("/llm/update", function(req) -- 1696
	ensureLLMConfigTable() -- 1697
	do -- 1698
		local _type_0 = type(req) -- 1698
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1698
		if _tab_0 then -- 1698
			local body = req.body -- 1698
			if body ~= nil then -- 1698
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1699
				local now = os.time() -- 1700
				id = tonumber(id) -- 1701
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1702
					return invalidArguments -- 1702
				end -- 1702
				local names = require("Agent.Config.LLMConfigNames") -- 1703
				name = names.normalizeLLMConfigName(name) -- 1704
				if not name then -- 1705
					return { -- 1705
						success = false, -- 1705
						code = "INVALID_LLM_CONFIG_NAME", -- 1705
						message = "LLM configuration name must be a non-empty string" -- 1705
					} -- 1705
				end -- 1705
				local nameCheck = names.checkLLMConfigName(name, id) -- 1706
				if not nameCheck.success then -- 1707
					return nameCheck -- 1707
				end -- 1707
				contextWindow = normalizeContextWindow(contextWindow) -- 1708
				temperature = normalizeTemperature(temperature) -- 1709
				maxTokens = normalizeMaxTokens(maxTokens) -- 1710
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1711
				customOptions = normalizeCustomOptions(customOptions) -- 1712
				if not validateCustomOptions(customOptions) then -- 1713
					return { -- 1713
						success = false, -- 1713
						message = "customOptions must be a JSON object" -- 1713
					} -- 1713
				end -- 1713
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1718
					tostring(name), -- 1718
					tostring(url), -- 1719
					tostring(model), -- 1720
					tostring(key), -- 1721
					contextWindow, -- 1722
					temperature, -- 1723
					maxTokens, -- 1724
					reasoningEffort, -- 1725
					customOptions, -- 1726
					now, -- 1727
					id -- 1728
				}) -- 1714
				if affected < 0 then -- 1730
					nameCheck = names.checkLLMConfigName(name, id) -- 1731
					if not nameCheck.success then -- 1732
						return nameCheck -- 1732
					end -- 1732
				end -- 1730
				return { -- 1733
					success = affected > 0 -- 1733
				} -- 1733
			end -- 1698
		end -- 1698
	end -- 1698
	return invalidArguments -- 1696
end) -- 1696
HttpServer:post("/llm/delete", function(req) -- 1735
	ensureLLMConfigTable() -- 1736
	do -- 1737
		local _type_0 = type(req) -- 1737
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1737
		if _tab_0 then -- 1737
			local id -- 1737
			do -- 1737
				local _obj_0 = req.body -- 1737
				local _type_1 = type(_obj_0) -- 1737
				if "table" == _type_1 or "userdata" == _type_1 then -- 1737
					id = _obj_0.id -- 1737
				end -- 1737
			end -- 1737
			if id ~= nil then -- 1737
				id = tonumber(id) -- 1738
				if id == nil then -- 1739
					return invalidArguments -- 1739
				end -- 1739
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1740
					id -- 1740
				}) -- 1740
				return { -- 1741
					success = affected >= 0 -- 1741
				} -- 1741
			end -- 1737
		end -- 1737
	end -- 1737
	return invalidArguments -- 1735
end) -- 1735
HttpServer:post("/local-agent/list", function() -- 1743
	return { -- 1744
		success = true, -- 1744
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1744
		items = AgentLocalAgent.listConfigs() -- 1744
	} -- 1744
end) -- 1743
HttpServer:post("/local-agent/save", function(req) -- 1746
	do -- 1747
		local _type_0 = type(req) -- 1747
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1747
		if _tab_0 then -- 1747
			local body = req.body -- 1747
			if body ~= nil then -- 1747
				return AgentLocalAgent.saveConfig(body) -- 1748
			end -- 1747
		end -- 1747
	end -- 1747
	return invalidArguments -- 1746
end) -- 1746
HttpServer:post("/local-agent/delete", function(req) -- 1750
	do -- 1751
		local _type_0 = type(req) -- 1751
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1751
		if _tab_0 then -- 1751
			local id -- 1751
			do -- 1751
				local _obj_0 = req.body -- 1751
				local _type_1 = type(_obj_0) -- 1751
				if "table" == _type_1 or "userdata" == _type_1 then -- 1751
					id = _obj_0.id -- 1751
				end -- 1751
			end -- 1751
			if id ~= nil then -- 1751
				return AgentLocalAgent.deleteConfig(id) -- 1752
			end -- 1751
		end -- 1751
	end -- 1751
	return invalidArguments -- 1750
end) -- 1750
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1754
	do -- 1755
		local _type_0 = type(req) -- 1755
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1755
		if _tab_0 then -- 1755
			local id -- 1755
			do -- 1755
				local _obj_0 = req.body -- 1755
				local _type_1 = type(_obj_0) -- 1755
				if "table" == _type_1 or "userdata" == _type_1 then -- 1755
					id = _obj_0.id -- 1755
				end -- 1755
			end -- 1755
			if id ~= nil then -- 1755
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1756
			end -- 1755
		end -- 1755
	end -- 1755
	return invalidArguments -- 1754
end) -- 1754
HttpServer:post("/stat", function(req) -- 1758
	do -- 1759
		local _type_0 = type(req) -- 1759
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1759
		if _tab_0 then -- 1759
			local path -- 1759
			do -- 1759
				local _obj_0 = req.body -- 1759
				local _type_1 = type(_obj_0) -- 1759
				if "table" == _type_1 or "userdata" == _type_1 then -- 1759
					path = _obj_0.path -- 1759
				end -- 1759
			end -- 1759
			if path ~= nil then -- 1759
				if not Content:exist(path) then -- 1760
					return { -- 1761
						success = false, -- 1761
						message = "target not existed" -- 1761
					} -- 1761
				end -- 1760
				if Content:isdir(path) then -- 1762
					return { -- 1763
						success = false, -- 1763
						message = "failed to stat a directory" -- 1763
					} -- 1763
				end -- 1762
				local size, isBinary = Content:getAttr(path) -- 1764
				if size then -- 1764
					return { -- 1765
						success = true, -- 1765
						size = size, -- 1765
						isBinary = isBinary -- 1765
					} -- 1765
				end -- 1764
			end -- 1759
		end -- 1759
	end -- 1759
	return { -- 1758
		success = false, -- 1758
		message = "failed to stat" -- 1758
	} -- 1758
end) -- 1758
HttpServer:post("/new", function(req) -- 1767
	do -- 1768
		local _type_0 = type(req) -- 1768
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1768
		if _tab_0 then -- 1768
			local path -- 1768
			do -- 1768
				local _obj_0 = req.body -- 1768
				local _type_1 = type(_obj_0) -- 1768
				if "table" == _type_1 or "userdata" == _type_1 then -- 1768
					path = _obj_0.path -- 1768
				end -- 1768
			end -- 1768
			local content -- 1768
			do -- 1768
				local _obj_0 = req.body -- 1768
				local _type_1 = type(_obj_0) -- 1768
				if "table" == _type_1 or "userdata" == _type_1 then -- 1768
					content = _obj_0.content -- 1768
				end -- 1768
			end -- 1768
			local folder -- 1768
			do -- 1768
				local _obj_0 = req.body -- 1768
				local _type_1 = type(_obj_0) -- 1768
				if "table" == _type_1 or "userdata" == _type_1 then -- 1768
					folder = _obj_0.folder -- 1768
				end -- 1768
			end -- 1768
			if path ~= nil and content ~= nil and folder ~= nil then -- 1768
				if Content:exist(path) then -- 1769
					return { -- 1770
						success = false, -- 1770
						message = "TargetExisted" -- 1770
					} -- 1770
				end -- 1769
				local parent = Path:getPath(path) -- 1771
				local files = Content:getFiles(parent) -- 1772
				if folder then -- 1773
					local name = Path:getFilename(path):lower() -- 1774
					for _index_0 = 1, #files do -- 1775
						local file = files[_index_0] -- 1775
						if name == Path:getFilename(file):lower() then -- 1776
							return { -- 1777
								success = false, -- 1777
								message = "TargetExisted" -- 1777
							} -- 1777
						end -- 1776
					end -- 1775
					if Content:mkdir(path) then -- 1778
						return { -- 1779
							success = true -- 1779
						} -- 1779
					end -- 1778
				else -- 1781
					local name = Path:getName(path):lower() -- 1781
					local targetExt = Path:getExt(path) -- 1782
					for _index_0 = 1, #files do -- 1783
						local file = files[_index_0] -- 1783
						if name == Path:getName(file):lower() then -- 1784
							local ext = Path:getExt(file) -- 1785
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1786
								goto _continue_0 -- 1787
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1788
								goto _continue_0 -- 1789
							end -- 1786
							return { -- 1790
								success = false, -- 1790
								message = "SourceExisted" -- 1790
							} -- 1790
						end -- 1784
						::_continue_0:: -- 1784
					end -- 1783
					if Content:save(path, content) then -- 1791
						return { -- 1792
							success = true -- 1792
						} -- 1792
					end -- 1791
				end -- 1773
			end -- 1768
		end -- 1768
	end -- 1768
	return { -- 1767
		success = false, -- 1767
		message = "Failed" -- 1767
	} -- 1767
end) -- 1767
local deleteAsset -- 1794
deleteAsset = function(path) -- 1794
	if not Content:exist(path) then -- 1795
		return false -- 1795
	end -- 1795
	local projectRoot -- 1796
	if Content:isdir(path) and isProjectRootDir(path) then -- 1796
		projectRoot = path -- 1796
	else -- 1796
		projectRoot = nil -- 1796
	end -- 1796
	local parent = Path:getPath(path) -- 1797
	local files = Content:getFiles(parent) -- 1798
	local name = Path:getName(path):lower() -- 1799
	local ext = Path:getExt(path) -- 1800
	for _index_0 = 1, #files do -- 1801
		local file = files[_index_0] -- 1801
		if name == Path:getName(file):lower() then -- 1802
			local _exp_0 = Path:getExt(file) -- 1803
			if "tl" == _exp_0 then -- 1803
				if ("vs" == ext) then -- 1803
					Content:remove(Path(parent, file)) -- 1804
				end -- 1803
			elseif "lua" == _exp_0 then -- 1805
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1805
					Content:remove(Path(parent, file)) -- 1806
				end -- 1805
			end -- 1803
		end -- 1802
	end -- 1801
	if Content:remove(path) then -- 1807
		if projectRoot then -- 1808
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1809
		end -- 1808
		return true -- 1810
	end -- 1807
	return false -- 1811
end -- 1794
local moveAsset -- 1813
moveAsset = function(old, new) -- 1813
	if not (Content:exist(old) and not Content:exist(new)) then -- 1814
		return false -- 1814
	end -- 1814
	local renamedDir = Content:isdir(old) -- 1815
	local parent = Path:getPath(new) -- 1816
	local files = Content:getFiles(parent) -- 1817
	if renamedDir then -- 1818
		local name = Path:getFilename(new):lower() -- 1819
		for _index_0 = 1, #files do -- 1820
			local file = files[_index_0] -- 1820
			if name == Path:getFilename(file):lower() then -- 1821
				return false -- 1822
			end -- 1821
		end -- 1820
	else -- 1824
		local name = Path:getName(new):lower() -- 1824
		local ext = Path:getExt(new) -- 1825
		for _index_0 = 1, #files do -- 1826
			local file = files[_index_0] -- 1826
			if name == Path:getName(file):lower() then -- 1827
				local fileExt = Path:getExt(file) -- 1828
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1829
					goto _continue_0 -- 1830
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1831
					goto _continue_0 -- 1832
				end -- 1829
				return false -- 1833
			end -- 1827
			::_continue_0:: -- 1827
		end -- 1826
	end -- 1818
	if not Content:move(old, new) then -- 1834
		return false -- 1834
	end -- 1834
	if renamedDir then -- 1835
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1836
	end -- 1835
	local newParent = Path:getPath(new) -- 1837
	parent = Path:getPath(old) -- 1838
	files = Content:getFiles(parent) -- 1839
	local newName = Path:getName(new) -- 1840
	local oldName = Path:getName(old) -- 1841
	local name = oldName:lower() -- 1842
	local ext = Path:getExt(old) -- 1843
	for _index_0 = 1, #files do -- 1844
		local file = files[_index_0] -- 1844
		if name == Path:getName(file):lower() then -- 1845
			local _exp_0 = Path:getExt(file) -- 1846
			if "tl" == _exp_0 then -- 1846
				if ("vs" == ext) then -- 1846
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1847
				end -- 1846
			elseif "lua" == _exp_0 then -- 1848
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1848
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1849
				end -- 1848
			end -- 1846
		end -- 1845
	end -- 1844
	return true -- 1850
end -- 1813
HttpServer:post("/delete", function(req) -- 1852
	do -- 1853
		local _type_0 = type(req) -- 1853
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1853
		if _tab_0 then -- 1853
			local path -- 1853
			do -- 1853
				local _obj_0 = req.body -- 1853
				local _type_1 = type(_obj_0) -- 1853
				if "table" == _type_1 or "userdata" == _type_1 then -- 1853
					path = _obj_0.path -- 1853
				end -- 1853
			end -- 1853
			if path ~= nil then -- 1853
				if isIDEWebViewProfilePath(path, true) then -- 1854
					return { -- 1854
						success = false, -- 1854
						message = "Cannot delete the IDE WebView2 data directory" -- 1854
					} -- 1854
				end -- 1854
				if deleteAsset(path) then -- 1855
					return { -- 1855
						success = true -- 1855
					} -- 1855
				end -- 1855
			end -- 1853
		end -- 1853
	end -- 1853
	return { -- 1852
		success = false -- 1852
	} -- 1852
end) -- 1852
HttpServer:post("/rename", function(req) -- 1857
	do -- 1858
		local _type_0 = type(req) -- 1858
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1858
		if _tab_0 then -- 1858
			local old -- 1858
			do -- 1858
				local _obj_0 = req.body -- 1858
				local _type_1 = type(_obj_0) -- 1858
				if "table" == _type_1 or "userdata" == _type_1 then -- 1858
					old = _obj_0.old -- 1858
				end -- 1858
			end -- 1858
			local new -- 1858
			do -- 1858
				local _obj_0 = req.body -- 1858
				local _type_1 = type(_obj_0) -- 1858
				if "table" == _type_1 or "userdata" == _type_1 then -- 1858
					new = _obj_0.new -- 1858
				end -- 1858
			end -- 1858
			if old ~= nil and new ~= nil then -- 1858
				if moveAsset(old, new) then -- 1859
					return { -- 1859
						success = true -- 1859
					} -- 1859
				end -- 1859
			end -- 1858
		end -- 1858
	end -- 1858
	return { -- 1857
		success = false -- 1857
	} -- 1857
end) -- 1857
local normalizeAssetPaths -- 1861
normalizeAssetPaths = function(paths) -- 1861
	if not (type(paths) == "table") then -- 1862
		return nil -- 1862
	end -- 1862
	local unique = { } -- 1863
	local candidates = { } -- 1864
	for _index_0 = 1, #paths do -- 1865
		local path = paths[_index_0] -- 1865
		if not (type(path) == "string") then -- 1866
			return nil -- 1866
		end -- 1866
		local relative = relativeToRoot(path, Content.writablePath) -- 1867
		if relative == nil or relative == "" or not Content:exist(path) then -- 1868
			return nil -- 1868
		end -- 1868
		if not unique[path] then -- 1869
			unique[path] = true -- 1870
			candidates[#candidates + 1] = path -- 1871
		end -- 1869
	end -- 1865
	table.sort(candidates, function(a, b) -- 1872
		return #a < #b -- 1872
	end) -- 1872
	local result = { } -- 1873
	for _index_0 = 1, #candidates do -- 1874
		local path = candidates[_index_0] -- 1874
		local contained = false -- 1875
		for _index_1 = 1, #result do -- 1876
			local parent = result[_index_1] -- 1876
			if relativeToRoot(path, parent) ~= nil then -- 1877
				contained = true -- 1878
				break -- 1879
			end -- 1877
		end -- 1876
		if not contained then -- 1880
			result[#result + 1] = path -- 1880
		end -- 1880
	end -- 1874
	return result -- 1881
end -- 1861
HttpServer:postSchedule("/assets/batch", function(req) -- 1883
	do -- 1884
		local _type_0 = type(req) -- 1884
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1884
		if _tab_0 then -- 1884
			local operation -- 1884
			do -- 1884
				local _obj_0 = req.body -- 1884
				local _type_1 = type(_obj_0) -- 1884
				if "table" == _type_1 or "userdata" == _type_1 then -- 1884
					operation = _obj_0.operation -- 1884
				end -- 1884
			end -- 1884
			local sources -- 1884
			do -- 1884
				local _obj_0 = req.body -- 1884
				local _type_1 = type(_obj_0) -- 1884
				if "table" == _type_1 or "userdata" == _type_1 then -- 1884
					sources = _obj_0.sources -- 1884
				end -- 1884
			end -- 1884
			if operation ~= nil and sources ~= nil then -- 1884
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1885
					return { -- 1885
						success = false, -- 1885
						message = "invalid operation" -- 1885
					} -- 1885
				end -- 1885
				sources = normalizeAssetPaths(sources) -- 1886
				if not (sources and #sources > 0) then -- 1887
					return { -- 1887
						success = false, -- 1887
						message = "invalid sources" -- 1887
					} -- 1887
				end -- 1887
				if operation == "delete" then -- 1888
					for _index_0 = 1, #sources do -- 1889
						local source = sources[_index_0] -- 1889
						if isIDEWebViewProfilePath(source, true) then -- 1890
							return { -- 1890
								success = false, -- 1890
								message = "Cannot delete the IDE WebView2 data directory" -- 1890
							} -- 1890
						end -- 1890
					end -- 1889
				end -- 1888
				local target = req.body.target -- 1891
				local destinations = { } -- 1892
				if operation ~= "delete" then -- 1893
					if not (type(target) == "string") then -- 1894
						return { -- 1894
							success = false, -- 1894
							message = "invalid target" -- 1894
						} -- 1894
					end -- 1894
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1895
					if targetRelative == nil then -- 1896
						return { -- 1896
							success = false, -- 1896
							message = "invalid target" -- 1896
						} -- 1896
					end -- 1896
					if not (Content:exist(target) and Content:isdir(target)) then -- 1897
						return { -- 1897
							success = false, -- 1897
							message = "invalid target" -- 1897
						} -- 1897
					end -- 1897
					for _index_0 = 1, #sources do -- 1898
						local source = sources[_index_0] -- 1898
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1899
							return { -- 1900
								success = false, -- 1900
								message = "target inside source" -- 1900
							} -- 1900
						end -- 1899
						local destination = Path(target, Path:getFilename(source)) -- 1901
						if Content:exist(destination) then -- 1902
							return { -- 1902
								success = false, -- 1902
								message = "target existed" -- 1902
							} -- 1902
						end -- 1902
						if destinations[destination] then -- 1903
							return { -- 1903
								success = false, -- 1903
								message = "duplicate target" -- 1903
							} -- 1903
						end -- 1903
						destinations[destination] = true -- 1904
					end -- 1898
				end -- 1893
				local changes = { } -- 1905
				local affectedSet = { } -- 1906
				local affectedDirectories = { } -- 1907
				local addAffected -- 1908
				addAffected = function(dir) -- 1908
					if affectedSet[dir] then -- 1909
						return -- 1909
					end -- 1909
					affectedSet[dir] = true -- 1910
					affectedDirectories[#affectedDirectories + 1] = dir -- 1911
				end -- 1908
				if operation ~= "delete" then -- 1912
					addAffected(target) -- 1912
				end -- 1912
				for _index_0 = 1, #sources do -- 1913
					local source = sources[_index_0] -- 1913
					addAffected(Path:getPath(source)) -- 1914
					if operation == "delete" then -- 1915
						if not deleteAsset(source) then -- 1916
							return { -- 1916
								success = false, -- 1916
								message = "delete failed", -- 1916
								changes = changes, -- 1916
								affectedDirectories = affectedDirectories -- 1916
							} -- 1916
						end -- 1916
						changes[#changes + 1] = { -- 1917
							old = source -- 1917
						} -- 1917
					else -- 1919
						local destination = Path(target, Path:getFilename(source)) -- 1919
						local ok -- 1920
						if operation == "copy" then -- 1920
							ok = Content:copyAsync(source, destination) -- 1921
						else -- 1923
							ok = moveAsset(source, destination) -- 1923
						end -- 1920
						if not ok then -- 1924
							return { -- 1924
								success = false, -- 1924
								message = operation .. " failed", -- 1924
								changes = changes, -- 1924
								affectedDirectories = affectedDirectories -- 1924
							} -- 1924
						end -- 1924
						changes[#changes + 1] = { -- 1925
							old = source, -- 1925
							new = destination -- 1925
						} -- 1925
					end -- 1915
				end -- 1913
				return { -- 1926
					success = true, -- 1926
					changes = changes, -- 1926
					affectedDirectories = affectedDirectories -- 1926
				} -- 1926
			end -- 1884
		end -- 1884
	end -- 1884
	return { -- 1883
		success = false, -- 1883
		message = "invalid request" -- 1883
	} -- 1883
end) -- 1883
local projectFallbackPaths -- 1928
projectFallbackPaths = function(projectRoot, projFile) -- 1928
	local paths, seen = { }, { } -- 1929
	local add -- 1930
	add = function(dir) -- 1930
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1931
			seen[dir] = true -- 1932
			paths[#paths + 1] = dir -- 1933
		end -- 1931
	end -- 1930
	local addRoot -- 1934
	addRoot = function(root) -- 1934
		local roots = GetProjectSearchPaths(root) -- 1935
		for index = #roots, 1, -1 do -- 1936
			add(roots[index]) -- 1937
		end -- 1936
	end -- 1934
	addRoot(projectRoot) -- 1938
	if projFile and projFile ~= "" then -- 1939
		local projDir = getProjectDirFromFile(projFile) -- 1940
		if projDir then -- 1940
			addRoot(projDir) -- 1941
		else -- 1943
			add(Path:getPath(projFile)) -- 1943
		end -- 1940
	end -- 1939
	return paths -- 1944
end -- 1928
local withProjectSearchPaths -- 1946
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1946
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1947
	if not (#fallbackPaths > 0) then -- 1948
		return fn() -- 1948
	end -- 1948
	local searchPaths = Content.searchPaths -- 1949
	for _index_0 = 1, #fallbackPaths do -- 1950
		local dir = fallbackPaths[_index_0] -- 1950
		Content:addSearchPath(dir) -- 1950
	end -- 1950
	local _ <close> = setmetatable({ }, { -- 1951
		__close = function() -- 1951
			Content.searchPaths = searchPaths -- 1951
		end -- 1951
	}) -- 1951
	return fn() -- 1952
end -- 1946
HttpServer:post("/exist", function(req) -- 1953
	do -- 1954
		local _type_0 = type(req) -- 1954
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1954
		if _tab_0 then -- 1954
			local file -- 1954
			do -- 1954
				local _obj_0 = req.body -- 1954
				local _type_1 = type(_obj_0) -- 1954
				if "table" == _type_1 or "userdata" == _type_1 then -- 1954
					file = _obj_0.file -- 1954
				end -- 1954
			end -- 1954
			if file ~= nil then -- 1954
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1955
					return { -- 1956
						success = Content:exist(file) -- 1956
					} -- 1956
				end) -- 1955
			end -- 1954
		end -- 1954
	end -- 1954
	return { -- 1953
		success = false -- 1953
	} -- 1953
end) -- 1953
HttpServer:postSchedule("/read", function(req) -- 1957
	do -- 1958
		local _type_0 = type(req) -- 1958
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1958
		if _tab_0 then -- 1958
			local path -- 1958
			do -- 1958
				local _obj_0 = req.body -- 1958
				local _type_1 = type(_obj_0) -- 1958
				if "table" == _type_1 or "userdata" == _type_1 then -- 1958
					path = _obj_0.path -- 1958
				end -- 1958
			end -- 1958
			if path ~= nil then -- 1958
				local readFile -- 1959
				readFile = function() -- 1959
					if Content:exist(path) and not Content:isdir(path) then -- 1960
						local content = Content:loadAsync(path) -- 1961
						if content then -- 1961
							return { -- 1962
								content = content, -- 1962
								success = true, -- 1962
								fullPath = Content:getFullPath(path) -- 1962
							} -- 1962
						end -- 1961
					end -- 1960
					return nil -- 1959
				end -- 1959
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1963
				if result then -- 1963
					return result -- 1963
				end -- 1963
			end -- 1958
		end -- 1958
	end -- 1958
	return { -- 1957
		success = false -- 1957
	} -- 1957
end) -- 1957
local agentDocLanguage -- 1965
agentDocLanguage = function(language) -- 1965
	if language == "zh-Hans" then -- 1966
		return "zh" -- 1966
	else -- 1966
		return "en" -- 1966
	end -- 1966
end -- 1965
HttpServer:postSchedule("/doc/search", function(req) -- 1968
	local body = req.body or { } -- 1969
	local language = body.docLanguage -- 1970
	if not (("en" == language or "zh-Hans" == language)) then -- 1971
		return { -- 1971
			success = false, -- 1971
			message = "unsupported doc language" -- 1971
		} -- 1971
	end -- 1971
	local docType = body.docType -- 1972
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1973
		return { -- 1973
			success = false, -- 1973
			message = "unsupported doc type" -- 1973
		} -- 1973
	end -- 1973
	local codeLanguage = body.programmingLanguage -- 1974
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 1975
		return { -- 1975
			success = false, -- 1975
			message = "unsupported programming language" -- 1975
		} -- 1975
	end -- 1975
	if not body.pattern then -- 1976
		return { -- 1976
			success = false, -- 1976
			message = "missing pattern" -- 1976
		} -- 1976
	end -- 1976
	local result = nil -- 1977
	AgentTools.searchDoraDocHttp({ -- 1979
		pattern = body.pattern, -- 1979
		docLanguage = agentDocLanguage(language), -- 1980
		docType = docType, -- 1981
		programmingLanguage = codeLanguage, -- 1982
		limit = body.limit, -- 1983
		useRegex = body.useRegex, -- 1984
		caseSensitive = body.caseSensitive, -- 1985
		includeContent = body.includeContent, -- 1986
		contentWindow = body.contentWindow -- 1987
	}, function(res) -- 1988
		result = res -- 1989
	end) -- 1978
	wait(function() -- 1990
		return result ~= nil -- 1990
	end) -- 1990
	if result and result.success then -- 1991
		result.docLanguage = language -- 1992
	end -- 1991
	if result then -- 1993
		return result -- 1994
	else -- 1996
		return { -- 1996
			success = false, -- 1996
			message = "doc search failed" -- 1996
		} -- 1996
	end -- 1993
	return { -- 1968
		success = false, -- 1968
		message = "invalid call" -- 1968
	} -- 1968
end) -- 1968
HttpServer:postSchedule("/doc/read", function(req) -- 1998
	local body = req.body or { } -- 1999
	local language = body.docLanguage -- 2000
	if not (("en" == language or "zh-Hans" == language)) then -- 2001
		return { -- 2001
			success = false, -- 2001
			message = "unsupported doc language" -- 2001
		} -- 2001
	end -- 2001
	if not body.file then -- 2002
		return { -- 2002
			success = false, -- 2002
			message = "missing file" -- 2002
		} -- 2002
	end -- 2002
	local result = AgentTools.readDoraDoc({ -- 2004
		docLanguage = agentDocLanguage(language), -- 2004
		file = body.file, -- 2005
		startLine = body.startLine, -- 2006
		endLine = body.endLine -- 2007
	}) -- 2003
	if result and result.success then -- 2008
		result.docLanguage = language -- 2009
	end -- 2008
	return result -- 2010
end) -- 1998
local readSyncFile -- 2012
readSyncFile = function(req) -- 2012
	do -- 2013
		local _type_0 = type(req) -- 2013
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2013
		if _tab_0 then -- 2013
			local params = req.params -- 2013
			if params ~= nil then -- 2013
				local path = params.path -- 2014
				if not (type(path) == "string" and path ~= "") then -- 2015
					return { -- 2015
						success = false, -- 2015
						message = "invalid path" -- 2015
					} -- 2015
				end -- 2015
				local exts -- 2016
				if params.exts then -- 2016
					local _accum_0 = { } -- 2017
					local _len_0 = 1 -- 2017
					for ext in params.exts:gmatch("[^|]*") do -- 2017
						_accum_0[_len_0] = ext -- 2017
						_len_0 = _len_0 + 1 -- 2017
					end -- 2017
					exts = _accum_0 -- 2017
				else -- 2018
					exts = { -- 2018
						"" -- 2018
					} -- 2018
				end -- 2016
				local readFileAt -- 2019
				readFileAt = function(targetPath) -- 2019
					if Content:exist(targetPath) then -- 2020
						local content = Content:load(targetPath) -- 2021
						if content then -- 2021
							return { -- 2022
								content = content, -- 2022
								success = true, -- 2022
								fullPath = Content:getFullPath(targetPath) -- 2022
							} -- 2022
						end -- 2021
					end -- 2020
					return nil -- 2019
				end -- 2019
				local readFile -- 2023
				readFile = function(fallbackPaths) -- 2023
					for _index_0 = 1, #exts do -- 2024
						local ext = exts[_index_0] -- 2024
						local targetPath = path .. ext -- 2025
						if not Content:isAbsolutePath(targetPath) then -- 2026
							for _index_1 = 1, #fallbackPaths do -- 2027
								local fallback = fallbackPaths[_index_1] -- 2027
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2028
								if fallbackResult then -- 2028
									return fallbackResult -- 2029
								end -- 2028
							end -- 2027
						end -- 2026
						local fileResult = readFileAt(targetPath) -- 2030
						if fileResult then -- 2030
							return fileResult -- 2031
						end -- 2030
					end -- 2024
					return nil -- 2023
				end -- 2023
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2032
				if readResult then -- 2032
					return readResult -- 2033
				end -- 2032
			end -- 2013
		end -- 2013
	end -- 2013
	return { -- 2012
		success = false -- 2012
	} -- 2012
end -- 2012
HttpServer:get("/read-sync", readSyncFile) -- 2035
HttpServer:post("/read-sync", function(req) -- 2036
	return readSyncFile({ -- 2036
		params = req.body -- 2036
	}) -- 2036
end) -- 2036
local addGeneratedSourceHeader -- 2038
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2038
	if preserveTIC80 == nil then -- 2038
		preserveTIC80 = false -- 2038
	end -- 2038
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2039
	if preserveTIC80 then -- 2040
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2041
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2042
		end -- 2041
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2043
	end -- 2040
	return tostring(header) .. "\n" .. tostring(codes) -- 2044
end -- 2038
local compileFileAsync -- 2046
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2046
	if projectRoot == nil then -- 2046
		projectRoot = nil -- 2046
	end -- 2046
	local file = inputFile -- 2047
	local searchPath -- 2048
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2048
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2049
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2052
	elseif not Content:isAbsolutePath(inputFile) then -- 2053
		searchPath = "" -- 2054
	else -- 2055
		local dir = getProjectDirFromFile(inputFile) -- 2055
		if dir then -- 2055
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2056
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2060
		else -- 2062
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2062
			searchPath = "" -- 2065
		end -- 2055
	end -- 2048
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2066
	local yueext = yue.options.extension -- 2067
	local resultCodes = nil -- 2068
	local resultError = nil -- 2069
	do -- 2070
		local _exp_0 = Path:getExt(inputFile) -- 2070
		if yueext == _exp_0 then -- 2070
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2071
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2072
				if not codes then -- 2073
					resultError = err -- 2074
					return -- 2075
				end -- 2073
				local extraGlobal -- 2076
				if isTIC80 then -- 2076
					extraGlobal = tic80APIs -- 2076
				else -- 2076
					extraGlobal = nil -- 2076
				end -- 2076
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2077
				if not success then -- 2078
					local diagnostics -- 2079
					do -- 2079
						local _accum_0 = { } -- 2079
						local _len_0 = 1 -- 2079
						for _index_0 = 1, #message do -- 2079
							local _des_0 = message[_index_0] -- 2079
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2079
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2080
							_len_0 = _len_0 + 1 -- 2080
						end -- 2079
						diagnostics = _accum_0 -- 2079
					end -- 2079
					resultError = table.concat(diagnostics, "\n") -- 2081
					return -- 2082
				end -- 2078
				if codes == "" then -- 2083
					resultCodes = "" -- 2084
					return nil -- 2085
				end -- 2083
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2086
				return resultCodes -- 2087
			end, function(success) -- 2072
				if not success then -- 2088
					if resultCodes == nil then -- 2089
						resultCodes = false -- 2090
					elseif resultCodes ~= "" then -- 2091
						resultCodes = false -- 2092
						resultError = "failed to save " .. tostring(outputFile) -- 2093
					end -- 2089
				end -- 2088
			end) -- 2072
		elseif "tl" == _exp_0 then -- 2094
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2095
			if isTIC80 then -- 2096
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2097
			end -- 2096
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2098
			if codes then -- 2099
				if isTIC80 then -- 2100
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2101
				end -- 2100
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2102
				if not Content:saveAsync(outputFile, resultCodes) then -- 2103
					resultCodes = false -- 2104
					resultError = "failed to save " .. tostring(outputFile) -- 2105
				end -- 2103
			else -- 2107
				resultCodes = false -- 2107
				resultError = err -- 2108
			end -- 2099
		elseif "xml" == _exp_0 then -- 2109
			local codes, err = xml.tolua(sourceCodes) -- 2110
			if codes then -- 2111
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2112
				if not Content:saveAsync(outputFile, resultCodes) then -- 2113
					resultCodes = false -- 2114
					resultError = "failed to save " .. tostring(outputFile) -- 2115
				end -- 2113
			else -- 2117
				resultCodes = false -- 2117
				resultError = err -- 2118
			end -- 2111
		end -- 2070
	end -- 2070
	wait(function() -- 2119
		return resultCodes ~= nil -- 2119
	end) -- 2119
	if resultCodes then -- 2120
		return resultCodes -- 2121
	else -- 2123
		return nil, resultError -- 2123
	end -- 2120
	return nil -- 2046
end -- 2046
HttpServer:postSchedule("/write", function(req) -- 2125
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2126
	local buildSucceeded = false -- 2127
	local _ <close> = setmetatable({ }, { -- 2128
		__close = function() -- 2128
			return finishUpdate(buildSucceeded) -- 2128
		end -- 2128
	}) -- 2128
	do -- 2129
		local _type_0 = type(req) -- 2129
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2129
		if _tab_0 then -- 2129
			local path -- 2129
			do -- 2129
				local _obj_0 = req.body -- 2129
				local _type_1 = type(_obj_0) -- 2129
				if "table" == _type_1 or "userdata" == _type_1 then -- 2129
					path = _obj_0.path -- 2129
				end -- 2129
			end -- 2129
			local content -- 2129
			do -- 2129
				local _obj_0 = req.body -- 2129
				local _type_1 = type(_obj_0) -- 2129
				if "table" == _type_1 or "userdata" == _type_1 then -- 2129
					content = _obj_0.content -- 2129
				end -- 2129
			end -- 2129
			if path ~= nil and content ~= nil then -- 2129
				if Content:saveAsync(path, content) then -- 2130
					do -- 2131
						local _exp_0 = Path:getExt(path) -- 2131
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2131
							if '' == Path:getExt(Path:getName(path)) then -- 2132
								local resultCodes = compileFileAsync(path, content) -- 2133
								buildSucceeded = resultCodes ~= nil -- 2134
								return { -- 2135
									success = true, -- 2135
									resultCodes = resultCodes -- 2135
								} -- 2135
							end -- 2132
						end -- 2131
					end -- 2131
					buildSucceeded = true -- 2136
					return { -- 2137
						success = true -- 2137
					} -- 2137
				end -- 2130
			end -- 2129
		end -- 2129
	end -- 2129
	return { -- 2125
		success = false -- 2125
	} -- 2125
end) -- 2125
local getWaProjectDirFromFile = nil -- 2139
HttpServer:postSchedule("/build", function(req) -- 2141
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2142
	local buildSucceeded = false -- 2143
	local _ <close> = setmetatable({ }, { -- 2144
		__close = function() -- 2144
			return finishUpdate(buildSucceeded) -- 2144
		end -- 2144
	}) -- 2144
	do -- 2145
		local _type_0 = type(req) -- 2145
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2145
		if _tab_0 then -- 2145
			local path -- 2145
			do -- 2145
				local _obj_0 = req.body -- 2145
				local _type_1 = type(_obj_0) -- 2145
				if "table" == _type_1 or "userdata" == _type_1 then -- 2145
					path = _obj_0.path -- 2145
				end -- 2145
			end -- 2145
			if path ~= nil then -- 2145
				local projectRoot = req.body.projectRoot -- 2146
				if Content:isdir(path) then -- 2147
					local projDir = getWaProjectDirFromFile(path) -- 2148
					if projDir then -- 2148
						local message = Wasm:buildWaAsync(projDir) -- 2149
						if message == "" then -- 2150
							return { -- 2151
								success = true -- 2151
							} -- 2151
						else -- 2153
							return { -- 2153
								success = false, -- 2153
								message = message -- 2153
							} -- 2153
						end -- 2150
					end -- 2148
				end -- 2147
				local _exp_0 = Path:getExt(path) -- 2154
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2155
					local content = Content:loadAsync(path) -- 2156
					if content then -- 2156
						local result = godotCheckAsync(path, content, false) -- 2157
						buildSucceeded = result.success and not result.skipped -- 2158
						return { -- 2159
							success = buildSucceeded, -- 2159
							resultCodes = "", -- 2159
							info = result.info -- 2159
						} -- 2159
					end -- 2156
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2160
					if '' == Path:getExt(Path:getName(path)) then -- 2161
						local content = Content:loadAsync(path) -- 2162
						if content then -- 2162
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2163
							if resultCodes then -- 2164
								buildSucceeded = true -- 2165
								return { -- 2166
									success = true, -- 2166
									resultCodes = resultCodes -- 2166
								} -- 2166
							end -- 2164
							return { -- 2167
								success = false, -- 2167
								message = compileError or "Compilation failed" -- 2167
							} -- 2167
						end -- 2162
					end -- 2161
				elseif "wa" == _exp_0 then -- 2168
					local projDir = getWaProjectDirFromFile(path) -- 2169
					if projDir then -- 2169
						local message = Wasm:buildWaAsync(projDir) -- 2170
						if message == "" then -- 2171
							return { -- 2172
								success = true -- 2172
							} -- 2172
						else -- 2174
							return { -- 2174
								success = false, -- 2174
								message = message -- 2174
							} -- 2174
						end -- 2171
					else -- 2176
						return { -- 2176
							success = false, -- 2176
							message = 'Wa file needs a project' -- 2176
						} -- 2176
					end -- 2169
				end -- 2154
			end -- 2145
		end -- 2145
	end -- 2145
	return { -- 2141
		success = false -- 2141
	} -- 2141
end) -- 2141
local extentionLevels = { -- 2179
	vs = 2, -- 2179
	bl = 2, -- 2180
	ts = 1, -- 2181
	tsx = 1, -- 2182
	tl = 1, -- 2183
	yue = 1, -- 2184
	xml = 1, -- 2185
	lua = 0 -- 2186
} -- 2178
local visitAssets -- 2188
visitAssets = function(path, workspace, builtin, recursive) -- 2188
	if recursive == nil then -- 2188
		recursive = true -- 2188
	end -- 2188
	local children = nil -- 2189
	local dirs = Content:getDirs(path) -- 2190
	for _index_0 = 1, #dirs do -- 2191
		local dir = dirs[_index_0] -- 2191
		local dirPath = Path(path, dir) -- 2192
		if workspace then -- 2193
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2194
				goto _continue_0 -- 2195
			end -- 2194
			if isIDEWebViewProfilePath(dirPath) then -- 2196
				goto _continue_0 -- 2196
			end -- 2196
		elseif dir == ".git" or dir == ".godot" then -- 2197
			goto _continue_0 -- 2198
		end -- 2193
		if not children then -- 2199
			children = { } -- 2199
		end -- 2199
		if recursive then -- 2200
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2201
		else -- 2203
			children[#children + 1] = { -- 2204
				key = dirPath, -- 2204
				dir = true, -- 2205
				title = dir, -- 2206
				builtin = builtin, -- 2207
				isLeaf = false -- 2208
			} -- 2203
		end -- 2200
		::_continue_0:: -- 2192
	end -- 2191
	local files = Content:getFiles(path) -- 2210
	local names = { } -- 2211
	for _index_0 = 1, #files do -- 2212
		local file = files[_index_0] -- 2212
		if (".DS_Store" == file) then -- 2213
			goto _continue_1 -- 2214
		end -- 2213
		local ext = Path:getExt(file) -- 2215
		if not extentionLevels[ext] then -- 2216
			names[file] = "" -- 2217
			goto _continue_1 -- 2218
		end -- 2216
		local name = Path:getName(file) -- 2219
		ext = names[name] -- 2220
		if ext then -- 2220
			local lv1 -- 2221
			do -- 2221
				local _exp_0 = extentionLevels[ext] -- 2221
				if _exp_0 ~= nil then -- 2221
					lv1 = _exp_0 -- 2221
				else -- 2221
					lv1 = -1 -- 2221
				end -- 2221
			end -- 2221
			ext = Path:getExt(file) -- 2222
			local lv2 -- 2223
			do -- 2223
				local _exp_0 = extentionLevels[ext] -- 2223
				if _exp_0 ~= nil then -- 2223
					lv2 = _exp_0 -- 2223
				else -- 2223
					lv2 = -1 -- 2223
				end -- 2223
			end -- 2223
			if lv2 > lv1 then -- 2224
				names[name] = ext -- 2225
			elseif lv2 == lv1 then -- 2226
				names[name .. '.' .. ext] = "" -- 2227
			end -- 2224
		else -- 2229
			ext = Path:getExt(file) -- 2229
			if not extentionLevels[ext] then -- 2230
				names[file] = "" -- 2231
			else -- 2233
				names[name] = ext -- 2233
			end -- 2230
		end -- 2220
		::_continue_1:: -- 2213
	end -- 2212
	do -- 2234
		local _accum_0 = { } -- 2234
		local _len_0 = 1 -- 2234
		for name, ext in pairs(names) do -- 2234
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2234
			_len_0 = _len_0 + 1 -- 2234
		end -- 2234
		files = _accum_0 -- 2234
	end -- 2234
	for _index_0 = 1, #files do -- 2235
		local file = files[_index_0] -- 2235
		if not children then -- 2236
			children = { } -- 2236
		end -- 2236
		children[#children + 1] = { -- 2238
			key = Path(path, file), -- 2238
			dir = false, -- 2239
			title = file, -- 2240
			builtin = builtin -- 2241
		} -- 2237
	end -- 2235
	if children then -- 2243
		table.sort(children, function(a, b) -- 2244
			if a.dir == b.dir then -- 2245
				return a.title < b.title -- 2246
			else -- 2248
				return a.dir -- 2248
			end -- 2245
		end) -- 2244
	end -- 2243
	return { -- 2250
		key = path, -- 2250
		dir = true, -- 2251
		title = Path:getFilename(path), -- 2252
		builtin = builtin, -- 2253
		isLeaf = not children, -- 2254
		children = children -- 2255
	} -- 2249
end -- 2188
HttpServer:post("/assets/children", function(req) -- 2258
	do -- 2259
		local _type_0 = type(req) -- 2259
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2259
		if _tab_0 then -- 2259
			local path -- 2259
			do -- 2259
				local _obj_0 = req.body -- 2259
				local _type_1 = type(_obj_0) -- 2259
				if "table" == _type_1 or "userdata" == _type_1 then -- 2259
					path = _obj_0.path -- 2259
				end -- 2259
			end -- 2259
			if path ~= nil then -- 2259
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2260
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2261
					return { -- 2261
						success = false -- 2261
					} -- 2261
				end -- 2261
				if workspace and isIDEWebViewProfilePath(path) then -- 2262
					return { -- 2262
						success = false -- 2262
					} -- 2262
				end -- 2262
				local node = visitAssets(path, workspace, builtin, false) -- 2263
				return { -- 2264
					success = true, -- 2264
					children = node.children or { } -- 2264
				} -- 2264
			end -- 2259
		end -- 2259
	end -- 2259
	return { -- 2258
		success = false -- 2258
	} -- 2258
end) -- 2258
HttpServer:post("/assets/files", function(req) -- 2266
	do -- 2267
		local _type_0 = type(req) -- 2267
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2267
		if _tab_0 then -- 2267
			local path -- 2267
			do -- 2267
				local _obj_0 = req.body -- 2267
				local _type_1 = type(_obj_0) -- 2267
				if "table" == _type_1 or "userdata" == _type_1 then -- 2267
					path = _obj_0.path -- 2267
				end -- 2267
			end -- 2267
			if path ~= nil then -- 2267
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2268
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2269
				if not (workspace or builtin) then -- 2270
					return { -- 2270
						success = false -- 2270
					} -- 2270
				end -- 2270
				if not (Content:exist(path) and Content:isdir(path)) then -- 2271
					return { -- 2271
						success = false -- 2271
					} -- 2271
				end -- 2271
				if workspace and isIDEWebViewProfilePath(path) then -- 2272
					return { -- 2272
						success = false -- 2272
					} -- 2272
				end -- 2272
				local globs = { -- 2273
					"**", -- 2273
					"!**/.DS_Store", -- 2273
					"!**/.godot/**" -- 2273
				} -- 2273
				if workspace then -- 2274
					globs = { -- 2276
						"**", -- 2276
						"!**/.DS_Store", -- 2276
						"!**/.upload/**", -- 2277
						"!**/.download/**", -- 2277
						"!**/.www/**", -- 2278
						"!**/.build/**", -- 2278
						"!**/.git/**", -- 2279
						"!**/.cache/**", -- 2279
						"!**/.godot/**", -- 2280
						"!**/node_modules/**" -- 2281
					} -- 2275
				end -- 2274
				local files -- 2283
				do -- 2283
					local _accum_0 = { } -- 2283
					local _len_0 = 1 -- 2283
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2283
					for _index_0 = 1, #_list_0 do -- 2283
						local file = _list_0[_index_0] -- 2283
						local fullPath = Path(path, file) -- 2284
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2285
							goto _continue_0 -- 2285
						end -- 2285
						_accum_0[_len_0] = fullPath -- 2286
						_len_0 = _len_0 + 1 -- 2284
						::_continue_0:: -- 2284
					end -- 2283
					files = _accum_0 -- 2283
				end -- 2283
				return { -- 2287
					success = true, -- 2287
					files = files -- 2287
				} -- 2287
			end -- 2267
		end -- 2267
	end -- 2267
	return { -- 2266
		success = false -- 2266
	} -- 2266
end) -- 2266
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2331
	local _tab_0 = { -- 2331
		{ -- 2332
			key = Path(Content.assetPath), -- 2332
			dir = true, -- 2333
			builtin = true, -- 2334
			title = zh and "内置资源" or "Built-in", -- 2335
			children = builtinChildren -- 2336
		} -- 2331
	} -- 2338
	local _obj_0 = workspace.children or { } -- 2338
	local _idx_0 = #_tab_0 + 1 -- 2338
	for _index_0 = 1, #_obj_0 do -- 2338
		local _value_0 = _obj_0[_index_0] -- 2338
		_tab_0[_idx_0] = _value_0 -- 2338
		_idx_0 = _idx_0 + 1 -- 2338
	end -- 2338
	return _tab_0 -- 2331
end -- 2331
HttpServer:post("/assets", function(req) -- 2289
	local Entry = require("Script.Dev.Entry") -- 2290
	local engineDev = Entry.getEngineDev() -- 2291
	local workspace -- 2292
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2292
		workspace = { } -- 2293
	else -- 2295
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2295
	end -- 2292
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2296
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2297
	readme.title = zh and "说明文档" or "Readme" -- 2298
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2299
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2300
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2301
	tools.title = zh and "开发工具" or "Tools" -- 2302
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2303
	font.title = zh and "字体" or "Font" -- 2304
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2305
	lib.title = zh and "程序库" or "Lib" -- 2306
	if engineDev then -- 2307
		local _list_0 = lib.children -- 2308
		for _index_0 = 1, #_list_0 do -- 2308
			local child = _list_0[_index_0] -- 2308
			if not (child.title == "Dora") then -- 2309
				goto _continue_0 -- 2309
			end -- 2309
			local title = zh and "zh-Hans" or "en" -- 2310
			do -- 2311
				local _accum_0 = { } -- 2311
				local _len_0 = 1 -- 2311
				local _list_1 = child.children -- 2311
				for _index_1 = 1, #_list_1 do -- 2311
					local c = _list_1[_index_1] -- 2311
					if c.title ~= title then -- 2311
						_accum_0[_len_0] = c -- 2311
						_len_0 = _len_0 + 1 -- 2311
					end -- 2311
				end -- 2311
				child.children = _accum_0 -- 2311
			end -- 2311
			break -- 2312
			::_continue_0:: -- 2309
		end -- 2308
	else -- 2314
		local _accum_0 = { } -- 2314
		local _len_0 = 1 -- 2314
		local _list_0 = lib.children -- 2314
		for _index_0 = 1, #_list_0 do -- 2314
			local child = _list_0[_index_0] -- 2314
			if child.title ~= "Dora" then -- 2314
				_accum_0[_len_0] = child -- 2314
				_len_0 = _len_0 + 1 -- 2314
			end -- 2314
		end -- 2314
		lib.children = _accum_0 -- 2314
	end -- 2307
	local builtinChildren = { -- 2315
		readme, -- 2315
		apiDoc, -- 2315
		tools, -- 2315
		font, -- 2315
		lib -- 2315
	} -- 2315
	if engineDev then -- 2316
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2317
		do -- 2318
			local _obj_0 = dev.children -- 2318
			_obj_0[#_obj_0 + 1] = { -- 2319
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2319
				dir = false, -- 2320
				builtin = true, -- 2321
				title = "init.yue" -- 2322
			} -- 2318
		end -- 2318
		builtinChildren[#builtinChildren + 1] = dev -- 2324
	end -- 2316
	return { -- 2326
		key = Content.writablePath, -- 2326
		dir = true, -- 2327
		root = true, -- 2328
		title = "Assets", -- 2329
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2330
	} -- 2325
end) -- 2289
HttpServer:post("/entry/list", function(req) -- 2342
	local Entry = require("Script.Dev.Entry") -- 2343
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2344
	res.success = true -- 2345
	return res -- 2346
end) -- 2342
HttpServer:post("/run/status", function() -- 2348
	local Entry = require("Script.Dev.Entry") -- 2349
	return Entry.getCurrentEntryStatus() -- 2350
end) -- 2348
HttpServer:postSchedule("/run", function(req) -- 2352
	do -- 2353
		local _type_0 = type(req) -- 2353
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2353
		if _tab_0 then -- 2353
			local file -- 2353
			do -- 2353
				local _obj_0 = req.body -- 2353
				local _type_1 = type(_obj_0) -- 2353
				if "table" == _type_1 or "userdata" == _type_1 then -- 2353
					file = _obj_0.file -- 2353
				end -- 2353
			end -- 2353
			if file ~= nil then -- 2353
				if not (type(file) == "string" and file ~= "") then -- 2354
					return { -- 2354
						success = false -- 2354
					} -- 2354
				end -- 2354
				if not Content:isAbsolutePath(file) then -- 2355
					local devFile = Path(Content.writablePath, file) -- 2356
					if Content:exist(devFile) then -- 2357
						file = devFile -- 2357
					end -- 2357
				end -- 2355
				local asProj = req.body.asProj -- 2358
				local isDir = Content:exist(file) and Content:isdir(file) -- 2359
				if isDir and asProj == false then -- 2360
					return { -- 2360
						success = false -- 2360
					} -- 2360
				end -- 2360
				local Entry = require("Script.Dev.Entry") -- 2361
				local workDir -- 2362
				if asProj or (isDir and asProj == nil) then -- 2363
					local projectRoot = req.body.projectRoot -- 2364
					if isDir then -- 2365
						workDir = file -- 2366
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2367
						workDir = projectRoot -- 2368
					else -- 2370
						workDir = getProjectDirFromFile(file) -- 2370
					end -- 2365
					if not (workDir and isProjectRootDir(workDir)) then -- 2371
						return { -- 2371
							success = false, -- 2371
							err = "Project has no Dora init entry." -- 2371
						} -- 2371
					end -- 2371
					Entry.allClear() -- 2372
					local target = Path(workDir, "init") -- 2373
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2374
					local success, err = Entry.enterEntryAsync({ -- 2375
						entryName = "Project", -- 2375
						fileName = target, -- 2375
						workDir = workDir, -- 2375
						projectRoot = workDir, -- 2375
						runKind = "project" -- 2375
					}) -- 2375
					if success and not err and req.body.waitForFrame == true then -- 2376
						local RunTransition = require("Script.Dev.RunTransition") -- 2377
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2378
					end -- 2376
					return { -- 2379
						success = success, -- 2379
						target = Path:getName(workDir), -- 2379
						err = err -- 2379
					} -- 2379
				else -- 2381
					workDir = getProjectDirFromFile(file) -- 2381
					if not workDir and Path:getExt(file) == "wasm" then -- 2382
						local parent = Path:getPath(file) -- 2383
						if Content:exist(Path(parent, "wa.mod")) then -- 2384
							workDir = parent -- 2385
						end -- 2384
					end -- 2382
				end -- 2363
				Entry.allClear() -- 2386
				file = Path:replaceExt(file, "") -- 2387
				local entry = { -- 2389
					entryName = Path:getName(file), -- 2389
					fileName = file, -- 2390
					runKind = "file" -- 2391
				} -- 2388
				if workDir then -- 2392
					entry.workDir = workDir -- 2393
					entry.projectRoot = workDir -- 2394
				end -- 2392
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2395
				local success, err = Entry.enterEntryAsync(entry) -- 2396
				if success and not err and req.body.waitForFrame == true then -- 2397
					local RunTransition = require("Script.Dev.RunTransition") -- 2398
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2399
				end -- 2397
				return { -- 2400
					success = success, -- 2400
					err = err -- 2400
				} -- 2400
			end -- 2353
		end -- 2353
	end -- 2353
	return { -- 2352
		success = false -- 2352
	} -- 2352
end) -- 2352
local _anon_func_7 = function(result) -- 2442
	if result.success then -- 2442
		return nil -- 2442
	else -- 2442
		return "PREVIEW_FAILED" -- 2442
	end -- 2442
end -- 2442
HttpServer:postSchedule("/agent/preview", function(req) -- 2402
	local releaseAgent = AgentHost.acquire() -- 2403
	local _ <close> = setmetatable({ }, { -- 2404
		__close = function() -- 2404
			return releaseAgent() -- 2404
		end -- 2404
	}) -- 2404
	do -- 2405
		local _type_0 = type(req) -- 2405
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2405
		if _tab_0 then -- 2405
			local projectRoot -- 2405
			do -- 2405
				local _obj_0 = req.body -- 2405
				local _type_1 = type(_obj_0) -- 2405
				if "table" == _type_1 or "userdata" == _type_1 then -- 2405
					projectRoot = _obj_0.projectRoot -- 2405
				end -- 2405
			end -- 2405
			if projectRoot ~= nil then -- 2405
				if not getProjectSourceRoot(projectRoot) then -- 2406
					return { -- 2406
						success = false, -- 2406
						code = "INVALID_PROJECT", -- 2406
						message = "projectRoot must be an existing absolute directory" -- 2406
					} -- 2406
				end -- 2406
				local entryFile = req.body.entry or "init.lua" -- 2407
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2408
					return { -- 2408
						success = false, -- 2408
						code = "INVALID_ENTRY", -- 2408
						message = "entry must be a non-empty project-relative path" -- 2408
					} -- 2408
				end -- 2408
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2409
					0.5 -- 2409
				} -- 2409
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2410
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2411
					return { -- 2411
						success = false, -- 2411
						code = "INVALID_QUEUE_TIMEOUT", -- 2411
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2411
					} -- 2411
				end -- 2411
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2412
				local AgentOperation = require("Agent.Tool.Operation") -- 2413
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2414
				local requestId = AgentOperation.createOperationId() -- 2415
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2416
				if not enqueued.success then -- 2417
					return { -- 2417
						success = false, -- 2417
						code = "ENTRY_QUEUE_REJECTED", -- 2417
						message = enqueued.message -- 2417
					} -- 2417
				end -- 2417
				local queuedAt = App.runningTime -- 2418
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2419
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2420
						local state = agentEntryRunQueue:get(requestId) -- 2421
						agentEntryRunQueue:cancel(requestId) -- 2422
						return { -- 2424
							success = false, -- 2424
							code = "ENTRY_QUEUE_TIMEOUT", -- 2425
							message = "timed out waiting for the Dora entry runtime", -- 2426
							requestId = requestId, -- 2427
							queuePosition = state.position -- 2428
						} -- 2423
					end -- 2420
					sleep() -- 2429
				end -- 2419
				local queueWaitSeconds = App.runningTime - queuedAt -- 2430
				local _ <close> = setmetatable({ }, { -- 2431
					__close = function() -- 2431
						return agentEntryRunQueue:release(requestId) -- 2431
					end -- 2431
				}) -- 2431
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2432
				local Entry = require("Script.Dev.Entry") -- 2433
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2435
					workDir = projectRoot, -- 2435
					operationId = requestId, -- 2436
					print = function() end -- 2437
				}, Entry) -- 2434
				local result = preview({ -- 2439
					entry = entryFile, -- 2439
					captureAtSeconds = captureAtSeconds -- 2439
				}) -- 2439
				return { -- 2441
					success = result.success, -- 2441
					code = _anon_func_7(result), -- 2442
					message = result.message, -- 2443
					requestId = requestId, -- 2444
					queueWaitSeconds = queueWaitSeconds, -- 2445
					interruptedUserRun = result.interruptedUserRun, -- 2446
					files = result.files, -- 2447
					frames = result.frames -- 2448
				} -- 2440
			end -- 2405
		end -- 2405
	end -- 2405
	return { -- 2402
		success = false, -- 2402
		message = "invalid call" -- 2402
	} -- 2402
end) -- 2402
HttpServer:postSchedule("/agent/command", function(req) -- 2450
	local releaseAgent = AgentHost.acquire() -- 2451
	local _ <close> = setmetatable({ }, { -- 2452
		__close = function() -- 2452
			return releaseAgent() -- 2452
		end -- 2452
	}) -- 2452
	do -- 2453
		local _type_0 = type(req) -- 2453
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2453
		if _tab_0 then -- 2453
			local body = req.body -- 2453
			if body ~= nil then -- 2453
				local projectRoot = body.projectRoot -- 2454
				if not getProjectSourceRoot(projectRoot) then -- 2455
					return { -- 2455
						success = false, -- 2455
						code = "INVALID_PROJECT", -- 2455
						message = "projectRoot must be an existing absolute directory" -- 2455
					} -- 2455
				end -- 2455
				local AgentValidation = require("Agent.Tool.Validation") -- 2456
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2457
				if not validated.success then -- 2458
					return { -- 2458
						success = false, -- 2458
						code = "INVALID_COMMAND", -- 2458
						message = validated.message -- 2458
					} -- 2458
				end -- 2458
				local input = validated.value -- 2459
				local AgentCommand = require("Agent.Tool.Command") -- 2460
				local result = nil -- 2461
				local failure = nil -- 2462
				local promise = AgentCommand.executeCommand({ -- 2464
					workDir = projectRoot, -- 2464
					mode = input.mode, -- 2465
					code = input.code, -- 2466
					command = input.command, -- 2467
					cwd = input.cwd, -- 2468
					timeoutSeconds = input.timeoutSeconds -- 2469
				}) -- 2463
				promise:addCallbacks((function(_, value) -- 2470
					result = value -- 2470
				end), (function(_, err) -- 2470
					failure = tostring(err) -- 2470
				end)) -- 2470
				wait(function() -- 2471
					return result ~= nil or failure ~= nil -- 2471
				end) -- 2471
				if failure then -- 2472
					return { -- 2472
						success = false, -- 2472
						code = "COMMAND_BRIDGE_FAILED", -- 2472
						message = failure -- 2472
					} -- 2472
				end -- 2472
				if not result.success then -- 2473
					result.code = "COMMAND_FAILED" -- 2474
				end -- 2473
				return result -- 2475
			end -- 2453
		end -- 2453
	end -- 2453
	return { -- 2450
		success = false, -- 2450
		code = "INVALID_COMMAND", -- 2450
		message = "invalid call" -- 2450
	} -- 2450
end) -- 2450
HttpServer:postSchedule("/stop", function() -- 2477
	local Entry = require("Script.Dev.Entry") -- 2478
	return { -- 2479
		success = Entry.stop() -- 2479
	} -- 2479
end) -- 2477
local minifyAsync -- 2481
minifyAsync = function(sourcePath, minifyPath) -- 2481
	if not Content:exist(sourcePath) then -- 2482
		return -- 2482
	end -- 2482
	local Entry = require("Script.Dev.Entry") -- 2483
	local errors = { } -- 2484
	local files = Entry.getAllFiles(sourcePath, { -- 2485
		"lua" -- 2485
	}, true) -- 2485
	do -- 2486
		local _accum_0 = { } -- 2486
		local _len_0 = 1 -- 2486
		for _index_0 = 1, #files do -- 2486
			local file = files[_index_0] -- 2486
			if file:sub(1, 1) ~= '.' then -- 2486
				_accum_0[_len_0] = file -- 2486
				_len_0 = _len_0 + 1 -- 2486
			end -- 2486
		end -- 2486
		files = _accum_0 -- 2486
	end -- 2486
	local paths -- 2487
	do -- 2487
		local _tbl_0 = { } -- 2487
		for _index_0 = 1, #files do -- 2487
			local file = files[_index_0] -- 2487
			_tbl_0[Path:getPath(file)] = true -- 2487
		end -- 2487
		paths = _tbl_0 -- 2487
	end -- 2487
	for path in pairs(paths) do -- 2488
		Content:mkdir(Path(minifyPath, path)) -- 2488
	end -- 2488
	local _ <close> = setmetatable({ }, { -- 2489
		__close = function() -- 2489
			package.loaded["luaminify.FormatMini"] = nil -- 2490
			package.loaded["luaminify.ParseLua"] = nil -- 2491
			package.loaded["luaminify.Scope"] = nil -- 2492
			package.loaded["luaminify.Util"] = nil -- 2493
		end -- 2489
	}) -- 2489
	local FormatMini -- 2494
	do -- 2494
		local _obj_0 = require("luaminify") -- 2494
		FormatMini = _obj_0.FormatMini -- 2494
	end -- 2494
	local fileCount = #files -- 2495
	local count = 0 -- 2496
	for _index_0 = 1, #files do -- 2497
		local file = files[_index_0] -- 2497
		thread(function() -- 2498
			local _ <close> = setmetatable({ }, { -- 2499
				__close = function() -- 2499
					count = count + 1 -- 2499
				end -- 2499
			}) -- 2499
			local input = Path(sourcePath, file) -- 2500
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2501
			if Content:exist(input) then -- 2502
				local sourceCodes = Content:loadAsync(input) -- 2503
				local res, err = FormatMini(sourceCodes) -- 2504
				if res then -- 2505
					Content:saveAsync(output, res) -- 2506
					return print("Minify " .. tostring(file)) -- 2507
				else -- 2509
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2509
				end -- 2505
			else -- 2511
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2511
			end -- 2502
		end) -- 2498
		sleep() -- 2512
	end -- 2497
	wait(function() -- 2513
		return count == fileCount -- 2513
	end) -- 2513
	if #errors > 0 then -- 2514
		print(table.concat(errors, '\n')) -- 2515
	end -- 2514
	print("Obfuscation done.") -- 2516
	return files -- 2517
end -- 2481
local zipping = false -- 2519
HttpServer:postSchedule("/zip", function(req) -- 2520
	do -- 2521
		local _type_0 = type(req) -- 2521
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2521
		if _tab_0 then -- 2521
			local path -- 2521
			do -- 2521
				local _obj_0 = req.body -- 2521
				local _type_1 = type(_obj_0) -- 2521
				if "table" == _type_1 or "userdata" == _type_1 then -- 2521
					path = _obj_0.path -- 2521
				end -- 2521
			end -- 2521
			local zipFile -- 2521
			do -- 2521
				local _obj_0 = req.body -- 2521
				local _type_1 = type(_obj_0) -- 2521
				if "table" == _type_1 or "userdata" == _type_1 then -- 2521
					zipFile = _obj_0.zipFile -- 2521
				end -- 2521
			end -- 2521
			local obfuscated -- 2521
			do -- 2521
				local _obj_0 = req.body -- 2521
				local _type_1 = type(_obj_0) -- 2521
				if "table" == _type_1 or "userdata" == _type_1 then -- 2521
					obfuscated = _obj_0.obfuscated -- 2521
				end -- 2521
			end -- 2521
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2521
				if zipping then -- 2522
					goto failed -- 2522
				end -- 2522
				zipping = true -- 2523
				local _ <close> = setmetatable({ }, { -- 2524
					__close = function() -- 2524
						zipping = false -- 2524
					end -- 2524
				}) -- 2524
				if not Content:exist(path) then -- 2525
					goto failed -- 2525
				end -- 2525
				Content:mkdir(Path:getPath(zipFile)) -- 2526
				if obfuscated then -- 2527
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2528
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2529
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2530
					Content:remove(scriptPath) -- 2531
					Content:remove(obfuscatedPath) -- 2532
					Content:remove(tempPath) -- 2533
					Content:mkdir(scriptPath) -- 2534
					Content:mkdir(obfuscatedPath) -- 2535
					Content:mkdir(tempPath) -- 2536
					if not Content:copyAsync(path, tempPath) then -- 2537
						goto failed -- 2537
					end -- 2537
					local Entry = require("Script.Dev.Entry") -- 2538
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2539
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2540
						"tl", -- 2540
						"yue", -- 2540
						"lua", -- 2540
						"ts", -- 2540
						"tsx", -- 2540
						"vs", -- 2540
						"bl", -- 2540
						"xml", -- 2540
						"wa", -- 2540
						"mod" -- 2540
					}, true) -- 2540
					for _index_0 = 1, #scriptFiles do -- 2541
						local file = scriptFiles[_index_0] -- 2541
						Content:remove(Path(tempPath, file)) -- 2542
					end -- 2541
					for _index_0 = 1, #luaFiles do -- 2543
						local file = luaFiles[_index_0] -- 2543
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2544
					end -- 2543
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2545
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2546
					end) then -- 2545
						goto failed -- 2545
					end -- 2545
					return { -- 2547
						success = true -- 2547
					} -- 2547
				else -- 2549
					return { -- 2549
						success = Content:zipAsync(path, zipFile, function(file) -- 2549
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2550
						end) -- 2549
					} -- 2549
				end -- 2527
			end -- 2521
		end -- 2521
	end -- 2521
	::failed:: -- 2551
	return { -- 2520
		success = false -- 2520
	} -- 2520
end) -- 2520
HttpServer:postSchedule("/unzip", function(req) -- 2553
	do -- 2554
		local _type_0 = type(req) -- 2554
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2554
		if _tab_0 then -- 2554
			local zipFile -- 2554
			do -- 2554
				local _obj_0 = req.body -- 2554
				local _type_1 = type(_obj_0) -- 2554
				if "table" == _type_1 or "userdata" == _type_1 then -- 2554
					zipFile = _obj_0.zipFile -- 2554
				end -- 2554
			end -- 2554
			local path -- 2554
			do -- 2554
				local _obj_0 = req.body -- 2554
				local _type_1 = type(_obj_0) -- 2554
				if "table" == _type_1 or "userdata" == _type_1 then -- 2554
					path = _obj_0.path -- 2554
				end -- 2554
			end -- 2554
			if zipFile ~= nil and path ~= nil then -- 2554
				return { -- 2555
					success = Content:unzipAsync(zipFile, path, function(file) -- 2555
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2556
					end) -- 2555
				} -- 2555
			end -- 2554
		end -- 2554
	end -- 2554
	return { -- 2553
		success = false -- 2553
	} -- 2553
end) -- 2553
HttpServer:post("/editing-info", function(req) -- 2558
	local Entry = require("Script.Dev.Entry") -- 2559
	local config = Entry.getConfig() -- 2560
	local _type_0 = type(req) -- 2561
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2561
	local _match_0 = false -- 2561
	if _tab_0 then -- 2561
		local editingInfo -- 2561
		do -- 2561
			local _obj_0 = req.body -- 2561
			local _type_1 = type(_obj_0) -- 2561
			if "table" == _type_1 or "userdata" == _type_1 then -- 2561
				editingInfo = _obj_0.editingInfo -- 2561
			end -- 2561
		end -- 2561
		if editingInfo ~= nil then -- 2561
			_match_0 = true -- 2561
			config.editingInfo = editingInfo -- 2562
			return { -- 2563
				success = true -- 2563
			} -- 2563
		end -- 2561
	end -- 2561
	if not _match_0 then -- 2561
		if not (config.editingInfo ~= nil) then -- 2565
			local folder -- 2566
			if App.locale:match('^zh') then -- 2566
				folder = 'zh-Hans' -- 2566
			else -- 2566
				folder = 'en' -- 2566
			end -- 2566
			config.editingInfo = json.encode({ -- 2568
				index = 0, -- 2568
				files = { -- 2570
					{ -- 2571
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2571
						title = "welcome.md" -- 2572
					} -- 2570
				} -- 2569
			}) -- 2567
		end -- 2565
		return { -- 2576
			success = true, -- 2576
			editingInfo = config.editingInfo -- 2576
		} -- 2576
	end -- 2561
end) -- 2558
HttpServer:post("/command", function(req) -- 2578
	do -- 2579
		local _type_0 = type(req) -- 2579
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2579
		if _tab_0 then -- 2579
			local code -- 2579
			do -- 2579
				local _obj_0 = req.body -- 2579
				local _type_1 = type(_obj_0) -- 2579
				if "table" == _type_1 or "userdata" == _type_1 then -- 2579
					code = _obj_0.code -- 2579
				end -- 2579
			end -- 2579
			local log -- 2579
			do -- 2579
				local _obj_0 = req.body -- 2579
				local _type_1 = type(_obj_0) -- 2579
				if "table" == _type_1 or "userdata" == _type_1 then -- 2579
					log = _obj_0.log -- 2579
				end -- 2579
			end -- 2579
			if code ~= nil and log ~= nil then -- 2579
				emit("AppCommand", code, log) -- 2580
				return { -- 2581
					success = true -- 2581
				} -- 2581
			end -- 2579
		end -- 2579
	end -- 2579
	return { -- 2578
		success = false -- 2578
	} -- 2578
end) -- 2578
HttpServer:post("/log/save", function() -- 2583
	local folder = ".download" -- 2584
	local fullLogFile = "dora_full_logs.txt" -- 2585
	local fullFolder = Path(Content.writablePath, folder) -- 2586
	Content:mkdir(fullFolder) -- 2587
	local logPath = Path(fullFolder, fullLogFile) -- 2588
	if App:saveLog(logPath) then -- 2589
		return { -- 2590
			success = true, -- 2590
			path = Path(folder, fullLogFile) -- 2590
		} -- 2590
	end -- 2589
	return { -- 2583
		success = false -- 2583
	} -- 2583
end) -- 2583
local tailLines -- 2592
tailLines = function(text, count) -- 2592
	local lines = { } -- 2593
	text = text:gsub("\r\n", "\n") -- 2594
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2595
		lines[#lines + 1] = line -- 2596
	end -- 2595
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2597
		table.remove(lines) -- 2598
	end -- 2597
	local start = math.max(1, #lines - count + 1) -- 2599
	local out = { } -- 2600
	for i = start, #lines do -- 2601
		out[#out + 1] = lines[i] -- 2602
	end -- 2601
	return table.concat(out, "\n") -- 2603
end -- 2592
HttpServer:post("/log", function(req) -- 2605
	local count = 100 -- 2606
	if req and req.body and req.body.count ~= nil then -- 2607
		count = req.body.count -- 2608
	end -- 2607
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2609
		return { -- 2610
			success = false, -- 2610
			message = "count must be a positive integer" -- 2610
		} -- 2610
	end -- 2609
	local folder = ".download" -- 2611
	local fullLogFile = "dora_full_logs.txt" -- 2612
	local fullFolder = Path(Content.writablePath, folder) -- 2613
	Content:mkdir(fullFolder) -- 2614
	local logPath = Path(fullFolder, fullLogFile) -- 2615
	if App:saveLog(logPath) then -- 2616
		local text = Content:load(logPath) -- 2617
		if text then -- 2618
			return { -- 2619
				success = true, -- 2619
				log = tailLines(text, count) -- 2619
			} -- 2619
		else -- 2621
			return { -- 2621
				success = false, -- 2621
				message = "failed to read log" -- 2621
			} -- 2621
		end -- 2618
	else -- 2623
		return { -- 2623
			success = false, -- 2623
			message = "failed to save log" -- 2623
		} -- 2623
	end -- 2616
	return { -- 2605
		success = false -- 2605
	} -- 2605
end) -- 2605
HttpServer:post("/yarn/check", function(req) -- 2625
	local yarncompile = require("yarncompile") -- 2626
	do -- 2627
		local _type_0 = type(req) -- 2627
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2627
		if _tab_0 then -- 2627
			local code -- 2627
			do -- 2627
				local _obj_0 = req.body -- 2627
				local _type_1 = type(_obj_0) -- 2627
				if "table" == _type_1 or "userdata" == _type_1 then -- 2627
					code = _obj_0.code -- 2627
				end -- 2627
			end -- 2627
			if code ~= nil then -- 2627
				local jsonObject = json.decode(code) -- 2628
				if jsonObject then -- 2628
					local errors = { } -- 2629
					local _list_0 = jsonObject.nodes -- 2630
					for _index_0 = 1, #_list_0 do -- 2630
						local node = _list_0[_index_0] -- 2630
						local title, body = node.title, node.body -- 2631
						local luaCode, err = yarncompile(body) -- 2632
						if not luaCode then -- 2632
							errors[#errors + 1] = title .. ":" .. err -- 2633
						end -- 2632
					end -- 2630
					return { -- 2634
						success = true, -- 2634
						syntaxError = table.concat(errors, "\n\n") -- 2634
					} -- 2634
				end -- 2628
			end -- 2627
		end -- 2627
	end -- 2627
	return { -- 2625
		success = false -- 2625
	} -- 2625
end) -- 2625
HttpServer:post("/yarn/check-file", function(req) -- 2636
	local yarncompile = require("yarncompile") -- 2637
	do -- 2638
		local _type_0 = type(req) -- 2638
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2638
		if _tab_0 then -- 2638
			local code -- 2638
			do -- 2638
				local _obj_0 = req.body -- 2638
				local _type_1 = type(_obj_0) -- 2638
				if "table" == _type_1 or "userdata" == _type_1 then -- 2638
					code = _obj_0.code -- 2638
				end -- 2638
			end -- 2638
			if code ~= nil then -- 2638
				local res, _, err = yarncompile(code, true) -- 2639
				if not res then -- 2639
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2640
					return { -- 2641
						success = false, -- 2641
						message = message, -- 2641
						line = line, -- 2641
						column = column, -- 2641
						node = node -- 2641
					} -- 2641
				end -- 2639
			end -- 2638
		end -- 2638
	end -- 2638
	return { -- 2636
		success = true -- 2636
	} -- 2636
end) -- 2636
getWaProjectDirFromFile = function(file) -- 2643
	local current -- 2644
	if Content:isdir(file) then -- 2644
		current = file -- 2644
	else -- 2644
		current = Path:getPath(file) -- 2644
	end -- 2644
	if current == "" then -- 2645
		return nil -- 2645
	end -- 2645
	repeat -- 2646
		local modPath = Path(current, "wa.mod") -- 2647
		if Content:exist(modPath) then -- 2648
			return current, modPath -- 2649
		end -- 2648
		local parent = Path:getPath(current) -- 2650
		if parent == "" or parent == current then -- 2651
			break -- 2651
		end -- 2651
		current = parent -- 2652
	until false -- 2646
	return nil -- 2654
end -- 2643
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2656
	do -- 2657
		local _type_0 = type(req) -- 2657
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2657
		if _tab_0 then -- 2657
			local path -- 2657
			do -- 2657
				local _obj_0 = req.body -- 2657
				local _type_1 = type(_obj_0) -- 2657
				if "table" == _type_1 or "userdata" == _type_1 then -- 2657
					path = _obj_0.path -- 2657
				end -- 2657
			end -- 2657
			if path ~= nil then -- 2657
				local projDir = getWaProjectDirFromFile(path) -- 2658
				if projDir then -- 2658
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2659
					if not Content:exist(sourceDoraPath) then -- 2660
						return { -- 2661
							success = false, -- 2661
							message = "missing dora template" -- 2661
						} -- 2661
					end -- 2660
					local targetVendorPath = Path(projDir, "vendor") -- 2662
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2663
					if not Content:exist(targetVendorPath) then -- 2664
						if not Content:mkdir(targetVendorPath) then -- 2665
							return { -- 2666
								success = false, -- 2666
								message = "failed to create vendor folder" -- 2666
							} -- 2666
						end -- 2665
					elseif not Content:isdir(targetVendorPath) then -- 2667
						return { -- 2668
							success = false, -- 2668
							message = "vendor path is not a folder" -- 2668
						} -- 2668
					end -- 2664
					if Content:exist(targetDoraPath) then -- 2669
						if not Content:remove(targetDoraPath) then -- 2670
							return { -- 2671
								success = false, -- 2671
								message = "failed to remove old dora" -- 2671
							} -- 2671
						end -- 2670
					end -- 2669
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2672
						return { -- 2673
							success = false, -- 2673
							message = "failed to copy dora" -- 2673
						} -- 2673
					end -- 2672
					return { -- 2674
						success = true -- 2674
					} -- 2674
				else -- 2676
					return { -- 2676
						success = false, -- 2676
						message = 'Wa file needs a project' -- 2676
					} -- 2676
				end -- 2658
			end -- 2657
		end -- 2657
	end -- 2657
	return { -- 2656
		success = false, -- 2656
		message = "invalid call" -- 2656
	} -- 2656
end) -- 2656
HttpServer:postSchedule("/wa/build", function(req) -- 2678
	do -- 2679
		local _type_0 = type(req) -- 2679
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2679
		if _tab_0 then -- 2679
			local path -- 2679
			do -- 2679
				local _obj_0 = req.body -- 2679
				local _type_1 = type(_obj_0) -- 2679
				if "table" == _type_1 or "userdata" == _type_1 then -- 2679
					path = _obj_0.path -- 2679
				end -- 2679
			end -- 2679
			if path ~= nil then -- 2679
				local projDir = getWaProjectDirFromFile(path) -- 2680
				if projDir then -- 2680
					local message = Wasm:buildWaAsync(projDir) -- 2681
					if message == "" then -- 2682
						return { -- 2683
							success = true -- 2683
						} -- 2683
					else -- 2685
						return { -- 2685
							success = false, -- 2685
							message = message -- 2685
						} -- 2685
					end -- 2682
				else -- 2687
					return { -- 2687
						success = false, -- 2687
						message = 'Wa file needs a project' -- 2687
					} -- 2687
				end -- 2680
			end -- 2679
		end -- 2679
	end -- 2679
	return { -- 2688
		success = false, -- 2688
		message = 'failed to build' -- 2688
	} -- 2688
end) -- 2678
HttpServer:postSchedule("/wa/format", function(req) -- 2690
	do -- 2691
		local _type_0 = type(req) -- 2691
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2691
		if _tab_0 then -- 2691
			local file -- 2691
			do -- 2691
				local _obj_0 = req.body -- 2691
				local _type_1 = type(_obj_0) -- 2691
				if "table" == _type_1 or "userdata" == _type_1 then -- 2691
					file = _obj_0.file -- 2691
				end -- 2691
			end -- 2691
			if file ~= nil then -- 2691
				local code = Wasm:formatWaAsync(file) -- 2692
				if code == "" then -- 2693
					return { -- 2694
						success = false -- 2694
					} -- 2694
				else -- 2696
					return { -- 2696
						success = true, -- 2696
						code = code -- 2696
					} -- 2696
				end -- 2693
			end -- 2691
		end -- 2691
	end -- 2691
	return { -- 2697
		success = false -- 2697
	} -- 2697
end) -- 2690
HttpServer:postSchedule("/wa/create", function(req) -- 2699
	do -- 2700
		local _type_0 = type(req) -- 2700
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2700
		if _tab_0 then -- 2700
			local path -- 2700
			do -- 2700
				local _obj_0 = req.body -- 2700
				local _type_1 = type(_obj_0) -- 2700
				if "table" == _type_1 or "userdata" == _type_1 then -- 2700
					path = _obj_0.path -- 2700
				end -- 2700
			end -- 2700
			if path ~= nil then -- 2700
				if not Content:exist(Path:getPath(path)) then -- 2701
					return { -- 2702
						success = false, -- 2702
						message = "target path not existed" -- 2702
					} -- 2702
				end -- 2701
				if Content:exist(path) then -- 2703
					return { -- 2704
						success = false, -- 2704
						message = "target project folder existed" -- 2704
					} -- 2704
				end -- 2703
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2705
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2706
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2707
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2708
					return { -- 2711
						success = false, -- 2711
						message = "missing template project" -- 2711
					} -- 2711
				end -- 2708
				if not Content:mkdir(path) then -- 2712
					return { -- 2713
						success = false, -- 2713
						message = "failed to create project folder" -- 2713
					} -- 2713
				end -- 2712
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2714
					Content:remove(path) -- 2715
					return { -- 2716
						success = false, -- 2716
						message = "failed to copy template" -- 2716
					} -- 2716
				end -- 2714
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2717
					Content:remove(path) -- 2718
					return { -- 2719
						success = false, -- 2719
						message = "failed to copy template" -- 2719
					} -- 2719
				end -- 2717
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2720
					Content:remove(path) -- 2721
					return { -- 2722
						success = false, -- 2722
						message = "failed to copy template" -- 2722
					} -- 2722
				end -- 2720
				return { -- 2723
					success = true -- 2723
				} -- 2723
			end -- 2700
		end -- 2700
	end -- 2700
	return { -- 2699
		success = false, -- 2699
		message = "invalid call" -- 2699
	} -- 2699
end) -- 2699
local tsSnapshotGlobs = { -- 2726
	"**/*.ts", -- 2726
	"**/*.tsx", -- 2727
	"**/*.lua", -- 2728
	"!**/.*/**", -- 2729
	"!**/node_modules/**", -- 2730
	"!**/CMakeFiles/**" -- 2731
} -- 2725
local luaRuntimeModules -- 2733
do -- 2733
	local modules = { } -- 2734
	for name in pairs(_compilerRuntimeModules or { }) do -- 2735
		modules[#modules + 1] = name -- 2736
	end -- 2735
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2737
	for _index_0 = 1, #_list_0 do -- 2737
		local name = _list_0[_index_0] -- 2737
		modules[#modules + 1] = name -- 2738
	end -- 2737
	table.sort(modules) -- 2739
	luaRuntimeModules = modules -- 2740
end -- 2733
HttpServer:post("/ts/runtime-modules", function() -- 2742
	return { -- 2742
		success = true, -- 2742
		luaRuntimeModules = luaRuntimeModules, -- 2742
		assetPath = Content.assetPath -- 2742
	} -- 2742
end) -- 2742
local compilerDeclarationRoot -- 2744
compilerDeclarationRoot = function() -- 2744
	local locale -- 2745
	if App.locale:match('^zh') then -- 2745
		locale = 'zh-Hans' -- 2745
	else -- 2745
		locale = 'en' -- 2745
	end -- 2745
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2746
end -- 2744
local compilerDefaultLib -- 2748
compilerDefaultLib = function() -- 2748
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2748
end -- 2748
local _anon_func_8 = function(file) -- 2778
	local _val_0 = Path:getExt(file) -- 2778
	return "ts" == _val_0 or "tsx" == _val_0 -- 2778
end -- 2778
local collectTSVirtualFiles -- 2750
collectTSVirtualFiles = function(sourceRoot) -- 2750
	local files = { } -- 2751
	local seen = { } -- 2752
	local addFile -- 2753
	addFile = function(file, moduleName, virtualFile) -- 2753
		if moduleName == nil then -- 2753
			moduleName = nil -- 2753
		end -- 2753
		if virtualFile == nil then -- 2753
			virtualFile = nil -- 2753
		end -- 2753
		if App.elapsedTime >= 0.004 then -- 2755
			sleep() -- 2755
		end -- 2755
		local targetFile = virtualFile or file -- 2756
		do -- 2757
			local entry = seen[targetFile] -- 2757
			if entry then -- 2757
				if moduleName and moduleName ~= "" then -- 2758
					entry.moduleName = moduleName -- 2758
				end -- 2758
				return -- 2759
			end -- 2757
		end -- 2757
		local content = Content:load(file) -- 2760
		if content then -- 2760
			local entry = { -- 2761
				file = targetFile, -- 2761
				content = content -- 2761
			} -- 2761
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2762
				entry.sourcePath = file -- 2762
			end -- 2762
			if moduleName and moduleName ~= "" then -- 2763
				entry.moduleName = moduleName -- 2763
			end -- 2763
			seen[targetFile] = entry -- 2764
			files[#files + 1] = entry -- 2765
		end -- 2760
	end -- 2753
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2766
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2767
		local builtinPrefix -- 2769
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2769
			builtinPrefix = "Script/" -- 2770
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2771
			builtinPrefix = "" -- 2772
		else -- 2774
			builtinPrefix = nil -- 2774
		end -- 2769
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2775
		for _index_0 = 1, #_list_0 do -- 2775
			local subFile = _list_0[_index_0] -- 2775
			local file = Path(sourceRoot, subFile) -- 2776
			local moduleName = nil -- 2777
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2778
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2779
				if relative then -- 2779
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2780
				end -- 2779
			end -- 2778
			addFile(file, moduleName) -- 2781
		end -- 2775
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2782
		if Content:isdir(libraryRoot) then -- 2783
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2784
			for _index_0 = 1, #_list_1 do -- 2784
				local subFile = _list_1[_index_0] -- 2784
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2785
			end -- 2784
		end -- 2783
	end -- 2766
	local _list_0 = { -- 2786
		"Dev", -- 2786
		"Tools" -- 2786
	} -- 2786
	for _index_0 = 1, #_list_0 do -- 2786
		local namespace = _list_0[_index_0] -- 2786
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2787
		if Content:isdir(builtinRoot) then -- 2788
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2789
			for _index_1 = 1, #_list_1 do -- 2789
				local subFile = _list_1[_index_1] -- 2789
				local file = Path(builtinRoot, subFile) -- 2790
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2791
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2792
			end -- 2789
		end -- 2788
	end -- 2786
	local declarationRoot = compilerDeclarationRoot() -- 2793
	local _list_1 = Content:getFiles(declarationRoot) -- 2794
	for _index_0 = 1, #_list_1 do -- 2794
		local file = _list_1[_index_0] -- 2794
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2795
			local fullPath = Path(declarationRoot, file) -- 2796
			local moduleName = Path:getName(Path:getName(file)) -- 2797
			addFile(fullPath, moduleName) -- 2798
		end -- 2795
	end -- 2794
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2799
	local lualibBundleTarget -- 2800
	if sourceRoot then -- 2800
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2800
	else -- 2800
		lualibBundleTarget = "lualib_bundle.lua" -- 2800
	end -- 2800
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2801
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2802
	local _list_2 = Content:getFiles(lualibRoot) -- 2803
	for _index_0 = 1, #_list_2 do -- 2803
		local file = _list_2[_index_0] -- 2803
		if Path:getExt(file) == "lua" then -- 2804
			local virtualFile -- 2805
			if sourceRoot then -- 2805
				virtualFile = Path(sourceRoot, "lualib", file) -- 2805
			else -- 2805
				virtualFile = Path("lualib", file) -- 2805
			end -- 2805
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2806
		end -- 2804
	end -- 2803
	return files -- 2807
end -- 2750
local supportsCompilerWebView -- 2809
supportsCompilerWebView = function() -- 2809
	local _val_0 = App.platform -- 2809
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2809
end -- 2809
local projectCompilerScriptRoot -- 2810
projectCompilerScriptRoot = function(sourceRoot) -- 2810
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2811
		return nil -- 2811
	end -- 2811
	return GetProjectScriptRoot(sourceRoot) -- 2812
end -- 2810
local _anon_func_9 = function(file) -- 2816
	local _val_0 = Path:getExt(file) -- 2816
	return "ts" == _val_0 or "tsx" == _val_0 -- 2816
end -- 2816
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2814
	do -- 2815
		local _type_0 = type(req) -- 2815
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2815
		if _tab_0 then -- 2815
			local file -- 2815
			do -- 2815
				local _obj_0 = req.body -- 2815
				local _type_1 = type(_obj_0) -- 2815
				if "table" == _type_1 or "userdata" == _type_1 then -- 2815
					file = _obj_0.file -- 2815
				end -- 2815
			end -- 2815
			if file ~= nil then -- 2815
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2816
					return invalidArguments -- 2816
				end -- 2816
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2817
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2818
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2819
					return invalidArguments -- 2819
				end -- 2819
				return { -- 2821
					success = true, -- 2821
					projectRoot = snapshotRoot, -- 2822
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2823
					files = collectTSVirtualFiles(snapshotRoot), -- 2824
					luaRuntimeModules = luaRuntimeModules, -- 2825
					assetPath = Content.assetPath, -- 2826
					defaultLibFileName = compilerDefaultLib() -- 2827
				} -- 2820
			end -- 2815
		end -- 2815
	end -- 2815
	return invalidArguments -- 2814
end) -- 2814
local webIDECompilerReady = false -- 2829
local webIDEConnectionGeneration = 0 -- 2830
local tsProbeId = 0 -- 2831
local probeWebIDECompiler -- 2833
probeWebIDECompiler = function(isCancelled) -- 2833
	if HttpServer.wsConnectionCount == 0 then -- 2834
		return false -- 2834
	end -- 2834
	tsProbeId = tsProbeId + 1 -- 2835
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2836
	local generation = webIDEConnectionGeneration -- 2837
	local done, ready = false, false -- 2838
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2839
	local listener = Node() -- 2840
	listener:gslot("AppWS", function(event) -- 2841
		if event.type == "Receive" then -- 2842
			local res = json.decode(event.msg) -- 2843
			if res then -- 2843
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2844
					responses = responses + 1 -- 2845
					ready = ready or res.success == true -- 2846
					done = ready or responses >= expectedResponses -- 2847
				end -- 2844
			end -- 2843
		end -- 2842
	end) -- 2841
	emit("AppWS", "Send", json.encode({ -- 2848
		name = "TranspileTSProbe", -- 2848
		id = requestId -- 2848
	})) -- 2848
	local deadline = App.runningTime + 5 -- 2849
	wait(function() -- 2850
		return done or HttpServer.wsConnectionCount == 0 or generation ~= webIDEConnectionGeneration or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2850
	end) -- 2850
	listener:removeFromParent() -- 2851
	ready = ready and generation == webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 -- 2852
	if generation == webIDEConnectionGeneration then -- 2853
		webIDECompilerReady = ready -- 2853
	end -- 2853
	return ready -- 2854
end -- 2833
local compilerConnectionListener = Node() -- 2856
compilerConnectionListener:addTo(Director.systemUI) -- 2858
local _anon_func_10 = function(event) -- 2860
	local _val_0 = event.type -- 2860
	return "Open" == _val_0 or "Close" == _val_0 -- 2860
end -- 2860
compilerConnectionListener:gslot("AppWS", function(event) -- 2859
	if _anon_func_10(event) then -- 2860
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2861
		webIDECompilerReady = false -- 2862
		if HttpServer.wsConnectionCount > 0 then -- 2863
			return thread(function() -- 2864
				return probeWebIDECompiler() -- 2864
			end) -- 2864
		end -- 2863
	end -- 2860
end) -- 2859
local _anon_func_11 = function(res) -- 2889
	if res.success then -- 2889
		return "tool" -- 2889
	else -- 2889
		return res.failureKind -- 2889
	end -- 2889
end -- 2889
local transpileTSFileWithWebIDE -- 2866
do -- 2866
	local tsBuildRequestId = 0 -- 2867
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2868
		if not probeWebIDECompiler(isCancelled) then -- 2869
			if isCancelled and isCancelled() then -- 2870
				return { -- 2871
					success = false, -- 2871
					file = file, -- 2871
					message = "build canceled", -- 2871
					interrupted = true -- 2871
				} -- 2871
			end -- 2870
			return { -- 2872
				success = false, -- 2872
				file = file, -- 2872
				message = "TypeScript transpiler is not ready", -- 2872
				failureKind = "tool" -- 2872
			} -- 2872
		end -- 2869
		tsBuildRequestId = tsBuildRequestId + 1 -- 2873
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2874
		local done = false -- 2875
		local result = nil -- 2876
		local listener = Node() -- 2877
		listener:gslot("AppWS", function(event) -- 2878
			if event.type == "Receive" then -- 2879
				local res = json.decode(event.msg) -- 2880
				if res then -- 2880
					if res.name == "TranspileTS" and res.id == requestId then -- 2881
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2882
							local luaFile = Path:replaceExt(file, "lua") -- 2883
							if Content:save(luaFile, res.luaCode) then -- 2884
								result = { -- 2885
									success = true, -- 2885
									file = file -- 2885
								} -- 2885
							else -- 2887
								result = { -- 2887
									success = false, -- 2887
									file = file, -- 2887
									message = "failed to save " .. tostring(luaFile) -- 2887
								} -- 2887
							end -- 2884
						else -- 2889
							result = { -- 2889
								success = false, -- 2889
								file = file, -- 2889
								message = res.message or "Compiler returned no Lua output", -- 2889
								failureKind = _anon_func_11(res) -- 2889
							} -- 2889
						end -- 2882
						done = true -- 2890
					end -- 2881
				end -- 2880
			end -- 2879
		end) -- 2878
		emit("AppWS", "Send", json.encode({ -- 2891
			name = "TranspileTS", -- 2891
			id = requestId, -- 2891
			file = file, -- 2891
			content = content, -- 2891
			projectRoot = sourceRoot, -- 2891
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2891
			files = files, -- 2891
			luaRuntimeModules = luaRuntimeModules, -- 2891
			assetPath = Content.assetPath, -- 2891
			defaultLibFileName = compilerDefaultLib() -- 2891
		})) -- 2891
		local deadline = App.runningTime + 30 -- 2892
		wait(function() -- 2893
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2893
		end) -- 2893
		listener:removeFromParent() -- 2894
		if not done then -- 2895
			webIDECompilerReady = false -- 2896
			if isCancelled and isCancelled() then -- 2897
				return { -- 2898
					success = false, -- 2898
					file = file, -- 2898
					message = "build canceled", -- 2898
					interrupted = true -- 2898
				} -- 2898
			end -- 2897
			return { -- 2899
				success = false, -- 2899
				file = file, -- 2899
				message = "TypeScript transpile timed out or Web IDE disconnected", -- 2899
				failureKind = "tool" -- 2899
			} -- 2899
		end -- 2895
		return result -- 2900
	end -- 2868
end -- 2866
local compilerReadyTimeout <const> = 15 -- 2902
local compilerBuildTimeout <const> = 30 -- 2903
local compilerIdleCloseSeconds <const> = 8 -- 2904
local compilerReady = false -- 2905
local compilerRequested = false -- 2906
local compilerFailure = nil -- 2907
local compilerUsers = 0 -- 2908
local compilerCloseGeneration = 0 -- 2909
local compilerJobId = 0 -- 2910
local compilerJobs = { } -- 2911
local compilerResults = { } -- 2912
local compilerInFlight = { } -- 2913
HttpServer:post("/compiler/ready", function() -- 2915
	if not compilerRequested then -- 2916
		return { -- 2916
			success = false -- 2916
		} -- 2916
	end -- 2916
	compilerReady = true -- 2917
	return { -- 2918
		success = true -- 2918
	} -- 2918
end) -- 2915
HttpServer:post("/compiler/failure", function(req) -- 2920
	if not compilerRequested then -- 2921
		return { -- 2921
			success = false -- 2921
		} -- 2921
	end -- 2921
	do -- 2922
		local _type_0 = type(req) -- 2922
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2922
		if _tab_0 then -- 2922
			local message -- 2922
			do -- 2922
				local _obj_0 = req.body -- 2922
				local _type_1 = type(_obj_0) -- 2922
				if "table" == _type_1 or "userdata" == _type_1 then -- 2922
					message = _obj_0.message -- 2922
				end -- 2922
			end -- 2922
			if message ~= nil then -- 2922
				if type(message) == "string" then -- 2923
					compilerFailure = message -- 2924
					compilerReady = false -- 2925
					return { -- 2926
						success = true -- 2926
					} -- 2926
				end -- 2923
			end -- 2922
		end -- 2922
	end -- 2922
	return { -- 2920
		success = false -- 2920
	} -- 2920
end) -- 2920
HttpServer:postSchedule("/compiler/poll", function() -- 2928
	if not compilerRequested then -- 2929
		return { -- 2929
			success = false -- 2929
		} -- 2929
	end -- 2929
	compilerReady = true -- 2930
	local deadline = App.runningTime + 5 -- 2931
	wait(function() -- 2932
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 2932
	end) -- 2932
	if not (compilerRequested and not compilerFailure) then -- 2933
		return { -- 2933
			success = false -- 2933
		} -- 2933
	end -- 2933
	local job = table.remove(compilerJobs, 1) -- 2934
	if job then -- 2935
		compilerInFlight[job.id] = true -- 2936
	end -- 2935
	return { -- 2937
		success = true, -- 2937
		job = job -- 2937
	} -- 2937
end) -- 2928
HttpServer:post("/compiler/result", function(req) -- 2939
	do -- 2940
		local _type_0 = type(req) -- 2940
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2940
		if _tab_0 then -- 2940
			local body = req.body -- 2940
			if body ~= nil then -- 2940
				local id = body.id -- 2941
				if not (id and compilerInFlight[id]) then -- 2942
					return { -- 2942
						success = false, -- 2942
						message = "invalid compiler job" -- 2942
					} -- 2942
				end -- 2942
				compilerInFlight[id] = nil -- 2943
				compilerResults[id] = body -- 2944
				return { -- 2945
					success = true -- 2945
				} -- 2945
			end -- 2940
		end -- 2940
	end -- 2940
	return { -- 2939
		success = false -- 2939
	} -- 2939
end) -- 2939
local acquireCompiler -- 2947
acquireCompiler = function() -- 2947
	compilerUsers = compilerUsers + 1 -- 2948
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 2949
	if not compilerRequested then -- 2950
		compilerRequested = true -- 2951
		compilerReady = false -- 2952
		compilerFailure = nil -- 2953
		return emit("AppWebView", "/compiler.html", true) -- 2954
	end -- 2950
end -- 2947
local releaseCompiler -- 2956
releaseCompiler = function() -- 2956
	compilerUsers = math.max(compilerUsers - 1, 0) -- 2957
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 2958
	if not (compilerUsers == 0) then -- 2959
		return -- 2959
	end -- 2959
	local closeGeneration = compilerCloseGeneration -- 2960
	return thread(function() -- 2961
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 2962
		wait(function() -- 2963
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 2964
		end) -- 2963
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 2969
			compilerRequested = false -- 2970
			compilerReady = false -- 2971
			return emit("AppWebView", "/compiler.html", false) -- 2972
		end -- 2969
	end) -- 2961
end -- 2956
local removeCompilerJob -- 2974
removeCompilerJob = function(id) -- 2974
	for index = #compilerJobs, 1, -1 do -- 2975
		if compilerJobs[index].id == id then -- 2976
			table.remove(compilerJobs, index) -- 2977
		end -- 2976
	end -- 2975
	compilerInFlight[id] = nil -- 2978
	compilerResults[id] = nil -- 2979
end -- 2974
local transpileTSFileWithCompiler -- 2981
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 2981
	acquireCompiler() -- 2982
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 2983
	wait(function() -- 2984
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 2984
	end) -- 2984
	if not compilerReady then -- 2985
		releaseCompiler() -- 2986
		if isCancelled and isCancelled() then -- 2987
			return { -- 2988
				success = false, -- 2988
				file = file, -- 2988
				message = "build canceled", -- 2988
				interrupted = true -- 2988
			} -- 2988
		end -- 2987
		return { -- 2989
			success = false, -- 2989
			file = file, -- 2989
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 2989
			failureKind = "tool" -- 2989
		} -- 2989
	end -- 2985
	compilerJobId = compilerJobId + 1 -- 2990
	local jobId = compilerJobId -- 2991
	compilerJobs[#compilerJobs + 1] = { -- 2993
		id = jobId, -- 2993
		file = file, -- 2994
		content = content, -- 2995
		projectRoot = sourceRoot, -- 2996
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2997
		files = files, -- 2998
		luaRuntimeModules = luaRuntimeModules, -- 2999
		assetPath = Content.assetPath, -- 3000
		defaultLibFileName = compilerDefaultLib() -- 3001
	} -- 2992
	local deadline = App.runningTime + compilerBuildTimeout -- 3002
	wait(function() -- 3003
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3003
	end) -- 3003
	local response = compilerResults[jobId] -- 3004
	removeCompilerJob(jobId) -- 3005
	releaseCompiler() -- 3006
	if not response then -- 3007
		if isCancelled and isCancelled() then -- 3008
			return { -- 3009
				success = false, -- 3009
				file = file, -- 3009
				message = "build canceled", -- 3009
				interrupted = true -- 3009
			} -- 3009
		end -- 3008
		return { -- 3010
			success = false, -- 3010
			file = file, -- 3010
			message = compilerFailure or "TypeScript transpile timed out", -- 3010
			failureKind = "tool" -- 3010
		} -- 3010
	end -- 3007
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3011
		local luaFile = Path:replaceExt(file, "lua") -- 3012
		if Content:save(luaFile, response.luaCode) then -- 3013
			return { -- 3014
				success = true, -- 3014
				file = file -- 3014
			} -- 3014
		end -- 3013
		return { -- 3015
			success = false, -- 3015
			file = file, -- 3015
			message = "failed to save " .. tostring(luaFile) -- 3015
		} -- 3015
	end -- 3011
	return { -- 3016
		success = false, -- 3016
		file = file, -- 3016
		message = response.message or "TypeScript transpile failed" -- 3016
	} -- 3016
end -- 2981
local compilerFailureListener = Node() -- 3018
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3019
	compilerFailure = message -- 3020
	compilerReady = false -- 3021
end) -- 3019
local transpileTSFile -- 3023
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3023
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3024
	files = files or collectTSVirtualFiles(sourceRoot) -- 3025
	if HttpServer.wsConnectionCount > 0 then -- 3026
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3027
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3028
			return result -- 3028
		end -- 3028
		webIDECompilerReady = false -- 3029
	end -- 3026
	if supportsCompilerWebView() then -- 3030
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3031
	end -- 3030
	return { -- 3032
		success = false, -- 3032
		file = file, -- 3032
		message = "Web IDE compiler not connected", -- 3032
		failureKind = "tool" -- 3032
	} -- 3032
end -- 3023
local buildTypeScriptFiles -- 3034
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3034
	local messages = { } -- 3035
	local recordResult -- 3036
	recordResult = function(result) -- 3036
		messages[#messages + 1] = result -- 3037
		if onResult then -- 3038
			return onResult(result) -- 3038
		end -- 3038
	end -- 3036
	local fileData = { } -- 3039
	for _index_0 = 1, #files do -- 3040
		local file = files[_index_0] -- 3040
		if "d" == Path:getExt(Path:getName(file)) then -- 3041
			goto _continue_0 -- 3041
		end -- 3041
		local content = Content:load(file) -- 3042
		if content then -- 3042
			if content:match("^%s*<%?xml") then -- 3043
				goto _continue_0 -- 3043
			end -- 3043
			fileData[file] = content -- 3044
			emit("AppWS", "Send", json.encode({ -- 3045
				name = "UpdateFile", -- 3045
				file = file, -- 3045
				exists = true, -- 3045
				content = content, -- 3045
				projectRoot = sourceRoot -- 3045
			})) -- 3045
		else -- 3047
			recordResult({ -- 3047
				success = false, -- 3047
				file = file, -- 3047
				message = "failed to read file" -- 3047
			}) -- 3047
		end -- 3042
		::_continue_0:: -- 3041
	end -- 3040
	if next(fileData) then -- 3048
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3049
		for file, content in pairs(fileData) do -- 3050
			if isCancelled and isCancelled() then -- 3051
				break -- 3051
			end -- 3051
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3052
		end -- 3050
	end -- 3048
	return messages -- 3053
end -- 3034
local _anon_func_12 = function(message, title) -- 3062
	if message then -- 3062
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3062
	else -- 3062
		return "Failed to build " .. tostring(title) -- 3062
	end -- 3062
end -- 3062
local logTypeScriptBuildResult -- 3055
logTypeScriptBuildResult = function(result) -- 3055
	local file = result.file -- 3056
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3057
	if result.success then -- 3058
		return Log("Info", "Built " .. tostring(title)) -- 3059
	else -- 3061
		local message = result.message -- 3061
		return Log("Error", _anon_func_12(message, title)) -- 3062
	end -- 3058
end -- 3055
local buildTypeScriptBatchWithLog -- 3064
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3064
	if #files == 0 then -- 3065
		return { } -- 3065
	end -- 3065
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3066
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3067
end -- 3064
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3081
	if isDir then -- 3081
		return path -- 3081
	else -- 3081
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3081
	end -- 3081
end -- 3081
local _anon_func_14 = function(path) -- 3084
	local _val_0 = Path:getExt(path) -- 3084
	return "ts" == _val_0 or "tsx" == _val_0 -- 3084
end -- 3084
local _anon_func_15 = function(file) -- 3089
	local _val_0 = Path:getExt(file) -- 3089
	return "ts" == _val_0 or "tsx" == _val_0 -- 3089
end -- 3089
local _anon_func_16 = function(file) -- 3095
	local _val_0 = Path:getExt(file) -- 3095
	return "ts" == _val_0 or "tsx" == _val_0 -- 3095
end -- 3095
HttpServer:postSchedule("/ts/build", function(req) -- 3069
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3070
	local buildSucceeded = false -- 3071
	local _ <close> = setmetatable({ }, { -- 3072
		__close = function() -- 3072
			return finishUpdate(buildSucceeded) -- 3072
		end -- 3072
	}) -- 3072
	do -- 3073
		local _type_0 = type(req) -- 3073
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3073
		if _tab_0 then -- 3073
			local path -- 3073
			do -- 3073
				local _obj_0 = req.body -- 3073
				local _type_1 = type(_obj_0) -- 3073
				if "table" == _type_1 or "userdata" == _type_1 then -- 3073
					path = _obj_0.path -- 3073
				end -- 3073
			end -- 3073
			if path ~= nil then -- 3073
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3074
					return { -- 3075
						success = false, -- 3075
						message = "Web IDE not connected" -- 3075
					} -- 3075
				end -- 3074
				local projectRoot = req.body.projectRoot -- 3076
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3077
				if not Content:exist(path) then -- 3078
					return { -- 3079
						success = false, -- 3079
						message = "path not existed" -- 3079
					} -- 3079
				end -- 3078
				local isDir = Content:isdir(path) -- 3080
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3081
				local messages = { } -- 3082
				if not isDir then -- 3083
					if not (_anon_func_14(path)) then -- 3084
						return { -- 3084
							success = false, -- 3084
							message = "expecting a TypeScript file" -- 3084
						} -- 3084
					end -- 3084
					messages = buildTypeScriptFiles({ -- 3085
						path -- 3085
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3085
				else -- 3086
					local selected = req.body.files -- 3086
					if selected then -- 3086
						if not (type(selected) == "table") then -- 3087
							return { -- 3087
								success = false, -- 3087
								message = "invalid TypeScript targets" -- 3087
							} -- 3087
						end -- 3087
						for _index_0 = 1, #selected do -- 3088
							local file = selected[_index_0] -- 3088
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3089
								return { -- 3090
									success = false, -- 3090
									message = "TypeScript target must be inside the build directory" -- 3090
								} -- 3090
							end -- 3089
						end -- 3088
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3091
					else -- 3093
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3093
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3094
							"!**/.*/**" -- 3094
						}) -- 3094
						for _index_0 = 1, #_list_0 do -- 3094
							local unit = _list_0[_index_0] -- 3094
							local files -- 3095
							do -- 3095
								local _accum_0 = { } -- 3095
								local _len_0 = 1 -- 3095
								local _list_1 = unit.files -- 3095
								for _index_1 = 1, #_list_1 do -- 3095
									local file = _list_1[_index_1] -- 3095
									if _anon_func_16(file) then -- 3095
										_accum_0[_len_0] = file -- 3095
										_len_0 = _len_0 + 1 -- 3095
									end -- 3095
								end -- 3095
								files = _accum_0 -- 3095
							end -- 3095
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3096
							for _index_1 = 1, #_list_1 do -- 3096
								local result = _list_1[_index_1] -- 3096
								messages[#messages + 1] = result -- 3097
							end -- 3096
						end -- 3094
					end -- 3086
				end -- 3083
				local success = true -- 3098
				for _index_0 = 1, #messages do -- 3099
					local item = messages[_index_0] -- 3099
					if not item.success then -- 3100
						success = false -- 3101
					end -- 3100
				end -- 3099
				local message = nil -- 3102
				if not success then -- 3103
					message = "TypeScript compilation failed" -- 3103
				end -- 3103
				buildSucceeded = success -- 3104
				return { -- 3105
					success = success, -- 3105
					messages = messages, -- 3105
					message = message -- 3105
				} -- 3105
			end -- 3073
		end -- 3073
	end -- 3073
	return { -- 3069
		success = false -- 3069
	} -- 3069
end) -- 3069
HttpServer:post("/download", function(req) -- 3107
	do -- 3108
		local _type_0 = type(req) -- 3108
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3108
		if _tab_0 then -- 3108
			local url -- 3108
			do -- 3108
				local _obj_0 = req.body -- 3108
				local _type_1 = type(_obj_0) -- 3108
				if "table" == _type_1 or "userdata" == _type_1 then -- 3108
					url = _obj_0.url -- 3108
				end -- 3108
			end -- 3108
			local target -- 3108
			do -- 3108
				local _obj_0 = req.body -- 3108
				local _type_1 = type(_obj_0) -- 3108
				if "table" == _type_1 or "userdata" == _type_1 then -- 3108
					target = _obj_0.target -- 3108
				end -- 3108
			end -- 3108
			if url ~= nil and target ~= nil then -- 3108
				local Entry = require("Script.Dev.Entry") -- 3109
				Entry.downloadFile(url, target) -- 3110
				return { -- 3111
					success = true -- 3111
				} -- 3111
			end -- 3108
		end -- 3108
	end -- 3108
	return { -- 3107
		success = false -- 3107
	} -- 3107
end) -- 3107
local isDesktopPlatform -- 3113
isDesktopPlatform = function() -- 3113
	local _val_0 = App.platform -- 3114
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3114
end -- 3113
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3116
local nativeIDEListener = Node() -- 3117
nativeIDEListener:addTo(Director.systemUI) -- 3118
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3119
	nativeIDEState, nativeIDEMessage = state, message -- 3120
end) -- 3119
local _anon_func_17 = function() -- 3123
	local _val_0 = App.platform -- 3123
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3123
end -- 3123
HttpServer:post("/ide", function(req) -- 3122
	if not (_anon_func_17()) then -- 3123
		return { -- 3123
			success = false, -- 3123
			message = "Native IDE is unavailable" -- 3123
		} -- 3123
	end -- 3123
	if not App.webIDEEnabled then -- 3124
		return { -- 3124
			success = false, -- 3124
			message = "Embedded Web IDE is disabled" -- 3124
		} -- 3124
	end -- 3124
	do -- 3125
		local _type_0 = type(req) -- 3125
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3125
		if _tab_0 then -- 3125
			local action -- 3125
			do -- 3125
				local _obj_0 = req.body -- 3125
				local _type_1 = type(_obj_0) -- 3125
				if "table" == _type_1 or "userdata" == _type_1 then -- 3125
					action = _obj_0.action -- 3125
				end -- 3125
			end -- 3125
			if action ~= nil then -- 3125
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3126
					emit("AppWebView", "/ide/" .. action, true) -- 3127
					return { -- 3128
						success = true -- 3128
					} -- 3128
				end -- 3126
			end -- 3125
		end -- 3125
	end -- 3125
	return { -- 3122
		success = false, -- 3122
		message = "invalid IDE action" -- 3122
	} -- 3122
end) -- 3122
local _anon_func_18 = function() -- 3144
	local _val_0 = App.platform -- 3144
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3144
end -- 3144
local getServerStatus -- 3130
getServerStatus = function() -- 3130
	local Entry = require("Script.Dev.Entry") -- 3131
	local running = Entry.getCurrentEntryStatus() -- 3132
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3133
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3134
	return { -- 3136
		success = true, -- 3136
		platform = App.platform, -- 3137
		locale = App.locale, -- 3138
		version = App.version, -- 3139
		url = "http://localhost:8866", -- 3140
		wsConnectionCount = wsConnectionCount, -- 3141
		webIDEConnected = wsConnectionCount > 0, -- 3142
		nativeIDE = { -- 3144
			supported = _anon_func_18(), -- 3144
			enabled = App.webIDEEnabled, -- 3145
			state = nativeIDEState, -- 3146
			message = nativeIDEMessage -- 3147
		}, -- 3143
		typescriptCompiler = { -- 3149
			webIDEReady = webIDECompilerReady, -- 3149
			webIDEGeneration = webIDEConnectionGeneration, -- 3150
			embeddedSupported = supportsCompilerWebView(), -- 3151
			embeddedRequested = compilerRequested, -- 3152
			embeddedReady = compilerReady, -- 3153
			users = compilerUsers, -- 3154
			queuedJobs = #compilerJobs, -- 3155
			failure = compilerFailure -- 3156
		}, -- 3148
		assetPath = Content.assetPath, -- 3157
		writablePath = Content.writablePath, -- 3158
		appPath = Content.appPath, -- 3159
		waTemplateReady = waTemplateReady, -- 3160
		running = running -- 3161
	} -- 3135
end -- 3130
HttpServer:post("/status", function() -- 3164
	return getServerStatus() -- 3165
end) -- 3164
HttpServer:postSchedule("/doctor/fix", function(req) -- 3167
	do -- 3168
		local _type_0 = type(req) -- 3168
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3168
		if _tab_0 then -- 3168
			local openWebIDE -- 3168
			do -- 3168
				local _obj_0 = req.body -- 3168
				local _type_1 = type(_obj_0) -- 3168
				if "table" == _type_1 or "userdata" == _type_1 then -- 3168
					openWebIDE = _obj_0.openWebIDE -- 3168
				end -- 3168
			end -- 3168
			if openWebIDE ~= nil then -- 3168
				if not openWebIDE then -- 3169
					return { -- 3170
						success = false, -- 3170
						message = "nothing to fix" -- 3170
					} -- 3170
				end -- 3169
				local status = getServerStatus() -- 3171
				if status.webIDEConnected then -- 3172
					return { -- 3173
						success = true, -- 3173
						fixed = false, -- 3173
						message = "Web IDE already connected.", -- 3173
						status = status -- 3173
					} -- 3173
				end -- 3172
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3174
				if waitSeconds > 0 then -- 3175
					local deadline = os.time() + waitSeconds -- 3176
					repeat -- 3177
						sleep(0.2) -- 3178
						status = getServerStatus() -- 3179
						if status.webIDEConnected then -- 3180
							return { -- 3181
								success = true, -- 3181
								fixed = false, -- 3181
								reconnected = true, -- 3181
								message = "Web IDE reconnected.", -- 3181
								status = status -- 3181
							} -- 3181
						end -- 3180
					until os.time() >= deadline -- 3177
				end -- 3175
				if not isDesktopPlatform() then -- 3183
					return { -- 3184
						success = false, -- 3184
						message = "opening Web IDE is only supported on desktop platforms", -- 3184
						status = status -- 3184
					} -- 3184
				end -- 3183
				local url = "http://localhost:8866" -- 3185
				App:openURL(url) -- 3186
				status.openedURL = url -- 3187
				return { -- 3188
					success = true, -- 3188
					fixed = true, -- 3188
					message = "Opened Web IDE in the local browser.", -- 3188
					url = url, -- 3188
					status = status -- 3188
				} -- 3188
			end -- 3168
		end -- 3168
	end -- 3168
	return { -- 3167
		success = false, -- 3167
		message = "invalid call" -- 3167
	} -- 3167
end) -- 3167
local status = { } -- 3190
_module_0 = status -- 3191
status.transpileTSFile = transpileTSFile -- 3193
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3194
HttpServer:post("/build/plan", function(req) -- 3196
	do -- 3197
		local _type_0 = type(req) -- 3197
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3197
		if _tab_0 then -- 3197
			local path -- 3197
			do -- 3197
				local _obj_0 = req.body -- 3197
				local _type_1 = type(_obj_0) -- 3197
				if "table" == _type_1 or "userdata" == _type_1 then -- 3197
					path = _obj_0.path -- 3197
				end -- 3197
			end -- 3197
			if path ~= nil then -- 3197
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3198
					return invalidArguments -- 3198
				end -- 3198
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3199
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3200
				do -- 3201
					local _exp_0 = req.body.mode -- 3201
					if "editor" == _exp_0 then -- 3202
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3203
							return invalidArguments -- 3203
						end -- 3203
						return { -- 3204
							success = true, -- 3204
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3204
						} -- 3204
					elseif "cli" == _exp_0 then -- 3205
						return { -- 3206
							success = true, -- 3206
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3206
								"!**/API/**", -- 3206
								"!**/build/**", -- 3206
								"!**/dist/**", -- 3206
								"!**/target/**", -- 3206
								"!**/vendor/**" -- 3206
							}) -- 3206
						} -- 3206
					end -- 3201
				end -- 3201
				return { -- 3207
					success = true, -- 3207
					units = BuildPlan.planDirectoryBuild(path, project) -- 3207
				} -- 3207
			end -- 3197
		end -- 3197
	end -- 3197
	return invalidArguments -- 3196
end) -- 3196
HttpServer:postSchedule("/godot/project", function(req) -- 3210
	do -- 3211
		local _type_0 = type(req) -- 3211
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3211
		if _tab_0 then -- 3211
			local path -- 3211
			do -- 3211
				local _obj_0 = req.body -- 3211
				local _type_1 = type(_obj_0) -- 3211
				if "table" == _type_1 or "userdata" == _type_1 then -- 3211
					path = _obj_0.path -- 3211
				end -- 3211
			end -- 3211
			if path ~= nil then -- 3211
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3212
					return invalidArguments -- 3212
				end -- 3212
				local releaseAgent = AgentHost.acquire() -- 3213
				local _ <close> = setmetatable({ }, { -- 3214
					__close = function() -- 3214
						return releaseAgent() -- 3214
					end -- 3214
				}) -- 3214
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3215
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3216
				if not project then -- 3217
					return { -- 3217
						success = true, -- 3217
						found = false -- 3217
					} -- 3217
				end -- 3217
				if not (req.body.build == true) then -- 3218
					return { -- 3218
						success = true, -- 3218
						found = true, -- 3218
						projectRoot = project -- 3218
					} -- 3218
				end -- 3218
				local result -- 3219
				local promise = GodotBuild.buildGodotProject(project) -- 3220
				local onFulfilled -- 3221
				onFulfilled = function(_, value) -- 3221
					result = value -- 3222
				end -- 3221
				local onRejected -- 3223
				onRejected = function(_, err) -- 3223
					result = { -- 3224
						success = false, -- 3224
						message = tostring(err) -- 3224
					} -- 3224
				end -- 3223
				promise["then"](promise, onFulfilled, onRejected) -- 3225
				wait(function() -- 3226
					return result ~= nil -- 3226
				end) -- 3226
				result.found = true -- 3227
				result.projectRoot = project -- 3228
				return result -- 3229
			end -- 3211
		end -- 3211
	end -- 3211
	return invalidArguments -- 3210
end) -- 3210
status.buildAsync = function(path, projectRoot) -- 3231
	if projectRoot == nil then -- 3231
		projectRoot = nil -- 3231
	end -- 3231
	if not Content:exist(path) then -- 3232
		return { -- 3233
			success = false, -- 3233
			file = path, -- 3233
			message = "file not existed" -- 3233
		} -- 3233
	end -- 3232
	do -- 3234
		local _exp_0 = Path:getExt(path) -- 3234
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3234
			if '' == Path:getExt(Path:getName(path)) then -- 3235
				local content = Content:loadAsync(path) -- 3236
				if content then -- 3236
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3237
					if resultCodes then -- 3238
						return { -- 3239
							success = true, -- 3239
							file = path -- 3239
						} -- 3239
					else -- 3241
						return { -- 3241
							success = false, -- 3241
							file = path, -- 3241
							message = err -- 3241
						} -- 3241
					end -- 3238
				end -- 3236
			end -- 3235
		elseif "lua" == _exp_0 then -- 3242
			local content = Content:loadAsync(path) -- 3243
			if content then -- 3243
				do -- 3244
					local isTIC80 = CheckTIC80Code(content) -- 3244
					if isTIC80 then -- 3244
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3245
					end -- 3244
				end -- 3244
				local success, info -- 3246
				do -- 3246
					local _obj_0 = luaCheck(path, content) -- 3246
					success, info = _obj_0.success, _obj_0.info -- 3246
				end -- 3246
				if success then -- 3247
					return { -- 3248
						success = true, -- 3248
						file = path -- 3248
					} -- 3248
				elseif info and #info > 0 then -- 3249
					local messages = { } -- 3250
					for _index_0 = 1, #info do -- 3251
						local _des_0 = info[_index_0] -- 3251
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3251
						local lineText = "" -- 3252
						if line then -- 3253
							local currentLine = 1 -- 3254
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3255
								if currentLine == line then -- 3256
									lineText = text -- 3257
									break -- 3258
								end -- 3256
								currentLine = currentLine + 1 -- 3259
							end -- 3255
						end -- 3253
						if line then -- 3260
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3261
						else -- 3263
							messages[#messages + 1] = message -- 3263
						end -- 3260
					end -- 3251
					return { -- 3264
						success = false, -- 3264
						file = path, -- 3264
						message = table.concat(messages, "\n") -- 3264
					} -- 3264
				else -- 3266
					return { -- 3266
						success = false, -- 3266
						file = path, -- 3266
						message = "lua check failed" -- 3266
					} -- 3266
				end -- 3247
			end -- 3243
		elseif "yarn" == _exp_0 then -- 3267
			local content = Content:loadAsync(path) -- 3268
			if content then -- 3268
				local res, _, err = yarncompile(content, true) -- 3269
				if res then -- 3269
					return { -- 3270
						success = true, -- 3270
						file = path -- 3270
					} -- 3270
				else -- 3272
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3272
					local lineText = "" -- 3273
					if line then -- 3274
						local currentLine = 1 -- 3275
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3276
							if currentLine == line then -- 3277
								lineText = text -- 3278
								break -- 3279
							end -- 3277
							currentLine = currentLine + 1 -- 3280
						end -- 3276
					end -- 3274
					if node ~= "" then -- 3281
						node = "node: " .. tostring(node) .. ", " -- 3282
					else -- 3283
						node = "" -- 3283
					end -- 3281
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3284
					return { -- 3285
						success = false, -- 3285
						file = path, -- 3285
						message = message -- 3285
					} -- 3285
				end -- 3269
			end -- 3268
		end -- 3234
	end -- 3234
	return { -- 3286
		success = false, -- 3286
		file = path, -- 3286
		message = "invalid file to build" -- 3286
	} -- 3286
end -- 3231
HttpServer:postSchedule("/git/commit-files", function(req) -- 3288
	do -- 3289
		local _type_0 = type(req) -- 3289
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3289
		if _tab_0 then -- 3289
			local body = req.body -- 3289
			if body ~= nil then -- 3289
				local repoPath, commit = body.repoPath, body.commit -- 3290
				if gitInvalidRepoPath(repoPath) then -- 3291
					return { -- 3291
						success = false, -- 3291
						message = "invalid repoPath" -- 3291
					} -- 3291
				end -- 3291
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3292
					return { -- 3292
						success = false, -- 3292
						message = "invalid commit" -- 3292
					} -- 3292
				end -- 3292
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3293
				if not res.success then -- 3294
					return res -- 3294
				end -- 3294
				return { -- 3295
					success = true, -- 3295
					status = res.status, -- 3295
					data = res.status and res.status.data -- 3295
				} -- 3295
			end -- 3289
		end -- 3289
	end -- 3289
	return invalidArguments -- 3288
end) -- 3288
Director.systemScheduler:schedule(once(function() -- 3299
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3300
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3301
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3302
		local storedAsset -- 3305
		storedAsset = function(file) -- 3305
			if Content:exist(file) then -- 3306
				return Content:load(file) -- 3307
			elseif Content:exist(file .. ".gz") then -- 3308
				return Content:load(file .. ".gz") -- 3309
			else -- 3310
				return "" -- 3310
			end -- 3306
		end -- 3305
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3311
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3312
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3313
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3314
		local readyContent = table.concat({ -- 3316
			App.version, -- 3316
			storedAsset(doraWeb), -- 3317
			storedAsset(heavyAssets), -- 3318
			storedAsset(runtimeIndex), -- 3319
			storedAsset(compilerIndex), -- 3320
			storedAsset(manifest) -- 3321
		}, "\n") -- 3315
		local needReload -- 3323
		if Content:exist(doraReady) then -- 3323
			needReload = readyContent ~= Content:load(doraReady) -- 3324
		else -- 3325
			needReload = true -- 3325
		end -- 3323
		if needReload then -- 3326
			Content:remove(Path(Content.appPath, ".www")) -- 3327
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3328
			Content:save(doraReady, readyContent) -- 3332
			print("Dora Dora is ready!") -- 3333
		end -- 3326
	end -- 3302
	if App.platform == "Emscripten" then -- 3334
		status.url = nil -- 3335
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3336
	end -- 3334
	HttpServer:clearStaticCacheControls() -- 3337
	HttpServer:setStaticCacheControl("no-cache") -- 3338
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3339
	if HttpServer:start(8866) then -- 3343
		local localIP = HttpServer.localIP -- 3344
		if localIP == "" then -- 3345
			localIP = "localhost" -- 3345
		end -- 3345
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3346
		return HttpServer:startWS(8868) -- 3347
	else -- 3349
		status.url = nil -- 3349
		return print("8866 Port not available!") -- 3350
	end -- 3343
end)) -- 3299
nativeExportFormats = function(root, cli) -- 3352
	if App.platform == "Web" then -- 3353
		return nil -- 3353
	end -- 3353
	root = Path(root, "") -- 3354
	local relative = relativeToRoot(root, Content.writablePath) -- 3355
	if relative == "" then -- 3356
		return nil -- 3357
	end -- 3356
	if relative then -- 3358
		for part in relative:gmatch("[^/\\]+") do -- 3360
			if part:sub(1, 1) == "." then -- 3361
				return nil -- 3361
			end -- 3361
		end -- 3360
	elseif not cli then -- 3362
		return nil -- 3363
	end -- 3358
	return { -- 3364
		"windows", -- 3364
		"android" -- 3364
	} -- 3364
end -- 3352
nativeExportInfo = function(projectRoot) -- 3366
	local formats = nativeExportFormats(projectRoot) -- 3367
	local legacy -- 3368
	if formats then -- 3368
		local _exp_0 = App.platform -- 3369
		if "Windows" == _exp_0 then -- 3370
			legacy = "windows" -- 3370
		elseif "Android" == _exp_0 then -- 3371
			legacy = "android" -- 3371
		end -- 3369
	end -- 3368
	return { -- 3372
		success = true, -- 3372
		found = true, -- 3372
		projectRoot = projectRoot, -- 3372
		title = Path:getFilename(projectRoot), -- 3372
		nativeExports = formats, -- 3372
		nativeExport = legacy, -- 3372
		androidExportOnDevice = App.platform == "Android" -- 3372
	} -- 3372
end -- 3366
local nativeExporting = false -- 3375
local exportTemplateJobs = { } -- 3376
local _anon_func_19 = function(format, formats) -- 3383
	for _index_0 = 1, #formats do -- 3383
		if formats[_index_0] == format then -- 3383
			return true -- 3383
		end -- 3383
	end -- 3383
	return false -- 3383
end -- 3383
local _anon_func_20 = function() -- 3385
	local _val_0 = App.platform -- 3385
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3385
end -- 3385
local _anon_func_21 = function(file) -- 3395
	local _val_0 = Path:getExt(file) -- 3395
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3395
end -- 3395
local exportGame -- 3378
exportGame = function(req, signing, job) -- 3378
	do -- 3379
		local _type_0 = type(req) -- 3379
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3379
		if _tab_0 then -- 3379
			local path -- 3379
			do -- 3379
				local _obj_0 = req.body -- 3379
				local _type_1 = type(_obj_0) -- 3379
				if "table" == _type_1 or "userdata" == _type_1 then -- 3379
					path = _obj_0.path -- 3379
				end -- 3379
			end -- 3379
			local format -- 3379
			do -- 3379
				local _obj_0 = req.body -- 3379
				local _type_1 = type(_obj_0) -- 3379
				if "table" == _type_1 or "userdata" == _type_1 then -- 3379
					format = _obj_0.format -- 3379
				end -- 3379
			end -- 3379
			if path ~= nil and format ~= nil then -- 3379
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3380
					return invalidArguments -- 3380
				end -- 3380
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3381
				local web -- 3382
				web = ("html" == format or "http" == format) -- 3382
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3383
					return invalidArguments -- 3383
				end -- 3383
				if signing then -- 3384
					if not (format == "android" and _anon_func_20()) then -- 3385
						return invalidArguments -- 3385
					end -- 3385
					local android = req.body.android -- 3386
					if not (type(android) == "table" and type(android.game) == "table") then -- 3387
						return invalidArguments -- 3387
					end -- 3387
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3388
						return invalidArguments -- 3388
					end -- 3388
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3389
						return invalidArguments -- 3389
					end -- 3389
				elseif format == "android" and App.platform ~= "Android" then -- 3390
					return { -- 3391
						success = false, -- 3391
						message = "Use the local APK signing endpoint" -- 3391
					} -- 3391
				end -- 3384
				local zh = App.locale:match("^zh") -- 3392
				local entry -- 3393
				local _list_0 = Content:getFiles(path) -- 3394
				for _index_0 = 1, #_list_0 do -- 3394
					local file = _list_0[_index_0] -- 3394
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3395
						entry = Path(path, Path:replaceExt(file, "")) -- 3396
						break -- 3397
					end -- 3395
				end -- 3394
				if not entry then -- 3398
					return { -- 3399
						success = false, -- 3399
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3399
					} -- 3399
				end -- 3398
				local template -- 3400
				if job then -- 3401
					template = { -- 3403
						chooseSource = function(target, message) -- 3403
							job.target = target -- 3404
							job.attempt = (job.attempt or 0) + 1 -- 3405
							job.message = message -- 3406
							job.source = nil -- 3407
							job.progress = 0 -- 3408
							local expires = App.runningTime + 180 -- 3409
							wait(function() -- 3410
								return job.source or job.canceled or App.runningTime >= expires -- 3410
							end) -- 3410
							if not (job.source or job.canceled) then -- 3411
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3412
							end -- 3411
							return job.source -- 3413
						end, -- 3403
						onProgress = function(status) -- 3414
							job.progress = status.progress -- 3415
							if status.progress >= 1 then -- 3416
								job.target = nil -- 3416
							end -- 3416
						end -- 3414
					} -- 3402
				end -- 3401
				local title = Path:getFilename(path) -- 3418
				local exporter = require("Script.Dev.NativeGameExport") -- 3419
				if format == "android" and not signing then -- 3420
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3421
					if ok then -- 3422
						return { -- 3422
							success = true -- 3422
						} -- 3422
					end -- 3422
					return { -- 3423
						success = false, -- 3423
						canceled = job and job.canceled, -- 3423
						message = tostring(result) -- 3423
					} -- 3423
				end -- 3420
				local newId = require("dora.new_game_id") -- 3424
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3425
				if not Content:mkdir(destination) then -- 3426
					return { -- 3427
						success = false, -- 3427
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3427
					} -- 3427
				end -- 3426
				local ok, result = pcall(function() -- 3428
					if format == "windows" then -- 3429
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3430
						return { -- 3431
							success = true, -- 3431
							archive = archive -- 3431
						} -- 3431
					end -- 3429
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3432
					return { -- 3433
						success = true, -- 3433
						archive = archive, -- 3433
						signingKey = signingKey -- 3433
					} -- 3433
				end) -- 3428
				if ok then -- 3434
					return result -- 3434
				end -- 3434
				Content:remove(destination) -- 3435
				return { -- 3436
					success = false, -- 3436
					canceled = job and job.canceled, -- 3436
					message = tostring(result) -- 3436
				} -- 3436
			end -- 3379
		end -- 3379
	end -- 3379
	return invalidArguments -- 3437
end -- 3378
local releaseExportJob -- 3439
releaseExportJob = function(job, removeArchive) -- 3439
	exportTemplateJobs[job.id] = nil -- 3440
	if removeArchive and job.result.archive then -- 3441
		Content:remove(Path:getPath(job.result.archive)) -- 3442
	end -- 3441
	job.result = nil -- 3443
end -- 3439
local handleNativeExport -- 3445
handleNativeExport = function(req, signing) -- 3445
	if signing == nil then -- 3445
		signing = false -- 3445
	end -- 3445
	local body = req.body -- 3446
	if not (type(body) == "table") then -- 3447
		return invalidArguments -- 3447
	end -- 3447
	local id = body.templateJob -- 3448
	if id ~= nil then -- 3449
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3450
			return invalidArguments -- 3450
		end -- 3450
	end -- 3449
	do -- 3451
		local action = body.templateAction -- 3451
		if action then -- 3451
			local job = exportTemplateJobs[id] -- 3452
			if not (job and job.signing == signing) then -- 3453
				return invalidArguments -- 3453
			end -- 3453
			if action == "status" then -- 3454
				local result = job.result -- 3455
				if result then -- 3455
					if body.retainResult == true then -- 3456
						if not job.read then -- 3458
							job.read = true -- 3459
							job.expires = App.runningTime + 21 * 60 -- 3460
						end -- 3458
					else -- 3462
						releaseExportJob(job, false) -- 3463
					end -- 3456
					return { -- 3464
						success = true, -- 3464
						result = result, -- 3464
						retained = body.retainResult == true -- 3464
					} -- 3464
				end -- 3455
			elseif action == "finish" then -- 3465
				if not (job.result and job.read) then -- 3466
					return invalidArguments -- 3466
				end -- 3466
				releaseExportJob(job, true) -- 3467
				return { -- 3468
					success = true -- 3468
				} -- 3468
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3469
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3470
					return invalidArguments -- 3470
				end -- 3470
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3471
					return invalidArguments -- 3471
				end -- 3471
				if action == "cancel" then -- 3472
					job.canceled = true -- 3473
				else -- 3475
					job.source = action -- 3475
					job.message = nil -- 3476
				end -- 3472
			else -- 3478
				return invalidArguments -- 3478
			end -- 3454
			return { -- 3479
				success = true, -- 3479
				target = job.target, -- 3479
				source = job.source, -- 3479
				progress = job.progress, -- 3479
				canceled = job.canceled, -- 3479
				attempt = job.attempt, -- 3479
				message = job.message -- 3479
			} -- 3479
		end -- 3451
	end -- 3451
	do -- 3480
		local existing = exportTemplateJobs[id] -- 3480
		if existing then -- 3480
			if not (existing.signing == signing) then -- 3481
				return invalidArguments -- 3481
			end -- 3481
			return { -- 3482
				success = true, -- 3482
				pending = true -- 3482
			} -- 3482
		end -- 3480
	end -- 3480
	if nativeExporting then -- 3483
		local zh = App.locale:match("^zh") -- 3484
		return { -- 3485
			success = false, -- 3485
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3485
		} -- 3485
	end -- 3483
	nativeExporting = true -- 3486
	if not id then -- 3487
		local _ <close> = setmetatable({ }, { -- 3488
			__close = function() -- 3488
				nativeExporting = false -- 3488
			end -- 3488
		}) -- 3488
		return exportGame(req, signing) -- 3489
	end -- 3487
	local job = { -- 3490
		id = id, -- 3490
		signing = signing -- 3490
	} -- 3490
	exportTemplateJobs[id] = job -- 3491
	Director.systemScheduler:schedule(once(function() -- 3494
		local ok, result = pcall(exportGame, req, signing, job) -- 3495
		req = nil -- 3496
		job.result = ok and result or { -- 3497
			success = false, -- 3497
			message = tostring(result) -- 3497
		} -- 3497
		result = nil -- 3498
		nativeExporting = false -- 3499
		job.expires = App.runningTime + 120 -- 3500
		while exportTemplateJobs[id] == job do -- 3501
			local remaining = job.expires - App.runningTime -- 3502
			if remaining <= 0 then -- 3503
				releaseExportJob(job, true) -- 3504
				break -- 3505
			end -- 3503
			sleep(remaining) -- 3506
		end -- 3501
	end)) -- 3494
	return { -- 3507
		success = true, -- 3507
		pending = true -- 3507
	} -- 3507
end -- 3445
HttpServer:postSchedule("/native-game/export", function(req) -- 3509
	return handleNativeExport(req) -- 3509
end) -- 3509
HttpServer:postSchedule("/native-game/sign", function(req) -- 3510
	return handleNativeExport(req, true) -- 3510
end) -- 3510
HttpServer:post("/runtime/scene", function(req) -- 3512
	return require("Script.Dev.RuntimeScene").inspect(req.body) -- 3512
end) -- 3512
HttpServer:post("/runtime/set", function(req) -- 3513
	return require("Script.Dev.RuntimeScene").set(req.body) -- 3513
end) -- 3513
return _module_0 -- 1
