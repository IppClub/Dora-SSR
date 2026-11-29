-- [ts]: ExportTemplate.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__ArraySplice = ____lualib.__TS__ArraySplice -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local Path = ____Dora.Path -- 2
local thread = ____Dora.thread -- 2
local ____UpdateSync = require("Tools.SelfUpdater.UpdateSync") -- 3
local preparePinnedUpdatePackage = ____UpdateSync.preparePinnedUpdatePackage -- 3
local pending = {} -- 9
local function usable(folder, target, apk) -- 11
	local file = Path(folder, target == "android" and apk or "Dora.exe") -- 12
	if not Content:exist(file) or Content:isdir(file) then -- 12
		return false -- 13
	end -- 13
	local ____temp_0 -- 14
	if target == "android" then -- 14
		____temp_0 = Content:read(file, 0, 4) == string.char(80, 75, 3, 4) -- 15
	else -- 15
		____temp_0 = Content:read(file, 0, 2) == "MZ" and Content:isdir(Path(folder, "Script", "Lib")) -- 16
	end -- 16
	return ____temp_0 -- 14
end -- 11
local failureMessages = { -- 19
	metadataDownload = {"无法下载此修订版的签名记录。", "Could not download the signed record for this revision."}, -- 20
	transfer = {"下载未完成，请检查网络连接和可用磁盘空间。", "Download did not finish. Check your connection and available disk space."}, -- 21
	timeout = {"连续 60 秒未收到新数据，下载已超时。", "The download timed out after 60 seconds without new data."}, -- 22
	signature = {"发布签名校验失败。", "Release signature verification failed."}, -- 23
	revision = {"发布记录与引擎版本或目标平台不匹配。", "The release record does not match the engine build or target platform."}, -- 24
	integrity = {"下载文件未通过大小或 SHA-256 校验。", "The downloaded file failed size or SHA-256 verification."}, -- 25
	storage = {"无法创建下载目录，请检查可用磁盘空间和写入权限。", "Could not create the download folder. Check free disk space and write permissions."} -- 26
} -- 26
local function installTemplate(prepared, target, folder, apk, report) -- 30
	local zh = __TS__StringStartsWith(App.locale, "zh") -- 31
	local stage = (((folder .. ".stage-") .. tostring(os.time())) .. "-") .. tostring(App.rand) -- 32
	local cacheError = zh and "无法写入导出模板缓存，请检查可用磁盘空间和写入权限。" or "Could not write the export template cache. Check free disk space and write permissions." -- 33
	do -- 33
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 33
			local parent = Path:getPath(folder) -- 35
			if not Content:mkdir(parent) and not Content:isdir(parent) then -- 35
				return true, {message = cacheError} -- 36
			end -- 36
			report({progress = 0.95, message = "Extracting export template", source = prepared.source}) -- 37
			if not Content:unzipAsync( -- 37
				prepared.file, -- 38
				stage, -- 38
				nil, -- 38
				2 * 1024 * 1024 * 1024, -- 38
				30000 -- 38
			) then -- 38
				return true, {message = zh and "无法解压导出模板，请检查可用磁盘空间。" or "Could not extract the export template. Check available disk space."} -- 39
			end -- 39
			if not usable(stage, target, apk) then -- 39
				return true, {message = zh and "解压后的模板缺少有效的运行文件。" or "The extracted template is missing required runtime files."} -- 42
			end -- 42
			if usable(folder, target, apk) then -- 42
				return true, {folder = folder} -- 44
			end -- 44
			if Content:exist(folder) and not Content:remove(folder) then -- 44
				return true, {message = cacheError} -- 45
			end -- 45
			if not Content:move(stage, folder) then -- 45
				if Content:exist(folder) then -- 45
					Content:remove(folder) -- 48
				end -- 48
				return true, {message = cacheError} -- 49
			end -- 49
			return true, {folder = folder} -- 51
		end) -- 51
		do -- 51
			if Content:exist(stage) then -- 51
				Content:remove(stage) -- 53
			end -- 53
			Content:remove(prepared.cleanupPath) -- 54
		end -- 54
		if not ____try then -- 54
			error(____hasReturned, 0) -- 54
		end -- 54
		if ____try and ____hasReturned then -- 54
			return ____returnValue -- 34
		end -- 34
	end -- 34
