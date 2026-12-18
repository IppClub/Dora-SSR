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
		if Director:findProjectEntry(dir, false, true) then -- 101
			return dir -- 102
		end -- 101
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
	return dir and dir ~= "" and Content:isdir(dir) and Director:findProjectEntry(dir, false, true) ~= nil -- 127
end -- 126
local getProjectRootFromPath -- 129
getProjectRootFromPath = function(target, isDir) -- 129
	if isDir == nil then -- 129
		isDir = false -- 129
	end -- 129
	if not (target and target ~= "" and Content:isAbsolutePath(target)) then -- 130
		return nil, "invalid path" -- 130
	end -- 130
	if isDir then -- 131
		if target == Content.writablePath then -- 132
			return target -- 132
		end -- 132
		if Content:isdir(target) then -- 133
			if Director:findProjectEntry(target, false, true) then -- 134
				return target -- 134
			end -- 134
			local entry = Director:findProjectEntry(target, true, true) -- 135
			if entry then -- 135
				return entry.root -- 136
			end -- 135
		end -- 133
		return getProjectDirFromFile(Path(target, "__dora_project_root_search__.lua"), "current directory does not belong to any project") -- 137
	end -- 131
	return getProjectDirFromFile(target, "current file does not belong to any project") -- 138
end -- 129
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
local _anon_func_7 = function(explicitEntry) -- 2402
	if explicitEntry ~= nil then -- 2402
		return explicitEntry.kind -- 2402
	end -- 2402
	return nil -- 2402
end -- 2402
local _anon_func_8 = function(explicitEntry) -- 2405
	if explicitEntry ~= nil then -- 2405
		return explicitEntry.kind -- 2405
	end -- 2405
	return nil -- 2405
end -- 2405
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
				local explicitEntry -- 2375
				if not isDir then -- 2375
					explicitEntry = Director:findProjectEntry(file, false) -- 2375
				end -- 2375
				local foreignFile = explicitEntry and explicitEntry.kind ~= "dora" and Path:getExt(file) ~= "lua" -- 2376
				if asProj or (isDir and asProj == nil) or foreignFile then -- 2377
					local projectRoot = req.body.projectRoot -- 2378
					if isDir then -- 2379
						workDir = file -- 2380
					elseif projectRoot and projectRoot ~= "" and Content:exist(projectRoot) and Content:isdir(projectRoot) then -- 2381
						workDir = projectRoot -- 2382
					else -- 2384
						workDir = getProjectDirFromFile(file) -- 2384
					end -- 2379
					local project -- 2386
					if foreignFile and asProj == false then -- 2386
						project = explicitEntry -- 2386
					else -- 2386
						project = Director:findProjectEntry(workDir or file) -- 2386
					end -- 2386
					if not project then -- 2387
						return { -- 2387
							success = false, -- 2387
							code = "NO_PROJECT_ENTRY", -- 2387
							err = "No supported project entry was found." -- 2387
						} -- 2387
					end -- 2387
					Entry.allClear() -- 2388
					local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2389
					local success, err = Entry.enterEntryAsync({ -- 2390
						entryName = "Project", -- 2390
						fileName = project.file, -- 2390
						workDir = project.root, -- 2390
						projectRoot = workDir or project.root, -- 2390
						projectKind = project.kind, -- 2390
						runKind = "project" -- 2390
					}) -- 2390
					if success and not err and (req.body.waitForFrame == true or project.kind == "godot") then -- 2391
						local RunTransition = require("Script.Dev.RunTransition") -- 2392
						success, err = RunTransition.waitForFrameAsync(Entry, runId, project.kind == "godot") -- 2393
					end -- 2391
					return { -- 2394
						success = success, -- 2394
						target = Path:getName(workDir or project.root), -- 2394
						err = err -- 2394
					} -- 2394
				else -- 2396
					workDir = getProjectDirFromFile(file) -- 2396
					if not workDir and Path:getExt(file) == "wasm" then -- 2397
						local parent = Path:getPath(file) -- 2398
						if Content:exist(Path(parent, "wa.mod")) then -- 2399
							workDir = parent -- 2400
						end -- 2399
					end -- 2397
				end -- 2377
				Entry.allClear() -- 2401
				if _anon_func_7(explicitEntry) == "dora" then -- 2402
					file = explicitEntry.file -- 2402
				else -- 2402
					file = Path:replaceExt(file, "") -- 2402
				end -- 2402
				local entry = { -- 2404
					entryName = Path:getName(file), -- 2404
					fileName = file, -- 2405
					projectKind = _anon_func_8(explicitEntry), -- 2405
					runKind = "file" -- 2406
				} -- 2403
				if workDir then -- 2407
					entry.workDir = workDir -- 2408
					entry.projectRoot = workDir -- 2409
				end -- 2407
				local runId = Entry.getCurrentEntryStatus().runId + 1 -- 2410
				local success, err = Entry.enterEntryAsync(entry) -- 2411
				if success and not err and req.body.waitForFrame == true then -- 2412
					local RunTransition = require("Script.Dev.RunTransition") -- 2413
					success, err = RunTransition.waitForFrameAsync(Entry, runId) -- 2414
				end -- 2412
				return { -- 2415
					success = success, -- 2415
					err = err -- 2415
				} -- 2415
			end -- 2365
		end -- 2365
	end -- 2365
	return { -- 2364
		success = false -- 2364
	} -- 2364
end) -- 2364
local _anon_func_9 = function(result) -- 2457
	if result.success then -- 2457
		return nil -- 2457
	else -- 2457
		return "PREVIEW_FAILED" -- 2457
	end -- 2457
