-- [ts]: Catalog.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local __TS__StringStartsWith = ____lualib.__TS__StringStartsWith -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__StringSplit = ____lualib.__TS__StringSplit -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__StringEndsWith = ____lualib.__TS__StringEndsWith -- 1
local __TS__StringIncludes = ____lualib.__TS__StringIncludes -- 1
local __TS__ArraySort = ____lualib.__TS__ArraySort -- 1
local __TS__ArrayFrom = ____lualib.__TS__ArrayFrom -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local __TS__StringTrim = ____lualib.__TS__StringTrim -- 1
local __TS__ArraySlice = ____lualib.__TS__ArraySlice -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local Content = ____Dora.Content -- 2
local json = ____Dora.json -- 2
local Path = ____Dora.Path -- 2
____exports.CATALOG_SCHEMA_VERSION = 1 -- 4
____exports.MAX_CATALOG_RESOURCES = 10000 -- 5
____exports.MAX_RESOURCE_JSON_BYTES = 256 * 1024 -- 6
____exports.MAX_BANNER_BYTES = 4 * 1024 * 1024 -- 7
local function isRecord(value) -- 95
	return type(value) == "table" and value ~= nil and not __TS__ArrayIsArray(value) -- 96
end -- 95
local function isNonEmptyString(value, maxLength) -- 98
	return type(value) == "string" and #value > 0 and #value <= maxLength -- 99
end -- 98
local function hasOnlyResourceIdChars(value) -- 101
	local invalid = string.match(value, "[^A-Za-z0-9._-]") -- 102
	return invalid == nil -- 103
end -- 101
local function hasOnlyTagChars(value) -- 106
	local invalid = string.match(value, "[^a-z0-9-]") -- 107
	local first = string.match(value, "^[a-z0-9]") -- 108
	return invalid == nil and first ~= nil -- 109
