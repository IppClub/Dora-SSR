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
local Wasm <const> = Wasm -- 10
local sleep <const> = sleep -- 10
local package <const> = package -- 10
local thread <const> = thread -- 10
local print <const> = print -- 10
local emit <const> = emit -- 10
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
local ensureLLMConfigTable -- 1520
ensureLLMConfigTable = function() -- 1520
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1521
	if columns and #columns > 0 then -- 1522
		local expected = { -- 1524
			id = true, -- 1524
			name = true, -- 1525
			url = true, -- 1526
			model = true, -- 1527
			api_key = true, -- 1528
			context_window = true, -- 1529
			temperature = true, -- 1530
			max_tokens = true, -- 1531
			reasoning_effort = true, -- 1532
			custom_options = true, -- 1533
			supports_function_calling = true, -- 1534
			active = true, -- 1535
			created_at = true, -- 1536
			updated_at = true -- 1537
		} -- 1523
		local existing = { } -- 1539
		local valid = true -- 1540
		for _index_0 = 1, #columns do -- 1541
			local row = columns[_index_0] -- 1541
			local columnName = tostring(row[2]) -- 1542
			existing[columnName] = true -- 1543
			if not expected[columnName] then -- 1544
				valid = false -- 1545
				break -- 1546
			end -- 1544
		end -- 1541
		if valid then -- 1547
			if not existing.context_window then -- 1548
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1549
			end -- 1548
			if not existing.temperature then -- 1550
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1551
			end -- 1550
			if not existing.max_tokens then -- 1552
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1553
			end -- 1552
			if not existing.reasoning_effort then -- 1554
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1555
			end -- 1554
			if not existing.custom_options then -- 1556
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1557
			end -- 1556
		else -- 1559
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1559
		end -- 1547
	end -- 1522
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
	]]) -- 1560
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1579
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1580
end -- 1520
local normalizeContextWindow -- 1582
normalizeContextWindow = function(value) -- 1582
	local contextWindow = tonumber(value) -- 1583
	if contextWindow == nil or contextWindow < 64000 then -- 1584
		return 64000 -- 1585
	end -- 1584
	return math.max(64000, math.floor(contextWindow)) -- 1586
end -- 1582
local normalizeTemperature -- 1588
normalizeTemperature = function(value) -- 1588
	local temperature = tonumber(value) -- 1589
	if temperature == nil then -- 1590
		return 0.1 -- 1591
	end -- 1590
	return math.max(0, math.min(2, temperature)) -- 1592
end -- 1588
local normalizeMaxTokens -- 1594
normalizeMaxTokens = function(value) -- 1594
	local maxTokens = tonumber(value) -- 1595
	if maxTokens == nil or maxTokens < 1 then -- 1596
		return 64000 -- 1597
	end -- 1596
	return math.max(1, math.floor(maxTokens)) -- 1598
end -- 1594
local normalizeReasoningEffort -- 1600
normalizeReasoningEffort = function(value) -- 1600
	if value == nil then -- 1601
		return "" -- 1602
	end -- 1601
	local effort = tostring(value) -- 1603
	return effort:match("^%s*(.-)%s*$") or "" -- 1604
end -- 1600
local normalizeCustomOptions -- 1606
normalizeCustomOptions = function(value) -- 1606
	if value == nil then -- 1607
		return "" -- 1608
	end -- 1607
	local options = tostring(value) -- 1609
	options = options:match("^%s*(.-)%s*$") or "" -- 1610
	return options -- 1611
end -- 1606
local validateCustomOptions -- 1613
validateCustomOptions = function(value) -- 1613
	local options = normalizeCustomOptions(value) -- 1614
	if options == "" then -- 1615
		return true -- 1615
	end -- 1615
	if not options:match("^%s*{") then -- 1616
		return false -- 1616
	end -- 1616
	local decoded = json.decode(options) -- 1617
	return type(decoded) == "table" -- 1618
end -- 1613
HttpServer:post("/llm/list", function() -- 1620
	ensureLLMConfigTable() -- 1621
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1622
	local items -- 1626
	if rows and #rows > 0 then -- 1626
		local _accum_0 = { } -- 1627
		local _len_0 = 1 -- 1627
		for _index_0 = 1, #rows do -- 1627
			local _des_0 = rows[_index_0] -- 1627
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1627
			_accum_0[_len_0] = { -- 1628
				id = id, -- 1628
				name = name, -- 1628
				url = url, -- 1628
				model = model, -- 1628
				key = key, -- 1628
				contextWindow = normalizeContextWindow(contextWindow), -- 1628
				temperature = normalizeTemperature(temperature), -- 1628
				maxTokens = normalizeMaxTokens(maxTokens), -- 1628
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1628
				customOptions = normalizeCustomOptions(customOptions) -- 1628
			} -- 1628
			_len_0 = _len_0 + 1 -- 1628
		end -- 1627
		items = _accum_0 -- 1626
	end -- 1626
	return { -- 1629
		success = true, -- 1629
		items = items -- 1629
	} -- 1629
end) -- 1620
HttpServer:post("/llm/create", function(req) -- 1631
	ensureLLMConfigTable() -- 1632
	do -- 1633
		local _type_0 = type(req) -- 1633
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1633
		if _tab_0 then -- 1633
			local body = req.body -- 1633
			if body ~= nil then -- 1633
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1634
				local now = os.time() -- 1635
				if name == nil or url == nil or model == nil or key == nil then -- 1636
					return invalidArguments -- 1637
				end -- 1636
				local names = require("Agent.Config.LLMConfigNames") -- 1638
				name = names.normalizeLLMConfigName(name) -- 1639
				if not name then -- 1640
					return { -- 1640
						success = false, -- 1640
						code = "INVALID_LLM_CONFIG_NAME", -- 1640
						message = "LLM configuration name must be a non-empty string" -- 1640
					} -- 1640
				end -- 1640
				local nameCheck = names.checkLLMConfigName(name) -- 1641
				if not nameCheck.success then -- 1642
					return nameCheck -- 1642
				end -- 1642
				contextWindow = normalizeContextWindow(contextWindow) -- 1643
				temperature = normalizeTemperature(temperature) -- 1644
				maxTokens = normalizeMaxTokens(maxTokens) -- 1645
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1646
				customOptions = normalizeCustomOptions(customOptions) -- 1647
				if not validateCustomOptions(customOptions) then -- 1648
					return { -- 1648
						success = false, -- 1648
						message = "customOptions must be a JSON object" -- 1648
					} -- 1648
				end -- 1648
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1655
					tostring(name), -- 1655
					tostring(url), -- 1656
					tostring(model), -- 1657
					tostring(key), -- 1658
					contextWindow, -- 1659
					temperature, -- 1660
					maxTokens, -- 1661
					reasoningEffort, -- 1662
					customOptions, -- 1663
					1, -- 1664
					now, -- 1665
					now -- 1666
				}) -- 1649
				if affected < 0 then -- 1668
					nameCheck = names.checkLLMConfigName(name) -- 1669
					if not nameCheck.success then -- 1670
						return nameCheck -- 1670
					end -- 1670
				end -- 1668
				return { -- 1671
					success = affected > 0 -- 1671
				} -- 1671
			end -- 1633
		end -- 1633
	end -- 1633
	return invalidArguments -- 1631
end) -- 1631
HttpServer:post("/llm/update", function(req) -- 1673
	ensureLLMConfigTable() -- 1674
	do -- 1675
		local _type_0 = type(req) -- 1675
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1675
		if _tab_0 then -- 1675
			local body = req.body -- 1675
			if body ~= nil then -- 1675
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1676
				local now = os.time() -- 1677
				id = tonumber(id) -- 1678
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1679
					return invalidArguments -- 1679
				end -- 1679
				local names = require("Agent.Config.LLMConfigNames") -- 1680
				name = names.normalizeLLMConfigName(name) -- 1681
				if not name then -- 1682
					return { -- 1682
						success = false, -- 1682
						code = "INVALID_LLM_CONFIG_NAME", -- 1682
						message = "LLM configuration name must be a non-empty string" -- 1682
					} -- 1682
				end -- 1682
				local nameCheck = names.checkLLMConfigName(name, id) -- 1683
				if not nameCheck.success then -- 1684
					return nameCheck -- 1684
				end -- 1684
				contextWindow = normalizeContextWindow(contextWindow) -- 1685
				temperature = normalizeTemperature(temperature) -- 1686
				maxTokens = normalizeMaxTokens(maxTokens) -- 1687
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1688
				customOptions = normalizeCustomOptions(customOptions) -- 1689
				if not validateCustomOptions(customOptions) then -- 1690
					return { -- 1690
						success = false, -- 1690
						message = "customOptions must be a JSON object" -- 1690
					} -- 1690
				end -- 1690
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1695
					tostring(name), -- 1695
					tostring(url), -- 1696
					tostring(model), -- 1697
					tostring(key), -- 1698
					contextWindow, -- 1699
					temperature, -- 1700
					maxTokens, -- 1701
					reasoningEffort, -- 1702
					customOptions, -- 1703
					now, -- 1704
					id -- 1705
				}) -- 1691
				if affected < 0 then -- 1707
					nameCheck = names.checkLLMConfigName(name, id) -- 1708
					if not nameCheck.success then -- 1709
						return nameCheck -- 1709
					end -- 1709
				end -- 1707
				return { -- 1710
					success = affected > 0 -- 1710
				} -- 1710
			end -- 1675
		end -- 1675
	end -- 1675
	return invalidArguments -- 1673
end) -- 1673
HttpServer:post("/llm/delete", function(req) -- 1712
	ensureLLMConfigTable() -- 1713
	do -- 1714
		local _type_0 = type(req) -- 1714
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1714
		if _tab_0 then -- 1714
			local id -- 1714
			do -- 1714
				local _obj_0 = req.body -- 1714
				local _type_1 = type(_obj_0) -- 1714
				if "table" == _type_1 or "userdata" == _type_1 then -- 1714
					id = _obj_0.id -- 1714
				end -- 1714
			end -- 1714
			if id ~= nil then -- 1714
				id = tonumber(id) -- 1715
				if id == nil then -- 1716
					return invalidArguments -- 1716
				end -- 1716
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1717
					id -- 1717
				}) -- 1717
				return { -- 1718
					success = affected >= 0 -- 1718
				} -- 1718
			end -- 1714
		end -- 1714
	end -- 1714
	return invalidArguments -- 1712
end) -- 1712
HttpServer:post("/local-agent/list", function() -- 1720
	return { -- 1721
		success = true, -- 1721
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1721
		items = AgentLocalAgent.listConfigs() -- 1721
	} -- 1721
end) -- 1720
HttpServer:post("/local-agent/save", function(req) -- 1723
	do -- 1724
		local _type_0 = type(req) -- 1724
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1724
		if _tab_0 then -- 1724
			local body = req.body -- 1724
			if body ~= nil then -- 1724
				return AgentLocalAgent.saveConfig(body) -- 1725
			end -- 1724
		end -- 1724
	end -- 1724
	return invalidArguments -- 1723
end) -- 1723
HttpServer:post("/local-agent/delete", function(req) -- 1727
	do -- 1728
		local _type_0 = type(req) -- 1728
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1728
		if _tab_0 then -- 1728
			local id -- 1728
			do -- 1728
				local _obj_0 = req.body -- 1728
				local _type_1 = type(_obj_0) -- 1728
				if "table" == _type_1 or "userdata" == _type_1 then -- 1728
					id = _obj_0.id -- 1728
				end -- 1728
			end -- 1728
			if id ~= nil then -- 1728
				return AgentLocalAgent.deleteConfig(id) -- 1729
			end -- 1728
		end -- 1728
	end -- 1728
	return invalidArguments -- 1727
end) -- 1727
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1731
	do -- 1732
		local _type_0 = type(req) -- 1732
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1732
		if _tab_0 then -- 1732
			local id -- 1732
			do -- 1732
				local _obj_0 = req.body -- 1732
				local _type_1 = type(_obj_0) -- 1732
				if "table" == _type_1 or "userdata" == _type_1 then -- 1732
					id = _obj_0.id -- 1732
				end -- 1732
			end -- 1732
			if id ~= nil then -- 1732
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1733
			end -- 1732
		end -- 1732
	end -- 1732
	return invalidArguments -- 1731
end) -- 1731
HttpServer:post("/stat", function(req) -- 1735
	do -- 1736
		local _type_0 = type(req) -- 1736
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1736
		if _tab_0 then -- 1736
			local path -- 1736
			do -- 1736
				local _obj_0 = req.body -- 1736
				local _type_1 = type(_obj_0) -- 1736
				if "table" == _type_1 or "userdata" == _type_1 then -- 1736
					path = _obj_0.path -- 1736
				end -- 1736
			end -- 1736
			if path ~= nil then -- 1736
				if not Content:exist(path) then -- 1737
					return { -- 1738
						success = false, -- 1738
						message = "target not existed" -- 1738
					} -- 1738
				end -- 1737
				if Content:isdir(path) then -- 1739
					return { -- 1740
						success = false, -- 1740
						message = "failed to stat a directory" -- 1740
					} -- 1740
				end -- 1739
				local size, isBinary = Content:getAttr(path) -- 1741
				if size then -- 1741
					return { -- 1742
						success = true, -- 1742
						size = size, -- 1742
						isBinary = isBinary -- 1742
					} -- 1742
				end -- 1741
			end -- 1736
		end -- 1736
	end -- 1736
	return { -- 1735
		success = false, -- 1735
		message = "failed to stat" -- 1735
	} -- 1735
end) -- 1735
HttpServer:post("/new", function(req) -- 1744
	do -- 1745
		local _type_0 = type(req) -- 1745
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1745
		if _tab_0 then -- 1745
			local path -- 1745
			do -- 1745
				local _obj_0 = req.body -- 1745
				local _type_1 = type(_obj_0) -- 1745
				if "table" == _type_1 or "userdata" == _type_1 then -- 1745
					path = _obj_0.path -- 1745
				end -- 1745
			end -- 1745
			local content -- 1745
			do -- 1745
				local _obj_0 = req.body -- 1745
				local _type_1 = type(_obj_0) -- 1745
				if "table" == _type_1 or "userdata" == _type_1 then -- 1745
					content = _obj_0.content -- 1745
				end -- 1745
			end -- 1745
			local folder -- 1745
			do -- 1745
				local _obj_0 = req.body -- 1745
				local _type_1 = type(_obj_0) -- 1745
				if "table" == _type_1 or "userdata" == _type_1 then -- 1745
					folder = _obj_0.folder -- 1745
				end -- 1745
			end -- 1745
			if path ~= nil and content ~= nil and folder ~= nil then -- 1745
				if Content:exist(path) then -- 1746
					return { -- 1747
						success = false, -- 1747
						message = "TargetExisted" -- 1747
					} -- 1747
				end -- 1746
				local parent = Path:getPath(path) -- 1748
				local files = Content:getFiles(parent) -- 1749
				if folder then -- 1750
					local name = Path:getFilename(path):lower() -- 1751
					for _index_0 = 1, #files do -- 1752
						local file = files[_index_0] -- 1752
						if name == Path:getFilename(file):lower() then -- 1753
							return { -- 1754
								success = false, -- 1754
								message = "TargetExisted" -- 1754
							} -- 1754
						end -- 1753
					end -- 1752
					if Content:mkdir(path) then -- 1755
						return { -- 1756
							success = true -- 1756
						} -- 1756
					end -- 1755
				else -- 1758
					local name = Path:getName(path):lower() -- 1758
					local targetExt = Path:getExt(path) -- 1759
					for _index_0 = 1, #files do -- 1760
						local file = files[_index_0] -- 1760
						if name == Path:getName(file):lower() then -- 1761
							local ext = Path:getExt(file) -- 1762
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1763
								goto _continue_0 -- 1764
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1765
								goto _continue_0 -- 1766
							end -- 1763
							return { -- 1767
								success = false, -- 1767
								message = "SourceExisted" -- 1767
							} -- 1767
						end -- 1761
						::_continue_0:: -- 1761
					end -- 1760
					if Content:save(path, content) then -- 1768
						return { -- 1769
							success = true -- 1769
						} -- 1769
					end -- 1768
				end -- 1750
			end -- 1745
		end -- 1745
	end -- 1745
	return { -- 1744
		success = false, -- 1744
		message = "Failed" -- 1744
	} -- 1744
end) -- 1744
local deleteAsset -- 1771
deleteAsset = function(path) -- 1771
	if not Content:exist(path) then -- 1772
		return false -- 1772
	end -- 1772
	local projectRoot -- 1773
	if Content:isdir(path) and isProjectRootDir(path) then -- 1773
		projectRoot = path -- 1773
	else -- 1773
		projectRoot = nil -- 1773
	end -- 1773
	local parent = Path:getPath(path) -- 1774
	local files = Content:getFiles(parent) -- 1775
	local name = Path:getName(path):lower() -- 1776
	local ext = Path:getExt(path) -- 1777
	for _index_0 = 1, #files do -- 1778
		local file = files[_index_0] -- 1778
		if name == Path:getName(file):lower() then -- 1779
			local _exp_0 = Path:getExt(file) -- 1780
			if "tl" == _exp_0 then -- 1780
				if ("vs" == ext) then -- 1780
					Content:remove(Path(parent, file)) -- 1781
				end -- 1780
			elseif "lua" == _exp_0 then -- 1782
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1782
					Content:remove(Path(parent, file)) -- 1783
				end -- 1782
			end -- 1780
		end -- 1779
	end -- 1778
	if Content:remove(path) then -- 1784
		if projectRoot then -- 1785
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1786
		end -- 1785
		return true -- 1787
	end -- 1784
	return false -- 1788
