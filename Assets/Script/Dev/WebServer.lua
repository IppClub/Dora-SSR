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
local collectgarbage <const> = collectgarbage -- 10
local once <const> = once -- 10
local Node <const> = Node -- 10
local next <const> = next -- 10
local Log <const> = Log -- 10
local yarncompile <const> = yarncompile -- 10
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
local llm = { } -- 1691
llm.list = function() -- 1692
	ensureLLMConfigTable() -- 1693
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1694
	local items -- 1698
	if rows and #rows > 0 then -- 1698
		local _accum_0 = { } -- 1699
		local _len_0 = 1 -- 1699
		for _index_0 = 1, #rows do -- 1699
			local _des_0 = rows[_index_0] -- 1699
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1699
			_accum_0[_len_0] = { -- 1700
				id = id, -- 1700
				name = name, -- 1700
				url = url, -- 1700
				model = model, -- 1700
				key = key, -- 1700
				contextWindow = normalizeContextWindow(contextWindow), -- 1700
				temperature = normalizeTemperature(temperature), -- 1700
				maxTokens = normalizeMaxTokens(maxTokens), -- 1700
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1700
				customOptions = normalizeCustomOptions(customOptions) -- 1700
			} -- 1700
			_len_0 = _len_0 + 1 -- 1700
		end -- 1699
		items = _accum_0 -- 1698
	end -- 1698
	return { -- 1701
		success = true, -- 1701
		items = items -- 1701
	} -- 1701
end -- 1692
llm.create = function(req) -- 1703
	ensureLLMConfigTable() -- 1704
	do -- 1705
		local _type_0 = type(req) -- 1705
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1705
		if _tab_0 then -- 1705
			local body = req.body -- 1705
			if body ~= nil then -- 1705
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1706
				local now = os.time() -- 1707
				if name == nil or url == nil or model == nil or key == nil then -- 1708
					return invalidArguments -- 1709
				end -- 1708
				local names = require("Agent.Config.LLMConfigNames") -- 1710
				name = names.normalizeLLMConfigName(name) -- 1711
				if not name then -- 1712
					return { -- 1712
						success = false, -- 1712
						code = "INVALID_LLM_CONFIG_NAME", -- 1712
						message = "LLM configuration name must be a non-empty string" -- 1712
					} -- 1712
				end -- 1712
				local nameCheck = names.checkLLMConfigName(name) -- 1713
				if not nameCheck.success then -- 1714
					return nameCheck -- 1714
				end -- 1714
				contextWindow = normalizeContextWindow(contextWindow) -- 1715
				temperature = normalizeTemperature(temperature) -- 1716
				maxTokens = normalizeMaxTokens(maxTokens) -- 1717
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1718
				customOptions = normalizeCustomOptions(customOptions) -- 1719
				if not validateCustomOptions(customOptions) then -- 1720
					return { -- 1720
						success = false, -- 1720
						message = "customOptions must be a JSON object" -- 1720
					} -- 1720
				end -- 1720
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1727
					tostring(name), -- 1727
					tostring(url), -- 1728
					tostring(model), -- 1729
					tostring(key), -- 1730
					contextWindow, -- 1731
					temperature, -- 1732
					maxTokens, -- 1733
					reasoningEffort, -- 1734
					customOptions, -- 1735
					1, -- 1736
					now, -- 1737
					now -- 1738
				}) -- 1721
				if affected < 0 then -- 1740
					nameCheck = names.checkLLMConfigName(name) -- 1741
					if not nameCheck.success then -- 1742
						return nameCheck -- 1742
					end -- 1742
				end -- 1740
				return { -- 1743
					success = affected > 0 -- 1743
				} -- 1743
			end -- 1705
		end -- 1705
	end -- 1705
	return invalidArguments -- 1703
end -- 1703
llm.update = function(req) -- 1745
	ensureLLMConfigTable() -- 1746
	do -- 1747
		local _type_0 = type(req) -- 1747
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1747
		if _tab_0 then -- 1747
			local body = req.body -- 1747
			if body ~= nil then -- 1747
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1748
				local now = os.time() -- 1749
				id = tonumber(id) -- 1750
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1751
					return invalidArguments -- 1751
				end -- 1751
				local names = require("Agent.Config.LLMConfigNames") -- 1752
				name = names.normalizeLLMConfigName(name) -- 1753
				if not name then -- 1754
					return { -- 1754
						success = false, -- 1754
						code = "INVALID_LLM_CONFIG_NAME", -- 1754
						message = "LLM configuration name must be a non-empty string" -- 1754
					} -- 1754
				end -- 1754
				local nameCheck = names.checkLLMConfigName(name, id) -- 1755
				if not nameCheck.success then -- 1756
					return nameCheck -- 1756
				end -- 1756
				contextWindow = normalizeContextWindow(contextWindow) -- 1757
				temperature = normalizeTemperature(temperature) -- 1758
				maxTokens = normalizeMaxTokens(maxTokens) -- 1759
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1760
				customOptions = normalizeCustomOptions(customOptions) -- 1761
				if not validateCustomOptions(customOptions) then -- 1762
					return { -- 1762
						success = false, -- 1762
						message = "customOptions must be a JSON object" -- 1762
					} -- 1762
				end -- 1762
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1767
					tostring(name), -- 1767
					tostring(url), -- 1768
					tostring(model), -- 1769
					tostring(key), -- 1770
					contextWindow, -- 1771
					temperature, -- 1772
					maxTokens, -- 1773
					reasoningEffort, -- 1774
					customOptions, -- 1775
					now, -- 1776
					id -- 1777
				}) -- 1763
				if affected < 0 then -- 1779
					nameCheck = names.checkLLMConfigName(name, id) -- 1780
					if not nameCheck.success then -- 1781
						return nameCheck -- 1781
					end -- 1781
				end -- 1779
				return { -- 1782
					success = affected > 0 -- 1782
				} -- 1782
			end -- 1747
		end -- 1747
	end -- 1747
	return invalidArguments -- 1745
end -- 1745
llm.delete = function(req) -- 1784
	ensureLLMConfigTable() -- 1785
	do -- 1786
		local _type_0 = type(req) -- 1786
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1786
		if _tab_0 then -- 1786
			local id -- 1786
			do -- 1786
				local _obj_0 = req.body -- 1786
				local _type_1 = type(_obj_0) -- 1786
				if "table" == _type_1 or "userdata" == _type_1 then -- 1786
					id = _obj_0.id -- 1786
				end -- 1786
			end -- 1786
			if id ~= nil then -- 1786
				id = tonumber(id) -- 1787
				if id == nil then -- 1788
					return invalidArguments -- 1788
				end -- 1788
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1789
					id -- 1789
				}) -- 1789
				return { -- 1790
					success = affected >= 0 -- 1790
				} -- 1790
			end -- 1786
		end -- 1786
	end -- 1786
	return invalidArguments -- 1784
end -- 1784
for action, handler in pairs(llm) do -- 1792
	HttpServer:post("/llm/" .. action, handler) -- 1793
end -- 1792
HttpServer:post("/local-agent/list", function() -- 1795
	return { -- 1796
		success = true, -- 1796
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1796
		items = AgentLocalAgent.listConfigs() -- 1796
	} -- 1796
end) -- 1795
HttpServer:post("/local-agent/save", function(req) -- 1798
	do -- 1799
		local _type_0 = type(req) -- 1799
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1799
		if _tab_0 then -- 1799
			local body = req.body -- 1799
			if body ~= nil then -- 1799
				return AgentLocalAgent.saveConfig(body) -- 1800
			end -- 1799
		end -- 1799
	end -- 1799
	return invalidArguments -- 1798
end) -- 1798
HttpServer:post("/local-agent/delete", function(req) -- 1802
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
				return AgentLocalAgent.deleteConfig(id) -- 1804
			end -- 1803
		end -- 1803
	end -- 1803
	return invalidArguments -- 1802
end) -- 1802
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1806
	do -- 1807
		local _type_0 = type(req) -- 1807
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1807
		if _tab_0 then -- 1807
			local id -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					id = _obj_0.id -- 1807
				end -- 1807
			end -- 1807
			if id ~= nil then -- 1807
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1808
			end -- 1807
		end -- 1807
	end -- 1807
	return invalidArguments -- 1806
end) -- 1806
HttpServer:post("/stat", function(req) -- 1810
	do -- 1811
		local _type_0 = type(req) -- 1811
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1811
		if _tab_0 then -- 1811
			local path -- 1811
			do -- 1811
				local _obj_0 = req.body -- 1811
				local _type_1 = type(_obj_0) -- 1811
				if "table" == _type_1 or "userdata" == _type_1 then -- 1811
					path = _obj_0.path -- 1811
				end -- 1811
			end -- 1811
			if path ~= nil then -- 1811
				if not Content:exist(path) then -- 1812
					return { -- 1813
						success = false, -- 1813
						message = "target not existed" -- 1813
					} -- 1813
				end -- 1812
				if Content:isdir(path) then -- 1814
					return { -- 1815
						success = false, -- 1815
						message = "failed to stat a directory" -- 1815
					} -- 1815
				end -- 1814
				local size, isBinary = Content:getAttr(path) -- 1816
				if size then -- 1816
					return { -- 1817
						success = true, -- 1817
						size = size, -- 1817
						isBinary = isBinary -- 1817
					} -- 1817
				end -- 1816
			end -- 1811
		end -- 1811
	end -- 1811
	return { -- 1810
		success = false, -- 1810
		message = "failed to stat" -- 1810
	} -- 1810
end) -- 1810
HttpServer:post("/new", function(req) -- 1819
	do -- 1820
		local _type_0 = type(req) -- 1820
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1820
		if _tab_0 then -- 1820
			local path -- 1820
			do -- 1820
				local _obj_0 = req.body -- 1820
				local _type_1 = type(_obj_0) -- 1820
				if "table" == _type_1 or "userdata" == _type_1 then -- 1820
					path = _obj_0.path -- 1820
				end -- 1820
			end -- 1820
			local content -- 1820
			do -- 1820
				local _obj_0 = req.body -- 1820
				local _type_1 = type(_obj_0) -- 1820
				if "table" == _type_1 or "userdata" == _type_1 then -- 1820
					content = _obj_0.content -- 1820
				end -- 1820
			end -- 1820
			local folder -- 1820
			do -- 1820
				local _obj_0 = req.body -- 1820
				local _type_1 = type(_obj_0) -- 1820
				if "table" == _type_1 or "userdata" == _type_1 then -- 1820
					folder = _obj_0.folder -- 1820
				end -- 1820
			end -- 1820
			if path ~= nil and content ~= nil and folder ~= nil then -- 1820
				if Content:exist(path) then -- 1821
					return { -- 1822
						success = false, -- 1822
						message = "TargetExisted" -- 1822
					} -- 1822
				end -- 1821
				local parent = Path:getPath(path) -- 1823
				local files = Content:getFiles(parent) -- 1824
				if folder then -- 1825
					local name = Path:getFilename(path):lower() -- 1826
					for _index_0 = 1, #files do -- 1827
						local file = files[_index_0] -- 1827
						if name == Path:getFilename(file):lower() then -- 1828
							return { -- 1829
								success = false, -- 1829
								message = "TargetExisted" -- 1829
							} -- 1829
						end -- 1828
					end -- 1827
					if Content:mkdir(path) then -- 1830
						return { -- 1831
							success = true -- 1831
						} -- 1831
					end -- 1830
				else -- 1833
					local name = Path:getName(path):lower() -- 1833
					local targetExt = Path:getExt(path) -- 1834
					for _index_0 = 1, #files do -- 1835
						local file = files[_index_0] -- 1835
						if name == Path:getName(file):lower() then -- 1836
							local ext = Path:getExt(file) -- 1837
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1838
								goto _continue_0 -- 1839
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1840
								goto _continue_0 -- 1841
							end -- 1838
							return { -- 1842
								success = false, -- 1842
								message = "SourceExisted" -- 1842
							} -- 1842
						end -- 1836
						::_continue_0:: -- 1836
					end -- 1835
					if Content:save(path, content) then -- 1843
						return { -- 1844
							success = true -- 1844
						} -- 1844
					end -- 1843
				end -- 1825
			end -- 1820
		end -- 1820
	end -- 1820
	return { -- 1819
		success = false, -- 1819
		message = "Failed" -- 1819
	} -- 1819
end) -- 1819
local deleteAsset -- 1846
deleteAsset = function(path) -- 1846
	if not Content:exist(path) then -- 1847
		return false -- 1847
	end -- 1847
	local projectRoot -- 1848
	if Content:isdir(path) and isProjectRootDir(path) then -- 1848
		projectRoot = path -- 1848
	else -- 1848
		projectRoot = nil -- 1848
	end -- 1848
	local parent = Path:getPath(path) -- 1849
	local files = Content:getFiles(parent) -- 1850
	local name = Path:getName(path):lower() -- 1851
	local ext = Path:getExt(path) -- 1852
	for _index_0 = 1, #files do -- 1853
		local file = files[_index_0] -- 1853
		if name == Path:getName(file):lower() then -- 1854
			local _exp_0 = Path:getExt(file) -- 1855
			if "tl" == _exp_0 then -- 1855
				if ("vs" == ext) then -- 1855
					Content:remove(Path(parent, file)) -- 1856
				end -- 1855
			elseif "lua" == _exp_0 then -- 1857
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1857
					Content:remove(Path(parent, file)) -- 1858
				end -- 1857
			end -- 1855
		end -- 1854
	end -- 1853
	if Content:remove(path) then -- 1859
		if projectRoot then -- 1860
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1861
		end -- 1860
		return true -- 1862
	end -- 1859
	return false -- 1863
end -- 1846
local moveAsset -- 1865
moveAsset = function(old, new) -- 1865
	if not (Content:exist(old) and not Content:exist(new)) then -- 1866
		return false -- 1866
	end -- 1866
	local renamedDir = Content:isdir(old) -- 1867
	local parent = Path:getPath(new) -- 1868
	local files = Content:getFiles(parent) -- 1869
	if renamedDir then -- 1870
		local name = Path:getFilename(new):lower() -- 1871
		for _index_0 = 1, #files do -- 1872
			local file = files[_index_0] -- 1872
			if name == Path:getFilename(file):lower() then -- 1873
				return false -- 1874
			end -- 1873
		end -- 1872
	else -- 1876
		local name = Path:getName(new):lower() -- 1876
		local ext = Path:getExt(new) -- 1877
		for _index_0 = 1, #files do -- 1878
			local file = files[_index_0] -- 1878
			if name == Path:getName(file):lower() then -- 1879
				local fileExt = Path:getExt(file) -- 1880
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1881
					goto _continue_0 -- 1882
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1883
					goto _continue_0 -- 1884
				end -- 1881
				return false -- 1885
			end -- 1879
			::_continue_0:: -- 1879
		end -- 1878
	end -- 1870
	if not Content:move(old, new) then -- 1886
		return false -- 1886
	end -- 1886
	if renamedDir then -- 1887
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1888
	end -- 1887
	local newParent = Path:getPath(new) -- 1889
	parent = Path:getPath(old) -- 1890
	files = Content:getFiles(parent) -- 1891
	local newName = Path:getName(new) -- 1892
	local oldName = Path:getName(old) -- 1893
	local name = oldName:lower() -- 1894
	local ext = Path:getExt(old) -- 1895
	for _index_0 = 1, #files do -- 1896
		local file = files[_index_0] -- 1896
		if name == Path:getName(file):lower() then -- 1897
			local _exp_0 = Path:getExt(file) -- 1898
			if "tl" == _exp_0 then -- 1898
				if ("vs" == ext) then -- 1898
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1899
				end -- 1898
			elseif "lua" == _exp_0 then -- 1900
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1900
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1901
				end -- 1900
			end -- 1898
		end -- 1897
	end -- 1896
	return true -- 1902
