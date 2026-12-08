-- [ts]: View.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew -- 1
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush -- 1
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local Set = ____lualib.Set -- 1
local __TS__New = ____lualib.__TS__New -- 1
local Map = ____lualib.Map -- 1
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
local HttpClient = ____Dora.HttpClient -- 2
local Node = ____Dora.Node -- 2
local Path = ____Dora.Path -- 2
local Texture2D = ____Dora.Texture2D -- 2
local thread = ____Dora.thread -- 2
local Vec2 = ____Dora.Vec2 -- 2
local ImGui = require("ImGui") -- 4
local ____Catalog = require("Tools.ResourceDownloader.Catalog") -- 5
local filterResources = ____Catalog.filterResources -- 6
local isMinigame = ____Catalog.isMinigame -- 7
local paginateResources = ____Catalog.paginateResources -- 8
local ____CatalogSync = require("Tools.ResourceDownloader.CatalogSync") -- 13
local loadCachedCatalog = ____CatalogSync.loadCachedCatalog -- 14
local syncCatalog = ____CatalogSync.syncCatalog -- 15
local ____GitInstaller = require("Tools.ResourceDownloader.GitInstaller") -- 19
local getResourceInstallPath = ____GitInstaller.getResourceInstallPath -- 20
local installResource = ____GitInstaller.installResource -- 21
local isResourceInstalled = ____GitInstaller.isResourceInstalled -- 22
local ____AtomPie = require("Tools.ResourceDownloader.AtomPie") -- 25
local atomPieAssetUrl = ____AtomPie.atomPieAssetUrl -- 26
local atomPieSections = ____AtomPie.atomPieSections -- 26
local downloadAtomPieBanner = ____AtomPie.downloadAtomPieBanner -- 26
local fetchAtomPieActivities = ____AtomPie.fetchAtomPieActivities -- 26
local fetchAtomPiePage = ____AtomPie.fetchAtomPiePage -- 26
local windowsNoScrollFlags = { -- 30
	"NoMove", -- 31
	"NoCollapse", -- 32
	"NoResize", -- 33
	"NoDecoration", -- 34
	"NoSavedSettings", -- 35
	"NoFocusOnAppearing", -- 36
	"NoBringToFrontOnFocus" -- 37
} -- 37
local ____array_0 = __TS__SparseArrayNew(table.unpack(windowsNoScrollFlags)) -- 37
__TS__SparseArrayPush(____array_0, "AlwaysVerticalScrollbar") -- 37
local windowsFlags = {__TS__SparseArraySpread(____array_0)} -- 40
local tabBarFlags = {"FittingPolicyScroll", "DrawSelectedOverline", "NoCloseWithMiddleMouseButton", "TabListPopupButton"} -- 45
local zh = false -- 52
do -- 52
	local matchedLocale = string.match(App.locale, "^zh") -- 54
	zh = matchedLocale ~= nil -- 55
end -- 55
local themeColor = App.themeColor -- 57
local function defaultBanner() -- 58
	return Path(Content.assetPath, "Image", "banner.jpg") -- 58
end -- 58
local function run(fileName) -- 60
	local Entry = require("Script.Dev.Entry") -- 61
	Entry.allClear() -- 62
	thread(function() return Entry.enterEntryAsync({entryName = "Project", fileName = fileName}) end) -- 63
end -- 60
local function inlineText(text) -- 66
	local collapsed = string.gsub(text, "%s+", " ") -- 67
	local withoutLeadingSpace = string.gsub(collapsed, "^%s+", "") -- 68
	local trimmed = string.gsub(withoutLeadingSpace, "%s+$", "") -- 69
	return trimmed -- 70
end -- 66
local function truncateText(text, byteLimit) -- 73
	if string.len(text) <= byteLimit then -- 73
		return {text = text, truncated = false} -- 74
	end -- 74
	local nextCharacter = utf8.offset(text, 0, byteLimit + 1) or byteLimit + 1 -- 75
	return { -- 76
		text = string.sub(text, 1, nextCharacter - 1) .. "…", -- 77
		truncated = true -- 78
	} -- 78
end -- 73
local function displayText(text, byteLimit) -- 82
	return truncateText(text, byteLimit).text -- 82
end -- 82
local ResourceDownloader = __TS__Class() -- 84
ResourceDownloader.name = "ResourceDownloader" -- 84
function ResourceDownloader.prototype.____constructor(self, atomPie) -- 124
	self.atomPieSection = "game" -- 86
	self.activities = {} -- 87
	self.atomPiePage = {items = {}, page = 0, pageCount = 1, total = 0} -- 88
	self.listRequest = 0 -- 89
	self.activitiesRequest = 0 -- 90
	self.queryGeneration = 0 -- 91
	self.activityGeneration = 0 -- 92
	self.failedPreviews = __TS__New(Set) -- 94
	self.filterBuffer = Buffer(80) -- 96
	self.resources = {} -- 97
	self.categories = {} -- 98
	self.section = "featured" -- 100
	self.categoryIndex = 1 -- 101
	self.filterText = "" -- 102
	self.page = 0 -- 103
	self.resetListScroll = false -- 104
	self.headerHeight = 88 -- 105
	self.isCatalogLoading = false -- 106
	self.catalogWarning = "" -- 108
	self.catalogError = "" -- 109
	self.cancelOperations = false -- 110
	self.popupTitle = "" -- 113
	self.popupMessage = "" -- 114
	self.popupShow = false -- 115
	self.deletePopupShow = false -- 117
	self.detailsPopupShow = false -- 119
	self.previewTextures = __TS__New(Map) -- 120
	self.pendingPreviews = __TS__New(Set) -- 121
	self.previewOrder = {} -- 122
	self.atomPie = atomPie -- 125
	self.node = Node() -- 126
	self.node:schedule(function() -- 127
		self:update() -- 128
		return false -- 129
	end) -- 127
	self.node:onCleanup(function() -- 131
		self.cancelOperations = true -- 132
		if self.listRequest ~= 0 then -- 132
			HttpClient:cancel(self.listRequest) -- 133
		end -- 133
		if self.activitiesRequest ~= 0 then -- 133
			HttpClient:cancel(self.activitiesRequest) -- 134
		end -- 134
		self.previewTextures:clear() -- 135
		self.pendingPreviews:clear() -- 136
	end) -- 131
	if atomPie then -- 131
		self:refreshCatalog(false) -- 139
		return -- 140
	end -- 140
	local cached = loadCachedCatalog() -- 142
	if cached.success and cached.snapshot then -- 142
		self:applySnapshot(cached.snapshot) -- 143
	end -- 143
	self:refreshCatalog(false) -- 144
