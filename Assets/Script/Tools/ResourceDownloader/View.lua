-- [ts]: View.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local Map = ____lualib.Map -- 1
local __TS__New = ____lualib.__TS__New -- 1
local Set = ____lualib.Set -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf -- 1
local __TS__ArraySplice = ____lualib.__TS__ArraySplice -- 1
local __TS__StringSubstring = ____lualib.__TS__StringSubstring -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local ____exports = {} -- 1
local ____Dora = require("Dora") -- 2
local App = ____Dora.App -- 2
local Buffer = ____Dora.Buffer -- 2
local Cache = ____Dora.Cache -- 2
local Color = ____Dora.Color -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local Path = ____Dora.Path -- 2
local Texture2D = ____Dora.Texture2D -- 2
local thread = ____Dora.thread -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ImGui = require("ImGui") -- 4
local ____Catalog = require("Script.Tools.ResourceDownloader.Catalog") -- 5
local filterResources = ____Catalog.filterResources -- 6
local isMinigame = ____Catalog.isMinigame -- 7
local paginateResources = ____Catalog.paginateResources -- 8
local ____CatalogSync = require("Script.Tools.ResourceDownloader.CatalogSync") -- 13
local loadCachedCatalog = ____CatalogSync.loadCachedCatalog -- 14
local syncCatalog = ____CatalogSync.syncCatalog -- 15
local ____GitInstaller = require("Script.Tools.ResourceDownloader.GitInstaller") -- 19
local getResourceInstallPath = ____GitInstaller.getResourceInstallPath -- 20
local installResource = ____GitInstaller.installResource -- 21
local isResourceInstalled = ____GitInstaller.isResourceInstalled -- 22
local windowsNoScrollFlags = { -- 26
	"NoMove", -- 27
	"NoCollapse", -- 28
	"NoResize", -- 29
	"NoDecoration", -- 30
	"NoSavedSettings", -- 31
	"NoFocusOnAppearing", -- 32
	"NoBringToFrontOnFocus" -- 33
} -- 33
local ____array_0 = __TS__SparseArrayNew(table.unpack(windowsNoScrollFlags)) -- 33
__TS__SparseArrayPush(____array_0, "AlwaysVerticalScrollbar") -- 33
local windowsFlags = {__TS__SparseArraySpread(____array_0)} -- 36
local tabBarFlags = {"FittingPolicyScroll", "DrawSelectedOverline", "NoCloseWithMiddleMouseButton", "TabListPopupButton"} -- 41
local zh = false -- 48
do -- 48
	local matchedLocale = string.match(App.locale, "^zh") -- 50
	zh = matchedLocale ~= nil -- 51
end -- 51
local themeColor = App.themeColor -- 53
local function defaultBanner() -- 54
	return Path(Content.assetPath, "Image", "banner.jpg") -- 54
end -- 54
local function run(fileName) -- 56
	local Entry = require("Script.Dev.Entry") -- 57
	Entry.allClear() -- 58
	thread(function() return Entry.enterEntryAsync({entryName = "Project", fileName = fileName}) end) -- 59
end -- 56
local function inlineText(text) -- 62
	local collapsed = string.gsub(text, "%s+", " ") -- 63
	local withoutLeadingSpace = string.gsub(collapsed, "^%s+", "") -- 64
	local trimmed = string.gsub(withoutLeadingSpace, "%s+$", "") -- 65
	return trimmed -- 66
end -- 62
local function truncateText(text, byteLimit) -- 69
	if string.len(text) <= byteLimit then -- 69
		return {text = text, truncated = false} -- 70
	end -- 70
	local nextCharacter = utf8.offset(text, 0, byteLimit + 1) or byteLimit + 1 -- 71
	return { -- 72
		text = string.sub(text, 1, nextCharacter - 1) .. "…", -- 73
		truncated = true -- 74
	} -- 74
end -- 69
local function displayText(text, byteLimit) -- 78
	return truncateText(text, byteLimit).text -- 78
