-- [ts]: Database.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local rebuildSchema, DROP_AGENT_SCHEMA_SQL, CREATE_AGENT_SCHEMA_SQL -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local DB = ____Dora.DB -- 2
local Path = ____Dora.Path -- 2
local ____Utils = require("Agent.Utils") -- 3
local Log = ____Utils.Log -- 3
local ____Support = require("Agent.Storage.Support") -- 4
local queryOne = ____Support.queryOne -- 4
local toStr = ____Support.toStr -- 4
function rebuildSchema() -- 235
	local tableRows = DB:query("SELECT name FROM agent.sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'") or ({}) -- 236
	local dropAllTables = {} -- 239
	do -- 239
		local i = 0 -- 240
		while i < #tableRows do -- 240
			do -- 240
				local tableName = toStr(tableRows[i + 1][1]) -- 241
				if tableName == "" then -- 241
					goto __continue8 -- 242
				end -- 242
				local quotedName = string.gsub(tableName, "\"", "\"\"") -- 243
				dropAllTables[#dropAllTables + 1] = ("DROP TABLE IF EXISTS agent.\"" .. quotedName) .. "\";" -- 244
			end -- 244
			::__continue8:: -- 244
			i = i + 1 -- 240
		end -- 240
	end -- 240
	local ____DB_5 = DB -- 246
	local ____DB_transaction_6 = DB.transaction -- 246
	local ____array_4 = __TS__SparseArrayNew(table.unpack(dropAllTables)) -- 246
	__TS__SparseArrayPush( -- 246
		____array_4, -- 246
		table.unpack(DROP_AGENT_SCHEMA_SQL) -- 246
	) -- 246
	__TS__SparseArrayPush( -- 246
		____array_4, -- 246
		table.unpack(CREATE_AGENT_SCHEMA_SQL) -- 246
	) -- 246
	return ____DB_transaction_6( -- 246
		____DB_5, -- 246
		{__TS__SparseArraySpread(____array_4)} -- 246
	) -- 246
end -- 246
____exports.AGENT_SCHEMA_VERSION = 3 -- 6
____exports.AGENT_SCHEMA = "agent" -- 7
____exports.TABLE_SESSION = "agent.AgentSession" -- 8
____exports.TABLE_MESSAGE = "agent.AgentSessionMessage" -- 9
____exports.TABLE_STEP = "agent.AgentSessionStep" -- 10
____exports.TABLE_TASK = "agent.AgentTask" -- 11
____exports.TABLE_CHECKPOINT = "agent.AgentCheckpoint" -- 12
____exports.TABLE_CHECKPOINT_ENTRY = "agent.AgentCheckpointEntry" -- 13
____exports.TABLE_TASK_REFERENCE = "agent.AgentTaskReference" -- 14
local INPUT_SCHEMA_SQL = {"CREATE TABLE agent.AgentSessionInput(id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL,\n request_id TEXT NOT NULL, content TEXT NOT NULL, delivery TEXT NOT NULL, status TEXT NOT NULL,\n held INTEGER NOT NULL DEFAULT 0, task_id INTEGER, options_json TEXT NOT NULL, position INTEGER NOT NULL, message_id INTEGER, delivered_step INTEGER,\n UNIQUE(session_id,request_id));", "CREATE INDEX agent.idx_agent_input_pending ON AgentSessionInput(session_id,status,position);", "CREATE INDEX agent.idx_agent_input_message ON AgentSessionInput(message_id);"} -- 16
local AGENT_DB_FILE = "agent.db" -- 25
local REQUIRED_TABLES = { -- 26
	{name = "AgentSessionInput", columns = { -- 27
		"id", -- 27
		"session_id", -- 27
		"request_id", -- 27
		"content", -- 27
		"delivery", -- 27
		"status", -- 27
		"held", -- 27
		"task_id", -- 27
		"options_json", -- 27
		"position", -- 27
		"message_id", -- 27
		"delivered_step" -- 27
	}}, -- 27
	{name = "AgentSession", columns = { -- 28
		"id", -- 31
		"project_root", -- 31
		"title", -- 31
		"kind", -- 31
		"root_session_id", -- 31
		"parent_session_id", -- 32
		"memory_scope", -- 32
		"status", -- 32
		"current_task_id", -- 32
		"current_task_status", -- 33
		"created_at", -- 33
		"updated_at", -- 33
		"metrics_json", -- 33
		"work_mode", -- 34
		"request_session_id" -- 34
	}}, -- 34
	{name = "AgentSessionMessage", columns = { -- 37
		"id", -- 40
		"session_id", -- 40
		"task_id", -- 40
		"role", -- 40
		"content", -- 40
		"display_content", -- 41
		"created_at", -- 41
		"updated_at" -- 41
	}}, -- 41
	{name = "AgentSessionStep", columns = { -- 44
		"id", -- 47
		"session_id", -- 47
		"task_id", -- 47
		"step", -- 47
		"tool", -- 47
		"status", -- 47
		"reason", -- 47
		"reasoning_content", -- 48
		"params_json", -- 48
		"result_json", -- 48
		"checkpoint_id", -- 48
		"checkpoint_seq", -- 49
		"files_json", -- 49
		"created_at", -- 49
		"updated_at" -- 49
	}}, -- 49
	{name = "AgentTask", columns = { -- 52
		"id", -- 55
		"status", -- 55
		"prompt", -- 55
		"head_seq", -- 55
		"work_mode", -- 55
		"created_at", -- 56
		"updated_at" -- 56
	}}, -- 56
	{name = "AgentCheckpoint", columns = { -- 59
		"id", -- 62
		"task_id", -- 62
		"seq", -- 62
		"status", -- 62
		"summary", -- 62
		"tool_name", -- 62
		"created_at", -- 63
		"applied_at", -- 63
		"reverted_at" -- 63
	}}, -- 63
	{name = "AgentCheckpointEntry", columns = { -- 66
		"id", -- 69
		"checkpoint_id", -- 69
		"ord", -- 69
		"path", -- 69
		"op", -- 69
		"before_exists", -- 69
		"before_data", -- 70
		"after_exists", -- 70
		"after_data", -- 70
		"bytes_before", -- 70
		"bytes_after" -- 71
	}}, -- 71
	{name = "AgentTaskReference", columns = {"owner_task_id", "target_task_id", "kind", "created_at"}} -- 74
} -- 74
local REQUIRED_INDEXES = { -- 80
	"idx_agent_input_pending", -- 81
	"idx_agent_input_message", -- 82
	"idx_agent_session_project_root", -- 83
	"idx_agent_session_message_sid_id", -- 84
	"idx_agent_session_step_unique", -- 85
	"idx_agent_session_step_sid_task_step", -- 86
	"idx_agent_cp_task_seq", -- 87
	"idx_agent_entry_cp_ord", -- 88
	"idx_agent_task_ref_target" -- 89
} -- 89
DROP_AGENT_SCHEMA_SQL = { -- 92
	"DROP TABLE IF EXISTS agent.AgentSessionInput;", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_CHECKPOINT_ENTRY) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_CHECKPOINT) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_STEP) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_MESSAGE) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_TASK_REFERENCE) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_SESSION) .. ";", -- 93
	("DROP TABLE IF EXISTS " .. ____exports.TABLE_TASK) .. ";" -- 93
} -- 93
local ____array_0 = __TS__SparseArrayNew(table.unpack(INPUT_SCHEMA_SQL)) -- 93
__TS__SparseArrayPush( -- 93
	____array_0, -- 93
	("CREATE TABLE " .. ____exports.TABLE_SESSION) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tproject_root TEXT NOT NULL,\n\t\ttitle TEXT NOT NULL DEFAULT '',\n\t\tkind TEXT NOT NULL DEFAULT 'main',\n\t\troot_session_id INTEGER NOT NULL DEFAULT 0,\n\t\tparent_session_id INTEGER,\n\t\tmemory_scope TEXT NOT NULL DEFAULT 'main',\n\t\tstatus TEXT NOT NULL DEFAULT 'IDLE',\n\t\tcurrent_task_id INTEGER,\n\t\tcurrent_task_status TEXT NOT NULL DEFAULT 'IDLE',\n\t\tcreated_at INTEGER NOT NULL,\n\t\tupdated_at INTEGER NOT NULL,\n\t\tmetrics_json TEXT NOT NULL DEFAULT '',\n\t\twork_mode TEXT NOT NULL DEFAULT 'code',\n\t\trequest_session_id TEXT\n\t);", -- 93
	"CREATE INDEX agent.idx_agent_session_project_root\n\t\tON AgentSession(project_root, updated_at DESC);", -- 122
	("CREATE TABLE " .. ____exports.TABLE_MESSAGE) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tsession_id INTEGER NOT NULL,\n\t\ttask_id INTEGER,\n\t\trole TEXT NOT NULL,\n\t\tcontent TEXT NOT NULL DEFAULT '',\n\t\tdisplay_content TEXT NOT NULL DEFAULT '',\n\t\tcreated_at INTEGER NOT NULL,\n\t\tupdated_at INTEGER NOT NULL\n\t);", -- 122
	"CREATE INDEX agent.idx_agent_session_message_sid_id\n\t\tON AgentSessionMessage(session_id, id);", -- 134
	("CREATE TABLE " .. ____exports.TABLE_STEP) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tsession_id INTEGER NOT NULL,\n\t\ttask_id INTEGER NOT NULL,\n\t\tstep INTEGER NOT NULL,\n\t\ttool TEXT NOT NULL DEFAULT '',\n\t\tstatus TEXT NOT NULL DEFAULT 'PENDING',\n\t\treason TEXT NOT NULL DEFAULT '',\n\t\treasoning_content TEXT NOT NULL DEFAULT '',\n\t\tparams_json TEXT NOT NULL DEFAULT '',\n\t\tresult_json TEXT NOT NULL DEFAULT '',\n\t\tcheckpoint_id INTEGER,\n\t\tcheckpoint_seq INTEGER,\n\t\tfiles_json TEXT NOT NULL DEFAULT '',\n\t\tcreated_at INTEGER NOT NULL,\n\t\tupdated_at INTEGER NOT NULL\n\t);", -- 134
	"CREATE UNIQUE INDEX agent.idx_agent_session_step_unique\n\t\tON AgentSessionStep(session_id, task_id, step);", -- 153
	"CREATE INDEX agent.idx_agent_session_step_sid_task_step\n\t\tON AgentSessionStep(session_id, task_id, step);", -- 155
	("CREATE TABLE " .. ____exports.TABLE_TASK) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tstatus TEXT NOT NULL,\n\t\tprompt TEXT NOT NULL DEFAULT '',\n\t\thead_seq INTEGER NOT NULL DEFAULT 0,\n\t\twork_mode TEXT NOT NULL DEFAULT 'code',\n\t\tcreated_at INTEGER NOT NULL,\n\t\tupdated_at INTEGER NOT NULL\n\t);", -- 155
	("CREATE TABLE " .. ____exports.TABLE_CHECKPOINT) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\ttask_id INTEGER NOT NULL,\n\t\tseq INTEGER NOT NULL,\n\t\tstatus TEXT NOT NULL,\n\t\tsummary TEXT NOT NULL DEFAULT '',\n\t\ttool_name TEXT NOT NULL DEFAULT '',\n\t\tcreated_at INTEGER NOT NULL,\n\t\tapplied_at INTEGER,\n\t\treverted_at INTEGER\n\t);", -- 155
	"CREATE INDEX agent.idx_agent_cp_task_seq\n\t\tON AgentCheckpoint(task_id, seq);", -- 177
	("CREATE TABLE " .. ____exports.TABLE_CHECKPOINT_ENTRY) .. "(\n\t\tid INTEGER PRIMARY KEY AUTOINCREMENT,\n\t\tcheckpoint_id INTEGER NOT NULL,\n\t\tord INTEGER NOT NULL,\n\t\tpath TEXT NOT NULL,\n\t\top TEXT NOT NULL,\n\t\tbefore_exists INTEGER NOT NULL,\n\t\tbefore_data BLOB,\n\t\tafter_exists INTEGER NOT NULL,\n\t\tafter_data BLOB,\n\t\tbytes_before INTEGER NOT NULL DEFAULT 0,\n\t\tbytes_after INTEGER NOT NULL DEFAULT 0\n\t);", -- 177
	"CREATE INDEX agent.idx_agent_entry_cp_ord\n\t\tON AgentCheckpointEntry(checkpoint_id, ord);", -- 192
	("CREATE TABLE " .. ____exports.TABLE_TASK_REFERENCE) .. "(\n\t\towner_task_id INTEGER NOT NULL,\n\t\ttarget_task_id INTEGER NOT NULL,\n\t\tkind TEXT NOT NULL,\n\t\tcreated_at INTEGER NOT NULL,\n\t\tPRIMARY KEY(owner_task_id, target_task_id, kind)\n\t);", -- 192
	"CREATE INDEX agent.idx_agent_task_ref_target\n\t\tON AgentTaskReference(target_task_id);", -- 201
	("PRAGMA agent.user_version = " .. tostring(____exports.AGENT_SCHEMA_VERSION)) .. ";" -- 201
) -- 201
CREATE_AGENT_SCHEMA_SQL = {__TS__SparseArraySpread(____array_0)} -- 103
local DROP_LEGACY_AGENT_SQL = { -- 206
	"DROP TABLE IF EXISTS main.AgentCheckpointEntry;", -- 207
	"DROP TABLE IF EXISTS main.AgentCheckpoint;", -- 208
	"DROP TABLE IF EXISTS main.AgentSessionStep;", -- 209
	"DROP TABLE IF EXISTS main.AgentSessionMessage;", -- 210
	"DROP TABLE IF EXISTS main.AgentSession;", -- 211
	"DROP TABLE IF EXISTS main.AgentTaskReference;", -- 212
	"DROP TABLE IF EXISTS main.AgentTask;", -- 213
	"DROP TABLE IF EXISTS main.AgentQuestionnaire;" -- 214
} -- 214
local storageError -- 217
local storageReady = false -- 218
local function getSchemaVersion() -- 220
	local rows = DB:query("PRAGMA agent.user_version") -- 221
	if not rows or #rows == 0 or type(rows[1][1]) ~= "number" then -- 221
		return nil -- 222
	end -- 222
	return math.max( -- 223
		0, -- 223
		math.floor(rows[1][1]) -- 223
	) -- 223
