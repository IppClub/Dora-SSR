-- [yue]: D:/program/open/Dora-V2-compat/Assets/Script/Dev/WebServer.yue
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
do -- 1519
	local sanitizeRecentProjects -- 1520
	sanitizeRecentProjects = function(items) -- 1520
		local result = { } -- 1521
		if not ("table" == type(items)) then -- 1522
			return result -- 1522
		end -- 1522
		local seen = { } -- 1523
		for _index_0 = 1, #items do -- 1524
			local item = items[_index_0] -- 1524
			if #result >= 20 then -- 1525
				break -- 1525
			end -- 1525
			if not ("table" == type(item)) then -- 1526
				goto _continue_0 -- 1526
			end -- 1526
			local projectRoot, lastOpenedAt = item.projectRoot, item.lastOpenedAt -- 1527
			if not ("string" == type(projectRoot) and projectRoot ~= "" and not seen[projectRoot]) then -- 1528
				goto _continue_0 -- 1528
			end -- 1528
			seen[projectRoot] = true -- 1529
			local timestamp -- 1530
			if "number" == type(lastOpenedAt) then -- 1530
				timestamp = math.floor(lastOpenedAt) -- 1530
			else -- 1530
				timestamp = 0 -- 1530
			end -- 1530
			result[#result + 1] = { -- 1531
				projectRoot = projectRoot, -- 1531
				lastOpenedAt = timestamp -- 1531
			} -- 1531
			::_continue_0:: -- 1525
		end -- 1524
		return result -- 1532
	end -- 1520
	local parseRecentProjects -- 1534
	parseRecentProjects = function(raw) -- 1534
		if not ("string" == type(raw) and raw ~= "") then -- 1535
			return { } -- 1535
		end -- 1535
		local decoded = json.decode(raw) -- 1536
		return sanitizeRecentProjects(decoded) -- 1537
	end -- 1534
	HttpServer:post("/info", function(req) -- 1539
		local Entry = require("Script.Dev.Entry") -- 1540
		local config = Entry.getConfig() -- 1541
		local body = req and req.body -- 1542
		if "table" == type(body) then -- 1543
			if body.webIDETourCompleted ~= nil then -- 1544
				config.webIDETourCompleted = body.webIDETourCompleted == true -- 1545
			end -- 1544
			local leftTab = body.webIDELeftTab -- 1546
			if leftTab == "projects" or leftTab == "explorer" then -- 1547
				config.webIDELeftTab = leftTab -- 1548
			end -- 1547
			if body.webIDERecentProjects ~= nil then -- 1549
				local sanitized = sanitizeRecentProjects(body.webIDERecentProjects) -- 1550
				if #sanitized == 0 then -- 1551
					config.webIDERecentProjects = "[]" -- 1551
				else -- 1551
					config.webIDERecentProjects = json.encode(sanitized) -- 1551
				end -- 1551
			end -- 1549
		end -- 1543
		local webProfiler, drawerWidth, webIDETourCompleted, webIDELeftTab, webIDERecentProjects = config.webProfiler, config.drawerWidth, config.webIDETourCompleted, config.webIDELeftTab, config.webIDERecentProjects -- 1552
		if not (webIDELeftTab == "projects" or webIDELeftTab == "explorer") then -- 1553
			webIDELeftTab = "projects" -- 1554
		end -- 1553
		local engineDev = Entry.getEngineDev() -- 1555
		Entry.connectWebIDE("table" == type(body) and body.embedded == true) -- 1556
		return { -- 1558
			platform = App.platform, -- 1558
			locale = App.locale, -- 1559
			version = App.version, -- 1560
			debugging = App.debugging, -- 1560
			localAccess = req.localAccess == true, -- 1560
			engineDev = engineDev, -- 1561
			webProfiler = webProfiler, -- 1562
			drawerWidth = drawerWidth, -- 1563
			webIDETourCompleted = webIDETourCompleted == true, -- 1564
			webIDELeftTab = webIDELeftTab, -- 1565
			webIDERecentProjects = parseRecentProjects(webIDERecentProjects) -- 1566
		} -- 1557
	end) -- 1539
end -- 1519
HttpServer:post("/workspace", function(req) -- 1568
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1569
		return { -- 1569
			success = false, -- 1569
			code = "UNSUPPORTED_PLATFORM" -- 1569
		} -- 1569
	end -- 1569
	local Entry = require("Script.Dev.Entry") -- 1570
	do -- 1571
		local _type_0 = type(req) -- 1571
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1571
		if _tab_0 then -- 1571
			local action -- 1571
			do -- 1571
				local _obj_0 = req.body -- 1571
				local _type_1 = type(_obj_0) -- 1571
				if "table" == _type_1 or "userdata" == _type_1 then -- 1571
					action = _obj_0.action -- 1571
				end -- 1571
			end -- 1571
			local requestId -- 1571
			do -- 1571
				local _obj_0 = req.body -- 1571
				local _type_1 = type(_obj_0) -- 1571
				if "table" == _type_1 or "userdata" == _type_1 then -- 1571
					requestId = _obj_0.requestId -- 1571
				end -- 1571
			end -- 1571
			if action ~= nil and requestId ~= nil then -- 1571
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1572
					return invalidArguments -- 1572
				end -- 1572
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1574
				thread(function() -- 1576
					sleep() -- 1577
					local finish -- 1578
					finish = function(result) -- 1578
						result.name = "WorkspaceResult" -- 1579
						result.requestId = requestId -- 1580
						return emit("AppWS", "Send", json.encode(result)) -- 1581
					end -- 1578
					if action == "choose" then -- 1582
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1583
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1584
						return finish({ -- 1585
							success = false, -- 1585
							code = "WEB_IDE_CONNECTED" -- 1585
						}) -- 1585
					else -- 1587
						Entry.setWorkspace(Content.appPath) -- 1587
						return finish({ -- 1588
							success = true -- 1588
						}) -- 1588
					end -- 1582
				end) -- 1576
				return { -- 1589
					success = true -- 1589
				} -- 1589
			end -- 1571
		end -- 1571
	end -- 1571
	return invalidArguments -- 1568
end) -- 1568
local ensureLLMConfigTable -- 1591
ensureLLMConfigTable = function() -- 1591
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1592
	if columns and #columns > 0 then -- 1593
		local expected = { -- 1595
			id = true, -- 1595
			name = true, -- 1596
			url = true, -- 1597
			model = true, -- 1598
			api_key = true, -- 1599
			context_window = true, -- 1600
			temperature = true, -- 1601
			max_tokens = true, -- 1602
			reasoning_effort = true, -- 1603
			custom_options = true, -- 1604
			supports_function_calling = true, -- 1605
			active = true, -- 1606
			created_at = true, -- 1607
			updated_at = true -- 1608
		} -- 1594
		local existing = { } -- 1610
		local valid = true -- 1611
		for _index_0 = 1, #columns do -- 1612
			local row = columns[_index_0] -- 1612
			local columnName = tostring(row[2]) -- 1613
			existing[columnName] = true -- 1614
			if not expected[columnName] then -- 1615
				valid = false -- 1616
				break -- 1617
			end -- 1615
		end -- 1612
		if valid then -- 1618
			if not existing.context_window then -- 1619
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1620
			end -- 1619
			if not existing.temperature then -- 1621
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1622
			end -- 1621
			if not existing.max_tokens then -- 1623
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1624
			end -- 1623
			if not existing.reasoning_effort then -- 1625
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1626
			end -- 1625
			if not existing.custom_options then -- 1627
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1628
			end -- 1627
		else -- 1630
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1630
		end -- 1618
	end -- 1593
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
	]]) -- 1631
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1650
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1651
end -- 1591
local normalizeContextWindow -- 1653
normalizeContextWindow = function(value) -- 1653
	local contextWindow = tonumber(value) -- 1654
	if contextWindow == nil or contextWindow < 64000 then -- 1655
		return 64000 -- 1656
	end -- 1655
	return math.max(64000, math.floor(contextWindow)) -- 1657
end -- 1653
local normalizeTemperature -- 1659
normalizeTemperature = function(value) -- 1659
	local temperature = tonumber(value) -- 1660
	if temperature == nil then -- 1661
		return 0.1 -- 1662
	end -- 1661
	return math.max(0, math.min(2, temperature)) -- 1663
end -- 1659
local normalizeMaxTokens -- 1665
normalizeMaxTokens = function(value) -- 1665
	local maxTokens = tonumber(value) -- 1666
	if maxTokens == nil or maxTokens < 1 then -- 1667
		return 64000 -- 1668
	end -- 1667
	return math.max(1, math.floor(maxTokens)) -- 1669
end -- 1665
local normalizeReasoningEffort -- 1671
normalizeReasoningEffort = function(value) -- 1671
	if value == nil then -- 1672
		return "" -- 1673
	end -- 1672
	local effort = tostring(value) -- 1674
	return effort:match("^%s*(.-)%s*$") or "" -- 1675
end -- 1671
local normalizeCustomOptions -- 1677
normalizeCustomOptions = function(value) -- 1677
	if value == nil then -- 1678
		return "" -- 1679
	end -- 1678
	local options = tostring(value) -- 1680
	options = options:match("^%s*(.-)%s*$") or "" -- 1681
	return options -- 1682
end -- 1677
local validateCustomOptions -- 1684
validateCustomOptions = function(value) -- 1684
	local options = normalizeCustomOptions(value) -- 1685
	if options == "" then -- 1686
		return true -- 1686
	end -- 1686
	if not options:match("^%s*{") then -- 1687
		return false -- 1687
	end -- 1687
	local decoded = json.decode(options) -- 1688
	return type(decoded) == "table" -- 1689
end -- 1684
HttpServer:post("/llm/list", function() -- 1691
	ensureLLMConfigTable() -- 1692
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1693
	local items -- 1697
	if rows and #rows > 0 then -- 1697
		local _accum_0 = { } -- 1698
		local _len_0 = 1 -- 1698
		for _index_0 = 1, #rows do -- 1698
			local _des_0 = rows[_index_0] -- 1698
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1698
			_accum_0[_len_0] = { -- 1699
				id = id, -- 1699
				name = name, -- 1699
				url = url, -- 1699
				model = model, -- 1699
				key = key, -- 1699
				contextWindow = normalizeContextWindow(contextWindow), -- 1699
				temperature = normalizeTemperature(temperature), -- 1699
				maxTokens = normalizeMaxTokens(maxTokens), -- 1699
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1699
				customOptions = normalizeCustomOptions(customOptions) -- 1699
			} -- 1699
			_len_0 = _len_0 + 1 -- 1699
		end -- 1698
		items = _accum_0 -- 1697
	end -- 1697
	return { -- 1700
		success = true, -- 1700
		items = items -- 1700
	} -- 1700
end) -- 1691
HttpServer:post("/llm/create", function(req) -- 1702
	ensureLLMConfigTable() -- 1703
	do -- 1704
		local _type_0 = type(req) -- 1704
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1704
		if _tab_0 then -- 1704
			local body = req.body -- 1704
			if body ~= nil then -- 1704
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1705
				local now = os.time() -- 1706
				if name == nil or url == nil or model == nil or key == nil then -- 1707
					return invalidArguments -- 1708
				end -- 1707
				local names = require("Agent.Config.LLMConfigNames") -- 1709
				name = names.normalizeLLMConfigName(name) -- 1710
				if not name then -- 1711
					return { -- 1711
						success = false, -- 1711
						code = "INVALID_LLM_CONFIG_NAME", -- 1711
						message = "LLM configuration name must be a non-empty string" -- 1711
					} -- 1711
				end -- 1711
				local nameCheck = names.checkLLMConfigName(name) -- 1712
				if not nameCheck.success then -- 1713
					return nameCheck -- 1713
				end -- 1713
				contextWindow = normalizeContextWindow(contextWindow) -- 1714
				temperature = normalizeTemperature(temperature) -- 1715
				maxTokens = normalizeMaxTokens(maxTokens) -- 1716
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1717
				customOptions = normalizeCustomOptions(customOptions) -- 1718
				if not validateCustomOptions(customOptions) then -- 1719
					return { -- 1719
						success = false, -- 1719
						message = "customOptions must be a JSON object" -- 1719
					} -- 1719
				end -- 1719
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1726
					tostring(name), -- 1726
					tostring(url), -- 1727
					tostring(model), -- 1728
					tostring(key), -- 1729
					contextWindow, -- 1730
					temperature, -- 1731
					maxTokens, -- 1732
					reasoningEffort, -- 1733
					customOptions, -- 1734
					1, -- 1735
					now, -- 1736
					now -- 1737
				}) -- 1720
				if affected < 0 then -- 1739
					nameCheck = names.checkLLMConfigName(name) -- 1740
					if not nameCheck.success then -- 1741
						return nameCheck -- 1741
					end -- 1741
				end -- 1739
				return { -- 1742
					success = affected > 0 -- 1742
				} -- 1742
			end -- 1704
		end -- 1704
	end -- 1704
	return invalidArguments -- 1702
end) -- 1702
HttpServer:post("/llm/update", function(req) -- 1744
	ensureLLMConfigTable() -- 1745
	do -- 1746
		local _type_0 = type(req) -- 1746
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1746
		if _tab_0 then -- 1746
			local body = req.body -- 1746
			if body ~= nil then -- 1746
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1747
				local now = os.time() -- 1748
				id = tonumber(id) -- 1749
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1750
					return invalidArguments -- 1750
				end -- 1750
				local names = require("Agent.Config.LLMConfigNames") -- 1751
				name = names.normalizeLLMConfigName(name) -- 1752
				if not name then -- 1753
					return { -- 1753
						success = false, -- 1753
						code = "INVALID_LLM_CONFIG_NAME", -- 1753
						message = "LLM configuration name must be a non-empty string" -- 1753
					} -- 1753
				end -- 1753
				local nameCheck = names.checkLLMConfigName(name, id) -- 1754
				if not nameCheck.success then -- 1755
					return nameCheck -- 1755
				end -- 1755
				contextWindow = normalizeContextWindow(contextWindow) -- 1756
				temperature = normalizeTemperature(temperature) -- 1757
				maxTokens = normalizeMaxTokens(maxTokens) -- 1758
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1759
				customOptions = normalizeCustomOptions(customOptions) -- 1760
				if not validateCustomOptions(customOptions) then -- 1761
					return { -- 1761
						success = false, -- 1761
						message = "customOptions must be a JSON object" -- 1761
					} -- 1761
				end -- 1761
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1766
					tostring(name), -- 1766
					tostring(url), -- 1767
					tostring(model), -- 1768
					tostring(key), -- 1769
					contextWindow, -- 1770
					temperature, -- 1771
					maxTokens, -- 1772
					reasoningEffort, -- 1773
					customOptions, -- 1774
					now, -- 1775
					id -- 1776
				}) -- 1762
				if affected < 0 then -- 1778
					nameCheck = names.checkLLMConfigName(name, id) -- 1779
					if not nameCheck.success then -- 1780
						return nameCheck -- 1780
					end -- 1780
				end -- 1778
				return { -- 1781
					success = affected > 0 -- 1781
				} -- 1781
			end -- 1746
		end -- 1746
	end -- 1746
	return invalidArguments -- 1744
end) -- 1744
HttpServer:post("/llm/delete", function(req) -- 1783
	ensureLLMConfigTable() -- 1784
	do -- 1785
		local _type_0 = type(req) -- 1785
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1785
		if _tab_0 then -- 1785
			local id -- 1785
			do -- 1785
				local _obj_0 = req.body -- 1785
				local _type_1 = type(_obj_0) -- 1785
				if "table" == _type_1 or "userdata" == _type_1 then -- 1785
					id = _obj_0.id -- 1785
				end -- 1785
			end -- 1785
			if id ~= nil then -- 1785
				id = tonumber(id) -- 1786
				if id == nil then -- 1787
					return invalidArguments -- 1787
				end -- 1787
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1788
					id -- 1788
				}) -- 1788
				return { -- 1789
					success = affected >= 0 -- 1789
				} -- 1789
			end -- 1785
		end -- 1785
	end -- 1785
	return invalidArguments -- 1783
end) -- 1783
HttpServer:post("/local-agent/list", function() -- 1791
	return { -- 1792
		success = true, -- 1792
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1792
		items = AgentLocalAgent.listConfigs() -- 1792
	} -- 1792
end) -- 1791
HttpServer:post("/local-agent/save", function(req) -- 1794
	do -- 1795
		local _type_0 = type(req) -- 1795
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1795
		if _tab_0 then -- 1795
			local body = req.body -- 1795
			if body ~= nil then -- 1795
				return AgentLocalAgent.saveConfig(body) -- 1796
			end -- 1795
		end -- 1795
	end -- 1795
	return invalidArguments -- 1794
end) -- 1794
HttpServer:post("/local-agent/delete", function(req) -- 1798
	do -- 1799
		local _type_0 = type(req) -- 1799
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1799
		if _tab_0 then -- 1799
			local id -- 1799
			do -- 1799
				local _obj_0 = req.body -- 1799
				local _type_1 = type(_obj_0) -- 1799
				if "table" == _type_1 or "userdata" == _type_1 then -- 1799
					id = _obj_0.id -- 1799
				end -- 1799
			end -- 1799
			if id ~= nil then -- 1799
				return AgentLocalAgent.deleteConfig(id) -- 1800
			end -- 1799
		end -- 1799
	end -- 1799
	return invalidArguments -- 1798
end) -- 1798
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1802
	do -- 1803
		local _type_0 = type(req) -- 1803
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1803
		if _tab_0 then -- 1803
			local id -- 1803
			do -- 1803
				local _obj_0 = req.body -- 1803
				local _type_1 = type(_obj_0) -- 1803
				if "table" == _type_1 or "userdata" == _type_1 then -- 1803
					id = _obj_0.id -- 1803
				end -- 1803
			end -- 1803
			if id ~= nil then -- 1803
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1804
			end -- 1803
		end -- 1803
	end -- 1803
	return invalidArguments -- 1802
