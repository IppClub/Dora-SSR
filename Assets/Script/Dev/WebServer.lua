-- [yue]: Script\Dev\WebServer.yue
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
			workbenchStartup = Entry.isStarting(), -- 1561
			engineDev = engineDev, -- 1562
			webProfiler = webProfiler, -- 1563
			drawerWidth = drawerWidth, -- 1564
			webIDETourCompleted = webIDETourCompleted == true, -- 1565
			webIDELeftTab = webIDELeftTab, -- 1566
			webIDERecentProjects = parseRecentProjects(webIDERecentProjects) -- 1567
		} -- 1557
	end) -- 1539
end -- 1519
HttpServer:post("/workspace", function(req) -- 1569
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1570
		return { -- 1570
			success = false, -- 1570
			code = "UNSUPPORTED_PLATFORM" -- 1570
		} -- 1570
	end -- 1570
	local Entry = require("Script.Dev.Entry") -- 1571
	do -- 1572
		local _type_0 = type(req) -- 1572
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1572
		if _tab_0 then -- 1572
			local action -- 1572
			do -- 1572
				local _obj_0 = req.body -- 1572
				local _type_1 = type(_obj_0) -- 1572
				if "table" == _type_1 or "userdata" == _type_1 then -- 1572
					action = _obj_0.action -- 1572
				end -- 1572
			end -- 1572
			local requestId -- 1572
			do -- 1572
				local _obj_0 = req.body -- 1572
				local _type_1 = type(_obj_0) -- 1572
				if "table" == _type_1 or "userdata" == _type_1 then -- 1572
					requestId = _obj_0.requestId -- 1572
				end -- 1572
			end -- 1572
			if action ~= nil and requestId ~= nil then -- 1572
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1573
					return invalidArguments -- 1573
				end -- 1573
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1575
				thread(function() -- 1577
					sleep() -- 1578
					local finish -- 1579
					finish = function(result) -- 1579
						result.name = "WorkspaceResult" -- 1580
						result.requestId = requestId -- 1581
						return emit("AppWS", "Send", json.encode(result)) -- 1582
					end -- 1579
					if action == "choose" then -- 1583
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1584
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1585
						return finish({ -- 1586
							success = false, -- 1586
							code = "WEB_IDE_CONNECTED" -- 1586
						}) -- 1586
					else -- 1588
						Entry.setWorkspace(Content.appPath) -- 1588
						return finish({ -- 1589
							success = true -- 1589
						}) -- 1589
					end -- 1583
				end) -- 1577
				return { -- 1590
					success = true -- 1590
				} -- 1590
			end -- 1572
		end -- 1572
	end -- 1572
	return invalidArguments -- 1569
end) -- 1569
local ensureLLMConfigTable -- 1592
ensureLLMConfigTable = function() -- 1592
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1593
	if columns and #columns > 0 then -- 1594
		local expected = { -- 1596
			id = true, -- 1596
			name = true, -- 1597
			url = true, -- 1598
			model = true, -- 1599
			api_key = true, -- 1600
			context_window = true, -- 1601
			temperature = true, -- 1602
			max_tokens = true, -- 1603
			reasoning_effort = true, -- 1604
			custom_options = true, -- 1605
			supports_function_calling = true, -- 1606
			active = true, -- 1607
			created_at = true, -- 1608
			updated_at = true -- 1609
		} -- 1595
		local existing = { } -- 1611
		local valid = true -- 1612
		for _index_0 = 1, #columns do -- 1613
			local row = columns[_index_0] -- 1613
			local columnName = tostring(row[2]) -- 1614
			existing[columnName] = true -- 1615
			if not expected[columnName] then -- 1616
				valid = false -- 1617
				break -- 1618
			end -- 1616
		end -- 1613
		if valid then -- 1619
			if not existing.context_window then -- 1620
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1621
			end -- 1620
			if not existing.temperature then -- 1622
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1623
			end -- 1622
			if not existing.max_tokens then -- 1624
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1625
			end -- 1624
			if not existing.reasoning_effort then -- 1626
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1627
			end -- 1626
			if not existing.custom_options then -- 1628
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1629
			end -- 1628
		else -- 1631
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1631
		end -- 1619
	end -- 1594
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
	]]) -- 1632
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1651
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1652
end -- 1592
local normalizeContextWindow -- 1654
normalizeContextWindow = function(value) -- 1654
	local contextWindow = tonumber(value) -- 1655
	if contextWindow == nil or contextWindow < 64000 then -- 1656
		return 64000 -- 1657
	end -- 1656
	return math.max(64000, math.floor(contextWindow)) -- 1658
end -- 1654
local normalizeTemperature -- 1660
normalizeTemperature = function(value) -- 1660
	local temperature = tonumber(value) -- 1661
	if temperature == nil then -- 1662
		return 0.1 -- 1663
	end -- 1662
	return math.max(0, math.min(2, temperature)) -- 1664
end -- 1660
local normalizeMaxTokens -- 1666
normalizeMaxTokens = function(value) -- 1666
	local maxTokens = tonumber(value) -- 1667
	if maxTokens == nil or maxTokens < 1 then -- 1668
		return 64000 -- 1669
	end -- 1668
	return math.max(1, math.floor(maxTokens)) -- 1670
end -- 1666
local normalizeReasoningEffort -- 1672
normalizeReasoningEffort = function(value) -- 1672
	if value == nil then -- 1673
		return "" -- 1674
	end -- 1673
	local effort = tostring(value) -- 1675
	return effort:match("^%s*(.-)%s*$") or "" -- 1676
end -- 1672
local normalizeCustomOptions -- 1678
normalizeCustomOptions = function(value) -- 1678
	if value == nil then -- 1679
		return "" -- 1680
	end -- 1679
	local options = tostring(value) -- 1681
	options = options:match("^%s*(.-)%s*$") or "" -- 1682
	return options -- 1683
end -- 1678
local validateCustomOptions -- 1685
validateCustomOptions = function(value) -- 1685
	local options = normalizeCustomOptions(value) -- 1686
	if options == "" then -- 1687
		return true -- 1687
	end -- 1687
	if not options:match("^%s*{") then -- 1688
		return false -- 1688
	end -- 1688
	local decoded = json.decode(options) -- 1689
	return type(decoded) == "table" -- 1690
end -- 1685
local llm = { } -- 1692
llm.list = function() -- 1693
	ensureLLMConfigTable() -- 1694
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1695
	local items -- 1699
	if rows and #rows > 0 then -- 1699
		local _accum_0 = { } -- 1700
		local _len_0 = 1 -- 1700
		for _index_0 = 1, #rows do -- 1700
			local _des_0 = rows[_index_0] -- 1700
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1700
			_accum_0[_len_0] = { -- 1701
				id = id, -- 1701
				name = name, -- 1701
				url = url, -- 1701
				model = model, -- 1701
				key = key, -- 1701
				contextWindow = normalizeContextWindow(contextWindow), -- 1701
				temperature = normalizeTemperature(temperature), -- 1701
				maxTokens = normalizeMaxTokens(maxTokens), -- 1701
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1701
				customOptions = normalizeCustomOptions(customOptions) -- 1701
			} -- 1701
			_len_0 = _len_0 + 1 -- 1701
		end -- 1700
		items = _accum_0 -- 1699
	end -- 1699
	return { -- 1702
		success = true, -- 1702
		items = items -- 1702
	} -- 1702
end -- 1693
llm.create = function(req) -- 1704
	ensureLLMConfigTable() -- 1705
	do -- 1706
		local _type_0 = type(req) -- 1706
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1706
		if _tab_0 then -- 1706
			local body = req.body -- 1706
			if body ~= nil then -- 1706
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1707
				local now = os.time() -- 1708
				if name == nil or url == nil or model == nil or key == nil then -- 1709
					return invalidArguments -- 1710
				end -- 1709
				local names = require("Agent.Config.LLMConfigNames") -- 1711
				name = names.normalizeLLMConfigName(name) -- 1712
				if not name then -- 1713
					return { -- 1713
						success = false, -- 1713
						code = "INVALID_LLM_CONFIG_NAME", -- 1713
						message = "LLM configuration name must be a non-empty string" -- 1713
					} -- 1713
				end -- 1713
				local nameCheck = names.checkLLMConfigName(name) -- 1714
				if not nameCheck.success then -- 1715
					return nameCheck -- 1715
				end -- 1715
				contextWindow = normalizeContextWindow(contextWindow) -- 1716
				temperature = normalizeTemperature(temperature) -- 1717
				maxTokens = normalizeMaxTokens(maxTokens) -- 1718
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1719
				customOptions = normalizeCustomOptions(customOptions) -- 1720
				if not validateCustomOptions(customOptions) then -- 1721
					return { -- 1721
						success = false, -- 1721
						message = "customOptions must be a JSON object" -- 1721
					} -- 1721
				end -- 1721
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1728
					tostring(name), -- 1728
					tostring(url), -- 1729
					tostring(model), -- 1730
					tostring(key), -- 1731
					contextWindow, -- 1732
					temperature, -- 1733
					maxTokens, -- 1734
					reasoningEffort, -- 1735
					customOptions, -- 1736
					1, -- 1737
					now, -- 1738
					now -- 1739
				}) -- 1722
				if affected < 0 then -- 1741
					nameCheck = names.checkLLMConfigName(name) -- 1742
					if not nameCheck.success then -- 1743
						return nameCheck -- 1743
					end -- 1743
				end -- 1741
				return { -- 1744
					success = affected > 0 -- 1744
				} -- 1744
			end -- 1706
		end -- 1706
	end -- 1706
	return invalidArguments -- 1704
end -- 1704
llm.update = function(req) -- 1746
	ensureLLMConfigTable() -- 1747
	do -- 1748
		local _type_0 = type(req) -- 1748
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1748
		if _tab_0 then -- 1748
			local body = req.body -- 1748
			if body ~= nil then -- 1748
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1749
				local now = os.time() -- 1750
				id = tonumber(id) -- 1751
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1752
					return invalidArguments -- 1752
				end -- 1752
				local names = require("Agent.Config.LLMConfigNames") -- 1753
				name = names.normalizeLLMConfigName(name) -- 1754
				if not name then -- 1755
					return { -- 1755
						success = false, -- 1755
						code = "INVALID_LLM_CONFIG_NAME", -- 1755
						message = "LLM configuration name must be a non-empty string" -- 1755
					} -- 1755
				end -- 1755
				local nameCheck = names.checkLLMConfigName(name, id) -- 1756
				if not nameCheck.success then -- 1757
					return nameCheck -- 1757
				end -- 1757
				contextWindow = normalizeContextWindow(contextWindow) -- 1758
				temperature = normalizeTemperature(temperature) -- 1759
				maxTokens = normalizeMaxTokens(maxTokens) -- 1760
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1761
				customOptions = normalizeCustomOptions(customOptions) -- 1762
				if not validateCustomOptions(customOptions) then -- 1763
					return { -- 1763
						success = false, -- 1763
						message = "customOptions must be a JSON object" -- 1763
					} -- 1763
				end -- 1763
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1768
					tostring(name), -- 1768
					tostring(url), -- 1769
					tostring(model), -- 1770
					tostring(key), -- 1771
					contextWindow, -- 1772
					temperature, -- 1773
					maxTokens, -- 1774
					reasoningEffort, -- 1775
					customOptions, -- 1776
					now, -- 1777
					id -- 1778
				}) -- 1764
				if affected < 0 then -- 1780
					nameCheck = names.checkLLMConfigName(name, id) -- 1781
					if not nameCheck.success then -- 1782
						return nameCheck -- 1782
					end -- 1782
				end -- 1780
				return { -- 1783
					success = affected > 0 -- 1783
				} -- 1783
			end -- 1748
		end -- 1748
	end -- 1748
	return invalidArguments -- 1746
end -- 1746
llm.delete = function(req) -- 1785
	ensureLLMConfigTable() -- 1786
	do -- 1787
		local _type_0 = type(req) -- 1787
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1787
		if _tab_0 then -- 1787
			local id -- 1787
			do -- 1787
				local _obj_0 = req.body -- 1787
				local _type_1 = type(_obj_0) -- 1787
				if "table" == _type_1 or "userdata" == _type_1 then -- 1787
					id = _obj_0.id -- 1787
				end -- 1787
			end -- 1787
			if id ~= nil then -- 1787
				id = tonumber(id) -- 1788
				if id == nil then -- 1789
					return invalidArguments -- 1789
				end -- 1789
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1790
					id -- 1790
				}) -- 1790
				return { -- 1791
					success = affected >= 0 -- 1791
				} -- 1791
			end -- 1787
		end -- 1787
	end -- 1787
	return invalidArguments -- 1785
end -- 1785
for action, handler in pairs(llm) do -- 1793
	HttpServer:post("/llm/" .. action, handler) -- 1794
end -- 1793
HttpServer:post("/local-agent/list", function() -- 1796
	return { -- 1797
		success = true, -- 1797
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1797
		items = AgentLocalAgent.listConfigs() -- 1797
	} -- 1797
end) -- 1796
HttpServer:post("/local-agent/save", function(req) -- 1799
	do -- 1800
		local _type_0 = type(req) -- 1800
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1800
		if _tab_0 then -- 1800
			local body = req.body -- 1800
			if body ~= nil then -- 1800
				return AgentLocalAgent.saveConfig(body) -- 1801
			end -- 1800
		end -- 1800
	end -- 1800
	return invalidArguments -- 1799
end) -- 1799
HttpServer:post("/local-agent/delete", function(req) -- 1803
	do -- 1804
		local _type_0 = type(req) -- 1804
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1804
		if _tab_0 then -- 1804
			local id -- 1804
			do -- 1804
				local _obj_0 = req.body -- 1804
				local _type_1 = type(_obj_0) -- 1804
				if "table" == _type_1 or "userdata" == _type_1 then -- 1804
					id = _obj_0.id -- 1804
				end -- 1804
			end -- 1804
			if id ~= nil then -- 1804
				return AgentLocalAgent.deleteConfig(id) -- 1805
			end -- 1804
		end -- 1804
	end -- 1804
	return invalidArguments -- 1803
end) -- 1803
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1807
	do -- 1808
		local _type_0 = type(req) -- 1808
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1808
		if _tab_0 then -- 1808
			local id -- 1808
			do -- 1808
				local _obj_0 = req.body -- 1808
				local _type_1 = type(_obj_0) -- 1808
				if "table" == _type_1 or "userdata" == _type_1 then -- 1808
					id = _obj_0.id -- 1808
				end -- 1808
			end -- 1808
			if id ~= nil then -- 1808
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1809
			end -- 1808
		end -- 1808
	end -- 1808
	return invalidArguments -- 1807
end) -- 1807
HttpServer:post("/stat", function(req) -- 1811
	do -- 1812
		local _type_0 = type(req) -- 1812
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1812
		if _tab_0 then -- 1812
			local path -- 1812
			do -- 1812
				local _obj_0 = req.body -- 1812
				local _type_1 = type(_obj_0) -- 1812
				if "table" == _type_1 or "userdata" == _type_1 then -- 1812
					path = _obj_0.path -- 1812
				end -- 1812
			end -- 1812
			if path ~= nil then -- 1812
				if not Content:exist(path) then -- 1813
					return { -- 1814
						success = false, -- 1814
						message = "target not existed" -- 1814
					} -- 1814
				end -- 1813
				if Content:isdir(path) then -- 1815
					return { -- 1816
						success = false, -- 1816
						message = "failed to stat a directory" -- 1816
					} -- 1816
				end -- 1815
				local size, isBinary = Content:getAttr(path) -- 1817
				if size then -- 1817
					return { -- 1818
						success = true, -- 1818
						size = size, -- 1818
						isBinary = isBinary -- 1818
					} -- 1818
				end -- 1817
			end -- 1812
		end -- 1812
	end -- 1812
	return { -- 1811
		success = false, -- 1811
		message = "failed to stat" -- 1811
	} -- 1811
end) -- 1811
HttpServer:post("/new", function(req) -- 1820
	do -- 1821
		local _type_0 = type(req) -- 1821
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1821
		if _tab_0 then -- 1821
			local path -- 1821
			do -- 1821
				local _obj_0 = req.body -- 1821
				local _type_1 = type(_obj_0) -- 1821
				if "table" == _type_1 or "userdata" == _type_1 then -- 1821
					path = _obj_0.path -- 1821
				end -- 1821
			end -- 1821
			local content -- 1821
			do -- 1821
				local _obj_0 = req.body -- 1821
				local _type_1 = type(_obj_0) -- 1821
				if "table" == _type_1 or "userdata" == _type_1 then -- 1821
					content = _obj_0.content -- 1821
				end -- 1821
			end -- 1821
			local folder -- 1821
			do -- 1821
				local _obj_0 = req.body -- 1821
				local _type_1 = type(_obj_0) -- 1821
				if "table" == _type_1 or "userdata" == _type_1 then -- 1821
					folder = _obj_0.folder -- 1821
				end -- 1821
			end -- 1821
			if path ~= nil and content ~= nil and folder ~= nil then -- 1821
				if Content:exist(path) then -- 1822
					return { -- 1823
						success = false, -- 1823
						message = "TargetExisted" -- 1823
					} -- 1823
				end -- 1822
				local parent = Path:getPath(path) -- 1824
				local files = Content:getFiles(parent) -- 1825
				if folder then -- 1826
					local name = Path:getFilename(path):lower() -- 1827
					for _index_0 = 1, #files do -- 1828
						local file = files[_index_0] -- 1828
						if name == Path:getFilename(file):lower() then -- 1829
							return { -- 1830
								success = false, -- 1830
								message = "TargetExisted" -- 1830
							} -- 1830
						end -- 1829
					end -- 1828
					if Content:mkdir(path) then -- 1831
						return { -- 1832
							success = true -- 1832
						} -- 1832
					end -- 1831
				else -- 1834
					local name = Path:getName(path):lower() -- 1834
					local targetExt = Path:getExt(path) -- 1835
					for _index_0 = 1, #files do -- 1836
						local file = files[_index_0] -- 1836
						if name == Path:getName(file):lower() then -- 1837
							local ext = Path:getExt(file) -- 1838
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1839
								goto _continue_0 -- 1840
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1841
								goto _continue_0 -- 1842
							end -- 1839
							return { -- 1843
								success = false, -- 1843
								message = "SourceExisted" -- 1843
							} -- 1843
						end -- 1837
						::_continue_0:: -- 1837
					end -- 1836
					if Content:save(path, content) then -- 1844
						return { -- 1845
							success = true -- 1845
						} -- 1845
					end -- 1844
				end -- 1826
			end -- 1821
		end -- 1821
	end -- 1821
	return { -- 1820
		success = false, -- 1820
		message = "Failed" -- 1820
	} -- 1820
end) -- 1820
local deleteAsset -- 1847
deleteAsset = function(path) -- 1847
	if not Content:exist(path) then -- 1848
		return false -- 1848
	end -- 1848
	local projectRoot -- 1849
	if Content:isdir(path) and isProjectRootDir(path) then -- 1849
		projectRoot = path -- 1849
	else -- 1849
		projectRoot = nil -- 1849
	end -- 1849
	local parent = Path:getPath(path) -- 1850
	local files = Content:getFiles(parent) -- 1851
	local name = Path:getName(path):lower() -- 1852
	local ext = Path:getExt(path) -- 1853
	for _index_0 = 1, #files do -- 1854
		local file = files[_index_0] -- 1854
		if name == Path:getName(file):lower() then -- 1855
			local _exp_0 = Path:getExt(file) -- 1856
			if "tl" == _exp_0 then -- 1856
				if ("vs" == ext) then -- 1856
					Content:remove(Path(parent, file)) -- 1857
				end -- 1856
			elseif "lua" == _exp_0 then -- 1858
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1858
					Content:remove(Path(parent, file)) -- 1859
				end -- 1858
			end -- 1856
		end -- 1855
	end -- 1854
	if Content:remove(path) then -- 1860
		if projectRoot then -- 1861
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1862
		end -- 1861
		return true -- 1863
	end -- 1860
	return false -- 1864