end -- 106
____exports.isSafeHttpsGitUrl = function(value) -- 112
	if not __TS__StringStartsWith(value, "https://") or #value > 2048 then -- 112
		return false -- 113
	end -- 113
	local whitespace = string.match(value, "%s") -- 114
	if whitespace ~= nil then -- 114
		return false -- 115
	end -- 115
	local authorityEnd = (string.find( -- 116
		value, -- 116
		"/", -- 116
		math.max(#"https://" + 1, 1), -- 116
		true -- 116
	) or 0) - 1 -- 116
	local authority = authorityEnd >= 0 and __TS__StringSubstring(value, #"https://", authorityEnd) or __TS__StringSubstring(value, #"https://") -- 117
	return #authority > 0 and (string.find(authority, "@", nil, true) or 0) - 1 < 0 -- 120
end -- 112
local function isSafeRelativePath(value) -- 123
	if #value == 0 or #value > 512 or __TS__StringStartsWith(value, "/") or (string.find(value, "\\", nil, true) or 0) - 1 >= 0 then -- 123
		return false -- 125
	end -- 125
	for ____, segment in ipairs(__TS__StringSplit(value, "/")) do -- 127
		if segment == "" or segment == "." or segment == ".." then -- 127
			return false -- 128
		end -- 128
	end -- 128
	return true -- 130
end -- 123
local function parseLocalized(value, field, errors) -- 133
	if not isRecord(value) or not isNonEmptyString(value["zh-Hans"], field == "title" and 200 or 4000) or not isNonEmptyString(value.en, field == "title" and 200 or 4000) then -- 133
		errors[#errors + 1] = field .. " must contain non-empty zh-Hans and en text" -- 137
		return nil -- 138
	end -- 138
	return {["zh-Hans"] = value["zh-Hans"], en = value.en} -- 140
end -- 133
local function parseStringList(value, field, maxItems, errors, tag) -- 146
	if tag == nil then -- 146
		tag = false -- 151
	end -- 151
	if not __TS__ArrayIsArray(value) or #value > maxItems then -- 151
		errors[#errors + 1] = ((field .. " must be an array with at most ") .. tostring(maxItems)) .. " items" -- 154
		return nil -- 155
	end -- 155
	local result = {} -- 157
	local seen = __TS__New(Set) -- 158
	for ____, item in ipairs(value) do -- 159
		if not isNonEmptyString(item, 100) or tag and not hasOnlyTagChars(item) then -- 159
			errors[#errors + 1] = field .. " contains an invalid value" -- 161
			return nil -- 162
		end -- 162
		if seen:has(item) then -- 162
			errors[#errors + 1] = (field .. " contains duplicate value ") .. item -- 165
			return nil -- 166
		end -- 166
		seen:add(item) -- 168
		result[#result + 1] = item -- 169
	end -- 169
	return result -- 171
end -- 146
local function parseLicense(value, errors) -- 174
	if not isRecord(value) or value.status ~= "pending" and value.status ~= "confirmed" then -- 174
		errors[#errors + 1] = "license.status must be pending or confirmed" -- 176
		return nil -- 177
	end -- 177
	if value.status == "pending" then -- 177
		return {status = "pending"} -- 179
	end -- 179
	if not isNonEmptyString(value.spdx, 100) then -- 179
		errors[#errors + 1] = "confirmed license must contain spdx" -- 181
		return nil -- 182
	end -- 182
	if value.file ~= nil and (not isNonEmptyString(value.file, 512) or not isSafeRelativePath(value.file)) then -- 182
		errors[#errors + 1] = "license.file must be a safe relative path" -- 185
		return nil -- 186
	end -- 186
	return {status = "confirmed", spdx = value.spdx, file = value.file} -- 188
end -- 174
local function parseEntrypoints(value, errors) -- 195
	if not __TS__ArrayIsArray(value) or #value > 32 then -- 195
		errors[#errors + 1] = "entrypoints must be an array with at most 32 items" -- 197
		return nil -- 198
	end -- 198
	local result = {} -- 200
	for ____, item in ipairs(value) do -- 201
		if not isRecord(item) or not isNonEmptyString(item.name, 100) or not isNonEmptyString(item.path, 512) or not isSafeRelativePath(item.path) then -- 201
			errors[#errors + 1] = "entrypoints contains an invalid entry" -- 206
			return nil -- 207
		end -- 207
		local scene = item.scene -- 209
		if scene ~= nil and (not isNonEmptyString(scene, 512) or item.path ~= "project.godot" and not __TS__StringEndsWith(item.path, "/project.godot") or not __TS__StringStartsWith(scene, "res://") or not __TS__StringEndsWith(scene, ".tscn") or not isSafeRelativePath(__TS__StringSubstring(scene, 6)) or __TS__StringIncludes( -- 209
			__TS__StringSubstring(scene, 6), -- 213
			":" -- 213
		)) then -- 213
			errors[#errors + 1] = "scene must be a res:// scene in a Godot project" -- 214
			return nil -- 215
		end -- 215
		result[#result + 1] = {name = item.name, path = item.path, scene = scene} -- 217
	end -- 217
	return result -- 219
end -- 195
local function parseSources(value, errors) -- 222
	if not __TS__ArrayIsArray(value) or #value == 0 or #value > 8 then -- 222
		errors[#errors + 1] = "version.sources must contain 1 to 8 sources" -- 224
		return nil -- 225
	end -- 225
	local result = {} -- 227
	local seen = __TS__New(Set) -- 228
	for ____, item in ipairs(value) do -- 229
		if not isRecord(item) or item.role ~= "upstream" and item.role ~= "mirror" or not isNonEmptyString(item.url, 2048) or not ____exports.isSafeHttpsGitUrl(item.url) then -- 229
			errors[#errors + 1] = "version.sources contains an invalid HTTPS Git source" -- 234
			return nil -- 235
		end -- 235
		if seen:has(item.url) then -- 235
			errors[#errors + 1] = "version.sources contains duplicate URL " .. item.url -- 238
			return nil -- 239
		end -- 239
		seen:add(item.url) -- 241
		result[#result + 1] = {role = item.role, url = item.url} -- 242
	end -- 242
	return result -- 244
end -- 222
local function parseVersions(value, errors) -- 247
	if not __TS__ArrayIsArray(value) or #value == 0 or #value > 32 then -- 247
		errors[#errors + 1] = "versions must contain 1 to 32 items" -- 249
		return nil -- 250
	end -- 250
	local result = {} -- 252
	local seen = __TS__New(Set) -- 253
	for ____, item in ipairs(value) do -- 254
		if not isRecord(item) or not isNonEmptyString(item.name, 100) or not isNonEmptyString(item.publishedAt, 100) then -- 254
			errors[#errors + 1] = "versions contains invalid name or publishedAt" -- 258
			return nil -- 259
		end -- 259
		if item.tag ~= nil and not isNonEmptyString(item.tag, 200) then -- 259
			errors[#errors + 1] = "version.tag must be a non-empty string" -- 262
			return nil -- 263
		end -- 263
		local sources = parseSources(item.sources, errors) -- 265
		if not sources then -- 265
			return nil -- 266
		end -- 266
		if seen:has(item.name) then -- 266
			errors[#errors + 1] = "versions contains duplicate name " .. item.name -- 268
			return nil -- 269
		end -- 269
		seen:add(item.name) -- 271
		result[#result + 1] = {name = item.name, tag = item.tag, publishedAt = item.publishedAt, sources = sources} -- 272
	end -- 272
	return result -- 279
end -- 247
____exports.parseResourceJSON = function(text, projectName, projectPath, bannerPath) -- 282
	local errors = {} -- 288
	if #text > ____exports.MAX_RESOURCE_JSON_BYTES then -- 288
		return nil, {("resource.json exceeds " .. tostring(____exports.MAX_RESOURCE_JSON_BYTES)) .. " bytes"} -- 290
	end -- 290
	local decoded, decodeError = json.decode(text) -- 292
	if decodeError ~= nil or not isRecord(decoded) then -- 292
		return nil, {"invalid JSON: " .. (decodeError or "root must be an object")} -- 294
	end -- 294
	if decoded.schemaVersion ~= ____exports.CATALOG_SCHEMA_VERSION then -- 294
		errors[#errors + 1] = "unsupported schemaVersion " .. tostring(decoded.schemaVersion) -- 297
	end -- 297
	if not isNonEmptyString(decoded.id, 200) or not hasOnlyResourceIdChars(decoded.id) then -- 297
		errors[#errors + 1] = "id contains invalid characters" -- 300
	elseif decoded.id ~= projectName then -- 300
		errors[#errors + 1] = (("id " .. decoded.id) .. " does not match directory ") .. projectName -- 302
	end -- 302
	local allowedStatus = decoded.status == "active" or decoded.status == "deprecated" or decoded.status == "unavailable" or decoded.status == "blocked" -- 304
	if not allowedStatus then -- 304
		errors[#errors + 1] = "status is invalid" -- 308
	end -- 308
	local title = parseLocalized(decoded.title, "title", errors) -- 309
	local description = parseLocalized(decoded.description, "description", errors) -- 310
	local categories = parseStringList(decoded.categories, "categories", 32, errors) -- 311
	local tags = decoded.tags == nil and ({}) or parseStringList( -- 312
		decoded.tags, -- 314
		"tags", -- 314
		32, -- 314
		errors, -- 314
		true -- 314
	) -- 314
	local license = parseLicense(decoded.license, errors) -- 315
	if type(decoded.runnable) ~= "boolean" then -- 315
		errors[#errors + 1] = "runnable must be boolean" -- 316
	end -- 316
	local entrypoints = parseEntrypoints(decoded.entrypoints, errors) -- 317
	local versions = parseVersions(decoded.versions, errors) -- 318
	if decoded.playUrl ~= nil and (type(decoded.playUrl) ~= "string" or not ____exports.isSafeHttpsGitUrl(decoded.playUrl)) then -- 318
		errors[#errors + 1] = "playUrl must be a safe HTTPS URL" -- 320
	end -- 320
	if #errors > 0 or not title or not description or not categories or not tags or not license or not entrypoints or not versions or type(decoded.id) ~= "string" then -- 320
		return nil, errors -- 331
	end -- 331
	return { -- 333
		schemaVersion = ____exports.CATALOG_SCHEMA_VERSION, -- 334
		id = decoded.id, -- 335
		status = decoded.status, -- 336
		title = title, -- 337
		description = description, -- 338
		categories = categories, -- 339
		tags = tags, -- 340
		license = license, -- 341
		runnable = decoded.runnable, -- 342
		entrypoints = entrypoints, -- 343
		versions = versions, -- 344
		projectPath = projectPath, -- 345
		bannerPath = bannerPath, -- 346
		selectedVersion = 1, -- 347
		mobileOrder = type(decoded.mobileOrder) == "number" and decoded.mobileOrder or nil, -- 348
		playUrl = decoded.playUrl -- 349
	}, {} -- 349
end -- 282
local function readDefaultTag(root) -- 354
	local file = Path(root, "mobile-feed.json") -- 355
	if not Content:exist(file) then -- 355
		return nil -- 356
	end -- 356
	local bytes = Content:getAttr(file) -- 357
	if bytes == nil or bytes > 4096 then -- 357
		return nil -- 358
	end -- 358
	local data, ____error = json.decode(Content:load(file)) -- 359
	if ____error ~= nil or not isRecord(data) then -- 359
		return nil -- 360
	end -- 360
	local tag = data.defaultTag -- 361
	return isNonEmptyString(tag, 100) and hasOnlyTagChars(tag) and tag or nil -- 362
end -- 354
____exports.loadCatalog = function(catalogRoot) -- 365
	local projectsPath = Path(catalogRoot, "projects") -- 366
	local issues = {} -- 367
	local resources = {} -- 368
	local categories = __TS__New(Set) -- 369
	local ids = __TS__New(Set) -- 370
	if not Content:isdir(projectsPath) then -- 370
		return {resources = resources, issues = {{project = "", message = "projects directory is missing"}}, categories = {}} -- 372
	end -- 372
	local projectNames = __TS__ArraySort(Content:getDirs(projectsPath)) -- 378
	if #projectNames > ____exports.MAX_CATALOG_RESOURCES then -- 378
		issues[#issues + 1] = { -- 380
			project = "", -- 381
			message = (("catalog contains " .. tostring(#projectNames)) .. " projects; maximum is ") .. tostring(____exports.MAX_CATALOG_RESOURCES) -- 382
		} -- 382
		return {resources = resources, issues = issues, categories = {}} -- 384
	end -- 384
	for ____, projectName in ipairs(projectNames) do -- 386
		do -- 386
			local projectPath = Path(projectsPath, projectName) -- 387
			local resourceFile = Path(projectPath, "resource.json") -- 388
			if not Content:exist(resourceFile) then -- 388
				issues[#issues + 1] = {project = projectName, message = "resource.json is missing"} -- 390
				goto __continue64 -- 391
			end -- 391
			local bannerFile = Path(projectPath, "banner.jpg") -- 393
			local hasBanner = Content:exist(bannerFile) -- 394
			if hasBanner then -- 394
				local bannerBytes = Content:getAttr(bannerFile) -- 396
				if bannerBytes == nil or bannerBytes > ____exports.MAX_BANNER_BYTES then -- 396
					issues[#issues + 1] = { -- 398
						project = projectName, -- 399
						message = ("banner.jpg exceeds " .. tostring(____exports.MAX_BANNER_BYTES)) .. " bytes" -- 400
					} -- 400
					goto __continue64 -- 402
				end -- 402
			end -- 402
			local resource, errors = ____exports.parseResourceJSON( -- 405
				Content:load(resourceFile), -- 406
				projectName, -- 407
				projectPath, -- 408
				hasBanner and bannerFile or nil -- 409
			) -- 409
			if not resource then -- 409
				for ____, message in ipairs(errors) do -- 412
					issues[#issues + 1] = {project = projectName, message = message} -- 412
				end -- 412
				goto __continue64 -- 413
			end -- 413
			if ids:has(resource.id) then -- 413
				issues[#issues + 1] = {project = projectName, message = "duplicate resource id " .. resource.id} -- 416
				goto __continue64 -- 417
			end -- 417
			ids:add(resource.id) -- 419
			for ____, category in ipairs(resource.categories) do -- 420
				categories:add(category) -- 420
			end -- 420
			resources[#resources + 1] = resource -- 421
		end -- 421
		::__continue64:: -- 421
	end -- 421
	__TS__ArraySort( -- 423
		resources, -- 423
		function(____, a, b) return a.id < b.id and -1 or (a.id > b.id and 1 or 0) end -- 423
	) -- 423
	return { -- 424
		resources = resources, -- 425
		issues = issues, -- 426
		categories = __TS__ArraySort(__TS__ArrayFrom(categories)), -- 427
		defaultTag = readDefaultTag(catalogRoot) -- 428
	} -- 428
end -- 365
____exports.isMinigame = function(resource) return __TS__ArrayIndexOf(resource.tags, "minigame") >= 0 end -- 432
____exports.isMobileFeedResource = function(resource) return resource.status == "active" and (resource.runnable and #resource.entrypoints > 0 or resource.playUrl ~= nil) and __TS__ArrayIndexOf(resource.tags, "mobile-feed") >= 0 end -- 434
____exports.getMobileFeedResources = function(resources) return __TS__ArraySort( -- 439
	(function() -- 440
		local tagged = __TS__ArrayFilter( -- 441
			resources, -- 441
			function(____, resource) return ____exports.isMobileFeedResource(resource) end -- 441
		) -- 441
		return #tagged > 0 and tagged or __TS__ArrayFilter( -- 442
			resources, -- 442
			function(____, resource) return resource.status == "active" and resource.runnable and #resource.entrypoints > 0 end -- 442
		) -- 442
	end)(), -- 440
	function(____, a, b) -- 445
		local orderA = a.mobileOrder or 1000000 -- 446
		local orderB = b.mobileOrder or 1000000 -- 447
		if orderA ~= orderB then -- 447
			return orderA - orderB -- 448
		end -- 448
		return a.id < b.id and -1 or (a.id > b.id and 1 or 0) -- 449
	end -- 445
) end -- 445
____exports.filterResources = function(resources, filter) -- 452
	local query = string.lower(__TS__StringTrim(filter.query or "")) -- 453
	return __TS__ArrayFilter( -- 454
		resources, -- 454
		function(____, resource) -- 454
			if resource.status == "blocked" then -- 454
				return false -- 455
			end -- 455
			local minigame = ____exports.isMinigame(resource) -- 456
			if filter.section == "featured" and minigame then -- 456
				return false -- 457
			end -- 457
			if filter.section == "minigame" and not minigame then -- 457
				return false -- 458
			end -- 458
			if filter.category ~= nil and __TS__ArrayIndexOf(resource.categories, filter.category) < 0 then -- 458
				return false -- 459
			end -- 459
			if query ~= "" then -- 459
				local searchText = string.lower(table.concat( -- 461
					{ -- 461
						resource.id, -- 462
						resource.title["zh-Hans"], -- 463
						resource.title.en, -- 464
						resource.description["zh-Hans"], -- 465
						resource.description.en, -- 466
						table.concat(resource.categories, " ") -- 467
					}, -- 467
					"\n" -- 468
				)) -- 468
				if (string.find(searchText, query, nil, true) or 0) - 1 < 0 then -- 468
					return false -- 469
				end -- 469
			end -- 469
			return true -- 471
		end -- 454
	) -- 454
end -- 452
____exports.paginateResources = function(resources, requestedPage, pageSize) -- 475
	local safePageSize = math.max( -- 480
		1, -- 480
		math.floor(pageSize) -- 480
	) -- 480
	local pageCount = math.max( -- 481
		1, -- 481
		math.ceil(#resources / safePageSize) -- 481
	) -- 481
	local page = math.max( -- 482
		0, -- 482
		math.min( -- 482
			math.floor(requestedPage), -- 482
			pageCount - 1 -- 482
		) -- 482
	) -- 482
	local start = page * safePageSize -- 483
	return { -- 484
		items = __TS__ArraySlice(resources, start, start + safePageSize), -- 485
		page = page, -- 486
		pageCount = pageCount, -- 487
		total = #resources -- 488
	} -- 488
end -- 475
return ____exports -- 475