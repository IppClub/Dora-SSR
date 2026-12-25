-- [ts]: Workspace.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayFlatMap = ____lualib.__TS__ArrayFlatMap -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__StringSlice = ____lualib.__TS__StringSlice -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local Map = ____lualib.Map -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local ____exports = {} -- 1
local getDoraDocDefinitionRoot, getDoraTutorialDocRoot, isAbsolutePathLike, lookupPathKey, isEngineLogFilePath, getEngineLogText, lookupCandidate, ENGINE_LOG_FILE, ENGINE_LOG_VIRTUAL_FILE, extensionLevels -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local App = ____Dora.App -- 2
local Director = ____Dora.Director -- 2
local once = ____Dora.once -- 2
local AgentConfig = require("Agent.Config.Defaults") -- 4
local ____Utils = require("Agent.Utils") -- 5
local Log = ____Utils.Log -- 5
local ____BinaryMetadata = require("Agent.Tool.BinaryMetadata") -- 6
local readBinaryResourceMetadata = ____BinaryMetadata.readBinaryResourceMetadata -- 6
function getDoraDocDefinitionRoot(docLanguage) -- 114
	local zhDir = Path( -- 115
		Content.assetPath, -- 115
		"Script", -- 115
		"Lib", -- 115
		"Dora", -- 115
		"zh-Hans" -- 115
	) -- 115
	local enDir = Path( -- 116
		Content.assetPath, -- 116
		"Script", -- 116
		"Lib", -- 116
		"Dora", -- 116
		"en" -- 116
	) -- 116
	return docLanguage == "zh" and zhDir or enDir -- 117
end -- 117
function getDoraTutorialDocRoot(docLanguage) -- 120
	local zhDir = Path(Content.assetPath, "Doc", "zh-Hans", "Tutorial") -- 121
	local enDir = Path(Content.assetPath, "Doc", "en", "Tutorial") -- 122
	return docLanguage == "zh" and zhDir or enDir -- 123
end -- 123
function ____exports.getDoraDocResultBaseRoot(docType, docLanguage) -- 176
	if docType == "godot-api" then -- 176
		return Path(Content.assetPath, "Doc", "godot-api") -- 177
	end -- 177
	if docType == "dora-tutorial" then -- 177
		return getDoraTutorialDocRoot(docLanguage) -- 179
	end -- 179
	return getDoraDocDefinitionRoot(docLanguage) -- 181
end -- 176
function isAbsolutePathLike(path) -- 205
	if Content:isAbsolutePath(path) then -- 205
		return true -- 206
	end -- 206
	if __TS__StringStartsWith(path, "/") or __TS__StringStartsWith(path, "\\") then -- 206
		return true -- 207
	end -- 207
	local drivePath = string.match(path, "^%a:[/\\]") -- 208
	return drivePath ~= nil -- 209
end -- 209
function lookupPathKey(path) -- 230
	return App.platform == "Windows" and string.lower(path) or path -- 232
end -- 232
function isEngineLogFilePath(path) -- 453
	return path == ENGINE_LOG_VIRTUAL_FILE -- 454
end -- 454
function getEngineLogText() -- 510
	local folder = Path(Content.writablePath, ____exports.ENGINE_LOG_DOWNLOAD_DIR) -- 511
	if not Content:exist(folder) then -- 511
		Content:mkdir(folder) -- 513
	end -- 513
	local logPath = Path(folder, ENGINE_LOG_FILE) -- 515
	if not App:saveLog(logPath) then -- 515
		return nil -- 517
	end -- 517
	return Content:load(logPath) -- 519