end -- 30
local function download(target, version, revision, folder, apk, source, report) -- 58
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 58
		local zh = __TS__StringStartsWith(App.locale, "zh") -- 59
		local failure -- 60
		local prepared = __TS__Await(preparePinnedUpdatePackage( -- 61
			version, -- 61
			revision, -- 61
			target, -- 61
			{ -- 61
				onProgress = function(____, state) return report(state) end, -- 62
				onFailure = function(____, provider, reason) -- 63
					failure = (provider .. " · ") .. failureMessages[reason][(zh and 0 or 1) + 1] -- 63
				end -- 63
			}, -- 63
			source -- 64
		)) -- 64
		if not prepared then -- 64
			return ____awaiter_resolve(nil, {message = failure or (zh and ((("无法下载与 Dora " .. App.version) .. " 匹配的 ") .. target) .. " 模板" or (("Could not download the " .. target) .. " template matching Dora ") .. App.version)}) -- 64
		end -- 64
		return ____awaiter_resolve( -- 64
			nil, -- 64
			__TS__New( -- 68
				__TS__Promise, -- 68
				function(____, resolve, reject) return thread(function() -- 68
					do -- 68
						local function ____catch(err) -- 68
							reject(nil, err) -- 72
						end -- 72
						local ____try, ____hasReturned = pcall(function() -- 72
							resolve( -- 70
								nil, -- 70
								installTemplate( -- 70
									prepared, -- 70
									target, -- 70
									folder, -- 70
									apk, -- 70
									report -- 70
								) -- 70
							) -- 70
						end) -- 70
						if not ____try then -- 70
							____catch(____hasReturned) -- 70
						end -- 70
					end -- 70
				end) end -- 68
			) -- 68
		) -- 68
	end) -- 68
end -- 58
function ____exports.cachedExportTemplate(target) -- 77
	local folder = Path( -- 78
		Content.appPath, -- 78
		".cache", -- 78
		"export-templates", -- 78
		App.version, -- 78
		target -- 78
	) -- 78
	local version = string.match(App.version, "^(%d+%.%d+%.%d+)%.%d+$") -- 79
	return version ~= nil and usable(folder, target, ("dora-ssr-v" .. version) .. "-android.apk") and folder or nil -- 80
end -- 77
function ____exports.resolveExportTemplate(target, done, source, onProgress) -- 83
	local version, revision = string.match(App.version, "^(%d+%.%d+%.%d+)%.(%d+)$") -- 84
	if version == nil or revision == nil then -- 84
		done({message = "Could not determine the Dora engine version"}) -- 86
		return -- 87
	end -- 87
	local folder = Path( -- 89
		Content.appPath, -- 89
		".cache", -- 89
		"export-templates", -- 89
		App.version, -- 89
		target -- 89
	) -- 89
	local tag = "v" .. version -- 90
	local apk = ("dora-ssr-" .. tag) .. "-android.apk" -- 91
	if usable(folder, target, apk) then -- 91
		done({folder = folder}) -- 93
		return -- 94
	end -- 94
	local operation = pending[target] -- 96
	if operation and source ~= nil and operation.source ~= source then -- 96
		done({message = __TS__StringStartsWith(App.locale, "zh") and "该模板正在通过其他下载源获取，请稍后重试" or "This template is downloading from another source. Try again shortly."}) -- 98
		return -- 99
	end -- 99
	if not operation then -- 99
		local state = {source = source, listeners = {}, task = nil} -- 102
		if onProgress then -- 102
			local ____state_listeners_1 = state.listeners -- 102
			____state_listeners_1[#____state_listeners_1 + 1] = onProgress -- 103
		end -- 103
		state.task = download( -- 104
			target, -- 104
			tag, -- 104
			tonumber(revision), -- 104
			folder, -- 104
			apk, -- 104
			source, -- 104
			function(progress) -- 104
				state.progress = progress -- 105
				do -- 105
					local i = #state.listeners - 1 -- 106
					while i >= 0 do -- 106
						local ok = pcall(state.listeners[i + 1], progress) -- 107
						if not ok then -- 107
							__TS__ArraySplice(state.listeners, i, 1) -- 108
						end -- 108
						i = i - 1 -- 106
					end -- 106
				end -- 106
			end -- 104
		) -- 104
		pending[target] = state -- 111
		operation = state -- 111
	elseif onProgress then -- 111
		local ____operation_listeners_2 = operation.listeners -- 111
		____operation_listeners_2[#____operation_listeners_2 + 1] = onProgress -- 113
		if operation.progress then -- 113
			pcall(onProgress, operation.progress) -- 114
		end -- 114
	end -- 114
	local ____self_3 = operation.task -- 114
	____self_3["then"]( -- 114
		____self_3, -- 114
		function(____, result) -- 116
			if pending[target] == operation then -- 116
				pending[target] = nil -- 117
			end -- 117
			done(result) -- 118
		end, -- 116
		function(____, ____error) -- 119
			if pending[target] == operation then -- 119
				pending[target] = nil -- 120
			end -- 120
			done({message = tostring(____error)}) -- 121
		end -- 119
	) -- 119
end -- 83
return ____exports -- 83