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
normalizeAssetPaths = function(paths, deleting) -- 1909
	if deleting == nil then -- 1909
		deleting = false -- 1909
	end -- 1909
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
		if not deleting then -- 1915
			local relative = relativeToRoot(path, Content.writablePath) -- 1916
			if relative == nil or relative == "" or not Content:exist(path) then -- 1917
				return nil -- 1917
			end -- 1917
		end -- 1915
		if not unique[path] then -- 1918
			unique[path] = true -- 1919
			candidates[#candidates + 1] = path -- 1920
		end -- 1918
	end -- 1913
	table.sort(candidates, function(a, b) -- 1921
		return #a < #b -- 1921
	end) -- 1921
	local result = { } -- 1922
	for _index_0 = 1, #candidates do -- 1923
		local path = candidates[_index_0] -- 1923
		local contained = false -- 1924
		for _index_1 = 1, #result do -- 1925
			local parent = result[_index_1] -- 1925
			if relativeToRoot(path, parent) ~= nil then -- 1926
				contained = true -- 1927
				break -- 1928
			end -- 1926
		end -- 1925
		if not contained then -- 1929
			result[#result + 1] = path -- 1929
		end -- 1929
	end -- 1923
	return result -- 1930
end -- 1909
HttpServer:postSchedule("/assets/batch", function(req) -- 1932
	do -- 1933
		local _type_0 = type(req) -- 1933
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1933
		if _tab_0 then -- 1933
			local operation -- 1933
			do -- 1933
				local _obj_0 = req.body -- 1933
				local _type_1 = type(_obj_0) -- 1933
				if "table" == _type_1 or "userdata" == _type_1 then -- 1933
					operation = _obj_0.operation -- 1933
				end -- 1933
			end -- 1933
			local sources -- 1933
			do -- 1933
				local _obj_0 = req.body -- 1933
				local _type_1 = type(_obj_0) -- 1933
				if "table" == _type_1 or "userdata" == _type_1 then -- 1933
					sources = _obj_0.sources -- 1933
				end -- 1933
			end -- 1933
			if operation ~= nil and sources ~= nil then -- 1933
				local preview = operation == "previewDelete" -- 1935
				if not (preview or ("delete" == operation or "copy" == operation or "move" == operation)) then -- 1936
					return { -- 1936
						success = false, -- 1936
						message = "invalid operation" -- 1936
					} -- 1936
				end -- 1936
				local deleting = preview or operation == "delete" -- 1937
				sources = normalizeAssetPaths(sources, deleting) -- 1938
				if not (sources and #sources > 0) then -- 1939
					return { -- 1939
						success = false, -- 1939
						message = "invalid sources" -- 1939
					} -- 1939
				end -- 1939
				if deleting then -- 1940
					local validateDeleteAsset -- 1941
					validateDeleteAsset = function(path) -- 1941
						local relative = relativeToRoot(path, Content.writablePath) -- 1942
						if relative == nil then -- 1943
							return "outside_workspace" -- 1943
						end -- 1943
						if relative == "" then -- 1944
							return "workspace_root" -- 1944
						end -- 1944
						if isIDEWebViewProfilePath(path, true) then -- 1945
							return "protected_directory" -- 1945
						end -- 1945
						if not Content:exist(path) then -- 1946
							return "not_found" -- 1946
						end -- 1946
						return nil -- 1947
					end -- 1941
					local blocked, deletable = { }, { } -- 1948
					local message = nil -- 1949
					for _index_0 = 1, #sources do -- 1950
						local path = sources[_index_0] -- 1950
						local reason = validateDeleteAsset(path) -- 1951
						if reason then -- 1952
							if reason == "protected_directory" then -- 1953
								message = "Cannot delete the IDE WebView2 data directory" -- 1953
							end -- 1953
							blocked[#blocked + 1] = { -- 1954
								path = path, -- 1954
								reason = reason -- 1954
							} -- 1954
						else -- 1956
							deletable[#deletable + 1] = path -- 1956
						end -- 1952
					end -- 1950
					if preview or #blocked > 0 then -- 1957
						return { -- 1957
							success = preview, -- 1957
							blocked = blocked, -- 1957
							deletable = deletable, -- 1957
							message = message -- 1957
						} -- 1957
					end -- 1957
				end -- 1940
				local target = req.body.target -- 1958
				local destinations = { } -- 1959
				if operation ~= "delete" then -- 1960
					if not (type(target) == "string") then -- 1961
						return { -- 1961
							success = false, -- 1961
							message = "invalid target" -- 1961
						} -- 1961
					end -- 1961
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1962
					if targetRelative == nil then -- 1963
						return { -- 1963
							success = false, -- 1963
							message = "invalid target" -- 1963
						} -- 1963
					end -- 1963
					if not (Content:exist(target) and Content:isdir(target)) then -- 1964
						return { -- 1964
							success = false, -- 1964
							message = "invalid target" -- 1964
						} -- 1964
					end -- 1964
					for _index_0 = 1, #sources do -- 1965
						local source = sources[_index_0] -- 1965
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1966
							return { -- 1967
								success = false, -- 1967
								message = "target inside source" -- 1967
							} -- 1967
						end -- 1966
						local destination = Path(target, Path:getFilename(source)) -- 1968
						if Content:exist(destination) then -- 1969
							return { -- 1969
								success = false, -- 1969
								message = "target existed" -- 1969
							} -- 1969
						end -- 1969
						if destinations[destination] then -- 1970
							return { -- 1970
								success = false, -- 1970
								message = "duplicate target" -- 1970
							} -- 1970
						end -- 1970
						destinations[destination] = true -- 1971
					end -- 1965
				end -- 1960
				local changes = { } -- 1972
				local affectedSet = { } -- 1973
				local affectedDirectories = { } -- 1974
				local addAffected -- 1975
				addAffected = function(dir) -- 1975
					if affectedSet[dir] then -- 1976
						return -- 1976
					end -- 1976
					affectedSet[dir] = true -- 1977
					affectedDirectories[#affectedDirectories + 1] = dir -- 1978
				end -- 1975
				if operation ~= "delete" then -- 1979
					addAffected(target) -- 1979
				end -- 1979
				for index, source in ipairs(sources) do -- 1980
					addAffected(Path:getPath(source)) -- 1981
					if operation == "delete" then -- 1982
						if not deleteAsset(source) then -- 1983
							local remaining -- 1984
							do -- 1984
								local _accum_0 = { } -- 1984
								local _len_0 = 1 -- 1984
								for i = index + 1, #sources do -- 1984
									_accum_0[_len_0] = sources[i] -- 1984
									_len_0 = _len_0 + 1 -- 1984
								end -- 1984
								remaining = _accum_0 -- 1984
							end -- 1984
							return { -- 1985
								success = false, -- 1985
								failedPath = source, -- 1985
								remaining = remaining, -- 1985
								changes = changes, -- 1985
								affectedDirectories = affectedDirectories -- 1985
							} -- 1985
						end -- 1983
						changes[#changes + 1] = { -- 1986
							old = source -- 1986
						} -- 1986
					else -- 1988
						local destination = Path(target, Path:getFilename(source)) -- 1988
						local ok -- 1989
						if operation == "copy" then -- 1989
							ok = Content:copyAsync(source, destination) -- 1990
						else -- 1992
							ok = moveAsset(source, destination) -- 1992
						end -- 1989
						if not ok then -- 1993
							return { -- 1993
								success = false, -- 1993
								message = operation .. " failed", -- 1993
								changes = changes, -- 1993
								affectedDirectories = affectedDirectories -- 1993
							} -- 1993
						end -- 1993
						changes[#changes + 1] = { -- 1994
							old = source, -- 1994
							new = destination -- 1994
						} -- 1994
					end -- 1982
				end -- 1980
				return { -- 1995
					success = true, -- 1995
					changes = changes, -- 1995
					affectedDirectories = affectedDirectories -- 1995
				} -- 1995
			end -- 1933
		end -- 1933
	end -- 1933
	return { -- 1932
		success = false, -- 1932
		message = "invalid request" -- 1932
	} -- 1932
end) -- 1932
local projectFallbackPaths -- 1997
projectFallbackPaths = function(projectRoot, projFile) -- 1997
	local paths, seen = { }, { } -- 1998
	local add -- 1999
	add = function(dir) -- 1999
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 2000
			seen[dir] = true -- 2001
			paths[#paths + 1] = dir -- 2002
		end -- 2000
	end -- 1999
	local addRoot -- 2003
	addRoot = function(root) -- 2003
		local roots = GetProjectSearchPaths(root) -- 2004
		for index = #roots, 1, -1 do -- 2005
			add(roots[index]) -- 2006
		end -- 2005
	end -- 2003
	addRoot(projectRoot) -- 2007
	if projFile and projFile ~= "" then -- 2008
		local projDir = getProjectDirFromFile(projFile) -- 2009
		if projDir then -- 2009
			addRoot(projDir) -- 2010
		else -- 2012
			add(Path:getPath(projFile)) -- 2012
		end -- 2009
	end -- 2008
	return paths -- 2013
end -- 1997
local withProjectSearchPaths -- 2015
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 2015
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 2016
	if not (#fallbackPaths > 0) then -- 2017
		return fn() -- 2017
	end -- 2017
	local searchPaths = Content.searchPaths -- 2018
	for _index_0 = 1, #fallbackPaths do -- 2019
		local dir = fallbackPaths[_index_0] -- 2019
		Content:addSearchPath(dir) -- 2019
	end -- 2019
	local _ <close> = setmetatable({ }, { -- 2020
		__close = function() -- 2020
			Content.searchPaths = searchPaths -- 2020
		end -- 2020
	}) -- 2020
	return fn() -- 2021
end -- 2015
HttpServer:post("/exist", function(req) -- 2022
	do -- 2023
		local _type_0 = type(req) -- 2023
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2023
		if _tab_0 then -- 2023
			local file -- 2023
			do -- 2023
				local _obj_0 = req.body -- 2023
				local _type_1 = type(_obj_0) -- 2023
				if "table" == _type_1 or "userdata" == _type_1 then -- 2023
					file = _obj_0.file -- 2023
				end -- 2023
			end -- 2023
			if file ~= nil then -- 2023
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 2024
					return { -- 2025
						success = Content:exist(file) -- 2025
					} -- 2025
				end) -- 2024
			end -- 2023
		end -- 2023
	end -- 2023
	return { -- 2022
		success = false -- 2022
	} -- 2022
end) -- 2022
HttpServer:postSchedule("/read", function(req) -- 2026
	do -- 2027
		local _type_0 = type(req) -- 2027
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2027
		if _tab_0 then -- 2027
			local path -- 2027
			do -- 2027
				local _obj_0 = req.body -- 2027
				local _type_1 = type(_obj_0) -- 2027
				if "table" == _type_1 or "userdata" == _type_1 then -- 2027
					path = _obj_0.path -- 2027
				end -- 2027
			end -- 2027
			if path ~= nil then -- 2027
				local readFile -- 2028
				readFile = function() -- 2028
					if Content:exist(path) and not Content:isdir(path) then -- 2029
						local content = Content:loadAsync(path) -- 2030
						if content then -- 2030
							return { -- 2031
								content = content, -- 2031
								success = true, -- 2031
								fullPath = Content:getFullPath(path) -- 2031
							} -- 2031
						end -- 2030
					end -- 2029
					return nil -- 2028
				end -- 2028
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2032
				if result then -- 2032
					return result -- 2032
				end -- 2032
			end -- 2027
		end -- 2027
	end -- 2027
	return { -- 2026
		success = false -- 2026
	} -- 2026
end) -- 2026
local agentDocLanguage -- 2034
agentDocLanguage = function(language) -- 2034
	if language == "zh-Hans" then -- 2035
		return "zh" -- 2035
	else -- 2035
		return "en" -- 2035
	end -- 2035
end -- 2034
HttpServer:postSchedule("/doc/search", function(req) -- 2037
	local body = req.body or { } -- 2038
	local language = body.docLanguage -- 2039
	if not (("en" == language or "zh-Hans" == language)) then -- 2040
		return { -- 2040
			success = false, -- 2040
			message = "unsupported doc language" -- 2040
		} -- 2040
	end -- 2040
	local docType = body.docType -- 2041
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2042
		return { -- 2042
			success = false, -- 2042
			message = "unsupported doc type" -- 2042
		} -- 2042
	end -- 2042
	local codeLanguage = body.programmingLanguage -- 2043
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2044
		return { -- 2044
			success = false, -- 2044
			message = "unsupported programming language" -- 2044
		} -- 2044
	end -- 2044
	if not body.pattern then -- 2045
		return { -- 2045
			success = false, -- 2045
			message = "missing pattern" -- 2045
		} -- 2045
	end -- 2045
	local result = nil -- 2046
	AgentTools.searchDoraDocHttp({ -- 2048
		pattern = body.pattern, -- 2048
		docLanguage = agentDocLanguage(language), -- 2049
		docType = docType, -- 2050
		programmingLanguage = codeLanguage, -- 2051
		limit = body.limit, -- 2052
		useRegex = body.useRegex, -- 2053
		caseSensitive = body.caseSensitive, -- 2054
		includeContent = body.includeContent, -- 2055
		contentWindow = body.contentWindow -- 2056
	}, function(res) -- 2057
		result = res -- 2058
	end) -- 2047
	wait(function() -- 2059
		return result ~= nil -- 2059
	end) -- 2059
	if result and result.success then -- 2060
		result.docLanguage = language -- 2061
	end -- 2060
	if result then -- 2062
		return result -- 2063
	else -- 2065
		return { -- 2065
			success = false, -- 2065
			message = "doc search failed" -- 2065
		} -- 2065
	end -- 2062
	return { -- 2037
		success = false, -- 2037
		message = "invalid call" -- 2037
	} -- 2037
end) -- 2037
HttpServer:postSchedule("/doc/read", function(req) -- 2067
	local body = req.body or { } -- 2068
	local language = body.docLanguage -- 2069
	if not (("en" == language or "zh-Hans" == language)) then -- 2070
		return { -- 2070
			success = false, -- 2070
			message = "unsupported doc language" -- 2070
		} -- 2070
	end -- 2070
	if not body.file then -- 2071
		return { -- 2071
			success = false, -- 2071
			message = "missing file" -- 2071
		} -- 2071
	end -- 2071
	local result = AgentTools.readDoraDoc({ -- 2073
		docLanguage = agentDocLanguage(language), -- 2073
		file = body.file, -- 2074
		startLine = body.startLine, -- 2075
		endLine = body.endLine -- 2076
	}) -- 2072
	if result and result.success then -- 2077
		result.docLanguage = language -- 2078
	end -- 2077
	return result -- 2079
end) -- 2067
local readSyncFile -- 2081
readSyncFile = function(req) -- 2081
	do -- 2082
		local _type_0 = type(req) -- 2082
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2082
		if _tab_0 then -- 2082
			local params = req.params -- 2082
			if params ~= nil then -- 2082
				local path = params.path -- 2083
				if not (type(path) == "string" and path ~= "") then -- 2084
					return { -- 2084
						success = false, -- 2084
						message = "invalid path" -- 2084
					} -- 2084
				end -- 2084
				local exts -- 2085
				if params.exts then -- 2085
					local _accum_0 = { } -- 2086
					local _len_0 = 1 -- 2086
					for ext in params.exts:gmatch("[^|]*") do -- 2086
						_accum_0[_len_0] = ext -- 2086
						_len_0 = _len_0 + 1 -- 2086
					end -- 2086
					exts = _accum_0 -- 2086
				else -- 2087
					exts = { -- 2087
						"" -- 2087
					} -- 2087
				end -- 2085
				local readFileAt -- 2088
				readFileAt = function(targetPath) -- 2088
					if Content:exist(targetPath) then -- 2089
						local content = Content:load(targetPath) -- 2090
						if content then -- 2090
							return { -- 2091
								content = content, -- 2091
								success = true, -- 2091
								fullPath = Content:getFullPath(targetPath) -- 2091
							} -- 2091
						end -- 2090
					end -- 2089
					return nil -- 2088
				end -- 2088
				local readFile -- 2092
				readFile = function(fallbackPaths) -- 2092
					for _index_0 = 1, #exts do -- 2093
						local ext = exts[_index_0] -- 2093
						local targetPath = path .. ext -- 2094
						if not Content:isAbsolutePath(targetPath) then -- 2095
							for _index_1 = 1, #fallbackPaths do -- 2096
								local fallback = fallbackPaths[_index_1] -- 2096
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2097
								if fallbackResult then -- 2097
									return fallbackResult -- 2098
								end -- 2097
							end -- 2096
						end -- 2095
						local fileResult = readFileAt(targetPath) -- 2099
						if fileResult then -- 2099
							return fileResult -- 2100
						end -- 2099
					end -- 2093
					return nil -- 2092
				end -- 2092
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2101
				if readResult then -- 2101
					return readResult -- 2102
				end -- 2101
			end -- 2082
		end -- 2082
	end -- 2082
	return { -- 2081
		success = false -- 2081
	} -- 2081
end -- 2081
HttpServer:get("/read-sync", readSyncFile) -- 2104
HttpServer:post("/read-sync", function(req) -- 2105
	return readSyncFile({ -- 2105
		params = req.body -- 2105
	}) -- 2105
end) -- 2105
local addGeneratedSourceHeader -- 2107
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2107
	if preserveTIC80 == nil then -- 2107
		preserveTIC80 = false -- 2107
	end -- 2107
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2108
	if preserveTIC80 then -- 2109
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2110
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2111
		end -- 2110
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2112
	end -- 2109
	return tostring(header) .. "\n" .. tostring(codes) -- 2113
end -- 2107
local compileFileAsync -- 2115
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2115
	if projectRoot == nil then -- 2115
		projectRoot = nil -- 2115
	end -- 2115
	local file = inputFile -- 2116
	local searchPath -- 2117
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2117
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2118
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2121
	elseif not Content:isAbsolutePath(inputFile) then -- 2122
		searchPath = "" -- 2123
	else -- 2124
		local dir = getProjectDirFromFile(inputFile) -- 2124
		if dir then -- 2124
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2125
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2129
		else -- 2131
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2131
			searchPath = "" -- 2134
		end -- 2124
	end -- 2117
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2135
	local yueext = yue.options.extension -- 2136
	local resultCodes = nil -- 2137
	local resultError = nil -- 2138
	do -- 2139
		local _exp_0 = Path:getExt(inputFile) -- 2139
		if yueext == _exp_0 then -- 2139
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2140
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2141
				if not codes then -- 2142
					resultError = err -- 2143
					return -- 2144
				end -- 2142
				local extraGlobal -- 2145
				if isTIC80 then -- 2145
					extraGlobal = tic80APIs -- 2145
				else -- 2145
					extraGlobal = nil -- 2145
				end -- 2145
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2146
				if not success then -- 2147
					local diagnostics -- 2148
					do -- 2148
						local _accum_0 = { } -- 2148
						local _len_0 = 1 -- 2148
						for _index_0 = 1, #message do -- 2148
							local _des_0 = message[_index_0] -- 2148
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2148
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2149
							_len_0 = _len_0 + 1 -- 2149
						end -- 2148
						diagnostics = _accum_0 -- 2148
					end -- 2148
					resultError = table.concat(diagnostics, "\n") -- 2150
					return -- 2151
				end -- 2147
				if codes == "" then -- 2152
					resultCodes = "" -- 2153
					return nil -- 2154
				end -- 2152
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2155
				return resultCodes -- 2156
			end, function(success) -- 2141
				if not success then -- 2157
					if resultCodes == nil then -- 2158
						resultCodes = false -- 2159
					elseif resultCodes ~= "" then -- 2160
						resultCodes = false -- 2161
						resultError = "failed to save " .. tostring(outputFile) -- 2162
					end -- 2158
				end -- 2157
			end) -- 2141
		elseif "tl" == _exp_0 then -- 2163
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2164
			if isTIC80 then -- 2165
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2166
			end -- 2165
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2167
			if codes then -- 2168
				if isTIC80 then -- 2169
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2170
				end -- 2169
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2171
				if not Content:saveAsync(outputFile, resultCodes) then -- 2172
					resultCodes = false -- 2173
					resultError = "failed to save " .. tostring(outputFile) -- 2174
				end -- 2172
			else -- 2176
				resultCodes = false -- 2176
				resultError = err -- 2177
			end -- 2168
		elseif "xml" == _exp_0 then -- 2178
			local codes, err = xml.tolua(sourceCodes) -- 2179
			if codes then -- 2180
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2181
				if not Content:saveAsync(outputFile, resultCodes) then -- 2182
					resultCodes = false -- 2183
					resultError = "failed to save " .. tostring(outputFile) -- 2184
				end -- 2182
			else -- 2186
				resultCodes = false -- 2186
				resultError = err -- 2187
			end -- 2180
		end -- 2139
	end -- 2139
	wait(function() -- 2188
		return resultCodes ~= nil -- 2188
	end) -- 2188
	if resultCodes then -- 2189
		return resultCodes -- 2190
	else -- 2192
		return nil, resultError -- 2192
	end -- 2189
	return nil -- 2115
end -- 2115
HttpServer:postSchedule("/write", function(req) -- 2194
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2195
	local buildSucceeded = false -- 2196
	local _ <close> = setmetatable({ }, { -- 2197
		__close = function() -- 2197
			return finishUpdate(buildSucceeded) -- 2197
		end -- 2197
	}) -- 2197
	do -- 2198
		local _type_0 = type(req) -- 2198
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2198
		if _tab_0 then -- 2198
			local path -- 2198
			do -- 2198
				local _obj_0 = req.body -- 2198
				local _type_1 = type(_obj_0) -- 2198
				if "table" == _type_1 or "userdata" == _type_1 then -- 2198
					path = _obj_0.path -- 2198
				end -- 2198
			end -- 2198
			local content -- 2198
			do -- 2198
				local _obj_0 = req.body -- 2198
				local _type_1 = type(_obj_0) -- 2198
				if "table" == _type_1 or "userdata" == _type_1 then -- 2198
					content = _obj_0.content -- 2198
				end -- 2198
			end -- 2198
			if path ~= nil and content ~= nil then -- 2198
				if Content:saveAsync(path, content) then -- 2199
					do -- 2200
						local _exp_0 = Path:getExt(path) -- 2200
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2200
							if '' == Path:getExt(Path:getName(path)) then -- 2201
								local resultCodes = compileFileAsync(path, content) -- 2202
								buildSucceeded = resultCodes ~= nil -- 2203
								return { -- 2204
									success = true, -- 2204
									resultCodes = resultCodes -- 2204
								} -- 2204
							end -- 2201
						end -- 2200
					end -- 2200
					buildSucceeded = true -- 2205
					return { -- 2206
						success = true -- 2206
					} -- 2206
				end -- 2199
			end -- 2198
		end -- 2198
	end -- 2198
	return { -- 2194
		success = false -- 2194
	} -- 2194
end) -- 2194
local getWaProjectDirFromFile = nil -- 2208
HttpServer:postSchedule("/build", function(req) -- 2210
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2211
	local buildSucceeded = false -- 2212
	local _ <close> = setmetatable({ }, { -- 2213
		__close = function() -- 2213
			return finishUpdate(buildSucceeded) -- 2213
		end -- 2213
	}) -- 2213
	do -- 2214
		local _type_0 = type(req) -- 2214
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2214
		if _tab_0 then -- 2214
			local path -- 2214
			do -- 2214
				local _obj_0 = req.body -- 2214
				local _type_1 = type(_obj_0) -- 2214
				if "table" == _type_1 or "userdata" == _type_1 then -- 2214
					path = _obj_0.path -- 2214
				end -- 2214
			end -- 2214
			if path ~= nil then -- 2214
				local projectRoot = req.body.projectRoot -- 2215
				if Content:isdir(path) then -- 2216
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
					end -- 2217
				end -- 2216
				local _exp_0 = Path:getExt(path) -- 2223
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2224
					local content = Content:loadAsync(path) -- 2225
					if content then -- 2225
						local result = godotCheckAsync(path, content, false) -- 2226
						buildSucceeded = result.success and not result.skipped -- 2227
						return { -- 2228
							success = buildSucceeded, -- 2228
							resultCodes = "", -- 2228
							info = result.info -- 2228
						} -- 2228
					end -- 2225
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2229
					if '' == Path:getExt(Path:getName(path)) then -- 2230
						local content = Content:loadAsync(path) -- 2231
						if content then -- 2231
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2232
							if resultCodes then -- 2233
								buildSucceeded = true -- 2234
								return { -- 2235
									success = true, -- 2235
									resultCodes = resultCodes -- 2235
								} -- 2235
							end -- 2233
							return { -- 2236
								success = false, -- 2236
								message = compileError or "Compilation failed" -- 2236
							} -- 2236
						end -- 2231
					end -- 2230
				elseif "wa" == _exp_0 then -- 2237
					local projDir = getWaProjectDirFromFile(path) -- 2238
					if projDir then -- 2238
						local message = Wasm:buildWaAsync(projDir) -- 2239
						if message == "" then -- 2240
							return { -- 2241
								success = true -- 2241
							} -- 2241
						else -- 2243
							return { -- 2243
								success = false, -- 2243
								message = message -- 2243
							} -- 2243
						end -- 2240
					else -- 2245
						return { -- 2245
							success = false, -- 2245
							message = 'Wa file needs a project' -- 2245
						} -- 2245
					end -- 2238
				end -- 2223
			end -- 2214
		end -- 2214
	end -- 2214
	return { -- 2210
		success = false -- 2210
	} -- 2210
end) -- 2210
local extentionLevels = { -- 2248
	vs = 2, -- 2248
	bl = 2, -- 2249
	ts = 1, -- 2250
	tsx = 1, -- 2251
	tl = 1, -- 2252
	yue = 1, -- 2253
	xml = 1, -- 2254
	lua = 0 -- 2255
} -- 2247
local visitAssets -- 2257
visitAssets = function(path, workspace, builtin, recursive) -- 2257
	if recursive == nil then -- 2257
		recursive = true -- 2257
	end -- 2257
	local children = nil -- 2258
	local dirs = Content:getDirs(path) -- 2259
	for _index_0 = 1, #dirs do -- 2260
		local dir = dirs[_index_0] -- 2260
		local dirPath = Path(path, dir) -- 2261
		if workspace then -- 2262
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2263
				goto _continue_0 -- 2264
			end -- 2263
			if isIDEWebViewProfilePath(dirPath) then -- 2265
				goto _continue_0 -- 2265
			end -- 2265
		elseif dir == ".git" or dir == ".godot" then -- 2266
			goto _continue_0 -- 2267
		end -- 2262
		if not children then -- 2268
			children = { } -- 2268
		end -- 2268
		if recursive then -- 2269
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2270
		else -- 2272
			children[#children + 1] = { -- 2273
				key = dirPath, -- 2273
				dir = true, -- 2274
				title = dir, -- 2275
				builtin = builtin, -- 2276
				isLeaf = false -- 2277
			} -- 2272
		end -- 2269
		::_continue_0:: -- 2261
	end -- 2260
	local files = Content:getFiles(path) -- 2279
	local names = { } -- 2280
	for _index_0 = 1, #files do -- 2281
		local file = files[_index_0] -- 2281
		if (".DS_Store" == file) then -- 2282
			goto _continue_1 -- 2283
		end -- 2282
		local ext = Path:getExt(file) -- 2284
		if not extentionLevels[ext] then -- 2285
			names[file] = "" -- 2286
			goto _continue_1 -- 2287
		end -- 2285
		local name = Path:getName(file) -- 2288
		ext = names[name] -- 2289
		if ext then -- 2289
			local lv1 -- 2290
			do -- 2290
				local _exp_0 = extentionLevels[ext] -- 2290
				if _exp_0 ~= nil then -- 2290
					lv1 = _exp_0 -- 2290
				else -- 2290
					lv1 = -1 -- 2290
				end -- 2290
			end -- 2290
			ext = Path:getExt(file) -- 2291
			local lv2 -- 2292
			do -- 2292
				local _exp_0 = extentionLevels[ext] -- 2292
				if _exp_0 ~= nil then -- 2292
					lv2 = _exp_0 -- 2292
				else -- 2292
					lv2 = -1 -- 2292
				end -- 2292
			end -- 2292
			if lv2 > lv1 then -- 2293
				names[name] = ext -- 2294
			elseif lv2 == lv1 then -- 2295
				names[name .. '.' .. ext] = "" -- 2296
			end -- 2293
		else -- 2298
			ext = Path:getExt(file) -- 2298
			if not extentionLevels[ext] then -- 2299
				names[file] = "" -- 2300
			else -- 2302
				names[name] = ext -- 2302
			end -- 2299
		end -- 2289
		::_continue_1:: -- 2282
	end -- 2281
	do -- 2303
		local _accum_0 = { } -- 2303
		local _len_0 = 1 -- 2303
		for name, ext in pairs(names) do -- 2303
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2303
			_len_0 = _len_0 + 1 -- 2303
		end -- 2303
		files = _accum_0 -- 2303
	end -- 2303
	for _index_0 = 1, #files do -- 2304
		local file = files[_index_0] -- 2304
		if not children then -- 2305
			children = { } -- 2305
		end -- 2305
		children[#children + 1] = { -- 2307
			key = Path(path, file), -- 2307
			dir = false, -- 2308
			title = file, -- 2309
			builtin = builtin -- 2310
		} -- 2306
	end -- 2304
	if children then -- 2312
		table.sort(children, function(a, b) -- 2313
			if a.dir == b.dir then -- 2314
				return a.title < b.title -- 2315
			else -- 2317
				return a.dir -- 2317
			end -- 2314
		end) -- 2313
	end -- 2312
	return { -- 2319
		key = path, -- 2319
		dir = true, -- 2320
		title = Path:getFilename(path), -- 2321
		builtin = builtin, -- 2322
		isLeaf = not children, -- 2323
		children = children -- 2324
	} -- 2318
end -- 2257
HttpServer:post("/assets/children", function(req) -- 2327
	do -- 2328
		local _type_0 = type(req) -- 2328
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2328
		if _tab_0 then -- 2328
			local path -- 2328
			do -- 2328
				local _obj_0 = req.body -- 2328
				local _type_1 = type(_obj_0) -- 2328
				if "table" == _type_1 or "userdata" == _type_1 then -- 2328
					path = _obj_0.path -- 2328
				end -- 2328
			end -- 2328
			if path ~= nil then -- 2328
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2329
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2330
					return { -- 2330
						success = false -- 2330
					} -- 2330
				end -- 2330
				if workspace and isIDEWebViewProfilePath(path) then -- 2331
					return { -- 2331
						success = false -- 2331
					} -- 2331
				end -- 2331
				local node = visitAssets(path, workspace, builtin, false) -- 2332
				return { -- 2333
					success = true, -- 2333
					children = node.children or { } -- 2333
				} -- 2333
			end -- 2328
		end -- 2328
	end -- 2328
	return { -- 2327
		success = false -- 2327
	} -- 2327
end) -- 2327
HttpServer:post("/assets/files", function(req) -- 2335
	do -- 2336
		local _type_0 = type(req) -- 2336
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2336
		if _tab_0 then -- 2336
			local path -- 2336
			do -- 2336
				local _obj_0 = req.body -- 2336
				local _type_1 = type(_obj_0) -- 2336
				if "table" == _type_1 or "userdata" == _type_1 then -- 2336
					path = _obj_0.path -- 2336
				end -- 2336
			end -- 2336
			if path ~= nil then -- 2336
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2337
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2338
				if not (workspace or builtin) then -- 2339
					return { -- 2339
						success = false -- 2339
					} -- 2339
				end -- 2339
				if not (Content:exist(path) and Content:isdir(path)) then -- 2340
					return { -- 2340
						success = false -- 2340
					} -- 2340
				end -- 2340
				if workspace and isIDEWebViewProfilePath(path) then -- 2341
					return { -- 2341
						success = false -- 2341
					} -- 2341
				end -- 2341
				local globs = { -- 2342
					"**", -- 2342
					"!**/.DS_Store", -- 2342
					"!**/.godot/**" -- 2342
				} -- 2342
				if workspace then -- 2343
					globs = { -- 2345
						"**", -- 2345
						"!**/.DS_Store", -- 2345
						"!**/.upload/**", -- 2346
						"!**/.download/**", -- 2346
						"!**/.www/**", -- 2347
						"!**/.build/**", -- 2347
						"!**/.git/**", -- 2348
						"!**/.cache/**", -- 2348
						"!**/.godot/**", -- 2349
						"!**/node_modules/**" -- 2350
					} -- 2344
				end -- 2343
				local files -- 2352
				do -- 2352
					local _accum_0 = { } -- 2352
					local _len_0 = 1 -- 2352
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2352
					for _index_0 = 1, #_list_0 do -- 2352
						local file = _list_0[_index_0] -- 2352
						local fullPath = Path(path, file) -- 2353
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2354
							goto _continue_0 -- 2354
						end -- 2354
						_accum_0[_len_0] = fullPath -- 2355
						_len_0 = _len_0 + 1 -- 2353
						::_continue_0:: -- 2353
					end -- 2352
					files = _accum_0 -- 2352
				end -- 2352
				return { -- 2356
					success = true, -- 2356
					files = files -- 2356
				} -- 2356
			end -- 2336
		end -- 2336
	end -- 2336
	return { -- 2335
		success = false -- 2335
	} -- 2335
end) -- 2335
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2400
	local _tab_0 = { -- 2400
		{ -- 2401
			key = Path(Content.assetPath), -- 2401
			dir = true, -- 2402
			builtin = true, -- 2403
			title = zh and "内置资源" or "Built-in", -- 2404
			children = builtinChildren -- 2405
		} -- 2400
	} -- 2407
	local _obj_0 = workspace.children or { } -- 2407
	local _idx_0 = #_tab_0 + 1 -- 2407
	for _index_0 = 1, #_obj_0 do -- 2407
		local _value_0 = _obj_0[_index_0] -- 2407
		_tab_0[_idx_0] = _value_0 -- 2407
		_idx_0 = _idx_0 + 1 -- 2407
	end -- 2407
	return _tab_0 -- 2400
end -- 2400
HttpServer:post("/assets", function(req) -- 2358
	local Entry = require("Script.Dev.Entry") -- 2359
	local engineDev = Entry.getEngineDev() -- 2360
	local workspace -- 2361
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2361
		workspace = { } -- 2362
	else -- 2364
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2364
	end -- 2361
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2365
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2366
	readme.title = zh and "说明文档" or "Readme" -- 2367
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2368
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2369
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2370
	tools.title = zh and "开发工具" or "Tools" -- 2371
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2372
	font.title = zh and "字体" or "Font" -- 2373
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2374
	lib.title = zh and "程序库" or "Lib" -- 2375
	if engineDev then -- 2376
		local _list_0 = lib.children -- 2377
		for _index_0 = 1, #_list_0 do -- 2377
			local child = _list_0[_index_0] -- 2377
			if not (child.title == "Dora") then -- 2378
				goto _continue_0 -- 2378
			end -- 2378
			local title = zh and "zh-Hans" or "en" -- 2379
			do -- 2380
				local _accum_0 = { } -- 2380
				local _len_0 = 1 -- 2380
				local _list_1 = child.children -- 2380
				for _index_1 = 1, #_list_1 do -- 2380
					local c = _list_1[_index_1] -- 2380
					if c.title ~= title then -- 2380
						_accum_0[_len_0] = c -- 2380
						_len_0 = _len_0 + 1 -- 2380
					end -- 2380
				end -- 2380
				child.children = _accum_0 -- 2380
			end -- 2380
			break -- 2381
			::_continue_0:: -- 2378
		end -- 2377
	else -- 2383
		local _accum_0 = { } -- 2383
		local _len_0 = 1 -- 2383
		local _list_0 = lib.children -- 2383
		for _index_0 = 1, #_list_0 do -- 2383
			local child = _list_0[_index_0] -- 2383
			if child.title ~= "Dora" then -- 2383
				_accum_0[_len_0] = child -- 2383
				_len_0 = _len_0 + 1 -- 2383
			end -- 2383
		end -- 2383
		lib.children = _accum_0 -- 2383
	end -- 2376
	local builtinChildren = { -- 2384
		readme, -- 2384
		apiDoc, -- 2384
		tools, -- 2384
		font, -- 2384
		lib -- 2384
	} -- 2384
	if engineDev then -- 2385
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2386
		do -- 2387
			local _obj_0 = dev.children -- 2387
			_obj_0[#_obj_0 + 1] = { -- 2388
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2388
				dir = false, -- 2389
				builtin = true, -- 2390
				title = "init.yue" -- 2391
			} -- 2387
		end -- 2387
		builtinChildren[#builtinChildren + 1] = dev -- 2393
	end -- 2385
	return { -- 2395
		key = Content.writablePath, -- 2395
		dir = true, -- 2396
		root = true, -- 2397
		title = "Assets", -- 2398
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2399
	} -- 2394
end) -- 2358
HttpServer:post("/entry/list", function(req) -- 2411
	local Entry = require("Script.Dev.Entry") -- 2412
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2413
	res.success = true -- 2414
	return res -- 2415
end) -- 2411
HttpServer:post("/run/status", function() -- 2417
	local Entry = require("Script.Dev.Entry") -- 2418
	return Entry.getCurrentEntryStatus() -- 2419
end) -- 2417
local _anon_func_8 = function(explicitEntry) -- 2442
	if explicitEntry ~= nil then -- 2442
		return explicitEntry.kind -- 2442
	end -- 2442
	return nil -- 2442
end -- 2442
local _anon_func_9 = function(doraEntry) -- 2469
	if doraEntry ~= nil then -- 2469
		return doraEntry.root -- 2469
	end -- 2469
	return nil -- 2469
end -- 2469
local _anon_func_10 = function(doraEntry) -- 2474
	if doraEntry ~= nil then -- 2474
		return doraEntry.kind -- 2474
	end -- 2474
	return nil -- 2474
end -- 2474
HttpServer:postSchedule("/run", function(req) -- 2421
	do -- 2422
		local _type_0 = type(req) -- 2422
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2422
		if _tab_0 then -- 2422
			local file -- 2422
			do -- 2422
				local _obj_0 = req.body -- 2422
				local _type_1 = type(_obj_0) -- 2422
				if "table" == _type_1 or "userdata" == _type_1 then -- 2422
					file = _obj_0.file -- 2422
				end -- 2422
			end -- 2422
			if file ~= nil then -- 2422
				if not (type(file) == "string" and file ~= "") then -- 2423
					return { -- 2423
						success = false -- 2423
					} -- 2423
				end -- 2423
				if not Content:isAbsolutePath(file) then -- 2424
					local devFile = Path(Content.writablePath, file) -- 2425
					if Content:exist(devFile) then -- 2426
						file = devFile -- 2426
					end -- 2426
				end -- 2424
				local asProj = req.body.asProj -- 2427
				local isDir = Content:exist(file) and Content:isdir(file) -- 2428
				if isDir and asProj == false then -- 2429
					local scriptFile -- 2431
					local _list_0 = { -- 2431
						"lua", -- 2431
						"yue", -- 2431
						"tl", -- 2431
						"xml" -- 2431
					} -- 2431
					for _index_0 = 1, #_list_0 do -- 2431
						local ext = _list_0[_index_0] -- 2431
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2432
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2433
							scriptFile = candidate -- 2433
							break -- 2433
						end -- 2433
					end -- 2431
					if scriptFile then -- 2434
						file = scriptFile -- 2435
						isDir = false -- 2436
					else -- 2438
						return { -- 2438
							success = false -- 2438
						} -- 2438
					end -- 2434
				end -- 2429
				local Entry = require("Script.Dev.Entry") -- 2439
				local workDir -- 2440
				local explicitEntry -- 2441
				if not isDir then -- 2441
					explicitEntry = Director:findProjectEntry(file, false) -- 2441
				end -- 2441
				local doraEntry -- 2442
				if _anon_func_8(explicitEntry) == "dora" then -- 2442
					doraEntry = explicitEntry -- 2442
				end -- 2442
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2443
				if explicitGame and Path:getExt(file) == "lua" then -- 2444
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2446
					explicitGame = project and project.file == explicitEntry.file -- 2447
				end -- 2444
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2448
					local projectRoot = req.body.projectRoot -- 2449
					if isDir then -- 2450
						workDir = file -- 2451
					elseif explicitGame and asProj ~= true then -- 2452
						workDir = explicitEntry.root -- 2453
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2454
						workDir = projectRoot -- 2455
					else -- 2457
						workDir = getProjectDirFromFile(file) -- 2457
					end -- 2450
					local project -- 2459
					if explicitGame and asProj ~= true then -- 2459
						project = explicitEntry -- 2459
					else -- 2459
						project = Director:findProjectEntry(workDir or file) -- 2459
					end -- 2459
					if not project then -- 2460
						return { -- 2460
							success = false, -- 2460
							code = "NO_PROJECT_ENTRY", -- 2460
							err = "No supported project entry was found." -- 2460
						} -- 2460
					end -- 2460
					Entry.allClear() -- 2461
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2462
					local success, err = Entry.enterEntryAsync({ -- 2463
						entryName = "Project", -- 2463
						fileName = project.file, -- 2463
						workDir = project.root, -- 2463
						projectRoot = project.root, -- 2463
						projectKind = project.kind, -- 2463
						runKind = "project" -- 2463
					}) -- 2463
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2464
						local RunTransition = require("Script.Dev.RunTransition") -- 2465
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2466
					end -- 2464
					return { -- 2467
						success = success, -- 2467
						target = Path:getName(project.root), -- 2467
						err = err -- 2467
					} -- 2467
				else -- 2469
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2469
				end -- 2448
				Entry.allClear() -- 2470
				if doraEntry then -- 2471
					file = doraEntry.file -- 2471
				else -- 2471
					file = Path:replaceExt(file, "") -- 2471
				end -- 2471
				local entry = { -- 2473
					entryName = Path:getName(file), -- 2473
					fileName = file, -- 2474
					projectKind = _anon_func_10(doraEntry), -- 2474
					runKind = "file" -- 2475
				} -- 2472
				if workDir then -- 2476
					entry.workDir = workDir -- 2477
					entry.projectRoot = workDir -- 2478
				end -- 2476
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2479
				local success, err = Entry.enterEntryAsync(entry) -- 2480
				if success and not err and req.body.waitForFrame == true then -- 2481
					local RunTransition = require("Script.Dev.RunTransition") -- 2482
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2483
				end -- 2481
				return { -- 2484
					success = success, -- 2484
					err = err -- 2484
				} -- 2484
			end -- 2422
		end -- 2422
	end -- 2422
	return { -- 2421
		success = false -- 2421
	} -- 2421
end) -- 2421
local _anon_func_11 = function(result) -- 2590
	if result.success then -- 2590
		return nil -- 2590
	else -- 2590
		return result.code or "PREVIEW_FAILED" -- 2590
	end -- 2590
end -- 2590
do -- 2486
	local previewRequests = { } -- 2487
	local previewEarlyCancels = { } -- 2488
	local validPreviewToken -- 2490
	validPreviewToken = function(token) -- 2490
		return type(token) == "string" and #token <= 64 and token:match("^[%w_-]+$") ~= nil -- 2490
	end -- 2490
	local prunePreviewCancels -- 2492
	prunePreviewCancels = function() -- 2492
		local count = 0 -- 2493
		for token, cancel in pairs(previewEarlyCancels) do -- 2494
			if cancel.expires <= App.runningTime then -- 2495
				previewEarlyCancels[token] = nil -- 2496
			else -- 2498
				count = count + 1 -- 2498
			end -- 2495
		end -- 2494
		return count -- 2499
	end -- 2492
	HttpServer:post("/agent/preview/cancel", function(req) -- 2501
		if not req.localAccess then -- 2502
			return { -- 2502
				success = false, -- 2502
				code = "LOCAL_ACCESS_REQUIRED" -- 2502
			} -- 2502
		end -- 2502
		if type(req.body) == "table" then -- 2503
			local projectRoot, inputToken -- 2504
			do -- 2504
				local _obj_0 = req.body -- 2504
				projectRoot, inputToken = _obj_0.projectRoot, _obj_0.inputToken -- 2504
			end -- 2504
			if not (validPreviewToken(inputToken) and type(projectRoot) == "string") then -- 2505
				return { -- 2505
					success = false, -- 2505
					code = "INVALID_PREVIEW_INPUT" -- 2505
				} -- 2505
			end -- 2505
			projectRoot = Path:resolveWithin(projectRoot, projectRoot) -- 2506
			if projectRoot == "" then -- 2507
				return { -- 2507
					success = false, -- 2507
					code = "INVALID_PROJECT" -- 2507
				} -- 2507
			end -- 2507
			do -- 2508
				local active = previewRequests[inputToken] -- 2508
				if active then -- 2508
					if active.projectRoot ~= projectRoot then -- 2509
						return { -- 2509
							success = false, -- 2509
							code = "INVALID_PROJECT" -- 2509
						} -- 2509
					end -- 2509
					active.cancelled = true -- 2510
				elseif prunePreviewCancels() < 32 then -- 2511
					previewEarlyCancels[inputToken] = { -- 2513
						projectRoot = projectRoot, -- 2513
						expires = App.runningTime + 10 -- 2513
					} -- 2513
				end -- 2508
			end -- 2508
			return { -- 2514
				success = true -- 2514
			} -- 2514
		end -- 2503
		return { -- 2501
			success = false, -- 2501
			code = "INVALID_PREVIEW_INPUT" -- 2501
		} -- 2501
	end) -- 2501
	HttpServer:postSchedule("/agent/preview", function(req) -- 2516
		local releaseAgent = AgentHost.acquire() -- 2517
		local _ <close> = setmetatable({ }, { -- 2518
			__close = function() -- 2518
				return releaseAgent() -- 2518
			end -- 2518
		}) -- 2518
		do -- 2519
			local _type_0 = type(req) -- 2519
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2519
			if _tab_0 then -- 2519
				local projectRoot -- 2519
				do -- 2519
					local _obj_0 = req.body -- 2519
					local _type_1 = type(_obj_0) -- 2519
					if "table" == _type_1 or "userdata" == _type_1 then -- 2519
						projectRoot = _obj_0.projectRoot -- 2519
					end -- 2519
				end -- 2519
				if projectRoot ~= nil then -- 2519
					if not getProjectSourceRoot(projectRoot) then -- 2520
						return { -- 2520
							success = false, -- 2520
							code = "INVALID_PROJECT", -- 2520
							message = "projectRoot must be an existing absolute directory" -- 2520
						} -- 2520
					end -- 2520
					local entryFile = req.body.entry or "init.lua" -- 2521
					if not (type(entryFile) == "string" and entryFile ~= "") then -- 2522
						return { -- 2522
							success = false, -- 2522
							code = "INVALID_ENTRY", -- 2522
							message = "entry must be a non-empty project-relative path" -- 2522
						} -- 2522
					end -- 2522
					local captureAtSeconds = req.body.captureAtSeconds or { -- 2523
						0.5 -- 2523
					} -- 2523
					local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2524
					if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2525
						return { -- 2525
							success = false, -- 2525
							code = "INVALID_QUEUE_TIMEOUT", -- 2525
							message = "queueTimeoutSeconds must be between 1 and 300" -- 2525
						} -- 2525
					end -- 2525
					local inputToken, inputScript, request = nil, nil, nil -- 2526
					if req.body.inputScript ~= nil then -- 2527
						if not req.localAccess then -- 2528
							return { -- 2528
								success = false, -- 2528
								code = "LOCAL_ACCESS_REQUIRED" -- 2528
							} -- 2528
						end -- 2528
						local scriptPath = req.body.inputScript -- 2529
						if not (type(scriptPath) == "string" and scriptPath ~= "" and not Content:isAbsolutePath(scriptPath) and not scriptPath:match("^%a:")) then -- 2530
							return { -- 2531
								success = false, -- 2531
								code = "INVALID_PREVIEW_INPUT", -- 2531
								message = "inputScript must be project-relative" -- 2531
							} -- 2531
						end -- 2530
						local canonicalRoot = Path:resolveWithin(projectRoot, projectRoot) -- 2532
						scriptPath = Path:resolveWithin(Path(projectRoot, scriptPath), canonicalRoot) -- 2533
						local size -- 2534
						if scriptPath ~= "" and not Content:isdir(scriptPath) then -- 2534
							size = Content:getAttr(scriptPath) -- 2534
						end -- 2534
						if not (size and size > 0 and size <= 16384) then -- 2535
							return { -- 2536
								success = false, -- 2536
								code = "INVALID_PREVIEW_INPUT", -- 2536
								message = "inputScript must be a project file of at most 16 KiB" -- 2536
							} -- 2536
						end -- 2535
						inputScript = Content:load(scriptPath) -- 2537
						if not (inputScript and #inputScript <= 16384) then -- 2538
							return { -- 2539
								success = false, -- 2539
								code = "INVALID_PREVIEW_INPUT", -- 2539
								message = "could not read inputScript within the size limit" -- 2539
							} -- 2539
						end -- 2538
						inputToken = req.body.inputToken -- 2540
						if not (validPreviewToken(inputToken) and not previewRequests[inputToken]) then -- 2541
							return { -- 2542
								success = false, -- 2542
								code = "INVALID_PREVIEW_INPUT", -- 2542
								message = "a unique inputToken is required for tap replay" -- 2542
							} -- 2542
						end -- 2541
						prunePreviewCancels() -- 2543
						do -- 2544
							local early = previewEarlyCancels[inputToken] -- 2544
							if early then -- 2544
								if early.projectRoot == canonicalRoot then -- 2545
									previewEarlyCancels[inputToken] = nil -- 2546
									return { -- 2547
										success = false, -- 2547
										code = "PREVIEW_CANCELLED", -- 2547
										message = "preview cancelled" -- 2547
									} -- 2547
								end -- 2545
							end -- 2544
						end -- 2544
						request = { -- 2548
							projectRoot = canonicalRoot, -- 2548
							cancelled = false -- 2548
						} -- 2548
						previewRequests[inputToken] = request -- 2549
					end -- 2527
					local _ <close> = setmetatable({ }, { -- 2550
						__close = function() -- 2550
							if request then -- 2551
								previewRequests[inputToken] = nil -- 2551
							end -- 2551
						end -- 2550
					}) -- 2550
					local isCancelled -- 2552
					isCancelled = function() -- 2552
						return request ~= nil and request.cancelled -- 2552
					end -- 2552
					local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2553
					local AgentOperation = require("Agent.Tool.Operation") -- 2554
					local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2555
					local requestId = AgentOperation.createOperationId() -- 2556
					local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2557
					if not enqueued.success then -- 2558
						return { -- 2558
							success = false, -- 2558
							code = "ENTRY_QUEUE_REJECTED", -- 2558
							message = enqueued.message -- 2558
						} -- 2558
					end -- 2558
					local _ <close> = setmetatable({ }, { -- 2559
						__close = function() -- 2559
							return agentEntryRunQueue:cancel(requestId) -- 2559
						end -- 2559
					}) -- 2559
					local queuedAt = App.runningTime -- 2560
					while not agentEntryRunQueue:tryAcquire(requestId) do -- 2561
						if isCancelled() then -- 2562
							return { -- 2562
								success = false, -- 2562
								code = "PREVIEW_CANCELLED", -- 2562
								message = "preview cancelled", -- 2562
								requestId = requestId -- 2562
							} -- 2562
						end -- 2562
						if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2563
							local state = agentEntryRunQueue:get(requestId) -- 2564
							agentEntryRunQueue:cancel(requestId) -- 2565
							return { -- 2567
								success = false, -- 2567
								code = "ENTRY_QUEUE_TIMEOUT", -- 2568
								message = "timed out waiting for the Dora entry runtime", -- 2569
								requestId = requestId, -- 2570
								queuePosition = state.position -- 2571
							} -- 2566
						end -- 2563
						sleep() -- 2572
					end -- 2561
					local queueWaitSeconds = App.runningTime - queuedAt -- 2573
					local _ <close> = setmetatable({ }, { -- 2574
						__close = function() -- 2574
							return agentEntryRunQueue:release(requestId) -- 2574
						end -- 2574
					}) -- 2574
					local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2575
					local Entry = require("Script.Dev.Entry") -- 2576
					local previewCleanup = nil -- 2577
					local _ <close> = setmetatable({ }, { -- 2578
						__close = function() -- 2578
							if previewCleanup then -- 2578
								return previewCleanup() -- 2578
							end -- 2578
						end -- 2578
					}) -- 2578
					local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2580
						workDir = projectRoot, -- 2580
						operationId = requestId, -- 2581
						inputScript = inputScript, -- 2582
						isCancelled = isCancelled, -- 2583
						registerCleanup = function(cleanup) -- 2584
							previewCleanup = cleanup -- 2584
						end, -- 2584
						print = function() end -- 2585
					}, Entry) -- 2579
					local result = preview({ -- 2587
						entry = entryFile, -- 2587
						captureAtSeconds = captureAtSeconds -- 2587
					}) -- 2587
					return { -- 2589
						success = result.success, -- 2589
						code = _anon_func_11(result), -- 2590
						message = result.message, -- 2591
						requestId = requestId, -- 2592
						queueWaitSeconds = queueWaitSeconds, -- 2593
						interruptedUserRun = result.interruptedUserRun, -- 2594
						files = result.files, -- 2595
						frames = result.frames, -- 2596
						events = result.events -- 2597
					} -- 2588
				end -- 2519
			end -- 2519
		end -- 2519
		return { -- 2516
			success = false, -- 2516
			message = "invalid call" -- 2516
		} -- 2516
	end) -- 2516
end -- 2486
HttpServer:postSchedule("/agent/command", function(req) -- 2599
	local releaseAgent = AgentHost.acquire() -- 2600
	local _ <close> = setmetatable({ }, { -- 2601
		__close = function() -- 2601
			return releaseAgent() -- 2601
		end -- 2601
	}) -- 2601
	do -- 2602
		local _type_0 = type(req) -- 2602
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2602
		if _tab_0 then -- 2602
			local body = req.body -- 2602
			if body ~= nil then -- 2602
				local projectRoot = body.projectRoot -- 2603
				if not getProjectSourceRoot(projectRoot) then -- 2604
					return { -- 2604
						success = false, -- 2604
						code = "INVALID_PROJECT", -- 2604
						message = "projectRoot must be an existing absolute directory" -- 2604
					} -- 2604
				end -- 2604
				local AgentValidation = require("Agent.Tool.Validation") -- 2605
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2606
				if not validated.success then -- 2607
					return { -- 2607
						success = false, -- 2607
						code = "INVALID_COMMAND", -- 2607
						message = validated.message -- 2607
					} -- 2607
				end -- 2607
				local input = validated.value -- 2608
				local AgentCommand = require("Agent.Tool.Command") -- 2609
				local result = nil -- 2610
				local failure = nil -- 2611
				local promise = AgentCommand.executeCommand({ -- 2613
					workDir = projectRoot, -- 2613
					mode = input.mode, -- 2614
					code = input.code, -- 2615
					command = input.command, -- 2616
					cwd = input.cwd, -- 2617
					timeoutSeconds = input.timeoutSeconds -- 2618
				}) -- 2612
				promise:addCallbacks((function(_, value) -- 2619
					result = value -- 2619
				end), (function(_, err) -- 2619
					failure = tostring(err) -- 2619
				end)) -- 2619
				wait(function() -- 2620
					return result ~= nil or failure ~= nil -- 2620
				end) -- 2620
				if failure then -- 2621
					return { -- 2621
						success = false, -- 2621
						code = "COMMAND_BRIDGE_FAILED", -- 2621
						message = failure -- 2621
					} -- 2621
				end -- 2621
				if not result.success then -- 2622
					result.code = "COMMAND_FAILED" -- 2623
				end -- 2622
				return result -- 2624
			end -- 2602
		end -- 2602
	end -- 2602
	return { -- 2599
		success = false, -- 2599
		code = "INVALID_COMMAND", -- 2599
		message = "invalid call" -- 2599
	} -- 2599
end) -- 2599
HttpServer:postSchedule("/stop", function() -- 2626
	local Entry = require("Script.Dev.Entry") -- 2627
	return { -- 2628
		success = Entry.stop() -- 2628
	} -- 2628
end) -- 2626
local minifyAsync -- 2630
minifyAsync = function(sourcePath, minifyPath) -- 2630
	if not Content:exist(sourcePath) then -- 2631
		return -- 2631
	end -- 2631
	local Entry = require("Script.Dev.Entry") -- 2632
	local errors = { } -- 2633
	local files = Entry.getAllFiles(sourcePath, { -- 2634
		"lua" -- 2634
	}, true) -- 2634
	do -- 2635
		local _accum_0 = { } -- 2635
		local _len_0 = 1 -- 2635
		for _index_0 = 1, #files do -- 2635
			local file = files[_index_0] -- 2635
			if file:sub(1, 1) ~= '.' then -- 2635
				_accum_0[_len_0] = file -- 2635
				_len_0 = _len_0 + 1 -- 2635
			end -- 2635
		end -- 2635
		files = _accum_0 -- 2635
	end -- 2635
	local paths -- 2636
	do -- 2636
		local _tbl_0 = { } -- 2636
		for _index_0 = 1, #files do -- 2636
			local file = files[_index_0] -- 2636
			_tbl_0[Path:getPath(file)] = true -- 2636
		end -- 2636
		paths = _tbl_0 -- 2636
	end -- 2636
	for path in pairs(paths) do -- 2637
		Content:mkdir(Path(minifyPath, path)) -- 2637
	end -- 2637
	local _ <close> = setmetatable({ }, { -- 2638
		__close = function() -- 2638
			package.loaded["luaminify.FormatMini"] = nil -- 2639
			package.loaded["luaminify.ParseLua"] = nil -- 2640
			package.loaded["luaminify.Scope"] = nil -- 2641
			package.loaded["luaminify.Util"] = nil -- 2642
		end -- 2638
	}) -- 2638
	local FormatMini -- 2643
	do -- 2643
		local _obj_0 = require("luaminify") -- 2643
		FormatMini = _obj_0.FormatMini -- 2643
	end -- 2643
	local fileCount = #files -- 2644
	local count = 0 -- 2645
	for _index_0 = 1, #files do -- 2646
		local file = files[_index_0] -- 2646
		thread(function() -- 2647
			local _ <close> = setmetatable({ }, { -- 2648
				__close = function() -- 2648
					count = count + 1 -- 2648
				end -- 2648
			}) -- 2648
			local input = Path(sourcePath, file) -- 2649
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2650
			if Content:exist(input) then -- 2651
				local sourceCodes = Content:loadAsync(input) -- 2652
				local res, err = FormatMini(sourceCodes) -- 2653
				if res then -- 2654
					Content:saveAsync(output, res) -- 2655
					return print("Minify " .. tostring(file)) -- 2656
				else -- 2658
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2658
				end -- 2654
			else -- 2660
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2660
			end -- 2651
		end) -- 2647
		sleep() -- 2661
	end -- 2646
	wait(function() -- 2662
		return count == fileCount -- 2662
	end) -- 2662
	if #errors > 0 then -- 2663
		print(table.concat(errors, '\n')) -- 2664
	end -- 2663
	print("Obfuscation done.") -- 2665
	return files -- 2666
end -- 2630
local zipping = false -- 2668
HttpServer:postSchedule("/zip", function(req) -- 2669
	do -- 2670
		local _type_0 = type(req) -- 2670
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2670
		if _tab_0 then -- 2670
			local path -- 2670
			do -- 2670
				local _obj_0 = req.body -- 2670
				local _type_1 = type(_obj_0) -- 2670
				if "table" == _type_1 or "userdata" == _type_1 then -- 2670
					path = _obj_0.path -- 2670
				end -- 2670
			end -- 2670
			local zipFile -- 2670
			do -- 2670
				local _obj_0 = req.body -- 2670
				local _type_1 = type(_obj_0) -- 2670
				if "table" == _type_1 or "userdata" == _type_1 then -- 2670
					zipFile = _obj_0.zipFile -- 2670
				end -- 2670
			end -- 2670
			local obfuscated -- 2670
			do -- 2670
				local _obj_0 = req.body -- 2670
				local _type_1 = type(_obj_0) -- 2670
				if "table" == _type_1 or "userdata" == _type_1 then -- 2670
					obfuscated = _obj_0.obfuscated -- 2670
				end -- 2670
			end -- 2670
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2670
				if zipping then -- 2671
					goto failed -- 2671
				end -- 2671
				zipping = true -- 2672
				local _ <close> = setmetatable({ }, { -- 2673
					__close = function() -- 2673
						zipping = false -- 2673
					end -- 2673
				}) -- 2673
				if not Content:exist(path) then -- 2674
					goto failed -- 2674
				end -- 2674
				Content:mkdir(Path:getPath(zipFile)) -- 2675
				if obfuscated then -- 2676
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2677
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2678
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2679
					Content:remove(scriptPath) -- 2680
					Content:remove(obfuscatedPath) -- 2681
					Content:remove(tempPath) -- 2682
					Content:mkdir(scriptPath) -- 2683
					Content:mkdir(obfuscatedPath) -- 2684
					Content:mkdir(tempPath) -- 2685
					if not Content:copyAsync(path, tempPath) then -- 2686
						goto failed -- 2686
					end -- 2686
					local Entry = require("Script.Dev.Entry") -- 2687
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2688
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2689
						"tl", -- 2689
						"yue", -- 2689
						"lua", -- 2689
						"ts", -- 2689
						"tsx", -- 2689
						"vs", -- 2689
						"bl", -- 2689
						"xml", -- 2689
						"wa", -- 2689
						"mod" -- 2689
					}, true) -- 2689
					for _index_0 = 1, #scriptFiles do -- 2690
						local file = scriptFiles[_index_0] -- 2690
						Content:remove(Path(tempPath, file)) -- 2691
					end -- 2690
					for _index_0 = 1, #luaFiles do -- 2692
						local file = luaFiles[_index_0] -- 2692
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2693
					end -- 2692
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2694
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2695
					end) then -- 2694
						goto failed -- 2694
					end -- 2694
					return { -- 2696
						success = true -- 2696
					} -- 2696
				else -- 2698
					return { -- 2698
						success = Content:zipAsync(path, zipFile, function(file) -- 2698
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2699
						end) -- 2698
					} -- 2698
				end -- 2676
			end -- 2670
		end -- 2670
	end -- 2670
	::failed:: -- 2700
	return { -- 2669
		success = false -- 2669
	} -- 2669
end) -- 2669
HttpServer:postSchedule("/unzip", function(req) -- 2702
	do -- 2703
		local _type_0 = type(req) -- 2703
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2703
		if _tab_0 then -- 2703
			local zipFile -- 2703
			do -- 2703
				local _obj_0 = req.body -- 2703
				local _type_1 = type(_obj_0) -- 2703
				if "table" == _type_1 or "userdata" == _type_1 then -- 2703
					zipFile = _obj_0.zipFile -- 2703
				end -- 2703
			end -- 2703
			local path -- 2703
			do -- 2703
				local _obj_0 = req.body -- 2703
				local _type_1 = type(_obj_0) -- 2703
				if "table" == _type_1 or "userdata" == _type_1 then -- 2703
					path = _obj_0.path -- 2703
				end -- 2703
			end -- 2703
			if zipFile ~= nil and path ~= nil then -- 2703
				return { -- 2704
					success = Content:unzipAsync(zipFile, path, function(file) -- 2704
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2705
					end) -- 2704
				} -- 2704
			end -- 2703
		end -- 2703
	end -- 2703
	return { -- 2702
		success = false -- 2702
	} -- 2702
end) -- 2702
HttpServer:post("/editing-info", function(req) -- 2707
	local Entry = require("Script.Dev.Entry") -- 2708
	local config = Entry.getConfig() -- 2709
	local _type_0 = type(req) -- 2710
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2710
	local _match_0 = false -- 2710
	if _tab_0 then -- 2710
		local editingInfo -- 2710
		do -- 2710
			local _obj_0 = req.body -- 2710
			local _type_1 = type(_obj_0) -- 2710
			if "table" == _type_1 or "userdata" == _type_1 then -- 2710
				editingInfo = _obj_0.editingInfo -- 2710
			end -- 2710
		end -- 2710
		if editingInfo ~= nil then -- 2710
			_match_0 = true -- 2710
			config.editingInfo = editingInfo -- 2711
			return { -- 2712
				success = true -- 2712
			} -- 2712
		end -- 2710
	end -- 2710
	if not _match_0 then -- 2710
		if not (config.editingInfo ~= nil) then -- 2714
			local folder -- 2715
			if App.locale:match('^zh') then -- 2715
				folder = 'zh-Hans' -- 2715
			else -- 2715
				folder = 'en' -- 2715
			end -- 2715
			config.editingInfo = json.encode({ -- 2717
				index = 0, -- 2717
				files = { -- 2719
					{ -- 2720
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2720
						title = "welcome.md" -- 2721
					} -- 2719
				} -- 2718
			}) -- 2716
		end -- 2714
		return { -- 2725
			success = true, -- 2725
			editingInfo = config.editingInfo -- 2725
		} -- 2725
	end -- 2710
end) -- 2707
HttpServer:post("/command", function(req) -- 2727
	do -- 2728
		local _type_0 = type(req) -- 2728
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2728
		if _tab_0 then -- 2728
			local code -- 2728
			do -- 2728
				local _obj_0 = req.body -- 2728
				local _type_1 = type(_obj_0) -- 2728
				if "table" == _type_1 or "userdata" == _type_1 then -- 2728
					code = _obj_0.code -- 2728
				end -- 2728
			end -- 2728
			local log -- 2728
			do -- 2728
				local _obj_0 = req.body -- 2728
				local _type_1 = type(_obj_0) -- 2728
				if "table" == _type_1 or "userdata" == _type_1 then -- 2728
					log = _obj_0.log -- 2728
				end -- 2728
			end -- 2728
			if code ~= nil and log ~= nil then -- 2728
				emit("AppCommand", code, log) -- 2729
				return { -- 2730
					success = true -- 2730
				} -- 2730
			end -- 2728
		end -- 2728
	end -- 2728
	return { -- 2727
		success = false -- 2727
	} -- 2727
end) -- 2727
HttpServer:post("/log/save", function() -- 2732
	local folder = ".download" -- 2733
	local fullLogFile = "dora_full_logs.txt" -- 2734
	local fullFolder = Path(Content.writablePath, folder) -- 2735
	Content:mkdir(fullFolder) -- 2736
	local logPath = Path(fullFolder, fullLogFile) -- 2737
	if App:saveLog(logPath) then -- 2738
		return { -- 2739
			success = true, -- 2739
			path = Path(folder, fullLogFile) -- 2739
		} -- 2739
	end -- 2738
	return { -- 2732
		success = false -- 2732
	} -- 2732
end) -- 2732
local tailLines -- 2741
tailLines = function(text, count) -- 2741
	local lines = { } -- 2742
	text = text:gsub("\r\n", "\n") -- 2743
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2744
		lines[#lines + 1] = line -- 2745
	end -- 2744
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2746
		table.remove(lines) -- 2747
	end -- 2746
	local start = math.max(1, #lines - count + 1) -- 2748
	local out = { } -- 2749
	for i = start, #lines do -- 2750
		out[#out + 1] = lines[i] -- 2751
	end -- 2750
	return table.concat(out, "\n") -- 2752
end -- 2741
HttpServer:post("/log", function(req) -- 2754
	local count = 100 -- 2755
	if req and req.body and req.body.count ~= nil then -- 2756
		count = req.body.count -- 2757
	end -- 2756
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2758
		return { -- 2759
			success = false, -- 2759
			message = "count must be a positive integer" -- 2759
		} -- 2759
	end -- 2758
	local folder = ".download" -- 2760
	local fullLogFile = "dora_full_logs.txt" -- 2761
	local fullFolder = Path(Content.writablePath, folder) -- 2762
	Content:mkdir(fullFolder) -- 2763
	local logPath = Path(fullFolder, fullLogFile) -- 2764
	if App:saveLog(logPath) then -- 2765
		local text = Content:load(logPath) -- 2766
		if text then -- 2767
			return { -- 2768
				success = true, -- 2768
				log = tailLines(text, count) -- 2768
			} -- 2768
		else -- 2770
			return { -- 2770
				success = false, -- 2770
				message = "failed to read log" -- 2770
			} -- 2770
		end -- 2767
	else -- 2772
		return { -- 2772
			success = false, -- 2772
			message = "failed to save log" -- 2772
		} -- 2772
	end -- 2765
	return { -- 2754
		success = false -- 2754
	} -- 2754
end) -- 2754
HttpServer:post("/yarn/check", function(req) -- 2774
	local yarncompile = require("yarncompile") -- 2775
	do -- 2776
		local _type_0 = type(req) -- 2776
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2776
		if _tab_0 then -- 2776
			local code -- 2776
			do -- 2776
				local _obj_0 = req.body -- 2776
				local _type_1 = type(_obj_0) -- 2776
				if "table" == _type_1 or "userdata" == _type_1 then -- 2776
					code = _obj_0.code -- 2776
				end -- 2776
			end -- 2776
			if code ~= nil then -- 2776
				local jsonObject = json.decode(code) -- 2777
				if jsonObject then -- 2777
					local errors = { } -- 2778
					local _list_0 = jsonObject.nodes -- 2779
					for _index_0 = 1, #_list_0 do -- 2779
						local node = _list_0[_index_0] -- 2779
						local title, body = node.title, node.body -- 2780
						local luaCode, err = yarncompile(body) -- 2781
						if not luaCode then -- 2781
							errors[#errors + 1] = title .. ":" .. err -- 2782
						end -- 2781
					end -- 2779
					return { -- 2783
						success = true, -- 2783
						syntaxError = table.concat(errors, "\n\n") -- 2783
					} -- 2783
				end -- 2777
			end -- 2776
		end -- 2776
	end -- 2776
	return { -- 2774
		success = false -- 2774
	} -- 2774
end) -- 2774
HttpServer:post("/yarn/check-file", function(req) -- 2785
	local yarncompile = require("yarncompile") -- 2786
	do -- 2787
		local _type_0 = type(req) -- 2787
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2787
		if _tab_0 then -- 2787
			local code -- 2787
			do -- 2787
				local _obj_0 = req.body -- 2787
				local _type_1 = type(_obj_0) -- 2787
				if "table" == _type_1 or "userdata" == _type_1 then -- 2787
					code = _obj_0.code -- 2787
				end -- 2787
			end -- 2787
			if code ~= nil then -- 2787
				local res, _, err = yarncompile(code, true) -- 2788
				if not res then -- 2788
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2789
					return { -- 2790
						success = false, -- 2790
						message = message, -- 2790
						line = line, -- 2790
						column = column, -- 2790
						node = node -- 2790
					} -- 2790
				end -- 2788
			end -- 2787
		end -- 2787
	end -- 2787
	return { -- 2785
		success = true -- 2785
	} -- 2785
end) -- 2785
getWaProjectDirFromFile = function(file) -- 2792
	local current -- 2793
	if Content:isdir(file) then -- 2793
		current = file -- 2793
	else -- 2793
		current = Path:getPath(file) -- 2793
	end -- 2793
	if current == "" then -- 2794
		return nil -- 2794
	end -- 2794
	repeat -- 2795
		local modPath = Path(current, "wa.mod") -- 2796
		if Content:exist(modPath) then -- 2797
			return current, modPath -- 2798
		end -- 2797
		local parent = Path:getPath(current) -- 2799
		if parent == "" or parent == current then -- 2800
			break -- 2800
		end -- 2800
		current = parent -- 2801
	until false -- 2795
	return nil -- 2803
end -- 2792
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2805
	do -- 2806
		local _type_0 = type(req) -- 2806
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2806
		if _tab_0 then -- 2806
			local path -- 2806
			do -- 2806
				local _obj_0 = req.body -- 2806
				local _type_1 = type(_obj_0) -- 2806
				if "table" == _type_1 or "userdata" == _type_1 then -- 2806
					path = _obj_0.path -- 2806
				end -- 2806
			end -- 2806
			if path ~= nil then -- 2806
				local projDir = getWaProjectDirFromFile(path) -- 2807
				if projDir then -- 2807
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2808
					if not Content:exist(sourceDoraPath) then -- 2809
						return { -- 2810
							success = false, -- 2810
							message = "missing dora template" -- 2810
						} -- 2810
					end -- 2809
					local targetVendorPath = Path(projDir, "vendor") -- 2811
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2812
					if not Content:exist(targetVendorPath) then -- 2813
						if not Content:mkdir(targetVendorPath) then -- 2814
							return { -- 2815
								success = false, -- 2815
								message = "failed to create vendor folder" -- 2815
							} -- 2815
						end -- 2814
					elseif not Content:isdir(targetVendorPath) then -- 2816
						return { -- 2817
							success = false, -- 2817
							message = "vendor path is not a folder" -- 2817
						} -- 2817
					end -- 2813
					if Content:exist(targetDoraPath) then -- 2818
						if not Content:remove(targetDoraPath) then -- 2819
							return { -- 2820
								success = false, -- 2820
								message = "failed to remove old dora" -- 2820
							} -- 2820
						end -- 2819
					end -- 2818
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2821
						return { -- 2822
							success = false, -- 2822
							message = "failed to copy dora" -- 2822
						} -- 2822
					end -- 2821
					return { -- 2823
						success = true -- 2823
					} -- 2823
				else -- 2825
					return { -- 2825
						success = false, -- 2825
						message = 'Wa file needs a project' -- 2825
					} -- 2825
				end -- 2807
			end -- 2806
		end -- 2806
	end -- 2806
	return { -- 2805
		success = false, -- 2805
		message = "invalid call" -- 2805
	} -- 2805
end) -- 2805
HttpServer:postSchedule("/wa/build", function(req) -- 2827
	do -- 2828
		local _type_0 = type(req) -- 2828
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2828
		if _tab_0 then -- 2828
			local path -- 2828
			do -- 2828
				local _obj_0 = req.body -- 2828
				local _type_1 = type(_obj_0) -- 2828
				if "table" == _type_1 or "userdata" == _type_1 then -- 2828
					path = _obj_0.path -- 2828
				end -- 2828
			end -- 2828
			if path ~= nil then -- 2828
				local projDir = getWaProjectDirFromFile(path) -- 2829
				if projDir then -- 2829
					local message = Wasm:buildWaAsync(projDir) -- 2830
					if message == "" then -- 2831
						return { -- 2832
							success = true -- 2832
						} -- 2832
					else -- 2834
						return { -- 2834
							success = false, -- 2834
							message = message -- 2834
						} -- 2834
					end -- 2831
				else -- 2836
					return { -- 2836
						success = false, -- 2836
						message = 'Wa file needs a project' -- 2836
					} -- 2836
				end -- 2829
			end -- 2828
		end -- 2828
	end -- 2828
	return { -- 2837
		success = false, -- 2837
		message = 'failed to build' -- 2837
	} -- 2837
end) -- 2827
HttpServer:postSchedule("/wa/format", function(req) -- 2839
	do -- 2840
		local _type_0 = type(req) -- 2840
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2840
		if _tab_0 then -- 2840
			local file -- 2840
			do -- 2840
				local _obj_0 = req.body -- 2840
				local _type_1 = type(_obj_0) -- 2840
				if "table" == _type_1 or "userdata" == _type_1 then -- 2840
					file = _obj_0.file -- 2840
				end -- 2840
			end -- 2840
			if file ~= nil then -- 2840
				local code = Wasm:formatWaAsync(file) -- 2841
				if code == "" then -- 2842
					return { -- 2843
						success = false -- 2843
					} -- 2843
				else -- 2845
					return { -- 2845
						success = true, -- 2845
						code = code -- 2845
					} -- 2845
				end -- 2842
			end -- 2840
		end -- 2840
	end -- 2840
	return { -- 2846
		success = false -- 2846
	} -- 2846
end) -- 2839
HttpServer:postSchedule("/wa/create", function(req) -- 2848
	do -- 2849
		local _type_0 = type(req) -- 2849
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2849
		if _tab_0 then -- 2849
			local path -- 2849
			do -- 2849
				local _obj_0 = req.body -- 2849
				local _type_1 = type(_obj_0) -- 2849
				if "table" == _type_1 or "userdata" == _type_1 then -- 2849
					path = _obj_0.path -- 2849
				end -- 2849
			end -- 2849
			if path ~= nil then -- 2849
				if not Content:exist(Path:getPath(path)) then -- 2850
					return { -- 2851
						success = false, -- 2851
						message = "target path not existed" -- 2851
					} -- 2851
				end -- 2850
				if Content:exist(path) then -- 2852
					return { -- 2853
						success = false, -- 2853
						message = "target project folder existed" -- 2853
					} -- 2853
				end -- 2852
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2854
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2855
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2856
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2857
					return { -- 2860
						success = false, -- 2860
						message = "missing template project" -- 2860
					} -- 2860
				end -- 2857
				if not Content:mkdir(path) then -- 2861
					return { -- 2862
						success = false, -- 2862
						message = "failed to create project folder" -- 2862
					} -- 2862
				end -- 2861
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2863
					Content:remove(path) -- 2864
					return { -- 2865
						success = false, -- 2865
						message = "failed to copy template" -- 2865
					} -- 2865
				end -- 2863
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2866
					Content:remove(path) -- 2867
					return { -- 2868
						success = false, -- 2868
						message = "failed to copy template" -- 2868
					} -- 2868
				end -- 2866
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2869
					Content:remove(path) -- 2870
					return { -- 2871
						success = false, -- 2871
						message = "failed to copy template" -- 2871
					} -- 2871
				end -- 2869
				return { -- 2872
					success = true -- 2872
				} -- 2872
			end -- 2849
		end -- 2849
	end -- 2849
	return { -- 2848
		success = false, -- 2848
		message = "invalid call" -- 2848
	} -- 2848
end) -- 2848
local tsSnapshots = { -- 2875
	readBatch = package.loaded["dora.read_compiler_files"], -- 2875
	trim = package.loaded["dora.trim_compiler_cache"], -- 2876
	editorId = 0, -- 2877
	cacheBytes = 16 * 1024 * 1024, -- 2878
	globs = { -- 2882
		"**.ts", -- 2882
		"**.tsx", -- 2883
		"**.lua", -- 2884
		"!**/.*/**", -- 2885
		"!**/node_modules/**", -- 2886
		"!**/CMakeFiles/**" -- 2887
	} -- 2881
} -- 2874
local compilerDeclarationRoot -- 2889
compilerDeclarationRoot = function() -- 2889
	local locale -- 2890
	if App.locale:match('^zh') then -- 2890
		locale = 'zh-Hans' -- 2890
	else -- 2890
		locale = 'en' -- 2890
	end -- 2890
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2891
end -- 2889
local compilerDefaultLib -- 2893
compilerDefaultLib = function() -- 2893
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2893
end -- 2893
tsSnapshots.collect = function(trim) -- 2895
	if trim == nil then -- 2895
		trim = false -- 2895
	end -- 2895
	if not App.idled then -- 2896
		return -- 2896
	end -- 2896
	local Entry = require("Script.Dev.Entry") -- 2897
	if Entry.getCurrentEntryStatus().running then -- 2898
		return -- 2898
	end -- 2898
	collectgarbage() -- 2899
	if trim and tsSnapshots.trim then -- 2900
		return tsSnapshots.trim() -- 2900
	end -- 2900
end -- 2895
tsSnapshots.pack = function(files, root, id, previous) -- 2904
	local base = tsSnapshots.previous -- 2905
	if not (base and previous == base.id and root == base.root) then -- 2906
		base = nil -- 2906
	end -- 2906
	local contents, contentIds, entries = { }, { }, { } -- 2907
	local total = 0 -- 2908
	for _index_0 = 1, #files do -- 2909
		local entry = files[_index_0] -- 2909
		local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2910
		total = total + (#file + #content) -- 2911
		if base and base.files[file] == content then -- 2912
			entries[#entries + 1] = { -- 2913
				file = file, -- 2913
				moduleName = moduleName, -- 2913
				sourcePath = sourcePath, -- 2913
				unchanged = true -- 2913
			} -- 2913
			goto _continue_0 -- 2914
		end -- 2912
		local first = contentIds[#content] -- 2917
		local index = first -- 2918
		if first and contents[first] ~= content then -- 2919
			index = contentIds[content] -- 2920
		end -- 2919
		if not index then -- 2921
			index = #contents + 1 -- 2922
			contents[index] = content -- 2923
			if first then -- 2924
				contentIds[content] = index -- 2925
			else -- 2927
				contentIds[#content] = index -- 2927
			end -- 2924
		end -- 2921
		entries[#entries + 1] = { -- 2928
			file = file, -- 2928
			moduleName = moduleName, -- 2928
			sourcePath = sourcePath, -- 2928
			index = index -- 2928
		} -- 2928
		::_continue_0:: -- 2910
	end -- 2909
	if HttpServer.wsConnectionCount > 0 then -- 2929
		local remaining = tsSnapshots.cacheBytes -- 2932
		if total > remaining then -- 2933
			if App.idled and not tsSnapshots.collecting then -- 2936
				tsSnapshots.collecting = true -- 2937
				Director.systemScheduler:schedule(once(function() -- 2938
					sleep() -- 2939
					tsSnapshots.collecting = false -- 2940
					return tsSnapshots.collect() -- 2941
				end)) -- 2938
			end -- 2936
			do -- 2942
				local _accum_0 = { } -- 2942
				local _len_0 = 1 -- 2942
				for _index_0 = 1, #files do -- 2942
					local entry = files[_index_0] -- 2942
					_accum_0[_len_0] = entry -- 2942
					_len_0 = _len_0 + 1 -- 2942
				end -- 2942
				files = _accum_0 -- 2942
			end -- 2942
			table.sort(files, function(a, b) -- 2943
				local sa, sb = #a.file + #a.content, #b.file + #b.content -- 2944
				if sa == sb then -- 2945
					return a.file < b.file -- 2945
				else -- 2945
					return sa < sb -- 2945
				end -- 2945
			end) -- 2943
		end -- 2933
		local byPath = { } -- 2946
		for _index_0 = 1, #files do -- 2947
			local _des_0 = files[_index_0] -- 2947
			local file, content = _des_0.file, _des_0.content -- 2947
			local cost = #file + #content -- 2948
			if cost > remaining then -- 2949
				break -- 2949
			end -- 2949
			byPath[file] = content -- 2950
			remaining = remaining - cost -- 2951
		end -- 2947
		tsSnapshots.previous = { -- 2952
			id = id, -- 2952
			root = root, -- 2952
			files = byPath -- 2952
		} -- 2952
	end -- 2929
	return { -- 2953
		contents = contents, -- 2953
		entries = entries, -- 2953
		baseId = base and base.id -- 2953
	} -- 2953
end -- 2904
local _anon_func_12 = function(file) -- 2997
	local _val_0 = Path:getExt(file) -- 2997
	return "ts" == _val_0 or "tsx" == _val_0 -- 2997
end -- 2997
local collectTSVirtualFiles -- 2955
collectTSVirtualFiles = function(sourceRoot, sourceFiles) -- 2955
	if sourceFiles == nil then -- 2955
		sourceFiles = nil -- 2955
	end -- 2955
	local files = { } -- 2956
	local seen = { } -- 2957
	local paths, loaded = { }, { } -- 2958
	local sliceStarted = App.runningTime -- 2961
	local yieldIfNeeded -- 2962
	yieldIfNeeded = function() -- 2962
		if App.runningTime - sliceStarted >= 0.004 then -- 2963
			sleep() -- 2964
			sliceStarted = App.runningTime -- 2965
		end -- 2963
	end -- 2962
	local addFile -- 2966
	addFile = function(file, moduleName, virtualFile) -- 2966
		if moduleName == nil then -- 2966
			moduleName = nil -- 2966
		end -- 2966
		if virtualFile == nil then -- 2966
			virtualFile = nil -- 2966
		end -- 2966
		local targetFile = virtualFile or file -- 2967
		do -- 2968
			local entry = seen[targetFile] -- 2968
			if entry then -- 2968
				if moduleName and moduleName ~= "" then -- 2969
					entry.moduleName = moduleName -- 2969
				end -- 2969
				return -- 2970
			end -- 2968
		end -- 2968
		yieldIfNeeded() -- 2971
		if loaded[file] == nil then -- 2974
			if sourceFiles and sourceFiles[file] then -- 2975
				loaded[file] = sourceFiles[file] -- 2976
			else -- 2978
				paths[#paths + 1] = file -- 2978
				loaded[file] = (tsSnapshots.previous and tsSnapshots.previous.files[targetFile]) or false -- 2979
			end -- 2975
		end -- 2974
		local entry = { -- 2980
			file = targetFile, -- 2980
			content = file -- 2980
		} -- 2980
		if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2981
			entry.sourcePath = file -- 2981
		end -- 2981
		if moduleName and moduleName ~= "" then -- 2982
			entry.moduleName = moduleName -- 2982
		end -- 2982
		seen[targetFile] = entry -- 2983
		files[#files + 1] = entry -- 2984
	end -- 2966
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2985
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2986
		local builtinPrefix -- 2988
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2988
			builtinPrefix = "Script/" -- 2989
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2990
			builtinPrefix = "" -- 2991
		else -- 2993
			builtinPrefix = nil -- 2993
		end -- 2988
		local _list_0 = Content:glob(sourceRoot, tsSnapshots.globs, nil, false) -- 2994
		for _index_0 = 1, #_list_0 do -- 2994
			local subFile = _list_0[_index_0] -- 2994
			local file = Path(sourceRoot, subFile) -- 2995
			local moduleName = nil -- 2996
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2997
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2998
				if relative then -- 2998
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2999
				end -- 2998
			end -- 2997
			addFile(file, moduleName) -- 3000
		end -- 2994
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 3001
		if Content:isdir(libraryRoot) then -- 3002
			local _list_1 = Content:glob(libraryRoot, tsSnapshots.globs, nil, false) -- 3003
			for _index_0 = 1, #_list_1 do -- 3003
				local subFile = _list_1[_index_0] -- 3003
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 3004
			end -- 3003
		end -- 3002
	end -- 2985
	local _list_0 = { -- 3005
		"Dev", -- 3005
		"Tools" -- 3005
	} -- 3005
	for _index_0 = 1, #_list_0 do -- 3005
		local namespace = _list_0[_index_0] -- 3005
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 3006
		if Content:isdir(builtinRoot) then -- 3007
			local _list_1 = Content:glob(builtinRoot, tsSnapshots.globs, nil, false) -- 3008
			for _index_1 = 1, #_list_1 do -- 3008
				local subFile = _list_1[_index_1] -- 3008
				local file = Path(builtinRoot, subFile) -- 3009
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 3010
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 3011
			end -- 3008
		end -- 3007
	end -- 3005
	local declarationRoot = compilerDeclarationRoot() -- 3012
	local _list_1 = Content:getFiles(declarationRoot) -- 3013
	for _index_0 = 1, #_list_1 do -- 3013
		local file = _list_1[_index_0] -- 3013
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 3014
			local fullPath = Path(declarationRoot, file) -- 3015
			local moduleName = Path:getName(Path:getName(file)) -- 3016
			addFile(fullPath, moduleName) -- 3017
		end -- 3014
	end -- 3013
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 3018
	local lualibBundleTarget -- 3019
	if sourceRoot then -- 3019
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 3019
	else -- 3019
		lualibBundleTarget = "lualib_bundle.lua" -- 3019
	end -- 3019
	addFile(lualibBundle, nil, lualibBundleTarget) -- 3020
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 3021
	local _list_2 = Content:getFiles(lualibRoot) -- 3022
	for _index_0 = 1, #_list_2 do -- 3022
		local file = _list_2[_index_0] -- 3022
		if Path:getExt(file) == "lua" then -- 3023
			local virtualFile -- 3024
			if sourceRoot then -- 3024
				virtualFile = Path(sourceRoot, "lualib", file) -- 3024
			else -- 3024
				virtualFile = Path("lualib", file) -- 3024
			end -- 3024
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 3025
		end -- 3023
	end -- 3022
	local first = 1 -- 3026
	while first <= #paths do -- 3027
		yieldIfNeeded() -- 3028
		local nextFile = tsSnapshots.readBatch and tsSnapshots.readBatch(paths, loaded, first) -- 3029
		if nextFile and nextFile > first then -- 3030
			first = nextFile -- 3031
		else -- 3033
			local file = paths[first] -- 3033
			loaded[file] = Content:load(file) or false -- 3034
			first = first + 1 -- 3035
		end -- 3030
	end -- 3027
	for _index_0 = 1, #files do -- 3036
		local entry = files[_index_0] -- 3036
		entry.content = loaded[entry.content] -- 3037
	end -- 3036
	local _accum_0 = { } -- 3038
	local _len_0 = 1 -- 3038
	for _index_0 = 1, #files do -- 3038
		local entry = files[_index_0] -- 3038
		if entry.content then -- 3038
			_accum_0[_len_0] = entry -- 3038
			_len_0 = _len_0 + 1 -- 3038
		end -- 3038
	end -- 3038
	return _accum_0 -- 3038
end -- 2955
local supportsCompilerWebView -- 3040
supportsCompilerWebView = function() -- 3040
	local _val_0 = App.platform -- 3040
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3040
end -- 3040
local projectCompilerScriptRoot -- 3041
projectCompilerScriptRoot = function(sourceRoot) -- 3041
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 3042
		return nil -- 3042
	end -- 3042
	return GetProjectScriptRoot(sourceRoot) -- 3043
end -- 3041
local _anon_func_13 = function(file) -- 3047
	local _val_0 = Path:getExt(file) -- 3047
	return "ts" == _val_0 or "tsx" == _val_0 -- 3047
end -- 3047
HttpServer:postSchedule("/ts/snapshot", function(req) -- 3045
	do -- 3046
		local _type_0 = type(req) -- 3046
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3046
		if _tab_0 then -- 3046
			local file -- 3046
			do -- 3046
				local _obj_0 = req.body -- 3046
				local _type_1 = type(_obj_0) -- 3046
				if "table" == _type_1 or "userdata" == _type_1 then -- 3046
					file = _obj_0.file -- 3046
				end -- 3046
			end -- 3046
			if file ~= nil then -- 3046
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 3047
					return invalidArguments -- 3047
				end -- 3047
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 3048
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 3049
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 3050
					return invalidArguments -- 3050
				end -- 3050
				local files = collectTSVirtualFiles(snapshotRoot) -- 3051
				local response = { -- 3053
					success = true, -- 3053
					projectRoot = snapshotRoot, -- 3054
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 3055
					assetPath = Content.assetPath, -- 3056
					defaultLibFileName = compilerDefaultLib() -- 3057
				} -- 3052
				if req.body.packed == true then -- 3058
					tsSnapshots.editorId = tsSnapshots.editorId + 1 -- 3059
					response.snapshotId = "editor-" .. tostring(tsSnapshots.editorId) -- 3060
					response.packedFiles = tsSnapshots.pack(files, snapshotRoot, response.snapshotId, req.body.previous) -- 3061
				else -- 3063
					response.files = files -- 3063
				end -- 3058
				return response -- 3064
			end -- 3046
		end -- 3046
	end -- 3046
	return invalidArguments -- 3045
end) -- 3045
local webIDECompilerReady = false -- 3066
local webIDEConnectionGeneration = 0 -- 3067
local tsProbeId = 0 -- 3068
local probeWebIDECompiler -- 3070
probeWebIDECompiler = function(isCancelled) -- 3070
	if HttpServer.wsConnectionCount == 0 then -- 3071
		return false -- 3071
	end -- 3071
	tsProbeId = tsProbeId + 1 -- 3072
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 3073
	local generation = webIDEConnectionGeneration -- 3074
	local done, ready = false, false -- 3075
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 3076
	local multiple = expectedResponses > 1 -- 3079
	local previous = tsSnapshots.previous and tsSnapshots.previous.id -- 3080
	local target = nil -- 3081
	local deadline = App.runningTime + 5 -- 3082
	local listener = Node() -- 3083
	listener:gslot("AppWS", function(event) -- 3084
		if event.type == "Receive" then -- 3085
			local res = json.decode(event.msg) -- 3086
			if res then -- 3086
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 3087
					responses = responses + 1 -- 3088
					if res.success == true and res.httpSnapshot == true then -- 3089
						ready = true -- 3090
						local client = res.compilerClient -- 3091
						if multiple and type(client) == "string" and #client > 0 and #client <= 128 then -- 3092
							local warm = previous and previous == res.snapshotId -- 3093
							if not target or warm then -- 3094
								target = client -- 3094
							end -- 3094
							if warm or not previous then -- 3095
								done = true -- 3095
							end -- 3095
						end -- 3092
						deadline = math.min(deadline, App.runningTime + 0.03) -- 3097
					end -- 3089
					done = done or (ready and not multiple) or responses >= expectedResponses -- 3098
				end -- 3087
			end -- 3086
		end -- 3085
	end) -- 3084
	emit("AppWS", "Send", json.encode({ -- 3099
		name = "TranspileTSProbe", -- 3099
		id = requestId, -- 3099
		selectClient = multiple or nil -- 3099
	})) -- 3099
	wait(function() -- 3100
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3100
	end) -- 3100
	listener:removeFromParent() -- 3101
	if generation ~= webIDEConnectionGeneration then -- 3102
		return false -- 3102
	end -- 3102
	ready = ready and HttpServer.wsConnectionCount > 0 -- 3103
	webIDECompilerReady = ready -- 3104
	return ready, target, multiple -- 3105
end -- 3070
local _anon_func_14 = function(_with_0, event) -- 3111
	local _val_0 = event.type -- 3111
	return "Open" == _val_0 or "Close" == _val_0 -- 3111
end -- 3111
do -- 3108
	local _with_0 = Node() -- 3108
	_with_0:addTo(Director.systemUI) -- 3109
	_with_0:gslot("AppWS", function(event) -- 3110
		if _anon_func_14(_with_0, event) then -- 3111
			webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 3112
			webIDECompilerReady = false -- 3113
			if HttpServer.wsConnectionCount > 0 then -- 3114
				return thread(function() -- 3115
					return probeWebIDECompiler() -- 3115
				end) -- 3115
			elseif tsSnapshots.previous then -- 3116
				tsSnapshots.previous = nil -- 3117
				return tsSnapshots.collect(true) -- 3118
			end -- 3114
		end -- 3111
	end) -- 3110
end -- 3108
local _anon_func_15 = function(res) -- 3175
	if res.success then -- 3175
		return "tool" -- 3175
	else -- 3175
		return res.failureKind -- 3175
	end -- 3175
end -- 3175
local transpileTSFileWithWebIDE -- 3120
do -- 3120
	local tsBuildRequestId = 0 -- 3121
	local webIDECompilerJobs = { } -- 3122
	local snapshotIds = setmetatable({ }, { -- 3123
		__mode = "k" -- 3123
	}) -- 3123
	HttpServer:post("/ts/compiler-job", function(req) -- 3125
		do -- 3126
			local _type_0 = type(req) -- 3126
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3126
			if _tab_0 then -- 3126
				local id -- 3126
				do -- 3126
					local _obj_0 = req.body -- 3126
					local _type_1 = type(_obj_0) -- 3126
					if "table" == _type_1 or "userdata" == _type_1 then -- 3126
						id = _obj_0.id -- 3126
					end -- 3126
				end -- 3126
				if id ~= nil then -- 3126
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 3127
					if job then -- 3127
						if not (req.body.packed == true) then -- 3128
							return job -- 3128
						end -- 3128
						local response = { } -- 3129
						for key, value in pairs(job) do -- 3130
							if not (key == "files") then -- 3131
								response[key] = value -- 3131
							end -- 3131
						end -- 3130
						response.packedFiles = tsSnapshots.pack(job.files, job.projectRoot, job.snapshotId, req.body.previous) -- 3132
						return response -- 3133
					end -- 3127
				end -- 3126
			end -- 3126
		end -- 3126
		return { -- 3125
			success = false, -- 3125
			message = "TypeScript compiler job expired" -- 3125
		} -- 3125
	end) -- 3125
	local run -- 3134
	run = function(file, content, sourceRoot, files, isCancelled, canRetry) -- 3134
		if canRetry == nil then -- 3134
			canRetry = true -- 3134
		end -- 3134
		local snapshot = snapshotIds[files] -- 3136
		local ready = snapshot and snapshot.generation == webIDEConnectionGeneration and webIDECompilerReady and HttpServer.wsConnectionCount > 0 -- 3137
		if not ready then -- 3138
			local generation = webIDEConnectionGeneration -- 3139
			local ok, target, multiple = probeWebIDECompiler(isCancelled) -- 3140
			if not ok then -- 3141
				if isCancelled and isCancelled() then -- 3142
					return { -- 3143
						success = false, -- 3143
						file = file, -- 3143
						message = "build canceled", -- 3143
						interrupted = true -- 3143
					} -- 3143
				end -- 3142
				if canRetry and generation ~= webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 then -- 3144
					return run(file, content, sourceRoot, files, isCancelled, false) -- 3145
				end -- 3144
				return { -- 3146
					success = false, -- 3146
					file = file, -- 3146
					message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 3146
					failureKind = "tool" -- 3146
				} -- 3146
			end -- 3141
			snapshot = { -- 3147
				generation = generation, -- 3147
				target = target, -- 3147
				multiple = multiple -- 3147
			} -- 3147
			snapshotIds[files] = snapshot -- 3148
		end -- 3138
		tsBuildRequestId = tsBuildRequestId + 1 -- 3149
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 3150
		snapshot.id = snapshot.id or requestId -- 3151
		local done, closed = false, false -- 3152
		local result = nil -- 3153
		local phase = "receiving the source snapshot" -- 3154
		local deadline = App.runningTime + 90 -- 3155
		webIDECompilerJobs[requestId] = { -- 3156
			success = true, -- 3156
			snapshotId = snapshot.id, -- 3156
			file = file, -- 3156
			content = content, -- 3156
			projectRoot = sourceRoot, -- 3156
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3156
			files = files, -- 3156
			assetPath = Content.assetPath, -- 3156
			defaultLibFileName = compilerDefaultLib() -- 3156
		} -- 3156
		local _ <close> = setmetatable({ }, { -- 3157
			__close = function() -- 3157
				webIDECompilerJobs[requestId] = nil -- 3157
			end -- 3157
		}) -- 3157
		local listener = Node() -- 3158
		listener:gslot("AppWS", function(event) -- 3159
			if event.type == "Close" then -- 3160
				closed = true -- 3161
			elseif event.type == "Receive" then -- 3162
				local res = json.decode(event.msg) -- 3163
				if res then -- 3163
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 3164
						phase = "compiling TypeScript" -- 3165
						deadline = App.runningTime + 30 -- 3166
					end -- 3164
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3167
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3168
							local luaFile = Path:replaceExt(file, "lua") -- 3169
							if Content:save(luaFile, res.luaCode) then -- 3170
								result = { -- 3171
									success = true, -- 3171
									file = file -- 3171
								} -- 3171
							else -- 3173
								result = { -- 3173
									success = false, -- 3173
									file = file, -- 3173
									message = "failed to save " .. tostring(luaFile) -- 3173
								} -- 3173
							end -- 3170
						else -- 3175
							result = { -- 3175
								success = false, -- 3175
								file = file, -- 3175
								message = res.message or "Compiler returned no Lua output", -- 3175
								failureKind = _anon_func_15(res) -- 3175
							} -- 3175
						end -- 3168
						done = true -- 3176
					end -- 3167
				end -- 3163
			end -- 3160
		end) -- 3159
		local request = { -- 3177
			name = "TranspileTS", -- 3177
			id = requestId, -- 3177
			snapshotViaHttp = true, -- 3177
			snapshotId = snapshot.id, -- 3177
			file = file -- 3177
		} -- 3177
		if snapshot.target then -- 3178
			request.name = "TranspileTSForClient" -- 3180
			request.target = snapshot.target -- 3181
		elseif snapshot.multiple then -- 3182
			request.legacyOnly = true -- 3183
		end -- 3178
		emit("AppWS", "Send", json.encode(request)) -- 3184
		wait(function() -- 3185
			return done or closed or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3185
		end) -- 3185
		listener:removeFromParent() -- 3186
		if not done then -- 3187
			webIDECompilerReady = false -- 3188
			if isCancelled and isCancelled() then -- 3189
				return { -- 3190
					success = false, -- 3190
					file = file, -- 3190
					message = "build canceled", -- 3190
					interrupted = true -- 3190
				} -- 3190
			end -- 3189
			if closed and canRetry and HttpServer.wsConnectionCount > 0 then -- 3193
				webIDECompilerJobs[requestId] = nil -- 3194
				return run(file, content, sourceRoot, files, isCancelled, false) -- 3195
			end -- 3193
			local message -- 3196
			if closed or HttpServer.wsConnectionCount == 0 then -- 3196
				message = "Web IDE disconnected during TypeScript build" -- 3197
			else -- 3199
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3199
			end -- 3196
			return { -- 3200
				success = false, -- 3200
				file = file, -- 3200
				message = message, -- 3200
				failureKind = "tool" -- 3200
			} -- 3200
		end -- 3187
		return result -- 3201
	end -- 3134
	transpileTSFileWithWebIDE = run -- 3202
end -- 3120
local compilerReadyTimeout <const> = 15 -- 3204
local compilerBuildTimeout <const> = 30 -- 3205
local compilerIdleCloseSeconds <const> = 8 -- 3206
local compilerReady = false -- 3207
local compilerRequested = false -- 3208
local compilerFailure = nil -- 3209
local compilerUsers = 0 -- 3210
local compilerCloseGeneration = 0 -- 3211
local compilerJobId = 0 -- 3212
local compilerJobs = { } -- 3213
local compilerResults = { } -- 3214
local compilerInFlight = { } -- 3215
HttpServer:post("/compiler/ready", function() -- 3217
	if not compilerRequested then -- 3218
		return { -- 3218
			success = false -- 3218
		} -- 3218
	end -- 3218
	compilerReady = true -- 3219
	return { -- 3220
		success = true -- 3220
	} -- 3220
end) -- 3217
HttpServer:post("/compiler/failure", function(req) -- 3222
	if not compilerRequested then -- 3223
		return { -- 3223
			success = false -- 3223
		} -- 3223
	end -- 3223
	do -- 3224
		local _type_0 = type(req) -- 3224
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3224
		if _tab_0 then -- 3224
			local message -- 3224
			do -- 3224
				local _obj_0 = req.body -- 3224
				local _type_1 = type(_obj_0) -- 3224
				if "table" == _type_1 or "userdata" == _type_1 then -- 3224
					message = _obj_0.message -- 3224
				end -- 3224
			end -- 3224
			if message ~= nil then -- 3224
				if type(message) == "string" then -- 3225
					compilerFailure = message -- 3226
					compilerReady = false -- 3227
					return { -- 3228
						success = true -- 3228
					} -- 3228
				end -- 3225
			end -- 3224
		end -- 3224
	end -- 3224
	return { -- 3222
		success = false -- 3222
	} -- 3222
end) -- 3222
HttpServer:postSchedule("/compiler/poll", function() -- 3230
	if not compilerRequested then -- 3231
		return { -- 3231
			success = false -- 3231
		} -- 3231
	end -- 3231
	compilerReady = true -- 3232
	local deadline = App.runningTime + 5 -- 3233
	wait(function() -- 3234
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3234
	end) -- 3234
	if not (compilerRequested and not compilerFailure) then -- 3235
		return { -- 3235
			success = false -- 3235
		} -- 3235
	end -- 3235
	local job = table.remove(compilerJobs, 1) -- 3236
	if job then -- 3237
		compilerInFlight[job.id] = true -- 3238
	end -- 3237
	return { -- 3239
		success = true, -- 3239
		job = job -- 3239
	} -- 3239
end) -- 3230
HttpServer:post("/compiler/result", function(req) -- 3241
	do -- 3242
		local _type_0 = type(req) -- 3242
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3242
		if _tab_0 then -- 3242
			local body = req.body -- 3242
			if body ~= nil then -- 3242
				local id = body.id -- 3243
				if not (id and compilerInFlight[id]) then -- 3244
					return { -- 3244
						success = false, -- 3244
						message = "invalid compiler job" -- 3244
					} -- 3244
				end -- 3244
				compilerInFlight[id] = nil -- 3245
				compilerResults[id] = body -- 3246
				return { -- 3247
					success = true -- 3247
				} -- 3247
			end -- 3242
		end -- 3242
	end -- 3242
	return { -- 3241
		success = false -- 3241
	} -- 3241
end) -- 3241
local acquireCompiler -- 3249
acquireCompiler = function() -- 3249
	compilerUsers = compilerUsers + 1 -- 3250
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3251
	if not compilerRequested then -- 3252
		compilerRequested = true -- 3253
		compilerReady = false -- 3254
		compilerFailure = nil -- 3255
		return emit("AppWebView", "/compiler.html", true) -- 3256
	end -- 3252
end -- 3249
local releaseCompiler -- 3258
releaseCompiler = function() -- 3258
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3259
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3260
	if not (compilerUsers == 0) then -- 3261
		return -- 3261
	end -- 3261
	local closeGeneration = compilerCloseGeneration -- 3262
	return thread(function() -- 3263
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3264
		wait(function() -- 3265
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3266
		end) -- 3265
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3271
			compilerRequested = false -- 3272
			compilerReady = false -- 3273
			return emit("AppWebView", "/compiler.html", false) -- 3274
		end -- 3271
	end) -- 3263
end -- 3258
local removeCompilerJob -- 3276
removeCompilerJob = function(id) -- 3276
	for index = #compilerJobs, 1, -1 do -- 3277
		if compilerJobs[index].id == id then -- 3278
			table.remove(compilerJobs, index) -- 3279
		end -- 3278
	end -- 3277
	compilerInFlight[id] = nil -- 3280
	compilerResults[id] = nil -- 3281
end -- 3276
local transpileTSFileWithCompiler -- 3283
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3283
	acquireCompiler() -- 3284
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3285
	wait(function() -- 3286
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3286
	end) -- 3286
	if not compilerReady then -- 3287
		releaseCompiler() -- 3288
		if isCancelled and isCancelled() then -- 3289
			return { -- 3290
				success = false, -- 3290
				file = file, -- 3290
				message = "build canceled", -- 3290
				interrupted = true -- 3290
			} -- 3290
		end -- 3289
		return { -- 3291
			success = false, -- 3291
			file = file, -- 3291
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3291
			failureKind = "tool" -- 3291
		} -- 3291
	end -- 3287
	compilerJobId = compilerJobId + 1 -- 3292
	local jobId = compilerJobId -- 3293
	compilerJobs[#compilerJobs + 1] = { -- 3295
		id = jobId, -- 3295
		file = file, -- 3296
		content = content, -- 3297
		projectRoot = sourceRoot, -- 3298
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3299
		files = files, -- 3300
		assetPath = Content.assetPath, -- 3301
		defaultLibFileName = compilerDefaultLib() -- 3302
	} -- 3294
	local deadline = App.runningTime + compilerBuildTimeout -- 3303
	wait(function() -- 3304
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3304
	end) -- 3304
	local response = compilerResults[jobId] -- 3305
	removeCompilerJob(jobId) -- 3306
	releaseCompiler() -- 3307
	if not response then -- 3308
		if isCancelled and isCancelled() then -- 3309
			return { -- 3310
				success = false, -- 3310
				file = file, -- 3310
				message = "build canceled", -- 3310
				interrupted = true -- 3310
			} -- 3310
		end -- 3309
		return { -- 3311
			success = false, -- 3311
			file = file, -- 3311
			message = compilerFailure or "TypeScript transpile timed out", -- 3311
			failureKind = "tool" -- 3311
		} -- 3311
	end -- 3308
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3312
		local luaFile = Path:replaceExt(file, "lua") -- 3313
		if Content:save(luaFile, response.luaCode) then -- 3314
			return { -- 3315
				success = true, -- 3315
				file = file -- 3315
			} -- 3315
		end -- 3314
		return { -- 3316
			success = false, -- 3316
			file = file, -- 3316
			message = "failed to save " .. tostring(luaFile) -- 3316
		} -- 3316
	end -- 3312
	return { -- 3317
		success = false, -- 3317
		file = file, -- 3317
		message = response.message or "TypeScript transpile failed" -- 3317
	} -- 3317
end -- 3283
local compilerFailureListener = Node() -- 3319
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3320
	compilerFailure = message -- 3321
	compilerReady = false -- 3322
end) -- 3320
local transpileTSFile -- 3324
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3324
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3325
	files = files or collectTSVirtualFiles(sourceRoot) -- 3326
	if HttpServer.wsConnectionCount > 0 then -- 3327
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3328
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3329
			return result -- 3329
		end -- 3329
		webIDECompilerReady = false -- 3330
	end -- 3327
	if supportsCompilerWebView() then -- 3331
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3332
	end -- 3331
	return { -- 3333
		success = false, -- 3333
		file = file, -- 3333
		message = "Web IDE compiler not connected", -- 3333
		failureKind = "tool" -- 3333
	} -- 3333
end -- 3324
local buildTypeScriptFiles -- 3335
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3335
	local messages = { } -- 3336
	local recordResult -- 3337
	recordResult = function(result) -- 3337
		messages[#messages + 1] = result -- 3338
		if onResult then -- 3339
			return onResult(result) -- 3339
		end -- 3339
	end -- 3337
	local fileData = { } -- 3340
	for _index_0 = 1, #files do -- 3341
		local file = files[_index_0] -- 3341
		if "d" == Path:getExt(Path:getName(file)) then -- 3342
			goto _continue_0 -- 3342
		end -- 3342
		local content = Content:load(file) -- 3343
		if content then -- 3343
			if content:match("^%s*<%?xml") then -- 3344
				goto _continue_0 -- 3344
			end -- 3344
			fileData[file] = content -- 3345
			emit("AppWS", "Send", json.encode({ -- 3346
				name = "UpdateFile", -- 3346
				file = file, -- 3346
				exists = true, -- 3346
				content = content, -- 3346
				projectRoot = sourceRoot -- 3346
			})) -- 3346
		else -- 3348
			recordResult({ -- 3348
				success = false, -- 3348
				file = file, -- 3348
				message = "failed to read file" -- 3348
			}) -- 3348
		end -- 3343
		::_continue_0:: -- 3342
	end -- 3341
	if next(fileData) then -- 3349
		local snapshot = collectTSVirtualFiles(sourceRoot, fileData) -- 3350
		for file, content in pairs(fileData) do -- 3351
			if isCancelled and isCancelled() then -- 3352
				break -- 3352
			end -- 3352
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3353
		end -- 3351
	end -- 3349
	return messages -- 3354
end -- 3335
local _anon_func_16 = function(message, title) -- 3363
	if message then -- 3363
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3363
	else -- 3363
		return "Failed to build " .. tostring(title) -- 3363
	end -- 3363
end -- 3363
local logTypeScriptBuildResult -- 3356
logTypeScriptBuildResult = function(result) -- 3356
	local file = result.file -- 3357
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3358
	if result.success then -- 3359
		return Log("Info", "Built " .. tostring(title)) -- 3360
	else -- 3362
		local message = result.message -- 3362
		return Log("Error", _anon_func_16(message, title)) -- 3363
	end -- 3359
end -- 3356
local buildTypeScriptBatchWithLog -- 3365
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3365
	if #files == 0 then -- 3366
		return { } -- 3366
	end -- 3366
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3367
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3368
end -- 3365
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3382
	if isDir then -- 3382
		return path -- 3382
	else -- 3382
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3382
	end -- 3382
end -- 3382
local _anon_func_18 = function(path) -- 3385
	local _val_0 = Path:getExt(path) -- 3385
	return "ts" == _val_0 or "tsx" == _val_0 -- 3385
end -- 3385
local _anon_func_19 = function(file) -- 3390
	local _val_0 = Path:getExt(file) -- 3390
	return "ts" == _val_0 or "tsx" == _val_0 -- 3390
end -- 3390
local _anon_func_20 = function(file) -- 3396
	local _val_0 = Path:getExt(file) -- 3396
	return "ts" == _val_0 or "tsx" == _val_0 -- 3396
end -- 3396
HttpServer:postSchedule("/ts/build", function(req) -- 3370
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3371
	local buildSucceeded = false -- 3372
	local _ <close> = setmetatable({ }, { -- 3373
		__close = function() -- 3373
			return finishUpdate(buildSucceeded) -- 3373
		end -- 3373
	}) -- 3373
	do -- 3374
		local _type_0 = type(req) -- 3374
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3374
		if _tab_0 then -- 3374
			local path -- 3374
			do -- 3374
				local _obj_0 = req.body -- 3374
				local _type_1 = type(_obj_0) -- 3374
				if "table" == _type_1 or "userdata" == _type_1 then -- 3374
					path = _obj_0.path -- 3374
				end -- 3374
			end -- 3374
			if path ~= nil then -- 3374
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3375
					return { -- 3376
						success = false, -- 3376
						message = "Web IDE not connected" -- 3376
					} -- 3376
				end -- 3375
				local projectRoot = req.body.projectRoot -- 3377
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3378
				if not Content:exist(path) then -- 3379
					return { -- 3380
						success = false, -- 3380
						message = "path not existed" -- 3380
					} -- 3380
				end -- 3379
				local isDir = Content:isdir(path) -- 3381
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3382
				local messages = { } -- 3383
				if not isDir then -- 3384
					if not (_anon_func_18(path)) then -- 3385
						return { -- 3385
							success = false, -- 3385
							message = "expecting a TypeScript file" -- 3385
						} -- 3385
					end -- 3385
					messages = buildTypeScriptFiles({ -- 3386
						path -- 3386
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3386
				else -- 3387
					local selected = req.body.files -- 3387
					if selected then -- 3387
						if not (type(selected) == "table") then -- 3388
							return { -- 3388
								success = false, -- 3388
								message = "invalid TypeScript targets" -- 3388
							} -- 3388
						end -- 3388
						for _index_0 = 1, #selected do -- 3389
							local file = selected[_index_0] -- 3389
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3390
								return { -- 3391
									success = false, -- 3391
									message = "TypeScript target must be inside the build directory" -- 3391
								} -- 3391
							end -- 3390
						end -- 3389
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3392
					else -- 3394
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3394
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3395
							"!**/.*/**" -- 3395
						}) -- 3395
						for _index_0 = 1, #_list_0 do -- 3395
							local unit = _list_0[_index_0] -- 3395
							local files -- 3396
							do -- 3396
								local _accum_0 = { } -- 3396
								local _len_0 = 1 -- 3396
								local _list_1 = unit.files -- 3396
								for _index_1 = 1, #_list_1 do -- 3396
									local file = _list_1[_index_1] -- 3396
									if _anon_func_20(file) then -- 3396
										_accum_0[_len_0] = file -- 3396
										_len_0 = _len_0 + 1 -- 3396
									end -- 3396
								end -- 3396
								files = _accum_0 -- 3396
							end -- 3396
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3397
							for _index_1 = 1, #_list_1 do -- 3397
								local result = _list_1[_index_1] -- 3397
								messages[#messages + 1] = result -- 3398
							end -- 3397
						end -- 3395
					end -- 3387
				end -- 3384
				local success = true -- 3399
				for _index_0 = 1, #messages do -- 3400
					local item = messages[_index_0] -- 3400
					if not item.success then -- 3401
						success = false -- 3402
					end -- 3401
				end -- 3400
				local message = nil -- 3403
				if not success then -- 3404
					message = "TypeScript compilation failed" -- 3404
				end -- 3404
				buildSucceeded = success -- 3405
				return { -- 3406
					success = success, -- 3406
					messages = messages, -- 3406
					message = message -- 3406
				} -- 3406
			end -- 3374
		end -- 3374
	end -- 3374
	return { -- 3370
		success = false -- 3370
	} -- 3370
end) -- 3370
HttpServer:post("/download", function(req) -- 3408
	do -- 3409
		local _type_0 = type(req) -- 3409
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3409
		if _tab_0 then -- 3409
			local url -- 3409
			do -- 3409
				local _obj_0 = req.body -- 3409
				local _type_1 = type(_obj_0) -- 3409
				if "table" == _type_1 or "userdata" == _type_1 then -- 3409
					url = _obj_0.url -- 3409
				end -- 3409
			end -- 3409
			local target -- 3409
			do -- 3409
				local _obj_0 = req.body -- 3409
				local _type_1 = type(_obj_0) -- 3409
				if "table" == _type_1 or "userdata" == _type_1 then -- 3409
					target = _obj_0.target -- 3409
				end -- 3409
			end -- 3409
			if url ~= nil and target ~= nil then -- 3409
				local Entry = require("Script.Dev.Entry") -- 3410
				Entry.downloadFile(url, target) -- 3411
				return { -- 3412
					success = true -- 3412
				} -- 3412
			end -- 3409
		end -- 3409
	end -- 3409
	return { -- 3408
		success = false -- 3408
	} -- 3408
end) -- 3408
local isDesktopPlatform -- 3414
isDesktopPlatform = function() -- 3414
	local _val_0 = App.platform -- 3415
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3415
end -- 3414
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3417
local nativeIDEListener = Node() -- 3418
nativeIDEListener:addTo(Director.systemUI) -- 3419
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3420
	nativeIDEState, nativeIDEMessage = state, message -- 3421
end) -- 3420
local _anon_func_21 = function() -- 3424
	local _val_0 = App.platform -- 3424
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3424
end -- 3424
HttpServer:post("/ide", function(req) -- 3423
	if not (_anon_func_21()) then -- 3424
		return { -- 3424
			success = false, -- 3424
			message = "Native IDE is unavailable" -- 3424
		} -- 3424
	end -- 3424
	if not App.webIDEEnabled then -- 3425
		return { -- 3425
			success = false, -- 3425
			message = "Embedded Web IDE is disabled" -- 3425
		} -- 3425
	end -- 3425
	do -- 3426
		local _type_0 = type(req) -- 3426
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3426
		if _tab_0 then -- 3426
			local action -- 3426
			do -- 3426
				local _obj_0 = req.body -- 3426
				local _type_1 = type(_obj_0) -- 3426
				if "table" == _type_1 or "userdata" == _type_1 then -- 3426
					action = _obj_0.action -- 3426
				end -- 3426
			end -- 3426
			if action ~= nil then -- 3426
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3427
					emit("AppWebView", "/ide/" .. action, true) -- 3428
					return { -- 3429
						success = true -- 3429
					} -- 3429
				end -- 3427
			end -- 3426
		end -- 3426
	end -- 3426
	return { -- 3423
		success = false, -- 3423
		message = "invalid IDE action" -- 3423
	} -- 3423
end) -- 3423
local _anon_func_22 = function() -- 3445
	local _val_0 = App.platform -- 3445
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3445
end -- 3445
local getServerStatus -- 3431
getServerStatus = function() -- 3431
	local Entry = require("Script.Dev.Entry") -- 3432
	local running = Entry.getCurrentEntryStatus() -- 3433
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3434
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3435
	return { -- 3437
		success = true, -- 3437
		platform = App.platform, -- 3438
		locale = App.locale, -- 3439
		version = App.version, -- 3440
		url = "http://localhost:8866", -- 3441
		wsConnectionCount = wsConnectionCount, -- 3442
		webIDEConnected = wsConnectionCount > 0, -- 3443
		nativeIDE = { -- 3445
			supported = _anon_func_22(), -- 3445
			enabled = App.webIDEEnabled, -- 3446
			state = nativeIDEState, -- 3447
			message = nativeIDEMessage -- 3448
		}, -- 3444
		typescriptCompiler = { -- 3450
			webIDEReady = webIDECompilerReady, -- 3450
			webIDEGeneration = webIDEConnectionGeneration, -- 3451
			embeddedSupported = supportsCompilerWebView(), -- 3452
			embeddedRequested = compilerRequested, -- 3453
			embeddedReady = compilerReady, -- 3454
			users = compilerUsers, -- 3455
			queuedJobs = #compilerJobs, -- 3456
			failure = compilerFailure -- 3457
		}, -- 3449
		assetPath = Content.assetPath, -- 3458
		writablePath = Content.writablePath, -- 3459
		appPath = Content.appPath, -- 3460
		waTemplateReady = waTemplateReady, -- 3461
		running = running -- 3462
	} -- 3436
end -- 3431
HttpServer:post("/status", function() -- 3465
	return getServerStatus() -- 3466
end) -- 3465
HttpServer:postSchedule("/doctor/fix", function(req) -- 3468
	do -- 3469
		local _type_0 = type(req) -- 3469
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3469
		if _tab_0 then -- 3469
			local openWebIDE -- 3469
			do -- 3469
				local _obj_0 = req.body -- 3469
				local _type_1 = type(_obj_0) -- 3469
				if "table" == _type_1 or "userdata" == _type_1 then -- 3469
					openWebIDE = _obj_0.openWebIDE -- 3469
				end -- 3469
			end -- 3469
			if openWebIDE ~= nil then -- 3469
				if not openWebIDE then -- 3470
					return { -- 3471
						success = false, -- 3471
						message = "nothing to fix" -- 3471
					} -- 3471
				end -- 3470
				local status = getServerStatus() -- 3472
				if status.webIDEConnected then -- 3473
					return { -- 3474
						success = true, -- 3474
						fixed = false, -- 3474
						message = "Web IDE already connected.", -- 3474
						status = status -- 3474
					} -- 3474
				end -- 3473
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3475
				if waitSeconds > 0 then -- 3476
					local deadline = os.time() + waitSeconds -- 3477
					repeat -- 3478
						sleep(0.2) -- 3479
						status = getServerStatus() -- 3480
						if status.webIDEConnected then -- 3481
							return { -- 3482
								success = true, -- 3482
								fixed = false, -- 3482
								reconnected = true, -- 3482
								message = "Web IDE reconnected.", -- 3482
								status = status -- 3482
							} -- 3482
						end -- 3481
					until os.time() >= deadline -- 3478
				end -- 3476
				if not isDesktopPlatform() then -- 3484
					return { -- 3485
						success = false, -- 3485
						message = "opening Web IDE is only supported on desktop platforms", -- 3485
						status = status -- 3485
					} -- 3485
				end -- 3484
				local url = "http://localhost:8866" -- 3486
				App:openURL(url) -- 3487
				status.openedURL = url -- 3488
				return { -- 3489
					success = true, -- 3489
					fixed = true, -- 3489
					message = "Opened Web IDE in the local browser.", -- 3489
					url = url, -- 3489
					status = status -- 3489
				} -- 3489
			end -- 3469
		end -- 3469
	end -- 3469
	return { -- 3468
		success = false, -- 3468
		message = "invalid call" -- 3468
	} -- 3468
end) -- 3468
local status = { } -- 3491
_module_0 = status -- 3492
status.transpileTSFile = transpileTSFile -- 3494
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3495
HttpServer:post("/build/plan", function(req) -- 3497
	do -- 3498
		local _type_0 = type(req) -- 3498
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3498
		if _tab_0 then -- 3498
			local path -- 3498
			do -- 3498
				local _obj_0 = req.body -- 3498
				local _type_1 = type(_obj_0) -- 3498
				if "table" == _type_1 or "userdata" == _type_1 then -- 3498
					path = _obj_0.path -- 3498
				end -- 3498
			end -- 3498
			if path ~= nil then -- 3498
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3499
					return invalidArguments -- 3499
				end -- 3499
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3500
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3501
				do -- 3502
					local _exp_0 = req.body.mode -- 3502
					if "editor" == _exp_0 then -- 3503
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3504
							return invalidArguments -- 3504
						end -- 3504
						return { -- 3505
							success = true, -- 3505
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3505
						} -- 3505
					elseif "cli" == _exp_0 then -- 3506
						return { -- 3507
							success = true, -- 3507
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3507
								"!**/API/**", -- 3507
								"!**/build/**", -- 3507
								"!**/dist/**", -- 3507
								"!**/target/**", -- 3507
								"!**/vendor/**" -- 3507
							}) -- 3507
						} -- 3507
					end -- 3502
				end -- 3502
				return { -- 3508
					success = true, -- 3508
					units = BuildPlan.planDirectoryBuild(path, project) -- 3508
				} -- 3508
			end -- 3498
		end -- 3498
	end -- 3498
	return invalidArguments -- 3497
end) -- 3497
HttpServer:postSchedule("/godot/project", function(req) -- 3511
	do -- 3512
		local _type_0 = type(req) -- 3512
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3512
		if _tab_0 then -- 3512
			local path -- 3512
			do -- 3512
				local _obj_0 = req.body -- 3512
				local _type_1 = type(_obj_0) -- 3512
				if "table" == _type_1 or "userdata" == _type_1 then -- 3512
					path = _obj_0.path -- 3512
				end -- 3512
			end -- 3512
			if path ~= nil then -- 3512
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3513
					return invalidArguments -- 3513
				end -- 3513
				local releaseAgent = AgentHost.acquire() -- 3514
				local _ <close> = setmetatable({ }, { -- 3515
					__close = function() -- 3515
						return releaseAgent() -- 3515
					end -- 3515
				}) -- 3515
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3516
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3517
				if not project then -- 3518
					return { -- 3518
						success = true, -- 3518
						found = false -- 3518
					} -- 3518
				end -- 3518
				if not (req.body.build == true) then -- 3519
					return { -- 3519
						success = true, -- 3519
						found = true, -- 3519
						projectRoot = project -- 3519
					} -- 3519
				end -- 3519
				local result -- 3520
				local promise = GodotBuild.buildGodotProject(project) -- 3521
				local onFulfilled -- 3522
				onFulfilled = function(_, value) -- 3522
					result = value -- 3523
				end -- 3522
				local onRejected -- 3524
				onRejected = function(_, err) -- 3524
					result = { -- 3525
						success = false, -- 3525
						message = tostring(err) -- 3525
					} -- 3525
				end -- 3524
				promise["then"](promise, onFulfilled, onRejected) -- 3526
				wait(function() -- 3527
					return result ~= nil -- 3527
				end) -- 3527
				result.found = true -- 3528
				result.projectRoot = project -- 3529
				return result -- 3530
			end -- 3512
		end -- 3512
	end -- 3512
	return invalidArguments -- 3511
end) -- 3511
status.buildAsync = function(path, projectRoot) -- 3532
	if projectRoot == nil then -- 3532
		projectRoot = nil -- 3532
	end -- 3532
	if not Content:exist(path) then -- 3533
		return { -- 3534
			success = false, -- 3534
			file = path, -- 3534
			message = "file not existed" -- 3534
		} -- 3534
	end -- 3533
	do -- 3535
		local _exp_0 = Path:getExt(path) -- 3535
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3535
			if '' == Path:getExt(Path:getName(path)) then -- 3536
				local content = Content:loadAsync(path) -- 3537
				if content then -- 3537
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3538
					if resultCodes then -- 3539
						return { -- 3540
							success = true, -- 3540
							file = path -- 3540
						} -- 3540
					else -- 3542
						return { -- 3542
							success = false, -- 3542
							file = path, -- 3542
							message = err -- 3542
						} -- 3542
					end -- 3539
				end -- 3537
			end -- 3536
		elseif "lua" == _exp_0 then -- 3543
			local content = Content:loadAsync(path) -- 3544
			if content then -- 3544
				do -- 3545
					local isTIC80 = CheckTIC80Code(content) -- 3545
					if isTIC80 then -- 3545
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3546
					end -- 3545
				end -- 3545
				local success, info -- 3547
				do -- 3547
					local _obj_0 = luaCheck(path, content) -- 3547
					success, info = _obj_0.success, _obj_0.info -- 3547
				end -- 3547
				if success then -- 3548
					return { -- 3549
						success = true, -- 3549
						file = path -- 3549
					} -- 3549
				elseif info and #info > 0 then -- 3550
					local messages = { } -- 3551
					for _index_0 = 1, #info do -- 3552
						local _des_0 = info[_index_0] -- 3552
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3552
						local lineText = "" -- 3553
						if line then -- 3554
							local currentLine = 1 -- 3555
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3556
								if currentLine == line then -- 3557
									lineText = text -- 3558
									break -- 3559
								end -- 3557
								currentLine = currentLine + 1 -- 3560
							end -- 3556
						end -- 3554
						if line then -- 3561
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3562
						else -- 3564
							messages[#messages + 1] = message -- 3564
						end -- 3561
					end -- 3552
					return { -- 3565
						success = false, -- 3565
						file = path, -- 3565
						message = table.concat(messages, "\n") -- 3565
					} -- 3565
				else -- 3567
					return { -- 3567
						success = false, -- 3567
						file = path, -- 3567
						message = "lua check failed" -- 3567
					} -- 3567
				end -- 3548
			end -- 3544
		elseif "yarn" == _exp_0 then -- 3568
			local content = Content:loadAsync(path) -- 3569
			if content then -- 3569
				local res, _, err = yarncompile(content, true) -- 3570
				if res then -- 3570
					return { -- 3571
						success = true, -- 3571
						file = path -- 3571
					} -- 3571
				else -- 3573
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3573
					local lineText = "" -- 3574
					if line then -- 3575
						local currentLine = 1 -- 3576
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3577
							if currentLine == line then -- 3578
								lineText = text -- 3579
								break -- 3580
							end -- 3578
							currentLine = currentLine + 1 -- 3581
						end -- 3577
					end -- 3575
					if node ~= "" then -- 3582
						node = "node: " .. tostring(node) .. ", " -- 3583
					else -- 3584
						node = "" -- 3584
					end -- 3582
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3585
					return { -- 3586
						success = false, -- 3586
						file = path, -- 3586
						message = message -- 3586
					} -- 3586
				end -- 3570
			end -- 3569
		end -- 3535
	end -- 3535
	return { -- 3587
		success = false, -- 3587
		file = path, -- 3587
		message = "invalid file to build" -- 3587
	} -- 3587
end -- 3532
HttpServer:postSchedule("/git/commit-files", function(req) -- 3589
	do -- 3590
		local _type_0 = type(req) -- 3590
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3590
		if _tab_0 then -- 3590
			local body = req.body -- 3590
			if body ~= nil then -- 3590
				local repoPath, commit = body.repoPath, body.commit -- 3591
				if gitInvalidRepoPath(repoPath) then -- 3592
					return { -- 3592
						success = false, -- 3592
						message = "invalid repoPath" -- 3592
					} -- 3592
				end -- 3592
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3593
					return { -- 3593
						success = false, -- 3593
						message = "invalid commit" -- 3593
					} -- 3593
				end -- 3593
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3594
				if not res.success then -- 3595
					return res -- 3595
				end -- 3595
				return { -- 3596
					success = true, -- 3596
					status = res.status, -- 3596
					data = res.status and res.status.data -- 3596
				} -- 3596
			end -- 3590
		end -- 3590
	end -- 3590
	return invalidArguments -- 3589
end) -- 3589
Director.systemScheduler:schedule(once(function() -- 3600
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3601
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3602
	local installedWebRoot = package.loaded["dora.installed_web_root"] -- 3603
	do -- 3604
		local webRoot = installedWebRoot and installedWebRoot() -- 3604
		if webRoot then -- 3604
			HttpServer.wwwPath = webRoot -- 3605
			print("Dora Dora is ready!") -- 3606
		elseif Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3607
			local storedAsset -- 3610
			storedAsset = function(file) -- 3610
				if Content:exist(file) then -- 3611
					return Content:load(file) -- 3612
				elseif Content:exist(file .. ".gz") then -- 3613
					return Content:load(file .. ".gz") -- 3614
				else -- 3615
					return "" -- 3615
				end -- 3611
			end -- 3610
			local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3616
			local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3617
			local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3618
			local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3619
			local readyContent = table.concat({ -- 3621
				App.version, -- 3621
				storedAsset(doraWeb), -- 3622
				storedAsset(heavyAssets), -- 3623
				storedAsset(runtimeIndex), -- 3624
				storedAsset(compilerIndex), -- 3625
				storedAsset(manifest) -- 3626
			}, "\n") -- 3620
			local needReload -- 3628
			if Content:exist(doraReady) then -- 3628
				needReload = readyContent ~= Content:load(doraReady) -- 3629
			else -- 3630
				needReload = true -- 3630
			end -- 3628
			if needReload then -- 3631
				Content:remove(Path(Content.appPath, ".www")) -- 3632
				Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3633
				Content:save(doraReady, readyContent) -- 3637
				print("Dora Dora is ready!") -- 3638
			end -- 3631
		end -- 3604
	end -- 3604
	if App.platform == "Emscripten" then -- 3639
		status.url = nil -- 3640
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3641
	end -- 3639
	HttpServer:clearStaticCacheControls() -- 3642
	HttpServer:setStaticCacheControl("no-cache") -- 3643
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3644
	if HttpServer:start(8866) then -- 3648
		local localIP = HttpServer.localIP -- 3649
		if localIP == "" then -- 3650
			localIP = "localhost" -- 3650
		end -- 3650
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3651
		return HttpServer:startWS(8868) -- 3652
	else -- 3654
		status.url = nil -- 3654
		return print("8866 Port not available!") -- 3655
	end -- 3648
end)) -- 3600
nativeExportFormats = function(root, cli) -- 3657
	if App.platform == "Web" then -- 3658
		return nil -- 3658
	end -- 3658
	root = Path(root, "") -- 3659
	local relative = relativeToRoot(root, Content.writablePath) -- 3660
	if relative == "" then -- 3661
		return nil -- 3662
	end -- 3661
	if relative then -- 3663
		for part in relative:gmatch("[^/\\]+") do -- 3665
			if part:sub(1, 1) == "." then -- 3666
				return nil -- 3666
			end -- 3666
		end -- 3665
	elseif not cli then -- 3667
		return nil -- 3668
	end -- 3663
	return { -- 3669
		"windows", -- 3669
		"android" -- 3669
	} -- 3669
end -- 3657
nativeExportInfo = function(projectRoot) -- 3671
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3672
	local formats -- 3673
	if project and project.kind == "dora" then -- 3673
		formats = nativeExportFormats(projectRoot) -- 3673
	end -- 3673
	local legacy -- 3674
	if formats then -- 3674
		local _exp_0 = App.platform -- 3675
		if "Windows" == _exp_0 then -- 3676
			legacy = "windows" -- 3676
		elseif "Android" == _exp_0 then -- 3677
			legacy = "android" -- 3677
		end -- 3675
	end -- 3674
	return { -- 3678
		success = true, -- 3678
		found = true, -- 3678
		projectRoot = projectRoot, -- 3678
		title = Path:getFilename(projectRoot), -- 3678
		nativeExports = formats, -- 3678
		nativeExport = legacy, -- 3678
		androidExportOnDevice = App.platform == "Android" -- 3678
	} -- 3678
end -- 3671
local nativeExporting = false -- 3681
local exportTemplateJobs = { } -- 3682
local _anon_func_23 = function(format, formats) -- 3689
	for _index_0 = 1, #formats do -- 3689
		if formats[_index_0] == format then -- 3689
			return true -- 3689
		end -- 3689
	end -- 3689
	return false -- 3689
end -- 3689
local _anon_func_24 = function() -- 3691
	local _val_0 = App.platform -- 3691
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3691
end -- 3691
local exportGame -- 3684
exportGame = function(req, signing, job) -- 3684
	do -- 3685
		local _type_0 = type(req) -- 3685
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3685
		if _tab_0 then -- 3685
			local path -- 3685
			do -- 3685
				local _obj_0 = req.body -- 3685
				local _type_1 = type(_obj_0) -- 3685
				if "table" == _type_1 or "userdata" == _type_1 then -- 3685
					path = _obj_0.path -- 3685
				end -- 3685
			end -- 3685
			local format -- 3685
			do -- 3685
				local _obj_0 = req.body -- 3685
				local _type_1 = type(_obj_0) -- 3685
				if "table" == _type_1 or "userdata" == _type_1 then -- 3685
					format = _obj_0.format -- 3685
				end -- 3685
			end -- 3685
			if path ~= nil and format ~= nil then -- 3685
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3686
					return invalidArguments -- 3686
				end -- 3686
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3687
				local web -- 3688
				web = ("html" == format or "http" == format) -- 3688
				if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3689
					return invalidArguments -- 3689
				end -- 3689
				if signing then -- 3690
					if not (format == "android" and _anon_func_24()) then -- 3691
						return invalidArguments -- 3691
					end -- 3691
					local android = req.body.android -- 3692
					if not (type(android) == "table" and type(android.game) == "table") then -- 3693
						return invalidArguments -- 3693
					end -- 3693
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3694
						return invalidArguments -- 3694
					end -- 3694
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3695
						return invalidArguments -- 3695
					end -- 3695
				elseif format == "android" and App.platform ~= "Android" then -- 3696
					return { -- 3697
						success = false, -- 3697
						message = "Use the local APK signing endpoint" -- 3697
					} -- 3697
				end -- 3690
				local zh = App.locale:match("^zh") -- 3698
				local project = Director:findProjectEntry(path, false) -- 3699
				local entry -- 3700
				if project and project.kind == "dora" then -- 3700
					entry = Path:replaceExt(project.file, "") -- 3700
				end -- 3700
				if not entry then -- 3701
					return { -- 3702
						success = false, -- 3702
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3702
					} -- 3702
				end -- 3701
				local template -- 3703
				if job then -- 3704
					template = { -- 3706
						chooseSource = function(target, message) -- 3706
							job.target = target -- 3707
							job.attempt = (job.attempt or 0) + 1 -- 3708
							job.message = message -- 3709
							job.source = nil -- 3710
							job.progress = 0 -- 3711
							local expires = App.runningTime + 180 -- 3712
							wait(function() -- 3713
								return job.source or job.canceled or App.runningTime >= expires -- 3713
							end) -- 3713
							if not (job.source or job.canceled) then -- 3714
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3715
							end -- 3714
							return job.source -- 3716
						end, -- 3706
						onProgress = function(status) -- 3717
							job.progress = status.progress -- 3718
							if status.progress >= 1 then -- 3719
								job.target = nil -- 3719
							end -- 3719
						end -- 3717
					} -- 3705
				end -- 3704
				local title = Path:getFilename(path) -- 3721
				local exporter = require("Script.Dev.NativeGameExport") -- 3722
				if format == "android" and not signing then -- 3723
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3724
					if ok then -- 3725
						return { -- 3725
							success = true -- 3725
						} -- 3725
					end -- 3725
					return { -- 3726
						success = false, -- 3726
						canceled = job and job.canceled, -- 3726
						message = tostring(result) -- 3726
					} -- 3726
				end -- 3723
				local newId = require("dora.new_game_id") -- 3727
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3728
				if not Content:mkdir(destination) then -- 3729
					return { -- 3730
						success = false, -- 3730
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3730
					} -- 3730
				end -- 3729
				local ok, result = pcall(function() -- 3731
					if format == "windows" then -- 3732
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3733
						return { -- 3734
							success = true, -- 3734
							archive = archive -- 3734
						} -- 3734
					end -- 3732
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3735
					return { -- 3736
						success = true, -- 3736
						archive = archive, -- 3736
						signingKey = signingKey -- 3736
					} -- 3736
				end) -- 3731
				if ok then -- 3737
					return result -- 3737
				end -- 3737
				Content:remove(destination) -- 3738
				return { -- 3739
					success = false, -- 3739
					canceled = job and job.canceled, -- 3739
					message = tostring(result) -- 3739
				} -- 3739
			end -- 3685
		end -- 3685
	end -- 3685
	return invalidArguments -- 3740
end -- 3684
local releaseExportJob -- 3742
releaseExportJob = function(job, removeArchive) -- 3742
	exportTemplateJobs[job.id] = nil -- 3743
	if removeArchive and job.result.archive then -- 3744
		Content:remove(Path:getPath(job.result.archive)) -- 3745
	end -- 3744
	job.result = nil -- 3746
end -- 3742
local handleNativeExport -- 3748
handleNativeExport = function(req, signing) -- 3748
	if signing == nil then -- 3748
		signing = false -- 3748
	end -- 3748
	local body = req.body -- 3749
	if not (type(body) == "table") then -- 3750
		return invalidArguments -- 3750
	end -- 3750
	local id = body.templateJob -- 3751
	if id ~= nil then -- 3752
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3753
			return invalidArguments -- 3753
		end -- 3753
	end -- 3752
	do -- 3754
		local action = body.templateAction -- 3754
		if action then -- 3754
			local job = exportTemplateJobs[id] -- 3755
			if not (job and job.signing == signing) then -- 3756
				return invalidArguments -- 3756
			end -- 3756
			if action == "status" then -- 3757
				local result = job.result -- 3758
				if result then -- 3758
					if body.retainResult == true then -- 3759
						if not job.read then -- 3761
							job.read = true -- 3762
							job.expires = App.runningTime + 21 * 60 -- 3763
						end -- 3761
					else -- 3765
						releaseExportJob(job, false) -- 3766
					end -- 3759
					return { -- 3767
						success = true, -- 3767
						result = result, -- 3767
						retained = body.retainResult == true -- 3767
					} -- 3767
				end -- 3758
			elseif action == "finish" then -- 3768
				if not (job.result and job.read) then -- 3769
					return invalidArguments -- 3769
				end -- 3769
				releaseExportJob(job, true) -- 3770
				return { -- 3771
					success = true -- 3771
				} -- 3771
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3772
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3773
					return invalidArguments -- 3773
				end -- 3773
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3774
					return invalidArguments -- 3774
				end -- 3774
				if action == "cancel" then -- 3775
					job.canceled = true -- 3776
				else -- 3778
					job.source = action -- 3778
					job.message = nil -- 3779
				end -- 3775
			else -- 3781
				return invalidArguments -- 3781
			end -- 3757
			return { -- 3782
				success = true, -- 3782
				target = job.target, -- 3782
				source = job.source, -- 3782
				progress = job.progress, -- 3782
				canceled = job.canceled, -- 3782
				attempt = job.attempt, -- 3782
				message = job.message -- 3782
			} -- 3782
		end -- 3754
	end -- 3754
	do -- 3783
		local existing = exportTemplateJobs[id] -- 3783
		if existing then -- 3783
			if not (existing.signing == signing) then -- 3784
				return invalidArguments -- 3784
			end -- 3784
			return { -- 3785
				success = true, -- 3785
				pending = true -- 3785
			} -- 3785
		end -- 3783
	end -- 3783
	if nativeExporting then -- 3786
		local zh = App.locale:match("^zh") -- 3787
		return { -- 3788
			success = false, -- 3788
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3788
		} -- 3788
	end -- 3786
	nativeExporting = true -- 3789
	if not id then -- 3790
		local _ <close> = setmetatable({ }, { -- 3791
			__close = function() -- 3791
				nativeExporting = false -- 3791
			end -- 3791
		}) -- 3791
		return exportGame(req, signing) -- 3792
	end -- 3790
	local job = { -- 3793
		id = id, -- 3793
		signing = signing -- 3793
	} -- 3793
	exportTemplateJobs[id] = job -- 3794
	Director.systemScheduler:schedule(once(function() -- 3797
		local ok, result = pcall(exportGame, req, signing, job) -- 3798
		req = nil -- 3799
		job.result = ok and result or { -- 3800
			success = false, -- 3800
			message = tostring(result) -- 3800
		} -- 3800
		result = nil -- 3801
		nativeExporting = false -- 3802
		job.expires = App.runningTime + 120 -- 3803
		while exportTemplateJobs[id] == job do -- 3804
			local remaining = job.expires - App.runningTime -- 3805
			if remaining <= 0 then -- 3806
				releaseExportJob(job, true) -- 3807
				break -- 3808
			end -- 3806
			sleep(remaining) -- 3809
		end -- 3804
	end)) -- 3797
	return { -- 3810
		success = true, -- 3810
		pending = true -- 3810
	} -- 3810
end -- 3748
HttpServer:postSchedule("/native-game/export", function(req) -- 3812
	return handleNativeExport(req) -- 3812
end) -- 3812
HttpServer:postSchedule("/native-game/sign", function(req) -- 3813
	return handleNativeExport(req, true) -- 3813
end) -- 3813
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3815
return _module_0 -- 1