end -- 519
function ____exports.ensureSafeSearchGlobs(globs) -- 660
	local result = {} -- 661
	do -- 661
		local i = 0 -- 662
		while i < #globs do -- 662
			result[#result + 1] = globs[i + 1] -- 663
			i = i + 1 -- 662
		end -- 662
	end -- 662
	local requiredExcludes = {"!**/.*/**", "!**/node_modules/**"} -- 665
	do -- 665
		local i = 0 -- 666
		while i < #requiredExcludes do -- 666
			if __TS__ArrayIndexOf(result, requiredExcludes[i + 1]) == -1 then -- 666
				result[#result + 1] = requiredExcludes[i + 1] -- 668
			end -- 668
			i = i + 1 -- 666
		end -- 666
	end -- 666
	return result -- 671
end -- 660
function lookupCandidate(workDir, path) -- 852
	local root = table.concat( -- 853
		__TS__StringSplit(workDir, "\\"), -- 853
		"/" -- 853
	) -- 853
	local input = table.concat( -- 854
		__TS__StringSplit(path, "\\"), -- 854
		"/" -- 854
	) -- 854
	if __TS__ArrayIndexOf( -- 854
		__TS__StringSplit(input, "/"), -- 855
		".." -- 855
	) >= 0 or (string.find(input, "\0", nil, true) or 0) - 1 >= 0 then -- 855
		return nil -- 855
	end -- 855
	local relative = input -- 856
	if isAbsolutePathLike(input) then -- 856
		local prefix = __TS__StringEndsWith(root, "/") and root or root .. "/" -- 858
		local key = lookupPathKey(input) -- 859
		if key == lookupPathKey(root) then -- 859
			relative = "" -- 860
		elseif __TS__StringStartsWith( -- 860
			key, -- 861
			lookupPathKey(prefix) -- 861
		) then -- 861
			relative = __TS__StringSlice(input, #prefix) -- 861
		else -- 861
			return nil -- 862
		end -- 862
	end -- 862
	local parts = __TS__ArrayFilter( -- 864
		__TS__StringSplit(relative, "/"), -- 864
		function(____, part) return part ~= "" and part ~= "." end -- 864
	) -- 864
	if __TS__ArraySome( -- 864
		parts, -- 865
		function(____, part) return (string.find(part, ":", nil, true) or 0) - 1 >= 0 end -- 865
	) then -- 865
		return nil -- 865
	end -- 865
	return #parts == 0 and workDir or Path( -- 866
		workDir, -- 866
		table.concat(parts, "/") -- 866
	) -- 866
end -- 866
local function getDoraDocDefinitionExtsByCodeLanguage(programmingLanguage) -- 126
	if programmingLanguage == "ts" or programmingLanguage == "tsx" then -- 126
		return {"ts"} -- 128
	end -- 128
	return {"tl"} -- 130
end -- 126
local function getTutorialProgrammingLanguageDir(programmingLanguage) -- 133
	repeat -- 133
		local ____switch7 = programmingLanguage -- 133
		local ____cond7 = ____switch7 == "teal" -- 133
		if ____cond7 then -- 133
			return "tl" -- 135
		end -- 135
		____cond7 = ____cond7 or ____switch7 == "tl" -- 135
		if ____cond7 then -- 135
			return "tl" -- 136
		end -- 136
		do -- 136
			return programmingLanguage -- 137
		end -- 137
	until true -- 137
end -- 133
function ____exports.getDoraDocSearchTarget(docType, docLanguage, programmingLanguage) -- 141
	if docType == "godot-api" then -- 141
		return { -- 146
			root = ____exports.getDoraDocResultBaseRoot(docType, docLanguage), -- 146
			exts = {"md"}, -- 146
			globs = {"**/*.md"} -- 146
		} -- 146
	end -- 146
	if docType == "dora-tutorial" then -- 146
		local tutorialRoot = getDoraTutorialDocRoot(docLanguage) -- 148
		local langDir = getTutorialProgrammingLanguageDir(programmingLanguage) -- 149
		return { -- 150
			root = Path(tutorialRoot, langDir), -- 151
			exts = {"md"}, -- 152
			globs = {"**/*.md"} -- 153
		} -- 153
	end -- 153
	local exts = getDoraDocDefinitionExtsByCodeLanguage(programmingLanguage) -- 156
	if docType == "love-api" or docType == "tic80-api" then -- 156
		local name = docType == "love-api" and "love" or "tic80" -- 158
		return { -- 159
			root = getDoraDocDefinitionRoot(docLanguage), -- 160
			exts = exts, -- 161
			globs = __TS__ArrayMap( -- 162
				exts, -- 162
				function(____, ext) return (name .. ".d.") .. ext end -- 162
			) -- 162
		} -- 162
	end -- 162
	return { -- 165
		root = getDoraDocDefinitionRoot(docLanguage), -- 166
		exts = exts, -- 167
		globs = __TS__ArrayFlatMap( -- 168
			exts, -- 168
			function(____, ext) return {"**/*." .. ext, "!**/love.d." .. ext, "!**/tic80.d." .. ext} end -- 168
		) -- 168
	} -- 168
end -- 141
function ____exports.isDoraDocFileInScope(docType, file) -- 184
	local normalized = string.lower(table.concat( -- 185
		__TS__StringSplit(file, "\\"), -- 185
		"/" -- 185
	)) -- 185
	local segments = __TS__StringSplit(normalized, "/") -- 186
	local baseName = segments[#segments] or normalized -- 187
	if docType == "godot-api" then -- 187
		return normalized == "readme.md" or #segments == 2 and segments[1] == "classes" and __TS__StringEndsWith(normalized, ".md") -- 188
	end -- 188
	if docType == "dora-tutorial" then -- 188
		return __TS__StringEndsWith(normalized, ".md") -- 189
	end -- 189
	if docType == "love-api" then -- 189
		return normalized == "love.d.ts" or normalized == "love.d.tl" -- 190
	end -- 190
	if docType == "tic80-api" then -- 190
		return normalized == "tic80.d.ts" or normalized == "tic80.d.tl" -- 191
	end -- 191
	return (__TS__StringEndsWith(normalized, ".ts") or __TS__StringEndsWith(normalized, ".tl")) and baseName ~= "love.d.ts" and baseName ~= "love.d.tl" and baseName ~= "tic80.d.ts" and baseName ~= "tic80.d.tl" -- 192
end -- 184
____exports.AGENT_DORA_DOC_PREFIX = "@dora-doc/" -- 199
____exports.ENGINE_LOG_DOWNLOAD_DIR = ".download" -- 201
ENGINE_LOG_FILE = "dora_full_logs.txt" -- 202
ENGINE_LOG_VIRTUAL_FILE = "@dora_full_logs.txt" -- 203
function ____exports.isValidWorkspacePath(path) -- 212
	if path == "" then -- 212
		return false -- 213
	end -- 213
	if isAbsolutePathLike(path) then -- 213
		return false -- 214
	end -- 214
	local parts = __TS__StringSplit( -- 215
		table.concat( -- 215
			__TS__StringSplit(path, "\\"), -- 215
			"/" -- 215
		), -- 215
		"/" -- 215
	) -- 215
	if __TS__ArrayIndexOf(parts, "..") >= 0 then -- 215
		return false -- 216
	end -- 216
	return true -- 217
end -- 212
function ____exports.isValidWorkDir(workDir) -- 220
	if workDir == "" then -- 220
		return false -- 221
	end -- 221
	if not Content:isAbsolutePath(workDir) then -- 221
		return false -- 222
	end -- 222
	if not Content:exist(workDir) or not Content:isdir(workDir) then -- 222
		return false -- 223
	end -- 223
	return true -- 224
end -- 220
____exports.WORKSPACE_PATH_ERROR = "Path must be inside the current project. Use '.' for the project root or a project-relative path without '..'." -- 227
function ____exports.resolveWorkspaceFilePath(workDir, path) -- 235
	if not ____exports.isValidWorkDir(workDir) then -- 235
		return nil -- 236
	end -- 236
	if not ____exports.isValidWorkspacePath(path) then -- 236
		return nil -- 237
	end -- 237
	return Path(workDir, path) -- 238
end -- 235
function ____exports.resolveWorkspaceSearchPath(workDir, path) -- 241
	if not ____exports.isValidWorkDir(workDir) then -- 241
		return nil -- 242
	end -- 242
	local candidate = lookupCandidate(workDir, path) -- 243
	return candidate and Path:resolveWithin(candidate, workDir) ~= "" and candidate or nil -- 244
end -- 241
function ____exports.toWorkspaceRelativePath(workDir, path) -- 247
	if path == "" then -- 247
		return path -- 248
	end -- 248
	if not Content:isAbsolutePath(path) then -- 248
		return path -- 249
	end -- 249
	return Path:getRelative(path, workDir) -- 250
end -- 247
local function toWorkspaceRelativeFileList(workDir, files) -- 253
	return __TS__ArrayMap( -- 254
		files, -- 254
		function(____, file) return ____exports.toWorkspaceRelativePath(workDir, file) end -- 254
	) -- 254
end -- 253
local function toWorkspaceRelativeSearchResults(workDir, results) -- 257
	local mapped = {} -- 258
	do -- 258
		local i = 0 -- 259
		while i < #results do -- 259
			local row = results[i + 1] -- 260
			local clone = __TS__ObjectAssign({}, row) -- 261
			clone.file = ____exports.toWorkspaceRelativePath(workDir, clone.file) -- 262
			mapped[#mapped + 1] = clone -- 263
			i = i + 1 -- 259
		end -- 259
	end -- 259
	return mapped -- 265
end -- 257
function ____exports.resolveWorkspaceDirectoryPath(workDir, path) -- 268
	local relative = __TS__StringTrim(path or "") -- 269
	if relative == "" then -- 269
		return {success = true, path = workDir, relative = "."} -- 271
	end -- 271
	if not ____exports.isValidWorkDir(workDir) or not ____exports.isValidWorkspacePath(relative) then -- 271
		return {success = false, message = "invalid cwd path"} -- 274
	end -- 274
	local resolved = Path(workDir, relative) -- 276
	if not Content:exist(resolved) then -- 276
		return {success = false, message = "cwd does not exist"} -- 278
	end -- 278
	if not Content:isdir(resolved) then -- 278
		return {success = false, message = "cwd is not a directory"} -- 281
	end -- 281
	return {success = true, path = resolved, relative = relative} -- 283
end -- 268
local AGENT_SKILL_PREFIX = "@agent-skill/" -- 286
function ____exports.toDocRelativePath(baseRoot, path, docType) -- 288
	if path == "" then -- 288
		return path -- 289
	end -- 289
	local relative = Content:isAbsolutePath(path) and Path:getRelative(path, baseRoot) or path -- 290
	return ((____exports.AGENT_DORA_DOC_PREFIX .. docType) .. "/") .. relative -- 291
end -- 288
local function resolveAgentDoraDocFilePath(path, docLanguage) -- 294
	if not docLanguage then -- 294
		return nil -- 295
	end -- 295
	local relative = path -- 296
	local docType = "dora-tutorial" -- 297
	if __TS__StringStartsWith(path, ____exports.AGENT_DORA_DOC_PREFIX) then -- 297
		local namespaced = __TS__StringSlice(path, #____exports.AGENT_DORA_DOC_PREFIX) -- 299
		if __TS__StringStartsWith(namespaced, "dora-api/") then -- 299
			docType = "dora-api" -- 301
			relative = string.sub(namespaced, 10) -- 302
		elseif __TS__StringStartsWith(namespaced, "godot-api/") then -- 302
			docType = "godot-api" -- 304
			relative = string.sub(namespaced, 11) -- 305
		elseif __TS__StringStartsWith(namespaced, "love-api/") then -- 305
			docType = "love-api" -- 307
			relative = string.sub(namespaced, 10) -- 308
		elseif __TS__StringStartsWith(namespaced, "tic80-api/") then -- 308
			docType = "tic80-api" -- 310
			relative = string.sub(namespaced, 11) -- 311
		elseif __TS__StringStartsWith(namespaced, "dora-tutorial/") then -- 311
			docType = "dora-tutorial" -- 313
			relative = string.sub(namespaced, 15) -- 314
		elseif __TS__StringStartsWith(namespaced, "api/") then -- 314
			docType = "dora-api" -- 316
			relative = string.sub(namespaced, 5) -- 317
		elseif __TS__StringStartsWith(namespaced, "tutorial/") then -- 317
			docType = "dora-tutorial" -- 319
			relative = string.sub(namespaced, 10) -- 320
		else -- 320
			return nil -- 322
		end -- 322
	end -- 322
	if not ____exports.isValidWorkspacePath(relative) then -- 322
		return nil -- 325
	end -- 325
	if not ____exports.isDoraDocFileInScope(docType, relative) then -- 325
		return nil -- 326
	end -- 326
	local root = ____exports.getDoraDocResultBaseRoot(docType, docLanguage) -- 327
	local candidate = Path(root, relative) -- 328
	local checked = Path:getRelative(candidate, root) -- 329
	if checked == ".." or __TS__StringStartsWith(checked, "../") or __TS__StringStartsWith(checked, "..\\") then -- 329
		return nil -- 330
	end -- 330
	if Content:exist(candidate) and not Content:isdir(candidate) then -- 330
		return candidate -- 332
	end -- 332
	return nil -- 334
end -- 294
local function resolveAgentSkillFilePath(workDir, path) -- 337
	if not __TS__StringStartsWith(path, AGENT_SKILL_PREFIX) then -- 337
		return nil -- 338
	end -- 338
	local namespaced = table.concat( -- 339
		__TS__StringSplit( -- 339
			__TS__StringSlice(path, #AGENT_SKILL_PREFIX), -- 339
			"\\" -- 339
		), -- 339
		"/" -- 339
	) -- 339
	local root = "" -- 340
	local relative = "" -- 341
	if __TS__StringStartsWith(namespaced, "builtin/") then -- 341
		root = Path(Content.assetPath, "Doc", "skills") -- 343
		relative = __TS__StringSlice(namespaced, #"builtin/") -- 344
	elseif __TS__StringStartsWith(namespaced, "user/") then -- 344
		root = Path(Content.writablePath, ".agent", "skills") -- 346
		relative = __TS__StringSlice(namespaced, #"user/") -- 347
	elseif __TS__StringStartsWith(namespaced, "project/") then -- 347
		root = Path(workDir, ".agent", "skills") -- 349
		relative = __TS__StringSlice(namespaced, #"project/") -- 350
	else -- 350
		return nil -- 352
	end -- 352
	if not ____exports.isValidWorkspacePath(relative) or relative == "." then -- 352
		return nil -- 354
	end -- 354
	local candidate = Path(root, relative) -- 355
	local checked = Path:getRelative(candidate, root) -- 356
	if checked == ".." or __TS__StringStartsWith(checked, "../") or __TS__StringStartsWith(checked, "..\\") then -- 356
		return nil -- 357
	end -- 357
	if not Content:exist(candidate) or Content:isdir(candidate) then -- 357
		return nil -- 358
	end -- 358
	return candidate -- 359
end -- 337
function ____exports.resolveAgentContentVirtualPath(workDir, path, docLanguage) -- 363
	if docLanguage == nil then -- 363
		docLanguage = "en" -- 363
	end -- 363
	if __TS__StringStartsWith(path, ____exports.AGENT_DORA_DOC_PREFIX) then -- 363
		return resolveAgentDoraDocFilePath(path, docLanguage) -- 365
	end -- 365
	if __TS__StringStartsWith(path, AGENT_SKILL_PREFIX) then -- 365
		return resolveAgentSkillFilePath(workDir, path) -- 367
	end -- 367
	if isEngineLogFilePath(path) then -- 367
		if getEngineLogText() == nil then -- 367
			return nil -- 369
		end -- 369
		return Path(Content.writablePath, ____exports.ENGINE_LOG_DOWNLOAD_DIR, ENGINE_LOG_FILE) -- 370
	end -- 370
	return nil -- 372
end -- 363
function ____exports.isAgentContentVirtualPath(path) -- 375
	return __TS__StringStartsWith(path, ____exports.AGENT_DORA_DOC_PREFIX) or __TS__StringStartsWith(path, AGENT_SKILL_PREFIX) or isEngineLogFilePath(path) -- 376
end -- 375
function ____exports.ensureDirPath(dir) -- 379
	if dir == "." or dir == "" then -- 379
		return true -- 380
	end -- 380
	if Content:exist(dir) then -- 380
		return Content:isdir(dir) -- 381
	end -- 381
	local parent = Path:getPath(dir) -- 382
	if parent ~= dir and parent ~= "." and parent ~= "" then -- 382
		if not ____exports.ensureDirPath(parent) then -- 382
			return false -- 384
		end -- 384
	end -- 384
	return Content:mkdir(dir) -- 386
end -- 379
function ____exports.ensureDirForFile(path) -- 389
	local dir = Path:getPath(path) -- 390
	return ____exports.ensureDirPath(dir) -- 391
end -- 389
function ____exports.getFileState(path) -- 394
	local exists = Content:exist(path) -- 395
	if not exists then -- 395
		return {exists = false, content = "", bytes = 0} -- 397
	end -- 397
	if Content:isdir(path) then -- 397
		return {exists = true, content = "", bytes = 0, isDirectory = true} -- 404
	end -- 404
	local content = Content:load(path) -- 411
	if type(content) ~= "string" then -- 411
		return {exists = true, content = "", bytes = 0} -- 413
	end -- 413
	return {exists = true, content = content, bytes = #content} -- 419
end -- 394
function ____exports.inspectReadableFile(path) -- 426
	do -- 426
		local function ____catch(e) -- 426
			Log( -- 448
				"Warn", -- 448
				(("[Agent.Tools] Content.getAttr failed for " .. path) .. ": ") .. tostring(e) -- 448
			) -- 448
			return true, {success = true} -- 449
		end -- 449
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 449
			local size, isBinary = Content:getAttr(path) -- 428
			if size == nil then -- 428
				return true, {success = false, message = "failed to read file"} -- 430
			end -- 430
			if isBinary then -- 430
				return true, { -- 436
					success = false, -- 437
					message = "file is binary and cannot be previewed by read_file" .. (type(size) == "number" and (" (" .. tostring(size)) .. " bytes)" or ""), -- 438
					size = type(size) == "number" and size or nil, -- 439
					isBinary = true -- 440
				} -- 440
			end -- 440
			return true, { -- 443
				success = true, -- 444
				size = type(size) == "number" and size or nil -- 445
			} -- 445
		end) -- 445
		if not ____try then -- 445
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 445
		end -- 445
		if ____hasReturned then -- 445
			return ____returnValue -- 427
		end -- 427
	end -- 427
end -- 426
local function readEngineLogFile(path) -- 457
	if not isEngineLogFilePath(path) then -- 457
		return nil -- 458
	end -- 458
	local content = getEngineLogText() -- 459
	if content == nil then -- 459
		return {success = false, message = "failed to read engine logs"} -- 461
	end -- 461
	return {success = true, content = content, size = #content} -- 463
end -- 457
local function readTextOrBinaryMetadata(fullPath) -- 466
	local attr = ____exports.inspectReadableFile(fullPath) -- 467
	if not attr.success then -- 467
		if attr.isBinary and attr.size ~= nil then -- 467
			return __TS__ObjectAssign( -- 470
				{}, -- 470
				attr, -- 470
				readBinaryResourceMetadata(fullPath, attr.size) -- 470
			) -- 470
		end -- 470
		return attr -- 472
	end -- 472
	return { -- 474
		success = true, -- 474
		content = Content:load(fullPath), -- 474
		size = attr.size -- 474
	} -- 474
end -- 466
local function readWorkspaceFile(workDir, path, docLanguage) -- 477
	local engineLog = readEngineLogFile(path) -- 478
	if engineLog then -- 478
		return engineLog -- 479
	end -- 479
	local ____temp_0 -- 480
	if path == "" then -- 480
		____temp_0 = nil -- 480
	else -- 480
		____temp_0 = ____exports.resolveWorkspaceSearchPath(workDir, path) -- 480
	end -- 480
	local fullPath = ____temp_0 -- 480
	if fullPath and Content:exist(fullPath) and not Content:isdir(fullPath) then -- 480
		return readTextOrBinaryMetadata(fullPath) -- 482
	end -- 482
	local docPath = resolveAgentDoraDocFilePath(path, docLanguage) -- 484
	if docPath then -- 484
		return readTextOrBinaryMetadata(docPath) -- 486
	end -- 486
	local skillPath = resolveAgentSkillFilePath(workDir, path) -- 488
	if skillPath then -- 488
		return readTextOrBinaryMetadata(skillPath) -- 490
	end -- 490
	if not fullPath then -- 490
		return {success = false, message = ____exports.WORKSPACE_PATH_ERROR} -- 492
	end -- 492
	return {success = false, message = "file not found"} -- 493
end -- 477
function ____exports.readFileRaw(workDir, path, docLanguage) -- 496
	return readWorkspaceFile(workDir, path, docLanguage) -- 497
end -- 496
function ____exports.inspectWorkspaceTextTarget(workDir, path) -- 500
	local fullPath = ____exports.resolveWorkspaceFilePath(workDir, path) -- 501
	if not fullPath then -- 501
		return {success = false, message = ____exports.WORKSPACE_PATH_ERROR} -- 502
	end -- 502
	if not Content:exist(fullPath) then -- 502
		return {success = true, exists = false, content = ""} -- 503
	end -- 503
	if Content:isdir(fullPath) then -- 503
		return {success = false, message = "target is a directory"} -- 504
	end -- 504
	local attr = ____exports.inspectReadableFile(fullPath) -- 505
	if not attr.success then -- 505
		return {success = false, message = attr.message} -- 506
	end -- 506
	return { -- 507
		success = true, -- 507
		exists = true, -- 507
		content = Content:load(fullPath) -- 507
	} -- 507
end -- 500
function ____exports.getLogs(req) -- 522
	local text = getEngineLogText() -- 523
	if text == nil then -- 523
		return {success = false, message = "failed to read engine logs"} -- 525
	end -- 525
	local tailLines = math.max( -- 527
		1, -- 527
		math.floor(req and req.tailLines or 200) -- 527
	) -- 527
	local allLines = __TS__StringSplit(text, "\n") -- 528
	local logs = __TS__ArraySlice( -- 529
		allLines, -- 529
		math.max(0, #allLines - tailLines) -- 529
	) -- 529
	return req and req.joinText and ({ -- 530
		success = true, -- 530
		logs = logs, -- 530
		text = table.concat(logs, "\n") -- 530
	}) or ({success = true, logs = logs}) -- 530
end -- 522
function ____exports.listFiles(req) -- 533
	local root = req.path or "" -- 539
	local searchRoot = ____exports.resolveWorkspaceSearchPath(req.workDir, root) -- 540
	if searchRoot == nil then -- 540
		return {success = false, message = ____exports.WORKSPACE_PATH_ERROR} -- 542
	end -- 542
	do -- 542
		local function ____catch(e) -- 542
			return true, { -- 560
				success = false, -- 560
				message = tostring(e) -- 560
			} -- 560
		end -- 560
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 560
			local userGlobs = req.globs ~= nil and #req.globs > 0 and req.globs or ({"**"}) -- 545
			local globs = ____exports.ensureSafeSearchGlobs(userGlobs) -- 546
			local files = Content:glob(searchRoot, globs, req.preferSourceVariants == false and ({}) or extensionLevels, false) -- 547
			files = toWorkspaceRelativeFileList(req.workDir, files) -- 548
			local totalEntries = #files -- 549
			local maxEntries = math.max( -- 550
				1, -- 550
				math.floor(req.maxEntries or 200) -- 550
			) -- 550
			local truncated = totalEntries > maxEntries -- 551
			return true, { -- 552
				success = true, -- 553
				files = truncated and __TS__ArraySlice(files, 0, maxEntries) or files, -- 554
				totalEntries = totalEntries, -- 555
				truncated = truncated, -- 556
				maxEntries = maxEntries -- 557
			} -- 557
		end) -- 557
		if not ____try then -- 557
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 557
		end -- 557
		if ____hasReturned then -- 557
			return ____returnValue -- 544
		end -- 544
	end -- 544
end -- 533
local function formatReadSlice(content, startLine, endLine) -- 564
	local lines = __TS__StringSplit(content, "\n") -- 569
	local totalLines = #lines -- 570
	if totalLines == 0 then -- 570
		return { -- 572
			success = true, -- 573
			content = "", -- 574
			totalLines = 0, -- 575
			startLine = 1, -- 576
			endLine = 0, -- 577
			truncated = false -- 578
		} -- 578
	end -- 578
	local rawStart = math.floor(startLine) -- 581
	local ____temp_5 -- 582
	if endLine == nil then -- 582
		____temp_5 = nil -- 582
	else -- 582
		____temp_5 = math.floor(endLine) -- 582
	end -- 582
	local rawEnd = ____temp_5 -- 582
	if rawStart == 0 then -- 582
		return {success = false, message = "startLine cannot be 0"} -- 584
	end -- 584
	if rawEnd == 0 then -- 584
		return {success = false, message = "endLine cannot be 0"} -- 587
	end -- 587
	local start = rawStart > 0 and rawStart or math.max(1, totalLines + rawStart + 1) -- 589
	if start > totalLines then -- 589
		return { -- 593
			success = false, -- 593
			message = (("startLine " .. tostring(start)) .. " exceeds file length ") .. tostring(totalLines) -- 593
		} -- 593
	end -- 593
	local ____end = math.min( -- 595
		totalLines, -- 596
		rawEnd == nil and start + AgentConfig.AGENT_LIMITS.readFileDefaultLimit - 1 or (rawEnd > 0 and rawEnd or math.max(1, totalLines + rawEnd + 1)) -- 597
	) -- 597
	if ____end < start then -- 597
		return { -- 604
			success = false, -- 605
			message = (("resolved endLine " .. tostring(____end)) .. " is before startLine ") .. tostring(start) -- 606
		} -- 606
	end -- 606
	local slice = {} -- 609
	do -- 609
		local i = start -- 610
		while i <= ____end do -- 610
			slice[#slice + 1] = lines[i] -- 611
			i = i + 1 -- 610
		end -- 610
	end -- 610
	local truncated = start > 1 or ____end < totalLines -- 613
	local hint = ____end < totalLines and ((((((("(Showing lines " .. tostring(start)) .. "-") .. tostring(____end)) .. " of ") .. tostring(totalLines)) .. ". Use startLine=") .. tostring(____end + 1)) .. " to continue.)" or (truncated and ((((("(Showing lines " .. tostring(start)) .. "-") .. tostring(____end)) .. " of ") .. tostring(totalLines)) .. ".)" or ("(End of file - " .. tostring(totalLines)) .. " lines total)") -- 614
	local body = table.concat(slice, "\n") -- 619
	local output = body == "" and hint or (body .. "\n\n") .. hint -- 620
	return { -- 621
		success = true, -- 622
		content = output, -- 623
		totalLines = totalLines, -- 624
		startLine = start, -- 625
		endLine = ____end, -- 626
		truncated = truncated -- 627
	} -- 627
end -- 564
function ____exports.readFile(workDir, path, startLine, endLine, docLanguage) -- 631
	local fallback = ____exports.readFileRaw(workDir, path, docLanguage) -- 638
	if not fallback.success or fallback.content == nil then -- 638
		return fallback -- 639
	end -- 639
	local resolvedStartLine = startLine or 1 -- 640
	return formatReadSlice(fallback.content, resolvedStartLine, endLine) -- 641
end -- 631
____exports.codeExtensions = { -- 648
	".lua", -- 648
	".tl", -- 648
	".yue", -- 648
	".ts", -- 648
	".tsx", -- 648
	".xml", -- 648
	".md", -- 648
	".yarn", -- 648
	".wa", -- 648
	".mod", -- 648
	".gd", -- 648
	".tscn", -- 648
	".tres", -- 648
	".gdshader", -- 648
	".gdshaderinc", -- 648
	".godot" -- 648
} -- 648
extensionLevels = { -- 649
	vs = 2, -- 650
	bl = 2, -- 651
	ts = 1, -- 652
	tsx = 1, -- 653
	tl = 1, -- 654
	yue = 1, -- 655
	xml = 1, -- 656
	lua = 0 -- 657
} -- 657
function ____exports.splitSearchPatterns(pattern) -- 674
	local trimmed = __TS__StringTrim(pattern or "") -- 675
	if trimmed == "" then -- 675
		return {} -- 676
	end -- 676
	local out = {} -- 677
	local seen = __TS__New(Set) -- 678
	for p0 in string.gmatch(trimmed, "([^|]+)") do -- 679
		local p = __TS__StringTrim(tostring(p0)) -- 680
		if p ~= "" and not seen:has(p) then -- 680
			seen:add(p) -- 682
			out[#out + 1] = p -- 683
		end -- 683
	end -- 683
	return out -- 686
end -- 674
function ____exports.splitWhitespaceSearchPatterns(pattern) -- 689
	local out = {} -- 690
	local seen = __TS__New(Set) -- 691
	for p0 in string.gmatch(pattern, "(%S+)") do -- 692
		local p = __TS__StringTrim(tostring(p0)) -- 693
		local key = string.lower(p) -- 694
		if p ~= "" and not seen:has(key) then -- 694
			seen:add(key) -- 696
			out[#out + 1] = p -- 697
		end -- 697
	end -- 697
	return out -- 700
end -- 689
local function mergeSearchFileResultsUnique(resultsList, workDir) -- 703
	local merged = {} -- 704
	local allowed = __TS__New(Map) -- 706
	local seen = __TS__New(Set) -- 707
	do -- 707
		local i = 0 -- 708
		while i < #resultsList do -- 708
			local list = resultsList[i + 1] -- 709
			do -- 709
				local j = 0 -- 710
				while j < #list do -- 710
					do -- 710
						local row = list[j + 1] -- 711
						if workDir ~= nil then -- 711
							if not allowed:has(row.file) then -- 711
								allowed:set( -- 713
									row.file, -- 713
									Path:resolveWithin(row.file, workDir) ~= "" -- 713
								) -- 713
							end -- 713
							if not allowed:get(row.file) then -- 713
								goto __continue154 -- 714
							end -- 714
						end -- 714
						local key = (((((row.file .. ":") .. tostring(row.pos)) .. ":") .. tostring(row.line)) .. ":") .. tostring(row.column) -- 716
						if seen:has(key) then -- 716
							goto __continue154 -- 717
						end -- 717
						seen:add(key) -- 718
						merged[#merged + 1] = list[j + 1] -- 719
					end -- 719
					::__continue154:: -- 719
					j = j + 1 -- 710
				end -- 710
			end -- 710
			i = i + 1 -- 708
		end -- 708
	end -- 708
	return merged -- 722
end -- 703
local function buildGroupedSearchResults(results) -- 725
	local order = {} -- 730
	local grouped = __TS__New(Map) -- 731
	do -- 731
		local i = 0 -- 736
		while i < #results do -- 736
			local row = results[i + 1] -- 737
			local file = row.file -- 738
			local key = file ~= "" and file or ("(unknown:" .. tostring(i)) .. ")" -- 739
			local bucket = grouped:get(key) -- 740
			if not bucket then -- 740
				bucket = {file = file ~= "" and file or "(unknown)", totalMatches = 0, matches = {}} -- 742
				grouped:set(key, bucket) -- 743
				order[#order + 1] = key -- 744
			end -- 744
			bucket.totalMatches = bucket.totalMatches + 1 -- 746
			local ____bucket_matches_6 = bucket.matches -- 746
			____bucket_matches_6[#____bucket_matches_6 + 1] = results[i + 1] -- 747
			i = i + 1 -- 736
		end -- 736
	end -- 736
	local out = {} -- 749
	do -- 749
		local i = 0 -- 754
		while i < #order do -- 754
			local bucket = grouped:get(order[i + 1]) -- 755
			if bucket then -- 755
				out[#out + 1] = bucket -- 756
			end -- 756
			i = i + 1 -- 754
		end -- 754
	end -- 754
	return out -- 758
end -- 725
function ____exports.searchFiles(req) -- 761
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 761
		local requestedPath = __TS__StringTrim(req.path or "") -- 775
		local isVirtualDoc = __TS__StringStartsWith(requestedPath, ____exports.AGENT_DORA_DOC_PREFIX) -- 776
		local ____isVirtualDoc_7 -- 777
		if isVirtualDoc then -- 777
			____isVirtualDoc_7 = resolveAgentDoraDocFilePath(requestedPath, req.docLanguage or "en") -- 778
		else -- 778
			____isVirtualDoc_7 = nil -- 779
		end -- 779
		local virtualDocPath = ____isVirtualDoc_7 -- 777
		if isVirtualDoc and virtualDocPath == nil then -- 777
			return ____awaiter_resolve(nil, {success = false, message = "virtual document not found or outside its documentation scope"}) -- 777
		end -- 777
		local resolvedPath = virtualDocPath or ____exports.resolveWorkspaceSearchPath(req.workDir, requestedPath) -- 783
		if resolvedPath == nil then -- 783
			return ____awaiter_resolve(nil, {success = false, message = ____exports.WORKSPACE_PATH_ERROR}) -- 783
		end -- 783
		local searchIsSingleFile = Content:exist(resolvedPath) and not Content:isdir(resolvedPath) -- 787
		local searchRoot = searchIsSingleFile and Path:getPath(resolvedPath) or resolvedPath -- 788
		if searchRoot == "" then -- 788
			return ____awaiter_resolve(nil, {success = false, message = ____exports.WORKSPACE_PATH_ERROR}) -- 788
		end -- 788
		if req.pattern == "" or __TS__StringTrim(req.pattern) == "" then -- 788
			return ____awaiter_resolve(nil, {success = false, message = "empty pattern"}) -- 788
		end -- 788
		local patterns = ____exports.splitSearchPatterns(req.pattern) -- 795
		if #patterns == 0 then -- 795
			return ____awaiter_resolve(nil, {success = false, message = "empty pattern"}) -- 795
		end -- 795
		return ____awaiter_resolve( -- 795
			nil, -- 795
			__TS__New( -- 799
				__TS__Promise, -- 799
				function(____, resolve) -- 799
					Director.systemScheduler:schedule(once(function() -- 800
						do -- 800
							local function ____catch(e) -- 800
								resolve( -- 844
									nil, -- 844
									{ -- 844
										success = false, -- 844
										message = tostring(e) -- 844
									} -- 844
								) -- 844
							end -- 844
							local ____try, ____hasReturned = pcall(function() -- 844
								local searchGlobs = searchIsSingleFile and ({Path:getFilename(resolvedPath)}) or ____exports.ensureSafeSearchGlobs(req.globs or ({"**"})) -- 802
								local allResults = {} -- 805
								do -- 805
									local i = 0 -- 806
									while i < #patterns do -- 806
										local ____Content_12 = Content -- 807
										local ____Content_searchFilesAsync_13 = Content.searchFilesAsync -- 807
										local ____patterns_index_11 = patterns[i + 1] -- 812
										local ____req_useRegex_8 = req.useRegex -- 813
										if ____req_useRegex_8 == nil then -- 813
											____req_useRegex_8 = false -- 813
										end -- 813
										local ____req_caseSensitive_9 = req.caseSensitive -- 814
										if ____req_caseSensitive_9 == nil then -- 814
											____req_caseSensitive_9 = false -- 814
										end -- 814
										local ____req_includeContent_10 = req.includeContent -- 815
										if ____req_includeContent_10 == nil then -- 815
											____req_includeContent_10 = true -- 815
										end -- 815
										allResults[#allResults + 1] = ____Content_searchFilesAsync_13( -- 807
											____Content_12, -- 807
											searchRoot, -- 808
											____exports.codeExtensions, -- 808
											extensionLevels, -- 810
											searchGlobs, -- 811
											____patterns_index_11, -- 812
											____req_useRegex_8, -- 813
											____req_caseSensitive_9, -- 814
											____req_includeContent_10, -- 815
											req.contentWindow or 120 -- 816
										) -- 816
										i = i + 1 -- 806
									end -- 806
								end -- 806
								local ____mergeSearchFileResultsUnique_15 = mergeSearchFileResultsUnique -- 819
								local ____isVirtualDoc_14 -- 819
								if isVirtualDoc then -- 819
									____isVirtualDoc_14 = nil -- 819
								else -- 819
									____isVirtualDoc_14 = req.workDir -- 819
								end -- 819
								local results = ____mergeSearchFileResultsUnique_15(allResults, ____isVirtualDoc_14) -- 819
								local totalResults = #results -- 820
								local limit = math.max( -- 821
									1, -- 821
									math.floor(req.limit or 20) -- 821
								) -- 821
								local offset = math.max( -- 822
									0, -- 822
									math.floor(req.offset or 0) -- 822
								) -- 822
								local paged = offset >= totalResults and ({}) or __TS__ArraySlice(results, offset, offset + limit) -- 823
								local nextOffset = offset + #paged -- 824
								local hasMore = nextOffset < totalResults -- 825
								local truncated = offset > 0 or hasMore -- 826
								local relativeResults = virtualDocPath and __TS__ArrayMap( -- 827
									paged, -- 828
									function(____, row) return __TS__ObjectAssign({}, row, {file = requestedPath}) end -- 828
								) or toWorkspaceRelativeSearchResults(req.workDir, paged) -- 828
								local groupByFile = req.groupByFile == true -- 830
								resolve( -- 831
									nil, -- 831
									{ -- 831
										success = true, -- 832
										results = relativeResults, -- 833
										groupedResults = groupByFile and buildGroupedSearchResults(relativeResults) or nil, -- 834
										totalResults = totalResults, -- 835
										truncated = truncated, -- 836
										limit = limit, -- 837
										offset = offset, -- 838
										nextOffset = nextOffset, -- 839
										hasMore = hasMore, -- 840
										groupByFile = groupByFile -- 841
									} -- 841
								) -- 841
							end) -- 841
							if not ____try then -- 841
								____catch(____hasReturned) -- 841
							end -- 841
						end -- 841
					end)) -- 800
				end -- 799
			) -- 799
		) -- 799
	end) -- 799
end -- 761
return ____exports -- 761