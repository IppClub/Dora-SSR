-- [yue]: Dev\WebServer.yue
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
local Director <const> = Director -- 10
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
local _anon_func_2 = function(projectDir) -- 104
	local _obj_0 = Director:findProjectEntry(projectDir, false, true) -- 104
	if _obj_0 ~= nil then -- 104
		return _obj_0.kind -- 104
	end -- 104
	return nil -- 104
end -- 104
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
		local dir = Path(parent, current) -- 100
		local entry = Director:findProjectEntry(dir, false, true) -- 101
		if entry then -- 101
			if entry.kind == "dora" and Path:getFilename(dir) == "Script" then -- 102
				local projectDir = Path:getPath(dir) -- 103
				if _anon_func_2(projectDir) == "dora" then -- 104
					return projectDir -- 104
				end -- 104
			end -- 102
			return entry.root -- 105
		end -- 101
	until false -- 97
	return nil -- 107
end -- 87
local relativeToRoot -- 109
relativeToRoot = function(file, root) -- 109
	if not (file and file ~= "" and root and root ~= "") then -- 110
		return nil -- 110
	end -- 110
	local relative = Path:getRelative(file, root) -- 111
	if relative == "" or relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 112
		return nil -- 112
	end -- 112
	if relative == "." then -- 113
		return "" -- 113
	end -- 113
	return relative -- 114
end -- 109
local isIDEWebViewProfilePath -- 116
isIDEWebViewProfilePath = function(path, includeParent) -- 116
	if includeParent == nil then -- 116
		includeParent = false -- 116
	end -- 116
	if not (App.platform == "Windows" and type(path) == "string" and path ~= "") then -- 117
		return false -- 117
	end -- 117
	local profile = Path(Content.appPath, ".ide-webview2") -- 118
	if not Content:isAbsolutePath(path) then -- 119
		path = Content:getFullPath(path) -- 119
	end -- 119
	local normalizedPath = Path(path, ""):lower() -- 120
	local normalizedProfile = profile:lower() -- 121
	if relativeToRoot(normalizedPath, normalizedProfile) ~= nil then -- 122
		return true -- 122
	end -- 122
	return includeParent and relativeToRoot(normalizedProfile, normalizedPath) ~= nil and Content:isdir(profile) -- 123
end -- 116
local getProjectSourceRoot -- 125
getProjectSourceRoot = function(projectRoot) -- 125
	if not (projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot)) then -- 126
		return nil -- 126
	end -- 126
	return projectRoot -- 127
end -- 125
local isProjectRootDir -- 129
isProjectRootDir = function(dir) -- 129
	return dir and dir ~= "" and Content:isdir(dir) and Director:findProjectEntry(dir, false, true) ~= nil -- 130
end -- 129
local getProjectRootFromPath -- 132
getProjectRootFromPath = function(target, isDir) -- 132
	if isDir == nil then -- 132
		isDir = false -- 132
	end -- 132
	if not (target and target ~= "" and Content:isAbsolutePath(target)) then -- 133
		return nil, "invalid path" -- 133
	end -- 133
	if isDir then -- 134
		if target == Content.writablePath then -- 135
			return target -- 135
		end -- 135
		if Content:isdir(target) then -- 136
			if Director:findProjectEntry(target, false, true) then -- 137
				return target -- 137
			end -- 137
			local entry = Director:findProjectEntry(target, true, true) -- 138
			if entry then -- 138
				return entry.root -- 139
			end -- 138
		end -- 136
		return getProjectDirFromFile(Path(target, "__dora_project_root_search__.lua"), "current directory does not belong to any project") -- 140
	end -- 134
	return getProjectDirFromFile(target, "current file does not belong to any project") -- 141
end -- 132
local invalidArguments = { -- 143
	success = false, -- 143
	message = "invalid arguments" -- 143
} -- 143
local nativeExportFormats, nativeExportInfo -- 144
HttpServer:post("/agent/project-root", function(req) -- 145
	do -- 146
		local _type_0 = type(req) -- 146
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 146
		if _tab_0 then -- 146
			local path -- 146
			do -- 146
				local _obj_0 = req.body -- 146
				local _type_1 = type(_obj_0) -- 146
				if "table" == _type_1 or "userdata" == _type_1 then -- 146
					path = _obj_0.path -- 146
				end -- 146
			end -- 146
			local isDir -- 146
			do -- 146
				local _obj_0 = req.body -- 146
				local _type_1 = type(_obj_0) -- 146
				if "table" == _type_1 or "userdata" == _type_1 then -- 146
					isDir = _obj_0.isDir -- 146
				end -- 146
			end -- 146
			if path ~= nil and isDir ~= nil then -- 146
				local projectRoot, err = getProjectRootFromPath(path, isDir) -- 147
				if projectRoot then -- 147
					return nativeExportInfo(projectRoot) -- 148
				else -- 150
					return { -- 150
						success = true, -- 150
						found = false, -- 150
						message = err -- 150
					} -- 150
				end -- 147
			end -- 146
		end -- 146
	end -- 146
	return invalidArguments -- 145
end) -- 145
local AgentHost = require("Script.Dev.AgentHost") -- 152
local AgentTools = AgentHost.proxy("Agent.Tools") -- 153
local AgentSession = AgentHost.proxy("Agent.Session") -- 154
local AgentStorage = AgentHost.proxy("Agent.Storage.Database") -- 155
local AgentLocalAgent = AgentHost.proxy("Agent.Runtime.LocalAgent") -- 156
local AgentVisionAssets = AgentHost.proxy("Agent.Tool.VisionAssets") -- 157
HttpServer:post("/agent/runtime/status", function() -- 159
	return AgentHost.status() -- 159
end) -- 159
HttpServer:post("/agent/runtime/reload", function() -- 160
	return AgentHost.reload() -- 160
end) -- 160
HttpServer:post("/agent/runtime/automatic", function(req) -- 161
	do -- 162
		local _type_0 = type(req) -- 162
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 162
		if _tab_0 then -- 162
			local enabled -- 162
			do -- 162
				local _obj_0 = req.body -- 162
				local _type_1 = type(_obj_0) -- 162
				if "table" == _type_1 or "userdata" == _type_1 then -- 162
					enabled = _obj_0.enabled -- 162
				end -- 162
			end -- 162
			if enabled ~= nil then -- 162
				if type(enabled) == "boolean" then -- 163
					return AgentHost.setAutomatic(enabled) -- 163
				end -- 163
			end -- 162
		end -- 162
	end -- 162
	return invalidArguments -- 161
end) -- 161
local GitJobs = { } -- 165
local gitTerminalState -- 167
gitTerminalState = function(status) -- 167
	if not (status and status.state) then -- 168
		return false -- 168
	end -- 168
	local _val_0 = status.state -- 169
	return "done" == _val_0 or "error" == _val_0 or "canceled" == _val_0 -- 169
end -- 167
local GIT_JOB_TTL = 600 -- 171
local gitPruneJobs -- 173
gitPruneJobs = function() -- 173
	local time = os.time() -- 174
	for id, job in pairs(GitJobs) do -- 175
		if gitTerminalState(job.status) and time - (job.updatedAt or time) > GIT_JOB_TTL then -- 176
			GitJobs[id] = nil -- 177
		end -- 176
	end -- 175
end -- 173
local gitInvalidRepoPath -- 179
gitInvalidRepoPath = function(repoPath) -- 179
	if not (type(repoPath) == "string" and repoPath ~= "") then -- 180
		return true -- 180
	end -- 180
	return not Git:isRepoPathAllowed(repoPath) -- 181
end -- 179
local gitShellSplit -- 183
gitShellSplit = function(command) -- 183
	local args = { } -- 184
	local current = { } -- 185
	local quote = nil -- 186
	local escape = false -- 187
	for i = 1, #command do -- 188
		local ch = command:sub(i, i) -- 189
		if escape then -- 190
			current[#current + 1] = ch -- 191
			escape = false -- 192
		elseif ch == "\\" and quote ~= "'" then -- 193
			escape = true -- 194
		elseif quote then -- 195
			if ch == quote then -- 196
				quote = nil -- 197
			else -- 199
				current[#current + 1] = ch -- 199
			end -- 196
		elseif ch == "'" or ch == '"' then -- 200
			quote = ch -- 201
		elseif ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 202
			if #current > 0 then -- 203
				args[#args + 1] = table.concat(current) -- 204
				current = { } -- 205
			end -- 203
		else -- 207
			current[#current + 1] = ch -- 207
		end -- 190
	end -- 188
	if #current > 0 then -- 208
		args[#args + 1] = table.concat(current) -- 209
	end -- 208
	if args[1] == "git" then -- 210
		table.remove(args, 1) -- 211
	end -- 210
	return args -- 212
end -- 183
local gitQuote -- 214
gitQuote = function(value) -- 214
	local text = tostring(value) -- 215
	if text:match("^[%w%._%-%/]+$") then -- 216
		return text -- 217
	end -- 216
	return "\"" .. text:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\"" -- 218
end -- 214
local gitDirNonEmpty -- 220
gitDirNonEmpty = function(targetPath) -- 220
	if not Content:exist(targetPath) then -- 221
		return false -- 221
	end -- 221
	if not Content:isdir(targetPath) then -- 222
		return false -- 222
	end -- 222
	return #Content:getFiles(targetPath) > 0 or #Content:getDirs(targetPath) > 0 -- 223
end -- 220
local gitSafeChildPath -- 225
gitSafeChildPath = function(parentPath, childPath) -- 225
	if not (parentPath and childPath and childPath ~= "") then -- 226
		return nil -- 226
	end -- 226
	if childPath:sub(1, 1) == "/" or childPath:match("^%a:[/\\]") then -- 227
		return nil -- 227
	end -- 227
	if childPath == "." or childPath:match("^%.%.[/\\]?" or childPath:match("[/\\]%.%.[/\\]")) then -- 228
		return nil -- 228
	end -- 228
	local targetPath = Path(parentPath, childPath) -- 229
	local relative = Path:getRelative(targetPath, parentPath) -- 230
	if relative == ".." or relative:sub(1, 3) == "../" or relative:sub(1, 3) == "..\\" then -- 231
		return nil -- 231
	end -- 231
	return targetPath -- 232
end -- 225
local gitCloneDirFromURL -- 234
gitCloneDirFromURL = function(url) -- 234
	if not (url and url ~= "") then -- 235
		return nil -- 235
	end -- 235
	local text = tostring(url):gsub("/+$", "") -- 237
	text = text:match(".*:([^/]+)$") or text -- 238
	local name = Path:getFilename(text):gsub("%.git$", "") -- 239
	if name == "" or name == "." or name == ".." then -- 240
		return nil -- 240
	end -- 240
	return name -- 241
end -- 234
local gitCloneTargetPath -- 243
gitCloneTargetPath = function(repoPath, command) -- 243
	local args = gitShellSplit(command) -- 244
	if not (args[1] == "clone") then -- 245
		return nil -- 245
	end -- 245
	local url, target = nil, nil -- 246
	local index = 2 -- 247
	while index <= #args do -- 248
		local arg = args[index] -- 249
		if ("-b" == arg or "--branch" == arg or "--depth" == arg) then -- 250
			if not args[index + 1] then -- 251
				return nil -- 251
			end -- 251
			index = index + 2 -- 252
		else -- 254
			if arg:sub(1, 1) == "-" then -- 254
				return nil -- 254
			end -- 254
			if not url then -- 255
				url = arg -- 256
			elseif not target then -- 257
				target = arg -- 258
			else -- 260
				return nil -- 260
			end -- 255
			index = index + 1 -- 261
		end -- 250
	end -- 248
	if not url then -- 262
		return nil -- 262
	end -- 262
	target = target or gitCloneDirFromURL(url) -- 263
	return gitSafeChildPath(repoPath, target) -- 264
end -- 243
local gitPathInsideRepo -- 266
gitPathInsideRepo = function(repoPath, relPath) -- 266
	if not (repoPath and relPath and relPath ~= "") then -- 267
		return false -- 267
	end -- 267
	if relPath:sub(1, 1) == "/" or relPath:match("^%a:[/\\]") then -- 268
		return false -- 268
	end -- 268
	if relPath == "." or relPath:match("^%.%.[/\\]?" or relPath:match("[/\\]%.%.[/\\]")) then -- 269
		return false -- 269
	end -- 269
	local targetPath = Path(repoPath, relPath) -- 270
	local relative = Path:getRelative(targetPath, repoPath) -- 271
	return relative ~= ".." and relative:sub(1, 3) ~= "../" and relative:sub(1, 3) ~= "..\\" -- 272
end -- 266
local gitHostFromURL -- 274
gitHostFromURL = function(url) -- 274
	if not (url and url ~= "") then -- 275
		return nil -- 275
	end -- 275
	local text = tostring(url):match("^%s*(.-)%s*$") -- 276
	if text == "" then -- 277
		return nil -- 277
	end -- 277
	local host = text:match("^[%w_%-]+://([^/:]+)") -- 278
	if not host then -- 279
		host = text:match("@([^:/]+)[:/]") -- 279
	end -- 279
	if not host then -- 280
		host = text:match("^([^:/]+):[^/]") -- 280
	end -- 280
	if not (host and host ~= "") then -- 281
		return nil -- 281
	end -- 281
	return string.lower(host) -- 282
end -- 274
local ensureGitTables -- 284
ensureGitTables = function() -- 284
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
	]]) -- 285
	DB:exec("CREATE INDEX IF NOT EXISTS idx_git_credential_host ON GitCredential(host);") -- 298
	return DB:exec([[		CREATE TABLE IF NOT EXISTS GitProfile(
			id INTEGER PRIMARY KEY CHECK(id = 1),
			name TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			updated_at INTEGER
		);
	]]) -- 299
end -- 284
local gitCredentialToPublic -- 308
gitCredentialToPublic = function(row) -- 308
	local id, host, label, typeName, username, createdAt, updatedAt, lastUsedAt = row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8] -- 309
	return { -- 310
		id = id, -- 310
		host = host, -- 310
		label = label, -- 310
		type = typeName, -- 310
		username = username, -- 310
		createdAt = createdAt, -- 310
		updatedAt = updatedAt, -- 310
		lastUsedAt = lastUsedAt -- 310
	} -- 310
end -- 308
local gitLoadCredential -- 312
gitLoadCredential = function(id) -- 312
	ensureGitTables() -- 313
	local credentialId = tonumber(id) or 0 -- 314
	local rows = DB:query("select id, host, label, type, username, secret from GitCredential where id = ? limit 1", { -- 315
		credentialId -- 315
	}) -- 315
	if not (rows and rows[1]) then -- 316
		return nil -- 316
	end -- 316
	local row = rows[1] -- 317
	return { -- 318
		id = row[1], -- 318
		host = row[2], -- 318
		label = row[3], -- 318
		type = row[4], -- 318
		username = row[5], -- 318
		secret = row[6] -- 318
	} -- 318
end -- 312
local gitAuthOptionsJSON -- 320
gitAuthOptionsJSON = function(credential) -- 320
	if not credential then -- 321
		return nil -- 321
	end -- 321
	local auth -- 322
	if credential.type == "token" then -- 322
		auth = { -- 324
			type = "token", -- 324
			token = credential.secret, -- 325
			username = credential.username ~= "" and credential.username or "token" -- 326
		} -- 323
	else -- 329
		auth = { -- 330
			type = "basic", -- 330
			username = credential.username, -- 331
			password = credential.secret -- 332
		} -- 329
	end -- 322
	return json.encode({ -- 334
		auth = auth -- 334
	}) -- 334
end -- 320
local gitLoadProfile -- 336
gitLoadProfile = function() -- 336
	ensureGitTables() -- 337
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 338
	if not (rows and rows[1]) then -- 339
		return nil -- 339
	end -- 339
	local name = tostring(rows[1][1] or "") -- 340
	local email = tostring(rows[1][2] or "") -- 341
	if name == "" and email == "" then -- 342
		return nil -- 342
	end -- 342
	return { -- 343
		name = name, -- 343
		email = email -- 343
	} -- 343
end -- 336
local _anon_func_3 = function(args, gitQuote) -- 362
	local _accum_0 = { } -- 362
	local _len_0 = 1 -- 362
	for _index_0 = 1, #args do -- 362
		local arg = args[_index_0] -- 362
		_accum_0[_len_0] = gitQuote(arg) -- 362
		_len_0 = _len_0 + 1 -- 362
	end -- 362
	return _accum_0 -- 362
end -- 362
local gitApplyProfileToCommit -- 345
gitApplyProfileToCommit = function(command) -- 345
	local args = gitShellSplit(command) -- 346
	if not (args[1] == "commit") then -- 347
		return command -- 347
	end -- 347
	local hasName = false -- 348
	local hasEmail = false -- 349
	for _index_0 = 1, #args do -- 350
		local arg = args[_index_0] -- 350
		if arg == "--author-name" then -- 351
			hasName = true -- 351
		end -- 351
		if arg == "--author-email" then -- 352
			hasEmail = true -- 352
		end -- 352
	end -- 350
	if hasName and hasEmail then -- 353
		return command -- 353
	end -- 353
	local profile = gitLoadProfile() -- 354
	if not profile then -- 355
		return command -- 355
	end -- 355
	if not hasName and profile.name ~= "" then -- 356
		args[#args + 1] = "--author-name" -- 357
		args[#args + 1] = profile.name -- 358
	end -- 356
	if not hasEmail and profile.email ~= "" then -- 359
		args[#args + 1] = "--author-email" -- 360
		args[#args + 1] = profile.email -- 361
	end -- 359
	return table.concat(_anon_func_3(args, gitQuote), " ") -- 362
end -- 345
local gitStartJob -- 364
gitStartJob = function(repoPath, command, optionsJSON) -- 364
	if optionsJSON == nil then -- 364
		optionsJSON = nil -- 364
	end -- 364
	gitPruneJobs() -- 365
	if gitInvalidRepoPath(repoPath) then -- 366
		return nil, "invalid repoPath" -- 366
	end -- 366
	if not (command and command ~= "") then -- 367
		return nil, "invalid command" -- 367
	end -- 367
	if not optionsJSON then -- 368
		optionsJSON = "" -- 368
	end -- 368
	command = gitApplyProfileToCommit(command) -- 369
	do -- 370
		local targetPath = gitCloneTargetPath(repoPath, command) -- 370
		if targetPath then -- 370
			if gitInvalidRepoPath(targetPath) then -- 371
				return nil, "invalid clone target" -- 371
			end -- 371
			if gitDirNonEmpty(targetPath) then -- 372
				return nil, "clone target directory is not empty" -- 373
			end -- 372
		elseif (gitShellSplit(command))[1] == "clone" then -- 374
			return nil, "invalid clone target" -- 375
		end -- 370
	end -- 370
	local statusRef = nil -- 376
	local startGit -- 377
	startGit = function() -- 377
		return Git:run(repoPath, command, (function(status) -- 378
			statusRef = status -- 379
			GitJobs[status.id] = { -- 381
				command = command, -- 381
				status = status, -- 382
				updatedAt = os.time() -- 383
			} -- 380
		end), optionsJSON) -- 378
	end -- 377
	local success, jobId = pcall(startGit) -- 385
	if not success then -- 386
		return nil, tostring(jobId) -- 386
	end -- 386
	if not jobId then -- 387
		return nil, "Git.run did not return a job id" -- 387
	end -- 387
	GitJobs[jobId] = { -- 389
		command = command, -- 389
		status = statusRef or { -- 391
			id = jobId, -- 391
			state = "queued", -- 392
			kind = gitShellSplit(command)[1] or "status", -- 393
			repoPath = repoPath, -- 394
			progress = 0, -- 395
			message = "queued" -- 396
		}, -- 390
		updatedAt = os.time() -- 398
	} -- 388
	return jobId -- 399
end -- 364
local gitRunSync -- 401
gitRunSync = function(repoPath, command, optionsJSON, timeout) -- 401
	if optionsJSON == nil then -- 401
		optionsJSON = nil -- 401
	end -- 401
	if timeout == nil then -- 401
		timeout = 20 -- 401
	end -- 401
	local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 402
	if not jobId then -- 403
		return { -- 403
			success = false, -- 403
			message = err -- 403
		} -- 403
	end -- 403
	local startedAt = os.time() -- 404
	wait(function() -- 405
		local job = GitJobs[jobId] -- 406
		local status = job and job.status -- 407
		return gitTerminalState(status) or os.time() - startedAt >= timeout -- 408
	end) -- 405
	local status = GitJobs[jobId] and GitJobs[jobId].status -- 409
	if not gitTerminalState(status) then -- 410
		Git:cancel(jobId) -- 411
		return { -- 412
			success = false, -- 412
			message = "git command timed out", -- 412
			jobId = jobId, -- 412
			status = status -- 412
		} -- 412
	end -- 410
	return { -- 413
		success = status.state == "done", -- 413
		jobId = jobId, -- 413
		status = status, -- 413
		message = status.error or status.message -- 413
	} -- 413
end -- 401
local gitCredentialsForHost -- 415
gitCredentialsForHost = function(host) -- 415
	if not (host and host ~= "") then -- 416
		return { } -- 416
	end -- 416
	ensureGitTables() -- 417
	local rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by last_used_at desc, label asc, id asc", { -- 418
		host -- 418
	}) -- 418
	if rows then -- 419
		local _accum_0 = { } -- 420
		local _len_0 = 1 -- 420
		for _index_0 = 1, #rows do -- 420
			local row = rows[_index_0] -- 420
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 420
			_len_0 = _len_0 + 1 -- 420
		end -- 420
		return _accum_0 -- 420
	else -- 421
		return { } -- 421
	end -- 419
end -- 415
local gitFirstRemoteURL -- 423
gitFirstRemoteURL = function(repoPath, remoteName) -- 423
	if remoteName == nil then -- 423
		remoteName = nil -- 423
	end -- 423
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 10) -- 424
	local data = remoteRes.status and remoteRes.status.data -- 425
	if not (data and data.remotes) then -- 426
		return nil -- 426
	end -- 426
	local _list_0 = data.remotes -- 427
	for _index_0 = 1, #_list_0 do -- 427
		local remote = _list_0[_index_0] -- 427
		if (not remoteName or remote.name == remoteName) and remote.urls and remote.urls[1] then -- 428
			return remote.urls[1] -- 429
		end -- 428
	end -- 427
	return nil -- 430
end -- 423
local gitConfigRemoteURL -- 432
gitConfigRemoteURL = function(repoPath, remoteName) -- 432
	if remoteName == nil then -- 432
		remoteName = nil -- 432
	end -- 432
	if gitInvalidRepoPath(repoPath) then -- 433
		return nil -- 433
	end -- 433
	local configPath = Path(repoPath, ".git/config") -- 434
	if not Content:exist(configPath) then -- 435
		return nil -- 435
	end -- 435
	local content = Content:load(configPath) -- 436
	if not (content and content ~= "") then -- 437
		return nil -- 437
	end -- 437
	local currentRemote = nil -- 438
	for line in content:gmatch("[^\r\n]+") do -- 439
		local sectionRemote = line:match('^%s*%[remote%s+"([^"]+)"%]%s*$') -- 440
		if sectionRemote then -- 441
			currentRemote = sectionRemote -- 442
		elseif currentRemote and (not remoteName or currentRemote == remoteName) then -- 443
			local url = line:match("^%s*url%s*=%s*(.-)%s*$") -- 444
			if url and url ~= "" then -- 445
				return url -- 445
			end -- 445
		end -- 441
	end -- 439
	return nil -- 446
end -- 432
local gitCommandRemoteArg -- 448
gitCommandRemoteArg = function(args, startIndex) -- 448
	if startIndex == nil then -- 448
		startIndex = 2 -- 448
	end -- 448
	local index = startIndex -- 449
	while index <= #args do -- 450
		local arg = args[index] -- 451
		if ("-u" == arg or "--set-upstream" == arg or "-f" == arg or "--force" == arg or "--all" == arg or "--prune" == arg) then -- 452
			index = index + 1 -- 453
		elseif ("--depth" == arg or "-b" == arg or "--branch" == arg) then -- 454
			index = index + 2 -- 455
		elseif arg and arg:sub(1, 1) == "-" then -- 456
			index = index + 1 -- 457
		else -- 459
			return arg -- 459
		end -- 452
	end -- 450
	return nil -- 460
end -- 448
local gitCommandHost -- 462
gitCommandHost = function(repoPath, command) -- 462
	local args = gitShellSplit(command) -- 463
	if not args[1] then -- 464
		return nil -- 464
	end -- 464
	do -- 465
		local _exp_0 = args[1] -- 465
		if "clone" == _exp_0 or "ls-remote" == _exp_0 then -- 466
			return gitHostFromURL(args[2]) -- 467
		elseif "fetch" == _exp_0 or "pull" == _exp_0 or "push" == _exp_0 then -- 468
			local remoteArg = gitCommandRemoteArg(args, 2) -- 469
			if not remoteArg then -- 470
				return nil -- 470
			end -- 470
			local url = gitHostFromURL(remoteArg) -- 471
			if url then -- 472
				return url -- 472
			end -- 472
			return gitHostFromURL(gitConfigRemoteURL(repoPath, remoteArg)) -- 473
		end -- 465
	end -- 465
	return nil -- 474
end -- 462
local gitAuthSelectionForCommand -- 476
gitAuthSelectionForCommand = function(repoPath, command) -- 476
	local host = gitCommandHost(repoPath, command) -- 477
	if not host then -- 478
		return nil -- 478
	end -- 478
	local items = gitCredentialsForHost(host) -- 479
	if #items == 0 then -- 480
		return nil -- 480
	end -- 480
	return { -- 481
		host = host, -- 481
		items = items -- 481
	} -- 481
end -- 476
local gitDefaultRemote -- 483
gitDefaultRemote = function(remoteStatus) -- 483
	local data = remoteStatus and remoteStatus.data -- 484
	if not (data and data.remotes and data.remotes[1]) then -- 485
		return nil -- 485
	end -- 485
	return data.remotes[1] -- 486
end -- 483
local gitCurrentBranch -- 488
gitCurrentBranch = function(branchStatus) -- 488
	local data = branchStatus and branchStatus.data -- 489
	if data and data.current and data.current ~= "" then -- 490
		return data.current -- 491
	end -- 490
	if data and data.branches then -- 492
		local _list_0 = data.branches -- 493
		for _index_0 = 1, #_list_0 do -- 493
			local branch = _list_0[_index_0] -- 493
			if branch.current then -- 494
				return branch.name -- 494
			end -- 494
		end -- 493
	end -- 492
	return nil -- 495
end -- 488
local gitHeadBranch -- 497
gitHeadBranch = function(repoPath) -- 497
	if gitInvalidRepoPath(repoPath) then -- 498
		return nil -- 498
	end -- 498
	local headPath = Path(repoPath, ".git", "HEAD") -- 499
	if not Content:exist(headPath) then -- 500
		return nil -- 500
	end -- 500
	local head = Content:load(headPath) -- 501
	if not head then -- 502
		return nil -- 502
	end -- 502
	local branch = head:match("^ref:%s*refs/heads/(.-)%s*$") -- 503
	if branch and branch ~= "" then -- 504
		return branch -- 504
	end -- 504
	return nil -- 505
end -- 497
local gitBranchesWithHead -- 507
gitBranchesWithHead = function(branchStatus, currentBranch) -- 507
	local branches = branchStatus and branchStatus.data and branchStatus.data.branches or { } -- 508
	if not (currentBranch and currentBranch ~= "") then -- 509
		return branches -- 509
	end -- 509
	for _index_0 = 1, #branches do -- 510
		local branch = branches[_index_0] -- 510
		if branch.name == currentBranch then -- 511
			return branches -- 511
		end -- 511
	end -- 510
	local withHead -- 512
	do -- 512
		local _accum_0 = { } -- 512
		local _len_0 = 1 -- 512
		for _index_0 = 1, #branches do -- 512
			local branch = branches[_index_0] -- 512
			_accum_0[_len_0] = branch -- 512
			_len_0 = _len_0 + 1 -- 512
		end -- 512
		withHead = _accum_0 -- 512
	end -- 512
	withHead[#withHead + 1] = { -- 513
		name = currentBranch, -- 513
		current = true, -- 513
		unborn = true -- 513
	} -- 513
	return withHead -- 514
end -- 507
local gitStatusMeansNotRepo -- 516
gitStatusMeansNotRepo = function(statusRes) -- 516
	local message = statusRes and (statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message)) or "" -- 517
	message = tostring(message):lower() -- 518
	return message:find("repository does not exist", 1, true) or message:find("not a git repository", 1, true) -- 519
end -- 516
local gitSummary -- 521
gitSummary = function(repoPath) -- 521
	local statusRes = gitRunSync(repoPath, "status", nil, 120) -- 522
	if not statusRes.success then -- 523
		if gitStatusMeansNotRepo(statusRes) then -- 524
			return { -- 525
				success = true, -- 525
				isRepo = false, -- 525
				message = statusRes.message, -- 525
				status = statusRes.status -- 525
			} -- 525
		end -- 524
		return { -- 526
			success = false, -- 526
			message = statusRes.message or statusRes.status and (statusRes.status.error or statusRes.status.message) or "failed to check Git repository", -- 526
			status = statusRes.status -- 526
		} -- 526
	end -- 523
	local branchRes = gitRunSync(repoPath, "branch", nil, 120) -- 527
	local remoteRes = gitRunSync(repoPath, "remote -v", nil, 120) -- 528
	local status = statusRes.status -- 529
	local branchStatus = branchRes.status -- 530
	local remoteStatus = remoteRes.status -- 531
	local currentBranch = gitCurrentBranch(branchStatus) or gitHeadBranch(repoPath) -- 532
	local branches = gitBranchesWithHead(branchStatus, currentBranch) -- 533
	local logRes = gitRunSync(repoPath, "log --metadata-only -n 100", nil, 120) -- 534
	local logStatus -- 535
	if logRes.success then -- 535
		logStatus = logRes.status -- 536
	else -- 538
		logStatus = { -- 539
			state = "done", -- 539
			kind = "log", -- 540
			repoPath = repoPath, -- 541
			progress = 1, -- 542
			message = "git log completed", -- 543
			data = { -- 544
				commits = { } -- 544
			} -- 544
		} -- 538
	end -- 535
	local hasCommit = logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] ~= nil -- 546
	local tagStatus -- 547
	if hasCommit then -- 547
		tagStatus = (gitRunSync(repoPath, "tag", nil, 120)).status -- 548
	else -- 550
		tagStatus = { -- 551
			state = "done", -- 551
			kind = "tag", -- 552
			repoPath = repoPath, -- 553
			progress = 1, -- 554
			message = "git tag completed", -- 555
			data = { -- 556
				tags = { } -- 556
			} -- 556
		} -- 550
	end -- 547
	local defaultRemote = gitDefaultRemote(remoteStatus) -- 558
	local lastCommit = nil -- 559
	if logStatus and logStatus.data and logStatus.data.commits and logStatus.data.commits[1] then -- 560
		lastCommit = logStatus.data.commits[1] -- 561
	end -- 560
	return { -- 563
		success = true, -- 563
		isRepo = true, -- 564
		clean = status.data and status.data.clean or false, -- 565
		currentBranch = currentBranch, -- 566
		defaultRemote = defaultRemote, -- 567
		remotes = remoteStatus and remoteStatus.data and remoteStatus.data.remotes or { }, -- 568
		branches = branches, -- 569
		lastCommit = lastCommit, -- 570
		status = status, -- 571
		branchStatus = branchStatus, -- 572
		remoteStatus = remoteStatus, -- 573
		historyStatus = logStatus, -- 574
		tagStatus = tagStatus -- 575
	} -- 562
end -- 521
HttpServer:post("/git/run", function(req) -- 577
	do -- 578
		local _type_0 = type(req) -- 578
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 578
		if _tab_0 then -- 578
			local body = req.body -- 578
			if body ~= nil then -- 578
				local repoPath, command, authId, optionsJSON = body.repoPath, body.command, body.authId, body.optionsJSON -- 579
				if authId and not optionsJSON then -- 580
					local credential = gitLoadCredential(authId) -- 581
					if credential then -- 581
						optionsJSON = gitAuthOptionsJSON(credential) -- 582
						DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 583
							os.time(), -- 583
							credential.id -- 583
						}) -- 583
					end -- 581
				elseif not optionsJSON then -- 584
					local authOk, authSelection = pcall(gitAuthSelectionForCommand, repoPath, command) -- 585
					if not authOk then -- 586
						authSelection = nil -- 586
					end -- 586
					if authSelection then -- 587
						if #authSelection.items == 1 then -- 588
							local credential = gitLoadCredential(authSelection.items[1].id) -- 589
							optionsJSON = gitAuthOptionsJSON(credential) -- 590
							DB:exec("update GitCredential set last_used_at = ? where id = ?", { -- 591
								os.time(), -- 591
								credential.id -- 591
							}) -- 591
						else -- 593
							return { -- 593
								success = false, -- 593
								message = "select a Git credential", -- 593
								needsCredentialSelection = true, -- 593
								host = authSelection.host, -- 593
								credentials = authSelection.items -- 593
							} -- 593
						end -- 588
					end -- 587
				end -- 580
				local jobId, err = gitStartJob(repoPath, command, optionsJSON) -- 594
				if not jobId then -- 595
					return { -- 595
						success = false, -- 595
						message = err -- 595
					} -- 595
				end -- 595
				return { -- 596
					success = true, -- 596
					jobId = jobId -- 596
				} -- 596
			end -- 578
		end -- 578
	end -- 578
	return invalidArguments -- 577