end -- 220
local function upgradeSchema(version) -- 226
	if version == 0 then -- 226
		return rebuildSchema() -- 227
	end -- 227
	local ____DB_2 = DB -- 228
	local ____DB_transaction_3 = DB.transaction -- 228
	local ____array_1 = __TS__SparseArrayNew(table.unpack(version == 1 and INPUT_SCHEMA_SQL or ({}))) -- 228
	__TS__SparseArrayPush( -- 228
		____array_1, -- 228
		("ALTER TABLE " .. ____exports.TABLE_SESSION) .. " ADD COLUMN request_session_id TEXT;", -- 228
		("PRAGMA agent.user_version = " .. tostring(____exports.AGENT_SCHEMA_VERSION)) .. ";" -- 228
	) -- 228
	return ____DB_transaction_3( -- 228
		____DB_2, -- 228
		{__TS__SparseArraySpread(____array_1)} -- 228
	) -- 228
end -- 226
local function validateSchema() -- 249
	do -- 249
		local i = 0 -- 250
		while i < #REQUIRED_TABLES do -- 250
			local required = REQUIRED_TABLES[i + 1] -- 251
			local rows = DB:query(("PRAGMA agent.table_info(" .. required.name) .. ")") -- 252
			if not rows or #rows ~= #required.columns then -- 252
				return ("table " .. required.name) .. " has an unexpected column count" -- 254
			end -- 254
			do -- 254
				local j = 0 -- 256
				while j < #required.columns do -- 256
					if toStr(rows[j + 1][2]) ~= required.columns[j + 1] then -- 256
						return ("table " .. required.name) .. " has an unexpected schema" -- 258
					end -- 258
					j = j + 1 -- 256
				end -- 256
			end -- 256
			i = i + 1 -- 250
		end -- 250
	end -- 250
	local indexRows = DB:query("SELECT name FROM agent.sqlite_master WHERE type = 'index' AND name LIKE 'idx_agent_%'") or ({}) -- 262
	local indexes = {} -- 265
	do -- 265
		local i = 0 -- 266
		while i < #indexRows do -- 266
			indexes[toStr(indexRows[i + 1][1])] = true -- 267
			i = i + 1 -- 266
		end -- 266
	end -- 266
	do -- 266
		local i = 0 -- 269
		while i < #REQUIRED_INDEXES do -- 269
			if not indexes[REQUIRED_INDEXES[i + 1]] then -- 269
				return "missing index " .. REQUIRED_INDEXES[i + 1] -- 271
			end -- 271
			i = i + 1 -- 269
		end -- 269
	end -- 269
	return nil -- 274
