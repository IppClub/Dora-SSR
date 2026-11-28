-- [ts]: Package.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__ArraySome = ____lualib.__TS__ArraySome -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__ArrayFind = ____lualib.__TS__ArrayFind -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes -- 1
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 1
local App = ____Dora.App -- 1
local Content = ____Dora.Content -- 1
local Path = ____Dora.Path -- 1
local json = ____Dora.json -- 1
local ____ExportPolicy = require("Dev.ExportPolicy") -- 2
local projectFileAllowed = ____ExportPolicy.projectFileAllowed -- 2
local manifestName = "dora-package.json" -- 6
local maxPackageBytes = 256 * 1024 * 1024 -- 7
local maxUnpackedBytes = 512 * 1024 * 1024 -- 8
local runtimeEntries = { -- 9
	"init.lua", -- 9
	"init.yue", -- 9
	"init.tl", -- 9
	"init.xml", -- 9
	"init.wasm" -- 9
} -- 9
function ____exports.packageFileAllowed(file) -- 20
	return projectFileAllowed(file, true) -- 21
end -- 20
local function fail(zh, en) -- 24
	error(__TS__StringStartsWith( -- 25
		string.lower(App.locale), -- 25
		"zh" -- 25
	) and zh or en) -- 25
end -- 24
local function cleanName(value) -- 28
	local replaced = (string.gsub(value, "[\\/:*?\"<>|%c]", "_")) -- 29
	local cleaned = (string.match(replaced, "^%s*(.-)%s*$")) or replaced -- 33
	local name = (string.gsub(cleaned, "^%.+", "")) -- 34
	local ____end = utf8.offset(name, 61) -- 35
	return name == "" and "Game" or (____end and string.sub(name, 1, ____end - 1) or name) -- 36
end -- 28
local function newStage() -- 39
	local cache = Path(Content.writablePath, ".share") -- 40
	for ____, dir in ipairs(Content:exist(cache) and Content:getDirs(cache) or ({})) do -- 42
		local stamp = string.match(dir, "^(%d+)%-%d+$") -- 43
		if stamp ~= nil and (tonumber(stamp) or os.time()) < os.time() - 7 * 86400 then -- 43
			Content:remove(Path(cache, dir)) -- 44
		end -- 44
	end -- 44
	local path = Path( -- 46
		Content.writablePath, -- 46
		".share", -- 46
		(tostring(os.time()) .. "-") .. tostring(App.rand) -- 46
	) -- 46
	if not Content:mkdir(path) then -- 46
		fail("无法创建临时目录", "Could not create temporary folder") -- 47
	end -- 47
	return path -- 48
end -- 39
local function encodeObject(value) -- 51
	local encoded = json.encode(value) -- 52
	if encoded == nil then -- 52
		fail("无法编码作品信息", "Could not encode game metadata") -- 53
	end -- 53
	return encoded -- 54
end -- 51
local function readObject(path) -- 57
	if not Content:exist(path) then -- 57
		return nil -- 58
	end -- 58
	local size = Content:getAttr(path) -- 59
	if size == nil or size > 64 * 1024 then -- 59
		fail("作品信息过大", "Package metadata is too large") -- 60
	end -- 60
	local value = json.decode(Content:load(path)) -- 61
	if type(value) ~= "table" then -- 61
		fail("作品信息格式不正确", "Invalid package metadata") -- 62
	end -- 62
	return value -- 63
end -- 57
local function runnable(root) -- 66
	return __TS__ArraySome( -- 67
		runtimeEntries, -- 67
		function(____, file) return Content:exist(Path(root, file)) and not Content:isdir(Path(root, file)) end -- 67
	) -- 67
end -- 66
function ____exports.discardPackage(preview) -- 70
	Content:remove(preview.stage) -- 71
