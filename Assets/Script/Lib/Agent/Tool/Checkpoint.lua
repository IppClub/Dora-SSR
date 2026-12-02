-- [ts]: Checkpoint.ts
local ____lualib = require("lualib_bundle") -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local DB = ____Dora.DB -- 2
local Path = ____Dora.Path -- 2
local ____Database = require("Agent.Storage.Database") -- 4
local TABLE_TASK = ____Database.TABLE_TASK -- 5
local TABLE_CP = ____Database.TABLE_CHECKPOINT -- 6
local TABLE_ENTRY = ____Database.TABLE_CHECKPOINT_ENTRY -- 7
local requireAgentStorage = ____Database.requireAgentStorage -- 8
local ____Utils = require("Agent.Utils") -- 10
local Log = ____Utils.Log -- 10
local safeJsonEncode = ____Utils.safeJsonEncode -- 10
local ____FileCommitEvents = require("Agent.Runtime.FileCommitEvents") -- 11
local hasFileCommitListeners = ____FileCommitEvents.hasFileCommitListeners -- 11
local publishFileCommit = ____FileCommitEvents.publishFileCommit -- 11
local ____Workspace = require("Agent.Tool.Workspace") -- 12
local isValidWorkDir = ____Workspace.isValidWorkDir -- 13
local isValidWorkspacePath = ____Workspace.isValidWorkspacePath -- 14
local resolveWorkspaceFilePath = ____Workspace.resolveWorkspaceFilePath -- 15
local toWorkspaceRelativePath = ____Workspace.toWorkspaceRelativePath -- 16
local ensureDirForFile = ____Workspace.ensureDirForFile -- 17
local getFileState = ____Workspace.getFileState -- 18
local ____WebIDESync = require("Agent.Tool.WebIDESync") -- 20
local sendWebIDEFileUpdate = ____WebIDESync.sendWebIDEFileUpdate -- 20
local sendWebIDERefreshTree = ____WebIDESync.sendWebIDERefreshTree -- 20
local ____Support = require("Agent.Storage.Support") -- 21
local getLastInsertRowId = ____Support.getLastInsertRowId -- 21
local queryOne = ____Support.queryOne -- 21
local toStr = ____Support.toStr -- 21
local function now() -- 164
	return os.time() -- 164
end -- 164
local function toBool(v) -- 166
	return v ~= 0 and v ~= false and v ~= nil -- 167
