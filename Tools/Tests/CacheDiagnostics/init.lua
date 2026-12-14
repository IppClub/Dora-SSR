-- [ts]: init.ts
local ____lualib = require("lualib_bundle") -- 1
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
local folder = Path(Content.writablePath, "cache-diagnostics-test") -- 19
Content:mkdir(folder) -- 20
local resultPath = Path(folder, "result.json") -- 21
local checks = {} -- 22
local finished = false -- 23
Content:save(resultPath, "{\"status\":\"running\"}") -- 24
local function saveResult(value) -- 26
	local text, encodeError = json.encode(value) -- 27
	assert(text ~= nil, encodeError) -- 28
	Content:save(resultPath, text) -- 29
end -- 26
local function check(value, message) -- 32
	if not value then -- 32
		finished = true -- 34
		saveResult({status = "failed", message = message, checks = checks}) -- 35
		error(message) -- 36
	end -- 36
	checks[#checks + 1] = message -- 38
end -- 32
local good = Path(folder, "good.png") -- 41
local bad = Path(folder, "bad.png") -- 42
local missing = Path(folder, "missing.png") -- 43
local empty = Path(folder, "empty.png") -- 44
local unsupported = Path(folder, "unsupported.\"diagnostic") -- 45
local missingAudio = Path(folder, "missing.wav") -- 46
for ____, file in ipairs({good, bad, missing, empty}) do -- 47
	Cache:unload(file) -- 47
end -- 47
if Content:exist(missing) then -- 47
	Content:remove(missing) -- 48
end -- 48
check( -- 49
	Content:save( -- 49
		good, -- 49
		Content:load("Image/logo.png") -- 49
	), -- 49
	"prepare valid image" -- 49
) -- 49
check( -- 50
	Content:save(bad, "This is not a PNG image"), -- 50
	"prepare corrupt image" -- 50
) -- 50
check( -- 51
	Content:save(empty, ""), -- 51
	"prepare empty image" -- 51
) -- 51
local reports = {} -- 53
local snapshots = {} -- 54
local counts = {} -- 55
local completed = 0 -- 56
local files = { -- 57
	good, -- 57
	bad, -- 57
	missing, -- 57
	empty, -- 57
	unsupported, -- 57
	missingAudio -- 57
} -- 57
for ____, file in ipairs(files) do -- 58
	Cache:loadAsyncDetailed( -- 59
		file, -- 59
		function(success, text) -- 59
			local decoded, decodeError = json.decode(text) -- 60
			check(decoded ~= nil and decodeError == nil, "valid JSON for " .. file) -- 61
			local report = decoded -- 62
			check(report.version == 1 and report.resourcePath == file, "request identity for " .. file) -- 63
			check(success == (file == good) and report.state == (success and "ready" or "failed"), "result for " .. file) -- 64
			reports[file] = report -- 65
			snapshots[file] = text -- 66
			counts[file] = (counts[file] == nil and 0 or counts[file]) + 1 -- 67
			completed = completed + 1 -- 68
		end -- 59
	) -- 59
end -- 59
thread(function() -- 72
	wait(function() return completed == #files end) -- 73
	for ____, file in ipairs(files) do -- 74
		check(counts[file] == 1, "one completion for " .. file) -- 74
	end -- 74
	check(#reports[good].diagnostics == 0, "success has no diagnostics") -- 75
	for ____, file in ipairs({bad, missing, empty}) do -- 76
		local diagnostic = reports[file].diagnostics[1] -- 77
		check(diagnostic.code == "TEXTURE_LOAD_FAILED" and diagnostic.resourcePath == file, "texture context for " .. file) -- 78
		local cause = diagnostic.cause -- 79
		local read = file == missing -- 80
		check(cause.code == (read and "RESOURCE_READ_FAILED" or "IMAGE_DECODE_FAILED"), "root cause for " .. file) -- 81
		check(cause.stage == (read and "read" or "decode") and cause.resourcePath == file and #cause.message > 0, "root context for " .. file) -- 82
	end -- 82
	check(reports[unsupported].diagnostics[1].code == "UNSUPPORTED_RESOURCE_TYPE" and reports[unsupported].diagnostics[1].stage == "dispatch", "unsupported type identifies dispatch") -- 84
	check(reports[missingAudio].diagnostics[1].code == "RESOURCE_LOAD_FAILED", "other loaders retain generic failure") -- 86
	local batchFiles = { -- 88
		good, -- 88
		missing, -- 88
		good, -- 88
		bad, -- 88
		good -- 88
	} -- 88
	local progress = {} -- 89
	local batch = {} -- 90
	local batchSuccess = Cache:loadAsync( -- 91
		batchFiles, -- 91
		function(value, item) -- 91
			check( -- 92
				item.index >= 1 and item.index <= #batchFiles and batch[item.index] == nil, -- 92
				(("unique original index " .. tostring(item.index)) .. " for ") .. item.resourcePath -- 92
			) -- 92
			batch[item.index] = item -- 94
			progress[#progress + 1] = value -- 95
		end, -- 91
		true -- 96
	) -- 96
	check(batchSuccess == false and #batch == 5, "batch reports one result per input and returns aggregate failure") -- 97
	check( -- 98
		#progress == 5 and __TS__ArrayEvery( -- 98
			progress, -- 98
			function(____, value, i) return value == (i + 1) / 5 end -- 98
		), -- 98
		"batch progress includes failures and reaches one" -- 98
	) -- 98
	local failed = 0 -- 99
	do -- 99
		local i = 0 -- 100
		while i < #batch do -- 100
			local item = batch[i + 1] -- 101
			local decoded, decodeError = json.decode(item.report) -- 102
			check( -- 103
				decoded ~= nil and decodeError == nil, -- 103
				"batch report JSON at " .. tostring(i) -- 103
			) -- 103
			local report = decoded -- 104
			check( -- 105
				item.resourcePath == batchFiles[i + 1] and report.resourcePath == batchFiles[i + 1], -- 105
				"batch preserves input order at " .. tostring(i) -- 105
			) -- 105
			check( -- 106
				item.success == (batchFiles[i + 1] == good) and report.state == (item.success and "ready" or "failed"), -- 106
				"batch success at " .. tostring(i) -- 106
			) -- 106
			if not item.success then -- 106
				failed = failed + 1 -- 108
				check( -- 109
					report.diagnostics[1].cause.code == (batchFiles[i + 1] == missing and "RESOURCE_READ_FAILED" or "IMAGE_DECODE_FAILED"), -- 109
					"batch cause at " .. tostring(i) -- 109
				) -- 109
			end -- 109
			i = i + 1 -- 100
		end -- 100
	end -- 100
	check(failed == 2, "five inputs have exactly two failures") -- 112
	check(batch[1] ~= batch[3] and batch[3] ~= batch[5], "duplicate requests have separate result entries") -- 113
	local emptyFrame = App.frame -- 114
	local emptyProgress = 0 -- 115
	check( -- 116
		Cache:loadAsync( -- 116
			{}, -- 116
			function() -- 116
				emptyProgress = emptyProgress + 1 -- 116
			end, -- 116
			true -- 116
		) == true and emptyProgress == 0, -- 116
		"empty batch succeeds without progress" -- 116
	) -- 116
	check(App.frame == emptyFrame, "empty batch returns without yielding a frame") -- 117
	local single = {} -- 118
	local singleSuccess = Cache:loadAsync( -- 119
		good, -- 119
		function(value, item) -- 119
			check(value == 1 and item.index == 1, "single path reports full progress and index one") -- 120
			single[#single + 1] = item -- 121
		end, -- 119
		true -- 122
	) -- 122
	check(singleSuccess and #single == 1 and single[1].resourcePath == good and single[1].success, "detailed single path reports one result") -- 123
	if App.platform == "Web" then -- 123
		local frames = {} -- 125
		local startFrame = App.frame -- 126
		local cachedSuccess = Cache:loadAsync( -- 127
			{good, good, good}, -- 127
			function(_value, item) -- 127
				check(item.success and item.index == #frames + 1, "Web reports cached requests in input order") -- 128
				frames[#frames + 1] = App.frame -- 129
			end, -- 127
			true -- 130
		) -- 130
		check(cachedSuccess, "Web cached batch succeeds") -- 131
		check( -- 132
			#frames == 3 and __TS__ArrayEvery( -- 132
				frames, -- 132
				function(____, frame, i) return frame > (i == 0 and startFrame or frames[i]) end -- 132
			), -- 132
			"Web yields a frame between cached imports" -- 132
		) -- 132
	end -- 132
	check( -- 134
		Cache:loadAsync({good, good}, nil, true) == true and Cache:loadAsync({missing}, nil, true) == false, -- 134
		"detailed flag without a callback still returns a boolean" -- 135
	) -- 135
	local failures = {} -- 136
	local failureBatchSuccess = Cache:loadAsync( -- 137
		{missing, unsupported, bad}, -- 137
		function(_value, item) -- 137
			local ____temp_0 = #failures + 1 -- 137
			failures[____temp_0] = item -- 137
			return ____temp_0 -- 137
		end, -- 137
		true -- 137
	) -- 137
	check( -- 138
		not failureBatchSuccess and #failures == 3 and __TS__ArrayEvery( -- 138
			failures, -- 138
			function(____, item) return not item.success end -- 138
		), -- 138
		"all failures still report every completion" -- 138
	) -- 138
	local mixed = {} -- 139
	Cache:loadAsync( -- 140
		{missing, unsupported, good}, -- 140
		function(_value, item) -- 140
			mixed[item.index] = item -- 141
		end, -- 140
		true -- 142
	) -- 142
	check(#mixed == 3 and mixed[1].resourcePath == missing and mixed[2].resourcePath == unsupported and mixed[3].success, "immediate callbacks retain original indices with pending reads") -- 143
	local mutableFiles = {good, missing, good} -- 145
	local snapshot = {} -- 146
	Cache:loadAsync( -- 147
		mutableFiles, -- 147
		function(value, item) -- 147
			snapshot[item.index] = item -- 148
			if value == 1 / 3 then -- 148
				__TS__ArraySplice(mutableFiles, 1, 1) -- 149
			end -- 149
		end, -- 147
		true -- 150
	) -- 150
	check(#snapshot == 3 and snapshot[2].resourcePath == missing and not snapshot[2].success and snapshot[3].resourcePath == good, "detailed loading keeps the original inputs when progress mutates the caller's array") -- 151
	local legacyProgress = {} -- 153
	local legacyResult = Cache:loadAsync( -- 154
		{good, missing}, -- 154
		function(value) -- 154
			local ____temp_1 = #legacyProgress + 1 -- 154
			legacyProgress[____temp_1] = value -- 154
			return ____temp_1 -- 154
		end -- 154
	) -- 154
	check(legacyResult == false and #legacyProgress == 2 and legacyProgress[1] == 0.5 and legacyProgress[2] == 1, "legacy batch returns a boolean and reports completion progress") -- 155
	local detailed = App.platform == "Web" -- 157
	local optionalReport = Cache:loadAsync( -- 158
		good, -- 158
		function(_value, item) -- 158
			local ____check_5 = check -- 159
			local ____detailed_4 -- 159
			if detailed then -- 159
				____detailed_4 = (item and item.success) == true -- 159
			else -- 159
				____detailed_4 = item == nil -- 159
			end -- 159
			____check_5(____detailed_4, "dynamic detailed flag controls the progress item") -- 159
		end, -- 158
		detailed -- 160
	) -- 160
	check(optionalReport, "dynamic detailed flag retains the boolean result") -- 161
	local savedFailure = snapshots[bad] -- 162
	check( -- 163
		Content:save( -- 163
			bad, -- 163
			Content:load("Image/logo.png") -- 163
		), -- 163
		"replace corrupt image for retry" -- 163
	) -- 163
	local retried = false -- 164
	Cache:loadAsyncDetailed( -- 165
		bad, -- 165
		function(success, text) -- 165
			local report = json.decode(text) -- 166
			check(success and #report.diagnostics == 0, "retry succeeds without stale diagnostics") -- 167
			retried = true -- 168
		end -- 165
	) -- 165
	wait(function() return retried end) -- 170
	local oldReport = json.decode(savedFailure) -- 171
	check(oldReport.state == "failed", "old snapshot survives retry") -- 172
	local oldBatchReport = json.decode(batch[4].report) -- 173
	check(not batch[4].success and oldBatchReport.state == "failed", "batch snapshot survives a later retry") -- 174
	local cached = false -- 175
	Cache:loadAsyncDetailed( -- 176
		good, -- 176
		function(success, text) -- 176
			local report = json.decode(text) -- 177
			check(success and #report.diagnostics == 0, "cache hit succeeds") -- 178
			cached = true -- 179
		end -- 176
	) -- 176
	check(cached, "cache hit callback can complete immediately") -- 181
	check( -- 182
		Cache:loadAsync(good), -- 182
		"legacy success contract" -- 182
	) -- 182
	check( -- 183
		not Cache:loadAsync(missing), -- 183
		"legacy failure contract" -- 183
	) -- 183
	check( -- 184
		not Cache:loadAsync({good, missing}), -- 184
		"legacy batch failure contract" -- 184
	) -- 184
	for ____, file in ipairs({good, bad}) do -- 185
		Cache:unload(file) -- 185
	end -- 185
	saveResult({status = "passed", platform = App.platform, checks = checks, reports = reports}) -- 186
	finished = true -- 187
end) -- 72
thread(function() -- 190
	sleep(15) -- 191
	if not finished then -- 191
		check(false, "timed out waiting for load completions") -- 192
	end -- 192
end) -- 190
return ____exports -- 190