end -- 2457
HttpServer:postSchedule("/agent/preview", function(req) -- 2417
	local releaseAgent = AgentHost.acquire() -- 2418
	local _ <close> = setmetatable({ }, { -- 2419
		__close = function() -- 2419
			return releaseAgent() -- 2419
		end -- 2419
	}) -- 2419
	do -- 2420
		local _type_0 = type(req) -- 2420
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2420
		if _tab_0 then -- 2420
			local projectRoot -- 2420
			do -- 2420
				local _obj_0 = req.body -- 2420
				local _type_1 = type(_obj_0) -- 2420
				if "table" == _type_1 or "userdata" == _type_1 then -- 2420
					projectRoot = _obj_0.projectRoot -- 2420
				end -- 2420
			end -- 2420
			if projectRoot ~= nil then -- 2420
				if not getProjectSourceRoot(projectRoot) then -- 2421
					return { -- 2421
						success = false, -- 2421
						code = "INVALID_PROJECT", -- 2421
						message = "projectRoot must be an existing absolute directory" -- 2421
					} -- 2421
				end -- 2421
				local entryFile = req.body.entry or "init.lua" -- 2422
				if not (type(entryFile) == "string" and entryFile ~= "") then -- 2423
					return { -- 2423
						success = false, -- 2423
						code = "INVALID_ENTRY", -- 2423
						message = "entry must be a non-empty project-relative path" -- 2423
					} -- 2423
				end -- 2423
				local captureAtSeconds = req.body.captureAtSeconds or { -- 2424
					0.5 -- 2424
				} -- 2424
				local queueTimeoutSeconds = req.body.queueTimeoutSeconds or 30 -- 2425
				if not (type(queueTimeoutSeconds) == "number" and queueTimeoutSeconds >= 1 and queueTimeoutSeconds <= 300) then -- 2426
					return { -- 2426
						success = false, -- 2426
						code = "INVALID_QUEUE_TIMEOUT", -- 2426
						message = "queueTimeoutSeconds must be between 1 and 300" -- 2426
					} -- 2426
				end -- 2426
				local AgentEntryRunQueue = require("Agent.Tool.EntryRunQueue") -- 2427
				local AgentOperation = require("Agent.Tool.Operation") -- 2428
				local agentEntryRunQueue = AgentEntryRunQueue.sharedEntryRunQueue -- 2429
				local requestId = AgentOperation.createOperationId() -- 2430
				local enqueued = agentEntryRunQueue:enqueue(requestId) -- 2431
				if not enqueued.success then -- 2432
					return { -- 2432
						success = false, -- 2432
						code = "ENTRY_QUEUE_REJECTED", -- 2432
						message = enqueued.message -- 2432
					} -- 2432
				end -- 2432
				local queuedAt = App.runningTime -- 2433
				while not agentEntryRunQueue:tryAcquire(requestId) do -- 2434
					if App.runningTime - queuedAt >= queueTimeoutSeconds then -- 2435
						local state = agentEntryRunQueue:get(requestId) -- 2436
						agentEntryRunQueue:cancel(requestId) -- 2437
						return { -- 2439
							success = false, -- 2439
							code = "ENTRY_QUEUE_TIMEOUT", -- 2440
							message = "timed out waiting for the Dora entry runtime", -- 2441
							requestId = requestId, -- 2442
							queuePosition = state.position -- 2443
						} -- 2438
					end -- 2435
					sleep() -- 2444
				end -- 2434
				local queueWaitSeconds = App.runningTime - queuedAt -- 2445
				local _ <close> = setmetatable({ }, { -- 2446
					__close = function() -- 2446
						return agentEntryRunQueue:release(requestId) -- 2446
					end -- 2446
				}) -- 2446
				local AgentCommandPreview = require("Agent.Tool.CommandPreview") -- 2447
				local Entry = require("Script.Dev.Entry") -- 2448
				local preview = AgentCommandPreview.createPreviewGameInjection({ -- 2450
					workDir = projectRoot, -- 2450
					operationId = requestId, -- 2451
					print = function() end -- 2452
				}, Entry) -- 2449
				local result = preview({ -- 2454
					entry = entryFile, -- 2454
					captureAtSeconds = captureAtSeconds -- 2454
				}) -- 2454
				return { -- 2456
					success = result.success, -- 2456
					code = _anon_func_9(result), -- 2457
					message = result.message, -- 2458
					requestId = requestId, -- 2459
					queueWaitSeconds = queueWaitSeconds, -- 2460
					interruptedUserRun = result.interruptedUserRun, -- 2461
					files = result.files, -- 2462
					frames = result.frames -- 2463
				} -- 2455
			end -- 2420
		end -- 2420
	end -- 2420
	return { -- 2417
		success = false, -- 2417
		message = "invalid call" -- 2417
	} -- 2417
end) -- 2417
HttpServer:postSchedule("/agent/command", function(req) -- 2465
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
			local body = req.body -- 2468
			if body ~= nil then -- 2468
				local projectRoot = body.projectRoot -- 2469
				if not getProjectSourceRoot(projectRoot) then -- 2470
					return { -- 2470
						success = false, -- 2470
						code = "INVALID_PROJECT", -- 2470
						message = "projectRoot must be an existing absolute directory" -- 2470
					} -- 2470
				end -- 2470
				local AgentValidation = require("Agent.Tool.Validation") -- 2471
				local validated = AgentValidation.validateAgentToolInput("execute_command", body) -- 2472
				if not validated.success then -- 2473
					return { -- 2473
						success = false, -- 2473
						code = "INVALID_COMMAND", -- 2473
						message = validated.message -- 2473
					} -- 2473
				end -- 2473
				local input = validated.value -- 2474
				local AgentCommand = require("Agent.Tool.Command") -- 2475
				local result = nil -- 2476
				local failure = nil -- 2477
				local promise = AgentCommand.executeCommand({ -- 2479
					workDir = projectRoot, -- 2479
					mode = input.mode, -- 2480
					code = input.code, -- 2481
					command = input.command, -- 2482
					cwd = input.cwd, -- 2483
					timeoutSeconds = input.timeoutSeconds -- 2484
				}) -- 2478
				promise:addCallbacks((function(_, value) -- 2485
					result = value -- 2485
				end), (function(_, err) -- 2485
					failure = tostring(err) -- 2485
				end)) -- 2485
				wait(function() -- 2486
					return result ~= nil or failure ~= nil -- 2486
				end) -- 2486
				if failure then -- 2487
					return { -- 2487
						success = false, -- 2487
						code = "COMMAND_BRIDGE_FAILED", -- 2487
						message = failure -- 2487
					} -- 2487
				end -- 2487
				if not result.success then -- 2488
					result.code = "COMMAND_FAILED" -- 2489
				end -- 2488
				return result -- 2490
			end -- 2468
		end -- 2468
	end -- 2468
	return { -- 2465
		success = false, -- 2465
		code = "INVALID_COMMAND", -- 2465
		message = "invalid call" -- 2465
	} -- 2465
end) -- 2465
HttpServer:postSchedule("/stop", function() -- 2492
	local Entry = require("Script.Dev.Entry") -- 2493
	return { -- 2494
		success = Entry.stop() -- 2494
	} -- 2494
end) -- 2492
local minifyAsync -- 2496
minifyAsync = function(sourcePath, minifyPath) -- 2496
	if not Content:exist(sourcePath) then -- 2497
		return -- 2497
	end -- 2497
	local Entry = require("Script.Dev.Entry") -- 2498
	local errors = { } -- 2499
	local files = Entry.getAllFiles(sourcePath, { -- 2500
		"lua" -- 2500
	}, true) -- 2500
	do -- 2501
		local _accum_0 = { } -- 2501
		local _len_0 = 1 -- 2501
		for _index_0 = 1, #files do -- 2501
			local file = files[_index_0] -- 2501
			if file:sub(1, 1) ~= '.' then -- 2501
				_accum_0[_len_0] = file -- 2501
				_len_0 = _len_0 + 1 -- 2501
			end -- 2501
		end -- 2501
		files = _accum_0 -- 2501
	end -- 2501
	local paths -- 2502
	do -- 2502
		local _tbl_0 = { } -- 2502
		for _index_0 = 1, #files do -- 2502
			local file = files[_index_0] -- 2502
			_tbl_0[Path:getPath(file)] = true -- 2502
		end -- 2502
		paths = _tbl_0 -- 2502
	end -- 2502
	for path in pairs(paths) do -- 2503
		Content:mkdir(Path(minifyPath, path)) -- 2503
	end -- 2503
	local _ <close> = setmetatable({ }, { -- 2504
		__close = function() -- 2504
			package.loaded["luaminify.FormatMini"] = nil -- 2505
			package.loaded["luaminify.ParseLua"] = nil -- 2506
			package.loaded["luaminify.Scope"] = nil -- 2507
			package.loaded["luaminify.Util"] = nil -- 2508
		end -- 2504
	}) -- 2504
	local FormatMini -- 2509
	do -- 2509
		local _obj_0 = require("luaminify") -- 2509
		FormatMini = _obj_0.FormatMini -- 2509
	end -- 2509
	local fileCount = #files -- 2510
	local count = 0 -- 2511
	for _index_0 = 1, #files do -- 2512
		local file = files[_index_0] -- 2512
		thread(function() -- 2513
			local _ <close> = setmetatable({ }, { -- 2514
				__close = function() -- 2514
					count = count + 1 -- 2514
				end -- 2514
			}) -- 2514
			local input = Path(sourcePath, file) -- 2515
			local output = Path(minifyPath, Path:replaceExt(file, "lua")) -- 2516
			if Content:exist(input) then -- 2517
				local sourceCodes = Content:loadAsync(input) -- 2518
				local res, err = FormatMini(sourceCodes) -- 2519
				if res then -- 2520
					Content:saveAsync(output, res) -- 2521
					return print("Minify " .. tostring(file)) -- 2522
				else -- 2524
					errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\n" .. tostring(err) -- 2524
				end -- 2520
			else -- 2526
				errors[#errors + 1] = "Minify errors in " .. tostring(file) .. ".\nTarget file is not exist!" -- 2526
			end -- 2517
		end) -- 2513
		sleep() -- 2527
	end -- 2512
	wait(function() -- 2528
		return count == fileCount -- 2528
	end) -- 2528
	if #errors > 0 then -- 2529
		print(table.concat(errors, '\n')) -- 2530
	end -- 2529
	print("Obfuscation done.") -- 2531
	return files -- 2532
end -- 2496
local zipping = false -- 2534
HttpServer:postSchedule("/zip", function(req) -- 2535
	do -- 2536
		local _type_0 = type(req) -- 2536
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2536
		if _tab_0 then -- 2536
			local path -- 2536
			do -- 2536
				local _obj_0 = req.body -- 2536
				local _type_1 = type(_obj_0) -- 2536
				if "table" == _type_1 or "userdata" == _type_1 then -- 2536
					path = _obj_0.path -- 2536
				end -- 2536
			end -- 2536
			local zipFile -- 2536
			do -- 2536
				local _obj_0 = req.body -- 2536
				local _type_1 = type(_obj_0) -- 2536
				if "table" == _type_1 or "userdata" == _type_1 then -- 2536
					zipFile = _obj_0.zipFile -- 2536
				end -- 2536
			end -- 2536
			local obfuscated -- 2536
			do -- 2536
				local _obj_0 = req.body -- 2536
				local _type_1 = type(_obj_0) -- 2536
				if "table" == _type_1 or "userdata" == _type_1 then -- 2536
					obfuscated = _obj_0.obfuscated -- 2536
				end -- 2536
			end -- 2536
			if path ~= nil and zipFile ~= nil and obfuscated ~= nil then -- 2536
				if zipping then -- 2537
					goto failed -- 2537
				end -- 2537
				zipping = true -- 2538
				local _ <close> = setmetatable({ }, { -- 2539
					__close = function() -- 2539
						zipping = false -- 2539
					end -- 2539
				}) -- 2539
				if not Content:exist(path) then -- 2540
					goto failed -- 2540
				end -- 2540
				Content:mkdir(Path:getPath(zipFile)) -- 2541
				if obfuscated then -- 2542
					local scriptPath = Path(Content.writablePath, ".download", ".script") -- 2543
					local obfuscatedPath = Path(Content.writablePath, ".download", ".obfuscated") -- 2544
					local tempPath = Path(Content.writablePath, ".download", ".temp") -- 2545
					Content:remove(scriptPath) -- 2546
					Content:remove(obfuscatedPath) -- 2547
					Content:remove(tempPath) -- 2548
					Content:mkdir(scriptPath) -- 2549
					Content:mkdir(obfuscatedPath) -- 2550
					Content:mkdir(tempPath) -- 2551
					if not Content:copyAsync(path, tempPath) then -- 2552
						goto failed -- 2552
					end -- 2552
					local Entry = require("Script.Dev.Entry") -- 2553
					local luaFiles = minifyAsync(tempPath, obfuscatedPath) -- 2554
					local scriptFiles = Entry.getAllFiles(tempPath, { -- 2555
						"tl", -- 2555
						"yue", -- 2555
						"lua", -- 2555
						"ts", -- 2555
						"tsx", -- 2555
						"vs", -- 2555
						"bl", -- 2555
						"xml", -- 2555
						"wa", -- 2555
						"mod" -- 2555
					}, true) -- 2555
					for _index_0 = 1, #scriptFiles do -- 2556
						local file = scriptFiles[_index_0] -- 2556
						Content:remove(Path(tempPath, file)) -- 2557
					end -- 2556
					for _index_0 = 1, #luaFiles do -- 2558
						local file = luaFiles[_index_0] -- 2558
						Content:move(Path(obfuscatedPath, file), Path(tempPath, file)) -- 2559
					end -- 2558
					if not Content:zipAsync(tempPath, zipFile, function(file) -- 2560
						return not (file:match('^%.') or file:match("[\\/]%.")) -- 2561
					end) then -- 2560
						goto failed -- 2560
					end -- 2560
					return { -- 2562
						success = true -- 2562
					} -- 2562
				else -- 2564
					return { -- 2564
						success = Content:zipAsync(path, zipFile, function(file) -- 2564
							return not (file:match('^%.') or file:match("[\\/]%.")) -- 2565
						end) -- 2564
					} -- 2564
				end -- 2542
			end -- 2536
		end -- 2536
	end -- 2536
	::failed:: -- 2566
	return { -- 2535
		success = false -- 2535
	} -- 2535
end) -- 2535
HttpServer:postSchedule("/unzip", function(req) -- 2568
	do -- 2569
		local _type_0 = type(req) -- 2569
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2569
		if _tab_0 then -- 2569
			local zipFile -- 2569
			do -- 2569
				local _obj_0 = req.body -- 2569
				local _type_1 = type(_obj_0) -- 2569
				if "table" == _type_1 or "userdata" == _type_1 then -- 2569
					zipFile = _obj_0.zipFile -- 2569
				end -- 2569
			end -- 2569
			local path -- 2569
			do -- 2569
				local _obj_0 = req.body -- 2569
				local _type_1 = type(_obj_0) -- 2569
				if "table" == _type_1 or "userdata" == _type_1 then -- 2569
					path = _obj_0.path -- 2569
				end -- 2569
			end -- 2569
			if zipFile ~= nil and path ~= nil then -- 2569
				return { -- 2570
					success = Content:unzipAsync(zipFile, path, function(file) -- 2570
						return not (file:match('^%.') or file:match("[\\/]%.") or file:match("__MACOSX")) -- 2571
					end) -- 2570
				} -- 2570
			end -- 2569
		end -- 2569
	end -- 2569
	return { -- 2568
		success = false -- 2568
	} -- 2568
end) -- 2568
HttpServer:post("/editing-info", function(req) -- 2573
	local Entry = require("Script.Dev.Entry") -- 2574
	local config = Entry.getConfig() -- 2575
	local _type_0 = type(req) -- 2576
	local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2576
	local _match_0 = false -- 2576
	if _tab_0 then -- 2576
		local editingInfo -- 2576
		do -- 2576
			local _obj_0 = req.body -- 2576
			local _type_1 = type(_obj_0) -- 2576
			if "table" == _type_1 or "userdata" == _type_1 then -- 2576
				editingInfo = _obj_0.editingInfo -- 2576
			end -- 2576
		end -- 2576
		if editingInfo ~= nil then -- 2576
			_match_0 = true -- 2576
			config.editingInfo = editingInfo -- 2577
			return { -- 2578
				success = true -- 2578
			} -- 2578
		end -- 2576
	end -- 2576
	if not _match_0 then -- 2576
		if not (config.editingInfo ~= nil) then -- 2580
			local folder -- 2581
			if App.locale:match('^zh') then -- 2581
				folder = 'zh-Hans' -- 2581
			else -- 2581
				folder = 'en' -- 2581
			end -- 2581
			config.editingInfo = json.encode({ -- 2583
				index = 0, -- 2583
				files = { -- 2585
					{ -- 2586
						key = Path(Content.assetPath, 'Doc', folder, 'welcome.md'), -- 2586
						title = "welcome.md" -- 2587
					} -- 2585
				} -- 2584
			}) -- 2582
		end -- 2580
		return { -- 2591
			success = true, -- 2591
			editingInfo = config.editingInfo -- 2591
		} -- 2591
	end -- 2576
end) -- 2573
HttpServer:post("/command", function(req) -- 2593
	do -- 2594
		local _type_0 = type(req) -- 2594
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2594
		if _tab_0 then -- 2594
			local code -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					code = _obj_0.code -- 2594
				end -- 2594
			end -- 2594
			local log -- 2594
			do -- 2594
				local _obj_0 = req.body -- 2594
				local _type_1 = type(_obj_0) -- 2594
				if "table" == _type_1 or "userdata" == _type_1 then -- 2594
					log = _obj_0.log -- 2594
				end -- 2594
			end -- 2594
			if code ~= nil and log ~= nil then -- 2594
				emit("AppCommand", code, log) -- 2595
				return { -- 2596
					success = true -- 2596
				} -- 2596
			end -- 2594
		end -- 2594
	end -- 2594
	return { -- 2593
		success = false -- 2593
	} -- 2593
end) -- 2593
HttpServer:post("/log/save", function() -- 2598
	local folder = ".download" -- 2599
	local fullLogFile = "dora_full_logs.txt" -- 2600
	local fullFolder = Path(Content.writablePath, folder) -- 2601
	Content:mkdir(fullFolder) -- 2602
	local logPath = Path(fullFolder, fullLogFile) -- 2603
	if App:saveLog(logPath) then -- 2604
		return { -- 2605
			success = true, -- 2605
			path = Path(folder, fullLogFile) -- 2605
		} -- 2605
	end -- 2604
	return { -- 2598
		success = false -- 2598
	} -- 2598
end) -- 2598
local tailLines -- 2607
tailLines = function(text, count) -- 2607
	local lines = { } -- 2608
	text = text:gsub("\r\n", "\n") -- 2609
	for line in (text .. "\n"):gmatch("(.-)\n") do -- 2610
		lines[#lines + 1] = line -- 2611
	end -- 2610
	if #lines > 0 and lines[#lines] == "" and text:sub(#text) == "\n" then -- 2612
		table.remove(lines) -- 2613
	end -- 2612
	local start = math.max(1, #lines - count + 1) -- 2614
	local out = { } -- 2615
	for i = start, #lines do -- 2616
		out[#out + 1] = lines[i] -- 2617
	end -- 2616
	return table.concat(out, "\n") -- 2618
end -- 2607
HttpServer:post("/log", function(req) -- 2620
	local count = 100 -- 2621
	if req and req.body and req.body.count ~= nil then -- 2622
		count = req.body.count -- 2623
	end -- 2622
	if not (type(count) == "number" and count >= 1 and count == math.floor(count)) then -- 2624
		return { -- 2625
			success = false, -- 2625
			message = "count must be a positive integer" -- 2625
		} -- 2625
	end -- 2624
	local folder = ".download" -- 2626
	local fullLogFile = "dora_full_logs.txt" -- 2627
	local fullFolder = Path(Content.writablePath, folder) -- 2628
	Content:mkdir(fullFolder) -- 2629
	local logPath = Path(fullFolder, fullLogFile) -- 2630
	if App:saveLog(logPath) then -- 2631
		local text = Content:load(logPath) -- 2632
		if text then -- 2633
			return { -- 2634
				success = true, -- 2634
				log = tailLines(text, count) -- 2634
			} -- 2634
		else -- 2636
			return { -- 2636
				success = false, -- 2636
				message = "failed to read log" -- 2636
			} -- 2636
		end -- 2633
	else -- 2638
		return { -- 2638
			success = false, -- 2638
			message = "failed to save log" -- 2638
		} -- 2638
	end -- 2631
	return { -- 2620
		success = false -- 2620
	} -- 2620
end) -- 2620
HttpServer:post("/yarn/check", function(req) -- 2640
	local yarncompile = require("yarncompile") -- 2641
	do -- 2642
		local _type_0 = type(req) -- 2642
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2642
		if _tab_0 then -- 2642
			local code -- 2642
			do -- 2642
				local _obj_0 = req.body -- 2642
				local _type_1 = type(_obj_0) -- 2642
				if "table" == _type_1 or "userdata" == _type_1 then -- 2642
					code = _obj_0.code -- 2642
				end -- 2642
			end -- 2642
			if code ~= nil then -- 2642
				local jsonObject = json.decode(code) -- 2643
				if jsonObject then -- 2643
					local errors = { } -- 2644
					local _list_0 = jsonObject.nodes -- 2645
					for _index_0 = 1, #_list_0 do -- 2645
						local node = _list_0[_index_0] -- 2645
						local title, body = node.title, node.body -- 2646
						local luaCode, err = yarncompile(body) -- 2647
						if not luaCode then -- 2647
							errors[#errors + 1] = title .. ":" .. err -- 2648
						end -- 2647
					end -- 2645
					return { -- 2649
						success = true, -- 2649
						syntaxError = table.concat(errors, "\n\n") -- 2649
					} -- 2649
				end -- 2643
			end -- 2642
		end -- 2642
	end -- 2642
	return { -- 2640
		success = false -- 2640
	} -- 2640
end) -- 2640
HttpServer:post("/yarn/check-file", function(req) -- 2651
	local yarncompile = require("yarncompile") -- 2652
	do -- 2653
		local _type_0 = type(req) -- 2653
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2653
		if _tab_0 then -- 2653
			local code -- 2653
			do -- 2653
				local _obj_0 = req.body -- 2653
				local _type_1 = type(_obj_0) -- 2653
				if "table" == _type_1 or "userdata" == _type_1 then -- 2653
					code = _obj_0.code -- 2653
				end -- 2653
			end -- 2653
			if code ~= nil then -- 2653
				local res, _, err = yarncompile(code, true) -- 2654
				if not res then -- 2654
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 2655
					return { -- 2656
						success = false, -- 2656
						message = message, -- 2656
						line = line, -- 2656
						column = column, -- 2656
						node = node -- 2656
					} -- 2656
				end -- 2654
			end -- 2653
		end -- 2653
	end -- 2653
	return { -- 2651
		success = true -- 2651
	} -- 2651
end) -- 2651
getWaProjectDirFromFile = function(file) -- 2658
	local current -- 2659
	if Content:isdir(file) then -- 2659
		current = file -- 2659
	else -- 2659
		current = Path:getPath(file) -- 2659
	end -- 2659
	if current == "" then -- 2660
		return nil -- 2660
	end -- 2660
	repeat -- 2661
		local modPath = Path(current, "wa.mod") -- 2662
		if Content:exist(modPath) then -- 2663
			return current, modPath -- 2664
		end -- 2663
		local parent = Path:getPath(current) -- 2665
		if parent == "" or parent == current then -- 2666
			break -- 2666
		end -- 2666
		current = parent -- 2667
	until false -- 2661
	return nil -- 2669
end -- 2658
HttpServer:postSchedule("/wa/update_dora", function(req) -- 2671
	do -- 2672
		local _type_0 = type(req) -- 2672
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2672
		if _tab_0 then -- 2672
			local path -- 2672
			do -- 2672
				local _obj_0 = req.body -- 2672
				local _type_1 = type(_obj_0) -- 2672
				if "table" == _type_1 or "userdata" == _type_1 then -- 2672
					path = _obj_0.path -- 2672
				end -- 2672
			end -- 2672
			if path ~= nil then -- 2672
				local projDir = getWaProjectDirFromFile(path) -- 2673
				if projDir then -- 2673
					local sourceDoraPath = Path(Content.assetPath, "dora-wa", "vendor", "dora") -- 2674
					if not Content:exist(sourceDoraPath) then -- 2675
						return { -- 2676
							success = false, -- 2676
							message = "missing dora template" -- 2676
						} -- 2676
					end -- 2675
					local targetVendorPath = Path(projDir, "vendor") -- 2677
					local targetDoraPath = Path(targetVendorPath, "dora") -- 2678
					if not Content:exist(targetVendorPath) then -- 2679
						if not Content:mkdir(targetVendorPath) then -- 2680
							return { -- 2681
								success = false, -- 2681
								message = "failed to create vendor folder" -- 2681
							} -- 2681
						end -- 2680
					elseif not Content:isdir(targetVendorPath) then -- 2682
						return { -- 2683
							success = false, -- 2683
							message = "vendor path is not a folder" -- 2683
						} -- 2683
					end -- 2679
					if Content:exist(targetDoraPath) then -- 2684
						if not Content:remove(targetDoraPath) then -- 2685
							return { -- 2686
								success = false, -- 2686
								message = "failed to remove old dora" -- 2686
							} -- 2686
						end -- 2685
					end -- 2684
					if not Content:copyAsync(sourceDoraPath, targetDoraPath) then -- 2687
						return { -- 2688
							success = false, -- 2688
							message = "failed to copy dora" -- 2688
						} -- 2688
					end -- 2687
					return { -- 2689
						success = true -- 2689
					} -- 2689
				else -- 2691
					return { -- 2691
						success = false, -- 2691
						message = 'Wa file needs a project' -- 2691
					} -- 2691
				end -- 2673
			end -- 2672
		end -- 2672
	end -- 2672
	return { -- 2671
		success = false, -- 2671
		message = "invalid call" -- 2671
	} -- 2671
end) -- 2671
HttpServer:postSchedule("/wa/build", function(req) -- 2693
	do -- 2694
		local _type_0 = type(req) -- 2694
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2694
		if _tab_0 then -- 2694
			local path -- 2694
			do -- 2694
				local _obj_0 = req.body -- 2694
				local _type_1 = type(_obj_0) -- 2694
				if "table" == _type_1 or "userdata" == _type_1 then -- 2694
					path = _obj_0.path -- 2694
				end -- 2694
			end -- 2694
			if path ~= nil then -- 2694
				local projDir = getWaProjectDirFromFile(path) -- 2695
				if projDir then -- 2695
					local message = Wasm:buildWaAsync(projDir) -- 2696
					if message == "" then -- 2697
						return { -- 2698
							success = true -- 2698
						} -- 2698
					else -- 2700
						return { -- 2700
							success = false, -- 2700
							message = message -- 2700
						} -- 2700
					end -- 2697
				else -- 2702
					return { -- 2702
						success = false, -- 2702
						message = 'Wa file needs a project' -- 2702
					} -- 2702
				end -- 2695
			end -- 2694
		end -- 2694
	end -- 2694
	return { -- 2703
		success = false, -- 2703
		message = 'failed to build' -- 2703
	} -- 2703
end) -- 2693
HttpServer:postSchedule("/wa/format", function(req) -- 2705
	do -- 2706
		local _type_0 = type(req) -- 2706
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2706
		if _tab_0 then -- 2706
			local file -- 2706
			do -- 2706
				local _obj_0 = req.body -- 2706
				local _type_1 = type(_obj_0) -- 2706
				if "table" == _type_1 or "userdata" == _type_1 then -- 2706
					file = _obj_0.file -- 2706
				end -- 2706
			end -- 2706
			if file ~= nil then -- 2706
				local code = Wasm:formatWaAsync(file) -- 2707
				if code == "" then -- 2708
					return { -- 2709
						success = false -- 2709
					} -- 2709
				else -- 2711
					return { -- 2711
						success = true, -- 2711
						code = code -- 2711
					} -- 2711
				end -- 2708
			end -- 2706
		end -- 2706
	end -- 2706
	return { -- 2712
		success = false -- 2712
	} -- 2712
end) -- 2705
HttpServer:postSchedule("/wa/create", function(req) -- 2714
	do -- 2715
		local _type_0 = type(req) -- 2715
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2715
		if _tab_0 then -- 2715
			local path -- 2715
			do -- 2715
				local _obj_0 = req.body -- 2715
				local _type_1 = type(_obj_0) -- 2715
				if "table" == _type_1 or "userdata" == _type_1 then -- 2715
					path = _obj_0.path -- 2715
				end -- 2715
			end -- 2715
			if path ~= nil then -- 2715
				if not Content:exist(Path:getPath(path)) then -- 2716
					return { -- 2717
						success = false, -- 2717
						message = "target path not existed" -- 2717
					} -- 2717
				end -- 2716
				if Content:exist(path) then -- 2718
					return { -- 2719
						success = false, -- 2719
						message = "target project folder existed" -- 2719
					} -- 2719
				end -- 2718
				local srcPath = Path(Content.assetPath, "dora-wa", "src") -- 2720
				local vendorPath = Path(Content.assetPath, "dora-wa", "vendor") -- 2721
				local modPath = Path(Content.assetPath, "dora-wa", "wa.mod") -- 2722
				if not Content:exist(srcPath) or not Content:exist(vendorPath) or not Content:exist(modPath) then -- 2723
					return { -- 2726
						success = false, -- 2726
						message = "missing template project" -- 2726
					} -- 2726
				end -- 2723
				if not Content:mkdir(path) then -- 2727
					return { -- 2728
						success = false, -- 2728
						message = "failed to create project folder" -- 2728
					} -- 2728
				end -- 2727
				if not Content:copyAsync(srcPath, Path(path, "src")) then -- 2729
					Content:remove(path) -- 2730
					return { -- 2731
						success = false, -- 2731
						message = "failed to copy template" -- 2731
					} -- 2731
				end -- 2729
				if not Content:copyAsync(vendorPath, Path(path, "vendor")) then -- 2732
					Content:remove(path) -- 2733
					return { -- 2734
						success = false, -- 2734
						message = "failed to copy template" -- 2734
					} -- 2734
				end -- 2732
				if not Content:copyAsync(modPath, Path(path, "wa.mod")) then -- 2735
					Content:remove(path) -- 2736
					return { -- 2737
						success = false, -- 2737
						message = "failed to copy template" -- 2737
					} -- 2737
				end -- 2735
				return { -- 2738
					success = true -- 2738
				} -- 2738
			end -- 2715
		end -- 2715
	end -- 2715
	return { -- 2714
		success = false, -- 2714
		message = "invalid call" -- 2714
	} -- 2714
end) -- 2714
local tsSnapshotGlobs = { -- 2741
	"**/*.ts", -- 2741
	"**/*.tsx", -- 2742
	"**/*.lua", -- 2743
	"!**/.*/**", -- 2744
	"!**/node_modules/**", -- 2745
	"!**/CMakeFiles/**" -- 2746
} -- 2740
local compilerDeclarationRoot -- 2748
compilerDeclarationRoot = function() -- 2748
	local locale -- 2749
	if App.locale:match('^zh') then -- 2749
		locale = 'zh-Hans' -- 2749
	else -- 2749
		locale = 'en' -- 2749
	end -- 2749
	return Path(Content.assetPath, "Script", "Lib", "Dora", locale) -- 2750
end -- 2748
local compilerDefaultLib -- 2752
compilerDefaultLib = function() -- 2752
	return Path(compilerDeclarationRoot(), "Dora.d.ts") -- 2752
end -- 2752
local _anon_func_10 = function(file) -- 2789
	local _val_0 = Path:getExt(file) -- 2789
	return "ts" == _val_0 or "tsx" == _val_0 -- 2789
end -- 2789
local collectTSVirtualFiles -- 2754
collectTSVirtualFiles = function(sourceRoot) -- 2754
	local files = { } -- 2755
	local seen = { } -- 2756
	local loaded = { } -- 2757
	local sliceStarted = App.runningTime -- 2760
	local addFile -- 2761
	addFile = function(file, moduleName, virtualFile) -- 2761
		if moduleName == nil then -- 2761
			moduleName = nil -- 2761
		end -- 2761
		if virtualFile == nil then -- 2761
			virtualFile = nil -- 2761
		end -- 2761
		local targetFile = virtualFile or file -- 2762
		do -- 2763
			local entry = seen[targetFile] -- 2763
			if entry then -- 2763
				if moduleName and moduleName ~= "" then -- 2764
					entry.moduleName = moduleName -- 2764
				end -- 2764
				return -- 2765
			end -- 2763
		end -- 2763
		if App.runningTime - sliceStarted >= 0.004 then -- 2766
			sleep() -- 2767
			sliceStarted = App.runningTime -- 2768
		end -- 2766
		if loaded[file] == nil then -- 2769
			loaded[file] = Content:load(file) or false -- 2770
		end -- 2769
		local content = loaded[file] -- 2771
		if content then -- 2771
			local entry = { -- 2772
				file = targetFile, -- 2772
				content = content -- 2772
			} -- 2772
			if virtualFile and Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2773
				entry.sourcePath = file -- 2773
			end -- 2773
			if moduleName and moduleName ~= "" then -- 2774
				entry.moduleName = moduleName -- 2774
			end -- 2774
			seen[targetFile] = entry -- 2775
			files[#files + 1] = entry -- 2776
		end -- 2771
	end -- 2761
	if sourceRoot and Content:exist(sourceRoot) and Content:isdir(sourceRoot) then -- 2777
		local builtinScriptRoot = Path(Content.assetPath, "Script") -- 2778
		local builtinPrefix -- 2780
		if relativeToRoot(sourceRoot, builtinScriptRoot) == "" then -- 2780
			builtinPrefix = "Script/" -- 2781
		elseif relativeToRoot(sourceRoot, Content.assetPath) == "" then -- 2782
			builtinPrefix = "" -- 2783
		else -- 2785
			builtinPrefix = nil -- 2785
		end -- 2780
		local _list_0 = Content:glob(sourceRoot, tsSnapshotGlobs, nil, false) -- 2786
		for _index_0 = 1, #_list_0 do -- 2786
			local subFile = _list_0[_index_0] -- 2786
			local file = Path(sourceRoot, subFile) -- 2787
			local moduleName = nil -- 2788
			if builtinPrefix and _anon_func_10(file) and Path:getExt(Path:getName(file)) ~= "d" then -- 2789
				local relative = relativeToRoot(file, builtinScriptRoot) -- 2790
				if relative then -- 2790
					moduleName = (builtinPrefix .. Path:replaceExt(relative, "")):gsub("\\", "/") -- 2791
				end -- 2790
			end -- 2789
			addFile(file, moduleName) -- 2792
		end -- 2786
		local libraryRoot = Path(Content.assetPath, "Script", "Lib") -- 2793
		if Content:isdir(libraryRoot) then -- 2794
			local _list_1 = Content:glob(libraryRoot, tsSnapshotGlobs, nil, false) -- 2795
			for _index_0 = 1, #_list_1 do -- 2795
				local subFile = _list_1[_index_0] -- 2795
				addFile(Path(libraryRoot, subFile), nil, Path(sourceRoot, subFile)) -- 2796
			end -- 2795
		end -- 2794
	end -- 2777
	local _list_0 = { -- 2797
		"Dev", -- 2797
		"Tools" -- 2797
	} -- 2797
	for _index_0 = 1, #_list_0 do -- 2797
		local namespace = _list_0[_index_0] -- 2797
		local builtinRoot = Path(Content.assetPath, "Script", namespace) -- 2798
		if Content:isdir(builtinRoot) then -- 2799
			local _list_1 = Content:glob(builtinRoot, tsSnapshotGlobs, nil, false) -- 2800
			for _index_1 = 1, #_list_1 do -- 2800
				local subFile = _list_1[_index_1] -- 2800
				local file = Path(builtinRoot, subFile) -- 2801
				addFile(file, nil, Path(sourceRoot, namespace, subFile)) -- 2802
				addFile(file, nil, Path(sourceRoot, "Script", namespace, subFile)) -- 2803
			end -- 2800
		end -- 2799
	end -- 2797
	local declarationRoot = compilerDeclarationRoot() -- 2804
	local _list_1 = Content:getFiles(declarationRoot) -- 2805
	for _index_0 = 1, #_list_1 do -- 2805
		local file = _list_1[_index_0] -- 2805
		if Path:getExt(file) == "ts" and Path:getExt(Path:getName(file)) == "d" then -- 2806
			local fullPath = Path(declarationRoot, file) -- 2807
			local moduleName = Path:getName(Path:getName(file)) -- 2808
			addFile(fullPath, moduleName) -- 2809
		end -- 2806
	end -- 2805
	local lualibBundle = Path(Content.assetPath, "Script", "Lib", "lualib_bundle.lua") -- 2810
	local lualibBundleTarget -- 2811
	if sourceRoot then -- 2811
		lualibBundleTarget = Path(sourceRoot, "lualib_bundle.lua") -- 2811
	else -- 2811
		lualibBundleTarget = "lualib_bundle.lua" -- 2811
	end -- 2811
	addFile(lualibBundle, nil, lualibBundleTarget) -- 2812
	local lualibRoot = Path(Content.assetPath, "Script", "Lib", "lualib") -- 2813
	local _list_2 = Content:getFiles(lualibRoot) -- 2814
	for _index_0 = 1, #_list_2 do -- 2814
		local file = _list_2[_index_0] -- 2814
		if Path:getExt(file) == "lua" then -- 2815
			local virtualFile -- 2816
			if sourceRoot then -- 2816
				virtualFile = Path(sourceRoot, "lualib", file) -- 2816
			else -- 2816
				virtualFile = Path("lualib", file) -- 2816
			end -- 2816
			addFile(Path(lualibRoot, file), nil, virtualFile) -- 2817
		end -- 2815
	end -- 2814
	return files -- 2818
end -- 2754
local supportsCompilerWebView -- 2820
supportsCompilerWebView = function() -- 2820
	local _val_0 = App.platform -- 2820
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 2820
end -- 2820
local projectCompilerScriptRoot -- 2821
projectCompilerScriptRoot = function(sourceRoot) -- 2821
	if not (sourceRoot and not relativeToRoot(sourceRoot, Content.assetPath)) then -- 2822
		return nil -- 2822
	end -- 2822
	return GetProjectScriptRoot(sourceRoot) -- 2823
end -- 2821
local _anon_func_11 = function(file) -- 2827
	local _val_0 = Path:getExt(file) -- 2827
	return "ts" == _val_0 or "tsx" == _val_0 -- 2827
end -- 2827
HttpServer:postSchedule("/ts/snapshot", function(req) -- 2825
	do -- 2826
		local _type_0 = type(req) -- 2826
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2826
		if _tab_0 then -- 2826
			local file -- 2826
			do -- 2826
				local _obj_0 = req.body -- 2826
				local _type_1 = type(_obj_0) -- 2826
				if "table" == _type_1 or "userdata" == _type_1 then -- 2826
					file = _obj_0.file -- 2826
				end -- 2826
			end -- 2826
			if file ~= nil then -- 2826
				if not (type(file) == "string" and Content:isAbsolutePath(file) and _anon_func_11(file)) then -- 2827
					return invalidArguments -- 2827
				end -- 2827
				file = Path(Path:getPath(file), Path:getFilename(file)) -- 2828
				local snapshotRoot = getProjectDirFromFile(file) or Path:getPath(file) -- 2829
				if not (relativeToRoot(snapshotRoot, Content.writablePath) or relativeToRoot(snapshotRoot, Content.assetPath)) then -- 2830
					return invalidArguments -- 2830
				end -- 2830
				return { -- 2832
					success = true, -- 2832
					projectRoot = snapshotRoot, -- 2833
					projectScriptRoot = projectCompilerScriptRoot(snapshotRoot), -- 2834
					files = collectTSVirtualFiles(snapshotRoot), -- 2835
					assetPath = Content.assetPath, -- 2836
					defaultLibFileName = compilerDefaultLib() -- 2837
				} -- 2831
			end -- 2826
		end -- 2826
	end -- 2826
	return invalidArguments -- 2825
end) -- 2825
local webIDECompilerReady = false -- 2839
local webIDEConnectionGeneration = 0 -- 2840
local tsProbeId = 0 -- 2841
local probeWebIDECompiler -- 2843
probeWebIDECompiler = function(isCancelled) -- 2843
	if HttpServer.wsConnectionCount == 0 then -- 2844
		return false -- 2844
	end -- 2844
	tsProbeId = tsProbeId + 1 -- 2845
	local requestId = "compiler-probe-" .. tostring(tsProbeId) -- 2846
	local generation = webIDEConnectionGeneration -- 2847
	local done, ready = false, false -- 2848
	local responses, expectedResponses = 0, HttpServer.wsConnectionCount -- 2849
	local listener = Node() -- 2850
	listener:gslot("AppWS", function(event) -- 2851
		if event.type == "Receive" then -- 2852
			local res = json.decode(event.msg) -- 2853
			if res then -- 2853
				if res.name == "TranspileTSProbe" and res.id == requestId then -- 2854
					responses = responses + 1 -- 2855
					ready = ready or (res.success == true and res.httpSnapshot == true) -- 2856
					done = ready or responses >= expectedResponses -- 2857
				end -- 2854
			end -- 2853
		end -- 2852
	end) -- 2851
	emit("AppWS", "Send", json.encode({ -- 2858
		name = "TranspileTSProbe", -- 2858
		id = requestId -- 2858
	})) -- 2858
	local deadline = App.runningTime + 5 -- 2859
	wait(function() -- 2860
		return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2860
	end) -- 2860
	listener:removeFromParent() -- 2861
	ready = ready and HttpServer.wsConnectionCount > 0 -- 2862
	if generation == webIDEConnectionGeneration then -- 2863
		webIDECompilerReady = ready -- 2863
	end -- 2863
	return ready -- 2864
end -- 2843
local compilerConnectionListener = Node() -- 2866
compilerConnectionListener:addTo(Director.systemUI) -- 2868
local _anon_func_12 = function(event) -- 2870
	local _val_0 = event.type -- 2870
	return "Open" == _val_0 or "Close" == _val_0 -- 2870
end -- 2870
compilerConnectionListener:gslot("AppWS", function(event) -- 2869
	if _anon_func_12(event) then -- 2870
		webIDEConnectionGeneration = webIDEConnectionGeneration + 1 -- 2871
		webIDECompilerReady = false -- 2872
		if HttpServer.wsConnectionCount > 0 then -- 2873
			return thread(function() -- 2874
				return probeWebIDECompiler() -- 2874
			end) -- 2874
		end -- 2873
	end -- 2870
end) -- 2869
local _anon_func_13 = function(res) -- 2942
	if res.success then -- 2942
		return "tool" -- 2942
	else -- 2942
		return res.failureKind -- 2942
	end -- 2942
end -- 2942
local transpileTSFileWithWebIDE -- 2876
do -- 2876
	local tsBuildRequestId = 0 -- 2877
	local webIDECompilerJobs = { } -- 2878
	local snapshotIds = setmetatable({ }, { -- 2879
		__mode = "k" -- 2879
	}) -- 2879
	local previousSnapshot = nil -- 2880
	local packFiles -- 2881
	packFiles = function(files, base) -- 2881
		local contents, contentIds, entries = { }, { }, { } -- 2882
		for _index_0 = 1, #files do -- 2883
			local entry = files[_index_0] -- 2883
			local file, content, moduleName, sourcePath = entry.file, entry.content, entry.moduleName, entry.sourcePath -- 2884
			if base and base[file] == content then -- 2885
				entries[#entries + 1] = { -- 2886
					file = file, -- 2886
					moduleName = moduleName, -- 2886
					sourcePath = sourcePath, -- 2886
					unchanged = true -- 2886
				} -- 2886
				goto _continue_0 -- 2887
			end -- 2885
			local index = contentIds[content] -- 2888
			if not index then -- 2889
				index = #contents + 1 -- 2890
				contents[index] = content -- 2891
				contentIds[content] = index -- 2892
			end -- 2889
			entries[#entries + 1] = { -- 2893
				file = file, -- 2893
				moduleName = moduleName, -- 2893
				sourcePath = sourcePath, -- 2893
				index = index -- 2893
			} -- 2893
			::_continue_0:: -- 2884
		end -- 2883
		return { -- 2894
			contents = contents, -- 2894
			entries = entries -- 2894
		} -- 2894
	end -- 2881
	HttpServer:post("/ts/compiler-job", function(req) -- 2896
		do -- 2897
			local _type_0 = type(req) -- 2897
			local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2897
			if _tab_0 then -- 2897
				local id -- 2897
				do -- 2897
					local _obj_0 = req.body -- 2897
					local _type_1 = type(_obj_0) -- 2897
					if "table" == _type_1 or "userdata" == _type_1 then -- 2897
						id = _obj_0.id -- 2897
					end -- 2897
				end -- 2897
				if id ~= nil then -- 2897
					local job = type(id) == "string" and webIDECompilerJobs[id] -- 2898
					if job then -- 2898
						if not (req.body.packed == true) then -- 2899
							return job -- 2899
						end -- 2899
						local response = { } -- 2900
						for key, value in pairs(job) do -- 2901
							if not (key == "files") then -- 2902
								response[key] = value -- 2902
							end -- 2902
						end -- 2901
						local base = nil -- 2903
						if previousSnapshot and req.body.previous == previousSnapshot.id and job.projectRoot == previousSnapshot.root then -- 2904
							base = previousSnapshot -- 2905
						end -- 2904
						response.packedFiles = packFiles(job.files, base and base.files) -- 2906
						response.packedFiles.baseId = base and base.id -- 2907
						local byPath = { } -- 2908
						local _list_0 = job.files -- 2909
						for _index_0 = 1, #_list_0 do -- 2909
							local entry = _list_0[_index_0] -- 2909
							byPath[entry.file] = entry.content -- 2910
						end -- 2909
						previousSnapshot = { -- 2911
							id = snapshotIds[job.files], -- 2911
							root = job.projectRoot, -- 2911
							files = byPath -- 2911
						} -- 2911
						return response -- 2912
					end -- 2898
				end -- 2897
			end -- 2897
		end -- 2897
		return { -- 2896
			success = false, -- 2896
			message = "TypeScript compiler job expired" -- 2896
		} -- 2896
	end) -- 2896
	transpileTSFileWithWebIDE = function(file, content, sourceRoot, files, isCancelled) -- 2913
		if not probeWebIDECompiler(isCancelled) then -- 2914
			if isCancelled and isCancelled() then -- 2915
				return { -- 2916
					success = false, -- 2916
					file = file, -- 2916
					message = "build canceled", -- 2916
					interrupted = true -- 2916
				} -- 2916
			end -- 2915
			return { -- 2917
				success = false, -- 2917
				file = file, -- 2917
				message = "Web IDE TypeScript compiler is not ready; reload the IDE and retry", -- 2917
				failureKind = "tool" -- 2917
			} -- 2917
		end -- 2914
		tsBuildRequestId = tsBuildRequestId + 1 -- 2918
		local requestId = "server-build-" .. tostring(tsBuildRequestId) -- 2919
		snapshotIds[files] = snapshotIds[files] or requestId -- 2920
		local done = false -- 2921
		local result = nil -- 2922
		local phase = "receiving the source snapshot" -- 2923
		local deadline = App.runningTime + 90 -- 2924
		webIDECompilerJobs[requestId] = { -- 2925
			success = true, -- 2925
			file = file, -- 2925
			content = content, -- 2925
			projectRoot = sourceRoot, -- 2925
			projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 2925
			files = files, -- 2925
			assetPath = Content.assetPath, -- 2925
			defaultLibFileName = compilerDefaultLib() -- 2925
		} -- 2925
		local _ <close> = setmetatable({ }, { -- 2926
			__close = function() -- 2926
				webIDECompilerJobs[requestId] = nil -- 2926
			end -- 2926
		}) -- 2926
		local listener = Node() -- 2927
		listener:gslot("AppWS", function(event) -- 2928
			if event.type == "Receive" then -- 2929
				local res = json.decode(event.msg) -- 2930
				if res then -- 2930
					if res.id == requestId and res.name == "TranspileTSStarted" and phase == "receiving the source snapshot" then -- 2931
						phase = "compiling TypeScript" -- 2932
						deadline = App.runningTime + 30 -- 2933
					end -- 2931
					if not done and res.name == "TranspileTS" and res.id == requestId then -- 2934
						if res.success and type(res.luaCode) == "string" and res.luaCode:match("%S") then -- 2935
							local luaFile = Path:replaceExt(file, "lua") -- 2936
							if Content:save(luaFile, res.luaCode) then -- 2937
								result = { -- 2938
									success = true, -- 2938
									file = file -- 2938
								} -- 2938
							else -- 2940
								result = { -- 2940
									success = false, -- 2940
									file = file, -- 2940
									message = "failed to save " .. tostring(luaFile) -- 2940
								} -- 2940
							end -- 2937
						else -- 2942
							result = { -- 2942
								success = false, -- 2942
								file = file, -- 2942
								message = res.message or "Compiler returned no Lua output", -- 2942
								failureKind = _anon_func_13(res) -- 2942
							} -- 2942
						end -- 2935
						done = true -- 2943
					end -- 2934
				end -- 2930
			end -- 2929
		end) -- 2928
		emit("AppWS", "Send", json.encode({ -- 2944
			name = "TranspileTS", -- 2944
			id = requestId, -- 2944
			snapshotViaHttp = true, -- 2944
			snapshotId = snapshotIds[files], -- 2944
			file = file -- 2944
		})) -- 2944
		wait(function() -- 2945
			return done or HttpServer.wsConnectionCount == 0 or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 2945
		end) -- 2945
		listener:removeFromParent() -- 2946
		if not done then -- 2947
			webIDECompilerReady = false -- 2948
			if isCancelled and isCancelled() then -- 2949
				return { -- 2950
					success = false, -- 2950
					file = file, -- 2950
					message = "build canceled", -- 2950
					interrupted = true -- 2950
				} -- 2950
			end -- 2949
			local message -- 2951
			if HttpServer.wsConnectionCount == 0 then -- 2951
				message = "Web IDE disconnected during TypeScript build" -- 2952
			else -- 2954
				message = "Web IDE TypeScript build timed out while " .. tostring(phase) -- 2954
			end -- 2951
			return { -- 2955
				success = false, -- 2955
				file = file, -- 2955
				message = message, -- 2955
				failureKind = "tool" -- 2955
			} -- 2955
		end -- 2947
		return result -- 2956
	end -- 2913
end -- 2876
local compilerReadyTimeout <const> = 15 -- 2958
local compilerBuildTimeout <const> = 30 -- 2959
local compilerIdleCloseSeconds <const> = 8 -- 2960
local compilerReady = false -- 2961
local compilerRequested = false -- 2962
local compilerFailure = nil -- 2963
local compilerUsers = 0 -- 2964
local compilerCloseGeneration = 0 -- 2965
local compilerJobId = 0 -- 2966
local compilerJobs = { } -- 2967
local compilerResults = { } -- 2968
local compilerInFlight = { } -- 2969
HttpServer:post("/compiler/ready", function() -- 2971
	if not compilerRequested then -- 2972
		return { -- 2972
			success = false -- 2972
		} -- 2972
	end -- 2972
	compilerReady = true -- 2973
	return { -- 2974
		success = true -- 2974
	} -- 2974
end) -- 2971
HttpServer:post("/compiler/failure", function(req) -- 2976
	if not compilerRequested then -- 2977
		return { -- 2977
			success = false -- 2977
		} -- 2977
	end -- 2977
	do -- 2978
		local _type_0 = type(req) -- 2978
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2978
		if _tab_0 then -- 2978
			local message -- 2978
			do -- 2978
				local _obj_0 = req.body -- 2978
				local _type_1 = type(_obj_0) -- 2978
				if "table" == _type_1 or "userdata" == _type_1 then -- 2978
					message = _obj_0.message -- 2978
				end -- 2978
			end -- 2978
			if message ~= nil then -- 2978
				if type(message) == "string" then -- 2979
					compilerFailure = message -- 2980
					compilerReady = false -- 2981
					return { -- 2982
						success = true -- 2982
					} -- 2982
				end -- 2979
			end -- 2978
		end -- 2978
	end -- 2978
	return { -- 2976
		success = false -- 2976
	} -- 2976
end) -- 2976
HttpServer:postSchedule("/compiler/poll", function() -- 2984
	if not compilerRequested then -- 2985
		return { -- 2985
			success = false -- 2985
		} -- 2985
	end -- 2985
	compilerReady = true -- 2986
	local deadline = App.runningTime + 5 -- 2987
	wait(function() -- 2988
		return #compilerJobs > 0 or not compilerRequested or compilerFailure or App.runningTime >= deadline -- 2988
	end) -- 2988
	if not (compilerRequested and not compilerFailure) then -- 2989
		return { -- 2989
			success = false -- 2989
		} -- 2989
	end -- 2989
	local job = table.remove(compilerJobs, 1) -- 2990
	if job then -- 2991
		compilerInFlight[job.id] = true -- 2992
	end -- 2991
	return { -- 2993
		success = true, -- 2993
		job = job -- 2993
	} -- 2993
end) -- 2984
HttpServer:post("/compiler/result", function(req) -- 2995
	do -- 2996
		local _type_0 = type(req) -- 2996
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 2996
		if _tab_0 then -- 2996
			local body = req.body -- 2996
			if body ~= nil then -- 2996
				local id = body.id -- 2997
				if not (id and compilerInFlight[id]) then -- 2998
					return { -- 2998
						success = false, -- 2998
						message = "invalid compiler job" -- 2998
					} -- 2998
				end -- 2998
				compilerInFlight[id] = nil -- 2999
				compilerResults[id] = body -- 3000
				return { -- 3001
					success = true -- 3001
				} -- 3001
			end -- 2996
		end -- 2996
	end -- 2996
	return { -- 2995
		success = false -- 2995
	} -- 2995
end) -- 2995
local acquireCompiler -- 3003
acquireCompiler = function() -- 3003
	compilerUsers = compilerUsers + 1 -- 3004
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3005
	if not compilerRequested then -- 3006
		compilerRequested = true -- 3007
		compilerReady = false -- 3008
		compilerFailure = nil -- 3009
		return emit("AppWebView", "/compiler.html", true) -- 3010
	end -- 3006
end -- 3003
local releaseCompiler -- 3012
releaseCompiler = function() -- 3012
	compilerUsers = math.max(compilerUsers - 1, 0) -- 3013
	compilerCloseGeneration = compilerCloseGeneration + 1 -- 3014
	if not (compilerUsers == 0) then -- 3015
		return -- 3015
	end -- 3015
	local closeGeneration = compilerCloseGeneration -- 3016
	return thread(function() -- 3017
		local closeDeadline = App.runningTime + compilerIdleCloseSeconds -- 3018
		wait(function() -- 3019
			return compilerUsers > 0 or compilerCloseGeneration ~= closeGeneration or webIDECompilerReady or compilerFailure or App.runningTime >= closeDeadline -- 3020
		end) -- 3019
		if compilerUsers == 0 and compilerCloseGeneration == closeGeneration and compilerRequested then -- 3025
			compilerRequested = false -- 3026
			compilerReady = false -- 3027
			return emit("AppWebView", "/compiler.html", false) -- 3028
		end -- 3025
	end) -- 3017
end -- 3012
local removeCompilerJob -- 3030
removeCompilerJob = function(id) -- 3030
	for index = #compilerJobs, 1, -1 do -- 3031
		if compilerJobs[index].id == id then -- 3032
			table.remove(compilerJobs, index) -- 3033
		end -- 3032
	end -- 3031
	compilerInFlight[id] = nil -- 3034
	compilerResults[id] = nil -- 3035
end -- 3030
local transpileTSFileWithCompiler -- 3037
transpileTSFileWithCompiler = function(file, content, sourceRoot, files, isCancelled) -- 3037
	acquireCompiler() -- 3038
	local readyDeadline = App.runningTime + compilerReadyTimeout -- 3039
	wait(function() -- 3040
		return compilerReady or compilerFailure or App.runningTime >= readyDeadline or (isCancelled and isCancelled()) -- 3040
	end) -- 3040
	if not compilerReady then -- 3041
		releaseCompiler() -- 3042
		if isCancelled and isCancelled() then -- 3043
			return { -- 3044
				success = false, -- 3044
				file = file, -- 3044
				message = "build canceled", -- 3044
				interrupted = true -- 3044
			} -- 3044
		end -- 3043
		return { -- 3045
			success = false, -- 3045
			file = file, -- 3045
			message = compilerFailure or "TypeScript compiler WebView is not ready", -- 3045
			failureKind = "tool" -- 3045
		} -- 3045
	end -- 3041
	compilerJobId = compilerJobId + 1 -- 3046
	local jobId = compilerJobId -- 3047
	compilerJobs[#compilerJobs + 1] = { -- 3049
		id = jobId, -- 3049
		file = file, -- 3050
		content = content, -- 3051
		projectRoot = sourceRoot, -- 3052
		projectScriptRoot = projectCompilerScriptRoot(sourceRoot), -- 3053
		files = files, -- 3054
		assetPath = Content.assetPath, -- 3055
		defaultLibFileName = compilerDefaultLib() -- 3056
	} -- 3048
	local deadline = App.runningTime + compilerBuildTimeout -- 3057
	wait(function() -- 3058
		return compilerResults[jobId] or compilerFailure or App.runningTime >= deadline or (isCancelled and isCancelled()) -- 3058
	end) -- 3058
	local response = compilerResults[jobId] -- 3059
	removeCompilerJob(jobId) -- 3060
	releaseCompiler() -- 3061
	if not response then -- 3062
		if isCancelled and isCancelled() then -- 3063
			return { -- 3064
				success = false, -- 3064
				file = file, -- 3064
				message = "build canceled", -- 3064
				interrupted = true -- 3064
			} -- 3064
		end -- 3063
		return { -- 3065
			success = false, -- 3065
			file = file, -- 3065
			message = compilerFailure or "TypeScript transpile timed out", -- 3065
			failureKind = "tool" -- 3065
		} -- 3065
	end -- 3062
	if response.success and type(response.luaCode) == "string" and response.luaCode:match("%S") then -- 3066
		local luaFile = Path:replaceExt(file, "lua") -- 3067
		if Content:save(luaFile, response.luaCode) then -- 3068
			return { -- 3069
				success = true, -- 3069
				file = file -- 3069
			} -- 3069
		end -- 3068
		return { -- 3070
			success = false, -- 3070
			file = file, -- 3070
			message = "failed to save " .. tostring(luaFile) -- 3070
		} -- 3070
	end -- 3066
	return { -- 3071
		success = false, -- 3071
		file = file, -- 3071
		message = response.message or "TypeScript transpile failed" -- 3071
	} -- 3071
end -- 3037
local compilerFailureListener = Node() -- 3073
compilerFailureListener:gslot("AppCompilerFailure", function(message) -- 3074
	compilerFailure = message -- 3075
	compilerReady = false -- 3076
end) -- 3074
local transpileTSFile -- 3078
transpileTSFile = function(file, content, sourceRoot, files, isCancelled) -- 3078
	sourceRoot = sourceRoot or (getProjectDirFromFile(file) or Path:getPath(file)) -- 3079
	files = files or collectTSVirtualFiles(sourceRoot) -- 3080
	if HttpServer.wsConnectionCount > 0 then -- 3081
		local result = transpileTSFileWithWebIDE(file, content, sourceRoot, files, isCancelled) -- 3082
		if result.success or result.interrupted or result.failureKind ~= "tool" or not supportsCompilerWebView() then -- 3083
			return result -- 3083
		end -- 3083
		webIDECompilerReady = false -- 3084
	end -- 3081
	if supportsCompilerWebView() then -- 3085
		return transpileTSFileWithCompiler(file, content, sourceRoot, files, isCancelled) -- 3086
	end -- 3085
	return { -- 3087
		success = false, -- 3087
		file = file, -- 3087
		message = "Web IDE compiler not connected", -- 3087
		failureKind = "tool" -- 3087
	} -- 3087
end -- 3078
local buildTypeScriptFiles -- 3089
buildTypeScriptFiles = function(files, sourceRoot, isCancelled, onResult) -- 3089
	local messages = { } -- 3090
	local recordResult -- 3091
	recordResult = function(result) -- 3091
		messages[#messages + 1] = result -- 3092
		if onResult then -- 3093
			return onResult(result) -- 3093
		end -- 3093
	end -- 3091
	local fileData = { } -- 3094
	for _index_0 = 1, #files do -- 3095
		local file = files[_index_0] -- 3095
		if "d" == Path:getExt(Path:getName(file)) then -- 3096
			goto _continue_0 -- 3096
		end -- 3096
		local content = Content:load(file) -- 3097
		if content then -- 3097
			if content:match("^%s*<%?xml") then -- 3098
				goto _continue_0 -- 3098
			end -- 3098
			fileData[file] = content -- 3099
			emit("AppWS", "Send", json.encode({ -- 3100
				name = "UpdateFile", -- 3100
				file = file, -- 3100
				exists = true, -- 3100
				content = content, -- 3100
				projectRoot = sourceRoot -- 3100
			})) -- 3100
		else -- 3102
			recordResult({ -- 3102
				success = false, -- 3102
				file = file, -- 3102
				message = "failed to read file" -- 3102
			}) -- 3102
		end -- 3097
		::_continue_0:: -- 3096
	end -- 3095
	if next(fileData) then -- 3103
		local snapshot = collectTSVirtualFiles(sourceRoot) -- 3104
		for file, content in pairs(fileData) do -- 3105
			if isCancelled and isCancelled() then -- 3106
				break -- 3106
			end -- 3106
			recordResult(transpileTSFile(file, content, sourceRoot, snapshot, isCancelled)) -- 3107
		end -- 3105
	end -- 3103
	return messages -- 3108
end -- 3089
local _anon_func_14 = function(message, title) -- 3117
	if message then -- 3117
		return "Failed to build " .. tostring(title) .. "\n" .. tostring(message) -- 3117
	else -- 3117
		return "Failed to build " .. tostring(title) -- 3117
	end -- 3117
end -- 3117
local logTypeScriptBuildResult -- 3110
logTypeScriptBuildResult = function(result) -- 3110
	local file = result.file -- 3111
	local title = relativeToRoot(file, Content.writablePath) or relativeToRoot(file, Content.assetPath) or file -- 3112
	if result.success then -- 3113
		return Log("Info", "Built " .. tostring(title)) -- 3114
	else -- 3116
		local message = result.message -- 3116
		return Log("Error", _anon_func_14(message, title)) -- 3117
	end -- 3113
end -- 3110
local buildTypeScriptBatchWithLog -- 3119
buildTypeScriptBatchWithLog = function(files, sourceRoot) -- 3119
	if #files == 0 then -- 3120
		return { } -- 3120
	end -- 3120
	Log("Info", "Building TypeScript (" .. tostring(#files) .. " files)") -- 3121
	return buildTypeScriptFiles(files, sourceRoot, nil, logTypeScriptBuildResult) -- 3122
end -- 3119
local _anon_func_15 = function(getProjectDirFromFile, isDir, path) -- 3136
	if isDir then -- 3136
		return path -- 3136
	else -- 3136
		return getProjectDirFromFile(path) or Path:getPath(path) -- 3136
	end -- 3136
end -- 3136
local _anon_func_16 = function(path) -- 3139
	local _val_0 = Path:getExt(path) -- 3139
	return "ts" == _val_0 or "tsx" == _val_0 -- 3139
end -- 3139
local _anon_func_17 = function(file) -- 3144
	local _val_0 = Path:getExt(file) -- 3144
	return "ts" == _val_0 or "tsx" == _val_0 -- 3144
end -- 3144
local _anon_func_18 = function(file) -- 3150
	local _val_0 = Path:getExt(file) -- 3150
	return "ts" == _val_0 or "tsx" == _val_0 -- 3150
end -- 3150
HttpServer:postSchedule("/ts/build", function(req) -- 3124
	local finishUpdate = AgentHost.holdSourceUpdate((req.body or { }).path) -- 3125
	local buildSucceeded = false -- 3126
	local _ <close> = setmetatable({ }, { -- 3127
		__close = function() -- 3127
			return finishUpdate(buildSucceeded) -- 3127
		end -- 3127
	}) -- 3127
	do -- 3128
		local _type_0 = type(req) -- 3128
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3128
		if _tab_0 then -- 3128
			local path -- 3128
			do -- 3128
				local _obj_0 = req.body -- 3128
				local _type_1 = type(_obj_0) -- 3128
				if "table" == _type_1 or "userdata" == _type_1 then -- 3128
					path = _obj_0.path -- 3128
				end -- 3128
			end -- 3128
			if path ~= nil then -- 3128
				if not supportsCompilerWebView() and HttpServer.wsConnectionCount == 0 then -- 3129
					return { -- 3130
						success = false, -- 3130
						message = "Web IDE not connected" -- 3130
					} -- 3130
				end -- 3129
				local projectRoot = req.body.projectRoot -- 3131
				local sourceRoot = getProjectSourceRoot(projectRoot) -- 3132
				if not Content:exist(path) then -- 3133
					return { -- 3134
						success = false, -- 3134
						message = "path not existed" -- 3134
					} -- 3134
				end -- 3133
				local isDir = Content:isdir(path) -- 3135
				sourceRoot = sourceRoot or _anon_func_15(getProjectDirFromFile, isDir, path) -- 3136
				local messages = { } -- 3137
				if not isDir then -- 3138
					if not (_anon_func_16(path)) then -- 3139
						return { -- 3139
							success = false, -- 3139
							message = "expecting a TypeScript file" -- 3139
						} -- 3139
					end -- 3139
					messages = buildTypeScriptFiles({ -- 3140
						path -- 3140
					}, sourceRoot, nil, logTypeScriptBuildResult) -- 3140
				else -- 3141
					local selected = req.body.files -- 3141
					if selected then -- 3141
						if not (type(selected) == "table") then -- 3142
							return { -- 3142
								success = false, -- 3142
								message = "invalid TypeScript targets" -- 3142
							} -- 3142
						end -- 3142
						for _index_0 = 1, #selected do -- 3143
							local file = selected[_index_0] -- 3143
							if not (type(file) == "string" and Content:isAbsolutePath(file) and relativeToRoot(file, path) and _anon_func_17(file)) then -- 3144
								return { -- 3145
									success = false, -- 3145
									message = "TypeScript target must be inside the build directory" -- 3145
								} -- 3145
							end -- 3144
						end -- 3143
						messages = buildTypeScriptBatchWithLog(selected, sourceRoot) -- 3146
					else -- 3148
						local BuildPlan = require("Agent.Tool.BuildPlan") -- 3148
						local _list_0 = BuildPlan.planDirectoryBuild(path, sourceRoot, { -- 3149
							"!**/.*/**" -- 3149
						}) -- 3149
						for _index_0 = 1, #_list_0 do -- 3149
							local unit = _list_0[_index_0] -- 3149
							local files -- 3150
							do -- 3150
								local _accum_0 = { } -- 3150
								local _len_0 = 1 -- 3150
								local _list_1 = unit.files -- 3150
								for _index_1 = 1, #_list_1 do -- 3150
									local file = _list_1[_index_1] -- 3150
									if _anon_func_18(file) then -- 3150
										_accum_0[_len_0] = file -- 3150
										_len_0 = _len_0 + 1 -- 3150
									end -- 3150
								end -- 3150
								files = _accum_0 -- 3150
							end -- 3150
							local _list_1 = buildTypeScriptBatchWithLog(files, unit.projectRoot or sourceRoot) -- 3151
							for _index_1 = 1, #_list_1 do -- 3151
								local result = _list_1[_index_1] -- 3151
								messages[#messages + 1] = result -- 3152
							end -- 3151
						end -- 3149
					end -- 3141
				end -- 3138
				local success = true -- 3153
				for _index_0 = 1, #messages do -- 3154
					local item = messages[_index_0] -- 3154
					if not item.success then -- 3155
						success = false -- 3156
					end -- 3155
				end -- 3154
				local message = nil -- 3157
				if not success then -- 3158
					message = "TypeScript compilation failed" -- 3158
				end -- 3158
				buildSucceeded = success -- 3159
				return { -- 3160
					success = success, -- 3160
					messages = messages, -- 3160
					message = message -- 3160
				} -- 3160
			end -- 3128
		end -- 3128
	end -- 3128
	return { -- 3124
		success = false -- 3124
	} -- 3124
end) -- 3124
HttpServer:post("/download", function(req) -- 3162
	do -- 3163
		local _type_0 = type(req) -- 3163
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3163
		if _tab_0 then -- 3163
			local url -- 3163
			do -- 3163
				local _obj_0 = req.body -- 3163
				local _type_1 = type(_obj_0) -- 3163
				if "table" == _type_1 or "userdata" == _type_1 then -- 3163
					url = _obj_0.url -- 3163
				end -- 3163
			end -- 3163
			local target -- 3163
			do -- 3163
				local _obj_0 = req.body -- 3163
				local _type_1 = type(_obj_0) -- 3163
				if "table" == _type_1 or "userdata" == _type_1 then -- 3163
					target = _obj_0.target -- 3163
				end -- 3163
			end -- 3163
			if url ~= nil and target ~= nil then -- 3163
				local Entry = require("Script.Dev.Entry") -- 3164
				Entry.downloadFile(url, target) -- 3165
				return { -- 3166
					success = true -- 3166
				} -- 3166
			end -- 3163
		end -- 3163
	end -- 3163
	return { -- 3162
		success = false -- 3162
	} -- 3162
end) -- 3162
local isDesktopPlatform -- 3168
isDesktopPlatform = function() -- 3168
	local _val_0 = App.platform -- 3169
	return "Linux" == _val_0 or "Windows" == _val_0 or "macOS" == _val_0 -- 3169
end -- 3168
local nativeIDEState, nativeIDEMessage = "stopped", "" -- 3171
local nativeIDEListener = Node() -- 3172
nativeIDEListener:addTo(Director.systemUI) -- 3173
nativeIDEListener:gslot("AppIDEState", function(state, message) -- 3174
	nativeIDEState, nativeIDEMessage = state, message -- 3175
end) -- 3174
local _anon_func_19 = function() -- 3178
	local _val_0 = App.platform -- 3178
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3178
end -- 3178
HttpServer:post("/ide", function(req) -- 3177
	if not (_anon_func_19()) then -- 3178
		return { -- 3178
			success = false, -- 3178
			message = "Native IDE is unavailable" -- 3178
		} -- 3178
	end -- 3178
	if not App.webIDEEnabled then -- 3179
		return { -- 3179
			success = false, -- 3179
			message = "Embedded Web IDE is disabled" -- 3179
		} -- 3179
	end -- 3179
	do -- 3180
		local _type_0 = type(req) -- 3180
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3180
		if _tab_0 then -- 3180
			local action -- 3180
			do -- 3180
				local _obj_0 = req.body -- 3180
				local _type_1 = type(_obj_0) -- 3180
				if "table" == _type_1 or "userdata" == _type_1 then -- 3180
					action = _obj_0.action -- 3180
				end -- 3180
			end -- 3180
			if action ~= nil then -- 3180
				if ("show" == action or "hide" == action or "stop" == action or "reload" == action or "toggle" == action) then -- 3181
					emit("AppWebView", "/ide/" .. action, true) -- 3182
					return { -- 3183
						success = true -- 3183
					} -- 3183
				end -- 3181
			end -- 3180
		end -- 3180
	end -- 3180
	return { -- 3177
		success = false, -- 3177
		message = "invalid IDE action" -- 3177
	} -- 3177
end) -- 3177
local _anon_func_20 = function() -- 3199
	local _val_0 = App.platform -- 3199
	return "Android" == _val_0 or "macOS" == _val_0 or "Windows" == _val_0 -- 3199
end -- 3199
local getServerStatus -- 3185
getServerStatus = function() -- 3185
	local Entry = require("Script.Dev.Entry") -- 3186
	local running = Entry.getCurrentEntryStatus() -- 3187
	local waTemplateReady = Content:exist(Path(Content.assetPath, "dora-wa", "wa.mod")) -- 3188
	local wsConnectionCount = HttpServer.wsConnectionCount -- 3189
	return { -- 3191
		success = true, -- 3191
		platform = App.platform, -- 3192
		locale = App.locale, -- 3193
		version = App.version, -- 3194
		url = "http://localhost:8866", -- 3195
		wsConnectionCount = wsConnectionCount, -- 3196
		webIDEConnected = wsConnectionCount > 0, -- 3197
		nativeIDE = { -- 3199
			supported = _anon_func_20(), -- 3199
			enabled = App.webIDEEnabled, -- 3200
			state = nativeIDEState, -- 3201
			message = nativeIDEMessage -- 3202
		}, -- 3198
		typescriptCompiler = { -- 3204
			webIDEReady = webIDECompilerReady, -- 3204
			webIDEGeneration = webIDEConnectionGeneration, -- 3205
			embeddedSupported = supportsCompilerWebView(), -- 3206
			embeddedRequested = compilerRequested, -- 3207
			embeddedReady = compilerReady, -- 3208
			users = compilerUsers, -- 3209
			queuedJobs = #compilerJobs, -- 3210
			failure = compilerFailure -- 3211
		}, -- 3203
		assetPath = Content.assetPath, -- 3212
		writablePath = Content.writablePath, -- 3213
		appPath = Content.appPath, -- 3214
		waTemplateReady = waTemplateReady, -- 3215
		running = running -- 3216
	} -- 3190
end -- 3185
HttpServer:post("/status", function() -- 3219
	return getServerStatus() -- 3220
end) -- 3219
HttpServer:postSchedule("/doctor/fix", function(req) -- 3222
	do -- 3223
		local _type_0 = type(req) -- 3223
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3223
		if _tab_0 then -- 3223
			local openWebIDE -- 3223
			do -- 3223
				local _obj_0 = req.body -- 3223
				local _type_1 = type(_obj_0) -- 3223
				if "table" == _type_1 or "userdata" == _type_1 then -- 3223
					openWebIDE = _obj_0.openWebIDE -- 3223
				end -- 3223
			end -- 3223
			if openWebIDE ~= nil then -- 3223
				if not openWebIDE then -- 3224
					return { -- 3225
						success = false, -- 3225
						message = "nothing to fix" -- 3225
					} -- 3225
				end -- 3224
				local status = getServerStatus() -- 3226
				if status.webIDEConnected then -- 3227
					return { -- 3228
						success = true, -- 3228
						fixed = false, -- 3228
						message = "Web IDE already connected.", -- 3228
						status = status -- 3228
					} -- 3228
				end -- 3227
				local waitSeconds = math.max(0, math.min(10, tonumber(req.body.waitSeconds) or 3)) -- 3229
				if waitSeconds > 0 then -- 3230
					local deadline = os.time() + waitSeconds -- 3231
					repeat -- 3232
						sleep(0.2) -- 3233
						status = getServerStatus() -- 3234
						if status.webIDEConnected then -- 3235
							return { -- 3236
								success = true, -- 3236
								fixed = false, -- 3236
								reconnected = true, -- 3236
								message = "Web IDE reconnected.", -- 3236
								status = status -- 3236
							} -- 3236
						end -- 3235
					until os.time() >= deadline -- 3232
				end -- 3230
				if not isDesktopPlatform() then -- 3238
					return { -- 3239
						success = false, -- 3239
						message = "opening Web IDE is only supported on desktop platforms", -- 3239
						status = status -- 3239
					} -- 3239
				end -- 3238
				local url = "http://localhost:8866" -- 3240
				App:openURL(url) -- 3241
				status.openedURL = url -- 3242
				return { -- 3243
					success = true, -- 3243
					fixed = true, -- 3243
					message = "Opened Web IDE in the local browser.", -- 3243
					url = url, -- 3243
					status = status -- 3243
				} -- 3243
			end -- 3223
		end -- 3223
	end -- 3223
	return { -- 3222
		success = false, -- 3222
		message = "invalid call" -- 3222
	} -- 3222
end) -- 3222
local status = { } -- 3245
_module_0 = status -- 3246
status.transpileTSFile = transpileTSFile -- 3248
status.buildTypeScriptFiles = buildTypeScriptFiles -- 3249
HttpServer:post("/build/plan", function(req) -- 3251
	do -- 3252
		local _type_0 = type(req) -- 3252
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3252
		if _tab_0 then -- 3252
			local path -- 3252
			do -- 3252
				local _obj_0 = req.body -- 3252
				local _type_1 = type(_obj_0) -- 3252
				if "table" == _type_1 or "userdata" == _type_1 then -- 3252
					path = _obj_0.path -- 3252
				end -- 3252
			end -- 3252
			if path ~= nil then -- 3252
				if not (type(path) == "string" and Content:isAbsolutePath(path) and Content:isdir(path)) then -- 3253
					return invalidArguments -- 3253
				end -- 3253
				local BuildPlan = require("Agent.Tool.BuildPlan") -- 3254
				local project = getProjectDirFromFile(Path(path, "__dora_project_root_search__.lua")) -- 3255
				do -- 3256
					local _exp_0 = req.body.mode -- 3256
					if "editor" == _exp_0 then -- 3257
						if not (relativeToRoot(path, Content.writablePath) or relativeToRoot(path, Content.assetPath)) then -- 3258
							return invalidArguments -- 3258
						end -- 3258
						return { -- 3259
							success = true, -- 3259
							units = BuildPlan.planDirectoryBuild(path, project, nil, extentionLevels, req.body.singleProject == true) -- 3259
						} -- 3259
					elseif "cli" == _exp_0 then -- 3260
						return { -- 3261
							success = true, -- 3261
							units = BuildPlan.planDirectoryBuild(path, project, { -- 3261
								"!**/API/**", -- 3261
								"!**/build/**", -- 3261
								"!**/dist/**", -- 3261
								"!**/target/**", -- 3261
								"!**/vendor/**" -- 3261
							}) -- 3261
						} -- 3261
					end -- 3256
				end -- 3256
				return { -- 3262
					success = true, -- 3262
					units = BuildPlan.planDirectoryBuild(path, project) -- 3262
				} -- 3262
			end -- 3252
		end -- 3252
	end -- 3252
	return invalidArguments -- 3251
end) -- 3251
HttpServer:postSchedule("/godot/project", function(req) -- 3265
	do -- 3266
		local _type_0 = type(req) -- 3266
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3266
		if _tab_0 then -- 3266
			local path -- 3266
			do -- 3266
				local _obj_0 = req.body -- 3266
				local _type_1 = type(_obj_0) -- 3266
				if "table" == _type_1 or "userdata" == _type_1 then -- 3266
					path = _obj_0.path -- 3266
				end -- 3266
			end -- 3266
			if path ~= nil then -- 3266
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3267
					return invalidArguments -- 3267
				end -- 3267
				local releaseAgent = AgentHost.acquire() -- 3268
				local _ <close> = setmetatable({ }, { -- 3269
					__close = function() -- 3269
						return releaseAgent() -- 3269
					end -- 3269
				}) -- 3269
				local GodotBuild = require("Agent.Tool.GodotBuild") -- 3270
				local project = GodotBuild.findGodotProject(Content.writablePath, path) or GodotBuild.findGodotProject(Content.assetPath, path) -- 3271
				if not project then -- 3272
					return { -- 3272
						success = true, -- 3272
						found = false -- 3272
					} -- 3272
				end -- 3272
				if not (req.body.build == true) then -- 3273
					return { -- 3273
						success = true, -- 3273
						found = true, -- 3273
						projectRoot = project -- 3273
					} -- 3273
				end -- 3273
				local result -- 3274
				local promise = GodotBuild.buildGodotProject(project) -- 3275
				local onFulfilled -- 3276
				onFulfilled = function(_, value) -- 3276
					result = value -- 3277
				end -- 3276
				local onRejected -- 3278
				onRejected = function(_, err) -- 3278
					result = { -- 3279
						success = false, -- 3279
						message = tostring(err) -- 3279
					} -- 3279
				end -- 3278
				promise["then"](promise, onFulfilled, onRejected) -- 3280
				wait(function() -- 3281
					return result ~= nil -- 3281
				end) -- 3281
				result.found = true -- 3282
				result.projectRoot = project -- 3283
				return result -- 3284
			end -- 3266
		end -- 3266
	end -- 3266
	return invalidArguments -- 3265
end) -- 3265
status.buildAsync = function(path, projectRoot) -- 3286
	if projectRoot == nil then -- 3286
		projectRoot = nil -- 3286
	end -- 3286
	if not Content:exist(path) then -- 3287
		return { -- 3288
			success = false, -- 3288
			file = path, -- 3288
			message = "file not existed" -- 3288
		} -- 3288
	end -- 3287
	do -- 3289
		local _exp_0 = Path:getExt(path) -- 3289
		if "tl" == _exp_0 or "yue" == _exp_0 or "xml" == _exp_0 then -- 3289
			if '' == Path:getExt(Path:getName(path)) then -- 3290
				local content = Content:loadAsync(path) -- 3291
				if content then -- 3291
					local resultCodes, err = compileFileAsync(path, content, projectRoot) -- 3292
					if resultCodes then -- 3293
						return { -- 3294
							success = true, -- 3294
							file = path -- 3294
						} -- 3294
					else -- 3296
						return { -- 3296
							success = false, -- 3296
							file = path, -- 3296
							message = err -- 3296
						} -- 3296
					end -- 3293
				end -- 3291
			end -- 3290
		elseif "lua" == _exp_0 then -- 3297
			local content = Content:loadAsync(path) -- 3298
			if content then -- 3298
				do -- 3299
					local isTIC80 = CheckTIC80Code(content) -- 3299
					if isTIC80 then -- 3299
						content = content:gsub("^%-%-[ \t]*tic80[ \t]*", "require(\"tic80\")") -- 3300
					end -- 3299
				end -- 3299
				local success, info -- 3301
				do -- 3301
					local _obj_0 = luaCheck(path, content) -- 3301
					success, info = _obj_0.success, _obj_0.info -- 3301
				end -- 3301
				if success then -- 3302
					return { -- 3303
						success = true, -- 3303
						file = path -- 3303
					} -- 3303
				elseif info and #info > 0 then -- 3304
					local messages = { } -- 3305
					for _index_0 = 1, #info do -- 3306
						local _des_0 = info[_index_0] -- 3306
						local _type, _file, line, column, message = _des_0[1], _des_0[2], _des_0[3], _des_0[4], _des_0[5] -- 3306
						local lineText = "" -- 3307
						if line then -- 3308
							local currentLine = 1 -- 3309
							for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3310
								if currentLine == line then -- 3311
									lineText = text -- 3312
									break -- 3313
								end -- 3311
								currentLine = currentLine + 1 -- 3314
							end -- 3310
						end -- 3308
						if line then -- 3315
							messages[#messages + 1] = "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3316
						else -- 3318
							messages[#messages + 1] = message -- 3318
						end -- 3315
					end -- 3306
					return { -- 3319
						success = false, -- 3319
						file = path, -- 3319
						message = table.concat(messages, "\n") -- 3319
					} -- 3319
				else -- 3321
					return { -- 3321
						success = false, -- 3321
						file = path, -- 3321
						message = "lua check failed" -- 3321
					} -- 3321
				end -- 3302
			end -- 3298
		elseif "yarn" == _exp_0 then -- 3322
			local content = Content:loadAsync(path) -- 3323
			if content then -- 3323
				local res, _, err = yarncompile(content, true) -- 3324
				if res then -- 3324
					return { -- 3325
						success = true, -- 3325
						file = path -- 3325
					} -- 3325
				else -- 3327
					local message, line, column, node = err[1], err[2], err[3], err[4] -- 3327
					local lineText = "" -- 3328
					if line then -- 3329
						local currentLine = 1 -- 3330
						for text in content:gmatch("([^\r\n]*)\r?\n?") do -- 3331
							if currentLine == line then -- 3332
								lineText = text -- 3333
								break -- 3334
							end -- 3332
							currentLine = currentLine + 1 -- 3335
						end -- 3331
					end -- 3329
					if node ~= "" then -- 3336
						node = "node: " .. tostring(node) .. ", " -- 3337
					else -- 3338
						node = "" -- 3338
					end -- 3336
					message = tostring(node) .. "line " .. tostring(line) .. ", col " .. tostring(column) .. ": " .. tostring(lineText) .. "\nerror: " .. tostring(message) -- 3339
					return { -- 3340
						success = false, -- 3340
						file = path, -- 3340
						message = message -- 3340
					} -- 3340
				end -- 3324
			end -- 3323
		end -- 3289
	end -- 3289
	return { -- 3341
		success = false, -- 3341
		file = path, -- 3341
		message = "invalid file to build" -- 3341
	} -- 3341
end -- 3286
HttpServer:postSchedule("/git/commit-files", function(req) -- 3343
	do -- 3344
		local _type_0 = type(req) -- 3344
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3344
		if _tab_0 then -- 3344
			local body = req.body -- 3344
			if body ~= nil then -- 3344
				local repoPath, commit = body.repoPath, body.commit -- 3345
				if gitInvalidRepoPath(repoPath) then -- 3346
					return { -- 3346
						success = false, -- 3346
						message = "invalid repoPath" -- 3346
					} -- 3346
				end -- 3346
				if not (type(commit) == "string" and commit:match("^[0-9a-fA-F]+$")) then -- 3347
					return { -- 3347
						success = false, -- 3347
						message = "invalid commit" -- 3347
					} -- 3347
				end -- 3347
				local res = gitRunSync(repoPath, "log --changed-files " .. tostring(gitQuote(commit)), nil, 10) -- 3348
				if not res.success then -- 3349
					return res -- 3349
				end -- 3349
				return { -- 3350
					success = true, -- 3350
					status = res.status, -- 3350
					data = res.status and res.status.data -- 3350
				} -- 3350
			end -- 3344
		end -- 3344
	end -- 3344
	return invalidArguments -- 3343
end) -- 3343
Director.systemScheduler:schedule(once(function() -- 3354
	local doraWeb = Path(Content.assetPath, "www", "index.html") -- 3355
	local doraReady = Path(Content.appPath, ".www", "dora-ready") -- 3356
	if Content:exist(doraWeb) or Content:exist(doraWeb .. ".gz") then -- 3357
		local storedAsset -- 3360
		storedAsset = function(file) -- 3360
			if Content:exist(file) then -- 3361
				return Content:load(file) -- 3362
			elseif Content:exist(file .. ".gz") then -- 3363
				return Content:load(file .. ".gz") -- 3364
			else -- 3365
				return "" -- 3365
			end -- 3361
		end -- 3360
		local heavyAssets = Path(Content.assetPath, "www", "heavy-assets.json") -- 3366
		local runtimeIndex = Path(Content.assetPath, "www", "web-player", "runtime.json") -- 3367
		local compilerIndex = Path(Content.assetPath, "www", "compiler.html") -- 3368
		local manifest = Path(Content.assetPath, "www", "precompressed-assets.json") -- 3369
		local readyContent = table.concat({ -- 3371
			App.version, -- 3371
			storedAsset(doraWeb), -- 3372
			storedAsset(heavyAssets), -- 3373
			storedAsset(runtimeIndex), -- 3374
			storedAsset(compilerIndex), -- 3375
			storedAsset(manifest) -- 3376
		}, "\n") -- 3370
		local needReload -- 3378
		if Content:exist(doraReady) then -- 3378
			needReload = readyContent ~= Content:load(doraReady) -- 3379
		else -- 3380
			needReload = true -- 3380
		end -- 3378
		if needReload then -- 3381
			Content:remove(Path(Content.appPath, ".www")) -- 3382
			Content:copyAsync(Path(Content.assetPath, "www"), Path(Content.appPath, ".www")) -- 3383
			Content:save(doraReady, readyContent) -- 3387
			print("Dora Dora is ready!") -- 3388
		end -- 3381
	end -- 3357
	if App.platform == "Emscripten" then -- 3389
		status.url = nil -- 3390
		return print("HttpServer is unavailable in the browser; use the hosting web server.") -- 3391
	end -- 3389
	HttpServer:clearStaticCacheControls() -- 3392
	HttpServer:setStaticCacheControl("no-cache") -- 3393
	HttpServer:addStaticCacheControl("^/((assets|monacoeditorwork)/.*|typescript)-[A-Za-z0-9_-]{8,}[.][^/]+$", "public, max-age=31536000, immutable") -- 3394
	if HttpServer:start(8866) then -- 3398
		local localIP = HttpServer.localIP -- 3399
		if localIP == "" then -- 3400
			localIP = "localhost" -- 3400
		end -- 3400
		status.url = "http://" .. tostring(localIP) .. ":8866" -- 3401
		return HttpServer:startWS(8868) -- 3402
	else -- 3404
		status.url = nil -- 3404
		return print("8866 Port not available!") -- 3405
	end -- 3398
end)) -- 3354
nativeExportFormats = function(root, cli) -- 3407
	if App.platform == "Web" then -- 3408
		return nil -- 3408
	end -- 3408
	root = Path(root, "") -- 3409
	local relative = relativeToRoot(root, Content.writablePath) -- 3410
	if relative == "" then -- 3411
		return nil -- 3412
	end -- 3411
	if relative then -- 3413
		for part in relative:gmatch("[^/\\]+") do -- 3415
			if part:sub(1, 1) == "." then -- 3416
				return nil -- 3416
			end -- 3416
		end -- 3415
	elseif not cli then -- 3417
		return nil -- 3418
	end -- 3413
	return { -- 3419
		"windows", -- 3419
		"android" -- 3419
	} -- 3419
end -- 3407
nativeExportInfo = function(projectRoot) -- 3421
	local project = Director:findProjectEntry(projectRoot, false, true) -- 3422
	local formats -- 3423
	if project and project.kind == "dora" then -- 3423
		formats = nativeExportFormats(projectRoot) -- 3423
	end -- 3423
	local legacy -- 3424
	if formats then -- 3424
		local _exp_0 = App.platform -- 3425
		if "Windows" == _exp_0 then -- 3426
			legacy = "windows" -- 3426
		elseif "Android" == _exp_0 then -- 3427
			legacy = "android" -- 3427
		end -- 3425
	end -- 3424
	return { -- 3428
		success = true, -- 3428
		found = true, -- 3428
		projectRoot = projectRoot, -- 3428
		title = Path:getFilename(projectRoot), -- 3428
		nativeExports = formats, -- 3428
		nativeExport = legacy, -- 3428
		androidExportOnDevice = App.platform == "Android" -- 3428
	} -- 3428
end -- 3421
local nativeExporting = false -- 3431
local exportTemplateJobs = { } -- 3432
local _anon_func_21 = function(format, formats) -- 3439
	for _index_0 = 1, #formats do -- 3439
		if formats[_index_0] == format then -- 3439
			return true -- 3439
		end -- 3439
	end -- 3439
	return false -- 3439
end -- 3439
local _anon_func_22 = function() -- 3441
	local _val_0 = App.platform -- 3441
	return "macOS" == _val_0 or "Windows" == _val_0 or "Linux" == _val_0 or "iOS" == _val_0 -- 3441
end -- 3441
local exportGame -- 3434
exportGame = function(req, signing, job) -- 3434
	do -- 3435
		local _type_0 = type(req) -- 3435
		local _tab_0 = "table" == _type_0 or "userdata" == _type_0 -- 3435
		if _tab_0 then -- 3435
			local path -- 3435
			do -- 3435
				local _obj_0 = req.body -- 3435
				local _type_1 = type(_obj_0) -- 3435
				if "table" == _type_1 or "userdata" == _type_1 then -- 3435
					path = _obj_0.path -- 3435
				end -- 3435
			end -- 3435
			local format -- 3435
			do -- 3435
				local _obj_0 = req.body -- 3435
				local _type_1 = type(_obj_0) -- 3435
				if "table" == _type_1 or "userdata" == _type_1 then -- 3435
					format = _obj_0.format -- 3435
				end -- 3435
			end -- 3435
			if path ~= nil and format ~= nil then -- 3435
				if not (type(path) == "string" and Content:isAbsolutePath(path)) then -- 3436
					return invalidArguments -- 3436
				end -- 3436
				local formats = nativeExportFormats(path, req.localAccess == true and req.body.mode == "cli") -- 3437
				local web -- 3438
				web = ("html" == format or "http" == format) -- 3438
				if not (formats and (web or (#formats > 0 and _anon_func_21(format, formats))) and isProjectRootDir(path)) then -- 3439
					return invalidArguments -- 3439
				end -- 3439
				if signing then -- 3440
					if not (format == "android" and _anon_func_22()) then -- 3441
						return invalidArguments -- 3441
					end -- 3441
					local android = req.body.android -- 3442
					if not (type(android) == "table" and type(android.game) == "table") then -- 3443
						return invalidArguments -- 3443
					end -- 3443
					if not (type(android.password) == "string" and #android.password > 0 and #android.password <= 1024) then -- 3444
						return invalidArguments -- 3444
					end -- 3444
					if android.key ~= nil and (type(android.key) ~= "string" or #android.key > 1400000) then -- 3445
						return invalidArguments -- 3445
					end -- 3445
				elseif format == "android" and App.platform ~= "Android" then -- 3446
					return { -- 3447
						success = false, -- 3447
						message = "Use the local APK signing endpoint" -- 3447
					} -- 3447
				end -- 3440
				local zh = App.locale:match("^zh") -- 3448
				local project = Director:findProjectEntry(path, false) -- 3449
				local entry -- 3450
				if project and project.kind == "dora" then -- 3450
					entry = Path:replaceExt(project.file, "") -- 3450
				end -- 3450
				if not entry then -- 3451
					return { -- 3452
						success = false, -- 3452
						message = zh and "请先在 IDE 中编译游戏" or "Build the game in the IDE first" -- 3452
					} -- 3452
				end -- 3451
				local template -- 3453
				if job then -- 3454
					template = { -- 3456
						chooseSource = function(target, message) -- 3456
							job.target = target -- 3457
							job.attempt = (job.attempt or 0) + 1 -- 3458
							job.message = message -- 3459
							job.source = nil -- 3460
							job.progress = 0 -- 3461
							local expires = App.runningTime + 180 -- 3462
							wait(function() -- 3463
								return job.source or job.canceled or App.runningTime >= expires -- 3463
							end) -- 3463
							if not (job.source or job.canceled) then -- 3464
								error(zh and "选择下载源已超时，请重新导出。" or "Source selection timed out. Start the export again.", 0) -- 3465
							end -- 3464
							return job.source -- 3466
						end, -- 3456
						onProgress = function(status) -- 3467
							job.progress = status.progress -- 3468
							if status.progress >= 1 then -- 3469
								job.target = nil -- 3469
							end -- 3469
						end -- 3467
					} -- 3455
				end -- 3454
				local title = Path:getFilename(path) -- 3471
				local exporter = require("Script.Dev.NativeGameExport") -- 3472
				if format == "android" and not signing then -- 3473
					local ok, result = pcall(exporter.exportAndroid, path, entry, title, template) -- 3474
					if ok then -- 3475
						return { -- 3475
							success = true -- 3475
						} -- 3475
					end -- 3475
					return { -- 3476
						success = false, -- 3476
						canceled = job and job.canceled, -- 3476
						message = tostring(result) -- 3476
					} -- 3476
				end -- 3473
				local newId = require("dora.new_game_id") -- 3477
				local destination = Path(Content.writablePath, ".download", "native-" .. tostring(newId())) -- 3478
				if not Content:mkdir(destination) then -- 3479
					return { -- 3480
						success = false, -- 3480
						message = zh and "无法创建导出目录" or "Could not create the export directory" -- 3480
					} -- 3480
				end -- 3479
				local ok, result = pcall(function() -- 3481
					if format == "windows" then -- 3482
						local archive = exporter.exportWindows(path, entry, title, destination, template) -- 3483
						return { -- 3484
							success = true, -- 3484
							archive = archive -- 3484
						} -- 3484
					end -- 3482
					local archive, signingKey = exporter.exportPackage(format, path, entry, destination, req.body.android, template) -- 3485
					return { -- 3486
						success = true, -- 3486
						archive = archive, -- 3486
						signingKey = signingKey -- 3486
					} -- 3486
				end) -- 3481
				if ok then -- 3487
					return result -- 3487
				end -- 3487
				Content:remove(destination) -- 3488
				return { -- 3489
					success = false, -- 3489
					canceled = job and job.canceled, -- 3489
					message = tostring(result) -- 3489
				} -- 3489
			end -- 3435
		end -- 3435
	end -- 3435
	return invalidArguments -- 3490
end -- 3434
local releaseExportJob -- 3492
releaseExportJob = function(job, removeArchive) -- 3492
	exportTemplateJobs[job.id] = nil -- 3493
	if removeArchive and job.result.archive then -- 3494
		Content:remove(Path:getPath(job.result.archive)) -- 3495
	end -- 3494
	job.result = nil -- 3496
end -- 3492
local handleNativeExport -- 3498
handleNativeExport = function(req, signing) -- 3498
	if signing == nil then -- 3498
		signing = false -- 3498
	end -- 3498
	local body = req.body -- 3499
	if not (type(body) == "table") then -- 3500
		return invalidArguments -- 3500
	end -- 3500
	local id = body.templateJob -- 3501
	if id ~= nil then -- 3502
		if not (type(id) == "string" and #id == 32 and id:match("^[0-9a-f]+$")) then -- 3503
			return invalidArguments -- 3503
		end -- 3503
	end -- 3502
	do -- 3504
		local action = body.templateAction -- 3504
		if action then -- 3504
			local job = exportTemplateJobs[id] -- 3505
			if not (job and job.signing == signing) then -- 3506
				return invalidArguments -- 3506
			end -- 3506
			if action == "status" then -- 3507
				local result = job.result -- 3508
				if result then -- 3508
					if body.retainResult == true then -- 3509
						if not job.read then -- 3511
							job.read = true -- 3512
							job.expires = App.runningTime + 21 * 60 -- 3513
						end -- 3511
					else -- 3515
						releaseExportJob(job, false) -- 3516
					end -- 3509
					return { -- 3517
						success = true, -- 3517
						result = result, -- 3517
						retained = body.retainResult == true -- 3517
					} -- 3517
				end -- 3508
			elseif action == "finish" then -- 3518
				if not (job.result and job.read) then -- 3519
					return invalidArguments -- 3519
				end -- 3519
				releaseExportJob(job, true) -- 3520
				return { -- 3521
					success = true -- 3521
				} -- 3521
			elseif action == "cancel" or ("AtomGit" == action or "GitHub" == action) then -- 3522
				if not (job.target and not job.source and not job.canceled and not job.result) then -- 3523
					return invalidArguments -- 3523
				end -- 3523
				if body.templateAttempt and body.templateAttempt ~= job.attempt then -- 3524
					return invalidArguments -- 3524
				end -- 3524
				if action == "cancel" then -- 3525
					job.canceled = true -- 3526
				else -- 3528
					job.source = action -- 3528
					job.message = nil -- 3529
				end -- 3525
			else -- 3531
				return invalidArguments -- 3531
			end -- 3507
			return { -- 3532
				success = true, -- 3532
				target = job.target, -- 3532
				source = job.source, -- 3532
				progress = job.progress, -- 3532
				canceled = job.canceled, -- 3532
				attempt = job.attempt, -- 3532
				message = job.message -- 3532
			} -- 3532
		end -- 3504
	end -- 3504
	do -- 3533
		local existing = exportTemplateJobs[id] -- 3533
		if existing then -- 3533
			if not (existing.signing == signing) then -- 3534
				return invalidArguments -- 3534
			end -- 3534
			return { -- 3535
				success = true, -- 3535
				pending = true -- 3535
			} -- 3535
		end -- 3533
	end -- 3533
	if nativeExporting then -- 3536
		local zh = App.locale:match("^zh") -- 3537
		return { -- 3538
			success = false, -- 3538
			message = zh and "正在导出游戏" or "A game export is in progress" -- 3538
		} -- 3538
	end -- 3536
	nativeExporting = true -- 3539
	if not id then -- 3540
		local _ <close> = setmetatable({ }, { -- 3541
			__close = function() -- 3541
				nativeExporting = false -- 3541
			end -- 3541
		}) -- 3541
		return exportGame(req, signing) -- 3542
	end -- 3540
	local job = { -- 3543
		id = id, -- 3543
		signing = signing -- 3543
	} -- 3543
	exportTemplateJobs[id] = job -- 3544
	Director.systemScheduler:schedule(once(function() -- 3547
		local ok, result = pcall(exportGame, req, signing, job) -- 3548
		req = nil -- 3549
		job.result = ok and result or { -- 3550
			success = false, -- 3550
			message = tostring(result) -- 3550
		} -- 3550
		result = nil -- 3551
		nativeExporting = false -- 3552
		job.expires = App.runningTime + 120 -- 3553
		while exportTemplateJobs[id] == job do -- 3554
			local remaining = job.expires - App.runningTime -- 3555
			if remaining <= 0 then -- 3556
				releaseExportJob(job, true) -- 3557
				break -- 3558
			end -- 3556
			sleep(remaining) -- 3559
		end -- 3554
	end)) -- 3547
	return { -- 3560
		success = true, -- 3560
		pending = true -- 3560
	} -- 3560
end -- 3498
HttpServer:postSchedule("/native-game/export", function(req) -- 3562
	return handleNativeExport(req) -- 3562
end) -- 3562
HttpServer:postSchedule("/native-game/sign", function(req) -- 3563
	return handleNativeExport(req, true) -- 3563
end) -- 3563
require("Script.Dev.EngineSettings").register(AgentStorage) -- 3565
return _module_0 -- 1