end -- 1847
local moveAsset -- 1866
moveAsset = function(old, new) -- 1866
	if not (Content:exist(old) and not Content:exist(new)) then -- 1867
		return false -- 1867
	end -- 1867
	local renamedDir = Content:isdir(old) -- 1868
	local parent = Path:getPath(new) -- 1869
	local files = Content:getFiles(parent) -- 1870
	if renamedDir then -- 1871
		local name = Path:getFilename(new):lower() -- 1872
		for _index_0 = 1, #files do -- 1873
			local file = files[_index_0] -- 1873
			if name == Path:getFilename(file):lower() then -- 1874
				return false -- 1875
			end -- 1874
		end -- 1873
	else -- 1877
		local name = Path:getName(new):lower() -- 1877
		local ext = Path:getExt(new) -- 1878
		for _index_0 = 1, #files do -- 1879
			local file = files[_index_0] -- 1879
			if name == Path:getName(file):lower() then -- 1880
				local fileExt = Path:getExt(file) -- 1881
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1882
					goto _continue_0 -- 1883
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1884
					goto _continue_0 -- 1885
				end -- 1882
				return false -- 1886
			end -- 1880
			::_continue_0:: -- 1880
		end -- 1879
	end -- 1871
	if not Content:move(old, new) then -- 1887
		return false -- 1887
	end -- 1887
	if renamedDir then -- 1888
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1889
	end -- 1888
	local newParent = Path:getPath(new) -- 1890
	parent = Path:getPath(old) -- 1891
	files = Content:getFiles(parent) -- 1892
	local newName = Path:getName(new) -- 1893
	local oldName = Path:getName(old) -- 1894
	local name = oldName:lower() -- 1895
	local ext = Path:getExt(old) -- 1896
	for _index_0 = 1, #files do -- 1897
		local file = files[_index_0] -- 1897
		if name == Path:getName(file):lower() then -- 1898
			local _exp_0 = Path:getExt(file) -- 1899
			if "tl" == _exp_0 then -- 1899
				if ("vs" == ext) then -- 1899
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1900
				end -- 1899
			elseif "lua" == _exp_0 then -- 1901
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1901
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1902
				end -- 1901
			end -- 1899
		end -- 1898
	end -- 1897
	return true -- 1903