end) -- 1802
HttpServer:post("/stat", function(req) -- 1806
	do -- 1807
		local _type_0 = type(req) -- 1807
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1807
		if _tab_0 then -- 1807
			local path -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					path = _obj_0.path -- 1807
				end -- 1807
			end -- 1807
			if path ~= nil then -- 1807
				if not Content:exist(path) then -- 1808
					return { -- 1809
						success = false, -- 1809
						message = "target not existed" -- 1809
					} -- 1809
				end -- 1808
				if Content:isdir(path) then -- 1810
					return { -- 1811
						success = false, -- 1811
						message = "failed to stat a directory" -- 1811
					} -- 1811
				end -- 1810
				local size, isBinary = Content:getAttr(path) -- 1812
				if size then -- 1812
					return { -- 1813
						success = true, -- 1813
						size = size, -- 1813
						isBinary = isBinary -- 1813
					} -- 1813
				end -- 1812
			end -- 1807
		end -- 1807
	end -- 1807
	return { -- 1806
		success = false, -- 1806
		message = "failed to stat" -- 1806
	} -- 1806
end) -- 1806
HttpServer:post("/new", function(req) -- 1815
	do -- 1816
		local _type_0 = type(req) -- 1816
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1816
		if _tab_0 then -- 1816
			local path -- 1816
			do -- 1816
				local _obj_0 = req.body -- 1816
				local _type_1 = type(_obj_0) -- 1816
				if "table" == _type_1 or "userdata" == _type_1 then -- 1816
					path = _obj_0.path -- 1816
				end -- 1816
			end -- 1816
			local content -- 1816
			do -- 1816
				local _obj_0 = req.body -- 1816
				local _type_1 = type(_obj_0) -- 1816
				if "table" == _type_1 or "userdata" == _type_1 then -- 1816
					content = _obj_0.content -- 1816
				end -- 1816
			end -- 1816
			local folder -- 1816
			do -- 1816
				local _obj_0 = req.body -- 1816
				local _type_1 = type(_obj_0) -- 1816
				if "table" == _type_1 or "userdata" == _type_1 then -- 1816
					folder = _obj_0.folder -- 1816
				end -- 1816
			end -- 1816
			if path ~= nil and content ~= nil and folder ~= nil then -- 1816
				if Content:exist(path) then -- 1817
					return { -- 1818
						success = false, -- 1818
						message = "TargetExisted" -- 1818
					} -- 1818
				end -- 1817
				local parent = Path:getPath(path) -- 1819
				local files = Content:getFiles(parent) -- 1820
				if folder then -- 1821
					local name = Path:getFilename(path):lower() -- 1822
					for _index_0 = 1, #files do -- 1823
						local file = files[_index_0] -- 1823
						if name == Path:getFilename(file):lower() then -- 1824
							return { -- 1825
								success = false, -- 1825
								message = "TargetExisted" -- 1825
							} -- 1825
						end -- 1824
					end -- 1823
					if Content:mkdir(path) then -- 1826
						return { -- 1827
							success = true -- 1827
						} -- 1827
					end -- 1826
				else -- 1829
					local name = Path:getName(path):lower() -- 1829
					local targetExt = Path:getExt(path) -- 1830
					for _index_0 = 1, #files do -- 1831
						local file = files[_index_0] -- 1831
						if name == Path:getName(file):lower() then -- 1832
							local ext = Path:getExt(file) -- 1833
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1834
								goto _continue_0 -- 1835
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1836
								goto _continue_0 -- 1837
							end -- 1834
							return { -- 1838
								success = false, -- 1838
								message = "SourceExisted" -- 1838
							} -- 1838
						end -- 1832
						::_continue_0:: -- 1832
					end -- 1831
					if Content:save(path, content) then -- 1839
						return { -- 1840
							success = true -- 1840
						} -- 1840
					end -- 1839
				end -- 1821
			end -- 1816
		end -- 1816
	end -- 1816
	return { -- 1815
		success = false, -- 1815
		message = "Failed" -- 1815
	} -- 1815
end) -- 1815
local deleteAsset -- 1842
deleteAsset = function(path) -- 1842
	if not Content:exist(path) then -- 1843
		return false -- 1843
	end -- 1843
	local projectRoot -- 1844
	if Content:isdir(path) and isProjectRootDir(path) then -- 1844
		projectRoot = path -- 1844
	else -- 1844
		projectRoot = nil -- 1844
	end -- 1844
	local parent = Path:getPath(path) -- 1845
	local files = Content:getFiles(parent) -- 1846
	local name = Path:getName(path):lower() -- 1847
	local ext = Path:getExt(path) -- 1848
	for _index_0 = 1, #files do -- 1849
		local file = files[_index_0] -- 1849
		if name == Path:getName(file):lower() then -- 1850
			local _exp_0 = Path:getExt(file) -- 1851
			if "tl" == _exp_0 then -- 1851
				if ("vs" == ext) then -- 1851
					Content:remove(Path(parent, file)) -- 1852
				end -- 1851
			elseif "lua" == _exp_0 then -- 1853
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1853
					Content:remove(Path(parent, file)) -- 1854
				end -- 1853
			end -- 1851
		end -- 1850
	end -- 1849
	if Content:remove(path) then -- 1855
		if projectRoot then -- 1856
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1857
		end -- 1856
		return true -- 1858
	end -- 1855
	return false -- 1859
end -- 1842
local moveAsset -- 1861
moveAsset = function(old, new) -- 1861
	if not (Content:exist(old) and not Content:exist(new)) then -- 1862
		return false -- 1862
	end -- 1862
	local renamedDir = Content:isdir(old) -- 1863
	local parent = Path:getPath(new) -- 1864
	local files = Content:getFiles(parent) -- 1865
	if renamedDir then -- 1866
		local name = Path:getFilename(new):lower() -- 1867
		for _index_0 = 1, #files do -- 1868
			local file = files[_index_0] -- 1868
			if name == Path:getFilename(file):lower() then -- 1869
				return false -- 1870
			end -- 1869
		end -- 1868
	else -- 1872
		local name = Path:getName(new):lower() -- 1872
		local ext = Path:getExt(new) -- 1873
		for _index_0 = 1, #files do -- 1874
			local file = files[_index_0] -- 1874
			if name == Path:getName(file):lower() then -- 1875
				local fileExt = Path:getExt(file) -- 1876
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1877
					goto _continue_0 -- 1878
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1879
					goto _continue_0 -- 1880
				end -- 1877
				return false -- 1881
			end -- 1875
			::_continue_0:: -- 1875
		end -- 1874
	end -- 1866
	if not Content:move(old, new) then -- 1882
		return false -- 1882
	end -- 1882
	if renamedDir then -- 1883
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1884
	end -- 1883
	local newParent = Path:getPath(new) -- 1885
	parent = Path:getPath(old) -- 1886
	files = Content:getFiles(parent) -- 1887
	local newName = Path:getName(new) -- 1888
	local oldName = Path:getName(old) -- 1889
	local name = oldName:lower() -- 1890
	local ext = Path:getExt(old) -- 1891
	for _index_0 = 1, #files do -- 1892
		local file = files[_index_0] -- 1892
		if name == Path:getName(file):lower() then -- 1893
			local _exp_0 = Path:getExt(file) -- 1894
			if "tl" == _exp_0 then -- 1894
				if ("vs" == ext) then -- 1894
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1895
				end -- 1894
			elseif "lua" == _exp_0 then -- 1896
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1896
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1897
				end -- 1896
			end -- 1894
		end -- 1893
	end -- 1892
	return true -- 1898