end -- 70
--- Call in a Dora coroutine. This inspects data only, never executes imported code.
function ____exports.inspectPackage(path) -- 75
	local bytes = Content:getAttr(path) -- 76
	if bytes == nil or bytes > maxPackageBytes or bytes == 0 or Content:isdir(path) then -- 76
		fail("无法读取作品包，文件应小于 256 MB", "Cannot read package; maximum size is 256 MB") -- 78
	end -- 78
	local stage = newStage() -- 80
	do -- 80
		local function ____catch(e) -- 80
			Content:remove(stage) -- 122
			error(e, 0) -- 123
		end -- 123
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 123
			local unpacked = Path(stage, "content") -- 82
			if not Content:unzipAsync( -- 82
				path, -- 83
				unpacked, -- 83
				____exports.packageFileAllowed, -- 83
				maxUnpackedBytes, -- 83
				10000 -- 83
			) then -- 83
				fail("作品包损坏、过大或含有无效路径", "Package is damaged, too large, or contains invalid paths") -- 83
			end -- 83
			local root = unpacked -- 84
			if not runnable(root) then -- 84
				local dirs = __TS__ArrayFilter( -- 86
					Content:getDirs(root), -- 86
					function(____, dir) return not __TS__StringStartsWith(dir, ".") end -- 86
				) -- 86
				if #dirs == 1 and runnable(Path(root, dirs[1])) then -- 86
					root = Path(root, dirs[1]) -- 87
				end -- 87
			end -- 87
			if not runnable(root) then -- 87
				fail("未找到可运行入口 init，请先在 Dora 中构建作品", "No runnable init entry; build the project in Dora first") -- 89
			end -- 89
			local total = 0 -- 90
			for ____, file in ipairs(Content:getAllFiles(root)) do -- 91
				local size = Content:getAttr(Path(root, file)) -- 92
				total = total + (size or 0) -- 93
			end -- 93
			if total > maxUnpackedBytes then -- 93
				fail("解包后的作品不能超过 512 MB", "Unpacked game exceeds 512 MB") -- 95
			end -- 95
			local manifest = readObject(Path(root, manifestName)) -- 96
			if manifest and (manifest.format ~= "dora-game" or manifest.version ~= 1) then -- 96
				fail("不支持此作品包版本，请更新 Dora", "Unsupported package version; update Dora") -- 97
			end -- 97
			local repo = readObject(Path(root, ".dora", "repo.json")) -- 98
			if type(manifest and manifest.engineVersion) == "string" then -- 98
				local required = __TS__ArrayMap( -- 100
					__TS__StringSplit(manifest.engineVersion, "."), -- 100
					function(____, part) return tonumber(part) or 0 end -- 100
				) -- 100
				local current = __TS__ArrayMap( -- 101
					__TS__StringSplit(App.version, "."), -- 101
					function(____, part) return tonumber(part) or 0 end -- 101
				) -- 101
				do -- 101
					local i = 0 -- 102
					while i < math.max(#required, #current) do -- 102
						if (required[i + 1] or 0) > (current[i + 1] or 0) then -- 102
							fail("作品由更新版本的 Dora 导出，请先更新引擎", "This package was exported by a newer Dora; update the engine first") -- 103
						end -- 103
						if (required[i + 1] or 0) < (current[i + 1] or 0) then -- 103
							break -- 104
						end -- 104
						i = i + 1 -- 102
					end -- 102
				end -- 102
			end -- 102
			local title = cleanName(type(manifest and manifest.title) == "string" and manifest.title or (root ~= unpacked and Path:getFilename(root) or Path:getName(path))) -- 107
			local author = type(manifest and manifest.author) == "string" and __TS__StringSubstring(manifest.author, 0, 80) or nil -- 108
			if repo then -- 108
				local ____temp_6 -- 111
				if type(repo.title) == "table" then -- 111
					____temp_6 = repo.title -- 111
				else -- 111
					____temp_6 = {} -- 111
				end -- 111
				local titleInfo = ____temp_6 -- 111
				local ____temp_7 -- 112
				if type(repo.description) == "table" then -- 112
					____temp_7 = repo.description -- 112
				else -- 112
					____temp_7 = {} -- 112
				end -- 112
				local description = ____temp_7 -- 112
				repo.title = { -- 113
					zh = type(titleInfo.zh) == "string" and titleInfo.zh or title, -- 113
					en = type(titleInfo.en) == "string" and titleInfo.en or title -- 113
				} -- 113
				repo.description = { -- 114
					zh = type(description.zh) == "string" and description.zh or "", -- 114
					en = type(description.en) == "string" and description.en or "" -- 114
				} -- 114
				repo.categories = {} -- 115
				if not Content:save( -- 115
					Path(root, ".dora", "repo.json"), -- 116
					encodeObject(repo) -- 116
				) then -- 116
					fail("无法保存作品信息", "Could not save game metadata") -- 116
				end -- 116
			end -- 116
			local bannerFile = __TS__ArrayFind( -- 118
				__TS__ArrayMap( -- 118
					{".dora/banner.jpg", ".dora/banner.png", "Image/banner.jpg", "Image/banner.png"}, -- 118
					function(____, file) return Path(root, file) end -- 119
				), -- 119
				function(____, file) return Content:exist(file) end -- 119
			) -- 119
			return true, { -- 120
				stage = stage, -- 120
				root = root, -- 120
				title = title, -- 120
				author = author, -- 120
				bannerFile = bannerFile, -- 120
				bytes = bytes -- 120
			} -- 120
		end) -- 120
		if not ____try then -- 120
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 120
		end -- 120
		if ____hasReturned then -- 120
			return ____returnValue -- 81
		end -- 81
	end -- 81
