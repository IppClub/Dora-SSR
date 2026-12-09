-- [ts]: Lifecycle.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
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
____exports.syncMobileResource = function(resourceId, force, onProgress, onDone, isCanceled) -- 32
	local function synchronize() -- 39
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 39
			local catalog = loadCachedCatalog() -- 42
			if not catalog.success or not catalog.snapshot then -- 42
				return ____awaiter_resolve(nil, {success = false, message = catalog.message or "Catalog is unavailable"}) -- 42
			end -- 42
			local resource = __TS__ArrayFind( -- 46
				catalog.snapshot.catalog.resources, -- 46
				function(____, item) return item.id == resourceId end -- 46
			) -- 46
			local version = resource and resource.versions[math.max(1, resource.selectedVersion)] -- 47
			if not resource or not version then -- 47
				return ____awaiter_resolve(nil, {success = false, message = "project is no longer available in Catalog"}) -- 47
			end -- 47
			local result = __TS__Await(syncResource( -- 51
				resource, -- 51
				version, -- 51
				{ -- 51
					catalogCommit = catalog.snapshot.commit, -- 52
					isCanceled = isCanceled, -- 52
					onProgress = function(____, status) return onProgress(status.progress, status.message, status.transferredBytes) end -- 53
				}, -- 53
				force -- 54
			)) -- 54
			return ____awaiter_resolve( -- 54
				nil, -- 54
				__TS__ObjectAssign( -- 57
					{}, -- 57
					result, -- 57
					{entry = result.success and ({workDir = result.targetPath or getResourceInstallPath(resource.id)}) or nil} -- 57
				) -- 57
			) -- 57
		end) -- 57
	end -- 39
	local ____self_2 = synchronize() -- 39
	____self_2["then"]( -- 39
		____self_2, -- 39
		function(____, result) return onDone(result) end, -- 59
		function(____, ____error) return onDone({ -- 59
			success = false, -- 59
			message = tostring(____error) -- 59
		}) end -- 59
	) -- 59
end -- 32
____exports.mobileEntrypointPath = function(workDir, entrypoint) return Path( -- 62
	workDir, -- 63
	Path:getFilename(entrypoint) == "project.godot" and entrypoint or Path:replaceExt(entrypoint, "") -- 63
) end -- 63
local function installedEntry(resource) -- 65
	local workDir = getResourceInstallPath(resource.id) -- 66
	return { -- 67
		fileName = ____exports.mobileEntrypointPath(workDir, resource.entrypoints[1].path), -- 68
		workDir = workDir, -- 69
		installed = true -- 70
	} -- 70
end -- 65
____exports.resolveMobileLaunchEntry = function(entry) return { -- 76
	fileName = entry.fileName, -- 77
	workDir = Path:getPath(entry.fileName) -- 78
} end -- 78
____exports.isMobileResourceReady = function(resource) -- 81
	local entrypoint = resource.entrypoints[1] -- 82
	if entrypoint == nil or not isResourceInstalled(resource.id) then -- 82
		return false -- 83
	end -- 83
	local entryPath = Path( -- 84
		getResourceInstallPath(resource.id), -- 84
		entrypoint.path -- 84
	) -- 84
	if Content:exist(entryPath) then -- 84
		return true -- 85
	end -- 85
	if Path:getExt(entrypoint.path) ~= "" then -- 85
		return false -- 86
	end -- 86
	for ____, extension in ipairs({ -- 87
		"lua", -- 87
		"xml", -- 87
		"yue", -- 87
		"tl", -- 87
		"wasm" -- 87
	}) do -- 87
		if Content:exist((entryPath .. ".") .. extension) then -- 87
			return true -- 88
		end -- 88
	end -- 88
	return false -- 90
end -- 81
local function reserveRecoveryPath(resourceId) -- 93
	local downloadPath = Path(Content.writablePath, "Download") -- 94
	local stem = (resourceId .. ".recovery-") .. tostring(os.time()) -- 95
	local recoveryPath = Path(downloadPath, stem) -- 96
	local suffix = 1 -- 97
	while Content:exist(recoveryPath) do -- 97
		recoveryPath = Path( -- 99
			downloadPath, -- 99
			(stem .. "-") .. tostring(suffix) -- 99
		) -- 99
		suffix = suffix + 1 -- 100
	end -- 100
	return recoveryPath -- 102
end -- 93
____exports.prepareMobileResource = function(resource, catalogCommit, onProgress, onDone, repairIncomplete, isCanceled) -- 105
	if repairIncomplete == nil then -- 105
		repairIncomplete = false -- 110
	end -- 110
	if ____exports.isMobileResourceReady(resource) then -- 110
		onDone({ -- 114
			success = true, -- 114
			entry = installedEntry(resource) -- 114
		}) -- 114
		return -- 115
	end -- 115
	local index = math.max( -- 117
		1, -- 117
		math.min(resource.selectedVersion, #resource.versions) -- 117
	) -- 117
	local version = resource.versions[index] -- 118
	if version == nil then -- 118
		onDone({success = false, message = "resource version is unavailable"}) -- 120
		return -- 121
	end -- 121
	local recoveryPath -- 123
	local installPath = getResourceInstallPath(resource.id) -- 124
	if isResourceInstalled(resource.id) then -- 124
		if not repairIncomplete then -- 124
			onDone({success = false, message = "installed resource is incomplete; tap again to repair it", repairable = true}) -- 127
			return -- 132
		end -- 132
		recoveryPath = reserveRecoveryPath(resource.id) -- 134
		if not Content:move(installPath, recoveryPath) then -- 134
			onDone({success = false, message = "failed to preserve the incomplete installation"}) -- 136
			return -- 137
		end -- 137
	end -- 137
	(function() -- 140
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 140
			local result = __TS__Await(installResource( -- 141
				resource, -- 141
				version, -- 141
				{ -- 141
					catalogCommit = catalogCommit, -- 142
					onProgress = function(____, item) return onProgress(item.progress, item.message, item.transferredBytes) end, -- 143
					isCanceled = isCanceled -- 144
				} -- 144
			)) -- 144
			if not result.success then -- 144
				local message = result.message or "installation failed" -- 147
				if recoveryPath and not Content:exist(installPath) then -- 147
					if Content:move(recoveryPath, installPath) then -- 147
						message = message .. "; previous installation restored" -- 149
					else -- 149
						message = message .. "; previous installation remains at " .. recoveryPath -- 150
					end -- 150
				end -- 150
				onDone({ -- 152
					success = false, -- 152
					message = message, -- 152
					repairable = isResourceInstalled(resource.id) -- 152
				}) -- 152
				return ____awaiter_resolve(nil) -- 152
			end -- 152
			onDone({ -- 155
				success = true, -- 155
				entry = installedEntry(resource) -- 155
			}) -- 155
		end) -- 155
	end)() -- 140
end -- 105
return ____exports -- 105