end -- 249
local function validateCodecAndWrite() -- 277
	local binaryProbe = "Dora\0Blob\0Probe" -- 278
	local smallProbe = "Dora Agent small text" -- 279
	local compressedProbe = "Dora Agent checkpoint codec probe：" .. string.rep("压缩内容", 128) -- 280
	local rows = DB:query("SELECT\n\t\t\tCAST(? AS BLOB),\n\t\t\ttypeof(CAST(? AS BLOB)),\n\t\t\tdora_decompress_text(dora_compress_text(?)),\n\t\t\ttypeof(dora_compress_text(?)),\n\t\t\tdora_decompress_text(dora_compress_text(?)),\n\t\t\ttypeof(dora_compress_text(?))", { -- 281
		binaryProbe, -- 289
		binaryProbe, -- 289
		smallProbe, -- 289
		smallProbe, -- 289
		compressedProbe, -- 289
		compressedProbe -- 289
	}) -- 289
	if not rows or #rows ~= 1 or toStr(rows[1][1]) ~= binaryProbe or toStr(rows[1][2]) ~= "blob" or toStr(rows[1][3]) ~= smallProbe or toStr(rows[1][4]) ~= "text" or toStr(rows[1][5]) ~= compressedProbe or toStr(rows[1][6]) ~= "blob" then -- 289
		return false -- 301
	end -- 301
	return DB:transaction({"CREATE TABLE agent.AgentStorageProbe(value INTEGER NOT NULL);", "INSERT INTO agent.AgentStorageProbe(value) VALUES(1);", "DROP TABLE agent.AgentStorageProbe;"}) -- 303
