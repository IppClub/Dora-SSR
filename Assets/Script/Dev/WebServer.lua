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
						if not Content:exist(path) then -- 1945
							return "not_found" -- 1945
						end -- 1945
						if isIDEWebViewProfilePath(path, true) then -- 1946
							return "protected_directory" -- 1946
						end -- 1946
						return nil -- 1947
					end -- 1941
					local blocked, deletable = { }, { } -- 1948
					for _index_0 = 1, #sources do -- 1949
						local path = sources[_index_0] -- 1949
						local reason = validateDeleteAsset(path) -- 1950
						if reason then -- 1951
							blocked[#blocked + 1] = { -- 1952
								path = path, -- 1952
								reason = reason -- 1952
							} -- 1952
						else -- 1954
							deletable[#deletable + 1] = path -- 1954
						end -- 1951
					end -- 1949
					if preview or #blocked > 0 then -- 1955
						return { -- 1955
							success = preview, -- 1955
							blocked = blocked, -- 1955
							deletable = deletable -- 1955
						} -- 1955
					end -- 1955
				end -- 1940
				local target = req.body.target -- 1956
				local destinations = { } -- 1957
				if operation ~= "delete" then -- 1958
					if not (type(target) == "string") then -- 1959
						return { -- 1959
							success = false, -- 1959
							message = "invalid target" -- 1959
						} -- 1959
					end -- 1959
					local targetRelative = relativeToRoot(target, Content.writablePath) -- 1960
					if targetRelative == nil then -- 1961
						return { -- 1961
							success = false, -- 1961
							message = "invalid target" -- 1961
						} -- 1961
					end -- 1961
					if not (Content:exist(target) and Content:isdir(target)) then -- 1962
						return { -- 1962
							success = false, -- 1962
							message = "invalid target" -- 1962
						} -- 1962
					end -- 1962
					for _index_0 = 1, #sources do -- 1963
						local source = sources[_index_0] -- 1963
						if Content:isdir(source) and relativeToRoot(target, source) ~= nil then -- 1964
							return { -- 1965
								success = false, -- 1965
								message = "target inside source" -- 1965
							} -- 1965
						end -- 1964
						local destination = Path(target, Path:getFilename(source)) -- 1966
						if Content:exist(destination) then -- 1967
							return { -- 1967
								success = false, -- 1967
								message = "target existed" -- 1967
							} -- 1967
						end -- 1967
						if destinations[destination] then -- 1968
							return { -- 1968
								success = false, -- 1968
								message = "duplicate target" -- 1968
							} -- 1968
						end -- 1968
						destinations[destination] = true -- 1969
					end -- 1963
				end -- 1958
				local changes = { } -- 1970
				local affectedSet = { } -- 1971
				local affectedDirectories = { } -- 1972
				local addAffected -- 1973
				addAffected = function(dir) -- 1973
					if affectedSet[dir] then -- 1974
						return -- 1974
					end -- 1974
					affectedSet[dir] = true -- 1975
					affectedDirectories[#affectedDirectories + 1] = dir -- 1976
				end -- 1973
				if operation ~= "delete" then -- 1977
					addAffected(target) -- 1977
				end -- 1977
				for index, source in ipairs(sources) do -- 1978
					addAffected(Path:getPath(source)) -- 1979
					if operation == "delete" then -- 1980
						if not deleteAsset(source) then -- 1981
							local remaining -- 1982
							do -- 1982
								local _accum_0 = { } -- 1982
								local _len_0 = 1 -- 1982
								for i = index + 1, #sources do -- 1982
									_accum_0[_len_0] = sources[i] -- 1982
									_len_0 = _len_0 + 1 -- 1982
								end -- 1982
								remaining = _accum_0 -- 1982
							end -- 1982
							return { -- 1983
								success = false, -- 1983
								failedPath = source, -- 1983
								remaining = remaining, -- 1983
								changes = changes, -- 1983
								affectedDirectories = affectedDirectories -- 1983
							} -- 1983
						end -- 1981
						changes[#changes + 1] = { -- 1984
							old = source -- 1984
						} -- 1984
					else -- 1986
						local destination = Path(target, Path:getFilename(source)) -- 1986
						local ok -- 1987
						if operation == "copy" then -- 1987
							ok = Content:copyAsync(source, destination) -- 1988
						else -- 1990
							ok = moveAsset(source, destination) -- 1990
						end -- 1987
						if not ok then -- 1991
							return { -- 1991
								success = false, -- 1991
								message = operation .. " failed", -- 1991
								changes = changes, -- 1991
								affectedDirectories = affectedDirectories -- 1991
							} -- 1991
						end -- 1991
						changes[#changes + 1] = { -- 1992
							old = source, -- 1992
							new = destination -- 1992
						} -- 1992
					end -- 1980
				end -- 1978
				return { -- 1993
					success = true, -- 1993
					changes = changes, -- 1993
					affectedDirectories = affectedDirectories -- 1993
				} -- 1993
			end -- 1933
		end -- 1933
	end -- 1933
	return { -- 1932
		success = false, -- 1932
		message = "invalid request" -- 1932
	} -- 1932
end) -- 1932
local projectFallbackPaths -- 1995
projectFallbackPaths = function(projectRoot, projFile) -- 1995
	local paths, seen = { }, { } -- 1996
	local add -- 1997
	add = function(dir) -- 1997
		if dir and dir ~= "" and not seen[dir] and Content:isdir(dir) then -- 1998
			seen[dir] = true -- 1999
			paths[#paths + 1] = dir -- 2000
		end -- 1998
	end -- 1997
	local addRoot -- 2001
	addRoot = function(root) -- 2001
		local roots = GetProjectSearchPaths(root) -- 2002
		for index = #roots, 1, -1 do -- 2003
			add(roots[index]) -- 2004
		end -- 2003
	end -- 2001
	addRoot(projectRoot) -- 2005
	if projFile and projFile ~= "" then -- 2006
		local projDir = getProjectDirFromFile(projFile) -- 2007
		if projDir then -- 2007
			addRoot(projDir) -- 2008
		else -- 2010
			add(Path:getPath(projFile)) -- 2010
		end -- 2007
	end -- 2006
	return paths -- 2011
end -- 1995
local withProjectSearchPaths -- 2013
withProjectSearchPaths = function(projectRoot, projFile, fn) -- 2013
	local fallbackPaths = projectFallbackPaths(projectRoot, projFile) -- 2014
	if not (#fallbackPaths > 0) then -- 2015
		return fn() -- 2015
	end -- 2015
	local searchPaths = Content.searchPaths -- 2016
	for _index_0 = 1, #fallbackPaths do -- 2017
		local dir = fallbackPaths[_index_0] -- 2017
		Content:addSearchPath(dir) -- 2017
	end -- 2017
	local _ <close> = setmetatable({ }, { -- 2018
		__close = function() -- 2018
			Content.searchPaths = searchPaths -- 2018
		end -- 2018
	}) -- 2018
	return fn() -- 2019
end -- 2013
HttpServer:post("/exist", function(req) -- 2020
	do -- 2021
		local _type_0 = type(req) -- 2021
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2021
		if _tab_0 then -- 2021
			local file -- 2021
			do -- 2021
				local _obj_0 = req.body -- 2021
				local _type_1 = type(_obj_0) -- 2021
				if "table" == _type_1 or "userdata" == _type_1 then -- 2021
					file = _obj_0.file -- 2021
				end -- 2021
			end -- 2021
			if file ~= nil then -- 2021
				return withProjectSearchPaths(req.body.projectRoot, req.body.projFile, function() -- 2022
					return { -- 2023
						success = Content:exist(file) -- 2023
					} -- 2023
				end) -- 2022
			end -- 2021
		end -- 2021
	end -- 2021
	return { -- 2020
		success = false -- 2020
	} -- 2020
end) -- 2020
HttpServer:postSchedule("/read", function(req) -- 2024
	do -- 2025
		local _type_0 = type(req) -- 2025
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2025
		if _tab_0 then -- 2025
			local path -- 2025
			do -- 2025
				local _obj_0 = req.body -- 2025
				local _type_1 = type(_obj_0) -- 2025
				if "table" == _type_1 or "userdata" == _type_1 then -- 2025
					path = _obj_0.path -- 2025
				end -- 2025
			end -- 2025
			if path ~= nil then -- 2025
				local readFile -- 2026
				readFile = function() -- 2026
					if Content:exist(path) and not Content:isdir(path) then -- 2027
						local content = Content:loadAsync(path) -- 2028
						if content then -- 2028
							return { -- 2029
								content = content, -- 2029
								success = true, -- 2029
								fullPath = Content:getFullPath(path) -- 2029
							} -- 2029
						end -- 2028
					end -- 2027
					return nil -- 2026
				end -- 2026
				local result = withProjectSearchPaths(req.body.projectRoot, req.body.projFile, readFile) -- 2030
				if result then -- 2030
					return result -- 2030
				end -- 2030
			end -- 2025
		end -- 2025
	end -- 2025
	return { -- 2024
		success = false -- 2024
	} -- 2024
end) -- 2024
local agentDocLanguage -- 2032
agentDocLanguage = function(language) -- 2032
	if language == "zh-Hans" then -- 2033
		return "zh" -- 2033
	else -- 2033
		return "en" -- 2033
	end -- 2033
end -- 2032
HttpServer:postSchedule("/doc/search", function(req) -- 2035
	local body = req.body or { } -- 2036
	local language = body.docLanguage -- 2037
	if not (("en" == language or "zh-Hans" == language)) then -- 2038
		return { -- 2038
			success = false, -- 2038
			message = "unsupported doc language" -- 2038
		} -- 2038
	end -- 2038
	local docType = body.docType -- 2039
	if not (("dora-tutorial" == docType or "dora-api" == docType or "love-api" == docType or "tic80-api" == docType)) then -- 2040
		return { -- 2040
			success = false, -- 2040
			message = "unsupported doc type" -- 2040
		} -- 2040
	end -- 2040
	local codeLanguage = body.programmingLanguage -- 2041
	if not (("ts" == codeLanguage or "tsx" == codeLanguage or "lua" == codeLanguage or "yue" == codeLanguage or "tl" == codeLanguage or "wa" == codeLanguage)) then -- 2042
		return { -- 2042
			success = false, -- 2042
			message = "unsupported programming language" -- 2042
		} -- 2042
	end -- 2042
	if not body.pattern then -- 2043
		return { -- 2043
			success = false, -- 2043
			message = "missing pattern" -- 2043
		} -- 2043
	end -- 2043
	local result = nil -- 2044
	AgentTools.searchDoraDocHttp({ -- 2046
		pattern = body.pattern, -- 2046
		docLanguage = agentDocLanguage(language), -- 2047
		docType = docType, -- 2048
		programmingLanguage = codeLanguage, -- 2049
		limit = body.limit, -- 2050
		useRegex = body.useRegex, -- 2051
		caseSensitive = body.caseSensitive, -- 2052
		includeContent = body.includeContent, -- 2053
		contentWindow = body.contentWindow -- 2054
	}, function(res) -- 2055
		result = res -- 2056
	end) -- 2045
	wait(function() -- 2057
		return result ~= nil -- 2057
	end) -- 2057
	if result and result.success then -- 2058
		result.docLanguage = language -- 2059
	end -- 2058
	if result then -- 2060
		return result -- 2061
	else -- 2063
		return { -- 2063
			success = false, -- 2063
			message = "doc search failed" -- 2063
		} -- 2063
	end -- 2060
	return { -- 2035
		success = false, -- 2035
		message = "invalid call" -- 2035
	} -- 2035
end) -- 2035
HttpServer:postSchedule("/doc/read", function(req) -- 2065
	local body = req.body or { } -- 2066
	local language = body.docLanguage -- 2067
	if not (("en" == language or "zh-Hans" == language)) then -- 2068
		return { -- 2068
			success = false, -- 2068
			message = "unsupported doc language" -- 2068
		} -- 2068
	end -- 2068
	if not body.file then -- 2069
		return { -- 2069
			success = false, -- 2069
			message = "missing file" -- 2069
		} -- 2069
	end -- 2069
	local result = AgentTools.readDoraDoc({ -- 2071
		docLanguage = agentDocLanguage(language), -- 2071
		file = body.file, -- 2072
		startLine = body.startLine, -- 2073
		endLine = body.endLine -- 2074
	}) -- 2070
	if result and result.success then -- 2075
		result.docLanguage = language -- 2076
	end -- 2075
	return result -- 2077
end) -- 2065
local readSyncFile -- 2079
readSyncFile = function(req) -- 2079
	do -- 2080
		local _type_0 = type(req) -- 2080
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2080
		if _tab_0 then -- 2080
			local params = req.params -- 2080
			if params ~= nil then -- 2080
				local path = params.path -- 2081
				if not (type(path) == "string" and path ~= "") then -- 2082
					return { -- 2082
						success = false, -- 2082
						message = "invalid path" -- 2082
					} -- 2082
				end -- 2082
				local exts -- 2083
				if params.exts then -- 2083
					local _accum_0 = { } -- 2084
					local _len_0 = 1 -- 2084
					for ext in params.exts:gmatch("[^|]*") do -- 2084
						_accum_0[_len_0] = ext -- 2084
						_len_0 = _len_0 + 1 -- 2084
					end -- 2084
					exts = _accum_0 -- 2084
				else -- 2085
					exts = { -- 2085
						"" -- 2085
					} -- 2085
				end -- 2083
				local readFileAt -- 2086
				readFileAt = function(targetPath) -- 2086
					if Content:exist(targetPath) then -- 2087
						local content = Content:load(targetPath) -- 2088
						if content then -- 2088
							return { -- 2089
								content = content, -- 2089
								success = true, -- 2089
								fullPath = Content:getFullPath(targetPath) -- 2089
							} -- 2089
						end -- 2088
					end -- 2087
					return nil -- 2086
				end -- 2086
				local readFile -- 2090
				readFile = function(fallbackPaths) -- 2090
					for _index_0 = 1, #exts do -- 2091
						local ext = exts[_index_0] -- 2091
						local targetPath = path .. ext -- 2092
						if not Content:isAbsolutePath(targetPath) then -- 2093
							for _index_1 = 1, #fallbackPaths do -- 2094
								local fallback = fallbackPaths[_index_1] -- 2094
								local fallbackResult = readFileAt(Path(fallback, targetPath)) -- 2095
								if fallbackResult then -- 2095
									return fallbackResult -- 2096
								end -- 2095
							end -- 2094
						end -- 2093
						local fileResult = readFileAt(targetPath) -- 2097
						if fileResult then -- 2097
							return fileResult -- 2098
						end -- 2097
					end -- 2091
					return nil -- 2090
				end -- 2090
				local readResult = readFile(projectFallbackPaths(params.projectRoot, params.projFile)) -- 2099
				if readResult then -- 2099
					return readResult -- 2100
				end -- 2099
			end -- 2080
		end -- 2080
	end -- 2080
	return { -- 2079
		success = false -- 2079
	} -- 2079
end -- 2079
HttpServer:get("/read-sync", readSyncFile) -- 2102
HttpServer:post("/read-sync", function(req) -- 2103
	return readSyncFile({ -- 2103
		params = req.body -- 2103
	}) -- 2103
end) -- 2103
local addGeneratedSourceHeader -- 2105
addGeneratedSourceHeader = function(codes, language, file, preserveTIC80) -- 2105
	if preserveTIC80 == nil then -- 2105
		preserveTIC80 = false -- 2105
	end -- 2105
	local header = "-- [" .. tostring(language) .. "]: " .. tostring(file) -- 2106
	if preserveTIC80 then -- 2107
		if codes:match("^%-%-[ \t]*tic80[ \t]*[\r\n]") then -- 2108
			return (codes:gsub("^([^\r\n]*\r?\n)", "%1" .. tostring(header) .. "\n", 1)) -- 2109
		end -- 2108
		return "-- tic80\n" .. tostring(header) .. "\n" .. tostring(codes) -- 2110
	end -- 2107
	return tostring(header) .. "\n" .. tostring(codes) -- 2111
end -- 2105
local compileFileAsync -- 2113
compileFileAsync = function(inputFile, sourceCodes, projectRoot) -- 2113
	if projectRoot == nil then -- 2113
		projectRoot = nil -- 2113
	end -- 2113
	local file = inputFile -- 2114
	local searchPath -- 2115
	if projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2115
		file = relativeToRoot(inputFile, projectRoot) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2116
		searchPath = Path(projectRoot, "Script", "?.lua") .. ";" .. Path(projectRoot, "?.lua") -- 2119
	elseif not Content:isAbsolutePath(inputFile) then -- 2120
		searchPath = "" -- 2121
	else -- 2122
		local dir = getProjectDirFromFile(inputFile) -- 2122
		if dir then -- 2122
			file = relativeToRoot(inputFile, dir) or relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2123
			searchPath = Path(dir, "Script", "?.lua") .. ";" .. Path(dir, "?.lua") -- 2127
		else -- 2129
			file = relativeToRoot(inputFile, Content.writablePath) or relativeToRoot(inputFile, Content.assetPath) or inputFile -- 2129
			searchPath = "" -- 2132
		end -- 2122
	end -- 2115
	local outputFile = Path:replaceExt(inputFile, "lua") -- 2133
	local yueext = yue.options.extension -- 2134
	local resultCodes = nil -- 2135
	local resultError = nil -- 2136
	do -- 2137
		local _exp_0 = Path:getExt(inputFile) -- 2137
		if yueext == _exp_0 then -- 2137
			local isTIC80, tic80APIs = CheckTIC80Code(sourceCodes) -- 2138
			yue.compile(inputFile, outputFile, searchPath, function(codes, err, globals) -- 2139
				if not codes then -- 2140
					resultError = err -- 2141
					return -- 2142
				end -- 2140
				local extraGlobal -- 2143
				if isTIC80 then -- 2143
					extraGlobal = tic80APIs -- 2143
				else -- 2143
					extraGlobal = nil -- 2143
				end -- 2143
				local success, message = LintYueGlobals(codes, globals, true, extraGlobal) -- 2144
				if not success then -- 2145
					local diagnostics -- 2146
					do -- 2146
						local _accum_0 = { } -- 2146
						local _len_0 = 1 -- 2146
						for _index_0 = 1, #message do -- 2146
							local _des_0 = message[_index_0] -- 2146
							local name, row, column = _des_0[1], _des_0[2], _des_0[3] -- 2146
							_accum_0[_len_0] = tostring(file) .. ":" .. tostring(row) .. ":" .. tostring(column) .. ": unknown global '" .. tostring(name) .. "'" -- 2147
							_len_0 = _len_0 + 1 -- 2147
						end -- 2146
						diagnostics = _accum_0 -- 2146
					end -- 2146
					resultError = table.concat(diagnostics, "\n") -- 2148
					return -- 2149
				end -- 2145
				if codes == "" then -- 2150
					resultCodes = "" -- 2151
					return nil -- 2152
				end -- 2150
				resultCodes = addGeneratedSourceHeader(codes, "yue", file, isTIC80) -- 2153
				return resultCodes -- 2154
			end, function(success) -- 2139
				if not success then -- 2155
					if resultCodes == nil then -- 2156
						resultCodes = false -- 2157
					elseif resultCodes ~= "" then -- 2158
						resultCodes = false -- 2159
						resultError = "failed to save " .. tostring(outputFile) -- 2160
					end -- 2156
				end -- 2155
			end) -- 2139
		elseif "tl" == _exp_0 then -- 2161
			local isTIC80 = CheckTIC80Code(sourceCodes) -- 2162
			if isTIC80 then -- 2163
				sourceCodes = sourceCodes:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 2164
			end -- 2163
			local codes, err = teal.toluaAsync(sourceCodes, file, searchPath) -- 2165
			if codes then -- 2166
				if isTIC80 then -- 2167
					codes = codes:gsub("^require%(\"tic80\"%)", "-- tic80") -- 2168
				end -- 2167
				resultCodes = addGeneratedSourceHeader(codes, "tl", file, isTIC80) -- 2169
				if not Content:saveAsync(outputFile, resultCodes) then -- 2170
					resultCodes = false -- 2171
					resultError = "failed to save " .. tostring(outputFile) -- 2172
				end -- 2170
			else -- 2174
				resultCodes = false -- 2174
				resultError = err -- 2175
			end -- 2166
		elseif "xml" == _exp_0 then -- 2176
			local codes, err = xml.tolua(sourceCodes) -- 2177
			if codes then -- 2178
				resultCodes = "-- [xml]: " .. tostring(file) .. "\n" .. tostring(codes) -- 2179
				if not Content:saveAsync(outputFile, resultCodes) then -- 2180
					resultCodes = false -- 2181
					resultError = "failed to save " .. tostring(outputFile) -- 2182
				end -- 2180
			else -- 2184
				resultCodes = false -- 2184
				resultError = err -- 2185
			end -- 2178
		end -- 2137
	end -- 2137
	wait(function() -- 2186
		return resultCodes ~= nil -- 2186
	end) -- 2186
	if resultCodes then -- 2187
		return resultCodes -- 2188
	else -- 2190
		return nil, resultError -- 2190
	end -- 2187
	return nil -- 2113
end -- 2113
HttpServer:postSchedule("/write", function(req) -- 2192
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2193
	local buildSucceeded = false -- 2194
	local _ <close> = setmetatable({ }, { -- 2195
		__close = function() -- 2195
			return finishUpdate(buildSucceeded) -- 2195
		end -- 2195
	}) -- 2195
	do -- 2196
		local _type_0 = type(req) -- 2196
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2196
		if _tab_0 then -- 2196
			local path -- 2196
			do -- 2196
				local _obj_0 = req.body -- 2196
				local _type_1 = type(_obj_0) -- 2196
				if "table" == _type_1 or "userdata" == _type_1 then -- 2196
					path = _obj_0.path -- 2196
				end -- 2196
			end -- 2196
			local content -- 2196
			do -- 2196
				local _obj_0 = req.body -- 2196
				local _type_1 = type(_obj_0) -- 2196
				if "table" == _type_1 or "userdata" == _type_1 then -- 2196
					content = _obj_0.content -- 2196
				end -- 2196
			end -- 2196
			if path ~= nil and content ~= nil then -- 2196
				if Content:saveAsync(path, content) then -- 2197
					do -- 2198
						local _exp_0 = Path:getExt(path) -- 2198
						if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2198
							if '' == Path:getExt(Path:getName(path)) then -- 2199
								local resultCodes = compileFileAsync(path, content) -- 2200
								buildSucceeded = resultCodes ~= nil -- 2201
								return { -- 2202
									success = true, -- 2202
									resultCodes = resultCodes -- 2202
								} -- 2202
							end -- 2199
						end -- 2198
					end -- 2198
					buildSucceeded = true -- 2203
					return { -- 2204
						success = true -- 2204
					} -- 2204
				end -- 2197
			end -- 2196
		end -- 2196
	end -- 2196
	return { -- 2192
		success = false -- 2192
	} -- 2192
end) -- 2192
local getWaProjectDirFromFile = nil -- 2206
HttpServer:postSchedule("/build", function(req) -- 2208
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 2209
	local buildSucceeded = false -- 2210
	local _ <close> = setmetatable({ }, { -- 2211
		__close = function() -- 2211
			return finishUpdate(buildSucceeded) -- 2211
		end -- 2211
	}) -- 2211
	do -- 2212
		local _type_0 = type(req) -- 2212
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2212
		if _tab_0 then -- 2212
			local path -- 2212
			do -- 2212
				local _obj_0 = req.body -- 2212
				local _type_1 = type(_obj_0) -- 2212
				if "table" == _type_1 or "userdata" == _type_1 then -- 2212
					path = _obj_0.path -- 2212
				end -- 2212
			end -- 2212
			if path ~= nil then -- 2212
				local projectRoot = req.body.projectRoot -- 2213
				if Content:isdir(path) then -- 2214
					local projDir = getWaProjectDirFromFile(path) -- 2215
					if projDir then -- 2215
						local message = Wasm:buildWaAsync(projDir) -- 2216
						if message == "" then -- 2217
							return { -- 2218
								success = true -- 2218
							} -- 2218
						else -- 2220
							return { -- 2220
								success = false, -- 2220
								message = message -- 2220
							} -- 2220
						end -- 2217
					end -- 2215
				end -- 2214
				local _exp_0 = Path:getExt(path) -- 2221
				if "gd" == _exp_0 or "tscn" == _exp_0 or "tres" == _exp_0 or "gdshader" == _exp_0 or "gdshaderinc" == _exp_0 then -- 2222
					local content = Content:loadAsync(path) -- 2223
					if content then -- 2223
						local result = godotCheckAsync(path, content, false) -- 2224
						buildSucceeded = result.success and not result.skipped -- 2225
						return { -- 2226
							success = buildSucceeded, -- 2226
							resultCodes = "", -- 2226
							info = result.info -- 2226
						} -- 2226
					end -- 2223
				elseif "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 2227
					if '' == Path:getExt(Path:getName(path)) then -- 2228
						local content = Content:loadAsync(path) -- 2229
						if content then -- 2229
							local resultCodes, compileError = compileFileAsync(path, content, projectRoot) -- 2230
							if resultCodes then -- 2231
								buildSucceeded = true -- 2232
								return { -- 2233
									success = true, -- 2233
									resultCodes = resultCodes -- 2233
								} -- 2233
							end -- 2231
							return { -- 2234
								success = false, -- 2234
								message = compileError or "Compilation failed" -- 2234
							} -- 2234
						end -- 2229
					end -- 2228
				elseif "wa" == _exp_0 then -- 2235
					local projDir = getWaProjectDirFromFile(path) -- 2236
					if projDir then -- 2236
						local message = Wasm:buildWaAsync(projDir) -- 2237
						if message == "" then -- 2238
							return { -- 2239
								success = true -- 2239
							} -- 2239
						else -- 2241
							return { -- 2241
								success = false, -- 2241
								message = message -- 2241
							} -- 2241
						end -- 2238
					else -- 2243
						return { -- 2243
							success = false, -- 2243
							message = 'Wa file needs a project' -- 2243
						} -- 2243
					end -- 2236
				end -- 2221
			end -- 2212
		end -- 2212
	end -- 2212
	return { -- 2208
		success = false -- 2208
	} -- 2208
end) -- 2208
local extentionLevels = { -- 2246
	vs = 2, -- 2246
	bl = 2, -- 2247
	ts = 1, -- 2248
	tsx = 1, -- 2249
	tl = 1, -- 2250
	yue = 1, -- 2251
	xml = 1, -- 2252
	lua = 0 -- 2253
} -- 2245
local visitAssets -- 2255
visitAssets = function(path, workspace, builtin, recursive) -- 2255
	if recursive == nil then -- 2255
		recursive = true -- 2255
	end -- 2255
	local children = nil -- 2256
	local dirs = Content:getDirs(path) -- 2257
	for _index_0 = 1, #dirs do -- 2258
		local dir = dirs[_index_0] -- 2258
		local dirPath = Path(path, dir) -- 2259
		if workspace then -- 2260
			if (".upload" == dir or ".download" == dir or ".www" == dir or ".build" == dir or ".git" == dir or ".cache" == dir or ".godot" == dir or ".native-export" == dir or "node_modules" == dir) then -- 2261
				goto _continue_0 -- 2262
			end -- 2261
			if isIDEWebViewProfilePath(dirPath) then -- 2263
				goto _continue_0 -- 2263
			end -- 2263
		elseif dir == ".git" or dir == ".godot" then -- 2264
			goto _continue_0 -- 2265
		end -- 2260
		if not children then -- 2266
			children = { } -- 2266
		end -- 2266
		if recursive then -- 2267
			children[#children + 1] = visitAssets(dirPath, workspace, builtin) -- 2268
		else -- 2270
			children[#children + 1] = { -- 2271
				key = dirPath, -- 2271
				dir = true, -- 2272
				title = dir, -- 2273
				builtin = builtin, -- 2274
				isLeaf = false -- 2275
			} -- 2270
		end -- 2267
		::_continue_0:: -- 2259
	end -- 2258
	local files = Content:getFiles(path) -- 2277
	local names = { } -- 2278
	for _index_0 = 1, #files do -- 2279
		local file = files[_index_0] -- 2279
		if (".DS_Store" == file) then -- 2280
			goto _continue_1 -- 2281
		end -- 2280
		local ext = Path:getExt(file) -- 2282
		if not extentionLevels[ext] then -- 2283
			names[file] = "" -- 2284
			goto _continue_1 -- 2285
		end -- 2283
		local name = Path:getName(file) -- 2286
		ext = names[name] -- 2287
		if ext then -- 2287
			local lv1 -- 2288
			do -- 2288
				local _exp_0 = extentionLevels[ext] -- 2288
				if _exp_0 ~= nil then -- 2288
					lv1 = _exp_0 -- 2288
				else -- 2288
					lv1 = -1 -- 2288
				end -- 2288
			end -- 2288
			ext = Path:getExt(file) -- 2289
			local lv2 -- 2290
			do -- 2290
				local _exp_0 = extentionLevels[ext] -- 2290
				if _exp_0 ~= nil then -- 2290
					lv2 = _exp_0 -- 2290
				else -- 2290
					lv2 = -1 -- 2290
				end -- 2290
			end -- 2290
			if lv2 > lv1 then -- 2291
				names[name] = ext -- 2292
			elseif lv2 == lv1 then -- 2293
				names[name .. '.' .. ext] = "" -- 2294
			end -- 2291
		else -- 2296
			ext = Path:getExt(file) -- 2296
			if not extentionLevels[ext] then -- 2297
				names[file] = "" -- 2298
			else -- 2300
				names[name] = ext -- 2300
			end -- 2297
		end -- 2287
		::_continue_1:: -- 2280
	end -- 2279
	do -- 2301
		local _accum_0 = { } -- 2301
		local _len_0 = 1 -- 2301
		for name, ext in pairs(names) do -- 2301
			_accum_0[_len_0] = ext == '' and name or name .. '.' .. ext -- 2301
			_len_0 = _len_0 + 1 -- 2301
		end -- 2301
		files = _accum_0 -- 2301
	end -- 2301
	for _index_0 = 1, #files do -- 2302
		local file = files[_index_0] -- 2302
		if not children then -- 2303
			children = { } -- 2303
		end -- 2303
		children[#children + 1] = { -- 2305
			key = Path(path, file), -- 2305
			dir = false, -- 2306
			title = file, -- 2307
			builtin = builtin -- 2308
		} -- 2304
	end -- 2302
	if children then -- 2310
		table.sort(children, function(a, b) -- 2311
			if a.dir == b.dir then -- 2312
				return a.title < b.title -- 2313
			else -- 2315
				return a.dir -- 2315
			end -- 2312
		end) -- 2311
	end -- 2310
	return { -- 2317
		key = path, -- 2317
		dir = true, -- 2318
		title = Path:getFilename(path), -- 2319
		builtin = builtin, -- 2320
		isLeaf = not children, -- 2321
		children = children -- 2322
	} -- 2316
end -- 2255
HttpServer:post("/assets/children", function(req) -- 2325
	do -- 2326
		local _type_0 = type(req) -- 2326
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2326
		if _tab_0 then -- 2326
			local path -- 2326
			do -- 2326
				local _obj_0 = req.body -- 2326
				local _type_1 = type(_obj_0) -- 2326
				if "table" == _type_1 or "userdata" == _type_1 then -- 2326
					path = _obj_0.path -- 2326
				end -- 2326
			end -- 2326
			if path ~= nil then -- 2326
				local workspace, builtin = relativeToRoot(path, Content.writablePath) ~= nil, relativeToRoot(path, Content.assetPath) ~= nil -- 2327
				if not ((workspace or builtin) and Content:exist(path) and Content:isdir(path)) then -- 2328
					return { -- 2328
						success = false -- 2328
					} -- 2328
				end -- 2328
				if workspace and isIDEWebViewProfilePath(path) then -- 2329
					return { -- 2329
						success = false -- 2329
					} -- 2329
				end -- 2329
				local node = visitAssets(path, workspace, builtin, false) -- 2330
				return { -- 2331
					success = true, -- 2331
					children = node.children or { } -- 2331
				} -- 2331
			end -- 2326
		end -- 2326
	end -- 2326
	return { -- 2325
		success = false -- 2325
	} -- 2325
end) -- 2325
HttpServer:post("/assets/files", function(req) -- 2333
	do -- 2334
		local _type_0 = type(req) -- 2334
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2334
		if _tab_0 then -- 2334
			local path -- 2334
			do -- 2334
				local _obj_0 = req.body -- 2334
				local _type_1 = type(_obj_0) -- 2334
				if "table" == _type_1 or "userdata" == _type_1 then -- 2334
					path = _obj_0.path -- 2334
				end -- 2334
			end -- 2334
			if path ~= nil then -- 2334
				local workspace = relativeToRoot(path, Content.writablePath) ~= nil -- 2335
				local builtin = relativeToRoot(path, Content.assetPath) ~= nil -- 2336
				if not (workspace or builtin) then -- 2337
					return { -- 2337
						success = false -- 2337
					} -- 2337
				end -- 2337
				if not (Content:exist(path) and Content:isdir(path)) then -- 2338
					return { -- 2338
						success = false -- 2338
					} -- 2338
				end -- 2338
				if workspace and isIDEWebViewProfilePath(path) then -- 2339
					return { -- 2339
						success = false -- 2339
					} -- 2339
				end -- 2339
				local globs = { -- 2340
					"**", -- 2340
					"!**/.DS_Store", -- 2340
					"!**/.godot/**" -- 2340
				} -- 2340
				if workspace then -- 2341
					globs = { -- 2343
						"**", -- 2343
						"!**/.DS_Store", -- 2343
						"!**/.upload/**", -- 2344
						"!**/.download/**", -- 2344
						"!**/.www/**", -- 2345
						"!**/.build/**", -- 2345
						"!**/.git/**", -- 2346
						"!**/.cache/**", -- 2346
						"!**/.godot/**", -- 2347
						"!**/node_modules/**" -- 2348
					} -- 2342
				end -- 2341
				local files -- 2350
				do -- 2350
					local _accum_0 = { } -- 2350
					local _len_0 = 1 -- 2350
					local _list_0 = Content:glob(path, globs, extentionLevels) -- 2350
					for _index_0 = 1, #_list_0 do -- 2350
						local file = _list_0[_index_0] -- 2350
						local fullPath = Path(path, file) -- 2351
						if workspace and isIDEWebViewProfilePath(fullPath) then -- 2352
							goto _continue_0 -- 2352
						end -- 2352
						_accum_0[_len_0] = fullPath -- 2353
						_len_0 = _len_0 + 1 -- 2351
						::_continue_0:: -- 2351
					end -- 2350
					files = _accum_0 -- 2350
				end -- 2350
				return { -- 2354
					success = true, -- 2354
					files = files -- 2354
				} -- 2354
			end -- 2334
		end -- 2334
	end -- 2334
	return { -- 2333
		success = false -- 2333
	} -- 2333
end) -- 2333
local _anon_func_7 = function(builtinChildren, workspace, zh) -- 2398
	local _tab_0 = { -- 2398
		{ -- 2399
			key = Path(Content.assetPath), -- 2399
			dir = true, -- 2400
			builtin = true, -- 2401
			title = zh and "内置资源" or "Built-in", -- 2402
			children = builtinChildren -- 2403
		} -- 2398
	} -- 2405
	local _obj_0 = workspace.children or { } -- 2405
	local _idx_0 = #_tab_0 + 1 -- 2405
	for _index_0 = 1, #_obj_0 do -- 2405
		local _value_0 = _obj_0[_index_0] -- 2405
		_tab_0[_idx_0] = _value_0 -- 2405
		_idx_0 = _idx_0 + 1 -- 2405
	end -- 2405
	return _tab_0 -- 2398
end -- 2398
HttpServer:post("/assets", function(req) -- 2356
	local Entry = require("Script.Dev.Entry") -- 2357
	local engineDev = Entry.getEngineDev() -- 2358
	local workspace -- 2359
	if isIDEWebViewProfilePath(Content.writablePath) then -- 2359
		workspace = { } -- 2360
	else -- 2362
		workspace = visitAssets(Content.writablePath, true, nil, false) -- 2362
	end -- 2359
	local zh = ((type(req.body) == "table" and type(req.body.language) == "string" and req.body.language or App.locale):match("^zh") ~= nil) -- 2363
	local readme = visitAssets((Path(Content.assetPath, "Doc", zh and "zh-Hans" or "en")), false, true) -- 2364
	readme.title = zh and "说明文档" or "Readme" -- 2365
	local apiDoc = visitAssets((Path(Content.assetPath, "Script", "Lib", "Dora", zh and "zh-Hans" or "en")), false, true) -- 2366
	apiDoc.title = zh and "接口文档" or "API Doc" -- 2367
	local tools = visitAssets((Path(Content.assetPath, "Script", "Tools")), false, true) -- 2368
	tools.title = zh and "开发工具" or "Tools" -- 2369
	local font = visitAssets((Path(Content.assetPath, "Font")), false, true) -- 2370
	font.title = zh and "字体" or "Font" -- 2371
	local lib = visitAssets((Path(Content.assetPath, "Script", "Lib")), false, true) -- 2372
	lib.title = zh and "程序库" or "Lib" -- 2373
	if engineDev then -- 2374
		local _list_0 = lib.children -- 2375
		for _index_0 = 1, #_list_0 do -- 2375
			local child = _list_0[_index_0] -- 2375
			if not (child.title == "Dora") then -- 2376
				goto _continue_0 -- 2376
			end -- 2376
			local title = zh and "zh-Hans" or "en" -- 2377
			do -- 2378
				local _accum_0 = { } -- 2378
				local _len_0 = 1 -- 2378
				local _list_1 = child.children -- 2378
				for _index_1 = 1, #_list_1 do -- 2378
					local c = _list_1[_index_1] -- 2378
					if c.title ~= title then -- 2378
						_accum_0[_len_0] = c -- 2378
						_len_0 = _len_0 + 1 -- 2378
					end -- 2378
				end -- 2378
				child.children = _accum_0 -- 2378
			end -- 2378
			break -- 2379
			::_continue_0:: -- 2376
		end -- 2375
	else -- 2381
		local _accum_0 = { } -- 2381
		local _len_0 = 1 -- 2381
		local _list_0 = lib.children -- 2381
		for _index_0 = 1, #_list_0 do -- 2381
			local child = _list_0[_index_0] -- 2381
			if child.title ~= "Dora" then -- 2381
				_accum_0[_len_0] = child -- 2381
				_len_0 = _len_0 + 1 -- 2381
			end -- 2381
		end -- 2381
		lib.children = _accum_0 -- 2381
	end -- 2374
	local builtinChildren = { -- 2382
		readme, -- 2382
		apiDoc, -- 2382
		tools, -- 2382
		font, -- 2382
		lib -- 2382
	} -- 2382
	if engineDev then -- 2383
		local dev = visitAssets((Path(Content.assetPath, "Script", "Dev")), false, true) -- 2384
		do -- 2385
			local _obj_0 = dev.children -- 2385
			_obj_0[#_obj_0 + 1] = { -- 2386
				key = Path(Content.assetPath, "Script", "init.yue"), -- 2386
				dir = false, -- 2387
				builtin = true, -- 2388
				title = "init.yue" -- 2389
			} -- 2385
		end -- 2385
		builtinChildren[#builtinChildren + 1] = dev -- 2391
	end -- 2383
	return { -- 2393
		key = Content.writablePath, -- 2393
		dir = true, -- 2394
		root = true, -- 2395
		title = "Assets", -- 2396
		children = _anon_func_7(builtinChildren, workspace, zh) -- 2397
	} -- 2392
end) -- 2356
HttpServer:post("/entry/list", function(req) -- 2409
	local Entry = require("Script.Dev.Entry") -- 2410
	local res = Entry.getLaunchEntries((req and req.body and req.body.refresh == true)) -- 2411
	res.success = true -- 2412
	return res -- 2413
end) -- 2409
HttpServer:post("/run/status", function() -- 2415
	local Entry = require("Script.Dev.Entry") -- 2416
	return Entry.getCurrentEntryStatus() -- 2417
end) -- 2415
local _anon_func_8 = function(explicitEntry) -- 2440
	if explicitEntry ~= nil then -- 2440
		return explicitEntry.kind -- 2440
	end -- 2440
	return nil -- 2440
end -- 2440
local _anon_func_9 = function(doraEntry) -- 2467
	if doraEntry ~= nil then -- 2467
		return doraEntry.root -- 2467
	end -- 2467
	return nil -- 2467
end -- 2467
local _anon_func_10 = function(doraEntry) -- 2472
	if doraEntry ~= nil then -- 2472
		return doraEntry.kind -- 2472
	end -- 2472
	return nil -- 2472
end -- 2472
HttpServer:postSchedule("/run", function(req) -- 2419
	do -- 2420
		local _type_0 = type(req) -- 2420
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2420
		if _tab_0 then -- 2420
			local file -- 2420
			do -- 2420
				local _obj_0 = req.body -- 2420
				local _type_1 = type(_obj_0) -- 2420
				if "table" == _type_1 or "userdata" == _type_1 then -- 2420
					file = _obj_0.file -- 2420
				end -- 2420
			end -- 2420
			if file ~= nil then -- 2420
				if not (type(file) == "string" and file ~= "") then -- 2421
					return { -- 2421
						success = false -- 2421
					} -- 2421
				end -- 2421
				if not Content:isAbsolutePath(file) then -- 2422
					local devFile = Path(Content.writablePath, file) -- 2423
					if Content:exist(devFile) then -- 2424
						file = devFile -- 2424
					end -- 2424
				end -- 2422
				local asProj = req.body.asProj -- 2425
				local isDir = Content:exist(file) and Content:isdir(file) -- 2426
				if isDir and asProj == false then -- 2427
					local scriptFile -- 2429
					local _list_0 = { -- 2429
						"lua", -- 2429
						"yue", -- 2429
						"tl", -- 2429
						"xml" -- 2429
					} -- 2429
					for _index_0 = 1, #_list_0 do -- 2429
						local ext = _list_0[_index_0] -- 2429
						local candidate = tostring(file) .. "." .. tostring(ext) -- 2430
						if Content:exist(candidate) and not Content:isdir(candidate) then -- 2431
							scriptFile = candidate -- 2431
							break -- 2431
						end -- 2431
					end -- 2429
					if scriptFile then -- 2432
						file = scriptFile -- 2433
						isDir = false -- 2434
					else -- 2436
						return { -- 2436
							success = false -- 2436
						} -- 2436
					end -- 2432
				end -- 2427
				local Entry = require("Script.Dev.Entry") -- 2437
				local workDir -- 2438
				local explicitEntry -- 2439
				if not isDir then -- 2439
					explicitEntry = Director:findProjectEntry(file, false) -- 2439
				end -- 2439
				local doraEntry -- 2440
				if _anon_func_8(explicitEntry) == "dora" then -- 2440
					doraEntry = explicitEntry -- 2440
				end -- 2440
				local explicitGame = explicitEntry and explicitEntry.kind ~= "dora" -- 2441
				if explicitGame and Path:getExt(file) == "lua" then -- 2442
					local project = Director:findProjectEntry(explicitEntry.root, false) -- 2444
					explicitGame = project and project.file == explicitEntry.file -- 2445
				end -- 2442
				if asProj or (isDir and asProj == nil) or explicitGame then -- 2446
					local projectRoot = req.body.projectRoot -- 2447
					if isDir then -- 2448
						workDir = file -- 2449
					elseif explicitGame and asProj ~= true then -- 2450
						workDir = explicitEntry.root -- 2451
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2452
						workDir = projectRoot -- 2453
					else -- 2455
						workDir = getProjectDirFromFile(file) -- 2455
					end -- 2448
					local project -- 2457
					if explicitGame and asProj ~= true then -- 2457
						project = explicitEntry -- 2457
					else -- 2457
						project = Director:findProjectEntry(workDir or file) -- 2457
					end -- 2457
					if not project then -- 2458
						return { -- 2458
							success = false, -- 2458
							code = "NO_PROJECT_ENTRY", -- 2458
							err = "No supported project entry was found." -- 2458
						} -- 2458
					end -- 2458
					Entry.allClear() -- 2459
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2460
					local success, err = Entry.enterEntryAsync({ -- 2461
						entryName = "Project", -- 2461
						fileName = project.file, -- 2461
						workDir = project.root, -- 2461
						projectRoot = project.root, -- 2461
						projectKind = project.kind, -- 2461
						runKind = "project" -- 2461
					}) -- 2461
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2462
						local RunTransition = require("Script.Dev.RunTransition") -- 2463
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2464
					end -- 2462
					return { -- 2465
						success = success, -- 2465
						target = Path:getName(project.root), -- 2465
						err = err -- 2465
					} -- 2465
				else -- 2467
					workDir = getProjectDirFromFile(file) or _anon_func_9(doraEntry) -- 2467
				end -- 2446
				Entry.allClear() -- 2468
				if doraEntry then -- 2469
					file = doraEntry.file -- 2469
				else -- 2469
					file = Path:replaceExt(file, "") -- 2469
				end -- 2469
				local entry = { -- 2471
					entryName = Path:getName(file), -- 2471
					fileName = file, -- 2472
					projectKind = _anon_func_10(doraEntry), -- 2472
					runKind = "file" -- 2473
				} -- 2470
				if workDir then -- 2474
					entry.workDir = workDir -- 2475
					entry.projectRoot = workDir -- 2476
				end -- 2474
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2477
				local success, err = Entry.enterEntryAsync(entry) -- 2478
				if success and not err and req.body.waitForFrame == true then -- 2479
					local RunTransition = require("Script.Dev.RunTransition") -- 2480
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2481
				end -- 2479
				return { -- 2482
					success = success, -- 2482
					err = err -- 2482
				} -- 2482
			end -- 2420
		end -- 2420
	end -- 2420
	return { -- 2419
		success = false -- 2419
	} -- 2419
end) -- 2419
local _anon_func_11 = function(result) -- 2524
	if result.success then -- 2524
		return nil -- 2524
	else -- 2524
		return "PREVIEW_FAILED" -- 2524
	end -- 2524
end -- 2524
HttpServer:postSchedule("/agent/preview", function(req) -- 2484
	local releaseAgent = AgentHost.acquire() -- 2485
	local _ <close> = setmetatable({ }, { -- 2486
		__close = function() -- 2486
			return releaseAgent() -- 2486
		end -- 2486
	}) -- 2486
	do -- 2487
		local _type_0 = type(req) -- 2487
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2487
		if _tab_0 then -- 2487
			local projectRoot -- 2487
			do -- 2487
				local _obj_0 = req.body -- 2487
				local _type_1 = type(_obj_0) -- 2487
				if "table" == _type_1 or "userdata" == _type_1 then -- 2487
					projectRoot = _obj_0.projectRoot -- 2487
				end -- 2487
			end -- 2487
			if projectRoot ~= nil then -- 2487
				if not getProjectSourceRoot(projectRoot) then -- 2488
					return { -- 2488
						success = false, -- 2488
						code = "INVALID_PROJECT", -- 2488
						message = "projectRoot must be an existing absolute directory" -- 2488
					} -- 2488
				end -- 2488
				local entryFile = req.body.entry or "init.lua" -- 2489
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2490
					return { -- 2490
						success = false, -- 2490
						code = "INVALID_ENTRY", -- 2490
						message = "entry must be a non-empty project-relative path" -- 2490
					} -- 2490
				end -- 2490
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2491
					0.5 -- 2491
				} -- 2491
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2492
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2493
					return { -- 2493
						success = false, -- 2493
						code = "INVALID_QUEUE_TIMEOUT", -- 2493
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2493
					} -- 2493
				end -- 2493
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2494
				local AgentOperation = require("Agent.Tool.Operation") -- 2495
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2496
				local requestId = AgentOperation.createOperationId() -- 2497
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2498
				if not enqueued.success then -- 2499
					return { -- 2499
						success = false, -- 2499
						code = "ENTRY_QUEUE_REJECTED", -- 2499
						message = enqueued.message -- 2499
					} -- 2499
				end -- 2499
				local queuedAt = App.runningTime -- 2500
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2501
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2502
						local state = agentEntryRunQueue:get(requestId) -- 2503
						agentEntryRunQueue:cancel(requestId) -- 2504
						return { -- 2506
							success = false, -- 2506
							code = "ENTRY_QUEUE_TIMEOUT", -- 2507
							message = "timed out waiting for the Dora entry runtime", -- 2508
							requestId = requestId, -- 2509
							queuePosition = state.position -- 2510
						} -- 2505
					end -- 2502
					sleep() -- 2511
				end -- 2501
				local queueWaitSeconds = App.runningTime - queuedAt -- 2512
				local _ <close> = setmetatable({ }, { -- 2513
					__close = function() -- 2513
						return agentEntryRunQueue:release(requestId) -- 2513
					end -- 2513
				}) -- 2513
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2514
				local Entry = require("Script.Dev.Entry") -- 2515
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2517
					workDir = projectRoot, -- 2517
					operationId = requestId, -- 2518
					print = function() end -- 2519
				}, Entry) -- 2516
				local result = preview({ -- 2521
					entry = entryFile, -- 2521
					captureAtSeconds = captureAtSeconds -- 2521
				}) -- 2521
				return { -- 2523
					success = result.success, -- 2523
					code = _anon_func_11(result), -- 2524
					message = result.message, -- 2525
					requestId = requestId, -- 2526
					queueWaitSeconds = queueWaitSeconds, -- 2527
					interruptedUserRun = result.interruptedUserRun, -- 2528
					files = result.files, -- 2529
					frames = result.frames -- 2530
				} -- 2522
			end -- 2487
		end -- 2487
	end -- 2487
	return { -- 2484
		success = false, -- 2484
		message = "invalid call" -- 2484
	} -- 2484
end) -- 2484
HttpServer:postSchedule("/agent/command", function(req) -- 2532
	local releaseAgent = AgentHost.acquire() -- 2533
	local _ <close> = setmetatable({ }, { -- 2534
		__close = function() -- 2534
			return releaseAgent() -- 2534
		end -- 2534
	}) -- 2534
	do -- 2535
		local _type_0 = type(req) -- 2535
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2535
		if _tab_0 then -- 2535
			local body = req.body -- 2535
			if body ~= nil then -- 2535
				local projectRoot = body.projectRoot -- 2536
				if not getProjectSourceRoot(projectRoot) then -- 2537
					return { -- 2537
						success = false, -- 2537
						code = "INVALID_PROJECT", -- 2537
						message = "projectRoot must be an existing absolute directory" -- 2537
					} -- 2537
				end -- 2537
				local AgentValidation = require("Agent.Tool.Validation") -- 2538
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2539
				if not validated.success then -- 2540
					return { -- 2540
						success = false, -- 2540
						code = "INVALID_COMMAND", -- 2540
						message = validated.message -- 2540
					} -- 2540
				end -- 2540
				local input = validated.value -- 2541
				local AgentCommand = require("Agent.Tool.Command") -- 2542
				local result = nil -- 2543
				local failure = nil -- 2544
				local promise = AgentCommand.executeCommand({ -- 2546
					workDir = projectRoot, -- 2546
					mode = input.mode, -- 2547
					code = input.code, -- 2548
					command = input.command, -- 2549
					cwd = input.cwd, -- 2550
					timeoutSeconds = input.timeoutSeconds -- 2551
				}) -- 2545
				promise:addCallbacks((function(_, value) -- 2552
					result = value -- 2552
				end), (function(_, err) -- 2552
					failure = tostring(err) -- 2552
				end)) -- 2552
				wait(function() -- 2553
					return result ~= nil or failure ~= nil -- 2553
				end) -- 2553
				if failure then -- 2554
					return { -- 2554
						success = false, -- 2554
						code = "COMMAND_BRIDGE_FAILED", -- 2554
						message = failure -- 2554
					} -- 2554
				end -- 2554
				if not result.success then -- 2555
					result.code = "COMMAND_FAILED" -- 2556
				end -- 2555
				return result -- 2557
			end -- 2535
		end -- 2535
	end -- 2535
	return { -- 2532
		success = false, -- 2532
		code = "INVALID_COMMAND", -- 2532
		message = "invalid call" -- 2532
	} -- 2532
end) -- 2532
HttpServer:postSchedule("/stop", function() -- 2559
	local Entry = require("Script.Dev.Entry") -- 2560
	return { -- 2561
		success = Entry.stop() -- 2561
	} -- 2561
end) -- 2559
local minifyAsync -- 2563
minifyAsync = function(sourcePath, minifyPath) -- 2563
	if not Content:exist(sourcePath) then -- 2564
		return -- 2564
	end -- 2564
	local Entry = require("Script.Dev.Entry") -- 2565
	local errors = { } -- 2566
	local files = Entry.getAllFiles(sourcePath, { -- 2567
		"lua" -- 2567
	}, true) -- 2567
	do -- 2568
		local _accum_0 = { } -- 2568
		local _len_0 = 1 -- 2568
		for _index_0 = 1, #files do -- 2568
			local file = files[_index_0] -- 2568
			if file:sub(1, 1) ~= '.' then -- 2568
				_accum_0[_len_0] = file -- 2568
				_len_0 = _len_0 + 1 -- 2568
			end -- 2568
		end -- 2568
		files = _accum_0 -- 2568
	end -- 2568
	local paths -- 2569
	do -- 2569
		local _tbl_0 = { } -- 2569
		for _index_0 = 1, #files do -- 2569
			local file = files[_index_0] -- 2569
			_tbl_0[Path:getPath(file)] = true -- 2569
		end -- 2569
		paths = _tbl_0 -- 2569
	end -- 2569
	for path in pairs(paths) do -- 2570
		Content:mkdir(Path(minifyPath, path)) -- 2570
	end -- 2570
	local _ <close> = setmetatable({ }, { -- 2571
		__close = function() -- 2571
			package.loaded["luaminify.FormatMini"] = nil -- 2572
			package.loaded["luaminify.ParseLua"] = nil -- 2573
			package.loaded["luaminify.Scope"] = nil -- 2574
			package.loaded["luaminify.Util"] = nil -- 2575
		end -- 2571
	}) -- 2571
	local FormatMini -- 2576
	do -- 2576
		local _obj_0 = require("luaminify") -- 2576
		FormatMini = _obj_0.FormatMini -- 2576
	end -- 2576
	local fileCount = #files -- 2577
	local count = 0 -- 2578
	for _index_0 = 1, #files do -- 2579
		local file = files[_index_0] -- 2579
		thread(function() -- 2580
			local _ <close> = setmetatable({ }, { -- 2581
				__close = function() -- 2581
					count = count + 1 -- 2581
				end -- 2581
			}) -- 2581
			local input = Path(sourcePath, file) -- 2582
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2583
			if Content:exist(input) then -- 2584
				local sourceCodes = Content:loadAsync(input) -- 2585
				local res, err = FormatMini(sourceCodes) -- 2586
				if res then -- 2587
					Content:saveAsync(output, res) -- 2588
					return print("Minify " .. tostring(file)) -- 2589
				else -- 2591
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2591
				end -- 2587
			else -- 2593
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2593
			end -- 2584
		end) -- 2580
		sleep() -- 2594
	end -- 2579
	wait(function() -- 2595
		return count == fileCount -- 2595
	end) -- 2595
	if #errors > 0 then -- 2596
		print(table.concat(errors, '\n')) -- 2597
	end -- 2596
	print("Obfuscation done.") -- 2598
	return files -- 2599
end -- 2563
local zipping = false -- 2601
HttpServer:postSchedule("/zip", function(req) -- 2602
	do -- 2603
		local _type_0 = type(req) -- 2603
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2603
		if _tab_0 then -- 2603
			local path -- 2603
			do -- 2603
				local _obj_0 = req.body -- 2603
				local _type_1 = type(_obj_0) -- 2603
				if "table" == _type_1 or "userdata" == _type_1 then -- 2603
					path = _obj_0.path -- 2603
				end -- 2603
			end -- 2603
			local zipFile -- 2603
			do -- 2603
				local _obj_0 = req.body -- 2603
				local _type_1 = type(_obj_0) -- 2603
				if "table" == _type_1 or "userdata" == _type_1 then -- 2603
					zipFile = _obj_0.zipFile -- 2603
				end -- 2603
			end -- 2603
			local obfuscated -- 2603
			do -- 2603
				local _obj_0 = req.body -- 2603
				local _type_1 = type(_obj_0) -- 2603
				if "table" == _type_1 or "userdata" == _type_1 then -- 2603
					obfuscated = _obj_0.obfuscated -- 2603
				end -- 2603
			end -- 2603
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2603
				if zipping then -- 2604
					goto failed -- 2604
				end -- 2604
				zipping = true -- 2605
				local _ <close> = setmetatable({ }, { -- 2606
					__close = function() -- 2606
						zipping = false -- 2606
					end -- 2606
				}) -- 2606
				if not Content:exist(path) then -- 2607
					goto failed -- 2607
				end -- 2607
				Content:mkdir(Path:getPath(zipFile)) -- 2608
				if obfuscated then -- 2609
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2610
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2611
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2612
					Content:remove(scriptPath) -- 2613
					Content:remove(obfuscatedPath) -- 2614
					Content:remove(tempPath) -- 2615
					Content:mkdir(scriptPath) -- 2616
					Content:mkdir(obfuscatedPath) -- 2617
					Content:mkdir(tempPath) -- 2618
					if not Content:copyAsync(path, tempPath) then -- 2619
						goto failed -- 2619
					end -- 2619
					local Entry = require("Script.Dev.Entry") -- 2620
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2621
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2622
						"tl", -- 2622
						"yue", -- 2622
						"lua", -- 2622
						"ts", -- 2622
						"tsx", -- 2622
						"vs", -- 2622
						"bl", -- 2622
						"xml", -- 2622
						"wa", -- 2622
						"mod" -- 2622
					}, true) -- 2622
					for _index_0 = 1, #scriptFiles do -- 2623
						local file = scriptFiles[_index_0] -- 2623
						Content:remove(Path(tempPath, file)) -- 2624
					end -- 2623
					for _index_0 = 1, #luaFiles do -- 2625
						local file = luaFiles[_index_0] -- 2625
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2626
					end -- 2625
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2627
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2628
					end) then -- 2627
						goto failed -- 2627
					end -- 2627
					return { -- 2629
						success = true -- 2629
					} -- 2629
				else -- 2631
					return { -- 2631
						success = Content:zipAsync(path, zipFile, function(file) -- 2631
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2632
						end) -- 2631
					} -- 2631
				end -- 2609
			end -- 2603
		end -- 2603
	end -- 2603
	::failed:: -- 2633
	return { -- 2602
		success = false -- 2602
	} -- 2602
