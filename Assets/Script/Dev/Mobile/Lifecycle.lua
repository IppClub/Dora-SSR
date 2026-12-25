-- [ts]: Lifecycle.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local Content = ____Dora.Content -- 1
local Path = ____Dora.Path -- 1
local ____GitInstaller = require("Tools.ResourceDownloader.GitInstaller") -- 3
local getResourceInstallPath = ____GitInstaller.getResourceInstallPath -- 3
local installResource = ____GitInstaller.installResource -- 3
local isResourceInstalled = ____GitInstaller.isResourceInstalled -- 3
local syncResource = ____GitInstaller.syncResource -- 3
local ____CatalogSync = require("Tools.ResourceDownloader.CatalogSync") -- 4
local loadCachedCatalog = ____CatalogSync.loadCachedCatalog -- 4
____exports.syncMobileResource = function(resourceId, force, onProgress, onDone, isCanceled) -- 35
	local function synchronize() -- 42
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 42
			local catalog = loadCachedCatalog() -- 45
			if not catalog.success or not catalog.snapshot then -- 45
				return ____awaiter_resolve(nil, {success = false, message = catalog.message or "Catalog is unavailable"}) -- 45
			end -- 45
			local resource = __TS__ArrayFind( -- 49
				catalog.snapshot.catalog.resources, -- 49
				function(____, item) return item.id == resourceId end -- 49
			) -- 49
			local version = resource and resource.versions[math.max(1, resource.selectedVersion)] -- 50
			if not resource or not version then -- 50
				return ____awaiter_resolve(nil, {success = false, message = "project is no longer available in Catalog"}) -- 50
			end -- 50
			local result = __TS__Await(syncResource( -- 54
				resource, -- 54
				version, -- 54
				{ -- 54
					catalogCommit = catalog.snapshot.commit, -- 55
					isCanceled = isCanceled, -- 55
					onProgress = function(____, status) return onProgress(status.progress, status.message, status.transferredBytes) end -- 56
				}, -- 56
				force -- 57
			)) -- 57
			return ____awaiter_resolve( -- 57
				nil, -- 57
				__TS__ObjectAssign( -- 60
					{}, -- 60
					result, -- 60
					{entry = result.success and ({workDir = result.targetPath or getResourceInstallPath(resource.id)}) or nil} -- 60
				) -- 60
			) -- 60
		end) -- 60
	end -- 42
	local ____self_2 = synchronize() -- 42
	____self_2["then"]( -- 42
		____self_2, -- 42
		function(____, result) return onDone(result) end, -- 62
		function(____, ____error) return onDone({ -- 62
			success = false, -- 62
			message = tostring(____error) -- 62
		}) end -- 62
	) -- 62
end -- 35
____exports.mobileEntrypointPath = function(workDir, entrypoint) return Path( -- 65
	workDir, -- 66
	Path:getFilename(entrypoint) == "project.godot" and entrypoint or Path:replaceExt(entrypoint, "") -- 66
) end -- 66
local function installedEntry(resource) -- 68
	local workDir = getResourceInstallPath(resource.id) -- 69
	return { -- 70
		fileName = ____exports.mobileEntrypointPath(workDir, resource.entrypoints[1].path), -- 71
		workDir = workDir, -- 72
		installed = true -- 73
	} -- 73
end -- 68
____exports.resolveMobileLaunchEntry = function(entry) -- 79
	local ____opt_3 = entry.resource -- 79
	if ____opt_3 ~= nil then -- 79
		local ____opt_4 = entry.resource -- 79
		____opt_3 = __TS__ArrayIndexOf(____opt_4 and ____opt_4.tags, "love2d") -- 79
	end -- 79
	local ____temp_16 = (____opt_3 or -1) >= 0 and Path(entry.workDir, entry.resource.entrypoints[1].path) or entry.fileName -- 80
	local ____temp_17 = Path:getPath(entry.fileName) -- 81
	local ____temp_11 -- 82
	if Path:getFilename(entry.fileName) == "project.godot" then -- 82
		____temp_11 = "godot" -- 82
	else -- 82
		local ____opt_7 = entry.resource -- 82
		if ____opt_7 ~= nil then -- 82
			local ____opt_8 = entry.resource -- 82
			____opt_7 = __TS__ArrayIndexOf(____opt_8 and ____opt_8.tags, "love2d") -- 82
		end -- 82
		____temp_11 = (____opt_7 or -1) >= 0 and "love" or nil -- 83
	end -- 83
	local ____opt_14 = entry.resource -- 83
	local ____opt_12 = ____opt_14 and ____opt_14.entrypoints[1] -- 83
	return {fileName = ____temp_16, workDir = ____temp_17, projectKind = ____temp_11, godotScene = ____opt_12 and ____opt_12.scene} -- 79
