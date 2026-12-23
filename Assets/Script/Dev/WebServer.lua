-- [yue]: C:/Users/10235/.codex/worktrees/web-ide-v2/Dora-SSR/Assets/Script/Dev/WebServer.yue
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
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 974
					goto _continue_0 -- 974
				end -- 974
				if item[1] ~= "global" and not item[5]:match("unused") then -- 975
					for _index_1 = 1, #disabledCheckForLua do -- 976
						local check = disabledCheckForLua[_index_1] -- 976
						if item[5]:match(check) then -- 977
							useCheck = false -- 978
						end -- 977
					end -- 976
				end -- 975
				if not useCheck then -- 979
					goto _continue_0 -- 979
				end -- 979
				do -- 980
					local _exp_0 = item[1] -- 980
					if "global" == _exp_0 then -- 981
						item[1] = "syntax" -- 982
					elseif "type" == _exp_0 then -- 983
						item[1] = "warning" -- 984
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 985
						goto _continue_0 -- 986
					end -- 980
				end -- 980
				_accum_0[_len_0] = item -- 987
				_len_0 = _len_0 + 1 -- 971
				::_continue_0:: -- 971
			end -- 970
			info = _accum_0 -- 970
		end -- 970
		local hasHardError = false -- 992
		for _index_0 = 1, #info do -- 993
			local item = info[_index_0] -- 993
			if item[1] ~= "warning" then -- 994
				hasHardError = true -- 995
				break -- 996
			end -- 994
		end -- 993
		if not hasHardError then -- 997
			info = nil -- 998
			success = true -- 999
		end -- 997
	end -- 969
	return { -- 1000
		success = success, -- 1000
		info = info -- 1000
	} -- 1000
