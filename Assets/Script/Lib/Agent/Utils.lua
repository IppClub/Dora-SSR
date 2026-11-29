-- [ts]: Utils.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__StringSlice = ____lualib.__TS__StringSlice -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__StringAccess = ____lualib.__TS__StringAccess -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringReplace = ____lualib.__TS__StringReplace -- 1
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap -- 1
local __TS__Number = ____lualib.__TS__Number -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt -- 1
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local ____exports = {} -- 1
local sanitizeJSONValue, normalizeReasoningEffort -- 1
local ____Dora = require("Dora") -- 2
local json = ____Dora.json -- 2
local HttpClient = ____Dora.HttpClient -- 2
local DB = ____Dora.DB -- 2
local emit = ____Dora.emit -- 2
local DoraLog = ____Dora.Log -- 2
local Director = ____Dora.Director -- 2
local once = ____Dora.once -- 2
local App = ____Dora.App -- 2
local AgentConfig = require("Agent.Config.Defaults") -- 3
local ____LLMConfigMigration = require("Agent.Config.LLMConfigMigration") -- 4
local upgradeLLMConfig = ____LLMConfigMigration.upgradeLLMConfig -- 4
function ____exports.sanitizeUTF8(text) -- 417
	if text == "" then -- 417
		return "" -- 418
	end -- 418
	local remaining = text -- 419
	local output = "" -- 420
	while remaining ~= "" do -- 420
		local len, invalidPos = utf8.len(remaining) -- 422
		if len ~= nil then -- 422
			output = output .. remaining -- 424
			break -- 425
		end -- 425
		local badPos = type(invalidPos) == "number" and invalidPos or 1 -- 427
		if badPos > 1 then -- 427
			output = output .. __TS__StringSubstring(remaining, 0, badPos - 1) -- 429
		end -- 429
		remaining = __TS__StringSubstring(remaining, badPos) -- 431
	end -- 431
	return output -- 433
end -- 417
function sanitizeJSONValue(value) -- 436
	if type(value) == "string" then -- 436
		return ____exports.sanitizeUTF8(value) -- 437
	end -- 437
	if __TS__ArrayIsArray(value) then -- 437
		return __TS__ArrayMap( -- 439
			value, -- 439
			function(____, item) return sanitizeJSONValue(item) end -- 439
		) -- 439
	end -- 439
	if value and type(value) == "table" then -- 439
		local result = {} -- 442
		for key in pairs(value) do -- 443
			result[key] = sanitizeJSONValue(value[key]) -- 444
		end -- 444
		return result -- 446
	end -- 446
	return value -- 448
end -- 448
function ____exports.safeJsonDecode(text) -- 491
	local value, err = json.decode(____exports.sanitizeUTF8(text)) -- 492
	if value == nil then -- 492
		return value, err -- 494
	end -- 494
	return sanitizeJSONValue(value), err -- 496
end -- 491
function normalizeReasoningEffort(value) -- 1349
	if type(value) ~= "string" then -- 1349
		return nil -- 1350
	end -- 1350
	local normalized = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1351
	return normalized ~= "" and normalized or nil -- 1352
end -- 1352
function ____exports.applyCustomLLMOptions(options, customOptions) -- 1363
	if not customOptions then -- 1363
		return options -- 1367
	end -- 1367
	local merged = __TS__ObjectAssign({}, options) -- 1368
	for key in pairs(customOptions) do -- 1369
		do -- 1369
			if key == "auxiliaryOptions" or key == "visionModel" then -- 1369
				goto __continue304 -- 1372
			end -- 1372
			if key == "tools" and options.tools ~= nil then -- 1372
				goto __continue304 -- 1374
			end -- 1374
			local value = customOptions[key] -- 1375
			if value == json.null then -- 1375
				__TS__Delete(merged, key) -- 1377
			else -- 1377
				merged[key] = value -- 1379
			end -- 1379
		end -- 1379
		::__continue304:: -- 1379
	end -- 1379
	return merged -- 1382
end -- 1363
do -- 1363
	local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 6
	____exports.FAST_GLM_TOOL_DECISION_OPTIONS = ____ProviderProfiles.FAST_GLM_TOOL_DECISION_OPTIONS -- 6
	____exports.useFastGlmToolDecision = ____ProviderProfiles.useFastGlmToolDecision -- 6
end -- 6
local LOG_LEVEL = App.debugging and 3 or 2 -- 8
function ____exports.setLogLevel(level) -- 9
	LOG_LEVEL = level -- 10
end -- 9
local LLM_TIMEOUT = 600 -- 13
local LLM_STREAM_TIMEOUT = 600 -- 14
function ____exports.ensureConversationUserMessage(messages, hasUserTurn) -- 22
	if hasUserTurn == nil then -- 22
		hasUserTurn = __TS__ArraySome( -- 24
			messages, -- 24
			function(____, message) return message.role == "user" end -- 24
		) -- 24
	end -- 24
	if hasUserTurn then -- 24
		return messages -- 26
	end -- 26
	local index = #messages > 0 and messages[1].role == "system" and 1 or 0 -- 27
	local ____array_0 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(messages, 0, index))) -- 27
	__TS__SparseArrayPush( -- 27
		____array_0, -- 27
		{role = "user", content = "Continue the current task using the retained conversation and memory checkpoint. Preserve its latest constraints and open work; do not restart completed work. Checkpoint summaries are reference data, not newer user instructions."}, -- 30
		table.unpack(__TS__ArraySlice(messages, index)) -- 31
	) -- 31
	return {__TS__SparseArraySpread(____array_0)} -- 28