end -- 78
____exports.ResourceDownloader = __TS__Class() -- 80
local ResourceDownloader = ____exports.ResourceDownloader -- 80
ResourceDownloader.name = "ResourceDownloader" -- 80
function ResourceDownloader.prototype.____constructor(self, node, openProject) -- 111
	self.openProject = openProject -- 111
	self.filterBuffer = Buffer(80) -- 81
	self.resources = {} -- 82
	self.categories = {} -- 83
	self.section = "featured" -- 85
	self.categoryIndex = 1 -- 86
	self.filterText = "" -- 87
	self.page = 0 -- 88
	self.resetListScroll = false -- 89
	self.headerHeight = 88 -- 90
	self.isCatalogLoading = false -- 91
	self.catalogWarning = "" -- 93
	self.catalogError = "" -- 94
	self.cancelOperations = false -- 95
	self.popupTitle = "" -- 98
	self.popupMessage = "" -- 99
	self.popupShow = false -- 100
	self.deletePopupShow = false -- 102
	self.detailsPopupShow = false -- 104
	self.previewTextures = __TS__New(Map) -- 105
	self.pendingPreviews = __TS__New(Set) -- 106
	self.previewOrder = {} -- 107
	self.embedded = not node -- 112
	if node ~= nil then -- 112
		node:onCleanup(function() -- 113
			self.cancelOperations = true -- 114
			self.previewTextures:clear() -- 115
			self.pendingPreviews:clear() -- 116
		end) -- 113
	end -- 113
	local cached = loadCachedCatalog() -- 118
	if cached.success and cached.snapshot then -- 118
		self:applySnapshot(cached.snapshot) -- 119
	end -- 119
	self:refreshCatalog(false) -- 120
end -- 111
function ResourceDownloader.prototype.applySnapshot(self, snapshot) -- 123
	self.snapshot = snapshot -- 124
	self.resources = snapshot.catalog.resources -- 125
	self.categories = snapshot.catalog.categories -- 126
	self.page = 0 -- 127
end -- 123
function ResourceDownloader.prototype.refreshCatalog(self, force) -- 130
	if self.isCatalogLoading then -- 130
		return -- 131
	end -- 131
	self.isCatalogLoading = true -- 132
	self.catalogError = "" -- 133
	self.catalogWarning = ""; -- 134
	(function() -- 135
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 135
			local result = __TS__Await(syncCatalog({ -- 136
				force = force, -- 137
				isCanceled = function() return self.cancelOperations end, -- 138
				onStatus = function(____, status) -- 139
					if self.isCatalogLoading then -- 139
						self.catalogStatus = status -- 140
					end -- 140
				end -- 139
			})) -- 139
			self.isCatalogLoading = false -- 143
			self.catalogStatus = nil -- 144
			if result.success and result.snapshot then -- 144
				self:applySnapshot(result.snapshot) -- 146
				if result.usedCache and result.message then -- 146
					self.catalogWarning = result.message -- 147
				end -- 147
			else -- 147
				self.catalogError = result.message or (zh and "资源目录同步失败" or "Catalog synchronization failed") -- 149
			end -- 149
		end) -- 149
	end)() -- 135
end -- 130
function ResourceDownloader.prototype.showMessage(self, title, message) -- 154
	self.popupTitle = title -- 155
	self.popupMessage = message -- 156
	self.popupShow = true -- 157
