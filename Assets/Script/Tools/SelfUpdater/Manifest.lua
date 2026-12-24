-- [ts]: Manifest.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Content = ____Dora.Content -- 2
local json = ____Dora.json -- 2
local Path = ____Dora.Path -- 2
____exports.updatePlatformsForVersion = function(version, intelMac) -- 6
	if intelMac == nil then -- 6
		intelMac = false -- 6
	end -- 6
	return ____exports.compareVersions(version, "v1.10.0") >= 0 and ({ -- 6
		"android", -- 7
		"windows-x64", -- 7
		"windows-x64-opengl", -- 7
		"windows-x64-msi", -- 7
		"windows-x64-opengl-msi", -- 7
		"macos-arm64", -- 7
		table.unpack(intelMac and ({"macos-x86_64"}) or ({})) -- 7
	}) or ({"android", "windows-x86", "macos-universal"}) -- 7
end -- 6
____exports.updatePackageFilename = function(version, platform) return __TS__StringEndsWith(platform, "-msi") and ((("dora-ssr-" .. version) .. "-") .. string.sub(platform, 1, -5)) .. ".msi" or ((("dora-ssr-" .. version) .. "-") .. platform) .. ".zip" end -- 10
____exports.windowsUpdatePlatform = function(backend, msi) return ("windows-x64" .. (backend == "wgl" and "-opengl" or "")) .. (msi and "-msi" or "") end -- 15
____exports.isWindowsUpdatePlatform = function(platform) return __TS__StringStartsWith(platform, "windows-x64") end -- 18
local versionPattern = "^v%d+%.%d+%.%d+$" -- 43
local function matches(value, pattern) -- 44
	return (string.match(value, pattern)) ~= nil -- 44
end -- 44
local function isLowerHex(value, length) -- 45
	return #value == length and matches(value, "^[0-9a-f]+$") -- 45
end -- 45
local function hasOnlyKeys(value, allowed) -- 46
	for key in pairs(value) do -- 47
		local found = false -- 48
		for ____, allowedKey in ipairs(allowed) do -- 49
			if key == allowedKey then -- 49
				found = true -- 51
				break -- 52
			end -- 52
		end -- 52
		if not found then -- 52
			return false -- 55
		end -- 55
	end -- 55
	return true -- 57
end -- 46
local function parsePackage(value, platform, version, revision) -- 65
	if type(value) ~= "table" or value == nil then -- 65
		return {message = platform .. " package is missing"} -- 72
	end -- 72
	if not hasOnlyKeys(value, { -- 72
		"ref", -- 74
		"commit", -- 74
		"file", -- 74
		"size", -- 74
		"sha256", -- 74
		"github" -- 74
	}) then -- 74
		return {message = platform .. " package contains unsupported fields"} -- 75
	end -- 75
	local item = value -- 77
	if type(item.ref) ~= "string" or item.ref ~= (((("refs/tags/" .. version) .. "-") .. tostring(revision)) .. "-") .. platform then -- 77
		return {message = platform .. " package ref is invalid"} -- 80
	end -- 80
	if type(item.commit) ~= "string" or not isLowerHex(item.commit, 40) then -- 80
		return {message = platform .. " package commit is invalid"} -- 83
	end -- 83
	if type(item.file) ~= "string" or item.file ~= ____exports.updatePackageFilename(version, platform) or Path:getFilename(item.file) ~= item.file then -- 83
		return {message = platform .. " package file is invalid"} -- 88
	end -- 88
	if type(item.size) ~= "number" or item.size < 1 or item.size > 2 * 1024 * 1024 * 1024 then -- 88
		return {message = platform .. " package size is invalid"} -- 91
	end -- 91
	if type(item.sha256) ~= "string" or not isLowerHex(item.sha256, 64) then -- 91
		return {message = platform .. " package SHA-256 is invalid"} -- 94
	end -- 94
	local github = (("https://github.com/IppClub/Dora-SSR/releases/download/" .. version) .. "/") .. item.file -- 96
	if type(item.github) ~= "string" or item.github ~= github then -- 96
		return {message = platform .. " GitHub URL is invalid"} -- 98
	end -- 98
	return {item = item} -- 100
