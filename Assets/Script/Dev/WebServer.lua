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
	local recentProjects = require("Script.Dev.RecentProjects") -- 1520
	HttpServer:post("/info", function(req) -- 1522
		local Entry = require("Script.Dev.Entry") -- 1523
		local config = Entry.getConfig() -- 1524
		local body = req and req.body -- 1525
		if "table" == type(body) then -- 1526
			if body.webIDETourCompleted ~= nil then -- 1527
				config.webIDETourCompleted = body.webIDETourCompleted == true -- 1528
			end -- 1527
			local leftTab = body.webIDELeftTab -- 1529
			if leftTab == "projects" or leftTab == "explorer" then -- 1530
				config.webIDELeftTab = leftTab -- 1531
			end -- 1530
			if "table" == type(body.webIDEOpenedProject) then -- 1532
				local records = recentProjects.parse(config.webIDERecentProjects) -- 1533
				table.insert(records, 1, body.webIDEOpenedProject) -- 1534
				body.webIDERecentProjects = records -- 1535
			end -- 1532
			if body.webIDERecentProjects ~= nil then -- 1536
				local sanitized = recentProjects.sanitize(body.webIDERecentProjects) -- 1537
				if #sanitized == 0 then -- 1538
					config.webIDERecentProjects = "[]" -- 1538
				else -- 1538
					config.webIDERecentProjects = json.encode(sanitized) -- 1538
				end -- 1538
			end -- 1536
		end -- 1526
		local webProfiler, drawerWidth, webIDETourCompleted, webIDELeftTab, webIDERecentProjects = config.webProfiler, config.drawerWidth, config.webIDETourCompleted, config.webIDELeftTab, config.webIDERecentProjects -- 1539
		if not (webIDELeftTab == "projects" or webIDELeftTab == "explorer") then -- 1540
			webIDELeftTab = "projects" -- 1541
		end -- 1540
		local engineDev = Entry.getEngineDev() -- 1542
		Entry.connectWebIDE("table" == type(body) and body.embedded == true) -- 1543
		return { -- 1545
			platform = App.platform, -- 1545
			locale = App.locale, -- 1546
			version = App.version, -- 1547
			debugging = App.debugging, -- 1547
			localAccess = req.localAccess == true, -- 1547
			engineDev = engineDev, -- 1548
			webProfiler = webProfiler, -- 1549
			drawerWidth = drawerWidth, -- 1550
			webIDETourCompleted = webIDETourCompleted == true, -- 1551
			webIDELeftTab = webIDELeftTab, -- 1552
			webIDERecentProjects = recentProjects.parse(webIDERecentProjects) -- 1553
		} -- 1544
	end) -- 1522
end -- 1519
HttpServer:post("/workspace", function(req) -- 1555
	if not (App.platform == "Windows" or App.platform == "macOS" or App.platform == "Linux") then -- 1556
		return { -- 1556
			success = false, -- 1556
			code = "UNSUPPORTED_PLATFORM" -- 1556
		} -- 1556
	end -- 1556
	local Entry = require("Script.Dev.Entry") -- 1557
	do -- 1558
		local _type_0 = type(req) -- 1558
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1558
		if _tab_0 then -- 1558
			local action -- 1558
			do -- 1558
				local _obj_0 = req.body -- 1558
				local _type_1 = type(_obj_0) -- 1558
				if "table" == _type_1 or "userdata" == _type_1 then -- 1558
					action = _obj_0.action -- 1558
				end -- 1558
			end -- 1558
			local requestId -- 1558
			do -- 1558
				local _obj_0 = req.body -- 1558
				local _type_1 = type(_obj_0) -- 1558
				if "table" == _type_1 or "userdata" == _type_1 then -- 1558
					requestId = _obj_0.requestId -- 1558
				end -- 1558
			end -- 1558
			if action ~= nil and requestId ~= nil then -- 1558
				if not (("choose" == action or "default" == action) and type(requestId) == "string") then -- 1559
					return invalidArguments -- 1559
				end -- 1559
				local allowedConnections = req.body.embedded == true and 1 or 0 -- 1561
				thread(function() -- 1563
					sleep() -- 1564
					local finish -- 1565
					finish = function(result) -- 1565
						result.name = "WorkspaceResult" -- 1566
						result.requestId = requestId -- 1567
						return emit("AppWS", "Send", json.encode(result)) -- 1568
					end -- 1565
					if action == "choose" then -- 1569
						return Entry.chooseWorkspace(finish, allowedConnections) -- 1570
					elseif HttpServer.wsConnectionCount > allowedConnections then -- 1571
						return finish({ -- 1572
							success = false, -- 1572
							code = "WEB_IDE_CONNECTED" -- 1572
						}) -- 1572
					else -- 1574
						Entry.setWorkspace(Content.appPath) -- 1574
						return finish({ -- 1575
							success = true -- 1575
						}) -- 1575
					end -- 1569
				end) -- 1563
				return { -- 1576
					success = true -- 1576
				} -- 1576
			end -- 1558
		end -- 1558
	end -- 1558
	return invalidArguments -- 1555
end) -- 1555
local ensureLLMConfigTable -- 1578
ensureLLMConfigTable = function() -- 1578
	local columns = DB:query("PRAGMA table_info(LLMConfig)") -- 1579
	if columns and #columns > 0 then -- 1580
		local expected = { -- 1582
			id = true, -- 1582
			name = true, -- 1583
			url = true, -- 1584
			model = true, -- 1585
			api_key = true, -- 1586
			context_window = true, -- 1587
			temperature = true, -- 1588
			max_tokens = true, -- 1589
			reasoning_effort = true, -- 1590
			custom_options = true, -- 1591
			supports_function_calling = true, -- 1592
			active = true, -- 1593
			created_at = true, -- 1594
			updated_at = true -- 1595
		} -- 1581
		local existing = { } -- 1597
		local valid = true -- 1598
		for _index_0 = 1, #columns do -- 1599
			local row = columns[_index_0] -- 1599
			local columnName = tostring(row[2]) -- 1600
			existing[columnName] = true -- 1601
			if not expected[columnName] then -- 1602
				valid = false -- 1603
				break -- 1604
			end -- 1602
		end -- 1599
		if valid then -- 1605
			if not existing.context_window then -- 1606
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN context_window INTEGER NOT NULL DEFAULT 64000") -- 1607
			end -- 1606
			if not existing.temperature then -- 1608
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN temperature REAL NOT NULL DEFAULT 0.1") -- 1609
			end -- 1608
			if not existing.max_tokens then -- 1610
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN max_tokens INTEGER NOT NULL DEFAULT 64000") -- 1611
			end -- 1610
			if not existing.reasoning_effort then -- 1612
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN reasoning_effort TEXT NOT NULL DEFAULT ''") -- 1613
			end -- 1612
			if not existing.custom_options then -- 1614
				DB:exec("ALTER TABLE LLMConfig ADD COLUMN custom_options TEXT NOT NULL DEFAULT ''") -- 1615
			end -- 1614
		else -- 1617
			DB:exec("DROP TABLE IF EXISTS LLMConfig") -- 1617
		end -- 1605
	end -- 1580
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
	]]) -- 1618
	require("Agent.Config.LLMConfigMigration").upgradeLLMConfig() -- 1637
	return require("Agent.Config.LLMConfigNames").upgradeLLMConfigNames() -- 1638
end -- 1578
local normalizeContextWindow -- 1640
normalizeContextWindow = function(value) -- 1640
	local contextWindow = tonumber(value) -- 1641
	if contextWindow == nil or contextWindow < 64000 then -- 1642
		return 64000 -- 1643
	end -- 1642
	return math.max(64000, math.floor(contextWindow)) -- 1644
end -- 1640
local normalizeTemperature -- 1646
normalizeTemperature = function(value) -- 1646
	local temperature = tonumber(value) -- 1647
	if temperature == nil then -- 1648
		return 0.1 -- 1649
	end -- 1648
	return math.max(0, math.min(2, temperature)) -- 1650
end -- 1646
local normalizeMaxTokens -- 1652
normalizeMaxTokens = function(value) -- 1652
	local maxTokens = tonumber(value) -- 1653
	if maxTokens == nil or maxTokens < 1 then -- 1654
		return 64000 -- 1655
	end -- 1654
	return math.max(1, math.floor(maxTokens)) -- 1656
end -- 1652
local normalizeReasoningEffort -- 1658
normalizeReasoningEffort = function(value) -- 1658
	if value == nil then -- 1659
		return "" -- 1660
	end -- 1659
	local effort = tostring(value) -- 1661
	return effort:match("^%s*(.-)%s*$") or "" -- 1662
end -- 1658
local normalizeCustomOptions -- 1664
normalizeCustomOptions = function(value) -- 1664
	if value == nil then -- 1665
		return "" -- 1666
	end -- 1665
	local options = tostring(value) -- 1667
	options = options:match("^%s*(.-)%s*$") or "" -- 1668
	return options -- 1669
end -- 1664
local validateCustomOptions -- 1671
validateCustomOptions = function(value) -- 1671
	local options = normalizeCustomOptions(value) -- 1672
	if options == "" then -- 1673
		return true -- 1673
	end -- 1673
	if not options:match("^%s*{") then -- 1674
		return false -- 1674
	end -- 1674
	local decoded = json.decode(options) -- 1675
	return type(decoded) == "table" -- 1676
end -- 1671
local llm = { } -- 1678
llm.list = function() -- 1679
	ensureLLMConfigTable() -- 1680
	local rows = DB:query("\n		select id, name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options\n		from LLMConfig\n		order by id asc") -- 1681
	local items -- 1685
	if rows and #rows > 0 then -- 1685
		local _accum_0 = { } -- 1686
		local _len_0 = 1 -- 1686
		for _index_0 = 1, #rows do -- 1686
			local _des_0 = rows[_index_0] -- 1686
			local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5], _des_0[6], _des_0[7], _des_0[8], _des_0[9], _des_0[10] -- 1686
			_accum_0[_len_0] = { -- 1687
				id = id, -- 1687
				name = name, -- 1687
				url = url, -- 1687
				model = model, -- 1687
				key = key, -- 1687
				contextWindow = normalizeContextWindow(contextWindow), -- 1687
				temperature = normalizeTemperature(temperature), -- 1687
				maxTokens = normalizeMaxTokens(maxTokens), -- 1687
				reasoningEffort = normalizeReasoningEffort(reasoningEffort), -- 1687
				customOptions = normalizeCustomOptions(customOptions) -- 1687
			} -- 1687
			_len_0 = _len_0 + 1 -- 1687
		end -- 1686
		items = _accum_0 -- 1685
	end -- 1685
	return { -- 1688
		success = true, -- 1688
		items = items -- 1688
	} -- 1688
end -- 1679
llm.create = function(req) -- 1690
	ensureLLMConfigTable() -- 1691
	do -- 1692
		local _type_0 = type(req) -- 1692
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1692
		if _tab_0 then -- 1692
			local body = req.body -- 1692
			if body ~= nil then -- 1692
				local name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1693
				local now = os.time() -- 1694
				if name == nil or url == nil or model == nil or key == nil then -- 1695
					return invalidArguments -- 1696
				end -- 1695
				local names = require("Agent.Config.LLMConfigNames") -- 1697
				name = names.normalizeLLMConfigName(name) -- 1698
				if not name then -- 1699
					return { -- 1699
						success = false, -- 1699
						code = "INVALID_LLM_CONFIG_NAME", -- 1699
						message = "LLM configuration name must be a non-empty string" -- 1699
					} -- 1699
				end -- 1699
				local nameCheck = names.checkLLMConfigName(name) -- 1700
				if not nameCheck.success then -- 1701
					return nameCheck -- 1701
				end -- 1701
				contextWindow = normalizeContextWindow(contextWindow) -- 1702
				temperature = normalizeTemperature(temperature) -- 1703
				maxTokens = normalizeMaxTokens(maxTokens) -- 1704
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1705
				customOptions = normalizeCustomOptions(customOptions) -- 1706
				if not validateCustomOptions(customOptions) then -- 1707
					return { -- 1707
						success = false, -- 1707
						message = "customOptions must be a JSON object" -- 1707
					} -- 1707
				end -- 1707
				local affected = DB:exec("\n			insert into LLMConfig (\n				name, url, model, api_key, context_window, temperature, max_tokens, reasoning_effort, custom_options, active, created_at, updated_at\n			) values (\n				?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?\n			)", { -- 1714
					tostring(name), -- 1714
					tostring(url), -- 1715
					tostring(model), -- 1716
					tostring(key), -- 1717
					contextWindow, -- 1718
					temperature, -- 1719
					maxTokens, -- 1720
					reasoningEffort, -- 1721
					customOptions, -- 1722
					1, -- 1723
					now, -- 1724
					now -- 1725
				}) -- 1708
				if affected < 0 then -- 1727
					nameCheck = names.checkLLMConfigName(name) -- 1728
					if not nameCheck.success then -- 1729
						return nameCheck -- 1729
					end -- 1729
				end -- 1727
				return { -- 1730
					success = affected > 0 -- 1730
				} -- 1730
			end -- 1692
		end -- 1692
	end -- 1692
	return invalidArguments -- 1690
end -- 1690
llm.update = function(req) -- 1732
	ensureLLMConfigTable() -- 1733
	do -- 1734
		local _type_0 = type(req) -- 1734
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1734
		if _tab_0 then -- 1734
			local body = req.body -- 1734
			if body ~= nil then -- 1734
				local id, name, url, model, key, contextWindow, temperature, maxTokens, reasoningEffort, customOptions = body.id, body.name, body.url, body.model, body.key, body.contextWindow, body.temperature, body.maxTokens, body.reasoningEffort, body.customOptions -- 1735
				local now = os.time() -- 1736
				id = tonumber(id) -- 1737
				if id == nil or id <= 0 or id ~= math.floor(id) then -- 1738
					return invalidArguments -- 1738
				end -- 1738
				local names = require("Agent.Config.LLMConfigNames") -- 1739
				name = names.normalizeLLMConfigName(name) -- 1740
				if not name then -- 1741
					return { -- 1741
						success = false, -- 1741
						code = "INVALID_LLM_CONFIG_NAME", -- 1741
						message = "LLM configuration name must be a non-empty string" -- 1741
					} -- 1741
				end -- 1741
				local nameCheck = names.checkLLMConfigName(name, id) -- 1742
				if not nameCheck.success then -- 1743
					return nameCheck -- 1743
				end -- 1743
				contextWindow = normalizeContextWindow(contextWindow) -- 1744
				temperature = normalizeTemperature(temperature) -- 1745
				maxTokens = normalizeMaxTokens(maxTokens) -- 1746
				reasoningEffort = normalizeReasoningEffort(reasoningEffort) -- 1747
				customOptions = normalizeCustomOptions(customOptions) -- 1748
				if not validateCustomOptions(customOptions) then -- 1749
					return { -- 1749
						success = false, -- 1749
						message = "customOptions must be a JSON object" -- 1749
					} -- 1749
				end -- 1749
				local affected = DB:exec("\n			update LLMConfig\n			set name = ?, url = ?, model = ?, api_key = ?, context_window = ?, temperature = ?, max_tokens = ?, reasoning_effort = ?, custom_options = ?, updated_at = ?\n			where id = ?", { -- 1754
					tostring(name), -- 1754
					tostring(url), -- 1755
					tostring(model), -- 1756
					tostring(key), -- 1757
					contextWindow, -- 1758
					temperature, -- 1759
					maxTokens, -- 1760
					reasoningEffort, -- 1761
					customOptions, -- 1762
					now, -- 1763
					id -- 1764
				}) -- 1750
				if affected < 0 then -- 1766
					nameCheck = names.checkLLMConfigName(name, id) -- 1767
					if not nameCheck.success then -- 1768
						return nameCheck -- 1768
					end -- 1768
				end -- 1766
				return { -- 1769
					success = affected > 0 -- 1769
				} -- 1769
			end -- 1734
		end -- 1734
	end -- 1734
	return invalidArguments -- 1732
end -- 1732
llm.delete = function(req) -- 1771
	ensureLLMConfigTable() -- 1772
	do -- 1773
		local _type_0 = type(req) -- 1773
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1773
		if _tab_0 then -- 1773
			local id -- 1773
			do -- 1773
				local _obj_0 = req.body -- 1773
				local _type_1 = type(_obj_0) -- 1773
				if "table" == _type_1 or "userdata" == _type_1 then -- 1773
					id = _obj_0.id -- 1773
				end -- 1773
			end -- 1773
			if id ~= nil then -- 1773
				id = tonumber(id) -- 1774
				if id == nil then -- 1775
					return invalidArguments -- 1775
				end -- 1775
				local affected = DB:exec("delete from LLMConfig where id = ?", { -- 1776
					id -- 1776
				}) -- 1776
				return { -- 1777
					success = affected >= 0 -- 1777
				} -- 1777
			end -- 1773
		end -- 1773
	end -- 1773
	return invalidArguments -- 1771
end -- 1771
for action, handler in pairs(llm) do -- 1779
	HttpServer:post("/llm/" .. action, handler) -- 1780
end -- 1779
HttpServer:post("/local-agent/list", function() -- 1782
	return { -- 1783
		success = true, -- 1783
		supported = AgentLocalAgent.isLocalAgentSupported(), -- 1783
		items = AgentLocalAgent.listConfigs() -- 1783
	} -- 1783
end) -- 1782
HttpServer:post("/local-agent/save", function(req) -- 1785
	do -- 1786
		local _type_0 = type(req) -- 1786
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1786
		if _tab_0 then -- 1786
			local body = req.body -- 1786
			if body ~= nil then -- 1786
				return AgentLocalAgent.saveConfig(body) -- 1787
			end -- 1786
		end -- 1786
	end -- 1786
	return invalidArguments -- 1785
end) -- 1785
HttpServer:post("/local-agent/delete", function(req) -- 1789
	do -- 1790
		local _type_0 = type(req) -- 1790
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1790
		if _tab_0 then -- 1790
			local id -- 1790
			do -- 1790
				local _obj_0 = req.body -- 1790
				local _type_1 = type(_obj_0) -- 1790
				if "table" == _type_1 or "userdata" == _type_1 then -- 1790
					id = _obj_0.id -- 1790
				end -- 1790
			end -- 1790
			if id ~= nil then -- 1790
				return AgentLocalAgent.deleteConfig(id) -- 1791
			end -- 1790
		end -- 1790
	end -- 1790
	return invalidArguments -- 1789
end) -- 1789
HttpServer:postSchedule("/local-agent/verify", function(req) -- 1793
	do -- 1794
		local _type_0 = type(req) -- 1794
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1794
		if _tab_0 then -- 1794
			local id -- 1794
			do -- 1794
				local _obj_0 = req.body -- 1794
				local _type_1 = type(_obj_0) -- 1794
				if "table" == _type_1 or "userdata" == _type_1 then -- 1794
					id = _obj_0.id -- 1794
				end -- 1794
			end -- 1794
			if id ~= nil then -- 1794
				return AgentLocalAgent.verifyConfig(id, req.body.projectRoot) -- 1795
			end -- 1794
		end -- 1794
	end -- 1794
	return invalidArguments -- 1793
end) -- 1793
HttpServer:post("/stat", function(req) -- 1797
	do -- 1798
		local _type_0 = type(req) -- 1798
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1798
		if _tab_0 then -- 1798
			local path -- 1798
			do -- 1798
				local _obj_0 = req.body -- 1798
				local _type_1 = type(_obj_0) -- 1798
				if "table" == _type_1 or "userdata" == _type_1 then -- 1798
					path = _obj_0.path -- 1798
				end -- 1798
			end -- 1798
			if path ~= nil then -- 1798
				if not Content:exist(path) then -- 1799
					return { -- 1800
						success = false, -- 1800
						message = "target not existed" -- 1800
					} -- 1800
				end -- 1799
				if Content:isdir(path) then -- 1801
					return { -- 1802
						success = false, -- 1802
						message = "failed to stat a directory" -- 1802
					} -- 1802
				end -- 1801
				local size, isBinary = Content:getAttr(path) -- 1803
				if size then -- 1803
					return { -- 1804
						success = true, -- 1804
						size = size, -- 1804
						isBinary = isBinary -- 1804
					} -- 1804
				end -- 1803
			end -- 1798
		end -- 1798
	end -- 1798
	return { -- 1797
		success = false, -- 1797
		message = "failed to stat" -- 1797
	} -- 1797
end) -- 1797
HttpServer:post("/new", function(req) -- 1806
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
			local content -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					content = _obj_0.content -- 1807
				end -- 1807
			end -- 1807
			local folder -- 1807
			do -- 1807
				local _obj_0 = req.body -- 1807
				local _type_1 = type(_obj_0) -- 1807
				if "table" == _type_1 or "userdata" == _type_1 then -- 1807
					folder = _obj_0.folder -- 1807
				end -- 1807
			end -- 1807
			if path ~= nil and content ~= nil and folder ~= nil then -- 1807
				if Content:exist(path) then -- 1808
					return { -- 1809
						success = false, -- 1809
						message = "TargetExisted" -- 1809
					} -- 1809
				end -- 1808
				local parent = Path:getPath(path) -- 1810
				local files = Content:getFiles(parent) -- 1811
				if folder then -- 1812
					local name = Path:getFilename(path):lower() -- 1813
					for _index_0 = 1, #files do -- 1814
						local file = files[_index_0] -- 1814
						if name == Path:getFilename(file):lower() then -- 1815
							return { -- 1816
								success = false, -- 1816
								message = "TargetExisted" -- 1816
							} -- 1816
						end -- 1815
					end -- 1814
					if Content:mkdir(path) then -- 1817
						return { -- 1818
							success = true -- 1818
						} -- 1818
					end -- 1817
				else -- 1820
					local name = Path:getName(path):lower() -- 1820
					local targetExt = Path:getExt(path) -- 1821
					for _index_0 = 1, #files do -- 1822
						local file = files[_index_0] -- 1822
						if name == Path:getName(file):lower() then -- 1823
							local ext = Path:getExt(file) -- 1824
							if not ("tl" == targetExt or "yue" == targetExt or "ts" == targetExt or "tsx" == targetExt or "vs" == targetExt or "bl" == targetExt or "xml" == targetExt or "lua" == targetExt) or not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) then -- 1825
								goto _continue_0 -- 1826
							elseif ("d" == Path:getExt(name)) and (ext ~= Path:getExt(path)) then -- 1827
								goto _continue_0 -- 1828
							end -- 1825
							return { -- 1829
								success = false, -- 1829
								message = "SourceExisted" -- 1829
							} -- 1829
						end -- 1823
						::_continue_0:: -- 1823
					end -- 1822
					if Content:save(path, content) then -- 1830
						return { -- 1831
							success = true -- 1831
						} -- 1831
					end -- 1830
				end -- 1812
			end -- 1807
		end -- 1807
	end -- 1807
	return { -- 1806
		success = false, -- 1806
		message = "Failed" -- 1806
	} -- 1806
