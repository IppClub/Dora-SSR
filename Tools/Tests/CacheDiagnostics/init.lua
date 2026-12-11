-- [ts]: init.ts
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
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
	local savedFailure = snapshots[bad] -- 86
	check( -- 87
		Content:save( -- 87
			bad, -- 87
			Content:load("Image/logo.png") -- 87
		), -- 87
		"replace corrupt image for retry" -- 87
	) -- 87
	local retried = false -- 88
	Cache:loadAsyncDetailed( -- 89
		bad, -- 89
		function(success, text) -- 89
			local report = json.decode(text) -- 90
			check(success and #report.diagnostics == 0, "retry succeeds without stale diagnostics") -- 91
			retried = true -- 92
		end -- 89
	) -- 89
	wait(function() return retried end) -- 94
	local oldReport = json.decode(savedFailure) -- 95
	check(oldReport.state == "failed", "old snapshot survives retry") -- 96
	local cached = false -- 97
	Cache:loadAsyncDetailed( -- 98
		good, -- 98
		function(success, text) -- 98
			local report = json.decode(text) -- 99
			check(success and #report.diagnostics == 0, "cache hit succeeds") -- 100
			cached = true -- 101
		end -- 98
	) -- 98
	check(cached, "cache hit callback can complete immediately") -- 103
	check( -- 104
		Cache:loadAsync(good), -- 104
		"legacy success contract" -- 104
	) -- 104
	check( -- 105
		not Cache:loadAsync(missing), -- 105
		"legacy failure contract" -- 105
	) -- 105
	check( -- 106
		not Cache:loadAsync({good, missing}), -- 106
		"legacy batch failure contract" -- 106
	) -- 106
	for ____, file in ipairs({good, bad}) do -- 107
		Cache:unload(file) -- 107
	end -- 107
	saveResult({status = "passed", checks = checks, reports = reports}) -- 108
	finished = true -- 109
end) -- 71
thread(function() -- 112
	sleep(15) -- 113
	if not finished then -- 113
		check(false, "timed out waiting for load completions") -- 114
	end -- 114
end) -- 112
return ____exports -- 112