end -- 277
local function initializeAgentStorage() -- 310
	local dbPath = Path(App.platform == "Web" and Content.writablePath or Content.appPath, AGENT_DB_FILE) -- 311
	if not DB:existDB(____exports.AGENT_SCHEMA) then -- 311
		DB:exec("ATTACH DATABASE ? AS " .. ____exports.AGENT_SCHEMA, {dbPath}) -- 313
	end -- 313
	if not DB:existDB(____exports.AGENT_SCHEMA) then -- 313
		storageError = "failed to attach " .. dbPath -- 316
		return -- 317
	end -- 317
	local version = getSchemaVersion() -- 320
	if version == nil then -- 320
		storageError = "failed to read agent.db schema version" -- 322
		return -- 323
	end -- 323
	if version > ____exports.AGENT_SCHEMA_VERSION then -- 323
		storageError = (("agent.db schema " .. tostring(version)) .. " is newer than supported ") .. tostring(____exports.AGENT_SCHEMA_VERSION) -- 326
		return -- 327
	end -- 327
	if version < ____exports.AGENT_SCHEMA_VERSION and not upgradeSchema(version) then -- 327
		storageError = "failed to create current agent.db schema" -- 330
		return -- 331
	end -- 331
	local schemaError = validateSchema() -- 333
	if schemaError then -- 333
		storageError = "agent.db schema error: " .. schemaError -- 335
		return -- 336
	end -- 336
	if not validateCodecAndWrite() then -- 336
		storageError = "agent.db codec or write probe failed" -- 339
		return -- 340
	end -- 340
	if not DB:transaction(DROP_LEGACY_AGENT_SQL) then -- 340
		storageError = "failed to remove legacy Agent tables from dora.db" -- 343
		return -- 344
	end -- 344
	storageReady = true -- 346
	Log( -- 347
		"Info", -- 347
		(("[AgentStorage] ready path=" .. dbPath) .. " schema=") .. tostring(____exports.AGENT_SCHEMA_VERSION) -- 347
	) -- 347
