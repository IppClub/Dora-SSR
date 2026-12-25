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
local Error = ____lualib.Error -- 1
local RangeError = ____lualib.RangeError -- 1
local ReferenceError = ____lualib.ReferenceError -- 1
local SyntaxError = ____lualib.SyntaxError -- 1
local TypeError = ____lualib.TypeError -- 1
local URIError = ____lualib.URIError -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap -- 1
local __TS__Number = ____lualib.__TS__Number -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt -- 1
local __TS__NumberIsFinite = ____lualib.__TS__NumberIsFinite -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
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
local isOpenCodeGoEndpoint = ____ProviderProfiles.isOpenCodeGoEndpoint -- 5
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
function normalizeReasoningEffort(value) -- 1356
	if type(value) ~= "string" then -- 1356
		return nil -- 1357
	end -- 1357
	local normalized = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1358
	return normalized ~= "" and normalized or nil -- 1359
end -- 1359
do -- 1359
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
	if not studioGateway and isOpenCodeGoEndpoint(url) and config.requestSessionId == nil then -- 920
		local ____opt_12 = DB:query("SELECT lower(hex(randomblob(16)))") -- 920
		local ____opt_10 = ____opt_12 and ____opt_12[1] -- 920
		local id = ____opt_10 and ____opt_10[1] -- 923
		if type(id) ~= "string" then -- 923
			return __TS__Promise.reject(__TS__New(Error, "Could not allocate an OpenCode Go conversation ID")) -- 924
		end -- 924
		config.requestSessionId = id -- 925
	end -- 925
	local requestSessionId = config.requestSessionId -- 927
	local requestTimeout = stream and LLM_STREAM_TIMEOUT or LLM_TIMEOUT -- 928
	local data = __TS__ObjectAssign({model = model}, options, {messages = messages, stream = stream}) -- 929
	local studioRequestId = studioGateway and ____exports.createStudioModelRequestId() or nil -- 935
	if stopToken == nil then -- 935
		stopToken = {stopped = false} -- 936
	end -- 936
	return __TS__New( -- 937
		__TS__Promise, -- 937
		function(____, resolve, reject) -- 937
			local requestId = 0 -- 938
			local settled = false -- 939
			local function finishResolve(text) -- 940
				if settled then -- 940
					return -- 941
				end -- 941
				settled = true -- 942
				resolve(nil, text) -- 943
			end -- 940
			local function finishReject(err) -- 945
				if settled then -- 945
					return -- 946
				end -- 946
				settled = true -- 947
				reject(nil, err) -- 948
			end -- 945
			Director.systemScheduler:schedule(function() -- 950
				if not settled then -- 950
					if stopToken.stopped then -- 950
						if requestId ~= 0 then -- 950
							HttpClient:cancel(requestId) -- 954
							requestId = 0 -- 955
						end -- 955
						finishReject("request cancelled") -- 957
						return true -- 958
					end -- 958
					return false -- 960
				end -- 960
				return true -- 962
			end) -- 950
			Director.systemScheduler:schedule(once(function() -- 964
				emit( -- 965
					"LLM_IN", -- 965
					table.concat( -- 965
						__TS__ArrayMap( -- 965
							messages, -- 965
							function(____, m, i) return (tostring(i) .. ": ") .. tostring(m.content) end -- 965
						), -- 965
						"\n" -- 965
					) -- 965
				) -- 965
				local jsonStr, err = ____exports.safeStableJsonEncode(data) -- 966
				if jsonStr ~= nil then -- 966
					local ____array_14 = __TS__SparseArrayNew( -- 966
						"Authorization: Bearer " .. apiKey, -- 969
						"Content-Type: application/json", -- 970
						receiver and "Accept: text/event-stream" or "Accept: application/json", -- 971
						table.unpack(studioRequestId and ({"X-Studio-Model-Request-Id: " .. studioRequestId}) or ({})) -- 972
					) -- 972
					__TS__SparseArrayPush( -- 972
						____array_14, -- 972
						table.unpack(not studioGateway and requestSessionId ~= nil and getProviderRequestHeaders(url, requestSessionId) or ({})) -- 973
					) -- 973
					local headers = {__TS__SparseArraySpread(____array_14)} -- 968
					requestId = receiver and HttpClient:post( -- 975
						url, -- 976
						headers, -- 976
						jsonStr, -- 976
						requestTimeout, -- 976
						function(data) -- 976
							if stopToken.stopped then -- 976
								return true -- 977
							end -- 977
							return receiver(data) -- 978
						end, -- 976
						function(data) -- 979
							requestId = 0 -- 980
							if data ~= nil then -- 980
								finishResolve(data) -- 982
							else -- 982
								finishReject("failed to get http response") -- 984
							end -- 984
						end -- 979
					) or HttpClient:post( -- 979
						url, -- 987
						headers, -- 987
						jsonStr, -- 987
						requestTimeout, -- 987
						function(data) -- 987
							requestId = 0 -- 988
							if stopToken.stopped then -- 988
								finishReject("request cancelled") -- 990
								return -- 991
							end -- 991
							if data ~= nil then -- 991
								finishResolve(data) -- 994
							else -- 994
								finishReject("failed to get http response") -- 996
							end -- 996
						end -- 987
					) -- 987
					if requestId == 0 then -- 987
						finishReject("failed to schedule http request") -- 1000
					elseif stopToken.stopped then -- 1000
						HttpClient:cancel(requestId) -- 1002
						requestId = 0 -- 1003
						finishReject("request cancelled") -- 1004
					end -- 1004
				else -- 1004
					finishReject(err) -- 1007
				end -- 1007
			end)) -- 964
		end -- 937
	) -- 937