end -- 1865
HttpServer:post("/delete", function(req) -- 1904
	do -- 1905
		local _type_0 = type(req) -- 1905
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1905
		if _tab_0 then -- 1905
			local path -- 1905
			do -- 1905
				local _obj_0 = req.body -- 1905
				local _type_1 = type(_obj_0) -- 1905
				if "table" == _type_1 or "userdata" == _type_1 then -- 1905
					path = _obj_0.path -- 1905
				end -- 1905
			end -- 1905
			if path ~= nil then -- 1905
				if isIDEWebViewProfilePath(path, true) then -- 1906
					return { -- 1906
						success = false, -- 1906
						message = "Cannot delete the IDE WebView2 data directory" -- 1906
					} -- 1906
				end -- 1906
				if deleteAsset(path) then -- 1907
					return { -- 1907
						success = true -- 1907
					} -- 1907
				end -- 1907
			end -- 1905
		end -- 1905
	end -- 1905
	return { -- 1904
		success = false -- 1904
	} -- 1904
end) -- 1904
HttpServer:post("/rename", function(req) -- 1909
	do -- 1910
		local _type_0 = type(req) -- 1910
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1910
		if _tab_0 then -- 1910
			local old -- 1910
			do -- 1910
				local _obj_0 = req.body -- 1910
				local _type_1 = type(_obj_0) -- 1910
				if "table" == _type_1 or "userdata" == _type_1 then -- 1910
					old = _obj_0.old -- 1910
				end -- 1910
			end -- 1910
			local new -- 1910
			do -- 1910
				local _obj_0 = req.body -- 1910
				local _type_1 = type(_obj_0) -- 1910
				if "table" == _type_1 or "userdata" == _type_1 then -- 1910
					new = _obj_0.new -- 1910
				end -- 1910
			end -- 1910
			if old ~= nil and new ~= nil then -- 1910
				if moveAsset(old, new) then -- 1911
					return { -- 1911
						success = true -- 1911
					} -- 1911
				end -- 1911
			end -- 1910
		end -- 1910
	end -- 1910
	return { -- 1909
		success = false -- 1909
	} -- 1909
end) -- 1909
local normalizeAssetPaths -- 1913
normalizeAssetPaths = function(paths) -- 1913
	if not (type(paths) == "table") then -- 1914
		return nil -- 1914
	end -- 1914
	local unique = { } -- 1915
	local candidates = { } -- 1916
	for _index_0 = 1, #paths do -- 1917
		local path = paths[_index_0] -- 1917
		if not (type(path) == "string") then -- 1918
			return nil -- 1918
		end -- 1918
		local relative = relativeToRoot(path, Content.writablePath) -- 1919
		if relative == nil or relative == "" or not Content:exist(path) then -- 1920
			return nil -- 1920
		end -- 1920
		if not unique[path] then -- 1921
			unique[path] = true -- 1922
			candidates[#candidates + 1] = path -- 1923
		end -- 1921
	end -- 1917
	table.sort(candidates, function(a, b) -- 1924
		return #a < #b -- 1924
	end) -- 1924
	local result = { } -- 1925
	for _index_0 = 1, #candidates do -- 1926
		local path = candidates[_index_0] -- 1926
		local contained = false -- 1927
		for _index_1 = 1, #result do -- 1928
			local parent = result[_index_1] -- 1928
			if relativeToRoot(path, parent) ~= nil then -- 1929
				contained = true -- 1930
				break -- 1931
			end -- 1929
		end -- 1928
		if not contained then -- 1932
			result[#result + 1] = path -- 1932
		end -- 1932
	end -- 1926
	return result -- 1933
end -- 1913
HttpServer:postSchedule("/assets/batch", function(req) -- 1935
	do -- 1936
		local _type_0 = type(req) -- 1936
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1936
		if _tab_0 then -- 1936
			local operation -- 1936
			do -- 1936
				local _obj_0 = req.body -- 1936
				local _type_1 = type(_obj_0) -- 1936
				if "table" == _type_1 or "userdata" == _type_1 then -- 1936
					operation = _obj_0.operation -- 1936
				end -- 1936
			end -- 1936
			local sources -- 1936
			do -- 1936
				local _obj_0 = req.body -- 1936
				local _type_1 = type(_obj_0) -- 1936
				if "table" == _type_1 or "userdata" == _type_1 then -- 1936
					sources = _obj_0.sources -- 1936
				end -- 1936
			end -- 1936
			if operation ~= nil and sources ~= nil then -- 1936
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1937
					return { -- 1937
						success = false, -- 1937
						message = "invalid operation" -- 1937
					} -- 1937
				end -- 1937
				sources = normalizeAssetPaths(sources) -- 1938
				if not (sources and #sources > 0) then -- 1939
					return { -- 1939
						success = false, -- 1939
						message = "invalid sources" -- 1939
					} -- 1939
				end -- 1939
				if operation == "delete" then -- 1940
					for _index_0 = 1, #sources do -- 1941
						local source = sources[_index_0] -- 1941
						if isIDEWebViewProfilePath(source, true) then -- 1942
							return { -- 1942
								success = false, -- 1942
								message = "Cannot delete the IDE WebView2 data directory" -- 1942
							} -- 1942
						end -- 1942
					end -- 1941
				end -- 1940
				local target = req.body.target -- 1943
				local destinations = { } -- 1944
				if operation ~= "delete" then -- 1945
					if not (type(target) == "string") then -- 1946
						return { -- 1946
							success = false, -- 1946
							message = "invalid target" -- 1946
						} -- 1946
					end -- 1946
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1947
					if targetRelative == nil then -- 1948
						return { -- 1948
							success = false, -- 1948
							message = "invalid target" -- 1948
						} -- 1948
					end -- 1948
					if not (Content:exist(target) and Content:isdir(target)) then -- 1949
						return { -- 1949
							success = false, -- 1949
							message = "invalid target" -- 1949
						} -- 1949
					end -- 1949
					for _index_0 = 1, #sources do -- 1950
						local source = sources[_index_0] -- 1950
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1951
							return { -- 1952
								success = false, -- 1952
								message = "target inside source" -- 1952
							} -- 1952
						end -- 1951
						local destination = Path(target, Path:getFilename(source)) -- 1953
						if Content:exist(destination) then -- 1954
							return { -- 1954
								success = false, -- 1954
								message = "target existed" -- 1954
							} -- 1954
						end -- 1954
						if destinations[destination] then -- 1955
							return { -- 1955
								success = false, -- 1955
								message = "duplicate target" -- 1955
							} -- 1955
						end -- 1955
						destinations[destination] = true -- 1956
					end -- 1950
				end -- 1945
				local changes = { } -- 1957
				local affectedSet = { } -- 1958
				local affectedDirectories = { } -- 1959
				local addAffected -- 1960
				addAffected = function(dir) -- 1960
					if affectedSet[dir] then -- 1961
						return -- 1961
					end -- 1961
					affectedSet[dir] = true -- 1962
					affectedDirectories[#affectedDirectories + 1] = dir -- 1963
				end -- 1960
				if operation ~= "delete" then -- 1964
					addAffected(target) -- 1964
				end -- 1964
				for _index_0 = 1, #sources do -- 1965
					local source = sources[_index_0] -- 1965
					addAffected(Path:getPath(source)) -- 1966
					if operation == "delete" then -- 1967
						if not deleteAsset(source) then -- 1968
							return { -- 1968
								success = false, -- 1968
								message = "delete failed", -- 1968
								changes = changes, -- 1968
								affectedDirectories = affectedDirectories -- 1968
							} -- 1968
						end -- 1968
						changes[#changes + 1] = { -- 1969
							old = source -- 1969
						} -- 1969
					else -- 1971
						local destination = Path(target, Path:getFilename(source)) -- 1971
						local ok -- 1972
						if operation == "copy" then -- 1972
							ok = Content:copyAsync(source, destination) -- 1973
						else -- 1975
							ok = moveAsset(source, destination) -- 1975
						end -- 1972
						if not ok then -- 1976
							return { -- 1976
								success = false, -- 1976
								message = operation .. " failed", -- 1976
								changes = changes, -- 1976
								affectedDirectories = affectedDirectories -- 1976
							} -- 1976
						end -- 1976
						changes[#changes + 1] = { -- 1977
							old = source, -- 1977
							new = destination -- 1977
						} -- 1977
					end -- 1967
				end -- 1965
				return { -- 1978
					success = true, -- 1978
					changes = changes, -- 1978
					affectedDirectories = affectedDirectories -- 1978
				} -- 1978
			end -- 1936
		end -- 1936
	end -- 1936
	return { -- 1935
		success = false, -- 1935
		message = "invalid request" -- 1935
	} -- 1935
end) -- 1935
local projectFallbackPaths -- 1980
projectFallbackPaths = function(projectRoot, projFile) -- 1980
	local paths, seen = { }, { } -- 1981
	local add -- 1982
	add = function(dir) -- 1982
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1983
			seen[dir] = true -- 1984
			paths[#paths + 1] = dir -- 1985
		end -- 1983
	end -- 1982
	local addRoot -- 1986
	addRoot = function(root) -- 1986
		local roots = GetProjectSearchPaths(root) -- 1987
		for index = #roots, 1, -1 do -- 1988
			add(roots[index]) -- 1989
		end -- 1988
	end -- 1986
	addRoot(projectRoot) -- 1990
	if projFile and projFile ~= "" then -- 1991
		local projDir = getProjectDirFromFile(projFile) -- 1992
		if projDir then -- 1992
			addRoot(projDir) -- 1993
		else -- 1995
			add(Path:getPath(projFile)) -- 1995
		end -- 1992
	end -- 1991
	return paths -- 1996
end -- 1980
local withProjectSearchPaths -- 1998
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1998
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1999
	if not (#fallbackPaths > 0) then -- 2000
		return fn() -- 2000
	end -- 2000
	local searchPaths = Content.searchPaths -- 2001
	for _index_0 = 1, #fallbackPaths do -- 2002
		local dir = fallbackPaths[_index_0] -- 2002
		Content:addSearchPath(dir) -- 2002
	end -- 2002
	local _ <close> = setmetatable({ }, { -- 2003
		__close = function() -- 2003
			Content.searchPaths = searchPaths -- 2003
		end -- 2003
	}) -- 2003
	return fn() -- 2004
end -- 1998
HttpServer:post("/exist", function(req) -- 2005
	do -- 2006
		local _type_0 = type(req) -- 2006
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2006
		if _tab_0 then -- 2006
			local file -- 2006
			do -- 2006
				local _obj_0 = req.body -- 2006
				local _type_1 = type(_obj_0) -- 2006
				if "table" == _type_1 or "userdata" == _type_1 then -- 2006
					file = _obj_0.file -- 2006
				end -- 2006
			end -- 2006
			if file ~= nil then -- 2006
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 2007
					return { -- 2008
						success = Content:exist(file) -- 2008
					} -- 2008
				end) -- 2007
			end -- 2006
		end -- 2006
	end -- 2006
	return { -- 2005
		success = false -- 2005
	} -- 2005
end) -- 2005
HttpServer:postSchedule("/read", function(req) -- 2009
	do -- 2010
		local _type_0 = type(req) -- 2010
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2010
		if _tab_0 then -- 2010
			local path -- 2010
			do -- 2010
				local _obj_0 = req.body -- 2010
				local _type_1 = type(_obj_0) -- 2010
				if "table" == _type_1 or "userdata" == _type_1 then -- 2010
					path = _obj_0.path -- 2010
				end -- 2010
			end -- 2010
			if path ~= nil then -- 2010
				local readFile -- 2011
				readFile = function() -- 2011
					if Content:exist(path) and not Content:isdir(path) then -- 2012
						local content = Content:loadAsync(path) -- 2013
						if content then -- 2013
							return { -- 2014
								content = content, -- 2014
								success = true, -- 2014
								fullPath = Content:getFullPath(path) -- 2014
							} -- 2014
						end -- 2013
					end -- 2012
					return nil -- 2011
				end -- 2011
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2015
				if result then -- 2015
					return result -- 2015
				end -- 2015
			end -- 2010
		end -- 2010
	end -- 2010
	return { -- 2009
		success = false -- 2009
	} -- 2009
end) -- 2009
local agentDocLanguage -- 2017
agentDocLanguage = function(language) -- 2017
	if language == "zh-Hans" then -- 2018
		return "zh" -- 2018
	else -- 2018
		return "en" -- 2018
	end -- 2018
end -- 2017
HttpServer:postSchedule("/doc/search", function(req) -- 2020
	local body = req.body or { } -- 2021
	local language = body.docLanguage -- 2022
	if not (("en" == language or "zh-Hans" == language)) then -- 2023
		return { -- 2023
			success = false, -- 2023
			message = "unsupported doc language" -- 2023
		} -- 2023
	end -- 2023
	local docType = body.docType -- 2024
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2025
		return { -- 2025
			success = false, -- 2025
			message = "unsupported doc type" -- 2025
		} -- 2025
	end -- 2025
	local codeLanguage = body.programmingLanguage -- 2026
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2027
		return { -- 2027
			success = false, -- 2027
			message = "unsupported programming language" -- 2027
		} -- 2027
	end -- 2027
	if not body.pattern then -- 2028
		return { -- 2028
			success = false, -- 2028
			message = "missing pattern" -- 2028
		} -- 2028
	end -- 2028
	local result = nil -- 2029
	AgentTools.searchDoraDocHttp({ -- 2031
		pattern = body.pattern, -- 2031
		docLanguage = agentDocLanguage(language), -- 2032
		docType = docType, -- 2033
		programmingLanguage = codeLanguage, -- 2034
		limit = body.limit, -- 2035
		useRegex = body.useRegex, -- 2036
		caseSensitive = body.caseSensitive, -- 2037
		includeContent = body.includeContent, -- 2038
		contentWindow = body.contentWindow -- 2039
	}, function(res) -- 2040
		result = res -- 2041
	end) -- 2030
	wait(function() -- 2042
		return result ~= nil -- 2042
	end) -- 2042
	if result and result.success then -- 2043
		result.docLanguage = language -- 2044
	end -- 2043
	if result then -- 2045
		return result -- 2046
	else -- 2048
		return { -- 2048
			success = false, -- 2048
			message = "doc search failed" -- 2048
		} -- 2048
	end -- 2045
	return { -- 2020
		success = false, -- 2020
		message = "invalid call" -- 2020
	} -- 2020
end) -- 2020
HttpServer:postSchedule("/doc/read", function(req) -- 2050
	local body = req.body or { } -- 2051
	local language = body.docLanguage -- 2052
	if not (("en" == language or "zh-Hans" == language)) then -- 2053
		return { -- 2053
			success = false, -- 2053
			message = "unsupported doc language" -- 2053
		} -- 2053
	end -- 2053
	if not body.file then -- 2054
		return { -- 2054
			success = false, -- 2054
			message = "missing file" -- 2054
		} -- 2054
	end -- 2054
	local result = AgentTools.readDoraDoc({ -- 2056
		docLanguage = agentDocLanguage(language), -- 2056
		file = body.file, -- 2057
		startLine = body.startLine, -- 2058
		endLine = body.endLine -- 2059
	}) -- 2055
	if result and result.success then -- 2060
		result.docLanguage = language -- 2061
	end -- 2060
	return result -- 2062
end) -- 2050
local readSyncFile -- 2064
readSyncFile = function(req) -- 2064
	do -- 2065
		local _type_0 = type(req) -- 2065
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2065
		if _tab_0 then -- 2065
			local params = req.params -- 2065
			if params ~= nil then -- 2065
				local path = params.path -- 2066
				if not (type(path) == "string" and path ~= "") then -- 2067
					return { -- 2067
						success = false, -- 2067
						message = "invalid path" -- 2067
					} -- 2067
				end -- 2067
				local exts -- 2068
				if params.exts then -- 2068
					local _accum_0 = { } -- 2069
					local _len_0 = 1 -- 2069
					for ext in params.exts:gmatch("[^|]*") do -- 2069
						_accum_0[_len_0] = ext -- 2069
						_len_0 = _len_0 + 1 -- 2069
					end -- 2069
					exts = _accum_0 -- 2069
				else -- 2070
					exts = { -- 2070
						"" -- 2070
					} -- 2070
				end -- 2068
				local readFileAt -- 2071
				readFileAt = function(targetPath) -- 2071
					if Content:exist(targetPath) then -- 2072
						local content = Content:load(targetPath) -- 2073
						if content then -- 2073
							return { -- 2074
								content = content, -- 2074
								success = true, -- 2074
								fullPath = Content:getFullPath(targetPath) -- 2074
							} -- 2074
						end -- 2073
					end -- 2072
					return nil -- 2071
				end -- 2071
				local readFile -- 2075
				readFile = function(fallbackPaths) -- 2075
					for _index_0 = 1, #exts do -- 2076
						local ext = exts[_index_0] -- 2076
						local targetPath = path .. ext -- 2077
						if not Content:isAbsolutePath(targetPath) then -- 2078
							for _index_1 = 1, #fallbackPaths do -- 2079
								local fallback = fallbackPaths[_index_1] -- 2079
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2080
								if fallbackResult then -- 2080
									return fallbackResult -- 2081
								end -- 2080
							end -- 2079
						end -- 2078
						local fileResult = readFileAt(targetPath) -- 2082
						if fileResult then -- 2082
							return fileResult -- 2083
						end -- 2082
					end -- 2076
					return nil -- 2075
				end -- 2075
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2084
				if readResult then -- 2084
					return readResult -- 2085
				end -- 2084
			end -- 2065
		end -- 2065
	end -- 2065
	return { -- 2064
		success = false -- 2064
	} -- 2064
end -- 2064
HttpServer:get("/read-sync", readSyncFile) -- 2087
HttpServer:post("/read-sync", function(req) -- 2088
	return readSyncFile({ -- 2088
		params = req.body -- 2088
	}) -- 2088
end) -- 2088
local addGeneratedSourceHeader -- 2090
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2090
	if preserveTIC80 == nil then -- 2090
		preserveTIC80 = false -- 2090
	end -- 2090
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2091
	if preserveTIC80 then -- 2092
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2093
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2094
		end -- 2093
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2095
	end -- 2092
	return tostring(header) .. "\n" .. tostring(codes) -- 2096
end -- 2090
local compileFileAsync -- 2098
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2098
	if projectRoot == nil then -- 2098
		projectRoot = nil -- 2098
	end -- 2098
	local file = inputFile -- 2099
	local searchPath -- 2100
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2100
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2101
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2104
	elseif not Content:isAbsolutePath(inputFile) then -- 2105
		searchPath = "" -- 2106
	else -- 2107
		local dir = getProjectDirFromFile(inputFile) -- 2107
		if dir then -- 2107
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2108
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2112
		else -- 2114
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2114
			searchPath = "" -- 2117
		end -- 2107
	end -- 2100
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2118
	local yueext = yue.options.extension -- 2119
	local resultCodes = nil -- 2120
	local resultError = nil -- 2121
	do -- 2122
		local _exp_0 = Path:getExt(inputFile) -- 2122
		if yueext == _exp_0 then -- 2122
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2123
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2124
				if not codes then -- 2125
					resultError = err -- 2126
					return -- 2127
				end -- 2125
				local extraGlobal -- 2128
				if isTIC80 then -- 2128
					extraGlobal = tic80APIs -- 2128
				else -- 2128
					extraGlobal = nil -- 2128
				end -- 2128
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2129
				if not success then -- 2130
					local diagnostics -- 2131
					do -- 2131
						local _accum_0 = { } -- 2131
						local _len_0 = 1 -- 2131
						for _index_0 = 1, #message do -- 2131
							local _des_0 = message[_index_0] -- 2131
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2131
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2132
							_len_0 = _len_0 + 1 -- 2132
						end -- 2131
						diagnostics = _accum_0 -- 2131
					end -- 2131
					resultError = table.concat(diagnostics, "\n") -- 2133
					return -- 2134
				end -- 2130
				if codes == "" then -- 2135
					resultCodes = "" -- 2136
					return nil -- 2137
				end -- 2135
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2138
				return resultCodes -- 2139
			end, function(success) -- 2124
				if not success then -- 2140
					if resultCodes == nil then -- 2141
						resultCodes = false -- 2142
					elseif resultCodes ~= "" then -- 2143
						resultCodes = false -- 2144
						resultError = "failed to save " .. tostring(outputFile) -- 2145
					end -- 2141
				end -- 2140
			end) -- 2124
		elseif "tl" == _exp_0 then -- 2146
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2147
			if isTIC80 then -- 2148
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2149
			end -- 2148
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2150
			if codes then -- 2151
				if isTIC80 then -- 2152
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2153
				end -- 2152
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2154
				if not Content:saveAsync(outputFile, resultCodes) then -- 2155
					resultCodes = false -- 2156
					resultError = "failed to save " .. tostring(outputFile) -- 2157
				end -- 2155
			else -- 2159
				resultCodes = false -- 2159
				resultError = err -- 2160
			end -- 2151
		elseif "xml" == _exp_0 then -- 2161
			local codes, err = xml.tolua(sourceCodes) -- 2162
			if codes then -- 2163
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2164
				if not Content:saveAsync(outputFile, resultCodes) then -- 2165
					resultCodes = false -- 2166
					resultError = "failed to save " .. tostring(outputFile) -- 2167
				end -- 2165
			else -- 2169
				resultCodes = false -- 2169
				resultError = err -- 2170
			end -- 2163
		end -- 2122
	end -- 2122
	wait(function() -- 2171
		return resultCodes ~= nil -- 2171
	end) -- 2171
	if resultCodes then -- 2172
		return resultCodes -- 2173
	else -- 2175
		return nil, resultError -- 2175
	end -- 2172
	return nil -- 2098
end -- 2098
HttpServer:postSchedule("/write", function(req) -- 2177
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2178
	local buildSucceeded = false -- 2179
	local _ <close> = setmetatable({ }, { -- 2180
		__close = function() -- 2180
			return finishUpdate(buildSucceeded) -- 2180
		end -- 2180
	}) -- 2180
	do -- 2181
		local _type_0 = type(req) -- 2181
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2181
		if _tab_0 then -- 2181
			local path -- 2181
			do -- 2181
				local _obj_0 = req.body -- 2181
				local _type_1 = type(_obj_0) -- 2181
				if "table" == _type_1 or "userdata" == _type_1 then -- 2181
					path = _obj_0.path -- 2181
				end -- 2181
			end -- 2181
			local content -- 2181
			do -- 2181
				local _obj_0 = req.body -- 2181
				local _type_1 = type(_obj_0) -- 2181
				if "table" == _type_1 or "userdata" == _type_1 then -- 2181
					content = _obj_0.content -- 2181
				end -- 2181
			end -- 2181
			if path ~= nil and content ~= nil then -- 2181
				if Content:saveAsync(path, content) then -- 2182
					do -- 2183
						local _exp_0 = Path:getExt(path) -- 2183
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2183
							if '' == Path:getExt(Path:getName(path)) then -- 2184
								local resultCodes = compileFileAsync(path, content) -- 2185
								buildSucceeded = resultCodes ~= nil -- 2186
								return { -- 2187
									success = true, -- 2187
									resultCodes = resultCodes -- 2187
								} -- 2187
							end -- 2184
						end -- 2183
					end -- 2183
					buildSucceeded = true -- 2188
					return { -- 2189
						success = true -- 2189
					} -- 2189
				end -- 2182
			end -- 2181
		end -- 2181
	end -- 2181
	return { -- 2177
		success = false -- 2177
	} -- 2177
end) -- 2177
local getWaProjectDirFromFile = nil -- 2191
HttpServer:postSchedule("/build", function(req) -- 2193
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2194
	local buildSucceeded = false -- 2195
	local _ <close> = setmetatable({ }, { -- 2196
		__close = function() -- 2196
			return finishUpdate(buildSucceeded) -- 2196
		end -- 2196
	}) -- 2196
	do -- 2197
		local _type_0 = type(req) -- 2197
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2197
		if _tab_0 then -- 2197
			local path -- 2197
			do -- 2197
				local _obj_0 = req.body -- 2197
				local _type_1 = type(_obj_0) -- 2197
				if "table" == _type_1 or "userdata" == _type_1 then -- 2197
					path = _obj_0.path -- 2197
				end -- 2197
			end -- 2197
			if path ~= nil then -- 2197
				local projectRoot = req.body.projectRoot -- 2198
				if Content:isdir(path) then -- 2199
					local projDir = getWaProjectDirFromFile(path) -- 2200
					if projDir then -- 2200
						local message = Wasm:buildWaAsync(projDir) -- 2201
						if message == "" then -- 2202
							return { -- 2203
								success = true -- 2203
							} -- 2203
						else -- 2205
							return { -- 2205
								success = false, -- 2205
								message = message -- 2205
							} -- 2205
						end -- 2202
					end -- 2200
				end -- 2199
				local _exp_0 = Path:getExt(path) -- 2206
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2207
					local content = Content:loadAsync(path) -- 2208
					if content then -- 2208
						local result = godotCheckAsync(path, content, false) -- 2209
						buildSucceeded = result.success and not result.skipped -- 2210
						return { -- 2211
							success = buildSucceeded, -- 2211
							resultCodes = "", -- 2211
							info = result.info -- 2211
						} -- 2211
					end -- 2208
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2212
					if '' == Path:getExt(Path:getName(path)) then -- 2213
						local content = Content:loadAsync(path) -- 2214
						if content then -- 2214
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2215
							if resultCodes then -- 2216
								buildSucceeded = true -- 2217
								return { -- 2218
									success = true, -- 2218
									resultCodes = resultCodes -- 2218
								} -- 2218
							end -- 2216
							return { -- 2219
								success = false, -- 2219
								message = compileError or "Compilation failed" -- 2219
							} -- 2219
						end -- 2214
					end -- 2213
				elseif "wa" == _exp_0 then -- 2220
					local projDir = getWaProjectDirFromFile(path) -- 2221
					if projDir then -- 2221
						local message = Wasm:buildWaAsync(projDir) -- 2222
						if message == "" then -- 2223
							return { -- 2224
								success = true -- 2224
							} -- 2224
						else -- 2226
							return { -- 2226
								success = false, -- 2226
								message = message -- 2226
							} -- 2226
						end -- 2223
					else -- 2228
						return { -- 2228
							success = false, -- 2228
							message = 'Wa file needs a project' -- 2228
						} -- 2228
					end -- 2221
				end -- 2206
			end -- 2197
		end -- 2197
	end -- 2197
	return { -- 2193
		success = false -- 2193
	} -- 2193
end) -- 2193
local extentionLevels = { -- 2231
	vs = 2, -- 2231
	bl = 2, -- 2232
	ts = 1, -- 2233
	tsx = 1, -- 2234
	tl = 1, -- 2235
	yue = 1, -- 2236
	xml = 1, -- 2237
	lua = 0 -- 2238
} -- 2230
local visitAssets -- 2240
visitAssets = function(path, workspace, builtin, recursive) -- 2240
	if recursive == nil then -- 2240
		recursive = true -- 2240
	end -- 2240
	local children = nil -- 2241
	local dirs = Content:getDirs(path) -- 2242
	for _index_0 = 1, #dirs do -- 2243
		local dir = dirs[_index_0] -- 2243
		local dirPath = Path(path, dir) -- 2244
		if workspace then -- 2245
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2246
				goto _continue_0 -- 2247
			end -- 2246
			if isIDEWebViewProfilePath(dirPath) then -- 2248
				goto _continue_0 -- 2248
			end -- 2248
		elseif dir == ".git" or dir == ".godot" then -- 2249
			goto _continue_0 -- 2250
		end -- 2245
		if not children then -- 2251
			children = { } -- 2251
		end -- 2251
		if recursive then -- 2252
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2253
		else -- 2255
			children[#children + 1] = { -- 2256
				key = dirPath, -- 2256
				dir = true, -- 2257
				title = dir, -- 2258
				builtin = builtin, -- 2259
				isLeaf = false -- 2260
			} -- 2255
		end -- 2252
		::_continue_0:: -- 2244
	end -- 2243
	local files = Content:getFiles(path) -- 2262
	local names = { } -- 2263
	for _index_0 = 1, #files do -- 2264
		local file = files[_index_0] -- 2264
		if (".DS_Store" == file) then -- 2265
			goto _continue_1 -- 2266
		end -- 2265
		local ext = Path:getExt(file) -- 2267
		if not extentionLevels[ext] then -- 2268
			names[file] = "" -- 2269
			goto _continue_1 -- 2270
		end -- 2268
		local name = Path:getName(file) -- 2271
		ext = names[name] -- 2272
		if ext then -- 2272
			local lv1 -- 2273
			do -- 2273
				local _exp_0 = extentionLevels[ext] -- 2273
				if _exp_0 ~= nil then -- 2273
					lv1 = _exp_0 -- 2273
				else -- 2273
					lv1 = -1 -- 2273
				end -- 2273
			end -- 2273
			ext = Path:getExt(file) -- 2274
			local lv2 -- 2275
			do -- 2275
				local _exp_0 = extentionLevels[ext] -- 2275
				if _exp_0 ~= nil then -- 2275
					lv2 = _exp_0 -- 2275
				else -- 2275
					lv2 = -1 -- 2275
				end -- 2275
			end -- 2275
			if lv2 > lv1 then -- 2276
				names[name] = ext -- 2277
			elseif lv2 == lv1 then -- 2278
				names[name .. '.' .. ext] = "" -- 2279
			end -- 2276
		else -- 2281
			ext = Path:getExt(file) -- 2281
			if not extentionLevels[ext] then -- 2282
				names[file] = "" -- 2283
			else -- 2285
				names[name] = ext -- 2285
			end -- 2282
		end -- 2272
		::_continue_1:: -- 2265
	end -- 2264
	do -- 2286
		local _accum_0 = { } -- 2286
		local _len_0 = 1 -- 2286
		for name, ext in pairs(names) do -- 2286
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2286
			_len_0 = _len_0 + 1 -- 2286
		end -- 2286
		files = _accum_0 -- 2286
	end -- 2286
	for _index_0 = 1, #files do -- 2287
		local file = files[_index_0] -- 2287
		if not children then -- 2288
			children = { } -- 2288
		end -- 2288
		children[#children + 1] = { -- 2290
			key = Path(path, file), -- 2290
			dir = false, -- 2291
			title = file, -- 2292
			builtin = builtin -- 2293
		} -- 2289
	end -- 2287
	if children then -- 2295
		table.sort(children, function(a, b) -- 2296
			if a.dir == b.dir then -- 2297
				return a.title < b.title -- 2298
			else -- 2300
				return a.dir -- 2300
			end -- 2297
		end) -- 2296
	end -- 2295
	return { -- 2302
		key = path, -- 2302
		dir = true, -- 2303
		title = Path:getFilename(path), -- 2304
		builtin = builtin, -- 2305
		isLeaf = not children, -- 2306
		children = children -- 2307
	} -- 2301
end -- 2240
HttpServer:post("/assets/children", function(req) -- 2310
	do -- 2311
		local _type_0 = type(req) -- 2311
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2311
		if _tab_0 then -- 2311
			local path -- 2311
			do -- 2311
				local _obj_0 = req.body -- 2311
				local _type_1 = type(_obj_0) -- 2311
				if "table" == _type_1 or "userdata" == _type_1 then -- 2311
					path = _obj_0.path -- 2311
				end -- 2311
			end -- 2311
			if path ~= nil then -- 2311
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2312
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2313
					return { -- 2313
						success = false -- 2313
					} -- 2313
				end -- 2313
				if workspace and isIDEWebViewProfilePath(path) then -- 2314
					return { -- 2314
						success = false -- 2314
					} -- 2314
				end -- 2314
				local node = visitAssets(path, workspace, builtin, false) -- 2315
				return { -- 2316
					success = true, -- 2316
					children = node.children or { } -- 2316
				} -- 2316
			end -- 2311
		end -- 2311
	end -- 2311
	return { -- 2310
		success = false -- 2310
	} -- 2310
end) -- 2310
HttpServer:post("/assets/files", function(req) -- 2318
	do -- 2319
		local _type_0 = type(req) -- 2319
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2319
		if _tab_0 then -- 2319
			local path -- 2319
			do -- 2319
				local _obj_0 = req.body -- 2319
				local _type_1 = type(_obj_0) -- 2319
				if "table" == _type_1 or "userdata" == _type_1 then -- 2319
					path = _obj_0.path -- 2319
				end -- 2319
			end -- 2319
			if path ~= nil then -- 2319
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2320
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2321
				if not (workspace or builtin) then -- 2322
					return { -- 2322
						success = false -- 2322
					} -- 2322
				end -- 2322
				if not (Content:exist(path) and Content:isdir(path)) then -- 2323
					return { -- 2323
						success = false -- 2323
					} -- 2323
				end -- 2323
				if workspace and isIDEWebViewProfilePath(path) then -- 2324
					return { -- 2324
						success = false -- 2324
					} -- 2324
				end -- 2324
				local globs = { -- 2325
					"**", -- 2325
					"!**/.DS_Store", -- 2325
					"!**/.godot/**" -- 2325
				} -- 2325
				if workspace then -- 2326
					globs = { -- 2328
						"**", -- 2328
						"!**/.DS_Store", -- 2328
						"!**/.upload/**", -- 2329
						"!**/.download/**", -- 2329
						"!**/.www/**", -- 2330
						"!**/.build/**", -- 2330
						"!**/.git/**", -- 2331
						"!**/.cache/**", -- 2331
						"!**/.godot/**", -- 2332
						"!**/node_modules/**" -- 2333
					} -- 2327
				end -- 2326
				local files -- 2335
				do -- 2335
					local _accum_0 = { } -- 2335
					local _len_0 = 1 -- 2335
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2335
					for _index_0 = 1, #_list_0 do -- 2335
						local file = _list_0[_index_0] -- 2335
						local fullPath = Path(path, file) -- 2336
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2337
							goto _continue_0 -- 2337
						end -- 2337
						_accum_0[_len_0] = fullPath -- 2338
						_len_0 = _len_0 + 1 -- 2336
						::_continue_0:: -- 2336
					end -- 2335
					files = _accum_0 -- 2335
				end -- 2335
				return { -- 2339
					success = true, -- 2339
					files = files -- 2339
				} -- 2339
			end -- 2319
		end -- 2319
	end -- 2319
	return { -- 2318
		success = false -- 2318
	} -- 2318
end) -- 2318
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2383
	local _tab_0 = { -- 2383
		{ -- 2384
			key = Path(Content.assetPath), -- 2384
			dir = true, -- 2385
			builtin = true, -- 2386
			title = zh and "内置资源" or "Built-in", -- 2387
			children = builtinChildren -- 2388
		} -- 2383
	} -- 2390
	local _obj_0 = workspace.children or { } -- 2390
	local _idx_0 = #_tab_0 + 1 -- 2390
	for _index_0 = 1, #_obj_0 do -- 2390
		local _value_0 = _obj_0[_index_0] -- 2390
		_tab_0[_idx_0] = _value_0 -- 2390
		_idx_0 = _idx_0 + 1 -- 2390
	end -- 2390
	return _tab_0 -- 2383
end -- 2383
HttpServer:post("/assets", function(req) -- 2341
	local Entry = require("Script.Dev.Entry") -- 2342
	local engineDev = Entry.getEngineDev() -- 2343
	local workspace -- 2344
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2344
		workspace = { } -- 2345
	else -- 2347
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2347
	end -- 2344
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2348
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2349
	readme.title = zh and "说明文档" or "Readme" -- 2350
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2351
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2352
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2353
	tools.title = zh and "开发工具" or "Tools" -- 2354
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2355
	font.title = zh and "字体" or "Font" -- 2356
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2357
	lib.title = zh and "程序库" or "Lib" -- 2358
	if engineDev then -- 2359
		local _list_0 = lib.children -- 2360
		for _index_0 = 1, #_list_0 do -- 2360
			local child = _list_0[_index_0] -- 2360
			if not (child.title == "Dora") then -- 2361
				goto _continue_0 -- 2361
			end -- 2361
			local title = zh and "zh-Hans" or "en" -- 2362
			do -- 2363
				local _accum_0 = { } -- 2363
				local _len_0 = 1 -- 2363
				local _list_1 = child.children -- 2363
				for _index_1 = 1, #_list_1 do -- 2363
					local c = _list_1[_index_1] -- 2363
					if c.title ~= title then -- 2363
						_accum_0[_len_0] = c -- 2363
						_len_0 = _len_0 + 1 -- 2363
					end -- 2363
				end -- 2363
				child.children = _accum_0 -- 2363
			end -- 2363
			break -- 2364
			::_continue_0:: -- 2361
		end -- 2360
	else -- 2366
		local _accum_0 = { } -- 2366
		local _len_0 = 1 -- 2366
		local _list_0 = lib.children -- 2366
		for _index_0 = 1, #_list_0 do -- 2366
			local child = _list_0[_index_0] -- 2366
			if child.title ~= "Dora" then -- 2366
				_accum_0[_len_0] = child -- 2366
				_len_0 = _len_0 + 1 -- 2366
			end -- 2366
		end -- 2366
		lib.children = _accum_0 -- 2366
	end -- 2359
	local builtinChildren = { -- 2367
		readme, -- 2367
		apiDoc, -- 2367
		tools, -- 2367
		font, -- 2367
		lib -- 2367
	} -- 2367
	if engineDev then -- 2368
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2369
		do -- 2370
			local _obj_0 = dev.children -- 2370
			_obj_0[#_obj_0 + 1] = { -- 2371
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2371
				dir = false, -- 2372
				builtin = true, -- 2373
				title = "init.yue" -- 2374
			} -- 2370
		end -- 2370
		builtinChildren[#builtinChildren + 1] = dev -- 2376
	end -- 2368
	return { -- 2378
		key = Content.writablePath, -- 2378
		dir = true, -- 2379
		root = true, -- 2380
		title = "Assets", -- 2381
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2382
	} -- 2377
end) -- 2341
HttpServer:post("/entry/list", function(req) -- 2394
	local Entry = require("Script.Dev.Entry") -- 2395
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2396
	res.success = true -- 2397
	return res -- 2398
end) -- 2394
HttpServer:post("/run/status", function() -- 2400
	local Entry = require("Script.Dev.Entry") -- 2401
	return Entry.getCurrentEntryStatus() -- 2402
end) -- 2400
local _anon_func_8 = function(explicitEntry) -- 2425
	if explicitEntry ~= nil then -- 2425
		return explicitEntry.kind -- 2425
	end -- 2425
	return nil -- 2425
end -- 2425
local _anon_func_9 = function(doraEntry) -- 2452
	if doraEntry ~= nil then -- 2452
		return doraEntry.root -- 2452
	end -- 2452
	return nil -- 2452
end -- 2452
local _anon_func_10 = function(doraEntry) -- 2457
	if doraEntry ~= nil then -- 2457
		return doraEntry.kind -- 2457
	end -- 2457
	return nil -- 2457
end -- 2457
HttpServer:postSchedule("/run", function(req) -- 2404
	do -- 2405
		local _type_0 = type(req) -- 2405
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2405
		if _tab_0 then -- 2405
			local file -- 2405
			do -- 2405
				local _obj_0 = req.body -- 2405
				local _type_1 = type(_obj_0) -- 2405
				if "table" == _type_1 or "userdata" == _type_1 then -- 2405
					file = _obj_0.file -- 2405
				end -- 2405
			end -- 2405
			if file ~= nil then -- 2405
				if not (type(file) == "string" and file ~= "") then -- 2406
					return { -- 2406
						success = false -- 2406
					} -- 2406
				end -- 2406
				if not Content:isAbsolutePath(file) then -- 2407
					local devFile = Path(Content.writablePath, file) -- 2408
					if Content:exist(devFile) then -- 2409
						file = devFile -- 2409
					end -- 2409
				end -- 2407
				local asProj = req.body.asProj -- 2410
				local isDir = Content:exist(file) and Content:isdir(file) -- 2411
				if isDir and asProj == false then -- 2412
					local scriptFile -- 2414
					local _list_0 = { -- 2414
						"lua", -- 2414
						"yue", -- 2414
						"tl", -- 2414
						"xml" -- 2414
					} -- 2414
					for _index_0 = 1, #_list_0 do -- 2414
						local ext = _list_0[_index_0] -- 2414
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2415
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2416
							scriptFile = candidate -- 2416
							break -- 2416
						end -- 2416
					end -- 2414
					if scriptFile then -- 2417
						file = scriptFile -- 2418
						isDir = false -- 2419
					else -- 2421
						return { -- 2421
							success = false -- 2421
						} -- 2421
					end -- 2417
				end -- 2412
				local Entry = require("Script.Dev.Entry") -- 2422
				local workDir -- 2423
				local explicitEntry -- 2424
				if not isDir then -- 2424
					explicitEntry = Director:findProjectEntry(file, false) -- 2424
				end -- 2424
				local doraEntry -- 2425
				if _anon_func_8(explicitEntry) == "dora" then -- 2425
					doraEntry = explicitEntry -- 2425
				end -- 2425
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2426
				if explicitGame and Path:getExt(file) == "lua" then -- 2427
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2429
					explicitGame = project and project.file == explicitEntry.file -- 2430
				end -- 2427
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2431
					local projectRoot = req.body.projectRoot -- 2432
					if isDir then -- 2433
						workDir = file -- 2434
					elseif explicitGame and asProj ~= true then -- 2435
						workDir = explicitEntry.root -- 2436
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2437
						workDir = projectRoot -- 2438
					else -- 2440
						workDir = getProjectDirFromFile(file) -- 2440
					end -- 2433
					local project -- 2442
					if explicitGame and asProj ~= true then -- 2442
						project = explicitEntry -- 2442
					else -- 2442
						project = Director:findProjectEntry(workDir or file) -- 2442
					end -- 2442
					if not project then -- 2443
						return { -- 2443
							success = false, -- 2443
							code = "NO_PROJECT_ENTRY", -- 2443
							err = "No supported project entry was found." -- 2443
						} -- 2443
					end -- 2443
					Entry.allClear() -- 2444
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2445
					local success, err = Entry.enterEntryAsync({ -- 2446
						entryName = "Project", -- 2446
						fileName = project.file, -- 2446
						workDir = project.root, -- 2446
						projectRoot = project.root, -- 2446
						projectKind = project.kind, -- 2446
						runKind = "project", -- 2446
						returnToEditor = req.body.returnToEditor == true -- 2446
					}) -- 2446
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2447
						local RunTransition = require("Script.Dev.RunTransition") -- 2448
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2449
					end -- 2447
					return { -- 2450
						success = success, -- 2450
						target = Path:getName(project.root), -- 2450
						err = err -- 2450
					} -- 2450
				else -- 2452
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2452
				end -- 2431
				Entry.allClear() -- 2453
				if doraEntry then -- 2454
					file = doraEntry.file -- 2454
				else -- 2454
					file = Path:replaceExt(file, "") -- 2454
				end -- 2454
				local entry = { -- 2456
					entryName = Path:getName(file), -- 2456
					fileName = file, -- 2457
					projectKind = _anon_func_10(doraEntry), -- 2457
					runKind = "file" -- 2458
				} -- 2455
				if workDir then -- 2459
					entry.workDir = workDir -- 2460
					entry.projectRoot = workDir -- 2461
				end -- 2459
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2462
				local success, err = Entry.enterEntryAsync(entry) -- 2463
				if success and not err and req.body.waitForFrame == true then -- 2464
					local RunTransition = require("Script.Dev.RunTransition") -- 2465
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2466
				end -- 2464
				return { -- 2467
					success = success, -- 2467
					err = err -- 2467
				} -- 2467
			end -- 2405
		end -- 2405
	end -- 2405
	return { -- 2404
		success = false -- 2404
	} -- 2404
end) -- 2404
local _anon_func_11 = function(result) -- 2509
	if result.success then -- 2509
		return nil -- 2509
	else -- 2509
		return "PREVIEW_FAILED" -- 2509
	end -- 2509
end -- 2509
HttpServer:postSchedule("/agent/preview", function(req) -- 2469
	local releaseAgent = AgentHost.acquire() -- 2470
	local _ <close> = setmetatable({ }, { -- 2471
		__close = function() -- 2471
			return releaseAgent() -- 2471
		end -- 2471
	}) -- 2471
	do -- 2472
		local _type_0 = type(req) -- 2472
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2472
		if _tab_0 then -- 2472
			local projectRoot -- 2472
			do -- 2472
				local _obj_0 = req.body -- 2472
				local _type_1 = type(_obj_0) -- 2472
				if "table" == _type_1 or "userdata" == _type_1 then -- 2472
					projectRoot = _obj_0.projectRoot -- 2472
				end -- 2472
			end -- 2472
			if projectRoot ~= nil then -- 2472
				if not getProjectSourceRoot(projectRoot) then -- 2473
					return { -- 2473
						success = false, -- 2473
						code = "INVALID_PROJECT", -- 2473
						message = "projectRoot must be an existing absolute directory" -- 2473
					} -- 2473
				end -- 2473
				local entryFile = req.body.entry or "init.lua" -- 2474
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2475
					return { -- 2475
						success = false, -- 2475
						code = "INVALID_ENTRY", -- 2475
						message = "entry must be a non-empty project-relative path" -- 2475
					} -- 2475
				end -- 2475
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2476
					0.5 -- 2476
				} -- 2476
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2477
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2478
					return { -- 2478
						success = false, -- 2478
						code = "INVALID_QUEUE_TIMEOUT", -- 2478
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2478
					} -- 2478
				end -- 2478
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2479
				local AgentOperation = require("Agent.Tool.Operation") -- 2480
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2481
				local requestId = AgentOperation.createOperationId() -- 2482
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2483
				if not enqueued.success then -- 2484
					return { -- 2484
						success = false, -- 2484
						code = "ENTRY_QUEUE_REJECTED", -- 2484
						message = enqueued.message -- 2484
					} -- 2484
				end -- 2484
				local queuedAt = App.runningTime -- 2485
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2486
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2487
						local state = agentEntryRunQueue:get(requestId) -- 2488
						agentEntryRunQueue:cancel(requestId) -- 2489
						return { -- 2491
							success = false, -- 2491
							code = "ENTRY_QUEUE_TIMEOUT", -- 2492
							message = "timed out waiting for the Dora entry runtime", -- 2493
							requestId = requestId, -- 2494
							queuePosition = state.position -- 2495
						} -- 2490
					end -- 2487
					sleep() -- 2496
				end -- 2486
				local queueWaitSeconds = App.runningTime - queuedAt -- 2497
				local _ <close> = setmetatable({ }, { -- 2498
					__close = function() -- 2498
						return agentEntryRunQueue:release(requestId) -- 2498
					end -- 2498
				}) -- 2498
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2499
				local Entry = require("Script.Dev.Entry") -- 2500
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2502
					workDir = projectRoot, -- 2502
					operationId = requestId, -- 2503
					print = function() end -- 2504
				}, Entry) -- 2501
				local result = preview({ -- 2506
					entry = entryFile, -- 2506
					captureAtSeconds = captureAtSeconds -- 2506
				}) -- 2506
				return { -- 2508
					success = result.success, -- 2508
					code = _anon_func_11(result), -- 2509
					message = result.message, -- 2510
					requestId = requestId, -- 2511
					queueWaitSeconds = queueWaitSeconds, -- 2512
					interruptedUserRun = result.interruptedUserRun, -- 2513
					files = result.files, -- 2514
					frames = result.frames -- 2515
				} -- 2507
			end -- 2472
		end -- 2472
	end -- 2472
	return { -- 2469
		success = false, -- 2469
		message = "invalid call" -- 2469
	} -- 2469
end) -- 2469
HttpServer:postSchedule("/agent/command", function(req) -- 2517
	local releaseAgent = AgentHost.acquire() -- 2518
	local _ <close> = setmetatable({ }, { -- 2519
		__close = function() -- 2519
			return releaseAgent() -- 2519
		end -- 2519
	}) -- 2519
	do -- 2520
		local _type_0 = type(req) -- 2520
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2520
		if _tab_0 then -- 2520
			local body = req.body -- 2520
			if body ~= nil then -- 2520
				local projectRoot = body.projectRoot -- 2521
				if not getProjectSourceRoot(projectRoot) then -- 2522
					return { -- 2522
						success = false, -- 2522
						code = "INVALID_PROJECT", -- 2522
						message = "projectRoot must be an existing absolute directory" -- 2522
					} -- 2522
				end -- 2522
				local AgentValidation = require("Agent.Tool.Validation") -- 2523
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2524
				if not validated.success then -- 2525
					return { -- 2525
						success = false, -- 2525
						code = "INVALID_COMMAND", -- 2525
						message = validated.message -- 2525
					} -- 2525
				end -- 2525
				local input = validated.value -- 2526
				local AgentCommand = require("Agent.Tool.Command") -- 2527
				local result = nil -- 2528
				local failure = nil -- 2529
				local promise = AgentCommand.executeCommand({ -- 2531
					workDir = projectRoot, -- 2531
					mode = input.mode, -- 2532
					code = input.code, -- 2533
					command = input.command, -- 2534
					cwd = input.cwd, -- 2535
					timeoutSeconds = input.timeoutSeconds -- 2536
				}) -- 2530
				promise:addCallbacks((function(_, value) -- 2537
					result = value -- 2537
				end), (function(_, err) -- 2537
					failure = tostring(err) -- 2537
				end)) -- 2537
				wait(function() -- 2538
					return result ~= nil or failure ~= nil -- 2538
				end) -- 2538
				if failure then -- 2539
					return { -- 2539
						success = false, -- 2539
						code = "COMMAND_BRIDGE_FAILED", -- 2539
						message = failure -- 2539
					} -- 2539
				end -- 2539
				if not result.success then -- 2540
					result.code = "COMMAND_FAILED" -- 2541
				end -- 2540
				return result -- 2542
			end -- 2520
		end -- 2520
	end -- 2520
	return { -- 2517
		success = false, -- 2517
		code = "INVALID_COMMAND", -- 2517
		message = "invalid call" -- 2517
	} -- 2517
end) -- 2517
HttpServer:post("/run/show", function(req) -- 2544
	local Entry = require("Script.Dev.Entry") -- 2545
	local status = Entry.getCurrentEntryStatus() -- 2546
	if not (status.returnToEditor and status.runId == req.body.runId) then -- 2547
		return { -- 2547
			success = false -- 2547
		} -- 2547
	end -- 2547
	if App.webIDEEnabled then -- 2548
		emit("AppWebView", "/ide/hide", false) -- 2548
	end -- 2548
	return { -- 2549
		success = true -- 2549
	} -- 2549
end) -- 2544
HttpServer:postSchedule("/stop", function(req) -- 2551
	local Entry = require("Script.Dev.Entry") -- 2552
	if req.body and req.body.runId then -- 2553
		local status = Entry.getCurrentEntryStatus() -- 2554
		if not (status.running and status.runId == req.body.runId) then -- 2555
			return { -- 2555
				success = false -- 2555
			} -- 2555
		end -- 2555
	end -- 2553
	return { -- 2556
		success = Entry.stop() -- 2556
	} -- 2556
end) -- 2551
local minifyAsync -- 2558
minifyAsync = function(sourcePath, minifyPath) -- 2558
	if not Content:exist(sourcePath) then -- 2559
		return -- 2559
	end -- 2559
	local Entry = require("Script.Dev.Entry") -- 2560
	local errors = { } -- 2561
	local files = Entry.getAllFiles(sourcePath, { -- 2562
		"lua" -- 2562
	}, true) -- 2562
	do -- 2563
		local _accum_0 = { } -- 2563
		local _len_0 = 1 -- 2563
		for _index_0 = 1, #files do -- 2563
			local file = files[_index_0] -- 2563
			if file:sub(1, 1) ~= '.' then -- 2563
				_accum_0[_len_0] = file -- 2563
				_len_0 = _len_0 + 1 -- 2563
			end -- 2563
		end -- 2563
		files = _accum_0 -- 2563
	end -- 2563
	local paths -- 2564
	do -- 2564
		local _tbl_0 = { } -- 2564
		for _index_0 = 1, #files do -- 2564
			local file = files[_index_0] -- 2564
			_tbl_0[Path:getPath(file)] = true -- 2564
		end -- 2564
		paths = _tbl_0 -- 2564
	end -- 2564
	for path in pairs(paths) do -- 2565
		Content:mkdir(Path(minifyPath, path)) -- 2565
	end -- 2565
	local _ <close> = setmetatable({ }, { -- 2566
		__close = function() -- 2566
			package.loaded["luaminify.FormatMini"] = nil -- 2567
			package.loaded["luaminify.ParseLua"] = nil -- 2568
			package.loaded["luaminify.Scope"] = nil -- 2569
			package.loaded["luaminify.Util"] = nil -- 2570
		end -- 2566
	}) -- 2566
	local FormatMini -- 2571
	do -- 2571
		local _obj_0 = require("luaminify") -- 2571
		FormatMini = _obj_0.FormatMini -- 2571
	end -- 2571
	local fileCount = #files -- 2572
	local count = 0 -- 2573
	for _index_0 = 1, #files do -- 2574
		local file = files[_index_0] -- 2574
		thread(function() -- 2575
			local _ <close> = setmetatable({ }, { -- 2576
				__close = function() -- 2576
					count = count + 1 -- 2576
				end -- 2576
			}) -- 2576
			local input = Path(sourcePath, file) -- 2577
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2578
			if Content:exist(input) then -- 2579
				local sourceCodes = Content:loadAsync(input) -- 2580
				local res, err = FormatMini(sourceCodes) -- 2581
				if res then -- 2582
					Content:saveAsync(output, res) -- 2583
					return print("Minify " .. tostring(file)) -- 2584
				else -- 2586
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2586
				end -- 2582
			else -- 2588
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2588
			end -- 2579
		end) -- 2575
		sleep() -- 2589
	end -- 2574
	wait(function() -- 2590
		return count == fileCount -- 2590
	end) -- 2590
	if #errors > 0 then -- 2591
		print(table.concat(errors, '\n')) -- 2592
	end -- 2591
	print("Obfuscation done.") -- 2593
	return files -- 2594
end -- 2558
local zipping = false -- 2596
HttpServer:postSchedule("/zip", function(req) -- 2597
	do -- 2598
		local _type_0 = type(req) -- 2598
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2598
		if _tab_0 then -- 2598
			local path -- 2598
			do -- 2598
				local _obj_0 = req.body -- 2598
				local _type_1 = type(_obj_0) -- 2598
				if "table" == _type_1 or "userdata" == _type_1 then -- 2598
					path = _obj_0.path -- 2598
				end -- 2598
			end -- 2598
			local zipFile -- 2598
			do -- 2598
				local _obj_0 = req.body -- 2598
				local _type_1 = type(_obj_0) -- 2598
				if "table" == _type_1 or "userdata" == _type_1 then -- 2598
					zipFile = _obj_0.zipFile -- 2598
				end -- 2598
			end -- 2598
			local obfuscated -- 2598
			do -- 2598
				local _obj_0 = req.body -- 2598
				local _type_1 = type(_obj_0) -- 2598
				if "table" == _type_1 or "userdata" == _type_1 then -- 2598
					obfuscated = _obj_0.obfuscated -- 2598
				end -- 2598
			end -- 2598
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2598
				if zipping then -- 2599
					goto failed -- 2599
				end -- 2599
				zipping = true -- 2600
				local _ <close> = setmetatable({ }, { -- 2601
					__close = function() -- 2601
						zipping = false -- 2601
					end -- 2601
				}) -- 2601
				if not Content:exist(path) then -- 2602
					goto failed -- 2602
				end -- 2602
				Content:mkdir(Path:getPath(zipFile)) -- 2603
				if obfuscated then -- 2604
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2605
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2606
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2607
					Content:remove(scriptPath) -- 2608
					Content:remove(obfuscatedPath) -- 2609
					Content:remove(tempPath) -- 2610
					Content:mkdir(scriptPath) -- 2611
					Content:mkdir(obfuscatedPath) -- 2612
					Content:mkdir(tempPath) -- 2613
					if not Content:copyAsync(path, tempPath) then -- 2614
						goto failed -- 2614
					end -- 2614
					local Entry = require("Script.Dev.Entry") -- 2615
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2616
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2617
						"tl", -- 2617
						"yue", -- 2617
						"lua", -- 2617
						"ts", -- 2617
						"tsx", -- 2617
						"vs", -- 2617
						"bl", -- 2617
						"xml", -- 2617
						"wa", -- 2617
						"mod" -- 2617
					}, true) -- 2617
					for _index_0 = 1, #scriptFiles do -- 2618
						local file = scriptFiles[_index_0] -- 2618
						Content:remove(Path(tempPath, file)) -- 2619
					end -- 2618
					for _index_0 = 1, #luaFiles do -- 2620
						local file = luaFiles[_index_0] -- 2620
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2621
					end -- 2620
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2622
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2623
					end) then -- 2622
						goto failed -- 2622
					end -- 2622
					return { -- 2624
						success = true -- 2624
					} -- 2624
				else -- 2626
					local includeFile -- 2626
					includeFile = function(file) -- 2626
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2627
					end -- 2626
					do -- 2628
						local limits = req.body.previewLimits -- 2628
						if limits then -- 2628
							local count, total = 0, 0 -- 2629
							local _list_0 = Content:getAllFiles(path) -- 2630
							for _index_0 = 1, #_list_0 do -- 2630
								local file = _list_0[_index_0] -- 2630
								if not includeFile(file) then -- 2631
									goto _continue_0 -- 2631
								end -- 2631
								local size = Content:getAttr(Path(path, file)) or 0 -- 2632
								count = count + 1 -- 2633
								total = total + size -- 2634
								if count > limits.files or size > limits.single or total > limits.total then -- 2635
									return { -- 2636
										success = false, -- 2636
										limitExceeded = true -- 2636
									} -- 2636
								end -- 2635
								::_continue_0:: -- 2631
							end -- 2630
						end -- 2628
					end -- 2628
					return { -- 2637
						success = Content:zipAsync(path, zipFile, includeFile) -- 2637
					} -- 2637
				end -- 2604
			end -- 2598
		end -- 2598
	end -- 2598
	::failed:: -- 2638
	return { -- 2597
		success = false -- 2597
	} -- 2597