end -- 124
function ResourceDownloader.prototype.applySnapshot(self, snapshot) -- 147
	self.snapshot = snapshot -- 148
	self.resources = snapshot.catalog.resources -- 149
	self.categories = snapshot.catalog.categories -- 150
	self.page = 0 -- 151
end -- 147
function ResourceDownloader.prototype.refreshCatalog(self, force) -- 154
	if self.atomPie then -- 154
		self:refreshActivities() -- 156
		self:refreshAtomPie() -- 157
		return -- 158
	end -- 158
	if self.isCatalogLoading then -- 158
		return -- 160
	end -- 160
	self.isCatalogLoading = true -- 161
	self.catalogError = "" -- 162
	self.catalogWarning = ""; -- 163
	(function() -- 164
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 164
			local result = __TS__Await(syncCatalog({ -- 165
				force = force, -- 166
				isCanceled = function() return self.cancelOperations end, -- 167
				onStatus = function(____, status) -- 168
					if self.isCatalogLoading then -- 168
						self.catalogStatus = status -- 169
					end -- 169
				end -- 168
			})) -- 168
			self.isCatalogLoading = false -- 172
			self.catalogStatus = nil -- 173
			if result.success and result.snapshot then -- 173
				self:applySnapshot(result.snapshot) -- 175
				if result.usedCache and result.message then -- 175
					self.catalogWarning = result.message -- 176
				end -- 176
			else -- 176
				self.catalogError = result.message or (zh and "资源目录同步失败" or "Catalog synchronization failed") -- 178
			end -- 178
		end) -- 178
	end)() -- 164
end -- 154
function ResourceDownloader.prototype.refreshActivities(self) -- 183
	local ____self_1, ____activityGeneration_2 = self, "activityGeneration" -- 183
	local ____self_activityGeneration_3 = ____self_1[____activityGeneration_2] + 1 -- 183
	____self_1[____activityGeneration_2] = ____self_activityGeneration_3 -- 184
	local generation = ____self_activityGeneration_3 -- 184
	if self.activitiesRequest ~= 0 then -- 184
		HttpClient:cancel(self.activitiesRequest) -- 185
	end -- 185
	self.catalogWarning = "" -- 186
	self.activitiesRequest = fetchAtomPieActivities(function(activities, ____error) -- 187
		if self.cancelOperations or generation ~= self.activityGeneration then -- 187
			return -- 188
		end -- 188
		self.activitiesRequest = 0 -- 189
		if not activities then -- 189
			self.catalogWarning = zh and "活动列表加载失败，请刷新重试。" or (____error or "Could not load activities. Please refresh.") -- 191
			return -- 192
		end -- 192
		local ____temp_6 -- 194
		if self.categoryIndex > 1 then -- 194
			local ____opt_4 = self.activities[self.categoryIndex - 2 + 1] -- 194
			____temp_6 = ____opt_4 and ____opt_4.slug -- 194
		else -- 194
			____temp_6 = nil -- 194
		end -- 194
		local selected = ____temp_6 -- 194
		self.activities = activities -- 195
		self.categoryIndex = 1 -- 196
		do -- 196
			local index = 0 -- 197
			while index < #activities do -- 197
				if activities[index + 1].slug == selected then -- 197
					self.categoryIndex = index + 2 -- 198
				end -- 198
				index = index + 1 -- 197
			end -- 197
		end -- 197
		if selected and self.categoryIndex == 1 then -- 197
			self:changeAtomPieFilter() -- 200
		end -- 200
	end) -- 187
end -- 183
function ResourceDownloader.prototype.refreshAtomPie(self) -- 204
	local ____self_7, ____queryGeneration_8 = self, "queryGeneration" -- 204
	local ____self_queryGeneration_9 = ____self_7[____queryGeneration_8] + 1 -- 204
	____self_7[____queryGeneration_8] = ____self_queryGeneration_9 -- 205
	local generation = ____self_queryGeneration_9 -- 205
	if self.listRequest ~= 0 then -- 205
		HttpClient:cancel(self.listRequest) -- 206
	end -- 206
	self.searchAt = nil -- 207
	self.isCatalogLoading = true -- 208
	self.catalogError = "" -- 209
	self.atomPiePage = {items = {}, page = self.page, pageCount = 1, total = 0} -- 210
	local ____temp_12 -- 211
	if self.categoryIndex > 1 then -- 211
		local ____opt_10 = self.activities[self.categoryIndex - 2 + 1] -- 211
		____temp_12 = ____opt_10 and ____opt_10.slug -- 211
	else -- 211
		____temp_12 = nil -- 211
	end -- 211
	local activity = ____temp_12 -- 211
	self.listRequest = fetchAtomPiePage( -- 212
		self.atomPieSection, -- 212
		activity, -- 212
		self.filterText, -- 212
		self.page, -- 212
		function(page, ____error) -- 212
			if self.cancelOperations or generation ~= self.queryGeneration then -- 212
				return -- 213
			end -- 213
			self.listRequest = 0 -- 214
			self.isCatalogLoading = false -- 215
			if not page then -- 215
				self.catalogError = zh and "原子派资源加载失败，请刷新重试。" or (____error or "Could not load AtomPie resources. Please refresh.") -- 217
				return -- 218
			end -- 218
			if page.page >= page.pageCount then -- 218
				self.page = page.pageCount - 1 -- 221
				self:refreshAtomPie() -- 222
				return -- 223
			end -- 223
			self.atomPiePage = page -- 225
			self.page = page.page -- 226
			self.resetListScroll = true -- 227
		end -- 212
	) -- 212