end) -- 577
HttpServer:post("/git/status", function(req) -- 598
	do -- 599
		local _type_0 = type(req) -- 599
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 599
		if _tab_0 then -- 599
			local jobId -- 599
			do -- 599
				local _obj_0 = req.body -- 599
				local _type_1 = type(_obj_0) -- 599
				if "table" == _type_1 or "userdata" == _type_1 then -- 599
					jobId = _obj_0.jobId -- 599
				end -- 599
			end -- 599
			if jobId ~= nil then -- 599
				local job = GitJobs[tonumber(jobId) or 0] -- 600
				if not job then -- 601
					return { -- 601
						success = false, -- 601
						message = "git job not found" -- 601
					} -- 601
				end -- 601
				return { -- 602
					success = true, -- 602
					status = job.status, -- 602
					command = job.command -- 602
				} -- 602
			end -- 599
		end -- 599
	end -- 599
	return invalidArguments -- 598
end) -- 598
HttpServer:post("/git/cancel", function(req) -- 604
	do -- 605
		local _type_0 = type(req) -- 605
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 605
		if _tab_0 then -- 605
			local jobId -- 605
			do -- 605
				local _obj_0 = req.body -- 605
				local _type_1 = type(_obj_0) -- 605
				if "table" == _type_1 or "userdata" == _type_1 then -- 605
					jobId = _obj_0.jobId -- 605
				end -- 605
			end -- 605
			if jobId ~= nil then -- 605
				local id = tonumber(jobId) -- 606
				if not id then -- 607
					return { -- 607
						success = false, -- 607
						message = "invalid jobId" -- 607
					} -- 607
				end -- 607
				return { -- 608
					success = Git:cancel(id) -- 608
				} -- 608
			end -- 605
		end -- 605
	end -- 605
	return invalidArguments -- 604
end) -- 604
HttpServer:postSchedule("/git/summary", function(req) -- 610
	do -- 611
		local _type_0 = type(req) -- 611
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 611
		if _tab_0 then -- 611
			local repoPath -- 611
			do -- 611
				local _obj_0 = req.body -- 611
				local _type_1 = type(_obj_0) -- 611
				if "table" == _type_1 or "userdata" == _type_1 then -- 611
					repoPath = _obj_0.repoPath -- 611
				end -- 611
			end -- 611
			if repoPath ~= nil then -- 611
				if gitInvalidRepoPath(repoPath) then -- 612
					return { -- 612
						success = false, -- 612
						message = "invalid repoPath" -- 612
					} -- 612
				end -- 612
				return gitSummary(repoPath) -- 613
			end -- 611
		end -- 611
	end -- 611
	return invalidArguments -- 610
end) -- 610
HttpServer:postSchedule("/git/status-files", function(req) -- 615
	do -- 616
		local _type_0 = type(req) -- 616
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 616
		if _tab_0 then -- 616
			local repoPath -- 616
			do -- 616
				local _obj_0 = req.body -- 616
				local _type_1 = type(_obj_0) -- 616
				if "table" == _type_1 or "userdata" == _type_1 then -- 616
					repoPath = _obj_0.repoPath -- 616
				end -- 616
			end -- 616
			if repoPath ~= nil then -- 616
				return gitRunSync(repoPath, "status", nil, 120) -- 617
			end -- 616
		end -- 616
	end -- 616
	return invalidArguments -- 615
end) -- 615
HttpServer:postSchedule("/git/discard-untracked", function(req) -- 619
	do -- 620
		local _type_0 = type(req) -- 620
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 620
		if _tab_0 then -- 620
			local body = req.body -- 620
			if body ~= nil then -- 620
				local repoPath, paths = body.repoPath, body.paths -- 621
				if gitInvalidRepoPath(repoPath) then -- 622
					return { -- 622
						success = false, -- 622
						message = "invalid repoPath" -- 622
					} -- 622
				end -- 622
				if not (type(paths) == "table") then -- 623
					return { -- 623
						success = false, -- 623
						message = "invalid paths" -- 623
					} -- 623
				end -- 623
				local statusRes = gitRunSync(repoPath, "status", nil, 10) -- 624
				if not statusRes.success then -- 625
					return statusRes -- 625
				end -- 625
				local untracked = { } -- 626
				local _list_0 = (statusRes.status.data and statusRes.status.data.files or { }) -- 627
				for _index_0 = 1, #_list_0 do -- 627
					local file = _list_0[_index_0] -- 627
					if file.staging == "?" or file.worktree == "?" then -- 628
						untracked[file.path] = true -- 629
					end -- 628
				end -- 627
				local removed = { } -- 630
				for _index_0 = 1, #paths do -- 631
					local relPath = paths[_index_0] -- 631
					relPath = tostring(relPath) -- 632
					if not gitPathInsideRepo(repoPath, relPath) then -- 633
						return { -- 633
							success = false, -- 633
							message = "unsafe path: " .. tostring(relPath) -- 633
						} -- 633
					end -- 633
					if not untracked[relPath] then -- 634
						return { -- 634
							success = false, -- 634
							message = "path is not untracked: " .. tostring(relPath) -- 634
						} -- 634
					end -- 634
				end -- 631
				for _index_0 = 1, #paths do -- 635
					local relPath = paths[_index_0] -- 635
					local targetPath = Path(repoPath, tostring(relPath)) -- 636
					if Content:exist(targetPath) then -- 637
						Content:remove(targetPath) -- 638
						removed[#removed + 1] = tostring(relPath) -- 639
					end -- 637
				end -- 635
				return { -- 640
					success = true, -- 640
					removed = removed -- 640
				} -- 640
			end -- 620
		end -- 620
	end -- 620
	return invalidArguments -- 619
end) -- 619
HttpServer:postSchedule("/git/file-diff", function(req) -- 642
	do -- 643
		local _type_0 = type(req) -- 643
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 643
		if _tab_0 then -- 643
			local body = req.body -- 643
			if body ~= nil then -- 643
				local repoPath, path, staged = body.repoPath, body.path, body.staged -- 644
				if gitInvalidRepoPath(repoPath) then -- 645
					return { -- 645
						success = false, -- 645
						message = "invalid repoPath" -- 645
					} -- 645
				end -- 645
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 646
					return { -- 646
						success = false, -- 646
						message = "unsafe path" -- 646
					} -- 646
				end -- 646
				local command -- 647
				if staged == true then -- 647
					command = "diff --staged -- " .. tostring(gitQuote(path)) -- 648
				else -- 650
					command = "diff -- " .. tostring(gitQuote(path)) -- 650
				end -- 647
				local res = gitRunSync(repoPath, command, nil, 10) -- 651
				if not res.success then -- 652
					return res -- 652
				end -- 652
				return { -- 653
					success = true, -- 653
					status = res.status, -- 653
					data = res.status and res.status.data -- 653
				} -- 653
			end -- 643
		end -- 643
	end -- 643
	return invalidArguments -- 642
end) -- 642
HttpServer:postSchedule("/git/commit-file-diff", function(req) -- 655
	do -- 656
		local _type_0 = type(req) -- 656
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 656
		if _tab_0 then -- 656
			local body = req.body -- 656
			if body ~= nil then -- 656
				local repoPath, commit, path = body.repoPath, body.commit, body.path -- 657
				if gitInvalidRepoPath(repoPath) then -- 658
					return { -- 658
						success = false, -- 658
						message = "invalid repoPath" -- 658
					} -- 658
				end -- 658
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 659
					return { -- 659
						success = false, -- 659
						message = "invalid commit" -- 659
					} -- 659
				end -- 659
				if not gitPathInsideRepo(repoPath, tostring(path)) then -- 660
					return { -- 660
						success = false, -- 660
						message = "unsafe path" -- 660
					} -- 660
				end -- 660
				local res = gitRunSync(repoPath, "diff " .. tostring(gitQuote(commit)) .. " -- " .. tostring(gitQuote(path)), nil, 10) -- 661
				if not res.success then -- 662
					return res -- 662
				end -- 662
				return { -- 663
					success = true, -- 663
					status = res.status, -- 663
					data = res.status and res.status.data -- 663
				} -- 663
			end -- 656
		end -- 656
	end -- 656
	return invalidArguments -- 655
end) -- 655
HttpServer:postSchedule("/git/history", function(req) -- 665
	do -- 666
		local _type_0 = type(req) -- 666
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 666
		if _tab_0 then -- 666
			local body = req.body -- 666
			if body ~= nil then -- 666
				local repoPath, limit = body.repoPath, body.limit -- 667
				limit = math.max(1, math.min(100, tonumber(limit) or 20)) -- 668
				return gitRunSync(repoPath, "log --metadata-only -n " .. tostring(limit), nil, 10) -- 669
			end -- 666
		end -- 666
	end -- 666
	return invalidArguments -- 665
end) -- 665
HttpServer:postSchedule("/git/remotes", function(req) -- 671
	do -- 672
		local _type_0 = type(req) -- 672
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 672
		if _tab_0 then -- 672
			local body = req.body -- 672
			if body ~= nil then -- 672
				local repoPath, command = body.repoPath, body.command -- 673
				command = command or "remote -v" -- 674
				return gitRunSync(repoPath, command, nil, 10) -- 675
			end -- 672
		end -- 672
	end -- 672
	return invalidArguments -- 671
end) -- 671
HttpServer:postSchedule("/git/branches", function(req) -- 677
	do -- 678
		local _type_0 = type(req) -- 678
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 678
		if _tab_0 then -- 678
			local body = req.body -- 678
			if body ~= nil then -- 678
				local repoPath, command = body.repoPath, body.command -- 679
				command = command or "branch" -- 680
				return gitRunSync(repoPath, command, nil, 10) -- 681
			end -- 678
		end -- 678
	end -- 678
	return invalidArguments -- 677
end) -- 677
HttpServer:postSchedule("/git/tags", function(req) -- 683
	do -- 684
		local _type_0 = type(req) -- 684
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 684
		if _tab_0 then -- 684
			local body = req.body -- 684
			if body ~= nil then -- 684
				local repoPath, command = body.repoPath, body.command -- 685
				command = command or "tag" -- 686
				return gitRunSync(repoPath, command, nil, 10) -- 687
			end -- 684
		end -- 684
	end -- 684
	return invalidArguments -- 683
end) -- 683
HttpServer:post("/git/profile/get", function() -- 689
	ensureGitTables() -- 690
	local rows = DB:query("select name, email from GitProfile where id = 1 limit 1") -- 691
	local profile -- 692
	if rows and rows[1] then -- 692
		profile = { -- 693
			name = rows[1][1], -- 693
			email = rows[1][2] -- 693
		} -- 693
	else -- 695
		profile = { -- 695
			name = "", -- 695
			email = "" -- 695
		} -- 695
	end -- 692
	return { -- 696
		success = true, -- 696
		profile = profile -- 696
	} -- 696
end) -- 689
HttpServer:post("/git/profile/save", function(req) -- 698
	do -- 699
		local _type_0 = type(req) -- 699
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 699
		if _tab_0 then -- 699
			local name -- 699
			do -- 699
				local _obj_0 = req.body -- 699
				local _type_1 = type(_obj_0) -- 699
				if "table" == _type_1 or "userdata" == _type_1 then -- 699
					name = _obj_0.name -- 699
				end -- 699
			end -- 699
			local email -- 699
			do -- 699
				local _obj_0 = req.body -- 699
				local _type_1 = type(_obj_0) -- 699
				if "table" == _type_1 or "userdata" == _type_1 then -- 699
					email = _obj_0.email -- 699
				end -- 699
			end -- 699
			if name ~= nil and email ~= nil then -- 699
				ensureGitTables() -- 700
				DB:exec("insert into GitProfile(id, name, email, updated_at) values(1, ?, ?, ?) on conflict(id) do update set name = excluded.name, email = excluded.email, updated_at = excluded.updated_at", { -- 702
					tostring(name or ""), -- 702
					tostring(email or ""), -- 703
					os.time() -- 704
				}) -- 701
				return { -- 706
					success = true -- 706
				} -- 706
			end -- 699
		end -- 699
	end -- 699
	return invalidArguments -- 698
end) -- 698
HttpServer:post("/git/auth/list", function(req) -- 708
	ensureGitTables() -- 709
	local host = nil -- 710
	do -- 711
		local _type_0 = type(req) -- 711
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 711
		if _tab_0 then -- 711
			local body = req.body -- 711
			if body ~= nil then -- 711
				host = body.host -- 712
			end -- 711
		end -- 711
	end -- 711
	local rows -- 713
	if host and host ~= "" then -- 713
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential where host = ? order by host asc, label asc, id asc", { -- 714
			tostring(host):lower() -- 714
		}) -- 714
	else -- 716
		rows = DB:query("select id, host, label, type, username, created_at, updated_at, last_used_at from GitCredential order by host asc, label asc, id asc") -- 716
	end -- 713
	local items -- 717
	if rows then -- 717
		local _accum_0 = { } -- 717
		local _len_0 = 1 -- 717
		for _index_0 = 1, #rows do -- 717
			local row = rows[_index_0] -- 717
			_accum_0[_len_0] = gitCredentialToPublic(row) -- 717
			_len_0 = _len_0 + 1 -- 717
		end -- 717
		items = _accum_0 -- 717
	else -- 717
		items = { } -- 717
	end -- 717
	return { -- 718
		success = true, -- 718
		items = items -- 718
	} -- 718