end -- 65
____exports.parseUpdateManifest = function(text) -- 103
	if #text > 128 * 1024 then -- 103
		return {message = "update manifest is too large"} -- 104
	end -- 104
	local decoded, err = json.decode(text) -- 105
	if err ~= nil or type(decoded) ~= "table" or decoded == nil then -- 105
		return {message = "update manifest is not valid JSON"} -- 107
	end -- 107
	if not hasOnlyKeys(decoded, { -- 107
		"$schema", -- 109
		"schemaVersion", -- 109
		"channel", -- 109
		"version", -- 109
		"revision", -- 109
		"publishedAt", -- 109
		"packages" -- 109
	}) then -- 109
		return {message = "update manifest contains unsupported fields"} -- 110
	end -- 110
	if decoded["$schema"] ~= "./schema/stable-v1.schema.json" then -- 110
		return {message = "update manifest schema reference is invalid"} -- 113
	end -- 113
	local value = decoded -- 115
	if value.schemaVersion ~= 1 or value.channel ~= "stable" then -- 115
		return {message = "unsupported update manifest schema"} -- 117
	end -- 117
	if type(value.version) ~= "string" or not matches(value.version, versionPattern) then -- 117
		return {message = "update manifest version is invalid"} -- 120
	end -- 120
	if type(value.revision) ~= "number" or value.revision < 0 or math.floor(value.revision) ~= value.revision then -- 120
		return {message = "update manifest revision is invalid"} -- 123
	end -- 123
	if type(value.publishedAt) ~= "string" or #value.publishedAt > 64 then -- 123
		return {message = "update manifest publication time is invalid"} -- 126
	end -- 126
	if type(value.packages) ~= "table" or value.packages == nil then -- 126
		return {message = "update manifest packages are missing"} -- 129
	end -- 129
	local platforms = ____exports.updatePlatformsForVersion(value.version, value.packages["macos-x86_64"] ~= nil) -- 131
	if not hasOnlyKeys(value.packages, platforms) then -- 131
		return {message = "update manifest contains unsupported platforms"} -- 133
	end -- 133
	local packages = {} -- 135
	for ____, platform in ipairs(platforms) do -- 136
		local packageResult = parsePackage(value.packages[platform], platform, value.version, value.revision) -- 137
		if not packageResult.item then -- 137
			return {message = packageResult.message} -- 143
		end -- 143
		packages[platform] = packageResult.item -- 144
	end -- 144
	return {manifest = { -- 146
		schemaVersion = 1, -- 148
		channel = "stable", -- 149
		version = value.version, -- 150
		revision = value.revision, -- 151
		publishedAt = value.publishedAt, -- 152
		packages = packages -- 153
	}} -- 153
end -- 103
____exports.loadUpdateManifest = function(repoPath) -- 158
	local split = Path(repoPath, "stable-split.json") -- 160
	local file = Content:exist(split) and split or Path(repoPath, "stable.json") -- 161
	if not Content:exist(file) then -- 161
		return {message = "stable.json is missing"} -- 162
	end -- 162
	return ____exports.parseUpdateManifest(Content:load(file)) -- 163
end -- 158
local installedPlatformChecked = false -- 166
local installedPlatform -- 167
____exports.updatePlatformForApp = function() -- 168
	if installedPlatformChecked then -- 168
		return installedPlatform -- 169
	end -- 169
	installedPlatformChecked = true -- 170
	repeat -- 170
		local ____switch42 = App.platform -- 170
		local ____cond42 = ____switch42 == "Android" -- 170
		if ____cond42 then -- 170
			installedPlatform = "android" -- 173
			return installedPlatform -- 174
		end -- 174
		____cond42 = ____cond42 or (____switch42 == "Windows" or ____switch42 == "macOS") -- 174
		if ____cond42 then -- 174
			break -- 177
		end -- 177
		do -- 177
			return nil -- 179
		end -- 179
	until true -- 179
	local file = "GodotRuntimeNotices/manifest.json" -- 183
	if not Content:exist(file) then -- 183
		return nil -- 184
	end -- 184
	local metadata, ____error = json.decode(Content:load(file)) -- 185
	if ____error ~= nil or type(metadata) ~= "table" or metadata == nil then -- 185
		return nil -- 186
	end -- 186
	local architectures = metadata.architectures -- 187
	local backend = metadata.graphics_backend -- 188
	if not __TS__ArrayIsArray(architectures) then -- 188
		return nil -- 189
	end -- 189
	if App.platform == "Windows" and (__TS__ArrayIncludes(architectures, "x86_64") or __TS__ArrayIncludes(architectures, "x64")) then -- 189
		if backend ~= "d3d12" and backend ~= "wgl" then -- 189
			return nil -- 191
		end -- 191
		local msi = false -- 192
		if Content:exist("DoraInstallation.json") then -- 192
			local installation, err = json.decode(Content:load("DoraInstallation.json")) -- 194
			if err ~= nil or type(installation) ~= "table" or installation == nil or installation.format ~= "msi" then -- 194
				return nil -- 196
			end -- 196
			msi = true -- 197
		end -- 197
		installedPlatform = ____exports.windowsUpdatePlatform(backend, msi) -- 199
	end -- 199
	if App.platform == "macOS" and #architectures == 1 then -- 199
		if architectures[1] == "arm64" then -- 199
			installedPlatform = "macos-arm64" -- 203
		end -- 203
		if architectures[1] == "x86_64" and backend == "cgl" then -- 203
			installedPlatform = "macos-x86_64" -- 204
		end -- 204
	end -- 204
	return installedPlatform -- 206
end -- 168
____exports.compareVersions = function(left, right) -- 209
	local function parse(value) -- 210
		local major, minor, patch = string.match(value, "^v(%d+)%.(%d+)%.(%d+)$") -- 211
		return { -- 212
			tonumber(major) or 0, -- 212
			tonumber(minor) or 0, -- 212
			tonumber(patch) or 0 -- 212
		} -- 212
	end -- 210
	local leftParts = parse(left) -- 214
	local rightParts = parse(right) -- 215
	do -- 215
		local i = 0 -- 216
		while i < 3 do -- 216
			if leftParts[i + 1] ~= rightParts[i + 1] then -- 216
				return leftParts[i + 1] < rightParts[i + 1] and -1 or 1 -- 217
			end -- 217
			i = i + 1 -- 216
		end -- 216
	end -- 216
	return 0 -- 219
end -- 209
return ____exports -- 209