end -- 1861
HttpServer:post("/delete", function(req) -- 1900
	do -- 1901
		local _type_0 = type(req) -- 1901
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1901
		if _tab_0 then -- 1901
			local path -- 1901
			do -- 1901
				local _obj_0 = req.body -- 1901
				local _type_1 = type(_obj_0) -- 1901
				if "table" == _type_1 or "userdata" == _type_1 then -- 1901
					path = _obj_0.path -- 1901
				end -- 1901
			end -- 1901
			if path ~= nil then -- 1901
				if isIDEWebViewProfilePath(path, true) then -- 1902
					return { -- 1902
						success = false, -- 1902
						message = "Cannot delete the IDE WebView2 data directory" -- 1902
					} -- 1902
				end -- 1902
				if deleteAsset(path) then -- 1903
					return { -- 1903
						success = true -- 1903
					} -- 1903
				end -- 1903
			end -- 1901
		end -- 1901
	end -- 1901
	return { -- 1900
		success = false -- 1900
	} -- 1900
end) -- 1900
HttpServer:post("/rename", function(req) -- 1905
	do -- 1906
		local _type_0 = type(req) -- 1906
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1906
		if _tab_0 then -- 1906
			local old -- 1906
			do -- 1906
				local _obj_0 = req.body -- 1906
				local _type_1 = type(_obj_0) -- 1906
				if "table" == _type_1 or "userdata" == _type_1 then -- 1906
					old = _obj_0.old -- 1906
				end -- 1906
			end -- 1906
			local new -- 1906
			do -- 1906
				local _obj_0 = req.body -- 1906
				local _type_1 = type(_obj_0) -- 1906
				if "table" == _type_1 or "userdata" == _type_1 then -- 1906
					new = _obj_0.new -- 1906
				end -- 1906
			end -- 1906
			if old ~= nil and new ~= nil then -- 1906
				if moveAsset(old, new) then -- 1907
					return { -- 1907
						success = true -- 1907
					} -- 1907
				end -- 1907
			end -- 1906
		end -- 1906
	end -- 1906
	return { -- 1905
		success = false -- 1905
	} -- 1905
end) -- 1905
local normalizeAssetPaths -- 1909
normalizeAssetPaths = function(paths) -- 1909
	if not (type(paths) == "table") then -- 1910
		return nil -- 1910
	end -- 1910
	local unique = { } -- 1911
	local candidates = { } -- 1912
	for _index_0 = 1, #paths do -- 1913
		local path = paths[_index_0] -- 1913
		if not (type(path) == "string") then -- 1914
			return nil -- 1914
		end -- 1914
		local relative = relativeToRoot(path, Content.writablePath) -- 1915
		if relative == nil or relative == "" or not Content:exist(path) then -- 1916
			return nil -- 1916
		end -- 1916
		if not unique[path] then -- 1917
			unique[path] = true -- 1918
			candidates[#candidates + 1] = path -- 1919
		end -- 1917
	end -- 1913
	table.sort(candidates, function(a, b) -- 1920
		return #a < #b -- 1920
	end) -- 1920
	local result = { } -- 1921
	for _index_0 = 1, #candidates do -- 1922
		local path = candidates[_index_0] -- 1922
		local contained = false -- 1923
		for _index_1 = 1, #result do -- 1924
			local parent = result[_index_1] -- 1924
			if relativeToRoot(path, parent) ~= nil then -- 1925
				contained = true -- 1926
				break -- 1927
			end -- 1925
		end -- 1924
		if not contained then -- 1928
			result[#result + 1] = path -- 1928
		end -- 1928
	end -- 1922
	return result -- 1929
end -- 1909
HttpServer:postSchedule("/assets/batch", function(req) -- 1931
	do -- 1932
		local _type_0 = type(req) -- 1932
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1932
		if _tab_0 then -- 1932
			local operation -- 1932
			do -- 1932
				local _obj_0 = req.body -- 1932
				local _type_1 = type(_obj_0) -- 1932
				if "table" == _type_1 or "userdata" == _type_1 then -- 1932
					operation = _obj_0.operation -- 1932
				end -- 1932
			end -- 1932
			local sources -- 1932
			do -- 1932
				local _obj_0 = req.body -- 1932
				local _type_1 = type(_obj_0) -- 1932
				if "table" == _type_1 or "userdata" == _type_1 then -- 1932
					sources = _obj_0.sources -- 1932
				end -- 1932
			end -- 1932
			if operation ~= nil and sources ~= nil then -- 1932
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1933
					return { -- 1933
						success = false, -- 1933
						message = "invalid operation" -- 1933
					} -- 1933
				end -- 1933
				sources = normalizeAssetPaths(sources) -- 1934
				if not (sources and #sources > 0) then -- 1935
					return { -- 1935
						success = false, -- 1935
						message = "invalid sources" -- 1935
					} -- 1935
				end -- 1935
				if operation == "delete" then -- 1936
					for _index_0 = 1, #sources do -- 1937
						local source = sources[_index_0] -- 1937
						if isIDEWebViewProfilePath(source, true) then -- 1938
							return { -- 1938
								success = false, -- 1938
								message = "Cannot delete the IDE WebView2 data directory" -- 1938
							} -- 1938
						end -- 1938
					end -- 1937
				end -- 1936
				local target = req.body.target -- 1939
				local destinations = { } -- 1940
				if operation ~= "delete" then -- 1941
					if not (type(target) == "string") then -- 1942
						return { -- 1942
							success = false, -- 1942
							message = "invalid target" -- 1942
						} -- 1942
					end -- 1942
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1943
					if targetRelative == nil then -- 1944
						return { -- 1944
							success = false, -- 1944
							message = "invalid target" -- 1944
						} -- 1944
					end -- 1944
					if not (Content:exist(target) and Content:isdir(target)) then -- 1945
						return { -- 1945
							success = false, -- 1945
							message = "invalid target" -- 1945
						} -- 1945
					end -- 1945
					for _index_0 = 1, #sources do -- 1946
						local source = sources[_index_0] -- 1946
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1947
							return { -- 1948
								success = false, -- 1948
								message = "target inside source" -- 1948
							} -- 1948
						end -- 1947
						local destination = Path(target, Path:getFilename(source)) -- 1949
						if Content:exist(destination) then -- 1950
							return { -- 1950
								success = false, -- 1950
								message = "target existed" -- 1950
							} -- 1950
						end -- 1950
						if destinations[destination] then -- 1951
							return { -- 1951
								success = false, -- 1951
								message = "duplicate target" -- 1951
							} -- 1951
						end -- 1951
						destinations[destination] = true -- 1952
					end -- 1946
				end -- 1941
				local changes = { } -- 1953
				local affectedSet = { } -- 1954
				local affectedDirectories = { } -- 1955
				local addAffected -- 1956
				addAffected = function(dir) -- 1956
					if affectedSet[dir] then -- 1957
						return -- 1957
					end -- 1957
					affectedSet[dir] = true -- 1958
					affectedDirectories[#affectedDirectories + 1] = dir -- 1959
				end -- 1956
				if operation ~= "delete" then -- 1960
					addAffected(target) -- 1960
				end -- 1960
				for _index_0 = 1, #sources do -- 1961
					local source = sources[_index_0] -- 1961
					addAffected(Path:getPath(source)) -- 1962
					if operation == "delete" then -- 1963
						if not deleteAsset(source) then -- 1964
							return { -- 1964
								success = false, -- 1964
								message = "delete failed", -- 1964
								changes = changes, -- 1964
								affectedDirectories = affectedDirectories -- 1964
							} -- 1964
						end -- 1964
						changes[#changes + 1] = { -- 1965
							old = source -- 1965
						} -- 1965
					else -- 1967
						local destination = Path(target, Path:getFilename(source)) -- 1967
						local ok -- 1968
						if operation == "copy" then -- 1968
							ok = Content:copyAsync(source, destination) -- 1969
						else -- 1971
							ok = moveAsset(source, destination) -- 1971
						end -- 1968
						if not ok then -- 1972
							return { -- 1972
								success = false, -- 1972
								message = operation .. " failed", -- 1972
								changes = changes, -- 1972
								affectedDirectories = affectedDirectories -- 1972
							} -- 1972
						end -- 1972
						changes[#changes + 1] = { -- 1973
							old = source, -- 1973
							new = destination -- 1973
						} -- 1973
					end -- 1963
				end -- 1961
				return { -- 1974
					success = true, -- 1974
					changes = changes, -- 1974
					affectedDirectories = affectedDirectories -- 1974
				} -- 1974
			end -- 1932
		end -- 1932
	end -- 1932
	return { -- 1931
		success = false, -- 1931
		message = "invalid request" -- 1931
	} -- 1931
end) -- 1931
local projectFallbackPaths -- 1976
projectFallbackPaths = function(projectRoot, projFile) -- 1976
	local paths, seen = { }, { } -- 1977
	local add -- 1978
	add = function(dir) -- 1978
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1979
			seen[dir] = true -- 1980
			paths[#paths + 1] = dir -- 1981
		end -- 1979
	end -- 1978
	local addRoot -- 1982
	addRoot = function(root) -- 1982
		local roots = GetProjectSearchPaths(root) -- 1983
		for index = #roots, 1, -1 do -- 1984
			add(roots[index]) -- 1985
		end -- 1984
	end -- 1982
	addRoot(projectRoot) -- 1986
	if projFile and projFile ~= "" then -- 1987
		local projDir = getProjectDirFromFile(projFile) -- 1988
		if projDir then -- 1988
			addRoot(projDir) -- 1989
		else -- 1991
			add(Path:getPath(projFile)) -- 1991
		end -- 1988
	end -- 1987
	return paths -- 1992
end -- 1976
local withProjectSearchPaths -- 1994
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1994
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1995
	if not (#fallbackPaths > 0) then -- 1996
		return fn() -- 1996
	end -- 1996
	local searchPaths = Content.searchPaths -- 1997
	for _index_0 = 1, #fallbackPaths do -- 1998
		local dir = fallbackPaths[_index_0] -- 1998
		Content:addSearchPath(dir) -- 1998
	end -- 1998
	local _ <close> = setmetatable({ }, { -- 1999
		__close = function() -- 1999
			Content.searchPaths = searchPaths -- 1999
		end -- 1999
	}) -- 1999
	return fn() -- 2000
end -- 1994
HttpServer:post("/exist", function(req) -- 2001
	do -- 2002
		local _type_0 = type(req) -- 2002
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2002
		if _tab_0 then -- 2002
			local file -- 2002
			do -- 2002
				local _obj_0 = req.body -- 2002
				local _type_1 = type(_obj_0) -- 2002
				if "table" == _type_1 or "userdata" == _type_1 then -- 2002
					file = _obj_0.file -- 2002
				end -- 2002
			end -- 2002
			if file ~= nil then -- 2002
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 2003
					return { -- 2004
						success = Content:exist(file) -- 2004
					} -- 2004
				end) -- 2003
			end -- 2002
		end -- 2002
	end -- 2002
	return { -- 2001
		success = false -- 2001
	} -- 2001
end) -- 2001
HttpServer:postSchedule("/read", function(req) -- 2005
	do -- 2006
		local _type_0 = type(req) -- 2006
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2006
		if _tab_0 then -- 2006
			local path -- 2006
			do -- 2006
				local _obj_0 = req.body -- 2006
				local _type_1 = type(_obj_0) -- 2006
				if "table" == _type_1 or "userdata" == _type_1 then -- 2006
					path = _obj_0.path -- 2006
				end -- 2006
			end -- 2006
			if path ~= nil then -- 2006
				local readFile -- 2007
				readFile = function() -- 2007
					if Content:exist(path) and not Content:isdir(path) then -- 2008
						local content = Content:loadAsync(path) -- 2009
						if content then -- 2009
							return { -- 2010
								content = content, -- 2010
								success = true, -- 2010
								fullPath = Content:getFullPath(path) -- 2010
							} -- 2010
						end -- 2009
					end -- 2008
					return nil -- 2007
				end -- 2007
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2011
				if result then -- 2011
					return result -- 2011
				end -- 2011
			end -- 2006
		end -- 2006
	end -- 2006
	return { -- 2005
		success = false -- 2005
	} -- 2005
end) -- 2005
local agentDocLanguage -- 2013
agentDocLanguage = function(language) -- 2013
	if language == "zh-Hans" then -- 2014
		return "zh" -- 2014
	else -- 2014
		return "en" -- 2014
	end -- 2014
end -- 2013
HttpServer:postSchedule("/doc/search", function(req) -- 2016
	local body = req.body or { } -- 2017
	local language = body.docLanguage -- 2018
	if not (("en" == language or "zh-Hans" == language)) then -- 2019
		return { -- 2019
			success = false, -- 2019
			message = "unsupported doc language" -- 2019
		} -- 2019
	end -- 2019
	local docType = body.docType -- 2020
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2021
		return { -- 2021
			success = false, -- 2021
			message = "unsupported doc type" -- 2021
		} -- 2021
	end -- 2021
	local codeLanguage = body.programmingLanguage -- 2022
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2023
		return { -- 2023
			success = false, -- 2023
			message = "unsupported programming language" -- 2023
		} -- 2023
	end -- 2023
	if not body.pattern then -- 2024
		return { -- 2024
			success = false, -- 2024
			message = "missing pattern" -- 2024
		} -- 2024
	end -- 2024
	local result = nil -- 2025
	AgentTools.searchDoraDocHttp({ -- 2027
		pattern = body.pattern, -- 2027
		docLanguage = agentDocLanguage(language), -- 2028
		docType = docType, -- 2029
		programmingLanguage = codeLanguage, -- 2030
		limit = body.limit, -- 2031
		useRegex = body.useRegex, -- 2032
		caseSensitive = body.caseSensitive, -- 2033
		includeContent = body.includeContent, -- 2034
		contentWindow = body.contentWindow -- 2035
	}, function(res) -- 2036
		result = res -- 2037
	end) -- 2026
	wait(function() -- 2038
		return result ~= nil -- 2038
	end) -- 2038
	if result and result.success then -- 2039
		result.docLanguage = language -- 2040
	end -- 2039
	if result then -- 2041
		return result -- 2042
	else -- 2044
		return { -- 2044
			success = false, -- 2044
			message = "doc search failed" -- 2044
		} -- 2044
	end -- 2041
	return { -- 2016
		success = false, -- 2016
		message = "invalid call" -- 2016
	} -- 2016
end) -- 2016
HttpServer:postSchedule("/doc/read", function(req) -- 2046
	local body = req.body or { } -- 2047
	local language = body.docLanguage -- 2048
	if not (("en" == language or "zh-Hans" == language)) then -- 2049
		return { -- 2049
			success = false, -- 2049
			message = "unsupported doc language" -- 2049
		} -- 2049
	end -- 2049
	if not body.file then -- 2050
		return { -- 2050
			success = false, -- 2050
			message = "missing file" -- 2050
		} -- 2050
	end -- 2050
	local result = AgentTools.readDoraDoc({ -- 2052
		docLanguage = agentDocLanguage(language), -- 2052
		file = body.file, -- 2053
		startLine = body.startLine, -- 2054
		endLine = body.endLine -- 2055
	}) -- 2051
	if result and result.success then -- 2056
		result.docLanguage = language -- 2057
	end -- 2056
	return result -- 2058
end) -- 2046
local readSyncFile -- 2060
readSyncFile = function(req) -- 2060
	do -- 2061
		local _type_0 = type(req) -- 2061
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2061
		if _tab_0 then -- 2061
			local params = req.params -- 2061
			if params ~= nil then -- 2061
				local path = params.path -- 2062
				if not (type(path) == "string" and path ~= "") then -- 2063
					return { -- 2063
						success = false, -- 2063
						message = "invalid path" -- 2063
					} -- 2063
				end -- 2063
				local exts -- 2064
				if params.exts then -- 2064
					local _accum_0 = { } -- 2065
					local _len_0 = 1 -- 2065
					for ext in params.exts:gmatch("[^|]*") do -- 2065
						_accum_0[_len_0] = ext -- 2065
						_len_0 = _len_0 + 1 -- 2065
					end -- 2065
					exts = _accum_0 -- 2065
				else -- 2066
					exts = { -- 2066
						"" -- 2066
					} -- 2066
				end -- 2064
				local readFileAt -- 2067
				readFileAt = function(targetPath) -- 2067
					if Content:exist(targetPath) then -- 2068
						local content = Content:load(targetPath) -- 2069
						if content then -- 2069
							return { -- 2070
								content = content, -- 2070
								success = true, -- 2070
								fullPath = Content:getFullPath(targetPath) -- 2070
							} -- 2070
						end -- 2069
					end -- 2068
					return nil -- 2067
				end -- 2067
				local readFile -- 2071
				readFile = function(fallbackPaths) -- 2071
					for _index_0 = 1, #exts do -- 2072
						local ext = exts[_index_0] -- 2072
						local targetPath = path .. ext -- 2073
						if not Content:isAbsolutePath(targetPath) then -- 2074
							for _index_1 = 1, #fallbackPaths do -- 2075
								local fallback = fallbackPaths[_index_1] -- 2075
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2076
								if fallbackResult then -- 2076
									return fallbackResult -- 2077
								end -- 2076
							end -- 2075
						end -- 2074
						local fileResult = readFileAt(targetPath) -- 2078
						if fileResult then -- 2078
							return fileResult -- 2079
						end -- 2078
					end -- 2072
					return nil -- 2071
				end -- 2071
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2080
				if readResult then -- 2080
					return readResult -- 2081
				end -- 2080
			end -- 2061
		end -- 2061
	end -- 2061
	return { -- 2060
		success = false -- 2060
	} -- 2060
end -- 2060
HttpServer:get("/read-sync", readSyncFile) -- 2083
HttpServer:post("/read-sync", function(req) -- 2084
	return readSyncFile({ -- 2084
		params = req.body -- 2084
	}) -- 2084
end) -- 2084
local addGeneratedSourceHeader -- 2086
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2086
	if preserveTIC80 == nil then -- 2086
		preserveTIC80 = false -- 2086
	end -- 2086
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2087
	if preserveTIC80 then -- 2088
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2089
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2090
		end -- 2089
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2091
	end -- 2088
	return tostring(header) .. "\n" .. tostring(codes) -- 2092
end -- 2086
local compileFileAsync -- 2094
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2094
	if projectRoot == nil then -- 2094
		projectRoot = nil -- 2094
	end -- 2094
	local file = inputFile -- 2095
	local searchPath -- 2096
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2096
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2097
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2100
	elseif not Content:isAbsolutePath(inputFile) then -- 2101
		searchPath = "" -- 2102
	else -- 2103
		local dir = getProjectDirFromFile(inputFile) -- 2103
		if dir then -- 2103
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2104
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2108
		else -- 2110
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2110
			searchPath = "" -- 2113
		end -- 2103
	end -- 2096
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2114
	local yueext = yue.options.extension -- 2115
	local resultCodes = nil -- 2116
	local resultError = nil -- 2117
	do -- 2118
		local _exp_0 = Path:getExt(inputFile) -- 2118
		if yueext == _exp_0 then -- 2118
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2119
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2120
				if not codes then -- 2121
					resultError = err -- 2122
					return -- 2123
				end -- 2121
				local extraGlobal -- 2124
				if isTIC80 then -- 2124
					extraGlobal = tic80APIs -- 2124
				else -- 2124
					extraGlobal = nil -- 2124
				end -- 2124
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2125
				if not success then -- 2126
					local diagnostics -- 2127
					do -- 2127
						local _accum_0 = { } -- 2127
						local _len_0 = 1 -- 2127
						for _index_0 = 1, #message do -- 2127
							local _des_0 = message[_index_0] -- 2127
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2127
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2128
							_len_0 = _len_0 + 1 -- 2128
						end -- 2127
						diagnostics = _accum_0 -- 2127
					end -- 2127
					resultError = table.concat(diagnostics, "\n") -- 2129
					return -- 2130
				end -- 2126
				if codes == "" then -- 2131
					resultCodes = "" -- 2132
					return nil -- 2133
				end -- 2131
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2134
				return resultCodes -- 2135
			end, function(success) -- 2120
				if not success then -- 2136
					if resultCodes == nil then -- 2137
						resultCodes = false -- 2138
					elseif resultCodes ~= "" then -- 2139
						resultCodes = false -- 2140
						resultError = "failed to save " .. tostring(outputFile) -- 2141
					end -- 2137
				end -- 2136
			end) -- 2120
		elseif "tl" == _exp_0 then -- 2142
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2143
			if isTIC80 then -- 2144
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2145
			end -- 2144
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2146
			if codes then -- 2147
				if isTIC80 then -- 2148
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2149
				end -- 2148
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2150
				if not Content:saveAsync(outputFile, resultCodes) then -- 2151
					resultCodes = false -- 2152
					resultError = "failed to save " .. tostring(outputFile) -- 2153
				end -- 2151
			else -- 2155
				resultCodes = false -- 2155
				resultError = err -- 2156
			end -- 2147
		elseif "xml" == _exp_0 then -- 2157
			local codes, err = xml.tolua(sourceCodes) -- 2158
			if codes then -- 2159
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2160
				if not Content:saveAsync(outputFile, resultCodes) then -- 2161
					resultCodes = false -- 2162
					resultError = "failed to save " .. tostring(outputFile) -- 2163
				end -- 2161
			else -- 2165
				resultCodes = false -- 2165
				resultError = err -- 2166
			end -- 2159
		end -- 2118
	end -- 2118
	wait(function() -- 2167
		return resultCodes ~= nil -- 2167
	end) -- 2167
	if resultCodes then -- 2168
		return resultCodes -- 2169
	else -- 2171
		return nil, resultError -- 2171
	end -- 2168
	return nil -- 2094
end -- 2094
HttpServer:postSchedule("/write", function(req) -- 2173
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2174
	local buildSucceeded = false -- 2175
	local _ <close> = setmetatable({ }, { -- 2176
		__close = function() -- 2176
			return finishUpdate(buildSucceeded) -- 2176
		end -- 2176
	}) -- 2176
	do -- 2177
		local _type_0 = type(req) -- 2177
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2177
		if _tab_0 then -- 2177
			local path -- 2177
			do -- 2177
				local _obj_0 = req.body -- 2177
				local _type_1 = type(_obj_0) -- 2177
				if "table" == _type_1 or "userdata" == _type_1 then -- 2177
					path = _obj_0.path -- 2177
				end -- 2177
			end -- 2177
			local content -- 2177
			do -- 2177
				local _obj_0 = req.body -- 2177
				local _type_1 = type(_obj_0) -- 2177
				if "table" == _type_1 or "userdata" == _type_1 then -- 2177
					content = _obj_0.content -- 2177
				end -- 2177
			end -- 2177
			if path ~= nil and content ~= nil then -- 2177
				if Content:saveAsync(path, content) then -- 2178
					do -- 2179
						local _exp_0 = Path:getExt(path) -- 2179
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2179
							if '' == Path:getExt(Path:getName(path)) then -- 2180
								local resultCodes = compileFileAsync(path, content) -- 2181
								buildSucceeded = resultCodes ~= nil -- 2182
								return { -- 2183
									success = true, -- 2183
									resultCodes = resultCodes -- 2183
								} -- 2183
							end -- 2180
						end -- 2179
					end -- 2179
					buildSucceeded = true -- 2184
					return { -- 2185
						success = true -- 2185
					} -- 2185
				end -- 2178
			end -- 2177
		end -- 2177
	end -- 2177
	return { -- 2173
		success = false -- 2173
	} -- 2173
end) -- 2173
local getWaProjectDirFromFile = nil -- 2187
HttpServer:postSchedule("/build", function(req) -- 2189
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2190
	local buildSucceeded = false -- 2191
	local _ <close> = setmetatable({ }, { -- 2192
		__close = function() -- 2192
			return finishUpdate(buildSucceeded) -- 2192
		end -- 2192
	}) -- 2192
	do -- 2193
		local _type_0 = type(req) -- 2193
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2193
		if _tab_0 then -- 2193
			local path -- 2193
			do -- 2193
				local _obj_0 = req.body -- 2193
				local _type_1 = type(_obj_0) -- 2193
				if "table" == _type_1 or "userdata" == _type_1 then -- 2193
					path = _obj_0.path -- 2193
				end -- 2193
			end -- 2193
			if path ~= nil then -- 2193
				local projectRoot = req.body.projectRoot -- 2194
				if Content:isdir(path) then -- 2195
					local projDir = getWaProjectDirFromFile(path) -- 2196
					if projDir then -- 2196
						local message = Wasm:buildWaAsync(projDir) -- 2197
						if message == "" then -- 2198
							return { -- 2199
								success = true -- 2199
							} -- 2199
						else -- 2201
							return { -- 2201
								success = false, -- 2201
								message = message -- 2201
							} -- 2201
						end -- 2198
					end -- 2196
				end -- 2195
				local _exp_0 = Path:getExt(path) -- 2202
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2203
					local content = Content:loadAsync(path) -- 2204
					if content then -- 2204
						local result = godotCheckAsync(path, content, false) -- 2205
						buildSucceeded = result.success and not result.skipped -- 2206
						return { -- 2207
							success = buildSucceeded, -- 2207
							resultCodes = "", -- 2207
							info = result.info -- 2207
						} -- 2207
					end -- 2204
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2208
					if '' == Path:getExt(Path:getName(path)) then -- 2209
						local content = Content:loadAsync(path) -- 2210
						if content then -- 2210
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2211
							if resultCodes then -- 2212
								buildSucceeded = true -- 2213
								return { -- 2214
									success = true, -- 2214
									resultCodes = resultCodes -- 2214
								} -- 2214
							end -- 2212
							return { -- 2215
								success = false, -- 2215
								message = compileError or "Compilation failed" -- 2215
							} -- 2215
						end -- 2210
					end -- 2209
				elseif "wa" == _exp_0 then -- 2216
					local projDir = getWaProjectDirFromFile(path) -- 2217
					if projDir then -- 2217
						local message = Wasm:buildWaAsync(projDir) -- 2218
						if message == "" then -- 2219
							return { -- 2220
								success = true -- 2220
							} -- 2220
						else -- 2222
							return { -- 2222
								success = false, -- 2222
								message = message -- 2222
							} -- 2222
						end -- 2219
					else -- 2224
						return { -- 2224
							success = false, -- 2224
							message = 'Wa file needs a project' -- 2224
						} -- 2224
					end -- 2217
				end -- 2202
			end -- 2193
		end -- 2193
	end -- 2193
	return { -- 2189
		success = false -- 2189
	} -- 2189
end) -- 2189
local extentionLevels = { -- 2227
	vs = 2, -- 2227
	bl = 2, -- 2228
	ts = 1, -- 2229
	tsx = 1, -- 2230
	tl = 1, -- 2231
	yue = 1, -- 2232
	xml = 1, -- 2233
	lua = 0 -- 2234
} -- 2226
local visitAssets -- 2236
visitAssets = function(path, workspace, builtin, recursive) -- 2236
	if recursive == nil then -- 2236
		recursive = true -- 2236
	end -- 2236
	local children = nil -- 2237
	local dirs = Content:getDirs(path) -- 2238
	for _index_0 = 1, #dirs do -- 2239
		local dir = dirs[_index_0] -- 2239
		local dirPath = Path(path, dir) -- 2240
		if workspace then -- 2241
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2242
				goto _continue_0 -- 2243
			end -- 2242
			if isIDEWebViewProfilePath(dirPath) then -- 2244
				goto _continue_0 -- 2244
			end -- 2244
		elseif dir == ".git" or dir == ".godot" then -- 2245
			goto _continue_0 -- 2246
		end -- 2241
		if not children then -- 2247
			children = { } -- 2247
		end -- 2247
		if recursive then -- 2248
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2249
		else -- 2251
			children[#children + 1] = { -- 2252
				key = dirPath, -- 2252
				dir = true, -- 2253
				title = dir, -- 2254
				builtin = builtin, -- 2255
				isLeaf = false -- 2256
			} -- 2251
		end -- 2248
		::_continue_0:: -- 2240
	end -- 2239
	local files = Content:getFiles(path) -- 2258
	local names = { } -- 2259
	for _index_0 = 1, #files do -- 2260
		local file = files[_index_0] -- 2260
		if (".DS_Store" == file) then -- 2261
			goto _continue_1 -- 2262
		end -- 2261
		local ext = Path:getExt(file) -- 2263
		if not extentionLevels[ext] then -- 2264
			names[file] = "" -- 2265
			goto _continue_1 -- 2266
		end -- 2264
		local name = Path:getName(file) -- 2267
		ext = names[name] -- 2268
		if ext then -- 2268
			local lv1 -- 2269
			do -- 2269
				local _exp_0 = extentionLevels[ext] -- 2269
				if _exp_0 ~= nil then -- 2269
					lv1 = _exp_0 -- 2269
				else -- 2269
					lv1 = -1 -- 2269
				end -- 2269
			end -- 2269
			ext = Path:getExt(file) -- 2270
			local lv2 -- 2271
			do -- 2271
				local _exp_0 = extentionLevels[ext] -- 2271
				if _exp_0 ~= nil then -- 2271
					lv2 = _exp_0 -- 2271
				else -- 2271
					lv2 = -1 -- 2271
				end -- 2271
			end -- 2271
			if lv2 > lv1 then -- 2272
				names[name] = ext -- 2273
			elseif lv2 == lv1 then -- 2274
				names[name .. '.' .. ext] = "" -- 2275
			end -- 2272
		else -- 2277
			ext = Path:getExt(file) -- 2277
			if not extentionLevels[ext] then -- 2278
				names[file] = "" -- 2279
			else -- 2281
				names[name] = ext -- 2281
			end -- 2278
		end -- 2268
		::_continue_1:: -- 2261
	end -- 2260
	do -- 2282
		local _accum_0 = { } -- 2282
		local _len_0 = 1 -- 2282
		for name, ext in pairs(names) do -- 2282
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2282
			_len_0 = _len_0 + 1 -- 2282
		end -- 2282
		files = _accum_0 -- 2282
	end -- 2282
	for _index_0 = 1, #files do -- 2283
		local file = files[_index_0] -- 2283
		if not children then -- 2284
			children = { } -- 2284
		end -- 2284
		children[#children + 1] = { -- 2286
			key = Path(path, file), -- 2286
			dir = false, -- 2287
			title = file, -- 2288
			builtin = builtin -- 2289
		} -- 2285
	end -- 2283
	if children then -- 2291
		table.sort(children, function(a, b) -- 2292
			if a.dir == b.dir then -- 2293
				return a.title < b.title -- 2294
			else -- 2296
				return a.dir -- 2296
			end -- 2293
		end) -- 2292
	end -- 2291
	return { -- 2298
		key = path, -- 2298
		dir = true, -- 2299
		title = Path:getFilename(path), -- 2300
		builtin = builtin, -- 2301
		isLeaf = not children, -- 2302
		children = children -- 2303
	} -- 2297
end -- 2236
HttpServer:post("/assets/children", function(req) -- 2306
	do -- 2307
		local _type_0 = type(req) -- 2307
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2307
		if _tab_0 then -- 2307
			local path -- 2307
			do -- 2307
				local _obj_0 = req.body -- 2307
				local _type_1 = type(_obj_0) -- 2307
				if "table" == _type_1 or "userdata" == _type_1 then -- 2307
					path = _obj_0.path -- 2307
				end -- 2307
			end -- 2307
			if path ~= nil then -- 2307
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2308
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2309
					return { -- 2309
						success = false -- 2309
					} -- 2309
				end -- 2309
				if workspace and isIDEWebViewProfilePath(path) then -- 2310
					return { -- 2310
						success = false -- 2310
					} -- 2310
				end -- 2310
				local node = visitAssets(path, workspace, builtin, false) -- 2311
				return { -- 2312
					success = true, -- 2312
					children = node.children or { } -- 2312
				} -- 2312
			end -- 2307
		end -- 2307
	end -- 2307
	return { -- 2306
		success = false -- 2306
	} -- 2306
end) -- 2306
HttpServer:post("/assets/files", function(req) -- 2314
	do -- 2315
		local _type_0 = type(req) -- 2315
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2315
		if _tab_0 then -- 2315
			local path -- 2315
			do -- 2315
				local _obj_0 = req.body -- 2315
				local _type_1 = type(_obj_0) -- 2315
				if "table" == _type_1 or "userdata" == _type_1 then -- 2315
					path = _obj_0.path -- 2315
				end -- 2315
			end -- 2315
			if path ~= nil then -- 2315
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2316
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2317
				if not (workspace or builtin) then -- 2318
					return { -- 2318
						success = false -- 2318
					} -- 2318
				end -- 2318
				if not (Content:exist(path) and Content:isdir(path)) then -- 2319
					return { -- 2319
						success = false -- 2319
					} -- 2319
				end -- 2319
				if workspace and isIDEWebViewProfilePath(path) then -- 2320
					return { -- 2320
						success = false -- 2320
					} -- 2320
				end -- 2320
				local globs = { -- 2321
					"**", -- 2321
					"!**/.DS_Store", -- 2321
					"!**/.godot/**" -- 2321
				} -- 2321
				if workspace then -- 2322
					globs = { -- 2324
						"**", -- 2324
						"!**/.DS_Store", -- 2324
						"!**/.upload/**", -- 2325
						"!**/.download/**", -- 2325
						"!**/.www/**", -- 2326
						"!**/.build/**", -- 2326
						"!**/.git/**", -- 2327
						"!**/.cache/**", -- 2327
						"!**/.godot/**", -- 2328
						"!**/node_modules/**" -- 2329
					} -- 2323
				end -- 2322
				local files -- 2331
				do -- 2331
					local _accum_0 = { } -- 2331
					local _len_0 = 1 -- 2331
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2331
					for _index_0 = 1, #_list_0 do -- 2331
						local file = _list_0[_index_0] -- 2331
						local fullPath = Path(path, file) -- 2332
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2333
							goto _continue_0 -- 2333
						end -- 2333
						_accum_0[_len_0] = fullPath -- 2334
						_len_0 = _len_0 + 1 -- 2332
						::_continue_0:: -- 2332
					end -- 2331
					files = _accum_0 -- 2331
				end -- 2331
				return { -- 2335
					success = true, -- 2335
					files = files -- 2335
				} -- 2335
			end -- 2315
		end -- 2315
	end -- 2315
	return { -- 2314
		success = false -- 2314
	} -- 2314
end) -- 2314
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2379
	local _tab_0 = { -- 2379
		{ -- 2380
			key = Path(Content.assetPath), -- 2380
			dir = true, -- 2381
			builtin = true, -- 2382
			title = zh and "内置资源" or "Built-in", -- 2383
			children = builtinChildren -- 2384
		} -- 2379
	} -- 2386
	local _obj_0 = workspace.children or { } -- 2386
	local _idx_0 = #_tab_0 + 1 -- 2386
	for _index_0 = 1, #_obj_0 do -- 2386
		local _value_0 = _obj_0[_index_0] -- 2386
		_tab_0[_idx_0] = _value_0 -- 2386
		_idx_0 = _idx_0 + 1 -- 2386
	end -- 2386
	return _tab_0 -- 2379
end -- 2379
HttpServer:post("/assets", function(req) -- 2337
	local Entry = require("Script.Dev.Entry") -- 2338
	local engineDev = Entry.getEngineDev() -- 2339
	local workspace -- 2340
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2340
		workspace = { } -- 2341
	else -- 2343
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2343
	end -- 2340
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2344
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2345
	readme.title = zh and "说明文档" or "Readme" -- 2346
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2347
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2348
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2349
	tools.title = zh and "开发工具" or "Tools" -- 2350
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2351
	font.title = zh and "字体" or "Font" -- 2352
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2353
	lib.title = zh and "程序库" or "Lib" -- 2354
	if engineDev then -- 2355
		local _list_0 = lib.children -- 2356
		for _index_0 = 1, #_list_0 do -- 2356
			local child = _list_0[_index_0] -- 2356
			if not (child.title == "Dora") then -- 2357
				goto _continue_0 -- 2357
			end -- 2357
			local title = zh and "zh-Hans" or "en" -- 2358
			do -- 2359
				local _accum_0 = { } -- 2359
				local _len_0 = 1 -- 2359
				local _list_1 = child.children -- 2359
				for _index_1 = 1, #_list_1 do -- 2359
					local c = _list_1[_index_1] -- 2359
					if c.title ~= title then -- 2359
						_accum_0[_len_0] = c -- 2359
						_len_0 = _len_0 + 1 -- 2359
					end -- 2359
				end -- 2359
				child.children = _accum_0 -- 2359
			end -- 2359
			break -- 2360
			::_continue_0:: -- 2357
		end -- 2356
	else -- 2362
		local _accum_0 = { } -- 2362
		local _len_0 = 1 -- 2362
		local _list_0 = lib.children -- 2362
		for _index_0 = 1, #_list_0 do -- 2362
			local child = _list_0[_index_0] -- 2362
			if child.title ~= "Dora" then -- 2362
				_accum_0[_len_0] = child -- 2362
				_len_0 = _len_0 + 1 -- 2362
			end -- 2362
		end -- 2362
		lib.children = _accum_0 -- 2362
	end -- 2355
	local builtinChildren = { -- 2363
		readme, -- 2363
		apiDoc, -- 2363
		tools, -- 2363
		font, -- 2363
		lib -- 2363
	} -- 2363
	if engineDev then -- 2364
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2365
		do -- 2366
			local _obj_0 = dev.children -- 2366
			_obj_0[#_obj_0 + 1] = { -- 2367
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2367
				dir = false, -- 2368
				builtin = true, -- 2369
				title = "init.yue" -- 2370
			} -- 2366
		end -- 2366
		builtinChildren[#builtinChildren + 1] = dev -- 2372
	end -- 2364
	return { -- 2374
		key = Content.writablePath, -- 2374
		dir = true, -- 2375
		root = true, -- 2376
		title = "Assets", -- 2377
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2378
	} -- 2373
end) -- 2337
HttpServer:post("/entry/list", function(req) -- 2390
	local Entry = require("Script.Dev.Entry") -- 2391
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2392
	res.success = true -- 2393
	return res -- 2394
end) -- 2390
HttpServer:post("/run/status", function() -- 2396
	local Entry = require("Script.Dev.Entry") -- 2397
	return Entry.getCurrentEntryStatus() -- 2398
end) -- 2396
local _anon_func_8 = function(explicitEntry) -- 2421
	if explicitEntry ~= nil then -- 2421
		return explicitEntry.kind -- 2421
	end -- 2421
	return nil -- 2421
end -- 2421
local _anon_func_9 = function(doraEntry) -- 2448
	if doraEntry ~= nil then -- 2448
		return doraEntry.root -- 2448
	end -- 2448
	return nil -- 2448
end -- 2448
local _anon_func_10 = function(doraEntry) -- 2453
	if doraEntry ~= nil then -- 2453
		return doraEntry.kind -- 2453
	end -- 2453
	return nil -- 2453
end -- 2453
HttpServer:postSchedule("/run", function(req) -- 2400
	do -- 2401
		local _type_0 = type(req) -- 2401
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2401
		if _tab_0 then -- 2401
			local file -- 2401
			do -- 2401
				local _obj_0 = req.body -- 2401
				local _type_1 = type(_obj_0) -- 2401
				if "table" == _type_1 or "userdata" == _type_1 then -- 2401
					file = _obj_0.file -- 2401
				end -- 2401
			end -- 2401
			if file ~= nil then -- 2401
				if not (type(file) == "string" and file ~= "") then -- 2402
					return { -- 2402
						success = false -- 2402
					} -- 2402
				end -- 2402
				if not Content:isAbsolutePath(file) then -- 2403
					local devFile = Path(Content.writablePath, file) -- 2404
					if Content:exist(devFile) then -- 2405
						file = devFile -- 2405
					end -- 2405
				end -- 2403
				local asProj = req.body.asProj -- 2406
				local isDir = Content:exist(file) and Content:isdir(file) -- 2407
				if isDir and asProj == false then -- 2408
					local scriptFile -- 2410
					local _list_0 = { -- 2410
						"lua", -- 2410
						"yue", -- 2410
						"tl", -- 2410
						"xml" -- 2410
					} -- 2410
					for _index_0 = 1, #_list_0 do -- 2410
						local ext = _list_0[_index_0] -- 2410
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2411
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2412
							scriptFile = candidate -- 2412
							break -- 2412
						end -- 2412
					end -- 2410
					if scriptFile then -- 2413
						file = scriptFile -- 2414
						isDir = false -- 2415
					else -- 2417
						return { -- 2417
							success = false -- 2417
						} -- 2417
					end -- 2413
				end -- 2408
				local Entry = require("Script.Dev.Entry") -- 2418
				local workDir -- 2419
				local explicitEntry -- 2420
				if not isDir then -- 2420
					explicitEntry = Director:findProjectEntry(file, false) -- 2420
				end -- 2420
				local doraEntry -- 2421
				if _anon_func_8(explicitEntry) == "dora" then -- 2421
					doraEntry = explicitEntry -- 2421
				end -- 2421
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2422
				if explicitGame and Path:getExt(file) == "lua" then -- 2423
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2425
					explicitGame = project and project.file == explicitEntry.file -- 2426
				end -- 2423
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2427
					local projectRoot = req.body.projectRoot -- 2428
					if isDir then -- 2429
						workDir = file -- 2430
					elseif explicitGame and asProj ~= true then -- 2431
						workDir = explicitEntry.root -- 2432
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2433
						workDir = projectRoot -- 2434
					else -- 2436
						workDir = getProjectDirFromFile(file) -- 2436
					end -- 2429
					local project -- 2438
					if explicitGame and asProj ~= true then -- 2438
						project = explicitEntry -- 2438
					else -- 2438
						project = Director:findProjectEntry(workDir or file) -- 2438
					end -- 2438
					if not project then -- 2439
						return { -- 2439
							success = false, -- 2439
							code = "NO_PROJECT_ENTRY", -- 2439
							err = "No supported project entry was found." -- 2439
						} -- 2439
					end -- 2439
					Entry.allClear() -- 2440
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2441
					local success, err = Entry.enterEntryAsync({ -- 2442
						entryName = "Project", -- 2442
						fileName = project.file, -- 2442
						workDir = project.root, -- 2442
						projectRoot = project.root, -- 2442
						projectKind = project.kind, -- 2442
						runKind = "project", -- 2442
						returnToEditor = req.body.returnToEditor == true -- 2442
					}) -- 2442
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2443
						local RunTransition = require("Script.Dev.RunTransition") -- 2444
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2445
					end -- 2443
					return { -- 2446
						success = success, -- 2446
						target = Path:getName(project.root), -- 2446
						err = err -- 2446
					} -- 2446
				else -- 2448
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2448
				end -- 2427
				Entry.allClear() -- 2449
				if doraEntry then -- 2450
					file = doraEntry.file -- 2450
				else -- 2450
					file = Path:replaceExt(file, "") -- 2450
				end -- 2450
				local entry = { -- 2452
					entryName = Path:getName(file), -- 2452
					fileName = file, -- 2453
					projectKind = _anon_func_10(doraEntry), -- 2453
					runKind = "file" -- 2454
				} -- 2451
				if workDir then -- 2455
					entry.workDir = workDir -- 2456
					entry.projectRoot = workDir -- 2457
				end -- 2455
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2458
				local success, err = Entry.enterEntryAsync(entry) -- 2459
				if success and not err and req.body.waitForFrame == true then -- 2460
					local RunTransition = require("Script.Dev.RunTransition") -- 2461
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2462
				end -- 2460
				return { -- 2463
					success = success, -- 2463
					err = err -- 2463
				} -- 2463
			end -- 2401
		end -- 2401
	end -- 2401
	return { -- 2400
		success = false -- 2400
	} -- 2400
end) -- 2400
local _anon_func_11 = function(result) -- 2505
	if result.success then -- 2505
		return nil -- 2505
	else -- 2505
		return "PREVIEW_FAILED" -- 2505
	end -- 2505
end -- 2505
HttpServer:postSchedule("/agent/preview", function(req) -- 2465
	local releaseAgent = AgentHost.acquire() -- 2466
	local _ <close> = setmetatable({ }, { -- 2467
		__close = function() -- 2467
			return releaseAgent() -- 2467
		end -- 2467
	}) -- 2467
	do -- 2468
		local _type_0 = type(req) -- 2468
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2468
		if _tab_0 then -- 2468
			local projectRoot -- 2468
			do -- 2468
				local _obj_0 = req.body -- 2468
				local _type_1 = type(_obj_0) -- 2468
				if "table" == _type_1 or "userdata" == _type_1 then -- 2468
					projectRoot = _obj_0.projectRoot -- 2468
				end -- 2468
			end -- 2468
			if projectRoot ~= nil then -- 2468
				if not getProjectSourceRoot(projectRoot) then -- 2469
					return { -- 2469
						success = false, -- 2469
						code = "INVALID_PROJECT", -- 2469
						message = "projectRoot must be an existing absolute directory" -- 2469
					} -- 2469
				end -- 2469
				local entryFile = req.body.entry or "init.lua" -- 2470
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2471
					return { -- 2471
						success = false, -- 2471
						code = "INVALID_ENTRY", -- 2471
						message = "entry must be a non-empty project-relative path" -- 2471
					} -- 2471
				end -- 2471
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2472
					0.5 -- 2472
				} -- 2472
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2473
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2474
					return { -- 2474
						success = false, -- 2474
						code = "INVALID_QUEUE_TIMEOUT", -- 2474
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2474
					} -- 2474
				end -- 2474
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2475
				local AgentOperation = require("Agent.Tool.Operation") -- 2476
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2477
				local requestId = AgentOperation.createOperationId() -- 2478
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2479
				if not enqueued.success then -- 2480
					return { -- 2480
						success = false, -- 2480
						code = "ENTRY_QUEUE_REJECTED", -- 2480
						message = enqueued.message -- 2480
					} -- 2480
				end -- 2480
				local queuedAt = App.runningTime -- 2481
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2482
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2483
						local state = agentEntryRunQueue:get(requestId) -- 2484
						agentEntryRunQueue:cancel(requestId) -- 2485
						return { -- 2487
							success = false, -- 2487
							code = "ENTRY_QUEUE_TIMEOUT", -- 2488
							message = "timed out waiting for the Dora entry runtime", -- 2489
							requestId = requestId, -- 2490
							queuePosition = state.position -- 2491
						} -- 2486
					end -- 2483
					sleep() -- 2492
				end -- 2482
				local queueWaitSeconds = App.runningTime - queuedAt -- 2493
				local _ <close> = setmetatable({ }, { -- 2494
					__close = function() -- 2494
						return agentEntryRunQueue:release(requestId) -- 2494
					end -- 2494
				}) -- 2494
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2495
				local Entry = require("Script.Dev.Entry") -- 2496
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2498
					workDir = projectRoot, -- 2498
					operationId = requestId, -- 2499
					print = function() end -- 2500
				}, Entry) -- 2497
				local result = preview({ -- 2502
					entry = entryFile, -- 2502
					captureAtSeconds = captureAtSeconds -- 2502
				}) -- 2502
				return { -- 2504
					success = result.success, -- 2504
					code = _anon_func_11(result), -- 2505
					message = result.message, -- 2506
					requestId = requestId, -- 2507
					queueWaitSeconds = queueWaitSeconds, -- 2508
					interruptedUserRun = result.interruptedUserRun, -- 2509
					files = result.files, -- 2510
					frames = result.frames -- 2511
				} -- 2503
			end -- 2468
		end -- 2468
	end -- 2468
	return { -- 2465
		success = false, -- 2465
		message = "invalid call" -- 2465
	} -- 2465
end) -- 2465
HttpServer:postSchedule("/agent/command", function(req) -- 2513
	local releaseAgent = AgentHost.acquire() -- 2514
	local _ <close> = setmetatable({ }, { -- 2515
		__close = function() -- 2515
			return releaseAgent() -- 2515
		end -- 2515
	}) -- 2515
	do -- 2516
		local _type_0 = type(req) -- 2516
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2516
		if _tab_0 then -- 2516
			local body = req.body -- 2516
			if body ~= nil then -- 2516
				local projectRoot = body.projectRoot -- 2517
				if not getProjectSourceRoot(projectRoot) then -- 2518
					return { -- 2518
						success = false, -- 2518
						code = "INVALID_PROJECT", -- 2518
						message = "projectRoot must be an existing absolute directory" -- 2518
					} -- 2518
				end -- 2518
				local AgentValidation = require("Agent.Tool.Validation") -- 2519
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2520
				if not validated.success then -- 2521
					return { -- 2521
						success = false, -- 2521
						code = "INVALID_COMMAND", -- 2521
						message = validated.message -- 2521
					} -- 2521
				end -- 2521
				local input = validated.value -- 2522
				local AgentCommand = require("Agent.Tool.Command") -- 2523
				local result = nil -- 2524
				local failure = nil -- 2525
				local promise = AgentCommand.executeCommand({ -- 2527
					workDir = projectRoot, -- 2527
					mode = input.mode, -- 2528
					code = input.code, -- 2529
					command = input.command, -- 2530
					cwd = input.cwd, -- 2531
					timeoutSeconds = input.timeoutSeconds -- 2532
				}) -- 2526
				promise:addCallbacks((function(_, value) -- 2533
					result = value -- 2533
				end), (function(_, err) -- 2533
					failure = tostring(err) -- 2533
				end)) -- 2533
				wait(function() -- 2534
					return result ~= nil or failure ~= nil -- 2534
				end) -- 2534
				if failure then -- 2535
					return { -- 2535
						success = false, -- 2535
						code = "COMMAND_BRIDGE_FAILED", -- 2535
						message = failure -- 2535
					} -- 2535
				end -- 2535
				if not result.success then -- 2536
					result.code = "COMMAND_FAILED" -- 2537
				end -- 2536
				return result -- 2538
			end -- 2516
		end -- 2516
	end -- 2516
	return { -- 2513
		success = false, -- 2513
		code = "INVALID_COMMAND", -- 2513
		message = "invalid call" -- 2513
	} -- 2513
end) -- 2513
HttpServer:post("/run/show", function(req) -- 2540
	local Entry = require("Script.Dev.Entry") -- 2541
	local status = Entry.getCurrentEntryStatus() -- 2542
	if not (status.returnToEditor and status.runId == req.body.runId) then -- 2543
		return { -- 2543
			success = false -- 2543
		} -- 2543
	end -- 2543
	if App.webIDEEnabled then -- 2544
		emit("AppWebView", "/ide/hide", false) -- 2544
	end -- 2544
	return { -- 2545
		success = true -- 2545
	} -- 2545
end) -- 2540
HttpServer:postSchedule("/stop", function(req) -- 2547
	local Entry = require("Script.Dev.Entry") -- 2548
	if req.body and req.body.runId then -- 2549
		local status = Entry.getCurrentEntryStatus() -- 2550
		if not (status.running and status.runId == req.body.runId) then -- 2551
			return { -- 2551
				success = false -- 2551
			} -- 2551
		end -- 2551
	end -- 2549
	return { -- 2552
		success = Entry.stop() -- 2552
	} -- 2552
end) -- 2547
local minifyAsync -- 2554
minifyAsync = function(sourcePath, minifyPath) -- 2554
	if not Content:exist(sourcePath) then -- 2555
		return -- 2555
	end -- 2555
	local Entry = require("Script.Dev.Entry") -- 2556
	local errors = { } -- 2557
	local files = Entry.getAllFiles(sourcePath, { -- 2558
		"lua" -- 2558
	}, true) -- 2558
	do -- 2559
		local _accum_0 = { } -- 2559
		local _len_0 = 1 -- 2559
		for _index_0 = 1, #files do -- 2559
			local file = files[_index_0] -- 2559
			if file:sub(1, 1) ~= '.' then -- 2559
				_accum_0[_len_0] = file -- 2559
				_len_0 = _len_0 + 1 -- 2559
			end -- 2559
		end -- 2559
		files = _accum_0 -- 2559
	end -- 2559
	local paths -- 2560
	do -- 2560
		local _tbl_0 = { } -- 2560
		for _index_0 = 1, #files do -- 2560
			local file = files[_index_0] -- 2560
			_tbl_0[Path:getPath(file)] = true -- 2560
		end -- 2560
		paths = _tbl_0 -- 2560
	end -- 2560
	for path in pairs(paths) do -- 2561
		Content:mkdir(Path(minifyPath, path)) -- 2561
	end -- 2561
	local _ <close> = setmetatable({ }, { -- 2562
		__close = function() -- 2562
			package.loaded["luaminify.FormatMini"] = nil -- 2563
			package.loaded["luaminify.ParseLua"] = nil -- 2564
			package.loaded["luaminify.Scope"] = nil -- 2565
			package.loaded["luaminify.Util"] = nil -- 2566
		end -- 2562
	}) -- 2562
	local FormatMini -- 2567
	do -- 2567
		local _obj_0 = require("luaminify") -- 2567
		FormatMini = _obj_0.FormatMini -- 2567
	end -- 2567
	local fileCount = #files -- 2568
	local count = 0 -- 2569
	for _index_0 = 1, #files do -- 2570
		local file = files[_index_0] -- 2570
		thread(function() -- 2571
			local _ <close> = setmetatable({ }, { -- 2572
				__close = function() -- 2572
					count = count + 1 -- 2572
				end -- 2572
			}) -- 2572
			local input = Path(sourcePath, file) -- 2573
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2574
			if Content:exist(input) then -- 2575
				local sourceCodes = Content:loadAsync(input) -- 2576
				local res, err = FormatMini(sourceCodes) -- 2577
				if res then -- 2578
					Content:saveAsync(output, res) -- 2579
					return print("Minify " .. tostring(file)) -- 2580
				else -- 2582
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2582
				end -- 2578
			else -- 2584
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2584
			end -- 2575
		end) -- 2571
		sleep() -- 2585
	end -- 2570
	wait(function() -- 2586
		return count == fileCount -- 2586
	end) -- 2586
	if #errors > 0 then -- 2587
		print(table.concat(errors, '\n')) -- 2588
	end -- 2587
	print("Obfuscation done.") -- 2589
	return files -- 2590
end -- 2554
local zipping = false -- 2592
HttpServer:postSchedule("/zip", function(req) -- 2593
	do -- 2594
		local _type_0 = type(req) -- 2594
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2594
		if _tab_0 then -- 2594
			local path -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					path = _obj_0.path -- 2594
				end -- 2594
			end -- 2594
			local zipFile -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					zipFile = _obj_0.zipFile -- 2594
				end -- 2594
			end -- 2594
			local obfuscated -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					obfuscated = _obj_0.obfuscated -- 2594
				end -- 2594
			end -- 2594
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2594
				if zipping then -- 2595
					goto failed -- 2595
				end -- 2595
				zipping = true -- 2596
				local _ <close> = setmetatable({ }, { -- 2597
					__close = function() -- 2597
						zipping = false -- 2597
					end -- 2597
				}) -- 2597
				if not Content:exist(path) then -- 2598
					goto failed -- 2598
				end -- 2598
				Content:mkdir(Path:getPath(zipFile)) -- 2599
				if obfuscated then -- 2600
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2601
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2602
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2603
					Content:remove(scriptPath) -- 2604
					Content:remove(obfuscatedPath) -- 2605
					Content:remove(tempPath) -- 2606
					Content:mkdir(scriptPath) -- 2607
					Content:mkdir(obfuscatedPath) -- 2608
					Content:mkdir(tempPath) -- 2609
					if not Content:copyAsync(path, tempPath) then -- 2610
						goto failed -- 2610
					end -- 2610
					local Entry = require("Script.Dev.Entry") -- 2611
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2612
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2613
						"tl", -- 2613
						"yue", -- 2613
						"lua", -- 2613
						"ts", -- 2613
						"tsx", -- 2613
						"vs", -- 2613
						"bl", -- 2613
						"xml", -- 2613
						"wa", -- 2613
						"mod" -- 2613
					}, true) -- 2613
					for _index_0 = 1, #scriptFiles do -- 2614
						local file = scriptFiles[_index_0] -- 2614
						Content:remove(Path(tempPath, file)) -- 2615
					end -- 2614
					for _index_0 = 1, #luaFiles do -- 2616
						local file = luaFiles[_index_0] -- 2616
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2617
					end -- 2616
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2618
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2619
					end) then -- 2618
						goto failed -- 2618
					end -- 2618
					return { -- 2620
						success = true -- 2620
					} -- 2620
				else -- 2622
					local includeFile -- 2622
					includeFile = function(file) -- 2622
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2623
					end -- 2622
					do -- 2624
						local limits = req.body.previewLimits -- 2624
						if limits then -- 2624
							local count, total = 0, 0 -- 2625
							local _list_0 = Content:getAllFiles(path) -- 2626
							for _index_0 = 1, #_list_0 do -- 2626
								local file = _list_0[_index_0] -- 2626
								if not includeFile(file) then -- 2627
									goto _continue_0 -- 2627
								end -- 2627
								local size = Content:getAttr(Path(path, file)) or 0 -- 2628
								count = count + 1 -- 2629
								total = total + size -- 2630
								if count > limits.files or size > limits.single or total > limits.total then -- 2631
									return { -- 2632
										success = false, -- 2632
										limitExceeded = true -- 2632
									} -- 2632
								end -- 2631
								::_continue_0:: -- 2627
							end -- 2626
						end -- 2624
					end -- 2624
					return { -- 2633
						success = Content:zipAsync(path, zipFile, includeFile) -- 2633
					} -- 2633
				end -- 2600
			end -- 2594
		end -- 2594
	end -- 2594
	::failed:: -- 2634
	return { -- 2593
		success = false -- 2593
	} -- 2593