end -- 166
local function getTaskHeadSeq(taskId) -- 170
	local row = queryOne(("SELECT head_seq FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 171
	if not row then -- 171
		return nil -- 172
	end -- 172
	return row[1] or 0 -- 173
end -- 170
local function getTaskStatus(taskId) -- 176
	local row = queryOne(("SELECT status FROM " .. TABLE_TASK) .. " WHERE id = ?", {taskId}) -- 177
	if not row then -- 177
		return nil -- 178
	end -- 178
	return toStr(row[1]) -- 179
end -- 176
local function insertCheckpoint(taskId, seq, summary, toolName, status) -- 182
	DB:exec( -- 183
		("INSERT INTO " .. TABLE_CP) .. "(task_id, seq, status, summary, tool_name, created_at) VALUES(?, ?, ?, ?, ?, ?)", -- 183
		{ -- 185
			taskId, -- 185
			seq, -- 185
			status, -- 185
			summary, -- 185
			toolName, -- 185
			now() -- 185
		} -- 185
	) -- 185
	return getLastInsertRowId() -- 187
end -- 182
local function getCheckpointEntries(checkpointId, desc) -- 190
	if desc == nil then -- 190
		desc = false -- 190
	end -- 190
	local rows = DB:query((("SELECT id, ord, path, op, before_exists,\n\t\t\tdora_decompress_text(before_data),\n\t\t\tafter_exists,\n\t\t\tdora_decompress_text(after_data)\n\t\tFROM " .. TABLE_ENTRY) .. "\n\t\tWHERE checkpoint_id = ?\n\t\tORDER BY ord ") .. (desc and "DESC" or "ASC"), {checkpointId}) -- 191
	if not rows then -- 191
		return {} -- 201
	end -- 201
	local result = {} -- 202
	do -- 202
		local i = 0 -- 203
		while i < #rows do -- 203
			local row = rows[i + 1] -- 204
			result[#result + 1] = { -- 205
				id = row[1], -- 206
				ord = row[2], -- 207
				path = toStr(row[3]), -- 208
				op = toStr(row[4]), -- 209
				beforeExists = toBool(row[5]), -- 210
				beforeContent = toStr(row[6]), -- 211
				afterExists = toBool(row[7]), -- 212
				afterContent = toStr(row[8]) -- 213
			} -- 213
			i = i + 1 -- 203
		end -- 203
	end -- 203
	return result -- 216
end -- 190
local function getCheckpointEntryMetadata(checkpointId, desc) -- 219
	if desc == nil then -- 219
		desc = false -- 219
	end -- 219
	local rows = DB:query((("SELECT id, ord, path, op, before_exists, after_exists, bytes_before, bytes_after\n\t\tFROM " .. TABLE_ENTRY) .. "\n\t\tWHERE checkpoint_id = ?\n\t\tORDER BY ord ") .. (desc and "DESC" or "ASC"), {checkpointId}) -- 220
	if not rows then -- 220
		return {} -- 227
	end -- 227
	local result = {} -- 228
	do -- 228
		local i = 0 -- 229
		while i < #rows do -- 229
			local row = rows[i + 1] -- 230
			result[#result + 1] = { -- 231
				id = row[1], -- 232
				ord = row[2], -- 233
				path = toStr(row[3]), -- 234
				op = toStr(row[4]), -- 235
				beforeExists = toBool(row[5]), -- 236
				afterExists = toBool(row[6]), -- 237
				bytesBefore = row[7] or 0, -- 238
				bytesAfter = row[8] or 0 -- 239
			} -- 239
			i = i + 1 -- 229
		end -- 229
	end -- 229
	return result -- 242
end -- 219
local function rejectDuplicatePaths(changes) -- 245
	local seen = __TS__New(Set) -- 246
	for ____, change in ipairs(changes) do -- 247
		local key = change.path -- 248
		if seen:has(key) then -- 248
			return key -- 249
		end -- 249
		seen:add(key) -- 250
	end -- 250
	return nil -- 252
end -- 245
local function getLinkedDeletePaths(workDir, path) -- 255
	local fullPath = resolveWorkspaceFilePath(workDir, path) -- 256
	if not fullPath or not Content:exist(fullPath) or Content:isdir(fullPath) then -- 256
		return {} -- 257
	end -- 257
	local parent = Path:getPath(fullPath) -- 258
	local baseName = string.lower(Path:getName(fullPath)) -- 259
	local ext = Path:getExt(fullPath) -- 260
	local linked = {} -- 261
	for ____, file in ipairs(Content:getFiles(parent)) do -- 262
		do -- 262
			if string.lower(Path:getName(file)) ~= baseName then -- 262
				goto __continue23 -- 263
			end -- 263
			local siblingExt = Path:getExt(file) -- 264
			if siblingExt == "tl" and ext == "vs" then -- 264
				linked[#linked + 1] = toWorkspaceRelativePath( -- 266
					workDir, -- 266
					Path(parent, file) -- 266
				) -- 266
				goto __continue23 -- 267
			end -- 267
			if siblingExt == "lua" and (ext == "tl" or ext == "yue" or ext == "ts" or ext == "tsx" or ext == "vs" or ext == "bl" or ext == "xml") then -- 267
				linked[#linked + 1] = toWorkspaceRelativePath( -- 270
					workDir, -- 270
					Path(parent, file) -- 270
				) -- 270
			end -- 270
		end -- 270
		::__continue23:: -- 270
	end -- 270
	return linked -- 273
end -- 255
local function expandLinkedDeleteChanges(workDir, changes) -- 276
	local expanded = {} -- 277
	local seen = __TS__New(Set) -- 278
	do -- 278
		local i = 0 -- 279
		while i < #changes do -- 279
			do -- 279
				local change = changes[i + 1] -- 280
				if not seen:has(change.path) then -- 280
					seen:add(change.path) -- 282
					expanded[#expanded + 1] = change -- 283
				end -- 283
				if change.op ~= "delete" then -- 283
					goto __continue30 -- 285
				end -- 285
				local linkedPaths = getLinkedDeletePaths(workDir, change.path) -- 286
				do -- 286
					local j = 0 -- 287
					while j < #linkedPaths do -- 287
						do -- 287
							local linkedPath = linkedPaths[j + 1] -- 288
							if seen:has(linkedPath) then -- 288
								goto __continue34 -- 289
							end -- 289
							seen:add(linkedPath) -- 290
							expanded[#expanded + 1] = {path = linkedPath, op = "delete"} -- 291
						end -- 291
						::__continue34:: -- 291
						j = j + 1 -- 287
					end -- 287
				end -- 287
			end -- 287
			::__continue30:: -- 287
			i = i + 1 -- 279
		end -- 279
	end -- 279
	return expanded -- 294
end -- 276
local function applySingleFile(path, exists, content) -- 297
	if exists then -- 297
		if not ensureDirForFile(path) then -- 297
			return false -- 299
		end -- 299
		return Content:save(path, content) -- 300
	end -- 300
	if Content:exist(path) then -- 300
		return Content:remove(path) -- 303
	end -- 303
	return true -- 305
end -- 297
local function rollbackPreparedFileChanges(checkpointId, workDir, appliedCount) -- 308
	local entries = getCheckpointEntries(checkpointId, true) -- 313
	local remaining = appliedCount -- 314
	local failures = {} -- 315
	do -- 315
		local i = 0 -- 316
		while i < #entries and remaining > 0 do -- 316
			do -- 316
				local entry = entries[i + 1] -- 317
				if entry.ord > appliedCount then -- 317
					goto __continue42 -- 318
				end -- 318
				local fullPath = resolveWorkspaceFilePath(workDir, entry.path) -- 319
				if not fullPath or not applySingleFile(fullPath, entry.beforeExists, entry.beforeContent) then -- 319
					failures[#failures + 1] = entry.path -- 321
				else -- 321
					sendWebIDEFileUpdate(fullPath, entry.beforeExists, entry.beforeContent) -- 323
				end -- 323
				remaining = remaining - 1 -- 325
			end -- 325
			::__continue42:: -- 325
			i = i + 1 -- 316
		end -- 316
	end -- 316
	return #failures > 0 and "rollback failed for: " .. table.concat(failures, ", ") or nil -- 327
end -- 308
function ____exports.createTask(prompt, workMode) -- 330
	if prompt == nil then -- 330
		prompt = "" -- 330
	end -- 330
	if workMode == nil then -- 330
		workMode = "code" -- 330
	end -- 330
	local storage = requireAgentStorage() -- 331
	if not storage.success then -- 331
		return storage -- 332
	end -- 332
	local t = now() -- 333
	local affected = DB:exec(("INSERT INTO " .. TABLE_TASK) .. "(status, prompt, head_seq, work_mode, created_at, updated_at) VALUES(?, ?, 0, ?, ?, ?)", { -- 334
		"RUNNING", -- 336
		prompt, -- 336
		workMode, -- 336
		t, -- 336
		t -- 336
	}) -- 336
	if affected <= 0 then -- 336
		return {success = false, message = "failed to create task"} -- 339
	end -- 339
	return { -- 341
		success = true, -- 341
		taskId = getLastInsertRowId() -- 341
	} -- 341
end -- 330
function ____exports.setTaskStatus(taskId, status) -- 344
	DB:exec( -- 345
		("UPDATE " .. TABLE_TASK) .. " SET status = ?, updated_at = ? WHERE id = ?", -- 345
		{ -- 345
			status, -- 345
			now(), -- 345
			taskId -- 345
		} -- 345
	) -- 345
	Log( -- 346
		"Info", -- 346
		(("[task:" .. tostring(taskId)) .. "] status=") .. status -- 346
	) -- 346
end -- 344
function ____exports.listCheckpointsForTasks(taskIds) -- 349
	local normalizedTaskIds = {} -- 350
	local seenTaskIds = {} -- 351
	do -- 351
		local i = 0 -- 352
		while i < #taskIds do -- 352
			do -- 352
				local taskId = math.floor(taskIds[i + 1]) -- 353
				if taskId <= 0 or seenTaskIds[taskId] then -- 353
					goto __continue52 -- 354
				end -- 354
				seenTaskIds[taskId] = true -- 355
				normalizedTaskIds[#normalizedTaskIds + 1] = taskId -- 356
			end -- 356
			::__continue52:: -- 356
			i = i + 1 -- 352
		end -- 352
	end -- 352
	if #normalizedTaskIds == 0 then -- 352
		return {} -- 358
	end -- 358
	local placeholders = table.concat( -- 359
		__TS__ArrayMap( -- 359
			normalizedTaskIds, -- 359
			function() return "?" end -- 359
		), -- 359
		", " -- 359
	) -- 359
	local rows = DB:query(((("SELECT id, task_id, seq, status, summary, tool_name, created_at\n\t\tFROM " .. TABLE_CP) .. "\n\t\tWHERE task_id IN (") .. placeholders) .. ")\n\t\tORDER BY task_id DESC, seq DESC", normalizedTaskIds) -- 360
	if not rows then -- 360
		return {} -- 367
	end -- 367
	local items = {} -- 368
	do -- 368
		local i = 0 -- 369
		while i < #rows do -- 369
			local row = rows[i + 1] -- 370
			items[#items + 1] = { -- 371
				id = row[1], -- 372
				taskId = row[2], -- 373
				seq = row[3], -- 374
				status = toStr(row[4]), -- 375
				summary = toStr(row[5]), -- 376
				toolName = toStr(row[6]), -- 377
				createdAt = row[7] -- 378
			} -- 378
			i = i + 1 -- 369
		end -- 369
	end -- 369
	return items -- 381
end -- 349
function ____exports.listCheckpoints(taskId) -- 384
	return ____exports.listCheckpointsForTasks({taskId}) -- 385
end -- 384
function ____exports.getCheckpoint(checkpointId) -- 388
	if checkpointId <= 0 then -- 388
		return nil -- 389
	end -- 389
	local rows = DB:query(("SELECT id, task_id, seq, status, summary, tool_name, created_at\n\t\tFROM " .. TABLE_CP) .. "\n\t\tWHERE id = ?\n\t\tLIMIT 1", {checkpointId}) -- 390
	if not rows or #rows == 0 then -- 390
		return nil -- 397
	end -- 397
	local row = rows[1] -- 398
	return { -- 399
		id = row[1], -- 400
		taskId = row[2], -- 401
		seq = row[3], -- 402
		status = toStr(row[4]), -- 403
		summary = toStr(row[5]), -- 404
		toolName = toStr(row[6]), -- 405
		createdAt = row[7] -- 406
	} -- 406
end -- 388
local function listCheckpointIdsForTask(taskId, desc) -- 410
	if desc == nil then -- 410
		desc = false -- 410
	end -- 410
	local rows = DB:query((("SELECT id, seq\n\t\tFROM " .. TABLE_CP) .. "\n\t\tWHERE task_id = ? AND status IN ('APPLIED', 'REVERTED')\n\t\tORDER BY seq ") .. (desc and "DESC" or "ASC"), {taskId}) -- 411
	if not rows then -- 411
		return {} -- 418
	end -- 418
	local items = {} -- 419
	do -- 419
		local i = 0 -- 420
		while i < #rows do -- 420
			local row = rows[i + 1] -- 421
			items[#items + 1] = {id = row[1], seq = row[2]} -- 422
			i = i + 1 -- 420
		end -- 420
	end -- 420
	return items -- 427
end -- 410
local function deriveFileOp(beforeExists, afterExists) -- 430
	if not beforeExists and afterExists then -- 430
		return "create" -- 431
	end -- 431
	if beforeExists and not afterExists then -- 431
		return "delete" -- 432
	end -- 432
	return "write" -- 433
end -- 430
function ____exports.summarizeTaskChangeSet(taskId) -- 436
	if not getTaskStatus(taskId) then -- 436
		return {success = false, message = "task not found"} -- 438
	end -- 438
	local checkpoints = listCheckpointIdsForTask(taskId, false) -- 440
	local filesByPath = {} -- 441
	local latestCheckpointId = nil -- 447
	local latestCheckpointSeq = nil -- 448
	do -- 448
		local i = 0 -- 449
		while i < #checkpoints do -- 449
			local checkpoint = checkpoints[i + 1] -- 450
			latestCheckpointId = checkpoint.id -- 451
			latestCheckpointSeq = checkpoint.seq -- 452
			local entries = getCheckpointEntryMetadata(checkpoint.id, false) -- 453
			do -- 453
				local j = 0 -- 454
				while j < #entries do -- 454
					local entry = entries[j + 1] -- 455
					local item = filesByPath[entry.path] -- 456
					if item == nil then -- 456
						item = {path = entry.path, beforeExists = entry.beforeExists, afterExists = entry.afterExists, checkpointIds = {}} -- 458
						filesByPath[entry.path] = item -- 464
					end -- 464
					item.afterExists = entry.afterExists -- 466
					local ____item_checkpointIds_0 = item.checkpointIds -- 466
					____item_checkpointIds_0[#____item_checkpointIds_0 + 1] = checkpoint.id -- 467
					j = j + 1 -- 454
				end -- 454
			end -- 454
			i = i + 1 -- 449
		end -- 449
	end -- 449
	local files = {} -- 470
	for ____, item in pairs(filesByPath) do -- 471
		files[#files + 1] = { -- 472
			path = item.path, -- 473
			op = deriveFileOp(item.beforeExists, item.afterExists), -- 474
			checkpointCount = #item.checkpointIds, -- 475
			checkpointIds = item.checkpointIds -- 476
		} -- 476
	end -- 476
	__TS__ArraySort( -- 479
		files, -- 479
		function(____, a, b) return a.path < b.path and -1 or (a.path > b.path and 1 or 0) end -- 479
	) -- 479
	return { -- 480
		success = true, -- 481
		taskId = taskId, -- 482
		checkpointCount = #checkpoints, -- 483
		filesChanged = #files, -- 484
		files = files, -- 485
		latestCheckpointId = latestCheckpointId, -- 486
		latestCheckpointSeq = latestCheckpointSeq -- 487
	} -- 487
end -- 436
local function readTaskChangeSetDiff(taskId, appliedIds) -- 491
	if not getTaskStatus(taskId) then -- 491
		return {success = false, message = "task not found"} -- 493
	end -- 493
	local entryRows = DB:query(((((("SELECT e.id, e.path, e.before_exists, e.after_exists, c.id\n\t\tFROM " .. TABLE_ENTRY) .. " e\n\t\tJOIN ") .. TABLE_CP) .. " c ON c.id = e.checkpoint_id\n\t\tWHERE c.task_id = ? AND ") .. (appliedIds and "c.status = 'APPLIED'" or "c.status IN ('APPLIED', 'REVERTED')")) .. "\n\t\tORDER BY c.seq ASC, e.ord ASC", {taskId}) -- 495
	if not entryRows or #entryRows == 0 then -- 495
		return {success = false, message = "change set not found or empty"} -- 504
	end -- 504
	if appliedIds then -- 504
		local loaded = __TS__New( -- 507
			Set, -- 507
			__TS__ArrayMap( -- 507
				entryRows, -- 507
				function(____, row) return row[5] end -- 507
			) -- 507
		) -- 507
		if loaded.size ~= #appliedIds or __TS__ArraySome( -- 507
			appliedIds, -- 508
			function(____, id) return not loaded:has(id) end -- 508
		) then -- 508
			return {success = false, message = "could not read all applied checkpoints"} -- 509
		end -- 509
	end -- 509
	local filesByPath = {} -- 512
	do -- 512
		local i = 0 -- 519
		while i < #entryRows do -- 519
			local row = entryRows[i + 1] -- 520
			local entryId = row[1] -- 521
			local path = toStr(row[2]) -- 522
			local item = filesByPath[path] -- 523
			if item == nil then -- 523
				item = { -- 525
					path = path, -- 526
					firstEntryId = entryId, -- 527
					lastEntryId = entryId, -- 528
					beforeExists = toBool(row[3]), -- 529
					afterExists = toBool(row[4]) -- 530
				} -- 530
				filesByPath[path] = item -- 532
			end -- 532
			item.lastEntryId = entryId -- 534
			item.afterExists = toBool(row[4]) -- 535
			i = i + 1 -- 519
		end -- 519
	end -- 519
	local files = {} -- 537
	for ____, item in pairs(filesByPath) do -- 538
		local contentRows = DB:query(((("SELECT\n\t\t\t\t(SELECT dora_decompress_text(before_data) FROM " .. TABLE_ENTRY) .. " WHERE id = ?),\n\t\t\t\t(SELECT dora_decompress_text(after_data) FROM ") .. TABLE_ENTRY) .. " WHERE id = ?)", {item.firstEntryId, item.lastEntryId}) -- 539
		if not contentRows or #contentRows == 0 or appliedIds and (item.beforeExists and type(contentRows[1][1]) ~= "string" or item.afterExists and type(contentRows[1][2]) ~= "string") then -- 539
			return {success = false, message = "failed to read checkpoint data for " .. item.path} -- 547
		end -- 547
		files[#files + 1] = { -- 549
			path = item.path, -- 550
			op = deriveFileOp(item.beforeExists, item.afterExists), -- 551
			beforeExists = item.beforeExists, -- 552
			afterExists = item.afterExists, -- 553
			beforeContent = toStr(contentRows[1][1]), -- 554
			afterContent = toStr(contentRows[1][2]) -- 555
		} -- 555
	end -- 555
	__TS__ArraySort( -- 558
		files, -- 558
		function(____, a, b) return a.path < b.path and -1 or (a.path > b.path and 1 or 0) end -- 558
	) -- 558
	return {success = true, files = files} -- 559
end -- 491
function ____exports.getTaskChangeSetDiff(taskId) -- 562
	return readTaskChangeSetDiff(taskId) -- 563
end -- 562
local function appliedCheckpointIds(taskId) -- 572
	return __TS__ArrayMap( -- 573
		__TS__ArrayFilter( -- 573
			____exports.listCheckpoints(taskId), -- 573
			function(____, checkpoint) return checkpoint.status == "APPLIED" end -- 573
		), -- 573
		function(____, checkpoint) return checkpoint.id end -- 573
	) -- 573
end -- 572
function ____exports.reviewAppliedTaskChanges(taskId) -- 575
	local checkpointIds = appliedCheckpointIds(taskId) -- 576
	if #checkpointIds == 0 then -- 576
		return nil -- 577
	end -- 577
	local diff = readTaskChangeSetDiff(taskId, checkpointIds) -- 578
	return diff.success and ({taskId = taskId, checkpointIds = checkpointIds, files = diff.files}) or nil -- 579
end -- 575
function ____exports.restoreReviewedTaskChanges(review, workDir) -- 584
	local revision = table.concat(review.checkpointIds, ",") -- 586
	local current = ____exports.reviewAppliedTaskChanges(review.taskId) -- 587
	if not current or table.concat(current.checkpointIds, ",") ~= revision then -- 587
		return {success = false, message = "The task changes have been updated. Review them again."} -- 589
	end -- 589
	local writes = {} -- 591
	for ____, file in ipairs(current.files) do -- 592
		local path = resolveWorkspaceFilePath(workDir, file.path) -- 593
		if not path or Content:isdir(path) or Content:exist(path) ~= file.afterExists or file.afterExists and Content:load(path) ~= file.afterContent then -- 593
			return {success = false, message = "File changed since the task: " .. file.path, changedFile = file.path} -- 596
		end -- 596
		if file.beforeExists ~= file.afterExists or file.beforeContent ~= file.afterContent then -- 596
			writes[#writes + 1] = {path = path, file = file} -- 598
		end -- 598
	end -- 598
	local attempted = 0 -- 600
	local ____error = "" -- 601
	for ____, ____value in ipairs(writes) do -- 602
		local path = ____value.path -- 602
		local file = ____value.file -- 602
		attempted = attempted + 1 -- 603
		if not applySingleFile(path, file.beforeExists, file.beforeContent) then -- 603
			____error = "Failed to restore " .. file.path -- 605
			break -- 606
		end -- 606
	end -- 606
	if ____error == "" then -- 606
		local updated = DB:exec( -- 612
			((("UPDATE " .. TABLE_CP) .. " SET status = 'REVERTED', reverted_at = ?\n\t\t\tWHERE task_id = ? AND status = 'APPLIED' AND\n\t\t\t(SELECT 'ids:' || group_concat(id, ',') FROM (SELECT id FROM ") .. TABLE_CP) .. "\n\t\t\t WHERE task_id = ? AND status = 'APPLIED' ORDER BY seq DESC)) = ?", -- 612
			{ -- 616
				now(), -- 616
				review.taskId, -- 616
				review.taskId, -- 616
				"ids:" .. revision -- 616
			} -- 616
		) -- 616
		if updated ~= #review.checkpointIds then -- 616
			____error = "Failed to record the restored checkpoints." -- 617
		end -- 617
	end -- 617
	if ____error ~= "" then -- 617
		local failures = {} -- 620
		do -- 620
			local i = attempted - 1 -- 621
			while i >= 0 do -- 621
				local ____writes_index_1 = writes[i + 1] -- 622
				local path = ____writes_index_1.path -- 622
				local file = ____writes_index_1.file -- 622
				if not applySingleFile(path, file.afterExists, file.afterContent) then -- 622
					failures[#failures + 1] = file.path -- 623
				end -- 623
				i = i - 1 -- 621
			end -- 621
		end -- 621
		if #failures > 0 then -- 621
			____error = ____error .. " Could not recover: " .. table.concat(failures, ", ") -- 625
		end -- 625
		sendWebIDERefreshTree() -- 626
		return {success = false, message = ____error} -- 627
	end -- 627
	for ____, ____value in ipairs(writes) do -- 629
		local path = ____value.path -- 629
		local file = ____value.file -- 629
		if not sendWebIDEFileUpdate(path, file.beforeExists, file.beforeContent) then -- 629
			sendWebIDERefreshTree() -- 631
			break -- 632
		end -- 632
	end -- 632
	return {success = true} -- 635
end -- 584
function ____exports.applyFileChanges(taskId, workDir, changes, options) -- 639
	if options == nil then -- 639
		options = {} -- 639
	end -- 639
	local storage = requireAgentStorage() -- 640
	if not storage.success then -- 640
		return storage -- 641
	end -- 641
	if #changes == 0 then -- 641
		return {success = false, message = "empty changes"} -- 643
	end -- 643
	if not isValidWorkDir(workDir) then -- 643
		return {success = false, message = "invalid workDir"} -- 646
	end -- 646
	if not getTaskStatus(taskId) then -- 646
		return {success = false, message = "task not found"} -- 649
	end -- 649
	local expandedChanges = expandLinkedDeleteChanges(workDir, changes) -- 651
	local dup = rejectDuplicatePaths(expandedChanges) -- 652
	if dup then -- 652
		return {success = false, message = "duplicate path in batch: " .. dup} -- 654
	end -- 654
	for ____, change in ipairs(expandedChanges) do -- 657
		if not isValidWorkspacePath(change.path) then -- 657
			return {success = false, message = "invalid path: " .. change.path} -- 659
		end -- 659
		if (change.op == "write" or change.op == "create") and change.content == nil then -- 659
			return {success = false, message = "missing content for " .. change.path} -- 662
		end -- 662
	end -- 662
	local headSeq = getTaskHeadSeq(taskId) -- 666
	if headSeq == nil then -- 666
		return {success = false, message = "task not found"} -- 667
	end -- 667
	local nextSeq = headSeq + 1 -- 668
	local preparedEntries = {} -- 670
	do -- 670
		local i = 0 -- 671
		while i < #expandedChanges do -- 671
			local change = expandedChanges[i + 1] -- 672
			local fullPath = resolveWorkspaceFilePath(workDir, change.path) -- 673
			if not fullPath then -- 673
				return {success = false, message = "invalid path: " .. change.path} -- 675
			end -- 675
			if change.op == "delete" and Content:exist(fullPath) and Content:isdir(fullPath) then -- 675
				return {success = false, message = "edit_file delete only supports files, not directories: " .. change.path} -- 678
			end -- 678
			if Content:exist(fullPath) and not Content:isdir(fullPath) then -- 678
				local ____, isBinary = Content:getAttr(fullPath) -- 681
				if isBinary == true then -- 681
					return {success = false, message = change.op == "delete" and "binary file deletion must use the edit_file delete form: " .. change.path or "binary files cannot be edited with text checkpoints: " .. change.path} -- 683
				end -- 683
			end -- 683
			local before = getFileState(fullPath) -- 691
			local afterExists = change.op ~= "delete" -- 692
			local afterContent = afterExists and (change.content or "") or "" -- 693
			preparedEntries[#preparedEntries + 1] = { -- 694
				id = 0, -- 695
				ord = i + 1, -- 696
				path = change.path, -- 697
				op = change.op, -- 698
				beforeExists = before.exists, -- 699
				beforeContent = before.content, -- 700
				afterExists = afterExists, -- 701
				afterContent = afterContent -- 702
			} -- 702
			i = i + 1 -- 671
		end -- 671
	end -- 671
	local checkpointId = insertCheckpoint( -- 706
		taskId, -- 706
		nextSeq, -- 706
		options.summary or "", -- 706
		options.toolName or "", -- 706
		"PREPARED" -- 706
	) -- 706
	if checkpointId <= 0 then -- 706
		return {success = false, message = "failed to create checkpoint"} -- 708
	end -- 708
	local entryRows = {} -- 710
	do -- 710
		local i = 0 -- 711
		while i < #preparedEntries do -- 711
			local entry = preparedEntries[i + 1] -- 712
			entryRows[#entryRows + 1] = { -- 713
				checkpointId, -- 714
				entry.ord, -- 715
				entry.path, -- 716
				entry.op, -- 717
				entry.beforeExists and 1 or 0, -- 718
				entry.beforeContent, -- 719
				entry.afterExists and 1 or 0, -- 720
				entry.afterContent, -- 721
				#entry.beforeContent, -- 722
				#entry.afterContent -- 723
			} -- 723
			i = i + 1 -- 711
		end -- 711
	end -- 711
	local entryInsert = {("INSERT INTO " .. TABLE_ENTRY) .. "(checkpoint_id, ord, path, op, before_exists, before_data, after_exists, after_data, bytes_before, bytes_after)\n\t\tVALUES(?, ?, ?, ?, ?, dora_compress_text(?), ?, dora_compress_text(?), ?, ?)", entryRows} -- 726
	if not DB:transaction({entryInsert}) then -- 726
		DB:exec(("UPDATE " .. TABLE_CP) .. " SET status = ? WHERE id = ?", {"FAILED", checkpointId}) -- 732
		return {success = false, message = "failed to insert checkpoint entries"} -- 733
	end -- 733
	local appliedCount = 0 -- 736
	for ____, entry in ipairs(preparedEntries) do -- 737
		local fullPath = resolveWorkspaceFilePath(workDir, entry.path) -- 738
		if not fullPath then -- 738
			DB:exec(("UPDATE " .. TABLE_CP) .. " SET status = ? WHERE id = ?", {"FAILED", checkpointId}) -- 740
			local rollbackError = rollbackPreparedFileChanges(checkpointId, workDir, appliedCount) -- 741
			return {success = false, message = ("invalid path: " .. entry.path) .. (rollbackError ~= nil and "; " .. rollbackError or "; previously applied files restored")} -- 742
		end -- 742
		local ok = applySingleFile(fullPath, entry.afterExists, entry.afterContent) -- 744
		if not ok then -- 744
			DB:exec(("UPDATE " .. TABLE_CP) .. " SET status = ? WHERE id = ?", {"FAILED", checkpointId}) -- 746
			local rollbackError = rollbackPreparedFileChanges(checkpointId, workDir, appliedCount + 1) -- 747
			return {success = false, message = ("failed to apply file change: " .. entry.path) .. (rollbackError ~= nil and "; " .. rollbackError or "; previously applied files restored")} -- 748
		end -- 748
		appliedCount = appliedCount + 1 -- 750
		if not sendWebIDEFileUpdate(fullPath, entry.afterExists, entry.afterContent) then -- 750
			DB:exec(("UPDATE " .. TABLE_CP) .. " SET status = ? WHERE id = ?", {"FAILED", checkpointId}) -- 752
			local rollbackError = rollbackPreparedFileChanges(checkpointId, workDir, appliedCount) -- 753
			return {success = false, message = ("failed to sync file change: " .. entry.path) .. (rollbackError ~= nil and "; " .. rollbackError or "; all applied files restored")} -- 754
		end -- 754
	end -- 754
	DB:exec( -- 758
		("UPDATE " .. TABLE_CP) .. " SET status = ?, applied_at = ? WHERE id = ?", -- 758
		{ -- 760
			"APPLIED", -- 760
			now(), -- 760
			checkpointId -- 760
		} -- 760
	) -- 760
	DB:exec( -- 762
		("UPDATE " .. TABLE_TASK) .. " SET head_seq = ?, updated_at = ? WHERE id = ?", -- 762
		{ -- 764
			nextSeq, -- 764
			now(), -- 764
			taskId -- 764
		} -- 764
	) -- 764
	if hasFileCommitListeners(workDir) then -- 764
		do -- 764
			pcall(function() -- 764
				local payload = safeJsonEncode({ -- 768
					version = 1, -- 768
					taskId = taskId, -- 768
					checkpointId = checkpointId, -- 768
					checkpointSeq = nextSeq, -- 768
					changes = __TS__ArrayMap( -- 769
						preparedEntries, -- 769
						function(____, entry) return {path = entry.path, op = entry.op} end -- 769
					) -- 769
				}) -- 769
				if payload then -- 769
					publishFileCommit(workDir, payload) -- 770
				end -- 770
			end) -- 770
		end -- 770
	end -- 770
	return {success = true, taskId = taskId, checkpointId = checkpointId, checkpointSeq = nextSeq} -- 773
end -- 639
function ____exports.deleteFile(taskId, workDir, targetFile, options) -- 781
	if options == nil then -- 781
		options = {} -- 781
	end -- 781
	local storage = requireAgentStorage() -- 782
	if not storage.success then -- 782
		return storage -- 783
	end -- 783
	if not isValidWorkDir(workDir) then -- 783
		return {success = false, message = "invalid workDir"} -- 785
	end -- 785
	if not getTaskStatus(taskId) then -- 785
		return {success = false, message = "task not found"} -- 788
	end -- 788
	if not isValidWorkspacePath(targetFile) then -- 788
		return {success = false, message = "invalid path: " .. targetFile} -- 791
	end -- 791
	local fullPath = resolveWorkspaceFilePath(workDir, targetFile) -- 793
	if not fullPath then -- 793
		return {success = false, message = "invalid path: " .. targetFile} -- 795
	end -- 795
	if Content:exist(fullPath) and Content:isdir(fullPath) then -- 795
		return {success = false, message = "edit_file delete only supports files, not directories: " .. targetFile} -- 798
	end -- 798
	local isBinary = false -- 801
	if Content:exist(fullPath) then -- 801
		do -- 801
			local function ____catch(e) -- 801
				Log( -- 807
					"Warn", -- 807
					(("[Agent.Tools] Content.getAttr failed before deleting " .. fullPath) .. ": ") .. tostring(e) -- 807
				) -- 807
			end -- 807
			local ____try, ____hasReturned = pcall(function() -- 807
				local ____, detectedBinary = Content:getAttr(fullPath) -- 804
				isBinary = detectedBinary == true -- 805
			end) -- 805
			if not ____try then -- 805
				____catch(____hasReturned) -- 805
			end -- 805
		end -- 805
	end -- 805
	if not isBinary then -- 805
		local result = ____exports.applyFileChanges(taskId, workDir, {{path = targetFile, op = "delete"}}, options) -- 811
		if not result.success then -- 811
			return result -- 812
		end -- 812
		return __TS__ObjectAssign({}, result, {checkpointed = true, reversible = true, binary = false}) -- 813
	end -- 813
	if not Content:remove(fullPath) then -- 813
		return {success = false, message = "failed to delete binary file: " .. targetFile} -- 822
	end -- 822
	if not sendWebIDEFileUpdate(fullPath, false, "") then -- 822
		sendWebIDERefreshTree() -- 825
	end -- 825
	return { -- 827
		success = true, -- 828
		taskId = taskId, -- 829
		checkpointed = false, -- 830
		reversible = false, -- 831
		binary = true, -- 832
		message = "Binary file deleted directly without a checkpoint; this deletion cannot be rolled back." -- 833
	} -- 833
end -- 781
function ____exports.rollbackCheckpoint(checkpointId, workDir) -- 837
	if not isValidWorkDir(workDir) then -- 837
		return {success = false, message = "invalid workDir"} -- 838
	end -- 838
	if checkpointId <= 0 then -- 838
		return {success = false, message = "invalid checkpointId"} -- 839
	end -- 839
	local entries = getCheckpointEntries(checkpointId, true) -- 840
	if #entries == 0 then -- 840
		return {success = false, message = "checkpoint not found or empty"} -- 842
	end -- 842
	for ____, entry in ipairs(entries) do -- 844
		local fullPath = resolveWorkspaceFilePath(workDir, entry.path) -- 845
		if not fullPath then -- 845
			return {success = false, message = "invalid path: " .. entry.path} -- 847
		end -- 847
		local ok = applySingleFile(fullPath, entry.beforeExists, entry.beforeContent) -- 849
		if not ok then -- 849
			Log( -- 851
				"Error", -- 851
				(("Agent rollback failed at checkpoint " .. tostring(checkpointId)) .. ", file ") .. entry.path -- 851
			) -- 851
			Log( -- 852
				"Info", -- 852
				(("[rollback] failed checkpoint=" .. tostring(checkpointId)) .. " file=") .. entry.path -- 852
			) -- 852
			return {success = false, message = "failed to rollback file: " .. entry.path} -- 853
		end -- 853
		if not sendWebIDEFileUpdate(fullPath, entry.beforeExists, entry.beforeContent) then -- 853
			Log( -- 856
				"Error", -- 856
				(("Agent rollback sync failed at checkpoint " .. tostring(checkpointId)) .. ", file ") .. entry.path -- 856
			) -- 856
			Log( -- 857
				"Info", -- 857
				(("[rollback] sync_failed checkpoint=" .. tostring(checkpointId)) .. " file=") .. entry.path -- 857
			) -- 857
			return {success = false, message = "failed to sync rollback file: " .. entry.path} -- 858
		end -- 858
	end -- 858
	DB:exec( -- 861
		("UPDATE " .. TABLE_CP) .. " SET status = ?, reverted_at = ? WHERE id = ?", -- 861
		{ -- 861
			"REVERTED", -- 861
			now(), -- 861
			checkpointId -- 861
		} -- 861
	) -- 861
	return {success = true, checkpointId = checkpointId} -- 862
end -- 837
function ____exports.rollbackTaskChangeSet(taskId, workDir) -- 865
	if not isValidWorkDir(workDir) then -- 865
		return {success = false, message = "invalid workDir"} -- 866
	end -- 866
	if not getTaskStatus(taskId) then -- 866
		return {success = false, message = "task not found"} -- 867
	end -- 867
	local checkpoints = listCheckpointIdsForTask(taskId, true) -- 868
	if #checkpoints == 0 then -- 868
		return {success = false, message = "change set not found or empty"} -- 870
	end -- 870
	local lastCheckpointId = 0 -- 872
	do -- 872
		local i = 0 -- 873
		while i < #checkpoints do -- 873
			local result = ____exports.rollbackCheckpoint(checkpoints[i + 1].id, workDir) -- 874
			if not result.success then -- 874
				return {success = false, message = result.message} -- 875
			end -- 875
			lastCheckpointId = checkpoints[i + 1].id -- 876
			i = i + 1 -- 873
		end -- 873
	end -- 873
	return {success = true, taskId = taskId, checkpointId = lastCheckpointId, checkpointCount = #checkpoints} -- 878
end -- 865
function ____exports.getCheckpointEntriesForDebug(checkpointId) -- 886
	return getCheckpointEntries(checkpointId, false) -- 887
end -- 886
function ____exports.getCheckpointDiff(checkpointId) -- 890
	if checkpointId <= 0 then -- 890
		return {success = false, message = "invalid checkpointId"} -- 892
	end -- 892
	local entries = getCheckpointEntries(checkpointId, false) -- 894
	if #entries == 0 then -- 894
		return {success = false, message = "checkpoint not found or empty"} -- 896
	end -- 896
	return { -- 898
		success = true, -- 899
		files = __TS__ArrayMap( -- 900
			entries, -- 900
			function(____, entry) return { -- 900
				path = entry.path, -- 901
				op = entry.op, -- 902
				beforeExists = entry.beforeExists, -- 903
				afterExists = entry.afterExists, -- 904
				beforeContent = entry.beforeContent, -- 905
				afterContent = entry.afterContent -- 906
			} end -- 906
		) -- 906
	} -- 906
end -- 890
return ____exports -- 890