end -- 1866
HttpServer:post("/delete", function(req) -- 1905
	do -- 1906
		local _type_0 = type(req) -- 1906
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1906
		if _tab_0 then -- 1906
			local path -- 1906
			do -- 1906
				local _obj_0 = req.body -- 1906
				local _type_1 = type(_obj_0) -- 1906
				if "table" == _type_1 or "userdata" == _type_1 then -- 1906
					path = _obj_0.path -- 1906
				end -- 1906
			end -- 1906
			if path ~= nil then -- 1906
				if isIDEWebViewProfilePath(path, true) then -- 1907
					return { -- 1907
						success = false, -- 1907
						message = "Cannot delete the IDE WebView2 data directory" -- 1907
					} -- 1907
				end -- 1907
				if deleteAsset(path) then -- 1908
					return { -- 1908
						success = true -- 1908
					} -- 1908
				end -- 1908
			end -- 1906
		end -- 1906
	end -- 1906
	return { -- 1905
		success = false -- 1905
	} -- 1905
end) -- 1905
HttpServer:post("/rename", function(req) -- 1910
	do -- 1911
		local _type_0 = type(req) -- 1911
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1911
		if _tab_0 then -- 1911
			local old -- 1911
			do -- 1911
				local _obj_0 = req.body -- 1911
				local _type_1 = type(_obj_0) -- 1911
				if "table" == _type_1 or "userdata" == _type_1 then -- 1911
					old = _obj_0.old -- 1911
				end -- 1911
			end -- 1911
			local new -- 1911
			do -- 1911
				local _obj_0 = req.body -- 1911
				local _type_1 = type(_obj_0) -- 1911
				if "table" == _type_1 or "userdata" == _type_1 then -- 1911
					new = _obj_0.new -- 1911
				end -- 1911
			end -- 1911
			if old ~= nil and new ~= nil then -- 1911
				if moveAsset(old, new) then -- 1912
					return { -- 1912
						success = true -- 1912
					} -- 1912
				end -- 1912
			end -- 1911
		end -- 1911
	end -- 1911
	return { -- 1910
		success = false -- 1910
	} -- 1910
end) -- 1910
local normalizeAssetPaths -- 1914
normalizeAssetPaths = function(paths) -- 1914
	if not (type(paths) == "table") then -- 1915
		return nil -- 1915
	end -- 1915
	local unique = { } -- 1916
	local candidates = { } -- 1917
	for _index_0 = 1, #paths do -- 1918
		local path = paths[_index_0] -- 1918
		if not (type(path) == "string") then -- 1919
			return nil -- 1919
		end -- 1919
		local relative = relativeToRoot(path, Content.writablePath) -- 1920
		if relative == nil or relative == "" or not Content:exist(path) then -- 1921
			return nil -- 1921
		end -- 1921
		if not unique[path] then -- 1922
			unique[path] = true -- 1923
			candidates[#candidates + 1] = path -- 1924
		end -- 1922
	end -- 1918
	table.sort(candidates, function(a, b) -- 1925
		return #a < #b -- 1925
	end) -- 1925
	local result = { } -- 1926
	for _index_0 = 1, #candidates do -- 1927
		local path = candidates[_index_0] -- 1927
		local contained = false -- 1928
		for _index_1 = 1, #result do -- 1929
			local parent = result[_index_1] -- 1929
			if relativeToRoot(path, parent) ~= nil then -- 1930
				contained = true -- 1931
				break -- 1932
			end -- 1930
		end -- 1929
		if not contained then -- 1933
			result[#result + 1] = path -- 1933
		end -- 1933
	end -- 1927
	return result -- 1934
end -- 1914
HttpServer:postSchedule("/assets/batch", function(req) -- 1936
	do -- 1937
		local _type_0 = type(req) -- 1937
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1937
		if _tab_0 then -- 1937
			local operation -- 1937
			do -- 1937
				local _obj_0 = req.body -- 1937
				local _type_1 = type(_obj_0) -- 1937
				if "table" == _type_1 or "userdata" == _type_1 then -- 1937
					operation = _obj_0.operation -- 1937
				end -- 1937
			end -- 1937
			local sources -- 1937
			do -- 1937
				local _obj_0 = req.body -- 1937
				local _type_1 = type(_obj_0) -- 1937
				if "table" == _type_1 or "userdata" == _type_1 then -- 1937
					sources = _obj_0.sources -- 1937
				end -- 1937
			end -- 1937
			if operation ~= nil and sources ~= nil then -- 1937
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1938
					return { -- 1938
						success = false, -- 1938
						message = "invalid operation" -- 1938
					} -- 1938
				end -- 1938
				sources = normalizeAssetPaths(sources) -- 1939
				if not (sources and #sources > 0) then -- 1940
					return { -- 1940
						success = false, -- 1940
						message = "invalid sources" -- 1940
					} -- 1940
				end -- 1940
				if operation == "delete" then -- 1941
					for _index_0 = 1, #sources do -- 1942
						local source = sources[_index_0] -- 1942
						if isIDEWebViewProfilePath(source, true) then -- 1943
							return { -- 1943
								success = false, -- 1943
								message = "Cannot delete the IDE WebView2 data directory" -- 1943
							} -- 1943
						end -- 1943
					end -- 1942
				end -- 1941
				local target = req.body.target -- 1944
				local destinations = { } -- 1945
				if operation ~= "delete" then -- 1946
					if not (type(target) == "string") then -- 1947
						return { -- 1947
							success = false, -- 1947
							message = "invalid target" -- 1947
						} -- 1947
					end -- 1947
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1948
					if targetRelative == nil then -- 1949
						return { -- 1949
							success = false, -- 1949
							message = "invalid target" -- 1949
						} -- 1949
					end -- 1949
					if not (Content:exist(target) and Content:isdir(target)) then -- 1950
						return { -- 1950
							success = false, -- 1950
							message = "invalid target" -- 1950
						} -- 1950
					end -- 1950
					for _index_0 = 1, #sources do -- 1951
						local source = sources[_index_0] -- 1951
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1952
							return { -- 1953
								success = false, -- 1953
								message = "target inside source" -- 1953
							} -- 1953
						end -- 1952
						local destination = Path(target, Path:getFilename(source)) -- 1954
						if Content:exist(destination) then -- 1955
							return { -- 1955
								success = false, -- 1955
								message = "target existed" -- 1955
							} -- 1955
						end -- 1955
						if destinations[destination] then -- 1956
							return { -- 1956
								success = false, -- 1956
								message = "duplicate target" -- 1956
							} -- 1956
						end -- 1956
						destinations[destination] = true -- 1957
					end -- 1951
				end -- 1946
				local changes = { } -- 1958
				local affectedSet = { } -- 1959
				local affectedDirectories = { } -- 1960
				local addAffected -- 1961
				addAffected = function(dir) -- 1961
					if affectedSet[dir] then -- 1962
						return -- 1962
					end -- 1962
					affectedSet[dir] = true -- 1963
					affectedDirectories[#affectedDirectories + 1] = dir -- 1964
				end -- 1961
				if operation ~= "delete" then -- 1965
					addAffected(target) -- 1965
				end -- 1965
				for _index_0 = 1, #sources do -- 1966
					local source = sources[_index_0] -- 1966
					addAffected(Path:getPath(source)) -- 1967
					if operation == "delete" then -- 1968
						if not deleteAsset(source) then -- 1969
							return { -- 1969
								success = false, -- 1969
								message = "delete failed", -- 1969
								changes = changes, -- 1969
								affectedDirectories = affectedDirectories -- 1969
							} -- 1969
						end -- 1969
						changes[#changes + 1] = { -- 1970
							old = source -- 1970
						} -- 1970
					else -- 1972
						local destination = Path(target, Path:getFilename(source)) -- 1972
						local ok -- 1973
						if operation == "copy" then -- 1973
							ok = Content:copyAsync(source, destination) -- 1974
						else -- 1976
							ok = moveAsset(source, destination) -- 1976
						end -- 1973
						if not ok then -- 1977
							return { -- 1977
								success = false, -- 1977
								message = operation .. " failed", -- 1977
								changes = changes, -- 1977
								affectedDirectories = affectedDirectories -- 1977
							} -- 1977
						end -- 1977
						changes[#changes + 1] = { -- 1978
							old = source, -- 1978
							new = destination -- 1978
						} -- 1978
					end -- 1968
				end -- 1966
				return { -- 1979
					success = true, -- 1979
					changes = changes, -- 1979
					affectedDirectories = affectedDirectories -- 1979
				} -- 1979
			end -- 1937
		end -- 1937
	end -- 1937
	return { -- 1936
		success = false, -- 1936
		message = "invalid request" -- 1936
	} -- 1936
end) -- 1936
local projectFallbackPaths -- 1981
projectFallbackPaths = function(projectRoot, projFile) -- 1981
	local paths, seen = { }, { } -- 1982
	local add -- 1983
	add = function(dir) -- 1983
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1984
			seen[dir] = true -- 1985
			paths[#paths + 1] = dir -- 1986
		end -- 1984
	end -- 1983
	local addRoot -- 1987
	addRoot = function(root) -- 1987
		local roots = GetProjectSearchPaths(root) -- 1988
		for index = #roots, 1, -1 do -- 1989
			add(roots[index]) -- 1990
		end -- 1989
	end -- 1987
	addRoot(projectRoot) -- 1991
	if projFile and projFile ~= "" then -- 1992
		local projDir = getProjectDirFromFile(projFile) -- 1993
		if projDir then -- 1993
			addRoot(projDir) -- 1994
		else -- 1996
			add(Path:getPath(projFile)) -- 1996
		end -- 1993
	end -- 1992
	return paths -- 1997
end -- 1981
local withProjectSearchPaths -- 1999
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1999
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 2000
	if not (#fallbackPaths > 0) then -- 2001
		return fn() -- 2001
	end -- 2001
	local searchPaths = Content.searchPaths -- 2002
	for _index_0 = 1, #fallbackPaths do -- 2003
		local dir = fallbackPaths[_index_0] -- 2003
		Content:addSearchPath(dir) -- 2003
	end -- 2003
	local _ <close> = setmetatable({ }, { -- 2004
		__close = function() -- 2004
			Content.searchPaths = searchPaths -- 2004
		end -- 2004
	}) -- 2004
	return fn() -- 2005
end -- 1999
HttpServer:post("/exist", function(req) -- 2006
	do -- 2007
		local _type_0 = type(req) -- 2007
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2007
		if _tab_0 then -- 2007
			local file -- 2007
			do -- 2007
				local _obj_0 = req.body -- 2007
				local _type_1 = type(_obj_0) -- 2007
				if "table" == _type_1 or "userdata" == _type_1 then -- 2007
					file = _obj_0.file -- 2007
				end -- 2007
			end -- 2007
			if file ~= nil then -- 2007
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 2008
					return { -- 2009
						success = Content:exist(file) -- 2009
					} -- 2009
				end) -- 2008
			end -- 2007
		end -- 2007
	end -- 2007
	return { -- 2006
		success = false -- 2006
	} -- 2006
end) -- 2006
HttpServer:postSchedule("/read", function(req) -- 2010
	do -- 2011
		local _type_0 = type(req) -- 2011
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2011
		if _tab_0 then -- 2011
			local path -- 2011
			do -- 2011
				local _obj_0 = req.body -- 2011
				local _type_1 = type(_obj_0) -- 2011
				if "table" == _type_1 or "userdata" == _type_1 then -- 2011
					path = _obj_0.path -- 2011
				end -- 2011
			end -- 2011
			if path ~= nil then -- 2011
				local readFile -- 2012
				readFile = function() -- 2012
					if Content:exist(path) and not Content:isdir(path) then -- 2013
						local content = Content:loadAsync(path) -- 2014
						if content then -- 2014
							return { -- 2015
								content = content, -- 2015
								success = true, -- 2015
								fullPath = Content:getFullPath(path) -- 2015
							} -- 2015
						end -- 2014
					end -- 2013
					return nil -- 2012
				end -- 2012
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2016
				if result then -- 2016
					return result -- 2016
				end -- 2016
			end -- 2011
		end -- 2011
	end -- 2011
	return { -- 2010
		success = false -- 2010
	} -- 2010
end) -- 2010
local agentDocLanguage -- 2018
agentDocLanguage = function(language) -- 2018
	if language == "zh-Hans" then -- 2019
		return "zh" -- 2019
	else -- 2019
		return "en" -- 2019
	end -- 2019
end -- 2018
HttpServer:postSchedule("/doc/search", function(req) -- 2021
	local body = req.body or { } -- 2022
	local language = body.docLanguage -- 2023
	if not (("en" == language or "zh-Hans" == language)) then -- 2024
		return { -- 2024
			success = false, -- 2024
			message = "unsupported doc language" -- 2024
		} -- 2024
	end -- 2024
	local docType = body.docType -- 2025
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2026
		return { -- 2026
			success = false, -- 2026
			message = "unsupported doc type" -- 2026
		} -- 2026
	end -- 2026
	local codeLanguage = body.programmingLanguage -- 2027
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2028
		return { -- 2028
			success = false, -- 2028
			message = "unsupported programming language" -- 2028
		} -- 2028
	end -- 2028
	if not body.pattern then -- 2029
		return { -- 2029
			success = false, -- 2029
			message = "missing pattern" -- 2029
		} -- 2029
	end -- 2029
	local result = nil -- 2030
	AgentTools.searchDoraDocHttp({ -- 2032
		pattern = body.pattern, -- 2032
		docLanguage = agentDocLanguage(language), -- 2033
		docType = docType, -- 2034
		programmingLanguage = codeLanguage, -- 2035
		limit = body.limit, -- 2036
		useRegex = body.useRegex, -- 2037
		caseSensitive = body.caseSensitive, -- 2038
		includeContent = body.includeContent, -- 2039
		contentWindow = body.contentWindow -- 2040
	}, function(res) -- 2041
		result = res -- 2042
	end) -- 2031
	wait(function() -- 2043
		return result ~= nil -- 2043
	end) -- 2043
	if result and result.success then -- 2044
		result.docLanguage = language -- 2045
	end -- 2044
	if result then -- 2046
		return result -- 2047
	else -- 2049
		return { -- 2049
			success = false, -- 2049
			message = "doc search failed" -- 2049
		} -- 2049
	end -- 2046
	return { -- 2021
		success = false, -- 2021
		message = "invalid call" -- 2021
	} -- 2021
end) -- 2021
HttpServer:postSchedule("/doc/read", function(req) -- 2051
	local body = req.body or { } -- 2052
	local language = body.docLanguage -- 2053
	if not (("en" == language or "zh-Hans" == language)) then -- 2054
		return { -- 2054
			success = false, -- 2054
			message = "unsupported doc language" -- 2054
		} -- 2054
	end -- 2054
	if not body.file then -- 2055
		return { -- 2055
			success = false, -- 2055
			message = "missing file" -- 2055
		} -- 2055
	end -- 2055
	local result = AgentTools.readDoraDoc({ -- 2057
		docLanguage = agentDocLanguage(language), -- 2057
		file = body.file, -- 2058
		startLine = body.startLine, -- 2059
		endLine = body.endLine -- 2060
	}) -- 2056
	if result and result.success then -- 2061
		result.docLanguage = language -- 2062
	end -- 2061
	return result -- 2063
end) -- 2051
local readSyncFile -- 2065
readSyncFile = function(req) -- 2065
	do -- 2066
		local _type_0 = type(req) -- 2066
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2066
		if _tab_0 then -- 2066
			local params = req.params -- 2066
			if params ~= nil then -- 2066
				local path = params.path -- 2067
				if not (type(path) == "string" and path ~= "") then -- 2068
					return { -- 2068
						success = false, -- 2068
						message = "invalid path" -- 2068
					} -- 2068
				end -- 2068
				local exts -- 2069
				if params.exts then -- 2069
					local _accum_0 = { } -- 2070
					local _len_0 = 1 -- 2070
					for ext in params.exts:gmatch("[^|]*") do -- 2070
						_accum_0[_len_0] = ext -- 2070
						_len_0 = _len_0 + 1 -- 2070
					end -- 2070
					exts = _accum_0 -- 2070
				else -- 2071
					exts = { -- 2071
						"" -- 2071
					} -- 2071
				end -- 2069
				local readFileAt -- 2072
				readFileAt = function(targetPath) -- 2072
					if Content:exist(targetPath) then -- 2073
						local content = Content:load(targetPath) -- 2074
						if content then -- 2074
							return { -- 2075
								content = content, -- 2075
								success = true, -- 2075
								fullPath = Content:getFullPath(targetPath) -- 2075
							} -- 2075
						end -- 2074
					end -- 2073
					return nil -- 2072
				end -- 2072
				local readFile -- 2076
				readFile = function(fallbackPaths) -- 2076
					for _index_0 = 1, #exts do -- 2077
						local ext = exts[_index_0] -- 2077
						local targetPath = path .. ext -- 2078
						if not Content:isAbsolutePath(targetPath) then -- 2079
							for _index_1 = 1, #fallbackPaths do -- 2080
								local fallback = fallbackPaths[_index_1] -- 2080
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2081
								if fallbackResult then -- 2081
									return fallbackResult -- 2082
								end -- 2081
							end -- 2080
						end -- 2079
						local fileResult = readFileAt(targetPath) -- 2083
						if fileResult then -- 2083
							return fileResult -- 2084
						end -- 2083
					end -- 2077
					return nil -- 2076
				end -- 2076
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2085
				if readResult then -- 2085
					return readResult -- 2086
				end -- 2085
			end -- 2066
		end -- 2066
	end -- 2066
	return { -- 2065
		success = false -- 2065
	} -- 2065
end -- 2065
HttpServer:get("/read-sync", readSyncFile) -- 2088
HttpServer:post("/read-sync", function(req) -- 2089
	return readSyncFile({ -- 2089
		params = req.body -- 2089
	}) -- 2089
end) -- 2089
local addGeneratedSourceHeader -- 2091
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2091
	if preserveTIC80 == nil then -- 2091
		preserveTIC80 = false -- 2091
	end -- 2091
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2092
	if preserveTIC80 then -- 2093
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2094
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2095
		end -- 2094
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2096
	end -- 2093
	return tostring(header) .. "\n" .. tostring(codes) -- 2097
end -- 2091
local compileFileAsync -- 2099
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2099
	if projectRoot == nil then -- 2099
		projectRoot = nil -- 2099
	end -- 2099
	local file = inputFile -- 2100
	local searchPath -- 2101
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2101
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2102
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2105
	elseif not Content:isAbsolutePath(inputFile) then -- 2106
		searchPath = "" -- 2107
	else -- 2108
		local dir = getProjectDirFromFile(inputFile) -- 2108
		if dir then -- 2108
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2109
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2113
		else -- 2115
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2115
			searchPath = "" -- 2118
		end -- 2108
	end -- 2101
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2119
	local yueext = yue.options.extension -- 2120
	local resultCodes = nil -- 2121
	local resultError = nil -- 2122
	do -- 2123
		local _exp_0 = Path:getExt(inputFile) -- 2123
		if yueext == _exp_0 then -- 2123
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2124
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2125
				if not codes then -- 2126
					resultError = err -- 2127
					return -- 2128
				end -- 2126
				local extraGlobal -- 2129
				if isTIC80 then -- 2129
					extraGlobal = tic80APIs -- 2129
				else -- 2129
					extraGlobal = nil -- 2129
				end -- 2129
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2130
				if not success then -- 2131
					local diagnostics -- 2132
					do -- 2132
						local _accum_0 = { } -- 2132
						local _len_0 = 1 -- 2132
						for _index_0 = 1, #message do -- 2132
							local _des_0 = message[_index_0] -- 2132
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2132
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2133
							_len_0 = _len_0 + 1 -- 2133
						end -- 2132
						diagnostics = _accum_0 -- 2132
					end -- 2132
					resultError = table.concat(diagnostics, "\n") -- 2134
					return -- 2135
				end -- 2131
				if codes == "" then -- 2136
					resultCodes = "" -- 2137
					return nil -- 2138
				end -- 2136
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2139
				return resultCodes -- 2140
			end, function(success) -- 2125
				if not success then -- 2141
					if resultCodes == nil then -- 2142
						resultCodes = false -- 2143
					elseif resultCodes ~= "" then -- 2144
						resultCodes = false -- 2145
						resultError = "failed to save " .. tostring(outputFile) -- 2146
					end -- 2142
				end -- 2141
			end) -- 2125
		elseif "tl" == _exp_0 then -- 2147
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2148
			if isTIC80 then -- 2149
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2150
			end -- 2149
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2151
			if codes then -- 2152
				if isTIC80 then -- 2153
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2154
				end -- 2153
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2155
				if not Content:saveAsync(outputFile, resultCodes) then -- 2156
					resultCodes = false -- 2157
					resultError = "failed to save " .. tostring(outputFile) -- 2158
				end -- 2156
			else -- 2160
				resultCodes = false -- 2160
				resultError = err -- 2161
			end -- 2152
		elseif "xml" == _exp_0 then -- 2162
			local codes, err = xml.tolua(sourceCodes) -- 2163
			if codes then -- 2164
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2165
				if not Content:saveAsync(outputFile, resultCodes) then -- 2166
					resultCodes = false -- 2167
					resultError = "failed to save " .. tostring(outputFile) -- 2168
				end -- 2166
			else -- 2170
				resultCodes = false -- 2170
				resultError = err -- 2171
			end -- 2164
		end -- 2123
	end -- 2123
	wait(function() -- 2172
		return resultCodes ~= nil -- 2172
	end) -- 2172
	if resultCodes then -- 2173
		return resultCodes -- 2174
	else -- 2176
		return nil, resultError -- 2176
	end -- 2173
	return nil -- 2099
end -- 2099
HttpServer:postSchedule("/write", function(req) -- 2178
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2179
	local buildSucceeded = false -- 2180
	local _ <close> = setmetatable({ }, { -- 2181
		__close = function() -- 2181
			return finishUpdate(buildSucceeded) -- 2181
		end -- 2181
	}) -- 2181
	do -- 2182
		local _type_0 = type(req) -- 2182
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2182
		if _tab_0 then -- 2182
			local path -- 2182
			do -- 2182
				local _obj_0 = req.body -- 2182
				local _type_1 = type(_obj_0) -- 2182
				if "table" == _type_1 or "userdata" == _type_1 then -- 2182
					path = _obj_0.path -- 2182
				end -- 2182
			end -- 2182
			local content -- 2182
			do -- 2182
				local _obj_0 = req.body -- 2182
				local _type_1 = type(_obj_0) -- 2182
				if "table" == _type_1 or "userdata" == _type_1 then -- 2182
					content = _obj_0.content -- 2182
				end -- 2182
			end -- 2182
			if path ~= nil and content ~= nil then -- 2182
				if Content:saveAsync(path, content) then -- 2183
					do -- 2184
						local _exp_0 = Path:getExt(path) -- 2184
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2184
							if '' == Path:getExt(Path:getName(path)) then -- 2185
								local resultCodes = compileFileAsync(path, content) -- 2186
								buildSucceeded = resultCodes ~= nil -- 2187
								return { -- 2188
									success = true, -- 2188
									resultCodes = resultCodes -- 2188
								} -- 2188
							end -- 2185
						end -- 2184
					end -- 2184
					buildSucceeded = true -- 2189
					return { -- 2190
						success = true -- 2190
					} -- 2190
				end -- 2183
			end -- 2182
		end -- 2182
	end -- 2182
	return { -- 2178
		success = false -- 2178
	} -- 2178
end) -- 2178
local getWaProjectDirFromFile = nil -- 2192
HttpServer:postSchedule("/build", function(req) -- 2194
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
			if path ~= nil then -- 2198
				local projectRoot = req.body.projectRoot -- 2199
				if Content:isdir(path) then -- 2200
					local projDir = getWaProjectDirFromFile(path) -- 2201
					if projDir then -- 2201
						local message = Wasm:buildWaAsync(projDir) -- 2202
						if message == "" then -- 2203
							return { -- 2204
								success = true -- 2204
							} -- 2204
						else -- 2206
							return { -- 2206
								success = false, -- 2206
								message = message -- 2206
							} -- 2206
						end -- 2203
					end -- 2201
				end -- 2200
				local _exp_0 = Path:getExt(path) -- 2207
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2208
					local content = Content:loadAsync(path) -- 2209
					if content then -- 2209
						local result = godotCheckAsync(path, content, false) -- 2210
						buildSucceeded = result.success and not result.skipped -- 2211
						return { -- 2212
							success = buildSucceeded, -- 2212
							resultCodes = "", -- 2212
							info = result.info -- 2212
						} -- 2212
					end -- 2209
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2213
					if '' == Path:getExt(Path:getName(path)) then -- 2214
						local content = Content:loadAsync(path) -- 2215
						if content then -- 2215
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2216
							if resultCodes then -- 2217
								buildSucceeded = true -- 2218
								return { -- 2219
									success = true, -- 2219
									resultCodes = resultCodes -- 2219
								} -- 2219
							end -- 2217
							return { -- 2220
								success = false, -- 2220
								message = compileError or "Compilation failed" -- 2220
							} -- 2220
						end -- 2215
					end -- 2214
				elseif "wa" == _exp_0 then -- 2221
					local projDir = getWaProjectDirFromFile(path) -- 2222
					if projDir then -- 2222
						local message = Wasm:buildWaAsync(projDir) -- 2223
						if message == "" then -- 2224
							return { -- 2225
								success = true -- 2225
							} -- 2225
						else -- 2227
							return { -- 2227
								success = false, -- 2227
								message = message -- 2227
							} -- 2227
						end -- 2224
					else -- 2229
						return { -- 2229
							success = false, -- 2229
							message = 'Wa file needs a project' -- 2229
						} -- 2229
					end -- 2222
				end -- 2207
			end -- 2198
		end -- 2198
	end -- 2198
	return { -- 2194
		success = false -- 2194
	} -- 2194
end) -- 2194
local extentionLevels = { -- 2232
	vs = 2, -- 2232
	bl = 2, -- 2233
	ts = 1, -- 2234
	tsx = 1, -- 2235
	tl = 1, -- 2236
	yue = 1, -- 2237
	xml = 1, -- 2238
	lua = 0 -- 2239
} -- 2231
local visitAssets -- 2241
visitAssets = function(path, workspace, builtin, recursive) -- 2241
	if recursive == nil then -- 2241
		recursive = true -- 2241
	end -- 2241
	local children = nil -- 2242
	local dirs = Content:getDirs(path) -- 2243
	for _index_0 = 1, #dirs do -- 2244
		local dir = dirs[_index_0] -- 2244
		local dirPath = Path(path, dir) -- 2245
		if workspace then -- 2246
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2247
				goto _continue_0 -- 2248
			end -- 2247
			if isIDEWebViewProfilePath(dirPath) then -- 2249
				goto _continue_0 -- 2249
			end -- 2249
		elseif dir == ".git" or dir == ".godot" then -- 2250
			goto _continue_0 -- 2251
		end -- 2246
		if not children then -- 2252
			children = { } -- 2252
		end -- 2252
		if recursive then -- 2253
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2254
		else -- 2256
			children[#children + 1] = { -- 2257
				key = dirPath, -- 2257
				dir = true, -- 2258
				title = dir, -- 2259
				builtin = builtin, -- 2260
				isLeaf = false -- 2261
			} -- 2256
		end -- 2253
		::_continue_0:: -- 2245
	end -- 2244
	local files = Content:getFiles(path) -- 2263
	local names = { } -- 2264
	for _index_0 = 1, #files do -- 2265
		local file = files[_index_0] -- 2265
		if (".DS_Store" == file) then -- 2266
			goto _continue_1 -- 2267
		end -- 2266
		local ext = Path:getExt(file) -- 2268
		if not extentionLevels[ext] then -- 2269
			names[file] = "" -- 2270
			goto _continue_1 -- 2271
		end -- 2269
		local name = Path:getName(file) -- 2272
		ext = names[name] -- 2273
		if ext then -- 2273
			local lv1 -- 2274
			do -- 2274
				local _exp_0 = extentionLevels[ext] -- 2274
				if _exp_0 ~= nil then -- 2274
					lv1 = _exp_0 -- 2274
				else -- 2274
					lv1 = -1 -- 2274
				end -- 2274
			end -- 2274
			ext = Path:getExt(file) -- 2275
			local lv2 -- 2276
			do -- 2276
				local _exp_0 = extentionLevels[ext] -- 2276
				if _exp_0 ~= nil then -- 2276
					lv2 = _exp_0 -- 2276
				else -- 2276
					lv2 = -1 -- 2276
				end -- 2276
			end -- 2276
			if lv2 > lv1 then -- 2277
				names[name] = ext -- 2278
			elseif lv2 == lv1 then -- 2279
				names[name .. '.' .. ext] = "" -- 2280
			end -- 2277
		else -- 2282
			ext = Path:getExt(file) -- 2282
			if not extentionLevels[ext] then -- 2283
				names[file] = "" -- 2284
			else -- 2286
				names[name] = ext -- 2286
			end -- 2283
		end -- 2273
		::_continue_1:: -- 2266
	end -- 2265
	do -- 2287
		local _accum_0 = { } -- 2287
		local _len_0 = 1 -- 2287
		for name, ext in pairs(names) do -- 2287
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2287
			_len_0 = _len_0 + 1 -- 2287
		end -- 2287
		files = _accum_0 -- 2287
	end -- 2287
	for _index_0 = 1, #files do -- 2288
		local file = files[_index_0] -- 2288
		if not children then -- 2289
			children = { } -- 2289
		end -- 2289
		children[#children + 1] = { -- 2291
			key = Path(path, file), -- 2291
			dir = false, -- 2292
			title = file, -- 2293
			builtin = builtin -- 2294
		} -- 2290
	end -- 2288
	if children then -- 2296
		table.sort(children, function(a, b) -- 2297
			if a.dir == b.dir then -- 2298
				return a.title < b.title -- 2299
			else -- 2301
				return a.dir -- 2301
			end -- 2298
		end) -- 2297
	end -- 2296
	return { -- 2303
		key = path, -- 2303
		dir = true, -- 2304
		title = Path:getFilename(path), -- 2305
		builtin = builtin, -- 2306
		isLeaf = not children, -- 2307
		children = children -- 2308
	} -- 2302
end -- 2241
HttpServer:post("/assets/children", function(req) -- 2311
	do -- 2312
		local _type_0 = type(req) -- 2312
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2312
		if _tab_0 then -- 2312
			local path -- 2312
			do -- 2312
				local _obj_0 = req.body -- 2312
				local _type_1 = type(_obj_0) -- 2312
				if "table" == _type_1 or "userdata" == _type_1 then -- 2312
					path = _obj_0.path -- 2312
				end -- 2312
			end -- 2312
			if path ~= nil then -- 2312
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2313
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2314
					return { -- 2314
						success = false -- 2314
					} -- 2314
				end -- 2314
				if workspace and isIDEWebViewProfilePath(path) then -- 2315
					return { -- 2315
						success = false -- 2315
					} -- 2315
				end -- 2315
				local node = visitAssets(path, workspace, builtin, false) -- 2316
				return { -- 2317
					success = true, -- 2317
					children = node.children or { } -- 2317
				} -- 2317
			end -- 2312
		end -- 2312
	end -- 2312
	return { -- 2311
		success = false -- 2311
	} -- 2311
end) -- 2311
HttpServer:post("/assets/files", function(req) -- 2319
	do -- 2320
		local _type_0 = type(req) -- 2320
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2320
		if _tab_0 then -- 2320
			local path -- 2320
			do -- 2320
				local _obj_0 = req.body -- 2320
				local _type_1 = type(_obj_0) -- 2320
				if "table" == _type_1 or "userdata" == _type_1 then -- 2320
					path = _obj_0.path -- 2320
				end -- 2320
			end -- 2320
			if path ~= nil then -- 2320
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2321
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2322
				if not (workspace or builtin) then -- 2323
					return { -- 2323
						success = false -- 2323
					} -- 2323
				end -- 2323
				if not (Content:exist(path) and Content:isdir(path)) then -- 2324
					return { -- 2324
						success = false -- 2324
					} -- 2324
				end -- 2324
				if workspace and isIDEWebViewProfilePath(path) then -- 2325
					return { -- 2325
						success = false -- 2325
					} -- 2325
				end -- 2325
				local globs = { -- 2326
					"**", -- 2326
					"!**/.DS_Store", -- 2326
					"!**/.godot/**" -- 2326
				} -- 2326
				if workspace then -- 2327
					globs = { -- 2329
						"**", -- 2329
						"!**/.DS_Store", -- 2329
						"!**/.upload/**", -- 2330
						"!**/.download/**", -- 2330
						"!**/.www/**", -- 2331
						"!**/.build/**", -- 2331
						"!**/.git/**", -- 2332
						"!**/.cache/**", -- 2332
						"!**/.godot/**", -- 2333
						"!**/node_modules/**" -- 2334
					} -- 2328
				end -- 2327
				local files -- 2336
				do -- 2336
					local _accum_0 = { } -- 2336
					local _len_0 = 1 -- 2336
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2336
					for _index_0 = 1, #_list_0 do -- 2336
						local file = _list_0[_index_0] -- 2336
						local fullPath = Path(path, file) -- 2337
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2338
							goto _continue_0 -- 2338
						end -- 2338
						_accum_0[_len_0] = fullPath -- 2339
						_len_0 = _len_0 + 1 -- 2337
						::_continue_0:: -- 2337
					end -- 2336
					files = _accum_0 -- 2336
				end -- 2336
				return { -- 2340
					success = true, -- 2340
					files = files -- 2340
				} -- 2340
			end -- 2320
		end -- 2320
	end -- 2320
	return { -- 2319
		success = false -- 2319
	} -- 2319
end) -- 2319
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2384
	local _tab_0 = { -- 2384
		{ -- 2385
			key = Path(Content.assetPath), -- 2385
			dir = true, -- 2386
			builtin = true, -- 2387
			title = zh and "内置资源" or "Built-in", -- 2388
			children = builtinChildren -- 2389
		} -- 2384
	} -- 2391
	local _obj_0 = workspace.children or { } -- 2391
	local _idx_0 = #_tab_0 + 1 -- 2391
	for _index_0 = 1, #_obj_0 do -- 2391
		local _value_0 = _obj_0[_index_0] -- 2391
		_tab_0[_idx_0] = _value_0 -- 2391
		_idx_0 = _idx_0 + 1 -- 2391
	end -- 2391
	return _tab_0 -- 2384
end -- 2384
HttpServer:post("/assets", function(req) -- 2342
	local Entry = require("Script.Dev.Entry") -- 2343
	local engineDev = Entry.getEngineDev() -- 2344
	local workspace -- 2345
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2345
		workspace = { } -- 2346
	else -- 2348
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2348
	end -- 2345
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2349
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2350
	readme.title = zh and "说明文档" or "Readme" -- 2351
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2352
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2353
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2354
	tools.title = zh and "开发工具" or "Tools" -- 2355
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2356
	font.title = zh and "字体" or "Font" -- 2357
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2358
	lib.title = zh and "程序库" or "Lib" -- 2359
	if engineDev then -- 2360
		local _list_0 = lib.children -- 2361
		for _index_0 = 1, #_list_0 do -- 2361
			local child = _list_0[_index_0] -- 2361
			if not (child.title == "Dora") then -- 2362
				goto _continue_0 -- 2362
			end -- 2362
			local title = zh and "zh-Hans" or "en" -- 2363
			do -- 2364
				local _accum_0 = { } -- 2364
				local _len_0 = 1 -- 2364
				local _list_1 = child.children -- 2364
				for _index_1 = 1, #_list_1 do -- 2364
					local c = _list_1[_index_1] -- 2364
					if c.title ~= title then -- 2364
						_accum_0[_len_0] = c -- 2364
						_len_0 = _len_0 + 1 -- 2364
					end -- 2364
				end -- 2364
				child.children = _accum_0 -- 2364
			end -- 2364
			break -- 2365
			::_continue_0:: -- 2362
		end -- 2361
	else -- 2367
		local _accum_0 = { } -- 2367
		local _len_0 = 1 -- 2367
		local _list_0 = lib.children -- 2367
		for _index_0 = 1, #_list_0 do -- 2367
			local child = _list_0[_index_0] -- 2367
			if child.title ~= "Dora" then -- 2367
				_accum_0[_len_0] = child -- 2367
				_len_0 = _len_0 + 1 -- 2367
			end -- 2367
		end -- 2367
		lib.children = _accum_0 -- 2367
	end -- 2360
	local builtinChildren = { -- 2368
		readme, -- 2368
		apiDoc, -- 2368
		tools, -- 2368
		font, -- 2368
		lib -- 2368
	} -- 2368
	if engineDev then -- 2369
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2370
		do -- 2371
			local _obj_0 = dev.children -- 2371
			_obj_0[#_obj_0 + 1] = { -- 2372
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2372
				dir = false, -- 2373
				builtin = true, -- 2374
				title = "init.yue" -- 2375
			} -- 2371
		end -- 2371
		builtinChildren[#builtinChildren + 1] = dev -- 2377
	end -- 2369
	return { -- 2379
		key = Content.writablePath, -- 2379
		dir = true, -- 2380
		root = true, -- 2381
		title = "Assets", -- 2382
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2383
	} -- 2378
end) -- 2342
HttpServer:post("/entry/list", function(req) -- 2395
	local Entry = require("Script.Dev.Entry") -- 2396
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2397
	res.success = true -- 2398
	return res -- 2399
end) -- 2395
HttpServer:post("/run/status", function() -- 2401
	local Entry = require("Script.Dev.Entry") -- 2402
	return Entry.getCurrentEntryStatus() -- 2403
end) -- 2401
local _anon_func_8 = function(explicitEntry) -- 2426
	if explicitEntry ~= nil then -- 2426
		return explicitEntry.kind -- 2426
	end -- 2426
	return nil -- 2426
end -- 2426
local _anon_func_9 = function(doraEntry) -- 2453
	if doraEntry ~= nil then -- 2453
		return doraEntry.root -- 2453
	end -- 2453
	return nil -- 2453
end -- 2453
local _anon_func_10 = function(doraEntry) -- 2458
	if doraEntry ~= nil then -- 2458
		return doraEntry.kind -- 2458
	end -- 2458
	return nil -- 2458
end -- 2458
HttpServer:postSchedule("/run", function(req) -- 2405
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
					local scriptFile -- 2415
					local _list_0 = { -- 2415
						"lua", -- 2415
						"yue", -- 2415
						"tl", -- 2415
						"xml" -- 2415
					} -- 2415
					for _index_0 = 1, #_list_0 do -- 2415
						local ext = _list_0[_index_0] -- 2415
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2416
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2417
							scriptFile = candidate -- 2417
							break -- 2417
						end -- 2417
					end -- 2415
					if scriptFile then -- 2418
						file = scriptFile -- 2419
						isDir = false -- 2420
					else -- 2422
						return { -- 2422
							success = false -- 2422
						} -- 2422
					end -- 2418
				end -- 2413
				local Entry = require("Script.Dev.Entry") -- 2423
				local workDir -- 2424
				local explicitEntry -- 2425
				if not isDir then -- 2425
					explicitEntry = Director:findProjectEntry(file, false) -- 2425
				end -- 2425
				local doraEntry -- 2426
				if _anon_func_8(explicitEntry) == "dora" then -- 2426
					doraEntry = explicitEntry -- 2426
				end -- 2426
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2427
				if explicitGame and Path:getExt(file) == "lua" then -- 2428
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2430
					explicitGame = project and project.file == explicitEntry.file -- 2431
				end -- 2428
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2432
					local projectRoot = req.body.projectRoot -- 2433
					if isDir then -- 2434
						workDir = file -- 2435
					elseif explicitGame and asProj ~= true then -- 2436
						workDir = explicitEntry.root -- 2437
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2438
						workDir = projectRoot -- 2439
					else -- 2441
						workDir = getProjectDirFromFile(file) -- 2441
					end -- 2434
					local project -- 2443
					if explicitGame and asProj ~= true then -- 2443
						project = explicitEntry -- 2443
					else -- 2443
						project = Director:findProjectEntry(workDir or file) -- 2443
					end -- 2443
					if not project then -- 2444
						return { -- 2444
							success = false, -- 2444
							code = "NO_PROJECT_ENTRY", -- 2444
							err = "No supported project entry was found." -- 2444
						} -- 2444
					end -- 2444
					Entry.allClear() -- 2445
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2446
					local success, err = Entry.enterEntryAsync({ -- 2447
						entryName = "Project", -- 2447
						fileName = project.file, -- 2447
						workDir = project.root, -- 2447
						projectRoot = project.root, -- 2447
						projectKind = project.kind, -- 2447
						runKind = "project", -- 2447
						returnToEditor = req.body.returnToEditor == true -- 2447
					}) -- 2447
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2448
						local RunTransition = require("Script.Dev.RunTransition") -- 2449
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2450
					end -- 2448
					return { -- 2451
						success = success, -- 2451
						target = Path:getName(project.root), -- 2451
						err = err -- 2451
					} -- 2451
				else -- 2453
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2453
				end -- 2432
				Entry.allClear() -- 2454
				if doraEntry then -- 2455
					file = doraEntry.file -- 2455
				else -- 2455
					file = Path:replaceExt(file, "") -- 2455
				end -- 2455
				local entry = { -- 2457
					entryName = Path:getName(file), -- 2457
					fileName = file, -- 2458
					projectKind = _anon_func_10(doraEntry), -- 2458
					runKind = "file" -- 2459
				} -- 2456
				if workDir then -- 2460
					entry.workDir = workDir -- 2461
					entry.projectRoot = workDir -- 2462
				end -- 2460
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2463
				local success, err = Entry.enterEntryAsync(entry) -- 2464
				if success and not err and req.body.waitForFrame == true then -- 2465
					local RunTransition = require("Script.Dev.RunTransition") -- 2466
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2467
				end -- 2465
				return { -- 2468
					success = success, -- 2468
					err = err -- 2468
				} -- 2468
			end -- 2406
		end -- 2406
	end -- 2406
	return { -- 2405
		success = false -- 2405
	} -- 2405
end) -- 2405
local _anon_func_11 = function(result) -- 2510
	if result.success then -- 2510
		return nil -- 2510
	else -- 2510
		return "PREVIEW_FAILED" -- 2510
	end -- 2510
end -- 2510
HttpServer:postSchedule("/agent/preview", function(req) -- 2470
	local releaseAgent = AgentHost.acquire() -- 2471
	local _ <close> = setmetatable({ }, { -- 2472
		__close = function() -- 2472
			return releaseAgent() -- 2472
		end -- 2472
	}) -- 2472
	do -- 2473
		local _type_0 = type(req) -- 2473
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2473
		if _tab_0 then -- 2473
			local projectRoot -- 2473
			do -- 2473
				local _obj_0 = req.body -- 2473
				local _type_1 = type(_obj_0) -- 2473
				if "table" == _type_1 or "userdata" == _type_1 then -- 2473
					projectRoot = _obj_0.projectRoot -- 2473
				end -- 2473
			end -- 2473
			if projectRoot ~= nil then -- 2473
				if not getProjectSourceRoot(projectRoot) then -- 2474
					return { -- 2474
						success = false, -- 2474
						code = "INVALID_PROJECT", -- 2474
						message = "projectRoot must be an existing absolute directory" -- 2474
					} -- 2474
				end -- 2474
				local entryFile = req.body.entry or "init.lua" -- 2475
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2476
					return { -- 2476
						success = false, -- 2476
						code = "INVALID_ENTRY", -- 2476
						message = "entry must be a non-empty project-relative path" -- 2476
					} -- 2476
				end -- 2476
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2477
					0.5 -- 2477
				} -- 2477
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2478
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2479
					return { -- 2479
						success = false, -- 2479
						code = "INVALID_QUEUE_TIMEOUT", -- 2479
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2479
					} -- 2479
				end -- 2479
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2480
				local AgentOperation = require("Agent.Tool.Operation") -- 2481
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2482
				local requestId = AgentOperation.createOperationId() -- 2483
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2484
				if not enqueued.success then -- 2485
					return { -- 2485
						success = false, -- 2485
						code = "ENTRY_QUEUE_REJECTED", -- 2485
						message = enqueued.message -- 2485
					} -- 2485
				end -- 2485
				local queuedAt = App.runningTime -- 2486
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2487
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2488
						local state = agentEntryRunQueue:get(requestId) -- 2489
						agentEntryRunQueue:cancel(requestId) -- 2490
						return { -- 2492
							success = false, -- 2492
							code = "ENTRY_QUEUE_TIMEOUT", -- 2493
							message = "timed out waiting for the Dora entry runtime", -- 2494
							requestId = requestId, -- 2495
							queuePosition = state.position -- 2496
						} -- 2491
					end -- 2488
					sleep() -- 2497
				end -- 2487
				local queueWaitSeconds = App.runningTime - queuedAt -- 2498
				local _ <close> = setmetatable({ }, { -- 2499
					__close = function() -- 2499
						return agentEntryRunQueue:release(requestId) -- 2499
					end -- 2499
				}) -- 2499
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2500
				local Entry = require("Script.Dev.Entry") -- 2501
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2503
					workDir = projectRoot, -- 2503
					operationId = requestId, -- 2504
					print = function() end -- 2505
				}, Entry) -- 2502
				local result = preview({ -- 2507
					entry = entryFile, -- 2507
					captureAtSeconds = captureAtSeconds -- 2507
				}) -- 2507
				return { -- 2509
					success = result.success, -- 2509
					code = _anon_func_11(result), -- 2510
					message = result.message, -- 2511
					requestId = requestId, -- 2512
					queueWaitSeconds = queueWaitSeconds, -- 2513
					interruptedUserRun = result.interruptedUserRun, -- 2514
					files = result.files, -- 2515
					frames = result.frames -- 2516
				} -- 2508
			end -- 2473
		end -- 2473
	end -- 2473
	return { -- 2470
		success = false, -- 2470
		message = "invalid call" -- 2470
	} -- 2470
end) -- 2470
HttpServer:postSchedule("/agent/command", function(req) -- 2518
	local releaseAgent = AgentHost.acquire() -- 2519
	local _ <close> = setmetatable({ }, { -- 2520
		__close = function() -- 2520
			return releaseAgent() -- 2520
		end -- 2520
	}) -- 2520
	do -- 2521
		local _type_0 = type(req) -- 2521
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2521
		if _tab_0 then -- 2521
			local body = req.body -- 2521
			if body ~= nil then -- 2521
				local projectRoot = body.projectRoot -- 2522
				if not getProjectSourceRoot(projectRoot) then -- 2523
					return { -- 2523
						success = false, -- 2523
						code = "INVALID_PROJECT", -- 2523
						message = "projectRoot must be an existing absolute directory" -- 2523
					} -- 2523
				end -- 2523
				local AgentValidation = require("Agent.Tool.Validation") -- 2524
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2525
				if not validated.success then -- 2526
					return { -- 2526
						success = false, -- 2526
						code = "INVALID_COMMAND", -- 2526
						message = validated.message -- 2526
					} -- 2526
				end -- 2526
				local input = validated.value -- 2527
				local AgentCommand = require("Agent.Tool.Command") -- 2528
				local result = nil -- 2529
				local failure = nil -- 2530
				local promise = AgentCommand.executeCommand({ -- 2532
					workDir = projectRoot, -- 2532
					mode = input.mode, -- 2533
					code = input.code, -- 2534
					command = input.command, -- 2535
					cwd = input.cwd, -- 2536
					timeoutSeconds = input.timeoutSeconds -- 2537
				}) -- 2531
				promise:addCallbacks((function(_, value) -- 2538
					result = value -- 2538
				end), (function(_, err) -- 2538
					failure = tostring(err) -- 2538
				end)) -- 2538
				wait(function() -- 2539
					return result ~= nil or failure ~= nil -- 2539
				end) -- 2539
				if failure then -- 2540
					return { -- 2540
						success = false, -- 2540
						code = "COMMAND_BRIDGE_FAILED", -- 2540
						message = failure -- 2540
					} -- 2540
				end -- 2540
				if not result.success then -- 2541
					result.code = "COMMAND_FAILED" -- 2542
				end -- 2541
				return result -- 2543
			end -- 2521
		end -- 2521
	end -- 2521
	return { -- 2518
		success = false, -- 2518
		code = "INVALID_COMMAND", -- 2518
		message = "invalid call" -- 2518
	} -- 2518
end) -- 2518
HttpServer:post("/run/show", function(req) -- 2545
	local Entry = require("Script.Dev.Entry") -- 2546
	local status = Entry.getCurrentEntryStatus() -- 2547
	if not (status.returnToEditor and status.runId == req.body.runId) then -- 2548
		return { -- 2548
			success = false -- 2548
		} -- 2548
	end -- 2548
	if App.webIDEEnabled then -- 2549
		emit("AppWebView", "/ide/hide", false) -- 2549
	end -- 2549
	return { -- 2550
		success = true -- 2550
	} -- 2550
end) -- 2545
HttpServer:postSchedule("/stop", function(req) -- 2552
	local Entry = require("Script.Dev.Entry") -- 2553
	if req.body and req.body.runId then -- 2554
		local status = Entry.getCurrentEntryStatus() -- 2555
		if not (status.running and status.runId == req.body.runId) then -- 2556
			return { -- 2556
				success = false -- 2556
			} -- 2556
		end -- 2556
	end -- 2554
	return { -- 2557
		success = Entry.stop() -- 2557
	} -- 2557
end) -- 2552
local minifyAsync -- 2559
minifyAsync = function(sourcePath, minifyPath) -- 2559
	if not Content:exist(sourcePath) then -- 2560
		return -- 2560
	end -- 2560
	local Entry = require("Script.Dev.Entry") -- 2561
	local errors = { } -- 2562
	local files = Entry.getAllFiles(sourcePath, { -- 2563
		"lua" -- 2563
	}, true) -- 2563
	do -- 2564
		local _accum_0 = { } -- 2564
		local _len_0 = 1 -- 2564
		for _index_0 = 1, #files do -- 2564
			local file = files[_index_0] -- 2564
			if file:sub(1, 1) ~= '.' then -- 2564
				_accum_0[_len_0] = file -- 2564
				_len_0 = _len_0 + 1 -- 2564
			end -- 2564
		end -- 2564
		files = _accum_0 -- 2564
	end -- 2564
	local paths -- 2565
	do -- 2565
		local _tbl_0 = { } -- 2565
		for _index_0 = 1, #files do -- 2565
			local file = files[_index_0] -- 2565
			_tbl_0[Path:getPath(file)] = true -- 2565
		end -- 2565
		paths = _tbl_0 -- 2565
	end -- 2565
	for path in pairs(paths) do -- 2566
		Content:mkdir(Path(minifyPath, path)) -- 2566
	end -- 2566
	local _ <close> = setmetatable({ }, { -- 2567
		__close = function() -- 2567
			package.loaded["luaminify.FormatMini"] = nil -- 2568
			package.loaded["luaminify.ParseLua"] = nil -- 2569
			package.loaded["luaminify.Scope"] = nil -- 2570
			package.loaded["luaminify.Util"] = nil -- 2571
		end -- 2567
	}) -- 2567
	local FormatMini -- 2572
	do -- 2572
		local _obj_0 = require("luaminify") -- 2572
		FormatMini = _obj_0.FormatMini -- 2572
	end -- 2572
	local fileCount = #files -- 2573
	local count = 0 -- 2574
	for _index_0 = 1, #files do -- 2575
		local file = files[_index_0] -- 2575
		thread(function() -- 2576
			local _ <close> = setmetatable({ }, { -- 2577
				__close = function() -- 2577
					count = count + 1 -- 2577
				end -- 2577
			}) -- 2577
			local input = Path(sourcePath, file) -- 2578
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2579
			if Content:exist(input) then -- 2580
				local sourceCodes = Content:loadAsync(input) -- 2581
				local res, err = FormatMini(sourceCodes) -- 2582
				if res then -- 2583
					Content:saveAsync(output, res) -- 2584
					return print("Minify " .. tostring(file)) -- 2585
				else -- 2587
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2587
				end -- 2583
			else -- 2589
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2589
			end -- 2580
		end) -- 2576
		sleep() -- 2590
	end -- 2575
	wait(function() -- 2591
		return count == fileCount -- 2591
	end) -- 2591
	if #errors > 0 then -- 2592
		print(table.concat(errors, '\n')) -- 2593
	end -- 2592
	print("Obfuscation done.") -- 2594
	return files -- 2595
end -- 2559
local zipping = false -- 2597
HttpServer:postSchedule("/zip", function(req) -- 2598
	do -- 2599
		local _type_0 = type(req) -- 2599
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2599
		if _tab_0 then -- 2599
			local path -- 2599
			do -- 2599
				local _obj_0 = req.body -- 2599
				local _type_1 = type(_obj_0) -- 2599
				if "table" == _type_1 or "userdata" == _type_1 then -- 2599
					path = _obj_0.path -- 2599
				end -- 2599
			end -- 2599
			local zipFile -- 2599
			do -- 2599
				local _obj_0 = req.body -- 2599
				local _type_1 = type(_obj_0) -- 2599
				if "table" == _type_1 or "userdata" == _type_1 then -- 2599
					zipFile = _obj_0.zipFile -- 2599
				end -- 2599
			end -- 2599
			local obfuscated -- 2599
			do -- 2599
				local _obj_0 = req.body -- 2599
				local _type_1 = type(_obj_0) -- 2599
				if "table" == _type_1 or "userdata" == _type_1 then -- 2599
					obfuscated = _obj_0.obfuscated -- 2599
				end -- 2599
			end -- 2599
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2599
				if zipping then -- 2600
					goto failed -- 2600
				end -- 2600
				zipping = true -- 2601
				local _ <close> = setmetatable({ }, { -- 2602
					__close = function() -- 2602
						zipping = false -- 2602
					end -- 2602
				}) -- 2602
				if not Content:exist(path) then -- 2603
					goto failed -- 2603
				end -- 2603
				Content:mkdir(Path:getPath(zipFile)) -- 2604
				if obfuscated then -- 2605
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2606
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2607
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2608
					Content:remove(scriptPath) -- 2609
					Content:remove(obfuscatedPath) -- 2610
					Content:remove(tempPath) -- 2611
					Content:mkdir(scriptPath) -- 2612
					Content:mkdir(obfuscatedPath) -- 2613
					Content:mkdir(tempPath) -- 2614
					if not Content:copyAsync(path, tempPath) then -- 2615
						goto failed -- 2615
					end -- 2615
					local Entry = require("Script.Dev.Entry") -- 2616
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2617
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2618
						"tl", -- 2618
						"yue", -- 2618
						"lua", -- 2618
						"ts", -- 2618
						"tsx", -- 2618
						"vs", -- 2618
						"bl", -- 2618
						"xml", -- 2618
						"wa", -- 2618
						"mod" -- 2618
					}, true) -- 2618
					for _index_0 = 1, #scriptFiles do -- 2619
						local file = scriptFiles[_index_0] -- 2619
						Content:remove(Path(tempPath, file)) -- 2620
					end -- 2619
					for _index_0 = 1, #luaFiles do -- 2621
						local file = luaFiles[_index_0] -- 2621
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2622
					end -- 2621
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2623
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2624
					end) then -- 2623
						goto failed -- 2623
					end -- 2623
					return { -- 2625
						success = true -- 2625
					} -- 2625
				else -- 2627
					local includeFile -- 2627
					includeFile = function(file) -- 2627
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2628
					end -- 2627
					do -- 2629
						local limits = req.body.previewLimits -- 2629
						if limits then -- 2629
							local count, total = 0, 0 -- 2630
							local _list_0 = Content:getAllFiles(path) -- 2631
							for _index_0 = 1, #_list_0 do -- 2631
								local file = _list_0[_index_0] -- 2631
								if not includeFile(file) then -- 2632
									goto _continue_0 -- 2632
								end -- 2632
								local size = Content:getAttr(Path(path, file)) or 0 -- 2633
								count = count + 1 -- 2634
								total = total + size -- 2635
								if count > limits.files or size > limits.single or total > limits.total then -- 2636
									return { -- 2637
										success = false, -- 2637
										limitExceeded = true -- 2637
									} -- 2637
								end -- 2636
								::_continue_0:: -- 2632
							end -- 2631
						end -- 2629
					end -- 2629
					return { -- 2638
						success = Content:zipAsync(path, zipFile, includeFile) -- 2638
					} -- 2638
				end -- 2605
			end -- 2599
		end -- 2599
	end -- 2599
	::failed:: -- 2639
	return { -- 2598
		success = false -- 2598
	} -- 2598
