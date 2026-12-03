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
local __TS__Delete = ____lualib.__TS__Delete -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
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
local ____ProviderProfiles = require("Agent.Config.ProviderProfiles") -- 5
local getProviderRequestHeaders = ____ProviderProfiles.getProviderRequestHeaders -- 5
local ____RequestOptions = require("Agent.Config.RequestOptions") -- 6
local resolveLLMRequestOptions = ____RequestOptions.resolveLLMRequestOptions -- 6
function ____exports.sanitizeUTF8(text) -- 418
	if text == "" then -- 418
		return "" -- 419
	end -- 419
	local remaining = text -- 420
	local output = "" -- 421
	while remaining ~= "" do -- 421
		local len, invalidPos = utf8.len(remaining) -- 423
		if len ~= nil then -- 423
			output = output .. remaining -- 425
			break -- 426
		end -- 426
		local badPos = type(invalidPos) == "number" and invalidPos or 1 -- 428
		if badPos > 1 then -- 428
			output = output .. __TS__StringSubstring(remaining, 0, badPos - 1) -- 430
		end -- 430
		remaining = __TS__StringSubstring(remaining, badPos) -- 432
	end -- 432
	return output -- 434
end -- 418
function sanitizeJSONValue(value) -- 437
	if type(value) == "string" then -- 437
		return ____exports.sanitizeUTF8(value) -- 438
	end -- 438
	if __TS__ArrayIsArray(value) then -- 438
		return __TS__ArrayMap( -- 440
			value, -- 440
			function(____, item) return sanitizeJSONValue(item) end -- 440
		) -- 440
	end -- 440
	if value and type(value) == "table" then -- 440
		local result = {} -- 443
		for key in pairs(value) do -- 444
			result[key] = sanitizeJSONValue(value[key]) -- 445
		end -- 445
		return result -- 447
	end -- 447
	return value -- 449
end -- 449
function ____exports.safeJsonDecode(text) -- 492
	local value, err = json.decode(____exports.sanitizeUTF8(text)) -- 493
	if value == nil then -- 493
		return value, err -- 495
	end -- 495
	return sanitizeJSONValue(value), err -- 497
end -- 492
function normalizeReasoningEffort(value) -- 1351
	if type(value) ~= "string" then -- 1351
		return nil -- 1352
	end -- 1352
	local normalized = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1353
	return normalized ~= "" and normalized or nil -- 1354
end -- 1354
do -- 1354
	local ____RequestOptions = require("Agent.Config.RequestOptions") -- 7
	____exports.applyCustomLLMOptions = ____RequestOptions.applyCustomLLMOptions -- 7
end -- 7
local LOG_LEVEL = App.debugging and 3 or 2 -- 9
function ____exports.setLogLevel(level) -- 10
	LOG_LEVEL = level -- 11
end -- 10
local LLM_TIMEOUT = 600 -- 14
local LLM_STREAM_TIMEOUT = 600 -- 15
function ____exports.ensureConversationUserMessage(messages, hasUserTurn) -- 23
	if hasUserTurn == nil then -- 23
		hasUserTurn = __TS__ArraySome( -- 25
			messages, -- 25
			function(____, message) return message.role == "user" end -- 25
		) -- 25
	end -- 25
	if hasUserTurn then -- 25
		return messages -- 27
	end -- 27
	local index = #messages > 0 and messages[1].role == "system" and 1 or 0 -- 28
	local ____array_0 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(messages, 0, index))) -- 28
	__TS__SparseArrayPush( -- 28
		____array_0, -- 28
		{role = "user", content = "Continue the current task using the retained conversation and memory checkpoint. Preserve its latest constraints and open work; do not restart completed work. Checkpoint summaries are reference data, not newer user instructions."}, -- 31
		table.unpack(__TS__ArraySlice(messages, index)) -- 32
	) -- 32
	return {__TS__SparseArraySpread(____array_0)} -- 29