end -- 912
function ____exports.createSSEJSONParser(opts) -- 1017
	local buffer = "" -- 1022
	local eventDataLines = {} -- 1023
	local function flushEventIfAny() -- 1025
		if #eventDataLines == 0 then -- 1025
			return -- 1026
		end -- 1026
		local dataPayload = table.concat(eventDataLines, "\n") -- 1028
		eventDataLines = {} -- 1029
		if dataPayload == "[DONE]" then -- 1029
			local ____opt_15 = opts.onDone -- 1029
			if ____opt_15 ~= nil then -- 1029
				____opt_15(dataPayload) -- 1032
			end -- 1032
			return -- 1033
		end -- 1033
		local obj, err = ____exports.safeJsonDecode(dataPayload) -- 1036
		if err == nil then -- 1036
			opts.onJSON(obj, dataPayload) -- 1038
		else -- 1038
			local ____opt_17 = opts.onError -- 1038
			if ____opt_17 ~= nil then -- 1038
				____opt_17(err, {raw = dataPayload}) -- 1040
			end -- 1040
		end -- 1040
	end -- 1025
	local function append(chunk) -- 1044
		buffer = buffer .. chunk -- 1045
	end -- 1044
	local function drain(maxLines) -- 1048
		local processedLines = 0 -- 1049
		while maxLines == nil or processedLines < maxLines do -- 1049
			do -- 1049
				local nl = (string.find(buffer, "\n", nil, true) or 0) - 1 -- 1051
				if nl < 0 then -- 1051
					break -- 1052
				end -- 1052
				processedLines = processedLines + 1 -- 1053
				local line = __TS__StringSlice(buffer, 0, nl) -- 1055
				buffer = __TS__StringSlice(buffer, nl + 1) -- 1056
				if __TS__StringEndsWith(line, "\r") then -- 1056
					line = string.sub(line, 1, -2) -- 1058
				end -- 1058
				if line == "" then -- 1058
					flushEventIfAny() -- 1061
					goto __continue262 -- 1062
				end -- 1062
				if __TS__StringStartsWith(line, ":") then -- 1062
					goto __continue262 -- 1066
				end -- 1066
				if __TS__StringStartsWith(line, "data:") then -- 1066
					local v = string.sub(line, 6) -- 1069
					if __TS__StringStartsWith(v, " ") then -- 1069
						v = string.sub(v, 2) -- 1070
					end -- 1070
					eventDataLines[#eventDataLines + 1] = v -- 1071
					goto __continue262 -- 1072
				end -- 1072
			end -- 1072
			::__continue262:: -- 1072
		end -- 1072
		return (string.find(buffer, "\n", nil, true) or 0) - 1 >= 0 -- 1075
	end -- 1048
	local function feed(chunk) -- 1078
		append(chunk) -- 1079
		drain() -- 1080
	end -- 1078
	local function ____end() -- 1083
		if #buffer > 0 then -- 1083
			local line = buffer -- 1085
			buffer = "" -- 1086
			if __TS__StringEndsWith(line, "\r") then -- 1086
				line = string.sub(line, 1, -2) -- 1087
			end -- 1087
			if __TS__StringStartsWith(line, "data:") then -- 1087
				local v = string.sub(line, 6) -- 1090
				if __TS__StringStartsWith(v, " ") then -- 1090
					v = string.sub(v, 2) -- 1091
				end -- 1091
				eventDataLines[#eventDataLines + 1] = v -- 1092
			end -- 1092
		end -- 1092
		flushEventIfAny() -- 1095
	end -- 1083
	local function discard() -- 1098
		buffer = "" -- 1099
		eventDataLines = {} -- 1100
	end -- 1098
	return { -- 1103
		append = append, -- 1103
		drain = drain, -- 1103
		feed = feed, -- 1103
		["end"] = ____end, -- 1103
		discard = discard -- 1103
	} -- 1103
end -- 1017
local SSE_PARSE_LINES_PER_FRAME = 256 -- 1106
local function createScheduledSSEJSONParser(opts, isCancelled) -- 1108
	local parser = ____exports.createSSEJSONParser(opts) -- 1112
	local inputFinished = false -- 1113
	local settled = false -- 1114
	local resolveFinished -- 1115
	local finished = __TS__New( -- 1116
		__TS__Promise, -- 1116
		function(____, resolve) -- 1116
			resolveFinished = resolve -- 1117
		end -- 1116
	) -- 1116
	local function settle() -- 1119
		if settled then -- 1119
			return -- 1120
		end -- 1120
		settled = true -- 1121
		if resolveFinished ~= nil then -- 1121
			resolveFinished() -- 1122
		end -- 1122
	end -- 1119
	Director.systemScheduler:schedule(function() -- 1124
		if settled then -- 1124
			return true -- 1125
		end -- 1125
		if isCancelled and isCancelled() then -- 1125
			parser.discard() -- 1127
			settle() -- 1128
			return true -- 1129
		end -- 1129
		local hasMoreCompleteLines = parser.drain(SSE_PARSE_LINES_PER_FRAME) -- 1131
		if inputFinished and not hasMoreCompleteLines then -- 1131
			parser["end"]() -- 1133
			settle() -- 1134
			return true -- 1135
		end -- 1135
		return false -- 1137
	end) -- 1124
	return { -- 1139
		append = parser.append, -- 1140
		finish = function() -- 1141
			return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1141
				inputFinished = true -- 1142
				__TS__Await(finished) -- 1143
			end) -- 1143
		end, -- 1141
		cancel = function() -- 1145
			parser.discard() -- 1146
			settle() -- 1147
		end -- 1145
	} -- 1145
end -- 1108
function ____exports.extractLLMTokenUsage(response) -- 1243
	local usage = response and response.usage -- 1244
	if not usage or type(usage) ~= "table" then -- 1244
		return nil -- 1245
	end -- 1245
	local inputTokens = type(usage.prompt_tokens) == "number" and usage.prompt_tokens or usage.input_tokens -- 1246
	local outputTokens = type(usage.completion_tokens) == "number" and usage.completion_tokens or usage.output_tokens -- 1249
	if type(inputTokens) ~= "number" or type(outputTokens) ~= "number" then -- 1249
		return nil -- 1252
	end -- 1252
	local ____temp_30 -- 1253
	if type(usage.prompt_cache_hit_tokens) == "number" then -- 1253
		____temp_30 = usage.prompt_cache_hit_tokens -- 1254
	else -- 1254
		local ____temp_29 -- 1255
		local ____opt_25 = usage.prompt_tokens_details -- 1255
		if type(____opt_25 and ____opt_25.cached_tokens) == "number" then -- 1255
			____temp_29 = usage.prompt_tokens_details.cached_tokens -- 1256
		else -- 1256
			local ____opt_27 = usage.input_tokens_details -- 1256
			____temp_29 = type(____opt_27 and ____opt_27.cached_tokens) == "number" and usage.input_tokens_details.cached_tokens or usage.cache_read_input_tokens -- 1257
		end -- 1257
		____temp_30 = ____temp_29 -- 1255
	end -- 1255
	local cachedInputTokens = ____temp_30 -- 1253
	local ____inputTokens_33 = inputTokens -- 1261
	local ____outputTokens_34 = outputTokens -- 1262
	local ____temp_35 = type(usage.total_tokens) == "number" and usage.total_tokens or nil -- 1263
	local ____temp_36 = type(cachedInputTokens) == "number" and cachedInputTokens or nil -- 1264
	local ____temp_37 = type(usage.prompt_cache_miss_tokens) == "number" and usage.prompt_cache_miss_tokens or nil -- 1265
	local ____opt_31 = usage.completion_tokens_details -- 1265
	return { -- 1260
		inputTokens = ____inputTokens_33, -- 1261
		outputTokens = ____outputTokens_34, -- 1262
		totalTokens = ____temp_35, -- 1263
		cachedInputTokens = ____temp_36, -- 1264
		cacheMissInputTokens = ____temp_37, -- 1265
		reasoningOutputTokens = type(____opt_31 and ____opt_31.reasoning_tokens) == "number" and usage.completion_tokens_details.reasoning_tokens or nil -- 1268
	} -- 1268
end -- 1243
function ____exports.validateAgentLLMConfig(config) -- 1314
	local ____opt_38 = config.customOptions -- 1314
	local visionModel = ____opt_38 and ____opt_38.visionModel -- 1315
	if visionModel ~= nil and visionModel ~= json.null and type(visionModel) ~= "string" then -- 1315
		return {success = false, message = "视觉模型名称 visionModel 必须是字符串；留空使用默认行为。"} -- 1317
	end -- 1317
	local ____opt_40 = config.customOptions -- 1317
	local auxiliaryOptions = ____opt_40 and ____opt_40.auxiliaryOptions -- 1319
	if auxiliaryOptions == nil then -- 1319
		return {success = true} -- 1320
	end -- 1320
	local emptyOptions = type(auxiliaryOptions) == "table" and auxiliaryOptions ~= nil and auxiliaryOptions ~= json.null and #__TS__ObjectKeys(auxiliaryOptions) == 0 -- 1321
	if isPlainRecord(auxiliaryOptions) or emptyOptions then -- 1321
		return {success = true} -- 1327
	end -- 1327
	return {success = false, message = "LLM 配置的 auxiliaryOptions 如有填写必须是对象（可以为空），请检查 LLM 配置"} -- 1329
end -- 1314
local function normalizeContextWindow(value) -- 1335
	if type(value) == "number" and value > 0 then -- 1335
		return math.floor(value) -- 1337
	end -- 1337
	return 64000 -- 1339
end -- 1335
local function normalizeLLMTemperature(value) -- 1342
	if type(value) == "number" then -- 1342
		return math.max( -- 1344
			0, -- 1344
			math.min(2, value) -- 1344
		) -- 1344
	end -- 1344
	return 0.1 -- 1346
end -- 1342
local function normalizeLLMMaxTokens(value) -- 1349
	if type(value) == "number" then -- 1349
		return math.max( -- 1351
			1, -- 1351
			math.floor(value) -- 1351
		) -- 1351
	end -- 1351
	return AgentConfig.AGENT_DEFAULTS.llmMaxTokens -- 1353
end -- 1349
local function normalizeLLMCustomOptions(value) -- 1362
	if type(value) ~= "string" then -- 1362
		return nil -- 1363
	end -- 1363
	local text = __TS__StringTrim(____exports.sanitizeUTF8(value)) -- 1364
	if text == "" then -- 1364
		return nil -- 1365
	end -- 1365
	local decoded = ____exports.safeJsonDecode(text) -- 1366
	return isPlainRecord(decoded) and decoded or nil -- 1367
end -- 1362
function ____exports.getLLMConfigRecords() -- 1370
	upgradeLLMConfig() -- 1371
	local rows = DB:query("select * from LLMConfig", true) -- 1372
	local records = {} -- 1373
	if rows and #rows > 1 then -- 1373
		do -- 1373
			local i = 1 -- 1375
			while i < #rows do -- 1375
				local record = {} -- 1376
				do -- 1376
					local c = 0 -- 1377
					while c < #rows[i + 1] do -- 1377
						record[rows[1][c + 1]] = rows[i + 1][c + 1] -- 1378
						c = c + 1 -- 1377
					end -- 1377
				end -- 1377
				records[#records + 1] = record -- 1380
				i = i + 1 -- 1375
			end -- 1375
		end -- 1375
	end -- 1375
	return records -- 1383
end -- 1370
function ____exports.getLLMConfigSummaries() -- 1393
	return __TS__ArrayFlatMap( -- 1394
		____exports.getLLMConfigRecords(), -- 1394
		function(____, record) -- 1394
			local id = record.id -- 1395
			local name = record.name -- 1396
			local model = record.model -- 1397
			if type(id) ~= "number" or type(name) ~= "string" or type(model) ~= "string" then -- 1397
				return {} -- 1398
			end -- 1398
			return {{id = id, name = name, model = model, active = record.active ~= 0}} -- 1399
		end -- 1394
	) -- 1394
end -- 1393
local function parseLLMConfig(config) -- 1403
	if not config then -- 1403
		return {success = false, message = "LLM config not found"} -- 1405
	end -- 1405
	local ____config_42 = config -- 1407
	local id = ____config_42.id -- 1407
	local url = ____config_42.url -- 1407
	local model = ____config_42.model -- 1407
	local api_key = ____config_42.api_key -- 1407
	if type(id) ~= "number" or type(url) ~= "string" or type(model) ~= "string" or type(api_key) ~= "string" then -- 1407
		return {success = false, message = "got invalid LLM config"} -- 1409
	end -- 1409
	return { -- 1411
		success = true, -- 1412
		id = id, -- 1413
		config = { -- 1414
			url = url, -- 1415
			model = model, -- 1416
			apiKey = api_key, -- 1417
			contextWindow = normalizeContextWindow(config.context_window), -- 1418
			temperature = normalizeLLMTemperature(config.temperature), -- 1419
			maxTokens = normalizeLLMMaxTokens(config.max_tokens), -- 1420
			reasoningEffort = normalizeReasoningEffort(config.reasoning_effort), -- 1421
			customOptions = normalizeLLMCustomOptions(config.custom_options) -- 1422
		} -- 1422
	} -- 1422
end -- 1403
function ____exports.getSavedLLMConfigs() -- 1427
	local records = ____exports.getLLMConfigRecords() -- 1428
	__TS__ArraySort( -- 1430
		records, -- 1430
		function(____, a, b) -- 1430
			local activeOrder = __TS__Number(b.active ~= 0) - __TS__Number(a.active ~= 0) -- 1431
			return activeOrder ~= 0 and activeOrder or __TS__Number(a.id) - __TS__Number(b.id) -- 1432
		end -- 1430
	) -- 1430
	return __TS__ArrayFlatMap( -- 1434
		records, -- 1434
		function(____, record) -- 1434
			local result = parseLLMConfig(record) -- 1435
			return result.success and ({result.config}) or ({}) -- 1436
		end -- 1434
	) -- 1434
end -- 1427
function ____exports.getLLMConfig(configId) -- 1440
	local normalizedId = type(configId) == "number" and math.floor(configId) or tonumber(configId) -- 1441
	if normalizedId == nil or normalizedId <= 0 then -- 1441
		return {success = false, message = "LLM config is not selected"} -- 1443
	end -- 1443
	return parseLLMConfig(__TS__ArrayFind( -- 1445
		____exports.getLLMConfigRecords(), -- 1445
		function(____, record) return record.id == normalizedId end -- 1445
	)) -- 1445
end -- 1440
function ____exports.getActiveLLMConfig() -- 1448
	local records = ____exports.getLLMConfigRecords() -- 1449
	local config = __TS__ArrayFind( -- 1450
		records, -- 1450
		function(____, r) return r.active ~= 0 end -- 1450
	) -- 1450
	if not config then -- 1450
		return {success = false, message = "no active LLM config"} -- 1452
	end -- 1452
	return parseLLMConfig(config) -- 1454
end -- 1448
____exports.callLLMStream = function(messages, options, event, llmConfig) -- 1457
	local callEvent -- 1463
	if event.id ~= nil then -- 1463
		local id = event.id -- 1465
		callEvent = { -- 1466
			id = nil, -- 1467
			onData = function(data) -- 1468
				emit("AppWS", "Send", {name = "LLMContent", id = id, data = data}) -- 1469
				return event.stopToken.stopped -- 1470
			end, -- 1468
			onCancel = function(reason) -- 1472
				emit("AppWS", "Send", {name = "LLMCancel", id = id, reason = reason}) -- 1473
			end, -- 1472
			onDone = function() -- 1475
				emit("AppWS", "Send", {name = "LLMDone", id = id}) -- 1476
			end -- 1475
		} -- 1475
	else -- 1475
		callEvent = event -- 1480
	end -- 1480
	local ____callEvent_43 = callEvent -- 1482
	local onData = ____callEvent_43.onData -- 1482
	local onDone = ____callEvent_43.onDone -- 1482
	local ____callEvent_44 = callEvent -- 1483
	local onCancel = ____callEvent_44.onCancel -- 1483
	local config = llmConfig or (function() -- 1484
		local configRes = ____exports.getActiveLLMConfig() -- 1485
		if not configRes.success then -- 1485
			if onCancel then -- 1485
				onCancel(configRes.message) -- 1487
			end -- 1487
			return nil -- 1488
		end -- 1488
		return configRes.config -- 1490
	end)() -- 1484
	if not config then -- 1484
		return {success = false, message = "no active LLM config"} -- 1493
	end -- 1493
	local requestOptions = resolveLLMRequestOptions(options, config, "direct") -- 1495
	local fitted = ____exports.fitMessagesToContext(messages, requestOptions, config) -- 1496
	if fitted.fittedTokens > fitted.budgetTokens then -- 1496
		return {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."} -- 1498
	end -- 1498
	if fitted.trimmed then -- 1498
		____exports.Log( -- 1501
			"Warn", -- 1501
			(((("[Agent.Utils] callLLMStream trimmed input tokens=" .. tostring(fitted.originalTokens)) .. " budget=") .. tostring(fitted.budgetTokens)) .. " fitted=") .. tostring(fitted.fittedTokens) -- 1501
		) -- 1501
	end -- 1501
	local stopLLM = false -- 1503
	local streamStopToken = event.stopToken ~= nil and event.stopToken and event.stopToken or ({stopped = false}) -- 1504
	local parser = createScheduledSSEJSONParser( -- 1507
		{onJSON = function(obj) -- 1507
			local result = onData(obj) -- 1509
			if result then -- 1509
				stopLLM = true -- 1511
				streamStopToken.stopped = true -- 1512
				streamStopToken.reason = "LLM Stopped" -- 1513
			end -- 1513
		end}, -- 1508
		function() return streamStopToken.stopped end -- 1516
	); -- 1516
	(function() -- 1517
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1517
			local ____try = __TS__AsyncAwaiter(function() -- 1517
				local result = __TS__Await(postLLM( -- 1519
					fitted.messages, -- 1519
					config, -- 1519
					requestOptions, -- 1519
					true, -- 1519
					function(data) -- 1519
						if stopLLM then -- 1519
							if onCancel then -- 1519
								onCancel("LLM Stopped") -- 1522
								onCancel = nil -- 1523
							end -- 1523
							return true -- 1525
						end -- 1525
						parser.append(data) -- 1527
						return false -- 1528
					end, -- 1519
					streamStopToken -- 1529
				)) -- 1529
				__TS__Await(parser.finish()) -- 1530
				if onDone then -- 1530
					onDone(result) -- 1532
				end -- 1532
			end) -- 1532
			____try = ____try.catch( -- 1532
				____try, -- 1532
				function(____, e) -- 1532
					return __TS__AsyncAwaiter(function() -- 1532
						parser.cancel() -- 1535
						stopLLM = true -- 1536
						if onCancel then -- 1536
							onCancel(tostring(e)) -- 1538
							onCancel = nil -- 1539
						end -- 1539
					end) -- 1539
				end -- 1539
			) -- 1539
			__TS__Await(____try) -- 1518
		end) -- 1518
	end)() -- 1517
	return {success = true} -- 1543
end -- 1457
local function mergeStreamToolCall(target, delta) -- 1546
	if type(delta.id) == "string" and delta.id ~= "" then -- 1546
		target.id = delta.id -- 1548
	end -- 1548
	if type(delta.type) == "string" and delta.type ~= "" then -- 1548
		target.type = delta.type -- 1551
	end -- 1551
	if delta["function"] then -- 1551
		if target["function"] == nil then -- 1551
			target["function"] = {} -- 1554
		end -- 1554
		if type(delta["function"].name) == "string" and delta["function"].name ~= "" then -- 1554
			target["function"].name = (target["function"].name or "") .. delta["function"].name -- 1556
		end -- 1556
		if type(delta["function"].arguments) == "string" and delta["function"].arguments ~= "" then -- 1556
			target["function"].arguments = (target["function"].arguments or "") .. delta["function"].arguments -- 1559
		end -- 1559
	end -- 1559
end -- 1546
local function isToolCallComplete(tc) -- 1564
	if type(tc.id) ~= "string" or tc.id == "" then -- 1564
		return false -- 1565
	end -- 1565
	if not tc["function"] or type(tc["function"].name) ~= "string" or tc["function"].name == "" then -- 1565
		return false -- 1566
	end -- 1566
	if type(tc["function"].arguments) ~= "string" or tc["function"].arguments == "" then -- 1566
		return false -- 1567
	end -- 1567
	local args = tc["function"].arguments -- 1568
	if __TS__StringCharCodeAt(args, #args - 1) ~= 125 then -- 1568
		return false -- 1569
	end -- 1569
	local decoded = ____exports.safeJsonDecode(args) -- 1570
	return decoded ~= nil -- 1571
end -- 1564
local function mergeStreamChoice(acc, choice, onToolCallReady, emittedToolCallIds) -- 1574
	local delta = choice.delta or ({}) -- 1575
	local fullMessage = choice.message or ({}) -- 1576
	local message = acc.message -- 1577
	local role = type(delta.role) == "string" and delta.role ~= "" and delta.role or (type(fullMessage.role) == "string" and fullMessage.role or nil) -- 1578
	if type(role) == "string" and role ~= "" then -- 1578
		message.role = role -- 1582
	end -- 1582
	local content = type(delta.content) == "string" and delta.content ~= "" and delta.content or (type(fullMessage.content) == "string" and fullMessage.content or nil) -- 1584
	if type(content) == "string" and content ~= "" then -- 1584
		message.content = (message.content or "") .. content -- 1588
	end -- 1588
	local reasoningContent = type(delta.reasoning_content) == "string" and delta.reasoning_content ~= "" and delta.reasoning_content or (type(fullMessage.reasoning_content) == "string" and fullMessage.reasoning_content or nil) -- 1590
	if type(reasoningContent) == "string" and reasoningContent ~= "" then -- 1590
		message.reasoning_content = (message.reasoning_content or "") .. reasoningContent -- 1594
	end -- 1594
	local toolCalls = delta.tool_calls and #delta.tool_calls > 0 and delta.tool_calls or (fullMessage.tool_calls or ({})) -- 1596
	if #toolCalls > 0 then -- 1596
		if message.tool_calls == nil then -- 1596
			message.tool_calls = {} -- 1600
		end -- 1600
		do -- 1600
			local i = 0 -- 1601
			while i < #toolCalls do -- 1601
				local item = toolCalls[i + 1] -- 1602
				local index = type(item.index) == "number" and item.index >= 0 and math.floor(item.index) or i -- 1603
				local ____message_tool_calls_45, ____temp_46 = message.tool_calls, index + 1 -- 1603
				if ____message_tool_calls_45[____temp_46] == nil then -- 1603
					____message_tool_calls_45[____temp_46] = {} -- 1606
				end -- 1606
				mergeStreamToolCall(message.tool_calls[index + 1], item) -- 1607
				if onToolCallReady and emittedToolCallIds then -- 1607
					local tc = message.tool_calls[index + 1] -- 1609
					if isToolCallComplete(tc) and not emittedToolCallIds[tc.id] then -- 1609
						emittedToolCallIds[tc.id] = true -- 1611
						onToolCallReady(tc) -- 1612
					end -- 1612
				end -- 1612
				i = i + 1 -- 1601
			end -- 1601
		end -- 1601
	end -- 1601
	if type(choice.finish_reason) == "string" and choice.finish_reason ~= "" then -- 1601
		acc.finish_reason = choice.finish_reason -- 1618
	end -- 1618
end -- 1574
local function buildStreamResponse(states, model, id, created, object, providerError, usage) -- 1622
	local indexes = __TS__ArraySort( -- 1631
		__TS__ArrayFilter( -- 1631
			__TS__ArrayMap( -- 1631
				__TS__ObjectKeys(states), -- 1631
				function(____, key) return __TS__Number(key) end -- 1632
			), -- 1632
			function(____, index) return __TS__NumberIsFinite(index) end -- 1633
		), -- 1633
		function(____, a, b) return a - b end -- 1634
	) -- 1634
	return { -- 1635
		id = id, -- 1636
		created = created, -- 1637
		object = object, -- 1638
		model = model, -- 1639
		choices = __TS__ArrayMap( -- 1640
			indexes, -- 1640
			function(____, index) -- 1640
				local state = states[index] -- 1641
				return {index = index, message = {role = state.message.role or "assistant", content = state.message.content, reasoning_content = state.message.reasoning_content, tool_calls = state.message.tool_calls}, finish_reason = state.finish_reason} -- 1642
			end -- 1640
		), -- 1640
		usage = usage, -- 1653
		error = providerError -- 1654
	} -- 1654
end -- 1622
function ____exports.callLLMStreamAggregated(messages, options, stopTokenOrConfig, llmConfig, onChunk, onToolCallReady, optionState) -- 1658
	if optionState == nil then -- 1658
		optionState = "raw" -- 1665
	end -- 1665
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1665
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1670
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1671
		local resolvedConfig = config or (function() -- 1674
			local configRes = ____exports.getActiveLLMConfig() -- 1675
			if not configRes.success then -- 1675
				____exports.Log("Error", "[Agent.Utils] callLLMStreamAggregated config error: " .. configRes.message) -- 1677
				return nil -- 1678
			end -- 1678
			return configRes.config -- 1680
		end)() -- 1674
		if not resolvedConfig then -- 1674
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1674
		end -- 1674
		local url = resolvedConfig.url -- 1674
		local model = resolvedConfig.model -- 1674
		local requestOptions = optionState == "resolved" and options or resolveLLMRequestOptions(options, resolvedConfig, "direct") -- 1686
		local fitted = ____exports.fitMessagesToContext(messages, requestOptions, resolvedConfig) -- 1687
		if fitted.fittedTokens > fitted.budgetTokens then -- 1687
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1687
		end -- 1687
		local toolCount = __TS__ArrayIsArray(requestOptions.tools) and #requestOptions.tools or 0 -- 1691
		local toolChoice = type(requestOptions.tool_choice) == "string" and requestOptions.tool_choice or (requestOptions.tool_choice ~= nil and "object" or "unset") -- 1692
		local ____model_52 = model -- 1695
		local ____url_53 = url -- 1695
		local ____temp_54 = #messages -- 1695
		local ____tostring_49 = tostring -- 1695
		local ____requestOptions_max_completion_tokens_47 = requestOptions.max_completion_tokens -- 1695
		if ____requestOptions_max_completion_tokens_47 == nil then -- 1695
			____requestOptions_max_completion_tokens_47 = requestOptions.max_tokens -- 1695
		end -- 1695
		local ____requestOptions_max_completion_tokens_47_48 = ____requestOptions_max_completion_tokens_47 -- 1695
		if ____requestOptions_max_completion_tokens_47_48 == nil then -- 1695
			____requestOptions_max_completion_tokens_47_48 = "unset" -- 1695
		end -- 1695
		local ____tostring_49_result_55 = ____tostring_49(____requestOptions_max_completion_tokens_47_48) -- 1695
		local ____tostring_51 = tostring -- 1695
		local ____requestOptions_temperature_50 = requestOptions.temperature -- 1695
		if ____requestOptions_temperature_50 == nil then -- 1695
			____requestOptions_temperature_50 = "unset" -- 1695
		end -- 1695
		____exports.Log( -- 1695
			"Info", -- 1695
			((((((((((((("[Agent.Utils] callLLMStreamAggregated request model=" .. ____model_52) .. " url=") .. ____url_53) .. " messages=") .. tostring(____temp_54)) .. " tools=") .. tostring(toolCount)) .. " tool_choice=") .. toolChoice) .. " max_output=") .. ____tostring_49_result_55) .. " temperature=") .. ____tostring_51(____requestOptions_temperature_50)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1695
		) -- 1695
		if stopToken and stopToken.stopped then -- 1695
			local reason = stopToken.reason or "request cancelled" -- 1697
			____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled before request: " .. reason) -- 1698
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1698
		end -- 1698
		local ____hasReturned, ____returnValue -- 1698
		local ____try = __TS__AsyncAwaiter(function() -- 1698
			local states = {} -- 1702
			local emittedToolCallIds = {} -- 1703
			local responseId = nil -- 1704
			local responseCreated = nil -- 1705
			local responseObject = nil -- 1706
			local providerError -- 1707
			local responseUsage -- 1708
			local httpChunkCount = 0 -- 1709
			local rawStreamBytes = 0 -- 1710
			local rawStreamPreview = "" -- 1711
			local sseJSONChunkCount = 0 -- 1712
			local choiceJSONChunkCount = 0 -- 1713
			local emptyChoicesChunkCount = 0 -- 1714
			local missingChoicesChunkCount = 0 -- 1715
			local parseErrorCount = 0 -- 1716
			local doneChunkSeen = false -- 1717
			local httpTail = "" -- 1718
			local lastJSONPreview = "" -- 1719
			local parser = createScheduledSSEJSONParser( -- 1720
				{ -- 1720
					onJSON = function(obj, raw) -- 1721
						sseJSONChunkCount = sseJSONChunkCount + 1 -- 1722
						lastJSONPreview = previewText(raw, 500) -- 1723
						if not obj or type(obj) ~= "table" then -- 1723
							return -- 1725
						end -- 1725
						local chunk = obj -- 1727
						if chunk.error then -- 1727
							providerError = chunk.error -- 1729
							____exports.Log( -- 1730
								"Warn", -- 1730
								"[Agent.Utils] callLLMStreamAggregated provider error chunk: " .. previewText(raw, 300) -- 1730
							) -- 1730
							return -- 1731
						end -- 1731
						responseId = type(chunk.id) == "string" and chunk.id or responseId -- 1733
						responseCreated = type(chunk.created) == "number" and chunk.created or responseCreated -- 1734
						responseObject = type(chunk.object) == "string" and chunk.object or responseObject -- 1735
						if chunk.usage and type(chunk.usage) == "table" then -- 1735
							responseUsage = chunk.usage -- 1737
						end -- 1737
						local choices = __TS__ArrayIsArray(chunk.choices) and chunk.choices or ({}) -- 1739
						if not __TS__ArrayIsArray(chunk.choices) then -- 1739
							missingChoicesChunkCount = missingChoicesChunkCount + 1 -- 1741
							if missingChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1741
								____exports.Log( -- 1743
									"Warn", -- 1743
									"[Agent.Utils] callLLMStreamAggregated chunk missing choices raw=" .. previewText(raw, 300) -- 1743
								) -- 1743
							end -- 1743
						elseif #choices == 0 then -- 1743
							emptyChoicesChunkCount = emptyChoicesChunkCount + 1 -- 1746
							if emptyChoicesChunkCount <= LLM_STREAM_CHUNK_DEBUG_LOG_LIMIT then -- 1746
								____exports.Log( -- 1748
									"Warn", -- 1748
									"[Agent.Utils] callLLMStreamAggregated chunk empty choices raw=" .. previewText(raw, 300) -- 1748
								) -- 1748
							end -- 1748
						else -- 1748
							choiceJSONChunkCount = choiceJSONChunkCount + 1 -- 1751
						end -- 1751
						do -- 1751
							local i = 0 -- 1753
							while i < #choices do -- 1753
								local choice = choices[i + 1] -- 1754
								local index = type(choice.index) == "number" and choice.index or i -- 1755
								if states[index] == nil then -- 1755
									states[index] = {index = index, message = {role = "assistant"}} -- 1756
								end -- 1756
								mergeStreamChoice(states[index], choice, onToolCallReady, emittedToolCallIds) -- 1760
								i = i + 1 -- 1753
							end -- 1753
						end -- 1753
						if onChunk ~= nil then -- 1753
							onChunk( -- 1762
								buildStreamResponse( -- 1763
									states, -- 1763
									model, -- 1763
									responseId, -- 1763
									responseCreated, -- 1763
									responseObject, -- 1763
									providerError, -- 1763
									responseUsage -- 1763
								), -- 1763
								{ -- 1764
									id = chunk.id or "", -- 1765
									created = chunk.created or 0, -- 1766
									object = chunk.object or "", -- 1767
									model = chunk.model or model, -- 1768
									choices = choices -- 1769
								} -- 1769
							) -- 1769
						end -- 1769
					end, -- 1721
					onDone = function() -- 1773
						doneChunkSeen = true -- 1774
					end, -- 1773
					onError = function(err, context) -- 1776
						parseErrorCount = parseErrorCount + 1 -- 1777
						____exports.Log( -- 1778
							"Warn", -- 1778
							(("[Agent.Utils] callLLMStreamAggregated parse error: " .. tostring(err)) .. " raw=") .. previewText(context and context.raw or "", 300) -- 1778
						) -- 1778
					end -- 1776
				}, -- 1776
				function() return (stopToken and stopToken.stopped) == true end -- 1780
			) -- 1780
			local ____try = __TS__AsyncAwaiter(function() -- 1780
				__TS__Await(postLLM( -- 1782
					fitted.messages, -- 1782
					resolvedConfig, -- 1782
					requestOptions, -- 1782
					true, -- 1782
					function(data) -- 1782
						if stopToken and stopToken.stopped then -- 1782
							return true -- 1783
						end -- 1783
						httpChunkCount = httpChunkCount + 1 -- 1784
						rawStreamBytes = rawStreamBytes + #data -- 1785
						httpTail = string.sub( -- 1786
							httpTail .. string.sub(data, -128), -- 1786
							-128 -- 1786
						) -- 1786
						if #rawStreamPreview < LLM_STREAM_RAW_DEBUG_MAX then -- 1786
							rawStreamPreview = rawStreamPreview .. __TS__StringSlice(data, 0, LLM_STREAM_RAW_DEBUG_MAX - #rawStreamPreview) -- 1788
						end -- 1788
						parser.append(data) -- 1790
						return false -- 1791
					end, -- 1782
					stopToken -- 1792
				)) -- 1792
				__TS__Await(parser.finish()) -- 1793
			end) -- 1793
			____try = ____try.catch( -- 1793
				____try, -- 1793
				function(____, e) -- 1793
					return __TS__AsyncAwaiter(function() -- 1793
						parser.cancel() -- 1795
						error(e, 0) -- 1796
					end) -- 1796
				end -- 1796
			) -- 1796
			__TS__Await(____try) -- 1781
			if sseJSONChunkCount == 0 and __TS__StringTrim(rawStreamPreview) ~= "" then -- 1781
				local rawResponse = ____exports.safeJsonDecode(normalizeLLMJSONResponse(rawStreamPreview)) -- 1799
				if rawResponse and type(rawResponse) == "table" then -- 1799
					local rawResponseObj = rawResponse -- 1801
					if rawResponseObj.error then -- 1801
						providerError = rawResponseObj.error -- 1803
						lastJSONPreview = previewText( -- 1804
							normalizeLLMJSONResponse(rawStreamPreview), -- 1804
							500 -- 1804
						) -- 1804
						____exports.Log( -- 1805
							"Warn", -- 1805
							"[Agent.Utils] callLLMStreamAggregated non-SSE provider error raw=" .. previewText(rawStreamPreview, 500) -- 1805
						) -- 1805
					end -- 1805
					if rawResponseObj.usage and type(rawResponseObj.usage) == "table" then -- 1805
						responseUsage = rawResponseObj.usage -- 1808
					end -- 1808
				end -- 1808
			end -- 1808
			local response = buildStreamResponse( -- 1812
				states, -- 1812
				model, -- 1812
				responseId, -- 1812
				responseCreated, -- 1812
				responseObject, -- 1812
				providerError, -- 1812
				responseUsage -- 1812
			) -- 1812
			local tokenUsage = ____exports.extractLLMTokenUsage(response) -- 1813
			local choiceCount = response.choices and #response.choices or 0 -- 1814
			local streamStats = (((((((((((((("http_chunks=" .. tostring(httpChunkCount)) .. " raw_bytes=") .. tostring(rawStreamBytes)) .. " sse_json_chunks=") .. tostring(sseJSONChunkCount)) .. " choice_chunks=") .. tostring(choiceJSONChunkCount)) .. " empty_choice_chunks=") .. tostring(emptyChoicesChunkCount)) .. " missing_choice_chunks=") .. tostring(missingChoicesChunkCount)) .. " parse_errors=") .. tostring(parseErrorCount)) .. " done=") .. (doneChunkSeen and "true" or "false") -- 1815
			local ____opt_68 = response.choices -- 1815
			local ____opt_66 = ____opt_68 and ____opt_68[1] -- 1815
			local finish = ____opt_66 and ____opt_66.finish_reason -- 1816
			local reason = not finish and "none" or (__TS__ArrayIncludes({ -- 1817
				"stop", -- 1817
				"tool_calls", -- 1817
				"length", -- 1817
				"content_filter", -- 1817
				"function_call" -- 1817
			}, finish) and finish or "other") -- 1817
			local tailStats = (((("http_tail_done=" .. tostring((string.find(httpTail, "[DONE]", nil, true) or 0) - 1 >= 0)) .. " finish_reason=") .. reason) .. " usage_seen=") .. tostring(not not responseUsage) -- 1818
			____exports.Log( -- 1819
				"Info", -- 1819
				(((("[Agent.Utils] callLLMStreamAggregated decoded response choices=" .. tostring(choiceCount)) .. " ") .. streamStats) .. " ") .. tailStats -- 1819
			) -- 1819
			if not doneChunkSeen then -- 1819
				local rawPreview = previewText( -- 1821
					____exports.sanitizeUTF8(rawStreamPreview), -- 1821
					1200 -- 1821
				) -- 1821
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1822
				local message = ((((("stream incomplete: missing [DONE]; " .. streamStats) .. " ") .. tailStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1823
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated incomplete stream " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1824
				____hasReturned = true -- 1825
				____returnValue = { -- 1825
					success = false, -- 1826
					message = message, -- 1827
					raw = rawStreamPreview, -- 1828
					streamInterrupted = not providerError and choiceJSONChunkCount > 0, -- 1829
					response = response, -- 1830
					tokenUsage = tokenUsage -- 1831
				} -- 1831
				return -- 1825
			end -- 1825
			if not response.choices or #response.choices == 0 then -- 1825
				local providerMessage = providerError and providerError.message or "" -- 1835
				local providerType = providerError and providerError.type or "" -- 1836
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1837
				local details = table.concat( -- 1840
					__TS__ArrayFilter( -- 1840
						{providerType, providerCode}, -- 1840
						function(____, part) return part ~= "" end -- 1840
					), -- 1840
					"/" -- 1840
				) -- 1840
				local rawPreview = previewText( -- 1841
					____exports.sanitizeUTF8(rawStreamPreview), -- 1841
					1200 -- 1841
				) -- 1841
				local lastJSON = lastJSONPreview ~= "" and " last_json=" .. lastJSONPreview or "" -- 1842
				local message = providerMessage ~= "" and (((((("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "")) .. "; ") .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON or ((("LLM returned no choices; " .. streamStats) .. "; raw=") .. rawPreview) .. lastJSON -- 1843
				____exports.Log("Error", ((("[Agent.Utils] callLLMStreamAggregated empty choices " .. streamStats) .. " raw_preview=") .. rawPreview) .. lastJSON) -- 1846
				____hasReturned = true -- 1847
				____returnValue = {success = false, message = message, raw = rawStreamPreview, tokenUsage = tokenUsage} -- 1847
				return -- 1847
			end -- 1847
			____hasReturned = true -- 1854
			____returnValue = {success = true, response = response, tokenUsage = tokenUsage} -- 1854
			return -- 1854
		end) -- 1854
		____try = ____try.catch( -- 1854
			____try, -- 1854
			function(____, e) -- 1854
				return __TS__AsyncAwaiter(function() -- 1854
					if stopToken and stopToken.stopped then -- 1854
						local reason = stopToken.reason or "request cancelled" -- 1861
						____exports.Log("Info", "[Agent.Utils] callLLMStreamAggregated cancelled during request: " .. reason) -- 1862
						____hasReturned = true -- 1863
						____returnValue = {success = false, message = reason} -- 1863
						return -- 1863
					end -- 1863
					____exports.Log( -- 1865
						"Error", -- 1865
						"[Agent.Utils] callLLMStreamAggregated exception: " .. tostring(e) -- 1865
					) -- 1865
					____hasReturned = true -- 1866
					____returnValue = { -- 1866
						success = false, -- 1866
						message = tostring(e) -- 1866
					} -- 1866
					return -- 1866
				end) -- 1866
			end -- 1866
		) -- 1866
		__TS__Await(____try) -- 1701
		if ____hasReturned then -- 1701
			return ____awaiter_resolve(nil, ____returnValue) -- 1701
		end -- 1701
	end) -- 1701
end -- 1658
function ____exports.callLLM(messages, options, stopTokenOrConfig, llmConfig, optionState) -- 1870
	if optionState == nil then -- 1870
		optionState = "raw" -- 1875
	end -- 1875
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 1875
		local stopToken = stopTokenOrConfig and stopTokenOrConfig.stopped ~= nil and stopTokenOrConfig or nil -- 1877
		local config = stopTokenOrConfig and stopTokenOrConfig.url ~= nil and stopTokenOrConfig or llmConfig -- 1878
		local resolvedConfig = config or (function() -- 1881
			local configRes = ____exports.getActiveLLMConfig() -- 1882
			if not configRes.success then -- 1882
				____exports.Log("Error", "[Agent.Utils] callLLMOnce config error: " .. configRes.message) -- 1884
				return nil -- 1885
			end -- 1885
			return configRes.config -- 1887
		end)() -- 1881
		if not resolvedConfig then -- 1881
			return ____awaiter_resolve(nil, {success = false, message = "no active LLM config"}) -- 1881
		end -- 1881
		local url = resolvedConfig.url -- 1881
		local model = resolvedConfig.model -- 1881
		local requestOptions = optionState == "resolved" and options or resolveLLMRequestOptions(options, resolvedConfig, "direct") -- 1893
		local fitted = ____exports.fitMessagesToContext(messages, requestOptions, resolvedConfig) -- 1894
		if fitted.fittedTokens > fitted.budgetTokens then -- 1894
			return ____awaiter_resolve(nil, {success = false, message = "LLM context budget is insufficient for the configured output limit and request. Reduce max_tokens/max_completion_tokens or increase contextWindow."}) -- 1894
		end -- 1894
		____exports.Log( -- 1898
			"Info", -- 1898
			((((("[Agent.Utils] callLLMOnce request model=" .. model) .. " url=") .. url) .. " messages=") .. tostring(#messages)) .. (fitted.trimmed and ((((" trimmed_tokens=" .. tostring(fitted.originalTokens)) .. "->") .. tostring(fitted.fittedTokens)) .. "/") .. tostring(fitted.budgetTokens) or "") -- 1898
		) -- 1898
		if stopToken and stopToken.stopped then -- 1898
			local reason = stopToken.reason or "request cancelled" -- 1900
			____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled before request: " .. reason) -- 1901
			return ____awaiter_resolve(nil, {success = false, message = reason}) -- 1901
		end -- 1901
		local ____hasReturned, ____returnValue -- 1901
		local ____try = __TS__AsyncAwaiter(function() -- 1901
			local raw = ____exports.sanitizeUTF8(__TS__Await(postLLM( -- 1905
				fitted.messages, -- 1905
				resolvedConfig, -- 1905
				requestOptions, -- 1905
				false, -- 1905
				nil, -- 1905
				stopToken -- 1905
			))) -- 1905
			local normalizedRaw = normalizeLLMJSONResponse(raw) -- 1906
			____exports.Log( -- 1907
				"Info", -- 1907
				("[Agent.Utils] callLLMOnce raw response length=" .. tostring(#raw)) .. (#normalizedRaw ~= #raw and " normalized=" .. tostring(#normalizedRaw) or "") -- 1907
			) -- 1907
			local response, err = ____exports.safeJsonDecode(normalizedRaw) -- 1908
			if err ~= nil or response == nil or type(response) ~= "table" then -- 1908
				local rawPreview = previewText(raw) -- 1910
				____exports.Log( -- 1911
					"Error", -- 1911
					(("[Agent.Utils] callLLMOnce invalid JSON: " .. tostring(err)) .. " raw_preview=") .. rawPreview -- 1911
				) -- 1911
				____hasReturned = true -- 1912
				____returnValue = { -- 1912
					success = false, -- 1913
					message = (("invalid LLM response JSON: " .. tostring(err)) .. "; raw=") .. rawPreview, -- 1914
					raw = raw -- 1915
				} -- 1915
				return -- 1912
			end -- 1912
			local responseObj = response -- 1918
			local choiceCount = responseObj.choices and #responseObj.choices or 0 -- 1919
			____exports.Log( -- 1920
				"Info", -- 1920
				"[Agent.Utils] callLLMOnce decoded response choices=" .. tostring(choiceCount) -- 1920
			) -- 1920
			if not responseObj.choices or #responseObj.choices == 0 then -- 1920
				local providerError = responseObj.error -- 1922
				local providerMessage = providerError and type(providerError.message) == "string" and providerError.message or "" -- 1923
				local providerType = providerError and type(providerError.type) == "string" and providerError.type or "" -- 1926
				local providerCode = providerError and (type(providerError.code) == "string" or type(providerError.code) == "number") and tostring(providerError.code) or "" -- 1929
				local details = table.concat( -- 1932
					__TS__ArrayFilter( -- 1932
						{providerType, providerCode}, -- 1932
						function(____, part) return part ~= "" end -- 1932
					), -- 1932
					"/" -- 1932
				) -- 1932
				local rawPreview = previewText(raw, 400) -- 1933
				local message = providerMessage ~= "" and ("LLM returned no choices: " .. providerMessage) .. (details ~= "" and (" (" .. details) .. ")" or "") or "LLM returned no choices; raw=" .. rawPreview -- 1934
				____exports.Log("Error", "[Agent.Utils] callLLMOnce empty choices raw_preview=" .. rawPreview) -- 1937
				____hasReturned = true -- 1938
				____returnValue = {success = false, message = message, raw = raw} -- 1938
				return -- 1938
			end -- 1938
			____hasReturned = true -- 1944
			____returnValue = {success = true, response = responseObj} -- 1944
			return -- 1944
		end) -- 1944
		____try = ____try.catch( -- 1944
			____try, -- 1944
			function(____, e) -- 1944
				return __TS__AsyncAwaiter(function() -- 1944
					if stopToken and stopToken.stopped then -- 1944
						local reason = stopToken.reason or "request cancelled" -- 1950
						____exports.Log("Info", "[Agent.Utils] callLLMOnce cancelled during request: " .. reason) -- 1951
						____hasReturned = true -- 1952
						____returnValue = {success = false, message = reason} -- 1952
						return -- 1952
					end -- 1952
					____exports.Log( -- 1954
						"Error", -- 1954
						"[Agent.Utils] callLLMOnce exception: " .. tostring(e) -- 1954
					) -- 1954
					____hasReturned = true -- 1955
					____returnValue = { -- 1955
						success = false, -- 1955
						message = tostring(e) -- 1955
					} -- 1955
					return -- 1955
				end) -- 1955
			end -- 1955
		) -- 1955
		__TS__Await(____try) -- 1904
		if ____hasReturned then -- 1904
			return ____awaiter_resolve(nil, ____returnValue) -- 1904
		end -- 1904
	end) -- 1904
end -- 1870
return ____exports -- 1870