end -- 1771
local moveAsset -- 1790
moveAsset = function(old, new) -- 1790
	if not (Content:exist(old) and not Content:exist(new)) then -- 1791
		return false -- 1791
	end -- 1791
	local renamedDir = Content:isdir(old) -- 1792
	local parent = Path:getPath(new) -- 1793
	local files = Content:getFiles(parent) -- 1794
	if renamedDir then -- 1795
		local name = Path:getFilename(new):lower() -- 1796
		for _index_0 = 1, #files do -- 1797
			local file = files[_index_0] -- 1797
			if name == Path:getFilename(file):lower() then -- 1798
				return false -- 1799
			end -- 1798
		end -- 1797
	else -- 1801
		local name = Path:getName(new):lower() -- 1801
		local ext = Path:getExt(new) -- 1802
		for _index_0 = 1, #files do -- 1803
			local file = files[_index_0] -- 1803
			if name == Path:getName(file):lower() then -- 1804
				local fileExt = Path:getExt(file) -- 1805
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1806
					goto _continue_0 -- 1807
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1808
					goto _continue_0 -- 1809
				end -- 1806
				return false -- 1810
			end -- 1804
			::_continue_0:: -- 1804
		end -- 1803
	end -- 1795
	if not Content:move(old, new) then -- 1811
		return false -- 1811
	end -- 1811
	if renamedDir then -- 1812
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1813
	end -- 1812
	local newParent = Path:getPath(new) -- 1814
	parent = Path:getPath(old) -- 1815
	files = Content:getFiles(parent) -- 1816
	local newName = Path:getName(new) -- 1817
	local oldName = Path:getName(old) -- 1818
	local name = oldName:lower() -- 1819
	local ext = Path:getExt(old) -- 1820
	for _index_0 = 1, #files do -- 1821
		local file = files[_index_0] -- 1821
		if name == Path:getName(file):lower() then -- 1822
			local _exp_0 = Path:getExt(file) -- 1823
			if "tl" == _exp_0 then -- 1823
				if ("vs" == ext) then -- 1823
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1824
				end -- 1823
			elseif "lua" == _exp_0 then -- 1825
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1825
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1826
				end -- 1825
			end -- 1823
		end -- 1822
	end -- 1821
	return true -- 1827