end) -- 2598
HttpServer:postSchedule("/unzip", function(req) -- 2641
	do -- 2642
		local _type_0 = type(req) -- 2642
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2642
		if _tab_0 then -- 2642
			local zipFile -- 2642
			do -- 2642
				local _obj_0 = req.body -- 2642
				local _type_1 = type(_obj_0) -- 2642
				if "table" == _type_1 or "userdata" == _type_1 then -- 2642
					zipFile = _obj_0.zipFile -- 2642
				end -- 2642
			end -- 2642
			local path -- 2642
			do -- 2642
				local _obj_0 = req.body -- 2642
				local _type_1 = type(_obj_0) -- 2642
				if "table" == _type_1 or "userdata" == _type_1 then -- 2642
					path = _obj_0.path -- 2642
				end -- 2642
			end -- 2642
			if zipFile ~= nil and path ~= nil then -- 2642
				return { -- 2643
					success = Content:unzipAsync(zipFile, path, function(file) -- 2643
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2644
					end) -- 2643
				} -- 2643
			end -- 2642
		end -- 2642
	end -- 2642
	return { -- 2641
		success = false -- 2641
	} -- 2641
end) -- 2641
HttpServer:post("/editing-info", function(req) -- 2646
	local Entry = require("Script.Dev.Entry") -- 2647
	local config = Entry.getConfig() -- 2648
	local _type_0 = type(req) -- 2649
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2649
	local _match_0 = false -- 2649
	if _tab_0 then -- 2649
		local editingInfo -- 2649
		do -- 2649
			local _obj_0 = req.body -- 2649
			local _type_1 = type(_obj_0) -- 2649
			if "table" == _type_1 or "userdata" == _type_1 then -- 2649
				editingInfo = _obj_0.editingInfo -- 2649
			end -- 2649
		end -- 2649
		if editingInfo ~= nil then -- 2649
			_match_0 = true -- 2649
			config.editingInfo = editingInfo -- 2650
			return { -- 2651
				success = true -- 2651
			} -- 2651
		end -- 2649
	end -- 2649
	if not _match_0 then -- 2649
		if not (config.editingInfo ~= nil) then -- 2653
			local folder -- 2654
			if App.locale:match('^zh') then -- 2654
				folder = 'zh-Hans' -- 2654
			else -- 2654
				folder = 'en' -- 2654
			end -- 2654
			config.editingInfo = json.encode({ -- 2656
				index = 0, -- 2656
				files = { -- 2658
					{ -- 2659
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2659
						title = "welcome.md" -- 2660
					} -- 2658
				} -- 2657
			}) -- 2655
		end -- 2653
		return { -- 2664
			success = true, -- 2664
			editingInfo = config.editingInfo -- 2664
		} -- 2664
	end -- 2649
end) -- 2646
HttpServer:post("/command", function(req) -- 2666
	do -- 2667
		local _type_0 = type(req) -- 2667
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2667
		if _tab_0 then -- 2667
			local code -- 2667
			do -- 2667
				local _obj_0 = req.body -- 2667
				local _type_1 = type(_obj_0) -- 2667
				if "table" == _type_1 or "userdata" == _type_1 then -- 2667
					code = _obj_0.code -- 2667
				end -- 2667
			end -- 2667
			local log -- 2667
			do -- 2667
				local _obj_0 = req.body -- 2667
				local _type_1 = type(_obj_0) -- 2667
				if "table" == _type_1 or "userdata" == _type_1 then -- 2667
					log = _obj_0.log -- 2667
				end -- 2667
			end -- 2667
			if code ~= nil and log ~= nil then -- 2667
				emit("AppCommand", code, log) -- 2668
				return { -- 2669
					success = true -- 2669
				} -- 2669
			end -- 2667
		end -- 2667
	end -- 2667
	return { -- 2666
		success = false -- 2666
	} -- 2666
end) -- 2666
HttpServer:post("/log/save", function() -- 2671
	local folder = ".download" -- 2672
	local fullLogFile = "dora_full_logs.txt" -- 2673
	local fullFolder = Path(Content.writablePath, folder) -- 2674
	Content:mkdir(fullFolder) -- 2675
	local logPath = Path(fullFolder, fullLogFile) -- 2676
	if App:saveLog(logPath) then -- 2677
		return { -- 2678
			success = true, -- 2678
			path = Path(folder, fullLogFile) -- 2678
		} -- 2678
	end -- 2677
	return { -- 2671
		success = false -- 2671
	} -- 2671
end) -- 2671
local tailLines -- 2680
tailLines = function(text, count) -- 2680
	local lines = { } -- 2681
	text = text:gsub("\r\n", "\n") -- 2682
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2683
		lines[#lines + 1] = line -- 2684
	end -- 2683
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2685
		table.remove(lines) -- 2686
	end -- 2685
	local start = math.max(1, #lines - count + 1) -- 2687
	local out = { } -- 2688
	for i = start, #lines do -- 2689
		out[#out + 1] = lines[i] -- 2690
	end -- 2689
	return table.concat(out, "\n") -- 2691
end -- 2680
HttpServer:post("/log", function(req) -- 2693
	local count = 100 -- 2694
	if req and req.body and req.body.count ~= nil then -- 2695
		count = req.body.count -- 2696
	end -- 2695
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2697
		return { -- 2698
			success = false, -- 2698
			message = "count must be a positive integer" -- 2698
		} -- 2698
	end -- 2697
	local folder = ".download" -- 2699
	local fullLogFile = "dora_full_logs.txt" -- 2700
	local fullFolder = Path(Content.writablePath, folder) -- 2701
	Content:mkdir(fullFolder) -- 2702
	local logPath = Path(fullFolder, fullLogFile) -- 2703
	if App:saveLog(logPath) then -- 2704
		local text = Content:load(logPath) -- 2705
		if text then -- 2706
			return { -- 2707
				success = true, -- 2707
				log = tailLines(text, count) -- 2707
			} -- 2707
		else -- 2709
			return { -- 2709
				success = false, -- 2709
				message = "failed to read log" -- 2709
			} -- 2709
		end -- 2706
	else -- 2711
		return { -- 2711
			success = false, -- 2711
			message = "failed to save log" -- 2711
		} -- 2711
	end -- 2704
	return { -- 2693
		success = false -- 2693
	} -- 2693
end) -- 2693
HttpServer:post("/yarn/check", function(req) -- 2713
	local yarncompile = require("yarncompile") -- 2714
	do -- 2715
		local _type_0 = type(req) -- 2715
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2715
		if _tab_0 then -- 2715
			local code -- 2715
			do -- 2715
				local _obj_0 = req.body -- 2715
				local _type_1 = type(_obj_0) -- 2715
				if "table" == _type_1 or "userdata" == _type_1 then -- 2715
					code = _obj_0.code -- 2715
				end -- 2715
			end -- 2715
			if code ~= nil then -- 2715
				local jsonObject = json.decode(code) -- 2716
				if jsonObject then -- 2716
					local errors = { } -- 2717
					local _list_0 = jsonObject.nodes -- 2718
					for _index_0 = 1, #_list_0 do -- 2718
						local node = _list_0[_index_0] -- 2718
						local title, body = node.title, node.body -- 2719
						local luaCode, err = yarncompile(body) -- 2720
						if not luaCode then -- 2720
							errors[#errors + 1] = title .. ":" .. err -- 2721
						end -- 2720
					end -- 2718
					return { -- 2722
						success = true, -- 2722
						syntaxError = table.concat(errors, "\n\n") -- 2722
					} -- 2722
				end -- 2716
			end -- 2715
		end -- 2715
	end -- 2715
	return { -- 2713
		success = false -- 2713
	} -- 2713
end) -- 2713
HttpServer:post("/yarn/check-file", function(req) -- 2724
	local yarncompile = require("yarncompile") -- 2725
	do -- 2726
		local _type_0 = type(req) -- 2726
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2726
		if _tab_0 then -- 2726
			local code -- 2726
			do -- 2726
				local _obj_0 = req.body -- 2726
				local _type_1 = type(_obj_0) -- 2726
				if "table" == _type_1 or "userdata" == _type_1 then -- 2726
					code = _obj_0.code -- 2726
				end -- 2726
			end -- 2726
			if code ~= nil then -- 2726
				local res, _, err = yarncompile(code, true) -- 2727
				if not res then -- 2727
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2728
					return { -- 2729
						success = false, -- 2729
						message = message, -- 2729
						line = line, -- 2729
						column = column, -- 2729
						node = node -- 2729
					} -- 2729
				end -- 2727
			end -- 2726
		end -- 2726
	end -- 2726
	return { -- 2724
		success = true -- 2724
	} -- 2724
end) -- 2724
getWaProjectDirFromFile = function(file) -- 2731
	local current -- 2732
	if Content:isdir(file) then -- 2732
		current = file -- 2732
	else -- 2732
		current = Path:getPath(file) -- 2732
	end -- 2732
	if current == "" then -- 2733
		return nil -- 2733
	end -- 2733
	repeat -- 2734
		local modPath = Path(current, "wa.mod") -- 2735
		if Content:exist(modPath) then -- 2736
			return current, modPath -- 2737
		end -- 2736
		local parent = Path:getPath(current) -- 2738
		if parent == "" or parent == current then -- 2739
			break -- 2739
		end -- 2739
		current = parent -- 2740
	until false -- 2734
	return nil -- 2742
end -- 2731
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2744
	do -- 2745
		local _type_0 = type(req) -- 2745
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2745
		if _tab_0 then -- 2745
			local path -- 2745
			do -- 2745
				local _obj_0 = req.body -- 2745
				local _type_1 = type(_obj_0) -- 2745
				if "table" == _type_1 or "userdata" == _type_1 then -- 2745
					path = _obj_0.path -- 2745
				end -- 2745
			end -- 2745
			if path ~= nil then -- 2745
				local projDir = getWaProjectDirFromFile(path) -- 2746
				if projDir then -- 2746
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2747
					if not Content:exist(sourceDoraPath) then -- 2748
						return { -- 2749
							success = false, -- 2749
							message = "missing dora template" -- 2749
						} -- 2749
					end -- 2748
					local targetVendorPath = Path(projDir, "vendor") -- 2750
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2751
					if not Content:exist(targetVendorPath) then -- 2752
						if not Content:mkdir(targetVendorPath) then -- 2753
							return { -- 2754
								success = false, -- 2754
								message = "failed to create vendor folder" -- 2754
							} -- 2754
						end -- 2753
					elseif not Content:isdir(targetVendorPath) then -- 2755
						return { -- 2756
							success = false, -- 2756
							message = "vendor path is not a folder" -- 2756
						} -- 2756
					end -- 2752
					if Content:exist(targetDoraPath) then -- 2757
						if not Content:remove(targetDoraPath) then -- 2758
							return { -- 2759
								success = false, -- 2759
								message = "failed to remove old dora" -- 2759
							} -- 2759
						end -- 2758
					end -- 2757
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2760
						return { -- 2761
							success = false, -- 2761
							message = "failed to copy dora" -- 2761
						} -- 2761
					end -- 2760
					return { -- 2762
						success = true -- 2762
					} -- 2762
				else -- 2764
					return { -- 2764
						success = false, -- 2764
						message = 'Wa file needs a project' -- 2764
					} -- 2764
				end -- 2746
			end -- 2745
		end -- 2745
	end -- 2745
	return { -- 2744
		success = false, -- 2744
		message = "invalid call" -- 2744
	} -- 2744
end) -- 2744
HttpServer:postSchedule("/wa/build", function(req) -- 2766
	do -- 2767
		local _type_0 = type(req) -- 2767
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2767
		if _tab_0 then -- 2767
			local path -- 2767
			do -- 2767
				local _obj_0 = req.body -- 2767
				local _type_1 = type(_obj_0) -- 2767
				if "table" == _type_1 or "userdata" == _type_1 then -- 2767
					path = _obj_0.path -- 2767
				end -- 2767
			end -- 2767
			if path ~= nil then -- 2767
				local projDir = getWaProjectDirFromFile(path) -- 2768
				if projDir then -- 2768
					local message = Wasm:buildWaAsync(projDir) -- 2769
					if message == "" then -- 2770
						return { -- 2771
							success = true -- 2771
						} -- 2771
					else -- 2773
						return { -- 2773
							success = false, -- 2773
							message = message -- 2773
						} -- 2773
					end -- 2770
				else -- 2775
					return { -- 2775
						success = false, -- 2775
						message = 'Wa file needs a project' -- 2775
					} -- 2775
				end -- 2768
			end -- 2767
		end -- 2767
	end -- 2767
	return { -- 2776
		success = false, -- 2776
		message = 'failed to build' -- 2776
	} -- 2776
end) -- 2766
HttpServer:postSchedule("/wa/format", function(req) -- 2778
	do -- 2779
		local _type_0 = type(req) -- 2779
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2779
		if _tab_0 then -- 2779
			local file -- 2779
			do -- 2779
				local _obj_0 = req.body -- 2779
				local _type_1 = type(_obj_0) -- 2779
				if "table" == _type_1 or "userdata" == _type_1 then -- 2779
					file = _obj_0.file -- 2779
				end -- 2779
			end -- 2779
			if file ~= nil then -- 2779
				local code = Wasm:formatWaAsync(file) -- 2780
				if code == "" then -- 2781
					return { -- 2782
						success = false -- 2782
					} -- 2782
				else -- 2784
					return { -- 2784
						success = true, -- 2784
						code = code -- 2784
					} -- 2784
				end -- 2781
			end -- 2779
		end -- 2779
	end -- 2779
	return { -- 2785
		success = false -- 2785
	} -- 2785
end) -- 2778
HttpServer:postSchedule("/wa/create", function(req) -- 2787
	do -- 2788
		local _type_0 = type(req) -- 2788
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2788
		if _tab_0 then -- 2788
			local path -- 2788
			do -- 2788
				local _obj_0 = req.body -- 2788
				local _type_1 = type(_obj_0) -- 2788
				if "table" == _type_1 or "userdata" == _type_1 then -- 2788
					path = _obj_0.path -- 2788
				end -- 2788
			end -- 2788
			if path ~= nil then -- 2788
				if not Content:exist(Path:getPath(path)) then -- 2789
					return { -- 2790
						success = false, -- 2790
						message = "target path not existed" -- 2790
					} -- 2790
				end -- 2789
				if Content:exist(path) then -- 2791
					return { -- 2792
						success = false, -- 2792
						message = "target project folder existed" -- 2792
					} -- 2792
				end -- 2791
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2793
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2794
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2795
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2796
					return { -- 2799
						success = false, -- 2799
						message = "missing template project" -- 2799
					} -- 2799
				end -- 2796
				if not Content:mkdir(path) then -- 2800
					return { -- 2801
						success = false, -- 2801
						message = "failed to create project folder" -- 2801
					} -- 2801
				end -- 2800
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2802
					Content:remove(path) -- 2803
					return { -- 2804
						success = false, -- 2804
						message = "failed to copy template" -- 2804
					} -- 2804
				end -- 2802
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2805
					Content:remove(path) -- 2806
					return { -- 2807
						success = false, -- 2807
						message = "failed to copy template" -- 2807
					} -- 2807
				end -- 2805
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2808
					Content:remove(path) -- 2809
					return { -- 2810
						success = false, -- 2810
						message = "failed to copy template" -- 2810
					} -- 2810
				end -- 2808
				return { -- 2811
					success = true -- 2811
				} -- 2811
			end -- 2788
		end -- 2788
	end -- 2788
	return { -- 2787
		success = false, -- 2787
		message = "invalid call" -- 2787
	} -- 2787
end) -- 2787
local tsSnapshots = { -- 2814
	readBatch = package.loaded["dora.read_compiler_files"], -- 2814
	trim = package.loaded["dora.trim_compiler_cache"], -- 2815
	editorId = 0, -- 2816
	cacheBytes = 16 * 1024 * 1024, -- 2817
	globs = { -- 2821
		"**.ts", -- 2821
		"**.tsx", -- 2822
		"**.lua", -- 2823
		"!**/.*/**", -- 2824
		"!**/node_modules/**", -- 2825
		"!**/CMakeFiles/**" -- 2826
	} -- 2820
} -- 2813
local compilerDeclarationRoot -- 2828
compilerDeclarationRoot = function() -- 2828
	local locale -- 2829
	if App.locale:match('^zh') then -- 2829
		locale = 'zh-Hans' -- 2829
	else -- 2829
		locale = 'en' -- 2829
	end -- 2829
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2830
end -- 2828
local compilerDefaultLib -- 2832
compilerDefaultLib = function() -- 2832
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2832
end -- 2832
tsSnapshots.collect = function(trim) -- 2834
	if trim == nil then -- 2834
		trim = false -- 2834
	end -- 2834
	if not App.idled then -- 2835
		return -- 2835
	end -- 2835
	local Entry = require("Script.Dev.Entry") -- 2836
	if Entry.getCurrentEntryStatus().running then -- 2837
		return -- 2837
	end -- 2837
	collectgarbage() -- 2838
	if trim and tsSnapshots.trim then -- 2839
		return tsSnapshots.trim() -- 2839
	end -- 2839
end -- 2834
tsSnapshots.pack = function(files, root, id, previous) -- 2843
	local base = tsSnapshots.previous -- 2844
	if not (base and previous == base.id and root == base.root) then -- 2845
		base = nil -- 2845
	end -- 2845
	local contents, contentIds, entries = { }, { }, { } -- 2846
	local total = 0 -- 2847
	for _index_0 = 1, #files do -- 2848
		local entry = files[_index_0] -- 2848
		local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2849
		total = total + (#file + #content) -- 2850
		if base and base.files[file] == content then -- 2851
			entries[#entries + 1] = { -- 2852
				file = file, -- 2852
				moduleName = moduleName, -- 2852
				sourcePath = sourcePath, -- 2852
				unchanged = true -- 2852
			} -- 2852
			goto _continue_0 -- 2853
		end -- 2851
		local first = contentIds[#content] -- 2856
		local index = first -- 2857
		if first and contents[first] ~= content then -- 2858
			index = contentIds[content] -- 2859
		end -- 2858
		if not index then -- 2860
			index = #contents + 1 -- 2861
			contents[index] = content -- 2862
			if first then -- 2863
				contentIds[content] = index -- 2864
			else -- 2866
				contentIds[#content] = index -- 2866
			end -- 2863
		end -- 2860
		entries[#entries + 1] = { -- 2867
			file = file, -- 2867
			moduleName = moduleName, -- 2867
			sourcePath = sourcePath, -- 2867
			index = index -- 2867
		} -- 2867
		::_continue_0:: -- 2849
	end -- 2848
	if HttpServer.wsConnectionCount > 0 then -- 2868
		local remaining = tsSnapshots.cacheBytes -- 2871
		if total > remaining then -- 2872
			if App.idled and not tsSnapshots.collecting then -- 2875
				tsSnapshots.collecting = true -- 2876
				Director.systemScheduler:schedule(once(function() -- 2877
					sleep() -- 2878
					tsSnapshots.collecting = false -- 2879
					return tsSnapshots.collect() -- 2880
				end)) -- 2877
			end -- 2875
			do -- 2881
				local _accum_0 = { } -- 2881
				local _len_0 = 1 -- 2881
				for _index_0 = 1, #files do -- 2881
					local entry = files[_index_0] -- 2881
					_accum_0[_len_0] = entry -- 2881
					_len_0 = _len_0 + 1 -- 2881
				end -- 2881
				files = _accum_0 -- 2881
			end -- 2881
			table.sort(files, function(a, b) -- 2882
				local sa, sb = #a.file + #a.content, #b.file + #b.content -- 2883
				if sa == sb then -- 2884
					return a.file < b.file -- 2884
				else -- 2884
					return sa < sb -- 2884
				end -- 2884
			end) -- 2882
		end -- 2872
		local byPath = { } -- 2885
		for _index_0 = 1, #files do -- 2886
			local _des_0 = files[_index_0] -- 2886
			local file, content = _des_0.file, _des_0.content -- 2886
			local cost = #file + #content -- 2887
			if cost > remaining then -- 2888
				break -- 2888
			end -- 2888
			byPath[file] = content -- 2889
			remaining = remaining - cost -- 2890
		end -- 2886
		tsSnapshots.previous = { -- 2891
			id = id, -- 2891
			root = root, -- 2891
			files = byPath -- 2891
		} -- 2891
	end -- 2868
	return { -- 2892
		contents = contents, -- 2892
		entries = entries, -- 2892
		baseId = base and base.id -- 2892
	} -- 2892
end -- 2843
local _anon_func_12 = function(file) -- 2936
	local _val_0 = Path:getExt(file) -- 2936
	return "ts" == _val_0 or "tsx" == _val_0 -- 2936
end -- 2936
local collectTSVirtualFiles -- 2894
collectTSVirtualFiles = function(sourceRoot, sourceFiles) -- 2894
	if sourceFiles == nil then -- 2894
		sourceFiles = nil -- 2894
	end -- 2894
	local files = { } -- 2895
	local seen = { } -- 2896
	local paths, loaded = { }, { } -- 2897
	local sliceStarted = App.runningTime -- 2900
	local yieldIfNeeded -- 2901
	yieldIfNeeded = function() -- 2901
		if App.runningTime - sliceStarted >= 0.004 then -- 2902
			sleep() -- 2903
			sliceStarted = App.runningTime -- 2904
		end -- 2902
	end -- 2901
	local addFile -- 2905
	addFile = function(file, moduleName, virtualFile) -- 2905
		if moduleName == nil then -- 2905
			moduleName = nil -- 2905
		end -- 2905
		if virtualFile == nil then -- 2905
			virtualFile = nil -- 2905
		end -- 2905
		local targetFile = virtualFile or file -- 2906
		do -- 2907
			local entry = seen[targetFile] -- 2907
			if entry then -- 2907
				if moduleName and moduleName ~= "" then -- 2908
					entry.moduleName = moduleName -- 2908
				end -- 2908
				return -- 2909
			end -- 2907
		end -- 2907
		yieldIfNeeded() -- 2910
		if loaded[file] == nil then -- 2913
			if sourceFiles and sourceFiles[file] then -- 2914
				loaded[file] = sourceFiles[file] -- 2915
			else -- 2917
				paths[#paths + 1] = file -- 2917
				loaded[file] = (tsSnapshots.previous and tsSnapshots.previous.files[targetFile]) or false -- 2918
			end -- 2914
		end -- 2913
		local entry = { -- 2919
			file = targetFile, -- 2919
			content = file -- 2919
		} -- 2919
		if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2920
			entry.sourcePath = file -- 2920
		end -- 2920
		if moduleName and moduleName ~= "" then -- 2921
			entry.moduleName = moduleName -- 2921
		end -- 2921
		seen[targetFile] = entry -- 2922
		files[#files + 1] = entry -- 2923
	end -- 2905
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2924
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2925
		local builtinPrefix -- 2927
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2927
			builtinPrefix = "Script/" -- 2928
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2929
			builtinPrefix = "" -- 2930
		else -- 2932
			builtinPrefix = nil -- 2932
		end -- 2927
		local _list_0 = Content:glob(sourceRoot, tsSnapshots.globs, nil, false) -- 2933
		for _index_0 = 1, #_list_0 do -- 2933
			local subFile = _list_0[_index_0] -- 2933
			local file = Path(sourceRoot, subFile) -- 2934
			local moduleName = nil -- 2935
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2936
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2937
				if relative then -- 2937
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2938
				end -- 2937
			end -- 2936
			addFile(file, moduleName) -- 2939
		end -- 2933
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2940
		if Content:isdir(libraryRoot) then -- 2941
			local _list_1 = Content:glob(libraryRoot, tsSnapshots.globs, nil, false) -- 2942
			for _index_0 = 1, #_list_1 do -- 2942
				local subFile = _list_1[_index_0] -- 2942
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2943
			end -- 2942
		end -- 2941
	end -- 2924
	local _list_0 = { -- 2944
		"Dev", -- 2944
		"Tools" -- 2944
	} -- 2944
	for _index_0 = 1, #_list_0 do -- 2944
		local namespace = _list_0[_index_0] -- 2944
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2945
		if Content:isdir(builtinRoot) then -- 2946
			local _list_1 = Content:glob(builtinRoot, tsSnapshots.globs, nil, false) -- 2947
			for _index_1 = 1, #_list_1 do -- 2947
				local subFile = _list_1[_index_1] -- 2947
				local file = Path(builtinRoot, subFile) -- 2948
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2949
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2950
			end -- 2947
		end -- 2946
	end -- 2944
	local declarationRoot = compilerDeclarationRoot() -- 2951
	local _list_1 = Content:getFiles(declarationRoot) -- 2952
	for _index_0 = 1, #_list_1 do -- 2952
		local file = _list_1[_index_0] -- 2952
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2953
			local fullPath = Path(declarationRoot, file) -- 2954
			local moduleName = Path:getName(Path:getName(file)) -- 2955
			addFile(fullPath, moduleName) -- 2956
		end -- 2953
	end -- 2952
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2957
	local lualibBundleTarget -- 2958
	if sourceRoot then -- 2958
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2958
	else -- 2958
		lualibBundleTarget = "lualib_bundle.lua" -- 2958
	end -- 2958
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2959
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2960
	local _list_2 = Content:getFiles(lualibRoot) -- 2961
	for _index_0 = 1, #_list_2 do -- 2961
		local file = _list_2[_index_0] -- 2961
		if Path:getExt(file) == "lua" then -- 2962
			local virtualFile -- 2963
			if sourceRoot then -- 2963
				virtualFile = Path(sourceRoot, "lualib", file) -- 2963
			else -- 2963
				virtualFile = Path("lualib", file) -- 2963
			end -- 2963
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2964
		end -- 2962
	end -- 2961
	local first = 1 -- 2965
	while first <= #paths do -- 2966
		yieldIfNeeded() -- 2967
		local nextFile = tsSnapshots.readBatch and tsSnapshots.readBatch(paths, loaded, first) -- 2968
		if nextFile and nextFile > first then -- 2969
			first = nextFile -- 2970
		else -- 2972
			local file = paths[first] -- 2972
			loaded[file] = Content:load(file) or false -- 2973
			first = first + 1 -- 2974
		end -- 2969
	end -- 2966
	for _index_0 = 1, #files do -- 2975
		local entry = files[_index_0] -- 2975
		entry.content = loaded[entry.content] -- 2976
	end -- 2975
	local _accum_0 = { } -- 2977
	local _len_0 = 1 -- 2977
	for _index_0 = 1, #files do -- 2977
		local entry = files[_index_0] -- 2977
		if entry.content then -- 2977
			_accum_0[_len_0] = entry -- 2977
			_len_0 = _len_0 + 1 -- 2977
		end -- 2977
	end -- 2977
	return _accum_0 -- 2977
end -- 2894
local supportsCompilerWebView -- 2979
supportsCompilerWebView = function() -- 2979
	local _val_0 = App.platform -- 2979
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2979
end -- 2979
local projectCompilerScriptRoot -- 2980
projectCompilerScriptRoot = function(sourceRoot) -- 2980
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2981
		return nil -- 2981
	end -- 2981
	return GetProjectScriptRoot(sourceRoot) -- 2982
end -- 2980
local _anon_func_13 = function(file) -- 2986
	local _val_0 = Path:getExt(file) -- 2986
	return "ts" == _val_0 or "tsx" == _val_0 -- 2986
end -- 2986
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2984
	do -- 2985
		local _type_0 = type(req) -- 2985
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2985
		if _tab_0 then -- 2985
			local file -- 2985
			do -- 2985
				local _obj_0 = req.body -- 2985
				local _type_1 = type(_obj_0) -- 2985
				if "table" == _type_1 or "userdata" == _type_1 then -- 2985
					file = _obj_0.file -- 2985
				end -- 2985
			end -- 2985
			if file ~= nil then -- 2985
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2986
					return invalidArguments -- 2986
				end -- 2986
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2987
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2988
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2989
					return invalidArguments -- 2989
				end -- 2989
				local files = collectTSVirtualFiles(snapshotRoot) -- 2990
				local response = { -- 2992
					success = true, -- 2992
					projectRoot = snapshotRoot, -- 2993
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2994
					assetPath = Content.assetPath, -- 2995
					defaultLibFileName = compilerDefaultLib() -- 2996
				} -- 2991
				if req.body.packed == true then -- 2997
					tsSnapshots.editorId = tsSnapshots.editorId + 1 -- 2998
					response.snapshotId = "editor-" .. tostring(tsSnapshots.editorId) -- 2999
					response.packedFiles = tsSnapshots.pack(files, snapshotRoot, response.snapshotId, req.body.previous) -- 3000
				else -- 3002
					response.files = files -- 3002
				end -- 2997
				return response -- 3003
			end -- 2985
		end -- 2985
	end -- 2985
	return invalidArguments -- 2984
end) -- 2984
local webIDECompilerReady = false -- 3005
local webIDEConnectionGeneration = 0 -- 3006
local tsProbeId = 0 -- 3007
local probeWebIDECompiler -- 3009
probeWebIDECompiler = function(isCancelled) -- 3009
	if HttpServer.wsConnectionCount == 0 then -- 3010
		return false -- 3010
	end -- 3010
	tsProbeId = tsProbeId + 1 -- 3011
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 3012
	local generation = webIDEConnectionGeneration -- 3013
	local done, ready = false, false -- 3014
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 3015
	local multiple = expectedResponses > 1 -- 3018
	local previous = tsSnapshots.previous and tsSnapshots.previous.id -- 3019
	local target = nil -- 3020
	local deadline = App.runningTime + 5 -- 3021
	local listener = Node() -- 3022
	listener:gslot("AppWS", function(event) -- 3023
		if event.type == "Receive" then -- 3024
			local res = json.decode(event.msg) -- 3025
			if res then -- 3025
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 3026
					responses = responses + 1 -- 3027
					if res.success == true and res.httpSnapshot == true then -- 3028
						ready = true -- 3029
						local client = res.compilerClient -- 3030
						if multiple and type(client) == "string" and #client > 0 and #client <= 128 then -- 3031
							local warm = previous and previous == res.snapshotId -- 3032
							if not target or warm then -- 3033
								target = client -- 3033
							end -- 3033
							if warm or not previous then -- 3034
								done = true -- 3034
							end -- 3034
						end -- 3031
						deadline = math.min(deadline, App.runningTime + 0.03) -- 3036
					end -- 3028
					done = done or (ready and not multiple) or responses >= expectedResponses -- 3037
				end -- 3026
			end -- 3025
		end -- 3024
	end) -- 3023
	emit("AppWS", "Send", json.encode({ -- 3038
		name = "TranspileTSProbe", -- 3038
		id = requestId, -- 3038
		selectClient = multiple or nil -- 3038
	})) -- 3038
	wait(function() -- 3039
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3039
	end) -- 3039
	listener:removeFromParent() -- 3040
	if generation ~= webIDEConnectionGeneration then -- 3041
		return false -- 3041
	end -- 3041
	ready = ready and HttpServer.wsConnectionCount > 0 -- 3042
	webIDECompilerReady = ready -- 3043
	return ready, target, multiple -- 3044
end -- 3009
local _anon_func_14 = function(_with_0, event) -- 3050
	local _val_0 = event.type -- 3050
	return "Open" == _val_0 or "Close" == _val_0 -- 3050
end -- 3050
do -- 3047
	local _with_0 = Node() -- 3047
	_with_0:addTo(Director.systemUI) -- 3048
	_with_0:gslot("AppWS", function(event) -- 3049
		if _anon_func_14(_with_0, event) then -- 3050
			webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 3051
			webIDECompilerReady = false -- 3052
			if HttpServer.wsConnectionCount > 0 then -- 3053
				return thread(function() -- 3054
					return probeWebIDECompiler() -- 3054
				end) -- 3054
			elseif tsSnapshots.previous then -- 3055
				tsSnapshots.previous = nil -- 3056
				return tsSnapshots.collect(true) -- 3057
			end -- 3053
		end -- 3050
	end) -- 3049
end -- 3047
local _anon_func_15 = function(res) -- 3114
	if res.success then -- 3114
		return "tool" -- 3114
	else -- 3114
		return res.failureKind -- 3114
	end -- 3114
end -- 3114
local transpileTSFileWithWebIDE -- 3059
do -- 3059
	local tsBuildRequestId = 0 -- 3060
	local webIDECompilerJobs = { } -- 3061
	local snapshotIds = setmetatable({ }, { -- 3062
		__mode = "k" -- 3062
	}) -- 3062
	HttpServer:post("/ts/compiler-job", function(req) -- 3064
		do -- 3065
			local _type_0 = type(req) -- 3065
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3065
			if _tab_0 then -- 3065
				local id -- 3065
				do -- 3065
					local _obj_0 = req.body -- 3065
					local _type_1 = type(_obj_0) -- 3065
					if "table" == _type_1 or "userdata" == _type_1 then -- 3065
						id = _obj_0.id -- 3065
					end -- 3065
				end -- 3065
				if id ~= nil then -- 3065
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 3066
					if job then -- 3066
						if not (req.body.packed == true) then -- 3067
							return job -- 3067
						end -- 3067
						local response = { } -- 3068
						for key, value in pairs(job) do -- 3069
							if not (key == "files") then -- 3070
								response[key] = value -- 3070
							end -- 3070
						end -- 3069
						response.packedFiles = tsSnapshots.pack(job.files, job.projectRoot, job.snapshotId, req.body.previous) -- 3071
						return response -- 3072
					end -- 3066
				end -- 3065
			end -- 3065
		end -- 3065
		return { -- 3064
			success = false, -- 3064
			message = "TypeScript compiler job expired" -- 3064
		} -- 3064
	end) -- 3064
	local run -- 3073
	run = function(file, content, sourceRoot, files, isCancelled, canRetry) -- 3073
		if canRetry == nil then -- 3073
			canRetry = true -- 3073
		end -- 3073
		local snapshot = snapshotIds[files] -- 3075
		local ready = snapshot and snapshot.generation == webIDEConnectionGeneration and webIDECompilerReady and HttpServer.wsConnectionCount > 0 -- 3076
		if not ready then -- 3077
			local generation = webIDEConnectionGeneration -- 3078
			local ok, target, multiple = probeWebIDECompiler(isCancelled) -- 3079
			if not ok then -- 3080
				if isCancelled and isCancelled() then -- 3081
					return { -- 3082
						success = false, -- 3082
						file = file, -- 3082
						message = "build canceled", -- 3082
						interrupted = true -- 3082
					} -- 3082
				end -- 3081
				if canRetry and generation ~= webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 then -- 3083
					return run(file, content, sourceRoot, files, isCancelled, false) -- 3084
				end -- 3083
				return { -- 3085
					success = false, -- 3085
					file = file, -- 3085
					message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 3085
					failureKind = "tool" -- 3085
				} -- 3085
			end -- 3080
			snapshot = { -- 3086
				generation = generation, -- 3086
				target = target, -- 3086
				multiple = multiple -- 3086
			} -- 3086
			snapshotIds[files] = snapshot -- 3087
		end -- 3077
		tsBuildRequestId = tsBuildRequestId + 1 -- 3088
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 3089
		snapshot.id = snapshot.id or requestId -- 3090
		local done, closed = false, false -- 3091
		local result = nil -- 3092
		local phase = "receiving the source snapshot" -- 3093
		local deadline = App.runningTime + 90 -- 3094
		webIDECompilerJobs[requestId] = { -- 3095
			success = true, -- 3095
			snapshotId = snapshot.id, -- 3095
			file = file, -- 3095
			content = content, -- 3095
			projectRoot = sourceRoot, -- 3095
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3095
			files = files, -- 3095
			assetPath = Content.assetPath, -- 3095
			defaultLibFileName = compilerDefaultLib() -- 3095
		} -- 3095
		local _ <close> = setmetatable({ }, { -- 3096
			__close = function() -- 3096
				webIDECompilerJobs[requestId] = nil -- 3096
			end -- 3096
		}) -- 3096
		local listener = Node() -- 3097
		listener:gslot("AppWS", function(event) -- 3098
			if event.type == "Close" then -- 3099
				closed = true -- 3100
			elseif event.type == "Receive" then -- 3101
				local res = json.decode(event.msg) -- 3102
				if res then -- 3102
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 3103
						phase = "compiling TypeScript" -- 3104
						deadline = App.runningTime + 30 -- 3105
					end -- 3103
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3106
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3107
							local luaFile = Path:replaceExt(file, "lua") -- 3108
							if Content:save(luaFile, res.luaCode) then -- 3109
								result = { -- 3110
									success = true, -- 3110
									file = file -- 3110
								} -- 3110
							else -- 3112
								result = { -- 3112
									success = false, -- 3112
									file = file, -- 3112
									message = "failed to save " .. tostring(luaFile) -- 3112
								} -- 3112
							end -- 3109
						else -- 3114
							result = { -- 3114
								success = false, -- 3114
								file = file, -- 3114
								message = res.message or "Compiler returned no Lua output", -- 3114
								failureKind = _anon_func_15(res) -- 3114
							} -- 3114
						end -- 3107
						done = true -- 3115
					end -- 3106
				end -- 3102
			end -- 3099
		end) -- 3098
		local request = { -- 3116
			name = "TranspileTS", -- 3116
			id = requestId, -- 3116
			snapshotViaHttp = true, -- 3116
			snapshotId = snapshot.id, -- 3116
			file = file -- 3116
		} -- 3116
		if snapshot.target then -- 3117
			request.name = "TranspileTSForClient" -- 3119
			request.target = snapshot.target -- 3120
		elseif snapshot.multiple then -- 3121
			request.legacyOnly = true -- 3122
		end -- 3117
		emit("AppWS", "Send", json.encode(request)) -- 3123
		wait(function() -- 3124
			return done or closed or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3124
		end) -- 3124
		listener:removeFromParent() -- 3125
		if not done then -- 3126
			webIDECompilerReady = false -- 3127
			if isCancelled and isCancelled() then -- 3128
				return { -- 3129
					success = false, -- 3129
					file = file, -- 3129
					message = "build canceled", -- 3129
					interrupted = true -- 3129
				} -- 3129
			end -- 3128
			if closed and canRetry and HttpServer.wsConnectionCount > 0 then -- 3132
				webIDECompilerJobs[requestId] = nil -- 3133
				return run(file, content, sourceRoot, files, isCancelled, false) -- 3134
			end -- 3132
			local message -- 3135
			if closed or HttpServer.wsConnectionCount == 0 then -- 3135
				message = "Web IDE disconnected during TypeScript build" -- 3136
			else -- 3138
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3138
			end -- 3135
			return { -- 3139
				success = false, -- 3139
				file = file, -- 3139
				message = message, -- 3139
				failureKind = "tool" -- 3139
			} -- 3139
		end -- 3126
		return result -- 3140
	end -- 3073
	transpileTSFileWithWebIDE = run -- 3141
end -- 3059
local compilerReadyTimeout <const> = 15 -- 3143
local compilerBuildTimeout <const> = 30 -- 3144
local compilerIdleCloseSeconds <const> = 8 -- 3145
local compilerReady = false -- 3146
local compilerRequested = false -- 3147
local compilerFailure = nil -- 3148
local compilerUsers = 0 -- 3149
local compilerCloseGeneration = 0 -- 3150
local compilerJobId = 0 -- 3151
local compilerJobs = { } -- 3152
local compilerResults = { } -- 3153
local compilerInFlight = { } -- 3154
HttpServer:post("/compiler/ready", function() -- 3156
	if not compilerRequested then -- 3157
		return { -- 3157
			success = false -- 3157
		} -- 3157
	end -- 3157
	compilerReady = true -- 3158
	return { -- 3159
		success = true -- 3159
	} -- 3159
end) -- 3156
HttpServer:post("/compiler/failure", function(req) -- 3161
	if not compilerRequested then -- 3162
		return { -- 3162
			success = false -- 3162
		} -- 3162
	end -- 3162
	do -- 3163
		local _type_0 = type(req) -- 3163
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3163
		if _tab_0 then -- 3163
			local message -- 3163
			do -- 3163
				local _obj_0 = req.body -- 3163
				local _type_1 = type(_obj_0) -- 3163
				if "table" == _type_1 or "userdata" == _type_1 then -- 3163
					message = _obj_0.message -- 3163
				end -- 3163
			end -- 3163
			if message ~= nil then -- 3163
				if type(message) == "string" then -- 3164
					compilerFailure = message -- 3165
					compilerReady = false -- 3166
					return { -- 3167
						success = true -- 3167
					} -- 3167
				end -- 3164
			end -- 3163
		end -- 3163
	end -- 3163
	return { -- 3161
		success = false -- 3161
	} -- 3161
end) -- 3161
HttpServer:postSchedule("/compiler/poll", function() -- 3169
	if not compilerRequested then -- 3170
		return { -- 3170
			success = false -- 3170
		} -- 3170
	end -- 3170
	compilerReady = true -- 3171
	local deadline = App.runningTime + 5 -- 3172
	wait(function() -- 3173
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3173
	end) -- 3173
	if not (compilerRequested and not compilerFailure) then -- 3174
		return { -- 3174
			success = false -- 3174
		} -- 3174
	end -- 3174
	local job = table.remove(compilerJobs, 1) -- 3175
	if job then -- 3176
		compilerInFlight[job.id] = true -- 3177
	end -- 3176
	return { -- 3178
		success = true, -- 3178
		job = job -- 3178
	} -- 3178
end) -- 3169
HttpServer:post("/compiler/result", function(req) -- 3180
	do -- 3181
		local _type_0 = type(req) -- 3181
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3181
		if _tab_0 then -- 3181
			local body = req.body -- 3181
			if body ~= nil then -- 3181
				local id = body.id -- 3182
				if not (id and compilerInFlight[id]) then -- 3183
					return { -- 3183
						success = false, -- 3183
						message = "invalid compiler job" -- 3183
					} -- 3183
				end -- 3183
				compilerInFlight[id] = nil -- 3184
				compilerResults[id] = body -- 3185
				return { -- 3186
					success = true -- 3186
				} -- 3186
			end -- 3181
		end -- 3181
	end -- 3181
	return { -- 3180
		success = false -- 3180
	} -- 3180
end) -- 3180
local acquireCompiler -- 3188
acquireCompiler = function() -- 3188
	compilerUsers = compilerUsers + 1 -- 3189
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3190
	if not compilerRequested then -- 3191
		compilerRequested = true -- 3192
		compilerReady = false -- 3193
		compilerFailure = nil -- 3194
		return emit("AppWebView", "/compiler.html", true) -- 3195
	end -- 3191
end -- 3188
local releaseCompiler -- 3197
releaseCompiler = function() -- 3197
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3198
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3199
	if not (compilerUsers == 0) then -- 3200
		return -- 3200
	end -- 3200
	local closeGeneration = compilerCloseGeneration -- 3201
	return thread(function() -- 3202
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3203
		wait(function() -- 3204
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3205
		end) -- 3204
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3210
			compilerRequested = false -- 3211
			compilerReady = false -- 3212
			return emit("AppWebView", "/compiler.html", false) -- 3213
		end -- 3210
	end) -- 3202
end -- 3197
local removeCompilerJob -- 3215
removeCompilerJob = function(id) -- 3215
	for index = #compilerJobs, 1, -1 do -- 3216
		if compilerJobs[index].id == id then -- 3217
			table.remove(compilerJobs, index) -- 3218
		end -- 3217
	end -- 3216
	compilerInFlight[id] = nil -- 3219
	compilerResults[id] = nil -- 3220
end -- 3215
local transpileTSFileWithCompiler -- 3222
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3222
	acquireCompiler() -- 3223
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3224
	wait(function() -- 3225
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3225
	end) -- 3225
	if not compilerReady then -- 3226
		releaseCompiler() -- 3227
		if isCancelled and isCancelled() then -- 3228
			return { -- 3229
				success = false, -- 3229
				file = file, -- 3229
				message = "build canceled", -- 3229
				interrupted = true -- 3229
			} -- 3229
		end -- 3228
		return { -- 3230
			success = false, -- 3230
			file = file, -- 3230
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3230
			failureKind = "tool" -- 3230
		} -- 3230
	end -- 3226
	compilerJobId = compilerJobId + 1 -- 3231
	local jobId = compilerJobId -- 3232
	compilerJobs[#compilerJobs + 1] = { -- 3234
		id = jobId, -- 3234
		file = file, -- 3235
		content = content, -- 3236
		projectRoot = sourceRoot, -- 3237
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3238
		files = files, -- 3239
		assetPath = Content.assetPath, -- 3240
		defaultLibFileName = compilerDefaultLib() -- 3241
	} -- 3233
	local deadline = App.runningTime + compilerBuildTimeout -- 3242
	wait(function() -- 3243
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3243
	end) -- 3243
	local response = compilerResults[jobId] -- 3244
	removeCompilerJob(jobId) -- 3245
	releaseCompiler() -- 3246
	if not response then -- 3247
		if isCancelled and isCancelled() then -- 3248
			return { -- 3249
				success = false, -- 3249
				file = file, -- 3249
				message = "build canceled", -- 3249
				interrupted = true -- 3249
			} -- 3249
		end -- 3248
		return { -- 3250
			success = false, -- 3250
			file = file, -- 3250
			message = compilerFailure or "TypeScript transpile timed out", -- 3250
			failureKind = "tool" -- 3250
		} -- 3250
	end -- 3247
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3251
		local luaFile = Path:replaceExt(file, "lua") -- 3252
		if Content:save(luaFile, response.luaCode) then -- 3253
			return { -- 3254
				success = true, -- 3254
				file = file -- 3254
			} -- 3254
		end -- 3253
		return { -- 3255
			success = false, -- 3255
			file = file, -- 3255
			message = "failed to save " .. tostring(luaFile) -- 3255
		} -- 3255
	end -- 3251
	return { -- 3256
		success = false, -- 3256
		file = file, -- 3256
		message = response.message or "TypeScript transpile failed" -- 3256
	} -- 3256
end -- 3222
local compilerFailureListener = Node() -- 3258
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3259
	compilerFailure = message -- 3260
	compilerReady = false -- 3261
end) -- 3259
local transpileTSFile -- 3263
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3263
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3264
	files = files or collectTSVirtualFiles(sourceRoot) -- 3265
	if HttpServer.wsConnectionCount > 0 then -- 3266
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3267
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3268
			return result -- 3268
		end -- 3268
		webIDECompilerReady = false -- 3269
	end -- 3266
	if supportsCompilerWebView() then -- 3270
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3271
	end -- 3270
	return { -- 3272
		success = false, -- 3272
		file = file, -- 3272
		message = "Web IDE compiler not connected", -- 3272
		failureKind = "tool" -- 3272
	} -- 3272
end -- 3263
local buildTypeScriptFiles -- 3274
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3274
	local messages = { } -- 3275
	local recordResult -- 3276
	recordResult = function(result) -- 3276
		messages[#messages + 1] = result -- 3277
		if onResult then -- 3278
			return onResult(result) -- 3278
		end -- 3278
	end -- 3276
	local fileData = { } -- 3279
	for _index_0 = 1, #files do -- 3280
		local file = files[_index_0] -- 3280
		if "d" == Path:getExt(Path:getName(file)) then -- 3281
			goto _continue_0 -- 3281
		end -- 3281
		local content = Content:load(file) -- 3282
		if content then -- 3282
			if content:match("^%s*<%?xml") then -- 3283
				goto _continue_0 -- 3283
			end -- 3283
			fileData[file] = content -- 3284
			emit("AppWS", "Send", json.encode({ -- 3285
				name = "UpdateFile", -- 3285
				file = file, -- 3285
				exists = true, -- 3285
				content = content, -- 3285
				projectRoot = sourceRoot -- 3285
			})) -- 3285
		else -- 3287
			recordResult({ -- 3287
				success = false, -- 3287
				file = file, -- 3287
				message = "failed to read file" -- 3287
			}) -- 3287
		end -- 3282
		::_continue_0:: -- 3281
	end -- 3280
	if next(fileData) then -- 3288
		local snapshot = collectTSVirtualFiles(sourceRoot, fileData) -- 3289
		for file, content in pairs(fileData) do -- 3290
			if isCancelled and isCancelled() then -- 3291
				break -- 3291
			end -- 3291
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3292
		end -- 3290
	end -- 3288
	return messages -- 3293
end -- 3274
local _anon_func_16 = function(message, title) -- 3302
	if message then -- 3302
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3302
	else -- 3302
		return "Failed to build " .. tostring(title) -- 3302
	end -- 3302
end -- 3302
local logTypeScriptBuildResult -- 3295
logTypeScriptBuildResult = function(result) -- 3295
	local file = result.file -- 3296
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3297
	if result.success then -- 3298
		return Log("Info", "Built " .. tostring(title)) -- 3299
	else -- 3301
		local message = result.message -- 3301
		return Log("Error", _anon_func_16(message, title)) -- 3302
	end -- 3298
end -- 3295
local buildTypeScriptBatchWithLog -- 3304
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3304
	if #files == 0 then -- 3305
		return { } -- 3305
	end -- 3305
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3306
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3307
end -- 3304
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3321
	if isDir then -- 3321
		return path -- 3321
	else -- 3321
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3321
	end -- 3321
end -- 3321
local _anon_func_18 = function(path) -- 3324
	local _val_0 = Path:getExt(path) -- 3324
	return "ts" == _val_0 or "tsx" == _val_0 -- 3324
end -- 3324
local _anon_func_19 = function(file) -- 3329
	local _val_0 = Path:getExt(file) -- 3329
	return "ts" == _val_0 or "tsx" == _val_0 -- 3329
end -- 3329
local _anon_func_20 = function(file) -- 3335
	local _val_0 = Path:getExt(file) -- 3335
	return "ts" == _val_0 or "tsx" == _val_0 -- 3335
end -- 3335
HttpServer:postSchedule("/ts/build", function(req) -- 3309
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3310
	local buildSucceeded = false -- 3311
	local _ <close> = setmetatable({ }, { -- 3312
		__close = function() -- 3312
			return finishUpdate(buildSucceeded) -- 3312
		end -- 3312
	}) -- 3312
	do -- 3313
		local _type_0 = type(req) -- 3313
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3313
		if _tab_0 then -- 3313
			local path -- 3313
			do -- 3313
				local _obj_0 = req.body -- 3313
				local _type_1 = type(_obj_0) -- 3313
				if "table" == _type_1 or "userdata" == _type_1 then -- 3313
					path = _obj_0.path -- 3313
				end -- 3313
			end -- 3313
			if path ~= nil then -- 3313
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3314
					return { -- 3315
						success = false, -- 3315
						message = "Web IDE not connected" -- 3315
					} -- 3315
				end -- 3314
				local projectRoot = req.body.projectRoot -- 3316
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3317
				if not Content:exist(path) then -- 3318
					return { -- 3319
						success = false, -- 3319
						message = "path not existed" -- 3319
					} -- 3319
				end -- 3318
				local isDir = Content:isdir(path) -- 3320
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3321
				local messages = { } -- 3322
				if not isDir then -- 3323
					if not (_anon_func_18(path)) then -- 3324
						return { -- 3324
							success = false, -- 3324
							message = "expecting a TypeScript file" -- 3324
						} -- 3324
					end -- 3324
					messages = buildTypeScriptFiles({ -- 3325
						path -- 3325
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3325
				else -- 3326
					local selected = req.body.files -- 3326
					if selected then -- 3326
						if not (type(selected) == "table") then -- 3327
							return { -- 3327
								success = false, -- 3327
								message = "invalid TypeScript targets" -- 3327
							} -- 3327
						end -- 3327
						for _index_0 = 1, #selected do -- 3328
							local file = selected[_index_0] -- 3328
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3329
								return { -- 3330
									success = false, -- 3330
									message = "TypeScript target must be inside the build directory" -- 3330
								} -- 3330
							end -- 3329
						end -- 3328
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3331
					else -- 3333
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3333
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3334
							"!**/.*/**" -- 3334
						}) -- 3334
						for _index_0 = 1, #_list_0 do -- 3334
							local unit = _list_0[_index_0] -- 3334
							local files -- 3335
							do -- 3335
								local _accum_0 = { } -- 3335
								local _len_0 = 1 -- 3335
								local _list_1 = unit.files -- 3335
								for _index_1 = 1, #_list_1 do -- 3335
									local file = _list_1[_index_1] -- 3335
									if _anon_func_20(file) then -- 3335
										_accum_0[_len_0] = file -- 3335
										_len_0 = _len_0 + 1 -- 3335
									end -- 3335
								end -- 3335
								files = _accum_0 -- 3335
							end -- 3335
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3336
							for _index_1 = 1, #_list_1 do -- 3336
								local result = _list_1[_index_1] -- 3336
								messages[#messages + 1] = result -- 3337
							end -- 3336
						end -- 3334
					end -- 3326
				end -- 3323
				local success = true -- 3338
				for _index_0 = 1, #messages do -- 3339
					local item = messages[_index_0] -- 3339
					if not item.success then -- 3340
						success = false -- 3341
					end -- 3340
				end -- 3339
				local message = nil -- 3342
				if not success then -- 3343
					message = "TypeScript compilation failed" -- 3343
				end -- 3343
				buildSucceeded = success -- 3344
				return { -- 3345
					success = success, -- 3345
					messages = messages, -- 3345
					message = message -- 3345
				} -- 3345
			end -- 3313
		end -- 3313
	end -- 3313
	return { -- 3309
		success = false -- 3309
	} -- 3309
end) -- 3309
HttpServer:post("/download", function(req) -- 3347
	do -- 3348
		local _type_0 = type(req) -- 3348
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3348
		if _tab_0 then -- 3348
			local url -- 3348
			do -- 3348
				local _obj_0 = req.body -- 3348
				local _type_1 = type(_obj_0) -- 3348
				if "table" == _type_1 or "userdata" == _type_1 then -- 3348
					url = _obj_0.url -- 3348
				end -- 3348
			end -- 3348
			local target -- 3348
			do -- 3348
				local _obj_0 = req.body -- 3348
				local _type_1 = type(_obj_0) -- 3348
				if "table" == _type_1 or "userdata" == _type_1 then -- 3348
					target = _obj_0.target -- 3348
				end -- 3348
			end -- 3348
			if url ~= nil and target ~= nil then -- 3348
				local Entry = require("Script.Dev.Entry") -- 3349
				Entry.downloadFile(url, target) -- 3350
				return { -- 3351
					success = true -- 3351
				} -- 3351
			end -- 3348
		end -- 3348
	end -- 3348
	return { -- 3347
		success = false -- 3347
	} -- 3347
end) -- 3347
local isDesktopPlatform -- 3353
isDesktopPlatform = function() -- 3353
	local _val_0 = App.platform -- 3354
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3354
end -- 3353
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3356
local nativeIDEListener = Node() -- 3357
nativeIDEListener:addTo(Director.systemUI) -- 3358
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3359
	nativeIDEState, nativeIDEMessage = state, message -- 3360
end) -- 3359
local _anon_func_21 = function() -- 3363
	local _val_0 = App.platform -- 3363
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3363
end -- 3363
HttpServer:post("/ide", function(req) -- 3362
	if not (_anon_func_21()) then -- 3363
		return { -- 3363
			success = false, -- 3363
			message = "Native IDE is unavailable" -- 3363
		} -- 3363
	end -- 3363
	if not App.webIDEEnabled then -- 3364
		return { -- 3364
			success = false, -- 3364
			message = "Embedded Web IDE is disabled" -- 3364
		} -- 3364
	end -- 3364
	do -- 3365
		local _type_0 = type(req) -- 3365
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3365
		if _tab_0 then -- 3365
			local action -- 3365
			do -- 3365
				local _obj_0 = req.body -- 3365
				local _type_1 = type(_obj_0) -- 3365
				if "table" == _type_1 or "userdata" == _type_1 then -- 3365
					action = _obj_0.action -- 3365
				end -- 3365
			end -- 3365
			if action ~= nil then -- 3365
				if action == "workbench" and req.localAccess then -- 3366
					local Entry = require("Script.Dev.Entry") -- 3367
					Entry.showWorkbench(req.body.page) -- 3368
					return { -- 3369
						success = true -- 3369
					} -- 3369
				end -- 3366
				if action == "takeProject" and req.localAccess then -- 3370
					local Entry = require("Script.Dev.Entry") -- 3371
					local request = Entry.takeWorkbenchProject() -- 3372
					return { -- 3373
						success = true, -- 3373
						root = request.root, -- 3373
						create = request.create, -- 3373
						intent = request.intent -- 3373
					} -- 3373
				end -- 3370
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3374
					emit("AppWebView", "/ide/" .. action, true) -- 3375
					return { -- 3376
						success = true -- 3376
					} -- 3376
				end -- 3374
			end -- 3365
		end -- 3365
	end -- 3365
	return { -- 3362
		success = false, -- 3362
		message = "invalid IDE action" -- 3362
	} -- 3362
end) -- 3362
local _anon_func_22 = function() -- 3392
	local _val_0 = App.platform -- 3392
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3392
end -- 3392
local getServerStatus -- 3378
getServerStatus = function() -- 3378
	local Entry = require("Script.Dev.Entry") -- 3379
	local running = Entry.getCurrentEntryStatus() -- 3380
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3381
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3382
	return { -- 3384
		success = true, -- 3384
		platform = App.platform, -- 3385
		locale = App.locale, -- 3386
		version = App.version, -- 3387
		url = "http://localhost:8866", -- 3388
		wsConnectionCount = wsConnectionCount, -- 3389
		webIDEConnected = wsConnectionCount > 0, -- 3390
		nativeIDE = { -- 3392
			supported = _anon_func_22(), -- 3392
			enabled = App.webIDEEnabled, -- 3393
			state = nativeIDEState, -- 3394
			message = nativeIDEMessage -- 3395
		}, -- 3391
		typescriptCompiler = { -- 3397
			webIDEReady = webIDECompilerReady, -- 3397
			webIDEGeneration = webIDEConnectionGeneration, -- 3398
			embeddedSupported = supportsCompilerWebView(), -- 3399
			embeddedRequested = compilerRequested, -- 3400
			embeddedReady = compilerReady, -- 3401
			users = compilerUsers, -- 3402
			queuedJobs = #compilerJobs, -- 3403
			failure = compilerFailure -- 3404
		}, -- 3396
		assetPath = Content.assetPath, -- 3405
		writablePath = Content.writablePath, -- 3406
		appPath = Content.appPath, -- 3407
		waTemplateReady = waTemplateReady, -- 3408
		running = running -- 3409
	} -- 3383
end -- 3378
HttpServer:post("/status", function() -- 3412
	return getServerStatus() -- 3413
end) -- 3412
HttpServer:postSchedule("/doctor/fix", function(req) -- 3415
	do -- 3416
		local _type_0 = type(req) -- 3416
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3416
		if _tab_0 then -- 3416
			local openWebIDE -- 3416
			do -- 3416
				local _obj_0 = req.body -- 3416
				local _type_1 = type(_obj_0) -- 3416
				if "table" == _type_1 or "userdata" == _type_1 then -- 3416
					openWebIDE = _obj_0.openWebIDE -- 3416
				end -- 3416
			end -- 3416
			if openWebIDE ~= nil then -- 3416
				if not openWebIDE then -- 3417
					return { -- 3418
						success = false, -- 3418
						message = "nothing to fix" -- 3418
					} -- 3418
				end -- 3417
				local status = getServerStatus() -- 3419
				if status.webIDEConnected then -- 3420
					return { -- 3421
						success = true, -- 3421
						fixed = false, -- 3421
						message = "Web IDE already connected.", -- 3421
						status = status -- 3421
					} -- 3421
				end -- 3420
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3422
				if waitSeconds > 0 then -- 3423
					local deadline = os.time() + waitSeconds -- 3424
					repeat -- 3425
						sleep(0.2) -- 3426
						status = getServerStatus() -- 3427
						if status.webIDEConnected then -- 3428
							return { -- 3429
								success = true, -- 3429
								fixed = false, -- 3429
								reconnected = true, -- 3429
								message = "Web IDE reconnected.", -- 3429
								status = status -- 3429
							} -- 3429
						end -- 3428
					until os.time() >= deadline -- 3425
				end -- 3423
				if not isDesktopPlatform() then -- 3431
					return { -- 3432
						success = false, -- 3432
						message = "opening Web IDE is only supported on desktop platforms", -- 3432
						status = status -- 3432
					} -- 3432
				end -- 3431
				local url = "http://localhost:8866" -- 3433
				App:openURL(url) -- 3434
				status.openedURL = url -- 3435
				return { -- 3436
					success = true, -- 3436
					fixed = true, -- 3436
					message = "Opened Web IDE in the local browser.", -- 3436
					url = url, -- 3436
					status = status -- 3436
				} -- 3436
			end -- 3416
		end -- 3416
	end -- 3416
	return { -- 3415
		success = false, -- 3415
		message = "invalid call" -- 3415
	} -- 3415
end) -- 3415
local status = { -- 3438
	llm = llm, -- 3438
	localAgent = AgentLocalAgent -- 3438
} -- 3438
_module_0 = status -- 3439
status.transpileTSFile = transpileTSFile -- 3441
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3442
HttpServer:post("/build/plan", function(req) -- 3444
	do -- 3445
		local _type_0 = type(req) -- 3445
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3445
		if _tab_0 then -- 3445
			local path -- 3445
			do -- 3445
				local _obj_0 = req.body -- 3445
				local _type_1 = type(_obj_0) -- 3445
				if "table" == _type_1 or "userdata" == _type_1 then -- 3445
					path = _obj_0.path -- 3445
				end -- 3445
			end -- 3445
			if path ~= nil then -- 3445
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3446
					return invalidArguments -- 3446
				end -- 3446
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3447
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3448
				do -- 3449
					local _exp_0 = req.body.mode -- 3449
					if "editor" == _exp_0 then -- 3450
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3451
							return invalidArguments -- 3451
						end -- 3451
						return { -- 3452
							success = true, -- 3452
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3452
						} -- 3452
					elseif "cli" == _exp_0 then -- 3453
						return { -- 3454
							success = true, -- 3454
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3454
								"!**/API/**", -- 3454
								"!**/build/**", -- 3454
								"!**/dist/**", -- 3454
								"!**/target/**", -- 3454
								"!**/vendor/**" -- 3454
							}) -- 3454
						} -- 3454
					end -- 3449
				end -- 3449
				return { -- 3455
					success = true, -- 3455
					units = BuildPlan.planDirectoryBuild(path, project) -- 3455
				} -- 3455
			end -- 3445
		end -- 3445
	end -- 3445
	return invalidArguments -- 3444
end) -- 3444
HttpServer:postSchedule("/godot/project", function(req) -- 3458
	do -- 3459
		local _type_0 = type(req) -- 3459
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3459
		if _tab_0 then -- 3459
			local path -- 3459
			do -- 3459
				local _obj_0 = req.body -- 3459
				local _type_1 = type(_obj_0) -- 3459
				if "table" == _type_1 or "userdata" == _type_1 then -- 3459
					path = _obj_0.path -- 3459
				end -- 3459
			end -- 3459
			if path ~= nil then -- 3459
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3460
					return invalidArguments -- 3460
				end -- 3460
				local releaseAgent = AgentHost.acquire() -- 3461
				local _ <close> = setmetatable({ }, { -- 3462
					__close = function() -- 3462
						return releaseAgent() -- 3462
					end -- 3462
				}) -- 3462
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3463
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3464
				if not project then -- 3465
					return { -- 3465
						success = true, -- 3465
						found = false -- 3465
					} -- 3465
				end -- 3465
				if not (req.body.build == true) then -- 3466
					return { -- 3466
						success = true, -- 3466
						found = true, -- 3466
						projectRoot = project -- 3466
					} -- 3466
				end -- 3466
				local result -- 3467
				local promise = GodotBuild.buildGodotProject(project) -- 3468
				local onFulfilled -- 3469
				onFulfilled = function(_, value) -- 3469
					result = value -- 3470
				end -- 3469
				local onRejected -- 3471
				onRejected = function(_, err) -- 3471
					result = { -- 3472
						success = false, -- 3472
						message = tostring(err) -- 3472
					} -- 3472
				end -- 3471
				promise["then"](promise, onFulfilled, onRejected) -- 3473
				wait(function() -- 3474
					return result ~= nil -- 3474
				end) -- 3474
				result.found = true -- 3475
				result.projectRoot = project -- 3476
				return result -- 3477
			end -- 3459
		end -- 3459
	end -- 3459
	return invalidArguments -- 3458
end) -- 3458
status.buildAsync = function(path, projectRoot) -- 3479
	if projectRoot == nil then -- 3479
		projectRoot = nil -- 3479
	end -- 3479
	if not Content:exist(path) then -- 3480
		return { -- 3481
			success = false, -- 3481
			file = path, -- 3481
			message = "file not existed" -- 3481
		} -- 3481
	end -- 3480
	do -- 3482
		local _exp_0 = Path:getExt(path) -- 3482
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3482
			if '' == Path:getExt(Path:getName(path)) then -- 3483
				local content = Content:loadAsync(path) -- 3484
				if content then -- 3484
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3485
					if resultCodes then -- 3486
						return { -- 3487
							success = true, -- 3487
							file = path -- 3487
						} -- 3487
					else -- 3489
						return { -- 3489
							success = false, -- 3489
							file = path, -- 3489
							message = err -- 3489
						} -- 3489
					end -- 3486
				end -- 3484
			end -- 3483
		elseif "lua" == _exp_0 then -- 3490
			local content = Content:loadAsync(path) -- 3491
			if content then -- 3491
				do -- 3492
					local isTIC80 = CheckTIC80Code(content) -- 3492
					if isTIC80 then -- 3492
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3493
					end -- 3492
				end -- 3492
				local success, info -- 3494
				do -- 3494
					local _obj_0 = luaCheck(path, content) -- 3494
					success, info = _obj_0.success, _obj_0.info -- 3494
				end -- 3494
				if success then -- 3495
					return { -- 3496
						success = true, -- 3496
						file = path -- 3496
					} -- 3496
				elseif info and #info > 0 then -- 3497
					local messages = { } -- 3498
					for _index_0 = 1, #info do -- 3499
						local _des_0 = info[_index_0] -- 3499
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3499
						local lineText = "" -- 3500
						if line then -- 3501
							local currentLine = 1 -- 3502
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3503
								if currentLine == line then -- 3504
									lineText = text -- 3505
									break -- 3506
								end -- 3504
								currentLine = currentLine + 1 -- 3507
							end -- 3503
						end -- 3501
						if line then -- 3508
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3509
						else -- 3511
							messages[#messages + 1] = message -- 3511
						end -- 3508
					end -- 3499
					return { -- 3512
						success = false, -- 3512
						file = path, -- 3512
						message = table.concat(messages, "\n") -- 3512
					} -- 3512
				else -- 3514
					return { -- 3514
						success = false, -- 3514
						file = path, -- 3514
						message = "lua check failed" -- 3514
					} -- 3514
				end -- 3495
			end -- 3491
		elseif "yarn" == _exp_0 then -- 3515
			local content = Content:loadAsync(path) -- 3516
			if content then -- 3516
				local res, _, err = yarncompile(content, true) -- 3517
				if res then -- 3517
					return { -- 3518
						success = true, -- 3518
						file = path -- 3518
					} -- 3518
				else -- 3520
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3520
					local lineText = "" -- 3521
					if line then -- 3522
						local currentLine = 1 -- 3523
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3524
							if currentLine == line then -- 3525
								lineText = text -- 3526
								break -- 3527
							end -- 3525
							currentLine = currentLine + 1 -- 3528
						end -- 3524
					end -- 3522
					if node ~= "" then -- 3529
						node = "node: " .. tostring(node) .. ", " -- 3530
					else -- 3531
						node = "" -- 3531
					end -- 3529
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3532
					return { -- 3533
						success = false, -- 3533
						file = path, -- 3533
						message = message -- 3533
					} -- 3533
				end -- 3517
			end -- 3516
		end -- 3482
	end -- 3482
	return { -- 3534
		success = false, -- 3534
		file = path, -- 3534
		message = "invalid file to build" -- 3534
	} -- 3534
end -- 3479
HttpServer:postSchedule("/git/commit-files", function(req) -- 3536
	do -- 3537
		local _type_0 = type(req) -- 3537
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3537
		if _tab_0 then -- 3537
			local body = req.body -- 3537
			if body ~= nil then -- 3537
				local repoPath, commit = body.repoPath, body.commit -- 3538
				if gitInvalidRepoPath(repoPath) then -- 3539
					return { -- 3539
						success = false, -- 3539
						message = "invalid repoPath" -- 3539
					} -- 3539
				end -- 3539
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3540
					return { -- 3540
						success = false, -- 3540
						message = "invalid commit" -- 3540
					} -- 3540
				end -- 3540
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3541
				if not res.success then -- 3542
					return res -- 3542
				end -- 3542
				return { -- 3543
					success = true, -- 3543
					status = res.status, -- 3543
					data = res.status and res.status.data -- 3543
				} -- 3543
			end -- 3537
		end -- 3537
	end -- 3537
	return invalidArguments -- 3536
end) -- 3536
Director.systemScheduler:schedule(once(function() -- 3547
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3548
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3549
	local installedWebRoot = package.loaded["dora.installed_web_root"] -- 3550
	do -- 3551
		local webRoot = installedWebRoot and installedWebRoot() -- 3551
		if webRoot then -- 3551
			HttpServer.wwwPath = webRoot -- 3552
			print("Dora Dora is ready!") -- 3553
		elseif Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3554
			local storedAsset -- 3557
			storedAsset = function(file) -- 3557
				if Content:exist(file) then -- 3558
					return Content:load(file) -- 3559
				elseif Content:exist(file .. ".gz") then -- 3560
					return Content:load(file .. ".gz") -- 3561
				else -- 3562
					return "" -- 3562
				end -- 3558
			end -- 3557
			local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3563
			local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3564
			local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3565
			local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3566
			local readyContent = table.concat({ -- 3568
				App.version, -- 3568
				storedAsset(doraWeb), -- 3569
				storedAsset(heavyAssets), -- 3570
				storedAsset(runtimeIndex), -- 3571
				storedAsset(compilerIndex), -- 3572
				storedAsset(manifest) -- 3573
			}, "\n") -- 3567
			local needReload -- 3575
			if Content:exist(doraReady) then -- 3575
				needReload = readyContent ~= Content:load(doraReady) -- 3576
			else -- 3577
				needReload = true -- 3577
			end -- 3575
			if needReload then -- 3578
				Content:remove(Path(Content.appPath, ".www")) -- 3579
				Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3580
				Content:save(doraReady, readyContent) -- 3584
				print("Dora Dora is ready!") -- 3585
			end -- 3578
		end -- 3551
	end -- 3551
	if App.platform == "Emscripten" then -- 3586
		status.url = nil -- 3587
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3588
	end -- 3586
	HttpServer:clearStaticCacheControls() -- 3589
	HttpServer:setStaticCacheControl("no-cache") -- 3590
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3591
	if HttpServer:start(8866) then -- 3595
		local localIP = HttpServer.localIP -- 3596
		if localIP == "" then -- 3597
			localIP = "localhost" -- 3597
		end -- 3597
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3598
		return HttpServer:startWS(8868) -- 3599
	else -- 3601
		status.url = nil -- 3601
		return print("8866 Port not available!") -- 3602
	end -- 3595
end)) -- 3547
nativeExportFormats = function(root, cli) -- 3604
	if App.platform == "Web" then -- 3605
		return nil -- 3605
	end -- 3605
	root = Path(root, "") -- 3606
	local relative = relativeToRoot(root, Content.writablePath) -- 3607
	if relative == "" then -- 3608
		return nil -- 3609
	end -- 3608
	if relative then -- 3610
		for part in relative:gmatch("[^/\\]+") do -- 3612
			if part:sub(1, 1) == "." then -- 3613
				return nil -- 3613
			end -- 3613
		end -- 3612
	elseif not cli then -- 3614
		return nil -- 3615
	end -- 3610
	return { -- 3616
		"windows", -- 3616
		"android" -- 3616
	} -- 3616
end -- 3604
nativeExportInfo = function(projectRoot) -- 3618
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3619
	local formats -- 3620
	if project and project.kind == "dora" then -- 3620
		formats = nativeExportFormats(projectRoot) -- 3620
	end -- 3620
	local legacy -- 3621
	if formats then -- 3621
		local _exp_0 = App.platform -- 3622
		if "Windows" == _exp_0 then -- 3623
			legacy = "windows" -- 3623
		elseif "Android" == _exp_0 then -- 3624
			legacy = "android" -- 3624
		end -- 3622
	end -- 3621
	return { -- 3625
		success = true, -- 3625
		found = true, -- 3625
		projectRoot = projectRoot, -- 3625
		title = Path:getFilename(projectRoot), -- 3625
		nativeExports = formats, -- 3625
		nativeExport = legacy, -- 3625
		androidExportOnDevice = App.platform == "Android" -- 3625
	} -- 3625
end -- 3618
local _anon_func_23 = function(format, formats) -- 3637
	for _index_0 = 1, #formats do -- 3637
		if formats[_index_0] == format then -- 3637
			return true -- 3637
		end -- 3637
	end -- 3637
	return false -- 3637
end -- 3637
local _anon_func_24 = function() -- 3639
	local _val_0 = App.platform -- 3639
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3639
end -- 3639
local registerNativeExportRoutes -- 3628
registerNativeExportRoutes = function() -- 3628
	local nativeExporting = false -- 3629
	local exportTemplateJobs = { } -- 3630
	local exportGame -- 3632
	exportGame = function(req, signing, job) -- 3632
		do -- 3633
			local _type_0 = type(req) -- 3633
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3633
			if _tab_0 then -- 3633
				local path -- 3633
				do -- 3633
					local _obj_0 = req.body -- 3633
					local _type_1 = type(_obj_0) -- 3633
					if "table" == _type_1 or "userdata" == _type_1 then -- 3633
						path = _obj_0.path -- 3633
					end -- 3633
				end -- 3633
				local format -- 3633
				do -- 3633
					local _obj_0 = req.body -- 3633
					local _type_1 = type(_obj_0) -- 3633
					if "table" == _type_1 or "userdata" == _type_1 then -- 3633
						format = _obj_0.format -- 3633
					end -- 3633
				end -- 3633
				if path ~= nil and format ~= nil then -- 3633
					if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3634
						return invalidArguments -- 3634
					end -- 3634
					local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3635
					local web -- 3636
					web = ("html" == format or "http" == format) -- 3636
					if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3637
						return invalidArguments -- 3637
					end -- 3637
					if signing then -- 3638
						if not (format == "android" and _anon_func_24()) then -- 3639
							return invalidArguments -- 3639
						end -- 3639
						local android = req.body.android -- 3640
						if not (type(android) == "table" and type(android.game) == "table") then -- 3641
							return invalidArguments -- 3641
						end -- 3641
						if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3642
							return invalidArguments -- 3642
						end -- 3642
						if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3643
							return invalidArguments -- 3643
						end -- 3643
					elseif format == "android" and App.platform ~= "Android" then -- 3644
						return { -- 3645
							success = false, -- 3645
							message = "Use the local APK signing endpoint" -- 3645
						} -- 3645
					end -- 3638
					local zh = App.locale:match("^zh") -- 3646
					local project = Director:findProjectEntry(path, false) -- 3647
					local entry -- 3648
					if project and project.kind == "dora" then -- 3648
						entry = Path:replaceExt(project.file, "") -- 3648
					end -- 3648
					if not entry then -- 3649
						return { -- 3650
							success = false, -- 3650
							message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3650
						} -- 3650
					end -- 3649
					local template -- 3651
					if job then -- 3652
						template = { -- 3654
							chooseSource = function(target, message) -- 3654
								job.target = target -- 3655
								job.attempt = (job.attempt or 0) + 1 -- 3656
								job.message = message -- 3657
								job.source = nil -- 3658
								job.progress = 0 -- 3659
								local expires = App.runningTime + 180 -- 3660
								wait(function() -- 3661
									return job.source or job.canceled or App.runningTime >= expires -- 3661
								end) -- 3661
								if not (job.source or job.canceled) then -- 3662
									error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3663
								end -- 3662
								return job.source -- 3664
							end, -- 3654
							onProgress = function(status) -- 3665
								job.progress = status.progress -- 3666
								if status.progress >= 1 then -- 3667
									job.target = nil -- 3667
								end -- 3667
							end -- 3665
						} -- 3653
					end -- 3652
					local title = Path:getFilename(path) -- 3669
					local exporter = require("Script.Dev.NativeGameExport") -- 3670
					if format == "android" and not signing then -- 3671
						local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3672
						if ok then -- 3673
							return { -- 3673
								success = true -- 3673
							} -- 3673
						end -- 3673
						return { -- 3674
							success = false, -- 3674
							canceled = job and job.canceled, -- 3674
							message = tostring(result) -- 3674
						} -- 3674
					end -- 3671
					local newId = require("dora.new_game_id") -- 3675
					local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3676
					if not Content:mkdir(destination) then -- 3677
						return { -- 3678
							success = false, -- 3678
							message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3678
						} -- 3678
					end -- 3677
					local ok, result = pcall(function() -- 3679
						if format == "windows" then -- 3680
							local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3681
							return { -- 3682
								success = true, -- 3682
								archive = archive -- 3682
							} -- 3682
						end -- 3680
						local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3683
						return { -- 3684
							success = true, -- 3684
							archive = archive, -- 3684
							signingKey = signingKey -- 3684
						} -- 3684
					end) -- 3679
					if ok then -- 3685
						return result -- 3685
					end -- 3685
					Content:remove(destination) -- 3686
					return { -- 3687
						success = false, -- 3687
						canceled = job and job.canceled, -- 3687
						message = tostring(result) -- 3687
					} -- 3687
				end -- 3633
			end -- 3633
		end -- 3633
		return invalidArguments -- 3688
	end -- 3632
	local releaseExportJob -- 3690
	releaseExportJob = function(job, removeArchive) -- 3690
		exportTemplateJobs[job.id] = nil -- 3691
		if removeArchive and job.result.archive then -- 3692
			Content:remove(Path:getPath(job.result.archive)) -- 3693
		end -- 3692
		job.result = nil -- 3694
	end -- 3690
	local handleNativeExport -- 3696
	handleNativeExport = function(req, signing) -- 3696
		if signing == nil then -- 3696
			signing = false -- 3696
		end -- 3696
		local body = req.body -- 3697
		if not (type(body) == "table") then -- 3698
			return invalidArguments -- 3698
		end -- 3698
		local id = body.templateJob -- 3699
		if id ~= nil then -- 3700
			if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3701
				return invalidArguments -- 3701
			end -- 3701
		end -- 3700
		do -- 3702
			local action = body.templateAction -- 3702
			if action then -- 3702
				local job = exportTemplateJobs[id] -- 3703
				if not (job and job.signing == signing) then -- 3704
					return invalidArguments -- 3704
				end -- 3704
				if action == "status" then -- 3705
					local result = job.result -- 3706
					if result then -- 3706
						if body.retainResult == true then -- 3707
							if not job.read then -- 3709
								job.read = true -- 3710
								job.expires = App.runningTime + 21 * 60 -- 3711
							end -- 3709
						else -- 3713
							releaseExportJob(job, false) -- 3714
						end -- 3707
						return { -- 3715
							success = true, -- 3715
							result = result, -- 3715
							retained = body.retainResult == true -- 3715
						} -- 3715
					end -- 3706
				elseif action == "finish" then -- 3716
					if not (job.result and job.read) then -- 3717
						return invalidArguments -- 3717
					end -- 3717
					releaseExportJob(job, true) -- 3718
					return { -- 3719
						success = true -- 3719
					} -- 3719
				elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3720
					if not (job.target and not job.source and not job.canceled and not job.result) then -- 3721
						return invalidArguments -- 3721
					end -- 3721
					if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3722
						return invalidArguments -- 3722
					end -- 3722
					if action == "cancel" then -- 3723
						job.canceled = true -- 3724
					else -- 3726
						job.source = action -- 3726
						job.message = nil -- 3727
					end -- 3723
				else -- 3729
					return invalidArguments -- 3729
				end -- 3705
				return { -- 3730
					success = true, -- 3730
					target = job.target, -- 3730
					source = job.source, -- 3730
					progress = job.progress, -- 3730
					canceled = job.canceled, -- 3730
					attempt = job.attempt, -- 3730
					message = job.message -- 3730
				} -- 3730
			end -- 3702
		end -- 3702
		do -- 3731
			local existing = exportTemplateJobs[id] -- 3731
			if existing then -- 3731
				if not (existing.signing == signing) then -- 3732
					return invalidArguments -- 3732
				end -- 3732
				return { -- 3733
					success = true, -- 3733
					pending = true -- 3733
				} -- 3733
			end -- 3731
		end -- 3731
		if nativeExporting then -- 3734
			local zh = App.locale:match("^zh") -- 3735
			return { -- 3736
				success = false, -- 3736
				message = zh and "正在导出游戏" or "A game export is in progress" -- 3736
			} -- 3736
		end -- 3734
		nativeExporting = true -- 3737
		if not id then -- 3738
			local _ <close> = setmetatable({ }, { -- 3739
				__close = function() -- 3739
					nativeExporting = false -- 3739
				end -- 3739
			}) -- 3739
			return exportGame(req, signing) -- 3740
		end -- 3738
		local job = { -- 3741
			id = id, -- 3741
			signing = signing -- 3741
		} -- 3741
		exportTemplateJobs[id] = job -- 3742
		Director.systemScheduler:schedule(once(function() -- 3745
			local ok, result = pcall(exportGame, req, signing, job) -- 3746
			req = nil -- 3747
			job.result = ok and result or { -- 3748
				success = false, -- 3748
				message = tostring(result) -- 3748
			} -- 3748
			result = nil -- 3749
			nativeExporting = false -- 3750
			job.expires = App.runningTime + 120 -- 3751
			while exportTemplateJobs[id] == job do -- 3752
				local remaining = job.expires - App.runningTime -- 3753
				if remaining <= 0 then -- 3754
					releaseExportJob(job, true) -- 3755
					break -- 3756
				end -- 3754
				sleep(remaining) -- 3757
			end -- 3752
		end)) -- 3745
		return { -- 3758
			success = true, -- 3758
			pending = true -- 3758
		} -- 3758
	end -- 3696
	HttpServer:postSchedule("/native-game/export", function(req) -- 3760
		return handleNativeExport(req) -- 3760
	end) -- 3760
	return HttpServer:postSchedule("/native-game/sign", function(req) -- 3761
		return handleNativeExport(req, true) -- 3761
	end) -- 3761
end -- 3628
registerNativeExportRoutes() -- 3763
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3765
HttpServer:postSchedule("/community", function(req) -- 3767
	local Catalog = require("Tools.ResourceDownloader.CatalogSync") -- 3768
	local Installer = require("Tools.ResourceDownloader.GitInstaller") -- 3769
	local resolve -- 3770
	resolve = function(promise) -- 3770
		local result -- 3771
		promise["then"](promise, (function(_, value) -- 3772
			result = value -- 3772
		end), (function(_, err) -- 3772
			result = { -- 3772
				success = false, -- 3772
				message = tostring(err) -- 3772
			} -- 3772
		end)) -- 3772
		wait(function() -- 3773
			return result ~= nil -- 3773
		end) -- 3773
		return result -- 3774
	end -- 3770
	local action, id, version -- 3775
	do -- 3775
		local _obj_0 = req.body -- 3775
		action, id, version = _obj_0.action, _obj_0.id, _obj_0.version -- 3775
	end -- 3775
	if action ~= "list" and action ~= "refresh" and action ~= "install" then -- 3776
		return invalidArguments -- 3777
	end -- 3776
	local data = Catalog.loadCachedCatalog() -- 3778
	if action == "refresh" or (action == "list" and not data.success) then -- 3779
		data = resolve(Catalog.syncCatalog({ -- 3780
			force = action == "refresh" -- 3780
		})) -- 3780
	end -- 3779
	if not data.success then -- 3781
		return data -- 3781
	end -- 3781
	local items = { } -- 3782
	local _list_0 = data.snapshot.catalog.resources -- 3783
	for _index_0 = 1, #_list_0 do -- 3783
		local resource = _list_0[_index_0] -- 3783
		if resource.status == "blocked" then -- 3784
			goto _continue_0 -- 3784
		end -- 3784
		if action == "install" then -- 3785
			if not (resource.id == id) then -- 3786
				goto _continue_0 -- 3786
			end -- 3786
			if resource.status == "unavailable" then -- 3787
				return invalidArguments -- 3787
			end -- 3787
			local _list_1 = resource.versions -- 3788
			for _index_1 = 1, #_list_1 do -- 3788
				local release = _list_1[_index_1] -- 3788
				if release.name == version then -- 3789
					return resolve(Installer.installResource(resource, release, { -- 3791
						onProgress = function(_, status) -- 3791
							return emit("AppWS", "Send", json.encode({ -- 3792
								name = "CommunityProgress", -- 3792
								id = id, -- 3792
								progress = status.progress, -- 3792
								message = status.message -- 3792
							})) -- 3792
						end -- 3791
					})) -- 3790
				end -- 3789
			end -- 3788
			return invalidArguments -- 3793
		end -- 3785
		local path = Installer.getResourceInstallPath(resource.id) -- 3794
		if Installer.isResourceInstalled(resource.id) then -- 3795
			resource.installedPath = path -- 3795
		end -- 3795
		if resource.bannerPath then -- 3796
			local name = "community-" .. tostring(resource.id) .. ".jpg" -- 3797
			local target = Path(HttpServer.wwwPath, name) -- 3798
			if (action ~= "refresh" and Content:exist(target)) or Content:copyAsync(resource.bannerPath, target) then -- 3799
				resource.banner = "/" .. tostring(name) .. "?v=" .. tostring(data.snapshot.commit) -- 3800
			end -- 3799
		end -- 3796
		resource.bannerPath, resource.projectPath = nil, nil -- 3801
		items[#items + 1] = resource -- 3802
		::_continue_0:: -- 3784
	end -- 3783
	if action == "install" then -- 3803
		return invalidArguments -- 3804
	end -- 3803
	return { -- 3805
		success = true, -- 3805
		items = items, -- 3805
		message = data.message -- 3805
	} -- 3805
end) -- 3767
local _anon_func_25 = function(Entry, req) -- 3810
	if req.body.reveal == true then -- 3810
		return Entry.getAuthCode() -- 3810
	else -- 3810
		return nil -- 3810
	end -- 3810
end -- 3810
HttpServer:post("/browser-access", function(req) -- 3807
	if not req.localAccess then -- 3808
		return { -- 3808
			success = false -- 3808
		} -- 3808
	end -- 3808
	local Entry = require("Script.Dev.Entry") -- 3809
	return { -- 3810
		success = true, -- 3810
		url = status.url, -- 3810
		code = _anon_func_25(Entry, req) -- 3810
	} -- 3810
end) -- 3807
return _module_0 -- 1