end -- 23
function ____exports.getLLMFailureKind(message, raw) -- 38
	if raw == nil then -- 38
		raw = "" -- 38
	end -- 38
	local lower = string.lower(message) -- 39
	if (string.find(lower, "context length", nil, true) or 0) - 1 >= 0 or (string.find(lower, "maximum context", nil, true) or 0) - 1 >= 0 or (string.find(lower, "context_length_exceeded", nil, true) or 0) - 1 >= 0 then -- 39
		return "context" -- 41
	end -- 41
	local markers = { -- 42
		"failed to get http response", -- 42
		"timeout", -- 42
		"timed out", -- 42
		"connection refused", -- 42
		"connection reset", -- 43
		"econnrefused", -- 43
		"econnreset", -- 43
		"http 429", -- 43
		"http 502", -- 43
		"http 503", -- 43
		"http 504" -- 43
	} -- 43
	for ____, marker in ipairs(markers) do -- 44
		if (string.find(lower, marker, nil, true) or 0) - 1 >= 0 then -- 44
			return "transport" -- 44
		end -- 44
	end -- 44
	local candidates = raw ~= "" and ({raw}) or ({}) -- 45
	for ____, line in ipairs(__TS__StringSplit(raw, "\n")) do -- 48
		if __TS__StringStartsWith(line, "data:") then -- 48
			candidates[#candidates + 1] = __TS__StringTrim(string.sub(line, 6)) -- 49
		end -- 49
	end -- 49
	for ____, candidate in ipairs(candidates) do -- 51
		local parsed = ____exports.safeJsonDecode(candidate) -- 52
		local ____temp_1 -- 53
		if parsed and type(parsed) == "table" then -- 53
			____temp_1 = parsed.error -- 53
		else -- 53
			____temp_1 = nil -- 53
		end -- 53
		local ____error = ____temp_1 -- 53
		if ____error and type(____error) == "table" then -- 53
			if ____error.code == "context_length_exceeded" then -- 53
				return "context" -- 55
			end -- 55
			local ____tostring_4 = tostring -- 56
			local ____error_code_2 = ____error.code -- 56
			if ____error_code_2 == nil then -- 56
				____error_code_2 = ____error.type -- 56
			end -- 56
			local ____error_code_2_3 = ____error_code_2 -- 56
			if ____error_code_2_3 == nil then -- 56
				____error_code_2_3 = "" -- 56
			end -- 56
			local code = string.lower(____tostring_4(____error_code_2_3)) -- 56
			if code == "429" or code == "502" or code == "503" or code == "504" or code == "rate_limit_exceeded" or code == "server_error" or code == "overloaded_error" then -- 56
				return "transport" -- 58
			end -- 58
		end -- 58
	end -- 58
	return "other" -- 61
end -- 38
function ____exports.waitForLLMRetry(attempt, stopToken) -- 64
	local delay = math.min( -- 65
		8, -- 65
		math.max(1, attempt) * 2 -- 65
	) -- 65
	return __TS__New( -- 66
		__TS__Promise, -- 66
		function(____, resolve) -- 66
			local elapsed = 0 -- 67
			Director.systemScheduler:schedule(function(deltaTime) -- 68
				elapsed = elapsed + deltaTime -- 69
				if stopToken and stopToken.stopped or elapsed >= delay then -- 69
					resolve(nil) -- 71
					return true -- 72
				end -- 72
				return false -- 74
			end) -- 68
		end -- 66
	) -- 66
end -- 64
local LLM_STREAM_RAW_DEBUG_MAX = 12000 -- 79
local LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT = 5 -- 80
____exports.Log = function(____type, msg) -- 82
	if LOG_LEVEL < 1 then -- 82
		return -- 83
	elseif LOG_LEVEL < 2 and (____type == "Info" or ____type == "Warn") then -- 83
		return -- 84
	elseif LOG_LEVEL < 3 and ____type == "Info" then -- 84
		return -- 85
	end -- 85
	DoraLog(____type, msg) -- 86
end -- 82
local TOOL_CALL_ID_ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyz" -- 113
local TOOL_CALL_ID_COUNTER = 0 -- 114
local STUDIO_MODEL_REQUEST_COUNTER = 0 -- 115
local function toBase36(value) -- 117
	if value <= 0 then -- 117
		return "0" -- 118
	end -- 118
	local remaining = math.floor(value) -- 119
	local out = "" -- 120
	while remaining > 0 do -- 120
		local digit = remaining % 36 -- 122
		out = string.sub(TOOL_CALL_ID_ALPHABET, digit + 1, digit + 1) .. out -- 123
		remaining = math.floor(remaining / 36) -- 124
	end -- 124
	return out -- 126
end -- 117
function ____exports.createLocalToolCallId() -- 129
	TOOL_CALL_ID_COUNTER = TOOL_CALL_ID_COUNTER + 1 -- 130
	local timePart = toBase36(os.time()) -- 131
	local counterPart = toBase36(TOOL_CALL_ID_COUNTER) -- 132
	return ("tc" .. timePart) .. counterPart -- 133
end -- 129
function ____exports.createStudioModelRequestId() -- 136
	STUDIO_MODEL_REQUEST_COUNTER = STUDIO_MODEL_REQUEST_COUNTER + 1 -- 137
	return ((("mr" .. toBase36(os.time())) .. toBase36(STUDIO_MODEL_REQUEST_COUNTER)) .. toBase36(math.floor(math.random() * 1000000000))) .. toBase36(math.floor(math.random() * 1000000000)) -- 140
end -- 136
local function normalizeCompletionText(value) -- 174
	if type(value) ~= "string" then -- 174
		return "" -- 175
	end -- 175
	return __TS__StringSlice( -- 176
		__TS__StringTrim(____exports.sanitizeUTF8(value)), -- 176
		0, -- 176
		AgentConfig.AGENT_LIMITS.completionTextMaxChars -- 176
	) -- 176
end -- 174
local function normalizeCompletionTextList(value, maxItems) -- 179
	if maxItems == nil then -- 179
		maxItems = AgentConfig.AGENT_LIMITS.completionListMaxItems -- 181
	end -- 181
	if not __TS__ArrayIsArray(value) then -- 181
		return {} -- 183
	end -- 183
	local items = {} -- 184
	do -- 184
		local i = 0 -- 185
		while i < #value and #items < maxItems do -- 185
			local item = normalizeCompletionText(value[i + 1]) -- 186
			if item ~= "" and __TS__ArrayIndexOf(items, item) < 0 then -- 186
				items[#items + 1] = item -- 187
			end -- 187
			i = i + 1 -- 185
		end -- 185
	end -- 185
	return items -- 189
end -- 179
function ____exports.normalizeAgentCompletionReport(value) -- 192
	local row = value and not __TS__ArrayIsArray(value) and type(value) == "table" and value or ({}) -- 193
	local outcome = (row.outcome == "partial" or row.outcome == "blocked") and row.outcome or "completed" -- 196
	local validation = {} -- 199
	if __TS__ArrayIsArray(row.validation) then -- 199
		do -- 199
			local i = 0 -- 201
			while i < #row.validation and #validation < AgentConfig.AGENT_LIMITS.completionListMaxItems do -- 201
				do -- 201
					local raw = row.validation[i + 1] -- 202
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 202
						goto __continue42 -- 203
					end -- 203
					local item = raw -- 204
					local kind = (item.kind == "runtime" or item.kind == "manual") and item.kind or (item.kind == "build" and "build" or nil) -- 205
					local result = (item.result == "passed" or item.result == "failed" or item.result == "not_run") and item.result or nil -- 206
					if kind == nil or result == nil then -- 206
						goto __continue42 -- 207
					end -- 207
					validation[#validation + 1] = { -- 208
						kind = kind, -- 209
						result = result, -- 210
						evidence = normalizeCompletionTextList(item.evidence, AgentConfig.AGENT_LIMITS.completionEvidenceMaxItems) -- 211
					} -- 211
				end -- 211
				::__continue42:: -- 211
				i = i + 1 -- 201
			end -- 201
		end -- 201
	end -- 201
	local learningCandidates = {} -- 215
	if __TS__ArrayIsArray(row.learningCandidates) then -- 215
		do -- 215
			local i = 0 -- 217
			while i < #row.learningCandidates and #learningCandidates < AgentConfig.AGENT_LIMITS.completionListMaxItems do -- 217
				do -- 217
					local raw = row.learningCandidates[i + 1] -- 218
					if not raw or __TS__ArrayIsArray(raw) or type(raw) ~= "table" then -- 218
						goto __continue47 -- 219
					end -- 219
					local item = raw -- 220
					local claim = normalizeCompletionText(item.claim) -- 221
					if claim == "" then -- 221
						goto __continue47 -- 222
					end -- 222
					learningCandidates[#learningCandidates + 1] = { -- 223
						claim = claim, -- 224
						scope = (item.scope == "file" or item.scope == "engine") and item.scope or "project", -- 225
						evidence = normalizeCompletionTextList(item.evidence, AgentConfig.AGENT_LIMITS.completionEvidenceMaxItems), -- 226
						confidence = item.confidence == "inferred" and "inferred" or "observed" -- 227
					} -- 227
				end -- 227
				::__continue47:: -- 227
				i = i + 1 -- 217
			end -- 217
		end -- 217
	end -- 217
	return { -- 231
		outcome = outcome, -- 232
		budgetExhausted = row.budgetExhausted == true, -- 233
		validation = validation, -- 234
		knownIssues = normalizeCompletionTextList(row.knownIssues), -- 235
		assumptions = normalizeCompletionTextList(row.assumptions), -- 236
		learningCandidates = learningCandidates -- 237
	} -- 237
end -- 192
function ____exports.replaceFirst(text, oldStr, newStr) -- 245
	if oldStr == "" then -- 245
		return text -- 246
	end -- 246
	local idx = (string.find(text, oldStr, nil, true) or 0) - 1 -- 247
	if idx < 0 then -- 247
		return text -- 248
	end -- 248
	return (__TS__StringSubstring(text, 0, idx) .. newStr) .. __TS__StringSubstring(text, idx + #oldStr) -- 249
end -- 245
local function getLeadingWhitespace(text) -- 252
	local i = 0 -- 253
	while i < #text do -- 253
		local ch = __TS__StringAccess(text, i) -- 255
		if ch ~= " " and ch ~= "\t" then -- 255
			break -- 256
		end -- 256
		i = i + 1 -- 257
	end -- 257
	return __TS__StringSubstring(text, 0, i) -- 259
end -- 252
local function getCommonIndentPrefix(lines) -- 262
	local common -- 263
	do -- 263
		local i = 0 -- 264
		while i < #lines do -- 264
			do -- 264
				local line = lines[i + 1] -- 265
				if __TS__StringTrim(line) == "" then -- 265
					goto __continue58 -- 266
				end -- 266
				local indent = getLeadingWhitespace(line) -- 267
				if common == nil then -- 267
					common = indent -- 269
					goto __continue58 -- 270
				end -- 270
				local j = 0 -- 272
				local maxLen = math.min(#common, #indent) -- 273
				while j < maxLen and __TS__StringAccess(common, j) == __TS__StringAccess(indent, j) do -- 273
					j = j + 1 -- 275
				end -- 275
				common = __TS__StringSubstring(common, 0, j) -- 277
				if common == "" then -- 277
					break -- 278
				end -- 278
			end -- 278
			::__continue58:: -- 278
			i = i + 1 -- 264
		end -- 264
	end -- 264
	return common or "" -- 280
end -- 262
local function removeIndentPrefix(line, indent) -- 283
	if indent ~= "" and __TS__StringStartsWith(line, indent) then -- 283
		return __TS__StringSubstring(line, #indent) -- 285
	end -- 285
	local lineIndent = getLeadingWhitespace(line) -- 287
	local j = 0 -- 288
	local maxLen = math.min(#lineIndent, #indent) -- 289
	while j < maxLen and __TS__StringAccess(lineIndent, j) == __TS__StringAccess(indent, j) do -- 289
		j = j + 1 -- 291
	end -- 291
	return __TS__StringSubstring(line, j) -- 293
end -- 283
local function dedentLines(lines) -- 296
	local indent = getCommonIndentPrefix(lines) -- 297
	return { -- 298
		indent = indent, -- 299
		lines = __TS__ArrayMap( -- 300
			lines, -- 300
			function(____, line) return removeIndentPrefix(line, indent) end -- 300
		) -- 300
	} -- 300
end -- 296
local function findWhitespaceTolerantReplacement(content, oldStr, newStr) -- 304
	local function foldWhitespace(text, withMap) -- 310
		local parts = {} -- 311
		local map = {} -- 312
		local i = 0 -- 313
		while i < #text do -- 313
			local ch = __TS__StringAccess(text, i) -- 315
			if ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then -- 315
				local start = i -- 317
				while i < #text do -- 317
					local next = __TS__StringAccess(text, i) -- 319
					if next ~= " " and next ~= "\t" and next ~= "\n" and next ~= "\r" then -- 319
						break -- 320
					end -- 320
					i = i + 1 -- 321
				end -- 321
				parts[#parts + 1] = " " -- 323
				if withMap then -- 323
					map[#map + 1] = {char = " ", start = start, ["end"] = i} -- 324
				end -- 324
			else -- 324
				parts[#parts + 1] = ch -- 326
				if withMap then -- 326
					map[#map + 1] = {char = ch, start = i, ["end"] = i + 1} -- 327
				end -- 327
				i = i + 1 -- 328
			end -- 328
		end -- 328
		return { -- 331
			text = table.concat(parts, ""), -- 331
			map = map -- 331
		} -- 331
	end -- 310
	local foldedContent = foldWhitespace(content, true) -- 333
	local foldedOld = __TS__StringTrim(foldWhitespace(oldStr, false).text) -- 334
	if foldedOld == "" then -- 334
		return {success = false, message = "old_str not found in file"} -- 336
	end -- 336
	local matches = {} -- 338
	local pos = 0 -- 339
	while true do -- 339
		local idx = (string.find( -- 341
			foldedContent.text, -- 341
			foldedOld, -- 341
			math.max(pos + 1, 1), -- 341
			true -- 341
		) or 0) - 1 -- 341
		if idx < 0 then -- 341
			break -- 342
		end -- 342
		local lastIdx = idx + #foldedOld - 1 -- 343
		local startMap = foldedContent.map[idx + 1] -- 344
		local endMap = foldedContent.map[lastIdx + 1] -- 345
		if startMap ~= nil and endMap ~= nil then -- 345
			matches[#matches + 1] = {start = startMap.start, ["end"] = endMap["end"]} -- 347
		end -- 347
		pos = idx + #foldedOld -- 349
	end -- 349
	if #matches == 0 then -- 349
		return {success = false, message = "old_str not found in file"} -- 352
	end -- 352
	if #matches > 1 then -- 352
		return { -- 355
			success = false, -- 356
			message = ("old_str appears " .. tostring(#matches)) .. " times in file after whitespace normalization. Please provide more context to uniquely identify the target location." -- 357
		} -- 357
	end -- 357
	local match = matches[1] -- 360
	return { -- 361
		success = true, -- 362
		content = (__TS__StringSubstring(content, 0, match.start) .. newStr) .. __TS__StringSubstring(content, match["end"]) -- 363
	} -- 363
end -- 304
function ____exports.findIndentTolerantReplacement(content, oldStr, newStr) -- 367
	local contentLines = __TS__StringSplit(content, "\n") -- 372
	local oldLines = __TS__StringSplit(oldStr, "\n") -- 373
	if #oldLines == 0 then -- 373
		return {success = false, message = "old_str not found in file"} -- 375
	end -- 375
	local dedentedOld = dedentLines(oldLines) -- 377
	local dedentedOldText = table.concat(dedentedOld.lines, "\n") -- 378
	local dedentedNew = dedentLines(__TS__StringSplit(newStr, "\n")) -- 379
	local matches = {} -- 380
	do -- 380
		local start = 0 -- 381
		while start <= #contentLines - #oldLines do -- 381
			local candidateLines = __TS__ArraySlice(contentLines, start, start + #oldLines) -- 382
			local dedentedCandidate = dedentLines(candidateLines) -- 383
			if table.concat(dedentedCandidate.lines, "\n") == dedentedOldText then -- 383
				matches[#matches + 1] = {start = start, ["end"] = start + #oldLines, indent = dedentedCandidate.indent} -- 385
			end -- 385
			start = start + 1 -- 381
		end -- 381
	end -- 381
	if #matches == 0 then -- 381
		return findWhitespaceTolerantReplacement(content, oldStr, newStr) -- 393
	end -- 393
	if #matches > 1 then -- 393
		return { -- 396
			success = false, -- 397
			message = ("old_str appears " .. tostring(#matches)) .. " times in file after indentation normalization. Please provide more context to uniquely identify the target location." -- 398
		} -- 398
	end -- 398
	local match = matches[1] -- 401
	local rebuiltNewLines = __TS__ArrayMap( -- 402
		dedentedNew.lines, -- 402
		function(____, line) return line == "" and "" or match.indent .. line end -- 402
	) -- 402
	local ____array_7 = __TS__SparseArrayNew(table.unpack(__TS__ArraySlice(contentLines, 0, match.start))) -- 402
	__TS__SparseArrayPush( -- 402
		____array_7, -- 402
		table.unpack(rebuiltNewLines) -- 405
	) -- 405
	__TS__SparseArrayPush( -- 405
		____array_7, -- 405
		table.unpack(__TS__ArraySlice(contentLines, match["end"])) -- 406
	) -- 406
	local nextLines = {__TS__SparseArraySpread(____array_7)} -- 403
	return { -- 408
		success = true, -- 408
		content = table.concat(nextLines, "\n") -- 408
	} -- 408
end -- 367
local function previewText(text, maxLen) -- 411
	if maxLen == nil then -- 411
		maxLen = 200 -- 411
	end -- 411
	if text == "" then -- 411
		return "" -- 412
	end -- 412
	local compact = __TS__StringReplace( -- 413
		__TS__StringReplace(text, "\r", "\\r"), -- 413
		"\n", -- 413
		"\\n" -- 413
	) -- 413
	if #compact <= maxLen then -- 413
		return compact -- 414
	end -- 414
	return __TS__StringSlice(compact, 0, maxLen) .. "..." -- 415
end -- 411
function ____exports.safeJsonEncode(value, format, emptyAsArray, numAsStr, maxDepth) -- 452
	if format == nil then -- 452
		format = false -- 452
	end -- 452
	if emptyAsArray == nil then -- 452
		emptyAsArray = true -- 452
	end -- 452
	if numAsStr == nil then -- 452
		numAsStr = false -- 452
	end -- 452
	if maxDepth == nil then -- 452
		maxDepth = 128 -- 452
	end -- 452
	return json.encode( -- 453
		sanitizeJSONValue(value), -- 454
		format, -- 455
		emptyAsArray, -- 456
		numAsStr, -- 457
		maxDepth -- 458
	) -- 458
end -- 452
local function encodeStableJSONValue(value, emptyAsArray, depth) -- 462
	if depth > 128 then -- 462
		error("Too many nested JSON values") -- 463
	end -- 463
	if __TS__ArrayIsArray(value) then -- 463
		return ("[" .. table.concat( -- 465
			__TS__ArrayMap( -- 465
				value, -- 465
				function(____, item) return encodeStableJSONValue(item, emptyAsArray, depth + 1) end -- 465
			), -- 465
			"," -- 465
		)) .. "]" -- 465
	end -- 465
	if type(value) == "table" then -- 465
		local record = value -- 468
		local keys = __TS__ObjectKeys(record) -- 469
		if #keys == 0 then -- 469
			return emptyAsArray and "[]" or "{}" -- 470
		end -- 470
		local fields = {} -- 471
		__TS__ArraySort(keys) -- 472
		for ____, key in ipairs(keys) do -- 473
			if type(key) ~= "string" then -- 473
				error("JSON object keys must be strings") -- 474
			end -- 474
			local name = encodeStableJSONValue(key, emptyAsArray, depth + 1) -- 475
			fields[#fields + 1] = (name .. ":") .. encodeStableJSONValue(record[key], emptyAsArray, depth + 1) -- 476
		end -- 476
		return ("{" .. table.concat(fields, ",")) .. "}" -- 478
	end -- 478
	local encoded, err = ____exports.safeJsonEncode(value, false, emptyAsArray) -- 480
	if encoded == nil then -- 480
		error(err or "JSON value could not be encoded") -- 481
	end -- 481
	return encoded -- 482
end -- 462
--- Keep nested schema and message fields stable when Lua's hash seed changes.
function ____exports.safeStableJsonEncode(value, emptyAsArray) -- 486
	if emptyAsArray == nil then -- 486
		emptyAsArray = true -- 486
	end -- 486
	local ok, result = pcall(function() return encodeStableJSONValue(value, emptyAsArray, 0) end) -- 487
	if ok then -- 487
		return result, nil -- 488
	end -- 488
	return nil, tostring(result) -- 489
end -- 486
local function isPlainRecord(value) -- 500
	return type(value) == "table" and value ~= nil and not __TS__ArrayIsArray(value) -- 501
end -- 500
local function normalizeLLMJSONResponse(text) -- 504
	return __TS__StringTrim(text) -- 505
end -- 504
local function utf8TakeHead(text, maxChars) -- 508
	if maxChars <= 0 or text == "" then -- 508
		return "" -- 509
	end -- 509
	local nextPos = utf8.offset(text, maxChars + 1) -- 510
	if nextPos == nil then -- 510
		return text -- 511
	end -- 511
	return string.sub(text, 1, nextPos - 1) -- 512
end -- 508
local function utf8TakeTail(text, maxChars) -- 515
	if maxChars <= 0 or text == "" then -- 515
		return "" -- 516
	end -- 516
	local charLen = utf8.len(text) -- 517
	if charLen == nil or charLen <= maxChars then -- 517
		return text -- 518
	end -- 518
	local startChar = math.max(1, charLen - maxChars + 1) -- 519
	local startPos = utf8.offset(text, startChar) -- 520
	if startPos == nil then -- 520
		return text -- 521
	end -- 521
	return string.sub(text, startPos) -- 522
end -- 515
function ____exports.estimateTextTokens(text) -- 525
	if text == "" then -- 525
		return 0 -- 526
	end -- 526
	return App:estimateTokens(text) -- 527
end -- 525
local function estimateMessagesTokens(messages) -- 530
	local total = 0 -- 531
	do -- 531
		local i = 0 -- 532
		while i < #messages do -- 532
			local message = messages[i + 1] -- 533
			total = total + 8 -- 534
			total = total + ____exports.estimateTextTokens(message.role or "") -- 535
			total = total + ____exports.estimateTextTokens(message.content or "") -- 536
			total = total + ____exports.estimateTextTokens(message.name or "") -- 537
			total = total + ____exports.estimateTextTokens(message.tool_call_id or "") -- 538
			total = total + ____exports.estimateTextTokens(message.reasoning_content or "") -- 539
			local toolCallsText = ____exports.safeStableJsonEncode(message.tool_calls or ({})) -- 540
			total = total + ____exports.estimateTextTokens(toolCallsText or "") -- 541
			i = i + 1 -- 532
		end -- 532
	end -- 532
	return total -- 543
end -- 530
local function estimateOptionsTokens(options) -- 546
	local text = ____exports.safeStableJsonEncode(options) -- 547
	return text and ____exports.estimateTextTokens(text) or 0 -- 548
end -- 546
local function getReservedOutputTokens(options, contextWindow) -- 551
	local explicitMax = type(options.max_tokens) == "number" and math.floor(options.max_tokens) or (type(options.max_completion_tokens) == "number" and math.floor(options.max_completion_tokens) or 0) -- 552
	if explicitMax > 0 then -- 552
		return math.max(256, explicitMax) -- 557
	end -- 557
	return math.max( -- 558
		1024, -- 558
		math.floor(contextWindow * 0.2) -- 558
	) -- 558
end -- 551
--- Plan an Agent decision without treating its configured maximum output as used input.
function ____exports.planAgentDecisionRequest(messages, options, config) -- 562
	local contextWindow = config.contextWindow > 0 and math.floor(config.contextWindow) or 64000 -- 563
	local requestOptions = resolveLLMRequestOptions(options, config, "decision") -- 564
	local outputField = type(requestOptions.max_completion_tokens) == "number" and "max_completion_tokens" or "max_tokens" -- 565
	local configuredOutput = requestOptions[outputField] -- 566
	local outputCeiling = type(configuredOutput) == "number" and configuredOutput >= 1 and math.floor(configuredOutput) or getReservedOutputTokens({}, contextWindow) -- 567
	__TS__Delete(requestOptions, "max_tokens") -- 571
	__TS__Delete(requestOptions, "max_completion_tokens") -- 572
	requestOptions[outputField] = outputCeiling -- 573
	local messagesTokens = estimateMessagesTokens(messages) -- 574
	local structuralOverhead = math.max(256, #messages * 16) -- 575
	local fixedTokens = estimateOptionsTokens(requestOptions) + structuralOverhead -- 576
	local usedTokens = messagesTokens + fixedTokens -- 577
	local safetyMargin = 256 -- 578
	local minimumOutput = math.max( -- 579
		256, -- 579
		math.min(1024, outputCeiling) -- 579
	) -- 579
	local inputBudget = math.max(0, contextWindow - fixedTokens - safetyMargin - minimumOutput) -- 580
	local outputLimit = math.min( -- 581
		outputCeiling, -- 581
		math.max(0, contextWindow - usedTokens - safetyMargin) -- 581
	) -- 581
	requestOptions[outputField] = outputLimit -- 582
	return { -- 583
		options = requestOptions, -- 583
		contextWindow = contextWindow, -- 583
		messagesTokens = messagesTokens, -- 583
		structuralOverhead = structuralOverhead, -- 583
		usedTokens = usedTokens, -- 583
		inputBudget = inputBudget, -- 583
		outputLimit = outputLimit -- 583
	} -- 583
end -- 562
function ____exports.getInputTokenBudget(messages, options, config) -- 586
	local contextWindow = config.contextWindow > 0 and math.floor(config.contextWindow) or 64000 -- 587
	local reservedOutputTokens = getReservedOutputTokens(options, contextWindow) -- 590
	local optionTokens = estimateOptionsTokens(options) -- 591
	local structuralOverhead = math.max(256, #messages * 16) -- 592
	return math.max(0, contextWindow - reservedOutputTokens - optionTokens - structuralOverhead) -- 593
end -- 586
function ____exports.clipTextToTokenBudget(text, budgetTokens) -- 596
	if budgetTokens <= 0 or text == "" then -- 596
		return "" -- 597
	end -- 597
	local estimated = ____exports.estimateTextTokens(text) -- 598
	if estimated <= budgetTokens then -- 598
		return text -- 599
	end -- 599
	local marker = "\n...\n" -- 603
	if ____exports.estimateTextTokens(marker) > budgetTokens then -- 603
		return "" -- 604
	end -- 604
	local characters = utf8.len(text) -- 605
	if characters == nil then -- 605
		return "" -- 606
	end -- 606
	local low = 0 -- 607
	local high = characters -- 608
	local best = marker -- 609
	while low <= high do -- 609
		local keep = math.floor((low + high) / 2) -- 611
		local head = math.floor(keep * 0.35) -- 612
		local candidate = (utf8TakeHead(text, head) .. marker) .. utf8TakeTail(text, keep - head) -- 613
		if ____exports.estimateTextTokens(candidate) <= budgetTokens then -- 613
			best = candidate -- 615
			low = keep + 1 -- 616
		else -- 616
			high = keep - 1 -- 618
		end -- 618
	end -- 618
	return best -- 621
end -- 596
local function isXMLWhitespaceChar(ch) -- 624
	return ch == " " or ch == "\t" or ch == "\n" or ch == "\r" -- 625
end -- 624
local function findLineStart(value, from) -- 628
	local i = from -- 629
	while i >= 0 do -- 629
		if __TS__StringAccess(value, i) == "\n" then -- 629
			return i + 1 -- 631
		end -- 631
		i = i - 1 -- 632
	end -- 632
	return 0 -- 634
end -- 628
local function findLastLiteral(text, needle) -- 637
	if needle == "" then -- 637
		return #text -- 638
	end -- 638
	local last = -1 -- 639
	local from = 0 -- 640
	while from <= #text - #needle do -- 640
		local pos = (string.find( -- 642
			text, -- 642
			needle, -- 642
			math.max(from + 1, 1), -- 642
			true -- 642
		) or 0) - 1 -- 642
		if pos < 0 then -- 642
			break -- 643
		end -- 643
		last = pos -- 644
		from = pos + 1 -- 645
	end -- 645
	return last -- 647
end -- 637
local function unwrapXMLRawText(text) -- 650
	local trimmed = __TS__StringTrim(text) -- 651
	if __TS__StringStartsWith(trimmed, "<![CDATA[") and __TS__StringEndsWith(trimmed, "]]>") then -- 651
		return __TS__StringSlice(trimmed, 9, #trimmed - 3) -- 653
	end -- 653
	return text -- 655
end -- 650
local function readSimpleXMLTagName(source, openStart, openEnd) -- 658
	local rawTag = __TS__StringTrim(__TS__StringSlice(source, openStart + 1, openEnd)) -- 659
	if rawTag == "" then -- 659
		return { -- 661
			success = false, -- 661
			message = "invalid xml: empty tag at offset " .. tostring(openStart) -- 661
		} -- 661
	end -- 661
	local selfClosing = false -- 663
	local tagText = rawTag -- 664
	if __TS__StringEndsWith(tagText, "/") then -- 664
		selfClosing = true -- 666
		tagText = __TS__StringTrim(__TS__StringSlice(tagText, 0, #tagText - 1)) -- 667
	end -- 667
	local tagName = "" -- 669
	do -- 669
		local i = 0 -- 670
		while i < #tagText do -- 670
			local ch = __TS__StringAccess(tagText, i) -- 671
			if isXMLWhitespaceChar(ch) or ch == "/" then -- 671
				break -- 672
			end -- 672
			tagName = tagName .. ch -- 673
			i = i + 1 -- 670
		end -- 670
	end -- 670
	if tagName == "" then -- 670
		return {success = false, message = ("invalid xml: unsupported tag syntax <" .. rawTag) .. ">"} -- 676
	end -- 676
	return {success = true, tagName = tagName, selfClosing = selfClosing} -- 678
end -- 658
local function findMatchingXMLClose(source, tagName, contentStart) -- 681
	local sameOpenPrefix = "<" .. tagName -- 682
	local sameCloseToken = ("</" .. tagName) .. ">" -- 683
	local pos = contentStart -- 684
	local depth = 1 -- 685
	while pos < #source do -- 685
		do -- 685
			local lt = (string.find( -- 687
				source, -- 687
				"<", -- 687
				math.max(pos + 1, 1), -- 687
				true -- 687
			) or 0) - 1 -- 687
			if lt < 0 then -- 687
				break -- 688
			end -- 688
			if __TS__StringStartsWith(source, "<![CDATA[", lt) then -- 688
				local cdataEnd = (string.find( -- 690
					source, -- 690
					"]]>", -- 690
					math.max(lt + 9 + 1, 1), -- 690
					true -- 690
				) or 0) - 1 -- 690
				if cdataEnd < 0 then -- 690
					return {success = false, message = "invalid xml: unterminated CDATA"} -- 691
				end -- 691
				pos = cdataEnd + 3 -- 692
				goto __continue167 -- 693
			end -- 693
			if __TS__StringStartsWith(source, "<!--", lt) then
				local commentEnd = (string.find( -- 696
					source, -- 696
					"-->",
					math.max(lt + 4 + 1, 1), -- 696
					true -- 696
				) or 0) - 1 -- 696
				if commentEnd < 0 then -- 696
					return {success = false, message = "invalid xml: unterminated comment"} -- 697
				end -- 697
				pos = commentEnd + 3 -- 698
				goto __continue167 -- 699
			end -- 699
			if __TS__StringStartsWith(source, sameCloseToken, lt) then -- 699
				depth = depth - 1 -- 702
				if depth == 0 then -- 702
					return {success = true, closeStart = lt} -- 703
				end -- 703
				pos = lt + #sameCloseToken -- 704
				goto __continue167 -- 705
			end -- 705
			if __TS__StringStartsWith(source, sameOpenPrefix, lt) then -- 705
				local openEnd = (string.find( -- 708
					source, -- 708
					">", -- 708
					math.max(lt + 1, 1), -- 708
					true -- 708
				) or 0) - 1 -- 708
				if openEnd < 0 then -- 708
					return {success = false, message = "invalid xml: unterminated opening tag"} -- 709
				end -- 709
				local tagInfo = readSimpleXMLTagName(source, lt, openEnd) -- 710
				if not tagInfo.success then -- 710
					return tagInfo -- 711
				end -- 711
				if tagInfo.tagName == tagName and not tagInfo.selfClosing then -- 711
					depth = depth + 1 -- 713
				end -- 713
				pos = openEnd + 1 -- 715
				goto __continue167 -- 716
			end -- 716
			local genericEnd = (string.find( -- 718
				source, -- 718
				">", -- 718
				math.max(lt + 1, 1), -- 718
				true -- 718
			) or 0) - 1 -- 718
			if genericEnd < 0 then -- 718
				return {success = false, message = "invalid xml: unterminated nested tag"} -- 719
			end -- 719
			pos = genericEnd + 1 -- 720
		end -- 720
		::__continue167:: -- 720
	end -- 720
	return {success = false, message = ("invalid xml: missing closing tag </" .. tagName) .. ">"} -- 722
end -- 681
function ____exports.extractXMLFromText(text) -- 725
	local source = __TS__StringTrim(text) -- 726
	local function extractFencedBlock(fence) -- 727
		if not __TS__StringStartsWith(source, fence) then -- 727
			return nil -- 728
		end -- 728
		local firstLineEnd = (string.find( -- 729
			source, -- 729
			"\n", -- 729
			math.max(1, 1), -- 729
			true -- 729
		) or 0) - 1 -- 729
		if firstLineEnd < 0 then -- 729
			return nil -- 730
		end -- 730
		local searchPos = firstLineEnd + 1 -- 731
		local closingFencePositions = {} -- 732
		while searchPos < #source do -- 732
			local ____end = (string.find( -- 734
				source, -- 734
				"```", -- 734
				math.max(searchPos + 1, 1), -- 734
				true -- 734
			) or 0) - 1 -- 734
			if ____end < 0 then -- 734
				break -- 735
			end -- 735
			local lineStart = findLineStart(source, ____end - 1) -- 736
			local lineEnd = (string.find( -- 737
				source, -- 737
				"\n", -- 737
				math.max(____end + 1, 1), -- 737
				true -- 737
			) or 0) - 1 -- 737
			local actualLineEnd = lineEnd >= 0 and lineEnd or #source -- 738
			if __TS__StringTrim(__TS__StringSlice(source, lineStart, actualLineEnd)) == "```" then -- 738
				closingFencePositions[#closingFencePositions + 1] = ____end -- 740
			end -- 740
			searchPos = ____end + 1 -- 742
		end -- 742
		do -- 742
			local i = #closingFencePositions - 1 -- 744
			while i >= 0 do -- 744
				do -- 744
					local closingFencePos = closingFencePositions[i + 1] -- 745
					local afterFence = __TS__StringTrim(__TS__StringSlice(source, closingFencePos + 3)) -- 746
					if afterFence ~= "" then -- 746
						goto __continue188 -- 747
					end -- 747
					return __TS__StringTrim(__TS__StringSlice(source, firstLineEnd + 1, closingFencePos)) -- 748
				end -- 748
				::__continue188:: -- 748
				i = i - 1 -- 744
			end -- 744
		end -- 744
		return nil -- 750
	end -- 727
	local xmlBlock = extractFencedBlock("```xml") -- 752
	if xmlBlock ~= nil then -- 752
		return xmlBlock -- 753
	end -- 753
	local genericBlock = extractFencedBlock("```") -- 754
	if genericBlock ~= nil then -- 754
		return genericBlock -- 755
	end -- 755
	return source -- 756
end -- 725
function ____exports.parseSimpleXMLChildren(source) -- 759
	local result = {} -- 760
	local pos = 0 -- 761
	while pos < #source do -- 761
		do -- 761
			while pos < #source and isXMLWhitespaceChar(__TS__StringAccess(source, pos)) do -- 761
				pos = pos + 1 -- 763
			end -- 763
			if pos >= #source then -- 763
				break -- 764
			end -- 764
			if __TS__StringAccess(source, pos) ~= "<" then -- 764
				return { -- 766
					success = false, -- 766
					message = "invalid xml: expected tag at offset " .. tostring(pos) -- 766
				} -- 766
			end -- 766
			if __TS__StringStartsWith(source, "</", pos) then -- 766
				return { -- 769
					success = false, -- 769
					message = "invalid xml: unexpected closing tag at offset " .. tostring(pos) -- 769
				} -- 769
			end -- 769
			local openEnd = (string.find( -- 771
				source, -- 771
				">", -- 771
				math.max(pos + 1, 1), -- 771
				true -- 771
			) or 0) - 1 -- 771
			if openEnd < 0 then -- 771
				return {success = false, message = "invalid xml: unterminated opening tag"} -- 773
			end -- 773
			local tagInfo = readSimpleXMLTagName(source, pos, openEnd) -- 775
			if not tagInfo.success then -- 775
				return tagInfo -- 776
			end -- 776
			if tagInfo.selfClosing then -- 776
				result[tagInfo.tagName] = "" -- 778
				pos = openEnd + 1 -- 779
				goto __continue193 -- 780
			end -- 780
			local closeRes = findMatchingXMLClose(source, tagInfo.tagName, openEnd + 1) -- 782
			if not closeRes.success then -- 782
				return closeRes -- 783
			end -- 783
			local closeToken = ("</" .. tagInfo.tagName) .. ">" -- 784
			result[tagInfo.tagName] = unwrapXMLRawText(__TS__StringSlice(source, openEnd + 1, closeRes.closeStart)) -- 785
			pos = closeRes.closeStart + #closeToken -- 786
		end -- 786
		::__continue193:: -- 786
	end -- 786
	return {success = true, obj = result} -- 788
end -- 759
function ____exports.parseXMLObjectFromText(text, rootTag) -- 791
	local xmlText = ____exports.extractXMLFromText(text) -- 792
	local rootOpen = ("<" .. rootTag) .. ">" -- 793
	local rootClose = ("</" .. rootTag) .. ">" -- 794
	local start = (string.find(xmlText, rootOpen, nil, true) or 0) - 1 -- 795
	local ____end = findLastLiteral(xmlText, rootClose) -- 796
	if start < 0 or ____end < start then -- 796
		return {success = false, message = ("invalid xml: missing <" .. rootTag) .. "> root"} -- 798
	end -- 798
	local beforeRoot = __TS__StringTrim(__TS__StringSlice(xmlText, 0, start)) -- 800
	local afterRoot = __TS__StringTrim(__TS__StringSlice(xmlText, ____end + #rootClose)) -- 801
	if beforeRoot ~= "" or afterRoot ~= "" then -- 801
		return {success = false, message = "invalid xml: root must be the only top-level block"} -- 803
	end -- 803
	local rootContent = __TS__StringSlice(xmlText, start + #rootOpen, ____end) -- 805
	return ____exports.parseSimpleXMLChildren(rootContent) -- 806
end -- 791
function ____exports.fitMessagesToContext(messages, options, config) -- 809
	local modelName = string.lower(config.model) -- 816
	local shouldEchoReasoningContent = __TS__ArraySome( -- 817
		messages, -- 817
		function(____, message) return type(message.reasoning_content) == "string" end -- 817
	) or (normalizeReasoningEffort(config.reasoningEffort) or "") ~= "" or __TS__StringIncludes(modelName, "reasoner") or __TS__StringIncludes(modelName, "thinking") -- 817
	local cloned = __TS__ArrayMap( -- 821
		messages, -- 821
		function(____, message) -- 821
			local clonedMessage = __TS__ObjectAssign({}, message) -- 822
			if shouldEchoReasoningContent and clonedMessage.role == "assistant" and type(clonedMessage.reasoning_content) ~= "string" then -- 822
				clonedMessage.reasoning_content = "" -- 828
			end -- 828
			return clonedMessage -- 830
		end -- 821
	) -- 821
	local budgetTokens = ____exports.getInputTokenBudget(cloned, options, config) -- 832
	local originalTokens = estimateMessagesTokens(cloned) -- 833
	if originalTokens <= budgetTokens then -- 833
		return { -- 835
			messages = cloned, -- 836
			trimmed = false, -- 837
			originalTokens = originalTokens, -- 838
			fittedTokens = originalTokens, -- 839
			budgetTokens = budgetTokens -- 840
		} -- 840
	end -- 840
	local function roleOverhead(message) -- 844
		return ____exports.estimateTextTokens(message.role or "") + 8 -- 844
	end -- 844
	local fixedOverhead = 0 -- 845
	local contentIndexes = {} -- 846
	do -- 846
		local i = 0 -- 847
		while i < #cloned do -- 847
			fixedOverhead = fixedOverhead + roleOverhead(cloned[i + 1]) -- 848
			contentIndexes[#contentIndexes + 1] = i -- 849
			i = i + 1 -- 847
		end -- 847
	end -- 847
	local contentBudget = math.max(64, budgetTokens - fixedOverhead) -- 851
	if #contentIndexes == 1 then -- 851
		local idx = contentIndexes[1] -- 853
		cloned[idx + 1].content = ____exports.clipTextToTokenBudget(cloned[idx + 1].content or "", contentBudget) -- 854
		local fittedTokens = estimateMessagesTokens(cloned) -- 855
		return { -- 856
			messages = cloned, -- 857
			trimmed = true, -- 858
			originalTokens = originalTokens, -- 859
			fittedTokens = fittedTokens, -- 860
			budgetTokens = budgetTokens -- 861
		} -- 861
	end -- 861
	local nonSystemIndexes = {} -- 865
	local systemIndexes = {} -- 866
	do -- 866
		local i = 0 -- 867
		while i < #cloned do -- 867
			if cloned[i + 1].role == "system" then -- 867
				systemIndexes[#systemIndexes + 1] = i -- 868
			else -- 868
				nonSystemIndexes[#nonSystemIndexes + 1] = i -- 869
			end -- 869
			i = i + 1 -- 867
		end -- 867
	end -- 867
	local ____array_8 = __TS__SparseArrayNew(table.unpack(nonSystemIndexes)) -- 867
	__TS__SparseArrayPush( -- 867
		____array_8, -- 867
		table.unpack(systemIndexes) -- 871
	) -- 871
	local priorityIndexes = {__TS__SparseArraySpread(____array_8)} -- 871
	local remainingContentBudget = contentBudget -- 872
	do -- 872
		local i = #priorityIndexes - 1 -- 873
		while i >= 0 do -- 873
			local idx = priorityIndexes[i + 1] -- 874
			local message = cloned[idx + 1] -- 875
			local minBudget = message.role == "system" and 96 or 192 -- 876
			local target = math.max( -- 877
				minBudget, -- 877
				math.floor(remainingContentBudget / math.max(1, i + 1)) -- 877
			) -- 877
			message.content = ____exports.clipTextToTokenBudget(message.content or "", target) -- 878
			remainingContentBudget = remainingContentBudget - ____exports.estimateTextTokens(message.content or "") -- 879
			remainingContentBudget = math.max(0, remainingContentBudget) -- 880
			i = i - 1 -- 873
		end -- 873
	end -- 873
	local fittedTokens = estimateMessagesTokens(cloned) -- 883
	if fittedTokens > budgetTokens then -- 883
		do -- 883
			local i = 0 -- 885
			while i < #priorityIndexes and fittedTokens > budgetTokens do -- 885
				local idx = priorityIndexes[i + 1] -- 886
				local message = cloned[idx + 1] -- 887
				local currentTokens = ____exports.estimateTextTokens(message.content or "") -- 888
				local excess = fittedTokens - budgetTokens -- 889
				local nextBudget = math.max(message.role == "system" and 48 or 96, currentTokens - excess - 16) -- 890
				message.content = ____exports.clipTextToTokenBudget(message.content or "", nextBudget) -- 891
				fittedTokens = estimateMessagesTokens(cloned) -- 892
				i = i + 1 -- 885
			end -- 885
		end -- 885
	end -- 885
	if fittedTokens > budgetTokens then -- 885
		do -- 885
			local i = 0 -- 896
			while i < #priorityIndexes and fittedTokens > budgetTokens do -- 896
				do -- 896
					local idx = priorityIndexes[i + 1] -- 897
					if cloned[idx + 1].role == "system" then -- 897
						goto __continue225 -- 898
					end -- 898
					cloned[idx + 1].content = ____exports.clipTextToTokenBudget(cloned[idx + 1].content or "", 48) -- 899
					fittedTokens = estimateMessagesTokens(cloned) -- 900
				end -- 900
				::__continue225:: -- 900
				i = i + 1 -- 896
			end -- 896
		end -- 896
	end -- 896
	return { -- 903
		messages = cloned, -- 904
		trimmed = true, -- 905
		originalTokens = originalTokens, -- 906
		fittedTokens = fittedTokens, -- 907
		budgetTokens = budgetTokens -- 908
	} -- 908
end -- 809
local function postLLM(messages, config, options, stream, receiver, stopToken) -- 912
	local ____config_9 = config -- 920
	local url = ____config_9.url -- 920
	local apiKey = ____config_9.apiKey -- 920
	local model = ____config_9.model -- 920
	local studioGateway = ____config_9.studioGateway -- 920
	local ____config_10, ____requestSessionId_11 = config, "requestSessionId" -- 920
	if ____config_10[____requestSessionId_11] == nil then -- 920
		____config_10[____requestSessionId_11] = ____exports.createLocalToolCallId() -- 922
	end -- 922
	local requestSessionId = config.requestSessionId -- 922
	local requestTimeout = stream and LLM_STREAM_TIMEOUT or LLM_TIMEOUT -- 923
	local data = __TS__ObjectAssign({model = model}, options, {messages = messages, stream = stream}) -- 924
	local studioRequestId = studioGateway and ____exports.createStudioModelRequestId() or nil -- 930
	if stopToken == nil then -- 930
		stopToken = {stopped = false} -- 931
	end -- 931
	return __TS__New( -- 932
		__TS__Promise, -- 932
		function(____, resolve, reject) -- 932
			local requestId = 0 -- 933
			local settled = false -- 934
			local function finishResolve(text) -- 935
				if settled then -- 935
					return -- 936
				end -- 936
				settled = true -- 937
				resolve(nil, text) -- 938
			end -- 935
			local function finishReject(err) -- 940
				if settled then -- 940
					return -- 941
				end -- 941
				settled = true -- 942
				reject(nil, err) -- 943
			end -- 940
			Director.systemScheduler:schedule(function() -- 945
				if not settled then -- 945
					if stopToken.stopped then -- 945
						if requestId ~= 0 then -- 945
							HttpClient:cancel(requestId) -- 949
							requestId = 0 -- 950
						end -- 950
						finishReject("request cancelled") -- 952
						return true -- 953
					end -- 953
					return false -- 955
				end -- 955
				return true -- 957
			end) -- 945
			Director.systemScheduler:schedule(once(function() -- 959
				emit( -- 960
					"LLM_IN", -- 960
					table.concat( -- 960
						__TS__ArrayMap( -- 960
							messages, -- 960
							function(____, m, i) return (tostring(i) .. ": ") .. tostring(m.content) end -- 960
						), -- 960
						"\n" -- 960
					) -- 960
				) -- 960
				local jsonStr, err = ____exports.safeStableJsonEncode(data) -- 961
				if jsonStr ~= nil then -- 961
					local ____array_13 = __TS__SparseArrayNew( -- 961
						"Authorization: Bearer " .. apiKey, -- 964
						"Content-Type: application/json", -- 965
						receiver and "Accept: text/event-stream" or "Accept: application/json", -- 966
						table.unpack(studioRequestId and ({"X-Studio-Model-Request-Id: " .. studioRequestId}) or ({})) -- 967
					) -- 967
					__TS__SparseArrayPush( -- 967
						____array_13, -- 967
						table.unpack(not studioGateway and getProviderRequestHeaders(url, requestSessionId) or ({})) -- 968
					) -- 968
					local headers = {__TS__SparseArraySpread(____array_13)} -- 963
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
			end)) -- 959
		end -- 932
	) -- 932
end -- 912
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
			local ____opt_14 = opts.onDone -- 1024
			if ____opt_14 ~= nil then -- 1024
				____opt_14(dataPayload) -- 1027
			end -- 1027
			return -- 1028
		end -- 1028
		local obj, err = ____exports.safeJsonDecode(dataPayload) -- 1031
		if err == nil then -- 1031
			opts.onJSON(obj, dataPayload) -- 1033
		else -- 1033
			local ____opt_16 = opts.onError -- 1033
			if ____opt_16 ~= nil then -- 1033
				____opt_16(err, {raw = dataPayload}) -- 1035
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
	local ____temp_29 -- 1248
	if type(usage.prompt_cache_hit_tokens) == "number" then -- 1248
		____temp_29 = usage.prompt_cache_hit_tokens -- 1249
	else -- 1249
		local ____temp_28 -- 1250
		local ____opt_24 = usage.prompt_tokens_details -- 1250
		if type(____opt_24 and ____opt_24.cached_tokens) == "number" then -- 1250
			____temp_28 = usage.prompt_tokens_details.cached_tokens -- 1251
		else -- 1251
			local ____opt_26 = usage.input_tokens_details -- 1251
			____temp_28 = type(____opt_26 and ____opt_26.cached_tokens) == "number" and usage.input_tokens_details.cached_tokens or usage.cache_read_input_tokens -- 1252
		end -- 1252
		____temp_29 = ____temp_28 -- 1250
	end -- 1250
	local cachedInputTokens = ____temp_29 -- 1248
	local ____inputTokens_32 = inputTokens -- 1256
	local ____outputTokens_33 = outputTokens -- 1257
	local ____temp_34 = type(usage.total_tokens) == "number" and usage.total_tokens or nil -- 1258
	local ____temp_35 = type(cachedInputTokens) == "number" and cachedInputTokens or nil -- 1259
	local ____temp_36 = type(usage.prompt_cache_miss_tokens) == "number" and usage.prompt_cache_miss_tokens or nil -- 1260
	local ____opt_30 = usage.completion_tokens_details -- 1260
	return { -- 1255
		inputTokens = ____inputTokens_32, -- 1256
		outputTokens = ____outputTokens_33, -- 1257
		totalTokens = ____temp_34, -- 1258
		cachedInputTokens = ____temp_35, -- 1259
		cacheMissInputTokens = ____temp_36, -- 1260
		reasoningOutputTokens = type(____opt_30 and ____opt_30.reasoning_tokens) == "number" and usage.completion_tokens_details.reasoning_tokens or nil -- 1263
	} -- 1263
end -- 1238
function ____exports.validateAgentLLMConfig(config) -- 1309
	local ____opt_37 = config.customOptions -- 1309
	local visionModel = ____opt_37 and ____opt_37.visionModel -- 1310
	if visionModel ~= nil and visionModel ~= json.null and type(visionModel) ~= "string" then -- 1310
		return {success = false, message = "视觉模型名称 visionModel 必须是字符串；留空使用默认行为。"} -- 1312
	end -- 1312
	local ____opt_39 = config.customOptions -- 1312
	local auxiliaryOptions = ____opt_39 and ____opt_39.auxiliaryOptions -- 1314
	if auxiliaryOptions == nil then -- 1314
		return {success = true} -- 1315
	end -- 1315
	local emptyOptions = type(auxiliaryOptions) == "table" and auxiliaryOptions ~= nil and auxiliaryOptions ~= json.null and #__TS__ObjectKeys(auxiliaryOptions) == 0 -- 1316
	if isPlainRecord(auxiliaryOptions) or emptyOptions then -- 1316
		return {success = true} -- 1322
	end -- 1322
	return {success = false, message = "LLM 配置的 auxiliaryOptions 如有填写必须是对象（可以为空），请检查 LLM 配置"} -- 1324
end -- 1309
local function normalizeContextWindow(value) -- 1330
	if type(value) == "number" and value > 0 then -- 1330
		return math.floor(value) -- 1332
	end -- 1332
	return 64000 -- 1334
end -- 1330
local function normalizeLLMTemperature(value) -- 1337
	if type(value) == "number" then -- 1337
		return math.max( -- 1339
			0, -- 1339
			math.min(2, value) -- 1339
		) -- 1339
	end -- 1339
	return 0.1 -- 1341
end -- 1337
local function normalizeLLMMaxTokens(value) -- 1344
	if type(value) == "number" then -- 1344
		return math.max( -- 1346
			1, -- 1346
			math.floor(value) -- 1346
		) -- 1346
	end -- 1346
	return AgentConfig.AGENT_DEFAULTS.llmMaxTokens -- 1348
end -- 1344
local function normalizeLLMCustomOptions(value) -- 1357
	if type(value) ~= "string" then -- 1357
		return nil -- 1358
	end -- 1358
	local text = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1359
	if text == "" then -- 1359
		return nil -- 1360
	end -- 1360
	local decoded = ____exports.safeJsonDecode(text) -- 1361
	return isPlainRecord(decoded) and decoded or nil -- 1362
end -- 1357
function ____exports.getLLMConfigRecords() -- 1365
	upgradeLLMConfig() -- 1366
	local rows = DB:query("select * from LLMConfig", true) -- 1367
	local records = {} -- 1368
	if rows and #rows > 1 then -- 1368
		do -- 1368
			local i = 1 -- 1370
			while i < #rows do -- 1370
				local record = {} -- 1371
				do -- 1371
					local c = 0 -- 1372
					while c < #rows[i + 1] do -- 1372
						record[rows[1][c + 1]] = rows[i + 1][c + 1] -- 1373
						c = c + 1 -- 1372
					end -- 1372
				end -- 1372
				records[#records + 1] = record -- 1375
				i = i + 1 -- 1370
			end -- 1370
		end -- 1370
	end -- 1370
	return records -- 1378
end -- 1365
function ____exports.getLLMConfigSummaries() -- 1388
	return __TS__ArrayFlatMap( -- 1389
		____exports.getLLMConfigRecords(), -- 1389
		function(____, record) -- 1389
			local id = record.id -- 1390
			local name = record.name -- 1391
			local model = record.model -- 1392
			if type(id) ~= "number" or type(name) ~= "string" or type(model) ~= "string" then -- 1392
				return {} -- 1393
			end -- 1393
			return {{id = id, name = name, model = model, active = record.active ~= 0}} -- 1394
		end -- 1389
	) -- 1389
end -- 1388
local function parseLLMConfig(config) -- 1398
	if not config then -- 1398
		return {success = false, message = "LLM config not found"} -- 1400
	end -- 1400
	local ____config_41 = config -- 1402
	local id = ____config_41.id -- 1402
	local url = ____config_41.url -- 1402
	local model = ____config_41.model -- 1402
	local api_key = ____config_41.api_key -- 1402
	if type(id) ~= "number" or type(url) ~= "string" or type(model) ~= "string" or type(api_key) ~= "string" then -- 1402
		return {success = false, message = "got invalid LLM config"} -- 1404
	end -- 1404
	return { -- 1406
		success = true, -- 1407
		id = id, -- 1408
		config = { -- 1409
			url = url, -- 1410
			model = model, -- 1411
			apiKey = api_key, -- 1412
			contextWindow = normalizeContextWindow(config.context_window), -- 1413
			temperature = normalizeLLMTemperature(config.temperature), -- 1414
			maxTokens = normalizeLLMMaxTokens(config.max_tokens), -- 1415
			reasoningEffort = normalizeReasoningEffort(config.reasoning_effort), -- 1416
			customOptions = normalizeLLMCustomOptions(config.custom_options) -- 1417
		} -- 1417
	} -- 1417
end -- 1398
function ____exports.getSavedLLMConfigs() -- 1422
	local records = ____exports.getLLMConfigRecords() -- 1423
	__TS__ArraySort( -- 1425
		records, -- 1425
		function(____, a, b) -- 1425
			local activeOrder = __TS__Number(b.active ~= 0) - __TS__Number(a.active ~= 0) -- 1426
			return activeOrder ~= 0 and activeOrder or __TS__Number(a.id) - __TS__Number(b.id) -- 1427
		end -- 1425
	) -- 1425
	return __TS__ArrayFlatMap( -- 1429
		records, -- 1429
		function(____, record) -- 1429
			local result = parseLLMConfig(record) -- 1430
			return result.success and ({result.config}) or ({}) -- 1431
		end -- 1429
	) -- 1429
end -- 1422
function ____exports.getLLMConfig(configId) -- 1435
	local normalizedId = type(configId) == "number" and math.floor(configId) or tonumber(configId) -- 1436
	if normalizedId == nil or normalizedId <= 0 then -- 1436
		return {success = false, message = "LLM config is not selected"} -- 1438
	end -- 1438
	return parseLLMConfig(__TS__ArrayFind( -- 1440
		____exports.getLLMConfigRecords(), -- 1440
		function(____, record) return record.id == normalizedId end -- 1440
	)) -- 1440
end -- 1435
function ____exports.getActiveLLMConfig() -- 1443
	local records = ____exports.getLLMConfigRecords() -- 1444
	local config = __TS__ArrayFind( -- 1445
		records, -- 1445
		function(____, r) return r.active ~= 0 end -- 1445
	) -- 1445
	if not config then -- 1445
		return {success = false, message = "no active LLM config"} -- 1447
	end -- 1447
	return parseLLMConfig(config) -- 1449
end -- 1443
____exports.callLLMStream = function(messages, options, event, llmConfig) -- 1452
	local callEvent -- 1458
	if event.id ~= nil then -- 1458
		local id = event.id -- 1460
		callEvent = { -- 1461
			id = nil, -- 1462
			onData = function(data) -- 1463
				emit("AppWS", "Send", {name = "LLMContent", id = id, data = data}) -- 1464
				return event.stopToken.stopped -- 1465
			end, -- 1463
			onCancel = function(reason) -- 1467
				emit("AppWS", "Send", {name = "LLMCancel", id = id, reason = reason}) -- 1468
			end, -- 1467
			onDone = function() -- 1470
				emit("AppWS", "Send", {name = "LLMDone", id = id}) -- 1471
			end -- 1470
		} -- 1470
	else -- 1470
		callEvent = event -- 1475
	end -- 1475
	local ____callEvent_42 = callEvent -- 1477
	local onData = ____callEvent_42.onData -- 1477
	local onDone = ____callEvent_42.onDone -- 1477
	local ____callEvent_43 = callEvent -- 1478
	local onCancel = ____callEvent_43.onCancel -- 1478
	local config = llmConfig or (function() -- 1479
		local configRes = ____exports.getActiveLLMConfig() -- 1480
		if not configRes.success then -- 1480
			if onCancel then -- 1480
				onCancel(configRes.message) -- 1482
			end -- 1482
			return nil -- 1483
		end -- 1483
		return configRes.config -- 1485
	end)() -- 1479
	if not config then -- 1479
		return {success = false, message = "no active LLM config"} -- 1488
	end -- 1488
	local requestOptions = resolveLLMRequestOptions(options, config, "direct") -- 1490
	local fitted = ____exports.fitMessagesToContext(messages, requestOptions, config) -- 1491
	if fitted.fittedTokens > fitted.budgetTokens then -- 1491
		return {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."} -- 1493
	end -- 1493
	if fitted.trimmed then -- 1493
		____exports.Log( -- 1496
			"Warn", -- 1496
			(((("[Agent.Utils] callLLMStream trimmed input tokens=" .. tostring(fitted.originalTokens)) .. " budget=") .. tostring(fitted.budgetTokens)) .. " fitted=") .. tostring(fitted.fittedTokens) -- 1496
		) -- 1496
	end -- 1496
	local stopLLM = false -- 1498
	local streamStopToken = event.stopToken ~= nil and event.stopToken and event.stopToken or ({stopped = false}) -- 1499
	local parser = createScheduledSSEJSONParser( -- 1502
		{onJSON = function(obj) -- 1502
			local result = onData(obj) -- 1504
			if result then -- 1504
				stopLLM = true -- 1506
				streamStopToken.stopped = true -- 1507
				streamStopToken.reason = "LLM Stopped" -- 1508
			end -- 1508
		end}, -- 1503
		function() return streamStopToken.stopped end -- 1511
	); -- 1511
	(function() -- 1512
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1512
			local ____try = __TS__AsyncAwaiter(function() -- 1512
				local result = __TS__Await(postLLM( -- 1514
					fitted.messages, -- 1514
					config, -- 1514
					requestOptions, -- 1514
					true, -- 1514
					function(data) -- 1514
						if stopLLM then -- 1514
							if onCancel then -- 1514
								onCancel("LLM Stopped") -- 1517
								onCancel = nil -- 1518
							end -- 1518
							return true -- 1520
						end -- 1520
						parser.append(data) -- 1522
						return false -- 1523
					end, -- 1514
					streamStopToken -- 1524
				)) -- 1524
				__TS__Await(parser.finish()) -- 1525
				if onDone then -- 1525
					onDone(result) -- 1527
				end -- 1527
			end) -- 1527
			____try = ____try.catch( -- 1527
				____try, -- 1527
				function(____, e) -- 1527
					return __TS__AsyncAwaiter(function() -- 1527
						parser.cancel() -- 1530
						stopLLM = true -- 1531
						if onCancel then -- 1531
							onCancel(tostring(e)) -- 1533
							onCancel = nil -- 1534
						end -- 1534
					end) -- 1534
				end -- 1534
			) -- 1534
			__TS__Await(____try) -- 1513
		end) -- 1513
	end)() -- 1512
	return {success = true} -- 1538
end -- 1452
local function mergeStreamToolCall(target, delta) -- 1541
	if type(delta.id) == "string" and delta.id ~= "" then -- 1541
		target.id = delta.id -- 1543
	end -- 1543
	if type(delta.type) == "string" and delta.type ~= "" then -- 1543
		target.type = delta.type -- 1546
	end -- 1546
	if delta["function"] then -- 1546
		if target["function"] == nil then -- 1546
			target["function"] = {} -- 1549
		end -- 1549
		if type(delta["function"].name) == "string" and delta["function"].name ~= "" then -- 1549
			target["function"].name = (target["function"].name or "") .. delta["function"].name -- 1551
		end -- 1551
		if type(delta["function"].arguments) == "string" and delta["function"].arguments ~= "" then -- 1551
			target["function"].arguments = (target["function"].arguments or "") .. delta["function"].arguments -- 1554
		end -- 1554
	end -- 1554
end -- 1541
local function isToolCallComplete(tc) -- 1559
	if type(tc.id) ~= "string" or tc.id == "" then -- 1559
		return false -- 1560
	end -- 1560
	if not tc["function"] or type(tc["function"].name) ~= "string" or tc["function"].name == "" then -- 1560
		return false -- 1561
	end -- 1561
	if type(tc["function"].arguments) ~= "string" or tc["function"].arguments == "" then -- 1561
		return false -- 1562
	end -- 1562
	local args = tc["function"].arguments -- 1563
	if __TS__StringCharCodeAt(args, #args - 1) ~= 125 then -- 1563
		return false -- 1564
	end -- 1564
	local decoded = ____exports.safeJsonDecode(args) -- 1565
	return decoded ~= nil -- 1566
end -- 1559
local function mergeStreamChoice(acc, choice, onToolCallReady, emittedToolCallIds) -- 1569
	local delta = choice.delta or ({}) -- 1570
	local fullMessage = choice.message or ({}) -- 1571
	local message = acc.message -- 1572
	local role = type(delta.role) == "string" and delta.role ~= "" and delta.role or (type(fullMessage.role) == "string" and fullMessage.role or nil) -- 1573
	if type(role) == "string" and role ~= "" then -- 1573
		message.role = role -- 1577
	end -- 1577
	local content = type(delta.content) == "string" and delta.content ~= "" and delta.content or (type(fullMessage.content) == "string" and fullMessage.content or nil) -- 1579
	if type(content) == "string" and content ~= "" then -- 1579
		message.content = (message.content or "") .. content -- 1583
	end -- 1583
	local reasoningContent = type(delta.reasoning_content) == "string" and delta.reasoning_content ~= "" and delta.reasoning_content or (type(fullMessage.reasoning_content) == "string" and fullMessage.reasoning_content or nil) -- 1585
	if type(reasoningContent) == "string" and reasoningContent ~= "" then -- 1585
		message.reasoning_content = (message.reasoning_content or "") .. reasoningContent -- 1589
	end -- 1589
	local toolCalls = delta.tool_calls and #delta.tool_calls > 0 and delta.tool_calls or (fullMessage.tool_calls or ({})) -- 1591
	if #toolCalls > 0 then -- 1591
		if message.tool_calls == nil then -- 1591
			message.tool_calls = {} -- 1595
		end -- 1595
		do -- 1595
			local i = 0 -- 1596
			while i < #toolCalls do -- 1596
				local item = toolCalls[i + 1] -- 1597
				local index = type(item.index) == "number" and item.index >= 0 and math.floor(item.index) or i -- 1598
				local ____message_tool_calls_44, ____temp_45 = message.tool_calls, index + 1 -- 1598
				if ____message_tool_calls_44[____temp_45] == nil then -- 1598
					____message_tool_calls_44[____temp_45] = {} -- 1601
				end -- 1601
				mergeStreamToolCall(message.tool_calls[index + 1], item) -- 1602
				if onToolCallReady and emittedToolCallIds then -- 1602
					local tc = message.tool_calls[index + 1] -- 1604
					if isToolCallComplete(tc) and not emittedToolCallIds[tc.id] then -- 1604
						emittedToolCallIds[tc.id] = true -- 1606
						onToolCallReady(tc) -- 1607
					end -- 1607
				end -- 1607
				i = i + 1 -- 1596
			end -- 1596
		end -- 1596
	end -- 1596
	if type(choice.finish_reason) == "string" and choice.finish_reason ~= "" then -- 1596
		acc.finish_reason = choice.finish_reason -- 1613
	end -- 1613
end -- 1569
local function buildStreamResponse(states, model, id, created, object, providerError, usage) -- 1617
	local indexes = __TS__ArraySort( -- 1626
		__TS__ArrayFilter( -- 1626
			__TS__ArrayMap( -- 1626
				__TS__ObjectKeys(states), -- 1626
				function(____, key) return __TS__Number(key) end -- 1627
			), -- 1627
			function(____, index) return __TS__NumberIsFinite(index) end -- 1628
		), -- 1628
		function(____, a, b) return a - b end -- 1629
	) -- 1629
	return { -- 1630
		id = id, -- 1631
		created = created, -- 1632
		object = object, -- 1633
		model = model, -- 1634
		choices = __TS__ArrayMap( -- 1635
			indexes, -- 1635
			function(____, index) -- 1635
				local state = states[index] -- 1636
				return {index = index, message = {role = state.message.role or "assistant", content = state.message.content, reasoning_content = state.message.reasoning_content, tool_calls = state.message.tool_calls}, finish_reason = state.finish_reason} -- 1637
			end -- 1635
		), -- 1635
		usage = usage, -- 1648
		error = providerError -- 1649
	} -- 1649
end -- 1617
function ____exports.callLLMStreamAggregated(messages, options, stopTokenOrConfig, llmConfig, onChunk, onToolCallReady, optionState) -- 1653
	if optionState == nil then -- 1653
		optionState = "raw" -- 1660
	end -- 1660
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1660
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1665
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1666
		local resolvedConfig = config or (function() -- 1669
			local configRes = ____exports.getActiveLLMConfig() -- 1670
			if not configRes.success then -- 1670
				____exports.Log("Error", "[Agent.Utils] callLLMStreamAggregated config error: " .. configRes.message) -- 1672
				return nil -- 1673
			end -- 1673
			return configRes.config -- 1675
		end)() -- 1669
		if not resolvedConfig then -- 1669
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1669
		end -- 1669
		local url = resolvedConfig.url -- 1669
		local model = resolvedConfig.model -- 1669
		local requestOptions = optionState == "resolved" and options or resolveLLMRequestOptions(options, resolvedConfig, "direct") -- 1681
		local fitted = ____exports.fitMessagesToContext(messages, requestOptions, resolvedConfig) -- 1682
		if fitted.fittedTokens > fitted.budgetTokens then -- 1682
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1682
		end -- 1682
		local toolCount = __TS__ArrayIsArray(requestOptions.tools) and #requestOptions.tools or 0 -- 1686
		local toolChoice = type(requestOptions.tool_choice) == "string" and requestOptions.tool_choice or (requestOptions.tool_choice ~= nil and "object" or "unset") -- 1687
		local ____model_51 = model -- 1690
		local ____url_52 = url -- 1690
		local ____temp_53 = #messages -- 1690
		local ____tostring_48 = tostring -- 1690
		local ____requestOptions_max_completion_tokens_46 = requestOptions.max_completion_tokens -- 1690
		if ____requestOptions_max_completion_tokens_46 == nil then -- 1690
			____requestOptions_max_completion_tokens_46 = requestOptions.max_tokens -- 1690
		end -- 1690
		local ____requestOptions_max_completion_tokens_46_47 = ____requestOptions_max_completion_tokens_46 -- 1690
		if ____requestOptions_max_completion_tokens_46_47 == nil then -- 1690
			____requestOptions_max_completion_tokens_46_47 = "unset" -- 1690
		end -- 1690
		local ____tostring_48_result_54 = ____tostring_48(____requestOptions_max_completion_tokens_46_47) -- 1690
		local ____tostring_50 = tostring -- 1690
		local ____requestOptions_temperature_49 = requestOptions.temperature -- 1690
		if ____requestOptions_temperature_49 == nil then -- 1690
			____requestOptions_temperature_49 = "unset" -- 1690
		end -- 1690
		____exports.Log( -- 1690
			"Info", -- 1690
			((((((((((((("[Agent.Utils] callLLMStreamAggregated request model=" .. ____model_51) .. " url=") .. ____url_52) .. " messages=") .. tostring(____temp_53)) .. " tools=") .. tostring(toolCount)) .. " tool_choice=") .. toolChoice) .. " max_output=") .. ____tostring_48_result_54) .. " temperature=") .. ____tostring_50(____requestOptions_temperature_49)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1690
		) -- 1690
		if stopToken and stopToken.stopped then -- 1690
			local reason = stopToken.reason or "request cancelled" -- 1692
			____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled before request: " .. reason) -- 1693
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1693
		end -- 1693
		local ____hasReturned, ____returnValue -- 1693
		local ____try = __TS__AsyncAwaiter(function() -- 1693
			local states = {} -- 1697
			local emittedToolCallIds = {} -- 1698
			local responseId = nil -- 1699
			local responseCreated = nil -- 1700
			local responseObject = nil -- 1701
			local providerError -- 1702
			local responseUsage -- 1703
			local httpChunkCount = 0 -- 1704
			local rawStreamBytes = 0 -- 1705
			local rawStreamPreview = "" -- 1706
			local sseJSONChunkCount = 0 -- 1707
			local choiceJSONChunkCount = 0 -- 1708
			local emptyChoicesChunkCount = 0 -- 1709
			local missingChoicesChunkCount = 0 -- 1710
			local parseErrorCount = 0 -- 1711
			local doneChunkSeen = false -- 1712
			local lastJSONPreview = "" -- 1713
			local parser = createScheduledSSEJSONParser( -- 1714
				{ -- 1714
					onJSON = function(obj, raw) -- 1715
						sseJSONChunkCount = sseJSONChunkCount + 1 -- 1716
						lastJSONPreview = previewText(raw, 500) -- 1717
						if not obj or type(obj) ~= "table" then -- 1717
							return -- 1719
						end -- 1719
						local chunk = obj -- 1721
						if chunk.error then -- 1721
							providerError = chunk.error -- 1723
							____exports.Log( -- 1724
								"Warn", -- 1724
								"[Agent.Utils] callLLMStreamAggregated provider error chunk: " .. previewText(raw, 300) -- 1724
							) -- 1724
							return -- 1725
						end -- 1725
						responseId = type(chunk.id) == "string" and chunk.id or responseId -- 1727
						responseCreated = type(chunk.created) == "number" and chunk.created or responseCreated -- 1728
						responseObject = type(chunk.object) == "string" and chunk.object or responseObject -- 1729
						if chunk.usage and type(chunk.usage) == "table" then -- 1729
							responseUsage = chunk.usage -- 1731
						end -- 1731
						local choices = __TS__ArrayIsArray(chunk.choices) and chunk.choices or ({}) -- 1733
						if not __TS__ArrayIsArray(chunk.choices) then -- 1733
							missingChoicesChunkCount = missingChoicesChunkCount + 1 -- 1735
							if missingChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1735
								____exports.Log( -- 1737
									"Warn", -- 1737
									"[Agent.Utils] callLLMStreamAggregated chunk missing choices raw=" .. previewText(raw, 300) -- 1737
								) -- 1737
							end -- 1737
						elseif #choices == 0 then -- 1737
							emptyChoicesChunkCount = emptyChoicesChunkCount + 1 -- 1740
							if emptyChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1740
								____exports.Log( -- 1742
									"Warn", -- 1742
									"[Agent.Utils] callLLMStreamAggregated chunk empty choices raw=" .. previewText(raw, 300) -- 1742
								) -- 1742
							end -- 1742
						else -- 1742
							choiceJSONChunkCount = choiceJSONChunkCount + 1 -- 1745
						end -- 1745
						do -- 1745
							local i = 0 -- 1747
							while i < #choices do -- 1747
								local choice = choices[i + 1] -- 1748
								local index = type(choice.index) == "number" and choice.index or i -- 1749
								if states[index] == nil then -- 1749
									states[index] = {index = index, message = {role = "assistant"}} -- 1750
								end -- 1750
								mergeStreamChoice(states[index], choice, onToolCallReady, emittedToolCallIds) -- 1754
								i = i + 1 -- 1747
							end -- 1747
						end -- 1747
						if onChunk ~= nil then -- 1747
							onChunk( -- 1756
								buildStreamResponse( -- 1757
									states, -- 1757
									model, -- 1757
									responseId, -- 1757
									responseCreated, -- 1757
									responseObject, -- 1757
									providerError, -- 1757
									responseUsage -- 1757
								), -- 1757
								{ -- 1758
									id = chunk.id or "", -- 1759
									created = chunk.created or 0, -- 1760
									object = chunk.object or "", -- 1761
									model = chunk.model or model, -- 1762
									choices = choices -- 1763
								} -- 1763
							) -- 1763
						end -- 1763
					end, -- 1715
					onDone = function() -- 1767
						doneChunkSeen = true -- 1768
					end, -- 1767
					onError = function(err, context) -- 1770
						parseErrorCount = parseErrorCount + 1 -- 1771
						____exports.Log( -- 1772
							"Warn", -- 1772
							(("[Agent.Utils] callLLMStreamAggregated parse error: " .. tostring(err)) .. " raw=") .. previewText(context and context.raw or "", 300) -- 1772
						) -- 1772
					end -- 1770
				}, -- 1770
				function() return (stopToken and stopToken.stopped) == true end -- 1774
			) -- 1774
			local ____try = __TS__AsyncAwaiter(function() -- 1774
				__TS__Await(postLLM( -- 1776
					fitted.messages, -- 1776
					resolvedConfig, -- 1776
					requestOptions, -- 1776
					true, -- 1776
					function(data) -- 1776
						if stopToken and stopToken.stopped then -- 1776
							return true -- 1777
						end -- 1777
						httpChunkCount = httpChunkCount + 1 -- 1778
						rawStreamBytes = rawStreamBytes + #data -- 1779
						if #rawStreamPreview < LLM_STREAM_RAW_DEBUG_MAX then -- 1779
							rawStreamPreview = rawStreamPreview .. __TS__StringSlice(data, 0, LLM_STREAM_RAW_DEBUG_MAX - #rawStreamPreview) -- 1781
						end -- 1781
						parser.append(data) -- 1783
						return false -- 1784
					end, -- 1776
					stopToken -- 1785
				)) -- 1785
				__TS__Await(parser.finish()) -- 1786
			end) -- 1786
			____try = ____try.catch( -- 1786
				____try, -- 1786
				function(____, e) -- 1786
					return __TS__AsyncAwaiter(function() -- 1786
						parser.cancel() -- 1788
						error(e, 0) -- 1789
					end) -- 1789
				end -- 1789
			) -- 1789
			__TS__Await(____try) -- 1775
			if sseJSONChunkCount == 0 and __TS__StringTrim(rawStreamPreview) ~= "" then -- 1775
				local rawResponse = ____exports.safeJsonDecode(normalizeLLMJSONResponse(rawStreamPreview)) -- 1792
				if rawResponse and type(rawResponse) == "table" then -- 1792
					local rawResponseObj = rawResponse -- 1794
					if rawResponseObj.error then -- 1794
						providerError = rawResponseObj.error -- 1796
						lastJSONPreview = previewText( -- 1797
							normalizeLLMJSONResponse(rawStreamPreview), -- 1797
							500 -- 1797
						) -- 1797
						____exports.Log( -- 1798
							"Warn", -- 1798
							"[Agent.Utils] callLLMStreamAggregated non-SSE provider error raw=" .. previewText(rawStreamPreview, 500) -- 1798
						) -- 1798
					end -- 1798
					if rawResponseObj.usage and type(rawResponseObj.usage) == "table" then -- 1798
						responseUsage = rawResponseObj.usage -- 1801
					end -- 1801
				end -- 1801
			end -- 1801
			local response = buildStreamResponse( -- 1805
				states, -- 1805
				model, -- 1805
				responseId, -- 1805
				responseCreated, -- 1805
				responseObject, -- 1805
				providerError, -- 1805
				responseUsage -- 1805
			) -- 1805
			local tokenUsage = ____exports.extractLLMTokenUsage(response) -- 1806
			local choiceCount = response.choices and #response.choices or 0 -- 1807
			local streamStats = (((((((((((((("http_chunks=" .. tostring(httpChunkCount)) .. " raw_bytes=") .. tostring(rawStreamBytes)) .. " sse_json_chunks=") .. tostring(sseJSONChunkCount)) .. " choice_chunks=") .. tostring(choiceJSONChunkCount)) .. " empty_choice_chunks=") .. tostring(emptyChoicesChunkCount)) .. " missing_choice_chunks=") .. tostring(missingChoicesChunkCount)) .. " parse_errors=") .. tostring(parseErrorCount)) .. " done=") .. (doneChunkSeen and "true" or "false") -- 1808
			____exports.Log( -- 1809
				"Info", -- 1809
				(("[Agent.Utils] callLLMStreamAggregated decoded response choices=" .. tostring(choiceCount)) .. " ") .. streamStats -- 1809
			) -- 1809
			if not doneChunkSeen then -- 1809
				local rawPreview = previewText( -- 1811
					____exports.sanitizeUTF8(rawStreamPreview), -- 1811
					1200 -- 1811
				) -- 1811
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1812
				local message = ((("stream incomplete: missing [DONE]; " .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1813
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated incomplete stream " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1814
				____hasReturned = true -- 1815
				____returnValue = { -- 1815
					success = false, -- 1816
					message = message, -- 1817
					raw = rawStreamPreview, -- 1818
					response = response, -- 1819
					tokenUsage = tokenUsage -- 1820
				} -- 1820
				return -- 1815
			end -- 1815
			if not response.choices or #response.choices == 0 then -- 1815
				local providerMessage = providerError and providerError.message or "" -- 1824
				local providerType = providerError and providerError.type or "" -- 1825
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1826
				local details = table.concat( -- 1829
					__TS__ArrayFilter( -- 1829
						{providerType, providerCode}, -- 1829
						function(____, part) return part ~= "" end -- 1829
					), -- 1829
					"/" -- 1829
				) -- 1829
				local rawPreview = previewText( -- 1830
					____exports.sanitizeUTF8(rawStreamPreview), -- 1830
					1200 -- 1830
				) -- 1830
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1831
				local message = providerMessage ~= "" and (((((("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "")) .. "; ") .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON or ((("LLM returned no choices; " .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1832
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated empty choices " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1835
				____hasReturned = true -- 1836
				____returnValue = {success = false, message = message, raw = rawStreamPreview, tokenUsage = tokenUsage} -- 1836
				return -- 1836
			end -- 1836
			____hasReturned = true -- 1843
			____returnValue = {success = true, response = response, tokenUsage = tokenUsage} -- 1843
			return -- 1843
		end) -- 1843
		____try = ____try.catch( -- 1843
			____try, -- 1843
			function(____, e) -- 1843
				return __TS__AsyncAwaiter(function() -- 1843
					if stopToken and stopToken.stopped then -- 1843
						local reason = stopToken.reason or "request cancelled" -- 1850
						____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled during request: " .. reason) -- 1851
						____hasReturned = true -- 1852
						____returnValue = {success = false, message = reason} -- 1852
						return -- 1852
					end -- 1852
					____exports.Log( -- 1854
						"Error", -- 1854
						"[Agent.Utils] callLLMStreamAggregated exception: " .. tostring(e) -- 1854
					) -- 1854
					____hasReturned = true -- 1855
					____returnValue = { -- 1855
						success = false, -- 1855
						message = tostring(e) -- 1855
					} -- 1855
					return -- 1855
				end) -- 1855
			end -- 1855
		) -- 1855
		__TS__Await(____try) -- 1696
		if ____hasReturned then -- 1696
			return ____awaiter_resolve(nil, ____returnValue) -- 1696
		end -- 1696
	end) -- 1696
end -- 1653
function ____exports.callLLM(messages, options, stopTokenOrConfig, llmConfig, optionState) -- 1859
	if optionState == nil then -- 1859
		optionState = "raw" -- 1864
	end -- 1864
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1864
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1866
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1867
		local resolvedConfig = config or (function() -- 1870
			local configRes = ____exports.getActiveLLMConfig() -- 1871
			if not configRes.success then -- 1871
				____exports.Log("Error", "[Agent.Utils] callLLMOnce config error: " .. configRes.message) -- 1873
				return nil -- 1874
			end -- 1874
			return configRes.config -- 1876
		end)() -- 1870
		if not resolvedConfig then -- 1870
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1870
		end -- 1870
		local url = resolvedConfig.url -- 1870
		local model = resolvedConfig.model -- 1870
		local requestOptions = optionState == "resolved" and options or resolveLLMRequestOptions(options, resolvedConfig, "direct") -- 1882
		local fitted = ____exports.fitMessagesToContext(messages, requestOptions, resolvedConfig) -- 1883
		if fitted.fittedTokens > fitted.budgetTokens then -- 1883
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1883
		end -- 1883
		____exports.Log( -- 1887
			"Info", -- 1887
			((((("[Agent.Utils] callLLMOnce request model=" .. model) .. " url=") .. url) .. " messages=") .. tostring(#messages)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1887
		) -- 1887
		if stopToken and stopToken.stopped then -- 1887
			local reason = stopToken.reason or "request cancelled" -- 1889
			____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled before request: " .. reason) -- 1890
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1890
		end -- 1890
		local ____hasReturned, ____returnValue -- 1890
		local ____try = __TS__AsyncAwaiter(function() -- 1890
			local raw = ____exports.sanitizeUTF8(__TS__Await(postLLM( -- 1894
				fitted.messages, -- 1894
				resolvedConfig, -- 1894
				requestOptions, -- 1894
				false, -- 1894
				nil, -- 1894
				stopToken -- 1894
			))) -- 1894
			local normalizedRaw = normalizeLLMJSONResponse(raw) -- 1895
			____exports.Log( -- 1896
				"Info", -- 1896
				("[Agent.Utils] callLLMOnce raw response length=" .. tostring(#raw)) .. (#normalizedRaw ~= #raw and " normalized=" .. tostring(#normalizedRaw) or "") -- 1896
			) -- 1896
			local response, err = ____exports.safeJsonDecode(normalizedRaw) -- 1897
			if err ~= nil or response == nil or type(response) ~= "table" then -- 1897
				local rawPreview = previewText(raw) -- 1899
				____exports.Log( -- 1900
					"Error", -- 1900
					(("[Agent.Utils] callLLMOnce invalid JSON: " .. tostring(err)) .. " raw_preview=") .. rawPreview -- 1900
				) -- 1900
				____hasReturned = true -- 1901
				____returnValue = { -- 1901
					success = false, -- 1902
					message = (("invalid LLM response JSON: " .. tostring(err)) .. "; raw=") .. rawPreview, -- 1903
					raw = raw -- 1904
				} -- 1904
				return -- 1901
			end -- 1901
			local responseObj = response -- 1907
			local choiceCount = responseObj.choices and #responseObj.choices or 0 -- 1908
			____exports.Log( -- 1909
				"Info", -- 1909
				"[Agent.Utils] callLLMOnce decoded response choices=" .. tostring(choiceCount) -- 1909
			) -- 1909
			if not responseObj.choices or #responseObj.choices == 0 then -- 1909
				local providerError = responseObj.error -- 1911
				local providerMessage = providerError and type(providerError.message) == "string" and providerError.message or "" -- 1912
				local providerType = providerError and type(providerError.type) == "string" and providerError.type or "" -- 1915
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1918
				local details = table.concat( -- 1921
					__TS__ArrayFilter( -- 1921
						{providerType, providerCode}, -- 1921
						function(____, part) return part ~= "" end -- 1921
					), -- 1921
					"/" -- 1921
				) -- 1921
				local rawPreview = previewText(raw, 400) -- 1922
				local message = providerMessage ~= "" and ("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "") or "LLM returned no choices; raw=" .. rawPreview -- 1923
				____exports.Log("Error", "[Agent.Utils] callLLMOnce empty choices raw_preview=" .. rawPreview) -- 1926
				____hasReturned = true -- 1927
				____returnValue = {success = false, message = message, raw = raw} -- 1927
				return -- 1927
			end -- 1927
			____hasReturned = true -- 1933
			____returnValue = {success = true, response = responseObj} -- 1933
			return -- 1933
		end) -- 1933
		____try = ____try.catch( -- 1933
			____try, -- 1933
			function(____, e) -- 1933
				return __TS__AsyncAwaiter(function() -- 1933
					if stopToken and stopToken.stopped then -- 1933
						local reason = stopToken.reason or "request cancelled" -- 1939
						____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled during request: " .. reason) -- 1940
						____hasReturned = true -- 1941
						____returnValue = {success = false, message = reason} -- 1941
						return -- 1941
					end -- 1941
					____exports.Log( -- 1943
						"Error", -- 1943
						"[Agent.Utils] callLLMOnce exception: " .. tostring(e) -- 1943
					) -- 1943
					____hasReturned = true -- 1944
					____returnValue = { -- 1944
						success = false, -- 1944
						message = tostring(e) -- 1944
					} -- 1944
					return -- 1944
				end) -- 1944
			end -- 1944
		) -- 1944
		__TS__Await(____try) -- 1893
		if ____hasReturned then -- 1893
			return ____awaiter_resolve(nil, ____returnValue) -- 1893
		end -- 1893
	end) -- 1893
end -- 1859
return ____exports -- 1859