end -- 1790
HttpServer:post("/delete", function(req) -- 1829
	do -- 1830
		local _type_0 = type(req) -- 1830
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1830
		if _tab_0 then -- 1830
			local path -- 1830
			do -- 1830
				local _obj_0 = req.body -- 1830
				local _type_1 = type(_obj_0) -- 1830
				if "table" == _type_1 or "userdata" == _type_1 then -- 1830
					path = _obj_0.path -- 1830
				end -- 1830
			end -- 1830
			if path ~= nil then -- 1830
				if isIDEWebViewProfilePath(path, true) then -- 1831
					return { -- 1831
						success = false, -- 1831
						message = "Cannot delete the IDE WebView2 data directory" -- 1831
					} -- 1831
				end -- 1831
				if deleteAsset(path) then -- 1832
					return { -- 1832
						success = true -- 1832
					} -- 1832
				end -- 1832
			end -- 1830
		end -- 1830
	end -- 1830
	return { -- 1829
		success = false -- 1829
	} -- 1829
end) -- 1829
HttpServer:post("/rename", function(req) -- 1834
	do -- 1835
		local _type_0 = type(req) -- 1835
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1835
		if _tab_0 then -- 1835
			local old -- 1835
			do -- 1835
				local _obj_0 = req.body -- 1835
				local _type_1 = type(_obj_0) -- 1835
				if "table" == _type_1 or "userdata" == _type_1 then -- 1835
					old = _obj_0.old -- 1835
				end -- 1835
			end -- 1835
			local new -- 1835
			do -- 1835
				local _obj_0 = req.body -- 1835
				local _type_1 = type(_obj_0) -- 1835
				if "table" == _type_1 or "userdata" == _type_1 then -- 1835
					new = _obj_0.new -- 1835
				end -- 1835
			end -- 1835
			if old ~= nil and new ~= nil then -- 1835
				if moveAsset(old, new) then -- 1836
					return { -- 1836
						success = true -- 1836
					} -- 1836
				end -- 1836
			end -- 1835
		end -- 1835
	end -- 1835
	return { -- 1834
		success = false -- 1834
	} -- 1834
end) -- 1834
local normalizeAssetPaths -- 1838
normalizeAssetPaths = function(paths) -- 1838
	if not (type(paths) == "table") then -- 1839
		return nil -- 1839
	end -- 1839
	local unique = { } -- 1840
	local candidates = { } -- 1841
	for _index_0 = 1, #paths do -- 1842
		local path = paths[_index_0] -- 1842
		if not (type(path) == "string") then -- 1843
			return nil -- 1843
		end -- 1843
		local relative = relativeToRoot(path, Content.writablePath) -- 1844
		if relative == nil or relative == "" or not Content:exist(path) then -- 1845
			return nil -- 1845
		end -- 1845
		if not unique[path] then -- 1846
			unique[path] = true -- 1847
			candidates[#candidates + 1] = path -- 1848
		end -- 1846
	end -- 1842
	table.sort(candidates, function(a, b) -- 1849
		return #a < #b -- 1849
	end) -- 1849
	local result = { } -- 1850
	for _index_0 = 1, #candidates do -- 1851
		local path = candidates[_index_0] -- 1851
		local contained = false -- 1852
		for _index_1 = 1, #result do -- 1853
			local parent = result[_index_1] -- 1853
			if relativeToRoot(path, parent) ~= nil then -- 1854
				contained = true -- 1855
				break -- 1856
			end -- 1854
		end -- 1853
		if not contained then -- 1857
			result[#result + 1] = path -- 1857
		end -- 1857
	end -- 1851
	return result -- 1858
end -- 1838
HttpServer:postSchedule("/assets/batch", function(req) -- 1860
	do -- 1861
		local _type_0 = type(req) -- 1861
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1861
		if _tab_0 then -- 1861
			local operation -- 1861
			do -- 1861
				local _obj_0 = req.body -- 1861
				local _type_1 = type(_obj_0) -- 1861
				if "table" == _type_1 or "userdata" == _type_1 then -- 1861
					operation = _obj_0.operation -- 1861
				end -- 1861
			end -- 1861
			local sources -- 1861
			do -- 1861
				local _obj_0 = req.body -- 1861
				local _type_1 = type(_obj_0) -- 1861
				if "table" == _type_1 or "userdata" == _type_1 then -- 1861
					sources = _obj_0.sources -- 1861
				end -- 1861
			end -- 1861
			if operation ~= nil and sources ~= nil then -- 1861
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1862
					return { -- 1862
						success = false, -- 1862
						message = "invalid operation" -- 1862
					} -- 1862
				end -- 1862
				sources = normalizeAssetPaths(sources) -- 1863
				if not (sources and #sources > 0) then -- 1864
					return { -- 1864
						success = false, -- 1864
						message = "invalid sources" -- 1864
					} -- 1864
				end -- 1864
				if operation == "delete" then -- 1865
					for _index_0 = 1, #sources do -- 1866
						local source = sources[_index_0] -- 1866
						if isIDEWebViewProfilePath(source, true) then -- 1867
							return { -- 1867
								success = false, -- 1867
								message = "Cannot delete the IDE WebView2 data directory" -- 1867
							} -- 1867
						end -- 1867
					end -- 1866
				end -- 1865
				local target = req.body.target -- 1868
				local destinations = { } -- 1869
				if operation ~= "delete" then -- 1870
					if not (type(target) == "string") then -- 1871
						return { -- 1871
							success = false, -- 1871
							message = "invalid target" -- 1871
						} -- 1871
					end -- 1871
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1872
					if targetRelative == nil then -- 1873
						return { -- 1873
							success = false, -- 1873
							message = "invalid target" -- 1873
						} -- 1873
					end -- 1873
					if not (Content:exist(target) and Content:isdir(target)) then -- 1874
						return { -- 1874
							success = false, -- 1874
							message = "invalid target" -- 1874
						} -- 1874
					end -- 1874
					for _index_0 = 1, #sources do -- 1875
						local source = sources[_index_0] -- 1875
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1876
							return { -- 1877
								success = false, -- 1877
								message = "target inside source" -- 1877
							} -- 1877
						end -- 1876
						local destination = Path(target, Path:getFilename(source)) -- 1878
						if Content:exist(destination) then -- 1879
							return { -- 1879
								success = false, -- 1879
								message = "target existed" -- 1879
							} -- 1879
						end -- 1879
						if destinations[destination] then -- 1880
							return { -- 1880
								success = false, -- 1880
								message = "duplicate target" -- 1880
							} -- 1880
						end -- 1880
						destinations[destination] = true -- 1881
					end -- 1875
				end -- 1870
				local changes = { } -- 1882
				local affectedSet = { } -- 1883
				local affectedDirectories = { } -- 1884
				local addAffected -- 1885
				addAffected = function(dir) -- 1885
					if affectedSet[dir] then -- 1886
						return -- 1886
					end -- 1886
					affectedSet[dir] = true -- 1887
					affectedDirectories[#affectedDirectories + 1] = dir -- 1888
				end -- 1885
				if operation ~= "delete" then -- 1889
					addAffected(target) -- 1889
				end -- 1889
				for _index_0 = 1, #sources do -- 1890
					local source = sources[_index_0] -- 1890
					addAffected(Path:getPath(source)) -- 1891
					if operation == "delete" then -- 1892
						if not deleteAsset(source) then -- 1893
							return { -- 1893
								success = false, -- 1893
								message = "delete failed", -- 1893
								changes = changes, -- 1893
								affectedDirectories = affectedDirectories -- 1893
							} -- 1893
						end -- 1893
						changes[#changes + 1] = { -- 1894
							old = source -- 1894
						} -- 1894
					else -- 1896
						local destination = Path(target, Path:getFilename(source)) -- 1896
						local ok -- 1897
						if operation == "copy" then -- 1897
							ok = Content:copyAsync(source, destination) -- 1898
						else -- 1900
							ok = moveAsset(source, destination) -- 1900
						end -- 1897
						if not ok then -- 1901
							return { -- 1901
								success = false, -- 1901
								message = operation .. " failed", -- 1901
								changes = changes, -- 1901
								affectedDirectories = affectedDirectories -- 1901
							} -- 1901
						end -- 1901
						changes[#changes + 1] = { -- 1902
							old = source, -- 1902
							new = destination -- 1902
						} -- 1902
					end -- 1892
				end -- 1890
				return { -- 1903
					success = true, -- 1903
					changes = changes, -- 1903
					affectedDirectories = affectedDirectories -- 1903
				} -- 1903
			end -- 1861
		end -- 1861
	end -- 1861
	return { -- 1860
		success = false, -- 1860
		message = "invalid request" -- 1860
	} -- 1860
end) -- 1860
local projectFallbackPaths -- 1905
projectFallbackPaths = function(projectRoot, projFile) -- 1905
	local paths, seen = { }, { } -- 1906
	local add -- 1907
	add = function(dir) -- 1907
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1908
			seen[dir] = true -- 1909
			paths[#paths + 1] = dir -- 1910
		end -- 1908
	end -- 1907
	local addRoot -- 1911
	addRoot = function(root) -- 1911
		local roots = GetProjectSearchPaths(root) -- 1912
		for index = #roots, 1, -1 do -- 1913
			add(roots[index]) -- 1914
		end -- 1913
	end -- 1911
	addRoot(projectRoot) -- 1915
	if projFile and projFile ~= "" then -- 1916
		local projDir = getProjectDirFromFile(projFile) -- 1917
		if projDir then -- 1917
			addRoot(projDir) -- 1918
		else -- 1920
			add(Path:getPath(projFile)) -- 1920
		end -- 1917
	end -- 1916
	return paths -- 1921
end -- 1905
local withProjectSearchPaths -- 1923
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1923
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1924
	if not (#fallbackPaths > 0) then -- 1925
		return fn() -- 1925
	end -- 1925
	local searchPaths = Content.searchPaths -- 1926
	for _index_0 = 1, #fallbackPaths do -- 1927
		local dir = fallbackPaths[_index_0] -- 1927
		Content:addSearchPath(dir) -- 1927
	end -- 1927
	local _ <close> = setmetatable({ }, { -- 1928
		__close = function() -- 1928
			Content.searchPaths = searchPaths -- 1928
		end -- 1928
	}) -- 1928
	return fn() -- 1929
end -- 1923
HttpServer:post("/exist", function(req) -- 1930
	do -- 1931
		local _type_0 = type(req) -- 1931
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1931
		if _tab_0 then -- 1931
			local file -- 1931
			do -- 1931
				local _obj_0 = req.body -- 1931
				local _type_1 = type(_obj_0) -- 1931
				if "table" == _type_1 or "userdata" == _type_1 then -- 1931
					file = _obj_0.file -- 1931
				end -- 1931
			end -- 1931
			if file ~= nil then -- 1931
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1932
					return { -- 1933
						success = Content:exist(file) -- 1933
					} -- 1933
				end) -- 1932
			end -- 1931
		end -- 1931
	end -- 1931
	return { -- 1930
		success = false -- 1930
	} -- 1930
end) -- 1930
HttpServer:postSchedule("/read", function(req) -- 1934
	do -- 1935
		local _type_0 = type(req) -- 1935
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1935
		if _tab_0 then -- 1935
			local path -- 1935
			do -- 1935
				local _obj_0 = req.body -- 1935
				local _type_1 = type(_obj_0) -- 1935
				if "table" == _type_1 or "userdata" == _type_1 then -- 1935
					path = _obj_0.path -- 1935
				end -- 1935
			end -- 1935
			if path ~= nil then -- 1935
				local readFile -- 1936
				readFile = function() -- 1936
					if Content:exist(path) and not Content:isdir(path) then -- 1937
						local content = Content:loadAsync(path) -- 1938
						if content then -- 1938
							return { -- 1939
								content = content, -- 1939
								success = true, -- 1939
								fullPath = Content:getFullPath(path) -- 1939
							} -- 1939
						end -- 1938
					end -- 1937
					return nil -- 1936
				end -- 1936
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1940
				if result then -- 1940
					return result -- 1940
				end -- 1940
			end -- 1935
		end -- 1935
	end -- 1935
	return { -- 1934
		success = false -- 1934
	} -- 1934
end) -- 1934
local agentDocLanguage -- 1942
agentDocLanguage = function(language) -- 1942
	if language == "zh-Hans" then -- 1943
		return "zh" -- 1943
	else -- 1943
		return "en" -- 1943
	end -- 1943
end -- 1942
HttpServer:postSchedule("/doc/search", function(req) -- 1945
	local body = req.body or { } -- 1946
	local language = body.docLanguage -- 1947
	if not (("en" == language or "zh-Hans" == language)) then -- 1948
		return { -- 1948
			success = false, -- 1948
			message = "unsupported doc language" -- 1948
		} -- 1948
	end -- 1948
	local docType = body.docType -- 1949
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1950
		return { -- 1950
			success = false, -- 1950
			message = "unsupported doc type" -- 1950
		} -- 1950
	end -- 1950
	local codeLanguage = body.programmingLanguage -- 1951
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 1952
		return { -- 1952
			success = false, -- 1952
			message = "unsupported programming language" -- 1952
		} -- 1952
	end -- 1952
	if not body.pattern then -- 1953
		return { -- 1953
			success = false, -- 1953
			message = "missing pattern" -- 1953
		} -- 1953
	end -- 1953
	local result = nil -- 1954
	AgentTools.searchDoraDocHttp({ -- 1956
		pattern = body.pattern, -- 1956
		docLanguage = agentDocLanguage(language), -- 1957
		docType = docType, -- 1958
		programmingLanguage = codeLanguage, -- 1959
		limit = body.limit, -- 1960
		useRegex = body.useRegex, -- 1961
		caseSensitive = body.caseSensitive, -- 1962
		includeContent = body.includeContent, -- 1963
		contentWindow = body.contentWindow -- 1964
	}, function(res) -- 1965
		result = res -- 1966
	end) -- 1955
	wait(function() -- 1967
		return result ~= nil -- 1967
	end) -- 1967
	if result and result.success then -- 1968
		result.docLanguage = language -- 1969
	end -- 1968
	if result then -- 1970
		return result -- 1971
	else -- 1973
		return { -- 1973
			success = false, -- 1973
			message = "doc search failed" -- 1973
		} -- 1973
	end -- 1970
	return { -- 1945
		success = false, -- 1945
		message = "invalid call" -- 1945
	} -- 1945
end) -- 1945
HttpServer:postSchedule("/doc/read", function(req) -- 1975
	local body = req.body or { } -- 1976
	local language = body.docLanguage -- 1977
	if not (("en" == language or "zh-Hans" == language)) then -- 1978
		return { -- 1978
			success = false, -- 1978
			message = "unsupported doc language" -- 1978
		} -- 1978
	end -- 1978
	if not body.file then -- 1979
		return { -- 1979
			success = false, -- 1979
			message = "missing file" -- 1979
		} -- 1979
	end -- 1979
	local result = AgentTools.readDoraDoc({ -- 1981
		docLanguage = agentDocLanguage(language), -- 1981
		file = body.file, -- 1982
		startLine = body.startLine, -- 1983
		endLine = body.endLine -- 1984
	}) -- 1980
	if result and result.success then -- 1985
		result.docLanguage = language -- 1986
	end -- 1985
	return result -- 1987
end) -- 1975
local readSyncFile -- 1989
readSyncFile = function(req) -- 1989
	do -- 1990
		local _type_0 = type(req) -- 1990
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1990
		if _tab_0 then -- 1990
			local params = req.params -- 1990
			if params ~= nil then -- 1990
				local path = params.path -- 1991
				if not (type(path) == "string" and path ~= "") then -- 1992
					return { -- 1992
						success = false, -- 1992
						message = "invalid path" -- 1992
					} -- 1992
				end -- 1992
				local exts -- 1993
				if params.exts then -- 1993
					local _accum_0 = { } -- 1994
					local _len_0 = 1 -- 1994
					for ext in params.exts:gmatch("[^|]*") do -- 1994
						_accum_0[_len_0] = ext -- 1994
						_len_0 = _len_0 + 1 -- 1994
					end -- 1994
					exts = _accum_0 -- 1994
				else -- 1995
					exts = { -- 1995
						"" -- 1995
					} -- 1995
				end -- 1993
				local readFileAt -- 1996
				readFileAt = function(targetPath) -- 1996
					if Content:exist(targetPath) then -- 1997
						local content = Content:load(targetPath) -- 1998
						if content then -- 1998
							return { -- 1999
								content = content, -- 1999
								success = true, -- 1999
								fullPath = Content:getFullPath(targetPath) -- 1999
							} -- 1999
						end -- 1998
					end -- 1997
					return nil -- 1996
				end -- 1996
				local readFile -- 2000
				readFile = function(fallbackPaths) -- 2000
					for _index_0 = 1, #exts do -- 2001
						local ext = exts[_index_0] -- 2001
						local targetPath = path .. ext -- 2002
						if not Content:isAbsolutePath(targetPath) then -- 2003
							for _index_1 = 1, #fallbackPaths do -- 2004
								local fallback = fallbackPaths[_index_1] -- 2004
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2005
								if fallbackResult then -- 2005
									return fallbackResult -- 2006
								end -- 2005
							end -- 2004
						end -- 2003
						local fileResult = readFileAt(targetPath) -- 2007
						if fileResult then -- 2007
							return fileResult -- 2008
						end -- 2007
					end -- 2001
					return nil -- 2000
				end -- 2000
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2009
				if readResult then -- 2009
					return readResult -- 2010
				end -- 2009
			end -- 1990
		end -- 1990
	end -- 1990
	return { -- 1989
		success = false -- 1989
	} -- 1989
end -- 1989
HttpServer:get("/read-sync", readSyncFile) -- 2012
HttpServer:post("/read-sync", function(req) -- 2013
	return readSyncFile({ -- 2013
		params = req.body -- 2013
	}) -- 2013
end) -- 2013
local addGeneratedSourceHeader -- 2015
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2015
	if preserveTIC80 == nil then -- 2015
		preserveTIC80 = false -- 2015
	end -- 2015
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2016
	if preserveTIC80 then -- 2017
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2018
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2019
		end -- 2018
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2020
	end -- 2017
	return tostring(header) .. "\n" .. tostring(codes) -- 2021
end -- 2015
local compileFileAsync -- 2023
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2023
	if projectRoot == nil then -- 2023
		projectRoot = nil -- 2023
	end -- 2023
	local file = inputFile -- 2024
	local searchPath -- 2025
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2025
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2026
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2029
	elseif not Content:isAbsolutePath(inputFile) then -- 2030
		searchPath = "" -- 2031
	else -- 2032
		local dir = getProjectDirFromFile(inputFile) -- 2032
		if dir then -- 2032
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2033
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2037
		else -- 2039
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2039
			searchPath = "" -- 2042
		end -- 2032
	end -- 2025
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2043
	local yueext = yue.options.extension -- 2044
	local resultCodes = nil -- 2045
	local resultError = nil -- 2046
	do -- 2047
		local _exp_0 = Path:getExt(inputFile) -- 2047
		if yueext == _exp_0 then -- 2047
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2048
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2049
				if not codes then -- 2050
					resultError = err -- 2051
					return -- 2052
				end -- 2050
				local extraGlobal -- 2053
				if isTIC80 then -- 2053
					extraGlobal = tic80APIs -- 2053
				else -- 2053
					extraGlobal = nil -- 2053
				end -- 2053
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2054
				if not success then -- 2055
					local diagnostics -- 2056
					do -- 2056
						local _accum_0 = { } -- 2056
						local _len_0 = 1 -- 2056
						for _index_0 = 1, #message do -- 2056
							local _des_0 = message[_index_0] -- 2056
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2056
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2057
							_len_0 = _len_0 + 1 -- 2057
						end -- 2056
						diagnostics = _accum_0 -- 2056
					end -- 2056
					resultError = table.concat(diagnostics, "\n") -- 2058
					return -- 2059
				end -- 2055
				if codes == "" then -- 2060
					resultCodes = "" -- 2061
					return nil -- 2062
				end -- 2060
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2063
				return resultCodes -- 2064
			end, function(success) -- 2049
				if not success then -- 2065
					if resultCodes == nil then -- 2066
						resultCodes = false -- 2067
					elseif resultCodes ~= "" then -- 2068
						resultCodes = false -- 2069
						resultError = "failed to save " .. tostring(outputFile) -- 2070
					end -- 2066
				end -- 2065
			end) -- 2049
		elseif "tl" == _exp_0 then -- 2071
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2072
			if isTIC80 then -- 2073
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2074
			end -- 2073
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2075
			if codes then -- 2076
				if isTIC80 then -- 2077
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2078
				end -- 2077
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2079
				if not Content:saveAsync(outputFile, resultCodes) then -- 2080
					resultCodes = false -- 2081
					resultError = "failed to save " .. tostring(outputFile) -- 2082
				end -- 2080
			else -- 2084
				resultCodes = false -- 2084
				resultError = err -- 2085
			end -- 2076
		elseif "xml" == _exp_0 then -- 2086
			local codes, err = xml.tolua(sourceCodes) -- 2087
			if codes then -- 2088
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2089
				if not Content:saveAsync(outputFile, resultCodes) then -- 2090
					resultCodes = false -- 2091
					resultError = "failed to save " .. tostring(outputFile) -- 2092
				end -- 2090
			else -- 2094
				resultCodes = false -- 2094
				resultError = err -- 2095
			end -- 2088
		end -- 2047
	end -- 2047
	wait(function() -- 2096
		return resultCodes ~= nil -- 2096
	end) -- 2096
	if resultCodes then -- 2097
		return resultCodes -- 2098
	else -- 2100
		return nil, resultError -- 2100
	end -- 2097
	return nil -- 2023
end -- 2023
HttpServer:postSchedule("/write", function(req) -- 2102
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2103
	local buildSucceeded = false -- 2104
	local _ <close> = setmetatable({ }, { -- 2105
		__close = function() -- 2105
			return finishUpdate(buildSucceeded) -- 2105
		end -- 2105
	}) -- 2105
	do -- 2106
		local _type_0 = type(req) -- 2106
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2106
		if _tab_0 then -- 2106
			local path -- 2106
			do -- 2106
				local _obj_0 = req.body -- 2106
				local _type_1 = type(_obj_0) -- 2106
				if "table" == _type_1 or "userdata" == _type_1 then -- 2106
					path = _obj_0.path -- 2106
				end -- 2106
			end -- 2106
			local content -- 2106
			do -- 2106
				local _obj_0 = req.body -- 2106
				local _type_1 = type(_obj_0) -- 2106
				if "table" == _type_1 or "userdata" == _type_1 then -- 2106
					content = _obj_0.content -- 2106
				end -- 2106
			end -- 2106
			if path ~= nil and content ~= nil then -- 2106
				if Content:saveAsync(path, content) then -- 2107
					do -- 2108
						local _exp_0 = Path:getExt(path) -- 2108
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2108
							if '' == Path:getExt(Path:getName(path)) then -- 2109
								local resultCodes = compileFileAsync(path, content) -- 2110
								buildSucceeded = resultCodes ~= nil -- 2111
								return { -- 2112
									success = true, -- 2112
									resultCodes = resultCodes -- 2112
								} -- 2112
							end -- 2109
						end -- 2108
					end -- 2108
					buildSucceeded = true -- 2113
					return { -- 2114
						success = true -- 2114
					} -- 2114
				end -- 2107
			end -- 2106
		end -- 2106
	end -- 2106
	return { -- 2102
		success = false -- 2102
	} -- 2102
end) -- 2102
local getWaProjectDirFromFile = nil -- 2116
HttpServer:postSchedule("/build", function(req) -- 2118
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2119
	local buildSucceeded = false -- 2120
	local _ <close> = setmetatable({ }, { -- 2121
		__close = function() -- 2121
			return finishUpdate(buildSucceeded) -- 2121
		end -- 2121
	}) -- 2121
	do -- 2122
		local _type_0 = type(req) -- 2122
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2122
		if _tab_0 then -- 2122
			local path -- 2122
			do -- 2122
				local _obj_0 = req.body -- 2122
				local _type_1 = type(_obj_0) -- 2122
				if "table" == _type_1 or "userdata" == _type_1 then -- 2122
					path = _obj_0.path -- 2122
				end -- 2122
			end -- 2122
			if path ~= nil then -- 2122
				local projectRoot = req.body.projectRoot -- 2123
				if Content:isdir(path) then -- 2124
					local projDir = getWaProjectDirFromFile(path) -- 2125
					if projDir then -- 2125
						local message = Wasm:buildWaAsync(projDir) -- 2126
						if message == "" then -- 2127
							return { -- 2128
								success = true -- 2128
							} -- 2128
						else -- 2130
							return { -- 2130
								success = false, -- 2130
								message = message -- 2130
							} -- 2130
						end -- 2127
					end -- 2125
				end -- 2124
				local _exp_0 = Path:getExt(path) -- 2131
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2132
					local content = Content:loadAsync(path) -- 2133
					if content then -- 2133
						local result = godotCheckAsync(path, content, false) -- 2134
						buildSucceeded = result.success and not result.skipped -- 2135
						return { -- 2136
							success = buildSucceeded, -- 2136
							resultCodes = "", -- 2136
							info = result.info -- 2136
						} -- 2136
					end -- 2133
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2137
					if '' == Path:getExt(Path:getName(path)) then -- 2138
						local content = Content:loadAsync(path) -- 2139
						if content then -- 2139
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2140
							if resultCodes then -- 2141
								buildSucceeded = true -- 2142
								return { -- 2143
									success = true, -- 2143
									resultCodes = resultCodes -- 2143
								} -- 2143
							end -- 2141
							return { -- 2144
								success = false, -- 2144
								message = compileError or "Compilation failed" -- 2144
							} -- 2144
						end -- 2139
					end -- 2138
				elseif "wa" == _exp_0 then -- 2145
					local projDir = getWaProjectDirFromFile(path) -- 2146
					if projDir then -- 2146
						local message = Wasm:buildWaAsync(projDir) -- 2147
						if message == "" then -- 2148
							return { -- 2149
								success = true -- 2149
							} -- 2149
						else -- 2151
							return { -- 2151
								success = false, -- 2151
								message = message -- 2151
							} -- 2151
						end -- 2148
					else -- 2153
						return { -- 2153
							success = false, -- 2153
							message = 'Wa file needs a project' -- 2153
						} -- 2153
					end -- 2146
				end -- 2131
			end -- 2122
		end -- 2122
	end -- 2122
	return { -- 2118
		success = false -- 2118
	} -- 2118
end) -- 2118
local extentionLevels = { -- 2156
	vs = 2, -- 2156
	bl = 2, -- 2157
	ts = 1, -- 2158
	tsx = 1, -- 2159
	tl = 1, -- 2160
	yue = 1, -- 2161
	xml = 1, -- 2162
	lua = 0 -- 2163
} -- 2155
local visitAssets -- 2165
visitAssets = function(path, workspace, builtin, recursive) -- 2165
	if recursive == nil then -- 2165
		recursive = true -- 2165
	end -- 2165
	local children = nil -- 2166
	local dirs = Content:getDirs(path) -- 2167
	for _index_0 = 1, #dirs do -- 2168
		local dir = dirs[_index_0] -- 2168
		local dirPath = Path(path, dir) -- 2169
		if workspace then -- 2170
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2171
				goto _continue_0 -- 2172
			end -- 2171
			if isIDEWebViewProfilePath(dirPath) then -- 2173
				goto _continue_0 -- 2173
			end -- 2173
		elseif dir == ".git" or dir == ".godot" then -- 2174
			goto _continue_0 -- 2175
		end -- 2170
		if not children then -- 2176
			children = { } -- 2176
		end -- 2176
		if recursive then -- 2177
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2178
		else -- 2180
			children[#children + 1] = { -- 2181
				key = dirPath, -- 2181
				dir = true, -- 2182
				title = dir, -- 2183
				builtin = builtin, -- 2184
				isLeaf = false -- 2185
			} -- 2180
		end -- 2177
		::_continue_0:: -- 2169
	end -- 2168
	local files = Content:getFiles(path) -- 2187
	local names = { } -- 2188
	for _index_0 = 1, #files do -- 2189
		local file = files[_index_0] -- 2189
		if (".DS_Store" == file) then -- 2190
			goto _continue_1 -- 2191
		end -- 2190
		local ext = Path:getExt(file) -- 2192
		if not extentionLevels[ext] then -- 2193
			names[file] = "" -- 2194
			goto _continue_1 -- 2195
		end -- 2193
		local name = Path:getName(file) -- 2196
		ext = names[name] -- 2197
		if ext then -- 2197
			local lv1 -- 2198
			do -- 2198
				local _exp_0 = extentionLevels[ext] -- 2198
				if _exp_0 ~= nil then -- 2198
					lv1 = _exp_0 -- 2198
				else -- 2198
					lv1 = -1 -- 2198
				end -- 2198
			end -- 2198
			ext = Path:getExt(file) -- 2199
			local lv2 -- 2200
			do -- 2200
				local _exp_0 = extentionLevels[ext] -- 2200
				if _exp_0 ~= nil then -- 2200
					lv2 = _exp_0 -- 2200
				else -- 2200
					lv2 = -1 -- 2200
				end -- 2200
			end -- 2200
			if lv2 > lv1 then -- 2201
				names[name] = ext -- 2202
			elseif lv2 == lv1 then -- 2203
				names[name .. '.' .. ext] = "" -- 2204
			end -- 2201
		else -- 2206
			ext = Path:getExt(file) -- 2206
			if not extentionLevels[ext] then -- 2207
				names[file] = "" -- 2208
			else -- 2210
				names[name] = ext -- 2210
			end -- 2207
		end -- 2197
		::_continue_1:: -- 2190
	end -- 2189
	do -- 2211
		local _accum_0 = { } -- 2211
		local _len_0 = 1 -- 2211
		for name, ext in pairs(names) do -- 2211
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2211
			_len_0 = _len_0 + 1 -- 2211
		end -- 2211
		files = _accum_0 -- 2211
	end -- 2211
	for _index_0 = 1, #files do -- 2212
		local file = files[_index_0] -- 2212
		if not children then -- 2213
			children = { } -- 2213
		end -- 2213
		children[#children + 1] = { -- 2215
			key = Path(path, file), -- 2215
			dir = false, -- 2216
			title = file, -- 2217
			builtin = builtin -- 2218
		} -- 2214
	end -- 2212
	if children then -- 2220
		table.sort(children, function(a, b) -- 2221
			if a.dir == b.dir then -- 2222
				return a.title < b.title -- 2223
			else -- 2225
				return a.dir -- 2225
			end -- 2222
		end) -- 2221
	end -- 2220
	return { -- 2227
		key = path, -- 2227
		dir = true, -- 2228
		title = Path:getFilename(path), -- 2229
		builtin = builtin, -- 2230
		isLeaf = not children, -- 2231
		children = children -- 2232
	} -- 2226
end -- 2165
HttpServer:post("/assets/children", function(req) -- 2235
	do -- 2236
		local _type_0 = type(req) -- 2236
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2236
		if _tab_0 then -- 2236
			local path -- 2236
			do -- 2236
				local _obj_0 = req.body -- 2236
				local _type_1 = type(_obj_0) -- 2236
				if "table" == _type_1 or "userdata" == _type_1 then -- 2236
					path = _obj_0.path -- 2236
				end -- 2236
			end -- 2236
			if path ~= nil then -- 2236
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2237
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2238
					return { -- 2238
						success = false -- 2238
					} -- 2238
				end -- 2238
				if workspace and isIDEWebViewProfilePath(path) then -- 2239
					return { -- 2239
						success = false -- 2239
					} -- 2239
				end -- 2239
				local node = visitAssets(path, workspace, builtin, false) -- 2240
				return { -- 2241
					success = true, -- 2241
					children = node.children or { } -- 2241
				} -- 2241
			end -- 2236
		end -- 2236
	end -- 2236
	return { -- 2235
		success = false -- 2235
	} -- 2235
end) -- 2235
HttpServer:post("/assets/files", function(req) -- 2243
	do -- 2244
		local _type_0 = type(req) -- 2244
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2244
		if _tab_0 then -- 2244
			local path -- 2244
			do -- 2244
				local _obj_0 = req.body -- 2244
				local _type_1 = type(_obj_0) -- 2244
				if "table" == _type_1 or "userdata" == _type_1 then -- 2244
					path = _obj_0.path -- 2244
				end -- 2244
			end -- 2244
			if path ~= nil then -- 2244
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2245
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2246
				if not (workspace or builtin) then -- 2247
					return { -- 2247
						success = false -- 2247
					} -- 2247
				end -- 2247
				if not (Content:exist(path) and Content:isdir(path)) then -- 2248
					return { -- 2248
						success = false -- 2248
					} -- 2248
				end -- 2248
				if workspace and isIDEWebViewProfilePath(path) then -- 2249
					return { -- 2249
						success = false -- 2249
					} -- 2249
				end -- 2249
				local globs = { -- 2250
					"**", -- 2250
					"!**/.DS_Store", -- 2250
					"!**/.godot/**" -- 2250
				} -- 2250
				if workspace then -- 2251
					globs = { -- 2253
						"**", -- 2253
						"!**/.DS_Store", -- 2253
						"!**/.upload/**", -- 2254
						"!**/.download/**", -- 2254
						"!**/.www/**", -- 2255
						"!**/.build/**", -- 2255
						"!**/.git/**", -- 2256
						"!**/.cache/**", -- 2256
						"!**/.godot/**", -- 2257
						"!**/node_modules/**" -- 2258
					} -- 2252
				end -- 2251
				local files -- 2260
				do -- 2260
					local _accum_0 = { } -- 2260
					local _len_0 = 1 -- 2260
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2260
					for _index_0 = 1, #_list_0 do -- 2260
						local file = _list_0[_index_0] -- 2260
						local fullPath = Path(path, file) -- 2261
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2262
							goto _continue_0 -- 2262
						end -- 2262
						_accum_0[_len_0] = fullPath -- 2263
						_len_0 = _len_0 + 1 -- 2261
						::_continue_0:: -- 2261
					end -- 2260
					files = _accum_0 -- 2260
				end -- 2260
				return { -- 2264
					success = true, -- 2264
					files = files -- 2264
				} -- 2264
			end -- 2244
		end -- 2244
	end -- 2244
	return { -- 2243
		success = false -- 2243
	} -- 2243
end) -- 2243
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2308
	local _tab_0 = { -- 2308
		{ -- 2309
			key = Path(Content.assetPath), -- 2309
			dir = true, -- 2310
			builtin = true, -- 2311
			title = zh and "内置资源" or "Built-in", -- 2312
			children = builtinChildren -- 2313
		} -- 2308
	} -- 2315
	local _obj_0 = workspace.children or { } -- 2315
	local _idx_0 = #_tab_0 + 1 -- 2315
	for _index_0 = 1, #_obj_0 do -- 2315
		local _value_0 = _obj_0[_index_0] -- 2315
		_tab_0[_idx_0] = _value_0 -- 2315
		_idx_0 = _idx_0 + 1 -- 2315
	end -- 2315
	return _tab_0 -- 2308
end -- 2308
HttpServer:post("/assets", function() -- 2266
	local Entry = require("Script.Dev.Entry") -- 2267
	local engineDev = Entry.getEngineDev() -- 2268
	local workspace -- 2269
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2269
		workspace = { } -- 2270
	else -- 2272
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2272
	end -- 2269
	local zh = (App.locale:match("^zh") ~= nil) -- 2273
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2274
	readme.title = zh and "说明文档" or "Readme" -- 2275
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2276
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2277
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2278
	tools.title = zh and "开发工具" or "Tools" -- 2279
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2280
	font.title = zh and "字体" or "Font" -- 2281
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2282
	lib.title = zh and "程序库" or "Lib" -- 2283
	if engineDev then -- 2284
		local _list_0 = lib.children -- 2285
		for _index_0 = 1, #_list_0 do -- 2285
			local child = _list_0[_index_0] -- 2285
			if not (child.title == "Dora") then -- 2286
				goto _continue_0 -- 2286
			end -- 2286
			local title = zh and "zh-Hans" or "en" -- 2287
			do -- 2288
				local _accum_0 = { } -- 2288
				local _len_0 = 1 -- 2288
				local _list_1 = child.children -- 2288
				for _index_1 = 1, #_list_1 do -- 2288
					local c = _list_1[_index_1] -- 2288
					if c.title ~= title then -- 2288
						_accum_0[_len_0] = c -- 2288
						_len_0 = _len_0 + 1 -- 2288
					end -- 2288
				end -- 2288
				child.children = _accum_0 -- 2288
			end -- 2288
			break -- 2289
			::_continue_0:: -- 2286
		end -- 2285
	else -- 2291
		local _accum_0 = { } -- 2291
		local _len_0 = 1 -- 2291
		local _list_0 = lib.children -- 2291
		for _index_0 = 1, #_list_0 do -- 2291
			local child = _list_0[_index_0] -- 2291
			if child.title ~= "Dora" then -- 2291
				_accum_0[_len_0] = child -- 2291
				_len_0 = _len_0 + 1 -- 2291
			end -- 2291
		end -- 2291
		lib.children = _accum_0 -- 2291
	end -- 2284
	local builtinChildren = { -- 2292
		readme, -- 2292
		apiDoc, -- 2292
		tools, -- 2292
		font, -- 2292
		lib -- 2292
	} -- 2292
	if engineDev then -- 2293
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2294
		do -- 2295
			local _obj_0 = dev.children -- 2295
			_obj_0[#_obj_0 + 1] = { -- 2296
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2296
				dir = false, -- 2297
				builtin = true, -- 2298
				title = "init.yue" -- 2299
			} -- 2295
		end -- 2295
		builtinChildren[#builtinChildren + 1] = dev -- 2301
	end -- 2293
	return { -- 2303
		key = Content.writablePath, -- 2303
		dir = true, -- 2304
		root = true, -- 2305
		title = "Assets", -- 2306
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2307
	} -- 2302
end) -- 2266
HttpServer:post("/entry/list", function(req) -- 2319
	local Entry = require("Script.Dev.Entry") -- 2320
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2321
	res.success = true -- 2322
	return res -- 2323
end) -- 2319
HttpServer:post("/run/status", function() -- 2325
	local Entry = require("Script.Dev.Entry") -- 2326
	return Entry.getCurrentEntryStatus() -- 2327
end) -- 2325
HttpServer:postSchedule("/run", function(req) -- 2329
	do -- 2330
		local _type_0 = type(req) -- 2330
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2330
		if _tab_0 then -- 2330
			local file -- 2330
			do -- 2330
				local _obj_0 = req.body -- 2330
				local _type_1 = type(_obj_0) -- 2330
				if "table" == _type_1 or "userdata" == _type_1 then -- 2330
					file = _obj_0.file -- 2330
				end -- 2330
			end -- 2330
			if file ~= nil then -- 2330
				if not (type(file) == "string" and file ~= "") then -- 2331
					return { -- 2331
						success = false -- 2331
					} -- 2331
				end -- 2331
				if not Content:isAbsolutePath(file) then -- 2332
					local devFile = Path(Content.writablePath, file) -- 2333
					if Content:exist(devFile) then -- 2334
						file = devFile -- 2334
					end -- 2334
				end -- 2332
				local asProj = req.body.asProj -- 2335
				local isDir = Content:exist(file) and Content:isdir(file) -- 2336
				if isDir and asProj == false then -- 2337
					return { -- 2337
						success = false -- 2337
					} -- 2337
				end -- 2337
				local Entry = require("Script.Dev.Entry") -- 2338
				local workDir -- 2339
				if asProj or (isDir and asProj == nil) then -- 2340
					local projectRoot = req.body.projectRoot -- 2341
					if isDir then -- 2342
						workDir = file -- 2343
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2344
						workDir = projectRoot -- 2345
					else -- 2347
						workDir = getProjectDirFromFile(file) -- 2347
					end -- 2342
					if workDir then -- 2348
						Entry.allClear() -- 2349
						local target = Path(workDir, "init") -- 2350
						local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2351
						local success, err = Entry.enterEntryAsync({ -- 2352
							entryName = "Project", -- 2352
							fileName = target, -- 2352
							workDir = workDir, -- 2352
							projectRoot = workDir, -- 2352
							runKind = "project" -- 2352
						}) -- 2352
						if success and not err and req.body.waitForFrame == true then -- 2353
							local RunTransition = require("Script.Dev.RunTransition") -- 2354
							success, err = RunTransition.waitForFrameAsync(Entry, runId, Content:exist(Path(workDir, "project.godot"))) -- 2355
						end -- 2353
						target = Path:getName(Path:getPath(target)) -- 2356
						return { -- 2357
							success = success, -- 2357
							target = target, -- 2357
							err = err -- 2357
						} -- 2357
					end -- 2348
				else -- 2359
					workDir = getProjectDirFromFile(file) -- 2359
					if not workDir and Path:getExt(file) == "wasm" then -- 2360
						local parent = Path:getPath(file) -- 2361
						if Content:exist(Path(parent, "wa.mod")) then -- 2362
							workDir = parent -- 2363
						end -- 2362
					end -- 2360
				end -- 2340
				Entry.allClear() -- 2364
				file = Path:replaceExt(file, "") -- 2365
				local entry = { -- 2367
					entryName = Path:getName(file), -- 2367
					fileName = file, -- 2368
					runKind = "file" -- 2369
				} -- 2366
				if workDir then -- 2370
					entry.workDir = workDir -- 2371
					entry.projectRoot = workDir -- 2372
				end -- 2370
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2373
				local success, err = Entry.enterEntryAsync(entry) -- 2374
				if success and not err and req.body.waitForFrame == true then -- 2375
					local RunTransition = require("Script.Dev.RunTransition") -- 2376
					success, err = RunTransition.waitForFrameAsync(Entry, runId, workDir and Content:exist(Path(workDir, "project.godot"))) -- 2377
				end -- 2375
				return { -- 2378
					success = success, -- 2378
					err = err -- 2378
				} -- 2378
			end -- 2330
		end -- 2330
	end -- 2330
	return { -- 2329
		success = false -- 2329
	} -- 2329
end) -- 2329
local _anon_func_7 = function(result) -- 2420
	if result.success then -- 2420
		return nil -- 2420
	else -- 2420
		return "PREVIEW_FAILED" -- 2420
	end -- 2420
end -- 2420
HttpServer:postSchedule("/agent/preview", function(req) -- 2380
	local releaseAgent = AgentHost.acquire() -- 2381
	local _ <close> = setmetatable({ }, { -- 2382
		__close = function() -- 2382
			return releaseAgent() -- 2382
		end -- 2382
	}) -- 2382
	do -- 2383
		local _type_0 = type(req) -- 2383
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2383
		if _tab_0 then -- 2383
			local projectRoot -- 2383
			do -- 2383
				local _obj_0 = req.body -- 2383
				local _type_1 = type(_obj_0) -- 2383
				if "table" == _type_1 or "userdata" == _type_1 then -- 2383
					projectRoot = _obj_0.projectRoot -- 2383
				end -- 2383
			end -- 2383
			if projectRoot ~= nil then -- 2383
				if not getProjectSourceRoot(projectRoot) then -- 2384
					return { -- 2384
						success = false, -- 2384
						code = "INVALID_PROJECT", -- 2384
						message = "projectRoot must be an existing absolute directory" -- 2384
					} -- 2384
				end -- 2384
				local entryFile = req.body.entry or "init.lua" -- 2385
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2386
					return { -- 2386
						success = false, -- 2386
						code = "INVALID_ENTRY", -- 2386
						message = "entry must be a non-empty project-relative path" -- 2386
					} -- 2386
				end -- 2386
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2387
					0.5 -- 2387
				} -- 2387
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2388
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2389
					return { -- 2389
						success = false, -- 2389
						code = "INVALID_QUEUE_TIMEOUT", -- 2389
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2389
					} -- 2389
				end -- 2389
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2390
				local AgentOperation = require("Agent.Tool.Operation") -- 2391
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2392
				local requestId = AgentOperation.createOperationId() -- 2393
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2394
				if not enqueued.success then -- 2395
					return { -- 2395
						success = false, -- 2395
						code = "ENTRY_QUEUE_REJECTED", -- 2395
						message = enqueued.message -- 2395
					} -- 2395
				end -- 2395
				local queuedAt = App.runningTime -- 2396
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2397
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2398
						local state = agentEntryRunQueue:get(requestId) -- 2399
						agentEntryRunQueue:cancel(requestId) -- 2400
						return { -- 2402
							success = false, -- 2402
							code = "ENTRY_QUEUE_TIMEOUT", -- 2403
							message = "timed out waiting for the Dora entry runtime", -- 2404
							requestId = requestId, -- 2405
							queuePosition = state.position -- 2406
						} -- 2401
					end -- 2398
					sleep() -- 2407
				end -- 2397
				local queueWaitSeconds = App.runningTime - queuedAt -- 2408
				local _ <close> = setmetatable({ }, { -- 2409
					__close = function() -- 2409
						return agentEntryRunQueue:release(requestId) -- 2409
					end -- 2409
				}) -- 2409
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2410
				local Entry = require("Script.Dev.Entry") -- 2411
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2413
					workDir = projectRoot, -- 2413
					operationId = requestId, -- 2414
					print = function() end -- 2415
				}, Entry) -- 2412
				local result = preview({ -- 2417
					entry = entryFile, -- 2417
					captureAtSeconds = captureAtSeconds -- 2417
				}) -- 2417
				return { -- 2419
					success = result.success, -- 2419
					code = _anon_func_7(result), -- 2420
					message = result.message, -- 2421
					requestId = requestId, -- 2422
					queueWaitSeconds = queueWaitSeconds, -- 2423
					interruptedUserRun = result.interruptedUserRun, -- 2424
					files = result.files, -- 2425
					frames = result.frames -- 2426
				} -- 2418
			end -- 2383
		end -- 2383
	end -- 2383
	return { -- 2380
		success = false, -- 2380
		message = "invalid call" -- 2380
	} -- 2380
end) -- 2380
HttpServer:postSchedule("/agent/command", function(req) -- 2428
	local releaseAgent = AgentHost.acquire() -- 2429
	local _ <close> = setmetatable({ }, { -- 2430
		__close = function() -- 2430
			return releaseAgent() -- 2430
		end -- 2430
	}) -- 2430
	do -- 2431
		local _type_0 = type(req) -- 2431
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2431
		if _tab_0 then -- 2431
			local body = req.body -- 2431
			if body ~= nil then -- 2431
				local projectRoot = body.projectRoot -- 2432
				if not getProjectSourceRoot(projectRoot) then -- 2433
					return { -- 2433
						success = false, -- 2433
						code = "INVALID_PROJECT", -- 2433
						message = "projectRoot must be an existing absolute directory" -- 2433
					} -- 2433
				end -- 2433
				local AgentValidation = require("Agent.Tool.Validation") -- 2434
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2435
				if not validated.success then -- 2436
					return { -- 2436
						success = false, -- 2436
						code = "INVALID_COMMAND", -- 2436
						message = validated.message -- 2436
					} -- 2436
				end -- 2436
				local input = validated.value -- 2437
				local AgentCommand = require("Agent.Tool.Command") -- 2438
				local result = nil -- 2439
				local failure = nil -- 2440
				local promise = AgentCommand.executeCommand({ -- 2442
					workDir = projectRoot, -- 2442
					mode = input.mode, -- 2443
					code = input.code, -- 2444
					command = input.command, -- 2445
					cwd = input.cwd, -- 2446
					timeoutSeconds = input.timeoutSeconds -- 2447
				}) -- 2441
				promise:addCallbacks((function(_, value) -- 2448
					result = value -- 2448
				end), (function(_, err) -- 2448
					failure = tostring(err) -- 2448
				end)) -- 2448
				wait(function() -- 2449
					return result ~= nil or failure ~= nil -- 2449
				end) -- 2449
				if failure then -- 2450
					return { -- 2450
						success = false, -- 2450
						code = "COMMAND_BRIDGE_FAILED", -- 2450
						message = failure -- 2450
					} -- 2450
				end -- 2450
				if not result.success then -- 2451
					result.code = "COMMAND_FAILED" -- 2452
				end -- 2451
				return result -- 2453
			end -- 2431
		end -- 2431
	end -- 2431
	return { -- 2428
		success = false, -- 2428
		code = "INVALID_COMMAND", -- 2428
		message = "invalid call" -- 2428
	} -- 2428
end) -- 2428
HttpServer:postSchedule("/stop", function() -- 2455
	local Entry = require("Script.Dev.Entry") -- 2456
	return { -- 2457
		success = Entry.stop() -- 2457
	} -- 2457
end) -- 2455
local minifyAsync -- 2459
minifyAsync = function(sourcePath, minifyPath) -- 2459
	if not Content:exist(sourcePath) then -- 2460
		return -- 2460
	end -- 2460
	local Entry = require("Script.Dev.Entry") -- 2461
	local errors = { } -- 2462
	local files = Entry.getAllFiles(sourcePath, { -- 2463
		"lua" -- 2463
	}, true) -- 2463
	do -- 2464
		local _accum_0 = { } -- 2464
		local _len_0 = 1 -- 2464
		for _index_0 = 1, #files do -- 2464
			local file = files[_index_0] -- 2464
			if file:sub(1, 1) ~= '.' then -- 2464
				_accum_0[_len_0] = file -- 2464
				_len_0 = _len_0 + 1 -- 2464
			end -- 2464
		end -- 2464
		files = _accum_0 -- 2464
	end -- 2464
	local paths -- 2465
	do -- 2465
		local _tbl_0 = { } -- 2465
		for _index_0 = 1, #files do -- 2465
			local file = files[_index_0] -- 2465
			_tbl_0[Path:getPath(file)] = true -- 2465
		end -- 2465
		paths = _tbl_0 -- 2465
	end -- 2465
	for path in pairs(paths) do -- 2466
		Content:mkdir(Path(minifyPath, path)) -- 2466
	end -- 2466
	local _ <close> = setmetatable({ }, { -- 2467
		__close = function() -- 2467
			package.loaded["luaminify.FormatMini"] = nil -- 2468
			package.loaded["luaminify.ParseLua"] = nil -- 2469
			package.loaded["luaminify.Scope"] = nil -- 2470
			package.loaded["luaminify.Util"] = nil -- 2471
		end -- 2467
	}) -- 2467
	local FormatMini -- 2472
	do -- 2472
		local _obj_0 = require("luaminify") -- 2472
		FormatMini = _obj_0.FormatMini -- 2472
	end -- 2472
	local fileCount = #files -- 2473
	local count = 0 -- 2474
	for _index_0 = 1, #files do -- 2475
		local file = files[_index_0] -- 2475
		thread(function() -- 2476
			local _ <close> = setmetatable({ }, { -- 2477
				__close = function() -- 2477
					count = count + 1 -- 2477
				end -- 2477
			}) -- 2477
			local input = Path(sourcePath, file) -- 2478
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2479
			if Content:exist(input) then -- 2480
				local sourceCodes = Content:loadAsync(input) -- 2481
				local res, err = FormatMini(sourceCodes) -- 2482
				if res then -- 2483
					Content:saveAsync(output, res) -- 2484
					return print("Minify " .. tostring(file)) -- 2485
				else -- 2487
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2487
				end -- 2483
			else -- 2489
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2489
			end -- 2480
		end) -- 2476
		sleep() -- 2490
	end -- 2475
	wait(function() -- 2491
		return count == fileCount -- 2491
	end) -- 2491
	if #errors > 0 then -- 2492
		print(table.concat(errors, '\n')) -- 2493
	end -- 2492
	print("Obfuscation done.") -- 2494
	return files -- 2495
end -- 2459
local zipping = false -- 2497
HttpServer:postSchedule("/zip", function(req) -- 2498
	do -- 2499
		local _type_0 = type(req) -- 2499
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2499
		if _tab_0 then -- 2499
			local path -- 2499
			do -- 2499
				local _obj_0 = req.body -- 2499
				local _type_1 = type(_obj_0) -- 2499
				if "table" == _type_1 or "userdata" == _type_1 then -- 2499
					path = _obj_0.path -- 2499
				end -- 2499
			end -- 2499
			local zipFile -- 2499
			do -- 2499
				local _obj_0 = req.body -- 2499
				local _type_1 = type(_obj_0) -- 2499
				if "table" == _type_1 or "userdata" == _type_1 then -- 2499
					zipFile = _obj_0.zipFile -- 2499
				end -- 2499
			end -- 2499
			local obfuscated -- 2499
			do -- 2499
				local _obj_0 = req.body -- 2499
				local _type_1 = type(_obj_0) -- 2499
				if "table" == _type_1 or "userdata" == _type_1 then -- 2499
					obfuscated = _obj_0.obfuscated -- 2499
				end -- 2499
			end -- 2499
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2499
				if zipping then -- 2500
					goto failed -- 2500
				end -- 2500
				zipping = true -- 2501
				local _ <close> = setmetatable({ }, { -- 2502
					__close = function() -- 2502
						zipping = false -- 2502
					end -- 2502
				}) -- 2502
				if not Content:exist(path) then -- 2503
					goto failed -- 2503
				end -- 2503
				Content:mkdir(Path:getPath(zipFile)) -- 2504
				if obfuscated then -- 2505
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2506
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2507
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2508
					Content:remove(scriptPath) -- 2509
					Content:remove(obfuscatedPath) -- 2510
					Content:remove(tempPath) -- 2511
					Content:mkdir(scriptPath) -- 2512
					Content:mkdir(obfuscatedPath) -- 2513
					Content:mkdir(tempPath) -- 2514
					if not Content:copyAsync(path, tempPath) then -- 2515
						goto failed -- 2515
					end -- 2515
					local Entry = require("Script.Dev.Entry") -- 2516
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2517
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2518
						"tl", -- 2518
						"yue", -- 2518
						"lua", -- 2518
						"ts", -- 2518
						"tsx", -- 2518
						"vs", -- 2518
						"bl", -- 2518
						"xml", -- 2518
						"wa", -- 2518
						"mod" -- 2518
					}, true) -- 2518
					for _index_0 = 1, #scriptFiles do -- 2519
						local file = scriptFiles[_index_0] -- 2519
						Content:remove(Path(tempPath, file)) -- 2520
					end -- 2519
					for _index_0 = 1, #luaFiles do -- 2521
						local file = luaFiles[_index_0] -- 2521
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2522
					end -- 2521
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2523
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2524
					end) then -- 2523
						goto failed -- 2523
					end -- 2523
					return { -- 2525
						success = true -- 2525
					} -- 2525
				else -- 2527
					return { -- 2527
						success = Content:zipAsync(path, zipFile, function(file) -- 2527
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2528
						end) -- 2527
					} -- 2527
				end -- 2505
			end -- 2499
		end -- 2499
	end -- 2499
	::failed:: -- 2529
	return { -- 2498
		success = false -- 2498
	} -- 2498