end -- 963
local luaCheckWithLineInfo -- 1002
luaCheckWithLineInfo = function(file, luaCodes) -- 1002
	local res = luaCheck(file, luaCodes) -- 1003
	local info = { } -- 1004
	if not res.success then -- 1005
		local current = 1 -- 1006
		local lastLine = 1 -- 1007
		local lineMap = { } -- 1008
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1009
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1010
			if num then -- 1011
				lastLine = tonumber(num) -- 1012
			end -- 1011
			lineMap[current] = lastLine -- 1013
			current = current + 1 -- 1014
		end -- 1009
		local _list_0 = res.info -- 1015
		for _index_0 = 1, #_list_0 do -- 1015
			local item = _list_0[_index_0] -- 1015
			item[3] = lineMap[item[3]] or 0 -- 1016
			item[4] = 0 -- 1017
			info[#info + 1] = item -- 1018
		end -- 1015
		return false, info -- 1019
	end -- 1005
	return true, info -- 1020
end -- 1002
local getCompiledYueLine -- 1022
getCompiledYueLine = function(content, line, row, file, lax) -- 1022
	local luaCodes = yueCheck(file, content, lax) -- 1023
	if not luaCodes then -- 1024
		return nil -- 1024
	end -- 1024
	local current = 1 -- 1025
	local lastLine = 1 -- 1026
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1027
	local targetRow = nil -- 1028
	local lineMap = { } -- 1029
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1030
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1031
		if num then -- 1032
			lastLine = tonumber(num) -- 1032
		end -- 1032
		lineMap[current] = lastLine -- 1033
		if row <= lastLine and not targetRow then -- 1034
			targetRow = current -- 1035
			break -- 1036
		end -- 1034
		current = current + 1 -- 1037
	end -- 1030
	targetRow = current -- 1038
	if targetLine and targetRow then -- 1039
		return luaCodes, targetLine, targetRow, lineMap -- 1040
	else -- 1042
		return nil -- 1042
	end -- 1039
end -- 1022
local godotCheckAsync -- 1044
godotCheckAsync = function(file, content, coalesce) -- 1044
	if coalesce == nil then -- 1044
		coalesce = true -- 1044
	end -- 1044
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1045
		return { -- 1045
			success = false, -- 1045
			info = { -- 1045
				{ -- 1045
					"syntax", -- 1045
					tostring(file), -- 1045
					1, -- 1045
					0, -- 1045
					"Invalid Godot check request" -- 1045
				} -- 1045
			} -- 1045
		} -- 1045
	end -- 1045
	local releaseAgent = AgentHost.acquire() -- 1046
	local _ <close> = setmetatable({ }, { -- 1047
		__close = function() -- 1047
			return releaseAgent() -- 1047
		end -- 1047
	}) -- 1047
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1048
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1049
	if not project then -- 1050
		return { -- 1050
			success = false, -- 1050
			info = { -- 1050
				{ -- 1050
					"syntax", -- 1050
					file, -- 1050
					1, -- 1050
					0, -- 1050
					"Godot file does not belong to a project with project.godot" -- 1050
				} -- 1050
			} -- 1050
		} -- 1050
	end -- 1050
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1051
	local result -- 1052
	local onFulfilled -- 1053
	onFulfilled = function(_, value) -- 1053
		result = value -- 1053
	end -- 1053
	local onRejected -- 1054
	onRejected = function(_, err) -- 1054
		result = { -- 1054
			success = false, -- 1054
			info = { -- 1054
				{ -- 1054
					"tool", -- 1054
					file, -- 1054
					1, -- 1054
					0, -- 1054
					tostring(err) -- 1054
				} -- 1054
			} -- 1054
		} -- 1054
	end -- 1054
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1055
	promise["then"](promise, onFulfilled, onRejected) -- 1056
	wait(function() -- 1057
		return result ~= nil -- 1057
	end) -- 1057
	return result -- 1058
end -- 1044
HttpServer:postSchedule("/check", function(req) -- 1060
	do -- 1061
		local _type_0 = type(req) -- 1061
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1061
		if _tab_0 then -- 1061
			local file -- 1061
			do -- 1061
				local _obj_0 = req.body -- 1061
				local _type_1 = type(_obj_0) -- 1061
				if "table" == _type_1 or "userdata" == _type_1 then -- 1061
					file = _obj_0.file -- 1061
				end -- 1061
			end -- 1061
			local content -- 1061
			do -- 1061
				local _obj_0 = req.body -- 1061
				local _type_1 = type(_obj_0) -- 1061
				if "table" == _type_1 or "userdata" == _type_1 then -- 1061
					content = _obj_0.content -- 1061
				end -- 1061
			end -- 1061
			if file ~= nil and content ~= nil then -- 1061
				local ext = Path:getExt(file) -- 1062
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1063
					return godotCheckAsync(file, content) -- 1064
				elseif "tl" == ext then -- 1065
					local searchPath = getSearchPath(file) -- 1066
					do -- 1067
						local isTIC80 = CheckTIC80Code(content) -- 1067
						if isTIC80 then -- 1067
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1068
						end -- 1067
					end -- 1067
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1069
					return { -- 1070
						success = success, -- 1070
						info = info -- 1070
					} -- 1070
				elseif "lua" == ext then -- 1071
					do -- 1072
						local isTIC80 = CheckTIC80Code(content) -- 1072
						if isTIC80 then -- 1072
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1073
						end -- 1072
					end -- 1072
					return luaCheck(file, content) -- 1074
				elseif "yue" == ext then -- 1075
					local luaCodes, info = yueCheck(file, content, false) -- 1076
					local success = luaCodes ~= nil -- 1077
					if luaCodes then -- 1078
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1079
						do -- 1080
							local _tab_1 = { } -- 1080
							local _idx_0 = #_tab_1 + 1 -- 1080
							for _index_0 = 1, #info do -- 1080
								local _value_0 = info[_index_0] -- 1080
								_tab_1[_idx_0] = _value_0 -- 1080
								_idx_0 = _idx_0 + 1 -- 1080
							end -- 1080
							local _idx_1 = #_tab_1 + 1 -- 1080
							for _index_0 = 1, #luaInfo do -- 1080
								local _value_0 = luaInfo[_index_0] -- 1080
								_tab_1[_idx_1] = _value_0 -- 1080
								_idx_1 = _idx_1 + 1 -- 1080
							end -- 1080
							info = _tab_1 -- 1080
						end -- 1080
						success = success and luaSuccess -- 1081
					end -- 1078
					if #info > 0 then -- 1082
						return { -- 1083
							success = success, -- 1083
							info = info -- 1083
						} -- 1083
					else -- 1085
						return { -- 1085
							success = success -- 1085
						} -- 1085
					end -- 1082
				elseif "xml" == ext then -- 1086
					local success, result = xml.check(content) -- 1087
					if success then -- 1088
						local info -- 1089
						success, info = luaCheckWithLineInfo(file, result) -- 1089
						if #info > 0 then -- 1090
							return { -- 1091
								success = success, -- 1091
								info = info -- 1091
							} -- 1091
						else -- 1093
							return { -- 1093
								success = success -- 1093
							} -- 1093
						end -- 1090
					else -- 1095
						local info -- 1095
						do -- 1095
							local _accum_0 = { } -- 1095
							local _len_0 = 1 -- 1095
							for _index_0 = 1, #result do -- 1095
								local _des_0 = result[_index_0] -- 1095
								local row, err = _des_0[1], _des_0[2] -- 1095
								_accum_0[_len_0] = { -- 1096
									"syntax", -- 1096
									file, -- 1096
									row, -- 1096
									0, -- 1096
									err -- 1096
								} -- 1096
								_len_0 = _len_0 + 1 -- 1096
							end -- 1095
							info = _accum_0 -- 1095
						end -- 1095
						return { -- 1097
							success = false, -- 1097
							info = info -- 1097
						} -- 1097
					end -- 1088
				end -- 1063
			end -- 1061
		end -- 1061
	end -- 1061
	return { -- 1060
		success = true -- 1060
	} -- 1060
end) -- 1060
HttpServer:post("/body/parse", function(req) -- 1099
	do -- 1100
		local _type_0 = type(req) -- 1100
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1100
		if _tab_0 then -- 1100
			local file -- 1100
			do -- 1100
				local _obj_0 = req.body -- 1100
				local _type_1 = type(_obj_0) -- 1100
				if "table" == _type_1 or "userdata" == _type_1 then -- 1100
					file = _obj_0.file -- 1100
				end -- 1100
			end -- 1100
			local content -- 1100
			do -- 1100
				local _obj_0 = req.body -- 1100
				local _type_1 = type(_obj_0) -- 1100
				if "table" == _type_1 or "userdata" == _type_1 then -- 1100
					content = _obj_0.content -- 1100
				end -- 1100
			end -- 1100
			if file ~= nil and content ~= nil then -- 1100
				if not (file:sub(-6) == ".b.lua") then -- 1101
					return { -- 1102
						success = false, -- 1102
						phase = "request", -- 1102
						message = "only .b.lua files can be converted" -- 1102
					} -- 1102
				end -- 1101
				local loader, err = load("_ENV = {}\n" .. content) -- 1103
				if not loader then -- 1104
					return { -- 1105
						success = false, -- 1105
						phase = "parse", -- 1105
						message = tostring(err) -- 1105
					} -- 1105
				end -- 1104
				local ok, data = pcall(loader) -- 1106
				if not ok then -- 1107
					return { -- 1108
						success = false, -- 1108
						phase = "execute", -- 1108
						message = tostring(data) -- 1108
					} -- 1108
				end -- 1107
				if not ("table" == type(data) and data[1] == "Array") then -- 1109
					return { -- 1110
						success = false, -- 1110
						phase = "validate", -- 1110
						message = "body lua root must be {\"Array\", ...}" -- 1110
					} -- 1110
				end -- 1109
				local text, jsonErr = json.encode(data, false, true) -- 1111
				if not text then -- 1112
					return { -- 1113
						success = false, -- 1113
						phase = "encode", -- 1113
						message = tostring(jsonErr) -- 1113
					} -- 1113
				end -- 1112
				return { -- 1114
					success = true, -- 1114
					json = text -- 1114
				} -- 1114
			end -- 1100
		end -- 1100
	end -- 1100
	return { -- 1099
		success = false, -- 1099
		phase = "request", -- 1099
		message = "invalid request" -- 1099
	} -- 1099
end) -- 1099
local updateInferedDesc -- 1116
updateInferedDesc = function(infered) -- 1116
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1117
		return -- 1117
	end -- 1117
	local key, row = infered.key, infered.row -- 1118
	local codes = Content:loadAsync(key) -- 1119
	if codes then -- 1119
		local comments = { } -- 1120
		local line = 0 -- 1121
		local skipping = false -- 1122
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1123
			line = line + 1 -- 1124
			if line >= row then -- 1125
				break -- 1125
			end -- 1125
			if lineCode:match("^%s*%-%- @") then -- 1126
				skipping = true -- 1127
				goto _continue_0 -- 1128
			end -- 1126
			local result = lineCode:match("^%s*%-%- (.+)") -- 1129
			if result then -- 1129
				if not skipping then -- 1130
					comments[#comments + 1] = result -- 1130
				end -- 1130
			elseif #comments > 0 then -- 1131
				comments = { } -- 1132
				skipping = false -- 1133
			end -- 1129
			::_continue_0:: -- 1124
		end -- 1123
		infered.doc = table.concat(comments, "\n") -- 1134
	end -- 1119
end -- 1116
HttpServer:postSchedule("/infer", function(req) -- 1136
	do -- 1137
		local _type_0 = type(req) -- 1137
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1137
		if _tab_0 then -- 1137
			local lang -- 1137
			do -- 1137
				local _obj_0 = req.body -- 1137
				local _type_1 = type(_obj_0) -- 1137
				if "table" == _type_1 or "userdata" == _type_1 then -- 1137
					lang = _obj_0.lang -- 1137
				end -- 1137
			end -- 1137
			local file -- 1137
			do -- 1137
				local _obj_0 = req.body -- 1137
				local _type_1 = type(_obj_0) -- 1137
				if "table" == _type_1 or "userdata" == _type_1 then -- 1137
					file = _obj_0.file -- 1137
				end -- 1137
			end -- 1137
			local content -- 1137
			do -- 1137
				local _obj_0 = req.body -- 1137
				local _type_1 = type(_obj_0) -- 1137
				if "table" == _type_1 or "userdata" == _type_1 then -- 1137
					content = _obj_0.content -- 1137
				end -- 1137
			end -- 1137
			local line -- 1137
			do -- 1137
				local _obj_0 = req.body -- 1137
				local _type_1 = type(_obj_0) -- 1137
				if "table" == _type_1 or "userdata" == _type_1 then -- 1137
					line = _obj_0.line -- 1137
				end -- 1137
			end -- 1137
			local row -- 1137
			do -- 1137
				local _obj_0 = req.body -- 1137
				local _type_1 = type(_obj_0) -- 1137
				if "table" == _type_1 or "userdata" == _type_1 then -- 1137
					row = _obj_0.row -- 1137
				end -- 1137
			end -- 1137
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1137
				local searchPath = getSearchPath(file) -- 1138
				if "tl" == lang or "lua" == lang then -- 1139
					if CheckTIC80Code(content) then -- 1140
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1141
					end -- 1140
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1142
					if (infered ~= nil) then -- 1143
						updateInferedDesc(infered) -- 1144
						return { -- 1145
							success = true, -- 1145
							infered = infered -- 1145
						} -- 1145
					end -- 1143
				elseif "yue" == lang then -- 1146
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1147
					if not luaCodes then -- 1148
						return { -- 1148
							success = false -- 1148
						} -- 1148
					end -- 1148
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1149
					if (infered ~= nil) then -- 1150
						local col -- 1151
						file, row, col = infered.file, infered.row, infered.col -- 1151
						if file == "" and row > 0 and col > 0 then -- 1152
							infered.row = lineMap[row] or 0 -- 1153
							infered.col = 0 -- 1154
						end -- 1152
						updateInferedDesc(infered) -- 1155
						return { -- 1156
							success = true, -- 1156
							infered = infered -- 1156
						} -- 1156
					end -- 1150
				end -- 1139
			end -- 1137
		end -- 1137
	end -- 1137
	return { -- 1136
		success = false -- 1136
	} -- 1136
end) -- 1136
local _anon_func_3 = function(doc) -- 1217
	local _accum_0 = { } -- 1217
	local _len_0 = 1 -- 1217
	local _list_0 = doc.params -- 1217
	for _index_0 = 1, #_list_0 do -- 1217
		local param = _list_0[_index_0] -- 1217
		_accum_0[_len_0] = param.name -- 1217
		_len_0 = _len_0 + 1 -- 1217
	end -- 1217
	return _accum_0 -- 1217
end -- 1217
local getParamDocs -- 1158
getParamDocs = function(signatures) -- 1158
	if not (signatures and #signatures > 0) then -- 1159
		return nil -- 1159
	end -- 1159
	local docs = { } -- 1160
	do -- 1161
		local codes = Content:loadAsync(signatures[1].file) -- 1161
		if codes then -- 1161
			local comments = { } -- 1162
			local params = { } -- 1163
			local line = 0 -- 1164
			local returnType = nil -- 1165
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1166
				line = line + 1 -- 1167
				local needBreak = true -- 1168
				for i, _des_0 in ipairs(signatures) do -- 1169
					local row = _des_0.row -- 1169
					if line >= row and not (docs[i] ~= nil) then -- 1170
						if #comments > 0 or #params > 0 or returnType then -- 1171
							docs[i] = { -- 1173
								doc = table.concat(comments, "  \n"), -- 1173
								returnType = returnType -- 1174
							} -- 1172
							if #params > 0 then -- 1176
								docs[i].params = params -- 1176
							end -- 1176
						else -- 1178
							docs[i] = false -- 1178
						end -- 1171
					end -- 1170
					if not docs[i] then -- 1179
						needBreak = false -- 1179
					end -- 1179
				end -- 1169
				if needBreak then -- 1180
					break -- 1180
				end -- 1180
				local result = lineCode:match("%s*%-%- (.+)") -- 1181
				if result then -- 1181
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1182
					if not name then -- 1183
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1184
					end -- 1183
					if name then -- 1185
						local pname = name -- 1186
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1187
							pname = pname .. "?" -- 1187
						end -- 1187
						params[#params + 1] = { -- 1189
							name = tostring(pname) .. ": " .. tostring(typ), -- 1189
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1190
						} -- 1188
					else -- 1193
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1193
						if typ then -- 1193
							if returnType then -- 1194
								returnType = returnType .. ", " .. typ -- 1195
							else -- 1197
								returnType = typ -- 1197
							end -- 1194
							result = result:gsub("@return", "**return:**") -- 1198
						end -- 1193
						comments[#comments + 1] = result -- 1199
					end -- 1185
				elseif #comments > 0 then -- 1200
					comments = { } -- 1201
					params = { } -- 1202
					returnType = nil -- 1203
				end -- 1181
			end -- 1166
		end -- 1161
	end -- 1161
	local results = { } -- 1204
	for i, signature in ipairs(signatures) do -- 1205
		local item = { -- 1207
			desc = signature.desc, -- 1207
			doc = "", -- 1208
			file = signature.file, -- 1209
			row = signature.row, -- 1210
			col = signature.col -- 1211
		} -- 1206
		do -- 1213
			local doc = docs[i] -- 1213
			if doc then -- 1213
				item.doc = doc.doc -- 1214
				if doc.params then -- 1215
					item.params = doc.params -- 1216
					item.desc = "function(" .. tostring(table.concat(_anon_func_3(doc), ', ')) .. ")" -- 1217
				elseif doc.returnType then -- 1218
					item.desc = "function()" -- 1219
				end -- 1215
				if doc.returnType then -- 1220
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1220
				end -- 1220
			end -- 1213
		end -- 1213
		results[#results + 1] = item -- 1221
	end -- 1205
	return results -- 1222
end -- 1158
HttpServer:postSchedule("/signature", function(req) -- 1224
	do -- 1225
		local _type_0 = type(req) -- 1225
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1225
		if _tab_0 then -- 1225
			local lang -- 1225
			do -- 1225
				local _obj_0 = req.body -- 1225
				local _type_1 = type(_obj_0) -- 1225
				if "table" == _type_1 or "userdata" == _type_1 then -- 1225
					lang = _obj_0.lang -- 1225
				end -- 1225
			end -- 1225
			local file -- 1225
			do -- 1225
				local _obj_0 = req.body -- 1225
				local _type_1 = type(_obj_0) -- 1225
				if "table" == _type_1 or "userdata" == _type_1 then -- 1225
					file = _obj_0.file -- 1225
				end -- 1225
			end -- 1225
			local content -- 1225
			do -- 1225
				local _obj_0 = req.body -- 1225
				local _type_1 = type(_obj_0) -- 1225
				if "table" == _type_1 or "userdata" == _type_1 then -- 1225
					content = _obj_0.content -- 1225
				end -- 1225
			end -- 1225
			local line -- 1225
			do -- 1225
				local _obj_0 = req.body -- 1225
				local _type_1 = type(_obj_0) -- 1225
				if "table" == _type_1 or "userdata" == _type_1 then -- 1225
					line = _obj_0.line -- 1225
				end -- 1225
			end -- 1225
			local row -- 1225
			do -- 1225
				local _obj_0 = req.body -- 1225
				local _type_1 = type(_obj_0) -- 1225
				if "table" == _type_1 or "userdata" == _type_1 then -- 1225
					row = _obj_0.row -- 1225
				end -- 1225
			end -- 1225
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1225
				local searchPath = getSearchPath(file) -- 1226
				if "tl" == lang or "lua" == lang then -- 1227
					if CheckTIC80Code(content) then -- 1228
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1229
					end -- 1228
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1230
					if signatures then -- 1230
						signatures = getParamDocs(signatures) -- 1231
						if signatures then -- 1231
							return { -- 1232
								success = true, -- 1232
								signatures = signatures -- 1232
							} -- 1232
						end -- 1231
					end -- 1230
				elseif "yue" == lang then -- 1233
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1234
					if not luaCodes then -- 1235
						return { -- 1235
							success = false -- 1235
						} -- 1235
					end -- 1235
					do -- 1236
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1236
						if chainOp then -- 1236
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1237
							if withVar then -- 1237
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1238
							end -- 1237
						end -- 1236
					end -- 1236
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1239
					if signatures then -- 1239
						signatures = getParamDocs(signatures) -- 1240
						if signatures then -- 1240
							return { -- 1241
								success = true, -- 1241
								signatures = signatures -- 1241
							} -- 1241
						end -- 1240
					else -- 1242
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1242
						if signatures then -- 1242
							signatures = getParamDocs(signatures) -- 1243
							if signatures then -- 1243
								return { -- 1244
									success = true, -- 1244
									signatures = signatures -- 1244
								} -- 1244
							end -- 1243
						end -- 1242
					end -- 1239
				end -- 1227
			end -- 1225
		end -- 1225
	end -- 1225
	return { -- 1224
		success = false -- 1224
	} -- 1224
end) -- 1224
local luaKeywords = { -- 1247
	'and', -- 1247
	'break', -- 1248
	'do', -- 1249
	'else', -- 1250
	'elseif', -- 1251
	'end', -- 1252
	'false', -- 1253
	'for', -- 1254
	'function', -- 1255
	'goto', -- 1256
	'if', -- 1257
	'in', -- 1258
	'local', -- 1259
	'nil', -- 1260
	'not', -- 1261
	'or', -- 1262
	'repeat', -- 1263
	'return', -- 1264
	'then', -- 1265
	'true', -- 1266
	'until', -- 1267
	'while' -- 1268
} -- 1246
local tealKeywords = { -- 1272
	'record', -- 1272
	'as', -- 1273
	'is', -- 1274
	'type', -- 1275
	'embed', -- 1276
	'enum', -- 1277
	'global', -- 1278
	'any', -- 1279
	'boolean', -- 1280
	'integer', -- 1281
	'number', -- 1282
	'string', -- 1283
	'thread' -- 1284
} -- 1271
local yueKeywords = { -- 1288
	"and", -- 1288
	"break", -- 1289
	"do", -- 1290
	"else", -- 1291
	"elseif", -- 1292
	"false", -- 1293
	"for", -- 1294
	"goto", -- 1295
	"if", -- 1296
	"in", -- 1297
	"local", -- 1298
	"nil", -- 1299
	"not", -- 1300
	"or", -- 1301
	"repeat", -- 1302
	"return", -- 1303
	"then", -- 1304
	"true", -- 1305
	"until", -- 1306
	"while", -- 1307
	"as", -- 1308
	"class", -- 1309
	"continue", -- 1310
	"export", -- 1311
	"extends", -- 1312
	"from", -- 1313
	"global", -- 1314
	"import", -- 1315
	"macro", -- 1316
	"switch", -- 1317
	"try", -- 1318
	"unless", -- 1319
	"using", -- 1320
	"when", -- 1321
	"with" -- 1322
} -- 1287
local _anon_func_4 = function(f) -- 1358
	local _val_0 = Path:getExt(f) -- 1358
	return "ttf" == _val_0 or "otf" == _val_0 -- 1358
end -- 1358
local _anon_func_5 = function(suggestions) -- 1384
	local _tbl_0 = { } -- 1384
	for _index_0 = 1, #suggestions do -- 1384
		local item = suggestions[_index_0] -- 1384
		_tbl_0[item[1] .. item[2]] = item -- 1384
	end -- 1384
	return _tbl_0 -- 1384
end -- 1384
HttpServer:postSchedule("/complete", function(req) -- 1325
	do -- 1326
		local _type_0 = type(req) -- 1326
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1326
		if _tab_0 then -- 1326
			local lang -- 1326
			do -- 1326
				local _obj_0 = req.body -- 1326
				local _type_1 = type(_obj_0) -- 1326
				if "table" == _type_1 or "userdata" == _type_1 then -- 1326
					lang = _obj_0.lang -- 1326
				end -- 1326
			end -- 1326
			local file -- 1326
			do -- 1326
				local _obj_0 = req.body -- 1326
				local _type_1 = type(_obj_0) -- 1326
				if "table" == _type_1 or "userdata" == _type_1 then -- 1326
					file = _obj_0.file -- 1326
				end -- 1326
			end -- 1326
			local content -- 1326
			do -- 1326
				local _obj_0 = req.body -- 1326
				local _type_1 = type(_obj_0) -- 1326
				if "table" == _type_1 or "userdata" == _type_1 then -- 1326
					content = _obj_0.content -- 1326
				end -- 1326
			end -- 1326
			local line -- 1326
			do -- 1326
				local _obj_0 = req.body -- 1326
				local _type_1 = type(_obj_0) -- 1326
				if "table" == _type_1 or "userdata" == _type_1 then -- 1326
					line = _obj_0.line -- 1326
				end -- 1326
			end -- 1326
			local row -- 1326
			do -- 1326
				local _obj_0 = req.body -- 1326
				local _type_1 = type(_obj_0) -- 1326
				if "table" == _type_1 or "userdata" == _type_1 then -- 1326
					row = _obj_0.row -- 1326
				end -- 1326
			end -- 1326
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1326
				local searchPath = getSearchPath(file) -- 1327
				repeat -- 1328
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1329
					if lang == "yue" then -- 1330
						if not item then -- 1331
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1331
						end -- 1331
						if not item then -- 1332
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1332
						end -- 1332
					end -- 1330
					local searchType = nil -- 1333
					if not item then -- 1334
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1335
						if lang == "yue" then -- 1336
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1337
						end -- 1336
						if (item ~= nil) then -- 1338
							searchType = "Image" -- 1338
						end -- 1338
					end -- 1334
					if not item then -- 1339
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1340
						if lang == "yue" then -- 1341
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1342
						end -- 1341
						if (item ~= nil) then -- 1343
							searchType = "Font" -- 1343
						end -- 1343
					end -- 1339
					if not item then -- 1344
						break -- 1344
					end -- 1344
					local searchPaths = Content.searchPaths -- 1345
					local _list_0 = getSearchFolders(file) -- 1346
					for _index_0 = 1, #_list_0 do -- 1346
						local folder = _list_0[_index_0] -- 1346
						searchPaths[#searchPaths + 1] = folder -- 1347
					end -- 1346
					if searchType then -- 1348
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1348
					end -- 1348
					local tokens -- 1349
					do -- 1349
						local _accum_0 = { } -- 1349
						local _len_0 = 1 -- 1349
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1349
							_accum_0[_len_0] = mod -- 1349
							_len_0 = _len_0 + 1 -- 1349
						end -- 1349
						tokens = _accum_0 -- 1349
					end -- 1349
					local suggestions = { } -- 1350
					for _index_0 = 1, #searchPaths do -- 1351
						local path = searchPaths[_index_0] -- 1351
						local sPath = Path(path, table.unpack(tokens)) -- 1352
						if not Content:exist(sPath) then -- 1353
							goto _continue_0 -- 1353
						end -- 1353
						if searchType == "Font" then -- 1354
							local fontPath = Path(sPath, "Font") -- 1355
							if Content:exist(fontPath) then -- 1356
								local _list_1 = Content:getFiles(fontPath) -- 1357
								for _index_1 = 1, #_list_1 do -- 1357
									local f = _list_1[_index_1] -- 1357
									if _anon_func_4(f) then -- 1358
										if "." == f:sub(1, 1) then -- 1359
											goto _continue_1 -- 1359
										end -- 1359
										suggestions[#suggestions + 1] = { -- 1360
											Path:getName(f), -- 1360
											"font", -- 1360
											"field" -- 1360
										} -- 1360
									end -- 1358
									::_continue_1:: -- 1358
								end -- 1357
							end -- 1356
						end -- 1354
						local _list_1 = Content:getFiles(sPath) -- 1361
						for _index_1 = 1, #_list_1 do -- 1361
							local f = _list_1[_index_1] -- 1361
							if "Image" == searchType then -- 1362
								do -- 1363
									local _exp_0 = Path:getExt(f) -- 1363
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1363
										if "." == f:sub(1, 1) then -- 1364
											goto _continue_2 -- 1364
										end -- 1364
										suggestions[#suggestions + 1] = { -- 1365
											f, -- 1365
											"image", -- 1365
											"field" -- 1365
										} -- 1365
									end -- 1363
								end -- 1363
								goto _continue_2 -- 1366
							elseif "Font" == searchType then -- 1367
								do -- 1368
									local _exp_0 = Path:getExt(f) -- 1368
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1368
										if "." == f:sub(1, 1) then -- 1369
											goto _continue_2 -- 1369
										end -- 1369
										suggestions[#suggestions + 1] = { -- 1370
											f, -- 1370
											"font", -- 1370
											"field" -- 1370
										} -- 1370
									end -- 1368
								end -- 1368
								goto _continue_2 -- 1371
							end -- 1362
							local _exp_0 = Path:getExt(f) -- 1372
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1372
								local name = Path:getName(f) -- 1373
								if "d" == Path:getExt(name) then -- 1374
									goto _continue_2 -- 1374
								end -- 1374
								if "." == name:sub(1, 1) then -- 1375
									goto _continue_2 -- 1375
								end -- 1375
								suggestions[#suggestions + 1] = { -- 1376
									name, -- 1376
									"module", -- 1376
									"field" -- 1376
								} -- 1376
							end -- 1372
							::_continue_2:: -- 1362
						end -- 1361
						local _list_2 = Content:getDirs(sPath) -- 1377
						for _index_1 = 1, #_list_2 do -- 1377
							local dir = _list_2[_index_1] -- 1377
							if "." == dir:sub(1, 1) then -- 1378
								goto _continue_3 -- 1378
							end -- 1378
							suggestions[#suggestions + 1] = { -- 1379
								dir, -- 1379
								"folder", -- 1379
								"variable" -- 1379
							} -- 1379
							::_continue_3:: -- 1378
						end -- 1377
						::_continue_0:: -- 1352
					end -- 1351
					if item == "" and not searchType then -- 1380
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1381
						for _index_0 = 1, #_list_1 do -- 1381
							local _des_0 = _list_1[_index_0] -- 1381
							local name = _des_0[1] -- 1381
							suggestions[#suggestions + 1] = { -- 1382
								name, -- 1382
								"dora module", -- 1382
								"function" -- 1382
							} -- 1382
						end -- 1381
					end -- 1380
					if #suggestions > 0 then -- 1383
						do -- 1384
							local _accum_0 = { } -- 1384
							local _len_0 = 1 -- 1384
							for _, v in pairs(_anon_func_5(suggestions)) do -- 1384
								_accum_0[_len_0] = v -- 1384
								_len_0 = _len_0 + 1 -- 1384
							end -- 1384
							suggestions = _accum_0 -- 1384
						end -- 1384
						return { -- 1385
							success = true, -- 1385
							suggestions = suggestions -- 1385
						} -- 1385
					else -- 1387
						return { -- 1387
							success = false -- 1387
						} -- 1387
					end -- 1383
				until true -- 1328
				if "tl" == lang or "lua" == lang then -- 1389
					do -- 1390
						local isTIC80 = CheckTIC80Code(content) -- 1390
						if isTIC80 then -- 1390
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1391
						end -- 1390
					end -- 1390
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1392
					if not line:match("[%.:]$") then -- 1393
						local checkSet -- 1394
						do -- 1394
							local _tbl_0 = { } -- 1394
							for _index_0 = 1, #suggestions do -- 1394
								local _des_0 = suggestions[_index_0] -- 1394
								local name = _des_0[1] -- 1394
								_tbl_0[name] = true -- 1394
							end -- 1394
							checkSet = _tbl_0 -- 1394
						end -- 1394
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1395
						for _index_0 = 1, #_list_0 do -- 1395
							local item = _list_0[_index_0] -- 1395
							if not checkSet[item[1]] then -- 1396
								suggestions[#suggestions + 1] = item -- 1396
							end -- 1396
						end -- 1395
						for _index_0 = 1, #luaKeywords do -- 1397
							local word = luaKeywords[_index_0] -- 1397
							suggestions[#suggestions + 1] = { -- 1398
								word, -- 1398
								"keyword", -- 1398
								"keyword" -- 1398
							} -- 1398
						end -- 1397
						if lang == "tl" then -- 1399
							for _index_0 = 1, #tealKeywords do -- 1400
								local word = tealKeywords[_index_0] -- 1400
								suggestions[#suggestions + 1] = { -- 1401
									word, -- 1401
									"keyword", -- 1401
									"keyword" -- 1401
								} -- 1401
							end -- 1400
						end -- 1399
					end -- 1393
					if #suggestions > 0 then -- 1402
						return { -- 1403
							success = true, -- 1403
							suggestions = suggestions -- 1403
						} -- 1403
					end -- 1402
				elseif "yue" == lang then -- 1404
					local suggestions = { } -- 1405
					local gotGlobals = false -- 1406
					do -- 1407
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1407
						if luaCodes then -- 1407
							gotGlobals = true -- 1408
							do -- 1409
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1409
								if chainOp then -- 1409
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1410
									if not withVar then -- 1411
										return { -- 1411
											success = false -- 1411
										} -- 1411
									end -- 1411
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1412
								elseif line:match("^([%.\\])$") then -- 1413
									return { -- 1414
										success = false -- 1414
									} -- 1414
								end -- 1409
							end -- 1409
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1415
							for _index_0 = 1, #_list_0 do -- 1415
								local item = _list_0[_index_0] -- 1415
								suggestions[#suggestions + 1] = item -- 1415
							end -- 1415
							if #suggestions == 0 then -- 1416
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1417
								for _index_0 = 1, #_list_1 do -- 1417
									local item = _list_1[_index_0] -- 1417
									suggestions[#suggestions + 1] = item -- 1417
								end -- 1417
							end -- 1416
						end -- 1407
					end -- 1407
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1418
						local checkSet -- 1419
						do -- 1419
							local _tbl_0 = { } -- 1419
							for _index_0 = 1, #suggestions do -- 1419
								local _des_0 = suggestions[_index_0] -- 1419
								local name = _des_0[1] -- 1419
								_tbl_0[name] = true -- 1419
							end -- 1419
							checkSet = _tbl_0 -- 1419
						end -- 1419
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1420
						for _index_0 = 1, #_list_0 do -- 1420
							local item = _list_0[_index_0] -- 1420
							if not checkSet[item[1]] then -- 1421
								suggestions[#suggestions + 1] = item -- 1421
							end -- 1421
						end -- 1420
						if not gotGlobals then -- 1422
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1423
							for _index_0 = 1, #_list_1 do -- 1423
								local item = _list_1[_index_0] -- 1423
								if not checkSet[item[1]] then -- 1424
									suggestions[#suggestions + 1] = item -- 1424
								end -- 1424
							end -- 1423
						end -- 1422
						for _index_0 = 1, #yueKeywords do -- 1425
							local word = yueKeywords[_index_0] -- 1425
							if not checkSet[word] then -- 1426
								suggestions[#suggestions + 1] = { -- 1427
									word, -- 1427
									"keyword", -- 1427
									"keyword" -- 1427
								} -- 1427
							end -- 1426
						end -- 1425
					end -- 1418
					if #suggestions > 0 then -- 1428
						return { -- 1429
							success = true, -- 1429
							suggestions = suggestions -- 1429
						} -- 1429
					end -- 1428
				elseif "xml" == lang then -- 1430
					local items = xml.complete(content) -- 1431
					if #items > 0 then -- 1432
						local suggestions -- 1433
						do -- 1433
							local _accum_0 = { } -- 1433
							local _len_0 = 1 -- 1433
							for _index_0 = 1, #items do -- 1433
								local _des_0 = items[_index_0] -- 1433
								local label, insertText = _des_0[1], _des_0[2] -- 1433
								_accum_0[_len_0] = { -- 1434
									label, -- 1434
									insertText, -- 1434
									"field" -- 1434
								} -- 1434
								_len_0 = _len_0 + 1 -- 1434
							end -- 1433
							suggestions = _accum_0 -- 1433
						end -- 1433
						return { -- 1435
							success = true, -- 1435
							suggestions = suggestions -- 1435
						} -- 1435
					end -- 1432
				end -- 1389
			end -- 1326
		end -- 1326
	end -- 1326
	return { -- 1325
		success = false -- 1325
	} -- 1325
end) -- 1325
local getUploadFilename -- 1437
getUploadFilename = function(req, multipartFilename) -- 1437
	local filename = req.params.name -- 1438
	if not (type(filename) == "string" and filename ~= "") then -- 1439
		filename = multipartFilename -- 1439
	end -- 1439
	if not (type(filename) == "string" and filename ~= "") then -- 1440
		return -- 1440
	end -- 1440
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1443
		return -- 1443
	end -- 1443
	local parts -- 1444
	do -- 1444
		local _accum_0 = { } -- 1444
		local _len_0 = 1 -- 1444
		for part in filename:gmatch("[^/]+") do -- 1444
			_accum_0[_len_0] = part -- 1444
			_len_0 = _len_0 + 1 -- 1444
		end -- 1444
		parts = _accum_0 -- 1444
	end -- 1444
	if #parts == 0 then -- 1445
		return -- 1445
	end -- 1445
	for _index_0 = 1, #parts do -- 1446
		local part = parts[_index_0] -- 1446
		if part == "." or part == ".." or part == "" then -- 1447
			return -- 1447
		end -- 1447
	end -- 1446
	return filename -- 1448
end -- 1437
HttpServer:upload("/upload", function(req, multipartFilename) -- 1452
	do -- 1453
		local _type_0 = type(req) -- 1453
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1453
		if _tab_0 then -- 1453
			local path -- 1453
			do -- 1453
				local _obj_0 = req.params -- 1453
				local _type_1 = type(_obj_0) -- 1453
				if "table" == _type_1 or "userdata" == _type_1 then -- 1453
					path = _obj_0.path -- 1453
				end -- 1453
			end -- 1453
			if path ~= nil then -- 1453
				local filename = getUploadFilename(req, multipartFilename) -- 1454
				if filename then -- 1454
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1455
					if not Content:exist(uploadPath) then -- 1456
						Content:mkdir(uploadPath) -- 1457
					end -- 1456
					local targetPath = Path(uploadPath, filename) -- 1458
					Content:mkdir(Path:getPath(targetPath)) -- 1459
					return targetPath -- 1460
				end -- 1454
			end -- 1453
		end -- 1453
	end -- 1453
	return nil -- 1452
end, function(req, file) -- 1461
	do -- 1462
		local _type_0 = type(req) -- 1462
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1462
		if _tab_0 then -- 1462
			local path -- 1462
			do -- 1462
				local _obj_0 = req.params -- 1462
				local _type_1 = type(_obj_0) -- 1462
				if "table" == _type_1 or "userdata" == _type_1 then -- 1462
					path = _obj_0.path -- 1462
				end -- 1462
			end -- 1462
			if path ~= nil then -- 1462
				path = Path(Content.writablePath, path) -- 1463
				if Content:exist(path) then -- 1464
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1465
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1466
					Content:mkdir(Path:getPath(targetPath)) -- 1467
					if Content:move(file, targetPath) then -- 1468
						return true -- 1469
					end -- 1468
				end -- 1464
			end -- 1462
		end -- 1462
	end -- 1462
	return false -- 1461
end) -- 1450
HttpServer:post("/list", function(req) -- 1472
	do -- 1473
		local _type_0 = type(req) -- 1473
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1473
		if _tab_0 then -- 1473
			local path -- 1473
			do -- 1473
				local _obj_0 = req.body -- 1473
				local _type_1 = type(_obj_0) -- 1473
				if "table" == _type_1 or "userdata" == _type_1 then -- 1473
					path = _obj_0.path -- 1473
				end -- 1473
			end -- 1473
			if path ~= nil then -- 1473
				if Content:exist(path) then -- 1474
					local files = { } -- 1475
					local visitAssets -- 1476
					visitAssets = function(path, folder) -- 1476
						local dirs = Content:getDirs(path) -- 1477
						for _index_0 = 1, #dirs do -- 1478
							local dir = dirs[_index_0] -- 1478
							if dir:match("^%.") or dir == "node_modules" then -- 1479
								goto _continue_0 -- 1479
							end -- 1479
							local current -- 1480
							if folder == "" then -- 1480
								current = dir -- 1481
							else -- 1483
								current = Path(folder, dir) -- 1483
							end -- 1480
							files[#files + 1] = current -- 1484
							visitAssets(Path(path, dir), current) -- 1485
							::_continue_0:: -- 1479
						end -- 1478
						local fs = Content:getFiles(path) -- 1486
						for _index_0 = 1, #fs do -- 1487
							local f = fs[_index_0] -- 1487
							if (".DS_Store" == f) then -- 1488
								goto _continue_1 -- 1489
							end -- 1488
							if folder == "" then -- 1490
								files[#files + 1] = f -- 1491
							else -- 1493
								files[#files + 1] = Path(folder, f) -- 1493
							end -- 1490
							::_continue_1:: -- 1488
						end -- 1487
					end -- 1476
					visitAssets(path, "") -- 1494
					if #files == 0 then -- 1495
						files = nil -- 1495
					end -- 1495
					return { -- 1496
						success = true, -- 1496
						files = files -- 1496
					} -- 1496
				end -- 1474
			end -- 1473
		end -- 1473
	end -- 1473
	return { -- 1472
		success = false -- 1472
	} -- 1472
end) -- 1472
local updater = require("Tools.SelfUpdater.Service") -- 1499
HttpServer:post("/engine-update/state", function() -- 1500
	return require("Script.Dev.Entry").getUpdateState() -- 1500
end) -- 1500
HttpServer:post("/engine-update/check", function(req) -- 1501
	local source = req.body and req.body.source -- 1502
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1503
		return { -- 1503
			success = false -- 1503
		} -- 1503
	end -- 1503
	return { -- 1504
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1504
	} -- 1504
end) -- 1501
HttpServer:post("/engine-update/download", function(req) -- 1505
	local target = req.body and req.body.platform -- 1506
	if target ~= nil then -- 1507
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1508
			return { -- 1508
				success = false -- 1508
			} -- 1508
		end -- 1508
	end -- 1507
	return { -- 1509
		success = updater.downloadUpdate(target) -- 1509
	} -- 1509
end) -- 1505
HttpServer:post("/engine-update/cancel", function() -- 1510
	return { -- 1510
		success = updater.cancelOperation() -- 1510
	} -- 1510
end) -- 1510
HttpServer:post("/engine-update/discard", function() -- 1511
	return { -- 1511
		success = updater.discardPrepared() -- 1511
	} -- 1511
end) -- 1511
HttpServer:post("/engine-update/ignore", function() -- 1512
	return { -- 1512
		success = updater.ignoreUpdate() -- 1512
	} -- 1512
end) -- 1512
HttpServer:post("/engine-update/install", function(req) -- 1513
	return { -- 1513
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1513
	} -- 1513
end) -- 1513
HttpServer:post("/info", function(req) -- 1515
	local Entry = require("Script.Dev.Entry") -- 1516
	local config = Entry.getConfig() -- 1517
	do -- 1518
		local _type_0 = type(req) -- 1518
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1518
		if _tab_0 then -- 1518
			local webIDETourCompleted -- 1518
			do -- 1518
				local _obj_0 = req.body -- 1518
				local _type_1 = type(_obj_0) -- 1518
				if "table" == _type_1 or "userdata" == _type_1 then -- 1518
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1518
				end -- 1518
			end -- 1518
			if webIDETourCompleted ~= nil then -- 1518
				config.webIDETourCompleted = webIDETourCompleted == true -- 1519
			end -- 1518
		end -- 1518
	end -- 1518
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1520
	local engineDev = Entry.getEngineDev() -- 1521
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1522
	return { -- 1524
		platform = App.platform, -- 1524
		locale = App.locale, -- 1525
		version = App.version, -- 1526
		debugging = App.debugging, -- 1526
		localAccess = req.localAccess == true, -- 1526
		engineDev = engineDev, -- 1527
		webProfiler = webProfiler, -- 1528
		drawerWidth = drawerWidth, -- 1529
		webIDETourCompleted = webIDETourCompleted == true -- 1530
	} -- 1523
end) -- 1515
HttpServer:post("/workspace", function(req) -- 1532
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1533
		return { -- 1533
			success = false, -- 1533
			code = "UNSUPPORTED_PLATFORM" -- 1533
		} -- 1533
	end -- 1533
	local Entry = require("Script.Dev.Entry") -- 1534
	do -- 1535
		local _type_0 = type(req) -- 1535
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1535
		if _tab_0 then -- 1535
			local action -- 1535
			do -- 1535
				local _obj_0 = req.body -- 1535
				local _type_1 = type(_obj_0) -- 1535
				if "table" == _type_1 or "userdata" == _type_1 then -- 1535
					action = _obj_0.action -- 1535
				end -- 1535
			end -- 1535
			local requestId -- 1535
			do -- 1535
				local _obj_0 = req.body -- 1535
				local _type_1 = type(_obj_0) -- 1535
				if "table" == _type_1 or "userdata" == _type_1 then -- 1535
					requestId = _obj_0.requestId -- 1535
				end -- 1535
			end -- 1535
			if action ~= nil and requestId ~= nil then -- 1535
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1536
					return invalidArguments -- 1536
				end -- 1536
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1538
				thread(function() -- 1540
					sleep() -- 1541
					local finish -- 1542
					finish = function(result) -- 1542
						result.name = "WorkspaceResult" -- 1543
						result.requestId = requestId -- 1544
						return emit("AppWS", "Send", json.encode(result)) -- 1545
					end -- 1542
					if action == "choose" then -- 1546
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1547
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1548
						return finish({ -- 1549
							success = false, -- 1549
							code = "WEB_IDE_CONNECTED" -- 1549
						}) -- 1549
					else -- 1551
						Entry.setWorkspace(Content.appPath) -- 1551
						return finish({ -- 1552
							success = true -- 1552
						}) -- 1552
					end -- 1546
				end) -- 1540
				return { -- 1553
					success = true -- 1553
				} -- 1553
			end -- 1535
		end -- 1535
	end -- 1535
	return invalidArguments -- 1532
end) -- 1532
local ensureLLMConfigTable -- 1555
ensureLLMConfigTable = function() -- 1555
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1556
	if columns and #columns > 0 then -- 1557
		local expected = { -- 1559
			id = true, -- 1559
			name = true, -- 1560
			url = true, -- 1561
			model = true, -- 1562
			api_key = true, -- 1563
			context_window = true, -- 1564
			temperature = true, -- 1565
			max_tokens = true, -- 1566
			reasoning_effort = true, -- 1567
			custom_options = true, -- 1568
			supports_function_calling = true, -- 1569
			active = true, -- 1570
			created_at = true, -- 1571
			updated_at = true -- 1572
		} -- 1558
		local existing = { } -- 1574
		local valid = true -- 1575
		for _index_0 = 1, #columns do -- 1576
			local row = columns[_index_0] -- 1576
			local columnName = tostring(row[2]) -- 1577
			existing[columnName] = true -- 1578
			if not expected[columnName] then -- 1579
				valid = false -- 1580
				break -- 1581
			end -- 1579
		end -- 1576
		if valid then -- 1582
			if not existing.context_window then -- 1583
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1584
			end -- 1583
			if not existing.temperature then -- 1585
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1586
			end -- 1585
			if not existing.max_tokens then -- 1587
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1588
			end -- 1587
			if not existing.reasoning_effort then -- 1589
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1590
			end -- 1589
			if not existing.custom_options then -- 1591
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1592
			end -- 1591
		else -- 1594
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1594
		end -- 1582
	end -- 1557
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
	]]) -- 1595
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1614
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1615
end -- 1555
local normalizeContextWindow -- 1617
normalizeContextWindow = function(value) -- 1617
	local contextWindow = tonumber(value) -- 1618
	if contextWindow == nil or contextWindow < 64000 then -- 1619
		return 64000 -- 1620
	end -- 1619
	return math.max(64000, math.floor(contextWindow)) -- 1621
end -- 1617
local normalizeTemperature -- 1623
normalizeTemperature = function(value) -- 1623
	local temperature = tonumber(value) -- 1624
	if temperature == nil then -- 1625
		return 0.1 -- 1626
	end -- 1625
	return math.max(0, math.min(2, temperature)) -- 1627
end -- 1623
local normalizeMaxTokens -- 1629
normalizeMaxTokens = function(value) -- 1629
	local maxTokens = tonumber(value) -- 1630
	if maxTokens == nil or maxTokens < 1 then -- 1631
		return 64000 -- 1632
	end -- 1631
	return math.max(1, math.floor(maxTokens)) -- 1633
end -- 1629
local normalizeReasoningEffort -- 1635
normalizeReasoningEffort = function(value) -- 1635
	if value == nil then -- 1636
		return "" -- 1637
	end -- 1636
	local effort = tostring(value) -- 1638
	return effort:match("^%s*(.-)%s*$") or "" -- 1639
end -- 1635
local normalizeCustomOptions -- 1641
normalizeCustomOptions = function(value) -- 1641
	if value == nil then -- 1642
		return "" -- 1643
	end -- 1642
	local options = tostring(value) -- 1644
	options = options:match("^%s*(.-)%s*$") or "" -- 1645
	return options -- 1646
end -- 1641
local validateCustomOptions -- 1648
validateCustomOptions = function(value) -- 1648
	local options = normalizeCustomOptions(value) -- 1649
	if options == "" then -- 1650
		return true -- 1650
	end -- 1650
	if not options:match("^%s*{") then -- 1651
		return false -- 1651
	end -- 1651
	local decoded = json.decode(options) -- 1652
	return type(decoded) == "table" -- 1653
end -- 1648
HttpServer:post("/llm/list", function() -- 1655
	ensureLLMConfigTable() -- 1656
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1657
	local items -- 1661
	if rows and #rows > 0 then -- 1661
		local _accum_0 = { } -- 1662
		local _len_0 = 1 -- 1662
		for _index_0 = 1, #rows do -- 1662
			local _des_0 = rows[_index_0] -- 1662
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1662
			_accum_0[_len_0] = { -- 1663
				id = id, -- 1663
				name = name, -- 1663
				url = url, -- 1663
				model = model, -- 1663
				key = key, -- 1663
				contextWindow = normalizeContextWindow(contextWindow), -- 1663
				temperature = normalizeTemperature(temperature), -- 1663
				maxTokens = normalizeMaxTokens(maxTokens), -- 1663
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1663
				customOptions = normalizeCustomOptions(customOptions) -- 1663
			} -- 1663
			_len_0 = _len_0 + 1 -- 1663
		end -- 1662
		items = _accum_0 -- 1661
	end -- 1661
	return { -- 1664
		success = true, -- 1664
		items = items -- 1664
	} -- 1664
end) -- 1655
HttpServer:post("/llm/create", function(req) -- 1666
	ensureLLMConfigTable() -- 1667
	do -- 1668
		local _type_0 = type(req) -- 1668
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1668
		if _tab_0 then -- 1668
			local body = req.body -- 1668
			if body ~= nil then -- 1668
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1669
				local now = os.time() -- 1670
				if name == nil or url == nil or model == nil or key == nil then -- 1671
					return invalidArguments -- 1672
				end -- 1671
				local names = require("Agent.Config.LLMConfigNames") -- 1673
				name = names.normalizeLLMConfigName(name) -- 1674
				if not name then -- 1675
					return { -- 1675
						success = false, -- 1675
						code = "INVALID_LLM_CONFIG_NAME", -- 1675
						message = "LLM configuration name must be a non-empty string" -- 1675
					} -- 1675
				end -- 1675
				local nameCheck = names.checkLLMConfigName(name) -- 1676
				if not nameCheck.success then -- 1677
					return nameCheck -- 1677
				end -- 1677
				contextWindow = normalizeContextWindow(contextWindow) -- 1678
				temperature = normalizeTemperature(temperature) -- 1679
				maxTokens = normalizeMaxTokens(maxTokens) -- 1680
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1681
				customOptions = normalizeCustomOptions(customOptions) -- 1682
				if not validateCustomOptions(customOptions) then -- 1683
					return { -- 1683
						success = false, -- 1683
						message = "customOptions must be a JSON object" -- 1683
					} -- 1683
				end -- 1683
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1690
					tostring(name), -- 1690
					tostring(url), -- 1691
					tostring(model), -- 1692
					tostring(key), -- 1693
					contextWindow, -- 1694
					temperature, -- 1695
					maxTokens, -- 1696
					reasoningEffort, -- 1697
					customOptions, -- 1698
					1, -- 1699
					now, -- 1700
					now -- 1701
				}) -- 1684
				if affected < 0 then -- 1703
					nameCheck = names.checkLLMConfigName(name) -- 1704
					if not nameCheck.success then -- 1705
						return nameCheck -- 1705
					end -- 1705
				end -- 1703
				return { -- 1706
					success = affected > 0 -- 1706
				} -- 1706
			end -- 1668
		end -- 1668
	end -- 1668
	return invalidArguments -- 1666
end) -- 1666
HttpServer:post("/llm/update", function(req) -- 1708
	ensureLLMConfigTable() -- 1709
	do -- 1710
		local _type_0 = type(req) -- 1710
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1710
		if _tab_0 then -- 1710
			local body = req.body -- 1710
			if body ~= nil then -- 1710
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1711
				local now = os.time() -- 1712
				id = tonumber(id) -- 1713
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1714
					return invalidArguments -- 1714
				end -- 1714
				local names = require("Agent.Config.LLMConfigNames") -- 1715
				name = names.normalizeLLMConfigName(name) -- 1716
				if not name then -- 1717
					return { -- 1717
						success = false, -- 1717
						code = "INVALID_LLM_CONFIG_NAME", -- 1717
						message = "LLM configuration name must be a non-empty string" -- 1717
					} -- 1717
				end -- 1717
				local nameCheck = names.checkLLMConfigName(name, id) -- 1718
				if not nameCheck.success then -- 1719
					return nameCheck -- 1719
				end -- 1719
				contextWindow = normalizeContextWindow(contextWindow) -- 1720
				temperature = normalizeTemperature(temperature) -- 1721
				maxTokens = normalizeMaxTokens(maxTokens) -- 1722
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1723
				customOptions = normalizeCustomOptions(customOptions) -- 1724
				if not validateCustomOptions(customOptions) then -- 1725
					return { -- 1725
						success = false, -- 1725
						message = "customOptions must be a JSON object" -- 1725
					} -- 1725
				end -- 1725
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1730
					tostring(name), -- 1730
					tostring(url), -- 1731
					tostring(model), -- 1732
					tostring(key), -- 1733
					contextWindow, -- 1734
					temperature, -- 1735
					maxTokens, -- 1736
					reasoningEffort, -- 1737
					customOptions, -- 1738
					now, -- 1739
					id -- 1740
				}) -- 1726
				if affected < 0 then -- 1742
					nameCheck = names.checkLLMConfigName(name, id) -- 1743
					if not nameCheck.success then -- 1744
						return nameCheck -- 1744
					end -- 1744
				end -- 1742
				return { -- 1745
					success = affected > 0 -- 1745
				} -- 1745
			end -- 1710
		end -- 1710
	end -- 1710
	return invalidArguments -- 1708
end) -- 1708
HttpServer:post("/llm/delete", function(req) -- 1747
	ensureLLMConfigTable() -- 1748
	do -- 1749
		local _type_0 = type(req) -- 1749
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1749
		if _tab_0 then -- 1749
			local id -- 1749
			do -- 1749
				local _obj_0 = req.body -- 1749
				local _type_1 = type(_obj_0) -- 1749
				if "table" == _type_1 or "userdata" == _type_1 then -- 1749
					id = _obj_0.id -- 1749
				end -- 1749
			end -- 1749
			if id ~= nil then -- 1749
				id = tonumber(id) -- 1750
				if id == nil then -- 1751
					return invalidArguments -- 1751
				end -- 1751
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1752
					id -- 1752
				}) -- 1752
				return { -- 1753
					success = affected >= 0 -- 1753
				} -- 1753
			end -- 1749
		end -- 1749
	end -- 1749
	return invalidArguments -- 1747
end) -- 1747
HttpServer:post("/local-agent/list", function() -- 1755
	return { -- 1756
		success = true, -- 1756
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1756
		items = AgentLocalAgent.listConfigs() -- 1756
	} -- 1756
end) -- 1755
HttpServer:post("/local-agent/save", function(req) -- 1758
	do -- 1759
		local _type_0 = type(req) -- 1759
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1759
		if _tab_0 then -- 1759
			local body = req.body -- 1759
			if body ~= nil then -- 1759
				return AgentLocalAgent.saveConfig(body) -- 1760
			end -- 1759
		end -- 1759
	end -- 1759
	return invalidArguments -- 1758
end) -- 1758
HttpServer:post("/local-agent/delete", function(req) -- 1762
	do -- 1763
		local _type_0 = type(req) -- 1763
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1763
		if _tab_0 then -- 1763
			local id -- 1763
			do -- 1763
				local _obj_0 = req.body -- 1763
				local _type_1 = type(_obj_0) -- 1763
				if "table" == _type_1 or "userdata" == _type_1 then -- 1763
					id = _obj_0.id -- 1763
				end -- 1763
			end -- 1763
			if id ~= nil then -- 1763
				return AgentLocalAgent.deleteConfig(id) -- 1764
			end -- 1763
		end -- 1763
	end -- 1763
	return invalidArguments -- 1762
end) -- 1762
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1766
	do -- 1767
		local _type_0 = type(req) -- 1767
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1767
		if _tab_0 then -- 1767
			local id -- 1767
			do -- 1767
				local _obj_0 = req.body -- 1767
				local _type_1 = type(_obj_0) -- 1767
				if "table" == _type_1 or "userdata" == _type_1 then -- 1767
					id = _obj_0.id -- 1767
				end -- 1767
			end -- 1767
			if id ~= nil then -- 1767
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1768
			end -- 1767
		end -- 1767
	end -- 1767
	return invalidArguments -- 1766
end) -- 1766
HttpServer:post("/stat", function(req) -- 1770
	do -- 1771
		local _type_0 = type(req) -- 1771
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1771
		if _tab_0 then -- 1771
			local path -- 1771
			do -- 1771
				local _obj_0 = req.body -- 1771
				local _type_1 = type(_obj_0) -- 1771
				if "table" == _type_1 or "userdata" == _type_1 then -- 1771
					path = _obj_0.path -- 1771
				end -- 1771
			end -- 1771
			if path ~= nil then -- 1771
				if not Content:exist(path) then -- 1772
					return { -- 1773
						success = false, -- 1773
						message = "target not existed" -- 1773
					} -- 1773
				end -- 1772
				if Content:isdir(path) then -- 1774
					return { -- 1775
						success = false, -- 1775
						message = "failed to stat a directory" -- 1775
					} -- 1775
				end -- 1774
				local size, isBinary = Content:getAttr(path) -- 1776
				if size then -- 1776
					return { -- 1777
						success = true, -- 1777
						size = size, -- 1777
						isBinary = isBinary -- 1777
					} -- 1777
				end -- 1776
			end -- 1771
		end -- 1771
	end -- 1771
	return { -- 1770
		success = false, -- 1770
		message = "failed to stat" -- 1770
	} -- 1770
end) -- 1770
HttpServer:post("/new", function(req) -- 1779
	do -- 1780
		local _type_0 = type(req) -- 1780
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1780
		if _tab_0 then -- 1780
			local path -- 1780
			do -- 1780
				local _obj_0 = req.body -- 1780
				local _type_1 = type(_obj_0) -- 1780
				if "table" == _type_1 or "userdata" == _type_1 then -- 1780
					path = _obj_0.path -- 1780
				end -- 1780
			end -- 1780
			local content -- 1780
			do -- 1780
				local _obj_0 = req.body -- 1780
				local _type_1 = type(_obj_0) -- 1780
				if "table" == _type_1 or "userdata" == _type_1 then -- 1780
					content = _obj_0.content -- 1780
				end -- 1780
			end -- 1780
			local folder -- 1780
			do -- 1780
				local _obj_0 = req.body -- 1780
				local _type_1 = type(_obj_0) -- 1780
				if "table" == _type_1 or "userdata" == _type_1 then -- 1780
					folder = _obj_0.folder -- 1780
				end -- 1780
			end -- 1780
			if path ~= nil and content ~= nil and folder ~= nil then -- 1780
				if Content:exist(path) then -- 1781
					return { -- 1782
						success = false, -- 1782
						message = "TargetExisted" -- 1782
					} -- 1782
				end -- 1781
				local parent = Path:getPath(path) -- 1783
				local files = Content:getFiles(parent) -- 1784
				if folder then -- 1785
					local name = Path:getFilename(path):lower() -- 1786
					for _index_0 = 1, #files do -- 1787
						local file = files[_index_0] -- 1787
						if name == Path:getFilename(file):lower() then -- 1788
							return { -- 1789
								success = false, -- 1789
								message = "TargetExisted" -- 1789
							} -- 1789
						end -- 1788
					end -- 1787
					if Content:mkdir(path) then -- 1790
						return { -- 1791
							success = true -- 1791
						} -- 1791
					end -- 1790
				else -- 1793
					local name = Path:getName(path):lower() -- 1793
					local targetExt = Path:getExt(path) -- 1794
					for _index_0 = 1, #files do -- 1795
						local file = files[_index_0] -- 1795
						if name == Path:getName(file):lower() then -- 1796
							local ext = Path:getExt(file) -- 1797
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1798
								goto _continue_0 -- 1799
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1800
								goto _continue_0 -- 1801
							end -- 1798
							return { -- 1802
								success = false, -- 1802
								message = "SourceExisted" -- 1802
							} -- 1802
						end -- 1796
						::_continue_0:: -- 1796
					end -- 1795
					if Content:save(path, content) then -- 1803
						return { -- 1804
							success = true -- 1804
						} -- 1804
					end -- 1803
				end -- 1785
			end -- 1780
		end -- 1780
	end -- 1780
	return { -- 1779
		success = false, -- 1779
		message = "Failed" -- 1779
	} -- 1779
end) -- 1779
local deleteAsset -- 1806
deleteAsset = function(path) -- 1806
	if not Content:exist(path) then -- 1807
		return false -- 1807
	end -- 1807
	local projectRoot -- 1808
	if Content:isdir(path) and isProjectRootDir(path) then -- 1808
		projectRoot = path -- 1808
	else -- 1808
		projectRoot = nil -- 1808
	end -- 1808
	local parent = Path:getPath(path) -- 1809
	local files = Content:getFiles(parent) -- 1810
	local name = Path:getName(path):lower() -- 1811
	local ext = Path:getExt(path) -- 1812
	for _index_0 = 1, #files do -- 1813
		local file = files[_index_0] -- 1813
		if name == Path:getName(file):lower() then -- 1814
			local _exp_0 = Path:getExt(file) -- 1815
			if "tl" == _exp_0 then -- 1815
				if ("vs" == ext) then -- 1815
					Content:remove(Path(parent, file)) -- 1816
				end -- 1815
			elseif "lua" == _exp_0 then -- 1817
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1817
					Content:remove(Path(parent, file)) -- 1818
				end -- 1817
			end -- 1815
		end -- 1814
	end -- 1813
	if Content:remove(path) then -- 1819
		if projectRoot then -- 1820
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1821
		end -- 1820
		return true -- 1822
	end -- 1819
	return false -- 1823
end -- 1806
local moveAsset -- 1825
moveAsset = function(old, new) -- 1825
	if not (Content:exist(old) and not Content:exist(new)) then -- 1826
		return false -- 1826
	end -- 1826
	local renamedDir = Content:isdir(old) -- 1827
	local parent = Path:getPath(new) -- 1828
	local files = Content:getFiles(parent) -- 1829
	if renamedDir then -- 1830
		local name = Path:getFilename(new):lower() -- 1831
		for _index_0 = 1, #files do -- 1832
			local file = files[_index_0] -- 1832
			if name == Path:getFilename(file):lower() then -- 1833
				return false -- 1834
			end -- 1833
		end -- 1832
	else -- 1836
		local name = Path:getName(new):lower() -- 1836
		local ext = Path:getExt(new) -- 1837
		for _index_0 = 1, #files do -- 1838
			local file = files[_index_0] -- 1838
			if name == Path:getName(file):lower() then -- 1839
				local fileExt = Path:getExt(file) -- 1840
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1841
					goto _continue_0 -- 1842
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1843
					goto _continue_0 -- 1844
				end -- 1841
				return false -- 1845
			end -- 1839
			::_continue_0:: -- 1839
		end -- 1838
	end -- 1830
	if not Content:move(old, new) then -- 1846
		return false -- 1846
	end -- 1846
	if renamedDir then -- 1847
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1848
	end -- 1847
	local newParent = Path:getPath(new) -- 1849
	parent = Path:getPath(old) -- 1850
	files = Content:getFiles(parent) -- 1851
	local newName = Path:getName(new) -- 1852
	local oldName = Path:getName(old) -- 1853
	local name = oldName:lower() -- 1854
	local ext = Path:getExt(old) -- 1855
	for _index_0 = 1, #files do -- 1856
		local file = files[_index_0] -- 1856
		if name == Path:getName(file):lower() then -- 1857
			local _exp_0 = Path:getExt(file) -- 1858
			if "tl" == _exp_0 then -- 1858
				if ("vs" == ext) then -- 1858
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1859
				end -- 1858
			elseif "lua" == _exp_0 then -- 1860
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1860
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1861
				end -- 1860
			end -- 1858
		end -- 1857
	end -- 1856
	return true -- 1862
end -- 1825
HttpServer:post("/delete", function(req) -- 1864
	do -- 1865
		local _type_0 = type(req) -- 1865
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1865
		if _tab_0 then -- 1865
			local path -- 1865
			do -- 1865
				local _obj_0 = req.body -- 1865
				local _type_1 = type(_obj_0) -- 1865
				if "table" == _type_1 or "userdata" == _type_1 then -- 1865
					path = _obj_0.path -- 1865
				end -- 1865
			end -- 1865
			if path ~= nil then -- 1865
				if isIDEWebViewProfilePath(path, true) then -- 1866
					return { -- 1866
						success = false, -- 1866
						message = "Cannot delete the IDE WebView2 data directory" -- 1866
					} -- 1866
				end -- 1866
				if deleteAsset(path) then -- 1867
					return { -- 1867
						success = true -- 1867
					} -- 1867
				end -- 1867
			end -- 1865
		end -- 1865
	end -- 1865
	return { -- 1864
		success = false -- 1864
	} -- 1864
end) -- 1864
HttpServer:post("/rename", function(req) -- 1869
	do -- 1870
		local _type_0 = type(req) -- 1870
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1870
		if _tab_0 then -- 1870
			local old -- 1870
			do -- 1870
				local _obj_0 = req.body -- 1870
				local _type_1 = type(_obj_0) -- 1870
				if "table" == _type_1 or "userdata" == _type_1 then -- 1870
					old = _obj_0.old -- 1870
				end -- 1870
			end -- 1870
			local new -- 1870
			do -- 1870
				local _obj_0 = req.body -- 1870
				local _type_1 = type(_obj_0) -- 1870
				if "table" == _type_1 or "userdata" == _type_1 then -- 1870
					new = _obj_0.new -- 1870
				end -- 1870
			end -- 1870
			if old ~= nil and new ~= nil then -- 1870
				if moveAsset(old, new) then -- 1871
					return { -- 1871
						success = true -- 1871
					} -- 1871
				end -- 1871
			end -- 1870
		end -- 1870
	end -- 1870
	return { -- 1869
		success = false -- 1869
	} -- 1869
end) -- 1869
local normalizeAssetPaths -- 1873
normalizeAssetPaths = function(paths) -- 1873
	if not (type(paths) == "table") then -- 1874
		return nil -- 1874
	end -- 1874
	local unique = { } -- 1875
	local candidates = { } -- 1876
	for _index_0 = 1, #paths do -- 1877
		local path = paths[_index_0] -- 1877
		if not (type(path) == "string") then -- 1878
			return nil -- 1878
		end -- 1878
		local relative = relativeToRoot(path, Content.writablePath) -- 1879
		if relative == nil or relative == "" or not Content:exist(path) then -- 1880
			return nil -- 1880
		end -- 1880
		if not unique[path] then -- 1881
			unique[path] = true -- 1882
			candidates[#candidates + 1] = path -- 1883
		end -- 1881
	end -- 1877
	table.sort(candidates, function(a, b) -- 1884
		return #a < #b -- 1884
	end) -- 1884
	local result = { } -- 1885
	for _index_0 = 1, #candidates do -- 1886
		local path = candidates[_index_0] -- 1886
		local contained = false -- 1887
		for _index_1 = 1, #result do -- 1888
			local parent = result[_index_1] -- 1888
			if relativeToRoot(path, parent) ~= nil then -- 1889
				contained = true -- 1890
				break -- 1891
			end -- 1889
		end -- 1888
		if not contained then -- 1892
			result[#result + 1] = path -- 1892
		end -- 1892
	end -- 1886
	return result -- 1893
end -- 1873
HttpServer:postSchedule("/assets/batch", function(req) -- 1895
	do -- 1896
		local _type_0 = type(req) -- 1896
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1896
		if _tab_0 then -- 1896
			local operation -- 1896
			do -- 1896
				local _obj_0 = req.body -- 1896
				local _type_1 = type(_obj_0) -- 1896
				if "table" == _type_1 or "userdata" == _type_1 then -- 1896
					operation = _obj_0.operation -- 1896
				end -- 1896
			end -- 1896
			local sources -- 1896
			do -- 1896
				local _obj_0 = req.body -- 1896
				local _type_1 = type(_obj_0) -- 1896
				if "table" == _type_1 or "userdata" == _type_1 then -- 1896
					sources = _obj_0.sources -- 1896
				end -- 1896
			end -- 1896
			if operation ~= nil and sources ~= nil then -- 1896
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1897
					return { -- 1897
						success = false, -- 1897
						message = "invalid operation" -- 1897
					} -- 1897
				end -- 1897
				sources = normalizeAssetPaths(sources) -- 1898
				if not (sources and #sources > 0) then -- 1899
					return { -- 1899
						success = false, -- 1899
						message = "invalid sources" -- 1899
					} -- 1899
				end -- 1899
				if operation == "delete" then -- 1900
					for _index_0 = 1, #sources do -- 1901
						local source = sources[_index_0] -- 1901
						if isIDEWebViewProfilePath(source, true) then -- 1902
							return { -- 1902
								success = false, -- 1902
								message = "Cannot delete the IDE WebView2 data directory" -- 1902
							} -- 1902
						end -- 1902
					end -- 1901
				end -- 1900
				local target = req.body.target -- 1903
				local destinations = { } -- 1904
				if operation ~= "delete" then -- 1905
					if not (type(target) == "string") then -- 1906
						return { -- 1906
							success = false, -- 1906
							message = "invalid target" -- 1906
						} -- 1906
					end -- 1906
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1907
					if targetRelative == nil then -- 1908
						return { -- 1908
							success = false, -- 1908
							message = "invalid target" -- 1908
						} -- 1908
					end -- 1908
					if not (Content:exist(target) and Content:isdir(target)) then -- 1909
						return { -- 1909
							success = false, -- 1909
							message = "invalid target" -- 1909
						} -- 1909
					end -- 1909
					for _index_0 = 1, #sources do -- 1910
						local source = sources[_index_0] -- 1910
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1911
							return { -- 1912
								success = false, -- 1912
								message = "target inside source" -- 1912
							} -- 1912
						end -- 1911
						local destination = Path(target, Path:getFilename(source)) -- 1913
						if Content:exist(destination) then -- 1914
							return { -- 1914
								success = false, -- 1914
								message = "target existed" -- 1914
							} -- 1914
						end -- 1914
						if destinations[destination] then -- 1915
							return { -- 1915
								success = false, -- 1915
								message = "duplicate target" -- 1915
							} -- 1915
						end -- 1915
						destinations[destination] = true -- 1916
					end -- 1910
				end -- 1905
				local changes = { } -- 1917
				local affectedSet = { } -- 1918
				local affectedDirectories = { } -- 1919
				local addAffected -- 1920
				addAffected = function(dir) -- 1920
					if affectedSet[dir] then -- 1921
						return -- 1921
					end -- 1921
					affectedSet[dir] = true -- 1922
					affectedDirectories[#affectedDirectories + 1] = dir -- 1923
				end -- 1920
				if operation ~= "delete" then -- 1924
					addAffected(target) -- 1924
				end -- 1924
				for _index_0 = 1, #sources do -- 1925
					local source = sources[_index_0] -- 1925
					addAffected(Path:getPath(source)) -- 1926
					if operation == "delete" then -- 1927
						if not deleteAsset(source) then -- 1928
							return { -- 1928
								success = false, -- 1928
								message = "delete failed", -- 1928
								changes = changes, -- 1928
								affectedDirectories = affectedDirectories -- 1928
							} -- 1928
						end -- 1928
						changes[#changes + 1] = { -- 1929
							old = source -- 1929
						} -- 1929
					else -- 1931
						local destination = Path(target, Path:getFilename(source)) -- 1931
						local ok -- 1932
						if operation == "copy" then -- 1932
							ok = Content:copyAsync(source, destination) -- 1933
						else -- 1935
							ok = moveAsset(source, destination) -- 1935
						end -- 1932
						if not ok then -- 1936
							return { -- 1936
								success = false, -- 1936
								message = operation .. " failed", -- 1936
								changes = changes, -- 1936
								affectedDirectories = affectedDirectories -- 1936
							} -- 1936
						end -- 1936
						changes[#changes + 1] = { -- 1937
							old = source, -- 1937
							new = destination -- 1937
						} -- 1937
					end -- 1927
				end -- 1925
				return { -- 1938
					success = true, -- 1938
					changes = changes, -- 1938
					affectedDirectories = affectedDirectories -- 1938
				} -- 1938
			end -- 1896
		end -- 1896
	end -- 1896
	return { -- 1895
		success = false, -- 1895
		message = "invalid request" -- 1895
	} -- 1895
end) -- 1895
local projectFallbackPaths -- 1940
projectFallbackPaths = function(projectRoot, projFile) -- 1940
	local paths, seen = { }, { } -- 1941
	local add -- 1942
	add = function(dir) -- 1942
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1943
			seen[dir] = true -- 1944
			paths[#paths + 1] = dir -- 1945
		end -- 1943
	end -- 1942
	local addRoot -- 1946
	addRoot = function(root) -- 1946
		local roots = GetProjectSearchPaths(root) -- 1947
		for index = #roots, 1, -1 do -- 1948
			add(roots[index]) -- 1949
		end -- 1948
	end -- 1946
	addRoot(projectRoot) -- 1950
	if projFile and projFile ~= "" then -- 1951
		local projDir = getProjectDirFromFile(projFile) -- 1952
		if projDir then -- 1952
			addRoot(projDir) -- 1953
		else -- 1955
			add(Path:getPath(projFile)) -- 1955
		end -- 1952
	end -- 1951
	return paths -- 1956
end -- 1940
local withProjectSearchPaths -- 1958
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1958
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1959
	if not (#fallbackPaths > 0) then -- 1960
		return fn() -- 1960
	end -- 1960
	local searchPaths = Content.searchPaths -- 1961
	for _index_0 = 1, #fallbackPaths do -- 1962
		local dir = fallbackPaths[_index_0] -- 1962
		Content:addSearchPath(dir) -- 1962
	end -- 1962
	local _ <close> = setmetatable({ }, { -- 1963
		__close = function() -- 1963
			Content.searchPaths = searchPaths -- 1963
		end -- 1963
	}) -- 1963
	return fn() -- 1964
end -- 1958
HttpServer:post("/exist", function(req) -- 1965
	do -- 1966
		local _type_0 = type(req) -- 1966
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1966
		if _tab_0 then -- 1966
			local file -- 1966
			do -- 1966
				local _obj_0 = req.body -- 1966
				local _type_1 = type(_obj_0) -- 1966
				if "table" == _type_1 or "userdata" == _type_1 then -- 1966
					file = _obj_0.file -- 1966
				end -- 1966
			end -- 1966
			if file ~= nil then -- 1966
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1967
					return { -- 1968
						success = Content:exist(file) -- 1968
					} -- 1968
				end) -- 1967
			end -- 1966
		end -- 1966
	end -- 1966
	return { -- 1965
		success = false -- 1965
	} -- 1965
end) -- 1965
HttpServer:postSchedule("/read", function(req) -- 1969
	do -- 1970
		local _type_0 = type(req) -- 1970
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1970
		if _tab_0 then -- 1970
			local path -- 1970
			do -- 1970
				local _obj_0 = req.body -- 1970
				local _type_1 = type(_obj_0) -- 1970
				if "table" == _type_1 or "userdata" == _type_1 then -- 1970
					path = _obj_0.path -- 1970
				end -- 1970
			end -- 1970
			if path ~= nil then -- 1970
				local readFile -- 1971
				readFile = function() -- 1971
					if Content:exist(path) and not Content:isdir(path) then -- 1972
						local content = Content:loadAsync(path) -- 1973
						if content then -- 1973
							return { -- 1974
								content = content, -- 1974
								success = true, -- 1974
								fullPath = Content:getFullPath(path) -- 1974
							} -- 1974
						end -- 1973
					end -- 1972
					return nil -- 1971
				end -- 1971
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1975
				if result then -- 1975
					return result -- 1975
				end -- 1975
			end -- 1970
		end -- 1970
	end -- 1970
	return { -- 1969
		success = false -- 1969
	} -- 1969
end) -- 1969
local agentDocLanguage -- 1977
agentDocLanguage = function(language) -- 1977
	if language == "zh-Hans" then -- 1978
		return "zh" -- 1978
	else -- 1978
		return "en" -- 1978
	end -- 1978
end -- 1977
HttpServer:postSchedule("/doc/search", function(req) -- 1980
	local body = req.body or { } -- 1981
	local language = body.docLanguage -- 1982
	if not (("en" == language or "zh-Hans" == language)) then -- 1983
		return { -- 1983
			success = false, -- 1983
			message = "unsupported doc language" -- 1983
		} -- 1983
	end -- 1983
	local docType = body.docType -- 1984
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1985
		return { -- 1985
			success = false, -- 1985
			message = "unsupported doc type" -- 1985
		} -- 1985
	end -- 1985
	local codeLanguage = body.programmingLanguage -- 1986
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 1987
		return { -- 1987
			success = false, -- 1987
			message = "unsupported programming language" -- 1987
		} -- 1987
	end -- 1987
	if not body.pattern then -- 1988
		return { -- 1988
			success = false, -- 1988
			message = "missing pattern" -- 1988
		} -- 1988
	end -- 1988
	local result = nil -- 1989
	AgentTools.searchDoraDocHttp({ -- 1991
		pattern = body.pattern, -- 1991
		docLanguage = agentDocLanguage(language), -- 1992
		docType = docType, -- 1993
		programmingLanguage = codeLanguage, -- 1994
		limit = body.limit, -- 1995
		useRegex = body.useRegex, -- 1996
		caseSensitive = body.caseSensitive, -- 1997
		includeContent = body.includeContent, -- 1998
		contentWindow = body.contentWindow -- 1999
	}, function(res) -- 2000
		result = res -- 2001
	end) -- 1990
	wait(function() -- 2002
		return result ~= nil -- 2002
	end) -- 2002
	if result and result.success then -- 2003
		result.docLanguage = language -- 2004
	end -- 2003
	if result then -- 2005
		return result -- 2006
	else -- 2008
		return { -- 2008
			success = false, -- 2008
			message = "doc search failed" -- 2008
		} -- 2008
	end -- 2005
	return { -- 1980
		success = false, -- 1980
		message = "invalid call" -- 1980
	} -- 1980
end) -- 1980
HttpServer:postSchedule("/doc/read", function(req) -- 2010
	local body = req.body or { } -- 2011
	local language = body.docLanguage -- 2012
	if not (("en" == language or "zh-Hans" == language)) then -- 2013
		return { -- 2013
			success = false, -- 2013
			message = "unsupported doc language" -- 2013
		} -- 2013
	end -- 2013
	if not body.file then -- 2014
		return { -- 2014
			success = false, -- 2014
			message = "missing file" -- 2014
		} -- 2014
	end -- 2014
	local result = AgentTools.readDoraDoc({ -- 2016
		docLanguage = agentDocLanguage(language), -- 2016
		file = body.file, -- 2017
		startLine = body.startLine, -- 2018
		endLine = body.endLine -- 2019
	}) -- 2015
	if result and result.success then -- 2020
		result.docLanguage = language -- 2021
	end -- 2020
	return result -- 2022
end) -- 2010
local readSyncFile -- 2024
readSyncFile = function(req) -- 2024
	do -- 2025
		local _type_0 = type(req) -- 2025
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2025
		if _tab_0 then -- 2025
			local params = req.params -- 2025
			if params ~= nil then -- 2025
				local path = params.path -- 2026
				if not (type(path) == "string" and path ~= "") then -- 2027
					return { -- 2027
						success = false, -- 2027
						message = "invalid path" -- 2027
					} -- 2027
				end -- 2027
				local exts -- 2028
				if params.exts then -- 2028
					local _accum_0 = { } -- 2029
					local _len_0 = 1 -- 2029
					for ext in params.exts:gmatch("[^|]*") do -- 2029
						_accum_0[_len_0] = ext -- 2029
						_len_0 = _len_0 + 1 -- 2029
					end -- 2029
					exts = _accum_0 -- 2029
				else -- 2030
					exts = { -- 2030
						"" -- 2030
					} -- 2030
				end -- 2028
				local readFileAt -- 2031
				readFileAt = function(targetPath) -- 2031
					if Content:exist(targetPath) then -- 2032
						local content = Content:load(targetPath) -- 2033
						if content then -- 2033
							return { -- 2034
								content = content, -- 2034
								success = true, -- 2034
								fullPath = Content:getFullPath(targetPath) -- 2034
							} -- 2034
						end -- 2033
					end -- 2032
					return nil -- 2031
				end -- 2031
				local readFile -- 2035
				readFile = function(fallbackPaths) -- 2035
					for _index_0 = 1, #exts do -- 2036
						local ext = exts[_index_0] -- 2036
						local targetPath = path .. ext -- 2037
						if not Content:isAbsolutePath(targetPath) then -- 2038
							for _index_1 = 1, #fallbackPaths do -- 2039
								local fallback = fallbackPaths[_index_1] -- 2039
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2040
								if fallbackResult then -- 2040
									return fallbackResult -- 2041
								end -- 2040
							end -- 2039
						end -- 2038
						local fileResult = readFileAt(targetPath) -- 2042
						if fileResult then -- 2042
							return fileResult -- 2043
						end -- 2042
					end -- 2036
					return nil -- 2035
				end -- 2035
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2044
				if readResult then -- 2044
					return readResult -- 2045
				end -- 2044
			end -- 2025
		end -- 2025
	end -- 2025
	return { -- 2024
		success = false -- 2024
	} -- 2024
end -- 2024
HttpServer:get("/read-sync", readSyncFile) -- 2047
HttpServer:post("/read-sync", function(req) -- 2048
	return readSyncFile({ -- 2048
		params = req.body -- 2048
	}) -- 2048
end) -- 2048
local addGeneratedSourceHeader -- 2050
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2050
	if preserveTIC80 == nil then -- 2050
		preserveTIC80 = false -- 2050
	end -- 2050
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2051
	if preserveTIC80 then -- 2052
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2053
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2054
		end -- 2053
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2055
	end -- 2052
	return tostring(header) .. "\n" .. tostring(codes) -- 2056
end -- 2050
local compileFileAsync -- 2058
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2058
	if projectRoot == nil then -- 2058
		projectRoot = nil -- 2058
	end -- 2058
	local file = inputFile -- 2059
	local searchPath -- 2060
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2060
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2061
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2064
	elseif not Content:isAbsolutePath(inputFile) then -- 2065
		searchPath = "" -- 2066
	else -- 2067
		local dir = getProjectDirFromFile(inputFile) -- 2067
		if dir then -- 2067
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2068
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2072
		else -- 2074
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2074
			searchPath = "" -- 2077
		end -- 2067
	end -- 2060
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2078
	local yueext = yue.options.extension -- 2079
	local resultCodes = nil -- 2080
	local resultError = nil -- 2081
	do -- 2082
		local _exp_0 = Path:getExt(inputFile) -- 2082
		if yueext == _exp_0 then -- 2082
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2083
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2084
				if not codes then -- 2085
					resultError = err -- 2086
					return -- 2087
				end -- 2085
				local extraGlobal -- 2088
				if isTIC80 then -- 2088
					extraGlobal = tic80APIs -- 2088
				else -- 2088
					extraGlobal = nil -- 2088
				end -- 2088
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2089
				if not success then -- 2090
					local diagnostics -- 2091
					do -- 2091
						local _accum_0 = { } -- 2091
						local _len_0 = 1 -- 2091
						for _index_0 = 1, #message do -- 2091
							local _des_0 = message[_index_0] -- 2091
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2091
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2092
							_len_0 = _len_0 + 1 -- 2092
						end -- 2091
						diagnostics = _accum_0 -- 2091
					end -- 2091
					resultError = table.concat(diagnostics, "\n") -- 2093
					return -- 2094
				end -- 2090
				if codes == "" then -- 2095
					resultCodes = "" -- 2096
					return nil -- 2097
				end -- 2095
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2098
				return resultCodes -- 2099
			end, function(success) -- 2084
				if not success then -- 2100
					if resultCodes == nil then -- 2101
						resultCodes = false -- 2102
					elseif resultCodes ~= "" then -- 2103
						resultCodes = false -- 2104
						resultError = "failed to save " .. tostring(outputFile) -- 2105
					end -- 2101
				end -- 2100
			end) -- 2084
		elseif "tl" == _exp_0 then -- 2106
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2107
			if isTIC80 then -- 2108
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2109
			end -- 2108
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2110
			if codes then -- 2111
				if isTIC80 then -- 2112
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2113
				end -- 2112
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2114
				if not Content:saveAsync(outputFile, resultCodes) then -- 2115
					resultCodes = false -- 2116
					resultError = "failed to save " .. tostring(outputFile) -- 2117
				end -- 2115
			else -- 2119
				resultCodes = false -- 2119
				resultError = err -- 2120
			end -- 2111
		elseif "xml" == _exp_0 then -- 2121
			local codes, err = xml.tolua(sourceCodes) -- 2122
			if codes then -- 2123
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2124
				if not Content:saveAsync(outputFile, resultCodes) then -- 2125
					resultCodes = false -- 2126
					resultError = "failed to save " .. tostring(outputFile) -- 2127
				end -- 2125
			else -- 2129
				resultCodes = false -- 2129
				resultError = err -- 2130
			end -- 2123
		end -- 2082
	end -- 2082
	wait(function() -- 2131
		return resultCodes ~= nil -- 2131
	end) -- 2131
	if resultCodes then -- 2132
		return resultCodes -- 2133
	else -- 2135
		return nil, resultError -- 2135
	end -- 2132
	return nil -- 2058
end -- 2058
HttpServer:postSchedule("/write", function(req) -- 2137
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2138
	local buildSucceeded = false -- 2139
	local _ <close> = setmetatable({ }, { -- 2140
		__close = function() -- 2140
			return finishUpdate(buildSucceeded) -- 2140
		end -- 2140
	}) -- 2140
	do -- 2141
		local _type_0 = type(req) -- 2141
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2141
		if _tab_0 then -- 2141
			local path -- 2141
			do -- 2141
				local _obj_0 = req.body -- 2141
				local _type_1 = type(_obj_0) -- 2141
				if "table" == _type_1 or "userdata" == _type_1 then -- 2141
					path = _obj_0.path -- 2141
				end -- 2141
			end -- 2141
			local content -- 2141
			do -- 2141
				local _obj_0 = req.body -- 2141
				local _type_1 = type(_obj_0) -- 2141
				if "table" == _type_1 or "userdata" == _type_1 then -- 2141
					content = _obj_0.content -- 2141
				end -- 2141
			end -- 2141
			if path ~= nil and content ~= nil then -- 2141
				if Content:saveAsync(path, content) then -- 2142
					do -- 2143
						local _exp_0 = Path:getExt(path) -- 2143
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2143
							if '' == Path:getExt(Path:getName(path)) then -- 2144
								local resultCodes = compileFileAsync(path, content) -- 2145
								buildSucceeded = resultCodes ~= nil -- 2146
								return { -- 2147
									success = true, -- 2147
									resultCodes = resultCodes -- 2147
								} -- 2147
							end -- 2144
						end -- 2143
					end -- 2143
					buildSucceeded = true -- 2148
					return { -- 2149
						success = true -- 2149
					} -- 2149
				end -- 2142
			end -- 2141
		end -- 2141
	end -- 2141
	return { -- 2137
		success = false -- 2137
	} -- 2137
end) -- 2137
local getWaProjectDirFromFile = nil -- 2151
HttpServer:postSchedule("/build", function(req) -- 2153
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2154
	local buildSucceeded = false -- 2155
	local _ <close> = setmetatable({ }, { -- 2156
		__close = function() -- 2156
			return finishUpdate(buildSucceeded) -- 2156
		end -- 2156
	}) -- 2156
	do -- 2157
		local _type_0 = type(req) -- 2157
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2157
		if _tab_0 then -- 2157
			local path -- 2157
			do -- 2157
				local _obj_0 = req.body -- 2157
				local _type_1 = type(_obj_0) -- 2157
				if "table" == _type_1 or "userdata" == _type_1 then -- 2157
					path = _obj_0.path -- 2157
				end -- 2157
			end -- 2157
			if path ~= nil then -- 2157
				local projectRoot = req.body.projectRoot -- 2158
				if Content:isdir(path) then -- 2159
					local projDir = getWaProjectDirFromFile(path) -- 2160
					if projDir then -- 2160
						local message = Wasm:buildWaAsync(projDir) -- 2161
						if message == "" then -- 2162
							return { -- 2163
								success = true -- 2163
							} -- 2163
						else -- 2165
							return { -- 2165
								success = false, -- 2165
								message = message -- 2165
							} -- 2165
						end -- 2162
					end -- 2160
				end -- 2159
				local _exp_0 = Path:getExt(path) -- 2166
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2167
					local content = Content:loadAsync(path) -- 2168
					if content then -- 2168
						local result = godotCheckAsync(path, content, false) -- 2169
						buildSucceeded = result.success and not result.skipped -- 2170
						return { -- 2171
							success = buildSucceeded, -- 2171
							resultCodes = "", -- 2171
							info = result.info -- 2171
						} -- 2171
					end -- 2168
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2172
					if '' == Path:getExt(Path:getName(path)) then -- 2173
						local content = Content:loadAsync(path) -- 2174
						if content then -- 2174
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2175
							if resultCodes then -- 2176
								buildSucceeded = true -- 2177
								return { -- 2178
									success = true, -- 2178
									resultCodes = resultCodes -- 2178
								} -- 2178
							end -- 2176
							return { -- 2179
								success = false, -- 2179
								message = compileError or "Compilation failed" -- 2179
							} -- 2179
						end -- 2174
					end -- 2173
				elseif "wa" == _exp_0 then -- 2180
					local projDir = getWaProjectDirFromFile(path) -- 2181
					if projDir then -- 2181
						local message = Wasm:buildWaAsync(projDir) -- 2182
						if message == "" then -- 2183
							return { -- 2184
								success = true -- 2184
							} -- 2184
						else -- 2186
							return { -- 2186
								success = false, -- 2186
								message = message -- 2186
							} -- 2186
						end -- 2183
					else -- 2188
						return { -- 2188
							success = false, -- 2188
							message = 'Wa file needs a project' -- 2188
						} -- 2188
					end -- 2181
				end -- 2166
			end -- 2157
		end -- 2157
	end -- 2157
	return { -- 2153
		success = false -- 2153
	} -- 2153
end) -- 2153
local extentionLevels = { -- 2191
	vs = 2, -- 2191
	bl = 2, -- 2192
	ts = 1, -- 2193
	tsx = 1, -- 2194
	tl = 1, -- 2195
	yue = 1, -- 2196
	xml = 1, -- 2197
	lua = 0 -- 2198
} -- 2190
local visitAssets -- 2200
visitAssets = function(path, workspace, builtin, recursive) -- 2200
	if recursive == nil then -- 2200
		recursive = true -- 2200
	end -- 2200
	local children = nil -- 2201
	local dirs = Content:getDirs(path) -- 2202
	for _index_0 = 1, #dirs do -- 2203
		local dir = dirs[_index_0] -- 2203
		local dirPath = Path(path, dir) -- 2204
		if workspace then -- 2205
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2206
				goto _continue_0 -- 2207
			end -- 2206
			if isIDEWebViewProfilePath(dirPath) then -- 2208
				goto _continue_0 -- 2208
			end -- 2208
		elseif dir == ".git" or dir == ".godot" then -- 2209
			goto _continue_0 -- 2210
		end -- 2205
		if not children then -- 2211
			children = { } -- 2211
		end -- 2211
		if recursive then -- 2212
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2213
		else -- 2215
			children[#children + 1] = { -- 2216
				key = dirPath, -- 2216
				dir = true, -- 2217
				title = dir, -- 2218
				builtin = builtin, -- 2219
				isLeaf = false -- 2220
			} -- 2215
		end -- 2212
		::_continue_0:: -- 2204
	end -- 2203
	local files = Content:getFiles(path) -- 2222
	local names = { } -- 2223
	for _index_0 = 1, #files do -- 2224
		local file = files[_index_0] -- 2224
		if (".DS_Store" == file) then -- 2225
			goto _continue_1 -- 2226
		end -- 2225
		local ext = Path:getExt(file) -- 2227
		if not extentionLevels[ext] then -- 2228
			names[file] = "" -- 2229
			goto _continue_1 -- 2230
		end -- 2228
		local name = Path:getName(file) -- 2231
		ext = names[name] -- 2232
		if ext then -- 2232
			local lv1 -- 2233
			do -- 2233
				local _exp_0 = extentionLevels[ext] -- 2233
				if _exp_0 ~= nil then -- 2233
					lv1 = _exp_0 -- 2233
				else -- 2233
					lv1 = -1 -- 2233
				end -- 2233
			end -- 2233
			ext = Path:getExt(file) -- 2234
			local lv2 -- 2235
			do -- 2235
				local _exp_0 = extentionLevels[ext] -- 2235
				if _exp_0 ~= nil then -- 2235
					lv2 = _exp_0 -- 2235
				else -- 2235
					lv2 = -1 -- 2235
				end -- 2235
			end -- 2235
			if lv2 > lv1 then -- 2236
				names[name] = ext -- 2237
			elseif lv2 == lv1 then -- 2238
				names[name .. '.' .. ext] = "" -- 2239
			end -- 2236
		else -- 2241
			ext = Path:getExt(file) -- 2241
			if not extentionLevels[ext] then -- 2242
				names[file] = "" -- 2243
			else -- 2245
				names[name] = ext -- 2245
			end -- 2242
		end -- 2232
		::_continue_1:: -- 2225
	end -- 2224
	do -- 2246
		local _accum_0 = { } -- 2246
		local _len_0 = 1 -- 2246
		for name, ext in pairs(names) do -- 2246
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2246
			_len_0 = _len_0 + 1 -- 2246
		end -- 2246
		files = _accum_0 -- 2246
	end -- 2246
	for _index_0 = 1, #files do -- 2247
		local file = files[_index_0] -- 2247
		if not children then -- 2248
			children = { } -- 2248
		end -- 2248
		children[#children + 1] = { -- 2250
			key = Path(path, file), -- 2250
			dir = false, -- 2251
			title = file, -- 2252
			builtin = builtin -- 2253
		} -- 2249
	end -- 2247
	if children then -- 2255
		table.sort(children, function(a, b) -- 2256
			if a.dir == b.dir then -- 2257
				return a.title < b.title -- 2258
			else -- 2260
				return a.dir -- 2260
			end -- 2257
		end) -- 2256
	end -- 2255
	return { -- 2262
		key = path, -- 2262
		dir = true, -- 2263
		title = Path:getFilename(path), -- 2264
		builtin = builtin, -- 2265
		isLeaf = not children, -- 2266
		children = children -- 2267
	} -- 2261
end -- 2200
HttpServer:post("/assets/children", function(req) -- 2270
	do -- 2271
		local _type_0 = type(req) -- 2271
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2271
		if _tab_0 then -- 2271
			local path -- 2271
			do -- 2271
				local _obj_0 = req.body -- 2271
				local _type_1 = type(_obj_0) -- 2271
				if "table" == _type_1 or "userdata" == _type_1 then -- 2271
					path = _obj_0.path -- 2271
				end -- 2271
			end -- 2271
			if path ~= nil then -- 2271
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2272
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2273
					return { -- 2273
						success = false -- 2273
					} -- 2273
				end -- 2273
				if workspace and isIDEWebViewProfilePath(path) then -- 2274
					return { -- 2274
						success = false -- 2274
					} -- 2274
				end -- 2274
				local node = visitAssets(path, workspace, builtin, false) -- 2275
				return { -- 2276
					success = true, -- 2276
					children = node.children or { } -- 2276
				} -- 2276
			end -- 2271
		end -- 2271
	end -- 2271
	return { -- 2270
		success = false -- 2270
	} -- 2270
end) -- 2270
HttpServer:post("/assets/files", function(req) -- 2278
	do -- 2279
		local _type_0 = type(req) -- 2279
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2279
		if _tab_0 then -- 2279
			local path -- 2279
			do -- 2279
				local _obj_0 = req.body -- 2279
				local _type_1 = type(_obj_0) -- 2279
				if "table" == _type_1 or "userdata" == _type_1 then -- 2279
					path = _obj_0.path -- 2279
				end -- 2279
			end -- 2279
			if path ~= nil then -- 2279
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2280
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2281
				if not (workspace or builtin) then -- 2282
					return { -- 2282
						success = false -- 2282
					} -- 2282
				end -- 2282
				if not (Content:exist(path) and Content:isdir(path)) then -- 2283
					return { -- 2283
						success = false -- 2283
					} -- 2283
				end -- 2283
				if workspace and isIDEWebViewProfilePath(path) then -- 2284
					return { -- 2284
						success = false -- 2284
					} -- 2284
				end -- 2284
				local globs = { -- 2285
					"**", -- 2285
					"!**/.DS_Store", -- 2285
					"!**/.godot/**" -- 2285
				} -- 2285
				if workspace then -- 2286
					globs = { -- 2288
						"**", -- 2288
						"!**/.DS_Store", -- 2288
						"!**/.upload/**", -- 2289
						"!**/.download/**", -- 2289
						"!**/.www/**", -- 2290
						"!**/.build/**", -- 2290
						"!**/.git/**", -- 2291
						"!**/.cache/**", -- 2291
						"!**/.godot/**", -- 2292
						"!**/node_modules/**" -- 2293
					} -- 2287
				end -- 2286
				local files -- 2295
				do -- 2295
					local _accum_0 = { } -- 2295
					local _len_0 = 1 -- 2295
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2295
					for _index_0 = 1, #_list_0 do -- 2295
						local file = _list_0[_index_0] -- 2295
						local fullPath = Path(path, file) -- 2296
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2297
							goto _continue_0 -- 2297
						end -- 2297
						_accum_0[_len_0] = fullPath -- 2298
						_len_0 = _len_0 + 1 -- 2296
						::_continue_0:: -- 2296
					end -- 2295
					files = _accum_0 -- 2295
				end -- 2295
				return { -- 2299
					success = true, -- 2299
					files = files -- 2299
				} -- 2299
			end -- 2279
		end -- 2279
	end -- 2279
	return { -- 2278
		success = false -- 2278
	} -- 2278
end) -- 2278
local _anon_func_6 = function(builtinChildren, workspace, zh) -- 2343
	local _tab_0 = { -- 2343
		{ -- 2344
			key = Path(Content.assetPath), -- 2344
			dir = true, -- 2345
			builtin = true, -- 2346
			title = zh and "内置资源" or "Built-in", -- 2347
			children = builtinChildren -- 2348
		} -- 2343
	} -- 2350
	local _obj_0 = workspace.children or { } -- 2350
	local _idx_0 = #_tab_0 + 1 -- 2350
	for _index_0 = 1, #_obj_0 do -- 2350
		local _value_0 = _obj_0[_index_0] -- 2350
		_tab_0[_idx_0] = _value_0 -- 2350
		_idx_0 = _idx_0 + 1 -- 2350
	end -- 2350
	return _tab_0 -- 2343
end -- 2343
HttpServer:post("/assets", function(req) -- 2301
	local Entry = require("Script.Dev.Entry") -- 2302
	local engineDev = Entry.getEngineDev() -- 2303
	local workspace -- 2304
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2304
		workspace = { } -- 2305
	else -- 2307
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2307
	end -- 2304
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2308
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2309
	readme.title = zh and "说明文档" or "Readme" -- 2310
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2311
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2312
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2313
	tools.title = zh and "开发工具" or "Tools" -- 2314
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2315
	font.title = zh and "字体" or "Font" -- 2316
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2317
	lib.title = zh and "程序库" or "Lib" -- 2318
	if engineDev then -- 2319
		local _list_0 = lib.children -- 2320
		for _index_0 = 1, #_list_0 do -- 2320
			local child = _list_0[_index_0] -- 2320
			if not (child.title == "Dora") then -- 2321
				goto _continue_0 -- 2321
			end -- 2321
			local title = zh and "zh-Hans" or "en" -- 2322
			do -- 2323
				local _accum_0 = { } -- 2323
				local _len_0 = 1 -- 2323
				local _list_1 = child.children -- 2323
				for _index_1 = 1, #_list_1 do -- 2323
					local c = _list_1[_index_1] -- 2323
					if c.title ~= title then -- 2323
						_accum_0[_len_0] = c -- 2323
						_len_0 = _len_0 + 1 -- 2323
					end -- 2323
				end -- 2323
				child.children = _accum_0 -- 2323
			end -- 2323
			break -- 2324
			::_continue_0:: -- 2321
		end -- 2320
	else -- 2326
		local _accum_0 = { } -- 2326
		local _len_0 = 1 -- 2326
		local _list_0 = lib.children -- 2326
		for _index_0 = 1, #_list_0 do -- 2326
			local child = _list_0[_index_0] -- 2326
			if child.title ~= "Dora" then -- 2326
				_accum_0[_len_0] = child -- 2326
				_len_0 = _len_0 + 1 -- 2326
			end -- 2326
		end -- 2326
		lib.children = _accum_0 -- 2326
	end -- 2319
	local builtinChildren = { -- 2327
		readme, -- 2327
		apiDoc, -- 2327
		tools, -- 2327
		font, -- 2327
		lib -- 2327
	} -- 2327
	if engineDev then -- 2328
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2329
		do -- 2330
			local _obj_0 = dev.children -- 2330
			_obj_0[#_obj_0 + 1] = { -- 2331
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2331
				dir = false, -- 2332
				builtin = true, -- 2333
				title = "init.yue" -- 2334
			} -- 2330
		end -- 2330
		builtinChildren[#builtinChildren + 1] = dev -- 2336
	end -- 2328
	return { -- 2338
		key = Content.writablePath, -- 2338
		dir = true, -- 2339
		root = true, -- 2340
		title = "Assets", -- 2341
		children = _anon_func_6(builtinChildren, workspace, zh) -- 2342
	} -- 2337
end) -- 2301
HttpServer:post("/entry/list", function(req) -- 2354
	local Entry = require("Script.Dev.Entry") -- 2355
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2356
	res.success = true -- 2357
	return res -- 2358
end) -- 2354
HttpServer:post("/run/status", function() -- 2360
	local Entry = require("Script.Dev.Entry") -- 2361
	return Entry.getCurrentEntryStatus() -- 2362
end) -- 2360
HttpServer:postSchedule("/run", function(req) -- 2364
	do -- 2365
		local _type_0 = type(req) -- 2365
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2365
		if _tab_0 then -- 2365
			local file -- 2365
			do -- 2365
				local _obj_0 = req.body -- 2365
				local _type_1 = type(_obj_0) -- 2365
				if "table" == _type_1 or "userdata" == _type_1 then -- 2365
					file = _obj_0.file -- 2365
				end -- 2365
			end -- 2365
			if file ~= nil then -- 2365
				if not (type(file) == "string" and file ~= "") then -- 2366
					return { -- 2366
						success = false -- 2366
					} -- 2366
				end -- 2366
				if not Content:isAbsolutePath(file) then -- 2367
					local devFile = Path(Content.writablePath, file) -- 2368
					if Content:exist(devFile) then -- 2369
						file = devFile -- 2369
					end -- 2369
				end -- 2367
				local asProj = req.body.asProj -- 2370
				local isDir = Content:exist(file) and Content:isdir(file) -- 2371
				if isDir and asProj == false then -- 2372
					return { -- 2372
						success = false -- 2372
					} -- 2372
				end -- 2372
				local Entry = require("Script.Dev.Entry") -- 2373
				local workDir -- 2374
				if asProj or (isDir and asProj == nil) then -- 2375
					local projectRoot = req.body.projectRoot -- 2376
					if isDir then -- 2377
						workDir = file -- 2378
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2379
						workDir = projectRoot -- 2380
					else -- 2382
						workDir = getProjectDirFromFile(file) -- 2382
					end -- 2377
					if not (workDir and isProjectRootDir(workDir)) then -- 2383
						return { -- 2383
							success = false, -- 2383
							err = "Project has no Dora init entry." -- 2383
						} -- 2383
					end -- 2383
					Entry.allClear() -- 2384
					local target = Path(workDir, "init") -- 2385
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2386
					local success, err = Entry.enterEntryAsync({ -- 2387
						entryName = "Project", -- 2387
						fileName = target, -- 2387
						workDir = workDir, -- 2387
						projectRoot = workDir, -- 2387
						runKind = "project", -- 2387
						returnToEditor = req.body.returnToEditor == true -- 2387
					}) -- 2387
					if success and not err and req.body.waitForFrame == true then -- 2388
						local RunTransition = require("Script.Dev.RunTransition") -- 2389
						success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2390
					end -- 2388
					return { -- 2391
						success = success, -- 2391
						target = Path:getName(workDir), -- 2391
						err = err -- 2391
					} -- 2391
				else -- 2393
					workDir = getProjectDirFromFile(file) -- 2393
					if not workDir and Path:getExt(file) == "wasm" then -- 2394
						local parent = Path:getPath(file) -- 2395
						if Content:exist(Path(parent, "wa.mod")) then -- 2396
							workDir = parent -- 2397
						end -- 2396
					end -- 2394
				end -- 2375
				Entry.allClear() -- 2398
				file = Path:replaceExt(file, "") -- 2399
				local entry = { -- 2401
					entryName = Path:getName(file), -- 2401
					fileName = file, -- 2402
					runKind = "file" -- 2403
				} -- 2400
				if workDir then -- 2404
					entry.workDir = workDir -- 2405
					entry.projectRoot = workDir -- 2406
				end -- 2404
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2407
				local success, err = Entry.enterEntryAsync(entry) -- 2408
				if success and not err and req.body.waitForFrame == true then -- 2409
					local RunTransition = require("Script.Dev.RunTransition") -- 2410
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2411
				end -- 2409
				return { -- 2412
					success = success, -- 2412
					err = err -- 2412
				} -- 2412
			end -- 2365
		end -- 2365
	end -- 2365
	return { -- 2364
		success = false -- 2364
	} -- 2364
end) -- 2364
local _anon_func_7 = function(result) -- 2454
	if result.success then -- 2454
		return nil -- 2454
	else -- 2454
		return "PREVIEW_FAILED" -- 2454
	end -- 2454
end -- 2454
HttpServer:postSchedule("/agent/preview", function(req) -- 2414
	local releaseAgent = AgentHost.acquire() -- 2415
	local _ <close> = setmetatable({ }, { -- 2416
		__close = function() -- 2416
			return releaseAgent() -- 2416
		end -- 2416
	}) -- 2416
	do -- 2417
		local _type_0 = type(req) -- 2417
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2417
		if _tab_0 then -- 2417
			local projectRoot -- 2417
			do -- 2417
				local _obj_0 = req.body -- 2417
				local _type_1 = type(_obj_0) -- 2417
				if "table" == _type_1 or "userdata" == _type_1 then -- 2417
					projectRoot = _obj_0.projectRoot -- 2417
				end -- 2417
			end -- 2417
			if projectRoot ~= nil then -- 2417
				if not getProjectSourceRoot(projectRoot) then -- 2418
					return { -- 2418
						success = false, -- 2418
						code = "INVALID_PROJECT", -- 2418
						message = "projectRoot must be an existing absolute directory" -- 2418
					} -- 2418
				end -- 2418
				local entryFile = req.body.entry or "init.lua" -- 2419
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2420
					return { -- 2420
						success = false, -- 2420
						code = "INVALID_ENTRY", -- 2420
						message = "entry must be a non-empty project-relative path" -- 2420
					} -- 2420
				end -- 2420
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2421
					0.5 -- 2421
				} -- 2421
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2422
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2423
					return { -- 2423
						success = false, -- 2423
						code = "INVALID_QUEUE_TIMEOUT", -- 2423
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2423
					} -- 2423
				end -- 2423
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2424
				local AgentOperation = require("Agent.Tool.Operation") -- 2425
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2426
				local requestId = AgentOperation.createOperationId() -- 2427
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2428
				if not enqueued.success then -- 2429
					return { -- 2429
						success = false, -- 2429
						code = "ENTRY_QUEUE_REJECTED", -- 2429
						message = enqueued.message -- 2429
					} -- 2429
				end -- 2429
				local queuedAt = App.runningTime -- 2430
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2431
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2432
						local state = agentEntryRunQueue:get(requestId) -- 2433
						agentEntryRunQueue:cancel(requestId) -- 2434
						return { -- 2436
							success = false, -- 2436
							code = "ENTRY_QUEUE_TIMEOUT", -- 2437
							message = "timed out waiting for the Dora entry runtime", -- 2438
							requestId = requestId, -- 2439
							queuePosition = state.position -- 2440
						} -- 2435
					end -- 2432
					sleep() -- 2441
				end -- 2431
				local queueWaitSeconds = App.runningTime - queuedAt -- 2442
				local _ <close> = setmetatable({ }, { -- 2443
					__close = function() -- 2443
						return agentEntryRunQueue:release(requestId) -- 2443
					end -- 2443
				}) -- 2443
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2444
				local Entry = require("Script.Dev.Entry") -- 2445
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2447
					workDir = projectRoot, -- 2447
					operationId = requestId, -- 2448
					print = function() end -- 2449
				}, Entry) -- 2446
				local result = preview({ -- 2451
					entry = entryFile, -- 2451
					captureAtSeconds = captureAtSeconds -- 2451
				}) -- 2451
				return { -- 2453
					success = result.success, -- 2453
					code = _anon_func_7(result), -- 2454
					message = result.message, -- 2455
					requestId = requestId, -- 2456
					queueWaitSeconds = queueWaitSeconds, -- 2457
					interruptedUserRun = result.interruptedUserRun, -- 2458
					files = result.files, -- 2459
					frames = result.frames -- 2460
				} -- 2452
			end -- 2417
		end -- 2417
	end -- 2417
	return { -- 2414
		success = false, -- 2414
		message = "invalid call" -- 2414
	} -- 2414
end) -- 2414
HttpServer:postSchedule("/agent/command", function(req) -- 2462
	local releaseAgent = AgentHost.acquire() -- 2463
	local _ <close> = setmetatable({ }, { -- 2464
		__close = function() -- 2464
			return releaseAgent() -- 2464
		end -- 2464
	}) -- 2464
	do -- 2465
		local _type_0 = type(req) -- 2465
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2465
		if _tab_0 then -- 2465
			local body = req.body -- 2465
			if body ~= nil then -- 2465
				local projectRoot = body.projectRoot -- 2466
				if not getProjectSourceRoot(projectRoot) then -- 2467
					return { -- 2467
						success = false, -- 2467
						code = "INVALID_PROJECT", -- 2467
						message = "projectRoot must be an existing absolute directory" -- 2467
					} -- 2467
				end -- 2467
				local AgentValidation = require("Agent.Tool.Validation") -- 2468
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2469
				if not validated.success then -- 2470
					return { -- 2470
						success = false, -- 2470
						code = "INVALID_COMMAND", -- 2470
						message = validated.message -- 2470
					} -- 2470
				end -- 2470
				local input = validated.value -- 2471
				local AgentCommand = require("Agent.Tool.Command") -- 2472
				local result = nil -- 2473
				local failure = nil -- 2474
				local promise = AgentCommand.executeCommand({ -- 2476
					workDir = projectRoot, -- 2476
					mode = input.mode, -- 2477
					code = input.code, -- 2478
					command = input.command, -- 2479
					cwd = input.cwd, -- 2480
					timeoutSeconds = input.timeoutSeconds -- 2481
				}) -- 2475
				promise:addCallbacks((function(_, value) -- 2482
					result = value -- 2482
				end), (function(_, err) -- 2482
					failure = tostring(err) -- 2482
				end)) -- 2482
				wait(function() -- 2483
					return result ~= nil or failure ~= nil -- 2483
				end) -- 2483
				if failure then -- 2484
					return { -- 2484
						success = false, -- 2484
						code = "COMMAND_BRIDGE_FAILED", -- 2484
						message = failure -- 2484
					} -- 2484
				end -- 2484
				if not result.success then -- 2485
					result.code = "COMMAND_FAILED" -- 2486
				end -- 2485
				return result -- 2487
			end -- 2465
		end -- 2465
	end -- 2465
	return { -- 2462
		success = false, -- 2462
		code = "INVALID_COMMAND", -- 2462
		message = "invalid call" -- 2462
	} -- 2462
end) -- 2462
HttpServer:post("/run/show", function(req) -- 2489
	local Entry = require("Script.Dev.Entry") -- 2490
	local status = Entry.getCurrentEntryStatus() -- 2491
	if not (status.returnToEditor and status.runId == req.body.runId) then -- 2492
		return { -- 2492
			success = false -- 2492
		} -- 2492
	end -- 2492
	if App.webIDEEnabled then -- 2493
		emit("AppWebView", "/ide/hide", false) -- 2493
	end -- 2493
	return { -- 2494
		success = true -- 2494
	} -- 2494
end) -- 2489
HttpServer:postSchedule("/stop", function(req) -- 2496
	local Entry = require("Script.Dev.Entry") -- 2497
	if req.body and req.body.runId then -- 2498
		local status = Entry.getCurrentEntryStatus() -- 2499
		if not (status.running and status.runId == req.body.runId) then -- 2500
			return { -- 2500
				success = false -- 2500
			} -- 2500
		end -- 2500
	end -- 2498
	return { -- 2501
		success = Entry.stop() -- 2501
	} -- 2501
end) -- 2496
local minifyAsync -- 2503
minifyAsync = function(sourcePath, minifyPath) -- 2503
	if not Content:exist(sourcePath) then -- 2504
		return -- 2504
	end -- 2504
	local Entry = require("Script.Dev.Entry") -- 2505
	local errors = { } -- 2506
	local files = Entry.getAllFiles(sourcePath, { -- 2507
		"lua" -- 2507
	}, true) -- 2507
	do -- 2508
		local _accum_0 = { } -- 2508
		local _len_0 = 1 -- 2508
		for _index_0 = 1, #files do -- 2508
			local file = files[_index_0] -- 2508
			if file:sub(1, 1) ~= '.' then -- 2508
				_accum_0[_len_0] = file -- 2508
				_len_0 = _len_0 + 1 -- 2508
			end -- 2508
		end -- 2508
		files = _accum_0 -- 2508
	end -- 2508
	local paths -- 2509
	do -- 2509
		local _tbl_0 = { } -- 2509
		for _index_0 = 1, #files do -- 2509
			local file = files[_index_0] -- 2509
			_tbl_0[Path:getPath(file)] = true -- 2509
		end -- 2509
		paths = _tbl_0 -- 2509
	end -- 2509
	for path in pairs(paths) do -- 2510
		Content:mkdir(Path(minifyPath, path)) -- 2510
	end -- 2510
	local _ <close> = setmetatable({ }, { -- 2511
		__close = function() -- 2511
			package.loaded["luaminify.FormatMini"] = nil -- 2512
			package.loaded["luaminify.ParseLua"] = nil -- 2513
			package.loaded["luaminify.Scope"] = nil -- 2514
			package.loaded["luaminify.Util"] = nil -- 2515
		end -- 2511
	}) -- 2511
	local FormatMini -- 2516
	do -- 2516
		local _obj_0 = require("luaminify") -- 2516
		FormatMini = _obj_0.FormatMini -- 2516
	end -- 2516
	local fileCount = #files -- 2517
	local count = 0 -- 2518
	for _index_0 = 1, #files do -- 2519
		local file = files[_index_0] -- 2519
		thread(function() -- 2520
			local _ <close> = setmetatable({ }, { -- 2521
				__close = function() -- 2521
					count = count + 1 -- 2521
				end -- 2521
			}) -- 2521
			local input = Path(sourcePath, file) -- 2522
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2523
			if Content:exist(input) then -- 2524
				local sourceCodes = Content:loadAsync(input) -- 2525
				local res, err = FormatMini(sourceCodes) -- 2526
				if res then -- 2527
					Content:saveAsync(output, res) -- 2528
					return print("Minify " .. tostring(file)) -- 2529
				else -- 2531
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2531
				end -- 2527
			else -- 2533
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2533
			end -- 2524
		end) -- 2520
		sleep() -- 2534
	end -- 2519
	wait(function() -- 2535
		return count == fileCount -- 2535
	end) -- 2535
	if #errors > 0 then -- 2536
		print(table.concat(errors, '\n')) -- 2537
	end -- 2536
	print("Obfuscation done.") -- 2538
	return files -- 2539
end -- 2503
local zipping = false -- 2541
HttpServer:postSchedule("/zip", function(req) -- 2542
	do -- 2543
		local _type_0 = type(req) -- 2543
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2543
		if _tab_0 then -- 2543
			local path -- 2543
			do -- 2543
				local _obj_0 = req.body -- 2543
				local _type_1 = type(_obj_0) -- 2543
				if "table" == _type_1 or "userdata" == _type_1 then -- 2543
					path = _obj_0.path -- 2543
				end -- 2543
			end -- 2543
			local zipFile -- 2543
			do -- 2543
				local _obj_0 = req.body -- 2543
				local _type_1 = type(_obj_0) -- 2543
				if "table" == _type_1 or "userdata" == _type_1 then -- 2543
					zipFile = _obj_0.zipFile -- 2543
				end -- 2543
			end -- 2543
			local obfuscated -- 2543
			do -- 2543
				local _obj_0 = req.body -- 2543
				local _type_1 = type(_obj_0) -- 2543
				if "table" == _type_1 or "userdata" == _type_1 then -- 2543
					obfuscated = _obj_0.obfuscated -- 2543
				end -- 2543
			end -- 2543
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2543
				if zipping then -- 2544
					goto failed -- 2544
				end -- 2544
				zipping = true -- 2545
				local _ <close> = setmetatable({ }, { -- 2546
					__close = function() -- 2546
						zipping = false -- 2546
					end -- 2546
				}) -- 2546
				if not Content:exist(path) then -- 2547
					goto failed -- 2547
				end -- 2547
				Content:mkdir(Path:getPath(zipFile)) -- 2548
				if obfuscated then -- 2549
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2550
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2551
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2552
					Content:remove(scriptPath) -- 2553
					Content:remove(obfuscatedPath) -- 2554
					Content:remove(tempPath) -- 2555
					Content:mkdir(scriptPath) -- 2556
					Content:mkdir(obfuscatedPath) -- 2557
					Content:mkdir(tempPath) -- 2558
					if not Content:copyAsync(path, tempPath) then -- 2559
						goto failed -- 2559
					end -- 2559
					local Entry = require("Script.Dev.Entry") -- 2560
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2561
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2562
						"tl", -- 2562
						"yue", -- 2562
						"lua", -- 2562
						"ts", -- 2562
						"tsx", -- 2562
						"vs", -- 2562
						"bl", -- 2562
						"xml", -- 2562
						"wa", -- 2562
						"mod" -- 2562
					}, true) -- 2562
					for _index_0 = 1, #scriptFiles do -- 2563
						local file = scriptFiles[_index_0] -- 2563
						Content:remove(Path(tempPath, file)) -- 2564
					end -- 2563
					for _index_0 = 1, #luaFiles do -- 2565
						local file = luaFiles[_index_0] -- 2565
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2566
					end -- 2565
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2567
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2568
					end) then -- 2567
						goto failed -- 2567
					end -- 2567
					return { -- 2569
						success = true -- 2569
					} -- 2569
				else -- 2571
					local includeFile -- 2571
					includeFile = function(file) -- 2571
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2572
					end -- 2571
					do -- 2573
						local limits = req.body.previewLimits -- 2573
						if limits then -- 2573
							local count, total = 0, 0 -- 2574
							local _list_0 = Content:getAllFiles(path) -- 2575
							for _index_0 = 1, #_list_0 do -- 2575
								local file = _list_0[_index_0] -- 2575
								if not includeFile(file) then -- 2576
									goto _continue_0 -- 2576
								end -- 2576
								local size = Content:getAttr(Path(path, file)) or 0 -- 2577
								count = count + 1 -- 2578
								total = total + size -- 2579
								if count > limits.files or size > limits.single or total > limits.total then -- 2580
									return { -- 2581
										success = false, -- 2581
										limitExceeded = true -- 2581
									} -- 2581
								end -- 2580
								::_continue_0:: -- 2576
							end -- 2575
						end -- 2573
					end -- 2573
					return { -- 2582
						success = Content:zipAsync(path, zipFile, includeFile) -- 2582
					} -- 2582
				end -- 2549
			end -- 2543
		end -- 2543
	end -- 2543
	::failed:: -- 2583
	return { -- 2542
		success = false -- 2542
	} -- 2542
end) -- 2542
HttpServer:postSchedule("/unzip", function(req) -- 2585
	do -- 2586
		local _type_0 = type(req) -- 2586
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2586
		if _tab_0 then -- 2586
			local zipFile -- 2586
			do -- 2586
				local _obj_0 = req.body -- 2586
				local _type_1 = type(_obj_0) -- 2586
				if "table" == _type_1 or "userdata" == _type_1 then -- 2586
					zipFile = _obj_0.zipFile -- 2586
				end -- 2586
			end -- 2586
			local path -- 2586
			do -- 2586
				local _obj_0 = req.body -- 2586
				local _type_1 = type(_obj_0) -- 2586
				if "table" == _type_1 or "userdata" == _type_1 then -- 2586
					path = _obj_0.path -- 2586
				end -- 2586
			end -- 2586
			if zipFile ~= nil and path ~= nil then -- 2586
				return { -- 2587
					success = Content:unzipAsync(zipFile, path, function(file) -- 2587
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2588
					end) -- 2587
				} -- 2587
			end -- 2586
		end -- 2586
	end -- 2586
	return { -- 2585
		success = false -- 2585
	} -- 2585
end) -- 2585
HttpServer:post("/editing-info", function(req) -- 2590
	local Entry = require("Script.Dev.Entry") -- 2591
	local config = Entry.getConfig() -- 2592
	local _type_0 = type(req) -- 2593
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2593
	local _match_0 = false -- 2593
	if _tab_0 then -- 2593
		local editingInfo -- 2593
		do -- 2593
			local _obj_0 = req.body -- 2593
			local _type_1 = type(_obj_0) -- 2593
			if "table" == _type_1 or "userdata" == _type_1 then -- 2593
				editingInfo = _obj_0.editingInfo -- 2593
			end -- 2593
		end -- 2593
		if editingInfo ~= nil then -- 2593
			_match_0 = true -- 2593
			config.editingInfo = editingInfo -- 2594
			return { -- 2595
				success = true -- 2595
			} -- 2595
		end -- 2593
	end -- 2593
	if not _match_0 then -- 2593
		if not (config.editingInfo ~= nil) then -- 2597
			local folder -- 2598
			if App.locale:match('^zh') then -- 2598
				folder = 'zh-Hans' -- 2598
			else -- 2598
				folder = 'en' -- 2598
			end -- 2598
			config.editingInfo = json.encode({ -- 2600
				index = 0, -- 2600
				files = { -- 2602
					{ -- 2603
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2603
						title = "welcome.md" -- 2604
					} -- 2602
				} -- 2601
			}) -- 2599
		end -- 2597
		return { -- 2608
			success = true, -- 2608
			editingInfo = config.editingInfo -- 2608
		} -- 2608
	end -- 2593
end) -- 2590
HttpServer:post("/command", function(req) -- 2610
	do -- 2611
		local _type_0 = type(req) -- 2611
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2611
		if _tab_0 then -- 2611
			local code -- 2611
			do -- 2611
				local _obj_0 = req.body -- 2611
				local _type_1 = type(_obj_0) -- 2611
				if "table" == _type_1 or "userdata" == _type_1 then -- 2611
					code = _obj_0.code -- 2611
				end -- 2611
			end -- 2611
			local log -- 2611
			do -- 2611
				local _obj_0 = req.body -- 2611
				local _type_1 = type(_obj_0) -- 2611
				if "table" == _type_1 or "userdata" == _type_1 then -- 2611
					log = _obj_0.log -- 2611
				end -- 2611
			end -- 2611
			if code ~= nil and log ~= nil then -- 2611
				emit("AppCommand", code, log) -- 2612
				return { -- 2613
					success = true -- 2613
				} -- 2613
			end -- 2611
		end -- 2611
	end -- 2611
	return { -- 2610
		success = false -- 2610
	} -- 2610
end) -- 2610
HttpServer:post("/log/save", function() -- 2615
	local folder = ".download" -- 2616
	local fullLogFile = "dora_full_logs.txt" -- 2617
	local fullFolder = Path(Content.writablePath, folder) -- 2618
	Content:mkdir(fullFolder) -- 2619
	local logPath = Path(fullFolder, fullLogFile) -- 2620
	if App:saveLog(logPath) then -- 2621
		return { -- 2622
			success = true, -- 2622
			path = Path(folder, fullLogFile) -- 2622
		} -- 2622
	end -- 2621
	return { -- 2615
		success = false -- 2615
	} -- 2615
end) -- 2615
local tailLines -- 2624
tailLines = function(text, count) -- 2624
	local lines = { } -- 2625
	text = text:gsub("\r\n", "\n") -- 2626
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2627
		lines[#lines + 1] = line -- 2628
	end -- 2627
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2629
		table.remove(lines) -- 2630
	end -- 2629
	local start = math.max(1, #lines - count + 1) -- 2631
	local out = { } -- 2632
	for i = start, #lines do -- 2633
		out[#out + 1] = lines[i] -- 2634
	end -- 2633
	return table.concat(out, "\n") -- 2635
end -- 2624
HttpServer:post("/log", function(req) -- 2637
	local count = 100 -- 2638
	if req and req.body and req.body.count ~= nil then -- 2639
		count = req.body.count -- 2640
	end -- 2639
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2641
		return { -- 2642
			success = false, -- 2642
			message = "count must be a positive integer" -- 2642
		} -- 2642
	end -- 2641
	local folder = ".download" -- 2643
	local fullLogFile = "dora_full_logs.txt" -- 2644
	local fullFolder = Path(Content.writablePath, folder) -- 2645
	Content:mkdir(fullFolder) -- 2646
	local logPath = Path(fullFolder, fullLogFile) -- 2647
	if App:saveLog(logPath) then -- 2648
		local text = Content:load(logPath) -- 2649
		if text then -- 2650
			return { -- 2651
				success = true, -- 2651
				log = tailLines(text, count) -- 2651
			} -- 2651
		else -- 2653
			return { -- 2653
				success = false, -- 2653
				message = "failed to read log" -- 2653
			} -- 2653
		end -- 2650
	else -- 2655
		return { -- 2655
			success = false, -- 2655
			message = "failed to save log" -- 2655
		} -- 2655
	end -- 2648
	return { -- 2637
		success = false -- 2637
	} -- 2637
end) -- 2637
HttpServer:post("/yarn/check", function(req) -- 2657
	local yarncompile = require("yarncompile") -- 2658
	do -- 2659
		local _type_0 = type(req) -- 2659
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2659
		if _tab_0 then -- 2659
			local code -- 2659
			do -- 2659
				local _obj_0 = req.body -- 2659
				local _type_1 = type(_obj_0) -- 2659
				if "table" == _type_1 or "userdata" == _type_1 then -- 2659
					code = _obj_0.code -- 2659
				end -- 2659
			end -- 2659
			if code ~= nil then -- 2659
				local jsonObject = json.decode(code) -- 2660
				if jsonObject then -- 2660
					local errors = { } -- 2661
					local _list_0 = jsonObject.nodes -- 2662
					for _index_0 = 1, #_list_0 do -- 2662
						local node = _list_0[_index_0] -- 2662
						local title, body = node.title, node.body -- 2663
						local luaCode, err = yarncompile(body) -- 2664
						if not luaCode then -- 2664
							errors[#errors + 1] = title .. ":" .. err -- 2665
						end -- 2664
					end -- 2662
					return { -- 2666
						success = true, -- 2666
						syntaxError = table.concat(errors, "\n\n") -- 2666
					} -- 2666
				end -- 2660
			end -- 2659
		end -- 2659
	end -- 2659
	return { -- 2657
		success = false -- 2657
	} -- 2657
end) -- 2657
HttpServer:post("/yarn/check-file", function(req) -- 2668
	local yarncompile = require("yarncompile") -- 2669
	do -- 2670
		local _type_0 = type(req) -- 2670
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2670
		if _tab_0 then -- 2670
			local code -- 2670
			do -- 2670
				local _obj_0 = req.body -- 2670
				local _type_1 = type(_obj_0) -- 2670
				if "table" == _type_1 or "userdata" == _type_1 then -- 2670
					code = _obj_0.code -- 2670
				end -- 2670
			end -- 2670
			if code ~= nil then -- 2670
				local res, _, err = yarncompile(code, true) -- 2671
				if not res then -- 2671
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2672
					return { -- 2673
						success = false, -- 2673
						message = message, -- 2673
						line = line, -- 2673
						column = column, -- 2673
						node = node -- 2673
					} -- 2673
				end -- 2671
			end -- 2670
		end -- 2670
	end -- 2670
	return { -- 2668
		success = true -- 2668
	} -- 2668
end) -- 2668
getWaProjectDirFromFile = function(file) -- 2675
	local current -- 2676
	if Content:isdir(file) then -- 2676
		current = file -- 2676
	else -- 2676
		current = Path:getPath(file) -- 2676
	end -- 2676
	if current == "" then -- 2677
		return nil -- 2677
	end -- 2677
	repeat -- 2678
		local modPath = Path(current, "wa.mod") -- 2679
		if Content:exist(modPath) then -- 2680
			return current, modPath -- 2681
		end -- 2680
		local parent = Path:getPath(current) -- 2682
		if parent == "" or parent == current then -- 2683
			break -- 2683
		end -- 2683
		current = parent -- 2684
	until false -- 2678
	return nil -- 2686
end -- 2675
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2688
	do -- 2689
		local _type_0 = type(req) -- 2689
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2689
		if _tab_0 then -- 2689
			local path -- 2689
			do -- 2689
				local _obj_0 = req.body -- 2689
				local _type_1 = type(_obj_0) -- 2689
				if "table" == _type_1 or "userdata" == _type_1 then -- 2689
					path = _obj_0.path -- 2689
				end -- 2689
			end -- 2689
			if path ~= nil then -- 2689
				local projDir = getWaProjectDirFromFile(path) -- 2690
				if projDir then -- 2690
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2691
					if not Content:exist(sourceDoraPath) then -- 2692
						return { -- 2693
							success = false, -- 2693
							message = "missing dora template" -- 2693
						} -- 2693
					end -- 2692
					local targetVendorPath = Path(projDir, "vendor") -- 2694
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2695
					if not Content:exist(targetVendorPath) then -- 2696
						if not Content:mkdir(targetVendorPath) then -- 2697
							return { -- 2698
								success = false, -- 2698
								message = "failed to create vendor folder" -- 2698
							} -- 2698
						end -- 2697
					elseif not Content:isdir(targetVendorPath) then -- 2699
						return { -- 2700
							success = false, -- 2700
							message = "vendor path is not a folder" -- 2700
						} -- 2700
					end -- 2696
					if Content:exist(targetDoraPath) then -- 2701
						if not Content:remove(targetDoraPath) then -- 2702
							return { -- 2703
								success = false, -- 2703
								message = "failed to remove old dora" -- 2703
							} -- 2703
						end -- 2702
					end -- 2701
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2704
						return { -- 2705
							success = false, -- 2705
							message = "failed to copy dora" -- 2705
						} -- 2705
					end -- 2704
					return { -- 2706
						success = true -- 2706
					} -- 2706
				else -- 2708
					return { -- 2708
						success = false, -- 2708
						message = 'Wa file needs a project' -- 2708
					} -- 2708
				end -- 2690
			end -- 2689
		end -- 2689
	end -- 2689
	return { -- 2688
		success = false, -- 2688
		message = "invalid call" -- 2688
	} -- 2688
end) -- 2688
HttpServer:postSchedule("/wa/build", function(req) -- 2710
	do -- 2711
		local _type_0 = type(req) -- 2711
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2711
		if _tab_0 then -- 2711
			local path -- 2711
			do -- 2711
				local _obj_0 = req.body -- 2711
				local _type_1 = type(_obj_0) -- 2711
				if "table" == _type_1 or "userdata" == _type_1 then -- 2711
					path = _obj_0.path -- 2711
				end -- 2711
			end -- 2711
			if path ~= nil then -- 2711
				local projDir = getWaProjectDirFromFile(path) -- 2712
				if projDir then -- 2712
					local message = Wasm:buildWaAsync(projDir) -- 2713
					if message == "" then -- 2714
						return { -- 2715
							success = true -- 2715
						} -- 2715
					else -- 2717
						return { -- 2717
							success = false, -- 2717
							message = message -- 2717
						} -- 2717
					end -- 2714
				else -- 2719
					return { -- 2719
						success = false, -- 2719
						message = 'Wa file needs a project' -- 2719
					} -- 2719
				end -- 2712
			end -- 2711
		end -- 2711
	end -- 2711
	return { -- 2720
		success = false, -- 2720
		message = 'failed to build' -- 2720
	} -- 2720
end) -- 2710
HttpServer:postSchedule("/wa/format", function(req) -- 2722
	do -- 2723
		local _type_0 = type(req) -- 2723
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2723
		if _tab_0 then -- 2723
			local file -- 2723
			do -- 2723
				local _obj_0 = req.body -- 2723
				local _type_1 = type(_obj_0) -- 2723
				if "table" == _type_1 or "userdata" == _type_1 then -- 2723
					file = _obj_0.file -- 2723
				end -- 2723
			end -- 2723
			if file ~= nil then -- 2723
				local code = Wasm:formatWaAsync(file) -- 2724
				if code == "" then -- 2725
					return { -- 2726
						success = false -- 2726
					} -- 2726
				else -- 2728
					return { -- 2728
						success = true, -- 2728
						code = code -- 2728
					} -- 2728
				end -- 2725
			end -- 2723
		end -- 2723
	end -- 2723
	return { -- 2729
		success = false -- 2729
	} -- 2729
end) -- 2722
HttpServer:postSchedule("/wa/create", function(req) -- 2731
	do -- 2732
		local _type_0 = type(req) -- 2732
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2732
		if _tab_0 then -- 2732
			local path -- 2732
			do -- 2732
				local _obj_0 = req.body -- 2732
				local _type_1 = type(_obj_0) -- 2732
				if "table" == _type_1 or "userdata" == _type_1 then -- 2732
					path = _obj_0.path -- 2732
				end -- 2732
			end -- 2732
			if path ~= nil then -- 2732
				if not Content:exist(Path:getPath(path)) then -- 2733
					return { -- 2734
						success = false, -- 2734
						message = "target path not existed" -- 2734
					} -- 2734
				end -- 2733
				if Content:exist(path) then -- 2735
					return { -- 2736
						success = false, -- 2736
						message = "target project folder existed" -- 2736
					} -- 2736
				end -- 2735
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2737
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2738
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2739
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2740
					return { -- 2743
						success = false, -- 2743
						message = "missing template project" -- 2743
					} -- 2743
				end -- 2740
				if not Content:mkdir(path) then -- 2744
					return { -- 2745
						success = false, -- 2745
						message = "failed to create project folder" -- 2745
					} -- 2745
				end -- 2744
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2746
					Content:remove(path) -- 2747
					return { -- 2748
						success = false, -- 2748
						message = "failed to copy template" -- 2748
					} -- 2748
				end -- 2746
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2749
					Content:remove(path) -- 2750
					return { -- 2751
						success = false, -- 2751
						message = "failed to copy template" -- 2751
					} -- 2751
				end -- 2749
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2752
					Content:remove(path) -- 2753
					return { -- 2754
						success = false, -- 2754
						message = "failed to copy template" -- 2754
					} -- 2754
				end -- 2752
				return { -- 2755
					success = true -- 2755
				} -- 2755
			end -- 2732
		end -- 2732
	end -- 2732
	return { -- 2731
		success = false, -- 2731
		message = "invalid call" -- 2731
	} -- 2731
end) -- 2731
local tsSnapshotGlobs = { -- 2758
	"**/*.ts", -- 2758
	"**/*.tsx", -- 2759
	"**/*.lua", -- 2760
	"!**/.*/**", -- 2761
	"!**/node_modules/**", -- 2762
	"!**/CMakeFiles/**" -- 2763
} -- 2757
local compilerDeclarationRoot -- 2765
compilerDeclarationRoot = function() -- 2765
	local locale -- 2766
	if App.locale:match('^zh') then -- 2766
		locale = 'zh-Hans' -- 2766
	else -- 2766
		locale = 'en' -- 2766
	end -- 2766
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2767
end -- 2765
local compilerDefaultLib -- 2769
compilerDefaultLib = function() -- 2769
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2769
end -- 2769
local _anon_func_8 = function(file) -- 2806
	local _val_0 = Path:getExt(file) -- 2806
	return "ts" == _val_0 or "tsx" == _val_0 -- 2806
end -- 2806
local collectTSVirtualFiles -- 2771
collectTSVirtualFiles = function(sourceRoot) -- 2771
	local files = { } -- 2772
	local seen = { } -- 2773
	local loaded = { } -- 2774
	local sliceStarted = App.runningTime -- 2777
	local addFile -- 2778
	addFile = function(file, moduleName, virtualFile) -- 2778
		if moduleName == nil then -- 2778
			moduleName = nil -- 2778
		end -- 2778
		if virtualFile == nil then -- 2778
			virtualFile = nil -- 2778
		end -- 2778
		local targetFile = virtualFile or file -- 2779
		do -- 2780
			local entry = seen[targetFile] -- 2780
			if entry then -- 2780
				if moduleName and moduleName ~= "" then -- 2781
					entry.moduleName = moduleName -- 2781
				end -- 2781
				return -- 2782
			end -- 2780
		end -- 2780
		if App.runningTime - sliceStarted >= 0.004 then -- 2783
			sleep() -- 2784
			sliceStarted = App.runningTime -- 2785
		end -- 2783
		if loaded[file] == nil then -- 2786
			loaded[file] = Content:load(file) or false -- 2787
		end -- 2786
		local content = loaded[file] -- 2788
		if content then -- 2788
			local entry = { -- 2789
				file = targetFile, -- 2789
				content = content -- 2789
			} -- 2789
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2790
				entry.sourcePath = file -- 2790
			end -- 2790
			if moduleName and moduleName ~= "" then -- 2791
				entry.moduleName = moduleName -- 2791
			end -- 2791
			seen[targetFile] = entry -- 2792
			files[#files + 1] = entry -- 2793
		end -- 2788
	end -- 2778
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2794
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2795
		local builtinPrefix -- 2797
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2797
			builtinPrefix = "Script/" -- 2798
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2799
			builtinPrefix = "" -- 2800
		else -- 2802
			builtinPrefix = nil -- 2802
		end -- 2797
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2803
		for _index_0 = 1, #_list_0 do -- 2803
			local subFile = _list_0[_index_0] -- 2803
			local file = Path(sourceRoot, subFile) -- 2804
			local moduleName = nil -- 2805
			if builtinPrefix and _anon_func_8(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2806
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2807
				if relative then -- 2807
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2808
				end -- 2807
			end -- 2806
			addFile(file, moduleName) -- 2809
		end -- 2803
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2810
		if Content:isdir(libraryRoot) then -- 2811
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2812
			for _index_0 = 1, #_list_1 do -- 2812
				local subFile = _list_1[_index_0] -- 2812
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2813
			end -- 2812
		end -- 2811
	end -- 2794
	local _list_0 = { -- 2814
		"Dev", -- 2814
		"Tools" -- 2814
	} -- 2814
	for _index_0 = 1, #_list_0 do -- 2814
		local namespace = _list_0[_index_0] -- 2814
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2815
		if Content:isdir(builtinRoot) then -- 2816
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2817
			for _index_1 = 1, #_list_1 do -- 2817
				local subFile = _list_1[_index_1] -- 2817
				local file = Path(builtinRoot, subFile) -- 2818
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2819
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2820
			end -- 2817
		end -- 2816
	end -- 2814
	local declarationRoot = compilerDeclarationRoot() -- 2821
	local _list_1 = Content:getFiles(declarationRoot) -- 2822
	for _index_0 = 1, #_list_1 do -- 2822
		local file = _list_1[_index_0] -- 2822
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2823
			local fullPath = Path(declarationRoot, file) -- 2824
			local moduleName = Path:getName(Path:getName(file)) -- 2825
			addFile(fullPath, moduleName) -- 2826
		end -- 2823
	end -- 2822
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2827
	local lualibBundleTarget -- 2828
	if sourceRoot then -- 2828
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2828
	else -- 2828
		lualibBundleTarget = "lualib_bundle.lua" -- 2828
	end -- 2828
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2829
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2830
	local _list_2 = Content:getFiles(lualibRoot) -- 2831
	for _index_0 = 1, #_list_2 do -- 2831
		local file = _list_2[_index_0] -- 2831
		if Path:getExt(file) == "lua" then -- 2832
			local virtualFile -- 2833
			if sourceRoot then -- 2833
				virtualFile = Path(sourceRoot, "lualib", file) -- 2833
			else -- 2833
				virtualFile = Path("lualib", file) -- 2833
			end -- 2833
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2834
		end -- 2832
	end -- 2831
	return files -- 2835
end -- 2771
local supportsCompilerWebView -- 2837
supportsCompilerWebView = function() -- 2837
	local _val_0 = App.platform -- 2837
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2837
end -- 2837
local projectCompilerScriptRoot -- 2838
projectCompilerScriptRoot = function(sourceRoot) -- 2838
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2839
		return nil -- 2839
	end -- 2839
	return GetProjectScriptRoot(sourceRoot) -- 2840
end -- 2838
local _anon_func_9 = function(file) -- 2844
	local _val_0 = Path:getExt(file) -- 2844
	return "ts" == _val_0 or "tsx" == _val_0 -- 2844
end -- 2844
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2842
	do -- 2843
		local _type_0 = type(req) -- 2843
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2843
		if _tab_0 then -- 2843
			local file -- 2843
			do -- 2843
				local _obj_0 = req.body -- 2843
				local _type_1 = type(_obj_0) -- 2843
				if "table" == _type_1 or "userdata" == _type_1 then -- 2843
					file = _obj_0.file -- 2843
				end -- 2843
			end -- 2843
			if file ~= nil then -- 2843
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_9(file)) then -- 2844
					return invalidArguments -- 2844
				end -- 2844
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2845
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2846
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2847
					return invalidArguments -- 2847
				end -- 2847
				return { -- 2849
					success = true, -- 2849
					projectRoot = snapshotRoot, -- 2850
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2851
					files = collectTSVirtualFiles(snapshotRoot), -- 2852
					assetPath = Content.assetPath, -- 2853
					defaultLibFileName = compilerDefaultLib() -- 2854
				} -- 2848
			end -- 2843
		end -- 2843
	end -- 2843
	return invalidArguments -- 2842
end) -- 2842
local webIDECompilerReady = false -- 2856
local webIDEConnectionGeneration = 0 -- 2857
local tsProbeId = 0 -- 2858
local probeWebIDECompiler -- 2860
probeWebIDECompiler = function(isCancelled) -- 2860
	if HttpServer.wsConnectionCount == 0 then -- 2861
		return false -- 2861
	end -- 2861
	tsProbeId = tsProbeId + 1 -- 2862
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2863
	local generation = webIDEConnectionGeneration -- 2864
	local done, ready = false, false -- 2865
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2866
	local listener = Node() -- 2867
	listener:gslot("AppWS", function(event) -- 2868
		if event.type == "Receive" then -- 2869
			local res = json.decode(event.msg) -- 2870
			if res then -- 2870
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2871
					responses = responses + 1 -- 2872
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2873
					done = ready or responses >= expectedResponses -- 2874
				end -- 2871
			end -- 2870
		end -- 2869
	end) -- 2868
	emit("AppWS", "Send", json.encode({ -- 2875
		name = "TranspileTSProbe", -- 2875
		id = requestId -- 2875
	})) -- 2875
	local deadline = App.runningTime + 5 -- 2876
	wait(function() -- 2877
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2877
	end) -- 2877
	listener:removeFromParent() -- 2878
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2879
	if generation == webIDEConnectionGeneration then -- 2880
		webIDECompilerReady = ready -- 2880
	end -- 2880
	return ready -- 2881
end -- 2860
local compilerConnectionListener = Node() -- 2883
compilerConnectionListener:addTo(Director.systemUI) -- 2885
local _anon_func_10 = function(event) -- 2887
	local _val_0 = event.type -- 2887
	return "Open" == _val_0 or "Close" == _val_0 -- 2887
end -- 2887
compilerConnectionListener:gslot("AppWS", function(event) -- 2886
	if _anon_func_10(event) then -- 2887
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2888
		webIDECompilerReady = false -- 2889
		if HttpServer.wsConnectionCount > 0 then -- 2890
			return thread(function() -- 2891
				return probeWebIDECompiler() -- 2891
			end) -- 2891
		end -- 2890
	end -- 2887
end) -- 2886
local _anon_func_11 = function(res) -- 2959
	if res.success then -- 2959
		return "tool" -- 2959
	else -- 2959
		return res.failureKind -- 2959
	end -- 2959
end -- 2959
local transpileTSFileWithWebIDE -- 2893
do -- 2893
	local tsBuildRequestId = 0 -- 2894
	local webIDECompilerJobs = { } -- 2895
	local snapshotIds = setmetatable({ }, { -- 2896
		__mode = "k" -- 2896
	}) -- 2896
	local previousSnapshot = nil -- 2897
	local packFiles -- 2898
	packFiles = function(files, base) -- 2898
		local contents, contentIds, entries = { }, { }, { } -- 2899
		for _index_0 = 1, #files do -- 2900
			local entry = files[_index_0] -- 2900
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2901
			if base and base[file] == content then -- 2902
				entries[#entries + 1] = { -- 2903
					file = file, -- 2903
					moduleName = moduleName, -- 2903
					sourcePath = sourcePath, -- 2903
					unchanged = true -- 2903
				} -- 2903
				goto _continue_0 -- 2904
			end -- 2902
			local index = contentIds[content] -- 2905
			if not index then -- 2906
				index = #contents + 1 -- 2907
				contents[index] = content -- 2908
				contentIds[content] = index -- 2909
			end -- 2906
			entries[#entries + 1] = { -- 2910
				file = file, -- 2910
				moduleName = moduleName, -- 2910
				sourcePath = sourcePath, -- 2910
				index = index -- 2910
			} -- 2910
			::_continue_0:: -- 2901
		end -- 2900
		return { -- 2911
			contents = contents, -- 2911
			entries = entries -- 2911
		} -- 2911
	end -- 2898
	HttpServer:post("/ts/compiler-job", function(req) -- 2913
		do -- 2914
			local _type_0 = type(req) -- 2914
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2914
			if _tab_0 then -- 2914
				local id -- 2914
				do -- 2914
					local _obj_0 = req.body -- 2914
					local _type_1 = type(_obj_0) -- 2914
					if "table" == _type_1 or "userdata" == _type_1 then -- 2914
						id = _obj_0.id -- 2914
					end -- 2914
				end -- 2914
				if id ~= nil then -- 2914
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2915
					if job then -- 2915
						if not (req.body.packed == true) then -- 2916
							return job -- 2916
						end -- 2916
						local response = { } -- 2917
						for key, value in pairs(job) do -- 2918
							if not (key == "files") then -- 2919
								response[key] = value -- 2919
							end -- 2919
						end -- 2918
						local base = nil -- 2920
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2921
							base = previousSnapshot -- 2922
						end -- 2921
						response.packedFiles = packFiles(job.files, base and base.files) -- 2923
						response.packedFiles.baseId = base and base.id -- 2924
						local byPath = { } -- 2925
						local _list_0 = job.files -- 2926
						for _index_0 = 1, #_list_0 do -- 2926
							local entry = _list_0[_index_0] -- 2926
							byPath[entry.file] = entry.content -- 2927
						end -- 2926
						previousSnapshot = { -- 2928
							id = snapshotIds[job.files], -- 2928
							root = job.projectRoot, -- 2928
							files = byPath -- 2928
						} -- 2928
						return response -- 2929
					end -- 2915
				end -- 2914
			end -- 2914
		end -- 2914
		return { -- 2913
			success = false, -- 2913
			message = "TypeScript compiler job expired" -- 2913
		} -- 2913
	end) -- 2913
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2930
		if not probeWebIDECompiler(isCancelled) then -- 2931
			if isCancelled and isCancelled() then -- 2932
				return { -- 2933
					success = false, -- 2933
					file = file, -- 2933
					message = "build canceled", -- 2933
					interrupted = true -- 2933
				} -- 2933
			end -- 2932
			return { -- 2934
				success = false, -- 2934
				file = file, -- 2934
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2934
				failureKind = "tool" -- 2934
			} -- 2934
		end -- 2931
		tsBuildRequestId = tsBuildRequestId + 1 -- 2935
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2936
		snapshotIds[files] = snapshotIds[files] or requestId -- 2937
		local done = false -- 2938
		local result = nil -- 2939
		local phase = "receiving the source snapshot" -- 2940
		local deadline = App.runningTime + 90 -- 2941
		webIDECompilerJobs[requestId] = { -- 2942
			success = true, -- 2942
			file = file, -- 2942
			content = content, -- 2942
			projectRoot = sourceRoot, -- 2942
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2942
			files = files, -- 2942
			assetPath = Content.assetPath, -- 2942
			defaultLibFileName = compilerDefaultLib() -- 2942
		} -- 2942
		local _ <close> = setmetatable({ }, { -- 2943
			__close = function() -- 2943
				webIDECompilerJobs[requestId] = nil -- 2943
			end -- 2943
		}) -- 2943
		local listener = Node() -- 2944
		listener:gslot("AppWS", function(event) -- 2945
			if event.type == "Receive" then -- 2946
				local res = json.decode(event.msg) -- 2947
				if res then -- 2947
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2948
						phase = "compiling TypeScript" -- 2949
						deadline = App.runningTime + 30 -- 2950
					end -- 2948
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2951
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2952
							local luaFile = Path:replaceExt(file, "lua") -- 2953
							if Content:save(luaFile, res.luaCode) then -- 2954
								result = { -- 2955
									success = true, -- 2955
									file = file -- 2955
								} -- 2955
							else -- 2957
								result = { -- 2957
									success = false, -- 2957
									file = file, -- 2957
									message = "failed to save " .. tostring(luaFile) -- 2957
								} -- 2957
							end -- 2954
						else -- 2959
							result = { -- 2959
								success = false, -- 2959
								file = file, -- 2959
								message = res.message or "Compiler returned no Lua output", -- 2959
								failureKind = _anon_func_11(res) -- 2959
							} -- 2959
						end -- 2952
						done = true -- 2960
					end -- 2951
				end -- 2947
			end -- 2946
		end) -- 2945
		emit("AppWS", "Send", json.encode({ -- 2961
			name = "TranspileTS", -- 2961
			id = requestId, -- 2961
			snapshotViaHttp = true, -- 2961
			snapshotId = snapshotIds[files], -- 2961
			file = file -- 2961
		})) -- 2961
		wait(function() -- 2962
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2962
		end) -- 2962
		listener:removeFromParent() -- 2963
		if not done then -- 2964
			webIDECompilerReady = false -- 2965
			if isCancelled and isCancelled() then -- 2966
				return { -- 2967
					success = false, -- 2967
					file = file, -- 2967
					message = "build canceled", -- 2967
					interrupted = true -- 2967
				} -- 2967
			end -- 2966
			local message -- 2968
			if HttpServer.wsConnectionCount == 0 then -- 2968
				message = "Web IDE disconnected during TypeScript build" -- 2969
			else -- 2971
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2971
			end -- 2968
			return { -- 2972
				success = false, -- 2972
				file = file, -- 2972
				message = message, -- 2972
				failureKind = "tool" -- 2972
			} -- 2972
		end -- 2964
		return result -- 2973
	end -- 2930
end -- 2893
local compilerReadyTimeout <const> = 15 -- 2975
local compilerBuildTimeout <const> = 30 -- 2976
local compilerIdleCloseSeconds <const> = 8 -- 2977
local compilerReady = false -- 2978
local compilerRequested = false -- 2979
local compilerFailure = nil -- 2980
local compilerUsers = 0 -- 2981
local compilerCloseGeneration = 0 -- 2982
local compilerJobId = 0 -- 2983
local compilerJobs = { } -- 2984
local compilerResults = { } -- 2985
local compilerInFlight = { } -- 2986
HttpServer:post("/compiler/ready", function() -- 2988
	if not compilerRequested then -- 2989
		return { -- 2989
			success = false -- 2989
		} -- 2989
	end -- 2989
	compilerReady = true -- 2990
	return { -- 2991
		success = true -- 2991
	} -- 2991
end) -- 2988
HttpServer:post("/compiler/failure", function(req) -- 2993
	if not compilerRequested then -- 2994
		return { -- 2994
			success = false -- 2994
		} -- 2994
	end -- 2994
	do -- 2995
		local _type_0 = type(req) -- 2995
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2995
		if _tab_0 then -- 2995
			local message -- 2995
			do -- 2995
				local _obj_0 = req.body -- 2995
				local _type_1 = type(_obj_0) -- 2995
				if "table" == _type_1 or "userdata" == _type_1 then -- 2995
					message = _obj_0.message -- 2995
				end -- 2995
			end -- 2995
			if message ~= nil then -- 2995
				if type(message) == "string" then -- 2996
					compilerFailure = message -- 2997
					compilerReady = false -- 2998
					return { -- 2999
						success = true -- 2999
					} -- 2999
				end -- 2996
			end -- 2995
		end -- 2995
	end -- 2995
	return { -- 2993
		success = false -- 2993
	} -- 2993
end) -- 2993
HttpServer:postSchedule("/compiler/poll", function() -- 3001
	if not compilerRequested then -- 3002
		return { -- 3002
			success = false -- 3002
		} -- 3002
	end -- 3002
	compilerReady = true -- 3003
	local deadline = App.runningTime + 5 -- 3004
	wait(function() -- 3005
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3005
	end) -- 3005
	if not (compilerRequested and not compilerFailure) then -- 3006
		return { -- 3006
			success = false -- 3006
		} -- 3006
	end -- 3006
	local job = table.remove(compilerJobs, 1) -- 3007
	if job then -- 3008
		compilerInFlight[job.id] = true -- 3009
	end -- 3008
	return { -- 3010
		success = true, -- 3010
		job = job -- 3010
	} -- 3010
end) -- 3001
HttpServer:post("/compiler/result", function(req) -- 3012
	do -- 3013
		local _type_0 = type(req) -- 3013
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3013
		if _tab_0 then -- 3013
			local body = req.body -- 3013
			if body ~= nil then -- 3013
				local id = body.id -- 3014
				if not (id and compilerInFlight[id]) then -- 3015
					return { -- 3015
						success = false, -- 3015
						message = "invalid compiler job" -- 3015
					} -- 3015
				end -- 3015
				compilerInFlight[id] = nil -- 3016
				compilerResults[id] = body -- 3017
				return { -- 3018
					success = true -- 3018
				} -- 3018
			end -- 3013
		end -- 3013
	end -- 3013
	return { -- 3012
		success = false -- 3012
	} -- 3012
end) -- 3012
local acquireCompiler -- 3020
acquireCompiler = function() -- 3020
	compilerUsers = compilerUsers + 1 -- 3021
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3022
	if not compilerRequested then -- 3023
		compilerRequested = true -- 3024
		compilerReady = false -- 3025
		compilerFailure = nil -- 3026
		return emit("AppWebView", "/compiler.html", true) -- 3027
	end -- 3023
end -- 3020
local releaseCompiler -- 3029
releaseCompiler = function() -- 3029
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3030
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3031
	if not (compilerUsers == 0) then -- 3032
		return -- 3032
	end -- 3032
	local closeGeneration = compilerCloseGeneration -- 3033
	return thread(function() -- 3034
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3035
		wait(function() -- 3036
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3037
		end) -- 3036
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3042
			compilerRequested = false -- 3043
			compilerReady = false -- 3044
			return emit("AppWebView", "/compiler.html", false) -- 3045
		end -- 3042
	end) -- 3034
end -- 3029
local removeCompilerJob -- 3047
removeCompilerJob = function(id) -- 3047
	for index = #compilerJobs, 1, -1 do -- 3048
		if compilerJobs[index].id == id then -- 3049
			table.remove(compilerJobs, index) -- 3050
		end -- 3049
	end -- 3048
	compilerInFlight[id] = nil -- 3051
	compilerResults[id] = nil -- 3052
end -- 3047
local transpileTSFileWithCompiler -- 3054
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3054
	acquireCompiler() -- 3055
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3056
	wait(function() -- 3057
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3057
	end) -- 3057
	if not compilerReady then -- 3058
		releaseCompiler() -- 3059
		if isCancelled and isCancelled() then -- 3060
			return { -- 3061
				success = false, -- 3061
				file = file, -- 3061
				message = "build canceled", -- 3061
				interrupted = true -- 3061
			} -- 3061
		end -- 3060
		return { -- 3062
			success = false, -- 3062
			file = file, -- 3062
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3062
			failureKind = "tool" -- 3062
		} -- 3062
	end -- 3058
	compilerJobId = compilerJobId + 1 -- 3063
	local jobId = compilerJobId -- 3064
	compilerJobs[#compilerJobs + 1] = { -- 3066
		id = jobId, -- 3066
		file = file, -- 3067
		content = content, -- 3068
		projectRoot = sourceRoot, -- 3069
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3070
		files = files, -- 3071
		assetPath = Content.assetPath, -- 3072
		defaultLibFileName = compilerDefaultLib() -- 3073
	} -- 3065
	local deadline = App.runningTime + compilerBuildTimeout -- 3074
	wait(function() -- 3075
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3075
	end) -- 3075
	local response = compilerResults[jobId] -- 3076
	removeCompilerJob(jobId) -- 3077
	releaseCompiler() -- 3078
	if not response then -- 3079
		if isCancelled and isCancelled() then -- 3080
			return { -- 3081
				success = false, -- 3081
				file = file, -- 3081
				message = "build canceled", -- 3081
				interrupted = true -- 3081
			} -- 3081
		end -- 3080
		return { -- 3082
			success = false, -- 3082
			file = file, -- 3082
			message = compilerFailure or "TypeScript transpile timed out", -- 3082
			failureKind = "tool" -- 3082
		} -- 3082
	end -- 3079
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3083
		local luaFile = Path:replaceExt(file, "lua") -- 3084
		if Content:save(luaFile, response.luaCode) then -- 3085
			return { -- 3086
				success = true, -- 3086
				file = file -- 3086
			} -- 3086
		end -- 3085
		return { -- 3087
			success = false, -- 3087
			file = file, -- 3087
			message = "failed to save " .. tostring(luaFile) -- 3087
		} -- 3087
	end -- 3083
	return { -- 3088
		success = false, -- 3088
		file = file, -- 3088
		message = response.message or "TypeScript transpile failed" -- 3088
	} -- 3088
end -- 3054
local compilerFailureListener = Node() -- 3090
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3091
	compilerFailure = message -- 3092
	compilerReady = false -- 3093
end) -- 3091
local transpileTSFile -- 3095
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3095
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3096
	files = files or collectTSVirtualFiles(sourceRoot) -- 3097
	if HttpServer.wsConnectionCount > 0 then -- 3098
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3099
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3100
			return result -- 3100
		end -- 3100
		webIDECompilerReady = false -- 3101
	end -- 3098
	if supportsCompilerWebView() then -- 3102
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3103
	end -- 3102
	return { -- 3104
		success = false, -- 3104
		file = file, -- 3104
		message = "Web IDE compiler not connected", -- 3104
		failureKind = "tool" -- 3104
	} -- 3104
end -- 3095
local buildTypeScriptFiles -- 3106
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3106
	local messages = { } -- 3107
	local recordResult -- 3108
	recordResult = function(result) -- 3108
		messages[#messages + 1] = result -- 3109
		if onResult then -- 3110
			return onResult(result) -- 3110
		end -- 3110
	end -- 3108
	local fileData = { } -- 3111
	for _index_0 = 1, #files do -- 3112
		local file = files[_index_0] -- 3112
		if "d" == Path:getExt(Path:getName(file)) then -- 3113
			goto _continue_0 -- 3113
		end -- 3113
		local content = Content:load(file) -- 3114
		if content then -- 3114
			if content:match("^%s*<%?xml") then -- 3115
				goto _continue_0 -- 3115
			end -- 3115
			fileData[file] = content -- 3116
			emit("AppWS", "Send", json.encode({ -- 3117
				name = "UpdateFile", -- 3117
				file = file, -- 3117
				exists = true, -- 3117
				content = content, -- 3117
				projectRoot = sourceRoot -- 3117
			})) -- 3117
		else -- 3119
			recordResult({ -- 3119
				success = false, -- 3119
				file = file, -- 3119
				message = "failed to read file" -- 3119
			}) -- 3119
		end -- 3114
		::_continue_0:: -- 3113
	end -- 3112
	if next(fileData) then -- 3120
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3121
		for file, content in pairs(fileData) do -- 3122
			if isCancelled and isCancelled() then -- 3123
				break -- 3123
			end -- 3123
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3124
		end -- 3122
	end -- 3120
	return messages -- 3125
end -- 3106
local _anon_func_12 = function(message, title) -- 3134
	if message then -- 3134
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3134
	else -- 3134
		return "Failed to build " .. tostring(title) -- 3134
	end -- 3134
end -- 3134
local logTypeScriptBuildResult -- 3127
logTypeScriptBuildResult = function(result) -- 3127
	local file = result.file -- 3128
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3129
	if result.success then -- 3130
		return Log("Info", "Built " .. tostring(title)) -- 3131
	else -- 3133
		local message = result.message -- 3133
		return Log("Error", _anon_func_12(message, title)) -- 3134
	end -- 3130
end -- 3127
local buildTypeScriptBatchWithLog -- 3136
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3136
	if #files == 0 then -- 3137
		return { } -- 3137
	end -- 3137
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3138
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3139
end -- 3136
local _anon_func_13 = function(getProjectDirFromFile, isDir, path) -- 3153
	if isDir then -- 3153
		return path -- 3153
	else -- 3153
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3153
	end -- 3153
end -- 3153
local _anon_func_14 = function(path) -- 3156
	local _val_0 = Path:getExt(path) -- 3156
	return "ts" == _val_0 or "tsx" == _val_0 -- 3156
end -- 3156
local _anon_func_15 = function(file) -- 3161
	local _val_0 = Path:getExt(file) -- 3161
	return "ts" == _val_0 or "tsx" == _val_0 -- 3161
end -- 3161
local _anon_func_16 = function(file) -- 3167
	local _val_0 = Path:getExt(file) -- 3167
	return "ts" == _val_0 or "tsx" == _val_0 -- 3167
end -- 3167
HttpServer:postSchedule("/ts/build", function(req) -- 3141
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3142
	local buildSucceeded = false -- 3143
	local _ <close> = setmetatable({ }, { -- 3144
		__close = function() -- 3144
			return finishUpdate(buildSucceeded) -- 3144
		end -- 3144
	}) -- 3144
	do -- 3145
		local _type_0 = type(req) -- 3145
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3145
		if _tab_0 then -- 3145
			local path -- 3145
			do -- 3145
				local _obj_0 = req.body -- 3145
				local _type_1 = type(_obj_0) -- 3145
				if "table" == _type_1 or "userdata" == _type_1 then -- 3145
					path = _obj_0.path -- 3145
				end -- 3145
			end -- 3145
			if path ~= nil then -- 3145
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3146
					return { -- 3147
						success = false, -- 3147
						message = "Web IDE not connected" -- 3147
					} -- 3147
				end -- 3146
				local projectRoot = req.body.projectRoot -- 3148
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3149
				if not Content:exist(path) then -- 3150
					return { -- 3151
						success = false, -- 3151
						message = "path not existed" -- 3151
					} -- 3151
				end -- 3150
				local isDir = Content:isdir(path) -- 3152
				sourceRoot = sourceRoot or _anon_func_13(getProjectDirFromFile, isDir, path) -- 3153
				local messages = { } -- 3154
				if not isDir then -- 3155
					if not (_anon_func_14(path)) then -- 3156
						return { -- 3156
							success = false, -- 3156
							message = "expecting a TypeScript file" -- 3156
						} -- 3156
					end -- 3156
					messages = buildTypeScriptFiles({ -- 3157
						path -- 3157
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3157
				else -- 3158
					local selected = req.body.files -- 3158
					if selected then -- 3158
						if not (type(selected) == "table") then -- 3159
							return { -- 3159
								success = false, -- 3159
								message = "invalid TypeScript targets" -- 3159
							} -- 3159
						end -- 3159
						for _index_0 = 1, #selected do -- 3160
							local file = selected[_index_0] -- 3160
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_15(file)) then -- 3161
								return { -- 3162
									success = false, -- 3162
									message = "TypeScript target must be inside the build directory" -- 3162
								} -- 3162
							end -- 3161
						end -- 3160
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3163
					else -- 3165
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3165
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3166
							"!**/.*/**" -- 3166
						}) -- 3166
						for _index_0 = 1, #_list_0 do -- 3166
							local unit = _list_0[_index_0] -- 3166
							local files -- 3167
							do -- 3167
								local _accum_0 = { } -- 3167
								local _len_0 = 1 -- 3167
								local _list_1 = unit.files -- 3167
								for _index_1 = 1, #_list_1 do -- 3167
									local file = _list_1[_index_1] -- 3167
									if _anon_func_16(file) then -- 3167
										_accum_0[_len_0] = file -- 3167
										_len_0 = _len_0 + 1 -- 3167
									end -- 3167
								end -- 3167
								files = _accum_0 -- 3167
							end -- 3167
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3168
							for _index_1 = 1, #_list_1 do -- 3168
								local result = _list_1[_index_1] -- 3168
								messages[#messages + 1] = result -- 3169
							end -- 3168
						end -- 3166
					end -- 3158
				end -- 3155
				local success = true -- 3170
				for _index_0 = 1, #messages do -- 3171
					local item = messages[_index_0] -- 3171
					if not item.success then -- 3172
						success = false -- 3173
					end -- 3172
				end -- 3171
				local message = nil -- 3174
				if not success then -- 3175
					message = "TypeScript compilation failed" -- 3175
				end -- 3175
				buildSucceeded = success -- 3176
				return { -- 3177
					success = success, -- 3177
					messages = messages, -- 3177
					message = message -- 3177
				} -- 3177
			end -- 3145
		end -- 3145
	end -- 3145
	return { -- 3141
		success = false -- 3141
	} -- 3141
end) -- 3141
HttpServer:post("/download", function(req) -- 3179
	do -- 3180
		local _type_0 = type(req) -- 3180
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3180
		if _tab_0 then -- 3180
			local url -- 3180
			do -- 3180
				local _obj_0 = req.body -- 3180
				local _type_1 = type(_obj_0) -- 3180
				if "table" == _type_1 or "userdata" == _type_1 then -- 3180
					url = _obj_0.url -- 3180
				end -- 3180
			end -- 3180
			local target -- 3180
			do -- 3180
				local _obj_0 = req.body -- 3180
				local _type_1 = type(_obj_0) -- 3180
				if "table" == _type_1 or "userdata" == _type_1 then -- 3180
					target = _obj_0.target -- 3180
				end -- 3180
			end -- 3180
			if url ~= nil and target ~= nil then -- 3180
				local Entry = require("Script.Dev.Entry") -- 3181
				Entry.downloadFile(url, target) -- 3182
				return { -- 3183
					success = true -- 3183
				} -- 3183
			end -- 3180
		end -- 3180
	end -- 3180
	return { -- 3179
		success = false -- 3179
	} -- 3179
end) -- 3179
local isDesktopPlatform -- 3185
isDesktopPlatform = function() -- 3185
	local _val_0 = App.platform -- 3186
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3186
end -- 3185
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3188
local nativeIDEListener = Node() -- 3189
nativeIDEListener:addTo(Director.systemUI) -- 3190
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3191
	nativeIDEState, nativeIDEMessage = state, message -- 3192
end) -- 3191
local _anon_func_17 = function() -- 3195
	local _val_0 = App.platform -- 3195
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3195
end -- 3195
HttpServer:post("/ide", function(req) -- 3194
	if not (_anon_func_17()) then -- 3195
		return { -- 3195
			success = false, -- 3195
			message = "Native IDE is unavailable" -- 3195
		} -- 3195
	end -- 3195
	if not App.webIDEEnabled then -- 3196
		return { -- 3196
			success = false, -- 3196
			message = "Embedded Web IDE is disabled" -- 3196
		} -- 3196
	end -- 3196
	do -- 3197
		local _type_0 = type(req) -- 3197
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3197
		if _tab_0 then -- 3197
			local action -- 3197
			do -- 3197
				local _obj_0 = req.body -- 3197
				local _type_1 = type(_obj_0) -- 3197
				if "table" == _type_1 or "userdata" == _type_1 then -- 3197
					action = _obj_0.action -- 3197
				end -- 3197
			end -- 3197
			if action ~= nil then -- 3197
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3198
					emit("AppWebView", "/ide/" .. action, true) -- 3199
					return { -- 3200
						success = true -- 3200
					} -- 3200
				end -- 3198
			end -- 3197
		end -- 3197
	end -- 3197
	return { -- 3194
		success = false, -- 3194
		message = "invalid IDE action" -- 3194
	} -- 3194
end) -- 3194
local _anon_func_18 = function() -- 3216
	local _val_0 = App.platform -- 3216
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3216
end -- 3216
local getServerStatus -- 3202
getServerStatus = function() -- 3202
	local Entry = require("Script.Dev.Entry") -- 3203
	local running = Entry.getCurrentEntryStatus() -- 3204
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3205
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3206
	return { -- 3208
		success = true, -- 3208
		platform = App.platform, -- 3209
		locale = App.locale, -- 3210
		version = App.version, -- 3211
		url = "http://localhost:8866", -- 3212
		wsConnectionCount = wsConnectionCount, -- 3213
		webIDEConnected = wsConnectionCount > 0, -- 3214
		nativeIDE = { -- 3216
			supported = _anon_func_18(), -- 3216
			enabled = App.webIDEEnabled, -- 3217
			state = nativeIDEState, -- 3218
			message = nativeIDEMessage -- 3219
		}, -- 3215
		typescriptCompiler = { -- 3221
			webIDEReady = webIDECompilerReady, -- 3221
			webIDEGeneration = webIDEConnectionGeneration, -- 3222
			embeddedSupported = supportsCompilerWebView(), -- 3223
			embeddedRequested = compilerRequested, -- 3224
			embeddedReady = compilerReady, -- 3225
			users = compilerUsers, -- 3226
			queuedJobs = #compilerJobs, -- 3227
			failure = compilerFailure -- 3228
		}, -- 3220
		assetPath = Content.assetPath, -- 3229
		writablePath = Content.writablePath, -- 3230
		appPath = Content.appPath, -- 3231
		waTemplateReady = waTemplateReady, -- 3232
		running = running -- 3233
	} -- 3207
end -- 3202
HttpServer:post("/status", function() -- 3236
	return getServerStatus() -- 3237
end) -- 3236
HttpServer:postSchedule("/doctor/fix", function(req) -- 3239
	do -- 3240
		local _type_0 = type(req) -- 3240
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3240
		if _tab_0 then -- 3240
			local openWebIDE -- 3240
			do -- 3240
				local _obj_0 = req.body -- 3240
				local _type_1 = type(_obj_0) -- 3240
				if "table" == _type_1 or "userdata" == _type_1 then -- 3240
					openWebIDE = _obj_0.openWebIDE -- 3240
				end -- 3240
			end -- 3240
			if openWebIDE ~= nil then -- 3240
				if not openWebIDE then -- 3241
					return { -- 3242
						success = false, -- 3242
						message = "nothing to fix" -- 3242
					} -- 3242
				end -- 3241
				local status = getServerStatus() -- 3243
				if status.webIDEConnected then -- 3244
					return { -- 3245
						success = true, -- 3245
						fixed = false, -- 3245
						message = "Web IDE already connected.", -- 3245
						status = status -- 3245
					} -- 3245
				end -- 3244
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3246
				if waitSeconds > 0 then -- 3247
					local deadline = os.time() + waitSeconds -- 3248
					repeat -- 3249
						sleep(0.2) -- 3250
						status = getServerStatus() -- 3251
						if status.webIDEConnected then -- 3252
							return { -- 3253
								success = true, -- 3253
								fixed = false, -- 3253
								reconnected = true, -- 3253
								message = "Web IDE reconnected.", -- 3253
								status = status -- 3253
							} -- 3253
						end -- 3252
					until os.time() >= deadline -- 3249
				end -- 3247
				if not isDesktopPlatform() then -- 3255
					return { -- 3256
						success = false, -- 3256
						message = "opening Web IDE is only supported on desktop platforms", -- 3256
						status = status -- 3256
					} -- 3256
				end -- 3255
				local url = "http://localhost:8866" -- 3257
				App:openURL(url) -- 3258
				status.openedURL = url -- 3259
				return { -- 3260
					success = true, -- 3260
					fixed = true, -- 3260
					message = "Opened Web IDE in the local browser.", -- 3260
					url = url, -- 3260
					status = status -- 3260
				} -- 3260
			end -- 3240
		end -- 3240
	end -- 3240
	return { -- 3239
		success = false, -- 3239
		message = "invalid call" -- 3239
	} -- 3239
end) -- 3239
local status = { } -- 3262
_module_0 = status -- 3263
status.transpileTSFile = transpileTSFile -- 3265
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3266
HttpServer:post("/build/plan", function(req) -- 3268
	do -- 3269
		local _type_0 = type(req) -- 3269
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3269
		if _tab_0 then -- 3269
			local path -- 3269
			do -- 3269
				local _obj_0 = req.body -- 3269
				local _type_1 = type(_obj_0) -- 3269
				if "table" == _type_1 or "userdata" == _type_1 then -- 3269
					path = _obj_0.path -- 3269
				end -- 3269
			end -- 3269
			if path ~= nil then -- 3269
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3270
					return invalidArguments -- 3270
				end -- 3270
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3271
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3272
				do -- 3273
					local _exp_0 = req.body.mode -- 3273
					if "editor" == _exp_0 then -- 3274
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3275
							return invalidArguments -- 3275
						end -- 3275
						return { -- 3276
							success = true, -- 3276
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3276
						} -- 3276
					elseif "cli" == _exp_0 then -- 3277
						return { -- 3278
							success = true, -- 3278
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3278
								"!**/API/**", -- 3278
								"!**/build/**", -- 3278
								"!**/dist/**", -- 3278
								"!**/target/**", -- 3278
								"!**/vendor/**" -- 3278
							}) -- 3278
						} -- 3278
					end -- 3273
				end -- 3273
				return { -- 3279
					success = true, -- 3279
					units = BuildPlan.planDirectoryBuild(path, project) -- 3279
				} -- 3279
			end -- 3269
		end -- 3269
	end -- 3269
	return invalidArguments -- 3268
end) -- 3268
HttpServer:postSchedule("/godot/project", function(req) -- 3282
	do -- 3283
		local _type_0 = type(req) -- 3283
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3283
		if _tab_0 then -- 3283
			local path -- 3283
			do -- 3283
				local _obj_0 = req.body -- 3283
				local _type_1 = type(_obj_0) -- 3283
				if "table" == _type_1 or "userdata" == _type_1 then -- 3283
					path = _obj_0.path -- 3283
				end -- 3283
			end -- 3283
			if path ~= nil then -- 3283
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3284
					return invalidArguments -- 3284
				end -- 3284
				local releaseAgent = AgentHost.acquire() -- 3285
				local _ <close> = setmetatable({ }, { -- 3286
					__close = function() -- 3286
						return releaseAgent() -- 3286
					end -- 3286
				}) -- 3286
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3287
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3288
				if not project then -- 3289
					return { -- 3289
						success = true, -- 3289
						found = false -- 3289
					} -- 3289
				end -- 3289
				if not (req.body.build == true) then -- 3290
					return { -- 3290
						success = true, -- 3290
						found = true, -- 3290
						projectRoot = project -- 3290
					} -- 3290
				end -- 3290
				local result -- 3291
				local promise = GodotBuild.buildGodotProject(project) -- 3292
				local onFulfilled -- 3293
				onFulfilled = function(_, value) -- 3293
					result = value -- 3294
				end -- 3293
				local onRejected -- 3295
				onRejected = function(_, err) -- 3295
					result = { -- 3296
						success = false, -- 3296
						message = tostring(err) -- 3296
					} -- 3296
				end -- 3295
				promise["then"](promise, onFulfilled, onRejected) -- 3297
				wait(function() -- 3298
					return result ~= nil -- 3298
				end) -- 3298
				result.found = true -- 3299
				result.projectRoot = project -- 3300
				return result -- 3301
			end -- 3283
		end -- 3283
	end -- 3283
	return invalidArguments -- 3282
end) -- 3282
status.buildAsync = function(path, projectRoot) -- 3303
	if projectRoot == nil then -- 3303
		projectRoot = nil -- 3303
	end -- 3303
	if not Content:exist(path) then -- 3304
		return { -- 3305
			success = false, -- 3305
			file = path, -- 3305
			message = "file not existed" -- 3305
		} -- 3305
	end -- 3304
	do -- 3306
		local _exp_0 = Path:getExt(path) -- 3306
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3306
			if '' == Path:getExt(Path:getName(path)) then -- 3307
				local content = Content:loadAsync(path) -- 3308
				if content then -- 3308
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3309
					if resultCodes then -- 3310
						return { -- 3311
							success = true, -- 3311
							file = path -- 3311
						} -- 3311
					else -- 3313
						return { -- 3313
							success = false, -- 3313
							file = path, -- 3313
							message = err -- 3313
						} -- 3313
					end -- 3310
				end -- 3308
			end -- 3307
		elseif "lua" == _exp_0 then -- 3314
			local content = Content:loadAsync(path) -- 3315
			if content then -- 3315
				do -- 3316
					local isTIC80 = CheckTIC80Code(content) -- 3316
					if isTIC80 then -- 3316
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3317
					end -- 3316
				end -- 3316
				local success, info -- 3318
				do -- 3318
					local _obj_0 = luaCheck(path, content) -- 3318
					success, info = _obj_0.success, _obj_0.info -- 3318
				end -- 3318
				if success then -- 3319
					return { -- 3320
						success = true, -- 3320
						file = path -- 3320
					} -- 3320
				elseif info and #info > 0 then -- 3321
					local messages = { } -- 3322
					for _index_0 = 1, #info do -- 3323
						local _des_0 = info[_index_0] -- 3323
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3323
						local lineText = "" -- 3324
						if line then -- 3325
							local currentLine = 1 -- 3326
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3327
								if currentLine == line then -- 3328
									lineText = text -- 3329
									break -- 3330
								end -- 3328
								currentLine = currentLine + 1 -- 3331
							end -- 3327
						end -- 3325
						if line then -- 3332
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3333
						else -- 3335
							messages[#messages + 1] = message -- 3335
						end -- 3332
					end -- 3323
					return { -- 3336
						success = false, -- 3336
						file = path, -- 3336
						message = table.concat(messages, "\n") -- 3336
					} -- 3336
				else -- 3338
					return { -- 3338
						success = false, -- 3338
						file = path, -- 3338
						message = "lua check failed" -- 3338
					} -- 3338
				end -- 3319
			end -- 3315
		elseif "yarn" == _exp_0 then -- 3339
			local content = Content:loadAsync(path) -- 3340
			if content then -- 3340
				local res, _, err = yarncompile(content, true) -- 3341
				if res then -- 3341
					return { -- 3342
						success = true, -- 3342
						file = path -- 3342
					} -- 3342
				else -- 3344
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3344
					local lineText = "" -- 3345
					if line then -- 3346
						local currentLine = 1 -- 3347
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3348
							if currentLine == line then -- 3349
								lineText = text -- 3350
								break -- 3351
							end -- 3349
							currentLine = currentLine + 1 -- 3352
						end -- 3348
					end -- 3346
					if node ~= "" then -- 3353
						node = "node: " .. tostring(node) .. ", " -- 3354
					else -- 3355
						node = "" -- 3355
					end -- 3353
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3356
					return { -- 3357
						success = false, -- 3357
						file = path, -- 3357
						message = message -- 3357
					} -- 3357
				end -- 3341
			end -- 3340
		end -- 3306
	end -- 3306
	return { -- 3358
		success = false, -- 3358
		file = path, -- 3358
		message = "invalid file to build" -- 3358
	} -- 3358
end -- 3303
HttpServer:postSchedule("/git/commit-files", function(req) -- 3360
	do -- 3361
		local _type_0 = type(req) -- 3361
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3361
		if _tab_0 then -- 3361
			local body = req.body -- 3361
			if body ~= nil then -- 3361
				local repoPath, commit = body.repoPath, body.commit -- 3362
				if gitInvalidRepoPath(repoPath) then -- 3363
					return { -- 3363
						success = false, -- 3363
						message = "invalid repoPath" -- 3363
					} -- 3363
				end -- 3363
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3364
					return { -- 3364
						success = false, -- 3364
						message = "invalid commit" -- 3364
					} -- 3364
				end -- 3364
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3365
				if not res.success then -- 3366
					return res -- 3366
				end -- 3366
				return { -- 3367
					success = true, -- 3367
					status = res.status, -- 3367
					data = res.status and res.status.data -- 3367
				} -- 3367
			end -- 3361
		end -- 3361
	end -- 3361
	return invalidArguments -- 3360
end) -- 3360
Director.systemScheduler:schedule(once(function() -- 3371
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3372
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3373
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3374
		local storedAsset -- 3377
		storedAsset = function(file) -- 3377
			if Content:exist(file) then -- 3378
				return Content:load(file) -- 3379
			elseif Content:exist(file .. ".gz") then -- 3380
				return Content:load(file .. ".gz") -- 3381
			else -- 3382
				return "" -- 3382
			end -- 3378
		end -- 3377
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3383
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3384
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3385
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3386
		local readyContent = table.concat({ -- 3388
			App.version, -- 3388
			storedAsset(doraWeb), -- 3389
			storedAsset(heavyAssets), -- 3390
			storedAsset(runtimeIndex), -- 3391
			storedAsset(compilerIndex), -- 3392
			storedAsset(manifest) -- 3393
		}, "\n") -- 3387
		local needReload -- 3395
		if Content:exist(doraReady) then -- 3395
			needReload = readyContent ~= Content:load(doraReady) -- 3396
		else -- 3397
			needReload = true -- 3397
		end -- 3395
		if needReload then -- 3398
			Content:remove(Path(Content.appPath, ".www")) -- 3399
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3400
			Content:save(doraReady, readyContent) -- 3404
			print("Dora Dora is ready!") -- 3405
		end -- 3398
	end -- 3374
	if App.platform == "Emscripten" then -- 3406
		status.url = nil -- 3407
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3408
	end -- 3406
	HttpServer:clearStaticCacheControls() -- 3409
	HttpServer:setStaticCacheControl("no-cache") -- 3410
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3411
	if HttpServer:start(8866) then -- 3415
		local localIP = HttpServer.localIP -- 3416
		if localIP == "" then -- 3417
			localIP = "localhost" -- 3417
		end -- 3417
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3418
		return HttpServer:startWS(8868) -- 3419
	else -- 3421
		status.url = nil -- 3421
		return print("8866 Port not available!") -- 3422
	end -- 3415
end)) -- 3371
nativeExportFormats = function(root, cli) -- 3424
	if App.platform == "Web" then -- 3425
		return nil -- 3425
	end -- 3425
	root = Path(root, "") -- 3426
	local relative = relativeToRoot(root, Content.writablePath) -- 3427
	if relative == "" then -- 3428
		return nil -- 3429
	end -- 3428
	if relative then -- 3430
		for part in relative:gmatch("[^/\\]+") do -- 3432
			if part:sub(1, 1) == "." then -- 3433
				return nil -- 3433
			end -- 3433
		end -- 3432
	elseif not cli then -- 3434
		return nil -- 3435
	end -- 3430
	return { -- 3436
		"windows", -- 3436
		"android" -- 3436
	} -- 3436
end -- 3424
nativeExportInfo = function(projectRoot) -- 3438
	local formats = nativeExportFormats(projectRoot) -- 3439
	local legacy -- 3440
	if formats then -- 3440
		local _exp_0 = App.platform -- 3441
		if "Windows" == _exp_0 then -- 3442
			legacy = "windows" -- 3442
		elseif "Android" == _exp_0 then -- 3443
			legacy = "android" -- 3443
		end -- 3441
	end -- 3440
	return { -- 3444
		success = true, -- 3444
		found = true, -- 3444
		projectRoot = projectRoot, -- 3444
		title = Path:getFilename(projectRoot), -- 3444
		nativeExports = formats, -- 3444
		nativeExport = legacy, -- 3444
		androidExportOnDevice = App.platform == "Android" -- 3444
	} -- 3444
end -- 3438
local nativeExporting = false -- 3447
local exportTemplateJobs = { } -- 3448
local _anon_func_19 = function(format, formats) -- 3455
	for _index_0 = 1, #formats do -- 3455
		if formats[_index_0] == format then -- 3455
			return true -- 3455
		end -- 3455
	end -- 3455
	return false -- 3455
end -- 3455
local _anon_func_20 = function() -- 3457
	local _val_0 = App.platform -- 3457
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3457
end -- 3457
local _anon_func_21 = function(file) -- 3467
	local _val_0 = Path:getExt(file) -- 3467
	return "lua" == _val_0 or "yue" == _val_0 or "tl" == _val_0 or "xml" == _val_0 or "wasm" == _val_0 -- 3467
end -- 3467
local exportGame -- 3450
exportGame = function(req, signing, job) -- 3450
	do -- 3451
		local _type_0 = type(req) -- 3451
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3451
		if _tab_0 then -- 3451
			local path -- 3451
			do -- 3451
				local _obj_0 = req.body -- 3451
				local _type_1 = type(_obj_0) -- 3451
				if "table" == _type_1 or "userdata" == _type_1 then -- 3451
					path = _obj_0.path -- 3451
				end -- 3451
			end -- 3451
			local format -- 3451
			do -- 3451
				local _obj_0 = req.body -- 3451
				local _type_1 = type(_obj_0) -- 3451
				if "table" == _type_1 or "userdata" == _type_1 then -- 3451
					format = _obj_0.format -- 3451
				end -- 3451
			end -- 3451
			if path ~= nil and format ~= nil then -- 3451
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3452
					return invalidArguments -- 3452
				end -- 3452
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3453
				local web -- 3454
				web = ("html" == format or "http" == format) -- 3454
				if not (formats and (web or (#formats > 0 and _anon_func_19(format, formats))) and isProjectRootDir(path)) then -- 3455
					return invalidArguments -- 3455
				end -- 3455
				if signing then -- 3456
					if not (format == "android" and _anon_func_20()) then -- 3457
						return invalidArguments -- 3457
					end -- 3457
					local android = req.body.android -- 3458
					if not (type(android) == "table" and type(android.game) == "table") then -- 3459
						return invalidArguments -- 3459
					end -- 3459
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3460
						return invalidArguments -- 3460
					end -- 3460
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3461
						return invalidArguments -- 3461
					end -- 3461
				elseif format == "android" and App.platform ~= "Android" then -- 3462
					return { -- 3463
						success = false, -- 3463
						message = "Use the local APK signing endpoint" -- 3463
					} -- 3463
				end -- 3456
				local zh = App.locale:match("^zh") -- 3464
				local entry -- 3465
				local _list_0 = Content:getFiles(path) -- 3466
				for _index_0 = 1, #_list_0 do -- 3466
					local file = _list_0[_index_0] -- 3466
					if Path:getName(file):lower() == "init" and _anon_func_21(file) then -- 3467
						entry = Path(path, Path:replaceExt(file, "")) -- 3468
						break -- 3469
					end -- 3467
				end -- 3466
				if not entry then -- 3470
					return { -- 3471
						success = false, -- 3471
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3471
					} -- 3471
				end -- 3470
				local template -- 3472
				if job then -- 3473
					template = { -- 3475
						chooseSource = function(target, message) -- 3475
							job.target = target -- 3476
							job.attempt = (job.attempt or 0) + 1 -- 3477
							job.message = message -- 3478
							job.source = nil -- 3479
							job.progress = 0 -- 3480
							local expires = App.runningTime + 180 -- 3481
							wait(function() -- 3482
								return job.source or job.canceled or App.runningTime >= expires -- 3482
							end) -- 3482
							if not (job.source or job.canceled) then -- 3483
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3484
							end -- 3483
							return job.source -- 3485
						end, -- 3475
						onProgress = function(status) -- 3486
							job.progress = status.progress -- 3487
							if status.progress >= 1 then -- 3488
								job.target = nil -- 3488
							end -- 3488
						end -- 3486
					} -- 3474
				end -- 3473
				local title = Path:getFilename(path) -- 3490
				local exporter = require("Script.Dev.NativeGameExport") -- 3491
				if format == "android" and not signing then -- 3492
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3493
					if ok then -- 3494
						return { -- 3494
							success = true -- 3494
						} -- 3494
					end -- 3494
					return { -- 3495
						success = false, -- 3495
						canceled = job and job.canceled, -- 3495
						message = tostring(result) -- 3495
					} -- 3495
				end -- 3492
				local newId = require("dora.new_game_id") -- 3496
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3497
				if not Content:mkdir(destination) then -- 3498
					return { -- 3499
						success = false, -- 3499
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3499
					} -- 3499
				end -- 3498
				local ok, result = pcall(function() -- 3500
					if format == "windows" then -- 3501
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3502
						return { -- 3503
							success = true, -- 3503
							archive = archive -- 3503
						} -- 3503
					end -- 3501
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3504
					return { -- 3505
						success = true, -- 3505
						archive = archive, -- 3505
						signingKey = signingKey -- 3505
					} -- 3505
				end) -- 3500
				if ok then -- 3506
					return result -- 3506
				end -- 3506
				Content:remove(destination) -- 3507
				return { -- 3508
					success = false, -- 3508
					canceled = job and job.canceled, -- 3508
					message = tostring(result) -- 3508
				} -- 3508
			end -- 3451
		end -- 3451
	end -- 3451
	return invalidArguments -- 3509
end -- 3450
local releaseExportJob -- 3511
releaseExportJob = function(job, removeArchive) -- 3511
	exportTemplateJobs[job.id] = nil -- 3512
	if removeArchive and job.result.archive then -- 3513
		Content:remove(Path:getPath(job.result.archive)) -- 3514
	end -- 3513
	job.result = nil -- 3515
end -- 3511
local handleNativeExport -- 3517
handleNativeExport = function(req, signing) -- 3517
	if signing == nil then -- 3517
		signing = false -- 3517
	end -- 3517
	local body = req.body -- 3518
	if not (type(body) == "table") then -- 3519
		return invalidArguments -- 3519
	end -- 3519
	local id = body.templateJob -- 3520
	if id ~= nil then -- 3521
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3522
			return invalidArguments -- 3522
		end -- 3522
	end -- 3521
	do -- 3523
		local action = body.templateAction -- 3523
		if action then -- 3523
			local job = exportTemplateJobs[id] -- 3524
			if not (job and job.signing == signing) then -- 3525
				return invalidArguments -- 3525
			end -- 3525
			if action == "status" then -- 3526
				local result = job.result -- 3527
				if result then -- 3527
					if body.retainResult == true then -- 3528
						if not job.read then -- 3530
							job.read = true -- 3531
							job.expires = App.runningTime + 21 * 60 -- 3532
						end -- 3530
					else -- 3534
						releaseExportJob(job, false) -- 3535
					end -- 3528
					return { -- 3536
						success = true, -- 3536
						result = result, -- 3536
						retained = body.retainResult == true -- 3536
					} -- 3536
				end -- 3527
			elseif action == "finish" then -- 3537
				if not (job.result and job.read) then -- 3538
					return invalidArguments -- 3538
				end -- 3538
				releaseExportJob(job, true) -- 3539
				return { -- 3540
					success = true -- 3540
				} -- 3540
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3541
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3542
					return invalidArguments -- 3542
				end -- 3542
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3543
					return invalidArguments -- 3543
				end -- 3543
				if action == "cancel" then -- 3544
					job.canceled = true -- 3545
				else -- 3547
					job.source = action -- 3547
					job.message = nil -- 3548
				end -- 3544
			else -- 3550
				return invalidArguments -- 3550
			end -- 3526
			return { -- 3551
				success = true, -- 3551
				target = job.target, -- 3551
				source = job.source, -- 3551
				progress = job.progress, -- 3551
				canceled = job.canceled, -- 3551
				attempt = job.attempt, -- 3551
				message = job.message -- 3551
			} -- 3551
		end -- 3523
	end -- 3523
	do -- 3552
		local existing = exportTemplateJobs[id] -- 3552
		if existing then -- 3552
			if not (existing.signing == signing) then -- 3553
				return invalidArguments -- 3553
			end -- 3553
			return { -- 3554
				success = true, -- 3554
				pending = true -- 3554
			} -- 3554
		end -- 3552
	end -- 3552
	if nativeExporting then -- 3555
		local zh = App.locale:match("^zh") -- 3556
		return { -- 3557
			success = false, -- 3557
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3557
		} -- 3557
	end -- 3555
	nativeExporting = true -- 3558
	if not id then -- 3559
		local _ <close> = setmetatable({ }, { -- 3560
			__close = function() -- 3560
				nativeExporting = false -- 3560
			end -- 3560
		}) -- 3560
		return exportGame(req, signing) -- 3561
	end -- 3559
	local job = { -- 3562
		id = id, -- 3562
		signing = signing -- 3562
	} -- 3562
	exportTemplateJobs[id] = job -- 3563
	Director.systemScheduler:schedule(once(function() -- 3566
		local ok, result = pcall(exportGame, req, signing, job) -- 3567
		req = nil -- 3568
		job.result = ok and result or { -- 3569
			success = false, -- 3569
			message = tostring(result) -- 3569
		} -- 3569
		result = nil -- 3570
		nativeExporting = false -- 3571
		job.expires = App.runningTime + 120 -- 3572
		while exportTemplateJobs[id] == job do -- 3573
			local remaining = job.expires - App.runningTime -- 3574
			if remaining <= 0 then -- 3575
				releaseExportJob(job, true) -- 3576
				break -- 3577
			end -- 3575
			sleep(remaining) -- 3578
		end -- 3573
	end)) -- 3566
	return { -- 3579
		success = true, -- 3579
		pending = true -- 3579
	} -- 3579
end -- 3517
HttpServer:postSchedule("/native-game/export", function(req) -- 3581
	return handleNativeExport(req) -- 3581
end) -- 3581
HttpServer:postSchedule("/native-game/sign", function(req) -- 3582
	return handleNativeExport(req, true) -- 3582
end) -- 3582
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3584
HttpServer:postSchedule("/community", function(req) -- 3586
	local Catalog = require("Tools.ResourceDownloader.CatalogSync") -- 3587
	local Installer = require("Tools.ResourceDownloader.GitInstaller") -- 3588
	local resolve -- 3589
	resolve = function(promise) -- 3589
		local result -- 3590
		promise["then"](promise, (function(_, value) -- 3591
			result = value -- 3591
		end), (function(_, err) -- 3591
			result = { -- 3591
				success = false, -- 3591
				message = tostring(err) -- 3591
			} -- 3591
		end)) -- 3591
		wait(function() -- 3592
			return result ~= nil -- 3592
		end) -- 3592
		return result -- 3593
	end -- 3589
	local action, id, version -- 3594
	do -- 3594
		local _obj_0 = req.body -- 3594
		action, id, version = _obj_0.action, _obj_0.id, _obj_0.version -- 3594
	end -- 3594
	if action ~= "list" and action ~= "refresh" and action ~= "install" then -- 3595
		return invalidArguments -- 3596
	end -- 3595
	local data = Catalog.loadCachedCatalog() -- 3597
	if action == "refresh" or (action == "list" and not data.success) then -- 3598
		data = resolve(Catalog.syncCatalog({ -- 3599
			force = action == "refresh" -- 3599
		})) -- 3599
	end -- 3598
	if not data.success then -- 3600
		return data -- 3600
	end -- 3600
	local items = { } -- 3601
	local _list_0 = data.snapshot.catalog.resources -- 3602
	for _index_0 = 1, #_list_0 do -- 3602
		local resource = _list_0[_index_0] -- 3602
		if resource.status == "blocked" then -- 3603
			goto _continue_0 -- 3603
		end -- 3603
		if action == "install" then -- 3604
			if not (resource.id == id) then -- 3605
				goto _continue_0 -- 3605
			end -- 3605
			if resource.status == "unavailable" then -- 3606
				return invalidArguments -- 3606
			end -- 3606
			local _list_1 = resource.versions -- 3607
			for _index_1 = 1, #_list_1 do -- 3607
				local release = _list_1[_index_1] -- 3607
				if release.name == version then -- 3608
					return resolve(Installer.installResource(resource, release, { -- 3610
						onProgress = function(_, status) -- 3610
							return emit("AppWS", "Send", json.encode({ -- 3611
								name = "CommunityProgress", -- 3611
								id = id, -- 3611
								progress = status.progress, -- 3611
								message = status.message -- 3611
							})) -- 3611
						end -- 3610
					})) -- 3609
				end -- 3608
			end -- 3607
			return invalidArguments -- 3612
		end -- 3604
		local path = Installer.getResourceInstallPath(resource.id) -- 3613
		if Installer.isResourceInstalled(resource.id) then -- 3614
			resource.installedPath = path -- 3614
		end -- 3614
		if resource.bannerPath then -- 3615
			local name = "community-" .. tostring(resource.id) .. ".jpg" -- 3616
			local target = Path(HttpServer.wwwPath, name) -- 3617
			if (action ~= "refresh" and Content:exist(target)) or Content:copyAsync(resource.bannerPath, target) then -- 3618
				resource.banner = "/" .. tostring(name) .. "?v=" .. tostring(data.snapshot.commit) -- 3619
			end -- 3618
		end -- 3615
		resource.bannerPath, resource.projectPath = nil, nil -- 3620
		items[#items + 1] = resource -- 3621
		::_continue_0:: -- 3603
	end -- 3602
	if action == "install" then -- 3622
		return invalidArguments -- 3623
	end -- 3622
	return { -- 3624
		success = true, -- 3624
		items = items, -- 3624
		message = data.message -- 3624
	} -- 3624
end) -- 3586
local _anon_func_22 = function(Entry, req) -- 3629
	if req.body.reveal == true then -- 3629
		return Entry.getAuthCode() -- 3629
	else -- 3629
		return nil -- 3629
	end -- 3629
end -- 3629
HttpServer:post("/browser-access", function(req) -- 3626
	if not req.localAccess then -- 3627
		return { -- 3627
			success = false -- 3627
		} -- 3627
	end -- 3627
	local Entry = require("Script.Dev.Entry") -- 3628
	return { -- 3629
		success = true, -- 3629
		url = status.url, -- 3629
		code = _anon_func_22(Entry, req) -- 3629
	} -- 3629
end) -- 3626
return _module_0 -- 1
