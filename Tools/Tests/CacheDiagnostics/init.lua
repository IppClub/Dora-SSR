-- [ts]: init.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayEvery = ____lualib.__TS__ArrayEvery -- 1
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
local folder = Path(Content.writablePath, "cache-diagnostics-test") -- 18
Content:mkdir(folder) -- 19
local resultPath = Path(folder, "result.json") -- 20
local checks = {} -- 21
local finished = false -- 22
Content:save(resultPath, "{\"status\":\"running\"}") -- 23
local function saveResult(value) -- 25
	local text, encodeError = json.encode(value) -- 26
	assert(text ~= nil, encodeError) -- 27
	Content:save(resultPath, text) -- 28
end -- 25
local function check(value, message) -- 31
	if not value then -- 31
		finished = true -- 33
		saveResult({status = "failed", message = message, checks = checks}) -- 34
		error(message) -- 35
	end -- 35
	checks[#checks + 1] = message -- 37
end -- 31
local good = Path(folder, "good.png") -- 40
local bad = Path(folder, "bad.png") -- 41
local missing = Path(folder, "missing.png") -- 42
local empty = Path(folder, "empty.png") -- 43
local unsupported = Path(folder, "unsupported.\"diagnostic") -- 44
local missingAudio = Path(folder, "missing.wav") -- 45
for ____, file in ipairs({good, bad, missing, empty}) do -- 46
	Cache:unload(file) -- 46
end -- 46
if Content:exist(missing) then -- 46
	Content:remove(missing) -- 47
end -- 47
check( -- 48
	Content:save( -- 48
		good, -- 48
		Content:load("Image/logo.png") -- 48
	), -- 48
	"prepare valid image" -- 48
) -- 48
check( -- 49
	Content:save(bad, "This is not a PNG image"), -- 49
	"prepare corrupt image" -- 49
) -- 49
check( -- 50
	Content:save(empty, ""), -- 50
	"prepare empty image" -- 50
) -- 50
local reports = {} -- 52
local snapshots = {} -- 53
local counts = {} -- 54
local completed = 0 -- 55
local files = { -- 56
	good, -- 56
	bad, -- 56
	missing, -- 56
	empty, -- 56
	unsupported, -- 56
	missingAudio -- 56
} -- 56
for ____, file in ipairs(files) do -- 57
	Cache:loadAsyncDetailed( -- 58
		file, -- 58
		function(success, text) -- 58
			local decoded, decodeError = json.decode(text) -- 59
			check(decoded ~= nil and decodeError == nil, "valid JSON for " .. file) -- 60
			local report = decoded -- 61
			check(report.version == 1 and report.resourcePath == file, "request identity for " .. file) -- 62
			check(success == (file == good) and report.state == (success and "ready" or "failed"), "result for " .. file) -- 63
			reports[file] = report -- 64
			snapshots[file] = text -- 65
			counts[file] = (counts[file] == nil and 0 or counts[file]) + 1 -- 66
			completed = completed + 1 -- 67
		end -- 58
	) -- 58
end -- 58
thread(function() -- 71
	wait(function() return completed == #files end) -- 72
	for ____, file in ipairs(files) do -- 73
		check(counts[file] == 1, "one completion for " .. file) -- 73
	end -- 73
	check(#reports[good].diagnostics == 0, "success has no diagnostics") -- 74
	for ____, file in ipairs({bad, missing, empty}) do -- 75
		local diagnostic = reports[file].diagnostics[1] -- 76
		check(diagnostic.code == "TEXTURE_LOAD_FAILED" and diagnostic.resourcePath == file, "texture context for " .. file) -- 77
		local cause = diagnostic.cause -- 78
		local read = file == missing -- 79
		check(cause.code == (read and "RESOURCE_READ_FAILED" or "IMAGE_DECODE_FAILED"), "root cause for " .. file) -- 80
		check(cause.stage == (read and "read" or "decode") and cause.resourcePath == file and #cause.message > 0, "root context for " .. file) -- 81
	end -- 81
	check(reports[unsupported].diagnostics[1].code == "UNSUPPORTED_RESOURCE_TYPE" and reports[unsupported].diagnostics[1].stage == "dispatch", "unsupported type identifies dispatch") -- 83
	check(reports[missingAudio].diagnostics[1].code == "RESOURCE_LOAD_FAILED", "other loaders retain generic failure") -- 85
	local batchFiles = { -- 87
		good, -- 87
		missing, -- 87
		good, -- 87
		bad, -- 87
		good -- 87
	} -- 87
	local progress = {} -- 88
	local batch = Cache:loadBatchAsync( -- 89
		batchFiles, -- 89
		function(value) -- 89
			local ____temp_0 = #progress + 1 -- 89
			progress[____temp_0] = value -- 89
			return ____temp_0 -- 89
		end -- 89
	) -- 89
	check(#batch == 5, "batch returns one result per input including duplicates") -- 90
	check( -- 91
		#progress == 5 and __TS__ArrayEvery( -- 91
			progress, -- 91
			function(____, value, i) return value == (i + 1) / 5 end -- 91
		), -- 91
		"batch progress includes failures and reaches one" -- 91
	) -- 91
	local failed = 0 -- 92
	do -- 92
		local i = 0 -- 93
		while i < #batch do -- 93
			local item = batch[i + 1] -- 94
			local decoded, decodeError = json.decode(item.report) -- 95
			check( -- 96
				decoded ~= nil and decodeError == nil, -- 96
				"batch report JSON at " .. tostring(i) -- 96
			) -- 96
			local report = decoded -- 97
			check( -- 98
				item.resourcePath == batchFiles[i + 1] and report.resourcePath == batchFiles[i + 1], -- 98
				"batch preserves input order at " .. tostring(i) -- 98
			) -- 98
			check( -- 99
				item.success == (batchFiles[i + 1] == good) and report.state == (item.success and "ready" or "failed"), -- 99
				"batch success at " .. tostring(i) -- 99
			) -- 99
			if not item.success then -- 99
				failed = failed + 1 -- 101
				check( -- 102
					report.diagnostics[1].cause.code == (batchFiles[i + 1] == missing and "RESOURCE_READ_FAILED" or "IMAGE_DECODE_FAILED"), -- 102
					"batch cause at " .. tostring(i) -- 102
				) -- 102
			end -- 102
			i = i + 1 -- 93
		end -- 93
	end -- 93
	check(failed == 2, "five inputs have exactly two failures") -- 105
	check(batch[1] ~= batch[3] and batch[3] ~= batch[5], "duplicate requests have separate result entries") -- 106
	local emptyFrame = App.frame -- 107
	local emptyProgress = 0 -- 108
	check( -- 109
		#Cache:loadBatchAsync( -- 109
			{}, -- 109
			function() -- 109
				emptyProgress = emptyProgress + 1 -- 109
			end -- 109
		) == 0 and emptyProgress == 0, -- 109
		"empty batch returns no results or progress" -- 109
	) -- 109
	check(App.frame == emptyFrame, "empty batch returns without yielding a frame") -- 110
	if App.platform == "Web" then -- 110
		local frames = {} -- 112
		local startFrame = App.frame -- 113
		local cachedBatch = Cache:loadBatchAsync( -- 114
			{good, good, good}, -- 114
			function() -- 114
				local ____temp_1 = #frames + 1 -- 114
				frames[____temp_1] = App.frame -- 114
				return ____temp_1 -- 114
			end -- 114
		) -- 114
		check( -- 115
			#cachedBatch == 3 and __TS__ArrayEvery( -- 115
				cachedBatch, -- 115
				function(____, item) return item.success end -- 115
			), -- 115
			"Web cached batch completes every request" -- 115
		) -- 115
		check( -- 116
			#frames == 3 and __TS__ArrayEvery( -- 116
				frames, -- 116
				function(____, frame, i) return frame > (i == 0 and startFrame or frames[i]) end -- 116
			), -- 116
			"Web yields a frame between cached imports" -- 116
		) -- 116
	end -- 116
	local successes = Cache:loadBatchAsync({good, good}) -- 118
	check( -- 119
		#successes == 2 and __TS__ArrayEvery( -- 119
			successes, -- 119
			function(____, item) return item.success end -- 119
		), -- 119
		"all cached successes without a progress handler" -- 119
	) -- 119
	local failures = Cache:loadBatchAsync({missing, unsupported, bad}) -- 120
	check( -- 121
		#failures == 3 and __TS__ArrayEvery( -- 121
			failures, -- 121
			function(____, item) return not item.success end -- 121
		), -- 121
		"all failures still return every result" -- 121
	) -- 121
	local mixed = Cache:loadBatchAsync({missing, unsupported, good}) -- 122
	check(#mixed == 3 and mixed[1].resourcePath == missing and mixed[2].resourcePath == unsupported and mixed[3].success, "immediate callbacks preserve order with pending reads") -- 123
	check( -- 124
		not Cache:loadAsync({good, missing}), -- 124
		"legacy batch boolean remains compatible" -- 124
	) -- 124
	local savedFailure = snapshots[bad] -- 125
	check( -- 126
		Content:save( -- 126
			bad, -- 126
			Content:load("Image/logo.png") -- 126
		), -- 126
		"replace corrupt image for retry" -- 126
	) -- 126
	local retried = false -- 127
	Cache:loadAsyncDetailed( -- 128
		bad, -- 128
		function(success, text) -- 128
			local report = json.decode(text) -- 129
			check(success and #report.diagnostics == 0, "retry succeeds without stale diagnostics") -- 130
			retried = true -- 131
		end -- 128
	) -- 128
	wait(function() return retried end) -- 133
	local oldReport = json.decode(savedFailure) -- 134
	check(oldReport.state == "failed", "old snapshot survives retry") -- 135
	local oldBatchReport = json.decode(batch[4].report) -- 136
	check(not batch[4].success and oldBatchReport.state == "failed", "batch snapshot survives a later retry") -- 137
	local cached = false -- 138
	Cache:loadAsyncDetailed( -- 139
		good, -- 139
		function(success, text) -- 139
			local report = json.decode(text) -- 140
			check(success and #report.diagnostics == 0, "cache hit succeeds") -- 141
			cached = true -- 142
		end -- 139
	) -- 139
	check(cached, "cache hit callback can complete immediately") -- 144
	check( -- 145
		Cache:loadAsync(good), -- 145
		"legacy success contract" -- 145
	) -- 145
	check( -- 146
		not Cache:loadAsync(missing), -- 146
		"legacy failure contract" -- 146
	) -- 146
	check( -- 147
		not Cache:loadAsync({good, missing}), -- 147
		"legacy batch failure contract" -- 147
	) -- 147
	for ____, file in ipairs({good, bad}) do -- 148
		Cache:unload(file) -- 148
	end -- 148
	saveResult({status = "passed", platform = App.platform, checks = checks, reports = reports}) -- 149
	finished = true -- 150
end) -- 71
thread(function() -- 153
	sleep(15) -- 154
	if not finished then -- 154
		check(false, "timed out waiting for load completions") -- 155
	end -- 155
end) -- 153
return ____exports -- 153