end -- 79
____exports.isMobileResourceReady = function(resource) -- 87
	local entrypoint = resource.entrypoints[1] -- 88
	if entrypoint == nil or not isResourceInstalled(resource.id) then -- 88
		return false -- 89
	end -- 89
	local entryPath = Path( -- 90
		getResourceInstallPath(resource.id), -- 90
		entrypoint.path -- 90
	) -- 90
	if Content:exist(entryPath) then -- 90
		return true -- 91
	end -- 91
	if Path:getExt(entrypoint.path) ~= "" then -- 91
		return false -- 92
	end -- 92
	for ____, extension in ipairs({ -- 93
		"lua", -- 93
		"xml", -- 93
		"yue", -- 93
		"tl", -- 93
		"wasm" -- 93
	}) do -- 93
		if Content:exist((entryPath .. ".") .. extension) then -- 93
			return true -- 94
		end -- 94
	end -- 94
	return false -- 96
end -- 87
local function reserveRecoveryPath(resourceId) -- 99
	local downloadPath = Path(Content.writablePath, "Download") -- 100
	local stem = (resourceId .. ".recovery-") .. tostring(os.time()) -- 101
	local recoveryPath = Path(downloadPath, stem) -- 102
	local suffix = 1 -- 103
	while Content:exist(recoveryPath) do -- 103
		recoveryPath = Path( -- 105
			downloadPath, -- 105
			(stem .. "-") .. tostring(suffix) -- 105
		) -- 105
		suffix = suffix + 1 -- 106
	end -- 106
	return recoveryPath -- 108
end -- 99
____exports.prepareMobileResource = function(resource, catalogCommit, onProgress, onDone, repairIncomplete, isCanceled) -- 111
	if repairIncomplete == nil then -- 111
		repairIncomplete = false -- 116
	end -- 116
	if ____exports.isMobileResourceReady(resource) then -- 116
		onDone({ -- 120
			success = true, -- 120
			entry = installedEntry(resource) -- 120
		}) -- 120
		return -- 121
	end -- 121
	local index = math.max( -- 123
		1, -- 123
		math.min(resource.selectedVersion, #resource.versions) -- 123
	) -- 123
	local version = resource.versions[index] -- 124
	if version == nil then -- 124
		onDone({success = false, message = "resource version is unavailable"}) -- 126
		return -- 127
	end -- 127
	local recoveryPath -- 129
	local installPath = getResourceInstallPath(resource.id) -- 130
	if isResourceInstalled(resource.id) then -- 130
		if not repairIncomplete then -- 130
			onDone({success = false, message = "installed resource is incomplete; tap again to repair it", repairable = true}) -- 133
			return -- 138
		end -- 138
		recoveryPath = reserveRecoveryPath(resource.id) -- 140
		if not Content:move(installPath, recoveryPath) then -- 140
			onDone({success = false, message = "failed to preserve the incomplete installation"}) -- 142
			return -- 143
		end -- 143
	end -- 143
	(function() -- 146
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 146
			local result = __TS__Await(installResource( -- 147
				resource, -- 147
				version, -- 147
				{ -- 147
					catalogCommit = catalogCommit, -- 148
					onProgress = function(____, item) return onProgress(item.progress, item.message, item.transferredBytes) end, -- 149
					isCanceled = isCanceled -- 150
				} -- 150
			)) -- 150
			if not result.success then -- 150
				local message = result.message or "installation failed" -- 153
				if recoveryPath and not Content:exist(installPath) then -- 153
					if Content:move(recoveryPath, installPath) then -- 153
						message = message .. "; previous installation restored" -- 155
					else -- 155
						message = message .. "; previous installation remains at " .. recoveryPath -- 156
					end -- 156
				end -- 156
				onDone({ -- 158
					success = false, -- 158
					message = message, -- 158
					repairable = isResourceInstalled(resource.id) -- 158
				}) -- 158
				return ____awaiter_resolve(nil) -- 158
			end -- 158
			onDone({ -- 161
				success = true, -- 161
				entry = installedEntry(resource) -- 161
			}) -- 161
		end) -- 161
	end)() -- 146
end -- 111
return ____exports -- 111