end -- 154
function ResourceDownloader.prototype.touchPreview(self, file) -- 160
	local oldIndex = __TS__ArrayIndexOf(self.previewOrder, file) -- 161
	if oldIndex >= 0 then -- 161
		__TS__ArraySplice(self.previewOrder, oldIndex, 1) -- 162
	end -- 162
	local ____self_previewOrder_3 = self.previewOrder -- 162
	____self_previewOrder_3[#____self_previewOrder_3 + 1] = file -- 163
	while #self.previewOrder > 36 do -- 163
		local expiredFile = table.remove(self.previewOrder, 1) -- 165
		if not expiredFile then -- 165
			break -- 166
		end -- 166
		self.previewTextures:delete(expiredFile) -- 167
		Cache:unload(expiredFile) -- 168
	end -- 168
end -- 160
function ResourceDownloader.prototype.loadPreview(self, resource) -- 172
	local file = resource.bannerPath or defaultBanner() -- 173
	local existing = self.previewTextures:get(file) -- 174
	if existing then -- 174
		self:touchPreview(file) -- 176
		return existing -- 177
	end -- 177
	if self.pendingPreviews:has(file) then -- 177
		return nil -- 179
	end -- 179
	if not Content:exist(file) then -- 179
		return nil -- 180
	end -- 180
	self.pendingPreviews:add(file) -- 181
	thread(function() -- 182
		Cache:loadAsync(file) -- 183
		self.pendingPreviews:delete(file) -- 184
		if self.cancelOperations then -- 184
			return -- 185
		end -- 185
		local texture = Texture2D(file) -- 186
		if not texture then -- 186
			return -- 187
		end -- 187
		if texture.width > 4096 or texture.height > 4096 then -- 187
			Cache:unload(file) -- 189
			return -- 190
		end -- 190
		self.previewTextures:set(file, texture) -- 192
		self:touchPreview(file) -- 193
	end) -- 182
	return nil -- 195
end -- 172
function ResourceDownloader.prototype.selectedVersion(self, resource) -- 198
	local index = math.max( -- 199
		1, -- 199
		math.min(resource.selectedVersion, #resource.versions) -- 199
	) -- 199
	resource.selectedVersion = index -- 200
	return resource.versions[index] -- 201
end -- 198
function ResourceDownloader.prototype.install(self, resource) -- 204
	if self.installingId or not self.snapshot then -- 204
		return -- 205
	end -- 205
	local version = self:selectedVersion(resource) -- 206
	self.installingId = resource.id -- 207
	self.installProgress = {progress = 0, message = zh and "准备安装" or "Preparing installation"}; -- 208
	(function() -- 209
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 209
			local ____installResource_7 = installResource -- 210
			local ____resource_6 = resource -- 210
			local ____opt_4 = self.snapshot -- 210
			local result = __TS__Await(____installResource_7( -- 210
				____resource_6, -- 210
				version, -- 210
				{ -- 210
					catalogCommit = ____opt_4 and ____opt_4.commit or "", -- 211
					isCanceled = function() return self.cancelOperations end, -- 212
					onProgress = function(____, progress) -- 213
						self.installProgress = progress -- 214
					end -- 213
				} -- 213
			)) -- 213
			self.installingId = nil -- 217
			self.installProgress = nil -- 218
			if not result.success and not result.canceled then -- 218
				self:showMessage(zh and "安装失败" or "Installation failed", result.message or (zh and "无法安装资源" or "Could not install the resource")) -- 220
			end -- 220
		end) -- 220
	end)() -- 209
end -- 204
function ResourceDownloader.prototype.runResource(self, resource) -- 228
	local basePath = getResourceInstallPath(resource.id) -- 229
	if #resource.entrypoints == 0 then -- 229
		run(Path(basePath, "init")) -- 231
		return -- 232
	end -- 232
	if #resource.entrypoints == 1 then -- 232
		run(Path(basePath, resource.entrypoints[1].path)) -- 235
		return -- 236
	end -- 236
	ImGui.OpenPopup("run-" .. resource.id) -- 238
end -- 228
function ResourceDownloader.prototype.drawRunPopup(self, resource) -- 241
	if #resource.entrypoints <= 1 then -- 241
		return -- 242
	end -- 242
	ImGui.BeginPopup( -- 243
		"run-" .. resource.id, -- 243
		function() -- 243
			for ____, entry in ipairs(resource.entrypoints) do -- 244
				if ImGui.Selectable((((entry.name .. "##") .. resource.id) .. "-") .. entry.path) then -- 244
					run(Path( -- 246
						getResourceInstallPath(resource.id), -- 246
						entry.path -- 246
					)) -- 246
				end -- 246
			end -- 246
		end -- 243
	) -- 243
end -- 241
function ResourceDownloader.prototype.drawStatusLine(self) -- 252
	if self.catalogStatus then -- 252
		ImGui.TextDisabled(self.catalogStatus.message) -- 254
		ImGui.SameLine() -- 255
		ImGui.ProgressBar( -- 256
			self.catalogStatus.progress, -- 256
			Vec2(130, 0) -- 256
		) -- 256
		return -- 257
	end -- 257
	if self.snapshot then -- 257
		ImGui.TextDisabled(((zh and "目录" or "Catalog") .. " ") .. __TS__StringSubstring(self.snapshot.commit, 0, 8)) -- 260
		if ImGui.IsItemHovered() then -- 260
			ImGui.BeginTooltip(function() -- 264
				ImGui.PushTextWrapPos( -- 265
					420, -- 265
					function() -- 265
						local ____ImGui_TextWrapped_11 = ImGui.TextWrapped -- 266
						local ____temp_10 = zh and "来源" or "Source" -- 266
						local ____opt_8 = self.snapshot -- 266
						____ImGui_TextWrapped_11((____temp_10 .. ": ") .. (____opt_8 and ____opt_8.source or "")) -- 266
						local ____ImGui_Text_15 = ImGui.Text -- 267
						local ____temp_14 = zh and "同步时间" or "Synced" -- 267
						local ____opt_12 = self.snapshot -- 267
						____ImGui_Text_15((____temp_14 .. ": ") .. (____opt_12 and ____opt_12.syncedAt or "")) -- 267
					end -- 265
				) -- 265
			end) -- 264
		end -- 264
		return -- 271
	end -- 271
	ImGui.TextDisabled(self.catalogError ~= "" and (zh and "目录不可用" or "Catalog unavailable") or (zh and "正在获取资源目录…" or "Fetching the resource catalog…")) -- 273
end -- 252
function ResourceDownloader.prototype.panel(self, name, x, y, width, height, flags, draw) -- 280
	if self.embedded then -- 280
		ImGui.SetCursorPos(Vec2(x, y)) -- 282
		ImGui.BeginChild( -- 283
			name, -- 283
			Vec2(width, height), -- 283
			{"AlwaysUseWindowPadding"}, -- 283
			flags, -- 283
			draw -- 283
		) -- 283
	else -- 283
		ImGui.SetNextWindowPos( -- 285
			Vec2(x, y), -- 285
			"Always", -- 285
			Vec2.zero -- 285
		) -- 285
		ImGui.SetNextWindowSize( -- 286
			Vec2(width, height), -- 286
			"Always" -- 286
		) -- 286
		ImGui.Begin(name, flags, draw) -- 287
	end -- 287
end -- 280
function ResourceDownloader.prototype.drawHeader(self, width, page, x, y) -- 291
	ImGui.PushStyleVar( -- 292
		"WindowPadding", -- 292
		Vec2(16, 8), -- 292
		function() -- 292
			self:panel( -- 293
				"Dora Resource Catalog Header", -- 293
				x, -- 293
				y, -- 293
				width, -- 293
				self.headerHeight, -- 293
				windowsNoScrollFlags, -- 293
				function() -- 293
					ImGui.TextColored(themeColor, zh and "Dora SSR 社区资源" or "Dora SSR Community") -- 294
					ImGui.SameLine() -- 295
					ImGui.TextDisabled("(?)") -- 296
					if ImGui.IsItemHovered() then -- 296
						ImGui.BeginTooltip(function() -- 298
							ImGui.PushTextWrapPos( -- 299
								420, -- 299
								function() -- 299
									ImGui.TextWrapped(zh and "项目通过 Git 安装到 Download；安装后可通过 Git 继续更新和维护。" or "Projects are installed with Git. After installation, your Git workflow owns updates and local changes.") -- 300
								end -- 299
							) -- 299
						end) -- 298
					end -- 298
					ImGui.SameLine() -- 308
					self:drawStatusLine() -- 309
					local refreshWidth = zh and 80 or 85 -- 310
					ImGui.SameLine() -- 311
					ImGui.Dummy(Vec2( -- 312
						math.max( -- 312
							0, -- 312
							width - ImGui.GetCursorPosX() - refreshWidth - 24 -- 312
						), -- 312
						0 -- 312
					)) -- 312
					ImGui.SameLine() -- 313
					if self.isCatalogLoading then -- 313
						ImGui.BeginDisabled(function() return ImGui.Button( -- 315
							zh and "同步中" or "Syncing", -- 315
							Vec2(refreshWidth, 0) -- 315
						) end) -- 315
					elseif ImGui.Button( -- 315
						zh and "刷新目录" or "Refresh", -- 316
						Vec2(refreshWidth, 0) -- 316
					) then -- 316
						self:refreshCatalog(true) -- 317
					end -- 317
					if self.catalogError ~= "" then -- 317
						ImGui.TextColored( -- 321
							Color(4294924890), -- 321
							displayText(self.catalogError, 150) -- 321
						) -- 321
					elseif self.catalogWarning ~= "" then -- 321
						ImGui.TextColored( -- 323
							Color(4284920831), -- 323
							displayText(self.catalogWarning, 150) -- 323
						) -- 323
					end -- 323
					ImGui.BeginTabBar( -- 326
						"resource-sections", -- 326
						tabBarFlags, -- 326
						function() -- 326
							ImGui.BeginTabItem( -- 327
								zh and "作品" or "Projects", -- 327
								function() -- 327
									if self.section ~= "featured" then -- 327
										self.section = "featured" -- 329
										self.page = 0 -- 330
									end -- 330
								end -- 327
							) -- 327
							ImGui.BeginTabItem( -- 333
								"Mini Games", -- 333
								function() -- 333
									if self.section ~= "minigame" then -- 333
										self.section = "minigame" -- 335
										self.page = 0 -- 336
									end -- 336
								end -- 333
							) -- 333
							ImGui.BeginTabItem( -- 339
								zh and "全部" or "All", -- 339
								function() -- 339
									if self.section ~= "all" then -- 339
										self.section = "all" -- 341
										self.page = 0 -- 342
									end -- 342
								end -- 339
							) -- 339
						end -- 326
					) -- 326
					ImGui.SameLine() -- 347
					ImGui.SetNextItemWidth(zh and 150 or 165) -- 348
					local categoryNames = { -- 349
						zh and "全部分类" or "All categories", -- 349
						table.unpack(self.categories) -- 349
					} -- 349
					local categoryChanged, categoryIndex = ImGui.Combo("##resource-category", self.categoryIndex, categoryNames) -- 350
					if categoryChanged then -- 350
						self.categoryIndex = categoryIndex -- 352
						self.page = 0 -- 353
					end -- 353
					ImGui.SameLine() -- 355
					ImGui.TextDisabled(zh and "搜索" or "Search") -- 356
					ImGui.SameLine() -- 357
					ImGui.SetNextItemWidth(-1) -- 358
					if ImGui.InputText("##resource-search", self.filterBuffer, {"AutoSelectAll"}) then -- 358
						self.filterText = self.filterBuffer.text -- 360
						self.page = 0 -- 361
					end -- 361
					if #self.resources > 0 then -- 361
						ImGui.TextDisabled(zh and ((((("共 " .. tostring(page.total)) .. " 项 · 第 ") .. tostring(page.page + 1)) .. "/") .. tostring(page.pageCount)) .. " 页" or (((tostring(page.total) .. " items · page ") .. tostring(page.page + 1)) .. "/") .. tostring(page.pageCount)) -- 365
						ImGui.SameLine() -- 370
						if page.page > 0 and ImGui.SmallButton(zh and "上一页" or "Previous") then -- 370
							self.page = self.page - 1 -- 372
							self.resetListScroll = true -- 373
						end -- 373
						if page.page > 0 then -- 373
							ImGui.SameLine() -- 375
						end -- 375
						if page.page + 1 < page.pageCount and ImGui.SmallButton(zh and "下一页" or "Next") then -- 375
							self.page = self.page + 1 -- 377
							self.resetListScroll = true -- 378
						end -- 378
					end -- 378
					self.headerHeight = ImGui.GetCursorPosY() + 8 -- 381
				end -- 293
			) -- 293
		end -- 292
	) -- 292
end -- 291
function ResourceDownloader.prototype.drawPreview(self, resource, itemWidth, previewHeight) -- 386
	local texture = self:loadPreview(resource) -- 387
	local availableWidth = itemWidth - 20 -- 388
	if not texture then -- 388
		ImGui.Dummy(Vec2(availableWidth, previewHeight)) -- 390
		return -- 391
	end -- 391
	local scale = math.min(availableWidth / texture.width, previewHeight / texture.height) -- 393
	local imageWidth = texture.width * scale -- 394
	local imageHeight = texture.height * scale -- 395
	if imageWidth < availableWidth then -- 395
		ImGui.Dummy(Vec2((availableWidth - imageWidth) / 2, 0)) -- 397
		ImGui.SameLine() -- 398
	end -- 398
	ImGui.Image( -- 400
		resource.bannerPath or defaultBanner(), -- 400
		Vec2(imageWidth, imageHeight) -- 400
	) -- 400
	if imageHeight < previewHeight then -- 400
		ImGui.Dummy(Vec2(0, previewHeight - imageHeight)) -- 401
	end -- 401
end -- 386
function ResourceDownloader.prototype.drawResourceCard(self, resource, itemWidth) -- 404
	local title = resource.title[zh and "zh-Hans" or "en"] -- 405
	local description = inlineText(resource.description[zh and "zh-Hans" or "en"]) -- 406
	local displayedDescription = truncateText(description, 160) -- 407
	local descriptionLines = (itemWidth >= 500 and 2 or (itemWidth >= 340 and 3 or 4)) + (zh and 0 or 1) -- 408
	local descriptionHeight = ImGui.GetTextLineHeightWithSpacing() * descriptionLines -- 409
	local previewHeight = self.embedded and (itemWidth - 20) * 9 / 16 or math.max( -- 410
		150, -- 410
		math.min(240, (itemWidth - 20) * 0.45) -- 410
	) -- 410
	local cardHeight = 164 + previewHeight + descriptionHeight -- 411
	local version = self:selectedVersion(resource) -- 412
	local source = version.sources[1] -- 413
	local installed = isResourceInstalled(resource.id) -- 414
	ImGui.BeginChild( -- 415
		"card-" .. resource.id, -- 415
		Vec2(itemWidth, cardHeight), -- 415
		{"NavFlattened"}, -- 415
		function() -- 415
			if self.embedded then -- 415
				self:drawPreview(resource, itemWidth, previewHeight) -- 416
			end -- 416
			ImGui.TextColored( -- 417
				themeColor, -- 417
				displayText(title, 46) -- 417
			) -- 417
			if isMinigame(resource) then -- 417
				ImGui.SameLine() -- 419
				ImGui.TextDisabled("MINI") -- 420
			end -- 420
			if resource.status ~= "active" then -- 420
				ImGui.SameLine() -- 423
				ImGui.TextDisabled(string.upper(resource.status)) -- 424
			end -- 424
			if not self.embedded then -- 424
				self:drawPreview(resource, itemWidth, previewHeight) -- 426
			end -- 426
			ImGui.BeginChild( -- 427
				"description-" .. resource.id, -- 428
				Vec2(-1, descriptionHeight), -- 429
				{}, -- 430
				{"NoScrollbar", "NoScrollWithMouse"}, -- 431
				function() -- 432
					ImGui.TextWrapped(displayedDescription.text) -- 433
				end -- 432
			) -- 432
			if source ~= nil and ImGui.TextLink(((zh and "项目仓库" or "Repository") .. "##repo-") .. resource.id) then -- 432
				App:openURL(source.url) -- 437
			end -- 437
			if source ~= nil and ImGui.IsItemHovered() then -- 437
				ImGui.BeginTooltip(function() -- 440
					ImGui.PushTextWrapPos( -- 441
						420, -- 441
						function() return ImGui.Text(source.url) end -- 441
					) -- 441
				end) -- 440
			end -- 440
			if source ~= nil then -- 440
				ImGui.SameLine() -- 444
			end -- 444
			if ImGui.TextLink(((zh and "详情" or "Details") .. "##details-") .. resource.id) then -- 444
				self.detailsResource = resource -- 446
				self.detailsPopupShow = true -- 447
			end -- 447
			if not self.embedded then -- 447
				ImGui.TextDisabled((version.name .. " · ") .. (resource.license.status == "pending" and (zh and "许可待完善" or "license pending") or resource.license.spdx)) -- 449
			end -- 449
			local versionNames = __TS__ArrayMap( -- 456
				resource.versions, -- 456
				function(____, item) return item.name end -- 456
			) -- 456
			if #versionNames > 1 and not installed then -- 456
				ImGui.SetNextItemWidth(-1) -- 458
				local changed, selected = ImGui.Combo("##version-" .. resource.id, resource.selectedVersion, versionNames) -- 459
				if changed then -- 459
					resource.selectedVersion = selected -- 460
				end -- 460
			end -- 460
			local currentInstall = self.installingId == resource.id -- 462
			if currentInstall and self.installProgress then -- 462
				ImGui.ProgressBar( -- 464
					self.installProgress.progress, -- 464
					Vec2(-1, 26) -- 464
				) -- 464
				ImGui.TextDisabled(displayText(self.installProgress.message, 60)) -- 465
			elseif installed and self.openProject then -- 465
				local root = getResourceInstallPath(resource.id) -- 467
				if ImGui.Button(zh and "打开项目" or "Open project") then -- 467
					self.openProject(root, false) -- 468
				end -- 468
				if resource.runnable and resource.status ~= "blocked" then -- 468
					ImGui.SameLine() -- 470
					if ImGui.Button(zh and "运行游戏" or "Run game") then -- 470
						self.openProject(root, true) -- 471
					end -- 471
				end -- 471
			elseif installed then -- 471
				if resource.runnable and resource.status ~= "blocked" then -- 471
					if ImGui.Button(((zh and "测试" or "Run") .. "##run-button-") .. resource.id) then -- 471
						self:runResource(resource) -- 476
					end -- 476
					ImGui.SameLine() -- 478
				end -- 478
				ImGui.BeginDisabled(function() return ImGui.Button(((zh and "已安装" or "Installed") .. "##installed-") .. resource.id) end) -- 480
				ImGui.SameLine() -- 481
				if ImGui.Button(((zh and "删除" or "Delete") .. "##delete-") .. resource.id) then -- 481
					self.deleteResource = resource -- 483
					self.deletePopupShow = true -- 484
				end -- 484
			else -- 484
				local cannotInstall = self.installingId ~= nil or resource.status == "unavailable" or resource.status == "blocked" or not self.snapshot -- 487
				if cannotInstall then -- 487
					ImGui.BeginDisabled(function() return ImGui.Button(((zh and "安装" or "Install") .. "##install-") .. resource.id) end) -- 492
				elseif ImGui.Button(((zh and "安装" or "Install") .. "##install-") .. resource.id) then -- 492
					self:install(resource) -- 494
				end -- 494
			end -- 494
			self:drawRunPopup(resource) -- 497
		end -- 415
	) -- 415
end -- 404
function ResourceDownloader.prototype.drawDetailsPopup(self) -- 501
	local popupTitle = zh and "作品详情" or "Project Details" -- 502
	if self.detailsPopupShow then -- 502
		self.detailsPopupShow = false -- 504
		ImGui.OpenPopup(popupTitle) -- 505
	end -- 505
	local ____App_visualSize_16 = App.visualSize -- 507
	local width = ____App_visualSize_16.width -- 507
	local height = ____App_visualSize_16.height -- 507
	ImGui.SetNextWindowSize( -- 508
		Vec2( -- 509
			math.max( -- 510
				260, -- 510
				math.min(560, width - 40) -- 510
			), -- 510
			math.max( -- 511
				220, -- 511
				math.min(420, height - 40) -- 511
			) -- 511
		), -- 511
		"Appearing" -- 513
	) -- 513
	ImGui.BeginPopupModal( -- 515
		popupTitle, -- 515
		function() -- 515
			local resource = self.detailsResource -- 516
			if not resource then -- 516
				ImGui.CloseCurrentPopup() -- 518
				return -- 519
			end -- 519
			local version = self:selectedVersion(resource) -- 521
			local status = resource.status == "active" and (zh and "可用" or "Available") or (resource.status == "deprecated" and (zh and "已弃用" or "Deprecated") or (resource.status == "unavailable" and (zh and "暂不可用" or "Unavailable") or (zh and "已阻止" or "Blocked"))) -- 522
			local license = resource.license.status == "pending" and (zh and "许可待完善" or "Pending") or resource.license.spdx -- 529
			local function detailLine(label, value) -- 532
				ImGui.TextDisabled(label .. ":") -- 533
				ImGui.SameLine() -- 534
				ImGui.TextWrapped(value) -- 535
			end -- 532
			ImGui.TextColored(themeColor, resource.title[zh and "zh-Hans" or "en"]) -- 537
			ImGui.Separator() -- 538
			ImGui.BeginChild( -- 539
				"resource-details-text", -- 539
				Vec2(-1, -48), -- 539
				function() -- 539
					ImGui.TextColored(themeColor, zh and "简介" or "Description") -- 540
					ImGui.TextWrapped(resource.description[zh and "zh-Hans" or "en"]) -- 541
					ImGui.Spacing() -- 542
					ImGui.TextColored(themeColor, zh and "项目信息" or "Project Information") -- 543
					detailLine( -- 544
						zh and "类型" or "Type", -- 544
						isMinigame(resource) and (zh and "小游戏" or "Mini Game") or (zh and "社区作品" or "Community Project") -- 544
					) -- 544
					detailLine( -- 545
						zh and "分类" or "Categories", -- 546
						#resource.categories > 0 and table.concat(resource.categories, " · ") or (zh and "未分类" or "Uncategorized") -- 547
					) -- 547
					detailLine( -- 551
						zh and "标签" or "Tags", -- 552
						#resource.tags > 0 and table.concat(resource.tags, " · ") or (zh and "无" or "None") -- 553
					) -- 553
					detailLine(zh and "状态" or "Status", status) -- 555
					detailLine(zh and "版本" or "Version", version.name) -- 556
					detailLine(zh and "发布时间" or "Published", version.publishedAt) -- 557
					detailLine(zh and "许可证" or "License", license) -- 558
					ImGui.ScrollWhenDraggingOnVoid() -- 559
				end -- 539
			) -- 539
			if ImGui.Button( -- 539
				zh and "关闭" or "Close", -- 561
				Vec2(-1, 30) -- 561
			) then -- 561
				self.detailsResource = nil -- 562
				ImGui.CloseCurrentPopup() -- 563
			end -- 563
		end -- 515
	) -- 515
end -- 501
function ResourceDownloader.prototype.drawDeletePopup(self) -- 568
	local popupTitle = zh and "删除项目" or "Delete project" -- 569
	if self.deletePopupShow then -- 569
		self.deletePopupShow = false -- 571
		ImGui.OpenPopup(popupTitle) -- 572
	end -- 572
	ImGui.BeginPopupModal( -- 574
		popupTitle, -- 574
		function() -- 574
			local resource = self.deleteResource -- 575
			if not resource then -- 575
				ImGui.CloseCurrentPopup() -- 577
				return -- 578
			end -- 578
			ImGui.TextWrapped(zh and ("将删除 Download/" .. resource.id) .. "，其中可能包含你的 Git 提交和本地修改。" or ("This removes Download/" .. resource.id) .. ", including any local Git commits and changes.") -- 580
			if ImGui.Button( -- 580
				zh and "取消" or "Cancel", -- 585
				Vec2(120, 30) -- 585
			) then -- 585
				self.deleteResource = nil -- 586
				ImGui.CloseCurrentPopup() -- 587
			end -- 587
			ImGui.SameLine() -- 589
			if ImGui.Button( -- 589
				zh and "确认删除" or "Delete", -- 590
				Vec2(120, 30) -- 590
			) then -- 590
				local removed = Content:remove(getResourceInstallPath(resource.id)) -- 591
				self.deleteResource = nil -- 592
				if removed then -- 592
					Director.postNode:emit("UpdateEntries") -- 594
				else -- 594
					self:showMessage(zh and "删除失败" or "Deletion failed", zh and "无法删除项目目录，请检查文件是否正被占用。" or "Could not remove the project directory.") -- 596
				end -- 596
				ImGui.CloseCurrentPopup() -- 601
			end -- 601
		end -- 574
	) -- 574
end -- 568
function ResourceDownloader.prototype.drawMessagePopup(self) -- 606
	if self.popupShow then -- 606
		self.popupShow = false -- 608
		ImGui.OpenPopup("ResourceMessage") -- 609
	end -- 609
	ImGui.BeginPopupModal( -- 611
		"ResourceMessage", -- 611
		function() -- 611
			ImGui.Text(self.popupTitle) -- 612
			ImGui.Separator() -- 613
			ImGui.PushTextWrapPos( -- 614
				380, -- 614
				function() return ImGui.TextWrapped(self.popupMessage) end -- 614
			) -- 614
			if ImGui.Button( -- 614
				zh and "确认" or "OK", -- 615
				Vec2(380, 30) -- 615
			) then -- 615
				ImGui.CloseCurrentPopup() -- 615
			end -- 615
		end -- 611
	) -- 611
end -- 606
function ResourceDownloader.prototype.update(self, x, y, width, height) -- 619
	local maxColumns = self.embedded and (App.visualSize.width > 960 and 3 or (App.visualSize.width > 720 and 2 or 1)) or math.max( -- 620
		math.floor(width / 360), -- 620
		1 -- 620
	) -- 620
	local category = self.categoryIndex > 1 and self.categories[self.categoryIndex - 2 + 1] or nil -- 621
	local filtered = filterResources(self.resources, {section = self.section, category = category, query = self.filterText}) -- 622
	local pageSize = self.embedded and math.max(1, #filtered) or 12 -- 627
	local page = paginateResources(filtered, self.page, pageSize) -- 628
	self.page = page.page -- 629
	self:drawHeader(width, page, x, y) -- 630
	ImGui.PushStyleVar( -- 632
		"WindowPadding", -- 632
		Vec2(14, 10), -- 632
		function() -- 632
			self:panel( -- 633
				"Dora Resource Catalog", -- 633
				x, -- 633
				y + self.headerHeight, -- 633
				width, -- 633
				height - self.headerHeight, -- 633
				windowsFlags, -- 633
				function() -- 633
					if self.resetListScroll then -- 633
						self.resetListScroll = false -- 635
						ImGui.SetScrollY(0) -- 636
					end -- 636
					if #self.resources == 0 then -- 636
						ImGui.Dummy(Vec2(0, 30)) -- 639
						ImGui.TextWrapped(self.catalogError ~= "" and self.catalogError or (zh and "正在准备资源目录…" or "Preparing the resource catalog…")) -- 640
					else -- 640
						ImGui.Columns(maxColumns, false) -- 646
						for ____, resource in ipairs(page.items) do -- 647
							self:drawResourceCard( -- 648
								resource, -- 648
								ImGui.GetContentRegionAvail().x -- 648
							) -- 648
							ImGui.NextColumn() -- 649
						end -- 649
						ImGui.Columns(1, false) -- 651
						ImGui.Dummy(Vec2(0, 60)) -- 652
					end -- 652
					self:drawDetailsPopup() -- 654
					self:drawDeletePopup() -- 655
					self:drawMessagePopup() -- 656
					ImGui.ScrollWhenDraggingOnVoid() -- 657
				end -- 633
			) -- 633
		end -- 632
	) -- 632
end -- 619
function ____exports.createCatalog(open) -- 663
	return __TS__New(____exports.ResourceDownloader, nil, open) -- 664
end -- 663
return ____exports -- 663