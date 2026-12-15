-- [ts]: init.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery -- 1
local __TS__ArraySplice = ____lualib.__TS__ArraySplice -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Cache = ____Dora.Cache -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local json = ____Dora.json -- 2
local thread = ____Dora.thread -- 2
local wait = ____Dora.wait -- 2
local sleep = ____Dora.sleep -- 2
local folder = Path(Content.writablePath, "cache-diagnostics-test") -- 5
Content:mkdir(folder) -- 6
local resultPath = Path(folder, "result.json") -- 7
local checks = {} -- 8
local finished = false -- 9
Content:save(resultPath, "{\"status\":\"running\"}") -- 10
local function saveResult(value) -- 12
	local text, encodeError = json.encode(value) -- 13
	assert(text ~= nil, encodeError) -- 14
	Content:save(resultPath, text) -- 15
end -- 12
local function check(value, message) -- 18
	if not value then -- 18
		finished = true -- 20
		saveResult({status = "failed", message = message, checks = checks}) -- 21
		error(message) -- 22
	end -- 22
	checks[#checks + 1] = message -- 24
end -- 18
local function hasTextureCause(diagnostic, read) -- 27
	local prefix = "[TEXTURE_LOAD_FAILED/load] " -- 28
	if diagnostic == nil or not __TS__StringStartsWith(diagnostic, prefix) then -- 28
		return false -- 29
	end -- 29
	local cause = read and " | caused by [RESOURCE_READ_FAILED/read] " or " | caused by [IMAGE_DECODE_FAILED/decode] " -- 30
	local start = string.find(diagnostic, cause, #prefix + 1, true) -- 31
	return start ~= nil and start > #prefix + 1 and #diagnostic >= start + #cause -- 32
end -- 27
local good = Path(folder, "good.png") -- 35
local bad = Path(folder, "bad.png") -- 36
local missing = Path(folder, "missing.png") -- 37
local empty = Path(folder, "empty.png") -- 38
local unsupported = Path(folder, "unsupported.\"diagnostic") -- 39
local missingAudio = Path(folder, "missing.wav") -- 40
for ____, file in ipairs({good, bad, missing, empty}) do -- 41
	Cache:unload(file) -- 41
end -- 41
if Content:exist(missing) then -- 41
	Content:remove(missing) -- 42
end -- 42
check(not (Cache.loadAsyncDetailed ~= nil) and not (Cache.loadBatchAsync ~= nil), "old detailed and batch methods are absent") -- 43
check( -- 44
	Content:save( -- 44
		good, -- 44
		Content:load("Image/logo.png") -- 44
	), -- 44
	"prepare valid image" -- 44
) -- 44
check( -- 45
	Content:save(bad, "This is not a PNG image"), -- 45
	"prepare corrupt image" -- 45
) -- 45
check( -- 46
	Content:save(empty, ""), -- 46
	"prepare empty image" -- 46
) -- 46
local diagnosticsByPath = {} -- 48
local completed = 0 -- 49
local files = { -- 50
	good, -- 50
	bad, -- 50
	missing, -- 50
	empty, -- 50
	unsupported, -- 50
	missingAudio -- 50
} -- 50
for ____, file in ipairs(files) do -- 51
	thread(function() -- 52
		local callbacks = 0 -- 53
		local success = Cache:loadAsync( -- 54
			file, -- 54
			function(progress, resourcePath, diagnostic) -- 54
				callbacks = callbacks + 1 -- 55
				check(progress == 1 and resourcePath == file, "single-request progress identity for " .. file) -- 56
				local ____check_1 = check -- 57
				local ____temp_0 -- 57
				if file == good then -- 57
					____temp_0 = diagnostic == nil -- 57
				else -- 57
					____temp_0 = type(diagnostic) == "string" -- 57
				end -- 57
				____check_1(____temp_0, "single-request diagnostic for " .. file) -- 57
				diagnosticsByPath[resourcePath] = diagnostic -- 59
			end -- 54
		) -- 54
		check(callbacks == 1 and success == (file == good), "one completion and a matching boolean result for " .. file) -- 61
		completed = completed + 1 -- 62
	end) -- 52
end -- 52
thread(function() -- 66
	wait(function() return completed == #files end) -- 67
	check(diagnosticsByPath[good] == nil, "success has no diagnostic") -- 68
	for ____, file in ipairs({bad, missing, empty}) do -- 69
		check( -- 70
			hasTextureCause(diagnosticsByPath[file], file == missing), -- 70
			"texture diagnostic includes root and cause messages for " .. file -- 70
		) -- 70
	end -- 70
	local unsupportedDiagnostic = diagnosticsByPath[unsupported] -- 72
	local ____check_4 = check -- 73
	local ____opt_2 = unsupportedDiagnostic -- 73
	____check_4( -- 73
		(____opt_2 and __TS__StringStartsWith(unsupportedDiagnostic, "[UNSUPPORTED_RESOURCE_TYPE/dispatch] ")) == true and not __TS__StringIncludes(unsupportedDiagnostic, " | caused by "), -- 73
		"unsupported diagnostic identifies dispatch and omits absent cause" -- 74
	) -- 74
	local ____check_7 = check -- 75
	local ____opt_5 = diagnosticsByPath[missingAudio] -- 75
	____check_7( -- 75
		(____opt_5 and __TS__StringStartsWith(diagnosticsByPath[missingAudio], "[RESOURCE_LOAD_FAILED/load] ")) == true, -- 75
		"other loaders retain generic failure" -- 75
	) -- 75
	local batchFiles = { -- 77
		good, -- 77
		missing, -- 77
		good, -- 77
		bad, -- 77
		good -- 77
	} -- 77
	local batchCounts = {} -- 78
	local batchDiagnostics = {} -- 79
	local progress = {} -- 80
	local batchSuccess = Cache:loadAsync( -- 81
		batchFiles, -- 81
		function(value, resourcePath, diagnostic) -- 81
			check( -- 82
				__TS__ArrayIncludes(batchFiles, resourcePath), -- 82
				"batch callback retains input path " .. resourcePath -- 82
			) -- 82
			batchCounts[resourcePath] = (batchCounts[resourcePath] or 0) + 1 -- 83
			batchDiagnostics[resourcePath] = diagnostic -- 84
			progress[#progress + 1] = value -- 85
			if resourcePath == good then -- 85
				check(diagnostic == nil, "cached successful input has no diagnostic") -- 87
			else -- 87
				check( -- 89
					hasTextureCause(diagnostic, resourcePath == missing), -- 89
					"batch texture diagnostic retains the cause for " .. resourcePath -- 89
				) -- 89
			end -- 89
		end -- 81
	) -- 81
	check(batchSuccess == false, "batch returns aggregate failure") -- 92
	check(batchCounts[good] == 3 and batchCounts[missing] == 1 and batchCounts[bad] == 1, "batch reports every request, including duplicate successful paths") -- 93
	check( -- 95
		#progress == 5 and __TS__ArrayEvery( -- 95
			progress, -- 95
			function(____, value, i) return value == (i + 1) / 5 end -- 95
		), -- 95
		"batch progress includes failures and reaches one" -- 95
	) -- 95
	local emptyFrame = App.frame -- 97
	local emptyProgress = 0 -- 98
	check( -- 99
		Cache:loadAsync( -- 99
			{}, -- 99
			function() -- 99
				emptyProgress = emptyProgress + 1 -- 99
			end -- 99
		) == true and emptyProgress == 0, -- 99
		"empty batch succeeds without progress" -- 99
	) -- 99
	check(App.frame == emptyFrame, "empty batch with a callback returns without yielding a frame") -- 100
	check( -- 101
		Cache:loadAsync({}) == true, -- 101
		"empty batch without a callback succeeds" -- 101
	) -- 101
	if App.platform == "Web" then -- 101
		local frames = {} -- 104
		local startFrame = App.frame -- 105
		local cachedSuccess = Cache:loadAsync( -- 106
			{good, good, good}, -- 106
			function(value, resourcePath, diagnostic) -- 106
				check(resourcePath == good and diagnostic == nil and value == (#frames + 1) / 3, "Web cached request reports its path and completion fraction") -- 107
				frames[#frames + 1] = App.frame -- 109
			end -- 106
		) -- 106
		check(cachedSuccess, "Web cached batch succeeds") -- 111
		check( -- 112
			#frames == 3 and __TS__ArrayEvery( -- 112
				frames, -- 112
				function(____, frame, i) return frame > (i == 0 and startFrame or frames[i]) end -- 112
			), -- 112
			"Web yields a frame between cached imports" -- 112
		) -- 112
	end -- 112
	local failed = 0 -- 115
	local failureBatchSuccess = Cache:loadAsync( -- 116
		{missing, unsupported, bad}, -- 116
		function(_value, _resourcePath, diagnostic) -- 116
			if diagnostic ~= nil then -- 116
				failed = failed + 1 -- 117
			end -- 117
		end -- 116
	) -- 116
	check(not failureBatchSuccess and failed == 3, "all failures report diagnostics and aggregate failure") -- 119
	local mixedPaths = {} -- 120
	Cache:loadAsync( -- 121
		{missing, unsupported, good}, -- 121
		function(_value, resourcePath, diagnostic) -- 121
			mixedPaths[#mixedPaths + 1] = resourcePath -- 122
			if resourcePath == unsupported then -- 122
				check(diagnostic == unsupportedDiagnostic, "batch dispatch diagnostic matches the single request") -- 123
			end -- 123
		end -- 121
	) -- 121
	check( -- 125
		#mixedPaths == 3 and __TS__ArrayIncludes(mixedPaths, missing) and __TS__ArrayIncludes(mixedPaths, unsupported) and __TS__ArrayIncludes(mixedPaths, good), -- 125
		"immediate callbacks preserve path identity alongside pending reads" -- 126
	) -- 126
	if App.platform == "Web" then -- 126
		check(mixedPaths[1] == missing and mixedPaths[2] == unsupported and mixedPaths[3] == good, "Web completes requests in input order") -- 128
	end -- 128
	local duplicateFailures = 0 -- 131
	local duplicateFailureSuccess = Cache:loadAsync( -- 132
		{bad, bad}, -- 132
		function(_value, resourcePath, diagnostic) -- 132
			check( -- 133
				resourcePath == bad and hasTextureCause(diagnostic, false), -- 133
				"duplicate failure retains its path and decode diagnostic" -- 133
			) -- 133
			duplicateFailures = duplicateFailures + 1 -- 134
		end -- 132
	) -- 132
	check(not duplicateFailureSuccess and duplicateFailures == 2, "duplicate failing paths each report completion") -- 136
	local mutableFiles = {good, missing, good} -- 138
	local snapshotCounts = {} -- 139
	local snapshotSuccess = Cache:loadAsync( -- 140
		mutableFiles, -- 140
		function(value, resourcePath, diagnostic) -- 140
			snapshotCounts[resourcePath] = (snapshotCounts[resourcePath] or 0) + 1 -- 141
			local ____check_9 = check -- 142
			local ____temp_8 -- 142
			if resourcePath == missing then -- 142
				____temp_8 = hasTextureCause(diagnostic, true) -- 142
			else -- 142
				____temp_8 = resourcePath == good and diagnostic == nil -- 142
			end -- 142
			____check_9(____temp_8, "mutating the input preserves the original path and diagnostic") -- 142
			if value == 1 / 3 then -- 142
				__TS__ArraySplice(mutableFiles, 1, 1) -- 144
			end -- 144
		end -- 140
	) -- 140
	check(not snapshotSuccess and snapshotCounts[good] == 2 and snapshotCounts[missing] == 1, "loading keeps the original inputs when progress mutates the caller's array") -- 146
	local legacyProgress = {} -- 149
	local legacyResult = Cache:loadAsync( -- 150
		{good, missing}, -- 150
		function(value) -- 150
			local ____temp_10 = #legacyProgress + 1 -- 150
			legacyProgress[____temp_10] = value -- 150
			return ____temp_10 -- 150
		end -- 150
	) -- 150
	check(legacyResult == false and #legacyProgress == 2 and legacyProgress[1] == 0.5 and legacyProgress[2] == 1, "one-argument progress callback retains boolean result and completion progress") -- 151
	local savedSingleDiagnostic = diagnosticsByPath[bad] -- 154
	local savedBatchDiagnostic = batchDiagnostics[bad] -- 155
	check( -- 156
		Content:save( -- 156
			bad, -- 156
			Content:load("Image/logo.png") -- 156
		), -- 156
		"replace corrupt image for retry" -- 156
	) -- 156
	local retryCallbacks = 0 -- 157
	local retrySuccess = Cache:loadAsync( -- 158
		bad, -- 158
		function(value, resourcePath, diagnostic) -- 158
			check(value == 1 and resourcePath == bad and diagnostic == nil, "successful retry has no diagnostic") -- 159
			retryCallbacks = retryCallbacks + 1 -- 160
		end -- 158
	) -- 158
	check(retrySuccess and retryCallbacks == 1, "retry returns success and reports one completion") -- 162
	check( -- 163
		diagnosticsByPath[bad] == savedSingleDiagnostic and hasTextureCause(savedSingleDiagnostic, false) and batchDiagnostics[bad] == savedBatchDiagnostic and hasTextureCause(savedBatchDiagnostic, false), -- 163
		"single and batch diagnostic text survives a later retry" -- 165
	) -- 165
	local cachedCallbacks = 0 -- 167
	local cachedStart = App.frame -- 168
	local cachedSuccess = Cache:loadAsync( -- 169
		bad, -- 169
		function(value, resourcePath, diagnostic) -- 169
			check(value == 1 and resourcePath == bad and diagnostic == nil, "cache hit reports successful completion without a diagnostic") -- 170
			local ____check_12 = check -- 171
			local ____temp_11 -- 171
			if App.platform == "Web" then -- 171
				____temp_11 = App.frame > cachedStart -- 171
			else -- 171
				____temp_11 = App.frame == cachedStart -- 171
			end -- 171
			____check_12(____temp_11, "cache hit yields on Web and may complete immediately on native") -- 171
			cachedCallbacks = cachedCallbacks + 1 -- 173
		end -- 169
	) -- 169
	check(cachedSuccess and cachedCallbacks == 1, "cache hit returns success and reports one completion") -- 175
	check( -- 176
		Cache:loadAsync(good), -- 176
		"single request succeeds without a progress callback" -- 176
	) -- 176
	check( -- 177
		not Cache:loadAsync(missing), -- 177
		"single request fails without a progress callback" -- 177
	) -- 177
	check( -- 178
		Cache:loadAsync({good, good}), -- 178
		"successful batch returns true without a progress callback" -- 178
	) -- 178
	check( -- 179
		not Cache:loadAsync({good, missing}), -- 179
		"mixed batch returns false without a progress callback" -- 179
	) -- 179
	Cache:update(good, nil) -- 181
	local nullTextureDiagnostic -- 182
	local nullTextureLoaded = Cache:loadAsync( -- 183
		good, -- 183
		function(_progress, _path, diagnostic) -- 183
			nullTextureDiagnostic = diagnostic -- 184
		end -- 183
	) -- 183
	local ____check_16 = check -- 186
	local ____temp_15 = nullTextureLoaded == false -- 186
	if ____temp_15 then -- 186
		local ____opt_13 = nullTextureDiagnostic -- 186
		____temp_15 = (____opt_13 and __TS__StringStartsWith(nullTextureDiagnostic, "[RESOURCE_LOAD_FAILED/load] ")) == true -- 186
	end -- 186
	____check_16(____temp_15, "a failed cached texture without a specific diagnostic reports a generic failure") -- 186
	for ____, file in ipairs({good, bad}) do -- 188
		Cache:unload(file) -- 188
	end -- 188
	saveResult({status = "passed", platform = App.platform, checks = checks, diagnosticsByPath = diagnosticsByPath}) -- 189
	finished = true -- 190
end) -- 66
thread(function() -- 193
	sleep(15) -- 194
	if not finished then -- 194
		check(false, "timed out waiting for load completions") -- 195
	end -- 195
end) -- 193
return ____exports -- 193