end -- 75
function ____exports.installPackage(preview) -- 127
	local ____array_8 = __TS__SparseArrayNew(table.unpack(Content:getDirs(Content.writablePath))) -- 127
	__TS__SparseArrayPush( -- 127
		____array_8, -- 127
		table.unpack(Content:getFiles(Content.writablePath)) -- 128
	) -- 128
	local existing = __TS__ArrayMap( -- 128
		{__TS__SparseArraySpread(____array_8)}, -- 128
		function(____, name) return string.lower(name) end -- 128
	) -- 128
	local name = cleanName(preview.title) -- 129
	local suffix = 2 -- 130
	while __TS__ArrayIncludes( -- 130
		existing, -- 131
		string.lower(name) -- 131
	) or Content:exist(Path(Content.writablePath, name)) do -- 131
		local ____cleanName_result_10 = cleanName(preview.title) -- 131
		local ____suffix_9 = suffix -- 131
		suffix = ____suffix_9 + 1 -- 131
		name = ((____cleanName_result_10 .. " (") .. tostring(____suffix_9)) .. ")" -- 131
	end -- 131
	local target = Path(Content.writablePath, name) -- 132
	local banner = preview.bannerFile and Path:getRelative(preview.bannerFile, preview.root) or nil -- 133
	if not Content:move(preview.root, target) then -- 133
		fail("无法安装作品，请检查剩余空间后重试", "Could not install game; check available space and retry") -- 134
	end -- 134
	Content:remove(preview.stage) -- 135
	return { -- 136
		id = name, -- 136
		title = preview.title, -- 136
		description = "", -- 136
		kind = "local", -- 136
		workDir = target, -- 136
		fileName = Path(target, "init"), -- 137
		bannerFile = banner and Path(target, banner) or nil -- 137
	} -- 137