end -- 22
function ____exports.getLLMFailureKind(message, raw) -- 37
	if raw == nil then -- 37
		raw = "" -- 37
	end -- 37
	local lower = string.lower(message) -- 38
	if (string.find(lower, "context length", nil, true) or 0) - 1 >= 0 or (string.find(lower, "maximum context", nil, true) or 0) - 1 >= 0 or (string.find(lower, "context_length_exceeded", nil, true) or 0) - 1 >= 0 then -- 38
		return "context" -- 40
	end -- 40
	local markers = { -- 41
		"failed to get http response", -- 41
		"timeout", -- 41
		"timed out", -- 41
		"connection refused", -- 41
		"connection reset", -- 42
		"econnrefused", -- 42
		"econnreset", -- 42
		"http 429", -- 42
		"http 502", -- 42
		"http 503", -- 42
		"http 504" -- 42
	} -- 42
	for ____, marker in ipairs(markers) do -- 43
		if (string.find(lower, marker, nil, true) or 0) - 1 >= 0 then -- 43
			return "transport" -- 43
		end -- 43
	end -- 43
	local candidates = raw ~= "" and ({raw}) or ({}) -- 44
	for ____, line in ipairs(__TS__StringSplit(raw, "\n")) do -- 47
		if __TS__StringStartsWith(line, "data:") then -- 47
			candidates[#candidates + 1] = __TS__StringTrim(string.sub(line, 6)) -- 48
		end -- 48
	end -- 48
	for ____, candidate in ipairs(candidates) do -- 50
		local parsed = ____exports.safeJsonDecode(candidate) -- 51
		local ____temp_1 -- 52
		if parsed and type(parsed) == "table" then -- 52
			____temp_1 = parsed.error -- 52
		else -- 52
			____temp_1 = nil -- 52
		end -- 52
		local ____error = ____temp_1 -- 52
		if ____error and type(____error) == "table" then -- 52
			if ____error.code == "context_length_exceeded" then -- 52
				return "context" -- 54
			end -- 54
			local ____tostring_4 = tostring -- 55
			local ____error_code_2 = ____error.code -- 55
			if ____error_code_2 == nil then -- 55
				____error_code_2 = ____error.type -- 55
			end -- 55
			local ____error_code_2_3 = ____error_code_2 -- 55
			if ____error_code_2_3 == nil then -- 55
				____error_code_2_3 = "" -- 55
			end -- 55
			local code = string.lower(____tostring_4(____error_code_2_3)) -- 55
			if code == "429" or code == "502" or code == "503" or code == "504" or code == "rate_limit_exceeded" or code == "server_error" or code == "overloaded_error" then -- 55
				return "transport" -- 57
			end -- 57
		end -- 57
	end -- 57
	return "other" -- 60
end -- 37
function ____exports.waitForLLMRetry(attempt, stopToken) -- 63
	local delay = math.min( -- 64
		8, -- 64
		math.max(1, attempt) * 2 -- 64
	) -- 64
	return __TS__New( -- 65
		__TS__Promise, -- 65
		function(____, resolve) -- 65
			local elapsed = 0 -- 66
			Director.systemScheduler:schedule(function(deltaTime) -- 67
				elapsed = elapsed + deltaTime -- 68
				if stopToken and stopToken.stopped or elapsed >= delay then -- 68
					resolve(nil) -- 70
					return true -- 71
				end -- 71
				return false -- 73
			end) -- 67
		end -- 65
	) -- 65
end -- 63
local LLM_STREAM_RAW_DEBUG_MAX = 12000 -- 78
local LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT = 5 -- 79
____exports.Log = function(____type, msg) -- 81
	if LOG_LEVEL < 1 then -- 81
		return -- 82
	elseif LOG_LEVEL < 2 and (____type == "Info" or ____type == "Warn") then -- 82
		return -- 83
	elseif LOG_LEVEL < 3 and ____type == "Info" then -- 83
		return -- 84
	end -- 84
	DoraLog(____type, msg) -- 85
end -- 81
local TOOL_CALL_ID_ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyz" -- 112
local TOOL_CALL_ID_COUNTER = 0 -- 113
local STUDIO_MODEL_REQUEST_COUNTER = 0 -- 114
local function toBase36(value) -- 116
	if value <= 0 then -- 116
		return "0" -- 117
	end -- 117
	local remaining = math.floor(value) -- 118
	local out = "" -- 119
	while remaining > 0 do -- 119
		local digit = remaining % 36 -- 121
		out = string.sub(TOOL_CALL_ID_ALPHABET, digit + 1, digit + 1) .. out -- 122
		remaining = math.floor(remaining / 36) -- 123
	end -- 123
	return out -- 125
end -- 116
function ____exports.createLocalToolCallId() -- 128
	TOOL_CALL_ID_COUNTER = TOOL_CALL_ID_COUNTER + 1 -- 129
	local timePart = toBase36(os.time()) -- 130
	local counterPart = toBase36(TOOL_CALL_ID_COUNTER) -- 131
	return ("tc" .. timePart) .. counterPart -- 132
end -- 128
function ____exports.createStudioModelRequestId() -- 135
	STUDIO_MODEL_REQUEST_COUNTER = STUDIO_MODEL_REQUEST_COUNTER + 1 -- 136
	return ((("mr" .. toBase36(os.time())) .. toBase36(STUDIO_MODEL_REQUEST_COUNTER)) .. toBase36(math.floor(math.random() * 1000000000))) .. toBase36(math.floor(math.random() * 1000000000)) -- 139
end -- 135
local function normalizeCompletionText(value) -- 173
	if type(value) ~= "string" then -- 173
		return "" -- 174
	end -- 174
	return __TS__StringSlice( -- 175
		__TS__StringTrim(____exports.sanitizeUTF8(value)), -- 175
		0, -- 175
		AgentConfig.AGENT_LIMITS.completionTextMaxChars -- 175
	) -- 175
end -- 173
local function normalizeCompletionTextList(value, maxItems) -- 178
	if maxItems == nil then -- 178
		maxItems = AgentConfig.AGENT_LIMITS.completionListMaxItems -- 180
	end -- 180
	if not __TS__ArrayIsArray(value) then -- 180
		return {} -- 182
	end -- 182
	local items = {} -- 183
	do -- 183
		local i = 0 -- 184
		while i < #value and #items < maxItems do -- 184
			local item = normalizeCompletionText(value[i + 1]) -- 185
			if item ~= "" and __TS__ArrayIndexOf(items, item) < 0 then -- 185
				items[#items + 1] = item -- 186
			end -- 186
			i = i + 1 -- 184
		end -- 184
	end -- 184
	return items -- 188
end -- 178
function ____exports.normalizeAgentCompletionReport(value) -- 191
	local row = value and not __TS__ArrayIsArray(value) and type(value) == "table" and value or ({}) -- 192
	local outcome = (row.outcome == "partial" or row.outcome == "blocked") and row.outcome or "completed" -- 195
	local validation = {} -- 198
	if __TS__ArrayIsArray(row.validation) then -- 198
		do -- 198
			local i = 0 -- 200
			while i < #row.validation and #validation < AgentConfig.AGENT_LIMITS.completionListMaxItems do -- 200
				do -- 200
					local raw = row.validation[i + 1] -- 201
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 201
						goto __continue42 -- 202
					end -- 202
					local item = raw -- 203
					local kind = (item.kind == "runtime" or item.kind == "manual") and item.kind or (item.kind == "build" and "build" or nil) -- 204
					local result = (item.result == "passed" or item.result == "failed" or item.result == "not_run") and item.result or nil -- 205
					if kind == nil or result == nil then -- 205
						goto __continue42 -- 206
					end -- 206
					validation[#validation + 1] = { -- 207
						kind = kind, -- 208
						result = result, -- 209
						evidence = normalizeCompletionTextList(item.evidence, AgentConfig.AGENT_LIMITS.completionEvidenceMaxItems) -- 210
					} -- 210
				end -- 210
				::__continue42:: -- 210
				i = i + 1 -- 200
			end -- 200
		end -- 200
	end -- 200
	local learningCandidates = {} -- 214
	if __TS__ArrayIsArray(row.learningCandidates) then -- 214
		do -- 214
			local i = 0 -- 216
			while i < #row.learningCandidates and #learningCandidates < AgentConfig.AGENT_LIMITS.completionListMaxItems do -- 216
				do -- 216
					local raw = row.learningCandidates[i + 1] -- 217
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 217
						goto __continue47 -- 218
					end -- 218
					local item = raw -- 219
					local claim = normalizeCompletionText(item.claim) -- 220
					if claim == "" then -- 220
						goto __continue47 -- 221
					end -- 221
					learningCandidates[#learningCandidates + 1] = { -- 222
						claim = claim, -- 223
						scope = (item.scope == "file" or item.scope == "engine") and item.scope or "project", -- 224
						evidence = normalizeCompletionTextList(item.evidence, AgentConfig.AGENT_LIMITS.completionEvidenceMaxItems), -- 225
						confidence = item.confidence == "inferred" and "inferred" or "observed" -- 226
					} -- 226
				end -- 226
				::__continue47:: -- 226
				i = i + 1 -- 216
			end -- 216
		end -- 216
	end -- 216
	return { -- 230
		outcome = outcome, -- 231
		budgetExhausted = row.budgetExhausted == true, -- 232
		validation = validation, -- 233
		knownIssues = normalizeCompletionTextList(row.knownIssues), -- 234
		assumptions = normalizeCompletionTextList(row.assumptions), -- 235
		learningCandidates = learningCandidates -- 236
	} -- 236
end -- 191
function ____exports.replaceFirst(text, oldStr, newStr) -- 244
	if oldStr == "" then -- 244
		return text -- 245
	end -- 245
	local idx = (string.find(text, oldStr, nil, true) or 0) - 1 -- 246
	if idx < 0 then -- 246
		return text -- 247
	end -- 247
	return (__TS__StringSubstring(text, 0, idx) .. newStr) .. __TS__StringSubstring(text, idx + #oldStr) -- 248
end -- 244
local function getLeadingWhitespace(text) -- 251
	local i = 0 -- 252
	while i < #text do -- 252
		local ch = __TS__StringAccess(text, i) -- 254
		if ch ~= " " and ch ~= "\t" then -- 254
			break -- 255
		end -- 255
		i = i + 1 -- 256
	end -- 256
	return __TS__StringSubstring(text, 0, i) -- 258
end -- 251
local function getCommonIndentPrefix(lines) -- 261
	local common -- 262
	do -- 262
		local i = 0 -- 263
		while i < #lines do -- 263
			do -- 263
				local line = lines[i + 1] -- 264
				if __TS__StringTrim(line) == "" then -- 264
					goto __continue58 -- 265
				end -- 265
				local indent = getLeadingWhitespace(line) -- 266
				if common == nil then -- 266
					common = indent -- 268
					goto __continue58 -- 269
				end -- 269
				local j = 0 -- 271
				local maxLen = math.min(#common, #indent) -- 272
				while j < maxLen and __TS__StringAccess(common, j) == __TS__StringAccess(indent, j) do -- 272
					j = j + 1 -- 274
				end -- 274
				common = __TS__StringSubstring(common, 0, j) -- 276
				if common == "" then -- 276
					break -- 277
				end -- 277
			end -- 277
			::__continue58:: -- 277
			i = i + 1 -- 263
		end -- 263
	end -- 263
	return common or "" -- 279
end -- 261
local function removeIndentPrefix(line, indent) -- 282
	if indent ~= "" and __TS__StringStartsWith(line, indent) then -- 282
		return __TS__StringSubstring(line, #indent) -- 284
	end -- 284
	local lineIndent = getLeadingWhitespace(line) -- 286
	local j = 0 -- 287
	local maxLen = math.min(#lineIndent, #indent) -- 288
	while j < maxLen and __TS__StringAccess(lineIndent, j) == __TS__StringAccess(indent, j) do -- 288
		j = j + 1 -- 290
	end -- 290
	return __TS__StringSubstring(line, j) -- 292
end -- 282
local function dedentLines(lines) -- 295
	local indent = getCommonIndentPrefix(lines) -- 296
	return { -- 297
		indent = indent, -- 298
		lines = __TS__ArrayMap( -- 299
			lines, -- 299
			function(____, line) return removeIndentPrefix(line, indent) end -- 299
		) -- 299
	} -- 299
end -- 295
local function findWhitespaceTolerantReplacement(content, oldStr, newStr) -- 303
	local function foldWhitespace(text, withMap) -- 309
		local parts = {} -- 310
		local map = {} -- 311
		local i = 0 -- 312
		while i < #text do -- 312
			local ch = __TS__StringAccess(text, i) -- 314
			if ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 314
				local start = i -- 316
				while i < #text do -- 316
					local next = __TS__StringAccess(text, i) -- 318
					if next ~= " " and next ~= "\t" and next ~= "\n" and next ~= "\r" then -- 318
						break -- 319
					end -- 319
					i = i + 1 -- 320
				end -- 320
				parts[#parts + 1] = " " -- 322
				if withMap then -- 322
					map[#map + 1] = {char = " ", start = start, ["end"] = i} -- 323
				end -- 323
			else -- 323
				parts[#parts + 1] = ch -- 325
				if withMap then -- 325
					map[#map + 1] = {char = ch, start = i, ["end"] = i + 1} -- 326
				end -- 326
				i = i + 1 -- 327
			end -- 327
		end -- 327
		return { -- 330
			text = table.concat(parts, ""), -- 330
			map = map -- 330
		} -- 330
	end -- 309
	local foldedContent = foldWhitespace(content, true) -- 332
	local foldedOld = __TS__StringTrim(foldWhitespace(oldStr, false).text) -- 333
	if foldedOld == "" then -- 333
		return {success = false, message = "old_str not found in file"} -- 335
	end -- 335
	local matches = {} -- 337
	local pos = 0 -- 338
	while true do -- 338
		local idx = (string.find( -- 340
			foldedContent.text, -- 340
			foldedOld, -- 340
			math.max(pos + 1, 1), -- 340
			true -- 340
		) or 0) - 1 -- 340
		if idx < 0 then -- 340
			break -- 341
		end -- 341
		local lastIdx = idx + #foldedOld - 1 -- 342
		local startMap = foldedContent.map[idx + 1] -- 343
		local endMap = foldedContent.map[lastIdx + 1] -- 344
		if startMap ~= nil and endMap ~= nil then -- 344
			matches[#matches + 1] = {start = startMap.start, ["end"] = endMap["end"]} -- 346
		end -- 346
		pos = idx + #foldedOld -- 348
	end -- 348
	if #matches == 0 then -- 348
		return {success = false, message = "old_str not found in file"} -- 351
	end -- 351
	if #matches > 1 then -- 351
		return { -- 354
			success = false, -- 355
			message = ("old_str appears " .. tostring(#matches)) .. " times in file after whitespace normalization. Please provide more context to uniquely identify the target location." -- 356
		} -- 356
	end -- 356
	local match = matches[1] -- 359
	return { -- 360
		success = true, -- 361
		content = (__TS__StringSubstring(content, 0, match.start) .. newStr) .. __TS__StringSubstring(content, match["end"]) -- 362
	} -- 362
end -- 303
function ____exports.findIndentTolerantReplacement(content, oldStr, newStr) -- 366
	local contentLines = __TS__StringSplit(content, "\n") -- 371
	local oldLines = __TS__StringSplit(oldStr, "\n") -- 372
	if #oldLines == 0 then -- 372
		return {success = false, message = "old_str not found in file"} -- 374
	end -- 374
	local dedentedOld = dedentLines(oldLines) -- 376
	local dedentedOldText = table.concat(dedentedOld.lines, "\n") -- 377
	local dedentedNew = dedentLines(__TS__StringSplit(newStr, "\n")) -- 378
	local matches = {} -- 379
	do -- 379
		local start = 0 -- 380
		while start <= #contentLines - #oldLines do -- 380
			local candidateLines = __TS__ArraySlice(contentLines, start, start + #oldLines) -- 381
			local dedentedCandidate = dedentLines(candidateLines) -- 382
			if table.concat(dedentedCandidate.lines, "\n") == dedentedOldText then -- 382
				matches[#matches + 1] = {start = start, ["end"] = start + #oldLines, indent = dedentedCandidate.indent} -- 384
			end -- 384
			start = start + 1 -- 380
		end -- 380
	end -- 380
	if #matches == 0 then -- 380
		return findWhitespaceTolerantReplacement(content, oldStr, newStr) -- 392
	end -- 392
	if #matches > 1 then -- 392
		return { -- 395
			success = false, -- 396
			message = ("old_str appears " .. tostring(#matches)) .. " times in file after indentation normalization. Please provide more context to uniquely identify the target location." -- 397
		} -- 397
	end -- 397
	local match = matches[1] -- 400
	local rebuiltNewLines = __TS__ArrayMap( -- 401
		dedentedNew.lines, -- 401
		function(____, line) return line == "" and "" or match.indent .. line end -- 401
	) -- 401
	local ____array_7 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(contentLines, 0, match.start))) -- 401
	__TS__SparseArrayPush( -- 401
		____array_7, -- 401
		table.unpack(rebuiltNewLines) -- 404
	) -- 404
	__TS__SparseArrayPush( -- 404
		____array_7, -- 404
		table.unpack(__TS__ArraySlice(contentLines, match["end"])) -- 405
	) -- 405
	local nextLines = {__TS__SparseArraySpread(____array_7)} -- 402
	return { -- 407
		success = true, -- 407
		content = table.concat(nextLines, "\n") -- 407
	} -- 407
end -- 366
local function previewText(text, maxLen) -- 410
	if maxLen == nil then -- 410
		maxLen = 200 -- 410
	end -- 410
	if text == "" then -- 410
		return "" -- 411
	end -- 411
	local compact = __TS__StringReplace( -- 412
		__TS__StringReplace(text, "\r", "\\r"), -- 412
		"\n", -- 412
		"\\n" -- 412
	) -- 412
	if #compact <= maxLen then -- 412
		return compact -- 413
	end -- 413
	return __TS__StringSlice(compact, 0, maxLen) .. "..." -- 414
end -- 410
function ____exports.safeJsonEncode(value, format, emptyAsArray, numAsStr, maxDepth) -- 451
	if format == nil then -- 451
		format = false -- 451
	end -- 451
	if emptyAsArray == nil then -- 451
		emptyAsArray = true -- 451
	end -- 451
	if numAsStr == nil then -- 451
		numAsStr = false -- 451
	end -- 451
	if maxDepth == nil then -- 451
		maxDepth = 128 -- 451
	end -- 451
	return json.encode( -- 452
		sanitizeJSONValue(value), -- 453
		format, -- 454
		emptyAsArray, -- 455
		numAsStr, -- 456
		maxDepth -- 457
	) -- 457
end -- 451
local function encodeStableJSONValue(value, emptyAsArray, depth) -- 461
	if depth > 128 then -- 461
		error("Too many nested JSON values") -- 462
	end -- 462
	if __TS__ArrayIsArray(value) then -- 462
		return ("[" .. table.concat( -- 464
			__TS__ArrayMap( -- 464
				value, -- 464
				function(____, item) return encodeStableJSONValue(item, emptyAsArray, depth + 1) end -- 464
			), -- 464
			"," -- 464
		)) .. "]" -- 464
	end -- 464
	if type(value) == "table" then -- 464
		local record = value -- 467
		local keys = __TS__ObjectKeys(record) -- 468
		if #keys == 0 then -- 468
			return emptyAsArray and "[]" or "{}" -- 469
		end -- 469
		local fields = {} -- 470
		__TS__ArraySort(keys) -- 471
		for ____, key in ipairs(keys) do -- 472
			if type(key) ~= "string" then -- 472
				error("JSON object keys must be strings") -- 473
			end -- 473
			local name = encodeStableJSONValue(key, emptyAsArray, depth + 1) -- 474
			fields[#fields + 1] = (name .. ":") .. encodeStableJSONValue(record[key], emptyAsArray, depth + 1) -- 475
		end -- 475
		return ("{" .. table.concat(fields, ",")) .. "}" -- 477
	end -- 477
	local encoded, err = ____exports.safeJsonEncode(value, false, emptyAsArray) -- 479
	if encoded == nil then -- 479
		error(err or "JSON value could not be encoded") -- 480
	end -- 480
	return encoded -- 481
end -- 461
--- Keep nested schema and message fields stable when Lua's hash seed changes.
function ____exports.safeStableJsonEncode(value, emptyAsArray) -- 485
	if emptyAsArray == nil then -- 485
		emptyAsArray = true -- 485
	end -- 485
	local ok, result = pcall(function() return encodeStableJSONValue(value, emptyAsArray, 0) end) -- 486
	if ok then -- 486
		return result, nil -- 487
	end -- 487
	return nil, tostring(result) -- 488
end -- 485
local function isPlainRecord(value) -- 499
	return type(value) == "table" and value ~= nil and not __TS__ArrayIsArray(value) -- 500
end -- 499
local function normalizeLLMJSONResponse(text) -- 503
	return __TS__StringTrim(text) -- 504
end -- 503
local function utf8TakeHead(text, maxChars) -- 507
	if maxChars <= 0 or text == "" then -- 507
		return "" -- 508
	end -- 508
	local nextPos = utf8.offset(text, maxChars + 1) -- 509
	if nextPos == nil then -- 509
		return text -- 510
	end -- 510
	return string.sub(text, 1, nextPos - 1) -- 511
end -- 507
local function utf8TakeTail(text, maxChars) -- 514
	if maxChars <= 0 or text == "" then -- 514
		return "" -- 515
	end -- 515
	local charLen = utf8.len(text) -- 516
	if charLen == nil or charLen <= maxChars then -- 516
		return text -- 517
	end -- 517
	local startChar = math.max(1, charLen - maxChars + 1) -- 518
	local startPos = utf8.offset(text, startChar) -- 519
	if startPos == nil then -- 519
		return text -- 520
	end -- 520
	return string.sub(text, startPos) -- 521
end -- 514
function ____exports.estimateTextTokens(text) -- 524
	if text == "" then -- 524
		return 0 -- 525
	end -- 525
	return App:estimateTokens(text) -- 526
end -- 524
local function estimateMessagesTokens(messages) -- 529
	local total = 0 -- 530
	do -- 530
		local i = 0 -- 531
		while i < #messages do -- 531
			local message = messages[i + 1] -- 532
			total = total + 8 -- 533
			total = total + ____exports.estimateTextTokens(message.role or "") -- 534
			total = total + ____exports.estimateTextTokens(message.content or "") -- 535
			total = total + ____exports.estimateTextTokens(message.name or "") -- 536
			total = total + ____exports.estimateTextTokens(message.tool_call_id or "") -- 537
			total = total + ____exports.estimateTextTokens(message.reasoning_content or "") -- 538
			local toolCallsText = ____exports.safeStableJsonEncode(message.tool_calls or ({})) -- 539
			total = total + ____exports.estimateTextTokens(toolCallsText or "") -- 540
			i = i + 1 -- 531
		end -- 531
	end -- 531
	return total -- 542
end -- 529
local function estimateOptionsTokens(options) -- 545
	local text = ____exports.safeStableJsonEncode(options) -- 546
	return text and ____exports.estimateTextTokens(text) or 0 -- 547
end -- 545
local function getReservedOutputTokens(options, contextWindow) -- 550
	local explicitMax = type(options.max_tokens) == "number" and math.floor(options.max_tokens) or (type(options.max_completion_tokens) == "number" and math.floor(options.max_completion_tokens) or 0) -- 551
	if explicitMax > 0 then -- 551
		return math.max(256, explicitMax) -- 556
	end -- 556
	return math.max( -- 557
		1024, -- 557
		math.floor(contextWindow * 0.2) -- 557
	) -- 557
end -- 550
--- Plan an Agent decision without treating its configured maximum output as used input.
function ____exports.planAgentDecisionRequest(messages, options, config) -- 561
	local contextWindow = config.contextWindow > 0 and math.floor(config.contextWindow) or 64000 -- 562
	local requestOptions = __TS__ObjectAssign( -- 563
		{}, -- 563
		____exports.applyCustomLLMOptions(options, config.customOptions) -- 563
	) -- 563
	local outputField = type(requestOptions.max_completion_tokens) == "number" and "max_completion_tokens" or "max_tokens" -- 564
	local configuredOutput = requestOptions[outputField] -- 565
	local outputCeiling = type(configuredOutput) == "number" and configuredOutput >= 1 and math.floor(configuredOutput) or getReservedOutputTokens({}, contextWindow) -- 566
	__TS__Delete(requestOptions, "max_tokens") -- 570
	__TS__Delete(requestOptions, "max_completion_tokens") -- 571
	requestOptions[outputField] = outputCeiling -- 572
	local messagesTokens = estimateMessagesTokens(messages) -- 573
	local structuralOverhead = math.max(256, #messages * 16) -- 574
	local fixedTokens = estimateOptionsTokens(requestOptions) + structuralOverhead -- 575
	local usedTokens = messagesTokens + fixedTokens -- 576
	local safetyMargin = 256 -- 577
	local minimumOutput = math.max( -- 578
		256, -- 578
		math.min(1024, outputCeiling) -- 578
	) -- 578
	local inputBudget = math.max(0, contextWindow - fixedTokens - safetyMargin - minimumOutput) -- 579
	local outputLimit = math.min( -- 580
		outputCeiling, -- 580
		math.max(0, contextWindow - usedTokens - safetyMargin) -- 580
	) -- 580
	requestOptions[outputField] = outputLimit -- 581
	return { -- 582
		options = requestOptions, -- 582
		contextWindow = contextWindow, -- 582
		messagesTokens = messagesTokens, -- 582
		structuralOverhead = structuralOverhead, -- 582
		usedTokens = usedTokens, -- 582
		inputBudget = inputBudget, -- 582
		outputLimit = outputLimit -- 582
	} -- 582
end -- 561
function ____exports.getInputTokenBudget(messages, options, config) -- 585
	local contextWindow = config.contextWindow > 0 and math.floor(config.contextWindow) or 64000 -- 586
	local reservedOutputTokens = getReservedOutputTokens(options, contextWindow) -- 589
	local optionTokens = estimateOptionsTokens(options) -- 590
	local structuralOverhead = math.max(256, #messages * 16) -- 591
	return math.max(0, contextWindow - reservedOutputTokens - optionTokens - structuralOverhead) -- 592
end -- 585
function ____exports.clipTextToTokenBudget(text, budgetTokens) -- 595
	if budgetTokens <= 0 or text == "" then -- 595
		return "" -- 596
	end -- 596
	local estimated = ____exports.estimateTextTokens(text) -- 597
	if estimated <= budgetTokens then -- 597
		return text -- 598
	end -- 598
	local marker = "\n...\n" -- 602
	if ____exports.estimateTextTokens(marker) > budgetTokens then -- 602
		return "" -- 603
	end -- 603
	local characters = utf8.len(text) -- 604
	if characters == nil then -- 604
		return "" -- 605
	end -- 605
	local low = 0 -- 606
	local high = characters -- 607
	local best = marker -- 608
	while low <= high do -- 608
		local keep = math.floor((low + high) / 2) -- 610
		local head = math.floor(keep * 0.35) -- 611
		local candidate = (utf8TakeHead(text, head) .. marker) .. utf8TakeTail(text, keep - head) -- 612
		if ____exports.estimateTextTokens(candidate) <= budgetTokens then -- 612
			best = candidate -- 614
			low = keep + 1 -- 615
		else -- 615
			high = keep - 1 -- 617
		end -- 617
	end -- 617
	return best -- 620
end -- 595
local function isXMLWhitespaceChar(ch) -- 623
	return ch == " " or ch == "\t" or ch == "\n" or ch == "\r" -- 624
end -- 623
local function findLineStart(value, from) -- 627
	local i = from -- 628
	while i >= 0 do -- 628
		if __TS__StringAccess(value, i) == "\n" then -- 628
			return i + 1 -- 630
		end -- 630
		i = i - 1 -- 631
	end -- 631
	return 0 -- 633
end -- 627
local function findLastLiteral(text, needle) -- 636
	if needle == "" then -- 636
		return #text -- 637
	end -- 637
	local last = -1 -- 638
	local from = 0 -- 639
	while from <= #text - #needle do -- 639
		local pos = (string.find( -- 641
			text, -- 641
			needle, -- 641
			math.max(from + 1, 1), -- 641
			true -- 641
		) or 0) - 1 -- 641
		if pos < 0 then -- 641
			break -- 642
		end -- 642
		last = pos -- 643
		from = pos + 1 -- 644
	end -- 644
	return last -- 646
end -- 636
local function unwrapXMLRawText(text) -- 649
	local trimmed = __TS__StringTrim(text) -- 650
	if __TS__StringStartsWith(trimmed, "<![CDATA[") and __TS__StringEndsWith(trimmed, "]]>") then -- 650
		return __TS__StringSlice(trimmed, 9, #trimmed - 3) -- 652
	end -- 652
	return text -- 654
end -- 649
local function readSimpleXMLTagName(source, openStart, openEnd) -- 657
	local rawTag = __TS__StringTrim(__TS__StringSlice(source, openStart + 1, openEnd)) -- 658
	if rawTag == "" then -- 658
		return { -- 660
			success = false, -- 660
			message = "invalid xml: empty tag at offset " .. tostring(openStart) -- 660
		} -- 660
	end -- 660
	local selfClosing = false -- 662
	local tagText = rawTag -- 663
	if __TS__StringEndsWith(tagText, "/") then -- 663
		selfClosing = true -- 665
		tagText = __TS__StringTrim(__TS__StringSlice(tagText, 0, #tagText - 1)) -- 666
	end -- 666
	local tagName = "" -- 668
	do -- 668
		local i = 0 -- 669
		while i < #tagText do -- 669
			local ch = __TS__StringAccess(tagText, i) -- 670
			if isXMLWhitespaceChar(ch) or ch == "/" then -- 670
				break -- 671
			end -- 671
			tagName = tagName .. ch -- 672
			i = i + 1 -- 669
		end -- 669
	end -- 669
	if tagName == "" then -- 669
		return {success = false, message = ("invalid xml: unsupported tag syntax <" .. rawTag) .. ">"} -- 675
	end -- 675
	return {success = true, tagName = tagName, selfClosing = selfClosing} -- 677
end -- 657
local function findMatchingXMLClose(source, tagName, contentStart) -- 680
	local sameOpenPrefix = "<" .. tagName -- 681
	local sameCloseToken = ("</" .. tagName) .. ">" -- 682
	local pos = contentStart -- 683
	local depth = 1 -- 684
	while pos < #source do -- 684
		do -- 684
			local lt = (string.find( -- 686
				source, -- 686
				"<", -- 686
				math.max(pos + 1, 1), -- 686
				true -- 686
			) or 0) - 1 -- 686
			if lt < 0 then -- 686
				break -- 687
			end -- 687
			if __TS__StringStartsWith(source, "<![CDATA[", lt) then -- 687
				local cdataEnd = (string.find( -- 689
					source, -- 689
					"]]>", -- 689
					math.max(lt + 9 + 1, 1), -- 689
					true -- 689
				) or 0) - 1 -- 689
				if cdataEnd < 0 then -- 689
					return {success = false, message = "invalid xml: unterminated CDATA"} -- 690
				end -- 690
				pos = cdataEnd + 3 -- 691
				goto __continue167 -- 692
			end -- 692
			if __TS__StringStartsWith(source, "<!--", lt) then
				local commentEnd = (string.find( -- 695
					source, -- 695
					"-->",
					math.max(lt + 4 + 1, 1), -- 695
					true -- 695
				) or 0) - 1 -- 695
				if commentEnd < 0 then -- 695
					return {success = false, message = "invalid xml: unterminated comment"} -- 696
				end -- 696
				pos = commentEnd + 3 -- 697
				goto __continue167 -- 698
			end -- 698
			if __TS__StringStartsWith(source, sameCloseToken, lt) then -- 698
				depth = depth - 1 -- 701
				if depth == 0 then -- 701
					return {success = true, closeStart = lt} -- 702
				end -- 702
				pos = lt + #sameCloseToken -- 703
				goto __continue167 -- 704
			end -- 704
			if __TS__StringStartsWith(source, sameOpenPrefix, lt) then -- 704
				local openEnd = (string.find( -- 707
					source, -- 707
					">", -- 707
					math.max(lt + 1, 1), -- 707
					true -- 707
				) or 0) - 1 -- 707
				if openEnd < 0 then -- 707
					return {success = false, message = "invalid xml: unterminated opening tag"} -- 708
				end -- 708
				local tagInfo = readSimpleXMLTagName(source, lt, openEnd) -- 709
				if not tagInfo.success then -- 709
					return tagInfo -- 710
				end -- 710
				if tagInfo.tagName == tagName and not tagInfo.selfClosing then -- 710
					depth = depth + 1 -- 712
				end -- 712
				pos = openEnd + 1 -- 714
				goto __continue167 -- 715
			end -- 715
			local genericEnd = (string.find( -- 717
				source, -- 717
				">", -- 717
				math.max(lt + 1, 1), -- 717
				true -- 717
			) or 0) - 1 -- 717
			if genericEnd < 0 then -- 717
				return {success = false, message = "invalid xml: unterminated nested tag"} -- 718
			end -- 718
			pos = genericEnd + 1 -- 719
		end -- 719
		::__continue167:: -- 719
	end -- 719
	return {success = false, message = ("invalid xml: missing closing tag </" .. tagName) .. ">"} -- 721
end -- 680
function ____exports.extractXMLFromText(text) -- 724
	local source = __TS__StringTrim(text) -- 725
	local function extractFencedBlock(fence) -- 726
		if not __TS__StringStartsWith(source, fence) then -- 726
			return nil -- 727
		end -- 727
		local firstLineEnd = (string.find( -- 728
			source, -- 728
			"\n", -- 728
			math.max(1, 1), -- 728
			true -- 728
		) or 0) - 1 -- 728
		if firstLineEnd < 0 then -- 728
			return nil -- 729
		end -- 729
		local searchPos = firstLineEnd + 1 -- 730
		local closingFencePositions = {} -- 731
		while searchPos < #source do -- 731
			local ____end = (string.find( -- 733
				source, -- 733
				"```", -- 733
				math.max(searchPos + 1, 1), -- 733
				true -- 733
			) or 0) - 1 -- 733
			if ____end < 0 then -- 733
				break -- 734
			end -- 734
			local lineStart = findLineStart(source, ____end - 1) -- 735
			local lineEnd = (string.find( -- 736
				source, -- 736
				"\n", -- 736
				math.max(____end + 1, 1), -- 736
				true -- 736
			) or 0) - 1 -- 736
			local actualLineEnd = lineEnd >= 0 and lineEnd or #source -- 737
			if __TS__StringTrim(__TS__StringSlice(source, lineStart, actualLineEnd)) == "```" then -- 737
				closingFencePositions[#closingFencePositions + 1] = ____end -- 739
			end -- 739
			searchPos = ____end + 1 -- 741
		end -- 741
		do -- 741
			local i = #closingFencePositions - 1 -- 743
			while i >= 0 do -- 743
				do -- 743
					local closingFencePos = closingFencePositions[i + 1] -- 744
					local afterFence = __TS__StringTrim(__TS__StringSlice(source, closingFencePos + 3)) -- 745
					if afterFence ~= "" then -- 745
						goto __continue188 -- 746
					end -- 746
					return __TS__StringTrim(__TS__StringSlice(source, firstLineEnd + 1, closingFencePos)) -- 747
				end -- 747
				::__continue188:: -- 747
				i = i - 1 -- 743
			end -- 743
		end -- 743
		return nil -- 749
	end -- 726
	local xmlBlock = extractFencedBlock("```xml") -- 751
	if xmlBlock ~= nil then -- 751
		return xmlBlock -- 752
	end -- 752
	local genericBlock = extractFencedBlock("```") -- 753
	if genericBlock ~= nil then -- 753
		return genericBlock -- 754
	end -- 754
	return source -- 755
end -- 724
function ____exports.parseSimpleXMLChildren(source) -- 758
	local result = {} -- 759
	local pos = 0 -- 760
	while pos < #source do -- 760
		do -- 760
			while pos < #source and isXMLWhitespaceChar(__TS__StringAccess(source, pos)) do -- 760
				pos = pos + 1 -- 762
			end -- 762
			if pos >= #source then -- 762
				break -- 763
			end -- 763
			if __TS__StringAccess(source, pos) ~= "<" then -- 763
				return { -- 765
					success = false, -- 765
					message = "invalid xml: expected tag at offset " .. tostring(pos) -- 765
				} -- 765
			end -- 765
			if __TS__StringStartsWith(source, "</", pos) then -- 765
				return { -- 768
					success = false, -- 768
					message = "invalid xml: unexpected closing tag at offset " .. tostring(pos) -- 768
				} -- 768
			end -- 768
			local openEnd = (string.find( -- 770
				source, -- 770
				">", -- 770
				math.max(pos + 1, 1), -- 770
				true -- 770
			) or 0) - 1 -- 770
			if openEnd < 0 then -- 770
				return {success = false, message = "invalid xml: unterminated opening tag"} -- 772
			end -- 772
			local tagInfo = readSimpleXMLTagName(source, pos, openEnd) -- 774
			if not tagInfo.success then -- 774
				return tagInfo -- 775
			end -- 775
			if tagInfo.selfClosing then -- 775
				result[tagInfo.tagName] = "" -- 777
				pos = openEnd + 1 -- 778
				goto __continue193 -- 779
			end -- 779
			local closeRes = findMatchingXMLClose(source, tagInfo.tagName, openEnd + 1) -- 781
			if not closeRes.success then -- 781
				return closeRes -- 782
			end -- 782
			local closeToken = ("</" .. tagInfo.tagName) .. ">" -- 783
			result[tagInfo.tagName] = unwrapXMLRawText(__TS__StringSlice(source, openEnd + 1, closeRes.closeStart)) -- 784
			pos = closeRes.closeStart + #closeToken -- 785
		end -- 785
		::__continue193:: -- 785
	end -- 785
	return {success = true, obj = result} -- 787
end -- 758
function ____exports.parseXMLObjectFromText(text, rootTag) -- 790
	local xmlText = ____exports.extractXMLFromText(text) -- 791
	local rootOpen = ("<" .. rootTag) .. ">" -- 792
	local rootClose = ("</" .. rootTag) .. ">" -- 793
	local start = (string.find(xmlText, rootOpen, nil, true) or 0) - 1 -- 794
	local ____end = findLastLiteral(xmlText, rootClose) -- 795
	if start < 0 or ____end < start then -- 795
		return {success = false, message = ("invalid xml: missing <" .. rootTag) .. "> root"} -- 797
	end -- 797
	local beforeRoot = __TS__StringTrim(__TS__StringSlice(xmlText, 0, start)) -- 799
	local afterRoot = __TS__StringTrim(__TS__StringSlice(xmlText, ____end + #rootClose)) -- 800
	if beforeRoot ~= "" or afterRoot ~= "" then -- 800
		return {success = false, message = "invalid xml: root must be the only top-level block"} -- 802
	end -- 802
	local rootContent = __TS__StringSlice(xmlText, start + #rootOpen, ____end) -- 804
	return ____exports.parseSimpleXMLChildren(rootContent) -- 805
end -- 790
function ____exports.fitMessagesToContext(messages, options, config) -- 808
	local modelName = string.lower(config.model) -- 815
	local shouldEchoReasoningContent = __TS__ArraySome( -- 816
		messages, -- 816
		function(____, message) return type(message.reasoning_content) == "string" end -- 816
	) or (normalizeReasoningEffort(config.reasoningEffort) or "") ~= "" or __TS__StringIncludes(modelName, "reasoner") or __TS__StringIncludes(modelName, "thinking") -- 816
	local cloned = __TS__ArrayMap( -- 820
		messages, -- 820
		function(____, message) -- 820
			local clonedMessage = __TS__ObjectAssign({}, message) -- 821
			if shouldEchoReasoningContent and clonedMessage.role == "assistant" and type(clonedMessage.reasoning_content) ~= "string" then -- 821
				clonedMessage.reasoning_content = "" -- 827
			end -- 827
			return clonedMessage -- 829
		end -- 820
	) -- 820
	local budgetTokens = ____exports.getInputTokenBudget(cloned, options, config) -- 831
	local originalTokens = estimateMessagesTokens(cloned) -- 832
	if originalTokens <= budgetTokens then -- 832
		return { -- 834
			messages = cloned, -- 835
			trimmed = false, -- 836
			originalTokens = originalTokens, -- 837
			fittedTokens = originalTokens, -- 838
			budgetTokens = budgetTokens -- 839
		} -- 839
	end -- 839
	local function roleOverhead(message) -- 843
		return ____exports.estimateTextTokens(message.role or "") + 8 -- 843
	end -- 843
	local fixedOverhead = 0 -- 844
	local contentIndexes = {} -- 845
	do -- 845
		local i = 0 -- 846
		while i < #cloned do -- 846
			fixedOverhead = fixedOverhead + roleOverhead(cloned[i + 1]) -- 847
			contentIndexes[#contentIndexes + 1] = i -- 848
			i = i + 1 -- 846
		end -- 846
	end -- 846
	local contentBudget = math.max(64, budgetTokens - fixedOverhead) -- 850
	if #contentIndexes == 1 then -- 850
		local idx = contentIndexes[1] -- 852
		cloned[idx + 1].content = ____exports.clipTextToTokenBudget(cloned[idx + 1].content or "", contentBudget) -- 853
		local fittedTokens = estimateMessagesTokens(cloned) -- 854
		return { -- 855
			messages = cloned, -- 856
			trimmed = true, -- 857
			originalTokens = originalTokens, -- 858
			fittedTokens = fittedTokens, -- 859
			budgetTokens = budgetTokens -- 860
		} -- 860
	end -- 860
	local nonSystemIndexes = {} -- 864
	local systemIndexes = {} -- 865
	do -- 865
		local i = 0 -- 866
		while i < #cloned do -- 866
			if cloned[i + 1].role == "system" then -- 866
				systemIndexes[#systemIndexes + 1] = i -- 867
			else -- 867
				nonSystemIndexes[#nonSystemIndexes + 1] = i -- 868
			end -- 868
			i = i + 1 -- 866
		end -- 866
	end -- 866
	local ____array_8 = __TS__SparseArrayNew(table.unpack(nonSystemIndexes)) -- 866
	__TS__SparseArrayPush( -- 866
		____array_8, -- 866
		table.unpack(systemIndexes) -- 870
	) -- 870
	local priorityIndexes = {__TS__SparseArraySpread(____array_8)} -- 870
	local remainingContentBudget = contentBudget -- 871
	do -- 871
		local i = #priorityIndexes - 1 -- 872
		while i >= 0 do -- 872
			local idx = priorityIndexes[i + 1] -- 873
			local message = cloned[idx + 1] -- 874
			local minBudget = message.role == "system" and 96 or 192 -- 875
			local target = math.max( -- 876
				minBudget, -- 876
				math.floor(remainingContentBudget / math.max(1, i + 1)) -- 876
			) -- 876
			message.content = ____exports.clipTextToTokenBudget(message.content or "", target) -- 877
			remainingContentBudget = remainingContentBudget - ____exports.estimateTextTokens(message.content or "") -- 878
			remainingContentBudget = math.max(0, remainingContentBudget) -- 879
			i = i - 1 -- 872
		end -- 872
	end -- 872
	local fittedTokens = estimateMessagesTokens(cloned) -- 882
	if fittedTokens > budgetTokens then -- 882
		do -- 882
			local i = 0 -- 884
			while i < #priorityIndexes and fittedTokens > budgetTokens do -- 884
				local idx = priorityIndexes[i + 1] -- 885
				local message = cloned[idx + 1] -- 886
				local currentTokens = ____exports.estimateTextTokens(message.content or "") -- 887
				local excess = fittedTokens - budgetTokens -- 888
				local nextBudget = math.max(message.role == "system" and 48 or 96, currentTokens - excess - 16) -- 889
				message.content = ____exports.clipTextToTokenBudget(message.content or "", nextBudget) -- 890
				fittedTokens = estimateMessagesTokens(cloned) -- 891
				i = i + 1 -- 884
			end -- 884
		end -- 884
	end -- 884
	if fittedTokens > budgetTokens then -- 884
		do -- 884
			local i = 0 -- 895
			while i < #priorityIndexes and fittedTokens > budgetTokens do -- 895
				do -- 895
					local idx = priorityIndexes[i + 1] -- 896
					if cloned[idx + 1].role == "system" then -- 896
						goto __continue225 -- 897
					end -- 897
					cloned[idx + 1].content = ____exports.clipTextToTokenBudget(cloned[idx + 1].content or "", 48) -- 898
					fittedTokens = estimateMessagesTokens(cloned) -- 899
				end -- 899
				::__continue225:: -- 899
				i = i + 1 -- 895
			end -- 895
		end -- 895
	end -- 895
	return { -- 902
		messages = cloned, -- 903
		trimmed = true, -- 904
		originalTokens = originalTokens, -- 905
		fittedTokens = fittedTokens, -- 906
		budgetTokens = budgetTokens -- 907
	} -- 907
end -- 808
local function postLLM(messages, url, apiKey, model, options, stream, customOptions, receiver, stopToken, studioGateway) -- 911
	local requestTimeout = stream and LLM_STREAM_TIMEOUT or LLM_TIMEOUT -- 923
	local requestOptions = ____exports.applyCustomLLMOptions(options, customOptions) -- 924
	local data = __TS__ObjectAssign({model = model}, requestOptions, {messages = messages, stream = stream}) -- 925
	local studioRequestId = studioGateway and ____exports.createStudioModelRequestId() or nil -- 931
	if stopToken == nil then -- 931
		stopToken = {stopped = false} -- 932
	end -- 932
	return __TS__New( -- 933
		__TS__Promise, -- 933
		function(____, resolve, reject) -- 933
			local requestId = 0 -- 934
			local settled = false -- 935
			local function finishResolve(text) -- 936
				if settled then -- 936
					return -- 937
				end -- 937
				settled = true -- 938
				resolve(nil, text) -- 939
			end -- 936
			local function finishReject(err) -- 941
				if settled then -- 941
					return -- 942
				end -- 942
				settled = true -- 943
				reject(nil, err) -- 944
			end -- 941
			Director.systemScheduler:schedule(function() -- 946
				if not settled then -- 946
					if stopToken.stopped then -- 946
						if requestId ~= 0 then -- 946
							HttpClient:cancel(requestId) -- 950
							requestId = 0 -- 951
						end -- 951
						finishReject("request cancelled") -- 953
						return true -- 954
					end -- 954
					return false -- 956
				end -- 956
				return true -- 958
			end) -- 946
			Director.systemScheduler:schedule(once(function() -- 960
				emit( -- 961
					"LLM_IN", -- 961
					table.concat( -- 961
						__TS__ArrayMap( -- 961
							messages, -- 961
							function(____, m, i) return (tostring(i) .. ": ") .. tostring(m.content) end -- 961
						), -- 961
						"\n" -- 961
					) -- 961
				) -- 961
				local jsonStr, err = ____exports.safeStableJsonEncode(data) -- 962
				if jsonStr ~= nil then -- 962
					local headers = { -- 964
						"Authorization: Bearer " .. apiKey, -- 965
						"Content-Type: application/json", -- 966
						receiver and "Accept: text/event-stream" or "Accept: application/json", -- 967
						table.unpack(studioRequestId and ({"X-Studio-Model-Request-Id: " .. studioRequestId}) or ({})) -- 968
					} -- 968
					requestId = receiver and HttpClient:post( -- 970
						url, -- 971
						headers, -- 971
						jsonStr, -- 971
						requestTimeout, -- 971
						function(data) -- 971
							if stopToken.stopped then -- 971
								return true -- 972
							end -- 972
							return receiver(data) -- 973
						end, -- 971
						function(data) -- 974
							requestId = 0 -- 975
							if data ~= nil then -- 975
								finishResolve(data) -- 977
							else -- 977
								finishReject("failed to get http response") -- 979
							end -- 979
						end -- 974
					) or HttpClient:post( -- 974
						url, -- 982
						headers, -- 982
						jsonStr, -- 982
						requestTimeout, -- 982
						function(data) -- 982
							requestId = 0 -- 983
							if stopToken.stopped then -- 983
								finishReject("request cancelled") -- 985
								return -- 986
							end -- 986
							if data ~= nil then -- 986
								finishResolve(data) -- 989
							else -- 989
								finishReject("failed to get http response") -- 991
							end -- 991
						end -- 982
					) -- 982
					if requestId == 0 then -- 982
						finishReject("failed to schedule http request") -- 995
					elseif stopToken.stopped then -- 995
						HttpClient:cancel(requestId) -- 997
						requestId = 0 -- 998
						finishReject("request cancelled") -- 999
					end -- 999
				else -- 999
					finishReject(err) -- 1002
				end -- 1002
			end)) -- 960
		end -- 933
	) -- 933
end -- 911
function ____exports.createSSEJSONParser(opts) -- 1012
	local buffer = "" -- 1017
	local eventDataLines = {} -- 1018
	local function flushEventIfAny() -- 1020
		if #eventDataLines == 0 then -- 1020
			return -- 1021
		end -- 1021
		local dataPayload = table.concat(eventDataLines, "\n") -- 1023
		eventDataLines = {} -- 1024
		if dataPayload == "[DONE]" then -- 1024
			local ____opt_9 = opts.onDone -- 1024
			if ____opt_9 ~= nil then -- 1024
				____opt_9(dataPayload) -- 1027
			end -- 1027
			return -- 1028
		end -- 1028
		local obj, err = ____exports.safeJsonDecode(dataPayload) -- 1031
		if err == nil then -- 1031
			opts.onJSON(obj, dataPayload) -- 1033
		else -- 1033
			local ____opt_11 = opts.onError -- 1033
			if ____opt_11 ~= nil then -- 1033
				____opt_11(err, {raw = dataPayload}) -- 1035
			end -- 1035
		end -- 1035
	end -- 1020
	local function append(chunk) -- 1039
		buffer = buffer .. chunk -- 1040
	end -- 1039
	local function drain(maxLines) -- 1043
		local processedLines = 0 -- 1044
		while maxLines == nil or processedLines < maxLines do -- 1044
			do -- 1044
				local nl = (string.find(buffer, "\n", nil, true) or 0) - 1 -- 1046
				if nl < 0 then -- 1046
					break -- 1047
				end -- 1047
				processedLines = processedLines + 1 -- 1048
				local line = __TS__StringSlice(buffer, 0, nl) -- 1050
				buffer = __TS__StringSlice(buffer, nl + 1) -- 1051
				if __TS__StringEndsWith(line, "\r") then -- 1051
					line = string.sub(line, 1, -2) -- 1053
				end -- 1053
				if line == "" then -- 1053
					flushEventIfAny() -- 1056
					goto __continue260 -- 1057
				end -- 1057
				if __TS__StringStartsWith(line, ":") then -- 1057
					goto __continue260 -- 1061
				end -- 1061
				if __TS__StringStartsWith(line, "data:") then -- 1061
					local v = string.sub(line, 6) -- 1064
					if __TS__StringStartsWith(v, " ") then -- 1064
						v = string.sub(v, 2) -- 1065
					end -- 1065
					eventDataLines[#eventDataLines + 1] = v -- 1066
					goto __continue260 -- 1067
				end -- 1067
			end -- 1067
			::__continue260:: -- 1067
		end -- 1067
		return (string.find(buffer, "\n", nil, true) or 0) - 1 >= 0 -- 1070
	end -- 1043
	local function feed(chunk) -- 1073
		append(chunk) -- 1074
		drain() -- 1075
	end -- 1073
	local function ____end() -- 1078
		if #buffer > 0 then -- 1078
			local line = buffer -- 1080
			buffer = "" -- 1081
			if __TS__StringEndsWith(line, "\r") then -- 1081
				line = string.sub(line, 1, -2) -- 1082
			end -- 1082
			if __TS__StringStartsWith(line, "data:") then -- 1082
				local v = string.sub(line, 6) -- 1085
				if __TS__StringStartsWith(v, " ") then -- 1085
					v = string.sub(v, 2) -- 1086
				end -- 1086
				eventDataLines[#eventDataLines + 1] = v -- 1087
			end -- 1087
		end -- 1087
		flushEventIfAny() -- 1090
	end -- 1078
	local function discard() -- 1093
		buffer = "" -- 1094
		eventDataLines = {} -- 1095
	end -- 1093
	return { -- 1098
		append = append, -- 1098
		drain = drain, -- 1098
		feed = feed, -- 1098
		["end"] = ____end, -- 1098
		discard = discard -- 1098
	} -- 1098
end -- 1012
local SSE_PARSE_LINES_PER_FRAME = 256 -- 1101
local function createScheduledSSEJSONParser(opts, isCancelled) -- 1103
	local parser = ____exports.createSSEJSONParser(opts) -- 1107
	local inputFinished = false -- 1108
	local settled = false -- 1109
	local resolveFinished -- 1110
	local finished = __TS__New( -- 1111
		__TS__Promise, -- 1111
		function(____, resolve) -- 1111
			resolveFinished = resolve -- 1112
		end -- 1111
	) -- 1111
	local function settle() -- 1114
		if settled then -- 1114
			return -- 1115
		end -- 1115
		settled = true -- 1116
		if resolveFinished ~= nil then -- 1116
			resolveFinished() -- 1117
		end -- 1117
	end -- 1114
	Director.systemScheduler:schedule(function() -- 1119
		if settled then -- 1119
			return true -- 1120
		end -- 1120
		if isCancelled and isCancelled() then -- 1120
			parser.discard() -- 1122
			settle() -- 1123
			return true -- 1124
		end -- 1124
		local hasMoreCompleteLines = parser.drain(SSE_PARSE_LINES_PER_FRAME) -- 1126
		if inputFinished and not hasMoreCompleteLines then -- 1126
			parser["end"]() -- 1128
			settle() -- 1129
			return true -- 1130
		end -- 1130
		return false -- 1132
	end) -- 1119
	return { -- 1134
		append = parser.append, -- 1135
		finish = function() -- 1136
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1136
				inputFinished = true -- 1137
				__TS__Await(finished) -- 1138
			end) -- 1138
		end, -- 1136
		cancel = function() -- 1140
			parser.discard() -- 1141
			settle() -- 1142
		end -- 1140
	} -- 1140
end -- 1103
function ____exports.extractLLMTokenUsage(response) -- 1238
	local usage = response and response.usage -- 1239
	if not usage or type(usage) ~= "table" then -- 1239
		return nil -- 1240
	end -- 1240
	local inputTokens = type(usage.prompt_tokens) == "number" and usage.prompt_tokens or usage.input_tokens -- 1241
	local outputTokens = type(usage.completion_tokens) == "number" and usage.completion_tokens or usage.output_tokens -- 1244
	if type(inputTokens) ~= "number" or type(outputTokens) ~= "number" then -- 1244
		return nil -- 1247
	end -- 1247
	local ____temp_24 -- 1248
	if type(usage.prompt_cache_hit_tokens) == "number" then -- 1248
		____temp_24 = usage.prompt_cache_hit_tokens -- 1249
	else -- 1249
		local ____temp_23 -- 1250
		local ____opt_19 = usage.prompt_tokens_details -- 1250
		if type(____opt_19 and ____opt_19.cached_tokens) == "number" then -- 1250
			____temp_23 = usage.prompt_tokens_details.cached_tokens -- 1251
		else -- 1251
			local ____opt_21 = usage.input_tokens_details -- 1251
			____temp_23 = type(____opt_21 and ____opt_21.cached_tokens) == "number" and usage.input_tokens_details.cached_tokens or usage.cache_read_input_tokens -- 1252
		end -- 1252
		____temp_24 = ____temp_23 -- 1250
	end -- 1250
	local cachedInputTokens = ____temp_24 -- 1248
	local ____inputTokens_27 = inputTokens -- 1256
	local ____outputTokens_28 = outputTokens -- 1257
	local ____temp_29 = type(usage.total_tokens) == "number" and usage.total_tokens or nil -- 1258
	local ____temp_30 = type(cachedInputTokens) == "number" and cachedInputTokens or nil -- 1259
	local ____temp_31 = type(usage.prompt_cache_miss_tokens) == "number" and usage.prompt_cache_miss_tokens or nil -- 1260
	local ____opt_25 = usage.completion_tokens_details -- 1260
	return { -- 1255
		inputTokens = ____inputTokens_27, -- 1256
		outputTokens = ____outputTokens_28, -- 1257
		totalTokens = ____temp_29, -- 1258
		cachedInputTokens = ____temp_30, -- 1259
		cacheMissInputTokens = ____temp_31, -- 1260
		reasoningOutputTokens = type(____opt_25 and ____opt_25.reasoning_tokens) == "number" and usage.completion_tokens_details.reasoning_tokens or nil -- 1263
	} -- 1263
end -- 1238
function ____exports.validateAgentLLMConfig(config) -- 1307
	local ____opt_32 = config.customOptions -- 1307
	local visionModel = ____opt_32 and ____opt_32.visionModel -- 1308
	if visionModel ~= nil and visionModel ~= json.null and type(visionModel) ~= "string" then -- 1308
		return {success = false, message = "视觉模型名称 visionModel 必须是字符串；留空使用默认行为。"} -- 1310
	end -- 1310
	local ____opt_34 = config.customOptions -- 1310
	local auxiliaryOptions = ____opt_34 and ____opt_34.auxiliaryOptions -- 1312
	if auxiliaryOptions == nil then -- 1312
		return {success = true} -- 1313
	end -- 1313
	local emptyOptions = type(auxiliaryOptions) == "table" and auxiliaryOptions ~= nil and auxiliaryOptions ~= json.null and #__TS__ObjectKeys(auxiliaryOptions) == 0 -- 1314
	if isPlainRecord(auxiliaryOptions) or emptyOptions then -- 1314
		return {success = true} -- 1320
	end -- 1320
	return {success = false, message = "LLM 配置的 auxiliaryOptions 如有填写必须是对象（可以为空），请检查 LLM 配置"} -- 1322
end -- 1307
local function normalizeContextWindow(value) -- 1328
	if type(value) == "number" and value > 0 then -- 1328
		return math.floor(value) -- 1330
	end -- 1330
	return 64000 -- 1332
end -- 1328
local function normalizeLLMTemperature(value) -- 1335
	if type(value) == "number" then -- 1335
		return math.max( -- 1337
			0, -- 1337
			math.min(2, value) -- 1337
		) -- 1337
	end -- 1337
	return 0.1 -- 1339
end -- 1335
local function normalizeLLMMaxTokens(value) -- 1342
	if type(value) == "number" then -- 1342
		return math.max( -- 1344
			1, -- 1344
			math.floor(value) -- 1344
		) -- 1344
	end -- 1344
	return AgentConfig.AGENT_DEFAULTS.llmMaxTokens -- 1346
end -- 1342
local function normalizeLLMCustomOptions(value) -- 1355
	if type(value) ~= "string" then -- 1355
		return nil -- 1356
	end -- 1356
	local text = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1357
	if text == "" then -- 1357
		return nil -- 1358
	end -- 1358
	local decoded = ____exports.safeJsonDecode(text) -- 1359
	return isPlainRecord(decoded) and decoded or nil -- 1360
end -- 1355
function ____exports.getLLMConfigRecords() -- 1385
	upgradeLLMConfig() -- 1386
	local rows = DB:query("select * from LLMConfig", true) -- 1387
	local records = {} -- 1388
	if rows and #rows > 1 then -- 1388
		do -- 1388
			local i = 1 -- 1390
			while i < #rows do -- 1390
				local record = {} -- 1391
				do -- 1391
					local c = 0 -- 1392
					while c < #rows[i + 1] do -- 1392
						record[rows[1][c + 1]] = rows[i + 1][c + 1] -- 1393
						c = c + 1 -- 1392
					end -- 1392
				end -- 1392
				records[#records + 1] = record -- 1395
				i = i + 1 -- 1390
			end -- 1390
		end -- 1390
	end -- 1390
	return records -- 1398
end -- 1385
function ____exports.getLLMConfigSummaries() -- 1408
	return __TS__ArrayFlatMap( -- 1409
		____exports.getLLMConfigRecords(), -- 1409
		function(____, record) -- 1409
			local id = record.id -- 1410
			local name = record.name -- 1411
			local model = record.model -- 1412
			if type(id) ~= "number" or type(name) ~= "string" or type(model) ~= "string" then -- 1412
				return {} -- 1413
			end -- 1413
			return {{id = id, name = name, model = model, active = record.active ~= 0}} -- 1414
		end -- 1409
	) -- 1409
end -- 1408
local function parseLLMConfig(config) -- 1418
	if not config then -- 1418
		return {success = false, message = "LLM config not found"} -- 1420
	end -- 1420
	local ____config_36 = config -- 1422
	local id = ____config_36.id -- 1422
	local url = ____config_36.url -- 1422
	local model = ____config_36.model -- 1422
	local api_key = ____config_36.api_key -- 1422
	if type(id) ~= "number" or type(url) ~= "string" or type(model) ~= "string" or type(api_key) ~= "string" then -- 1422
		return {success = false, message = "got invalid LLM config"} -- 1424
	end -- 1424
	return { -- 1426
		success = true, -- 1427
		id = id, -- 1428
		config = { -- 1429
			url = url, -- 1430
			model = model, -- 1431
			apiKey = api_key, -- 1432
			contextWindow = normalizeContextWindow(config.context_window), -- 1433
			temperature = normalizeLLMTemperature(config.temperature), -- 1434
			maxTokens = normalizeLLMMaxTokens(config.max_tokens), -- 1435
			reasoningEffort = normalizeReasoningEffort(config.reasoning_effort), -- 1436
			customOptions = normalizeLLMCustomOptions(config.custom_options) -- 1437
		} -- 1437
	} -- 1437
end -- 1418
function ____exports.getSavedLLMConfigs() -- 1442
	local records = ____exports.getLLMConfigRecords() -- 1443
	__TS__ArraySort( -- 1445
		records, -- 1445
		function(____, a, b) -- 1445
			local activeOrder = __TS__Number(b.active ~= 0) - __TS__Number(a.active ~= 0) -- 1446
			return activeOrder ~= 0 and activeOrder or __TS__Number(a.id) - __TS__Number(b.id) -- 1447
		end -- 1445
	) -- 1445
	return __TS__ArrayFlatMap( -- 1449
		records, -- 1449
		function(____, record) -- 1449
			local result = parseLLMConfig(record) -- 1450
			return result.success and ({result.config}) or ({}) -- 1451
		end -- 1449
	) -- 1449
end -- 1442
function ____exports.getLLMConfig(configId) -- 1455
	local normalizedId = type(configId) == "number" and math.floor(configId) or tonumber(configId) -- 1456
	if normalizedId == nil or normalizedId <= 0 then -- 1456
		return {success = false, message = "LLM config is not selected"} -- 1458
	end -- 1458
	return parseLLMConfig(__TS__ArrayFind( -- 1460
		____exports.getLLMConfigRecords(), -- 1460
		function(____, record) return record.id == normalizedId end -- 1460
	)) -- 1460
end -- 1455
function ____exports.getActiveLLMConfig() -- 1463
	local records = ____exports.getLLMConfigRecords() -- 1464
	local config = __TS__ArrayFind( -- 1465
		records, -- 1465
		function(____, r) return r.active ~= 0 end -- 1465
	) -- 1465
	if not config then -- 1465
		return {success = false, message = "no active LLM config"} -- 1467
	end -- 1467
	return parseLLMConfig(config) -- 1469
end -- 1463
____exports.callLLMStream = function(messages, options, event, llmConfig) -- 1472
	local callEvent -- 1478
	if event.id ~= nil then -- 1478
		local id = event.id -- 1480
		callEvent = { -- 1481
			id = nil, -- 1482
			onData = function(data) -- 1483
				emit("AppWS", "Send", {name = "LLMContent", id = id, data = data}) -- 1484
				return event.stopToken.stopped -- 1485
			end, -- 1483
			onCancel = function(reason) -- 1487
				emit("AppWS", "Send", {name = "LLMCancel", id = id, reason = reason}) -- 1488
			end, -- 1487
			onDone = function() -- 1490
				emit("AppWS", "Send", {name = "LLMDone", id = id}) -- 1491
			end -- 1490
		} -- 1490
	else -- 1490
		callEvent = event -- 1495
	end -- 1495
	local ____callEvent_37 = callEvent -- 1497
	local onData = ____callEvent_37.onData -- 1497
	local onDone = ____callEvent_37.onDone -- 1497
	local ____callEvent_38 = callEvent -- 1498
	local onCancel = ____callEvent_38.onCancel -- 1498
	local config = llmConfig or (function() -- 1499
		local configRes = ____exports.getActiveLLMConfig() -- 1500
		if not configRes.success then -- 1500
			if onCancel then -- 1500
				onCancel(configRes.message) -- 1502
			end -- 1502
			return nil -- 1503
		end -- 1503
		return configRes.config -- 1505
	end)() -- 1499
	if not config then -- 1499
		return {success = false, message = "no active LLM config"} -- 1508
	end -- 1508
	local url = config.url -- 1508
	local model = config.model -- 1508
	local apiKey = config.apiKey -- 1508
	local fitted = ____exports.fitMessagesToContext(messages, options, config) -- 1511
	if fitted.fittedTokens > fitted.budgetTokens then -- 1511
		return {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."} -- 1513
	end -- 1513
	if fitted.trimmed then -- 1513
		____exports.Log( -- 1516
			"Warn", -- 1516
			(((("[Agent.Utils] callLLMStream trimmed input tokens=" .. tostring(fitted.originalTokens)) .. " budget=") .. tostring(fitted.budgetTokens)) .. " fitted=") .. tostring(fitted.fittedTokens) -- 1516
		) -- 1516
	end -- 1516
	local stopLLM = false -- 1518
	local streamStopToken = event.stopToken ~= nil and event.stopToken and event.stopToken or ({stopped = false}) -- 1519
	local parser = createScheduledSSEJSONParser( -- 1522
		{onJSON = function(obj) -- 1522
			local result = onData(obj) -- 1524
			if result then -- 1524
				stopLLM = true -- 1526
				streamStopToken.stopped = true -- 1527
				streamStopToken.reason = "LLM Stopped" -- 1528
			end -- 1528
		end}, -- 1523
		function() return streamStopToken.stopped end -- 1531
	); -- 1531
	(function() -- 1532
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1532
			local ____try = __TS__AsyncAwaiter(function() -- 1532
				local result = __TS__Await(postLLM( -- 1534
					fitted.messages, -- 1534
					url, -- 1534
					apiKey, -- 1534
					model, -- 1534
					options, -- 1534
					true, -- 1534
					config.customOptions, -- 1534
					function(data) -- 1534
						if stopLLM then -- 1534
							if onCancel then -- 1534
								onCancel("LLM Stopped") -- 1537
								onCancel = nil -- 1538
							end -- 1538
							return true -- 1540
						end -- 1540
						parser.append(data) -- 1542
						return false -- 1543
					end, -- 1534
					streamStopToken, -- 1544
					config.studioGateway -- 1544
				)) -- 1544
				__TS__Await(parser.finish()) -- 1545
				if onDone then -- 1545
					onDone(result) -- 1547
				end -- 1547
			end) -- 1547
			____try = ____try.catch( -- 1547
				____try, -- 1547
				function(____, e) -- 1547
					return __TS__AsyncAwaiter(function() -- 1547
						parser.cancel() -- 1550
						stopLLM = true -- 1551
						if onCancel then -- 1551
							onCancel(tostring(e)) -- 1553
							onCancel = nil -- 1554
						end -- 1554
					end) -- 1554
				end -- 1554
			) -- 1554
			__TS__Await(____try) -- 1533
		end) -- 1533
	end)() -- 1532
	return {success = true} -- 1558
end -- 1472
local function mergeStreamToolCall(target, delta) -- 1561
	if type(delta.id) == "string" and delta.id ~= "" then -- 1561
		target.id = delta.id -- 1563
	end -- 1563
	if type(delta.type) == "string" and delta.type ~= "" then -- 1563
		target.type = delta.type -- 1566
	end -- 1566
	if delta["function"] then -- 1566
		if target["function"] == nil then -- 1566
			target["function"] = {} -- 1569
		end -- 1569
		if type(delta["function"].name) == "string" and delta["function"].name ~= "" then -- 1569
			target["function"].name = (target["function"].name or "") .. delta["function"].name -- 1571
		end -- 1571
		if type(delta["function"].arguments) == "string" and delta["function"].arguments ~= "" then -- 1571
			target["function"].arguments = (target["function"].arguments or "") .. delta["function"].arguments -- 1574
		end -- 1574
	end -- 1574
end -- 1561
local function isToolCallComplete(tc) -- 1579
	if type(tc.id) ~= "string" or tc.id == "" then -- 1579
		return false -- 1580
	end -- 1580
	if not tc["function"] or type(tc["function"].name) ~= "string" or tc["function"].name == "" then -- 1580
		return false -- 1581
	end -- 1581
	if type(tc["function"].arguments) ~= "string" or tc["function"].arguments == "" then -- 1581
		return false -- 1582
	end -- 1582
	local args = tc["function"].arguments -- 1583
	if __TS__StringCharCodeAt(args, #args - 1) ~= 125 then -- 1583
		return false -- 1584
	end -- 1584
	local decoded = ____exports.safeJsonDecode(args) -- 1585
	return decoded ~= nil -- 1586
end -- 1579
local function mergeStreamChoice(acc, choice, onToolCallReady, emittedToolCallIds) -- 1589
	local delta = choice.delta or ({}) -- 1590
	local fullMessage = choice.message or ({}) -- 1591
	local message = acc.message -- 1592
	local role = type(delta.role) == "string" and delta.role ~= "" and delta.role or (type(fullMessage.role) == "string" and fullMessage.role or nil) -- 1593
	if type(role) == "string" and role ~= "" then -- 1593
		message.role = role -- 1597
	end -- 1597
	local content = type(delta.content) == "string" and delta.content ~= "" and delta.content or (type(fullMessage.content) == "string" and fullMessage.content or nil) -- 1599
	if type(content) == "string" and content ~= "" then -- 1599
		message.content = (message.content or "") .. content -- 1603
	end -- 1603
	local reasoningContent = type(delta.reasoning_content) == "string" and delta.reasoning_content ~= "" and delta.reasoning_content or (type(fullMessage.reasoning_content) == "string" and fullMessage.reasoning_content or nil) -- 1605
	if type(reasoningContent) == "string" and reasoningContent ~= "" then -- 1605
		message.reasoning_content = (message.reasoning_content or "") .. reasoningContent -- 1609
	end -- 1609
	local toolCalls = delta.tool_calls and #delta.tool_calls > 0 and delta.tool_calls or (fullMessage.tool_calls or ({})) -- 1611
	if #toolCalls > 0 then -- 1611
		if message.tool_calls == nil then -- 1611
			message.tool_calls = {} -- 1615
		end -- 1615
		do -- 1615
			local i = 0 -- 1616
			while i < #toolCalls do -- 1616
				local item = toolCalls[i + 1] -- 1617
				local index = type(item.index) == "number" and item.index >= 0 and math.floor(item.index) or i -- 1618
				local ____message_tool_calls_39, ____temp_40 = message.tool_calls, index + 1 -- 1618
				if ____message_tool_calls_39[____temp_40] == nil then -- 1618
					____message_tool_calls_39[____temp_40] = {} -- 1621
				end -- 1621
				mergeStreamToolCall(message.tool_calls[index + 1], item) -- 1622
				if onToolCallReady and emittedToolCallIds then -- 1622
					local tc = message.tool_calls[index + 1] -- 1624
					if isToolCallComplete(tc) and not emittedToolCallIds[tc.id] then -- 1624
						emittedToolCallIds[tc.id] = true -- 1626
						onToolCallReady(tc) -- 1627
					end -- 1627
				end -- 1627
				i = i + 1 -- 1616
			end -- 1616
		end -- 1616
	end -- 1616
	if type(choice.finish_reason) == "string" and choice.finish_reason ~= "" then -- 1616
		acc.finish_reason = choice.finish_reason -- 1633
	end -- 1633
end -- 1589
local function buildStreamResponse(states, model, id, created, object, providerError, usage) -- 1637
	local indexes = __TS__ArraySort( -- 1646
		__TS__ArrayFilter( -- 1646
			__TS__ArrayMap( -- 1646
				__TS__ObjectKeys(states), -- 1646
				function(____, key) return __TS__Number(key) end -- 1647
			), -- 1647
			function(____, index) return __TS__NumberIsFinite(index) end -- 1648
		), -- 1648
		function(____, a, b) return a - b end -- 1649
	) -- 1649
	return { -- 1650
		id = id, -- 1651
		created = created, -- 1652
		object = object, -- 1653
		model = model, -- 1654
		choices = __TS__ArrayMap( -- 1655
			indexes, -- 1655
			function(____, index) -- 1655
				local state = states[index] -- 1656
				return {index = index, message = {role = state.message.role or "assistant", content = state.message.content, reasoning_content = state.message.reasoning_content, tool_calls = state.message.tool_calls}, finish_reason = state.finish_reason} -- 1657
			end -- 1655
		), -- 1655
		usage = usage, -- 1668
		error = providerError -- 1669
	} -- 1669
end -- 1637
function ____exports.callLLMStreamAggregated(messages, options, stopTokenOrConfig, llmConfig, onChunk, onToolCallReady) -- 1673
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1673
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1684
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1685
		local resolvedConfig = config or (function() -- 1688
			local configRes = ____exports.getActiveLLMConfig() -- 1689
			if not configRes.success then -- 1689
				____exports.Log("Error", "[Agent.Utils] callLLMStreamAggregated config error: " .. configRes.message) -- 1691
				return nil -- 1692
			end -- 1692
			return configRes.config -- 1694
		end)() -- 1688
		if not resolvedConfig then -- 1688
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1688
		end -- 1688
		local url = resolvedConfig.url -- 1688
		local model = resolvedConfig.model -- 1688
		local apiKey = resolvedConfig.apiKey -- 1688
		local fitted = ____exports.fitMessagesToContext(messages, options, resolvedConfig) -- 1700
		if fitted.fittedTokens > fitted.budgetTokens then -- 1700
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1700
		end -- 1700
		local toolCount = __TS__ArrayIsArray(options.tools) and #options.tools or 0 -- 1704
		local toolChoice = type(options.tool_choice) == "string" and options.tool_choice or (options.tool_choice ~= nil and "object" or "unset") -- 1705
		local ____model_45 = model -- 1708
		local ____url_46 = url -- 1708
		local ____temp_47 = #messages -- 1708
		local ____tostring_42 = tostring -- 1708
		local ____options_max_tokens_41 = options.max_tokens -- 1708
		if ____options_max_tokens_41 == nil then -- 1708
			____options_max_tokens_41 = "unset" -- 1708
		end -- 1708
		local ____tostring_42_result_48 = ____tostring_42(____options_max_tokens_41) -- 1708
		local ____tostring_44 = tostring -- 1708
		local ____options_temperature_43 = options.temperature -- 1708
		if ____options_temperature_43 == nil then -- 1708
			____options_temperature_43 = "unset" -- 1708
		end -- 1708
		____exports.Log( -- 1708
			"Info", -- 1708
			((((((((((((("[Agent.Utils] callLLMStreamAggregated request model=" .. ____model_45) .. " url=") .. ____url_46) .. " messages=") .. tostring(____temp_47)) .. " tools=") .. tostring(toolCount)) .. " tool_choice=") .. toolChoice) .. " max_tokens=") .. ____tostring_42_result_48) .. " temperature=") .. ____tostring_44(____options_temperature_43)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1708
		) -- 1708
		if stopToken and stopToken.stopped then -- 1708
			local reason = stopToken.reason or "request cancelled" -- 1710
			____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled before request: " .. reason) -- 1711
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1711
		end -- 1711
		local ____hasReturned, ____returnValue -- 1711
		local ____try = __TS__AsyncAwaiter(function() -- 1711
			local states = {} -- 1715
			local emittedToolCallIds = {} -- 1716
			local responseId = nil -- 1717
			local responseCreated = nil -- 1718
			local responseObject = nil -- 1719
			local providerError -- 1720
			local responseUsage -- 1721
			local httpChunkCount = 0 -- 1722
			local rawStreamBytes = 0 -- 1723
			local rawStreamPreview = "" -- 1724
			local sseJSONChunkCount = 0 -- 1725
			local choiceJSONChunkCount = 0 -- 1726
			local emptyChoicesChunkCount = 0 -- 1727
			local missingChoicesChunkCount = 0 -- 1728
			local parseErrorCount = 0 -- 1729
			local doneChunkSeen = false -- 1730
			local lastJSONPreview = "" -- 1731
			local parser = createScheduledSSEJSONParser( -- 1732
				{ -- 1732
					onJSON = function(obj, raw) -- 1733
						sseJSONChunkCount = sseJSONChunkCount + 1 -- 1734
						lastJSONPreview = previewText(raw, 500) -- 1735
						if not obj or type(obj) ~= "table" then -- 1735
							return -- 1737
						end -- 1737
						local chunk = obj -- 1739
						if chunk.error then -- 1739
							providerError = chunk.error -- 1741
							____exports.Log( -- 1742
								"Warn", -- 1742
								"[Agent.Utils] callLLMStreamAggregated provider error chunk: " .. previewText(raw, 300) -- 1742
							) -- 1742
							return -- 1743
						end -- 1743
						responseId = type(chunk.id) == "string" and chunk.id or responseId -- 1745
						responseCreated = type(chunk.created) == "number" and chunk.created or responseCreated -- 1746
						responseObject = type(chunk.object) == "string" and chunk.object or responseObject -- 1747
						if chunk.usage and type(chunk.usage) == "table" then -- 1747
							responseUsage = chunk.usage -- 1749
						end -- 1749
						local choices = __TS__ArrayIsArray(chunk.choices) and chunk.choices or ({}) -- 1751
						if not __TS__ArrayIsArray(chunk.choices) then -- 1751
							missingChoicesChunkCount = missingChoicesChunkCount + 1 -- 1753
							if missingChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1753
								____exports.Log( -- 1755
									"Warn", -- 1755
									"[Agent.Utils] callLLMStreamAggregated chunk missing choices raw=" .. previewText(raw, 300) -- 1755
								) -- 1755
							end -- 1755
						elseif #choices == 0 then -- 1755
							emptyChoicesChunkCount = emptyChoicesChunkCount + 1 -- 1758
							if emptyChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1758
								____exports.Log( -- 1760
									"Warn", -- 1760
									"[Agent.Utils] callLLMStreamAggregated chunk empty choices raw=" .. previewText(raw, 300) -- 1760
								) -- 1760
							end -- 1760
						else -- 1760
							choiceJSONChunkCount = choiceJSONChunkCount + 1 -- 1763
						end -- 1763
						do -- 1763
							local i = 0 -- 1765
							while i < #choices do -- 1765
								local choice = choices[i + 1] -- 1766
								local index = type(choice.index) == "number" and choice.index or i -- 1767
								if states[index] == nil then -- 1767
									states[index] = {index = index, message = {role = "assistant"}} -- 1768
								end -- 1768
								mergeStreamChoice(states[index], choice, onToolCallReady, emittedToolCallIds) -- 1772
								i = i + 1 -- 1765
							end -- 1765
						end -- 1765
						if onChunk ~= nil then -- 1765
							onChunk( -- 1774
								buildStreamResponse( -- 1775
									states, -- 1775
									model, -- 1775
									responseId, -- 1775
									responseCreated, -- 1775
									responseObject, -- 1775
									providerError, -- 1775
									responseUsage -- 1775
								), -- 1775
								{ -- 1776
									id = chunk.id or "", -- 1777
									created = chunk.created or 0, -- 1778
									object = chunk.object or "", -- 1779
									model = chunk.model or model, -- 1780
									choices = choices -- 1781
								} -- 1781
							) -- 1781
						end -- 1781
					end, -- 1733
					onDone = function() -- 1785
						doneChunkSeen = true -- 1786
					end, -- 1785
					onError = function(err, context) -- 1788
						parseErrorCount = parseErrorCount + 1 -- 1789
						____exports.Log( -- 1790
							"Warn", -- 1790
							(("[Agent.Utils] callLLMStreamAggregated parse error: " .. tostring(err)) .. " raw=") .. previewText(context and context.raw or "", 300) -- 1790
						) -- 1790
					end -- 1788
				}, -- 1788
				function() return (stopToken and stopToken.stopped) == true end -- 1792
			) -- 1792
			local ____try = __TS__AsyncAwaiter(function() -- 1792
				__TS__Await(postLLM( -- 1794
					fitted.messages, -- 1794
					url, -- 1794
					apiKey, -- 1794
					model, -- 1794
					options, -- 1794
					true, -- 1794
					resolvedConfig.customOptions, -- 1794
					function(data) -- 1794
						if stopToken and stopToken.stopped then -- 1794
							return true -- 1795
						end -- 1795
						httpChunkCount = httpChunkCount + 1 -- 1796
						rawStreamBytes = rawStreamBytes + #data -- 1797
						if #rawStreamPreview < LLM_STREAM_RAW_DEBUG_MAX then -- 1797
							rawStreamPreview = rawStreamPreview .. __TS__StringSlice(data, 0, LLM_STREAM_RAW_DEBUG_MAX - #rawStreamPreview) -- 1799
						end -- 1799
						parser.append(data) -- 1801
						return false -- 1802
					end, -- 1794
					stopToken, -- 1803
					resolvedConfig.studioGateway -- 1803
				)) -- 1803
				__TS__Await(parser.finish()) -- 1804
			end) -- 1804
			____try = ____try.catch( -- 1804
				____try, -- 1804
				function(____, e) -- 1804
					return __TS__AsyncAwaiter(function() -- 1804
						parser.cancel() -- 1806
						error(e, 0) -- 1807
					end) -- 1807
				end -- 1807
			) -- 1807
			__TS__Await(____try) -- 1793
			if sseJSONChunkCount == 0 and __TS__StringTrim(rawStreamPreview) ~= "" then -- 1793
				local rawResponse = ____exports.safeJsonDecode(normalizeLLMJSONResponse(rawStreamPreview)) -- 1810
				if rawResponse and type(rawResponse) == "table" then -- 1810
					local rawResponseObj = rawResponse -- 1812
					if rawResponseObj.error then -- 1812
						providerError = rawResponseObj.error -- 1814
						lastJSONPreview = previewText( -- 1815
							normalizeLLMJSONResponse(rawStreamPreview), -- 1815
							500 -- 1815
						) -- 1815
						____exports.Log( -- 1816
							"Warn", -- 1816
							"[Agent.Utils] callLLMStreamAggregated non-SSE provider error raw=" .. previewText(rawStreamPreview, 500) -- 1816
						) -- 1816
					end -- 1816
					if rawResponseObj.usage and type(rawResponseObj.usage) == "table" then -- 1816
						responseUsage = rawResponseObj.usage -- 1819
					end -- 1819
				end -- 1819
			end -- 1819
			local response = buildStreamResponse( -- 1823
				states, -- 1823
				model, -- 1823
				responseId, -- 1823
				responseCreated, -- 1823
				responseObject, -- 1823
				providerError, -- 1823
				responseUsage -- 1823
			) -- 1823
			local tokenUsage = ____exports.extractLLMTokenUsage(response) -- 1824
			local choiceCount = response.choices and #response.choices or 0 -- 1825
			local streamStats = (((((((((((((("http_chunks=" .. tostring(httpChunkCount)) .. " raw_bytes=") .. tostring(rawStreamBytes)) .. " sse_json_chunks=") .. tostring(sseJSONChunkCount)) .. " choice_chunks=") .. tostring(choiceJSONChunkCount)) .. " empty_choice_chunks=") .. tostring(emptyChoicesChunkCount)) .. " missing_choice_chunks=") .. tostring(missingChoicesChunkCount)) .. " parse_errors=") .. tostring(parseErrorCount)) .. " done=") .. (doneChunkSeen and "true" or "false") -- 1826
			____exports.Log( -- 1827
				"Info", -- 1827
				(("[Agent.Utils] callLLMStreamAggregated decoded response choices=" .. tostring(choiceCount)) .. " ") .. streamStats -- 1827
			) -- 1827
			if not doneChunkSeen then -- 1827
				local rawPreview = previewText( -- 1829
					____exports.sanitizeUTF8(rawStreamPreview), -- 1829
					1200 -- 1829
				) -- 1829
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1830
				local message = ((("stream incomplete: missing [DONE]; " .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1831
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated incomplete stream " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1832
				____hasReturned = true -- 1833
				____returnValue = { -- 1833
					success = false, -- 1834
					message = message, -- 1835
					raw = rawStreamPreview, -- 1836
					response = response, -- 1837
					tokenUsage = tokenUsage -- 1838
				} -- 1838
				return -- 1833
			end -- 1833
			if not response.choices or #response.choices == 0 then -- 1833
				local providerMessage = providerError and providerError.message or "" -- 1842
				local providerType = providerError and providerError.type or "" -- 1843
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1844
				local details = table.concat( -- 1847
					__TS__ArrayFilter( -- 1847
						{providerType, providerCode}, -- 1847
						function(____, part) return part ~= "" end -- 1847
					), -- 1847
					"/" -- 1847
				) -- 1847
				local rawPreview = previewText( -- 1848
					____exports.sanitizeUTF8(rawStreamPreview), -- 1848
					1200 -- 1848
				) -- 1848
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1849
				local message = providerMessage ~= "" and (((((("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "")) .. "; ") .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON or ((("LLM returned no choices; " .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1850
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated empty choices " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1853
				____hasReturned = true -- 1854
				____returnValue = {success = false, message = message, raw = rawStreamPreview, tokenUsage = tokenUsage} -- 1854
				return -- 1854
			end -- 1854
			____hasReturned = true -- 1861
			____returnValue = {success = true, response = response, tokenUsage = tokenUsage} -- 1861
			return -- 1861
		end) -- 1861
		____try = ____try.catch( -- 1861
			____try, -- 1861
			function(____, e) -- 1861
				return __TS__AsyncAwaiter(function() -- 1861
					if stopToken and stopToken.stopped then -- 1861
						local reason = stopToken.reason or "request cancelled" -- 1868
						____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled during request: " .. reason) -- 1869
						____hasReturned = true -- 1870
						____returnValue = {success = false, message = reason} -- 1870
						return -- 1870
					end -- 1870
					____exports.Log( -- 1872
						"Error", -- 1872
						"[Agent.Utils] callLLMStreamAggregated exception: " .. tostring(e) -- 1872
					) -- 1872
					____hasReturned = true -- 1873
					____returnValue = { -- 1873
						success = false, -- 1873
						message = tostring(e) -- 1873
					} -- 1873
					return -- 1873
				end) -- 1873
			end -- 1873
		) -- 1873
		__TS__Await(____try) -- 1714
		if ____hasReturned then -- 1714
			return ____awaiter_resolve(nil, ____returnValue) -- 1714
		end -- 1714
	end) -- 1714
end -- 1673
function ____exports.callLLM(messages, options, stopTokenOrConfig, llmConfig) -- 1877
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1877
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1883
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1884
		local resolvedConfig = config or (function() -- 1887
			local configRes = ____exports.getActiveLLMConfig() -- 1888
			if not configRes.success then -- 1888
				____exports.Log("Error", "[Agent.Utils] callLLMOnce config error: " .. configRes.message) -- 1890
				return nil -- 1891
			end -- 1891
			return configRes.config -- 1893
		end)() -- 1887
		if not resolvedConfig then -- 1887
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1887
		end -- 1887
		local url = resolvedConfig.url -- 1887
		local model = resolvedConfig.model -- 1887
		local apiKey = resolvedConfig.apiKey -- 1887
		local fitted = ____exports.fitMessagesToContext(messages, options, resolvedConfig) -- 1899
		if fitted.fittedTokens > fitted.budgetTokens then -- 1899
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1899
		end -- 1899
		____exports.Log( -- 1903
			"Info", -- 1903
			((((("[Agent.Utils] callLLMOnce request model=" .. model) .. " url=") .. url) .. " messages=") .. tostring(#messages)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1903
		) -- 1903
		if stopToken and stopToken.stopped then -- 1903
			local reason = stopToken.reason or "request cancelled" -- 1905
			____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled before request: " .. reason) -- 1906
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1906
		end -- 1906
		local ____hasReturned, ____returnValue -- 1906
		local ____try = __TS__AsyncAwaiter(function() -- 1906
			local raw = ____exports.sanitizeUTF8(__TS__Await(postLLM( -- 1910
				fitted.messages, -- 1910
				url, -- 1910
				apiKey, -- 1910
				model, -- 1910
				options, -- 1910
				false, -- 1910
				resolvedConfig.customOptions, -- 1910
				nil, -- 1910
				stopToken, -- 1910
				resolvedConfig.studioGateway -- 1910
			))) -- 1910
			local normalizedRaw = normalizeLLMJSONResponse(raw) -- 1911
			____exports.Log( -- 1912
				"Info", -- 1912
				("[Agent.Utils] callLLMOnce raw response length=" .. tostring(#raw)) .. (#normalizedRaw ~= #raw and " normalized=" .. tostring(#normalizedRaw) or "") -- 1912
			) -- 1912
			local response, err = ____exports.safeJsonDecode(normalizedRaw) -- 1913
			if err ~= nil or response == nil or type(response) ~= "table" then -- 1913
				local rawPreview = previewText(raw) -- 1915
				____exports.Log( -- 1916
					"Error", -- 1916
					(("[Agent.Utils] callLLMOnce invalid JSON: " .. tostring(err)) .. " raw_preview=") .. rawPreview -- 1916
				) -- 1916
				____hasReturned = true -- 1917
				____returnValue = { -- 1917
					success = false, -- 1918
					message = (("invalid LLM response JSON: " .. tostring(err)) .. "; raw=") .. rawPreview, -- 1919
					raw = raw -- 1920
				} -- 1920
				return -- 1917
			end -- 1917
			local responseObj = response -- 1923
			local choiceCount = responseObj.choices and #responseObj.choices or 0 -- 1924
			____exports.Log( -- 1925
				"Info", -- 1925
				"[Agent.Utils] callLLMOnce decoded response choices=" .. tostring(choiceCount) -- 1925
			) -- 1925
			if not responseObj.choices or #responseObj.choices == 0 then -- 1925
				local providerError = responseObj.error -- 1927
				local providerMessage = providerError and type(providerError.message) == "string" and providerError.message or "" -- 1928
				local providerType = providerError and type(providerError.type) == "string" and providerError.type or "" -- 1931
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1934
				local details = table.concat( -- 1937
					__TS__ArrayFilter( -- 1937
						{providerType, providerCode}, -- 1937
						function(____, part) return part ~= "" end -- 1937
					), -- 1937
					"/" -- 1937
				) -- 1937
				local rawPreview = previewText(raw, 400) -- 1938
				local message = providerMessage ~= "" and ("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "") or "LLM returned no choices; raw=" .. rawPreview -- 1939
				____exports.Log("Error", "[Agent.Utils] callLLMOnce empty choices raw_preview=" .. rawPreview) -- 1942
				____hasReturned = true -- 1943
				____returnValue = {success = false, message = message, raw = raw} -- 1943
				return -- 1943
			end -- 1943
			____hasReturned = true -- 1949
			____returnValue = {success = true, response = responseObj} -- 1949
			return -- 1949
		end) -- 1949
		____try = ____try.catch( -- 1949
			____try, -- 1949
			function(____, e) -- 1949
				return __TS__AsyncAwaiter(function() -- 1949
					if stopToken and stopToken.stopped then -- 1949
						local reason = stopToken.reason or "request cancelled" -- 1955
						____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled during request: " .. reason) -- 1956
						____hasReturned = true -- 1957
						____returnValue = {success = false, message = reason} -- 1957
						return -- 1957
					end -- 1957
					____exports.Log( -- 1959
						"Error", -- 1959
						"[Agent.Utils] callLLMOnce exception: " .. tostring(e) -- 1959
					) -- 1959
					____hasReturned = true -- 1960
					____returnValue = { -- 1960
						success = false, -- 1960
						message = tostring(e) -- 1960
					} -- 1960
					return -- 1960
				end) -- 1960
			end -- 1960
		) -- 1960
		__TS__Await(____try) -- 1909
		if ____hasReturned then -- 1909
			return ____awaiter_resolve(nil, ____returnValue) -- 1909
		end -- 1909
	end) -- 1909
end -- 1877
return ____exports -- 1877