end -- 204
function ResourceDownloader.prototype.changeAtomPieFilter(self) -- 231
	self.page = 0 -- 232
	self:refreshAtomPie() -- 233
end -- 231
function ResourceDownloader.prototype.showMessage(self, title, message) -- 236
	self.popupTitle = title -- 237
	self.popupMessage = message -- 238
	self.popupShow = true -- 239
end -- 236
function ResourceDownloader.prototype.touchPreview(self, file) -- 242
	local oldIndex = __TS__ArrayIndexOf(self.previewOrder, file) -- 243
	if oldIndex >= 0 then -- 243
		__TS__ArraySplice(self.previewOrder, oldIndex, 1) -- 244
	end -- 244
	local ____self_previewOrder_13 = self.previewOrder -- 244
	____self_previewOrder_13[#____self_previewOrder_13 + 1] = file -- 245
	while #self.previewOrder > 36 do -- 245
		local expiredFile = table.remove(self.previewOrder, 1) -- 247
		if not expiredFile then -- 247
			break -- 248
		end -- 248
		self.previewTextures:delete(expiredFile) -- 249
		Cache:unload(expiredFile) -- 250
	end -- 250
end -- 242
function ResourceDownloader.prototype.loadPreview(self, resource, asset) -- 254
	local file = resource.bannerPath or defaultBanner() -- 255
	local existing = self.previewTextures:get(file) -- 256
	if existing then -- 256
		self:touchPreview(file) -- 258
		return existing -- 259
	end -- 259
	if self.pendingPreviews:has(file) then -- 259
		return nil -- 261
	end -- 261
	if self.failedPreviews:has(file) then -- 261
		return nil -- 262
	end -- 262
	if not Content:exist(file) and not asset then -- 262
		return nil -- 263
	end -- 263
	self.pendingPreviews:add(file) -- 264
	thread(function() -- 265
		if self.cancelOperations then -- 265
			return -- 266
		end -- 266
		if asset and asset.bannerUrl and not downloadAtomPieBanner( -- 266
			asset, -- 267
			function() return self.cancelOperations end -- 267
		) then -- 267
			self.pendingPreviews:delete(file) -- 268
			self.failedPreviews:add(file) -- 269
			return -- 270
		end -- 270
		if self.cancelOperations then -- 270
			return -- 272
		end -- 272
		Cache:loadAsync(file) -- 273
		self.pendingPreviews:delete(file) -- 274
		if self.cancelOperations then -- 274
			return -- 275
		end -- 275
		local texture = Texture2D(file) -- 276
		if not texture then -- 276
			if asset and asset.bannerPath and Content:exist(file) then -- 276
				Content:remove(file) -- 278
			end -- 278
			self.failedPreviews:add(file) -- 279
			return -- 280
		end -- 280
		if texture.width > 4096 or texture.height > 4096 then -- 280
			self.failedPreviews:add(file) -- 283
			Cache:unload(file) -- 284
			return -- 285
		end -- 285
		self.previewTextures:set(file, texture) -- 287
		self:touchPreview(file) -- 288
	end) -- 265
	return nil -- 290
end -- 254
function ResourceDownloader.prototype.selectedVersion(self, resource) -- 293
	local index = math.max( -- 294
		1, -- 294
		math.min(resource.selectedVersion, #resource.versions) -- 294
	) -- 294
	resource.selectedVersion = index -- 295
	return resource.versions[index] -- 296
end -- 293
function ResourceDownloader.prototype.install(self, resource) -- 299
	if self.installingId or not self.snapshot then -- 299
		return -- 300
	end -- 300
	local version = self:selectedVersion(resource) -- 301
	self.installingId = resource.id -- 302
	self.installProgress = {progress = 0, message = zh and "准备安装" or "Preparing installation"}; -- 303
	(function() -- 304
		return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 304
			local ____installResource_21 = installResource -- 305
			local ____resource_20 = resource -- 305
			local ____opt_18 = self.snapshot -- 305
			local result = __TS__Await(____installResource_21( -- 305
				____resource_20, -- 305
				version, -- 305
				{ -- 305
					catalogCommit = ____opt_18 and ____opt_18.commit or "", -- 306
					isCanceled = function() return self.cancelOperations end, -- 307
					onProgress = function(____, progress) -- 308
						self.installProgress = progress -- 309
					end -- 308
				} -- 308
			)) -- 308
			self.installingId = nil -- 312
			self.installProgress = nil -- 313
			if not result.success and not result.canceled then -- 313
				self:showMessage(zh and "安装失败" or "Installation failed", result.message or (zh and "无法安装资源" or "Could not install the resource")) -- 315
			end -- 315
		end) -- 315
	end)() -- 304
end -- 299
function ResourceDownloader.prototype.runResource(self, resource) -- 323
	local basePath = getResourceInstallPath(resource.id) -- 324
	if #resource.entrypoints == 0 then -- 324
		run(Path(basePath, "init")) -- 326
		return -- 327
	end -- 327
	if #resource.entrypoints == 1 then -- 327
		run(Path(basePath, resource.entrypoints[1].path)) -- 330
		return -- 331
	end -- 331
	ImGui.OpenPopup("run-" .. resource.id) -- 333
end -- 323
function ResourceDownloader.prototype.drawRunPopup(self, resource) -- 336
	if #resource.entrypoints <= 1 then -- 336
		return -- 337
	end -- 337
	ImGui.BeginPopup( -- 338
		"run-" .. resource.id, -- 338
		function() -- 338
			for ____, entry in ipairs(resource.entrypoints) do -- 339
				if ImGui.Selectable((((entry.name .. "##") .. resource.id) .. "-") .. entry.path) then -- 339
					run(Path( -- 341
						getResourceInstallPath(resource.id), -- 341
						entry.path -- 341
					)) -- 341
				end -- 341
			end -- 341
		end -- 338
	) -- 338
end -- 336
function ResourceDownloader.prototype.drawStatusLine(self) -- 347
	if self.atomPie then -- 347
		ImGui.TextDisabled(self.isCatalogLoading and (zh and "正在获取原子派资源…" or "Fetching AtomPie resources…") or "atompie.osgame.org") -- 349
		return -- 352
	end -- 352
	if self.catalogStatus then -- 352
		ImGui.TextDisabled(self.catalogStatus.message) -- 355
		ImGui.SameLine() -- 356
		ImGui.ProgressBar( -- 357
			self.catalogStatus.progress, -- 357
			Vec2(130, 0) -- 357
		) -- 357
		return -- 358
	end -- 358
	if self.snapshot then -- 358
		ImGui.TextDisabled(((zh and "目录" or "Catalog") .. " ") .. __TS__StringSubstring(self.snapshot.commit, 0, 8)) -- 361
		if ImGui.IsItemHovered() then -- 361
			ImGui.BeginTooltip(function() -- 365
				ImGui.PushTextWrapPos( -- 366
					420, -- 366
					function() -- 366
						local ____ImGui_TextWrapped_25 = ImGui.TextWrapped -- 367
						local ____temp_24 = zh and "来源" or "Source" -- 367
						local ____opt_22 = self.snapshot -- 367
						____ImGui_TextWrapped_25((____temp_24 .. ": ") .. (____opt_22 and ____opt_22.source or "")) -- 367
						local ____ImGui_Text_29 = ImGui.Text -- 368
						local ____temp_28 = zh and "同步时间" or "Synced" -- 368
						local ____opt_26 = self.snapshot -- 368
						____ImGui_Text_29((____temp_28 .. ": ") .. (____opt_26 and ____opt_26.syncedAt or "")) -- 368
					end -- 366
				) -- 366
			end) -- 365
		end -- 365
		return -- 372
	end -- 372
	ImGui.TextDisabled(self.catalogError ~= "" and (zh and "目录不可用" or "Catalog unavailable") or (zh and "正在获取资源目录…" or "Fetching the resource catalog…")) -- 374
end -- 347
function ResourceDownloader.prototype.drawHeader(self, width, page) -- 381
	self.headerHeight = (self.catalogError ~= "" or self.catalogWarning ~= "") and 148 or 118 -- 382
	ImGui.SetNextWindowPos(Vec2.zero, "Always", Vec2.zero) -- 383
	ImGui.SetNextWindowSize( -- 384
		Vec2(width, self.headerHeight), -- 384
		"Always" -- 384
	) -- 384
	ImGui.PushStyleVar( -- 385
		"WindowPadding", -- 385
		Vec2(16, 8), -- 385
		function() -- 385
			ImGui.Begin( -- 386
				"Dora Resource Catalog Header", -- 386
				windowsNoScrollFlags, -- 386
				function() -- 386
					ImGui.TextColored(themeColor, self.atomPie and (zh and "原子派" or "AtomPie") or (zh and "Dora SSR 社区资源" or "Dora SSR Community")) -- 387
					ImGui.SameLine() -- 388
					ImGui.TextDisabled("(?)") -- 389
					if ImGui.IsItemHovered() then -- 389
						ImGui.BeginTooltip(function() -- 391
							ImGui.PushTextWrapPos( -- 392
								420, -- 392
								function() -- 392
									ImGui.TextWrapped(self.atomPie and (zh and "浏览原子派资源，前往原子派查看详情或打开作者提供的源码链接。" or "Browse AtomPie resources and open their pages or source links.") or (zh and "项目通过 Git 安装到 Download；安装后可通过 Git 继续更新和维护。" or "Projects are installed with Git. After installation, your Git workflow owns updates and local changes.")) -- 393
								end -- 392
							) -- 392
						end) -- 391
					end -- 391
					ImGui.SameLine() -- 401
					self:drawStatusLine() -- 402
					local refreshWidth = zh and 80 or 85 -- 403
					ImGui.SameLine() -- 404
					ImGui.Dummy(Vec2( -- 405
						math.max( -- 405
							0, -- 405
							width - ImGui.GetCursorPosX() - refreshWidth - 24 -- 405
						), -- 405
						0 -- 405
					)) -- 405
					ImGui.SameLine() -- 406
					if self.isCatalogLoading then -- 406
						ImGui.BeginDisabled(function() return ImGui.Button( -- 408
							zh and "同步中" or "Syncing", -- 408
							Vec2(refreshWidth, 0) -- 408
						) end) -- 408
					elseif ImGui.Button( -- 408
						zh and "刷新目录" or "Refresh", -- 409
						Vec2(refreshWidth, 0) -- 409
					) then -- 409
						self.failedPreviews:clear() -- 410
						self:refreshCatalog(true) -- 411
					end -- 411
					if self.catalogError ~= "" then -- 411
						ImGui.TextColored( -- 415
							Color(4294924890), -- 415
							displayText(self.catalogError, 150) -- 415
						) -- 415
					elseif self.catalogWarning ~= "" then -- 415
						ImGui.TextColored( -- 417
							Color(4284920831), -- 417
							displayText(self.catalogWarning, 150) -- 417
						) -- 417
					end -- 417
					ImGui.BeginTabBar( -- 420
						"resource-sections", -- 420
						tabBarFlags, -- 420
						function() -- 420
							if self.atomPie then -- 420
								for ____, section in ipairs(atomPieSections) do -- 422
									ImGui.BeginTabItem( -- 423
										zh and section.zh or section.en, -- 423
										function() -- 423
											if self.atomPieSection ~= section.type then -- 423
												self.atomPieSection = section.type -- 425
												self:changeAtomPieFilter() -- 426
											end -- 426
										end -- 423
									) -- 423
								end -- 423
								return -- 430
							end -- 430
							ImGui.BeginTabItem( -- 432
								zh and "作品" or "Projects", -- 432
								function() -- 432
									if self.section ~= "featured" then -- 432
										self.section = "featured" -- 434
										self.page = 0 -- 435
									end -- 435
								end -- 432
							) -- 432
							ImGui.BeginTabItem( -- 438
								"Mini Games", -- 438
								function() -- 438
									if self.section ~= "minigame" then -- 438
										self.section = "minigame" -- 440
										self.page = 0 -- 441
									end -- 441
								end -- 438
							) -- 438
							ImGui.BeginTabItem( -- 444
								zh and "全部" or "All", -- 444
								function() -- 444
									if self.section ~= "all" then -- 444
										self.section = "all" -- 446
										self.page = 0 -- 447
									end -- 447
								end -- 444
							) -- 444
						end -- 420
					) -- 420
					ImGui.SameLine() -- 452
					ImGui.SetNextItemWidth(zh and 150 or 165) -- 453
					local categoryNames = self.atomPie and ({ -- 454
						zh and "全部活动" or "All activities", -- 455
						table.unpack(__TS__ArrayMap( -- 455
							self.activities, -- 455
							function(____, activity) return activity.name end -- 455
						)) -- 455
					}) or ({ -- 455
						zh and "全部分类" or "All categories", -- 456
						table.unpack(self.categories) -- 456
					}) -- 456
					local categoryChanged, categoryIndex = ImGui.Combo("##resource-category", self.categoryIndex, categoryNames) -- 457
					if categoryChanged then -- 457
						self.categoryIndex = categoryIndex -- 459
						self.page = 0 -- 460
						if self.atomPie then -- 460
							self:refreshAtomPie() -- 461
						end -- 461
					end -- 461
					ImGui.SameLine() -- 463
					ImGui.TextDisabled(zh and "搜索" or "Search") -- 464
					ImGui.SameLine() -- 465
					ImGui.SetNextItemWidth(-1) -- 466
					if ImGui.InputText("##resource-search", self.filterBuffer, {"AutoSelectAll"}) then -- 466
						self.filterText = self.filterBuffer.text -- 468
						self.page = 0 -- 469
						if self.atomPie then -- 469
							self.queryGeneration = self.queryGeneration + 1 -- 471
							if self.listRequest ~= 0 then -- 471
								HttpClient:cancel(self.listRequest) -- 472
							end -- 472
							self.searchAt = App.runningTime + 0.3 -- 473
							self.isCatalogLoading = true -- 474
							self.atomPiePage = {items = {}, page = 0, pageCount = 1, total = 0} -- 475
						end -- 475
					end -- 475
					local ____table_atomPie_30 -- 479
					if self.atomPie then -- 479
						____table_atomPie_30 = not self.isCatalogLoading and self.catalogError == "" -- 479
					else -- 479
						____table_atomPie_30 = #self.resources > 0 -- 479
					end -- 479
					if ____table_atomPie_30 then -- 479
						ImGui.TextDisabled(zh and ((((("共 " .. tostring(page.total)) .. " 项 · 第 ") .. tostring(page.page + 1)) .. "/") .. tostring(page.pageCount)) .. " 页" or (((tostring(page.total) .. " items · page ") .. tostring(page.page + 1)) .. "/") .. tostring(page.pageCount)) -- 480
						ImGui.SameLine() -- 485
						if page.page > 0 and ImGui.SmallButton(zh and "上一页" or "Previous") then -- 485
							self.page = self.page - 1 -- 487
							self.resetListScroll = true -- 488
							if self.atomPie then -- 488
								self:refreshAtomPie() -- 489
							end -- 489
						end -- 489
						if page.page > 0 then -- 489
							ImGui.SameLine() -- 491
						end -- 491
						if page.page + 1 < page.pageCount and ImGui.SmallButton(zh and "下一页" or "Next") then -- 491
							self.page = self.page + 1 -- 493
							self.resetListScroll = true -- 494
							if self.atomPie then -- 494
								self:refreshAtomPie() -- 495
							end -- 495
						end -- 495
					end -- 495
				end -- 386
			) -- 386
		end -- 385
	) -- 385
end -- 381
function ResourceDownloader.prototype.drawPreview(self, resource, itemWidth, previewHeight, asset) -- 502
	local texture = self:loadPreview(resource, asset) -- 503
	local availableWidth = itemWidth - 20 -- 504
	if not texture then -- 504
		ImGui.Dummy(Vec2(availableWidth, previewHeight)) -- 506
		return -- 507
	end -- 507
	local scale = math.min(availableWidth / texture.width, previewHeight / texture.height) -- 509
	local imageWidth = texture.width * scale -- 510
	local imageHeight = texture.height * scale -- 511
	if imageWidth < availableWidth then -- 511
		ImGui.Dummy(Vec2((availableWidth - imageWidth) / 2, 0)) -- 513
		ImGui.SameLine() -- 514
	end -- 514
	ImGui.Image( -- 516
		resource.bannerPath or defaultBanner(), -- 516
		Vec2(imageWidth, imageHeight) -- 516
	) -- 516
	if imageHeight < previewHeight then -- 516
		ImGui.Dummy(Vec2(0, previewHeight - imageHeight)) -- 517
	end -- 517
end -- 502
function ResourceDownloader.prototype.drawAtomPieCard(self, asset, itemWidth) -- 520
	local description = truncateText( -- 521
		inlineText(asset.description), -- 521
		160 -- 521
	) -- 521
	local descriptionLines = (itemWidth >= 500 and 2 or (itemWidth >= 340 and 3 or 4)) + (zh and 0 or 1) -- 522
	local descriptionHeight = ImGui.GetTextLineHeightWithSpacing() * descriptionLines -- 523
	local previewHeight = math.max( -- 524
		150, -- 524
		math.min(240, (itemWidth - 20) * 0.45) -- 524
	) -- 524
	ImGui.BeginChild( -- 525
		"atompie-" .. tostring(asset.id), -- 525
		Vec2(itemWidth, 164 + previewHeight + descriptionHeight), -- 525
		{"NavFlattened"}, -- 525
		function() -- 525
			ImGui.TextColored( -- 526
				themeColor, -- 526
				displayText(asset.title, 46) -- 526
			) -- 526
			if ImGui.IsItemHovered() then -- 526
				ImGui.BeginTooltip(function() return ImGui.TextWrapped(asset.title) end) -- 527
			end -- 527
			self:drawPreview(asset, itemWidth, previewHeight, asset) -- 528
			ImGui.BeginChild( -- 529
				"atompie-description-" .. tostring(asset.id), -- 529
				Vec2(-1, descriptionHeight), -- 529
				{}, -- 529
				{"NoScrollbar", "NoScrollWithMouse"}, -- 530
				function() return ImGui.TextWrapped(description.text) end -- 530
			) -- 530
			if asset.author ~= "" then -- 530
				ImGui.TextDisabled(displayText(asset.author, 80)) -- 531
			end -- 531
			if asset.version ~= "" then -- 531
				ImGui.TextDisabled(displayText(((zh and "版本" or "Version") .. " ") .. asset.version, 80)) -- 532
			end -- 532
			if asset.activity ~= "" then -- 532
				ImGui.TextDisabled(displayText(asset.activity, 80)) -- 533
			end -- 533
			if ImGui.Button(((zh and "打开原子派" or "Open AtomPie") .. "##atompie-open-") .. tostring(asset.id)) then -- 533
				App:openURL(atomPieAssetUrl(asset.id)) -- 535
			end -- 535
			if asset.repositoryUrl then -- 535
				ImGui.SameLine() -- 538
				if ImGui.Button(((zh and "查看源码" or "View source") .. "##atompie-source-") .. tostring(asset.id)) then -- 538
					App:openURL(asset.repositoryUrl) -- 539
				end -- 539
			end -- 539
		end -- 525
	) -- 525
end -- 520
function ResourceDownloader.prototype.drawResourceCard(self, resource, itemWidth) -- 544
	local title = resource.title[zh and "zh-Hans" or "en"] -- 545
	local description = inlineText(resource.description[zh and "zh-Hans" or "en"]) -- 546
	local displayedDescription = truncateText(description, 160) -- 547
	local descriptionLines = (itemWidth >= 500 and 2 or (itemWidth >= 340 and 3 or 4)) + (zh and 0 or 1) -- 548
	local descriptionHeight = ImGui.GetTextLineHeightWithSpacing() * descriptionLines -- 549
	local previewHeight = math.max( -- 550
		150, -- 550
		math.min(240, (itemWidth - 20) * 0.45) -- 550
	) -- 550
	local cardHeight = 164 + previewHeight + descriptionHeight -- 551
	local version = self:selectedVersion(resource) -- 552
	local source = version.sources[1] -- 553
	local installed = isResourceInstalled(resource.id) -- 554
	ImGui.BeginChild( -- 555
		"card-" .. resource.id, -- 555
		Vec2(itemWidth, cardHeight), -- 555
		{"NavFlattened"}, -- 555
		function() -- 555
			ImGui.TextColored( -- 556
				themeColor, -- 556
				displayText(title, 46) -- 556
			) -- 556
			if isMinigame(resource) then -- 556
				ImGui.SameLine() -- 558
				ImGui.TextDisabled("MINI") -- 559
			end -- 559
			if resource.status ~= "active" then -- 559
				ImGui.SameLine() -- 562
				ImGui.TextDisabled(string.upper(resource.status)) -- 563
			end -- 563
			self:drawPreview(resource, itemWidth, previewHeight) -- 565
			ImGui.BeginChild( -- 566
				"description-" .. resource.id, -- 567
				Vec2(-1, descriptionHeight), -- 568
				{}, -- 569
				{"NoScrollbar", "NoScrollWithMouse"}, -- 570
				function() -- 571
					ImGui.TextWrapped(displayedDescription.text) -- 572
				end -- 571
			) -- 571
			if source ~= nil and ImGui.TextLink(((zh and "项目仓库" or "Repository") .. "##repo-") .. resource.id) then -- 571
				App:openURL(source.url) -- 576
			end -- 576
			if source ~= nil and ImGui.IsItemHovered() then -- 576
				ImGui.BeginTooltip(function() -- 579
					ImGui.PushTextWrapPos( -- 580
						420, -- 580
						function() return ImGui.Text(source.url) end -- 580
					) -- 580
				end) -- 579
			end -- 579
			if source ~= nil then -- 579
				ImGui.SameLine() -- 583
			end -- 583
			if ImGui.TextLink(((zh and "详情" or "Details") .. "##details-") .. resource.id) then -- 583
				self.detailsResource = resource -- 585
				self.detailsPopupShow = true -- 586
			end -- 586
			ImGui.TextDisabled((version.name .. " · ") .. (resource.license.status == "pending" and (zh and "许可待完善" or "license pending") or resource.license.spdx)) -- 588
			local versionNames = __TS__ArrayMap( -- 595
				resource.versions, -- 595
				function(____, item) return item.name end -- 595
			) -- 595
			if #versionNames > 1 and not installed then -- 595
				ImGui.SetNextItemWidth(-1) -- 597
				local changed, selected = ImGui.Combo("##version-" .. resource.id, resource.selectedVersion, versionNames) -- 598
				if changed then -- 598
					resource.selectedVersion = selected -- 599
				end -- 599
			end -- 599
			local currentInstall = self.installingId == resource.id -- 601
			if currentInstall and self.installProgress then -- 601
				ImGui.ProgressBar( -- 603
					self.installProgress.progress, -- 603
					Vec2(-1, 26) -- 603
				) -- 603
				ImGui.TextDisabled(displayText(self.installProgress.message, 60)) -- 604
			elseif installed then -- 604
				if resource.runnable and resource.status ~= "blocked" then -- 604
					if ImGui.Button(((zh and "测试" or "Run") .. "##run-button-") .. resource.id) then -- 604
						self:runResource(resource) -- 608
					end -- 608
					ImGui.SameLine() -- 610
				end -- 610
				ImGui.BeginDisabled(function() return ImGui.Button(((zh and "已安装" or "Installed") .. "##installed-") .. resource.id) end) -- 612
				ImGui.SameLine() -- 613
				if ImGui.Button(((zh and "删除" or "Delete") .. "##delete-") .. resource.id) then -- 613
					self.deleteResource = resource -- 615
					self.deletePopupShow = true -- 616
				end -- 616
			else -- 616
				local cannotInstall = self.installingId ~= nil or resource.status == "unavailable" or resource.status == "blocked" or not self.snapshot -- 619
				if cannotInstall then -- 619
					ImGui.BeginDisabled(function() return ImGui.Button(((zh and "安装" or "Install") .. "##install-") .. resource.id) end) -- 624
				elseif ImGui.Button(((zh and "安装" or "Install") .. "##install-") .. resource.id) then -- 624
					self:install(resource) -- 626
				end -- 626
			end -- 626
			self:drawRunPopup(resource) -- 629
		end -- 555
	) -- 555
end -- 544
function ResourceDownloader.prototype.drawDetailsPopup(self) -- 633
	local popupTitle = zh and "作品详情" or "Project Details" -- 634
	if self.detailsPopupShow then -- 634
		self.detailsPopupShow = false -- 636
		ImGui.OpenPopup(popupTitle) -- 637
	end -- 637
	local ____App_visualSize_31 = App.visualSize -- 639
	local width = ____App_visualSize_31.width -- 639
	local height = ____App_visualSize_31.height -- 639
	ImGui.SetNextWindowSize( -- 640
		Vec2( -- 641
			math.max( -- 642
				260, -- 642
				math.min(560, width - 40) -- 642
			), -- 642
			math.max( -- 643
				220, -- 643
				math.min(420, height - 40) -- 643
			) -- 643
		), -- 643
		"Appearing" -- 645
	) -- 645
	ImGui.BeginPopupModal( -- 647
		popupTitle, -- 647
		function() -- 647
			local resource = self.detailsResource -- 648
			if not resource then -- 648
				ImGui.CloseCurrentPopup() -- 650
				return -- 651
			end -- 651
			local version = self:selectedVersion(resource) -- 653
			local status = resource.status == "active" and (zh and "可用" or "Available") or (resource.status == "deprecated" and (zh and "已弃用" or "Deprecated") or (resource.status == "unavailable" and (zh and "暂不可用" or "Unavailable") or (zh and "已阻止" or "Blocked"))) -- 654
			local license = resource.license.status == "pending" and (zh and "许可待完善" or "Pending") or resource.license.spdx -- 661
			local function detailLine(label, value) -- 664
				ImGui.TextDisabled(label .. ":") -- 665
				ImGui.SameLine() -- 666
				ImGui.TextWrapped(value) -- 667
			end -- 664
			ImGui.TextColored(themeColor, resource.title[zh and "zh-Hans" or "en"]) -- 669
			ImGui.Separator() -- 670
			ImGui.BeginChild( -- 671
				"resource-details-text", -- 671
				Vec2(-1, -48), -- 671
				function() -- 671
					ImGui.TextColored(themeColor, zh and "简介" or "Description") -- 672
					ImGui.TextWrapped(resource.description[zh and "zh-Hans" or "en"]) -- 673
					ImGui.Spacing() -- 674
					ImGui.TextColored(themeColor, zh and "项目信息" or "Project Information") -- 675
					detailLine( -- 676
						zh and "类型" or "Type", -- 676
						isMinigame(resource) and (zh and "小游戏" or "Mini Game") or (zh and "社区作品" or "Community Project") -- 676
					) -- 676
					detailLine( -- 677
						zh and "分类" or "Categories", -- 678
						#resource.categories > 0 and table.concat(resource.categories, " · ") or (zh and "未分类" or "Uncategorized") -- 679
					) -- 679
					detailLine( -- 683
						zh and "标签" or "Tags", -- 684
						#resource.tags > 0 and table.concat(resource.tags, " · ") or (zh and "无" or "None") -- 685
					) -- 685
					detailLine(zh and "状态" or "Status", status) -- 687
					detailLine(zh and "版本" or "Version", version.name) -- 688
					detailLine(zh and "发布时间" or "Published", version.publishedAt) -- 689
					detailLine(zh and "许可证" or "License", license) -- 690
					ImGui.ScrollWhenDraggingOnVoid() -- 691
				end -- 671
			) -- 671
			if ImGui.Button( -- 671
				zh and "关闭" or "Close", -- 693
				Vec2(-1, 30) -- 693
			) then -- 693
				self.detailsResource = nil -- 694
				ImGui.CloseCurrentPopup() -- 695
			end -- 695
		end -- 647
	) -- 647
end -- 633
function ResourceDownloader.prototype.drawDeletePopup(self) -- 700
	local popupTitle = zh and "删除项目" or "Delete project" -- 701
	if self.deletePopupShow then -- 701
		self.deletePopupShow = false -- 703
		ImGui.OpenPopup(popupTitle) -- 704
	end -- 704
	ImGui.BeginPopupModal( -- 706
		popupTitle, -- 706
		function() -- 706
			local resource = self.deleteResource -- 707
			if not resource then -- 707
				ImGui.CloseCurrentPopup() -- 709
				return -- 710
			end -- 710
			ImGui.TextWrapped(zh and ("将删除 Download/" .. resource.id) .. "，其中可能包含你的 Git 提交和本地修改。" or ("This removes Download/" .. resource.id) .. ", including any local Git commits and changes.") -- 712
			if ImGui.Button( -- 712
				zh and "取消" or "Cancel", -- 717
				Vec2(120, 30) -- 717
			) then -- 717
				self.deleteResource = nil -- 718
				ImGui.CloseCurrentPopup() -- 719
			end -- 719
			ImGui.SameLine() -- 721
			if ImGui.Button( -- 721
				zh and "确认删除" or "Delete", -- 722
				Vec2(120, 30) -- 722
			) then -- 722
				local removed = Content:remove(getResourceInstallPath(resource.id)) -- 723
				self.deleteResource = nil -- 724
				if removed then -- 724
					Director.postNode:emit("UpdateEntries") -- 726
				else -- 726
					self:showMessage(zh and "删除失败" or "Deletion failed", zh and "无法删除项目目录，请检查文件是否正被占用。" or "Could not remove the project directory.") -- 728
				end -- 728
				ImGui.CloseCurrentPopup() -- 733
			end -- 733
		end -- 706
	) -- 706
end -- 700
function ResourceDownloader.prototype.drawMessagePopup(self) -- 738
	if self.popupShow then -- 738
		self.popupShow = false -- 740
		ImGui.OpenPopup("ResourceMessage") -- 741
	end -- 741
	ImGui.BeginPopupModal( -- 743
		"ResourceMessage", -- 743
		function() -- 743
			ImGui.Text(self.popupTitle) -- 744
			ImGui.Separator() -- 745
			ImGui.PushTextWrapPos( -- 746
				380, -- 746
				function() return ImGui.TextWrapped(self.popupMessage) end -- 746
			) -- 746
			if ImGui.Button( -- 746
				zh and "确认" or "OK", -- 747
				Vec2(380, 30) -- 747
			) then -- 747
				ImGui.CloseCurrentPopup() -- 747
			end -- 747
		end -- 743
	) -- 743
end -- 738
function ResourceDownloader.prototype.update(self) -- 751
	if self.searchAt ~= nil and App.runningTime >= self.searchAt then -- 751
		self:refreshAtomPie() -- 752
	end -- 752
	local ____App_visualSize_32 = App.visualSize -- 753
	local width = ____App_visualSize_32.width -- 753
	local height = ____App_visualSize_32.height -- 753
	local maxColumns = math.max( -- 754
		math.floor(width / 360), -- 754
		1 -- 754
	) -- 754
	local category = self.categoryIndex > 1 and self.categories[self.categoryIndex - 2 + 1] or nil -- 755
	local filtered = filterResources(self.resources, {section = self.section, category = category, query = self.filterText}) -- 756
	local pageSize = 12 -- 761
	local page = self.atomPie and self.atomPiePage or paginateResources(filtered, self.page, pageSize) -- 762
	self.page = page.page -- 763
	self:drawHeader(width, page) -- 764
	ImGui.SetNextWindowPos( -- 766
		Vec2(0, self.headerHeight), -- 766
		"Always", -- 766
		Vec2.zero -- 766
	) -- 766
	ImGui.SetNextWindowSize( -- 767
		Vec2(width, height - self.headerHeight), -- 767
		"Always" -- 767
	) -- 767
	ImGui.PushStyleVar( -- 768
		"WindowPadding", -- 768
		Vec2(14, 10), -- 768
		function() -- 768
			ImGui.Begin( -- 769
				"Dora Resource Catalog", -- 769
				windowsFlags, -- 769
				function() -- 769
					if self.resetListScroll then -- 769
						self.resetListScroll = false -- 771
						ImGui.SetScrollY(0) -- 772
					end -- 772
					if self.atomPie then -- 772
						if #self.atomPiePage.items == 0 then -- 772
							ImGui.Dummy(Vec2(0, 30)) -- 776
							ImGui.TextWrapped(self.catalogError ~= "" and self.catalogError or (self.isCatalogLoading and (zh and "正在获取原子派资源…" or "Fetching AtomPie resources…") or (zh and "暂无资源" or "No resources found"))) -- 777
						else -- 777
							ImGui.Columns(maxColumns, false) -- 781
							for ____, asset in ipairs(self.atomPiePage.items) do -- 782
								self:drawAtomPieCard( -- 783
									asset, -- 783
									ImGui.GetContentRegionAvail().x -- 783
								) -- 783
								ImGui.NextColumn() -- 784
							end -- 784
							ImGui.Columns(1, false) -- 786
							ImGui.Dummy(Vec2(0, 60)) -- 787
						end -- 787
					elseif #self.resources == 0 then -- 787
						ImGui.Dummy(Vec2(0, 30)) -- 790
						ImGui.TextWrapped(self.catalogError ~= "" and self.catalogError or (zh and "正在准备资源目录…" or "Preparing the resource catalog…")) -- 791
					else -- 791
						ImGui.Columns(maxColumns, false) -- 797
						for ____, resource in ipairs(page.items) do -- 798
							self:drawResourceCard( -- 799
								resource, -- 799
								ImGui.GetContentRegionAvail().x -- 799
							) -- 799
							ImGui.NextColumn() -- 800
						end -- 800
						ImGui.Columns(1, false) -- 802
						ImGui.Dummy(Vec2(0, 60)) -- 803
					end -- 803
					self:drawDetailsPopup() -- 805
					self:drawDeletePopup() -- 806
					self:drawMessagePopup() -- 807
					ImGui.ScrollWhenDraggingOnVoid() -- 808
				end -- 769
			) -- 769
		end -- 768
	) -- 768
end -- 751
____exports.start = function(source) return __TS__New(ResourceDownloader, source == "atompie") end -- 814
return ____exports -- 814