end) -- 2593
HttpServer:postSchedule("/unzip", function(req) -- 2636
	do -- 2637
		local _type_0 = type(req) -- 2637
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2637
		if _tab_0 then -- 2637
			local zipFile -- 2637
			do -- 2637
				local _obj_0 = req.body -- 2637
				local _type_1 = type(_obj_0) -- 2637
				if "table" == _type_1 or "userdata" == _type_1 then -- 2637
					zipFile = _obj_0.zipFile -- 2637
				end -- 2637
			end -- 2637
			local path -- 2637
			do -- 2637
				local _obj_0 = req.body -- 2637
				local _type_1 = type(_obj_0) -- 2637
				if "table" == _type_1 or "userdata" == _type_1 then -- 2637
					path = _obj_0.path -- 2637
				end -- 2637
			end -- 2637
			if zipFile ~= nil and path ~= nil then -- 2637
				return { -- 2638
					success = Content:unzipAsync(zipFile, path, function(file) -- 2638
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2639
					end) -- 2638
				} -- 2638
			end -- 2637
		end -- 2637
	end -- 2637
	return { -- 2636
		success = false -- 2636
	} -- 2636
end) -- 2636
HttpServer:post("/editing-info", function(req) -- 2641
	local Entry = require("Script.Dev.Entry") -- 2642
	local config = Entry.getConfig() -- 2643
	local _type_0 = type(req) -- 2644
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2644
	local _match_0 = false -- 2644
	if _tab_0 then -- 2644
		local editingInfo -- 2644
		do -- 2644
			local _obj_0 = req.body -- 2644
			local _type_1 = type(_obj_0) -- 2644
			if "table" == _type_1 or "userdata" == _type_1 then -- 2644
				editingInfo = _obj_0.editingInfo -- 2644
			end -- 2644
		end -- 2644
		if editingInfo ~= nil then -- 2644
			_match_0 = true -- 2644
			config.editingInfo = editingInfo -- 2645
			return { -- 2646
				success = true -- 2646
			} -- 2646
		end -- 2644
	end -- 2644
	if not _match_0 then -- 2644
		if not (config.editingInfo ~= nil) then -- 2648
			local folder -- 2649
			if App.locale:match('^zh') then -- 2649
				folder = 'zh-Hans' -- 2649
			else -- 2649
				folder = 'en' -- 2649
			end -- 2649
			config.editingInfo = json.encode({ -- 2651
				index = 0, -- 2651
				files = { -- 2653
					{ -- 2654
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2654
						title = "welcome.md" -- 2655
					} -- 2653
				} -- 2652
			}) -- 2650
		end -- 2648
		return { -- 2659
			success = true, -- 2659
			editingInfo = config.editingInfo -- 2659
		} -- 2659
	end -- 2644
end) -- 2641
HttpServer:post("/command", function(req) -- 2661
	do -- 2662
		local _type_0 = type(req) -- 2662
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2662
		if _tab_0 then -- 2662
			local code -- 2662
			do -- 2662
				local _obj_0 = req.body -- 2662
				local _type_1 = type(_obj_0) -- 2662
				if "table" == _type_1 or "userdata" == _type_1 then -- 2662
					code = _obj_0.code -- 2662
				end -- 2662
			end -- 2662
			local log -- 2662
			do -- 2662
				local _obj_0 = req.body -- 2662
				local _type_1 = type(_obj_0) -- 2662
				if "table" == _type_1 or "userdata" == _type_1 then -- 2662
					log = _obj_0.log -- 2662
				end -- 2662
			end -- 2662
			if code ~= nil and log ~= nil then -- 2662
				emit("AppCommand", code, log) -- 2663
				return { -- 2664
					success = true -- 2664
				} -- 2664
			end -- 2662
		end -- 2662
	end -- 2662
	return { -- 2661
		success = false -- 2661
	} -- 2661
end) -- 2661
HttpServer:post("/log/save", function() -- 2666
	local folder = ".download" -- 2667
	local fullLogFile = "dora_full_logs.txt" -- 2668
	local fullFolder = Path(Content.writablePath, folder) -- 2669
	Content:mkdir(fullFolder) -- 2670
	local logPath = Path(fullFolder, fullLogFile) -- 2671
	if App:saveLog(logPath) then -- 2672
		return { -- 2673
			success = true, -- 2673
			path = Path(folder, fullLogFile) -- 2673
		} -- 2673
	end -- 2672
	return { -- 2666
		success = false -- 2666
	} -- 2666
end) -- 2666
local tailLines -- 2675
tailLines = function(text, count) -- 2675
	local lines = { } -- 2676
	text = text:gsub("\r\n", "\n") -- 2677
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2678
		lines[#lines + 1] = line -- 2679
	end -- 2678
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2680
		table.remove(lines) -- 2681
	end -- 2680
	local start = math.max(1, #lines - count + 1) -- 2682
	local out = { } -- 2683
	for i = start, #lines do -- 2684
		out[#out + 1] = lines[i] -- 2685
	end -- 2684
	return table.concat(out, "\n") -- 2686
end -- 2675
HttpServer:post("/log", function(req) -- 2688
	local count = 100 -- 2689
	if req and req.body and req.body.count ~= nil then -- 2690
		count = req.body.count -- 2691
	end -- 2690
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2692
		return { -- 2693
			success = false, -- 2693
			message = "count must be a positive integer" -- 2693
		} -- 2693
	end -- 2692
	local folder = ".download" -- 2694
	local fullLogFile = "dora_full_logs.txt" -- 2695
	local fullFolder = Path(Content.writablePath, folder) -- 2696
	Content:mkdir(fullFolder) -- 2697
	local logPath = Path(fullFolder, fullLogFile) -- 2698
	if App:saveLog(logPath) then -- 2699
		local text = Content:load(logPath) -- 2700
		if text then -- 2701
			return { -- 2702
				success = true, -- 2702
				log = tailLines(text, count) -- 2702
			} -- 2702
		else -- 2704
			return { -- 2704
				success = false, -- 2704
				message = "failed to read log" -- 2704
			} -- 2704
		end -- 2701
	else -- 2706
		return { -- 2706
			success = false, -- 2706
			message = "failed to save log" -- 2706
		} -- 2706
	end -- 2699
	return { -- 2688
		success = false -- 2688
	} -- 2688
end) -- 2688
HttpServer:post("/yarn/check", function(req) -- 2708
	local yarncompile = require("yarncompile") -- 2709
	do -- 2710
		local _type_0 = type(req) -- 2710
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2710
		if _tab_0 then -- 2710
			local code -- 2710
			do -- 2710
				local _obj_0 = req.body -- 2710
				local _type_1 = type(_obj_0) -- 2710
				if "table" == _type_1 or "userdata" == _type_1 then -- 2710
					code = _obj_0.code -- 2710
				end -- 2710
			end -- 2710
			if code ~= nil then -- 2710
				local jsonObject = json.decode(code) -- 2711
				if jsonObject then -- 2711
					local errors = { } -- 2712
					local _list_0 = jsonObject.nodes -- 2713
					for _index_0 = 1, #_list_0 do -- 2713
						local node = _list_0[_index_0] -- 2713
						local title, body = node.title, node.body -- 2714
						local luaCode, err = yarncompile(body) -- 2715
						if not luaCode then -- 2715
							errors[#errors + 1] = title .. ":" .. err -- 2716
						end -- 2715
					end -- 2713
					return { -- 2717
						success = true, -- 2717
						syntaxError = table.concat(errors, "\n\n") -- 2717
					} -- 2717
				end -- 2711
			end -- 2710
		end -- 2710
	end -- 2710
	return { -- 2708
		success = false -- 2708
	} -- 2708
end) -- 2708
HttpServer:post("/yarn/check-file", function(req) -- 2719
	local yarncompile = require("yarncompile") -- 2720
	do -- 2721
		local _type_0 = type(req) -- 2721
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2721
		if _tab_0 then -- 2721
			local code -- 2721
			do -- 2721
				local _obj_0 = req.body -- 2721
				local _type_1 = type(_obj_0) -- 2721
				if "table" == _type_1 or "userdata" == _type_1 then -- 2721
					code = _obj_0.code -- 2721
				end -- 2721
			end -- 2721
			if code ~= nil then -- 2721
				local res, _, err = yarncompile(code, true) -- 2722
				if not res then -- 2722
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2723
					return { -- 2724
						success = false, -- 2724
						message = message, -- 2724
						line = line, -- 2724
						column = column, -- 2724
						node = node -- 2724
					} -- 2724
				end -- 2722
			end -- 2721
		end -- 2721
	end -- 2721
	return { -- 2719
		success = true -- 2719
	} -- 2719
end) -- 2719
getWaProjectDirFromFile = function(file) -- 2726
	local current -- 2727
	if Content:isdir(file) then -- 2727
		current = file -- 2727
	else -- 2727
		current = Path:getPath(file) -- 2727
	end -- 2727
	if current == "" then -- 2728
		return nil -- 2728
	end -- 2728
	repeat -- 2729
		local modPath = Path(current, "wa.mod") -- 2730
		if Content:exist(modPath) then -- 2731
			return current, modPath -- 2732
		end -- 2731
		local parent = Path:getPath(current) -- 2733
		if parent == "" or parent == current then -- 2734
			break -- 2734
		end -- 2734
		current = parent -- 2735
	until false -- 2729
	return nil -- 2737
end -- 2726
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2739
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
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2742
					if not Content:exist(sourceDoraPath) then -- 2743
						return { -- 2744
							success = false, -- 2744
							message = "missing dora template" -- 2744
						} -- 2744
					end -- 2743
					local targetVendorPath = Path(projDir, "vendor") -- 2745
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2746
					if not Content:exist(targetVendorPath) then -- 2747
						if not Content:mkdir(targetVendorPath) then -- 2748
							return { -- 2749
								success = false, -- 2749
								message = "failed to create vendor folder" -- 2749
							} -- 2749
						end -- 2748
					elseif not Content:isdir(targetVendorPath) then -- 2750
						return { -- 2751
							success = false, -- 2751
							message = "vendor path is not a folder" -- 2751
						} -- 2751
					end -- 2747
					if Content:exist(targetDoraPath) then -- 2752
						if not Content:remove(targetDoraPath) then -- 2753
							return { -- 2754
								success = false, -- 2754
								message = "failed to remove old dora" -- 2754
							} -- 2754
						end -- 2753
					end -- 2752
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2755
						return { -- 2756
							success = false, -- 2756
							message = "failed to copy dora" -- 2756
						} -- 2756
					end -- 2755
					return { -- 2757
						success = true -- 2757
					} -- 2757
				else -- 2759
					return { -- 2759
						success = false, -- 2759
						message = 'Wa file needs a project' -- 2759
					} -- 2759
				end -- 2741
			end -- 2740
		end -- 2740
	end -- 2740
	return { -- 2739
		success = false, -- 2739
		message = "invalid call" -- 2739
	} -- 2739
end) -- 2739
HttpServer:postSchedule("/wa/build", function(req) -- 2761
	do -- 2762
		local _type_0 = type(req) -- 2762
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2762
		if _tab_0 then -- 2762
			local path -- 2762
			do -- 2762
				local _obj_0 = req.body -- 2762
				local _type_1 = type(_obj_0) -- 2762
				if "table" == _type_1 or "userdata" == _type_1 then -- 2762
					path = _obj_0.path -- 2762
				end -- 2762
			end -- 2762
			if path ~= nil then -- 2762
				local projDir = getWaProjectDirFromFile(path) -- 2763
				if projDir then -- 2763
					local message = Wasm:buildWaAsync(projDir) -- 2764
					if message == "" then -- 2765
						return { -- 2766
							success = true -- 2766
						} -- 2766
					else -- 2768
						return { -- 2768
							success = false, -- 2768
							message = message -- 2768
						} -- 2768
					end -- 2765
				else -- 2770
					return { -- 2770
						success = false, -- 2770
						message = 'Wa file needs a project' -- 2770
					} -- 2770
				end -- 2763
			end -- 2762
		end -- 2762
	end -- 2762
	return { -- 2771
		success = false, -- 2771
		message = 'failed to build' -- 2771
	} -- 2771
end) -- 2761
HttpServer:postSchedule("/wa/format", function(req) -- 2773
	do -- 2774
		local _type_0 = type(req) -- 2774
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2774
		if _tab_0 then -- 2774
			local file -- 2774
			do -- 2774
				local _obj_0 = req.body -- 2774
				local _type_1 = type(_obj_0) -- 2774
				if "table" == _type_1 or "userdata" == _type_1 then -- 2774
					file = _obj_0.file -- 2774
				end -- 2774
			end -- 2774
			if file ~= nil then -- 2774
				local code = Wasm:formatWaAsync(file) -- 2775
				if code == "" then -- 2776
					return { -- 2777
						success = false -- 2777
					} -- 2777
				else -- 2779
					return { -- 2779
						success = true, -- 2779
						code = code -- 2779
					} -- 2779
				end -- 2776
			end -- 2774
		end -- 2774
	end -- 2774
	return { -- 2780
		success = false -- 2780
	} -- 2780
end) -- 2773
HttpServer:postSchedule("/wa/create", function(req) -- 2782
	do -- 2783
		local _type_0 = type(req) -- 2783
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2783
		if _tab_0 then -- 2783
			local path -- 2783
			do -- 2783
				local _obj_0 = req.body -- 2783
				local _type_1 = type(_obj_0) -- 2783
				if "table" == _type_1 or "userdata" == _type_1 then -- 2783
					path = _obj_0.path -- 2783
				end -- 2783
			end -- 2783
			if path ~= nil then -- 2783
				if not Content:exist(Path:getPath(path)) then -- 2784
					return { -- 2785
						success = false, -- 2785
						message = "target path not existed" -- 2785
					} -- 2785
				end -- 2784
				if Content:exist(path) then -- 2786
					return { -- 2787
						success = false, -- 2787
						message = "target project folder existed" -- 2787
					} -- 2787
				end -- 2786
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2788
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2789
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2790
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2791
					return { -- 2794
						success = false, -- 2794
						message = "missing template project" -- 2794
					} -- 2794
				end -- 2791
				if not Content:mkdir(path) then -- 2795
					return { -- 2796
						success = false, -- 2796
						message = "failed to create project folder" -- 2796
					} -- 2796
				end -- 2795
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2797
					Content:remove(path) -- 2798
					return { -- 2799
						success = false, -- 2799
						message = "failed to copy template" -- 2799
					} -- 2799
				end -- 2797
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2800
					Content:remove(path) -- 2801
					return { -- 2802
						success = false, -- 2802
						message = "failed to copy template" -- 2802
					} -- 2802
				end -- 2800
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2803
					Content:remove(path) -- 2804
					return { -- 2805
						success = false, -- 2805
						message = "failed to copy template" -- 2805
					} -- 2805
				end -- 2803
				return { -- 2806
					success = true -- 2806
				} -- 2806
			end -- 2783
		end -- 2783
	end -- 2783
	return { -- 2782
		success = false, -- 2782
		message = "invalid call" -- 2782
	} -- 2782
end) -- 2782
local tsSnapshotGlobs = { -- 2809
	"**/*.ts", -- 2809
	"**/*.tsx", -- 2810
	"**/*.lua", -- 2811
	"!**/.*/**", -- 2812
	"!**/node_modules/**", -- 2813
	"!**/CMakeFiles/**" -- 2814
} -- 2808
local compilerDeclarationRoot -- 2816
compilerDeclarationRoot = function() -- 2816
	local locale -- 2817
	if App.locale:match('^zh') then -- 2817
		locale = 'zh-Hans' -- 2817
	else -- 2817
		locale = 'en' -- 2817
	end -- 2817
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2818
end -- 2816
local compilerDefaultLib -- 2820
compilerDefaultLib = function() -- 2820
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2820
end -- 2820
local _anon_func_12 = function(file) -- 2857
	local _val_0 = Path:getExt(file) -- 2857
	return "ts" == _val_0 or "tsx" == _val_0 -- 2857
end -- 2857
local collectTSVirtualFiles -- 2822
collectTSVirtualFiles = function(sourceRoot) -- 2822
	local files = { } -- 2823
	local seen = { } -- 2824
	local loaded = { } -- 2825
	local sliceStarted = App.runningTime -- 2828
	local addFile -- 2829
	addFile = function(file, moduleName, virtualFile) -- 2829
		if moduleName == nil then -- 2829
			moduleName = nil -- 2829
		end -- 2829
		if virtualFile == nil then -- 2829
			virtualFile = nil -- 2829
		end -- 2829
		local targetFile = virtualFile or file -- 2830
		do -- 2831
			local entry = seen[targetFile] -- 2831
			if entry then -- 2831
				if moduleName and moduleName ~= "" then -- 2832
					entry.moduleName = moduleName -- 2832
				end -- 2832
				return -- 2833
			end -- 2831
		end -- 2831
		if App.runningTime - sliceStarted >= 0.004 then -- 2834
			sleep() -- 2835
			sliceStarted = App.runningTime -- 2836
		end -- 2834
		if loaded[file] == nil then -- 2837
			loaded[file] = Content:load(file) or false -- 2838
		end -- 2837
		local content = loaded[file] -- 2839
		if content then -- 2839
			local entry = { -- 2840
				file = targetFile, -- 2840
				content = content -- 2840
			} -- 2840
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2841
				entry.sourcePath = file -- 2841
			end -- 2841
			if moduleName and moduleName ~= "" then -- 2842
				entry.moduleName = moduleName -- 2842
			end -- 2842
			seen[targetFile] = entry -- 2843
			files[#files + 1] = entry -- 2844
		end -- 2839
	end -- 2829
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2845
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2846
		local builtinPrefix -- 2848
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2848
			builtinPrefix = "Script/" -- 2849
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2850
			builtinPrefix = "" -- 2851
		else -- 2853
			builtinPrefix = nil -- 2853
		end -- 2848
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2854
		for _index_0 = 1, #_list_0 do -- 2854
			local subFile = _list_0[_index_0] -- 2854
			local file = Path(sourceRoot, subFile) -- 2855
			local moduleName = nil -- 2856
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2857
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2858
				if relative then -- 2858
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2859
				end -- 2858
			end -- 2857
			addFile(file, moduleName) -- 2860
		end -- 2854
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2861
		if Content:isdir(libraryRoot) then -- 2862
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2863
			for _index_0 = 1, #_list_1 do -- 2863
				local subFile = _list_1[_index_0] -- 2863
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2864
			end -- 2863
		end -- 2862
	end -- 2845
	local _list_0 = { -- 2865
		"Dev", -- 2865
		"Tools" -- 2865
	} -- 2865
	for _index_0 = 1, #_list_0 do -- 2865
		local namespace = _list_0[_index_0] -- 2865
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2866
		if Content:isdir(builtinRoot) then -- 2867
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2868
			for _index_1 = 1, #_list_1 do -- 2868
				local subFile = _list_1[_index_1] -- 2868
				local file = Path(builtinRoot, subFile) -- 2869
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2870
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2871
			end -- 2868
		end -- 2867
	end -- 2865
	local declarationRoot = compilerDeclarationRoot() -- 2872
	local _list_1 = Content:getFiles(declarationRoot) -- 2873
	for _index_0 = 1, #_list_1 do -- 2873
		local file = _list_1[_index_0] -- 2873
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2874
			local fullPath = Path(declarationRoot, file) -- 2875
			local moduleName = Path:getName(Path:getName(file)) -- 2876
			addFile(fullPath, moduleName) -- 2877
		end -- 2874
	end -- 2873
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2878
	local lualibBundleTarget -- 2879
	if sourceRoot then -- 2879
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2879
	else -- 2879
		lualibBundleTarget = "lualib_bundle.lua" -- 2879
	end -- 2879
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2880
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2881
	local _list_2 = Content:getFiles(lualibRoot) -- 2882
	for _index_0 = 1, #_list_2 do -- 2882
		local file = _list_2[_index_0] -- 2882
		if Path:getExt(file) == "lua" then -- 2883
			local virtualFile -- 2884
			if sourceRoot then -- 2884
				virtualFile = Path(sourceRoot, "lualib", file) -- 2884
			else -- 2884
				virtualFile = Path("lualib", file) -- 2884
			end -- 2884
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2885
		end -- 2883
	end -- 2882
	return files -- 2886
end -- 2822
local supportsCompilerWebView -- 2888
supportsCompilerWebView = function() -- 2888
	local _val_0 = App.platform -- 2888
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2888
end -- 2888
local projectCompilerScriptRoot -- 2889
projectCompilerScriptRoot = function(sourceRoot) -- 2889
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2890
		return nil -- 2890
	end -- 2890
	return GetProjectScriptRoot(sourceRoot) -- 2891
end -- 2889
local _anon_func_13 = function(file) -- 2895
	local _val_0 = Path:getExt(file) -- 2895
	return "ts" == _val_0 or "tsx" == _val_0 -- 2895
end -- 2895
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2893
	do -- 2894
		local _type_0 = type(req) -- 2894
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2894
		if _tab_0 then -- 2894
			local file -- 2894
			do -- 2894
				local _obj_0 = req.body -- 2894
				local _type_1 = type(_obj_0) -- 2894
				if "table" == _type_1 or "userdata" == _type_1 then -- 2894
					file = _obj_0.file -- 2894
				end -- 2894
			end -- 2894
			if file ~= nil then -- 2894
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2895
					return invalidArguments -- 2895
				end -- 2895
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2896
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2897
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2898
					return invalidArguments -- 2898
				end -- 2898
				return { -- 2900
					success = true, -- 2900
					projectRoot = snapshotRoot, -- 2901
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2902
					files = collectTSVirtualFiles(snapshotRoot), -- 2903
					assetPath = Content.assetPath, -- 2904
					defaultLibFileName = compilerDefaultLib() -- 2905
				} -- 2899
			end -- 2894
		end -- 2894
	end -- 2894
	return invalidArguments -- 2893
end) -- 2893
local webIDECompilerReady = false -- 2907
local webIDEConnectionGeneration = 0 -- 2908
local tsProbeId = 0 -- 2909
local probeWebIDECompiler -- 2911
probeWebIDECompiler = function(isCancelled) -- 2911
	if HttpServer.wsConnectionCount == 0 then -- 2912
		return false -- 2912
	end -- 2912
	tsProbeId = tsProbeId + 1 -- 2913
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2914
	local generation = webIDEConnectionGeneration -- 2915
	local done, ready = false, false -- 2916
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2917
	local listener = Node() -- 2918
	listener:gslot("AppWS", function(event) -- 2919
		if event.type == "Receive" then -- 2920
			local res = json.decode(event.msg) -- 2921
			if res then -- 2921
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2922
					responses = responses + 1 -- 2923
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2924
					done = ready or responses >= expectedResponses -- 2925
				end -- 2922
			end -- 2921
		end -- 2920
	end) -- 2919
	emit("AppWS", "Send", json.encode({ -- 2926
		name = "TranspileTSProbe", -- 2926
		id = requestId -- 2926
	})) -- 2926
	local deadline = App.runningTime + 5 -- 2927
	wait(function() -- 2928
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2928
	end) -- 2928
	listener:removeFromParent() -- 2929
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2930
	if generation == webIDEConnectionGeneration then -- 2931
		webIDECompilerReady = ready -- 2931
	end -- 2931
	return ready -- 2932
end -- 2911
local compilerConnectionListener = Node() -- 2934
compilerConnectionListener:addTo(Director.systemUI) -- 2936
local _anon_func_14 = function(event) -- 2938
	local _val_0 = event.type -- 2938
	return "Open" == _val_0 or "Close" == _val_0 -- 2938
end -- 2938
compilerConnectionListener:gslot("AppWS", function(event) -- 2937
	if _anon_func_14(event) then -- 2938
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2939
		webIDECompilerReady = false -- 2940
		if HttpServer.wsConnectionCount > 0 then -- 2941
			return thread(function() -- 2942
				return probeWebIDECompiler() -- 2942
			end) -- 2942
		end -- 2941
	end -- 2938
end) -- 2937
local _anon_func_15 = function(res) -- 3010
	if res.success then -- 3010
		return "tool" -- 3010
	else -- 3010
		return res.failureKind -- 3010
	end -- 3010
end -- 3010
local transpileTSFileWithWebIDE -- 2944
do -- 2944
	local tsBuildRequestId = 0 -- 2945
	local webIDECompilerJobs = { } -- 2946
	local snapshotIds = setmetatable({ }, { -- 2947
		__mode = "k" -- 2947
	}) -- 2947
	local previousSnapshot = nil -- 2948
	local packFiles -- 2949
	packFiles = function(files, base) -- 2949
		local contents, contentIds, entries = { }, { }, { } -- 2950
		for _index_0 = 1, #files do -- 2951
			local entry = files[_index_0] -- 2951
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2952
			if base and base[file] == content then -- 2953
				entries[#entries + 1] = { -- 2954
					file = file, -- 2954
					moduleName = moduleName, -- 2954
					sourcePath = sourcePath, -- 2954
					unchanged = true -- 2954
				} -- 2954
				goto _continue_0 -- 2955
			end -- 2953
			local index = contentIds[content] -- 2956
			if not index then -- 2957
				index = #contents + 1 -- 2958
				contents[index] = content -- 2959
				contentIds[content] = index -- 2960
			end -- 2957
			entries[#entries + 1] = { -- 2961
				file = file, -- 2961
				moduleName = moduleName, -- 2961
				sourcePath = sourcePath, -- 2961
				index = index -- 2961
			} -- 2961
			::_continue_0:: -- 2952
		end -- 2951
		return { -- 2962
			contents = contents, -- 2962
			entries = entries -- 2962
		} -- 2962
	end -- 2949
	HttpServer:post("/ts/compiler-job", function(req) -- 2964
		do -- 2965
			local _type_0 = type(req) -- 2965
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2965
			if _tab_0 then -- 2965
				local id -- 2965
				do -- 2965
					local _obj_0 = req.body -- 2965
					local _type_1 = type(_obj_0) -- 2965
					if "table" == _type_1 or "userdata" == _type_1 then -- 2965
						id = _obj_0.id -- 2965
					end -- 2965
				end -- 2965
				if id ~= nil then -- 2965
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2966
					if job then -- 2966
						if not (req.body.packed == true) then -- 2967
							return job -- 2967
						end -- 2967
						local response = { } -- 2968
						for key, value in pairs(job) do -- 2969
							if not (key == "files") then -- 2970
								response[key] = value -- 2970
							end -- 2970
						end -- 2969
						local base = nil -- 2971
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2972
							base = previousSnapshot -- 2973
						end -- 2972
						response.packedFiles = packFiles(job.files, base and base.files) -- 2974
						response.packedFiles.baseId = base and base.id -- 2975
						local byPath = { } -- 2976
						local _list_0 = job.files -- 2977
						for _index_0 = 1, #_list_0 do -- 2977
							local entry = _list_0[_index_0] -- 2977
							byPath[entry.file] = entry.content -- 2978
						end -- 2977
						previousSnapshot = { -- 2979
							id = snapshotIds[job.files], -- 2979
							root = job.projectRoot, -- 2979
							files = byPath -- 2979
						} -- 2979
						return response -- 2980
					end -- 2966
				end -- 2965
			end -- 2965
		end -- 2965
		return { -- 2964
			success = false, -- 2964
			message = "TypeScript compiler job expired" -- 2964
		} -- 2964
	end) -- 2964
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2981
		if not probeWebIDECompiler(isCancelled) then -- 2982
			if isCancelled and isCancelled() then -- 2983
				return { -- 2984
					success = false, -- 2984
					file = file, -- 2984
					message = "build canceled", -- 2984
					interrupted = true -- 2984
				} -- 2984
			end -- 2983
			return { -- 2985
				success = false, -- 2985
				file = file, -- 2985
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2985
				failureKind = "tool" -- 2985
			} -- 2985
		end -- 2982
		tsBuildRequestId = tsBuildRequestId + 1 -- 2986
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2987
		snapshotIds[files] = snapshotIds[files] or requestId -- 2988
		local done = false -- 2989
		local result = nil -- 2990
		local phase = "receiving the source snapshot" -- 2991
		local deadline = App.runningTime + 90 -- 2992
		webIDECompilerJobs[requestId] = { -- 2993
			success = true, -- 2993
			file = file, -- 2993
			content = content, -- 2993
			projectRoot = sourceRoot, -- 2993
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2993
			files = files, -- 2993
			assetPath = Content.assetPath, -- 2993
			defaultLibFileName = compilerDefaultLib() -- 2993
		} -- 2993
		local _ <close> = setmetatable({ }, { -- 2994
			__close = function() -- 2994
				webIDECompilerJobs[requestId] = nil -- 2994
			end -- 2994
		}) -- 2994
		local listener = Node() -- 2995
		listener:gslot("AppWS", function(event) -- 2996
			if event.type == "Receive" then -- 2997
				local res = json.decode(event.msg) -- 2998
				if res then -- 2998
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2999
						phase = "compiling TypeScript" -- 3000
						deadline = App.runningTime + 30 -- 3001
					end -- 2999
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3002
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3003
							local luaFile = Path:replaceExt(file, "lua") -- 3004
							if Content:save(luaFile, res.luaCode) then -- 3005
								result = { -- 3006
									success = true, -- 3006
									file = file -- 3006
								} -- 3006
							else -- 3008
								result = { -- 3008
									success = false, -- 3008
									file = file, -- 3008
									message = "failed to save " .. tostring(luaFile) -- 3008
								} -- 3008
							end -- 3005
						else -- 3010
							result = { -- 3010
								success = false, -- 3010
								file = file, -- 3010
								message = res.message or "Compiler returned no Lua output", -- 3010
								failureKind = _anon_func_15(res) -- 3010
							} -- 3010
						end -- 3003
						done = true -- 3011
					end -- 3002
				end -- 2998
			end -- 2997
		end) -- 2996
		emit("AppWS", "Send", json.encode({ -- 3012
			name = "TranspileTS", -- 3012
			id = requestId, -- 3012
			snapshotViaHttp = true, -- 3012
			snapshotId = snapshotIds[files], -- 3012
			file = file -- 3012
		})) -- 3012
		wait(function() -- 3013
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3013
		end) -- 3013
		listener:removeFromParent() -- 3014
		if not done then -- 3015
			webIDECompilerReady = false -- 3016
			if isCancelled and isCancelled() then -- 3017
				return { -- 3018
					success = false, -- 3018
					file = file, -- 3018
					message = "build canceled", -- 3018
					interrupted = true -- 3018
				} -- 3018
			end -- 3017
			local message -- 3019
			if HttpServer.wsConnectionCount == 0 then -- 3019
				message = "Web IDE disconnected during TypeScript build" -- 3020
			else -- 3022
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3022
			end -- 3019
			return { -- 3023
				success = false, -- 3023
				file = file, -- 3023
				message = message, -- 3023
				failureKind = "tool" -- 3023
			} -- 3023
		end -- 3015
		return result -- 3024
	end -- 2981
end -- 2944
local compilerReadyTimeout <const> = 15 -- 3026
local compilerBuildTimeout <const> = 30 -- 3027
local compilerIdleCloseSeconds <const> = 8 -- 3028
local compilerReady = false -- 3029
local compilerRequested = false -- 3030
local compilerFailure = nil -- 3031
local compilerUsers = 0 -- 3032
local compilerCloseGeneration = 0 -- 3033
local compilerJobId = 0 -- 3034
local compilerJobs = { } -- 3035
local compilerResults = { } -- 3036
local compilerInFlight = { } -- 3037
HttpServer:post("/compiler/ready", function() -- 3039
	if not compilerRequested then -- 3040
		return { -- 3040
			success = false -- 3040
		} -- 3040
	end -- 3040
	compilerReady = true -- 3041
	return { -- 3042
		success = true -- 3042
	} -- 3042
end) -- 3039
HttpServer:post("/compiler/failure", function(req) -- 3044
	if not compilerRequested then -- 3045
		return { -- 3045
			success = false -- 3045
		} -- 3045
	end -- 3045
	do -- 3046
		local _type_0 = type(req) -- 3046
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3046
		if _tab_0 then -- 3046
			local message -- 3046
			do -- 3046
				local _obj_0 = req.body -- 3046
				local _type_1 = type(_obj_0) -- 3046
				if "table" == _type_1 or "userdata" == _type_1 then -- 3046
					message = _obj_0.message -- 3046
				end -- 3046
			end -- 3046
			if message ~= nil then -- 3046
				if type(message) == "string" then -- 3047
					compilerFailure = message -- 3048
					compilerReady = false -- 3049
					return { -- 3050
						success = true -- 3050
					} -- 3050
				end -- 3047
			end -- 3046
		end -- 3046
	end -- 3046
	return { -- 3044
		success = false -- 3044
	} -- 3044
end) -- 3044
HttpServer:postSchedule("/compiler/poll", function() -- 3052
	if not compilerRequested then -- 3053
		return { -- 3053
			success = false -- 3053
		} -- 3053
	end -- 3053
	compilerReady = true -- 3054
	local deadline = App.runningTime + 5 -- 3055
	wait(function() -- 3056
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3056
	end) -- 3056
	if not (compilerRequested and not compilerFailure) then -- 3057
		return { -- 3057
			success = false -- 3057
		} -- 3057
	end -- 3057
	local job = table.remove(compilerJobs, 1) -- 3058
	if job then -- 3059
		compilerInFlight[job.id] = true -- 3060
	end -- 3059
	return { -- 3061
		success = true, -- 3061
		job = job -- 3061
	} -- 3061
end) -- 3052
HttpServer:post("/compiler/result", function(req) -- 3063
	do -- 3064
		local _type_0 = type(req) -- 3064
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3064
		if _tab_0 then -- 3064
			local body = req.body -- 3064
			if body ~= nil then -- 3064
				local id = body.id -- 3065
				if not (id and compilerInFlight[id]) then -- 3066
					return { -- 3066
						success = false, -- 3066
						message = "invalid compiler job" -- 3066
					} -- 3066
				end -- 3066
				compilerInFlight[id] = nil -- 3067
				compilerResults[id] = body -- 3068
				return { -- 3069
					success = true -- 3069
				} -- 3069
			end -- 3064
		end -- 3064
	end -- 3064
	return { -- 3063
		success = false -- 3063
	} -- 3063
end) -- 3063
local acquireCompiler -- 3071
acquireCompiler = function() -- 3071
	compilerUsers = compilerUsers + 1 -- 3072
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3073
	if not compilerRequested then -- 3074
		compilerRequested = true -- 3075
		compilerReady = false -- 3076
		compilerFailure = nil -- 3077
		return emit("AppWebView", "/compiler.html", true) -- 3078
	end -- 3074
end -- 3071
local releaseCompiler -- 3080
releaseCompiler = function() -- 3080
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3081
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3082
	if not (compilerUsers == 0) then -- 3083
		return -- 3083
	end -- 3083
	local closeGeneration = compilerCloseGeneration -- 3084
	return thread(function() -- 3085
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3086
		wait(function() -- 3087
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3088
		end) -- 3087
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3093
			compilerRequested = false -- 3094
			compilerReady = false -- 3095
			return emit("AppWebView", "/compiler.html", false) -- 3096
		end -- 3093
	end) -- 3085
end -- 3080
local removeCompilerJob -- 3098
removeCompilerJob = function(id) -- 3098
	for index = #compilerJobs, 1, -1 do -- 3099
		if compilerJobs[index].id == id then -- 3100
			table.remove(compilerJobs, index) -- 3101
		end -- 3100
	end -- 3099
	compilerInFlight[id] = nil -- 3102
	compilerResults[id] = nil -- 3103
end -- 3098
local transpileTSFileWithCompiler -- 3105
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3105
	acquireCompiler() -- 3106
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3107
	wait(function() -- 3108
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3108
	end) -- 3108
	if not compilerReady then -- 3109
		releaseCompiler() -- 3110
		if isCancelled and isCancelled() then -- 3111
			return { -- 3112
				success = false, -- 3112
				file = file, -- 3112
				message = "build canceled", -- 3112
				interrupted = true -- 3112
			} -- 3112
		end -- 3111
		return { -- 3113
			success = false, -- 3113
			file = file, -- 3113
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3113
			failureKind = "tool" -- 3113
		} -- 3113
	end -- 3109
	compilerJobId = compilerJobId + 1 -- 3114
	local jobId = compilerJobId -- 3115
	compilerJobs[#compilerJobs + 1] = { -- 3117
		id = jobId, -- 3117
		file = file, -- 3118
		content = content, -- 3119
		projectRoot = sourceRoot, -- 3120
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3121
		files = files, -- 3122
		assetPath = Content.assetPath, -- 3123
		defaultLibFileName = compilerDefaultLib() -- 3124
	} -- 3116
	local deadline = App.runningTime + compilerBuildTimeout -- 3125
	wait(function() -- 3126
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3126
	end) -- 3126
	local response = compilerResults[jobId] -- 3127
	removeCompilerJob(jobId) -- 3128
	releaseCompiler() -- 3129
	if not response then -- 3130
		if isCancelled and isCancelled() then -- 3131
			return { -- 3132
				success = false, -- 3132
				file = file, -- 3132
				message = "build canceled", -- 3132
				interrupted = true -- 3132
			} -- 3132
		end -- 3131
		return { -- 3133
			success = false, -- 3133
			file = file, -- 3133
			message = compilerFailure or "TypeScript transpile timed out", -- 3133
			failureKind = "tool" -- 3133
		} -- 3133
	end -- 3130
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3134
		local luaFile = Path:replaceExt(file, "lua") -- 3135
		if Content:save(luaFile, response.luaCode) then -- 3136
			return { -- 3137
				success = true, -- 3137
				file = file -- 3137
			} -- 3137
		end -- 3136
		return { -- 3138
			success = false, -- 3138
			file = file, -- 3138
			message = "failed to save " .. tostring(luaFile) -- 3138
		} -- 3138
	end -- 3134
	return { -- 3139
		success = false, -- 3139
		file = file, -- 3139
		message = response.message or "TypeScript transpile failed" -- 3139
	} -- 3139
end -- 3105
local compilerFailureListener = Node() -- 3141
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3142
	compilerFailure = message -- 3143
	compilerReady = false -- 3144
end) -- 3142
local transpileTSFile -- 3146
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3146
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3147
	files = files or collectTSVirtualFiles(sourceRoot) -- 3148
	if HttpServer.wsConnectionCount > 0 then -- 3149
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3150
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3151
			return result -- 3151
		end -- 3151
		webIDECompilerReady = false -- 3152
	end -- 3149
	if supportsCompilerWebView() then -- 3153
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3154
	end -- 3153
	return { -- 3155
		success = false, -- 3155
		file = file, -- 3155
		message = "Web IDE compiler not connected", -- 3155
		failureKind = "tool" -- 3155
	} -- 3155
end -- 3146
local buildTypeScriptFiles -- 3157
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3157
	local messages = { } -- 3158
	local recordResult -- 3159
	recordResult = function(result) -- 3159
		messages[#messages + 1] = result -- 3160
		if onResult then -- 3161
			return onResult(result) -- 3161
		end -- 3161
	end -- 3159
	local fileData = { } -- 3162
	for _index_0 = 1, #files do -- 3163
		local file = files[_index_0] -- 3163
		if "d" == Path:getExt(Path:getName(file)) then -- 3164
			goto _continue_0 -- 3164
		end -- 3164
		local content = Content:load(file) -- 3165
		if content then -- 3165
			if content:match("^%s*<%?xml") then -- 3166
				goto _continue_0 -- 3166
			end -- 3166
			fileData[file] = content -- 3167
			emit("AppWS", "Send", json.encode({ -- 3168
				name = "UpdateFile", -- 3168
				file = file, -- 3168
				exists = true, -- 3168
				content = content, -- 3168
				projectRoot = sourceRoot -- 3168
			})) -- 3168
		else -- 3170
			recordResult({ -- 3170
				success = false, -- 3170
				file = file, -- 3170
				message = "failed to read file" -- 3170
			}) -- 3170
		end -- 3165
		::_continue_0:: -- 3164
	end -- 3163
	if next(fileData) then -- 3171
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3172
		for file, content in pairs(fileData) do -- 3173
			if isCancelled and isCancelled() then -- 3174
				break -- 3174
			end -- 3174
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3175
		end -- 3173
	end -- 3171
	return messages -- 3176
end -- 3157
local _anon_func_16 = function(message, title) -- 3185
	if message then -- 3185
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3185
	else -- 3185
		return "Failed to build " .. tostring(title) -- 3185
	end -- 3185
end -- 3185
local logTypeScriptBuildResult -- 3178
logTypeScriptBuildResult = function(result) -- 3178
	local file = result.file -- 3179
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3180
	if result.success then -- 3181
		return Log("Info", "Built " .. tostring(title)) -- 3182
	else -- 3184
		local message = result.message -- 3184
		return Log("Error", _anon_func_16(message, title)) -- 3185
	end -- 3181
end -- 3178
local buildTypeScriptBatchWithLog -- 3187
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3187
	if #files == 0 then -- 3188
		return { } -- 3188
	end -- 3188
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3189
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3190
end -- 3187
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3204
	if isDir then -- 3204
		return path -- 3204
	else -- 3204
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3204
	end -- 3204
end -- 3204
local _anon_func_18 = function(path) -- 3207
	local _val_0 = Path:getExt(path) -- 3207
	return "ts" == _val_0 or "tsx" == _val_0 -- 3207
end -- 3207
local _anon_func_19 = function(file) -- 3212
	local _val_0 = Path:getExt(file) -- 3212
	return "ts" == _val_0 or "tsx" == _val_0 -- 3212
end -- 3212
local _anon_func_20 = function(file) -- 3218
	local _val_0 = Path:getExt(file) -- 3218
	return "ts" == _val_0 or "tsx" == _val_0 -- 3218
end -- 3218
HttpServer:postSchedule("/ts/build", function(req) -- 3192
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3193
	local buildSucceeded = false -- 3194
	local _ <close> = setmetatable({ }, { -- 3195
		__close = function() -- 3195
			return finishUpdate(buildSucceeded) -- 3195
		end -- 3195
	}) -- 3195
	do -- 3196
		local _type_0 = type(req) -- 3196
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3196
		if _tab_0 then -- 3196
			local path -- 3196
			do -- 3196
				local _obj_0 = req.body -- 3196
				local _type_1 = type(_obj_0) -- 3196
				if "table" == _type_1 or "userdata" == _type_1 then -- 3196
					path = _obj_0.path -- 3196
				end -- 3196
			end -- 3196
			if path ~= nil then -- 3196
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3197
					return { -- 3198
						success = false, -- 3198
						message = "Web IDE not connected" -- 3198
					} -- 3198
				end -- 3197
				local projectRoot = req.body.projectRoot -- 3199
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3200
				if not Content:exist(path) then -- 3201
					return { -- 3202
						success = false, -- 3202
						message = "path not existed" -- 3202
					} -- 3202
				end -- 3201
				local isDir = Content:isdir(path) -- 3203
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3204
				local messages = { } -- 3205
				if not isDir then -- 3206
					if not (_anon_func_18(path)) then -- 3207
						return { -- 3207
							success = false, -- 3207
							message = "expecting a TypeScript file" -- 3207
						} -- 3207
					end -- 3207
					messages = buildTypeScriptFiles({ -- 3208
						path -- 3208
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3208
				else -- 3209
					local selected = req.body.files -- 3209
					if selected then -- 3209
						if not (type(selected) == "table") then -- 3210
							return { -- 3210
								success = false, -- 3210
								message = "invalid TypeScript targets" -- 3210
							} -- 3210
						end -- 3210
						for _index_0 = 1, #selected do -- 3211
							local file = selected[_index_0] -- 3211
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3212
								return { -- 3213
									success = false, -- 3213
									message = "TypeScript target must be inside the build directory" -- 3213
								} -- 3213
							end -- 3212
						end -- 3211
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3214
					else -- 3216
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3216
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3217
							"!**/.*/**" -- 3217
						}) -- 3217
						for _index_0 = 1, #_list_0 do -- 3217
							local unit = _list_0[_index_0] -- 3217
							local files -- 3218
							do -- 3218
								local _accum_0 = { } -- 3218
								local _len_0 = 1 -- 3218
								local _list_1 = unit.files -- 3218
								for _index_1 = 1, #_list_1 do -- 3218
									local file = _list_1[_index_1] -- 3218
									if _anon_func_20(file) then -- 3218
										_accum_0[_len_0] = file -- 3218
										_len_0 = _len_0 + 1 -- 3218
									end -- 3218
								end -- 3218
								files = _accum_0 -- 3218
							end -- 3218
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3219
							for _index_1 = 1, #_list_1 do -- 3219
								local result = _list_1[_index_1] -- 3219
								messages[#messages + 1] = result -- 3220
							end -- 3219
						end -- 3217
					end -- 3209
				end -- 3206
				local success = true -- 3221
				for _index_0 = 1, #messages do -- 3222
					local item = messages[_index_0] -- 3222
					if not item.success then -- 3223
						success = false -- 3224
					end -- 3223
				end -- 3222
				local message = nil -- 3225
				if not success then -- 3226
					message = "TypeScript compilation failed" -- 3226
				end -- 3226
				buildSucceeded = success -- 3227
				return { -- 3228
					success = success, -- 3228
					messages = messages, -- 3228
					message = message -- 3228
				} -- 3228
			end -- 3196
		end -- 3196
	end -- 3196
	return { -- 3192
		success = false -- 3192
	} -- 3192
end) -- 3192
HttpServer:post("/download", function(req) -- 3230
	do -- 3231
		local _type_0 = type(req) -- 3231
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3231
		if _tab_0 then -- 3231
			local url -- 3231
			do -- 3231
				local _obj_0 = req.body -- 3231
				local _type_1 = type(_obj_0) -- 3231
				if "table" == _type_1 or "userdata" == _type_1 then -- 3231
					url = _obj_0.url -- 3231
				end -- 3231
			end -- 3231
			local target -- 3231
			do -- 3231
				local _obj_0 = req.body -- 3231
				local _type_1 = type(_obj_0) -- 3231
				if "table" == _type_1 or "userdata" == _type_1 then -- 3231
					target = _obj_0.target -- 3231
				end -- 3231
			end -- 3231
			if url ~= nil and target ~= nil then -- 3231
				local Entry = require("Script.Dev.Entry") -- 3232
				Entry.downloadFile(url, target) -- 3233
				return { -- 3234
					success = true -- 3234
				} -- 3234
			end -- 3231
		end -- 3231
	end -- 3231
	return { -- 3230
		success = false -- 3230
	} -- 3230
end) -- 3230
local isDesktopPlatform -- 3236
isDesktopPlatform = function() -- 3236
	local _val_0 = App.platform -- 3237
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3237
end -- 3236
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3239
local nativeIDEListener = Node() -- 3240
nativeIDEListener:addTo(Director.systemUI) -- 3241
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3242
	nativeIDEState, nativeIDEMessage = state, message -- 3243
end) -- 3242
local _anon_func_21 = function() -- 3246
	local _val_0 = App.platform -- 3246
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3246
end -- 3246
HttpServer:post("/ide", function(req) -- 3245
	if not (_anon_func_21()) then -- 3246
		return { -- 3246
			success = false, -- 3246
			message = "Native IDE is unavailable" -- 3246
		} -- 3246
	end -- 3246
	if not App.webIDEEnabled then -- 3247
		return { -- 3247
			success = false, -- 3247
			message = "Embedded Web IDE is disabled" -- 3247
		} -- 3247
	end -- 3247
	do -- 3248
		local _type_0 = type(req) -- 3248
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3248
		if _tab_0 then -- 3248
			local action -- 3248
			do -- 3248
				local _obj_0 = req.body -- 3248
				local _type_1 = type(_obj_0) -- 3248
				if "table" == _type_1 or "userdata" == _type_1 then -- 3248
					action = _obj_0.action -- 3248
				end -- 3248
			end -- 3248
			if action ~= nil then -- 3248
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3249
					emit("AppWebView", "/ide/" .. action, true) -- 3250
					return { -- 3251
						success = true -- 3251
					} -- 3251
				end -- 3249
			end -- 3248
		end -- 3248
	end -- 3248
	return { -- 3245
		success = false, -- 3245
		message = "invalid IDE action" -- 3245
	} -- 3245
end) -- 3245
local _anon_func_22 = function() -- 3267
	local _val_0 = App.platform -- 3267
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3267
end -- 3267
local getServerStatus -- 3253
getServerStatus = function() -- 3253
	local Entry = require("Script.Dev.Entry") -- 3254
	local running = Entry.getCurrentEntryStatus() -- 3255
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3256
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3257
	return { -- 3259
		success = true, -- 3259
		platform = App.platform, -- 3260
		locale = App.locale, -- 3261
		version = App.version, -- 3262
		url = "http://localhost:8866", -- 3263
		wsConnectionCount = wsConnectionCount, -- 3264
		webIDEConnected = wsConnectionCount > 0, -- 3265
		nativeIDE = { -- 3267
			supported = _anon_func_22(), -- 3267
			enabled = App.webIDEEnabled, -- 3268
			state = nativeIDEState, -- 3269
			message = nativeIDEMessage -- 3270
		}, -- 3266
		typescriptCompiler = { -- 3272
			webIDEReady = webIDECompilerReady, -- 3272
			webIDEGeneration = webIDEConnectionGeneration, -- 3273
			embeddedSupported = supportsCompilerWebView(), -- 3274
			embeddedRequested = compilerRequested, -- 3275
			embeddedReady = compilerReady, -- 3276
			users = compilerUsers, -- 3277
			queuedJobs = #compilerJobs, -- 3278
			failure = compilerFailure -- 3279
		}, -- 3271
		assetPath = Content.assetPath, -- 3280
		writablePath = Content.writablePath, -- 3281
		appPath = Content.appPath, -- 3282
		waTemplateReady = waTemplateReady, -- 3283
		running = running -- 3284
	} -- 3258
end -- 3253
HttpServer:post("/status", function() -- 3287
	return getServerStatus() -- 3288
end) -- 3287
HttpServer:postSchedule("/doctor/fix", function(req) -- 3290
	do -- 3291
		local _type_0 = type(req) -- 3291
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3291
		if _tab_0 then -- 3291
			local openWebIDE -- 3291
			do -- 3291
				local _obj_0 = req.body -- 3291
				local _type_1 = type(_obj_0) -- 3291
				if "table" == _type_1 or "userdata" == _type_1 then -- 3291
					openWebIDE = _obj_0.openWebIDE -- 3291
				end -- 3291
			end -- 3291
			if openWebIDE ~= nil then -- 3291
				if not openWebIDE then -- 3292
					return { -- 3293
						success = false, -- 3293
						message = "nothing to fix" -- 3293
					} -- 3293
				end -- 3292
				local status = getServerStatus() -- 3294
				if status.webIDEConnected then -- 3295
					return { -- 3296
						success = true, -- 3296
						fixed = false, -- 3296
						message = "Web IDE already connected.", -- 3296
						status = status -- 3296
					} -- 3296
				end -- 3295
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3297
				if waitSeconds > 0 then -- 3298
					local deadline = os.time() + waitSeconds -- 3299
					repeat -- 3300
						sleep(0.2) -- 3301
						status = getServerStatus() -- 3302
						if status.webIDEConnected then -- 3303
							return { -- 3304
								success = true, -- 3304
								fixed = false, -- 3304
								reconnected = true, -- 3304
								message = "Web IDE reconnected.", -- 3304
								status = status -- 3304
							} -- 3304
						end -- 3303
					until os.time() >= deadline -- 3300
				end -- 3298
				if not isDesktopPlatform() then -- 3306
					return { -- 3307
						success = false, -- 3307
						message = "opening Web IDE is only supported on desktop platforms", -- 3307
						status = status -- 3307
					} -- 3307
				end -- 3306
				local url = "http://localhost:8866" -- 3308
				App:openURL(url) -- 3309
				status.openedURL = url -- 3310
				return { -- 3311
					success = true, -- 3311
					fixed = true, -- 3311
					message = "Opened Web IDE in the local browser.", -- 3311
					url = url, -- 3311
					status = status -- 3311
				} -- 3311
			end -- 3291
		end -- 3291
	end -- 3291
	return { -- 3290
		success = false, -- 3290
		message = "invalid call" -- 3290
	} -- 3290
end) -- 3290
local status = { } -- 3313
_module_0 = status -- 3314
status.transpileTSFile = transpileTSFile -- 3316
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3317
HttpServer:post("/build/plan", function(req) -- 3319
	do -- 3320
		local _type_0 = type(req) -- 3320
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3320
		if _tab_0 then -- 3320
			local path -- 3320
			do -- 3320
				local _obj_0 = req.body -- 3320
				local _type_1 = type(_obj_0) -- 3320
				if "table" == _type_1 or "userdata" == _type_1 then -- 3320
					path = _obj_0.path -- 3320
				end -- 3320
			end -- 3320
			if path ~= nil then -- 3320
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3321
					return invalidArguments -- 3321
				end -- 3321
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3322
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3323
				do -- 3324
					local _exp_0 = req.body.mode -- 3324
					if "editor" == _exp_0 then -- 3325
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3326
							return invalidArguments -- 3326
						end -- 3326
						return { -- 3327
							success = true, -- 3327
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3327
						} -- 3327
					elseif "cli" == _exp_0 then -- 3328
						return { -- 3329
							success = true, -- 3329
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3329
								"!**/API/**", -- 3329
								"!**/build/**", -- 3329
								"!**/dist/**", -- 3329
								"!**/target/**", -- 3329
								"!**/vendor/**" -- 3329
							}) -- 3329
						} -- 3329
					end -- 3324
				end -- 3324
				return { -- 3330
					success = true, -- 3330
					units = BuildPlan.planDirectoryBuild(path, project) -- 3330
				} -- 3330
			end -- 3320
		end -- 3320
	end -- 3320
	return invalidArguments -- 3319
end) -- 3319
HttpServer:postSchedule("/godot/project", function(req) -- 3333
	do -- 3334
		local _type_0 = type(req) -- 3334
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3334
		if _tab_0 then -- 3334
			local path -- 3334
			do -- 3334
				local _obj_0 = req.body -- 3334
				local _type_1 = type(_obj_0) -- 3334
				if "table" == _type_1 or "userdata" == _type_1 then -- 3334
					path = _obj_0.path -- 3334
				end -- 3334
			end -- 3334
			if path ~= nil then -- 3334
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3335
					return invalidArguments -- 3335
				end -- 3335
				local releaseAgent = AgentHost.acquire() -- 3336
				local _ <close> = setmetatable({ }, { -- 3337
					__close = function() -- 3337
						return releaseAgent() -- 3337
					end -- 3337
				}) -- 3337
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3338
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3339
				if not project then -- 3340
					return { -- 3340
						success = true, -- 3340
						found = false -- 3340
					} -- 3340
				end -- 3340
				if not (req.body.build == true) then -- 3341
					return { -- 3341
						success = true, -- 3341
						found = true, -- 3341
						projectRoot = project -- 3341
					} -- 3341
				end -- 3341
				local result -- 3342
				local promise = GodotBuild.buildGodotProject(project) -- 3343
				local onFulfilled -- 3344
				onFulfilled = function(_, value) -- 3344
					result = value -- 3345
				end -- 3344
				local onRejected -- 3346
				onRejected = function(_, err) -- 3346
					result = { -- 3347
						success = false, -- 3347
						message = tostring(err) -- 3347
					} -- 3347
				end -- 3346
				promise["then"](promise, onFulfilled, onRejected) -- 3348
				wait(function() -- 3349
					return result ~= nil -- 3349
				end) -- 3349
				result.found = true -- 3350
				result.projectRoot = project -- 3351
				return result -- 3352
			end -- 3334
		end -- 3334
	end -- 3334
	return invalidArguments -- 3333
end) -- 3333
status.buildAsync = function(path, projectRoot) -- 3354
	if projectRoot == nil then -- 3354
		projectRoot = nil -- 3354
	end -- 3354
	if not Content:exist(path) then -- 3355
		return { -- 3356
			success = false, -- 3356
			file = path, -- 3356
			message = "file not existed" -- 3356
		} -- 3356
	end -- 3355
	do -- 3357
		local _exp_0 = Path:getExt(path) -- 3357
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3357
			if '' == Path:getExt(Path:getName(path)) then -- 3358
				local content = Content:loadAsync(path) -- 3359
				if content then -- 3359
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3360
					if resultCodes then -- 3361
						return { -- 3362
							success = true, -- 3362
							file = path -- 3362
						} -- 3362
					else -- 3364
						return { -- 3364
							success = false, -- 3364
							file = path, -- 3364
							message = err -- 3364
						} -- 3364
					end -- 3361
				end -- 3359
			end -- 3358
		elseif "lua" == _exp_0 then -- 3365
			local content = Content:loadAsync(path) -- 3366
			if content then -- 3366
				do -- 3367
					local isTIC80 = CheckTIC80Code(content) -- 3367
					if isTIC80 then -- 3367
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3368
					end -- 3367
				end -- 3367
				local success, info -- 3369
				do -- 3369
					local _obj_0 = luaCheck(path, content) -- 3369
					success, info = _obj_0.success, _obj_0.info -- 3369
				end -- 3369
				if success then -- 3370
					return { -- 3371
						success = true, -- 3371
						file = path -- 3371
					} -- 3371
				elseif info and #info > 0 then -- 3372
					local messages = { } -- 3373
					for _index_0 = 1, #info do -- 3374
						local _des_0 = info[_index_0] -- 3374
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3374
						local lineText = "" -- 3375
						if line then -- 3376
							local currentLine = 1 -- 3377
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3378
								if currentLine == line then -- 3379
									lineText = text -- 3380
									break -- 3381
								end -- 3379
								currentLine = currentLine + 1 -- 3382
							end -- 3378
						end -- 3376
						if line then -- 3383
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3384
						else -- 3386
							messages[#messages + 1] = message -- 3386
						end -- 3383
					end -- 3374
					return { -- 3387
						success = false, -- 3387
						file = path, -- 3387
						message = table.concat(messages, "\n") -- 3387
					} -- 3387
				else -- 3389
					return { -- 3389
						success = false, -- 3389
						file = path, -- 3389
						message = "lua check failed" -- 3389
					} -- 3389
				end -- 3370
			end -- 3366
		elseif "yarn" == _exp_0 then -- 3390
			local content = Content:loadAsync(path) -- 3391
			if content then -- 3391
				local res, _, err = yarncompile(content, true) -- 3392
				if res then -- 3392
					return { -- 3393
						success = true, -- 3393
						file = path -- 3393
					} -- 3393
				else -- 3395
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3395
					local lineText = "" -- 3396
					if line then -- 3397
						local currentLine = 1 -- 3398
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3399
							if currentLine == line then -- 3400
								lineText = text -- 3401
								break -- 3402
							end -- 3400
							currentLine = currentLine + 1 -- 3403
						end -- 3399
					end -- 3397
					if node ~= "" then -- 3404
						node = "node: " .. tostring(node) .. ", " -- 3405
					else -- 3406
						node = "" -- 3406
					end -- 3404
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3407
					return { -- 3408
						success = false, -- 3408
						file = path, -- 3408
						message = message -- 3408
					} -- 3408
				end -- 3392
			end -- 3391
		end -- 3357
	end -- 3357
	return { -- 3409
		success = false, -- 3409
		file = path, -- 3409
		message = "invalid file to build" -- 3409
	} -- 3409
end -- 3354
HttpServer:postSchedule("/git/commit-files", function(req) -- 3411
	do -- 3412
		local _type_0 = type(req) -- 3412
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3412
		if _tab_0 then -- 3412
			local body = req.body -- 3412
			if body ~= nil then -- 3412
				local repoPath, commit = body.repoPath, body.commit -- 3413
				if gitInvalidRepoPath(repoPath) then -- 3414
					return { -- 3414
						success = false, -- 3414
						message = "invalid repoPath" -- 3414
					} -- 3414
				end -- 3414
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3415
					return { -- 3415
						success = false, -- 3415
						message = "invalid commit" -- 3415
					} -- 3415
				end -- 3415
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3416
				if not res.success then -- 3417
					return res -- 3417
				end -- 3417
				return { -- 3418
					success = true, -- 3418
					status = res.status, -- 3418
					data = res.status and res.status.data -- 3418
				} -- 3418
			end -- 3412
		end -- 3412
	end -- 3412
	return invalidArguments -- 3411
end) -- 3411
Director.systemScheduler:schedule(once(function() -- 3422
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3423
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3424
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3425
		local storedAsset -- 3428
		storedAsset = function(file) -- 3428
			if Content:exist(file) then -- 3429
				return Content:load(file) -- 3430
			elseif Content:exist(file .. ".gz") then -- 3431
				return Content:load(file .. ".gz") -- 3432
			else -- 3433
				return "" -- 3433
			end -- 3429
		end -- 3428
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3434
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3435
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3436
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3437
		local readyContent = table.concat({ -- 3439
			App.version, -- 3439
			storedAsset(doraWeb), -- 3440
			storedAsset(heavyAssets), -- 3441
			storedAsset(runtimeIndex), -- 3442
			storedAsset(compilerIndex), -- 3443
			storedAsset(manifest) -- 3444
		}, "\n") -- 3438
		local needReload -- 3446
		if Content:exist(doraReady) then -- 3446
			needReload = readyContent ~= Content:load(doraReady) -- 3447
		else -- 3448
			needReload = true -- 3448
		end -- 3446
		if needReload then -- 3449
			Content:remove(Path(Content.appPath, ".www")) -- 3450
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3451
			Content:save(doraReady, readyContent) -- 3455
			print("Dora Dora is ready!") -- 3456
		end -- 3449
	end -- 3425
	if App.platform == "Emscripten" then -- 3457
		status.url = nil -- 3458
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3459
	end -- 3457
	HttpServer:clearStaticCacheControls() -- 3460
	HttpServer:setStaticCacheControl("no-cache") -- 3461
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3462
	if HttpServer:start(8866) then -- 3466
		local localIP = HttpServer.localIP -- 3467
		if localIP == "" then -- 3468
			localIP = "localhost" -- 3468
		end -- 3468
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3469
		return HttpServer:startWS(8868) -- 3470
	else -- 3472
		status.url = nil -- 3472
		return print("8866 Port not available!") -- 3473
	end -- 3466
end)) -- 3422
nativeExportFormats = function(root, cli) -- 3475
	if App.platform == "Web" then -- 3476
		return nil -- 3476
	end -- 3476
	root = Path(root, "") -- 3477
	local relative = relativeToRoot(root, Content.writablePath) -- 3478
	if relative == "" then -- 3479
		return nil -- 3480
	end -- 3479
	if relative then -- 3481
		for part in relative:gmatch("[^/\\]+") do -- 3483
			if part:sub(1, 1) == "." then -- 3484
				return nil -- 3484
			end -- 3484
		end -- 3483
	elseif not cli then -- 3485
		return nil -- 3486
	end -- 3481
	return { -- 3487
		"windows", -- 3487
		"android" -- 3487
	} -- 3487
end -- 3475
nativeExportInfo = function(projectRoot) -- 3489
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3490
	local formats -- 3491
	if project and project.kind == "dora" then -- 3491
		formats = nativeExportFormats(projectRoot) -- 3491
	end -- 3491
	local legacy -- 3492
	if formats then -- 3492
		local _exp_0 = App.platform -- 3493
		if "Windows" == _exp_0 then -- 3494
			legacy = "windows" -- 3494
		elseif "Android" == _exp_0 then -- 3495
			legacy = "android" -- 3495
		end -- 3493
	end -- 3492
	return { -- 3496
		success = true, -- 3496
		found = true, -- 3496
		projectRoot = projectRoot, -- 3496
		title = Path:getFilename(projectRoot), -- 3496
		nativeExports = formats, -- 3496
		nativeExport = legacy, -- 3496
		androidExportOnDevice = App.platform == "Android" -- 3496
	} -- 3496
end -- 3489
local nativeExporting = false -- 3499
local exportTemplateJobs = { } -- 3500
local _anon_func_23 = function(format, formats) -- 3507
	for _index_0 = 1, #formats do -- 3507
		if formats[_index_0] == format then -- 3507
			return true -- 3507
		end -- 3507
	end -- 3507
	return false -- 3507
end -- 3507
local _anon_func_24 = function() -- 3509
	local _val_0 = App.platform -- 3509
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3509
end -- 3509
local exportGame -- 3502
exportGame = function(req, signing, job) -- 3502
	do -- 3503
		local _type_0 = type(req) -- 3503
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3503
		if _tab_0 then -- 3503
			local path -- 3503
			do -- 3503
				local _obj_0 = req.body -- 3503
				local _type_1 = type(_obj_0) -- 3503
				if "table" == _type_1 or "userdata" == _type_1 then -- 3503
					path = _obj_0.path -- 3503
				end -- 3503
			end -- 3503
			local format -- 3503
			do -- 3503
				local _obj_0 = req.body -- 3503
				local _type_1 = type(_obj_0) -- 3503
				if "table" == _type_1 or "userdata" == _type_1 then -- 3503
					format = _obj_0.format -- 3503
				end -- 3503
			end -- 3503
			if path ~= nil and format ~= nil then -- 3503
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3504
					return invalidArguments -- 3504
				end -- 3504
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3505
				local web -- 3506
				web = ("html" == format or "http" == format) -- 3506
				if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3507
					return invalidArguments -- 3507
				end -- 3507
				if signing then -- 3508
					if not (format == "android" and _anon_func_24()) then -- 3509
						return invalidArguments -- 3509
					end -- 3509
					local android = req.body.android -- 3510
					if not (type(android) == "table" and type(android.game) == "table") then -- 3511
						return invalidArguments -- 3511
					end -- 3511
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3512
						return invalidArguments -- 3512
					end -- 3512
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3513
						return invalidArguments -- 3513
					end -- 3513
				elseif format == "android" and App.platform ~= "Android" then -- 3514
					return { -- 3515
						success = false, -- 3515
						message = "Use the local APK signing endpoint" -- 3515
					} -- 3515
				end -- 3508
				local zh = App.locale:match("^zh") -- 3516
				local project = Director:findProjectEntry(path, false) -- 3517
				local entry -- 3518
				if project and project.kind == "dora" then -- 3518
					entry = Path:replaceExt(project.file, "") -- 3518
				end -- 3518
				if not entry then -- 3519
					return { -- 3520
						success = false, -- 3520
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3520
					} -- 3520
				end -- 3519
				local template -- 3521
				if job then -- 3522
					template = { -- 3524
						chooseSource = function(target, message) -- 3524
							job.target = target -- 3525
							job.attempt = (job.attempt or 0) + 1 -- 3526
							job.message = message -- 3527
							job.source = nil -- 3528
							job.progress = 0 -- 3529
							local expires = App.runningTime + 180 -- 3530
							wait(function() -- 3531
								return job.source or job.canceled or App.runningTime >= expires -- 3531
							end) -- 3531
							if not (job.source or job.canceled) then -- 3532
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3533
							end -- 3532
							return job.source -- 3534
						end, -- 3524
						onProgress = function(status) -- 3535
							job.progress = status.progress -- 3536
							if status.progress >= 1 then -- 3537
								job.target = nil -- 3537
							end -- 3537
						end -- 3535
					} -- 3523
				end -- 3522
				local title = Path:getFilename(path) -- 3539
				local exporter = require("Script.Dev.NativeGameExport") -- 3540
				if format == "android" and not signing then -- 3541
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3542
					if ok then -- 3543
						return { -- 3543
							success = true -- 3543
						} -- 3543
					end -- 3543
					return { -- 3544
						success = false, -- 3544
						canceled = job and job.canceled, -- 3544
						message = tostring(result) -- 3544
					} -- 3544
				end -- 3541
				local newId = require("dora.new_game_id") -- 3545
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3546
				if not Content:mkdir(destination) then -- 3547
					return { -- 3548
						success = false, -- 3548
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3548
					} -- 3548
				end -- 3547
				local ok, result = pcall(function() -- 3549
					if format == "windows" then -- 3550
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3551
						return { -- 3552
							success = true, -- 3552
							archive = archive -- 3552
						} -- 3552
					end -- 3550
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3553
					return { -- 3554
						success = true, -- 3554
						archive = archive, -- 3554
						signingKey = signingKey -- 3554
					} -- 3554
				end) -- 3549
				if ok then -- 3555
					return result -- 3555
				end -- 3555
				Content:remove(destination) -- 3556
				return { -- 3557
					success = false, -- 3557
					canceled = job and job.canceled, -- 3557
					message = tostring(result) -- 3557
				} -- 3557
			end -- 3503
		end -- 3503
	end -- 3503
	return invalidArguments -- 3558
end -- 3502
local releaseExportJob -- 3560
releaseExportJob = function(job, removeArchive) -- 3560
	exportTemplateJobs[job.id] = nil -- 3561
	if removeArchive and job.result.archive then -- 3562
		Content:remove(Path:getPath(job.result.archive)) -- 3563
	end -- 3562
	job.result = nil -- 3564
end -- 3560
local handleNativeExport -- 3566
handleNativeExport = function(req, signing) -- 3566
	if signing == nil then -- 3566
		signing = false -- 3566
	end -- 3566
	local body = req.body -- 3567
	if not (type(body) == "table") then -- 3568
		return invalidArguments -- 3568
	end -- 3568
	local id = body.templateJob -- 3569
	if id ~= nil then -- 3570
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3571
			return invalidArguments -- 3571
		end -- 3571
	end -- 3570
	do -- 3572
		local action = body.templateAction -- 3572
		if action then -- 3572
			local job = exportTemplateJobs[id] -- 3573
			if not (job and job.signing == signing) then -- 3574
				return invalidArguments -- 3574
			end -- 3574
			if action == "status" then -- 3575
				local result = job.result -- 3576
				if result then -- 3576
					if body.retainResult == true then -- 3577
						if not job.read then -- 3579
							job.read = true -- 3580
							job.expires = App.runningTime + 21 * 60 -- 3581
						end -- 3579
					else -- 3583
						releaseExportJob(job, false) -- 3584
					end -- 3577
					return { -- 3585
						success = true, -- 3585
						result = result, -- 3585
						retained = body.retainResult == true -- 3585
					} -- 3585
				end -- 3576
			elseif action == "finish" then -- 3586
				if not (job.result and job.read) then -- 3587
					return invalidArguments -- 3587
				end -- 3587
				releaseExportJob(job, true) -- 3588
				return { -- 3589
					success = true -- 3589
				} -- 3589
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3590
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3591
					return invalidArguments -- 3591
				end -- 3591
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3592
					return invalidArguments -- 3592
				end -- 3592
				if action == "cancel" then -- 3593
					job.canceled = true -- 3594
				else -- 3596
					job.source = action -- 3596
					job.message = nil -- 3597
				end -- 3593
			else -- 3599
				return invalidArguments -- 3599
			end -- 3575
			return { -- 3600
				success = true, -- 3600
				target = job.target, -- 3600
				source = job.source, -- 3600
				progress = job.progress, -- 3600
				canceled = job.canceled, -- 3600
				attempt = job.attempt, -- 3600
				message = job.message -- 3600
			} -- 3600
		end -- 3572
	end -- 3572
	do -- 3601
		local existing = exportTemplateJobs[id] -- 3601
		if existing then -- 3601
			if not (existing.signing == signing) then -- 3602
				return invalidArguments -- 3602
			end -- 3602
			return { -- 3603
				success = true, -- 3603
				pending = true -- 3603
			} -- 3603
		end -- 3601
	end -- 3601
	if nativeExporting then -- 3604
		local zh = App.locale:match("^zh") -- 3605
		return { -- 3606
			success = false, -- 3606
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3606
		} -- 3606
	end -- 3604
	nativeExporting = true -- 3607
	if not id then -- 3608
		local _ <close> = setmetatable({ }, { -- 3609
			__close = function() -- 3609
				nativeExporting = false -- 3609
			end -- 3609
		}) -- 3609
		return exportGame(req, signing) -- 3610
	end -- 3608
	local job = { -- 3611
		id = id, -- 3611
		signing = signing -- 3611
	} -- 3611
	exportTemplateJobs[id] = job -- 3612
	Director.systemScheduler:schedule(once(function() -- 3615
		local ok, result = pcall(exportGame, req, signing, job) -- 3616
		req = nil -- 3617
		job.result = ok and result or { -- 3618
			success = false, -- 3618
			message = tostring(result) -- 3618
		} -- 3618
		result = nil -- 3619
		nativeExporting = false -- 3620
		job.expires = App.runningTime + 120 -- 3621
		while exportTemplateJobs[id] == job do -- 3622
			local remaining = job.expires - App.runningTime -- 3623
			if remaining <= 0 then -- 3624
				releaseExportJob(job, true) -- 3625
				break -- 3626
			end -- 3624
			sleep(remaining) -- 3627
		end -- 3622
	end)) -- 3615
	return { -- 3628
		success = true, -- 3628
		pending = true -- 3628
	} -- 3628
end -- 3566
HttpServer:postSchedule("/native-game/export", function(req) -- 3630
	return handleNativeExport(req) -- 3630
end) -- 3630
HttpServer:postSchedule("/native-game/sign", function(req) -- 3631
	return handleNativeExport(req, true) -- 3631
end) -- 3631
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3633
HttpServer:postSchedule("/community", function(req) -- 3635
	local Catalog = require("Tools.ResourceDownloader.CatalogSync") -- 3636
	local Installer = require("Tools.ResourceDownloader.GitInstaller") -- 3637
	local resolve -- 3638
	resolve = function(promise) -- 3638
		local result -- 3639
		promise["then"](promise, (function(_, value) -- 3640
			result = value -- 3640
		end), (function(_, err) -- 3640
			result = { -- 3640
				success = false, -- 3640
				message = tostring(err) -- 3640
			} -- 3640
		end)) -- 3640
		wait(function() -- 3641
			return result ~= nil -- 3641
		end) -- 3641
		return result -- 3642
	end -- 3638
	local action, id, version -- 3643
	do -- 3643
		local _obj_0 = req.body -- 3643
		action, id, version = _obj_0.action, _obj_0.id, _obj_0.version -- 3643
	end -- 3643
	if action ~= "list" and action ~= "refresh" and action ~= "install" then -- 3644
		return invalidArguments -- 3645
	end -- 3644
	local data = Catalog.loadCachedCatalog() -- 3646
	if action == "refresh" or (action == "list" and not data.success) then -- 3647
		data = resolve(Catalog.syncCatalog({ -- 3648
			force = action == "refresh" -- 3648
		})) -- 3648
	end -- 3647
	if not data.success then -- 3649
		return data -- 3649
	end -- 3649
	local items = { } -- 3650
	local _list_0 = data.snapshot.catalog.resources -- 3651
	for _index_0 = 1, #_list_0 do -- 3651
		local resource = _list_0[_index_0] -- 3651
		if resource.status == "blocked" then -- 3652
			goto _continue_0 -- 3652
		end -- 3652
		if action == "install" then -- 3653
			if not (resource.id == id) then -- 3654
				goto _continue_0 -- 3654
			end -- 3654
			if resource.status == "unavailable" then -- 3655
				return invalidArguments -- 3655
			end -- 3655
			local _list_1 = resource.versions -- 3656
			for _index_1 = 1, #_list_1 do -- 3656
				local release = _list_1[_index_1] -- 3656
				if release.name == version then -- 3657
					return resolve(Installer.installResource(resource, release, { -- 3659
						onProgress = function(_, status) -- 3659
							return emit("AppWS", "Send", json.encode({ -- 3660
								name = "CommunityProgress", -- 3660
								id = id, -- 3660
								progress = status.progress, -- 3660
								message = status.message -- 3660
							})) -- 3660
						end -- 3659
					})) -- 3658
				end -- 3657
			end -- 3656
			return invalidArguments -- 3661
		end -- 3653
		local path = Installer.getResourceInstallPath(resource.id) -- 3662
		if Installer.isResourceInstalled(resource.id) then -- 3663
			resource.installedPath = path -- 3663
		end -- 3663
		if resource.bannerPath then -- 3664
			local name = "community-" .. tostring(resource.id) .. ".jpg" -- 3665
			local target = Path(HttpServer.wwwPath, name) -- 3666
			if (action ~= "refresh" and Content:exist(target)) or Content:copyAsync(resource.bannerPath, target) then -- 3667
				resource.banner = "/" .. tostring(name) .. "?v=" .. tostring(data.snapshot.commit) -- 3668
			end -- 3667
		end -- 3664
		resource.bannerPath, resource.projectPath = nil, nil -- 3669
		items[#items + 1] = resource -- 3670
		::_continue_0:: -- 3652
	end -- 3651
	if action == "install" then -- 3671
		return invalidArguments -- 3672
	end -- 3671
	return { -- 3673
		success = true, -- 3673
		items = items, -- 3673
		message = data.message -- 3673
	} -- 3673
end) -- 3635
local _anon_func_25 = function(Entry, req) -- 3678
	if req.body.reveal == true then -- 3678
		return Entry.getAuthCode() -- 3678
	else -- 3678
		return nil -- 3678
	end -- 3678
end -- 3678
HttpServer:post("/browser-access", function(req) -- 3675
	if not req.localAccess then -- 3676
		return { -- 3676
			success = false -- 3676
		} -- 3676
	end -- 3676
	local Entry = require("Script.Dev.Entry") -- 3677
	return { -- 3678
		success = true, -- 3678
		url = status.url, -- 3678
		code = _anon_func_25(Entry, req) -- 3678
	} -- 3678
end) -- 3675
return _module_0 -- 1