end -- 127
--- Snapshot source and assets before zipping so subsequent edits cannot alter a shared package.
function ____exports.exportPackage(entry) -- 141
	local root = entry.workDir -- 142
	if not root or not runnable(root) then -- 142
		fail("请先构建作品，确认可以试玩后再分享", "Build the game and check that it runs before sharing") -- 143
	end -- 143
	local stage = newStage() -- 144
	do -- 144
		local function ____catch(e) -- 144
			Content:remove(stage) -- 169
			error(e, 0) -- 170
		end -- 170
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 170
			local snapshot = Path(stage, "snapshot") -- 146
			if not Content:mkdir(snapshot) then -- 146
				fail("无法创建作品快照", "Could not create game snapshot") -- 147
			end -- 147
			local total = 0 -- 148
			local files = __TS__ArrayFilter( -- 149
				Content:getAllFiles(root), -- 149
				function(____, file) return ____exports.packageFileAllowed(file) end -- 149
			) -- 149
			if #files > 10000 then -- 149
				fail("作品文件数量过多", "Too many game files") -- 150
			end -- 150
			for ____, file in ipairs(files) do -- 151
				local size = Content:getAttr(Path(root, file)) -- 152
				total = total + (size or 0) -- 153
				if total > maxUnpackedBytes then -- 153
					fail("作品不能超过 512 MB", "Game exceeds 512 MB") -- 154
				end -- 154
				local target = Path(snapshot, file) -- 155
				Content:mkdir(Path:getPath(target)) -- 156
				if not Content:copyAsync( -- 156
					Path(root, file), -- 157
					target -- 157
				) then -- 157
					fail("复制作品文件失败", "Could not copy game files") -- 157
				end -- 157
			end -- 157
			local previous = readObject(Path(snapshot, manifestName)) -- 159
			local manifest = __TS__ObjectAssign({}, previous or ({}), { -- 160
				format = "dora-game", -- 160
				version = 1, -- 160
				title = entry.title, -- 160
				engineVersion = App.version, -- 160
				entry = "init" -- 160
			}) -- 160
			if not Content:save( -- 160
				Path(snapshot, manifestName), -- 161
				encodeObject(manifest) -- 161
			) then -- 161
				fail("无法保存作品信息", "Could not save game metadata") -- 161
			end -- 161
			local path = Path( -- 162
				stage, -- 162
				cleanName(entry.title) .. ".zip" -- 162
			) -- 162
			if not Content:zipAsync(snapshot, path) then -- 162
				fail("作品打包失败", "Could not package game") -- 163
			end -- 163
			Content:remove(snapshot) -- 164
			local bytes = Content:getAttr(path) -- 165
			if bytes == nil or bytes > maxPackageBytes then -- 165
				fail("作品包不能超过 256 MB", "Package exceeds 256 MB") -- 166
			end -- 166
			return true, {path = path, bytes = bytes} -- 167
		end) -- 167
		if not ____try then -- 167
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 167
		end -- 167
		if ____hasReturned then -- 167
			return ____returnValue -- 145
		end -- 145
	end -- 145
end -- 141
--- Call in a Dora coroutine. Android hands off to its native signing dialog.
function ____exports.exportPlayable(format, root, entry, title, template) -- 181
	local exporter = require("Script.Dev.NativeGameExport") -- 182
	if format == "android" then -- 182
		exporter.exportAndroid(root, entry, title, template) -- 188
		return nil -- 189
	end -- 189
	local stage = newStage() -- 191
	do -- 191
		local function ____catch(e) -- 191
			Content:remove(stage) -- 199
			error(e, 0) -- 200
		end -- 200
		local ____try, ____hasReturned, ____returnValue = pcall(function() -- 200
			if format == "windows" then -- 200
				return true, exporter.exportWindows( -- 193
					root, -- 193
					entry, -- 193
					title, -- 193
					stage, -- 193
					template -- 193
				) -- 193
			end -- 193
			local archive = exporter.exportPackage(format, root, entry, stage) -- 194
			local output = Path( -- 195
				stage, -- 195
				((cleanName(title) .. "-web-") .. format) .. ".zip" -- 195
			) -- 195
			if not Content:move(archive, output) then -- 195
				fail("无法保存游戏 ZIP", "Could not save the game ZIP") -- 196
			end -- 196
			return true, output -- 197
		end) -- 197
		if not ____try then -- 197
			____hasReturned, ____returnValue = ____catch(____hasReturned) -- 197
		end -- 197
		if ____hasReturned then -- 197
			return ____returnValue -- 192
		end -- 192
	end -- 192
end -- 181
return ____exports -- 181