end) -- 2498
HttpServer:postSchedule("/unzip", function(req) -- 2531
	do -- 2532
		local _type_0 = type(req) -- 2532
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2532
		if _tab_0 then -- 2532
			local zipFile -- 2532
			do -- 2532
				local _obj_0 = req.body -- 2532
				local _type_1 = type(_obj_0) -- 2532
				if "table" == _type_1 or "userdata" == _type_1 then -- 2532
					zipFile = _obj_0.zipFile -- 2532
				end -- 2532
			end -- 2532
			local path -- 2532
			do -- 2532
				local _obj_0 = req.body -- 2532
				local _type_1 = type(_obj_0) -- 2532
				if "table" == _type_1 or "userdata" == _type_1 then -- 2532
					path = _obj_0.path -- 2532
				end -- 2532
			end -- 2532
			if zipFile ~= nil and path ~= nil then -- 2532
				return { -- 2533
					success = Content:unzipAsync(zipFile, path, function(file) -- 2533
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2534
					end) -- 2533
				} -- 2533
			end -- 2532
		end -- 2532
	end -- 2532
	return { -- 2531
		success = false -- 2531
	} -- 2531
end) -- 2531
HttpServer:post("/editing-info", function(req) -- 2536
	local Entry = require("Script.Dev.Entry") -- 2537
	local config = Entry.getConfig() -- 2538
	local _type_0 = type(req) -- 2539
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2539
	local _match_0 = false -- 2539
	if _tab_0 then -- 2539
		local editingInfo -- 2539
		do -- 2539
			local _obj_0 = req.body -- 2539
			local _type_1 = type(_obj_0) -- 2539
			if "table" == _type_1 or "userdata" == _type_1 then -- 2539
				editingInfo = _obj_0.editingInfo -- 2539
			end -- 2539
		end -- 2539
		if editingInfo ~= nil then -- 2539
			_match_0 = true -- 2539
			config.editingInfo = editingInfo -- 2540
			return { -- 2541
				success = true -- 2541
			} -- 2541
		end -- 2539
	end -- 2539
	if not _match_0 then -- 2539
		if not (config.editingInfo ~= nil) then -- 2543
			local folder -- 2544
			if App.locale:match('^zh') then -- 2544
				folder = 'zh-Hans' -- 2544
			else -- 2544
				folder = 'en' -- 2544
			end -- 2544
			config.editingInfo = json.encode({ -- 2546
				index = 0, -- 2546
				files = { -- 2548
					{ -- 2549
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2549
						title = "welcome.md" -- 2550
					} -- 2548
				} -- 2547
			}) -- 2545
		end -- 2543
		return { -- 2554
			success = true, -- 2554
			editingInfo = config.editingInfo -- 2554
		} -- 2554
	end -- 2539
end) -- 2536
HttpServer:post("/command", function(req) -- 2556
	do -- 2557
		local _type_0 = type(req) -- 2557
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2557
		if _tab_0 then -- 2557
			local code -- 2557
			do -- 2557
				local _obj_0 = req.body -- 2557
				local _type_1 = type(_obj_0) -- 2557
				if "table" == _type_1 or "userdata" == _type_1 then -- 2557
					code = _obj_0.code -- 2557
				end -- 2557
			end -- 2557
			local log -- 2557
			do -- 2557
				local _obj_0 = req.body -- 2557
				local _type_1 = type(_obj_0) -- 2557
				if "table" == _type_1 or "userdata" == _type_1 then -- 2557
					log = _obj_0.log -- 2557
				end -- 2557
			end -- 2557
			if code ~= nil and log ~= nil then -- 2557
				emit("AppCommand", code, log) -- 2558
				return { -- 2559
					success = true -- 2559
				} -- 2559
			end -- 2557
		end -- 2557
	end -- 2557
	return { -- 2556
		success = false -- 2556
	} -- 2556
end) -- 2556
HttpServer:post("/log/save", function() -- 2561
	local folder = ".download" -- 2562
	local fullLogFile = "dora_full_logs.txt" -- 2563
	local fullFolder = Path(Content.writablePath, folder) -- 2564
	Content:mkdir(fullFolder) -- 2565
	local logPath = Path(fullFolder, fullLogFile) -- 2566
	if App:saveLog(logPath) then -- 2567
		return { -- 2568
			success = true, -- 2568
			path = Path(folder, fullLogFile) -- 2568
		} -- 2568
	end -- 2567
	return { -- 2561
		success = false -- 2561
	} -- 2561
end) -- 2561
local tailLines -- 2570
tailLines = function(text, count) -- 2570
	local lines = { } -- 2571
	text = text:gsub("\r\n", "\n") -- 2572
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2573
		lines[#lines + 1] = line -- 2574
	end -- 2573
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2575
		table.remove(lines) -- 2576
	end -- 2575
	local start = math.max(1, #lines - count + 1) -- 2577
	local out = { } -- 2578
	for i = start, #lines do -- 2579
		out[#out + 1] = lines[i] -- 2580
	end -- 2579
	return table.concat(out, "\n") -- 2581
end -- 2570
HttpServer:post("/log", function(req) -- 2583
	local count = 100 -- 2584
	if req and req.body and req.body.count ~= nil then -- 2585
		count = req.body.count -- 2586
	end -- 2585
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2587
		return { -- 2588
			success = false, -- 2588
			message = "count must be a positive integer" -- 2588
		} -- 2588
	end -- 2587
	local folder = ".download" -- 2589
	local fullLogFile = "dora_full_logs.txt" -- 2590
	local fullFolder = Path(Content.writablePath, folder) -- 2591
	Content:mkdir(fullFolder) -- 2592
	local logPath = Path(fullFolder, fullLogFile) -- 2593
	if App:saveLog(logPath) then -- 2594
		local text = Content:load(logPath) -- 2595
		if text then -- 2596
			return { -- 2597
				success = true, -- 2597
				log = tailLines(text, count) -- 2597
			} -- 2597
		else -- 2599
			return { -- 2599
				success = false, -- 2599
				message = "failed to read log" -- 2599
			} -- 2599
		end -- 2596
	else -- 2601
		return { -- 2601
			success = false, -- 2601
			message = "failed to save log" -- 2601
		} -- 2601
	end -- 2594
	return { -- 2583
		success = false -- 2583
	} -- 2583
end) -- 2583
HttpServer:post("/yarn/check", function(req) -- 2603
	local yarncompile = require("yarncompile") -- 2604
	do -- 2605
		local _type_0 = type(req) -- 2605
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2605
		if _tab_0 then -- 2605
			local code -- 2605
			do -- 2605
				local _obj_0 = req.body -- 2605
				local _type_1 = type(_obj_0) -- 2605
				if "table" == _type_1 or "userdata" == _type_1 then -- 2605
					code = _obj_0.code -- 2605
				end -- 2605
			end -- 2605
			if code ~= nil then -- 2605
				local jsonObject = json.decode(code) -- 2606
				if jsonObject then -- 2606
					local errors = { } -- 2607
					local _list_0 = jsonObject.nodes -- 2608
					for _index_0 = 1, #_list_0 do -- 2608
						local node = _list_0[_index_0] -- 2608
						local title, body = node.title, node.body -- 2609
						local luaCode, err = yarncompile(body) -- 2610
						if not luaCode then -- 2610
							errors[#errors + 1] = title .. ":" .. err -- 2611
						end -- 2610
					end -- 2608
					return { -- 2612
						success = true, -- 2612
						syntaxError = table.concat(errors, "\n\n") -- 2612
					} -- 2612
				end -- 2606
			end -- 2605
		end -- 2605
	end -- 2605
	return { -- 2603
		success = false -- 2603
	} -- 2603
end) -- 2603
HttpServer:post("/yarn/check-file", function(req) -- 2614
	local yarncompile = require("yarncompile") -- 2615
	do -- 2616
		local _type_0 = type(req) -- 2616
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2616
		if _tab_0 then -- 2616
			local code -- 2616
			do -- 2616
				local _obj_0 = req.body -- 2616
				local _type_1 = type(_obj_0) -- 2616
				if "table" == _type_1 or "userdata" == _type_1 then -- 2616
					code = _obj_0.code -- 2616
				end -- 2616
			end -- 2616
			if code ~= nil then -- 2616
				local res, _, err = yarncompile(code, true) -- 2617
				if not res then -- 2617
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2618
					return { -- 2619
						success = false, -- 2619
						message = message, -- 2619
						line = line, -- 2619
						column = column, -- 2619
						node = node -- 2619
					} -- 2619
				end -- 2617
			end -- 2616
		end -- 2616
	end -- 2616
	return { -- 2614
		success = true -- 2614
	} -- 2614
end) -- 2614
getWaProjectDirFromFile = function(file) -- 2621
	local current -- 2622
	if Content:isdir(file) then -- 2622
		current = file -- 2622
	else -- 2622
		current = Path:getPath(file) -- 2622
	end -- 2622
	if current == "" then -- 2623
		return nil -- 2623
	end -- 2623
	repeat -- 2624
		local modPath = Path(current, "wa.mod") -- 2625
		if Content:exist(modPath) then -- 2626
			return current, modPath -- 2627
		end -- 2626
		local parent = Path:getPath(current) -- 2628
		if parent == "" or parent == current then -- 2629
			break -- 2629
		end -- 2629
		current = parent -- 2630
	until false -- 2624
	return nil -- 2632
end -- 2621
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2634
	do -- 2635
		local _type_0 = type(req) -- 2635
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2635
		if _tab_0 then -- 2635
			local path -- 2635
			do -- 2635
				local _obj_0 = req.body -- 2635
				local _type_1 = type(_obj_0) -- 2635
				if "table" == _type_1 or "userdata" == _type_1 then -- 2635
					path = _obj_0.path -- 2635
				end -- 2635
			end -- 2635
			if path ~= nil then -- 2635
				local projDir = getWaProjectDirFromFile(path) -- 2636
				if projDir then -- 2636
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2637
					if not Content:exist(sourceDoraPath) then -- 2638
						return { -- 2639
							success = false, -- 2639
							message = "missing dora template" -- 2639
						} -- 2639
					end -- 2638
					local targetVendorPath = Path(projDir, "vendor") -- 2640
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2641
					if not Content:exist(targetVendorPath) then -- 2642
						if not Content:mkdir(targetVendorPath) then -- 2643
							return { -- 2644
								success = false, -- 2644
								message = "failed to create vendor folder" -- 2644
							} -- 2644
						end -- 2643
					elseif not Content:isdir(targetVendorPath) then -- 2645
						return { -- 2646
							success = false, -- 2646
							message = "vendor path is not a folder" -- 2646
						} -- 2646
					end -- 2642
					if Content:exist(targetDoraPath) then -- 2647
						if not Content:remove(targetDoraPath) then -- 2648
							return { -- 2649
								success = false, -- 2649
								message = "failed to remove old dora" -- 2649
							} -- 2649
						end -- 2648
					end -- 2647
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2650
						return { -- 2651
							success = false, -- 2651
							message = "failed to copy dora" -- 2651
						} -- 2651
					end -- 2650
					return { -- 2652
						success = true -- 2652
					} -- 2652
				else -- 2654
					return { -- 2654
						success = false, -- 2654
						message = 'Wa file needs a project' -- 2654
					} -- 2654
				end -- 2636
			end -- 2635
		end -- 2635
	end -- 2635
	return { -- 2634
		success = false, -- 2634
		message = "invalid call" -- 2634
	} -- 2634
end) -- 2634
HttpServer:postSchedule("/wa/build", function(req) -- 2656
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
					local message = Wasm:buildWaAsync(projDir) -- 2659
					if message == "" then -- 2660
						return { -- 2661
							success = true -- 2661
						} -- 2661
					else -- 2663
						return { -- 2663
							success = false, -- 2663
							message = message -- 2663
						} -- 2663
					end -- 2660
				else -- 2665
					return { -- 2665
						success = false, -- 2665
						message = 'Wa file needs a project' -- 2665
					} -- 2665
				end -- 2658
			end -- 2657
		end -- 2657
	end -- 2657
	return { -- 2666
		success = false, -- 2666
		message = 'failed to build' -- 2666
	} -- 2666
end) -- 2656
HttpServer:postSchedule("/wa/format", function(req) -- 2668
	do -- 2669
		local _type_0 = type(req) -- 2669
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2669
		if _tab_0 then -- 2669
			local file -- 2669
			do -- 2669
				local _obj_0 = req.body -- 2669
				local _type_1 = type(_obj_0) -- 2669
				if "table" == _type_1 or "userdata" == _type_1 then -- 2669
					file = _obj_0.file -- 2669
				end -- 2669
			end -- 2669
			if file ~= nil then -- 2669
				local code = Wasm:formatWaAsync(file) -- 2670
				if code == "" then -- 2671
					return { -- 2672
						success = false -- 2672
					} -- 2672
				else -- 2674
					return { -- 2674
						success = true, -- 2674
						code = code -- 2674
					} -- 2674
				end -- 2671
			end -- 2669
		end -- 2669
	end -- 2669
	return { -- 2675
		success = false -- 2675
	} -- 2675
end) -- 2668
HttpServer:postSchedule("/wa/create", function(req) -- 2677
	do -- 2678
		local _type_0 = type(req) -- 2678
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2678
		if _tab_0 then -- 2678
			local path -- 2678
			do -- 2678
				local _obj_0 = req.body -- 2678
				local _type_1 = type(_obj_0) -- 2678
				if "table" == _type_1 or "userdata" == _type_1 then -- 2678
					path = _obj_0.path -- 2678
				end -- 2678
			end -- 2678
			if path ~= nil then -- 2678
				if not Content:exist(Path:getPath(path)) then -- 2679
					return { -- 2680
						success = false, -- 2680
						message = "target path not existed" -- 2680
					} -- 2680
				end -- 2679
				if Content:exist(path) then -- 2681
					return { -- 2682
						success = false, -- 2682
						message = "target project folder existed" -- 2682
					} -- 2682
				end -- 2681
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2683
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2684
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2685
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2686
					return { -- 2689
						success = false, -- 2689
						message = "missing template project" -- 2689
					} -- 2689
				end -- 2686
				if not Content:mkdir(path) then -- 2690
					return { -- 2691
						success = false, -- 2691
						message = "failed to create project folder" -- 2691
					} -- 2691
				end -- 2690
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2692
					Content:remove(path) -- 2693
					return { -- 2694
						success = false, -- 2694
						message = "failed to copy template" -- 2694
					} -- 2694
				end -- 2692
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2695
					Content:remove(path) -- 2696
					return { -- 2697
						success = false, -- 2697
						message = "failed to copy template" -- 2697
					} -- 2697
				end -- 2695
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2698
					Content:remove(path) -- 2699
					return { -- 2700
						success = false, -- 2700
						message = "failed to copy template" -- 2700
					} -- 2700
				end -- 2698
				return { -- 2701
					success = true -- 2701
				} -- 2701
			end -- 2678
		end -- 2678
	end -- 2678
	return { -- 2677
		success = false, -- 2677
		message = "invalid call" -- 2677
	} -- 2677
end) -- 2677
local tsSnapshotGlobs = { -- 2704
	"**/*.ts", -- 2704
	"**/*.tsx", -- 2705
	"**/*.lua", -- 2706
	"!**/.*/**", -- 2707
	"!**/node_modules/**", -- 2708
	"!**/CMakeFiles/**" -- 2709
} -- 2703
local luaRuntimeModules -- 2711
do -- 2711
	local modules = { } -- 2712
	for name in pairs(_compilerRuntimeModules or { }) do -- 2713
		modules[#modules + 1] = name -- 2714
	end -- 2713
	local _list_0 = (_loveCompilerModules and _loveCompilerModules() or { }) -- 2715
	for _index_0 = 1, #_list_0 do -- 2715
		local name = _list_0[_index_0] -- 2715
		modules[#modules + 1] = name -- 2716
	end -- 2715
	table.sort(modules) -- 2717
	luaRuntimeModules = modules -- 2718
end -- 2711
HttpServer:post("/ts/runtime-modules", function() -- 2720
	return { -- 2720
		success = true, -- 2720
		luaRuntimeModules = luaRuntimeModules, -- 2720
		assetPath = Content.assetPath -- 2720
	} -- 2720
end) -- 2720
local compilerDeclarationRoot -- 2722
compilerDeclarationRoot = function() -- 2722
	local locale -- 2723
	if App.locale:match('^zh') then -- 2723
		locale = 'zh-Hans' -- 2723
	else -- 2723
		locale = 'en' -- 2723
	end -- 2723
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2724
end -- 2722
local compilerDefaultLib -- 2726
compilerDefaultLib = function() -- 2726
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2726
end -- 2726
local _anon_func_8 = function(file) -- 2754
	local _val_0 = Path:getExt(file) -- 2754
	return "ts" == _val_0 or "tsx" == _val_0 -- 2754
end -- 2754
local collectTSVirtualFiles -- 2728
collectTSVirtualFiles = function(sourceRoot) -- 2728
	local files = { } -- 2729
	local seen = { } -- 2730
	local addFile -- 2731
	addFile = function(file, moduleName, virtualFile) -- 2731
		if moduleName == nil then -- 2731
			moduleName = nil -- 2731
		end -- 2731
		if virtualFile == nil then -- 2731
			virtualFile = nil -- 2731
		end -- 2731
		local targetFile = virtualFile or file -- 2732
		do -- 2733
			local entry = seen[targetFile] -- 2733
			if entry then -- 2733
				if moduleName and moduleName ~= "" then -- 2734
					entry.moduleName = moduleName -- 2734
				end -- 2734
				return -- 2735
			end -- 2733
		end -- 2733
		local content = Content:load(file) -- 2736
		if content then -- 2736
			local entry = { -- 2737
				file = targetFile, -- 2737
				content = content -- 2737
			} -- 2737
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2738
				entry.sourcePath = file -- 2738
			end -- 2738
			if moduleName and moduleName ~= "" then -- 2739
				entry.moduleName = moduleName -- 2739
			end -- 2739
			seen[targetFile] = entry -- 2740
			files[#files + 1] = entry -- 2741
		end -- 2736
	end -- 2731
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2742
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2743
		local builtinPrefix -- 2745
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2745
			builtinPrefix = "Script/" -- 2746
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2747
			builtinPrefix = "" -- 2748
		else -- 2750
			builtinPrefix = nil -- 2750
		end -- 2745
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2751
		for _index_0 = 1, #_list_0 do -- 2751
			local subFile = _list_0[_index_0] -- 2751
			local file = Path(sourceRoot, subFile) -- 2752
			local moduleName = nil -- 2753
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2754
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2755
				if relative then -- 2755
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2756
				end -- 2755
			end -- 2754
			addFile(file, moduleName) -- 2757
		end -- 2751
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2758
		if Content:isdir(libraryRoot) then -- 2759
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2760
			for _index_0 = 1, #_list_1 do -- 2760
				local subFile = _list_1[_index_0] -- 2760
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2761
			end -- 2760
		end -- 2759
	end -- 2742
	local _list_0 = { -- 2762
		"Dev", -- 2762
		"Tools" -- 2762
	} -- 2762
	for _index_0 = 1, #_list_0 do -- 2762
		local namespace = _list_0[_index_0] -- 2762
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2763
		if Content:isdir(builtinRoot) then -- 2764
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2765
			for _index_1 = 1, #_list_1 do -- 2765
				local subFile = _list_1[_index_1] -- 2765
				local file = Path(builtinRoot, subFile) -- 2766
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2767
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2768
			end -- 2765
		end -- 2764
	end -- 2762
	local declarationRoot = compilerDeclarationRoot() -- 2769
	local _list_1 = Content:getFiles(declarationRoot) -- 2770
	for _index_0 = 1, #_list_1 do -- 2770
		local file = _list_1[_index_0] -- 2770
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2771
			local fullPath = Path(declarationRoot, file) -- 2772
			local moduleName = Path:getName(Path:getName(file)) -- 2773
			addFile(fullPath, moduleName) -- 2774
		end -- 2771
	end -- 2770
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2775
	local lualibBundleTarget -- 2776
	if sourceRoot then -- 2776
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2776
	else -- 2776
		lualibBundleTarget = "lualib_bundle.lua" -- 2776
	end -- 2776
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2777
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2778
	local _list_2 = Content:getFiles(lualibRoot) -- 2779
	for _index_0 = 1, #_list_2 do -- 2779
		local file = _list_2[_index_0] -- 2779
		if Path:getExt(file) == "lua" then -- 2780
			local virtualFile -- 2781
			if sourceRoot then -- 2781
				virtualFile = Path(sourceRoot, "lualib", file) -- 2781
			else -- 2781
				virtualFile = Path("lualib", file) -- 2781
			end -- 2781
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2782
		end -- 2780
	end -- 2779
	return files -- 2783
end -- 2728
local supportsCompilerWebView -- 2785
supportsCompilerWebView = function() -- 2785
	local _val_0 = App.platform -- 2785
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2785
end -- 2785
local projectCompilerScriptRoot -- 2786
projectCompilerScriptRoot = function(sourceRoot) -- 2786
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2787
		return nil -- 2787
	end -- 2787
	return GetProjectScriptRoot(sourceRoot) -- 2788
end -- 2786
local _anon_func_9 = function(file) -- 2792
	local _val_0 = Path:getExt(file) -- 2792
	return "ts" == _val_0 or "tsx" == _val_0 -- 2792
end -- 2792
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2790
	do -- 2791
		local _type_0 = type(req) -- 2791
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2791
		if _tab_0 then -- 2791
			local file -- 2791
			do -- 2791
				local _obj_0 = req.body -- 2791
				local _type_1 = type(_obj_0) -- 2791
				if "table" == _type_1 or "userdata" == _type_1 then -- 2791
					file = _obj_0.file -- 2791
				end -- 2791
			end -- 2791
			if file ~= nil then -- 2791
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2792
					return invalidArguments -- 2792
				end -- 2792
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2793
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2794
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2795
					return invalidArguments -- 2795
				end -- 2795
				return { -- 2797
					success = true, -- 2797
					projectRoot = snapshotRoot, -- 2798
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2799
					files = collectTSVirtualFiles(snapshotRoot), -- 2800
					luaRuntimeModules = luaRuntimeModules, -- 2801
					assetPath = Content.assetPath, -- 2802
					defaultLibFileName = compilerDefaultLib() -- 2803
				} -- 2796
			end -- 2791
		end -- 2791
	end -- 2791
	return invalidArguments -- 2790
end) -- 2790
local webIDECompilerReady = false -- 2805
local webIDEConnectionGeneration = 0 -- 2806
local tsProbeId = 0 -- 2807
local probeWebIDECompiler -- 2809
probeWebIDECompiler = function(isCancelled) -- 2809
	if HttpServer.wsConnectionCount == 0 then -- 2810
		return false -- 2810
	end -- 2810
	tsProbeId = tsProbeId + 1 -- 2811
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2812
	local generation = webIDEConnectionGeneration -- 2813
	local done, ready = false, false -- 2814
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2815
	local listener = Node() -- 2816
	listener:gslot("AppWS", function(event) -- 2817
		if event.type == "Receive" then -- 2818
			local res = json.decode(event.msg) -- 2819
			if res then -- 2819
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2820
					responses = responses + 1 -- 2821
					ready = ready or res.success == true -- 2822
					done = ready or responses >= expectedResponses -- 2823
				end -- 2820
			end -- 2819
		end -- 2818
	end) -- 2817
	emit("AppWS", "Send", json.encode({ -- 2824
		name = "TranspileTSProbe", -- 2824
		id = requestId -- 2824
	})) -- 2824
	local deadline = App.runningTime + 5 -- 2825
	wait(function() -- 2826
		return done or HttpServer.wsConnectionCount == 0 or generation ~= webIDEConnectionGeneration or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2826
	end) -- 2826
	listener:removeFromParent() -- 2827
	ready = ready and generation == webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 -- 2828
	if generation == webIDEConnectionGeneration then -- 2829
		webIDECompilerReady = ready -- 2829
	end -- 2829
	return ready -- 2830
end -- 2809
local compilerConnectionListener = Node() -- 2832
compilerConnectionListener:addTo(Director.systemUI) -- 2834
local _anon_func_10 = function(event) -- 2836
	local _val_0 = event.type -- 2836
	return "Open" == _val_0 or "Close" == _val_0 -- 2836
end -- 2836
compilerConnectionListener:gslot("AppWS", function(event) -- 2835
	if _anon_func_10(event) then -- 2836
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2837
		webIDECompilerReady = false -- 2838
		if HttpServer.wsConnectionCount > 0 then -- 2839
			return thread(function() -- 2840
				return probeWebIDECompiler() -- 2840
			end) -- 2840
		end -- 2839
	end -- 2836
end) -- 2835
local _anon_func_11 = function(res) -- 2865
	if res.success then -- 2865
		return "tool" -- 2865
	else -- 2865
		return res.failureKind -- 2865
	end -- 2865
end -- 2865
local transpileTSFileWithWebIDE -- 2842
do -- 2842
	local tsBuildRequestId = 0 -- 2843
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2844
		if not probeWebIDECompiler(isCancelled) then -- 2845
			if isCancelled and isCancelled() then -- 2846
				return { -- 2847
					success = false, -- 2847
					file = file, -- 2847
					message = "build canceled", -- 2847
					interrupted = true -- 2847
				} -- 2847
			end -- 2846
			return { -- 2848
				success = false, -- 2848
				file = file, -- 2848
				message = "TypeScript transpiler is not ready", -- 2848
				failureKind = "tool" -- 2848
			} -- 2848
		end -- 2845
		tsBuildRequestId = tsBuildRequestId + 1 -- 2849
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2850
		local done = false -- 2851
		local result = nil -- 2852
		local listener = Node() -- 2853
		listener:gslot("AppWS", function(event) -- 2854
			if event.type == "Receive" then -- 2855
				local res = json.decode(event.msg) -- 2856
				if res then -- 2856
					if res.name == "TranspileTS" and res.id == requestId then -- 2857
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2858
							local luaFile = Path:replaceExt(file, "lua") -- 2859
							if Content:save(luaFile, res.luaCode) then -- 2860
								result = { -- 2861
									success = true, -- 2861
									file = file -- 2861
								} -- 2861
							else -- 2863
								result = { -- 2863
									success = false, -- 2863
									file = file, -- 2863
									message = "failed to save " .. tostring(luaFile) -- 2863
								} -- 2863
							end -- 2860
						else -- 2865
							result = { -- 2865
								success = false, -- 2865
								file = file, -- 2865
								message = res.message or "Compiler returned no Lua output", -- 2865
								failureKind = _anon_func_11(res) -- 2865
							} -- 2865
						end -- 2858
						done = true -- 2866
					end -- 2857
				end -- 2856
			end -- 2855
		end) -- 2854
		emit("AppWS", "Send", json.encode({ -- 2867
			name = "TranspileTS", -- 2867
			id = requestId, -- 2867
			file = file, -- 2867
			content = content, -- 2867
			projectRoot = sourceRoot, -- 2867
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2867
			files = files, -- 2867
			luaRuntimeModules = luaRuntimeModules, -- 2867
			assetPath = Content.assetPath, -- 2867
			defaultLibFileName = compilerDefaultLib() -- 2867
		})) -- 2867
		local deadline = App.runningTime + 30 -- 2868
		wait(function() -- 2869
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2869
		end) -- 2869
		listener:removeFromParent() -- 2870
		if not done then -- 2871
			webIDECompilerReady = false -- 2872
			if isCancelled and isCancelled() then -- 2873
				return { -- 2874
					success = false, -- 2874
					file = file, -- 2874
					message = "build canceled", -- 2874
					interrupted = true -- 2874
				} -- 2874
			end -- 2873
			return { -- 2875
				success = false, -- 2875
				file = file, -- 2875
				message = "TypeScript transpile timed out or Web IDE disconnected", -- 2875
				failureKind = "tool" -- 2875
			} -- 2875
		end -- 2871
		return result -- 2876
	end -- 2844
end -- 2842
local compilerReadyTimeout <const> = 15 -- 2878
local compilerBuildTimeout <const> = 30 -- 2879
local compilerIdleCloseSeconds <const> = 8 -- 2880
local compilerReady = false -- 2881
local compilerRequested = false -- 2882
local compilerFailure = nil -- 2883
local compilerUsers = 0 -- 2884
local compilerCloseGeneration = 0 -- 2885
local compilerJobId = 0 -- 2886
local compilerJobs = { } -- 2887
local compilerResults = { } -- 2888
local compilerInFlight = { } -- 2889
HttpServer:post("/compiler/ready", function() -- 2891
	if not compilerRequested then -- 2892
		return { -- 2892
			success = false -- 2892
		} -- 2892
	end -- 2892
	compilerReady = true -- 2893
	return { -- 2894
		success = true -- 2894
	} -- 2894
end) -- 2891
HttpServer:post("/compiler/failure", function(req) -- 2896
	if not compilerRequested then -- 2897
		return { -- 2897
			success = false -- 2897
		} -- 2897
	end -- 2897
	do -- 2898
		local _type_0 = type(req) -- 2898
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2898
		if _tab_0 then -- 2898
			local message -- 2898
			do -- 2898
				local _obj_0 = req.body -- 2898
				local _type_1 = type(_obj_0) -- 2898
				if "table" == _type_1 or "userdata" == _type_1 then -- 2898
					message = _obj_0.message -- 2898
				end -- 2898
			end -- 2898
			if message ~= nil then -- 2898
				if type(message) == "string" then -- 2899
					compilerFailure = message -- 2900
					compilerReady = false -- 2901
					return { -- 2902
						success = true -- 2902
					} -- 2902
				end -- 2899
			end -- 2898
		end -- 2898
	end -- 2898
	return { -- 2896
		success = false -- 2896
	} -- 2896
end) -- 2896
HttpServer:postSchedule("/compiler/poll", function() -- 2904
	if not compilerRequested then -- 2905
		return { -- 2905
			success = false -- 2905
		} -- 2905
	end -- 2905
	compilerReady = true -- 2906
	local deadline = App.runningTime + 5 -- 2907
	wait(function() -- 2908
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 2908
	end) -- 2908
	if not (compilerRequested and not compilerFailure) then -- 2909
		return { -- 2909
			success = false -- 2909
		} -- 2909
	end -- 2909
	local job = table.remove(compilerJobs, 1) -- 2910
	if job then -- 2911
		compilerInFlight[job.id] = true -- 2912
	end -- 2911
	return { -- 2913
		success = true, -- 2913
		job = job -- 2913
	} -- 2913
end) -- 2904
HttpServer:post("/compiler/result", function(req) -- 2915
	do -- 2916
		local _type_0 = type(req) -- 2916
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2916
		if _tab_0 then -- 2916
			local body = req.body -- 2916
			if body ~= nil then -- 2916
				local id = body.id -- 2917
				if not (id and compilerInFlight[id]) then -- 2918
					return { -- 2918
						success = false, -- 2918
						message = "invalid compiler job" -- 2918
					} -- 2918
				end -- 2918
				compilerInFlight[id] = nil -- 2919
				compilerResults[id] = body -- 2920
				return { -- 2921
					success = true -- 2921
				} -- 2921
			end -- 2916
		end -- 2916
	end -- 2916
	return { -- 2915
		success = false -- 2915
	} -- 2915
end) -- 2915
local acquireCompiler -- 2923
acquireCompiler = function() -- 2923
	compilerUsers = compilerUsers + 1 -- 2924
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 2925
	if not compilerRequested then -- 2926
		compilerRequested = true -- 2927
		compilerReady = false -- 2928
		compilerFailure = nil -- 2929
		return emit("AppWebView", "/compiler.html", true) -- 2930
	end -- 2926
end -- 2923
local releaseCompiler -- 2932
releaseCompiler = function() -- 2932
	compilerUsers = math.max(compilerUsers - 1, 0) -- 2933
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 2934
	if not (compilerUsers == 0) then -- 2935
		return -- 2935
	end -- 2935
	local closeGeneration = compilerCloseGeneration -- 2936
	return thread(function() -- 2937
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 2938
		wait(function() -- 2939
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 2940
		end) -- 2939
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 2945
			compilerRequested = false -- 2946
			compilerReady = false -- 2947
			return emit("AppWebView", "/compiler.html", false) -- 2948
		end -- 2945
	end) -- 2937
end -- 2932
local removeCompilerJob -- 2950
removeCompilerJob = function(id) -- 2950
	for index = #compilerJobs, 1, -1 do -- 2951
		if compilerJobs[index].id == id then -- 2952
			table.remove(compilerJobs, index) -- 2953
		end -- 2952
	end -- 2951
	compilerInFlight[id] = nil -- 2954
	compilerResults[id] = nil -- 2955
end -- 2950
local transpileTSFileWithCompiler -- 2957
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 2957
	acquireCompiler() -- 2958
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 2959
	wait(function() -- 2960
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 2960
	end) -- 2960
	if not compilerReady then -- 2961
		releaseCompiler() -- 2962
		if isCancelled and isCancelled() then -- 2963
			return { -- 2964
				success = false, -- 2964
				file = file, -- 2964
				message = "build canceled", -- 2964
				interrupted = true -- 2964
			} -- 2964
		end -- 2963
		return { -- 2965
			success = false, -- 2965
			file = file, -- 2965
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 2965
			failureKind = "tool" -- 2965
		} -- 2965
	end -- 2961
	compilerJobId = compilerJobId + 1 -- 2966
	local jobId = compilerJobId -- 2967
	compilerJobs[#compilerJobs + 1] = { -- 2969
		id = jobId, -- 2969
		file = file, -- 2970
		content = content, -- 2971
		projectRoot = sourceRoot, -- 2972
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2973
		files = files, -- 2974
		luaRuntimeModules = luaRuntimeModules, -- 2975
		assetPath = Content.assetPath, -- 2976
		defaultLibFileName = compilerDefaultLib() -- 2977
	} -- 2968
	local deadline = App.runningTime + compilerBuildTimeout -- 2978
	wait(function() -- 2979
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2979
	end) -- 2979
	local response = compilerResults[jobId] -- 2980
	removeCompilerJob(jobId) -- 2981
	releaseCompiler() -- 2982
	if not response then -- 2983
		if isCancelled and isCancelled() then -- 2984
			return { -- 2985
				success = false, -- 2985
				file = file, -- 2985
				message = "build canceled", -- 2985
				interrupted = true -- 2985
			} -- 2985
		end -- 2984
		return { -- 2986
			success = false, -- 2986
			file = file, -- 2986
			message = compilerFailure or "TypeScript transpile timed out", -- 2986
			failureKind = "tool" -- 2986
		} -- 2986
	end -- 2983
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 2987
		local luaFile = Path:replaceExt(file, "lua") -- 2988
		if Content:save(luaFile, response.luaCode) then -- 2989
			return { -- 2990
				success = true, -- 2990
				file = file -- 2990
			} -- 2990
		end -- 2989
		return { -- 2991
			success = false, -- 2991
			file = file, -- 2991
			message = "failed to save " .. tostring(luaFile) -- 2991
		} -- 2991
	end -- 2987
	return { -- 2992
		success = false, -- 2992
		file = file, -- 2992
		message = response.message or "TypeScript transpile failed" -- 2992
	} -- 2992
end -- 2957
local compilerFailureListener = Node() -- 2994
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 2995
	compilerFailure = message -- 2996
	compilerReady = false -- 2997
end) -- 2995
local transpileTSFile -- 2999
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 2999
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3000
	files = files or collectTSVirtualFiles(sourceRoot) -- 3001
	if HttpServer.wsConnectionCount > 0 then -- 3002
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3003
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3004
			return result -- 3004
		end -- 3004
		webIDECompilerReady = false -- 3005
	end -- 3002
	if supportsCompilerWebView() then -- 3006
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3007
	end -- 3006
	return { -- 3008
		success = false, -- 3008
		file = file, -- 3008
		message = "Web IDE compiler not connected", -- 3008
		failureKind = "tool" -- 3008
	} -- 3008
end -- 2999
local buildTypeScriptFiles -- 3010
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3010
	local messages = { } -- 3011
	local recordResult -- 3012
	recordResult = function(result) -- 3012
		messages[#messages + 1] = result -- 3013
		if onResult then -- 3014
			return onResult(result) -- 3014
		end -- 3014
	end -- 3012
	local fileData = { } -- 3015
	for _index_0 = 1, #files do -- 3016
		local file = files[_index_0] -- 3016
		if "d" == Path:getExt(Path:getName(file)) then -- 3017
			goto _continue_0 -- 3017
		end -- 3017
		local content = Content:load(file) -- 3018
		if content then -- 3018
			if content:match("^%s*<%?xml") then -- 3019
				goto _continue_0 -- 3019
			end -- 3019
			fileData[file] = content -- 3020
			emit("AppWS", "Send", json.encode({ -- 3021
				name = "UpdateFile", -- 3021
				file = file, -- 3021
				exists = true, -- 3021
				content = content, -- 3021
				projectRoot = sourceRoot -- 3021
			})) -- 3021
		else -- 3023
			recordResult({ -- 3023
				success = false, -- 3023
				file = file, -- 3023
				message = "failed to read file" -- 3023
			}) -- 3023
		end -- 3018
		::_continue_0:: -- 3017
	end -- 3016
	if next(fileData) then -- 3024
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3025
		for file, content in pairs(fileData) do -- 3026
			if isCancelled and isCancelled() then -- 3027
				break -- 3027
			end -- 3027
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3028
		end -- 3026
	end -- 3024
	return messages -- 3029
end -- 3010
local _anon_func_12 = function(message, title) -- 3038
	if message then -- 3038
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3038
	else -- 3038
		return "Failed to build " .. tostring(title) -- 3038
	end -- 3038
end -- 3038
local logTypeScriptBuildResult -- 3031
logTypeScriptBuildResult = function(result) -- 3031
	local file = result.file -- 3032
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3033
	if result.success then -- 3034
		return Log("Info", "Built " .. tostring(title)) -- 3035
	else -- 3037
		local message = result.message -- 3037
		return Log("Error", _anon_func_12(message, title)) -- 3038
	end -- 3034
end -- 3031
local buildTypeScriptBatchWithLog -- 3040
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3040
	if #files == 0 then -- 3041
		return { } -- 3041
	end -- 3041
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3042
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3043
end -- 3040
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3057
	if isDir then -- 3057
		return path -- 3057
	else -- 3057
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3057
	end -- 3057
end -- 3057
local _anon_func_14 = function(path) -- 3060
	local _val_0 = Path:getExt(path) -- 3060
	return "ts" == _val_0 or "tsx" == _val_0 -- 3060
end -- 3060
local _anon_func_15 = function(file) -- 3065
	local _val_0 = Path:getExt(file) -- 3065
	return "ts" == _val_0 or "tsx" == _val_0 -- 3065
end -- 3065
local _anon_func_16 = function(file) -- 3071
	local _val_0 = Path:getExt(file) -- 3071
	return "ts" == _val_0 or "tsx" == _val_0 -- 3071
end -- 3071
HttpServer:postSchedule("/ts/build", function(req) -- 3045
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3046
	local buildSucceeded = false -- 3047
	local _ <close> = setmetatable({ }, { -- 3048
		__close = function() -- 3048
			return finishUpdate(buildSucceeded) -- 3048
		end -- 3048
	}) -- 3048
	do -- 3049
		local _type_0 = type(req) -- 3049
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3049
		if _tab_0 then -- 3049
			local path -- 3049
			do -- 3049
				local _obj_0 = req.body -- 3049
				local _type_1 = type(_obj_0) -- 3049
				if "table" == _type_1 or "userdata" == _type_1 then -- 3049
					path = _obj_0.path -- 3049
				end -- 3049
			end -- 3049
			if path ~= nil then -- 3049
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3050
					return { -- 3051
						success = false, -- 3051
						message = "Web IDE not connected" -- 3051
					} -- 3051
				end -- 3050
				local projectRoot = req.body.projectRoot -- 3052
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3053
				if not Content:exist(path) then -- 3054
					return { -- 3055
						success = false, -- 3055
						message = "path not existed" -- 3055
					} -- 3055
				end -- 3054
				local isDir = Content:isdir(path) -- 3056
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3057
				local messages = { } -- 3058
				if not isDir then -- 3059
					if not (_anon_func_14(path)) then -- 3060
						return { -- 3060
							success = false, -- 3060
							message = "expecting a TypeScript file" -- 3060
						} -- 3060
					end -- 3060
					messages = buildTypeScriptFiles({ -- 3061
						path -- 3061
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3061
				else -- 3062
					local selected = req.body.files -- 3062
					if selected then -- 3062
						if not (type(selected) == "table") then -- 3063
							return { -- 3063
								success = false, -- 3063
								message = "invalid TypeScript targets" -- 3063
							} -- 3063
						end -- 3063
						for _index_0 = 1, #selected do -- 3064
							local file = selected[_index_0] -- 3064
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3065
								return { -- 3066
									success = false, -- 3066
									message = "TypeScript target must be inside the build directory" -- 3066
								} -- 3066
							end -- 3065
						end -- 3064
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3067
					else -- 3069
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3069
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3070
							"!**/.*/**" -- 3070
						}) -- 3070
						for _index_0 = 1, #_list_0 do -- 3070
							local unit = _list_0[_index_0] -- 3070
							local files -- 3071
							do -- 3071
								local _accum_0 = { } -- 3071
								local _len_0 = 1 -- 3071
								local _list_1 = unit.files -- 3071
								for _index_1 = 1, #_list_1 do -- 3071
									local file = _list_1[_index_1] -- 3071
									if _anon_func_16(file) then -- 3071
										_accum_0[_len_0] = file -- 3071
										_len_0 = _len_0 + 1 -- 3071
									end -- 3071
								end -- 3071
								files = _accum_0 -- 3071
							end -- 3071
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3072
							for _index_1 = 1, #_list_1 do -- 3072
								local result = _list_1[_index_1] -- 3072
								messages[#messages + 1] = result -- 3073
							end -- 3072
						end -- 3070
					end -- 3062
				end -- 3059
				local success = true -- 3074
				for _index_0 = 1, #messages do -- 3075
					local item = messages[_index_0] -- 3075
					if not item.success then -- 3076
						success = false -- 3077
					end -- 3076
				end -- 3075
				local message = nil -- 3078
				if not success then -- 3079
					message = "TypeScript compilation failed" -- 3079
				end -- 3079
				buildSucceeded = success -- 3080
				return { -- 3081
					success = success, -- 3081
					messages = messages, -- 3081
					message = message -- 3081
				} -- 3081
			end -- 3049
		end -- 3049
	end -- 3049
	return { -- 3045
		success = false -- 3045
	} -- 3045
end) -- 3045
HttpServer:post("/download", function(req) -- 3083
	do -- 3084
		local _type_0 = type(req) -- 3084
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3084
		if _tab_0 then -- 3084
			local url -- 3084
			do -- 3084
				local _obj_0 = req.body -- 3084
				local _type_1 = type(_obj_0) -- 3084
				if "table" == _type_1 or "userdata" == _type_1 then -- 3084
					url = _obj_0.url -- 3084
				end -- 3084
			end -- 3084
			local target -- 3084
			do -- 3084
				local _obj_0 = req.body -- 3084
				local _type_1 = type(_obj_0) -- 3084
				if "table" == _type_1 or "userdata" == _type_1 then -- 3084
					target = _obj_0.target -- 3084
				end -- 3084
			end -- 3084
			if url ~= nil and target ~= nil then -- 3084
				local Entry = require("Script.Dev.Entry") -- 3085
				Entry.downloadFile(url, target) -- 3086
				return { -- 3087
					success = true -- 3087
				} -- 3087
			end -- 3084
		end -- 3084
	end -- 3084
	return { -- 3083
		success = false -- 3083
	} -- 3083
end) -- 3083
local isDesktopPlatform -- 3089
isDesktopPlatform = function() -- 3089
	local _val_0 = App.platform -- 3090
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3090
end -- 3089
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3092
local nativeIDEListener = Node() -- 3093
nativeIDEListener:addTo(Director.systemUI) -- 3094
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3095
	nativeIDEState, nativeIDEMessage = state, message -- 3096
end) -- 3095
local _anon_func_17 = function() -- 3099
	local _val_0 = App.platform -- 3099
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3099
end -- 3099
HttpServer:post("/ide", function(req) -- 3098
	if not (_anon_func_17()) then -- 3099
		return { -- 3099
			success = false, -- 3099
			message = "Native IDE is unavailable" -- 3099
		} -- 3099
	end -- 3099
	if not App.webIDEEnabled then -- 3100
		return { -- 3100
			success = false, -- 3100
			message = "Embedded Web IDE is disabled" -- 3100
		} -- 3100
	end -- 3100
	do -- 3101
		local _type_0 = type(req) -- 3101
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3101
		if _tab_0 then -- 3101
			local action -- 3101
			do -- 3101
				local _obj_0 = req.body -- 3101
				local _type_1 = type(_obj_0) -- 3101
				if "table" == _type_1 or "userdata" == _type_1 then -- 3101
					action = _obj_0.action -- 3101
				end -- 3101
			end -- 3101
			if action ~= nil then -- 3101
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3102
					emit("AppWebView", "/ide/" .. action, true) -- 3103
					return { -- 3104
						success = true -- 3104
					} -- 3104
				end -- 3102
			end -- 3101
		end -- 3101
	end -- 3101
	return { -- 3098
		success = false, -- 3098
		message = "invalid IDE action" -- 3098
	} -- 3098
end) -- 3098
local _anon_func_18 = function() -- 3120
	local _val_0 = App.platform -- 3120
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3120
end -- 3120
local getServerStatus -- 3106
getServerStatus = function() -- 3106
	local Entry = require("Script.Dev.Entry") -- 3107
	local running = Entry.getCurrentEntryStatus() -- 3108
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3109
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3110
	return { -- 3112
		success = true, -- 3112
		platform = App.platform, -- 3113
		locale = App.locale, -- 3114
		version = App.version, -- 3115
		url = "http://localhost:8866", -- 3116
		wsConnectionCount = wsConnectionCount, -- 3117
		webIDEConnected = wsConnectionCount > 0, -- 3118
		nativeIDE = { -- 3120
			supported = _anon_func_18(), -- 3120
			enabled = App.webIDEEnabled, -- 3121
			state = nativeIDEState, -- 3122
			message = nativeIDEMessage -- 3123
		}, -- 3119
		typescriptCompiler = { -- 3125
			webIDEReady = webIDECompilerReady, -- 3125
			webIDEGeneration = webIDEConnectionGeneration, -- 3126
			embeddedSupported = supportsCompilerWebView(), -- 3127
			embeddedRequested = compilerRequested, -- 3128
			embeddedReady = compilerReady, -- 3129
			users = compilerUsers, -- 3130
			queuedJobs = #compilerJobs, -- 3131
			failure = compilerFailure -- 3132
		}, -- 3124
		assetPath = Content.assetPath, -- 3133
		writablePath = Content.writablePath, -- 3134
		appPath = Content.appPath, -- 3135
		waTemplateReady = waTemplateReady, -- 3136
		running = running -- 3137
	} -- 3111
end -- 3106
HttpServer:post("/status", function() -- 3140
	return getServerStatus() -- 3141
end) -- 3140
HttpServer:postSchedule("/doctor/fix", function(req) -- 3143
	do -- 3144
		local _type_0 = type(req) -- 3144
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3144
		if _tab_0 then -- 3144
			local openWebIDE -- 3144
			do -- 3144
				local _obj_0 = req.body -- 3144
				local _type_1 = type(_obj_0) -- 3144
				if "table" == _type_1 or "userdata" == _type_1 then -- 3144
					openWebIDE = _obj_0.openWebIDE -- 3144
				end -- 3144
			end -- 3144
			if openWebIDE ~= nil then -- 3144
				if not openWebIDE then -- 3145
					return { -- 3146
						success = false, -- 3146
						message = "nothing to fix" -- 3146
					} -- 3146
				end -- 3145
				local status = getServerStatus() -- 3147
				if status.webIDEConnected then -- 3148
					return { -- 3149
						success = true, -- 3149
						fixed = false, -- 3149
						message = "Web IDE already connected.", -- 3149
						status = status -- 3149
					} -- 3149
				end -- 3148
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3150
				if waitSeconds > 0 then -- 3151
					local deadline = os.time() + waitSeconds -- 3152
					repeat -- 3153
						sleep(0.2) -- 3154
						status = getServerStatus() -- 3155
						if status.webIDEConnected then -- 3156
							return { -- 3157
								success = true, -- 3157
								fixed = false, -- 3157
								reconnected = true, -- 3157
								message = "Web IDE reconnected.", -- 3157
								status = status -- 3157
							} -- 3157
						end -- 3156
					until os.time() >= deadline -- 3153
				end -- 3151
				if not isDesktopPlatform() then -- 3159
					return { -- 3160
						success = false, -- 3160
						message = "opening Web IDE is only supported on desktop platforms", -- 3160
						status = status -- 3160
					} -- 3160
				end -- 3159
				local url = "http://localhost:8866" -- 3161
				App:openURL(url) -- 3162
				status.openedURL = url -- 3163
				return { -- 3164
					success = true, -- 3164
					fixed = true, -- 3164
					message = "Opened Web IDE in the local browser.", -- 3164
					url = url, -- 3164
					status = status -- 3164
				} -- 3164
			end -- 3144
		end -- 3144
	end -- 3144
	return { -- 3143
		success = false, -- 3143
		message = "invalid call" -- 3143
	} -- 3143
end) -- 3143
local status = { } -- 3166
_module_0 = status -- 3167
status.transpileTSFile = transpileTSFile -- 3169
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3170
HttpServer:post("/build/plan", function(req) -- 3172
	do -- 3173
		local _type_0 = type(req) -- 3173
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3173
		if _tab_0 then -- 3173
			local path -- 3173
			do -- 3173
				local _obj_0 = req.body -- 3173
				local _type_1 = type(_obj_0) -- 3173
				if "table" == _type_1 or "userdata" == _type_1 then -- 3173
					path = _obj_0.path -- 3173
				end -- 3173
			end -- 3173
			if path ~= nil then -- 3173
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3174
					return invalidArguments -- 3174
				end -- 3174
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3175
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3176
				do -- 3177
					local _exp_0 = req.body.mode -- 3177
					if "editor" == _exp_0 then -- 3178
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3179
							return invalidArguments -- 3179
						end -- 3179
						return { -- 3180
							success = true, -- 3180
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels) -- 3180
						} -- 3180
					elseif "cli" == _exp_0 then -- 3181
						return { -- 3182
							success = true, -- 3182
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3182
								"!**/API/**", -- 3182
								"!**/build/**", -- 3182
								"!**/dist/**", -- 3182
								"!**/target/**", -- 3182
								"!**/vendor/**" -- 3182
							}) -- 3182
						} -- 3182
					end -- 3177
				end -- 3177
				return { -- 3183
					success = true, -- 3183
					units = BuildPlan.planDirectoryBuild(path, project) -- 3183
				} -- 3183
			end -- 3173
		end -- 3173
	end -- 3173
	return invalidArguments -- 3172
end) -- 3172
HttpServer:postSchedule("/godot/project", function(req) -- 3186
	do -- 3187
		local _type_0 = type(req) -- 3187
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3187
		if _tab_0 then -- 3187
			local path -- 3187
			do -- 3187
				local _obj_0 = req.body -- 3187
				local _type_1 = type(_obj_0) -- 3187
				if "table" == _type_1 or "userdata" == _type_1 then -- 3187
					path = _obj_0.path -- 3187
				end -- 3187
			end -- 3187
			if path ~= nil then -- 3187
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3188
					return invalidArguments -- 3188
				end -- 3188
				local releaseAgent = AgentHost.acquire() -- 3189
				local _ <close> = setmetatable({ }, { -- 3190
					__close = function() -- 3190
						return releaseAgent() -- 3190
					end -- 3190
				}) -- 3190
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3191
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3192
				if not project then -- 3193
					return { -- 3193
						success = true, -- 3193
						found = false -- 3193
					} -- 3193
				end -- 3193
				if not (req.body.build == true) then -- 3194
					return { -- 3194
						success = true, -- 3194
						found = true, -- 3194
						projectRoot = project -- 3194
					} -- 3194
				end -- 3194
				local result -- 3195
				local promise = GodotBuild.buildGodotProject(project) -- 3196
				local onFulfilled -- 3197
				onFulfilled = function(_, value) -- 3197
					result = value -- 3198
				end -- 3197
				local onRejected -- 3199
				onRejected = function(_, err) -- 3199
					result = { -- 3200
						success = false, -- 3200
						message = tostring(err) -- 3200
					} -- 3200
				end -- 3199
				promise["then"](promise, onFulfilled, onRejected) -- 3201
				wait(function() -- 3202
					return result ~= nil -- 3202
				end) -- 3202
				result.found = true -- 3203
				result.projectRoot = project -- 3204
				return result -- 3205
			end -- 3187
		end -- 3187
	end -- 3187
	return invalidArguments -- 3186
end) -- 3186
status.buildAsync = function(path, projectRoot) -- 3207
	if projectRoot == nil then -- 3207
		projectRoot = nil -- 3207
	end -- 3207
	if not Content:exist(path) then -- 3208
		return { -- 3209
			success = false, -- 3209
			file = path, -- 3209
			message = "file not existed" -- 3209
		} -- 3209
	end -- 3208
	do -- 3210
		local _exp_0 = Path:getExt(path) -- 3210
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3210
			if '' == Path:getExt(Path:getName(path)) then -- 3211
				local content = Content:loadAsync(path) -- 3212
				if content then -- 3212
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3213
					if resultCodes then -- 3214
						return { -- 3215
							success = true, -- 3215
							file = path -- 3215
						} -- 3215
					else -- 3217
						return { -- 3217
							success = false, -- 3217
							file = path, -- 3217
							message = err -- 3217
						} -- 3217
					end -- 3214
				end -- 3212
			end -- 3211
		elseif "lua" == _exp_0 then -- 3218
			local content = Content:loadAsync(path) -- 3219
			if content then -- 3219
				do -- 3220
					local isTIC80 = CheckTIC80Code(content) -- 3220
					if isTIC80 then -- 3220
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3221
					end -- 3220
				end -- 3220
				local success, info -- 3222
				do -- 3222
					local _obj_0 = luaCheck(path, content) -- 3222
					success, info = _obj_0.success, _obj_0.info -- 3222
				end -- 3222
				if success then -- 3223
					return { -- 3224
						success = true, -- 3224
						file = path -- 3224
					} -- 3224
				elseif info and #info > 0 then -- 3225
					local messages = { } -- 3226
					for _index_0 = 1, #info do -- 3227
						local _des_0 = info[_index_0] -- 3227
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3227
						local lineText = "" -- 3228
						if line then -- 3229
							local currentLine = 1 -- 3230
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3231
								if currentLine == line then -- 3232
									lineText = text -- 3233
									break -- 3234
								end -- 3232
								currentLine = currentLine + 1 -- 3235
							end -- 3231
						end -- 3229
						if line then -- 3236
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3237
						else -- 3239
							messages[#messages + 1] = message -- 3239
						end -- 3236
					end -- 3227
					return { -- 3240
						success = false, -- 3240
						file = path, -- 3240
						message = table.concat(messages, "\n") -- 3240
					} -- 3240
				else -- 3242
					return { -- 3242
						success = false, -- 3242
						file = path, -- 3242
						message = "lua check failed" -- 3242
					} -- 3242
				end -- 3223
			end -- 3219
		elseif "yarn" == _exp_0 then -- 3243
			local content = Content:loadAsync(path) -- 3244
			if content then -- 3244
				local res, _, err = yarncompile(content, true) -- 3245
				if res then -- 3245
					return { -- 3246
						success = true, -- 3246
						file = path -- 3246
					} -- 3246
				else -- 3248
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3248
					local lineText = "" -- 3249
					if line then -- 3250
						local currentLine = 1 -- 3251
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3252
							if currentLine == line then -- 3253
								lineText = text -- 3254
								break -- 3255
							end -- 3253
							currentLine = currentLine + 1 -- 3256
						end -- 3252
					end -- 3250
					if node ~= "" then -- 3257
						node = "node: " .. tostring(node) .. ", " -- 3258
					else -- 3259
						node = "" -- 3259
					end -- 3257
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3260
					return { -- 3261
						success = false, -- 3261
						file = path, -- 3261
						message = message -- 3261
					} -- 3261
				end -- 3245
			end -- 3244
		end -- 3210
	end -- 3210
	return { -- 3262
		success = false, -- 3262
		file = path, -- 3262
		message = "invalid file to build" -- 3262
	} -- 3262
end -- 3207
HttpServer:postSchedule("/git/commit-files", function(req) -- 3264
	do -- 3265
		local _type_0 = type(req) -- 3265
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3265
		if _tab_0 then -- 3265
			local body = req.body -- 3265
			if body ~= nil then -- 3265
				local repoPath, commit = body.repoPath, body.commit -- 3266
				if gitInvalidRepoPath(repoPath) then -- 3267
					return { -- 3267
						success = false, -- 3267
						message = "invalid repoPath" -- 3267
					} -- 3267
				end -- 3267
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3268
					return { -- 3268
						success = false, -- 3268
						message = "invalid commit" -- 3268
					} -- 3268
				end -- 3268
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3269
				if not res.success then -- 3270
					return res -- 3270
				end -- 3270
				return { -- 3271
					success = true, -- 3271
					status = res.status, -- 3271
					data = res.status and res.status.data -- 3271
				} -- 3271
			end -- 3265
		end -- 3265
	end -- 3265
	return invalidArguments -- 3264
end) -- 3264
Director.systemScheduler:schedule(once(function() -- 3275
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3276
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3277
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3278
		local storedAsset -- 3281
		storedAsset = function(file) -- 3281
			if Content:exist(file) then -- 3282
				return Content:load(file) -- 3283
			elseif Content:exist(file .. ".gz") then -- 3284
				return Content:load(file .. ".gz") -- 3285
			else -- 3286
				return "" -- 3286
			end -- 3282
		end -- 3281
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3287
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3288
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3289
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3290
		local readyContent = table.concat({ -- 3292
			App.version, -- 3292
			storedAsset(doraWeb), -- 3293
			storedAsset(heavyAssets), -- 3294
			storedAsset(runtimeIndex), -- 3295
			storedAsset(compilerIndex), -- 3296
			storedAsset(manifest) -- 3297
		}, "\n") -- 3291
		local needReload -- 3299
		if Content:exist(doraReady) then -- 3299
			needReload = readyContent ~= Content:load(doraReady) -- 3300
		else -- 3301
			needReload = true -- 3301
		end -- 3299
		if needReload then -- 3302
			Content:remove(Path(Content.appPath, ".www")) -- 3303
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3304
			Content:save(doraReady, readyContent) -- 3308
			print("Dora Dora is ready!") -- 3309
		end -- 3302
	end -- 3278
	if App.platform == "Emscripten" then -- 3310
		status.url = nil -- 3311
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3312
	end -- 3310
	HttpServer:clearStaticCacheControls() -- 3313
	HttpServer:setStaticCacheControl("no-cache") -- 3314
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3315
	if HttpServer:start(8866) then -- 3319
		local localIP = HttpServer.localIP -- 3320
		if localIP == "" then -- 3321
			localIP = "localhost" -- 3321
		end -- 3321
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3322
		return HttpServer:startWS(8868) -- 3323
	else -- 3325
		status.url = nil -- 3325
		return print("8866 Port not available!") -- 3326
	end -- 3319
end)) -- 3275
nativeExportFormats = function(root, cli) -- 3328
	if App.platform == "Web" then -- 3329
		return nil -- 3329
	end -- 3329
	root = Path(root, "") -- 3330
	local relative = relativeToRoot(root, Content.writablePath) -- 3331
	if relative == "" then -- 3332
		return nil -- 3333
	end -- 3332
	if relative then -- 3334
		for part in relative:gmatch("[^/\\]+") do -- 3336
			if part:sub(1, 1) == "." then -- 3337
				return nil -- 3337
			end -- 3337
		end -- 3336
	elseif not cli then -- 3338
		return nil -- 3339
	end -- 3334
	return { -- 3340
		"windows", -- 3340
		"android" -- 3340
	} -- 3340
end -- 3328
nativeExportInfo = function(projectRoot) -- 3342
	local formats = nativeExportFormats(projectRoot) -- 3343
	local legacy -- 3344
	if formats then -- 3344
		local _exp_0 = App.platform -- 3345
		if "Windows" == _exp_0 then -- 3346
			legacy = "windows" -- 3346
		elseif "Android" == _exp_0 then -- 3347
			legacy = "android" -- 3347
		end -- 3345
	end -- 3344
	return { -- 3348
		success = true, -- 3348
		found = true, -- 3348
		projectRoot = projectRoot, -- 3348
		title = Path:getFilename(projectRoot), -- 3348
		nativeExports = formats, -- 3348
		nativeExport = legacy, -- 3348
		androidExportOnDevice = App.platform == "Android" -- 3348
	} -- 3348
end -- 3342
local nativeExporting = false -- 3351
local exportTemplateJobs = { } -- 3352
local _anon_func_19 = function(format, formats) -- 3359
	for _index_0 = 1, #formats do -- 3359
		if formats[_index_0] == format then -- 3359
			return true -- 3359
		end -- 3359
	end -- 3359
	return false -- 3359
end -- 3359
local _anon_func_20 = function() -- 3361
	local _val_0 = App.platform -- 3361
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3361
end -- 3361
local _anon_func_21 = function(file) -- 3371
	local _val_0 = Path:getExt(file) -- 3371
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3371
end -- 3371
local exportGame -- 3354
exportGame = function(req, signing, job) -- 3354
	do -- 3355
		local _type_0 = type(req) -- 3355
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3355
		if _tab_0 then -- 3355
			local path -- 3355
			do -- 3355
				local _obj_0 = req.body -- 3355
				local _type_1 = type(_obj_0) -- 3355
				if "table" == _type_1 or "userdata" == _type_1 then -- 3355
					path = _obj_0.path -- 3355
				end -- 3355
			end -- 3355
			local format -- 3355
			do -- 3355
				local _obj_0 = req.body -- 3355
				local _type_1 = type(_obj_0) -- 3355
				if "table" == _type_1 or "userdata" == _type_1 then -- 3355
					format = _obj_0.format -- 3355
				end -- 3355
			end -- 3355
			if path ~= nil and format ~= nil then -- 3355
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3356
					return invalidArguments -- 3356
				end -- 3356
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3357
				local web -- 3358
				web = ("html" == format or "http" == format) -- 3358
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3359
					return invalidArguments -- 3359
				end -- 3359
				if signing then -- 3360
					if not (format == "android" and _anon_func_20()) then -- 3361
						return invalidArguments -- 3361
					end -- 3361
					local android = req.body.android -- 3362
					if not (type(android) == "table" and type(android.game) == "table") then -- 3363
						return invalidArguments -- 3363
					end -- 3363
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3364
						return invalidArguments -- 3364
					end -- 3364
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3365
						return invalidArguments -- 3365
					end -- 3365
				elseif format == "android" and App.platform ~= "Android" then -- 3366
					return { -- 3367
						success = false, -- 3367
						message = "Use the local APK signing endpoint" -- 3367
					} -- 3367
				end -- 3360
				local zh = App.locale:match("^zh") -- 3368
				local entry -- 3369
				local _list_0 = Content:getFiles(path) -- 3370
				for _index_0 = 1, #_list_0 do -- 3370
					local file = _list_0[_index_0] -- 3370
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3371
						entry = Path(path, Path:replaceExt(file, "")) -- 3372
						break -- 3373
					end -- 3371
				end -- 3370
				if not entry then -- 3374
					return { -- 3375
						success = false, -- 3375
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3375
					} -- 3375
				end -- 3374
				local template -- 3376
				if job then -- 3377
					template = { -- 3379
						chooseSource = function(target, message) -- 3379
							job.target = target -- 3380
							job.attempt = (job.attempt or 0) + 1 -- 3381
							job.message = message -- 3382
							job.source = nil -- 3383
							job.progress = 0 -- 3384
							local expires = App.runningTime + 180 -- 3385
							wait(function() -- 3386
								return job.source or job.canceled or App.runningTime >= expires -- 3386
							end) -- 3386
							if not (job.source or job.canceled) then -- 3387
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3388
							end -- 3387
							return job.source -- 3389
						end, -- 3379
						onProgress = function(status) -- 3390
							job.progress = status.progress -- 3391
							if status.progress >= 1 then -- 3392
								job.target = nil -- 3392
							end -- 3392
						end -- 3390
					} -- 3378
				end -- 3377
				local title = Path:getFilename(path) -- 3394
				local exporter = require("Script.Dev.NativeGameExport") -- 3395
				if format == "android" and not signing then -- 3396
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3397
					if ok then -- 3398
						return { -- 3398
							success = true -- 3398
						} -- 3398
					end -- 3398
					return { -- 3399
						success = false, -- 3399
						canceled = job and job.canceled, -- 3399
						message = tostring(result) -- 3399
					} -- 3399
				end -- 3396
				local newId = require("dora.new_game_id") -- 3400
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3401
				if not Content:mkdir(destination) then -- 3402
					return { -- 3403
						success = false, -- 3403
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3403
					} -- 3403
				end -- 3402
				local ok, result = pcall(function() -- 3404
					if format == "windows" then -- 3405
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3406
						return { -- 3407
							success = true, -- 3407
							archive = archive -- 3407
						} -- 3407
					end -- 3405
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3408
					return { -- 3409
						success = true, -- 3409
						archive = archive, -- 3409
						signingKey = signingKey -- 3409
					} -- 3409
				end) -- 3404
				if ok then -- 3410
					return result -- 3410
				end -- 3410
				Content:remove(destination) -- 3411
				return { -- 3412
					success = false, -- 3412
					canceled = job and job.canceled, -- 3412
					message = tostring(result) -- 3412
				} -- 3412
			end -- 3355
		end -- 3355
	end -- 3355
	return invalidArguments -- 3413
end -- 3354
local releaseExportJob -- 3415
releaseExportJob = function(job, removeArchive) -- 3415
	exportTemplateJobs[job.id] = nil -- 3416
	if removeArchive and job.result.archive then -- 3417
		Content:remove(Path:getPath(job.result.archive)) -- 3418
	end -- 3417
	job.result = nil -- 3419
end -- 3415
local handleNativeExport -- 3421
handleNativeExport = function(req, signing) -- 3421
	if signing == nil then -- 3421
		signing = false -- 3421
	end -- 3421
	local body = req.body -- 3422
	if not (type(body) == "table") then -- 3423
		return invalidArguments -- 3423
	end -- 3423
	local id = body.templateJob -- 3424
	if id ~= nil then -- 3425
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3426
			return invalidArguments -- 3426
		end -- 3426
	end -- 3425
	do -- 3427
		local action = body.templateAction -- 3427
		if action then -- 3427
			local job = exportTemplateJobs[id] -- 3428
			if not (job and job.signing == signing) then -- 3429
				return invalidArguments -- 3429
			end -- 3429
			if action == "status" then -- 3430
				local result = job.result -- 3431
				if result then -- 3431
					if body.retainResult == true then -- 3432
						if not job.read then -- 3434
							job.read = true -- 3435
							job.expires = App.runningTime + 21 * 60 -- 3436
						end -- 3434
					else -- 3438
						releaseExportJob(job, false) -- 3439
					end -- 3432
					return { -- 3440
						success = true, -- 3440
						result = result, -- 3440
						retained = body.retainResult == true -- 3440
					} -- 3440
				end -- 3431
			elseif action == "finish" then -- 3441
				if not (job.result and job.read) then -- 3442
					return invalidArguments -- 3442
				end -- 3442
				releaseExportJob(job, true) -- 3443
				return { -- 3444
					success = true -- 3444
				} -- 3444
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3445
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3446
					return invalidArguments -- 3446
				end -- 3446
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3447
					return invalidArguments -- 3447
				end -- 3447
				if action == "cancel" then -- 3448
					job.canceled = true -- 3449
				else -- 3451
					job.source = action -- 3451
					job.message = nil -- 3452
				end -- 3448
			else -- 3454
				return invalidArguments -- 3454
			end -- 3430
			return { -- 3455
				success = true, -- 3455
				target = job.target, -- 3455
				source = job.source, -- 3455
				progress = job.progress, -- 3455
				canceled = job.canceled, -- 3455
				attempt = job.attempt, -- 3455
				message = job.message -- 3455
			} -- 3455
		end -- 3427
	end -- 3427
	do -- 3456
		local existing = exportTemplateJobs[id] -- 3456
		if existing then -- 3456
			if not (existing.signing == signing) then -- 3457
				return invalidArguments -- 3457
			end -- 3457
			return { -- 3458
				success = true, -- 3458
				pending = true -- 3458
			} -- 3458
		end -- 3456
	end -- 3456
	if nativeExporting then -- 3459
		local zh = App.locale:match("^zh") -- 3460
		return { -- 3461
			success = false, -- 3461
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3461
		} -- 3461
	end -- 3459
	nativeExporting = true -- 3462
	if not id then -- 3463
		local _ <close> = setmetatable({ }, { -- 3464
			__close = function() -- 3464
				nativeExporting = false -- 3464
			end -- 3464
		}) -- 3464
		return exportGame(req, signing) -- 3465
	end -- 3463
	local job = { -- 3466
		id = id, -- 3466
		signing = signing -- 3466
	} -- 3466
	exportTemplateJobs[id] = job -- 3467
	Director.systemScheduler:schedule(once(function() -- 3470
		local ok, result = pcall(exportGame, req, signing, job) -- 3471
		req = nil -- 3472
		job.result = ok and result or { -- 3473
			success = false, -- 3473
			message = tostring(result) -- 3473
		} -- 3473
		result = nil -- 3474
		nativeExporting = false -- 3475
		job.expires = App.runningTime + 120 -- 3476
		while exportTemplateJobs[id] == job do -- 3477
			local remaining = job.expires - App.runningTime -- 3478
			if remaining <= 0 then -- 3479
				releaseExportJob(job, true) -- 3480
				break -- 3481
			end -- 3479
			sleep(remaining) -- 3482
		end -- 3477
	end)) -- 3470
	return { -- 3483
		success = true, -- 3483
		pending = true -- 3483
	} -- 3483
end -- 3421
HttpServer:postSchedule("/native-game/export", function(req) -- 3485
	return handleNativeExport(req) -- 3485
end) -- 3485
HttpServer:postSchedule("/native-game/sign", function(req) -- 3486
	return handleNativeExport(req, true) -- 3486
end) -- 3486
HttpServer:postSchedule("/video/convert", function(req) -- 3488
	local VideoImport = require("Script.Dev.VideoImport") -- 3489
	return VideoImport.convert(type(req.body) == "table" and req.body.path or nil) -- 3490
end) -- 3488
return _module_0 -- 1