end) -- 2602
HttpServer:postSchedule("/unzip", function(req) -- 2635
	do -- 2636
		local _type_0 = type(req) -- 2636
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2636
		if _tab_0 then -- 2636
			local zipFile -- 2636
			do -- 2636
				local _obj_0 = req.body -- 2636
				local _type_1 = type(_obj_0) -- 2636
				if "table" == _type_1 or "userdata" == _type_1 then -- 2636
					zipFile = _obj_0.zipFile -- 2636
				end -- 2636
			end -- 2636
			local path -- 2636
			do -- 2636
				local _obj_0 = req.body -- 2636
				local _type_1 = type(_obj_0) -- 2636
				if "table" == _type_1 or "userdata" == _type_1 then -- 2636
					path = _obj_0.path -- 2636
				end -- 2636
			end -- 2636
			if zipFile ~= nil and path ~= nil then -- 2636
				return { -- 2637
					success = Content:unzipAsync(zipFile, path, function(file) -- 2637
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2638
					end) -- 2637
				} -- 2637
			end -- 2636
		end -- 2636
	end -- 2636
	return { -- 2635
		success = false -- 2635
	} -- 2635
end) -- 2635
HttpServer:post("/editing-info", function(req) -- 2640
	local Entry = require("Script.Dev.Entry") -- 2641
	local config = Entry.getConfig() -- 2642
	local _type_0 = type(req) -- 2643
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2643
	local _match_0 = false -- 2643
	if _tab_0 then -- 2643
		local editingInfo -- 2643
		do -- 2643
			local _obj_0 = req.body -- 2643
			local _type_1 = type(_obj_0) -- 2643
			if "table" == _type_1 or "userdata" == _type_1 then -- 2643
				editingInfo = _obj_0.editingInfo -- 2643
			end -- 2643
		end -- 2643
		if editingInfo ~= nil then -- 2643
			_match_0 = true -- 2643
			config.editingInfo = editingInfo -- 2644
			return { -- 2645
				success = true -- 2645
			} -- 2645
		end -- 2643
	end -- 2643
	if not _match_0 then -- 2643
		if not (config.editingInfo ~= nil) then -- 2647
			local folder -- 2648
			if App.locale:match('^zh') then -- 2648
				folder = 'zh-Hans' -- 2648
			else -- 2648
				folder = 'en' -- 2648
			end -- 2648
			config.editingInfo = json.encode({ -- 2650
				index = 0, -- 2650
				files = { -- 2652
					{ -- 2653
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2653
						title = "welcome.md" -- 2654
					} -- 2652
				} -- 2651
			}) -- 2649
		end -- 2647
		return { -- 2658
			success = true, -- 2658
			editingInfo = config.editingInfo -- 2658
		} -- 2658
	end -- 2643
end) -- 2640
HttpServer:post("/command", function(req) -- 2660
	do -- 2661
		local _type_0 = type(req) -- 2661
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2661
		if _tab_0 then -- 2661
			local code -- 2661
			do -- 2661
				local _obj_0 = req.body -- 2661
				local _type_1 = type(_obj_0) -- 2661
				if "table" == _type_1 or "userdata" == _type_1 then -- 2661
					code = _obj_0.code -- 2661
				end -- 2661
			end -- 2661
			local log -- 2661
			do -- 2661
				local _obj_0 = req.body -- 2661
				local _type_1 = type(_obj_0) -- 2661
				if "table" == _type_1 or "userdata" == _type_1 then -- 2661
					log = _obj_0.log -- 2661
				end -- 2661
			end -- 2661
			if code ~= nil and log ~= nil then -- 2661
				emit("AppCommand", code, log) -- 2662
				return { -- 2663
					success = true -- 2663
				} -- 2663
			end -- 2661
		end -- 2661
	end -- 2661
	return { -- 2660
		success = false -- 2660
	} -- 2660
end) -- 2660
HttpServer:post("/log/save", function() -- 2665
	local folder = ".download" -- 2666
	local fullLogFile = "dora_full_logs.txt" -- 2667
	local fullFolder = Path(Content.writablePath, folder) -- 2668
	Content:mkdir(fullFolder) -- 2669
	local logPath = Path(fullFolder, fullLogFile) -- 2670
	if App:saveLog(logPath) then -- 2671
		return { -- 2672
			success = true, -- 2672
			path = Path(folder, fullLogFile) -- 2672
		} -- 2672
	end -- 2671
	return { -- 2665
		success = false -- 2665
	} -- 2665
end) -- 2665
local tailLines -- 2674
tailLines = function(text, count) -- 2674
	local lines = { } -- 2675
	text = text:gsub("\r\n", "\n") -- 2676
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2677
		lines[#lines + 1] = line -- 2678
	end -- 2677
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2679
		table.remove(lines) -- 2680
	end -- 2679
	local start = math.max(1, #lines - count + 1) -- 2681
	local out = { } -- 2682
	for i = start, #lines do -- 2683
		out[#out + 1] = lines[i] -- 2684
	end -- 2683
	return table.concat(out, "\n") -- 2685
end -- 2674
HttpServer:post("/log", function(req) -- 2687
	local count = 100 -- 2688
	if req and req.body and req.body.count ~= nil then -- 2689
		count = req.body.count -- 2690
	end -- 2689
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2691
		return { -- 2692
			success = false, -- 2692
			message = "count must be a positive integer" -- 2692
		} -- 2692
	end -- 2691
	local folder = ".download" -- 2693
	local fullLogFile = "dora_full_logs.txt" -- 2694
	local fullFolder = Path(Content.writablePath, folder) -- 2695
	Content:mkdir(fullFolder) -- 2696
	local logPath = Path(fullFolder, fullLogFile) -- 2697
	if App:saveLog(logPath) then -- 2698
		local text = Content:load(logPath) -- 2699
		if text then -- 2700
			return { -- 2701
				success = true, -- 2701
				log = tailLines(text, count) -- 2701
			} -- 2701
		else -- 2703
			return { -- 2703
				success = false, -- 2703
				message = "failed to read log" -- 2703
			} -- 2703
		end -- 2700
	else -- 2705
		return { -- 2705
			success = false, -- 2705
			message = "failed to save log" -- 2705
		} -- 2705
	end -- 2698
	return { -- 2687
		success = false -- 2687
	} -- 2687
end) -- 2687
HttpServer:post("/yarn/check", function(req) -- 2707
	local yarncompile = require("yarncompile") -- 2708
	do -- 2709
		local _type_0 = type(req) -- 2709
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2709
		if _tab_0 then -- 2709
			local code -- 2709
			do -- 2709
				local _obj_0 = req.body -- 2709
				local _type_1 = type(_obj_0) -- 2709
				if "table" == _type_1 or "userdata" == _type_1 then -- 2709
					code = _obj_0.code -- 2709
				end -- 2709
			end -- 2709
			if code ~= nil then -- 2709
				local jsonObject = json.decode(code) -- 2710
				if jsonObject then -- 2710
					local errors = { } -- 2711
					local _list_0 = jsonObject.nodes -- 2712
					for _index_0 = 1, #_list_0 do -- 2712
						local node = _list_0[_index_0] -- 2712
						local title, body = node.title, node.body -- 2713
						local luaCode, err = yarncompile(body) -- 2714
						if not luaCode then -- 2714
							errors[#errors + 1] = title .. ":" .. err -- 2715
						end -- 2714
					end -- 2712
					return { -- 2716
						success = true, -- 2716
						syntaxError = table.concat(errors, "\n\n") -- 2716
					} -- 2716
				end -- 2710
			end -- 2709
		end -- 2709
	end -- 2709
	return { -- 2707
		success = false -- 2707
	} -- 2707
end) -- 2707
HttpServer:post("/yarn/check-file", function(req) -- 2718
	local yarncompile = require("yarncompile") -- 2719
	do -- 2720
		local _type_0 = type(req) -- 2720
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2720
		if _tab_0 then -- 2720
			local code -- 2720
			do -- 2720
				local _obj_0 = req.body -- 2720
				local _type_1 = type(_obj_0) -- 2720
				if "table" == _type_1 or "userdata" == _type_1 then -- 2720
					code = _obj_0.code -- 2720
				end -- 2720
			end -- 2720
			if code ~= nil then -- 2720
				local res, _, err = yarncompile(code, true) -- 2721
				if not res then -- 2721
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2722
					return { -- 2723
						success = false, -- 2723
						message = message, -- 2723
						line = line, -- 2723
						column = column, -- 2723
						node = node -- 2723
					} -- 2723
				end -- 2721
			end -- 2720
		end -- 2720
	end -- 2720
	return { -- 2718
		success = true -- 2718
	} -- 2718
end) -- 2718
getWaProjectDirFromFile = function(file) -- 2725
	local current -- 2726
	if Content:isdir(file) then -- 2726
		current = file -- 2726
	else -- 2726
		current = Path:getPath(file) -- 2726
	end -- 2726
	if current == "" then -- 2727
		return nil -- 2727
	end -- 2727
	repeat -- 2728
		local modPath = Path(current, "wa.mod") -- 2729
		if Content:exist(modPath) then -- 2730
			return current, modPath -- 2731
		end -- 2730
		local parent = Path:getPath(current) -- 2732
		if parent == "" or parent == current then -- 2733
			break -- 2733
		end -- 2733
		current = parent -- 2734
	until false -- 2728
	return nil -- 2736
end -- 2725
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2738
	do -- 2739
		local _type_0 = type(req) -- 2739
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2739
		if _tab_0 then -- 2739
			local path -- 2739
			do -- 2739
				local _obj_0 = req.body -- 2739
				local _type_1 = type(_obj_0) -- 2739
				if "table" == _type_1 or "userdata" == _type_1 then -- 2739
					path = _obj_0.path -- 2739
				end -- 2739
			end -- 2739
			if path ~= nil then -- 2739
				local projDir = getWaProjectDirFromFile(path) -- 2740
				if projDir then -- 2740
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2741
					if not Content:exist(sourceDoraPath) then -- 2742
						return { -- 2743
							success = false, -- 2743
							message = "missing dora template" -- 2743
						} -- 2743
					end -- 2742
					local targetVendorPath = Path(projDir, "vendor") -- 2744
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2745
					if not Content:exist(targetVendorPath) then -- 2746
						if not Content:mkdir(targetVendorPath) then -- 2747
							return { -- 2748
								success = false, -- 2748
								message = "failed to create vendor folder" -- 2748
							} -- 2748
						end -- 2747
					elseif not Content:isdir(targetVendorPath) then -- 2749
						return { -- 2750
							success = false, -- 2750
							message = "vendor path is not a folder" -- 2750
						} -- 2750
					end -- 2746
					if Content:exist(targetDoraPath) then -- 2751
						if not Content:remove(targetDoraPath) then -- 2752
							return { -- 2753
								success = false, -- 2753
								message = "failed to remove old dora" -- 2753
							} -- 2753
						end -- 2752
					end -- 2751
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2754
						return { -- 2755
							success = false, -- 2755
							message = "failed to copy dora" -- 2755
						} -- 2755
					end -- 2754
					return { -- 2756
						success = true -- 2756
					} -- 2756
				else -- 2758
					return { -- 2758
						success = false, -- 2758
						message = 'Wa file needs a project' -- 2758
					} -- 2758
				end -- 2740
			end -- 2739
		end -- 2739
	end -- 2739
	return { -- 2738
		success = false, -- 2738
		message = "invalid call" -- 2738
	} -- 2738
end) -- 2738
HttpServer:postSchedule("/wa/build", function(req) -- 2760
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
				local projDir = getWaProjectDirFromFile(path) -- 2762
				if projDir then -- 2762
					local message = Wasm:buildWaAsync(projDir) -- 2763
					if message == "" then -- 2764
						return { -- 2765
							success = true -- 2765
						} -- 2765
					else -- 2767
						return { -- 2767
							success = false, -- 2767
							message = message -- 2767
						} -- 2767
					end -- 2764
				else -- 2769
					return { -- 2769
						success = false, -- 2769
						message = 'Wa file needs a project' -- 2769
					} -- 2769
				end -- 2762
			end -- 2761
		end -- 2761
	end -- 2761
	return { -- 2770
		success = false, -- 2770
		message = 'failed to build' -- 2770
	} -- 2770
end) -- 2760
HttpServer:postSchedule("/wa/format", function(req) -- 2772
	do -- 2773
		local _type_0 = type(req) -- 2773
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2773
		if _tab_0 then -- 2773
			local file -- 2773
			do -- 2773
				local _obj_0 = req.body -- 2773
				local _type_1 = type(_obj_0) -- 2773
				if "table" == _type_1 or "userdata" == _type_1 then -- 2773
					file = _obj_0.file -- 2773
				end -- 2773
			end -- 2773
			if file ~= nil then -- 2773
				local code = Wasm:formatWaAsync(file) -- 2774
				if code == "" then -- 2775
					return { -- 2776
						success = false -- 2776
					} -- 2776
				else -- 2778
					return { -- 2778
						success = true, -- 2778
						code = code -- 2778
					} -- 2778
				end -- 2775
			end -- 2773
		end -- 2773
	end -- 2773
	return { -- 2779
		success = false -- 2779
	} -- 2779
end) -- 2772
HttpServer:postSchedule("/wa/create", function(req) -- 2781
	do -- 2782
		local _type_0 = type(req) -- 2782
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2782
		if _tab_0 then -- 2782
			local path -- 2782
			do -- 2782
				local _obj_0 = req.body -- 2782
				local _type_1 = type(_obj_0) -- 2782
				if "table" == _type_1 or "userdata" == _type_1 then -- 2782
					path = _obj_0.path -- 2782
				end -- 2782
			end -- 2782
			if path ~= nil then -- 2782
				if not Content:exist(Path:getPath(path)) then -- 2783
					return { -- 2784
						success = false, -- 2784
						message = "target path not existed" -- 2784
					} -- 2784
				end -- 2783
				if Content:exist(path) then -- 2785
					return { -- 2786
						success = false, -- 2786
						message = "target project folder existed" -- 2786
					} -- 2786
				end -- 2785
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2787
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2788
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2789
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2790
					return { -- 2793
						success = false, -- 2793
						message = "missing template project" -- 2793
					} -- 2793
				end -- 2790
				if not Content:mkdir(path) then -- 2794
					return { -- 2795
						success = false, -- 2795
						message = "failed to create project folder" -- 2795
					} -- 2795
				end -- 2794
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2796
					Content:remove(path) -- 2797
					return { -- 2798
						success = false, -- 2798
						message = "failed to copy template" -- 2798
					} -- 2798
				end -- 2796
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2799
					Content:remove(path) -- 2800
					return { -- 2801
						success = false, -- 2801
						message = "failed to copy template" -- 2801
					} -- 2801
				end -- 2799
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2802
					Content:remove(path) -- 2803
					return { -- 2804
						success = false, -- 2804
						message = "failed to copy template" -- 2804
					} -- 2804
				end -- 2802
				return { -- 2805
					success = true -- 2805
				} -- 2805
			end -- 2782
		end -- 2782
	end -- 2782
	return { -- 2781
		success = false, -- 2781
		message = "invalid call" -- 2781
	} -- 2781
end) -- 2781
local tsSnapshots = { -- 2808
	readBatch = package.loaded["dora.read_compiler_files"], -- 2808
	trim = package.loaded["dora.trim_compiler_cache"], -- 2809
	editorId = 0, -- 2810
	cacheBytes = 16 * 1024 * 1024, -- 2811
	globs = { -- 2815
		"**.ts", -- 2815
		"**.tsx", -- 2816
		"**.lua", -- 2817
		"!**/.*/**", -- 2818
		"!**/node_modules/**", -- 2819
		"!**/CMakeFiles/**" -- 2820
	} -- 2814
} -- 2807
local compilerDeclarationRoot -- 2822
compilerDeclarationRoot = function() -- 2822
	local locale -- 2823
	if App.locale:match('^zh') then -- 2823
		locale = 'zh-Hans' -- 2823
	else -- 2823
		locale = 'en' -- 2823
	end -- 2823
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2824
end -- 2822
local compilerDefaultLib -- 2826
compilerDefaultLib = function() -- 2826
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2826
end -- 2826
tsSnapshots.collect = function(trim) -- 2828
	if trim == nil then -- 2828
		trim = false -- 2828
	end -- 2828
	if not App.idled then -- 2829
		return -- 2829
	end -- 2829
	local Entry = require("Script.Dev.Entry") -- 2830
	if Entry.getCurrentEntryStatus().running then -- 2831
		return -- 2831
	end -- 2831
	collectgarbage() -- 2832
	if trim and tsSnapshots.trim then -- 2833
		return tsSnapshots.trim() -- 2833
	end -- 2833
end -- 2828
tsSnapshots.pack = function(files, root, id, previous) -- 2837
	local base = tsSnapshots.previous -- 2838
	if not (base and previous == base.id and root == base.root) then -- 2839
		base = nil -- 2839
	end -- 2839
	local contents, contentIds, entries = { }, { }, { } -- 2840
	local total = 0 -- 2841
	for _index_0 = 1, #files do -- 2842
		local entry = files[_index_0] -- 2842
		local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2843
		total = total + (#file + #content) -- 2844
		if base and base.files[file] == content then -- 2845
			entries[#entries + 1] = { -- 2846
				file = file, -- 2846
				moduleName = moduleName, -- 2846
				sourcePath = sourcePath, -- 2846
				unchanged = true -- 2846
			} -- 2846
			goto _continue_0 -- 2847
		end -- 2845
		local first = contentIds[#content] -- 2850
		local index = first -- 2851
		if first and contents[first] ~= content then -- 2852
			index = contentIds[content] -- 2853
		end -- 2852
		if not index then -- 2854
			index = #contents + 1 -- 2855
			contents[index] = content -- 2856
			if first then -- 2857
				contentIds[content] = index -- 2858
			else -- 2860
				contentIds[#content] = index -- 2860
			end -- 2857
		end -- 2854
		entries[#entries + 1] = { -- 2861
			file = file, -- 2861
			moduleName = moduleName, -- 2861
			sourcePath = sourcePath, -- 2861
			index = index -- 2861
		} -- 2861
		::_continue_0:: -- 2843
	end -- 2842
	if HttpServer.wsConnectionCount > 0 then -- 2862
		local remaining = tsSnapshots.cacheBytes -- 2865
		if total > remaining then -- 2866
			if App.idled and not tsSnapshots.collecting then -- 2869
				tsSnapshots.collecting = true -- 2870
				Director.systemScheduler:schedule(once(function() -- 2871
					sleep() -- 2872
					tsSnapshots.collecting = false -- 2873
					return tsSnapshots.collect() -- 2874
				end)) -- 2871
			end -- 2869
			do -- 2875
				local _accum_0 = { } -- 2875
				local _len_0 = 1 -- 2875
				for _index_0 = 1, #files do -- 2875
					local entry = files[_index_0] -- 2875
					_accum_0[_len_0] = entry -- 2875
					_len_0 = _len_0 + 1 -- 2875
				end -- 2875
				files = _accum_0 -- 2875
			end -- 2875
			table.sort(files, function(a, b) -- 2876
				local sa, sb = #a.file + #a.content, #b.file + #b.content -- 2877
				if sa == sb then -- 2878
					return a.file < b.file -- 2878
				else -- 2878
					return sa < sb -- 2878
				end -- 2878
			end) -- 2876
		end -- 2866
		local byPath = { } -- 2879
		for _index_0 = 1, #files do -- 2880
			local _des_0 = files[_index_0] -- 2880
			local file, content = _des_0.file, _des_0.content -- 2880
			local cost = #file + #content -- 2881
			if cost > remaining then -- 2882
				break -- 2882
			end -- 2882
			byPath[file] = content -- 2883
			remaining = remaining - cost -- 2884
		end -- 2880
		tsSnapshots.previous = { -- 2885
			id = id, -- 2885
			root = root, -- 2885
			files = byPath -- 2885
		} -- 2885
	end -- 2862
	return { -- 2886
		contents = contents, -- 2886
		entries = entries, -- 2886
		baseId = base and base.id -- 2886
	} -- 2886
end -- 2837
local _anon_func_12 = function(file) -- 2930
	local _val_0 = Path:getExt(file) -- 2930
	return "ts" == _val_0 or "tsx" == _val_0 -- 2930
end -- 2930
local collectTSVirtualFiles -- 2888
collectTSVirtualFiles = function(sourceRoot, sourceFiles) -- 2888
	if sourceFiles == nil then -- 2888
		sourceFiles = nil -- 2888
	end -- 2888
	local files = { } -- 2889
	local seen = { } -- 2890
	local paths, loaded = { }, { } -- 2891
	local sliceStarted = App.runningTime -- 2894
	local yieldIfNeeded -- 2895
	yieldIfNeeded = function() -- 2895
		if App.runningTime - sliceStarted >= 0.004 then -- 2896
			sleep() -- 2897
			sliceStarted = App.runningTime -- 2898
		end -- 2896
	end -- 2895
	local addFile -- 2899
	addFile = function(file, moduleName, virtualFile) -- 2899
		if moduleName == nil then -- 2899
			moduleName = nil -- 2899
		end -- 2899
		if virtualFile == nil then -- 2899
			virtualFile = nil -- 2899
		end -- 2899
		local targetFile = virtualFile or file -- 2900
		do -- 2901
			local entry = seen[targetFile] -- 2901
			if entry then -- 2901
				if moduleName and moduleName ~= "" then -- 2902
					entry.moduleName = moduleName -- 2902
				end -- 2902
				return -- 2903
			end -- 2901
		end -- 2901
		yieldIfNeeded() -- 2904
		if loaded[file] == nil then -- 2907
			if sourceFiles and sourceFiles[file] then -- 2908
				loaded[file] = sourceFiles[file] -- 2909
			else -- 2911
				paths[#paths + 1] = file -- 2911
				loaded[file] = (tsSnapshots.previous and tsSnapshots.previous.files[targetFile]) or false -- 2912
			end -- 2908
		end -- 2907
		local entry = { -- 2913
			file = targetFile, -- 2913
			content = file -- 2913
		} -- 2913
		if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2914
			entry.sourcePath = file -- 2914
		end -- 2914
		if moduleName and moduleName ~= "" then -- 2915
			entry.moduleName = moduleName -- 2915
		end -- 2915
		seen[targetFile] = entry -- 2916
		files[#files + 1] = entry -- 2917
	end -- 2899
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2918
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2919
		local builtinPrefix -- 2921
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2921
			builtinPrefix = "Script/" -- 2922
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2923
			builtinPrefix = "" -- 2924
		else -- 2926
			builtinPrefix = nil -- 2926
		end -- 2921
		local _list_0 = Content:glob(sourceRoot, tsSnapshots.globs, nil, false) -- 2927
		for _index_0 = 1, #_list_0 do -- 2927
			local subFile = _list_0[_index_0] -- 2927
			local file = Path(sourceRoot, subFile) -- 2928
			local moduleName = nil -- 2929
			if builtinPrefix and _anon_func_12(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2930
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2931
				if relative then -- 2931
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2932
				end -- 2931
			end -- 2930
			addFile(file, moduleName) -- 2933
		end -- 2927
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2934
		if Content:isdir(libraryRoot) then -- 2935
			local _list_1 = Content:glob(libraryRoot, tsSnapshots.globs, nil, false) -- 2936
			for _index_0 = 1, #_list_1 do -- 2936
				local subFile = _list_1[_index_0] -- 2936
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2937
			end -- 2936
		end -- 2935
	end -- 2918
	local _list_0 = { -- 2938
		"Dev", -- 2938
		"Tools" -- 2938
	} -- 2938
	for _index_0 = 1, #_list_0 do -- 2938
		local namespace = _list_0[_index_0] -- 2938
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2939
		if Content:isdir(builtinRoot) then -- 2940
			local _list_1 = Content:glob(builtinRoot, tsSnapshots.globs, nil, false) -- 2941
			for _index_1 = 1, #_list_1 do -- 2941
				local subFile = _list_1[_index_1] -- 2941
				local file = Path(builtinRoot, subFile) -- 2942
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2943
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2944
			end -- 2941
		end -- 2940
	end -- 2938
	local declarationRoot = compilerDeclarationRoot() -- 2945
	local _list_1 = Content:getFiles(declarationRoot) -- 2946
	for _index_0 = 1, #_list_1 do -- 2946
		local file = _list_1[_index_0] -- 2946
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2947
			local fullPath = Path(declarationRoot, file) -- 2948
			local moduleName = Path:getName(Path:getName(file)) -- 2949
			addFile(fullPath, moduleName) -- 2950
		end -- 2947
	end -- 2946
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2951
	local lualibBundleTarget -- 2952
	if sourceRoot then -- 2952
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2952
	else -- 2952
		lualibBundleTarget = "lualib_bundle.lua" -- 2952
	end -- 2952
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2953
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2954
	local _list_2 = Content:getFiles(lualibRoot) -- 2955
	for _index_0 = 1, #_list_2 do -- 2955
		local file = _list_2[_index_0] -- 2955
		if Path:getExt(file) == "lua" then -- 2956
			local virtualFile -- 2957
			if sourceRoot then -- 2957
				virtualFile = Path(sourceRoot, "lualib", file) -- 2957
			else -- 2957
				virtualFile = Path("lualib", file) -- 2957
			end -- 2957
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2958
		end -- 2956
	end -- 2955
	local first = 1 -- 2959
	while first <= #paths do -- 2960
		yieldIfNeeded() -- 2961
		local nextFile = tsSnapshots.readBatch and tsSnapshots.readBatch(paths, loaded, first) -- 2962
		if nextFile and nextFile > first then -- 2963
			first = nextFile -- 2964
		else -- 2966
			local file = paths[first] -- 2966
			loaded[file] = Content:load(file) or false -- 2967
			first = first + 1 -- 2968
		end -- 2963
	end -- 2960
	for _index_0 = 1, #files do -- 2969
		local entry = files[_index_0] -- 2969
		entry.content = loaded[entry.content] -- 2970
	end -- 2969
	local _accum_0 = { } -- 2971
	local _len_0 = 1 -- 2971
	for _index_0 = 1, #files do -- 2971
		local entry = files[_index_0] -- 2971
		if entry.content then -- 2971
			_accum_0[_len_0] = entry -- 2971
			_len_0 = _len_0 + 1 -- 2971
		end -- 2971
	end -- 2971
	return _accum_0 -- 2971
end -- 2888
local supportsCompilerWebView -- 2973
supportsCompilerWebView = function() -- 2973
	local _val_0 = App.platform -- 2973
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2973
end -- 2973
local projectCompilerScriptRoot -- 2974
projectCompilerScriptRoot = function(sourceRoot) -- 2974
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2975
		return nil -- 2975
	end -- 2975
	return GetProjectScriptRoot(sourceRoot) -- 2976
end -- 2974
local _anon_func_13 = function(file) -- 2980
	local _val_0 = Path:getExt(file) -- 2980
	return "ts" == _val_0 or "tsx" == _val_0 -- 2980
end -- 2980
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2978
	do -- 2979
		local _type_0 = type(req) -- 2979
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2979
		if _tab_0 then -- 2979
			local file -- 2979
			do -- 2979
				local _obj_0 = req.body -- 2979
				local _type_1 = type(_obj_0) -- 2979
				if "table" == _type_1 or "userdata" == _type_1 then -- 2979
					file = _obj_0.file -- 2979
				end -- 2979
			end -- 2979
			if file ~= nil then -- 2979
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_13(file)) then -- 2980
					return invalidArguments -- 2980
				end -- 2980
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2981
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2982
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2983
					return invalidArguments -- 2983
				end -- 2983
				local files = collectTSVirtualFiles(snapshotRoot) -- 2984
				local response = { -- 2986
					success = true, -- 2986
					projectRoot = snapshotRoot, -- 2987
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2988
					assetPath = Content.assetPath, -- 2989
					defaultLibFileName = compilerDefaultLib() -- 2990
				} -- 2985
				if req.body.packed == true then -- 2991
					tsSnapshots.editorId = tsSnapshots.editorId + 1 -- 2992
					response.snapshotId = "editor-" .. tostring(tsSnapshots.editorId) -- 2993
					response.packedFiles = tsSnapshots.pack(files, snapshotRoot, response.snapshotId, req.body.previous) -- 2994
				else -- 2996
					response.files = files -- 2996
				end -- 2991
				return response -- 2997
			end -- 2979
		end -- 2979
	end -- 2979
	return invalidArguments -- 2978
end) -- 2978
local webIDECompilerReady = false -- 2999
local webIDEConnectionGeneration = 0 -- 3000
local tsProbeId = 0 -- 3001
local probeWebIDECompiler -- 3003
probeWebIDECompiler = function(isCancelled) -- 3003
	if HttpServer.wsConnectionCount == 0 then -- 3004
		return false -- 3004
	end -- 3004
	tsProbeId = tsProbeId + 1 -- 3005
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 3006
	local generation = webIDEConnectionGeneration -- 3007
	local done, ready = false, false -- 3008
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 3009
	local multiple = expectedResponses > 1 -- 3012
	local previous = tsSnapshots.previous and tsSnapshots.previous.id -- 3013
	local target = nil -- 3014
	local deadline = App.runningTime + 5 -- 3015
	local listener = Node() -- 3016
	listener:gslot("AppWS", function(event) -- 3017
		if event.type == "Receive" then -- 3018
			local res = json.decode(event.msg) -- 3019
			if res then -- 3019
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 3020
					responses = responses + 1 -- 3021
					if res.success == true and res.httpSnapshot == true then -- 3022
						ready = true -- 3023
						local client = res.compilerClient -- 3024
						if multiple and type(client) == "string" and #client > 0 and #client <= 128 then -- 3025
							local warm = previous and previous == res.snapshotId -- 3026
							if not target or warm then -- 3027
								target = client -- 3027
							end -- 3027
							if warm or not previous then -- 3028
								done = true -- 3028
							end -- 3028
						end -- 3025
						deadline = math.min(deadline, App.runningTime + 0.03) -- 3030
					end -- 3022
					done = done or (ready and not multiple) or responses >= expectedResponses -- 3031
				end -- 3020
			end -- 3019
		end -- 3018
	end) -- 3017
	emit("AppWS", "Send", json.encode({ -- 3032
		name = "TranspileTSProbe", -- 3032
		id = requestId, -- 3032
		selectClient = multiple or nil -- 3032
	})) -- 3032
	wait(function() -- 3033
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3033
	end) -- 3033
	listener:removeFromParent() -- 3034
	if generation ~= webIDEConnectionGeneration then -- 3035
		return false -- 3035
	end -- 3035
	ready = ready and HttpServer.wsConnectionCount > 0 -- 3036
	webIDECompilerReady = ready -- 3037
	return ready, target, multiple -- 3038
end -- 3003
local _anon_func_14 = function(_with_0, event) -- 3044
	local _val_0 = event.type -- 3044
	return "Open" == _val_0 or "Close" == _val_0 -- 3044
end -- 3044
do -- 3041
	local _with_0 = Node() -- 3041
	_with_0:addTo(Director.systemUI) -- 3042
	_with_0:gslot("AppWS", function(event) -- 3043
		if _anon_func_14(_with_0, event) then -- 3044
			webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 3045
			webIDECompilerReady = false -- 3046
			if HttpServer.wsConnectionCount > 0 then -- 3047
				return thread(function() -- 3048
					return probeWebIDECompiler() -- 3048
				end) -- 3048
			elseif tsSnapshots.previous then -- 3049
				tsSnapshots.previous = nil -- 3050
				return tsSnapshots.collect(true) -- 3051
			end -- 3047
		end -- 3044
	end) -- 3043
end -- 3041
local _anon_func_15 = function(res) -- 3108
	if res.success then -- 3108
		return "tool" -- 3108
	else -- 3108
		return res.failureKind -- 3108
	end -- 3108
end -- 3108
local transpileTSFileWithWebIDE -- 3053
do -- 3053
	local tsBuildRequestId = 0 -- 3054
	local webIDECompilerJobs = { } -- 3055
	local snapshotIds = setmetatable({ }, { -- 3056
		__mode = "k" -- 3056
	}) -- 3056
	HttpServer:post("/ts/compiler-job", function(req) -- 3058
		do -- 3059
			local _type_0 = type(req) -- 3059
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3059
			if _tab_0 then -- 3059
				local id -- 3059
				do -- 3059
					local _obj_0 = req.body -- 3059
					local _type_1 = type(_obj_0) -- 3059
					if "table" == _type_1 or "userdata" == _type_1 then -- 3059
						id = _obj_0.id -- 3059
					end -- 3059
				end -- 3059
				if id ~= nil then -- 3059
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 3060
					if job then -- 3060
						if not (req.body.packed == true) then -- 3061
							return job -- 3061
						end -- 3061
						local response = { } -- 3062
						for key, value in pairs(job) do -- 3063
							if not (key == "files") then -- 3064
								response[key] = value -- 3064
							end -- 3064
						end -- 3063
						response.packedFiles = tsSnapshots.pack(job.files, job.projectRoot, job.snapshotId, req.body.previous) -- 3065
						return response -- 3066
					end -- 3060
				end -- 3059
			end -- 3059
		end -- 3059
		return { -- 3058
			success = false, -- 3058
			message = "TypeScript compiler job expired" -- 3058
		} -- 3058
	end) -- 3058
	local run -- 3067
	run = function(file, content, sourceRoot, files, isCancelled, canRetry) -- 3067
		if canRetry == nil then -- 3067
			canRetry = true -- 3067
		end -- 3067
		local snapshot = snapshotIds[files] -- 3069
		local ready = snapshot and snapshot.generation == webIDEConnectionGeneration and webIDECompilerReady and HttpServer.wsConnectionCount > 0 -- 3070
		if not ready then -- 3071
			local generation = webIDEConnectionGeneration -- 3072
			local ok, target, multiple = probeWebIDECompiler(isCancelled) -- 3073
			if not ok then -- 3074
				if isCancelled and isCancelled() then -- 3075
					return { -- 3076
						success = false, -- 3076
						file = file, -- 3076
						message = "build canceled", -- 3076
						interrupted = true -- 3076
					} -- 3076
				end -- 3075
				if canRetry and generation ~= webIDEConnectionGeneration and HttpServer.wsConnectionCount > 0 then -- 3077
					return run(file, content, sourceRoot, files, isCancelled, false) -- 3078
				end -- 3077
				return { -- 3079
					success = false, -- 3079
					file = file, -- 3079
					message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 3079
					failureKind = "tool" -- 3079
				} -- 3079
			end -- 3074
			snapshot = { -- 3080
				generation = generation, -- 3080
				target = target, -- 3080
				multiple = multiple -- 3080
			} -- 3080
			snapshotIds[files] = snapshot -- 3081
		end -- 3071
		tsBuildRequestId = tsBuildRequestId + 1 -- 3082
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 3083
		snapshot.id = snapshot.id or requestId -- 3084
		local done, closed = false, false -- 3085
		local result = nil -- 3086
		local phase = "receiving the source snapshot" -- 3087
		local deadline = App.runningTime + 90 -- 3088
		webIDECompilerJobs[requestId] = { -- 3089
			success = true, -- 3089
			snapshotId = snapshot.id, -- 3089
			file = file, -- 3089
			content = content, -- 3089
			projectRoot = sourceRoot, -- 3089
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3089
			files = files, -- 3089
			assetPath = Content.assetPath, -- 3089
			defaultLibFileName = compilerDefaultLib() -- 3089
		} -- 3089
		local _ <close> = setmetatable({ }, { -- 3090
			__close = function() -- 3090
				webIDECompilerJobs[requestId] = nil -- 3090
			end -- 3090
		}) -- 3090
		local listener = Node() -- 3091
		listener:gslot("AppWS", function(event) -- 3092
			if event.type == "Close" then -- 3093
				closed = true -- 3094
			elseif event.type == "Receive" then -- 3095
				local res = json.decode(event.msg) -- 3096
				if res then -- 3096
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 3097
						phase = "compiling TypeScript" -- 3098
						deadline = App.runningTime + 30 -- 3099
					end -- 3097
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 3100
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 3101
							local luaFile = Path:replaceExt(file, "lua") -- 3102
							if Content:save(luaFile, res.luaCode) then -- 3103
								result = { -- 3104
									success = true, -- 3104
									file = file -- 3104
								} -- 3104
							else -- 3106
								result = { -- 3106
									success = false, -- 3106
									file = file, -- 3106
									message = "failed to save " .. tostring(luaFile) -- 3106
								} -- 3106
							end -- 3103
						else -- 3108
							result = { -- 3108
								success = false, -- 3108
								file = file, -- 3108
								message = res.message or "Compiler returned no Lua output", -- 3108
								failureKind = _anon_func_15(res) -- 3108
							} -- 3108
						end -- 3101
						done = true -- 3109
					end -- 3100
				end -- 3096
			end -- 3093
		end) -- 3092
		local request = { -- 3110
			name = "TranspileTS", -- 3110
			id = requestId, -- 3110
			snapshotViaHttp = true, -- 3110
			snapshotId = snapshot.id, -- 3110
			file = file -- 3110
		} -- 3110
		if snapshot.target then -- 3111
			request.name = "TranspileTSForClient" -- 3113
			request.target = snapshot.target -- 3114
		elseif snapshot.multiple then -- 3115
			request.legacyOnly = true -- 3116
		end -- 3111
		emit("AppWS", "Send", json.encode(request)) -- 3117
		wait(function() -- 3118
			return done or closed or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3118
		end) -- 3118
		listener:removeFromParent() -- 3119
		if not done then -- 3120
			webIDECompilerReady = false -- 3121
			if isCancelled and isCancelled() then -- 3122
				return { -- 3123
					success = false, -- 3123
					file = file, -- 3123
					message = "build canceled", -- 3123
					interrupted = true -- 3123
				} -- 3123
			end -- 3122
			if closed and canRetry and HttpServer.wsConnectionCount > 0 then -- 3126
				webIDECompilerJobs[requestId] = nil -- 3127
				return run(file, content, sourceRoot, files, isCancelled, false) -- 3128
			end -- 3126
			local message -- 3129
			if closed or HttpServer.wsConnectionCount == 0 then -- 3129
				message = "Web IDE disconnected during TypeScript build" -- 3130
			else -- 3132
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 3132
			end -- 3129
			return { -- 3133
				success = false, -- 3133
				file = file, -- 3133
				message = message, -- 3133
				failureKind = "tool" -- 3133
			} -- 3133
		end -- 3120
		return result -- 3134
	end -- 3067
	transpileTSFileWithWebIDE = run -- 3135
end -- 3053
local compilerReadyTimeout <const> = 15 -- 3137
local compilerBuildTimeout <const> = 30 -- 3138
local compilerIdleCloseSeconds <const> = 8 -- 3139
local compilerReady = false -- 3140
local compilerRequested = false -- 3141
local compilerFailure = nil -- 3142
local compilerUsers = 0 -- 3143
local compilerCloseGeneration = 0 -- 3144
local compilerJobId = 0 -- 3145
local compilerJobs = { } -- 3146
local compilerResults = { } -- 3147
local compilerInFlight = { } -- 3148
HttpServer:post("/compiler/ready", function() -- 3150
	if not compilerRequested then -- 3151
		return { -- 3151
			success = false -- 3151
		} -- 3151
	end -- 3151
	compilerReady = true -- 3152
	return { -- 3153
		success = true -- 3153
	} -- 3153
end) -- 3150
HttpServer:post("/compiler/failure", function(req) -- 3155
	if not compilerRequested then -- 3156
		return { -- 3156
			success = false -- 3156
		} -- 3156
	end -- 3156
	do -- 3157
		local _type_0 = type(req) -- 3157
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3157
		if _tab_0 then -- 3157
			local message -- 3157
			do -- 3157
				local _obj_0 = req.body -- 3157
				local _type_1 = type(_obj_0) -- 3157
				if "table" == _type_1 or "userdata" == _type_1 then -- 3157
					message = _obj_0.message -- 3157
				end -- 3157
			end -- 3157
			if message ~= nil then -- 3157
				if type(message) == "string" then -- 3158
					compilerFailure = message -- 3159
					compilerReady = false -- 3160
					return { -- 3161
						success = true -- 3161
					} -- 3161
				end -- 3158
			end -- 3157
		end -- 3157
	end -- 3157
	return { -- 3155
		success = false -- 3155
	} -- 3155
end) -- 3155
HttpServer:postSchedule("/compiler/poll", function() -- 3163
	if not compilerRequested then -- 3164
		return { -- 3164
			success = false -- 3164
		} -- 3164
	end -- 3164
	compilerReady = true -- 3165
	local deadline = App.runningTime + 5 -- 3166
	wait(function() -- 3167
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 3167
	end) -- 3167
	if not (compilerRequested and not compilerFailure) then -- 3168
		return { -- 3168
			success = false -- 3168
		} -- 3168
	end -- 3168
	local job = table.remove(compilerJobs, 1) -- 3169
	if job then -- 3170
		compilerInFlight[job.id] = true -- 3171
	end -- 3170
	return { -- 3172
		success = true, -- 3172
		job = job -- 3172
	} -- 3172
end) -- 3163
HttpServer:post("/compiler/result", function(req) -- 3174
	do -- 3175
		local _type_0 = type(req) -- 3175
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3175
		if _tab_0 then -- 3175
			local body = req.body -- 3175
			if body ~= nil then -- 3175
				local id = body.id -- 3176
				if not (id and compilerInFlight[id]) then -- 3177
					return { -- 3177
						success = false, -- 3177
						message = "invalid compiler job" -- 3177
					} -- 3177
				end -- 3177
				compilerInFlight[id] = nil -- 3178
				compilerResults[id] = body -- 3179
				return { -- 3180
					success = true -- 3180
				} -- 3180
			end -- 3175
		end -- 3175
	end -- 3175
	return { -- 3174
		success = false -- 3174
	} -- 3174
end) -- 3174
local acquireCompiler -- 3182
acquireCompiler = function() -- 3182
	compilerUsers = compilerUsers + 1 -- 3183
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3184
	if not compilerRequested then -- 3185
		compilerRequested = true -- 3186
		compilerReady = false -- 3187
		compilerFailure = nil -- 3188
		return emit("AppWebView", "/compiler.html", true) -- 3189
	end -- 3185
end -- 3182
local releaseCompiler -- 3191
releaseCompiler = function() -- 3191
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3192
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3193
	if not (compilerUsers == 0) then -- 3194
		return -- 3194
	end -- 3194
	local closeGeneration = compilerCloseGeneration -- 3195
	return thread(function() -- 3196
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3197
		wait(function() -- 3198
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3199
		end) -- 3198
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3204
			compilerRequested = false -- 3205
			compilerReady = false -- 3206
			return emit("AppWebView", "/compiler.html", false) -- 3207
		end -- 3204
	end) -- 3196
end -- 3191
local removeCompilerJob -- 3209
removeCompilerJob = function(id) -- 3209
	for index = #compilerJobs, 1, -1 do -- 3210
		if compilerJobs[index].id == id then -- 3211
			table.remove(compilerJobs, index) -- 3212
		end -- 3211
	end -- 3210
	compilerInFlight[id] = nil -- 3213
	compilerResults[id] = nil -- 3214
end -- 3209
local transpileTSFileWithCompiler -- 3216
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3216
	acquireCompiler() -- 3217
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3218
	wait(function() -- 3219
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3219
	end) -- 3219
	if not compilerReady then -- 3220
		releaseCompiler() -- 3221
		if isCancelled and isCancelled() then -- 3222
			return { -- 3223
				success = false, -- 3223
				file = file, -- 3223
				message = "build canceled", -- 3223
				interrupted = true -- 3223
			} -- 3223
		end -- 3222
		return { -- 3224
			success = false, -- 3224
			file = file, -- 3224
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3224
			failureKind = "tool" -- 3224
		} -- 3224
	end -- 3220
	compilerJobId = compilerJobId + 1 -- 3225
	local jobId = compilerJobId -- 3226
	compilerJobs[#compilerJobs + 1] = { -- 3228
		id = jobId, -- 3228
		file = file, -- 3229
		content = content, -- 3230
		projectRoot = sourceRoot, -- 3231
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3232
		files = files, -- 3233
		assetPath = Content.assetPath, -- 3234
		defaultLibFileName = compilerDefaultLib() -- 3235
	} -- 3227
	local deadline = App.runningTime + compilerBuildTimeout -- 3236
	wait(function() -- 3237
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3237
	end) -- 3237
	local response = compilerResults[jobId] -- 3238
	removeCompilerJob(jobId) -- 3239
	releaseCompiler() -- 3240
	if not response then -- 3241
		if isCancelled and isCancelled() then -- 3242
			return { -- 3243
				success = false, -- 3243
				file = file, -- 3243
				message = "build canceled", -- 3243
				interrupted = true -- 3243
			} -- 3243
		end -- 3242
		return { -- 3244
			success = false, -- 3244
			file = file, -- 3244
			message = compilerFailure or "TypeScript transpile timed out", -- 3244
			failureKind = "tool" -- 3244
		} -- 3244
	end -- 3241
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3245
		local luaFile = Path:replaceExt(file, "lua") -- 3246
		if Content:save(luaFile, response.luaCode) then -- 3247
			return { -- 3248
				success = true, -- 3248
				file = file -- 3248
			} -- 3248
		end -- 3247
		return { -- 3249
			success = false, -- 3249
			file = file, -- 3249
			message = "failed to save " .. tostring(luaFile) -- 3249
		} -- 3249
	end -- 3245
	return { -- 3250
		success = false, -- 3250
		file = file, -- 3250
		message = response.message or "TypeScript transpile failed" -- 3250
	} -- 3250
end -- 3216
local compilerFailureListener = Node() -- 3252
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3253
	compilerFailure = message -- 3254
	compilerReady = false -- 3255
end) -- 3253
local transpileTSFile -- 3257
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3257
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3258
	files = files or collectTSVirtualFiles(sourceRoot) -- 3259
	if HttpServer.wsConnectionCount > 0 then -- 3260
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3261
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3262
			return result -- 3262
		end -- 3262
		webIDECompilerReady = false -- 3263
	end -- 3260
	if supportsCompilerWebView() then -- 3264
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3265
	end -- 3264
	return { -- 3266
		success = false, -- 3266
		file = file, -- 3266
		message = "Web IDE compiler not connected", -- 3266
		failureKind = "tool" -- 3266
	} -- 3266
end -- 3257
local buildTypeScriptFiles -- 3268
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3268
	local messages = { } -- 3269
	local recordResult -- 3270
	recordResult = function(result) -- 3270
		messages[#messages + 1] = result -- 3271
		if onResult then -- 3272
			return onResult(result) -- 3272
		end -- 3272
	end -- 3270
	local fileData = { } -- 3273
	for _index_0 = 1, #files do -- 3274
		local file = files[_index_0] -- 3274
		if "d" == Path:getExt(Path:getName(file)) then -- 3275
			goto _continue_0 -- 3275
		end -- 3275
		local content = Content:load(file) -- 3276
		if content then -- 3276
			if content:match("^%s*<%?xml") then -- 3277
				goto _continue_0 -- 3277
			end -- 3277
			fileData[file] = content -- 3278
			emit("AppWS", "Send", json.encode({ -- 3279
				name = "UpdateFile", -- 3279
				file = file, -- 3279
				exists = true, -- 3279
				content = content, -- 3279
				projectRoot = sourceRoot -- 3279
			})) -- 3279
		else -- 3281
			recordResult({ -- 3281
				success = false, -- 3281
				file = file, -- 3281
				message = "failed to read file" -- 3281
			}) -- 3281
		end -- 3276
		::_continue_0:: -- 3275
	end -- 3274
	if next(fileData) then -- 3282
		local snapshot = collectTSVirtualFiles(sourceRoot, fileData) -- 3283
		for file, content in pairs(fileData) do -- 3284
			if isCancelled and isCancelled() then -- 3285
				break -- 3285
			end -- 3285
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3286
		end -- 3284
	end -- 3282
	return messages -- 3287
end -- 3268
local _anon_func_16 = function(message, title) -- 3296
	if message then -- 3296
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3296
	else -- 3296
		return "Failed to build " .. tostring(title) -- 3296
	end -- 3296
end -- 3296
local logTypeScriptBuildResult -- 3289
logTypeScriptBuildResult = function(result) -- 3289
	local file = result.file -- 3290
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3291
	if result.success then -- 3292
		return Log("Info", "Built " .. tostring(title)) -- 3293
	else -- 3295
		local message = result.message -- 3295
		return Log("Error", _anon_func_16(message, title)) -- 3296
	end -- 3292
end -- 3289
local buildTypeScriptBatchWithLog -- 3298
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3298
	if #files == 0 then -- 3299
		return { } -- 3299
	end -- 3299
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3300
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3301
end -- 3298
local _anon_func_17 = function(getProjectDirFromFile, isDir, path) -- 3315
	if isDir then -- 3315
		return path -- 3315
	else -- 3315
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3315
	end -- 3315
end -- 3315
local _anon_func_18 = function(path) -- 3318
	local _val_0 = Path:getExt(path) -- 3318
	return "ts" == _val_0 or "tsx" == _val_0 -- 3318
end -- 3318
local _anon_func_19 = function(file) -- 3323
	local _val_0 = Path:getExt(file) -- 3323
	return "ts" == _val_0 or "tsx" == _val_0 -- 3323
end -- 3323
local _anon_func_20 = function(file) -- 3329
	local _val_0 = Path:getExt(file) -- 3329
	return "ts" == _val_0 or "tsx" == _val_0 -- 3329
end -- 3329
HttpServer:postSchedule("/ts/build", function(req) -- 3303
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3304
	local buildSucceeded = false -- 3305
	local _ <close> = setmetatable({ }, { -- 3306
		__close = function() -- 3306
			return finishUpdate(buildSucceeded) -- 3306
		end -- 3306
	}) -- 3306
	do -- 3307
		local _type_0 = type(req) -- 3307
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3307
		if _tab_0 then -- 3307
			local path -- 3307
			do -- 3307
				local _obj_0 = req.body -- 3307
				local _type_1 = type(_obj_0) -- 3307
				if "table" == _type_1 or "userdata" == _type_1 then -- 3307
					path = _obj_0.path -- 3307
				end -- 3307
			end -- 3307
			if path ~= nil then -- 3307
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3308
					return { -- 3309
						success = false, -- 3309
						message = "Web IDE not connected" -- 3309
					} -- 3309
				end -- 3308
				local projectRoot = req.body.projectRoot -- 3310
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3311
				if not Content:exist(path) then -- 3312
					return { -- 3313
						success = false, -- 3313
						message = "path not existed" -- 3313
					} -- 3313
				end -- 3312
				local isDir = Content:isdir(path) -- 3314
				sourceRoot = sourceRoot or _anon_func_17(getProjectDirFromFile, isDir, path) -- 3315
				local messages = { } -- 3316
				if not isDir then -- 3317
					if not (_anon_func_18(path)) then -- 3318
						return { -- 3318
							success = false, -- 3318
							message = "expecting a TypeScript file" -- 3318
						} -- 3318
					end -- 3318
					messages = buildTypeScriptFiles({ -- 3319
						path -- 3319
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3319
				else -- 3320
					local selected = req.body.files -- 3320
					if selected then -- 3320
						if not (type(selected) == "table") then -- 3321
							return { -- 3321
								success = false, -- 3321
								message = "invalid TypeScript targets" -- 3321
							} -- 3321
						end -- 3321
						for _index_0 = 1, #selected do -- 3322
							local file = selected[_index_0] -- 3322
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_19(file)) then -- 3323
								return { -- 3324
									success = false, -- 3324
									message = "TypeScript target must be inside the build directory" -- 3324
								} -- 3324
							end -- 3323
						end -- 3322
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3325
					else -- 3327
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3327
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3328
							"!**/.*/**" -- 3328
						}) -- 3328
						for _index_0 = 1, #_list_0 do -- 3328
							local unit = _list_0[_index_0] -- 3328
							local files -- 3329
							do -- 3329
								local _accum_0 = { } -- 3329
								local _len_0 = 1 -- 3329
								local _list_1 = unit.files -- 3329
								for _index_1 = 1, #_list_1 do -- 3329
									local file = _list_1[_index_1] -- 3329
									if _anon_func_20(file) then -- 3329
										_accum_0[_len_0] = file -- 3329
										_len_0 = _len_0 + 1 -- 3329
									end -- 3329
								end -- 3329
								files = _accum_0 -- 3329
							end -- 3329
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3330
							for _index_1 = 1, #_list_1 do -- 3330
								local result = _list_1[_index_1] -- 3330
								messages[#messages + 1] = result -- 3331
							end -- 3330
						end -- 3328
					end -- 3320
				end -- 3317
				local success = true -- 3332
				for _index_0 = 1, #messages do -- 3333
					local item = messages[_index_0] -- 3333
					if not item.success then -- 3334
						success = false -- 3335
					end -- 3334
				end -- 3333
				local message = nil -- 3336
				if not success then -- 3337
					message = "TypeScript compilation failed" -- 3337
				end -- 3337
				buildSucceeded = success -- 3338
				return { -- 3339
					success = success, -- 3339
					messages = messages, -- 3339
					message = message -- 3339
				} -- 3339
			end -- 3307
		end -- 3307
	end -- 3307
	return { -- 3303
		success = false -- 3303
	} -- 3303
end) -- 3303
HttpServer:post("/download", function(req) -- 3341
	do -- 3342
		local _type_0 = type(req) -- 3342
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3342
		if _tab_0 then -- 3342
			local url -- 3342
			do -- 3342
				local _obj_0 = req.body -- 3342
				local _type_1 = type(_obj_0) -- 3342
				if "table" == _type_1 or "userdata" == _type_1 then -- 3342
					url = _obj_0.url -- 3342
				end -- 3342
			end -- 3342
			local target -- 3342
			do -- 3342
				local _obj_0 = req.body -- 3342
				local _type_1 = type(_obj_0) -- 3342
				if "table" == _type_1 or "userdata" == _type_1 then -- 3342
					target = _obj_0.target -- 3342
				end -- 3342
			end -- 3342
			if url ~= nil and target ~= nil then -- 3342
				local Entry = require("Script.Dev.Entry") -- 3343
				Entry.downloadFile(url, target) -- 3344
				return { -- 3345
					success = true -- 3345
				} -- 3345
			end -- 3342
		end -- 3342
	end -- 3342
	return { -- 3341
		success = false -- 3341
	} -- 3341
end) -- 3341
local isDesktopPlatform -- 3347
isDesktopPlatform = function() -- 3347
	local _val_0 = App.platform -- 3348
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3348
end -- 3347
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3350
local nativeIDEListener = Node() -- 3351
nativeIDEListener:addTo(Director.systemUI) -- 3352
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3353
	nativeIDEState, nativeIDEMessage = state, message -- 3354
end) -- 3353
local _anon_func_21 = function() -- 3357
	local _val_0 = App.platform -- 3357
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3357
end -- 3357
HttpServer:post("/ide", function(req) -- 3356
	if not (_anon_func_21()) then -- 3357
		return { -- 3357
			success = false, -- 3357
			message = "Native IDE is unavailable" -- 3357
		} -- 3357
	end -- 3357
	if not App.webIDEEnabled then -- 3358
		return { -- 3358
			success = false, -- 3358
			message = "Embedded Web IDE is disabled" -- 3358
		} -- 3358
	end -- 3358
	do -- 3359
		local _type_0 = type(req) -- 3359
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3359
		if _tab_0 then -- 3359
			local action -- 3359
			do -- 3359
				local _obj_0 = req.body -- 3359
				local _type_1 = type(_obj_0) -- 3359
				if "table" == _type_1 or "userdata" == _type_1 then -- 3359
					action = _obj_0.action -- 3359
				end -- 3359
			end -- 3359
			if action ~= nil then -- 3359
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3360
					emit("AppWebView", "/ide/" .. action, true) -- 3361
					return { -- 3362
						success = true -- 3362
					} -- 3362
				end -- 3360
			end -- 3359
		end -- 3359
	end -- 3359
	return { -- 3356
		success = false, -- 3356
		message = "invalid IDE action" -- 3356
	} -- 3356
end) -- 3356
local _anon_func_22 = function() -- 3378
	local _val_0 = App.platform -- 3378
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3378
end -- 3378
local getServerStatus -- 3364
getServerStatus = function() -- 3364
	local Entry = require("Script.Dev.Entry") -- 3365
	local running = Entry.getCurrentEntryStatus() -- 3366
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3367
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3368
	return { -- 3370
		success = true, -- 3370
		platform = App.platform, -- 3371
		locale = App.locale, -- 3372
		version = App.version, -- 3373
		url = "http://localhost:8866", -- 3374
		wsConnectionCount = wsConnectionCount, -- 3375
		webIDEConnected = wsConnectionCount > 0, -- 3376
		nativeIDE = { -- 3378
			supported = _anon_func_22(), -- 3378
			enabled = App.webIDEEnabled, -- 3379
			state = nativeIDEState, -- 3380
			message = nativeIDEMessage -- 3381
		}, -- 3377
		typescriptCompiler = { -- 3383
			webIDEReady = webIDECompilerReady, -- 3383
			webIDEGeneration = webIDEConnectionGeneration, -- 3384
			embeddedSupported = supportsCompilerWebView(), -- 3385
			embeddedRequested = compilerRequested, -- 3386
			embeddedReady = compilerReady, -- 3387
			users = compilerUsers, -- 3388
			queuedJobs = #compilerJobs, -- 3389
			failure = compilerFailure -- 3390
		}, -- 3382
		assetPath = Content.assetPath, -- 3391
		writablePath = Content.writablePath, -- 3392
		appPath = Content.appPath, -- 3393
		waTemplateReady = waTemplateReady, -- 3394
		running = running -- 3395
	} -- 3369
end -- 3364
HttpServer:post("/status", function() -- 3398
	return getServerStatus() -- 3399
end) -- 3398
HttpServer:postSchedule("/doctor/fix", function(req) -- 3401
	do -- 3402
		local _type_0 = type(req) -- 3402
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3402
		if _tab_0 then -- 3402
			local openWebIDE -- 3402
			do -- 3402
				local _obj_0 = req.body -- 3402
				local _type_1 = type(_obj_0) -- 3402
				if "table" == _type_1 or "userdata" == _type_1 then -- 3402
					openWebIDE = _obj_0.openWebIDE -- 3402
				end -- 3402
			end -- 3402
			if openWebIDE ~= nil then -- 3402
				if not openWebIDE then -- 3403
					return { -- 3404
						success = false, -- 3404
						message = "nothing to fix" -- 3404
					} -- 3404
				end -- 3403
				local status = getServerStatus() -- 3405
				if status.webIDEConnected then -- 3406
					return { -- 3407
						success = true, -- 3407
						fixed = false, -- 3407
						message = "Web IDE already connected.", -- 3407
						status = status -- 3407
					} -- 3407
				end -- 3406
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3408
				if waitSeconds > 0 then -- 3409
					local deadline = os.time() + waitSeconds -- 3410
					repeat -- 3411
						sleep(0.2) -- 3412
						status = getServerStatus() -- 3413
						if status.webIDEConnected then -- 3414
							return { -- 3415
								success = true, -- 3415
								fixed = false, -- 3415
								reconnected = true, -- 3415
								message = "Web IDE reconnected.", -- 3415
								status = status -- 3415
							} -- 3415
						end -- 3414
					until os.time() >= deadline -- 3411
				end -- 3409
				if not isDesktopPlatform() then -- 3417
					return { -- 3418
						success = false, -- 3418
						message = "opening Web IDE is only supported on desktop platforms", -- 3418
						status = status -- 3418
					} -- 3418
				end -- 3417
				local url = "http://localhost:8866" -- 3419
				App:openURL(url) -- 3420
				status.openedURL = url -- 3421
				return { -- 3422
					success = true, -- 3422
					fixed = true, -- 3422
					message = "Opened Web IDE in the local browser.", -- 3422
					url = url, -- 3422
					status = status -- 3422
				} -- 3422
			end -- 3402
		end -- 3402
	end -- 3402
	return { -- 3401
		success = false, -- 3401
		message = "invalid call" -- 3401
	} -- 3401
end) -- 3401
local status = { } -- 3424
_module_0 = status -- 3425
status.transpileTSFile = transpileTSFile -- 3427
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3428
HttpServer:post("/build/plan", function(req) -- 3430
	do -- 3431
		local _type_0 = type(req) -- 3431
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3431
		if _tab_0 then -- 3431
			local path -- 3431
			do -- 3431
				local _obj_0 = req.body -- 3431
				local _type_1 = type(_obj_0) -- 3431
				if "table" == _type_1 or "userdata" == _type_1 then -- 3431
					path = _obj_0.path -- 3431
				end -- 3431
			end -- 3431
			if path ~= nil then -- 3431
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3432
					return invalidArguments -- 3432
				end -- 3432
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3433
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3434
				do -- 3435
					local _exp_0 = req.body.mode -- 3435
					if "editor" == _exp_0 then -- 3436
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3437
							return invalidArguments -- 3437
						end -- 3437
						return { -- 3438
							success = true, -- 3438
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3438
						} -- 3438
					elseif "cli" == _exp_0 then -- 3439
						return { -- 3440
							success = true, -- 3440
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3440
								"!**/API/**", -- 3440
								"!**/build/**", -- 3440
								"!**/dist/**", -- 3440
								"!**/target/**", -- 3440
								"!**/vendor/**" -- 3440
							}) -- 3440
						} -- 3440
					end -- 3435
				end -- 3435
				return { -- 3441
					success = true, -- 3441
					units = BuildPlan.planDirectoryBuild(path, project) -- 3441
				} -- 3441
			end -- 3431
		end -- 3431
	end -- 3431
	return invalidArguments -- 3430
end) -- 3430
HttpServer:postSchedule("/godot/project", function(req) -- 3444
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
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3446
					return invalidArguments -- 3446
				end -- 3446
				local releaseAgent = AgentHost.acquire() -- 3447
				local _ <close> = setmetatable({ }, { -- 3448
					__close = function() -- 3448
						return releaseAgent() -- 3448
					end -- 3448
				}) -- 3448
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3449
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3450
				if not project then -- 3451
					return { -- 3451
						success = true, -- 3451
						found = false -- 3451
					} -- 3451
				end -- 3451
				if not (req.body.build == true) then -- 3452
					return { -- 3452
						success = true, -- 3452
						found = true, -- 3452
						projectRoot = project -- 3452
					} -- 3452
				end -- 3452
				local result -- 3453
				local promise = GodotBuild.buildGodotProject(project) -- 3454
				local onFulfilled -- 3455
				onFulfilled = function(_, value) -- 3455
					result = value -- 3456
				end -- 3455
				local onRejected -- 3457
				onRejected = function(_, err) -- 3457
					result = { -- 3458
						success = false, -- 3458
						message = tostring(err) -- 3458
					} -- 3458
				end -- 3457
				promise["then"](promise, onFulfilled, onRejected) -- 3459
				wait(function() -- 3460
					return result ~= nil -- 3460
				end) -- 3460
				result.found = true -- 3461
				result.projectRoot = project -- 3462
				return result -- 3463
			end -- 3445
		end -- 3445
	end -- 3445
	return invalidArguments -- 3444
end) -- 3444
status.buildAsync = function(path, projectRoot) -- 3465
	if projectRoot == nil then -- 3465
		projectRoot = nil -- 3465
	end -- 3465
	if not Content:exist(path) then -- 3466
		return { -- 3467
			success = false, -- 3467
			file = path, -- 3467
			message = "file not existed" -- 3467
		} -- 3467
	end -- 3466
	do -- 3468
		local _exp_0 = Path:getExt(path) -- 3468
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3468
			if '' == Path:getExt(Path:getName(path)) then -- 3469
				local content = Content:loadAsync(path) -- 3470
				if content then -- 3470
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3471
					if resultCodes then -- 3472
						return { -- 3473
							success = true, -- 3473
							file = path -- 3473
						} -- 3473
					else -- 3475
						return { -- 3475
							success = false, -- 3475
							file = path, -- 3475
							message = err -- 3475
						} -- 3475
					end -- 3472
				end -- 3470
			end -- 3469
		elseif "lua" == _exp_0 then -- 3476
			local content = Content:loadAsync(path) -- 3477
			if content then -- 3477
				do -- 3478
					local isTIC80 = CheckTIC80Code(content) -- 3478
					if isTIC80 then -- 3478
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3479
					end -- 3478
				end -- 3478
				local success, info -- 3480
				do -- 3480
					local _obj_0 = luaCheck(path, content) -- 3480
					success, info = _obj_0.success, _obj_0.info -- 3480
				end -- 3480
				if success then -- 3481
					return { -- 3482
						success = true, -- 3482
						file = path -- 3482
					} -- 3482
				elseif info and #info > 0 then -- 3483
					local messages = { } -- 3484
					for _index_0 = 1, #info do -- 3485
						local _des_0 = info[_index_0] -- 3485
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3485
						local lineText = "" -- 3486
						if line then -- 3487
							local currentLine = 1 -- 3488
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3489
								if currentLine == line then -- 3490
									lineText = text -- 3491
									break -- 3492
								end -- 3490
								currentLine = currentLine + 1 -- 3493
							end -- 3489
						end -- 3487
						if line then -- 3494
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3495
						else -- 3497
							messages[#messages + 1] = message -- 3497
						end -- 3494
					end -- 3485
					return { -- 3498
						success = false, -- 3498
						file = path, -- 3498
						message = table.concat(messages, "\n") -- 3498
					} -- 3498
				else -- 3500
					return { -- 3500
						success = false, -- 3500
						file = path, -- 3500
						message = "lua check failed" -- 3500
					} -- 3500
				end -- 3481
			end -- 3477
		elseif "yarn" == _exp_0 then -- 3501
			local content = Content:loadAsync(path) -- 3502
			if content then -- 3502
				local res, _, err = yarncompile(content, true) -- 3503
				if res then -- 3503
					return { -- 3504
						success = true, -- 3504
						file = path -- 3504
					} -- 3504
				else -- 3506
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3506
					local lineText = "" -- 3507
					if line then -- 3508
						local currentLine = 1 -- 3509
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3510
							if currentLine == line then -- 3511
								lineText = text -- 3512
								break -- 3513
							end -- 3511
							currentLine = currentLine + 1 -- 3514
						end -- 3510
					end -- 3508
					if node ~= "" then -- 3515
						node = "node: " .. tostring(node) .. ", " -- 3516
					else -- 3517
						node = "" -- 3517
					end -- 3515
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3518
					return { -- 3519
						success = false, -- 3519
						file = path, -- 3519
						message = message -- 3519
					} -- 3519
				end -- 3503
			end -- 3502
		end -- 3468
	end -- 3468
	return { -- 3520
		success = false, -- 3520
		file = path, -- 3520
		message = "invalid file to build" -- 3520
	} -- 3520
end -- 3465
HttpServer:postSchedule("/git/commit-files", function(req) -- 3522
	do -- 3523
		local _type_0 = type(req) -- 3523
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3523
		if _tab_0 then -- 3523
			local body = req.body -- 3523
			if body ~= nil then -- 3523
				local repoPath, commit = body.repoPath, body.commit -- 3524
				if gitInvalidRepoPath(repoPath) then -- 3525
					return { -- 3525
						success = false, -- 3525
						message = "invalid repoPath" -- 3525
					} -- 3525
				end -- 3525
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3526
					return { -- 3526
						success = false, -- 3526
						message = "invalid commit" -- 3526
					} -- 3526
				end -- 3526
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3527
				if not res.success then -- 3528
					return res -- 3528
				end -- 3528
				return { -- 3529
					success = true, -- 3529
					status = res.status, -- 3529
					data = res.status and res.status.data -- 3529
				} -- 3529
			end -- 3523
		end -- 3523
	end -- 3523
	return invalidArguments -- 3522
end) -- 3522
Director.systemScheduler:schedule(once(function() -- 3533
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3534
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3535
	local installedWebRoot = package.loaded["dora.installed_web_root"] -- 3536
	do -- 3537
		local webRoot = installedWebRoot and installedWebRoot() -- 3537
		if webRoot then -- 3537
			HttpServer.wwwPath = webRoot -- 3538
			print("Dora Dora is ready!") -- 3539
		elseif Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3540
			local storedAsset -- 3543
			storedAsset = function(file) -- 3543
				if Content:exist(file) then -- 3544
					return Content:load(file) -- 3545
				elseif Content:exist(file .. ".gz") then -- 3546
					return Content:load(file .. ".gz") -- 3547
				else -- 3548
					return "" -- 3548
				end -- 3544
			end -- 3543
			local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3549
			local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3550
			local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3551
			local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3552
			local readyContent = table.concat({ -- 3554
				App.version, -- 3554
				storedAsset(doraWeb), -- 3555
				storedAsset(heavyAssets), -- 3556
				storedAsset(runtimeIndex), -- 3557
				storedAsset(compilerIndex), -- 3558
				storedAsset(manifest) -- 3559
			}, "\n") -- 3553
			local needReload -- 3561
			if Content:exist(doraReady) then -- 3561
				needReload = readyContent ~= Content:load(doraReady) -- 3562
			else -- 3563
				needReload = true -- 3563
			end -- 3561
			if needReload then -- 3564
				Content:remove(Path(Content.appPath, ".www")) -- 3565
				Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3566
				Content:save(doraReady, readyContent) -- 3570
				print("Dora Dora is ready!") -- 3571
			end -- 3564
		end -- 3537
	end -- 3537
	if App.platform == "Emscripten" then -- 3572
		status.url = nil -- 3573
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3574
	end -- 3572
	HttpServer:clearStaticCacheControls() -- 3575
	HttpServer:setStaticCacheControl("no-cache") -- 3576
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3577
	if HttpServer:start(8866) then -- 3581
		local localIP = HttpServer.localIP -- 3582
		if localIP == "" then -- 3583
			localIP = "localhost" -- 3583
		end -- 3583
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3584
		return HttpServer:startWS(8868) -- 3585
	else -- 3587
		status.url = nil -- 3587
		return print("8866 Port not available!") -- 3588
	end -- 3581
end)) -- 3533
nativeExportFormats = function(root, cli) -- 3590
	if App.platform == "Web" then -- 3591
		return nil -- 3591
	end -- 3591
	root = Path(root, "") -- 3592
	local relative = relativeToRoot(root, Content.writablePath) -- 3593
	if relative == "" then -- 3594
		return nil -- 3595
	end -- 3594
	if relative then -- 3596
		for part in relative:gmatch("[^/\\]+") do -- 3598
			if part:sub(1, 1) == "." then -- 3599
				return nil -- 3599
			end -- 3599
		end -- 3598
	elseif not cli then -- 3600
		return nil -- 3601
	end -- 3596
	return { -- 3602
		"windows", -- 3602
		"android" -- 3602
	} -- 3602
end -- 3590
nativeExportInfo = function(projectRoot) -- 3604
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3605
	local formats -- 3606
	if project and project.kind == "dora" then -- 3606
		formats = nativeExportFormats(projectRoot) -- 3606
	end -- 3606
	local legacy -- 3607
	if formats then -- 3607
		local _exp_0 = App.platform -- 3608
		if "Windows" == _exp_0 then -- 3609
			legacy = "windows" -- 3609
		elseif "Android" == _exp_0 then -- 3610
			legacy = "android" -- 3610
		end -- 3608
	end -- 3607
	return { -- 3611
		success = true, -- 3611
		found = true, -- 3611
		projectRoot = projectRoot, -- 3611
		title = Path:getFilename(projectRoot), -- 3611
		nativeExports = formats, -- 3611
		nativeExport = legacy, -- 3611
		androidExportOnDevice = App.platform == "Android" -- 3611
	} -- 3611
end -- 3604
local nativeExporting = false -- 3614
local exportTemplateJobs = { } -- 3615
local _anon_func_23 = function(format, formats) -- 3622
	for _index_0 = 1, #formats do -- 3622
		if formats[_index_0] == format then -- 3622
			return true -- 3622
		end -- 3622
	end -- 3622
	return false -- 3622
end -- 3622
local _anon_func_24 = function() -- 3624
	local _val_0 = App.platform -- 3624
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3624
end -- 3624
local exportGame -- 3617
exportGame = function(req, signing, job) -- 3617
	do -- 3618
		local _type_0 = type(req) -- 3618
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3618
		if _tab_0 then -- 3618
			local path -- 3618
			do -- 3618
				local _obj_0 = req.body -- 3618
				local _type_1 = type(_obj_0) -- 3618
				if "table" == _type_1 or "userdata" == _type_1 then -- 3618
					path = _obj_0.path -- 3618
				end -- 3618
			end -- 3618
			local format -- 3618
			do -- 3618
				local _obj_0 = req.body -- 3618
				local _type_1 = type(_obj_0) -- 3618
				if "table" == _type_1 or "userdata" == _type_1 then -- 3618
					format = _obj_0.format -- 3618
				end -- 3618
			end -- 3618
			if path ~= nil and format ~= nil then -- 3618
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3619
					return invalidArguments -- 3619
				end -- 3619
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3620
				local web -- 3621
				web = ("html" == format or "http" == format) -- 3621
				if not (formats and (web or (#formats > 0 and _anon_func_23(format, formats))) and isProjectRootDir(path)) then -- 3622
					return invalidArguments -- 3622
				end -- 3622
				if signing then -- 3623
					if not (format == "android" and _anon_func_24()) then -- 3624
						return invalidArguments -- 3624
					end -- 3624
					local android = req.body.android -- 3625
					if not (type(android) == "table" and type(android.game) == "table") then -- 3626
						return invalidArguments -- 3626
					end -- 3626
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3627
						return invalidArguments -- 3627
					end -- 3627
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3628
						return invalidArguments -- 3628
					end -- 3628
				elseif format == "android" and App.platform ~= "Android" then -- 3629
					return { -- 3630
						success = false, -- 3630
						message = "Use the local APK signing endpoint" -- 3630
					} -- 3630
				end -- 3623
				local zh = App.locale:match("^zh") -- 3631
				local project = Director:findProjectEntry(path, false) -- 3632
				local entry -- 3633
				if project and project.kind == "dora" then -- 3633
					entry = Path:replaceExt(project.file, "") -- 3633
				end -- 3633
				if not entry then -- 3634
					return { -- 3635
						success = false, -- 3635
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3635
					} -- 3635
				end -- 3634
				local template -- 3636
				if job then -- 3637
					template = { -- 3639
						chooseSource = function(target, message) -- 3639
							job.target = target -- 3640
							job.attempt = (job.attempt or 0) + 1 -- 3641
							job.message = message -- 3642
							job.source = nil -- 3643
							job.progress = 0 -- 3644
							local expires = App.runningTime + 180 -- 3645
							wait(function() -- 3646
								return job.source or job.canceled or App.runningTime >= expires -- 3646
							end) -- 3646
							if not (job.source or job.canceled) then -- 3647
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3648
							end -- 3647
							return job.source -- 3649
						end, -- 3639
						onProgress = function(status) -- 3650
							job.progress = status.progress -- 3651
							if status.progress >= 1 then -- 3652
								job.target = nil -- 3652
							end -- 3652
						end -- 3650
					} -- 3638
				end -- 3637
				local title = Path:getFilename(path) -- 3654
				local exporter = require("Script.Dev.NativeGameExport") -- 3655
				if format == "android" and not signing then -- 3656
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3657
					if ok then -- 3658
						return { -- 3658
							success = true -- 3658
						} -- 3658
					end -- 3658
					return { -- 3659
						success = false, -- 3659
						canceled = job and job.canceled, -- 3659
						message = tostring(result) -- 3659
					} -- 3659
				end -- 3656
				local newId = require("dora.new_game_id") -- 3660
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3661
				if not Content:mkdir(destination) then -- 3662
					return { -- 3663
						success = false, -- 3663
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3663
					} -- 3663
				end -- 3662
				local ok, result = pcall(function() -- 3664
					if format == "windows" then -- 3665
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3666
						return { -- 3667
							success = true, -- 3667
							archive = archive -- 3667
						} -- 3667
					end -- 3665
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3668
					return { -- 3669
						success = true, -- 3669
						archive = archive, -- 3669
						signingKey = signingKey -- 3669
					} -- 3669
				end) -- 3664
				if ok then -- 3670
					return result -- 3670
				end -- 3670
				Content:remove(destination) -- 3671
				return { -- 3672
					success = false, -- 3672
					canceled = job and job.canceled, -- 3672
					message = tostring(result) -- 3672
				} -- 3672
			end -- 3618
		end -- 3618
	end -- 3618
	return invalidArguments -- 3673
end -- 3617
local releaseExportJob -- 3675
releaseExportJob = function(job, removeArchive) -- 3675
	exportTemplateJobs[job.id] = nil -- 3676
	if removeArchive and job.result.archive then -- 3677
		Content:remove(Path:getPath(job.result.archive)) -- 3678
	end -- 3677
	job.result = nil -- 3679
end -- 3675
local handleNativeExport -- 3681
handleNativeExport = function(req, signing) -- 3681
	if signing == nil then -- 3681
		signing = false -- 3681
	end -- 3681
	local body = req.body -- 3682
	if not (type(body) == "table") then -- 3683
		return invalidArguments -- 3683
	end -- 3683
	local id = body.templateJob -- 3684
	if id ~= nil then -- 3685
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3686
			return invalidArguments -- 3686
		end -- 3686
	end -- 3685
	do -- 3687
		local action = body.templateAction -- 3687
		if action then -- 3687
			local job = exportTemplateJobs[id] -- 3688
			if not (job and job.signing == signing) then -- 3689
				return invalidArguments -- 3689
			end -- 3689
			if action == "status" then -- 3690
				local result = job.result -- 3691
				if result then -- 3691
					if body.retainResult == true then -- 3692
						if not job.read then -- 3694
							job.read = true -- 3695
							job.expires = App.runningTime + 21 * 60 -- 3696
						end -- 3694
					else -- 3698
						releaseExportJob(job, false) -- 3699
					end -- 3692
					return { -- 3700
						success = true, -- 3700
						result = result, -- 3700
						retained = body.retainResult == true -- 3700
					} -- 3700
				end -- 3691
			elseif action == "finish" then -- 3701
				if not (job.result and job.read) then -- 3702
					return invalidArguments -- 3702
				end -- 3702
				releaseExportJob(job, true) -- 3703
				return { -- 3704
					success = true -- 3704
				} -- 3704
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3705
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3706
					return invalidArguments -- 3706
				end -- 3706
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3707
					return invalidArguments -- 3707
				end -- 3707
				if action == "cancel" then -- 3708
					job.canceled = true -- 3709
				else -- 3711
					job.source = action -- 3711
					job.message = nil -- 3712
				end -- 3708
			else -- 3714
				return invalidArguments -- 3714
			end -- 3690
			return { -- 3715
				success = true, -- 3715
				target = job.target, -- 3715
				source = job.source, -- 3715
				progress = job.progress, -- 3715
				canceled = job.canceled, -- 3715
				attempt = job.attempt, -- 3715
				message = job.message -- 3715
			} -- 3715
		end -- 3687
	end -- 3687
	do -- 3716
		local existing = exportTemplateJobs[id] -- 3716
		if existing then -- 3716
			if not (existing.signing == signing) then -- 3717
				return invalidArguments -- 3717
			end -- 3717
			return { -- 3718
				success = true, -- 3718
				pending = true -- 3718
			} -- 3718
		end -- 3716
	end -- 3716
	if nativeExporting then -- 3719
		local zh = App.locale:match("^zh") -- 3720
		return { -- 3721
			success = false, -- 3721
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3721
		} -- 3721
	end -- 3719
	nativeExporting = true -- 3722
	if not id then -- 3723
		local _ <close> = setmetatable({ }, { -- 3724
			__close = function() -- 3724
				nativeExporting = false -- 3724
			end -- 3724
		}) -- 3724
		return exportGame(req, signing) -- 3725
	end -- 3723
	local job = { -- 3726
		id = id, -- 3726
		signing = signing -- 3726
	} -- 3726
	exportTemplateJobs[id] = job -- 3727
	Director.systemScheduler:schedule(once(function() -- 3730
		local ok, result = pcall(exportGame, req, signing, job) -- 3731
		req = nil -- 3732
		job.result = ok and result or { -- 3733
			success = false, -- 3733
			message = tostring(result) -- 3733
		} -- 3733
		result = nil -- 3734
		nativeExporting = false -- 3735
		job.expires = App.runningTime + 120 -- 3736
		while exportTemplateJobs[id] == job do -- 3737
			local remaining = job.expires - App.runningTime -- 3738
			if remaining <= 0 then -- 3739
				releaseExportJob(job, true) -- 3740
				break -- 3741
			end -- 3739
			sleep(remaining) -- 3742
		end -- 3737
	end)) -- 3730
	return { -- 3743
		success = true, -- 3743
		pending = true -- 3743
	} -- 3743
end -- 3681
HttpServer:postSchedule("/native-game/export", function(req) -- 3745
	return handleNativeExport(req) -- 3745
end) -- 3745
HttpServer:postSchedule("/native-game/sign", function(req) -- 3746
	return handleNativeExport(req, true) -- 3746
end) -- 3746
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3748
return _module_0 -- 1
