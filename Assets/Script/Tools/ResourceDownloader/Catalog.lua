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
____exports.MAX_CATALOG_RESOURCES = 5000 -- 5
____exports.MAX_RESOURCE_JSON_BYTES = 256 * 1024 -- 6
____exports.MAX_BANNER_BYTES = 4 * 1024 * 1024 -- 7
local function isRecord(value) -- 94
	return type(value) == "table" and value ~= nil and not __TS__ArrayIsArray(value) -- 95
end -- 94
local function isNonEmptyString(value, maxLength) -- 97
	return type(value) == "string" and #value > 0 and #value <= maxLength -- 98
end -- 97
local function hasOnlyResourceIdChars(value) -- 100
	local invalid = string.match(value, "[^A-Za-z0-9._-]") -- 101
	return invalid == nil -- 102
end -- 100
local function hasOnlyTagChars(value) -- 105
	local invalid = string.match(value, "[^a-z0-9-]") -- 106
	local first = string.match(value, "^[a-z0-9]") -- 107
	return invalid == nil and first ~= nil -- 108
end -- 105
____exports.isSafeHttpsGitUrl = function(value) -- 111
	if not __TS__StringStartsWith(value, "https://") or #value > 2048 then -- 111
		return false -- 112
	end -- 112
	local whitespace = string.match(value, "%s") -- 113
	if whitespace ~= nil then -- 113
		return false -- 114
	end -- 114
	local authorityEnd = (string.find( -- 115
		value, -- 115
		"/", -- 115
		math.max(#"https://" + 1, 1), -- 115
		true -- 115
	) or 0) - 1 -- 115
	local authority = authorityEnd >= 0 and __TS__StringSubstring(value, #"https://", authorityEnd) or __TS__StringSubstring(value, #"https://") -- 116
	return #authority > 0 and (string.find(authority, "@", nil, true) or 0) - 1 < 0 -- 119
end -- 111
local function isSafeRelativePath(value) -- 122
	if #value == 0 or #value > 512 or __TS__StringStartsWith(value, "/") or (string.find(value, "\\", nil, true) or 0) - 1 >= 0 then -- 122
		return false -- 124
	end -- 124
	for ____, segment in ipairs(__TS__StringSplit(value, "/")) do -- 126
		if segment == "" or segment == "." or segment == ".." then -- 126
			return false -- 127
		end -- 127
	end -- 127
	return true -- 129
end -- 122
local function parseLocalized(value, field, errors) -- 132
	if not isRecord(value) or not isNonEmptyString(value["zh-Hans"], field == "title" and 200 or 4000) or not isNonEmptyString(value.en, field == "title" and 200 or 4000) then -- 132
		errors[#errors + 1] = field .. " must contain non-empty zh-Hans and en text" -- 136
		return nil -- 137
	end -- 137
	return {["zh-Hans"] = value["zh-Hans"], en = value.en} -- 139
end -- 132
local function parseStringList(value, field, maxItems, errors, tag) -- 145
	if tag == nil then -- 145
		tag = false -- 150
	end -- 150
	if not __TS__ArrayIsArray(value) or #value > maxItems then -- 150
		errors[#errors + 1] = ((field .. " must be an array with at most ") .. tostring(maxItems)) .. " items" -- 153
		return nil -- 154
	end -- 154
	local result = {} -- 156
	local seen = __TS__New(Set) -- 157
	for ____, item in ipairs(value) do -- 158
		if not isNonEmptyString(item, 100) or tag and not hasOnlyTagChars(item) then -- 158
			errors[#errors + 1] = field .. " contains an invalid value" -- 160
			return nil -- 161
		end -- 161
		if seen:has(item) then -- 161
			errors[#errors + 1] = (field .. " contains duplicate value ") .. item -- 164
			return nil -- 165
		end -- 165
		seen:add(item) -- 167
		result[#result + 1] = item -- 168
	end -- 168
	return result -- 170
end -- 145
local function parseLicense(value, errors) -- 173
	if not isRecord(value) or value.status ~= "pending" and value.status ~= "confirmed" then -- 173
		errors[#errors + 1] = "license.status must be pending or confirmed" -- 175
		return nil -- 176
	end -- 176
	if value.status == "pending" then -- 176
		return {status = "pending"} -- 178
	end -- 178
	if not isNonEmptyString(value.spdx, 100) then -- 178
		errors[#errors + 1] = "confirmed license must contain spdx" -- 180
		return nil -- 181
	end -- 181
	if value.file ~= nil and (not isNonEmptyString(value.file, 512) or not isSafeRelativePath(value.file)) then -- 181
		errors[#errors + 1] = "license.file must be a safe relative path" -- 184
		return nil -- 185
	end -- 185
	return {status = "confirmed", spdx = value.spdx, file = value.file} -- 187
end -- 173
local function parseEntrypoints(value, errors) -- 194
	if not __TS__ArrayIsArray(value) or #value > 32 then -- 194
		errors[#errors + 1] = "entrypoints must be an array with at most 32 items" -- 196
		return nil -- 197
	end -- 197
	local result = {} -- 199
	for ____, item in ipairs(value) do -- 200
		if not isRecord(item) or not isNonEmptyString(item.name, 100) or not isNonEmptyString(item.path, 512) or not isSafeRelativePath(item.path) then -- 200
			errors[#errors + 1] = "entrypoints contains an invalid entry" -- 205
			return nil -- 206
		end -- 206
		local scene = item.scene -- 208
		if scene ~= nil and (not isNonEmptyString(scene, 512) or item.path ~= "project.godot" and not __TS__StringEndsWith(item.path, "/project.godot") or not __TS__StringStartsWith(scene, "res://") or not __TS__StringEndsWith(scene, ".tscn") or not isSafeRelativePath(__TS__StringSubstring(scene, 6)) or __TS__StringIncludes( -- 208
			__TS__StringSubstring(scene, 6), -- 212
			":" -- 212
		)) then -- 212
			errors[#errors + 1] = "scene must be a res:// scene in a Godot project" -- 213
			return nil -- 214
		end -- 214
		result[#result + 1] = {name = item.name, path = item.path, scene = scene} -- 216
	end -- 216
	return result -- 218
end -- 194
local function parseSources(value, errors) -- 221
	if not __TS__ArrayIsArray(value) or #value == 0 or #value > 8 then -- 221
		errors[#errors + 1] = "version.sources must contain 1 to 8 sources" -- 223
		return nil -- 224
	end -- 224
	local result = {} -- 226
	local seen = __TS__New(Set) -- 227
	for ____, item in ipairs(value) do -- 228
		if not isRecord(item) or item.role ~= "upstream" and item.role ~= "mirror" or not isNonEmptyString(item.url, 2048) or not ____exports.isSafeHttpsGitUrl(item.url) then -- 228
			errors[#errors + 1] = "version.sources contains an invalid HTTPS Git source" -- 233
			return nil -- 234
		end -- 234
		if seen:has(item.url) then -- 234
			errors[#errors + 1] = "version.sources contains duplicate URL " .. item.url -- 237
			return nil -- 238
		end -- 238
		seen:add(item.url) -- 240
		result[#result + 1] = {role = item.role, url = item.url} -- 241
	end -- 241
	return result -- 243
end -- 221
local function parseVersions(value, errors) -- 246
	if not __TS__ArrayIsArray(value) or #value == 0 or #value > 32 then -- 246
		errors[#errors + 1] = "versions must contain 1 to 32 items" -- 248
		return nil -- 249
	end -- 249
	local result = {} -- 251
	local seen = __TS__New(Set) -- 252
	for ____, item in ipairs(value) do -- 253
		if not isRecord(item) or not isNonEmptyString(item.name, 100) or not isNonEmptyString(item.publishedAt, 100) then -- 253
			errors[#errors + 1] = "versions contains invalid name or publishedAt" -- 257
			return nil -- 258
		end -- 258
		if item.tag ~= nil and not isNonEmptyString(item.tag, 200) then -- 258
			errors[#errors + 1] = "version.tag must be a non-empty string" -- 261
			return nil -- 262
		end -- 262
		local sources = parseSources(item.sources, errors) -- 264
		if not sources then -- 264
			return nil -- 265
		end -- 265
		if seen:has(item.name) then -- 265
			errors[#errors + 1] = "versions contains duplicate name " .. item.name -- 267
			return nil -- 268
		end -- 268
		seen:add(item.name) -- 270
		result[#result + 1] = {name = item.name, tag = item.tag, publishedAt = item.publishedAt, sources = sources} -- 271
	end -- 271
	return result -- 278
end -- 246
____exports.parseResourceJSON = function(text, projectName, projectPath, bannerPath) -- 281
	local errors = {} -- 287
	if #text > ____exports.MAX_RESOURCE_JSON_BYTES then -- 287
		return nil, {("resource.json exceeds " .. tostring(____exports.MAX_RESOURCE_JSON_BYTES)) .. " bytes"} -- 289
	end -- 289
	local decoded, decodeError = json.decode(text) -- 291
	if decodeError ~= nil or not isRecord(decoded) then -- 291
		return nil, {"invalid JSON: " .. (decodeError or "root must be an object")} -- 293
	end -- 293
	if decoded.schemaVersion ~= ____exports.CATALOG_SCHEMA_VERSION then -- 293
		errors[#errors + 1] = "unsupported schemaVersion " .. tostring(decoded.schemaVersion) -- 296
	end -- 296
	if not isNonEmptyString(decoded.id, 200) or not hasOnlyResourceIdChars(decoded.id) then -- 296
		errors[#errors + 1] = "id contains invalid characters" -- 299
	elseif decoded.id ~= projectName then -- 299
		errors[#errors + 1] = (("id " .. decoded.id) .. " does not match directory ") .. projectName -- 301
	end -- 301
	local allowedStatus = decoded.status == "active" or decoded.status == "deprecated" or decoded.status == "unavailable" or decoded.status == "blocked" -- 303
	if not allowedStatus then -- 303
		errors[#errors + 1] = "status is invalid" -- 307
	end -- 307
	local title = parseLocalized(decoded.title, "title", errors) -- 308
	local description = parseLocalized(decoded.description, "description", errors) -- 309
	local categories = parseStringList(decoded.categories, "categories", 32, errors) -- 310
	local tags = decoded.tags == nil and ({}) or parseStringList( -- 311
		decoded.tags, -- 313
		"tags", -- 313
		32, -- 313
		errors, -- 313
		true -- 313
	) -- 313
	local license = parseLicense(decoded.license, errors) -- 314
	if type(decoded.runnable) ~= "boolean" then -- 314
		errors[#errors + 1] = "runnable must be boolean" -- 315
	end -- 315
	local entrypoints = parseEntrypoints(decoded.entrypoints, errors) -- 316
	local versions = parseVersions(decoded.versions, errors) -- 317
	if decoded.playUrl ~= nil and (type(decoded.playUrl) ~= "string" or not ____exports.isSafeHttpsGitUrl(decoded.playUrl)) then -- 317
		errors[#errors + 1] = "playUrl must be a safe HTTPS URL" -- 319
	end -- 319
	if #errors > 0 or not title or not description or not categories or not tags or not license or not entrypoints or not versions or type(decoded.id) ~= "string" then -- 319
		return nil, errors -- 330
	end -- 330
	return { -- 332
		schemaVersion = ____exports.CATALOG_SCHEMA_VERSION, -- 333
		id = decoded.id, -- 334
		status = decoded.status, -- 335
		title = title, -- 336
		description = description, -- 337
		categories = categories, -- 338
		tags = tags, -- 339
		license = license, -- 340
		runnable = decoded.runnable, -- 341
		entrypoints = entrypoints, -- 342
		versions = versions, -- 343
		projectPath = projectPath, -- 344
		bannerPath = bannerPath, -- 345
		selectedVersion = 1, -- 346
		mobileOrder = type(decoded.mobileOrder) == "number" and decoded.mobileOrder or nil, -- 347
		playUrl = decoded.playUrl -- 348
	}, {} -- 348
end -- 281
____exports.loadCatalog = function(catalogRoot) -- 352
	local projectsPath = Path(catalogRoot, "projects") -- 353
	local issues = {} -- 354
	local resources = {} -- 355
	local categories = __TS__New(Set) -- 356
	local ids = __TS__New(Set) -- 357
	if not Content:isdir(projectsPath) then -- 357
		return {resources = resources, issues = {{project = "", message = "projects directory is missing"}}, categories = {}} -- 359
	end -- 359
	local projectNames = __TS__ArraySort(Content:getDirs(projectsPath)) -- 365
	if #projectNames > ____exports.MAX_CATALOG_RESOURCES then -- 365
		issues[#issues + 1] = { -- 367
			project = "", -- 368
			message = (("catalog contains " .. tostring(#projectNames)) .. " projects; maximum is ") .. tostring(____exports.MAX_CATALOG_RESOURCES) -- 369
		} -- 369
		return {resources = resources, issues = issues, categories = {}} -- 371
	end -- 371
	for ____, projectName in ipairs(projectNames) do -- 373
		do -- 373
			local projectPath = Path(projectsPath, projectName) -- 374
			local resourceFile = Path(projectPath, "resource.json") -- 375
			if not Content:exist(resourceFile) then -- 375
				issues[#issues + 1] = {project = projectName, message = "resource.json is missing"} -- 377
				goto __continue60 -- 378
			end -- 378
			local bannerFile = Path(projectPath, "banner.jpg") -- 380
			if Content:exist(bannerFile) then -- 380
				local bannerBytes = Content:getAttr(bannerFile) -- 382
				if bannerBytes == nil or bannerBytes > ____exports.MAX_BANNER_BYTES then -- 382
					issues[#issues + 1] = { -- 384
						project = projectName, -- 385
						message = ("banner.jpg exceeds " .. tostring(____exports.MAX_BANNER_BYTES)) .. " bytes" -- 386
					} -- 386
					goto __continue60 -- 388
				end -- 388
			end -- 388
			local resource, errors = ____exports.parseResourceJSON( -- 391
				Content:load(resourceFile), -- 392
				projectName, -- 393
				projectPath, -- 394
				Content:exist(bannerFile) and bannerFile or nil -- 395
			) -- 395
			if not resource then -- 395
				for ____, message in ipairs(errors) do -- 398
					issues[#issues + 1] = {project = projectName, message = message} -- 398
				end -- 398
				goto __continue60 -- 399
			end -- 399
			if ids:has(resource.id) then -- 399
				issues[#issues + 1] = {project = projectName, message = "duplicate resource id " .. resource.id} -- 402
				goto __continue60 -- 403
			end -- 403
			ids:add(resource.id) -- 405
			for ____, category in ipairs(resource.categories) do -- 406
				categories:add(category) -- 406
			end -- 406
			resources[#resources + 1] = resource -- 407
		end -- 407
		::__continue60:: -- 407
	end -- 407
	__TS__ArraySort( -- 409
		resources, -- 409
		function(____, a, b) return a.id < b.id and -1 or (a.id > b.id and 1 or 0) end -- 409
	) -- 409
	return { -- 410
		resources = resources, -- 411
		issues = issues, -- 412
		categories = __TS__ArraySort(__TS__ArrayFrom(categories)) -- 413
	} -- 413
end -- 352
____exports.isMinigame = function(resource) return __TS__ArrayIndexOf(resource.tags, "minigame") >= 0 end -- 417
____exports.isMobileFeedResource = function(resource) return resource.status == "active" and (resource.runnable and #resource.entrypoints > 0 or resource.playUrl ~= nil) and __TS__ArrayIndexOf(resource.tags, "mobile-feed") >= 0 end -- 419
____exports.getMobileFeedResources = function(resources) return __TS__ArraySort( -- 424
	(function() -- 425
		local tagged = __TS__ArrayFilter( -- 426
			resources, -- 426
			function(____, resource) return ____exports.isMobileFeedResource(resource) end -- 426
		) -- 426
		return #tagged > 0 and tagged or __TS__ArrayFilter( -- 427
			resources, -- 427
			function(____, resource) return resource.status == "active" and resource.runnable and #resource.entrypoints > 0 end -- 427
		) -- 427
	end)(), -- 425
	function(____, a, b) -- 430
		local orderA = a.mobileOrder or 1000000 -- 431
		local orderB = b.mobileOrder or 1000000 -- 432
		if orderA ~= orderB then -- 432
			return orderA - orderB -- 433
		end -- 433
		return a.id < b.id and -1 or (a.id > b.id and 1 or 0) -- 434
	end -- 430
) end -- 430
____exports.filterResources = function(resources, filter) -- 437
	local query = string.lower(__TS__StringTrim(filter.query or "")) -- 438
	return __TS__ArrayFilter( -- 439
		resources, -- 439
		function(____, resource) -- 439
			if resource.status == "blocked" then -- 439
				return false -- 440
			end -- 440
			local minigame = ____exports.isMinigame(resource) -- 441
			if filter.section == "featured" and minigame then -- 441
				return false -- 442
			end -- 442
			if filter.section == "minigame" and not minigame then -- 442
				return false -- 443
			end -- 443
			if filter.category ~= nil and __TS__ArrayIndexOf(resource.categories, filter.category) < 0 then -- 443
				return false -- 444
			end -- 444
			if query ~= "" then -- 444
				local searchText = string.lower(table.concat( -- 446
					{ -- 446
						resource.id, -- 447
						resource.title["zh-Hans"], -- 448
						resource.title.en, -- 449
						resource.description["zh-Hans"], -- 450
						resource.description.en, -- 451
						table.concat(resource.categories, " ") -- 452
					}, -- 452
					"\n" -- 453
				)) -- 453
				if (string.find(searchText, query, nil, true) or 0) - 1 < 0 then -- 453
					return false -- 454
				end -- 454
			end -- 454
			return true -- 456
		end -- 439
	) -- 439
end -- 437
____exports.paginateResources = function(resources, requestedPage, pageSize) -- 460
	local safePageSize = math.max( -- 465
		1, -- 465
		math.floor(pageSize) -- 465
	) -- 465
	local pageCount = math.max( -- 466
		1, -- 466
		math.ceil(#resources / safePageSize) -- 466
	) -- 466
	local page = math.max( -- 467
		0, -- 467
		math.min( -- 467
			math.floor(requestedPage), -- 467
			pageCount - 1 -- 467
		) -- 467
	) -- 467
	local start = page * safePageSize -- 468
	return { -- 469
		items = __TS__ArraySlice(resources, start, start + safePageSize), -- 470
		page = page, -- 471
		pageCount = pageCount, -- 472
		total = #resources -- 473
	} -- 473
end -- 460
return ____exports -- 460