end) -- 1806
local deleteAsset -- 1833
deleteAsset = function(path) -- 1833
	if not Content:exist(path) then -- 1834
		return false -- 1834
	end -- 1834
	local projectRoot -- 1835
	if Content:isdir(path) and isProjectRootDir(path) then -- 1835
		projectRoot = path -- 1835
	else -- 1835
		projectRoot = nil -- 1835
	end -- 1835
	local parent = Path:getPath(path) -- 1836
	local files = Content:getFiles(parent) -- 1837
	local name = Path:getName(path):lower() -- 1838
	local ext = Path:getExt(path) -- 1839
	for _index_0 = 1, #files do -- 1840
		local file = files[_index_0] -- 1840
		if name == Path:getName(file):lower() then -- 1841
			local _exp_0 = Path:getExt(file) -- 1842
			if "tl" == _exp_0 then -- 1842
				if ("vs" == ext) then -- 1842
					Content:remove(Path(parent, file)) -- 1843
				end -- 1842
			elseif "lua" == _exp_0 then -- 1844
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1844
					Content:remove(Path(parent, file)) -- 1845
				end -- 1844
			end -- 1842
		end -- 1841
	end -- 1840
	if Content:remove(path) then -- 1846
		if projectRoot then -- 1847
			AgentSession.deleteSessionsByProjectRoot(projectRoot) -- 1848
			local Entry = require("Script.Dev.Entry") -- 1849
			Entry.getLaunchEntries(true) -- 1850
		end -- 1847
		return true -- 1851
	end -- 1846
	return false -- 1852
end -- 1833
local moveAsset -- 1854
moveAsset = function(old, new) -- 1854
	if not (Content:exist(old) and not Content:exist(new)) then -- 1855
		return false -- 1855
	end -- 1855
	local renamedDir = Content:isdir(old) -- 1856
	local parent = Path:getPath(new) -- 1857
	local files = Content:getFiles(parent) -- 1858
	if renamedDir then -- 1859
		local name = Path:getFilename(new):lower() -- 1860
		for _index_0 = 1, #files do -- 1861
			local file = files[_index_0] -- 1861
			if name == Path:getFilename(file):lower() then -- 1862
				return false -- 1863
			end -- 1862
		end -- 1861
	else -- 1865
		local name = Path:getName(new):lower() -- 1865
		local ext = Path:getExt(new) -- 1866
		for _index_0 = 1, #files do -- 1867
			local file = files[_index_0] -- 1867
			if name == Path:getName(file):lower() then -- 1868
				local fileExt = Path:getExt(file) -- 1869
				if not ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext or "lua" == ext) or not ("tl" == fileExt or "yue" == fileExt or "ts" == fileExt or "tsx" == fileExt or "vs" == fileExt or "bl" == fileExt or "xml" == fileExt or "lua" == fileExt) then -- 1870
					goto _continue_0 -- 1871
				elseif ("d" == Path:getExt(name)) and (Path:getExt(file) ~= ext) then -- 1872
					goto _continue_0 -- 1873
				end -- 1870
				return false -- 1874
			end -- 1868
			::_continue_0:: -- 1868
		end -- 1867
	end -- 1859
	if not Content:move(old, new) then -- 1875
		return false -- 1875
	end -- 1875
	if renamedDir then -- 1876
		AgentSession.renameSessionsByProjectRoot(old, new) -- 1877
	end -- 1876
	local newParent = Path:getPath(new) -- 1878
	parent = Path:getPath(old) -- 1879
	files = Content:getFiles(parent) -- 1880
	local newName = Path:getName(new) -- 1881
	local oldName = Path:getName(old) -- 1882
	local name = oldName:lower() -- 1883
	local ext = Path:getExt(old) -- 1884
	for _index_0 = 1, #files do -- 1885
		local file = files[_index_0] -- 1885
		if name == Path:getName(file):lower() then -- 1886
			local _exp_0 = Path:getExt(file) -- 1887
			if "tl" == _exp_0 then -- 1887
				if ("vs" == ext) then -- 1887
					Content:move(Path(parent, file), Path(newParent, newName .. ".tl")) -- 1888
				end -- 1887
			elseif "lua" == _exp_0 then -- 1889
				if ("tl" == ext or "yue" == ext or "ts" == ext or "tsx" == ext or "vs" == ext or "bl" == ext or "xml" == ext) then -- 1889
					Content:move(Path(parent, file), Path(newParent, newName .. ".lua")) -- 1890
				end -- 1889
			end -- 1887
		end -- 1886
	end -- 1885
	return true -- 1891