end) -- 2597
HttpServer:postSchedule("/unzip", function(req) -- 2640
	do -- 2641
		local _type_0 = type(req) -- 2641
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2641
		if _tab_0 then -- 2641
			local zipFile -- 2641
			do -- 2641
				local _obj_0 = req.body -- 2641
				local _type_1 = type(_obj_0) -- 2641
				if "table" == _type_1 or "userdata" == _type_1 then -- 2641
					zipFile = _obj_0.zipFile -- 2641
				end -- 2641
			end -- 2641
			local path -- 2641
			do -- 2641
				local _obj_0 = req.body -- 2641
				local _type_1 = type(_obj_0) -- 2641
				if "table" == _type_1 or "userdata" == _type_1 then -- 2641
					path = _obj_0.path -- 2641
				end -- 2641
			end -- 2641
			if zipFile ~= nil and path ~= nil then -- 2641
				return { -- 2642
					success = Content:unzipAsync(zipFile, path, function(file) -- 2642
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2643
					end) -- 2642
				} -- 2642
			end -- 2641
		end -- 2641
	end -- 2641
	return { -- 2640
		success = false -- 2640
	} -- 2640
end) -- 2640
HttpServer:post("/editing-info", function(req) -- 2645
	local Entry = require("Script.Dev.Entry") -- 2646
	local config = Entry.getConfig() -- 2647
	local _type_0 = type(req) -- 2648
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2648
	local _match_0 = false -- 2648
	if _tab_0 then -- 2648
		local editingInfo -- 2648
		do -- 2648
			local _obj_0 = req.body -- 2648
			local _type_1 = type(_obj_0) -- 2648
			if "table" == _type_1 or "userdata" == _type_1 then -- 2648
				editingInfo = _obj_0.editingInfo -- 2648
			end -- 2648
		end -- 2648
		if editingInfo ~= nil then -- 2648
			_match_0 = true -- 2648
			config.editingInfo = editingInfo -- 2649
			return { -- 2650
				success = true -- 2650
			} -- 2650
		end -- 2648
	end -- 2648
	if not _match_0 then -- 2648
		if not (config.editingInfo ~= nil) then -- 2652
			local folder -- 2653
			if App.locale:match('^zh') then -- 2653
				folder = 'zh-Hans' -- 2653
			else -- 2653
				folder = 'en' -- 2653
			end -- 2653
			config.editingInfo = json.encode({ -- 2655
				index = 0, -- 2655
				files = { -- 2657
					{ -- 2658
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2658
						title = "welcome.md" -- 2659
					} -- 2657
				} -- 2656
			}) -- 2654
		end -- 2652
		return { -- 2663
			success = true, -- 2663
			editingInfo = config.editingInfo -- 2663
		} -- 2663
	end -- 2648
end) -- 2645
HttpServer:post("/command", function(req) -- 2665
	do -- 2666
		local _type_0 = type(req) -- 2666
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2666
		if _tab_0 then -- 2666
			local code -- 2666
			do -- 2666
				local _obj_0 = req.body -- 2666
				local _type_1 = type(_obj_0) -- 2666
				if "table" == _type_1 or "userdata" == _type_1 then -- 2666
					code = _obj_0.code -- 2666
				end -- 2666
			end -- 2666
			local log -- 2666
			do -- 2666
				local _obj_0 = req.body -- 2666
				local _type_1 = type(_obj_0) -- 2666
				if "table" == _type_1 or "userdata" == _type_1 then -- 2666
					log = _obj_0.log -- 2666
				end -- 2666
			end -- 2666
			if code ~= nil and log ~= nil then -- 2666
				emit("AppCommand", code, log) -- 2667
				return { -- 2668
					success = true -- 2668
				} -- 2668
			end -- 2666
		end -- 2666
	end -- 2666
	return { -- 2665
		success = false -- 2665
	} -- 2665
end) -- 2665
HttpServer:post("/log/save", function() -- 2670
	local folder = ".download" -- 2671
	local fullLogFile = "dora_full_logs.txt" -- 2672
	local fullFolder = Path(Content.writablePath, folder) -- 2673
	Content:mkdir(fullFolder) -- 2674
	local logPath = Path(fullFolder, fullLogFile) -- 2675
	if App:saveLog(logPath) then -- 2676
		return { -- 2677
			success = true, -- 2677
			path = Path(folder, fullLogFile) -- 2677
		} -- 2677
	end -- 2676
	return { -- 2670
		success = false -- 2670
	} -- 2670
end) -- 2670
local tailLines -- 2679
tailLines = function(text, count) -- 2679
	local lines = { } -- 2680
	text = text:gsub("\r\n", "\n") -- 2681
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2682
		lines[#lines + 1] = line -- 2683
	end -- 2682
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2684
		table.remove(lines) -- 2685
	end -- 2684
	local start = math.max(1, #lines - count + 1) -- 2686
	local out = { } -- 2687
	for i = start, #lines do -- 2688
		out[#out + 1] = lines[i] -- 2689
	end -- 2688
	return table.concat(out, "\n") -- 2690
end -- 2679
HttpServer:post("/log", function(req) -- 2692
	local count = 100 -- 2693
	if req and req.body and req.body.count ~= nil then -- 2694
		count = req.body.count -- 2695
	end -- 2694
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2696
		return { -- 2697
			success = false, -- 2697
			message = "count must be a positive integer" -- 2697
		} -- 2697
	end -- 2696
	local folder = ".download" -- 2698
	local fullLogFile = "dora_full_logs.txt" -- 2699
	local fullFolder = Path(Content.writablePath, folder) -- 2700
	Content:mkdir(fullFolder) -- 2701
	local logPath = Path(fullFolder, fullLogFile) -- 2702
	if App:saveLog(logPath) then -- 2703
		local text = Content:load(logPath) -- 2704
		if text then -- 2705
			return { -- 2706
				success = true, -- 2706
				log = tailLines(text, count) -- 2706
			} -- 2706
		else -- 2708
			return { -- 2708
				success = false, -- 2708
				message = "failed to read log" -- 2708
			} -- 2708
		end -- 2705
	else -- 2710
		return { -- 2710
			success = false, -- 2710
			message = "failed to save log" -- 2710
		} -- 2710
	end -- 2703
	return { -- 2692
		success = false -- 2692
	} -- 2692
end) -- 2692
HttpServer:post("/yarn/check", function(req) -- 2712
	local yarncompile = require("yarncompile") -- 2713
	do -- 2714
		local _type_0 = type(req) -- 2714
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2714
		if _tab_0 then -- 2714
			local code -- 2714
			do -- 2714
				local _obj_0 = req.body -- 2714
				local _type_1 = type(_obj_0) -- 2714
				if "table" == _type_1 or "userdata" == _type_1 then -- 2714
					code = _obj_0.code -- 2714
				end -- 2714
			end -- 2714
			if code ~= nil then -- 2714
				local jsonObject = json.decode(code) -- 2715
				if jsonObject then -- 2715
					local errors = { } -- 2716
					local _list_0 = jsonObject.nodes -- 2717
					for _index_0 = 1, #_list_0 do -- 2717
						local node = _list_0[_index_0] -- 2717
						local title, body = node.title, node.body -- 2718
						local luaCode, err = yarncompile(body) -- 2719
						if not luaCode then -- 2719
							errors[#errors + 1] = title .. ":" .. err -- 2720
						end -- 2719
					end -- 2717
					return { -- 2721
						success = true, -- 2721
						syntaxError = table.concat(errors, "\n\n") -- 2721
					} -- 2721
				end -- 2715
			end -- 2714
		end -- 2714
	end -- 2714
	return { -- 2712
		success = false -- 2712
	} -- 2712
end) -- 2712
HttpServer:post("/yarn/check-file", function(req) -- 2723
	local yarncompile = require("yarncompile") -- 2724
	do -- 2725
		local _type_0 = type(req) -- 2725
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2725
		if _tab_0 then -- 2725
			local code -- 2725
			do -- 2725
				local _obj_0 = req.body -- 2725
				local _type_1 = type(_obj_0) -- 2725
				if "table" == _type_1 or "userdata" == _type_1 then -- 2725
					code = _obj_0.code -- 2725
				end -- 2725
			end -- 2725
			if code ~= nil then -- 2725
				local res, _, err = yarncompile(code, true) -- 2726
				if not res then -- 2726
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2727
					return { -- 2728
						success = false, -- 2728
						message = message, -- 2728
						line = line, -- 2728
						column = column, -- 2728
						node = node -- 2728
					} -- 2728
				end -- 2726
			end -- 2725
		end -- 2725
	end -- 2725
	return { -- 2723
		success = true -- 2723
	} -- 2723
end) -- 2723
getWaProjectDirFromFile = function(file) -- 2730
	local current -- 2731
	if Content:isdir(file) then -- 2731
		current = file -- 2731
	else -- 2731
		current = Path:getPath(file) -- 2731
	end -- 2731
	if current == "" then -- 2732
		return nil -- 2732
	end -- 2732
	repeat -- 2733
		local modPath = Path(current, "wa.mod") -- 2734
		if Content:exist(modPath) then -- 2735
			return current, modPath -- 2736
		end -- 2735
		local parent = Path:getPath(current) -- 2737
		if parent == "" or parent == current then -- 2738
			break -- 2738
		end -- 2738
		current = parent -- 2739
	until false -- 2733
	return nil -- 2741
end -- 2730
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2743
	do -- 2744
		local _type_0 = type(req) -- 2744
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2744
		if _tab_0 then -- 2744
			local path -- 2744
			do -- 2744
				local _obj_0 = req.body -- 2744
				local _type_1 = type(_obj_0) -- 2744
				if "table" == _type_1 or "userdata" == _type_1 then -- 2744
					path = _obj_0.path -- 2744
				end -- 2744
			end -- 2744
			if path ~= nil then -- 2744
				local projDir = getWaProjectDirFromFile(path) -- 2745
				if projDir then -- 2745
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2746
					if not Content:exist(sourceDoraPath) then -- 2747
						return { -- 2748
							success = false, -- 2748
							message = "missing dora template" -- 2748
						} -- 2748
					end -- 2747
					local targetVendorPath = Path(projDir, "vendor") -- 2749
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2750
					if not Content:exist(targetVendorPath) then -- 2751
						if not Content:mkdir(targetVendorPath) then -- 2752
							return { -- 2753
								success = false, -- 2753
								message = "failed to create vendor folder" -- 2753
							} -- 2753
						end -- 2752
					elseif not Content:isdir(targetVendorPath) then -- 2754
						return { -- 2755
							success = false, -- 2755
							message = "vendor path is not a folder" -- 2755
						} -- 2755
					end -- 2751
					if Content:exist(targetDoraPath) then -- 2756
						if not Content:remove(targetDoraPath) then -- 2757
							return { -- 2758
								success = false, -- 2758
								message = "failed to remove old dora" -- 2758
							} -- 2758
						end -- 2757
					end -- 2756
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2759
						return { -- 2760
							success = false, -- 2760
							message = "failed to copy dora" -- 2760
						} -- 2760
					end -- 2759
					return { -- 2761
						success = true -- 2761
					} -- 2761
				else -- 2763
					return { -- 2763
						success = false, -- 2763
						message = 'Wa file needs a project' -- 2763
					} -- 2763
				end -- 2745
			end -- 2744
		end -- 2744
	end -- 2744
	return { -- 2743
		success = false, -- 2743
		message = "invalid call" -- 2743
	} -- 2743
end) -- 2743
HttpServer:postSchedule("/wa/build", function(req) -- 2765
	do -- 2766
		local _type_0 = type(req) -- 2766
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2766
		if _tab_0 then -- 2766
			local path -- 2766
			do -- 2766
				local _obj_0 = req.body -- 2766
				local _type_1 = type(_obj_0) -- 2766
				if "table" == _type_1 or "userdata" == _type_1 then -- 2766
					path = _obj_0.path -- 2766
				end -- 2766
			end -- 2766
			if path ~= nil then -- 2766
				local projDir = getWaProjectDirFromFile(path) -- 2767
				if projDir then -- 2767
					local message = Wasm:buildWaAsync(projDir) -- 2768
					if message == "" then -- 2769
						return { -- 2770
							success = true -- 2770
						} -- 2770
					else -- 2772
						return { -- 2772
							success = false, -- 2772
							message = message -- 2772
						} -- 2772
					end -- 2769
				else -- 2774
					return { -- 2774
						success = false, -- 2774
						message = 'Wa file needs a project' -- 2774
					} -- 2774
				end -- 2767
			end -- 2766
		end -- 2766
	end -- 2766
	return { -- 2775
		success = false, -- 2775
		message = 'failed to build' -- 2775
	} -- 2775
end) -- 2765
HttpServer:postSchedule("/wa/format", function(req) -- 2777
	do -- 2778
		local _type_0 = type(req) -- 2778
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2778
		if _tab_0 then -- 2778
			local file -- 2778
			do -- 2778
				local _obj_0 = req.body -- 2778
				local _type_1 = type(_obj_0) -- 2778
				if "table" == _type_1 or "userdata" == _type_1 then -- 2778
					file = _obj_0.file -- 2778
				end -- 2778
			end -- 2778
			if file ~= nil then -- 2778
				local code = Wasm:formatWaAsync(file) -- 2779
				if code == "" then -- 2780
					return { -- 2781
						success = false -- 2781
					} -- 2781
				else -- 2783
					return { -- 2783
						success = true, -- 2783
						code = code -- 2783
					} -- 2783
				end -- 2780
			end -- 2778
		end -- 2778
	end -- 2778
	return { -- 2784
		success = false -- 2784
	} -- 2784
end) -- 2777
HttpServer:postSchedule("/wa/create", function(req) -- 2786
	do -- 2787
		local _type_0 = type(req) -- 2787
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2787
		if _tab_0 then -- 2787
			local path -- 2787
			do -- 2787
				local _obj_0 = req.body -- 2787
				local _type_1 = type(_obj_0) -- 2787
				if "table" == _type_1 or "userdata" == _type_1 then -- 2787
					path = _obj_0.path -- 2787
				end -- 2787
			end -- 2787
			if path ~= nil then -- 2787
				return require("Script.Dev.ProjectCreate").createWa(path) -- 2788
			end -- 2787
		end -- 2787
	end -- 2787
	return { -- 2786
		success = false, -- 2786
		message = "invalid call" -- 2786
	} -- 2786
end) -- 2786
local tsSnapshots = { -- 2791
	readBatch = package.loaded["dora.read_compiler_files"], -- 2791
	trim = package.loaded["dora.trim_compiler_cache"], -- 2792
	editorId = 0, -- 2793
	cacheBytes = 16 * 1024 * 1024, -- 2794
	globs = { -- 2798
		"**.ts", -- 2798
		"**.tsx", -- 2799
		"**.lua", -- 2800
		"!**/.*/**", -- 2801
		"!**/node_modules/**", -- 2802
		"!**/CMakeFiles/**" -- 2803
	} -- 2797
} -- 2790
local compilerDeclarationRoot -- 2805
compilerDeclarationRoot = function() -- 2805
	local locale -- 2806
	if App.locale:match('^zh') then -- 2806
		locale = 'zh-Hans' -- 2806
	else -- 2806
		locale = 'en' -- 2806
	end -- 2806
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2807
end -- 2805
local compilerDefaultLib -- 2809
compilerDefaultLib = function() -- 2809
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2809
end -- 2809
tsSnapshots.collect = function(trim) -- 2811
	if trim == nil then -- 2811
		trim = false -- 2811
	end -- 2811
	if not App.idled then -- 2812
		return -- 2812
	end -- 2812
	local Entry = require("Script.Dev.Entry") -- 2813
	if Entry.getCurrentEntryStatus().running then -- 2814
		return -- 2814
	end -- 2814
	collectgarbage() -- 2815
	if trim and tsSnapshots.trim then -- 2816
		return tsSnapshots.trim() -- 2816
	end -- 2816
end -- 2811
tsSnapshots.pack = function(files, root, id, previous) -- 2820
	local base = tsSnapshots.previous -- 2821
	if not (base and previous == base.id and root == base.root) then -- 2822
		base = nil -- 2822
	end -- 2822
	local contents, contentIds, entries = { }, { }, { } -- 2823
	local total = 0 -- 2824
	for _index_0 = 1, #files do -- 2825
		local entry = files[_index_0] -- 2825
		local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2826
		total = total + (#file + #content) -- 2827
		if base and base.files[file] == content then -- 2828
			entries[#entries + 1] = { -- 2829
				file = file, -- 2829
				moduleName = moduleName, -- 2829
				sourcePath = sourcePath, -- 2829
				unchanged = true -- 2829
			} -- 2829
			goto _continue_0 -- 2830
		end -- 2828
		local first = contentIds[#content] -- 2833
		local index = first -- 2834
		if first and contents[first] ~= content then -- 2835
			index = contentIds[content] -- 2836
		end -- 2835
		if not index then -- 2837
			index = #contents + 1 -- 2838
			contents[index] = content -- 2839
			if first then -- 2840
				contentIds[content] = index -- 2841
			else -- 2843
				contentIds[#content] = index -- 2843
			end -- 2840
		end -- 2837
		entries[#entries + 1] = { -- 2844
			file = file, -- 2844
			moduleName = moduleName, -- 2844
			sourcePath = sourcePath, -- 2844
			index = index -- 2844
		} -- 2844
		::_continue_0:: -- 2826
	end -- 2825
	if HttpServer.wsConnectionCount > 0 then -- 2845
		local remaining = tsSnapshots.cacheBytes -- 2848
		if total > remaining then -- 2849
			if App.idled and not tsSnapshots.collecting then -- 2852
				tsSnapshots.collecting = true -- 2853
				Director.systemScheduler:schedule(once(function() -- 2854
					sleep() -- 2855
					tsSnapshots.collecting = false -- 2856
					return tsSnapshots.collect() -- 2857
				end)) -- 2854
			end -- 2852
			do -- 2858
				local _accum_0 = { } -- 2858
				local _len_0 = 1 -- 2858
				for _index_0 = 1, #files do -- 2858
					local entry = files[_index_0] -- 2858
					_accum_0[_len_0] = entry -- 2858
					_len_0 = _len_0 + 1 -- 2858
				end -- 2858
				files = _accum_0 -- 2858
			end -- 2858
			table.sort(files, function(a, b) -- 2859
				local sa, sb = #a.file + #a.content, #b.file + #b.content -- 2860
				if sa == sb then -- 2861
					return a.file < b.file -- 2861
				else -- 2861
					return sa < sb -- 2861
				end -- 2861
			end) -- 2859
		end -- 2849
		local byPath = { } -- 2862
		for _index_0 = 1, #files do -- 2863
			local _des_0 = files[_index_0] -- 2863
			local file, content = _des_0.file, _des_0.content -- 2863
			local cost = #file + #content -- 2864
			if cost > remaining then -- 2865
				break -- 2865
			end -- 2865
			byPath[file] = content -- 2866
			remaining = remaining - cost -- 2867
		end -- 2863
		tsSnapshots.previous = { -- 2868
			id = id, -- 2868
			root = root, -- 2868
			files = byPath -- 2868
		} -- 2868
	end -- 2845
	return { -- 2869
		contents = contents, -- 2869
		entries = entries, -- 2869
		baseId = base and base.id -- 2869
	} -- 2869
end -- 2820
local _anon_func_12 = function(file) -- 2913
	local _val_0 = Path:getExt(file) -- 2913
	return "ts" == _val_0 or "tsx" == _val_0 -- 2913
end -- 2913
local collectTSVirtualFiles -- 2871
collectTSVirtualFiles = function(sourceRoot, sourceFiles) -- 2871
	if sourceFiles == nil then -- 2871
		sourceFiles = nil -- 2871
	end -- 2871
	local files = { } -- 2872
	local seen = { } -- 2873
	local paths, loaded = { }, { } -- 2874
	local sliceStarted = App.runningTime -- 2877
	local yieldIfNeeded -- 2878
	yieldIfNeeded = function() -- 2878
		if App.runningTime - sliceStarted >= 0.004 then -- 2879
			sleep() -- 2880
			sliceStarted = App.runningTime -- 2881
		end -- 2879
	end -- 2878
	local addFile -- 2882
	addFile = function(file, moduleName, virtualFile) -- 2882
		if moduleName == nil then -- 2882
			moduleName = nil -- 2882
		end -- 2882
		if virtualFile == nil then -- 2882
			virtualFile = nil -- 2882
		end -- 2882
		local targetFile = virtualFile or file -- 2883
		do -- 2884
			local entry = seen[targetFile] -- 2884
			if entry then -- 2884
				if moduleName and moduleName ~= "" then -- 2885
					entry.moduleName = moduleName -- 2885
				end -- 2885
				return -- 2886
			end -- 2884
		end -- 2884
		yieldIfNeeded() -- 2887
		if loaded[file] == nil then -- 2890
			if sourceFiles and sourceFiles[file] then -- 2891
				loaded[file] = sourceFiles[file] -- 2892
			else -- 2894
				paths[#paths + 1] = file -- 2894
				loaded[file] = (tsSnapshots.previous and tsSnapshots.previous.files[targetFile]) or false -- 2895
			end -- 2891
		end -- 2890
		local entry = { -- 2896
			file = targetFile, -- 2896
			content = file -- 2896
		} -- 2896
		if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2897
			entry.sourcePath = file -- 2897
		end -- 2897
		if moduleName and moduleName ~= "" then -- 2898
			entry.moduleName = moduleName -- 2898
		end -- 2898
		seen[targetFile] = entry -- 2899
		files[#files + 1] = entry -- 2900
	end -- 2882
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2901
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2902
		local builtinPrefix -- 2904
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2904
			builtinPrefix = "Script/" -- 2905
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2906
			builtinPrefix = "" -- 2907
		else -- 2909
			builtinPrefix = nil -- 2909
		end -- 2904
		local _list_0 = Content:glob(sourceRoot, tsSnapshots.globs, nil, false) -- 2910
		for _index_0 = 1, #_list_0 do -- 2910
			local subFile = _list_0[_index_0] -- 2910
			local file = Path(sourceRoot, subFile) -- 2911
			local moduleName = nil -- 2912
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2913
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2914
				if relative then -- 2914
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2915
				end -- 2914
			end -- 2913
			addFile(file, moduleName) -- 2916
		end -- 2910
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2917
		if Content:isdir(libraryRoot) then -- 2918
			local _list_1 = Content:glob(libraryRoot, tsSnapshots.globs, nil, false) -- 2919
			for _index_0 = 1, #_list_1 do -- 2919
				local subFile = _list_1[_index_0] -- 2919
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2920
			end -- 2919
		end -- 2918
	end -- 2901
	local _list_0 = { -- 2921
		"Dev", -- 2921
		"Tools" -- 2921
	} -- 2921
	for _index_0 = 1, #_list_0 do -- 2921
		local namespace = _list_0[_index_0] -- 2921
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2922
		if Content:isdir(builtinRoot) then -- 2923
			local _list_1 = Content:glob(builtinRoot, tsSnapshots.globs, nil, false) -- 2924
			for _index_1 = 1, #_list_1 do -- 2924
				local subFile = _list_1[_index_1] -- 2924
				local file = Path(builtinRoot, subFile) -- 2925
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2926
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2927
			end -- 2924
		end -- 2923
	end -- 2921
	local declarationRoot = compilerDeclarationRoot() -- 2928
	local _list_1 = Content:getFiles(declarationRoot) -- 2929
	for _index_0 = 1, #_list_1 do -- 2929
		local file = _list_1[_index_0] -- 2929
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2930
			local fullPath = Path(declarationRoot, file) -- 2931
			local moduleName = Path:getName(Path:getName(file)) -- 2932
			addFile(fullPath, moduleName) -- 2933
		end -- 2930
	end -- 2929
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2934
	local lualibBundleTarget -- 2935
	if sourceRoot then -- 2935
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2935
	else -- 2935
		lualibBundleTarget = "lualib_bundle.lua" -- 2935
	end -- 2935
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2936
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2937
	local _list_2 = Content:getFiles(lualibRoot) -- 2938
	for _index_0 = 1, #_list_2 do -- 2938
		local file = _list_2[_index_0] -- 2938
		if Path:getExt(file) == "lua" then -- 2939
			local virtualFile -- 2940
			if sourceRoot then -- 2940
				virtualFile = Path(sourceRoot, "lualib", file) -- 2940
			else -- 2940
				virtualFile = Path("lualib", file) -- 2940
			end -- 2940
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2941
		end -- 2939
	end -- 2938
	local first = 1 -- 2942
	while first <= #paths do -- 2943
		yieldIfNeeded() -- 2944
		local nextFile = tsSnapshots.readBatch and tsSnapshots.readBatch(paths, loaded, first) -- 2945
		if nextFile and nextFile > first then -- 2946
			first = nextFile -- 2947
		else -- 2949
			local file = paths[first] -- 2949
			loaded[file] = Content:load(file) or false -- 2950
			first = first + 1 -- 2951
		end -- 2946
	end -- 2943
	for _index_0 = 1, #files do -- 2952
		local entry = files[_index_0] -- 2952
		entry.content = loaded[entry.content] -- 2953
	end -- 2952
	local _accum_0 = { } -- 2954
	local _len_0 = 1 -- 2954
	for _index_0 = 1, #files do -- 2954
		local entry = files[_index_0] -- 2954
		if entry.content then -- 2954
			_accum_0[_len_0] = entry -- 2954
			_len_0 = _len_0 + 1 -- 2954
		end -- 2954
	end -- 2954
	return _accum_0 -- 2954
end -- 2871
local supportsCompilerWebView -- 2956
supportsCompilerWebView = function() -- 2956
	local _val_0 = App.platform -- 2956
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2956
end -- 2956
local projectCompilerScriptRoot -- 2957
projectCompilerScriptRoot = function(sourceRoot) -- 2957
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2958
		return nil -- 2958
	end -- 2958
	return GetProjectScriptRoot(sourceRoot) -- 2959
end -- 2957
local _anon_func_13 = function(file) -- 2963
	local _val_0 = Path:getExt(file) -- 2963
	return "ts" == _val_0 or "tsx" == _val_0 -- 2963
end -- 2963
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2961
	do -- 2962
		local _type_0 = type(req) -- 2962
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2962
		if _tab_0 then -- 2962
			local file -- 2962
			do -- 2962
				local _obj_0 = req.body -- 2962
				local _type_1 = type(_obj_0) -- 2962
				if "table" == _type_1 or "userdata" == _type_1 then -- 2962
					file = _obj_0.file -- 2962
				end -- 2962
			end -- 2962
			if file ~= nil then -- 2962
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2963
					return invalidArguments -- 2963
				end -- 2963
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2964
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2965
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2966
					return invalidArguments -- 2966
				end -- 2966
				local files = collectTSVirtualFiles(snapshotRoot) -- 2967
				local response = { -- 2969
					success = true, -- 2969
					projectRoot = snapshotRoot, -- 2970
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2971
					assetPath = Content.assetPath, -- 2972
					defaultLibFileName = compilerDefaultLib() -- 2973
				} -- 2968
				if req.body.packed == true then -- 2974
					tsSnapshots.editorId = tsSnapshots.editorId + 1 -- 2975
					response.snapshotId = "editor-" .. tostring(tsSnapshots.editorId) -- 2976
					response.packedFiles = tsSnapshots.pack(files, snapshotRoot, response.snapshotId, req.body.previous) -- 2977
				else -- 2979
					response.files = files -- 2979
				end -- 2974
				return response -- 2980
			end -- 2962
		end -- 2962
	end -- 2962
	return invalidArguments -- 2961
end) -- 2961
local webIDECompilerReady = false -- 2982
local webIDEConnectionGeneration = 0 -- 2983
local tsProbeId = 0 -- 2984
local probeWebIDECompiler -- 2986
probeWebIDECompiler = function(isCancelled) -- 2986
	if HttpServer.wsConnectionCount == 0 then -- 2987
		return false -- 2987
	end -- 2987
	tsProbeId = tsProbeId + 1 -- 2988
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2989
	local generation = webIDEConnectionGeneration -- 2990
	local done, ready = false, false -- 2991
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2992
	local multiple = expectedResponses > 1 -- 2995
	local previous = tsSnapshots.previous and tsSnapshots.previous.id -- 2996
	local target = nil -- 2997
	local deadline = App.runningTime + 5 -- 2998
	local listener = Node() -- 2999
	listener:gslot("AppWS", function(event) -- 3000
		if event.type == "Receive" then -- 3001
			local res = json.decode(event.msg) -- 3002
			if res then -- 3002
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 3003
					responses = responses + 1 -- 3004
					if res.success == true and res.httpSnapshot == true then -- 3005
						ready = true -- 3006
						local client = res.compilerClient -- 3007
						if multiple and type(client) == "string" and #client > 0 and #client <= 128 then -- 3008
							local warm = previous and previous == res.snapshotId -- 3009
							if not target or warm then -- 3010
								target = client -- 3010
							end -- 3010
							if warm or not previous then -- 3011
								done = true -- 3011
							end -- 3011
						end -- 3008
						deadline = math.min(deadline, App.runningTime + 0.03) -- 3013
					end -- 3005
					done = done or (ready and not multiple) or responses >= expectedResponses -- 3014
				end -- 3003
			end -- 3002
		end -- 3001
	end) -- 3000
	emit("AppWS", "Send", json.encode({ -- 3015
		name = "TranspileTSProbe", -- 3015
		id = requestId, -- 3015
		selectClient = multiple or nil -- 3015
	})) -- 3015
	wait(function() -- 3016
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3016
	end) -- 3016
	listener:removeFromParent() -- 3017
	if generation ~= webIDEConnectionGeneration then -- 3018
		return false -- 3018
	end -- 3018
	ready = ready and HttpServer.wsConnectionCount > 0 -- 3019
	webIDECompilerReady = ready -- 3020
	return ready, target, multiple -- 3021
end -- 2986
local _anon_func_14 = function(_with_0, event) -- 3027
	local _val_0 = event.type -- 3027
	return "Open" == _val_0 or "Close" == _val_0 -- 3027
end -- 3027
do -- 3024
	local _with_0 = Node() -- 3024
	_with_0:addTo(Director.systemUI) -- 3025
	_with_0:gslot("AppWS", function(event) -- 3026
		if _anon_func_14(_with_0, event) then -- 3027
			webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 3028
			webIDECompilerReady = false -- 3029
			if HttpServer.wsConnectionCount > 0 then -- 3030
				return thread(function() -- 3031
					return probeWebIDECompiler() -- 3031
				end) -- 3031
			elseif tsSnapshots.previous then -- 3032
				tsSnapshots.previous = nil -- 3033
				return tsSnapshots.collect(true) -- 3034
			end -- 3030
		end -- 3027
	end) -- 3026
end -- 3024
local _anon_func_15 = function(res) -- 3091
	if res.success then -- 3091
		return "tool" -- 3091
	else -- 3091
		return res.failureKind -- 3091
	end -- 3091
end -- 3091
local transpileTSFileWithWebIDE -- 3036
do -- 3036
	local tsBuildRequestId = 0 -- 3037
	local webIDECompilerJobs = { } -- 3038
	local snapshotIds = setmetatable({ }, { -- 3039
		__mode = "k" -- 3039
	}) -- 3039
	HttpServer:post("/ts/compiler-job", function(req) -- 3041
		do -- 3042
			local _type_0 = type(req) -- 3042
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3042
			if _tab_0 then -- 3042
				local id -- 3042
				do -- 3042
					local _obj_0 = req.body -- 3042
					local _type_1 = type(_obj_0) -- 3042
					if "table" == _type_1 or "userdata" == _type_1 then -- 3042
						id = _obj_0.id -- 3042
					end -- 3042
				end -- 3042
				if id ~= nil then -- 3042
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 3043
					if job then -- 3043
						if not (req.body.packed == true) then -- 3044
							return job -- 3044
						end -- 3044
						local response = { } -- 3045
						for key, value in pairs(job) do -- 3046
							if not (key == "files") then -- 3047
								response[key] = value -- 3047
							end -- 3047
						end -- 3046
						response.packedFiles = tsSnapshots.pack(job.files, job.projectRoot, job.snapshotId, req.body.previous) -- 3048
						return response -- 3049
					end -- 3043
				end -- 3042
			end -- 3042
		end -- 3042
		return { -- 3041
			success = false, -- 3041
			message = "TypeScript compiler job expired" -- 3041
		} -- 3041
	end) -- 3041
	local run -- 3050
	run = function(file, content, sourceRoot, files, isCancelled, canRetry) -- 3050
		if canRetry == nil then -- 3050
			canRetry = true -- 3050
		end -- 3050
		local snapshot = snapshotIds[files] -- 3052
		local ready = snapshot and snapshot.generation == webIDEConnectionGeneration and webIDECompilerReady and HttpServer.wsConnectionCount > 0 -- 3053
		if not ready then -- 3054
			local generation = webIDEConnectionGeneration -- 3055
			local ok, target, multiple = probeWebIDECompiler(isCancelled) -- 3056
			if not ok then -- 3057
				if isCancelled and isCancelled() then -- 3058
					return { -- 3059
						success = false, -- 3059
						file = file, -- 3059
						message = "build canceled", -- 3059
						interrupted = true -- 3059
					} -- 3059
				end -- 3058
				if canRetry and generation ~= webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 then -- 3060
					return run(file, content, sourceRoot, files, isCancelled, false) -- 3061
				end -- 3060
				return { -- 3062
					success = false, -- 3062
					file = file, -- 3062
					message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 3062
					failureKind = "tool" -- 3062
				} -- 3062
			end -- 3057
			snapshot = { -- 3063
				generation = generation, -- 3063
				target = target, -- 3063
				multiple = multiple -- 3063
			} -- 3063
			snapshotIds[files] = snapshot -- 3064
		end -- 3054
		tsBuildRequestId = tsBuildRequestId + 1 -- 3065
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 3066
		snapshot.id = snapshot.id or requestId -- 3067
		local done, closed = false, false -- 3068
		local result = nil -- 3069
		local phase = "receiving the source snapshot" -- 3070
		local deadline = App.runningTime + 90 -- 3071
		webIDECompilerJobs[requestId] = { -- 3072
			success = true, -- 3072
			snapshotId = snapshot.id, -- 3072
			file = file, -- 3072
			content = content, -- 3072
			projectRoot = sourceRoot, -- 3072
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3072
			files = files, -- 3072
			assetPath = Content.assetPath, -- 3072
			defaultLibFileName = compilerDefaultLib() -- 3072
		} -- 3072
		local _ <close> = setmetatable({ }, { -- 3073
			__close = function() -- 3073
				webIDECompilerJobs[requestId] = nil -- 3073
			end -- 3073
		}) -- 3073
		local listener = Node() -- 3074
		listener:gslot("AppWS", function(event) -- 3075
			if event.type == "Close" then -- 3076
				closed = true -- 3077
			elseif event.type == "Receive" then -- 3078
				local res = json.decode(event.msg) -- 3079
				if res then -- 3079
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 3080
						phase = "compiling TypeScript" -- 3081
						deadline = App.runningTime + 30 -- 3082
					end -- 3080
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3083
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3084
							local luaFile = Path:replaceExt(file, "lua") -- 3085
							if Content:save(luaFile, res.luaCode) then -- 3086
								result = { -- 3087
									success = true, -- 3087
									file = file -- 3087
								} -- 3087
							else -- 3089
								result = { -- 3089
									success = false, -- 3089
									file = file, -- 3089
									message = "failed to save " .. tostring(luaFile) -- 3089
								} -- 3089
							end -- 3086
						else -- 3091
							result = { -- 3091
								success = false, -- 3091
								file = file, -- 3091
								message = res.message or "Compiler returned no Lua output", -- 3091
								failureKind = _anon_func_15(res) -- 3091
							} -- 3091
						end -- 3084
						done = true -- 3092
					end -- 3083
				end -- 3079
			end -- 3076
		end) -- 3075
		local request = { -- 3093
			name = "TranspileTS", -- 3093
			id = requestId, -- 3093
			snapshotViaHttp = true, -- 3093
			snapshotId = snapshot.id, -- 3093
			file = file -- 3093
		} -- 3093
		if snapshot.target then -- 3094
			request.name = "TranspileTSForClient" -- 3096
			request.target = snapshot.target -- 3097
		elseif snapshot.multiple then -- 3098
			request.legacyOnly = true -- 3099
		end -- 3094
		emit("AppWS", "Send", json.encode(request)) -- 3100
		wait(function() -- 3101
			return done or closed or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3101
		end) -- 3101
		listener:removeFromParent() -- 3102
		if not done then -- 3103
			webIDECompilerReady = false -- 3104
			if isCancelled and isCancelled() then -- 3105
				return { -- 3106
					success = false, -- 3106
					file = file, -- 3106
					message = "build canceled", -- 3106
					interrupted = true -- 3106
				} -- 3106
			end -- 3105
			if closed and canRetry and HttpServer.wsConnectionCount > 0 then -- 3109
				webIDECompilerJobs[requestId] = nil -- 3110
				return run(file, content, sourceRoot, files, isCancelled, false) -- 3111
			end -- 3109
			local message -- 3112
			if closed or HttpServer.wsConnectionCount == 0 then -- 3112
				message = "Web IDE disconnected during TypeScript build" -- 3113
			else -- 3115
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3115
			end -- 3112
			return { -- 3116
				success = false, -- 3116
				file = file, -- 3116
				message = message, -- 3116
				failureKind = "tool" -- 3116
			} -- 3116
		end -- 3103
		return result -- 3117
	end -- 3050
	transpileTSFileWithWebIDE = run -- 3118
end -- 3036
local compilerReadyTimeout <const> = 15 -- 3120
local compilerBuildTimeout <const> = 30 -- 3121
local compilerIdleCloseSeconds <const> = 8 -- 3122
local compilerReady = false -- 3123
local compilerRequested = false -- 3124
local compilerFailure = nil -- 3125
local compilerUsers = 0 -- 3126
local compilerCloseGeneration = 0 -- 3127
local compilerJobId = 0 -- 3128
local compilerJobs = { } -- 3129
local compilerResults = { } -- 3130
local compilerInFlight = { } -- 3131
HttpServer:post("/compiler/ready", function() -- 3133
	if not compilerRequested then -- 3134
		return { -- 3134
			success = false -- 3134
		} -- 3134
	end -- 3134
	compilerReady = true -- 3135
	return { -- 3136
		success = true -- 3136
	} -- 3136
end) -- 3133
HttpServer:post("/compiler/failure", function(req) -- 3138
	if not compilerRequested then -- 3139
		return { -- 3139
			success = false -- 3139
		} -- 3139
	end -- 3139
	do -- 3140
		local _type_0 = type(req) -- 3140
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3140
		if _tab_0 then -- 3140
			local message -- 3140
			do -- 3140
				local _obj_0 = req.body -- 3140
				local _type_1 = type(_obj_0) -- 3140
				if "table" == _type_1 or "userdata" == _type_1 then -- 3140
					message = _obj_0.message -- 3140
				end -- 3140
			end -- 3140
			if message ~= nil then -- 3140
				if type(message) == "string" then -- 3141
					compilerFailure = message -- 3142
					compilerReady = false -- 3143
					return { -- 3144
						success = true -- 3144
					} -- 3144
				end -- 3141
			end -- 3140
		end -- 3140
	end -- 3140
	return { -- 3138
		success = false -- 3138
	} -- 3138
end) -- 3138
HttpServer:postSchedule("/compiler/poll", function() -- 3146
	if not compilerRequested then -- 3147
		return { -- 3147
			success = false -- 3147
		} -- 3147
	end -- 3147
	compilerReady = true -- 3148
	local deadline = App.runningTime + 5 -- 3149
	wait(function() -- 3150
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3150
	end) -- 3150
	if not (compilerRequested and not compilerFailure) then -- 3151
		return { -- 3151
			success = false -- 3151
		} -- 3151
	end -- 3151
	local job = table.remove(compilerJobs, 1) -- 3152
	if job then -- 3153
		compilerInFlight[job.id] = true -- 3154
	end -- 3153
	return { -- 3155
		success = true, -- 3155
		job = job -- 3155
	} -- 3155
end) -- 3146
HttpServer:post("/compiler/result", function(req) -- 3157
	do -- 3158
		local _type_0 = type(req) -- 3158
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3158
		if _tab_0 then -- 3158
			local body = req.body -- 3158
			if body ~= nil then -- 3158
				local id = body.id -- 3159
				if not (id and compilerInFlight[id]) then -- 3160
					return { -- 3160
						success = false, -- 3160
						message = "invalid compiler job" -- 3160
					} -- 3160
				end -- 3160
				compilerInFlight[id] = nil -- 3161
				compilerResults[id] = body -- 3162
				return { -- 3163
					success = true -- 3163
				} -- 3163
			end -- 3158
		end -- 3158
	end -- 3158
	return { -- 3157
		success = false -- 3157
	} -- 3157
end) -- 3157
local acquireCompiler -- 3165
acquireCompiler = function() -- 3165
	compilerUsers = compilerUsers + 1 -- 3166
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3167
	if not compilerRequested then -- 3168
		compilerRequested = true -- 3169
		compilerReady = false -- 3170
		compilerFailure = nil -- 3171
		return emit("AppWebView", "/compiler.html", true) -- 3172
	end -- 3168
end -- 3165
local releaseCompiler -- 3174
releaseCompiler = function() -- 3174
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3175
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3176
	if not (compilerUsers == 0) then -- 3177
		return -- 3177
	end -- 3177
	local closeGeneration = compilerCloseGeneration -- 3178
	return thread(function() -- 3179
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3180
		wait(function() -- 3181
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3182
		end) -- 3181
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3187
			compilerRequested = false -- 3188
			compilerReady = false -- 3189
			return emit("AppWebView", "/compiler.html", false) -- 3190
		end -- 3187
	end) -- 3179
end -- 3174
local removeCompilerJob -- 3192
removeCompilerJob = function(id) -- 3192
	for index = #compilerJobs, 1, -1 do -- 3193
		if compilerJobs[index].id == id then -- 3194
			table.remove(compilerJobs, index) -- 3195
		end -- 3194
	end -- 3193
	compilerInFlight[id] = nil -- 3196
	compilerResults[id] = nil -- 3197
end -- 3192
local transpileTSFileWithCompiler -- 3199
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3199
	acquireCompiler() -- 3200
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3201
	wait(function() -- 3202
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3202
	end) -- 3202
	if not compilerReady then -- 3203
		releaseCompiler() -- 3204
		if isCancelled and isCancelled() then -- 3205
			return { -- 3206
				success = false, -- 3206
				file = file, -- 3206
				message = "build canceled", -- 3206
				interrupted = true -- 3206
			} -- 3206
		end -- 3205
		return { -- 3207
			success = false, -- 3207
			file = file, -- 3207
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3207
			failureKind = "tool" -- 3207
		} -- 3207
	end -- 3203
	compilerJobId = compilerJobId + 1 -- 3208
	local jobId = compilerJobId -- 3209
	compilerJobs[#compilerJobs + 1] = { -- 3211
		id = jobId, -- 3211
		file = file, -- 3212
		content = content, -- 3213
		projectRoot = sourceRoot, -- 3214
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3215
		files = files, -- 3216
		assetPath = Content.assetPath, -- 3217
		defaultLibFileName = compilerDefaultLib() -- 3218
	} -- 3210
	local deadline = App.runningTime + compilerBuildTimeout -- 3219
	wait(function() -- 3220
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3220
	end) -- 3220
	local response = compilerResults[jobId] -- 3221
	removeCompilerJob(jobId) -- 3222
	releaseCompiler() -- 3223
	if not response then -- 3224
		if isCancelled and isCancelled() then -- 3225
			return { -- 3226
				success = false, -- 3226
				file = file, -- 3226
				message = "build canceled", -- 3226
				interrupted = true -- 3226
			} -- 3226
		end -- 3225
		return { -- 3227
			success = false, -- 3227
			file = file, -- 3227
			message = compilerFailure or "TypeScript transpile timed out", -- 3227
			failureKind = "tool" -- 3227
		} -- 3227
	end -- 3224
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3228
		local luaFile = Path:replaceExt(file, "lua") -- 3229
		if Content:save(luaFile, response.luaCode) then -- 3230
			return { -- 3231
				success = true, -- 3231
				file = file -- 3231
			} -- 3231
		end -- 3230
		return { -- 3232
			success = false, -- 3232
			file = file, -- 3232
			message = "failed to save " .. tostring(luaFile) -- 3232
		} -- 3232
	end -- 3228
	return { -- 3233
		success = false, -- 3233
		file = file, -- 3233
		message = response.message or "TypeScript transpile failed" -- 3233
	} -- 3233
end -- 3199
local compilerFailureListener = Node() -- 3235
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3236
	compilerFailure = message -- 3237
	compilerReady = false -- 3238
end) -- 3236
local transpileTSFile -- 3240
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3240
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3241
	files = files or collectTSVirtualFiles(sourceRoot) -- 3242
	if HttpServer.wsConnectionCount > 0 then -- 3243
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3244
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3245
			return result -- 3245
		end -- 3245
		webIDECompilerReady = false -- 3246
	end -- 3243
	if supportsCompilerWebView() then -- 3247
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3248
	end -- 3247
	return { -- 3249
		success = false, -- 3249
		file = file, -- 3249
		message = "Web IDE compiler not connected", -- 3249
		failureKind = "tool" -- 3249
	} -- 3249
end -- 3240
local buildTypeScriptFiles -- 3251
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3251
	local messages = { } -- 3252
	local recordResult -- 3253
	recordResult = function(result) -- 3253
		messages[#messages + 1] = result -- 3254
		if onResult then -- 3255
			return onResult(result) -- 3255
		end -- 3255
	end -- 3253
	local fileData = { } -- 3256
	for _index_0 = 1, #files do -- 3257
		local file = files[_index_0] -- 3257
		if "d" == Path:getExt(Path:getName(file)) then -- 3258
			goto _continue_0 -- 3258
		end -- 3258
		local content = Content:load(file) -- 3259
		if content then -- 3259
			if content:match("^%s*<%?xml") then -- 3260
				goto _continue_0 -- 3260
			end -- 3260
			fileData[file] = content -- 3261
			emit("AppWS", "Send", json.encode({ -- 3262
				name = "UpdateFile", -- 3262
				file = file, -- 3262
				exists = true, -- 3262
				content = content, -- 3262
				projectRoot = sourceRoot -- 3262
			})) -- 3262
		else -- 3264
			recordResult({ -- 3264
				success = false, -- 3264
				file = file, -- 3264
				message = "failed to read file" -- 3264
			}) -- 3264
		end -- 3259
		::_continue_0:: -- 3258
	end -- 3257
	if next(fileData) then -- 3265
		local snapshot = collectTSVirtualFiles(sourceRoot, fileData) -- 3266
		for file, content in pairs(fileData) do -- 3267
			if isCancelled and isCancelled() then -- 3268
				break -- 3268
			end -- 3268
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3269
		end -- 3267
	end -- 3265
	return messages -- 3270
end -- 3251
local _anon_func_16 = function(message, title) -- 3279
	if message then -- 3279
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3279
	else -- 3279
		return "Failed to build " .. tostring(title) -- 3279
	end -- 3279
end -- 3279
local logTypeScriptBuildResult -- 3272
logTypeScriptBuildResult = function(result) -- 3272
	local file = result.file -- 3273
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3274
	if result.success then -- 3275
		return Log("Info", "Built " .. tostring(title)) -- 3276
	else -- 3278
		local message = result.message -- 3278
		return Log("Error", _anon_func_16(message, title)) -- 3279
	end -- 3275
end -- 3272
local buildTypeScriptBatchWithLog -- 3281
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3281
	if #files == 0 then -- 3282
		return { } -- 3282
	end -- 3282
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3283
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3284
end -- 3281
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3298
	if isDir then -- 3298
		return path -- 3298
	else -- 3298
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3298
	end -- 3298
end -- 3298
local _anon_func_18 = function(path) -- 3301
	local _val_0 = Path:getExt(path) -- 3301
	return "ts" == _val_0 or "tsx" == _val_0 -- 3301
end -- 3301
local _anon_func_19 = function(file) -- 3306
	local _val_0 = Path:getExt(file) -- 3306
	return "ts" == _val_0 or "tsx" == _val_0 -- 3306
end -- 3306
local _anon_func_20 = function(file) -- 3312
	local _val_0 = Path:getExt(file) -- 3312
	return "ts" == _val_0 or "tsx" == _val_0 -- 3312
end -- 3312
HttpServer:postSchedule("/ts/build", function(req) -- 3286
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3287
	local buildSucceeded = false -- 3288
	local _ <close> = setmetatable({ }, { -- 3289
		__close = function() -- 3289
			return finishUpdate(buildSucceeded) -- 3289
		end -- 3289
	}) -- 3289
	do -- 3290
		local _type_0 = type(req) -- 3290
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3290
		if _tab_0 then -- 3290
			local path -- 3290
			do -- 3290
				local _obj_0 = req.body -- 3290
				local _type_1 = type(_obj_0) -- 3290
				if "table" == _type_1 or "userdata" == _type_1 then -- 3290
					path = _obj_0.path -- 3290
				end -- 3290
			end -- 3290
			if path ~= nil then -- 3290
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3291
					return { -- 3292
						success = false, -- 3292
						message = "Web IDE not connected" -- 3292
					} -- 3292
				end -- 3291
				local projectRoot = req.body.projectRoot -- 3293
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3294
				if not Content:exist(path) then -- 3295
					return { -- 3296
						success = false, -- 3296
						message = "path not existed" -- 3296
					} -- 3296
				end -- 3295
				local isDir = Content:isdir(path) -- 3297
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3298
				local messages = { } -- 3299
				if not isDir then -- 3300
					if not (_anon_func_18(path)) then -- 3301
						return { -- 3301
							success = false, -- 3301
							message = "expecting a TypeScript file" -- 3301
						} -- 3301
					end -- 3301
					messages = buildTypeScriptFiles({ -- 3302
						path -- 3302
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3302
				else -- 3303
					local selected = req.body.files -- 3303
					if selected then -- 3303
						if not (type(selected) == "table") then -- 3304
							return { -- 3304
								success = false, -- 3304
								message = "invalid TypeScript targets" -- 3304
							} -- 3304
						end -- 3304
						for _index_0 = 1, #selected do -- 3305
							local file = selected[_index_0] -- 3305
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3306
								return { -- 3307
									success = false, -- 3307
									message = "TypeScript target must be inside the build directory" -- 3307
								} -- 3307
							end -- 3306
						end -- 3305
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3308
					else -- 3310
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3310
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3311
							"!**/.*/**" -- 3311
						}) -- 3311
						for _index_0 = 1, #_list_0 do -- 3311
							local unit = _list_0[_index_0] -- 3311
							local files -- 3312
							do -- 3312
								local _accum_0 = { } -- 3312
								local _len_0 = 1 -- 3312
								local _list_1 = unit.files -- 3312
								for _index_1 = 1, #_list_1 do -- 3312
									local file = _list_1[_index_1] -- 3312
									if _anon_func_20(file) then -- 3312
										_accum_0[_len_0] = file -- 3312
										_len_0 = _len_0 + 1 -- 3312
									end -- 3312
								end -- 3312
								files = _accum_0 -- 3312
							end -- 3312
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3313
							for _index_1 = 1, #_list_1 do -- 3313
								local result = _list_1[_index_1] -- 3313
								messages[#messages + 1] = result -- 3314
							end -- 3313
						end -- 3311
					end -- 3303
				end -- 3300
				local success = true -- 3315
				for _index_0 = 1, #messages do -- 3316
					local item = messages[_index_0] -- 3316
					if not item.success then -- 3317
						success = false -- 3318
					end -- 3317
				end -- 3316
				local message = nil -- 3319
				if not success then -- 3320
					message = "TypeScript compilation failed" -- 3320
				end -- 3320
				buildSucceeded = success -- 3321
				return { -- 3322
					success = success, -- 3322
					messages = messages, -- 3322
					message = message -- 3322
				} -- 3322
			end -- 3290
		end -- 3290
	end -- 3290
	return { -- 3286
		success = false -- 3286
	} -- 3286
end) -- 3286
HttpServer:post("/download", function(req) -- 3324
	do -- 3325
		local _type_0 = type(req) -- 3325
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3325
		if _tab_0 then -- 3325
			local url -- 3325
			do -- 3325
				local _obj_0 = req.body -- 3325
				local _type_1 = type(_obj_0) -- 3325
				if "table" == _type_1 or "userdata" == _type_1 then -- 3325
					url = _obj_0.url -- 3325
				end -- 3325
			end -- 3325
			local target -- 3325
			do -- 3325
				local _obj_0 = req.body -- 3325
				local _type_1 = type(_obj_0) -- 3325
				if "table" == _type_1 or "userdata" == _type_1 then -- 3325
					target = _obj_0.target -- 3325
				end -- 3325
			end -- 3325
			if url ~= nil and target ~= nil then -- 3325
				local Entry = require("Script.Dev.Entry") -- 3326
				Entry.downloadFile(url, target) -- 3327
				return { -- 3328
					success = true -- 3328
				} -- 3328
			end -- 3325
		end -- 3325
	end -- 3325
	return { -- 3324
		success = false -- 3324
	} -- 3324
end) -- 3324
local isDesktopPlatform -- 3330
isDesktopPlatform = function() -- 3330
	local _val_0 = App.platform -- 3331
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3331
end -- 3330
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3333
local nativeIDEListener = Node() -- 3334
nativeIDEListener:addTo(Director.systemUI) -- 3335
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3336
	nativeIDEState, nativeIDEMessage = state, message -- 3337
end) -- 3336
local _anon_func_21 = function() -- 3340
	local _val_0 = App.platform -- 3340
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3340
end -- 3340
HttpServer:post("/ide", function(req) -- 3339
	if not (_anon_func_21()) then -- 3340
		return { -- 3340
			success = false, -- 3340
			message = "Native IDE is unavailable" -- 3340
		} -- 3340
	end -- 3340
	if not App.webIDEEnabled then -- 3341
		return { -- 3341
			success = false, -- 3341
			message = "Embedded Web IDE is disabled" -- 3341
		} -- 3341
	end -- 3341
	do -- 3342
		local _type_0 = type(req) -- 3342
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3342
		if _tab_0 then -- 3342
			local action -- 3342
			do -- 3342
				local _obj_0 = req.body -- 3342
				local _type_1 = type(_obj_0) -- 3342
				if "table" == _type_1 or "userdata" == _type_1 then -- 3342
					action = _obj_0.action -- 3342
				end -- 3342
			end -- 3342
			if action ~= nil then -- 3342
				if action == "workbench" and req.localAccess then -- 3343
					local Entry = require("Script.Dev.Entry") -- 3344
					Entry.showWorkbench(req.body.page) -- 3345
					return { -- 3346
						success = true -- 3346
					} -- 3346
				end -- 3343
				if action == "takeProject" and req.localAccess then -- 3347
					local Entry = require("Script.Dev.Entry") -- 3348
					local request = Entry.takeWorkbenchProject() -- 3349
					return { -- 3350
						success = true, -- 3350
						root = request.root, -- 3350
						prompt = request.prompt, -- 3350
						intent = request.intent -- 3350
					} -- 3350
				end -- 3347
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3351
					emit("AppWebView", "/ide/" .. action, true) -- 3352
					return { -- 3353
						success = true -- 3353
					} -- 3353
				end -- 3351
			end -- 3342
		end -- 3342
	end -- 3342
	return { -- 3339
		success = false, -- 3339
		message = "invalid IDE action" -- 3339
	} -- 3339
end) -- 3339
local _anon_func_22 = function() -- 3369
	local _val_0 = App.platform -- 3369
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3369
end -- 3369
local getServerStatus -- 3355
getServerStatus = function() -- 3355
	local Entry = require("Script.Dev.Entry") -- 3356
	local running = Entry.getCurrentEntryStatus() -- 3357
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3358
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3359
	return { -- 3361
		success = true, -- 3361
		platform = App.platform, -- 3362
		locale = App.locale, -- 3363
		version = App.version, -- 3364
		url = "http://localhost:8866", -- 3365
		wsConnectionCount = wsConnectionCount, -- 3366
		webIDEConnected = wsConnectionCount > 0, -- 3367
		nativeIDE = { -- 3369
			supported = _anon_func_22(), -- 3369
			enabled = App.webIDEEnabled, -- 3370
			state = nativeIDEState, -- 3371
			message = nativeIDEMessage -- 3372
		}, -- 3368
		typescriptCompiler = { -- 3374
			webIDEReady = webIDECompilerReady, -- 3374
			webIDEGeneration = webIDEConnectionGeneration, -- 3375
			embeddedSupported = supportsCompilerWebView(), -- 3376
			embeddedRequested = compilerRequested, -- 3377
			embeddedReady = compilerReady, -- 3378
			users = compilerUsers, -- 3379
			queuedJobs = #compilerJobs, -- 3380
			failure = compilerFailure -- 3381
		}, -- 3373
		assetPath = Content.assetPath, -- 3382
		writablePath = Content.writablePath, -- 3383
		appPath = Content.appPath, -- 3384
		waTemplateReady = waTemplateReady, -- 3385
		running = running -- 3386
	} -- 3360
end -- 3355
HttpServer:post("/status", function() -- 3389
	return getServerStatus() -- 3390
end) -- 3389
HttpServer:postSchedule("/doctor/fix", function(req) -- 3392
	do -- 3393
		local _type_0 = type(req) -- 3393
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3393
		if _tab_0 then -- 3393
			local openWebIDE -- 3393
			do -- 3393
				local _obj_0 = req.body -- 3393
				local _type_1 = type(_obj_0) -- 3393
				if "table" == _type_1 or "userdata" == _type_1 then -- 3393
					openWebIDE = _obj_0.openWebIDE -- 3393
				end -- 3393
			end -- 3393
			if openWebIDE ~= nil then -- 3393
				if not openWebIDE then -- 3394
					return { -- 3395
						success = false, -- 3395
						message = "nothing to fix" -- 3395
					} -- 3395
				end -- 3394
				local status = getServerStatus() -- 3396
				if status.webIDEConnected then -- 3397
					return { -- 3398
						success = true, -- 3398
						fixed = false, -- 3398
						message = "Web IDE already connected.", -- 3398
						status = status -- 3398
					} -- 3398
				end -- 3397
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3399
				if waitSeconds > 0 then -- 3400
					local deadline = os.time() + waitSeconds -- 3401
					repeat -- 3402
						sleep(0.2) -- 3403
						status = getServerStatus() -- 3404
						if status.webIDEConnected then -- 3405
							return { -- 3406
								success = true, -- 3406
								fixed = false, -- 3406
								reconnected = true, -- 3406
								message = "Web IDE reconnected.", -- 3406
								status = status -- 3406
							} -- 3406
						end -- 3405
					until os.time() >= deadline -- 3402
				end -- 3400
				if not isDesktopPlatform() then -- 3408
					return { -- 3409
						success = false, -- 3409
						message = "opening Web IDE is only supported on desktop platforms", -- 3409
						status = status -- 3409
					} -- 3409
				end -- 3408
				local url = "http://localhost:8866" -- 3410
				App:openURL(url) -- 3411
				status.openedURL = url -- 3412
				return { -- 3413
					success = true, -- 3413
					fixed = true, -- 3413
					message = "Opened Web IDE in the local browser.", -- 3413
					url = url, -- 3413
					status = status -- 3413
				} -- 3413
			end -- 3393
		end -- 3393
	end -- 3393
	return { -- 3392
		success = false, -- 3392
		message = "invalid call" -- 3392
	} -- 3392
end) -- 3392
local status = { -- 3415
	llm = llm, -- 3415
	localAgent = AgentLocalAgent -- 3415
} -- 3415
_module_0 = status -- 3416
status.transpileTSFile = transpileTSFile -- 3418
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3419
HttpServer:post("/build/plan", function(req) -- 3421
	do -- 3422
		local _type_0 = type(req) -- 3422
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3422
		if _tab_0 then -- 3422
			local path -- 3422
			do -- 3422
				local _obj_0 = req.body -- 3422
				local _type_1 = type(_obj_0) -- 3422
				if "table" == _type_1 or "userdata" == _type_1 then -- 3422
					path = _obj_0.path -- 3422
				end -- 3422
			end -- 3422
			if path ~= nil then -- 3422
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3423
					return invalidArguments -- 3423
				end -- 3423
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3424
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3425
				do -- 3426
					local _exp_0 = req.body.mode -- 3426
					if "editor" == _exp_0 then -- 3427
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3428
							return invalidArguments -- 3428
						end -- 3428
						return { -- 3429
							success = true, -- 3429
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3429
						} -- 3429
					elseif "cli" == _exp_0 then -- 3430
						return { -- 3431
							success = true, -- 3431
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3431
								"!**/API/**", -- 3431
								"!**/build/**", -- 3431
								"!**/dist/**", -- 3431
								"!**/target/**", -- 3431
								"!**/vendor/**" -- 3431
							}) -- 3431
						} -- 3431
					end -- 3426
				end -- 3426
				return { -- 3432
					success = true, -- 3432
					units = BuildPlan.planDirectoryBuild(path, project) -- 3432
				} -- 3432
			end -- 3422
		end -- 3422
	end -- 3422
	return invalidArguments -- 3421
end) -- 3421
HttpServer:postSchedule("/godot/project", function(req) -- 3435
	do -- 3436
		local _type_0 = type(req) -- 3436
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3436
		if _tab_0 then -- 3436
			local path -- 3436
			do -- 3436
				local _obj_0 = req.body -- 3436
				local _type_1 = type(_obj_0) -- 3436
				if "table" == _type_1 or "userdata" == _type_1 then -- 3436
					path = _obj_0.path -- 3436
				end -- 3436
			end -- 3436
			if path ~= nil then -- 3436
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3437
					return invalidArguments -- 3437
				end -- 3437
				local releaseAgent = AgentHost.acquire() -- 3438
				local _ <close> = setmetatable({ }, { -- 3439
					__close = function() -- 3439
						return releaseAgent() -- 3439
					end -- 3439
				}) -- 3439
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3440
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3441
				if not project then -- 3442
					return { -- 3442
						success = true, -- 3442
						found = false -- 3442
					} -- 3442
				end -- 3442
				if not (req.body.build == true) then -- 3443
					return { -- 3443
						success = true, -- 3443
						found = true, -- 3443
						projectRoot = project -- 3443
					} -- 3443
				end -- 3443
				local result -- 3444
				local promise = GodotBuild.buildGodotProject(project) -- 3445
				local onFulfilled -- 3446
				onFulfilled = function(_, value) -- 3446
					result = value -- 3447
				end -- 3446
				local onRejected -- 3448
				onRejected = function(_, err) -- 3448
					result = { -- 3449
						success = false, -- 3449
						message = tostring(err) -- 3449
					} -- 3449
				end -- 3448
				promise["then"](promise, onFulfilled, onRejected) -- 3450
				wait(function() -- 3451
					return result ~= nil -- 3451
				end) -- 3451
				result.found = true -- 3452
				result.projectRoot = project -- 3453
				return result -- 3454
			end -- 3436
		end -- 3436
	end -- 3436
	return invalidArguments -- 3435
end) -- 3435
status.buildAsync = function(path, projectRoot) -- 3456
	if projectRoot == nil then -- 3456
		projectRoot = nil -- 3456
	end -- 3456
	if not Content:exist(path) then -- 3457
		return { -- 3458
			success = false, -- 3458
			file = path, -- 3458
			message = "file not existed" -- 3458
		} -- 3458
	end -- 3457
	do -- 3459
		local _exp_0 = Path:getExt(path) -- 3459
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3459
			if '' == Path:getExt(Path:getName(path)) then -- 3460
				local content = Content:loadAsync(path) -- 3461
				if content then -- 3461
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3462
					if resultCodes then -- 3463
						return { -- 3464
							success = true, -- 3464
							file = path -- 3464
						} -- 3464
					else -- 3466
						return { -- 3466
							success = false, -- 3466
							file = path, -- 3466
							message = err -- 3466
						} -- 3466
					end -- 3463
				end -- 3461
			end -- 3460
		elseif "lua" == _exp_0 then -- 3467
			local content = Content:loadAsync(path) -- 3468
			if content then -- 3468
				do -- 3469
					local isTIC80 = CheckTIC80Code(content) -- 3469
					if isTIC80 then -- 3469
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3470
					end -- 3469
				end -- 3469
				local success, info -- 3471
				do -- 3471
					local _obj_0 = luaCheck(path, content) -- 3471
					success, info = _obj_0.success, _obj_0.info -- 3471
				end -- 3471
				if success then -- 3472
					return { -- 3473
						success = true, -- 3473
						file = path -- 3473
					} -- 3473
				elseif info and #info > 0 then -- 3474
					local messages = { } -- 3475
					for _index_0 = 1, #info do -- 3476
						local _des_0 = info[_index_0] -- 3476
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3476
						local lineText = "" -- 3477
						if line then -- 3478
							local currentLine = 1 -- 3479
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3480
								if currentLine == line then -- 3481
									lineText = text -- 3482
									break -- 3483
								end -- 3481
								currentLine = currentLine + 1 -- 3484
							end -- 3480
						end -- 3478
						if line then -- 3485
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3486
						else -- 3488
							messages[#messages + 1] = message -- 3488
						end -- 3485
					end -- 3476
					return { -- 3489
						success = false, -- 3489
						file = path, -- 3489
						message = table.concat(messages, "\n") -- 3489
					} -- 3489
				else -- 3491
					return { -- 3491
						success = false, -- 3491
						file = path, -- 3491
						message = "lua check failed" -- 3491
					} -- 3491
				end -- 3472
			end -- 3468
		elseif "yarn" == _exp_0 then -- 3492
			local content = Content:loadAsync(path) -- 3493
			if content then -- 3493
				local res, _, err = yarncompile(content, true) -- 3494
				if res then -- 3494
					return { -- 3495
						success = true, -- 3495
						file = path -- 3495
					} -- 3495
				else -- 3497
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3497
					local lineText = "" -- 3498
					if line then -- 3499
						local currentLine = 1 -- 3500
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3501
							if currentLine == line then -- 3502
								lineText = text -- 3503
								break -- 3504
							end -- 3502
							currentLine = currentLine + 1 -- 3505
						end -- 3501
					end -- 3499
					if node ~= "" then -- 3506
						node = "node: " .. tostring(node) .. ", " -- 3507
					else -- 3508
						node = "" -- 3508
					end -- 3506
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3509
					return { -- 3510
						success = false, -- 3510
						file = path, -- 3510
						message = message -- 3510
					} -- 3510
				end -- 3494
			end -- 3493
		end -- 3459
	end -- 3459
	return { -- 3511
		success = false, -- 3511
		file = path, -- 3511
		message = "invalid file to build" -- 3511
	} -- 3511
end -- 3456
HttpServer:postSchedule("/git/commit-files", function(req) -- 3513
	do -- 3514
		local _type_0 = type(req) -- 3514
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3514
		if _tab_0 then -- 3514
			local body = req.body -- 3514
			if body ~= nil then -- 3514
				local repoPath, commit = body.repoPath, body.commit -- 3515
				if gitInvalidRepoPath(repoPath) then -- 3516
					return { -- 3516
						success = false, -- 3516
						message = "invalid repoPath" -- 3516
					} -- 3516
				end -- 3516
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3517
					return { -- 3517
						success = false, -- 3517
						message = "invalid commit" -- 3517
					} -- 3517
				end -- 3517
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3518
				if not res.success then -- 3519
					return res -- 3519
				end -- 3519
				return { -- 3520
					success = true, -- 3520
					status = res.status, -- 3520
					data = res.status and res.status.data -- 3520
				} -- 3520
			end -- 3514
		end -- 3514
	end -- 3514
	return invalidArguments -- 3513
end) -- 3513
Director.systemScheduler:schedule(once(function() -- 3524
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3525
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3526
	local installedWebRoot = package.loaded["dora.installed_web_root"] -- 3527
	do -- 3528
		local webRoot = installedWebRoot and installedWebRoot() -- 3528
		if webRoot then -- 3528
			HttpServer.wwwPath = webRoot -- 3529
			print("Dora Dora is ready!") -- 3530
		elseif Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3531
			local storedAsset -- 3534
			storedAsset = function(file) -- 3534
				if Content:exist(file) then -- 3535
					return Content:load(file) -- 3536
				elseif Content:exist(file .. ".gz") then -- 3537
					return Content:load(file .. ".gz") -- 3538
				else -- 3539
					return "" -- 3539
				end -- 3535
			end -- 3534
			local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3540
			local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3541
			local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3542
			local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3543
			local readyContent = table.concat({ -- 3545
				App.version, -- 3545
				storedAsset(doraWeb), -- 3546
				storedAsset(heavyAssets), -- 3547
				storedAsset(runtimeIndex), -- 3548
				storedAsset(compilerIndex), -- 3549
				storedAsset(manifest) -- 3550
			}, "\n") -- 3544
			local needReload -- 3552
			if Content:exist(doraReady) then -- 3552
				needReload = readyContent ~= Content:load(doraReady) -- 3553
			else -- 3554
				needReload = true -- 3554
			end -- 3552
			if needReload then -- 3555
				Content:remove(Path(Content.appPath, ".www")) -- 3556
				Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3557
				Content:save(doraReady, readyContent) -- 3561
				print("Dora Dora is ready!") -- 3562
			end -- 3555
		end -- 3528
	end -- 3528
	if App.platform == "Emscripten" then -- 3563
		status.url = nil -- 3564
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3565
	end -- 3563
	HttpServer:clearStaticCacheControls() -- 3566
	HttpServer:setStaticCacheControl("no-cache") -- 3567
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3568
	if HttpServer:start(8866) then -- 3572
		local localIP = HttpServer.localIP -- 3573
		if localIP == "" then -- 3574
			localIP = "localhost" -- 3574
		end -- 3574
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3575
		return HttpServer:startWS(8868) -- 3576
	else -- 3578
		status.url = nil -- 3578
		return print("8866 Port not available!") -- 3579
	end -- 3572
end)) -- 3524
nativeExportFormats = function(root, cli) -- 3581
	if App.platform == "Web" then -- 3582
		return nil -- 3582
	end -- 3582
	root = Path(root, "") -- 3583
	local relative = relativeToRoot(root, Content.writablePath) -- 3584
	if relative == "" then -- 3585
		return nil -- 3586
	end -- 3585
	if relative then -- 3587
		for part in relative:gmatch("[^/\\]+") do -- 3589
			if part:sub(1, 1) == "." then -- 3590
				return nil -- 3590
			end -- 3590
		end -- 3589
	elseif not cli then -- 3591
		return nil -- 3592
	end -- 3587
	return { -- 3593
		"windows", -- 3593
		"android" -- 3593
	} -- 3593
end -- 3581
nativeExportInfo = function(projectRoot) -- 3595
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3596
	local formats -- 3597
	if project and project.kind == "dora" then -- 3597
		formats = nativeExportFormats(projectRoot) -- 3597
	end -- 3597
	local legacy -- 3598
	if formats then -- 3598
		local _exp_0 = App.platform -- 3599
		if "Windows" == _exp_0 then -- 3600
			legacy = "windows" -- 3600
		elseif "Android" == _exp_0 then -- 3601
			legacy = "android" -- 3601
		end -- 3599
	end -- 3598
	return { -- 3602
		success = true, -- 3602
		found = true, -- 3602
		projectRoot = projectRoot, -- 3602
		title = Path:getFilename(projectRoot), -- 3602
		nativeExports = formats, -- 3602
		nativeExport = legacy, -- 3602
		androidExportOnDevice = App.platform == "Android" -- 3602
	} -- 3602
end -- 3595
local _anon_func_23 = function(format, formats) -- 3614
	for _index_0 = 1, #formats do -- 3614
		if formats[_index_0] == format then -- 3614
			return true -- 3614
		end -- 3614
	end -- 3614
	return false -- 3614
end -- 3614
local _anon_func_24 = function() -- 3616
	local _val_0 = App.platform -- 3616
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3616
end -- 3616
local registerNativeExportRoutes -- 3605
registerNativeExportRoutes = function() -- 3605
	local nativeExporting = false -- 3606
	local exportTemplateJobs = { } -- 3607
	local exportGame -- 3609
	exportGame = function(req, signing, job) -- 3609
		do -- 3610
			local _type_0 = type(req) -- 3610
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3610
			if _tab_0 then -- 3610
				local path -- 3610
				do -- 3610
					local _obj_0 = req.body -- 3610
					local _type_1 = type(_obj_0) -- 3610
					if "table" == _type_1 or "userdata" == _type_1 then -- 3610
						path = _obj_0.path -- 3610
					end -- 3610
				end -- 3610
				local format -- 3610
				do -- 3610
					local _obj_0 = req.body -- 3610
					local _type_1 = type(_obj_0) -- 3610
					if "table" == _type_1 or "userdata" == _type_1 then -- 3610
						format = _obj_0.format -- 3610
					end -- 3610
				end -- 3610
				if path ~= nil and format ~= nil then -- 3610
					if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3611
						return invalidArguments -- 3611
					end -- 3611
					local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3612
					local web -- 3613
					web = ("html" == format or "http" == format) -- 3613
					if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3614
						return invalidArguments -- 3614
					end -- 3614
					if signing then -- 3615
						if not (format == "android" and _anon_func_24()) then -- 3616
							return invalidArguments -- 3616
						end -- 3616
						local android = req.body.android -- 3617
						if not (type(android) == "table" and type(android.game) == "table") then -- 3618
							return invalidArguments -- 3618
						end -- 3618
						if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3619
							return invalidArguments -- 3619
						end -- 3619
						if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3620
							return invalidArguments -- 3620
						end -- 3620
					elseif format == "android" and App.platform ~= "Android" then -- 3621
						return { -- 3622
							success = false, -- 3622
							message = "Use the local APK signing endpoint" -- 3622
						} -- 3622
					end -- 3615
					local zh = App.locale:match("^zh") -- 3623
					local project = Director:findProjectEntry(path, false) -- 3624
					local entry -- 3625
					if project and project.kind == "dora" then -- 3625
						entry = Path:replaceExt(project.file, "") -- 3625
					end -- 3625
					if not entry then -- 3626
						return { -- 3627
							success = false, -- 3627
							message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3627
						} -- 3627
					end -- 3626
					local template -- 3628
					if job then -- 3629
						template = { -- 3631
							chooseSource = function(target, message) -- 3631
								job.target = target -- 3632
								job.attempt = (job.attempt or 0) + 1 -- 3633
								job.message = message -- 3634
								job.source = nil -- 3635
								job.progress = 0 -- 3636
								local expires = App.runningTime + 180 -- 3637
								wait(function() -- 3638
									return job.source or job.canceled or App.runningTime >= expires -- 3638
								end) -- 3638
								if not (job.source or job.canceled) then -- 3639
									error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3640
								end -- 3639
								return job.source -- 3641
							end, -- 3631
							onProgress = function(status) -- 3642
								job.progress = status.progress -- 3643
								if status.progress >= 1 then -- 3644
									job.target = nil -- 3644
								end -- 3644
							end -- 3642
						} -- 3630
					end -- 3629
					local title = Path:getFilename(path) -- 3646
					local exporter = require("Script.Dev.NativeGameExport") -- 3647
					if format == "android" and not signing then -- 3648
						local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3649
						if ok then -- 3650
							return { -- 3650
								success = true -- 3650
							} -- 3650
						end -- 3650
						return { -- 3651
							success = false, -- 3651
							canceled = job and job.canceled, -- 3651
							message = tostring(result) -- 3651
						} -- 3651
					end -- 3648
					local newId = require("dora.new_game_id") -- 3652
					local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3653
					if not Content:mkdir(destination) then -- 3654
						return { -- 3655
							success = false, -- 3655
							message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3655
						} -- 3655
					end -- 3654
					local ok, result = pcall(function() -- 3656
						if format == "windows" then -- 3657
							local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3658
							return { -- 3659
								success = true, -- 3659
								archive = archive -- 3659
							} -- 3659
						end -- 3657
						local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3660
						return { -- 3661
							success = true, -- 3661
							archive = archive, -- 3661
							signingKey = signingKey -- 3661
						} -- 3661
					end) -- 3656
					if ok then -- 3662
						return result -- 3662
					end -- 3662
					Content:remove(destination) -- 3663
					return { -- 3664
						success = false, -- 3664
						canceled = job and job.canceled, -- 3664
						message = tostring(result) -- 3664
					} -- 3664
				end -- 3610
			end -- 3610
		end -- 3610
		return invalidArguments -- 3665
	end -- 3609
	local releaseExportJob -- 3667
	releaseExportJob = function(job, removeArchive) -- 3667
		exportTemplateJobs[job.id] = nil -- 3668
		if removeArchive and job.result.archive then -- 3669
			Content:remove(Path:getPath(job.result.archive)) -- 3670
		end -- 3669
		job.result = nil -- 3671
	end -- 3667
	local handleNativeExport -- 3673
	handleNativeExport = function(req, signing) -- 3673
		if signing == nil then -- 3673
			signing = false -- 3673
		end -- 3673
		local body = req.body -- 3674
		if not (type(body) == "table") then -- 3675
			return invalidArguments -- 3675
		end -- 3675
		local id = body.templateJob -- 3676
		if id ~= nil then -- 3677
			if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3678
				return invalidArguments -- 3678
			end -- 3678
		end -- 3677
		do -- 3679
			local action = body.templateAction -- 3679
			if action then -- 3679
				local job = exportTemplateJobs[id] -- 3680
				if not (job and job.signing == signing) then -- 3681
					return invalidArguments -- 3681
				end -- 3681
				if action == "status" then -- 3682
					local result = job.result -- 3683
					if result then -- 3683
						if body.retainResult == true then -- 3684
							if not job.read then -- 3686
								job.read = true -- 3687
								job.expires = App.runningTime + 21 * 60 -- 3688
							end -- 3686
						else -- 3690
							releaseExportJob(job, false) -- 3691
						end -- 3684
						return { -- 3692
							success = true, -- 3692
							result = result, -- 3692
							retained = body.retainResult == true -- 3692
						} -- 3692
					end -- 3683
				elseif action == "finish" then -- 3693
					if not (job.result and job.read) then -- 3694
						return invalidArguments -- 3694
					end -- 3694
					releaseExportJob(job, true) -- 3695
					return { -- 3696
						success = true -- 3696
					} -- 3696
				elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3697
					if not (job.target and not job.source and not job.canceled and not job.result) then -- 3698
						return invalidArguments -- 3698
					end -- 3698
					if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3699
						return invalidArguments -- 3699
					end -- 3699
					if action == "cancel" then -- 3700
						job.canceled = true -- 3701
					else -- 3703
						job.source = action -- 3703
						job.message = nil -- 3704
					end -- 3700
				else -- 3706
					return invalidArguments -- 3706
				end -- 3682
				return { -- 3707
					success = true, -- 3707
					target = job.target, -- 3707
					source = job.source, -- 3707
					progress = job.progress, -- 3707
					canceled = job.canceled, -- 3707
					attempt = job.attempt, -- 3707
					message = job.message -- 3707
				} -- 3707
			end -- 3679
		end -- 3679
		do -- 3708
			local existing = exportTemplateJobs[id] -- 3708
			if existing then -- 3708
				if not (existing.signing == signing) then -- 3709
					return invalidArguments -- 3709
				end -- 3709
				return { -- 3710
					success = true, -- 3710
					pending = true -- 3710
				} -- 3710
			end -- 3708
		end -- 3708
		if nativeExporting then -- 3711
			local zh = App.locale:match("^zh") -- 3712
			return { -- 3713
				success = false, -- 3713
				message = zh and "正在导出游戏" or "A game export is in progress" -- 3713
			} -- 3713
		end -- 3711
		nativeExporting = true -- 3714
		if not id then -- 3715
			local _ <close> = setmetatable({ }, { -- 3716
				__close = function() -- 3716
					nativeExporting = false -- 3716
				end -- 3716
			}) -- 3716
			return exportGame(req, signing) -- 3717
		end -- 3715
		local job = { -- 3718
			id = id, -- 3718
			signing = signing -- 3718
		} -- 3718
		exportTemplateJobs[id] = job -- 3719
		Director.systemScheduler:schedule(once(function() -- 3722
			local ok, result = pcall(exportGame, req, signing, job) -- 3723
			req = nil -- 3724
			job.result = ok and result or { -- 3725
				success = false, -- 3725
				message = tostring(result) -- 3725
			} -- 3725
			result = nil -- 3726
			nativeExporting = false -- 3727
			job.expires = App.runningTime + 120 -- 3728
			while exportTemplateJobs[id] == job do -- 3729
				local remaining = job.expires - App.runningTime -- 3730
				if remaining <= 0 then -- 3731
					releaseExportJob(job, true) -- 3732
					break -- 3733
				end -- 3731
				sleep(remaining) -- 3734
			end -- 3729
		end)) -- 3722
		return { -- 3735
			success = true, -- 3735
			pending = true -- 3735
		} -- 3735
	end -- 3673
	HttpServer:postSchedule("/native-game/export", function(req) -- 3737
		return handleNativeExport(req) -- 3737
	end) -- 3737
	return HttpServer:postSchedule("/native-game/sign", function(req) -- 3738
		return handleNativeExport(req, true) -- 3738
	end) -- 3738
end -- 3605
registerNativeExportRoutes() -- 3740
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3742
HttpServer:postSchedule("/community", function(req) -- 3744
	local Catalog = require("Tools.ResourceDownloader.CatalogSync") -- 3745
	local Installer = require("Tools.ResourceDownloader.GitInstaller") -- 3746
	local resolve -- 3747
	resolve = function(promise) -- 3747
		local result -- 3748
		promise["then"](promise, (function(_, value) -- 3749
			result = value -- 3749
		end), (function(_, err) -- 3749
			result = { -- 3749
				success = false, -- 3749
				message = tostring(err) -- 3749
			} -- 3749
		end)) -- 3749
		wait(function() -- 3750
			return result ~= nil -- 3750
		end) -- 3750
		return result -- 3751
	end -- 3747
	local action, id, version -- 3752
	do -- 3752
		local _obj_0 = req.body -- 3752
		action, id, version = _obj_0.action, _obj_0.id, _obj_0.version -- 3752
	end -- 3752
	if action ~= "list" and action ~= "refresh" and action ~= "install" then -- 3753
		return invalidArguments -- 3754
	end -- 3753
	local data = Catalog.loadCachedCatalog() -- 3755
	if action == "refresh" or (action == "list" and not data.success) then -- 3756
		data = resolve(Catalog.syncCatalog({ -- 3757
			force = action == "refresh" -- 3757
		})) -- 3757
	end -- 3756
	if not data.success then -- 3758
		return data -- 3758
	end -- 3758
	local items = { } -- 3759
	local _list_0 = data.snapshot.catalog.resources -- 3760
	for _index_0 = 1, #_list_0 do -- 3760
		local resource = _list_0[_index_0] -- 3760
		if resource.status == "blocked" then -- 3761
			goto _continue_0 -- 3761
		end -- 3761
		if action == "install" then -- 3762
			if not (resource.id == id) then -- 3763
				goto _continue_0 -- 3763
			end -- 3763
			if resource.status == "unavailable" then -- 3764
				return invalidArguments -- 3764
			end -- 3764
			local _list_1 = resource.versions -- 3765
			for _index_1 = 1, #_list_1 do -- 3765
				local release = _list_1[_index_1] -- 3765
				if release.name == version then -- 3766
					return resolve(Installer.installResource(resource, release, { -- 3768
						onProgress = function(_, status) -- 3768
							return emit("AppWS", "Send", json.encode({ -- 3769
								name = "CommunityProgress", -- 3769
								id = id, -- 3769
								progress = status.progress, -- 3769
								message = status.message -- 3769
							})) -- 3769
						end -- 3768
					})) -- 3767
				end -- 3766
			end -- 3765
			return invalidArguments -- 3770
		end -- 3762
		local path = Installer.getResourceInstallPath(resource.id) -- 3771
		if Installer.isResourceInstalled(resource.id) then -- 3772
			resource.installedPath = path -- 3772
		end -- 3772
		if resource.bannerPath then -- 3773
			local name = "community-" .. tostring(resource.id) .. ".jpg" -- 3774
			local target = Path(HttpServer.wwwPath, name) -- 3775
			if (action ~= "refresh" and Content:exist(target)) or Content:copyAsync(resource.bannerPath, target) then -- 3776
				resource.banner = "/" .. tostring(name) .. "?v=" .. tostring(data.snapshot.commit) -- 3777
			end -- 3776
		end -- 3773
		resource.bannerPath, resource.projectPath = nil, nil -- 3778
		items[#items + 1] = resource -- 3779
		::_continue_0:: -- 3761
	end -- 3760
	if action == "install" then -- 3780
		return invalidArguments -- 3781
	end -- 3780
	return { -- 3782
		success = true, -- 3782
		items = items, -- 3782
		message = data.message -- 3782
	} -- 3782
end) -- 3744
local _anon_func_25 = function(Entry, req) -- 3787
	if req.body.reveal == true then -- 3787
		return Entry.getAuthCode() -- 3787
	else -- 3787
		return nil -- 3787
	end -- 3787
end -- 3787
HttpServer:post("/browser-access", function(req) -- 3784
	if not req.localAccess then -- 3785
		return { -- 3785
			success = false -- 3785
		} -- 3785
	end -- 3785
	local Entry = require("Script.Dev.Entry") -- 3786
	return { -- 3787
		success = true, -- 3787
		url = status.url, -- 3787
		code = _anon_func_25(Entry, req) -- 3787
	} -- 3787
end) -- 3784
return _module_0 -- 1