end) -- 708
HttpServer:postSchedule("/git/auth/match", function(req) -- 720
	do -- 721
		local _type_0 = type(req) -- 721
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 721
		if _tab_0 then -- 721
			local body = req.body -- 721
			if body ~= nil then -- 721
				if not (type(body) == "table") then -- 722
					return invalidArguments -- 722
				end -- 722
				local repoPath, command, url = body.repoPath, body.command, body.url -- 723
				if url ~= nil and type(url) ~= "string" then -- 724
					return invalidArguments -- 724
				end -- 724
				if not (type(url) == "string" and url ~= "") then -- 725
					if not (type(repoPath) == "string" and type(command) == "string") then -- 726
						return invalidArguments -- 726
					end -- 726
				end -- 725
				local host -- 727
				if url and url ~= "" then -- 727
					host = gitHostFromURL(url) -- 727
				else -- 727
					host = gitCommandHost(repoPath, command) -- 727
				end -- 727
				if not host then -- 728
					return { -- 728
						success = false, -- 728
						message = "git host is required" -- 728
					} -- 728
				end -- 728
				local items = gitCredentialsForHost(host) -- 729
				return { -- 730
					success = true, -- 730
					host = host, -- 730
					items = items, -- 730
					needsSelection = #items > 1, -- 730
					authId = (#items == 1 and items[1].id or nil) -- 730
				} -- 730
			end -- 721
		end -- 721
	end -- 721
	return invalidArguments -- 720
end) -- 720
HttpServer:post("/git/auth/save", function(req) -- 732
	do -- 733
		local _type_0 = type(req) -- 733
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 733
		if _tab_0 then -- 733
			local body = req.body -- 733
			if body ~= nil then -- 733
				local id, host, label, username, password, token = body.id, body.host, body.label, body.username, body.password, body.token -- 734
				host = tostring(host or ""):lower():match("^%s*(.-)%s*$") -- 735
				label = tostring(label or ""):match("^%s*(.-)%s*$") -- 736
				local credentialType = tostring(body.type or "token") -- 737
				username = tostring(username or "") -- 738
				local secret -- 739
				if credentialType == "basic" then -- 739
					secret = tostring(password or "") -- 739
				else -- 739
					secret = tostring(token or password or "") -- 739
				end -- 739
				if host == "" then -- 740
					return { -- 740
						success = false, -- 740
						message = "host is required" -- 740
					} -- 740
				end -- 740
				if label == "" then -- 741
					return { -- 741
						success = false, -- 741
						message = "label is required" -- 741
					} -- 741
				end -- 741
				if secret == "" then -- 742
					return { -- 742
						success = false, -- 742
						message = "secret is required" -- 742
					} -- 742
				end -- 742
				if not (("basic" == credentialType or "token" == credentialType)) then -- 743
					return { -- 743
						success = false, -- 743
						message = "invalid type" -- 743
					} -- 743
				end -- 743
				ensureGitTables() -- 744
				local now = os.time() -- 745
				if id then -- 746
					DB:exec("update GitCredential set host = ?, label = ?, type = ?, username = ?, secret = ?, updated_at = ? where id = ?", { -- 748
						host, -- 748
						label, -- 748
						credentialType, -- 748
						username, -- 748
						secret, -- 748
						now, -- 748
						(tonumber(id) or 0) -- 748
					}) -- 747
					return { -- 750
						success = true, -- 750
						id = tonumber(id) -- 750
					} -- 750
				else -- 752
					DB:exec("insert into GitCredential(host, label, type, username, secret, created_at, updated_at) values(?, ?, ?, ?, ?, ?, ?)", { -- 753
						host, -- 753
						label, -- 753
						credentialType, -- 753
						username, -- 753
						secret, -- 753
						now, -- 753
						now -- 753
					}) -- 752
					local rows = DB:query("select last_insert_rowid()") -- 755
					return { -- 756
						success = true, -- 756
						id = rows and rows[1] and rows[1][1] -- 756
					} -- 756
				end -- 746
			end -- 733
		end -- 733
	end -- 733
	return invalidArguments -- 732
end) -- 732
HttpServer:post("/git/auth/delete", function(req) -- 758
	do -- 759
		local _type_0 = type(req) -- 759
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 759
		if _tab_0 then -- 759
			local id -- 759
			do -- 759
				local _obj_0 = req.body -- 759
				local _type_1 = type(_obj_0) -- 759
				if "table" == _type_1 or "userdata" == _type_1 then -- 759
					id = _obj_0.id -- 759
				end -- 759
			end -- 759
			if id ~= nil then -- 759
				ensureGitTables() -- 760
				local credentialId = tonumber(id) or 0 -- 761
				DB:exec("delete from GitCredential where id = ?", { -- 762
					credentialId -- 762
				}) -- 762
				return { -- 763
					success = true -- 763
				} -- 763
			end -- 759
		end -- 759
	end -- 759
	return invalidArguments -- 758
end) -- 758
HttpServer:postSchedule("/git/auth/test", function(req) -- 765
	do -- 766
		local _type_0 = type(req) -- 766
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 766
		if _tab_0 then -- 766
			local body = req.body -- 766
			if body ~= nil then -- 766
				local repoPath, url, authId = body.repoPath, body.url, body.authId -- 767
				local credential = gitLoadCredential(authId) -- 768
				local optionsJSON = gitAuthOptionsJSON(credential) -- 769
				return gitRunSync(repoPath, "ls-remote " .. tostring(gitQuote(url)), optionsJSON, 20) -- 770
			end -- 766
		end -- 766
	end -- 766
	return invalidArguments -- 765
end) -- 765
HttpServer:post("/agent/storage/usage", function() -- 773
	return AgentStorage.getStorageUsage() -- 773
end) -- 773
HttpServer:post("/agent/session/create", function(req) -- 775
	do -- 776
		local _type_0 = type(req) -- 776
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 776
		if _tab_0 then -- 776
			local projectRoot -- 776
			do -- 776
				local _obj_0 = req.body -- 776
				local _type_1 = type(_obj_0) -- 776
				if "table" == _type_1 or "userdata" == _type_1 then -- 776
					projectRoot = _obj_0.projectRoot -- 776
				end -- 776
			end -- 776
			local title -- 776
			do -- 776
				local _obj_0 = req.body -- 776
				local _type_1 = type(_obj_0) -- 776
				if "table" == _type_1 or "userdata" == _type_1 then -- 776
					title = _obj_0.title -- 776
				end -- 776
			end -- 776
			if projectRoot ~= nil and title ~= nil then -- 776
				return AgentSession.createSession(projectRoot, title) -- 777
			end -- 776
		end -- 776
	end -- 776
	return invalidArguments -- 775
end) -- 775
HttpServer:post("/agent/session/create-sub", function(req) -- 779
	do -- 780
		local _type_0 = type(req) -- 780
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 780
		if _tab_0 then -- 780
			local parentSessionId -- 780
			do -- 780
				local _obj_0 = req.body -- 780
				local _type_1 = type(_obj_0) -- 780
				if "table" == _type_1 or "userdata" == _type_1 then -- 780
					parentSessionId = _obj_0.parentSessionId -- 780
				end -- 780
			end -- 780
			local title -- 780
			do -- 780
				local _obj_0 = req.body -- 780
				local _type_1 = type(_obj_0) -- 780
				if "table" == _type_1 or "userdata" == _type_1 then -- 780
					title = _obj_0.title -- 780
				end -- 780
			end -- 780
			if parentSessionId ~= nil and title ~= nil then -- 780
				return AgentSession.createSubSession(parentSessionId, title) -- 781
			end -- 780
		end -- 780
	end -- 780
	return invalidArguments -- 779
end) -- 779
HttpServer:post("/agent/session/get", function(req) -- 783
	do -- 784
		local _type_0 = type(req) -- 784
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 784
		if _tab_0 then -- 784
			local sessionId -- 784
			do -- 784
				local _obj_0 = req.body -- 784
				local _type_1 = type(_obj_0) -- 784
				if "table" == _type_1 or "userdata" == _type_1 then -- 784
					sessionId = _obj_0.sessionId -- 784
				end -- 784
			end -- 784
			if sessionId ~= nil then -- 784
				return AgentSession.getSession(sessionId) -- 785
			end -- 784
		end -- 784
	end -- 784
	return invalidArguments -- 783
end) -- 783
HttpServer:post("/agent/vision/asset", function(req) -- 787
	do -- 788
		local _type_0 = type(req) -- 788
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 788
		if _tab_0 then -- 788
			local sessionId -- 788
			do -- 788
				local _obj_0 = req.body -- 788
				local _type_1 = type(_obj_0) -- 788
				if "table" == _type_1 or "userdata" == _type_1 then -- 788
					sessionId = _obj_0.sessionId -- 788
				end -- 788
			end -- 788
			local path -- 788
			do -- 788
				local _obj_0 = req.body -- 788
				local _type_1 = type(_obj_0) -- 788
				if "table" == _type_1 or "userdata" == _type_1 then -- 788
					path = _obj_0.path -- 788
				end -- 788
			end -- 788
			if sessionId ~= nil and path ~= nil then -- 788
				return AgentVisionAssets.getSessionVisionImageFromPath(sessionId, path) -- 789
			end -- 788
		end -- 788
	end -- 788
	return invalidArguments -- 787
end) -- 787
HttpServer:post("/agent/session/mode", function(req) -- 791
	do -- 792
		local _type_0 = type(req) -- 792
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 792
		if _tab_0 then -- 792
			local sessionId -- 792
			do -- 792
				local _obj_0 = req.body -- 792
				local _type_1 = type(_obj_0) -- 792
				if "table" == _type_1 or "userdata" == _type_1 then -- 792
					sessionId = _obj_0.sessionId -- 792
				end -- 792
			end -- 792
			local workMode -- 792
			do -- 792
				local _obj_0 = req.body -- 792
				local _type_1 = type(_obj_0) -- 792
				if "table" == _type_1 or "userdata" == _type_1 then -- 792
					workMode = _obj_0.workMode -- 792
				end -- 792
			end -- 792
			if sessionId ~= nil and workMode ~= nil then -- 792
				return AgentSession.setWorkMode(sessionId, workMode) -- 793
			end -- 792
		end -- 792
	end -- 792
	return invalidArguments -- 791
end) -- 791
HttpServer:post("/agent/session/send", function(req) -- 795
	do -- 796
		local _type_0 = type(req) -- 796
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 796
		if _tab_0 then -- 796
			local sessionId -- 796
			do -- 796
				local _obj_0 = req.body -- 796
				local _type_1 = type(_obj_0) -- 796
				if "table" == _type_1 or "userdata" == _type_1 then -- 796
					sessionId = _obj_0.sessionId -- 796
				end -- 796
			end -- 796
			local prompt -- 796
			do -- 796
				local _obj_0 = req.body -- 796
				local _type_1 = type(_obj_0) -- 796
				if "table" == _type_1 or "userdata" == _type_1 then -- 796
					prompt = _obj_0.prompt -- 796
				end -- 796
			end -- 796
			if sessionId ~= nil and prompt ~= nil then -- 796
				return AgentSession.sendPrompt(sessionId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId, nil, nil, req.body.submission) -- 797
			end -- 796
		end -- 796
	end -- 796
	return invalidArguments -- 795
end) -- 795
HttpServer:post("/agent/session/send-local", function(req) -- 799
	do -- 800
		local _type_0 = type(req) -- 800
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 800
		if _tab_0 then -- 800
			local sessionId -- 800
			do -- 800
				local _obj_0 = req.body -- 800
				local _type_1 = type(_obj_0) -- 800
				if "table" == _type_1 or "userdata" == _type_1 then -- 800
					sessionId = _obj_0.sessionId -- 800
				end -- 800
			end -- 800
			local prompt -- 800
			do -- 800
				local _obj_0 = req.body -- 800
				local _type_1 = type(_obj_0) -- 800
				if "table" == _type_1 or "userdata" == _type_1 then -- 800
					prompt = _obj_0.prompt -- 800
				end -- 800
			end -- 800
			local localAgentConfigId -- 800
			do -- 800
				local _obj_0 = req.body -- 800
				local _type_1 = type(_obj_0) -- 800
				if "table" == _type_1 or "userdata" == _type_1 then -- 800
					localAgentConfigId = _obj_0.localAgentConfigId -- 800
				end -- 800
			end -- 800
			if sessionId ~= nil and prompt ~= nil and localAgentConfigId ~= nil then -- 800
				return AgentSession.sendLocalPrompt(sessionId, prompt, localAgentConfigId, req.body.submission) -- 801
			end -- 800
		end -- 800
	end -- 800
	return invalidArguments -- 799
end) -- 799
HttpServer:post("/agent/session/local/new", function(req) -- 803
	do -- 804
		local _type_0 = type(req) -- 804
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 804
		if _tab_0 then -- 804
			local sessionId -- 804
			do -- 804
				local _obj_0 = req.body -- 804
				local _type_1 = type(_obj_0) -- 804
				if "table" == _type_1 or "userdata" == _type_1 then -- 804
					sessionId = _obj_0.sessionId -- 804
				end -- 804
			end -- 804
			if sessionId ~= nil then -- 804
				return AgentLocalAgent.abandonSession(sessionId) -- 805
			end -- 804
		end -- 804
	end -- 804
	return invalidArguments -- 803
end) -- 803
HttpServer:post("/agent/session/local/info", function(req) -- 807
	do -- 808
		local _type_0 = type(req) -- 808
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 808
		if _tab_0 then -- 808
			local sessionId -- 808
			do -- 808
				local _obj_0 = req.body -- 808
				local _type_1 = type(_obj_0) -- 808
				if "table" == _type_1 or "userdata" == _type_1 then -- 808
					sessionId = _obj_0.sessionId -- 808
				end -- 808
			end -- 808
			if sessionId ~= nil then -- 808
				local info = AgentLocalAgent.getSessionInfo(sessionId) -- 809
				return { -- 810
					success = true, -- 810
					info = info -- 810
				} -- 810
			end -- 808
		end -- 808
	end -- 808
	return invalidArguments -- 807
end) -- 807
HttpServer:post("/agent/session/continue", function(req) -- 812
	do -- 813
		local _type_0 = type(req) -- 813
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 813
		if _tab_0 then -- 813
			local sessionId -- 813
			do -- 813
				local _obj_0 = req.body -- 813
				local _type_1 = type(_obj_0) -- 813
				if "table" == _type_1 or "userdata" == _type_1 then -- 813
					sessionId = _obj_0.sessionId -- 813
				end -- 813
			end -- 813
			if sessionId ~= nil then -- 813
				return AgentSession.continuePrompt(sessionId, req.body.disabledAgentTools, req.body.llmConfigId) -- 814
			end -- 813
		end -- 813
	end -- 813
	return invalidArguments -- 812
end) -- 812
HttpServer:post("/agent/session/finish-handoff", function(req) -- 816
	do -- 817
		local _type_0 = type(req) -- 817
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 817
		if _tab_0 then -- 817
			local sessionId -- 817
			do -- 817
				local _obj_0 = req.body -- 817
				local _type_1 = type(_obj_0) -- 817
				if "table" == _type_1 or "userdata" == _type_1 then -- 817
					sessionId = _obj_0.sessionId -- 817
				end -- 817
			end -- 817
			if sessionId ~= nil then -- 817
				return AgentSession.finishSubSessionHandoff(sessionId, req.body.llmConfigId) -- 818
			end -- 817
		end -- 817
	end -- 817
	return invalidArguments -- 816
end) -- 816
HttpServer:post("/agent/session/resend", function(req) -- 820
	do -- 821
		local _type_0 = type(req) -- 821
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 821
		if _tab_0 then -- 821
			local sessionId -- 821
			do -- 821
				local _obj_0 = req.body -- 821
				local _type_1 = type(_obj_0) -- 821
				if "table" == _type_1 or "userdata" == _type_1 then -- 821
					sessionId = _obj_0.sessionId -- 821
				end -- 821
			end -- 821
			local messageId -- 821
			do -- 821
				local _obj_0 = req.body -- 821
				local _type_1 = type(_obj_0) -- 821
				if "table" == _type_1 or "userdata" == _type_1 then -- 821
					messageId = _obj_0.messageId -- 821
				end -- 821
			end -- 821
			local prompt -- 821
			do -- 821
				local _obj_0 = req.body -- 821
				local _type_1 = type(_obj_0) -- 821
				if "table" == _type_1 or "userdata" == _type_1 then -- 821
					prompt = _obj_0.prompt -- 821
				end -- 821
			end -- 821
			if sessionId ~= nil and messageId ~= nil and prompt ~= nil then -- 821
				return AgentSession.resendPrompt(sessionId, messageId, prompt, req.body.disabledAgentTools, req.body.workMode, req.body.llmConfigId) -- 822
			end -- 821
		end -- 821
	end -- 821
	return invalidArguments -- 820
end) -- 820
HttpServer:post("/agent/session/questionnaire/respond", function(req) -- 824
	do -- 825
		local _type_0 = type(req) -- 825
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 825
		if _tab_0 then -- 825
			local sessionId -- 825
			do -- 825
				local _obj_0 = req.body -- 825
				local _type_1 = type(_obj_0) -- 825
				if "table" == _type_1 or "userdata" == _type_1 then -- 825
					sessionId = _obj_0.sessionId -- 825
				end -- 825
			end -- 825
			local questionnaireId -- 825
			do -- 825
				local _obj_0 = req.body -- 825
				local _type_1 = type(_obj_0) -- 825
				if "table" == _type_1 or "userdata" == _type_1 then -- 825
					questionnaireId = _obj_0.questionnaireId -- 825
				end -- 825
			end -- 825
			local answers -- 825
			do -- 825
				local _obj_0 = req.body -- 825
				local _type_1 = type(_obj_0) -- 825
				if "table" == _type_1 or "userdata" == _type_1 then -- 825
					answers = _obj_0.answers -- 825
				end -- 825
			end -- 825
			if sessionId ~= nil and questionnaireId ~= nil and answers ~= nil then -- 825
				return AgentSession.respondQuestionnaire(sessionId, questionnaireId, answers, req.body.llmConfigId) -- 826
			end -- 825
		end -- 825
	end -- 825
	return invalidArguments -- 824
end) -- 824
HttpServer:post("/agent/session/questionnaire/cancel", function(req) -- 828
	do -- 829
		local _type_0 = type(req) -- 829
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 829
		if _tab_0 then -- 829
			local sessionId -- 829
			do -- 829
				local _obj_0 = req.body -- 829
				local _type_1 = type(_obj_0) -- 829
				if "table" == _type_1 or "userdata" == _type_1 then -- 829
					sessionId = _obj_0.sessionId -- 829
				end -- 829
			end -- 829
			local questionnaireId -- 829
			do -- 829
				local _obj_0 = req.body -- 829
				local _type_1 = type(_obj_0) -- 829
				if "table" == _type_1 or "userdata" == _type_1 then -- 829
					questionnaireId = _obj_0.questionnaireId -- 829
				end -- 829
			end -- 829
			if sessionId ~= nil and questionnaireId ~= nil then -- 829
				return AgentSession.cancelQuestionnaire(sessionId, questionnaireId, req.body.llmConfigId) -- 830
			end -- 829
		end -- 829
	end -- 829
	return invalidArguments -- 828
end) -- 828
HttpServer:post("/agent/task/status", function(req) -- 832
	do -- 833
		local _type_0 = type(req) -- 833
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 833
		if _tab_0 then -- 833
			local sessionId -- 833
			do -- 833
				local _obj_0 = req.body -- 833
				local _type_1 = type(_obj_0) -- 833
				if "table" == _type_1 or "userdata" == _type_1 then -- 833
					sessionId = _obj_0.sessionId -- 833
				end -- 833
			end -- 833
			if sessionId ~= nil then -- 833
				local res = AgentSession.getSession(sessionId) -- 834
				if not res.success then -- 835
					return res -- 835
				end -- 835
				local taskId = res.session.currentTaskId -- 836
				local checkpoints -- 837
				if taskId then -- 837
					checkpoints = AgentTools.listCheckpoints(taskId) -- 837
				else -- 837
					checkpoints = { } -- 837
				end -- 837
				return { -- 839
					success = true, -- 839
					session = res.session, -- 840
					relatedSessions = res.relatedSessions, -- 841
					spawnInfo = res.spawnInfo, -- 842
					messages = res.messages, -- 843
					steps = res.steps, -- 844
					checkpoints = checkpoints, -- 845
					pendingQuestionnaire = res.pendingQuestionnaire, -- 846
					hasActivePlan = res.hasActivePlan -- 847
				} -- 838
			end -- 833
		end -- 833
	end -- 833
	return invalidArguments -- 832
end) -- 832
HttpServer:post("/agent/task/running", function() -- 849
	local res = AgentSession.listRunningSessions() -- 850
	if res.success and #res.sessions == 0 then -- 851
		res.sessions = nil -- 852
	end -- 851
	return res -- 853
end) -- 849
HttpServer:post("/agent/task/stop", function(req) -- 855
	do -- 856
		local _type_0 = type(req) -- 856
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 856
		if _tab_0 then -- 856
			local sessionId -- 856
			do -- 856
				local _obj_0 = req.body -- 856
				local _type_1 = type(_obj_0) -- 856
				if "table" == _type_1 or "userdata" == _type_1 then -- 856
					sessionId = _obj_0.sessionId -- 856
				end -- 856
			end -- 856
			if sessionId ~= nil then -- 856
				return AgentSession.stopSessionTask(sessionId) -- 857
			end -- 856
		end -- 856
	end -- 856
	return invalidArguments -- 855
end) -- 855
HttpServer:post("/agent/checkpoint/list", function(req) -- 859
	do -- 860
		local _type_0 = type(req) -- 860
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 860
		if _tab_0 then -- 860
			local taskId -- 860
			do -- 860
				local _obj_0 = req.body -- 860
				local _type_1 = type(_obj_0) -- 860
				if "table" == _type_1 or "userdata" == _type_1 then -- 860
					taskId = _obj_0.taskId -- 860
				end -- 860
			end -- 860
			local sessionId -- 860
			do -- 860
				local _obj_0 = req.body -- 860
				local _type_1 = type(_obj_0) -- 860
				if "table" == _type_1 or "userdata" == _type_1 then -- 860
					sessionId = _obj_0.sessionId -- 860
				end -- 860
			end -- 860
			if sessionId ~= nil then -- 860
				if not taskId and sessionId then -- 861
					taskId = AgentSession.getCurrentTaskId(sessionId) -- 862
				end -- 861
				if not taskId then -- 863
					return { -- 863
						success = false, -- 863
						message = "task not found" -- 863
					} -- 863
				end -- 863
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 864
				if not access.success then -- 865
					return access -- 865
				end -- 865
				return { -- 867
					success = true, -- 867
					taskId = taskId, -- 868
					checkpoints = AgentTools.listCheckpoints(taskId) -- 869
				} -- 866
			end -- 860
		end -- 860
	end -- 860
	return invalidArguments -- 859
end) -- 859
HttpServer:post("/agent/checkpoint/diff", function(req) -- 871
	do -- 872
		local _type_0 = type(req) -- 872
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 872
		if _tab_0 then -- 872
			local sessionId -- 872
			do -- 872
				local _obj_0 = req.body -- 872
				local _type_1 = type(_obj_0) -- 872
				if "table" == _type_1 or "userdata" == _type_1 then -- 872
					sessionId = _obj_0.sessionId -- 872
				end -- 872
			end -- 872
			local checkpointId -- 872
			do -- 872
				local _obj_0 = req.body -- 872
				local _type_1 = type(_obj_0) -- 872
				if "table" == _type_1 or "userdata" == _type_1 then -- 872
					checkpointId = _obj_0.checkpointId -- 872
				end -- 872
			end -- 872
			if sessionId ~= nil and checkpointId ~= nil then -- 872
				if not (checkpointId > 0) then -- 873
					return { -- 873
						success = false, -- 873
						message = "invalid checkpointId" -- 873
					} -- 873
				end -- 873
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 874
				if not access.success then -- 875
					return access -- 875
				end -- 875
				return AgentTools.getCheckpointDiff(checkpointId) -- 876
			end -- 872
		end -- 872
	end -- 872
	return invalidArguments -- 871
end) -- 871
HttpServer:post("/agent/task/diff", function(req) -- 878
	do -- 879
		local _type_0 = type(req) -- 879
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 879
		if _tab_0 then -- 879
			local sessionId -- 879
			do -- 879
				local _obj_0 = req.body -- 879
				local _type_1 = type(_obj_0) -- 879
				if "table" == _type_1 or "userdata" == _type_1 then -- 879
					sessionId = _obj_0.sessionId -- 879
				end -- 879
			end -- 879
			local taskId -- 879
			do -- 879
				local _obj_0 = req.body -- 879
				local _type_1 = type(_obj_0) -- 879
				if "table" == _type_1 or "userdata" == _type_1 then -- 879
					taskId = _obj_0.taskId -- 879
				end -- 879
			end -- 879
			if sessionId ~= nil and taskId ~= nil then -- 879
				if not (taskId > 0) then -- 880
					return { -- 880
						success = false, -- 880
						message = "invalid taskId" -- 880
					} -- 880
				end -- 880
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 881
				if not access.success then -- 882
					return access -- 882
				end -- 882
				return AgentTools.getTaskChangeSetDiff(taskId) -- 883
			end -- 879
		end -- 879
	end -- 879
	return invalidArguments -- 878
end) -- 878
HttpServer:post("/agent/checkpoint/rollback", function(req) -- 885
	do -- 886
		local _type_0 = type(req) -- 886
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 886
		if _tab_0 then -- 886
			local sessionId -- 886
			do -- 886
				local _obj_0 = req.body -- 886
				local _type_1 = type(_obj_0) -- 886
				if "table" == _type_1 or "userdata" == _type_1 then -- 886
					sessionId = _obj_0.sessionId -- 886
				end -- 886
			end -- 886
			local checkpointId -- 886
			do -- 886
				local _obj_0 = req.body -- 886
				local _type_1 = type(_obj_0) -- 886
				if "table" == _type_1 or "userdata" == _type_1 then -- 886
					checkpointId = _obj_0.checkpointId -- 886
				end -- 886
			end -- 886
			if sessionId ~= nil and checkpointId ~= nil then -- 886
				if not (checkpointId > 0) then -- 887
					return { -- 887
						success = false, -- 887
						message = "invalid checkpointId" -- 887
					} -- 887
				end -- 887
				local access = AgentSession.validateCheckpointAccess(sessionId, checkpointId) -- 888
				if not access.success then -- 889
					return access -- 889
				end -- 889
				local rollbackRes = AgentTools.rollbackCheckpoint(checkpointId, access.session.projectRoot) -- 890
				if not rollbackRes.success then -- 891
					return rollbackRes -- 891
				end -- 891
				return { -- 893
					success = true, -- 893
					checkpointId = rollbackRes.checkpointId -- 894
				} -- 892
			end -- 886
		end -- 886
	end -- 886
	return invalidArguments -- 885
end) -- 885
HttpServer:post("/agent/task/rollback", function(req) -- 896
	do -- 897
		local _type_0 = type(req) -- 897
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 897
		if _tab_0 then -- 897
			local sessionId -- 897
			do -- 897
				local _obj_0 = req.body -- 897
				local _type_1 = type(_obj_0) -- 897
				if "table" == _type_1 or "userdata" == _type_1 then -- 897
					sessionId = _obj_0.sessionId -- 897
				end -- 897
			end -- 897
			local taskId -- 897
			do -- 897
				local _obj_0 = req.body -- 897
				local _type_1 = type(_obj_0) -- 897
				if "table" == _type_1 or "userdata" == _type_1 then -- 897
					taskId = _obj_0.taskId -- 897
				end -- 897
			end -- 897
			if sessionId ~= nil and taskId ~= nil then -- 897
				if not (taskId > 0) then -- 898
					return { -- 898
						success = false, -- 898
						message = "invalid taskId" -- 898
					} -- 898
				end -- 898
				local access = AgentSession.validateTaskAccess(sessionId, taskId) -- 899
				if not access.success then -- 900
					return access -- 900
				end -- 900
				local rollbackRes = AgentTools.rollbackTaskChangeSet(taskId, access.session.projectRoot) -- 901
				if not rollbackRes.success then -- 902
					return rollbackRes -- 902
				end -- 902
				return { -- 904
					success = true, -- 904
					taskId = rollbackRes.taskId, -- 905
					checkpointId = rollbackRes.checkpointId, -- 906
					checkpointCount = rollbackRes.checkpointCount -- 907
				} -- 903
			end -- 897
		end -- 897
	end -- 897
	return invalidArguments -- 896
end) -- 896
local getSearchPath -- 909
getSearchPath = function(file) -- 909
	do -- 910
		local dir = getProjectDirFromFile(file) -- 910
		if dir then -- 910
			return Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 911
		end -- 910
	end -- 910
	return "" -- 909
end -- 909
local getSearchFolders -- 913
getSearchFolders = function(file) -- 913
	do -- 914
		local dir = getProjectDirFromFile(file) -- 914
		if dir then -- 914
			return { -- 916
				Path(dir, "Script"), -- 916
				dir -- 917
			} -- 915
		end -- 914
	end -- 914
	return { } -- 913
end -- 913
local disabledCheckForLua = { -- 920
	"incompatible number of returns", -- 920
	"unknown", -- 921
	"cannot index", -- 922
	"module not found", -- 923
	"don't know how to resolve", -- 924
	"ContainerItem", -- 925
	"cannot resolve a type", -- 926
	"invalid key", -- 927
	"inconsistent index type", -- 928
	"cannot use operator", -- 929
	"attempting ipairs loop", -- 930
	"expects record or nominal", -- 931
	"variable is not being assigned", -- 932
	"<invalid type>", -- 933
	"<any type>", -- 934
	"using the '#' operator", -- 935
	"can't match a record", -- 936
	"redeclaration of variable", -- 937
	"cannot apply pairs", -- 938
	"not a function", -- 939
	"to%-be%-closed" -- 940
} -- 919
local yueCheck -- 942
yueCheck = function(file, content, lax) -- 942
	local isTIC80, tic80APIs = CheckTIC80Code(content) -- 943
	if isTIC80 then -- 944
		content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 945
	end -- 944
	local searchPath = getSearchPath(file) -- 946
	local checkResult, luaCodes = yue.checkAsync(content, searchPath, lax) -- 947
	local info = { } -- 948
	local globals = { } -- 949
	for _index_0 = 1, #checkResult do -- 950
		local _des_0 = checkResult[_index_0] -- 950
		local t, msg, line, col = _des_0[1], _des_0[2], _des_0[3], _des_0[4] -- 950
		if "error" == t then -- 951
			info[#info + 1] = { -- 952
				"syntax", -- 952
				file, -- 952
				line, -- 952
				col, -- 952
				msg -- 952
			} -- 952
		elseif "global" == t then -- 953
			globals[#globals + 1] = { -- 954
				msg, -- 954
				line, -- 954
				col -- 954
			} -- 954
		end -- 951
	end -- 950
	if luaCodes then -- 955
		local success, lintResult = LintYueGlobals(luaCodes, globals, false) -- 956
		if success then -- 957
			luaCodes = luaCodes:gsub("%s*local%s*_ENV%s*=%s*Dora%([^%)]-%)[^\n\r]+[\n\r%s]*", "\n") -- 958
			if not (lintResult == "") then -- 959
				lintResult = lintResult .. "\n" -- 959
			end -- 959
			luaCodes = "-- [yue]: " .. tostring(file) .. "\n" .. tostring(lintResult) .. luaCodes -- 960
		else -- 961
			for _index_0 = 1, #lintResult do -- 961
				local _des_0 = lintResult[_index_0] -- 961
				local name, line, col = _des_0[1], _des_0[2], _des_0[3] -- 961
				if isTIC80 and tic80APIs[name] then -- 962
					goto _continue_0 -- 962
				end -- 962
				info[#info + 1] = { -- 963
					"syntax", -- 963
					file, -- 963
					line, -- 963
					col, -- 963
					"invalid global variable" -- 963
				} -- 963
				::_continue_0:: -- 962
			end -- 961
		end -- 957
	end -- 955
	return luaCodes, info -- 964
end -- 942
local luaCheck -- 966
luaCheck = function(file, content) -- 966
	local res, err = load(content, "check") -- 967
	if not res then -- 968
		local line, msg = err:match(".*:(%d+):%s*(.*)") -- 969
		return { -- 970
			success = false, -- 970
			info = { -- 970
				{ -- 970
					"syntax", -- 970
					file, -- 970
					tonumber(line), -- 970
					0, -- 970
					msg -- 970
				} -- 970
			} -- 970
		} -- 970
	end -- 968
	local success, info = teal.checkAsync(content, file, true, "") -- 971
	if info then -- 972
		do -- 973
			local _accum_0 = { } -- 973
			local _len_0 = 1 -- 973
			for _index_0 = 1, #info do -- 973
				local item = info[_index_0] -- 973
				local useCheck = true -- 974
				if item[1] == "global" and "string" == type(item[5]) and item[5]:match("^cannot create global variable '__TS__") then -- 977
					goto _continue_0 -- 977
				end -- 977
				if item[1] ~= "global" and not item[5]:match("unused") then -- 978
					for _index_1 = 1, #disabledCheckForLua do -- 979
						local check = disabledCheckForLua[_index_1] -- 979
						if item[5]:match(check) then -- 980
							useCheck = false -- 981
						end -- 980
					end -- 979
				end -- 978
				if not useCheck then -- 982
					goto _continue_0 -- 982
				end -- 982
				do -- 983
					local _exp_0 = item[1] -- 983
					if "global" == _exp_0 then -- 984
						item[1] = "syntax" -- 985
					elseif "type" == _exp_0 then -- 986
						item[1] = "warning" -- 987
					elseif "parsing" == _exp_0 or "syntax" == _exp_0 then -- 988
						goto _continue_0 -- 989
					end -- 983
				end -- 983
				_accum_0[_len_0] = item -- 990
				_len_0 = _len_0 + 1 -- 974
				::_continue_0:: -- 974
			end -- 973
			info = _accum_0 -- 973
		end -- 973
		local hasHardError = false -- 995
		for _index_0 = 1, #info do -- 996
			local item = info[_index_0] -- 996
			if item[1] ~= "warning" then -- 997
				hasHardError = true -- 998
				break -- 999
			end -- 997
		end -- 996
		if not hasHardError then -- 1000
			info = nil -- 1001
			success = true -- 1002
		end -- 1000
	end -- 972
	return { -- 1003
		success = success, -- 1003
		info = info -- 1003
	} -- 1003
end -- 966
local luaCheckWithLineInfo -- 1005
luaCheckWithLineInfo = function(file, luaCodes) -- 1005
	local res = luaCheck(file, luaCodes) -- 1006
	local info = { } -- 1007
	if not res.success then -- 1008
		local current = 1 -- 1009
		local lastLine = 1 -- 1010
		local lineMap = { } -- 1011
		for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1012
			local num = lineCode:match("--%s*(%d+)%s*$") -- 1013
			if num then -- 1014
				lastLine = tonumber(num) -- 1015
			end -- 1014
			lineMap[current] = lastLine -- 1016
			current = current + 1 -- 1017
		end -- 1012
		local _list_0 = res.info -- 1018
		for _index_0 = 1, #_list_0 do -- 1018
			local item = _list_0[_index_0] -- 1018
			item[3] = lineMap[item[3]] or 0 -- 1019
			item[4] = 0 -- 1020
			info[#info + 1] = item -- 1021
		end -- 1018
		return false, info -- 1022
	end -- 1008
	return true, info -- 1023
end -- 1005
local getCompiledYueLine -- 1025
getCompiledYueLine = function(content, line, row, file, lax) -- 1025
	local luaCodes = yueCheck(file, content, lax) -- 1026
	if not luaCodes then -- 1027
		return nil -- 1027
	end -- 1027
	local current = 1 -- 1028
	local lastLine = 1 -- 1029
	local targetLine = line:gsub("::", "\\"):gsub(":", "="):gsub("\\", ":"):match("[%w_%.:]+$") -- 1030
	local targetRow = nil -- 1031
	local lineMap = { } -- 1032
	for lineCode in luaCodes:gmatch("([^\r\n]*)\r?\n?") do -- 1033
		local num = lineCode:match("--%s*(%d+)%s*$") -- 1034
		if num then -- 1035
			lastLine = tonumber(num) -- 1035
		end -- 1035
		lineMap[current] = lastLine -- 1036
		if row <= lastLine and not targetRow then -- 1037
			targetRow = current -- 1038
			break -- 1039
		end -- 1037
		current = current + 1 -- 1040
	end -- 1033
	targetRow = current -- 1041
	if targetLine and targetRow then -- 1042
		return luaCodes, targetLine, targetRow, lineMap -- 1043
	else -- 1045
		return nil -- 1045
	end -- 1042
end -- 1025
local godotCheckAsync -- 1047
godotCheckAsync = function(file, content, coalesce) -- 1047
	if coalesce == nil then -- 1047
		coalesce = true -- 1047
	end -- 1047
	if not (type(file) == "string" and Content:isAbsolutePath(file) and type(content) == "string") then -- 1048
		return { -- 1048
			success = false, -- 1048
			info = { -- 1048
				{ -- 1048
					"syntax", -- 1048
					tostring(file), -- 1048
					1, -- 1048
					0, -- 1048
					"Invalid Godot check request" -- 1048
				} -- 1048
			} -- 1048
		} -- 1048
	end -- 1048
	local releaseAgent = AgentHost.acquire() -- 1049
	local _ <close> = setmetatable({ }, { -- 1050
		__close = function() -- 1050
			return releaseAgent() -- 1050
		end -- 1050
	}) -- 1050
	local GodotBuild = require("Agent.Tool.GodotBuild") -- 1051
	local project = GodotBuild.findGodotProject(Content.writablePath, file) or GodotBuild.findGodotProject(Content.assetPath, file) -- 1052
	if not project then -- 1053
		return { -- 1053
			success = false, -- 1053
			info = { -- 1053
				{ -- 1053
					"syntax", -- 1053
					file, -- 1053
					1, -- 1053
					0, -- 1053
					"Godot file does not belong to a project with project.godot" -- 1053
				} -- 1053
			} -- 1053
		} -- 1053
	end -- 1053
	local GodotCheck = require("Agent.Tool.GodotCheck") -- 1054
	local result -- 1055
	local onFulfilled -- 1056
	onFulfilled = function(_, value) -- 1056
		result = value -- 1056
	end -- 1056
	local onRejected -- 1057
	onRejected = function(_, err) -- 1057
		result = { -- 1057
			success = false, -- 1057
			info = { -- 1057
				{ -- 1057
					"tool", -- 1057
					file, -- 1057
					1, -- 1057
					0, -- 1057
					tostring(err) -- 1057
				} -- 1057
			} -- 1057
		} -- 1057
	end -- 1057
	local promise = GodotCheck.checkGodotFile(project, file, content, coalesce) -- 1058
	promise["then"](promise, onFulfilled, onRejected) -- 1059
	wait(function() -- 1060
		return result ~= nil -- 1060
	end) -- 1060
	return result -- 1061
end -- 1047
HttpServer:postSchedule("/check", function(req) -- 1063
	do -- 1064
		local _type_0 = type(req) -- 1064
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1064
		if _tab_0 then -- 1064
			local file -- 1064
			do -- 1064
				local _obj_0 = req.body -- 1064
				local _type_1 = type(_obj_0) -- 1064
				if "table" == _type_1 or "userdata" == _type_1 then -- 1064
					file = _obj_0.file -- 1064
				end -- 1064
			end -- 1064
			local content -- 1064
			do -- 1064
				local _obj_0 = req.body -- 1064
				local _type_1 = type(_obj_0) -- 1064
				if "table" == _type_1 or "userdata" == _type_1 then -- 1064
					content = _obj_0.content -- 1064
				end -- 1064
			end -- 1064
			if file ~= nil and content ~= nil then -- 1064
				local ext = Path:getExt(file) -- 1065
				if "gd" == ext or "tscn" == ext or "tres" == ext or "gdshader" == ext or "gdshaderinc" == ext then -- 1066
					return godotCheckAsync(file, content) -- 1067
				elseif "tl" == ext then -- 1068
					local searchPath = getSearchPath(file) -- 1069
					do -- 1070
						local isTIC80 = CheckTIC80Code(content) -- 1070
						if isTIC80 then -- 1070
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1071
						end -- 1070
					end -- 1070
					local success, info = teal.checkAsync(content, file, false, searchPath) -- 1072
					return { -- 1073
						success = success, -- 1073
						info = info -- 1073
					} -- 1073
				elseif "lua" == ext then -- 1074
					do -- 1075
						local isTIC80 = CheckTIC80Code(content) -- 1075
						if isTIC80 then -- 1075
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1076
						end -- 1075
					end -- 1075
					return luaCheck(file, content) -- 1077
				elseif "yue" == ext then -- 1078
					local luaCodes, info = yueCheck(file, content, false) -- 1079
					local success = luaCodes ~= nil -- 1080
					if luaCodes then -- 1081
						local luaSuccess, luaInfo = luaCheckWithLineInfo(file, luaCodes) -- 1082
						do -- 1083
							local _tab_1 = { } -- 1083
							local _idx_0 = #_tab_1 + 1 -- 1083
							for _index_0 = 1, #info do -- 1083
								local _value_0 = info[_index_0] -- 1083
								_tab_1[_idx_0] = _value_0 -- 1083
								_idx_0 = _idx_0 + 1 -- 1083
							end -- 1083
							local _idx_1 = #_tab_1 + 1 -- 1083
							for _index_0 = 1, #luaInfo do -- 1083
								local _value_0 = luaInfo[_index_0] -- 1083
								_tab_1[_idx_1] = _value_0 -- 1083
								_idx_1 = _idx_1 + 1 -- 1083
							end -- 1083
							info = _tab_1 -- 1083
						end -- 1083
						success = success and luaSuccess -- 1084
					end -- 1081
					if #info > 0 then -- 1085
						return { -- 1086
							success = success, -- 1086
							info = info -- 1086
						} -- 1086
					else -- 1088
						return { -- 1088
							success = success -- 1088
						} -- 1088
					end -- 1085
				elseif "xml" == ext then -- 1089
					local success, result = xml.check(content) -- 1090
					if success then -- 1091
						local info -- 1092
						success, info = luaCheckWithLineInfo(file, result) -- 1092
						if #info > 0 then -- 1093
							return { -- 1094
								success = success, -- 1094
								info = info -- 1094
							} -- 1094
						else -- 1096
							return { -- 1096
								success = success -- 1096
							} -- 1096
						end -- 1093
					else -- 1098
						local info -- 1098
						do -- 1098
							local _accum_0 = { } -- 1098
							local _len_0 = 1 -- 1098
							for _index_0 = 1, #result do -- 1098
								local _des_0 = result[_index_0] -- 1098
								local row, err = _des_0[1], _des_0[2] -- 1098
								_accum_0[_len_0] = { -- 1099
									"syntax", -- 1099
									file, -- 1099
									row, -- 1099
									0, -- 1099
									err -- 1099
								} -- 1099
								_len_0 = _len_0 + 1 -- 1099
							end -- 1098
							info = _accum_0 -- 1098
						end -- 1098
						return { -- 1100
							success = false, -- 1100
							info = info -- 1100
						} -- 1100
					end -- 1091
				end -- 1066
			end -- 1064
		end -- 1064
	end -- 1064
	return { -- 1063
		success = true -- 1063
	} -- 1063
end) -- 1063
HttpServer:post("/body/parse", function(req) -- 1102
	do -- 1103
		local _type_0 = type(req) -- 1103
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1103
		if _tab_0 then -- 1103
			local file -- 1103
			do -- 1103
				local _obj_0 = req.body -- 1103
				local _type_1 = type(_obj_0) -- 1103
				if "table" == _type_1 or "userdata" == _type_1 then -- 1103
					file = _obj_0.file -- 1103
				end -- 1103
			end -- 1103
			local content -- 1103
			do -- 1103
				local _obj_0 = req.body -- 1103
				local _type_1 = type(_obj_0) -- 1103
				if "table" == _type_1 or "userdata" == _type_1 then -- 1103
					content = _obj_0.content -- 1103
				end -- 1103
			end -- 1103
			if file ~= nil and content ~= nil then -- 1103
				if not (file:sub(-6) == ".b.lua") then -- 1104
					return { -- 1105
						success = false, -- 1105
						phase = "request", -- 1105
						message = "only .b.lua files can be converted" -- 1105
					} -- 1105
				end -- 1104
				local loader, err = load("_ENV = {}\n" .. content) -- 1106
				if not loader then -- 1107
					return { -- 1108
						success = false, -- 1108
						phase = "parse", -- 1108
						message = tostring(err) -- 1108
					} -- 1108
				end -- 1107
				local ok, data = pcall(loader) -- 1109
				if not ok then -- 1110
					return { -- 1111
						success = false, -- 1111
						phase = "execute", -- 1111
						message = tostring(data) -- 1111
					} -- 1111
				end -- 1110
				if not ("table" == type(data) and data[1] == "Array") then -- 1112
					return { -- 1113
						success = false, -- 1113
						phase = "validate", -- 1113
						message = "body lua root must be {\"Array\", ...}" -- 1113
					} -- 1113
				end -- 1112
				local text, jsonErr = json.encode(data, false, true) -- 1114
				if not text then -- 1115
					return { -- 1116
						success = false, -- 1116
						phase = "encode", -- 1116
						message = tostring(jsonErr) -- 1116
					} -- 1116
				end -- 1115
				return { -- 1117
					success = true, -- 1117
					json = text -- 1117
				} -- 1117
			end -- 1103
		end -- 1103
	end -- 1103
	return { -- 1102
		success = false, -- 1102
		phase = "request", -- 1102
		message = "invalid request" -- 1102
	} -- 1102
end) -- 1102
local updateInferedDesc -- 1119
updateInferedDesc = function(infered) -- 1119
	if not infered.key or infered.key == "" or infered.desc:match("^polymorphic function %(with types ") then -- 1120
		return -- 1120
	end -- 1120
	local key, row = infered.key, infered.row -- 1121
	local codes = Content:loadAsync(key) -- 1122
	if codes then -- 1122
		local comments = { } -- 1123
		local line = 0 -- 1124
		local skipping = false -- 1125
		for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1126
			line = line + 1 -- 1127
			if line >= row then -- 1128
				break -- 1128
			end -- 1128
			if lineCode:match("^%s*%-%- @") then -- 1129
				skipping = true -- 1130
				goto _continue_0 -- 1131
			end -- 1129
			local result = lineCode:match("^%s*%-%- (.+)") -- 1132
			if result then -- 1132
				if not skipping then -- 1133
					comments[#comments + 1] = result -- 1133
				end -- 1133
			elseif #comments > 0 then -- 1134
				comments = { } -- 1135
				skipping = false -- 1136
			end -- 1132
			::_continue_0:: -- 1127
		end -- 1126
		infered.doc = table.concat(comments, "\n") -- 1137
	end -- 1122
end -- 1119
HttpServer:postSchedule("/infer", function(req) -- 1139
	do -- 1140
		local _type_0 = type(req) -- 1140
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1140
		if _tab_0 then -- 1140
			local lang -- 1140
			do -- 1140
				local _obj_0 = req.body -- 1140
				local _type_1 = type(_obj_0) -- 1140
				if "table" == _type_1 or "userdata" == _type_1 then -- 1140
					lang = _obj_0.lang -- 1140
				end -- 1140
			end -- 1140
			local file -- 1140
			do -- 1140
				local _obj_0 = req.body -- 1140
				local _type_1 = type(_obj_0) -- 1140
				if "table" == _type_1 or "userdata" == _type_1 then -- 1140
					file = _obj_0.file -- 1140
				end -- 1140
			end -- 1140
			local content -- 1140
			do -- 1140
				local _obj_0 = req.body -- 1140
				local _type_1 = type(_obj_0) -- 1140
				if "table" == _type_1 or "userdata" == _type_1 then -- 1140
					content = _obj_0.content -- 1140
				end -- 1140
			end -- 1140
			local line -- 1140
			do -- 1140
				local _obj_0 = req.body -- 1140
				local _type_1 = type(_obj_0) -- 1140
				if "table" == _type_1 or "userdata" == _type_1 then -- 1140
					line = _obj_0.line -- 1140
				end -- 1140
			end -- 1140
			local row -- 1140
			do -- 1140
				local _obj_0 = req.body -- 1140
				local _type_1 = type(_obj_0) -- 1140
				if "table" == _type_1 or "userdata" == _type_1 then -- 1140
					row = _obj_0.row -- 1140
				end -- 1140
			end -- 1140
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1140
				local searchPath = getSearchPath(file) -- 1141
				if "tl" == lang or "lua" == lang then -- 1142
					if CheckTIC80Code(content) then -- 1143
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1144
					end -- 1143
					local infered = teal.inferAsync(content, line, row, searchPath) -- 1145
					if (infered ~= nil) then -- 1146
						updateInferedDesc(infered) -- 1147
						return { -- 1148
							success = true, -- 1148
							infered = infered -- 1148
						} -- 1148
					end -- 1146
				elseif "yue" == lang then -- 1149
					local luaCodes, targetLine, targetRow, lineMap = getCompiledYueLine(content, line, row, file, true) -- 1150
					if not luaCodes then -- 1151
						return { -- 1151
							success = false -- 1151
						} -- 1151
					end -- 1151
					local infered = teal.inferAsync(luaCodes, targetLine, targetRow, searchPath) -- 1152
					if (infered ~= nil) then -- 1153
						local col -- 1154
						file, row, col = infered.file, infered.row, infered.col -- 1154
						if file == "" and row > 0 and col > 0 then -- 1155
							infered.row = lineMap[row] or 0 -- 1156
							infered.col = 0 -- 1157
						end -- 1155
						updateInferedDesc(infered) -- 1158
						return { -- 1159
							success = true, -- 1159
							infered = infered -- 1159
						} -- 1159
					end -- 1153
				end -- 1142
			end -- 1140
		end -- 1140
	end -- 1140
	return { -- 1139
		success = false -- 1139
	} -- 1139
end) -- 1139
local _anon_func_4 = function(doc) -- 1220
	local _accum_0 = { } -- 1220
	local _len_0 = 1 -- 1220
	local _list_0 = doc.params -- 1220
	for _index_0 = 1, #_list_0 do -- 1220
		local param = _list_0[_index_0] -- 1220
		_accum_0[_len_0] = param.name -- 1220
		_len_0 = _len_0 + 1 -- 1220
	end -- 1220
	return _accum_0 -- 1220
end -- 1220
local getParamDocs -- 1161
getParamDocs = function(signatures) -- 1161
	if not (signatures and #signatures > 0) then -- 1162
		return nil -- 1162
	end -- 1162
	local docs = { } -- 1163
	do -- 1164
		local codes = Content:loadAsync(signatures[1].file) -- 1164
		if codes then -- 1164
			local comments = { } -- 1165
			local params = { } -- 1166
			local line = 0 -- 1167
			local returnType = nil -- 1168
			for lineCode in codes:gmatch("([^\r\n]*)\r?\n?") do -- 1169
				line = line + 1 -- 1170
				local needBreak = true -- 1171
				for i, _des_0 in ipairs(signatures) do -- 1172
					local row = _des_0.row -- 1172
					if line >= row and not (docs[i] ~= nil) then -- 1173
						if #comments > 0 or #params > 0 or returnType then -- 1174
							docs[i] = { -- 1176
								doc = table.concat(comments, "  \n"), -- 1176
								returnType = returnType -- 1177
							} -- 1175
							if #params > 0 then -- 1179
								docs[i].params = params -- 1179
							end -- 1179
						else -- 1181
							docs[i] = false -- 1181
						end -- 1174
					end -- 1173
					if not docs[i] then -- 1182
						needBreak = false -- 1182
					end -- 1182
				end -- 1172
				if needBreak then -- 1183
					break -- 1183
				end -- 1183
				local result = lineCode:match("%s*%-%- (.+)") -- 1184
				if result then -- 1184
					local name, typ, desc = result:match("^@param%s*([%w_]+)%s*%(([^%)]-)%)%s*(.+)") -- 1185
					if not name then -- 1186
						name, typ, desc = result:match("^@param%s*(%.%.%.)%s*%(([^%)]-)%)%s*(.+)") -- 1187
					end -- 1186
					if name then -- 1188
						local pname = name -- 1189
						if desc:match("%[optional%]") or desc:match("%[可选%]") then -- 1190
							pname = pname .. "?" -- 1190
						end -- 1190
						params[#params + 1] = { -- 1192
							name = tostring(pname) .. ": " .. tostring(typ), -- 1192
							desc = "**" .. tostring(name) .. "**: " .. tostring(desc) -- 1193
						} -- 1191
					else -- 1196
						typ = result:match("^@return%s*%(([^%)]-)%)") -- 1196
						if typ then -- 1196
							if returnType then -- 1197
								returnType = returnType .. ", " .. typ -- 1198
							else -- 1200
								returnType = typ -- 1200
							end -- 1197
							result = result:gsub("@return", "**return:**") -- 1201
						end -- 1196
						comments[#comments + 1] = result -- 1202
					end -- 1188
				elseif #comments > 0 then -- 1203
					comments = { } -- 1204
					params = { } -- 1205
					returnType = nil -- 1206
				end -- 1184
			end -- 1169
		end -- 1164
	end -- 1164
	local results = { } -- 1207
	for i, signature in ipairs(signatures) do -- 1208
		local item = { -- 1210
			desc = signature.desc, -- 1210
			doc = "", -- 1211
			file = signature.file, -- 1212
			row = signature.row, -- 1213
			col = signature.col -- 1214
		} -- 1209
		do -- 1216
			local doc = docs[i] -- 1216
			if doc then -- 1216
				item.doc = doc.doc -- 1217
				if doc.params then -- 1218
					item.params = doc.params -- 1219
					item.desc = "function(" .. tostring(table.concat(_anon_func_4(doc), ', ')) .. ")" -- 1220
				elseif doc.returnType then -- 1221
					item.desc = "function()" -- 1222
				end -- 1218
				if doc.returnType then -- 1223
					item.desc = item.desc .. ": " .. tostring(doc.returnType) -- 1223
				end -- 1223
			end -- 1216
		end -- 1216
		results[#results + 1] = item -- 1224
	end -- 1208
	return results -- 1225
end -- 1161
HttpServer:postSchedule("/signature", function(req) -- 1227
	do -- 1228
		local _type_0 = type(req) -- 1228
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1228
		if _tab_0 then -- 1228
			local lang -- 1228
			do -- 1228
				local _obj_0 = req.body -- 1228
				local _type_1 = type(_obj_0) -- 1228
				if "table" == _type_1 or "userdata" == _type_1 then -- 1228
					lang = _obj_0.lang -- 1228
				end -- 1228
			end -- 1228
			local file -- 1228
			do -- 1228
				local _obj_0 = req.body -- 1228
				local _type_1 = type(_obj_0) -- 1228
				if "table" == _type_1 or "userdata" == _type_1 then -- 1228
					file = _obj_0.file -- 1228
				end -- 1228
			end -- 1228
			local content -- 1228
			do -- 1228
				local _obj_0 = req.body -- 1228
				local _type_1 = type(_obj_0) -- 1228
				if "table" == _type_1 or "userdata" == _type_1 then -- 1228
					content = _obj_0.content -- 1228
				end -- 1228
			end -- 1228
			local line -- 1228
			do -- 1228
				local _obj_0 = req.body -- 1228
				local _type_1 = type(_obj_0) -- 1228
				if "table" == _type_1 or "userdata" == _type_1 then -- 1228
					line = _obj_0.line -- 1228
				end -- 1228
			end -- 1228
			local row -- 1228
			do -- 1228
				local _obj_0 = req.body -- 1228
				local _type_1 = type(_obj_0) -- 1228
				if "table" == _type_1 or "userdata" == _type_1 then -- 1228
					row = _obj_0.row -- 1228
				end -- 1228
			end -- 1228
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1228
				local searchPath = getSearchPath(file) -- 1229
				if "tl" == lang or "lua" == lang then -- 1230
					if CheckTIC80Code(content) then -- 1231
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1232
					end -- 1231
					local signatures = teal.getSignatureAsync(content, line, row, searchPath) -- 1233
					if signatures then -- 1233
						signatures = getParamDocs(signatures) -- 1234
						if signatures then -- 1234
							return { -- 1235
								success = true, -- 1235
								signatures = signatures -- 1235
							} -- 1235
						end -- 1234
					end -- 1233
				elseif "yue" == lang then -- 1236
					local luaCodes, targetLine, targetRow, _lineMap = getCompiledYueLine(content, line, row, file, true) -- 1237
					if not luaCodes then -- 1238
						return { -- 1238
							success = false -- 1238
						} -- 1238
					end -- 1238
					do -- 1239
						local chainOp, chainCall = line:match("[^%w_]([%.\\])([^%.\\]+)$") -- 1239
						if chainOp then -- 1239
							local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1240
							if withVar then -- 1240
								targetLine = withVar .. (chainOp == '\\' and ':' or '.') .. chainCall -- 1241
							end -- 1240
						end -- 1239
					end -- 1239
					local signatures = teal.getSignatureAsync(luaCodes, targetLine, targetRow, searchPath) -- 1242
					if signatures then -- 1242
						signatures = getParamDocs(signatures) -- 1243
						if signatures then -- 1243
							return { -- 1244
								success = true, -- 1244
								signatures = signatures -- 1244
							} -- 1244
						end -- 1243
					else -- 1245
						signatures = teal.getSignatureAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1245
						if signatures then -- 1245
							signatures = getParamDocs(signatures) -- 1246
							if signatures then -- 1246
								return { -- 1247
									success = true, -- 1247
									signatures = signatures -- 1247
								} -- 1247
							end -- 1246
						end -- 1245
					end -- 1242
				end -- 1230
			end -- 1228
		end -- 1228
	end -- 1228
	return { -- 1227
		success = false -- 1227
	} -- 1227
end) -- 1227
local luaKeywords = { -- 1250
	'and', -- 1250
	'break', -- 1251
	'do', -- 1252
	'else', -- 1253
	'elseif', -- 1254
	'end', -- 1255
	'false', -- 1256
	'for', -- 1257
	'function', -- 1258
	'goto', -- 1259
	'if', -- 1260
	'in', -- 1261
	'local', -- 1262
	'nil', -- 1263
	'not', -- 1264
	'or', -- 1265
	'repeat', -- 1266
	'return', -- 1267
	'then', -- 1268
	'true', -- 1269
	'until', -- 1270
	'while' -- 1271
} -- 1249
local tealKeywords = { -- 1275
	'record', -- 1275
	'as', -- 1276
	'is', -- 1277
	'type', -- 1278
	'embed', -- 1279
	'enum', -- 1280
	'global', -- 1281
	'any', -- 1282
	'boolean', -- 1283
	'integer', -- 1284
	'number', -- 1285
	'string', -- 1286
	'thread' -- 1287
} -- 1274
local yueKeywords = { -- 1291
	"and", -- 1291
	"break", -- 1292
	"do", -- 1293
	"else", -- 1294
	"elseif", -- 1295
	"false", -- 1296
	"for", -- 1297
	"goto", -- 1298
	"if", -- 1299
	"in", -- 1300
	"local", -- 1301
	"nil", -- 1302
	"not", -- 1303
	"or", -- 1304
	"repeat", -- 1305
	"return", -- 1306
	"then", -- 1307
	"true", -- 1308
	"until", -- 1309
	"while", -- 1310
	"as", -- 1311
	"class", -- 1312
	"continue", -- 1313
	"export", -- 1314
	"extends", -- 1315
	"from", -- 1316
	"global", -- 1317
	"import", -- 1318
	"macro", -- 1319
	"switch", -- 1320
	"try", -- 1321
	"unless", -- 1322
	"using", -- 1323
	"when", -- 1324
	"with" -- 1325
} -- 1290
local _anon_func_5 = function(f) -- 1361
	local _val_0 = Path:getExt(f) -- 1361
	return "ttf" == _val_0 or "otf" == _val_0 -- 1361
end -- 1361
local _anon_func_6 = function(suggestions) -- 1387
	local _tbl_0 = { } -- 1387
	for _index_0 = 1, #suggestions do -- 1387
		local item = suggestions[_index_0] -- 1387
		_tbl_0[item[1] .. item[2]] = item -- 1387
	end -- 1387
	return _tbl_0 -- 1387
end -- 1387
HttpServer:postSchedule("/complete", function(req) -- 1328
	do -- 1329
		local _type_0 = type(req) -- 1329
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1329
		if _tab_0 then -- 1329
			local lang -- 1329
			do -- 1329
				local _obj_0 = req.body -- 1329
				local _type_1 = type(_obj_0) -- 1329
				if "table" == _type_1 or "userdata" == _type_1 then -- 1329
					lang = _obj_0.lang -- 1329
				end -- 1329
			end -- 1329
			local file -- 1329
			do -- 1329
				local _obj_0 = req.body -- 1329
				local _type_1 = type(_obj_0) -- 1329
				if "table" == _type_1 or "userdata" == _type_1 then -- 1329
					file = _obj_0.file -- 1329
				end -- 1329
			end -- 1329
			local content -- 1329
			do -- 1329
				local _obj_0 = req.body -- 1329
				local _type_1 = type(_obj_0) -- 1329
				if "table" == _type_1 or "userdata" == _type_1 then -- 1329
					content = _obj_0.content -- 1329
				end -- 1329
			end -- 1329
			local line -- 1329
			do -- 1329
				local _obj_0 = req.body -- 1329
				local _type_1 = type(_obj_0) -- 1329
				if "table" == _type_1 or "userdata" == _type_1 then -- 1329
					line = _obj_0.line -- 1329
				end -- 1329
			end -- 1329
			local row -- 1329
			do -- 1329
				local _obj_0 = req.body -- 1329
				local _type_1 = type(_obj_0) -- 1329
				if "table" == _type_1 or "userdata" == _type_1 then -- 1329
					row = _obj_0.row -- 1329
				end -- 1329
			end -- 1329
			if lang ~= nil and file ~= nil and content ~= nil and line ~= nil and row ~= nil then -- 1329
				local searchPath = getSearchPath(file) -- 1330
				repeat -- 1331
					local item = line:match("require%s*%(%s*['\"]([%w%d-_%./ ]*)$") -- 1332
					if lang == "yue" then -- 1333
						if not item then -- 1334
							item = line:match("require%s*['\"]([%w%d-_%./ ]*)$") -- 1334
						end -- 1334
						if not item then -- 1335
							item = line:match("import%s*['\"]([%w%d-_%.]*)$") -- 1335
						end -- 1335
					end -- 1333
					local searchType = nil -- 1336
					if not item then -- 1337
						item = line:match("Sprite%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1338
						if lang == "yue" then -- 1339
							item = line:match("Sprite%s*['\"]([%w%d-_/ ]*)$") -- 1340
						end -- 1339
						if (item ~= nil) then -- 1341
							searchType = "Image" -- 1341
						end -- 1341
					end -- 1337
					if not item then -- 1342
						item = line:match("Label%s*%(%s*['\"]([%w%d-_/ ]*)$") -- 1343
						if lang == "yue" then -- 1344
							item = line:match("Label%s*['\"]([%w%d-_/ ]*)$") -- 1345
						end -- 1344
						if (item ~= nil) then -- 1346
							searchType = "Font" -- 1346
						end -- 1346
					end -- 1342
					if not item then -- 1347
						break -- 1347
					end -- 1347
					local searchPaths = Content.searchPaths -- 1348
					local _list_0 = getSearchFolders(file) -- 1349
					for _index_0 = 1, #_list_0 do -- 1349
						local folder = _list_0[_index_0] -- 1349
						searchPaths[#searchPaths + 1] = folder -- 1350
					end -- 1349
					if searchType then -- 1351
						searchPaths[#searchPaths + 1] = Content.assetPath -- 1351
					end -- 1351
					local tokens -- 1352
					do -- 1352
						local _accum_0 = { } -- 1352
						local _len_0 = 1 -- 1352
						for mod in item:gmatch("([%w%d-_ ]+)[%./]") do -- 1352
							_accum_0[_len_0] = mod -- 1352
							_len_0 = _len_0 + 1 -- 1352
						end -- 1352
						tokens = _accum_0 -- 1352
					end -- 1352
					local suggestions = { } -- 1353
					for _index_0 = 1, #searchPaths do -- 1354
						local path = searchPaths[_index_0] -- 1354
						local sPath = Path(path, table.unpack(tokens)) -- 1355
						if not Content:exist(sPath) then -- 1356
							goto _continue_0 -- 1356
						end -- 1356
						if searchType == "Font" then -- 1357
							local fontPath = Path(sPath, "Font") -- 1358
							if Content:exist(fontPath) then -- 1359
								local _list_1 = Content:getFiles(fontPath) -- 1360
								for _index_1 = 1, #_list_1 do -- 1360
									local f = _list_1[_index_1] -- 1360
									if _anon_func_5(f) then -- 1361
										if "." == f:sub(1, 1) then -- 1362
											goto _continue_1 -- 1362
										end -- 1362
										suggestions[#suggestions + 1] = { -- 1363
											Path:getName(f), -- 1363
											"font", -- 1363
											"field" -- 1363
										} -- 1363
									end -- 1361
									::_continue_1:: -- 1361
								end -- 1360
							end -- 1359
						end -- 1357
						local _list_1 = Content:getFiles(sPath) -- 1364
						for _index_1 = 1, #_list_1 do -- 1364
							local f = _list_1[_index_1] -- 1364
							if "Image" == searchType then -- 1365
								do -- 1366
									local _exp_0 = Path:getExt(f) -- 1366
									if "clip" == _exp_0 or "jpg" == _exp_0 or "png" == _exp_0 or "dds" == _exp_0 or "pvr" == _exp_0 or "ktx" == _exp_0 then -- 1366
										if "." == f:sub(1, 1) then -- 1367
											goto _continue_2 -- 1367
										end -- 1367
										suggestions[#suggestions + 1] = { -- 1368
											f, -- 1368
											"image", -- 1368
											"field" -- 1368
										} -- 1368
									end -- 1366
								end -- 1366
								goto _continue_2 -- 1369
							elseif "Font" == searchType then -- 1370
								do -- 1371
									local _exp_0 = Path:getExt(f) -- 1371
									if "ttf" == _exp_0 or "otf" == _exp_0 then -- 1371
										if "." == f:sub(1, 1) then -- 1372
											goto _continue_2 -- 1372
										end -- 1372
										suggestions[#suggestions + 1] = { -- 1373
											f, -- 1373
											"font", -- 1373
											"field" -- 1373
										} -- 1373
									end -- 1371
								end -- 1371
								goto _continue_2 -- 1374
							end -- 1365
							local _exp_0 = Path:getExt(f) -- 1375
							if "lua" == _exp_0 or "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 1375
								local name = Path:getName(f) -- 1376
								if "d" == Path:getExt(name) then -- 1377
									goto _continue_2 -- 1377
								end -- 1377
								if "." == name:sub(1, 1) then -- 1378
									goto _continue_2 -- 1378
								end -- 1378
								suggestions[#suggestions + 1] = { -- 1379
									name, -- 1379
									"module", -- 1379
									"field" -- 1379
								} -- 1379
							end -- 1375
							::_continue_2:: -- 1365
						end -- 1364
						local _list_2 = Content:getDirs(sPath) -- 1380
						for _index_1 = 1, #_list_2 do -- 1380
							local dir = _list_2[_index_1] -- 1380
							if "." == dir:sub(1, 1) then -- 1381
								goto _continue_3 -- 1381
							end -- 1381
							suggestions[#suggestions + 1] = { -- 1382
								dir, -- 1382
								"folder", -- 1382
								"variable" -- 1382
							} -- 1382
							::_continue_3:: -- 1381
						end -- 1380
						::_continue_0:: -- 1355
					end -- 1354
					if item == "" and not searchType then -- 1383
						local _list_1 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1384
						for _index_0 = 1, #_list_1 do -- 1384
							local _des_0 = _list_1[_index_0] -- 1384
							local name = _des_0[1] -- 1384
							suggestions[#suggestions + 1] = { -- 1385
								name, -- 1385
								"dora module", -- 1385
								"function" -- 1385
							} -- 1385
						end -- 1384
					end -- 1383
					if #suggestions > 0 then -- 1386
						do -- 1387
							local _accum_0 = { } -- 1387
							local _len_0 = 1 -- 1387
							for _, v in pairs(_anon_func_6(suggestions)) do -- 1387
								_accum_0[_len_0] = v -- 1387
								_len_0 = _len_0 + 1 -- 1387
							end -- 1387
							suggestions = _accum_0 -- 1387
						end -- 1387
						return { -- 1388
							success = true, -- 1388
							suggestions = suggestions -- 1388
						} -- 1388
					else -- 1390
						return { -- 1390
							success = false -- 1390
						} -- 1390
					end -- 1386
				until true -- 1331
				if "tl" == lang or "lua" == lang then -- 1392
					do -- 1393
						local isTIC80 = CheckTIC80Code(content) -- 1393
						if isTIC80 then -- 1393
							content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 1394
						end -- 1393
					end -- 1393
					local suggestions = teal.completeAsync(content, line, row, searchPath) -- 1395
					if not line:match("[%.:]$") then -- 1396
						local checkSet -- 1397
						do -- 1397
							local _tbl_0 = { } -- 1397
							for _index_0 = 1, #suggestions do -- 1397
								local _des_0 = suggestions[_index_0] -- 1397
								local name = _des_0[1] -- 1397
								_tbl_0[name] = true -- 1397
							end -- 1397
							checkSet = _tbl_0 -- 1397
						end -- 1397
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1398
						for _index_0 = 1, #_list_0 do -- 1398
							local item = _list_0[_index_0] -- 1398
							if not checkSet[item[1]] then -- 1399
								suggestions[#suggestions + 1] = item -- 1399
							end -- 1399
						end -- 1398
						for _index_0 = 1, #luaKeywords do -- 1400
							local word = luaKeywords[_index_0] -- 1400
							suggestions[#suggestions + 1] = { -- 1401
								word, -- 1401
								"keyword", -- 1401
								"keyword" -- 1401
							} -- 1401
						end -- 1400
						if lang == "tl" then -- 1402
							for _index_0 = 1, #tealKeywords do -- 1403
								local word = tealKeywords[_index_0] -- 1403
								suggestions[#suggestions + 1] = { -- 1404
									word, -- 1404
									"keyword", -- 1404
									"keyword" -- 1404
								} -- 1404
							end -- 1403
						end -- 1402
					end -- 1396
					if #suggestions > 0 then -- 1405
						return { -- 1406
							success = true, -- 1406
							suggestions = suggestions -- 1406
						} -- 1406
					end -- 1405
				elseif "yue" == lang then -- 1407
					local suggestions = { } -- 1408
					local gotGlobals = false -- 1409
					do -- 1410
						local luaCodes, targetLine, targetRow = getCompiledYueLine(content, line, row, file, true) -- 1410
						if luaCodes then -- 1410
							gotGlobals = true -- 1411
							do -- 1412
								local chainOp = line:match("[^%w_]([%.\\])$") -- 1412
								if chainOp then -- 1412
									local withVar = luaCodes:match("([%w_]+)%.___DUMMY_CALL___%(%)") -- 1413
									if not withVar then -- 1414
										return { -- 1414
											success = false -- 1414
										} -- 1414
									end -- 1414
									targetLine = tostring(withVar) .. tostring(chainOp == '\\' and ':' or '.') -- 1415
								elseif line:match("^([%.\\])$") then -- 1416
									return { -- 1417
										success = false -- 1417
									} -- 1417
								end -- 1412
							end -- 1412
							local _list_0 = teal.completeAsync(luaCodes, targetLine, targetRow, searchPath) -- 1418
							for _index_0 = 1, #_list_0 do -- 1418
								local item = _list_0[_index_0] -- 1418
								suggestions[#suggestions + 1] = item -- 1418
							end -- 1418
							if #suggestions == 0 then -- 1419
								local _list_1 = teal.completeAsync(luaCodes, "Dora." .. tostring(targetLine), targetRow, searchPath) -- 1420
								for _index_0 = 1, #_list_1 do -- 1420
									local item = _list_1[_index_0] -- 1420
									suggestions[#suggestions + 1] = item -- 1420
								end -- 1420
							end -- 1419
						end -- 1410
					end -- 1410
					if not line:match("[%.:\\][%w_]+[%.\\]?$") and not line:match("[%.\\]$") then -- 1421
						local checkSet -- 1422
						do -- 1422
							local _tbl_0 = { } -- 1422
							for _index_0 = 1, #suggestions do -- 1422
								local _des_0 = suggestions[_index_0] -- 1422
								local name = _des_0[1] -- 1422
								_tbl_0[name] = true -- 1422
							end -- 1422
							checkSet = _tbl_0 -- 1422
						end -- 1422
						local _list_0 = teal.completeAsync("", "Dora.", 1, searchPath) -- 1423
						for _index_0 = 1, #_list_0 do -- 1423
							local item = _list_0[_index_0] -- 1423
							if not checkSet[item[1]] then -- 1424
								suggestions[#suggestions + 1] = item -- 1424
							end -- 1424
						end -- 1423
						if not gotGlobals then -- 1425
							local _list_1 = teal.completeAsync("", "x", 1, searchPath) -- 1426
							for _index_0 = 1, #_list_1 do -- 1426
								local item = _list_1[_index_0] -- 1426
								if not checkSet[item[1]] then -- 1427
									suggestions[#suggestions + 1] = item -- 1427
								end -- 1427
							end -- 1426
						end -- 1425
						for _index_0 = 1, #yueKeywords do -- 1428
							local word = yueKeywords[_index_0] -- 1428
							if not checkSet[word] then -- 1429
								suggestions[#suggestions + 1] = { -- 1430
									word, -- 1430
									"keyword", -- 1430
									"keyword" -- 1430
								} -- 1430
							end -- 1429
						end -- 1428
					end -- 1421
					if #suggestions > 0 then -- 1431
						return { -- 1432
							success = true, -- 1432
							suggestions = suggestions -- 1432
						} -- 1432
					end -- 1431
				elseif "xml" == lang then -- 1433
					local items = xml.complete(content) -- 1434
					if #items > 0 then -- 1435
						local suggestions -- 1436
						do -- 1436
							local _accum_0 = { } -- 1436
							local _len_0 = 1 -- 1436
							for _index_0 = 1, #items do -- 1436
								local _des_0 = items[_index_0] -- 1436
								local label, insertText = _des_0[1], _des_0[2] -- 1436
								_accum_0[_len_0] = { -- 1437
									label, -- 1437
									insertText, -- 1437
									"field" -- 1437
								} -- 1437
								_len_0 = _len_0 + 1 -- 1437
							end -- 1436
							suggestions = _accum_0 -- 1436
						end -- 1436
						return { -- 1438
							success = true, -- 1438
							suggestions = suggestions -- 1438
						} -- 1438
					end -- 1435
				end -- 1392
			end -- 1329
		end -- 1329
	end -- 1329
	return { -- 1328
		success = false -- 1328
	} -- 1328
end) -- 1328
local getUploadFilename -- 1440
getUploadFilename = function(req, multipartFilename) -- 1440
	local filename = req.params.name -- 1441
	if not (type(filename) == "string" and filename ~= "") then -- 1442
		filename = multipartFilename -- 1442
	end -- 1442
	if not (type(filename) == "string" and filename ~= "") then -- 1443
		return -- 1443
	end -- 1443
	if filename:sub(1, 1) == "/" or filename:sub(-1) == "/" or filename:find("//", 1, true) or filename:find("\\", 1, true) or filename:find(":", 1, true) or filename:find("\0", 1, true) then -- 1446
		return -- 1446
	end -- 1446
	local parts -- 1447
	do -- 1447
		local _accum_0 = { } -- 1447
		local _len_0 = 1 -- 1447
		for part in filename:gmatch("[^/]+") do -- 1447
			_accum_0[_len_0] = part -- 1447
			_len_0 = _len_0 + 1 -- 1447
		end -- 1447
		parts = _accum_0 -- 1447
	end -- 1447
	if #parts == 0 then -- 1448
		return -- 1448
	end -- 1448
	for _index_0 = 1, #parts do -- 1449
		local part = parts[_index_0] -- 1449
		if part == "." or part == ".." or part == "" then -- 1450
			return -- 1450
		end -- 1450
	end -- 1449
	return filename -- 1451
end -- 1440
HttpServer:upload("/upload", function(req, multipartFilename) -- 1455
	do -- 1456
		local _type_0 = type(req) -- 1456
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1456
		if _tab_0 then -- 1456
			local path -- 1456
			do -- 1456
				local _obj_0 = req.params -- 1456
				local _type_1 = type(_obj_0) -- 1456
				if "table" == _type_1 or "userdata" == _type_1 then -- 1456
					path = _obj_0.path -- 1456
				end -- 1456
			end -- 1456
			if path ~= nil then -- 1456
				local filename = getUploadFilename(req, multipartFilename) -- 1457
				if filename then -- 1457
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1458
					if not Content:exist(uploadPath) then -- 1459
						Content:mkdir(uploadPath) -- 1460
					end -- 1459
					local targetPath = Path(uploadPath, filename) -- 1461
					Content:mkdir(Path:getPath(targetPath)) -- 1462
					return targetPath -- 1463
				end -- 1457
			end -- 1456
		end -- 1456
	end -- 1456
	return nil -- 1455
end, function(req, file) -- 1464
	do -- 1465
		local _type_0 = type(req) -- 1465
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1465
		if _tab_0 then -- 1465
			local path -- 1465
			do -- 1465
				local _obj_0 = req.params -- 1465
				local _type_1 = type(_obj_0) -- 1465
				if "table" == _type_1 or "userdata" == _type_1 then -- 1465
					path = _obj_0.path -- 1465
				end -- 1465
			end -- 1465
			if path ~= nil then -- 1465
				path = Path(Content.writablePath, path) -- 1466
				if Content:exist(path) then -- 1467
					local uploadPath = Path(Content.writablePath, ".upload", "files") -- 1468
					local targetPath = Path(path, Path:getRelative(file, uploadPath)) -- 1469
					Content:mkdir(Path:getPath(targetPath)) -- 1470
					if Content:move(file, targetPath) then -- 1471
						return true -- 1472
					end -- 1471
				end -- 1467
			end -- 1465
		end -- 1465
	end -- 1465
	return false -- 1464
end) -- 1453
HttpServer:post("/list", function(req) -- 1475
	do -- 1476
		local _type_0 = type(req) -- 1476
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1476
		if _tab_0 then -- 1476
			local path -- 1476
			do -- 1476
				local _obj_0 = req.body -- 1476
				local _type_1 = type(_obj_0) -- 1476
				if "table" == _type_1 or "userdata" == _type_1 then -- 1476
					path = _obj_0.path -- 1476
				end -- 1476
			end -- 1476
			if path ~= nil then -- 1476
				if Content:exist(path) then -- 1477
					local files = { } -- 1478
					local visitAssets -- 1479
					visitAssets = function(path, folder) -- 1479
						local dirs = Content:getDirs(path) -- 1480
						for _index_0 = 1, #dirs do -- 1481
							local dir = dirs[_index_0] -- 1481
							if dir:match("^%.") or dir == "node_modules" then -- 1482
								goto _continue_0 -- 1482
							end -- 1482
							local current -- 1483
							if folder == "" then -- 1483
								current = dir -- 1484
							else -- 1486
								current = Path(folder, dir) -- 1486
							end -- 1483
							files[#files + 1] = current -- 1487
							visitAssets(Path(path, dir), current) -- 1488
							::_continue_0:: -- 1482
						end -- 1481
						local fs = Content:getFiles(path) -- 1489
						for _index_0 = 1, #fs do -- 1490
							local f = fs[_index_0] -- 1490
							if (".DS_Store" == f) then -- 1491
								goto _continue_1 -- 1492
							end -- 1491
							if folder == "" then -- 1493
								files[#files + 1] = f -- 1494
							else -- 1496
								files[#files + 1] = Path(folder, f) -- 1496
							end -- 1493
							::_continue_1:: -- 1491
						end -- 1490
					end -- 1479
					visitAssets(path, "") -- 1497
					if #files == 0 then -- 1498
						files = nil -- 1498
					end -- 1498
					return { -- 1499
						success = true, -- 1499
						files = files -- 1499
					} -- 1499
				end -- 1477
			end -- 1476
		end -- 1476
	end -- 1476
	return { -- 1475
		success = false -- 1475
	} -- 1475
end) -- 1475
local updater = require("Tools.SelfUpdater.Service") -- 1502
HttpServer:post("/engine-update/state", function() -- 1503
	return require("Script.Dev.Entry").getUpdateState() -- 1503
end) -- 1503
HttpServer:post("/engine-update/check", function(req) -- 1504
	local source = req.body and req.body.source -- 1505
	if not (source == nil or ("AtomGit" == source or "GitHub" == source)) then -- 1506
		return { -- 1506
			success = false -- 1506
		} -- 1506
	end -- 1506
	return { -- 1507
		success = require("Script.Dev.Entry").checkForUpdates(true, source) -- 1507
	} -- 1507
end) -- 1504
HttpServer:post("/engine-update/download", function(req) -- 1508
	local target = req.body and req.body.platform -- 1509
	if target ~= nil then -- 1510
		if not (("windows-x64" == target or "windows-x64-opengl" == target or "windows-x64-msi" == target or "windows-x64-opengl-msi" == target)) then -- 1511
			return { -- 1511
				success = false -- 1511
			} -- 1511
		end -- 1511
	end -- 1510
	return { -- 1512
		success = updater.downloadUpdate(target) -- 1512
	} -- 1512
end) -- 1508
HttpServer:post("/engine-update/cancel", function() -- 1513
	return { -- 1513
		success = updater.cancelOperation() -- 1513
	} -- 1513
end) -- 1513
HttpServer:post("/engine-update/discard", function() -- 1514
	return { -- 1514
		success = updater.discardPrepared() -- 1514
	} -- 1514
end) -- 1514
HttpServer:post("/engine-update/ignore", function() -- 1515
	return { -- 1515
		success = updater.ignoreUpdate() -- 1515
	} -- 1515
end) -- 1515
HttpServer:post("/engine-update/install", function(req) -- 1516
	return { -- 1516
		success = updater.installUpdate(req.body and req.body.confirmed == true) -- 1516
	} -- 1516
end) -- 1516
HttpServer:post("/info", function(req) -- 1518
	local Entry = require("Script.Dev.Entry") -- 1519
	local config = Entry.getConfig() -- 1520
	do -- 1521
		local _type_0 = type(req) -- 1521
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1521
		if _tab_0 then -- 1521
			local webIDETourCompleted -- 1521
			do -- 1521
				local _obj_0 = req.body -- 1521
				local _type_1 = type(_obj_0) -- 1521
				if "table" == _type_1 or "userdata" == _type_1 then -- 1521
					webIDETourCompleted = _obj_0.webIDETourCompleted -- 1521
				end -- 1521
			end -- 1521
			if webIDETourCompleted ~= nil then -- 1521
				config.webIDETourCompleted = webIDETourCompleted == true -- 1522
			end -- 1521
		end -- 1521
	end -- 1521
	local webProfiler, drawerWidth, webIDETourCompleted = config.webProfiler, config.drawerWidth, config.webIDETourCompleted -- 1523
	local engineDev = Entry.getEngineDev() -- 1524
	Entry.connectWebIDE(req.body and req.body.embedded == true) -- 1525
	return { -- 1527
		platform = App.platform, -- 1527
		locale = App.locale, -- 1528
		version = App.version, -- 1529
		debugging = App.debugging, -- 1529
		localAccess = req.localAccess == true, -- 1529
		engineDev = engineDev, -- 1530
		webProfiler = webProfiler, -- 1531
		drawerWidth = drawerWidth, -- 1532
		webIDETourCompleted = webIDETourCompleted == true -- 1533
	} -- 1526
end) -- 1518
HttpServer:post("/workspace", function(req) -- 1535
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1536
		return { -- 1536
			success = false, -- 1536
			code = "UNSUPPORTED_PLATFORM" -- 1536
		} -- 1536
	end -- 1536
	local Entry = require("Script.Dev.Entry") -- 1537
	do -- 1538
		local _type_0 = type(req) -- 1538
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1538
		if _tab_0 then -- 1538
			local action -- 1538
			do -- 1538
				local _obj_0 = req.body -- 1538
				local _type_1 = type(_obj_0) -- 1538
				if "table" == _type_1 or "userdata" == _type_1 then -- 1538
					action = _obj_0.action -- 1538
				end -- 1538
			end -- 1538
			local requestId -- 1538
			do -- 1538
				local _obj_0 = req.body -- 1538
				local _type_1 = type(_obj_0) -- 1538
				if "table" == _type_1 or "userdata" == _type_1 then -- 1538
					requestId = _obj_0.requestId -- 1538
				end -- 1538
			end -- 1538
			if action ~= nil and requestId ~= nil then -- 1538
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1539
					return invalidArguments -- 1539
				end -- 1539
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1541
				thread(function() -- 1543
					sleep() -- 1544
					local finish -- 1545
					finish = function(result) -- 1545
						result.name = "WorkspaceResult" -- 1546
						result.requestId = requestId -- 1547
						return emit("AppWS", "Send", json.encode(result)) -- 1548
					end -- 1545
					if action == "choose" then -- 1549
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1550
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1551
						return finish({ -- 1552
							success = false, -- 1552
							code = "WEB_IDE_CONNECTED" -- 1552
						}) -- 1552
					else -- 1554
						Entry.setWorkspace(Content.appPath) -- 1554
						return finish({ -- 1555
							success = true -- 1555
						}) -- 1555
					end -- 1549
				end) -- 1543
				return { -- 1556
					success = true -- 1556
				} -- 1556
			end -- 1538
		end -- 1538
	end -- 1538
	return invalidArguments -- 1535
end) -- 1535
local ensureLLMConfigTable -- 1558
ensureLLMConfigTable = function() -- 1558
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1559
	if columns and #columns > 0 then -- 1560
		local expected = { -- 1562
			id = true, -- 1562
			name = true, -- 1563
			url = true, -- 1564
			model = true, -- 1565
			api_key = true, -- 1566
			context_window = true, -- 1567
			temperature = true, -- 1568
			max_tokens = true, -- 1569
			reasoning_effort = true, -- 1570
			custom_options = true, -- 1571
			supports_function_calling = true, -- 1572
			active = true, -- 1573
			created_at = true, -- 1574
			updated_at = true -- 1575
		} -- 1561
		local existing = { } -- 1577
		local valid = true -- 1578
		for _index_0 = 1, #columns do -- 1579
			local row = columns[_index_0] -- 1579
			local columnName = tostring(row[2]) -- 1580
			existing[columnName] = true -- 1581
			if not expected[columnName] then -- 1582
				valid = false -- 1583
				break -- 1584
			end -- 1582
		end -- 1579
		if valid then -- 1585
			if not existing.context_window then -- 1586
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1587
			end -- 1586
			if not existing.temperature then -- 1588
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1589
			end -- 1588
			if not existing.max_tokens then -- 1590
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1591
			end -- 1590
			if not existing.reasoning_effort then -- 1592
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1593
			end -- 1592
			if not existing.custom_options then -- 1594
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1595
			end -- 1594
		else -- 1597
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1597
		end -- 1585
	end -- 1560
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
	]]) -- 1598
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1617
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1618
end -- 1558
local normalizeContextWindow -- 1620
normalizeContextWindow = function(value) -- 1620
	local contextWindow = tonumber(value) -- 1621
	if contextWindow == nil or contextWindow < 64000 then -- 1622
		return 64000 -- 1623
	end -- 1622
	return math.max(64000, math.floor(contextWindow)) -- 1624
end -- 1620
local normalizeTemperature -- 1626
normalizeTemperature = function(value) -- 1626
	local temperature = tonumber(value) -- 1627
	if temperature == nil then -- 1628
		return 0.1 -- 1629
	end -- 1628
	return math.max(0, math.min(2, temperature)) -- 1630
end -- 1626
local normalizeMaxTokens -- 1632
normalizeMaxTokens = function(value) -- 1632
	local maxTokens = tonumber(value) -- 1633
	if maxTokens == nil or maxTokens < 1 then -- 1634
		return 64000 -- 1635
	end -- 1634
	return math.max(1, math.floor(maxTokens)) -- 1636
end -- 1632
local normalizeReasoningEffort -- 1638
normalizeReasoningEffort = function(value) -- 1638
	if value == nil then -- 1639
		return "" -- 1640
	end -- 1639
	local effort = tostring(value) -- 1641
	return effort:match("^%s*(.-)%s*$") or "" -- 1642
end -- 1638
local normalizeCustomOptions -- 1644
normalizeCustomOptions = function(value) -- 1644
	if value == nil then -- 1645
		return "" -- 1646
	end -- 1645
	local options = tostring(value) -- 1647
	options = options:match("^%s*(.-)%s*$") or "" -- 1648
	return options -- 1649
end -- 1644
local validateCustomOptions -- 1651
validateCustomOptions = function(value) -- 1651
	local options = normalizeCustomOptions(value) -- 1652
	if options == "" then -- 1653
		return true -- 1653
	end -- 1653
	if not options:match("^%s*{") then -- 1654
		return false -- 1654
	end -- 1654
	local decoded = json.decode(options) -- 1655
	return type(decoded) == "table" -- 1656
end -- 1651
HttpServer:post("/llm/list", function() -- 1658
	ensureLLMConfigTable() -- 1659
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1660
	local items -- 1664
	if rows and #rows > 0 then -- 1664
		local _accum_0 = { } -- 1665
		local _len_0 = 1 -- 1665
		for _index_0 = 1, #rows do -- 1665
			local _des_0 = rows[_index_0] -- 1665
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1665
			_accum_0[_len_0] = { -- 1666
				id = id, -- 1666
				name = name, -- 1666
				url = url, -- 1666
				model = model, -- 1666
				key = key, -- 1666
				contextWindow = normalizeContextWindow(contextWindow), -- 1666
				temperature = normalizeTemperature(temperature), -- 1666
				maxTokens = normalizeMaxTokens(maxTokens), -- 1666
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1666
				customOptions = normalizeCustomOptions(customOptions) -- 1666
			} -- 1666
			_len_0 = _len_0 + 1 -- 1666
		end -- 1665
		items = _accum_0 -- 1664
	end -- 1664
	return { -- 1667
		success = true, -- 1667
		items = items -- 1667
	} -- 1667
end) -- 1658
HttpServer:post("/llm/create", function(req) -- 1669
	ensureLLMConfigTable() -- 1670
	do -- 1671
		local _type_0 = type(req) -- 1671
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1671
		if _tab_0 then -- 1671
			local body = req.body -- 1671
			if body ~= nil then -- 1671
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1672
				local now = os.time() -- 1673
				if name == nil or url == nil or model == nil or key == nil then -- 1674
					return invalidArguments -- 1675
				end -- 1674
				local names = require("Agent.Config.LLMConfigNames") -- 1676
				name = names.normalizeLLMConfigName(name) -- 1677
				if not name then -- 1678
					return { -- 1678
						success = false, -- 1678
						code = "INVALID_LLM_CONFIG_NAME", -- 1678
						message = "LLM configuration name must be a non-empty string" -- 1678
					} -- 1678
				end -- 1678
				local nameCheck = names.checkLLMConfigName(name) -- 1679
				if not nameCheck.success then -- 1680
					return nameCheck -- 1680
				end -- 1680
				contextWindow = normalizeContextWindow(contextWindow) -- 1681
				temperature = normalizeTemperature(temperature) -- 1682
				maxTokens = normalizeMaxTokens(maxTokens) -- 1683
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1684
				customOptions = normalizeCustomOptions(customOptions) -- 1685
				if not validateCustomOptions(customOptions) then -- 1686
					return { -- 1686
						success = false, -- 1686
						message = "customOptions must be a JSON object" -- 1686
					} -- 1686
				end -- 1686
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1693
					tostring(name), -- 1693
					tostring(url), -- 1694
					tostring(model), -- 1695
					tostring(key), -- 1696
					contextWindow, -- 1697
					temperature, -- 1698
					maxTokens, -- 1699
					reasoningEffort, -- 1700
					customOptions, -- 1701
					1, -- 1702
					now, -- 1703
					now -- 1704
				}) -- 1687
				if affected < 0 then -- 1706
					nameCheck = names.checkLLMConfigName(name) -- 1707
					if not nameCheck.success then -- 1708
						return nameCheck -- 1708
					end -- 1708
				end -- 1706
				return { -- 1709
					success = affected > 0 -- 1709
				} -- 1709
			end -- 1671
		end -- 1671
	end -- 1671
	return invalidArguments -- 1669
end) -- 1669
HttpServer:post("/llm/update", function(req) -- 1711
	ensureLLMConfigTable() -- 1712
	do -- 1713
		local _type_0 = type(req) -- 1713
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1713
		if _tab_0 then -- 1713
			local body = req.body -- 1713
			if body ~= nil then -- 1713
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1714
				local now = os.time() -- 1715
				id = tonumber(id) -- 1716
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1717
					return invalidArguments -- 1717
				end -- 1717
				local names = require("Agent.Config.LLMConfigNames") -- 1718
				name = names.normalizeLLMConfigName(name) -- 1719
				if not name then -- 1720
					return { -- 1720
						success = false, -- 1720
						code = "INVALID_LLM_CONFIG_NAME", -- 1720
						message = "LLM configuration name must be a non-empty string" -- 1720
					} -- 1720
				end -- 1720
				local nameCheck = names.checkLLMConfigName(name, id) -- 1721
				if not nameCheck.success then -- 1722
					return nameCheck -- 1722
				end -- 1722
				contextWindow = normalizeContextWindow(contextWindow) -- 1723
				temperature = normalizeTemperature(temperature) -- 1724
				maxTokens = normalizeMaxTokens(maxTokens) -- 1725
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1726
				customOptions = normalizeCustomOptions(customOptions) -- 1727
				if not validateCustomOptions(customOptions) then -- 1728
					return { -- 1728
						success = false, -- 1728
						message = "customOptions must be a JSON object" -- 1728
					} -- 1728
				end -- 1728
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1733
					tostring(name), -- 1733
					tostring(url), -- 1734
					tostring(model), -- 1735
					tostring(key), -- 1736
					contextWindow, -- 1737
					temperature, -- 1738
					maxTokens, -- 1739
					reasoningEffort, -- 1740
					customOptions, -- 1741
					now, -- 1742
					id -- 1743
				}) -- 1729
				if affected < 0 then -- 1745
					nameCheck = names.checkLLMConfigName(name, id) -- 1746
					if not nameCheck.success then -- 1747
						return nameCheck -- 1747
					end -- 1747
				end -- 1745
				return { -- 1748
					success = affected > 0 -- 1748
				} -- 1748
			end -- 1713
		end -- 1713
	end -- 1713
	return invalidArguments -- 1711
end) -- 1711
HttpServer:post("/llm/delete", function(req) -- 1750
	ensureLLMConfigTable() -- 1751
	do -- 1752
		local _type_0 = type(req) -- 1752
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1752
		if _tab_0 then -- 1752
			local id -- 1752
			do -- 1752
				local _obj_0 = req.body -- 1752
				local _type_1 = type(_obj_0) -- 1752
				if "table" == _type_1 or "userdata" == _type_1 then -- 1752
					id = _obj_0.id -- 1752
				end -- 1752
			end -- 1752
			if id ~= nil then -- 1752
				id = tonumber(id) -- 1753
				if id == nil then -- 1754
					return invalidArguments -- 1754
				end -- 1754
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1755
					id -- 1755
				}) -- 1755
				return { -- 1756
					success = affected >= 0 -- 1756
				} -- 1756
			end -- 1752
		end -- 1752
	end -- 1752
	return invalidArguments -- 1750
end) -- 1750
HttpServer:post("/local-agent/list", function() -- 1758
	return { -- 1759
		success = true, -- 1759
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1759
		items = AgentLocalAgent.listConfigs() -- 1759
	} -- 1759
end) -- 1758
HttpServer:post("/local-agent/save", function(req) -- 1761
	do -- 1762
		local _type_0 = type(req) -- 1762
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1762
		if _tab_0 then -- 1762
			local body = req.body -- 1762
			if body ~= nil then -- 1762
				return AgentLocalAgent.saveConfig(body) -- 1763
			end -- 1762
		end -- 1762
	end -- 1762
	return invalidArguments -- 1761
end) -- 1761
HttpServer:post("/local-agent/delete", function(req) -- 1765
	do -- 1766
		local _type_0 = type(req) -- 1766
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1766
		if _tab_0 then -- 1766
			local id -- 1766
			do -- 1766
				local _obj_0 = req.body -- 1766
				local _type_1 = type(_obj_0) -- 1766
				if "table" == _type_1 or "userdata" == _type_1 then -- 1766
					id = _obj_0.id -- 1766
				end -- 1766
			end -- 1766
			if id ~= nil then -- 1766
				return AgentLocalAgent.deleteConfig(id) -- 1767
			end -- 1766
		end -- 1766
	end -- 1766
	return invalidArguments -- 1765
end) -- 1765
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1769
	do -- 1770
		local _type_0 = type(req) -- 1770
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1770
		if _tab_0 then -- 1770
			local id -- 1770
			do -- 1770
				local _obj_0 = req.body -- 1770
				local _type_1 = type(_obj_0) -- 1770
				if "table" == _type_1 or "userdata" == _type_1 then -- 1770
					id = _obj_0.id -- 1770
				end -- 1770
			end -- 1770
			if id ~= nil then -- 1770
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1771
			end -- 1770
		end -- 1770
	end -- 1770
	return invalidArguments -- 1769
end) -- 1769
HttpServer:post("/stat", function(req) -- 1773
	do -- 1774
		local _type_0 = type(req) -- 1774
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1774
		if _tab_0 then -- 1774
			local path -- 1774
			do -- 1774
				local _obj_0 = req.body -- 1774
				local _type_1 = type(_obj_0) -- 1774
				if "table" == _type_1 or "userdata" == _type_1 then -- 1774
					path = _obj_0.path -- 1774
				end -- 1774
			end -- 1774
			if path ~= nil then -- 1774
				if not Content:exist(path) then -- 1775
					return { -- 1776
						success = false, -- 1776
						message = "target not existed" -- 1776
					} -- 1776
				end -- 1775
				if Content:isdir(path) then -- 1777
					return { -- 1778
						success = false, -- 1778
						message = "failed to stat a directory" -- 1778
					} -- 1778
				end -- 1777
				local size, isBinary = Content:getAttr(path) -- 1779
				if size then -- 1779
					return { -- 1780
						success = true, -- 1780
						size = size, -- 1780
						isBinary = isBinary -- 1780
					} -- 1780
				end -- 1779
			end -- 1774
		end -- 1774
	end -- 1774
	return { -- 1773
		success = false, -- 1773
		message = "failed to stat" -- 1773
	} -- 1773
end) -- 1773
HttpServer:post("/new", function(req) -- 1782
	do -- 1783
		local _type_0 = type(req) -- 1783
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1783
		if _tab_0 then -- 1783
			local path -- 1783
			do -- 1783
				local _obj_0 = req.body -- 1783
				local _type_1 = type(_obj_0) -- 1783
				if "table" == _type_1 or "userdata" == _type_1 then -- 1783
					path = _obj_0.path -- 1783
				end -- 1783
			end -- 1783
			local content -- 1783
			do -- 1783
				local _obj_0 = req.body -- 1783
				local _type_1 = type(_obj_0) -- 1783
				if "table" == _type_1 or "userdata" == _type_1 then -- 1783
					content = _obj_0.content -- 1783
				end -- 1783
			end -- 1783
			local folder -- 1783
			do -- 1783
				local _obj_0 = req.body -- 1783
				local _type_1 = type(_obj_0) -- 1783
				if "table" == _type_1 or "userdata" == _type_1 then -- 1783
					folder = _obj_0.folder -- 1783
				end -- 1783
			end -- 1783
			if path ~= nil and content ~= nil and folder ~= nil then -- 1783
				if Content:exist(path) then -- 1784
					return { -- 1785
						success = false, -- 1785
						message = "TargetExisted" -- 1785
					} -- 1785
				end -- 1784
				local parent = Path:getPath(path) -- 1786
				local files = Content:getFiles(parent) -- 1787
				if folder then -- 1788
					local name = Path:getFilename(path):lower() -- 1789
					for _index_0 = 1, #files do -- 1790
						local file = files[_index_0] -- 1790
						if name == Path:getFilename(file):lower() then -- 1791
							return { -- 1792
								success = false, -- 1792
								message = "TargetExisted" -- 1792
							} -- 1792
						end -- 1791
					end -- 1790
					if Content:mkdir(path) then -- 1793
						return { -- 1794
							success = true -- 1794
						} -- 1794
					end -- 1793
				else -- 1796
					local name = Path:getName(path):lower() -- 1796
					local targetExt = Path:getExt(path) -- 1797
					for _index_0 = 1, #files do -- 1798
						local file = files[_index_0] -- 1798
						if name == Path:getName(file):lower() then -- 1799
							local ext = Path:getExt(file) -- 1800
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1801
								goto _continue_0 -- 1802
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1803
								goto _continue_0 -- 1804
							end -- 1801
							return { -- 1805
								success = false, -- 1805
								message = "SourceExisted" -- 1805
							} -- 1805
						end -- 1799
						::_continue_0:: -- 1799
					end -- 1798
					if Content:save(path, content) then -- 1806
						return { -- 1807
							success = true -- 1807
						} -- 1807
					end -- 1806
				end -- 1788
			end -- 1783
		end -- 1783
	end -- 1783
	return { -- 1782
		success = false, -- 1782
		message = "Failed" -- 1782
	} -- 1782
end) -- 1782
local deleteAsset -- 1809
deleteAsset = function(path) -- 1809
	if not Content:exist(path) then -- 1810
		return false -- 1810
	end -- 1810
	local projectRoot -- 1811
	if Content:isdir(path) and isProjectRootDir(path) then -- 1811
		projectRoot = path -- 1811
	else -- 1811
		projectRoot = nil -- 1811
	end -- 1811
	local parent = Path:getPath(path) -- 1812
	local files = Content:getFiles(parent) -- 1813
	local name = Path:getName(path):lower() -- 1814
	local ext = Path:getExt(path) -- 1815
	for _index_0 = 1, #files do -- 1816
		local file = files[_index_0] -- 1816
		if name == Path:getName(file):lower() then -- 1817
			local _exp_0 = Path:getExt(file) -- 1818
			if "tl" == _exp_0 then -- 1818
				if ("vs" == ext) then -- 1818
					Content:remove(Path(parent, file)) -- 1819
				end -- 1818
			elseif "lua" == _exp_0 then -- 1820
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1820
					Content:remove(Path(parent, file)) -- 1821
				end -- 1820
			end -- 1818
		end -- 1817
	end -- 1816
	if Content:remove(path) then -- 1822
		if projectRoot then -- 1823
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1824
		end -- 1823
		return true -- 1825
	end -- 1822
	return false -- 1826
end -- 1809
local moveAsset -- 1828
moveAsset = function(old, new) -- 1828
	if not (Content:exist(old) and not Content:exist(new)) then -- 1829
		return false -- 1829
	end -- 1829
	local renamedDir = Content:isdir(old) -- 1830
	local parent = Path:getPath(new) -- 1831
	local files = Content:getFiles(parent) -- 1832
	if renamedDir then -- 1833
		local name = Path:getFilename(new):lower() -- 1834
		for _index_0 = 1, #files do -- 1835
			local file = files[_index_0] -- 1835
			if name == Path:getFilename(file):lower() then -- 1836
				return false -- 1837
			end -- 1836
		end -- 1835
	else -- 1839
		local name = Path:getName(new):lower() -- 1839
		local ext = Path:getExt(new) -- 1840
		for _index_0 = 1, #files do -- 1841
			local file = files[_index_0] -- 1841
			if name == Path:getName(file):lower() then -- 1842
				local fileExt = Path:getExt(file) -- 1843
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1844
					goto _continue_0 -- 1845
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1846
					goto _continue_0 -- 1847
				end -- 1844
				return false -- 1848
			end -- 1842
			::_continue_0:: -- 1842
		end -- 1841
	end -- 1833
	if not Content:move(old, new) then -- 1849
		return false -- 1849
	end -- 1849
	if renamedDir then -- 1850
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1851
	end -- 1850
	local newParent = Path:getPath(new) -- 1852
	parent = Path:getPath(old) -- 1853
	files = Content:getFiles(parent) -- 1854
	local newName = Path:getName(new) -- 1855
	local oldName = Path:getName(old) -- 1856
	local name = oldName:lower() -- 1857
	local ext = Path:getExt(old) -- 1858
	for _index_0 = 1, #files do -- 1859
		local file = files[_index_0] -- 1859
		if name == Path:getName(file):lower() then -- 1860
			local _exp_0 = Path:getExt(file) -- 1861
			if "tl" == _exp_0 then -- 1861
				if ("vs" == ext) then -- 1861
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1862
				end -- 1861
			elseif "lua" == _exp_0 then -- 1863
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1863
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1864
				end -- 1863
			end -- 1861
		end -- 1860
	end -- 1859
	return true -- 1865
end -- 1828
HttpServer:post("/delete", function(req) -- 1867
	do -- 1868
		local _type_0 = type(req) -- 1868
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1868
		if _tab_0 then -- 1868
			local path -- 1868
			do -- 1868
				local _obj_0 = req.body -- 1868
				local _type_1 = type(_obj_0) -- 1868
				if "table" == _type_1 or "userdata" == _type_1 then -- 1868
					path = _obj_0.path -- 1868
				end -- 1868
			end -- 1868
			if path ~= nil then -- 1868
				if isIDEWebViewProfilePath(path, true) then -- 1869
					return { -- 1869
						success = false, -- 1869
						message = "Cannot delete the IDE WebView2 data directory" -- 1869
					} -- 1869
				end -- 1869
				if deleteAsset(path) then -- 1870
					return { -- 1870
						success = true -- 1870
					} -- 1870
				end -- 1870
			end -- 1868
		end -- 1868
	end -- 1868
	return { -- 1867
		success = false -- 1867
	} -- 1867
end) -- 1867
HttpServer:post("/rename", function(req) -- 1872
	do -- 1873
		local _type_0 = type(req) -- 1873
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1873
		if _tab_0 then -- 1873
			local old -- 1873
			do -- 1873
				local _obj_0 = req.body -- 1873
				local _type_1 = type(_obj_0) -- 1873
				if "table" == _type_1 or "userdata" == _type_1 then -- 1873
					old = _obj_0.old -- 1873
				end -- 1873
			end -- 1873
			local new -- 1873
			do -- 1873
				local _obj_0 = req.body -- 1873
				local _type_1 = type(_obj_0) -- 1873
				if "table" == _type_1 or "userdata" == _type_1 then -- 1873
					new = _obj_0.new -- 1873
				end -- 1873
			end -- 1873
			if old ~= nil and new ~= nil then -- 1873
				if moveAsset(old, new) then -- 1874
					return { -- 1874
						success = true -- 1874
					} -- 1874
				end -- 1874
			end -- 1873
		end -- 1873
	end -- 1873
	return { -- 1872
		success = false -- 1872
	} -- 1872
end) -- 1872
local normalizeAssetPaths -- 1876
normalizeAssetPaths = function(paths) -- 1876
	if not (type(paths) == "table") then -- 1877
		return nil -- 1877
	end -- 1877
	local unique = { } -- 1878
	local candidates = { } -- 1879
	for _index_0 = 1, #paths do -- 1880
		local path = paths[_index_0] -- 1880
		if not (type(path) == "string") then -- 1881
			return nil -- 1881
		end -- 1881
		local relative = relativeToRoot(path, Content.writablePath) -- 1882
		if relative == nil or relative == "" or not Content:exist(path) then -- 1883
			return nil -- 1883
		end -- 1883
		if not unique[path] then -- 1884
			unique[path] = true -- 1885
			candidates[#candidates + 1] = path -- 1886
		end -- 1884
	end -- 1880
	table.sort(candidates, function(a, b) -- 1887
		return #a < #b -- 1887
	end) -- 1887
	local result = { } -- 1888
	for _index_0 = 1, #candidates do -- 1889
		local path = candidates[_index_0] -- 1889
		local contained = false -- 1890
		for _index_1 = 1, #result do -- 1891
			local parent = result[_index_1] -- 1891
			if relativeToRoot(path, parent) ~= nil then -- 1892
				contained = true -- 1893
				break -- 1894
			end -- 1892
		end -- 1891
		if not contained then -- 1895
			result[#result + 1] = path -- 1895
		end -- 1895
	end -- 1889
	return result -- 1896
end -- 1876
HttpServer:postSchedule("/assets/batch", function(req) -- 1898
	do -- 1899
		local _type_0 = type(req) -- 1899
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1899
		if _tab_0 then -- 1899
			local operation -- 1899
			do -- 1899
				local _obj_0 = req.body -- 1899
				local _type_1 = type(_obj_0) -- 1899
				if "table" == _type_1 or "userdata" == _type_1 then -- 1899
					operation = _obj_0.operation -- 1899
				end -- 1899
			end -- 1899
			local sources -- 1899
			do -- 1899
				local _obj_0 = req.body -- 1899
				local _type_1 = type(_obj_0) -- 1899
				if "table" == _type_1 or "userdata" == _type_1 then -- 1899
					sources = _obj_0.sources -- 1899
				end -- 1899
			end -- 1899
			if operation ~= nil and sources ~= nil then -- 1899
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1900
					return { -- 1900
						success = false, -- 1900
						message = "invalid operation" -- 1900
					} -- 1900
				end -- 1900
				sources = normalizeAssetPaths(sources) -- 1901
				if not (sources and #sources > 0) then -- 1902
					return { -- 1902
						success = false, -- 1902
						message = "invalid sources" -- 1902
					} -- 1902
				end -- 1902
				if operation == "delete" then -- 1903
					for _index_0 = 1, #sources do -- 1904
						local source = sources[_index_0] -- 1904
						if isIDEWebViewProfilePath(source, true) then -- 1905
							return { -- 1905
								success = false, -- 1905
								message = "Cannot delete the IDE WebView2 data directory" -- 1905
							} -- 1905
						end -- 1905
					end -- 1904
				end -- 1903
				local target = req.body.target -- 1906
				local destinations = { } -- 1907
				if operation ~= "delete" then -- 1908
					if not (type(target) == "string") then -- 1909
						return { -- 1909
							success = false, -- 1909
							message = "invalid target" -- 1909
						} -- 1909
					end -- 1909
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1910
					if targetRelative == nil then -- 1911
						return { -- 1911
							success = false, -- 1911
							message = "invalid target" -- 1911
						} -- 1911
					end -- 1911
					if not (Content:exist(target) and Content:isdir(target)) then -- 1912
						return { -- 1912
							success = false, -- 1912
							message = "invalid target" -- 1912
						} -- 1912
					end -- 1912
					for _index_0 = 1, #sources do -- 1913
						local source = sources[_index_0] -- 1913
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1914
							return { -- 1915
								success = false, -- 1915
								message = "target inside source" -- 1915
							} -- 1915
						end -- 1914
						local destination = Path(target, Path:getFilename(source)) -- 1916
						if Content:exist(destination) then -- 1917
							return { -- 1917
								success = false, -- 1917
								message = "target existed" -- 1917
							} -- 1917
						end -- 1917
						if destinations[destination] then -- 1918
							return { -- 1918
								success = false, -- 1918
								message = "duplicate target" -- 1918
							} -- 1918
						end -- 1918
						destinations[destination] = true -- 1919
					end -- 1913
				end -- 1908
				local changes = { } -- 1920
				local affectedSet = { } -- 1921
				local affectedDirectories = { } -- 1922
				local addAffected -- 1923
				addAffected = function(dir) -- 1923
					if affectedSet[dir] then -- 1924
						return -- 1924
					end -- 1924
					affectedSet[dir] = true -- 1925
					affectedDirectories[#affectedDirectories + 1] = dir -- 1926
				end -- 1923
				if operation ~= "delete" then -- 1927
					addAffected(target) -- 1927
				end -- 1927
				for _index_0 = 1, #sources do -- 1928
					local source = sources[_index_0] -- 1928
					addAffected(Path:getPath(source)) -- 1929
					if operation == "delete" then -- 1930
						if not deleteAsset(source) then -- 1931
							return { -- 1931
								success = false, -- 1931
								message = "delete failed", -- 1931
								changes = changes, -- 1931
								affectedDirectories = affectedDirectories -- 1931
							} -- 1931
						end -- 1931
						changes[#changes + 1] = { -- 1932
							old = source -- 1932
						} -- 1932
					else -- 1934
						local destination = Path(target, Path:getFilename(source)) -- 1934
						local ok -- 1935
						if operation == "copy" then -- 1935
							ok = Content:copyAsync(source, destination) -- 1936
						else -- 1938
							ok = moveAsset(source, destination) -- 1938
						end -- 1935
						if not ok then -- 1939
							return { -- 1939
								success = false, -- 1939
								message = operation .. " failed", -- 1939
								changes = changes, -- 1939
								affectedDirectories = affectedDirectories -- 1939
							} -- 1939
						end -- 1939
						changes[#changes + 1] = { -- 1940
							old = source, -- 1940
							new = destination -- 1940
						} -- 1940
					end -- 1930
				end -- 1928
				return { -- 1941
					success = true, -- 1941
					changes = changes, -- 1941
					affectedDirectories = affectedDirectories -- 1941
				} -- 1941
			end -- 1899
		end -- 1899
	end -- 1899
	return { -- 1898
		success = false, -- 1898
		message = "invalid request" -- 1898
	} -- 1898
end) -- 1898
local projectFallbackPaths -- 1943
projectFallbackPaths = function(projectRoot, projFile) -- 1943
	local paths, seen = { }, { } -- 1944
	local add -- 1945
	add = function(dir) -- 1945
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1946
			seen[dir] = true -- 1947
			paths[#paths + 1] = dir -- 1948
		end -- 1946
	end -- 1945
	local addRoot -- 1949
	addRoot = function(root) -- 1949
		local roots = GetProjectSearchPaths(root) -- 1950
		for index = #roots, 1, -1 do -- 1951
			add(roots[index]) -- 1952
		end -- 1951
	end -- 1949
	addRoot(projectRoot) -- 1953
	if projFile and projFile ~= "" then -- 1954
		local projDir = getProjectDirFromFile(projFile) -- 1955
		if projDir then -- 1955
			addRoot(projDir) -- 1956
		else -- 1958
			add(Path:getPath(projFile)) -- 1958
		end -- 1955
	end -- 1954
	return paths -- 1959
end -- 1943
local withProjectSearchPaths -- 1961
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1961
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1962
	if not (#fallbackPaths > 0) then -- 1963
		return fn() -- 1963
	end -- 1963
	local searchPaths = Content.searchPaths -- 1964
	for _index_0 = 1, #fallbackPaths do -- 1965
		local dir = fallbackPaths[_index_0] -- 1965
		Content:addSearchPath(dir) -- 1965
	end -- 1965
	local _ <close> = setmetatable({ }, { -- 1966
		__close = function() -- 1966
			Content.searchPaths = searchPaths -- 1966
		end -- 1966
	}) -- 1966
	return fn() -- 1967
end -- 1961
HttpServer:post("/exist", function(req) -- 1968
	do -- 1969
		local _type_0 = type(req) -- 1969
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1969
		if _tab_0 then -- 1969
			local file -- 1969
			do -- 1969
				local _obj_0 = req.body -- 1969
				local _type_1 = type(_obj_0) -- 1969
				if "table" == _type_1 or "userdata" == _type_1 then -- 1969
					file = _obj_0.file -- 1969
				end -- 1969
			end -- 1969
			if file ~= nil then -- 1969
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1970
					return { -- 1971
						success = Content:exist(file) -- 1971
					} -- 1971
				end) -- 1970
			end -- 1969
		end -- 1969
	end -- 1969
	return { -- 1968
		success = false -- 1968
	} -- 1968
end) -- 1968
HttpServer:postSchedule("/read", function(req) -- 1972
	do -- 1973
		local _type_0 = type(req) -- 1973
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1973
		if _tab_0 then -- 1973
			local path -- 1973
			do -- 1973
				local _obj_0 = req.body -- 1973
				local _type_1 = type(_obj_0) -- 1973
				if "table" == _type_1 or "userdata" == _type_1 then -- 1973
					path = _obj_0.path -- 1973
				end -- 1973
			end -- 1973
			if path ~= nil then -- 1973
				local readFile -- 1974
				readFile = function() -- 1974
					if Content:exist(path) and not Content:isdir(path) then -- 1975
						local content = Content:loadAsync(path) -- 1976
						if content then -- 1976
							return { -- 1977
								content = content, -- 1977
								success = true, -- 1977
								fullPath = Content:getFullPath(path) -- 1977
							} -- 1977
						end -- 1976
					end -- 1975
					return nil -- 1974
				end -- 1974
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 1978
				if result then -- 1978
					return result -- 1978
				end -- 1978
			end -- 1973
		end -- 1973
	end -- 1973
	return { -- 1972
		success = false -- 1972
	} -- 1972
end) -- 1972
local agentDocLanguage -- 1980
agentDocLanguage = function(language) -- 1980
	if language == "zh-Hans" then -- 1981
		return "zh" -- 1981
	else -- 1981
		return "en" -- 1981
	end -- 1981
end -- 1980
HttpServer:postSchedule("/doc/search", function(req) -- 1983
	local body = req.body or { } -- 1984
	local language = body.docLanguage -- 1985
	if not (("en" == language or "zh-Hans" == language)) then -- 1986
		return { -- 1986
			success = false, -- 1986
			message = "unsupported doc language" -- 1986
		} -- 1986
	end -- 1986
	local docType = body.docType -- 1987
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 1988
		return { -- 1988
			success = false, -- 1988
			message = "unsupported doc type" -- 1988
		} -- 1988
	end -- 1988
	local codeLanguage = body.programmingLanguage -- 1989
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 1990
		return { -- 1990
			success = false, -- 1990
			message = "unsupported programming language" -- 1990
		} -- 1990
	end -- 1990
	if not body.pattern then -- 1991
		return { -- 1991
			success = false, -- 1991
			message = "missing pattern" -- 1991
		} -- 1991
	end -- 1991
	local result = nil -- 1992
	AgentTools.searchDoraDocHttp({ -- 1994
		pattern = body.pattern, -- 1994
		docLanguage = agentDocLanguage(language), -- 1995
		docType = docType, -- 1996
		programmingLanguage = codeLanguage, -- 1997
		limit = body.limit, -- 1998
		useRegex = body.useRegex, -- 1999
		caseSensitive = body.caseSensitive, -- 2000
		includeContent = body.includeContent, -- 2001
		contentWindow = body.contentWindow -- 2002
	}, function(res) -- 2003
		result = res -- 2004
	end) -- 1993
	wait(function() -- 2005
		return result ~= nil -- 2005
	end) -- 2005
	if result and result.success then -- 2006
		result.docLanguage = language -- 2007
	end -- 2006
	if result then -- 2008
		return result -- 2009
	else -- 2011
		return { -- 2011
			success = false, -- 2011
			message = "doc search failed" -- 2011
		} -- 2011
	end -- 2008
	return { -- 1983
		success = false, -- 1983
		message = "invalid call" -- 1983
	} -- 1983
end) -- 1983
HttpServer:postSchedule("/doc/read", function(req) -- 2013
	local body = req.body or { } -- 2014
	local language = body.docLanguage -- 2015
	if not (("en" == language or "zh-Hans" == language)) then -- 2016
		return { -- 2016
			success = false, -- 2016
			message = "unsupported doc language" -- 2016
		} -- 2016
	end -- 2016
	if not body.file then -- 2017
		return { -- 2017
			success = false, -- 2017
			message = "missing file" -- 2017
		} -- 2017
	end -- 2017
	local result = AgentTools.readDoraDoc({ -- 2019
		docLanguage = agentDocLanguage(language), -- 2019
		file = body.file, -- 2020
		startLine = body.startLine, -- 2021
		endLine = body.endLine -- 2022
	}) -- 2018
	if result and result.success then -- 2023
		result.docLanguage = language -- 2024
	end -- 2023
	return result -- 2025
end) -- 2013
local readSyncFile -- 2027
readSyncFile = function(req) -- 2027
	do -- 2028
		local _type_0 = type(req) -- 2028
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2028
		if _tab_0 then -- 2028
			local params = req.params -- 2028
			if params ~= nil then -- 2028
				local path = params.path -- 2029
				if not (type(path) == "string" and path ~= "") then -- 2030
					return { -- 2030
						success = false, -- 2030
						message = "invalid path" -- 2030
					} -- 2030
				end -- 2030
				local exts -- 2031
				if params.exts then -- 2031
					local _accum_0 = { } -- 2032
					local _len_0 = 1 -- 2032
					for ext in params.exts:gmatch("[^|]*") do -- 2032
						_accum_0[_len_0] = ext -- 2032
						_len_0 = _len_0 + 1 -- 2032
					end -- 2032
					exts = _accum_0 -- 2032
				else -- 2033
					exts = { -- 2033
						"" -- 2033
					} -- 2033
				end -- 2031
				local readFileAt -- 2034
				readFileAt = function(targetPath) -- 2034
					if Content:exist(targetPath) then -- 2035
						local content = Content:load(targetPath) -- 2036
						if content then -- 2036
							return { -- 2037
								content = content, -- 2037
								success = true, -- 2037
								fullPath = Content:getFullPath(targetPath) -- 2037
							} -- 2037
						end -- 2036
					end -- 2035
					return nil -- 2034
				end -- 2034
				local readFile -- 2038
				readFile = function(fallbackPaths) -- 2038
					for _index_0 = 1, #exts do -- 2039
						local ext = exts[_index_0] -- 2039
						local targetPath = path .. ext -- 2040
						if not Content:isAbsolutePath(targetPath) then -- 2041
							for _index_1 = 1, #fallbackPaths do -- 2042
								local fallback = fallbackPaths[_index_1] -- 2042
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2043
								if fallbackResult then -- 2043
									return fallbackResult -- 2044
								end -- 2043
							end -- 2042
						end -- 2041
						local fileResult = readFileAt(targetPath) -- 2045
						if fileResult then -- 2045
							return fileResult -- 2046
						end -- 2045
					end -- 2039
					return nil -- 2038
				end -- 2038
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2047
				if readResult then -- 2047
					return readResult -- 2048
				end -- 2047
			end -- 2028
		end -- 2028
	end -- 2028
	return { -- 2027
		success = false -- 2027
	} -- 2027
end -- 2027
HttpServer:get("/read-sync", readSyncFile) -- 2050
HttpServer:post("/read-sync", function(req) -- 2051
	return readSyncFile({ -- 2051
		params = req.body -- 2051
	}) -- 2051
end) -- 2051
local addGeneratedSourceHeader -- 2053
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2053
	if preserveTIC80 == nil then -- 2053
		preserveTIC80 = false -- 2053
	end -- 2053
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2054
	if preserveTIC80 then -- 2055
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2056
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2057
		end -- 2056
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2058
	end -- 2055
	return tostring(header) .. "\n" .. tostring(codes) -- 2059
end -- 2053
local compileFileAsync -- 2061
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2061
	if projectRoot == nil then -- 2061
		projectRoot = nil -- 2061
	end -- 2061
	local file = inputFile -- 2062
	local searchPath -- 2063
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2063
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2064
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2067
	elseif not Content:isAbsolutePath(inputFile) then -- 2068
		searchPath = "" -- 2069
	else -- 2070
		local dir = getProjectDirFromFile(inputFile) -- 2070
		if dir then -- 2070
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2071
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2075
		else -- 2077
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2077
			searchPath = "" -- 2080
		end -- 2070
	end -- 2063
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2081
	local yueext = yue.options.extension -- 2082
	local resultCodes = nil -- 2083
	local resultError = nil -- 2084
	do -- 2085
		local _exp_0 = Path:getExt(inputFile) -- 2085
		if yueext == _exp_0 then -- 2085
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2086
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2087
				if not codes then -- 2088
					resultError = err -- 2089
					return -- 2090
				end -- 2088
				local extraGlobal -- 2091
				if isTIC80 then -- 2091
					extraGlobal = tic80APIs -- 2091
				else -- 2091
					extraGlobal = nil -- 2091
				end -- 2091
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2092
				if not success then -- 2093
					local diagnostics -- 2094
					do -- 2094
						local _accum_0 = { } -- 2094
						local _len_0 = 1 -- 2094
						for _index_0 = 1, #message do -- 2094
							local _des_0 = message[_index_0] -- 2094
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2094
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2095
							_len_0 = _len_0 + 1 -- 2095
						end -- 2094
						diagnostics = _accum_0 -- 2094
					end -- 2094
					resultError = table.concat(diagnostics, "\n") -- 2096
					return -- 2097
				end -- 2093
				if codes == "" then -- 2098
					resultCodes = "" -- 2099
					return nil -- 2100
				end -- 2098
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2101
				return resultCodes -- 2102
			end, function(success) -- 2087
				if not success then -- 2103
					if resultCodes == nil then -- 2104
						resultCodes = false -- 2105
					elseif resultCodes ~= "" then -- 2106
						resultCodes = false -- 2107
						resultError = "failed to save " .. tostring(outputFile) -- 2108
					end -- 2104
				end -- 2103
			end) -- 2087
		elseif "tl" == _exp_0 then -- 2109
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2110
			if isTIC80 then -- 2111
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2112
			end -- 2111
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2113
			if codes then -- 2114
				if isTIC80 then -- 2115
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2116
				end -- 2115
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2117
				if not Content:saveAsync(outputFile, resultCodes) then -- 2118
					resultCodes = false -- 2119
					resultError = "failed to save " .. tostring(outputFile) -- 2120
				end -- 2118
			else -- 2122
				resultCodes = false -- 2122
				resultError = err -- 2123
			end -- 2114
		elseif "xml" == _exp_0 then -- 2124
			local codes, err = xml.tolua(sourceCodes) -- 2125
			if codes then -- 2126
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2127
				if not Content:saveAsync(outputFile, resultCodes) then -- 2128
					resultCodes = false -- 2129
					resultError = "failed to save " .. tostring(outputFile) -- 2130
				end -- 2128
			else -- 2132
				resultCodes = false -- 2132
				resultError = err -- 2133
			end -- 2126
		end -- 2085
	end -- 2085
	wait(function() -- 2134
		return resultCodes ~= nil -- 2134
	end) -- 2134
	if resultCodes then -- 2135
		return resultCodes -- 2136
	else -- 2138
		return nil, resultError -- 2138
	end -- 2135
	return nil -- 2061
end -- 2061
HttpServer:postSchedule("/write", function(req) -- 2140
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2141
	local buildSucceeded = false -- 2142
	local _ <close> = setmetatable({ }, { -- 2143
		__close = function() -- 2143
			return finishUpdate(buildSucceeded) -- 2143
		end -- 2143
	}) -- 2143
	do -- 2144
		local _type_0 = type(req) -- 2144
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2144
		if _tab_0 then -- 2144
			local path -- 2144
			do -- 2144
				local _obj_0 = req.body -- 2144
				local _type_1 = type(_obj_0) -- 2144
				if "table" == _type_1 or "userdata" == _type_1 then -- 2144
					path = _obj_0.path -- 2144
				end -- 2144
			end -- 2144
			local content -- 2144
			do -- 2144
				local _obj_0 = req.body -- 2144
				local _type_1 = type(_obj_0) -- 2144
				if "table" == _type_1 or "userdata" == _type_1 then -- 2144
					content = _obj_0.content -- 2144
				end -- 2144
			end -- 2144
			if path ~= nil and content ~= nil then -- 2144
				if Content:saveAsync(path, content) then -- 2145
					do -- 2146
						local _exp_0 = Path:getExt(path) -- 2146
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2146
							if '' == Path:getExt(Path:getName(path)) then -- 2147
								local resultCodes = compileFileAsync(path, content) -- 2148
								buildSucceeded = resultCodes ~= nil -- 2149
								return { -- 2150
									success = true, -- 2150
									resultCodes = resultCodes -- 2150
								} -- 2150
							end -- 2147
						end -- 2146
					end -- 2146
					buildSucceeded = true -- 2151
					return { -- 2152
						success = true -- 2152
					} -- 2152
				end -- 2145
			end -- 2144
		end -- 2144
	end -- 2144
	return { -- 2140
		success = false -- 2140
	} -- 2140
end) -- 2140
local getWaProjectDirFromFile = nil -- 2154
HttpServer:postSchedule("/build", function(req) -- 2156
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2157
	local buildSucceeded = false -- 2158
	local _ <close> = setmetatable({ }, { -- 2159
		__close = function() -- 2159
			return finishUpdate(buildSucceeded) -- 2159
		end -- 2159
	}) -- 2159
	do -- 2160
		local _type_0 = type(req) -- 2160
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2160
		if _tab_0 then -- 2160
			local path -- 2160
			do -- 2160
				local _obj_0 = req.body -- 2160
				local _type_1 = type(_obj_0) -- 2160
				if "table" == _type_1 or "userdata" == _type_1 then -- 2160
					path = _obj_0.path -- 2160
				end -- 2160
			end -- 2160
			if path ~= nil then -- 2160
				local projectRoot = req.body.projectRoot -- 2161
				if Content:isdir(path) then -- 2162
					local projDir = getWaProjectDirFromFile(path) -- 2163
					if projDir then -- 2163
						local message = Wasm:buildWaAsync(projDir) -- 2164
						if message == "" then -- 2165
							return { -- 2166
								success = true -- 2166
							} -- 2166
						else -- 2168
							return { -- 2168
								success = false, -- 2168
								message = message -- 2168
							} -- 2168
						end -- 2165
					end -- 2163
				end -- 2162
				local _exp_0 = Path:getExt(path) -- 2169
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2170
					local content = Content:loadAsync(path) -- 2171
					if content then -- 2171
						local result = godotCheckAsync(path, content, false) -- 2172
						buildSucceeded = result.success and not result.skipped -- 2173
						return { -- 2174
							success = buildSucceeded, -- 2174
							resultCodes = "", -- 2174
							info = result.info -- 2174
						} -- 2174
					end -- 2171
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2175
					if '' == Path:getExt(Path:getName(path)) then -- 2176
						local content = Content:loadAsync(path) -- 2177
						if content then -- 2177
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2178
							if resultCodes then -- 2179
								buildSucceeded = true -- 2180
								return { -- 2181
									success = true, -- 2181
									resultCodes = resultCodes -- 2181
								} -- 2181
							end -- 2179
							return { -- 2182
								success = false, -- 2182
								message = compileError or "Compilation failed" -- 2182
							} -- 2182
						end -- 2177
					end -- 2176
				elseif "wa" == _exp_0 then -- 2183
					local projDir = getWaProjectDirFromFile(path) -- 2184
					if projDir then -- 2184
						local message = Wasm:buildWaAsync(projDir) -- 2185
						if message == "" then -- 2186
							return { -- 2187
								success = true -- 2187
							} -- 2187
						else -- 2189
							return { -- 2189
								success = false, -- 2189
								message = message -- 2189
							} -- 2189
						end -- 2186
					else -- 2191
						return { -- 2191
							success = false, -- 2191
							message = 'Wa file needs a project' -- 2191
						} -- 2191
					end -- 2184
				end -- 2169
			end -- 2160
		end -- 2160
	end -- 2160
	return { -- 2156
		success = false -- 2156
	} -- 2156
end) -- 2156
local extentionLevels = { -- 2194
	vs = 2, -- 2194
	bl = 2, -- 2195
	ts = 1, -- 2196
	tsx = 1, -- 2197
	tl = 1, -- 2198
	yue = 1, -- 2199
	xml = 1, -- 2200
	lua = 0 -- 2201
} -- 2193
local visitAssets -- 2203
visitAssets = function(path, workspace, builtin, recursive) -- 2203
	if recursive == nil then -- 2203
		recursive = true -- 2203
	end -- 2203
	local children = nil -- 2204
	local dirs = Content:getDirs(path) -- 2205
	for _index_0 = 1, #dirs do -- 2206
		local dir = dirs[_index_0] -- 2206
		local dirPath = Path(path, dir) -- 2207
		if workspace then -- 2208
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2209
				goto _continue_0 -- 2210
			end -- 2209
			if isIDEWebViewProfilePath(dirPath) then -- 2211
				goto _continue_0 -- 2211
			end -- 2211
		elseif dir == ".git" or dir == ".godot" then -- 2212
			goto _continue_0 -- 2213
		end -- 2208
		if not children then -- 2214
			children = { } -- 2214
		end -- 2214
		if recursive then -- 2215
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2216
		else -- 2218
			children[#children + 1] = { -- 2219
				key = dirPath, -- 2219
				dir = true, -- 2220
				title = dir, -- 2221
				builtin = builtin, -- 2222
				isLeaf = false -- 2223
			} -- 2218
		end -- 2215
		::_continue_0:: -- 2207
	end -- 2206
	local files = Content:getFiles(path) -- 2225
	local names = { } -- 2226
	for _index_0 = 1, #files do -- 2227
		local file = files[_index_0] -- 2227
		if (".DS_Store" == file) then -- 2228
			goto _continue_1 -- 2229
		end -- 2228
		local ext = Path:getExt(file) -- 2230
		if not extentionLevels[ext] then -- 2231
			names[file] = "" -- 2232
			goto _continue_1 -- 2233
		end -- 2231
		local name = Path:getName(file) -- 2234
		ext = names[name] -- 2235
		if ext then -- 2235
			local lv1 -- 2236
			do -- 2236
				local _exp_0 = extentionLevels[ext] -- 2236
				if _exp_0 ~= nil then -- 2236
					lv1 = _exp_0 -- 2236
				else -- 2236
					lv1 = -1 -- 2236
				end -- 2236
			end -- 2236
			ext = Path:getExt(file) -- 2237
			local lv2 -- 2238
			do -- 2238
				local _exp_0 = extentionLevels[ext] -- 2238
				if _exp_0 ~= nil then -- 2238
					lv2 = _exp_0 -- 2238
				else -- 2238
					lv2 = -1 -- 2238
				end -- 2238
			end -- 2238
			if lv2 > lv1 then -- 2239
				names[name] = ext -- 2240
			elseif lv2 == lv1 then -- 2241
				names[name .. '.' .. ext] = "" -- 2242
			end -- 2239
		else -- 2244
			ext = Path:getExt(file) -- 2244
			if not extentionLevels[ext] then -- 2245
				names[file] = "" -- 2246
			else -- 2248
				names[name] = ext -- 2248
			end -- 2245
		end -- 2235
		::_continue_1:: -- 2228
	end -- 2227
	do -- 2249
		local _accum_0 = { } -- 2249
		local _len_0 = 1 -- 2249
		for name, ext in pairs(names) do -- 2249
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2249
			_len_0 = _len_0 + 1 -- 2249
		end -- 2249
		files = _accum_0 -- 2249
	end -- 2249
	for _index_0 = 1, #files do -- 2250
		local file = files[_index_0] -- 2250
		if not children then -- 2251
			children = { } -- 2251
		end -- 2251
		children[#children + 1] = { -- 2253
			key = Path(path, file), -- 2253
			dir = false, -- 2254
			title = file, -- 2255
			builtin = builtin -- 2256
		} -- 2252
	end -- 2250
	if children then -- 2258
		table.sort(children, function(a, b) -- 2259
			if a.dir == b.dir then -- 2260
				return a.title < b.title -- 2261
			else -- 2263
				return a.dir -- 2263
			end -- 2260
		end) -- 2259
	end -- 2258
	return { -- 2265
		key = path, -- 2265
		dir = true, -- 2266
		title = Path:getFilename(path), -- 2267
		builtin = builtin, -- 2268
		isLeaf = not children, -- 2269
		children = children -- 2270
	} -- 2264
end -- 2203
HttpServer:post("/assets/children", function(req) -- 2273
	do -- 2274
		local _type_0 = type(req) -- 2274
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2274
		if _tab_0 then -- 2274
			local path -- 2274
			do -- 2274
				local _obj_0 = req.body -- 2274
				local _type_1 = type(_obj_0) -- 2274
				if "table" == _type_1 or "userdata" == _type_1 then -- 2274
					path = _obj_0.path -- 2274
				end -- 2274
			end -- 2274
			if path ~= nil then -- 2274
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2275
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2276
					return { -- 2276
						success = false -- 2276
					} -- 2276
				end -- 2276
				if workspace and isIDEWebViewProfilePath(path) then -- 2277
					return { -- 2277
						success = false -- 2277
					} -- 2277
				end -- 2277
				local node = visitAssets(path, workspace, builtin, false) -- 2278
				return { -- 2279
					success = true, -- 2279
					children = node.children or { } -- 2279
				} -- 2279
			end -- 2274
		end -- 2274
	end -- 2274
	return { -- 2273
		success = false -- 2273
	} -- 2273
end) -- 2273
HttpServer:post("/assets/files", function(req) -- 2281
	do -- 2282
		local _type_0 = type(req) -- 2282
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2282
		if _tab_0 then -- 2282
			local path -- 2282
			do -- 2282
				local _obj_0 = req.body -- 2282
				local _type_1 = type(_obj_0) -- 2282
				if "table" == _type_1 or "userdata" == _type_1 then -- 2282
					path = _obj_0.path -- 2282
				end -- 2282
			end -- 2282
			if path ~= nil then -- 2282
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2283
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2284
				if not (workspace or builtin) then -- 2285
					return { -- 2285
						success = false -- 2285
					} -- 2285
				end -- 2285
				if not (Content:exist(path) and Content:isdir(path)) then -- 2286
					return { -- 2286
						success = false -- 2286
					} -- 2286
				end -- 2286
				if workspace and isIDEWebViewProfilePath(path) then -- 2287
					return { -- 2287
						success = false -- 2287
					} -- 2287
				end -- 2287
				local globs = { -- 2288
					"**", -- 2288
					"!**/.DS_Store", -- 2288
					"!**/.godot/**" -- 2288
				} -- 2288
				if workspace then -- 2289
					globs = { -- 2291
						"**", -- 2291
						"!**/.DS_Store", -- 2291
						"!**/.upload/**", -- 2292
						"!**/.download/**", -- 2292
						"!**/.www/**", -- 2293
						"!**/.build/**", -- 2293
						"!**/.git/**", -- 2294
						"!**/.cache/**", -- 2294
						"!**/.godot/**", -- 2295
						"!**/node_modules/**" -- 2296
					} -- 2290
				end -- 2289
				local files -- 2298
				do -- 2298
					local _accum_0 = { } -- 2298
					local _len_0 = 1 -- 2298
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2298
					for _index_0 = 1, #_list_0 do -- 2298
						local file = _list_0[_index_0] -- 2298
						local fullPath = Path(path, file) -- 2299
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2300
							goto _continue_0 -- 2300
						end -- 2300
						_accum_0[_len_0] = fullPath -- 2301
						_len_0 = _len_0 + 1 -- 2299
						::_continue_0:: -- 2299
					end -- 2298
					files = _accum_0 -- 2298
				end -- 2298
				return { -- 2302
					success = true, -- 2302
					files = files -- 2302
				} -- 2302
			end -- 2282
		end -- 2282
	end -- 2282
	return { -- 2281
		success = false -- 2281
	} -- 2281
end) -- 2281
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2346
	local _tab_0 = { -- 2346
		{ -- 2347
			key = Path(Content.assetPath), -- 2347
			dir = true, -- 2348
			builtin = true, -- 2349
			title = zh and "内置资源" or "Built-in", -- 2350
			children = builtinChildren -- 2351
		} -- 2346
	} -- 2353
	local _obj_0 = workspace.children or { } -- 2353
	local _idx_0 = #_tab_0 + 1 -- 2353
	for _index_0 = 1, #_obj_0 do -- 2353
		local _value_0 = _obj_0[_index_0] -- 2353
		_tab_0[_idx_0] = _value_0 -- 2353
		_idx_0 = _idx_0 + 1 -- 2353
	end -- 2353
	return _tab_0 -- 2346
end -- 2346
HttpServer:post("/assets", function(req) -- 2304
	local Entry = require("Script.Dev.Entry") -- 2305
	local engineDev = Entry.getEngineDev() -- 2306
	local workspace -- 2307
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2307
		workspace = { } -- 2308
	else -- 2310
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2310
	end -- 2307
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2311
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2312
	readme.title = zh and "说明文档" or "Readme" -- 2313
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2314
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2315
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2316
	tools.title = zh and "开发工具" or "Tools" -- 2317
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2318
	font.title = zh and "字体" or "Font" -- 2319
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2320
	lib.title = zh and "程序库" or "Lib" -- 2321
	if engineDev then -- 2322
		local _list_0 = lib.children -- 2323
		for _index_0 = 1, #_list_0 do -- 2323
			local child = _list_0[_index_0] -- 2323
			if not (child.title == "Dora") then -- 2324
				goto _continue_0 -- 2324
			end -- 2324
			local title = zh and "zh-Hans" or "en" -- 2325
			do -- 2326
				local _accum_0 = { } -- 2326
				local _len_0 = 1 -- 2326
				local _list_1 = child.children -- 2326
				for _index_1 = 1, #_list_1 do -- 2326
					local c = _list_1[_index_1] -- 2326
					if c.title ~= title then -- 2326
						_accum_0[_len_0] = c -- 2326
						_len_0 = _len_0 + 1 -- 2326
					end -- 2326
				end -- 2326
				child.children = _accum_0 -- 2326
			end -- 2326
			break -- 2327
			::_continue_0:: -- 2324
		end -- 2323
	else -- 2329
		local _accum_0 = { } -- 2329
		local _len_0 = 1 -- 2329
		local _list_0 = lib.children -- 2329
		for _index_0 = 1, #_list_0 do -- 2329
			local child = _list_0[_index_0] -- 2329
			if child.title ~= "Dora" then -- 2329
				_accum_0[_len_0] = child -- 2329
				_len_0 = _len_0 + 1 -- 2329
			end -- 2329
		end -- 2329
		lib.children = _accum_0 -- 2329
	end -- 2322
	local builtinChildren = { -- 2330
		readme, -- 2330
		apiDoc, -- 2330
		tools, -- 2330
		font, -- 2330
		lib -- 2330
	} -- 2330
	if engineDev then -- 2331
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2332
		do -- 2333
			local _obj_0 = dev.children -- 2333
			_obj_0[#_obj_0 + 1] = { -- 2334
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2334
				dir = false, -- 2335
				builtin = true, -- 2336
				title = "init.yue" -- 2337
			} -- 2333
		end -- 2333
		builtinChildren[#builtinChildren + 1] = dev -- 2339
	end -- 2331
	return { -- 2341
		key = Content.writablePath, -- 2341
		dir = true, -- 2342
		root = true, -- 2343
		title = "Assets", -- 2344
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2345
	} -- 2340
end) -- 2304
HttpServer:post("/entry/list", function(req) -- 2357
	local Entry = require("Script.Dev.Entry") -- 2358
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2359
	res.success = true -- 2360
	return res -- 2361
end) -- 2357
HttpServer:post("/run/status", function() -- 2363
	local Entry = require("Script.Dev.Entry") -- 2364
	return Entry.getCurrentEntryStatus() -- 2365
end) -- 2363
if _ENV._G._DoraDebugger then -- 2367
	_ENV._G._DoraDebugger.cleanup(function() -- 2368
		local Entry = require("Script.Dev.Entry") -- 2369
		Entry.stop() -- 2370
		return _ENV._G._DoraDebugger.finish(true) -- 2371
	end) -- 2368
	HttpServer:post("/debug/start", function(req) -- 2373
		local Entry = require("Script.Dev.Entry") -- 2374
		if _ENV._G._DoraDebugger.active() then -- 2375
			return { -- 2375
				success = false, -- 2375
				message = "Stop the debug session first." -- 2375
			} -- 2375
		end -- 2375
		if Entry.getCurrentEntryStatus().running then -- 2376
			return { -- 2376
				success = false, -- 2376
				message = "Stop the current game first." -- 2376
			} -- 2376
		end -- 2376
		local body = req.body or { } -- 2377
		local project = body.project -- 2378
		if not (type(project) == "string" and Content:isAbsolutePath(project) and Content:exist(project) and Content:isdir(project)) then -- 2379
			return { -- 2379
				success = false, -- 2379
				message = "Expected an existing absolute project directory." -- 2379
			} -- 2379
		end -- 2379
		local entry = body.entry or "init.lua" -- 2380
		if not (type(entry) == "string" and entry ~= "" and not Content:isAbsolutePath(entry) and not entry:match("%.%.")) then -- 2381
			return { -- 2381
				success = false, -- 2381
				message = "Expected a project-relative Lua entry." -- 2381
			} -- 2381
		end -- 2381
		local target = Path(project, entry) -- 2382
		if not Content:exist(target) then -- 2383
			return { -- 2383
				success = false, -- 2383
				message = "Build the entry before starting the debugger." -- 2383
			} -- 2383
		end -- 2383
		local _list_0 = (body.breakpoints or { }) -- 2384
		for _index_0 = 1, #_list_0 do -- 2384
			local point = _list_0[_index_0] -- 2384
			if not (type(point.file) == "string" and point.file ~= "" and type(point.line) == "number" and point.line >= 1 and point.line % 1 == 0) then -- 2385
				return { -- 2385
					success = false, -- 2385
					message = "Expected source file and positive integer line." -- 2385
				} -- 2385
			end -- 2385
		end -- 2384
		Entry.allClear() -- 2386
		local session, message = _ENV._G._DoraDebugger.begin(project) -- 2387
		if not session then -- 2388
			return { -- 2388
				success = false, -- 2388
				message = message -- 2388
			} -- 2388
		end -- 2388
		local _list_1 = (body.breakpoints or { }) -- 2389
		for _index_0 = 1, #_list_1 do -- 2389
			local point = _list_1[_index_0] -- 2389
			_ENV._G._DoraDebugger.request("break/add", json.encode({ -- 2390
				session = session, -- 2390
				file = point.file, -- 2390
				line = point.line -- 2390
			})) -- 2390
		end -- 2389
		thread(function() -- 2391
			if not (_ENV._G._DoraDebugger.active() and _ENV._G._DoraDebugger.session() == session and not _ENV._G._DoraDebugger.cancelled()) then -- 2392
				return -- 2392
			end -- 2392
			local success, err = Entry.enterEntryAsync({ -- 2394
				entryName = "Debug", -- 2394
				fileName = Path:replaceExt(target, ""), -- 2395
				workDir = project, -- 2396
				projectRoot = project, -- 2397
				runKind = "project", -- 2398
				debugSession = session -- 2399
			}) -- 2393
			if not (success or _ENV._G._DoraDebugger.cancelled()) then -- 2401
				return _ENV._G._DoraDebugger.finish(false) -- 2401
			end -- 2401
		end) -- 2391
		return { -- 2402
			success = true, -- 2402
			session = session, -- 2402
			state = "starting" -- 2402
		} -- 2402
	end) -- 2373
end -- 2367
local _anon_func_8 = function(explicitEntry) -- 2417
	if explicitEntry ~= nil then -- 2417
		return explicitEntry.kind -- 2417
	end -- 2417
	return nil -- 2417
end -- 2417
local _anon_func_9 = function(doraEntry) -- 2444
	if doraEntry ~= nil then -- 2444
		return doraEntry.root -- 2444
	end -- 2444
	return nil -- 2444
end -- 2444
local _anon_func_10 = function(doraEntry) -- 2449
	if doraEntry ~= nil then -- 2449
		return doraEntry.kind -- 2449
	end -- 2449
	return nil -- 2449
end -- 2449
HttpServer:postSchedule("/run", function(req) -- 2404
	if _ENV._G._DoraDebugger and _ENV._G._DoraDebugger.active() then -- 2405
		return { -- 2405
			success = false, -- 2405
			err = "Stop the debug session first." -- 2405
		} -- 2405
	end -- 2405
	do -- 2406
		local _type_0 = type(req) -- 2406
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2406
		if _tab_0 then -- 2406
			local file -- 2406
			do -- 2406
				local _obj_0 = req.body -- 2406
				local _type_1 = type(_obj_0) -- 2406
				if "table" == _type_1 or "userdata" == _type_1 then -- 2406
					file = _obj_0.file -- 2406
				end -- 2406
			end -- 2406
			if file ~= nil then -- 2406
				if not (type(file) == "string" and file ~= "") then -- 2407
					return { -- 2407
						success = false -- 2407
					} -- 2407
				end -- 2407
				if not Content:isAbsolutePath(file) then -- 2408
					local devFile = Path(Content.writablePath, file) -- 2409
					if Content:exist(devFile) then -- 2410
						file = devFile -- 2410
					end -- 2410
				end -- 2408
				local asProj = req.body.asProj -- 2411
				local isDir = Content:exist(file) and Content:isdir(file) -- 2412
				if isDir and asProj == false then -- 2413
					return { -- 2413
						success = false -- 2413
					} -- 2413
				end -- 2413
				local Entry = require("Script.Dev.Entry") -- 2414
				local workDir -- 2415
				local explicitEntry -- 2416
				if not isDir then -- 2416
					explicitEntry = Director:findProjectEntry(file, false) -- 2416
				end -- 2416
				local doraEntry -- 2417
				if _anon_func_8(explicitEntry) == "dora" then -- 2417
					doraEntry = explicitEntry -- 2417
				end -- 2417
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2418
				if explicitGame and Path:getExt(file) == "lua" then -- 2419
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2421
					explicitGame = project and project.file == explicitEntry.file -- 2422
				end -- 2419
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2423
					local projectRoot = req.body.projectRoot -- 2424
					if isDir then -- 2425
						workDir = file -- 2426
					elseif explicitGame and asProj ~= true then -- 2427
						workDir = explicitEntry.root -- 2428
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2429
						workDir = projectRoot -- 2430
					else -- 2432
						workDir = getProjectDirFromFile(file) -- 2432
					end -- 2425
					local project -- 2434
					if explicitGame and asProj ~= true then -- 2434
						project = explicitEntry -- 2434
					else -- 2434
						project = Director:findProjectEntry(workDir or file) -- 2434
					end -- 2434
					if not project then -- 2435
						return { -- 2435
							success = false, -- 2435
							code = "NO_PROJECT_ENTRY", -- 2435
							err = "No supported project entry was found." -- 2435
						} -- 2435
					end -- 2435
					Entry.allClear() -- 2436
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2437
					local success, err = Entry.enterEntryAsync({ -- 2438
						entryName = "Project", -- 2438
						fileName = project.file, -- 2438
						workDir = project.root, -- 2438
						projectRoot = project.root, -- 2438
						projectKind = project.kind, -- 2438
						runKind = "project" -- 2438
					}) -- 2438
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2439
						local RunTransition = require("Script.Dev.RunTransition") -- 2440
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2441
					end -- 2439
					return { -- 2442
						success = success, -- 2442
						target = Path:getName(project.root), -- 2442
						err = err -- 2442
					} -- 2442
				else -- 2444
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2444
				end -- 2423
				Entry.allClear() -- 2445
				if doraEntry then -- 2446
					file = doraEntry.file -- 2446
				else -- 2446
					file = Path:replaceExt(file, "") -- 2446
				end -- 2446
				local entry = { -- 2448
					entryName = Path:getName(file), -- 2448
					fileName = file, -- 2449
					projectKind = _anon_func_10(doraEntry), -- 2449
					runKind = "file" -- 2450
				} -- 2447
				if workDir then -- 2451
					entry.workDir = workDir -- 2452
					entry.projectRoot = workDir -- 2453
				end -- 2451
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2454
				local success, err = Entry.enterEntryAsync(entry) -- 2455
				if success and not err and req.body.waitForFrame == true then -- 2456
					local RunTransition = require("Script.Dev.RunTransition") -- 2457
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2458
				end -- 2456
				return { -- 2459
					success = success, -- 2459
					err = err -- 2459
				} -- 2459
			end -- 2406
		end -- 2406
	end -- 2406
	return { -- 2404
		success = false -- 2404
	} -- 2404
end) -- 2404
local _anon_func_11 = function(result) -- 2501
	if result.success then -- 2501
		return nil -- 2501
	else -- 2501
		return "PREVIEW_FAILED" -- 2501
	end -- 2501
end -- 2501
HttpServer:postSchedule("/agent/preview", function(req) -- 2461
	local releaseAgent = AgentHost.acquire() -- 2462
	local _ <close> = setmetatable({ }, { -- 2463
		__close = function() -- 2463
			return releaseAgent() -- 2463
		end -- 2463
	}) -- 2463
	do -- 2464
		local _type_0 = type(req) -- 2464
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2464
		if _tab_0 then -- 2464
			local projectRoot -- 2464
			do -- 2464
				local _obj_0 = req.body -- 2464
				local _type_1 = type(_obj_0) -- 2464
				if "table" == _type_1 or "userdata" == _type_1 then -- 2464
					projectRoot = _obj_0.projectRoot -- 2464
				end -- 2464
			end -- 2464
			if projectRoot ~= nil then -- 2464
				if not getProjectSourceRoot(projectRoot) then -- 2465
					return { -- 2465
						success = false, -- 2465
						code = "INVALID_PROJECT", -- 2465
						message = "projectRoot must be an existing absolute directory" -- 2465
					} -- 2465
				end -- 2465
				local entryFile = req.body.entry or "init.lua" -- 2466
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2467
					return { -- 2467
						success = false, -- 2467
						code = "INVALID_ENTRY", -- 2467
						message = "entry must be a non-empty project-relative path" -- 2467
					} -- 2467
				end -- 2467
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2468
					0.5 -- 2468
				} -- 2468
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2469
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2470
					return { -- 2470
						success = false, -- 2470
						code = "INVALID_QUEUE_TIMEOUT", -- 2470
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2470
					} -- 2470
				end -- 2470
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2471
				local AgentOperation = require("Agent.Tool.Operation") -- 2472
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2473
				local requestId = AgentOperation.createOperationId() -- 2474
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2475
				if not enqueued.success then -- 2476
					return { -- 2476
						success = false, -- 2476
						code = "ENTRY_QUEUE_REJECTED", -- 2476
						message = enqueued.message -- 2476
					} -- 2476
				end -- 2476
				local queuedAt = App.runningTime -- 2477
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2478
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2479
						local state = agentEntryRunQueue:get(requestId) -- 2480
						agentEntryRunQueue:cancel(requestId) -- 2481
						return { -- 2483
							success = false, -- 2483
							code = "ENTRY_QUEUE_TIMEOUT", -- 2484
							message = "timed out waiting for the Dora entry runtime", -- 2485
							requestId = requestId, -- 2486
							queuePosition = state.position -- 2487
						} -- 2482
					end -- 2479
					sleep() -- 2488
				end -- 2478
				local queueWaitSeconds = App.runningTime - queuedAt -- 2489
				local _ <close> = setmetatable({ }, { -- 2490
					__close = function() -- 2490
						return agentEntryRunQueue:release(requestId) -- 2490
					end -- 2490
				}) -- 2490
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2491
				local Entry = require("Script.Dev.Entry") -- 2492
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2494
					workDir = projectRoot, -- 2494
					operationId = requestId, -- 2495
					print = function() end -- 2496
				}, Entry) -- 2493
				local result = preview({ -- 2498
					entry = entryFile, -- 2498
					captureAtSeconds = captureAtSeconds -- 2498
				}) -- 2498
				return { -- 2500
					success = result.success, -- 2500
					code = _anon_func_11(result), -- 2501
					message = result.message, -- 2502
					requestId = requestId, -- 2503
					queueWaitSeconds = queueWaitSeconds, -- 2504
					interruptedUserRun = result.interruptedUserRun, -- 2505
					files = result.files, -- 2506
					frames = result.frames -- 2507
				} -- 2499
			end -- 2464
		end -- 2464
	end -- 2464
	return { -- 2461
		success = false, -- 2461
		message = "invalid call" -- 2461
	} -- 2461
end) -- 2461
HttpServer:postSchedule("/agent/command", function(req) -- 2509
	local releaseAgent = AgentHost.acquire() -- 2510
	local _ <close> = setmetatable({ }, { -- 2511
		__close = function() -- 2511
			return releaseAgent() -- 2511
		end -- 2511
	}) -- 2511
	do -- 2512
		local _type_0 = type(req) -- 2512
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2512
		if _tab_0 then -- 2512
			local body = req.body -- 2512
			if body ~= nil then -- 2512
				local projectRoot = body.projectRoot -- 2513
				if not getProjectSourceRoot(projectRoot) then -- 2514
					return { -- 2514
						success = false, -- 2514
						code = "INVALID_PROJECT", -- 2514
						message = "projectRoot must be an existing absolute directory" -- 2514
					} -- 2514
				end -- 2514
				local AgentValidation = require("Agent.Tool.Validation") -- 2515
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2516
				if not validated.success then -- 2517
					return { -- 2517
						success = false, -- 2517
						code = "INVALID_COMMAND", -- 2517
						message = validated.message -- 2517
					} -- 2517
				end -- 2517
				local input = validated.value -- 2518
				local AgentCommand = require("Agent.Tool.Command") -- 2519
				local result = nil -- 2520
				local failure = nil -- 2521
				local promise = AgentCommand.executeCommand({ -- 2523
					workDir = projectRoot, -- 2523
					mode = input.mode, -- 2524
					code = input.code, -- 2525
					command = input.command, -- 2526
					cwd = input.cwd, -- 2527
					timeoutSeconds = input.timeoutSeconds -- 2528
				}) -- 2522
				promise:addCallbacks((function(_, value) -- 2529
					result = value -- 2529
				end), (function(_, err) -- 2529
					failure = tostring(err) -- 2529
				end)) -- 2529
				wait(function() -- 2530
					return result ~= nil or failure ~= nil -- 2530
				end) -- 2530
				if failure then -- 2531
					return { -- 2531
						success = false, -- 2531
						code = "COMMAND_BRIDGE_FAILED", -- 2531
						message = failure -- 2531
					} -- 2531
				end -- 2531
				if not result.success then -- 2532
					result.code = "COMMAND_FAILED" -- 2533
				end -- 2532
				return result -- 2534
			end -- 2512
		end -- 2512
	end -- 2512
	return { -- 2509
		success = false, -- 2509
		code = "INVALID_COMMAND", -- 2509
		message = "invalid call" -- 2509
	} -- 2509
end) -- 2509
HttpServer:postSchedule("/stop", function() -- 2536
	if _ENV._G._DoraDebugger and _ENV._G._DoraDebugger.active() then -- 2537
		return json.decode(_ENV._G._DoraDebugger.request("stop", json.encode({ -- 2538
			session = _ENV._G._DoraDebugger.session() -- 2538
		}))) -- 2538
	end -- 2537
	local Entry = require("Script.Dev.Entry") -- 2539
	return { -- 2540
		success = Entry.stop() -- 2540
	} -- 2540
end) -- 2536
local minifyAsync -- 2542
minifyAsync = function(sourcePath, minifyPath) -- 2542
	if not Content:exist(sourcePath) then -- 2543
		return -- 2543
	end -- 2543
	local Entry = require("Script.Dev.Entry") -- 2544
	local errors = { } -- 2545
	local files = Entry.getAllFiles(sourcePath, { -- 2546
		"lua" -- 2546
	}, true) -- 2546
	do -- 2547
		local _accum_0 = { } -- 2547
		local _len_0 = 1 -- 2547
		for _index_0 = 1, #files do -- 2547
			local file = files[_index_0] -- 2547
			if file:sub(1, 1) ~= '.' then -- 2547
				_accum_0[_len_0] = file -- 2547
				_len_0 = _len_0 + 1 -- 2547
			end -- 2547
		end -- 2547
		files = _accum_0 -- 2547
	end -- 2547
	local paths -- 2548
	do -- 2548
		local _tbl_0 = { } -- 2548
		for _index_0 = 1, #files do -- 2548
			local file = files[_index_0] -- 2548
			_tbl_0[Path:getPath(file)] = true -- 2548
		end -- 2548
		paths = _tbl_0 -- 2548
	end -- 2548
	for path in pairs(paths) do -- 2549
		Content:mkdir(Path(minifyPath, path)) -- 2549
	end -- 2549
	local _ <close> = setmetatable({ }, { -- 2550
		__close = function() -- 2550
			package.loaded["luaminify.FormatMini"] = nil -- 2551
			package.loaded["luaminify.ParseLua"] = nil -- 2552
			package.loaded["luaminify.Scope"] = nil -- 2553
			package.loaded["luaminify.Util"] = nil -- 2554
		end -- 2550
	}) -- 2550
	local FormatMini -- 2555
	do -- 2555
		local _obj_0 = require("luaminify") -- 2555
		FormatMini = _obj_0.FormatMini -- 2555
	end -- 2555
	local fileCount = #files -- 2556
	local count = 0 -- 2557
	for _index_0 = 1, #files do -- 2558
		local file = files[_index_0] -- 2558
		thread(function() -- 2559
			local _ <close> = setmetatable({ }, { -- 2560
				__close = function() -- 2560
					count = count + 1 -- 2560
				end -- 2560
			}) -- 2560
			local input = Path(sourcePath, file) -- 2561
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2562
			if Content:exist(input) then -- 2563
				local sourceCodes = Content:loadAsync(input) -- 2564
				local res, err = FormatMini(sourceCodes) -- 2565
				if res then -- 2566
					Content:saveAsync(output, res) -- 2567
					return print("Minify " .. tostring(file)) -- 2568
				else -- 2570
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2570
				end -- 2566
			else -- 2572
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2572
			end -- 2563
		end) -- 2559
		sleep() -- 2573
	end -- 2558
	wait(function() -- 2574
		return count == fileCount -- 2574
	end) -- 2574
	if #errors > 0 then -- 2575
		print(table.concat(errors, '\n')) -- 2576
	end -- 2575
	print("Obfuscation done.") -- 2577
	return files -- 2578
end -- 2542
local zipping = false -- 2580
HttpServer:postSchedule("/zip", function(req) -- 2581
	do -- 2582
		local _type_0 = type(req) -- 2582
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2582
		if _tab_0 then -- 2582
			local path -- 2582
			do -- 2582
				local _obj_0 = req.body -- 2582
				local _type_1 = type(_obj_0) -- 2582
				if "table" == _type_1 or "userdata" == _type_1 then -- 2582
					path = _obj_0.path -- 2582
				end -- 2582
			end -- 2582
			local zipFile -- 2582
			do -- 2582
				local _obj_0 = req.body -- 2582
				local _type_1 = type(_obj_0) -- 2582
				if "table" == _type_1 or "userdata" == _type_1 then -- 2582
					zipFile = _obj_0.zipFile -- 2582
				end -- 2582
			end -- 2582
			local obfuscated -- 2582
			do -- 2582
				local _obj_0 = req.body -- 2582
				local _type_1 = type(_obj_0) -- 2582
				if "table" == _type_1 or "userdata" == _type_1 then -- 2582
					obfuscated = _obj_0.obfuscated -- 2582
				end -- 2582
			end -- 2582
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2582
				if zipping then -- 2583
					goto failed -- 2583
				end -- 2583
				zipping = true -- 2584
				local _ <close> = setmetatable({ }, { -- 2585
					__close = function() -- 2585
						zipping = false -- 2585
					end -- 2585
				}) -- 2585
				if not Content:exist(path) then -- 2586
					goto failed -- 2586
				end -- 2586
				Content:mkdir(Path:getPath(zipFile)) -- 2587
				if obfuscated then -- 2588
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2589
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2590
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2591
					Content:remove(scriptPath) -- 2592
					Content:remove(obfuscatedPath) -- 2593
					Content:remove(tempPath) -- 2594
					Content:mkdir(scriptPath) -- 2595
					Content:mkdir(obfuscatedPath) -- 2596
					Content:mkdir(tempPath) -- 2597
					if not Content:copyAsync(path, tempPath) then -- 2598
						goto failed -- 2598
					end -- 2598
					local Entry = require("Script.Dev.Entry") -- 2599
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2600
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2601
						"tl", -- 2601
						"yue", -- 2601
						"lua", -- 2601
						"ts", -- 2601
						"tsx", -- 2601
						"vs", -- 2601
						"bl", -- 2601
						"xml", -- 2601
						"wa", -- 2601
						"mod" -- 2601
					}, true) -- 2601
					for _index_0 = 1, #scriptFiles do -- 2602
						local file = scriptFiles[_index_0] -- 2602
						Content:remove(Path(tempPath, file)) -- 2603
					end -- 2602
					for _index_0 = 1, #luaFiles do -- 2604
						local file = luaFiles[_index_0] -- 2604
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2605
					end -- 2604
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2606
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2607
					end) then -- 2606
						goto failed -- 2606
					end -- 2606
					return { -- 2608
						success = true -- 2608
					} -- 2608
				else -- 2610
					return { -- 2610
						success = Content:zipAsync(path, zipFile, function(file) -- 2610
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2611
						end) -- 2610
					} -- 2610
				end -- 2588
			end -- 2582
		end -- 2582
	end -- 2582
	::failed:: -- 2612
	return { -- 2581
		success = false -- 2581
	} -- 2581
end) -- 2581
HttpServer:postSchedule("/unzip", function(req) -- 2614
	do -- 2615
		local _type_0 = type(req) -- 2615
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2615
		if _tab_0 then -- 2615
			local zipFile -- 2615
			do -- 2615
				local _obj_0 = req.body -- 2615
				local _type_1 = type(_obj_0) -- 2615
				if "table" == _type_1 or "userdata" == _type_1 then -- 2615
					zipFile = _obj_0.zipFile -- 2615
				end -- 2615
			end -- 2615
			local path -- 2615
			do -- 2615
				local _obj_0 = req.body -- 2615
				local _type_1 = type(_obj_0) -- 2615
				if "table" == _type_1 or "userdata" == _type_1 then -- 2615
					path = _obj_0.path -- 2615
				end -- 2615
			end -- 2615
			if zipFile ~= nil and path ~= nil then -- 2615
				return { -- 2616
					success = Content:unzipAsync(zipFile, path, function(file) -- 2616
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2617
					end) -- 2616
				} -- 2616
			end -- 2615
		end -- 2615
	end -- 2615
	return { -- 2614
		success = false -- 2614
	} -- 2614
end) -- 2614
HttpServer:post("/editing-info", function(req) -- 2619
	local Entry = require("Script.Dev.Entry") -- 2620
	local config = Entry.getConfig() -- 2621
	local _type_0 = type(req) -- 2622
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2622
	local _match_0 = false -- 2622
	if _tab_0 then -- 2622
		local editingInfo -- 2622
		do -- 2622
			local _obj_0 = req.body -- 2622
			local _type_1 = type(_obj_0) -- 2622
			if "table" == _type_1 or "userdata" == _type_1 then -- 2622
				editingInfo = _obj_0.editingInfo -- 2622
			end -- 2622
		end -- 2622
		if editingInfo ~= nil then -- 2622
			_match_0 = true -- 2622
			config.editingInfo = editingInfo -- 2623
			return { -- 2624
				success = true -- 2624
			} -- 2624
		end -- 2622
	end -- 2622
	if not _match_0 then -- 2622
		if not (config.editingInfo ~= nil) then -- 2626
			local folder -- 2627
			if App.locale:match('^zh') then -- 2627
				folder = 'zh-Hans' -- 2627
			else -- 2627
				folder = 'en' -- 2627
			end -- 2627
			config.editingInfo = json.encode({ -- 2629
				index = 0, -- 2629
				files = { -- 2631
					{ -- 2632
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2632
						title = "welcome.md" -- 2633
					} -- 2631
				} -- 2630
			}) -- 2628
		end -- 2626
		return { -- 2637
			success = true, -- 2637
			editingInfo = config.editingInfo -- 2637
		} -- 2637
	end -- 2622
end) -- 2619
HttpServer:post("/command", function(req) -- 2639
	do -- 2640
		local _type_0 = type(req) -- 2640
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2640
		if _tab_0 then -- 2640
			local code -- 2640
			do -- 2640
				local _obj_0 = req.body -- 2640
				local _type_1 = type(_obj_0) -- 2640
				if "table" == _type_1 or "userdata" == _type_1 then -- 2640
					code = _obj_0.code -- 2640
				end -- 2640
			end -- 2640
			local log -- 2640
			do -- 2640
				local _obj_0 = req.body -- 2640
				local _type_1 = type(_obj_0) -- 2640
				if "table" == _type_1 or "userdata" == _type_1 then -- 2640
					log = _obj_0.log -- 2640
				end -- 2640
			end -- 2640
			if code ~= nil and log ~= nil then -- 2640
				emit("AppCommand", code, log) -- 2641
				return { -- 2642
					success = true -- 2642
				} -- 2642
			end -- 2640
		end -- 2640
	end -- 2640
	return { -- 2639
		success = false -- 2639
	} -- 2639
end) -- 2639
HttpServer:post("/log/save", function() -- 2644
	local folder = ".download" -- 2645
	local fullLogFile = "dora_full_logs.txt" -- 2646
	local fullFolder = Path(Content.writablePath, folder) -- 2647
	Content:mkdir(fullFolder) -- 2648
	local logPath = Path(fullFolder, fullLogFile) -- 2649
	if App:saveLog(logPath) then -- 2650
		return { -- 2651
			success = true, -- 2651
			path = Path(folder, fullLogFile) -- 2651
		} -- 2651
	end -- 2650
	return { -- 2644
		success = false -- 2644
	} -- 2644
end) -- 2644
local tailLines -- 2653
tailLines = function(text, count) -- 2653
	local lines = { } -- 2654
	text = text:gsub("\r\n", "\n") -- 2655
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2656
		lines[#lines + 1] = line -- 2657
	end -- 2656
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2658
		table.remove(lines) -- 2659
	end -- 2658
	local start = math.max(1, #lines - count + 1) -- 2660
	local out = { } -- 2661
	for i = start, #lines do -- 2662
		out[#out + 1] = lines[i] -- 2663
	end -- 2662
	return table.concat(out, "\n") -- 2664
end -- 2653
HttpServer:post("/log", function(req) -- 2666
	local count = 100 -- 2667
	if req and req.body and req.body.count ~= nil then -- 2668
		count = req.body.count -- 2669
	end -- 2668
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2670
		return { -- 2671
			success = false, -- 2671
			message = "count must be a positive integer" -- 2671
		} -- 2671
	end -- 2670
	local folder = ".download" -- 2672
	local fullLogFile = "dora_full_logs.txt" -- 2673
	local fullFolder = Path(Content.writablePath, folder) -- 2674
	Content:mkdir(fullFolder) -- 2675
	local logPath = Path(fullFolder, fullLogFile) -- 2676
	if App:saveLog(logPath) then -- 2677
		local text = Content:load(logPath) -- 2678
		if text then -- 2679
			return { -- 2680
				success = true, -- 2680
				log = tailLines(text, count) -- 2680
			} -- 2680
		else -- 2682
			return { -- 2682
				success = false, -- 2682
				message = "failed to read log" -- 2682
			} -- 2682
		end -- 2679
	else -- 2684
		return { -- 2684
			success = false, -- 2684
			message = "failed to save log" -- 2684
		} -- 2684
	end -- 2677
	return { -- 2666
		success = false -- 2666
	} -- 2666
end) -- 2666
HttpServer:post("/yarn/check", function(req) -- 2686
	local yarncompile = require("yarncompile") -- 2687
	do -- 2688
		local _type_0 = type(req) -- 2688
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2688
		if _tab_0 then -- 2688
			local code -- 2688
			do -- 2688
				local _obj_0 = req.body -- 2688
				local _type_1 = type(_obj_0) -- 2688
				if "table" == _type_1 or "userdata" == _type_1 then -- 2688
					code = _obj_0.code -- 2688
				end -- 2688
			end -- 2688
			if code ~= nil then -- 2688
				local jsonObject = json.decode(code) -- 2689
				if jsonObject then -- 2689
					local errors = { } -- 2690
					local _list_0 = jsonObject.nodes -- 2691
					for _index_0 = 1, #_list_0 do -- 2691
						local node = _list_0[_index_0] -- 2691
						local title, body = node.title, node.body -- 2692
						local luaCode, err = yarncompile(body) -- 2693
						if not luaCode then -- 2693
							errors[#errors + 1] = title .. ":" .. err -- 2694
						end -- 2693
					end -- 2691
					return { -- 2695
						success = true, -- 2695
						syntaxError = table.concat(errors, "\n\n") -- 2695
					} -- 2695
				end -- 2689
			end -- 2688
		end -- 2688
	end -- 2688
	return { -- 2686
		success = false -- 2686
	} -- 2686
end) -- 2686
HttpServer:post("/yarn/check-file", function(req) -- 2697
	local yarncompile = require("yarncompile") -- 2698
	do -- 2699
		local _type_0 = type(req) -- 2699
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2699
		if _tab_0 then -- 2699
			local code -- 2699
			do -- 2699
				local _obj_0 = req.body -- 2699
				local _type_1 = type(_obj_0) -- 2699
				if "table" == _type_1 or "userdata" == _type_1 then -- 2699
					code = _obj_0.code -- 2699
				end -- 2699
			end -- 2699
			if code ~= nil then -- 2699
				local res, _, err = yarncompile(code, true) -- 2700
				if not res then -- 2700
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2701
					return { -- 2702
						success = false, -- 2702
						message = message, -- 2702
						line = line, -- 2702
						column = column, -- 2702
						node = node -- 2702
					} -- 2702
				end -- 2700
			end -- 2699
		end -- 2699
	end -- 2699
	return { -- 2697
		success = true -- 2697
	} -- 2697
end) -- 2697
getWaProjectDirFromFile = function(file) -- 2704
	local current -- 2705
	if Content:isdir(file) then -- 2705
		current = file -- 2705
	else -- 2705
		current = Path:getPath(file) -- 2705
	end -- 2705
	if current == "" then -- 2706
		return nil -- 2706
	end -- 2706
	repeat -- 2707
		local modPath = Path(current, "wa.mod") -- 2708
		if Content:exist(modPath) then -- 2709
			return current, modPath -- 2710
		end -- 2709
		local parent = Path:getPath(current) -- 2711
		if parent == "" or parent == current then -- 2712
			break -- 2712
		end -- 2712
		current = parent -- 2713
	until false -- 2707
	return nil -- 2715
end -- 2704
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2717
	do -- 2718
		local _type_0 = type(req) -- 2718
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2718
		if _tab_0 then -- 2718
			local path -- 2718
			do -- 2718
				local _obj_0 = req.body -- 2718
				local _type_1 = type(_obj_0) -- 2718
				if "table" == _type_1 or "userdata" == _type_1 then -- 2718
					path = _obj_0.path -- 2718
				end -- 2718
			end -- 2718
			if path ~= nil then -- 2718
				local projDir = getWaProjectDirFromFile(path) -- 2719
				if projDir then -- 2719
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2720
					if not Content:exist(sourceDoraPath) then -- 2721
						return { -- 2722
							success = false, -- 2722
							message = "missing dora template" -- 2722
						} -- 2722
					end -- 2721
					local targetVendorPath = Path(projDir, "vendor") -- 2723
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2724
					if not Content:exist(targetVendorPath) then -- 2725
						if not Content:mkdir(targetVendorPath) then -- 2726
							return { -- 2727
								success = false, -- 2727
								message = "failed to create vendor folder" -- 2727
							} -- 2727
						end -- 2726
					elseif not Content:isdir(targetVendorPath) then -- 2728
						return { -- 2729
							success = false, -- 2729
							message = "vendor path is not a folder" -- 2729
						} -- 2729
					end -- 2725
					if Content:exist(targetDoraPath) then -- 2730
						if not Content:remove(targetDoraPath) then -- 2731
							return { -- 2732
								success = false, -- 2732
								message = "failed to remove old dora" -- 2732
							} -- 2732
						end -- 2731
					end -- 2730
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2733
						return { -- 2734
							success = false, -- 2734
							message = "failed to copy dora" -- 2734
						} -- 2734
					end -- 2733
					return { -- 2735
						success = true -- 2735
					} -- 2735
				else -- 2737
					return { -- 2737
						success = false, -- 2737
						message = 'Wa file needs a project' -- 2737
					} -- 2737
				end -- 2719
			end -- 2718
		end -- 2718
	end -- 2718
	return { -- 2717
		success = false, -- 2717
		message = "invalid call" -- 2717
	} -- 2717
end) -- 2717
HttpServer:postSchedule("/wa/build", function(req) -- 2739
	do -- 2740
		local _type_0 = type(req) -- 2740
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2740
		if _tab_0 then -- 2740
			local path -- 2740
			do -- 2740
				local _obj_0 = req.body -- 2740
				local _type_1 = type(_obj_0) -- 2740
				if "table" == _type_1 or "userdata" == _type_1 then -- 2740
					path = _obj_0.path -- 2740
				end -- 2740
			end -- 2740
			if path ~= nil then -- 2740
				local projDir = getWaProjectDirFromFile(path) -- 2741
				if projDir then -- 2741
					local message = Wasm:buildWaAsync(projDir) -- 2742
					if message == "" then -- 2743
						return { -- 2744
							success = true -- 2744
						} -- 2744
					else -- 2746
						return { -- 2746
							success = false, -- 2746
							message = message -- 2746
						} -- 2746
					end -- 2743
				else -- 2748
					return { -- 2748
						success = false, -- 2748
						message = 'Wa file needs a project' -- 2748
					} -- 2748
				end -- 2741
			end -- 2740
		end -- 2740
	end -- 2740
	return { -- 2749
		success = false, -- 2749
		message = 'failed to build' -- 2749
	} -- 2749
end) -- 2739
HttpServer:postSchedule("/wa/format", function(req) -- 2751
	do -- 2752
		local _type_0 = type(req) -- 2752
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2752
		if _tab_0 then -- 2752
			local file -- 2752
			do -- 2752
				local _obj_0 = req.body -- 2752
				local _type_1 = type(_obj_0) -- 2752
				if "table" == _type_1 or "userdata" == _type_1 then -- 2752
					file = _obj_0.file -- 2752
				end -- 2752
			end -- 2752
			if file ~= nil then -- 2752
				local code = Wasm:formatWaAsync(file) -- 2753
				if code == "" then -- 2754
					return { -- 2755
						success = false -- 2755
					} -- 2755
				else -- 2757
					return { -- 2757
						success = true, -- 2757
						code = code -- 2757
					} -- 2757
				end -- 2754
			end -- 2752
		end -- 2752
	end -- 2752
	return { -- 2758
		success = false -- 2758
	} -- 2758
end) -- 2751
HttpServer:postSchedule("/wa/create", function(req) -- 2760
	do -- 2761
		local _type_0 = type(req) -- 2761
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2761
		if _tab_0 then -- 2761
			local path -- 2761
			do -- 2761
				local _obj_0 = req.body -- 2761
				local _type_1 = type(_obj_0) -- 2761
				if "table" == _type_1 or "userdata" == _type_1 then -- 2761
					path = _obj_0.path -- 2761
				end -- 2761
			end -- 2761
			if path ~= nil then -- 2761
				if not Content:exist(Path:getPath(path)) then -- 2762
					return { -- 2763
						success = false, -- 2763
						message = "target path not existed" -- 2763
					} -- 2763
				end -- 2762
				if Content:exist(path) then -- 2764
					return { -- 2765
						success = false, -- 2765
						message = "target project folder existed" -- 2765
					} -- 2765
				end -- 2764
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2766
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2767
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2768
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2769
					return { -- 2772
						success = false, -- 2772
						message = "missing template project" -- 2772
					} -- 2772
				end -- 2769
				if not Content:mkdir(path) then -- 2773
					return { -- 2774
						success = false, -- 2774
						message = "failed to create project folder" -- 2774
					} -- 2774
				end -- 2773
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2775
					Content:remove(path) -- 2776
					return { -- 2777
						success = false, -- 2777
						message = "failed to copy template" -- 2777
					} -- 2777
				end -- 2775
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2778
					Content:remove(path) -- 2779
					return { -- 2780
						success = false, -- 2780
						message = "failed to copy template" -- 2780
					} -- 2780
				end -- 2778
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2781
					Content:remove(path) -- 2782
					return { -- 2783
						success = false, -- 2783
						message = "failed to copy template" -- 2783
					} -- 2783
				end -- 2781
				return { -- 2784
					success = true -- 2784
				} -- 2784
			end -- 2761
		end -- 2761
	end -- 2761
	return { -- 2760
		success = false, -- 2760
		message = "invalid call" -- 2760
	} -- 2760
end) -- 2760
local tsSnapshotGlobs = { -- 2787
	"**/*.ts", -- 2787
	"**/*.tsx", -- 2788
	"**/*.lua", -- 2789
	"!**/.*/**", -- 2790
	"!**/node_modules/**", -- 2791
	"!**/CMakeFiles/**" -- 2792
} -- 2786
local compilerDeclarationRoot -- 2794
compilerDeclarationRoot = function() -- 2794
	local locale -- 2795
	if App.locale:match('^zh') then -- 2795
		locale = 'zh-Hans' -- 2795
	else -- 2795
		locale = 'en' -- 2795
	end -- 2795
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2796
end -- 2794
local compilerDefaultLib -- 2798
compilerDefaultLib = function() -- 2798
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2798
end -- 2798
local _anon_func_12 = function(file) -- 2835
	local _val_0 = Path:getExt(file) -- 2835
	return "ts" == _val_0 or "tsx" == _val_0 -- 2835
end -- 2835
local collectTSVirtualFiles -- 2800
collectTSVirtualFiles = function(sourceRoot) -- 2800
	local files = { } -- 2801
	local seen = { } -- 2802
	local loaded = { } -- 2803
	local sliceStarted = App.runningTime -- 2806
	local addFile -- 2807
	addFile = function(file, moduleName, virtualFile) -- 2807
		if moduleName == nil then -- 2807
			moduleName = nil -- 2807
		end -- 2807
		if virtualFile == nil then -- 2807
			virtualFile = nil -- 2807
		end -- 2807
		local targetFile = virtualFile or file -- 2808
		do -- 2809
			local entry = seen[targetFile] -- 2809
			if entry then -- 2809
				if moduleName and moduleName ~= "" then -- 2810
					entry.moduleName = moduleName -- 2810
				end -- 2810
				return -- 2811
			end -- 2809
		end -- 2809
		if App.runningTime - sliceStarted >= 0.004 then -- 2812
			sleep() -- 2813
			sliceStarted = App.runningTime -- 2814
		end -- 2812
		if loaded[file] == nil then -- 2815
			loaded[file] = Content:load(file) or false -- 2816
		end -- 2815
		local content = loaded[file] -- 2817
		if content then -- 2817
			local entry = { -- 2818
				file = targetFile, -- 2818
				content = content -- 2818
			} -- 2818
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2819
				entry.sourcePath = file -- 2819
			end -- 2819
			if moduleName and moduleName ~= "" then -- 2820
				entry.moduleName = moduleName -- 2820
			end -- 2820
			seen[targetFile] = entry -- 2821
			files[#files + 1] = entry -- 2822
		end -- 2817
	end -- 2807
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2823
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2824
		local builtinPrefix -- 2826
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2826
			builtinPrefix = "Script/" -- 2827
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2828
			builtinPrefix = "" -- 2829
		else -- 2831
			builtinPrefix = nil -- 2831
		end -- 2826
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2832
		for _index_0 = 1, #_list_0 do -- 2832
			local subFile = _list_0[_index_0] -- 2832
			local file = Path(sourceRoot, subFile) -- 2833
			local moduleName = nil -- 2834
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2835
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2836
				if relative then -- 2836
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2837
				end -- 2836
			end -- 2835
			addFile(file, moduleName) -- 2838
		end -- 2832
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2839
		if Content:isdir(libraryRoot) then -- 2840
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2841
			for _index_0 = 1, #_list_1 do -- 2841
				local subFile = _list_1[_index_0] -- 2841
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2842
			end -- 2841
		end -- 2840
	end -- 2823
	local _list_0 = { -- 2843
		"Dev", -- 2843
		"Tools" -- 2843
	} -- 2843
	for _index_0 = 1, #_list_0 do -- 2843
		local namespace = _list_0[_index_0] -- 2843
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2844
		if Content:isdir(builtinRoot) then -- 2845
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2846
			for _index_1 = 1, #_list_1 do -- 2846
				local subFile = _list_1[_index_1] -- 2846
				local file = Path(builtinRoot, subFile) -- 2847
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2848
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2849
			end -- 2846
		end -- 2845
	end -- 2843
	local declarationRoot = compilerDeclarationRoot() -- 2850
	local _list_1 = Content:getFiles(declarationRoot) -- 2851
	for _index_0 = 1, #_list_1 do -- 2851
		local file = _list_1[_index_0] -- 2851
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2852
			local fullPath = Path(declarationRoot, file) -- 2853
			local moduleName = Path:getName(Path:getName(file)) -- 2854
			addFile(fullPath, moduleName) -- 2855
		end -- 2852
	end -- 2851
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2856
	local lualibBundleTarget -- 2857
	if sourceRoot then -- 2857
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2857
	else -- 2857
		lualibBundleTarget = "lualib_bundle.lua" -- 2857
	end -- 2857
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2858
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2859
	local _list_2 = Content:getFiles(lualibRoot) -- 2860
	for _index_0 = 1, #_list_2 do -- 2860
		local file = _list_2[_index_0] -- 2860
		if Path:getExt(file) == "lua" then -- 2861
			local virtualFile -- 2862
			if sourceRoot then -- 2862
				virtualFile = Path(sourceRoot, "lualib", file) -- 2862
			else -- 2862
				virtualFile = Path("lualib", file) -- 2862
			end -- 2862
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2863
		end -- 2861
	end -- 2860
	return files -- 2864
end -- 2800
local supportsCompilerWebView -- 2866
supportsCompilerWebView = function() -- 2866
	local _val_0 = App.platform -- 2866
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2866
end -- 2866
local projectCompilerScriptRoot -- 2867
projectCompilerScriptRoot = function(sourceRoot) -- 2867
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2868
		return nil -- 2868
	end -- 2868
	return GetProjectScriptRoot(sourceRoot) -- 2869
end -- 2867
local _anon_func_13 = function(file) -- 2873
	local _val_0 = Path:getExt(file) -- 2873
	return "ts" == _val_0 or "tsx" == _val_0 -- 2873
end -- 2873
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2871
	do -- 2872
		local _type_0 = type(req) -- 2872
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2872
		if _tab_0 then -- 2872
			local file -- 2872
			do -- 2872
				local _obj_0 = req.body -- 2872
				local _type_1 = type(_obj_0) -- 2872
				if "table" == _type_1 or "userdata" == _type_1 then -- 2872
					file = _obj_0.file -- 2872
				end -- 2872
			end -- 2872
			if file ~= nil then -- 2872
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2873
					return invalidArguments -- 2873
				end -- 2873
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2874
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2875
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2876
					return invalidArguments -- 2876
				end -- 2876
				return { -- 2878
					success = true, -- 2878
					projectRoot = snapshotRoot, -- 2879
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2880
					files = collectTSVirtualFiles(snapshotRoot), -- 2881
					assetPath = Content.assetPath, -- 2882
					defaultLibFileName = compilerDefaultLib() -- 2883
				} -- 2877
			end -- 2872
		end -- 2872
	end -- 2872
	return invalidArguments -- 2871
end) -- 2871
local webIDECompilerReady = false -- 2885
local webIDEConnectionGeneration = 0 -- 2886
local tsProbeId = 0 -- 2887
local probeWebIDECompiler -- 2889
probeWebIDECompiler = function(isCancelled) -- 2889
	if HttpServer.wsConnectionCount == 0 then -- 2890
		return false -- 2890
	end -- 2890
	tsProbeId = tsProbeId + 1 -- 2891
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2892
	local generation = webIDEConnectionGeneration -- 2893
	local done, ready = false, false -- 2894
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2895
	local listener = Node() -- 2896
	listener:gslot("AppWS", function(event) -- 2897
		if event.type == "Receive" then -- 2898
			local res = json.decode(event.msg) -- 2899
			if res then -- 2899
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2900
					responses = responses + 1 -- 2901
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2902
					done = ready or responses >= expectedResponses -- 2903
				end -- 2900
			end -- 2899
		end -- 2898
	end) -- 2897
	emit("AppWS", "Send", json.encode({ -- 2904
		name = "TranspileTSProbe", -- 2904
		id = requestId -- 2904
	})) -- 2904
	local deadline = App.runningTime + 5 -- 2905
	wait(function() -- 2906
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2906
	end) -- 2906
	listener:removeFromParent() -- 2907
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2908
	if generation == webIDEConnectionGeneration then -- 2909
		webIDECompilerReady = ready -- 2909
	end -- 2909
	return ready -- 2910
end -- 2889
local compilerConnectionListener = Node() -- 2912
compilerConnectionListener:addTo(Director.systemUI) -- 2914
local _anon_func_14 = function(event) -- 2916
	local _val_0 = event.type -- 2916
	return "Open" == _val_0 or "Close" == _val_0 -- 2916
end -- 2916
compilerConnectionListener:gslot("AppWS", function(event) -- 2915
	if _anon_func_14(event) then -- 2916
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2917
		webIDECompilerReady = false -- 2918
		if HttpServer.wsConnectionCount > 0 then -- 2919
			return thread(function() -- 2920
				return probeWebIDECompiler() -- 2920
			end) -- 2920
		end -- 2919
	end -- 2916
end) -- 2915
local _anon_func_15 = function(res) -- 2988
	if res.success then -- 2988
		return "tool" -- 2988
	else -- 2988
		return res.failureKind -- 2988
	end -- 2988
end -- 2988
local transpileTSFileWithWebIDE -- 2922
do -- 2922
	local tsBuildRequestId = 0 -- 2923
	local webIDECompilerJobs = { } -- 2924
	local snapshotIds = setmetatable({ }, { -- 2925
		__mode = "k" -- 2925
	}) -- 2925
	local previousSnapshot = nil -- 2926
	local packFiles -- 2927
	packFiles = function(files, base) -- 2927
		local contents, contentIds, entries = { }, { }, { } -- 2928
		for _index_0 = 1, #files do -- 2929
			local entry = files[_index_0] -- 2929
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2930
			if base and base[file] == content then -- 2931
				entries[#entries + 1] = { -- 2932
					file = file, -- 2932
					moduleName = moduleName, -- 2932
					sourcePath = sourcePath, -- 2932
					unchanged = true -- 2932
				} -- 2932
				goto _continue_0 -- 2933
			end -- 2931
			local index = contentIds[content] -- 2934
			if not index then -- 2935
				index = #contents + 1 -- 2936
				contents[index] = content -- 2937
				contentIds[content] = index -- 2938
			end -- 2935
			entries[#entries + 1] = { -- 2939
				file = file, -- 2939
				moduleName = moduleName, -- 2939
				sourcePath = sourcePath, -- 2939
				index = index -- 2939
			} -- 2939
			::_continue_0:: -- 2930
		end -- 2929
		return { -- 2940
			contents = contents, -- 2940
			entries = entries -- 2940
		} -- 2940
	end -- 2927
	HttpServer:post("/ts/compiler-job", function(req) -- 2942
		do -- 2943
			local _type_0 = type(req) -- 2943
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2943
			if _tab_0 then -- 2943
				local id -- 2943
				do -- 2943
					local _obj_0 = req.body -- 2943
					local _type_1 = type(_obj_0) -- 2943
					if "table" == _type_1 or "userdata" == _type_1 then -- 2943
						id = _obj_0.id -- 2943
					end -- 2943
				end -- 2943
				if id ~= nil then -- 2943
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2944
					if job then -- 2944
						if not (req.body.packed == true) then -- 2945
							return job -- 2945
						end -- 2945
						local response = { } -- 2946
						for key, value in pairs(job) do -- 2947
							if not (key == "files") then -- 2948
								response[key] = value -- 2948
							end -- 2948
						end -- 2947
						local base = nil -- 2949
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2950
							base = previousSnapshot -- 2951
						end -- 2950
						response.packedFiles = packFiles(job.files, base and base.files) -- 2952
						response.packedFiles.baseId = base and base.id -- 2953
						local byPath = { } -- 2954
						local _list_0 = job.files -- 2955
						for _index_0 = 1, #_list_0 do -- 2955
							local entry = _list_0[_index_0] -- 2955
							byPath[entry.file] = entry.content -- 2956
						end -- 2955
						previousSnapshot = { -- 2957
							id = snapshotIds[job.files], -- 2957
							root = job.projectRoot, -- 2957
							files = byPath -- 2957
						} -- 2957
						return response -- 2958
					end -- 2944
				end -- 2943
			end -- 2943
		end -- 2943
		return { -- 2942
			success = false, -- 2942
			message = "TypeScript compiler job expired" -- 2942
		} -- 2942
	end) -- 2942
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2959
		if not probeWebIDECompiler(isCancelled) then -- 2960
			if isCancelled and isCancelled() then -- 2961
				return { -- 2962
					success = false, -- 2962
					file = file, -- 2962
					message = "build canceled", -- 2962
					interrupted = true -- 2962
				} -- 2962
			end -- 2961
			return { -- 2963
				success = false, -- 2963
				file = file, -- 2963
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2963
				failureKind = "tool" -- 2963
			} -- 2963
		end -- 2960
		tsBuildRequestId = tsBuildRequestId + 1 -- 2964
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2965
		snapshotIds[files] = snapshotIds[files] or requestId -- 2966
		local done = false -- 2967
		local result = nil -- 2968
		local phase = "receiving the source snapshot" -- 2969
		local deadline = App.runningTime + 90 -- 2970
		webIDECompilerJobs[requestId] = { -- 2971
			success = true, -- 2971
			file = file, -- 2971
			content = content, -- 2971
			projectRoot = sourceRoot, -- 2971
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2971
			files = files, -- 2971
			assetPath = Content.assetPath, -- 2971
			defaultLibFileName = compilerDefaultLib() -- 2971
		} -- 2971
		local _ <close> = setmetatable({ }, { -- 2972
			__close = function() -- 2972
				webIDECompilerJobs[requestId] = nil -- 2972
			end -- 2972
		}) -- 2972
		local listener = Node() -- 2973
		listener:gslot("AppWS", function(event) -- 2974
			if event.type == "Receive" then -- 2975
				local res = json.decode(event.msg) -- 2976
				if res then -- 2976
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2977
						phase = "compiling TypeScript" -- 2978
						deadline = App.runningTime + 30 -- 2979
					end -- 2977
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2980
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2981
							local luaFile = Path:replaceExt(file, "lua") -- 2982
							if Content:save(luaFile, res.luaCode) then -- 2983
								result = { -- 2984
									success = true, -- 2984
									file = file -- 2984
								} -- 2984
							else -- 2986
								result = { -- 2986
									success = false, -- 2986
									file = file, -- 2986
									message = "failed to save " .. tostring(luaFile) -- 2986
								} -- 2986
							end -- 2983
						else -- 2988
							result = { -- 2988
								success = false, -- 2988
								file = file, -- 2988
								message = res.message or "Compiler returned no Lua output", -- 2988
								failureKind = _anon_func_15(res) -- 2988
							} -- 2988
						end -- 2981
						done = true -- 2989
					end -- 2980
				end -- 2976
			end -- 2975
		end) -- 2974
		emit("AppWS", "Send", json.encode({ -- 2990
			name = "TranspileTS", -- 2990
			id = requestId, -- 2990
			snapshotViaHttp = true, -- 2990
			snapshotId = snapshotIds[files], -- 2990
			file = file -- 2990
		})) -- 2990
		wait(function() -- 2991
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2991
		end) -- 2991
		listener:removeFromParent() -- 2992
		if not done then -- 2993
			webIDECompilerReady = false -- 2994
			if isCancelled and isCancelled() then -- 2995
				return { -- 2996
					success = false, -- 2996
					file = file, -- 2996
					message = "build canceled", -- 2996
					interrupted = true -- 2996
				} -- 2996
			end -- 2995
			local message -- 2997
			if HttpServer.wsConnectionCount == 0 then -- 2997
				message = "Web IDE disconnected during TypeScript build" -- 2998
			else -- 3000
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3000
			end -- 2997
			return { -- 3001
				success = false, -- 3001
				file = file, -- 3001
				message = message, -- 3001
				failureKind = "tool" -- 3001
			} -- 3001
		end -- 2993
		return result -- 3002
	end -- 2959
end -- 2922
local compilerReadyTimeout <const> = 15 -- 3004
local compilerBuildTimeout <const> = 30 -- 3005
local compilerIdleCloseSeconds <const> = 8 -- 3006
local compilerReady = false -- 3007
local compilerRequested = false -- 3008
local compilerFailure = nil -- 3009
local compilerUsers = 0 -- 3010
local compilerCloseGeneration = 0 -- 3011
local compilerJobId = 0 -- 3012
local compilerJobs = { } -- 3013
local compilerResults = { } -- 3014
local compilerInFlight = { } -- 3015
HttpServer:post("/compiler/ready", function() -- 3017
	if not compilerRequested then -- 3018
		return { -- 3018
			success = false -- 3018
		} -- 3018
	end -- 3018
	compilerReady = true -- 3019
	return { -- 3020
		success = true -- 3020
	} -- 3020
end) -- 3017
HttpServer:post("/compiler/failure", function(req) -- 3022
	if not compilerRequested then -- 3023
		return { -- 3023
			success = false -- 3023
		} -- 3023
	end -- 3023
	do -- 3024
		local _type_0 = type(req) -- 3024
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3024
		if _tab_0 then -- 3024
			local message -- 3024
			do -- 3024
				local _obj_0 = req.body -- 3024
				local _type_1 = type(_obj_0) -- 3024
				if "table" == _type_1 or "userdata" == _type_1 then -- 3024
					message = _obj_0.message -- 3024
				end -- 3024
			end -- 3024
			if message ~= nil then -- 3024
				if type(message) == "string" then -- 3025
					compilerFailure = message -- 3026
					compilerReady = false -- 3027
					return { -- 3028
						success = true -- 3028
					} -- 3028
				end -- 3025
			end -- 3024
		end -- 3024
	end -- 3024
	return { -- 3022
		success = false -- 3022
	} -- 3022
end) -- 3022
HttpServer:postSchedule("/compiler/poll", function() -- 3030
	if not compilerRequested then -- 3031
		return { -- 3031
			success = false -- 3031
		} -- 3031
	end -- 3031
	compilerReady = true -- 3032
	local deadline = App.runningTime + 5 -- 3033
	wait(function() -- 3034
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3034
	end) -- 3034
	if not (compilerRequested and not compilerFailure) then -- 3035
		return { -- 3035
			success = false -- 3035
		} -- 3035
	end -- 3035
	local job = table.remove(compilerJobs, 1) -- 3036
	if job then -- 3037
		compilerInFlight[job.id] = true -- 3038
	end -- 3037
	return { -- 3039
		success = true, -- 3039
		job = job -- 3039
	} -- 3039
end) -- 3030
HttpServer:post("/compiler/result", function(req) -- 3041
	do -- 3042
		local _type_0 = type(req) -- 3042
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3042
		if _tab_0 then -- 3042
			local body = req.body -- 3042
			if body ~= nil then -- 3042
				local id = body.id -- 3043
				if not (id and compilerInFlight[id]) then -- 3044
					return { -- 3044
						success = false, -- 3044
						message = "invalid compiler job" -- 3044
					} -- 3044
				end -- 3044
				compilerInFlight[id] = nil -- 3045
				compilerResults[id] = body -- 3046
				return { -- 3047
					success = true -- 3047
				} -- 3047
			end -- 3042
		end -- 3042
	end -- 3042
	return { -- 3041
		success = false -- 3041
	} -- 3041
end) -- 3041
local acquireCompiler -- 3049
acquireCompiler = function() -- 3049
	compilerUsers = compilerUsers + 1 -- 3050
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3051
	if not compilerRequested then -- 3052
		compilerRequested = true -- 3053
		compilerReady = false -- 3054
		compilerFailure = nil -- 3055
		return emit("AppWebView", "/compiler.html", true) -- 3056
	end -- 3052
end -- 3049
local releaseCompiler -- 3058
releaseCompiler = function() -- 3058
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3059
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3060
	if not (compilerUsers == 0) then -- 3061
		return -- 3061
	end -- 3061
	local closeGeneration = compilerCloseGeneration -- 3062
	return thread(function() -- 3063
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3064
		wait(function() -- 3065
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3066
		end) -- 3065
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3071
			compilerRequested = false -- 3072
			compilerReady = false -- 3073
			return emit("AppWebView", "/compiler.html", false) -- 3074
		end -- 3071
	end) -- 3063
end -- 3058
local removeCompilerJob -- 3076
removeCompilerJob = function(id) -- 3076
	for index = #compilerJobs, 1, -1 do -- 3077
		if compilerJobs[index].id == id then -- 3078
			table.remove(compilerJobs, index) -- 3079
		end -- 3078
	end -- 3077
	compilerInFlight[id] = nil -- 3080
	compilerResults[id] = nil -- 3081
end -- 3076
local transpileTSFileWithCompiler -- 3083
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3083
	acquireCompiler() -- 3084
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3085
	wait(function() -- 3086
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3086
	end) -- 3086
	if not compilerReady then -- 3087
		releaseCompiler() -- 3088
		if isCancelled and isCancelled() then -- 3089
			return { -- 3090
				success = false, -- 3090
				file = file, -- 3090
				message = "build canceled", -- 3090
				interrupted = true -- 3090
			} -- 3090
		end -- 3089
		return { -- 3091
			success = false, -- 3091
			file = file, -- 3091
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3091
			failureKind = "tool" -- 3091
		} -- 3091
	end -- 3087
	compilerJobId = compilerJobId + 1 -- 3092
	local jobId = compilerJobId -- 3093
	compilerJobs[#compilerJobs + 1] = { -- 3095
		id = jobId, -- 3095
		file = file, -- 3096
		content = content, -- 3097
		projectRoot = sourceRoot, -- 3098
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3099
		files = files, -- 3100
		assetPath = Content.assetPath, -- 3101
		defaultLibFileName = compilerDefaultLib() -- 3102
	} -- 3094
	local deadline = App.runningTime + compilerBuildTimeout -- 3103
	wait(function() -- 3104
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3104
	end) -- 3104
	local response = compilerResults[jobId] -- 3105
	removeCompilerJob(jobId) -- 3106
	releaseCompiler() -- 3107
	if not response then -- 3108
		if isCancelled and isCancelled() then -- 3109
			return { -- 3110
				success = false, -- 3110
				file = file, -- 3110
				message = "build canceled", -- 3110
				interrupted = true -- 3110
			} -- 3110
		end -- 3109
		return { -- 3111
			success = false, -- 3111
			file = file, -- 3111
			message = compilerFailure or "TypeScript transpile timed out", -- 3111
			failureKind = "tool" -- 3111
		} -- 3111
	end -- 3108
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3112
		local luaFile = Path:replaceExt(file, "lua") -- 3113
		if Content:save(luaFile, response.luaCode) then -- 3114
			return { -- 3115
				success = true, -- 3115
				file = file -- 3115
			} -- 3115
		end -- 3114
		return { -- 3116
			success = false, -- 3116
			file = file, -- 3116
			message = "failed to save " .. tostring(luaFile) -- 3116
		} -- 3116
	end -- 3112
	return { -- 3117
		success = false, -- 3117
		file = file, -- 3117
		message = response.message or "TypeScript transpile failed" -- 3117
	} -- 3117
end -- 3083
local compilerFailureListener = Node() -- 3119
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3120
	compilerFailure = message -- 3121
	compilerReady = false -- 3122
end) -- 3120
local transpileTSFile -- 3124
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3124
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3125
	files = files or collectTSVirtualFiles(sourceRoot) -- 3126
	if HttpServer.wsConnectionCount > 0 then -- 3127
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3128
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3129
			return result -- 3129
		end -- 3129
		webIDECompilerReady = false -- 3130
	end -- 3127
	if supportsCompilerWebView() then -- 3131
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3132
	end -- 3131
	return { -- 3133
		success = false, -- 3133
		file = file, -- 3133
		message = "Web IDE compiler not connected", -- 3133
		failureKind = "tool" -- 3133
	} -- 3133
end -- 3124
local buildTypeScriptFiles -- 3135
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3135
	local messages = { } -- 3136
	local recordResult -- 3137
	recordResult = function(result) -- 3137
		messages[#messages + 1] = result -- 3138
		if onResult then -- 3139
			return onResult(result) -- 3139
		end -- 3139
	end -- 3137
	local fileData = { } -- 3140
	for _index_0 = 1, #files do -- 3141
		local file = files[_index_0] -- 3141
		if "d" == Path:getExt(Path:getName(file)) then -- 3142
			goto _continue_0 -- 3142
		end -- 3142
		local content = Content:load(file) -- 3143
		if content then -- 3143
			if content:match("^%s*<%?xml") then -- 3144
				goto _continue_0 -- 3144
			end -- 3144
			fileData[file] = content -- 3145
			emit("AppWS", "Send", json.encode({ -- 3146
				name = "UpdateFile", -- 3146
				file = file, -- 3146
				exists = true, -- 3146
				content = content, -- 3146
				projectRoot = sourceRoot -- 3146
			})) -- 3146
		else -- 3148
			recordResult({ -- 3148
				success = false, -- 3148
				file = file, -- 3148
				message = "failed to read file" -- 3148
			}) -- 3148
		end -- 3143
		::_continue_0:: -- 3142
	end -- 3141
	if next(fileData) then -- 3149
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3150
		for file, content in pairs(fileData) do -- 3151
			if isCancelled and isCancelled() then -- 3152
				break -- 3152
			end -- 3152
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3153
		end -- 3151
	end -- 3149
	return messages -- 3154
end -- 3135
local _anon_func_16 = function(message, title) -- 3163
	if message then -- 3163
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3163
	else -- 3163
		return "Failed to build " .. tostring(title) -- 3163
	end -- 3163
end -- 3163
local logTypeScriptBuildResult -- 3156
logTypeScriptBuildResult = function(result) -- 3156
	local file = result.file -- 3157
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3158
	if result.success then -- 3159
		return Log("Info", "Built " .. tostring(title)) -- 3160
	else -- 3162
		local message = result.message -- 3162
		return Log("Error", _anon_func_16(message, title)) -- 3163
	end -- 3159
end -- 3156
local buildTypeScriptBatchWithLog -- 3165
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3165
	if #files == 0 then -- 3166
		return { } -- 3166
	end -- 3166
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3167
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3168
end -- 3165
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3182
	if isDir then -- 3182
		return path -- 3182
	else -- 3182
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3182
	end -- 3182
end -- 3182
local _anon_func_18 = function(path) -- 3185
	local _val_0 = Path:getExt(path) -- 3185
	return "ts" == _val_0 or "tsx" == _val_0 -- 3185
end -- 3185
local _anon_func_19 = function(file) -- 3190
	local _val_0 = Path:getExt(file) -- 3190
	return "ts" == _val_0 or "tsx" == _val_0 -- 3190
end -- 3190
local _anon_func_20 = function(file) -- 3196
	local _val_0 = Path:getExt(file) -- 3196
	return "ts" == _val_0 or "tsx" == _val_0 -- 3196
end -- 3196
HttpServer:postSchedule("/ts/build", function(req) -- 3170
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3171
	local buildSucceeded = false -- 3172
	local _ <close> = setmetatable({ }, { -- 3173
		__close = function() -- 3173
			return finishUpdate(buildSucceeded) -- 3173
		end -- 3173
	}) -- 3173
	do -- 3174
		local _type_0 = type(req) -- 3174
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3174
		if _tab_0 then -- 3174
			local path -- 3174
			do -- 3174
				local _obj_0 = req.body -- 3174
				local _type_1 = type(_obj_0) -- 3174
				if "table" == _type_1 or "userdata" == _type_1 then -- 3174
					path = _obj_0.path -- 3174
				end -- 3174
			end -- 3174
			if path ~= nil then -- 3174
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3175
					return { -- 3176
						success = false, -- 3176
						message = "Web IDE not connected" -- 3176
					} -- 3176
				end -- 3175
				local projectRoot = req.body.projectRoot -- 3177
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3178
				if not Content:exist(path) then -- 3179
					return { -- 3180
						success = false, -- 3180
						message = "path not existed" -- 3180
					} -- 3180
				end -- 3179
				local isDir = Content:isdir(path) -- 3181
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3182
				local messages = { } -- 3183
				if not isDir then -- 3184
					if not (_anon_func_18(path)) then -- 3185
						return { -- 3185
							success = false, -- 3185
							message = "expecting a TypeScript file" -- 3185
						} -- 3185
					end -- 3185
					messages = buildTypeScriptFiles({ -- 3186
						path -- 3186
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3186
				else -- 3187
					local selected = req.body.files -- 3187
					if selected then -- 3187
						if not (type(selected) == "table") then -- 3188
							return { -- 3188
								success = false, -- 3188
								message = "invalid TypeScript targets" -- 3188
							} -- 3188
						end -- 3188
						for _index_0 = 1, #selected do -- 3189
							local file = selected[_index_0] -- 3189
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3190
								return { -- 3191
									success = false, -- 3191
									message = "TypeScript target must be inside the build directory" -- 3191
								} -- 3191
							end -- 3190
						end -- 3189
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3192
					else -- 3194
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3194
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3195
							"!**/.*/**" -- 3195
						}) -- 3195
						for _index_0 = 1, #_list_0 do -- 3195
							local unit = _list_0[_index_0] -- 3195
							local files -- 3196
							do -- 3196
								local _accum_0 = { } -- 3196
								local _len_0 = 1 -- 3196
								local _list_1 = unit.files -- 3196
								for _index_1 = 1, #_list_1 do -- 3196
									local file = _list_1[_index_1] -- 3196
									if _anon_func_20(file) then -- 3196
										_accum_0[_len_0] = file -- 3196
										_len_0 = _len_0 + 1 -- 3196
									end -- 3196
								end -- 3196
								files = _accum_0 -- 3196
							end -- 3196
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3197
							for _index_1 = 1, #_list_1 do -- 3197
								local result = _list_1[_index_1] -- 3197
								messages[#messages + 1] = result -- 3198
							end -- 3197
						end -- 3195
					end -- 3187
				end -- 3184
				local success = true -- 3199
				for _index_0 = 1, #messages do -- 3200
					local item = messages[_index_0] -- 3200
					if not item.success then -- 3201
						success = false -- 3202
					end -- 3201
				end -- 3200
				local message = nil -- 3203
				if not success then -- 3204
					message = "TypeScript compilation failed" -- 3204
				end -- 3204
				buildSucceeded = success -- 3205
				return { -- 3206
					success = success, -- 3206
					messages = messages, -- 3206
					message = message -- 3206
				} -- 3206
			end -- 3174
		end -- 3174
	end -- 3174
	return { -- 3170
		success = false -- 3170
	} -- 3170
end) -- 3170
HttpServer:post("/download", function(req) -- 3208
	do -- 3209
		local _type_0 = type(req) -- 3209
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3209
		if _tab_0 then -- 3209
			local url -- 3209
			do -- 3209
				local _obj_0 = req.body -- 3209
				local _type_1 = type(_obj_0) -- 3209
				if "table" == _type_1 or "userdata" == _type_1 then -- 3209
					url = _obj_0.url -- 3209
				end -- 3209
			end -- 3209
			local target -- 3209
			do -- 3209
				local _obj_0 = req.body -- 3209
				local _type_1 = type(_obj_0) -- 3209
				if "table" == _type_1 or "userdata" == _type_1 then -- 3209
					target = _obj_0.target -- 3209
				end -- 3209
			end -- 3209
			if url ~= nil and target ~= nil then -- 3209
				local Entry = require("Script.Dev.Entry") -- 3210
				Entry.downloadFile(url, target) -- 3211
				return { -- 3212
					success = true -- 3212
				} -- 3212
			end -- 3209
		end -- 3209
	end -- 3209
	return { -- 3208
		success = false -- 3208
	} -- 3208
end) -- 3208
local isDesktopPlatform -- 3214
isDesktopPlatform = function() -- 3214
	local _val_0 = App.platform -- 3215
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3215
end -- 3214
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3217
local nativeIDEListener = Node() -- 3218
nativeIDEListener:addTo(Director.systemUI) -- 3219
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3220
	nativeIDEState, nativeIDEMessage = state, message -- 3221
end) -- 3220
local _anon_func_21 = function() -- 3224
	local _val_0 = App.platform -- 3224
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3224
end -- 3224
HttpServer:post("/ide", function(req) -- 3223
	if not (_anon_func_21()) then -- 3224
		return { -- 3224
			success = false, -- 3224
			message = "Native IDE is unavailable" -- 3224
		} -- 3224
	end -- 3224
	if not App.webIDEEnabled then -- 3225
		return { -- 3225
			success = false, -- 3225
			message = "Embedded Web IDE is disabled" -- 3225
		} -- 3225
	end -- 3225
	do -- 3226
		local _type_0 = type(req) -- 3226
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3226
		if _tab_0 then -- 3226
			local action -- 3226
			do -- 3226
				local _obj_0 = req.body -- 3226
				local _type_1 = type(_obj_0) -- 3226
				if "table" == _type_1 or "userdata" == _type_1 then -- 3226
					action = _obj_0.action -- 3226
				end -- 3226
			end -- 3226
			if action ~= nil then -- 3226
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3227
					emit("AppWebView", "/ide/" .. action, true) -- 3228
					return { -- 3229
						success = true -- 3229
					} -- 3229
				end -- 3227
			end -- 3226
		end -- 3226
	end -- 3226
	return { -- 3223
		success = false, -- 3223
		message = "invalid IDE action" -- 3223
	} -- 3223
end) -- 3223
local _anon_func_22 = function() -- 3245
	local _val_0 = App.platform -- 3245
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3245
end -- 3245
local getServerStatus -- 3231
getServerStatus = function() -- 3231
	local Entry = require("Script.Dev.Entry") -- 3232
	local running = Entry.getCurrentEntryStatus() -- 3233
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3234
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3235
	return { -- 3237
		success = true, -- 3237
		platform = App.platform, -- 3238
		locale = App.locale, -- 3239
		version = App.version, -- 3240
		url = "http://localhost:8866", -- 3241
		wsConnectionCount = wsConnectionCount, -- 3242
		webIDEConnected = wsConnectionCount > 0, -- 3243
		nativeIDE = { -- 3245
			supported = _anon_func_22(), -- 3245
			enabled = App.webIDEEnabled, -- 3246
			state = nativeIDEState, -- 3247
			message = nativeIDEMessage -- 3248
		}, -- 3244
		typescriptCompiler = { -- 3250
			webIDEReady = webIDECompilerReady, -- 3250
			webIDEGeneration = webIDEConnectionGeneration, -- 3251
			embeddedSupported = supportsCompilerWebView(), -- 3252
			embeddedRequested = compilerRequested, -- 3253
			embeddedReady = compilerReady, -- 3254
			users = compilerUsers, -- 3255
			queuedJobs = #compilerJobs, -- 3256
			failure = compilerFailure -- 3257
		}, -- 3249
		assetPath = Content.assetPath, -- 3258
		writablePath = Content.writablePath, -- 3259
		appPath = Content.appPath, -- 3260
		waTemplateReady = waTemplateReady, -- 3261
		running = running -- 3262
	} -- 3236
end -- 3231
HttpServer:post("/status", function() -- 3265
	return getServerStatus() -- 3266
end) -- 3265
HttpServer:postSchedule("/doctor/fix", function(req) -- 3268
	do -- 3269
		local _type_0 = type(req) -- 3269
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3269
		if _tab_0 then -- 3269
			local openWebIDE -- 3269
			do -- 3269
				local _obj_0 = req.body -- 3269
				local _type_1 = type(_obj_0) -- 3269
				if "table" == _type_1 or "userdata" == _type_1 then -- 3269
					openWebIDE = _obj_0.openWebIDE -- 3269
				end -- 3269
			end -- 3269
			if openWebIDE ~= nil then -- 3269
				if not openWebIDE then -- 3270
					return { -- 3271
						success = false, -- 3271
						message = "nothing to fix" -- 3271
					} -- 3271
				end -- 3270
				local status = getServerStatus() -- 3272
				if status.webIDEConnected then -- 3273
					return { -- 3274
						success = true, -- 3274
						fixed = false, -- 3274
						message = "Web IDE already connected.", -- 3274
						status = status -- 3274
					} -- 3274
				end -- 3273
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3275
				if waitSeconds > 0 then -- 3276
					local deadline = os.time() + waitSeconds -- 3277
					repeat -- 3278
						sleep(0.2) -- 3279
						status = getServerStatus() -- 3280
						if status.webIDEConnected then -- 3281
							return { -- 3282
								success = true, -- 3282
								fixed = false, -- 3282
								reconnected = true, -- 3282
								message = "Web IDE reconnected.", -- 3282
								status = status -- 3282
							} -- 3282
						end -- 3281
					until os.time() >= deadline -- 3278
				end -- 3276
				if not isDesktopPlatform() then -- 3284
					return { -- 3285
						success = false, -- 3285
						message = "opening Web IDE is only supported on desktop platforms", -- 3285
						status = status -- 3285
					} -- 3285
				end -- 3284
				local url = "http://localhost:8866" -- 3286
				App:openURL(url) -- 3287
				status.openedURL = url -- 3288
				return { -- 3289
					success = true, -- 3289
					fixed = true, -- 3289
					message = "Opened Web IDE in the local browser.", -- 3289
					url = url, -- 3289
					status = status -- 3289
				} -- 3289
			end -- 3269
		end -- 3269
	end -- 3269
	return { -- 3268
		success = false, -- 3268
		message = "invalid call" -- 3268
	} -- 3268
end) -- 3268
local status = { } -- 3291
_module_0 = status -- 3292
status.transpileTSFile = transpileTSFile -- 3294
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3295
HttpServer:post("/build/plan", function(req) -- 3297
	do -- 3298
		local _type_0 = type(req) -- 3298
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3298
		if _tab_0 then -- 3298
			local path -- 3298
			do -- 3298
				local _obj_0 = req.body -- 3298
				local _type_1 = type(_obj_0) -- 3298
				if "table" == _type_1 or "userdata" == _type_1 then -- 3298
					path = _obj_0.path -- 3298
				end -- 3298
			end -- 3298
			if path ~= nil then -- 3298
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3299
					return invalidArguments -- 3299
				end -- 3299
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3300
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3301
				do -- 3302
					local _exp_0 = req.body.mode -- 3302
					if "editor" == _exp_0 then -- 3303
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3304
							return invalidArguments -- 3304
						end -- 3304
						return { -- 3305
							success = true, -- 3305
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3305
						} -- 3305
					elseif "cli" == _exp_0 then -- 3306
						return { -- 3307
							success = true, -- 3307
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3307
								"!**/API/**", -- 3307
								"!**/build/**", -- 3307
								"!**/dist/**", -- 3307
								"!**/target/**", -- 3307
								"!**/vendor/**" -- 3307
							}) -- 3307
						} -- 3307
					end -- 3302
				end -- 3302
				return { -- 3308
					success = true, -- 3308
					units = BuildPlan.planDirectoryBuild(path, project) -- 3308
				} -- 3308
			end -- 3298
		end -- 3298
	end -- 3298
	return invalidArguments -- 3297
end) -- 3297
HttpServer:postSchedule("/godot/project", function(req) -- 3311
	do -- 3312
		local _type_0 = type(req) -- 3312
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3312
		if _tab_0 then -- 3312
			local path -- 3312
			do -- 3312
				local _obj_0 = req.body -- 3312
				local _type_1 = type(_obj_0) -- 3312
				if "table" == _type_1 or "userdata" == _type_1 then -- 3312
					path = _obj_0.path -- 3312
				end -- 3312
			end -- 3312
			if path ~= nil then -- 3312
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3313
					return invalidArguments -- 3313
				end -- 3313
				local releaseAgent = AgentHost.acquire() -- 3314
				local _ <close> = setmetatable({ }, { -- 3315
					__close = function() -- 3315
						return releaseAgent() -- 3315
					end -- 3315
				}) -- 3315
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3316
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3317
				if not project then -- 3318
					return { -- 3318
						success = true, -- 3318
						found = false -- 3318
					} -- 3318
				end -- 3318
				if not (req.body.build == true) then -- 3319
					return { -- 3319
						success = true, -- 3319
						found = true, -- 3319
						projectRoot = project -- 3319
					} -- 3319
				end -- 3319
				local result -- 3320
				local promise = GodotBuild.buildGodotProject(project) -- 3321
				local onFulfilled -- 3322
				onFulfilled = function(_, value) -- 3322
					result = value -- 3323
				end -- 3322
				local onRejected -- 3324
				onRejected = function(_, err) -- 3324
					result = { -- 3325
						success = false, -- 3325
						message = tostring(err) -- 3325
					} -- 3325
				end -- 3324
				promise["then"](promise, onFulfilled, onRejected) -- 3326
				wait(function() -- 3327
					return result ~= nil -- 3327
				end) -- 3327
				result.found = true -- 3328
				result.projectRoot = project -- 3329
				return result -- 3330
			end -- 3312
		end -- 3312
	end -- 3312
	return invalidArguments -- 3311
end) -- 3311
status.buildAsync = function(path, projectRoot) -- 3332
	if projectRoot == nil then -- 3332
		projectRoot = nil -- 3332
	end -- 3332
	if not Content:exist(path) then -- 3333
		return { -- 3334
			success = false, -- 3334
			file = path, -- 3334
			message = "file not existed" -- 3334
		} -- 3334
	end -- 3333
	do -- 3335
		local _exp_0 = Path:getExt(path) -- 3335
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3335
			if '' == Path:getExt(Path:getName(path)) then -- 3336
				local content = Content:loadAsync(path) -- 3337
				if content then -- 3337
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3338
					if resultCodes then -- 3339
						return { -- 3340
							success = true, -- 3340
							file = path -- 3340
						} -- 3340
					else -- 3342
						return { -- 3342
							success = false, -- 3342
							file = path, -- 3342
							message = err -- 3342
						} -- 3342
					end -- 3339
				end -- 3337
			end -- 3336
		elseif "lua" == _exp_0 then -- 3343
			local content = Content:loadAsync(path) -- 3344
			if content then -- 3344
				do -- 3345
					local isTIC80 = CheckTIC80Code(content) -- 3345
					if isTIC80 then -- 3345
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3346
					end -- 3345
				end -- 3345
				local success, info -- 3347
				do -- 3347
					local _obj_0 = luaCheck(path, content) -- 3347
					success, info = _obj_0.success, _obj_0.info -- 3347
				end -- 3347
				if success then -- 3348
					return { -- 3349
						success = true, -- 3349
						file = path -- 3349
					} -- 3349
				elseif info and #info > 0 then -- 3350
					local messages = { } -- 3351
					for _index_0 = 1, #info do -- 3352
						local _des_0 = info[_index_0] -- 3352
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3352
						local lineText = "" -- 3353
						if line then -- 3354
							local currentLine = 1 -- 3355
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3356
								if currentLine == line then -- 3357
									lineText = text -- 3358
									break -- 3359
								end -- 3357
								currentLine = currentLine + 1 -- 3360
							end -- 3356
						end -- 3354
						if line then -- 3361
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3362
						else -- 3364
							messages[#messages + 1] = message -- 3364
						end -- 3361
					end -- 3352
					return { -- 3365
						success = false, -- 3365
						file = path, -- 3365
						message = table.concat(messages, "\n") -- 3365
					} -- 3365
				else -- 3367
					return { -- 3367
						success = false, -- 3367
						file = path, -- 3367
						message = "lua check failed" -- 3367
					} -- 3367
				end -- 3348
			end -- 3344
		elseif "yarn" == _exp_0 then -- 3368
			local content = Content:loadAsync(path) -- 3369
			if content then -- 3369
				local res, _, err = yarncompile(content, true) -- 3370
				if res then -- 3370
					return { -- 3371
						success = true, -- 3371
						file = path -- 3371
					} -- 3371
				else -- 3373
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3373
					local lineText = "" -- 3374
					if line then -- 3375
						local currentLine = 1 -- 3376
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3377
							if currentLine == line then -- 3378
								lineText = text -- 3379
								break -- 3380
							end -- 3378
							currentLine = currentLine + 1 -- 3381
						end -- 3377
					end -- 3375
					if node ~= "" then -- 3382
						node = "node: " .. tostring(node) .. ", " -- 3383
					else -- 3384
						node = "" -- 3384
					end -- 3382
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3385
					return { -- 3386
						success = false, -- 3386
						file = path, -- 3386
						message = message -- 3386
					} -- 3386
				end -- 3370
			end -- 3369
		end -- 3335
	end -- 3335
	return { -- 3387
		success = false, -- 3387
		file = path, -- 3387
		message = "invalid file to build" -- 3387
	} -- 3387
end -- 3332
HttpServer:postSchedule("/git/commit-files", function(req) -- 3389
	do -- 3390
		local _type_0 = type(req) -- 3390
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3390
		if _tab_0 then -- 3390
			local body = req.body -- 3390
			if body ~= nil then -- 3390
				local repoPath, commit = body.repoPath, body.commit -- 3391
				if gitInvalidRepoPath(repoPath) then -- 3392
					return { -- 3392
						success = false, -- 3392
						message = "invalid repoPath" -- 3392
					} -- 3392
				end -- 3392
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3393
					return { -- 3393
						success = false, -- 3393
						message = "invalid commit" -- 3393
					} -- 3393
				end -- 3393
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3394
				if not res.success then -- 3395
					return res -- 3395
				end -- 3395
				return { -- 3396
					success = true, -- 3396
					status = res.status, -- 3396
					data = res.status and res.status.data -- 3396
				} -- 3396
			end -- 3390
		end -- 3390
	end -- 3390
	return invalidArguments -- 3389
end) -- 3389
Director.systemScheduler:schedule(once(function() -- 3400
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3401
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3402
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3403
		local storedAsset -- 3406
		storedAsset = function(file) -- 3406
			if Content:exist(file) then -- 3407
				return Content:load(file) -- 3408
			elseif Content:exist(file .. ".gz") then -- 3409
				return Content:load(file .. ".gz") -- 3410
			else -- 3411
				return "" -- 3411
			end -- 3407
		end -- 3406
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3412
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3413
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3414
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3415
		local readyContent = table.concat({ -- 3417
			App.version, -- 3417
			storedAsset(doraWeb), -- 3418
			storedAsset(heavyAssets), -- 3419
			storedAsset(runtimeIndex), -- 3420
			storedAsset(compilerIndex), -- 3421
			storedAsset(manifest) -- 3422
		}, "\n") -- 3416
		local needReload -- 3424
		if Content:exist(doraReady) then -- 3424
			needReload = readyContent ~= Content:load(doraReady) -- 3425
		else -- 3426
			needReload = true -- 3426
		end -- 3424
		if needReload then -- 3427
			Content:remove(Path(Content.appPath, ".www")) -- 3428
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3429
			Content:save(doraReady, readyContent) -- 3433
			print("Dora Dora is ready!") -- 3434
		end -- 3427
	end -- 3403
	if App.platform == "Emscripten" then -- 3435
		status.url = nil -- 3436
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3437
	end -- 3435
	HttpServer:clearStaticCacheControls() -- 3438
	HttpServer:setStaticCacheControl("no-cache") -- 3439
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3440
	if HttpServer:start(8866) then -- 3444
		local localIP = HttpServer.localIP -- 3445
		if localIP == "" then -- 3446
			localIP = "localhost" -- 3446
		end -- 3446
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3447
		return HttpServer:startWS(8868) -- 3448
	else -- 3450
		status.url = nil -- 3450
		return print("8866 Port not available!") -- 3451
	end -- 3444
end)) -- 3400
nativeExportFormats = function(root, cli) -- 3453
	if App.platform == "Web" then -- 3454
		return nil -- 3454
	end -- 3454
	root = Path(root, "") -- 3455
	local relative = relativeToRoot(root, Content.writablePath) -- 3456
	if relative == "" then -- 3457
		return nil -- 3458
	end -- 3457
	if relative then -- 3459
		for part in relative:gmatch("[^/\\]+") do -- 3461
			if part:sub(1, 1) == "." then -- 3462
				return nil -- 3462
			end -- 3462
		end -- 3461
	elseif not cli then -- 3463
		return nil -- 3464
	end -- 3459
	return { -- 3465
		"windows", -- 3465
		"android" -- 3465
	} -- 3465
end -- 3453
nativeExportInfo = function(projectRoot) -- 3467
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3468
	local formats -- 3469
	if project and project.kind == "dora" then -- 3469
		formats = nativeExportFormats(projectRoot) -- 3469
	end -- 3469
	local legacy -- 3470
	if formats then -- 3470
		local _exp_0 = App.platform -- 3471
		if "Windows" == _exp_0 then -- 3472
			legacy = "windows" -- 3472
		elseif "Android" == _exp_0 then -- 3473
			legacy = "android" -- 3473
		end -- 3471
	end -- 3470
	return { -- 3474
		success = true, -- 3474
		found = true, -- 3474
		projectRoot = projectRoot, -- 3474
		title = Path:getFilename(projectRoot), -- 3474
		nativeExports = formats, -- 3474
		nativeExport = legacy, -- 3474
		androidExportOnDevice = App.platform == "Android" -- 3474
	} -- 3474
end -- 3467
local nativeExporting = false -- 3477
local exportTemplateJobs = { } -- 3478
local _anon_func_23 = function(format, formats) -- 3485
	for _index_0 = 1, #formats do -- 3485
		if formats[_index_0] == format then -- 3485
			return true -- 3485
		end -- 3485
	end -- 3485
	return false -- 3485
end -- 3485
local _anon_func_24 = function() -- 3487
	local _val_0 = App.platform -- 3487
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3487
end -- 3487
local exportGame -- 3480
exportGame = function(req, signing, job) -- 3480
	do -- 3481
		local _type_0 = type(req) -- 3481
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3481
		if _tab_0 then -- 3481
			local path -- 3481
			do -- 3481
				local _obj_0 = req.body -- 3481
				local _type_1 = type(_obj_0) -- 3481
				if "table" == _type_1 or "userdata" == _type_1 then -- 3481
					path = _obj_0.path -- 3481
				end -- 3481
			end -- 3481
			local format -- 3481
			do -- 3481
				local _obj_0 = req.body -- 3481
				local _type_1 = type(_obj_0) -- 3481
				if "table" == _type_1 or "userdata" == _type_1 then -- 3481
					format = _obj_0.format -- 3481
				end -- 3481
			end -- 3481
			if path ~= nil and format ~= nil then -- 3481
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3482
					return invalidArguments -- 3482
				end -- 3482
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3483
				local web -- 3484
				web = ("html" == format or "http" == format) -- 3484
				if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3485
					return invalidArguments -- 3485
				end -- 3485
				if signing then -- 3486
					if not (format == "android" and _anon_func_24()) then -- 3487
						return invalidArguments -- 3487
					end -- 3487
					local android = req.body.android -- 3488
					if not (type(android) == "table" and type(android.game) == "table") then -- 3489
						return invalidArguments -- 3489
					end -- 3489
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3490
						return invalidArguments -- 3490
					end -- 3490
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3491
						return invalidArguments -- 3491
					end -- 3491
				elseif format == "android" and App.platform ~= "Android" then -- 3492
					return { -- 3493
						success = false, -- 3493
						message = "Use the local APK signing endpoint" -- 3493
					} -- 3493
				end -- 3486
				local zh = App.locale:match("^zh") -- 3494
				local project = Director:findProjectEntry(path, false) -- 3495
				local entry -- 3496
				if project and project.kind == "dora" then -- 3496
					entry = Path:replaceExt(project.file, "") -- 3496
				end -- 3496
				if not entry then -- 3497
					return { -- 3498
						success = false, -- 3498
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3498
					} -- 3498
				end -- 3497
				local template -- 3499
				if job then -- 3500
					template = { -- 3502
						chooseSource = function(target, message) -- 3502
							job.target = target -- 3503
							job.attempt = (job.attempt or 0) + 1 -- 3504
							job.message = message -- 3505
							job.source = nil -- 3506
							job.progress = 0 -- 3507
							local expires = App.runningTime + 180 -- 3508
							wait(function() -- 3509
								return job.source or job.canceled or App.runningTime >= expires -- 3509
							end) -- 3509
							if not (job.source or job.canceled) then -- 3510
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3511
							end -- 3510
							return job.source -- 3512
						end, -- 3502
						onProgress = function(status) -- 3513
							job.progress = status.progress -- 3514
							if status.progress >= 1 then -- 3515
								job.target = nil -- 3515
							end -- 3515
						end -- 3513
					} -- 3501
				end -- 3500
				local title = Path:getFilename(path) -- 3517
				local exporter = require("Script.Dev.NativeGameExport") -- 3518
				if format == "android" and not signing then -- 3519
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3520
					if ok then -- 3521
						return { -- 3521
							success = true -- 3521
						} -- 3521
					end -- 3521
					return { -- 3522
						success = false, -- 3522
						canceled = job and job.canceled, -- 3522
						message = tostring(result) -- 3522
					} -- 3522
				end -- 3519
				local newId = require("dora.new_game_id") -- 3523
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3524
				if not Content:mkdir(destination) then -- 3525
					return { -- 3526
						success = false, -- 3526
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3526
					} -- 3526
				end -- 3525
				local ok, result = pcall(function() -- 3527
					if format == "windows" then -- 3528
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3529
						return { -- 3530
							success = true, -- 3530
							archive = archive -- 3530
						} -- 3530
					end -- 3528
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3531
					return { -- 3532
						success = true, -- 3532
						archive = archive, -- 3532
						signingKey = signingKey -- 3532
					} -- 3532
				end) -- 3527
				if ok then -- 3533
					return result -- 3533
				end -- 3533
				Content:remove(destination) -- 3534
				return { -- 3535
					success = false, -- 3535
					canceled = job and job.canceled, -- 3535
					message = tostring(result) -- 3535
				} -- 3535
			end -- 3481
		end -- 3481
	end -- 3481
	return invalidArguments -- 3536
end -- 3480
local releaseExportJob -- 3538
releaseExportJob = function(job, removeArchive) -- 3538
	exportTemplateJobs[job.id] = nil -- 3539
	if removeArchive and job.result.archive then -- 3540
		Content:remove(Path:getPath(job.result.archive)) -- 3541
	end -- 3540
	job.result = nil -- 3542
end -- 3538
local handleNativeExport -- 3544
handleNativeExport = function(req, signing) -- 3544
	if signing == nil then -- 3544
		signing = false -- 3544
	end -- 3544
	local body = req.body -- 3545
	if not (type(body) == "table") then -- 3546
		return invalidArguments -- 3546
	end -- 3546
	local id = body.templateJob -- 3547
	if id ~= nil then -- 3548
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3549
			return invalidArguments -- 3549
		end -- 3549
	end -- 3548
	do -- 3550
		local action = body.templateAction -- 3550
		if action then -- 3550
			local job = exportTemplateJobs[id] -- 3551
			if not (job and job.signing == signing) then -- 3552
				return invalidArguments -- 3552
			end -- 3552
			if action == "status" then -- 3553
				local result = job.result -- 3554
				if result then -- 3554
					if body.retainResult == true then -- 3555
						if not job.read then -- 3557
							job.read = true -- 3558
							job.expires = App.runningTime + 21 * 60 -- 3559
						end -- 3557
					else -- 3561
						releaseExportJob(job, false) -- 3562
					end -- 3555
					return { -- 3563
						success = true, -- 3563
						result = result, -- 3563
						retained = body.retainResult == true -- 3563
					} -- 3563
				end -- 3554
			elseif action == "finish" then -- 3564
				if not (job.result and job.read) then -- 3565
					return invalidArguments -- 3565
				end -- 3565
				releaseExportJob(job, true) -- 3566
				return { -- 3567
					success = true -- 3567
				} -- 3567
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3568
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3569
					return invalidArguments -- 3569
				end -- 3569
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3570
					return invalidArguments -- 3570
				end -- 3570
				if action == "cancel" then -- 3571
					job.canceled = true -- 3572
				else -- 3574
					job.source = action -- 3574
					job.message = nil -- 3575
				end -- 3571
			else -- 3577
				return invalidArguments -- 3577
			end -- 3553
			return { -- 3578
				success = true, -- 3578
				target = job.target, -- 3578
				source = job.source, -- 3578
				progress = job.progress, -- 3578
				canceled = job.canceled, -- 3578
				attempt = job.attempt, -- 3578
				message = job.message -- 3578
			} -- 3578
		end -- 3550
	end -- 3550
	do -- 3579
		local existing = exportTemplateJobs[id] -- 3579
		if existing then -- 3579
			if not (existing.signing == signing) then -- 3580
				return invalidArguments -- 3580
			end -- 3580
			return { -- 3581
				success = true, -- 3581
				pending = true -- 3581
			} -- 3581
		end -- 3579
	end -- 3579
	if nativeExporting then -- 3582
		local zh = App.locale:match("^zh") -- 3583
		return { -- 3584
			success = false, -- 3584
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3584
		} -- 3584
	end -- 3582
	nativeExporting = true -- 3585
	if not id then -- 3586
		local _ <close> = setmetatable({ }, { -- 3587
			__close = function() -- 3587
				nativeExporting = false -- 3587
			end -- 3587
		}) -- 3587
		return exportGame(req, signing) -- 3588
	end -- 3586
	local job = { -- 3589
		id = id, -- 3589
		signing = signing -- 3589
	} -- 3589
	exportTemplateJobs[id] = job -- 3590
	Director.systemScheduler:schedule(once(function() -- 3593
		local ok, result = pcall(exportGame, req, signing, job) -- 3594
		req = nil -- 3595
		job.result = ok and result or { -- 3596
			success = false, -- 3596
			message = tostring(result) -- 3596
		} -- 3596
		result = nil -- 3597
		nativeExporting = false -- 3598
		job.expires = App.runningTime + 120 -- 3599
		while exportTemplateJobs[id] == job do -- 3600
			local remaining = job.expires - App.runningTime -- 3601
			if remaining <= 0 then -- 3602
				releaseExportJob(job, true) -- 3603
				break -- 3604
			end -- 3602
			sleep(remaining) -- 3605
		end -- 3600
	end)) -- 3593
	return { -- 3606
		success = true, -- 3606
		pending = true -- 3606
	} -- 3606
end -- 3544
HttpServer:postSchedule("/native-game/export", function(req) -- 3608
	return handleNativeExport(req) -- 3608
end) -- 3608
HttpServer:postSchedule("/native-game/sign", function(req) -- 3609
	return handleNativeExport(req, true) -- 3609
end) -- 3609
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3611
return _module_0 -- 1