end -- 1854
HttpServer:post("/delete", function(req) -- 1893
	do -- 1894
		local _type_0 = type(req) -- 1894
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1894
		if _tab_0 then -- 1894
			local path -- 1894
			do -- 1894
				local _obj_0 = req.body -- 1894
				local _type_1 = type(_obj_0) -- 1894
				if "table" == _type_1 or "userdata" == _type_1 then -- 1894
					path = _obj_0.path -- 1894
				end -- 1894
			end -- 1894
			if path ~= nil then -- 1894
				if isIDEWebViewProfilePath(path, true) then -- 1895
					return { -- 1895
						success = false, -- 1895
						message = "Cannot delete the IDE WebView2 data directory" -- 1895
					} -- 1895
				end -- 1895
				if deleteAsset(path) then -- 1896
					return { -- 1896
						success = true -- 1896
					} -- 1896
				end -- 1896
			end -- 1894
		end -- 1894
	end -- 1894
	return { -- 1893
		success = false -- 1893
	} -- 1893
end) -- 1893
HttpServer:post("/rename", function(req) -- 1898
	do -- 1899
		local _type_0 = type(req) -- 1899
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1899
		if _tab_0 then -- 1899
			local old -- 1899
			do -- 1899
				local _obj_0 = req.body -- 1899
				local _type_1 = type(_obj_0) -- 1899
				if "table" == _type_1 or "userdata" == _type_1 then -- 1899
					old = _obj_0.old -- 1899
				end -- 1899
			end -- 1899
			local new -- 1899
			do -- 1899
				local _obj_0 = req.body -- 1899
				local _type_1 = type(_obj_0) -- 1899
				if "table" == _type_1 or "userdata" == _type_1 then -- 1899
					new = _obj_0.new -- 1899
				end -- 1899
			end -- 1899
			if old ~= nil and new ~= nil then -- 1899
				if moveAsset(old, new) then -- 1900
					return { -- 1900
						success = true -- 1900
					} -- 1900
				end -- 1900
			end -- 1899
		end -- 1899
	end -- 1899
	return { -- 1898
		success = false -- 1898
	} -- 1898
end) -- 1898
local normalizeAssetPaths -- 1902
normalizeAssetPaths = function(paths) -- 1902
	if not (type(paths) == "table") then -- 1903
		return nil -- 1903
	end -- 1903
	local unique = { } -- 1904
	local candidates = { } -- 1905
	for _index_0 = 1, #paths do -- 1906
		local path = paths[_index_0] -- 1906
		if not (type(path) == "string") then -- 1907
			return nil -- 1907
		end -- 1907
		local relative = relativeToRoot(path, Content.writablePath) -- 1908
		if relative == nil or relative == "" or not Content:exist(path) then -- 1909
			return nil -- 1909
		end -- 1909
		if not unique[path] then -- 1910
			unique[path] = true -- 1911
			candidates[#candidates + 1] = path -- 1912
		end -- 1910
	end -- 1906
	table.sort(candidates, function(a, b) -- 1913
		return #a < #b -- 1913
	end) -- 1913
	local result = { } -- 1914
	for _index_0 = 1, #candidates do -- 1915
		local path = candidates[_index_0] -- 1915
		local contained = false -- 1916
		for _index_1 = 1, #result do -- 1917
			local parent = result[_index_1] -- 1917
			if relativeToRoot(path, parent) ~= nil then -- 1918
				contained = true -- 1919
				break -- 1920
			end -- 1918
		end -- 1917
		if not contained then -- 1921
			result[#result + 1] = path -- 1921
		end -- 1921
	end -- 1915
	return result -- 1922
end -- 1902
HttpServer:postSchedule("/assets/batch", function(req) -- 1924
	do -- 1925
		local _type_0 = type(req) -- 1925
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1925
		if _tab_0 then -- 1925
			local operation -- 1925
			do -- 1925
				local _obj_0 = req.body -- 1925
				local _type_1 = type(_obj_0) -- 1925
				if "table" == _type_1 or "userdata" == _type_1 then -- 1925
					operation = _obj_0.operation -- 1925
				end -- 1925
			end -- 1925
			local sources -- 1925
			do -- 1925
				local _obj_0 = req.body -- 1925
				local _type_1 = type(_obj_0) -- 1925
				if "table" == _type_1 or "userdata" == _type_1 then -- 1925
					sources = _obj_0.sources -- 1925
				end -- 1925
			end -- 1925
			if operation ~= nil and sources ~= nil then -- 1925
				if not (("delete" == operation or "copy" == operation or "move" == operation)) then -- 1926
					return { -- 1926
						success = false, -- 1926
						message = "invalid operation" -- 1926
					} -- 1926
				end -- 1926
				sources = normalizeAssetPaths(sources) -- 1927
				if not (sources and #sources > 0) then -- 1928
					return { -- 1928
						success = false, -- 1928
						message = "invalid sources" -- 1928
					} -- 1928
				end -- 1928
				if operation == "delete" then -- 1929
					for _index_0 = 1, #sources do -- 1930
						local source = sources[_index_0] -- 1930
						if isIDEWebViewProfilePath(source, true) then -- 1931
							return { -- 1931
								success = false, -- 1931
								message = "Cannot delete the IDE WebView2 data directory" -- 1931
							} -- 1931
						end -- 1931
					end -- 1930
				end -- 1929
				local target = req.body.target -- 1932
				local destinations = { } -- 1933
				if operation ~= "delete" then -- 1934
					if not (type(target) == "string") then -- 1935
						return { -- 1935
							success = false, -- 1935
							message = "invalid target" -- 1935
						} -- 1935
					end -- 1935
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1936
					if targetRelative == nil then -- 1937
						return { -- 1937
							success = false, -- 1937
							message = "invalid target" -- 1937
						} -- 1937
					end -- 1937
					if not (Content:exist(target) and Content:isdir(target)) then -- 1938
						return { -- 1938
							success = false, -- 1938
							message = "invalid target" -- 1938
						} -- 1938
					end -- 1938
					for _index_0 = 1, #sources do -- 1939
						local source = sources[_index_0] -- 1939
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1940
							return { -- 1941
								success = false, -- 1941
								message = "target inside source" -- 1941
							} -- 1941
						end -- 1940
						local destination = Path(target, Path:getFilename(source)) -- 1942
						if Content:exist(destination) then -- 1943
							return { -- 1943
								success = false, -- 1943
								message = "target existed" -- 1943
							} -- 1943
						end -- 1943
						if destinations[destination] then -- 1944
							return { -- 1944
								success = false, -- 1944
								message = "duplicate target" -- 1944
							} -- 1944
						end -- 1944
						destinations[destination] = true -- 1945
					end -- 1939
				end -- 1934
				local changes = { } -- 1946
				local affectedSet = { } -- 1947
				local affectedDirectories = { } -- 1948
				local addAffected -- 1949
				addAffected = function(dir) -- 1949
					if affectedSet[dir] then -- 1950
						return -- 1950
					end -- 1950
					affectedSet[dir] = true -- 1951
					affectedDirectories[#affectedDirectories + 1] = dir -- 1952
				end -- 1949
				if operation ~= "delete" then -- 1953
					addAffected(target) -- 1953
				end -- 1953
				for _index_0 = 1, #sources do -- 1954
					local source = sources[_index_0] -- 1954
					addAffected(Path:getPath(source)) -- 1955
					if operation == "delete" then -- 1956
						if not deleteAsset(source) then -- 1957
							return { -- 1957
								success = false, -- 1957
								message = "delete failed", -- 1957
								changes = changes, -- 1957
								affectedDirectories = affectedDirectories -- 1957
							} -- 1957
						end -- 1957
						changes[#changes + 1] = { -- 1958
							old = source -- 1958
						} -- 1958
					else -- 1960
						local destination = Path(target, Path:getFilename(source)) -- 1960
						local ok -- 1961
						if operation == "copy" then -- 1961
							ok = Content:copyAsync(source, destination) -- 1962
						else -- 1964
							ok = moveAsset(source, destination) -- 1964
						end -- 1961
						if not ok then -- 1965
							return { -- 1965
								success = false, -- 1965
								message = operation .. " failed", -- 1965
								changes = changes, -- 1965
								affectedDirectories = affectedDirectories -- 1965
							} -- 1965
						end -- 1965
						changes[#changes + 1] = { -- 1966
							old = source, -- 1966
							new = destination -- 1966
						} -- 1966
					end -- 1956
				end -- 1954
				return { -- 1967
					success = true, -- 1967
					changes = changes, -- 1967
					affectedDirectories = affectedDirectories -- 1967
				} -- 1967
			end -- 1925
		end -- 1925
	end -- 1925
	return { -- 1924
		success = false, -- 1924
		message = "invalid request" -- 1924
	} -- 1924
end) -- 1924
local projectFallbackPaths -- 1969
projectFallbackPaths = function(projectRoot, projFile) -- 1969
	local paths, seen = { }, { } -- 1970
	local add -- 1971
	add = function(dir) -- 1971
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1972
			seen[dir] = true -- 1973
			paths[#paths + 1] = dir -- 1974
		end -- 1972
	end -- 1971
	local addRoot -- 1975
	addRoot = function(root) -- 1975
		local roots = GetProjectSearchPaths(root) -- 1976
		for index = #roots, 1, -1 do -- 1977
			add(roots[index]) -- 1978
		end -- 1977
	end -- 1975
	addRoot(projectRoot) -- 1979
	if projFile and projFile ~= "" then -- 1980
		local projDir = getProjectDirFromFile(projFile) -- 1981
		if projDir then -- 1981
			addRoot(projDir) -- 1982
		else -- 1984
			add(Path:getPath(projFile)) -- 1984
		end -- 1981
	end -- 1980
	return paths -- 1985
end -- 1969
local withProjectSearchPaths -- 1987
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 1987
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 1988
	if not (#fallbackPaths > 0) then -- 1989
		return fn() -- 1989
	end -- 1989
	local searchPaths = Content.searchPaths -- 1990
	for _index_0 = 1, #fallbackPaths do -- 1991
		local dir = fallbackPaths[_index_0] -- 1991
		Content:addSearchPath(dir) -- 1991
	end -- 1991
	local _ <close> = setmetatable({ }, { -- 1992
		__close = function() -- 1992
			Content.searchPaths = searchPaths -- 1992
		end -- 1992
	}) -- 1992
	return fn() -- 1993
end -- 1987
HttpServer:post("/exist", function(req) -- 1994
	do -- 1995
		local _type_0 = type(req) -- 1995
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1995
		if _tab_0 then -- 1995
			local file -- 1995
			do -- 1995
				local _obj_0 = req.body -- 1995
				local _type_1 = type(_obj_0) -- 1995
				if "table" == _type_1 or "userdata" == _type_1 then -- 1995
					file = _obj_0.file -- 1995
				end -- 1995
			end -- 1995
			if file ~= nil then -- 1995
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 1996
					return { -- 1997
						success = Content:exist(file) -- 1997
					} -- 1997
				end) -- 1996
			end -- 1995
		end -- 1995
	end -- 1995
	return { -- 1994
		success = false -- 1994
	} -- 1994
end) -- 1994
HttpServer:postSchedule("/read", function(req) -- 1998
	do -- 1999
		local _type_0 = type(req) -- 1999
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 1999
		if _tab_0 then -- 1999
			local path -- 1999
			do -- 1999
				local _obj_0 = req.body -- 1999
				local _type_1 = type(_obj_0) -- 1999
				if "table" == _type_1 or "userdata" == _type_1 then -- 1999
					path = _obj_0.path -- 1999
				end -- 1999
			end -- 1999
			if path ~= nil then -- 1999
				local readFile -- 2000
				readFile = function() -- 2000
					if Content:exist(path) and not Content:isdir(path) then -- 2001
						local content = Content:loadAsync(path) -- 2002
						if content then -- 2002
							return { -- 2003
								content = content, -- 2003
								success = true, -- 2003
								fullPath = Content:getFullPath(path) -- 2003
							} -- 2003
						end -- 2002
					end -- 2001
					return nil -- 2000
				end -- 2000
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2004
				if result then -- 2004
					return result -- 2004
				end -- 2004
			end -- 1999
		end -- 1999
	end -- 1999
	return { -- 1998
		success = false -- 1998
	} -- 1998
end) -- 1998
local agentDocLanguage -- 2006
agentDocLanguage = function(language) -- 2006
	if language == "zh-Hans" then -- 2007
		return "zh" -- 2007
	else -- 2007
		return "en" -- 2007
	end -- 2007
end -- 2006
HttpServer:postSchedule("/doc/search", function(req) -- 2009
	local body = req.body or { } -- 2010
	local language = body.docLanguage -- 2011
	if not (("en" == language or "zh-Hans" == language)) then -- 2012
		return { -- 2012
			success = false, -- 2012
			message = "unsupported doc language" -- 2012
		} -- 2012
	end -- 2012
	local docType = body.docType -- 2013
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2014
		return { -- 2014
			success = false, -- 2014
			message = "unsupported doc type" -- 2014
		} -- 2014
	end -- 2014
	local codeLanguage = body.programmingLanguage -- 2015
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2016
		return { -- 2016
			success = false, -- 2016
			message = "unsupported programming language" -- 2016
		} -- 2016
	end -- 2016
	if not body.pattern then -- 2017
		return { -- 2017
			success = false, -- 2017
			message = "missing pattern" -- 2017
		} -- 2017
	end -- 2017
	local result = nil -- 2018
	AgentTools.searchDoraDocHttp({ -- 2020
		pattern = body.pattern, -- 2020
		docLanguage = agentDocLanguage(language), -- 2021
		docType = docType, -- 2022
		programmingLanguage = codeLanguage, -- 2023
		limit = body.limit, -- 2024
		useRegex = body.useRegex, -- 2025
		caseSensitive = body.caseSensitive, -- 2026
		includeContent = body.includeContent, -- 2027
		contentWindow = body.contentWindow -- 2028
	}, function(res) -- 2029
		result = res -- 2030
	end) -- 2019
	wait(function() -- 2031
		return result ~= nil -- 2031
	end) -- 2031
	if result and result.success then -- 2032
		result.docLanguage = language -- 2033
	end -- 2032
	if result then -- 2034
		return result -- 2035
	else -- 2037
		return { -- 2037
			success = false, -- 2037
			message = "doc search failed" -- 2037
		} -- 2037
	end -- 2034
	return { -- 2009
		success = false, -- 2009
		message = "invalid call" -- 2009
	} -- 2009
end) -- 2009
HttpServer:postSchedule("/doc/read", function(req) -- 2039
	local body = req.body or { } -- 2040
	local language = body.docLanguage -- 2041
	if not (("en" == language or "zh-Hans" == language)) then -- 2042
		return { -- 2042
			success = false, -- 2042
			message = "unsupported doc language" -- 2042
		} -- 2042
	end -- 2042
	if not body.file then -- 2043
		return { -- 2043
			success = false, -- 2043
			message = "missing file" -- 2043
		} -- 2043
	end -- 2043
	local result = AgentTools.readDoraDoc({ -- 2045
		docLanguage = agentDocLanguage(language), -- 2045
		file = body.file, -- 2046
		startLine = body.startLine, -- 2047
		endLine = body.endLine -- 2048
	}) -- 2044
	if result and result.success then -- 2049
		result.docLanguage = language -- 2050
	end -- 2049
	return result -- 2051
end) -- 2039
local readSyncFile -- 2053
readSyncFile = function(req) -- 2053
	do -- 2054
		local _type_0 = type(req) -- 2054
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2054
		if _tab_0 then -- 2054
			local params = req.params -- 2054
			if params ~= nil then -- 2054
				local path = params.path -- 2055
				if not (type(path) == "string" and path ~= "") then -- 2056
					return { -- 2056
						success = false, -- 2056
						message = "invalid path" -- 2056
					} -- 2056
				end -- 2056
				local exts -- 2057
				if params.exts then -- 2057
					local _accum_0 = { } -- 2058
					local _len_0 = 1 -- 2058
					for ext in params.exts:gmatch("[^|]*") do -- 2058
						_accum_0[_len_0] = ext -- 2058
						_len_0 = _len_0 + 1 -- 2058
					end -- 2058
					exts = _accum_0 -- 2058
				else -- 2059
					exts = { -- 2059
						"" -- 2059
					} -- 2059
				end -- 2057
				local readFileAt -- 2060
				readFileAt = function(targetPath) -- 2060
					if Content:exist(targetPath) then -- 2061
						local content = Content:load(targetPath) -- 2062
						if content then -- 2062
							return { -- 2063
								content = content, -- 2063
								success = true, -- 2063
								fullPath = Content:getFullPath(targetPath) -- 2063
							} -- 2063
						end -- 2062
					end -- 2061
					return nil -- 2060
				end -- 2060
				local readFile -- 2064
				readFile = function(fallbackPaths) -- 2064
					for _index_0 = 1, #exts do -- 2065
						local ext = exts[_index_0] -- 2065
						local targetPath = path .. ext -- 2066
						if not Content:isAbsolutePath(targetPath) then -- 2067
							for _index_1 = 1, #fallbackPaths do -- 2068
								local fallback = fallbackPaths[_index_1] -- 2068
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2069
								if fallbackResult then -- 2069
									return fallbackResult -- 2070
								end -- 2069
							end -- 2068
						end -- 2067
						local fileResult = readFileAt(targetPath) -- 2071
						if fileResult then -- 2071
							return fileResult -- 2072
						end -- 2071
					end -- 2065
					return nil -- 2064
				end -- 2064
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2073
				if readResult then -- 2073
					return readResult -- 2074
				end -- 2073
			end -- 2054
		end -- 2054
	end -- 2054
	return { -- 2053
		success = false -- 2053
	} -- 2053
end -- 2053
HttpServer:get("/read-sync", readSyncFile) -- 2076
HttpServer:post("/read-sync", function(req) -- 2077
	return readSyncFile({ -- 2077
		params = req.body -- 2077
	}) -- 2077
end) -- 2077
local addGeneratedSourceHeader -- 2079
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2079
	if preserveTIC80 == nil then -- 2079
		preserveTIC80 = false -- 2079
	end -- 2079
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2080
	if preserveTIC80 then -- 2081
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2082
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2083
		end -- 2082
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2084
	end -- 2081
	return tostring(header) .. "\n" .. tostring(codes) -- 2085
end -- 2079
local compileFileAsync -- 2087
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2087
	if projectRoot == nil then -- 2087
		projectRoot = nil -- 2087
	end -- 2087
	local file = inputFile -- 2088
	local searchPath -- 2089
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2089
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2090
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2093
	elseif not Content:isAbsolutePath(inputFile) then -- 2094
		searchPath = "" -- 2095
	else -- 2096
		local dir = getProjectDirFromFile(inputFile) -- 2096
		if dir then -- 2096
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2097
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2101
		else -- 2103
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2103
			searchPath = "" -- 2106
		end -- 2096
	end -- 2089
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2107
	local yueext = yue.options.extension -- 2108
	local resultCodes = nil -- 2109
	local resultError = nil -- 2110
	do -- 2111
		local _exp_0 = Path:getExt(inputFile) -- 2111
		if yueext == _exp_0 then -- 2111
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2112
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2113
				if not codes then -- 2114
					resultError = err -- 2115
					return -- 2116
				end -- 2114
				local extraGlobal -- 2117
				if isTIC80 then -- 2117
					extraGlobal = tic80APIs -- 2117
				else -- 2117
					extraGlobal = nil -- 2117
				end -- 2117
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2118
				if not success then -- 2119
					local diagnostics -- 2120
					do -- 2120
						local _accum_0 = { } -- 2120
						local _len_0 = 1 -- 2120
						for _index_0 = 1, #message do -- 2120
							local _des_0 = message[_index_0] -- 2120
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2120
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2121
							_len_0 = _len_0 + 1 -- 2121
						end -- 2120
						diagnostics = _accum_0 -- 2120
					end -- 2120
					resultError = table.concat(diagnostics, "\n") -- 2122
					return -- 2123
				end -- 2119
				if codes == "" then -- 2124
					resultCodes = "" -- 2125
					return nil -- 2126
				end -- 2124
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2127
				return resultCodes -- 2128
			end, function(success) -- 2113
				if not success then -- 2129
					if resultCodes == nil then -- 2130
						resultCodes = false -- 2131
					elseif resultCodes ~= "" then -- 2132
						resultCodes = false -- 2133
						resultError = "failed to save " .. tostring(outputFile) -- 2134
					end -- 2130
				end -- 2129
			end) -- 2113
		elseif "tl" == _exp_0 then -- 2135
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2136
			if isTIC80 then -- 2137
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2138
			end -- 2137
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2139
			if codes then -- 2140
				if isTIC80 then -- 2141
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2142
				end -- 2141
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2143
				if not Content:saveAsync(outputFile, resultCodes) then -- 2144
					resultCodes = false -- 2145
					resultError = "failed to save " .. tostring(outputFile) -- 2146
				end -- 2144
			else -- 2148
				resultCodes = false -- 2148
				resultError = err -- 2149
			end -- 2140
		elseif "xml" == _exp_0 then -- 2150
			local codes, err = xml.tolua(sourceCodes) -- 2151
			if codes then -- 2152
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2153
				if not Content:saveAsync(outputFile, resultCodes) then -- 2154
					resultCodes = false -- 2155
					resultError = "failed to save " .. tostring(outputFile) -- 2156
				end -- 2154
			else -- 2158
				resultCodes = false -- 2158
				resultError = err -- 2159
			end -- 2152
		end -- 2111
	end -- 2111
	wait(function() -- 2160
		return resultCodes ~= nil -- 2160
	end) -- 2160
	if resultCodes then -- 2161
		return resultCodes -- 2162
	else -- 2164
		return nil, resultError -- 2164
	end -- 2161
	return nil -- 2087
end -- 2087
HttpServer:postSchedule("/write", function(req) -- 2166
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2167
	local buildSucceeded = false -- 2168
	local _ <close> = setmetatable({ }, { -- 2169
		__close = function() -- 2169
			return finishUpdate(buildSucceeded) -- 2169
		end -- 2169
	}) -- 2169
	do -- 2170
		local _type_0 = type(req) -- 2170
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2170
		if _tab_0 then -- 2170
			local path -- 2170
			do -- 2170
				local _obj_0 = req.body -- 2170
				local _type_1 = type(_obj_0) -- 2170
				if "table" == _type_1 or "userdata" == _type_1 then -- 2170
					path = _obj_0.path -- 2170
				end -- 2170
			end -- 2170
			local content -- 2170
			do -- 2170
				local _obj_0 = req.body -- 2170
				local _type_1 = type(_obj_0) -- 2170
				if "table" == _type_1 or "userdata" == _type_1 then -- 2170
					content = _obj_0.content -- 2170
				end -- 2170
			end -- 2170
			if path ~= nil and content ~= nil then -- 2170
				if Content:saveAsync(path, content) then -- 2171
					do -- 2172
						local _exp_0 = Path:getExt(path) -- 2172
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2172
							if '' == Path:getExt(Path:getName(path)) then -- 2173
								local resultCodes = compileFileAsync(path, content) -- 2174
								buildSucceeded = resultCodes ~= nil -- 2175
								return { -- 2176
									success = true, -- 2176
									resultCodes = resultCodes -- 2176
								} -- 2176
							end -- 2173
						end -- 2172
					end -- 2172
					buildSucceeded = true -- 2177
					return { -- 2178
						success = true -- 2178
					} -- 2178
				end -- 2171
			end -- 2170
		end -- 2170
	end -- 2170
	return { -- 2166
		success = false -- 2166
	} -- 2166
end) -- 2166
local getWaProjectDirFromFile = nil -- 2180
HttpServer:postSchedule("/build", function(req) -- 2182
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2183
	local buildSucceeded = false -- 2184
	local _ <close> = setmetatable({ }, { -- 2185
		__close = function() -- 2185
			return finishUpdate(buildSucceeded) -- 2185
		end -- 2185
	}) -- 2185
	do -- 2186
		local _type_0 = type(req) -- 2186
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2186
		if _tab_0 then -- 2186
			local path -- 2186
			do -- 2186
				local _obj_0 = req.body -- 2186
				local _type_1 = type(_obj_0) -- 2186
				if "table" == _type_1 or "userdata" == _type_1 then -- 2186
					path = _obj_0.path -- 2186
				end -- 2186
			end -- 2186
			if path ~= nil then -- 2186
				local projectRoot = req.body.projectRoot -- 2187
				if Content:isdir(path) then -- 2188
					local projDir = getWaProjectDirFromFile(path) -- 2189
					if projDir then -- 2189
						local message = Wasm:buildWaAsync(projDir) -- 2190
						if message == "" then -- 2191
							return { -- 2192
								success = true -- 2192
							} -- 2192
						else -- 2194
							return { -- 2194
								success = false, -- 2194
								message = message -- 2194
							} -- 2194
						end -- 2191
					end -- 2189
				end -- 2188
				local _exp_0 = Path:getExt(path) -- 2195
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2196
					local content = Content:loadAsync(path) -- 2197
					if content then -- 2197
						local result = godotCheckAsync(path, content, false) -- 2198
						buildSucceeded = result.success and not result.skipped -- 2199
						return { -- 2200
							success = buildSucceeded, -- 2200
							resultCodes = "", -- 2200
							info = result.info -- 2200
						} -- 2200
					end -- 2197
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2201
					if '' == Path:getExt(Path:getName(path)) then -- 2202
						local content = Content:loadAsync(path) -- 2203
						if content then -- 2203
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2204
							if resultCodes then -- 2205
								buildSucceeded = true -- 2206
								return { -- 2207
									success = true, -- 2207
									resultCodes = resultCodes -- 2207
								} -- 2207
							end -- 2205
							return { -- 2208
								success = false, -- 2208
								message = compileError or "Compilation failed" -- 2208
							} -- 2208
						end -- 2203
					end -- 2202
				elseif "wa" == _exp_0 then -- 2209
					local projDir = getWaProjectDirFromFile(path) -- 2210
					if projDir then -- 2210
						local message = Wasm:buildWaAsync(projDir) -- 2211
						if message == "" then -- 2212
							return { -- 2213
								success = true -- 2213
							} -- 2213
						else -- 2215
							return { -- 2215
								success = false, -- 2215
								message = message -- 2215
							} -- 2215
						end -- 2212
					else -- 2217
						return { -- 2217
							success = false, -- 2217
							message = 'Wa file needs a project' -- 2217
						} -- 2217
					end -- 2210
				end -- 2195
			end -- 2186
		end -- 2186
	end -- 2186
	return { -- 2182
		success = false -- 2182
	} -- 2182
end) -- 2182
local extentionLevels = { -- 2220
	vs = 2, -- 2220
	bl = 2, -- 2221
	ts = 1, -- 2222
	tsx = 1, -- 2223
	tl = 1, -- 2224
	yue = 1, -- 2225
	xml = 1, -- 2226
	lua = 0 -- 2227
} -- 2219
local visitAssets -- 2229
visitAssets = function(path, workspace, builtin, recursive) -- 2229
	if recursive == nil then -- 2229
		recursive = true -- 2229
	end -- 2229
	local children = nil -- 2230
	local dirs = Content:getDirs(path) -- 2231
	for _index_0 = 1, #dirs do -- 2232
		local dir = dirs[_index_0] -- 2232
		local dirPath = Path(path, dir) -- 2233
		if workspace then -- 2234
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2235
				goto _continue_0 -- 2236
			end -- 2235
			if isIDEWebViewProfilePath(dirPath) then -- 2237
				goto _continue_0 -- 2237
			end -- 2237
		elseif dir == ".git" or dir == ".godot" then -- 2238
			goto _continue_0 -- 2239
		end -- 2234
		if not children then -- 2240
			children = { } -- 2240
		end -- 2240
		if recursive then -- 2241
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2242
		else -- 2244
			children[#children + 1] = { -- 2245
				key = dirPath, -- 2245
				dir = true, -- 2246
				title = dir, -- 2247
				builtin = builtin, -- 2248
				isLeaf = false -- 2249
			} -- 2244
		end -- 2241
		::_continue_0:: -- 2233
	end -- 2232
	local files = Content:getFiles(path) -- 2251
	local names = { } -- 2252
	for _index_0 = 1, #files do -- 2253
		local file = files[_index_0] -- 2253
		if (".DS_Store" == file) then -- 2254
			goto _continue_1 -- 2255
		end -- 2254
		local ext = Path:getExt(file) -- 2256
		if not extentionLevels[ext] then -- 2257
			names[file] = "" -- 2258
			goto _continue_1 -- 2259
		end -- 2257
		local name = Path:getName(file) -- 2260
		ext = names[name] -- 2261
		if ext then -- 2261
			local lv1 -- 2262
			do -- 2262
				local _exp_0 = extentionLevels[ext] -- 2262
				if _exp_0 ~= nil then -- 2262
					lv1 = _exp_0 -- 2262
				else -- 2262
					lv1 = -1 -- 2262
				end -- 2262
			end -- 2262
			ext = Path:getExt(file) -- 2263
			local lv2 -- 2264
			do -- 2264
				local _exp_0 = extentionLevels[ext] -- 2264
				if _exp_0 ~= nil then -- 2264
					lv2 = _exp_0 -- 2264
				else -- 2264
					lv2 = -1 -- 2264
				end -- 2264
			end -- 2264
			if lv2 > lv1 then -- 2265
				names[name] = ext -- 2266
			elseif lv2 == lv1 then -- 2267
				names[name .. '.' .. ext] = "" -- 2268
			end -- 2265
		else -- 2270
			ext = Path:getExt(file) -- 2270
			if not extentionLevels[ext] then -- 2271
				names[file] = "" -- 2272
			else -- 2274
				names[name] = ext -- 2274
			end -- 2271
		end -- 2261
		::_continue_1:: -- 2254
	end -- 2253
	do -- 2275
		local _accum_0 = { } -- 2275
		local _len_0 = 1 -- 2275
		for name, ext in pairs(names) do -- 2275
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2275
			_len_0 = _len_0 + 1 -- 2275
		end -- 2275
		files = _accum_0 -- 2275
	end -- 2275
	for _index_0 = 1, #files do -- 2276
		local file = files[_index_0] -- 2276
		if not children then -- 2277
			children = { } -- 2277
		end -- 2277
		children[#children + 1] = { -- 2279
			key = Path(path, file), -- 2279
			dir = false, -- 2280
			title = file, -- 2281
			builtin = builtin -- 2282
		} -- 2278
	end -- 2276
	if children then -- 2284
		table.sort(children, function(a, b) -- 2285
			if a.dir == b.dir then -- 2286
				return a.title < b.title -- 2287
			else -- 2289
				return a.dir -- 2289
			end -- 2286
		end) -- 2285
	end -- 2284
	return { -- 2291
		key = path, -- 2291
		dir = true, -- 2292
		title = Path:getFilename(path), -- 2293
		builtin = builtin, -- 2294
		isLeaf = not children, -- 2295
		children = children -- 2296
	} -- 2290
end -- 2229
HttpServer:post("/assets/children", function(req) -- 2299
	do -- 2300
		local _type_0 = type(req) -- 2300
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2300
		if _tab_0 then -- 2300
			local path -- 2300
			do -- 2300
				local _obj_0 = req.body -- 2300
				local _type_1 = type(_obj_0) -- 2300
				if "table" == _type_1 or "userdata" == _type_1 then -- 2300
					path = _obj_0.path -- 2300
				end -- 2300
			end -- 2300
			if path ~= nil then -- 2300
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2301
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2302
					return { -- 2302
						success = false -- 2302
					} -- 2302
				end -- 2302
				if workspace and isIDEWebViewProfilePath(path) then -- 2303
					return { -- 2303
						success = false -- 2303
					} -- 2303
				end -- 2303
				local node = visitAssets(path, workspace, builtin, false) -- 2304
				return { -- 2305
					success = true, -- 2305
					children = node.children or { } -- 2305
				} -- 2305
			end -- 2300
		end -- 2300
	end -- 2300
	return { -- 2299
		success = false -- 2299
	} -- 2299
end) -- 2299
HttpServer:post("/assets/files", function(req) -- 2307
	do -- 2308
		local _type_0 = type(req) -- 2308
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2308
		if _tab_0 then -- 2308
			local path -- 2308
			do -- 2308
				local _obj_0 = req.body -- 2308
				local _type_1 = type(_obj_0) -- 2308
				if "table" == _type_1 or "userdata" == _type_1 then -- 2308
					path = _obj_0.path -- 2308
				end -- 2308
			end -- 2308
			if path ~= nil then -- 2308
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2309
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2310
				if not (workspace or builtin) then -- 2311
					return { -- 2311
						success = false -- 2311
					} -- 2311
				end -- 2311
				if not (Content:exist(path) and Content:isdir(path)) then -- 2312
					return { -- 2312
						success = false -- 2312
					} -- 2312
				end -- 2312
				if workspace and isIDEWebViewProfilePath(path) then -- 2313
					return { -- 2313
						success = false -- 2313
					} -- 2313
				end -- 2313
				local globs = { -- 2314
					"**", -- 2314
					"!**/.DS_Store", -- 2314
					"!**/.godot/**" -- 2314
				} -- 2314
				if workspace then -- 2315
					globs = { -- 2317
						"**", -- 2317
						"!**/.DS_Store", -- 2317
						"!**/.upload/**", -- 2318
						"!**/.download/**", -- 2318
						"!**/.www/**", -- 2319
						"!**/.build/**", -- 2319
						"!**/.git/**", -- 2320
						"!**/.cache/**", -- 2320
						"!**/.godot/**", -- 2321
						"!**/node_modules/**" -- 2322
					} -- 2316
				end -- 2315
				local files -- 2324
				do -- 2324
					local _accum_0 = { } -- 2324
					local _len_0 = 1 -- 2324
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2324
					for _index_0 = 1, #_list_0 do -- 2324
						local file = _list_0[_index_0] -- 2324
						local fullPath = Path(path, file) -- 2325
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2326
							goto _continue_0 -- 2326
						end -- 2326
						_accum_0[_len_0] = fullPath -- 2327
						_len_0 = _len_0 + 1 -- 2325
						::_continue_0:: -- 2325
					end -- 2324
					files = _accum_0 -- 2324
				end -- 2324
				return { -- 2328
					success = true, -- 2328
					files = files -- 2328
				} -- 2328
			end -- 2308
		end -- 2308
	end -- 2308
	return { -- 2307
		success = false -- 2307
	} -- 2307
end) -- 2307
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2372
	local _tab_0 = { -- 2372
		{ -- 2373
			key = Path(Content.assetPath), -- 2373
			dir = true, -- 2374
			builtin = true, -- 2375
			title = zh and "内置资源" or "Built-in", -- 2376
			children = builtinChildren -- 2377
		} -- 2372
	} -- 2379
	local _obj_0 = workspace.children or { } -- 2379
	local _idx_0 = #_tab_0 + 1 -- 2379
	for _index_0 = 1, #_obj_0 do -- 2379
		local _value_0 = _obj_0[_index_0] -- 2379
		_tab_0[_idx_0] = _value_0 -- 2379
		_idx_0 = _idx_0 + 1 -- 2379
	end -- 2379
	return _tab_0 -- 2372
end -- 2372
HttpServer:post("/assets", function(req) -- 2330
	local Entry = require("Script.Dev.Entry") -- 2331
	local engineDev = Entry.getEngineDev() -- 2332
	local workspace -- 2333
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2333
		workspace = { } -- 2334
	else -- 2336
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2336
	end -- 2333
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2337
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2338
	readme.title = zh and "说明文档" or "Readme" -- 2339
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2340
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2341
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2342
	tools.title = zh and "开发工具" or "Tools" -- 2343
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2344
	font.title = zh and "字体" or "Font" -- 2345
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2346
	lib.title = zh and "程序库" or "Lib" -- 2347
	if engineDev then -- 2348
		local _list_0 = lib.children -- 2349
		for _index_0 = 1, #_list_0 do -- 2349
			local child = _list_0[_index_0] -- 2349
			if not (child.title == "Dora") then -- 2350
				goto _continue_0 -- 2350
			end -- 2350
			local title = zh and "zh-Hans" or "en" -- 2351
			do -- 2352
				local _accum_0 = { } -- 2352
				local _len_0 = 1 -- 2352
				local _list_1 = child.children -- 2352
				for _index_1 = 1, #_list_1 do -- 2352
					local c = _list_1[_index_1] -- 2352
					if c.title ~= title then -- 2352
						_accum_0[_len_0] = c -- 2352
						_len_0 = _len_0 + 1 -- 2352
					end -- 2352
				end -- 2352
				child.children = _accum_0 -- 2352
			end -- 2352
			break -- 2353
			::_continue_0:: -- 2350
		end -- 2349
	else -- 2355
		local _accum_0 = { } -- 2355
		local _len_0 = 1 -- 2355
		local _list_0 = lib.children -- 2355
		for _index_0 = 1, #_list_0 do -- 2355
			local child = _list_0[_index_0] -- 2355
			if child.title ~= "Dora" then -- 2355
				_accum_0[_len_0] = child -- 2355
				_len_0 = _len_0 + 1 -- 2355
			end -- 2355
		end -- 2355
		lib.children = _accum_0 -- 2355
	end -- 2348
	local builtinChildren = { -- 2356
		readme, -- 2356
		apiDoc, -- 2356
		tools, -- 2356
		font, -- 2356
		lib -- 2356
	} -- 2356
	if engineDev then -- 2357
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2358
		do -- 2359
			local _obj_0 = dev.children -- 2359
			_obj_0[#_obj_0 + 1] = { -- 2360
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2360
				dir = false, -- 2361
				builtin = true, -- 2362
				title = "init.yue" -- 2363
			} -- 2359
		end -- 2359
		builtinChildren[#builtinChildren + 1] = dev -- 2365
	end -- 2357
	return { -- 2367
		key = Content.writablePath, -- 2367
		dir = true, -- 2368
		root = true, -- 2369
		title = "Assets", -- 2370
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2371
	} -- 2366
end) -- 2330
HttpServer:post("/entry/list", function(req) -- 2383
	local Entry = require("Script.Dev.Entry") -- 2384
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2385
	res.success = true -- 2386
	return res -- 2387
end) -- 2383
HttpServer:post("/run/status", function() -- 2389
	local Entry = require("Script.Dev.Entry") -- 2390
	return Entry.getCurrentEntryStatus() -- 2391
end) -- 2389
local _anon_func_8 = function(explicitEntry) -- 2414
	if explicitEntry ~= nil then -- 2414
		return explicitEntry.kind -- 2414
	end -- 2414
	return nil -- 2414
end -- 2414
local _anon_func_9 = function(doraEntry) -- 2441
	if doraEntry ~= nil then -- 2441
		return doraEntry.root -- 2441
	end -- 2441
	return nil -- 2441
end -- 2441
local _anon_func_10 = function(doraEntry) -- 2446
	if doraEntry ~= nil then -- 2446
		return doraEntry.kind -- 2446
	end -- 2446
	return nil -- 2446
end -- 2446
HttpServer:postSchedule("/run", function(req) -- 2393
	do -- 2394
		local _type_0 = type(req) -- 2394
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2394
		if _tab_0 then -- 2394
			local file -- 2394
			do -- 2394
				local _obj_0 = req.body -- 2394
				local _type_1 = type(_obj_0) -- 2394
				if "table" == _type_1 or "userdata" == _type_1 then -- 2394
					file = _obj_0.file -- 2394
				end -- 2394
			end -- 2394
			if file ~= nil then -- 2394
				if not (type(file) == "string" and file ~= "") then -- 2395
					return { -- 2395
						success = false -- 2395
					} -- 2395
				end -- 2395
				if not Content:isAbsolutePath(file) then -- 2396
					local devFile = Path(Content.writablePath, file) -- 2397
					if Content:exist(devFile) then -- 2398
						file = devFile -- 2398
					end -- 2398
				end -- 2396
				local asProj = req.body.asProj -- 2399
				local isDir = Content:exist(file) and Content:isdir(file) -- 2400
				if isDir and asProj == false then -- 2401
					local scriptFile -- 2403
					local _list_0 = { -- 2403
						"lua", -- 2403
						"yue", -- 2403
						"tl", -- 2403
						"xml" -- 2403
					} -- 2403
					for _index_0 = 1, #_list_0 do -- 2403
						local ext = _list_0[_index_0] -- 2403
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2404
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2405
							scriptFile = candidate -- 2405
							break -- 2405
						end -- 2405
					end -- 2403
					if scriptFile then -- 2406
						file = scriptFile -- 2407
						isDir = false -- 2408
					else -- 2410
						return { -- 2410
							success = false -- 2410
						} -- 2410
					end -- 2406
				end -- 2401
				local Entry = require("Script.Dev.Entry") -- 2411
				local workDir -- 2412
				local explicitEntry -- 2413
				if not isDir then -- 2413
					explicitEntry = Director:findProjectEntry(file, false) -- 2413
				end -- 2413
				local doraEntry -- 2414
				if _anon_func_8(explicitEntry) == "dora" then -- 2414
					doraEntry = explicitEntry -- 2414
				end -- 2414
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2415
				if explicitGame and Path:getExt(file) == "lua" then -- 2416
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2418
					explicitGame = project and project.file == explicitEntry.file -- 2419
				end -- 2416
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2420
					local projectRoot = req.body.projectRoot -- 2421
					if isDir then -- 2422
						workDir = file -- 2423
					elseif explicitGame and asProj ~= true then -- 2424
						workDir = explicitEntry.root -- 2425
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2426
						workDir = projectRoot -- 2427
					else -- 2429
						workDir = getProjectDirFromFile(file) -- 2429
					end -- 2422
					local project -- 2431
					if explicitGame and asProj ~= true then -- 2431
						project = explicitEntry -- 2431
					else -- 2431
						project = Director:findProjectEntry(workDir or file) -- 2431
					end -- 2431
					if not project then -- 2432
						return { -- 2432
							success = false, -- 2432
							code = "NO_PROJECT_ENTRY", -- 2432
							err = "No supported project entry was found." -- 2432
						} -- 2432
					end -- 2432
					Entry.allClear() -- 2433
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2434
					local success, err = Entry.enterEntryAsync({ -- 2435
						entryName = "Project", -- 2435
						fileName = project.file, -- 2435
						workDir = project.root, -- 2435
						projectRoot = project.root, -- 2435
						projectKind = project.kind, -- 2435
						runKind = "project", -- 2435
						returnToEditor = req.body.returnToEditor == true -- 2435
					}) -- 2435
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2436
						local RunTransition = require("Script.Dev.RunTransition") -- 2437
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2438
					end -- 2436
					return { -- 2439
						success = success, -- 2439
						target = Path:getName(project.root), -- 2439
						err = err -- 2439
					} -- 2439
				else -- 2441
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2441
				end -- 2420
				Entry.allClear() -- 2442
				if doraEntry then -- 2443
					file = doraEntry.file -- 2443
				else -- 2443
					file = Path:replaceExt(file, "") -- 2443
				end -- 2443
				local entry = { -- 2445
					entryName = Path:getName(file), -- 2445
					fileName = file, -- 2446
					projectKind = _anon_func_10(doraEntry), -- 2446
					runKind = "file" -- 2447
				} -- 2444
				if workDir then -- 2448
					entry.workDir = workDir -- 2449
					entry.projectRoot = workDir -- 2450
				end -- 2448
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2451
				local success, err = Entry.enterEntryAsync(entry) -- 2452
				if success and not err and req.body.waitForFrame == true then -- 2453
					local RunTransition = require("Script.Dev.RunTransition") -- 2454
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2455
				end -- 2453
				return { -- 2456
					success = success, -- 2456
					err = err -- 2456
				} -- 2456
			end -- 2394
		end -- 2394
	end -- 2394
	return { -- 2393
		success = false -- 2393
	} -- 2393
end) -- 2393
local _anon_func_11 = function(result) -- 2498
	if result.success then -- 2498
		return nil -- 2498
	else -- 2498
		return "PREVIEW_FAILED" -- 2498
	end -- 2498
end -- 2498
HttpServer:postSchedule("/agent/preview", function(req) -- 2458
	local releaseAgent = AgentHost.acquire() -- 2459
	local _ <close> = setmetatable({ }, { -- 2460
		__close = function() -- 2460
			return releaseAgent() -- 2460
		end -- 2460
	}) -- 2460
	do -- 2461
		local _type_0 = type(req) -- 2461
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2461
		if _tab_0 then -- 2461
			local projectRoot -- 2461
			do -- 2461
				local _obj_0 = req.body -- 2461
				local _type_1 = type(_obj_0) -- 2461
				if "table" == _type_1 or "userdata" == _type_1 then -- 2461
					projectRoot = _obj_0.projectRoot -- 2461
				end -- 2461
			end -- 2461
			if projectRoot ~= nil then -- 2461
				if not getProjectSourceRoot(projectRoot) then -- 2462
					return { -- 2462
						success = false, -- 2462
						code = "INVALID_PROJECT", -- 2462
						message = "projectRoot must be an existing absolute directory" -- 2462
					} -- 2462
				end -- 2462
				local entryFile = req.body.entry or "init.lua" -- 2463
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2464
					return { -- 2464
						success = false, -- 2464
						code = "INVALID_ENTRY", -- 2464
						message = "entry must be a non-empty project-relative path" -- 2464
					} -- 2464
				end -- 2464
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2465
					0.5 -- 2465
				} -- 2465
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2466
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2467
					return { -- 2467
						success = false, -- 2467
						code = "INVALID_QUEUE_TIMEOUT", -- 2467
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2467
					} -- 2467
				end -- 2467
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2468
				local AgentOperation = require("Agent.Tool.Operation") -- 2469
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2470
				local requestId = AgentOperation.createOperationId() -- 2471
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2472
				if not enqueued.success then -- 2473
					return { -- 2473
						success = false, -- 2473
						code = "ENTRY_QUEUE_REJECTED", -- 2473
						message = enqueued.message -- 2473
					} -- 2473
				end -- 2473
				local queuedAt = App.runningTime -- 2474
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2475
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2476
						local state = agentEntryRunQueue:get(requestId) -- 2477
						agentEntryRunQueue:cancel(requestId) -- 2478
						return { -- 2480
							success = false, -- 2480
							code = "ENTRY_QUEUE_TIMEOUT", -- 2481
							message = "timed out waiting for the Dora entry runtime", -- 2482
							requestId = requestId, -- 2483
							queuePosition = state.position -- 2484
						} -- 2479
					end -- 2476
					sleep() -- 2485
				end -- 2475
				local queueWaitSeconds = App.runningTime - queuedAt -- 2486
				local _ <close> = setmetatable({ }, { -- 2487
					__close = function() -- 2487
						return agentEntryRunQueue:release(requestId) -- 2487
					end -- 2487
				}) -- 2487
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2488
				local Entry = require("Script.Dev.Entry") -- 2489
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2491
					workDir = projectRoot, -- 2491
					operationId = requestId, -- 2492
					print = function() end -- 2493
				}, Entry) -- 2490
				local result = preview({ -- 2495
					entry = entryFile, -- 2495
					captureAtSeconds = captureAtSeconds -- 2495
				}) -- 2495
				return { -- 2497
					success = result.success, -- 2497
					code = _anon_func_11(result), -- 2498
					message = result.message, -- 2499
					requestId = requestId, -- 2500
					queueWaitSeconds = queueWaitSeconds, -- 2501
					interruptedUserRun = result.interruptedUserRun, -- 2502
					files = result.files, -- 2503
					frames = result.frames -- 2504
				} -- 2496
			end -- 2461
		end -- 2461
	end -- 2461
	return { -- 2458
		success = false, -- 2458
		message = "invalid call" -- 2458
	} -- 2458
end) -- 2458
HttpServer:postSchedule("/agent/command", function(req) -- 2506
	local releaseAgent = AgentHost.acquire() -- 2507
	local _ <close> = setmetatable({ }, { -- 2508
		__close = function() -- 2508
			return releaseAgent() -- 2508
		end -- 2508
	}) -- 2508
	do -- 2509
		local _type_0 = type(req) -- 2509
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2509
		if _tab_0 then -- 2509
			local body = req.body -- 2509
			if body ~= nil then -- 2509
				local projectRoot = body.projectRoot -- 2510
				if not getProjectSourceRoot(projectRoot) then -- 2511
					return { -- 2511
						success = false, -- 2511
						code = "INVALID_PROJECT", -- 2511
						message = "projectRoot must be an existing absolute directory" -- 2511
					} -- 2511
				end -- 2511
				local AgentValidation = require("Agent.Tool.Validation") -- 2512
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2513
				if not validated.success then -- 2514
					return { -- 2514
						success = false, -- 2514
						code = "INVALID_COMMAND", -- 2514
						message = validated.message -- 2514
					} -- 2514
				end -- 2514
				local input = validated.value -- 2515
				local AgentCommand = require("Agent.Tool.Command") -- 2516
				local result = nil -- 2517
				local failure = nil -- 2518
				local promise = AgentCommand.executeCommand({ -- 2520
					workDir = projectRoot, -- 2520
					mode = input.mode, -- 2521
					code = input.code, -- 2522
					command = input.command, -- 2523
					cwd = input.cwd, -- 2524
					timeoutSeconds = input.timeoutSeconds -- 2525
				}) -- 2519
				promise:addCallbacks((function(_, value) -- 2526
					result = value -- 2526
				end), (function(_, err) -- 2526
					failure = tostring(err) -- 2526
				end)) -- 2526
				wait(function() -- 2527
					return result ~= nil or failure ~= nil -- 2527
				end) -- 2527
				if failure then -- 2528
					return { -- 2528
						success = false, -- 2528
						code = "COMMAND_BRIDGE_FAILED", -- 2528
						message = failure -- 2528
					} -- 2528
				end -- 2528
				if not result.success then -- 2529
					result.code = "COMMAND_FAILED" -- 2530
				end -- 2529
				return result -- 2531
			end -- 2509
		end -- 2509
	end -- 2509
	return { -- 2506
		success = false, -- 2506
		code = "INVALID_COMMAND", -- 2506
		message = "invalid call" -- 2506
	} -- 2506
end) -- 2506
HttpServer:post("/run/show", function(req) -- 2533
	local Entry = require("Script.Dev.Entry") -- 2534
	local status = Entry.getCurrentEntryStatus() -- 2535
	if not (status.returnToEditor and status.runId == req.body.runId) then -- 2536
		return { -- 2536
			success = false -- 2536
		} -- 2536
	end -- 2536
	if App.webIDEEnabled then -- 2537
		emit("AppWebView", "/ide/hide", false) -- 2537
	end -- 2537
	return { -- 2538
		success = true -- 2538
	} -- 2538
end) -- 2533
HttpServer:postSchedule("/stop", function(req) -- 2540
	local Entry = require("Script.Dev.Entry") -- 2541
	if req.body and req.body.runId then -- 2542
		local status = Entry.getCurrentEntryStatus() -- 2543
		if not (status.running and status.runId == req.body.runId) then -- 2544
			return { -- 2544
				success = false -- 2544
			} -- 2544
		end -- 2544
	end -- 2542
	return { -- 2545
		success = Entry.stop() -- 2545
	} -- 2545
end) -- 2540
local minifyAsync -- 2547
minifyAsync = function(sourcePath, minifyPath) -- 2547
	if not Content:exist(sourcePath) then -- 2548
		return -- 2548
	end -- 2548
	local Entry = require("Script.Dev.Entry") -- 2549
	local errors = { } -- 2550
	local files = Entry.getAllFiles(sourcePath, { -- 2551
		"lua" -- 2551
	}, true) -- 2551
	do -- 2552
		local _accum_0 = { } -- 2552
		local _len_0 = 1 -- 2552
		for _index_0 = 1, #files do -- 2552
			local file = files[_index_0] -- 2552
			if file:sub(1, 1) ~= '.' then -- 2552
				_accum_0[_len_0] = file -- 2552
				_len_0 = _len_0 + 1 -- 2552
			end -- 2552
		end -- 2552
		files = _accum_0 -- 2552
	end -- 2552
	local paths -- 2553
	do -- 2553
		local _tbl_0 = { } -- 2553
		for _index_0 = 1, #files do -- 2553
			local file = files[_index_0] -- 2553
			_tbl_0[Path:getPath(file)] = true -- 2553
		end -- 2553
		paths = _tbl_0 -- 2553
	end -- 2553
	for path in pairs(paths) do -- 2554
		Content:mkdir(Path(minifyPath, path)) -- 2554
	end -- 2554
	local _ <close> = setmetatable({ }, { -- 2555
		__close = function() -- 2555
			package.loaded["luaminify.FormatMini"] = nil -- 2556
			package.loaded["luaminify.ParseLua"] = nil -- 2557
			package.loaded["luaminify.Scope"] = nil -- 2558
			package.loaded["luaminify.Util"] = nil -- 2559
		end -- 2555
	}) -- 2555
	local FormatMini -- 2560
	do -- 2560
		local _obj_0 = require("luaminify") -- 2560
		FormatMini = _obj_0.FormatMini -- 2560
	end -- 2560
	local fileCount = #files -- 2561
	local count = 0 -- 2562
	for _index_0 = 1, #files do -- 2563
		local file = files[_index_0] -- 2563
		thread(function() -- 2564
			local _ <close> = setmetatable({ }, { -- 2565
				__close = function() -- 2565
					count = count + 1 -- 2565
				end -- 2565
			}) -- 2565
			local input = Path(sourcePath, file) -- 2566
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2567
			if Content:exist(input) then -- 2568
				local sourceCodes = Content:loadAsync(input) -- 2569
				local res, err = FormatMini(sourceCodes) -- 2570
				if res then -- 2571
					Content:saveAsync(output, res) -- 2572
					return print("Minify " .. tostring(file)) -- 2573
				else -- 2575
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2575
				end -- 2571
			else -- 2577
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2577
			end -- 2568
		end) -- 2564
		sleep() -- 2578
	end -- 2563
	wait(function() -- 2579
		return count == fileCount -- 2579
	end) -- 2579
	if #errors > 0 then -- 2580
		print(table.concat(errors, '\n')) -- 2581
	end -- 2580
	print("Obfuscation done.") -- 2582
	return files -- 2583
end -- 2547
local zipping = false -- 2585
HttpServer:postSchedule("/zip", function(req) -- 2586
	do -- 2587
		local _type_0 = type(req) -- 2587
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2587
		if _tab_0 then -- 2587
			local path -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					path = _obj_0.path -- 2587
				end -- 2587
			end -- 2587
			local zipFile -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					zipFile = _obj_0.zipFile -- 2587
				end -- 2587
			end -- 2587
			local obfuscated -- 2587
			do -- 2587
				local _obj_0 = req.body -- 2587
				local _type_1 = type(_obj_0) -- 2587
				if "table" == _type_1 or "userdata" == _type_1 then -- 2587
					obfuscated = _obj_0.obfuscated -- 2587
				end -- 2587
			end -- 2587
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2587
				if zipping then -- 2588
					goto failed -- 2588
				end -- 2588
				zipping = true -- 2589
				local _ <close> = setmetatable({ }, { -- 2590
					__close = function() -- 2590
						zipping = false -- 2590
					end -- 2590
				}) -- 2590
				if not Content:exist(path) then -- 2591
					goto failed -- 2591
				end -- 2591
				Content:mkdir(Path:getPath(zipFile)) -- 2592
				if obfuscated then -- 2593
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2594
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2595
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2596
					Content:remove(scriptPath) -- 2597
					Content:remove(obfuscatedPath) -- 2598
					Content:remove(tempPath) -- 2599
					Content:mkdir(scriptPath) -- 2600
					Content:mkdir(obfuscatedPath) -- 2601
					Content:mkdir(tempPath) -- 2602
					if not Content:copyAsync(path, tempPath) then -- 2603
						goto failed -- 2603
					end -- 2603
					local Entry = require("Script.Dev.Entry") -- 2604
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2605
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2606
						"tl", -- 2606
						"yue", -- 2606
						"lua", -- 2606
						"ts", -- 2606
						"tsx", -- 2606
						"vs", -- 2606
						"bl", -- 2606
						"xml", -- 2606
						"wa", -- 2606
						"mod" -- 2606
					}, true) -- 2606
					for _index_0 = 1, #scriptFiles do -- 2607
						local file = scriptFiles[_index_0] -- 2607
						Content:remove(Path(tempPath, file)) -- 2608
					end -- 2607
					for _index_0 = 1, #luaFiles do -- 2609
						local file = luaFiles[_index_0] -- 2609
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2610
					end -- 2609
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2611
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2612
					end) then -- 2611
						goto failed -- 2611
					end -- 2611
					return { -- 2613
						success = true -- 2613
					} -- 2613
				else -- 2615
					local includeFile -- 2615
					includeFile = function(file) -- 2615
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2616
					end -- 2615
					do -- 2617
						local limits = req.body.previewLimits -- 2617
						if limits then -- 2617
							local count, total = 0, 0 -- 2618
							local _list_0 = Content:getAllFiles(path) -- 2619
							for _index_0 = 1, #_list_0 do -- 2619
								local file = _list_0[_index_0] -- 2619
								if not includeFile(file) then -- 2620
									goto _continue_0 -- 2620
								end -- 2620
								local size = Content:getAttr(Path(path, file)) or 0 -- 2621
								count = count + 1 -- 2622
								total = total + size -- 2623
								if count > limits.files or size > limits.single or total > limits.total then -- 2624
									return { -- 2625
										success = false, -- 2625
										limitExceeded = true -- 2625
									} -- 2625
								end -- 2624
								::_continue_0:: -- 2620
							end -- 2619
						end -- 2617
					end -- 2617
					return { -- 2626
						success = Content:zipAsync(path, zipFile, includeFile) -- 2626
					} -- 2626
				end -- 2593
			end -- 2587
		end -- 2587
	end -- 2587
	::failed:: -- 2627
	return { -- 2586
		success = false -- 2586
	} -- 2586