end -- 310
function ____exports.getOrCreateSessionRequestId(sessionId) -- 350
	DB:exec(("UPDATE " .. ____exports.TABLE_SESSION) .. " SET request_session_id = lower(hex(randomblob(16))) WHERE id = ? AND request_session_id IS NULL", {sessionId}) -- 352
	local row = queryOne(("SELECT request_session_id FROM " .. ____exports.TABLE_SESSION) .. " WHERE id = ?", {sessionId}) -- 356
	return row and type(row[1]) == "string" and row[1] or nil -- 357
end -- 350
function ____exports.isAgentStorageReady() -- 360
	return storageReady -- 361
end -- 360
function ____exports.getAgentStorageError() -- 364
	return storageError -- 365
end -- 364
function ____exports.requireAgentStorage() -- 368
	if storageReady then -- 368
		return {success = true} -- 369
	end -- 369
	return {success = false, message = storageError and "Agent database unavailable: " .. storageError or "Agent database unavailable"} -- 370
end -- 368
local function normalizeTaskIds(rows) -- 376
	local result = {} -- 377
	if not rows then -- 377
		return result -- 378
	end -- 378
	do -- 378
		local i = 0 -- 379
		while i < #rows do -- 379
			local taskId = type(rows[i + 1][1]) == "number" and math.floor(rows[i + 1][1]) or 0 -- 380
			if taskId > 0 and __TS__ArrayIndexOf(result, taskId) < 0 then -- 380
				result[#result + 1] = taskId -- 381
			end -- 381
			i = i + 1 -- 379
		end -- 379
	end -- 379
	return result -- 383
end -- 376
function ____exports.getTaskReferenceClosure(rootTaskIds) -- 386
	local closure = {} -- 387
	local seen = {} -- 388
	local queue = {} -- 389
	do -- 389
		local i = 0 -- 390
		while i < #rootTaskIds do -- 390
			do -- 390
				local taskId = math.floor(rootTaskIds[i + 1]) -- 391
				if taskId <= 0 or seen[taskId] then -- 391
					goto __continue45 -- 392
				end -- 392
				seen[taskId] = true -- 393
				closure[#closure + 1] = taskId -- 394
				queue[#queue + 1] = taskId -- 395
			end -- 395
			::__continue45:: -- 395
			i = i + 1 -- 390
		end -- 390
	end -- 390
	do -- 390
		local offset = 0 -- 397
		while offset < #queue do -- 397
			local ownerTaskId = queue[offset + 1] -- 398
			local targets = normalizeTaskIds(DB:query(("SELECT target_task_id FROM " .. ____exports.TABLE_TASK_REFERENCE) .. " WHERE owner_task_id = ?", {ownerTaskId})) -- 399
			do -- 399
				local i = 0 -- 403
				while i < #targets do -- 403
					do -- 403
						local targetTaskId = targets[i + 1] -- 404
						if seen[targetTaskId] then -- 404
							goto __continue50 -- 405
						end -- 405
						seen[targetTaskId] = true -- 406
						closure[#closure + 1] = targetTaskId -- 407
						queue[#queue + 1] = targetTaskId -- 408
					end -- 408
					::__continue50:: -- 408
					i = i + 1 -- 403
				end -- 403
			end -- 403
			offset = offset + 1 -- 397
		end -- 397
	end -- 397
	return closure -- 411
end -- 386
function ____exports.getSessionOperableTaskIds(sessionId) -- 414
	local roots = normalizeTaskIds(DB:query(("SELECT current_task_id FROM " .. ____exports.TABLE_SESSION) .. " WHERE id = ? AND current_task_id > 0", {sessionId})) -- 415
	return ____exports.getTaskReferenceClosure(roots) -- 419
end -- 414
function ____exports.getAllOperableTaskIds() -- 422
	local roots = normalizeTaskIds(DB:query(("SELECT current_task_id FROM " .. ____exports.TABLE_SESSION) .. " WHERE current_task_id > 0")) -- 423
	return ____exports.getTaskReferenceClosure(roots) -- 426
end -- 422
function ____exports.addTaskReference(ownerTaskId, targetTaskId, kind) -- 429
	if kind == nil then -- 429
		kind = "sub_agent_handoff" -- 429
	end -- 429
	if ownerTaskId <= 0 or targetTaskId <= 0 or ownerTaskId == targetTaskId then -- 429
		return false -- 430
	end -- 430
	return DB:exec( -- 431
		("INSERT OR IGNORE INTO " .. ____exports.TABLE_TASK_REFERENCE) .. "(owner_task_id, target_task_id, kind, created_at)\n\t\tVALUES(?, ?, ?, ?)", -- 431
		{ -- 434
			ownerTaskId, -- 434
			targetTaskId, -- 434
			kind, -- 434
			os.time() -- 434
		} -- 434
	) >= 0 -- 434
end -- 429
function ____exports.isTaskOperableForSession(sessionId, taskId) -- 438
	if sessionId <= 0 or taskId <= 0 then -- 438
		return false -- 439
	end -- 439
	return __TS__ArrayIndexOf( -- 440
		____exports.getSessionOperableTaskIds(sessionId), -- 440
		taskId -- 440
	) >= 0 -- 440
end -- 438
local function getTaskStatus(taskId) -- 443
	local rows = DB:query(("SELECT status FROM " .. ____exports.TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 444
	return rows and #rows > 0 and toStr(rows[1][1]) or "" -- 445
end -- 443
local function getProtectedTaskIds() -- 450
	local rows = DB:query(((((("WITH RECURSIVE protected(id) AS (\n\t\tSELECT current_task_id FROM " .. ____exports.TABLE_SESSION) .. " WHERE current_task_id > 0\n\t\tUNION SELECT id FROM ") .. ____exports.TABLE_TASK) .. " WHERE status IN ('RUNNING', 'WAITING_USER')\n\t\tUNION SELECT r.target_task_id FROM ") .. ____exports.TABLE_TASK_REFERENCE) .. " r\n\t\t\tJOIN protected p ON r.owner_task_id = p.id\n\t) SELECT id FROM protected") -- 451
	return rows and normalizeTaskIds(rows) or nil -- 457
end -- 450
local function cleanupTaskHeavyDataRecord(taskId) -- 461
	if taskId <= 0 then -- 461
		return nil -- 462
	end -- 462
	local status = getTaskStatus(taskId) -- 463
	if status == "" or status == "RUNNING" or status == "WAITING_USER" then -- 463
		return nil -- 464
	end -- 464
	local protectedIds = getProtectedTaskIds() -- 465
	if not protectedIds or __TS__ArrayIndexOf(protectedIds, taskId) >= 0 then -- 465
		return nil -- 466
	end -- 466
	local targets = normalizeTaskIds(DB:query(("SELECT target_task_id FROM " .. ____exports.TABLE_TASK_REFERENCE) .. " WHERE owner_task_id = ?", {taskId})) -- 467
	local success = DB:transaction({ -- 471
		((((("DELETE FROM " .. ____exports.TABLE_CHECKPOINT_ENTRY) .. "\n\t\t\tWHERE checkpoint_id IN (SELECT id FROM ") .. ____exports.TABLE_CHECKPOINT) .. " WHERE task_id = ") .. tostring(math.floor(taskId))) .. ");", -- 471
		((("DELETE FROM " .. ____exports.TABLE_CHECKPOINT) .. " WHERE task_id = ") .. tostring(math.floor(taskId))) .. ";", -- 471
		((("DELETE FROM " .. ____exports.TABLE_STEP) .. " WHERE task_id = ") .. tostring(math.floor(taskId))) .. ";", -- 471
		((((("DELETE FROM " .. ____exports.TABLE_TASK_REFERENCE) .. "\n\t\t\tWHERE owner_task_id = ") .. tostring(math.floor(taskId))) .. "\n\t\t\t\tOR target_task_id = ") .. tostring(math.floor(taskId))) .. ";", -- 471
		((((((((((("DELETE FROM " .. ____exports.TABLE_TASK) .. "\n\t\t\tWHERE id = ") .. tostring(math.floor(taskId))) .. "\n\t\t\t\tAND NOT EXISTS (\n\t\t\t\t\tSELECT 1 FROM ") .. ____exports.TABLE_MESSAGE) .. " WHERE task_id = ") .. tostring(math.floor(taskId))) .. "\n\t\t\t\t)\n\t\t\t\tAND NOT EXISTS (\n\t\t\t\t\tSELECT 1 FROM ") .. ____exports.TABLE_SESSION) .. " WHERE current_task_id = ") .. tostring(math.floor(taskId))) .. "\n\t\t\t\t)\n\t\t\t\t;" -- 471
	}) -- 471
	if not success then -- 471
		return nil -- 489
	end -- 489
	Log( -- 490
		"Info", -- 490
		"[AgentStorage] cleaned heavy data task=" .. tostring(taskId) -- 490
	) -- 490
	return targets -- 491
end -- 461
function ____exports.cleanupTaskHeavyData(taskId) -- 494
	local targets = cleanupTaskHeavyDataRecord(taskId) -- 495
	if not targets then -- 495
		return false -- 496
	end -- 496
	do -- 496
		local i = 0 -- 497
		while i < #targets do -- 497
			____exports.cleanupTaskHeavyData(targets[i + 1]) -- 497
			i = i + 1 -- 497
		end -- 497
	end -- 497
	return true -- 498
end -- 494
function ____exports.auditOrphanHeavyData() -- 512
	local protectedIds = getProtectedTaskIds() -- 513
	local ____protectedIds_7 -- 516
	if protectedIds then -- 516
		____protectedIds_7 = DB:query(((((((((((((("WITH\n\t\tcp AS (SELECT task_id, COUNT(*) AS n FROM " .. ____exports.TABLE_CHECKPOINT) .. " GROUP BY task_id),\n\t\tentries AS (SELECT c.task_id, COUNT(*) AS n, SUM(e.bytes_before + e.bytes_after) AS raw_bytes\n\t\t\tFROM ") .. ____exports.TABLE_CHECKPOINT_ENTRY) .. " e JOIN ") .. ____exports.TABLE_CHECKPOINT) .. " c ON c.id = e.checkpoint_id GROUP BY c.task_id),\n\t\tsteps AS (SELECT task_id, COUNT(*) AS n FROM ") .. ____exports.TABLE_STEP) .. " GROUP BY task_id),\n\t\trefs AS (SELECT owner_task_id, COUNT(*) AS n FROM ") .. ____exports.TABLE_TASK_REFERENCE) .. " GROUP BY owner_task_id),\n\t\tmessages AS (SELECT task_id, COUNT(*) AS n FROM ") .. ____exports.TABLE_MESSAGE) .. " GROUP BY task_id)\n\t\tSELECT t.id, COALESCE(cp.n, 0), COALESCE(entries.n, 0), COALESCE(steps.n, 0),\n\t\t\tCOALESCE(refs.n, 0), COALESCE(entries.raw_bytes, 0), COALESCE(messages.n, 0)\n\t\tFROM ") .. ____exports.TABLE_TASK) .. " t\n\t\tLEFT JOIN cp ON cp.task_id = t.id\n\t\tLEFT JOIN entries ON entries.task_id = t.id\n\t\tLEFT JOIN steps ON steps.task_id = t.id\n\t\tLEFT JOIN refs ON refs.owner_task_id = t.id\n\t\tLEFT JOIN messages ON messages.task_id = t.id\n\t\tWHERE t.status NOT IN ('RUNNING', 'WAITING_USER') ORDER BY t.id") -- 516
	else -- 516
		____protectedIds_7 = nil -- 531
	end -- 531
	local rows = ____protectedIds_7 -- 516
	local audit = { -- 532
		success = protectedIds ~= nil and rows ~= nil, -- 533
		taskCount = 0, -- 534
		checkpointCount = 0, -- 535
		entryCount = 0, -- 536
		stepCount = 0, -- 537
		referenceCount = 0, -- 538
		rawBytes = 0, -- 539
		candidateTaskIds = {} -- 540
	} -- 540
	if not rows or not protectedIds then -- 540
		return audit -- 542
	end -- 542
	local protectedTasks = {} -- 543
	for ____, id in ipairs(protectedIds) do -- 544
		protectedTasks[id] = true -- 544
	end -- 544
	do -- 544
		local i = 0 -- 545
		while i < #rows do -- 545
			do -- 545
				local taskId = rows[i + 1][1] -- 546
				if protectedTasks[taskId] then -- 546
					goto __continue74 -- 547
				end -- 547
				local checkpointCount = rows[i + 1][2] or 0 -- 548
				local entryCount = rows[i + 1][3] or 0 -- 549
				local stepCount = rows[i + 1][4] or 0 -- 550
				local referenceCount = rows[i + 1][5] or 0 -- 551
				local messageCount = rows[i + 1][7] or 0 -- 552
				if checkpointCount <= 0 and entryCount <= 0 and stepCount <= 0 and referenceCount <= 0 and messageCount > 0 then -- 552
					goto __continue74 -- 560
				end -- 560
				audit.taskCount = audit.taskCount + 1 -- 562
				audit.checkpointCount = audit.checkpointCount + checkpointCount -- 563
				audit.entryCount = audit.entryCount + entryCount -- 564
				audit.stepCount = audit.stepCount + stepCount -- 565
				audit.referenceCount = audit.referenceCount + referenceCount -- 566
				audit.rawBytes = audit.rawBytes + (rows[i + 1][6] or 0) -- 567
				local ____audit_candidateTaskIds_8 = audit.candidateTaskIds -- 567
				____audit_candidateTaskIds_8[#____audit_candidateTaskIds_8 + 1] = taskId -- 568
			end -- 568
			::__continue74:: -- 568
			i = i + 1 -- 545
		end -- 545
	end -- 545
	return audit -- 570
end -- 512
local orphanSweepCursor = 0 -- 578
function ____exports.cleanupOrphanHeavyDataBatch(maxTasks) -- 580
	if maxTasks == nil then -- 580
		maxTasks = 4 -- 580
	end -- 580
	local audit = ____exports.auditOrphanHeavyData() -- 581
	local limit = math.max( -- 582
		0, -- 582
		math.min( -- 582
			16, -- 582
			math.floor(maxTasks) -- 582
		) -- 582
	) -- 582
	local cleanedTaskCount = 0 -- 583
	local failedTaskCount = 0 -- 584
	local ids = audit.candidateTaskIds -- 585
	local nextIndex = __TS__ArrayFindIndex( -- 586
		ids, -- 586
		function(____, id) return id > orphanSweepCursor end -- 586
	) -- 586
	local start = nextIndex >= 0 and nextIndex or 0 -- 587
	do -- 587
		local i = 0 -- 588
		while audit.success and i < #ids and i < limit do -- 588
			local taskId = ids[(start + i) % #ids + 1] -- 589
			orphanSweepCursor = taskId -- 592
			if cleanupTaskHeavyDataRecord(taskId) ~= nil then -- 592
				cleanedTaskCount = cleanedTaskCount + 1 -- 593
			else -- 593
				failedTaskCount = failedTaskCount + 1 -- 594
			end -- 594
			i = i + 1 -- 588
		end -- 588
	end -- 588
	if not audit.success or audit.taskCount > 0 then -- 588
		Log( -- 597
			audit.success and "Info" or "Warn", -- 597
			(((((((((((((("[AgentStorage] orphan audit success=" .. tostring(audit.success)) .. " tasks=") .. tostring(audit.taskCount)) .. " checkpoints=") .. tostring(audit.checkpointCount)) .. " entries=") .. tostring(audit.entryCount)) .. " steps=") .. tostring(audit.stepCount)) .. " raw_bytes=") .. tostring(audit.rawBytes)) .. " cleaned=") .. tostring(cleanedTaskCount)) .. " failed=") .. tostring(failedTaskCount) -- 597
		) -- 597
	end -- 597
	return __TS__ObjectAssign({}, audit, {cleanedTaskCount = cleanedTaskCount, failedTaskCount = failedTaskCount}) -- 600
end -- 580
function ____exports.getStorageUsage() -- 611
	local ready = ____exports.requireAgentStorage() -- 612
	if not ready.success then -- 612
		return ready -- 613
	end -- 613
	local pageSize = DB:query("PRAGMA agent.page_size") -- 614
	local pageCount = DB:query("PRAGMA agent.page_count") -- 615
	local freeCount = DB:query("PRAGMA agent.freelist_count") -- 616
	local rows = DB:query(((((((((((((((((((((((("SELECT\n\t\t(SELECT COUNT(*) FROM " .. ____exports.TABLE_SESSION) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_MESSAGE) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_TASK) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_STEP) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_CHECKPOINT) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_CHECKPOINT_ENTRY) .. "),\n\t\t(SELECT COUNT(*) FROM ") .. ____exports.TABLE_TASK_REFERENCE) .. "),\n\t\t(SELECT COALESCE(SUM(length(CAST(content AS BLOB)) + length(CAST(display_content AS BLOB))), 0) FROM ") .. ____exports.TABLE_MESSAGE) .. "),\n\t\t(SELECT COALESCE(SUM(length(CAST(prompt AS BLOB))), 0) FROM ") .. ____exports.TABLE_TASK) .. "),\n\t\t(SELECT COALESCE(SUM(length(CAST(reason AS BLOB)) + length(CAST(reasoning_content AS BLOB))\n\t\t\t+ length(CAST(params_json AS BLOB)) + length(CAST(result_json AS BLOB)) + length(CAST(files_json AS BLOB))), 0) FROM ") .. ____exports.TABLE_STEP) .. "),\n\t\t(SELECT COALESCE(SUM(bytes_before + bytes_after), 0) FROM ") .. ____exports.TABLE_CHECKPOINT_ENTRY) .. "),\n\t\t(SELECT COALESCE(SUM(COALESCE(length(CAST(before_data AS BLOB)), 0) + COALESCE(length(CAST(after_data AS BLOB)), 0)), 0) FROM ") .. ____exports.TABLE_CHECKPOINT_ENTRY) .. ")") -- 617
	local orphanHeavyData = ____exports.auditOrphanHeavyData() -- 631
	if not (pageSize and pageSize[1]) or not (pageCount and pageCount[1]) or not (freeCount and freeCount[1]) or not (rows and rows[1]) or not orphanHeavyData.success then -- 631
		return {success = false, message = "failed to read Agent storage usage"} -- 633
	end -- 633
	local size = pageSize[1][1] -- 635
	local pages = pageCount[1][1] -- 636
	local free = freeCount[1][1] -- 637
	local r = rows[1] -- 638
	return {success = true, usage = {database = { -- 639
		allocatedBytes = size * pages, -- 640
		freeBytes = size * free, -- 640
		usedBytes = size * (pages - free), -- 640
		pageSize = size, -- 640
		pageCount = pages, -- 640
		freePageCount = free -- 640
	}, records = { -- 640
		sessions = r[1], -- 641
		messages = r[2], -- 641
		tasks = r[3], -- 641
		steps = r[4], -- 641
		checkpoints = r[5], -- 641
		entries = r[6], -- 641
		references = r[7] -- 641
	}, payload = { -- 641
		messageBytes = r[8], -- 642
		taskPromptBytes = r[9], -- 642
		stepBytes = r[10], -- 642
		checkpointRawBytes = r[11], -- 642
		checkpointStoredBytes = r[12] -- 642
	}, orphanHeavyData = orphanHeavyData}} -- 642
end -- 611
initializeAgentStorage() -- 647
return ____exports -- 647