end) -- 2586
HttpServer:postSchedule("/unzip", function(req) -- 2629
	do -- 2630
		local _type_0 = type(req) -- 2630
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2630
		if _tab_0 then -- 2630
			local zipFile -- 2630
			do -- 2630
				local _obj_0 = req.body -- 2630
				local _type_1 = type(_obj_0) -- 2630
				if "table" == _type_1 or "userdata" == _type_1 then -- 2630
					zipFile = _obj_0.zipFile -- 2630
				end -- 2630
			end -- 2630
			local path -- 2630
			do -- 2630
				local _obj_0 = req.body -- 2630
				local _type_1 = type(_obj_0) -- 2630
				if "table" == _type_1 or "userdata" == _type_1 then -- 2630
					path = _obj_0.path -- 2630
				end -- 2630
			end -- 2630
			if zipFile ~= nil and path ~= nil then -- 2630
				return { -- 2631
					success = Content:unzipAsync(zipFile, path, function(file) -- 2631
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2632
					end) -- 2631
				} -- 2631
			end -- 2630
		end -- 2630
	end -- 2630
	return { -- 2629
		success = false -- 2629
	} -- 2629
end) -- 2629
HttpServer:post("/editing-info", function(req) -- 2634
	local Entry = require("Script.Dev.Entry") -- 2635
	local config = Entry.getConfig() -- 2636
	local _type_0 = type(req) -- 2637
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2637
	local _match_0 = false -- 2637
	if _tab_0 then -- 2637
		local editingInfo -- 2637
		do -- 2637
			local _obj_0 = req.body -- 2637
			local _type_1 = type(_obj_0) -- 2637
			if "table" == _type_1 or "userdata" == _type_1 then -- 2637
				editingInfo = _obj_0.editingInfo -- 2637
			end -- 2637
		end -- 2637
		if editingInfo ~= nil then -- 2637
			_match_0 = true -- 2637
			config.editingInfo = editingInfo -- 2638
			return { -- 2639
				success = true -- 2639
			} -- 2639
		end -- 2637
	end -- 2637
	if not _match_0 then -- 2637
		if not (config.editingInfo ~= nil) then -- 2641
			local folder -- 2642
			if App.locale:match('^zh') then -- 2642
				folder = 'zh-Hans' -- 2642
			else -- 2642
				folder = 'en' -- 2642
			end -- 2642
			config.editingInfo = json.encode({ -- 2644
				index = 0, -- 2644
				files = { -- 2646
					{ -- 2647
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2647
						title = "welcome.md" -- 2648
					} -- 2646
				} -- 2645
			}) -- 2643
		end -- 2641
		return { -- 2652
			success = true, -- 2652
			editingInfo = config.editingInfo -- 2652
		} -- 2652
	end -- 2637
end) -- 2634
HttpServer:post("/command", function(req) -- 2654
	do -- 2655
		local _type_0 = type(req) -- 2655
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2655
		if _tab_0 then -- 2655
			local code -- 2655
			do -- 2655
				local _obj_0 = req.body -- 2655
				local _type_1 = type(_obj_0) -- 2655
				if "table" == _type_1 or "userdata" == _type_1 then -- 2655
					code = _obj_0.code -- 2655
				end -- 2655
			end -- 2655
			local log -- 2655
			do -- 2655
				local _obj_0 = req.body -- 2655
				local _type_1 = type(_obj_0) -- 2655
				if "table" == _type_1 or "userdata" == _type_1 then -- 2655
					log = _obj_0.log -- 2655
				end -- 2655
			end -- 2655
			if code ~= nil and log ~= nil then -- 2655
				emit("AppCommand", code, log) -- 2656
				return { -- 2657
					success = true -- 2657
				} -- 2657
			end -- 2655
		end -- 2655
	end -- 2655
	return { -- 2654
		success = false -- 2654
	} -- 2654
end) -- 2654
HttpServer:post("/log/save", function() -- 2659
	local folder = ".download" -- 2660
	local fullLogFile = "dora_full_logs.txt" -- 2661
	local fullFolder = Path(Content.writablePath, folder) -- 2662
	Content:mkdir(fullFolder) -- 2663
	local logPath = Path(fullFolder, fullLogFile) -- 2664
	if App:saveLog(logPath) then -- 2665
		return { -- 2666
			success = true, -- 2666
			path = Path(folder, fullLogFile) -- 2666
		} -- 2666
	end -- 2665
	return { -- 2659
		success = false -- 2659
	} -- 2659
end) -- 2659
local tailLines -- 2668
tailLines = function(text, count) -- 2668
	local lines = { } -- 2669
	text = text:gsub("\r\n", "\n") -- 2670
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2671
		lines[#lines + 1] = line -- 2672
	end -- 2671
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2673
		table.remove(lines) -- 2674
	end -- 2673
	local start = math.max(1, #lines - count + 1) -- 2675
	local out = { } -- 2676
	for i = start, #lines do -- 2677
		out[#out + 1] = lines[i] -- 2678
	end -- 2677
	return table.concat(out, "\n") -- 2679
end -- 2668
HttpServer:post("/log", function(req) -- 2681
	local count = 100 -- 2682
	if req and req.body and req.body.count ~= nil then -- 2683
		count = req.body.count -- 2684
	end -- 2683
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2685
		return { -- 2686
			success = false, -- 2686
			message = "count must be a positive integer" -- 2686
		} -- 2686
	end -- 2685
	local folder = ".download" -- 2687
	local fullLogFile = "dora_full_logs.txt" -- 2688
	local fullFolder = Path(Content.writablePath, folder) -- 2689
	Content:mkdir(fullFolder) -- 2690
	local logPath = Path(fullFolder, fullLogFile) -- 2691
	if App:saveLog(logPath) then -- 2692
		local text = Content:load(logPath) -- 2693
		if text then -- 2694
			return { -- 2695
				success = true, -- 2695
				log = tailLines(text, count) -- 2695
			} -- 2695
		else -- 2697
			return { -- 2697
				success = false, -- 2697
				message = "failed to read log" -- 2697
			} -- 2697
		end -- 2694
	else -- 2699
		return { -- 2699
			success = false, -- 2699
			message = "failed to save log" -- 2699
		} -- 2699
	end -- 2692
	return { -- 2681
		success = false -- 2681
	} -- 2681
end) -- 2681
HttpServer:post("/yarn/check", function(req) -- 2701
	local yarncompile = require("yarncompile") -- 2702
	do -- 2703
		local _type_0 = type(req) -- 2703
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2703
		if _tab_0 then -- 2703
			local code -- 2703
			do -- 2703
				local _obj_0 = req.body -- 2703
				local _type_1 = type(_obj_0) -- 2703
				if "table" == _type_1 or "userdata" == _type_1 then -- 2703
					code = _obj_0.code -- 2703
				end -- 2703
			end -- 2703
			if code ~= nil then -- 2703
				local jsonObject = json.decode(code) -- 2704
				if jsonObject then -- 2704
					local errors = { } -- 2705
					local _list_0 = jsonObject.nodes -- 2706
					for _index_0 = 1, #_list_0 do -- 2706
						local node = _list_0[_index_0] -- 2706
						local title, body = node.title, node.body -- 2707
						local luaCode, err = yarncompile(body) -- 2708
						if not luaCode then -- 2708
							errors[#errors + 1] = title .. ":" .. err -- 2709
						end -- 2708
					end -- 2706
					return { -- 2710
						success = true, -- 2710
						syntaxError = table.concat(errors, "\n\n") -- 2710
					} -- 2710
				end -- 2704
			end -- 2703
		end -- 2703
	end -- 2703
	return { -- 2701
		success = false -- 2701
	} -- 2701
end) -- 2701
HttpServer:post("/yarn/check-file", function(req) -- 2712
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
				local res, _, err = yarncompile(code, true) -- 2715
				if not res then -- 2715
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2716
					return { -- 2717
						success = false, -- 2717
						message = message, -- 2717
						line = line, -- 2717
						column = column, -- 2717
						node = node -- 2717
					} -- 2717
				end -- 2715
			end -- 2714
		end -- 2714
	end -- 2714
	return { -- 2712
		success = true -- 2712
	} -- 2712
end) -- 2712
getWaProjectDirFromFile = function(file) -- 2719
	local current -- 2720
	if Content:isdir(file) then -- 2720
		current = file -- 2720
	else -- 2720
		current = Path:getPath(file) -- 2720
	end -- 2720
	if current == "" then -- 2721
		return nil -- 2721
	end -- 2721
	repeat -- 2722
		local modPath = Path(current, "wa.mod") -- 2723
		if Content:exist(modPath) then -- 2724
			return current, modPath -- 2725
		end -- 2724
		local parent = Path:getPath(current) -- 2726
		if parent == "" or parent == current then -- 2727
			break -- 2727
		end -- 2727
		current = parent -- 2728
	until false -- 2722
	return nil -- 2730
end -- 2719
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2732
	do -- 2733
		local _type_0 = type(req) -- 2733
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2733
		if _tab_0 then -- 2733
			local path -- 2733
			do -- 2733
				local _obj_0 = req.body -- 2733
				local _type_1 = type(_obj_0) -- 2733
				if "table" == _type_1 or "userdata" == _type_1 then -- 2733
					path = _obj_0.path -- 2733
				end -- 2733
			end -- 2733
			if path ~= nil then -- 2733
				local projDir = getWaProjectDirFromFile(path) -- 2734
				if projDir then -- 2734
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2735
					if not Content:exist(sourceDoraPath) then -- 2736
						return { -- 2737
							success = false, -- 2737
							message = "missing dora template" -- 2737
						} -- 2737
					end -- 2736
					local targetVendorPath = Path(projDir, "vendor") -- 2738
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2739
					if not Content:exist(targetVendorPath) then -- 2740
						if not Content:mkdir(targetVendorPath) then -- 2741
							return { -- 2742
								success = false, -- 2742
								message = "failed to create vendor folder" -- 2742
							} -- 2742
						end -- 2741
					elseif not Content:isdir(targetVendorPath) then -- 2743
						return { -- 2744
							success = false, -- 2744
							message = "vendor path is not a folder" -- 2744
						} -- 2744
					end -- 2740
					if Content:exist(targetDoraPath) then -- 2745
						if not Content:remove(targetDoraPath) then -- 2746
							return { -- 2747
								success = false, -- 2747
								message = "failed to remove old dora" -- 2747
							} -- 2747
						end -- 2746
					end -- 2745
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2748
						return { -- 2749
							success = false, -- 2749
							message = "failed to copy dora" -- 2749
						} -- 2749
					end -- 2748
					return { -- 2750
						success = true -- 2750
					} -- 2750
				else -- 2752
					return { -- 2752
						success = false, -- 2752
						message = 'Wa file needs a project' -- 2752
					} -- 2752
				end -- 2734
			end -- 2733
		end -- 2733
	end -- 2733
	return { -- 2732
		success = false, -- 2732
		message = "invalid call" -- 2732
	} -- 2732
end) -- 2732
HttpServer:postSchedule("/wa/build", function(req) -- 2754
	do -- 2755
		local _type_0 = type(req) -- 2755
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2755
		if _tab_0 then -- 2755
			local path -- 2755
			do -- 2755
				local _obj_0 = req.body -- 2755
				local _type_1 = type(_obj_0) -- 2755
				if "table" == _type_1 or "userdata" == _type_1 then -- 2755
					path = _obj_0.path -- 2755
				end -- 2755
			end -- 2755
			if path ~= nil then -- 2755
				local projDir = getWaProjectDirFromFile(path) -- 2756
				if projDir then -- 2756
					local message = Wasm:buildWaAsync(projDir) -- 2757
					if message == "" then -- 2758
						return { -- 2759
							success = true -- 2759
						} -- 2759
					else -- 2761
						return { -- 2761
							success = false, -- 2761
							message = message -- 2761
						} -- 2761
					end -- 2758
				else -- 2763
					return { -- 2763
						success = false, -- 2763
						message = 'Wa file needs a project' -- 2763
					} -- 2763
				end -- 2756
			end -- 2755
		end -- 2755
	end -- 2755
	return { -- 2764
		success = false, -- 2764
		message = 'failed to build' -- 2764
	} -- 2764
end) -- 2754
HttpServer:postSchedule("/wa/format", function(req) -- 2766
	do -- 2767
		local _type_0 = type(req) -- 2767
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2767
		if _tab_0 then -- 2767
			local file -- 2767
			do -- 2767
				local _obj_0 = req.body -- 2767
				local _type_1 = type(_obj_0) -- 2767
				if "table" == _type_1 or "userdata" == _type_1 then -- 2767
					file = _obj_0.file -- 2767
				end -- 2767
			end -- 2767
			if file ~= nil then -- 2767
				local code = Wasm:formatWaAsync(file) -- 2768
				if code == "" then -- 2769
					return { -- 2770
						success = false -- 2770
					} -- 2770
				else -- 2772
					return { -- 2772
						success = true, -- 2772
						code = code -- 2772
					} -- 2772
				end -- 2769
			end -- 2767
		end -- 2767
	end -- 2767
	return { -- 2773
		success = false -- 2773
	} -- 2773
end) -- 2766
HttpServer:postSchedule("/project/create", function(req) -- 2775
	do -- 2776
		local _type_0 = type(req) -- 2776
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2776
		if _tab_0 then -- 2776
			local parent -- 2776
			do -- 2776
				local _obj_0 = req.body -- 2776
				local _type_1 = type(_obj_0) -- 2776
				if "table" == _type_1 or "userdata" == _type_1 then -- 2776
					parent = _obj_0.parent -- 2776
				end -- 2776
			end -- 2776
			local name -- 2776
			do -- 2776
				local _obj_0 = req.body -- 2776
				local _type_1 = type(_obj_0) -- 2776
				if "table" == _type_1 or "userdata" == _type_1 then -- 2776
					name = _obj_0.name -- 2776
				end -- 2776
			end -- 2776
			local kind -- 2776
			do -- 2776
				local _obj_0 = req.body -- 2776
				local _type_1 = type(_obj_0) -- 2776
				if "table" == _type_1 or "userdata" == _type_1 then -- 2776
					kind = _obj_0.kind -- 2776
				end -- 2776
			end -- 2776
			if parent ~= nil and name ~= nil and kind ~= nil then -- 2776
				if not (type(parent) == "string" and Content:isAbsolutePath(parent) and relativeToRoot(parent, Content.writablePath) ~= nil and not isIDEWebViewProfilePath(parent)) then -- 2777
					return invalidArguments -- 2777
				end -- 2777
				return require("Script.Dev.ProjectCreate").create(parent, name, kind) -- 2778
			end -- 2776
		end -- 2776
	end -- 2776
	return invalidArguments -- 2775
end) -- 2775
HttpServer:postSchedule("/wa/create", function(req) -- 2780
	do -- 2781
		local _type_0 = type(req) -- 2781
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2781
		if _tab_0 then -- 2781
			local path -- 2781
			do -- 2781
				local _obj_0 = req.body -- 2781
				local _type_1 = type(_obj_0) -- 2781
				if "table" == _type_1 or "userdata" == _type_1 then -- 2781
					path = _obj_0.path -- 2781
				end -- 2781
			end -- 2781
			if path ~= nil then -- 2781
				return require("Script.Dev.ProjectCreate").createWa(path) -- 2782
			end -- 2781
		end -- 2781
	end -- 2781
	return { -- 2780
		success = false, -- 2780
		message = "invalid call" -- 2780
	} -- 2780
end) -- 2780
local tsSnapshots = { -- 2785
	readBatch = package.loaded["dora.read_compiler_files"], -- 2785
	trim = package.loaded["dora.trim_compiler_cache"], -- 2786
	editorId = 0, -- 2787
	cacheBytes = 16 * 1024 * 1024, -- 2788
	globs = { -- 2792
		"**.ts", -- 2792
		"**.tsx", -- 2793
		"**.lua", -- 2794
		"!**/.*/**", -- 2795
		"!**/node_modules/**", -- 2796
		"!**/CMakeFiles/**" -- 2797
	} -- 2791
} -- 2784
local compilerDeclarationRoot -- 2799
compilerDeclarationRoot = function() -- 2799
	local locale -- 2800
	if App.locale:match('^zh') then -- 2800
		locale = 'zh-Hans' -- 2800
	else -- 2800
		locale = 'en' -- 2800
	end -- 2800
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2801
end -- 2799
local compilerDefaultLib -- 2803
compilerDefaultLib = function() -- 2803
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2803
end -- 2803
tsSnapshots.collect = function(trim) -- 2805
	if trim == nil then -- 2805
		trim = false -- 2805
	end -- 2805
	if not App.idled then -- 2806
		return -- 2806
	end -- 2806
	local Entry = require("Script.Dev.Entry") -- 2807
	if Entry.getCurrentEntryStatus().running then -- 2808
		return -- 2808
	end -- 2808
	collectgarbage() -- 2809
	if trim and tsSnapshots.trim then -- 2810
		return tsSnapshots.trim() -- 2810
	end -- 2810
end -- 2805
tsSnapshots.pack = function(files, root, id, previous) -- 2814
	local base = tsSnapshots.previous -- 2815
	if not (base and previous == base.id and root == base.root) then -- 2816
		base = nil -- 2816
	end -- 2816
	local contents, contentIds, entries = { }, { }, { } -- 2817
	local total = 0 -- 2818
	for _index_0 = 1, #files do -- 2819
		local entry = files[_index_0] -- 2819
		local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2820
		total = total + (#file + #content) -- 2821
		if base and base.files[file] == content then -- 2822
			entries[#entries + 1] = { -- 2823
				file = file, -- 2823
				moduleName = moduleName, -- 2823
				sourcePath = sourcePath, -- 2823
				unchanged = true -- 2823
			} -- 2823
			goto _continue_0 -- 2824
		end -- 2822
		local first = contentIds[#content] -- 2827
		local index = first -- 2828
		if first and contents[first] ~= content then -- 2829
			index = contentIds[content] -- 2830
		end -- 2829
		if not index then -- 2831
			index = #contents + 1 -- 2832
			contents[index] = content -- 2833
			if first then -- 2834
				contentIds[content] = index -- 2835
			else -- 2837
				contentIds[#content] = index -- 2837
			end -- 2834
		end -- 2831
		entries[#entries + 1] = { -- 2838
			file = file, -- 2838
			moduleName = moduleName, -- 2838
			sourcePath = sourcePath, -- 2838
			index = index -- 2838
		} -- 2838
		::_continue_0:: -- 2820
	end -- 2819
	if HttpServer.wsConnectionCount > 0 then -- 2839
		local remaining = tsSnapshots.cacheBytes -- 2842
		if total > remaining then -- 2843
			if App.idled and not tsSnapshots.collecting then -- 2846
				tsSnapshots.collecting = true -- 2847
				Director.systemScheduler:schedule(once(function() -- 2848
					sleep() -- 2849
					tsSnapshots.collecting = false -- 2850
					return tsSnapshots.collect() -- 2851
				end)) -- 2848
			end -- 2846
			do -- 2852
				local _accum_0 = { } -- 2852
				local _len_0 = 1 -- 2852
				for _index_0 = 1, #files do -- 2852
					local entry = files[_index_0] -- 2852
					_accum_0[_len_0] = entry -- 2852
					_len_0 = _len_0 + 1 -- 2852
				end -- 2852
				files = _accum_0 -- 2852
			end -- 2852
			table.sort(files, function(a, b) -- 2853
				local sa, sb = #a.file + #a.content, #b.file + #b.content -- 2854
				if sa == sb then -- 2855
					return a.file < b.file -- 2855
				else -- 2855
					return sa < sb -- 2855
				end -- 2855
			end) -- 2853
		end -- 2843
		local byPath = { } -- 2856
		for _index_0 = 1, #files do -- 2857
			local _des_0 = files[_index_0] -- 2857
			local file, content = _des_0.file, _des_0.content -- 2857
			local cost = #file + #content -- 2858
			if cost > remaining then -- 2859
				break -- 2859
			end -- 2859
			byPath[file] = content -- 2860
			remaining = remaining - cost -- 2861
		end -- 2857
		tsSnapshots.previous = { -- 2862
			id = id, -- 2862
			root = root, -- 2862
			files = byPath -- 2862
		} -- 2862
	end -- 2839
	return { -- 2863
		contents = contents, -- 2863
		entries = entries, -- 2863
		baseId = base and base.id -- 2863
	} -- 2863
end -- 2814
local _anon_func_12 = function(file) -- 2907
	local _val_0 = Path:getExt(file) -- 2907
	return "ts" == _val_0 or "tsx" == _val_0 -- 2907
end -- 2907
local collectTSVirtualFiles -- 2865
collectTSVirtualFiles = function(sourceRoot, sourceFiles) -- 2865
	if sourceFiles == nil then -- 2865
		sourceFiles = nil -- 2865
	end -- 2865
	local files = { } -- 2866
	local seen = { } -- 2867
	local paths, loaded = { }, { } -- 2868
	local sliceStarted = App.runningTime -- 2871
	local yieldIfNeeded -- 2872
	yieldIfNeeded = function() -- 2872
		if App.runningTime - sliceStarted >= 0.004 then -- 2873
			sleep() -- 2874
			sliceStarted = App.runningTime -- 2875
		end -- 2873
	end -- 2872
	local addFile -- 2876
	addFile = function(file, moduleName, virtualFile) -- 2876
		if moduleName == nil then -- 2876
			moduleName = nil -- 2876
		end -- 2876
		if virtualFile == nil then -- 2876
			virtualFile = nil -- 2876
		end -- 2876
		local targetFile = virtualFile or file -- 2877
		do -- 2878
			local entry = seen[targetFile] -- 2878
			if entry then -- 2878
				if moduleName and moduleName ~= "" then -- 2879
					entry.moduleName = moduleName -- 2879
				end -- 2879
				return -- 2880
			end -- 2878
		end -- 2878
		yieldIfNeeded() -- 2881
		if loaded[file] == nil then -- 2884
			if sourceFiles and sourceFiles[file] then -- 2885
				loaded[file] = sourceFiles[file] -- 2886
			else -- 2888
				paths[#paths + 1] = file -- 2888
				loaded[file] = (tsSnapshots.previous and tsSnapshots.previous.files[targetFile]) or false -- 2889
			end -- 2885
		end -- 2884
		local entry = { -- 2890
			file = targetFile, -- 2890
			content = file -- 2890
		} -- 2890
		if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2891
			entry.sourcePath = file -- 2891
		end -- 2891
		if moduleName and moduleName ~= "" then -- 2892
			entry.moduleName = moduleName -- 2892
		end -- 2892
		seen[targetFile] = entry -- 2893
		files[#files + 1] = entry -- 2894
	end -- 2876
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2895
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2896
		local builtinPrefix -- 2898
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2898
			builtinPrefix = "Script/" -- 2899
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2900
			builtinPrefix = "" -- 2901
		else -- 2903
			builtinPrefix = nil -- 2903
		end -- 2898
		local _list_0 = Content:glob(sourceRoot, tsSnapshots.globs, nil, false) -- 2904
		for _index_0 = 1, #_list_0 do -- 2904
			local subFile = _list_0[_index_0] -- 2904
			local file = Path(sourceRoot, subFile) -- 2905
			local moduleName = nil -- 2906
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2907
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2908
				if relative then -- 2908
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2909
				end -- 2908
			end -- 2907
			addFile(file, moduleName) -- 2910
		end -- 2904
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2911
		if Content:isdir(libraryRoot) then -- 2912
			local _list_1 = Content:glob(libraryRoot, tsSnapshots.globs, nil, false) -- 2913
			for _index_0 = 1, #_list_1 do -- 2913
				local subFile = _list_1[_index_0] -- 2913
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2914
			end -- 2913
		end -- 2912
	end -- 2895
	local _list_0 = { -- 2915
		"Dev", -- 2915
		"Tools" -- 2915
	} -- 2915
	for _index_0 = 1, #_list_0 do -- 2915
		local namespace = _list_0[_index_0] -- 2915
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2916
		if Content:isdir(builtinRoot) then -- 2917
			local _list_1 = Content:glob(builtinRoot, tsSnapshots.globs, nil, false) -- 2918
			for _index_1 = 1, #_list_1 do -- 2918
				local subFile = _list_1[_index_1] -- 2918
				local file = Path(builtinRoot, subFile) -- 2919
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2920
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2921
			end -- 2918
		end -- 2917
	end -- 2915
	local declarationRoot = compilerDeclarationRoot() -- 2922
	local _list_1 = Content:getFiles(declarationRoot) -- 2923
	for _index_0 = 1, #_list_1 do -- 2923
		local file = _list_1[_index_0] -- 2923
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2924
			local fullPath = Path(declarationRoot, file) -- 2925
			local moduleName = Path:getName(Path:getName(file)) -- 2926
			addFile(fullPath, moduleName) -- 2927
		end -- 2924
	end -- 2923
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2928
	local lualibBundleTarget -- 2929
	if sourceRoot then -- 2929
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2929
	else -- 2929
		lualibBundleTarget = "lualib_bundle.lua" -- 2929
	end -- 2929
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2930
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2931
	local _list_2 = Content:getFiles(lualibRoot) -- 2932
	for _index_0 = 1, #_list_2 do -- 2932
		local file = _list_2[_index_0] -- 2932
		if Path:getExt(file) == "lua" then -- 2933
			local virtualFile -- 2934
			if sourceRoot then -- 2934
				virtualFile = Path(sourceRoot, "lualib", file) -- 2934
			else -- 2934
				virtualFile = Path("lualib", file) -- 2934
			end -- 2934
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2935
		end -- 2933
	end -- 2932
	local first = 1 -- 2936
	while first <= #paths do -- 2937
		yieldIfNeeded() -- 2938
		local nextFile = tsSnapshots.readBatch and tsSnapshots.readBatch(paths, loaded, first) -- 2939
		if nextFile and nextFile > first then -- 2940
			first = nextFile -- 2941
		else -- 2943
			local file = paths[first] -- 2943
			loaded[file] = Content:load(file) or false -- 2944
			first = first + 1 -- 2945
		end -- 2940
	end -- 2937
	for _index_0 = 1, #files do -- 2946
		local entry = files[_index_0] -- 2946
		entry.content = loaded[entry.content] -- 2947
	end -- 2946
	local _accum_0 = { } -- 2948
	local _len_0 = 1 -- 2948
	for _index_0 = 1, #files do -- 2948
		local entry = files[_index_0] -- 2948
		if entry.content then -- 2948
			_accum_0[_len_0] = entry -- 2948
			_len_0 = _len_0 + 1 -- 2948
		end -- 2948
	end -- 2948
	return _accum_0 -- 2948
end -- 2865
local supportsCompilerWebView -- 2950
supportsCompilerWebView = function() -- 2950
	local _val_0 = App.platform -- 2950
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2950
end -- 2950
local projectCompilerScriptRoot -- 2951
projectCompilerScriptRoot = function(sourceRoot) -- 2951
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2952
		return nil -- 2952
	end -- 2952
	return GetProjectScriptRoot(sourceRoot) -- 2953
end -- 2951
local _anon_func_13 = function(file) -- 2957
	local _val_0 = Path:getExt(file) -- 2957
	return "ts" == _val_0 or "tsx" == _val_0 -- 2957
end -- 2957
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2955
	do -- 2956
		local _type_0 = type(req) -- 2956
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2956
		if _tab_0 then -- 2956
			local file -- 2956
			do -- 2956
				local _obj_0 = req.body -- 2956
				local _type_1 = type(_obj_0) -- 2956
				if "table" == _type_1 or "userdata" == _type_1 then -- 2956
					file = _obj_0.file -- 2956
				end -- 2956
			end -- 2956
			if file ~= nil then -- 2956
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2957
					return invalidArguments -- 2957
				end -- 2957
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2958
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2959
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2960
					return invalidArguments -- 2960
				end -- 2960
				local files = collectTSVirtualFiles(snapshotRoot) -- 2961
				local response = { -- 2963
					success = true, -- 2963
					projectRoot = snapshotRoot, -- 2964
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2965
					assetPath = Content.assetPath, -- 2966
					defaultLibFileName = compilerDefaultLib() -- 2967
				} -- 2962
				if req.body.packed == true then -- 2968
					tsSnapshots.editorId = tsSnapshots.editorId + 1 -- 2969
					response.snapshotId = "editor-" .. tostring(tsSnapshots.editorId) -- 2970
					response.packedFiles = tsSnapshots.pack(files, snapshotRoot, response.snapshotId, req.body.previous) -- 2971
				else -- 2973
					response.files = files -- 2973
				end -- 2968
				return response -- 2974
			end -- 2956
		end -- 2956
	end -- 2956
	return invalidArguments -- 2955
end) -- 2955
local webIDECompilerReady = false -- 2976
local webIDEConnectionGeneration = 0 -- 2977
local tsProbeId = 0 -- 2978
local probeWebIDECompiler -- 2980
probeWebIDECompiler = function(isCancelled) -- 2980
	if HttpServer.wsConnectionCount == 0 then -- 2981
		return false -- 2981
	end -- 2981
	tsProbeId = tsProbeId + 1 -- 2982
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2983
	local generation = webIDEConnectionGeneration -- 2984
	local done, ready = false, false -- 2985
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2986
	local multiple = expectedResponses > 1 -- 2989
	local previous = tsSnapshots.previous and tsSnapshots.previous.id -- 2990
	local target = nil -- 2991
	local deadline = App.runningTime + 5 -- 2992
	local listener = Node() -- 2993
	listener:gslot("AppWS", function(event) -- 2994
		if event.type == "Receive" then -- 2995
			local res = json.decode(event.msg) -- 2996
			if res then -- 2996
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2997
					responses = responses + 1 -- 2998
					if res.success == true and res.httpSnapshot == true then -- 2999
						ready = true -- 3000
						local client = res.compilerClient -- 3001
						if multiple and type(client) == "string" and #client > 0 and #client <= 128 then -- 3002
							local warm = previous and previous == res.snapshotId -- 3003
							if not target or warm then -- 3004
								target = client -- 3004
							end -- 3004
							if warm or not previous then -- 3005
								done = true -- 3005
							end -- 3005
						end -- 3002
						deadline = math.min(deadline, App.runningTime + 0.03) -- 3007
					end -- 2999
					done = done or (ready and not multiple) or responses >= expectedResponses -- 3008
				end -- 2997
			end -- 2996
		end -- 2995
	end) -- 2994
	emit("AppWS", "Send", json.encode({ -- 3009
		name = "TranspileTSProbe", -- 3009
		id = requestId, -- 3009
		selectClient = multiple or nil -- 3009
	})) -- 3009
	wait(function() -- 3010
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3010
	end) -- 3010
	listener:removeFromParent() -- 3011
	if generation ~= webIDEConnectionGeneration then -- 3012
		return false -- 3012
	end -- 3012
	ready = ready and HttpServer.wsConnectionCount > 0 -- 3013
	webIDECompilerReady = ready -- 3014
	return ready, target, multiple -- 3015
end -- 2980
local _anon_func_14 = function(_with_0, event) -- 3021
	local _val_0 = event.type -- 3021
	return "Open" == _val_0 or "Close" == _val_0 -- 3021
end -- 3021
do -- 3018
	local _with_0 = Node() -- 3018
	_with_0:addTo(Director.systemUI) -- 3019
	_with_0:gslot("AppWS", function(event) -- 3020
		if _anon_func_14(_with_0, event) then -- 3021
			webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 3022
			webIDECompilerReady = false -- 3023
			if HttpServer.wsConnectionCount > 0 then -- 3024
				return thread(function() -- 3025
					return probeWebIDECompiler() -- 3025
				end) -- 3025
			elseif tsSnapshots.previous then -- 3026
				tsSnapshots.previous = nil -- 3027
				return tsSnapshots.collect(true) -- 3028
			end -- 3024
		end -- 3021
	end) -- 3020
end -- 3018
local _anon_func_15 = function(res) -- 3085
	if res.success then -- 3085
		return "tool" -- 3085
	else -- 3085
		return res.failureKind -- 3085
	end -- 3085
end -- 3085
local transpileTSFileWithWebIDE -- 3030
do -- 3030
	local tsBuildRequestId = 0 -- 3031
	local webIDECompilerJobs = { } -- 3032
	local snapshotIds = setmetatable({ }, { -- 3033
		__mode = "k" -- 3033
	}) -- 3033
	HttpServer:post("/ts/compiler-job", function(req) -- 3035
		do -- 3036
			local _type_0 = type(req) -- 3036
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3036
			if _tab_0 then -- 3036
				local id -- 3036
				do -- 3036
					local _obj_0 = req.body -- 3036
					local _type_1 = type(_obj_0) -- 3036
					if "table" == _type_1 or "userdata" == _type_1 then -- 3036
						id = _obj_0.id -- 3036
					end -- 3036
				end -- 3036
				if id ~= nil then -- 3036
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 3037
					if job then -- 3037
						if not (req.body.packed == true) then -- 3038
							return job -- 3038
						end -- 3038
						local response = { } -- 3039
						for key, value in pairs(job) do -- 3040
							if not (key == "files") then -- 3041
								response[key] = value -- 3041
							end -- 3041
						end -- 3040
						response.packedFiles = tsSnapshots.pack(job.files, job.projectRoot, job.snapshotId, req.body.previous) -- 3042
						return response -- 3043
					end -- 3037
				end -- 3036
			end -- 3036
		end -- 3036
		return { -- 3035
			success = false, -- 3035
			message = "TypeScript compiler job expired" -- 3035
		} -- 3035
	end) -- 3035
	local run -- 3044
	run = function(file, content, sourceRoot, files, isCancelled, canRetry) -- 3044
		if canRetry == nil then -- 3044
			canRetry = true -- 3044
		end -- 3044
		local snapshot = snapshotIds[files] -- 3046
		local ready = snapshot and snapshot.generation == webIDEConnectionGeneration and webIDECompilerReady and HttpServer.wsConnectionCount > 0 -- 3047
		if not ready then -- 3048
			local generation = webIDEConnectionGeneration -- 3049
			local ok, target, multiple = probeWebIDECompiler(isCancelled) -- 3050
			if not ok then -- 3051
				if isCancelled and isCancelled() then -- 3052
					return { -- 3053
						success = false, -- 3053
						file = file, -- 3053
						message = "build canceled", -- 3053
						interrupted = true -- 3053
					} -- 3053
				end -- 3052
				if canRetry and generation ~= webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 then -- 3054
					return run(file, content, sourceRoot, files, isCancelled, false) -- 3055
				end -- 3054
				return { -- 3056
					success = false, -- 3056
					file = file, -- 3056
					message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 3056
					failureKind = "tool" -- 3056
				} -- 3056
			end -- 3051
			snapshot = { -- 3057
				generation = generation, -- 3057
				target = target, -- 3057
				multiple = multiple -- 3057
			} -- 3057
			snapshotIds[files] = snapshot -- 3058
		end -- 3048
		tsBuildRequestId = tsBuildRequestId + 1 -- 3059
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 3060
		snapshot.id = snapshot.id or requestId -- 3061
		local done, closed = false, false -- 3062
		local result = nil -- 3063
		local phase = "receiving the source snapshot" -- 3064
		local deadline = App.runningTime + 90 -- 3065
		webIDECompilerJobs[requestId] = { -- 3066
			success = true, -- 3066
			snapshotId = snapshot.id, -- 3066
			file = file, -- 3066
			content = content, -- 3066
			projectRoot = sourceRoot, -- 3066
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3066
			files = files, -- 3066
			assetPath = Content.assetPath, -- 3066
			defaultLibFileName = compilerDefaultLib() -- 3066
		} -- 3066
		local _ <close> = setmetatable({ }, { -- 3067
			__close = function() -- 3067
				webIDECompilerJobs[requestId] = nil -- 3067
			end -- 3067
		}) -- 3067
		local listener = Node() -- 3068
		listener:gslot("AppWS", function(event) -- 3069
			if event.type == "Close" then -- 3070
				closed = true -- 3071
			elseif event.type == "Receive" then -- 3072
				local res = json.decode(event.msg) -- 3073
				if res then -- 3073
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 3074
						phase = "compiling TypeScript" -- 3075
						deadline = App.runningTime + 30 -- 3076
					end -- 3074
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3077
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3078
							local luaFile = Path:replaceExt(file, "lua") -- 3079
							if Content:save(luaFile, res.luaCode) then -- 3080
								result = { -- 3081
									success = true, -- 3081
									file = file -- 3081
								} -- 3081
							else -- 3083
								result = { -- 3083
									success = false, -- 3083
									file = file, -- 3083
									message = "failed to save " .. tostring(luaFile) -- 3083
								} -- 3083
							end -- 3080
						else -- 3085
							result = { -- 3085
								success = false, -- 3085
								file = file, -- 3085
								message = res.message or "Compiler returned no Lua output", -- 3085
								failureKind = _anon_func_15(res) -- 3085
							} -- 3085
						end -- 3078
						done = true -- 3086
					end -- 3077
				end -- 3073
			end -- 3070
		end) -- 3069
		local request = { -- 3087
			name = "TranspileTS", -- 3087
			id = requestId, -- 3087
			snapshotViaHttp = true, -- 3087
			snapshotId = snapshot.id, -- 3087
			file = file -- 3087
		} -- 3087
		if snapshot.target then -- 3088
			request.name = "TranspileTSForClient" -- 3090
			request.target = snapshot.target -- 3091
		elseif snapshot.multiple then -- 3092
			request.legacyOnly = true -- 3093
		end -- 3088
		emit("AppWS", "Send", json.encode(request)) -- 3094
		wait(function() -- 3095
			return done or closed or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3095
		end) -- 3095
		listener:removeFromParent() -- 3096
		if not done then -- 3097
			webIDECompilerReady = false -- 3098
			if isCancelled and isCancelled() then -- 3099
				return { -- 3100
					success = false, -- 3100
					file = file, -- 3100
					message = "build canceled", -- 3100
					interrupted = true -- 3100
				} -- 3100
			end -- 3099
			if closed and canRetry and HttpServer.wsConnectionCount > 0 then -- 3103
				webIDECompilerJobs[requestId] = nil -- 3104
				return run(file, content, sourceRoot, files, isCancelled, false) -- 3105
			end -- 3103
			local message -- 3106
			if closed or HttpServer.wsConnectionCount == 0 then -- 3106
				message = "Web IDE disconnected during TypeScript build" -- 3107
			else -- 3109
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3109
			end -- 3106
			return { -- 3110
				success = false, -- 3110
				file = file, -- 3110
				message = message, -- 3110
				failureKind = "tool" -- 3110
			} -- 3110
		end -- 3097
		return result -- 3111
	end -- 3044
	transpileTSFileWithWebIDE = run -- 3112
end -- 3030
local compilerReadyTimeout <const> = 15 -- 3114
local compilerBuildTimeout <const> = 30 -- 3115
local compilerIdleCloseSeconds <const> = 8 -- 3116
local compilerReady = false -- 3117
local compilerRequested = false -- 3118
local compilerFailure = nil -- 3119
local compilerUsers = 0 -- 3120
local compilerCloseGeneration = 0 -- 3121
local compilerJobId = 0 -- 3122
local compilerJobs = { } -- 3123
local compilerResults = { } -- 3124
local compilerInFlight = { } -- 3125
HttpServer:post("/compiler/ready", function() -- 3127
	if not compilerRequested then -- 3128
		return { -- 3128
			success = false -- 3128
		} -- 3128
	end -- 3128
	compilerReady = true -- 3129
	return { -- 3130
		success = true -- 3130
	} -- 3130
end) -- 3127
HttpServer:post("/compiler/failure", function(req) -- 3132
	if not compilerRequested then -- 3133
		return { -- 3133
			success = false -- 3133
		} -- 3133
	end -- 3133
	do -- 3134
		local _type_0 = type(req) -- 3134
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3134
		if _tab_0 then -- 3134
			local message -- 3134
			do -- 3134
				local _obj_0 = req.body -- 3134
				local _type_1 = type(_obj_0) -- 3134
				if "table" == _type_1 or "userdata" == _type_1 then -- 3134
					message = _obj_0.message -- 3134
				end -- 3134
			end -- 3134
			if message ~= nil then -- 3134
				if type(message) == "string" then -- 3135
					compilerFailure = message -- 3136
					compilerReady = false -- 3137
					return { -- 3138
						success = true -- 3138
					} -- 3138
				end -- 3135
			end -- 3134
		end -- 3134
	end -- 3134
	return { -- 3132
		success = false -- 3132
	} -- 3132
end) -- 3132
HttpServer:postSchedule("/compiler/poll", function() -- 3140
	if not compilerRequested then -- 3141
		return { -- 3141
			success = false -- 3141
		} -- 3141
	end -- 3141
	compilerReady = true -- 3142
	local deadline = App.runningTime + 5 -- 3143
	wait(function() -- 3144
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3144
	end) -- 3144
	if not (compilerRequested and not compilerFailure) then -- 3145
		return { -- 3145
			success = false -- 3145
		} -- 3145
	end -- 3145
	local job = table.remove(compilerJobs, 1) -- 3146
	if job then -- 3147
		compilerInFlight[job.id] = true -- 3148
	end -- 3147
	return { -- 3149
		success = true, -- 3149
		job = job -- 3149
	} -- 3149
end) -- 3140
HttpServer:post("/compiler/result", function(req) -- 3151
	do -- 3152
		local _type_0 = type(req) -- 3152
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3152
		if _tab_0 then -- 3152
			local body = req.body -- 3152
			if body ~= nil then -- 3152
				local id = body.id -- 3153
				if not (id and compilerInFlight[id]) then -- 3154
					return { -- 3154
						success = false, -- 3154
						message = "invalid compiler job" -- 3154
					} -- 3154
				end -- 3154
				compilerInFlight[id] = nil -- 3155
				compilerResults[id] = body -- 3156
				return { -- 3157
					success = true -- 3157
				} -- 3157
			end -- 3152
		end -- 3152
	end -- 3152
	return { -- 3151
		success = false -- 3151
	} -- 3151
end) -- 3151
local acquireCompiler -- 3159
acquireCompiler = function() -- 3159
	compilerUsers = compilerUsers + 1 -- 3160
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3161
	if not compilerRequested then -- 3162
		compilerRequested = true -- 3163
		compilerReady = false -- 3164
		compilerFailure = nil -- 3165
		return emit("AppWebView", "/compiler.html", true) -- 3166
	end -- 3162
end -- 3159
local releaseCompiler -- 3168
releaseCompiler = function() -- 3168
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3169
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3170
	if not (compilerUsers == 0) then -- 3171
		return -- 3171
	end -- 3171
	local closeGeneration = compilerCloseGeneration -- 3172
	return thread(function() -- 3173
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3174
		wait(function() -- 3175
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3176
		end) -- 3175
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3181
			compilerRequested = false -- 3182
			compilerReady = false -- 3183
			return emit("AppWebView", "/compiler.html", false) -- 3184
		end -- 3181
	end) -- 3173
end -- 3168
local removeCompilerJob -- 3186
removeCompilerJob = function(id) -- 3186
	for index = #compilerJobs, 1, -1 do -- 3187
		if compilerJobs[index].id == id then -- 3188
			table.remove(compilerJobs, index) -- 3189
		end -- 3188
	end -- 3187
	compilerInFlight[id] = nil -- 3190
	compilerResults[id] = nil -- 3191
end -- 3186
local transpileTSFileWithCompiler -- 3193
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3193
	acquireCompiler() -- 3194
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3195
	wait(function() -- 3196
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3196
	end) -- 3196
	if not compilerReady then -- 3197
		releaseCompiler() -- 3198
		if isCancelled and isCancelled() then -- 3199
			return { -- 3200
				success = false, -- 3200
				file = file, -- 3200
				message = "build canceled", -- 3200
				interrupted = true -- 3200
			} -- 3200
		end -- 3199
		return { -- 3201
			success = false, -- 3201
			file = file, -- 3201
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3201
			failureKind = "tool" -- 3201
		} -- 3201
	end -- 3197
	compilerJobId = compilerJobId + 1 -- 3202
	local jobId = compilerJobId -- 3203
	compilerJobs[#compilerJobs + 1] = { -- 3205
		id = jobId, -- 3205
		file = file, -- 3206
		content = content, -- 3207
		projectRoot = sourceRoot, -- 3208
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3209
		files = files, -- 3210
		assetPath = Content.assetPath, -- 3211
		defaultLibFileName = compilerDefaultLib() -- 3212
	} -- 3204
	local deadline = App.runningTime + compilerBuildTimeout -- 3213
	wait(function() -- 3214
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3214
	end) -- 3214
	local response = compilerResults[jobId] -- 3215
	removeCompilerJob(jobId) -- 3216
	releaseCompiler() -- 3217
	if not response then -- 3218
		if isCancelled and isCancelled() then -- 3219
			return { -- 3220
				success = false, -- 3220
				file = file, -- 3220
				message = "build canceled", -- 3220
				interrupted = true -- 3220
			} -- 3220
		end -- 3219
		return { -- 3221
			success = false, -- 3221
			file = file, -- 3221
			message = compilerFailure or "TypeScript transpile timed out", -- 3221
			failureKind = "tool" -- 3221
		} -- 3221
	end -- 3218
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3222
		local luaFile = Path:replaceExt(file, "lua") -- 3223
		if Content:save(luaFile, response.luaCode) then -- 3224
			return { -- 3225
				success = true, -- 3225
				file = file -- 3225
			} -- 3225
		end -- 3224
		return { -- 3226
			success = false, -- 3226
			file = file, -- 3226
			message = "failed to save " .. tostring(luaFile) -- 3226
		} -- 3226
	end -- 3222
	return { -- 3227
		success = false, -- 3227
		file = file, -- 3227
		message = response.message or "TypeScript transpile failed" -- 3227
	} -- 3227
end -- 3193
local compilerFailureListener = Node() -- 3229
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3230
	compilerFailure = message -- 3231
	compilerReady = false -- 3232
end) -- 3230
local transpileTSFile -- 3234
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3234
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3235
	files = files or collectTSVirtualFiles(sourceRoot) -- 3236
	if HttpServer.wsConnectionCount > 0 then -- 3237
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3238
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3239
			return result -- 3239
		end -- 3239
		webIDECompilerReady = false -- 3240
	end -- 3237
	if supportsCompilerWebView() then -- 3241
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3242
	end -- 3241
	return { -- 3243
		success = false, -- 3243
		file = file, -- 3243
		message = "Web IDE compiler not connected", -- 3243
		failureKind = "tool" -- 3243
	} -- 3243
end -- 3234
local buildTypeScriptFiles -- 3245
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3245
	local messages = { } -- 3246
	local recordResult -- 3247
	recordResult = function(result) -- 3247
		messages[#messages + 1] = result -- 3248
		if onResult then -- 3249
			return onResult(result) -- 3249
		end -- 3249
	end -- 3247
	local fileData = { } -- 3250
	for _index_0 = 1, #files do -- 3251
		local file = files[_index_0] -- 3251
		if "d" == Path:getExt(Path:getName(file)) then -- 3252
			goto _continue_0 -- 3252
		end -- 3252
		local content = Content:load(file) -- 3253
		if content then -- 3253
			if content:match("^%s*<%?xml") then -- 3254
				goto _continue_0 -- 3254
			end -- 3254
			fileData[file] = content -- 3255
			emit("AppWS", "Send", json.encode({ -- 3256
				name = "UpdateFile", -- 3256
				file = file, -- 3256
				exists = true, -- 3256
				content = content, -- 3256
				projectRoot = sourceRoot -- 3256
			})) -- 3256
		else -- 3258
			recordResult({ -- 3258
				success = false, -- 3258
				file = file, -- 3258
				message = "failed to read file" -- 3258
			}) -- 3258
		end -- 3253
		::_continue_0:: -- 3252
	end -- 3251
	if next(fileData) then -- 3259
		local snapshot = collectTSVirtualFiles(sourceRoot, fileData) -- 3260
		for file, content in pairs(fileData) do -- 3261
			if isCancelled and isCancelled() then -- 3262
				break -- 3262
			end -- 3262
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3263
		end -- 3261
	end -- 3259
	return messages -- 3264
end -- 3245
local _anon_func_16 = function(message, title) -- 3273
	if message then -- 3273
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3273
	else -- 3273
		return "Failed to build " .. tostring(title) -- 3273
	end -- 3273
end -- 3273
local logTypeScriptBuildResult -- 3266
logTypeScriptBuildResult = function(result) -- 3266
	local file = result.file -- 3267
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3268
	if result.success then -- 3269
		return Log("Info", "Built " .. tostring(title)) -- 3270
	else -- 3272
		local message = result.message -- 3272
		return Log("Error", _anon_func_16(message, title)) -- 3273
	end -- 3269
end -- 3266
local buildTypeScriptBatchWithLog -- 3275
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3275
	if #files == 0 then -- 3276
		return { } -- 3276
	end -- 3276
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3277
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3278
end -- 3275
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3292
	if isDir then -- 3292
		return path -- 3292
	else -- 3292
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3292
	end -- 3292
end -- 3292
local _anon_func_18 = function(path) -- 3295
	local _val_0 = Path:getExt(path) -- 3295
	return "ts" == _val_0 or "tsx" == _val_0 -- 3295
end -- 3295
local _anon_func_19 = function(file) -- 3300
	local _val_0 = Path:getExt(file) -- 3300
	return "ts" == _val_0 or "tsx" == _val_0 -- 3300
end -- 3300
local _anon_func_20 = function(file) -- 3306
	local _val_0 = Path:getExt(file) -- 3306
	return "ts" == _val_0 or "tsx" == _val_0 -- 3306
end -- 3306
HttpServer:postSchedule("/ts/build", function(req) -- 3280
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3281
	local buildSucceeded = false -- 3282
	local _ <close> = setmetatable({ }, { -- 3283
		__close = function() -- 3283
			return finishUpdate(buildSucceeded) -- 3283
		end -- 3283
	}) -- 3283
	do -- 3284
		local _type_0 = type(req) -- 3284
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3284
		if _tab_0 then -- 3284
			local path -- 3284
			do -- 3284
				local _obj_0 = req.body -- 3284
				local _type_1 = type(_obj_0) -- 3284
				if "table" == _type_1 or "userdata" == _type_1 then -- 3284
					path = _obj_0.path -- 3284
				end -- 3284
			end -- 3284
			if path ~= nil then -- 3284
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3285
					return { -- 3286
						success = false, -- 3286
						message = "Web IDE not connected" -- 3286
					} -- 3286
				end -- 3285
				local projectRoot = req.body.projectRoot -- 3287
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3288
				if not Content:exist(path) then -- 3289
					return { -- 3290
						success = false, -- 3290
						message = "path not existed" -- 3290
					} -- 3290
				end -- 3289
				local isDir = Content:isdir(path) -- 3291
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3292
				local messages = { } -- 3293
				if not isDir then -- 3294
					if not (_anon_func_18(path)) then -- 3295
						return { -- 3295
							success = false, -- 3295
							message = "expecting a TypeScript file" -- 3295
						} -- 3295
					end -- 3295
					messages = buildTypeScriptFiles({ -- 3296
						path -- 3296
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3296
				else -- 3297
					local selected = req.body.files -- 3297
					if selected then -- 3297
						if not (type(selected) == "table") then -- 3298
							return { -- 3298
								success = false, -- 3298
								message = "invalid TypeScript targets" -- 3298
							} -- 3298
						end -- 3298
						for _index_0 = 1, #selected do -- 3299
							local file = selected[_index_0] -- 3299
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3300
								return { -- 3301
									success = false, -- 3301
									message = "TypeScript target must be inside the build directory" -- 3301
								} -- 3301
							end -- 3300
						end -- 3299
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3302
					else -- 3304
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3304
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3305
							"!**/.*/**" -- 3305
						}) -- 3305
						for _index_0 = 1, #_list_0 do -- 3305
							local unit = _list_0[_index_0] -- 3305
							local files -- 3306
							do -- 3306
								local _accum_0 = { } -- 3306
								local _len_0 = 1 -- 3306
								local _list_1 = unit.files -- 3306
								for _index_1 = 1, #_list_1 do -- 3306
									local file = _list_1[_index_1] -- 3306
									if _anon_func_20(file) then -- 3306
										_accum_0[_len_0] = file -- 3306
										_len_0 = _len_0 + 1 -- 3306
									end -- 3306
								end -- 3306
								files = _accum_0 -- 3306
							end -- 3306
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3307
							for _index_1 = 1, #_list_1 do -- 3307
								local result = _list_1[_index_1] -- 3307
								messages[#messages + 1] = result -- 3308
							end -- 3307
						end -- 3305
					end -- 3297
				end -- 3294
				local success = true -- 3309
				for _index_0 = 1, #messages do -- 3310
					local item = messages[_index_0] -- 3310
					if not item.success then -- 3311
						success = false -- 3312
					end -- 3311
				end -- 3310
				local message = nil -- 3313
				if not success then -- 3314
					message = "TypeScript compilation failed" -- 3314
				end -- 3314
				buildSucceeded = success -- 3315
				return { -- 3316
					success = success, -- 3316
					messages = messages, -- 3316
					message = message -- 3316
				} -- 3316
			end -- 3284
		end -- 3284
	end -- 3284
	return { -- 3280
		success = false -- 3280
	} -- 3280
end) -- 3280
HttpServer:post("/download", function(req) -- 3318
	do -- 3319
		local _type_0 = type(req) -- 3319
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3319
		if _tab_0 then -- 3319
			local url -- 3319
			do -- 3319
				local _obj_0 = req.body -- 3319
				local _type_1 = type(_obj_0) -- 3319
				if "table" == _type_1 or "userdata" == _type_1 then -- 3319
					url = _obj_0.url -- 3319
				end -- 3319
			end -- 3319
			local target -- 3319
			do -- 3319
				local _obj_0 = req.body -- 3319
				local _type_1 = type(_obj_0) -- 3319
				if "table" == _type_1 or "userdata" == _type_1 then -- 3319
					target = _obj_0.target -- 3319
				end -- 3319
			end -- 3319
			if url ~= nil and target ~= nil then -- 3319
				local Entry = require("Script.Dev.Entry") -- 3320
				Entry.downloadFile(url, target) -- 3321
				return { -- 3322
					success = true -- 3322
				} -- 3322
			end -- 3319
		end -- 3319
	end -- 3319
	return { -- 3318
		success = false -- 3318
	} -- 3318
end) -- 3318
local isDesktopPlatform -- 3324
isDesktopPlatform = function() -- 3324
	local _val_0 = App.platform -- 3325
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3325
end -- 3324
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3327
local nativeIDEListener = Node() -- 3328
nativeIDEListener:addTo(Director.systemUI) -- 3329
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3330
	nativeIDEState, nativeIDEMessage = state, message -- 3331
end) -- 3330
local _anon_func_21 = function() -- 3334
	local _val_0 = App.platform -- 3334
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3334
end -- 3334
HttpServer:post("/ide", function(req) -- 3333
	if not (_anon_func_21()) then -- 3334
		return { -- 3334
			success = false, -- 3334
			message = "Native IDE is unavailable" -- 3334
		} -- 3334
	end -- 3334
	if not App.webIDEEnabled then -- 3335
		return { -- 3335
			success = false, -- 3335
			message = "Embedded Web IDE is disabled" -- 3335
		} -- 3335
	end -- 3335
	do -- 3336
		local _type_0 = type(req) -- 3336
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3336
		if _tab_0 then -- 3336
			local action -- 3336
			do -- 3336
				local _obj_0 = req.body -- 3336
				local _type_1 = type(_obj_0) -- 3336
				if "table" == _type_1 or "userdata" == _type_1 then -- 3336
					action = _obj_0.action -- 3336
				end -- 3336
			end -- 3336
			if action ~= nil then -- 3336
				if action == "workbench" and req.localAccess then -- 3337
					local Entry = require("Script.Dev.Entry") -- 3338
					return Entry.showWorkbench(req.body.page) -- 3339
				end -- 3337
				if action == "workbenchProject" and req.localAccess then -- 3340
					local Entry = require("Script.Dev.Entry") -- 3341
					return { -- 3342
						success = true, -- 3342
						request = Entry.workbenchProject(req.body.ackId) -- 3342
					} -- 3342
				end -- 3340
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3343
					emit("AppWebView", "/ide/" .. action, true) -- 3344
					return { -- 3345
						success = true -- 3345
					} -- 3345
				end -- 3343
			end -- 3336
		end -- 3336
	end -- 3336
	return { -- 3333
		success = false, -- 3333
		message = "invalid IDE action" -- 3333
	} -- 3333
end) -- 3333
local _anon_func_22 = function() -- 3361
	local _val_0 = App.platform -- 3361
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3361
end -- 3361
local getServerStatus -- 3347
getServerStatus = function() -- 3347
	local Entry = require("Script.Dev.Entry") -- 3348
	local running = Entry.getCurrentEntryStatus() -- 3349
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3350
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3351
	return { -- 3353
		success = true, -- 3353
		platform = App.platform, -- 3354
		locale = App.locale, -- 3355
		version = App.version, -- 3356
		url = "http://localhost:8866", -- 3357
		wsConnectionCount = wsConnectionCount, -- 3358
		webIDEConnected = wsConnectionCount > 0, -- 3359
		nativeIDE = { -- 3361
			supported = _anon_func_22(), -- 3361
			enabled = App.webIDEEnabled, -- 3362
			state = nativeIDEState, -- 3363
			message = nativeIDEMessage -- 3364
		}, -- 3360
		typescriptCompiler = { -- 3366
			webIDEReady = webIDECompilerReady, -- 3366
			webIDEGeneration = webIDEConnectionGeneration, -- 3367
			embeddedSupported = supportsCompilerWebView(), -- 3368
			embeddedRequested = compilerRequested, -- 3369
			embeddedReady = compilerReady, -- 3370
			users = compilerUsers, -- 3371
			queuedJobs = #compilerJobs, -- 3372
			failure = compilerFailure -- 3373
		}, -- 3365
		assetPath = Content.assetPath, -- 3374
		writablePath = Content.writablePath, -- 3375
		appPath = Content.appPath, -- 3376
		waTemplateReady = waTemplateReady, -- 3377
		running = running -- 3378
	} -- 3352
end -- 3347
HttpServer:post("/status", function() -- 3381
	return getServerStatus() -- 3382
end) -- 3381
HttpServer:postSchedule("/doctor/fix", function(req) -- 3384
	do -- 3385
		local _type_0 = type(req) -- 3385
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3385
		if _tab_0 then -- 3385
			local openWebIDE -- 3385
			do -- 3385
				local _obj_0 = req.body -- 3385
				local _type_1 = type(_obj_0) -- 3385
				if "table" == _type_1 or "userdata" == _type_1 then -- 3385
					openWebIDE = _obj_0.openWebIDE -- 3385
				end -- 3385
			end -- 3385
			if openWebIDE ~= nil then -- 3385
				if not openWebIDE then -- 3386
					return { -- 3387
						success = false, -- 3387
						message = "nothing to fix" -- 3387
					} -- 3387
				end -- 3386
				local status = getServerStatus() -- 3388
				if status.webIDEConnected then -- 3389
					return { -- 3390
						success = true, -- 3390
						fixed = false, -- 3390
						message = "Web IDE already connected.", -- 3390
						status = status -- 3390
					} -- 3390
				end -- 3389
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3391
				if waitSeconds > 0 then -- 3392
					local deadline = os.time() + waitSeconds -- 3393
					repeat -- 3394
						sleep(0.2) -- 3395
						status = getServerStatus() -- 3396
						if status.webIDEConnected then -- 3397
							return { -- 3398
								success = true, -- 3398
								fixed = false, -- 3398
								reconnected = true, -- 3398
								message = "Web IDE reconnected.", -- 3398
								status = status -- 3398
							} -- 3398
						end -- 3397
					until os.time() >= deadline -- 3394
				end -- 3392
				if not isDesktopPlatform() then -- 3400
					return { -- 3401
						success = false, -- 3401
						message = "opening Web IDE is only supported on desktop platforms", -- 3401
						status = status -- 3401
					} -- 3401
				end -- 3400
				local url = "http://localhost:8866" -- 3402
				App:openURL(url) -- 3403
				status.openedURL = url -- 3404
				return { -- 3405
					success = true, -- 3405
					fixed = true, -- 3405
					message = "Opened Web IDE in the local browser.", -- 3405
					url = url, -- 3405
					status = status -- 3405
				} -- 3405
			end -- 3385
		end -- 3385
	end -- 3385
	return { -- 3384
		success = false, -- 3384
		message = "invalid call" -- 3384
	} -- 3384
end) -- 3384
local status = { -- 3407
	llm = llm, -- 3407
	localAgent = AgentLocalAgent -- 3407
} -- 3407
_module_0 = status -- 3408
status.transpileTSFile = transpileTSFile -- 3410
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3411
HttpServer:post("/build/plan", function(req) -- 3413
	do -- 3414
		local _type_0 = type(req) -- 3414
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3414
		if _tab_0 then -- 3414
			local path -- 3414
			do -- 3414
				local _obj_0 = req.body -- 3414
				local _type_1 = type(_obj_0) -- 3414
				if "table" == _type_1 or "userdata" == _type_1 then -- 3414
					path = _obj_0.path -- 3414
				end -- 3414
			end -- 3414
			if path ~= nil then -- 3414
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3415
					return invalidArguments -- 3415
				end -- 3415
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3416
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3417
				do -- 3418
					local _exp_0 = req.body.mode -- 3418
					if "editor" == _exp_0 then -- 3419
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3420
							return invalidArguments -- 3420
						end -- 3420
						return { -- 3421
							success = true, -- 3421
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3421
						} -- 3421
					elseif "cli" == _exp_0 then -- 3422
						return { -- 3423
							success = true, -- 3423
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3423
								"!**/API/**", -- 3423
								"!**/build/**", -- 3423
								"!**/dist/**", -- 3423
								"!**/target/**", -- 3423
								"!**/vendor/**" -- 3423
							}) -- 3423
						} -- 3423
					end -- 3418
				end -- 3418
				return { -- 3424
					success = true, -- 3424
					units = BuildPlan.planDirectoryBuild(path, project) -- 3424
				} -- 3424
			end -- 3414
		end -- 3414
	end -- 3414
	return invalidArguments -- 3413
end) -- 3413
HttpServer:postSchedule("/godot/project", function(req) -- 3427
	do -- 3428
		local _type_0 = type(req) -- 3428
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3428
		if _tab_0 then -- 3428
			local path -- 3428
			do -- 3428
				local _obj_0 = req.body -- 3428
				local _type_1 = type(_obj_0) -- 3428
				if "table" == _type_1 or "userdata" == _type_1 then -- 3428
					path = _obj_0.path -- 3428
				end -- 3428
			end -- 3428
			if path ~= nil then -- 3428
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3429
					return invalidArguments -- 3429
				end -- 3429
				local releaseAgent = AgentHost.acquire() -- 3430
				local _ <close> = setmetatable({ }, { -- 3431
					__close = function() -- 3431
						return releaseAgent() -- 3431
					end -- 3431
				}) -- 3431
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3432
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3433
				if not project then -- 3434
					return { -- 3434
						success = true, -- 3434
						found = false -- 3434
					} -- 3434
				end -- 3434
				if not (req.body.build == true) then -- 3435
					return { -- 3435
						success = true, -- 3435
						found = true, -- 3435
						projectRoot = project -- 3435
					} -- 3435
				end -- 3435
				local result -- 3436
				local promise = GodotBuild.buildGodotProject(project) -- 3437
				local onFulfilled -- 3438
				onFulfilled = function(_, value) -- 3438
					result = value -- 3439
				end -- 3438
				local onRejected -- 3440
				onRejected = function(_, err) -- 3440
					result = { -- 3441
						success = false, -- 3441
						message = tostring(err) -- 3441
					} -- 3441
				end -- 3440
				promise["then"](promise, onFulfilled, onRejected) -- 3442
				wait(function() -- 3443
					return result ~= nil -- 3443
				end) -- 3443
				result.found = true -- 3444
				result.projectRoot = project -- 3445
				return result -- 3446
			end -- 3428
		end -- 3428
	end -- 3428
	return invalidArguments -- 3427
end) -- 3427
status.buildAsync = function(path, projectRoot) -- 3448
	if projectRoot == nil then -- 3448
		projectRoot = nil -- 3448
	end -- 3448
	if not Content:exist(path) then -- 3449
		return { -- 3450
			success = false, -- 3450
			file = path, -- 3450
			message = "file not existed" -- 3450
		} -- 3450
	end -- 3449
	do -- 3451
		local _exp_0 = Path:getExt(path) -- 3451
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3451
			if '' == Path:getExt(Path:getName(path)) then -- 3452
				local content = Content:loadAsync(path) -- 3453
				if content then -- 3453
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3454
					if resultCodes then -- 3455
						return { -- 3456
							success = true, -- 3456
							file = path -- 3456
						} -- 3456
					else -- 3458
						return { -- 3458
							success = false, -- 3458
							file = path, -- 3458
							message = err -- 3458
						} -- 3458
					end -- 3455
				end -- 3453
			end -- 3452
		elseif "lua" == _exp_0 then -- 3459
			local content = Content:loadAsync(path) -- 3460
			if content then -- 3460
				do -- 3461
					local isTIC80 = CheckTIC80Code(content) -- 3461
					if isTIC80 then -- 3461
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3462
					end -- 3461
				end -- 3461
				local success, info -- 3463
				do -- 3463
					local _obj_0 = luaCheck(path, content) -- 3463
					success, info = _obj_0.success, _obj_0.info -- 3463
				end -- 3463
				if success then -- 3464
					return { -- 3465
						success = true, -- 3465
						file = path -- 3465
					} -- 3465
				elseif info and #info > 0 then -- 3466
					local messages = { } -- 3467
					for _index_0 = 1, #info do -- 3468
						local _des_0 = info[_index_0] -- 3468
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3468
						local lineText = "" -- 3469
						if line then -- 3470
							local currentLine = 1 -- 3471
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3472
								if currentLine == line then -- 3473
									lineText = text -- 3474
									break -- 3475
								end -- 3473
								currentLine = currentLine + 1 -- 3476
							end -- 3472
						end -- 3470
						if line then -- 3477
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3478
						else -- 3480
							messages[#messages + 1] = message -- 3480
						end -- 3477
					end -- 3468
					return { -- 3481
						success = false, -- 3481
						file = path, -- 3481
						message = table.concat(messages, "\n") -- 3481
					} -- 3481
				else -- 3483
					return { -- 3483
						success = false, -- 3483
						file = path, -- 3483
						message = "lua check failed" -- 3483
					} -- 3483
				end -- 3464
			end -- 3460
		elseif "yarn" == _exp_0 then -- 3484
			local content = Content:loadAsync(path) -- 3485
			if content then -- 3485
				local res, _, err = yarncompile(content, true) -- 3486
				if res then -- 3486
					return { -- 3487
						success = true, -- 3487
						file = path -- 3487
					} -- 3487
				else -- 3489
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3489
					local lineText = "" -- 3490
					if line then -- 3491
						local currentLine = 1 -- 3492
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3493
							if currentLine == line then -- 3494
								lineText = text -- 3495
								break -- 3496
							end -- 3494
							currentLine = currentLine + 1 -- 3497
						end -- 3493
					end -- 3491
					if node ~= "" then -- 3498
						node = "node: " .. tostring(node) .. ", " -- 3499
					else -- 3500
						node = "" -- 3500
					end -- 3498
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3501
					return { -- 3502
						success = false, -- 3502
						file = path, -- 3502
						message = message -- 3502
					} -- 3502
				end -- 3486
			end -- 3485
		end -- 3451
	end -- 3451
	return { -- 3503
		success = false, -- 3503
		file = path, -- 3503
		message = "invalid file to build" -- 3503
	} -- 3503
end -- 3448
HttpServer:postSchedule("/git/commit-files", function(req) -- 3505
	do -- 3506
		local _type_0 = type(req) -- 3506
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3506
		if _tab_0 then -- 3506
			local body = req.body -- 3506
			if body ~= nil then -- 3506
				local repoPath, commit = body.repoPath, body.commit -- 3507
				if gitInvalidRepoPath(repoPath) then -- 3508
					return { -- 3508
						success = false, -- 3508
						message = "invalid repoPath" -- 3508
					} -- 3508
				end -- 3508
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3509
					return { -- 3509
						success = false, -- 3509
						message = "invalid commit" -- 3509
					} -- 3509
				end -- 3509
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3510
				if not res.success then -- 3511
					return res -- 3511
				end -- 3511
				return { -- 3512
					success = true, -- 3512
					status = res.status, -- 3512
					data = res.status and res.status.data -- 3512
				} -- 3512
			end -- 3506
		end -- 3506
	end -- 3506
	return invalidArguments -- 3505
end) -- 3505
Director.systemScheduler:schedule(once(function() -- 3516
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3517
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3518
	local installedWebRoot = package.loaded["dora.installed_web_root"] -- 3519
	do -- 3520
		local webRoot = installedWebRoot and installedWebRoot() -- 3520
		if webRoot then -- 3520
			HttpServer.wwwPath = webRoot -- 3521
			print("Dora Dora is ready!") -- 3522
		elseif Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3523
			local storedAsset -- 3526
			storedAsset = function(file) -- 3526
				if Content:exist(file) then -- 3527
					return Content:load(file) -- 3528
				elseif Content:exist(file .. ".gz") then -- 3529
					return Content:load(file .. ".gz") -- 3530
				else -- 3531
					return "" -- 3531
				end -- 3527
			end -- 3526
			local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3532
			local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3533
			local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3534
			local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3535
			local readyContent = table.concat({ -- 3537
				App.version, -- 3537
				storedAsset(doraWeb), -- 3538
				storedAsset(heavyAssets), -- 3539
				storedAsset(runtimeIndex), -- 3540
				storedAsset(compilerIndex), -- 3541
				storedAsset(manifest) -- 3542
			}, "\n") -- 3536
			local needReload -- 3544
			if Content:exist(doraReady) then -- 3544
				needReload = readyContent ~= Content:load(doraReady) -- 3545
			else -- 3546
				needReload = true -- 3546
			end -- 3544
			if needReload then -- 3547
				Content:remove(Path(Content.appPath, ".www")) -- 3548
				Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3549
				Content:save(doraReady, readyContent) -- 3553
				print("Dora Dora is ready!") -- 3554
			end -- 3547
		end -- 3520
	end -- 3520
	if App.platform == "Emscripten" then -- 3555
		status.url = nil -- 3556
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3557
	end -- 3555
	HttpServer:clearStaticCacheControls() -- 3558
	HttpServer:setStaticCacheControl("no-cache") -- 3559
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3560
	if HttpServer:start(8866) then -- 3564
		local localIP = HttpServer.localIP -- 3565
		if localIP == "" then -- 3566
			localIP = "localhost" -- 3566
		end -- 3566
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3567
		return HttpServer:startWS(8868) -- 3568
	else -- 3570
		status.url = nil -- 3570
		return print("8866 Port not available!") -- 3571
	end -- 3564
end)) -- 3516
nativeExportFormats = function(root, cli) -- 3573
	if App.platform == "Web" then -- 3574
		return nil -- 3574
	end -- 3574
	root = Path(root, "") -- 3575
	local relative = relativeToRoot(root, Content.writablePath) -- 3576
	if relative == "" then -- 3577
		return nil -- 3578
	end -- 3577
	if relative then -- 3579
		for part in relative:gmatch("[^/\\]+") do -- 3581
			if part:sub(1, 1) == "." then -- 3582
				return nil -- 3582
			end -- 3582
		end -- 3581
	elseif not cli then -- 3583
		return nil -- 3584
	end -- 3579
	return { -- 3585
		"windows", -- 3585
		"android" -- 3585
	} -- 3585
end -- 3573
nativeExportInfo = function(projectRoot) -- 3587
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3588
	local formats -- 3589
	if project and project.kind == "dora" then -- 3589
		formats = nativeExportFormats(projectRoot) -- 3589
	end -- 3589
	local legacy -- 3590
	if formats then -- 3590
		local _exp_0 = App.platform -- 3591
		if "Windows" == _exp_0 then -- 3592
			legacy = "windows" -- 3592
		elseif "Android" == _exp_0 then -- 3593
			legacy = "android" -- 3593
		end -- 3591
	end -- 3590
	return { -- 3594
		success = true, -- 3594
		found = true, -- 3594
		projectRoot = projectRoot, -- 3594
		title = Path:getFilename(projectRoot), -- 3594
		nativeExports = formats, -- 3594
		nativeExport = legacy, -- 3594
		androidExportOnDevice = App.platform == "Android" -- 3594
	} -- 3594
end -- 3587
local _anon_func_23 = function(format, formats) -- 3606
	for _index_0 = 1, #formats do -- 3606
		if formats[_index_0] == format then -- 3606
			return true -- 3606
		end -- 3606
	end -- 3606
	return false -- 3606
end -- 3606
local _anon_func_24 = function() -- 3608
	local _val_0 = App.platform -- 3608
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3608
end -- 3608
local registerNativeExportRoutes -- 3597
registerNativeExportRoutes = function() -- 3597
	local nativeExporting = false -- 3598
	local exportTemplateJobs = { } -- 3599
	local exportGame -- 3601
	exportGame = function(req, signing, job) -- 3601
		do -- 3602
			local _type_0 = type(req) -- 3602
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3602
			if _tab_0 then -- 3602
				local path -- 3602
				do -- 3602
					local _obj_0 = req.body -- 3602
					local _type_1 = type(_obj_0) -- 3602
					if "table" == _type_1 or "userdata" == _type_1 then -- 3602
						path = _obj_0.path -- 3602
					end -- 3602
				end -- 3602
				local format -- 3602
				do -- 3602
					local _obj_0 = req.body -- 3602
					local _type_1 = type(_obj_0) -- 3602
					if "table" == _type_1 or "userdata" == _type_1 then -- 3602
						format = _obj_0.format -- 3602
					end -- 3602
				end -- 3602
				if path ~= nil and format ~= nil then -- 3602
					if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3603
						return invalidArguments -- 3603
					end -- 3603
					local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3604
					local web -- 3605
					web = ("html" == format or "http" == format) -- 3605
					if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3606
						return invalidArguments -- 3606
					end -- 3606
					if signing then -- 3607
						if not (format == "android" and _anon_func_24()) then -- 3608
							return invalidArguments -- 3608
						end -- 3608
						local android = req.body.android -- 3609
						if not (type(android) == "table" and type(android.game) == "table") then -- 3610
							return invalidArguments -- 3610
						end -- 3610
						if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3611
							return invalidArguments -- 3611
						end -- 3611
						if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3612
							return invalidArguments -- 3612
						end -- 3612
					elseif format == "android" and App.platform ~= "Android" then -- 3613
						return { -- 3614
							success = false, -- 3614
							message = "Use the local APK signing endpoint" -- 3614
						} -- 3614
					end -- 3607
					local zh = App.locale:match("^zh") -- 3615
					local project = Director:findProjectEntry(path, false) -- 3616
					local entry -- 3617
					if project and project.kind == "dora" then -- 3617
						entry = Path:replaceExt(project.file, "") -- 3617
					end -- 3617
					if not entry then -- 3618
						return { -- 3619
							success = false, -- 3619
							message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3619
						} -- 3619
					end -- 3618
					local template -- 3620
					if job then -- 3621
						template = { -- 3623
							chooseSource = function(target, message) -- 3623
								job.target = target -- 3624
								job.attempt = (job.attempt or 0) + 1 -- 3625
								job.message = message -- 3626
								job.source = nil -- 3627
								job.progress = 0 -- 3628
								local expires = App.runningTime + 180 -- 3629
								wait(function() -- 3630
									return job.source or job.canceled or App.runningTime >= expires -- 3630
								end) -- 3630
								if not (job.source or job.canceled) then -- 3631
									error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3632
								end -- 3631
								return job.source -- 3633
							end, -- 3623
							onProgress = function(status) -- 3634
								job.progress = status.progress -- 3635
								if status.progress >= 1 then -- 3636
									job.target = nil -- 3636
								end -- 3636
							end -- 3634
						} -- 3622
					end -- 3621
					local title = Path:getFilename(path) -- 3638
					local exporter = require("Script.Dev.NativeGameExport") -- 3639
					if format == "android" and not signing then -- 3640
						local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3641
						if ok then -- 3642
							return { -- 3642
								success = true -- 3642
							} -- 3642
						end -- 3642
						return { -- 3643
							success = false, -- 3643
							canceled = job and job.canceled, -- 3643
							message = tostring(result) -- 3643
						} -- 3643
					end -- 3640
					local newId = require("dora.new_game_id") -- 3644
					local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3645
					if not Content:mkdir(destination) then -- 3646
						return { -- 3647
							success = false, -- 3647
							message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3647
						} -- 3647
					end -- 3646
					local ok, result = pcall(function() -- 3648
						if format == "windows" then -- 3649
							local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3650
							return { -- 3651
								success = true, -- 3651
								archive = archive -- 3651
							} -- 3651
						end -- 3649
						local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3652
						return { -- 3653
							success = true, -- 3653
							archive = archive, -- 3653
							signingKey = signingKey -- 3653
						} -- 3653
					end) -- 3648
					if ok then -- 3654
						return result -- 3654
					end -- 3654
					Content:remove(destination) -- 3655
					return { -- 3656
						success = false, -- 3656
						canceled = job and job.canceled, -- 3656
						message = tostring(result) -- 3656
					} -- 3656
				end -- 3602
			end -- 3602
		end -- 3602
		return invalidArguments -- 3657
	end -- 3601
	local releaseExportJob -- 3659
	releaseExportJob = function(job, removeArchive) -- 3659
		exportTemplateJobs[job.id] = nil -- 3660
		if removeArchive and job.result.archive then -- 3661
			Content:remove(Path:getPath(job.result.archive)) -- 3662
		end -- 3661
		job.result = nil -- 3663
	end -- 3659
	local handleNativeExport -- 3665
	handleNativeExport = function(req, signing) -- 3665
		if signing == nil then -- 3665
			signing = false -- 3665
		end -- 3665
		local body = req.body -- 3666
		if not (type(body) == "table") then -- 3667
			return invalidArguments -- 3667
		end -- 3667
		local id = body.templateJob -- 3668
		if id ~= nil then -- 3669
			if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3670
				return invalidArguments -- 3670
			end -- 3670
		end -- 3669
		do -- 3671
			local action = body.templateAction -- 3671
			if action then -- 3671
				local job = exportTemplateJobs[id] -- 3672
				if not (job and job.signing == signing) then -- 3673
					return invalidArguments -- 3673
				end -- 3673
				if action == "status" then -- 3674
					local result = job.result -- 3675
					if result then -- 3675
						if body.retainResult == true then -- 3676
							if not job.read then -- 3678
								job.read = true -- 3679
								job.expires = App.runningTime + 21 * 60 -- 3680
							end -- 3678
						else -- 3682
							releaseExportJob(job, false) -- 3683
						end -- 3676
						return { -- 3684
							success = true, -- 3684
							result = result, -- 3684
							retained = body.retainResult == true -- 3684
						} -- 3684
					end -- 3675
				elseif action == "finish" then -- 3685
					if not (job.result and job.read) then -- 3686
						return invalidArguments -- 3686
					end -- 3686
					releaseExportJob(job, true) -- 3687
					return { -- 3688
						success = true -- 3688
					} -- 3688
				elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3689
					if not (job.target and not job.source and not job.canceled and not job.result) then -- 3690
						return invalidArguments -- 3690
					end -- 3690
					if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3691
						return invalidArguments -- 3691
					end -- 3691
					if action == "cancel" then -- 3692
						job.canceled = true -- 3693
					else -- 3695
						job.source = action -- 3695
						job.message = nil -- 3696
					end -- 3692
				else -- 3698
					return invalidArguments -- 3698
				end -- 3674
				return { -- 3699
					success = true, -- 3699
					target = job.target, -- 3699
					source = job.source, -- 3699
					progress = job.progress, -- 3699
					canceled = job.canceled, -- 3699
					attempt = job.attempt, -- 3699
					message = job.message -- 3699
				} -- 3699
			end -- 3671
		end -- 3671
		do -- 3700
			local existing = exportTemplateJobs[id] -- 3700
			if existing then -- 3700
				if not (existing.signing == signing) then -- 3701
					return invalidArguments -- 3701
				end -- 3701
				return { -- 3702
					success = true, -- 3702
					pending = true -- 3702
				} -- 3702
			end -- 3700
		end -- 3700
		if nativeExporting then -- 3703
			local zh = App.locale:match("^zh") -- 3704
			return { -- 3705
				success = false, -- 3705
				message = zh and "正在导出游戏" or "A game export is in progress" -- 3705
			} -- 3705
		end -- 3703
		nativeExporting = true -- 3706
		if not id then -- 3707
			local _ <close> = setmetatable({ }, { -- 3708
				__close = function() -- 3708
					nativeExporting = false -- 3708
				end -- 3708
			}) -- 3708
			return exportGame(req, signing) -- 3709
		end -- 3707
		local job = { -- 3710
			id = id, -- 3710
			signing = signing -- 3710
		} -- 3710
		exportTemplateJobs[id] = job -- 3711
		Director.systemScheduler:schedule(once(function() -- 3714
			local ok, result = pcall(exportGame, req, signing, job) -- 3715
			req = nil -- 3716
			job.result = ok and result or { -- 3717
				success = false, -- 3717
				message = tostring(result) -- 3717
			} -- 3717
			result = nil -- 3718
			nativeExporting = false -- 3719
			job.expires = App.runningTime + 120 -- 3720
			while exportTemplateJobs[id] == job do -- 3721
				local remaining = job.expires - App.runningTime -- 3722
				if remaining <= 0 then -- 3723
					releaseExportJob(job, true) -- 3724
					break -- 3725
				end -- 3723
				sleep(remaining) -- 3726
			end -- 3721
		end)) -- 3714
		return { -- 3727
			success = true, -- 3727
			pending = true -- 3727
		} -- 3727
	end -- 3665
	HttpServer:postSchedule("/native-game/export", function(req) -- 3729
		return handleNativeExport(req) -- 3729
	end) -- 3729
	return HttpServer:postSchedule("/native-game/sign", function(req) -- 3730
		return handleNativeExport(req, true) -- 3730
	end) -- 3730
end -- 3597
registerNativeExportRoutes() -- 3732
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3734
HttpServer:postSchedule("/community", function(req) -- 3736
	local Catalog = require("Tools.ResourceDownloader.CatalogSync") -- 3737
	local Installer = require("Tools.ResourceDownloader.GitInstaller") -- 3738
	local resolve -- 3739
	resolve = function(promise) -- 3739
		local result -- 3740
		promise["then"](promise, (function(_, value) -- 3741
			result = value -- 3741
		end), (function(_, err) -- 3741
			result = { -- 3741
				success = false, -- 3741
				message = tostring(err) -- 3741
			} -- 3741
		end)) -- 3741
		wait(function() -- 3742
			return result ~= nil -- 3742
		end) -- 3742
		return result -- 3743
	end -- 3739
	local action, id, version -- 3744
	do -- 3744
		local _obj_0 = req.body -- 3744
		action, id, version = _obj_0.action, _obj_0.id, _obj_0.version -- 3744
	end -- 3744
	if action ~= "list" and action ~= "refresh" and action ~= "install" then -- 3745
		return invalidArguments -- 3746
	end -- 3745
	local data = Catalog.loadCachedCatalog() -- 3747
	if action == "refresh" or (action == "list" and not data.success) then -- 3748
		data = resolve(Catalog.syncCatalog({ -- 3749
			force = action == "refresh" -- 3749
		})) -- 3749
	end -- 3748
	if not data.success then -- 3750
		return data -- 3750
	end -- 3750
	local items = { } -- 3751
	local _list_0 = data.snapshot.catalog.resources -- 3752
	for _index_0 = 1, #_list_0 do -- 3752
		local resource = _list_0[_index_0] -- 3752
		if resource.status == "blocked" then -- 3753
			goto _continue_0 -- 3753
		end -- 3753
		if action == "install" then -- 3754
			if not (resource.id == id) then -- 3755
				goto _continue_0 -- 3755
			end -- 3755
			if resource.status == "unavailable" then -- 3756
				return invalidArguments -- 3756
			end -- 3756
			local _list_1 = resource.versions -- 3757
			for _index_1 = 1, #_list_1 do -- 3757
				local release = _list_1[_index_1] -- 3757
				if release.name == version then -- 3758
					return resolve(Installer.installResource(resource, release, { -- 3760
						onProgress = function(_, status) -- 3760
							return emit("AppWS", "Send", json.encode({ -- 3761
								name = "CommunityProgress", -- 3761
								id = id, -- 3761
								progress = status.progress, -- 3761
								message = status.message -- 3761
							})) -- 3761
						end -- 3760
					})) -- 3759
				end -- 3758
			end -- 3757
			return invalidArguments -- 3762
		end -- 3754
		local path = Installer.getResourceInstallPath(resource.id) -- 3763
		if Installer.isResourceInstalled(resource.id) then -- 3764
			resource.installedPath = path -- 3764
		end -- 3764
		if resource.bannerPath then -- 3765
			local name = "community-" .. tostring(resource.id) .. ".jpg" -- 3766
			local target = Path(HttpServer.wwwPath, name) -- 3767
			if (action ~= "refresh" and Content:exist(target)) or Content:copyAsync(resource.bannerPath, target) then -- 3768
				resource.banner = "/" .. tostring(name) .. "?v=" .. tostring(data.snapshot.commit) -- 3769
			end -- 3768
		end -- 3765
		resource.bannerPath, resource.projectPath = nil, nil -- 3770
		items[#items + 1] = resource -- 3771
		::_continue_0:: -- 3753
	end -- 3752
	if action == "install" then -- 3772
		return invalidArguments -- 3773
	end -- 3772
	return { -- 3774
		success = true, -- 3774
		items = items, -- 3774
		message = data.message -- 3774
	} -- 3774
end) -- 3736
local _anon_func_25 = function(Entry, req) -- 3779
	if req.body.reveal == true then -- 3779
		return Entry.getAuthCode() -- 3779
	else -- 3779
		return nil -- 3779
	end -- 3779
end -- 3779
HttpServer:post("/browser-access", function(req) -- 3776
	if not req.localAccess then -- 3777
		return { -- 3777
			success = false -- 3777
		} -- 3777
	end -- 3777
	local Entry = require("Script.Dev.Entry") -- 3778
	return { -- 3779
		success = true, -- 3779
		url = status.url, -- 3779
		code = _anon_func_25(Entry, req) -- 3779
	} -- 3779
end) -- 3776
return _module_0 -- 1
